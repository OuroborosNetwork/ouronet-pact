;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 9 of 15
;; This is STEP 9 of 15 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-8 must have run first, including the init steps between deploys.
;; 3 source file(s), 560,339 gas measured in the REPL gas model, 322,831 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/02_DEMIPAD/00_Demipad.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/01_ANK.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact
;;
;; TOTAL: 1 interface(s), 3 module(s), 25 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/02_DEMIPAD/00_Demipad.pact
;;      module     DEMIPAD
;;      table      P|T
;;      table      P|MT
;;      table      DEMIPAD|T|Ledger
;;      table      DEMIPAD|T|Properties
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/01_ANK.pact
;;      module     AQP-ANK
;;      table      P|T
;;      table      P|MT
;;      table      ANK|T|Anchor
;;      table      ANK|T|BoostClass
;;      table      ANK|T|AssetAnchors
;;      table      ANK|T|BoostClassScoreLinks
;;      table      ANK|T|Anchors
;;      table      ANK|T|UserBoost
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact
;;      interface  AcquisitionScoresV16
;;      module     AQP-SCORE
;;      table      P|T
;;      table      P|MT
;;      table      SCR|T|Score
;;      table      SCR|T|UserScore
;;      table      SCR|T|SleepStake
;;      table      SCR|T|SF|Score
;;      table      SCR|T|NF|TraitScore
;;      table      SCR|T|NF|ClassScore
;;      table      SCR|T|SF|DefRevision
;;      table      SCR|T|NF|DefRevision
;;      table      SCR|T|NF|TraitKeys
;;      table      SCR|T|Triplet
;;      table      SCR|T|ScoreEntityModel
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/02_DEMIPAD/00_Demipad.pact ======
;; DemiourgosLaunchpadV3: already deployed and unchanged -- see LIVE_INTERFACES

(module DEMIPAD GOV
    (implements OuronetPolicyV2)
    (implements DemiourgosLaunchpadV3)
    (defconst GOV|MD_DEMIPAD                            (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DEMIPAD_ADMIN)))
    (defcap GOV|DEMIPAD_ADMIN ()                        (enforce-guard GOV|MD_DEMIPAD))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|LaunchpadKey ()                          (+ (CT_Namespace) ".dh_sc_mb-keyset"))
    (defun GOV|DEMIPAD|SC_NAME ()                       (at 0 ["Σ.Îäć$ЬчýφVεÎÿůпΨÖůηüηŞйnюŽXΣşpЩß5ςĂκ£RäbE₳èËłŹŘYшÆgлoюýRαѺÑÏρζt∇ŹÏýжIŒațэVÞÛщŹЭδźvëȘĂтPЖÃÇЭiërđÈÝДÖšжzČđзUĚĂsкιnãñOÔIKпŞΛI₳zÄû$ρśθ6ΨЬпYпĞHöÝйÏюşí2ćщÞΔΔŻTж€₿ŞhTțŽ"]))
    (defun GOV|DEMIPAD|PBL ()                           (at 0 ["9F.gGCkuc2wMAnFAjuFphikftLdl6qFqBD4yfeMEe9u65yMqf4r340Jd6dphh1d7E1cE20btMwl4HJ2cBEMvp209GA1eD4syB96hu4nmpFbB7dKnJEMz4p8fGLcmhvrBCfDmM0axnGin8qedl5vDtwbgL3l1aK5BsmjkEEJartqCH8qG8ialtjxwCcIMf50t2lkeww6Dct5LlmmLG25FmfpcgnwMMnkJl4Gfn9gwoA6vm0jKebjhodeJLjxnh9L11ss8f26866dqv1tEphxFFqutGetH4Itj3rHkrcrGsnlqpf4gfJp94b0gBwIBe4vCj6ha8jm6kd3f8B6pEaJtkJ3fbs6rCcGibltz1BAMn0vvKME5ddFyGBnzssk1s2s0vFzwxs6vjC61Ma2l1xDxqdg1thAk2u01hDiGndLhzK73HAfgtk7bxscn0qKhymG6JAqnEFt282pyHAq5nIthK9bA8nH76x7FEpLz4eK9tLIBsyjb8M5DxaeEei6pEnLxFCAg7ulacgtjjpjMiAaqhpmM1jEHqjt4G85q4L33zrME7whgIkIpIgwnF2qKd4"]))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DEMIPAD|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DEMIPAD|CALLER))
        (compose-capability (SECURE))
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        (with-default-read P|MT P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := mp}
            mp
        )
    )
    (defun P|UEV_IMC ()
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
            )
            (ref-U|G::UEV_Any (P|UR_IMP))
        )
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        (with-capability (GOV|DEMIPAD_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|DEMIPAD_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" :
                            (if (contains policy-guard mp)
                                mp
                                (ref-U|LST::UC_AppL mp policy-guard)
                            )
                        }
                    )
                )
            )
        )
    )
    (defun P|A_RemoveIMP (policy-guard:guard)
        (with-capability (GOV|DEMIPAD_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (!= policy-guard dg) "The module's own SECURE seed cannot be revoked")
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" : (ref-U|LST::UC_RemoveItem mp policy-guard)}
                    )
                )
            )
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        (with-capability (GOV|DEMIPAD_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (contains dg policy-guards) "The module's own SECURE seed must be present")
                (write P|MT P|I
                    {"m-policies" : (distinct policy-guards)}
                )
            )
        )
    )
    (defun P|A_Define ()
        (let
            (
                (ref-P|DALOS:module{OuronetPolicyV2} DALOS)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|LIQUID:module{OuronetPolicyV2} LIQUID)
                (ref-P|DPDC:module{OuronetPolicyV2} DPDC)
                (ref-P|DPDC-T:module{OuronetPolicyV2} DPDC-T)
                (mg:guard (create-capability-guard (P|DEMIPAD|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|LIQUID::P|A_AddIMP mg)
            (ref-P|DPDC::P|A_AddIMP mg)
            (ref-P|DPDC-T::P|A_AddIMP mg)
        )
    )
    (defconst DEMIPAD|SC_KEY                            (GOV|LaunchpadKey))
    (defconst DEMIPAD|SC_NAME                           (GOV|DEMIPAD|SC_NAME))
    (defconst MB|SC_STOA-NAME                           "k:xxx")
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst TF                                        [true true])
    (defconst OF                                        [true false])
    (defconst SF                                        [false true])
    (defconst NF                                        [false false])
    (defconst PP                                        "Launchpad-Properties")
    (deftable DEMIPAD|T|Properties:{DemiourgosLaunchpadV3.DEMIPAD|Properties})
    (deftable DEMIPAD|T|Ledger:{DemiourgosLaunchpadV3.DEMIPAD|Holdings})
    (defcap DEMIPAD|GOV ()
        true
    )
    (defcap SECURE ()
        true
    )
    (defcap DEMIPAD|C>RETRIEVAL-GATE (asset-id:string)
        (enforce-one
            (format "Asset {} retrieval is LOCKED (retrieval=false) — only the Launchpad admin may retrieve until a sale or an admin re-enable" [asset-id])
            [
                (enforce-guard GOV|MD_DEMIPAD)
                (enforce (UR_Retrieval asset-id) "retrieval disabled")
            ]
        )
    )
    (defcap DEMIPAD|C>REGISTER (asset-id:string fungibility:[bool])
        @event
        (compose-capability (DEMIPAD|C>SECURE-ADMIN))
        (UEV_Fungibility fungibility)
    )
    (defcap DEMIPAD|C>SECURE-ADMIN ()
        (compose-capability (GOV|DEMIPAD_ADMIN))
        (compose-capability (SECURE))
    )
    (defcap DEMIPAD|C>TOGGLE-SALE (asset-id:string toggle:bool)
        @event
        (compose-capability (DEMIPAD|C>SECURE-ADMIN))
        (let
            (
                (ofb:bool (UR_OpenForBusiness asset-id))
            )
            (enforce (!= toggle ofb) (format "Open for business is already {} for Asset {}" [toggle asset-id]))
        )
    )
    (defcap DEMIPAD|C>DEFINE-PRICE (asset-id:string price:object)
        @event
        (compose-capability (DEMIPAD|C>SECURE-ADMIN))
    )
    (defcap DEMIPAD|C>TOGGLE-RETRIEVAL (asset-id:string toggle:bool)
        @event
        (compose-capability (DEMIPAD|C>SECURE-ADMIN))
        (let
            (
                (rtr:bool (UR_Retrieval asset-id))
            )
            (enforce (!= toggle rtr) (format "Retrieval is already {} for Asset {}" [toggle asset-id]))
        )
    )
    (defcap DEMIPAD|C>FUEL-TRUE-FUNGIBLE (asset-id:string)
        @event
        (compose-capability (DEMIPAD|C>REGISTERED-ACCESS-BY-TYPE asset-id [true true]))
    )
    (defcap DEMIPAD|C>FUEL-ORTO-FUNGIBLE (asset-id:string)
        @event
        (compose-capability (DEMIPAD|C>REGISTERED-ACCESS-BY-TYPE asset-id [true false]))
    )
    (defcap DEMIPAD|C>FUEL-SEMI-FUNGIBLE (asset-id:string)
        @event
        (compose-capability (DEMIPAD|C>REGISTERED-ACCESS-BY-TYPE asset-id [false true]))
    )
    (defcap DEMIPAD|C>FUEL-NON-FUNGIBLE (asset-id:string)
        @event
        (compose-capability (DEMIPAD|C>REGISTERED-ACCESS-BY-TYPE asset-id [false false]))
    )
    (defcap DEMIPAD|C>RETRIEVE-TRUE-FUNGIBLE (asset-id:string)
        @event
        (compose-capability (DEMIPAD|C>RETRIEVAL-GATE asset-id))
        (compose-capability (DEMIPAD|C>REGISTERED-ACCESS-BY-TYPE asset-id [true true]))
    )
    (defcap DEMIPAD|C>RETRIEVE-ORTO-FUNGIBLE (asset-id:string)
        @event
        (compose-capability (DEMIPAD|C>RETRIEVAL-GATE asset-id))
        (compose-capability (DEMIPAD|C>REGISTERED-ACCESS-BY-TYPE asset-id [true false]))
    )
    (defcap DEMIPAD|C>RETRIEVE-SEMI-FUNGIBLE (asset-id:string)
        @event
        (compose-capability (DEMIPAD|C>RETRIEVAL-GATE asset-id))
        (compose-capability (DEMIPAD|C>REGISTERED-ACCESS-BY-TYPE asset-id [false true]))
    )
    (defcap DEMIPAD|C>RETRIEVE-NON-FUNGIBLE (asset-id:string)
        @event
        (compose-capability (DEMIPAD|C>RETRIEVAL-GATE asset-id))
        (compose-capability (DEMIPAD|C>REGISTERED-ACCESS-BY-TYPE asset-id [false false]))
    )
    (defcap DEMIPAD|C>REGISTERED-ACCESS-BY-TYPE (asset-id:string fungibility:[bool])
        (compose-capability (DEMIPAD|C>REGISTERED-ACCESS asset-id))
        (UEV_AssetFungibility asset-id fungibility)
    )
    (defcap DEMIPAD|C>REGISTERED-ACCESS (asset-id:string)
        (enforce-one
            (format "Only LPAD Admin or {} Owner|Creator may acces the Launchpad" [asset-id])
            [
                (enforce-guard (create-user-guard (CAP_Owner asset-id)))
                (enforce-guard GOV|MD_DEMIPAD)
            ]
        )
        (compose-capability (DEMIPAD|GOV))
        (compose-capability (SECURE))
    )
    (defun UEV_DepositDollarAmount (amount-in-dollars:decimal)
        (enforce
            (and
                (= (floor amount-in-dollars 24) amount-in-dollars)
                (> amount-in-dollars 0.0)
            )
            "Invalid Dollar Amount for Deposit"
        )
    )
    (defcap DEMIPAD|C>DEPOSIT (donor:string asset-id:string amount-in-dollars:decimal type:integer direct-injection:bool max-cost:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (iz-type:bool (contains type [0 1 2 3]))
                (iz-registered:bool (UR_CheckRegistration asset-id))
                (ofb:bool (UR_OpenForBusiness asset-id))
                (iz-sstoa:bool (UR_IzSSTOA asset-id))
                (iz-ouro:bool (UR_IzOURO asset-id))
            )
            (ref-DALOS::UEV_EnforceAccountType donor false)
            (enforce iz-registered (format "Asset {} is not registered to the Demiourgos Lauchpad. Deposit unallowed" [asset-id]))
            (UEV_DepositDollarAmount amount-in-dollars)
            (UEV_SlippageCost amount-in-dollars max-cost)
            (enforce iz-type "Invalid Deposit type")
            (if (not (or (= type 0) (= type 1)))
                (if (= type 2)
                    (enforce iz-sstoa "SSTOA Deposits must be turned on for exec")
                    (enforce iz-ouro "OURO Deposits must be turned on for exec")
                )
                true
            )
            (UEV_DirectInjection direct-injection)
            (enforce ofb (format "{} is not open for business, to allow deposits" [asset-id]))
            (compose-capability (DEMIPAD|GOV))
            (compose-capability (P|SECURE-CALLER))
        )
    )
    (defcap DEMIPAD|C>WITHDRAW (asset-id:string type:integer retrieval-amount:decimal destination:string )
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (iz-type:bool (contains type [1 2 3]))
            )
            (enforce iz-type "Invalid Withdrawal type")
            (enforce 
                (> retrieval-amount 0.0) 
                (format "There is nothing to retrieve for Asset-Id {} and Token Type {} ({})." 
                    [
                        asset-id
                        type
                        (if (= type 1) "WSTOA" (if (= type 2) "SSTOA" "OURO"))
                    ]
                )
            )
            (ref-DALOS::UEV_EnforceAccountType destination false)
            (compose-capability (DEMIPAD|C>REGISTERED-ACCESS asset-id))
        )
    )
    (defun CT_Namespace ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_NS_USE)
        )
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_EmptyCumulator ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )
    (defun UDC_Costs:object{DemiourgosLaunchpadV3.Costs} 
        (a:decimal b:decimal)
        {"pid"  : a
        ,"wstoa" : b}
    )
    (defun UDC_DEMIPAD|Holdings:object{DemiourgosLaunchpadV3.DEMIPAD|Holdings}
        (
            a:decimal b:decimal c:decimal d:decimal
            e:decimal f:decimal g:decimal
            h:bool i:bool
            j:[bool] k:bool l:object m:bool
        )
        {"total-dollarz-raised"         : a
        ,"total-wstoa-raised"            : b
        ,"total-sstoa-raised"            : c
        ,"total-ouro-raised"            : d
        ,"funds-wstoa"                   : e
        ,"funds-sstoa"                   : f
        ,"funds-ouro"                   : g
        ,"iz-sstoa"                      : h
        ,"iz-ouro"                      : i
        ,"fungibility"                  : j
        ,"open-for-business"            : k
        ,"price"                        : l
        ,"retrieval"                    : m
        }
    )
    (defun UDC_LaunchpadPrices:object{DemiourgosLaunchpadV3.DEMIPAD|Prices}
        (
            a:string b:string c:string d:string
            e:decimal f:decimal g:decimal h:decimal
            j:decimal k:decimal l:decimal
        )
        {"receiver-one"         : a
        ,"receiver-two"         : b
        ,"receiver-three"       : c
        ,"receiver-four"        : d
        ,"amount-one"           : e
        ,"amount-two"           : f
        ,"amount-three"         : g
        ,"amount-four"          : h
        ,"enviroment-amount"    : j
        ,"coding-amount"        : k
        ,"remainder-amount"     : l}
    )
    (defun UC_Type:string (asset-id:string fungibility:[bool])
        (cond
            ((= fungibility TF) "True Fungible")
            ((= fungibility OF) "Orto-Fungible")
            ((= fungibility SF) "Semi-Fungible")
            ((= fungibility NF) "Non-Fungible")
            ""
        )
    )
    (defun UC_GenerateRoyaltyIntervals:[object{DemiourgosLaunchpadV3.RoyaltyInterval}] ()
        (let* 
            (
                (first-interval-size:decimal 10000.0)
                (initial-increment:decimal 5000.0)
                (fee-decrement:decimal 3.0)
                (min-fee:decimal 3.0)
            )
            (fold
                (lambda 
                    (acc:[object{DemiourgosLaunchpadV3.RoyaltyInterval}] idx:integer)
                    (let* 
                        (
                            (start:decimal
                                (if (= idx 0)
                                    0.0
                                    (at "end" (at 0 (take -1 acc)))
                                )
                            )
                            (increment-velocity:decimal 
                                (if (= idx 0)
                                    0.0
                                    (+ initial-increment (* 100.0 (dec (- idx 1)))))
                                )
                            (prev-interval-size:decimal
                                (if (= idx 0)
                                    first-interval-size
                                    (-
                                        (at "end" (at 0 (take -1 acc)))
                                        (at "start" (at 0 (take -1 acc)))
                                    )
                                )
                            )
                            (increment:decimal (+ increment-velocity prev-interval-size))
                            (end:decimal 
                                (if (= idx 0)
                                    first-interval-size
                                    (+ start increment)
                                )
                            )
                            (fee-promille (- 150.0 (* fee-decrement (dec idx))))
                        )
                        (if (>= fee-promille min-fee)
                            (+ acc [{"start": start, "end": end, "fee-promille": fee-promille}])
                            acc
                        )
                    )
                )
                []
                (enumerate 0 49)
            )
        )
    )
    (defun UC_SlippageFactor:decimal (slippage:decimal)
        (+ 1.0 (/ slippage 100.0))
    )
    (defun UCv_ComputeDepositRoyalty:decimal (current-balance:decimal deposit-amount:decimal)
        (enforce (>= current-balance 0.0) "Current balance must be non-negative")
        (enforce (>= deposit-amount 0.0) "Deposit amount must be non-negative")
        (let* 
            (
                (deposit-start:decimal current-balance)
                (deposit-end:decimal (+ current-balance deposit-amount))
                (intervals:[object{DemiourgosLaunchpadV3.RoyaltyInterval}] (UC_GenerateRoyaltyIntervals))
                (last-interval:object{DemiourgosLaunchpadV3.RoyaltyInterval} (at (- (length intervals) 1) intervals) )
                (last-interval-end:decimal (at "end" last-interval))
                (min-fee:decimal (at "fee-promille" last-interval))
                (min-fee-rate:decimal (/ min-fee 1000.0))
            )
            (+
                (fold
                    (lambda (total-fee:decimal interval:object{DemiourgosLaunchpadV3.RoyaltyInterval})
                        (let 
                            (
                                (interval-start (at "start" interval))
                                (interval-end (at "end" interval))
                                (fee-rate (/ (at "fee-promille" interval) 1000.0))
                            )
                            (if (and (< deposit-start interval-end) (> deposit-end interval-start))
                                (+ 
                                    total-fee
                                    (* 
                                        fee-rate
                                        (- 
                                            (if (<= deposit-end interval-end) deposit-end interval-end)
                                            (if (>= deposit-start interval-start) deposit-start interval-start)
                                        )
                                    )
                                )
                                total-fee
                            )
                        )
                    )
                    0.0
                    intervals
                )
                (if (> deposit-end last-interval-end)
                    (* 
                        min-fee-rate
                        (- 
                            deposit-end 
                            (if (>= deposit-start last-interval-end) deposit-start last-interval-end)
                        )
                    )
                    0.0
                )
            )
        )
    )
    (defun UC_LaunchpadEnviromentSplit:[decimal] (amount-in-stoa:decimal)
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
            )
            (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit amount-in-stoa stoa-prec)
        )
    )
    (defun UR_LaunchpadState:object{DemiourgosLaunchpadV3.DEMIPAD|Properties} ()
        (read DEMIPAD|T|Properties PP)
    )
    (defun UR_DirectInjection:bool ()
        (at "direct-injection" (UR_LaunchpadState))
    )
    (defun UR_WSTOA:decimal ()
        (at "resident-wstoa" (UR_LaunchpadState))
    )
    (defun UR_SSTOA:decimal ()
        (at "resident-sstoa" (UR_LaunchpadState))
    )
    (defun UR_OURO:decimal ()
        (at "resident-ouro" (UR_LaunchpadState))
    )
    (defun UR_AssetState:object{DemiourgosLaunchpadV3.DEMIPAD|Holdings} (asset-id:string)
        (read DEMIPAD|T|Ledger asset-id)
    )
    (defun UR_TotalDollarzRaised:decimal (asset-id:string)
        (at "total-dollarz-raised" (read DEMIPAD|T|Ledger asset-id ["total-dollarz-raised"]))
    )
    (defun URv_TotalRaised:decimal (asset-id:string type:integer)
        (enforce (contains type [1 2 3]) "Invalid Read Type")
        (cond
            ((= type 1) (UR_TotalWSTOARaised asset-id))
            ((= type 2) (UR_TotalSSTOARaised asset-id))
            ((= type 3) (UR_TotalOURORaised asset-id))
            0.0
        )
    )
    (defun URv_Funds:decimal (asset-id:string type:integer)
        (enforce (contains type [1 2 3]) "Invalid Read Type")
        (cond
            ((= type 1) (UR_WSTOA|Funds asset-id))
            ((= type 2) (UR_SSTOA|Funds asset-id))
            ((= type 3) (UR_OURO|Funds asset-id))
            0.0
        )
    )
    (defun UR_TotalWSTOARaised:decimal (asset-id:string)
        (at "total-wstoa-raised" (read DEMIPAD|T|Ledger asset-id ["total-wstoa-raised"]))
    )
    (defun UR_TotalSSTOARaised:decimal (asset-id:string)
        (at "total-sstoa-raised" (read DEMIPAD|T|Ledger asset-id ["total-sstoa-raised"]))
    )
    (defun UR_TotalOURORaised:decimal (asset-id:string)
        (at "total-ouro-raised" (read DEMIPAD|T|Ledger asset-id ["total-ouro-raised"]))
    )
    (defun UR_WSTOA|Funds:decimal (asset-id:string)
        (at "funds-wstoa" (read DEMIPAD|T|Ledger asset-id ["funds-wstoa"]))
    )
    (defun UR_SSTOA|Funds:decimal (asset-id:string)
        (at "funds-sstoa" (read DEMIPAD|T|Ledger asset-id ["funds-sstoa"]))
    )
    (defun UR_OURO|Funds:decimal (asset-id:string)
        (at "funds-ouro" (read DEMIPAD|T|Ledger asset-id ["funds-ouro"]))
    )
    (defun UR_IzSSTOA:bool (asset-id:string)
        (with-default-read DEMIPAD|T|Ledger asset-id
            { "iz-sstoa" : false } { "iz-sstoa" := x } x)
    )
    (defun UR_IzOURO:bool (asset-id:string)
        (with-default-read DEMIPAD|T|Ledger asset-id
            { "iz-ouro" : false } { "iz-ouro" := x } x)
    )
    (defun UR_Fungibility:[bool] (asset-id:string)
        (at "fungibility" (read DEMIPAD|T|Ledger asset-id ["fungibility"]))
    )
    (defun UR_OpenForBusiness:bool (asset-id:string)
        (with-default-read DEMIPAD|T|Ledger asset-id
            { "open-for-business" : false } { "open-for-business" := x } x)
    )
    (defun UR_Price:object (asset-id:string)
        (at "price" (read DEMIPAD|T|Ledger asset-id ["price"]))
    )
    (defun UR_Retrieval:bool (asset-id:string)
        (at "retrieval" (read DEMIPAD|T|Ledger asset-id ["retrieval"]))
    )
    (defun UR_CheckRegistration:bool (asset-id:string)
        (try
            false
            (with-read DEMIPAD|T|Ledger asset-id 
                { "price" := dummy }
                true
            )
        )
    )
    (defun URC_Prices:object{DemiourgosLaunchpadV3.DEMIPAD|Prices} 
        (asset-id:string amount-in-dollars:decimal type:integer)
        (let
            (
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (sstoa-id:string (ref-DALOS::UR_SilverStoaID))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (wstoa-prec:integer (ref-DPTF::UR_Decimals wstoa-id))
                (sstoa-prec:integer (ref-DPTF::UR_Decimals sstoa-id))
                (ouro-prec:integer (ref-DPTF::UR_Decimals ouro-id))
                (total-dollarz-raised:decimal (UR_TotalDollarzRaised asset-id))
                (deposit-royalty:decimal (UCv_ComputeDepositRoyalty total-dollarz-raised amount-in-dollars))
                (five-percent-dollarz:decimal (floor (/ deposit-royalty 3.0) 5))
                (ten-percent-dollarz:decimal (- deposit-royalty five-percent-dollarz))
                (remainder-percent-dollarz:decimal (- amount-in-dollars deposit-royalty))
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (wstoa-pid:decimal (ref-SWPI::URC_TokenDollarPrice wstoa-id stoa-pid))
                (sstoa-pid:decimal (ref-SWPI::URC_TokenDollarPrice sstoa-id stoa-pid))
                (ouro-pid:decimal (ref-SWPI::URC_OuroPrimordialPrice))
                (five-percent-dollarz-as-stoa:decimal (floor (/ five-percent-dollarz wstoa-pid) wstoa-prec))
                (env-split:[decimal] (UC_LaunchpadEnviromentSplit five-percent-dollarz-as-stoa))
                (type-pid:decimal 
                    (if (or (= type 0) (= type 1))
                        wstoa-pid
                        (if (= type 2)
                            sstoa-pid
                            ouro-pid
                        )
                    )
                )
                (type-prec:integer
                    (if (or (= type 0) (= type 1))
                        wstoa-prec
                        (if (= type 2)
                            sstoa-prec
                            ouro-prec
                        )
                    )
                )
            )
            (UDC_LaunchpadPrices
                (ref-DALOS::UR_AccountStoa (ref-DALOS::GOV|DALOS|SC_NAME))      
                (ref-DALOS::UR_AccountStoa (at 2 (ref-DALOS::UR_DemiurgoiID)))  
                (ref-DALOS::UR_AccountStoa (at 1 (ref-DALOS::UR_DemiurgoiID)))  
                (ref-DALOS::UR_AccountStoa (ref-DALOS::GOV|OUROBOROS|SC_NAME))  
                (at 0 env-split)
                (at 1 env-split)
                (at 2 env-split)
                (at 3 env-split)
                five-percent-dollarz-as-stoa
                (floor (/ ten-percent-dollarz type-pid) type-prec)
                (floor (/ remainder-percent-dollarz type-pid) type-prec)
            )
        )
    )
    (defun URC_Acquire:[string]
        (buyer:string asset-id:string buy-amount-in-dollarz:decimal type:integer slippage:decimal)
        []
    )
    (defun URCi_Deposit:object{IgnisCollectorV4.OutputCumulator}
        (donor:string asset-id:string amount-in-dollars:decimal type:integer direct-injection:bool)
        (UEV_DepositDollarAmount amount-in-dollars)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (prices:object{DemiourgosLaunchpadV3.DEMIPAD|Prices} (URC_Prices asset-id amount-in-dollars type))
                (working-id:string
                    (if (or (= type 0) (= type 1))
                        (ref-DALOS::UR_WrappedStoaID)
                        (if (= type 2)
                            (ref-DALOS::UR_SilverStoaID)
                            (ref-DALOS::UR_OuroborosID)
                        )
                    )
                )
                (env:decimal (at "enviroment-amount" prices))
                (non-enviroment:decimal (+ (at "coding-amount" prices) (at "remainder-amount" prices)))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (if (= type 0)
                        (ref-LIQUID::URCi_WrapStoa donor non-enviroment)
                        EOC
                    )
                    (if (= type 1)
                        (ref-LIQUID::URCi_UnwrapStoa donor env)
                        EOC
                    )
                    (if (not direct-injection)
                        (ref-TFT::URCi_Transfer working-id donor DEMIPAD|SC_NAME non-enviroment)
                        EOC
                    )
                ]
                []
            )
        )
    )
    (defun URCi_TransmitSemiFungibles:object{IgnisCollectorV4.OutputCumulator}
        (client:string asset-id:string nonces:[integer] amounts:[integer] fuel-or-retrieve:bool)
        (URCi_TransmitCollectables client asset-id true nonces amounts fuel-or-retrieve)
    )
    (defun URCi_TransmitNonFungibles:object{IgnisCollectorV4.OutputCumulator}
        (client:string asset-id:string nonces:[integer] amounts:[integer] fuel-or-retrieve:bool)
        (URCi_TransmitCollectables client asset-id false nonces amounts fuel-or-retrieve)
    )
    (defun URCi_TransmitCollectables:object{IgnisCollectorV4.OutputCumulator}
        (client:string asset-id:string son:bool nonces:[integer] amounts:[integer] fuel-or-retrieve:bool)
        (let
            (
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (lpad:string DEMIPAD|SC_NAME)
            )
            (if fuel-or-retrieve
                (ref-DPDC-T::URCi_MultiTransferCumulator [asset-id] [son] client lpad [nonces] [amounts])
                (ref-DPDC-T::URCi_MultiTransferCumulator [asset-id] [son] lpad client [nonces] [amounts])
            )
        )
    )
    (defun CAP_Acquire
        (buyer:string asset-id:string buy-amount-in-dollarz:decimal type:integer)
        [buyer asset-id buy-amount-in-dollarz type]
        "CAP_Acquire is a no-op: the native movers are unmanaged"
    )
    (defun UEV_AssetFungibility (asset-id:string fungibility-to-check:[bool])
        (let
            (
                (type:string (UC_Type asset-id fungibility-to-check))
                (fungibility:[bool] (UR_Fungibility asset-id))
            )
            (enforce (= fungibility fungibility-to-check) (format "ID {} fungibility as {} is invalid" [asset-id type]))
        )
    )
    (defun UEV_Fungibility (fungibility:[bool])
        (let
            (
                (l:integer (length fungibility))
            )
            (enforce (= l 2) "Invalid Fungibility variable")
        )
    )
    (defun UEV_DirectInjection (direct-injection:bool)
        (enforce (not direct-injection) "Direct Injection is not yet available")
    )
    (defun UEV_SlippageCost (amount-in-dollars:decimal max-cost:decimal)
        (enforce
            (or (< max-cost 0.0) (<= amount-in-dollars max-cost))
            (format "Slippage: live cost {} exceeds the accepted maximum {}" [amount-in-dollars max-cost])
        )
    )
    (defun CAP_Owner (asset-id:string)
        (let
            (
                (fungibility:[bool] (UR_Fungibility asset-id))
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (cond
                ((= fungibility TF) (ref-DPTF::CAP_Owner asset-id))
                ((= fungibility OF) (ref-DPOF::CAP_Owner asset-id))
                ((= fungibility SF) (ref-DPDC::CAP_OwnerOrCreator asset-id true))
                ((= fungibility NF) (ref-DPDC::CAP_OwnerOrCreator asset-id false))
                true
            )
        )
    )
    (defun XI_RegisterAsset (asset-id:string fungibility:[bool])
        (require-capability (SECURE))
        (insert DEMIPAD|T|Ledger asset-id 
            (UDC_DEMIPAD|Holdings 
                0.0 0.0 0.0 0.0
                0.0 0.0 0.0
                false false
                fungibility false {} false
            )
        )
    )
    (defun XI_U|TotalDollarzRaised (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"total-dollarz-raised" : value})
    )
    (defun XI_U|TotalRaised (asset-id:string value:decimal type:integer)
        (cond
            ((= type 1) (XI_U|TotalWSTOARaised asset-id value))
            ((= type 2) (XI_U|TotalSSTOARaised asset-id value))
            ((= type 3) (XI_U|TotalOURORaised asset-id value))
            true
        )
    )
    (defun XI_U|Funds (asset-id:string value:decimal type:integer)
        (cond
            ((= type 1) (XI_U|FundsWSTOA asset-id value))
            ((= type 2) (XI_U|FundsSSTOA asset-id value))
            ((= type 3) (XI_U|FundsOURO asset-id value))
            true
        )
    )
    (defun XI_U|TotalWSTOARaised (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"total-wstoa-raised" : value})
    )
    (defun XI_U|TotalSSTOARaised (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"total-sstoa-raised" : value})
    )
    (defun XI_U|TotalOURORaised (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"total-ouro-raised" : value})
    )
    (defun XI_U|FundsWSTOA (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"funds-wstoa" : value})
    )
    (defun XI_U|FundsSSTOA (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"funds-sstoa" : value})
    )
    (defun XI_U|FundsOURO (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"funds-ouro" : value})
    )
    (defun XI_U|OpenForBusiness (asset-id:string toggle:bool)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"open-for-business" : toggle})
    )
    (defun XI_U|Price (asset-id:string price:object)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"price" : price})
    )
    (defun XI_U|Retrieval (asset-id:string retrieval:bool)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"retrieval" : retrieval})
    )
    (defun XI_W|DirectInjection (value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Properties PP {"direct-injection" : value})
    )
    (defun XI_U|WSTOA (value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Properties PP {"resident-wstoa" : value})
    )
    (defun XI_U|SSTOA (value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Properties PP {"resident-sstoa" : value})
    )
    (defun XI_U|OURO (value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Properties PP {"resident-ouro" : value})
    )
    (defun XI_SatisfyEnviroment (donor:string prices:object{DemiourgosLaunchpadV3.DEMIPAD|Prices})
        (require-capability (SECURE))
        (let
            (
                (ref-coin:module{stoa-ns.stoic-fungible-v1} coin)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (donor-stoa:string (ref-DALOS::UR_AccountStoa donor))
            )
            (ref-coin::C_Transmit donor-stoa (at "receiver-one" prices)    (at "amount-one" prices))     
            (ref-coin::C_Transmit donor-stoa (at "receiver-two" prices)    (at "amount-two" prices))     
            (ref-coin::C_Transmit donor-stoa (at "receiver-three" prices)  (at "amount-three" prices))   
            (ref-coin::C_Transmit donor-stoa (at "receiver-four" prices)   (at "amount-four" prices))    
        )
    )
    (defun XI_DepositResidents (prices:object{DemiourgosLaunchpadV3.DEMIPAD|Prices} type:integer)
        (require-capability (SECURE))
        (with-capability (SECURE)
            (let
                (
                    (v0:decimal (at "coding-amount" prices))
                    (v1:decimal (UR_WSTOA))
                    (v2:decimal (UR_SSTOA))
                    (v3:decimal (UR_OURO))
                )
                (if (or (= type 0) (= type 1))
                    (XI_U|WSTOA (+ v0 v1))
                    (if (= type 2)
                        (XI_U|SSTOA (+ v0 v2))
                        (XI_U|OURO (+ v0 v3))
                    )
                )
            )
        ) 
    )
    (defun XI_DepositForAsset 
        (asset-id:string amount-in-dollars:decimal remainder:decimal type:integer)
        (let
            (
                (used-type:integer (if (= type 0) 1 type))
            )
            (XI_U|TotalDollarzRaised asset-id (+ (UR_TotalDollarzRaised asset-id) amount-in-dollars))
            (XI_U|TotalRaised asset-id (+ remainder (URv_TotalRaised asset-id used-type)) used-type)
            (XI_U|Funds asset-id (+ remainder (URv_Funds asset-id used-type)) used-type)
        )
    )
    (defun XI_TransmitCollectables:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string asset-id:string son:bool nonces:[integer] amounts:[integer] fuel-or-retrieve:bool)
        (require-capability (SECURE))
        (let
            (
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (lpad:string DEMIPAD|SC_NAME)
            )
            (if fuel-or-retrieve
                (if son
                    (with-capability (DEMIPAD|C>FUEL-SEMI-FUNGIBLE asset-id)
                        (ref-DPDC-T::C_Transfer patron executor lpad [asset-id] [son] [nonces] [amounts] true)
                    )
                    (with-capability (DEMIPAD|C>FUEL-NON-FUNGIBLE asset-id)
                        (ref-DPDC-T::C_Transfer patron executor lpad [asset-id] [son] [nonces] [amounts] true)
                    )
                )
                (if son
                    (with-capability (DEMIPAD|C>RETRIEVE-SEMI-FUNGIBLE asset-id)
                        (ref-DPDC-T::C_Transfer patron lpad executor [asset-id] [son] [nonces] [amounts] true)
                    )
                    (with-capability (DEMIPAD|C>RETRIEVE-NON-FUNGIBLE asset-id)
                        (ref-DPDC-T::C_Transfer patron lpad executor [asset-id] [son] [nonces] [amounts] true)
                    )
                )
            )
        )
    )
    (defun A_RegisterAssetToLaunchpad (patron:string executor:string asset-id:string fungibility:[bool])
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (DEMIPAD|C>REGISTER asset-id fungibility)
            (XI_RegisterAsset asset-id fungibility)
            (format "{} {} registered succesfuly to Demiourgos Launchpad!" [(UC_Type asset-id fungibility) asset-id])
        )
    )
    (defun A_ToggleOpenForBusiness (patron:string executor:string asset-id:string toggle:bool)
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (DEMIPAD|C>TOGGLE-SALE asset-id toggle)
            (XI_U|OpenForBusiness asset-id toggle)
            (format "Asset {} sale succesfully toggled to {}" [asset-id toggle])
        )
    )
    (defun A_DefinePrice (patron:string executor:string asset-id:string price:object)
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (DEMIPAD|C>DEFINE-PRICE asset-id price)
            (XI_U|Price asset-id price)
            (format "Asset {} price succesfully updated with the Price Object {}" [asset-id price])
        )
    )
    (defun A_ToggleRetrieval (patron:string executor:string asset-id:string toggle:bool)
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (DEMIPAD|C>TOGGLE-RETRIEVAL asset-id toggle)
            (XI_U|Retrieval asset-id toggle)
            (format "Asset {} Retrieval succesfuly set to {}" [asset-id toggle])
        )
    )
    (defun C_Deposit:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string asset-id:string amount-in-dollars:decimal type:integer direct-injection:bool max-cost:decimal)
        (P|UEV_IMC)
        (with-capability (DEMIPAD|C>DEPOSIT executor asset-id amount-in-dollars type direct-injection max-cost)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                    (prices:object{DemiourgosLaunchpadV3.DEMIPAD|Prices}  (URC_Prices asset-id amount-in-dollars type))
                    (working-id:string
                        (if (or (= type 0) (= type 1))
                            (ref-DALOS::UR_WrappedStoaID)
                            (if (= type 2)
                                (ref-DALOS::UR_SilverStoaID)
                                (ref-DALOS::UR_OuroborosID)
                            )
                        )
                    )
                    (env:decimal (at "enviroment-amount" prices))
                    (cod:decimal (at "coding-amount" prices))
                    (rem:decimal (at "remainder-amount" prices))
                    (non-enviroment:decimal (+ cod rem))
                    (ico1:object{IgnisCollectorV4.OutputCumulator}
                        (if (= type 0)
                            (ref-LIQUID::C_WrapStoa patron executor non-enviroment)
                            EOC
                        )
                    )
                    (ico2:object{IgnisCollectorV4.OutputCumulator}
                        (if (= type 1)
                            (ref-LIQUID::C_UnwrapStoa patron executor env)
                            EOC
                        )
                    )
                    (ico3:object{IgnisCollectorV4.OutputCumulator}
                        (if (not direct-injection)
                            (ref-TFT::C_Transfer patron executor DEMIPAD|SC_NAME working-id non-enviroment true)
                            EOC
                        )
                    )
                )
                (XI_SatisfyEnviroment executor prices)
                (if (not direct-injection)
                    (XI_DepositResidents prices type)
                    true
                )
                (if (not direct-injection)
                    (XI_DepositForAsset asset-id amount-in-dollars rem type)
                    true
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [])
            )
        )
    )
    (defun C_Withdraw
        (patron:string executor:string asset-id:string type:integer destination:string)
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS-X:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS-X::CAP_EnforceAccountOwnership executor)
        )
        (let
            (
                (retrieval-amount:decimal (URv_Funds asset-id type))
            )
            (with-capability (DEMIPAD|C>WITHDRAW asset-id type retrieval-amount destination)
                (let
                    (
                        (ref-DALOS:module{OuronetDalosV4} DALOS)
                        (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                        (working-id:string
                            (if (= type 1)
                                (ref-DALOS::UR_WrappedStoaID)
                                (if (= type 2)
                                    (ref-DALOS::UR_SilverStoaID)
                                    (ref-DALOS::UR_OuroborosID)
                                )
                            )
                        )
                    )
                    (ref-TS01-C1::DPTF|C_Transfer patron DEMIPAD|SC_NAME destination working-id retrieval-amount true)
                    (XI_U|Funds asset-id 0.0 type)
                )
            )
        )
    )
    (defun C_TransmitTrueFungible (patron:string executor:string asset-id:string amount:decimal fuel-or-retrieve:bool)
        (P|UEV_IMC)
        (let
            (
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                (lpad:string DEMIPAD|SC_NAME)
            )
            (if fuel-or-retrieve
                (with-capability (DEMIPAD|C>FUEL-TRUE-FUNGIBLE asset-id)
                    (ref-TS01-C1::DPTF|C_Transfer patron executor lpad asset-id amount true)
                )
                (with-capability (DEMIPAD|C>RETRIEVE-TRUE-FUNGIBLE asset-id)
                    (ref-TS01-C1::DPTF|C_Transfer patron lpad executor asset-id amount true)
                )
            )
        )
    )
    (defun C_TransmitOrtoFungible (patron:string executor:string asset-id:string nonces:[integer] fuel-or-retrieve:bool)
        (P|UEV_IMC)
        (let
            (
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                (lpad:string DEMIPAD|SC_NAME)
            )
            (if fuel-or-retrieve
                (with-capability (DEMIPAD|C>FUEL-ORTO-FUNGIBLE asset-id)
                    (ref-TS01-C1::DPOF|C_Transfer patron executor lpad asset-id nonces true)
                )
                (with-capability (DEMIPAD|C>RETRIEVE-ORTO-FUNGIBLE asset-id)
                    (ref-TS01-C1::DPOF|C_Transfer patron lpad executor asset-id nonces true)
                )
            )
        )
    )
    (defun C_TransmitSemiFungibles:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string asset-id:string nonces:[integer] amounts:[integer] fuel-or-retrieve:bool)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_TransmitCollectables patron executor asset-id true nonces amounts fuel-or-retrieve)
        )
    )
    (defun C_TransmitNonFungibles:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string asset-id:string nonces:[integer] amounts:[integer] fuel-or-retrieve:bool)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_TransmitCollectables patron executor asset-id false nonces amounts fuel-or-retrieve)
        )
    )
)


