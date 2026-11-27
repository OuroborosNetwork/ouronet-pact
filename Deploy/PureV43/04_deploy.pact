;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 4 of 5   ·   ouronet-ns   ·   CHAIN 0 ONLY
;; This is STEP 4 of 5 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-3 must have run first, including the init steps between deploys.
;; 3 source file(s), 137,271 gas measured in the REPL gas model, 316,063 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact
;;   2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact
;;
;; TOTAL: 0 interface(s), 3 module(s), 8 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact
;;      module     AQP-DSA
;;      table      P|T
;;      table      P|MT
;;      table      DSA|T|Template
;;      table      DSA|T|Agency
;;      table      DSA|T|OracleAuth
;;      table      DSA|T|OperatorAgency
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact
;;      module     AQP-EVCT
;;      table      P|T
;;      table      P|MT
;;   -- 2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact
;;      module     AQP-BOOT
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact ==============
;; Deploy: load THIS file — interface + module ship together (model: 07_MTX-AQP.pact).
;; DSA — Delegated Staking Agencies. A delegated node-staking layer on the FVT two-tier farm settle:
;;   an agency = one FVT member (a triplet for Custodians); delegators stake into it; the operator runs
;;   nodes to CAPTURE reward units and takes a fee. Depends on AQP-FVT (deploys first; DSA writes the
;;   member's delegation/capture fields via FVT XE_ and reads its own at inject). First client: Custodians.
;; Spec: Audit/DSA-DELEGATED-STAKING-DESIGN.md (v1 LOCKED). Built in phases: data model + vault define +
;;   agency open (Phase 2); capture recompute + delegated oracle (Phase 3); royalty disposal + collect (later).
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; DsaV8: already deployed and unchanged -- see LIVE_INTERFACES

;;
(module AQP-DSA GOV
    @doc "Delegated Staking Agencies — a delegation layer over AQP-FVT's two-tier farm \
        \ settle. An agency is one FVT member (a triplet for Custodians): delegators stake \
        \ into it, an operator runs nodes to capture reward units and takes a per-mille fee. \
        \ Provides C_DefineDelegationVault, C_AdmitAgency, C_RecomputeCapture, oracle \
        \ auth/write, and royalty withdraw/burn/fuel/fee ops; it writes the member's \
        \ delegation/capture fields through FVT XE_ and reads them at inject. First client: \
        \ Custodians."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements DsaV8)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DSA                                (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|DSA_ADMIN)))
    (defcap GOV|DSA_ADMIN ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    (defconst P|I                                       (P|Info))
    ;;{P2}  schemas
    ;;{P3}  tables
    ;;
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    ;;{P4}  capabilities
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
    ;;{P5}  functions
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        ;;DEFAULT ADDED 2026-09-14 (owner ruling). This was a bare `read`, which RAISES
        ;;`No value found in table <M>_P|MT for key: InterModulePolicies` when the row does not
        ;;exist -- i.e. before ANY module has registered. P|UEV_IMC is built on this, so in that
        ;;window the inter-module gate answered with a raw table error naming a row key instead of
        ;;refusing cleanly. Surfaced by the X-01 repair, which removed the harness registration
        ;;that had been creating the row as a side effect.
        ;;
        ;;The default is the module's OWN SECURE capability guard, which is exactly what
        ;;P|A_AddIMP already seeds the row with. So reader and writer now agree on what an
        ;;unregistered policy list contains, and the gate's answer is the same before and after
        ;;the first registration: satisfiable only from inside this module.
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
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DSA_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    ;;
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|DSA_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    ;;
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
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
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
            ;; DSA calls AQP-FVT's XE_ building blocks (SetMemberCapture / SetMemberDelegation / SetFvtOracleOn,
            ;; all P|UEV_IMC-gated) — register DSA as an allowed IMC caller of AQP-FVT. (SCORE/POOL calls for
            ;; agency-open are added here when that path is built.)
            (ref-P|FVT::P|A_AddIMP mg)
            ;; #75 B': DSA's capture/oracle/royalty XE_ building blocks moved to the RPS reward engine — register on RPS IMP.
            (ref-P|RPS::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    ;; Operator fee bounds (flat, per-mille): 0.1%..50%.
    ;;
    ;; THE FLOOR WAS 10 (1%) UNTIL 2026-11-22 AND IS NOW 1 (0.1%), owner ruling. The ceiling is
    ;; a protection -- a delegator cannot be charged more than half -- but the floor protected
    ;; nobody. An operator willing to run nodes for a tenth of a percent is competing on price,
    ;; which is the behaviour a delegated-staking market wants, and 10 simply forbade the most
    ;; competitive offers. ZERO is still refused: a free agency is indistinguishable from a
    ;; misconfigured one, and the row default below is DSA_FEE_MIN, so zero as a floor would
    ;; make "never set" and "set to free" the same value.
    (defconst DSA_FEE_MIN:integer 1)
    (defconst DSA_FEE_MAX:integer 500)
    ;; Full-uptime promile (the oracle scale; capture-weight = capture-units × uptime / DSA_UPTIME_FULL).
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
    (defconst DSA_UPTIME_MIN:integer 0)
    ;;{3.2}  schemas
    ;;
    ;;{3.3}  tables
    (deftable DSA|T|Template:{AcquisitionSchemasV8.DSA|Template})                    ;; Key = <FVT-ID>
    (deftable DSA|T|Agency:{AcquisitionSchemasV8.DSA|Agency})                        ;; Key = <FVT-ID> | <Score-Entity-ID>
    (deftable DSA|T|OracleAuth:{AcquisitionSchemasV8.DSA|OracleAuth})                ;; Key = <FVT-ID>
    (deftable DSA|T|OperatorAgency:{AcquisitionSchemasV8.DSA|OperatorAgency})        ;; Key = <FVT-ID> | <operator-konto>

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    (defcap DSA|C>DEFINE-VAULT
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
        @doc "Bind a class-0 FVT as a DSA delegation vault. Enforces: the FVT exists + is class-0, patron IS the \
            \ FVT owner (+ signs), unit-score positive, no template yet, THE VAULT IS EMPTY, and the multiplet \
            \ family exists + is active. Composes SECURE for the template write. \
            \ \
            \ PureV39 — THE VAULT MANAGER DEFINES WHAT ITS AGENCIES WILL BE, and that is the whole shape of this \
            \ capability now. Owner ruling, 2026-11-24: \"he defines what asset what pool what score family \
            \ (singlett, dobulet, multiplet), that pool, aka the agencies, will have\" -- and explicitly NOT the \
            \ first agency to open: \"The First agency is not the decider of the score, that is decided at the \
            \ point of issuing the Vault.\" \
            \ \
            \ THE MODEL IS NOW VALIDATED HERE rather than left to the SCORE factory at first open. The old doc \
            \ said the model-id's validity is enforced \"when CC_OpenAgency calls the SCORE factory\", which is \
            \ true and far too late: a vault defined against a model that does not exist looks defined, lists as \
            \ a delegation vault, and fails for the first operator who tries to use it -- who did nothing wrong. \
            \ \
            \ EMPTY, BECAUSE A VAULT IS BORN DELEGATED OR NOT AT ALL. Owner: \"i want there to be a clean \
            \ separation between the two models, and one should not be able to convert into another.\" A farm \
            \ already carrying LP members cannot acquire the property that makes a delegation vault coherent -- \
            \ every member standing on one asset and one template -- because its existing members would violate \
            \ it the instant the template bound. `member-link-count` is the exact question and it is already \
            \ maintained for `C_SetMosaic`, so this costs one point read rather than a membership scan."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-SCR:module{AcquisitionScoresV12} AQP-SCORE)
                (fvt-owner:string (RPS.UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (= (RPS.UR_FVT|FvtClass fvt-id) 0) "DSA vault must be a class-0 FVT")
            (enforce (= executor fvt-owner) "Only the FVT owner may define the delegation vault")
            (enforce (> unit-score 0) "unit-score must be positive")
            (enforce (not (URC_DsaTemplateExists fvt-id)) "This FVT is already a DSA vault")
            ;;===> BORN, NOT CONVERTED.
            (enforce (= (RPS.UR_FVT|MemberLinkCount fvt-id) 0)
                "A vault with members cannot become a delegation vault — it is defined as one or not at all")
            ;;===> THE TEMPLATE MUST EXIST, checked here rather than at the first operator's open.
            (enforce (ref-SCR::URC_ScoreEntityModelExists model-id)
                "The score-entity model every agency instantiates must exist")
            ;;===> AND THE LADDER PIN -- WHICH IS OPTIONAL. BAR MEANS "THIS VAULT PAYS FLAT".
            ;;
            ;;     OWNER REQUIREMENT, 2026-11-24: "we need to make sure a single reward lane can
            ;;     also be added, for example i want to inject vesta to the custodians, it would
            ;;     be split across the whole total of the score, regardless of its quality."
            ;;
            ;;     A LADDER IS NOT WHAT MAKES A VAULT DELEGATED, and the first spelling of this
            ;;     enforce demanded one. That refused a shape THREE OF THE FIVE DSA HARNESSES
            ;;     ALREADY USE: dsa-capture-tests, dsa-fee-tests and dsa-agency-tests each define
            ;;     a vault whose only reward lane is PLAIN (`"|"`). Measurement decided this, not
            ;;     an argument about it -- the requirement arrived and the fixtures agreed with it.
            ;;
            ;;     IT MATTERS DOUBLY FOR A SINGLE-SCORE DSA. The ladder route is gated on
            ;;     `(MULTIPLET_BASE lane AND TRIPLET entity)` -- ONE condition, deliberately kept
            ;;     in one copy (`URC_IzLadderLeg`, 05_FVT) -- so a SINGLE-score vault's lanes pay
            ;;     plain NO MATTER WHAT KIND THEY CARRY. Demanding a family there would have made
            ;;     every single-score manager issue three tokens and two ATS pairs to satisfy a
            ;;     field that can never route a payment.
            ;;
            ;;     `and` SHORT-CIRCUITS in Pact -- unlike `fold`, per UEV_AddRewardLinkContext's
            ;;     2026-09-12 note -- so the BAR arm never reaches `UR_FVT-MF|Active`'s bare read
            ;;     and the message below is the one a BAR-plus-garbage caller actually sees.
            (enforce
                (or (= multiplet-family-id BAR)
                    (and (RPS.URC_MultipletFamilyExists multiplet-family-id)
                         (RPS.UR_FVT-MF|Active multiplet-family-id)))
                "The ladder family every agency's rewards route through must exist and be active, or BAR to pay flat"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
        )
        ;;===> P|SECURE-CALLER, NOT PLAIN SECURE (PureV39). This was the ONE capability in DSA
        ;;     composing bare `SECURE`, and it was correct until this round: the define wrote only
        ;;     DSA's OWN template, so it never needed to be an IMC caller of anything. Pinning the
        ;;     ladder family puts a cross-module write on the path -- `RPS.XE_SetDsaVaultPins`, behind
        ;;     `P|UEV_IMC` -- and the guard RPS has registered for DSA is
        ;;     `(create-capability-guard (P|DSA|CALLER))`, which bare SECURE does not grant.
        ;;     P|SECURE-CALLER composes BOTH, so the template write is unaffected.
        ;;
        ;;     IT FAILED LOUDLY, which is the only reason this is a footnote. `P|UEV_IMC` refused
        ;;     with "None of the guards passed" at the first Custodians boot. A capability that
        ;;     granted too LITTLE aborts; the mirror-image mistake -- composing P|SECURE-CALLER
        ;;     where SECURE is enough -- grants a module guard to a path that has no cross-module
        ;;     leg, and nothing anywhere reports that.
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>OPEN-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Authorize opening a delegation agency on an active DSA vault. Enforces the vault template exists + \
            \ active and the fee is in [DSA_FEE_MIN, DSA_FEE_MAX]. Composes P|SECURE-CALLER so DSA's registered IMC \
            \ guard + SECURE are active for the FVT admit/delegation/stake calls + the DSA|Agency write. The \
            \ one-time quintessence ≥ unit-score/2 OPEN GATE is NOT here — it is a TERMINAL enforce at the END of \
            \ CC_OpenAgency's body, AFTER the operator's initial stake (the cap runs before the body, when Q is still \
            \ 0; a score can only be staked once admission has linked it, so the stake must live inside open). \
            \ Operator account-ownership is enforced downstream in FVT|XE>ADMIT-DELEGATION."
        @event
        (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
        (enforce (and (>= fee-per-mille DSA_FEE_MIN) (<= fee-per-mille DSA_FEE_MAX)) "Operator fee out of range (0.1%..50%)")
        ;;===> SAME ASSET, SAME TEMPLATE (PureV39). Placed here rather than in C_AdmitAgency's
        ;;     body so EVERY door inherits it -- the self-service CC_IssueAgency, the bare
        ;;     CC_OpenAgency, and anything added later that acquires this capability.
        (UEV_AgencyMatchesTemplate fvt-id score-entity-id)
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>RECOMPUTE-CAPTURE (patron:string fvt-id:string score-entity-id:string)
        @doc "Recompute an agency's capture from its CURRENT quintessence / nodes / uptime (permissionless — any \
            \ patron may keep an agency's capture fresh after a delegator stake/unstake changed Q). Enforces the \
            \ FVT is a DSA vault + the score entity is a delegation member. Composes P|SECURE-CALLER for the FVT \
            \ XE_SetMemberCapture write."
        @event
        (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
        (enforce (RPS.UR_FVT-SEL|Delegation fvt-id score-entity-id) "Score entity is not a delegation member")
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>SET-ORACLE-AUTH (patron:string executor:string fvt-id:string)
        @doc "Authorize the delegated oracle key for a DSA vault + arm the FVT oracle-on expiry. Owner-gated \
            \ (patron IS the FVT owner + signs). Composes P|SECURE-CALLER for the FVT XE_SetFvtOracleOn write."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (fvt-owner:string (RPS.UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (= executor fvt-owner) "Only the FVT owner may set the oracle authority")
            (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>WITHDRAW-ROYALTY (patron:string executor:string fvt-id:string)
        @doc "Owner-only: withdraw the whole royalty pool of a DSA vault to the FVT owner. Enforces the vault is a \
            \ live DSA vault + patron IS the FVT owner (+ signs). Composes P|SECURE-CALLER so DSA's registered IMC \
            \ guard is active for the FVT XE_WithdrawRoyalty custody call."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (fvt-owner:string (RPS.UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (= executor fvt-owner) "Only the FVT owner may withdraw royalty")
            (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>BURN-ROYALTY (patron:string executor:string fvt-id:string)
        @doc "Owner-only: BURN the whole royalty pool of a DSA vault. Enforces the vault is a live DSA vault + \
            \ patron IS the FVT owner (+ signs). Composes P|SECURE-CALLER so DSA's registered IMC guard is active \
            \ for the FVT XE_BurnRoyalty custody-burn call."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (fvt-owner:string (RPS.UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (= executor fvt-owner) "Only the FVT owner may burn royalty")
            (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>FUEL-ROYALTY (patron:string executor:string fvt-id:string swpair:string)
        @doc "Owner-only: FUEL a swpair with the whole royalty pool of a DSA vault (add liquidity, no LP mint). \
            \ Enforces the vault is a live DSA vault + patron IS the FVT owner (+ signs). Composes P|SECURE-CALLER \
            \ so DSA's registered IMC guard is active for the FVT XE_FuelRoyalty custody-fuel call."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (fvt-owner:string (RPS.UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (= executor fvt-owner) "Only the FVT owner may fuel with royalty")
            (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>SET-AGENCY-FEE (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Owner-only: change a delegation agency's operator fee. Enforces the vault is live, patron IS the FVT \
            \ owner (+ signs), fee in [DSA_FEE_MIN, DSA_FEE_MAX]. A fee change is O(1) — it reprices only FUTURE \
            \ injects (the fee is never baked into a stored weight). Composes P|SECURE-CALLER for the FVT mirror."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (fvt-owner:string (RPS.UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (= executor fvt-owner) "Only the FVT owner may change the agency fee")
            (enforce (and (>= fee-per-mille DSA_FEE_MIN) (<= fee-per-mille DSA_FEE_MAX)) "Operator fee out of range (0.1%..50%)")
            (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>CLOSE-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string)
        @doc "OPERATOR-only: wind an agency down. Enforces the vault is live, the agency exists and \
            \ is OPEN, and that <executor> is its operator (+ signs). \
            \ \
            \ NOT the FVT owner, and that asymmetry is deliberate. The vault owner sets the FEE \
            \ (DSA|C>SET-AGENCY-FEE), because the fee is a term of the farm. But the COLLATERAL is \
            \ the operator's own property, locked by their own choice when they opened, so only \
            \ they may decide to take it back. A vault owner who could close agencies could \
            \ confiscate the use of other people's assets at will."
        @event
        (let ((ref-DALOS:module{OuronetDalosV3} DALOS)
              (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id)))
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (not (UR_DSA-AGN|Closed fvt-id score-entity-id)) "Agency is already closed")
            (enforce (= executor operator) "Only the agency's own operator may close it")
            (ref-DALOS::CAP_EnforceAccountOwnership operator)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>REOPEN-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "OPERATOR-only: bring a closed agency back. Enforces the vault is live, the agency is \
            \ CLOSED, <executor> is its operator (+ signs), and the fee is in range. \
            \ \
            \ WHY THIS EXISTS AT ALL, rather than just opening again: admission \
            \ (FVT|XE>ADMIT-DELEGATION) requires all three fvt-links BAR, and an fvt-link is \
            \ written ONCE and never cleared. A closed agency's scores can therefore NEVER be \
            \ re-admitted. Reopening is not admission -- it is re-ENABLING the member that was \
            \ never removed, and re-stamping the floor on the pool that was never deleted. \
            \ \
            \ That constraint is what makes reuse mandatory rather than merely economical: if a \
            \ reopen minted a fresh triplet it would add three more permanent fvt-links to the \
            \ vault every cycle, and the vault's score-entity count is exactly what the open \
            \ flow's stake leg scans."
        @event
        (let ((ref-DALOS:module{OuronetDalosV3} DALOS)
              (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id)))
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (UR_DSA-AGN|Closed fvt-id score-entity-id) "Agency is not closed")
            (enforce (= executor operator) "Only the agency's own operator may reopen it")
            (enforce (and (>= fee-per-mille DSA_FEE_MIN) (<= fee-per-mille DSA_FEE_MAX)) "Operator fee out of range (0.1%..50%)")
            (ref-DALOS::CAP_EnforceAccountOwnership operator)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|A>ORACLE-WRITE (fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        @doc "The delegated oracle writes an agency's daily {nodes, uptime}. Enforces the registered oracle guard \
            \ (DSA|OracleAuth), the score entity is a delegation member, nodes non-negative, uptime in \
            \ [DSA_UPTIME_MIN, DSA_UPTIME_FULL]. Composes P|SECURE-CALLER for the recompute + FVT capture write."
        @event
        (enforce-guard (UR_DSA-ORA|Guard fvt-id))
        (enforce (RPS.UR_FVT-SEL|Delegation fvt-id score-entity-id) "Score entity is not a delegation member")
        (enforce (fold (and) true
            [ (>= nodes 0)
              (>= uptime DSA_UPTIME_MIN)
              (<= uptime DSA_UPTIME_FULL) ]) "Oracle values out of range (nodes >= 0, uptime 0..1000)")
        (compose-capability (P|SECURE-CALLER))
    )
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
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
    ;;
    ;; [UDC] construct
    (defun UDC_DSA|Template:object{AcquisitionSchemasV8.DSA|Template}
        (model-id:string unit-score:integer active:bool fvt-id:string)
        @doc "Core constructor for object{AcquisitionSchemasV8.DSA|Template}."
        {"model-id"            : model-id
        ,"unit-score"          : unit-score
        ,"active"              : active
        ,"fvt-id"              : fvt-id}
    )
    (defun UDC_DSA|Agency:object{AcquisitionSchemasV8.DSA|Agency}
        (operator-konto:string fee-per-mille:integer nodes:integer uptime:integer fvt-id:string score-entity-id:string)
        @doc "Core constructor for object{AcquisitionSchemasV8.DSA|Agency}."
        {"operator-konto" : operator-konto
        ,"fee-per-mille"  : fee-per-mille
        ,"nodes"          : nodes
        ,"uptime"         : uptime
        ;;A NEWLY ADMITTED AGENCY IS OPEN, and unnamed beyond its score ids. `display-name` BAR
        ;;means "derive the label from the triplet's rung stem", which is what every agency issued
        ;;before 2026-11-24 does and what the UI already did on its own.
        ,"closed"         : false
        ,"display-name"   : BAR
        ,"fvt-id"         : fvt-id
        ,"score-entity-id": score-entity-id}
    )
    (defun UDC_DSA|OperatorAgency:object{AcquisitionSchemasV8.DSA|OperatorAgency}
        (score-entity-id:string pool-id:string fvt-id:string operator-konto:string)
        @doc "Core constructor for object{AcquisitionSchemasV8.DSA|OperatorAgency} — the reuse \
            \ index a reopen reads to find the triplet and pool it must pick back up."
        {"score-entity-id" : score-entity-id
        ,"pool-id"         : pool-id
        ,"fvt-id"          : fvt-id
        ,"operator-konto"  : operator-konto}
    )
    (defun UDC_DSA|OracleAuth:object{AcquisitionSchemasV8.DSA|OracleAuth}
        (oracle-guard:guard fvt-id:string)
        @doc "Core constructor for object{AcquisitionSchemasV8.DSA|OracleAuth}."
        {"oracle-guard" : oracle-guard
        ,"fvt-id"       : fvt-id}
    )
    ;;{5.2}  Compute [UC]
    ;; [UC]  compute
    (defun UCk_Agency:string (fvt-id:string score-entity-id:string)
        @doc "Composite key for DSA|T|Agency: fvt-id | score-entity-id."
        (concat [fvt-id BAR score-entity-id])
    )
    (defun UCk_OperatorAgency:string (fvt-id:string operator-konto:string)
        @doc "Composite key for DSA|T|OperatorAgency: fvt-id | operator-konto. One row per \
            \ (vault, operator) is the whole anti-respawn rule, expressed as a key."
        (concat [fvt-id BAR operator-konto])
    )
    (defun UC_CaptureWeight:decimal (capture-units:decimal uptime:integer)
        @doc "The capture-weight (inject numerator) = capture-units × uptime / DSA_UPTIME_FULL. Uptime is a \
            \ per-mille [0..1000]; /1000 is exact in decimal, so no rounding is needed."
        (* capture-units (/ (dec uptime) (dec DSA_UPTIME_FULL)))
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;; [UR]  read
    (defun UR_DSA-TMP|Template:object{AcquisitionSchemasV8.DSA|Template} (fvt-id:string)
        @doc "Reads the full DSA template row for a vault."
        (read DSA|T|Template fvt-id)
    )
    (defun UR_DSA-TMP|ModelId:string (fvt-id:string)
        @doc "Reads the score-entity model-id bound to a DSA vault."
        (at "model-id" (read DSA|T|Template fvt-id ["model-id"]))
    )
    (defun UR_DSA-TMP|UnitScore:integer (fvt-id:string)
        @doc "Reads the unit-score (quintessence per capture unit; open gate = unit-score/2) for a DSA vault."
        (at "unit-score" (read DSA|T|Template fvt-id ["unit-score"]))
    )
    (defun UR_DSA-TMP|Active:bool (fvt-id:string)
        @doc "Reads whether a DSA vault template is active."
        (at "active" (read DSA|T|Template fvt-id ["active"]))
    )
    (defun UR_DSA-AGN|Agency:object{AcquisitionSchemasV8.DSA|Agency} (fvt-id:string score-entity-id:string)
        @doc "Reads the full agency row (absent ⇒ defaults: no operator, min fee, no nodes, full uptime)."
        (with-default-read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)
            {"operator-konto": "", "fee-per-mille": DSA_FEE_MIN, "nodes": 0, "uptime": DSA_UPTIME_FULL
            ,"fvt-id": fvt-id, "score-entity-id": score-entity-id}
            {"operator-konto":= op, "fee-per-mille":= fee, "nodes":= n, "uptime":= u, "fvt-id":= fid, "score-entity-id":= seid}
            (UDC_DSA|Agency op fee n u fid seid)
        )
    )
    (defun UR_DSA-AGN|Operator:string (fvt-id:string score-entity-id:string)
        @doc "Reads an agency's operator konto."
        (at "operator-konto" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    ;;THE REUSE INDEX — read with `with-default-read` so "no row" is an ANSWER (this operator has
    ;;never opened here) rather than an abort. That is the normal case for every account on earth.
    (defun URC_DsaOperatorHasAgency:bool (fvt-id:string operator-konto:string)
        @doc "Has this account already opened an agency on this vault? One per (vault, operator), \
            \ ever -- see DSA|OperatorAgency for why the rule exists and what it does not stop."
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"score-entity-id" : BAR} {"score-entity-id" := sid} (!= sid BAR))
    )
    (defun UR_DSA-OPA|ScoreEntityId:string (fvt-id:string operator-konto:string)
        @doc "The triplet this operator opened on this vault — what a REOPEN picks back up. BAR if none."
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"score-entity-id" : BAR} {"score-entity-id" := v} v)
    )
    (defun UR_DSA-OPA|PoolId:string (fvt-id:string operator-konto:string)
        @doc "Their agency pool — reused on reopen rather than minted again. BAR if none."
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"pool-id" : BAR} {"pool-id" := v} v)
    )
    (defun UR_DSA-AGN|Closed:bool (fvt-id:string score-entity-id:string)
        @doc "Is this agency wound down? Default FALSE, which is what every agency admitted \
            \ before 2026-11-24 is -- the field did not exist and they are all open."
        ;;`contains`, not `with-default-read` -- see 03_AQP.pact's note on the same correction.
        ;;The row exists for every pre-2026-11-24 agency and lacks this column; the BINDING is
        ;;what raises, so the default never applies.
        (let ((row:object (try {} (read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)))))
            (if (contains "closed" row) (at "closed" row) false))
    )
    (defun UR_DSA-AGN|DisplayName:string (fvt-id:string score-entity-id:string)
        @doc "The agency's label, or BAR to fall back to the triplet's rung stem."
        (let ((row:object (try {} (read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)))))
            (if (contains "display-name" row) (at "display-name" row) BAR))
    )
    (defun UR_DSA-AGN|FeePerMille:integer (fvt-id:string score-entity-id:string)
        @doc "Reads an agency's flat operator fee (per-mille, on delegators only)."
        (at "fee-per-mille" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-AGN|Nodes:integer (fvt-id:string score-entity-id:string)
        @doc "Reads an agency's oracle node count (the capture-unit cap)."
        (at "nodes" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-AGN|Uptime:integer (fvt-id:string score-entity-id:string)
        @doc "Reads an agency's oracle uptime promile (1..1000)."
        (at "uptime" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-ORA|Guard:guard (fvt-id:string)
        @doc "Reads the delegated oracle-write guard for a DSA vault."
        (at "oracle-guard" (read DSA|T|OracleAuth fvt-id ["oracle-guard"]))
    )
    (defun URC_DsaTemplateExists:bool (fvt-id:string)
        @doc "True when a DSA vault template exists for this FVT."
        (with-default-read DSA|T|Template fvt-id {"fvt-id" : BAR} {"fvt-id" := f} (!= f BAR))
    )
    (defun URC_DsaTemplateActive:bool (fvt-id:string)
        @doc "True when a DSA vault template exists AND is active."
        (with-default-read DSA|T|Template fvt-id {"fvt-id" : BAR, "active" : false} {"fvt-id" := f, "active" := a} (and (!= f BAR) a))
    )
    (defun URC_AgencyQuintessence:decimal (score-entity-id:string)
        @doc "An agency's total quintessence = Σ total-base-score over EVERY member score of the \
            \ entity (staked collectable × the model's nonce values): three rungs for a triplet, \
            \ one for a single score. The open gate + the capture divisor read this. \
            \ \
            \ THE FIFTH HARDCODED TRIPLET SITE, and the one that proves the other four were \
            \ found by luck. It summed bronze+silver+golden unconditionally, and because the \
            \ OPEN GATE reads it, a single-score agency got all the way through -- pool issued, \
            \ score minted, member admitted, delegation flipped on, collateral STAKED -- and \
            \ then died in `UEV_OpenGate` on a bare read of SCR|T|Triplet for a row that was \
            \ never written. Everything reverted, so nothing was lost; what was lost was the \
            \ reason, which named a triplet table the operator had not asked for. \
            \ \
            \ Found by the END-TO-END single-score test (`dsa-two-agencies` <<2A-32>>..), not by \
            \ grepping: the four earlier sites were each reachable from a signature or a write \
            \ path, and this one is reachable only by actually opening. Four of RPS's apparent \
            \ twins turned out to be already correct -- they branch on score-entity-type and \
            \ have a single-score arm -- which is why a grep for the rung readers finds more \
            \ noise than signal."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV12} AQP-SCORE)
            )
            (fold (+) 0.0
                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreTotalBaseScore sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun URC_CaptureUnits:decimal (fvt-id:string score-entity-id:string)
        @doc "How many whole capture units this agency currently commands. \
            \ \
            \   external-oracle ON   min(⌊Q / unit-score⌋, nodes) -- the stake supports \
            \                        ⌊Q/unit-score⌋ units, CAPPED by the attested node count. \
            \   external-oracle OFF  ⌊Q / unit-score⌋ -- the stake alone decides. \
            \ \
            \ THE `OFF` BRANCH WAS SPECIFIED AND NEVER IMPLEMENTED, fixed 2026-11-22. \
            \ `DSA-DELEGATED-STAKING-DESIGN.md` Sec3 is explicit: \"if OFF, the node/uptime \
            \ check is disabled: capture-units = ⌊Q/unit-score⌋, uptime = 1000, no expiry\". \
            \ This function capped by `nodes` UNCONDITIONALLY, and the per-FVT `oracle-on` flag \
            \ the spec names is WRITTEN (`XE_SetFvtOracleOn`) and never READ. \
            \ \
            \ HOW THE HALF WENT MISSING. The per-FVT flag was later globalised into \
            \ `FVT|DsaOracleConfig.external-oracle`, and that move carried the EXPIRY half \
            \ (`URC_MemberEffectiveCapture` zeroes a stale member) while leaving the NODE-CAP \
            \ half behind. The switch therefore turned off freshness and not oracling. \
            \ \
            \ WHY IT WAS INVISIBLE. Every test opens an agency and then WRITES AN ORACLE, so \
            \ `nodes` was never 0 at the moment capture was read. The defect only appears in \
            \ the configuration the switch exists to serve -- a vault running with no reporter \
            \ at all -- where every agency stakes correctly and captures ZERO. Found on \
            \ mainnet: `AncientHoldings` opened with Q=369,920 (18 units' worth) and \
            \ capture-units 0. \
            \ \
            \ RECOMPUTE IS NOT AUTOMATIC. `capture-units` is STORED, refreshed on a stake, an \
            \ unstake or an oracle write. An agency that opened before this fix keeps its \
            \ stale 0 until one of those happens -- or until anyone calls the permissionless \
            \ `C_RecomputeCapture`, which exists for exactly this."
        (let
            (
                (raw:integer (floor (/ (URC_AgencyQuintessence score-entity-id) (dec (UR_DSA-TMP|UnitScore fvt-id)))))
            )
            (if (RPS.UR_ExternalOracle)
                (let
                    (
                        (nodes:integer (UR_DSA-AGN|Nodes fvt-id score-entity-id))
                    )
                    (dec (if (< raw nodes) raw nodes))
                )
                (dec raw)
            )
        )
    )
    ;; [URH] heavy-read
    ;;
    ;;THE ENUMERATORS THE THREE DSA TABLES NEVER HAD, and their absence is why the delegated
    ;;screens render "No reader answers this yet". All three tables are KEYED -- Template and
    ;;OracleAuth by <FVT-ID>, Agency by <FVT-ID>|<Score-Entity-ID> -- so nothing outside this
    ;;module could ask what exists. Every per-field reader below them already works; there was
    ;;simply no way to obtain the ids to call them WITH.
    ;;
    ;;THEY LIVE HERE RATHER THAN IN THE READ MODULE, and that is the whole design decision.
    ;;`O-UI-THIRTEEN` states the rule it follows: a CROSS-MODULE `keys` has to be quarantined in
    ;;a `URH_` nothing calls -- it needs `--allowReadsInLocal`, it cannot sit inside a `try`
    ;;(which runs read-only, where `keys` is disallowed), and `_conformance.py` tolerates one
    ;;only while the containing function has ZERO Pact callers. A module's OWN scan carries none
    ;;of that: it is this module's to admin-gate and is freely composable through a modref,
    ;;exactly as `URH_ANK|AllAnchorIds` and `URH_SCR|AllScoreIds` already are.
    ;;
    ;;TWO SHAPES, BOTH COPIED RATHER THAN INVENTED. A flat-keyed table enumerates with bare
    ;;`(keys …)` (`URH_ANK|AllAnchorIds`); a COMPOSITE-keyed one cannot, because filtering by one
    ;;component would mean parsing the key string. For those the house form is
    ;;`(select T [cols] (where "field" (= v)))` over the duplicated Select Keys --
    ;;`URH_AQP|DptfStakesByBeneficiary` is the same problem solved the same way.
    (defun URH_DSA|AllVaultIds:[string] ()
        @doc "Returns all row keys from DSA|T|Template -- every delegation vault."
        (keys DSA|T|Template)
    )
    (defun URH_DSA|AgenciesOfVault:[object] (fvt-id:string)
        @doc "UI: every agency admitted to <fvt-id>. Row: {score-entity-id, operator-konto, \
            \ fee-per-mille, nodes, uptime}. Drives the agency list inside one delegated \
            \ aggregator; `fvt-id` is not echoed because the caller already holds it."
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
        @doc "UI: every agency <operator-konto> runs, across ALL vaults. Row: {fvt-id, \
            \ score-entity-id, fee-per-mille, nodes, uptime}. \
            \ \
            \ THE OPERATOR SIDE IS A DIFFERENT QUESTION, not a filter of the one above. The \
            \ 'Mine to run' tab is cross-vault, so deriving it from AgenciesOfVault would mean \
            \ enumerating every vault and every agency in it to keep the few that match -- the \
            \ reconstruct-from-the-other-side cost O-UI-FOURTEEN pays for user scores because \
            \ it has no choice. Here there is a choice: `operator-konto` is a stored column, so \
            \ one `where` answers it directly."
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
    ;; [URCi]   cost readers — single source for exec billing + INFO preview
    ;;   (flat GAS legs; the 3 royalty readers return the GAS leg the exec concats with the custody-move XE_)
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
        @doc "GAS leg for the core admit (C_AdmitAgency); the Talos open flow additionally stakes operator collateral."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|CC_OpenAgency" "issue-dsa-agency")
                patron (r::URC_IsVirtualGasZero) output)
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
        @doc "GAS leg only; exec concats this with the custody-move IGNIS (FVT::XE_WithdrawRoyalty, state-dependent)."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_WithdrawRoyalty" "royalty-dispose")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "GAS leg only; exec concats this with the burn's IGNIS (FVT::XE_BurnRoyalty, state-dependent)."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_BurnRoyalty" "royalty-dispose")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "GAS leg only; exec concats this with the fuel's IGNIS (FVT::XE_FuelRoyalty, state-dependent)."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_FuelRoyalty" "royalty-fuel")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_WithdrawRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string)
        @doc "FULL reconstructed IGNIS ifp of C_WithdrawRoyalty: GAS|WITHDRAW-ROYALTY gas leg + the FVT custody-move \
            \ leg (FVT::URCi_WithdrawRoyaltyCustody mirroring XE_WithdrawRoyalty to the FVT owner). Read-only mirror \
            \ of the exec's UDC_ConcatenateOutputCumulators [gas custody]."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV2} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_WithdrawRoyalty patron [fvt-id]))
               (ref-RPSC::URCi_WithdrawRoyaltyCustody fvt-id reward-dptf-id (RPS.UR_FVT|OwnerKonto fvt-id)))
        ))
    (defun URCi_BurnRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string)
        @doc "FULL reconstructed IGNIS ifp of C_BurnRoyalty: GAS|BURN-ROYALTY gas leg + the FVT custody-burn leg \
            \ (FVT::URCi_BurnRoyaltyCustody mirroring XE_BurnRoyalty). Read-only mirror of the exec's concat."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV2} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_BurnRoyalty patron [fvt-id]))
               (ref-RPSC::URCi_BurnRoyaltyCustody fvt-id reward-dptf-id))
        ))
    (defun URCi_FuelRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string swpair:string)
        @doc "FULL reconstructed IGNIS ifp of C_FuelRoyalty: GAS|FUEL-ROYALTY gas leg + the FVT custody-fuel leg \
            \ (FVT::URCi_FuelRoyaltyCustody mirroring XE_FuelRoyalty into <swpair>). Read-only mirror of the exec's concat."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV2} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_FuelRoyalty patron [fvt-id]))
               (ref-RPSC::URCi_FuelRoyaltyCustody fvt-id reward-dptf-id swpair))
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
    ;;{5.4}  Validate [UEV/CAP]
    ;; [UEV] enforce
    (defun URC_DsaOpenGate:decimal (fvt-id:string)
        @doc "The vault's OPEN GATE — `unit-score / 2`, derived and stored nowhere. \
            \ \
            \ Named here because three things now need the same number and a copied expression \
            \ is how two of them end up disagreeing: UEV_OpenGate (the terminal check), the \
            \ floor stamped on an agency pool at open, and the floor re-stamped on reopen. It is \
            \ deliberately NOT configurable -- a settable gate could be raised above the earning \
            \ threshold, leaving agencies unopenable while the vault still looked valid."
        (/ (dec (UR_DSA-TMP|UnitScore fvt-id)) 2.0)
    )
    (defun UEV_AgencyMatchesTemplate:bool (fvt-id:string score-entity-id:string)
        @doc "PureV39 — EVERY AGENCY ON A VAULT IS AN INSTANCE OF THE SAME TEMPLATE: same SHAPE \
            \ (single score or triplet) and same ASSET. Unprotected read+enforce; called from \
            \ DSA|C>OPEN-AGENCY, so both the self-service issue and the bare open pass through it. \
            \ \
            \ OWNER RULING, 2026-11-24: all agencies must have the same asset and the same \
            \ template employed -- and the decision belongs to the vault manager at definition, \
            \ not to whoever opens first. The first agency is not the decider of the score; that \
            \ is decided at the point of issuing the vault. \
            \ \
            \ WHY IT WAS NOT ALREADY TRUE, and why CC_IssueAgency looked like it was. \
            \ FVT|XE>ADMIT-DELEGATION requires only that silver carries SOME aqpool link -- any \
            \ pool, any asset, any model. CC_IssueAgency is nevertheless consistent because it \
            \ DERIVES everything from the template (model -> bronze rung -> collectable-id -> the \
            \ pool it creates), so nothing is passed in and nothing can mismatch. But that is one \
            \ entrypoint's arithmetic, not the vault's rule: CC_OpenAgency takes the pool, the \
            \ triplet and the collectable as ARGUMENTS and cross-checked none of them. A vault's \
            \ invariant has to hold for every door into it. \
            \ \
            \ MATCHED BY DERIVED PROPERTIES, NOT BY IDENTITY, because identity is not recorded: \
            \ neither SCR|Triplet nor SCR|Score carries a back-pointer to the model it was issued \
            \ from. What the model DETERMINES is checkable -- the shape it mints and the asset its \
            \ scores are defined over -- and those two are exactly what same-template-same-asset \
            \ means operationally. \
            \ \
            \ SINGLE SCORES ARE FIRST-CLASS HERE. A triplet was never the rule, only the \
            \ Custodians case; the shape is whatever the vault's model mints, and this refuses \
            \ the OTHER one. Doublets and quadruplets are NOT supported, and that is a contract \
            \ limit rather than an omission here: CT_SCORE_MODEL_SINGLE (1) and \
            \ CT_SCORE_MODEL_TRIPLET (3) are the only entity types that exist, and SCR|Triplet \
            \ has exactly three named slots."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV12} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (model-id:string (UR_DSA-TMP|ModelId fvt-id))
            )
            (let*
                (
                    (want-type:integer (ref-SCR::UR_SCR|ModelEntityType model-id))
                    ;;SHAPE AND ANCHOR ARE ASKED FOR, NOT DERIVED HERE. These three bindings were
                    ;;an inline `(if (URC_TripletExists …) silver score-entity-id)` and an inline
                    ;;`(if is-triplet 3 1)` -- the fourth hand-written copy of the same branch in
                    ;;the delegation path. They now come from AQP-SCORE, which owns both tables,
                    ;;so this validator and the admission capability cannot disagree about which
                    ;;rung carries the authority.
                    (entity-exists:bool (ref-SCR::URC_ScoreEntityExists score-entity-id))
                    (got-type:integer (ref-SCR::URC_ScoreEntityType score-entity-id))
                    ;;AND IT MUST EXIST BEFORE IT CAN BE READ. `UR_SCR|ScoreAqpoolLink` is a bare
                    ;;read, so asking it about `NOSUCHTRIPLET-…` answered with a table key instead
                    ;;of admission's "Triplet must be issued in AQP-SCORE", which `dsa-grand-tour`
                    ;;<<GT-03>> pins BY MESSAGE. BAR here routes to the same deferral as an
                    ;;unemployed score, one binding below.
                    (pool-id:string
                        (if entity-exists
                            (ref-SCR::UR_SCR|ScoreAqpoolLink
                                (ref-SCR::URC_ScoreEntityAnchorId score-entity-id))
                            BAR))
                    ;;AND THE ASSET THE TEMPLATE NAMES. A SINGLE model names its collectable
                    ;;directly; a TRIPLET model stores BAR and names it on the bronze sub-model
                    ;;(00_AQP-SCHEMAS: "single: the DPSF id the definition scores. triplet: BAR").
                    (want-asset:string
                        (if (= want-type 3)
                            (at "collectable-id" (ref-SCR::UR_SCR|ScoreEntityModel
                                (at "bronze-model-id" (ref-SCR::UR_SCR|ScoreEntityModel model-id))))
                            (at "collectable-id" (ref-SCR::UR_SCR|ScoreEntityModel model-id))))
                )
                ;;===> AN ENTITY THAT DOES NOT EXIST HAS NO SHAPE AND NO ASSET, so this guard has
                ;;     nothing to say about it. `URC_TripletExists` is false both for a real single
                ;;     score and for an id naming nothing, so without this the second case was
                ;;     read as "a single score offered to a triplet vault" and refused with MY
                ;;     message -- shadowing admission's "Triplet must be issued in AQP-SCORE",
                ;;     which <<GT-03>> pins. One deferral covers every not-there case; the open
                ;;     still aborts, in the module whose rule it is.
                (if (not entity-exists)
                    true
                    (let ((ignore:bool true))
                ;;SHAPE FIRST, and separately, so the two refusals are told apart. A triplet
                ;;offered to a single-score vault and a triplet on the wrong asset are different
                ;;mistakes with different remedies, and one message for both would name neither.
                (enforce (= got-type want-type)
                    "Agency shape must match the vault template: this vault issues one kind of score entity")
                ;;AN UNEMPLOYED SCORE IS NOT THIS GUARD'S REFUSAL TO MAKE, and saying so costs
                ;;one comparison. `pool-id` here is the score's OWN aqpool link, not an argument,
                ;;and it is BAR for a score no pool employs yet. `UR_AQP|PoolAssetId` is a bare
                ;;read, so asking it about BAR aborted with
                ;;    "No value found in table ouronet-ns.AQP-POOL_AQP|T|Pool for key: |"
                ;;-- the RPS 2026-09-12 trap exactly: a read reached before the enforce written
                ;;for that input, so the sentence never arrives.
                ;;
                ;;DEFERRING, NOT DEFENDING, AND THAT IS THE POINT. The check belongs to
                ;;FVT|XE>ADMIT-DELEGATION, whose `silver-aqpool != BAR` clause already refuses it
                ;;-- and `dsa-agency-tests` <<DSA-VAULT-02>> / <<DSA-VAULT-02b>> pin that refusal
                ;;BY ITS MESSAGE. Giving the same input a second, earlier message of my own would
                ;;have made both tests fail while the admission clause went unexercised: a
                ;;shadowed gate is indistinguishable from an absent one, and this one would have
                ;;been shadowed by a guard added to strengthen it.
                ;;
                ;;It is not a hole: the open still aborts, one layer later, on the module whose
                ;;rule it is. The two tests ARE the pin on that -- delete admission's clause and
                ;;they go red, which is what makes this `true` safe to read past.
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
        @doc "Terminal open gate — after the operator's initial stake, the agency quintessence must clear \
            \ unit-score/2. The Talos AQP-DSA|CC_OpenAgency flow calls this at the END of the atomic open (admit → \
            \ stake → THIS); a short operator stake fails here and rolls the whole open back. Unprotected read+enforce. \
            \ \
            \ THE HALF IS FIXED BY DESIGN — owner ruling 2026-09-19, recorded because it LOOKS like a \
            \ missing knob. Opening an agency costs exactly half of one earning unit; the module implies \
            \ that ratio everywhere and it is deliberately not configurable. A second DSA|Template field \
            \ was considered and REJECTED: flexibility is not wanted at this variable, and a settable gate \
            \ could be raised above unit-score, which would make agencies unopenable while looking valid. \
            \ So `unit-score 20000` publishes BOTH thresholds — 20000 per earning unit, 10000 to open."
        (enforce (>= (URC_AgencyQuintessence score-entity-id) (URC_DsaOpenGate fvt-id))
            "Open gate: operator must stake quintessence >= unit-score/2 to open")
    )
    ;;{5.5}  Write [W]
    ;; [W]   write
    (defun WI_Template:string (fvt-id:string row:object{AcquisitionSchemasV8.DSA|Template})
        @doc "Insert a DSA vault template row. require SECURE."
        (require-capability (SECURE))
        (insert DSA|T|Template fvt-id row)
    )
    (defun WI_Agency:string (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV8.DSA|Agency})
        @doc "Insert a DSA agency row. require SECURE."
        (require-capability (SECURE))
        (insert DSA|T|Agency (UCk_Agency fvt-id score-entity-id) row)
    )
    (defun WI_OperatorAgency:string
        (fvt-id:string operator-konto:string row:object{AcquisitionSchemasV8.DSA|OperatorAgency})
        @doc "Insert the (vault, operator) reuse index. INSERT, not write -- a second insert on \
            \ the same key aborts, which is a second line of defence behind the explicit \
            \ URC_DsaOperatorHasAgency enforce in C_AdmitAgency. require SECURE."
        (require-capability (SECURE))
        (insert DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto) row)
    )
    (defun WU_Agency-Closed:string (fvt-id:string score-entity-id:string closed:bool)
        @doc "Mark an agency closed (or reopened). require SECURE."
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"closed": closed})
    )
    (defun WU_Agency-DisplayName:string (fvt-id:string score-entity-id:string display-name:string)
        @doc "Set an agency's label, independent of the score ids it was minted with. require SECURE."
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"display-name": display-name})
    )
    (defun WU_Agency-Oracle:string (fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        @doc "Update an agency's oracle inputs {nodes, uptime}. require SECURE."
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"nodes" : nodes, "uptime" : uptime})
    )
    (defun WU_Agency-Fee:string (fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Update an agency's operator fee-per-mille. require SECURE."
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"fee-per-mille" : fee-per-mille})
    )
    (defun WI_OracleAuth:string (fvt-id:string row:object{AcquisitionSchemasV8.DSA|OracleAuth})
        @doc "Write (set / rotate) a DSA vault's oracle authority row. require SECURE."
        (require-capability (SECURE))
        (write DSA|T|OracleAuth fvt-id row)
    )
    ;;{5.6}  Aux/X
    ;; [XI]
    ;;Protection: Class 2 — SECURE
    (defun XI_ApplyCapture:string (fvt-id:string score-entity-id:string oracle-ts:time)
        @doc "Recompute an agency's capture from CURRENT Q / nodes / uptime and write it onto the FVT member \
            \ (XE_SetMemberCapture), stamping the given oracle-ts. Callers hold P|SECURE-CALLER (⇒ SECURE + the \
            \ DSA IMC guard the FVT XE_ requires); a stake recompute passes the PRESERVED oracle-ts, an oracle \
            \ write passes NOW."
        (require-capability (SECURE))
        (let
            (
                (units:decimal (URC_CaptureUnits fvt-id score-entity-id))
            )
            ;;UPTIME IS 1000 WHEN THE ORACLE IS OFF, per the same spec clause. Reading the
            ;;STORED uptime there would let a figure written while the oracle was on go on
            ;;derating an agency after oracling was switched off -- the stored value having
            ;;become an unmaintained number nobody can refresh, since no reporter is running.
            (RPS.XE_SetMemberCapture fvt-id score-entity-id
                units (UC_CaptureWeight units
                          (if (RPS.UR_ExternalOracle)
                              (UR_DSA-AGN|Uptime fvt-id score-entity-id)
                              DSA_UPTIME_FULL))
                oracle-ts)
        )
    )
    ;;{5.7}  User [A/C]
    ;;
    ;; [A]   admin
    (defun C_DefineDelegationVault:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
        @doc "Bind a class-0 FVT as a DSA delegation vault: record the score-entity model + unit-score (active), \
            \ and PIN the multiplet family every reward lane on it must use (PureV39). \
            \ Only the FVT owner may define it. P|UEV_IMC + DSA|C>DEFINE-VAULT. Bills GAS|DEFINE-VAULT. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>DEFINE-VAULT resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>DEFINE-VAULT patron executor fvt-id model-id unit-score multiplet-family-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WI_Template fvt-id (UDC_DSA|Template model-id unit-score true fvt-id))
                ;;===> THE PIN, WRITTEN INTO RPS'S OWN ROW rather than onto the template beside it.
                ;;     The check that reads it (`UEV_AddRewardLinkContext`) is in RPS, four modules
                ;;     earlier than this one, so a pin stored here would be unreadable there. See
                ;;     the field's note in 00_AQP-SCHEMAS for why that decided its home.
                ;;BOTH VAULT-LEVEL CONSTANTS, in one write. `unit-score` joins the family pin in
                ;;RPS's own row (PureV41) so the inject numerator can derive capture LIVE instead
                ;;of reading a stored mirror nothing refreshed on a stake. It is safe to mirror
                ;;only because it is fixed at define -- see the field's note in 00_AQP-SCHEMAS.
                (RPS.XE_SetDsaVaultPins fvt-id multiplet-family-id unit-score)
                (URCi_DefineDelegationVault patron [fvt-id])
            )
        )
    )
    (defun C_SetOracleAuth:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string oracle-guard:guard)
        @doc "Owner-only: authorize the delegated oracle key for this DSA vault (DSA|OracleAuth) and ARM the FVT \
            \ oracle-on expiry, so stale oracle data (>25h) captures nothing. P|UEV_IMC + DSA|C>SET-ORACLE-AUTH. \
            \ Bills GAS|SET-ORACLE-AUTH. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>SET-ORACLE-AUTH resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>SET-ORACLE-AUTH patron executor fvt-id)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV8} AQP-FVT)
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
        @doc "Delegated-oracle-only: write an agency's daily {nodes, uptime}, then recompute its capture stamped \
            \ \
            \ EXECUTORLESS BY DESIGN (canon 2.2, 2026-09-22). The authority here is \
            \ (enforce-guard (UR_DSA-ORA|Guard fvt-id)) -- a GUARD, not an account. There is no \
            \ Ouronet account to bind an executor to, and inventing one would be a name nothing \
            \ checks, which 4f rates worse than none. \
            \ \
            \ The attribution exists ONE LEVEL UP and is recorded there: C_SetOracleAuth is what \
            \ registers this guard, and it takes an <executor> proven against the vault owner. \
            \ So the ledger can answer WHO AUTHORISED this oracle, which is the question that \
            \ has an account-shaped answer. \
            \ with NOW (fresh oracle-ts resets the 25h expiry). Authorized by the registered oracle guard. \
            \ P|UEV_IMC + DSA|A>ORACLE-WRITE. Bills GAS|ORACLE-WRITE."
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
        @doc "DSA MODULE ADMIN (GOV): flip the SINGULAR GLOBAL external-oracle switch for ALL operators at once. \
            \ OFF ⇒ external oracling is bypassed protocol-wide — every agency captures its STORED weight (oracle \
            \ entries, fresh or stale, are ignored); ON ⇒ the oracle-validity freshness gate applies (an operator \
            \ with no/stale entry captures 0). Composes P|SECURE-CALLER for the FVT global-config write. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the admin \
            \ key: GOV|DSA_ADMIN decides whether the call proceeds. The EXECUTOR is the ACTOR \
            \ among the keyholders, proven by CAP_EnforceAccountOwnership -- authority and \
            \ attribution are orthogonal and neither substitutes for the other. This switch is \
            \ SINGULAR AND GLOBAL, so the audit trail for WHICH keyholder flipped it matters \
            \ more here than for a per-entity admin op, not less. Same treatment as DEMIPAD's \
            \ four admin ops and LIQUID::A_MigrateLiquidFunds."
        (let
            (
                (ref-DALOS-X:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS-X::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (GOV|DSA_ADMIN)
            (with-capability (P|SECURE-CALLER)
                (RPS.XE_SetExternalOracle on)
            )
        )
    )
    (defun A_SetOracleValidity:string (patron:string executor:string seconds:integer)
        @doc "DSA MODULE ADMIN (GOV): set the GLOBAL oracle-validity window (seconds; the freshness horizon an \
            \ oracle write is honored for while external-oracle is ON). Must be positive. Composes P|SECURE-CALLER \
            \ for the FVT global-config write. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the admin \
            \ key: GOV|DSA_ADMIN decides whether the call proceeds. The EXECUTOR is the ACTOR \
            \ among the keyholders, proven by CAP_EnforceAccountOwnership -- authority and \
            \ attribution are orthogonal and neither substitutes for the other. This switch is \
            \ SINGULAR AND GLOBAL, so the audit trail for WHICH keyholder flipped it matters \
            \ more here than for a per-entity admin op, not less. Same treatment as DEMIPAD's \
            \ four admin ops and LIQUID::A_MigrateLiquidFunds."
        (let
            (
                (ref-DALOS-X:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS-X::CAP_EnforceAccountOwnership executor)
        )
        (enforce (> seconds 0) "oracle-validity must be positive")
        (with-capability (GOV|DSA_ADMIN)
            (with-capability (P|SECURE-CALLER)
                (RPS.XE_SetOracleValidity seconds)
            )
        )
    )
    (defun C_WithdrawRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
        @doc "Owner-only: dispose the whole royalty pool (uptime-shortfall custody) of <reward-dptf-id> on a DSA \
            \ vault by WITHDRAWING it to the FVT owner (delegates the AQP-custody move + zero to the FVT primitive \
            \ FVT::XE_WithdrawRoyalty, which holds the custody-governor authority). P|UEV_IMC + DSA|C>WITHDRAW-ROYALTY. \
            \ Bills GAS|WITHDRAW-ROYALTY merged with the custody transfer's IGNIS. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>WITHDRAW-ROYALTY resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>WITHDRAW-ROYALTY patron executor fvt-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [ (URCi_WithdrawRoyalty patron [fvt-id])
                      (RPS.XE_WithdrawRoyalty patron fvt-id reward-dptf-id (RPS.UR_FVT|OwnerKonto fvt-id)) ]
                    [fvt-id])
            )
        )
    )
    (defun C_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
        @doc "Owner-only: dispose the whole royalty pool of <reward-dptf-id> on a DSA vault by BURNING it (delegates \
            \ the AQP-custody burn + zero to FVT::XE_BurnRoyalty; AQP|SC_NAME holds the autonomic burn role). \
            \ P|UEV_IMC + DSA|C>BURN-ROYALTY. Bills GAS|BURN-ROYALTY merged with the burn's IGNIS. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>BURN-ROYALTY resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>BURN-ROYALTY patron executor fvt-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [ (URCi_BurnRoyalty patron [fvt-id])
                      (RPS.XE_BurnRoyalty patron fvt-id reward-dptf-id) ]
                    [fvt-id])
            )
        )
    )
    (defun C_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string swpair:string)
        @doc "Owner-only: dispose the whole royalty pool of <reward-dptf-id> on a DSA vault by FUELING <swpair> \
            \ (add liquidity WITHOUT minting LP — delegates to FVT::XE_FuelRoyalty; the reward-dptf must be a token \
            \ of the swpair). P|UEV_IMC + DSA|C>FUEL-ROYALTY. Bills GAS|FUEL-ROYALTY merged with the fuel's IGNIS. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>FUEL-ROYALTY resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>FUEL-ROYALTY patron executor fvt-id swpair)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [ (URCi_FuelRoyalty patron [fvt-id])
                      (RPS.XE_FuelRoyalty patron fvt-id reward-dptf-id swpair) ]
                    [fvt-id])
            )
        )
    )
    (defun C_SetAgencyFee:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Owner-only: change a delegation agency's operator fee-per-mille. Updates DSA|Agency + mirrors it onto \
            \ the FVT member (FVT::XE_SetAgencyFee) so the next inject uses the new split. Safe + O(1) — the fee is \
            \ never in a stored weight, so this reprices only FUTURE injects, no per-delegator recompute. P|UEV_IMC + \
            \ DSA|C>SET-AGENCY-FEE. Bills GAS|SET-AGENCY-FEE. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>SET-AGENCY-FEE resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>SET-AGENCY-FEE patron executor fvt-id score-entity-id fee-per-mille)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WU_Agency-Fee fvt-id score-entity-id fee-per-mille)
                (RPS.XE_SetAgencyFee fvt-id score-entity-id (UR_DSA-AGN|Operator fvt-id score-entity-id) fee-per-mille)
                (URCi_SetAgencyFee patron [score-entity-id])
            )
        )
    )
    ;; [C]   client
    (defun C_CloseAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        @doc "OPERATOR-only: wind an agency down. Three writes, and each is one half of the \
            \ close: \
            \ \
            \   1. DISABLE THE MEMBER (RPS::XE_ToggleScoreEntityLink false). It earns nothing \
            \      from new injections. It is NOT removed -- an fvt-link is permanent, so \
            \      removal from an FVT is not a thing the chain offers; disabling is. \
            \      Already-accrued rewards are untouched and former delegators may still collect. \
            \   2. RECORD IT (closed = true), so the row says what happened rather than leaving \
            \      a disabled member indistinguishable from one an owner toggled off. \
            \   3. RELEASE THE FLOOR (AQP-POOL::XE_ClearDelegationFloor). This is the one that \
            \      matters to the operator: until now their collateral could not leave. \
            \      Zeroing the floor IS the closed mark as far as the pool is concerned, which \
            \      is why AQP-POOL needs no knowledge of agencies and never reads this module. \
            \ \
            \ WHAT IT DELIBERATELY DOES NOT DO is move assets. The operator unstakes normally \
            \ afterwards, through the same path as anyone else -- the lock is simply gone. \
            \ Folding a withdrawal in here would mean this function had to know about nonces, \
            \ custody and gas, all of which the stake flow already does properly. \
            \ \
            \ DELEGATORS ARE NOT TOUCHED EITHER. If any remain, they unstake (or are vacated) on \
            \ their own terms; their rewards are theirs. Only once everyone is out can the \
            \ scores be revoked from the pool -- UEV_AQP|ScoreDrainComplete refuses while any \
            \ holder carries weight, which is what makes retirement a separate, later step. \
            \ P|UEV_IMC + DSA|C>CLOSE-AGENCY. Bills GAS|OPEN-AGENCY (same shape of work). \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- the capability resolves it IN PLACE. It \
            \ binds `(= executor operator)` against `UR_DSA-AGN|Operator`, then separately runs \
            \ `CAP_EnforceAccountOwnership` on that same DERIVED account. Both halves are \
            \ present: the authority is proven and the actor is named against it. The matcher \
            \ looks for the enforce applied to `executor`; here it is applied to the name \
            \ `executor` was just proven equal to -- the identical shape C_SetAgencyFee uses. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>CLOSE-AGENCY patron executor fvt-id score-entity-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    (pool-id:string (UR_DSA-OPA|PoolId fvt-id executor))
                )
                (RPS.XE_ToggleScoreEntityLink fvt-id score-entity-id false)
                (WU_Agency-Closed fvt-id score-entity-id true)
                (ref-AQP::XE_ClearDelegationFloor pool-id)
                (URCi_OpenAgency patron [score-entity-id])
            )
        )
    )
    (defun C_ReopenAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer display-name:string)
        @doc "OPERATOR-only: bring a closed agency back, REUSING its triplet and its pool. \
            \ \
            \ Mints nothing. That is the whole point: a cycle of open/close/open would otherwise \
            \ add three permanent fvt-links and a ScoreEntityLink row to the vault each time, and \
            \ the vault's score-entity count is what the open flow's stake leg scans -- so \
            \ littering it makes every future open dearer for everyone, forever. \
            \ \
            \ IT CANNOT GO THROUGH ADMISSION even if we wanted it to: FVT|XE>ADMIT-DELEGATION \
            \ requires all three fvt-links BAR and they never clear. So this re-ENABLES the \
            \ member that was never removed, re-stamps the floor on the pool that was never \
            \ deleted, and lets the caller rename the agency -- the score ids are fixed at mint \
            \ and would otherwise force a reopened agency to wear its first name forever. \
            \ \
            \ THE CALLER MUST RE-STAKE. Like the open, the gate is the Talos flow's terminal \
            \ check, not this function's: reopening with nothing staked would leave a live \
            \ member with no collateral behind it. P|UEV_IMC + DSA|C>REOPEN-AGENCY. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- the capability resolves it IN PLACE. It \
            \ binds `(= executor operator)` against `UR_DSA-AGN|Operator`, then separately runs \
            \ `CAP_EnforceAccountOwnership` on that same DERIVED account. Both halves are \
            \ present: the authority is proven and the actor is named against it. The matcher \
            \ looks for the enforce applied to `executor`; here it is applied to the name \
            \ `executor` was just proven equal to -- the identical shape C_SetAgencyFee uses. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>REOPEN-AGENCY patron executor fvt-id score-entity-id fee-per-mille)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    (pool-id:string (UR_DSA-OPA|PoolId fvt-id executor))
                    (lock:decimal (URC_DsaOpenGate fvt-id))
                )
                (RPS.XE_ToggleScoreEntityLink fvt-id score-entity-id true)
                (WU_Agency-Closed fvt-id score-entity-id false)
                (WU_Agency-Fee fvt-id score-entity-id fee-per-mille)
                (RPS.XE_SetAgencyFee fvt-id score-entity-id executor fee-per-mille)
                (WU_Agency-DisplayName fvt-id score-entity-id display-name)
                (ref-AQP::XE_SetDelegationFloor pool-id lock)
                (URCi_OpenAgency patron [score-entity-id])
            )
        )
    )
    (defun C_AdmitAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Core admit of the ATOMIC open (the Talos AQP-DSA|CC_OpenAgency flow drives the full sequence): admit \
            \ the operator's BLANK triplet as a delegation member of the class-0 vault FVT (XE_AdmitDelegationMember \
            \ — requires the sub-scores' fvt-links BAR, i.e. unstaked) + flip delegation on + record DSA|Agency. \
            \ Does NOT stake or gate: the deep DPDC custody transfer of the operator's stake needs the caller's \
            \ guard registered in DPDC-T's IMP, which is P|TS (Talos) — so the Talos flow performs the stake under \
            \ P|TS after this admit, then calls UEV_OpenGate as the terminal atomic check (a short stake reverts the \
            \ whole open). P|UEV_IMC + DSA|C>OPEN-AGENCY. Bills GAS|OPEN-AGENCY. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. DSA|C>OPEN-AGENCY validates the vault \
            \ template and the fee range; the OPERATOR's account ownership is enforced \
            \ downstream in FVT|XE>ADMIT-DELEGATION, which its own @doc already said. Stated \
            \ here too, because the canon requires the route to be written in the FUNCTION. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>OPEN-AGENCY patron executor fvt-id score-entity-id fee-per-mille)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (RPS.XE_AdmitDelegationMember fvt-id score-entity-id executor)
                ;;ONE AGENCY PER OPERATOR PER VAULT, EVER — the anti-respawn gate. Reopening a
                ;;closed agency cannot reach here (admission requires all three fvt-links BAR and
                ;;they never clear), so this is an absolute refusal rather than a "unless closed"
                ;;exception.
                ;;
                ;;WHY IT MATTERS MORE THAN TIDINESS: every admit mints three PERMANENT fvt-links
                ;;and a ScoreEntityLink row, and the vault's score-entity count is exactly what
                ;;CC_OpenAgency's own stake leg scans (RPS::URH_FvtEnabledScoreEntityIdsForFvt).
                ;;Unchecked, one account could make every future open dearer for everybody,
                ;;permanently and for free. It does not make spam impossible -- N accounts buy N
                ;;agencies -- it removes the ZERO-COST path where one account recycles forever.
                ;;
                ;;DELIBERATELY *AFTER* THE ADMIT, and the order is load-bearing. Placed before it,
                ;;this check SHADOWED `FVT|XE>ADMIT-DELEGATION`'s structural ones for any operator
                ;;who already had an agency -- `dsa-grand-tour.repl` <<GT-03>> caught it, and that
                ;;test exists to pin a REPAIR (the triplet-existence enforce was once unreachable
                ;;for every input). A shadowed gate is indistinguishable from an absent one, so a
                ;;check that hides an older one is not free even when both abort the same
                ;;transaction. Running second costs nothing: the whole transaction reverts either
                ;;way, and `WI_OperatorAgency` below is an `insert`, so a duplicate key is refused
                ;;by the table even if this enforce were ever removed.
                (enforce (not (URC_DsaOperatorHasAgency fvt-id executor))
                    "This account already has an agency on this vault. Reopen it instead of opening a second.")
                (RPS.XE_SetMemberDelegation fvt-id score-entity-id true)
                (WI_Agency fvt-id score-entity-id (UDC_DSA|Agency executor fee-per-mille 0 DSA_UPTIME_FULL fvt-id score-entity-id))
                ;;THE REUSE INDEX. The pool is read from the entity's ANCHOR rung rather than
                ;;passed: admission has just proven the anchor carries one
                ;;(FVT|XE>ADMIT-DELEGATION enforces `anchor-aqpool != BAR`), so it is the
                ;;authoritative answer and cannot disagree with what was actually admitted.
                ;;
                ;;`URC_ScoreEntityAnchorId` SINCE PureV39, where this read SILVER directly. For a
                ;;triplet it still resolves silver -- same row, same value. For a SINGLE-score
                ;;agency the old spelling bare-read SCR|T|Triplet for a row that does not exist,
                ;;so the index write aborted AFTER the member had been admitted and delegation
                ;;flipped on: the whole open reverted, which is safe, but the reason named a
                ;;triplet table the operator never asked for.
                ;;MODREF, NOT A DOT CALL. A dot call pins the callee's code at THIS module's
                ;;deploy time -- `_dotpin.py` caught exactly that here. The modref binds through
                ;;the interface instead, so AQP-SCORE can be redeployed without stranding DSA.
                (let ((ref-SCR:module{AcquisitionScoresV12} AQP-SCORE))
                    (WI_OperatorAgency fvt-id executor
                        (UDC_DSA|OperatorAgency score-entity-id
                            (ref-SCR::UR_SCR|ScoreAqpoolLink
                                (ref-SCR::URC_ScoreEntityAnchorId score-entity-id))
                            fvt-id executor)))
                ;; mirror the operator + fee onto the FVT member so the inject settle can apply the fee split locally
                (RPS.XE_SetAgencyFee fvt-id score-entity-id executor fee-per-mille)
                (URCi_OpenAgency patron [score-entity-id])
            )
        )
    )
    (defun C_RecomputeCapture:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string score-entity-id:string)
        @doc "EXECUTORLESS BY DESIGN (canon 2.2, 2026-09-22): DSA|C>RECOMPUTE-CAPTURE validates \
            \ that the template is active and the score entity is a delegation member, and \
            \ proves NO account. It recomputes a DERIVED aggregate from stored weight and the \
            \ oracle entry -- idempotent truth-restoration, paid for by the patron -- so it is \
            \ deliberately permissionless, the same disposition 03_AQP's anchor syncs and \
            \ DALOS|C_UpdateEliteAccount carry. Neither parameter is an account: <fvt-id> and \
            \ <score-entity-id> are entities, so there is no executee either. \
            \ \
            \ Permissionless: recompute an agency's capture from its CURRENT quintessence (after a delegator \
            \ stake/unstake changed Q), PRESERVING the stored oracle-ts (a stake must not refresh oracle freshness). \
            \ P|UEV_IMC + DSA|C>RECOMPUTE-CAPTURE. Bills GAS|RECOMPUTE-CAPTURE."
        (P|UEV_IMC)
        (with-capability (DSA|C>RECOMPUTE-CAPTURE patron fvt-id score-entity-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (XI_ApplyCapture fvt-id score-entity-id (RPS.UR_FVT-SEL|OracleTs fvt-id score-entity-id))
                (URCi_RecomputeCapture patron [score-entity-id])
            )
        )
    )

)

