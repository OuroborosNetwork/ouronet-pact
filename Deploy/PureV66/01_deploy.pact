;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 1 of 1
;; This is STEP 1 of 1 in the full sequence (see Deploy/MANIFEST.md).
;; NOTHING precedes it.
;; 1 source file(s), 117,889 gas measured in the REPL gas model, 67,833 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact
;;
;; TOTAL: 0 interface(s), 1 module(s), 7 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact
;;      module     AQP-DSA
;;      table      P|T
;;      table      P|MT
;;      table      DSA|T|Template
;;      table      DSA|T|Agency
;;      table      DSA|T|OracleAuth
;;      table      DSA|T|OperatorAgency
;;      table      DSA|T|AgencyAdmin
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact ==============
;; DsaV10: already deployed and unchanged -- see LIVE_INTERFACES

(module AQP-DSA GOV
    (implements OuronetPolicyV2)
    (implements DsaV10)
    (defconst GOV|MD_DSA                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DSA_ADMIN)))
    (defcap GOV|DSA_ADMIN ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (master:string "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
                (g1:guard GOV|MD_DSA)
                (g2:guard (ref-DALOS::UR_AccountGuard master))
            )
            (enforce-one
                "DSA Ownership not verified"
                [
                    (enforce-guard g1)
                    (enforce-guard g2)
                ]
            )
        )
    )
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
    (defcap P|DSA|CALLER ()
        true
    )
    (defcap P|DSA|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DSA|CALLER))
        (compose-capability (SECURE))
    )
    (defcap P|DT ()
        (compose-capability (P|DSA|REMOTE-GOV))
        (compose-capability (P|DSA|CALLER))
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
        (with-capability (GOV|DSA_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|DSA_ADMIN)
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
        (with-capability (GOV|DSA_ADMIN)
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
        (with-capability (GOV|DSA_ADMIN)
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
                (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                (ref-P|RPS:module{OuronetPolicyV2} RPS)
                (mg:guard (create-capability-guard (P|DSA|CALLER)))
            )
            (ref-P|FVT::P|A_AddIMP mg)
            (ref-P|RPS::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst DSA_FEE_MIN:integer 1)
    (defconst DSA_FEE_MAX:integer 500)
    (defconst DSA_UPTIME_FULL:integer 1000)
    (defconst GAS|DEFINE-VAULT:decimal                      (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-dsa-vault")))
    (defconst GAS|OPEN-AGENCY:decimal                       (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-dsa-agency")))
    (defconst GAS|RECOMPUTE-CAPTURE:decimal                 (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "recompute-capture")))
    (defconst GAS|SET-ORACLE-AUTH:decimal                   (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "set-oracle-auth")))
    (defconst GAS|ORACLE-WRITE:decimal                      (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "oracle-write")))
    (defconst GAS|WITHDRAW-ROYALTY:decimal                  (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "royalty-dispose")))
    (defconst GAS|BURN-ROYALTY:decimal                      (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "royalty-dispose")))
    (defconst GAS|FUEL-ROYALTY:decimal                      (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "royalty-fuel")))
    (defconst GAS|SET-AGENCY-FEE:decimal                    (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "set-agency-fee")))
    (defconst GAS|SET-AGENCY-ADMIN:decimal                  (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "set-agency-admin")))
    (defconst DSA_UPTIME_MIN:integer 0)
    (defconst DSA_FEE_FLOOR_BASE:integer 50)
    (defconst DSA_TOPUP_MIN:integer 1)
    (defconst DSA_TOPUP_MAX:integer 99)
    (defconst DSA_SLOTS_UNSET:integer 0)
    (defconst CT_DSA_NO_CAP:decimal -1.0)
    (defschema DSA|AgencyAdmin
        admin-name:string                                       
        slot-limit:integer                                      
        topup-pct:integer                                       
        fvt-id:string
        score-entity-id:string
    )
    (deftable DSA|T|Template:{AcquisitionSchemasV10.DSA|Template})                    
    (deftable DSA|T|Agency:{AcquisitionSchemasV10.DSA|Agency})                        
    (deftable DSA|T|OracleAuth:{AcquisitionSchemasV10.DSA|OracleAuth})                
    (deftable DSA|T|OperatorAgency:{AcquisitionSchemasV10.DSA|OperatorAgency})        
    (deftable DSA|T|AgencyAdmin:{DSA|AgencyAdmin})              
    (defcap SECURE ()
        true
    )
    (defcap DSA|C>DEFINE-VAULT
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0) "DSA vault must be a class-0 FVT")
                (enforce (= executor fvt-owner) "Only the FVT owner may define the delegation vault")
                (enforce (> unit-score 0) "unit-score must be positive")
                (enforce (not (URC_DsaTemplateExists fvt-id)) "This FVT is already a DSA vault")
                (enforce (= (ref-RPS::UR_FVT|MemberLinkCount fvt-id) 0)
                    "A vault with members cannot become a delegation vault — it is defined as one or not at all")
                (enforce (ref-SCR::URC_ScoreEntityModelExists model-id)
                    "The score-entity model every agency instantiates must exist")
                (enforce
                    (or (= multiplet-family-id BAR)
                        (and (ref-RPS::URC_MultipletFamilyExists multiplet-family-id)
                             (ref-RPS::UR_FVT-MF|Active multiplet-family-id)))
                    "The ladder family every agency's rewards route through must exist and be active, or BAR to pay flat"
                )
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
            )
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>OPEN-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @event
        (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
        (UEV_AgencyFeeAllowed executor fee-per-mille)
        (UEV_AgencyMatchesTemplate fvt-id score-entity-id)
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>RECOMPUTE-CAPTURE (patron:string fvt-id:string score-entity-id:string)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (ref-RPS::UR_FVT-SEL|Delegation fvt-id score-entity-id) "Score entity is not a delegation member")
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>SET-ORACLE-AUTH (patron:string executor:string fvt-id:string)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
                (enforce (= executor fvt-owner) "Only the FVT owner may set the oracle authority")
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
            )
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>WITHDRAW-ROYALTY (patron:string executor:string fvt-id:string)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
                (enforce (= executor fvt-owner) "Only the FVT owner may withdraw royalty")
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
            )
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>BURN-ROYALTY (patron:string executor:string fvt-id:string)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
                (enforce (= executor fvt-owner) "Only the FVT owner may burn royalty")
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
            )
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>FUEL-ROYALTY (patron:string executor:string fvt-id:string swpair:string)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
                (enforce (= executor fvt-owner) "Only the FVT owner may fuel with royalty")
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
            )
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>SET-AGENCY-ADMIN-NAME
        (patron:string executor:string fvt-id:string score-entity-id:string admin-name:string)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
                (enforce (= executor fvt-owner) "Only the FVT owner may set an administrative name")
                (enforce (!= (UR_DSA-AGN|Operator fvt-id score-entity-id) BAR)
                    "No such agency on this vault")
                (ref-DALOS::CAP_EnforceAccountOwnership executor)
            )
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>SET-AGENCY-SLOTS
        (patron:string executor:string fvt-id:string score-entity-id:string
         slot-limit:integer topup-pct:integer)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (!= operator BAR) "No such agency on this vault")
            (enforce (= executor operator) "Only the agency's own operator may set its slots")
            (enforce (>= slot-limit DSA_SLOTS_UNSET)
                (format "slot-limit must be {} (unset) or a positive number of units" [DSA_SLOTS_UNSET]))
            (enforce
                (or (= topup-pct 0)
                    (and (>= topup-pct DSA_TOPUP_MIN) (<= topup-pct DSA_TOPUP_MAX)))
                (format "topup-pct must be 0 (none) or {}..{} percent of one unit"
                        [DSA_TOPUP_MIN DSA_TOPUP_MAX]))
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>SET-AGENCY-FEE (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
                (enforce (= executor fvt-owner) "Only the FVT owner may change the agency fee")
                (UEV_AgencyFeeAllowed (UR_DSA-AGN|Operator fvt-id score-entity-id) fee-per-mille)
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
            )
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>CLOSE-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string)
        @event
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS)
              (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id)))
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (not (UR_DSA-AGN|Closed fvt-id score-entity-id)) "Agency is already closed")
            (enforce (= executor operator) "Only the agency's own operator may close it")
            (ref-DALOS::CAP_EnforceAccountOwnership operator)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>REOPEN-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @event
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS)
              (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id)))
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (UR_DSA-AGN|Closed fvt-id score-entity-id) "Agency is not closed")
            (enforce (= executor operator) "Only the agency's own operator may reopen it")
            (UEV_AgencyFeeAllowed executor fee-per-mille)
            (ref-DALOS::CAP_EnforceAccountOwnership operator)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|A>ORACLE-WRITE (fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (enforce-guard (UR_DSA-ORA|Guard fvt-id))
            (enforce (ref-RPS::UR_FVT-SEL|Delegation fvt-id score-entity-id) "Score entity is not a delegation member")
            (enforce (fold (and) true
                [ (>= nodes 0)
                  (>= uptime DSA_UPTIME_MIN)
                  (<= uptime DSA_UPTIME_FULL) ]) "Oracle values out of range (nodes >= 0, uptime 0..1000)")
            (compose-capability (P|SECURE-CALLER))
        ))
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
    (defun UDC_DSA|Template:object{AcquisitionSchemasV10.DSA|Template}
        (model-id:string unit-score:integer active:bool fvt-id:string)
        {"model-id"            : model-id
        ,"unit-score"          : unit-score
        ,"active"              : active
        ,"fvt-id"              : fvt-id}
    )
    (defun UDC_DSA|Agency:object{AcquisitionSchemasV10.DSA|Agency}
        (operator-konto:string fee-per-mille:integer nodes:integer uptime:integer fvt-id:string score-entity-id:string)
        {"operator-konto" : operator-konto
        ,"fee-per-mille"  : fee-per-mille
        ,"nodes"          : nodes
        ,"uptime"         : uptime
        ,"closed"         : false
        ,"display-name"   : BAR
        ,"fvt-id"         : fvt-id
        ,"score-entity-id": score-entity-id}
    )
    (defun UDC_DSA|OperatorAgency:object{AcquisitionSchemasV10.DSA|OperatorAgency}
        (score-entity-id:string pool-id:string fvt-id:string operator-konto:string)
        {"score-entity-id" : score-entity-id
        ,"pool-id"         : pool-id
        ,"fvt-id"          : fvt-id
        ,"operator-konto"  : operator-konto}
    )
    (defun UDC_DSA|OracleAuth:object{AcquisitionSchemasV10.DSA|OracleAuth}
        (oracle-guard:guard fvt-id:string)
        {"oracle-guard" : oracle-guard
        ,"fvt-id"       : fvt-id}
    )
    (defun UCk_Agency:string (fvt-id:string score-entity-id:string)
        (concat [fvt-id BAR score-entity-id])
    )
    (defun UCk_OperatorAgency:string (fvt-id:string operator-konto:string)
        (concat [fvt-id BAR operator-konto])
    )
    (defun UC_EliteIndex:integer (major:integer minor:integer)
        (let
            (
                (ma:integer (if (< major 0) 0 (if (> major 7) 7 major)))
                (mi:integer (if (< minor 1) 1 (if (> minor 7) 7 minor)))
            )
            (if (= ma 0) 0 (+ (* (- ma 1) 7) mi))
        )
    )
    (defun UC_AgencyFeeFloor:integer (elite-index:integer)
        (let
            (
                (f:integer (- DSA_FEE_FLOOR_BASE elite-index))
            )
            (if (< f DSA_FEE_MIN) DSA_FEE_MIN f)
        )
    )
    (defun UC_CaptureWeight:decimal (capture-units:decimal uptime:integer)
        (* capture-units (/ (dec uptime) (dec DSA_UPTIME_FULL)))
    )
    (defun UR_DSA-TMP|Template:object{AcquisitionSchemasV10.DSA|Template} (fvt-id:string)
        (read DSA|T|Template fvt-id)
    )
    (defun UR_DSA-TMP|ModelId:string (fvt-id:string)
        (at "model-id" (read DSA|T|Template fvt-id ["model-id"]))
    )
    (defun UR_DSA-TMP|UnitScore:integer (fvt-id:string)
        (at "unit-score" (read DSA|T|Template fvt-id ["unit-score"]))
    )
    (defun UR_DSA-TMP|Active:bool (fvt-id:string)
        (at "active" (read DSA|T|Template fvt-id ["active"]))
    )
    (defun UR_DSA-AGN|Agency:object{AcquisitionSchemasV10.DSA|Agency} (fvt-id:string score-entity-id:string)
        (with-default-read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)
            {"operator-konto": "", "fee-per-mille": DSA_FEE_MIN, "nodes": 0, "uptime": DSA_UPTIME_FULL
            ,"fvt-id": fvt-id, "score-entity-id": score-entity-id}
            {"operator-konto":= op, "fee-per-mille":= fee, "nodes":= n, "uptime":= u, "fvt-id":= fid, "score-entity-id":= seid}
            (UDC_DSA|Agency op fee n u fid seid)
        )
    )
    (defun UR_DSA-AGN|Operator:string (fvt-id:string score-entity-id:string)
        (at "operator-konto" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun URC_DsaOperatorHasAgency:bool (fvt-id:string operator-konto:string)
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"score-entity-id" : BAR} {"score-entity-id" := sid} (!= sid BAR))
    )
    (defun UR_DSA-OPA|ScoreEntityId:string (fvt-id:string operator-konto:string)
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"score-entity-id" : BAR} {"score-entity-id" := v} v)
    )
    (defun UR_DSA-OPA|PoolId:string (fvt-id:string operator-konto:string)
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"pool-id" : BAR} {"pool-id" := v} v)
    )
    (defun UR_DSA-AGN|Closed:bool (fvt-id:string score-entity-id:string)
        (let ((row:object (try {} (read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)))))
            (if (contains "closed" row) (at "closed" row) false))
    )
    (defun UR_DSA-AGN|DisplayName:string (fvt-id:string score-entity-id:string)
        (let ((row:object (try {} (read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)))))
            (if (contains "display-name" row) (at "display-name" row) BAR))
    )
    (defun UR_DSA-AGN|FeePerMille:integer (fvt-id:string score-entity-id:string)
        (at "fee-per-mille" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-AGN|Nodes:integer (fvt-id:string score-entity-id:string)
        (at "nodes" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-AGN|Uptime:integer (fvt-id:string score-entity-id:string)
        (at "uptime" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-ORA|Guard:guard (fvt-id:string)
        (at "oracle-guard" (read DSA|T|OracleAuth fvt-id ["oracle-guard"]))
    )
    (defun URC_DsaTemplateExists:bool (fvt-id:string)
        (with-default-read DSA|T|Template fvt-id {"fvt-id" : BAR} {"fvt-id" := f} (!= f BAR))
    )
    (defun URC_DsaTemplateActive:bool (fvt-id:string)
        (with-default-read DSA|T|Template fvt-id {"fvt-id" : BAR, "active" : false} {"fvt-id" := f, "active" := a} (and (!= f BAR) a))
    )
    (defun URC_AgencyQuintessence:decimal (score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
            )
            (fold (+) 0.0
                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreTotalBaseScore sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun UR_DSA-ADM|Row:object{DSA|AgencyAdmin}
        (fvt-id:string score-entity-id:string)
        (with-default-read DSA|T|AgencyAdmin (UCk_Agency fvt-id score-entity-id)
            { "admin-name"      : BAR
            , "slot-limit"      : DSA_SLOTS_UNSET
            , "topup-pct"       : 0
            , "fvt-id"          : fvt-id
            , "score-entity-id" : score-entity-id }
            { "admin-name"      := an
            , "slot-limit"      := sl
            , "topup-pct"       := tp
            , "fvt-id"          := f
            , "score-entity-id" := se }
            { "admin-name"      : an
            , "slot-limit"      : sl
            , "topup-pct"       : tp
            , "fvt-id"          : f
            , "score-entity-id" : se })
    )
    (defun URC_AgencyDisplayName:string (fvt-id:string score-entity-id:string)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (admin:string (at "admin-name" (UR_DSA-ADM|Row fvt-id score-entity-id)))
                (own:string (UR_DSA-AGN|DisplayName fvt-id score-entity-id))
            )
            (if (!= admin BAR)
                admin
                (if (!= own BAR)
                    own
                    (let*
                        (
                            (rungs:[string]
                                (filter (lambda (x:string) (!= x "T"))
                                        (ref-U|LST::UC_SplitString "|" score-entity-id)))
                            (stems:[string]
                                (map (lambda (r:string)
                                        (at 0 (ref-U|LST::UC_SplitString "-" r)))
                                     rungs))
                            (stem:string
                                (if (= 0 (length stems))
                                    ""
                                    (fold
                                        (lambda (acc:string nxt:string)
                                            (take
                                                (at "n"
                                                    (fold
                                                        (lambda (c:object same:bool)
                                                            (if (at "stop" c)
                                                                c
                                                                (if same
                                                                    {"n"    : (+ 1 (at "n" c))
                                                                    ,"stop" : false}
                                                                    {"n"    : (at "n" c)
                                                                    ,"stop" : true})))
                                                        {"n" : 0, "stop" : false}
                                                        (zip (lambda (x:string y:string)
                                                                (= x y))
                                                             (str-to-list acc)
                                                             (str-to-list nxt))))
                                                acc))
                                        (at 0 stems)
                                        stems)))
                        )
                        (if (= 0 (length stem)) score-entity-id stem)
                    )
                )
            )
        )
    )
    (defun URC_OperatorBaseScore:decimal (fvt-id:string score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
            )
            (fold (+) 0.0
                (map (lambda (sid:string)
                        (ref-SCR::UR_U-SCR|UserScoreBaseScore operator
                            (ref-SCR::UR_SCR|ScoreAqpoolLink sid) sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun URC_AgencyAdmissionCap:decimal (fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (unit:decimal (dec (UR_DSA-TMP|UnitScore fvt-id)))
                )
                (if (ref-RPS::UR_ExternalOracle)
                    (let
                        (
                            (adm:object{DSA|AgencyAdmin}
                                (UR_DSA-ADM|Row fvt-id score-entity-id))
                        )
                        (let
                            (
                                (slots:integer (at "slot-limit" adm))
                            )
                            (if (= slots DSA_SLOTS_UNSET)
                                CT_DSA_NO_CAP
                                (+ (* (dec slots) unit)
                                   (/ (* (dec (at "topup-pct" adm)) unit) 100.0)))
                        )
                    )
                    (let
                        (
                            (ref-DALOS:module{OuronetDalosV4} DALOS)
                            (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
                        )
                        (+ (URC_OperatorBaseScore fvt-id score-entity-id)
                           (* (dec (+ 1 (UC_EliteIndex (ref-DALOS::UR_Elite-Tier-Major operator)
                                                       (ref-DALOS::UR_Elite-Tier-Minor operator))))
                              unit))
                    )
                )
            )
        ))
    (defun URC_CaptureUnits:decimal (fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (raw:integer (floor (/ (URC_AgencyQuintessence score-entity-id) (dec (UR_DSA-TMP|UnitScore fvt-id)))))
                )
                (if (ref-RPS::UR_ExternalOracle)
                    (let
                        (
                            (nodes:integer (UR_DSA-AGN|Nodes fvt-id score-entity-id))
                        )
                        (dec (if (< raw nodes) raw nodes))
                    )
                    (dec raw)
                )
            )
        ))
    (defun URH_DSA|AllVaultIds:[string] ()
        (keys DSA|T|Template)
    )
    (defun URH_DSA|AgenciesOfVault:[object] (fvt-id:string)
        (map
            (lambda (row:object)
                {"score-entity-id" : (at "score-entity-id" row)
                ,"operator-konto"  : (at "operator-konto" row)
                ,"fee-per-mille"   : (at "fee-per-mille" row)
                ,"nodes"           : (at "nodes" row)
                ,"uptime"          : (at "uptime" row)}
            )
            (select DSA|T|Agency
                ["score-entity-id" "operator-konto" "fee-per-mille" "nodes" "uptime"]
                (where "fvt-id" (= fvt-id)))
        )
    )
    (defun URH_DSA|AgenciesOfOperator:[object] (operator-konto:string)
        (map
            (lambda (row:object)
                {"fvt-id"          : (at "fvt-id" row)
                ,"score-entity-id" : (at "score-entity-id" row)
                ,"fee-per-mille"   : (at "fee-per-mille" row)
                ,"nodes"           : (at "nodes" row)
                ,"uptime"          : (at "uptime" row)}
            )
            (select DSA|T|Agency
                ["fvt-id" "score-entity-id" "fee-per-mille" "nodes" "uptime"]
                (where "operator-konto" (= operator-konto)))
        )
    )
    (defun URCi_DefineDelegationVault:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_DefineDelegationVault" "issue-dsa-vault")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_OpenAgency:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|CC_OpenAgency" "issue-dsa-agency")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueAgency:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [ (ref-SCR::URCi_IssueScoreModel "AQP-SCR|C_IssueScoreFromModel" patron [])
                  (ref-AQP::URCi_AddScore [])
                  (ref-AQP::URCi_AddScore [])
                  (ref-AQP::URCi_AddScore [])
                  (URCi_OpenAgency patron []) ]
                output)
        ))
    (defun URCi_RecomputeCapture:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_RecomputeCapture" "recompute-capture")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_SetOracleAuth:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_SetOracleAuth" "set-oracle-auth")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_OracleWrite:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_OracleWrite" "oracle-write")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_WithdrawRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_WithdrawRoyalty" "royalty-dispose")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_BurnRoyalty" "royalty-dispose")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_FuelRoyalty" "royalty-fuel")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_WithdrawRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_WithdrawRoyalty patron [fvt-id]))
                   (ref-RPSC::URCi_WithdrawRoyaltyCustody fvt-id reward-dptf-id (ref-RPS::UR_FVT|OwnerKonto fvt-id)))
            )
        ))
    (defun URCi_BurnRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_BurnRoyalty patron [fvt-id]))
               (ref-RPSC::URCi_BurnRoyaltyCustody fvt-id reward-dptf-id))
        ))
    (defun URCi_FuelRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string swpair:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_FuelRoyalty patron [fvt-id]))
               (ref-RPSC::URCi_FuelRoyaltyCustody fvt-id reward-dptf-id swpair))
        ))
    (defun URCi_SetAgencyAdmin:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_SetAgencyAdmin" "set-agency-admin")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_SetAgencyFee:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_SetAgencyFee" "set-agency-fee")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URC_DsaOpenGate:decimal (fvt-id:string)
        (/ (dec (UR_DSA-TMP|UnitScore fvt-id)) 2.0)
    )
    (defun UEV_DelegationPoolStamped:bool (pool-id:string fvt-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (enforce
                (= (ref-AQP::UR_AQP|PoolDelegationFvt pool-id) fvt-id)
                (format
                    "Pool {} is not a delegation pool of vault {} -- open an agency with CC_IssueAgency, which issues and stamps the pool in one call. Admitting an unstamped pool would leave the operator's collateral unlocked."
                    [pool-id fvt-id]))
            true
        )
    )
    (defun UEV_PoolAdmission:bool (pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (fvt-id:string (ref-AQP::UR_AQP|PoolDelegationFvt pool-id))
            )
            (if (= fvt-id BAR)
                true
                (let
                    (
                        (sid:string
                            (UR_DSA-OPA|ScoreEntityId fvt-id
                                (ref-AQP::UR_AQP|PoolDelegationOperator pool-id)))
                    )
                    (let
                        (
                            (cap:decimal (URC_AgencyAdmissionCap fvt-id sid))
                        )
                        (enforce
                            (or (= cap CT_DSA_NO_CAP)
                                (<= (URC_AgencyQuintessence sid) cap))
                            (format
                                "Agency is full: {} base score staked against an admission cap of {}. Seek an agency with room, or ask this operator to raise its limit."
                                [(URC_AgencyQuintessence sid) cap]))
                        true
                    )
                )
            )
        )
    )
    (defun URC_ScoreEntityDebTotal:decimal (score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
            )
            (fold (+) 0.0
                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreTotalDebScore sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun URC_OperatorDebScore:decimal (fvt-id:string score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
            )
            (fold (+) 0.0
                (map (lambda (sid:string)
                        (ref-SCR::UR_U-SCR|UserScoreDebScore operator
                            (ref-SCR::UR_SCR|ScoreAqpoolLink sid) sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun URC_AgencyDilution:object (fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let*
                (
                    (unit:decimal (dec (UR_DSA-TMP|UnitScore fvt-id)))
                    (units:decimal (URC_CaptureUnits fvt-id score-entity-id))
                    (uptime:integer
                        (if (ref-RPS::UR_ExternalOracle)
                            (UR_DSA-AGN|Uptime fvt-id score-entity-id)
                            DSA_UPTIME_FULL))
                    (weight:decimal (UC_CaptureWeight units uptime))
                    (s-total:decimal (URC_ScoreEntityDebTotal score-entity-id))
                    (s-op:decimal (URC_OperatorDebScore fvt-id score-entity-id))
                    (s-del:decimal (- s-total s-op))
                    (fee:decimal (/ (dec (UR_DSA-AGN|FeePerMille fvt-id score-entity-id)) 1000.0))
                    (d-live:decimal (if (> s-total 0.0) (/ (* weight unit) s-total) 0.0))
                    (d-pot:decimal  (if (> s-total 0.0) (/ (* units  unit) s-total) 0.0))
                )
                { "dilution-live"      : d-live
                , "dilution-potential" : d-pot
                , "dilution-delegator" : (* d-live (- 1.0 fee))
                , "dilution-operator"  : (if (> s-op 0.0)
                                            (* d-live (+ 1.0 (* fee (/ s-del s-op))))
                                            0.0)
                , "capture-units"      : units
                , "capture-weight"     : weight
                , "uptime"             : uptime
                , "deb-score"          : s-total
                , "operator-deb-score" : s-op
                , "fee-per-mille"      : (UR_DSA-AGN|FeePerMille fvt-id score-entity-id) }
            )
        ))
    (defun UEV_AgencyFeeAllowed:bool (operator-konto:string fee-per-mille:integer)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (floor-pm:integer
                    (UC_AgencyFeeFloor
                        (UC_EliteIndex (ref-DALOS::UR_Elite-Tier-Major operator-konto)
                                       (ref-DALOS::UR_Elite-Tier-Minor operator-konto))))
            )
            (enforce (<= fee-per-mille DSA_FEE_MAX)
                (format "Operator fee {} exceeds the maximum {} (50%)" [fee-per-mille DSA_FEE_MAX]))
            (enforce (>= fee-per-mille floor-pm)
                (format
                    "Operator fee {} is below the floor {} that this operator's Elite tier {}.{} allows. A lower fee needs a higher tier."
                    [ fee-per-mille floor-pm
                      (ref-DALOS::UR_Elite-Tier-Major operator-konto)
                      (ref-DALOS::UR_Elite-Tier-Minor operator-konto) ]))
            true
        )
    )
    (defun UEV_AgencyMatchesTemplate:bool (fvt-id:string score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (model-id:string (UR_DSA-TMP|ModelId fvt-id))
            )
            (let*
                (
                    (want-type:integer (ref-SCR::UR_SCR|ModelEntityType model-id))
                    (entity-exists:bool (ref-SCR::URC_ScoreEntityExists score-entity-id))
                    (got-type:integer (ref-SCR::URC_ScoreEntityType score-entity-id))
                    (pool-id:string
                        (if entity-exists
                            (ref-SCR::UR_SCR|ScoreAqpoolLink
                                (ref-SCR::URC_ScoreEntityAnchorId score-entity-id))
                            BAR))
                    (want-asset:string
                        (if (= want-type 3)
                            (at "collectable-id" (ref-SCR::UR_SCR|ScoreEntityModel
                                (at "bronze-model-id" (ref-SCR::UR_SCR|ScoreEntityModel model-id))))
                            (at "collectable-id" (ref-SCR::UR_SCR|ScoreEntityModel model-id))))
                )
                (if (not entity-exists)
                    true
                    (let ((ignore:bool true))
                (enforce (= got-type want-type)
                    "Agency shape must match the vault template: this vault issues one kind of score entity")
                (if (= pool-id BAR)
                    true
                    (enforce (= (ref-AQP::UR_AQP|PoolAssetId pool-id) want-asset)
                        "Agency must stand on the asset this vault template names: every agency here stakes the same thing"))
                    )
                )
            )
        )
    )
    (defun UEV_OpenGate:bool (fvt-id:string score-entity-id:string)
        (enforce (>= (URC_AgencyQuintessence score-entity-id) (URC_DsaOpenGate fvt-id))
            "Open gate: operator must stake quintessence >= unit-score/2 to open")
    )
    (defun WI_Template:string (fvt-id:string row:object{AcquisitionSchemasV10.DSA|Template})
        (require-capability (SECURE))
        (insert DSA|T|Template fvt-id row)
    )
    (defun WI_Agency:string (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV10.DSA|Agency})
        (require-capability (SECURE))
        (insert DSA|T|Agency (UCk_Agency fvt-id score-entity-id) row)
    )
    (defun WI_OperatorAgency:string
        (fvt-id:string operator-konto:string row:object{AcquisitionSchemasV10.DSA|OperatorAgency})
        (require-capability (SECURE))
        (insert DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto) row)
    )
    (defun WU_Agency-Closed:string (fvt-id:string score-entity-id:string closed:bool)
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"closed": closed})
    )
    (defun WU_Agency-DisplayName:string (fvt-id:string score-entity-id:string display-name:string)
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"display-name": display-name})
    )
    (defun WU_Agency-Oracle:string (fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"nodes" : nodes, "uptime" : uptime})
    )
    (defun WU_Agency-Fee:string (fvt-id:string score-entity-id:string fee-per-mille:integer)
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"fee-per-mille" : fee-per-mille})
    )
    (defun WI_AgencyAdmin:string
        (fvt-id:string score-entity-id:string admin-name:string slot-limit:integer topup-pct:integer)
        (require-capability (SECURE))
        (write DSA|T|AgencyAdmin (UCk_Agency fvt-id score-entity-id)
            { "admin-name"      : admin-name
            , "slot-limit"      : slot-limit
            , "topup-pct"       : topup-pct
            , "fvt-id"          : fvt-id
            , "score-entity-id" : score-entity-id })
    )
    (defun WI_OracleAuth:string (fvt-id:string row:object{AcquisitionSchemasV10.DSA|OracleAuth})
        (require-capability (SECURE))
        (write DSA|T|OracleAuth fvt-id row)
    )
    (defun XI_ApplyCapture:string (fvt-id:string score-entity-id:string oracle-ts:time)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (require-capability (SECURE))
            (let
                (
                    (units:decimal (URC_CaptureUnits fvt-id score-entity-id))
                )
                (ref-RPS::XE_SetMemberCapture fvt-id score-entity-id
                    units (UC_CaptureWeight units
                              (if (ref-RPS::UR_ExternalOracle)
                                  (UR_DSA-AGN|Uptime fvt-id score-entity-id)
                                  DSA_UPTIME_FULL))
                    oracle-ts)
            )
        ))
    (defun C_DefineDelegationVault:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>DEFINE-VAULT patron executor fvt-id model-id unit-score multiplet-family-id)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    )
                    (WI_Template fvt-id (UDC_DSA|Template model-id unit-score true fvt-id))
                    (ref-RPS::XE_SetDsaVaultPins fvt-id multiplet-family-id unit-score)
                    (URCi_DefineDelegationVault patron [fvt-id])
                )
            )
        ))
    (defun C_SetOracleAuth:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string oracle-guard:guard)
        (P|UEV_IMC)
        (with-capability (DSA|C>SET-ORACLE-AUTH patron executor fvt-id)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WI_OracleAuth fvt-id (UDC_DSA|OracleAuth oracle-guard fvt-id))
                (ref-FVT::XE_SetFvtOracleOn fvt-id true)
                (URCi_SetOracleAuth patron [fvt-id])
            )
        )
    )
    (defun C_OracleWrite:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        (P|UEV_IMC)
        (with-capability (DSA|A>ORACLE-WRITE fvt-id score-entity-id nodes uptime)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WU_Agency-Oracle fvt-id score-entity-id nodes uptime)
                (XI_ApplyCapture fvt-id score-entity-id (at "block-time" (chain-data)))
                (URCi_OracleWrite patron [score-entity-id])
            )
        )
    )
    (defun A_ToggleExternalOracle:string (patron:string executor:string on:bool)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-DALOS-X:module{OuronetDalosV4} DALOS)
                )
                (ref-DALOS-X::CAP_EnforceAccountOwnership executor)
            )
            (with-capability (GOV|DSA_ADMIN)
                (with-capability (P|SECURE-CALLER)
                    (ref-RPS::XE_SetExternalOracle on)
                )
            )
        ))
    (defun A_SetOracleValidity:string (patron:string executor:string seconds:integer)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-DALOS-X:module{OuronetDalosV4} DALOS)
                )
                (ref-DALOS-X::CAP_EnforceAccountOwnership executor)
            )
            (enforce (> seconds 0) "oracle-validity must be positive")
            (with-capability (GOV|DSA_ADMIN)
                (with-capability (P|SECURE-CALLER)
                    (ref-RPS::XE_SetOracleValidity seconds)
                )
            )
        ))
    (defun C_WithdrawRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>WITHDRAW-ROYALTY patron executor fvt-id)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (URCi_WithdrawRoyalty patron [fvt-id])
                          (ref-RPS::XE_WithdrawRoyalty patron fvt-id reward-dptf-id (ref-RPS::UR_FVT|OwnerKonto fvt-id)) ]
                        [fvt-id])
                )
            )
        ))
    (defun C_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>BURN-ROYALTY patron executor fvt-id)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (URCi_BurnRoyalty patron [fvt-id])
                          (ref-RPS::XE_BurnRoyalty patron fvt-id reward-dptf-id) ]
                        [fvt-id])
                )
            )
        ))
    (defun C_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string swpair:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>FUEL-ROYALTY patron executor fvt-id swpair)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (URCi_FuelRoyalty patron [fvt-id])
                          (ref-RPS::XE_FuelRoyalty patron fvt-id reward-dptf-id swpair) ]
                        [fvt-id])
                )
            )
        ))
    (defun C_SetAgencyAdminName:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string admin-name:string)
        (P|UEV_IMC)
        (with-capability (DSA|C>SET-AGENCY-ADMIN-NAME patron executor fvt-id score-entity-id admin-name)
            (let
                (
                    (cur:object{DSA|AgencyAdmin}
                        (UR_DSA-ADM|Row fvt-id score-entity-id))
                )
                (WI_AgencyAdmin fvt-id score-entity-id admin-name
                    (at "slot-limit" cur) (at "topup-pct" cur))
                (URCi_SetAgencyAdmin patron [score-entity-id])
            )
        )
    )
    (defun C_SetAgencySlots:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string
         slot-limit:integer topup-pct:integer)
        (P|UEV_IMC)
        (with-capability (DSA|C>SET-AGENCY-SLOTS patron executor fvt-id score-entity-id slot-limit topup-pct)
            (let
                (
                    (cur:object{DSA|AgencyAdmin}
                        (UR_DSA-ADM|Row fvt-id score-entity-id))
                )
                (WI_AgencyAdmin fvt-id score-entity-id (at "admin-name" cur) slot-limit topup-pct)
                (URCi_SetAgencyAdmin patron [score-entity-id])
            )
        )
    )
    (defun C_SetAgencyFee:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>SET-AGENCY-FEE patron executor fvt-id score-entity-id fee-per-mille)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    )
                    (WU_Agency-Fee fvt-id score-entity-id fee-per-mille)
                    (ref-RPS::XE_SetAgencyFee fvt-id score-entity-id (UR_DSA-AGN|Operator fvt-id score-entity-id) fee-per-mille)
                    (URCi_SetAgencyFee patron [score-entity-id])
                )
            )
        ))
    (defun C_CloseAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>CLOSE-AGENCY patron executor fvt-id score-entity-id)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                        (pool-id:string (UR_DSA-OPA|PoolId fvt-id executor))
                    )
                    (ref-RPS::XE_ToggleScoreEntityLink fvt-id score-entity-id false)
                    (WU_Agency-Closed fvt-id score-entity-id true)
                    (ref-AQP::XE_ClearDelegationFloor pool-id)
                    (URCi_OpenAgency patron [score-entity-id])
                )
            )
        ))
    (defun C_ReopenAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer display-name:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>REOPEN-AGENCY patron executor fvt-id score-entity-id fee-per-mille)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                        (pool-id:string (UR_DSA-OPA|PoolId fvt-id executor))
                        (lock:decimal (URC_DsaOpenGate fvt-id))
                    )
                    (ref-RPS::XE_ToggleScoreEntityLink fvt-id score-entity-id true)
                    (WU_Agency-Closed fvt-id score-entity-id false)
                    (WU_Agency-Fee fvt-id score-entity-id fee-per-mille)
                    (ref-RPS::XE_SetAgencyFee fvt-id score-entity-id executor fee-per-mille)
                    (WU_Agency-DisplayName fvt-id score-entity-id display-name)
                    (ref-AQP::XE_SetDelegationFloor pool-id lock)
                    (URCi_OpenAgency patron [score-entity-id])
                )
            )
        ))
    (defun C_AdmitAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>OPEN-AGENCY patron executor fvt-id score-entity-id fee-per-mille)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    )
                    (ref-RPS::XE_AdmitDelegationMember fvt-id score-entity-id executor)
                    (enforce (not (URC_DsaOperatorHasAgency fvt-id executor))
                        "This account already has an agency on this vault. Reopen it instead of opening a second.")
                    (ref-RPS::XE_SetMemberDelegation fvt-id score-entity-id true)
                    (WI_Agency fvt-id score-entity-id (UDC_DSA|Agency executor fee-per-mille 0 DSA_UPTIME_FULL fvt-id score-entity-id))
                    (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
                        (WI_OperatorAgency fvt-id executor
                            (UDC_DSA|OperatorAgency score-entity-id
                                (ref-SCR::UR_SCR|ScoreAqpoolLink
                                    (ref-SCR::URC_ScoreEntityAnchorId score-entity-id))
                                fvt-id executor)))
                    (ref-RPS::XE_SetAgencyFee fvt-id score-entity-id executor fee-per-mille)
                    (URCi_OpenAgency patron [score-entity-id])
                )
            )
        ))
    (defun C_RecomputeCapture:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>RECOMPUTE-CAPTURE patron fvt-id score-entity-id)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    )
                    (XI_ApplyCapture fvt-id score-entity-id (ref-RPS::UR_FVT-SEL|OracleTs fvt-id score-entity-id))
                    (URCi_RecomputeCapture patron [score-entity-id])
                )
            )
        ))
)


;; --- tables for 08_DSA.pact (7 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table DSA|T|Template)
;; (create-table DSA|T|Agency)
;; (create-table DSA|T|OracleAuth)
;; (create-table DSA|T|OperatorAgency)
;; (create-table DSA|T|AgencyAdmin)