;; --- tables for 00_Demipad.pact (4 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table DEMIPAD|T|Ledger)
;; (create-table DEMIPAD|T|Properties)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/01_ANK.pact ==============
;; AcquisitionAnchorsV4: already deployed and unchanged -- see LIVE_INTERFACES

(module AQP-ANK GOV
    (implements OuronetPolicyV2)
    (implements AcquisitionAnchorsV4)
    (defconst GOV|MD_AQP-ANK                            (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|ANK_ADMIN)))
    (defcap GOV|ANK_ADMIN ()                            (enforce-guard GOV|MD_AQP-ANK))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|AqpKey ()
        (+ (CT_Namespace) ".dh_sc_aqp-keyset")
    )
    (defun GOV|AQP|SC_NAME ()
        (at 0 ["Σ.ЖřÎzэóΣQз3ÌĄăådìÜλÅË9γğ7χûПæ0₳ПûÖŞrĄθXtFìмkщsGвÅgλąÇπЩAĚЭDíéαэБùđáżñИïПÆΣтцξsηåäялÃБц¢r6ÁíäзуμþĄĐЫîÉAćýìЧыQPнŁзßξĂйjay£üѺçRЫfУQșÏΠÜqîÔĄťß6ЗSρŠeΦñëdmûΦøШâΞýκъиřк"])
    )
    (defun GOV|AQP|PBL ()
        (at 0 ["9G.632vHq208xaznBw9AfwrFGmLBqkr7tqEzf2Msq389xqEknmfAk8qI5MM1MaszdgMtEBpo6rbuC09Do7F6pjc91jzy3JxI6fjCkyuIbDpDD5i8CxeCBL0dKdDu3d2uAAwl6wE6npnm4Mjxx6JhiFq1sKddsGjLH9BjHF0ljtegHrn39qIADru76Ftr9Kgxh6Ds2aj4EufG07uK9sFG38ej5vooDMr0wp8alqGdnIiJxbhmwEKEg44l8pI5LDq2EotoM2jq86x1EJ5hM4wkfhtq4ye610tkAMIdLrDD87Euk14aJgMwnrLmytzcCc3Kakrnhs8Jxy5dFeowGxzlx1bGHqfwEen0pLcd6nl9udGE9hfFucLjM1seKzv542nwzz5jrpKmvzebI4BLK00Br1ocvxs4uor2nEv2Fng1l6qAiLcbv0hMnbLDEEcLpF1bD55gw55of7H2c3ieozahorkuCe5FEkAkEAhcGwJ35HCletrbcn2Ebo0fsD0tf2zxKsbzinpcJCtpv4EF4AyyhwD1LbtEd6qsEbgyJkA2DqdGBE5Fuqudzf8082Ei88d"])
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|ANK|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|ANK|CALLER))
        (compose-capability (SECURE))
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        (with-default-read P|MT P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := mp}
            mp
        )
    )
    (defun P|UEV_IMC ()
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
            )
            (ref-U|G::UEV_Any (P|UR_IMP))
        )
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        (with-capability (GOV|ANK_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|ANK_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" :
                            (if (contains policy-guard mp)
                                mp
                                (ref-U|LST::UC_AppL mp policy-guard)
                            )
                        }
                    )
                )
            )
        )
    )
    (defun P|A_RemoveIMP (policy-guard:guard)
        (with-capability (GOV|ANK_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (!= policy-guard dg) "The module's own SECURE seed cannot be revoked")
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" : (ref-U|LST::UC_RemoveItem mp policy-guard)}
                    )
                )
            )
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        (with-capability (GOV|ANK_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (contains dg policy-guards) "The module's own SECURE seed must be present")
                (write P|MT P|I
                    {"m-policies" : (distinct policy-guards)}
                )
            )
        )
    )
    (defun P|A_Define ()
        true
    )
    (defconst AQP|SC_KEY                                (GOV|AqpKey))
    (defconst AQP|SC_NAME                               (GOV|AQP|SC_NAME))
    (defconst BAR                                       (CT_Bar))
    (defconst E-ANK
        {"promile"                  : 0.0
        ,"ouronet-account"          : BAR
        ,"anchor-id"                : BAR}
    )
    (defconst CT_ANK_PRECISION:integer                  3)          
    (defconst CT_ANK_MIN_PROMILE:decimal                1.0)        
    (defconst CT_ANK_MAX_PROMILE:decimal                10000.0)    
    (defconst CT_ANK_LP_PREFIXES:[string]               ["S|" "W|" "P|"])
    (defconst CT_ANK_MIN_DPTF_AMOUNT:decimal            1000.0)     
    (defconst CT_ANK_MAX_DPTF_AMOUNT:decimal            1000000.0)  
    (deftable ANK|T|Anchor:{AcquisitionSchemasV10.ANK|Schema})                        
    (deftable ANK|T|BoostClass:{AcquisitionSchemasV10.ANK|BoostClass})                
    (deftable ANK|T|AssetAnchors:{AcquisitionSchemasV10.ANK|AssetAnchors})            
    (deftable ANK|T|BoostClassScoreLinks:{AcquisitionSchemasV10.ANK|BoostClassScoreLinks}) 
    (deftable ANK|T|Anchors:{AcquisitionSchemasV10.ANK|UserSchema})                   
    (deftable ANK|T|UserBoost:{AcquisitionSchemasV10.ANK|UserBoostSchema})            
    (defcap SECURE ()
        true
    )
    (defcap ANK|C>BUMP-BOOST-CLASS-LINKS (boost-class-id:string)
        (compose-capability (SECURE))
    )
    (defcap ANK|XE>SWEEP ()
        (compose-capability (SECURE))
    )
    (defcap AQP|GOV ()
        true
    )
    (defcap ANK|C>UPDATE-DPTF (account:string dptf-id:string total-dptf-amount:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (enforce (>= total-dptf-amount 0.0) "total-dptf-amount must be non-negative")
            (ref-DALOS::UEV_EnforceAccountExists account)
            (ref-DPTF::UEV_id dptf-id)
            (if (> total-dptf-amount 0.0)
                (ref-DPTF::UEV_Amount dptf-id total-dptf-amount)
                true
            )
        )
        (compose-capability (SECURE))
    )
    (defcap ANK|C>UPDATE-DPSF (account:string dpsf-id:string nonces:[integer])
        @event
        (compose-capability (ANK|C>UPDATE-DPDC account dpsf-id nonces true))
    )
    (defcap ANK|C>UPDATE-DPNF (account:string dpnf-id:string nonces:[integer])
        @event
        (compose-capability (ANK|C>UPDATE-DPDC account dpnf-id nonces false))
    )
    (defcap ANK|C>UPDATE-DPDC (account:string asset-id:string nonces:[integer] son:bool)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-DALOS::UEV_EnforceAccountExists account)
            (ref-DPDC::UEV_NonceMapper asset-id son nonces)
        )
        (compose-capability (SECURE))
    )
    (defcap ANK|C>REVOKE-BOOST-CLASS (boost-class-id:string)
        @event
        (let
            (
                (bc:object{AcquisitionSchemasV10.ANK|BoostClass} (UR_BC|Data boost-class-id))
            )
            (enforce (= (at "anchors" bc) 0) (format "{} BoostClass {} not empty" [E-ANK boost-class-id]))
            (enforce (at "class-active" bc) (format "{} BoostClass {} already inactive" [E-ANK boost-class-id]))
        )
        (compose-capability (SECURE))
    )
    (defcap ANK|C>ISSUE-DPTF
        (executor:string anchor-name:string dptf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dptf-amount:decimal)
        @event
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-U|ATS::UEV_AutostakeIndex anchor-name)
            (ref-DPTF::UEV_id dptf-id)
            (ref-DPTF::UEV_Amount dptf-id dptf-amount)
            (enforce
                (and (>= dptf-amount CT_ANK_MIN_DPTF_AMOUNT) (<= dptf-amount CT_ANK_MAX_DPTF_AMOUNT))
                "TF anchor denominated amount (dptf-amount) must be within [1000, 1,000,000]"
            )
            (if acnoi
                (ref-U|ATS::UEV_AutostakeIndex boost-class-name-or-id)
                true
            )
            (UEV_Promile anchor-precision anchor-promile)
            (CAP_TF|Owner dptf-id)
            (UEV_ExecutorIzAssetAuthority executor dptf-id [true true])
            (if acnoi
                (UEV_AssetAnchorCap dptf-id)
                (UEV_IssueAnchor dptf-id boost-class-name-or-id)
            )
            (compose-capability (SECURE))
        )
    )
    (defcap ANK|C>ISSUE-DPSF
        (executor:string anchor-name:string dpsf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpsf-nonce:integer)
        @event
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-U|ATS::UEV_AutostakeIndex anchor-name)
            (ref-DPDC::UEV_id dpsf-id true)
            (ref-DPDC::UEV_Nonce dpsf-id true dpsf-nonce)
            (ref-DPDC::CAP_OwnerOrCreator dpsf-id true)
            (UEV_ExecutorIzAssetAuthority executor dpsf-id [false true])
            (if acnoi
                (ref-U|ATS::UEV_AutostakeIndex boost-class-name-or-id)
                true
            )
            (UEV_Promile anchor-precision anchor-promile)
            (if acnoi
                (UEV_AssetAnchorCap dpsf-id)
                (UEV_IssueAnchor dpsf-id boost-class-name-or-id)
            )
            (compose-capability (SECURE))
        )
    )
    (defcap ANK|C>ISSUE-DPNF
        (executor:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-trait-key:string dpnf-trait-value:string)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (meta-data:object
                    (ref-DPDC::UR_N|RawMetaData
                        (ref-DPDC::UR_NativeNonceData dpnf-id false 1)
                    )
                )
                (iz-key-present:bool (contains dpnf-trait-key meta-data))
                (l:integer (length dpnf-trait-value))
            )
            (enforce
                (fold (and) true 
                    [
                        iz-key-present
                        (>= l 2)
                        (<= l 256)
                        (!= dpnf-trait-value BAR)
                    ]
                )
                "Invalid Non-Fungible Key or Invalid Promile DPNF Trait-Value"
            )
            (compose-capability (ANK|XI>ISSUE-DPNF-COMMON executor anchor-name dpnf-id acnoi boost-class-name-or-id anchor-precision anchor-promile))
        )
    )
    (defcap ANK|C>ISSUE-DPNF-SET
        (executor:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-nonce-class:integer)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (classes-used:integer (ref-DPDC::UR_SetClassesUsed dpnf-id false))
            )
            (enforce
                (and (>= dpnf-nonce-class 0) (<= dpnf-nonce-class classes-used))
                (format "Invalid DPNF nonce-class {} for collection {}." [dpnf-nonce-class dpnf-id])
            )
            (compose-capability (ANK|XI>ISSUE-DPNF-COMMON executor anchor-name dpnf-id acnoi boost-class-name-or-id anchor-precision anchor-promile))
        )
    )
    (defcap ANK|XI>ISSUE-DPNF-COMMON
        (executor:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-DPDC::CAP_OwnerOrCreator dpnf-id false)
            (UEV_ExecutorIzAssetAuthority executor dpnf-id [false false])
            (ref-U|ATS::UEV_AutostakeIndex anchor-name)
            (ref-DPDC::UEV_id dpnf-id false)
            (if acnoi
                (ref-U|ATS::UEV_AutostakeIndex boost-class-name-or-id)
                true
            )
            (UEV_Promile anchor-precision anchor-promile)
            (if acnoi
                (UEV_AssetAnchorCap dpnf-id)
                (UEV_IssueAnchor dpnf-id boost-class-name-or-id)
            )
            (compose-capability (SECURE))
        )
    )
    (defcap ANK|C>REVOKE (executor:string anchor-id:string)
        @event
        (UEV_LiveAnchor anchor-id)
        (CAP_Owner anchor-id)
        (UEV_ExecutorIzAnchorAuthority executor anchor-id)
        (enforce
            (= (UR_BC|ScoreLinkCount (UR_ANK|BoostClassId anchor-id)) 0)
            "Anchor's BoostClass is in use by a score — revoke locked until scores are vacated/unlinked"
        )
        (compose-capability (SECURE))
    )
    (defcap ANK|XE>SWEEP-REVOKE (anchor-id:string)
        (UEV_LiveAnchor anchor-id)
        (CAP_Owner anchor-id)
        (compose-capability (SECURE))
    )
    (defcap ANK|C>REVOKE-BOOST-CLASS-ENTRY (boost-class-id:string)
        @event
        (compose-capability (ANK|C>REVOKE-BOOST-CLASS boost-class-id))
    )
    (defun CT_Namespace ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_NS_USE)
        )
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UDC_ANK|Schema:object{AcquisitionSchemasV10.ANK|Schema}
        (a:string b:[bool] c:string d:integer e:bool f:decimal g:decimal h:integer i:string j:string k:integer l:string)
        {"ank-asset"            : a
        ,"ank-fungibility"      : b
        ,"boost-class-id"       : c
        ,"ank-precision"        : d
        ,"ank-active"           : e
        ,"ank-promile"          : f
        ,"dptf-amount"          : g
        ,"dpsf-nonce"           : h
        ,"dpnf-trait-key"       : i
        ,"dpnf-trait-value"     : j
        ,"dpnf-nonce-class"     : k
        ,"anchor-id"            : l}
    )
    (defun UDC_BoostClass:object{AcquisitionSchemasV10.ANK|BoostClass}
        (a:string b:string c:string d:string e:string f:string g:string h:integer i:bool j:string k:string)
        {"anchor-primary"       : a
        ,"anchor-secondary"     : b
        ,"anchor-tertiary"      : c
        ,"anchor-quaternary"    : d
        ,"anchor-quinary"       : e
        ,"anchor-senary"        : f
        ,"anchor-septenary"     : g
        ,"anchors"              : h
        ,"class-active"         : i
        ,"boost-class-id"       : j
        ,"class-owner"          : k}
    )
    (defun UDC_EmptyInternalGroup:object{AcquisitionSchemasV10.ANK|InternalGroup} ()
        {"anchor-primary"       : BAR
        ,"anchor-secondary"     : BAR
        ,"anchor-tertiary"      : BAR
        ,"anchor-quaternary"    : BAR
        ,"anchor-quinary"       : BAR
        ,"anchor-senary"        : BAR
        ,"anchor-septenary"     : BAR
        ,"anchors"              : 0}
    )
    (defun UDC_IG|WithAddedAnchor:object{AcquisitionSchemasV10.ANK|InternalGroup}
        (ig:object{AcquisitionSchemasV10.ANK|InternalGroup} new-anchor-id:string)
        (let
            (
                (a1:string (at "anchor-primary" ig))
                (a2:string (at "anchor-secondary" ig))
                (a3:string (at "anchor-tertiary" ig))
                (a4:string (at "anchor-quaternary" ig))
                (a5:string (at "anchor-quinary" ig))
                (a6:string (at "anchor-senary" ig))
                (a7:string (at "anchor-septenary" ig))
                (n:integer (at "anchors" ig))
            )
            (cond
                ((= a1 BAR) {"anchor-primary": new-anchor-id, "anchor-secondary": a2, "anchor-tertiary": a3, "anchor-quaternary": a4, "anchor-quinary": a5, "anchor-senary": a6, "anchor-septenary": a7, "anchors": (+ n 1)})
                ((= a2 BAR) {"anchor-primary": a1, "anchor-secondary": new-anchor-id, "anchor-tertiary": a3, "anchor-quaternary": a4, "anchor-quinary": a5, "anchor-senary": a6, "anchor-septenary": a7, "anchors": (+ n 1)})
                ((= a3 BAR) {"anchor-primary": a1, "anchor-secondary": a2, "anchor-tertiary": new-anchor-id, "anchor-quaternary": a4, "anchor-quinary": a5, "anchor-senary": a6, "anchor-septenary": a7, "anchors": (+ n 1)})
                ((= a4 BAR) {"anchor-primary": a1, "anchor-secondary": a2, "anchor-tertiary": a3, "anchor-quaternary": new-anchor-id, "anchor-quinary": a5, "anchor-senary": a6, "anchor-septenary": a7, "anchors": (+ n 1)})
                ((= a5 BAR) {"anchor-primary": a1, "anchor-secondary": a2, "anchor-tertiary": a3, "anchor-quaternary": a4, "anchor-quinary": new-anchor-id, "anchor-senary": a6, "anchor-septenary": a7, "anchors": (+ n 1)})
                ((= a6 BAR) {"anchor-primary": a1, "anchor-secondary": a2, "anchor-tertiary": a3, "anchor-quaternary": a4, "anchor-quinary": a5, "anchor-senary": new-anchor-id, "anchor-septenary": a7, "anchors": (+ n 1)})
                ((= a7 BAR) {"anchor-primary": a1, "anchor-secondary": a2, "anchor-tertiary": a3, "anchor-quaternary": a4, "anchor-quinary": a5, "anchor-senary": a6, "anchor-septenary": new-anchor-id, "anchors": (+ n 1)})
                ig
            )
        )
    )
    (defun UDC_IG|WithRemovedAnchor:object{AcquisitionSchemasV10.ANK|InternalGroup}
        (ig:object{AcquisitionSchemasV10.ANK|InternalGroup} revoked-anchor-id:string)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (lst:[string]
                    [(at "anchor-primary" ig)
                     (at "anchor-secondary" ig)
                     (at "anchor-tertiary" ig)
                     (at "anchor-quaternary" ig)
                     (at "anchor-quinary" ig)
                     (at "anchor-senary" ig)
                     (at "anchor-septenary" ig)]
                )
                (position-to-remove:integer
                    (cond
                        ((= revoked-anchor-id (at 0 lst)) 0)
                        ((= revoked-anchor-id (at 1 lst)) 1)
                        ((= revoked-anchor-id (at 2 lst)) 2)
                        ((= revoked-anchor-id (at 3 lst)) 3)
                        ((= revoked-anchor-id (at 4 lst)) 4)
                        ((= revoked-anchor-id (at 5 lst)) 5)
                        ((= revoked-anchor-id (at 6 lst)) 6)
                        -1
                    )
                )
                (lst-v1 (ref-U|LST::UC_RemoveItemAt lst position-to-remove))
                (lst-v2 (ref-U|LST::UC_AppL lst-v1 BAR))
                (n:integer (at "anchors" ig))
            )
            {"anchor-primary"   : (at 0 lst-v2)
            ,"anchor-secondary" : (at 1 lst-v2)
            ,"anchor-tertiary"  : (at 2 lst-v2)
            ,"anchor-quaternary": (at 3 lst-v2)
            ,"anchor-quinary"   : (at 4 lst-v2)
            ,"anchor-senary"    : (at 5 lst-v2)
            ,"anchor-septenary" : (at 6 lst-v2)
            ,"anchors"          : (- n 1)}
        )
    )
    (defun UDC_BC|WithAddedAnchor:object{AcquisitionSchemasV10.ANK|BoostClass}
        (bc:object{AcquisitionSchemasV10.ANK|BoostClass} new-anchor-id:string)
        (let
            (
                (a1:string (at "anchor-primary" bc))
                (a2:string (at "anchor-secondary" bc))
                (a3:string (at "anchor-tertiary" bc))
                (a4:string (at "anchor-quaternary" bc))
                (a5:string (at "anchor-quinary" bc))
                (a6:string (at "anchor-senary" bc))
                (a7:string (at "anchor-septenary" bc))
                (n:integer (at "anchors" bc))
                (ca:bool (at "class-active" bc))
                (co:string (at "class-owner" bc))
                (co:string (at "class-owner" bc))
                (bcid:string (at "boost-class-id" bc))
            )
            (cond
                ((= a1 BAR) (UDC_BoostClass new-anchor-id a2 a3 a4 a5 a6 a7 (+ n 1) ca bcid co))
                ((= a2 BAR) (UDC_BoostClass a1 new-anchor-id a3 a4 a5 a6 a7 (+ n 1) ca bcid co))
                ((= a3 BAR) (UDC_BoostClass a1 a2 new-anchor-id a4 a5 a6 a7 (+ n 1) ca bcid co))
                ((= a4 BAR) (UDC_BoostClass a1 a2 a3 new-anchor-id a5 a6 a7 (+ n 1) ca bcid co))
                ((= a5 BAR) (UDC_BoostClass a1 a2 a3 a4 new-anchor-id a6 a7 (+ n 1) ca bcid co))
                ((= a6 BAR) (UDC_BoostClass a1 a2 a3 a4 a5 new-anchor-id a7 (+ n 1) ca bcid co))
                ((= a7 BAR) (UDC_BoostClass a1 a2 a3 a4 a5 a6 new-anchor-id (+ n 1) ca bcid co))
                bc
            )
        )
    )
    (defun UDC_BC|WithRemovedAnchor:object{AcquisitionSchemasV10.ANK|BoostClass}
        (bc:object{AcquisitionSchemasV10.ANK|BoostClass} revoked-anchor-id:string)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (lst:[string]
                    [(at "anchor-primary" bc)
                     (at "anchor-secondary" bc)
                     (at "anchor-tertiary" bc)
                     (at "anchor-quaternary" bc)
                     (at "anchor-quinary" bc)
                     (at "anchor-senary" bc)
                     (at "anchor-septenary" bc)]
                )
                (position-to-remove:integer
                    (cond
                        ((= revoked-anchor-id (at 0 lst)) 0)
                        ((= revoked-anchor-id (at 1 lst)) 1)
                        ((= revoked-anchor-id (at 2 lst)) 2)
                        ((= revoked-anchor-id (at 3 lst)) 3)
                        ((= revoked-anchor-id (at 4 lst)) 4)
                        ((= revoked-anchor-id (at 5 lst)) 5)
                        ((= revoked-anchor-id (at 6 lst)) 6)
                        -1
                    )
                )
                (lst-v1 (ref-U|LST::UC_RemoveItemAt lst position-to-remove))
                (lst-v2 (ref-U|LST::UC_AppL lst-v1 BAR))
                (n:integer (at "anchors" bc))
                (ca:bool (at "class-active" bc))
                (co:string (at "class-owner" bc))
                (bcid:string (at "boost-class-id" bc))
            )
            (UDC_BoostClass (at 0 lst-v2) (at 1 lst-v2) (at 2 lst-v2) (at 3 lst-v2)
                (at 4 lst-v2) (at 5 lst-v2) (at 6 lst-v2) (- n 1) ca bcid co
            )
        )
    )
    (defun UDC_AA|PlaceAnchor:object{AcquisitionSchemasV10.ANK|AssetAnchors}
        (aa:object{AcquisitionSchemasV10.ANK|AssetAnchors} new-anchor-id:string)
        (let
            (
                (ga:integer (at "groups-active" aa))
                (ta:integer (at "anchors-active" aa))
                (aid:string (at "asset-id" aa))
            )
            (let
                (
                    (result:list
                        (fold
                            (lambda (acc:list gi:integer)
                                (if (= (at 1 acc) 1)
                                    acc
                                    (let
                                        (
                                            (grp:object{AcquisitionSchemasV10.ANK|InternalGroup} (URC_AA|GroupAtSlot aa gi))
                                            (gn:integer (at "anchors" grp))
                                        )
                                        (if (< gn 7)
                                            [(UDC_IG|WithAddedAnchor grp new-anchor-id) 1 gi]
                                            acc
                                        )
                                    )
                                )
                            )
                            [(UDC_EmptyInternalGroup) 0 -1]
                            (enumerate 0 6)
                        )
                    )
                    (placed:integer (at 1 result))
                )
                (if (= placed 1)
                    (let
                        (
                            (updated-grp:object{AcquisitionSchemasV10.ANK|InternalGroup} (at 0 result))
                            (slot:integer (at 2 result))
                            (prev-grp:object{AcquisitionSchemasV10.ANK|InternalGroup} (URC_AA|GroupAtSlot aa slot))
                            (new-ga:integer
                                (if (and (= (at "anchors" prev-grp) 0) (> (at "anchors" updated-grp) 0))
                                    (if (> ga (+ slot 1)) ga (+ slot 1))
                                    ga
                                )
                            )
                        )
                        (URC_AA|SetGroupAtSlot aa updated-grp slot (+ ta 1) new-ga false)
                    )
                    (let
                        (
                            (new-grp:object{AcquisitionSchemasV10.ANK|InternalGroup} (UDC_IG|WithAddedAnchor (UDC_EmptyInternalGroup) new-anchor-id))
                        )
                        (URC_AA|SetGroupAtSlot aa new-grp ga (+ ta 1) ga true)
                    )
                )
            )
        )
    )
    (defun UDC_AA|RemoveAnchor:object{AcquisitionSchemasV10.ANK|AssetAnchors}
        (aa:object{AcquisitionSchemasV10.ANK|AssetAnchors} revoked-anchor-id:string)
        (let
            (
                (ga:integer (at "groups-active" aa))
                (ta:integer (at "anchors-active" aa))
                (aid:string (at "asset-id" aa))
            )
            (fold
                (lambda (acc:object{AcquisitionSchemasV10.ANK|AssetAnchors} gi:integer)
                    (let
                        (
                            (grp:object{AcquisitionSchemasV10.ANK|InternalGroup} (URC_AA|GroupAtSlot acc gi))
                        )
                        (if (URC_IG|ContainsAnchor grp revoked-anchor-id)
                            (let
                                (
                                    (updated-grp:object{AcquisitionSchemasV10.ANK|InternalGroup} (UDC_IG|WithRemovedAnchor grp revoked-anchor-id))
                                    (was-ga:integer (at "groups-active" acc))
                                    (was-ta:integer (at "anchors-active" acc))
                                    (grp-now-empty:bool (= (at "anchors" updated-grp) 0))
                                )
                                (URC_AA|SetGroupAtSlot acc updated-grp gi (- was-ta 1) was-ga grp-now-empty)
                            )
                            acc
                        )
                    )
                )
                aa
                (enumerate 0 6)
            )
        )
    )
    (defun UDC_AccountAnchor:object{AcquisitionSchemasV10.ANK|UserSchema}
        (a:decimal b:string c:string)
        {"promile"              : a
        ,"ouronet-account"      : b
        ,"anchor-id"            : c}
    )
    (defun UDC_UserBoost:object{AcquisitionSchemasV10.ANK|UserBoostSchema}
        (aggregate-promile:decimal ouronet-account:string boost-class-id:string)
        {"aggregate-promile"   : aggregate-promile
        ,"ouronet-account"     : ouronet-account
        ,"boost-class-id"      : boost-class-id}
    )
    (defun UCk_Anchors:string
        (account:string anchor-id:string)
        (concat [account BAR anchor-id])
    )
    (defun UCk_UserBoost:string
        (account:string boost-class-id:string)
        (concat [account BAR boost-class-id])
    )
    (defun UR_ANK|Data:object{AcquisitionSchemasV10.ANK|Schema} (anchor-id:string)
        (read ANK|T|Anchor anchor-id)
    )
    (defun UR_ANK|AnchoredAsset:string (anchor-id:string)
        (at "ank-asset" (read ANK|T|Anchor anchor-id ["ank-asset"]))
    )
    (defun UR_ANK|Fungibility:[bool] (anchor-id:string)
        (at "ank-fungibility" (read ANK|T|Anchor anchor-id ["ank-fungibility"]))
    )
    (defun UR_ANK|BoostClassId:string (anchor-id:string)
        (at "boost-class-id" (read ANK|T|Anchor anchor-id ["boost-class-id"]))
    )
    (defun UR_ANK|Precision:decimal (anchor-id:string)
        (dec (at "ank-precision" (read ANK|T|Anchor anchor-id ["ank-precision"])))
    )
    (defun UR_ANK|State:bool (anchor-id:string)
        (with-default-read ANK|T|Anchor anchor-id
            { "ank-active" : false }
            { "ank-active" := a }
            a
        )
    )
    (defun UR_ANK|Promile:decimal (anchor-id:string)
        (at "ank-promile" (read ANK|T|Anchor anchor-id ["ank-promile"]))
    )
    (defun UR_ANK|TFAmount:decimal (anchor-id:string)
        (at "dptf-amount" (read ANK|T|Anchor anchor-id ["dptf-amount"]))
    )
    (defun UR_ANK|SFNonce:integer (anchor-id:string)
        (at "dpsf-nonce" (read ANK|T|Anchor anchor-id ["dpsf-nonce"]))
    )
    (defun UR_ANK|NFTraitKey:string (anchor-id:string)
        (at "dpnf-trait-key" (read ANK|T|Anchor anchor-id ["dpnf-trait-key"]))
    )
    (defun UR_ANK|NFTraitValue:string (anchor-id:string)
        (at "dpnf-trait-value" (read ANK|T|Anchor anchor-id ["dpnf-trait-value"]))
    )
    (defun UR_ANK|NFNonceClass:integer (anchor-id:string)
        (at "dpnf-nonce-class" (read ANK|T|Anchor anchor-id ["dpnf-nonce-class"]))
    )
    (defun UR_ANK|ID:string (anchor-id:string)
        (at "anchor-id" (UR_ANK|Data anchor-id))
    )
    (defun UR_BC|Data:object{AcquisitionSchemasV10.ANK|BoostClass} (boost-class-id:string)
        (read ANK|T|BoostClass boost-class-id)
    )
    (defun UR_BC|Anchors:integer (boost-class-id:string)
        (at "anchors" (read ANK|T|BoostClass boost-class-id ["anchors"]))
    )
    (defun UR_BC|Active:bool (boost-class-id:string)
        (at "class-active" (read ANK|T|BoostClass boost-class-id ["class-active"]))
    )
    (defun UR_BC|ScoreLinks:[string] (boost-class-id:string)
        (with-default-read ANK|T|BoostClassScoreLinks boost-class-id
            {"score-links": []}
            {"score-links" := sl}
            sl
        )
    )
    (defun UR_BC|ScoreLinkCount:integer (boost-class-id:string)
        (length (UR_BC|ScoreLinks boost-class-id))
    )
    (defun UR_BC|ID:string (boost-class-id:string)
        (at "boost-class-id" (read ANK|T|BoostClass boost-class-id ["boost-class-id"]))
    )
    (defun UR_AA|Data:object{AcquisitionSchemasV10.ANK|AssetAnchors} (asset-id:string)
        (let
            (
                (eg:object{AcquisitionSchemasV10.ANK|InternalGroup} (UDC_EmptyInternalGroup))
            )
            (with-default-read ANK|T|AssetAnchors asset-id
                {"group-primary"     : eg
                ,"group-secondary"   : eg
                ,"group-tertiary"    : eg
                ,"group-quaternary"  : eg
                ,"group-quinary"     : eg
                ,"group-senary"      : eg
                ,"group-septenary"   : eg
                ,"groups-active"     : 0
                ,"anchors-active"    : 0
                ,"asset-id"          : asset-id}
                {"group-primary"     := g1
                ,"group-secondary"   := g2
                ,"group-tertiary"    := g3
                ,"group-quaternary"  := g4
                ,"group-quinary"     := g5
                ,"group-senary"      := g6
                ,"group-septenary"   := g7
                ,"groups-active"     := ga
                ,"anchors-active"    := aa
                ,"asset-id"          := aid}
                {"group-primary"     : g1
                ,"group-secondary"   : g2
                ,"group-tertiary"    : g3
                ,"group-quaternary"  : g4
                ,"group-quinary"     : g5
                ,"group-senary"      : g6
                ,"group-septenary"   : g7
                ,"groups-active"     : ga
                ,"anchors-active"    : aa
                ,"asset-id"          : aid}
            )
        )
    )
    (defun UR_AA|GroupsActive:integer (asset-id:string)
        (at "groups-active" (UR_AA|Data asset-id))
    )
    (defun UR_AA|AnchorsActive:integer (asset-id:string)
        (at "anchors-active" (UR_AA|Data asset-id))
    )
    (defun UR_ANK|AnchorsForAsset:[string] (asset-id:string)
        (let
            (
                (aa:object{AcquisitionSchemasV10.ANK|AssetAnchors} (UR_AA|Data asset-id))
                (ga:integer (at "groups-active" aa))
            )
            (if (<= ga 0)
                []
                (fold
                    (lambda (acc:[string] gi:integer)
                        (let
                            (
                                (grp:object{AcquisitionSchemasV10.ANK|InternalGroup} (URC_AA|GroupAtSlot aa gi))
                                (q:integer (at "anchors" grp))
                            )
                            (if (<= q 0)
                                acc
                                (fold
                                    (lambda (acc2:[string] ai:integer)
                                        (let
                                            (
                                                (aid:string (URC_IG|AnchorIdAtSlot grp ai))
                                            )
                                            (if (and (!= aid BAR) (UR_ANK|State aid))
                                                (+ acc2 [aid])
                                                acc2
                                            )
                                        )
                                    )
                                    acc
                                    (enumerate 0 (- q 1))
                                )
                            )
                        )
                    )
                    []
                    (enumerate 0 6)
                )
            )
        )
    )
    (defun UR_ANK-U|Data:object{AcquisitionSchemasV10.ANK|UserSchema} (account:string anchor-id:string)
        (with-default-read ANK|T|Anchors (UCk_Anchors account anchor-id)
            (UDC_AccountAnchor 0.0 account anchor-id)
            {"promile"                  := p
            ,"ouronet-account"          := oa
            ,"anchor-id"                := aid}
            (UDC_AccountAnchor p oa aid)
        )
    )
    (defun UR_ANK-U|Promile:decimal (account:string anchor-id:string)
        (at "promile" (UR_ANK-U|Data account anchor-id))
    )
    (defun UR_ANK-U|Account:string (account:string anchor-id:string)
        (at "ouronet-account" (UR_ANK-U|Data account anchor-id))
    )
    (defun UR_ANK-U|ID:string (account:string anchor-id:string)
        (at "anchor-id" (UR_ANK-U|Data account anchor-id))
    )
    (defun UR_UB|Data:object{AcquisitionSchemasV10.ANK|UserBoostSchema} (account:string boost-class-id:string)
        (with-default-read ANK|T|UserBoost (UCk_UserBoost account boost-class-id)
            (UDC_UserBoost 0.0 account boost-class-id)
            {"aggregate-promile"   := ap
            ,"ouronet-account"     := oa
            ,"boost-class-id"      := bcid}
            (UDC_UserBoost ap oa bcid)
        )
    )
    (defun UR_UB|AggregatePromile:decimal (account:string boost-class-id:string)
        (at "aggregate-promile" (UR_UB|Data account boost-class-id))
    )
    (defun URC_TrueFungibleAnchorPromile:decimal 
        (anchor-id:string total-dptf-amount:decimal)
        (let
            (
                (ank-precision:integer (floor (UR_ANK|Precision anchor-id)))
                (ank-promile:decimal (UR_ANK|Promile anchor-id))
                (dptf-amount:decimal (UR_ANK|TFAmount anchor-id))
            )
            (if (<= dptf-amount 0.0)
                0.0
                (floor (* (/ total-dptf-amount dptf-amount) ank-promile) ank-precision)
            )
        )
    )
    (defun URC_SemiFungibleAnchorPromile:decimal
        (account:string anchor-id:string nonces:[integer] nonce-amounts:[integer] direction:bool)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ank-promile:decimal (UR_ANK|Promile anchor-id))
                (dpfs-nonce:integer (UR_ANK|SFNonce anchor-id))
                (current-promile:decimal (UR_ANK-U|Promile account anchor-id))
                (anchor-nonce-position:[integer] (ref-U|LST::UC_Search nonces dpfs-nonce))
                (l:integer (length anchor-nonce-position))
                (conform-nonces:integer
                    (if (= l 0)
                        0
                        (at (at 0 anchor-nonce-position) nonce-amounts)
                    )
                )
                (computed-promile-to-consider:decimal (* (dec conform-nonces) ank-promile))
            )
            (if direction
                (+ current-promile computed-promile-to-consider)
                (- current-promile computed-promile-to-consider)
            )
        )
    )
    (defun URC_NonFungibleAnchorPromile:decimal
        (account:string anchor-id:string nonces:[integer] direction:bool)
        (let
            (
                (ank-asset:string (UR_ANK|AnchoredAsset anchor-id))
                (ank-promile:decimal (UR_ANK|Promile anchor-id))
                (dpnf-trait-key:string (UR_ANK|NFTraitKey anchor-id))
                (dpnf-trait-value:string (UR_ANK|NFTraitValue anchor-id))
                (current-promile:decimal (UR_ANK-U|Promile account anchor-id))
                (trait-mode:bool (URC_TraitOrClass anchor-id))
                (conform-nonces:integer
                    (if trait-mode
                        (URC_ConformNonces ank-asset nonces dpnf-trait-key dpnf-trait-value)
                        (URC_ConformNoncesByClass ank-asset nonces (UR_ANK|NFNonceClass anchor-id))
                    )
                )
                (computed-promile-to-consider:decimal (* (dec conform-nonces) ank-promile))
            )
            (if direction
                (+ current-promile computed-promile-to-consider)
                (- current-promile computed-promile-to-consider)
            )
        )
    )
    (defun URC_SemiFungibleAnchorPromileAbsolute:decimal
        (anchor-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ank-promile:decimal (UR_ANK|Promile anchor-id))
                (ank-precision:integer (floor (UR_ANK|Precision anchor-id)))
                (dpfs-nonce:integer (UR_ANK|SFNonce anchor-id))
                (anchor-nonce-position:[integer] (ref-U|LST::UC_Search nonces dpfs-nonce))
                (l:integer (length anchor-nonce-position))
                (conform-amount:integer
                    (if (= l 0)
                        0
                        (at (at 0 anchor-nonce-position) nonce-amounts)
                    )
                )
            )
            (floor (* (dec conform-amount) ank-promile) ank-precision)
        )
    )
    (defun URC_NonFungibleAnchorPromileAbsolute:decimal
        (anchor-id:string nonces:[integer])
        (let
            (
                (ank-asset:string (UR_ANK|AnchoredAsset anchor-id))
                (ank-promile:decimal (UR_ANK|Promile anchor-id))
                (ank-precision:integer (floor (UR_ANK|Precision anchor-id)))
                (dpnf-trait-key:string (UR_ANK|NFTraitKey anchor-id))
                (dpnf-trait-value:string (UR_ANK|NFTraitValue anchor-id))
                (trait-mode:bool (URC_TraitOrClass anchor-id))
                (conform-nonces:integer
                    (if trait-mode
                        (URC_ConformNonces ank-asset nonces dpnf-trait-key dpnf-trait-value)
                        (URC_ConformNoncesByClass ank-asset nonces (UR_ANK|NFNonceClass anchor-id))
                    )
                )
            )
            (floor (* (dec conform-nonces) ank-promile) ank-precision)
        )
    )
    (defun URC_TraitOrClass:bool (anchor-id:string)
        (fold (and) true
            [
                (!= (UR_ANK|NFTraitKey anchor-id) BAR)
                (!= (UR_ANK|NFTraitValue anchor-id) BAR)
                (= (UR_ANK|NFNonceClass anchor-id) -1)
            ]
        )
    )
    (defun URC_ConformNonces:integer (dpnf-id:string nonces:[integer] trait-key:string trait-value:string)
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (fold
                (lambda
                    (acc:integer idx:integer)
                    (let
                        (
                            (nonce:integer (at idx nonces))
                            (nonce-meta-data:object 
                                (ref-DPDC::UR_N|RawMetaData 
                                    (ref-DPDC::UR_NativeNonceData dpnf-id false nonce)
                                )
                            )
                            (has-trait-key:bool (contains trait-key nonce-meta-data))
                            (output:integer
                                (if (or (< nonce 0) (not has-trait-key))
                                    0
                                    (if (= trait-value (at trait-key nonce-meta-data))
                                        1
                                        0
                                    )
                                )
                            )
                        )
                        (+ acc output)
                    )
                )
                0
                (enumerate 0 (- (length nonces) 1))
            )
        )
    )
    (defun URC_ConformNoncesByClass:integer (dpnf-id:string nonces:[integer] nonce-class:integer)
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (fold
                (lambda
                    (acc:integer idx:integer)
                    (let
                        (
                            (nonce:integer (at idx nonces))
                            (output:integer
                                (if (< nonce 0)
                                    0
                                    (if (= nonce-class 0)
                                        1
                                        (if (= (ref-DPDC::UR_NonceClass dpnf-id false nonce) nonce-class)
                                            1
                                            0
                                        )
                                    )
                                )
                            )
                        )
                        (+ acc output)
                    )
                )
                0
                (enumerate 0 (- (length nonces) 1))
            )
        )
    )
    (defun URC_TrueFungibleStakeAnchorRefreshIgnis:decimal (n-live:integer)
        (if (<= n-live 0)
            0.0
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (unit:decimal (ref-IGNIS::UC_IgnisLeg "tier-small"))
                )
                (* (dec n-live) unit)
            )
        )
    )
    (defun URC_BC|AnchorIdAtSlot:string (bc:object{AcquisitionSchemasV10.ANK|BoostClass} idx:integer)
        (cond
            ((= idx 0) (at "anchor-primary" bc))
            ((= idx 1) (at "anchor-secondary" bc))
            ((= idx 2) (at "anchor-tertiary" bc))
            ((= idx 3) (at "anchor-quaternary" bc))
            ((= idx 4) (at "anchor-quinary" bc))
            ((= idx 5) (at "anchor-senary" bc))
            ((= idx 6) (at "anchor-septenary" bc))
            BAR
        )
    )
    (defun URC_AA|GroupAtSlot:object{AcquisitionSchemasV10.ANK|InternalGroup} (aa:object{AcquisitionSchemasV10.ANK|AssetAnchors} idx:integer)
        (cond
            ((= idx 0) (at "group-primary" aa))
            ((= idx 1) (at "group-secondary" aa))
            ((= idx 2) (at "group-tertiary" aa))
            ((= idx 3) (at "group-quaternary" aa))
            ((= idx 4) (at "group-quinary" aa))
            ((= idx 5) (at "group-senary" aa))
            ((= idx 6) (at "group-septenary" aa))
            (UDC_EmptyInternalGroup)
        )
    )
    (defun URC_IG|AnchorIdAtSlot:string (ig:object{AcquisitionSchemasV10.ANK|InternalGroup} idx:integer)
        (cond
            ((= idx 0) (at "anchor-primary" ig))
            ((= idx 1) (at "anchor-secondary" ig))
            ((= idx 2) (at "anchor-tertiary" ig))
            ((= idx 3) (at "anchor-quaternary" ig))
            ((= idx 4) (at "anchor-quinary" ig))
            ((= idx 5) (at "anchor-senary" ig))
            ((= idx 6) (at "anchor-septenary" ig))
            BAR
        )
    )
    (defun URC_IG|ContainsAnchor:bool (ig:object{AcquisitionSchemasV10.ANK|InternalGroup} anchor-id:string)
        (or (= anchor-id (at "anchor-primary" ig))
        (or (= anchor-id (at "anchor-secondary" ig))
        (or (= anchor-id (at "anchor-tertiary" ig))
        (or (= anchor-id (at "anchor-quaternary" ig))
        (or (= anchor-id (at "anchor-quinary" ig))
        (or (= anchor-id (at "anchor-senary" ig))
            (= anchor-id (at "anchor-septenary" ig))))))))
    )
    (defun URC_AA|SetGroupAtSlot:object{AcquisitionSchemasV10.ANK|AssetAnchors}
        (aa:object{AcquisitionSchemasV10.ANK|AssetAnchors} grp:object{AcquisitionSchemasV10.ANK|InternalGroup} slot:integer ta:integer ga:integer adjust-ga:bool)
        (let
            (
                (g1:object{AcquisitionSchemasV10.ANK|InternalGroup} (if (= slot 0) grp (at "group-primary" aa)))
                (g2:object{AcquisitionSchemasV10.ANK|InternalGroup} (if (= slot 1) grp (at "group-secondary" aa)))
                (g3:object{AcquisitionSchemasV10.ANK|InternalGroup} (if (= slot 2) grp (at "group-tertiary" aa)))
                (g4:object{AcquisitionSchemasV10.ANK|InternalGroup} (if (= slot 3) grp (at "group-quaternary" aa)))
                (g5:object{AcquisitionSchemasV10.ANK|InternalGroup} (if (= slot 4) grp (at "group-quinary" aa)))
                (g6:object{AcquisitionSchemasV10.ANK|InternalGroup} (if (= slot 5) grp (at "group-senary" aa)))
                (g7:object{AcquisitionSchemasV10.ANK|InternalGroup} (if (= slot 6) grp (at "group-septenary" aa)))
                (new-ta:integer ta)
                (new-ga:integer
                    (if adjust-ga
                        (if (= (at "anchors" grp) 0)
                            (- ga 1)
                            (+ ga 1)
                        )
                        ga
                    )
                )
            )
            {"group-primary"    : g1
            ,"group-secondary"  : g2
            ,"group-tertiary"   : g3
            ,"group-quaternary" : g4
            ,"group-quinary"    : g5
            ,"group-senary"     : g6
            ,"group-septenary"  : g7
            ,"groups-active"    : new-ga
            ,"anchors-active"   : new-ta
            ,"asset-id"         : (at "asset-id" aa)}
        )
    )
    (defun URH_ANK|AllAnchorIds:[string] ()
        (keys ANK|T|Anchor)
    )
    (defun URH_BC|AllBoostClassIds:[string] ()
        (keys ANK|T|BoostClass)
    )
    (defun URCi_IssueAnchor:object{IgnisCollectorV4.OutputCumulator} (op-key:string output:[string])
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator (ref-IGNIS::UC_IgnisPrice op-key "anchor") AQP|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueAnchorStoa:decimal (acnoi:bool)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (* (ref-IGNIS::UC_StoaPrice "anchor") (if acnoi 2.0 1.0))
        ))
    (defun URCi_RevokeAnchor:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator (ref-IGNIS::UC_IgnisPrice "AQP-ANK|C_RevokeAnchor" "revoke-anchor") AQP|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_RevokeBoostClass:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator (ref-IGNIS::UC_IgnisPrice "AQP-ANK|C_RevokeBoostClass" "revoke-boost") AQP|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) [])
        ))
    (defun URC_AnchorableAssetOwner:string (ank-asset:string asset-fungibility:[bool])
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (if (= asset-fungibility [true true])
                (URCv_AnchorableDptfAuthority ank-asset)
                (ref-DPDC::UR_OwnerKonto ank-asset (= asset-fungibility [false true]))
            )
        )
    )
    (defun URCv_CoreDptf:string (dptf-id:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (first-two:string (take 2 dptf-id))
            )
            (cond
                ((= first-two "F|") (ref-DPTF::UR_Frozen dptf-id))
                ((= first-two "R|") (ref-DPTF::UR_Reservation dptf-id))
                dptf-id
            )
        )
    )
    (defun URCv_AnchorableDptfAuthority:string (dptf-id:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
                (core:string (URCv_CoreDptf dptf-id))
            )
            (if (contains (take 2 core) CT_ANK_LP_PREFIXES)
                (ref-SWP::UR_OwnerKonto (ref-SWP::UR_GetLpSwpair core))
                (ref-DPTF::UR_Konto core)
            )
        )
    )
    (defun UEV_AnkFungibility (asset-fungibility:[bool])
        (let
            (
                (l:integer (length asset-fungibility))
            )
            (enforce (and (= l 2) (!= asset-fungibility [true false])) "Invalid Fungibility")
        )
    )
    (defun UEV_Promile (anchor-precision:integer anchor-promile:decimal)
        (enforce
            (fold (and) true
                [
                    (= anchor-precision CT_ANK_PRECISION)                             
                    (= (floor anchor-promile CT_ANK_PRECISION) anchor-promile)        
                    (>= anchor-promile CT_ANK_MIN_PROMILE)                            
                    (<= anchor-promile CT_ANK_MAX_PROMILE)                            
                ]
            )
            "Invalid Promile Variables: precision must be 3 and promile within [1, 10000]"
        )
    )
    (defun UEV_IssueAnchor (ank-asset:string boost-class-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (bc:object{AcquisitionSchemasV10.ANK|BoostClass} (UR_BC|Data boost-class-id))
                (aa:object{AcquisitionSchemasV10.ANK|AssetAnchors} (UR_AA|Data ank-asset))
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (at "class-owner" bc))
            (enforce (at "class-active" bc) (format "{} BoostClass {} must be active" [E-ANK boost-class-id]))
            (enforce (< (at "anchors" bc) 7) (format "{} BoostClass {} full (7 anchors)" [E-ANK boost-class-id]))
            (enforce (< (at "anchors-active" aa) 49) (format "{} Asset {} at 49-anchor cap" [E-ANK ank-asset]))
        )
    )
    (defun UEV_ExecutorNotCustodial (executor:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (enforce
                (not (contains executor
                        [(ref-DALOS::GOV|SWP|SC_NAME)
                         (ref-DALOS::GOV|VST|SC_NAME)
                         (ref-DALOS::GOV|ATS|SC_NAME)]))
                (format "{} Executor {} holds tokens as CUSTODY only; anchor management flows \
                    \ through the asset's parent -- a pool's owner, or the owner of the token a \
                    \ special was derived from" [E-ANK executor])
            )
        )
    )
    (defun UEV_ExecutorIzAssetAuthority (executor:string ank-asset:string asset-fungibility:[bool])
        (UEV_ExecutorNotCustodial executor)
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (enforce
                (if (= asset-fungibility [true true])
                    (= executor (URCv_AnchorableDptfAuthority ank-asset))
                    (let
                        (
                            (son:bool (= asset-fungibility [false true]))
                        )
                        (or (= executor (ref-DPDC::UR_OwnerKonto ank-asset son))
                            (= executor (ref-DPDC::UR_CreatorKonto ank-asset son)))
                    )
                )
                (format "Executor {} is not an authority for anchored asset {}; authority is {}"
                    [executor ank-asset
                        (if (= asset-fungibility [true true])
                            [(URCv_AnchorableDptfAuthority ank-asset)]
                            (let
                                (
                                    (son:bool (= asset-fungibility [false true]))
                                )
                                [(ref-DPDC::UR_OwnerKonto ank-asset son)
                                 (ref-DPDC::UR_CreatorKonto ank-asset son)]
                            )
                        )
                    ]
                )
            )
        )
    )
    (defun UEV_ExecutorIzClassOwner (executor:string boost-class-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (co:string (at "class-owner" (UR_BC|Data boost-class-id)))
            )
            (enforce (= executor co)
                (format "{} Executor {} is not BoostClass {}'s owner; owner is {}"
                    [E-ANK executor boost-class-id co]))
            (ref-DALOS::CAP_EnforceAccountOwnership co)
        )
    )
    (defun UEV_ExecutorIzAnchorAuthority (executor:string anchor-id:string)
        (UEV_ExecutorIzAssetAuthority executor
            (UR_ANK|AnchoredAsset anchor-id) (UR_ANK|Fungibility anchor-id))
    )
    (defun UEV_AssetAnchorCap (ank-asset:string)
        (let
            (
                (aa:object{AcquisitionSchemasV10.ANK|AssetAnchors} (UR_AA|Data ank-asset))
            )
            (enforce (< (at "anchors-active" aa) 49) (format "{} Asset {} at 49-anchor cap" [E-ANK ank-asset]))
        )
    )
    (defun UEV_LiveAnchor (anchor-id:string)
        (let
            (
                (iz-anchor-active:bool (UR_ANK|State anchor-id))
            )
            (enforce iz-anchor-active (format "Anchor {} must be alive for operation" [anchor-id]))
        )
    )
    (defun CAP_Owner (anchor-id:string)
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (ank-asset:string (UR_ANK|AnchoredAsset anchor-id))
                (ank-fungibility:[bool] (UR_ANK|Fungibility anchor-id))
            )
            (if (= ank-fungibility [true true])
                (CAP_TF|Owner ank-asset)
                (if (= ank-fungibility [false true])
                    (ref-DPDC::CAP_OwnerOrCreator ank-asset true)
                    (ref-DPDC::CAP_OwnerOrCreator ank-asset false)
                )
            )
        )
    )
    (defun CAP_TF|Owner (dptf-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner:string (URCv_AnchorableDptfAuthority dptf-id))
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner)
        )
    )
    (defun WI_Anchor:string
        (anchor-id:string row:object{AcquisitionSchemasV10.ANK|Schema})
        (require-capability (SECURE))
        (insert ANK|T|Anchor anchor-id row)
    )
    (defun WU_Anchor|State:string
        (anchor-id:string ank-active:bool)
        (require-capability (SECURE))
        (update ANK|T|Anchor anchor-id {"ank-active": ank-active})
    )
    (defun WU_BC|AddScoreLink:string
        (boost-class-id:string score-id:string)
        (require-capability (SECURE))
        (let
            (
                (sl:[string] (UR_BC|ScoreLinks boost-class-id))
            )
            (write ANK|T|BoostClassScoreLinks boost-class-id
                {"score-links"     : (if (contains score-id sl) sl (+ sl [score-id]))
                ,"boost-class-id"  : boost-class-id})
        )
    )
    (defun WU_BC|RemoveScoreLink:string
        (boost-class-id:string score-id:string)
        (require-capability (SECURE))
        (write ANK|T|BoostClassScoreLinks boost-class-id
            {"score-links"     : (filter (lambda (s:string) (!= s score-id)) (UR_BC|ScoreLinks boost-class-id))
            ,"boost-class-id"  : boost-class-id})
    )
    (defun WI_BoostClass:string
        (boost-class-id:string row:object{AcquisitionSchemasV10.ANK|BoostClass})
        (require-capability (SECURE))
        (insert ANK|T|BoostClass boost-class-id row)
    )
    (defun WW_BoostClass:string
        (boost-class-id:string row:object{AcquisitionSchemasV10.ANK|BoostClass})
        (require-capability (SECURE))
        (write ANK|T|BoostClass boost-class-id row)
    )
    (defun WU_BoostClass|Active:string
        (boost-class-id:string class-active:bool)
        (require-capability (SECURE))
        (update ANK|T|BoostClass boost-class-id {"class-active": class-active})
    )
    (defun WW_AssetAnchors:string
        (asset-id:string row:object{AcquisitionSchemasV10.ANK|AssetAnchors})
        (require-capability (SECURE))
        (write ANK|T|AssetAnchors asset-id row)
    )
    (defun WW_Anchors:string
        (account:string anchor-id:string promile:decimal)
        (require-capability (SECURE))
        (write ANK|T|Anchors (UCk_Anchors account anchor-id)
            (UDC_AccountAnchor (if (< promile 0.0) 0.0 promile) account anchor-id)
        )
    )
    (defun WW_UserBoost:string
        (account:string boost-class-id:string aggregate-promile:decimal)
        (require-capability (SECURE))
        (write ANK|T|UserBoost (UCk_UserBoost account boost-class-id)
            (UDC_UserBoost aggregate-promile account boost-class-id)
        )
    )
    (defun XI_IssueBoostClass:string
        (boost-class-name:string class-owner:string)
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (boost-class-id:string (ref-U|DALOS::UDC_Makeid boost-class-name))
            )
            (WI_BoostClass boost-class-id
                (UDC_BoostClass BAR BAR BAR BAR BAR BAR BAR 0 true boost-class-id class-owner)
            )
            boost-class-id
        )
    )
    (defun XI_IssueAnchor:string
        (
            ank-name:string ank-asset:string ank-fungibility:[bool] boost-class-id:string ank-precision:integer ank-promile:decimal
            dptf-amount:decimal dpsf-nonce:integer dpnf-trait-key:string dpnf-trait-value:string dpnf-nonce-class:integer
        )
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (anchor-id:string (ref-U|DALOS::UDC_Makeid ank-name))
            )
            (WI_Anchor anchor-id
                (UDC_ANK|Schema
                    ank-asset ank-fungibility boost-class-id ank-precision true ank-promile
                    dptf-amount dpsf-nonce dpnf-trait-key dpnf-trait-value dpnf-nonce-class anchor-id
                )
            )
            anchor-id
        )
    )
    (defun XI_PlaceAnchorInBookkeeping (anchor-id:string asset-id:string boost-class-id:string)
        (let
            (
                (bc:object{AcquisitionSchemasV10.ANK|BoostClass} (UR_BC|Data boost-class-id))
                (aa:object{AcquisitionSchemasV10.ANK|AssetAnchors} (UR_AA|Data asset-id))
            )
            (WW_BoostClass boost-class-id (UDC_BC|WithAddedAnchor bc anchor-id))
            (WW_AssetAnchors asset-id (UDC_AA|PlaceAnchor aa anchor-id))
        )
    )
    (defun XI_RevokeAnchorBookkeeping (anchor-id:string)
        (let
            (
                (ank-asset:string (UR_ANK|AnchoredAsset anchor-id))
                (boost-class-id:string (UR_ANK|BoostClassId anchor-id))
                (bc:object{AcquisitionSchemasV10.ANK|BoostClass} (UR_BC|Data boost-class-id))
                (aa:object{AcquisitionSchemasV10.ANK|AssetAnchors} (UR_AA|Data ank-asset))
            )
            (WW_BoostClass boost-class-id (UDC_BC|WithRemovedAnchor bc anchor-id))
            (WW_AssetAnchors ank-asset (UDC_AA|RemoveAnchor aa anchor-id))
        )
    )
    (defun XI_1|UpdateTrueFungibleUserAnchorValues
        (account:string dptf-id:string total-dptf-amount:decimal)
        (let
            (
                (aids:[string] (UR_ANK|AnchorsForAsset dptf-id))
            )
            (if (= (length aids) 0)
                true
                (let
                    (
                        (affected-bcs:[string]
                            (map
                                (lambda (aid:string)
                                    (let
                                        (
                                            (new-promile:decimal (URC_TrueFungibleAnchorPromile aid total-dptf-amount))
                                        )
                                        (WW_Anchors account aid new-promile)
                                        (UR_ANK|BoostClassId aid)
                                    )
                                )
                                aids
                            )
                        )
                    )
                    (XI_2|RecomputeAffectedBoostAggregates account (distinct affected-bcs))
                )
            )
        )
    )
    (defun XI_1|UpdateSemiFungibleUserAnchorValues
        (account:string dpsf-id:string nonces:[integer] nonce-amounts:[integer] direction:bool)
        (let
            (
                (aids:[string] (UR_ANK|AnchorsForAsset dpsf-id))
            )
            (if (= (length aids) 0)
                true
                (let
                    (
                        (affected-bcs:[string]
                            (map
                                (lambda (aid:string)
                                    (let
                                        (
                                            (new-promile:decimal (URC_SemiFungibleAnchorPromile account aid nonces nonce-amounts direction))
                                        )
                                        (WW_Anchors account aid new-promile)
                                        (UR_ANK|BoostClassId aid)
                                    )
                                )
                                aids
                            )
                        )
                    )
                    (XI_2|RecomputeAffectedBoostAggregates account (distinct affected-bcs))
                )
            )
        )
    )
    (defun XI_1|UpdateNonFungibleUserAnchorValues
        (account:string dpnf-id:string nonces:[integer] direction:bool)
        (let
            (
                (aids:[string] (UR_ANK|AnchorsForAsset dpnf-id))
            )
            (if (= (length aids) 0)
                true
                (let
                    (
                        (affected-bcs:[string]
                            (map
                                (lambda (aid:string)
                                    (let
                                        (
                                            (new-promile:decimal (URC_NonFungibleAnchorPromile account aid nonces direction))
                                        )
                                        (WW_Anchors account aid new-promile)
                                        (UR_ANK|BoostClassId aid)
                                    )
                                )
                                aids
                            )
                        )
                    )
                    (XI_2|RecomputeAffectedBoostAggregates account (distinct affected-bcs))
                )
            )
        )
    )
    (defun XI_1|ResyncSemiFungibleUserAnchorValues
        (account:string dpsf-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (aids:[string] (UR_ANK|AnchorsForAsset dpsf-id))
            )
            (if (= (length aids) 0)
                true
                (let
                    (
                        (affected-bcs:[string]
                            (map
                                (lambda (aid:string)
                                    (let
                                        (
                                            (new-promile:decimal
                                                (URC_SemiFungibleAnchorPromileAbsolute aid nonces nonce-amounts)
                                            )
                                        )
                                        (WW_Anchors account aid new-promile)
                                        (UR_ANK|BoostClassId aid)
                                    )
                                )
                                aids
                            )
                        )
                    )
                    (XI_2|RecomputeAffectedBoostAggregates account (distinct affected-bcs))
                )
            )
        )
    )
    (defun XI_1|ResyncNonFungibleUserAnchorValues
        (account:string dpnf-id:string nonces:[integer])
        (let
            (
                (aids:[string] (UR_ANK|AnchorsForAsset dpnf-id))
            )
            (if (= (length aids) 0)
                true
                (let
                    (
                        (affected-bcs:[string]
                            (map
                                (lambda (aid:string)
                                    (let
                                        (
                                            (new-promile:decimal
                                                (URC_NonFungibleAnchorPromileAbsolute aid nonces)
                                            )
                                        )
                                        (WW_Anchors account aid new-promile)
                                        (UR_ANK|BoostClassId aid)
                                    )
                                )
                                aids
                            )
                        )
                    )
                    (XI_2|RecomputeAffectedBoostAggregates account (distinct affected-bcs))
                )
            )
        )
    )
    (defun XI_2|RecomputeAffectedBoostAggregates (account:string boost-class-ids:[string])
        (map
            (lambda (bcid:string)
                (let
                    (
                        (bc:object{AcquisitionSchemasV10.ANK|BoostClass} (UR_BC|Data bcid))
                        (n:integer (at "anchors" bc))
                    )
                    (if (<= n 0)
                        (WW_UserBoost account bcid 0.0)
                        (let
                            (
                                (agg:decimal
                                    (fold
                                        (lambda (acc:decimal idx:integer)
                                            (let
                                                (
                                                    (aid:string (URC_BC|AnchorIdAtSlot bc idx))
                                                )
                                                (if (= aid BAR)
                                                    acc
                                                    (+ acc (UR_ANK-U|Promile account aid))
                                                )
                                            )
                                        )
                                        0.0
                                        (enumerate 0 (- n 1))
                                    )
                                )
                            )
                            (WW_UserBoost account bcid agg)
                        )
                    )
                )
            )
            boost-class-ids
        )
    )
    (defun XE_SweepRevokeAnchor:string
        (anchor-id:string)
        (P|UEV_IMC)
        (with-capability (ANK|XE>SWEEP-REVOKE anchor-id)
            (WU_Anchor|State anchor-id false)
            (XI_RevokeAnchorBookkeeping anchor-id)
        )
        anchor-id
    )
    (defun XE_BumpBoostClassScoreLinks:string
        (boost-class-id:string score-id:string)
        (P|UEV_IMC)
        (with-capability (ANK|C>BUMP-BOOST-CLASS-LINKS boost-class-id)
            (WU_BC|AddScoreLink boost-class-id score-id)
        )
    )
    (defun XE_UnbumpBoostClassScoreLinks:string
        (boost-class-id:string score-id:string)
        (P|UEV_IMC)
        (with-capability (ANK|C>BUMP-BOOST-CLASS-LINKS boost-class-id)
            (WU_BC|RemoveScoreLink boost-class-id score-id)
        )
    )
    (defun XE_RecomputeUserBoostAggregates:string
        (account:string boost-class-ids:[string])
        (P|UEV_IMC)
        (with-capability (ANK|XE>SWEEP)
            (XI_2|RecomputeAffectedBoostAggregates account boost-class-ids)
            (format "ANK sweep: refolded {} boost aggregate(s) for {}" [(length boost-class-ids) account])
        )
    )
    (defun XE_UpdateTrueFungibleUserAnchorValues:object{IgnisCollectorV4.OutputCumulator}
        (account:string dptf-id:string total-dptf-amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (aids:[string] (UR_ANK|AnchorsForAsset dptf-id))
                (n-live:integer (length aids))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (if (> n-live 0)
                (with-capability (ANK|C>UPDATE-DPTF account dptf-id total-dptf-amount)
                    (XI_1|UpdateTrueFungibleUserAnchorValues account dptf-id total-dptf-amount)
                )
                true
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (URC_TrueFungibleStakeAnchorRefreshIgnis n-live)
                AQP|SC_NAME
                trigger
                [account dptf-id]
            )
        )
    )
    (defun XE_UpdateSemiFungibleUserAnchorValues
        (account:string dpsf-id:string nonces:[integer] nonce-amounts:[integer] direction:bool)
        (P|UEV_IMC)
        (with-capability (ANK|C>UPDATE-DPSF account dpsf-id nonces)
            (XI_1|UpdateSemiFungibleUserAnchorValues account dpsf-id nonces nonce-amounts direction)
        )
    )
    (defun XE_UpdateNonFungibleUserAnchorValues
        (account:string dpnf-id:string nonces:[integer] direction:bool)
        (P|UEV_IMC)
        (with-capability (ANK|C>UPDATE-DPNF account dpnf-id nonces)
            (XI_1|UpdateNonFungibleUserAnchorValues account dpnf-id nonces direction)
        )
    )
    (defun XE_ResyncSemiFungibleUserAnchorValues:object{IgnisCollectorV4.OutputCumulator}
        (account:string dpsf-id:string nonces:[integer] nonce-amounts:[integer])
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (aids:[string] (UR_ANK|AnchorsForAsset dpsf-id))
                (n-live:integer (length aids))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (if (> n-live 0)
                (with-capability (ANK|C>UPDATE-DPSF account dpsf-id nonces)
                    (XI_1|ResyncSemiFungibleUserAnchorValues account dpsf-id nonces nonce-amounts)
                )
                true
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (URC_TrueFungibleStakeAnchorRefreshIgnis n-live)
                AQP|SC_NAME
                trigger
                [account dpsf-id]
            )
        )
    )
    (defun XE_ResyncNonFungibleUserAnchorValues:object{IgnisCollectorV4.OutputCumulator}
        (account:string dpnf-id:string nonces:[integer])
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (aids:[string] (UR_ANK|AnchorsForAsset dpnf-id))
                (n-live:integer (length aids))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (if (> n-live 0)
                (with-capability (ANK|C>UPDATE-DPNF account dpnf-id nonces)
                    (XI_1|ResyncNonFungibleUserAnchorValues account dpnf-id nonces)
                )
                true
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (URC_TrueFungibleStakeAnchorRefreshIgnis n-live)
                AQP|SC_NAME
                trigger
                [account dpnf-id]
            )
        )
    )
    (defun C_RevokeBoostClass:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string boost-class-id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIzClassOwner executor boost-class-id)
        (with-capability (ANK|C>REVOKE-BOOST-CLASS boost-class-id)
            (WU_BoostClass|Active boost-class-id false)
            (URCi_RevokeBoostClass)
        )
    )
    (defun C_IssueTrueFungibleAnchor:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string anchor-name:string dptf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dptf-amount:decimal)
        (P|UEV_IMC)
        (with-capability (ANK|C>ISSUE-DPTF executor anchor-name dptf-id acnoi boost-class-name-or-id anchor-precision anchor-promile dptf-amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (boost-class-id:string (if acnoi (XI_IssueBoostClass boost-class-name-or-id executor) boost-class-name-or-id))
                    (fungibility:[bool] [true true])
                    (anchor-id:string
                        (XI_IssueAnchor 
                            anchor-name dptf-id fungibility boost-class-id anchor-precision anchor-promile
                            dptf-amount 0 BAR BAR -1
                        )
                    )
                )
                (XI_PlaceAnchorInBookkeeping anchor-id dptf-id boost-class-id)
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueAnchorStoa acnoi))
                (URCi_IssueAnchor "AQP-ANK|C_IssueTrueFungibleAnchor" (if acnoi [anchor-id boost-class-id] [anchor-id]))
            )
        )
    )
    (defun C_IssueSemiFungibleAnchor:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string anchor-name:string dpsf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpsf-nonce:integer)
        (P|UEV_IMC)
        (with-capability (ANK|C>ISSUE-DPSF executor anchor-name dpsf-id acnoi boost-class-name-or-id anchor-precision anchor-promile dpsf-nonce)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (boost-class-id:string (if acnoi (XI_IssueBoostClass boost-class-name-or-id executor) boost-class-name-or-id))
                    (fungibility:[bool] [false true])
                    (anchor-id:string
                        (XI_IssueAnchor 
                            anchor-name dpsf-id fungibility boost-class-id anchor-precision anchor-promile
                            0.0 dpsf-nonce BAR BAR -1
                        )
                    )
                )
                (XI_PlaceAnchorInBookkeeping anchor-id dpsf-id boost-class-id)
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueAnchorStoa acnoi))
                (URCi_IssueAnchor "AQP-ANK|C_IssueSemiFungibleAnchor" (if acnoi [anchor-id boost-class-id] [anchor-id]))
            )
        )
    )
    (defun C_IssueNonFungibleAnchor:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-trait-key:string dpnf-trait-value:string)
        (P|UEV_IMC)
        (with-capability (ANK|C>ISSUE-DPNF executor anchor-name dpnf-id acnoi boost-class-name-or-id anchor-precision anchor-promile dpnf-trait-key dpnf-trait-value)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (boost-class-id:string (if acnoi (XI_IssueBoostClass boost-class-name-or-id executor) boost-class-name-or-id))
                    (fungibility:[bool] [false false])
                    (anchor-id:string
                        (XI_IssueAnchor
                            anchor-name dpnf-id fungibility boost-class-id anchor-precision anchor-promile
                            0.0 0 dpnf-trait-key dpnf-trait-value -1
                        )
                    )
                )
                (XI_PlaceAnchorInBookkeeping anchor-id dpnf-id boost-class-id)
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueAnchorStoa acnoi))
                (URCi_IssueAnchor "AQP-ANK|C_IssueNonFungibleAnchor" (if acnoi [anchor-id boost-class-id] [anchor-id]))
            )
        )
    )
    (defun C_IssueNonFungibleSetAnchor:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-nonce-class:integer)
        (P|UEV_IMC)
        (with-capability (ANK|C>ISSUE-DPNF-SET executor anchor-name dpnf-id acnoi boost-class-name-or-id anchor-precision anchor-promile dpnf-nonce-class)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (boost-class-id:string (if acnoi (XI_IssueBoostClass boost-class-name-or-id executor) boost-class-name-or-id))
                    (fungibility:[bool] [false false])
                    (anchor-id:string
                        (XI_IssueAnchor
                            anchor-name dpnf-id fungibility boost-class-id anchor-precision anchor-promile
                            0.0 0 BAR BAR dpnf-nonce-class
                        )
                    )
                )
                (XI_PlaceAnchorInBookkeeping anchor-id dpnf-id boost-class-id)
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueAnchorStoa acnoi))
                (URCi_IssueAnchor "AQP-ANK|C_IssueNonFungibleSetAnchor" (if acnoi [anchor-id boost-class-id] [anchor-id]))
            )
        )
    )
    (defun C_RevokeAnchor:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string anchor-id:string)
        (P|UEV_IMC)
        (with-capability (ANK|C>REVOKE executor anchor-id)
            (WU_Anchor|State anchor-id false)
            (XI_RevokeAnchorBookkeeping anchor-id)
            (URCi_RevokeAnchor)
        )
    )
)