;; --- tables for 08_DSA.pact (6 defined) ---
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

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact ============
;; net: v1   ·   dev: v1   ;; NEW MODULE 2026-10-29. Never deployed, so its interface stays V1.
;; Deploy: load THIS file — interface + module ship together.
;; ==============================================================================
;; AQP-EVCT — REWARD EVICTION. The FVT owner collects FOR their stakers.
;;
;; A collect is triggered by the beneficiary: `CC_Collect` opens with
;; `CAP_EnforceAccountOwnership executor`, because only the claimant may trigger
;; its own claim. An EVICTION is the same operation triggered by the FVT OWNER on
;; the beneficiary's behalf — a benevolence, paid for by the owner.
;;
;; IT RUNS THE SAME CODE, NOT A COPY. `AQP-FVT::XE_EvictDrip` and
;; `XE_EvictPay` call `XI_CollectDrip` / `XI_CollectPay` — the phase functions
;; extracted out of `CC_Collect` on the same day — so a beneficiary receives
;; exactly what a self-collect would have paid them. That is a property of the
;; call graph, not of a test.
;;
;; WHAT MADE IT POSSIBLE AT ALL. The triplet reward ladder used to coil as the
;; <collector>, and a coil's first leg transfers OUT of the coiler, so
;; `C_Transfer` enforces its ownership. An eviction has no beneficiary signature,
;; so the ladder was reachable by the beneficiary alone. It now coils as
;; `AQP|SC_NAME` through `ATSU::XB_Coil`, whose ownership the AQP
;; remote-governor guard satisfies. Owner's framing: "we could, with the creation
;; of the reward eviction mechanic and module, to also change how CC_Collect
;; itself handles the triplet rewards ... This way we would have a common core."
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHAT IT DOES *NOT* DO, each a ruling rather than an omission
;; ──────────────────────────────────────────────────────────────────────────────
;;   · NO FREEZE. Owner, 2026-10-29: "evict rewards doesn't need freeze, because
;;     it is simply a collect rewards triggered by the pool owner instead of the
;;     beneficiary. there is no reason to freeze the pool." Contrast AQP-VCT,
;;     which freezes for a whole-pool unwind.
;;   · NO SCORE CHANGE. "Eviction has nothing to do with score, its just sending
;;     the rewards." It DOES refresh a stale deb, because a collect does — that
;;     is PHASE 6 inside the shared core, not a score delta.
;;   · NO FORCED-FIX PENALTY. `XE_EvictPay` ZEROES the count instead of billing
;;     it: with an automaton evicting daily a user might never self-collect, so an
;;     accumulating penalty would grow unpayable and a deterrent would become a
;;     trap. The charge still bites the user who is unstaled by an inject and
;;     then collects for themselves.
;;   · NO ZERO LEGS. "0 reward simply means there is nothing to collect" — the
;;     plan reader emits only positive legs and the entrypoint re-checks, so a
;;     slice that has gone stale REFUSES rather than paying to move nothing.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; THREE SHAPES, AND WHICH ONE THE CLIENT USES — owner, 2026-10-30
;; ──────────────────────────────────────────────────────────────────────────────
;; One leg is (beneficiary × score-entity × reward-lane) with `fvt-id` constant.
;; `URHC_BuildEvictPlans` emits exactly one object per leg, and the three
;; entrypoints differ only in how many of those legs one transaction carries:
;;
;;   CC_FullEvictRewards     ALL legs, ONE transaction. Scans on chain, so it
;;   AA_FullEvictRewards     takes no plan. THE DEFAULT THE UI TRIES FIRST —
;;                           "if it fits it is what would be executed." Bounded
;;                           by the node gas meter, which is why the other two
;;                           exist.
;;
;;   CC_EvictSingleReward    ONE leg, ONE transaction. WHAT THE UI FALLS BACK TO
;;   AA_EvictSingleReward    when Full does not fit, and the owner's preferred
;;                           shape: "you can see instantly if there are 120 tx
;;                           constructed there are 120 legs." The transaction
;;                           count IS the leg count, no packing loop, and no
;;                           single transaction can approach the ceiling — safe
;;                           BY CONSTRUCTION rather than by measurement.
;;
;;   CCp_EvictMultiRewards   N legs per transaction, packed toward the 2,000,000
;;   AAp_EvictMultiRewards   limit. FEWER transactions, at the cost of a
;;                           construct-measure-resize loop. Owner: "I would keep
;;                           that only for demonstration purposes" — reachable by
;;                           a UI toggle, not the default.
;;
;; So the client's decision tree is: try Full; if the gas model refuses it, fan
;; out Single, one per plan entry; and offer Multi behind a switch for anyone who
;; wants the smaller transaction count.
;;
;; WHAT IS ORDER-DEPENDENT IN A FAN-OUT, and it is only one thing: THE DUST. The
;; last claimant on a lane sweeps the remainder, so whichever transaction lands
;; last on a lane receives it. The lane still ends at zero and the total is
;; unaffected — and this IS the ruling (2026-10-29): dust to the royalty sink if
;; the pair has one, "if not, to the last beneficiary".
;;
;; A REFUSED LEG IS NOT A LOST LEG either. Every entrypoint re-checks the
;; claimable, so a leg collected between the read and the send refuses and moves
;; nothing; a re-read returns only what is left. Firing N at once must expect
;; some to bounce.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHY THE MULTI SLICE IS PARALLEL ARRAYS RATHER THAN OBJECTS
;; ──────────────────────────────────────────────────────────────────────────────
;; A slice is four parallel arrays. They are PRIMITIVE arrays deliberately: an
;; `object{Schema}` argument would have to live in `AcquisitionSchemasV8`, whose
;; bump cascades through nine modules. Parallel arrays need no shared schema, and
;; the objects are built inside this module where the schema is local. It is also
;; the shape `AQP-VCT::CCp_BatchVacateTrueFungible` already uses.
;;
;; The UI dirty-reads `URHC_BuildEvictPlans` (or `URHC_BuildEvictSlicePlan` for
;; ready-made arrays), splits into gas-bounded slices, and fires them in PARALLEL
;; — legs are order-independent, and block execution is serial, which is the same
;; reasoning AQP-VCT records for its batches. Being a LIVE read, a re-read after a
;; partial run returns only what is left.
;; ==============================================================================

