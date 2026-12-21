;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 5 of 6
;; This is STEP 5 of 6 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-4 must have run first, including the init steps between deploys.
;; 4 source file(s), 473,562 gas measured in the REPL gas model, 276,628 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact
;;   1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact
;;
;; TOTAL: 2 interface(s), 4 module(s), 13 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact
;;      module     MTX-AQP
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact
;;      module     AQP-DSA
;;      table      P|T
;;      table      P|MT
;;      table      DSA|T|Template
;;      table      DSA|T|Agency
;;      table      DSA|T|OracleAuth
;;      table      DSA|T|OperatorAgency
;;      table      DSA|T|AgencyAdmin
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact
;;      interface  AcquisitionRewardEvictionV6
;;      module     AQP-EVCT
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact
;;      interface  TalosStageTwo_ClientThreeV21
;;      module     TS02-C3
;;      table      P|T
;;      table      P|MT
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact ==========
;; AqpMtxV2: already deployed and unchanged -- see LIVE_INTERFACES

(module MTX-AQP GOV
    (implements OuronetPolicyV2)
    (implements AqpMtxV2)
    (defconst GOV|MD_MTX-AQP                            (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|MTX-AQP_ADMIN)))
    (defcap GOV|MTX-AQP_ADMIN ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (master:string "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
                (g1:guard GOV|MD_MTX-AQP)
                (g2:guard (ref-DALOS::UR_AccountGuard master))
            )
            (enforce-one
                "MTX-AQP Ownership not verified"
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
    (defcap P|MTX-AQP|CALLER ()
        true
    )
    (defcap P|MTX-AQP|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|MTX-AQP|CALLER))
        (compose-capability (SECURE))
    )
    (defcap P|DT ()
        (compose-capability (P|MTX-AQP|REMOTE-GOV))
        (compose-capability (P|MTX-AQP|CALLER))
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
        (with-capability (GOV|MTX-AQP_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|MTX-AQP_ADMIN)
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
        (with-capability (GOV|MTX-AQP_ADMIN)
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
        (with-capability (GOV|MTX-AQP_ADMIN)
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
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|MTX-AQP|CALLER)))
            )
            (ref-P|FVT::P|A_AddIMP mg)
            (ref-P|RPS::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst N_FIX:integer 400)
    (defconst N_SWEEP:integer 300)
    (defcap SECURE ()
        true
    )
    (defcap MTX-AQP|C>INJECT (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        @event
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap MTX-AQP|C>SWEEP-REVOKE (patron:string executor:string anchor-id:string)
        @event
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::UEV_ExecutorIzAnchorAuthority executor anchor-id)
        )
        (compose-capability (P|SECURE-CALLER))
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
    (defun URC_SweepTotalPresent:integer (score-ids:[string])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (fold (+) 0
                (map
                    (lambda (sid:string) (length (ref-RPS::URH_FvtPresentUsers (ref-SCR::UR_SCR|ScoreFvtLink sid))))
                    score-ids))
        )
    )
    (defun XI_SweepRecomputeWindow:integer
        (score-ids:[string] boost-class-id:string win-lo:integer win-hi:integer)
        (at "processed"
            (fold
                (lambda (acc:object sid:string)
                    (let
                        (
                            (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                            (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                            (seen-before:integer (at "seen" acc))
                            (fvt:string (ref-SCR::UR_SCR|ScoreFvtLink sid))
                            (member:string
                                (if (ref-SCR::UR_SCR|ScoreTriplet sid) (ref-SCR::UR_SCR|ScoreTripletId sid) sid))
                        )
                        (let
                            (
                                (users:[string] (ref-RPS::URH_FvtPresentUsers fvt))
                            )
                            (let
                                (
                                    (seen-after:integer (+ seen-before (length users)))
                                    (lo:integer (if (> win-lo seen-before) win-lo seen-before))
                                )
                                (let
                                    (
                                        (hi:integer (if (< win-hi seen-after) win-hi seen-after))
                                    )
                                    (if (> hi lo)
                                        (let
                                            (
                                                (slice:[string] (take (- hi lo) (drop (- lo seen-before) users)))
                                            )
                                            (ref-RPS::XE_FvtSweepRecomputeChunk fvt member boost-class-id slice)
                                            {
                                            "seen"
                                            :
                                            seen-after,
                                            "processed"
                                            :
                                            (+ (at "processed" acc) (length slice))
                                            }
                                        )
                                        {"seen": seen-after, "processed": (at "processed" acc)})
                                )
                            )
                        )
                    ))
                {"seen": 0, "processed": 0}
                score-ids))
    )
    (defun C_2|Inject (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        (P|UEV_IMC)
        (with-capability (MTX-AQP|C>INJECT patron fvt-id reward-dptf-id amount)
            (MTX|2|C_Inject patron executor fvt-id reward-dptf-id amount)
        )
    )
    (defun C_2|SweepRevokeAnchor (patron:string executor:string anchor-id:string)
        (P|UEV_IMC)
        (with-capability (MTX-AQP|C>SWEEP-REVOKE patron executor anchor-id)
            (MTX|2|C_SweepRevokeAnchor patron executor anchor-id)
        )
    )
    (defpact MTX|2|C_Inject (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        (step
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                )
                (require-capability (MTX-AQP|C>INJECT patron fvt-id reward-dptf-id amount))
              (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (stale:[string] (ref-RPS::URH_FvtStalePresentUsers fvt-id))
                    (iz-owner:bool (= executor (ref-RPS::UR_FVT|OwnerKonto fvt-id)))
                )
                (if (<= (length stale) N_FIX)
                    (let
                        (
                            (n:integer (length stale))
                        )
                        (if iz-owner
                            (ref-RPS::XE_FvtFixUserChunk fvt-id reward-dptf-id stale)
                            (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDeb u fvt-id)) stale)
                        )
                        (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::XB_FvtInject patron executor fvt-id reward-dptf-id amount))
                        (yield {"injected" : true})
                        (format "MTX Inject 1|2: fixed {} stale staker(s) and INJECTED {} {} (terminal)." [n amount reward-dptf-id])
                    )
                    (let
                        (
                            (remaining:integer (- (length stale) N_FIX))
                        )
                        (if iz-owner
                            (ref-RPS::XE_FvtFixUserChunk fvt-id reward-dptf-id (take N_FIX stale))
                            (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDeb u fvt-id)) (take N_FIX stale))
                        )
                        (yield {"injected" : false})
                        (format "MTX Inject 1|2: fixed {} of {} stale — {} remain, continue to step 2." [N_FIX (length stale) remaining])
                    )
                )
              )
            )
        )
        (step
            (resume
                {"injected" := injected}
                (if injected
                    "MTX Inject 2|2: already injected in step 1 — no-op."
                    (with-capability (MTX-AQP|C>INJECT patron fvt-id reward-dptf-id amount)
                        (let
                            (
                                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                            )
                          (let
                            (
                                (stale:[string] (ref-RPS::URH_FvtStalePresentUsers fvt-id))
                                (iz-owner:bool (= executor (ref-RPS::UR_FVT|OwnerKonto fvt-id)))
                            )
                            (if iz-owner
                                (ref-RPS::XE_FvtFixUserChunk fvt-id reward-dptf-id stale)
                                (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDeb u fvt-id)) stale)
                            )
                            (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::XB_FvtInject patron executor fvt-id reward-dptf-id amount))
                            (format "MTX Inject 2|2: fixed {} remaining stale staker(s) and INJECTED {} {}." [(length stale) amount reward-dptf-id])
                          ))
                    )
                )
            )
        )
    )
    (defpact MTX|2|C_SweepRevokeAnchor (patron:string executor:string anchor-id:string)
        (step
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (require-capability (MTX-AQP|C>SWEEP-REVOKE patron executor anchor-id))
                (let
                    (
                        (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                    )
                    (let
                        (
                            (score-ids:[string] (ref-ANK::UR_BC|ScoreLinks boost-class-id))
                        )
                        (ref-FVT::XE_SweepBegin anchor-id)
                        (let
                            (
                                (total:integer (URC_SweepTotalPresent score-ids))
                            )
                            (if (<= total N_SWEEP)
                                (let
                                    (
                                        (n:integer (XI_SweepRecomputeWindow score-ids boost-class-id 0 total))
                                    )
                                    (ref-FVT::XE_SweepEnd anchor-id)
                                    (yield {"done": true, "boost-class-id": boost-class-id, "score-ids": score-ids, "offset": 0})
                                    (format "MTX Sweep 1|2: swept-revoked anchor {} and recomputed {} holder(s) across {} score(s) (terminal)." [anchor-id n (length score-ids)])
                                )
                                (let
                                    (
                                        (n:integer (XI_SweepRecomputeWindow score-ids boost-class-id 0 N_SWEEP))
                                    )
                                    (yield {"done": false, "boost-class-id": boost-class-id, "score-ids": score-ids, "offset": N_SWEEP})
                                    (format "MTX Sweep 1|2: swept-revoked anchor {}; recomputed {} of {} holder(s) — {} remain, continue to step 2." [anchor-id n total (- total N_SWEEP)])
                                ))
                        )
                    )
                )
            )
        )
        (step
            (resume
                {"done" := done, "boost-class-id" := boost-class-id, "score-ids" := score-ids, "offset" := offset}
                (if done
                    "MTX Sweep 2|2: already completed in step 1 — no-op."
                    (with-capability (MTX-AQP|C>SWEEP-REVOKE patron executor anchor-id)
                        (let
                            (
                                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                                (total:integer (URC_SweepTotalPresent score-ids))
                            )
                            (let
                                (
                                    (n:integer (XI_SweepRecomputeWindow score-ids boost-class-id offset total))
                                )
                                (ref-FVT::XE_SweepEnd anchor-id)
                                (format "MTX Sweep 2|2: recomputed {} remaining holder(s) — anchor {} retired." [n anchor-id])
                            )
                        )))))
    )
)


