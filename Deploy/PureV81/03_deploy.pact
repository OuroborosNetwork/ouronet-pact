;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 3 of 16
;; This is STEP 3 of 16 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-2 must have run first, including the init steps between deploys.
;; 5 source file(s), 505,080 gas measured in the REPL gas model, 294,193 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_01/2_Core/10_ATSU.pact
;;   1_SOVEREIGN/STAGE_01/2_Core/11_VST.pact
;;   1_SOVEREIGN/STAGE_01/2_Core/12_LIQUID.pact
;;   1_SOVEREIGN/STAGE_01/2_Core/13_OUROBOROS.pact
;;   1_SOVEREIGN/STAGE_01/2_Core/14_SWPT.pact
;;
;; TOTAL: 0 interface(s), 5 module(s), 13 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/10_ATSU.pact
;;      module     ATSU
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/11_VST.pact
;;      module     VST
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/12_LIQUID.pact
;;      module     LIQUID
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/13_OUROBOROS.pact
;;      module     OUROBOROS
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/14_SWPT.pact
;;      module     SWPT
;;      table      P|T
;;      table      P|MT
;;      table      SWPT|Graph
;;      table      SWPT|PathCache
;;      table      SWPT|TopologyVersion
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_01/2_Core/10_ATSU.pact ====================
;; AutostakeUsageV5: already deployed and unchanged -- see LIVE_INTERFACES