;; AcquisitionRewardEvictionV3: already deployed and unchanged -- see LIVE_INTERFACES


(module AQP-EVCT GOV
    @doc "Reward eviction for an AQP FVT: the owner collects on behalf of every staker carrying a \
        \ positive claimable. Owns no table, holds no custody and performs no write of its own -- \
        \ every leg is a forward call into AQP-FVT's eviction surface, which runs the SAME phase \
        \ functions a self-collect runs. See the file header for the rulings it implements."

    ;;{0}  IMPLEMENTERS
    (implements OuronetPolicyV2)
    (implements AcquisitionRewardEvictionV3)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    (defconst GOV|MD_EVCT (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV () (compose-capability (GOV|EVCT_ADMIN)))
    (defcap GOV|EVCT_ADMIN () (enforce-guard GOV|MD_EVCT))
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    (defconst P|I (P|Info))
    ;;{P2}  schemas
    ;;{P3}  tables
    (deftable P|T:{OuronetPolicyV2.P|S})                          ;;Key = <Policy-Name>
    (deftable P|MT:{OuronetPolicyV2.P|MS})                        ;;Key = module P|I singleton
    ;;{P4}  capabilities
    (defcap P|EVCT|CALLER ()
        true
    )
    ;;NO REMOTE-GOV CAPABILITY HERE, deliberately. AQP-VCT needs one because it sends assets
    ;;OUT of AQP|SC_NAME itself. This module never touches custody: every payout leg runs inside
    ;;AQP-FVT::XE_EvictPay, under AQP-FVT's own P|FVT|REMOTE-GOV grant. So there is nothing to
    ;;register on AQP-POOL's policy table and NO governor rotation on AQP|SC_NAME is required --
    ;;which is the single most expensive step a new AQP module can otherwise incur, since that
    ;;rotation REPLACES the guard set and a botched one would strip collect and vacate of their
    ;;vault authority too.
    (defcap P|EVCT|RECIPE ()
        @doc "Eviction recipe: the forward calls into AQP-FVT's eviction surface (P|EVCT|CALLER) and \
            \ this module's own SECURE. No custody leg, so no remote governor -- see above."
        (compose-capability (P|EVCT|CALLER))
        (compose-capability (SECURE))
    )
    ;;{P5}  functions
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        ;;DEFAULT ADDED 2026-09-14 (owner ruling). This was a bare `read`, which RAISES
        ;;`No value found in table <M>_P|MT for key: InterModulePolicies` when the row does not
        ;;exist -- i.e. before ANY module has registered. P|UEV_IMC is built on this, so in that
        ;;window the inter-module gate answered with a raw table error naming a row key instead of
        ;;refusing cleanly. Surfaced by the X-01 repair, which removed the harness registration
        ;;that had been creating the row as a side effect.
        ;;
        ;;The default is the module's OWN SECURE capability guard, which is exactly what
        ;;P|A_AddIMP already seeds the row with. So reader and writer now agree on what an
        ;;unregistered policy list contains, and the gate's answer is the same before and after
        ;;the first registration: satisfiable only from inside this module.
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
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|EVCT_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    ;;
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|EVCT_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    ;;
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
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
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
        @doc "Post-deploy: EVCT SECURE on AQP-FVT's IMP, so the XE_EvictDrip / XE_EvictPay forward \
            \ calls pass P|UEV_IMC. \
            \ \
            \ THAT IS THE WHOLE REGISTRATION, and the shortness is the point. This module reads RPS \
            \ through unprotected readers (no IMP needed), never touches TFT/DPOF/DPDC-T, and never \
            \ sends from AQP|SC_NAME -- so unlike AQP-VCT it needs no entry on AQP-POOL's policy \
            \ table and no governor rotation. IGNIS is collected by the Talos wrapper, as AQP-VCT's \
            \ is, so no IGNIS IMP either."
        (let
            (
                (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                ;;
                (dg:guard (create-capability-guard (SECURE)))
            )
            (ref-P|FVT::P|A_AddIMP dg)
        )
    )

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    (defcap SECURE ()
        true
    )
    ;;{C3}  Ownership
    (defcap EVCT|C>EVICT-MULTI
        (evictor:string fvt-id:string beneficiaries:[string] score-entity-types:[integer]
         score-entity-id-lst:[string] reward-dptf-ids:[string])
        @doc "One eviction SLICE. Validates the slice shape and the FVT owner, then composes the \
            \ recipe. \
            \ \
            \ IT DOES NOT VALIDATE THE CLAIMABLES, and that is not an oversight -- the entrypoint \
            \ does, because the figure it must check is a PROJECTION including stream time vested to \
            \ now (RPS::URC_LiveClaimable), and a capability body is the wrong place for a per-leg \
            \ fold over a list whose length the UI chose. The refusal belongs where the slice is, \
            \ and a CC_ may enforce."
        @event
        (CAP_EvctFvtOwner fvt-id)
        (UEV_EvictSliceShape beneficiaries score-entity-types score-entity-id-lst reward-dptf-ids)
        (compose-capability (P|EVCT|RECIPE))
    )
    (defcap EVCT|C>EVICT-SINGLE (evictor:string fvt-id:string)
        @doc "ONE LEG, ONE TRANSACTION -- the default path for an FVT too large to evict whole. \
            \ Owner-gated identically to its siblings; no slice shape to validate, because there is \
            \ no array to be ragged. \
            \ \
            \ WHY A SEPARATE CAPABILITY RATHER THAN EVICT-MULTI WITH ONE ELEMENT. The @event is the \
            \ reason: a campaign of 120 single-leg transactions emits 120 EVICT-SINGLE events, and an \
            \ auditor reading the chain can count legs without reconstructing array lengths out of a \
            \ MULTI event. The owner's point about legibility holds on chain as well as in the UI."
        @event
        (CAP_EvctFvtOwner fvt-id)
        (compose-capability (P|EVCT|RECIPE))
    )
    (defcap EVCT|C>FULL-EVICT (evictor:string fvt-id:string)
        @doc "Whole-FVT eviction in ONE transaction -- the convenience path for a small FVT, scanning \
            \ its own legs rather than taking a fed slice. Owner-gated identically; the gas meter is \
            \ the real ceiling, which is why the sliced entrypoint exists at all."
        @event
        (CAP_EvctFvtOwner fvt-id)
        (compose-capability (P|EVCT|RECIPE))
    )

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Compute [UC/UCv]
    (defun UC_CeilDiv:integer (numerator:integer denominator:integer)
        @doc "Ceiling division, for sizing N slices over a leg count."
        (if (<= denominator 0)
            0
            (if (= 0 (mod numerator denominator))
                (/ numerator denominator)
                (+ 1 (/ numerator denominator))
            )
        )
    )
    (defun UC_EvictBulkArrays:object (paid:[object])
        @doc "Collected `{beneficiary, lane, amount}` rows -> the three parallel arrays \
            \ `TFT::C_MultiBulkTransfer` takes: {id-lst, executee-array, transfer-amount-array}. \
            \ One OUTER element per reward lane; the inner lists are that lane's receivers and \
            \ their amounts. \
            \ \
            \ IT MERGES BY DESTINATION, AND THAT IS NOT AN OPTIMISATION. `DPTF|C>X-BULK-TRANSFER` \
            \ runs `UEV_IzUnique` over its receiver list and REFUSES a repeat. One beneficiary \
            \ holding two score entities on the same lane is two legs and ONE receiver -- the \
            \ normal case, not a corner: measured on SubsidiaryTreasury, 27 positions pay 7 \
            \ accounts. Feeding the raw per-leg list would fail every eviction on every \
            \ aggregator where anyone holds two scores. \
            \ \
            \ THE SAME SHAPE MISMATCH THE VACATE PATH HIT, and it is worth naming because the \
            \ symptom was identical: a leg is keyed on (beneficiary, score-entity, lane) because \
            \ the booking is per score entity, while a transfer is addressed by ACCOUNT. \
            \ `UC_VacateMergeIntRowsByDestination` exists for the same reason. \
            \ \
            \ AMOUNTS ARE SUMMED, NEVER LAST-WINS. A merge that overwrote would pay one of the \
            \ two legs and silently drop the other, after BOTH had been booked as paid -- a \
            \ claimable consumed and the tokens never sent. \
            \ \
            \ ORDER IS FIRST-SEEN, for lanes and for receivers within a lane, so the arrays are a \
            \ deterministic function of the plan and a test can assert them."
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
        @doc "First-seen-order distinct beneficiaries owed something on one lane."
        (fold
            (lambda (acc:[string] row:object)
                (let ((b:string (at "beneficiary" row)))
                    (if (or (!= (at "lane" row) lane) (contains b acc)) acc (+ acc [b]))))
            []
            paid)
    )
    (defun UC_EvictLaneAmounts:[decimal] (lane:string paid:[object])
        @doc "Per-receiver TOTALS on one lane, in the order `UC_EvictLaneReceivers` returns them. \
            \ Summed across every leg crediting the same account -- see `UC_EvictBulkArrays`."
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
        @doc "Zip four parallel arrays into leg objects. PURE -- the shape check is UEV_EvictSliceShape's \
            \ job and the caller has already run it, so this does no validation and reads nothing. \
            \ Mirrors AQP-VCT::UC_TfLegsFromParallelArrays: the arrays cross the module boundary \
            \ because a shared OBJECT argument would have to live in AcquisitionSchemasV8, whose bump \
            \ cascades through nine modules. Objects are built HERE, where the shape is local."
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
    ;;{5.3}  Read-Compute [URC/URCv]
    (defun URHC_BuildEvictPlans:[object] (fvt-id:string)
        @doc "HEAVY. Every eviction leg this FVT currently owes: one row per \
            \ (beneficiary x score-entity x reward-lane) with a POSITIVE claimable, as \
            \ {beneficiary, score-entity-type, score-entity-id, reward-dptf-id, pool-id, claimable}. \
            \ \
            \ THE TRIPLE DOES NOT EXIST AS A TABLE, so it is composed from the two readers that do: \
            \ RPS::URHC_BuildInjectScorePlans gives score-entities x enabled reward lanes (with the \
            \ score-entity-TYPE already resolved, which is why it is used instead of the id-only \
            \ reader), and RPS::URH_FvtPresentUsers gives the beneficiary set. \
            \ \
            \ THE PRESENT-USER SET IS A SUPERSET and its own doc says so: 'Stale true rows are \
            \ harmless (consumer no-ops on zero-weight)'. The claimable filter is what makes it \
            \ exact here, so no caller has to know that. \
            \ \
            \ FILTERED ON URC_LiveClaimable, NOT on the stored claimable, and the difference matters: \
            \ LiveClaimable is a PROJECTION that includes stream time vested up to now, so a lane \
            \ carrying a live stream is included at the value the drip is about to realise. Filtering \
            \ on the pre-drip figure would silently skip exactly the streamed lanes an eviction \
            \ exists to clear. \
            \ \
            \ `/local` ONLY in practice: three nested scans plus a point read per leg. The UI reads \
            \ this, slices it and fires the slices in parallel. Being a LIVE read, a re-read after a \
            \ partial run returns only what is left -- the same property AQP-VCT's inventory readers \
            \ rely on."
        (let
            (
                (users:[string] (RPS.URH_FvtPresentUsers fvt-id))
                (plans:[object{AcquisitionSchemasV8.FVT|SettleScorePlan}]
                    (RPS.URHC_BuildInjectScorePlans fvt-id))
            )
            (filter
                (lambda (leg:object) (> (at "claimable" leg) 0.0))
                (fold
                    (lambda (acc:[object] plan:object{AcquisitionSchemasV8.FVT|SettleScorePlan})
                        (+ acc
                           (let
                               (
                                   (set-type:integer (at "score-entity-type" plan))
                                   (set-id:string    (at "score-entity-id" plan))
                                   (lanes:[string]   (at "reward-dptf-ids" plan))
                               )
                               (let
                                   (
                                       (pool-id:string (AQP-FVT.URC_CollectPoolId set-type set-id))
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
                                                          (RPS.URC_LiveClaimable u fvt-id pool-id set-type set-id lane)}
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
    (defun URHC_EvictLegCount:integer (fvt-id:string)
        @doc "HEAVY. How many legs an eviction of this FVT would run -- the UI's preflight for sizing \
            \ slices. Same scan as URHC_BuildEvictPlans; call that one if the rows are wanted too."
        (length (URHC_BuildEvictPlans fvt-id))
    )
    (defun URH_EvictInventory:object (fvt-id:string)
        @doc "HEAVY. The eviction inventory as {legs, leg-count} -- the single dirty read a client \
            \ needs. Bare object by design: a module-defined schema could not be declared on this \
            \ module's interface, and AQP-VCT's URH_Vacate*Inventory readers answer the same shape."
        {"legs"      : (URHC_BuildEvictPlans fvt-id)
        ,"leg-count" : (URHC_EvictLegCount fvt-id)}
    )
    (defun URHC_BuildEvictSlicePlan:object (fvt-id:string slice-count:integer)
        @doc "HEAVY. The inventory already PARTITIONED into <slice-count> disjoint slices, each as the \
            \ four parallel arrays CCp_EvictMultiRewards takes -- so a client loops rather than reshaping. \
            \ Mirrors AQP-VCT::URHC_BuildVacateSlicePlan, whose UI contract is written out in \
            \ README_VACATE_UI.md. \
            \ \
            \ SLICE SIZE IS THE CALLER'S, and it should come from SIMULATION rather than from a \
            \ constant: a triplet lane costs roughly 180,000 gas of ATS hops per leg while a plain \
            \ DPTF lane costs a fraction of that, so one number cannot serve both. FVT|C>SWEEP-DRAIN \
            \ records the same rule -- 'the UI sizes the real chunk by simulation, the node gas meter \
            \ is the real enforcement'."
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
        @doc "IGNIS ifp of one eviction slice: the sum of what each leg's collect costs. \
            \ \
            \ IT REUSES AQP-RPSC::URCi_CollectFull, PER LEG, with the BENEFICIARY as collector -- \
            \ which is only correct because that reader gained a <collector> parameter on 2026-10-29. \
            \ Before that it read <patron> for both roles, so an eviction preview would have quoted \
            \ the OWNER's claimable, the owner's triplet lane split and the owner's forced-fix count \
            \ for every leg. Eviction is the first operation where the two accounts are never the \
            \ same, which is how that defect was found. \
            \ \
            \ RESIDUAL, stated because the collect preview states its own: URCi_CollectFull is exact \
            \ for un-streamed or already-settled lanes and can shift a transfer tier on a lane with a \
            \ live stream, since the payout is read pre-drip. An eviction slice inherits that per leg."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV2} AQP-RPSC)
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
        @doc "IGNIS ifp of ONE eviction leg -- the whole of what a single-leg transaction costs. \
            \ \
            \ IT IS AQP-RPSC::URCi_CollectFull WITH THE BENEFICIARY AS COLLECTOR -- the SAME reader \
            \ URCi_EvictMultiRewards folds over its legs, so N single-leg quotes sum to the MULTI \
            \ quote for the same N legs. The UI's choice between the two paths is therefore not a \
            \ choice between two numbers for one operation. \
            \ \
            \ NOT WRITTEN AS A DELEGATION, deliberately: having MULTI fold THIS function instead of \
            \ calling RPSC directly would read as the tidier version and would degrade the generated \
            \ price sheet, which walks `ref-MOD::` edges and loses a leg behind an intra-module hop. \
            \ That is measured, not feared -- C_Coil delegating to XB_Coil took the sheet from 93 \
            \ claimed-exact prices to 87 and was reverted for it. Duplication of ONE call, pinned by \
            \ the equality above, is the cheaper trade. \
            \ \
            \ RESIDUAL, inherited and stated: exact for un-streamed or already-settled lanes, and \
            \ able to shift a transfer tier on a lane with a live stream, because the payout is read \
            \ pre-drip."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV2} AQP-RPSC)
            )
            (ref-RPSC::URCi_CollectFull patron beneficiary fvt-id
                score-entity-type score-entity-id reward-dptf-id)
        )
    )
    (defun URCi_FullEvictRewards:decimal (patron:string fvt-id:string)
        @doc "HEAVY. IGNIS ifp of a WHOLE-FVT eviction -- the scan, then URCi_EvictMultiRewards over every \
            \ leg it finds. The figure a client shows before pressing the one-transaction variant."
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
    ;;{5.4}  Validate [UEV/CAP]
    (defun UEV_EvictSliceShape
        (beneficiaries:[string] score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        @doc "The four arrays are PARALLEL, so they must be the same length, and a slice must not be \
            \ empty. An unequal set would silently truncate at the shortest -- paying some legs and \
            \ dropping others with no error -- which is the failure a parallel-array interface has to \
            \ be defended against. An empty slice would bill a transaction that moves nothing, the \
            \ same defect the collect refusal closed."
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
        @doc "Eviction requires tx-sender ownership of the FVT's canonical owner konto. The eviction IS \
            \ the owner's benevolence toward their stakers, and they pay the IGNIS for it, so the \
            \ owner is the only account that may trigger one. \
            \ \
            \ Mirrors AQP-VCT::CAP_VctVacatePoolOwner, which gates a pool unwind on the pool's owner \
            \ konto the same way."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-RPS:module{AcquisitionRewardPerShareV13} RPS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        )
    )
    ;;{5.6}  Aux/X
    ;; [XI]
    ;;Protection: Class 3 — Custom: P|EVCT|RECIPE
    (defun XI_EvictLegs:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string legs:[object])
        @doc "The eviction CONSUMER: drip then pay, per leg, through AQP-FVT's eviction surface. \
            \ Empty legs -> empty cumulator, so a caller cannot bill for nothing. \
            \ \
            \ NO ENFORCE HERE -- an XI_ must not, and the claimable refusal already ran in the \
            \ entrypoint. NO CUSTODY either: every transfer and every coil happens inside \
            \ XE_EvictPay, under AQP-FVT's own remote-governor grant, which is why this module needs \
            \ no governor of its own. \
            \ \
            \ PER-LEG RE-READ IS LOAD-BEARING. XE_EvictPay recomputes the payout from live state for \
            \ every leg, so two legs on the SAME reward lane each see the available-rewards figure the \
            \ previous one left. Hoisting that read and subtracting a batch total would be wrong \
            \ exactly when a slice carries two beneficiaries of one lane -- which is the normal case."
        (require-capability (P|EVCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV8} AQP-FVT)
                    ;;LADDER LEGS CANNOT BE BULKED -- they MINT through ATS hops rather than
                    ;;transferring, with per-beneficiary split amounts, so no receiver list
                    ;;expresses them. The predicate lives in AQP-FVT beside the branch it
                    ;;mirrors; see URC_EvictLegIsLadder.
                    (ladder:[object]
                        (filter (lambda (leg:object)
                                    (ref-FVT::URC_EvictLegIsLadder fvt-id
                                        (at "score-entity-type" leg) (at "reward-dptf-id" leg)))
                                legs))
                    (plain:[object]
                        (filter (lambda (leg:object)
                                    (not (ref-FVT::URC_EvictLegIsLadder fvt-id
                                        (at "score-entity-type" leg) (at "reward-dptf-id" leg))))
                                legs))
                )
                ;;ONE PLAIN LEG IS NOT WORTH A BULK. A multi-bulk of a single receiver carries
                ;;list overhead for nothing, and CC_EvictSingleReward is exactly that case -- it
                ;;reaches here with a one-element list. So the single-leg shape keeps the path it
                ;;has always had, byte for byte: it joins the ladder legs on the per-leg route.
                ;;
                ;;THE TWO ROUTES ARE SELECTED BY PARTITIONING THE LEGS, NOT BY TWO CALL SITES, and
                ;;that is deliberate rather than tidy. Both the ladder legs and the lone plain leg
                ;;take the IDENTICAL per-leg path, so expressing it once keeps the
                ;;`ref-FVT::XE_EvictPay` edge in THIS function's body -- which the generated price
                ;;sheet depends on. `_ignis_price_sheet.py` resolves an op's billing legs at DEPTH
                ;;3 and escalates only when depth 3 finds NOTHING; a delegating helper here pushed
                ;;`UC_IgnisPrice "AQP-FVT|CC_Collect"` to depth 4, so the row still "resolved" --
                ;;partially -- and the published floor for CC_EvictSingleReward and
                ;;CCp_EvictMultiRewards fell from 57 to 6. Measured, and caught by the gate. See
                ;;FINDINGS-2026-11-08.md F7: the same shape as `C_Coil` delegating to `XB_Coil`,
                ;;which took the sheet from 93 exact prices to 87 and was REVERTED for it.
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
    ;;Protection: Class 3 — Custom: P|EVCT|RECIPE
    (defun XI_EvictPlainLegsBulked:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string legs:[object])
        @doc "Book every leg IN ORDER, then pay all of them in ONE multi-bulk transfer. \
            \ \
            \ WHY A `fold` AND NOT A `map` OVER HOISTED READS. The obvious bulking -- read every \
            \ payout, transfer once, then book -- is WRONG, and wrong in the direction that pays \
            \ people less without failing. `URC_CollectClaimableRewards` carries a LAST-CLAIMANT \
            \ SWEEP: when a lane's unclaimed count reaches 1, the final claimant receives the \
            \ entire remaining available-rewards, dust included. PHASE 3 decrements that count as \
            \ each leg books. Reading all the payouts first shows every leg a count that never \
            \ reaches 1, so nobody sweeps and the lane's remainder is stranded in the vault \
            \ permanently. The panel states the consequence from the other side: *\"whichever \
            \ payment lands last on a lane also sweeps its dust\"*. \
            \ \
            \ So the legs are still processed ONE AT A TIME AND IN ORDER -- drip, read, book -- \
            \ exactly as the unbulked path does. The fold threads the amounts out; only the \
            \ MOVEMENT is deferred. This module's own doc warned of the same hazard for the \
            \ unbulked path: *\"Hoisting that read and subtracting a batch total would be wrong \
            \ exactly when a slice carries two beneficiaries of one lane -- which is the normal \
            \ case.\"* \
            \ \
            \ THE TOTAL IS THEREFORE IDENTICAL to the per-leg path, leg for leg, sweep included. \
            \ That is the property the equivalence test asserts, and it is the only thing that \
            \ makes this change safe to ship."
        (require-capability (P|EVCT|RECIPE))
        (let
            (
                ;;NO `ref-IGNIS` HERE. It was bound and never used once the cumulator
                ;;concatenation moved up into `XI_EvictLegs` -- a resolved modref read by nothing,
                ;;which `_conformance.py`'s dead-modref-binding rule is there to catch.
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV8} AQP-FVT)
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
                                ;;DRIP FIRST, as the unbulked path does: a streamed lane reads
                                ;;zero before its drip, so the amount must be taken after it.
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
                    ;;THE DUST GOES OUT WITH THE PAYMENT, on a whole-aggregator run only.
                    ;;
                    ;;After a full evict every positive leg has been paid, so whatever remains in
                    ;;a lane's `available-rewards` is unassigned -- flooring remainder that the
                     ;;NO DUST BRANCH HERE ANY MORE -- REMOVED 2026-11-09 WHEN S1 LANDED.
                    ;;
                    ;;B2 shipped an eviction-only dust sweep (`XE_EvictSweepLaneDust`) because the
                    ;;core's own last-claimant sweep was UNREACHABLE: a staked holder was never
                    ;;retired from the claimant set, so the count never fell to 1. Measured over
                    ;;three injection rounds on a two-claimant lane: 1e-24, carried, then 2e-24.
                    ;;
                    ;;S1 FIXED THE COUNT, SO THE CORE SWEEP NOW FIRES -- including during an
                    ;;eviction, where the last leg paid on a lane is by construction the last leg
                    ;;owed. Keeping both would leave TWO mechanisms zeroing one row by different
                    ;;routes, which is exactly the pair that drifts. SPEC-UNIFIED-2026-11.md said so
                    ;;in advance: "Delete `XE_EvictSweepLaneDust` only when S1 lands".
                    ;;
                    ;;AND IT WAS REMOVED ON EVIDENCE, NOT ON THE PLAN. A mutation round with all the
                    ;;new code in place replaced the sweep's return with 0.0 and `modules/
                    ;;EVICT-BULK.repl` STAYED GREEN -- the lane still closed at exactly 0.0, which
                    ;;is the core sweep doing the work. A branch whose removal changes no assertion
                    ;;is either untested or redundant; here it is redundant, and the suite that
                    ;;proves the lane closes is the proof.
                    (arr:object (UC_EvictBulkArrays paid))
                )
                ;;ONE CALL FOR EVERY LANE, AND IT RUNS INSIDE AQP-FVT. `C_MultiBulkTransfer`
                ;;takes a list of tokens with a receiver list each, so an aggregator paying two
                ;;lanes sends ONE transfer leg rather than two.
                ;;
                ;;THE CUSTODY STAYS WHERE IT ALREADY IS. This module holds no remote-governor
                ;;capability on purpose -- see `P|EVCT|RECIPE` -- because every payout leg runs
                ;;inside AQP-FVT under its own `P|FVT|REMOTE-GOV`. Calling TFT directly from here
                ;;would have meant registering a governor for AQP-EVCT and ROTATING the guard set
                ;;on AQP|SC_NAME, which that note calls the single most expensive step a new AQP
                ;;module can incur, and whose botched form strips collect and vacate of their
                ;;vault authority. A gas saving is not worth buying with that.
                (ref-FVT::XE_EvictBulkPay patron evictor fvt-id
                    (at "executee-array" arr) (at "id-lst" arr) (at "transfer-amount-array" arr))
            )
        )
    )
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ()
        @doc "The empty cumulator -- an operation that moved nothing and must bill nothing."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 "" false [])
        )
    )
    ;;{5.7}  User [A/C]
    ;; [C]   client
    (defun CCp_EvictMultiRewards:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        @doc "ONE EVICTION SLICE -- a fed slice of a UI-sliced campaign. The client dirty-reads \
            \ URHC_BuildEvictPlans (or URHC_BuildEvictSlicePlan for ready-made arrays), splits into \
            \ disjoint gas-bounded slices and fires them in PARALLEL: legs are order-independent, and \
            \ block execution is serial, which is the same reasoning AQP-VCT records for its batches. \
            \ \
            \ THE CLAIMABLE REFUSAL IS HERE, not in the capability, and not in the XI_. It must run \
            \ on URC_LiveClaimable -- a projection INCLUDING stream time vested to now -- because a \
            \ streamed lane reads zero before its drip, and refusing on the pre-drip figure would \
            \ reject exactly the streamed evictions that are legitimate. An XI_ must not enforce and \
            \ a capability body is the wrong place for a fold over a caller-sized list, so it lands \
            \ in the CC_, which may. \
            \ \
            \ A STALE SLICE REFUSES RATHER THAN SKIPS. Owner, 2026-10-29: '0 reward simply means \
            \ there is nothing to collect'. If a leg has been collected between the read and the send, \
            \ the whole slice aborts and the client re-reads -- which is recoverable and auditable, \
            \ where a silent skip is neither."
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
                                (> (RPS.URC_LiveClaimable (at "beneficiary" leg) fvt-id
                                        (AQP-FVT.URC_CollectPoolId (at "score-entity-type" leg) (at "score-entity-id" leg))
                                        (at "score-entity-type" leg) (at "score-entity-id" leg) (at "reward-dptf-id" leg))
                                    0.0)
                            )
                            legs
                        )
                    )
                    "Nothing to evict on at least one leg of this slice: re-read the plan and re-slice"
                )
                ;;A SLICE, so NO dust sweep: this run cannot know whether a leg it does
                ;;not carry is still owed, and zeroing a lane there would delete a share.
                (XI_EvictLegs patron evictor fvt-id legs)
            )
        )
    )
    (defun CC_EvictSingleReward:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "ONE LEG, ONE TRANSACTION. The third and smallest of the three eviction shapes, and the \
            \ one a large FVT is actually evicted with. \
            \ \
            \ THE UI FIRES AS MANY OF THESE AS THERE ARE LEGS, which is the whole point (owner, \
            \ 2026-10-30): 'you can see instantly if there are 120 tx constructed there are 120 \
            \ legs.' URHC_BuildEvictPlans returns exactly one object per leg, so the transaction \
            \ count IS the leg count -- no packing loop, no probe-and-resize, and no arithmetic \
            \ between what was read and what was sent. \
            \ \
            \ AND NO SINGLE TRANSACTION CAN APPROACH THE GAS CEILING, which is the structural \
            \ argument for preferring it: one leg is one drip plus one pay, so the campaign is safe \
            \ BY CONSTRUCTION rather than by measurement. The MULTI path has to be measured against \
            \ 2,000,000 and re-measured whenever the data moves. \
            \ \
            \ WHAT IS ORDER-DEPENDENT, stated because the UI cannot see it from the plan: the DUST. \
            \ The last claimant on a lane sweeps whatever remains, so whichever of the N transactions \
            \ lands last on a given lane receives it. The total is unaffected and the lane still ends \
            \ at zero -- and this is the owner's own ruling, 2026-10-29: dust goes to the royalty \
            \ sink if the pair has one, 'if not, to the last beneficiary'. \
            \ \
            \ A REFUSED LEG IS NOT A LOST LEG. The claimable enforce below means a leg collected \
            \ between the read and the send refuses; nothing moves, and a re-read returns only what \
            \ is left. Firing N at once must expect some to bounce -- that is the safety property, \
            \ not a failure of the campaign."
        (P|UEV_IMC)
        (with-capability (EVCT|C>EVICT-SINGLE evictor fvt-id)
            (let
                (
                    ;;THE SAME PROJECTION THE MULTI PATH REFUSES ON, and it must be: a streamed lane
                    ;;reads zero before its drip, so refusing on the pre-drip figure would reject
                    ;;exactly the streamed evictions that are legitimate.
                    (claimable:decimal
                        (RPS.URC_LiveClaimable beneficiary fvt-id
                            (AQP-FVT.URC_CollectPoolId score-entity-type score-entity-id)
                            score-entity-type score-entity-id reward-dptf-id))
                )
                (enforce (> claimable 0.0)
                    "Nothing to evict on this leg: it has already been collected, or never accrued")
                ;;ONE LEG THROUGH THE SAME CONSUMER the other two use. XI_EvictLegs already handles
                ;;a one-element list, and its per-leg re-read is what makes a single-leg fan-out
                ;;correct -- every leg recomputes its payout from live state, so N transactions on
                ;;one lane each see what the previous one left.
                (XI_EvictLegs patron evictor fvt-id
                    [ { "beneficiary"       : beneficiary
                      , "score-entity-type" : score-entity-type
                      , "score-entity-id"   : score-entity-id
                      , "reward-dptf-id"    : reward-dptf-id } ])
            )
        )
    )
    (defun CC_FullEvictRewards:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string)
        @doc "WHOLE-FVT eviction in ONE transaction, scanning its own legs. The convenience path for a \
            \ small FVT; a large one must use CCp_EvictMultiRewards, because the node gas meter is the real \
            \ ceiling and this scans before it pays. Mirrors AQP-VCT::CC_FullVacate, which stands in \
            \ the same relation to its CCp_Batch* siblings. \
            \ \
            \ NO CLAIMABLE ENFORCE, and the asymmetry with CCp_EvictMultiRewards is deliberate: the legs \
            \ here come from URHC_BuildEvictPlans in the SAME transaction, which filters on a positive \
            \ claimable, so there is no window for a leg to go stale. The sliced path cannot say that \
            \ -- its arrays were read in an earlier transaction."
        (P|UEV_IMC)
        (with-capability (EVCT|C>FULL-EVICT evictor fvt-id)
            ;;THE WHOLE AGGREGATOR, so the lanes it clears end on exactly zero --
            ;;every positive leg is paid here, which makes the remainder unassigned by
            ;;construction. See XI_EvictPlainLegsBulked.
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

;; ===== 2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact ===================
;; AQP-BOOT — live-chain AQP provisioning helpers.
;; Purpose: one-shot bootstrap writers for score/anchor/pool/fvt infra.
;;
;; HANDOFF PATTERN (mainnet + REPL)
;;   • Each C_StepN_* is intended as its own transaction (or REPL begin-tx block).
;;   • Functions that CREATE entities echo ids in a formatted return string — copy these
;;     into the NEXT step's arguments when steps run on separate txs.
;;   • Functions that WIRE existing entities take explicit id lists (Step 7) so mainnet
;;     ids from prior txs are passed in; REPL uses the same shape with REPL chain ids.
;;   • UDC_Makeid("<Name>") is NOT deterministic from the name alone.
;;     CORRECTED 2026-09-18 -- this line used to read "ids are deterministic from names", and
;;     that is wrong in the dangerous direction. `UDC_Makeid ticker` returns
;;     `<ticker>-<first 12 chars of prev-block-hash>`, so the SAME ticker in a DIFFERENT BLOCK
;;     yields a DIFFERENT id.
;;     THE REPL CANNOT SHOW THIS: the whole suite runs under one `prev-block-hash`, so all 194
;;     fixture ids share a single suffix and recomputing an id in a later tx always matches.
;;     On mainnet, where every transaction is in its own block, it never will.
;;     CONSEQUENCE FOR DEPLOYMENT: an id for an entity created in an EARLIER transaction must be
;;     CARRIED FORWARD from that transaction's output string. Recomputing it with UDC_Makeid is
;;     a silent mis-wiring that no test in this repository can catch. Recomputing is only safe
;;     for an entity created in the SAME transaction (which is why Step 7's pool ids are fine
;;     but its score ids, from Steps 4-6, are arguments).
;;   • Collection asset ids (DHCD-…, DHB-…, OURO-…, LP native ids) are ALWAYS inputs —
;;     never embedded in code; REPL examples live in ;; blocks only.
;;   • Full step chain table: 2_CITIZEN/Stage_02/README_AQP_BOOT.md
;;   • OURO LP user flow: 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/README.md § OURO LP onboarding
;;
;; STEP ORDER — and as of 2026-11-22 THE DEFINITIONS BELOW ARE IN THIS ORDER, so reading the
;; module top to bottom IS the runbook. They were not: the four late steps sat after 14 and the
;; interface declared them in the order they were appended (20, 12b, 15–19, 7b, 8b, 9b), which is
;; the order nothing should ever be run in.
;;
;;   0 → 1 → 2 → 3 → 4 → 5 → 6 → 7 → 7b → 8 → 8b → 9 → 9b → 10 → 11 → 12 → 12b
;;     → 13 → 13a → 13b → 14 → 14b → 15 → 16 → 17 → 18 → 19 → 20
;;
;;   Step 0 — after sovereign AQP modules (ANK, SCR, AQP-POOL, FVT) are deployed: IMC + vault governor.
;;
;; THE SUFFIXED STEPS ARE NOT SUB-STEPS; they are ADDITIVE SIBLINGS of an already-run step, and
;; the suffix is what lets them be inserted without renumbering anything downstream.
;;   7b, 8b, 9b, 12b (2026-10-08) — Steps 7 and 8 HAD ALREADY RUN ON MAINNET. Step 8 minted six
;;     FVT entities and `C_Issue` aborts on a duplicate name, so widening Step 8 would have made
;;     it permanently unrunnable rather than usefully extended; Step 7 likewise already created
;;     its seven pools. An additive step can run NOW, against the chain as it actually is; an
;;     edited one could only run against a chain that no longer exists. Steps 9 and 12 had NOT
;;     run and COULD have been widened -- but 9 already takes 11 arguments and 12 takes nine, and
;;     both are hand-fed from earlier transactions' output strings, so widening them to 17 and 15
;;     would put the new work and the old work in one irreversible paste.
;;     Dependencies: 7b and 8b are independent of each other and of everything else; 9b needs 8b
;;     (and, for StoicPower, 7b); 12b needs 8b. Nothing in that group needs 9 or 12 to have run.
;;   13a, 13b, 14b (2026-11-22) — the DSA ORACLE chain, without which a Custodians agency opens
;;     and then captures NOTHING. external-oracle defaults ON and an agency with no fresh oracle
;;     write captures zero, so Step 14 alone produces a live agency that cannot earn. 13a sets
;;     the two global knobs, 13b registers the vault's oracle guard, 14b is the commissioning
;;     write. Numbered against 13 and 14 rather than 21/22/23 because they belong beside the
;;     steps they complete, and renumbering 15-20 would invalidate every note already written
;;     against those numbers.
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; AcquisitionPoolBootV3: already deployed and unchanged -- see LIVE_INTERFACES


(module AQP-BOOT GOV






    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements AcquisitionPoolBootV3)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_AQP-BOOT                           (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|AQP_BOOT_ADMIN)))
    (defcap GOV|AQP_BOOT_ADMIN ()                       (enforce-guard GOV|MD_AQP-BOOT))
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    ;;{P2}  schemas
    ;;{P3}  tables
    ;;{P4}  capabilities
    ;;{P5}  functions

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;
    (defconst BOOT|SCORE_SILVER:string                  "SilverSnakePower")
    (defconst BOOT|SCORE_BRONZE:string                  "BronzeSnakePower")
    (defconst BOOT|SCORE_GOLDEN:string                  "GoldenSnakePower")
    (defconst BOOT|PRECISION:integer                    6)
    ;;THE CANONICAL DEFAULTS, 2026-10-10. These were 2.0 / 2.0, and that pair is now ILLEGAL on
    ;;both of the rules AQP-SCORE enforces: a sleeping interval of 1.0 does not divide by three
    ;;(`UC_MxSleepIntervalOk`), and 2.0 frozen is below the 3.0 floor that a 2.0 ceiling demands
    ;;(`UC_MxOrderingOk`). Boot produced the only three LP scores on mainnet -- Bronze, Silver and
    ;;Golden SnakePower all carry 2.0/2.0 because of these two lines -- so this is where the wrong
    ;;numbers came from, and changing them here is what stops the next boot reintroducing them.
    ;;Deliberately NOT a reference to AQP-SCORE's CT_MX_* constants: AQP-BOOT is a CITIZEN module
    ;;and reaching into a sovereign module's constants for a value it passes as an ARGUMENT would
    ;;couple a boot script to an internal it does not own.
    (defconst BOOT|MX_FROZEN:decimal                    2.998)
    (defconst BOOT|MX_SLEEPING:decimal                  1.999)
    (defconst BOOT|FVT_OURO_LP_FARM:string              "OuroLpFarm")
    (defconst BOOT|FVT_SUBSIDIARY_TREASURY:string       "SubsidiaryTreasury")
    (defconst BOOT|FVT_CODING_TREASURY:string           "CodingDivisionTreasury")
    (defconst BOOT|FVT_SNAKES_TREASURY:string           "SnakesTreasury")
    (defconst BOOT|FVT_SHARES_TREASURY:string           "CompanySharesTreasury")
    ;;ADDED 2026-09-19. The fifth treasury. C_Step4 creates FOUR core scores and three of them
    ;;had a treasury of their own -- TheCodingDivision, DemiourgosSnakes, DemiourgosShareholder --
    ;;while `Bloodshed` had none, even though C_Step7 attaches it to DHBloodshed and so makes it
    ;;EMPLOYED. An employed score with no FVT link and no reward DPTF aborts every stake at
    ;;05_FVT.pact:1031. Owner ruling 2026-09-19: "staking bloodshed assets determines the pure
    ;;bloodshed score, and we need to be able to earn stuff via that score alone" -- so it earns,
    ;;and it earns through its own class-2 Treasury (the score is NF, and treasuries take SF/NF).
    (defconst BOOT|FVT_BLOODSHED_TREASURY:string "BloodshedTreasury")
    ;;THE THREE LATE ENTITIES, added 2026-10-08. Steps 8/9/12 were written when the boot ladder
    ;;owned every score it wired. Three scores exist that it does not:
    ;;
    ;;  NosferatuDracula  class 4 (DPNF)  pool DHNosferatu     -- issued from the UI
    ;;  WonderCoach       class 3 (DPSF)  pool DHWonderCoach   -- issued from the UI
    ;;  StoicPower        class 1 (DPTF)  pool NONE            -- issued from the UI
    ;;
    ;;Step 7 already attaches the first two to their pools (dh-score-ids[9..10]); what it has
    ;;never had is an FVT for either, so Step 9 could not admit them and their pools would stay
    ;;unstakeable however many aggregators existed. StoicPower has neither pool nor FVT.
    (defconst BOOT|FVT_NOSFERATU_TREASURY:string        "NosferatuTreasury")
    (defconst BOOT|FVT_WONDERCOACH_TREASURY:string      "WonderCoachTreasury")
    (defconst BOOT|FVT_STOICISM_VAULT:string            "StoicismVault")
    (defconst BOOT|POOL_STOICISM:string                 "StoicismPool")
    ;;<=========================================================================>
    ;;  THE VESTA EMISSION VERTICAL -- the four farms that share Vesta emission, and the
    ;;  first score links the three BOOSTER classes have ever had.
    ;;
    ;;  WHY THE BOOSTERS WERE INERT UNTIL NOW. `C_Step3_CreateBoosterAnchorClasses` mints 11
    ;;  anchors across StoaBooster / UnityBooster / VestaBooster and its own doc ends
    ;;  "NEXT=none-for-Steps4-7". Nothing in this repository has ever called
    ;;  `C_CreateScoreBoostClassLink` with any of the three -- grep it. On chain that shows as
    ;;  the three SnakePower classes reading "1 score link -- boosters locked" while these
    ;;  three read none: anchors present, nothing boosted, still revocable. Steps 15 and 17
    ;;  below are where that changes.
    (defconst BOOT|POOL_VESTA:string                    "VestaPool")
    (defconst BOOT|SCORE_UNIFIED_MINING:string          "UnifiedMiningIndex")
    (defconst BOOT|SCORE_VESTA_POWER:string             "VestaPower")
    (defconst BOOT|FVT_VESTA_MINER:string               "VestaMinerVault")
    (defconst BOOT|FVT_VESTA_MAKER:string               "VestaMakerVault")
    ;;UNITY STAKING -- stake the WRAPPED Unity DPTF, earn Vesta. The only place Unity itself
    ;;is a STAKE rather than a reward, and the only score UnityBooster boosts.
    (defconst BOOT|POOL_UNITY:string                    "UnityPool")
    (defconst BOOT|SCORE_UNITY_POWER:string             "UnityPower")
    (defconst BOOT|FVT_UNITY_VAULT:string               "UnityVault")
    ;;THE SILVERSTOA FARM TAKES TWO LP LINES, one per 50/50 pair: SSTOA-Vesta and SSTOA-Unity.
    ;;Two pairs, two LP tokens, two class-0 pools, two scores -- and ONE farm employing both,
    ;;which works because a BoostClass's score-link set is a SET: StoaBooster boosts both.
    ;;ONE POOL AND ONE SCORE, collapsed from two 2026-11-22 (owner). The pair is a SINGLE
    ;;TRIPLE-TOKEN pool, SSTOA-OURO-WSTOA, so there is one LP token -- the same one the
    ;;OuroLpFarm already employs. The earlier `*_VESTA_LP` / `*_UNITY_LP` split assumed two
    ;;separate SSTOA pairs, which do not exist.
    ;;
    ;;THE POOL IS SEPARATE AND THAT IS THE WHOLE POINT. It accepts the SAME LP as the Ouro
    ;;pool, so a holder CHOOSES which farm to stake into; staking is custodial, so the LP
    ;;leaves their account and cannot be in both. The alternative -- a second score on the
    ;;EXISTING pool -- is available in AQP and is exactly what this design exists to avoid;
    ;;see `C_Step18_CreateSilverStoaLpFarm`'s doc.
    (defconst BOOT|POOL_SSTOA_LP:string                 "SStoaLpPool")
    (defconst BOOT|SCORE_SSTOA_LP:string                "SStoaLpPower")
    (defconst BOOT|FVT_SILVER_STOA_LP_FARM:string       "SilverStoaLpFarm")
    (defconst BOOT|FVT_CLASS_FARM:integer               0)
    ;;THE VESTA EMISSION SPLIT -- 6/13/20/27/34 (owner, 2026-11-21). FOUR fractions and a
    ;;REMAINDER, never five fractions: the last share is `amount - (the first four)`, so the
    ;;five parts add to the input EXACTLY by construction rather than by luck. Five independent
    ;;floors would shed dust on every emission for ever with nothing to sweep it -- the same
    ;;reasoning UNITY's own block split uses, and the residue lands on the largest share where
    ;;it is proportionally smallest.
    (defconst BOOT|VESTA_SPLIT_UNITY_VAULT:decimal      0.06)
    (defconst BOOT|VESTA_SPLIT_VESTA_MAKER:decimal      0.13)
    (defconst BOOT|VESTA_SPLIT_STOICISM:decimal         0.20)
    (defconst BOOT|VESTA_SPLIT_OURO_LP:decimal          0.27)
    ;;CLASS CONSTANTS, named rather than written as digits at the call site. The two sovereign
    ;;admission rules disagree about SF/NF (see Step 8's @doc), so the one thing that must not be
    ;;a bare literal is the class.
    ;;  treasury(2) admits score-class 3/4  -- NosferatuDracula(4), WonderCoach(3)
    ;;  vault(1)    admits score-class 1/2  -- StoicPower(1)
    ;;TF-in/TF-out is the case BOTH rules describe identically, so the Stoicism vault does not
    ;;depend on how that dispute is settled; the two treasuries follow the same class the four
    ;;existing ones were issued at.
    (defconst BOOT|FVT_CLASS_VAULT:integer              1)
    (defconst BOOT|FVT_CLASS_TREASURY:integer           2)
    (defconst BOOT|POOL_CLASS_TF:integer                1)

    ;;<---------------------------------------------------------------------->
    ;; CUSTODIANS DELEGATED-STAKING VAULT (Steps 13-14). Added 2026-09-19.
    ;;
    ;; WHY THIS IS A CLASS-0 FVT AND NOT A TREASURY. It was specified as "a DSA Treasury",
    ;; and it behaves like one -- users stake an SFT collection, no LP is involved. But
    ;; 08_DSA.pact:292 refuses anything else outright:
    ;;     (enforce (= (RPS.UR_FVT|FvtClass fvt-id) 0) "DSA vault must be a class-0 FVT")
    ;; and AQP.repl <<AQP-G20b>> pins that refusal for a class-1 vault. The reason is in that
    ;; test's own note: capture arithmetic is denominated in an LP denominator, which classes
    ;; 1 and 2 do not have. Delegation members are then admitted through
    ;; RPS::XE_AdmitDelegationMember with swpair "|" and ghost-tvl 0.0, which SKIPS every LP
    ;; rule and the triplet-category<->fvt-class check. So class 0 is the container; the
    ;; behaviour is vault-like. Same shape as OuroLpFarm, which is the working precedent for
    ;; triplet + MULTIPLET_BASE + quality split.
    (defconst BOOT|FVT_CUSTODIANS_VAULT:string          "CustodiansVault")
    (defconst BOOT|POOL_CUSTODIANS:string               "CustodiansPool")
    (defconst BOOT|MODEL_CUSTODIANS_BRONZE:string       "CustodiansBronzeQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_SILVER:string       "CustodiansSilverQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_GOLDEN:string       "CustodiansGoldenQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_TRIPLET:string      "CustodiansQuintessenceTriplet")

    ;; ONE number sets both published thresholds. `unit-score` is quintessence per capture
    ;; unit -- "1 staking unit = 1 node" -- and UEV_OpenGate (08_DSA.pact:672) requires only
    ;; HALF of it to open an agency:
    ;;     (enforce (>= (URC_AgencyQuintessence score-entity-id) (/ (dec unit-score) 2.0)))
    ;; So 20000 => a node at 20000 and an agency at 10000. Do not add a second constant for
    ;; the agency gate; there is no second knob, and inventing one would let the two drift.
    (defconst BOOT|CUSTODIANS_UNIT_SCORE:integer        20000)

    ;; HETEROGENEOUS quality split, per-mille, each row summing to 1000. Rows are read as
    ;; [to-t0 to-t1 to-t2] against the MULTIPLET ladder, which for this vault is the
    ;; OURO|AURYN|ELITEAURYN family from Step 10 -- so t0=OURO, t1=Auryn, t2=Elite-Auryn.
    ;;   bronze  20% OURO / 40% Auryn / 40% Elite-Auryn
    ;;   silver  40% / 30% / 30%
    ;;   golden  60% / 20% / 20%
    (defconst BOOT|CUSTODIANS_SPLIT_BRONZE:[integer]    [200 400 400])
    (defconst BOOT|CUSTODIANS_SPLIT_SILVER:[integer]    [400 300 300])
    (defconst BOOT|CUSTODIANS_SPLIT_GOLDEN:[integer]    [600 200 200])

    ;; QUINTESSENCE PER CUSTODIANS UNIT — owner values, 2026-09-19.
    ;;     nonce 1 Bronze   1 000 whole   ·  1  per fragment
    ;;     nonce 2 Silver  10 000 whole   ·  10 per fragment
    ;;     nonce 3 Golden 100 000 whole   ·  100 per fragment
    ;;     nonce 4 OG      1 000, GOLDEN type, NOT fragmentable — plus a 5% anchor boost (below)
    ;;
    ;; WHY WHOLE AND FRAGMENT CARRY THE SAME NUMBER. URCx_SfStakeDefinitionWeightedRawWeight
    ;; scales a NEGATIVE (fragment) nonce by 0.001 and a whole by 1.0, and one whole splits into
    ;; exactly 1000 fragments. So a single value per tier expresses both:
    ;;     1 whole bronze      = 1000 x 1.000 x 1    = 1000
    ;;     1000 bronze frags   = 1000 x 0.001 x 1000 = 1000
    ;;     1 bronze fragment   = 1000 x 0.001 x 1    = 1
    ;; Listing only the negatives (as the Kursan DSA fixtures do) would make a WHOLE nonce score
    ;; ZERO. <<TX-BOOT-14>> stakes whole nonces precisely to keep that path honest.
    ;;
    ;; CORRECTED 2026-09-19: these were 1.0 / 10.0 / 100.0 — the right RATIO but 1000x too small,
    ;; taken from the collection's "a third of ownership over 10000/1000/100 units" description
    ;; rather than from the quintessence schedule. The ratio held, so every test still passed;
    ;; only the absolute scale was wrong, which is the kind of error a ratio-preserving fixture
    ;; cannot see. It matters: the whole collection is 30,000,000 quintessence, not 30,000, so at
    ;; unit-score 20000 it supports ~1500 capture units rather than one.
    (defconst BOOT|CUSTODIANS_NONCES_BRONZE:[integer]   [1 -1])
    (defconst BOOT|CUSTODIANS_NONCES_SILVER:[integer]   [2 -2])
    (defconst BOOT|CUSTODIANS_NONCES_GOLDEN:[integer]   [3 -3 4])
    (defconst BOOT|CUSTODIANS_VALUE_BRONZE:[decimal]    [1000.0 1000.0])
    (defconst BOOT|CUSTODIANS_VALUE_SILVER:[decimal]    [10000.0 10000.0])
    ;; Golden carries nonce 4 as a THIRD entry: the OG Founder SFT scores 1000 of the golden
    ;; type. It has no fragment negative because nonce 4 is not fragmentable.
    (defconst BOOT|CUSTODIANS_VALUE_GOLDEN:[decimal]    [100000.0 100000.0 1000.0])

    ;; NONCE 4 IS ALSO AN ANCHOR — +5% on the staked quintessence, owner ruling 2026-09-19.
    ;; ank-promile is per-mille and the boost is ADDITIVE (02_SCORE.pact: boosted = base x
    ;; promile/1000, stored as the boost PART, not a replacement), so 5% is 50.0.
    ;; The anchor is issued ONCE with the vault (Step 13); each agency's three scores link to
    ;; the class in Step 14, which is why the boost lands on the user's WHOLE staked
    ;; quintessence and not just the golden lane.
    (defconst BOOT|CUSTODIANS_OG_ANCHOR:string          "CustodiansOgFounder")
    (defconst BOOT|CUSTODIANS_OG_BOOST_CLASS:string     "CustodiansOgBoost")
    (defconst BOOT|CUSTODIANS_OG_PROMILE:decimal        50.0)
    (defconst BOOT|CUSTODIANS_OG_NONCE:integer          4)
    (defconst BOOT|CUSTODIANS_ANK_PRECISION:integer     3)
    (defconst BOOT|CUSTODIANS_PRECISION:integer         24)
    ;;Mirrors AQP-FVT/RPS CT_REWARD_MODE_HETEROGENEOUS. Restated rather than referenced because a
    ;;defconst is not reachable through a module reference -- (ref-FVT::CT_...) is "Cannot apply
    ;;value to non-closure". Pinned against the real thing by <<TX-BOOT-13>>, which reads the mode
    ;;back out of RPS after Step 13 writes it, so a drift in either spelling fails the suite.
    (defconst BOOT|REWARD_MODE_HETEROGENEOUS:string     "HETEROGENEOUS")
    (defconst BOOT|TREASURY_COMMON:string               "|")
    (defconst BOOT|SCORE_ENTITY_SCORE:integer           1)
    (defconst BOOT|SCORE_ENTITY_TRIPLET:integer         3)
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;{C2}  Simple
    ;;{C3}  Composed
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;
    ;;Step 0 - Wire AQP sovereign IMC policies + AQP|SC_NAME vault governor (run once after module deploy)
    ;;Step 1 - Create the Bunny Set Definition
    ;;Step 2 - Create the BronzeSnakePower, SilverSnakePower and GoldenSnakePower Anchor-Class Definitions
    ;;Step 3 - Create the UnityBooster, StoaBooster and VestaBooster Anchor-Class Definitions
    ;;Step 4 - Create the TheCodingDivision, Bloodshed, DemiourgosShareholder and DemiourgosSnakes Score Definitions
    ;;Step 5 - Create the SubsidiaryCodingDivision, SubsidiaryWonderCoach, SubsidiaryBloodshed, SubsidiaryNosferatu and SubsidiaryBunnies Score Definitions
    ;;Step 6 - Create the Ouro LP Triplet Score Definition
    ;;Step 7 - Create six DH pools (class 3/4 by entity) + class-0 OURO LP pool; assign Step4/5/6 scores
    ;;Step 8 - Issue five FVT entities (farm + vault treasuries) — C_Issue only
    ;;Step 9 - C_AddScoreEntity (type 1) on vault/treasury FVT entities (not farm LP triplet)
    ;;Step 10 - C_IssueMultipletFamily (OURO / Auryn / Elite-Auryn ATS ladder)
    ;;Step 11 - C_IssueTriplet + C_AddScoreEntity (type 3) + C_AddRewardLink (OURO + multiplet-family) on OuroLpFarm
    ;;Step 12 - C_AddRewardLink on vault/treasury FVT entities (plain rewards)

    ;;<=========================================================================>
    ;;{5.4}  Validate [UEV]
    ;;
    (defun UEV_BootStepState (step-name:string what:string actual:integer expected:integer)
        @doc "Refuses a bootstrap step whose CHAIN STATE says it has already completed. \
            \ \
            \ WHY THIS EXISTS, 2026-10-02. These steps are one-shot populators and none of \
            \ them was re-run-safe. Every id they create comes from U|DALOS::UDC_Makeid, \
            \ which seeds on <prev-block-hash> -- block-level, not per-tx. A second run in \
            \ the SAME block collides on a raw insert and aborts, which looks like protection \
            \ and is not: a second run in a LATER block gets fresh ids, inserts cleanly, and \
            \ leaves a COMPLETE DUPLICATE set of entities with no error anywhere. \
            \ \
            \ Observed on mainnet. C_DefinePrimordialSet computes (set-class = used + 1) and \
            \ inserts at that fresh key, so re-running Step 1 does not fail -- it adds a \
            \ second <Bunny RGB Set> at class 2, identically named, with the same recipe, and \
            \ the same 120 nonces then compose into either. \
            \ \
            \ A CHAIN-STATE CHECK, NOT A STEP LEDGER, and the difference is the point. A \
            \ ledger records that this module ran something; the state records that the THING \
            \ EXISTS. Only the second is true retroactively -- it refuses Step 1 on a chain \
            \ where the set was created before this guard was written, which no ledger row \
            \ could do. It also cannot drift from reality, which a ledger can."
        (enforce (= actual expected)
            (format
                "AQP-BOOT {} refused: {} is {}, expected {}. Either this step already ran -- \
                \ it is NOT re-runnable, a second run creates DUPLICATE entities rather than \
                \ failing -- or its predecessor step has not."
                [step-name what actual expected]
            )
        )
    )

    (defun C_Step0_WireImcAndGovernor:string
        (patron:string)
        @doc "Step 0 — AQP-POOL TFT + DPOF IMC + AQP|SC_NAME governor rotate. \
            \ Run once after all four sovereign AQP modules are on chain (before stake/unstake or Step 1+). \
            \ Prerequisite: AQP|SC_NAME smart account deployed (DALOS|A_DeploySmartAccount). \
            \ Talos TS02-C3 P|A_Define (P|TALOS-SUMMONER) is separate — sovereign executor / [4.0]. \
            \ FVT + VCT P|A_Define register IMP; FVT|RemoteAqpGov + VCT|RemoteAqpGov on AQP-POOL for vault legs."
        ;; INPUT
        ;;   patron — gas payer konto (REPL: KST.ANHD)
        ;; REPL: (AQP-BOOT.C_Step0_WireImcAndGovernor KST.ANHD)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-P|AQP:module{OuronetPolicyV2} AQP-POOL)
                    (ref-P|RPS:module{OuronetPolicyV2} RPS)
                    (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                    (ref-P|VCT:module{OuronetPolicyV2} AQP-VCT)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    ;;
                    (aqp-sc:string (ref-ANK::GOV|AQP|SC_NAME))
                )
                (ref-P|AQP::P|A_Define)
                (ref-P|RPS::P|A_Define)   ;; #75 B': RPS reward engine registers its guards on deps (royalty disposal)
                (ref-P|FVT::P|A_Define)
                (ref-P|VCT::P|A_Define)
                ;; C_RotateGovernor — AQP|SC_NAME: AQP-POOL.AQP|GOV (stake) + FVT|RemoteAqpGov + VCT|RemoteAqpGov.
                (ref-TS01-C1::DALOS|C_RotateGovernor patron aqp-sc
                    (let
                        (
                            (ref-U|G:module{OuronetGuardsV2} U|G)
                        )
                        (ref-U|G::UEV_GuardOfAny
                            [
                                (create-capability-guard (AQP-POOL.AQP|GOV))
                                (ref-P|AQP::P|UR "FVT|RemoteAqpGov")
                                (ref-P|AQP::P|UR "VCT|RemoteAqpGov")
                            ]
                        )
                    )
                )
                (format "AQP-BOOT Step 0 done. aqp-sc={}. TFT+DPOF IMC + gov wired. NEXT=Step1 or client txs." [aqp-sc])
            )
        )
    )
    (defun C_Step1_CreateBunnySet:string
        (patron:string kbn-id:string)
        @doc "Step 1 — Create Bunny set definition on KBN. INPUT: kbn-id from chain deploy. \
            \ OUTPUT echo: kbn-id. NEXT: Steps 2 and 3 use the same kbn-id."
        ;; INPUT
        ;;   patron   — gas payer konto (REPL: KST.ANHD)
        ;;   kbn-id   — KBN collection id already on chain (REPL: "KBN-98c486052a51")
        ;; OUTPUT (return string)
        ;;   kbn-id echoed — pass unchanged to Steps 2 and 3
        ;; REPL: (AQP-BOOT.C_Step1_CreateBunnySet KST.ANHD "KBN-98c486052a51")
        (with-capability (GOV|AQP_BOOT_ADMIN)
            ;;AUTHORISATION FIRST (2026-09-14 ruling): the admin gate is acquired by the
            ;;with-capability above, so a non-admin is refused before this business check is
            ;;reached and the check can never be what shadows the gate.
            (UEV_BootStepState "Step1" "set-classes-used on the collection"
                (DPDC.UR_SetClassesUsed kbn-id false) 0)
            ;;A DOT CALL, AND IT PINS KBN'S CODE INTO THIS MODULE at AQP-BOOT's deploy time.
            ;;KBN implements no interface, so there is nothing to modref -- which is why this is
            ;;the only non-modref call in the file. The consequence is not theoretical:
            ;;
            ;;  block 621,458  KBN upgraded to write the Arweave artwork
            ;;  block 621,472  THIS step ran and wrote the OLD placeholder strings
            ;;
            ;;because AQP-BOOT had not been redeployed and was still carrying the KBN it was
            ;;compiled against. The set had to be repaired by hand with C_UpdateSetNonceURI.
            ;;
            ;;SO: ANY KBN CHANGE REQUIRES REDEPLOYING AQP-BOOT. `_dotpin.py --upgrade KBN` says
            ;;so mechanically, and `--check` is gate-fatal on a new unregistered dot edge.
            (KBN.A_BunnyRGBSet patron kbn-id)
            (format "AQP-BOOT Step 1 done. kbn-id={}. NEXT=Step2,Step3:kbn-id={}." [kbn-id kbn-id])
        )
    )
    (defun C_Step2_CreateSnakePowerAnchorClasses:string
        (patron:string kbn-id:string)
        @doc "Step 2 — SnakePower anchor classes (Bronze/Silver/Golden). INPUT: kbn-id from Step 1. \
            \ OUTPUT: anchor-ids, boost-class-ids. NEXT: Step 6 boost-class-ids=[Silver Bronze Golden]."
        ;; INPUT
        ;;   kbn-id — from Step 1 output
        ;; OUTPUT (return string)
        ;;   anchor-ids[4]       — OuroborosRain, AurynRain, EliteAurynRain, LegendarySnakeTokenRain
        ;;   boost-class-ids[3]  — emitted ONCE, in Step 6 order: silver, bronze, golden
        ;; NEXT
        ;;   Step 6: paste the bracketed list at the end of the output string directly into the
        ;;           `boost-class-ids` argument. It is already in Step 6 order (silver, bronze,
        ;;           golden) and already quoted. No reordering, no re-quoting.
        ;; REPL: (AQP-BOOT.C_Step2_CreateSnakePowerAnchorClasses KST.ANHD "KBN-98c486052a51")
        (with-capability (GOV|AQP_BOOT_ADMIN)
            ;;Step 2 issues the collection's FIRST four anchors, so the asset's bookkeeping row
            ;;must still be empty. UR_AA|AnchorsActive is a with-default-read, so a collection
            ;;that has never been anchored answers 0 rather than aborting on a missing row.
            (UEV_BootStepState "Step2" "anchors-active on the collection"
                (AQP-ANK.UR_AA|AnchorsActive kbn-id) 0)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    ;;
                    (bronze-boost-class-id:string (ref-U|DALOS::UDC_Makeid "BronzeSnakePower"))
                    (silver-boost-class-id:string (ref-U|DALOS::UDC_Makeid "SilverSnakePower"))
                    (golden-boost-class-id:string (ref-U|DALOS::UDC_Makeid "GoldenSnakePower"))
                    ;;
                    (anchor-ouroboros-rain-id:string (ref-U|DALOS::UDC_Makeid "OuroborosRain"))
                    (anchor-auryn-rain-id:string (ref-U|DALOS::UDC_Makeid "AurynRain"))
                    (anchor-elite-auryn-rain-id:string (ref-U|DALOS::UDC_Makeid "EliteAurynRain"))
                    (anchor-legendary-snake-token-rain-id:string (ref-U|DALOS::UDC_Makeid "LegendarySnakeTokenRain"))
                    ;;The EXECUTOR of an anchor issuance is the ANCHORED ASSET's owner, which is not
                    ;;necessarily the patron paying for it -- sovereign assets are owned by SMART
                    ;;accounts whose key the admin merely holds. Read it, never assume it.
                    (kbn-owner:string (AQP-ANK.URC_AnchorableAssetOwner kbn-id [false false]))
                )
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "OuroborosRain" kbn-id true "BronzeSnakePower" 3 50.0 "Background" "Ouroboros Rain")
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "AurynRain" kbn-id true "SilverSnakePower" 3 100.0 "Background" "Auryn Rain")
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "EliteAurynRain" kbn-id true "GoldenSnakePower" 3 200.0 "Background" "Elite-Auryn Rain")
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendarySnakeTokenRain" kbn-id false golden-boost-class-id 3 400.0 "Rarity" "Legendary")
                ;;OUTPUT SHAPE CHANGED 2026-09-18, for deployment use.
                ;;
                ;;It used to print the three boost classes TWICE, in two different orders: first
                ;;`boost-class-ids=[bronze silver golden]` (creation order) and then
                ;;`NEXT=Step6:[silver bronze golden]` (consumption order). An operator copying the
                ;;first list into Step 6 would wire the 50.0-weight class where the 100.0 belongs,
                ;;and NOTHING WOULD ERROR -- the pools would simply pay the wrong boosts forever.
                ;;
                ;;Now it prints them ONCE, in Step 6's order, as a QUOTED PACT LIST that can be
                ;;pasted straight into the `boost-class-ids` argument with no reordering and no
                ;;re-quoting. A format an operator has to transform is a format that will
                ;;eventually be transformed wrongly.
                ;;
                ;;No test asserts on this string -- both call sites are `print` -- so the change
                ;;breaks nothing. Verified before editing.
                (format "AQP-BOOT Step 2 done. kbn-id={}. anchors issued=[{} {} {} {}]. \
                        \ PASTE INTO Step6 boost-class-ids (silver bronze golden, already ordered): \
                        \ [\"{}\" \"{}\" \"{}\"]"
                    [
                        kbn-id
                        anchor-ouroboros-rain-id anchor-auryn-rain-id
                        anchor-elite-auryn-rain-id anchor-legendary-snake-token-rain-id
                        silver-boost-class-id bronze-boost-class-id golden-boost-class-id
                    ]
                )
            )
        )
    )
    (defun C_Step3_CreateBoosterAnchorClasses:string
        (patron:string kbn-id:string)
        @doc "Step 3 — Unity/Stoa/Vesta booster anchor classes. INPUT: kbn-id from Step 1. \
            \ OUTPUT: anchor-ids, boost-class-ids. NEXT: none required for Steps 4–7 (user ANK boosting)."
        ;; INPUT
        ;;   kbn-id — from Step 1 output
        ;; OUTPUT (return string)
        ;;   anchor-ids[11], boost-class-ids[3] — UnityBooster, StoaBooster, VestaBooster
        ;; REPL: (AQP-BOOT.C_Step3_CreateBoosterAnchorClasses KST.ANHD "KBN-98c486052a51")
        (with-capability (GOV|AQP_BOOT_ADMIN)
            ;;EXACTLY FOUR, not "at least four". Step 2 leaves 4 and Step 3 adds 11, so 4 is the
            ;;only count that means "Step 2 done, Step 3 not" -- it pins the predecessor and the
            ;;re-run in one check. A >= would admit a second run of Step 3 at 15.
            (UEV_BootStepState "Step3" "anchors-active on the collection"
                (AQP-ANK.UR_AA|AnchorsActive kbn-id) 4)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    ;;
                    (unity-boost-class-id:string (ref-U|DALOS::UDC_Makeid "UnityBooster"))
                    (stoa-boost-class-id:string (ref-U|DALOS::UDC_Makeid "StoaBooster"))
                    (vesta-boost-class-id:string (ref-U|DALOS::UDC_Makeid "VestaBooster"))
                    ;;
                    (anchor-elk0nite-id:string (ref-U|DALOS::UDC_Makeid "Elk0nite"))
                    (anchor-osmiridium-id:string (ref-U|DALOS::UDC_Makeid "Osmiridium"))
                    (anchor-titanium-id:string (ref-U|DALOS::UDC_Makeid "Titanium"))
                    (anchor-legendary-unity-booster-id:string (ref-U|DALOS::UDC_Makeid "LegendaryUnityBooster"))
                    (anchor-vegold-eyes-id:string (ref-U|DALOS::UDC_Makeid "VegoldEyes"))
                    (anchor-legendary-stoa-booster-id:string (ref-U|DALOS::UDC_Makeid "LegendaryStoaBooster"))
                    (anchor-red-eyes-id:string (ref-U|DALOS::UDC_Makeid "RedEyes"))
                    (anchor-green-eyes-id:string (ref-U|DALOS::UDC_Makeid "GreenEyes"))
                    (anchor-blue-eyes-id:string (ref-U|DALOS::UDC_Makeid "BlueEyes"))
                    (anchor-legendary-vesta-booster-id:string (ref-U|DALOS::UDC_Makeid "LegendaryVestaBooster"))
                    (anchor-rgb-eyes-id:string (ref-U|DALOS::UDC_Makeid "RGBEyes"))
                    ;;Anchor executor = the anchored asset's owner, read not assumed.
                    (kbn-owner:string (AQP-ANK.URC_AnchorableAssetOwner kbn-id [false false]))
                )
                ;; Unity
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Elk0nite" kbn-id true "UnityBooster" 3 100.0 "Eyes" "Elk0nite Unity Glasses")
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Osmiridium" kbn-id false unity-boost-class-id 3 300.0 "Eyes" "Osmiridium Unity Glasses")
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Titanium" kbn-id false unity-boost-class-id 3 900.0 "Eyes" "Titaniumgold Unity Glasses")
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendaryUnityBooster" kbn-id false unity-boost-class-id 3 1000.0 "Rarity" "Legendary")
                ;; Stoa
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "VegoldEyes" kbn-id true "StoaBooster" 3 1000.0 "Eyes" "vEGLD Focus")
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendaryStoaBooster" kbn-id false stoa-boost-class-id 3 3500.0 "Rarity" "Legendary")
                ;; Vesta
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "RedEyes" kbn-id true "VestaBooster" 3 250.0 "Eyes" "Red")
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "GreenEyes" kbn-id false vesta-boost-class-id 3 250.0 "Eyes" "Green")
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "BlueEyes" kbn-id false vesta-boost-class-id 3 250.0 "Eyes" "Blue")
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendaryVestaBooster" kbn-id false vesta-boost-class-id 3 3500.0 "Rarity" "Legendary")
                (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleSetAnchor patron kbn-owner "RGBEyes" kbn-id false vesta-boost-class-id 3 1000.0 1)
                (format "AQP-BOOT Step 3 done. kbn-id={}. anchor-ids=[{} {} {} {} {} {} {} {} {} {} {}]. boost-class-ids=[unity={} stoa={} vesta={}]. NEXT=none-for-Steps4-7."
                    [
                        kbn-id
                        anchor-elk0nite-id anchor-osmiridium-id anchor-titanium-id anchor-legendary-unity-booster-id
                        anchor-vegold-eyes-id anchor-legendary-stoa-booster-id
                        anchor-red-eyes-id anchor-green-eyes-id anchor-blue-eyes-id anchor-legendary-vesta-booster-id anchor-rgb-eyes-id
                        unity-boost-class-id stoa-boost-class-id vesta-boost-class-id
                    ]
                )
            )
        )
    )
    (defun C_Step4_CreateCoreScores:string
        (patron:string owner-konto:string)
        @doc "Step 4 — Core scores (SF/NF). OUTPUT: score-ids ×4. NEXT: Step7 dh-score-ids slots 0,2,4,5."
        ;; INPUT
        ;;   patron, owner-konto — score owner (REPL: KST.ANHD for both)
        ;; OUTPUT (return string) — score-ids (UDC_Makeid names):
        ;;   TheCodingDivision, Bloodshed, DemiourgosShareholder, DemiourgosSnakes
        ;; NEXT Step 7 dh-score-ids[0,2,4,5] = these four ids (see README_AQP_BOOT.md index map)
        ;; REPL: (AQP-BOOT.C_Step4_CreateCoreScores KST.ANHD KST.ANHD)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (score-coding:string (ref-U|DALOS::UDC_Makeid "TheCodingDivision"))
                    (score-bloodshed:string (ref-U|DALOS::UDC_Makeid "Bloodshed"))
                    (score-company-share:string (ref-U|DALOS::UDC_Makeid "DemiourgosShareholder"))
                    (score-company-snakes:string (ref-U|DALOS::UDC_Makeid "DemiourgosSnakes"))
                )
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "TheCodingDivision" 3 false)
                (ref-TS02-C3::AQP-SCR|C_IssueNonFungibleScore patron owner-konto "Bloodshed" 6 0)
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "DemiourgosShareholder" 6 true)
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "DemiourgosSnakes" 6 false)
                (format "AQP-BOOT Step 4 done. score-ids=[coding={} bloodshed={} company-share={} company-snakes={}]. NEXT=Step7:dh-score-ids[0,2,4,5]=[{} {} {} {}]."
                    [
                        score-coding score-bloodshed score-company-share score-company-snakes
                        score-coding score-bloodshed score-company-share score-company-snakes
                    ]
                )
            )
        )
    )
    (defun C_Step5_CreateSubsidiaryScores:string
        (patron:string owner-konto:string)
        @doc "Step 5 — Subsidiary scores. OUTPUT: score-ids ×5. NEXT: Step7 dh-score-ids slots 1,3,6,7,8."
        ;; INPUT
        ;;   patron, owner-konto — score owner (REPL: KST.ANHD for both)
        ;; OUTPUT (return string) — score-ids:
        ;;   SubsidiaryCodingDivision, SubsidiaryWonderCoach, SubsidiaryBloodshed, SubsidiaryNosferatu, SubsidiaryBunnies
        ;; NEXT Step 7 dh-score-ids[1,3,6,7,8] = these five ids
        ;; REPL: (AQP-BOOT.C_Step5_CreateSubsidiaryScores KST.ANHD KST.ANHD)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (score-sub-coding:string (ref-U|DALOS::UDC_Makeid "SubsidiaryCodingDivision"))
                    (score-sub-wondercoach:string (ref-U|DALOS::UDC_Makeid "SubsidiaryWonderCoach"))
                    (score-sub-bloodshed:string (ref-U|DALOS::UDC_Makeid "SubsidiaryBloodshed"))
                    (score-sub-nosferatu:string (ref-U|DALOS::UDC_Makeid "SubsidiaryNosferatu"))
                    (score-sub-bunnies:string (ref-U|DALOS::UDC_Makeid "SubsidiaryBunnies"))
                )
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "SubsidiaryCodingDivision" 6 true)
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "SubsidiaryWonderCoach" 6 false)
                (ref-TS02-C3::AQP-SCR|C_IssueNonFungibleScore patron owner-konto "SubsidiaryBloodshed" 6 -1)
                (ref-TS02-C3::AQP-SCR|C_IssueNonFungibleScore patron owner-konto "SubsidiaryNosferatu" 6 -1)
                (ref-TS02-C3::AQP-SCR|C_IssueNonFungibleScore patron owner-konto "SubsidiaryBunnies" 6 -1)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-coding)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-wondercoach)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-bloodshed)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-nosferatu)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-bunnies)
                ;;ORDERING BUG FIXED 2026-09-18. The `NEXT=Step7:dh-score-ids[1,3,6,7,8]` list used
                ;;to be emitted in CREATION order -- coding, wondercoach, bloodshed, nosferatu,
                ;;bunnies -- while slots [1,3,6,7,8] are coding, BLOODSHED, WONDERCOACH, nosferatu,
                ;;bunnies. Positions 2 and 3 were transposed against the slots the same string
                ;;names. An operator pasting it into Step 7 would put SubsidiaryWonderCoach in slot
                ;;3 and SubsidiaryBloodshed in slot 6, so DHBloodshed would carry the WonderCoach
                ;;subsidiary score and DHWonderCoach the Bloodshed one -- PERMANENTLY, and WITHOUT
                ;;ERRORING, because both are valid score ids.
                ;;Now emitted in slot order, and as a quoted pasteable list. Same defect class as
                ;;Step 2's boost-class ordering, fixed the same day.
                (format "AQP-BOOT Step 5 done. score-ids=[sub-coding={} sub-wondercoach={} sub-bloodshed={} sub-nosferatu={} sub-bunnies={}] deb-boost=enabled×5. \
                        \ PASTE INTO Step7 dh-score-ids slots [1,3,6,7,8] IN THIS ORDER: \
                        \ [\"{}\" \"{}\" \"{}\" \"{}\" \"{}\"]"
                    [
                        score-sub-coding score-sub-wondercoach score-sub-bloodshed score-sub-nosferatu score-sub-bunnies
                        score-sub-coding score-sub-bloodshed score-sub-wondercoach score-sub-nosferatu score-sub-bunnies
                    ]
                )
            )
        )
    )
    (defun C_Step6_CreateOuroLpTriplet:string
        (patron:string owner-konto:string lp-denominator:string boost-class-ids:[string])
        @doc "Step 6 — Issue OURO LP triplet **scores only** (Silver/Bronze/Golden class-0). \
            \ Does not create a pool or farm links — wire those in Step 7 (first LP) or manually per new LP line."
        ;;
        ;; WHAT THIS STEP DOES (scores only — no pool, no FVT)
        ;; Creates three class-0 liquidity scores sharing one lp-denominator (full OURO DPTF id):
        ;;   SilverSnakePower  — primary; owns user base-score for the triplet boost chain
        ;;   BronzeSnakePower  — foreign boost-link → Silver
        ;;   GoldenSnakePower  — foreign boost-link → Silver
        ;; Each score also gets a boost-class-link from Step 2 anchor classes.
        ;;
        ;; lp-denominator — full native DPTF id of the OURO pool leg (NOT ticker "OURO"):
        ;;   REPL example: "OURO-98c486052a51"
        ;;   Must match the Farm FVT common-denominator when scores are later admitted to a farm.
        ;;
        ;; boost-class-ids[0..2] — from Step 2 (SnakePower anchor classes).
        ;;
        ;; !! MAINNET: PASTE THESE FROM STEP 2's OUTPUT. DO NOT RECOMPUTE THEM.
        ;; The `UDC_Makeid` forms shown below are the REPL shape, and they are correct ONLY when
        ;; Step 2 ran in the same block -- which is true in the REPL (one prev-block-hash for the
        ;; whole suite) and false on mainnet, where Step 2 is its own transaction. Recomputing here
        ;; yields three ids that do not exist, the triplet wires to nothing, and no test can catch
        ;; it. Step 2's output ends with a ready-to-paste `["silver" "bronze" "golden"]` list for
        ;; exactly this argument.
        ;;
        ;;   0 silver-boost-class-id  e.g. (U|DALOS.UDC_Makeid "SilverSnakePower")
        ;;   1 bronze-boost-class-id  e.g. (U|DALOS.UDC_Makeid "BronzeSnakePower")
        ;;   2 golden-boost-class-id  e.g. (U|DALOS.UDC_Makeid "GoldenSnakePower")
        ;;
        ;; Score ids created (fixed names — first OURO LP line only):
        ;;   (U|DALOS.UDC_Makeid "SilverSnakePower")
        ;;   (U|DALOS.UDC_Makeid "BronzeSnakePower")
        ;;   (U|DALOS.UDC_Makeid "GoldenSnakePower")
        ;;
        ;; AFTER Step 6 — per LP line (full flow: README.md § OURO LP onboarding flow):
        ;;   1. C_Issue class-0 pool (DHOuroLp) with native LP asset-id  ← Step 7
        ;;   2. C_AddScore × 3 — employ triplet on that pool              ← Step 7
        ;;   3. Users stake LP into pool → SCORE user rows update
        ;;   4. C_AddScoreEntity (type 3) on shared Farm FVT                     ← Step 11
        ;;   5. C_AddRewardLink (OURO, multiplet-family-id) on farm    ← Step 11
        ;;
        ;; SECOND OURO LP: repeat score issuance with **new score names** (cannot reuse ids),
        ;; then new pool + C_AddScore × 3 + C_IssueTriplet + C_AddScoreEntity (type 3) on the same farm.
        ;;
        ;; REPL call (after Steps 2–3 anchor classes exist):
        ;; (AQP-BOOT.C_Step6_CreateOuroLpTriplet
        ;;   KST.ANHD
        ;;   KST.ANHD
        ;;   "OURO-98c486052a51"
        ;;   [(U|DALOS.UDC_Makeid "SilverSnakePower") (U|DALOS.UDC_Makeid "BronzeSnakePower") (U|DALOS.UDC_Makeid "GoldenSnakePower")]
        ;; )
        (with-capability (GOV|AQP_BOOT_ADMIN)
            ;;FIXED 2026-09-12: the LENGTH check is enforced HERE, above the binding group.
            ;;It used to sit BELOW a `let` that already did `(at 0 boost-class-ids)`, `(at 1 …)` and
            ;;`(at 2 …)`. A `let` is EAGER, so for a SHORT list those indexes ran first and the
            ;;operator got `Array index out of bounds` instead of the sentence naming the argument.
            ;;The message only ever arrived for a list that was too LONG -- the one case the `at`s
            ;;survive. C_Step9 in this same file is the correctly-ordered twin, so the fix was
            ;;demonstrated in place. A length test needs nothing but the parameter, so it can run
            ;;before anything is derived. Pinned by REPL/modules/DPDC.repl <<DPDC-G10>>.
            (enforce (= (length boost-class-ids) 3) "Step 6 expects boost-class-ids=[silver bronze golden].")
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    ;;
                    (silver-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_SILVER))
                    (bronze-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_BRONZE))
                    (golden-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_GOLDEN))
                    ;;
                    (silver-boost-class-id:string (at 0 boost-class-ids))
                    (bronze-boost-class-id:string (at 1 boost-class-ids))
                    (golden-boost-class-id:string (at 2 boost-class-ids))
                )
                ;; [1..2] Silver
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_SILVER BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto silver-id silver-boost-class-id)
                ;; [3..5] Bronze
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_BRONZE BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto bronze-id bronze-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostLink patron owner-konto bronze-id silver-id)
                ;; [6..8] Golden
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_GOLDEN BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto golden-id golden-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostLink patron owner-konto golden-id silver-id)
                ;;
                (format "AQP-BOOT Step 6 done. lp-denominator={}. score-ids=[silver={} bronze={} golden={}]. \
                        \ boost-class-ids-IN=[{} {} {}]. boost-links=[{}->{} {}->{}]. \
                        \ PASTE INTO Step7 ouro-triplet-score-ids (these are the SCORES made here, \
                        \ NOT the Step 2 boost classes of the same name): [\"{}\" \"{}\" \"{}\"]."
                    [
                        lp-denominator
                        silver-id bronze-id golden-id
                        silver-boost-class-id bronze-boost-class-id golden-boost-class-id
                        bronze-id silver-id golden-id silver-id
                        silver-id bronze-id golden-id
                    ]
                )
            )
        )
    )
    (defun C_Step7_CreatePoolsAndScores:string
        (patron:string dh-asset-ids:[string] ouro-lp-asset-id:string dh-score-ids:[string] ouro-triplet-score-ids:[string])
        @doc "Step 7 — Issue six DH pools (class 3 or 4 by entity) plus one class-0 OURO LP pool and assign existing scores. \
            \ All ids are caller-supplied so this step can run after Steps 4–6 in separate transactions. \
            \ Pool aqp-class is fixed per entity (see ;; block). This step does not create FVT links."
        ;;
        ;; POOL MAP (aqp-class is fixed in code — pass the matching native collection id in dh-asset-ids)
        ;; | Pool name         | aqp-class | pass in dh-asset-ids     | Scores attached                                         |
        ;; | DHCodingDivision  | 3 DPSF    | DHCD-… dpsf-id           | TheCodingDivision, SubsidiaryCodingDivision             |
        ;; | DHBloodshed       | 4 DPNF    | DHB-… dpnf-id            | Bloodshed, SubsidiaryBloodshed                          |
        ;; | DHCompany         | 3 DPSF    | E|DH-… dpsf-id           | DemiourgosShareholder, DemiourgosSnakes                 |
        ;; | DHWonderCoach     | 3 DPSF    | DHWC-… dpsf-id           | SubsidiaryWonderCoach + the UI-issued CORE WonderCoach  |
        ;; | DHNosferatu       | 4 DPNF    | DHN-… dpnf-id            | SubsidiaryNosferatu + the UI-issued CORE Nosferatu      |
        ;; | DHBunnies         | 4 DPNF    | KBN-… dpnf-id            | SubsidiaryBunnies                                       |
        ;; | DHOuroLp          | 0 LP      | native LP id             | SilverSnakePower, BronzeSnakePower, GoldenSnakePower    |
        ;;
        ;; dh-asset-ids[0..5] — REPL examples (replace suffix with mainnet hash):
        ;;   0 "DHCD-98c486052a51"
        ;;   1 "DHB-98c486052a51"
        ;;   2 "E|DH-98c486052a51"
        ;;   3 "DHWC-98c486052a51"
        ;;   4 "DHN-98c486052a51"
        ;;   5 "SBN-98c486052a51"   (the Bunnies collection is SBN-, not KBN-)
        ;; ouro-lp-asset-id — e.g. "W|SSTOA-OURO-WSTOA|LP-98c486052a51"
        ;;
        ;; dh-pool-ids[0..5]:
        ;;   [(U|DALOS.UDC_Makeid "DHCodingDivision") (U|DALOS.UDC_Makeid "DHBloodshed") (U|DALOS.UDC_Makeid "DHCompany")
        ;;    (U|DALOS.UDC_Makeid "DHWonderCoach") (U|DALOS.UDC_Makeid "DHNosferatu") (U|DALOS.UDC_Makeid "DHBunnies")]
        ;; ouro-lp-pool-id — (U|DALOS.UDC_Makeid "DHOuroLp")
        ;;
        ;; !! MAINNET, AND THE TWO HALVES OF THIS STEP BEHAVE DIFFERENTLY:
        ;;
        ;;   dh-pool-ids / ouro-lp-pool-id  -- SAFE to recompute with UDC_Makeid. This step CREATES
        ;;      those pools, in this transaction, so the id it derives is the id it makes. The
        ;;      `UDC_Makeid "DHCodingDivision"` forms above are correct on mainnet.
        ;;
        ;;   dh-score-ids / ouro-triplet-score-ids  -- MUST BE PASTED FROM EARLIER OUTPUTS. The
        ;;      nine scores are created in Steps 4 and 5, the three triplet scores in Step 2, all
        ;;      in their own transactions and therefore their own blocks. The `UDC_Makeid` forms
        ;;      below are the REPL shape and are WRONG on mainnet. They look right, they typecheck,
        ;;      and the suite passes -- because the REPL runs every step under one prev-block-hash.
        ;;      Take these ids from the return strings of Steps 2, 4 and 5.
        ;;
        ;; dh-score-ids[0..10] — 0-8 from Steps 4-5; 9-10 are the UI-issued CORE scores:
        ;;   [TheCodingDivision SubsidiaryCodingDivision Bloodshed SubsidiaryBloodshed
        ;;    DemiourgosShareholder DemiourgosSnakes SubsidiaryWonderCoach SubsidiaryNosferatu
        ;;    SubsidiaryBunnies  <core-wondercoach>  <core-nosferatu>]
        ;; ouro-triplet-score-ids[0..2] — from Step 6:
        ;;   [SilverSnakePower BronzeSnakePower GoldenSnakePower]
        ;;
        ;; !! THE CALL TAKES FIVE ARGUMENTS. This example used to show SEVEN -- it still passed
        ;; !! `dh-pool-ids` and `ouro-lp-pool-id`, which were removed when this step started MINTING
        ;; !! those pools and deriving their ids itself. Pasting the old shape gives an arity error,
        ;; !! and the example is the thing an operator actually copies. Corrected 2026-10-06.
        ;;
        ;; REPL call (copy/paste; swap ids for mainnet):
        ;; (AQP-BOOT.C_Step7_CreatePoolsAndScores
        ;;   KST.ANHD
        ;;   ["DHCD-98c486052a51" "DHB-98c486052a51" "E|DH-98c486052a51" "DHWC-98c486052a51" "DHN-98c486052a51" "SBN-98c486052a51"]
        ;;   "W|SSTOA-OURO-WSTOA|LP-98c486052a51"
        ;;   [(U|DALOS.UDC_Makeid "TheCodingDivision") (U|DALOS.UDC_Makeid "SubsidiaryCodingDivision")
        ;;    (U|DALOS.UDC_Makeid "Bloodshed") (U|DALOS.UDC_Makeid "SubsidiaryBloodshed")
        ;;    (U|DALOS.UDC_Makeid "DemiourgosShareholder") (U|DALOS.UDC_Makeid "DemiourgosSnakes")
        ;;    (U|DALOS.UDC_Makeid "SubsidiaryWonderCoach") (U|DALOS.UDC_Makeid "SubsidiaryNosferatu")
        ;;    (U|DALOS.UDC_Makeid "SubsidiaryBunnies")
        ;;    (U|DALOS.UDC_Makeid "WonderCoach") (U|DALOS.UDC_Makeid "Nosferatu")]
        ;;   [(U|DALOS.UDC_Makeid "SilverSnakePower") (U|DALOS.UDC_Makeid "BronzeSnakePower") (U|DALOS.UDC_Makeid "GoldenSnakePower")]
        ;; )
        (with-capability (GOV|AQP_BOOT_ADMIN)
            ;;FIXED 2026-09-12: all FOUR length checks are enforced HERE, above the binding group.
            ;;They used to sit BELOW a `let` that indexes every one of these lists -- (at 0 dh-score-ids)
            ;;through (at 8 dh-score-ids), and so on. A `let` is EAGER, so for any list that was too
            ;;SHORT the indexes ran first and the operator got `Array index out of bounds` instead of
            ;;the sentence naming which argument was wrong. Six operator-facing messages in this file
            ;;arrived only when a list was too LONG -- the one case the `at`s survive.
            ;;C_Step9 in this same file is the correctly-ordered twin. Length tests need nothing but
            ;;the parameters, so they run before anything is derived.
            ;;Pinned by REPL/modules/DPDC.repl <<DPDC-G10>>.
                (enforce (= (length dh-asset-ids) 6) "Step 7 expects dh-asset-ids=[coding bloodshed company wondercoach nosferatu bunnies].")
                (enforce (= (length dh-score-ids) 11) "Step 7 expects dh-score-ids=[coding sub-coding bloodshed sub-bloodshed company-share company-snakes sub-wondercoach sub-nosferatu sub-bunnies core-wondercoach core-nosferatu].")
                (enforce (= (length ouro-triplet-score-ids) 3) "Step 7 expects ouro-triplet-score-ids=[silver bronze golden].")
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    ;;
                    (asset-coding:string (at 0 dh-asset-ids))
                    (asset-coding-owner:string (AQP-POOL.URC_AqpOwnerKontoFromClassAndAsset 3 asset-coding))
                    (asset-bloodshed:string (at 1 dh-asset-ids))
                    (asset-bloodshed-owner:string (AQP-POOL.URC_AqpOwnerKontoFromClassAndAsset 4 asset-bloodshed))
                    (asset-company:string (at 2 dh-asset-ids))
                    (asset-company-owner:string (AQP-POOL.URC_AqpOwnerKontoFromClassAndAsset 3 asset-company))
                    (asset-wondercoach:string (at 3 dh-asset-ids))
                    (asset-wondercoach-owner:string (AQP-POOL.URC_AqpOwnerKontoFromClassAndAsset 3 asset-wondercoach))
                    (asset-nosferatu:string (at 4 dh-asset-ids))
                    (asset-nosferatu-owner:string (AQP-POOL.URC_AqpOwnerKontoFromClassAndAsset 4 asset-nosferatu))
                    (asset-bunnies:string (at 5 dh-asset-ids))
                    (asset-bunnies-owner:string (AQP-POOL.URC_AqpOwnerKontoFromClassAndAsset 4 asset-bunnies))
                    ;;
                    ;;POOL IDS ARE DERIVED HERE, NOT PASSED IN. Changed 2026-09-18.
                    ;;They used to be two arguments -- `dh-pool-ids` (6) and `ouro-lp-pool-id` --
                    ;;which the caller had to supply. But this step MINTS these seven pools, from
                    ;;the very name literals used in the C_Issue calls below, in this transaction.
                    ;;`UDC_Makeid` on the same literal in the same transaction therefore returns
                    ;;exactly the id C_Issue is about to create. Passing them in could only ever
                    ;;match or be wrong; it could never be MORE right.
                    ;;
                    ;;Removing them takes seven values off the caller, removes one of the four
                    ;;length guards, and removes an entire class of operator error on mainnet.
                    ;;What remains as arguments is precisely what this step CANNOT know: the six
                    ;;live collection assets, and the twelve scores created in earlier blocks.
                    ;;THE POOL OWNERS ARE RESOLVED FROM THE ASSET, NOT READ FROM THE POOL ROW.
                    ;;
                    ;;FIXED 2026-10-06. These seven were `(AQP-POOL.URC_AqpOwnerKonto pool-X)` --
                    ;;a read of `AQP|T|Pool` for a pool THIS TRANSACTION HAS NOT CREATED YET. A
                    ;;Pact `let` is EAGER, so all seven ran before the `C_Issue` calls in the body
                    ;;below, and the step aborted on the first one:
                    ;;
                    ;;    No value found in table ouronet-ns.AQP-POOL_AQP|T|Pool for key: DHCodingDi...
                    ;;
                    ;;Step 7 could therefore never have succeeded, on any chain, since the day it
                    ;;was written.
                    ;;
                    ;;THE VALUE IS IDENTICAL, which is why this is a fix and not a workaround:
                    ;;`URC_AqpOwnerKonto` is DEFINED as
                    ;;`(URC_AqpOwnerKontoFromClassAndAsset (UR_AQP|PoolAqpClass p) (UR_AQP|PoolAssetId p))`
                    ;;-- it resolves the governor from the pool's class and asset, having first
                    ;;read those two fields off the row. We already hold both as literals here, so
                    ;;the row lookup is the only thing being removed. The sibling resolver is
                    ;;documented for exactly this case: "issue-time or PRE-POOL-ROW".
                    ;;
                    ;;These are now the same bindings the `C_Issue` executor uses one block below,
                    ;;which is also the honest statement of the fact: the pool's governor IS the
                    ;;asset's governor.
                    (pool-coding:string (ref-U|DALOS::UDC_Makeid "DHCodingDivision"))
                    (pool-coding-owner:string asset-coding-owner)
                    (pool-bloodshed:string (ref-U|DALOS::UDC_Makeid "DHBloodshed"))
                    (pool-bloodshed-owner:string asset-bloodshed-owner)
                    (pool-company:string (ref-U|DALOS::UDC_Makeid "DHCompany"))
                    (pool-company-owner:string asset-company-owner)
                    (pool-wondercoach:string (ref-U|DALOS::UDC_Makeid "DHWonderCoach"))
                    (pool-wondercoach-owner:string asset-wondercoach-owner)
                    (pool-nosferatu:string (ref-U|DALOS::UDC_Makeid "DHNosferatu"))
                    (pool-nosferatu-owner:string asset-nosferatu-owner)
                    (pool-bunnies:string (ref-U|DALOS::UDC_Makeid "DHBunnies"))
                    (pool-bunnies-owner:string asset-bunnies-owner)
                    (pool-ouro-lp:string (ref-U|DALOS::UDC_Makeid "DHOuroLp"))
                    ;;
                    (score-coding:string (at 0 dh-score-ids))
                    (score-sub-coding:string (at 1 dh-score-ids))
                    (score-bloodshed:string (at 2 dh-score-ids))
                    (score-sub-bloodshed:string (at 3 dh-score-ids))
                    (score-company-share:string (at 4 dh-score-ids))
                    (score-company-snakes:string (at 5 dh-score-ids))
                    (score-sub-wondercoach:string (at 6 dh-score-ids))
                    (score-sub-nosferatu:string (at 7 dh-score-ids))
                    ;;THE TWO CORE SCORES, added 2026-10-06. They are NOT created by any boot step --
                    ;;the owner issues them from the UI, because they are deliberately NOT DEB-enhanced
                    ;;and carry hand-built weight tables (WonderCoach: per-nonce, rarity x set
                    ;;completeness; Nosferatu: one rarity worth twice the last). Steps 4-5 make the nine
                    ;;Subsidiary/primary scores; these two ride in beside them so the pool that stakes
                    ;;their collection scores BOTH -- the subsidiary weighting and the core one.
                    ;;Passed in rather than derived: UDC_Makeid would be wrong, exactly as it is for the
                    ;;other nine, because they were issued in their own blocks.
                    (score-core-wondercoach:string (at 9 dh-score-ids))
                    (score-core-nosferatu:string (at 10 dh-score-ids))
                    (score-sub-bunnies:string (at 8 dh-score-ids))
                    (score-silver:string (at 0 ouro-triplet-score-ids))
                    (score-bronze:string (at 1 ouro-triplet-score-ids))
                    (score-golden:string (at 2 ouro-triplet-score-ids))
                    ;;The LP pool's executor is the LP token's owner konto -- read, not assumed.
                    (ouro-lp-asset-owner:string
                        (AQP-POOL.URC_AqpOwnerKontoFromClassAndAsset 0 ouro-lp-asset-id))
                )
                ;;
                ;; [1] DHCodingDivision — aqp-class 3 (DPSF)
                (ref-TS02-C3::AQP-POOL|C_Issue patron asset-coding-owner "DHCodingDivision" asset-coding 3)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-coding-owner pool-coding score-coding)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-coding-owner pool-coding score-sub-coding)
                ;; [2] DHBloodshed — aqp-class 4 (DPNF)
                (ref-TS02-C3::AQP-POOL|C_Issue patron asset-bloodshed-owner "DHBloodshed" asset-bloodshed 4)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bloodshed-owner pool-bloodshed score-bloodshed)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bloodshed-owner pool-bloodshed score-sub-bloodshed)
                ;; [3] DHCompany — aqp-class 3 (DPSF)
                (ref-TS02-C3::AQP-POOL|C_Issue patron asset-company-owner "DHCompany" asset-company 3)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-company-owner pool-company score-company-share)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-company-owner pool-company score-company-snakes)
                ;; [4] DHWonderCoach — aqp-class 3 (DPSF)
                (ref-TS02-C3::AQP-POOL|C_Issue patron asset-wondercoach-owner "DHWonderCoach" asset-wondercoach 3)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-wondercoach-owner pool-wondercoach score-sub-wondercoach)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-wondercoach-owner pool-wondercoach score-core-wondercoach)
                ;; [5] DHNosferatu — aqp-class 4 (DPNF)
                (ref-TS02-C3::AQP-POOL|C_Issue patron asset-nosferatu-owner "DHNosferatu" asset-nosferatu 4)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-nosferatu-owner pool-nosferatu score-sub-nosferatu)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-nosferatu-owner pool-nosferatu score-core-nosferatu)
                ;; [6] DHBunnies — aqp-class 4 (DPNF)
                (ref-TS02-C3::AQP-POOL|C_Issue patron asset-bunnies-owner "DHBunnies" asset-bunnies 4)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bunnies-owner pool-bunnies score-sub-bunnies)
                ;; [7] DHOuroLp — aqp-class 0 (LP); triplet from Step 6 — see Step 6 ;; for OURO LP flow
                (ref-TS02-C3::AQP-POOL|C_Issue patron ouro-lp-asset-owner "DHOuroLp" ouro-lp-asset-id 0)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-silver)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-bronze)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-golden)
                ;;
                (format "AQP-BOOT Step 7 done. pool-ids=[coding={} bloodshed={} company={} wondercoach={} nosferatu={} bunnies={} ouro-lp={}]. ouro-lp-asset-id={}. score-slots-wired=14. NEXT=Step8:C_Step8_IssueFvtEntities."
                    [
                        pool-coding pool-bloodshed pool-company pool-wondercoach pool-nosferatu pool-bunnies pool-ouro-lp
                        ouro-lp-asset-id
                    ]
                )
            )
        )
    )
    (defun C_Step7b_CreateStoicismPool:string
        (patron:string stoicism-dptf-id:string stoic-power-score-id:string)
        @doc "Step 7b — The one pool Step 7 never made. Issues <StoicismPool> at aqp-class 1 \
            \ (non-LP true fungible) over the STOICISM DPTF and employs the existing StoicPower \
            \ score in it. Step 7 builds pools for the six DH collections and the OURO LP; \
            \ StoicPower is a true-fungible score over a plain token and belongs to neither \
            \ group, so it was left with no pool at all -- the only score on chain in that state. \
            \ NEXT=Step8b (the vault), then Step9b (admit), then Step12b (reward link)."
        ;;
        ;; INPUT
        ;;   stoicism-dptf-id    — the STOICISM DPTF id (the token users stake)
        ;;   stoic-power-score-id — the EXISTING StoicPower score, carried from its issue tx
        ;;
        ;; WHY NOT `C_IssueGenericEarningVault`, WHICH DOES ALL OF THIS IN ONE CALL:
        ;;   because it MINTS ITS OWN SCORE (`<name>Score`). StoicPower already exists, with its
        ;;   own weighting, and the request is to build a pool FOR IT. Calling the generic vault
        ;;   would stand up a second, empty `StoicismScore` beside it and leave StoicPower exactly
        ;;   as orphaned as it is now. The generic function remains the right tool for a vault
        ;;   that has no score yet; this is the variant for one that does.
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_STOICISM))
                    ;;THE STAKED ASSET'S OWNER, DERIVED -- not read from the pool row, which this
                    ;;transaction has not created yet. Step 7 aborted for exactly that reason on
                    ;;every chain until 2026-10-06: a Pact `let` is EAGER, so a read of
                    ;;`AQP|T|Pool` for a pool created later in the same body runs first and fails.
                    ;;`URC_AqpOwnerKontoFromClassAndAsset` is documented for the pre-pool-row case
                    ;;and resolves the same value the row would have held.
                    (stake-asset-owner:string
                        (AQP-POOL.URC_AqpOwnerKontoFromClassAndAsset
                            BOOT|POOL_CLASS_TF stoicism-dptf-id))
                )
                (ref-TS02-C3::AQP-POOL|C_Issue
                    patron stake-asset-owner BOOT|POOL_STOICISM stoicism-dptf-id BOOT|POOL_CLASS_TF)
                ;;The executor on C_AddScore is the ASSET's owner, matching the issue above and
                ;;`AQP-FVT|C_IssueGenericEarningVault`'s own sequence -- a vault operator may
                ;;stake a token somebody else issued, so this is not necessarily `patron`.
                (ref-TS02-C3::AQP-POOL|C_AddScore
                    patron stake-asset-owner pool-id stoic-power-score-id)
                (format "AQP-BOOT Step 7b done. pool={} asset={} score={}. NEXT=Step8b:C_IssueLateFvtEntities."
                    [pool-id stoicism-dptf-id stoic-power-score-id]
                )
            )
        )
    )
    (defun C_Step8_IssueFvtEntities:string
        (patron:string owner-konto:string lp-denominator:string)
        @doc "Step 8 — Issue five production FVT entities (C_Issue only). \
            \ OuroLpFarm class 0 when lp-denominator non-empty (same OURO DPTF id as Step 6). \
            \ Four class-1 vault treasuries with common-denominator '|'. \
            \ Product names say Treasury; they are issued at fvt-class 1. \
            \ !! 2026-09-19: TWO SOVEREIGN ADMISSION RULES DISAGREE ABOUT WHAT CLASS 1 MEANS. \
            \ URC_ScoreClassMatchesFvtClass (05_FVT.pact) says vault(1) admits score-class 1/3/4 \
            \ = TF/SF/NF and treasury(2) admits 2 = OF. URC_TripletCategoryMatchesFvtClass \
            \ (02_SCORE.pact) says VAULT_TF<->1 and TREASURY_SF_NF<->2, i.e. vault = TF only and \
            \ treasury = SF/NF. The schema comment at 05_FVT.pact:580 reads 0=Farm 1=Vault \
            \ 2=Treasury. Owner intent (2026-09-19): vaults take TF and OF, treasuries take SF \
            \ and NF -- which the TRIPLET rule matches and the SCORE rule does not. \
            \ This step issues four entities NAMED Treasury at class 1, and Step 9 links SF/NF \
            \ subsidiary scores to them; that passes only because the score rule permits 3/4 at \
            \ class 1. UNRESOLVED -- do not treat either rule as authoritative until ruled on. \
            \ NEXT=Step9 vault score links, Steps 10–11 farm triplet — pass fvt-ids from this output."
        ;;
        ;; INPUT
        ;;   patron, owner-konto — FVT owner (REPL: KST.ANHD)
        ;;   lp-denominator — full OURO DPTF id for OuroLpFarm; pass \"\" to skip farm (vault-only bootstrap)
        ;; OUTPUT — fvt-ids ×6 (farm skipped → echo farm=skipped)
        ;; REPL: see 2_CITIZEN/Stage_02/README_AQP_BOOT.md § Steps 8–12
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (farm-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_OURO_LP_FARM))
                    (sub-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_SUBSIDIARY_TREASURY))
                    (coding-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_CODING_TREASURY))
                    (snakes-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_SNAKES_TREASURY))
                    (shares-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_SHARES_TREASURY))
                    (bloodshed-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_BLOODSHED_TREASURY))
                )
                (if (!= lp-denominator "")
                    (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_OURO_LP_FARM 0 lp-denominator)
                    true
                )
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_SUBSIDIARY_TREASURY 2 BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_CODING_TREASURY 2 BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_SNAKES_TREASURY 2 BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_SHARES_TREASURY 2 BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_BLOODSHED_TREASURY 2 BOOT|TREASURY_COMMON)
                (format "AQP-BOOT Step 8 done. fvt-ids=[farm={} sub-treasury={} coding-treasury={} snakes-treasury={} shares-treasury={} bloodshed-treasury={}]. NEXT=Step9:C_AddScoreEntity."
                    [
                        (if (!= lp-denominator "") farm-id "skipped")
                        sub-treasury-id coding-treasury-id snakes-treasury-id shares-treasury-id
                        bloodshed-treasury-id
                    ]
                )
            )
        )
    )
    (defun C_Step8b_IssueLateFvtEntities:string
        (patron:string owner-konto:string)
        @doc "Step 8b — The three FVT entities Step 8 never issued. NosferatuTreasury and \
            \ WonderCoachTreasury at fvt-class 2 (treasury), matching the four Step 8 issued for \
            \ the other collection cores; StoicismVault at fvt-class 1 (vault), because \
            \ StoicPower is a true fungible and treasury admits only SF/NF. All three take the \
            \ BAR common denominator -- only a farm carries a real one. \
            \ SAFE TO RUN AFTER STEP 8: these are three NEW names, so nothing collides. \
            \ NEXT=Step9b with the three ids below."
        ;;
        ;; INPUT — patron, owner-konto (the FVT owner; the same account Step 8 used)
        ;; OUTPUT — three fvt-ids, to be pasted into Step 9b AND Step 12b
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (nosferatu-treasury-id:string
                        (ref-U|DALOS::UDC_Makeid BOOT|FVT_NOSFERATU_TREASURY))
                    (wondercoach-treasury-id:string
                        (ref-U|DALOS::UDC_Makeid BOOT|FVT_WONDERCOACH_TREASURY))
                    (stoicism-vault-id:string
                        (ref-U|DALOS::UDC_Makeid BOOT|FVT_STOICISM_VAULT))
                )
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                    BOOT|FVT_NOSFERATU_TREASURY BOOT|FVT_CLASS_TREASURY BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                    BOOT|FVT_WONDERCOACH_TREASURY BOOT|FVT_CLASS_TREASURY BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                    BOOT|FVT_STOICISM_VAULT BOOT|FVT_CLASS_VAULT BOOT|TREASURY_COMMON)
                (format "AQP-BOOT Step 8b done. fvt-ids=[nosferatu-treasury={} wondercoach-treasury={} stoicism-vault={}]. NEXT=Step9b:C_AddLateFvtScoreEntities."
                    [nosferatu-treasury-id wondercoach-treasury-id stoicism-vault-id]
                )
            )
        )
    )
    (defun C_Step9_AddFvtScoreEntities:string
        (patron:string sub-treasury-id:string coding-treasury-id:string snakes-treasury-id:string shares-treasury-id:string bloodshed-treasury-id:string subsidiary-score-ids:[string] coding-score-id:string snakes-score-id:string shares-score-id:string bloodshed-score-id:string)
        @doc "Step 9 — Admit score entities (type 1) on vault/treasury FVT entities only. \
            \ SubsidiaryTreasury: five subsidiary scores. \
            \ CodingDivisionTreasury: TheCodingDivision. SnakesTreasury: DemiourgosSnakes. \
            \ CompanySharesTreasury: DemiourgosShareholder. BloodshedTreasury: Bloodshed \
            \ (the PURE score from Step 4, not the subsidiary -- that one is in the five). \
            \ Farm OURO LP triplet is wired in Step 11."
        ;;
        ;; INPUT — fvt-ids from Step 8 output; score ids from Steps 4–5
        ;; REPL: see 2_CITIZEN/Stage_02/README_AQP_BOOT.md § Steps 8–12
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                )
                (enforce (= (length subsidiary-score-ids) 5) "Step 9 expects subsidiary-score-ids×5.")
                (map
                    (lambda (score-id:string)
                        (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (AQP-FVT.UR_FVT|OwnerKonto sub-treasury-id) sub-treasury-id BOOT|SCORE_ENTITY_SCORE score-id)
                    )
                    subsidiary-score-ids
                )
                (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (AQP-FVT.UR_FVT|OwnerKonto coding-treasury-id) coding-treasury-id BOOT|SCORE_ENTITY_SCORE coding-score-id)
                (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (AQP-FVT.UR_FVT|OwnerKonto snakes-treasury-id) snakes-treasury-id BOOT|SCORE_ENTITY_SCORE snakes-score-id)
                (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (AQP-FVT.UR_FVT|OwnerKonto shares-treasury-id) shares-treasury-id BOOT|SCORE_ENTITY_SCORE shares-score-id)
                (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (AQP-FVT.UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id BOOT|SCORE_ENTITY_SCORE bloodshed-score-id)
                (format "AQP-BOOT Step 9 done. score-entities=[sub=5 coding=1 snakes=1 shares=1]. fvt-ids=[sub-treasury={} coding-treasury={} snakes-treasury={} shares-treasury={}]. NEXT=Step10:C_IssueMultipletFamily."
                    [
                        sub-treasury-id coding-treasury-id snakes-treasury-id shares-treasury-id
                    ]
                )
            )
        )
    )
    (defun C_Step9b_AddLateFvtScoreEntities:string
        (patron:string nosferatu-treasury-id:string wondercoach-treasury-id:string stoicism-vault-id:string core-nosferatu-score-id:string core-wondercoach-score-id:string stoic-power-score-id:string)
        @doc "Step 9b — Admit the three late scores (score-entity type 1) on the three Step 8b \
            \ entities: NosferatuDracula -> NosferatuTreasury, WonderCoach -> WonderCoachTreasury, \
            \ StoicPower -> StoicismVault. Independent of Step 9, which admits the nine scores \
            \ the boot ladder itself created. \
            \ A SCORE MAY BE ADMITTED ONCE: fvt-link is written once and never re-pointed, so \
            \ running this twice aborts rather than moving anything."
        ;;
        ;; INPUT — fvt-ids from Step 8b's output; the three score ids from their issue txs
        ;;
        ;; HARD PRECONDITION — EVERY SCORE HERE MUST ALREADY BE EMPLOYED IN A POOL.
        ;;   CORRECTED 2026-10-08. This note used to say Step 7b "must have run, or it has no
        ;;   pool and the aggregate still refuses its stakes" -- i.e. that admitting a pool-less
        ;;   score merely under-earns. It does not. It ABORTS:
        ;;
        ;;     No value found in table ouronet-ns.AQP-POOL_AQP|T|Pool for key: |
        ;;
        ;;   `URC_ResolveScoreEntitySwpair` (05_FVT.pact:1334) binds
        ;;   `(asset-id (UR_AQP|PoolAssetId pool-id))` in an EAGER `let`, so the pool row is read
        ;;   even at fvt-class 1/2 where the value is never used. A BAR pool-link is therefore
        ;;   fatal at admission, not at earning time.
        ;;
        ;;   On chain the two core scores are already pooled by Step 7; StoicPower is not, so
        ;;   STEP 7b MUST LAND BEFORE THIS STEP. Found by the REPL fixture, which minted the three
        ;;   scores and went straight here -- the error above is verbatim from that run.
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                )
                (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                    (AQP-FVT.UR_FVT|OwnerKonto nosferatu-treasury-id)
                    nosferatu-treasury-id BOOT|SCORE_ENTITY_SCORE core-nosferatu-score-id)
                (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                    (AQP-FVT.UR_FVT|OwnerKonto wondercoach-treasury-id)
                    wondercoach-treasury-id BOOT|SCORE_ENTITY_SCORE core-wondercoach-score-id)
                (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                    (AQP-FVT.UR_FVT|OwnerKonto stoicism-vault-id)
                    stoicism-vault-id BOOT|SCORE_ENTITY_SCORE stoic-power-score-id)
                (format "AQP-BOOT Step 9b done. admitted=[{}->{} {}->{} {}->{}]. NEXT=Step12b:C_AddLateFvtRewardLinks."
                    [
                        core-nosferatu-score-id nosferatu-treasury-id
                        core-wondercoach-score-id wondercoach-treasury-id
                        stoic-power-score-id stoicism-vault-id
                    ]
                )
            )
        )
    )
    (defun C_Step10_IssueMultipletFamily:string
        (patron:string ouro-id:string auryn-id:string elite-auryn-id:string ats-0-1-id:string ats-1-2-id:string)
        @doc "Step 10 — Issue chain-wide MultipletFamily (rank 3) for OURO→Auryn→Elite-Auryn Coil/Curl ladder. \
            \ INPUT: live DPTF ids + ATS pair ids (token-0 RT on ats-0-1; token-1 RBT/RT; token-2 RBT)."
        ;;
        ;; family-id = F|ouro-id|auryn-id|elite-auryn-id (deterministic — pass to Step 11)
        ;; REPL: ouro-id, auryn-id, elite-auryn-id from DALOS; ats ids from deployed ATS pairs
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (family-id:string (concat ["F" "|" ouro-id "|" auryn-id "|" elite-auryn-id]))
                )
                (ref-TS02-C3::AQP-FVT|C_IssueMultipletFamily
                    patron patron ouro-id auryn-id elite-auryn-id ats-0-1-id ats-1-2-id
                )
                (format "AQP-BOOT Step 10 done. multiplet-family-id={}. tokens=[ouro={} auryn={} elite={}] ats=[{} {}]. NEXT=Step11:C_IssueTriplet+AddScoreEntity."
                    [family-id ouro-id auryn-id elite-auryn-id ats-0-1-id ats-1-2-id]
                )
            )
        )
    )
    (defun C_Step11_WireFarmTriplet:string
        (patron:string farm-id:string bronze-score-id:string silver-score-id:string golden-score-id:string ouro-id:string multiplet-family-id:string)
        @doc "Step 11 — Issue triplet bundle, admit to OuroLpFarm (type 3), register OURO MULTIPLET_BASE reward. \
            \ Skip when farm-id empty or 'skipped'. INPUT: score ids from Step 6; family id from Step 10 echo."
        ;;
        ;; triplet-id = T|bronze|silver|golden (deterministic from score ids)
        ;; REPL: farm-id from Step 8; ouro-id = lp-denominator; multiplet-family-id from Step 10
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (wire-farm:bool
                        (and
                            (!= farm-id "")
                            (!= farm-id "skipped")
                        )
                    )
                    (triplet-id:string (concat ["T" "|" bronze-score-id "|" silver-score-id "|" golden-score-id]))
                )
                (if wire-farm
                    (do
                        (ref-TS02-C3::AQP-SCR|C_IssueTriplet patron patron bronze-score-id silver-score-id golden-score-id)
                        (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (AQP-FVT.UR_FVT|OwnerKonto farm-id) farm-id BOOT|SCORE_ENTITY_TRIPLET triplet-id)
                        (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (AQP-FVT.UR_FVT|OwnerKonto farm-id) farm-id ouro-id false multiplet-family-id)
                    )
                    true
                )
                (format "AQP-BOOT Step 11 done. farm={} triplet-id={} multiplet-family-id={} ouro-reward={}. NEXT=Step12:C_AddRewardLink."
                    [
                        (if wire-farm farm-id "skipped")
                        (if wire-farm triplet-id "skipped")
                        (if wire-farm multiplet-family-id "skipped")
                        (if wire-farm ouro-id "skipped")
                    ]
                )
            )
        )
    )
    (defun C_Step12_AddFvtRewardLinks:string
        (patron:string sub-treasury-id:string coding-treasury-id:string snakes-treasury-id:string shares-treasury-id:string bloodshed-treasury-id:string reward-auryn-id:string reward-ouroboros-id:string reward-wstoa-id:string)
        @doc "Step 12 — Register reward tokens on treasury FVT entities via C_AddRewardLink (multiplet-family-id BAR). \
            \ SubsidiaryTreasury, SnakesTreasury → Auryn. CodingDivisionTreasury → Wstoa. \
            \ CompanySharesTreasury → Ouroboros. BloodshedTreasury → Auryn AND Wstoa (the only \
            \ multi-reward FVT here). Farm OURO + family is Step 11."
        ;;
        ;; INPUT — fvt-ids from Step 8; reward DPTF ids from live chain
        ;; REPL: AURYN-98c486052a51, DALOS::UR_OuroborosID, DALOS::UR_WrappedStoaID
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (ref-U|CT:module{OuronetConstantsV2} U|CT)
                    (bar:string (ref-U|CT::CT_BAR))
                )
                (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (AQP-FVT.UR_FVT|OwnerKonto sub-treasury-id) sub-treasury-id reward-auryn-id false bar)
                (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (AQP-FVT.UR_FVT|OwnerKonto coding-treasury-id) coding-treasury-id reward-wstoa-id false bar)
                (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (AQP-FVT.UR_FVT|OwnerKonto snakes-treasury-id) snakes-treasury-id reward-auryn-id false bar)
                (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (AQP-FVT.UR_FVT|OwnerKonto shares-treasury-id) shares-treasury-id reward-ouroboros-id false bar)
                ;;BloodshedTreasury earns TWO tokens -- owner ruling 2026-09-19: "add wstoa and
                ;;auryn for now on the pure bloodshed score vault". It is the only FVT here with
                ;;more than one reward; the other four take a single token each.
                ;;
                ;;This is supported by construction, not a workaround: FVT|T|RPS|Global is keyed
                ;;`fvt-id | dptf-id` (RPS::UCk_RpsGlobal), so reward state is per (FVT, token) and
                ;;UR_FVT|EnabledRewardCount exists to count them. Two links are two rows.
                (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (AQP-FVT.UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id reward-auryn-id false bar)
                (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (AQP-FVT.UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id reward-wstoa-id false bar)
                ;;LABELLING FIXED 2026-09-18. This read
                ;;  reward-links=[sub={} coding={} snakes={} shares={}]
                ;;fed with the REWARD TOKEN ids, so `sub=<auryn-id>` looked like it was naming the
                ;;sub-treasury when it was naming what the sub-treasury was linked TO -- and the
                ;;same three reward ids were then printed again under `rewards=`. Arity was always
                ;;correct; the labels were not, and the treasury ids the links actually attach to
                ;;did not appear at all. Now each link is printed as the PAIR it is.
                (format "AQP-BOOT Step 12 done. reward-links=[{}<-auryn {}<-wstoa {}<-auryn {}<-ouroboros {}<-auryn+wstoa]. rewards=[auryn={} wstoa={} ouroboros={}]. Bootstrap complete — ready for inject/stake/collect."
                    [
                        sub-treasury-id coding-treasury-id snakes-treasury-id shares-treasury-id
                        bloodshed-treasury-id
                        reward-auryn-id reward-wstoa-id reward-ouroboros-id
                    ]
                )
            )
        )
    )

    (defun C_Step12b_AddLateFvtRewardLinks:string
        (patron:string nosferatu-treasury-id:string wondercoach-treasury-id:string stoicism-vault-id:string nosferatu-reward-id:string wondercoach-reward-id:string stoicism-reward-id:string)
        @doc "Step 12b — Register one reward token on each Step 8b entity. \
            \ NOT OPTIONAL: an employed score whose FVT has no enabled reward token makes every \
            \ stake abort in the FVT pipeline (05_FVT.pact:1210), so Steps 7b/8b/9b without this \
            \ one build three aggregators nobody can stake into. \
            \ THE REWARD TOKENS ARE PARAMETERS, NOT BAKED IN. Step 12 hardcodes its mapping \
            \ (sub/snakes->Auryn, coding->Wstoa, shares->Ouroboros, bloodshed->both) because \
            \ those were ruled on. Only the Stoicism one has been: owner, 2026-10-08 -- stake \
            \ Stoicism, earn WSTOA. What NosferatuTreasury and WonderCoachTreasury should pay \
            \ has not, so this step asks rather than guessing."
        ;;
        ;; INPUT — fvt-ids from Step 8b; three reward DPTF ids chosen by the operator
        ;;   stoicism-reward-id — WSTOA, per the owner ruling above
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (ref-U|CT:module{OuronetConstantsV2} U|CT)
                    (bar:string (ref-U|CT::CT_BAR))
                )
                (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                    (AQP-FVT.UR_FVT|OwnerKonto nosferatu-treasury-id)
                    nosferatu-treasury-id nosferatu-reward-id false bar)
                (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                    (AQP-FVT.UR_FVT|OwnerKonto wondercoach-treasury-id)
                    wondercoach-treasury-id wondercoach-reward-id false bar)
                (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                    (AQP-FVT.UR_FVT|OwnerKonto stoicism-vault-id)
                    stoicism-vault-id stoicism-reward-id false bar)
                (format "AQP-BOOT Step 12b done. reward-links=[{}<-{} {}<-{} {}<-{}]. The three late entities are now stakeable. NEXT=Step13:C_Step13_CreateCustodiansVault."
                    [
                        nosferatu-treasury-id nosferatu-reward-id
                        wondercoach-treasury-id wondercoach-reward-id
                        stoicism-vault-id stoicism-reward-id
                    ]
                )
            )
        )
    )
    (defun C_Step13_CreateCustodiansVault:string
        (patron:string owner-konto:string custodians-dpsf-id:string ouro-id:string multiplet-family-id:string)
        @doc "Step 13 — stand up the Custodians DELEGATED-STAKING vault: three quintessence score \
            \ MODELS (bronze/silver/golden) + the triplet model every agency instantiates, a class-0 \
            \ FVT, a MULTIPLET_BASE OURO reward on the Step-10 ladder, the HETEROGENEOUS quality \
            \ split, the DSA template, and the pool the Custodians SFT stakes into. \
            \ Issues NO agency — that is Step 14, once per operator."
        ;;
        ;; INPUT
        ;;   custodians-dpsf-id  — the live Custodians DPSF collection id (REPL: DHOC-98c486052a51)
        ;;   ouro-id             — OURO DPTF id; BOTH the FVT common-denominator and the reward token
        ;;   multiplet-family-id — from Step 10. MUST be the OURO|AURYN|ELITEAURYN family: the
        ;;                         quality split routes per-mille across t0/t1/t2 OF THIS LADDER, so
        ;;                         a different family silently redirects every payout.
        ;; OUTPUT — fvt-id, pool-id, the four model ids. Step 14 needs the triplet model id.
        ;;
        ;; ORDER IS FORCED, not stylistic:
        ;;   * C_SetQualitySplit's own guard (04_RPS.pact UEV_QualitySplitContext) demands the reward
        ;;     link already exist, BE MULTIPLET_BASE, and carry an ACTIVE family. A reward link is
        ;;     MULTIPLET_BASE precisely when C_AddRewardLink is passed a family id instead of BAR.
        ;;     So: family (Step 10) -> reward link -> split. It cannot be reordered.
        ;;   * C_DefineDelegationVault requires the FVT to exist and be class 0, owned by patron.
        ;;   * The pool is issued here but its scores are added in Step 14 — they do not exist until
        ;;     an agency instantiates the model.
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (fvt-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_CUSTODIANS_VAULT))
                    (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_CUSTODIANS))
                    (bronze-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_BRONZE))
                    (silver-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_SILVER))
                    (golden-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_GOLDEN))
                    (triplet-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_TRIPLET))
                    (og-boost-class-id:string (ref-U|DALOS::UDC_Makeid BOOT|CUSTODIANS_OG_BOOST_CLASS))
                    ;;Anchor executor = the anchored SFT collection's owner, read not assumed.
                    (custodians-dpsf-owner:string
                        (AQP-ANK.URC_AnchorableAssetOwner custodians-dpsf-id [false true]))
                )
                ;; 1. the OG-Founder ANCHOR (+5%) and the boost class it creates. `acnoi` true means
                ;;    the next argument is a NAME to create rather than an existing class id.
                ;;    Issued once, here: the class is shared by every agency's scores (Step 14
                ;;    links them), which is what makes the 5% apply to a user's WHOLE staked
                ;;    quintessence rather than only the golden lane.
                (ref-TS02-C3::AQP-ANK|C_IssueSemiFungibleAnchor patron custodians-dpsf-owner BOOT|CUSTODIANS_OG_ANCHOR
                    custodians-dpsf-id true BOOT|CUSTODIANS_OG_BOOST_CLASS
                    BOOT|CUSTODIANS_ANK_PRECISION BOOT|CUSTODIANS_OG_PROMILE BOOT|CUSTODIANS_OG_NONCE)
                ;; 2. the three single models — score-class 3 (SemiFungible); v1 models are SF-only.
                ;;    Each carries og-boost-class-id, so every score minted from them is boost-linked
                ;;    AT ISSUE by the vault's rule. The agency never chooses.
                (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_BRONZE
                    3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                    BOOT|CUSTODIANS_NONCES_BRONZE BOOT|CUSTODIANS_VALUE_BRONZE og-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_SILVER
                    3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                    BOOT|CUSTODIANS_NONCES_SILVER BOOT|CUSTODIANS_VALUE_SILVER og-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_GOLDEN
                    3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                    BOOT|CUSTODIANS_NONCES_GOLDEN BOOT|CUSTODIANS_VALUE_GOLDEN og-boost-class-id)
                ;; 3. the triplet model — what every agency instantiates, so all agencies score alike
                (ref-TS02-C3::AQP-SCR|C_CombineTripletScoreModel patron patron BOOT|MODEL_CUSTODIANS_TRIPLET
                    bronze-model-id silver-model-id golden-model-id)
                ;; 4. the class-0 FVT. common-denominator is a REAL DPTF here, not BAR: DSA capture
                ;;    arithmetic is denominated in it, which is the whole reason class 1/2 is refused.
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_CUSTODIANS_VAULT 0 ouro-id)
                ;; 5. MULTIPLET_BASE reward — the family id is what makes it so
                (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (AQP-FVT.UR_FVT|OwnerKonto fvt-id) fvt-id ouro-id false multiplet-family-id)
                ;; 6. the heterogeneous split across the OURO|AURYN|ELITEAURYN ladder
                (ref-TS02-C3::AQP-FVT|C_SetQualitySplit patron (AQP-FVT.UR_FVT|OwnerKonto fvt-id) fvt-id ouro-id
                    BOOT|REWARD_MODE_HETEROGENEOUS
                    BOOT|CUSTODIANS_SPLIT_BRONZE BOOT|CUSTODIANS_SPLIT_SILVER BOOT|CUSTODIANS_SPLIT_GOLDEN)
                ;; 7. the DSA template — unit-score sets the node bar AND, at half, the agency bar
                ;;    multiplet-family-id is the PureV39 LADDER PIN: every MULTIPLET_BASE lane added
                ;;    to this vault afterwards must name this same family. Step 5's lane above already
                ;;    does -- it is the SAME binding -- and it is admitted before the pin exists
                ;;    anyway, which is why the order of 5 and 7 does not matter. A PLAIN lane (say a
                ;;    flat VESTA line paid across the whole score, regardless of rung) carries no
                ;;    family and is admissible at any point.
                (ref-TS02-C3::AQP-DSA|C_DefineDelegationVault patron patron fvt-id triplet-model-id
                    BOOT|CUSTODIANS_UNIT_SCORE multiplet-family-id)
                ;; 8. the pool the Custodians SFT stakes into — aqp-class 3 (DPSF)
                (ref-TS02-C3::AQP-POOL|C_Issue patron custodians-dpsf-owner BOOT|POOL_CUSTODIANS custodians-dpsf-id 3)
                (format "AQP-BOOT Step 13 done. fvt={} pool={} triplet-model={} models=[bronze={} silver={} golden={}] og-boost-class={} (+5%% on nonce 4) unit-score={} (agency gate {}). NEXT=Step13a:C_Step13a_ConfigureDsaOracleGlobals -- RUN IT WITH external-oracle-on=false BEFORE any agency opens, or every agency captures ZERO: the switch DEFAULTS TO TRUE and TRUE with no oracle write means an effective capture of 0."
                    [
                        fvt-id pool-id triplet-model-id
                        bronze-model-id silver-model-id golden-model-id
                        (ref-U|DALOS::UDC_Makeid BOOT|CUSTODIANS_OG_BOOST_CLASS)
                        BOOT|CUSTODIANS_UNIT_SCORE (/ (dec BOOT|CUSTODIANS_UNIT_SCORE) 2.0)
                    ]
                )
            )
        )
    )
    (defun C_Step13a_ConfigureDsaOracleGlobals:string
        (patron:string executor:string external-oracle-on:bool oracle-validity-seconds:integer)
        @doc "Step 13a — set the two GLOBAL DSA oracle knobs: the external-oracle switch and the \
            \ freshness window. SINGULAR AND PROTOCOL-WIDE -- not per vault, not per agency -- so \
            \ it runs once for the whole system, and it runs BEFORE the first agency opens."
        ;;
        ;; INPUT
        ;;   external-oracle-on      — true  => an agency captures only while its last oracle write
        ;;                              is fresher than the window below; with no write, or a stale
        ;;                              one, it captures ZERO.
        ;;                              false => oracling is bypassed system-wide and every agency
        ;;                              captures its STORED weight.
        ;;   oracle-validity-seconds — the freshness horizon. 90000 (25h) is the designed value: a
        ;;                              daily reporter that runs an hour late still counts.
        ;;
        ;; WHY THIS STEP EXISTS WHEN THE DEFAULTS ARE ALREADY CORRECT. RPS reads both knobs with
        ;; `with-default-read`, defaulting to {external-oracle: true, oracle-validity: 25h}, so a
        ;; system where this has never run already behaves correctly and NOTHING HERE IS REQUIRED
        ;; for correctness. What a default cannot do is be turned OFF -- and OFF is the setting a
        ;; vault needs on the day it opens, because ON plus no oracle write means the first agency
        ;; captures nothing. Run it with `false` to commission the vault, then Step 13b + 14b, then
        ;; run it again with `true` once a reporter is actually writing. Idempotent in both
        ;; directions; it writes one single-row config and reads nothing per-agency.
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                )
                ;; 1. the switch. OFF ⇒ stored weight captures; ON ⇒ the freshness gate applies.
                (ref-TS02-C3::AQP-DSA|A_ToggleExternalOracle patron executor external-oracle-on)
                ;; 2. the window. Set second: it is meaningless while the switch is off, and
                ;;    setting it first would leave a tx where the horizon moved for nobody.
                (ref-TS02-C3::AQP-DSA|A_SetOracleValidity patron executor oracle-validity-seconds)
                (format "AQP-BOOT Step 13a done. external-oracle={} oracle-validity={}s ({}h). {} NEXT=Step14:CC_Step14_OpenCustodiansAgency while oracling is OFF. Step13b is for LATER: it registers the reporter guard AND arms the staleness clock in one inseparable operation, so running it before a reporter exists zeroes every agency."
                    [
                        external-oracle-on oracle-validity-seconds
                        (round (/ (dec oracle-validity-seconds) 3600.0) 2)
                        (if external-oracle-on
                            "Agencies now capture ONLY on a fresh oracle write -- capture is 0 until one lands."
                            "Oracling BYPASSED -- every agency captures its stored weight, no oracle needed.")
                    ]
                )
            )
        )
    )
    (defun C_Step13b_SetCustodiansOracleAuth:string
        (patron:string executor:string fvt-id:string oracle-guard:guard)
        @doc "Step 13b — register the delegated ORACLE GUARD on the Custodians vault and arm the \
            \ oracle-on expiry. Once per VAULT. The guard registered here is the only authority \
            \ under which Step 14b's writes are accepted, for every agency of this vault."
        ;;
        ;; INPUT
        ;;   fvt-id       — CARRIED FROM STEP 13's OUTPUT STRING. Never recomputed here; see the
        ;;                  file header, and Step 14's INPUT block for what recomputing costs.
        ;;   executor     — MUST BE THE FVT OWNER. DSA|C>SET-ORACLE-AUTH binds (= executor
        ;;                  fvt-owner) and then enforces ownership of that same derived account,
        ;;                  so a wrong executor is refused rather than quietly accepted.
        ;;   oracle-guard — the reporter's guard: a keyset guard for a keypair the operator holds,
        ;;                  or a capability guard for a module reporting on their behalf. This is
        ;;                  the single value that decides who may move an agency's capture, which
        ;;                  is why it is an argument and is derived from nothing.
        ;;
        ;; WHAT IT ALSO DOES, which the name does not say: it sets the FVT's oracle-on flag, which
        ;; ARMS the expiry. From this call onward an agency's capture goes stale once its last
        ;; write is older than the Step-13a window. Registering the guard and arming the clock is
        ;; one operation in DSA and cannot be split -- so do not run this until a reporter exists,
        ;; or run Step 13a with `false` first.
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                )
                (ref-TS02-C3::AQP-DSA|C_SetOracleAuth patron executor fvt-id oracle-guard)
                (format "AQP-BOOT Step 13b done. Oracle authority registered on vault {} and the oracle-on expiry is ARMED. Capture now requires a write fresher than the global validity window. NEXT=Step14:CC_Step14_OpenCustodiansAgency (per operator), then Step14b per agency."
                    [fvt-id]
                )
            )
        )
    )
    (defun CC_Step14_OpenCustodiansAgency:string
        (patron:string agency-name:string fvt-id:string pool-id:string triplet-model-id:string
         custodians-dpsf-id:string stake-nonces:[integer] fee-per-mille:integer)
        @doc "Step 14 — open ONE Custodians agency: instantiate the triplet model for this operator, \
            \ HEAVY (CC_): reaches RPS::URH_FvtEnabledScoreEntityIdsForFvt through CC_OpenAgency's \
            \ stake leg, so its cost scales with the vault's score-entity count, not with a constant. \
            \ employ its three scores in the Custodians pool, then open the agency and stake in one \
            \ atomic Talos call. Run once per operator; the first run is the vault's first agency."
        ;;
        ;; INPUT
        ;;   patron         — THE OPERATOR. There is deliberately no separate operator parameter:
        ;;                    the operator is whoever calls. C_AdmitAgency admits with
        ;;                    `XE_AdmitDelegationMember fvt-id score-entity-id PATRON`, and
        ;;                    FVT|XE>ADMIT-DELEGATION then enforces `silver-owner == operator` plus
        ;;                    that operator's account ownership -- while CC_OpenAgency stakes from
        ;;                    patron too. An earlier draft took an `operator-konto` alongside
        ;;                    `patron`; it could only ever be the same value, and passing anything
        ;;                    else failed inside RPS with a message naming neither parameter. The
        ;;                    test passed because both were KST.ANHD, which is exactly how a
        ;;                    parameter that cannot vary looks like one that can.
        ;;                    The operator need NOT be the vault owner -- only the caller.
        ;;   agency-name    — names the three scores <agency-name>Bronze/Silver/Golden, so it must be
        ;;                    unique per agency or the second one collides on the branding table.
        ;;   fvt-id         — CARRIED FROM STEP 13's OUTPUT STRING. All three of these were
        ;;   pool-id          RECOMPUTED here with UDC_Makeid until 2026-11-22, which is the
        ;;   triplet-model-id exact mis-wiring the file header warns about: UDC_Makeid returns
        ;;                    `<ticker>-<12 chars of prev-block-hash>`, so an id recomputed in a
        ;;                    LATER BLOCK than the one that created the entity does not match it.
        ;;                    Step 13 creates all three and echoes all three precisely so this step
        ;;                    can be fed them; it derived them instead and ignored the echo.
        ;;                    THE REPL CANNOT FAIL ON THIS -- the whole suite shares one
        ;;                    prev-block-hash, so [6.2.9] passed while mainnet could not have.
        ;;                    On mainnet Step 14 would have looked up a CustodiansVault-<other hash>
        ;;                    that does not exist and aborted inside AQP-FVT, naming an id the
        ;;                    operator never typed.
        ;;   stake-nonces   — the operator's OWN opening stake, e.g. [-1 -2 -3] for fragments of all
        ;;                    three tiers. This is not optional: UEV_OpenGate is TERMINAL inside
        ;;                    CC_OpenAgency, so a stake too small to reach unit-score/2 reverts the
        ;;                    whole open rather than leaving a half-built agency.
        ;;   fee-per-mille  — 1..500 (0.1%..50%), skimmed from DELEGATORS only, never the operator.
        ;;                    SET BY THE OPERATOR AT OPEN. Only the VAULT OWNER may change it
        ;;                    afterwards (DSA|C>SET-AGENCY-FEE enforces `executor == fvt-owner`),
        ;;                    and the change reprices only FUTURE injects.
        ;;
        ;; WHY THE POOL LINKS HAPPEN HERE AND NOT IN STEP 13: the scores do not exist until this
        ;; call mints them, and RPS's FVT|XE>ADMIT-DELEGATION requires the SILVER score to carry a
        ;; pool link before it will admit the triplet. Employ-then-open, per agency.
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (ref-SCR:module{AcquisitionScoresV12} AQP-SCORE)
                    ;;PureV40: Step 14 now names the stake AMOUNT, so it needs the reader the
                    ;;Talos wrapper used to call on its behalf.
                    (ref-DPDC:module{DpdcV3} DPDC)
                    (pool-owner:string (AQP-POOL.URC_AqpOwnerKonto pool-id))
                )
                ;; 1. the factory: 3 scores + their SF definitions + the triplet, in one call
                (ref-TS02-C3::AQP-SCR|C_IssueScoreFromModel patron patron triplet-model-id agency-name)
                (let
                    (
                        (bronze-id:string (ref-U|DALOS::UDC_Makeid (concat [agency-name "Bronze"])))
                        (silver-id:string (ref-U|DALOS::UDC_Makeid (concat [agency-name "Silver"])))
                        (golden-id:string (ref-U|DALOS::UDC_Makeid (concat [agency-name "Golden"])))
                    )
                    ;; 2. employ all three in the Custodians pool (silver's link is the one admission reads).
                    ;;    NOTE what is NOT here: boost-class links. Those used to be three explicit
                    ;;    C_CreateScoreBoostClassLink calls at this point, which was the defect --
                    ;;    they were made by the AGENCY, so an agency could decline the vault's anchor
                    ;;    or point at another class. The class now rides on the MODEL and is applied
                    ;;    by XI_IssueOneFromModel at issue, so step 1 above already linked all three.
                    ;;    The vault admin defines how a score behaves; the agency just opens.
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-owner pool-id bronze-id)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-owner pool-id silver-id)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-owner pool-id golden-id)
                    ;; 3. admit + stake + gate, atomically
                    (ref-TS02-C3::AQP-DSA|CC_OpenAgency patron patron fvt-id pool-id
                        (ref-SCR::UC_ComputeTripletId bronze-id silver-id golden-id)
                        ;;THE WHOLE BALANCE, SAID OUT LOUD (PureV40). CC_OpenAgency used to derive
                        ;;this itself; AQP-BOOT's Step 14 is a bootstrap that genuinely does stake
                        ;;the operator's entire holding, so it passes exactly what the wrapper
                        ;;used to compute. An operator opening by hand now chooses.
                        fee-per-mille custodians-dpsf-id stake-nonces
                        (ref-DPDC::UR_AccountNoncesSupplies patron custodians-dpsf-id true stake-nonces))
                    (format "AQP-BOOT Step 14 done. agency={} triplet={} operator={} fee={}/1000 scores=[bronze={} silver={} golden={}]. NEXT=Step15:C_Step15_CreateVestaPoolAndScores while oracling is OFF -- Step14b (the oracle write) only matters once Step13b has armed it. Repeat THIS step per operator first. OLD HINT: C_SetOracleAuth then C_OracleWrite — capture stays 0 until an oracle reports nodes."
                        [
                            agency-name
                            (ref-SCR::UC_ComputeTripletId bronze-id silver-id golden-id)
                            patron fee-per-mille bronze-id silver-id golden-id
                        ]
                    )
                )
            )
        )
    )
    (defun C_Step14b_WriteCustodiansOracle:string
        (patron:string fvt-id:string triplet-id:string nodes:integer uptime:integer)
        @doc "Step 14b — the COMMISSIONING oracle write for one agency: report its {nodes, uptime} \
            \ and recompute its capture against a fresh timestamp. Once per agency to bring it \
            \ online; after that the reporter writes DAILY through Talos, not through this module."
        ;;
        ;; INPUT
        ;;   fvt-id      — from Step 13's output.
        ;;   triplet-id  — from STEP 14's output, which prints it as `triplet=`. This is the
        ;;                 agency's score-entity id, and it is a PARAMETER for the same reason
        ;;                 Step 14's three ids are: it is built from three UDC_Makeid score ids
        ;;                 minted in Step 14's block, so recomputing it in a later block yields an
        ;;                 id for an agency that does not exist. DSA refuses it with "Score entity
        ;;                 is not a delegation member", which names neither the step nor the block.
        ;;   nodes       — nodes the operator is actually running, >= 0.
        ;;   uptime      — per-mille, 0..1000. 1000 is full; a shortfall is not lost, it is routed
        ;;                 to the vault's royalty pool, which the owner later disposes of.
        ;;
        ;; AUTHORISED BY A GUARD, NOT BY THIS MODULE'S ADMIN KEY. DSA|A>ORACLE-WRITE enforces the
        ;; guard registered in Step 13b, so GOV|AQP_BOOT_ADMIN is NOT sufficient on its own and is
        ;; not claimed here -- this step holds no with-capability of its own. The oracle's guard
        ;; must be satisfied by the transaction's signatures, exactly as for a routine daily write.
        ;; That is deliberate: a boot helper that could move capture on its admin key alone would
        ;; be a second, quieter authority over every agency's payout.
        ;;
        ;; WHY IT IS HERE AT ALL, given that it is a recurring operation rather than a boot one:
        ;; while external-oracle is ON an agency captures ZERO until its first write lands, so the
        ;; first write is part of commissioning the vault and belongs in the step chain. The
        ;; SECOND onwards do not, and are not modelled here.
        (let
            (
                (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
            )
            (ref-TS02-C3::AQP-DSA|C_OracleWrite patron fvt-id triplet-id nodes uptime)
            (format "AQP-BOOT Step 14b done. Agency {} reported nodes={} uptime={}/1000 on vault {}; capture recomputed with a fresh timestamp. {} NEXT=Step15:C_Step15_CreateVestaPoolAndScores."
                [
                    triplet-id nodes uptime fvt-id
                    (if (= uptime 1000)
                        "Full uptime -- nothing routed to royalty."
                        (format "Shortfall of {}/1000 routed to the vault royalty pool." [(- 1000 uptime)]))
                ]
            )
        )
    )
    (defun C_Step15_CreateVestaPoolAndScores:string
        (patron:string owner-konto:string vesta-id:string vesta-boost-class-id:string)
        @doc "Step 15 -- ONE Vesta pool, TWO scores. \
            \ \
            \ ONE POOL HOLDS ALL FOUR VESTA VARIANTS AND NEEDS NO HELP TO DO IT. A class-1 pool \
            \ is issued over a single NATIVE dptf and admits that token's VST satellite family \
            \ automatically: `URC_StakeTrueFungibleDptfMatchesPool` admits the native id and \
            \ `DPTF::UR_Frozen` of it, and `URC_StakeOrtoFungibleDpofMatchesPool` admits the \
            \ `Z|` sleeping and `H|` hibernated DPOFs whose stored reverse link is this asset. \
            \ Native + F| + Z| + H| -- the four variants -- stake into this one pool, each \
            \ weighted by its own multiplier on the score row. The satellites are SEPARATELY \
            \ MINTED tokens created by `VST|C_Create{Frozen,Sleeping,Hibernating}Link`, not \
            \ string prefixes, which is why the pool matches by stored link and never by \
            \ `take 2`. Nothing here creates them; VST-FORGE will. \
            \ \
            \ TWO SCORES OVER ONE STAKE, AND ONLY ONE OF THEM IS BOOSTED: \
            \ \
            \   UnifiedMiningIndex  NO BOOST CLASS AT ALL. This is the score the Unity Vesta \
            \                       Vault captures -- `A_MakeScoreCritical` binds THIS one -- \
            \                       and its payout is native Unity, computed on StoaChain where \
            \                       no Ouronet boost reaches. A booster here would create a \
            \                       multiplier AQP can see and the UVV cannot. \
            \   VestaPower          boosted by VestaBooster. Feeds the Vesta Maker Vault. \
            \ \
            \ WHY TWO AND NOT ONE, MECHANICALLY: a score row carries ONE `boost-class-link`. \
            \ The two halves of a Vesta stake need different treatment -- one boosted, one \
            \ deliberately not -- and a single score cannot express that. \
            \ \
            \ ORDERING. The VestaBooster link is made HERE, before anything is staked and \
            \ before the Unified Mining Index is made critical. `C_CreateScoreBoostClassLink` \
            \ refuses a score with `nzs-count != 0` and refuses a CRITICAL score outright \
            \ (`UEV_ScoreNotCritical`). So: this step, THEN `AQP-SCR|A_MakeScoreCritical`, THEN \
            \ stakers. \
            \ \
            \ !! MAINNET: PASTE <vesta-boost-class-id> FROM STEP 3's OUTPUT."
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_VESTA))
                    (umi-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_UNIFIED_MINING))
                    (vp-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_VESTA_POWER))
                    (stake-asset-owner:string
                        (AQP-POOL.URC_AqpOwnerKontoFromClassAndAsset
                            BOOT|POOL_CLASS_TF vesta-id))
                )
                (ref-TS02-C3::AQP-POOL|C_Issue
                    patron stake-asset-owner BOOT|POOL_VESTA vesta-id BOOT|POOL_CLASS_TF)
                (ref-TS02-C3::AQP-SCR|C_IssueTrueFungibleScore
                    patron owner-konto BOOT|SCORE_UNIFIED_MINING BOOT|PRECISION BOOT|MX_FROZEN)
                (ref-TS02-C3::AQP-SCR|C_IssueTrueFungibleScore
                    patron owner-konto BOOT|SCORE_VESTA_POWER BOOT|PRECISION BOOT|MX_FROZEN)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron stake-asset-owner pool-id umi-id)
                (ref-TS02-C3::AQP-POOL|C_AddScore patron stake-asset-owner pool-id vp-id)
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink
                    patron owner-konto vp-id vesta-boost-class-id)
                (format "AQP-BOOT Step 15 done. pool={} asset={} scores=[unified-mining-index={} (UNBOOSTED, for the UVV) vesta-power={} (VestaBooster {})]. The four Vesta legs all stake here. NEXT=Step16:C_CreateVestaVaults; A_MakeScoreCritical on the Unified Mining Index AFTER this step, never before."
                    [pool-id vesta-id umi-id vp-id vesta-boost-class-id]
                )
            )
        )
    )
    (defun C_Step16_CreateVestaVaults:string
        (patron:string owner-konto:string unified-mining-score-id:string vesta-power-score-id:string vesta-id:string wstoa-id:string)
        @doc "Step 16 -- the two vaults over the Vesta stake. \
            \ \
            \ VestaMinerVault  employs the Unified Mining Index. It is the OURONET REFLECTION of \
            \                  the Unity Vesta Vault: the UVV pays NATIVE Unity on StoaChain \
            \                  against this same score, and this vault is how that index earns \
            \                  ordinary Ouronet tokens. ONE REAL LANE, WSTOA. Its native Unity \
            \                  yield is a VIRTUAL lane -- there is no `RPS|Global` row for it, \
            \                  because that payout happens entirely on the StoaChain side via \
            \                  `XB_UVV|Sync` and `C_UVV|Collect`. Nothing in AQP knows about it, \
            \                  and nothing in AQP should. \
            \ VestaMakerVault  employs Vesta Power, boosted by VestaBooster. ONE LANE, Vesta -- \
            \                  the 13%% share. \
            \ \
            \ HARD PRECONDITION: both scores must ALREADY be employed in a pool (Step 15). \
            \ `URC_ResolveScoreEntitySwpair` binds the pool row in an EAGER `let`, so a BAR \
            \ aqpool-link is fatal AT ADMISSION, not later at earning time. \
            \ \
            \ STEP 12's RULE APPLIES AND IS NOT OPTIONAL: an employed score whose FVT has no \
            \ enabled reward token makes every stake into it ABORT in the FVT pipeline."
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (ref-U|CT:module{OuronetConstantsV2} U|CT)
                    (miner-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_VESTA_MINER))
                    (maker-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_VESTA_MAKER))
                )
                (let
                    (
                        (bar:string (ref-U|CT::CT_BAR))
                    )
                    (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                        BOOT|FVT_VESTA_MINER BOOT|FVT_CLASS_VAULT BOOT|TREASURY_COMMON)
                    (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                        BOOT|FVT_VESTA_MAKER BOOT|FVT_CLASS_VAULT BOOT|TREASURY_COMMON)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                        (AQP-FVT.UR_FVT|OwnerKonto miner-id)
                        miner-id BOOT|SCORE_ENTITY_SCORE unified-mining-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                        (AQP-FVT.UR_FVT|OwnerKonto maker-id)
                        maker-id BOOT|SCORE_ENTITY_SCORE vesta-power-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (AQP-FVT.UR_FVT|OwnerKonto miner-id) miner-id wstoa-id false bar)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (AQP-FVT.UR_FVT|OwnerKonto maker-id) maker-id vesta-id false bar)
                    (format "AQP-BOOT Step 16 done. vesta-miner={} (score {}, lane wstoa={}, plus the VIRTUAL native-Unity lane via the UVV) vesta-maker={} (score {}, lane vesta={} -- the 13%% share). NEXT=Step17:C_CreateUnityVault."
                        [miner-id unified-mining-score-id wstoa-id
                         maker-id vesta-power-score-id vesta-id]
                    )
                )
            )
        )
    )
    (defun C_Step17_CreateUnityVault:string
        (patron:string owner-konto:string unity-dptf-id:string unity-boost-class-id:string vesta-id:string)
        @doc "Step 17 -- the Unity Vault: stake the WRAPPED Unity DPTF, earn Vesta. \
            \ \
            \ THE ONLY PLACE UNITY IS A STAKE RATHER THAN A REWARD, and the answer to the \
            \ question the system did not previously have one for -- what a Unity holder does \
            \ with Unity besides move it. The 6%% share is the interest on holding. \
            \ \
            \ IT IS THE WRAPPED DPTF, NOT THE NATIVE COIN, and it has to be: AQP pools stake \
            \ DPTFs, and native Unity lives in `stoa-ns` where AQP cannot reach. So the staking \
            \ path is wrap-then-stake, and the Unity DPTF's own transfer fee is a separate \
            \ question settled on the UNITY side. \
            \ \
            \ UnityBooster BOOSTS THIS SCORE AND NOTHING ELSE (owner, 2026-11-21). An earlier \
            \ draft put it on the Unified Mining Index; that was wrong, because the UMI's payout \
            \ is native Unity computed on StoaChain, where an Ouronet boost cannot be seen. A \
            \ boost belongs where the reward it multiplies is actually paid. \
            \ \
            \ !! MAINNET: PASTE <unity-boost-class-id> FROM STEP 3's OUTPUT."
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (ref-U|CT:module{OuronetConstantsV2} U|CT)
                    (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_UNITY))
                    (score-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_UNITY_POWER))
                    (fvt-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_UNITY_VAULT))
                    (stake-asset-owner:string
                        (AQP-POOL.URC_AqpOwnerKontoFromClassAndAsset
                            BOOT|POOL_CLASS_TF unity-dptf-id))
                )
                (let
                    (
                        (bar:string (ref-U|CT::CT_BAR))
                    )
                    (ref-TS02-C3::AQP-POOL|C_Issue
                        patron stake-asset-owner BOOT|POOL_UNITY unity-dptf-id BOOT|POOL_CLASS_TF)
                    (ref-TS02-C3::AQP-SCR|C_IssueTrueFungibleScore
                        patron owner-konto BOOT|SCORE_UNITY_POWER BOOT|PRECISION BOOT|MX_FROZEN)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron stake-asset-owner pool-id score-id)
                    (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink
                        patron owner-konto score-id unity-boost-class-id)
                    (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                        BOOT|FVT_UNITY_VAULT BOOT|FVT_CLASS_VAULT BOOT|TREASURY_COMMON)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                        (AQP-FVT.UR_FVT|OwnerKonto fvt-id)
                        fvt-id BOOT|SCORE_ENTITY_SCORE score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (AQP-FVT.UR_FVT|OwnerKonto fvt-id) fvt-id vesta-id false bar)
                    (format "AQP-BOOT Step 17 done. vault={} pool={} asset={} score={} (UnityBooster {}) lane vesta={} -- the 6%% share. NEXT=Step18:C_CreateSilverStoaLpFarm."
                        [fvt-id pool-id unity-dptf-id score-id unity-boost-class-id vesta-id]
                    )
                )
            )
        )
    )
    (defun C_Step18_CreateSilverStoaLpFarm:string
        (patron:string owner-konto:string sstoa-lp-id:string lp-denominator-id:string stoa-boost-class-id:string vesta-id:string)
        @doc "Step 18 -- the SilverStoa LP farm, and the first score link StoaBooster has had. \
            \ \
            \ ONE LP, ONE POOL, ONE SCORE, ONE FARM. <sstoa-lp-id> is the LP of the TRIPLE \
            \ pair SSTOA-OURO-WSTOA -- a single token, and the SAME token the OuroLpFarm \
            \ already employs. \
            \ \
            \ COLLAPSED FROM TWO LINES, 2026-11-22. The previous shape took an SSTOA-Vesta LP \
            \ and an SSTOA-Unity LP and built a pool and a score for each. There are no such \
            \ pairs: there is one triple pair. The old shape could only be satisfied by \
            \ passing the same id twice, which is what the REPL fixture did -- and that built \
            \ two pools and two scores over one asset while every assertion passed, because \
            \ every one of them was satisfied by the alias. \
            \ \
            \ ---------------------------------------------------------------------------- \
            \ WHY A SEPARATE POOL, WHEN A SECOND SCORE ON THE EXISTING POOL WOULD BE LESS \
            \ WORK. Because that second score is the thing this design exists to prevent, and \
            \ NOTHING IN AQP PREVENTS IT -- the segregation is a configuration decision, not \
            \ a structural guarantee. Stated plainly because an earlier version of this note \
            \ claimed the opposite. \
            \ \
            \ THE DOUBLE-DIP THAT IS AVAILABLE. `UEV_AddScorePoolAndScore` admits slots 0..6, \
            \ i.e. SEVEN scores per pool, with no class-0 exception -- the schema's remark \
            \ that a class-0 pool employs \"one score\" is intent, not an enforce. A second \
            \ class-0 score denominated in SSTOA is LEGAL on the Ouro pool, because the \
            \ class-0 rule is `(contains lp-denom pool-tokens)` and SSTOA is a member of the \
            \ triple pair. Add it to slot 1 and link it to this farm and ONE STAKE EARNS IN \
            \ BOTH: `URHC_BuildStakeSettleBundle` takes `URC_PoolActiveScoreIds pool-id` -- \
            \ ALL of them -- and `URC_SettleDistinctFvtLinks` resolves the set to DISTINCT \
            \ FVTs, plural. That is a supported capability of AQP and may be wanted \
            \ elsewhere; it is not wanted here. \
            \ \
            \ WHAT A SEPARATE POOL BUYS, AND IT IS ARITHMETIC RATHER THAN A RULE. Staking is \
            \ CUSTODIAL: `AQP::XE_TrueFungibleTransfer` phase 1.1 is a real \
            \ `TFT::C_Transfer owner -> AQP|SC_NAME`, so staked LP LEAVES the holder's \
            \ account. A holder of 100 LP who stakes it into the Ouro pool has 0 left for \
            \ this one. Two pools over one asset are a CHOICE OF DESTINATION. \
            \ \
            \ AND THE BOOKS STAY APART. `AQP|T|DPTFTracker` is keyed \
            \ `pool | dptf | owner | beneficiary`; `SCR|T|UserScore` is keyed \
            \ `account | pool | score`. The one table that is NOT pool-keyed is \
            \ `AQP|T|BenDptfTotal` (`beneficiary | dptf`), and it is not a hole: the custody \
            \ defcap ANDs its cross-pool `rollup-ok` with a per-pool \
            \ `tracker-ok (>= staked-bal amount)`, so the per-pool check binds and the rollup \
            \ is a redundant floor. Its only other reader is `AQP|C>SYNC-TF-ANCHORS`, \
            \ deliberately pool-agnostic ANK repair. \
            \ ---------------------------------------------------------------------------- \
            \ \
            \ <lp-denominator-id> IS `DALOS::UR_SilverStoaID` ON MAINNET. It is a parameter \
            \ rather than a derived constant because the mechanism is denominator-agnostic \
            \ and the REPL fixture has no SSTOA pair -- the suite exercises the identical \
            \ code path with a member of the pair it does have. A class-0 score's \
            \ `lp-denominator` is a VALIDATION KEY against the pair's token list, not a \
            \ valuation multiplier. \
            \ \
            \ !! MAINNET: the pair must have a NON-ZERO STOA VALUE, which is stronger than \
            \ having liquidity and is the admission test a reader will get wrong. \
            \ `AQP-FVT::C_AddScoreEntity` enforces `(> ghost-weight 0.0)` and \
            \ `URC_ResolveScoreEntityGhostWeight` IS `SWP::UR_StoaValue(swpair)`. Measured in \
            \ the fixture: one pair carries 7,920 of STOA value, while a seven-token euro \
            \ basket with MORE LP supply (10,000,000 against 9,900,000) carries 0.0 and is \
            \ refused. So \"it has liquidity\" is not the test."
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (ref-U|CT:module{OuronetConstantsV2} U|CT)
                    (fvt-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_SILVER_STOA_LP_FARM))
                    (pool:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_SSTOA_LP))
                    (score:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_SSTOA_LP))
                )
                (let
                    (
                        (bar:string (ref-U|CT::CT_BAR))
                        ;;THE POOL GOVERNOR IS DERIVED FROM (class, asset), so it is the SAME
                        ;;konto the Ouro pool has -- both pools sit over one LP whose owner is
                        ;;one swap pair. That is correct: the governor says who may administer
                        ;;a pool, not which pool a stake belongs to.
                        (pool-owner:string (AQP-POOL.URC_AqpOwnerKontoFromClassAndAsset
                                                BOOT|FVT_CLASS_FARM sstoa-lp-id))
                    )
                    (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                        patron owner-konto BOOT|SCORE_SSTOA_LP BOOT|PRECISION
                        lp-denominator-id BOOT|MX_FROZEN BOOT|MX_SLEEPING)
                    (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink
                        patron owner-konto score stoa-boost-class-id)
                    (ref-TS02-C3::AQP-POOL|C_Issue
                        patron pool-owner BOOT|POOL_SSTOA_LP sstoa-lp-id BOOT|FVT_CLASS_FARM)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-owner pool score)
                    (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                        BOOT|FVT_SILVER_STOA_LP_FARM BOOT|FVT_CLASS_FARM lp-denominator-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                        (AQP-FVT.UR_FVT|OwnerKonto fvt-id)
                        fvt-id BOOT|SCORE_ENTITY_SCORE score)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (AQP-FVT.UR_FVT|OwnerKonto fvt-id) fvt-id vesta-id false bar)
                    (format "AQP-BOOT Step 18 done. farm={} (lane vesta={} -- the 34%% share) pool={} score={} lp={} denominated in {}, boosted by StoaBooster {}. The LP is the SSTOA-OURO-WSTOA triple pair LP -- the SAME token the OuroLpFarm takes, in a SEPARATE pool, so staking it is a CHOICE of farm. NEXT=Step19:C_AddLegacyVestaLanes."
                        [fvt-id vesta-id pool score sstoa-lp-id lp-denominator-id
                         stoa-boost-class-id]
                    )
                )
            )
        )
    )
    (defun C_Step19_AddLegacyVestaLanes:string
        (patron:string ouro-lp-farm-id:string stoicism-vault-id:string vesta-id:string unity-dptf-id:string)
        @doc "Step 19 -- lanes on the two entities that ALREADY EXIST on chain. \
            \ \
            \ OuroLpFarm and StoicismVault are live; Steps 11 and 12b gave them their original \
            \ lanes. This adds Vesta beside those -- 27%% to the Ouro LP farm, 20%% to the \
            \ Stoicism vault -- and a UNITY DPTF lane on the Stoicism vault. \
            \ `FVT|T|RPS|Global` is keyed `fvt-id | dptf-id`, so each is a NEW ROW and the \
            \ existing lanes are untouched. \
            \ \
            \ THE STOICISM VAULT IS THE ONLY ENTITY EARNING UNITY ON THE OURONET SIDE, and the \
            \ reason is what it holds: StoicPower, not an index tied to one stake. It is \
            \ therefore where a Unity distribution reaches holders who are neither Vesta stakers \
            \ nor LP providers. \
            \ \
            \ BOTH IDS ARE PASSED IN, NOT DERIVED: they were created in earlier transactions on \
            \ chain and `UDC_Makeid` appends the block hash, so recomputing them here yields \
            \ names that do not exist and the links go nowhere, silently."
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (ref-U|CT:module{OuronetConstantsV2} U|CT)
                    (bar:string (ref-U|CT::CT_BAR))
                )
                (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                    (AQP-FVT.UR_FVT|OwnerKonto ouro-lp-farm-id)
                    ouro-lp-farm-id vesta-id false bar)
                (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                    (AQP-FVT.UR_FVT|OwnerKonto stoicism-vault-id)
                    stoicism-vault-id vesta-id false bar)
                (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                    (AQP-FVT.UR_FVT|OwnerKonto stoicism-vault-id)
                    stoicism-vault-id unity-dptf-id false bar)
                (format "AQP-BOOT Step 19 done. vesta={} lanes on [ouro-lp-farm={} (27%%) stoicism-vault={} (20%%)], plus a unity={} lane on the stoicism vault. NEXT=Step20:CC_SplitVestaEmission."
                    [vesta-id ouro-lp-farm-id stoicism-vault-id unity-dptf-id]
                )
            )
        )
    )
    (defun CC_Step20_SplitVestaEmission:string
        (patron:string executor:string unity-vault-id:string vesta-maker-id:string stoicism-vault-id:string ouro-lp-farm-id:string silver-lp-farm-id:string vesta-id:string amount:decimal)
        @doc "Step 20 -- inject <amount> of Vesta across the five earners at 6/13/20/27/34. \
            \ \
            \    6%% UnityVault        stake Unity DPTF            (UnityBooster) \
            \   13%% VestaMakerVault   stake Vesta, VestaPower     (VestaBooster) \
            \   20%% StoicismVault     StoicPower                  (no booster) \
            \   27%% OuroLpFarm        OURO LP, SnakePower triplet (Bronze/Silver/Golden) \
            \   34%% SilverStoaLpFarm  two SSTOA LP lines          (StoaBooster) \
            \ \
            \ THE VESTA MINER VAULT TAKES NOTHING HERE, and that is the design. It employs the \
            \ Unified Mining Index, whose yield is NATIVE Unity paid by the Unity Vesta Vault on \
            \ StoaChain, plus WSTOA from its own lane. It has no Vesta lane at all, so passing \
            \ it would abort at the reward link rather than quietly mis-pay -- the right failure. \
            \ \
            \ THE FIFTH SHARE IS A REMAINDER, NOT A FIFTH PERCENTAGE. The first four are each \
            \ floored to the token's precision and the last is `amount - (their sum)`. Five \
            \ independent floors would shed dust on every emission for ever with nothing to \
            \ sweep it; the residue lands on the 34%% share, where it is proportionally smallest. \
            \ \
            \ <executor>'s Vesta is debited -- `XE_FvtInjectCore` moves the reward principal out \
            \ of the executor's account, five times. It must hold the full <amount>. \
            \ \
            \ HEAVY (`CC_`): each `CC_Inject` unstales every stale present user on its FVT first."
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV13} TS02-C3)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                )
                (let
                    (
                        (p:integer (ref-DPTF::UR_Decimals vesta-id))
                    )
                    (let
                        (
                            (unity:decimal  (floor (* amount BOOT|VESTA_SPLIT_UNITY_VAULT) p))
                            (maker:decimal  (floor (* amount BOOT|VESTA_SPLIT_VESTA_MAKER) p))
                            (stoic:decimal  (floor (* amount BOOT|VESTA_SPLIT_STOICISM) p))
                            (ouro:decimal   (floor (* amount BOOT|VESTA_SPLIT_OURO_LP) p))
                        )
                        (let
                            (
                                (silver:decimal
                                    (- amount (fold (+) 0.0 [unity maker stoic ouro])))
                            )
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor unity-vault-id vesta-id unity)
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor vesta-maker-id vesta-id maker)
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor stoicism-vault-id vesta-id stoic)
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor ouro-lp-farm-id vesta-id ouro)
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor silver-lp-farm-id vesta-id silver)
                            (format "AQP-BOOT Step 20 done. vesta={} total={} split=[unity-vault={} vesta-maker={} stoicism={} ouro-lp={} silver-lp={}] (the last is the REMAINDER, so the five sum to the input exactly)."
                                [vesta-id amount unity maker stoic ouro silver]
                            )
                        )
                    )
                )
            )
        )
    )
    (defun C_IssueGenericEarningVault:string
        (patron:string owner-konto:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
        @doc "Thin delegate to TS02-C3.AQP-FVT|C_IssueGenericEarningVault. Kept so existing callers \
            \ keep working; the operation itself moved to Talos on 2026-09-19."
        ;;WHY THE BODY MOVED. This used to compose the six TS02-C3 wrappers directly, and each of
        ;;those collects IGNIS on its own -- six collections for one logical operation. The work now
        ;;lives in TS02-C3, composing the six CORE C_ functions and concatenating their cumulators
        ;;into ONE collection. Single-collection billing is a Talos concern, not a citizen one, and
        ;;putting it there also makes the operation a public client feature rather than something
        ;;only the AQP-BOOT admin can reach.
        (TS02-C3.AQP-FVT|C_IssueGenericEarningVault
            patron owner-konto vault-name stake-dptf-id reward-dptf-id)
    )

)