;; --- tables for 07_MTX-AQP.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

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
    (deftable DSA|T|Template:{AcquisitionSchemasV11.DSA|Template})                    
    (deftable DSA|T|Agency:{AcquisitionSchemasV11.DSA|Agency})                        
    (deftable DSA|T|OracleAuth:{AcquisitionSchemasV11.DSA|OracleAuth})                
    (deftable DSA|T|OperatorAgency:{AcquisitionSchemasV11.DSA|OperatorAgency})        
    (deftable DSA|T|AgencyAdmin:{DSA|AgencyAdmin})              
    (defcap SECURE ()
        true
    )
    (defcap DSA|C>DEFINE-VAULT
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (ref-RPS::UR_FVT-SEL|Delegation fvt-id score-entity-id) "Score entity is not a delegation member")
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>SET-ORACLE-AUTH (patron:string executor:string fvt-id:string)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
                (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (!= operator BAR) "No such agency on this vault")
            (let*
                (
                    (row:integer (UR_DSA-AGN|FeePerMille fvt-id score-entity-id))
                    (mirror:integer (ref-RPS::UR_FVT-AF|FeePerMille fvt-id score-entity-id))
                    (floor-pm:integer
                        (UC_AgencyFeeFloor
                            (UC_EliteIndex (ref-DALOS::UR_Elite-Tier-Major operator)
                                           (ref-DALOS::UR_Elite-Tier-Minor operator))))
                    (target:integer
                        (if (< row floor-pm)
                            floor-pm
                            (if (> row DSA_FEE_MAX) DSA_FEE_MAX row)))
                    (stale:bool (or (!= row target) (!= mirror target)))
                )
                (enforce
                    (or (= executor operator)
                        (and stale
                             (and (= executor fvt-owner) (= fee-per-mille target))))
                    (format
                        "Only the agency's own operator may SET its fee. Only the vault OWNER may REPAIR a stale one, and only to {} per mille (row {}, mirror {}, floor {})"
                        [target row mirror floor-pm]))
            )
            (UEV_AgencyFeeAllowed operator fee-per-mille)
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
    (defun UDC_DSA|Template:object{AcquisitionSchemasV11.DSA|Template}
        (model-id:string unit-score:integer active:bool fvt-id:string)
        {"model-id"            : model-id
        ,"unit-score"          : unit-score
        ,"active"              : active
        ,"fvt-id"              : fvt-id}
    )
    (defun UDC_DSA|Agency:object{AcquisitionSchemasV11.DSA|Agency}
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
    (defun UDC_DSA|OperatorAgency:object{AcquisitionSchemasV11.DSA|OperatorAgency}
        (score-entity-id:string pool-id:string fvt-id:string operator-konto:string)
        {"score-entity-id" : score-entity-id
        ,"pool-id"         : pool-id
        ,"fvt-id"          : fvt-id
        ,"operator-konto"  : operator-konto}
    )
    (defun UDC_DSA|OracleAuth:object{AcquisitionSchemasV11.DSA|OracleAuth}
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
    (defun UR_DSA-TMP|Template:object{AcquisitionSchemasV11.DSA|Template} (fvt-id:string)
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
    (defun UR_DSA-AGN|Agency:object{AcquisitionSchemasV11.DSA|Agency} (fvt-id:string score-entity-id:string)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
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
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (fold (+) 0.0
                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreTotalDebScore sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun URC_OperatorDebScore:decimal (fvt-id:string score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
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
    (defun WI_Template:string (fvt-id:string row:object{AcquisitionSchemasV11.DSA|Template})
        (require-capability (SECURE))
        (insert DSA|T|Template fvt-id row)
    )
    (defun WI_Agency:string (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV11.DSA|Agency})
        (require-capability (SECURE))
        (insert DSA|T|Agency (UCk_Agency fvt-id score-entity-id) row)
    )
    (defun WI_OperatorAgency:string
        (fvt-id:string operator-konto:string row:object{AcquisitionSchemasV11.DSA|OperatorAgency})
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
    (defun WI_OracleAuth:string (fvt-id:string row:object{AcquisitionSchemasV11.DSA|OracleAuth})
        (require-capability (SECURE))
        (write DSA|T|OracleAuth fvt-id row)
    )
    (defun XI_ApplyCapture:string (fvt-id:string score-entity-id:string oracle-ts:time)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>CLOSE-AGENCY patron executor fvt-id score-entity-id)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>REOPEN-AGENCY patron executor fvt-id score-entity-id fee-per-mille)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
                    (let ((ref-SCR:module{AcquisitionScoresV17} AQP-SCORE))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact ============
(interface AcquisitionRewardEvictionV6
    @doc "Reward eviction for an FVT: the owner collects on behalf of every staker with a \
        \ positive claimable. Plan readers, the slice partitioner, cost readers and THREE \
        \ owner-gated client entrypoints that differ only in how many legs one transaction \
        \ carries — all legs (Full), one leg (Single), or a packed slice (Multi). Writes nothing \
        \ itself: every write is a forward call into AQP-FVT's eviction surface, which runs the \
        \ collect path's own phase functions."
    (defun UC_EvictLegsFromParallelArrays:[object] (beneficiaries:[string] score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string]))
    (defun UC_EvictBulkArrays:object (paid:[object]))
    (defun UC_EvictLaneReceivers:[string] (lane:string paid:[object]))
    (defun UC_EvictLaneAmounts:[decimal] (lane:string paid:[object]))
    (defun UC_CeilDiv:integer (numerator:integer denominator:integer))
    (defun UC_EvictSlots:[object] (plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}]))
    (defun URHC_EvictCandidateCount:integer (fvt-id:string))
    (defun URHC_EvictPage:object (fvt-id:string slot:integer after-user:string limit:integer))
    (defun URHC_BuildEvictPlans:[object] (fvt-id:string))
    (defun URH_EvictInventory:object (fvt-id:string))
    (defun URHC_EvictLegCount:integer (fvt-id:string))
    (defun URHC_BuildEvictSlicePlan:object (fvt-id:string slice-count:integer))
    (defun URCi_EvictMultiRewards:decimal (patron:string fvt-id:string beneficiaries:[string] score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string]))
    (defun URCi_EvictSingleReward:decimal (patron:string fvt-id:string beneficiary:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))
    (defun URCi_FullEvictRewards:decimal (patron:string fvt-id:string))
    (defun UEV_EvictSliceShape (beneficiaries:[string] score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string]))
    (defun CAP_EvctFvtOwner (fvt-id:string))
    (defun CCp_EvictMultiRewards:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string beneficiaries:[string] score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string]))
    (defun CC_EvictSingleReward:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string beneficiary:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))
    (defun CC_FullEvictRewards:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string))
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ())
)
(module AQP-EVCT GOV
    (implements OuronetPolicyV2)
    (implements AcquisitionRewardEvictionV6)
    (defconst GOV|MD_EVCT (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV () (compose-capability (GOV|EVCT_ADMIN)))
    (defcap GOV|EVCT_ADMIN () (enforce-guard GOV|MD_EVCT))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})                          
    (deftable P|MT:{OuronetPolicyV2.P|MS})                        
    (defcap P|EVCT|CALLER ()
        true
    )
    (defcap P|EVCT|RECIPE ()
        (compose-capability (P|EVCT|CALLER))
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
        (with-capability (GOV|EVCT_ADMIN)
            (write P|T policy-name {"policy" : policy-guard})
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|EVCT_ADMIN)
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
        (with-capability (GOV|EVCT_ADMIN)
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
        (with-capability (GOV|EVCT_ADMIN)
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
                (dg:guard (create-capability-guard (SECURE)))
            )
            (ref-P|FVT::P|A_AddIMP dg)
        )
    )
    (defcap SECURE ()
        true
    )
    (defcap EVCT|C>EVICT-MULTI
        (evictor:string fvt-id:string beneficiaries:[string] score-entity-types:[integer]
         score-entity-id-lst:[string] reward-dptf-ids:[string])
        @event
        (CAP_EvctFvtOwner fvt-id)
        (UEV_EvictSliceShape beneficiaries score-entity-types score-entity-id-lst reward-dptf-ids)
        (compose-capability (P|EVCT|RECIPE))
    )
    (defcap EVCT|C>EVICT-SINGLE (evictor:string fvt-id:string)
        @event
        (CAP_EvctFvtOwner fvt-id)
        (compose-capability (P|EVCT|RECIPE))
    )
    (defcap EVCT|C>FULL-EVICT (evictor:string fvt-id:string)
        @event
        (CAP_EvctFvtOwner fvt-id)
        (compose-capability (P|EVCT|RECIPE))
    )
    (defun UC_CeilDiv:integer (numerator:integer denominator:integer)
        (if (<= denominator 0)
            0
            (if (= 0 (mod numerator denominator))
                (/ numerator denominator)
                (+ 1 (/ numerator denominator))
            )
        )
    )
    (defun UC_EvictBulkArrays:object (paid:[object])
        (let
            (
                (lanes:[string]
                    (fold
                        (lambda (acc:[string] row:object)
                            (let ((l:string (at "lane" row)))
                                (if (contains l acc) acc (+ acc [l]))))
                        []
                        paid))
            )
            {"id-lst"                : lanes
            ,"executee-array"        : (map (lambda (l:string) (UC_EvictLaneReceivers l paid)) lanes)
            ,"transfer-amount-array" : (map (lambda (l:string) (UC_EvictLaneAmounts l paid)) lanes)}
        )
    )
    (defun UC_EvictLaneReceivers:[string] (lane:string paid:[object])
        (fold
            (lambda (acc:[string] row:object)
                (let ((b:string (at "beneficiary" row)))
                    (if (or (!= (at "lane" row) lane) (contains b acc)) acc (+ acc [b]))))
            []
            paid)
    )
    (defun UC_EvictLaneAmounts:[decimal] (lane:string paid:[object])
        (map
            (lambda (b:string)
                (fold (+) 0.0
                    (map (lambda (row:object) (at "amount" row))
                        (filter
                            (lambda (row:object)
                                (and (= (at "lane" row) lane) (= (at "beneficiary" row) b)))
                            paid))))
            (UC_EvictLaneReceivers lane paid))
    )
    (defun UC_EvictLegsFromParallelArrays:[object]
        (beneficiaries:[string] score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        (map
            (lambda (i:integer)
                {"beneficiary"        : (at i beneficiaries)
                ,"score-entity-type"  : (at i score-entity-types)
                ,"score-entity-id"    : (at i score-entity-ids)
                ,"reward-dptf-id"     : (at i reward-dptf-ids)}
            )
            (enumerate 0 (- (length beneficiaries) 1))
        )
    )
    (defun URHC_BuildEvictPlans:[object] (fvt-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let
                    (
                        (users:[string] (ref-RPS::URH_FvtPresentUsers fvt-id))
                        (plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}]
                            (ref-RPS::URHC_BuildInjectScorePlans fvt-id))
                    )
                    (filter
                        (lambda (leg:object) (> (at "claimable" leg) 0.0))
                        (fold
                            (lambda (acc:[object] plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                                (+ acc
                                   (let
                                       (
                                           (set-type:integer (at "score-entity-type" plan))
                                           (set-id:string    (at "score-entity-id" plan))
                                           (lanes:[string]   (at "reward-dptf-ids" plan))
                                       )
                                       (let
                                           (
                                               (pool-id:string (ref-FVT::URC_CollectPoolId set-type set-id))
                                           )
                                           (fold
                                               (lambda (inner:[object] lane:string)
                                                   (+ inner
                                                      (map
                                                          (lambda (u:string)
                                                              {"beneficiary"       : u
                                                              ,"score-entity-type" : set-type
                                                              ,"score-entity-id"   : set-id
                                                              ,"reward-dptf-id"    : lane
                                                              ,"pool-id"           : pool-id
                                                              ,"claimable"         :
                                                                  (ref-RPS::URC_LiveClaimable u fvt-id pool-id set-type set-id lane)}
                                                          )
                                                          users
                                                      )
                                                   )
                                               )
                                               []
                                               lanes
                                           )
                                       )
                                   )
                                )
                            )
                            []
                            plans
                        )
                    )
                )
            )
        ))
    (defun UC_EvictSlots:[object] (plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}])
        (fold
            (lambda (acc:[object] plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                (+ acc
                   (map (lambda (lane:string)
                          {"score-entity-type" : (at "score-entity-type" plan)
                          ,"score-entity-id"   : (at "score-entity-id" plan)
                          ,"reward-dptf-id"    : lane})
                        (at "reward-dptf-ids" plan))))
            []
            plans)
    )
    (defun URHC_EvictCandidateCount:integer (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (* (length (ref-RPS::URH_FvtPresentUsers fvt-id))
                   (length (UC_EvictSlots (ref-RPS::URHC_BuildInjectScorePlans fvt-id))))
            )
        ))
    (defun URHC_EvictPage:object (fvt-id:string slot:integer after-user:string limit:integer)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let*
                    (
                        (users:[string] (sort (ref-RPS::URH_FvtPresentUsers fvt-id)))
                        (slots:[object] (UC_EvictSlots (ref-RPS::URHC_BuildInjectScorePlans fvt-id)))
                        (slot-count:integer (length slots))
                        (past-end:bool (or (<= slot-count 0) (>= slot slot-count)))
                        (pending:[string]
                            (if (= after-user "") users (filter (lambda (u:string) (> u after-user)) users)))
                        (batch:[string] (if past-end [] (take limit pending)))
                        (exhausted:bool (<= (length pending) (length batch)))
                        (last-slot:bool (>= (+ slot 1) slot-count))
                    )
                    (if past-end
                        {"legs": [], "next-slot": slot, "next-after-user": "", "done": true, "scanned": 0}
                        (let*
                            (
                                (s:object (at slot slots))
                                (set-type:integer (at "score-entity-type" s))
                                (set-id:string (at "score-entity-id" s))
                                (lane:string (at "reward-dptf-id" s))
                                (pool-id:string (ref-FVT::URC_CollectPoolId set-type set-id))
                            )
                            {"legs":
                                (filter (lambda (leg:object) (> (at "claimable" leg) 0.0))
                                    (map (lambda (u:string)
                                           {"beneficiary"       : u
                                           ,"score-entity-type" : set-type
                                           ,"score-entity-id"   : set-id
                                           ,"reward-dptf-id"    : lane
                                           ,"pool-id"           : pool-id
                                           ,"claimable"         :
                                               (ref-RPS::URC_LiveClaimable u fvt-id pool-id set-type set-id lane)})
                                         batch))
                            ,"next-slot"       : (if exhausted (+ slot 1) slot)
                            ,"next-after-user" : (if exhausted "" (at (- (length batch) 1) batch))
                            ,"done"            : (and exhausted last-slot)
                            ,"scanned"         : (length batch)}
                        )
                    )
                )
            )
        ))
    (defun URHC_EvictLegCount:integer (fvt-id:string)
        (length (URHC_BuildEvictPlans fvt-id))
    )
    (defun URH_EvictInventory:object (fvt-id:string)
        {"legs"      : (URHC_BuildEvictPlans fvt-id)
        ,"leg-count" : (URHC_EvictLegCount fvt-id)}
    )
    (defun URHC_BuildEvictSlicePlan:object (fvt-id:string slice-count:integer)
        (let
            (
                (legs:[object] (URHC_BuildEvictPlans fvt-id))
            )
            (let
                (
                    (per:integer (UC_CeilDiv (length legs) (if (<= slice-count 0) 1 slice-count)))
                )
                {"leg-count" : (length legs)
                ,"per-slice" : per
                ,"slices"    :
                    (map
                        (lambda (s:integer)
                            (let
                                (
                                    (chunk:[object] (take per (drop (* s per) legs)))
                                )
                                {"beneficiaries"      : (map (lambda (l:object) (at "beneficiary" l)) chunk)
                                ,"score-entity-types" : (map (lambda (l:object) (at "score-entity-type" l)) chunk)
                                ,"score-entity-ids"   : (map (lambda (l:object) (at "score-entity-id" l)) chunk)
                                ,"reward-dptf-ids"    : (map (lambda (l:object) (at "reward-dptf-id" l)) chunk)}
                            )
                        )
                        (enumerate 0 (- (if (<= slice-count 0) 1 slice-count) 1))
                    )
                }
            )
        )
    )
    (defun URCi_EvictMultiRewards:decimal
        (patron:string fvt-id:string beneficiaries:[string] score-entity-types:[integer]
         score-entity-ids:[string] reward-dptf-ids:[string])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
            )
            (fold (+) 0.0
                (map
                    (lambda (i:integer)
                        (ref-RPSC::URCi_CollectFull patron (at i beneficiaries) fvt-id
                            (at i score-entity-types) (at i score-entity-ids) (at i reward-dptf-ids))
                    )
                    (enumerate 0 (- (length beneficiaries) 1))
                )
            )
        )
    )
    (defun URCi_EvictSingleReward:decimal
        (patron:string fvt-id:string beneficiary:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
            )
            (ref-RPSC::URCi_CollectFull patron beneficiary fvt-id
                score-entity-type score-entity-id reward-dptf-id)
        )
    )
    (defun URCi_FullEvictRewards:decimal (patron:string fvt-id:string)
        (let
            (
                (legs:[object] (URHC_BuildEvictPlans fvt-id))
            )
            (URCi_EvictMultiRewards patron fvt-id
                (map (lambda (l:object) (at "beneficiary" l)) legs)
                (map (lambda (l:object) (at "score-entity-type" l)) legs)
                (map (lambda (l:object) (at "score-entity-id" l)) legs)
                (map (lambda (l:object) (at "reward-dptf-id" l)) legs))
        )
    )
    (defun UEV_EvictSliceShape
        (beneficiaries:[string] score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        (let
            (
                (n:integer (length beneficiaries))
            )
            (enforce (> n 0) "Eviction slice is empty: there is nothing to evict")
            (enforce
                (fold (and) true
                    [(= n (length score-entity-types))
                     (= n (length score-entity-ids))
                     (= n (length reward-dptf-ids))])
                "Eviction slice arrays must be of equal length"
            )
        )
    )
    (defun CAP_EvctFvtOwner (fvt-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        )
    )
    (defun XI_EvictLegs:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string legs:[object])
        (require-capability (P|EVCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ladder:[object]
                        (filter (lambda (leg:object)
                                    (ref-FVT::URC_EvictLegMustNotBulk fvt-id
                                        (at "score-entity-type" leg) (at "reward-dptf-id" leg)))
                                legs))
                    (plain:[object]
                        (filter (lambda (leg:object)
                                    (not (ref-FVT::URC_EvictLegMustNotBulk fvt-id
                                        (at "score-entity-type" leg) (at "reward-dptf-id" leg))))
                                legs))
                )
                (let
                    (
                        (unbulked:[object] (if (> (length plain) 1) ladder (+ ladder plain)))
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (if (= (length unbulked) 0)
                              (UC_EmptyOc)
                              (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                  (map
                                      (lambda (leg:object)
                                          (let
                                              (
                                                  (set-type:integer (at "score-entity-type" leg))
                                                  (set-id:string    (at "score-entity-id" leg))
                                                  (lane:string      (at "reward-dptf-id" leg))
                                                  (who:string       (at "beneficiary" leg))
                                              )
                                              (ref-FVT::XE_EvictDrip evictor fvt-id set-type set-id lane)
                                              (ref-FVT::XE_EvictPay patron evictor who fvt-id set-type set-id lane)
                                          )
                                      )
                                      unbulked
                                  )
                                  []
                              ))
                          (if (> (length plain) 1)
                              (XI_EvictPlainLegsBulked patron evictor fvt-id plain)
                              (UC_EmptyOc))
                        ]
                        []
                    )
                )
            )
        )
    )
    (defun XI_EvictPlainLegsBulked:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string legs:[object])
        (require-capability (P|EVCT|RECIPE))
        (let
            (
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                (paid:[object]
                    (fold
                        (lambda (acc:[object] leg:object)
                            (let
                                (
                                    (set-type:integer (at "score-entity-type" leg))
                                    (set-id:string    (at "score-entity-id" leg))
                                    (lane:string      (at "reward-dptf-id" leg))
                                    (who:string       (at "beneficiary" leg))
                                )
                                (ref-FVT::XE_EvictDrip evictor fvt-id set-type set-id lane)
                                (+ acc
                                    [ { "beneficiary" : who
                                      , "lane"        : lane
                                      , "amount"      : (ref-FVT::XE_EvictPayNoMove patron evictor
                                                            who fvt-id set-type set-id lane) } ])
                            )
                        )
                        []
                        legs))
            )
            (let
                (
                    (arr:object (UC_EvictBulkArrays paid))
                )
                (ref-FVT::XE_EvictBulkPay patron evictor fvt-id
                    (at "executee-array" arr) (at "id-lst" arr) (at "transfer-amount-array" arr))
            )
        )
    )
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 "" false [])
        )
    )
    (defun CCp_EvictMultiRewards:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (P|UEV_IMC)
            (with-capability
                (EVCT|C>EVICT-MULTI evictor fvt-id beneficiaries score-entity-types score-entity-ids reward-dptf-ids)
                (let
                    (
                        (legs:[object]
                            (UC_EvictLegsFromParallelArrays beneficiaries score-entity-types score-entity-ids reward-dptf-ids))
                    )
                    (enforce
                        (fold (and) true
                            (map
                                (lambda (leg:object)
                                    (> (ref-RPS::URC_LiveClaimable (at "beneficiary" leg) fvt-id
                                            (ref-FVT::URC_CollectPoolId (at "score-entity-type" leg) (at "score-entity-id" leg))
                                            (at "score-entity-type" leg) (at "score-entity-id" leg) (at "reward-dptf-id" leg))
                                        0.0)
                                )
                                legs
                            )
                        )
                        "Nothing to evict on at least one leg of this slice: re-read the plan and re-slice"
                    )
                    (XI_EvictLegs patron evictor fvt-id legs)
                )
            )
        ))
    (defun CC_EvictSingleReward:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (P|UEV_IMC)
            (with-capability (EVCT|C>EVICT-SINGLE evictor fvt-id)
                (let
                    (
                        (claimable:decimal
                            (ref-RPS::URC_LiveClaimable beneficiary fvt-id
                                (ref-FVT::URC_CollectPoolId score-entity-type score-entity-id)
                                score-entity-type score-entity-id reward-dptf-id))
                    )
                    (enforce (> claimable 0.0)
                        "Nothing to evict on this leg: it has already been collected, or never accrued")
                    (XI_EvictLegs patron evictor fvt-id
                        [ { "beneficiary"       : beneficiary
                          , "score-entity-type" : score-entity-type
                          , "score-entity-id"   : score-entity-id
                          , "reward-dptf-id"    : reward-dptf-id } ])
                )
            )
        ))
    (defun CC_FullEvictRewards:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string)
        (P|UEV_IMC)
        (with-capability (EVCT|C>FULL-EVICT evictor fvt-id)
            (XI_EvictLegs patron evictor fvt-id (URHC_BuildEvictPlans fvt-id))
        )
    )
)