(module ATSU GOV
    (implements OuronetPolicyV2)
    (implements AutostakeUsageV5)
    (defconst GOV|MD_ATSU                               (keyset-ref-guard (GOV|Demiurgoi)))
    (defconst GOV|SC_ATSU                               (keyset-ref-guard (GOV|AutostakeKey)))
    (defcap GOV ()                                      (compose-capability (GOV|ATSU_ADMIN)))
    (defcap GOV|ATSU_ADMIN ()
        (enforce-one
            "ATSU Autostake Admin not satisfed"
            [
                (enforce-guard GOV|MD_ATSU)
                (enforce-guard GOV|SC_ATSU)
            ]
        )
    )
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|AutostakeKey ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|AutostakeKey)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|ATSU|CALLER ()
        true
    )
    (defcap P|ATSU|REMOTE-GOV ()
        true
    )
    (defcap P|TT ()
        (compose-capability (P|ATSU|REMOTE-GOV))
        (compose-capability (P|ATSU|CALLER))
        (compose-capability (SECURE))
    )
    (defcap P|DT1 ()
        (compose-capability (P|ATSU|REMOTE-GOV))
        (compose-capability (SECURE))
    )
    (defcap P|DT2 ()
        (compose-capability (P|ATSU|REMOTE-GOV))
        (compose-capability (P|ATSU|CALLER))
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        (with-capability (GOV|ATSU_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|ATSU_ADMIN)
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
        (with-capability (GOV|ATSU_ADMIN)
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
        (with-capability (GOV|ATSU_ADMIN)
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
                (ref-P|BRD:module{OuronetPolicyV2} BRD)
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (ref-P|ATS:module{OuronetPolicyV2} ATS)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (mg:guard (create-capability-guard (P|ATSU|CALLER)))
            )
            (ref-P|ATS::P|A_Add
                "ATSU|RemoteAtsGov"
                (create-capability-guard (P|ATSU|REMOTE-GOV))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|ATS::P|A_AddIMP mg)
            (ref-P|TFT::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst ATS|SC_NAME
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|ATS|SC_NAME)
        )
    )
    (defcap SECURE ()
        true
    )
    (defcap ATSU|C>ADMINISTRATIVE-REMOVE-SECONDARY (executor:string ats:string reward-token:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (compose-capability (GOV|ATSU_ADMIN))
            (compose-capability (ATSU|C>X_REMOVE-SECONDARY ats reward-token))
        )
    )
    (defcap ATSU|C>REMOVE-SECONDARY (executor:string ats:string reward-token:string)
        @event
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-ATS::CAP_Owner ats)
            (ref-ATS::UEV_ExecutorIsOwnerKonto executor ats)
            (compose-capability (ATSU|C>X_REMOVE-SECONDARY ats reward-token))
        )
    )
    (defcap ATSU|C>X_REMOVE-SECONDARY (ats:string reward-token:string)
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (rt-position:integer (ref-ATS::URCv_RewardTokenPosition ats reward-token))
            )
            (enforce (> rt-position 0) "Primal RT cannot be removed")
            (ref-ATS::UEV_ParameterLockState ats false)
            (ref-ATS::UEV_ColdRecoveryState ats false)
            (ref-ATS::UEV_HotRecoveryState ats false)
            (ref-ATS::UEV_DirectRecoveryState ats false)
            (compose-capability (P|TT))
        )
    )
    (defcap ATSU|C>WITHDRAW-ROYALTIES (executor:string executee:string ats:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-ATS:module{AutostakeV4} ATS)
                (royalties:[decimal] (ref-ATS::UR_RewardTokenRUR ats 3))
                (sum:decimal (fold (+) 0.0 royalties))
            )
            (ref-DALOS::UEV_EnforceAccountType executee false)
            (ref-ATS::CAP_Owner ats)
            (ref-ATS::UEV_ExecutorIsOwnerKonto executor ats)
            (enforce (!= sum 0.0) (format "No Royalties to withdraw for ATS-Pair {}" [ats]))
            (compose-capability (P|DT2))
        )
    )
    (defcap ATSU|C>KICKSTART (kickstarter:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        @event
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (would-be-index:decimal (ref-U|ATS::UC_KickStartIndex rt-amounts rbt-request-amount))
            )
            (ref-ATS::CAP_Owner ats)
            (enforce (<= would-be-index 100.0) "KickStart index cannot exceed 100.0 via the owner path - use A_KickStart via module governance for a higher ratio")
            (compose-capability (ATSU|C>X_KICKSTART kickstarter ats rt-amounts rbt-request-amount))
        )
    )
    (defcap ATSU|C>ADMINISTRATIVE-KICKSTART (kickstarter:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        @event
        (compose-capability (GOV|ATSU_ADMIN))
        (compose-capability (ATSU|C>X_KICKSTART kickstarter ats rt-amounts rbt-request-amount))
    )
    (defcap ATSU|C>X_KICKSTART (kickstarter:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (index:decimal (ref-ATS::URC_Index ats))
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (l1:integer (length rt-amounts))
                (l2:integer (length rt-lst))
                (would-be-index:decimal (ref-U|ATS::UC_KickStartIndex rt-amounts rbt-request-amount))
            )
            (ref-DALOS::UEV_EnforceAccountType kickstarter false)
            (enforce (= l1 l2) "RT-Amounts list does not correspond with the Number of the ATS-Pair Reward Tokens")
            (enforce (> rbt-request-amount 0.0) "RBT Request Amount must be greater than zero!")
            (enforce (>= would-be-index 0.1) "KickStart index must be at least 0.1")
            (enforce (= index -1.0) "Kickstarting can only be done on ATS-Pairs with -1 Index")
            (compose-capability (P|TT))
        )
    )
    (defun UEV_FuelableIndex (ats:string)
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (enforce
                (>= (ref-ATS::URC_Index ats) 0.1)
                "Fueling requires an ATS-Pair Index of at least 0.1"
            )
        )
    )
    (defcap ATSU|C>FUEL (ats:string reward-token:string)
        @event
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (index:decimal (ref-ATS::URC_Index ats))
            )
            (ref-ATS::UEV_RewardTokenExistance ats reward-token true)
            (UEV_FuelableIndex ats)
            (compose-capability (P|TT))
        )
    )
    (defcap ATSU|C>COIL (ats:string coil-token:string)
        @event
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (h:bool (ref-ATS::UR_Hibernate ats))
            )
            (ref-ATS::UEV_RewardTokenExistance ats coil-token true)
            (enforce (not h) (format "Cannot Coil when {} has Hibernation turned on" [ats]))
            (compose-capability (P|TT))
        )
    )
    (defcap ATSU|C>CURL (ats1:string ats2:string curl-token:string)
        @event
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (h1:bool (ref-ATS::UR_Hibernate ats1))
                (h2:bool (ref-ATS::UR_Hibernate ats2))
            )
            (ref-ATS::UEV_RewardTokenExistance ats1 curl-token true)
            (enforce (and (not h1) (not h2)) (format "Curl requires both {} and {} to have Hibernation set to off" [ats1 ats2]))
            (compose-capability (P|TT))
        )
    )
    (defcap ATSU|C>COLD_RECOVERY (recoverer:string ats:string ra:decimal usable-cold-recovery-position:integer)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-ATS:module{AutostakeV4} ATS)
                (cold-recovery-positions:integer (ref-ATS::UR_ColdRecoveryPositions ats))
            )
            (enforce (<= usable-cold-recovery-position cold-recovery-positions) 
                "Unavailable Positions for Cold Recovery!"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership recoverer)
            (ref-ATS::UEV_ColdRecoveryState ats true)
            (compose-capability (P|TT))
        )
    )
    (defcap ATSU|C>DEPLOY (ats:string acc:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::UEV_EnforceAccountExists acc)
            (compose-capability (ATSU|C>NORMALIZE_LEDGER ats acc))
        )
    )
    (defcap ATSU|C>NORMALIZE_LEDGER (ats:string acc:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-ATS:module{AutostakeV4} ATS)
                (dalos-admin:guard GOV|MD_ATSU)
                (autos-admin:guard GOV|SC_ATSU)
                (acc-g:guard (ref-DALOS::UR_AccountGuard acc))
                (sov:string (ref-DALOS::UR_AccountSovereign acc))
                (sov-g:guard (ref-DALOS::UR_AccountGuard sov))
                (gov-g:guard (ref-DALOS::UR_AccountGovernor acc))
            )
            (ref-ATS::UEV_id ats)
            (enforce-one
                "Invalid permission for normalizing ATS|Ledger Account Operations"
                [
                    (enforce-guard dalos-admin)
                    (enforce-guard autos-admin)
                    (enforce-guard acc-g)
                    (enforce-guard sov-g)
                    (enforce-guard gov-g)
                ]
            )
            (compose-capability (P|ATSU|CALLER))
        )
    )
    (defcap ATSU|C>CULL (culler:string ats:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership culler)
            (compose-capability (ATSU|C>NORMALIZE_LEDGER ats culler))
            (compose-capability (P|TT))
        )
    )
    (defcap ATS|C>HOT_RECOVERY (recoverer:string ats:string ra:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership recoverer)
            (ref-ATS::UEV_HotRecoveryState ats true)
            (enforce
                (ref-ATS::URC_IzPresentHotRBT ats)
                (format "ATS-Pair {} has no Hot-RBT, so Hot Recovery is impossible" [ats])
            )
            (compose-capability (P|TT))
        )
    )
    (defcap ATS|C>RECOVER (recoverer:string id:string nonce:integer)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (iz-rbt:bool (ref-DPOF::URC_IzRBT id))
            )
            (ref-DALOS::UEV_EnforceAccountType recoverer false)
            (enforce iz-rbt "Invalid Hot-RBT")
            (compose-capability (P|TT))
        )
    )
    (defcap ATSU|C>REDEEM (redeemer:string id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (iz-rbt:bool (ref-DPOF::URC_IzRBT id))
            )
            (ref-DALOS::UEV_EnforceAccountType redeemer false)
            (enforce iz-rbt "Invalid Hot-RBT")
            (compose-capability (P|TT))
        )
    )
    (defcap ATS|C>DIRECT_RECOVERY (recoverer:string ats:string ra:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership recoverer)
            (ref-ATS::UEV_DirectRecoveryState ats true)
            (compose-capability (P|TT))
        )
    )
    (defcap ATSU|C>SYPHON (executor:string ats:string syphon-amounts:[decimal])
        @event
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (l0:integer (length syphon-amounts))
                (l1:integer (length rt-lst))
                (syphoning:bool (ref-ATS::UR_Syphoning ats))
                (max-syphon:[decimal] (ref-ATS::URC_MaxSyphon ats))
                (max-syphon-sum:decimal (fold (+) 0.0 max-syphon))
                (input-syphon-sum:decimal (fold (+) 0.0 syphon-amounts))
                (resident-amounts:[decimal] (ref-ATS::UR_RewardTokenRUR ats 1))
                (supply-check:[bool] (zip (lambda (x:decimal y:decimal) (<= x y)) syphon-amounts resident-amounts))
                (tr-nr:integer (length (ref-U|LST::UC_Search supply-check true)))
            )
            (ref-ATS::CAP_Owner ats)
            (ref-ATS::UEV_ExecutorIsOwnerKonto executor ats)
            (enforce syphoning "Syphoning must be turned ON for exec")
            (enforce (= l0 l1) "Invalid Amounts of Syphon Values")
            (enforce (> input-syphon-sum 0.0) "Invalid Syphon Amounts")
            (map
                (lambda
                    (sv:decimal)
                    (enforce (>= sv 0.0) "Unallowed Negative Syphon Values Detected !")
                )
                syphon-amounts
            )
            (enforce (<= input-syphon-sum max-syphon-sum) "Syphon Amounts surpassing pairs Syphon-Index")
            (enforce (= l0 tr-nr) "Invalid syphon amounts surpassing present resident Amounts")
            (compose-capability (P|TT))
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
    (defun URC_MultiCull:object (ats:string acc:string)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-U|DEC:module{OuronetDecimalsV2} U|DEC)
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-ATS:module{AutostakeV4} ATS)
                (zr:object{UtilityAtsV3.Awo} (ref-ATS::UDC_MakeZeroUnstakeObject ats))
                (ng:object{UtilityAtsV3.Awo} (ref-ATS::UDC_MakeNegativeUnstakeObject ats))
                (p0:[object{UtilityAtsV3.Awo}] (ref-ATS::UR_P0 ats acc))
                (p0l:integer (length p0))
                (boolean-lst:[bool]
                    (fold
                        (lambda
                            (acc:[bool] item:object{UtilityAtsV3.Awo})
                            (ref-U|LST::UC_AppL acc (ref-U|ATS::UC_IzCullable item))
                        )
                        []
                        p0
                    )
                )
                (zr-output:[decimal] (make-list (length (ref-ATS::UR_RewardTokens ats)) 0.0))
                (cullables:[integer] (ref-U|LST::UC_Search boolean-lst true))
                (immutables:[integer] (ref-U|LST::UC_Search boolean-lst false))
                (how-many-cullables:integer (length cullables))
            )
            (if (= how-many-cullables 0)
                {"after-cull"           : p0
                ,"to-be-culled"         : []
                ,"culled-values"        : []
                ,"summed-culled-values" : zr-output}
                (let
                    (
                        (after-cull:[object{UtilityAtsV3.Awo}]
                            (if (< how-many-cullables p0l)
                                (fold
                                    (lambda
                                        (acc:[object{UtilityAtsV3.Awo}] idx:integer)
                                        (ref-U|LST::UC_AppL acc (at (at idx immutables) p0))
                                    )
                                    []
                                    (enumerate 0 (- (length immutables) 1))
                                )
                                [zr]
                            )
                        )
                        (to-be-culled:[object{UtilityAtsV3.Awo}]
                            (fold
                                (lambda
                                    (acc:[object{UtilityAtsV3.Awo}] idx:integer)
                                    (ref-U|LST::UC_AppL acc (at (at idx cullables) p0))
                                )
                                []
                                (enumerate 0 (- (length cullables) 1))
                            )
                        )
                        (culled-values:[[decimal]]
                            (fold
                                (lambda
                                    (acc:[[decimal]] idx:integer)
                                    (ref-U|LST::UC_AppL acc (ref-ATS::URC_CullValue ats (at idx to-be-culled)))
                                )
                                []
                                (enumerate 0 (- (length to-be-culled) 1))
                            )
                        )
                        (summed-culled-values:[decimal] (ref-U|DEC::UC_AddHybridArray culled-values))
                    )
                    {"after-cull"           : after-cull
                    ,"to-be-culled"         : to-be-culled
                    ,"culled-values"        : culled-values
                    ,"summed-culled-values" : summed-culled-values}
                )
            )
        )
    )
    (defun URC_SingleCull:[decimal] (ats:string acc:string position:integer)
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (unstake-obj:object{UtilityAtsV3.Awo} (ref-ATS::UR_P1-7 ats acc position))
                (cull-output:[decimal] (ref-ATS::URC_CullValue ats unstake-obj))
            )
            cull-output
        )
    )
    (defun URCi_UnlimitedUncoilCumulator:object{IgnisCollectorV4.OutputCumulator}
        (ats:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (p0:[object{UtilityAtsV3.Awo}] (ref-ATS::UR_P0 ats account))
                (size:decimal (dec (length p0)))
                (smallest:decimal (ref-IGNIS::UC_IgnisLeg "tier-smallest"))
                (price:decimal (* size smallest))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator price account trigger [])
        )
    )
    (defun URCi_WithdrawRoyalties:object{IgnisCollectorV4.OutputCumulator}
        (ats:string target:string)
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (reward-tokens:[string] (ref-ATS::UR_RewardTokenList ats))
                (royalties:[decimal] (ref-ATS::UR_RewardTokenRUR ats 3))
                (nonzero-idx:[integer]
                    (filter
                        (lambda (index:integer) (> (at index royalties) 0.0))
                        (enumerate 0 (- (length reward-tokens) 1))
                    )
                )
            )
            (ref-TFT::URCi_MultiTransferCumulator
                (map (lambda (index:integer) (at index reward-tokens)) nonzero-idx)
                ATS|SC_NAME
                target
                (map (lambda (index:integer) (at index royalties)) nonzero-idx)
            )
        )
    )
    (defun URCi_KickStart:object{IgnisCollectorV4.OutputCumulator}
        (kickstarter:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (rbt-id:string (ref-ATS::UR_ColdRewardBearingToken ats))
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (folded-obj:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (idx:integer)
                            (ref-TFT::URCi_Transfer (at idx rt-lst) kickstarter ATS|SC_NAME (at idx rt-amounts))
                        )
                        (enumerate 0 (- (length rt-lst) 1))
                    )
                )
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators folded-obj [])
                )
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::URCi_Mint rbt-id ATS|SC_NAME false)
                )
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_Transfer rbt-id ATS|SC_NAME kickstarter rbt-request-amount)
                )
                (index:decimal (ref-ATS::URC_Index ats))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [index])
        )
    )
    (defun URCi_Fuel:object{IgnisCollectorV4.OutputCumulator}
        (fueler:string ats:string reward-token:string amount:decimal)
        (UEV_FuelableIndex ats)
        (let
            (
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
            )
            (ref-TFT::URCi_Transfer reward-token fueler ATS|SC_NAME amount)
        )
    )
    (defun URCi_Coil:object{IgnisCollectorV4.OutputCumulator}
        (coiler:string ats:string rt:string amount:decimal)
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (coil-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats rt amount)
                )
                (c-rbt:string (at "rbt-id" coil-data))
                (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_Transfer rt coiler ATS|SC_NAME amount)
                )
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::URCi_Mint c-rbt ATS|SC_NAME false)
                )
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_Transfer c-rbt ATS|SC_NAME coiler c-rbt-amount)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [c-rbt-amount])
        )
    )
    (defun URCi_CoilTo:object{IgnisCollectorV4.OutputCumulator}
        (funder:string recipient:string ats:string rt:string amount:decimal)
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (coil-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats rt amount)
                )
                (c-rbt:string (at "rbt-id" coil-data))
                (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_Transfer rt funder ATS|SC_NAME amount)
                )
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::URCi_Mint c-rbt ATS|SC_NAME false)
                )
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_Transfer c-rbt ATS|SC_NAME recipient c-rbt-amount)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [c-rbt-amount])
        )
    )
    (defun URCi_Curl:object{IgnisCollectorV4.OutputCumulator}
        (curler:string ats1:string ats2:string rt:string amount:decimal)
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (coil1-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats1 rt amount)
                )
                (c-rbt1:string (at "rbt-id" coil1-data))
                (c-rbt1-amount:decimal (at "rbt-amount" coil1-data))
                (coil2-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats2 c-rbt1 c-rbt1-amount)
                )
                (c-rbt2:string (at "rbt-id" coil2-data))
                (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_Transfer rt curler ATS|SC_NAME amount)
                )
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::URCi_Mint c-rbt1 ATS|SC_NAME false)
                )
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::URCi_Mint c-rbt2 ATS|SC_NAME false)
                )
                (ico4:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_Transfer c-rbt2 ATS|SC_NAME curler c-rbt2-amount)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3 ico4] [c-rbt2-amount])
        )
    )
    (defun URCi_ColdRecovery:object{IgnisCollectorV4.OutputCumulator}
        (recoverer:string ats:string ra:decimal)
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-ATS::UEV_ColdRecoveryState ats true)
        )
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (usable-cold-recovery-position:integer (ref-ATS::URC_WhichPosition ats ra recoverer))
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
                (c-rbt-precision:integer (ref-DPTF::UR_Decimals c-rbt))
                (fee-promile:decimal (ref-ATS::URCv_ColdRecoveryFee ats ra usable-cold-recovery-position))
                (c-rbt-fee-split:[decimal] (ref-U|ATS::UC_PromilleSplit fee-promile ra c-rbt-precision))
                (c-rbt-fee:decimal (at 1 c-rbt-fee-split))
                (c-fr:bool (ref-ATS::UR_ColdRecoveryFeeRedirection ats))
                (price:decimal (ref-IGNIS::UC_IgnisPrice "ATS|C_ColdRecovery" "usage"))
                (ico0:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConstructOutputCumulator price ATS|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) [])
                )
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_Transfer c-rbt recoverer ATS|SC_NAME ra)
                )
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::URCi_Burn c-rbt ATS|SC_NAME)
                )
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (if (!= usable-cold-recovery-position -1)
                        EOC
                        (URCi_UnlimitedUncoilCumulator ats recoverer)
                    )
                )
                (ico4:object{IgnisCollectorV4.OutputCumulator}
                    (if (= c-rbt-fee 0.0)
                        EOC
                        (if c-fr
                            EOC
                            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                (map
                                    (lambda (idx:integer)
                                        (ref-DPTF::URCi_Burn (at idx rt-lst) ATS|SC_NAME)
                                    )
                                    (enumerate 0 (- (length rt-lst) 1))
                                )
                                []
                            )
                        )
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico0 ico1 ico2 ico3 ico4] [])
        )
    )
    (defun URCi_Cull:object{IgnisCollectorV4.OutputCumulator}
        (culler:string ats:string)
        (let
            (
                (ref-U|DEC:module{OuronetDecimalsV2} U|DEC)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (c0:[decimal] (at "summed-culled-values" (URC_MultiCull ats culler)))
                (c1:[decimal] (URC_SingleCull ats culler 1))
                (c2:[decimal] (URC_SingleCull ats culler 2))
                (c3:[decimal] (URC_SingleCull ats culler 3))
                (c4:[decimal] (URC_SingleCull ats culler 4))
                (c5:[decimal] (URC_SingleCull ats culler 5))
                (c6:[decimal] (URC_SingleCull ats culler 6))
                (c7:[decimal] (URC_SingleCull ats culler 7))
                (ca:[[decimal]] [c0 c1 c2 c3 c4 c5 c6 c7])
                (cw:[decimal] (ref-U|DEC::UC_AddHybridArray ca))
                (price:decimal (ref-IGNIS::UC_IgnisPrice "ATS|C_Cull" "usage"))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConstructOutputCumulator price ATS|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) [])
                )
                (folded-obj:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (idx:integer)
                            (if (!= (at idx cw) 0.0)
                                (ref-TFT::URCi_Transfer (at idx rt-lst) ATS|SC_NAME culler (at idx cw))
                                EOC
                            )
                        )
                        (enumerate 0 (- (length rt-lst) 1))
                    )
                )
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators folded-obj [])
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2] cw)
        )
    )
    (defun URCi_HotRecovery:object{IgnisCollectorV4.OutputCumulator}
        (recoverer:string ats:string ra:decimal)
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-ATS::UEV_HotRecoveryState ats true)
            (enforce
                (ref-ATS::URC_IzPresentHotRBT ats)
                (format "ATS-Pair {} has no Hot-RBT, so Hot Recovery is impossible" [ats])
            )
        )
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
                (h-rbt:string (ref-ATS::UR_HotRewardBearingToken ats))
                (new-nonce:integer (+ (ref-DPOF::UR_NoncesUsed h-rbt) 1))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        (ref-IGNIS::UC_IgnisPrice "ATS|C_HotRecovery" "usage")
                        ATS|SC_NAME
                        (ref-IGNIS::URC_IsVirtualGasZero)
                        []
                    )
                )
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_Transfer c-rbt recoverer ATS|SC_NAME ra)
                )
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::URCi_Burn c-rbt ATS|SC_NAME)
                )
                (ico4:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPOF::URCi_Mint h-rbt)
                )
                (ico5:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPOF::URCi_MoveCumulator h-rbt [new-nonce] false)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3 ico4 ico5] [])
        )
    )
    (defun URCi_Recover:object{IgnisCollectorV4.OutputCumulator}
        (recoverer:string id:string nonce:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ats:string (ref-DPOF::UR_RewardBearingToken id))
                (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply id nonce))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPOF::URCi_MoveCumulator id [nonce] false)
                )
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPOF::URCi_Burn id)
                )
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::URCi_Mint c-rbt ATS|SC_NAME false)
                )
                (ico4:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_Transfer c-rbt ATS|SC_NAME recoverer nonce-supply)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3 ico4] [])
        )
    )
    (defun URCi_Redeem:object{IgnisCollectorV4.OutputCumulator}
        (redeemer:string id:string nonce:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (precision:integer (ref-DPOF::UR_Decimals id))
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply id nonce))
                (meta-data-chain:[object] (ref-DPOF::UR_NonceMetaData id nonce))
                (birth-date:time (at "mint-time" (at 0 meta-data-chain)))
                (present-time:time (at "block-time" (chain-data)))
                (elapsed-time:decimal (diff-time present-time birth-date))
                (ats:string (ref-DPOF::UR_RewardBearingToken id))
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (h-promile:decimal (ref-ATS::UR_HotRecoveryStartingFeePromile ats))
                (h-decay:integer (ref-ATS::UR_HotRecoveryDecayPeriod ats))
                (h-fr:bool (ref-ATS::UR_HotRecoveryFeeRedirection ats))
                (total-time:decimal (* 86400.0 (dec h-decay)))
                (earned-rbt:decimal
                    (if (>= elapsed-time total-time)
                        nonce-supply
                        (floor (* nonce-supply (/ (- 1000.0 (* h-promile (- 1.0 (/ elapsed-time total-time)))) 1000.0)) precision)
                    )
                )
                (earned-rts:[decimal] (ref-ATS::URCv_RTSplitAmounts ats earned-rbt))
                (total-rts:[decimal] (ref-ATS::URCv_RTSplitAmounts ats nonce-supply))
                (fee-rts:[decimal] (zip (lambda (x:decimal y:decimal) (- x y)) total-rts earned-rts))
                (have-fee-rts:bool (!= (fold (+) 0.0 fee-rts) 0.0))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPOF::URCi_MoveCumulator id [nonce] false)
                )
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPOF::URCi_Burn id)
                )
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_MultiTransferCumulator rt-lst ATS|SC_NAME redeemer earned-rts)
                )
                (folded-obj:[object{IgnisCollectorV4.OutputCumulator}]
                    (if have-fee-rts
                        (map
                            (lambda (idx:integer)
                                (ref-DPTF::URCi_Burn (at idx rt-lst) ATS|SC_NAME)
                            )
                            (enumerate 0 (- (length rt-lst) 1))
                        )
                        [EOC]
                    )
                )
                (ico4:object{IgnisCollectorV4.OutputCumulator}
                    (if (and (not h-fr) (!= earned-rbt nonce-supply))
                        (ref-IGNIS::UDC_ConcatenateOutputCumulators folded-obj [])
                        EOC
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3 ico4] [])
        )
    )
    (defun URCi_DirectRecovery:object{IgnisCollectorV4.OutputCumulator}
        (recoverer:string ats:string ra:decimal)
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-ATS::UEV_DirectRecoveryState ats true)
        )
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
                (fee:decimal (ref-ATS::UR_DirectRecoveryFee ats))
                (c-rbt-remainder:decimal
                    (if (= fee 0.0)
                        ra
                        (at 0 (ref-U|ATS::UC_PromilleSplit fee ra (ref-DPTF::UR_Decimals c-rbt)))
                    )
                )
                (reward-tokens:[string] (ref-ATS::UR_RewardTokenList ats))
                (release-amounts:[decimal] (ref-ATS::URCv_RTSplitAmounts ats c-rbt-remainder))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_Transfer c-rbt recoverer ATS|SC_NAME ra)
                )
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::URCi_Burn c-rbt ATS|SC_NAME)
                )
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_MultiTransferCumulator reward-tokens ATS|SC_NAME recoverer release-amounts)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [])
        )
    )
    (defun URCi_Syphon:object{IgnisCollectorV4.OutputCumulator}
        (syphon-target:string ats:string syphon-amounts:[decimal])
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (folded-obj:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (idx:integer)
                            (if (> (at idx syphon-amounts) 0.0)
                                (ref-TFT::URCi_Transfer (at idx rt-lst) ATS|SC_NAME syphon-target (at idx syphon-amounts))
                                EOC
                            )
                        )
                        (enumerate 0 (- (length rt-lst) 1))
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators folded-obj [])
        )
    )
    (defun URCi_RemoveSecondary:object{IgnisCollectorV4.OutputCumulator}
        (remover:string ats:string reward-token:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (remove-position:integer (at 0 (ref-U|LST::UC_Search rt-lst reward-token)))
                (primal-rt:string (at 0 rt-lst))
                (resident-sum:decimal (at remove-position (ref-ATS::UR_RewardTokenRUR ats 1)))
                (unbound-sum:decimal (at remove-position (ref-ATS::UR_RewardTokenRUR ats 2)))
                (royalty-sum:decimal (at remove-position (ref-ATS::UR_RewardTokenRUR ats 3)))
                (remove-sum:decimal (+ (+ resident-sum unbound-sum) royalty-sum))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-IGNIS::UDC_ConstructOutputCumulator (ref-IGNIS::UC_IgnisPrice "ATS|CC_RemoveSecondary" "ats-secondary") ATS|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) [])
                    (ref-TFT::URCi_Transfer reward-token ATS|SC_NAME remover remove-sum)
                    (ref-TFT::URCi_Transfer primal-rt remover ATS|SC_NAME remove-sum)
                ]
                []
            )
        )
    )
    (defun XI_KickStart:object{IgnisCollectorV4.OutputCumulator}
        (patron:string kickstarter:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        (require-capability (SECURE))
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (rbt-id:string (ref-ATS::UR_ColdRewardBearingToken ats))
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (folded-obj:[object{IgnisCollectorV4.OutputCumulator}]
                    (fold
                        (lambda
                            (acc:[object{IgnisCollectorV4.OutputCumulator}] idx:integer)
                            (do
                                (ref-ATS::XE_UpdateRUR ats (at idx rt-lst) 1 true (at idx rt-amounts))
                                (ref-U|LST::UC_AppL acc
                                    (ref-TFT::C_Transfer patron kickstarter ATS|SC_NAME (at idx rt-lst) (at idx rt-amounts) true)
                                )
                            )
                        )
                        []
                        (enumerate 0 (- (length rt-lst) 1))
                    )
                )
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators folded-obj [])
                )
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::C_Mint patron ATS|SC_NAME rbt-id rbt-request-amount false)
                )
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::C_Transfer patron ATS|SC_NAME kickstarter rbt-id rbt-request-amount true)
                )
                (index:decimal (ref-ATS::URC_Index ats))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [index])
        )
    )
    (defun XI_DeployAccount (ats:string acc:string)
        (require-capability (ATSU|C>DEPLOY ats acc))
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-ATS::XE_SpawnAutostakeAccount ats acc)
            (XI_Normalize ats acc)
        )
    )
    (defun XI_Normalize (ats:string acc:string)
        (require-capability (ATSU|C>NORMALIZE_LEDGER ats acc))
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-ATS:module{AutostakeV4} ATS)
                (p0:[object{UtilityAtsV3.Awo}] (ref-ATS::UR_P0 ats acc))
                (p1:object{UtilityAtsV3.Awo} (ref-ATS::UR_P1-7 ats acc 1))
                (p2:object{UtilityAtsV3.Awo} (ref-ATS::UR_P1-7 ats acc 2))
                (p3:object{UtilityAtsV3.Awo} (ref-ATS::UR_P1-7 ats acc 3))
                (p4:object{UtilityAtsV3.Awo} (ref-ATS::UR_P1-7 ats acc 4))
                (p5:object{UtilityAtsV3.Awo} (ref-ATS::UR_P1-7 ats acc 5))
                (p6:object{UtilityAtsV3.Awo} (ref-ATS::UR_P1-7 ats acc 6))
                (p7:object{UtilityAtsV3.Awo} (ref-ATS::UR_P1-7 ats acc 7))
                (zr:object{UtilityAtsV3.Awo} (ref-ATS::UDC_MakeZeroUnstakeObject ats))
                (ng:object{UtilityAtsV3.Awo} (ref-ATS::UDC_MakeNegativeUnstakeObject ats))
                (positions:integer (ref-ATS::UR_ColdRecoveryPositions ats))
                (elite:bool (ref-ATS::UR_EliteMode ats))
                (major-tier:integer (ref-DALOS::UR_Elite-Tier-Major acc))
                (p0-znn:[object{UtilityAtsV3.Awo}] (if (and (!= p0 [zr]) (!= p0 [ng])) p0 [ng]))
                (p0-znz:[object{UtilityAtsV3.Awo}] (if (and (!= p0 [zr]) (!= p0 [ng])) p0 [zr]))
                (p1-znn:object{UtilityAtsV3.Awo} (if (and (!= p1 zr) (!= p1 ng)) p1 ng))
                (p1-znz:object{UtilityAtsV3.Awo} (if (and (!= p1 zr) (!= p1 ng)) p1 zr))
                (p2-znn:object{UtilityAtsV3.Awo} (if (and (!= p2 zr) (!= p2 ng)) p2 ng))
                (p2-znz:object{UtilityAtsV3.Awo} (if (and (!= p2 zr) (!= p2 ng)) p2 zr))
                (p3-znn:object{UtilityAtsV3.Awo} (if (and (!= p3 zr) (!= p3 ng)) p3 ng))
                (p3-znz:object{UtilityAtsV3.Awo} (if (and (!= p3 zr) (!= p3 ng)) p3 zr))
                (p4-znn:object{UtilityAtsV3.Awo} (if (and (!= p4 zr) (!= p4 ng)) p4 ng))
                (p4-znz:object{UtilityAtsV3.Awo} (if (and (!= p4 zr) (!= p4 ng)) p4 zr))
                (p5-znn:object{UtilityAtsV3.Awo} (if (and (!= p5 zr) (!= p5 ng)) p5 ng))
                (p5-znz:object{UtilityAtsV3.Awo} (if (and (!= p5 zr) (!= p5 ng)) p5 zr))
                (p6-znn:object{UtilityAtsV3.Awo} (if (and (!= p6 zr) (!= p6 ng)) p6 ng))
                (p6-znz:object{UtilityAtsV3.Awo} (if (and (!= p6 zr) (!= p6 ng)) p6 zr))
                (p7-znn:object{UtilityAtsV3.Awo} (if (and (!= p7 zr) (!= p7 ng)) p7 ng))
                (p7-znz:object{UtilityAtsV3.Awo} (if (and (!= p7 zr) (!= p7 ng)) p7 zr))
                (p2-zne:object{UtilityAtsV3.Awo} (if (and (!= p2 zr) (!= p2 ng)) p2 (if (>= major-tier 2) zr ng)))
                (p3-zne:object{UtilityAtsV3.Awo} (if (and (!= p3 zr) (!= p3 ng)) p3 (if (>= major-tier 3) zr ng)))
                (p4-zne:object{UtilityAtsV3.Awo} (if (and (!= p4 zr) (!= p4 ng)) p4 (if (>= major-tier 4) zr ng)))
                (p5-zne:object{UtilityAtsV3.Awo} (if (and (!= p5 zr) (!= p5 ng)) p5 (if (>= major-tier 5) zr ng)))
                (p6-zne:object{UtilityAtsV3.Awo} (if (and (!= p6 zr) (!= p6 ng)) p6 (if (>= major-tier 6) zr ng)))
                (p7-zne:object{UtilityAtsV3.Awo} (if (and (!= p7 zr) (!= p7 ng)) p7 (if (>= major-tier 7) zr ng)))
                (c-pm1:[object{UtilityAtsV3.Awo}] (fold (+) [] [p0-znz [p1-znn] [p2-znn] [p3-znn] [p4-znn] [p5-znn] [p6-znn] [p7-znn]]))
                (c-p1:[object{UtilityAtsV3.Awo}] (fold (+) [] [p0-znn [p1-znz] [p2-znn] [p3-znn] [p4-znn] [p5-znn] [p6-znn] [p7-znn]]))
                (c-p2:[object{UtilityAtsV3.Awo}] (fold (+) [] [p0-znn [p1-znz] [p2-znz] [p3-znn] [p4-znn] [p5-znn] [p6-znn] [p7-znn]]))
                (c-p3:[object{UtilityAtsV3.Awo}] (fold (+) [] [p0-znn [p1-znz] [p2-znz] [p3-znz] [p4-znn] [p5-znn] [p6-znn] [p7-znn]]))
                (c-p4:[object{UtilityAtsV3.Awo}] (fold (+) [] [p0-znn [p1-znz] [p2-znz] [p3-znz] [p4-znz] [p5-znn] [p6-znn] [p7-znn]]))
                (c-p5:[object{UtilityAtsV3.Awo}] (fold (+) [] [p0-znn [p1-znz] [p2-znz] [p3-znz] [p4-znz] [p5-znz] [p6-znn] [p7-znn]]))
                (c-p6:[object{UtilityAtsV3.Awo}] (fold (+) [] [p0-znn [p1-znz] [p2-znz] [p3-znz] [p4-znz] [p5-znz] [p6-znz] [p7-znn]]))
                (c-ne:[object{UtilityAtsV3.Awo}] (fold (+) [] [p0-znn [p1-znz] [p2-znz] [p3-znz] [p4-znz] [p5-znz] [p6-znz] [p7-znz]]))
                (c-el:[object{UtilityAtsV3.Awo}] (fold (+) [] [p0-znn [p1-znz] [p2-zne] [p3-zne] [p4-zne] [p5-zne] [p6-zne] [p7-zne]]))
            )
            (cond
                ((= positions -1) (XI_UUP ats acc c-pm1))
                ((= positions 1) (XI_UUP ats acc c-p1))
                ((= positions 2) (XI_UUP ats acc c-p2))
                ((= positions 3) (XI_UUP ats acc c-p3))
                ((= positions 4) (XI_UUP ats acc c-p4))
                ((= positions 5) (XI_UUP ats acc c-p5))
                ((= positions 6) (XI_UUP ats acc c-p6))
                ((not elite) (XI_UUP ats acc c-ne))
                (elite (XI_UUP ats acc c-el))
                true
            )
        )
    )
    (defun XI_UUP (ats:string acc:string data:[object{UtilityAtsV3.Awo}])
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-ATS::XE_UpP0 ats acc (drop -7 data))
            (ref-ATS::XE_UpP1 ats acc (at 0 (take 1 (take -7 data))))
            (ref-ATS::XE_UpP2 ats acc (at 0 (take 1 (take -6 data))))
            (ref-ATS::XE_UpP3 ats acc (at 0 (take 1 (take -5 data))))
            (ref-ATS::XE_UpP4 ats acc (at 0 (take 1 (take -4 data))))
            (ref-ATS::XE_UpP5 ats acc (at 0 (take 1 (take -3 data))))
            (ref-ATS::XE_UpP6 ats acc (at 0 (take 1 (take -2 data))))
            (ref-ATS::XE_UpP7 ats acc (at 0 (take -1 data)))
        )
    )
    (defun XIv_StoreUnstakeObject (ats:string acc:string position:integer obj:object{UtilityAtsV3.Awo})
        (require-capability (SECURE))
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-ATS:module{AutostakeV4} ATS)
                (p0:[object{UtilityAtsV3.Awo}] (ref-ATS::UR_P0 ats acc))
                (size:integer (length p0))
            )
            (if (= position -1)
                (do
                    (enforce (< size 250) "Unstake Storage limited to 250 Elements. Cull your list to add more !")
                    (if (and
                            (= size 1)
                            (=
                                (at 0 p0)
                                (ref-ATS::UDC_MakeZeroUnstakeObject ats)
                            )
                        )
                        (ref-ATS::XE_UpP0 ats acc [obj])
                        (ref-ATS::XE_UpP0 ats acc (ref-U|LST::UC_AppL p0 obj))
                    )
                )
                (cond
                    ((= position 1) (ref-ATS::XE_UpP1 ats acc obj))
                    ((= position 2) (ref-ATS::XE_UpP2 ats acc obj))
                    ((= position 3) (ref-ATS::XE_UpP3 ats acc obj))
                    ((= position 4) (ref-ATS::XE_UpP4 ats acc obj))
                    ((= position 5) (ref-ATS::XE_UpP5 ats acc obj))
                    ((= position 6) (ref-ATS::XE_UpP6 ats acc obj))
                    ((= position 7) (ref-ATS::XE_UpP7 ats acc obj))
                    true
                )
            )
        )
    )
    (defun XI_MultiCull:[decimal] (ats:string acc:string)
        (require-capability (SECURE))
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (multi-cull-obj:object (URC_MultiCull ats acc))
                (after-cull:[object{UtilityAtsV3.Awo}] (at "after-cull" multi-cull-obj))
                (culled-values:[[decimal]] (at "culled-values" multi-cull-obj))
                (summed-culled-values:[decimal] (at "summed-culled-values" multi-cull-obj))
            )
            (ref-ATS::XE_UpP0 ats acc after-cull)
            summed-culled-values
        )
    )
    (defun XI_SingleCull:[decimal] (ats:string acc:string position:integer)
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (cull-output:[decimal] (URC_SingleCull ats acc position))
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (l:integer (length rt-lst))
                (empty:[decimal] (make-list l 0.0))
                (zr:object{UtilityAtsV3.Awo} (ref-ATS::UDC_MakeZeroUnstakeObject ats))
            )
            (if (!= cull-output empty)
                (XIv_StoreUnstakeObject ats acc position zr)
                true
            )
            cull-output
        )
    )
    (defun XI_RemoveSecondary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string remover:string ats:string reward-token:string)
        (require-capability (SECURE))
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ats-sc:string (ref-ATS::GOV|ATS|SC_NAME))
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (remove-position:integer (at 0 (ref-U|LST::UC_Search rt-lst reward-token)))
                (primal-rt:string (at 0 rt-lst))
                (resident-sum:decimal (at remove-position (ref-ATS::UR_RewardTokenRUR ats 1)))
                (unbound-sum:decimal (at remove-position (ref-ATS::UR_RewardTokenRUR ats 2)))
                (royalty-sum:decimal (at remove-position (ref-ATS::UR_RewardTokenRUR ats 3)))
                (remove-sum:decimal (+ (+ resident-sum unbound-sum) royalty-sum))
                (accounts-with-ats-data:[string] (ref-ATS::URH_ExistingAutostakePairs ats))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        (ref-IGNIS::UC_IgnisPrice "ATS|CC_RemoveSecondary" "ats-secondary")
                        ATS|SC_NAME
                        (ref-IGNIS::URC_IsVirtualGasZero)
                        []
                    )
                )
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::C_Transfer patron ATS|SC_NAME remover reward-token remove-sum true)
                )
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::C_Transfer patron remover ATS|SC_NAME primal-rt remove-sum true)
                )
            )
            (ref-ATS::XE_UpdateRUR ats primal-rt 1 true resident-sum)
            (ref-ATS::XE_UpdateRUR ats primal-rt 2 true unbound-sum)
            (ref-ATS::XE_UpdateRUR ats primal-rt 3 true royalty-sum)
            (map
                (lambda
                    (kontos:string)
                    (ref-ATS::XE_ReshapeUnstakeAccount ats kontos remove-position)
                )
                accounts-with-ats-data
            )
            (ref-ATS::XE_RemoveSecondary ats reward-token)
            (ref-DPTF::XE_UpdateRewardToken ats reward-token false)
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [])
        )
    )
    (defun AA_RemoveSecondary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string ats:string reward-token:string accounts-with-ats-data:[string])
        (P|UEV_IMC)
        (with-capability (ATSU|C>ADMINISTRATIVE-REMOVE-SECONDARY executor ats reward-token)
            (XI_RemoveSecondary patron executor ats reward-token)
        )
    )
    (defun A_KickStart:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        (P|UEV_IMC)
        (with-capability (ATSU|C>ADMINISTRATIVE-KICKSTART executor ats rt-amounts rbt-request-amount)
            (XI_KickStart patron executor ats rt-amounts rbt-request-amount)
        )
    )
    (defun CC_RemoveSecondary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string ats:string reward-token:string)
        (P|UEV_IMC)
        (with-capability (ATSU|C>REMOVE-SECONDARY executor ats reward-token)
            (XI_RemoveSecondary patron executor ats reward-token)
        )
    )
    (defun C_WithdrawRoyalties:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string ats:string)
        (P|UEV_IMC)
        (with-capability (ATSU|C>WITHDRAW-ROYALTIES executor executee ats)
            (let
                (
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (reward-tokens:[string] (ref-ATS::UR_RewardTokenList ats))
                    (royalties:[decimal] (ref-ATS::UR_RewardTokenRUR ats 3))
                    (nonzero-idx:[integer]
                        (filter
                            (lambda (index:integer) (> (at index royalties) 0.0))
                            (enumerate 0 (- (length reward-tokens) 1))
                        )
                    )
                )
                (map
                    (lambda
                        (index:integer)
                        (ref-ATS::XE_UpdateRUR ats (at index reward-tokens) 3 false (at index royalties))
                    )
                    (enumerate 0 (- (length reward-tokens) 1))
                )
                (ref-TFT::C_MultiTransfer
                    patron
                    ATS|SC_NAME
                    executee
                    (map (lambda (index:integer) (at index reward-tokens)) nonzero-idx)
                    (map (lambda (index:integer) (at index royalties)) nonzero-idx)
                    true
                )
            )
        )
    )
    (defun C_KickStart:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        (P|UEV_IMC)
        (with-capability (ATSU|C>KICKSTART executor ats rt-amounts rbt-request-amount)
            (XI_KickStart patron executor ats rt-amounts rbt-request-amount)
        )
    )
    (defun C_Fuel:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string ats:string reward-token:string amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
            )
            (with-capability (ATSU|C>FUEL ats reward-token)
                (ref-ATS::XE_UpdateRUR ats reward-token 1 true amount)
                (ref-TFT::C_Transfer patron executor ATS|SC_NAME reward-token amount true)
            )
        )
    )
    (defun XB_Coil:object{IgnisCollectorV4.OutputCumulator}
        (patron:string funder:string recipient:string ats:string rt:string amount:decimal)
        (P|UEV_IMC)
        (with-capability (ATSU|C>COIL ats rt)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (coil-data:object{AutostakeV4.CoilData} 
                        (ref-ATS::URC_RewardBearingTokenAmounts ats rt amount)
                    )
                    (input-amount:decimal (at "first-input-amount" coil-data))
                    (royalty-fee:decimal (at "royalty-fee" coil-data))
                    (c-rbt:string (at "rbt-id" coil-data))
                    (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                    (ico1:object{IgnisCollectorV4.OutputCumulator}
                        (ref-TFT::C_Transfer patron funder ATS|SC_NAME rt amount true)
                    )
                    (ico2:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DPTF::C_Mint patron ATS|SC_NAME c-rbt c-rbt-amount false)
                    )
                    (ico3:object{IgnisCollectorV4.OutputCumulator}
                        (ref-TFT::C_Transfer patron ATS|SC_NAME recipient c-rbt c-rbt-amount true)
                    )
                )
                (ref-ATS::XE_UpdateRUR ats rt 1 true input-amount)
                (if (!= royalty-fee 0.0)
                    (ref-ATS::XE_UpdateRUR ats rt 3 true royalty-fee)
                    true
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [c-rbt-amount])
            )  
        )
    )
    (defun C_Coil:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string ats:string rt:string amount:decimal)
        (P|UEV_IMC)
        (with-capability (ATSU|C>COIL ats rt)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (coil-data:object{AutostakeV4.CoilData} 
                        (ref-ATS::URC_RewardBearingTokenAmounts ats rt amount)
                    )
                    (input-amount:decimal (at "first-input-amount" coil-data))
                    (royalty-fee:decimal (at "royalty-fee" coil-data))
                    (c-rbt:string (at "rbt-id" coil-data))
                    (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                    (ico1:object{IgnisCollectorV4.OutputCumulator}
                        (ref-TFT::C_Transfer patron executor ATS|SC_NAME rt amount true)
                    )
                    (ico2:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DPTF::C_Mint patron ATS|SC_NAME c-rbt c-rbt-amount false)
                    )
                    (ico3:object{IgnisCollectorV4.OutputCumulator}
                        (ref-TFT::C_Transfer patron ATS|SC_NAME executor c-rbt c-rbt-amount true)
                    )
                )
                (ref-ATS::XE_UpdateRUR ats rt 1 true input-amount)
                (if (!= royalty-fee 0.0)
                    (ref-ATS::XE_UpdateRUR ats rt 3 true royalty-fee)
                    true
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [c-rbt-amount])
            )  
        )
    )
    (defun C_Curl:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string ats1:string ats2:string rt:string amount:decimal)
        (P|UEV_IMC)
        (with-capability (ATSU|C>CURL ats1 ats2 rt)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (coil1-data:object{AutostakeV4.CoilData} 
                        (ref-ATS::URC_RewardBearingTokenAmounts ats1 rt amount)
                    )
                    (input1-amount:decimal (at "first-input-amount" coil1-data))
                    (royalty1-fee:decimal (at "royalty-fee" coil1-data))
                    (c-rbt1:string (at "rbt-id" coil1-data))
                    (c-rbt1-amount:decimal (at "rbt-amount" coil1-data))
                    (coil2-data:object{AutostakeV4.CoilData} 
                        (ref-ATS::URC_RewardBearingTokenAmounts ats2 c-rbt1 c-rbt1-amount)
                    )
                    (input2-amount:decimal (at "first-input-amount" coil2-data))
                    (royalty2-fee:decimal (at "royalty-fee" coil2-data))
                    (c-rbt2:string (at "rbt-id" coil2-data))
                    (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                    (ico1:object{IgnisCollectorV4.OutputCumulator}
                        (ref-TFT::C_Transfer patron executor ATS|SC_NAME rt amount true)
                    )
                    (ico2:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DPTF::C_Mint patron ATS|SC_NAME c-rbt1 c-rbt1-amount false)
                    )
                    (ico3:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DPTF::C_Mint patron ATS|SC_NAME c-rbt2 c-rbt2-amount false)
                    )
                    (ico4:object{IgnisCollectorV4.OutputCumulator}
                        (ref-TFT::C_Transfer patron ATS|SC_NAME executor c-rbt2 c-rbt2-amount true)
                    )
                )
                (ref-ATS::XE_UpdateRUR ats1 rt 1 true input1-amount)
                (ref-ATS::XE_UpdateRUR ats2 c-rbt1 1 true input2-amount)
                (if (!= royalty1-fee 0.0)
                    (ref-ATS::XE_UpdateRUR ats1 rt 3 true royalty1-fee)
                    true
                )
                (if (!= royalty2-fee 0.0)
                    (ref-ATS::XE_UpdateRUR ats2 c-rbt1 3 true royalty2-fee)
                    true
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3 ico4] [c-rbt2-amount])
            )
        )
    )
    (defun C_ColdRecovery:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string ats:string ra:decimal)
        (P|UEV_IMC)
        (with-capability (ATSU|C>DEPLOY ats executor)
            (XI_DeployAccount ats executor)
            (let
                (
                    (ref-ATS:module{AutostakeV4} ATS)
                    (usable-cold-recovery-position:integer (ref-ATS::URC_WhichPosition ats ra executor))
                )
                (enforce (!= usable-cold-recovery-position 0) "Cold Recovery Unavailable! All existing Positions are used!")
                (with-capability (ATSU|C>COLD_RECOVERY executor ats ra usable-cold-recovery-position)
                    (let
                        (
                            (ref-U|LST:module{StringProcessorV2} U|LST)
                            (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                            (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                            (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                            (ref-TFT:module{TrueFungibleTransferV5} TFT)
                            (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                            (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
                            (c-rbt-precision:integer (ref-DPTF::UR_Decimals c-rbt))
                            (fee-promile:decimal (ref-ATS::URCv_ColdRecoveryFee ats ra usable-cold-recovery-position))
                            (c-rbt-fee-split:[decimal] (ref-U|ATS::UC_PromilleSplit fee-promile ra c-rbt-precision))
                            (c-rbt-remainder:decimal (at 0 c-rbt-fee-split))
                            (c-rbt-fee:decimal (at 1 c-rbt-fee-split))
                            (positive-c-fr:[decimal]
                                (ref-ATS::URCv_RTSplitAmounts ats c-rbt-remainder)
                            )
                            (ng-c-fr:[decimal]
                                (ref-ATS::URCv_RTSplitAmounts ats c-rbt-fee)
                            )
                            (price:decimal (ref-IGNIS::UC_IgnisPrice "ATS|C_ColdRecovery" "usage"))
                            (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                            (ico0:object{IgnisCollectorV4.OutputCumulator}
                                (ref-IGNIS::UDC_ConstructOutputCumulator price ATS|SC_NAME trigger [])
                            )
                            (ico1:object{IgnisCollectorV4.OutputCumulator}
                                (ref-TFT::C_Transfer patron executor ATS|SC_NAME c-rbt ra true)
                            )
                            (ico2:object{IgnisCollectorV4.OutputCumulator}
                                (ref-DPTF::C_Burn patron ATS|SC_NAME c-rbt ra)
                            )
                            (c-fr:bool (ref-ATS::UR_ColdRecoveryFeeRedirection ats))
                            (cull-time:time (ref-ATS::URC_CullColdRecoveryTime ats executor))
                            (ico3:object{IgnisCollectorV4.OutputCumulator}
                                (if (!= usable-cold-recovery-position -1)
                                    EOC
                                    (URCi_UnlimitedUncoilCumulator ats executor)
                                )
                            )
                            (ico4:object{IgnisCollectorV4.OutputCumulator}
                                (if (= c-rbt-fee 0.0)
                                    EOC
                                    (if c-fr
                                        EOC
                                        (ref-IGNIS::UDC_ConcatenateOutputCumulators 
                                            (fold
                                                (lambda
                                                    (acc:[object{IgnisCollectorV4.OutputCumulator}] idx:integer)
                                                    (do
                                                        (ref-ATS::XE_UpdateRUR ats (at idx rt-lst) 1 false (at idx ng-c-fr))
                                                        (ref-U|LST::UC_AppL acc 
                                                            (ref-DPTF::C_Burn patron ATS|SC_NAME (at idx rt-lst) (at idx ng-c-fr))
                                                        )
                                                    )
                                                )
                                                []
                                                (enumerate 0 (- (length rt-lst) 1))
                                            )
                                            []
                                        )
                                    )
                                )
                            )
                        )
                        (map
                            (lambda
                                (index:integer)
                                (ref-ATS::XE_UpdateRUR ats (at index rt-lst) 2 true (at index positive-c-fr))
                                (ref-ATS::XE_UpdateRUR ats (at index rt-lst) 1 false (at index positive-c-fr))
                            )
                            (enumerate 0 (- (length rt-lst) 1))
                        )
                        (XIv_StoreUnstakeObject ats executor usable-cold-recovery-position
                            { "reward-tokens"   : positive-c-fr
                            , "cull-time"       : cull-time}
                        )
                        (XI_Normalize ats executor)
                        (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico0 ico1 ico2 ico3 ico4] [])
                    )
                )
            )
        )
    )
    (defun C_Cull:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string ats:string)
        (P|UEV_IMC)
        (with-capability (ATSU|C>CULL executor ats)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (ref-U|DEC:module{OuronetDecimalsV2} U|DEC)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                    (c0:[decimal] (XI_MultiCull ats executor))
                    (c1:[decimal] (XI_SingleCull ats executor 1))
                    (c2:[decimal] (XI_SingleCull ats executor 2))
                    (c3:[decimal] (XI_SingleCull ats executor 3))
                    (c4:[decimal] (XI_SingleCull ats executor 4))
                    (c5:[decimal] (XI_SingleCull ats executor 5))
                    (c6:[decimal] (XI_SingleCull ats executor 6))
                    (c7:[decimal] (XI_SingleCull ats executor 7))
                    (ca:[[decimal]] [c0 c1 c2 c3 c4 c5 c6 c7])
                    (cw:[decimal] (ref-U|DEC::UC_AddHybridArray ca))
                    (price:decimal (ref-IGNIS::UC_IgnisPrice "ATS|C_Cull" "usage"))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    (ico1:object{IgnisCollectorV4.OutputCumulator}
                        (ref-IGNIS::UDC_ConstructOutputCumulator price ATS|SC_NAME trigger [])
                    )
                    (folded-obj:[object{IgnisCollectorV4.OutputCumulator}]
                        (fold
                            (lambda
                                (acc:[object{IgnisCollectorV4.OutputCumulator}] idx:integer)
                                (ref-U|LST::UC_AppL acc
                                    (if (!= (at idx cw) 0.0)
                                        (do
                                            (ref-ATS::XE_UpdateRUR ats (at idx rt-lst) 2 false (at idx cw))
                                            (ref-TFT::C_Transfer patron ATS|SC_NAME executor (at idx rt-lst) (at idx cw) true)
                                        )
                                        EOC
                                    )
                                )
                            )
                            []
                            (enumerate 0 (- (length rt-lst) 1))
                        )
                    )
                    (ico2:object{IgnisCollectorV4.OutputCumulator}
                        (ref-IGNIS::UDC_ConcatenateOutputCumulators folded-obj [])
                    )
                )
                (XI_Normalize ats executor)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2] cw)
            )
        )
    )
    (defun C_HotRecovery:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string ats:string ra:decimal)
        (P|UEV_IMC)
        (with-capability (ATS|C>HOT_RECOVERY executor ats ra)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
                (h-rbt:string (ref-ATS::UR_HotRewardBearingToken ats))
                (present-time:time (at "block-time" (chain-data)))
                (meta-data-obj:object{AutostakeV4.ATS|Hot} {"mint-time" : present-time})
                (new-nonce:integer (+ (ref-DPOF::UR_NoncesUsed h-rbt) 1))
            )
                (let
                    (
                        (ico1:object{IgnisCollectorV4.OutputCumulator}
                            (ref-IGNIS::UDC_ConstructOutputCumulator 
                                (ref-IGNIS::UC_IgnisPrice "ATS|C_HotRecovery" "usage")
                                ATS|SC_NAME
                                (ref-IGNIS::URC_IsVirtualGasZero)
                                []
                            )
                        )
                        (ico2:object{IgnisCollectorV4.OutputCumulator}
                            (ref-TFT::C_Transfer patron executor ATS|SC_NAME c-rbt ra true)
                        )
                        (ico3:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPTF::C_Burn patron ATS|SC_NAME c-rbt ra)
                        )
                        (ico4:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPOF::C_Mint patron ATS|SC_NAME h-rbt ra [meta-data-obj])
                        )
                        (ico5:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPOF::C_Transfer patron ATS|SC_NAME executor h-rbt [new-nonce] true)
                        )
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3 ico4 ico5] [])
                )
        )
        )
    )
    (defun C_Recover:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string nonce:integer)
        (P|UEV_IMC)
        (with-capability (ATS|C>RECOVER executor id nonce)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ats:string (ref-DPOF::UR_RewardBearingToken id))
                (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply id nonce))
            )
                (let
                    (
                        (ico1:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPOF::C_Transfer patron executor ATS|SC_NAME id [nonce] true)
                        )
                        (ico2:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPOF::C_Burn patron ATS|SC_NAME id nonce nonce-supply)
                        )
                        (ico3:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPTF::C_Mint patron ATS|SC_NAME c-rbt nonce-supply false)
                        )
                        (ico4:object{IgnisCollectorV4.OutputCumulator}
                            (ref-TFT::C_Transfer patron ATS|SC_NAME executor c-rbt nonce-supply true)
                        )
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3 ico4] [])
                )
            )
        )
    )
    (defun C_Redeem:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string nonce:integer)
        (P|UEV_IMC)
        (with-capability (ATSU|C>REDEEM executor id)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (precision:integer (ref-DPOF::UR_Decimals id))
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply id nonce))
                (meta-data-chain:[object] (ref-DPOF::UR_NonceMetaData id nonce))
                (birth-date:time (at "mint-time" (at 0 meta-data-chain)))
                (present-time:time (at "block-time" (chain-data)))
                (elapsed-time:decimal (diff-time present-time birth-date))
                (ats:string (ref-DPOF::UR_RewardBearingToken id))
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (h-promile:decimal (ref-ATS::UR_HotRecoveryStartingFeePromile ats))
                (h-decay:integer (ref-ATS::UR_HotRecoveryDecayPeriod ats))
                (h-fr:bool (ref-ATS::UR_HotRecoveryFeeRedirection ats))
                (total-time:decimal (* 86400.0 (dec h-decay)))
                (end-time:time (add-time birth-date (hours (* 24 h-decay))))
                (earned-rbt:decimal
                    (if (>= elapsed-time total-time)
                        nonce-supply
                        (floor (* nonce-supply (/ (- 1000.0 (* h-promile (- 1.0 (/ elapsed-time total-time)))) 1000.0)) precision)
                    )
                )
                (total-rts:[decimal] (ref-ATS::URCv_RTSplitAmounts ats nonce-supply))
                (earned-rts:[decimal] (ref-ATS::URCv_RTSplitAmounts ats earned-rbt))
                (fee-rts:[decimal] (zip (lambda (x:decimal y:decimal) (- x y)) total-rts earned-rts))
                (are-fee-rts:decimal (fold (+) 0.0 fee-rts))
                (have-fee-rts:bool (!= are-fee-rts 0.0))
            )
                (let
                    (
                        (ico1:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPOF::C_Transfer patron executor ATS|SC_NAME id [nonce] true)
                        )
                        (ico2:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPOF::C_Burn patron ATS|SC_NAME id nonce nonce-supply)
                        )
                        (ico3:object{IgnisCollectorV4.OutputCumulator}
                            (ref-TFT::C_MultiTransfer patron ATS|SC_NAME executor rt-lst earned-rts true)
                        )
                        (folded-obj:[object{IgnisCollectorV4.OutputCumulator}]
                            (if have-fee-rts
                                (fold
                                    (lambda
                                        (acc:[object{IgnisCollectorV4.OutputCumulator}] idx:integer)
                                        (do
                                            (ref-ATS::XE_UpdateRUR ats (at idx rt-lst) 1 false (at idx fee-rts))
                                            (ref-U|LST::UC_AppL acc
                                                (ref-DPTF::C_Burn patron ATS|SC_NAME (at idx rt-lst) (at idx fee-rts))
                                            )
                                        )
                                    )
                                    []
                                    (enumerate 0 (- (length rt-lst) 1))
                                )
                                [EOC]
                            )
                        )
                        (ico4:object{IgnisCollectorV4.OutputCumulator}
                            (if (and (not h-fr) (!= earned-rbt nonce-supply))
                                (ref-IGNIS::UDC_ConcatenateOutputCumulators folded-obj [])
                                EOC
                            )
                        )
                    )
                    (map
                        (lambda
                            (idx:integer)
                            (ref-ATS::XE_UpdateRUR ats (at idx rt-lst) 1 false (at idx earned-rts))
                        )
                        (enumerate 0 (- (length rt-lst) 1))
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3 ico4] [])
                )
            )
        )
    )
    (defun C_DirectRecovery:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string ats:string ra:decimal)
        (P|UEV_IMC)
        (with-capability (ATS|C>DIRECT_RECOVERY executor ats ra)
            (let
                (
                    (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                    (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
                    (fee:decimal (ref-ATS::UR_DirectRecoveryFee ats))
                    (c-rbt-remainder:decimal
                        (if (= fee 0.0)
                            ra
                            (at 0 (ref-U|ATS::UC_PromilleSplit fee ra (ref-DPTF::UR_Decimals c-rbt)))
                        )
                    )
                    (reward-tokens:[string] (ref-ATS::UR_RewardTokenList ats))
                    (release-amounts:[decimal] (ref-ATS::URCv_RTSplitAmounts ats c-rbt-remainder))
                )
                (map
                    (lambda
                        (index:integer)
                        (ref-ATS::XE_UpdateRUR ats (at index rt-lst) 1 false (at index release-amounts))
                    )
                    (enumerate 0 (- (length reward-tokens) 1))
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators 
                    [
                        (ref-TFT::C_Transfer patron executor ATS|SC_NAME c-rbt ra true)
                        (ref-DPTF::C_Burn patron ATS|SC_NAME c-rbt ra)
                        (ref-TFT::C_MultiTransfer patron ATS|SC_NAME executor reward-tokens release-amounts true)
                    ] 
                    []
                )
            )
        )
    )
    (defun C_Syphon:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string ats:string syphon-amounts:[decimal])
        (P|UEV_IMC)
        (with-capability (ATSU|C>SYPHON executor ats syphon-amounts)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                    (folded-obj:[object{IgnisCollectorV4.OutputCumulator}]
                        (fold
                            (lambda
                                (acc:[object{IgnisCollectorV4.OutputCumulator}] idx:integer)
                                (ref-U|LST::UC_AppL acc
                                    (if (> (at idx syphon-amounts) 0.0)
                                        (do
                                            (ref-ATS::XE_UpdateRUR ats (at idx rt-lst) 1 false (at idx syphon-amounts))
                                            (ref-TFT::C_Transfer patron ATS|SC_NAME executee (at idx rt-lst) (at idx syphon-amounts) true)
                                        )
                                        EOC
                                    )
                                )
                            )
                            []
                            (enumerate 0 (- (length rt-lst) 1))
                        )
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators folded-obj [])
            )
        )
    )
)