;; --- tables for 01_ANK.pact (8 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table ANK|T|Anchor)
;; (create-table ANK|T|BoostClass)
;; (create-table ANK|T|AssetAnchors)
;; (create-table ANK|T|BoostClassScoreLinks)
;; (create-table ANK|T|Anchors)
;; (create-table ANK|T|UserBoost)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact ============
(interface AcquisitionScoresV16
    @doc "Interface for the AQP scoring layer. Declares readers for score config/totals, \
        \ per-(account,pool,score) user weights, SF nonce weights, and NF trait/class \
        \ definitions with revision nonces; stake-weight URC_ deltas; XE_ hooks for \
        \ aqpool/fvt links and applying stake deltas; and \
        \ C_Issue/C_Control/C_CreateBoostLink/C_IssueTriplet/score-definition and \
        \ score-model client entrypoints returning IGNIS OutputCumulators."
    (defun P|UEV_IMC ())
    (defun UCk_UserScore:string (ouronet-account:string pool-id:string score-id:string))
    (defun UCk_SFScore:string (score-id:string dpsf-id:string nonce:integer))
    (defun UCk_NFScore:string (score-id:string dpnf-id:string trait-key:string trait-value:string dpnf-nonce-class:integer))
    (defun UCk_SFDefRevision:string (score-id:string dpsf-id:string))
    (defun UCk_NFDefRevision:string (score-id:string dpnf-id:string))
    (defun UCk_NFTraitKeys:string (score-id:string dpnf-id:string))
    (defun UCk_Triplet:string (bronze-score-id:string silver-score-id:string golden-score-id:string))
    (defun UR_SCR|ScoreOwnerKonto:string (score-id:string))
    (defun UR_SCR|ScoreCanUpgrade:bool (score-id:string))
    (defun UR_SCR|ScoreCanChangeOwner:bool (score-id:string))
    (defun UR_SCR|ScoreBoostClassLink:string (score-id:string))
    (defun UR_SCR|ScoreBoostLink:string (score-id:string))
    (defun UR_SCR|ScoreAqpoolLink:string (score-id:string))
    (defun UR_SCR|ScoreFvtLink:string (score-id:string))
    (defun UR_SCR|ScoreDebBoost:bool (score-id:string))
    (defun UR_SCR|ScoreDriftLocked:bool (score-id:string))
    (defun UR_SCR|ScorePrecision:integer (score-id:string))
    (defun UR_SCR|ScoreTotalBaseScore:decimal (score-id:string))
    (defun UR_SCR|ScoreTotalBoostedScore:decimal (score-id:string))
    (defun UR_SCR|ScoreTotalDebScore:decimal (score-id:string))
    (defun UR_SCR|ScoreTotalBaseDebScore:decimal (score-id:string))
    (defun UR_SCR|ScoreTotalBoostedDebScore:decimal (score-id:string))
    (defun UR_SCR|ScoreNzsCount:integer (score-id:string))
    (defun UR_SCR|ScoreVacateGeneration:integer (score-id:string))
    (defun UR_SCR|ScoreClass:integer (score-id:string))
    (defun UR_SCR|ScoreLpDenominator:string (score-id:string))
    (defun UR_SCR|ScoreMxFrozen:decimal (score-id:string))
    (defun UR_SCR|ScoreMxSleeping:decimal (score-id:string))
    (defun UR_SCR|ScoreMxHibernated:decimal (score-id:string))
    (defun UR_SCR|ScoreSftEquality:bool (score-id:string))
    (defun UR_SCR|SingleShareWeight:bool (score-id:string))
    (defun UR_SCR|ScoreNftScoreModel:integer (score-id:string))
    (defun UR_SCR|ScoreScoreId:string (score-id:string))
    (defun UR_U-SCR|UserScoreBaseScore:decimal (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScoreBoostedScore:decimal (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScoreDebScore:decimal (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScoreBaseDebScore:decimal (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScoreBoostedDebScore:decimal (ouronet-account:string pool-id:string score-id:string))
    (defun URC_U-SCR|UserScoreDebStale:bool (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScoreOuronetAccount:string (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScorePoolId:string (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScoreScoreId:string (ouronet-account:string pool-id:string score-id:string))
    (defun UR_S-DEF|SFScoreNonceScoreValue:decimal (score-id:string dpsf-id:string nonce:integer))
    (defun UR_S-DEF|SFScoreScoreId:string (score-id:string dpsf-id:string nonce:integer))
    (defun UR_S-DEF|SFScoreDpsfId:string (score-id:string dpsf-id:string nonce:integer))
    (defun UR_S-DEF|SFScoreNonce:integer (score-id:string dpsf-id:string nonce:integer))
    (defun UR_N-DEF|NFTraitScoreTraitScoreValue:decimal (score-id:string dpnf-id:string trait-key:string trait-value:string))
    (defun UR_N-DEF|NFTraitScoreScoreId:string (score-id:string dpnf-id:string trait-key:string trait-value:string))
    (defun UR_N-DEF|NFTraitScoreDpnfId:string (score-id:string dpnf-id:string trait-key:string trait-value:string))
    (defun UR_N-DEF|NFTraitScoreTraitKey:string (score-id:string dpnf-id:string trait-key:string trait-value:string))
    (defun UR_N-DEF|NFTraitScoreTraitValue:string (score-id:string dpnf-id:string trait-key:string trait-value:string))
    (defun UR_N-DEF|NFClassScoreTraitScoreValue:decimal (score-id:string dpnf-id:string dpnf-nonce-class:integer))
    (defun UR_N-DEF|NFClassScoreScoreId:string (score-id:string dpnf-id:string dpnf-nonce-class:integer))
    (defun UR_N-DEF|NFClassScoreDpnfId:string (score-id:string dpnf-id:string dpnf-nonce-class:integer))
    (defun UR_N-DEF|NFClassScoreNonceClass:integer (score-id:string dpnf-id:string dpnf-nonce-class:integer))
    (defun UR_S-DEF-REV|SFDefRevisionRevisionNonce:integer (score-id:string dpsf-id:string))
    (defun UR_S-DEF-REV|SFDefRevisionScoreId:string (score-id:string dpsf-id:string))
    (defun UR_S-DEF-REV|SFDefRevisionDpsfId:string (score-id:string dpsf-id:string))
    (defun UR_N-DEF-REV|NFDefRevisionGlobalRevisionNonce:integer (score-id:string dpnf-id:string))
    (defun UR_N-DEF-REV|NFDefRevisionTraitRevisionNonce:integer (score-id:string dpnf-id:string))
    (defun UR_N-DEF-REV|NFDefRevisionClassRevisionNonce:integer (score-id:string dpnf-id:string))
    (defun UR_N-DEF-REV|NFDefRevisionScoreId:string (score-id:string dpnf-id:string))
    (defun UR_N-DEF-REV|NFDefRevisionDpnfId:string (score-id:string dpnf-id:string))
    (defun UR_SCR|TripletBronzeScoreId:string (triplet-id:string))
    (defun UR_SCR|TripletSilverScoreId:string (triplet-id:string))
    (defun UR_SCR|TripletGoldenScoreId:string (triplet-id:string))
    (defun UR_SCR|TripletCategory:string (triplet-id:string))
    (defun UR_SCR|TripletId:string (triplet-id:string))
    (defun UR_SCR|TripletTrueTriplet:bool (triplet-id:string))
    (defun UR_SCR|ScoreTriplet:bool (score-id:string))
    (defun UR_SCR|ScoreTripletId:string (score-id:string))
    (defun URC_TripletExists:bool (triplet-id:string))
    (defun URC_ScoreExists:bool (score-id:string))
    (defun URC_ScoreEntityExists:bool (score-entity-id:string))
    (defun URC_ScoreEntityType:integer (score-entity-id:string))
    (defun URC_ScoreEntityAnchorId:string (score-entity-id:string))
    (defun URC_ScoreEntityMemberIds:[string] (score-entity-id:string))
    (defun URC_ScoreEntityFvtLinksAllBar:bool (score-entity-id:string))
    (defun URC_ModelCollectableId:string (model-id:string))
    (defun URC_ModelScoreClass:integer (model-id:string))
    (defun URC_ModelMemberScoreIds:[string] (model-id:string agency-name:string))
    (defun URC_ModelEntityId:string (model-id:string agency-name:string))
    (defun URC_TripletCategoryMatchesFvtClass:bool (triplet-category:string fvt-class:integer))
    (defun URC_SignedBaseDeltaForDpnfStake:decimal (score-id:string dpnf-id:string nonces:[integer] nonce-amounts:[integer] direction:bool))
    (defun URC_IsTrueTriplet:bool (id0:string id1:string id2:string))
    (defun URH_SCR|AllScoreIds:[string] ())
    (defun URH_SCR|SFScoreDefinition:[object{AcquisitionSchemasV10.SCR|SF|Schema}] (score-id:string dpsf-id:string))
    (defun URH_SCR|NFTraitScoreDefinition:[object{AcquisitionSchemasV10.SCR|NF|TraitSchema}] (score-id:string dpnf-id:string))
    (defun URH_SCR|NFClassScoreDefinition:[object{AcquisitionSchemasV10.SCR|NF|ClassSchema}] (score-id:string dpnf-id:string))
    (defun URH_SCR|ScoreDefinedSemiFungibles:[string] (score-id:string))
    (defun URH_SCR|ScoreDefinedNonFungibles:[string] (score-id:string))
    (defun URCi_IssueScore:object{IgnisCollectorV4.OutputCumulator} (owner-konto:string output:[string]))
    (defun URCi_IssueScoreStoa:decimal ())
    (defun URCi_RotateOwnership:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_Control:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_SetSingleShareWeight:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_LockScoreDrift:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_IssueTriplet:object{IgnisCollectorV4.OutputCumulator} (silver-score-id:string output:[string]))
    (defun URCi_IssueSemiFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string nonces:[integer]))
    (defun URCi_IssueNonFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string trait-keys:[string]))
    (defun URCi_IssueNonFungibleSetScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string dpnf-nonce-classes:[integer]))
    (defun URCi_IssueScoreModel:object{IgnisCollectorV4.OutputCumulator} (op-key:string patron:string output:[string]))
    (defun URCi_CombineTripletModel:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun UEV_NonFungibleScoreDefinition
        (score-id:string dpnf-id:string trait-score-values:[decimal] trait-keys:[string] trait-values:[string] dpnf-nonce-classes:[integer])
    )
    (defun XE_CreateAqpoolLink:string
        (score-id:string pool-id:string)
    )
    (defun XE_RevokeAqpoolLink:string
        (score-id:string pool-id:string)
    )
    (defun XE_CreateFvtLink:string
        (score-id:string fvt-id:string)
    )
    (defun XE_CreateFvtLinksForEntity:string
        (score-entity-id:string fvt-id:string)
    )
    (defun XE_ApplyTrueFungibleStakeDelta:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool employed-ids:[string] native-leg:bool)
    )
    (defun XE_IssueLiquidityScore:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal))
    (defun XE_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string boost-class-id:string))
    (defun XE_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string boost-score-id:string))
    (defun XE_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator} (executor:string score-id:string))
    (defun XE_IssueTriplet:object{IgnisCollectorV4.OutputCumulator} (executor:string bronze-score-id:string silver-score-id:string golden-score-id:string))
    (defun XE_RefreshUserScoreDeb:string (ouronet-account:string pool-id:string score-id:string))
    (defun XE_NukeScoreForVacate:string (score-id:string))
    (defun XE_ApplyOrtoFungibleStakeDelta:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string beneficiary-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool employed-ids:[string])
    )
    (defun XE_ApplyCollectableStakeDelta:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
            employed-ids:[string]
        )
    )
    (defun C_IssueLiquidityScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
    )
    (defun C_IssueTrueFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer mx-frozen:decimal)
    )
    (defun C_IssueOrtoFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
    )
    (defun C_IssueSemiFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer sft-equality:bool)
    )
    (defun C_IssueNonFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer nft-score-model:integer)
    )
    (defun C_RotateOwnership:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string score-id:string))
    (defun C_Control:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-id:string new-can-upgrade:bool new-can-change-owner:bool))
    (defun C_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-id:string boost-class-id:string))
    (defun C_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-id:string boost-score-id:string))
    (defun C_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-id:string))
    (defun C_SetSingleShareWeight:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-id:string flag:bool))
    (defun C_LockScoreDrift:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-id:string))
    (defun C_IssueTriplet:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
    )
    (defun C_IssueSemiFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
    )
    (defun C_IssueNonFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string dpnf-id:string trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
    )
    (defun C_IssueNonFungibleSetScoreDefinition:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
    )
    (defun C_IssueSingleScoreModel:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string model-name:string score-class:integer collectable-id:string precision:integer nonces:[integer] nonce-score-values:[decimal] boost-class-id:string)
    )
    (defun C_CombineTripletScoreModel:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string model-name:string bronze-model-id:string silver-model-id:string golden-model-id:string)
    )
    (defun C_IssueScoreFromModel:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string model-id:string agency-name:string)
    )
    (defun XE_ApplyRawBaseDelta:string (ouronet-account:string pool-id:string score-id:string signed-base-delta:decimal))
    (defun XE_DrainBase:string (ouronet-account:string pool-id:string score-id:string))
    (defun XE_SetScoreMultipliers:string (score-id:string mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal))
    (defun UC_ComputeTripletId:string (bronze-score-id:string silver-score-id:string golden-score-id:string))
    (defun UC_DecayMonthsRemaining:integer (remaining-seconds:decimal cap-months:integer))
    (defun UC_MxAtMonths:decimal (mx-ceiling:decimal months:integer cap-months:integer))
    (defun UC_MxForRemaining:decimal (mx-ceiling:decimal remaining-seconds:decimal cap-months:integer))
    (defun UC_MxFrozenFloor:decimal (mx-sleeping:decimal))
    (defun UC_MxOrderingOk:bool (mx-frozen:decimal mx-sleeping:decimal))
    (defun UC_MxSleepIntervalOk:bool (mx-sleeping:decimal))
    (defun UC_SleepMonthsRemaining:integer (remaining-seconds:decimal))
    (defun UC_SleepMxAtMonths:decimal (mx-ceiling:decimal months:integer))
    (defun UCk_NFClassScore:string (score-id:string dpnf-id:string dpnf-nonce-class:integer))
    (defun UCk_NFTraitScore:string (score-id:string dpnf-id:string trait-key:string trait-value:string))
    (defun UCk_SleepStake:string (dpof-id:string nonce:integer))
    (defun UEV_DpnfStakeScoreContext (ouronet-account:string pool-id:string score-id:string))
    (defun UEV_DpofSpecialStakeScoreContext (ouronet-account:string pool-id:string score-id:string))
    (defun UEV_DpofStakeScoreContext (ouronet-account:string pool-id:string score-id:string))
    (defun UEV_DpsfStakeScoreContext (ouronet-account:string pool-id:string score-id:string))
    (defun UEV_DptfStakeScoreContext (ouronet-account:string pool-id:string score-id:string))
    (defun UEV_ExecutorIzScoreOwner (executor:string score-id:string))
    (defun UEV_IzNonFungibleScoreDefinitionTraitBranch:bool (trait-keys:[string] dpnf-nonce-classes:[integer]))
    (defun UEV_LpStakeScoreContext (ouronet-account:string pool-id:string score-id:string lp-id:string))
    (defun UEV_NonFungibleScoreDefinitionSet (dpnf-id:string precision:integer dpnf-nonce-classes:[integer] class-score-values:[decimal]))
    (defun UEV_NonFungibleScoreDefinitionTrait (dpnf-id:string precision:integer trait-keys:[string] trait-values:[string] trait-score-values:[decimal]))
    (defun UEV_SemiFungibleScoreDefinition (score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal]))
    (defun URH_SCR|PoolScoreIdsWithHolders:[string] (pool-id:string))
    (defun URH_SCR|ScoreHolderAccounts:[string] (pool-id:string score-id:string))
    (defun UR_SCR|ModelEntityType:integer (model-id:string))
    (defun UR_SCR|SleepRemainingAtStake:decimal (dpof-id:string nonce:integer))
    (defun UEV_ScoreNotCritical (score-id:string))
    (defun URC_StakeScoreDeltaIgnisUnit:decimal (score-id:string))
)
(module AQP-SCORE GOV
    (implements OuronetPolicyV2)
    (implements AcquisitionScoresV16)
    (defconst GOV|MD_AQP-SCORE                          (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|AQP-SCORE_ADMIN)))
    (defcap GOV|AQP-SCORE_ADMIN ()                      (enforce-guard GOV|MD_AQP-SCORE))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|AQP-SCORE|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|AQP-SCORE|CALLER))
        (compose-capability (SECURE))
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        (with-default-read P|MT P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := mp}
            mp
        )
    )
    (defun P|UEV_IMC ()
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
            )
            (ref-U|G::UEV_Any (P|UR_IMP))
        )
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        (with-capability (GOV|AQP-SCORE_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|AQP-SCORE_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" :
                            (if (contains policy-guard mp)
                                mp
                                (ref-U|LST::UC_AppL mp policy-guard)
                            )
                        }
                    )
                )
            )
        )
    )
    (defun P|A_RemoveIMP (policy-guard:guard)
        (with-capability (GOV|AQP-SCORE_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (!= policy-guard dg) "The module's own SECURE seed cannot be revoked")
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" : (ref-U|LST::UC_RemoveItem mp policy-guard)}
                    )
                )
            )
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        (with-capability (GOV|AQP-SCORE_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (contains dg policy-guards) "The module's own SECURE seed must be present")
                (write P|MT P|I
                    {"m-policies" : (distinct policy-guards)}
                )
            )
        )
    )
    (defun P|A_Define ()
        true
    )
    (defun P|A_DefineUnity ()
        (let
            (
                (ref-P|UNITY:module{stoa-ns.StoaPolicyV1} stoa-ns.UNITY)
                (mg:guard (create-capability-guard (P|AQP-SCORE|CALLER)))
            )
            (ref-P|UNITY::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst CT_SLEEP_MAX_SECONDS:decimal               788400000.0)
    (defconst CT_SLEEP_MONTHS:integer                    300)
    (defconst CT_SLEEP_MONTH_SECONDS:decimal             2628000.0)
    (defconst CT_HIBERNATE_MONTHS:integer                1200)
    (defconst CT_SIGNED_FLOOR_NOTE:string
        "Every URC_SignedBaseDeltaFor*Stake function floors the MAGNITUDE and applies the \
        \ direction sign afterwards, never the other way round. The reason is the invariant the \
        \ whole maintained-delta architecture rests on: A FULL UNSTAKE MUST REVERSE EXACTLY AND \
        \ NET TO 0. \
        \ \
        \ `floor` rounds toward NEGATIVE INFINITY, so flooring after the sign rounds a credit \
        \ DOWN and a debit AWAY FROM ZERO. For a weight that does not fit the score precision \
        \ that leaves one unit in the last place behind on every stake/unstake cycle: \
        \ \
        \   floor(+300.3333333, 6) = +300.333333 \
        \   floor(-300.3333333, 6) = -300.333334   -> the pair sums to -0.000001 \
        \ \
        \ The residue is SIGNED and always negative, so it accumulates: repeated cycles walk a \
        \ holder's base below zero and walk the score's `total-base` down with it, and nothing \
        \ reports it because deb-staleness never compares a base against its own history. \
        \ \
        \ IT WAS UNREACHABLE UNTIL DURATION-WEIGHTING ARRIVED, which is why the old form looked \
        \ correct for so long: every multiplier used to be a flat 2.0 or 1.0, products were exact \
        \ at score precision, and the floor never bit. A per-month multiplier is 1 + m*(c-1)/300, \
        \ which for almost every m is a non-terminating decimal -- so the fix had to land in the \
        \ same change that introduced the division. Pinned by [6.2.17] TX-RERATE-03." 
    )
    (defconst GAS|ISSUE-SCORE                       (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-score")))
    (defconst GAS|ISSUE-TRIPLET                     (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-triplet")))
    (defconst GAS|ISSUE-SCORE-MODEL                 (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-score-model")))
    (defconst CT_MX_HIBERNATED_DEFAULT:decimal          1.0)
    (defconst CT_MX_SLEEPING_DEFAULT:decimal            1.999)
    (defconst CT_MX_FROZEN_DEFAULT:decimal              2.998)
    (defconst CT_SCORE_MODEL_SINGLE:integer             1)
    (defconst CT_SCORE_MODEL_TRIPLET:integer            3)
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst AQP|SC_NAME                               (CT_AqpScName))
    (deftable SCR|T|Score:{AcquisitionSchemasV10.SCR|Schema})                         
    (defschema SCR|SleepStake
        remaining-at-stake:decimal          
    )
    (deftable SCR|T|UserScore:{AcquisitionSchemasV10.SCR|UserSchema})                 
    (deftable SCR|T|SleepStake:{SCR|SleepStake})                                            
    (deftable SCR|T|SF|Score:{AcquisitionSchemasV10.SCR|SF|Schema})                   
    (deftable SCR|T|NF|TraitScore:{AcquisitionSchemasV10.SCR|NF|TraitSchema})         
    (deftable SCR|T|NF|ClassScore:{AcquisitionSchemasV10.SCR|NF|ClassSchema})         
    (deftable SCR|T|SF|DefRevision:{AcquisitionSchemasV10.SCR|SF|DefRevision})        
    (deftable SCR|T|NF|DefRevision:{AcquisitionSchemasV10.SCR|NF|DefRevision})        
    (deftable SCR|T|NF|TraitKeys:{AcquisitionSchemasV10.SCR|NF|TraitKeys})            
    (deftable SCR|T|Triplet:{AcquisitionSchemasV10.SCR|Triplet})                      
    (deftable SCR|T|ScoreEntityModel:{AcquisitionSchemasV10.SCR|ScoreEntityModel})    
    (defcap SECURE ()
        true
    )
    (defcap SCR|XE>REFRESH-USER-SCORE-DEB (ouronet-account:string pool-id:string score-id:string)
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>NUKE-SCORE-FOR-VACATE (score-id:string)
        (let
            (
                (ref-UVV:module{stoa-ns.UnityVestaVaultV1} stoa-ns.UNITY)
            )
            (enforce (not (ref-UVV::UR_UVV|IzScoreCritical score-id))
                (format
                    "Score {} is CRITICAL -- it is linked to the Unity Vesta Vault. Eject it from the vault before vacating the pool."
                    [score-id]))
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XI>ISSUE-SCORE
        (
            score-name:string
            owner-konto:string
            precision:integer
            score-class:integer
            lp-denominator:string
            mx-frozen:decimal
            mx-sleeping:decimal
            mx-hibernated:decimal
            nft-score-model:integer
        )
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
            )
            (enforce
                (fold (and) true
                    [
                        (>= score-class 0)
                        (<= score-class 4)
                        (>= precision 3)
                        (<= precision 24)
                        (>= mx-frozen 1.0)
                        (>= mx-sleeping 1.0)
                        (>= mx-hibernated 1.0)
                        (UC_MxSleepIntervalOk mx-sleeping)
                        (fold (or) false [(= nft-score-model -1) (= nft-score-model 0) (= nft-score-model 1)])
                    ]
                )
                "Invalid precision, score-class, nft-score-model, or a multiplier below 1.0"
            )
            (enforce
                (if (= score-class 0)
                    (!= lp-denominator BAR)
                    (= lp-denominator BAR)
                )
                "lp-denominator must be non-BAR for class 0 and BAR for classes 1-4"
            )
            (ref-U|ATS::UEV_AutostakeIndex score-name)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (ref-DALOS::UEV_EnforceAccountType owner-konto false)
            (ref-U|DALOS::UEV_Fee mx-frozen)
            (ref-U|DALOS::UEV_Fee mx-sleeping)
            (ref-U|DALOS::UEV_Fee mx-hibernated)
            (if (= score-class 0)
                (let
                    (
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    )
                    (ref-DPTF::UEV_id lp-denominator)
                )
                true
            )
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>ISSUE-LIQUIDITY-SCORE
        (owner-konto:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 0 lp-denominator mx-frozen mx-sleeping CT_MX_HIBERNATED_DEFAULT -1)
        )
    )
    (defcap SCR|C>ISSUE-TRUE-FUNGIBLE-SCORE
        (owner-konto:string score-name:string precision:integer mx-frozen:decimal)
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 1 BAR mx-frozen CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT -1)
        )
    )
    (defcap SCR|C>ISSUE-ORTO-FUNGIBLE-SCORE
        (owner-konto:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 2 BAR (UC_MxFrozenFloor mx-sleeping) mx-sleeping mx-hibernated -1)
        )
    )
    (defcap SCR|C>ISSUE-SEMI-FUNGIBLE-SCORE
        (owner-konto:string score-name:string precision:integer sft-equality:bool)
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 3 BAR CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT -1)
        )
    )
    (defcap SCR|C>ISSUE-NON-FUNGIBLE-SCORE
        (owner-konto:string score-name:string precision:integer nft-score-model:integer)
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 4 BAR CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT nft-score-model)
        )
    )
    (defcap SCR|C>ROTATE-OWNERSHIP-SCORE (score-id:string new-owner-konto:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-now:string (UR_SCR|ScoreOwnerKonto score-id))
                (can-change-owner:bool (UR_SCR|ScoreCanChangeOwner score-id))
            )
            (enforce
                (and can-change-owner (!= new-owner-konto owner-now))
                "Score owner rotation requires can-change-owner true and a distinct new owner-konto"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-now)
            (ref-DALOS::UEV_EnforceAccountType new-owner-konto false)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>CONTROL-SCORE (score-id:string new-can-upgrade:bool new-can-change-owner:bool)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (can-upgrade:bool (UR_SCR|ScoreCanUpgrade score-id))
            )
            (enforce can-upgrade "Score control requires can-upgrade true")
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|XE>DRAIN-BASE
        (ouronet-account:string pool-id:string score-id:string)
        (enforce
            (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
            "Score is not linked to that pool"
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>APPLY-RAW-BASE-DELTA
        (ouronet-account:string pool-id:string score-id:string signed-base-delta:decimal)
        (let
            (
                (current:decimal (UR_U-SCR|UserScoreBaseScore ouronet-account pool-id score-id))
            )
            (enforce
                (>= (+ current signed-base-delta) 0.0)
                (format "Base would go negative: {} + {} on score {}" [current signed-base-delta score-id])
            )
        )
        (enforce
            (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
            "Score is not employed by that pool"
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|C>UPDATE-MULTIPLIERS
        (score-id:string mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (UR_SCR|ScoreOwnerKonto score-id))
            (ref-U|DALOS::UEV_Fee mx-frozen)
            (ref-U|DALOS::UEV_Fee mx-sleeping)
            (ref-U|DALOS::UEV_Fee mx-hibernated)
            (enforce
                (fold (and) true
                    [ (>= mx-frozen 1.0)
                      (>= mx-sleeping 1.0)
                      (>= mx-hibernated 1.0)
                      (UC_MxSleepIntervalOk mx-sleeping)
                      (UC_MxOrderingOk mx-frozen mx-sleeping) ])
                "every multiplier must be >= 1.0, (mx-sleeping - 1) must divide by 3 exactly, and mx-frozen >= 2*mx-sleeping - 1"
            )
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>SET-SINGLE-SHARE-WEIGHT (score-id:string flag:bool)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreNzsCount score-id) 0)
                        (not (UR_SCR|ScoreDriftLocked score-id))
                    ]
                )
                "The score must have no stakers (nzs-count = 0) -- vacate to reconfigure -- and must not be drift-locked"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>ENABLE-DEB-BOOST-SCORE (score-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (deb-boost:bool (UR_SCR|ScoreDebBoost score-id))
            )
            (enforce
                (fold (and) true
                    [
                        (not deb-boost)
                        (= (UR_SCR|ScoreNzsCount score-id) 0)
                        (not (UR_SCR|ScoreDriftLocked score-id))
                    ]
                )
                "Deb-boost must be off, the score must have no stakers (nzs-count = 0) — vacate to reconfigure — and the score must not be drift-locked"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>LOCK-SCORE-DRIFT (score-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (enforce
                (fold (and) true
                    [
                        (not (UR_SCR|ScoreDriftLocked score-id))
                        (not (UR_SCR|ScoreDebBoost score-id))
                        (= (UR_SCR|ScoreBoostClassLink score-id) BAR)
                    ]
                )
                "SCR|C>LOCK-SCORE-DRIFT: already locked, or the score can still drift -- deb-boost must be off and boost-class-link must be BAR"
            )
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>ISSUE-SF-SCORE-DEFINITION
        (score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-DPDC-F:module{DpdcFragmentsV4} DPDC-F)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (precision:integer (UR_SCR|ScorePrecision score-id))
                (l1:integer (length nonces))
            )
            (UEV_SemiFungibleScoreDefinition score-id dpsf-id nonces nonce-score-values)
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreNzsCount score-id) 0)
                        (not (UR_SCR|ScoreDriftLocked score-id))
                    ]
                )
                "the score must have no stakers (nzs-count = 0) — vacate to reconfigure — and the score must not be drift-locked"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (nonce:integer (at idx nonces))
                            (abs-nonce:integer (abs nonce))
                            (nonce-score-value:decimal (at idx nonce-score-values))
                        )
                        (ref-DPDC::UEV_Nonce dpsf-id true abs-nonce)
                        (if (< nonce 0)
                            (ref-DPDC-F::UEV_IzNonceFragmented dpsf-id true abs-nonce)
                            true
                        )
                        (enforce
                            (and (= (floor nonce-score-value precision) nonce-score-value) (>= nonce-score-value 0.0))
                            (format
                                "Nonce score value {} must be non-negative and match score precision {}"
                                [nonce-score-value precision]
                            )
                        )
                    )
                )
                (enumerate 0 (- l1 1))
            )
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>ISSUE-NF-SCORE-DEFINITION
        (score-id:string dpnf-id:string trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
        @event
        (UEV_NonFungibleScoreDefinition score-id dpnf-id trait-score-values trait-keys trait-values [])
        (compose-capability (SCR|XI>X_ISSUE-NF-SCORE-DEFINITION score-id dpnf-id))
    )
    (defcap SCR|C>ISSUE-NF-SET-SCORE-DEFINITION
        (score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
        @event
        (UEV_NonFungibleScoreDefinition score-id dpnf-id class-score-values [] [] dpnf-nonce-classes)
        (compose-capability (SCR|XI>X_ISSUE-NF-SCORE-DEFINITION score-id dpnf-id))
    )
    (defcap SCR|XI>X_ISSUE-NF-SCORE-DEFINITION
        (score-id:string dpnf-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPDC:module{DpdcV4} DPDC)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (score-row-id:string (UR_SCR|ScoreScoreId score-id))
                (score-class:integer (UR_SCR|ScoreClass score-id))
            )
            (enforce
                (and (= score-row-id score-id) (= score-class 4))
                "Invalid score/dpnf: score must exist as DPNF (class 4) with matching score-id"
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreNzsCount score-id) 0)
                        (not (UR_SCR|ScoreDriftLocked score-id))
                    ]
                )
                "the score must have no stakers (nzs-count = 0) — vacate to reconfigure — and the score must not be drift-locked"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (ref-DPDC::UEV_id dpnf-id false)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>CREATE-BOOST-CLASS-LINK-SCORE (score-id:string boost-class-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
            )
            (enforce
                (fold (and) true
                    [
                        (!= boost-class-id BAR)
                        (= (UR_SCR|ScoreNzsCount score-id) 0)
                        (not (UR_SCR|ScoreDriftLocked score-id))
                    ]
                )
                "boost-class-id must be non-BAR, the score must have no stakers (nzs-count = 0) — vacate to reconfigure — and the score must not be drift-locked"
            )
            (enforce (ref-ANK::UR_BC|Active boost-class-id) "BoostClass must be active")
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>CREATE-BOOST-LINK-SCORE (score-id:string boost-score-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (boost-row-sid:string (UR_SCR|ScoreScoreId boost-score-id))
            )
            (enforce
                (fold (and) true
                    [
                        (!= boost-score-id BAR)
                        (!= boost-score-id score-id)
                        (= boost-row-sid boost-score-id)
                        (= (UR_SCR|ScoreNzsCount score-id) 0)
                        (not (UR_SCR|ScoreDriftLocked score-id))
                    ]
                )
                "SCR|C>CREATE-BOOST-LINK-SCORE: boost-score-id must exist, be non-BAR, not equal this score-id (no self-link); the score must have no stakers (nzs-count = 0) — vacate to reconfigure — and must not be drift-locked"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>ISSUE-TRIPLET
        (executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto bronze-score-id))
                (bronze-row-sid:string (UR_SCR|ScoreScoreId bronze-score-id))
                (silver-row-sid:string (UR_SCR|ScoreScoreId silver-score-id))
                (golden-row-sid:string (UR_SCR|ScoreScoreId golden-score-id))
                (bronze-owner:string (UR_SCR|ScoreOwnerKonto bronze-score-id))
                (silver-owner:string (UR_SCR|ScoreOwnerKonto silver-score-id))
                (golden-owner:string (UR_SCR|ScoreOwnerKonto golden-score-id))
                (class-b:integer (UR_SCR|ScoreClass bronze-score-id))
                (class-s:integer (UR_SCR|ScoreClass silver-score-id))
                (class-g:integer (UR_SCR|ScoreClass golden-score-id))
                (cat:string (URC_TripletCategoryForClass class-b))
            )
            (enforce
                (fold (and) true
                    [
                        (= bronze-row-sid bronze-score-id)
                        (= silver-row-sid silver-score-id)
                        (= golden-row-sid golden-score-id)
                        (!= bronze-score-id silver-score-id)
                        (!= bronze-score-id golden-score-id)
                        (!= silver-score-id golden-score-id)
                        (= executor owner-konto)
                        (= bronze-owner owner-konto)
                        (= silver-owner owner-konto)
                        (= golden-owner owner-konto)
                        (= class-b class-s)
                        (= class-s class-g)
                        (!= cat "INVALID")
                        (not (UR_SCR|ScoreTriplet bronze-score-id))
                        (not (UR_SCR|ScoreTriplet silver-score-id))
                        (not (UR_SCR|ScoreTriplet golden-score-id))
                    ]
                )
                "SCR|C>ISSUE-TRIPLET: executor must be the scores' owner; scores must exist, be distinct, same owner and score-class, valid category, not already in a triplet"
            )
            (if (= class-b 0)
                (enforce
                    (and
                        (= (UR_SCR|ScoreLpDenominator bronze-score-id)
                           (UR_SCR|ScoreLpDenominator silver-score-id))
                        (= (UR_SCR|ScoreLpDenominator silver-score-id)
                           (UR_SCR|ScoreLpDenominator golden-score-id))
                    )
                    "LP triplet requires identical lp-denominator on all three scores"
                )
                true
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical bronze-score-id)
            (UEV_ScoreNotCritical silver-score-id)
            (UEV_ScoreNotCritical golden-score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|XE>CREATE-AQPOOL-LINK (score-id:string pool-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (aqpool-link:string (UR_SCR|ScoreAqpoolLink score-id))
            )
            (enforce
                (and (= aqpool-link BAR) (!= pool-id BAR))
                "Aqpool link slot must be unset and pool-id must be non-BAR"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|XE>REVOKE-AQPOOL-LINK (score-id:string pool-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (aqpool-link:string (UR_SCR|ScoreAqpoolLink score-id))
            )
            (enforce
                (and (= aqpool-link pool-id) (!= pool-id BAR))
                "Aqpool link must match pool-id and pool-id must be non-BAR"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|XE>CREATE-FVT-LINK (score-id:string fvt-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (fvt-link:string (UR_SCR|ScoreFvtLink score-id))
            )
            (enforce
                (and (= fvt-link BAR) (!= fvt-id BAR))
                "FVT link slot must be unset and fvt-id must be non-BAR"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|XE>UPDATE-LP-STAKE-DPTF-LP
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            lp-id:string
            lp-amount:decimal
            native-or-frozen:bool
            direction:bool
        )
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-DPTF::UEV_id lp-id)
            (ref-DPTF::UEV_Amount lp-id lp-amount)
            (UEV_LpStakeScoreContext ouronet-account pool-id score-id lp-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>UPDATE-LP-STAKE-ORTO-LP
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
        )
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (l1:integer (length nonces))
                (l2:integer (length nonce-amounts))
            )
            (enforce
                (fold (and) true
                    [
                        (= l1 l2)
                        (> l1 0)
                    ]
                )
                "orto LP stake score update: nonces and nonce-amounts must have equal positive length"
            )
            (ref-DPOF::UEV_id dpof-id)
            (map
                (lambda (idx:integer)
                    (let
                        (
                            (n:integer (at idx nonces))
                            (q:decimal (at idx nonce-amounts))
                        )
                        (ref-DPOF::UEV_Amount dpof-id q)
                        (enforce (= q (ref-DPOF::UR_NonceSupply dpof-id n)) "orto LP stake requires whole nonce supply")
                    )
                )
                (enumerate 0 (- l1 1))
            )
            (UEV_LpStakeScoreContext ouronet-account pool-id score-id dpof-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>UPDATE-STAKE-DPTF
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dptf-id:string
            dptf-amount:decimal
            native-or-frozen:bool
            direction:bool
        )
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-DPTF::UEV_id dptf-id)
            (ref-DPTF::UEV_Amount dptf-id dptf-amount)
            (UEV_DptfStakeScoreContext ouronet-account pool-id score-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>UPDATE-STAKE-DPOF
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
        )
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (l1:integer (length nonces))
                (l2:integer (length nonce-amounts))
            )
            (enforce
                (fold (and) true [(= l1 l2) (> l1 0)])
                "DPOF stake score update: nonces and nonce-amounts must have equal positive length"
            )
            (ref-DPOF::UEV_id dpof-id)
            (map
                (lambda (idx:integer)
                    (ref-DPOF::UEV_Amount dpof-id (at idx nonce-amounts))
                )
                (enumerate 0 (- l1 1))
            )
            (UEV_DpofStakeScoreContext ouronet-account pool-id score-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>UPDATE-STAKE-DPOF-SPECIAL
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            sleeping-or-hibernating:bool
            direction:bool
        )
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (l1:integer (length nonces))
                (l2:integer (length nonce-amounts))
            )
            (enforce
                (fold (and) true [(= l1 l2) (> l1 0)])
                "special DPOF stake score update: nonces and nonce-amounts must have equal positive length"
            )
            (ref-DPOF::UEV_id dpof-id)
            (map
                (lambda (idx:integer)
                    (ref-DPOF::UEV_Amount dpof-id (at idx nonce-amounts))
                )
                (enumerate 0 (- l1 1))
            )
            (UEV_DpofSpecialStakeScoreContext ouronet-account pool-id score-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>UPDATE-STAKE-DPSF
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpsf-id:string
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (l1:integer (length nonces))
                (l2:integer (length nonce-amounts))
            )
            (enforce
                (fold (and) true [(= l1 l2) (> l1 0)])
                "DPSF stake score update: nonces and nonce-amounts must have equal positive length"
            )
            (ref-DPDC::UEV_id dpsf-id true)
            (map
                (lambda (idx:integer)
                    (let
                        (
                            (n:integer (at idx nonces))
                            (q:integer (at idx nonce-amounts))
                        )
                        (ref-DPDC::UEV_Nonce dpsf-id true n)
                        (enforce (> q 0) "DPSF stake nonce amount must be positive")
                    )
                )
                (enumerate 0 (- l1 1))
            )
            (UEV_DpsfStakeScoreContext ouronet-account pool-id score-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>UPDATE-STAKE-DPNF
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpnf-id:string
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (l1:integer (length nonces))
                (l2:integer (length nonce-amounts))
            )
            (enforce
                (fold (and) true [(= l1 l2) (> l1 0)])
                "DPNF stake score update: nonces and nonce-amounts must have equal positive length"
            )
            (ref-DPDC::UEV_id dpnf-id false)
            (map
                (lambda (idx:integer)
                    (let
                        (
                            (n:integer (at idx nonces))
                            (q:integer (at idx nonce-amounts))
                        )
                        (ref-DPDC::UEV_Nonce dpnf-id false n)
                        (enforce (> q 0) "DPNF stake nonce amount must be positive")
                    )
                )
                (enumerate 0 (- l1 1))
            )
            (UEV_DpnfStakeScoreContext ouronet-account pool-id score-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|C>ISSUE-SINGLE-SCORE-MODEL
        (patron:string executor:string model-name:string score-class:integer nonces:[integer] nonce-score-values:[decimal])
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (ref-DALOS::UEV_EnforceAccountExists patron)
            (enforce (not (URC_ScoreEntityModelExists (ref-U|DALOS::UDC_Makeid model-name))) "Model id already exists")
            (enforce (and (= (length nonces) (length nonce-score-values)) (> (length nonces) 0))
                "nonces and nonce-score-values must be the same non-empty length")
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|C>COMBINE-TRIPLET-SCORE-MODEL
        (patron:string executor:string model-name:string bronze-model-id:string silver-model-id:string golden-model-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (ref-DALOS::UEV_EnforceAccountExists patron)
            (enforce (not (URC_ScoreEntityModelExists (ref-U|DALOS::UDC_Makeid model-name))) "Model id already exists")
            (enforce
                (fold (and) true
                    [(URC_ScoreEntityModelExists bronze-model-id)
                     (URC_ScoreEntityModelExists silver-model-id)
                     (URC_ScoreEntityModelExists golden-model-id)])
                "The three sub-models must all exist")
            (enforce
                (fold (and) true
                    [(= (UR_SCR|ModelEntityType bronze-model-id) CT_SCORE_MODEL_SINGLE)
                     (= (UR_SCR|ModelEntityType silver-model-id) CT_SCORE_MODEL_SINGLE)
                     (= (UR_SCR|ModelEntityType golden-model-id) CT_SCORE_MODEL_SINGLE)])
                "The three sub-models must all be single")
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|C>ISSUE-SCORE-FROM-MODEL (patron:string owner-konto:string model-id:string)
        @event
        (enforce (URC_ScoreEntityModelExists model-id) "Model must exist")
        (compose-capability (SECURE))
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_EmptyCumulator ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )
    (defun CT_AqpScName:string
        ()
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::GOV|AQP|SC_NAME)
        )
    )
    (defun UDC_SCR|UserSchema:object{AcquisitionSchemasV10.SCR|UserSchema}
        (a:decimal b:decimal c:decimal c1:decimal c2:decimal g:integer d:string e:string f:string)
        {"base-score"           : a
        ,"boosted-score"        : b
        ,"deb-score"            : c
        ,"base-deb-score"       : c1
        ,"boosted-deb-score"    : c2
        ,"stamped-generation"   : g
        ,"ouronet-account"      : d
        ,"pool-id"              : e
        ,"score-id"             : f}
    )
    (defun UDC_SCR|SingularUserScoreDelta:object{AcquisitionSchemasV10.SCR|SingularUserScoreDelta}
        (
            new-user-base-score:decimal
            new-user-boosted-score:decimal
            new-user-deb-score:decimal
            new-user-base-deb-score:decimal
            new-user-boosted-deb-score:decimal
            nz-delta:integer
            delta-global-base-score:decimal
            delta-global-boosted-score:decimal
            delta-global-deb-score:decimal
            delta-global-base-deb-score:decimal
            delta-global-boosted-deb-score:decimal
        )
        {"new-user-base-score"              : new-user-base-score
        ,"new-user-boosted-score"           : new-user-boosted-score
        ,"new-user-deb-score"               : new-user-deb-score
        ,"new-user-base-deb-score"          : new-user-base-deb-score
        ,"new-user-boosted-deb-score"       : new-user-boosted-deb-score
        ,"nz-delta"                         : nz-delta
        ,"delta-global-base-score"          : delta-global-base-score
        ,"delta-global-boosted-score"       : delta-global-boosted-score
        ,"delta-global-deb-score"           : delta-global-deb-score
        ,"delta-global-base-deb-score"      : delta-global-base-deb-score
        ,"delta-global-boosted-deb-score"   : delta-global-boosted-deb-score}
    )
    (defun UDC_SCR|Schema:object{AcquisitionSchemasV10.SCR|Schema}
        (a:string b:bool c:bool d:string e:string f:string g:string v:bool w:string h:bool h2:bool i:integer j:decimal k:decimal l:decimal l1:decimal l2:decimal m:integer m2:integer n:integer o:string p:decimal q:decimal r:decimal s:bool t:integer u:string)
        {"owner-konto"          : a
        ,"can-upgrade"          : b
        ,"can-change-owner"     : c
        ,"boost-class-link"     : d
        ,"boost-link"           : e
        ,"aqpool-link"          : f
        ,"fvt-link"             : g
        ,"triplet"              : v
        ,"triplet-id"           : w
        ,"deb-boost"            : h
        ,"drift-locked"         : h2
        ,"precision"            : i
        ,"total-base-score"     : j
        ,"total-boosted-score"  : k
        ,"total-deb-score"      : l
        ,"total-base-deb-score"    : l1
        ,"total-boosted-deb-score" : l2
        ,"nzs-count"            : m
        ,"vacate-generation"    : m2
        ,"score-class"          : n
        ,"lp-denominator"       : o
        ,"mx-frozen"            : p
        ,"mx-sleeping"          : q
        ,"mx-hibernated"        : r
        ,"sft-equality"         : s
        ,"single-share-weight"  : true
        ,"nft-score-model"      : t
        ,"score-id"             : u}
    )
    (defun UDC_SCR|SF|Schema:object{AcquisitionSchemasV10.SCR|SF|Schema}
        (a:decimal b:string c:string d:integer)
        {"nonce-score-value" : a
        ,"score-id"          : b
        ,"dpsf-id"           : c
        ,"nonce"             : d}
    )
    (defun UDC_SCR|SF|DefRevision:object{AcquisitionSchemasV10.SCR|SF|DefRevision}
        (a:integer b:string c:string)
        {"revision-nonce" : a
        ,"score-id"       : b
        ,"dpsf-id"        : c}
    )
    (defun UDC_SCR|NF|TraitSchema:object{AcquisitionSchemasV10.SCR|NF|TraitSchema}
        (a:decimal b:string c:string d:string e:string)
        {"trait-score-value" : a
        ,"score-id"          : b
        ,"dpnf-id"           : c
        ,"trait-key"         : d
        ,"trait-value"       : e}
    )
    (defun UDC_SCR|NF|ClassSchema:object{AcquisitionSchemasV10.SCR|NF|ClassSchema}
        (a:decimal b:string c:string d:integer)
        {"trait-score-value"  : a
        ,"score-id"           : b
        ,"dpnf-id"            : c
        ,"dpnf-nonce-class"   : d}
    )
    (defun UDC_SCR|NF|DefRevision:object{AcquisitionSchemasV10.SCR|NF|DefRevision}
        (ga:integer tr:integer cl:integer score-id:string dpnf-id:string)
        {"global-revision-nonce" : ga
        ,"trait-revision-nonce"  : tr
        ,"class-revision-nonce"  : cl
        ,"score-id"              : score-id
        ,"dpnf-id"               : dpnf-id}
    )
    (defun UDC_SCR|Triplet:object{AcquisitionSchemasV10.SCR|Triplet}
        (bronze-score-id:string silver-score-id:string golden-score-id:string triplet-category:string triplet-id:string true-triplet:bool)
        {"bronze-score-id"  : bronze-score-id
        ,"silver-score-id"  : silver-score-id
        ,"golden-score-id"  : golden-score-id
        ,"triplet-category" : triplet-category
        ,"triplet-id"       : triplet-id
        ,"true-triplet"     : true-triplet}
    )
    (defun UDC_SCR|ScoreEntityModel:object{AcquisitionSchemasV10.SCR|ScoreEntityModel}
        (entity-type:integer score-class:integer collectable-id:string precision:integer
         nonces:[integer] nonce-score-values:[decimal] boost-class-id:string
         bronze-model-id:string silver-model-id:string golden-model-id:string model-id:string)
        {"entity-type"        : entity-type
        ,"score-class"        : score-class
        ,"collectable-id"     : collectable-id
        ,"precision"          : precision
        ,"nonces"             : nonces
        ,"nonce-score-values" : nonce-score-values
        ,"boost-class-id"     : boost-class-id
        ,"bronze-model-id"    : bronze-model-id
        ,"silver-model-id"    : silver-model-id
        ,"golden-model-id"    : golden-model-id
        ,"model-id"           : model-id}
    )
    (defun UCk_UserScore:string (ouronet-account:string pool-id:string score-id:string)
        (concat [ouronet-account BAR pool-id BAR score-id])
    )
    (defun UCk_SFScore:string (score-id:string dpsf-id:string nonce:integer)
        (concat [score-id BAR dpsf-id BAR (format "{}" [nonce])])
    )
    (defun UCk_NFScore:string (score-id:string dpnf-id:string trait-key:string trait-value:string dpnf-nonce-class:integer)
        (concat [score-id BAR dpnf-id BAR trait-key BAR trait-value BAR (format "{}" [dpnf-nonce-class])])
    )
    (defun UCk_NFTraitScore:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (concat [score-id BAR dpnf-id BAR trait-key BAR trait-value])
    )
    (defun UCk_NFClassScore:string (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        (concat [score-id BAR dpnf-id BAR (format "{}" [dpnf-nonce-class])])
    )
    (defun UCk_SFDefRevision:string (score-id:string dpsf-id:string)
        (concat [score-id BAR dpsf-id])
    )
    (defun UCk_NFTraitKeys:string (score-id:string dpnf-id:string)
        (concat [score-id BAR dpnf-id])
    )
    (defun UCk_NFDefRevision:string (score-id:string dpnf-id:string)
        (concat [score-id BAR dpnf-id])
    )
    (defun UCk_Triplet:string (bronze-score-id:string silver-score-id:string golden-score-id:string)
        (UC_ComputeTripletId bronze-score-id silver-score-id golden-score-id)
    )
    (defun UC_MxForRemaining:decimal
        (mx-ceiling:decimal remaining-seconds:decimal cap-months:integer)
        (if (= cap-months CT_HIBERNATE_MONTHS)
            mx-ceiling
            (UC_MxAtMonths
                mx-ceiling
                (UC_DecayMonthsRemaining remaining-seconds cap-months)
                cap-months)
        )
    )
    (defun UC_MxFrozenFloor:decimal (mx-sleeping:decimal)
        (- (* 2.0 mx-sleeping) 1.0)
    )
    (defun UC_MxSleepIntervalOk:bool (mx-sleeping:decimal)
        (= (mod (round (* (- mx-sleeping 1.0) 10000.0)) 3) 0)
    )
    (defun UC_MxOrderingOk:bool (mx-frozen:decimal mx-sleeping:decimal)
        (>= mx-frozen (UC_MxFrozenFloor mx-sleeping))
    )
    (defun UC_DecayMonthsRemaining:integer (remaining-seconds:decimal cap-months:integer)
        (let
            (
                (m:integer (round (/ remaining-seconds CT_SLEEP_MONTH_SECONDS)))
            )
            (if (< m 0) 0 (if (> m cap-months) cap-months m))
        )
    )
    (defun UC_MxAtMonths:decimal (mx-ceiling:decimal months:integer cap-months:integer)
        (+ 1.0 (/ (* months (- mx-ceiling 1.0)) (dec cap-months)))
    )
    (defun UC_SleepMonthsRemaining:integer (remaining-seconds:decimal)
        (let
            (
                (m:integer (round (/ remaining-seconds CT_SLEEP_MONTH_SECONDS)))
            )
            (if (< m 0) 0 (if (> m CT_SLEEP_MONTHS) CT_SLEEP_MONTHS m))
        )
    )
    (defun UC_SleepMxAtMonths:decimal (mx-ceiling:decimal months:integer)
        (+ 1.0 (/ (* months (- mx-ceiling 1.0)) (dec CT_SLEEP_MONTHS)))
    )
    (defun UC_ComputeTripletId:string (bronze-score-id:string silver-score-id:string golden-score-id:string)
        (concat ["T" BAR bronze-score-id BAR silver-score-id BAR golden-score-id])
    )
    (defun UCx_StakeEqualNativeUnitRawWeight:decimal (nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (l1:integer (length nonces))
            )
            (fold
                (lambda (acc:decimal idx:integer)
                    (+ acc
                        (*
                            (dec (at idx nonce-amounts))
                            (if (< (at idx nonces) 0)
                                0.001
                                1.0
                            )
                        )
                    )
                )
                0.0
                (enumerate 0 (- l1 1))
            )
        )
    )
    (defun URC_NFTraitKeysList:[string] (score-id:string dpnf-id:string)
        (with-default-read SCR|T|NF|TraitKeys (UCk_NFTraitKeys score-id dpnf-id)
            {"trait-keys" : []}
            {"trait-keys" := tk}
            tk)
    )
    (defun UR_SCR|Score:object{AcquisitionSchemasV10.SCR|Schema} (score-id:string)
        (read SCR|T|Score score-id)
    )
    (defun UR_SCR|ScoreOwnerKonto:string (score-id:string)
        (at "owner-konto" (read SCR|T|Score score-id ["owner-konto"]))
    )
    (defun UR_SCR|ScoreCanUpgrade:bool (score-id:string)
        (at "can-upgrade" (read SCR|T|Score score-id ["can-upgrade"]))
    )
    (defun UR_SCR|ScoreCanChangeOwner:bool (score-id:string)
        (at "can-change-owner" (read SCR|T|Score score-id ["can-change-owner"]))
    )
    (defun UR_SCR|ScoreBoostClassLink:string (score-id:string)
        (at "boost-class-link" (read SCR|T|Score score-id ["boost-class-link"]))
    )
    (defun UR_SCR|ScoreBoostLink:string (score-id:string)
        (at "boost-link" (read SCR|T|Score score-id ["boost-link"]))
    )
    (defun UR_SCR|ScoreAqpoolLink:string (score-id:string)
        (at "aqpool-link" (read SCR|T|Score score-id ["aqpool-link"]))
    )
    (defun UR_SCR|ScoreFvtLink:string (score-id:string)
        (at "fvt-link" (read SCR|T|Score score-id ["fvt-link"]))
    )
    (defun UR_SCR|ScoreTriplet:bool (score-id:string)
        (at "triplet" (read SCR|T|Score score-id ["triplet"]))
    )
    (defun UR_SCR|ScoreTripletId:string (score-id:string)
        (at "triplet-id" (read SCR|T|Score score-id ["triplet-id"]))
    )
    (defun UR_SCR|ScoreDebBoost:bool (score-id:string)
        (at "deb-boost" (read SCR|T|Score score-id ["deb-boost"]))
    )
    (defun UR_SCR|ScoreDriftLocked:bool (score-id:string)
        (at "drift-locked" (read SCR|T|Score score-id ["drift-locked"]))
    )
    (defun UR_SCR|ScorePrecision:integer (score-id:string)
        (at "precision" (read SCR|T|Score score-id ["precision"]))
    )
    (defun UR_SCR|ScoreTotalBaseScore:decimal (score-id:string)
        (at "total-base-score" (read SCR|T|Score score-id ["total-base-score"]))
    )
    (defun UR_SCR|ScoreTotalBoostedScore:decimal (score-id:string)
        (at "total-boosted-score" (read SCR|T|Score score-id ["total-boosted-score"]))
    )
    (defun UR_SCR|ScoreTotalDebScore:decimal (score-id:string)
        (at "total-deb-score" (read SCR|T|Score score-id ["total-deb-score"]))
    )
    (defun UR_SCR|ScoreTotalBaseDebScore:decimal (score-id:string)
        (at "total-base-deb-score" (read SCR|T|Score score-id ["total-base-deb-score"]))
    )
    (defun UR_SCR|ScoreTotalBoostedDebScore:decimal (score-id:string)
        (at "total-boosted-deb-score" (read SCR|T|Score score-id ["total-boosted-deb-score"]))
    )
    (defun UR_SCR|ScoreNzsCount:integer (score-id:string)
        (at "nzs-count" (read SCR|T|Score score-id ["nzs-count"]))
    )
    (defun UR_SCR|ScoreVacateGeneration:integer (score-id:string)
        (at "vacate-generation" (read SCR|T|Score score-id ["vacate-generation"]))
    )
    (defun UR_SCR|ScoreClass:integer (score-id:string)
        (at "score-class" (read SCR|T|Score score-id ["score-class"]))
    )
    (defun UR_SCR|ScoreLpDenominator:string (score-id:string)
        (at "lp-denominator" (read SCR|T|Score score-id ["lp-denominator"]))
    )
    (defun UR_SCR|ScoreMxFrozen:decimal (score-id:string)
        (at "mx-frozen" (read SCR|T|Score score-id ["mx-frozen"]))
    )
    (defun UR_SCR|ScoreMxSleeping:decimal (score-id:string)
        (at "mx-sleeping" (read SCR|T|Score score-id ["mx-sleeping"]))
    )
    (defun UR_SCR|ScoreMxHibernated:decimal (score-id:string)
        (at "mx-hibernated" (read SCR|T|Score score-id ["mx-hibernated"]))
    )
    (defun UR_SCR|ScoreSftEquality:bool (score-id:string)
        (at "sft-equality" (read SCR|T|Score score-id ["sft-equality"]))
    )
    (defun UR_SCR|SingleShareWeight:bool (score-id:string)
        (let
            (
                (row:object (read SCR|T|Score score-id))
            )
            (if (contains "single-share-weight" row)
                (at "single-share-weight" row)
                true)
        )
    )
    (defun UR_SCR|ScoreNftScoreModel:integer (score-id:string)
        (at "nft-score-model" (read SCR|T|Score score-id ["nft-score-model"]))
    )
    (defun UR_SCR|ScoreScoreId:string (score-id:string)
        (at "score-id" (read SCR|T|Score score-id ["score-id"]))
    )
    (defun UCk_SleepStake:string (dpof-id:string nonce:integer)
        (concat [dpof-id BAR (int-to-str 10 nonce)])
    )
    (defun UR_SCR|SleepRemainingAtStake:decimal (dpof-id:string nonce:integer)
        (with-default-read SCR|T|SleepStake (UCk_SleepStake dpof-id nonce)
            {"remaining-at-stake" : 0.0} {"remaining-at-stake" := r} r)
    )
    (defun URC_SCR|SleepingLegWeight:decimal
        (score-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal]
         cap-months:integer from-ledger:bool)
        (let
            (
                (p:integer (UR_SCR|ScorePrecision score-id))
                (mx-ceiling:decimal
                    (if (= cap-months CT_HIBERNATE_MONTHS)
                        (UR_SCR|ScoreMxHibernated score-id)
                        (UR_SCR|ScoreMxSleeping score-id)))
            )
            (fold (+) 0.0
                (zip
                    (lambda (n:integer q:decimal)
                        (floor
                            (* q (UC_MxForRemaining
                                     mx-ceiling
                                     (if from-ledger
                                         (UR_SCR|SleepRemainingAtStake dpof-id n)
                                         (URC_SCR|LiveRemainingTerm dpof-id n))
                                     cap-months))
                            p))
                    nonces
                    nonce-amounts))
        )
    )
    (defun URC_SCR|LiveRemainingTerm:decimal (dpof-id:string nonce:integer)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (meta:[object] (ref-DPOF::UR_NonceMetaData dpof-id nonce))
            )
            (if (= (length meta) 0)
                0.0
                (diff-time (at "release-date" (at 0 meta)) (at "block-time" (chain-data)))
            )
        )
    )
    (defun URC_SCR|SleepingLegHeldWeight:decimal
        (score-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] cap-months:integer)
        (URC_SCR|SleepingLegWeight score-id dpof-id nonces nonce-amounts cap-months true)
    )
    (defun URC_SCR|SleepingLegHeldMultiplier:decimal
        (score-id:string dpof-id:string nonce:integer cap-months:integer)
        (UC_MxForRemaining
            (if (= cap-months CT_HIBERNATE_MONTHS)
                (UR_SCR|ScoreMxHibernated score-id)
                (UR_SCR|ScoreMxSleeping score-id))
            (UR_SCR|SleepRemainingAtStake dpof-id nonce)
            cap-months)
    )
    (defun UR_U-SCR|UserScore:object{AcquisitionSchemasV10.SCR|UserSchema} (ouronet-account:string pool-id:string score-id:string)
        (let
            ((score-gen:integer
                (with-default-read SCR|T|Score score-id
                    {"vacate-generation" : 0} {"vacate-generation" := vg} vg)))
            (with-default-read SCR|T|UserScore (UCk_UserScore ouronet-account pool-id score-id)
                (UDC_SCR|UserSchema 0.0 0.0 0.0 0.0 0.0 score-gen ouronet-account pool-id score-id)
                {"base-score"        := b
                ,"boosted-score"    := bb
                ,"deb-score"        := d
                ,"base-deb-score"   := bd
                ,"boosted-deb-score" := bbd
                ,"stamped-generation" := g
                ,"ouronet-account"  := oa
                ,"pool-id"          := pid
                ,"score-id"         := sid}
                (if (< g score-gen)
                    (UDC_SCR|UserSchema 0.0 0.0 0.0 0.0 0.0 score-gen oa pid sid)
                    (UDC_SCR|UserSchema b bb d bd bbd g oa pid sid)))
        )
    )
    (defun UR_U-SCR|UserScoreBaseScore:decimal (ouronet-account:string pool-id:string score-id:string)
        (at "base-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreBoostedScore:decimal (ouronet-account:string pool-id:string score-id:string)
        (at "boosted-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreDebScore:decimal (ouronet-account:string pool-id:string score-id:string)
        (at "deb-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreBaseDebScore:decimal (ouronet-account:string pool-id:string score-id:string)
        (at "base-deb-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreBoostedDebScore:decimal (ouronet-account:string pool-id:string score-id:string)
        (at "boosted-deb-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreOuronetAccount:string (ouronet-account:string pool-id:string score-id:string)
        (at "ouronet-account" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScorePoolId:string (ouronet-account:string pool-id:string score-id:string)
        (at "pool-id" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreScoreId:string (ouronet-account:string pool-id:string score-id:string)
        (at "score-id" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun URH_SCR|PoolScoreIdsWithHolders:[string] (pool-id:string)
        (fold
            (lambda (acc:[string] row:object)
                (let
                    (
                        (sid:string (at "score-id" row))
                    )
                    (if (or (contains sid acc)
                            (= (UR_U-SCR|UserScoreBaseScore (at "ouronet-account" row) pool-id sid) 0.0))
                        acc
                        (+ acc [sid])
                    )
                )
            )
            []
            (select SCR|T|UserScore ["ouronet-account" "score-id"] (where "pool-id" (= pool-id)))
        )
    )
    (defun URH_SCR|ScoreHolderAccounts:[string] (pool-id:string score-id:string)
        (filter
            (lambda (account:string)
                (!= (UR_U-SCR|UserScoreBaseScore account pool-id score-id) 0.0)
            )
            (fold
                (lambda (acc:[string] row:object)
                    (let
                        (
                            (a:string (at "ouronet-account" row))
                        )
                        (if (contains a acc) acc (+ acc [a]))
                    )
                )
                []
                (select SCR|T|UserScore ["ouronet-account"]
                    (and?
                        (where "pool-id" (= pool-id))
                        (where "score-id" (= score-id))
                    )
                )
            )
        )
    )
    (defun UR_S-DEF|SFScore:object{AcquisitionSchemasV10.SCR|SF|Schema} (score-id:string dpsf-id:string nonce:integer)
        (read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce))
    )
    (defun UR_S-DEF|SFScoreNonceScoreValue:decimal (score-id:string dpsf-id:string nonce:integer)
        (with-default-read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce)
            (UDC_SCR|SF|Schema 0.0 score-id dpsf-id nonce)
            {"nonce-score-value" := nonce-score-value}
            nonce-score-value
        )
    )
    (defun UR_S-DEF|SFScoreScoreId:string (score-id:string dpsf-id:string nonce:integer)
        (at "score-id" (read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce) ["score-id"]))
    )
    (defun UR_S-DEF|SFScoreDpsfId:string (score-id:string dpsf-id:string nonce:integer)
        (at "dpsf-id" (read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce) ["dpsf-id"]))
    )
    (defun UR_S-DEF|SFScoreNonce:integer (score-id:string dpsf-id:string nonce:integer)
        (at "nonce" (read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce) ["nonce"]))
    )
    (defun UR_N-DEF|NFTraitScore:object{AcquisitionSchemasV10.SCR|NF|TraitSchema} (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (read SCR|T|NF|TraitScore (UCk_NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreTraitScoreValue:decimal (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (at "trait-score-value" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreScoreId:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (at "score-id" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreDpnfId:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (at "dpnf-id" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreTraitKey:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (at "trait-key" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreTraitValue:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (at "trait-value" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFClassScore:object{AcquisitionSchemasV10.SCR|NF|ClassSchema} (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        (read SCR|T|NF|ClassScore (UCk_NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_N-DEF|NFClassScoreTraitScoreValue:decimal (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        (at "trait-score-value" (UR_N-DEF|NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_N-DEF|NFClassScoreScoreId:string (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        (at "score-id" (UR_N-DEF|NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_N-DEF|NFClassScoreDpnfId:string (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        (at "dpnf-id" (UR_N-DEF|NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_N-DEF|NFClassScoreNonceClass:integer (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        (at "dpnf-nonce-class" (UR_N-DEF|NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_S-DEF-REV|SFDefRevision:object{AcquisitionSchemasV10.SCR|SF|DefRevision} (score-id:string dpsf-id:string)
        (read SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id))
    )
    (defun UR_S-DEF-REV|SFDefRevisionRevisionNonce:integer (score-id:string dpsf-id:string)
        (with-default-read SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id)
            (UDC_SCR|SF|DefRevision 0 score-id dpsf-id)
            {"revision-nonce" := revision-nonce}
            revision-nonce
        )
    )
    (defun UR_S-DEF-REV|SFDefRevisionScoreId:string (score-id:string dpsf-id:string)
        (at "score-id" (read SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id) ["score-id"]))
    )
    (defun UR_S-DEF-REV|SFDefRevisionDpsfId:string (score-id:string dpsf-id:string)
        (at "dpsf-id" (read SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id) ["dpsf-id"]))
    )
    (defun UR_N-DEF-REV|NFDefRevision:object{AcquisitionSchemasV10.SCR|NF|DefRevision} (score-id:string dpnf-id:string)
        (read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id))
    )
    (defun UR_N-DEF-REV|NFDefRevisionGlobalRevisionNonce:integer (score-id:string dpnf-id:string)
        (with-default-read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id)
            (UDC_SCR|NF|DefRevision 0 0 0 score-id dpnf-id)
            {"global-revision-nonce" := global-revision-nonce}
            global-revision-nonce
        )
    )
    (defun UR_N-DEF-REV|NFDefRevisionTraitRevisionNonce:integer (score-id:string dpnf-id:string)
        (with-default-read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id)
            (UDC_SCR|NF|DefRevision 0 0 0 score-id dpnf-id)
            {"trait-revision-nonce" := trait-revision-nonce}
            trait-revision-nonce
        )
    )
    (defun UR_N-DEF-REV|NFDefRevisionClassRevisionNonce:integer (score-id:string dpnf-id:string)
        (with-default-read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id)
            (UDC_SCR|NF|DefRevision 0 0 0 score-id dpnf-id)
            {"class-revision-nonce" := class-revision-nonce}
            class-revision-nonce
        )
    )
    (defun UR_N-DEF-REV|NFDefRevisionScoreId:string (score-id:string dpnf-id:string)
        (at "score-id" (read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id) ["score-id"]))
    )
    (defun UR_N-DEF-REV|NFDefRevisionDpnfId:string (score-id:string dpnf-id:string)
        (at "dpnf-id" (read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id) ["dpnf-id"]))
    )
    (defun UR_SCR|Triplet:object{AcquisitionSchemasV10.SCR|Triplet} (triplet-id:string)
        (read SCR|T|Triplet triplet-id)
    )
    (defun UR_SCR|TripletBronzeScoreId:string (triplet-id:string)
        (at "bronze-score-id" (read SCR|T|Triplet triplet-id ["bronze-score-id"]))
    )
    (defun UR_SCR|TripletSilverScoreId:string (triplet-id:string)
        (at "silver-score-id" (read SCR|T|Triplet triplet-id ["silver-score-id"]))
    )
    (defun UR_SCR|TripletGoldenScoreId:string (triplet-id:string)
        (at "golden-score-id" (read SCR|T|Triplet triplet-id ["golden-score-id"]))
    )
    (defun UR_SCR|TripletCategory:string (triplet-id:string)
        (at "triplet-category" (read SCR|T|Triplet triplet-id ["triplet-category"]))
    )
    (defun UR_SCR|TripletId:string (triplet-id:string)
        (at "triplet-id" (read SCR|T|Triplet triplet-id ["triplet-id"]))
    )
    (defun UR_SCR|TripletTrueTriplet:bool (triplet-id:string)
        (at "true-triplet" (read SCR|T|Triplet triplet-id ["true-triplet"]))
    )
    (defun URC_TripletExists:bool (triplet-id:string)
        (with-default-read SCR|T|Triplet triplet-id
            (UDC_SCR|Triplet BAR BAR BAR BAR BAR false)
            { "bronze-score-id" := bronze-score-id }
            (!= bronze-score-id BAR)
        )
    )
    (defun URC_ScoreExists:bool (score-id:string)
        (let
            (
                (trial (try false (read SCR|T|Score score-id)))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun URC_ScoreEntityExists:bool (score-entity-id:string)
        (or (URC_TripletExists score-entity-id) (URC_ScoreExists score-entity-id))
    )
    (defun URC_ScoreEntityType:integer (score-entity-id:string)
        (if (URC_TripletExists score-entity-id)
            CT_SCORE_MODEL_TRIPLET
            CT_SCORE_MODEL_SINGLE
        )
    )
    (defun URC_ScoreEntityAnchorId:string (score-entity-id:string)
        (if (URC_TripletExists score-entity-id)
            (UR_SCR|TripletSilverScoreId score-entity-id)
            score-entity-id
        )
    )
    (defun URC_ScoreEntityMemberIds:[string] (score-entity-id:string)
        (if (URC_TripletExists score-entity-id)
            [ (UR_SCR|TripletBronzeScoreId score-entity-id)
              (UR_SCR|TripletSilverScoreId score-entity-id)
              (UR_SCR|TripletGoldenScoreId score-entity-id) ]
            [score-entity-id]
        )
    )
    (defun URC_ScoreEntityFvtLinksAllBar:bool (score-entity-id:string)
        (fold (and) true
            (map (lambda (sid:string) (= (UR_SCR|ScoreFvtLink sid) BAR))
                 (URC_ScoreEntityMemberIds score-entity-id)))
    )
    (defun URC_ModelCollectableId:string (model-id:string)
        (if (= (UR_SCR|ModelEntityType model-id) CT_SCORE_MODEL_SINGLE)
            (at "collectable-id" (UR_SCR|ScoreEntityModel model-id))
            (at "collectable-id" (UR_SCR|ScoreEntityModel
                (at "bronze-model-id" (UR_SCR|ScoreEntityModel model-id))))
        )
    )
    (defun URC_ModelScoreClass:integer (model-id:string)
        (if (= (UR_SCR|ModelEntityType model-id) CT_SCORE_MODEL_SINGLE)
            (at "score-class" (UR_SCR|ScoreEntityModel model-id))
            (at "score-class" (UR_SCR|ScoreEntityModel
                (at "bronze-model-id" (UR_SCR|ScoreEntityModel model-id))))
        )
    )
    (defun URC_ModelMemberScoreIds:[string] (model-id:string agency-name:string)
        (let ((ref-U|DALOS:module{UtilityDalosV2} U|DALOS))
            (if (= (UR_SCR|ModelEntityType model-id) CT_SCORE_MODEL_SINGLE)
                [ (ref-U|DALOS::UDC_Makeid agency-name) ]
                [ (ref-U|DALOS::UDC_Makeid (concat [agency-name "Bronze"]))
                  (ref-U|DALOS::UDC_Makeid (concat [agency-name "Silver"]))
                  (ref-U|DALOS::UDC_Makeid (concat [agency-name "Golden"])) ]
            )
        )
    )
    (defun URC_ModelEntityId:string (model-id:string agency-name:string)
        (let ((ids:[string] (URC_ModelMemberScoreIds model-id agency-name)))
            (if (= (length ids) 1)
                (at 0 ids)
                (UC_ComputeTripletId (at 0 ids) (at 1 ids) (at 2 ids))
            )
        )
    )
    (defun URC_TripletCategoryForClass:string (score-class:integer)
        (cond
            ((= score-class 0) "LP")
            ((or (= score-class 1) (= score-class 2)) "VAULT_TF")
            ((or (= score-class 3) (= score-class 4)) "TREASURY_SF_NF")
            "INVALID"
        )
    )
    (defun URC_TripletCategoryMatchesFvtClass:bool (triplet-category:string fvt-class:integer)
        (or
            (and (= triplet-category "LP") (= fvt-class 0))
            (or
                (and (= triplet-category "VAULT_TF") (= fvt-class 1))
                (and (= triplet-category "TREASURY_SF_NF") (= fvt-class 2))
            )
        )
    )
    (defun URC_IsTrueTriplet:bool (id0:string id1:string id2:string)
        (let
            (
                (boost0:string (UR_SCR|ScoreBoostLink id0))
                (boost1:string (UR_SCR|ScoreBoostLink id1))
                (boost2:string (UR_SCR|ScoreBoostLink id2))
            )
            (or
                (and (= boost0 BAR) (and (= boost1 id0) (= boost2 id0)))
                (or
                    (and (= boost1 BAR) (and (= boost0 id1) (= boost2 id1)))
                    (and (= boost2 BAR) (and (= boost0 id2) (= boost1 id2)))
                )
            )
        )
    )
    (defun URCx_SfStakeDefinitionWeightedRawWeight:decimal
        (score-id:string dpsf-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (rev:integer (UR_S-DEF-REV|SFDefRevisionRevisionNonce score-id dpsf-id))
            )
            (if (= rev 0)
                0.0
                (fold
                    (lambda (acc:decimal idx:integer)
                        (let
                            (
                                (nonce:integer (at idx nonces))
                                (nonce-amount:integer (at idx nonce-amounts))
                            )
                            (+ acc
                                (*
                                    (dec nonce-amount)
                                    (*
                                        (UR_S-DEF|SFScoreNonceScoreValue score-id dpsf-id nonce)
                                        (if (< nonce 0) 0.001 1.0)
                                    )
                                )
                            )
                        )
                    )
                    0.0
                    (enumerate 0 (- (length nonces) 1))
                )
            )
        )
    )
    (defun URCx_DpnfModelZeroDpdcNativeRawWeight:decimal
        (dpnf-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (ref-DPDC-S:module{DpdcSetsV3} DPDC-S)
                (l1:integer (length nonces))
            )
            (fold
                (lambda (acc:decimal idx:integer)
                    (let
                        (
                            (n:integer (at idx nonces))
                            (q:integer (at idx nonce-amounts))
                            (full-unit-score:decimal (ref-DPDC-S::URC_N|Score dpnf-id false n))
                            (unit-score:decimal (if (< full-unit-score 0.0) 0.0 full-unit-score))
                        )
                        (+ acc (* (dec q) unit-score))
                    )
                )
                0.0
                (enumerate 0 (- l1 1))
            )
        )
    )
    (defun URCx_DpnfModelOneScrDefinitionRawWeight:decimal
        (score-id:string dpnf-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (g:integer (UR_N-DEF-REV|NFDefRevisionGlobalRevisionNonce score-id dpnf-id))
            )
            (if (= g 0)
                0.0
                (let
                    (
                        (ref-DPDC:module{DpdcV4} DPDC)
                        (class-rev:integer (UR_N-DEF-REV|NFDefRevisionClassRevisionNonce score-id dpnf-id))
                        (trait-rev:integer (UR_N-DEF-REV|NFDefRevisionTraitRevisionNonce score-id dpnf-id))
                        (trait-keys:[string]
                            (if (= trait-rev 0) [] (URC_NFTraitKeysList score-id dpnf-id))
                        )
                    )
                    (fold
                        (lambda (acc:decimal idx:integer)
                            (let
                                (
                                    (n:integer (at idx nonces))
                                    (q:integer (at idx nonce-amounts))
                                    (class-nonce:integer (if (< n 0) (abs n) n))
                                    (class-part:decimal
                                        (if (= class-rev 0)
                                            0.0
                                            (with-default-read SCR|T|NF|ClassScore
                                                (UCk_NFClassScore score-id dpnf-id
                                                    (ref-DPDC::UR_NonceClass dpnf-id false class-nonce))
                                                {"trait-score-value" : 0.0}
                                                {"trait-score-value" := csv}
                                                csv)
                                        )
                                    )
                                    (nonce-meta:object
                                        (ref-DPDC::UR_N|RawMetaData (ref-DPDC::UR_NonceData dpnf-id false n)))
                                    (trait-part:decimal
                                        (fold
                                            (lambda (tacc:decimal k:string)
                                                (if (contains k nonce-meta)
                                                    (+ tacc
                                                        (with-default-read SCR|T|NF|TraitScore
                                                            (UCk_NFTraitScore score-id dpnf-id k (at k nonce-meta))
                                                            {"trait-score-value" : 0.0}
                                                            {"trait-score-value" := tsv}
                                                            tsv))
                                                    tacc))
                                            0.0
                                            trait-keys)
                                    )
                                    (base-score:decimal (+ class-part trait-part))
                                    (unit-score:decimal
                                        (if (< n 0) (/ base-score 1000.0) base-score))
                                )
                                (+ acc (* (dec q) unit-score))
                            )
                        )
                        0.0
                        (enumerate 0 (- (length nonces) 1))
                    )
                )
            )
        )
    )
    (defun URC_LpAmountToLpDenominatorEquivalent:decimal
        (lp-id:string lp-amount:decimal lp-denominator:string)
        (if (= lp-amount 0.0)
            0.0
            (let
                (
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                    (native-lp:string (URC_StakeLpTokenToNativeLpDptf lp-id))
                    (swpair:string (ref-SWP::UR_GetLpSwpair native-lp))
                    (denom-pos:integer (ref-SWP::URv_PoolTokenPosition swpair lp-denominator))
                    (break-amounts:[decimal] (ref-SWPL::URC_LpBreakAmounts swpair lp-amount))
                )
                (at denom-pos break-amounts)
            )
        )
    )
    (defun URC_StakeLpTokenToNativeLpDptf:string (lp-id:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (p2:string (take 2 lp-id))
            )
            (if (= p2 "F|")
                (ref-DPTF::UR_Frozen lp-id)
                (if (= p2 "Z|")
                    (ref-DPOF::UR_Sleeping lp-id)
                    lp-id
                )
            )
        )
    )
    (defun URC_SignedBaseDeltaForDptfLpStake:decimal
        (score-id:string lp-id:string lp-amount:decimal native-or-frozen:bool direction:bool)
        (let
            (
                (mxlp:decimal (if native-or-frozen 1.0 (UR_SCR|ScoreMxFrozen score-id)))
                (raw-weight:decimal (* lp-amount mxlp))
                (p:integer (UR_SCR|ScorePrecision score-id))
            )
            (* (floor raw-weight p) (if direction 1.0 -1.0))
        )
    )
    (defun URC_SignedBaseDeltaForOrtoLpStake:decimal
        (score-id:string lp-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool)
        (* (URC_SCR|SleepingLegWeight
               score-id lp-id nonces nonce-amounts CT_SLEEP_MONTHS (not direction))
           (if direction 1.0 -1.0))
    )
    (defun URC_SignedBaseDeltaForDptfStake:decimal
        (score-id:string dptf-id:string dptf-amount:decimal native-or-frozen:bool direction:bool)
        (let
            (
                (mx:decimal (if native-or-frozen 1.0 (UR_SCR|ScoreMxFrozen score-id)))
                (raw-weight:decimal (* dptf-amount mx))
                (p:integer (UR_SCR|ScorePrecision score-id))
            )
            (* (floor raw-weight p) (if direction 1.0 -1.0))
        )
    )
    (defun URC_SignedBaseDeltaForDpofStake:decimal
        (score-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool)
        (let
            (
                (sum-amounts:decimal
                    (fold
                        (lambda (acc:decimal q:decimal) (+ acc q))
                        0.0
                        nonce-amounts
                    )
                )
                (p:integer (UR_SCR|ScorePrecision score-id))
            )
            (* (floor sum-amounts p) (if direction 1.0 -1.0))
        )
    )
    (defun URC_SignedBaseDeltaForSpecialDpofStake:decimal
        (
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            sleeping-or-hibernating:bool
            direction:bool
        )
        (let
            (
                (cap-months:integer
                    (if sleeping-or-hibernating CT_SLEEP_MONTHS CT_HIBERNATE_MONTHS)
                )
            )
            (*
                (URC_SCR|SleepingLegWeight
                    score-id dpof-id nonces nonce-amounts cap-months (not direction))
                (if direction 1.0 -1.0))
        )
    )
    (defun URCx_EquityShareRawWeight:decimal
        (single-share-unit:decimal dpsf-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (ref-EQUITY:module{EquityV7} EQUITY)
                (l:integer (length nonces))
            )
            (fold
                (lambda (acc:decimal idx:integer)
                    (let
                        (
                            (n:integer (at idx nonces))
                            (q:integer (at idx nonce-amounts))
                            (unit:decimal
                                (if (= n 1)
                                    single-share-unit
                                    (if (and (>= n 2) (<= n 8))
                                        (dec (ref-EQUITY::URC_SingleSharePerMillions dpsf-id (- n 1)))
                                        0.0
                                    )
                                )
                            )
                        )
                        (+ acc (* (dec q) unit))
                    )
                )
                0.0
                (enumerate 0 (- l 1))
            )
        )
    )
    (defun URC_SignedBaseDeltaForDpsfStake:decimal
        (score-id:string dpsf-id:string nonces:[integer] nonce-amounts:[integer] direction:bool)
        (let
            (
                (ref-EQUITY:module{EquityV7} EQUITY)
                (sft-equality:bool (UR_SCR|ScoreSftEquality score-id))
                (raw-weight:decimal
                    (if (ref-EQUITY::URC_IzEquitySemiFungible dpsf-id)
                        (URCx_EquityShareRawWeight
                            (if (UR_SCR|SingleShareWeight score-id) 1.0 0.0)
                            dpsf-id nonces nonce-amounts)
                        (if sft-equality
                            (UCx_StakeEqualNativeUnitRawWeight nonces nonce-amounts)
                            (URCx_SfStakeDefinitionWeightedRawWeight score-id dpsf-id nonces nonce-amounts)
                        )
                    )
                )
                (p:integer (UR_SCR|ScorePrecision score-id))
            )
            (* (floor raw-weight p) (if direction 1.0 -1.0))
        )
    )
    (defun URC_SignedBaseDeltaForDpnfStake:decimal
        (score-id:string dpnf-id:string nonces:[integer] nonce-amounts:[integer] direction:bool)
        (let
            (
                (model:integer (UR_SCR|ScoreNftScoreModel score-id))
                (raw-weight:decimal
                    (if (= model -1)
                        (UCx_StakeEqualNativeUnitRawWeight nonces nonce-amounts)
                        (if (= model 0)
                            (URCx_DpnfModelZeroDpdcNativeRawWeight dpnf-id nonces nonce-amounts)
                            (URCx_DpnfModelOneScrDefinitionRawWeight score-id dpnf-id nonces nonce-amounts)
                        )
                    )
                )
                (p:integer (UR_SCR|ScorePrecision score-id))
            )
            (* (floor raw-weight p) (if direction 1.0 -1.0))
        )
    )
    (defun URC_HubsFirstScoreIds:[string] (score-ids:[string])
        (+ (filter (lambda (sid:string) (=  (UR_SCR|ScoreBoostLink sid) BAR)) score-ids)
           (filter (lambda (sid:string) (!= (UR_SCR|ScoreBoostLink sid) BAR)) score-ids))
    )
    (defun URC_SingularUserScoreDeltaFromSignedUserBase:object{AcquisitionSchemasV10.SCR|SingularUserScoreDelta}
        (ouronet-account:string pool-id:string score-id:string signed-user-base-delta:decimal)
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (scr:object{AcquisitionSchemasV10.SCR|Schema} (UR_SCR|Score score-id))
                (p:integer (at "precision" scr))
                (bcl:string (at "boost-class-link" scr))
                (bl:string (at "boost-link" scr))
                (db-boost:bool (at "deb-boost" scr))
                (old-u:object{AcquisitionSchemasV10.SCR|UserSchema} (UR_U-SCR|UserScore ouronet-account pool-id score-id))
                (ob:decimal (at "base-score" old-u))
                (obb:decimal (at "boosted-score" old-u))
                (od:decimal (at "deb-score" old-u))
                (od-bd:decimal (at "base-deb-score" old-u))
                (od-bbd:decimal (at "boosted-deb-score" old-u))
                (local-base-raw:decimal (floor (+ ob signed-user-base-delta) p))
                (foreign-boost-base:bool 
                    (!= bl BAR)
                )
                (foreign-base-ref:decimal
                    (if foreign-boost-base
                        (UR_U-SCR|UserScoreBaseScore ouronet-account pool-id bl)
                        0.0
                    )
                )
                (additive-satellite-row:bool (and foreign-boost-base (!= bcl BAR)))
                (new-user-base-score:decimal
                    (if additive-satellite-row
                        0.0
                        local-base-raw
                    )
                )
                (prom:decimal
                    (if (= bcl BAR)
                        0.0
                        (ref-ANK::UR_UB|AggregatePromile ouronet-account bcl)
                    )
                )
                (base-for-boost:decimal
                    (if (= bl BAR)
                        local-base-raw
                        (if (= bcl BAR)
                            local-base-raw
                            foreign-base-ref
                        )
                    )
                )
                (boost-part:decimal
                    (if (= bcl BAR)
                        0.0
                        (floor (* base-for-boost (/ prom 1000.0)) p)
                    )
                )
                (normal-pre-deb:decimal (+ new-user-base-score boost-part))
                (normal-deb:decimal
                    (if db-boost
                        (floor (* normal-pre-deb (ref-DALOS::UR_Elite-DEB ouronet-account)) p)
                        normal-pre-deb
                    )
                )
                (new-user-boosted-score:decimal boost-part)
                (new-user-deb-score:decimal normal-deb)
                (was-nz:bool
                    (fold (or) false [(> ob 0.0) (> obb 0.0) (> od 0.0)])
                )
                (is-nz:bool
                    (fold (or) false
                        [
                            (> new-user-base-score 0.0)
                            (> new-user-boosted-score 0.0)
                            (> new-user-deb-score 0.0)
                        ]
                    )
                )
                (nz-delta:integer
                    (if (and was-nz (not is-nz))
                        -1
                        (if (and (not was-nz) is-nz)
                            1
                            0
                        )
                    )
                )
                (delta-global-base-score:decimal (- new-user-base-score ob))
                (delta-global-boosted-score:decimal (- new-user-boosted-score obb))
                (delta-global-deb-score:decimal (- new-user-deb-score od))
                (new-user-base-deb-score:decimal
                    (if db-boost
                        (floor (* new-user-base-score (ref-DALOS::UR_Elite-DEB ouronet-account)) p)
                        new-user-base-score))
                (new-user-boosted-deb-score:decimal (- new-user-deb-score new-user-base-deb-score))
                (delta-global-base-deb-score:decimal (- new-user-base-deb-score od-bd))
                (delta-global-boosted-deb-score:decimal (- new-user-boosted-deb-score od-bbd))
            )
            (UDC_SCR|SingularUserScoreDelta
                new-user-base-score
                new-user-boosted-score
                new-user-deb-score
                new-user-base-deb-score
                new-user-boosted-deb-score
                nz-delta
                delta-global-base-score
                delta-global-boosted-score
                delta-global-deb-score
                delta-global-base-deb-score
                delta-global-boosted-deb-score
            )
        )
    )
    (defun URC_U-SCR|UserScoreDebStale:bool (ouronet-account:string pool-id:string score-id:string)
        (if (and (not (UR_SCR|ScoreDebBoost score-id))
                 (= (UR_SCR|ScoreBoostClassLink score-id) BAR))
            false
            (!= (at "deb-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
                (at "new-user-deb-score"
                    (URC_SingularUserScoreDeltaFromSignedUserBase ouronet-account pool-id score-id 0.0)))
        )
    )
    (defun URC_StakeScoreDeltaIgnisUnit:decimal (score-id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (highest:decimal (ref-IGNIS::UC_IgnisLeg "tier-biggest"))
                (c:integer (UR_SCR|ScoreClass score-id))
                (bcc:string (UR_SCR|ScoreBoostClassLink score-id))
                (bl:string (UR_SCR|ScoreBoostLink score-id))
                (deb:bool (UR_SCR|ScoreDebBoost score-id))
            )
            (fold (+) 0.0
                [
                    highest
                    (if deb highest 0.0)
                    (if (!= bcc BAR) highest 0.0)
                    (if (!= bl BAR) highest 0.0)
                    (if (= c 0) (* 2.0 highest) 0.0)
                ]
            )
        )
    )
    (defun URC_StakeScoreDeltaIgnisCumulator:object{IgnisCollectorV4.OutputCumulator}
        (score-id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (URC_StakeScoreDeltaIgnisUnit score-id)
                AQP|SC_NAME
                trigger
                [score-id]
            )
        )
    )
    (defun URC_OrtoDpofIsSpecialLeg:bool (dpof-id:string)
        (contains (take 2 dpof-id) ["Z|" "H|"])
    )
    (defun URC_OrtoDpofUsesSleepingMultiplier:bool (dpof-id:string)
        (not (= (take 2 dpof-id) "H|"))
    )
    (defun URC_ScoreEntityModelExists:bool (model-id:string)
        (with-default-read SCR|T|ScoreEntityModel model-id {"model-id" : BAR} {"model-id" := m} (!= m BAR))
    )
    (defun UR_SCR|ScoreEntityModel:object{AcquisitionSchemasV10.SCR|ScoreEntityModel} (model-id:string)
        (read SCR|T|ScoreEntityModel model-id)
    )
    (defun UR_SCR|ModelEntityType:integer (model-id:string)
        (at "entity-type" (read SCR|T|ScoreEntityModel model-id ["entity-type"]))
    )
    (defun URH_SCR|AllScoreIds:[string] ()
        (keys SCR|T|Score)
    )
    (defun URH_SCR|SFScoreDefinition:[object{AcquisitionSchemasV10.SCR|SF|Schema}]
        (score-id:string dpsf-id:string)
        (sort ["nonce"]
            (select SCR|T|SF|Score
                (and?
                    (where "score-id" (= score-id))
                    (where "dpsf-id" (= dpsf-id))
                )
            )
        )
    )
    (defun URH_SCR|NFTraitScoreDefinition:[object{AcquisitionSchemasV10.SCR|NF|TraitSchema}]
        (score-id:string dpnf-id:string)
        (sort ["trait-key" "trait-value"]
            (select SCR|T|NF|TraitScore
                (and?
                    (where "score-id" (= score-id))
                    (where "dpnf-id" (= dpnf-id))
                )
            )
        )
    )
    (defun URH_SCR|NFClassScoreDefinition:[object{AcquisitionSchemasV10.SCR|NF|ClassSchema}]
        (score-id:string dpnf-id:string)
        (sort ["dpnf-nonce-class"]
            (select SCR|T|NF|ClassScore
                (and?
                    (where "score-id" (= score-id))
                    (where "dpnf-id" (= dpnf-id))
                )
            )
        )
    )
    (defun URH_SCR|ScoreDefinedSemiFungibles:[string] (score-id:string)
        (map (at "dpsf-id")
            (select SCR|T|SF|DefRevision ["dpsf-id"]
                (where "score-id" (= score-id))
            )
        )
    )
    (defun URH_SCR|ScoreDefinedNonFungibles:[string] (score-id:string)
        (map (at "dpnf-id")
            (select SCR|T|NF|DefRevision ["dpnf-id"]
                (where "score-id" (= score-id))
            )
        )
    )
    (defun URCi_IssueScore:object{IgnisCollectorV4.OutputCumulator} (owner-konto:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_IssueTrueFungibleScore" "issue-score")
                owner-konto (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueScoreStoa:decimal ()
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UC_StoaPrice "issue-score")
        ))
    (defun URCi_RotateOwnership:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_RotateScoreOwnership" "auth")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_Control:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_ControlScore" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_CreateScoreBoostClassLink" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_CreateScoreBoostLink" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_SetSingleShareWeight:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_SetSingleShareWeight" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_EnableDebBoost" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_LockScoreDrift:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_LockScoreDrift" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_IssueTriplet:object{IgnisCollectorV4.OutputCumulator} (silver-score-id:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_IssueTriplet" "issue-triplet")
                (UR_SCR|ScoreOwnerKonto silver-score-id) (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueSemiFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string nonces:[integer])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
                (d:module{OuronetDalosV4} DALOS)
            )
            (r::UDC_ConstructOutputCumulator (* (dec (length nonces)) (r::UC_IgnisLeg "tier-big")) (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_IssueNonFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string trait-keys:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
                (d:module{OuronetDalosV4} DALOS)
            )
            (r::UDC_ConstructOutputCumulator (* (dec (length trait-keys)) (r::UC_IgnisLeg "tier-biggest")) (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_IssueNonFungibleSetScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string dpnf-nonce-classes:[integer])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
                (d:module{OuronetDalosV4} DALOS)
            )
            (r::UDC_ConstructOutputCumulator (* (dec (length dpnf-nonce-classes)) (r::UC_IgnisLeg "tier-biggest")) (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_IssueScoreModel:object{IgnisCollectorV4.OutputCumulator}
        (op-key:string patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice op-key "issue-score-model")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_CombineTripletModel:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_CombineTripletScoreModel" "combine-triplet")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun UEV_LpStakeScoreContext
        (ouronet-account:string pool-id:string score-id:string lp-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-SWP:module{SwapperV5} SWP)
                (native-lp:string (URC_StakeLpTokenToNativeLpDptf lp-id))
                (lp-denom:string (UR_SCR|ScoreLpDenominator score-id))
                (swpair:string (ref-SWP::UR_GetLpSwpair native-lp))
                (pool-tokens:[string] (ref-SWP::UR_PoolTokens swpair))
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (= (UR_SCR|ScoreClass score-id) 0)
                        (contains lp-denom pool-tokens)
                    ]
                )
                "LP stake score context: pool-id, score-class, or LP pair vs lp-denominator mismatch"
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
            (ref-DALOS::UEV_EnforceAccountType ouronet-account false)
        )
    )
    (defun UEV_DptfStakeScoreContext
        (ouronet-account:string pool-id:string score-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (= (UR_SCR|ScoreClass score-id) 1)
                    ]
                )
                "DPTF stake score context: pool-id must match aqpool-link and score-class must be 1 (true fungible score)"
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
            (ref-DALOS::UEV_EnforceAccountType ouronet-account false)
        )
    )
    (defun UEV_DpofStakeScoreContext
        (ouronet-account:string pool-id:string score-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (= (UR_SCR|ScoreClass score-id) 2)
                    ]
                )
                "DPOF stake score context: pool-id must match aqpool-link and score-class must be 2 (orto fungible score)"
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
            (ref-DALOS::UEV_EnforceAccountType ouronet-account false)
        )
    )
    (defun UEV_DpofSpecialStakeScoreContext
        (ouronet-account:string pool-id:string score-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (sc:integer (UR_SCR|ScoreClass score-id))
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (or (= sc 1) (= sc 2))
                    ]
                )
                "special DPOF stake score context: pool-id must match aqpool-link and score-class must be 1 or 2"
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
            (ref-DALOS::UEV_EnforceAccountType ouronet-account false)
        )
    )
    (defun UEV_DpsfStakeScoreContext
        (ouronet-account:string pool-id:string score-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (= (UR_SCR|ScoreClass score-id) 3)
                    ]
                )
                "DPSF stake score context: pool-id must match aqpool-link and score-class must be 3 (semi-fungible score)"
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
            (ref-DALOS::UEV_EnforceAccountType ouronet-account false)
        )
    )
    (defun UEV_DpnfStakeScoreContext
        (ouronet-account:string pool-id:string score-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (= (UR_SCR|ScoreClass score-id) 4)
                    ]
                )
                "DPNF stake score context: pool-id must match aqpool-link and score-class must be 4 (non-fungible score)"
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
            (ref-DALOS::UEV_EnforceAccountType ouronet-account false)
        )
    )
    (defun UEV_NonFungibleScoreDefinition
        (
            score-id:string
            dpnf-id:string
            trait-score-values:[decimal]
            trait-keys:[string]
            trait-values:[string]
            dpnf-nonce-classes:[integer]
        )
        (let
            (
                (precision:integer (UR_SCR|ScorePrecision score-id))
                (trait-mode:bool (UEV_IzNonFungibleScoreDefinitionTraitBranch trait-keys dpnf-nonce-classes))
            )
            (if trait-mode
                (UEV_NonFungibleScoreDefinitionTrait dpnf-id precision trait-keys trait-values trait-score-values)
                (UEV_NonFungibleScoreDefinitionSet dpnf-id precision dpnf-nonce-classes trait-score-values)
            )
        )
    )
    (defun UEV_IzNonFungibleScoreDefinitionTraitBranch:bool
        (trait-keys:[string] dpnf-nonce-classes:[integer])
        (let
            (
                (l1:integer (length trait-keys))
                (l2:integer (length dpnf-nonce-classes))
            )
            (enforce
                (fold (or) false
                    [
                        (and (> l1 0) (= l2 0))
                        (and (= l1 0) (> l2 0))
                    ]
                )
                "NF score definition requires exactly one branch: non-empty trait-keys (trait) or non-empty dpnf-nonce-classes (set)"
            )
            (> l1 0)
        )
    )
    (defun UEV_NonFungibleScoreDefinitionTrait
        (dpnf-id:string precision:integer trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (l1:integer (length trait-keys))
                (l2:integer (length trait-values))
                (l3:integer (length trait-score-values))
                (meta-data:object
                    (ref-DPDC::UR_N|RawMetaData
                        (ref-DPDC::UR_NativeNonceData dpnf-id false 1)
                    )
                )
            )
            (enforce
                (fold (and) true
                    [
                        (> l1 0)
                        (= l1 l2)
                        (= l1 l3)
                    ]
                )
                "Invalid trait definition inputs: trait key/value/score lists must be non-empty and aligned"
            )
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (trait-key:string (at idx trait-keys))
                            (trait-value:string (at idx trait-values))
                            (trait-score-value:decimal (at idx trait-score-values))
                            (l4:integer (length trait-value))
                            (iz-key-present:bool (contains trait-key meta-data))
                        )
                        (enforce
                            (fold (and) true
                                [
                                    iz-key-present
                                    (>= l4 2)
                                    (<= l4 256)
                                    (= (floor trait-score-value precision) trait-score-value)
                                    (>= trait-score-value 0.0)   
                                ]
                            )
                            (format
                                "Invalid DPNF trait definition (key={}, value={}, score={}, precision={})"
                                [trait-key trait-value trait-score-value precision]
                            )
                        )
                    )
                )
                (enumerate 0 (- l1 1))
            )
        )
    )
    (defun UEV_SemiFungibleScoreDefinition
        (score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        (let
            (
                (ref-U|INT:module{OuronetIntegersV2} U|INT)
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-EQUITY:module{EquityV7} EQUITY)
                (l1:integer (length nonces))
                (l2:integer (length nonce-score-values))
            )
            (enforce
                (not (ref-EQUITY::URC_IzEquitySemiFungible dpsf-id))
                "Equity (shareholder) collections are weighted by live share value and take no score definitions"
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreScoreId score-id) score-id)
                        (not (UR_SCR|ScoreSftEquality score-id))
                        (> l1 0)
                        (= l1 l2)
                        (<= (if (> l1 0) (ref-U|INT::UEV_MaxInteger nonces) 0)
                            (ref-DPDC::UR_NoncesUsed dpsf-id true))
                    ]
                )
                "Invalid score/dpsf inputs: score must exist, sft-equality false, nonce/value lists aligned, and max nonce <= DPDC nonces-used"
            )
        )
    )
    (defun UEV_NonFungibleScoreDefinitionSet
        (dpnf-id:string precision:integer dpnf-nonce-classes:[integer] class-score-values:[decimal])
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (l1:integer (length dpnf-nonce-classes))
                (l2:integer (length class-score-values))
                (classes-used:integer (ref-DPDC::UR_SetClassesUsed dpnf-id false))
            )
            (enforce
                (fold (and) true
                    [
                        (> l1 0)
                        (= l1 l2)
                    ]
                )
                "Invalid set NF score definition inputs: nonce-class and score value lists must be non-empty and aligned"
            )
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (nc:integer (at idx dpnf-nonce-classes))
                            (v:decimal (at idx class-score-values))
                        )
                        (enforce
                            (fold (and) true
                                [
                                    (>= nc 0)
                                    (<= nc classes-used)
                                    (= (floor v precision) v)
                                    (>= v 0.0)   
                                ]
                            )
                            (format
                                "Invalid DPNF set score definition (nonce-class={}, value={}, precision={})"
                                [nc v precision]
                            )
                        )
                    )
                )
                (enumerate 0 (- l1 1))
            )
        )
    )
    (defun WI_Score:string
        (score-id:string row:object{AcquisitionSchemasV10.SCR|Schema})
        (require-capability (SECURE))
        (insert SCR|T|Score score-id row)
    )
    (defun WU_Score|OwnerKonto:string
        (score-id:string owner-konto:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"owner-konto": owner-konto})
    )
    (defun WU2_Score|Control:string
        (score-id:string can-upgrade:bool can-change-owner:bool)
        (require-capability (SECURE))
        (update SCR|T|Score score-id
            {"can-upgrade": can-upgrade, "can-change-owner": can-change-owner}
        )
    )
    (defun WU_Score|DebBoost:string
        (score-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"deb-boost": true})
    )
    (defun WU_Score|SingleShareWeight:string
        (score-id:string flag:bool)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"single-share-weight": flag})
    )
    (defun WU_Score|DriftLocked:string
        (score-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"drift-locked": true})
    )
    (defun WU_Score|SleepStake:string (dpof-id:string nonce:integer remaining-at-stake:decimal)
        (require-capability (SECURE))
        (write SCR|T|SleepStake (UCk_SleepStake dpof-id nonce)
            {"remaining-at-stake" : remaining-at-stake})
    )
    (defun XI_SleepStakeRecord:string (dpof-id:string nonces:[integer] direction:bool)
        (if direction
            (let
                (
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (now:time (at "block-time" (chain-data)))
                )
                (do
                    (map
                        (lambda (n:integer)
                            (let
                                (
                                    (meta:[object] (ref-DPOF::UR_NonceMetaData dpof-id n))
                                )
                                (WU_Score|SleepStake dpof-id n
                                    (if (= (length meta) 0)
                                        0.0
                                        (diff-time (at "release-date" (at 0 meta)) now)))
                            )
                        )
                        nonces)
                    "sleep-stake times recorded"
                )
            )
            "unstake: nothing to record"
        )
    )
    (defun WU_Score|Multipliers:string
        (score-id:string mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        (require-capability (SECURE))
        (update SCR|T|Score score-id
            {"mx-frozen"      : mx-frozen
            ,"mx-sleeping"    : mx-sleeping
            ,"mx-hibernated"  : mx-hibernated})
    )
    (defun WU_Score|BoostClassLink:string
        (score-id:string boost-class-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"boost-class-link": boost-class-id})
    )
    (defun WU_Score|BoostLink:string
        (score-id:string boost-score-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"boost-link": boost-score-id})
    )
    (defun WU_Score|AqpoolLink:string
        (score-id:string pool-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"aqpool-link": pool-id})
    )
    (defun WU_Score|FvtLink:string
        (score-id:string fvt-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"fvt-link": fvt-id})
    )
    (defun WU2_Score|TripletMembership:string
        (score-id:string triplet-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"triplet": true, "triplet-id": triplet-id})
    )
    (defun WU3_Score|VaultTotals:string
        (score-id:string scr:object{AcquisitionSchemasV10.SCR|Schema} d:object{AcquisitionSchemasV10.SCR|SingularUserScoreDelta})
        (require-capability (SECURE))
        (let
            (
                (p:integer (at "precision" scr))
                (fresh:object{AcquisitionSchemasV10.SCR|Schema} (UR_SCR|Score score-id))
                (old-tb:decimal (at "total-base-score" fresh))
                (old-tbst:decimal (at "total-boosted-score" fresh))
                (old-td:decimal (at "total-deb-score" fresh))
                (old-tbd:decimal (at "total-base-deb-score" fresh))
                (old-tbbd:decimal (at "total-boosted-deb-score" fresh))
            )
            (update SCR|T|Score score-id
                {"total-base-score"         : (floor (+ old-tb (at "delta-global-base-score" d)) p)
                ,"total-boosted-score"      : (floor (+ old-tbst (at "delta-global-boosted-score" d)) p)
                ,"total-deb-score"          : (floor (+ old-td (at "delta-global-deb-score" d)) p)
                ,"total-base-deb-score"     : (floor (+ old-tbd (at "delta-global-base-deb-score" d)) p)
                ,"total-boosted-deb-score"  : (floor (+ old-tbbd (at "delta-global-boosted-deb-score" d)) p)}
            )
        )
    )
    (defun WU_Score|NzsCount:string
        (score-id:string scr:object{AcquisitionSchemasV10.SCR|Schema} d:object{AcquisitionSchemasV10.SCR|SingularUserScoreDelta})
        (require-capability (SECURE))
        (let
            (
                (old-nzs:integer (at "nzs-count" scr))
                (new-nzs:integer (+ old-nzs (at "nz-delta" d)))
            )
            (update SCR|T|Score score-id {"nzs-count": new-nzs})
        )
    )
    (defun WU_Score|Nuke:string
        (score-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id
            {"total-base-score"         : 0.0
            ,"total-boosted-score"      : 0.0
            ,"total-deb-score"          : 0.0
            ,"total-base-deb-score"     : 0.0
            ,"total-boosted-deb-score"  : 0.0
            ,"nzs-count"                : 0
            ,"vacate-generation"        : (+ (at "vacate-generation" (read SCR|T|Score score-id ["vacate-generation"])) 1)})
    )
    (defun WW_UserScore:string
        (ouronet-account:string pool-id:string score-id:string row:object{AcquisitionSchemasV10.SCR|UserSchema})
        (require-capability (SECURE))
        (write SCR|T|UserScore (UCk_UserScore ouronet-account pool-id score-id) row)
    )
    (defun WW_SFScore:string
        (score-id:string dpsf-id:string nonce:integer row:object{AcquisitionSchemasV10.SCR|SF|Schema})
        (require-capability (SECURE))
        (write SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce) row)
    )
    (defun WW_NFTraitScore:string
        (score-id:string dpnf-id:string trait-key:string trait-value:string row:object{AcquisitionSchemasV10.SCR|NF|TraitSchema})
        (require-capability (SECURE))
        (write SCR|T|NF|TraitScore (UCk_NFTraitScore score-id dpnf-id trait-key trait-value) row)
    )
    (defun WW_NFClassScore:string
        (score-id:string dpnf-id:string dpnf-nonce-class:integer row:object{AcquisitionSchemasV10.SCR|NF|ClassSchema})
        (require-capability (SECURE))
        (write SCR|T|NF|ClassScore (UCk_NFClassScore score-id dpnf-id dpnf-nonce-class) row)
    )
    (defun WW_SFDefRevision:string
        (score-id:string dpsf-id:string row:object{AcquisitionSchemasV10.SCR|SF|DefRevision})
        (require-capability (SECURE))
        (write SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id) row)
    )
    (defun WW_NFDefRevision:string
        (score-id:string dpnf-id:string row:object{AcquisitionSchemasV10.SCR|NF|DefRevision})
        (require-capability (SECURE))
        (write SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id) row)
    )
    (defun WW_NFTraitKeys:string
        (score-id:string dpnf-id:string trait-keys:[string])
        (require-capability (SECURE))
        (write SCR|T|NF|TraitKeys (UCk_NFTraitKeys score-id dpnf-id)
            {"trait-keys" : trait-keys, "score-id" : score-id, "dpnf-id" : dpnf-id})
    )
    (defun WI_Triplet:string
        (triplet-id:string row:object{AcquisitionSchemasV10.SCR|Triplet})
        (require-capability (SECURE))
        (insert SCR|T|Triplet triplet-id row)
    )
    (defun WI_ScoreEntityModel:string (model-id:string row:object{AcquisitionSchemasV10.SCR|ScoreEntityModel})
        (require-capability (SECURE))
        (insert SCR|T|ScoreEntityModel model-id row)
    )
    (defun XI_Issue:string
        (
            score-name:string
            owner-konto:string
            precision:integer
            score-class:integer
            lp-denominator:string
            mx-frozen:decimal
            mx-sleeping:decimal
            mx-hibernated:decimal
            sft-equality:bool
            nft-score-model:integer
        )
        (require-capability
            (SCR|XI>ISSUE-SCORE
                score-name owner-konto precision score-class
                lp-denominator mx-frozen mx-sleeping mx-hibernated nft-score-model
            )
        )
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
            )
            (WI_Score score-id
                (UDC_SCR|Schema
                    owner-konto true true
                    BAR BAR BAR BAR
                    false BAR
                    false false
                    precision
                    0.0 0.0 0.0 0.0 0.0 0 0
                    score-class lp-denominator mx-frozen mx-sleeping mx-hibernated
                    sft-equality nft-score-model
                    score-id
                )
            )
        )
    )
    (defun XI_RotateOwnership:string
        (score-id:string new-owner-konto:string)
        (WU_Score|OwnerKonto score-id new-owner-konto)
    )
    (defun XI_Control:string
        (score-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (WU2_Score|Control score-id new-can-upgrade new-can-change-owner)
    )
    (defun XI_EnableDebBoost:string
        (score-id:string)
        (WU_Score|DebBoost score-id)
    )
    (defun XI_SetSingleShareWeight:string
        (score-id:string flag:bool)
        (WU_Score|SingleShareWeight score-id flag)
    )
    (defun XI_LockScoreDrift:string
        (score-id:string)
        (WU_Score|DriftLocked score-id)
    )
    (defun XI_IssueTriplet:string
        (executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        (require-capability (SCR|C>ISSUE-TRIPLET executor bronze-score-id silver-score-id golden-score-id))
        (let
            (
                (class:integer (UR_SCR|ScoreClass bronze-score-id))
                (cat:string (URC_TripletCategoryForClass class))
                (triplet-id:string (UC_ComputeTripletId bronze-score-id silver-score-id golden-score-id))
                (is-true:bool (URC_IsTrueTriplet bronze-score-id silver-score-id golden-score-id))
            )
            (WI_Triplet triplet-id
                (UDC_SCR|Triplet bronze-score-id silver-score-id golden-score-id cat triplet-id is-true)
            )
            (WU2_Score|TripletMembership bronze-score-id triplet-id)
            (WU2_Score|TripletMembership silver-score-id triplet-id)
            (WU2_Score|TripletMembership golden-score-id triplet-id)
            triplet-id
        )
    )
    (defun XI_IssueSemiFungibleScoreDefinition:string
        (score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        (let
            (
                (revision-nonce:integer (UR_S-DEF-REV|SFDefRevisionRevisionNonce score-id dpsf-id))
            )
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (nonce:integer (at idx nonces))
                            (nonce-score-value:decimal (at idx nonce-score-values))
                        )
                        (WW_SFScore score-id dpsf-id nonce
                            (UDC_SCR|SF|Schema nonce-score-value score-id dpsf-id nonce)
                        )
                    )
                )
                (enumerate 0 (- (length nonces) 1))
            )
            (WW_SFDefRevision score-id dpsf-id
                (UDC_SCR|SF|DefRevision (+ revision-nonce 1) score-id dpsf-id)
            )
        )
    )
    (defun XI_IssueNonFungibleScoreDefinitionCore:string
        (
            score-id:string
            dpnf-id:string
            trait-mode:bool
            trait-keys:[string]
            trait-values:[string]
            trait-score-values:[decimal]
            dpnf-nonce-classes:[integer]
            set-score-values:[decimal]
        )
        (let
            (
                (g:integer (UR_N-DEF-REV|NFDefRevisionGlobalRevisionNonce score-id dpnf-id))
                (tr:integer (UR_N-DEF-REV|NFDefRevisionTraitRevisionNonce score-id dpnf-id))
                (cl:integer (UR_N-DEF-REV|NFDefRevisionClassRevisionNonce score-id dpnf-id))
            )
            (if trait-mode
                (map
                    (lambda
                        (idx:integer)
                        (let
                            (
                                (trait-key:string (at idx trait-keys))
                                (trait-value:string (at idx trait-values))
                                (trait-score-value:decimal (at idx trait-score-values))
                            )
                            (WW_NFTraitScore score-id dpnf-id trait-key trait-value
                                (UDC_SCR|NF|TraitSchema trait-score-value score-id dpnf-id trait-key trait-value)
                            )
                        )
                    )
                    (enumerate 0 (- (length trait-keys) 1))
                )
                (map
                    (lambda
                        (idx:integer)
                        (let
                            (
                                (nc:integer (at idx dpnf-nonce-classes))
                                (trait-score-value:decimal (at idx set-score-values))
                            )
                            (WW_NFClassScore score-id dpnf-id nc
                                (UDC_SCR|NF|ClassSchema trait-score-value score-id dpnf-id nc)
                            )
                        )
                    )
                    (enumerate 0 (- (length dpnf-nonce-classes) 1))
                )
            )
            (if trait-mode
                (WW_NFTraitKeys score-id dpnf-id
                    (distinct (+ (URC_NFTraitKeysList score-id dpnf-id) trait-keys))
                )
                "class-mode: no trait-keys aggregate update"
            )
            (WW_NFDefRevision score-id dpnf-id
                (if trait-mode
                    (UDC_SCR|NF|DefRevision (+ g 1) (+ tr 1) cl score-id dpnf-id)
                    (UDC_SCR|NF|DefRevision (+ g 1) tr (+ cl 1) score-id dpnf-id)
                )
            )
        )
    )
    (defun XI_CreateBoostClassLink:string
        (score-id:string boost-class-id:string)
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (old-class:string (UR_SCR|ScoreBoostClassLink score-id))
            )
            (if (!= old-class BAR)
                (ref-ANK::XE_UnbumpBoostClassScoreLinks old-class score-id)
                "no prior class link to release")
            (WU_Score|BoostClassLink score-id boost-class-id)
            (ref-ANK::XE_BumpBoostClassScoreLinks boost-class-id score-id)
        )
    )
    (defun XI_CreateBoostLink:string
        (score-id:string boost-score-id:string)
        (WU_Score|BoostLink score-id boost-score-id)
    )
    (defun XI_1|UpdateScoreDataForTrueFungibleLP:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            lp-id:string
            lp-amount:decimal
            native-or-frozen:bool
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-LP-STAKE-DPTF-LP
                ouronet-account pool-id score-id lp-id lp-amount native-or-frozen direction
            )
            (XI_2|ApplySingularUserScoreDelta
                ouronet-account
                pool-id
                score-id
                (URC_SignedBaseDeltaForDptfLpStake score-id lp-id lp-amount native-or-frozen direction)
            )
        )
    )
    (defun XI_1|UpdateScoreDataForTrueFungible:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dptf-id:string
            dptf-amount:decimal
            native-or-frozen:bool
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-STAKE-DPTF
                ouronet-account pool-id score-id dptf-id dptf-amount native-or-frozen direction
            )
            (XI_2|ApplySingularUserScoreDelta
                ouronet-account
                pool-id
                score-id
                (URC_SignedBaseDeltaForDptfStake score-id dptf-id dptf-amount native-or-frozen direction)
            )
        )
    )
    (defun XI_1|UpdateScoreDataForOrtoFungibleLP:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-LP-STAKE-ORTO-LP
                ouronet-account pool-id score-id dpof-id nonces nonce-amounts direction
            )
            (do
                (XI_SleepStakeRecord dpof-id nonces direction)
                (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id
                    (URC_SignedBaseDeltaForOrtoLpStake
                        score-id dpof-id nonces nonce-amounts direction))
            )
        )
    )
    (defun XI_1|UpdateScoreDataForOrtoFungible:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-STAKE-DPOF
                ouronet-account pool-id score-id dpof-id nonces nonce-amounts direction
            )
            (XI_2|ApplySingularUserScoreDelta
                ouronet-account
                pool-id
                score-id
                (URC_SignedBaseDeltaForDpofStake score-id dpof-id nonces nonce-amounts direction)
            )
        )
    )
    (defun XI_1|UpdateScoreDataForSpecialOrtoFungible:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            sleeping-or-hibernating:bool
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-STAKE-DPOF-SPECIAL
                ouronet-account pool-id score-id dpof-id nonces nonce-amounts sleeping-or-hibernating direction
            )
            (do
                (XI_SleepStakeRecord dpof-id nonces direction)
                (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id
                    (URC_SignedBaseDeltaForSpecialDpofStake
                        score-id dpof-id nonces nonce-amounts sleeping-or-hibernating direction))
            )
        )
    )
    (defun XI_1|UpdateScoreDataForSemiFungible:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpsf-id:string
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-STAKE-DPSF
                ouronet-account pool-id score-id dpsf-id nonces nonce-amounts direction
            )
            (XI_2|ApplySingularUserScoreDelta
                ouronet-account
                pool-id
                score-id
                (URC_SignedBaseDeltaForDpsfStake score-id dpsf-id nonces nonce-amounts direction)
            )
        )
    )
    (defun XI_1|UpdateScoreDataForNonFungible:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpnf-id:string
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-STAKE-DPNF ouronet-account pool-id score-id dpnf-id nonces nonce-amounts direction)
            (XI_2|ApplySingularUserScoreDelta
                ouronet-account
                pool-id
                score-id
                (URC_SignedBaseDeltaForDpnfStake score-id dpnf-id nonces nonce-amounts direction)
            )
        )
    )
    (defun XI_2|ApplySingularUserScoreDelta:string
        (ouronet-account:string pool-id:string score-id:string signed-user-base-delta:decimal)
        (let
            (
                (scr:object{AcquisitionSchemasV10.SCR|Schema} (UR_SCR|Score score-id))
                (d:object{AcquisitionSchemasV10.SCR|SingularUserScoreDelta}
                    (URC_SingularUserScoreDeltaFromSignedUserBase ouronet-account pool-id score-id signed-user-base-delta)
                )
                (ref-UVV:module{stoa-ns.UnityVestaVaultV1} stoa-ns.UNITY)
            )
            (WW_UserScore ouronet-account pool-id score-id
                (UDC_SCR|UserSchema
                    (at "new-user-base-score" d)
                    (at "new-user-boosted-score" d)
                    (at "new-user-deb-score" d)
                    (at "new-user-base-deb-score" d)
                    (at "new-user-boosted-deb-score" d)
                    (at "vacate-generation" scr)
                    ouronet-account
                    pool-id
                    score-id
                )
            )
            (WU3_Score|VaultTotals score-id scr d)
            (WU_Score|NzsCount score-id scr d)
            (if (ref-UVV::UR_UVV|IzScoreCritical score-id)
                (with-capability (P|AQP-SCORE|CALLER)
                    (ref-UVV::XB_UVV|Sync ouronet-account (at "new-user-deb-score" d)))
                ""
            )
        )
    )
    (defun XI_IssueOneFromModel:string (owner-konto:string single-model-id:string score-name:string)
        (require-capability (SECURE))
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (m:object{AcquisitionSchemasV10.SCR|ScoreEntityModel} (UR_SCR|ScoreEntityModel single-model-id))
            )
            (let
                (
                    (prec:integer (at "precision" m))
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                )
                (with-capability (SCR|XI>ISSUE-SCORE score-name owner-konto prec 3 BAR
                                     CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT -1)
                    (XI_Issue score-name owner-konto prec 3 BAR
                        CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT false -1))
                (XI_IssueSemiFungibleScoreDefinition score-id (at "collectable-id" m) (at "nonces" m) (at "nonce-score-values" m))
                (if (!= (at "boost-class-id" m) BAR)
                    (WU_Score|BoostClassLink score-id (at "boost-class-id" m))
                    true)
                score-id
            )
        )
    )
    (defun XE_ApplyTrueFungibleStakeDelta:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool employed-ids:[string] native-leg:bool)
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (score-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (score-id:string)
                            (if (= (UR_SCR|ScoreClass score-id) 0)
                                (do
                                    (XI_1|UpdateScoreDataForTrueFungibleLP
                                        beneficiary-id pool-id score-id dptf-id amount native-leg direction
                                    )
                                    (URC_StakeScoreDeltaIgnisCumulator score-id)
                                )
                                (do
                                    (XI_1|UpdateScoreDataForTrueFungible
                                        beneficiary-id pool-id score-id dptf-id amount native-leg direction
                                    )
                                    (URC_StakeScoreDeltaIgnisCumulator score-id)
                                )
                            )
                        )
                        (URC_HubsFirstScoreIds employed-ids)
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators score-ocs [])
        )
    )
    (defun XE_DrainBase:string
        (ouronet-account:string pool-id:string score-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|XE>DRAIN-BASE ouronet-account pool-id score-id)
            (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id
                (- 0.0 (UR_U-SCR|UserScoreBaseScore ouronet-account pool-id score-id)))
        )
    )
    (defun XE_ApplyRawBaseDelta:string
        (ouronet-account:string pool-id:string score-id:string signed-base-delta:decimal)
        (P|UEV_IMC)
        (with-capability (SCR|XE>APPLY-RAW-BASE-DELTA ouronet-account pool-id score-id signed-base-delta)
            (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id signed-base-delta)
        )
    )
    (defun XE_SetScoreMultipliers:string
        (score-id:string mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        (P|UEV_IMC)
        (with-capability (SCR|C>UPDATE-MULTIPLIERS score-id mx-frozen mx-sleeping mx-hibernated)
            (WU_Score|Multipliers score-id mx-frozen mx-sleeping mx-hibernated)
        )
    )
    (defun XE_RefreshUserScoreDeb:string
        (ouronet-account:string pool-id:string score-id:string)
        (P|UEV_IMC)
        (if (URC_U-SCR|UserScoreDebStale ouronet-account pool-id score-id)
            (with-capability (SCR|XE>REFRESH-USER-SCORE-DEB ouronet-account pool-id score-id)
                (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id 0.0))
            "score deb already fresh — no refresh"
        )
    )
    (defun XE_IssueLiquidityScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer lp-denominator:string
         mx-frozen:decimal mx-sleeping:decimal)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-LIQUIDITY-SCORE executor score-name precision lp-denominator
                mx-frozen mx-sleeping)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 0 lp-denominator mx-frozen mx-sleeping
                    CT_MX_HIBERNATED_DEFAULT true -1)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    (defun XE_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator}
        (score-id:string boost-class-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>CREATE-BOOST-CLASS-LINK-SCORE score-id boost-class-id)
            (XI_CreateBoostClassLink score-id boost-class-id)
        )
        (URCi_CreateBoostClassLink score-id)
    )
    (defun XE_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator}
        (score-id:string boost-score-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>CREATE-BOOST-LINK-SCORE score-id boost-score-id)
            (XI_CreateBoostLink score-id boost-score-id)
        )
        (URCi_CreateBoostLink score-id)
    )
    (defun XE_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator}
        (executor:string score-id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>ENABLE-DEB-BOOST-SCORE score-id)
            (XI_EnableDebBoost score-id)
        )
        (URCi_EnableDebBoost score-id)
    )
    (defun XE_IssueTriplet:object{IgnisCollectorV4.OutputCumulator}
        (executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-TRIPLET executor bronze-score-id silver-score-id golden-score-id)
            (XI_IssueTriplet executor bronze-score-id silver-score-id golden-score-id)
        )
        (URCi_IssueTriplet silver-score-id
            [(UC_ComputeTripletId bronze-score-id silver-score-id golden-score-id)]
        )
    )
    (defun XE_NukeScoreForVacate:string
        (score-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|XE>NUKE-SCORE-FOR-VACATE score-id)
            (WU_Score|Nuke score-id))
    )
    (defun XE_ApplyOrtoFungibleStakeDelta:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            beneficiary-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
            employed-ids:[string]
        )
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (sleeping-or-hibernating:bool (URC_OrtoDpofUsesSleepingMultiplier dpof-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (score-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (score-id:string)
                            (let
                                (
                                    (sc:integer (UR_SCR|ScoreClass score-id))
                                )
                                (if (= sc 0)
                                    (do
                                        (XI_1|UpdateScoreDataForOrtoFungibleLP
                                            beneficiary-id pool-id score-id dpof-id nonces nonce-amounts direction
                                        )
                                        (URC_StakeScoreDeltaIgnisCumulator score-id)
                                    )
                                    (if (URC_OrtoDpofIsSpecialLeg dpof-id)
                                        (do
                                            (XI_1|UpdateScoreDataForSpecialOrtoFungible
                                                beneficiary-id pool-id score-id dpof-id nonces nonce-amounts
                                                sleeping-or-hibernating direction
                                            )
                                            (URC_StakeScoreDeltaIgnisCumulator score-id)
                                        )
                                        (if (= sc 2)
                                            (do
                                                (XI_1|UpdateScoreDataForOrtoFungible
                                                    beneficiary-id pool-id score-id dpof-id nonces nonce-amounts direction
                                                )
                                                (URC_StakeScoreDeltaIgnisCumulator score-id)
                                            )
                                            (ref-IGNIS::UDC_ConstructOutputCumulator
                                                0.0 AQP|SC_NAME trigger [score-id "of-skip"]
                                            )
                                        )
                                    )
                                )
                            )
                        )
                        (URC_HubsFirstScoreIds employed-ids)
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators score-ocs [])
        )
    )
    (defun XE_ApplyCollectableStakeDelta:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
            employed-ids:[string]
        )
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (target-class:integer (if son 3 4))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (score-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (score-id:string)
                            (if (= (UR_SCR|ScoreClass score-id) target-class)
                                (if son
                                    (do
                                        (XI_1|UpdateScoreDataForSemiFungible
                                            beneficiary-id pool-id score-id collectable-id nonces nonce-amounts direction
                                        )
                                        (URC_StakeScoreDeltaIgnisCumulator score-id)
                                    )
                                    (do
                                        (XI_1|UpdateScoreDataForNonFungible
                                            beneficiary-id pool-id score-id collectable-id nonces nonce-amounts direction
                                        )
                                        (URC_StakeScoreDeltaIgnisCumulator score-id)
                                    )
                                )
                                (ref-IGNIS::UDC_ConstructOutputCumulator
                                    0.0 AQP|SC_NAME trigger [score-id "collectable-skip"]
                                )
                            )
                        )
                        (URC_HubsFirstScoreIds employed-ids)
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators score-ocs [])
        )
    )
    (defun XE_CreateAqpoolLink:string
        (score-id:string pool-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|XE>CREATE-AQPOOL-LINK score-id pool-id)
            (WU_Score|AqpoolLink score-id pool-id)
        )
        pool-id
    )
    (defun XE_RevokeAqpoolLink:string
        (score-id:string pool-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|XE>REVOKE-AQPOOL-LINK score-id pool-id)
            (WU_Score|AqpoolLink score-id BAR)
        )
    )
    (defun XE_CreateFvtLink:string
        (score-id:string fvt-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|XE>CREATE-FVT-LINK score-id fvt-id)
            (WU_Score|FvtLink score-id fvt-id)
        )
        fvt-id
    )
    (defun XE_CreateFvtLinksForEntity:string
        (score-entity-id:string fvt-id:string)
        (P|UEV_IMC)
        (map (lambda (sid:string) (XE_CreateFvtLink sid fvt-id))
             (URC_ScoreEntityMemberIds score-entity-id))
        fvt-id
    )
    (defun UEV_ScoreNotCritical (score-id:string)
        (let
            (
                (ref-UVV:module{stoa-ns.UnityVestaVaultV1} stoa-ns.UNITY)
            )
            (enforce (not (ref-UVV::UR_UVV|IzScoreCritical score-id))
                (format
                    "Score {} is CRITICAL -- it is linked to the Unity Vesta Vault and its definition is frozen. Eject it from the vault first."
                    [score-id]))
        )
    )
    (defun UEV_ExecutorIzScoreOwner (executor:string score-id:string)
        (let
            (
                (owner:string (UR_SCR|ScoreOwnerKonto score-id))
            )
            (enforce (= executor owner)
                (format "Executor {} is not Score {}'s owner; owner is {}" [executor score-id owner]))
        )
    )
    (defun C_IssueLiquidityScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-LIQUIDITY-SCORE executor score-name precision lp-denominator mx-frozen mx-sleeping)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 0 lp-denominator mx-frozen mx-sleeping CT_MX_HIBERNATED_DEFAULT true -1)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    (defun C_IssueTrueFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer mx-frozen:decimal)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-TRUE-FUNGIBLE-SCORE executor score-name precision mx-frozen)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 1 BAR mx-frozen CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT true -1)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    (defun C_IssueOrtoFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-ORTO-FUNGIBLE-SCORE executor score-name precision mx-sleeping mx-hibernated)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 2 BAR (UC_MxFrozenFloor mx-sleeping) mx-sleeping mx-hibernated true -1)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    (defun C_IssueSemiFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer sft-equality:bool)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-SEMI-FUNGIBLE-SCORE executor score-name precision sft-equality)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 3 BAR CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT sft-equality -1)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    (defun C_IssueNonFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer nft-score-model:integer)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-NON-FUNGIBLE-SCORE executor score-name precision nft-score-model)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 4 BAR CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT true nft-score-model)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    (defun C_RotateOwnership:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string score-id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (let
            (
                (ico:object{IgnisCollectorV4.OutputCumulator} (URCi_RotateOwnership score-id))
            )
            (with-capability (SCR|C>ROTATE-OWNERSHIP-SCORE score-id executee)
                (XI_RotateOwnership score-id executee)
            )
            ico
        )
    )
    (defun C_Control:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>CONTROL-SCORE score-id new-can-upgrade new-can-change-owner)
            (XI_Control score-id new-can-upgrade new-can-change-owner)
        )
        (URCi_Control score-id)
    )
    (defun C_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string boost-class-id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>CREATE-BOOST-CLASS-LINK-SCORE score-id boost-class-id)
            (XI_CreateBoostClassLink score-id boost-class-id)
        )
        (URCi_CreateBoostClassLink score-id)
    )
    (defun C_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string boost-score-id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>CREATE-BOOST-LINK-SCORE score-id boost-score-id)
            (XI_CreateBoostLink score-id boost-score-id)
        )
        (URCi_CreateBoostLink score-id)
    )
    (defun C_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>ENABLE-DEB-BOOST-SCORE score-id)
            (XI_EnableDebBoost score-id)
        )
        (URCi_EnableDebBoost score-id)
    )
    (defun C_SetSingleShareWeight:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string flag:bool)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>SET-SINGLE-SHARE-WEIGHT score-id flag)
            (XI_SetSingleShareWeight score-id flag)
        )
        (URCi_SetSingleShareWeight score-id)
    )
    (defun C_LockScoreDrift:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>LOCK-SCORE-DRIFT score-id)
            (XI_LockScoreDrift score-id)
        )
        (URCi_LockScoreDrift score-id)
    )
    (defun C_IssueTriplet:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (SCR|C>ISSUE-TRIPLET executor bronze-score-id silver-score-id golden-score-id)
                (XI_IssueTriplet executor bronze-score-id silver-score-id golden-score-id)
            )
            (URCi_IssueTriplet silver-score-id
                [(UC_ComputeTripletId bronze-score-id silver-score-id golden-score-id)]
            )
        )
    )
    (defun C_IssueSemiFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (big:decimal (ref-IGNIS::UC_IgnisLeg "tier-big"))
                (how-many:decimal (dec (length nonces)))
                (price:decimal (* how-many big))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (SCR|C>ISSUE-SF-SCORE-DEFINITION score-id dpsf-id nonces nonce-score-values)
                (XI_IssueSemiFungibleScoreDefinition score-id dpsf-id nonces nonce-score-values)
            )
            (URCi_IssueSemiFungibleScoreDefinition score-id nonces)
        )
    )
    (defun C_IssueNonFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string dpnf-id:string trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (biggest:decimal (ref-IGNIS::UC_IgnisLeg "tier-biggest"))
                (how-many:decimal (dec (length trait-keys)))
                (price:decimal (* how-many biggest))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (SCR|C>ISSUE-NF-SCORE-DEFINITION score-id dpnf-id trait-keys trait-values trait-score-values)
                (XI_IssueNonFungibleScoreDefinitionCore
                    score-id dpnf-id true trait-keys trait-values trait-score-values [] []
                )
            )
            (URCi_IssueNonFungibleScoreDefinition score-id trait-keys)
        )
    )
    (defun C_IssueNonFungibleSetScoreDefinition:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (biggest:decimal (ref-IGNIS::UC_IgnisLeg "tier-biggest"))
                (how-many:decimal (dec (length dpnf-nonce-classes)))
                (price:decimal (* how-many biggest))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (SCR|C>ISSUE-NF-SET-SCORE-DEFINITION score-id dpnf-id dpnf-nonce-classes class-score-values)
                (XI_IssueNonFungibleScoreDefinitionCore
                    score-id dpnf-id false [] [] [] dpnf-nonce-classes class-score-values
                )
            )
            (URCi_IssueNonFungibleSetScoreDefinition score-id dpnf-nonce-classes)
        )
    )
    (defun C_IssueSingleScoreModel:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string model-name:string score-class:integer collectable-id:string precision:integer nonces:[integer] nonce-score-values:[decimal] boost-class-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-SINGLE-SCORE-MODEL patron executor model-name score-class nonces nonce-score-values)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (model-id:string (ref-U|DALOS::UDC_Makeid model-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WI_ScoreEntityModel model-id
                    (UDC_SCR|ScoreEntityModel CT_SCORE_MODEL_SINGLE score-class collectable-id precision nonces nonce-score-values boost-class-id BAR BAR BAR model-id))
                (URCi_IssueScoreModel "AQP-SCR|C_IssueSingleScoreModel" patron [model-id])
            )
        )
    )
    (defun C_CombineTripletScoreModel:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string model-name:string bronze-model-id:string silver-model-id:string golden-model-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>COMBINE-TRIPLET-SCORE-MODEL patron executor model-name bronze-model-id silver-model-id golden-model-id)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (model-id:string (ref-U|DALOS::UDC_Makeid model-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WI_ScoreEntityModel model-id
                    (UDC_SCR|ScoreEntityModel CT_SCORE_MODEL_TRIPLET 0 BAR 0 [] [] BAR bronze-model-id silver-model-id golden-model-id model-id))
                (URCi_CombineTripletModel patron [model-id])
            )
        )
    )
    (defun C_IssueScoreFromModel:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string model-id:string agency-name:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-SCORE-FROM-MODEL patron executor model-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (let
                    (
                        (result-id:string
                            (if (= (UR_SCR|ModelEntityType model-id) CT_SCORE_MODEL_SINGLE)
                                (XI_IssueOneFromModel executor model-id agency-name)
                                (let
                                    (
                                        (m:object{AcquisitionSchemasV10.SCR|ScoreEntityModel} (UR_SCR|ScoreEntityModel model-id))
                                    )
                                    (let
                                        (
                                            (b:string (XI_IssueOneFromModel executor (at "bronze-model-id" m) (concat [agency-name "Bronze"])))
                                            (s:string (XI_IssueOneFromModel executor (at "silver-model-id" m) (concat [agency-name "Silver"])))
                                            (g:string (XI_IssueOneFromModel executor (at "golden-model-id" m) (concat [agency-name "Golden"])))
                                        )
                                        (with-capability (SCR|C>ISSUE-TRIPLET executor b s g)
                                            (XI_IssueTriplet executor b s g))
                                        (UC_ComputeTripletId b s g)
                                    )
                                )
                            )
                        )
                    )
                    (URCi_IssueScoreModel "AQP-SCR|C_IssueScoreFromModel" patron [result-id])
                )
            )
        )
    )
)


;; --- tables for 02_SCORE.pact (13 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table SCR|T|Score)
;; (create-table SCR|T|UserScore)
;; (create-table SCR|T|SleepStake)
;; (create-table SCR|T|SF|Score)
;; (create-table SCR|T|NF|TraitScore)
;; (create-table SCR|T|NF|ClassScore)
;; (create-table SCR|T|SF|DefRevision)
;; (create-table SCR|T|NF|DefRevision)
;; (create-table SCR|T|NF|TraitKeys)
;; (create-table SCR|T|Triplet)
;; (create-table SCR|T|ScoreEntityModel)