;; --- tables for 08b_EVCT.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact ================
(interface TalosStageTwo_ClientThreeV21
    @doc "Exposes Stage Two Third Batch of Client Functions: \
        \ the AcquisitionPools Client Functions"
    (defun URCi_IssueGenericEarningVault:object{IgnisCollectorV4.OutputCumulator}
        (owner-konto:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
    )
    (defun AQP-POOL|CC_VacateTrueFungible:string (patron:string executor:string pool-id:string))
    (defun AQP-POOL|CC_VacateOrtoFungible:string (patron:string executor:string pool-id:string dpof-id:string))
    (defun AQP-POOL|CC_VacateSemiFungible:string (patron:string executor:string pool-id:string dpsf-id:string))
    (defun AQP-POOL|CC_VacateNonFungible:string (patron:string executor:string pool-id:string dpnf-id:string))
    (defun AQP-ANK|C_RevokeBoostClass:string (patron:string executor:string boost-class-id:string))
    (defun AQP-ANK|C_IssueTrueFungibleAnchor:string
        (patron:string executor:string anchor-name:string dptf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dptf-amount:decimal)
    )
    (defun AQP-ANK|C_IssueSemiFungibleAnchor:string
        (patron:string executor:string anchor-name:string dpsf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpsf-nonce:integer)
    )
    (defun AQP-ANK|C_IssueNonFungibleAnchor:string
        (patron:string executor:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-trait-key:string dpnf-trait-value:string)
    )
    (defun AQP-ANK|C_IssueNonFungibleSetAnchor:string
        (patron:string executor:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-nonce-class:integer)
    )
    (defun AQP-ANK|C_RevokeAnchor:string (patron:string executor:string anchor-id:string))
    (defun AQP-SCR|C_IssueLiquidityScore:string
        (patron:string executor:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
    )
    (defun AQP-SCR|C_IssueTrueFungibleScore:string
        (patron:string executor:string score-name:string precision:integer mx-frozen:decimal)
    )
    (defun AQP-SCR|C_IssueOrtoFungibleScore:string
        (patron:string executor:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
    )
    (defun AQP-SCR|C_IssueSemiFungibleScore:string
        (patron:string executor:string score-name:string precision:integer sft-equality:bool)
    )
    (defun AQP-SCR|C_IssueNonFungibleScore:string
        (patron:string executor:string score-name:string precision:integer nft-score-model:integer)
    )
    (defun AQP-SCR|C_RotateScoreOwnership:string (patron:string executor:string executee:string score-id:string))
    (defun AQP-SCR|C_ControlScore:string (patron:string executor:string score-id:string new-can-upgrade:bool new-can-change-owner:bool))
    (defun AQP-SCR|C_CreateScoreBoostClassLink:string (patron:string executor:string score-id:string boost-class-id:string))
    (defun AQP-SCR|C_CreateScoreBoostLink:string (patron:string executor:string score-id:string boost-score-id:string))
    (defun AQP-SCR|C_EnableDebBoost:string (patron:string executor:string score-id:string))
    (defun AQP-SCR|C_SetSingleShareWeight:string (patron:string executor:string score-id:string flag:bool))
    (defun AQP-SCR|C_LockScoreDrift:string (patron:string executor:string score-id:string))
    (defun AQP-FVT|CC_LatchStreamEligible:string (patron:string executor:string fvt-id:string))
    (defun AQP-FVT|CC_RecomputeMemberCounts:string (patron:string fvt-id:string))
    (defun AQP-FVT|C_IssueScoreFromLatchedTemplate:[string] (patron:string executor:string fvt-id:string))
    (defun AQP-FVT|CC_LatchFarmTemplate:string (patron:string executor:string fvt-id:string))
    (defun AQP-FVT|C_ClearFarmTemplate:string (patron:string executor:string fvt-id:string))
    (defun AQP-FVT|C_RegisterScoreEntity:string (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string))
    (defun AQP-FVT|C_AdmitScoreEntity:string (patron:string executor:string fvt-id:string score-entity-id:string))
    (defun AQP-FVT|C_RejectScoreEntity:string (patron:string executor:string fvt-id:string score-entity-id:string))
    (defun AQP-FVT|C_WithdrawScoreEntity:string (patron:string executor:string fvt-id:string score-entity-id:string))
    (defun AQP-SCR|C_IssueTriplet:string
        (patron:string executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
    )
    (defun AQP-SCR|C_IssueSingleScoreModel:string
        (patron:string executor:string model-name:string score-class:integer collectable-id:string precision:integer nonces:[integer] nonce-score-values:[decimal] boost-class-id:string)
    )
    (defun AQP-SCR|C_CombineTripletScoreModel:string
        (patron:string executor:string model-name:string bronze-model-id:string silver-model-id:string golden-model-id:string)
    )
    (defun AQP-SCR|C_IssueScoreFromModel:string (patron:string executor:string model-id:string agency-name:string))
    (defun AQP-SCR|C_IssueSemiFungibleScoreDefinition:string
        (patron:string executor:string score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
    )
    (defun AQP-SCR|C_IssueNonFungibleScoreDefinition:string
        (patron:string executor:string score-id:string dpnf-id:string trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
    )
    (defun AQP-SCR|C_IssueNonFungibleSetScoreDefinition:string
        (patron:string executor:string score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
    )
    (defun AQP-POOL|C_Issue:string
        (patron:string executor:string pool-name:string asset-id:string aqp-class:integer)
    )
    (defun AQP-POOL|C_AddScore:string
        (patron:string executor:string pool-id:string score-id:string)
    )
    (defun AQP-POOL|C_RevokeScore:string
        (patron:string executor:string pool-id:string score-id:string)
    )
    (defun AQP-POOL|C_DisablePoolStake:string
        (patron:string executor:string pool-id:string)
    )
    (defun AQP-POOL|C_EnablePoolStake:string
        (patron:string executor:string pool-id:string)
    )
    (defun AQP-POOL|CC_StakeSemiFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
    )
    (defun AQP-POOL|CC_UnstakeSemiFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
    )
    (defun AQP-POOL|CC_StakeNonFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
        )
    )
    (defun AQP-POOL|CC_UnstakeNonFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
    )
    (defun AQP-POOL|CC_StakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
    )
    (defun AQP-POOL|CC_UnstakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
    )
    (defun AQP-POOL|CC_StakeOrtoFungible:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
    )
    (defun AQP-POOL|CC_UnstakeOrtoFungible:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
    )
    (defun AQP-POOL|C_SyncTrueFungibleAnchors:string
        (patron:string executee:string dptf-id:string)
    )
    (defun AQP-POOL|CC_SyncSemiFungibleAnchors:string
        (patron:string executee:string dpsf-id:string)
    )
    (defun AQP-POOL|CC_SyncNonFungibleAnchors:string
        (patron:string executee:string dpnf-id:string)
    )
    (defun AQP-POOL|C_AbortVacate:string
        (patron:string executor:string pool-id:string)
    )
    (defun AQP-POOL|A_FinalizeVacate:string (pool-id:string))
    (defun AQP-POOL|CC_FullVacate:string (patron:string executor:string pool-id:string))
    (defun AQP-POOL|CCp_BatchVacateTrueFungible:string
        (patron:string pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal]))
    (defun AQP-POOL|CCp_BatchVacateOrtoFungible:string
        (patron:string pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]]))
    (defun AQP-POOL|CCp_BatchVacateCollectables:string
        (patron:string pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun AQP-POOL|AAp_BatchDrainTrueFungible:string
        (pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal]))
    (defun AQP-POOL|AAp_BatchDrainOrtoFungible:string
        (pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]]))
    (defun AQP-POOL|AAp_BatchDrainCollectable:string
        (pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun AQP-FVT|C_Issue:string
        (patron:string executor:string fvt-name:string fvt-class:integer common-denominator:string)
    )
    (defun AQP-FVT|C_IssueMultipletFamily:string
        (
            patron:string
            executor:string
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
        )
    )
    (defun AQP-FVT|C_AddScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
    )
    (defun AQP-FVT|C_AddRewardLink:string
        (patron:string executor:string fvt-id:string reward-dptf-ids:[string] segmentation:bool multiplet-family-id:string dominance-split:bool)
    )
    (defun AQP-FVT|C_ToggleScoreEntityLink:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string enabled:bool)
    )
    (defun AQP-FVT|C_ToggleRewardLink:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string enabled:bool)
    )
    (defun AQP-FVT|C_SetMinInjectAmount:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
    )
    (defun AQP-FVT|C_SetQualitySplit:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
    )
    (defun AQP-FVT|C_Control:string
        (patron:string executor:string fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
    )
    (defun AQP-FVT|C_RotateOwnership:string
        (patron:string executor:string executee:string fvt-id:string)
    )
    (defun AQP-FVT|C_SetCommonDenominator:string
        (patron:string executor:string fvt-id:string common-denominator:string)
    )
    (defun AQP-FVT|C_SetMosaic:string
        (patron:string executor:string fvt-id:string mosaic:bool)
    )
    (defun AQP-FVT|C_SetSplitMode:string
        (patron:string executor:string fvt-id:string split-mode:string)
    )
    (defun AQP-FVT|C_IssueGenericEarningVault:string
        (patron:string executor:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
    )
    (defun AQP-FVT|CC_InjectStream:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
    )
    (defun AQP-FVT|CC_InjectCurrent:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
    )
    (defun AQP-FVT|CC_Inject:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
    )
    (defun AQP-FVT|CCp_InjectFixChunk:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
    )
    (defun AQP-FVT|CC_InjectFinalize:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
    )
    (defun AQP-FVT|CCp_UnstaleAll:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
    )
    (defun MTX-AQP|2|CC_Inject:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
    )
    (defun MTX-AQP|2|CC_SweepRevokeAnchor:string
        (patron:string executor:string anchor-id:string)
    )
    (defun AQP-FVT|CC_SweepRevokeAnchor:string
        (patron:string executor:string anchor-id:string)
    )
    (defun AQP-FVT|CC_SweepBegin:string
        (patron:string executor:string anchor-id:string)
    )
    (defun AQP-FVT|CCp_SweepRecomputeChunk:string
        (patron:string anchor-id:string chunk:integer)
    )
    (defun AQP-FVT|CC_UnstaleMyScores:string
        (patron:string executor:string fvt-ids:[string])
    )
    (defun AQP-FVT|CC_Collect:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
    )
    (defun AQP-EVCT|CCp_EvictMultiRewards:string
        (patron:string executor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
    )
    (defun AQP-EVCT|AAp_EvictMultiRewards:string
        (executor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
    )
    (defun AQP-EVCT|CC_EvictSingleReward:string
        (patron:string executor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
    )
    (defun AQP-EVCT|AA_EvictSingleReward:string
        (executor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
    )
    (defun AQP-EVCT|CC_FullEvictRewards:string
        (patron:string executor:string fvt-id:string)
    )
    (defun AQP-EVCT|AA_FullEvictRewards:string
        (executor:string fvt-id:string)
    )
    (defun AQP-DSA|C_DefineDelegationVault:string
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
    )
    (defun AQP-DSA|CC_OpenAgency:string
        (patron:string executor:string fvt-id:string pool-id:string score-entity-id:string fee-per-mille:integer
         collectable-id:string stake-nonces:[integer] stake-amounts:[integer])
    )
    (defun AQP-DSA|CC_IssueAgency:string
        (patron:string executor:string fvt-id:string agency-name:string fee-per-mille:integer
         stake-nonces:[integer] stake-amounts:[integer])
    )
    (defun AQP-DSA|C_CloseAgency:string
        (patron:string executor:string fvt-id:string score-entity-id:string)
    )
    (defun AQP-DSA|CC_ReopenAgency:string
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer
         display-name:string stake-nonces:[integer] stake-amounts:[integer])
    )
    (defun AQP-DSA|C_RecomputeCapture:string
        (patron:string fvt-id:string score-entity-id:string)
    )
    (defun AQP-DSA|C_SetOracleAuth:string
        (patron:string executor:string fvt-id:string oracle-guard:guard)
    )
    (defun AQP-DSA|C_OracleWrite:string
        (patron:string fvt-id:string score-entity-id:string nodes:integer uptime:integer)
    )
    (defun AQP-DSA|C_WithdrawRoyalty:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
    )
    (defun AQP-DSA|C_BurnRoyalty:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
    )
    (defun AQP-DSA|C_FuelRoyalty:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string swpair:string)
    )
    (defun AQP-DSA|C_SetAgencyFee:string
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
    )
    (defun AQP-DSA|C_SetAgencyAdminName:string
        (patron:string executor:string fvt-id:string score-entity-id:string admin-name:string)
    )
    (defun AQP-DSA|C_SetAgencySlots:string
        (patron:string executor:string fvt-id:string score-entity-id:string slot-limit:integer topup-pct:integer)
    )
    (defun AQP-DSA|A_ToggleExternalOracle:string (patron:string executor:string on:bool))
    (defun AQP-DSA|A_SetOracleValidity:string (patron:string executor:string seconds:integer))
    (defun AQP-FVT|CC_ClearPoolSweep:string (patron:string pool-id:string))
    (defun AQP-FVT|CCp_FvtFixSlice:string (patron:string fvt-id:string reward-dptf-id:string users:[string]))
    (defun AQP-POOL|CC_FinalizeScoreRevoke:string (patron:string executor:string pool-id:string score-id:string))
    (defun AQP-POOL|CC_ReassignCollectableStakeBeneficiary:string (
            patron:string
            owner:string
            pool-id:string
            collectable-id:string
            son:bool
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        ))
    (defun AQP-STAKE|C_ReassignOrtoStakeBeneficiary:string (
            patron:string
            owner:string
            pool-id:string
            dpof-id:string
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        ))
    (defun AQP-STAKE|C_ReassignTrueFungibleStakeBeneficiary:string (
            patron:string
            owner:string
            pool-id:string
            dptf-id:string
            amount:decimal
            current-beneficiary:string
            new-beneficiary:string
        ))
    (defun AQP-STAKE|C_ReassignCollectableStakeBeneficiary:string (
            patron:string
            owner:string
            pool-id:string
            collectable-id:string
            son:bool
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        ))
    (defun AQP-STAKE|C_StakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal))
    (defun AQP-STAKE|C_UnstakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal))
    (defun AQP-STAKE|C_StakeOrtoFungible:string
        (patron:string executor:string executee:string pool-id:string dpof-id:string nonces:[integer]))
    (defun AQP-STAKE|C_UnstakeOrtoFungible:string
        (patron:string executor:string executee:string pool-id:string dpof-id:string nonces:[integer]))
    (defun AQP-STAKE|C_StakeSemiFungibleCollectable:string
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    (defun AQP-STAKE|C_UnstakeSemiFungibleCollectable:string
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    (defun AQP-STAKE|C_StakeNonFungibleCollectable:string
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer]))
    (defun AQP-STAKE|C_UnstakeNonFungibleCollectable:string
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    (defun AQP-POOL|CC_ReassignOrtoStakeBeneficiary:string (
            patron:string
            owner:string
            pool-id:string
            dpof-id:string
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        ))
    (defun AQP-POOL|CC_ReassignTrueFungibleStakeBeneficiary:string (
            patron:string
            owner:string
            pool-id:string
            dptf-id:string
            amount:decimal
            current-beneficiary:string
            new-beneficiary:string
        ))
    (defun AQP-POOL|CC_UpdateScoreMultipliers:string (patron:string executor:string score-id:string
         mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal))
    (defun AQP-POOL|CCp_BackfillScoreSlice:string (patron:string pool-id:string score-id:string beneficiaries:[string]))
    (defun AQP-POOL|CCp_ReleaseSpecialCustodial:string (patron:string pool-id:string executee:string dpof-id:string nonce:integer))
    (defun AQP-POOL|CCp_StakeSpecialCustodial:string (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        ))
    (defun AQP-POOL|C_BeginScoreRevoke:string (patron:string executor:string pool-id:string score-id:string))
    (defun AQP-POOL|Cp_DrainScoreSlice:string (patron:string pool-id:string score-id:string accounts:[string]))
    (defun UC_FormatStakeCollectableResult:string (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonce-count:integer
        ))
    (defun UC_FormatStakeOrtoFungibleResult:string (pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonce-count:integer))
    (defun UC_FormatStakeTrueFungibleResult:string (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal))
    (defun UC_FormatUnstakeCollectableResult:string (pool-id:string owner-id:string collectable-id:string son:bool nonce-count:integer))
    (defun UC_FormatUnstakeOrtoFungibleResult:string (pool-id:string owner-id:string dpof-id:string nonce-count:integer))
    (defun UC_FormatUnstakeTrueFungibleResult:string (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal))
    (defun UC_FormatVacateCollectableResult:string (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonce-count:integer
        ))
    (defun UC_ShortAccount:string (account:string))
    (defun AQP-SCR|A_MakeScoreCritical:string (executor:string score-id:string))
)
(module TS02-C3 GOV
    (implements OuronetPolicyV2)
    (implements TalosStageTwo_ClientThreeV21)
    (defconst GV|PRECISION:integer                      6)
    (defconst GV|MX_FROZEN:decimal                      2.0)
    (defconst GV|POOL_CLASS_TF:integer                  1)      
    (defconst GV|FVT_CLASS_VAULT:integer                1)      
    (defconst GV|SCORE_ENTITY_SCORE:integer             1)
    (defconst GV|COMMON_BAR:string                      "|")
    (defconst GOV|MD_TS02-C3                            (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|TS02-C3_ADMIN)))
    (defcap GOV|TS02-C3_ADMIN ()                        (enforce-guard GOV|MD_TS02-C3))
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
    (defcap P|TS ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (gap:bool (ref-DALOS::UR_GAP))
            )
            (enforce (not gap) "While Global Administrative Pause is online, no client Functions can be executed")
            (compose-capability (P|TALOS-SUMMONER))
        )
    )
    (defcap P|TALOS-SUMMONER ()
        true
    )
    (defcap P|ADMINISTRATIVE-SUMMONER ()
        (compose-capability (P|TS))
        (compose-capability (GOV|TS02-C3_ADMIN))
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
        (with-capability (GOV|TS02-C3_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|TS02-C3_ADMIN)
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
        (with-capability (GOV|TS02-C3_ADMIN)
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
        (with-capability (GOV|TS02-C3_ADMIN)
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
                (ref-P|TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                (ref-P|ANK:module{OuronetPolicyV2} AQP-ANK)
                (ref-P|SCR:module{OuronetPolicyV2} AQP-SCORE)
                (ref-P|AQP:module{OuronetPolicyV2} AQP-POOL)
                (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                (ref-P|VCT:module{OuronetPolicyV2} AQP-VCT)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (ref-P|MTX-AQP:module{OuronetPolicyV2} MTX-AQP)
                (ref-P|DSA:module{OuronetPolicyV2} AQP-DSA)
                (ref-P|EVCT:module{OuronetPolicyV2} AQP-EVCT)
                (ref-P|STAKE:module{OuronetPolicyV2} AQP-STAKE)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|TS01-A::P|A_AddIMP mg)
            (ref-P|ANK::P|A_AddIMP mg)
            (ref-P|SCR::P|A_AddIMP mg)
            (ref-P|AQP::P|A_AddIMP mg)
            (ref-P|FVT::P|A_AddIMP mg)
            (ref-P|VCT::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            (ref-P|MTX-AQP::P|A_AddIMP mg)
            (ref-P|DSA::P|A_AddIMP mg)
            (ref-P|EVCT::P|A_AddIMP mg)
            (ref-P|STAKE::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )
    (defun P|A_DefineUnity ()
        (let
            (
                (ref-P|UNITY:module{stoa-ns.StoaPolicyV1} stoa-ns.UNITY)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|UNITY::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defcap SECURE ()
        true
    )
    (defcap AQP|C>STAKE-TRUE-FUNGIBLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>UNSTAKE-TRUE-FUNGIBLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>STAKE-SPECIAL-CUSTODIAL
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>RELEASE-SPECIAL-CUSTODIAL
        (patron:string pool-id:string beneficiary-id:string dpof-id:string nonce:integer)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>STAKE-ORTO-FUNGIBLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>UNSTAKE-ORTO-FUNGIBLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>STAKE-SEMI-FUNGIBLE-COLLECTABLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>UNSTAKE-SEMI-FUNGIBLE-COLLECTABLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>STAKE-NON-FUNGIBLE-COLLECTABLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>UNSTAKE-NON-FUNGIBLE-COLLECTABLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|A>MAKE-SCORE-CRITICAL (executor:string score-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (compose-capability (P|ADMINISTRATIVE-SUMMONER))
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (let
                (
                    (pool-id:string (ref-SCR::UR_SCR|ScoreAqpoolLink score-id))
                )
                (enforce
                    (fold (and) true
                        [ (= 1 (ref-SCR::UR_SCR|ScoreClass score-id))
                          (!= pool-id GV|COMMON_BAR)
                          (= 0 (ref-SCR::UR_SCR|ScoreNzsCount score-id))
                          (= 0.0 (ref-SCR::UR_SCR|ScoreTotalDebScore score-id)) ])
                    (format
                        "Score {} cannot be made critical: needs score-class 1 (TRUE FUNGIBLE, got {}), employment by a pool (aqpool-link {}), and no stakers (nzs {}, deb weight {})"
                        [ score-id
                          (ref-SCR::UR_SCR|ScoreClass score-id)
                          pool-id
                          (ref-SCR::UR_SCR|ScoreNzsCount score-id)
                          (ref-SCR::UR_SCR|ScoreTotalDebScore score-id) ]))
            )
        )
    )
    (defcap AQP|C>UPDATE-SCORE-MULTIPLIERS
        (patron:string executor:string score-id:string
         mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>BEGIN-SCORE-REVOKE
        (patron:string executor:string pool-id:string score-id:string slot-index:integer)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>DRAIN-SCORE-SLICE
        (patron:string pool-id:string score-id:string accounts:[string])
        (compose-capability (P|TS))
    )
    (defcap AQP|C>FINALIZE-SCORE-REVOKE
        (patron:string executor:string pool-id:string score-id:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>REASSIGN-ORTO-BENEFICIARY
        (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>REASSIGN-COLLECTABLE-BENEFICIARY
        (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY
        (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string)
        (compose-capability (P|TS))
    )
    (defcap FVT|C>CLEAR-POOL-SWEEP
        (patron:string pool-id:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>BACKFILL-SCORE-SLICE
        (patron:string pool-id:string score-id:string beneficiaries:[string])
        (compose-capability (P|TS))
    )
    (defcap AQP|C>SYNC-TF-ANCHORS
        (patron:string beneficiary-id:string dptf-id:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>SYNC-SEMI-FUNGIBLE-ANCHORS
        (patron:string beneficiary-id:string dpsf-id:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>SYNC-NON-FUNGIBLE-ANCHORS
        (patron:string beneficiary-id:string dpnf-id:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>ABORT-VACATE
        (patron:string pool-id:string)
        (compose-capability (P|TS))
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UC_ShortAccount:string (account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UC_ShortAccount account)
        )
    )
    (defun UC_FormatStakeTrueFungibleResult:string
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        (if (= owner-id beneficiary-id)
            (format "Successfully staked TrueFungible {} amount {} into Pool {} (self-stake, {}). "
                [dptf-id amount pool-id (UC_ShortAccount owner-id)]
            )
            (format "Successfully staked TrueFungible {} amount {} into Pool {} for beneficiary {} (owner {}). "
                [dptf-id amount pool-id (UC_ShortAccount beneficiary-id) (UC_ShortAccount owner-id)]
            )
        )
    )
    (defun UC_FormatUnstakeTrueFungibleResult:string
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        (if (= owner-id beneficiary-id)
            (format "Successfully unstaked TrueFungible {} amount {} from Pool {} (self-stake, {}). "
                [dptf-id amount pool-id (UC_ShortAccount owner-id)]
            )
            (format "Successfully unstaked TrueFungible {} amount {} from Pool {} for beneficiary {} (owner {}). "
                [dptf-id amount pool-id (UC_ShortAccount beneficiary-id) (UC_ShortAccount owner-id)]
            )
        )
    )
    (defun UC_FormatStakeOrtoFungibleResult:string
        (pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonce-count:integer)
        (if (= owner-id beneficiary-id)
            (format "Successfully staked OrtoFungible {} ({} whole nonces) into Pool {} (self-stake, {}). "
                [
                    dpof-id
                    nonce-count
                    pool-id
                    (UC_ShortAccount owner-id)
                ]
            )
            (format "Successfully staked OrtoFungible {} ({} whole nonces) into Pool {} for beneficiary {} (owner {}). "
                [
                    dpof-id
                    nonce-count
                    pool-id
                    (UC_ShortAccount beneficiary-id)
                    (UC_ShortAccount owner-id)
                ]
            )
        )
    )
    (defun UC_FormatUnstakeOrtoFungibleResult:string
        (pool-id:string owner-id:string dpof-id:string nonce-count:integer)
        (format "Successfully unstaked OrtoFungible {} ({} whole nonces) from Pool {} (owner {}). "
            [
                dpof-id
                nonce-count
                pool-id
                (UC_ShortAccount owner-id)
            ]
        )
    )
    (defun UC_FormatStakeCollectableResult:string
        (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonce-count:integer
        )
        (if (= owner-id beneficiary-id)
            (format "Successfully staked {} {} ({} nonces) into Pool {} (self-stake, {}). "
                [
                    (if son "DPSF" "DPNF")
                    collectable-id
                    nonce-count
                    pool-id
                    (UC_ShortAccount owner-id)
                ]
            )
            (format "Successfully staked {} {} ({} nonces) into Pool {} for beneficiary {} (owner {}). "
                [
                    (if son "DPSF" "DPNF")
                    collectable-id
                    nonce-count
                    pool-id
                    (UC_ShortAccount beneficiary-id)
                    (UC_ShortAccount owner-id)
                ]
            )
        )
    )
    (defun UC_FormatUnstakeCollectableResult:string
        (pool-id:string owner-id:string collectable-id:string son:bool nonce-count:integer)
        (format "Successfully unstaked {} {} ({} nonces) from Pool {} (owner {}). "
            [
                (if son "DPSF" "DPNF")
                collectable-id
                nonce-count
                pool-id
                (UC_ShortAccount owner-id)
            ]
        )
    )
    (defun UC_FormatVacateCollectableResult:string
        (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonce-count:integer
        )
        (format "Successfully vacated {} {} ({} nonces) from Pool {} (owner {} → beneficiary {}). "
            [
                (if son "DPSF" "DPNF")
                collectable-id
                nonce-count
                pool-id
                (UC_ShortAccount owner-id)
                (UC_ShortAccount beneficiary-id)
            ]
        )
    )
    (defun URCi_IssueGenericEarningVault:object{IgnisCollectorV4.OutputCumulator}
        (owner-konto:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
        (let*
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                (score-name:string (concat [vault-name "Score"]))
                (pool-name:string (concat [vault-name "Pool"]))
                (fvt-name:string (concat [vault-name "Vault"]))
                (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                (pool-id:string (ref-U|DALOS::UDC_Makeid pool-name))
                (fvt-id:string (ref-U|DALOS::UDC_Makeid fvt-name))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-SCR::URCi_IssueScore owner-konto [score-id])
                    (ref-AQP::URCi_Issue [pool-id])
                    (ref-AQP::URCi_AddScore [pool-id score-id])
                    (ref-FVT::URCi_Issue owner-konto [fvt-id])
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        (ref-IGNIS::UC_IgnisPrice "AQP-FVT|C_AddScoreEntity" "add-score-entity")
                        owner-konto (ref-IGNIS::URC_IsVirtualGasZero) [fvt-id score-id])
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        (ref-IGNIS::UC_IgnisPrice "AQP-FVT|C_AddRewardLink" "add-reward-link")
                        owner-konto (ref-IGNIS::URC_IsVirtualGasZero)
                        [fvt-id reward-dptf-id GV|COMMON_BAR])
                ]
                []
            )
        )
    )
    (defun AQP-POOL|CC_VacateTrueFungible:string
        (patron:string executor:string pool-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::XB_VacateTrueFungible executor pool-id))
                (format "Successfully vacated the TrueFungible leg of Pool {}." [pool-id])
            )
        )
    )
    (defun AQP-POOL|CC_VacateOrtoFungible:string
        (patron:string executor:string pool-id:string dpof-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::XB_VacateOrtoFungible patron executor pool-id dpof-id))
                (format "Successfully vacated OrtoFungible {} of Pool {}." [dpof-id pool-id])
            )
        )
    )
    (defun AQP-POOL|CC_VacateSemiFungible:string
        (patron:string executor:string pool-id:string dpsf-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::XB_VacateSemiFungible executor pool-id dpsf-id))
                (format "Successfully vacated SemiFungible {} of Pool {}." [dpsf-id pool-id])
            )
        )
    )
    (defun AQP-POOL|CC_VacateNonFungible:string
        (patron:string executor:string pool-id:string dpnf-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::XB_VacateNonFungible executor pool-id dpnf-id))
                (format "Successfully vacated NonFungible {} of Pool {}." [dpnf-id pool-id])
            )
        )
    )
    (defun AQP-DSA|C_DefineDelegationVault:string
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_DefineDelegationVault patron executor fvt-id model-id unit-score
                            multiplet-family-id)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "DSA vault defined on FVT {} (model {}, unit-score {}, ladder family {})."
                    [fvt-id model-id unit-score multiplet-family-id])
            )
        )
    )
    (defun AQP-DSA|C_SetOracleAuth:string
        (patron:string executor:string fvt-id:string oracle-guard:guard)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_SetOracleAuth patron executor fvt-id oracle-guard)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Oracle authority set + oracle-on armed on FVT {}." [fvt-id])
            )
        )
    )
    (defun AQP-DSA|C_OracleWrite:string
        (patron:string fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_OracleWrite patron fvt-id score-entity-id nodes uptime)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Oracle wrote nodes {} / uptime {}‰ for agency {}." [nodes uptime score-entity-id])
            )
        )
    )
    (defun AQP-DSA|C_WithdrawRoyalty:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_WithdrawRoyalty patron executor fvt-id reward-dptf-id)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Royalty pool of {} on FVT {} withdrawn to the owner." [reward-dptf-id fvt-id])
            )
        )
    )
    (defun AQP-DSA|C_BurnRoyalty:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_BurnRoyalty patron executor fvt-id reward-dptf-id)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Royalty pool of {} on FVT {} burned." [reward-dptf-id fvt-id])
            )
        )
    )
    (defun AQP-DSA|C_FuelRoyalty:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string swpair:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_FuelRoyalty patron executor fvt-id reward-dptf-id swpair)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Royalty pool of {} on FVT {} fueled into swpair {}." [reward-dptf-id fvt-id swpair])
            )
        )
    )
    (defun AQP-DSA|C_SetAgencyFee:string
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_SetAgencyFee patron executor fvt-id score-entity-id fee-per-mille)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Agency {} fee set to {} per-mille." [score-entity-id fee-per-mille])
            )
        )
    )
    (defun AQP-DSA|C_SetAgencyAdminName:string
        (patron:string executor:string fvt-id:string score-entity-id:string admin-name:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_SetAgencyAdminName patron executor fvt-id score-entity-id admin-name)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (if (= admin-name BAR)
                    (format "Agency {} administrative name cleared -- its operator's own name shows again." [score-entity-id])
                    (format "Agency {} now displays as {} on this vault." [score-entity-id admin-name])
                )
            )
        )
    )
    (defun AQP-DSA|C_SetAgencySlots:string
        (patron:string executor:string fvt-id:string score-entity-id:string
         slot-limit:integer topup-pct:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_SetAgencySlots patron executor fvt-id score-entity-id slot-limit topup-pct)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (if (= slot-limit 0)
                    (format "Agency {} admission limit cleared -- it now admits freely." [score-entity-id])
                    (format "Agency {} admits up to {} base score ({} units + {}% of one unit)."
                        [score-entity-id
                         (+ (* (dec slot-limit) (dec (ref-DSA::UR_DSA-TMP|UnitScore fvt-id)))
                            (/ (* (dec topup-pct) (dec (ref-DSA::UR_DSA-TMP|UnitScore fvt-id))) 100.0))
                         slot-limit topup-pct])
                )
            )
        )
    )
    (defun AQP-DSA|A_ToggleExternalOracle:string (patron:string executor:string on:bool)
        (with-capability (P|TS)
            (let
                (
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                (ref-DSA::A_ToggleExternalOracle patron executor on)
                (format "Global external-oracle switch set to {}." [on])
            )
        )
    )
    (defun AQP-DSA|A_SetOracleValidity:string (patron:string executor:string seconds:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                (ref-DSA::A_SetOracleValidity patron executor seconds)
                (format "Global oracle-validity window set to {} seconds." [seconds])
            )
        )
    )
    (defun AQP-ANK|C_RevokeBoostClass:string
        (patron:string executor:string boost-class-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ANK::C_RevokeBoostClass patron executor boost-class-id)
                )
                (format "Successfully revoked BoostClass {}." [boost-class-id])
            )
        )
    )
    (defun AQP-ANK|C_IssueTrueFungibleAnchor:string
        (patron:string executor:string anchor-name:string dptf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dptf-amount:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ANK::C_IssueTrueFungibleAnchor 
                            patron executor anchor-name dptf-id acnoi boost-class-name-or-id anchor-precision anchor-promile dptf-amount
                        )
                    )
                    (out:[string] (at "output" ico))
                    (anchor-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (if acnoi
                    (format "Successfully issued TrueFungible Anchor {} (new BoostClass {}) for {}." [anchor-id (at 1 out) dptf-id])
                    (format "Successfully issued TrueFungible Anchor {} for {}." [anchor-id dptf-id])
                )
            )
        )
    )
    (defun AQP-ANK|C_IssueSemiFungibleAnchor:string
        (patron:string executor:string anchor-name:string dpsf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpsf-nonce:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ANK::C_IssueSemiFungibleAnchor 
                            patron executor anchor-name dpsf-id acnoi boost-class-name-or-id anchor-precision anchor-promile dpsf-nonce
                        )
                    )
                    (out:[string] (at "output" ico))
                    (anchor-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (if acnoi
                    (format "Successfully issued SemiFungible Anchor {} (new BoostClass {}) for {}." [anchor-id (at 1 out) dpsf-id])
                    (format "Successfully issued SemiFungible Anchor {} for {}." [anchor-id dpsf-id])
                )
            )
        )
    )
    (defun AQP-ANK|C_IssueNonFungibleAnchor:string
        (patron:string executor:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-trait-key:string dpnf-trait-value:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ANK::C_IssueNonFungibleAnchor 
                            patron executor anchor-name dpnf-id acnoi boost-class-name-or-id anchor-precision anchor-promile dpnf-trait-key dpnf-trait-value
                        )
                    )
                    (out:[string] (at "output" ico))
                    (anchor-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (if acnoi
                    (format "Successfully issued NonFungible Anchor {} (new BoostClass {}) for {}." [anchor-id (at 1 out) dpnf-id])
                    (format "Successfully issued NonFungible Anchor {} for {}." [anchor-id dpnf-id])
                )
            )
        )
    )
    (defun AQP-ANK|C_IssueNonFungibleSetAnchor:string
        (patron:string executor:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-nonce-class:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ANK::C_IssueNonFungibleSetAnchor
                            patron executor anchor-name dpnf-id acnoi boost-class-name-or-id anchor-precision anchor-promile dpnf-nonce-class
                        )
                    )
                    (out:[string] (at "output" ico))
                    (anchor-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (if acnoi
                    (format "Successfully issued NonFungible Set Anchor {} (new BoostClass {}) for {}." [anchor-id (at 1 out) dpnf-id])
                    (format "Successfully issued NonFungible Set Anchor {} for {}." [anchor-id dpnf-id])
                )
            )
        )
    )
    (defun AQP-ANK|C_RevokeAnchor:string (patron:string executor:string anchor-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                )
                (ref-IGNIS::XE_CollectIgnis patron 
                    (ref-ANK::C_RevokeAnchor patron executor anchor-id)
                )
                (format "Successfully revoked Anchor {}." [anchor-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueLiquidityScore:string
        (patron:string executor:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueLiquidityScore patron executor score-name precision lp-denominator mx-frozen mx-sleeping)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued Liquidity Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_IssueTrueFungibleScore:string
        (patron:string executor:string score-name:string precision:integer mx-frozen:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueTrueFungibleScore patron executor score-name precision mx-frozen)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued TrueFungible Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_IssueOrtoFungibleScore:string
        (patron:string executor:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueOrtoFungibleScore patron executor score-name precision mx-sleeping mx-hibernated)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued OrtoFungible Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_IssueSemiFungibleScore:string
        (patron:string executor:string score-name:string precision:integer sft-equality:bool)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueSemiFungibleScore patron executor score-name precision sft-equality)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued SemiFungible Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_IssueNonFungibleScore:string
        (patron:string executor:string score-name:string precision:integer nft-score-model:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueNonFungibleScore patron executor score-name precision nft-score-model)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued NonFungible Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_RotateScoreOwnership:string (patron:string executor:string executee:string score-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_RotateOwnership patron executor executee score-id))
                (format "Successfully rotated ownership for score {} to {}." [score-id (ref-I|OURONET::OI|UC_ShortAccount executee)])
            )
        )
    )
    (defun AQP-SCR|C_ControlScore:string (patron:string executor:string score-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SCR::C_Control patron executor score-id new-can-upgrade new-can-change-owner)
                )
                (format "Successfully updated control flags for score {}." [score-id])
            )
        )
    )
    (defun AQP-SCR|C_CreateScoreBoostClassLink:string (patron:string executor:string score-id:string boost-class-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_CreateBoostClassLink patron executor score-id boost-class-id))
                (format "Successfully linked score {} to BoostClass {}." [score-id boost-class-id])
            )
        )
    )
    (defun AQP-SCR|C_CreateScoreBoostLink:string (patron:string executor:string score-id:string boost-score-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_CreateBoostLink patron executor score-id boost-score-id))
                (format "Successfully linked score {} to boost score {}." [score-id boost-score-id])
            )
        )
    )
    (defun AQP-SCR|C_SetSingleShareWeight:string
        (patron:string executor:string score-id:string flag:bool)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_SetSingleShareWeight patron executor score-id flag))
                (format "Score {} now weighs a raw single share: {}." [score-id flag])
            )
        )
    )
    (defun AQP-SCR|C_EnableDebBoost:string (patron:string executor:string score-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_EnableDebBoost patron executor score-id))
                (format "Successfully enabled DEB boost for score {}." [score-id])
            )
        )
    )
    (defun AQP-SCR|C_LockScoreDrift:string (patron:string executor:string score-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_LockScoreDrift patron executor score-id))
                (format "Score {} is now permanently drift-locked." [score-id])
            )
        )
    )
    (defun AQP-SCR|A_MakeScoreCritical:string (executor:string score-id:string)
        (with-capability (AQP|A>MAKE-SCORE-CRITICAL executor score-id)
            (let
                (
                    (ref-UVV:module{stoa-ns.UnityVestaVaultV1} stoa-ns.UNITY)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-UVV::XE_UVV|LinkScore score-id)
                (format "Score {} is now CRITICAL -- the Unity Vesta Vault pays out against it, employed by pool {}. Executed by {}."
                    [score-id (ref-SCR::UR_SCR|ScoreAqpoolLink score-id)
                     (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-FVT|CC_RecomputeMemberCounts:string (patron:string fvt-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::CC_RecomputeMemberCounts patron fvt-id))
                (format "FVT {} member counters recomputed from its membership." [fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_IssueScoreFromLatchedTemplate:[string]
        (patron:string executor:string fvt-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-FVT::C_IssueScoreFromLatchedTemplate patron executor fvt-id))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (at "output" ico)
            )
        )
    )
    (defun AQP-FVT|CC_LatchFarmTemplate:string (patron:string executor:string fvt-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::CC_LatchFarmTemplate patron executor fvt-id))
                (format "Farm {} is latched to the shape of its current member." [fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_ClearFarmTemplate:string (patron:string executor:string fvt-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::C_ClearFarmTemplate patron executor fvt-id))
                (format "Farm {} template cleared; it is unlatched." [fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_RegisterScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_RegisterScoreEntity patron executor fvt-id score-entity-type score-entity-id))
                (if (= executor (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                    (format "Score {} admitted to farm {} -- you own it, so no approval was needed." [score-entity-id fvt-id])
                    (format "Score {} registered with farm {}; awaiting the farm owner's admission." [score-entity-id fvt-id]))
            )
        )
    )
    (defun AQP-FVT|C_AdmitScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_AdmitScoreEntity patron executor fvt-id score-entity-id))
                (format "Score {} admitted to farm {}." [score-entity-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_RejectScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_RejectScoreEntity patron executor fvt-id score-entity-id))
                (format "Registration of score {} with farm {} declined; the pending row is cleared and the score may be offered again."
                    [score-entity-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_WithdrawScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_WithdrawScoreEntity patron executor fvt-id score-entity-id))
                (format "Your registration of score {} with farm {} is withdrawn; you may register it again, here or elsewhere."
                    [score-entity-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|CC_LatchStreamEligible:string (patron:string executor:string fvt-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::CC_LatchStreamEligible patron executor fvt-id))
                (format "FVT {} is now stream-eligible; its membership is permanently drift-locked." [fvt-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueTriplet:string
        (patron:string executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueTriplet patron executor bronze-score-id silver-score-id golden-score-id)
                    )
                    (out:[string] (at "output" ico))
                    (triplet-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued triplet {}." [triplet-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueSingleScoreModel:string
        (patron:string executor:string model-name:string score-class:integer collectable-id:string precision:integer nonces:[integer] nonce-score-values:[decimal] boost-class-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueSingleScoreModel patron executor model-name score-class collectable-id precision nonces nonce-score-values boost-class-id)
                    )
                    (model-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully defined single score-entity model {}." [model-id])
            )
        )
    )
    (defun AQP-SCR|C_CombineTripletScoreModel:string
        (patron:string executor:string model-name:string bronze-model-id:string silver-model-id:string golden-model-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_CombineTripletScoreModel patron executor model-name bronze-model-id silver-model-id golden-model-id)
                    )
                    (model-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully combined triplet score-entity model {}." [model-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueScoreFromModel:string (patron:string executor:string model-id:string agency-name:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueScoreFromModel patron executor model-id agency-name)
                    )
                    (entity-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued score entity {} from model {}." [entity-id model-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueSemiFungibleScoreDefinition:string
        (patron:string executor:string score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-AQP::UEV_ScoreDefinitionTargetMatchesPool score-id dpsf-id)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SCR::C_IssueSemiFungibleScoreDefinition patron executor score-id dpsf-id nonces nonce-score-values)
                )
                (format "Successfully issued SemiFungible score definitions for score {} and dpsf-id {}." [score-id dpsf-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueNonFungibleScoreDefinition:string
        (patron:string executor:string score-id:string dpnf-id:string trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-AQP::UEV_ScoreDefinitionTargetMatchesPool score-id dpnf-id)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SCR::C_IssueNonFungibleScoreDefinition patron executor score-id dpnf-id trait-keys trait-values trait-score-values)
                )
                (format "Successfully issued NonFungible score definitions for score {} and dpnf-id {}." [score-id dpnf-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueNonFungibleSetScoreDefinition:string
        (patron:string executor:string score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-AQP::UEV_ScoreDefinitionTargetMatchesPool score-id dpnf-id)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SCR::C_IssueNonFungibleSetScoreDefinition patron executor score-id dpnf-id dpnf-nonce-classes class-score-values)
                )
                (format "Successfully issued NonFungible set score definitions for score {} and dpnf-id {}." [score-id dpnf-id])
            )
        )
    )
    (defun AQP-POOL|C_Issue:string
        (patron:string executor:string pool-name:string asset-id:string aqp-class:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-AQP::C_Issue patron executor pool-name asset-id aqp-class)
                    )
                    (out:[string] (at "output" ico))
                    (pool-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully issued Acquisition Pool {} (class {} for asset {})." [pool-id aqp-class asset-id])
            )
        )
    )
    (defun AQP-POOL|C_AddScore:string
        (patron:string executor:string pool-id:string score-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::C_AddScore patron executor pool-id score-id)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully assigned Score {} to Pool {}." [score-id pool-id])
            )
        )
    )
    (defun AQP-POOL|C_RevokeScore:string
        (patron:string executor:string pool-id:string score-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::C_RevokeScore patron executor pool-id score-id)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully revoked Score {} from Pool {}." [score-id pool-id])
            )
        )
    )
    (defun AQP-POOL|C_DisablePoolStake:string
        (patron:string executor:string pool-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::C_DisablePoolStake patron executor pool-id)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully disabled staking on Pool {}." [pool-id])
            )
        )
    )
    (defun AQP-POOL|C_EnablePoolStake:string
        (patron:string executor:string pool-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::C_EnablePoolStake patron executor pool-id)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully enabled staking on Pool {}." [pool-id])
            )
        )
    )
    (defun AQP-POOL|CC_StakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
        (with-capability (AQP|C>STAKE-TRUE-FUNGIBLE patron pool-id executor executee dptf-id amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_TrueFungibleStakeFlow patron executor executee pool-id dptf-id amount true)
                )
                (ref-DSA::UEV_PoolAdmission pool-id)
                (UC_FormatStakeTrueFungibleResult pool-id executor executee dptf-id amount)
            )
        )
    )
    (defun AQP-POOL|CC_UnstakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
        (with-capability (AQP|C>UNSTAKE-TRUE-FUNGIBLE patron pool-id executor executee dptf-id amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_TrueFungibleStakeFlow patron executor executee pool-id dptf-id amount false)
                )
                (UC_FormatUnstakeTrueFungibleResult pool-id executor executee dptf-id amount)
            )
        )
    )
    (defun AQP-POOL|CCp_StakeSpecialCustodial:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (nonce-count:integer (length nonces))
                (nonce-amounts:[decimal] (ref-DPOF::UR_NoncesSupplies dpof-id nonces))
            )
            (with-capability
                (AQP|C>STAKE-SPECIAL-CUSTODIAL patron pool-id executor executee dpof-id nonces nonce-amounts)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CCp_StakeSpecialCustodial
                            patron executor executee pool-id dpof-id nonces nonce-amounts
                        )
                    )
                    (format "Staked {} sleeping nonce(s) of {} into pool {} under POOL CUSTODY for {}. Releasable only at maturity."
                        [nonce-count dpof-id pool-id (UC_ShortAccount executee)]
                    )
                )
            )
        )
    )
    (defun AQP-POOL|CCp_ReleaseSpecialCustodial:string
        (patron:string pool-id:string executee:string dpof-id:string nonce:integer)
        (with-capability
            (AQP|C>RELEASE-SPECIAL-CUSTODIAL patron pool-id executee dpof-id nonce)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CCp_ReleaseSpecialCustodial patron pool-id executee dpof-id nonce)
                )
                (format "Released sleeping nonce {} of {} from pool {}: batch dissolved, native sent to {}."
                    [nonce dpof-id pool-id (UC_ShortAccount executee)]
                )
            )
        )
    )
    (defun AQP-POOL|CC_ReassignOrtoStakeBeneficiary:string
        (
            patron:string
            owner:string
            pool-id:string
            dpof-id:string
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        )
        (with-capability
            (AQP|C>REASSIGN-ORTO-BENEFICIARY
                patron owner pool-id dpof-id nonce current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_ReassignOrtoStakeBeneficiary
                        patron owner pool-id dpof-id nonce current-beneficiary new-beneficiary
                    )
                )
                (format "Nonce {} of {} in pool {} now earns for {} instead of {}; owner {} and the position are unchanged."
                    [nonce dpof-id pool-id (UC_ShortAccount new-beneficiary)
                     (UC_ShortAccount current-beneficiary) (UC_ShortAccount owner)]
                )
            )
        )
    )
    (defun AQP-STAKE|C_ReassignOrtoStakeBeneficiary:string
        (
            patron:string
            owner:string
            pool-id:string
            dpof-id:string
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        )
        (with-capability
            (AQP|C>REASSIGN-ORTO-BENEFICIARY
                patron owner pool-id dpof-id nonce current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-STAKE::C_ReassignOrtoStakeBeneficiary
                        patron owner pool-id dpof-id nonce current-beneficiary new-beneficiary
                    )
                )
                (format "Nonce {} of {} in pool {} now earns for {} instead of {}; owner {} and the position are unchanged. (SHORT path.)"
                    [nonce dpof-id pool-id (UC_ShortAccount new-beneficiary)
                     (UC_ShortAccount current-beneficiary) (UC_ShortAccount owner)]
                )
            )
        )
    )
    (defun AQP-STAKE|C_ReassignTrueFungibleStakeBeneficiary:string
        (
            patron:string
            owner:string
            pool-id:string
            dptf-id:string
            amount:decimal
            current-beneficiary:string
            new-beneficiary:string
        )
        (with-capability
            (AQP|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY
                patron owner pool-id dptf-id amount current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-STAKE::C_ReassignTrueFungibleStakeBeneficiary
                        patron owner pool-id dptf-id amount current-beneficiary new-beneficiary
                    )
                )
                (format "{} of {} in pool {} now earns for {} instead of {}; owner {} keeps the position. (SHORT path.)"
                    [amount dptf-id pool-id (UC_ShortAccount new-beneficiary)
                     (UC_ShortAccount current-beneficiary) (UC_ShortAccount owner)]
                )
            )
        )
    )
    (defun AQP-STAKE|C_ReassignCollectableStakeBeneficiary:string
        (
            patron:string
            owner:string
            pool-id:string
            collectable-id:string
            son:bool
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        )
        (with-capability
            (AQP|C>REASSIGN-COLLECTABLE-BENEFICIARY
                patron owner pool-id collectable-id son nonce current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-STAKE::C_ReassignCollectableStakeBeneficiary
                        patron owner pool-id collectable-id son nonce current-beneficiary new-beneficiary
                    )
                )
                (format "Nonce {} of {} in pool {} now earns for {} instead of {}; owner {} keeps the position. (SHORT path.)"
                    [nonce collectable-id pool-id (UC_ShortAccount new-beneficiary)
                     (UC_ShortAccount current-beneficiary) (UC_ShortAccount owner)]
                )
            )
        )
    )
    (defun AQP-STAKE|C_StakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
        (with-capability (AQP|C>STAKE-TRUE-FUNGIBLE patron pool-id executor executee dptf-id amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-STAKE::C_StakeTrueFungible patron executor executee pool-id dptf-id amount)
                )
                    (ref-DSA::UEV_PoolAdmission pool-id)
                (UC_FormatStakeTrueFungibleResult pool-id executor executee dptf-id amount)
            )
        )
    )
    (defun AQP-STAKE|C_UnstakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
        (with-capability (AQP|C>UNSTAKE-TRUE-FUNGIBLE patron pool-id executor executee dptf-id amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-STAKE::C_UnstakeTrueFungible patron executor executee pool-id dptf-id amount)
                )
                (UC_FormatUnstakeTrueFungibleResult pool-id executor executee dptf-id amount)
            )
        )
    )
    (defun AQP-STAKE|C_StakeOrtoFungible:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (nonce-count:integer (length nonces))
                (nonce-amounts:[decimal] (ref-DPOF::UR_NoncesSupplies dpof-id nonces))
            )
            (with-capability (AQP|C>STAKE-ORTO-FUNGIBLE patron pool-id executor executee dpof-id nonces nonce-amounts)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-STAKE::C_StakeOrtoFungible
                            patron executor executee pool-id dpof-id nonces nonce-amounts
                        )
                    )
                    (ref-DSA::UEV_PoolAdmission pool-id)
                    (UC_FormatStakeOrtoFungibleResult pool-id executor executee dpof-id nonce-count)
                )
            )
        )
    )
    (defun AQP-STAKE|C_UnstakeOrtoFungible:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (nonce-count:integer (length nonces))
                (nonce-amounts:[decimal] (ref-DPOF::UR_NoncesSupplies dpof-id nonces))
            )
            (with-capability (AQP|C>UNSTAKE-ORTO-FUNGIBLE patron pool-id executor executee dpof-id nonces nonce-amounts)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-STAKE::C_UnstakeOrtoFungible
                            patron executor executee pool-id dpof-id nonces nonce-amounts
                        )
                    )
                    (UC_FormatUnstakeOrtoFungibleResult pool-id executor dpof-id nonce-count)
                )
            )
        )
    )
    (defun AQP-STAKE|C_StakeSemiFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
        (let
            (
                (nonce-count:integer (length nonces))
            )
            (with-capability
                (AQP|C>STAKE-SEMI-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-STAKE::C_StakeSemiFungibleCollectable
                            patron executor executee pool-id collectable-id nonces nonce-amounts
                        )
                    )
                    (ref-DSA::UEV_PoolAdmission pool-id)
                    (UC_FormatStakeCollectableResult
                        pool-id executor executee collectable-id true nonce-count
                    )
                )
            )
        )
    )
    (defun AQP-STAKE|C_UnstakeSemiFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
        (let
            (
                (nonce-count:integer (length nonces))
            )
            (with-capability
                (AQP|C>UNSTAKE-SEMI-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-STAKE::C_UnstakeSemiFungibleCollectable
                            patron executor executee pool-id collectable-id nonces nonce-amounts
                        )
                    )
                    (UC_FormatUnstakeCollectableResult
                        pool-id executor collectable-id true nonce-count
                    )
                )
            )
        )
    )
    (defun AQP-STAKE|C_StakeNonFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
        )
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (nonce-count:integer (length nonces))
                (nonce-amounts:[integer]
                    (ref-DPDC::UR_AccountNoncesSupplies executor collectable-id false nonces))
            )
            (with-capability
                (AQP|C>STAKE-NON-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-STAKE::C_StakeNonFungibleCollectable
                            patron executor executee pool-id collectable-id nonces nonce-amounts
                        )
                    )
                    (ref-DSA::UEV_PoolAdmission pool-id)
                    (UC_FormatStakeCollectableResult
                        pool-id executor executee collectable-id false nonce-count
                    )
                )
            )
        )
    )
    (defun AQP-STAKE|C_UnstakeNonFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
        (let
            (
                (nonce-count:integer (length nonces))
            )
            (with-capability
                (AQP|C>UNSTAKE-NON-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-STAKE::C_UnstakeNonFungibleCollectable
                            patron executor executee pool-id collectable-id nonces nonce-amounts
                        )
                    )
                    (UC_FormatUnstakeCollectableResult
                        pool-id executor collectable-id false nonce-count
                    )
                )
            )
        )
    )
    (defun AQP-POOL|CC_ReassignCollectableStakeBeneficiary:string
        (
            patron:string
            owner:string
            pool-id:string
            collectable-id:string
            son:bool
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        )
        (with-capability
            (AQP|C>REASSIGN-COLLECTABLE-BENEFICIARY
                patron owner pool-id collectable-id son nonce current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_ReassignCollectableStakeBeneficiary
                        patron owner pool-id collectable-id son nonce current-beneficiary new-beneficiary
                    )
                )
                (format "Nonce {} of {} in pool {} now earns for {} instead of {}; owner {} and the position are unchanged."
                    [nonce collectable-id pool-id (UC_ShortAccount new-beneficiary)
                     (UC_ShortAccount current-beneficiary) (UC_ShortAccount owner)]
                )
            )
        )
    )
    (defun AQP-POOL|CC_ReassignTrueFungibleStakeBeneficiary:string
        (
            patron:string
            owner:string
            pool-id:string
            dptf-id:string
            amount:decimal
            current-beneficiary:string
            new-beneficiary:string
        )
        (with-capability
            (AQP|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY
                patron owner pool-id dptf-id amount current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_ReassignTrueFungibleStakeBeneficiary
                        patron owner pool-id dptf-id amount current-beneficiary new-beneficiary
                    )
                )
                (format "{} of {} in pool {} now earns for {} instead of {}; owner {} and the position are unchanged."
                    [amount dptf-id pool-id (UC_ShortAccount new-beneficiary)
                     (UC_ShortAccount current-beneficiary) (UC_ShortAccount owner)]
                )
            )
        )
    )
    (defun AQP-POOL|CC_StakeOrtoFungible:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (nonce-count:integer (length nonces))
                (nonce-amounts:[decimal] (ref-DPOF::UR_NoncesSupplies dpof-id nonces))
            )
            (with-capability (AQP|C>STAKE-ORTO-FUNGIBLE patron pool-id executor executee dpof-id nonces nonce-amounts)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_OrtoFungibleStakeFlow
                            patron executor executee pool-id dpof-id nonces nonce-amounts true
                        )
                    )
                    (ref-DSA::UEV_PoolAdmission pool-id)
                    (UC_FormatStakeOrtoFungibleResult pool-id executor executee dpof-id nonce-count)
                )
            )
        )
    )
    (defun AQP-POOL|CC_UnstakeOrtoFungible:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (nonce-count:integer (length nonces))
                (nonce-amounts:[decimal] (ref-DPOF::UR_NoncesSupplies dpof-id nonces))
            )
            (with-capability (AQP|C>UNSTAKE-ORTO-FUNGIBLE patron pool-id executor executee dpof-id nonces nonce-amounts)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_OrtoFungibleStakeFlow
                            patron executor executee pool-id dpof-id nonces nonce-amounts false
                        )
                    )
                    (UC_FormatUnstakeOrtoFungibleResult pool-id executor dpof-id nonce-count)
                )
            )
        )
    )
    (defun AQP-POOL|CC_StakeSemiFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
        (let
            (
                (nonce-count:integer (length nonces))
            )
            (with-capability
                (AQP|C>STAKE-SEMI-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_CollectableStakeFlow
                            patron executor executee pool-id collectable-id true nonces nonce-amounts true
                        )
                    )
                    (ref-DSA::UEV_PoolAdmission pool-id)
                    (UC_FormatStakeCollectableResult
                        pool-id executor executee collectable-id true nonce-count
                    )
                )
            )
        )
    )
    (defun AQP-POOL|CC_UnstakeSemiFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
        (let
            (
                (nonce-count:integer (length nonces))
            )
            (with-capability
                (AQP|C>UNSTAKE-SEMI-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_CollectableStakeFlow
                            patron executor executee pool-id collectable-id true nonces nonce-amounts false
                        )
                    )
                    (UC_FormatUnstakeCollectableResult pool-id executor collectable-id true nonce-count)
                )
            )
        )
    )
    (defun AQP-POOL|CC_StakeNonFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
        )
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (nonce-count:integer (length nonces))
                (nonce-amounts:[integer] (ref-DPDC::UR_AccountNoncesSupplies executor collectable-id false nonces))
            )
            (with-capability
                (AQP|C>STAKE-NON-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_CollectableStakeFlow
                            patron executor executee pool-id collectable-id false nonces nonce-amounts true
                        )
                    )
                    (ref-DSA::UEV_PoolAdmission pool-id)
                    (UC_FormatStakeCollectableResult
                        pool-id executor executee collectable-id false nonce-count
                    )
                )
            )
        )
    )
    (defun AQP-POOL|CC_UnstakeNonFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
        (let
            (
                (nonce-count:integer (length nonces))
            )
            (with-capability
                (AQP|C>UNSTAKE-NON-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_CollectableStakeFlow
                            patron executor executee pool-id collectable-id false nonces nonce-amounts false
                        )
                    )
                    (UC_FormatUnstakeCollectableResult pool-id executor collectable-id false nonce-count)
                )
            )
        )
    )
    (defun AQP-POOL|C_AbortVacate:string
        (patron:string executor:string pool-id:string)
        (with-capability (AQP|C>ABORT-VACATE patron pool-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VCT::C_AbortVacate patron executor pool-id)
                )
                (format "Successfully aborted vacate-in-progress on Pool {} (stake remains disabled)."
                    [pool-id]
                )
            )
        )
    )
    (defun AQP-POOL|A_FinalizeVacate:string
        (pool-id:string)
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-VCT::C_FinalizeVacate gasless gasless pool-id))
                (format "Successfully finalized vacate on Pool {} — scores nuked. Stake stays DISABLED until the owner re-enables it. [gasless admin]"
                    [pool-id])
            )
        )
    )
    (defun AQP-POOL|CC_FullVacate:string
        (patron:string executor:string pool-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::CC_FullVacate patron executor pool-id))
                (format "Successfully full-vacated Pool {} (all asset types)." [pool-id])
            )
        )
    )
    (defun AQP-POOL|CCp_BatchVacateTrueFungible:string
        (patron:string pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VCT::CCp_BatchVacateTrueFungible pool-id dptf-id owner-ids beneficiary-ids amounts))
                (format "Batch-vacated {} TF leg(s) on Pool {} (asset {})." [(length owner-ids) pool-id dptf-id])
            )
        )
    )
    (defun AQP-POOL|AAp_BatchDrainTrueFungible:string
        (pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal])
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-VCT::CCp_BatchDrainTrueFungible pool-id dptf-id owner-ids beneficiary-ids amounts))
                (format "Fast-drained {} TF leg(s) on Pool {} (asset {}) — scores untouched, awaiting finalize. [gasless admin]"
                    [(length owner-ids) pool-id dptf-id])
            )
        )
    )
    (defun AQP-POOL|AAp_BatchDrainOrtoFungible:string
        (pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]])
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-VCT::CCp_BatchDrainOrtoFungible gasless pool-id dpof-id owner-ids beneficiary-ids nonces-array))
                (format "Fast-drained {} OF leg(s) on Pool {} (asset {}) — scores untouched, awaiting finalize. [gasless admin]"
                    [(length owner-ids) pool-id dpof-id])
            )
        )
    )
    (defun AQP-POOL|AAp_BatchDrainCollectable:string
        (pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]])
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-VCT::CCp_BatchDrainCollectable pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array))
                (format "Fast-drained {} collectable leg(s) on Pool {} (asset {}) — scores untouched, awaiting finalize. [gasless admin]"
                    [(length owner-ids) pool-id collectable-id])
            )
        )
    )
    (defun AQP-POOL|CCp_BatchVacateOrtoFungible:string
        (patron:string pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VCT::CCp_BatchVacateOrtoFungible patron pool-id dpof-id owner-ids beneficiary-ids nonces-array))
                (format "Batch-vacated {} OF leg(s) on Pool {} (asset {})." [(length owner-ids) pool-id dpof-id])
            )
        )
    )
    (defun AQP-POOL|CCp_BatchVacateCollectables:string
        (patron:string pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VCT::CCp_BatchVacateCollectables pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array))
                (format "Batch-vacated {} collectable leg(s) on Pool {} (asset {}, son {})."
                    [(length owner-ids) pool-id collectable-id son])
            )
        )
    )
    (defun AQP-POOL|CC_UpdateScoreMultipliers:string
        (patron:string executor:string score-id:string
         mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        (with-capability
            (AQP|C>UPDATE-SCORE-MULTIPLIERS patron executor score-id mx-frozen mx-sleeping mx-hibernated)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::CC_UpdateScoreMultipliers patron executor score-id mx-frozen mx-sleeping mx-hibernated)
                )
                (format "Score {} now frozen x{} (flat, a freeze is permanent), sleeping UP TO x{} (reached only at the full 25-year lock), hibernating x{} (flat, it asks no commitment)."
                    [score-id mx-frozen mx-sleeping mx-hibernated]
                )
            )
        )
    )
    (defun AQP-POOL|C_BeginScoreRevoke:string
        (patron:string executor:string pool-id:string score-id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
            )
            (with-capability (AQP|C>BEGIN-SCORE-REVOKE patron executor pool-id score-id
                                (ref-AQP::URC_ScoreSlotIndexForScore pool-id score-id))
                (do
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-AQP::C_BeginScoreRevoke patron executor pool-id score-id)
                    )
                    (format "Score {} unslotted from pool {}. Pool is FROZEN: drain its holders, finalize, then clear."
                        [score-id pool-id]
                    )
                )
            )
        )
    )
    (defun AQP-POOL|Cp_DrainScoreSlice:string
        (patron:string pool-id:string score-id:string accounts:[string])
        (with-capability (AQP|C>DRAIN-SCORE-SLICE patron pool-id score-id accounts)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::Cp_DrainScoreSlice patron pool-id score-id accounts)
                )
                (format "Retired {} holder(s) of score {} in pool {}. Drain is complete when URHC_AQP|ScoreDrainOutstanding returns []."
                    [(length accounts) score-id pool-id]
                )
            )
        )
    )
    (defun AQP-POOL|CC_FinalizeScoreRevoke:string
        (patron:string executor:string pool-id:string score-id:string)
        (with-capability (AQP|C>FINALIZE-SCORE-REVOKE patron executor pool-id score-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::CC_FinalizeScoreRevoke patron executor pool-id score-id)
                )
                (format "Score {} fully retired from pool {}." [score-id pool-id])
            )
        )
    )
    (defun AQP-FVT|CC_ClearPoolSweep:string
        (patron:string pool-id:string)
        (with-capability (FVT|C>CLEAR-POOL-SWEEP patron pool-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_ClearPoolSweep patron pool-id)
                )
                (format "Pool {} released: no outstanding re-rate or drain work remains." [pool-id])
            )
        )
    )
    (defun AQP-POOL|CCp_BackfillScoreSlice:string
        (patron:string pool-id:string score-id:string beneficiaries:[string])
        (with-capability (AQP|C>BACKFILL-SCORE-SLICE patron pool-id score-id beneficiaries)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::CCp_BackfillScoreSlice patron pool-id score-id beneficiaries)
                )
                (format "Re-rated {} holder(s) of score {} in pool {}. The sweep is complete when URHC_AQP|ScoreBackfillOutstanding returns []."
                    [(length beneficiaries) score-id pool-id]
                )
            )
        )
    )
    (defun AQP-POOL|C_SyncTrueFungibleAnchors:string
        (patron:string executee:string dptf-id:string)
        (with-capability (AQP|C>SYNC-TF-ANCHORS patron executee dptf-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::C_SyncTrueFungibleAnchors patron executee dptf-id)
                )
                (format "Successfully synced TrueFungible anchors for beneficiary {} on {}."
                    [(UC_ShortAccount executee) dptf-id]
                )
            )
        )
    )
    (defun AQP-POOL|CC_SyncSemiFungibleAnchors:string
        (patron:string executee:string dpsf-id:string)
        (with-capability (AQP|C>SYNC-SEMI-FUNGIBLE-ANCHORS patron executee dpsf-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::CC_SyncCollectableAnchors patron executee dpsf-id true)
                )
                (format "Successfully synced SemiFungible anchors for beneficiary {} on {}."
                    [(UC_ShortAccount executee) dpsf-id]
                )
            )
        )
    )
    (defun AQP-POOL|CC_SyncNonFungibleAnchors:string
        (patron:string executee:string dpnf-id:string)
        (with-capability (AQP|C>SYNC-NON-FUNGIBLE-ANCHORS patron executee dpnf-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::CC_SyncCollectableAnchors patron executee dpnf-id false)
                )
                (format "Successfully synced NonFungible anchors for beneficiary {} on {}."
                    [(UC_ShortAccount executee) dpnf-id]
                )
            )
        )
    )
    (defun AQP-FVT|C_Issue:string
        (patron:string executor:string fvt-name:string fvt-class:integer common-denominator:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-FVT::C_Issue patron executor fvt-name fvt-class common-denominator)
                    )
                    (out:[string] (at "output" ico))
                    (fvt-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully issued FVT {} (class {})." [fvt-id fvt-class])
            )
        )
    )
    (defun AQP-FVT|C_IssueMultipletFamily:string
        (
            patron:string
            executor:string
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
        )
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-FVT::C_IssueMultipletFamily
                            patron executor token-0-id token-1-id token-2-id ats-0-1-id ats-1-2-id
                        )
                    )
                    (out:[string] (at "output" ico))
                    (family-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully issued MultipletFamily {}." [family-id])
            )
        )
    )
    (defun AQP-FVT|C_AddScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_AddScoreEntity patron executor fvt-id score-entity-type score-entity-id)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully added score-entity type {} id {} to FVT {}."
                    [score-entity-type score-entity-id fvt-id]
                )
            )
        )
    )
    (defun AQP-FVT|C_AddRewardLink:string
        (patron:string executor:string fvt-id:string reward-dptf-ids:[string] segmentation:bool multiplet-family-id:string dominance-split:bool)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_AddRewardLink patron executor fvt-id reward-dptf-ids segmentation multiplet-family-id dominance-split)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (if dominance-split
                    (format "Successfully added DOMINANCE-SPLIT reward lane {} on FVT {} (below={} above={})."
                        [(at 0 reward-dptf-ids) fvt-id (at 1 reward-dptf-ids) (at 2 reward-dptf-ids)])
                    (format "Successfully added reward link {} on FVT {} (family={})."
                        [(at 0 reward-dptf-ids) fvt-id multiplet-family-id])
                )
            )
        )
    )
    (defun AQP-FVT|C_ToggleScoreEntityLink:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string enabled:bool)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_ToggleScoreEntityLink patron executor fvt-id score-entity-type score-entity-id enabled)
                )
                (format "Successfully toggled score-entity type {} id {} on FVT {} to enabled={}."
                    [score-entity-type score-entity-id fvt-id enabled]
                )
            )
        )
    )
    (defun AQP-FVT|C_ToggleRewardLink:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string enabled:bool)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_ToggleRewardLink patron executor fvt-id reward-dptf-id enabled)
                )
                (format "Successfully toggled reward link {} on FVT {} to enabled={}." [reward-dptf-id fvt-id enabled])
            )
        )
    )
    (defun AQP-FVT|C_SetMinInjectAmount:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_SetMinInjectAmount patron executor fvt-id reward-dptf-id min-inject-amount)
                )
                (format "Successfully set minimum injection on lane {} of FVT {} to {}." [reward-dptf-id fvt-id min-inject-amount])
            )
        )
    )
    (defun AQP-FVT|C_SetQualitySplit:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_SetQualitySplit patron executor fvt-id reward-dptf-id mode bronze-split silver-split gold-split)
                )
                (format "Successfully set quality split mode={} on reward {} of FVT {}." [mode reward-dptf-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_Control:string
        (patron:string executor:string fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_Control patron executor fvt-id new-can-upgrade new-can-change-owner)
                )
                (format "Successfully updated control flags for FVT {}." [fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_RotateOwnership:string
        (patron:string executor:string executee:string fvt-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_RotateOwnership patron executor executee fvt-id)
                )
                (format "Successfully rotated ownership for FVT {} to {}." [fvt-id (ref-I|OURONET::OI|UC_ShortAccount executee)])
            )
        )
    )
    (defun AQP-FVT|C_SetCommonDenominator:string
        (patron:string executor:string fvt-id:string common-denominator:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_SetCommonDenominator patron executor fvt-id common-denominator)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully set common-denominator on FVT {} to {}." [fvt-id common-denominator])
            )
        )
    )
    (defun AQP-FVT|C_SetMosaic:string
        (patron:string executor:string fvt-id:string mosaic:bool)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_SetMosaic patron executor fvt-id mosaic)
                )
                (format "Successfully set mosaic on FVT {} to {}." [fvt-id mosaic])
            )
        )
    )
    (defun AQP-FVT|C_SetSplitMode:string
        (patron:string executor:string fvt-id:string split-mode:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_SetSplitMode patron executor fvt-id split-mode)
                )
                (format "Successfully set reward-split mode on farm {} to {}." [fvt-id split-mode])
            )
        )
    )
    (defun AQP-FVT|C_IssueGenericEarningVault:string
        (patron:string executor:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
        (with-capability (P|TS)
            (let*
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (score-name:string (concat [vault-name "Score"]))
                    (pool-name:string (concat [vault-name "Pool"]))
                    (fvt-name:string (concat [vault-name "Vault"]))
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (pool-id:string (ref-U|DALOS::UDC_Makeid pool-name))
                    (fvt-id:string (ref-U|DALOS::UDC_Makeid fvt-name))
                    (stake-asset-owner:string
                        (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset GV|POOL_CLASS_TF stake-dptf-id))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (ref-SCR::C_IssueTrueFungibleScore
                                patron executor score-name GV|PRECISION GV|MX_FROZEN)
                            (ref-AQP::C_Issue patron stake-asset-owner pool-name stake-dptf-id GV|POOL_CLASS_TF)
                            (ref-AQP::C_AddScore patron stake-asset-owner pool-id score-id)
                            (ref-FVT::C_Issue
                                patron executor fvt-name GV|FVT_CLASS_VAULT GV|COMMON_BAR)
                            (ref-FVT::C_AddScoreEntity
                                patron executor fvt-id GV|SCORE_ENTITY_SCORE score-id)
                            (ref-FVT::C_AddRewardLink
                                patron executor fvt-id [reward-dptf-id] false GV|COMMON_BAR false)
                        ]
                        []
                    )
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format
                    "Successfully issued Generic Earning Vault {}: stake {} earn {}. score={} pool={} fvt={}."
                    [vault-name stake-dptf-id reward-dptf-id score-id pool-id fvt-id]
                )
            )
        )
    )
    (defun AQP-FVT|CC_InjectStream:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_InjectStream patron executor fvt-id reward-dptf-id amount duration)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully streamed {} {} into FVT {} over {}s." [amount reward-dptf-id fvt-id duration])
            )
        )
    )
    (defun AQP-FVT|CC_InjectCurrent:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::XB_FvtInject patron executor fvt-id reward-dptf-id amount)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format
                    "Successfully injected {} {} into FVT {} on the CURRENT divisor."
                    [amount reward-dptf-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|CC_Inject:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_Inject patron executor fvt-id reward-dptf-id amount)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully FRESH-injected {} {} into FVT {}." [amount reward-dptf-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|CCp_FvtFixSlice:string
        (patron:string fvt-id:string reward-dptf-id:string users:[string])
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (let
                    (
                        (r:string (ref-FVT::CCp_FvtFixSlice patron fvt-id reward-dptf-id users))
                    )
                    (ref-TS01-A::XB_DynamicFuelSTOA)
                    r
                )
            )
        )
    )
    (defun AQP-FVT|CCp_InjectFixChunk:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (let
                    (
                        (r:string (ref-FVT::CCp_InjectFixChunk patron fvt-id reward-dptf-id chunk))
                    )
                    (ref-TS01-A::XB_DynamicFuelSTOA)
                    r
                )
            )
        )
    )
    (defun AQP-FVT|CC_InjectFinalize:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_InjectFinalize patron executor fvt-id reward-dptf-id amount)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully FRESH-injected {} {} into FVT {} (paginated)." [amount reward-dptf-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|CCp_UnstaleAll:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (let
                    (
                        (r:string (ref-FVT::CCp_UnstaleAll patron fvt-id reward-dptf-id chunk))
                    )
                    (ref-TS01-A::XB_DynamicFuelSTOA)
                    r
                )
            )
        )
    )
    (defun MTX-AQP|2|CC_Inject:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-MTX-AQP:module{AqpMtxV2} MTX-AQP)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (let
                    (
                        (r:string (ref-MTX-AQP::C_2|Inject patron executor fvt-id reward-dptf-id amount))
                    )
                    (ref-TS01-A::XB_DynamicFuelSTOA)
                    r
                )
            )
        )
    )
    (defun MTX-AQP|2|CC_SweepRevokeAnchor:string
        (patron:string executor:string anchor-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-MTX-AQP:module{AqpMtxV2} MTX-AQP)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (let
                    (
                        (r:string (ref-MTX-AQP::C_2|SweepRevokeAnchor patron executor anchor-id))
                    )
                    (ref-TS01-A::XB_DynamicFuelSTOA)
                    r
                )
            )
        )
    )
    (defun AQP-FVT|CC_SweepRevokeAnchor:string
        (patron:string executor:string anchor-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                )
                (let
                    (
                        (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                    )
                    (let
                        (
                            (scores:integer (length (ref-ANK::UR_BC|ScoreLinks boost-class-id)))
                        )
                        (ref-FVT::CC_SweepRevokeAnchor patron executor anchor-id)
                        (ref-TS01-A::XB_DynamicFuelSTOA)
                        (format "Sweep-retired anchor {} (BoostClass {}): recomputed holders across {} employing score(s)."
                            [anchor-id boost-class-id scores])
                    )
                )
            )
        )
    )
    (defun AQP-FVT|CC_SweepBegin:string
        (patron:string executor:string anchor-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                )
                (let
                    (
                        (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                    )
                    (let
                        (
                            (scores:integer (length (ref-ANK::UR_BC|ScoreLinks boost-class-id)))
                        )
                        (let
                            (
                                (total:integer (ref-FVT::CC_SweepBegin patron executor anchor-id))
                            )
                            (ref-TS01-A::XB_DynamicFuelSTOA)
                            (format "Sweep begun for anchor {} (BoostClass {}): swept-revoked; {} holder(s) to recompute across {} score(s) — page via CCp_SweepRecomputeChunk."
                                [anchor-id boost-class-id total scores])
                        )
                    )
                )
            )
        )
    )
    (defun AQP-FVT|CCp_SweepRecomputeChunk:string
        (patron:string anchor-id:string chunk:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (let
                    (
                        (r:string (ref-FVT::CCp_SweepRecomputeChunk patron anchor-id chunk))
                    )
                    (ref-TS01-A::XB_DynamicFuelSTOA)
                    r
                )
            )
        )
    )
    (defun AQP-FVT|CC_UnstaleMyScores:string
        (patron:string executor:string fvt-ids:[string])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_UnstaleMyScores patron executor fvt-ids)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Refreshed your stale scores across {} FVT(s)." [(length fvt-ids)])
            )
        )
    )
    (defun AQP-FVT|CC_Collect:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (bal-before:decimal (ref-DPTF::UR_AccountSupply reward-dptf-id executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_Collect patron executor fvt-id score-entity-type score-entity-id reward-dptf-id)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (let
                    (
                        (bal-after:decimal (ref-DPTF::UR_AccountSupply reward-dptf-id executor))
                        (payout:decimal (- bal-after bal-before))
                    )
                    (format "Successfully collected {} {} rewards from FVT {} for score-entity type {} id {}."
                        [payout reward-dptf-id fvt-id score-entity-type score-entity-id]
                    )
                )
            )
        )
    )
    (defun AQP-EVCT|CCp_EvictMultiRewards:string
        (patron:string executor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-EVCT::CCp_EvictMultiRewards patron executor fvt-id beneficiaries
                        score-entity-types score-entity-ids reward-dptf-ids))
                (format "Evicted {} reward leg(s) on FVT {} to their beneficiaries."
                    [(length beneficiaries) fvt-id])
            )
        )
    )
    (defun AQP-EVCT|AAp_EvictMultiRewards:string
        (executor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-EVCT::CCp_EvictMultiRewards gasless executor fvt-id beneficiaries
                        score-entity-types score-entity-ids reward-dptf-ids))
                (format "Evicted {} reward leg(s) on FVT {} to their beneficiaries. [gasless admin]"
                    [(length beneficiaries) fvt-id])
            )
        )
    )
    (defun AQP-EVCT|CC_EvictSingleReward:string
        (patron:string executor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-EVCT::CC_EvictSingleReward patron executor fvt-id beneficiary
                        score-entity-type score-entity-id reward-dptf-id))
                (format "Evicted {} on FVT {} to {}." [reward-dptf-id fvt-id beneficiary])
            )
        )
    )
    (defun AQP-EVCT|AA_EvictSingleReward:string
        (executor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-EVCT::CC_EvictSingleReward gasless executor fvt-id beneficiary
                        score-entity-type score-entity-id reward-dptf-id))
                (format "Evicted {} on FVT {} to {}. [gasless admin]"
                    [reward-dptf-id fvt-id beneficiary])
            )
        )
    )
    (defun AQP-EVCT|CC_FullEvictRewards:string (patron:string executor:string fvt-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-EVCT::CC_FullEvictRewards patron executor fvt-id))
                (format "Evicted every outstanding reward leg on FVT {} to its beneficiaries." [fvt-id])
            )
        )
    )
    (defun AQP-EVCT|AA_FullEvictRewards:string (executor:string fvt-id:string)
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-EVCT::CC_FullEvictRewards gasless executor fvt-id))
                (format "Evicted every outstanding reward leg on FVT {} to its beneficiaries. [gasless admin]"
                    [fvt-id])
            )
        )
    )
    (defun AQP-DSA|CC_OpenAgency:string
        (patron:string executor:string fvt-id:string pool-id:string score-entity-id:string fee-per-mille:integer
         collectable-id:string stake-nonces:[integer] stake-amounts:[integer])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DSA::C_AdmitAgency patron executor fvt-id score-entity-id fee-per-mille))
                (ref-DSA::UEV_DelegationPoolStamped pool-id fvt-id)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_CollectableStakeFlow
                        patron executor executor pool-id collectable-id true
                        stake-nonces stake-amounts true))
                (ref-DSA::UEV_OpenGate fvt-id score-entity-id)
                (format "Agency opened on FVT {} for score-entity {} (fee {} per-mille)." [fvt-id score-entity-id fee-per-mille])
            )
        )
    )
    (defun AQP-DSA|CC_IssueAgency:string
        (patron:string executor:string fvt-id:string agency-name:string fee-per-mille:integer
         stake-nonces:[integer] stake-amounts:[integer])
        (with-capability (P|TS)
            (let*
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (model-id:string (ref-DSA::UR_DSA-TMP|ModelId fvt-id))
                    (collectable-id:string (ref-SCR::URC_ModelCollectableId model-id))
                    (aqp-class:integer (ref-SCR::URC_ModelScoreClass model-id))
                    (pool-name:string (+ agency-name "Pool"))
                    (pool-id:string (ref-U|DALOS::UDC_Makeid pool-name))
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (enforce (not (ref-DSA::URC_DsaOperatorHasAgency fvt-id executor))
                    "This account already has an agency on this vault. Reopen it instead of opening a second.")
                (ref-AQP::XE_IssueDelegationPool executor pool-id collectable-id aqp-class fvt-id
                    (ref-DSA::URC_DsaOpenGate fvt-id))
                (let*
                    (
                        (member-ids:[string] (ref-SCR::URC_ModelMemberScoreIds model-id agency-name))
                        (entity-id:string (ref-SCR::URC_ModelEntityId model-id agency-name))
                    )
                    (AQP-SCR|C_IssueScoreFromModel patron executor model-id agency-name)
                    (map (lambda (sid:string) (AQP-POOL|C_AddScore patron executor pool-id sid))
                         member-ids)
                    (AQP-DSA|CC_OpenAgency patron executor fvt-id pool-id entity-id
                        fee-per-mille collectable-id stake-nonces stake-amounts)
                    (format "Agency {} issued on FVT {}: pool {}, score entity {}, fee {} per-mille."
                        [agency-name fvt-id pool-id entity-id fee-per-mille])
                )
            )
        )
    )
    (defun AQP-DSA|C_CloseAgency:string
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DSA::C_CloseAgency patron executor fvt-id score-entity-id))
                (format "Agency {} on FVT {} is closed. Your collateral is unlocked -- unstake it normally."
                    [score-entity-id fvt-id])
            )
        )
    )
    (defun AQP-DSA|CC_ReopenAgency:string
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer
         display-name:string stake-nonces:[integer] stake-amounts:[integer])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                    (pool-id:string (ref-DSA::UR_DSA-OPA|PoolId fvt-id executor))
                    (collectable-id:string (ref-AQP::UR_AQP|PoolAssetId pool-id))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DSA::C_ReopenAgency patron executor fvt-id score-entity-id
                        fee-per-mille display-name))
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_CollectableStakeFlow
                        patron executor executor pool-id collectable-id true
                        stake-nonces stake-amounts true))
                (ref-DSA::UEV_OpenGate fvt-id score-entity-id)
                (format "Agency {} reopened on FVT {} (fee {} per-mille)." [score-entity-id fvt-id fee-per-mille])
            )
        )
    )
    (defun AQP-DSA|C_RecomputeCapture:string
        (patron:string fvt-id:string score-entity-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_RecomputeCapture patron fvt-id score-entity-id)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Capture recomputed for agency {} on FVT {}." [score-entity-id fvt-id])
            )
        )
    )
)


;; --- tables for 04_TS02-C3.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