;; --- tables for 10_ATSU.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_01/2_Core/11_VST.pact =====================
;; VestingV5: already deployed and unchanged -- see LIVE_INTERFACES

(module VST GOV
    (implements OuronetPolicyV2)
    (implements VestingV5)
    (defconst GOV|MD_VST                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defconst GOV|SC_VST                                (keyset-ref-guard VST|SC_KEY))
    (defcap GOV ()                                      (compose-capability (GOV|VESTING_ADMIN)))
    (defcap GOV|VESTING_ADMIN ()
        (enforce-one
            "VESTING Admin not satisfed"
            [
                (enforce-guard GOV|MD_VST)
                (enforce-guard GOV|SC_VST)
            ]
        )
    )
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|VestingKey ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|VestingKey)
        )
    )
    (defun GOV|VST|SC_NAME ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|VST|SC_NAME)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|VST|REMOTE-GOV ()
        true
    )
    (defcap P|VST|CALLER ()
        true
    )
    (defcap P|TT ()
        (compose-capability (VST|GOV))
        (compose-capability (P|VST|CALLER))
        (compose-capability (SECURE))
        (compose-capability (P|VST|REMOTE-GOV))
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        (with-capability (GOV|VESTING_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|VESTING_ADMIN)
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
        (with-capability (GOV|VESTING_ADMIN)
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
        (with-capability (GOV|VESTING_ADMIN)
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
                (ref-P|BRD:module{OuronetPolicyV2} BRD)
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (ref-P|ATS:module{OuronetPolicyV2} ATS)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|VST|CALLER)))
            )
            (ref-P|ATS::P|A_Add
                "VST|RemoteAtsGov"
                (create-capability-guard (P|VST|REMOTE-GOV))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|ATS::P|A_AddIMP mg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )
    (defconst VST|SC_KEY                                (GOV|VestingKey))
    (defconst VST|SC_NAME                               (GOV|VST|SC_NAME))
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst ATS|SC_NAME
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|ATS|SC_NAME)
        )
    )
    (defcap VST|GOV ()
        true
    )
    (defcap SECURE ()
        true
    )
    (defcap VST|C>FROZEN-LINK (executor:string dptf:string)
        @event
        (compose-capability (VST|C>LINK executor dptf))
    )
    (defcap VST|C>BLESSED-LINK (executor:string dptf:string)
        @event
        (compose-capability (VST|C>LINK executor dptf))
    )
    (defcap VST|C>BLESS (executor:string bless-output:string dptf:string amount:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (ref-DALOS::UEV_EnforceAccountType bless-output false)
            (ref-DPTF::UEV_Blessing dptf true)
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>FREEZE (executor:string freeze-output:string dptf:string amount:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (ref-DALOS::UEV_EnforceAccountType freeze-output false)
            (ref-DPTF::UEV_Frozen dptf true)
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>RESERVATION-LINK (executor:string dptf:string)
        @event
        (compose-capability (VST|C>LINK executor dptf))
    )
    (defcap VST|C>RESERVE (executor:string dptf:string amount:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (iz-reservation:bool (ref-DPTF::UR_IzReservationOpen dptf))
            )
            (ref-DALOS::UEV_EnforceAccountType executor false)
            (ref-DPTF::UEV_Reserved dptf true)
            (enforce iz-reservation (format "Reservation is not opened for Token {}" [dptf]))
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>UNRESERVE (executor:string r-dptf:string amount:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (dptf:string (ref-DPTF::UR_Reservation r-dptf))
            )
            (ref-DALOS::UEV_EnforceAccountType executor true)
            (ref-DPTF::CAP_Owner dptf)
            (ref-DPTF::UEV_Reserved r-dptf true)
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>VESTING-LINK (executor:string dptf:string)
        @event
        (compose-capability (VST|C>LINK executor dptf))
    )
    (defcap VST|C>VEST (executor:string target-account:string dptf:string amount:decimal offset:integer duration:integer milestones:integer)
        @event
        (let
            (
                (ref-U|VST:module{UtilityVstV3} U|VST)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (ref-U|VST::UEV_MilestoneWithTime offset duration milestones 788400000)
            (ref-DALOS::UEV_EnforceAccountType executor false)
            (ref-DALOS::UEV_EnforceAccountType target-account false)
            (ref-DPTF::CAP_Owner dptf)
            (ref-DPTF::UEV_Vesting dptf true)
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>CULL (executor:string dpof:string nonce:integer culled-amount:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (enforce (> culled-amount 0.0) (format "Nonce {} cant be culled" [nonce]))
            (ref-DALOS::UEV_EnforceAccountType executor false)
            (ref-DPOF::UEV_Vesting dpof true)
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>SLEEPING-LINK (executor:string dptf:string)
        @event
        (compose-capability (VST|C>LINK executor dptf))
    )
    (defcap VST|C>SLEEP (executor:string target-account:string dptf:string amount:decimal duration:integer)
        @event
        (let
            (
                (ref-U|VST:module{UtilityVstV3} U|VST)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (ref-U|VST::UEV_MilestoneWithTime 0 duration 1 788400000)
            (ref-DALOS::UEV_EnforceAccountType target-account false)
            (ref-DPTF::UEV_Sleeping dptf true)
            (compose-capability (P|TT))
        )
    )
    (defcap VST|XE>UNSLEEP
        (holder:string dpof:string nonce:integer recipient:string
         nonce-supply:decimal culled-amount:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (dptf:string (ref-DPOF::UR_Sleeping dpof))
            )
            (ref-DPTF::UEV_Sleeping dptf true)
            (ref-DALOS::UEV_EnforceAccountExists recipient)
            (ref-DALOS::UEV_EnforceAccountType recipient false)
            (enforce
                (> nonce-supply 0.0)
                (format "{} Nonce {} is empty or retired" [dpof nonce])
            )
            (enforce
                (= nonce-supply culled-amount)
                (format "{} Nonce {} cannot be unsleeped yet" [dpof nonce])
            )
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>UNSLEEP (executor:string dpof:string nonce:integer nonce-supply:decimal culled-amount:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (dptf:string (ref-DPOF::UR_Sleeping dpof))
            )
            (ref-DALOS::UEV_EnforceAccountType executor false)
            (ref-DPTF::UEV_Sleeping dptf true)
            (enforce 
                (= nonce-supply culled-amount) 
                (format "{} Nonce {} cannot be unsleeped yet" [dpof nonce])
            )
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>MERGE (executor:string dpof:string nonces:[integer])
        @event
        (enforce (= (take 2 dpof) "Z|") "Merge requires a Sleeping DPOF")
        (UEV_NoncesForMerging nonces)
        (compose-capability (VST|X>MERGE executor dpof))
    )
    (defcap VST|C>SLUMBER (executor:string dpof:string nonces:[integer])
        @event
        (enforce (= (take 2 dpof) "H|") "Slumber requires a Hibernating DPOF")
        (UEV_NoncesForMerging nonces)
        (compose-capability (VST|X>MERGE executor dpof))
    )
    (defcap VST|X>MERGE (merger:string dpof:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership merger)
            (ref-DALOS::UEV_EnforceAccountType merger false)
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>HIBERNATE (executor:string target-account:string dptf:string amount:decimal dayz:integer)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (ref-DALOS::UEV_EnforceAccountType target-account false)
            (ref-DPTF::UEV_Hibernation dptf true)
            (enforce
                (and (>= dayz 1) (<= dayz 36500))
                "Between 1 Day and 100 years is allowed for Hibernation"
            )
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>AWAKE (executor:string dpof:string nonce:integer)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (ref-DALOS::UEV_EnforceAccountType executor false)
            (ref-DPOF::UEV_Hibernation dpof true)
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>REPURPOSE-FROZEN-TF (executor:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        @event
        (compose-capability (VST|C>REPURPOSE-TRUE-FUNGIBLE executor dptf-to-repurpose repurpose-from repurpose-to 1))
    )
    (defcap VST|C>REPURPOSE-RESERVED-TF (executor:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        @event
        (compose-capability (VST|C>REPURPOSE-TRUE-FUNGIBLE executor dptf-to-repurpose repurpose-from repurpose-to 2))
    )
    (defcap VST|C>REPURPOSE-BLESSED-TF (executor:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        @event
        (compose-capability (VST|C>REPURPOSE-TRUE-FUNGIBLE executor dptf-to-repurpose repurpose-from repurpose-to 3))
    )
    (defcap VST|C>REPURPOSE-VESTING-MF (executor:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        @event
        (compose-capability (VST|C>REPURPOSE-ORTO-FUNGIBLE executor dpof-to-repurpose [nonce] repurpose-from repurpose-to 1))
    )
    (defcap VST|C>REPURPOSE-SLEEPING-MF (executor:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        @event
        (compose-capability (VST|C>REPURPOSE-ORTO-FUNGIBLE executor dpof-to-repurpose [nonce] repurpose-from repurpose-to 2))
    )
    (defcap VST|C>REPURPOSE-HIBERNATING-MF (executor:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        @event
        (compose-capability (VST|C>REPURPOSE-ORTO-FUNGIBLE executor dpof-to-repurpose [nonce] repurpose-from repurpose-to 3))
    )
    (defcap VST|C>REPURPOSE-MERGE (executor:string dpof-to-repurpose:string nonces:[integer] repurpose-from:string repurpose-to:string)
        @event
        (UEV_NoncesForMerging nonces)
        (compose-capability (VST|C>REPURPOSE-ORTO-FUNGIBLE executor dpof-to-repurpose nonces repurpose-from repurpose-to 2))
    )
    (defcap VST|C>REPURPOSE-SLUMBER (executor:string dpof-to-repurpose:string nonces:[integer] repurpose-from:string repurpose-to:string)
        @event
        (UEV_NoncesForMerging nonces)
        (compose-capability (VST|C>REPURPOSE-ORTO-FUNGIBLE executor dpof-to-repurpose nonces repurpose-from repurpose-to 3))
    )
    (defcap VST|C>REPURPOSE-TRUE-FUNGIBLE (executor:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string fr-tag:integer)
        (enforce (contains fr-tag [1 2 3]) "Invalid Frozen|Reserve|Bless Tag")
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (dptf:string
                    (cond
                        ((= fr-tag 1) (ref-DPTF::UR_Frozen dptf-to-repurpose))
                        ((= fr-tag 2) (ref-DPTF::UR_Reservation dptf-to-repurpose))
                        ((= fr-tag 3) (ref-DPTF::UR_Blessing dptf-to-repurpose))
                        BAR
                    )
                )
            )
            (ref-DALOS::UEV_SenderWithReceiver repurpose-from repurpose-to)
            (ref-DALOS::UEV_EnforceAccountType repurpose-to false)
            (ref-DPTF::CAP_Owner dptf)
            (ref-DPTF::UEV_ExecutorIsKonto executor dptf)
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>REPURPOSE-ORTO-FUNGIBLE (executor:string dpof-to-repurpose:string nonces:[integer] repurpose-from:string repurpose-to:string vzh-tag:integer)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (ref-DPOF::UEV_NoncesToAccount dpof-to-repurpose repurpose-from nonces)
            (compose-capability (VST|X>REPURPOSE-ORTO-FUNGIBLE executor dpof-to-repurpose repurpose-from repurpose-to vzh-tag))
        )
    )
    (defcap VST|X>REPURPOSE-ORTO-FUNGIBLE (executor:string dpof-to-repurpose:string repurpose-from:string repurpose-to:string vzh-tag:integer)
        (enforce (contains vzh-tag [1 2 3]) "Invalid Vesting|Sleeping|Hibernation Tag")
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (dptf:string
                    (cond
                        ((= vzh-tag 1) (ref-DPOF::UR_Vesting dpof-to-repurpose))
                        ((= vzh-tag 2) (ref-DPOF::UR_Sleeping dpof-to-repurpose))
                        ((= vzh-tag 3) (ref-DPOF::UR_Hibernation dpof-to-repurpose))
                        BAR
                    )
                )
            )
            (ref-DALOS::UEV_SenderWithReceiver repurpose-from repurpose-to)
            (ref-DALOS::UEV_EnforceAccountType repurpose-to false)
            (ref-DPTF::CAP_Owner dptf)
            (ref-DPTF::UEV_ExecutorIsKonto executor dptf)
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>TOGGLE-FROZEN-TF-TR (executor:string s-dptf:string target:string)
        @event
        (compose-capability (VST|X>TOGGLE-SPECIAL-TF-TR executor s-dptf target))
    )
    (defcap VST|C>TOGGLE-RESERVED-TF-TR (executor:string s-dptf:string target:string)
        @event
        (compose-capability (VST|X>TOGGLE-SPECIAL-TF-TR executor s-dptf target))
    )
    (defcap VST|X>TOGGLE-SPECIAL-TF-TR (executor:string s-dptf:string target:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (ref-DPTF::UEV_ParentOwnership s-dptf)
            (ref-DPTF::UEV_ExecutorIsParentKonto executor s-dptf)
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>TOGGLE-SLEEPING-OF-TR (executor:string s-dpof:string target:string)
        @event
        (compose-capability (VST|X>TOGGLE-SPECIAL-OF-TR executor s-dpof target))
    )
    (defcap VST|C>TOGGLE-HIBERNATING-OF-TR (executor:string s-dpof:string target:string)
        @event
        (compose-capability (VST|X>TOGGLE-SPECIAL-OF-TR executor s-dpof target))
    )
    (defcap VST|X>TOGGLE-SPECIAL-OF-TR (executor:string s-dpof:string target:string)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (fourth:string (drop 3 (take 4 s-dpof)))
            )
            (if (= fourth BAR)
                (do
                    (ref-DPTF::CAP_Owner (ref-DPOF::UR_Sleeping s-dpof))
                    (ref-DPTF::UEV_ExecutorIsKonto executor (ref-DPOF::UR_Sleeping s-dpof))
                )
                (do
                    (ref-DPOF::UEV_ParentOwnership s-dpof)
                    (ref-DPOF::UEV_ExecutorIsParentKonto executor s-dpof)
                )
            )
            (compose-capability (P|TT))
        )
    )
    (defcap VST|C>LINK (executor:string dptf:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (ref-DPTF::CAP_Owner dptf)
            (ref-DPTF::UEV_ExecutorIsKonto executor dptf)
        )
        (compose-capability (P|TT))
    )
    (defcap ATSU|C>CONSTRICT (ats:string coil-token:string)
        @event
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (h:bool (ref-ATS::UR_Hibernate ats))
            )
            (ref-ATS::UEV_RewardTokenExistance ats coil-token true)
            (enforce h (format "Cannot Constrict when {} has Hibernation turned off" [ats]))
            (compose-capability (P|TT))
        )
    )
    (defcap ATSU|C>BRUMATE (ats1:string ats2:string curl-token:string)
        @event
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
                (h1:bool (ref-ATS::UR_Hibernate ats1))
                (h2:bool (ref-ATS::UR_Hibernate ats2))
            )
            (ref-ATS::UEV_RewardTokenExistance ats1 curl-token true)
            (enforce (and (not h1) h2)
                (format "Brumate requires hibernation for {} set to off and for {} set to ON"
                    [ats1 ats2]))
            (compose-capability (P|TT))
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
    (defun UDC_ComposeVestingMetaData:[object{VestingV5.VST|MetaDataSchema}]
        (dptf:string amount:decimal offset:integer duration:integer milestones:integer)
        (let
            (
                (ref-U|VST:module{UtilityVstV3} U|VST)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (amount-lst:[decimal] (ref-U|VST::UCv_SplitBalanceForVesting (ref-DPTF::UR_Decimals dptf) amount milestones))
                (date-lst:[time] (ref-U|VST::UC_MakeVestingDateList offset duration milestones))
                (meta-data-chain:[object{VestingV5.VST|MetaDataSchema}] (zip (lambda (x:decimal y:time) { "release-amount": x, "release-date": y }) amount-lst date-lst))
            )
            (ref-DPTF::UEV_Amount dptf amount)
            meta-data-chain
        )
    )
    (defun UC_MergeAll:[decimal] (balances:[decimal] seconds-to-unsleep:[decimal])
        (let
            (
                (sum:decimal (fold (+) 0.0 balances))
                (wake-numerator-denominator:[decimal]
                    (fold
                        (lambda
                            (acc:[decimal] idx:integer)
                            (let
                                (
                                    (wake:decimal (at 0 acc))
                                    (numerator:decimal (at 1 acc))
                                    (denominator:decimal (at 2 acc))
                                    (balance:decimal (at idx balances))
                                    (stu:decimal (at idx seconds-to-unsleep))
                                    (new-wake:decimal
                                        (if (<= stu 0.0)
                                            (+ wake balance)
                                            wake
                                        )
                                    )
                                    (new-numerator:decimal
                                        (if (> stu 0.0)
                                            (floor (+ numerator (* balance stu)) 24)
                                            numerator
                                        )
                                    )
                                    (new-denominator:decimal
                                        (if (>= stu 0.0)
                                            (+ denominator balance)
                                            denominator
                                        )
                                    )
                                )
                                [new-wake new-numerator new-denominator]
                            )
                        )
                        [0.0 0.0 0.0]
                        (enumerate 0 (- (length balances) 1))
                    )
                )
            )
            [
                (at 0 wake-numerator-denominator)
                (- sum (at 0 wake-numerator-denominator))
                (if (!= (at 2 wake-numerator-denominator) 0.0)
                    (floor (/ (at 1 wake-numerator-denominator) (at 2 wake-numerator-denominator)) 0)
                    0.0
                )
            ]
        )
    )
    (defun URC_CullMetaDataAmountWithObject:list (id:string nonce:integer)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (meta-data-chain:[object{VestingV5.VST|MetaDataSchema}] 
                    (ref-DPOF::UR_NonceMetaData id nonce)
                )
            )
            (fold
                (lambda
                    (acc:list item:object{VestingV5.VST|MetaDataSchema})
                    (let
                        (
                            (balance:decimal (at "release-amount" item))
                            (date:time (at "release-date" item))
                            (present-time:time (at "block-time" (chain-data)))
                            (t:decimal (diff-time present-time date))
                            (current-acc-amount:decimal (at 0 acc))
                            (current-acc-obj:list (at 1 acc))
                            (amount
                                (if (>= t 0.0)
                                    (+ current-acc-amount balance)
                                    current-acc-amount
                                )
                            )
                            (md-obj
                                (if (< t 0.0)
                                    (ref-U|LST::UC_AppL current-acc-obj item)
                                    current-acc-obj
                                )
                            )
                        )
                        [amount md-obj]
                    )
                )
                [0.0 []]
                meta-data-chain
            )
        )
    )
    (defun URC_HibernationFeePromile:decimal (dpof:string nonce:integer)
        (let*
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (meta-data-chain:[object] (ref-DPOF::UR_NonceMetaData dpof nonce))
                (mint-time:time (at "mint-time" (at 0 meta-data-chain)))
                (release-time:time (at "release-date" (at 0 meta-data-chain)))
                (hibernating-period:decimal (diff-time release-time mint-time))
                (elapsed-time:decimal (diff-time (at "block-time" (chain-data)) mint-time))
            )
            (if (>= elapsed-time hibernating-period)
                0.0
                (floor (- 800.0 (* 800.0 (/ elapsed-time hibernating-period))) 4)
            )
        )
    )
    (defun URC_SecondsToUnlock:[decimal] (id:string nonces:[integer])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (meta-data-array (ref-DPOF::UR_NoncesMetaDatas id nonces))
                (present-time:time (at "block-time" (chain-data)))
            )
            (fold
                (lambda
                    (acc:[decimal] idx:integer)
                    (ref-U|LST::UC_AppL
                        acc
                        (diff-time 
                            (at "release-date" (at 0 (take -1 (at idx meta-data-array)))) 
                            present-time
                        )
                    )
                )
                []
                (enumerate 0 (- (length meta-data-array) 1))
            )
        )
    )
    (defun URC_SpecialLegIssuerRestricted:bool (s-dpof:string)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (let
                (
                    (bar:string (ref-U|CT::CT_BAR))
                )
                (> (length
                       (filter
                           (lambda (a:string) (and (!= a bar) (!= a VST|SC_NAME)))
                           (ref-DPOF::UR_Verum5 s-dpof)))
                   0)
            )
        )
    )
    (defun URC_SpecialTransferRoleKonto:string (s-token:string)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (son:bool (contains (take 2 s-token) ["Z|" "H|"]))
                (fourth:string (drop 3 (take 4 s-token)))
            )
            (if (and son (= fourth BAR))
                (ref-DPTF::UR_Konto (ref-DPOF::UR_Sleeping s-token))
                (if son
                    (ref-DPOF::URC_BrandingKonto s-token)
                    (ref-DPTF::UR_Konto (ref-DPTF::URCv_Parent s-token))
                )
            )
        )
    )
    (defun URCi_CreateSpecialTrueFungibleLink:object{IgnisCollectorV4.OutputCumulator}
        (dptf:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        (URCi_CreateSpecialTrueFungibleLinkDeterrence)
                        VST|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) [])
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        (ref-DPTF::URCi_IssueGas 1)
                        VST|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) [])
                    (ref-DPTF::URCi_UpdateSpecialTrueFungible dptf)
                    (URCi_CreateSpecialTrueFungibleLinkToggle)
                ]
                []
            )
        )
    )
    (defun URCi_CreateSpecialTrueFungibleLinkStoa:decimal ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::UR_UsagePrice "dptf")
        )
    )
    (defun URCi_CreateSpecialOrtoFungibleLinkStoa:decimal ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::UR_UsagePrice "dpmf")
        )
    )
    (defun URCi_CreateSpecialTrueFungibleLinkDeterrence:decimal ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UC_IgnisPrice "VST|C_CreateFrozenLink" "vst-link")
        )
    )
    (defun URCi_CreateSpecialOrtoFungibleLinkDeterrence:decimal ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UC_IgnisPrice "VST|C_CreateVestingLink" "vst-link")
        )
    )
    (defun URCi_CreateSpecialTrueFungibleLinkToggle:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_ToggleTransferRole" "usage")
                VST|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_CreateSpecialOrtoFungibleLinkToggle:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPOF|C_ToggleTransferRole" "usage")
                VST|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_CreateSpecialOrtoFungibleLink:object{IgnisCollectorV4.OutputCumulator}
        (dptf:string vzh-tag:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        (URCi_CreateSpecialOrtoFungibleLinkDeterrence)
                        VST|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) [])
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        (ref-DPOF::URCi_IssueGas 1)
                        VST|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) [])
                    (ref-DPOF::URCi_UpdateSpecialOrtoFungible dptf)
                    (if (or (= vzh-tag 1) (= vzh-tag 2))
                        (URCi_CreateSpecialOrtoFungibleLinkToggle)
                        EOC
                    )
                ]
                []
            )
        )
    )
    (defun URCi_Bless:object{IgnisCollectorV4.OutputCumulator}
        (blesser:string bless-output:string dptf:string amount:decimal)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (b-dptf:string (ref-DPTF::UR_Blessing dptf))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (if (!= blesser VST|SC_NAME)
                        (ref-TFT::URCi_Transfer dptf blesser VST|SC_NAME amount)
                        EOC
                    )
                    (ref-DPTF::URCi_Mint b-dptf VST|SC_NAME false)
                    (ref-TFT::URCi_Transfer b-dptf VST|SC_NAME bless-output amount)
                ]
                []
            )
        )
    )
    (defun URCi_Freeze:object{IgnisCollectorV4.OutputCumulator}
        (freezer:string freeze-output:string dptf:string amount:decimal)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (f-dptf:string (ref-DPTF::UR_Frozen dptf))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (if (!= freezer VST|SC_NAME)
                        (ref-TFT::URCi_Transfer dptf freezer VST|SC_NAME amount)
                        EOC
                    )
                    (ref-DPTF::URCi_Mint f-dptf VST|SC_NAME false)
                    (ref-TFT::URCi_Transfer f-dptf VST|SC_NAME freeze-output amount)
                ]
                []
            )
        )
    )
    (defun URCi_RepurposeTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (amount:decimal (ref-DPTF::UR_AccountSupply dptf-to-repurpose repurpose-from))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPTF::URCi_ToggleFreezeAccount dptf-to-repurpose)
                    (ref-DPTF::URCi_Wipe dptf-to-repurpose)
                    (ref-DPTF::URCi_ToggleFreezeAccount dptf-to-repurpose)
                    (ref-DPTF::URCi_Mint dptf-to-repurpose VST|SC_NAME false)
                    (ref-TFT::URCi_Transfer dptf-to-repurpose VST|SC_NAME repurpose-to amount)
                ]
                []
            )
        )
    )
    (defun URCi_ToggleTransferRoleFrozenDPTF:object{IgnisCollectorV4.OutputCumulator}
        (s-dptf:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (ref-DPTF::URCi_ToggleTransferRole s-dptf)
        )
    )
    (defun URCi_Reserve:object{IgnisCollectorV4.OutputCumulator}
        (reserver:string dptf:string amount:decimal)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (r-dptf:string (ref-DPTF::UR_Reservation dptf))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (if (!= reserver VST|SC_NAME)
                        (ref-TFT::URCi_Transfer dptf reserver VST|SC_NAME amount)
                        EOC
                    )
                    (ref-DPTF::URCi_Mint r-dptf VST|SC_NAME false)
                    (ref-TFT::URCi_Transfer r-dptf VST|SC_NAME reserver amount)
                ]
                []
            )
        )
    )
    (defun URCi_Unreserve:object{IgnisCollectorV4.OutputCumulator}
        (unreserver:string r-dptf:string amount:decimal)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (dptf:string (ref-DPTF::UR_Reservation r-dptf))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-TFT::URCi_Transfer r-dptf unreserver VST|SC_NAME amount)
                    (ref-DPTF::URCi_Burn r-dptf VST|SC_NAME)
                    (ref-TFT::URCi_Transfer dptf VST|SC_NAME unreserver amount)
                ]
                []
            )
        )
    )
    (defun URCi_ToggleTransferRoleReservedDPTF:object{IgnisCollectorV4.OutputCumulator}
        (s-dptf:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (ref-DPTF::URCi_ToggleTransferRole s-dptf)
        )
    )
    (defun URCi_Vest:object{IgnisCollectorV4.OutputCumulator}
        (vester:string target-account:string dptf:string amount:decimal offset:integer duration:integer milestones:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (dpof-id:string (ref-DPTF::UR_Vesting dptf))
                (nonce:integer (+ (ref-DPOF::UR_NoncesUsed dpof-id) 1))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPOF::URCi_Mint dpof-id)
                    (if (!= vester VST|SC_NAME)
                        (ref-TFT::URCi_Transfer dptf vester VST|SC_NAME amount)
                        EOC
                    )
                    (ref-DPOF::URCi_MoveCumulator dpof-id [nonce] false)
                ]
                []
            )
        )
    )
    (defun URCi_Unvest:object{IgnisCollectorV4.OutputCumulator}
        (unvester:string dpof:string nonce:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (culled-data:list (URC_CullMetaDataAmountWithObject dpof nonce))
                (culled-amount:decimal (at 0 culled-data))
                (remint-meta-data-chain:list (at 1 culled-data))
                (dptf-id:string (ref-DPOF::UR_Vesting dpof))
                (nonces-used:integer (ref-DPOF::UR_NoncesUsed dpof))
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                (return-amount:decimal (- nonce-supply culled-amount))
                (obj-l:decimal (dec (length remint-meta-data-chain)))
                (smallest:decimal (ref-IGNIS::UC_IgnisLeg "tier-smallest"))
                (price:decimal (/ (* obj-l smallest) 5.0))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConstructOutputCumulator price VST|SC_NAME trigger []))
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (if (= return-amount 0.0)
                        (ref-TFT::URCi_Transfer dptf-id VST|SC_NAME unvester nonce-supply)
                        (ref-IGNIS::UDC_ConcatenateOutputCumulators
                            [
                                (ref-TFT::URCi_Transfer dptf-id VST|SC_NAME unvester culled-amount)
                                (ref-DPOF::URCi_Mint dpof)
                                (ref-DPOF::URCi_MoveCumulator dpof [(+ 1 nonces-used)] false)
                            ]
                            []
                        )
                    )
                )
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (ref-DPOF::URCi_MoveCumulator dpof [nonce] false)
                            (ref-DPOF::URCi_Burn dpof)
                        ]
                        []
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [])
        )
    )
    (defun URCi_RepurposeOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (nonces-used:integer (ref-DPOF::UR_NoncesUsed dpof-to-repurpose))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPOF::URCi_ToggleFreezeAccount dpof-to-repurpose)
                    (ref-DPOF::URCi_WipeCumulator dpof-to-repurpose
                        (ref-DPOF::UDC_RemovableNonces [nonce]
                            (ref-DPOF::UR_NoncesSupplies dpof-to-repurpose [nonce])))
                    (ref-DPOF::URCi_ToggleFreezeAccount dpof-to-repurpose)
                    (ref-DPOF::URCi_Mint dpof-to-repurpose)
                    (ref-DPOF::URCi_MoveCumulator dpof-to-repurpose [(+ 1 nonces-used)] false)
                ]
                []
            )
        )
    )
    (defun URCi_Sleep:object{IgnisCollectorV4.OutputCumulator}
        (sleeper:string target-account:string dptf:string amount:decimal duration:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (dpof-id:string (ref-DPTF::UR_Sleeping dptf))
                (nonce:integer (+ (ref-DPOF::UR_NoncesUsed dpof-id) 1))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPOF::URCi_Mint dpof-id)
                    (if (!= sleeper VST|SC_NAME)
                        (ref-TFT::URCi_Transfer dptf sleeper VST|SC_NAME amount)
                        EOC
                    )
                    (ref-DPOF::URCi_MoveCumulator dpof-id [nonce] false)
                ]
                []
            )
        )
    )
    (defun URCi_Unsleep:object{IgnisCollectorV4.OutputCumulator}
        (unsleeper:string dpof:string nonce:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                (dptf-id:string (ref-DPOF::UR_Sleeping dpof))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPOF::URCi_MoveCumulator dpof [nonce] false)
                    (ref-DPOF::URCi_Burn dpof)
                    (ref-TFT::URCi_Transfer dptf-id VST|SC_NAME unsleeper nonce-supply)
                ]
                []
            )
        )
    )
    (defun URCi_MergeNonces:object{IgnisCollectorV4.OutputCumulator}
        (dpof:string target:string nonces:[integer] vzh-tag:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (dptf:string
                    (if (= vzh-tag 2)
                        (ref-DPOF::UR_Sleeping dpof)
                        (ref-DPOF::UR_Hibernation dpof)
                    )
                )
                (nonces-used:integer (ref-DPOF::UR_NoncesUsed dpof))
                (nonces-supplies:[decimal] (ref-DPOF::UR_NoncesSupplies dpof nonces))
                (how-many:decimal (dec (length nonces)))
                (biggest:decimal (ref-IGNIS::UC_IgnisLeg "tier-biggest"))
                (price:decimal (* how-many biggest))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (stu:[decimal] (URC_SecondsToUnlock dpof nonces))
                (compute-merge-all:[decimal] (UC_MergeAll nonces-supplies stu))
                (free-amount:decimal (at 0 compute-merge-all))
                (locked-amount:decimal (at 1 compute-merge-all))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-IGNIS::UDC_ConstructOutputCumulator price VST|SC_NAME trigger [])
                    (ref-DPOF::URCi_ToggleFreezeAccount dpof)
                    (ref-DPOF::URCi_WipeCumulator dpof
                        (ref-DPOF::UDC_RemovableNonces nonces nonces-supplies))
                    (ref-DPOF::URCi_ToggleFreezeAccount dpof)
                    (if (!= free-amount 0.0)
                        (ref-TFT::URCi_Transfer dptf VST|SC_NAME target free-amount)
                        EOC
                    )
                    (if (!= locked-amount 0.0)
                        (ref-IGNIS::UDC_ConcatenateOutputCumulators
                            [
                                (ref-DPOF::URCi_Mint dpof)
                                (ref-DPOF::URCi_MoveCumulator dpof [(+ 1 nonces-used)] false)
                            ]
                            []
                        )
                        EOC
                    )
                ]
                compute-merge-all
            )
        )
    )
    (defun URCi_ToggleTransferRoleSleepingDPOF:object{IgnisCollectorV4.OutputCumulator}
        (s-dpof:string)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (ref-DPOF::URCi_ToggleTransferRole s-dpof)
        )
    )
    (defun URCi_Hibernate:object{IgnisCollectorV4.OutputCumulator}
        (hibernator:string target-account:string dptf:string amount:decimal dayz:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (dpof-id:string (ref-DPTF::UR_Hibernation dptf))
                (nonce:integer (+ (ref-DPOF::UR_NoncesUsed dpof-id) 1))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPOF::URCi_Mint dpof-id)
                    (if (!= hibernator VST|SC_NAME)
                        (ref-TFT::URCi_Transfer dptf hibernator VST|SC_NAME amount)
                        EOC
                    )
                    (ref-DPOF::URCi_MoveCumulator dpof-id [nonce] false)
                ]
                []
            )
        )
    )
    (defun URCi_Awake:object{IgnisCollectorV4.OutputCumulator}
        (awaker:string dpof:string nonce:integer)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (dptf-id:string (ref-DPOF::UR_Hibernation dpof))
                (precision:integer (ref-DPOF::UR_Decimals dpof))
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                (hibernating-fee-promile:decimal (URC_HibernationFeePromile dpof nonce))
                (remainder:decimal
                    (if (= hibernating-fee-promile 0.0)
                        nonce-supply
                        (at 0 (ref-U|ATS::UC_PromilleSplit hibernating-fee-promile nonce-supply precision))
                    )
                )
                (hibernating-fee:decimal (- nonce-supply remainder))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPOF::URCi_MoveCumulator dpof [nonce] false)
                    (ref-DPOF::URCi_Burn dpof)
                    (ref-TFT::URCi_Transfer dptf-id VST|SC_NAME awaker remainder)
                    (if (!= hibernating-fee 0.0)
                        (ref-DPTF::URCi_Burn dptf-id VST|SC_NAME)
                        EOC
                    )
                ]
                [hibernating-fee-promile remainder hibernating-fee]
            )
        )
    )
    (defun URCi_ToggleTransferRoleHibernatingDPOF:object{IgnisCollectorV4.OutputCumulator}
        (s-dpof:string)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (ref-DPOF::URCi_ToggleTransferRole s-dpof)
        )
    )
    (defun URCi_Constrict:object{IgnisCollectorV4.OutputCumulator}
        (constricter:string ats:string rt:string amount:decimal dayz:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (coil-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmountsWithHibernation ats rt amount dayz))
                (c-rbt:string (at "rbt-id" coil-data))
                (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_Transfer rt constricter ATS|SC_NAME amount))
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::URCi_Mint c-rbt ATS|SC_NAME false))
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (URCi_Hibernate ATS|SC_NAME constricter c-rbt c-rbt-amount dayz))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [c-rbt-amount])
        )
    )
    (defun URCi_Brumate:object{IgnisCollectorV4.OutputCumulator}
        (brumator:string ats1:string ats2:string rt:string amount:decimal dayz:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (coil1-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats1 rt amount))
                (c-rbt1:string (at "rbt-id" coil1-data))
                (c-rbt1-amount:decimal (at "rbt-amount" coil1-data))
                (coil2-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmountsWithHibernation ats2 c-rbt1 c-rbt1-amount dayz))
                (c-rbt2:string (at "rbt-id" coil2-data))
                (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_Transfer rt brumator ATS|SC_NAME amount))
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::URCi_Mint c-rbt1 ATS|SC_NAME false))
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::URCi_Mint c-rbt2 ATS|SC_NAME false))
                (ico4:object{IgnisCollectorV4.OutputCumulator}
                    (URCi_Hibernate ATS|SC_NAME brumator c-rbt2 c-rbt2-amount dayz))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3 ico4] [c-rbt2-amount])
        )
    )
    (defun UEV_NoncesForMerging (nonces:[integer])
        (let
            (
                (l:integer (length nonces))
            )
            (enforce (>= l 2) "Merging requires at least 2 nonces")
        )
    )
    (defun UEV_StillHasSleeping (sleeping-dpof:string nonce:integer)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (meta-data-chain:[object] (ref-DPOF::UR_NonceMetaData sleeping-dpof nonce))
                (release-date:time (at "release-date" (at 0 meta-data-chain)))
                (present-time:time (at "block-time" (chain-data)))
                (dt:decimal (diff-time release-date present-time))
            )
            (enforce (> dt 0.0) (format "Nonce {} of Sleeping DPOF {} must be dormant for operation" [nonce sleeping-dpof]))
        )
    )
    (defun XI_CreateSpecialTrueFungibleLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string dptf:string fr-tag:integer)
        (require-capability (SECURE))
        (let
            (
                (ref-U|VST:module{UtilityVstV3} U|VST)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (dptf-owner:string (ref-DPTF::UR_Konto dptf))
                (dptf-name:string (ref-DPTF::UR_Name dptf))
                (dptf-ticker:string (ref-DPTF::UR_Ticker dptf))
                (dptf-decimals:integer (ref-DPTF::UR_Decimals dptf))
                (special-tf-id:[string]
                    (cond
                        ((= fr-tag 1) (ref-U|VST::UC_FrozenID dptf-name dptf-ticker))
                        ((= fr-tag 2) (ref-U|VST::UC_ReservedID dptf-name dptf-ticker))
                        ((= fr-tag 3) (ref-U|VST::UC_BlessedID dptf-name dptf-ticker))
                        [BAR]
                    )
                )
                (special-tf-name:string (at 0 special-tf-id))
                (special-tf-ticker:string (at 1 special-tf-id))
                (ico0:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPTF::XB_IssueFree
                        VST|SC_NAME
                        [special-tf-name]
                        [special-tf-ticker]
                        [dptf-decimals]
                        [false] 
                        [false] 
                        [true]  
                        [true]  
                        [true]  
                        [false] 
                        [true]  
                    )
                )
                (special-dptf:string (at 0 (at "output" ico0)))
                (stoa-costs:decimal (ref-DALOS::UR_UsagePrice "dptf"))
            )
            (ref-DPTF::XBv_DeployAccount dptf VST|SC_NAME)
            (ref-IGNIS::XE_CollectStoa patron stoa-costs)
            (ref-IGNIS::UDC_ConcatenateOutputCumulators 
                [
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        (URCi_CreateSpecialTrueFungibleLinkDeterrence)
                        VST|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) [])
                    ico0 
                    (ref-DPTF::XE_UpdateSpecialTrueFungible dptf special-dptf fr-tag)
                    (if (= fr-tag 3)
                        EOC
                        (ref-DPTF::C_ToggleTransferRole patron (ref-DPTF::UR_Konto special-dptf) VST|SC_NAME special-dptf true)
                    )
                ] 
                [special-dptf]
            )
        )
    )
    (defun XI_CreateSpecialOrtoFungibleLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string dptf:string vzh-tag:integer)
        (require-capability (SECURE))
        (let
            (
                (ref-U|VST:module{UtilityVstV3} U|VST)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (dptf-name:string (ref-DPTF::UR_Name dptf))
                (dptf-ticker:string (ref-DPTF::UR_Ticker dptf))
                (dptf-decimals:integer (ref-DPTF::UR_Decimals dptf))
                (special-of-id:[string]
                    (cond
                        ((= vzh-tag 1) (ref-U|VST::UC_VestingID dptf-name dptf-ticker))
                        ((= vzh-tag 2) (ref-U|VST::UC_SleepingID dptf-name dptf-ticker))
                        ((= vzh-tag 3) (ref-U|VST::UC_HibernationID dptf-name dptf-ticker))
                        [BAR]
                    )
                )
                (special-of-name:string (at 0 special-of-id))
                (special-of-ticker:string (at 1 special-of-id))
                (ico0:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPOF::XB_IssueFree
                        VST|SC_NAME
                        [special-of-name]
                        [special-of-ticker]
                        [dptf-decimals]
                        [false] 
                        [false] 
                        [true]  
                        [false] 
                        [true]  
                        [true]  
                        [false] 
                        [true]  
                    )
                )
                (special-dpof:string (at 0 (at "output" ico0)))
                (stoa-costs:decimal (ref-DALOS::UR_UsagePrice "dpmf"))
            )
            (ref-DPTF::XBv_DeployAccount dptf VST|SC_NAME)
            (ref-IGNIS::XE_CollectStoa patron stoa-costs)
            (ref-IGNIS::UDC_ConcatenateOutputCumulators 
                [
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        (URCi_CreateSpecialOrtoFungibleLinkDeterrence)
                        VST|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) [])
                    ico0 
                    (ref-DPOF::XE_UpdateSpecialOrtoFungible dptf special-dpof vzh-tag)
                    (if (or (= vzh-tag 1)(= vzh-tag 2))
                        (ref-DPOF::C_ToggleTransferRole patron (ref-DPOF::UR_Konto special-dpof) VST|SC_NAME special-dpof true)
                        EOC
                    )
                ]
                [special-dpof]
            )
        )
    )
    (defun XI_RepurposeTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (amount:decimal (ref-DPTF::UR_AccountSupply dptf-to-repurpose repurpose-from))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPTF::C_ToggleFreezeAccount patron (ref-DPTF::UR_Konto dptf-to-repurpose) repurpose-from dptf-to-repurpose true)
                    (ref-DPTF::C_Wipe patron (ref-DPTF::UR_Konto dptf-to-repurpose) repurpose-from dptf-to-repurpose)
                    (ref-DPTF::C_ToggleFreezeAccount patron (ref-DPTF::UR_Konto dptf-to-repurpose) repurpose-from dptf-to-repurpose false)
                    (ref-DPTF::C_Mint patron VST|SC_NAME dptf-to-repurpose amount false)
                    (ref-TFT::C_Transfer patron VST|SC_NAME repurpose-to dptf-to-repurpose amount true)
                ]
                []
            )
        )
    )
    (defun XI_RepurposeOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (nonces-used:integer (ref-DPOF::UR_NoncesUsed dpof-to-repurpose))
                (amount:decimal (ref-DPOF::UR_NonceSupply dpof-to-repurpose nonce))
                (meta-data-chain:[object] (ref-DPOF::UR_NonceMetaData dpof-to-repurpose nonce))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPOF::C_ToggleFreezeAccount patron (ref-DPOF::UR_Konto dpof-to-repurpose) repurpose-from dpof-to-repurpose true)
                    (ref-DPOF::C_WipeClean patron (ref-DPOF::UR_Konto dpof-to-repurpose) repurpose-from dpof-to-repurpose [nonce])
                    (ref-DPOF::C_ToggleFreezeAccount patron (ref-DPOF::UR_Konto dpof-to-repurpose) repurpose-from dpof-to-repurpose false)
                    (ref-DPOF::C_Mint patron VST|SC_NAME dpof-to-repurpose amount meta-data-chain)
                    (ref-DPOF::C_Transfer patron VST|SC_NAME repurpose-to dpof-to-repurpose [(+ 1 nonces-used)] true)
                ]
                []
            )
        )
    )
    (defun XIv_MergeNonces:object{IgnisCollectorV4.OutputCumulator}
        (patron:string dpof:string merger:string target:string nonces:[integer] vzh-tag:integer)
        (enforce (contains vzh-tag [2 3]) "Only Sleeping and Hibernating Tokens can be merged")
        (require-capability (SECURE))
        (let
            (
                (ref-U|VST:module{UtilityVstV3} U|VST)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (dptf:string 
                    (if (= vzh-tag 2)
                        (ref-DPOF::UR_Sleeping dpof)
                        (ref-DPOF::UR_Hibernation dpof)
                    )
                )
                (nonces-used:integer (ref-DPOF::UR_NoncesUsed dpof))
                (nonces-supplies:[decimal] (ref-DPOF::UR_NoncesSupplies dpof nonces))
                (sum:decimal (fold (+) 0.0 nonces-supplies))
                (how-many:decimal (dec (length nonces)))
                (biggest:decimal (ref-IGNIS::UC_IgnisLeg "tier-biggest"))
                (price:decimal (* how-many biggest))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (stu:[decimal] (URC_SecondsToUnlock dpof nonces))
                (compute-merge-all:[decimal] (UC_MergeAll nonces-supplies stu))
                (free-amount:decimal (at 0 compute-merge-all))
                (locked-amount:decimal (at 1 compute-merge-all))
                (weigthed-locked-amount-in-seconds:integer (floor (at 2 compute-merge-all)))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-IGNIS::UDC_ConstructOutputCumulator price VST|SC_NAME trigger [])
                    (ref-DPOF::C_ToggleFreezeAccount patron (ref-DPOF::UR_Konto dpof) merger dpof true)
                    (ref-DPOF::C_WipeClean patron (ref-DPOF::UR_Konto dpof) merger dpof nonces)
                    (ref-DPOF::C_ToggleFreezeAccount patron (ref-DPOF::UR_Konto dpof) merger dpof false)
                    (if (!= free-amount 0.0)
                        (ref-TFT::C_Transfer patron VST|SC_NAME target dptf free-amount true)
                        EOC
                    )
                    (if (!= locked-amount 0.0)
                        (let
                            (
                                (release-date:time (at 0 (ref-U|VST::UC_MakeVestingDateList 0 weigthed-locked-amount-in-seconds 1)))
                            )
                            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                [
                                    (ref-DPOF::C_Mint patron VST|SC_NAME dpof locked-amount (if (= vzh-tag 2)
                                            [
                                                {"release-amount"   : locked-amount
                                                ,"release-date"     : release-date}
                                            ]
                                            [
                                                {"mint-time"        : (at "block-time" (chain-data))
                                                ,"release-date"     : release-date}
                                            ]
                                        )
                                    )
                                    (ref-DPOF::C_Transfer patron VST|SC_NAME target dpof [(+ 1 nonces-used)] true)
                                ]
                                []
                            )
                        )
                        EOC
                    )
                ]
                compute-merge-all
            )
        )
    )
    (defun XE_Unsleep:object{IgnisCollectorV4.OutputCumulator}
        (patron:string holder:string dpof:string nonce:integer recipient:string)
        (P|UEV_IMC)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                (culled-amount:decimal (at 0 (URC_CullMetaDataAmountWithObject dpof nonce)))
            )
            (with-capability
                (VST|XE>UNSLEEP holder dpof nonce recipient nonce-supply culled-amount)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-TFT:module{TrueFungibleTransferV5} TFT)
                        (dptf-id:string (ref-DPOF::UR_Sleeping dpof))
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (ref-DPOF::C_Transfer patron holder VST|SC_NAME dpof [nonce] true)
                            (ref-DPOF::C_Burn patron VST|SC_NAME dpof nonce nonce-supply)
                            (ref-TFT::C_Transfer patron VST|SC_NAME recipient dptf-id nonce-supply true)
                        ]
                        []
                    )
                )
            )
        )
    )
    (defun C_CreateFrozenLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string dptf:string)
        (P|UEV_IMC)
        (with-capability (VST|C>FROZEN-LINK executor dptf)
            (XI_CreateSpecialTrueFungibleLink patron dptf 1)
        )
    )
    (defun C_CreateReservationLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string dptf:string)
        (P|UEV_IMC)
        (with-capability (VST|C>RESERVATION-LINK executor dptf)
            (XI_CreateSpecialTrueFungibleLink patron dptf 2)
        )
    )
    (defun C_CreateBlessedLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string dptf:string)
        (P|UEV_IMC)
        (with-capability (VST|C>BLESSED-LINK executor dptf)
            (XI_CreateSpecialTrueFungibleLink patron dptf 3)
        )
    )
    (defun C_CreateVestingLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string dptf:string)
        (P|UEV_IMC)
        (with-capability (VST|C>VESTING-LINK executor dptf)
            (XI_CreateSpecialOrtoFungibleLink patron dptf 1)
        )
    )
    (defun C_CreateSleepingLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string dptf:string)
        (P|UEV_IMC)
        (with-capability (VST|C>SLEEPING-LINK executor dptf)
            (XI_CreateSpecialOrtoFungibleLink patron dptf 2)
        )
    )
    (defun C_CreateHibernatingLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string dptf:string)
        (P|UEV_IMC)
        (with-capability (VST|C>SLEEPING-LINK executor dptf)
            (XI_CreateSpecialOrtoFungibleLink patron dptf 3)
        )
    )
    (defun C_Freeze:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string freeze-output:string dptf:string amount:decimal)
        (P|UEV_IMC)
        (with-capability (VST|C>FREEZE executor freeze-output dptf amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (f-dptf:string (ref-DPTF::UR_Frozen dptf))
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (if (!= executor VST|SC_NAME)
                            (ref-TFT::C_Transfer patron executor VST|SC_NAME dptf amount true)
                            EOC
                        )
                        (ref-DPTF::C_Mint patron VST|SC_NAME f-dptf amount false)
                        (ref-TFT::C_Transfer patron VST|SC_NAME freeze-output f-dptf amount true)
                    ]
                    []
                )
            )
        )
    )
    (defun C_RepurposeFrozen:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string)
        (P|UEV_IMC)
        (with-capability (VST|C>REPURPOSE-FROZEN-TF executor dptf-to-repurpose executee repurpose-to)
            (XI_RepurposeTrueFungible patron dptf-to-repurpose executee repurpose-to)
        )
    )
    (defun C_ToggleTransferRoleFrozenDPTF:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string s-dptf:string target:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (VST|C>TOGGLE-FROZEN-TF-TR executor s-dptf target)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                )
                (ref-DPTF::C_ToggleTransferRole patron (ref-DPTF::UR_Konto s-dptf) target s-dptf toggle)
            )
        )
    )
    (defun C_Reserve:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string dptf:string amount:decimal)
        (P|UEV_IMC)
        (with-capability (VST|C>RESERVE executor dptf amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (r-dptf:string (ref-DPTF::UR_Reservation dptf))
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (if (!= executor VST|SC_NAME)
                            (ref-TFT::C_Transfer patron executor VST|SC_NAME dptf amount true)
                            EOC
                        )
                        (ref-DPTF::C_Mint patron VST|SC_NAME r-dptf amount false)
                        (ref-TFT::C_Transfer patron VST|SC_NAME executor r-dptf amount true)
                    ]
                    []
                )
            )
        )
    )
    (defun C_Unreserve:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string r-dptf:string amount:decimal)
        (P|UEV_IMC)
        (with-capability (VST|C>UNRESERVE executor r-dptf amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (dptf:string (ref-DPTF::UR_Reservation r-dptf))
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (ref-TFT::C_Transfer patron executor VST|SC_NAME r-dptf amount true)
                        (ref-DPTF::C_Burn patron VST|SC_NAME r-dptf amount)
                        (ref-TFT::C_Transfer patron VST|SC_NAME executor dptf amount true)
                    ]
                    []
                )
            )
        )
    )
    (defun C_RepurposeReserved:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string)
        (P|UEV_IMC)
        (with-capability (VST|C>REPURPOSE-RESERVED-TF executor dptf-to-repurpose executee repurpose-to)
            (XI_RepurposeTrueFungible patron dptf-to-repurpose executee repurpose-to)
        )
    )
    (defun C_ToggleTransferRoleReservedDPTF:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string s-dptf:string target:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (VST|C>TOGGLE-RESERVED-TF-TR executor s-dptf target)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                )
                (ref-DPTF::C_ToggleTransferRole patron (ref-DPTF::UR_Konto s-dptf) target s-dptf toggle)
            )
        )
    )
    (defun C_Bless:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string bless-output:string dptf:string amount:decimal)
        (P|UEV_IMC)
        (with-capability (VST|C>BLESS executor bless-output dptf amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (b-dptf:string (ref-DPTF::UR_Blessing dptf))
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (if (!= executor VST|SC_NAME)
                            (ref-TFT::C_Transfer patron executor VST|SC_NAME dptf amount true)
                            EOC
                        )
                        (ref-DPTF::C_Mint patron VST|SC_NAME b-dptf amount false)
                        (ref-TFT::C_Transfer patron VST|SC_NAME bless-output b-dptf amount true)
                    ]
                    []
                )
            )
        )
    )
    (defun C_RepurposeBlessed:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string)
        (P|UEV_IMC)
        (with-capability (VST|C>REPURPOSE-BLESSED-TF executor dptf-to-repurpose executee repurpose-to)
            (XI_RepurposeTrueFungible patron dptf-to-repurpose executee repurpose-to)
        )
    )
    (defun C_Vest:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string target-account:string dptf:string amount:decimal offset:integer duration:integer milestones:integer)
        (P|UEV_IMC)
        (with-capability (VST|C>VEST executor target-account dptf amount offset duration milestones)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (dpof-id:string (ref-DPTF::UR_Vesting dptf))
                    (meta-data-chain:[object{VestingV5.VST|MetaDataSchema}] 
                        (UDC_ComposeVestingMetaData dptf amount offset duration milestones)
                    )
                    (nonce:integer (+ (ref-DPOF::UR_NoncesUsed dpof-id) 1))
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (ref-DPOF::C_Mint patron VST|SC_NAME dpof-id amount meta-data-chain)
                        (if (!= executor VST|SC_NAME)
                            (ref-TFT::C_Transfer patron executor VST|SC_NAME dptf amount true)
                            EOC
                        )
                        (ref-DPOF::C_Transfer patron VST|SC_NAME target-account dpof-id [nonce] true)
                    ]
                    [nonce]
                )
            )
        )
    )
    (defun C_Unvest:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string dpof:string nonce:integer)
        (P|UEV_IMC)
        (let
            (
                (culled-data:list (URC_CullMetaDataAmountWithObject dpof nonce))
                (culled-amount:decimal (at 0 culled-data))
            )
            (with-capability (VST|C>CULL executor dpof nonce culled-amount)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                        (ref-TFT:module{TrueFungibleTransferV5} TFT)
                        (dptf-id:string (ref-DPOF::UR_Vesting dpof))
                        (nonces-used:integer (ref-DPOF::UR_NoncesUsed dpof))
                        (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                        (remint-meta-data-chain:[object{VestingV5.VST|MetaDataSchema}] (at 1 culled-data))
                        (obj-l:decimal (dec (length remint-meta-data-chain)))
                        (smallest:decimal (ref-IGNIS::UC_IgnisLeg "tier-smallest"))
                        (price:decimal (/ (* obj-l smallest) 5.0))
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                        (return-amount:decimal (- nonce-supply culled-amount))
                        (ico1:object{IgnisCollectorV4.OutputCumulator}
                            (ref-IGNIS::UDC_ConstructOutputCumulator price VST|SC_NAME trigger [])
                        )
                        (ico2:object{IgnisCollectorV4.OutputCumulator}
                            (if (= return-amount 0.0)
                                (ref-TFT::C_Transfer patron VST|SC_NAME executor dptf-id nonce-supply true)
                                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                    [
                                        (ref-TFT::C_Transfer patron VST|SC_NAME executor dptf-id culled-amount true)
                                        (ref-DPOF::C_Mint patron VST|SC_NAME dpof return-amount remint-meta-data-chain)
                                        (ref-DPOF::C_Transfer patron VST|SC_NAME executor dpof [(+ 1 nonces-used)] true)
                                    ]
                                    []
                                )
                            )
                        )
                        (ico3:object{IgnisCollectorV4.OutputCumulator}
                            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                [
                                    (ref-DPOF::C_Transfer patron executor VST|SC_NAME dpof [nonce] true)
                                    (ref-DPOF::C_Burn patron VST|SC_NAME dpof nonce nonce-supply)
                                ]
                                []
                            )
                        )
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [])
                )
            )
        )
    )
    (defun C_RepurposeVested:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string)
        (P|UEV_IMC)
        (with-capability (VST|C>REPURPOSE-VESTING-MF executor dpof-to-repurpose nonce executee repurpose-to)
            (XI_RepurposeOrtoFungible patron dpof-to-repurpose nonce executee repurpose-to)
        )
    )
    (defun C_Sleep:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string target-account:string dptf:string amount:decimal duration:integer)
        (P|UEV_IMC)
        (with-capability (VST|C>SLEEP executor target-account dptf amount duration)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (dpof-id:string (ref-DPTF::UR_Sleeping dptf))
                    (meta-data-chain:[object{VestingV5.VST|MetaDataSchema}] 
                        (UDC_ComposeVestingMetaData dptf amount 0 duration 1)
                    )
                    (nonce:integer (+ (ref-DPOF::UR_NoncesUsed dpof-id) 1))
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (ref-DPOF::C_Mint patron VST|SC_NAME dpof-id amount meta-data-chain)
                        (if (!= executor VST|SC_NAME)
                            (ref-TFT::C_Transfer patron executor VST|SC_NAME dptf amount true)
                            EOC
                        )
                        (ref-DPOF::C_Transfer patron VST|SC_NAME target-account dpof-id [nonce] true)
                    ]
                    []
                )
            )
        )
    )
    (defun C_Unsleep:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string dpof:string nonce:integer)
        (P|UEV_IMC)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                (culled-amount:decimal (at 0 (URC_CullMetaDataAmountWithObject dpof nonce)))
            )
            (with-capability (VST|C>UNSLEEP executor dpof nonce nonce-supply culled-amount)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-TFT:module{TrueFungibleTransferV5} TFT)
                        (dptf-id:string (ref-DPOF::UR_Sleeping dpof))
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (ref-DPOF::C_Transfer patron executor VST|SC_NAME dpof [nonce] true)
                            (ref-DPOF::C_Burn patron VST|SC_NAME dpof nonce nonce-supply)
                            (ref-TFT::C_Transfer patron VST|SC_NAME executor dptf-id nonce-supply true)
                        ]
                        []
                    )
                )
            )
        ) 
    )
    (defun C_Merge:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string dpof:string nonces:[integer])
        (P|UEV_IMC)
        (with-capability (VST|C>MERGE executor dpof nonces)
            (XIv_MergeNonces patron dpof executor executor nonces 2)
        )
    )
    (defun C_RepurposeMerge:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string)
        (P|UEV_IMC)
        (with-capability (VST|C>REPURPOSE-MERGE executor dpof-to-repurpose nonces executee repurpose-to)
            (XIv_MergeNonces patron dpof-to-repurpose executee repurpose-to nonces 2)
        )
    )
    (defun C_RepurposeSleeping:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string)
        (P|UEV_IMC)
        (with-capability (VST|C>REPURPOSE-SLEEPING-MF executor dpof-to-repurpose nonce executee repurpose-to)
            (XI_RepurposeOrtoFungible patron dpof-to-repurpose nonce executee repurpose-to)
        )
    )
    (defun C_ToggleTransferRoleSleepingDPOF:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string s-dpof:string target:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (VST|C>TOGGLE-SLEEPING-OF-TR executor s-dpof target)
            (let
                (
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                )
                (ref-DPOF::C_ToggleTransferRole patron (ref-DPOF::UR_Konto s-dpof) target s-dpof toggle)
            )
        )
    )
    (defun C_Hibernate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string target-account:string dptf:string amount:decimal dayz:integer)
        (P|UEV_IMC)
        (with-capability (VST|C>HIBERNATE executor target-account dptf amount dayz)
            (let
                (
                    (ref-U|VST:module{UtilityVstV3} U|VST)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (dpof-id:string (ref-DPTF::UR_Hibernation dptf))
                    (duration:integer (* dayz 86400))
                    (meta-data-chain:[object{VestingV5.VST|HibernatingSchema}]
                        [
                            {"mint-time"    : (at "block-time" (chain-data))
                            ,"release-date" : (at 0 (ref-U|VST::UC_MakeVestingDateList 0 duration 1))}
                        ]
                    )
                    (nonce:integer (+ (ref-DPOF::UR_NoncesUsed dpof-id) 1))
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (ref-DPOF::C_Mint patron VST|SC_NAME dpof-id amount meta-data-chain)
                        (if (!= executor VST|SC_NAME)
                            (ref-TFT::C_Transfer patron executor VST|SC_NAME dptf amount true)
                            EOC
                        )
                        (ref-DPOF::C_Transfer patron VST|SC_NAME target-account dpof-id [nonce] true)
                    ]
                    []
                )
            )
        )
    )
    (defun C_Awake:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string dpof:string nonce:integer)
        (P|UEV_IMC)
        (with-capability (VST|C>AWAKE executor dpof nonce)
            (let
                (
                    (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (dptf-id:string (ref-DPOF::UR_Hibernation dpof))
                    (precision:integer (ref-DPOF::UR_Decimals dpof))
                    (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                    (hibernating-fee-promile:decimal (URC_HibernationFeePromile dpof nonce))
                    (remainder:decimal 
                        (if (= hibernating-fee-promile 0.0)
                            nonce-supply
                            (at 0 (ref-U|ATS::UC_PromilleSplit hibernating-fee-promile nonce-supply precision))
                        )
                    )
                    (hibernating-fee:decimal (- nonce-supply remainder))
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (ref-DPOF::C_Transfer patron executor VST|SC_NAME dpof [nonce] true)
                        (ref-DPOF::C_Burn patron VST|SC_NAME dpof nonce nonce-supply)
                        (ref-TFT::C_Transfer patron VST|SC_NAME executor dptf-id remainder true)
                        (if (!= hibernating-fee 0.0)
                            (ref-DPTF::C_Burn patron VST|SC_NAME dptf-id hibernating-fee)
                            EOC
                        )
                    ]
                    [hibernating-fee-promile remainder hibernating-fee]
                )
            )
        )
    )
    (defun C_Slumber:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string dpof:string nonces:[integer])
        (P|UEV_IMC)
        (with-capability (VST|C>SLUMBER executor dpof nonces)
            (XIv_MergeNonces patron dpof executor executor nonces 3)
        )
    )
    (defun C_RepurposeSlumber:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string)
        (P|UEV_IMC)
        (with-capability (VST|C>REPURPOSE-SLUMBER executor dpof-to-repurpose nonces executee repurpose-to)
            (XIv_MergeNonces patron dpof-to-repurpose executee repurpose-to nonces 3)
        )
    )
    (defun C_RepurposeHibernating:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string)
        (P|UEV_IMC)
        (with-capability (VST|C>REPURPOSE-HIBERNATING-MF executor dpof-to-repurpose nonce executee repurpose-to)
            (XI_RepurposeOrtoFungible patron dpof-to-repurpose nonce executee repurpose-to)
        )
    )
    (defun C_ToggleTransferRoleHibernatingDPOF:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string s-dpof:string target:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (VST|C>TOGGLE-HIBERNATING-OF-TR executor s-dpof target)
            (let
                (
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                )
                (ref-DPOF::C_ToggleTransferRole patron (ref-DPOF::UR_Konto s-dpof) target s-dpof toggle)
            )
        )
    )
    (defun C_Constrict:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string ats:string rt:string amount:decimal dayz:integer)
        (P|UEV_IMC)
        (with-capability (ATSU|C>CONSTRICT ats rt)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (coil-data:object{AutostakeV4.CoilData} 
                        (ref-ATS::URC_RewardBearingTokenAmountsWithHibernation ats rt amount dayz)
                    )
                    (input-amount:decimal (at "first-input-amount" coil-data))
                    (royalty-fee:decimal (at "royalty-fee" coil-data))
                    (c-rbt:string (at "rbt-id" coil-data))
                    (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                    (ico1:object{IgnisCollectorV4.OutputCumulator}
                        (ref-TFT::C_Transfer patron executor ATS|SC_NAME rt amount true)
                    )
                    (ico2:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DPTF::C_Mint patron ATS|SC_NAME c-rbt c-rbt-amount false)
                    )
                    (ico3:object{IgnisCollectorV4.OutputCumulator}
                        (C_Hibernate patron ATS|SC_NAME executor c-rbt c-rbt-amount dayz)
                    )
                )
                (ref-ATS::XE_UpdateRUR ats rt 1 true input-amount)
                (if (!= royalty-fee 0.0)
                    (ref-ATS::XE_UpdateRUR ats rt 3 true royalty-fee)
                    true
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [c-rbt-amount])
            )
        )
    )
    (defun C_Brumate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string ats1:string ats2:string rt:string amount:decimal dayz:integer)
        (P|UEV_IMC)
        (with-capability (ATSU|C>BRUMATE ats1 ats2 rt)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (coil1-data:object{AutostakeV4.CoilData} 
                        (ref-ATS::URC_RewardBearingTokenAmounts ats1 rt amount)
                    )
                    (input1-amount:decimal (at "first-input-amount" coil1-data))
                    (royalty1-fee:decimal (at "royalty-fee" coil1-data))
                    (c-rbt1:string (at "rbt-id" coil1-data))
                    (c-rbt1-amount:decimal (at "rbt-amount" coil1-data))
                    (coil2-data:object{AutostakeV4.CoilData} 
                        (ref-ATS::URC_RewardBearingTokenAmountsWithHibernation ats2 c-rbt1 c-rbt1-amount dayz)
                    )
                    (input2-amount:decimal (at "first-input-amount" coil2-data))
                    (royalty2-fee:decimal (at "royalty-fee" coil2-data))
                    (c-rbt2:string (at "rbt-id" coil2-data))
                    (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                    (ico1:object{IgnisCollectorV4.OutputCumulator}
                        (ref-TFT::C_Transfer patron executor ATS|SC_NAME rt amount true)
                    )
                    (ico2:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DPTF::C_Mint patron ATS|SC_NAME c-rbt1 c-rbt1-amount false)
                    )
                    (ico3:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DPTF::C_Mint patron ATS|SC_NAME c-rbt2 c-rbt2-amount false)
                    )
                    (ico4:object{IgnisCollectorV4.OutputCumulator}
                        (C_Hibernate patron ATS|SC_NAME executor c-rbt2 c-rbt2-amount dayz)
                    )
                )
                (ref-ATS::XE_UpdateRUR ats1 rt 1 true input1-amount)
                (ref-ATS::XE_UpdateRUR ats2 c-rbt1 1 true input2-amount)
                (if (!= royalty1-fee 0.0)
                    (ref-ATS::XE_UpdateRUR ats1 rt 3 true royalty1-fee)
                    true
                )
                (if (!= royalty2-fee 0.0)
                    (ref-ATS::XE_UpdateRUR ats2 c-rbt1 3 true royalty2-fee)
                    true
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3 ico4] [c-rbt2-amount])
            )
        )
    )
)


;; --- tables for 11_VST.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_01/2_Core/12_LIQUID.pact ==================
;; StoaLiquidStakingV5: already deployed and unchanged -- see LIVE_INTERFACES

(module LIQUID GOV
    (implements OuronetPolicyV2)
    (implements StoaLiquidStakingV5)
    (defconst GOV|MD_LIQUID                             (keyset-ref-guard (GOV|Demiurgoi)))
    (defconst GOV|SC_LIQUID                             (keyset-ref-guard LIQUID|SC_KEY))
    (defcap GOV ()                                      (compose-capability (GOV|LIQUID_ADMIN)))
    (defcap GOV|LIQUID_ADMIN ()
        (enforce-one
            "LIQUID Admin not satisfed"
            [
                (enforce-guard GOV|MD_LIQUID)
                (enforce-guard GOV|SC_LIQUID)
            ]
        )
    )
    (defcap GOV|MIGRATE (migration-target-stoa-account:string)
        @event
        (compose-capability (GOV|LIQUID_ADMIN))
        (let
            (
                (ref-coin:module{stoa-ns.fungible-v1} coin)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (target-balance:decimal (ref-coin::get-balance migration-target-stoa-account))
                (gap:bool (ref-DALOS::UR_GAP))
            )
            (enforce gap "Migration can only be executed when Global Administrative Pause is online")
            (enforce (= target-balance 0.0) "Migration can only be executed to an empty stoa account")
            (compose-capability (LIQUID|NATIVE-AUTOMATIC))
        )
    )
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|LiquidKey ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|LiquidKey)
        )
    )
    (defun GOV|LIQUID|SC_NAME ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|LIQUID|SC_NAME)
        )
    )
    (defun GOV|LIQUID|SC_STOA-NAME () (create-principal (GOV|LIQUID|GUARD)))
    (defun GOV|LIQUID|GUARD ()                          (create-capability-guard (LIQUID|NATIVE-AUTOMATIC)))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|LQD|CALLER ()
        true
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        (with-capability (GOV|LIQUID_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|LIQUID_ADMIN)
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
        (with-capability (GOV|LIQUID_ADMIN)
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
        (with-capability (GOV|LIQUID_ADMIN)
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
                (ref-P|BRD:module{OuronetPolicyV2} BRD)
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|ATS:module{OuronetPolicyV2} ATS)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (ref-P|VST:module{OuronetPolicyV2} VST)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|LQD|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|ATS::P|A_AddIMP mg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            (ref-P|VST::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )
    (defun P|A_DefineUnity ()
        (let
            (
                (ref-P|UNITY:module{stoa-ns.StoaPolicyV1} stoa-ns.UNITY)
                (mg:guard (create-capability-guard (P|LQD|CALLER)))
            )
            (ref-P|UNITY::P|A_AddIMP mg)
        )
    )
    (defconst LIQUID|SC_KEY                             (GOV|LiquidKey))
    (defconst LIQUID|SC_NAME                            (GOV|LIQUID|SC_NAME))
    (defconst LIQUID|SC_STOA-NAME                       (GOV|LIQUID|SC_STOA-NAME))
    (defconst BAR                                       (CT_Bar))
    (defconst LIQUID|INFO                               (CT_Info))
    (defcap LIQUID|GOV ()
        true
    )
    (defcap LIQUID|NATIVE-AUTOMATIC ()
        true
    )
    (defcap SECURE ()
        true
    )
    (defcap LIQUID|C>WRAP (account:string)
        @event
        (compose-capability (LIQUID|C>X_WRAPPER account))
    )
    (defcap LIQUID|C>UNWRAP (account:string)
        @event
        (compose-capability (LIQUID|CONVERTER))
        (compose-capability (LIQUID|NATIVE-AUTOMATIC))
    )
    (defcap LIQUID|C>UNITY-WRAP (account:string)
        @event
        (compose-capability (LIQUID|C>X_WRAPPER account))
    )
    (defcap LIQUID|C>UNITY-UNWRAP (account:string)
        @event
        (compose-capability (LIQUID|CONVERTER))
        (compose-capability (LIQUID|NATIVE-AUTOMATIC))
    )
    (defcap LIQUID|C>UR-WRAP (account:string)
        @event
        (compose-capability (LIQUID|C>X_WRAPPER account))
    )
    (defcap LIQUID|C>UR-UNWRAP (account:string)
        @event
        (compose-capability (LIQUID|CONVERTER))
        (compose-capability (LIQUID|NATIVE-AUTOMATIC))
    )
    (defcap LIQUID|CONVERTER ()
        (UEV_IzLiquidStakingLive)
        (compose-capability (LIQUID|CALLER))
    )
    (defcap LIQUID|CALLER ()
        (compose-capability (LIQUID|GOV))
        (compose-capability (P|LQD|CALLER))
    )
    (defcap LIQUID|C>X_WRAPPER (account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership account)
            (compose-capability (LIQUID|CONVERTER))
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
    (defun CT_Info ()                                   (at 0 ["LiquidInformation"]))
    (defun UR_IzOuronetAccountRegisteredForUrstoaHoldings:bool (ouronet-account:string)
        (let
            (
                (ref-ur-coin:module{stoa-ns.ur-stoic-fungible-v1} coin)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (stoa-patron:string (ref-DALOS::UR_AccountStoa ouronet-account))
                (trial (try false (ref-ur-coin::UR_UR|Details stoa-patron)))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun URCi_UnwrapStoa:object{IgnisCollectorV4.OutputCumulator}
        (unwrapper:string amount:decimal)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (lq-sc:string LIQUID|SC_NAME)
                (w-stoa-id:string (ref-DALOS::UR_WrappedStoaID))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-TFT::URCi_Transfer w-stoa-id unwrapper lq-sc amount)
                    (ref-DPTF::URCi_Burn w-stoa-id lq-sc)
                ]
                []
            )
        )
    )
    (defun URCi_WrapStoa:object{IgnisCollectorV4.OutputCumulator}
        (wrapper:string amount:decimal)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (lq-sc:string LIQUID|SC_NAME)
                (w-stoa-id:string (ref-DALOS::UR_WrappedStoaID))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPTF::URCi_Mint w-stoa-id lq-sc false)
                    (ref-TFT::URCi_Transfer w-stoa-id lq-sc wrapper amount)
                ]
                []
            )
        )
    )
    (defun URCi_WrapUnity:object{IgnisCollectorV4.OutputCumulator}
        (wrapper:string amount:decimal)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (lq-sc:string LIQUID|SC_NAME)
                (unity-id:string (ref-DALOS::UR_UnityID))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPTF::URCi_Mint unity-id lq-sc false)
                    (ref-TFT::URCi_Transfer unity-id lq-sc wrapper amount)
                ]
                []
            )
        )
    )
    (defun URCi_UnwrapUnity:object{IgnisCollectorV4.OutputCumulator}
        (unwrapper:string amount:decimal)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (lq-sc:string LIQUID|SC_NAME)
                (unity-id:string (ref-DALOS::UR_UnityID))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-TFT::URCi_Transfer unity-id unwrapper lq-sc amount)
                    (ref-DPTF::URCi_Burn unity-id lq-sc)
                ]
                []
            )
        )
    )
    (defun URCi_UnwrapUrStoa:object{IgnisCollectorV4.OutputCumulator}
        (unwrapper:string amount:decimal)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (lq-sc:string LIQUID|SC_NAME)
                (w-ur-stoa-id:string (ref-DALOS::UR_UrStoaID))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-TFT::URCi_Transfer w-ur-stoa-id unwrapper lq-sc amount)
                    (ref-DPTF::URCi_Burn w-ur-stoa-id lq-sc)
                ]
                []
            )
        )
    )
    (defun URCi_WrapUrStoa:object{IgnisCollectorV4.OutputCumulator}
        (wrapper:string amount:decimal)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (lq-sc:string LIQUID|SC_NAME)
                (w-ur-stoa-id:string (ref-DALOS::UR_UrStoaID))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPTF::URCi_Mint w-ur-stoa-id lq-sc false)
                    (ref-TFT::URCi_Transfer w-ur-stoa-id lq-sc wrapper amount)
                ]
                []
            )
        )
    )
    (defun UEV_IzLiquidStakingLive ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (w-stoa:string (ref-DALOS::UR_WrappedStoaID))
                (l-stoa:string (ref-DALOS::UR_SilverStoaID))
            )
            (enforce (!= w-stoa BAR) "Wrapped-Stoa is not set")
            (enforce (!= l-stoa BAR) "Liquid-Stoa is not set")
            (let
                (
                    (w-stoa-as-rt:[string] (ref-DPTF::UR_RewardToken w-stoa))
                    (l-stoa-as-rbt:[string] (ref-DPTF::UR_RewardBearingToken l-stoa))
                )
                (enforce (= (length w-stoa-as-rt) 1) "Wrapped-Stoa cannot ever be part of another ATS-Pair")
                (enforce (= (length l-stoa-as-rbt) 1) "Liquid-Stoa cannot ever be part of another ATS-Pair")
                (enforce (= (at 0 w-stoa-as-rt) (at 0 l-stoa-as-rbt)) "Wrapped and Liquid Stoa are not part of the same ASTS Pair")
            )
        )
    )
    (defun UEV_Amount (amount:decimal)
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
            )
            (enforce
                (= (floor amount stoa-prec) amount)
                (format "{} is not conform with STOA prec." [amount])
            )
        )
    )
    (defun A_MigrateLiquidFunds:decimal (patron:string executor:string migration-target-stoa-account:string)
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (GOV|MIGRATE migration-target-stoa-account)
            (let
                (
                    (ref-coin:module{stoa-ns.fungible-v1} coin)    
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (lq-stoa:string LIQUID|SC_STOA-NAME)
                    (present-stoa-balance:decimal (ref-coin::get-balance lq-stoa))
                )
                (ref-IGNIS::XB_MoveDalosFuel lq-stoa migration-target-stoa-account present-stoa-balance)
                present-stoa-balance
            )
        )
    )
    (defun C_UnwrapStoa:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-coin:module{stoa-ns.fungible-v1} coin)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (lq-sc:string LIQUID|SC_NAME)
                (lq-stoa:string LIQUID|SC_STOA-NAME)
                (stoa-patron:string (ref-DALOS::UR_AccountStoa executor))
                (w-stoa-id:string (ref-DALOS::UR_WrappedStoaID))
            )
            (with-capability (LIQUID|C>UNWRAP executor)
                (let
                    (
                        (output:object{IgnisCollectorV4.OutputCumulator}
                            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                [
                                    (ref-TFT::C_Transfer patron executor lq-sc w-stoa-id amount true)
                                    (ref-DPTF::C_Burn patron lq-sc w-stoa-id amount)
                                ]
                                []
                            )
                        )
                    )
                    (ref-IGNIS::XB_MoveDalosFuel lq-stoa stoa-patron amount)
                    output
                )
            )
        )
    )
    (defun C_WrapStoa:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (lq-sc:string LIQUID|SC_NAME)
                (lq-stoa:string LIQUID|SC_STOA-NAME)
                (stoa-patron:string (ref-DALOS::UR_AccountStoa executor))
                (w-stoa-id:string (ref-DALOS::UR_WrappedStoaID))
            )
            (with-capability (LIQUID|C>WRAP executor)
                (let
                    (
                        (output:object{IgnisCollectorV4.OutputCumulator}
                            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                [
                                    (ref-DPTF::C_Mint patron lq-sc w-stoa-id amount false)
                                    (ref-TFT::C_Transfer patron lq-sc executor w-stoa-id amount true)
                                ]
                                []
                            )
                        )
                    )
                    (ref-IGNIS::XB_MoveDalosFuel stoa-patron lq-stoa amount)
                    output
                )
            )
        )
    )
    (defun C_WrapUnity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ref-wrap:module{stoa-ns.UnityWrapV1} stoa-ns.UNITY)
                (lq-sc:string LIQUID|SC_NAME)
                (stoa-patron:string (ref-DALOS::UR_AccountStoa executor))
                (unity-id:string (ref-DALOS::UR_UnityID))
            )
            (with-capability (LIQUID|C>UNITY-WRAP executor)
                (let
                    (
                        (output:object{IgnisCollectorV4.OutputCumulator}
                            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                [
                                    (ref-DPTF::C_Mint patron lq-sc unity-id amount false)
                                    (ref-TFT::C_Transfer patron lq-sc executor unity-id amount true)
                                ]
                                []
                            )
                        )
                    )
                    (with-capability (P|LQD|CALLER)
                        (ref-wrap::XE_WrapDeposit stoa-patron amount)
                    )
                    output
                )
            )
        )
    )
    (defun C_UnwrapUnity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ref-wrap:module{stoa-ns.UnityWrapV1} stoa-ns.UNITY)
                (ref-ustoa:module{stoa-ns.fungible-v1} stoa-ns.UNITY)
                (lq-sc:string LIQUID|SC_NAME)
                (stoa-patron:string (ref-DALOS::UR_AccountStoa executor))
                (unity-id:string (ref-DALOS::UR_UnityID))
            )
            (with-capability (LIQUID|C>UNITY-UNWRAP executor)
                (let
                    (
                        (output:object{IgnisCollectorV4.OutputCumulator}
                            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                [
                                    (ref-TFT::C_Transfer patron executor lq-sc unity-id amount true)
                                    (ref-DPTF::C_Burn patron lq-sc unity-id amount)
                                ]
                                []
                            )
                        )
                    )
                    (with-capability (P|LQD|CALLER)
                        (ref-wrap::XE_UnwrapWithdraw
                            stoa-patron (at "guard" (ref-ustoa::details stoa-patron)) amount)
                    )
                    output
                )
            )
        )
    )
    (defun C_UnwrapUrStoa:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-ur-coin:module{stoa-ns.ur-stoic-fungible-v1} coin)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (lq-sc:string LIQUID|SC_NAME)
                (lq-stoa:string LIQUID|SC_STOA-NAME)
                (stoa-patron:string (ref-DALOS::UR_AccountStoa executor))
                (w-ur-stoa-id:string (ref-DALOS::UR_UrStoaID))
            )
            (with-capability (LIQUID|C>UR-UNWRAP executor)
                (let
                    (
                        (output:object{IgnisCollectorV4.OutputCumulator}
                            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                [
                                    (ref-TFT::C_Transfer patron executor lq-sc w-ur-stoa-id amount true)
                                    (ref-DPTF::C_Burn patron lq-sc w-ur-stoa-id amount)
                                ]
                                []
                            )
                        )
                    )
                    (ref-ur-coin::C_UR|Transmit lq-stoa stoa-patron amount)
                    output
                )
            )
        )
    )
    (defun C_WrapUrStoa:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-ur-coin:module{stoa-ns.ur-stoic-fungible-v1} coin)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (lq-sc:string LIQUID|SC_NAME)
                (lq-stoa:string LIQUID|SC_STOA-NAME)
                (stoa-patron:string (ref-DALOS::UR_AccountStoa executor))
                (w-ur-stoa-id:string (ref-DALOS::UR_UrStoaID))
            )
            (with-capability (LIQUID|C>UR-WRAP executor)
                (let
                    (
                        (output:object{IgnisCollectorV4.OutputCumulator}
                            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                [
                                    (ref-DPTF::C_Mint patron lq-sc w-ur-stoa-id amount false)
                                    (ref-TFT::C_Transfer patron lq-sc executor w-ur-stoa-id amount true)
                                ]
                                []
                            )
                        )
                    )
                    (ref-ur-coin::C_UR|Transmit stoa-patron lq-stoa amount)
                    output
                )
            )
        )
    )
)


;; --- tables for 12_LIQUID.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_01/2_Core/13_OUROBOROS.pact ===============
;; OuroborosV4: already deployed and unchanged -- see LIVE_INTERFACES

(module OUROBOROS GOV
    (implements OuronetPolicyV2)
    (implements OuroborosV4)
    (defconst GOV|MD_ORBR                               (keyset-ref-guard (GOV|Demiurgoi)))
    (defconst GOV|SC_ORBR                               (keyset-ref-guard ORBR|SC_KEY))
    (defcap GOV ()                                      (compose-capability (GOV|ORBR_ADMIN)))
    (defcap GOV|ORBR_ADMIN ()
        (enforce-one
            "ORBR Admin not satisfed"
            [
                (enforce-guard GOV|MD_ORBR)
                (enforce-guard GOV|SC_ORBR)
            ]
        )
    )
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|OuroborosKey ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|OuroborosKey)
        )
    )
    (defun GOV|ORBR|SC_NAME ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|OUROBOROS|SC_NAME)
        )
    )
    (defun GOV|ORBR|SC_STOA-NAME ()                     (create-principal (GOV|ORBR|GUARD)))
    (defun GOV|ORBR|GUARD ()                            (create-capability-guard (ORBR|NATIVE-AUTOMATIC)))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|ORBR|CALLER ()
        true
    )
    (defcap P|DALOS|REMOTE-GOV ()
        true
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        (with-capability (GOV|ORBR_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|ORBR_ADMIN)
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
        (with-capability (GOV|ORBR_ADMIN)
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
        (with-capability (GOV|ORBR_ADMIN)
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
                (ref-P|BRD:module{OuronetPolicyV2} BRD)
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|ATS:module{OuronetPolicyV2} ATS)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (ref-P|VST:module{OuronetPolicyV2} VST)
                (ref-P|LIQUID:module{OuronetPolicyV2} LIQUID)
                (mg:guard (create-capability-guard (P|ORBR|CALLER)))
            )
            (ref-P|DALOS::P|A_Add
                "ORBR|RemoteDalosGov"
                (create-capability-guard (P|DALOS|REMOTE-GOV))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|ATS::P|A_AddIMP mg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            (ref-P|VST::P|A_AddIMP mg)
            (ref-P|LIQUID::P|A_AddIMP mg)
        )
    )
    (defconst ORBR|SC_KEY                               (GOV|OuroborosKey))
    (defconst ORBR|SC_NAME                              (GOV|ORBR|SC_NAME))
    (defconst ORBR|SC_STOA-NAME                         (GOV|ORBR|SC_STOA-NAME))
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defcap ORBR|GOV ()
        true
    )
    (defcap ORBR|NATIVE-AUTOMATIC ()
        true
    )
    (defcap SECURE ()
        true
    )
    (defcap LIQUIDFUEL|C>ADMIN_FUEL ()
        @event
        (compose-capability (ORBR|GOV))
        (compose-capability (ORBR|NATIVE-AUTOMATIC))
        (compose-capability (P|ORBR|CALLER))
    )
    (defcap IGNIS|C>SUBLIMATE (client:string target:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::UEV_EnforceAccountType target false)
            (compose-capability (IGNIS|C>CONVERT client))
            (compose-capability (P|DALOS|REMOTE-GOV))
        )
    )
    (defcap IGNIS|C>COMPRESS (client:string)
        @event
        (compose-capability (IGNIS|C>CONVERT client))
    )
    (defcap IGNIS|C>CONVERT(client:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::UEV_EnforceAccountType client false)
            (UEV_Exchange)
            (compose-capability (ORBR|GOV))
            (compose-capability (P|ORBR|CALLER))
        )
    )
    (defcap IGNIS|XB>COMPRESS (client:string)
        (compose-capability (IGNIS|XB>CONVERT client))
    )
    (defcap IGNIS|XB>CONVERT (client:string)
        (UEV_Exchange)
        (compose-capability (ORBR|GOV))
        (compose-capability (P|ORBR|CALLER))
    )
    (defcap OUROBOROS|C>WITHDRAW (executor:string id:string target:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (ref-DALOS::UEV_EnforceAccountType target false)
            (ref-DPTF::CAP_Owner id)
            (ref-DPTF::UEV_ExecutorIsKonto executor id)
            (compose-capability (ORBR|GOV))
            (compose-capability (P|ORBR|CALLER))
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
    (defun URC_ProjectedStoaLiquindex:[decimal] ()
        (let
            (
                (ref-coin:module{stoa-ns.fungible-v1} coin)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (orb-sc ORBR|SC_NAME)
                (present-stoa-balance:decimal (ref-coin::get-balance (ref-DALOS::UR_AccountStoa orb-sc)))
                (w-stoa:string (ref-DALOS::UR_WrappedStoaID))
                (w-stoa-as-rt:[string] (ref-DPTF::UR_RewardToken w-stoa))
                (liquid-idx:string (at 0 w-stoa-as-rt))
                (present-index-value:decimal (ref-ATS::URC_Index liquid-idx))
                (p:integer (ref-ATS::UR_IndexDecimals liquid-idx))
                (rs:decimal (ref-ATS::URC_ResidentSum liquid-idx))
                (projected-sum:decimal (+ rs present-stoa-balance))
                (rbt-supply:decimal (ref-ATS::URC_PairRBTSupply liquid-idx))
                (projected-index-value:decimal
                    (if
                        (= rbt-supply 0.0)
                        -1.0
                        (floor (/ projected-sum rbt-supply) p)
                    )
                )
            )
            [present-index-value projected-index-value present-stoa-balance]
        )
    )
    (defun URCv_Compress:[decimal] (ignis-amount:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (enforce (= (floor ignis-amount 0) ignis-amount) "Only whole Units of GAS(Ignis) can be compressed")
            (enforce (>= ignis-amount 1.00) "Only amounts greater than or equal to 1.0 can be used to compress gas")
            (ref-DPTF::UEV_Amount (ref-DALOS::UR_IgnisID) ignis-amount)
            (let
                (
                    (ouro-id:string (ref-DALOS::UR_OuroborosID))
                    (ouro-price:decimal (ref-DALOS::UR_OuroborosPrice))
                    (ouro-price-used:decimal (if (<= ouro-price 1.00) 1.00 ouro-price))
                    (ouro-precision:integer (ref-DPTF::UR_Decimals ouro-id))
                    (raw-ouro-amount:decimal (floor (/ ignis-amount (* ouro-price-used 100.0)) ouro-precision))
                    (promile-split:[decimal] (ref-U|ATS::UC_PromilleSplit 15.0 raw-ouro-amount ouro-precision))
                    (ouro-remainder-amount:decimal (floor (at 0 promile-split) ouro-precision))
                    (ouro-fee-amount:decimal (at 1 promile-split))
                )
                [ouro-remainder-amount ouro-fee-amount]
            )
        )
    )
    (defun URCv_Sublimate:decimal (ouro-amount:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (enforce (>= ouro-amount 0.99) "Only amounts greater than or equal to 1.0 can be used to make gas!")
            (ref-DPTF::UEV_Amount (ref-DALOS::UR_OuroborosID) ouro-amount)
            (let
                (
                    (ouro-price:decimal (ref-DALOS::UR_OuroborosPrice))
                    (ouro-price-used:decimal (if (<= ouro-price 1.00) 1.00 ouro-price))
                    (ignis-id:string (ref-DALOS::UR_IgnisID))
                )
                (enforce (!= ignis-id BAR) "Gas Token isnt properly set")
                (let
                    (
                        (ignis-precision:integer (ref-DPTF::UR_Decimals ignis-id))
                        (raw-ignis-amount-per-unit:decimal (floor (* ouro-price-used 100.0) ignis-precision))
                        (raw-ignis-amount:decimal (floor (* raw-ignis-amount-per-unit ouro-amount) ignis-precision))
                        (output-ignis-amount:decimal (floor raw-ignis-amount 0))
                    )
                    output-ignis-amount
                )
            )
        )
    )
    (defun URCi_Compress:object{IgnisCollectorV4.OutputCumulator}
        (client:string ignis-amount:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (ouro-remainder-amount:decimal (at 0 (URCv_Compress ignis-amount)))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-TFT::URCi_Transfer ignis-id client ORBR|SC_NAME ignis-amount)
                    (ref-DPTF::URCi_Burn ignis-id ORBR|SC_NAME)
                    (ref-DPTF::URCi_Mint ouro-id ORBR|SC_NAME false)
                    (ref-TFT::URCi_Transfer ouro-id ORBR|SC_NAME client ouro-remainder-amount)
                ]
                [ouro-remainder-amount]
            )
        )
    )
    (defun URCi_Fuel:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (ref-coin:module{stoa-ns.fungible-v1} coin)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (orb-sc ORBR|SC_NAME)
                (present-stoa-balance:decimal (ref-coin::get-balance (ref-DALOS::UR_AccountStoa orb-sc)))
                (w-stoa:string (ref-DALOS::UR_WrappedStoaID))
            )
            (if (and (!= w-stoa BAR) (> present-stoa-balance 0.0))
                (let
                    (
                        (liquid-idx:string (at 0 (ref-DPTF::UR_RewardToken w-stoa)))
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (ref-LIQUID::URCi_WrapStoa orb-sc present-stoa-balance)
                            (ref-ATSU::URCi_Fuel orb-sc liquid-idx w-stoa present-stoa-balance)
                        ]
                        []
                    )
                )
                EOC
            )
        )
    )
    (defun URCi_Sublimate:object{IgnisCollectorV4.OutputCumulator}
        (client:string target:string ouro-amount:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ouro-precision:integer (ref-DPTF::UR_Decimals ouro-id))
                (ouro-remainder-amount:decimal (at 0 (ref-U|ATS::UC_PromilleSplit 10.0 ouro-amount ouro-precision)))
                (ignis-amount:decimal (URCv_Sublimate ouro-remainder-amount))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-TFT::URCi_Transfer ouro-id client ORBR|SC_NAME ouro-amount)
                    (ref-DPTF::URCi_Burn ouro-id ORBR|SC_NAME)
                    (ref-DPTF::URCi_Mint ignis-id ORBR|SC_NAME false)
                    (ref-TFT::URCi_Transfer ignis-id ORBR|SC_NAME target ignis-amount)
                ]
                [ignis-amount]
            )
        )
    )
    (defun URCi_SublimateV2:object{IgnisCollectorV4.OutputCumulator}
        (client:string target:string ouro-amount:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ouro-precision:integer (ref-DPTF::UR_Decimals ouro-id))
                (ouro-remainder-amount:decimal (at 0 (ref-U|ATS::UC_PromilleSplit 10.0 ouro-amount ouro-precision)))
                (ignis-amount:decimal (URCv_Sublimate ouro-remainder-amount))
                (frozen-state:bool (ref-DPTF::UR_AccountFrozenState ouro-id client))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (if (not frozen-state)
                        (ref-DPTF::URCi_ToggleFreezeAccount ouro-id)
                        EOC
                    )
                    (ref-DPTF::URCi_WipeSlim ouro-id)
                    (ref-DPTF::URCi_ToggleFreezeAccount ouro-id)
                    (ref-DPTF::URCi_Mint ignis-id ORBR|SC_NAME false)
                    (ref-TFT::URCi_Transfer ignis-id ORBR|SC_NAME target ignis-amount)
                ]
                [ignis-amount]
            )
        )
    )
    (defun URCi_WithdrawFees:object{IgnisCollectorV4.OutputCumulator}
        (id:string target:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (withdraw-amount:decimal (ref-DPTF::UR_AccountSupply id ORBR|SC_NAME))
                (price:decimal (ref-IGNIS::UC_IgnisDeter "fee-withdraw"))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-IGNIS::UDC_ConstructOutputCumulator price ORBR|SC_NAME trigger [])
                    (ref-TFT::URCi_Transfer id ORBR|SC_NAME target withdraw-amount)
                ]
                []
            )
        )
    )
    (defun UEV_Exchange ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (gas-id:string (ref-DALOS::UR_IgnisID))
            )
            (enforce (!= ouro-id BAR) "Ouroboros is not set")
            (enforce (!= gas-id BAR) "Ignis is not set")
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (orb-sc ORBR|SC_NAME)
                (o-rm:bool (ref-DPTF::UR_AccountRoleMint ouro-id orb-sc))
                (o-rb:bool (ref-DPTF::UR_AccountRoleBurn ouro-id orb-sc))
                (t1:bool (and o-rm o-rb))
                (g-rm:bool (ref-DPTF::UR_AccountRoleMint gas-id orb-sc))
                (g-rb:bool (ref-DPTF::UR_AccountRoleBurn gas-id orb-sc))
                (t2:bool (and g-rm g-rb))
                (t3:bool (and t1 t2))
            )
            (enforce t3 "Permission invalid for Ignis Exchange")
        ))
    )
    (defun XB_Compress:object{IgnisCollectorV4.OutputCumulator}
        (patron:string client:string ignis-amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (ignis-to-ouro:[decimal] (URCv_Compress ignis-amount))
                (ouro-remainder-amount:decimal (at 0 ignis-to-ouro))
            )
            (with-capability (IGNIS|XB>COMPRESS client)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (ref-TFT::C_Transfer patron client ORBR|SC_NAME ignis-id ignis-amount true)
                        (ref-DPTF::C_Burn patron ORBR|SC_NAME ignis-id ignis-amount)
                        (ref-DPTF::C_Mint patron ORBR|SC_NAME ouro-id ouro-remainder-amount false)
                        (ref-TFT::C_Transfer patron ORBR|SC_NAME client ouro-id ouro-remainder-amount true)
                    ]
                    [ouro-remainder-amount]
                )
            )
        )
    )
    (defun C_Compress:object{IgnisCollectorV4.OutputCumulator}
        (executor:string ignis-amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (ignis-to-ouro:[decimal] (URCv_Compress ignis-amount))
                (ouro-remainder-amount:decimal (at 0 ignis-to-ouro))
            )
            (with-capability (IGNIS|C>COMPRESS executor)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (ref-TFT::C_Transfer executor executor ORBR|SC_NAME ignis-id ignis-amount true)
                        (ref-DPTF::C_Burn executor ORBR|SC_NAME ignis-id ignis-amount)
                        (ref-DPTF::C_Mint executor ORBR|SC_NAME ouro-id ouro-remainder-amount false)
                        (ref-TFT::C_Transfer executor ORBR|SC_NAME executor ouro-id ouro-remainder-amount true)
                    ]
                    [ouro-remainder-amount]
                )
            )
        )
    )
    (defun C_Fuel:object{IgnisCollectorV4.OutputCumulator} (patron:string )
        (P|UEV_IMC)
        (let
            (
                (ref-coin:module{stoa-ns.fungible-v1} coin)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (orb-sc ORBR|SC_NAME)
                (orb-stoa ORBR|SC_STOA-NAME)
                (lq-stoa (ref-LIQUID::GOV|LIQUID|SC_STOA-NAME))
                (present-stoa-balance:decimal (ref-coin::get-balance (ref-DALOS::UR_AccountStoa orb-sc)))
                (w-stoa:string (ref-DALOS::UR_WrappedStoaID))
            )
            (if (!= w-stoa BAR)
                (let
                    (
                        (w-stoa-as-rt:[string] (ref-DPTF::UR_RewardToken w-stoa))
                        (liquid-idx:string (at 0 w-stoa-as-rt))
                    )
                    (if (> present-stoa-balance 0.0)
                        (with-capability (LIQUIDFUEL|C>ADMIN_FUEL)
                            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                [
                                    (ref-LIQUID::C_WrapStoa patron orb-sc present-stoa-balance)
                                    (ref-ATSU::C_Fuel patron orb-sc liquid-idx w-stoa present-stoa-balance)
                                ]
                                []
                            )
                        )
                        EOC
                    )
                )
                EOC
            )
        )
    )
    (defun C_Sublimate:object{IgnisCollectorV4.OutputCumulator}
        (executor:string executee:string ouro-amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ouro-precision:integer (ref-DPTF::UR_Decimals ouro-id))
                (ouro-split:[decimal] (ref-U|ATS::UC_PromilleSplit 10.0 ouro-amount ouro-precision))
                (ouro-remainder-amount:decimal (at 0 ouro-split))
                (ignis-amount:decimal (URCv_Sublimate ouro-remainder-amount))
            )
            (with-capability (IGNIS|C>SUBLIMATE executor executee)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (ref-TFT::C_Transfer executor executor ORBR|SC_NAME ouro-id ouro-amount true)
                        (ref-DPTF::C_Burn executor ORBR|SC_NAME ouro-id ouro-amount)
                        (ref-DPTF::C_Mint executor ORBR|SC_NAME ignis-id ignis-amount false)
                        (ref-TFT::C_Transfer executor ORBR|SC_NAME executee ignis-id ignis-amount true)
                    ]
                    [ignis-amount]
                )
            )
        )
    )
    (defun C_SublimateV2:object{IgnisCollectorV4.OutputCumulator}
        (executor:string executee:string ouro-amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ouro-precision:integer (ref-DPTF::UR_Decimals ouro-id))
                (ouro-split:[decimal] (ref-U|ATS::UC_PromilleSplit 10.0 ouro-amount ouro-precision))
                (ouro-remainder-amount:decimal (at 0 ouro-split))
                (ignis-amount:decimal (URCv_Sublimate ouro-remainder-amount))
                (frozen-state:bool (ref-DPTF::UR_AccountFrozenState ouro-id executor))
            )
            (with-capability (IGNIS|C>SUBLIMATE executor executee)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (if (not frozen-state)
                            (ref-DPTF::C_ToggleFreezeAccount executor (ref-DPTF::UR_Konto ouro-id) executor ouro-id true)
                            EOC
                        )
                        (ref-DPTF::C_WipeSlim executor (ref-DPTF::UR_Konto ouro-id) executor ouro-id ouro-amount)
                        (ref-DPTF::C_ToggleFreezeAccount executor (ref-DPTF::UR_Konto ouro-id) executor ouro-id false)
                        (ref-DPTF::C_Mint executor ORBR|SC_NAME ignis-id ignis-amount false)
                        (ref-TFT::C_Transfer executor ORBR|SC_NAME executee ignis-id ignis-amount true)
                    ]
                    [ignis-amount]
                )
            )
        )
    )
    (defun C_WithdrawFees:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string)
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV5} TFT)
                (withdraw-amount:decimal (ref-DPTF::UR_AccountSupply id ORBR|SC_NAME))
                (price:decimal (ref-IGNIS::UC_IgnisDeter "fee-withdraw"))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (enforce (> withdraw-amount 0.0) (format "There are no {} fees to be withdrawn from {}" [id ORBR|SC_NAME]))
            (with-capability (OUROBOROS|C>WITHDRAW executor id executee)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (ref-IGNIS::UDC_ConstructOutputCumulator price ORBR|SC_NAME trigger [])
                        (ref-TFT::C_Transfer patron ORBR|SC_NAME executee id withdraw-amount true)
                    ]
                    []
                )
            )
        )
    )
)


;; --- tables for 13_OUROBOROS.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_01/2_Core/14_SWPT.pact ====================
;; SwapTracerV4: already deployed and unchanged -- see LIVE_INTERFACES

(module SWPT GOV
    (implements OuronetPolicyV2)
    (implements SwapTracerV4)
    (defconst GOV|MD_SWPT                               (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|SWPT_ADMIN)))
    (defcap GOV|SWPT_ADMIN ()                           (enforce-guard GOV|MD_SWPT))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})                        
    (deftable P|MT:{OuronetPolicyV2.P|MS})                      
    (defcap P|SWPT|CALLER ()
        true
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        (with-capability (GOV|SWPT_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|SWPT_ADMIN)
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
        (with-capability (GOV|SWPT_ADMIN)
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
        (with-capability (GOV|SWPT_ADMIN)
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
                (ref-P|BRD:module{OuronetPolicyV2} BRD)
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|ATS:module{OuronetPolicyV2} ATS)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (ref-P|VST:module{OuronetPolicyV2} VST)
                (ref-P|LIQUID:module{OuronetPolicyV2} LIQUID)
                (ref-P|ORBR:module{OuronetPolicyV2} OUROBOROS)
                (mg:guard (create-capability-guard (P|SWPT|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|ATS::P|A_AddIMP mg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            (ref-P|VST::P|A_AddIMP mg)
            (ref-P|LIQUID::P|A_AddIMP mg)
            (ref-P|ORBR::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst TOPOLOGY_VERSION_KEY                      "topology-version")
    (defconst MAX_ROUTE_NODES                           7)
    (defconst MAX_ATTEMPTS_HARD_CAP                     50000)
    (defschema SWPT|GraphSchema
        neighbours:[object{SwapTracerV4.NeighbourEdge}]
    )
    (deftable SWPT|Graph:{SWPT|GraphSchema})                    
    (deftable SWPT|PathCache:{SwapTracerV4.PathCacheRow})       
    (deftable SWPT|TopologyVersion:{SwapTracerV4.TopologyVersionRow})  
    (defcap SECURE ()
        true
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UC_FindNeighbourIndex:[integer] (neighbours:[object{SwapTracerV4.NeighbourEdge}] token:string)
        (let
            (
                (l:integer (length neighbours))
            )
            (if (= l 0)
                []
                (fold
                    (lambda
                        (acc:[integer] idx:integer)
                        (if (!= acc [])
                            acc
                            (if (= (at "token" (at idx neighbours)) token) [idx] [])
                        )
                    )
                    []
                    (enumerate 0 (- l 1))
                )
            )
        )
    )
    (defun UC_ExcludeEdges:[string] (swpairs:[string] exclude:[string])
        (filter (lambda (s:string) (not (contains s exclude))) swpairs)
    )
    (defun UC_MakeGraphFromRaw:[object{BreadthFirstSearchV2.GraphNode}]
        (input:string output:string swpairs:[string] raw-graph:[object{SwapTracerV4.RawGraphNode}])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (nodes:[string] (ref-U|SWP::UC_MakeGraphNodes input output swpairs))
            )
            (if (= 0 (length nodes))
                []
                (fold
                    (lambda
                        (acc:[object{BreadthFirstSearchV2.GraphNode}] idx:integer)
                        (let*
                            (
                                (this-node:string (at idx nodes))
                                (raw-matches:[object{SwapTracerV4.RawGraphNode}]
                                    (filter (lambda (rg:object{SwapTracerV4.RawGraphNode}) (= (at "node" rg) this-node)) raw-graph)
                                )
                                (neighbours:[object{SwapTracerV4.NeighbourEdge}]
                                    (if (= 0 (length raw-matches)) [] (at "neighbours" (at 0 raw-matches)))
                                )
                            )
                            (ref-U|LST::UC_AppL
                                acc
                                {
                                    "node": this-node,
                                    "links":
                                        (map (at "token")
                                            (filter
                                                (lambda (ne:object{SwapTracerV4.NeighbourEdge})
                                                    (!=
                                                        (filter
                                                            (lambda (sp:string) (contains sp swpairs))
                                                            (at "swpairs" ne)
                                                        )
                                                        []
                                                    )
                                                )
                                                neighbours
                                            )
                                        )
                                }
                            )
                        )
                    )
                    []
                    (enumerate 0 (- (length nodes) 1))
                )
            )
        )
    )
    (defun UR_Graph:[object{SwapTracerV4.NeighbourEdge}] (token:string)
        (with-default-read SWPT|Graph token
            {"neighbours" : []}
            {"neighbours" := n}
            n
        )
    )
    (defun UR_PathCacheRaw:object{SwapTracerV4.PathCacheRow} (key:string)
        (with-default-read SWPT|PathCache key
            {"nodes" : [BAR], "edges" : [], "topology-version" : -1}
            {"nodes" := n, "edges" := e, "topology-version" := tv}
            {"nodes" : n, "edges" : e, "topology-version" : tv}
        )
    )
    (defun UR_TopologyVersion:integer ()
        (with-default-read SWPT|TopologyVersion TOPOLOGY_VERSION_KEY
            {"version" : 0}
            {"version" := v}
            v
        )
    )
    (defun URC_TokenNeighbours:[string] (token:string)
        (map (at "token") (UR_Graph token))
    )
    (defun URC_Edges:[string] (t1:string t2:string)
        (let*
            (
                (neighbours:[object{SwapTracerV4.NeighbourEdge}] (UR_Graph t1))
                (idx:[integer] (UC_FindNeighbourIndex neighbours t2))
            )
            (if (= (length idx) 0)
                []
                (at "swpairs" (at (at 0 idx) neighbours))
            )
        )
    )
    (defun URC_EdgesActive:[string] (t1:string t2:string whitelist:[string])
        (filter (lambda (swpair:string) (contains swpair whitelist)) (URC_Edges t1 t2))
    )
    (defun URCx_ShortestChainToTarget:[[string]] (input:string output:string swpairs:[string])
        (let
            (
                (ref-U|BFS:module{BreadthFirstSearchV2} U|BFS)
                (graph:[object{BreadthFirstSearchV2.GraphNode}] (URC_MakeGraph input output swpairs))
                (bfs-obj:object{BreadthFirstSearchV2.BFS} (ref-U|BFS::UC_BFSTargeted graph input output))
            )
            (at "chains" bfs-obj)
        )
    )
    (defun URC_ComputeGraphPath:[string] (input:string output:string swpairs:[string])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (shortest-chains:[[string]] (URCx_ShortestChainToTarget input output swpairs))
            )
            (if (!= shortest-chains [[BAR]])
                (let
                    (
                        (fp:[[string]]
                            (fold
                                (lambda
                                    (acc:[[string]] idx:integer)
                                    (let
                                        (
                                            (e:[string] (at idx shortest-chains))
                                            (l:string (at 0 (take -1 e)))
                                            (check:bool (= l output))
                                        )
                                        (if (not check)
                                            (ref-U|LST::UC_RemoveItem acc e)
                                            acc
                                        )
                                    )
                                )
                                shortest-chains
                                (enumerate 0 (- (length shortest-chains) 1))
                            )
                        )
                    )
                    (if (> (length fp) 0) (at 0 fp) [BAR])
                )
                [BAR]
            )
        )
    )
    (defun URC_ShortestChainPerNode:[[string]] (input:string output:string swpairs:[string])
        (let
            (
                (ref-U|BFS:module{BreadthFirstSearchV2} U|BFS)
                (graph:[object{BreadthFirstSearchV2.GraphNode}] (URC_MakeGraph input output swpairs))
                (bfs-obj:object{BreadthFirstSearchV2.BFS} (ref-U|BFS::UC_BFS graph input))
            )
            (at "chains" bfs-obj)
        )
    )
    (defun URC_RouteEdges:[string] (nodes:[string] swpairs:[string])
        (if (or (= nodes [BAR]) (< (length nodes) 2))
            []
            (fold
                (lambda
                    (acc:[string] idx:integer)
                    (+ acc (URC_EdgesActive (at idx nodes) (at (+ idx 1) nodes) swpairs))
                )
                []
                (enumerate 0 (- (length nodes) 2))
            )
        )
    )
    (defun URC_ComputeAlternateRoutes:[[string]] (input:string output:string swpairs:[string])
        (let*
            (
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (full-nodes:[string] (ref-U|SWP::UC_MakeGraphNodes input output swpairs))
                (raw-graph:[object{SwapTracerV4.RawGraphNode}] (URC_FetchRawGraph full-nodes))
            )
            (URC_ComputeAlternateRoutesFromRaw input output swpairs raw-graph)
        )
    )
    (defun URC_ComputeAlternateRoutesFromRaw:[[string]]
        (input:string output:string swpairs:[string] raw-graph:[object{SwapTracerV4.RawGraphNode}])
        (let*
            (
                (route1:[string]
                    (if (= swpairs []) [BAR] (URC_ComputeGraphPathFromRaw input output swpairs raw-graph))
                )
                (swpairs2:[string]
                    (if (= route1 [BAR])
                        swpairs
                        (UC_ExcludeEdges swpairs (URC_RouteEdges route1 swpairs))
                    )
                )
                (route2:[string]
                    (if (or (= route1 [BAR]) (= swpairs2 []))
                        [BAR]
                        (URC_ComputeGraphPathFromRaw input output swpairs2 raw-graph)
                    )
                )
                (swpairs3:[string]
                    (if (= route2 [BAR])
                        swpairs2
                        (UC_ExcludeEdges swpairs2 (URC_RouteEdges route2 swpairs2))
                    )
                )
                (route3:[string]
                    (if (or (= route2 [BAR]) (= swpairs3 []))
                        [BAR]
                        (URC_ComputeGraphPathFromRaw input output swpairs3 raw-graph)
                    )
                )
            )
            (filter (lambda (r:[string]) (!= r [BAR])) [route1 route2 route3])
        )
    )
    (defun URC_ComputeAllRoutes:[[string]]
        (input:string output:string swpairs:[string] max-attempts:integer)
        (let
            (
                (capped-attempts:integer (if (> max-attempts MAX_ATTEMPTS_HARD_CAP) MAX_ATTEMPTS_HARD_CAP max-attempts))
            )
            (if (or (= swpairs []) (<= capped-attempts 0))
                []
                (at 0
                    (fold
                        (lambda
                            (acc:list idx:integer)
                            (if (at 2 acc)
                                acc
                                (let*
                                    (
                                        (remaining:[string] (at 1 acc))
                                        (route:[string]
                                            (if (= remaining [])
                                                [BAR]
                                                (URC_ComputeGraphPath input output remaining)
                                            )
                                        )
                                    )
                                    (if (= route [BAR])
                                        [(at 0 acc) remaining true]
                                        (let*
                                            (
                                                (route-edges:[string] (URC_RouteEdges route remaining))
                                                (new-remaining:[string] (UC_ExcludeEdges remaining route-edges))
                                                (within-depth-cap:bool (<= (length route) MAX_ROUTE_NODES))
                                                (new-routes:[[string]]
                                                    (if within-depth-cap
                                                        (+ (at 0 acc) [route])
                                                        (at 0 acc)
                                                    )
                                                )
                                            )
                                            [new-routes new-remaining false]
                                        )
                                    )
                                )
                            )
                        )
                        [[] swpairs false]
                        (enumerate 0 (- capped-attempts 1))
                    )
                )
            )
        )
    )
    (defun URC_MakeGraph:[object{BreadthFirstSearchV2.GraphNode}] (input:string output:string swpairs:[string])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (nodes:[string] (ref-U|SWP::UC_MakeGraphNodes input output swpairs))
            )
            (if (= 0 (length nodes))
                []
                (fold
                    (lambda
                        (acc:[object{BreadthFirstSearchV2.GraphNode}] idx:integer)
                        (ref-U|LST::UC_AppL
                            acc
                            {
                                "node": (at idx nodes),
                                "links":
                                    (filter
                                        (lambda (n:string) (!= (URC_EdgesActive (at idx nodes) n swpairs) []))
                                        (URC_TokenNeighbours (at idx nodes))
                                    )
                            }
                        )
                    )
                    []
                    (enumerate 0 (- (length nodes) 1))
                )
            )
        )
    )
    (defun URC_FetchRawGraph:[object{SwapTracerV4.RawGraphNode}] (nodes:[string])
        (map
            (lambda (n:string) {"node": n, "neighbours": (UR_Graph n)})
            nodes
        )
    )
    (defun URC_ShortestChainPerNodeFromRaw:[[string]]
        (input:string output:string swpairs:[string] raw-graph:[object{SwapTracerV4.RawGraphNode}])
        (let
            (
                (ref-U|BFS:module{BreadthFirstSearchV2} U|BFS)
                (graph:[object{BreadthFirstSearchV2.GraphNode}]
                    (UC_MakeGraphFromRaw input output swpairs raw-graph)
                )
                (bfs-obj:object{BreadthFirstSearchV2.BFS} (ref-U|BFS::UC_BFS graph input))
            )
            (at "chains" bfs-obj)
        )
    )
    (defun URCx_ShortestChainToTargetFromRaw:[[string]]
        (input:string output:string swpairs:[string] raw-graph:[object{SwapTracerV4.RawGraphNode}])
        (let
            (
                (ref-U|BFS:module{BreadthFirstSearchV2} U|BFS)
                (graph:[object{BreadthFirstSearchV2.GraphNode}]
                    (UC_MakeGraphFromRaw input output swpairs raw-graph)
                )
                (bfs-obj:object{BreadthFirstSearchV2.BFS} (ref-U|BFS::UC_BFSTargeted graph input output))
            )
            (at "chains" bfs-obj)
        )
    )
    (defun URC_ComputeGraphPathFromRaw:[string]
        (input:string output:string swpairs:[string] raw-graph:[object{SwapTracerV4.RawGraphNode}])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (shortest-chains:[[string]]
                    (URCx_ShortestChainToTargetFromRaw input output swpairs raw-graph)
                )
            )
            (if (!= shortest-chains [[BAR]])
                (let
                    (
                        (fp:[[string]]
                            (fold
                                (lambda
                                    (acc:[[string]] idx:integer)
                                    (let
                                        (
                                            (e:[string] (at idx shortest-chains))
                                            (l:string (at 0 (take -1 e)))
                                            (check:bool (= l output))
                                        )
                                        (if (not check)
                                            (ref-U|LST::UC_RemoveItem acc e)
                                            acc
                                        )
                                    )
                                )
                                shortest-chains
                                (enumerate 0 (- (length shortest-chains) 1))
                            )
                        )
                    )
                    (if (> (length fp) 0) (at 0 fp) [BAR])
                )
                [BAR]
            )
        )
    )
    (defun URC_ShortestChainPerNodeFromGraph:[[string]]
        (input:string graph:[object{BreadthFirstSearchV2.GraphNode}])
        (let
            (
                (ref-U|BFS:module{BreadthFirstSearchV2} U|BFS)
                (bfs-obj:object{BreadthFirstSearchV2.BFS} (ref-U|BFS::UC_BFS graph input))
            )
            (at "chains" bfs-obj)
        )
    )
    (defun URCx_ShortestChainToTargetFromGraph:[[string]]
        (input:string output:string graph:[object{BreadthFirstSearchV2.GraphNode}])
        (let
            (
                (ref-U|BFS:module{BreadthFirstSearchV2} U|BFS)
                (bfs-obj:object{BreadthFirstSearchV2.BFS} (ref-U|BFS::UC_BFSTargeted graph input output))
            )
            (at "chains" bfs-obj)
        )
    )
    (defun URC_ComputeGraphPathFromGraph:[string]
        (input:string output:string graph:[object{BreadthFirstSearchV2.GraphNode}])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (shortest-chains:[[string]]
                    (URCx_ShortestChainToTargetFromGraph input output graph)
                )
            )
            (if (!= shortest-chains [[BAR]])
                (let
                    (
                        (fp:[[string]]
                            (fold
                                (lambda
                                    (acc:[[string]] idx:integer)
                                    (let
                                        (
                                            (e:[string] (at idx shortest-chains))
                                            (l:string (at 0 (take -1 e)))
                                            (check:bool (= l output))
                                        )
                                        (if (not check)
                                            (ref-U|LST::UC_RemoveItem acc e)
                                            acc
                                        )
                                    )
                                )
                                shortest-chains
                                (enumerate 0 (- (length shortest-chains) 1))
                            )
                        )
                    )
                    (if (> (length fp) 0) (at 0 fp) [BAR])
                )
                [BAR]
            )
        )
    )
    (defun URC_ReadPathCache:object{SwapTracerV4.PathCacheRow} (token-a:string token-b:string)
        (let*
            (
                (key-fwd:string (+ (+ token-a "|") token-b))
                (row-fwd:object{SwapTracerV4.PathCacheRow} (UR_PathCacheRaw key-fwd))
            )
            (if (!= (at "nodes" row-fwd) [BAR])
                row-fwd
                (let*
                    (
                        (key-rev:string (+ (+ token-b "|") token-a))
                        (row-rev:object{SwapTracerV4.PathCacheRow} (UR_PathCacheRaw key-rev))
                    )
                    (if (!= (at "nodes" row-rev) [BAR])
                        {
                            "nodes" : (reverse (at "nodes" row-rev)),
                            "edges" : (reverse (at "edges" row-rev)),
                            "topology-version" : (at "topology-version" row-rev)
                        }
                        {"nodes" : [BAR], "edges" : [], "topology-version" : -1}
                    )
                )
            )
        )
    )
    (defun URC_ReadPathCacheFresh:object{SwapTracerV4.PathCacheRow} (token-a:string token-b:string)
        (let*
            (
                (row:object{SwapTracerV4.PathCacheRow} (URC_ReadPathCache token-a token-b))
                (current-version:integer (UR_TopologyVersion))
            )
            (if (< (at "topology-version" row) current-version)
                {"nodes" : [BAR], "edges" : [], "topology-version" : -1}
                row
            )
        )
    )
    (defun URC_EdgeConnects:bool (i-id:string o-id:string swpair:string)
        (contains swpair (URC_Edges i-id o-id))
    )
    (defun URC_ValidatePathStructure:bool (nodes:[string] edges:[string])
        (if (= nodes [BAR])
            false
            (if
                (fold (or) false
                    [
                        (> (length nodes) 7)
                        (> (length edges) 6)
                        (!= (length edges) (- (length nodes) 1))
                    ]
                )
                false
                (if (= (length edges) 0)
                    true
                    (fold
                        (lambda
                            (acc:bool idx:integer)
                            (and acc (URC_EdgeConnects (at idx nodes) (at (+ idx 1) nodes) (at idx edges)))
                        )
                        true
                        (enumerate 0 (- (length edges) 1))
                    )
                )
            )
        )
    )
    (defun XE_UpdateGraph (swpair:string)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_UpdateGraphForSwpair swpair)
        )
    )
    (defun XI_UpdateGraphForSwpair (swpair:string)
        (require-capability (SECURE))
        (let*
            (
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (tokens:[string] (ref-U|SWP::UC_TokensFromSwpairString swpair))
                (n:integer (length tokens))
            )
            (map
                (lambda (i:integer)
                    (map
                        (lambda (j:integer)
                            (if (= i j)
                                BAR
                                (XI_UpdatePair (at i tokens) (at j tokens) swpair)
                            )
                        )
                        (enumerate 0 (- n 1))
                    )
                )
                (enumerate 0 (- n 1))
            )
        )
    )
    (defun XI_UpdatePair (from:string to:string swpair:string)
        (require-capability (SECURE))
        (let*
            (
                (existing:[object{SwapTracerV4.NeighbourEdge}] (UR_Graph from))
                (idx:[integer] (UC_FindNeighbourIndex existing to))
                (is-new-pair:bool (= (length idx) 0))
                (old-swpairs:[string]
                    (if is-new-pair
                        []
                        (at "swpairs" (at (at 0 idx) existing))
                    )
                )
                (is-new-swpair:bool (not (contains swpair old-swpairs)))
                (did-change:bool (or is-new-pair is-new-swpair))
                (new-neighbours:[object{SwapTracerV4.NeighbourEdge}]
                    (if is-new-pair
                        (+ existing [{"token": to, "swpairs": [swpair]}])
                        (let*
                            (
                                (i:integer (at 0 idx))
                                (new-swpairs:[string]
                                    (if is-new-swpair
                                        (+ old-swpairs [swpair])
                                        old-swpairs
                                    )
                                )
                            )
                            (+ (+ (take i existing) [{"token": to, "swpairs": new-swpairs}]) (drop (+ i 1) existing))
                        )
                    )
                )
            )
            (write SWPT|Graph from {"neighbours": new-neighbours})
            (if did-change (XI_BumpTopologyVersion) "no-op")
        )
    )
    (defun XI_BumpTopologyVersion ()
        (require-capability (SECURE))
        (write SWPT|TopologyVersion TOPOLOGY_VERSION_KEY
            {"version": (+ (UR_TopologyVersion) 1)}
        )
    )
    (defun XI_RegisterPath (token-a:string token-b:string nodes:[string] edges:[string])
        (require-capability (SECURE))
        (let*
            (
                (key-fwd:string (+ (+ token-a "|") token-b))
                (key-rev:string (+ (+ token-b "|") token-a))
                (row-fwd:object{SwapTracerV4.PathCacheRow} (UR_PathCacheRaw key-fwd))
                (row-rev:object{SwapTracerV4.PathCacheRow} (UR_PathCacheRaw key-rev))
                (already-fwd:bool (!= (at "nodes" row-fwd) [BAR]))
                (already-rev:bool (!= (at "nodes" row-rev) [BAR]))
                (current-version:integer (UR_TopologyVersion))
                (new-row:object{SwapTracerV4.PathCacheRow}
                    {"nodes": nodes, "edges": edges, "topology-version": current-version}
                )
            )
            (if (and (not already-fwd) (not already-rev))
                (insert SWPT|PathCache key-fwd new-row)
                (if already-fwd
                    (if (< (at "topology-version" row-fwd) current-version)
                        (write SWPT|PathCache key-fwd new-row)
                        "already fresh, no-op"
                    )
                    (if (< (at "topology-version" row-rev) current-version)
                        (write SWPT|PathCache key-rev new-row)
                        "already fresh, no-op"
                    )
                )
            )
        )
    )
    (defun XE_RegisterPath (token-a:string token-b:string nodes:[string] edges:[string])
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_RegisterPath token-a token-b nodes edges)
        )
    )
)


;; --- tables for 14_SWPT.pact (5 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table SWPT|Graph)
;; (create-table SWPT|PathCache)
;; (create-table SWPT|TopologyVersion)

