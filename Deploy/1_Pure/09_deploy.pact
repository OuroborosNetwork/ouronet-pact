;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 9 of 25
;; This is STEP 9 of 26 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-8 must have run first, including the init steps between deploys.
;; 6 source file(s), 340,232 gas measured in the REPL gas model, 292,095 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_01/3_Talos/02_TS01-C1.pact
;;   1_SOVEREIGN/STAGE_01/3_Talos/03_TS01-C2.pact
;;   1_SOVEREIGN/STAGE_01/3_Talos/04_TS01-C3.pact
;;   1_SOVEREIGN/STAGE_01/3_Talos/06_TS01-C4.pact
;;   1_SOVEREIGN/STAGE_01/3_Talos/05_TS01-P.pact
;;   1_SOVEREIGN/STAGE_01/Z_Reads/01_INFO-ZERO.pact
;;
;; TOTAL: 5 interface(s), 6 module(s), 10 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_01/3_Talos/02_TS01-C1.pact
;;      interface  TalosStageOne_ClientOneV4
;;      module     TS01-C1
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/3_Talos/03_TS01-C2.pact
;;      interface  TalosStageOne_ClientTwoV5
;;      module     TS01-C2
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/3_Talos/04_TS01-C3.pact
;;      interface  TalosStageOne_ClientThreeV6
;;      module     TS01-C3
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/3_Talos/06_TS01-C4.pact
;;      interface  TalosStageOne_ClientFourV10
;;      module     TS01-C4
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/3_Talos/05_TS01-P.pact
;;      interface  TalosStageOne_ClientPactsV6
;;      module     TS01-CP
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/Z_Reads/01_INFO-ZERO.pact
;;      module     INFO-ZERO
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_01/3_Talos/02_TS01-C1.pact ================
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_01/0_Interfaces/03_Talos.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface TalosStageOne_ClientOneV4
    @doc "Exposes Ouronets Stage One First Batch of Client Functions \
        \ Modules: DALOS, DPTF and DPOF are included in the First Batch"

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables  ⟨cannot exist in an interface⟩
    ;;{G4}  capabilities
    ;;{G5}  functions

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    ;;{P2}  schemas
    ;;{P3}  tables  ⟨cannot exist in an interface⟩
    ;;{P4}  capabilities
    ;;{P5}  functions

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;{3.2}  schemas
    ;;{3.3}  tables  ⟨cannot exist in an interface⟩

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
    (defun DALOS|C_ControlSmartAccount (patron:string executor:string payable-as-smart-contract:bool payable-by-smart-contract:bool payable-by-method:bool))
    (defun DALOS|C_DeploySmartAccount (executor:string guard:guard stoa:string sovereign:string public:string))
    (defun DALOS|C_DeployStandardAccount (executor:string guard:guard stoa:string public:string))
    (defun DALOS|C_RotateGovernor (patron:string executor:string governor:guard))
    (defun DALOS|C_RotateGuard (patron:string executor:string new-guard:guard safe:bool))
    (defun DALOS|C_RotateStoa (patron:string executor:string stoa:string))
    (defun DALOS|C_RotateSovereign (patron:string executor:string new-sovereign:string))
    (defun DALOS|C_UpdateEliteAccount (patron:string account:string))
    (defun DALOS|C_UpdateEliteAccountSquared (patron:string sender:string receiver:string))
    ;;
    ;;
    (defun DPTF|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun DPTF|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer))
    ;;
    (defun DPTF|C_Issue:list (patron:string executor:string name:[string] ticker:[string] decimals:[integer] can-change-owner:[bool] can-upgrade:[bool] can-add-special-role:[bool] can-freeze:[bool] can-wipe:[bool] can-pause:[bool]))
    (defun DPTF|C_RotateOwnership (patron:string executor:string executee:string id:string))
    (defun DPTF|C_Control (patron:string executor:string id:string cu:bool cco:bool casr:bool cf:bool cw:bool cp:bool))
    (defun DPTF|C_TogglePause (patron:string executor:string id:string toggle:bool))
    (defun DPTF|C_ToggleReservation (patron:string executor:string id:string toggle:bool))
        ;;
    (defun DPTF|C_ToggleFee (patron:string executor:string id:string toggle:bool))
    (defun DPTF|C_SetMinMove (patron:string executor:string id:string min-move-value:decimal))
    (defun DPTF|C_SetFee (patron:string executor:string id:string fee:decimal))
    (defun DPTF|C_SetFeeTarget (patron:string executor:string id:string target:string))
    (defun DPTF|C_DonateFees (patron:string executor:string id:string))
    (defun DPTF|C_ResetFeeTarget (patron:string executor:string id:string))
    (defun DPTF|C_ToggleFeeLock (patron:string executor:string id:string toggle:bool))
        ;;
    (defun DPTF|C_DeployAccount (patron:string executor:string id:string))
    (defun DPTF|C_ToggleFreezeAccount (patron:string executor:string executee:string id:string toggle:bool))
    (defun DPTF|C_ToggleBurnRole (patron:string executor:string executee:string id:string toggle:bool))
    (defun DPTF|C_ToggleMintRole (patron:string executor:string executee:string id:string toggle:bool))
    (defun DPTF|C_ToggleFeeExemptionRole (patron:string executor:string executee:string id:string toggle:bool))
    (defun DPTF|C_ToggleTransferRole (patron:string executor:string executee:string id:string toggle:bool))
        ;;
    (defun DPTF|C_ClearDispo (patron:string executor:string))
    (defun DPTF|C_ClearDispoForeign (patron:string executor:string executee:string))
    (defun DPTF|C_Burn (patron:string executor:string id:string amount:decimal))
    (defun DPTF|C_Mint (patron:string executor:string id:string amount:decimal origin:bool))
    (defun DPTF|C_WipeSlim (patron:string executor:string executee:string id:string amtbw:decimal))
    (defun DPTF|C_Wipe (patron:string executor:string executee:string id:string))
        ;;
    (defun DPTF|C_Transmute (patron:string executor:string id:string transmute-amount:decimal))
    (defun DPTF|C_Transfer (patron:string executor:string executee:string id:string transfer-amount:decimal method:bool))
    (defun DPTF|C_MultiTransfer (patron:string executor:string executee:string id-lst:[string] transfer-amount-lst:[decimal] method:bool))
    (defun DPTF|C_BulkTransfer (patron:string executor:string executee-lst:[string] id:string transfer-amount-lst:[decimal]))
    (defun DPTF|C_MultiBulkTransfer (patron:string executor:string executee-array:[[string]] id-lst:[string] transfer-amount-array:[[decimal]]))
    ;;
    ;;
    (defun DPOF|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun DPOF|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer))
    ;;
    (defun DPOF|C_Issue:list (patron:string executor:string name:[string] ticker:[string] decimals:[integer] can-upgrade:[bool] can-change-owner:[bool] can-add-special-role:[bool] can-transfer-oft-create-role:[bool] can-freeze:[bool] can-wipe:[bool] can-pause:[bool]))
    (defun DPOF|C_RotateOwnership (patron:string executor:string executee:string id:string))
    (defun DPOF|C_Control (patron:string executor:string id:string cu:bool cco:bool casr:bool ctocr:bool cf:bool cw:bool cp:bool sg:bool))
    (defun DPOF|C_TogglePause (patron:string executor:string id:string toggle:bool))
        ;;
    (defun DPOF|C_DeployAccount (patron:string executor:string id:string))
    (defun DPOF|C_ToggleFreezeAccount (patron:string executor:string executee:string id:string toggle:bool))
    (defun DPOF|C_ToggleAddQuantityRole (patron:string executor:string executee:string id:string toggle:bool))
    (defun DPOF|C_ToggleBurnRole (patron:string executor:string executee:string id:string toggle:bool))
    (defun DPOF|C_MoveCreateRole (patron:string executor:string executee:string id:string))
    (defun DPOF|C_ToggleTransferRole (patron:string executor:string executee:string id:string toggle:bool))
        ;;
    (defun DPOF|C_AddQuantity (patron:string executor:string id:string nonce:integer amount:decimal))
    (defun DPOF|C_Burn (patron:string executor:string id:string nonce:integer amount:decimal))
    (defun DPOF|C_Mint (patron:string executor:string id:string amount:decimal meta-data-chain:[object]))
    (defun DPOF|C_WipeSlim (patron:string executor:string executee:string id:string nonce:integer amount:decimal))
    (defun DPOF|CC_WipeHeavy (patron:string executor:string executee:string id:string))
    (defun DPOF|C_WipePure (patron:string executor:string executee:string id:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces}))
    (defun DPOF|C_WipeClean (patron:string executor:string executee:string id:string nonces:[integer]))
    (defun DPOF|Cp_WipeSlice (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces}))
        ;;
    (defun DPOF|C_Transmit (patron:string executor:string executee:string id:string nonces:[integer] amounts:[decimal] method:bool))
    (defun DPOF|C_Transfer (patron:string executor:string executee:string id:string nonces:[integer] method:bool))    
    (defun DPOF|C_BulkTransfer
        (patron:string executor:string executee-lst:[string] id:string nonces-array:[[integer]] method:bool)
    )

)
;;
(module TS01-C1 GOV
    @doc "TALOS Stage 1 Client Functiones Part 1"

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements TalosStageOne_ClientOneV4)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_TS01-C1                            (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|TS01-C1_ADMIN)))
    (defcap GOV|TS01-C1_ADMIN ()                        (enforce-guard GOV|MD_TS01-C1))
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
    (defcap P|TS ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (gap:bool (ref-DALOS::UR_GAP))
            )
            (enforce (not gap) "While Global Administrative Pause is online, no client Functions can be executed")
            (compose-capability (P|TALOS-SUMMONER))
        )
    )
    (defcap P|TALOS-SUMMONER ()
        @doc "Talos Summoner Capability"
        true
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
        (with-capability (GOV|TS01-C1_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|TS01-C1_ADMIN)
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
        (with-capability (GOV|TS01-C1_ADMIN)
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
        (with-capability (GOV|TS01-C1_ADMIN)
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
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (ref-P|ELITE:module{OuronetPolicyV2} ELITE)
                (ref-P|ATS:module{OuronetPolicyV2} ATS)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|ELITE::P|A_AddIMP mg)
            (ref-P|ATS::P|A_AddIMP mg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|TS01-A::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    ;;
    (defcap SECURE ()
        true
    )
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
    ;;  [DALOS_Client]
    (defun DALOS|C_ControlSmartAccount (patron:string executor:string payable-as-smart-contract:bool payable-by-smart-contract:bool payable-by-method:bool)
        @doc "Controls Smart Ouronet Account properties via boolean triggers"
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-DALOS::C_ControlSmartAccount patron executor payable-as-smart-contract payable-by-smart-contract payable-by-method)
                (ref-IGNIS::XE_CollectIgnis patron (ref-IGNIS::DALOS|URCi_ControlSmartAccount executor))
                (format "Smart Ouronet Account {} controlled succesfully" [(ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun DALOS|C_DeploySmartAccount (executor:string guard:guard stoa:string sovereign:string public:string)
        @doc "Deploys a Smart Ouronet Account, taxing for STOA. CORRECTED 2026-09-22: this @doc said \"Standard\", a copy-paste from its twin. \
            \ \
            \ Executor: SELF-PROVING, the base case of the attribution rule (owner ruling, \
            \ 2026-09-21). The executor IS the account being created, so its ownership cannot be \
            \ read from a table -- there is no row yet, and there is no earlier call in which it \
            \ could have been recorded. It does not need to be. The <guard> the account will be \
            \ governed by travels in this same call, and DALOS|C>DEPLOY-SMART-OURONET-ACCOUNT \
            \ enforces it through U|G::UEV_Any -- an enforce-ONE over \
            \ [guard, (create-capability-guard (GOV))] -- FIRST, before the glyph and format \
            \ checks. Same proof UEV_SmartAccOwn performs on an existing account, same key. The \
            \ second list element is the governance door genesis uses to make the very first \
            \ account, when not even a guard-holder exists yet. \
            \ \
            \ That the UEV_Any runs FIRST is what makes it a proof rather than a check some other \
            \ refusal could shadow, and <<DALOS-G4b>> pins exactly that by pairing a held guard \
            \ (format refusal) against an unheld one (guard refusal). \
            \ (patron/executor canon 2.2; route named at 02_TS01-C1's own turn, 2026-09-22 -- \
            \ fifth and sixth time check 7 has caught a cascade-added executor whose \
            \ justification was never written down.)"
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (ref-DALOS::C_DeploySmartAccount executor guard stoa sovereign public)
                ;;Collecting IGNIS is moved from DALOS here, due to IGNIS existing after DALOS
                (if (not (ref-IGNIS::URC_IsNativeGasZero))
                    (ref-IGNIS::XE_CollectStoa executor (ref-IGNIS::DALOS|URCi_DeploySmartAccount))
                    true
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Smart Ouronet Account {} deployed succesfully" [(ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun DALOS|C_DeployStandardAccount (executor:string guard:guard stoa:string public:string)
        @doc "Deploys a Standard Ouronet Account, taxing for STOA. \
            \ \
            \ Executor: SELF-PROVING, the base case of the attribution rule (owner ruling, \
            \ 2026-09-21). The executor IS the account being created, so its ownership cannot be \
            \ read from a table -- there is no row yet, and there is no earlier call in which it \
            \ could have been recorded. It does not need to be. The <guard> the account will be \
            \ governed by travels in this same call, and DALOS|C>DEPLOY-STANDARD-OURONET-ACCOUNT \
            \ enforces it through U|G::UEV_Any -- an enforce-ONE over \
            \ [guard, (create-capability-guard (GOV))] -- FIRST, before the glyph and format \
            \ checks. Same proof UEV_StandardAccOwn performs on an existing account, same key. The \
            \ second list element is the governance door genesis uses to make the very first \
            \ account, when not even a guard-holder exists yet. \
            \ \
            \ That the UEV_Any runs FIRST is what makes it a proof rather than a check some other \
            \ refusal could shadow, and <<DALOS-G4b>> pins exactly that by pairing a held guard \
            \ (format refusal) against an unheld one (guard refusal). \
            \ (patron/executor canon 2.2; route named at 02_TS01-C1's own turn, 2026-09-22 -- \
            \ fifth and sixth time check 7 has caught a cascade-added executor whose \
            \ justification was never written down.)"
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (ref-DALOS::C_DeployStandardAccount executor guard stoa public)
                ;;Collecting IGNIS is moved from DALOS here, due to IGNIS existing after DALOS
                (if (not (ref-IGNIS::URC_IsNativeGasZero))
                    (ref-IGNIS::XE_CollectStoa executor (ref-IGNIS::DALOS|URCi_DeployStandardAccount))
                    true
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Standard Ouronet Account {} deployed succesfully" [(ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun DALOS|C_RotateGovernor (patron:string executor:string governor:guard)
        @doc "Rotates the governor of a Smart Ouronet Account \
        \ The Governor acts as a governing entity for the Smart Ouronet Account allowing fine control of its assets"
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-DALOS::C_RotateGovernor patron executor governor)
                (ref-IGNIS::XE_CollectIgnis patron (ref-IGNIS::DALOS|URCi_RotateGovernor executor))
                (format "Ouronet Account {} Governor-Guard rotated succesfully!" [(ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun DALOS|C_RotateGuard (patron:string executor:string new-guard:guard safe:bool)
        @doc "Rotates the guard of an Ouronet Safe. Boolean <safe> also enforces the <new-guard>"
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-DALOS::C_RotateGuard patron executor new-guard safe)
                (ref-IGNIS::XE_CollectIgnis patron (ref-IGNIS::DALOS|URCi_RotateGuard executor))
                (format "Ouronet Account {} Primary-Guard rotated succesfully!" [(ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun DALOS|C_RotateStoa (patron:string executor:string stoa:string)
        @doc "Rotates the STOA Account attached to an Ouronet Account. \
        \ The attached STOA Account is the account that makes STOA Payments for specific Ouronet Actions"
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-DALOS::C_RotateStoa patron executor stoa)
                (ref-IGNIS::XE_CollectIgnis patron (ref-IGNIS::DALOS|URCi_RotateStoa executor))
                (format "Ouronet Account {} Attached Stoa-Address rotated succesfully!" [(ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun DALOS|C_RotateSovereign (patron:string executor:string new-sovereign:string)
        @doc "Rotates the Sovereign of a Smart Ouronet Account \
        \ The Sovereign of a Smart Ouronet Account acts as its owner, allowing dominion over its assets"
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-DALOS::C_RotateSovereign patron executor new-sovereign)
                (ref-IGNIS::XE_CollectIgnis patron (ref-IGNIS::DALOS|URCi_RotateSovereign executor))
                (format "Smart Ouronet Account {} Sovereign rotated succesfully!" [(ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun DALOS|C_UpdateEliteAccount (patron:string account:string)
        @doc "Manualy Updates the Demiourgos Elite Account for one Ouronet Account in case of emergency. \
        \ Can be used without account ownership by anyone. \
        \ \
        \ EXECUTORLESS BY DESIGN (patron/executor canon 2.2, 2026-09-22), and the line above is \
        \ the reason. Verified rather than taken on trust: ELITE::XE_UpdateEliteSingle enforces \
        \ NOTHING on the named account -- only P|UEV_IMC and P|ELITE|CALLER, both module-caller \
        \ gates. The op recomputes DERIVED elite data from state already on chain, is idempotent, \
        \ and is deliberately permissionless so anyone can repair a stale row. \
        \ \
        \ So the accounts here are SUBJECTS, not actors, and the only authenticated account in \
        \ the call is <patron>, who pays. Renaming a subject to `executor` would have \
        \ manufactured attribution out of a parameter nobody checks -- which the canon rates \
        \ WORSE than having none, because the returned message would then name whoever the \
        \ caller typed. Read this function's output as \"this account was refreshed\", never as \
        \ \"this account refreshed it\"."
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-ELITE:module{EliteV2} ELITE)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                (ref-ELITE::XE_UpdateEliteSingle ea-id account)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::DALOS|URCi_UpdateEliteAccount patron)
                )
                (format "Elite Account Data for {} updated succesfully!" [(ref-I|OURONET::OI|UC_ShortAccount account)])
            )
        )
    )
    (defun DALOS|C_UpdateEliteAccountSquared (patron:string sender:string receiver:string)
        @doc "Manualy Updates the Demiourgos Elite Account for two Ouronet Accounts in case of emergency. \
        \ Can be used without account ownership by anyone. \
        \ \
        \ EXECUTORLESS BY DESIGN (patron/executor canon 2.2, 2026-09-22), and the line above is \
        \ the reason. Verified rather than taken on trust: ELITE::XE_UpdateEliteSingle enforces \
        \ NOTHING on the named account -- only P|UEV_IMC and P|ELITE|CALLER, both module-caller \
        \ gates. The op recomputes DERIVED elite data from state already on chain, is idempotent, \
        \ and is deliberately permissionless so anyone can repair a stale row. \
        \ \
        \ So the accounts here are SUBJECTS, not actors, and the only authenticated account in \
        \ the call is <patron>, who pays. Renaming a subject to `executor` would have \
        \ manufactured attribution out of a parameter nobody checks -- which the canon rates \
        \ WORSE than having none, because the returned message would then name whoever the \
        \ caller typed. Read this function's output as \"this account was refreshed\", never as \
        \ \"this account refreshed it\"."
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-ELITE:module{EliteV2} ELITE)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                (ref-ELITE::XE_UpdateElite ea-id sender receiver)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::DALOS|URCi_UpdateEliteAccountSquared patron)
                )
                (format "Elite Account Data for {} and {} updated succesfully!" [(ref-I|OURONET::OI|UC_ShortAccount sender) (ref-I|OURONET::OI|UC_ShortAccount receiver)])
            )
        )
    )
    ;;  [DPTF_Client]
    (defun DPTF|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        @doc "Updates <pending-branding> for DPTF Token <entity-id> costing 100 IGNIS"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-B|DPTF:module{BrandingUsagePrimaryV4} DPTF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-B|DPTF::C_UpdatePendingBranding patron executor entity-id logo description website social)
                )
                (format "Pending Branding for DPTF {} updated succesfully" [entity-id])
            )
        )
    )
    (defun DPTF|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer)
        @doc "Upgrades Branding for DPTF Token, making it a premium BrandingV2. \
            \ Also sets pending-branding to live branding if its branding is not live yet"
        (with-capability (P|TS)
            (let
                (
                    (ref-B|DPTF:module{BrandingUsagePrimaryV4} DPTF)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (ref-B|DPTF::C_UpgradeBranding patron executor entity-id months)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "DPTF {} succesfully upgraded for {} months(s)!" [entity-id months])
            )
        )
    )
    ;;
    (defun DPTF|C_Issue:list (patron:string executor:string name:[string] ticker:[string] decimals:[integer] can-change-owner:[bool] can-upgrade:[bool] can-add-special-role:[bool] can-freeze:[bool] can-wipe:[bool] can-pause:[bool])
        @doc "Issues a new DPTF Token in Bulk, can also be used to issue a single DPTF \
        \ Outputs a string list with the issed DPTF IDs"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DPTF::C_Issue patron executor name ticker decimals can-change-owner can-upgrade can-add-special-role can-freeze can-wipe can-pause)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (at "output" ico)
            )
        )
    )
    (defun DPTF|C_RotateOwnership (patron:string executor:string executee:string id:string)
        @doc "Rotates DPTF ID Ownership"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_RotateOwnership patron executor executee id)
                )
                (format "ID {} Ownership succesfully set to {}" [id sa])
            )
        )
    )
    (defun DPTF|C_Control (patron:string executor:string id:string cu:bool cco:bool casr:bool cf:bool cw:bool cp:bool)
        @doc "Controls the properties of a DPTF Token \
            \ <can-change-owner> <can-upgrade> <can-add-special-role> <can-freeze> <can-wipe> <can-pause>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Control patron executor id cu cco casr cf cw cp)
                )
                (format "Succesfully controlled Properties of {}" [id])
            )
        )
    )
    (defun DPTF|C_TogglePause (patron:string executor:string id:string toggle:bool)
        @doc "Toggles Pause for a DPTF Token"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_TogglePause patron executor id toggle)
                )
                (if toggle
                    (format "ID {} succesfully pauses" [id])
                    (format "ID {} succesfully unpauses" [id])
                )
            )
        )
    )
    (defun DPTF|C_ToggleReservation (patron:string executor:string id:string toggle:bool)
        @doc "Toggles Reservations for a DPTF Token"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_ToggleReservation patron executor id toggle)
                )
                (if toggle
                    (format "Reservations succesfully opened for {}" [id])
                    (format "Reservations succesfully closed for {}" [id])
                )
            )
        )
    )
    ;;
    (defun DPTF|C_ToggleFee (patron:string executor:string id:string toggle:bool)
        @doc "Toggles Fee collection for a DPTF Token. When a DPTF Token is setup with a transfer fee, \
            \ it will come in effect only when the toggle is on(true)"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_ToggleFee patron executor id toggle)
                )
                (if toggle
                    (format "Fee Collection activated succesfully for {}" [id])
                    (format "Fee Collection deactivated succesfully for {}" [id])
                )
            )
        )
    )
    (defun DPTF|C_SetMinMove (patron:string executor:string id:string min-move-value:decimal)
        @doc "Sets the minimum amount needed to transfer a DPTF Token"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_SetMinMove patron executor id min-move-value)
                )
                (format "MinMove Value succesfully set for {} to {}" [id min-move-value])
            )
        )
    )
    (defun DPTF|C_SetFee (patron:string executor:string id:string fee:decimal)
        @doc "Sets a transfer fee for the DPTF Token"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_SetFee patron executor id fee)
                )
                (format "Fee Promille succesfully set to {} Promille for {}" [fee id])
            )
        )
    )
    (defun DPTF|C_SetFeeTarget (patron:string executor:string id:string target:string)
        @doc "Sets the Fee Collection Target for a DPTF"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_SetFeeTarget patron executor id target)
                )
                (format "Fee Target succesfully set for {} to {}" [id sa])
            )
        )
    )
    (defun DPTF|C_DonateFees (patron:string executor:string id:string)
        @doc "Sets the Fee Collection target to the DALOS|SC_NAME \
        \ When DPTF Fees collect here, the will be earned by Ouronet Custodians"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount (ref-DALOS::GOV|DALOS|SC_NAME)))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_SetFeeTarget patron executor id (ref-DALOS::GOV|DALOS|SC_NAME))
                )
                (format "Fee Collection succesfully set to {}" [sa])
            )
        )
    )
    (defun DPTF|C_ResetFeeTarget (patron:string executor:string id:string)
        @doc "Sets the Fee Collection target to the OUROBOROS|SC_NAME \
        \ Fees can then be collected by <DPTF|C_WithdrawFees>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount (ref-DALOS::GOV|OUROBOROS|SC_NAME)))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_SetFeeTarget patron executor id (ref-DALOS::GOV|OUROBOROS|SC_NAME))
                )
                (format "Fee Collection succesfully set to {}" [sa])
            )
        )
    )
    (defun DPTF|C_ToggleFeeLock (patron:string executor:string id:string toggle:bool)
        @doc "Toggles DPTF Fee Settings Lock"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DPTF::C_ToggleFeeLock patron executor id toggle)
                    )
                    (collect:bool (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XE_ConditionalFuelSTOA collect)
                (if toggle
                    (format "Fee Settings succesfully locked for {}" [id])
                    (format "Fee Settings succesfully unlocked  for {}" [id])
                )
            )
        )
    )
    ;;
    (defun DPTF|C_DeployAccount (patron:string executor:string id:string)
        @doc "Deploys a DPTF Account. Self-service activation only - the caller must own \
            \ <account> (DALOS|CAP_EnforceAccountOwnership). System/infrastructure account \
            \ setup (a smart account governed by another module) must use the admin variant \
            \ DPTF|A_DeployAccount in TS01-A instead. \
            \ The core it wraps is now XB_DeployAccount, not C_DeployAccount: that function \
            \ builds no cumulator and was being called from inside its own module, which is \
            \ what a C_ may never be. The BILLING is unchanged and stays here -- a user who \
            \ activates their own token account PAYS, even though the account is normally \
            \ created automatically and they need not do this at all. \
            \ \
            \ A RENAME AND A MOVE, not an addition (patron/executor canon 2.2, 2026-09-22): \
            \ <account> was ALREADY the executor. The line above enforces \
            \ CAP_EnforceAccountOwnership on it directly, which is the whole difference between this \
            \ function and its admin twin. \
            \ \
            \ CONTRAST WITH DPTF|A_DeployAccount IN 01_TS01-A, WHICH IS THE POINT. Same parameter \
            \ name, same position, OPPOSITE role -- there <account> is unchecked by design and \
            \ became the EXECUTEE; here it is checked and became the EXECUTOR. Nothing about the \
            \ name or the shape distinguishes them. The only thing that does is whether ownership \
            \ is enforced on it, which is the test the canon actually asks and the reason a blind \
            \ rename across both would have got one of them exactly backwards."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-DALOS::CAP_EnforceAccountOwnership executor)
                (ref-DPTF::XBv_DeployAccount id executor)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::URCi_DeployAccount executor)
                )
                (format "DPTF {} added to {} Ouronet Account succesfully!" [id sa])
            )
        )
    )
    (defun DPTF|C_ToggleFreezeAccount (patron:string executor:string executee:string id:string toggle:bool)
        @doc "Toggles Freezing of a DPTF Account"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_ToggleFreezeAccount patron executor executee id toggle)
                )
                (if toggle
                    (format "Account {} succesfully frozen for {}" [sa id])
                    (format "Account {} succesfuly unfrozen for {}" [sa id])
                )
            )
        )
    )
    (defun DPTF|C_ToggleBurnRole (patron:string executor:string executee:string id:string toggle:bool)
        @doc "Toggles <burn-role> for a DPTF Token <id> on a specific <executee>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_ToggleBurnRole patron executor executee id toggle)
                )
            )
        )
    )
    (defun DPTF|C_ToggleMintRole (patron:string executor:string executee:string id:string toggle:bool)
        @doc "Toggles <mint-role> for a DPTF Token <id> on a specific <executee>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_ToggleMintRole patron executor executee id toggle)
                )
            )
        )
    )
    (defun DPTF|C_ToggleFeeExemptionRole (patron:string executor:string executee:string id:string toggle:bool)
        @doc "Toggles <fee-exemption-role> for a DPTF Token <id> on a specific <executee>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_ToggleFeeExemptionRole patron executor executee id toggle)
                )
            )
        )
    )
    (defun DPTF|C_ToggleTransferRole (patron:string executor:string executee:string id:string toggle:bool)
        @doc "Toggles <transfer-role> for a DPTF Token <id> on a specific <executee>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_ToggleTransferRole patron executor executee id toggle)
                )
                (if toggle
                    (format "Transfer Role succesfuly added for {} to {}" [id sa])
                    (format "Transfer Role succesfuly removed for {} to {}" [id sa])
                )
            )
        )
    )
    ;;
    (defun DPTF|C_ClearDispo (patron:string executor:string)
        @doc "SELF clear: <executor> settles their OWN OURO dispo by leveraging their existing \
        \ Elite-Auryn. This is the variant every real user wants, and the reason it exists as \
        \ its own name is that the core takes three roles while the self case has only two -- \
        \ making the caller write the same account twice would be an invitation to write two \
        \ different ones by accident. Ownership of <executor> is enforced in TFT's \
        \ DPTF|C>CLEAR-DISPO. See DPTF|C_ClearDispoForeign for the delegated variant."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_ClearDispo patron executor executor)
                )
            )
        )
    )
    (defun DPTF|C_ClearDispoForeign (patron:string executor:string executee:string)
        @doc "FOREIGN clear: <executor> settles <executee>'s OURO dispo. BOTH ownerships are \
        \ enforced in TFT's DPTF|C>CLEAR-DISPO, because clearing a dispo force-spends the \
        \ executee's Elite-Auryn at 2.5x the debt -- so this is not a favour the executor can \
        \ do unilaterally, it is one the executee must sign for. \
        \ \
        \ The use case is narrow and the owner named it: the executee is stranded without \
        \ connectivity and has handed their key to someone who can execute for them. Anyone \
        \ able to run this could equally run DPTF|C_ClearDispo as the executee, so it adds no \
        \ authority -- what it adds is an AUDIT TRAIL naming who actually executed."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_ClearDispo patron executor executee)
                )
            )
        )
    )
    (defun DPTF|C_Burn (patron:string executor:string id:string amount:decimal)
        @doc "Burns a DPTF Token from an executor"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Burn patron executor id amount)
                )
                (format "Succesfully burned {} {} on Account {}" [amount id sa])
            )
        )
    )
    (defun DPTF|C_Mint (patron:string executor:string id:string amount:decimal origin:bool)
        @doc "Mints a DPTF Token"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Mint patron executor id amount origin)
                )
                (if origin
                    (format "Succesfully premined {} {} on Account {}" [amount id sa])
                    (format "Succesfully minted {} {} on Account {}" [amount id sa])
                )
            )
        )
    )
    (defun DPTF|C_WipeSlim (patron:string executor:string executee:string id:string amtbw:decimal)
        @doc "Similar to <DPTF|C_Wipe>, but doesnt wipe the whole existing amount"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-ELITE:module{EliteV2} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_WipeSlim patron executor executee id amtbw)
                )
                ;;Update Elite Account
                (ref-ELITE::XE_UpdateEliteSingle id executee)
                (format "Succesfully wiped {} {} from account {}" [amtbw id sa])
            )
        )
    )
    (defun DPTF|C_Wipe (patron:string executor:string executee:string id:string)
        @doc "Wipes a DPTF Token from a given account in its entirety \
        \ Only works for positive existing amounts"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-ELITE:module{EliteV2} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Wipe patron executor executee id)
                )
                ;;Update Elite Account
                (ref-ELITE::XE_UpdateEliteSingle id executee)
                (format "Succesfully wiped all {} from account {}" [id sa])
            )
        )
    )
    ;;
    (defun DPTF|C_Transmute (patron:string executor:string id:string transmute-amount:decimal)
        @doc "Transmutes a DPTF Token. Transmuting Uses the whole amount as it if were Primary Fee \
        \ without adding to the Primary Fee Counter. \
        \ Thus it can either be collected to the Fee Target Collector \
        \ or to increase Autostake Indices, if the Id is part of any Autostake Pools \
        \ (and these have the neccesary setting set up in the  required manner) \
        \ Only works for DPTFs that have been setup up with transfer fees. \
        \ One of 3 Variants is automatically chosen for transmutation \
        \   Simple  >> For DPTFs that are not Elite Auryn Class \
        \   Elite   >> For Elite Auryn Class DPTFs that require Elite Account Update"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_Transmute patron executor id transmute-amount)
                )
            )
        )
    )
    (defun DPTF|C_Transfer (patron:string executor:string executee:string id:string transfer-amount:decimal method:bool)
        @doc "Transfers a DPTF Token from <executor> to <executee>, using the <transfer-amount> and <method> \
        \ It autonomously choose between the 6 Transfer Variants spread over 3 Classes. \
        \ \
        \   Class 1 >> 1 IGNIS Cost \
        \           [CX_Class1Transfer]             Transfers a DPTF with no transfer Fees (also for VTT amounts < 10.0) \
        \           [CX_Class1TransferUnity]        Transfers UNITY with no transfer Fees (amount < 10.0) \
        \   Class 2 >> 2 IGNIS Cost \
        \           [CX_Class2Transfer]             Transfer a DPTF with a transfer Fee \
        \           [CX_Class2TransferUnity]        Transfers Unity with transfer Fee \
        \           [CX_Class2TransferElite]        Transfers EA Class DPTFs with no Fees \
        \   Class 3 >> 3 IGNIS Cost \
        \           [CX_Class3TransferElite]        Transfers EA Class DPTFs with transfer Fees"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (receiver-amount:decimal (ref-TFT::URC_ReceiverAmount id executor executee transfer-amount))
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_Transfer patron executor executee id transfer-amount method)
                )
                (if (= receiver-amount transfer-amount)
                    (format "Succesfully transfered {} {} from {} to {}, moving the Full Amount to the Receiver" [transfer-amount id sa-s sa-r])
                    (format "Succesfully transfered {} {} from {} to {}, moving only {} to the Receiver due to DPTF Fee Settings" [transfer-amount id sa-s sa-r receiver-amount])
                )
            )
        )
    )
    (defun DPTF|C_MultiTransfer (patron:string executor:string executee:string id-lst:[string] transfer-amount-lst:[decimal] method:bool)
        @doc "Transfers Multiple DPTF Tokens from <executor> to <executee>, each token having its own amount specified \
        \ Receiver, as it is only one, can also be a Smart Ouronet Account \
        \ 150k Gas can support between 10 and 20 Transfers, depending on DPTF Token (Simple, Complex, Elite, Unity)"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_MultiTransfer patron executor executee id-lst transfer-amount-lst method)
                )
                (format "Succesfully multi-transfered {} DPTFs from {} to {}" [(length id-lst) sa-s sa-r])
            )
        )
    )
    (defun DPTF|C_BulkTransfer (patron:string executor:string executee-lst:[string] id:string transfer-amount-lst:[decimal])
        @doc "Transfers a DPTF in Bulk, from <executor> to the multiple receivers in <executee-lst>, each with its own amount \
        \ Because <receivers> cannot be Smart Ouronet Accounts, no <method> parameter is needed \
        \ When the Token <id> is set up with a Transfer Fee, and its receiver is on the receiver list, \
        \ it is not exempted from the transfer fee, as is normally the case \
        \ \
        \ It autonomously choose between the 6 Transfer Variants spread over 4 Classes. \
        \ \
        \   Class 0 >> VTT (Volumetric Transfer Tax) Class: (1xL IGNIS or Variable IGNIS Cost for UNITY)\
        \           [CX_Class0BulkTransfer]         Bulk Transfers DPTFs with VTT \
        \           [CX_Class0BulkTransferUnity]    Bulk Transfers UNITY, which also has VTT \
        \   Class 1 >> 1xL IGNIS Cost \
        \           [CX_Class1BulkTransfer]         Bulk Transfers DPTFs with no transfer Fees \
        \   Class 2 >> 2xL IGNIS Cost \
        \           [CX_Class2BulkTransfer]         Bulk Transfers DPTFs with transfer Fees \
        \           [CX_Class2BulkTransferElite]    Bulk Transfers Elite Auryn Class DPTFs with no Transfer Fees \
        \   Class 3 >> 3xL IGNIS Cost \
        \           [CX_Class3BulkTransferElite]    Bulk Transfers Elite Auryn Class DPTFs with Transfer Fees"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_MultiBulkTransfer patron executor [executee-lst] [id] [transfer-amount-lst])
                )
                (format "Succesfully bulk-transfered {} DPTF from {} to {} Receivers" [id sa-s (length executee-lst)])
            )
        )
    )
    (defun DPTF|C_MultiBulkTransfer (patron:string executor:string executee-array:[[string]] id-lst:[string] transfer-amount-array:[[decimal]])
        @doc "Executes Multiple Bulk Transfers in a single Function"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_MultiBulkTransfer patron executor executee-array id-lst transfer-amount-array)
                )
                (format "Succesfully multi-bulk-transfered {} DPTFs from Sender {} to {} Individual Receiver Lists" [(length id-lst) sa-s (length executee-array)])
            )
        )
    )
    ;;  [DPOF_Client]
    (defun DPOF|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        @doc "Updates <pending-branding> for DPOF Token <entity-id> costing 150 IGNIS"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-B|DPOF:module{BrandingUsagePrimaryV4} DPOF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-B|DPOF::C_UpdatePendingBranding patron executor entity-id logo description website social)
                )
                (format "Pending Branding for DPOF {} updated succesfully" [entity-id])
            )
        )
    )
    (defun DPOF|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer)
        @doc "Similar to its DPTF Variant"
        (with-capability (P|TS)
            (let
                (
                    (ref-B|DPOF:module{BrandingUsagePrimaryV4} DPOF)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (ref-B|DPOF::C_UpgradeBranding patron executor entity-id months)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "DPOF {} succesfully upgraded for {} months(s)!" [entity-id months])
            )
        )
    )
    ;;
    (defun DPOF|C_Issue:list (patron:string executor:string name:[string] ticker:[string] decimals:[integer] can-upgrade:[bool] can-change-owner:[bool] can-add-special-role:[bool] can-transfer-oft-create-role:[bool] can-freeze:[bool] can-wipe:[bool] can-pause:[bool])
        @doc "Similar to its DPTF Variant"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DPOF::C_Issue patron executor name ticker decimals can-upgrade can-change-owner can-add-special-role can-transfer-oft-create-role can-freeze can-wipe can-pause)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (at "output" ico)
            )
        )
    )
    (defun DPOF|C_RotateOwnership (patron:string executor:string executee:string id:string)
        @doc "Similar to its DPTF Variant"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_RotateOwnership patron executor executee id)
                )
            )
        )
    )
    (defun DPOF|C_Control (patron:string executor:string id:string cu:bool cco:bool casr:bool ctocr:bool cf:bool cw:bool cp:bool sg:bool)
        @doc "Similar to its DPTF Variant, has an extra boolean trigger for <can-transfer-nft-create-role>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Control patron executor id cu cco casr ctocr cf cw cp sg)
                )
                (format "Succesfully controlled DPOF {} Boolean Properties" [id])
            )
        )
    )
    (defun DPOF|C_TogglePause (patron:string executor:string id:string toggle:bool)
        ;;#35M fix: removed a dead ref-TS01-A binding (copy-paste leftover, never used) and
        ;;added the CLAUDE.md-mandated format result string, mirroring the correct DPTF sibling.
        @doc "Similar to its DPTF Variant"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_TogglePause patron executor id toggle)
                )
                (if toggle
                    (format "ID {} succesfully pauses" [id])
                    (format "ID {} succesfully unpauses" [id])
                )
            )
        )
    )
    ;;
    (defun DPOF|C_DeployAccount (patron:string executor:string id:string)
        @doc "Similar to its DPTF Variant. Self-service activation only - the caller must \
            \ own <account> (DALOS|CAP_EnforceAccountOwnership). System/infrastructure \
            \ account setup (a smart account governed by another module) must use the \
            \ admin variant DPOF|A_DeployAccount in TS01-A instead. \
            \ \
            \ A RENAME AND A MOVE, not an addition (patron/executor canon 2.2, 2026-09-22): \
            \ <account> was ALREADY the executor. The line above enforces \
            \ CAP_EnforceAccountOwnership on it directly, which is the whole difference between this \
            \ function and its admin twin. \
            \ \
            \ CONTRAST WITH DPOF|A_DeployAccount IN 01_TS01-A, WHICH IS THE POINT. Same parameter \
            \ name, same position, OPPOSITE role -- there <account> is unchecked by design and \
            \ became the EXECUTEE; here it is checked and became the EXECUTOR. Nothing about the \
            \ name or the shape distinguishes them. The only thing that does is whether ownership \
            \ is enforced on it, which is the test the canon actually asks and the reason a blind \
            \ rename across both would have got one of them exactly backwards."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-DALOS::CAP_EnforceAccountOwnership executor)
                (ref-DPOF::XBv_DeployAccount id executor)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::URCi_DeployAccount executor)
                )
                (format "Succesfully deployed a New DPOF Account for DPOF {} on Ouronet Account {}" [id sa])
            )
        )
    )
    (defun DPOF|C_ToggleFreezeAccount (patron:string executor:string executee:string id:string toggle:bool)
        ;;#35M fix: removed a dead ref-TS01-A binding (copy-paste leftover, never used) and
        ;;added the CLAUDE.md-mandated format result string, mirroring the correct DPTF sibling.
        @doc "Similar to its DPTF Variant"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_ToggleFreezeAccount patron executor executee id toggle)
                )
                (if toggle
                    (format "Account {} succesfully frozen for {}" [sa id])
                    (format "Account {} succesfuly unfrozen for {}" [sa id])
                )
            )
        )
    )
    (defun DPOF|C_ToggleAddQuantityRole (patron:string executor:string executee:string id:string toggle:bool)
        @doc "Toggles <add-quantity-role> for a DPOF Token <id> on a specific <executee>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_ToggleAddQuantityRole patron executor executee id toggle)
                )
            )
        )
    )
    (defun DPOF|C_ToggleBurnRole (patron:string executor:string executee:string id:string toggle:bool)
        @doc "Toggles <burn-role> for a DPOF Token <id> on a specific <executee>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_ToggleBurnRole patron executor executee id toggle)
                )
            )
        )
    )
    (defun DPOF|C_MoveCreateRole (patron:string executor:string executee:string id:string)
        @doc "Moves <create-role> for a DPOF Token <id> to <executee> \
        \ Only a single account may have this role"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_MoveCreateRole patron executor executee id)
                )
            )
        )
    )
    (defun DPOF|C_ToggleTransferRole (patron:string executor:string executee:string id:string toggle:bool)
        @doc "Similar to its DPTF Variant"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_ToggleTransferRole patron executor executee id toggle)
                )
            )
        )
    )
    ;;
    (defun DPOF|C_AddQuantity (patron:string executor:string id:string nonce:integer amount:decimal)
        @doc "Similar to its DPTF Variant"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_AddQuantity patron executor id nonce amount)
                )
                (format "Succesfully increased DPOF {} nonce {} quantity on Account {} by {}" [id nonce sa amount])
            )
        )
    )
    (defun DPOF|C_Burn (patron:string executor:string id:string nonce:integer amount:decimal)
        @doc "Similar to its DPTF Variant"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Burn patron executor id nonce amount)
                )
                (format "Succesfully burned {} Units of DPOF {} Nonce {} on Account {}" [amount id nonce sa])
            )
        )
    )
    (defun DPOF|C_Mint (patron:string executor:string id:string amount:decimal meta-data-chain:[object])
        @doc "Mints a DPOF Token, creating it and adding quantity to it \
        \ Outputs the nonce of the created DPOF"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (with-capability (P|TS)
                            (ref-DPOF::C_Mint patron executor id amount meta-data-chain)
                        )
                    )
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Succesfully minted {} {} on Account {}, on the new Nonce {}" [amount id sa (at 0 (at "output" ico))])
            )
        )
    )
    (defun DPOF|C_WipeSlim (patron:string executor:string executee:string id:string nonce:integer amount:decimal)
        @doc "Wipes a specific DPOF <id> <nonce> on <executee> by <amount> \
            \ Amount may be lower or equal to the nonce amount. \
            \ Requires <id> has <segmentation> set to true"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-ELITE:module{EliteV2} ELITE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_WipeSlim patron executor executee id nonce amount)
                )
                ;;Update Elite Account
                (ref-ELITE::XE_UpdateEliteSingle id executee)
            )
        )
    )
    (defun DPOF|CC_WipeHeavy (patron:string executor:string executee:string id:string)
        @doc "Wipes all viable <id> Nonces of an DPOF <executee> \
            \ \
            \ |Heavy| reffers to the usage of expensive functions like <select> or <keys> \
            \ (that arent meant to be used in transactional context) to get the Account Nonces; \
            \ May fit in a single Transaction for Small Data Sets"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-ELITE:module{EliteV2} ELITE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::CC_WipeHeavy patron executor executee id)
                )
                ;;Update Elite Account
                (ref-ELITE::XE_UpdateEliteSingle id executee)
            )
        )
    )
    (defun DPOF|C_WipePure (patron:string executor:string executee:string id:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces})
        @doc "Wipes all <id> Nonces of an DPOF <executee>, presented via an <removable-nonces-obj> object \
        \ \
        \ The object must be pre-read (dirty read) \
        \ \
        \ Example to retrieve the <removable-nonces-obj> \
        \ <(URHC_WipePure executee id)> ; to get the whole object \
        \ <(UCv_TakePureWipe (URHC_WipePure executee id) 165)> ; to get only the first 165 units \
        \ Aproximately xx Individual Wipes fit inside one TX (for NFTs)."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-ELITE:module{EliteV2} ELITE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_WipePure patron executor executee id removable-nonces-obj)
                )
                ;;Update Elite Account
                (ref-ELITE::XE_UpdateEliteSingle id executee)
            )
        )
    )
    (defun DPOF|C_WipeClean (patron:string executor:string executee:string id:string nonces:[integer])
        @doc "Wipes <id> select <nonces> of a DPOF <executee>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-ELITE:module{EliteV2} ELITE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_WipeClean patron executor executee id nonces)
                )
                ;;Update Elite Account
                (ref-ELITE::XE_UpdateEliteSingle id executee)
            )
        )
    )
    (defun DPOF|Cp_WipeSlice (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces})
        @doc "Hydra parallel wipe slice: wipes ONE <URHC_BuildWipeSlicePlan> slice of <account>'s \
            \ <id> nonces. The UI dirty-reads the plan and fires one such tx per slice, all in \
            \ parallel; slices are disjoint, order-independent and retryable (replay REVERTS). \
            \ Elite re-rank runs per slice — it recomputes from live state, so whichever slice \
            \ lands last leaves the correct final rank under any arrival order."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-ELITE:module{EliteV2} ELITE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::Cp_WipeSlice id account removable-nonces-obj)
                )
                ;;Update Elite Account
                (ref-ELITE::XE_UpdateEliteSingle id account)
            )
        )
    )
    ;;
    (defun DPOF|C_Transmit (patron:string executor:string executee:string id:string nonces:[integer] amounts:[decimal] method:bool)
        @doc "Transfer DPOF <id> <nonces> from <executor> to <executee> by a specific <amount> \
            \ This debits the <executor> nonces by <amount> and creates new nonces on executee of <amount> \
            \ Requires <segmentation> set to <true> \
            \ Using an <amount> equal to the nonce supply, will take nonce out of the circulation"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-ELITE:module{EliteV2} ELITE)
                    ;;
                    (ss:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (sr:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Transmit patron executor executee id nonces amounts method)
                )
                (ref-ELITE::XE_UpdateElite id executor executee)
                (format "Succesfuly Transmited DPOF {} Nonces {} with Amounts {} from Sender {} to Receiver {}"
                    [id nonces amounts ss sr]
                )
            )
        )
    )
    (defun DPOF|C_Transfer (patron:string executor:string executee:string id:string nonces:[integer] method:bool)
        @doc "Transfer DPOF <id> <nonces> from <executor> to <executee> by changing their Ownership"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-ELITE:module{EliteV2} ELITE)
                    ;;
                    (ss:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (sr:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Transfer patron executor executee id nonces method)
                )
                (ref-ELITE::XE_UpdateElite id executor executee)
                (format "Succesfuly Transmited DPOF {} Nonces {} from Sender {} to Receiver {}"
                    [id nonces ss sr]
                )
            )
        )
    )
    (defun DPOF|C_BulkTransfer
        (patron:string executor:string executee-lst:[string] id:string nonces-array:[[integer]] method:bool)
        @doc "Bulk whole-nonce DPOF transfer — one executor, many standard-account receivers (TalosStageOne_ClientOneV2)."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-ELITE:module{EliteV2} ELITE)
                    ;;
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (l:integer (length executee-lst))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_BulkTransfer patron executor executee-lst id nonces-array method)
                )
                (map
                    (lambda (idx:integer)
                        (ref-ELITE::XE_UpdateElite id executor (at idx executee-lst))
                    )
                    (enumerate 0 (- l 1))
                )
                (format "Succesfully bulk-transferred DPOF {} from {} to {} receivers"
                    [id sa-s l]
                )
            )
        )
    )

)

;; --- tables for 02_TS01-C1.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_01/3_Talos/03_TS01-C2.pact ================
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_01/0_Interfaces/03_Talos.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface TalosStageOne_ClientTwoV5
    @doc "Exposes Ouronet Stage One Second Batch of Client Functions \
        \ Modules: ATS, VST, LQD and ORBR are included in the Second Batch"

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables  ⟨cannot exist in an interface⟩
    ;;{G4}  capabilities
    ;;{G5}  functions

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    ;;{P2}  schemas
    ;;{P3}  tables  ⟨cannot exist in an interface⟩
    ;;{P4}  capabilities
    ;;{P5}  functions

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;{3.2}  schemas
    ;;{3.3}  tables  ⟨cannot exist in an interface⟩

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
    (defun ATS|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun ATS|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer))
    ;;
    ;;Hot Rbt Management
    (defun ATS|HOT-RBT|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun ATS|HOT-RBT|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer))
    (defun ATS|HOT-RBT|C_Repurpose (patron:string executor:string executee:string hot-rbt:string nonce:integer))
        ;;
    (defun ATS|C_Issue:list (patron:string executor:string ats:[string] index-decimals:[integer] reward-token:[string] rt-nfr:[bool] reward-bearing-token:[string] rbt-nfr:[bool]))
    (defun ATS|C_RotateOwnership (patron:string executor:string executee:string ats:string))
    (defun ATS|C_Control (patron:string executor:string ats:string can-change-owner:bool syphoning:bool hibernate:bool))
    (defun ATS|C_UpdateRoyalty (patron:string executor:string ats:string royalty:decimal))
    (defun ATS|C_UpdateSyphon (patron:string executor:string ats:string syphon:decimal))
    (defun ATS|C_SetHibernationFees (patron:string executor:string ats:string peak:decimal decay:decimal))
        ;;
    (defun ATS|C_ToggleParameterLock (patron:string executor:string ats:string toggle:bool))
    (defun ATS|C_AddSecondary (patron:string executor:string ats:string reward-token:string rt-nfr:bool))
        ;;
    (defun ATS|C_ControlColdRecoveryFees (patron:string executor:string ats:string c-nfr:bool c-fr:bool))
    (defun ATS|C_SetColdRecoveryFees (patron:string executor:string ats:string fee-positions:integer fee-thresholds:[decimal] fee-array:[[decimal]]))
    (defun ATS|C_SetColdRecoveryDuration (patron:string executor:string ats:string soft-or-hard:bool base:integer growth:integer))
    (defun ATS|C_ToggleElite (patron:string executor:string ats:string toggle:bool))
    (defun ATS|C_ToggleUpgrade (patron:string executor:string ats:string toggle:bool))
    (defun ATS|C_SwitchColdRecovery (patron:string executor:string ats:string toggle:bool))
        ;;
    (defun ATS|C_AddHotRBT (patron:string executor:string ats:string hot-rbt:string))
    (defun ATS|C_ControlHotRecoveryFee (patron:string executor:string ats:string h-fr:bool))
    (defun ATS|C_SetHotRecoveryFee (patron:string executor:string ats:string promile:decimal decay:integer))
    (defun ATS|C_SwitchHotRecovery (patron:string executor:string ats:string toggle:bool))
        ;;
    (defun ATS|C_SetDirectRecoveryFee (patron:string executor:string ats:string promile:decimal))
    (defun ATS|C_SwitchDirectRecovery (patron:string executor:string ats:string toggle:bool))
        ;;
    (defun ATS|CC_RemoveSecondary (patron:string executor:string ats:string reward-token:string))
    (defun ATS|C_WithdrawRoyalties (patron:string executor:string executee:string ats:string))
    (defun ATS|C_KickStart (patron:string executor:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal))
    (defun ATS|C_Fuel (patron:string executor:string ats:string reward-token:string amount:decimal))
    (defun ATS|C_Coil (patron:string executor:string ats:string rt:string amount:decimal))
    (defun ATS|C_Curl (patron:string executor:string ats1:string ats2:string rt:string amount:decimal))
    (defun ATS|C_VestedCoil (patron:string executor:string ats:string coil-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer))
    (defun ATS|C_VestedCurl (patron:string executor:string ats1:string ats2:string curl-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer))
    (defun ATS|C_Constrict (patron:string executor:string ats:string rt:string amount:decimal dayz:integer))
    (defun ATS|C_Brumate (patron:string executor:string ats1:string ats2:string rt:string amount:decimal dayz:integer))
    (defun ATS|C_Syphon (patron:string executor:string executee:string ats:string syphon-amounts:[decimal]))
        ;;
    (defun ATS|C_ColdRecovery (patron:string executor:string ats:string ra:decimal))
    (defun ATS|C_Cull (patron:string executor:string ats:string))
        ;;
    (defun ATS|C_HotRecovery (patron:string executor:string ats:string ra:decimal))
    (defun ATS|C_Reverse (patron:string executor:string id:string nonce:integer))
    (defun ATS|C_Redeem (patron:string executor:string id:string nonce:integer))
        ;;
    (defun ATS|C_DirectRecovery (patron:string executor:string ats:string ra:decimal))
    ;;
    ;;
    (defun VST|C_CreateFrozenLink:[string] (patron:string executor:string dptf:string))
    (defun VST|C_CreateReservationLink:[string] (patron:string executor:string dptf:string))
    (defun VST|C_CreateBlessedLink:[string] (patron:string executor:string dptf:string))
    (defun VST|C_CreateVestingLink:[string] (patron:string executor:string dptf:string))
    (defun VST|C_CreateSleepingLink:[string] (patron:string executor:string dptf:string))
    (defun VST|C_CreateHibernatingLink:[string] (patron:string executor:string dptf:string))
        ;;Frozen
    (defun VST|C_Freeze (patron:string executor:string freeze-output:string dptf:string amount:decimal))
    (defun VST|C_RepurposeFrozen (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string))
    (defun VST|C_ToggleTransferRoleFrozenDPTF (patron:string executor:string s-dptf:string target:string toggle:bool))
        ;;Reservation
    (defun VST|C_Reserve (patron:string executor:string dptf:string amount:decimal))
    (defun VST|C_Unreserve (patron:string executor:string r-dptf:string amount:decimal))
    (defun VST|C_RepurposeReserved (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string))
    (defun VST|C_ToggleTransferRoleReservedDPTF (patron:string executor:string s-dptf:string target:string toggle:bool))
        ;;Vesting
    (defun VST|C_Bless (patron:string executor:string bless-output:string dptf:string amount:decimal))
    (defun VST|C_RepurposeBlessed (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string))
    ;;
    (defun VST|C_Vest (patron:string executor:string target-account:string dptf:string amount:decimal offset:integer seconds:integer milestones:integer))
    (defun VST|C_Unvest (patron:string executor:string dpof:string nonce:integer))
    (defun VST|C_RepurposeVested (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string))
        ;;Sleeping
    (defun VST|C_Sleep (patron:string executor:string target-account:string dptf:string amount:decimal seconds:integer))
    (defun VST|C_Unsleep (patron:string executor:string dpof:string nonce:integer))
    (defun VST|C_Merge(patron:string executor:string dpof:string nonces:[integer]))
    (defun VST|C_RepurposeMerge (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string))
    (defun VST|C_RepurposeSleeping (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string))
    (defun VST|C_ToggleTransferRoleSleepingDPOF (patron:string executor:string s-dpof:string target:string toggle:bool))
        ;;Hibernating
    (defun VST|C_Hibernate (patron:string executor:string target-account:string dptf:string amount:decimal dayz:integer))
    (defun VST|C_Awake (patron:string executor:string dpof:string nonce:integer))
    (defun VST|C_Slumber (patron:string executor:string dpof:string nonces:[integer]))
    (defun VST|C_RepurposeSlumber (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string))
    (defun VST|C_RepurposeHibernating (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string))
    (defun VST|C_ToggleTransferRoleHibernatingDPOF (patron:string executor:string s-dpof:string target:string toggle:bool))
    ;;
    ;;
    (defun LQD|C_UnwrapStoa (patron:string executor:string amount:decimal))
    (defun LQD|C_WrapStoa (patron:string executor:string amount:decimal))
    ;;#13H fix: LQD|C_RegisterOuronetAccountForUrstoaHoldings removed (2026-08-27) - see
    ;;12_LIQUID.pact's matching note; account creation is UI-constructed, not a Pact function.
    (defun LQD|C_UnwrapUrStoa (patron:string executor:string amount:decimal))
    (defun LQD|C_WrapUrStoa (patron:string executor:string amount:decimal))
    ;;
    ;;
    (defun ORBR|C_Compress (executor:string ignis-amount:decimal))
    (defun ORBR|C_Sublimate (executor:string executee:string ouro-amount:decimal))
    (defun ORBR|C_SublimateV2 (executor:string executee:string ouro-amount:decimal))
    (defun ORBR|C_WithdrawFees (patron:string executor:string executee:string id:string))
)
;;
(module TS01-C2 GOV
    @doc "TALOS Client Module for Stage 1, namely ATS VST LIQUID and OUROBOROS Modules"

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements TalosStageOne_ClientTwoV5)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_TS01-C2                            (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|TS01-C1_ADMIN)))
    (defcap GOV|TS01-C1_ADMIN ()                        (enforce-guard GOV|MD_TS01-C2))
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
    (defcap P|TS ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (gap:bool (ref-DALOS::UR_GAP))
            )
            (enforce (not gap) "While Global Administrative Pause is online, no client Functions can be executed")
            (compose-capability (P|TALOS-SUMMONER))
        )
    )
    (defcap P|TALOS-SUMMONER ()
        @doc "Talos Summoner Capability"
        true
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
        (with-capability (GOV|TS01-C1_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|TS01-C1_ADMIN)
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
        (with-capability (GOV|TS01-C1_ADMIN)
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
        (with-capability (GOV|TS01-C1_ADMIN)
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
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (ref-P|ATS:module{OuronetPolicyV2} ATS)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (ref-P|VST:module{OuronetPolicyV2} VST)
                (ref-P|LIQUID:module{OuronetPolicyV2} LIQUID)
                (ref-P|ORBR:module{OuronetPolicyV2} OUROBOROS)
                (ref-P|SWPT:module{OuronetPolicyV2} SWPT)
                (ref-P|SWP:module{OuronetPolicyV2} SWP)
                (ref-P|SWPI:module{OuronetPolicyV2} SWPI)
                (ref-P|SWPL:module{OuronetPolicyV2} SWPL)
                (ref-P|SWPLC:module{OuronetPolicyV2} SWPLC)
                (ref-P|SWPU:module{OuronetPolicyV2} SWPU)
                (ref-P|TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|IGNIS::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|ATS::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            (ref-P|VST::P|A_AddIMP mg)
            (ref-P|LIQUID::P|A_AddIMP mg)
            (ref-P|ORBR::P|A_AddIMP mg)
            ;;
            (ref-P|SWPT::P|A_AddIMP mg)
            (ref-P|SWP::P|A_AddIMP mg)
            (ref-P|SWPI::P|A_AddIMP mg)
            (ref-P|SWPL::P|A_AddIMP mg)
            (ref-P|SWPLC::P|A_AddIMP mg)
            (ref-P|SWPU::P|A_AddIMP mg)
            (ref-P|TS01-A::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;
    ;;  [ATS_Client]
    (defun ATS|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        @doc "Updates <pending-branding> for ATSPair <entity-id> costing 500 IGNIS"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-B|ATS:module{BrandingUsagePrimaryV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-B|ATS::C_UpdatePendingBranding patron executor entity-id logo description website social)
                )
            )
        )
    )
    (defun ATS|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer)
        @doc "Similar to its DPTF, DPOF Variants"
        (with-capability (P|TS)
            (let
                (
                    (ref-B|ATS:module{BrandingUsagePrimaryV4} ATS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (ref-B|ATS::C_UpgradeBranding patron executor entity-id months)
                (ref-TS01-A::XB_DynamicFuelSTOA)
            )
        )
    )
    ;;
    (defun ATS|HOT-RBT|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        @doc "Updates <pending-branding> for a HOT-RBT <entity-id> costing 150 IGNIS (Standard DPOF Costs)"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::HOT-RBT|C_UpdatePendingBranding patron executor entity-id logo description website social)
                )
            )
        )
    )
    (defun ATS|HOT-RBT|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer)
        @doc "Similar to its DPTF, DPOF Variants"
        (with-capability (P|TS)
            (let
                (
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (ref-ATS::HOT-RBT|C_UpgradeBranding patron executor entity-id months)
                (ref-TS01-A::XB_DynamicFuelSTOA)
            )
        )
    )
    (defun ATS|HOT-RBT|C_Repurpose (patron:string executor:string executee:string hot-rbt:string nonce:integer)
        @doc "Repurposes a Hot-Rbt to a another Account, Can only be done by atspair owner"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (srt:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::HOT-RBT|C_Repurpose patron executor executee hot-rbt nonce)
                )
                (format "Succesfully repurposed HOT-RBT {} Nonce {} to Account {}" [hot-rbt nonce srt])
            )
        )
    )
    ;;
    (defun ATS|C_Issue:list (patron:string executor:string ats:[string] index-decimals:[integer] reward-token:[string] rt-nfr:[bool] reward-bearing-token:[string] rbt-nfr:[bool])
        @doc "Issues and Autostake Pair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ATS::C_Issue patron executor ats index-decimals reward-token rt-nfr reward-bearing-token rbt-nfr)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (at "output" ico)
            )
        )
    )
    (defun ATS|C_RotateOwnership (patron:string executor:string executee:string ats:string)
        @doc "Rotates ATSPair Ownership"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_RotateOwnership patron executor executee ats)
                )
                (format "Succesfully changed ownership for ATS-Pair {}" [ats])
            )
        )
    )
    (defun ATS|C_Control (patron:string executor:string ats:string can-change-owner:bool syphoning:bool hibernate:bool)
        @doc "Controls the Properties of an ATS-Pair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_Control patron executor ats can-change-owner syphoning hibernate)
                )
                (format "Succesfully controlled ATS-Pair {}" [ats])
            )
        )
    )
    (defun ATS|C_UpdateRoyalty (patron:string executor:string ats:string royalty:decimal)
        @doc "Updates the Royalty value for an ATS-Pair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_UpdateRoyalty patron executor ats royalty)
                )
                (format "Royalty for ATS-Pair {} updated Succesfully to {} Promile" [ats royalty])
            )
        )
    )
    (defun ATS|C_UpdateSyphon (patron:string executor:string ats:string syphon:decimal)
        @doc "Updates the Syphoning Index value for an ATS-Pair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_UpdateSyphon patron executor ats syphon)
                )
                (format "Syphon Index for ATS-Pair {} updated Succesfully to {}" [ats syphon])
            )
        )
    )
    (defun ATS|C_SetHibernationFees (patron:string executor:string ats:string peak:decimal decay:decimal)
        @doc "Updates the Hibernation Fees an ATS-Pair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_SetHibernationFees patron executor ats peak decay)
                )
                (format "Hibernation Fees for ATS-Pair {} set to {} Promile-Peak and {} Promile-Decay per Day" [ats peak decay])
            )
        )
    )
    ;;
    (defun ATS|C_ToggleParameterLock (patron:string executor:string ats:string toggle:bool)
        @doc "Toggle ATSPair Parameter Lock"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ATS::C_ToggleParameterLock patron executor ats toggle)
                    )
                    (collect:bool (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XE_ConditionalFuelSTOA collect)
            )
        )
    )
    (defun ATS|C_AddSecondary (patron:string executor:string ats:string reward-token:string rt-nfr:bool)
        @doc "Adds a Secondary RT to an ATSPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_AddSecondary patron executor ats reward-token rt-nfr)
                )
                (if rt-nfr
                    (format "Succesfully Added {} as a secondary Reward Token for the ATS-Pair {} with Native-Fee-Recovery" [reward-token ats])
                    (format "Succesfully Added {} as a secondary Reward Token for the ATS-Pair {} without Native-Fee-Recovery" [reward-token ats])
                )
                
            )
        )
    )
    ;;
    (defun ATS|C_ControlColdRecoveryFees (patron:string executor:string ats:string c-nfr:bool c-fr:bool)
        @doc "Adds a Secondary RT to an ATSPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_ControlColdRecoveryFees patron executor ats c-nfr c-fr)
                )
                (format "Succesfully controlled Cold Recovery Fees for ATS-Pair {}" [ats])
                
            )
        )
    )
    (defun ATS|C_SetColdRecoveryFees (patron:string executor:string ats:string fee-positions:integer fee-thresholds:[decimal] fee-array:[[decimal]])
        @doc "Adds a Secondary RT to an ATSPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_SetColdRecoveryFees patron executor ats fee-positions fee-thresholds fee-array)
                )
                (format "Succesfully set Cold Recovery Fees for ATS-Pair {}" [ats])
                
            )
        )
    )
    (defun ATS|C_SetColdRecoveryDuration (patron:string executor:string ats:string soft-or-hard:bool base:integer growth:integer)
        @doc "Adds a Secondary RT to an ATSPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_SetColdRecoveryDuration patron executor ats soft-or-hard base growth)
                )
                (format "Succesfully set Cold Recovery Duration for ATS-Pair {}" [ats])
                
            )
        )
    )
    (defun ATS|C_ToggleElite (patron:string executor:string ats:string toggle:bool)
        @doc "Toggles ATSPair Elite Functionality"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_ToggleElite patron executor ats toggle)
                )
                (if toggle
                    (format "Succesfully switched on Elite Mode for ATS-Pair {}" [ats])
                    (format "Succesfully switched off Elite Mode for ATS-Pair {}" [ats])
                )
            )
        )
    )
    (defun ATS|C_ToggleUpgrade (patron:string executor:string ats:string toggle:bool)
        @doc "Sets can-upgrade for an ATS-Pair (audit finding #21L / L3). Gates C_Control \
            \ (can-change-owner/syphoning/hibernate) - false blocks C_Control entirely \
            \ until set back to true."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_ToggleUpgrade patron executor ats toggle)
                )
                (if toggle
                    (format "Succesfully allowed further Property Upgrades (can-upgrade) for ATS-Pair {}" [ats])
                    (format "Succesfully blocked further Property Upgrades (can-upgrade) for ATS-Pair {} - C_Control is now disabled until this is turned back on" [ats])
                )
            )
        )
    )
    (defun ATS|C_SwitchColdRecovery (patron:string executor:string ats:string toggle:bool)
        @doc "Switches on or off Cold Recovery"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_SwitchColdRecovery patron executor ats toggle)
                )
                (if toggle
                    (format "Succesfully switched on Cold Recovery for ATS-Pair {}" [ats])
                    (format "Succesfully switched off Cold Recovery for ATS-Pair {}" [ats])
                )
                
            )
        )
    )
    ;;
    (defun ATS|C_AddHotRBT (patron:string executor:string ats:string hot-rbt:string)
        @doc "Adds a Hot-RBT to an ATS-Pair immutably \
            \ Must be a non special DPOF Token with zero Supply \
            \ Ownership of this Token is transfered to the ATS|SC_NAME"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_AddHotRBT patron executor ats hot-rbt)
                )
                (format "Succesfully added DPOF {} as Hot-RBT for ATS-Pair {}" [hot-rbt ats])
            )
        )
    )
    (defun ATS|C_ControlHotRecoveryFee (patron:string executor:string ats:string h-fr:bool)
        @doc "Controls Hot Recovery Fees"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_ControlHotRecoveryFee patron executor ats h-fr)
                )
                (format "Succesfully controlled Hot-Recovery Fee for ATS-Pair {}" [ats])
            )
        )
    )
    (defun ATS|C_SetHotRecoveryFee (patron:string executor:string ats:string promile:decimal decay:integer)
        @doc "Controls Hot Recovery Fees"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_SetHotRecoveryFees patron executor ats promile decay)
                )
                (format "Succesfully set Hot-Recovery Fees for ATS-Pair {} to {} Promile and {} Days-Decay" [ats promile decay])
            )
        )
    )
    (defun ATS|C_SwitchHotRecovery (patron:string executor:string ats:string toggle:bool)
        @doc "Switches on or off Hot Recovery"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_SwitchHotRecovery patron executor ats toggle)
                )
                (if toggle
                    (format "Succesfully switched on Hot Recovery for ATS-Pair {}" [ats])
                    (format "Succesfully switched off Hot Recovery for ATS-Pair {}" [ats])
                )
                
            )
        )
    )
    ;;
    (defun ATS|C_SetDirectRecoveryFee (patron:string executor:string ats:string promile:decimal)
        @doc "Controls Direct Recovery Fees"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_SetDirectRecoveryFee patron executor ats promile)
                )
                (format "Succesfully set Direct-Recovery Fees for ATS-Pair {} to {} Promile" [ats promile])
            )
        )
    )
    (defun ATS|C_SwitchDirectRecovery (patron:string executor:string ats:string toggle:bool)
        @doc "Switches on or off Direct Recovery"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATS::C_SwitchDirectRecovery patron executor ats toggle)
                )
                (if toggle
                    (format "Succesfully switched on Direct Recovery for ATS-Pair {}" [ats])
                    (format "Succesfully switched off Direct Recovery for ATS-Pair {}" [ats])
                )
                
            )
        )
    )
    ;;
    ;;
    (defun ATS|CC_RemoveSecondary (patron:string executor:string ats:string reward-token:string)
        @doc "Controls Direct Recovery Fees"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::CC_RemoveSecondary patron executor ats reward-token)
                )
                (format "Succesfully removed RT {} from ATS-Pair {}" [reward-token ats])
            )
        )
    )
    (defun ATS|C_WithdrawRoyalties (patron:string executor:string executee:string ats:string)
        @doc "Withdraws ATS-Pair Royalties, if non-zero"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (st:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_WithdrawRoyalties patron executor executee ats)
                )
                (format "Succesfully withdrawn Royalties from ATS-Pair {} to Account {}" [ats st])
            )
        )
    )
    (defun ATS|C_KickStart (patron:string executor:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        @doc "Kickstarst an ATSPair, so that it starts at a given Index \
            \ Can only be done on a freshly created ATS-Pair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ATSU::C_KickStart patron executor ats rt-amounts rbt-request-amount)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Succesfully Kickstarted ATS-Pair {} to an Index of {}" [ats (at 0 (at "output" ico))])
            )
        )
    )
    (defun ATS|C_Fuel (patron:string executor:string ats:string reward-token:string amount:decimal)
        @doc "Fuels an ATSPair with RT Tokens, increasing its Index"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (prev-index:decimal (ref-ATS::URC_Index ats))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_Fuel patron executor ats reward-token amount)
                )
                (format "Succesfully fueld ATS-Pair {} increasing its index by {}"
                    [ats (- (ref-ATS::URC_Index ats) prev-index)]
                )
            )
        )
    )
    (defun ATS|C_Coil (patron:string executor:string ats:string rt:string amount:decimal)
        @doc "Coils an RT Token from a specific ATS-Pair, generating a RBT Token \
        \ Only works if <ats> has hibernation off."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ATSU::C_Coil patron executor ats rt amount)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Succesfully coiled {} {} on ATS-Pair {} generating {} RBT Tokens" [amount rt ats (at 0 (at "output" ico))])
            )
        )
    )
    (defun ATS|C_Curl (patron:string executor:string ats1:string ats2:string rt:string amount:decimal)
        @doc "Curl double coils an RT Token in 2 chained ATS-Pairs \
            \ The RBT Token of <ats1> must be RBT Token in <ats2> \
            \ Both ATS-Pairs must have hibernation off for this to work."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ATSU::C_Curl patron executor ats1 ats2 rt amount)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Succesfully curled {} {} on ATS-Pairs {} and {} generating {} RBT Tokens of the second ATS-Pair" 
                    [amount rt ats1 ats2 (at 0 (at "output" ico))]
                )
            )
        )
    )
    (defun ATS|C_VestedCoil (patron:string executor:string ats:string coil-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer)
        @doc "Coils a DPTF Token and Vests its output to <target-account> \
            \ Requires that: \
            \ *]Input DPTF is part of an ATSPair, the <ats> \
            \ *]That the RBT of <ats> has a vested counterpart \
            \ \
            \ Outputs the resulted Vested Cold-RBT Amount \
            \ Only the Owner of <coil-token> can execute thi function, \
            \ as this is prerequisite for Vesting"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-VST:module{VestingV5} VST)
                    ;;
                    (coil-data:object{AutostakeV4.CoilData} 
                        (ref-ATS::URC_RewardBearingTokenAmounts ats coil-token amount)
                    )
                    (c-rbt:string (at "rbt-id" coil-data))
                    (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (ref-ATSU::C_Coil patron executor ats coil-token amount)
                            (ref-VST::C_Vest patron executor target-account c-rbt c-rbt-amount offset duration milestones)
                        ]
                        []
                    )
                )
                (format "Succesfully coiled {} {} on ATS-Pair {} generating {} Vested RBT Tokens" [amount coil-token ats c-rbt-amount])
            )
        )
    )
    (defun ATS|C_VestedCurl (patron:string executor:string ats1:string ats2:string curl-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer)
        @doc "Same as <ATS|C_VestedCoil> but instead Curls the input Token. \
            \ Requires that : \
            \ *]Input DPTF is part of an ATSPair, the <ats1> \
            \ *]That the Cold-RBT Token of the <ats1> is RT in <ats2> \
            \ *]That Cold-RBT of <ats2> has a vested counterpat \
            \ \
            \ Outputs the resulted Vested Cold-RBT of <ats2>"
        (with-capability (P|TS)
            (let*
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-VST:module{VestingV5} VST)
                    ;;
                    (coil1-data:object{AutostakeV4.CoilData} 
                        (ref-ATS::URC_RewardBearingTokenAmounts ats1 curl-token amount)
                    )
                    (coil2-data:object{AutostakeV4.CoilData} 
                        (ref-ATS::URC_RewardBearingTokenAmounts ats2 (at "rbt-id" coil1-data) (at "rbt-amount" coil1-data))
                    )
                    (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (ref-ATSU::C_Curl patron executor ats1 ats2 curl-token amount)
                            (ref-VST::C_Vest patron executor target-account (at "rbt-id" coil2-data) c-rbt2-amount offset duration milestones)
                        ]
                        []
                    )
                )
                (format "Succesfully curled {} {} on ATS-Pair {} and {} generating {} Vested RBT Tokens of the second ATS-Pair" 
                    [amount curl-token ats1 ats2 c-rbt2-amount]
                )
            )
        )
    )
    (defun ATS|C_Constrict (patron:string executor:string ats:string rt:string amount:decimal dayz:integer)
        @doc "Constricts an RT Token from a specific ATS-Pair, generating a RBT Token in HIbernated Form \
        \ Only works if <ats> has hibernation on."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-VST::C_Constrict patron executor ats rt amount dayz)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Succesfully constricted {} {} on ATS-Pair {} generating {} Hibernated RBT Tokens" 
                    [amount rt ats (at 0 (at "output" ico))]
                )
            )
        )
    )
    (defun ATS|C_Brumate (patron:string executor:string ats1:string ats2:string rt:string amount:decimal dayz:integer)
        @doc "Brumate double coils an RT Token in 2 chained ATS-Pairs \
            \ The RBT Token of <ats1> must be RBT Token in <ats2> \
            \ Second ATS-Pair must have hibernation on for this to work."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-VST::C_Brumate patron executor ats1 ats2 rt amount dayz)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Succesfully brumated {} {} on ATS-Pairs {} and {} generating {} Hibernated RBT Tokens of the second ATS-Pair" 
                    [amount rt ats1 ats2 (at 0 (at "output" ico))]
                )
            )
        )
    )
    (defun ATS|C_Syphon (patron:string executor:string executee:string ats:string syphon-amounts:[decimal])
        @doc "Syphons from an ATS Pair, extracting RTs and decreasing ATSPair Index. \
            \ Syphoning can be executed until the set up Syphon limit is achieved"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (st:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_Syphon patron executor executee ats syphon-amounts)
                )
                (format "Succesfully syphoned {} RT Amount(s) from ATS-Pair {} to Target {}" [syphon-amounts ats st])
            )
        )
    )
    ;;
    (defun ATS|C_ColdRecovery (patron:string executor:string ats:string ra:decimal)
        @doc "Recovers Cold-RBT, disolving it, generating RTs cullable in the future. \
        \ Amount of RTs is determined by the ATS-Pair Index at the Cold Recovery Moment"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_ColdRecovery patron executor ats ra)
                )
                (format "Succesfully placed {} {} ATS-Pair RBT into Cold Recovery" [ra ats])
            )
        )
    )
    (defun ATS|C_Cull (patron:string executor:string ats:string)
        @doc "Culls an ATSPair, extracting RTs that are cullable. Fix (audit finding \
            \ #32N / N1): reports a distinct 'nothing to cull yet' message when nothing \
            \ was actually culled, instead of always claiming success - the underlying \
            \ crash-vs-graceful-empty-result fix lives in ATSU.URC_MultiCull."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ATSU::C_Cull patron executor ats)
                    )
                    (cw:[decimal] (at "output" ico))
                    (how-many-tokens:integer (length cw))
                    (total-culled:decimal (fold (+) 0.0 cw))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (if (= total-culled 0.0)
                    (format "Nothing to Cull just yet for ATS-Pair {} - no positions have reached their cull-time" [ats])
                    (format "Succesfully Culled {} RT(s) Tokens with amounts of {} from ATS-Pair {}" [how-many-tokens cw ats])
                )
            )
        )
    )
    ;;
    (defun ATS|C_HotRecovery (patron:string executor:string ats:string ra:decimal)
        @doc "Converts a Cold-RBT to a Hot-RBT, preparing it for Hot Recovery"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_HotRecovery patron executor ats ra)
                )
                (format "Succesfully converted {} RBT to Hot-RBT on ATS-Pair {}" [ra ats])
            )
        )
    )
    (defun ATS|C_Reverse (patron:string executor:string id:string nonce:integer)
        @doc "Reverses a Hot-RBT Nonce, converting it to Cold-RBT in its entirety \
            \ as the Hot-RBT doesnt have segmentation turned on"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ats:string (ref-DPOF::UR_RewardBearingToken id))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_Recover patron executor id nonce)
                )
                (format "Succesfully Converted Hot-RBT {} Nonce {} back into the Native RBT of ATS-Pair {}" [id nonce ats])
            )
        )
    )
    (defun ATS|C_Redeem (patron:string executor:string id:string nonce:integer)
        @doc "Redeems a Hot-RBT, recovering RTs"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ats:string (ref-DPOF::UR_RewardBearingToken id))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_Redeem patron executor id nonce)
                )
                (format "Succesfully Redeemed Hot-RBT {} Nonce {} back in RTs for ATS-Pair {}" [id nonce ats])
            )
        )
    )
    ;;
    (defun ATS|C_DirectRecovery (patron:string executor:string ats:string ra:decimal)
        @doc "Directly Recovers RBT to RTs using Direct Recovery"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_DirectRecovery patron executor ats ra)
                )
                (format "Succesfully recovered directly {} RBT Token on ATS-Pair {}" [ra ats])
            )
        )
    )
    ;;  [VST_Client]
    (defun VST|C_CreateFrozenLink:[string] (patron:string executor:string dptf:string)
        @doc "Creates a Frozen Link, issuing a Special-DPTF as a frozen counterpart for another DPTF \
            \ A Frozen Link is immutable, and noted in the Token Properties of both DPTFs \
            \ A Special DPTF of the Frozen variety, is used for implementing the FROZEN Functionality for a DPTF Token \
            \ So called FROZEN Tokens are meant to be frozen on the account holding them, and only be used by that account, \
            \ for specific purposes only, defined by the <dptf> owner, which is also the owner of the Frozen Token. \
            \ Frozen Tokens can never be converted back to the original <dptf> Token they were created from \
            \ \
            \ Only the <dptf> owner can create Frozen Tokens to Target Accounts, \
            \ or designate other Smart Ouronet Accounts to create them \
            \ \
            \ Frozen Tokens can be used to add Swpair Liquidity, as if they were the initial <dptf> token \
            \ This can be done, when this functionality is turned on for the Swpair, and using a Frozen Token for adding Liquidity \
            \ generates a Frozen LP Token, which behaves similarly to the Frozen Token \
            \ that is, it can never be converted back to the SWPairs native LP, locking liquidity in place \
            \ Existing LPs can also be frozen, permanently locking liquidity \
            \ \
            \ VESTA will be the first Token that will be making use of this functionality"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-VST::C_CreateFrozenLink patron executor dptf)
                    )
                    (output-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                [
                    (format "Succesfully generated a Frozen Link for the DPTF {}, issuing the Frozen DPTF {}" 
                        [dptf output-id]
                    )
                    output-id
                ]
                
            )
        )
    )
    (defun VST|C_CreateReservationLink:[string] (patron:string executor:string dptf:string)
        @doc "Creates a Reservation Link, issuing a Special-DPTF as a reserved counterpart for another DPTF \
            \ A Reservation Link is immutable, and noted in the Token Properties of both DPTFs \
            \ A Special DPTF of the Reserved variety, is used for implementing the RESERVED Functionality for a DPTF Token \
            \ So called RESERVED Tokens are meant to be frozen on the account holding them, and only be used by that account, \
            \ for specific purposes only, defined by the <dptf> owner, which is also the owner of the Reserved Token. \
            \ Reserved Tokens can never be converted back to the original <dptf> Token they were created from \
            \ \
            \ As opposed to frozen tokens, where only the <dptf> owner can generate them or designated Ouronet Accounts, \
            \ Reserved Tokens can be generated by clients, using as input the <dptf> Token, only when reservations are open by the <dptf> owner \
            \ That is, the <dptf> owner dictates when clients can generate reserved tokens from the input <dptf>, \
            \ and as such, reserved tokens can be used for special discounts when sales are planned with the main <dptf> Token, \
            \ as if they were the main <dptf> token. \
            \ \
            \ Reserved Tokens cannot be used to add liquidty on any Swpair. \
            \ \
            \ OURO will be the first Token that will be making use of this functionality"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-VST::C_CreateReservationLink patron executor dptf)
                    )
                    (output-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                [
                    (format "Succesfully generated a Reservation Link for the DPTF {}, issuing the Reserved DPTF {}" 
                        [dptf output-id]
                    )
                    output-id
                ]
                
            )
        )
    )
    (defun VST|C_CreateBlessedLink:[string] (patron:string executor:string dptf:string)
        @doc "Creates a Blessed Link, issuing a Special-DPTF as a blessed counterpart for another DPTF \
            \ A Blessed Link is immutable, and noted in the Token Properties of both DPTFs \
            \ \
            \ A Blessed Token carries an INNATE transfer fee of 25%, collected to the same account \
            \ as IGNIS gas. That fee is written when the token is issued and cannot afterwards be \
            \ changed, re-targeted, switched off, or unlocked at any price -- it is a property of \
            \ the type rather than a setting on an instance. \
            \ \
            \ Blessed Tokens can never be converted back to the original <dptf> they were created \
            \ from, exactly as Frozen Tokens cannot. \
            \ \
            \ A Blessed Token cannot form a Liquidity Pool and cannot back an Autostake Pool. It \
            \ CAN be staked in an Acquisition Pool, which is what it exists for. \
            \ \
            \ VESTA will be the first Token that will be making use of this functionality"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-VST::C_CreateBlessedLink patron executor dptf)
                    )
                    (output-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                [
                    (format "Succesfully generated a Blessed Link for the DPTF {}, issuing the Blessed DPTF {}"
                        [dptf output-id]
                    )
                    output-id
                ]
            )
        )
    )
    (defun VST|C_CreateVestingLink:[string] (patron:string executor:string dptf:string)
        @doc "Creates a Vesting Link, issuing a Special-DPOF as a vested counterpart for another DPTF \
            \ A Vesting Link is immutable, and noted in the Token Properties of both the DPTF and the Special DPOF \
            \ A Special DPOF of the Vested variety, is used for implementing the Vesting Functionality for a DPTF Token \
            \ The <dptf> owner has the ability to vest its <dptf> token into a vested counterpart \
            \ specifying a target account, an offset, a duration and a number of milestones as vesting parameters \
            \ \
            \ The Target account receives the vested token, and according to its input vested parameters, \
            \ can revert it back to the <dptf> counterpart, as vesting intervals expire \
            \ \
            \ Vested Tokens cannot be used to add liquidity on any Swpair \
            \ \
            \ If a Vested Counterpart is created for a Token that is a Cold-RBT in an ATS Pair, \
            \ the RT owner of that ATS Pair can <coil>|<curl> the RT Token, and subsequently <vest> the output Hot-RBT token, \
            \ thus creating an additional layer of locking, for the input <RT> token, by converting it in a Vested Hot-RBT \
            \ OURO, AURYN and ELITE-AURYN will be the first Tokens that will make use of this functionality"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-VST::C_CreateVestingLink patron executor dptf)
                    )
                    (output-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                [
                    (format "Succesfully generated a Vesting Link for the DPTF {}, issuing the Vested DPOF {}" 
                        [dptf output-id]
                    )
                    output-id
                ]
                
            )
        )
    )
    (defun VST|C_CreateSleepingLink:[string] (patron:string executor:string dptf:string)
        @doc "Creates a Sleeping Link, issuing a Special-DPOF as a sleeping counterpart for another DPTF \
            \ A Sleeping Link is immutable, and noted in the Token Properties of both the DPTF and the Special DPOF \
            \ A Special DPOF of the Sleeping variety, is used for implementing the Sleeping Functionality for a DPTF Token \
            \ A Sleeping DPOF is similar to a vested Token, however it has a single period after which it can be converted \
            \ in its entirety, at once, into the initial <dptf> \
            \ As opposed to Vested DPOF Tokens, multiple Sleeping DPOF Tokens, can be unified into a single Sleeping Token \
            \ using a weigthed mean to determine the final time when it can be converted back to the initial <dptf> \
            \ \
            \ As oposed to Vested Tokens, Sleeping Tokens can be used to add Swpair Liquidity, as if they were the initial <dptf> token \
            \ This can be done, when this functionality is turned on for the Swpair, and using a Sleeping Token for adding Liquidity \
            \ generates a Sleeping LP Token, which behaves similarly to the Sleeping Token, inheriting its sleeping date, \
            \ that is, it can be converted back to the SWPairs native LP, when its sleeping interval expires \
            \ Existing LPs can also be put to sleep, locking liquidity for a given period \
            \ \
            \ VESTA will be the first Token that will be making use of this functionality"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-VST::C_CreateSleepingLink patron executor dptf)
                    )
                    (output-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                [
                    (format "Succesfully generated a Sleeping Link for the DPTF {}, issuing the Sleeping DPOF {}" 
                        [dptf output-id]
                    )
                    output-id
                ]
                
            )
        )
    )
    (defun VST|C_CreateHibernatingLink:[string] (patron:string executor:string dptf:string)
        @doc "Creates a Hibernating Link, issuing a Special-DPOF as a hibernating counterpart for another DPTF \
            \ A Hibernating Link is immutable, and noted in the Token Properties of both DPTF and the Special DPOF \
            \ A Special DPOF of the Hibernating variety, is used for implementing the Hibernating Functionality for a DPTF Token \
            \ A Hibernating DPOF is similar to a sleeping Token, with a few particularities. \
            \ It has a day granularity, and up to 100 years can be used for hibernating. \
            \ \
            \ In direct contrast to a Sleeping DPOF, which has to be waited up for it to be converted back to its original DPTF \
            \ the Hibernated DPOF can be converted on Demand back into its original DPTF, however there is a fee to do so, \
            \ if the hibernation period hasnt elaspsed. This fee decreases from 800 promile down to zero at its awakening time \
            \ The fee is automaticaly burned, and cannot be recovered by any means. \
            \ \
            \ Similarly to Sleeping DPOFs, multiple batches can be merged, using the same algoritm implemented for mergind of Sleeping DPOFs"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-VST::C_CreateHibernatingLink patron executor dptf)
                    )
                    (output-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                [
                    (format "Succesfully generated a Hibernation Link for the DPTF {}, issuing the Hibernated DPTF {}" 
                        [dptf output-id]
                    )
                    output-id
                ]
            )
        )
    )
    ;;  [VST Freezing]
    (defun VST|C_Freeze (patron:string executor:string freeze-output:string dptf:string amount:decimal)
        @doc "Freezes a DPTF Token"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (sfa:string (ref-I|OURONET::OI|UC_ShortAccount freeze-output))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Freeze patron executor freeze-output dptf amount)
                )
                (format "Succesfully freeze {} DPTF {} to Account {}" [amount dptf sfa])
            )
        )
    )
    (defun VST|C_RepurposeFrozen (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string)
        @doc "Repurposes a Frozen DPTF to another account"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (srf:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (srt:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeFrozen patron executor executee dptf-to-repurpose repurpose-to)
                )
                (format "Succesfully repurposed Frozen DPTF {} from {} to {}" [dptf-to-repurpose srf srt])
            )
        )
    )
    (defun VST|C_ToggleTransferRoleFrozenDPTF (patron:string executor:string s-dptf:string target:string toggle:bool)
        @doc "Toggles Transfer Role for a Frozen DPTF"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_ToggleTransferRoleFrozenDPTF patron executor s-dptf target toggle)
                )
                (format "Succefully toggled Transfer Role for the Frozen DPTF {}" [s-dptf])
            )
        )
    )
    ;;  [VST Reserving]
    (defun VST|C_Reserve (patron:string executor:string dptf:string amount:decimal)
        @doc "Reserves a DPTF Token"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (sr:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Reserve patron executor dptf amount)
                )
                (format "Account {} succesfully reserved {} {} Tokens" [sr amount dptf])
            )
        )
    )
    (defun VST|C_Unreserve (patron:string executor:string r-dptf:string amount:decimal)
        @doc "Unreserves a DPTF Token"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (su:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Unreserve patron executor r-dptf amount)
                )
                (format "Account {} succesfully unreserved {} {} Tokens" [su amount r-dptf])
            )
        )
    )
    (defun VST|C_RepurposeReserved (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string)
        @doc "Repurposes a Reserved DPTF to another account"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (srf:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (srt:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeReserved patron executor executee dptf-to-repurpose repurpose-to)
                )
                (format "Succesfully repurposed Reserved DPTF {} from {} to {}" [dptf-to-repurpose srf srt])
            )
        )
    )
    (defun VST|C_ToggleTransferRoleReservedDPTF (patron:string executor:string s-dptf:string target:string toggle:bool)
        @doc "Toggles Transfer Role for a Reserved DPTF"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_ToggleTransferRoleReservedDPTF patron executor s-dptf target toggle)
                )
                (format "Succefully toggled Transfer Role for the Reserved DPTF {}" [s-dptf])
            )
        )
    )
    ;;  [VST Vesting]
    (defun VST|C_Bless (patron:string executor:string bless-output:string dptf:string amount:decimal)
        @doc "Blesses a DPTF Token"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (sba:string (ref-I|OURONET::OI|UC_ShortAccount bless-output))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Bless patron executor bless-output dptf amount)
                )
                (format "Succesfully blessed {} DPTF {} to Account {}" [amount dptf sba])
            )
        )
    )
    (defun VST|C_RepurposeBlessed (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string)
        @doc "Repurposes a Blessed DPTF to another account"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (srf:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (srt:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeBlessed patron executor executee dptf-to-repurpose repurpose-to)
                )
                (format "Succesfully repurposed Blessed DPTF {} from {} to {}" [dptf-to-repurpose srf srt])
            )
        )
    )
    (defun VST|C_Vest (patron:string executor:string target-account:string dptf:string amount:decimal offset:integer seconds:integer milestones:integer)
        @doc "Vests a DPTF Token, generating ist Vested DPOF Counterspart"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (sv:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (sta:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Vest patron executor target-account dptf amount offset seconds milestones)
                )
                (format "Succesfully vested DPTF {} From Account {} to Account {}" [dptf sv sta])
            )
        )
    )
    (defun VST|C_Unvest (patron:string executor:string dpof:string nonce:integer)
        @doc "Culls the Vested DPOF Token, recovering its DPTF counterpart."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (su:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Unvest patron executor dpof nonce)
                )
                (format "Succesfully unvested DPOF {} Nonce {} to Account {}" [dpof nonce su])
            )
        )
    )
    (defun VST|C_RepurposeVested (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string)
        @doc "Repurposes a Vested DPOF to another account"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (srf:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (srt:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeVested patron executor executee dpof-to-repurpose nonce repurpose-to)
                )
                (format "Succesfully repurposed Vested DPTF {} Nonce {}from {} to {}" [dpof-to-repurpose nonce srf srt])
            )
        )
    )
    ;;  [VST Sleeping]
    (defun VST|C_Sleep (patron:string executor:string target-account:string dptf:string amount:decimal seconds:integer)
        @doc "Sleeps a DPTF Token, generating its Sleeping DPOF Counterpart"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (sta:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Sleep patron executor target-account dptf amount seconds)
                )
                (format "Sucesfully put to Sleep {} DPTF {} on Account {} for a Duration of {} seconds." [amount dptf sta seconds])
            )
        )
    )
    (defun VST|C_Unsleep (patron:string executor:string dpof:string nonce:integer)
        @doc "Culls the Sleeping DPOF Token, recovering its DPTF counterpart."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (su:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Unsleep patron executor dpof nonce)
                )
                (format "Succesfully unsleeped DPOF {} Nonce {} on Account {}" [dpof nonce su])
            )
        )
    )
    (defun VST|C_Merge(patron:string executor:string dpof:string nonces:[integer])
        @doc "Merges selected sleeping Tokens of an account, \
            \ releasing them if expired sleeping dpof-s exist within the selected tokens \
            \ Multiple existing Batches can be merged this way."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (sm:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Merge patron executor dpof nonces)
                )
                (format "Succesfully merged Sleeping DPOF {} Nonces {} to Account {}" [dpof nonces sm])
            )
        )
    )
    (defun VST|C_RepurposeMerge (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string)
        @doc "Repurposes multiple Sleeping DPOFs from <executee> to <repurpose-to>, while merging them"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (srf:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (srt:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeMerge patron executor executee dpof-to-repurpose nonces repurpose-to)
                )
                (format "Succesfully repurposed and merged Sleeping DPOF {} Nonces {} from {} to {}" 
                    [dpof-to-repurpose nonces srf srt]
                )
            )
        )
    )
    (defun VST|C_RepurposeSleeping (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string)
        @doc "Repurposes a single Sleeping DPOF from <executee> to <repurpose-to>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (srf:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (srt:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeSleeping patron executor executee dpof-to-repurpose nonce repurpose-to)
                )
                (format "Succesfully repurposed Sleeping DPOF {} Nonce {} from {} to {}" 
                    [dpof-to-repurpose nonce srf srt]
                )
            )
        )
    )
    (defun VST|C_ToggleTransferRoleSleepingDPOF (patron:string executor:string s-dpof:string target:string toggle:bool)
        @doc "Toggles Transfer Role for a Sleeping DPOF"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_ToggleTransferRoleSleepingDPOF patron executor s-dpof target toggle)
                )
                (format "Succefully toggled Transfer Role for the Sleeping DPTF {}" [s-dpof])
            )
        )
    )
    ;;  [VST Hibernating]
    (defun VST|C_Hibernate (patron:string executor:string target-account:string dptf:string amount:decimal dayz:integer)
        @doc "Hibernates a DPTF Token, generating its Hibernated DPOF Counterpart"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (sta:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Hibernate patron executor target-account dptf amount dayz)
                )
                (format "Sucesfully hibernated {} {} on Account {} for a Duration of {} days." [amount dptf sta dayz])
            )
        )
    )
    (defun VST|C_Awake (patron:string executor:string dpof:string nonce:integer)
        @doc "Culls the Hibernated DPOF Token, recovering its DPTF counterpart."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-VST::C_Awake patron executor dpof nonce)
                    )
                    (output:list (at "output" ico))
                    (v1:decimal (at 0 output))
                    (v2:decimal (at 1 output))
                    (v3:decimal (at 2 output))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (if (= v1 0.0)
                    (format "Awakend DPOF {} Nonce {} with no Hibernation Fee, getting the Full Amount of {} back" [dpof nonce v2])
                    (format "Awakend DPOF {} Nonce {} with a Hibernation Fee of {} Promile, relinquishing {} Tokens and getting only {} Tokens back" [dpof nonce v1 v3 v2])
                )
            )
        )
    )
    (defun VST|C_Slumber (patron:string executor:string dpof:string nonces:[integer])
        @doc "Merges selected hibernated Tokens of an account, \
            \ releasing them if expired sleeping dpof-s exist within the selected tokens \
            \ Multiple existing Batches can be merged this way."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (sm:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Slumber patron executor dpof nonces)
                )
                (format "Succesfully merged Hibernated DPOF {} Nonces {} to Account {}" [dpof nonces sm])
            )
        )
    )
    (defun VST|C_RepurposeSlumber (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string)
        @doc "Repurposes multiple Hibernated DPOFs from <executee> to <repurpose-to>, while merging them"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (srf:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (srt:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeSlumber patron executor executee dpof-to-repurpose nonces repurpose-to)
                )
                (format "Succesfully repurposed and merged Hibernated DPOF {} Nonces {} from {} to {}" 
                    [dpof-to-repurpose nonces srf srt]
                )
            )
        )
    )
    (defun VST|C_RepurposeHibernating (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string)
        @doc "Repurposes a single Hibernating DPOF from <executee> to <repurpose-to>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (srf:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (srt:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeHibernating patron executor executee dpof-to-repurpose nonce repurpose-to)
                )
                (format "Succesfully repurposed Hibernated DPOF {} Nonce {} from {} to {}" 
                    [dpof-to-repurpose nonce srf srt]
                )
            )
        )
    )
    (defun VST|C_ToggleTransferRoleHibernatingDPOF (patron:string executor:string s-dpof:string target:string toggle:bool)
        @doc "Toggles Transfer Role for a Hibernating DPOF"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_ToggleTransferRoleHibernatingDPOF patron executor s-dpof target toggle)
                )
                (format "Succefully toggled Transfer Role for the Hibernating DPTF {}" [s-dpof])
            )
        )
    )
    ;;  [LIQUID_Client]
    (defun LQD|C_UnwrapStoa (patron:string executor:string amount:decimal)
        @doc "Unwraps DPTF Stoa to Native Stoa"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-LIQUID:module{StoaLiquidStakingV3} LIQUID)
                    (su:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-LIQUID::C_UnwrapStoa patron executor amount)
                )
                (format "Succesfully Unwrapped {} STOA on Account {}" [amount su])
            )
        )
    )
    (defun LQD|C_WrapStoa (patron:string executor:string amount:decimal)
        @doc "Wraps Native Stoa to DPTF Stoa"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-LIQUID:module{StoaLiquidStakingV3} LIQUID)
                    (sw:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-LIQUID::C_WrapStoa patron executor amount)
                )
                (format "Succesfully Wrapped {} STOA on Account {}" [amount sw])
            )
        )
    )
    (defun LQD|C_UnwrapUrStoa (patron:string executor:string amount:decimal)
        @doc "Unwrapper is the Ouronet Account doing the Unwrapping. \
            \ Its attached Stoa address k:xxx must be registered in the UrStoa Account Table for this to work. \
            \ If its not registered there yet, the UI constructs a bespoke tx that creates the \
            \ account with the real signer's own (read-keyset \"ks\") immediately before this \
            \ call, the same pattern already used for native Stoa unwrap - there is no \
            \ standalone Pact function for this (see #13H, ROUND-02-FIXES.md). \
            \ \
            \ Its register status can be verified with <LIQUID.UR_IzOuronetAccountRegisteredForUrstoaHoldings>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-LIQUID:module{StoaLiquidStakingV3} LIQUID)
                    (su:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-LIQUID::C_UnwrapUrStoa patron executor amount)
                )
                (format "Succesfully Unwrapped {} URSTOA on Account {}" [amount su])
            )
        )
    )
    (defun LQD|C_WrapUrStoa (patron:string executor:string amount:decimal)
        @doc "Wrapper is the Ouronet Account doing the Wrapping. \
            \ Its attached Stoa address k:xxx must be registered in the UrStoa Account Table for this to work. \
            \ If its not registered there yet, the UI constructs a bespoke tx that creates the \
            \ account with the real signer's own (read-keyset \"ks\") immediately before this \
            \ call, the same pattern already used for native Stoa unwrap - there is no \
            \ standalone Pact function for this (see #13H, ROUND-02-FIXES.md). \
            \ \
            \ Its register status can be verified with <LIQUID.UR_IzOuronetAccountRegisteredForUrstoaHoldings>"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-LIQUID:module{StoaLiquidStakingV3} LIQUID)
                    (sw:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-LIQUID::C_WrapUrStoa patron executor amount)
                )
                (format "Succesfully Wrapped {} URSTOA on Account {}" [amount sw])
            )
        )
    )
    ;;  [OUROBOROS_Client]
    (defun ORBR|C_Compress (executor:string ignis-amount:decimal)
        @doc "Compresses IGNIS - Ouronet Gas Token, generating OUROBOROS \
            \ Only whole IGNIS Amounts greater than or equal to 1.0 can be used for compression \
            \ Similar to Sublimation, the output amount is dependent on OUROBOROS price, set at a minimum of 1$ \
            \ Compression has 98.5% efficiency, 1.5% is lost as fees."
        (with-capability (P|TS)
            (let
                (
                    (ref-ORBR:module{OuroborosV4} OUROBOROS)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ORBR::C_Compress executor ignis-amount)
                    )
                )
                (format "Succesfully compressed {} IGNIS to {} OUROBOROS" [ignis-amount (at 0 (at "output" ico))])
            )
        )
    )
    (defun ORBR|C_Sublimate (executor:string executee:string ouro-amount:decimal)
        @doc "Sublimates OUROBOROS, generating Ouronet Gas, in form of IGNIS Token \
            \ A minimum amount of 1 input OUROBOROS is required. Amount of IGNIS generated depends on OUROBOROS Price in $, \
            \ with the minimum value being set at 1$ (in case the actual value is lower than 1$ \
            \ Ignis is generated for 99% of the input Ouroboros amount, thus Sublimation has a fee of 1% \
            \ Needed for Sublimating negative Amounts"
        (with-capability (P|TS)
            (let
                (
                    (ref-ORBR:module{OuroborosV4} OUROBOROS)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ORBR::C_Sublimate executor executee ouro-amount)
                    )
                )
                (format "Succesfully sublimated {} OUROBOROS to {} IGNIS" [ouro-amount (at 0 (at "output" ico))])
            )
        )
    )
    (defun ORBR|C_SublimateV2 (executor:string executee:string ouro-amount:decimal)
        @doc "Sublimates OUROBOROS, generating Ouronet Gas, in form of IGNIS Token \
            \ A minimum amount of 1 input OUROBOROS is required. Amount of IGNIS generated depends on OUROBOROS Price in $, \
            \ with the minimum value being set at 1$ (in case the actual value is lower than 1$ \
            \ Ignis is generated for 99% of the input Ouroboros amount, thus Sublimation has a fee of 1% \
            \ Can be used for Sublimation when OURO Supply is Positive, also being used in Firestarter."
        (with-capability (P|TS)
            (let
                (
                    (ref-ORBR:module{OuroborosV4} OUROBOROS)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ORBR::C_SublimateV2 executor executee ouro-amount)
                    )
                )
                (format "Succesfully sublimated {} OUROBOROS to {} IGNIS" [ouro-amount (at 0 (at "output" ico))])
                (at 0 (at "output" ico))
            )
        )
    )
    (defun ORBR|C_WithdrawFees (patron:string executor:string executee:string id:string)
        @doc "Withdraws collected DPTF Fees collected in standard mode \
        \ DPTF Fees collected in standard mode cumullate on the OUROBOROS Smart Account \
        \ Only the Token Owner can withdraw these fees."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ORBR:module{OuroborosV4} OUROBOROS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (st:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ORBR::C_WithdrawFees patron executor executee id)
                )
                (format "Succesfully withdrawn DPTF Fees for DPTF {} to Account {}" [id st])
            )
        )
    )

)

;; --- tables for 03_TS01-C2.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_01/3_Talos/04_TS01-C3.pact ================
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_01/0_Interfaces/03_Talos.pact
;; NO FROZEN PREDECESSOR HERE. Audit fix #25 (M14/#39M) archived ClientThreeV2 in this
;; file; commit 6833a21 (2026-09-02) deleted it under StoicSyntax-Prefixes §7.10, which
;; retired the frozen-copy convention in favour of git history. The comment that claimed the
;; archive was 'frozen here' outlived the archive by two weeks — documentation that survives
;; what it describes is indistinguishable from correct, from the outside. See DEFECT-LEDGER §8.6.
(interface TalosStageOne_ClientThreeV6
    @doc "Exposes Ouronet Stage One Third Batch of Client Functions \
        \ Modules: SWP are included in the Second Batch\
        \ V2: Added Smart Swap entry points - SWP|CC_SmartSwapWithSlippage and SWP|CC_SmartSwapNoSlippage \
        \ for multi-hop token swaps across the entire pool base using BFS path tracing. \
        \ V3: Issue and fee-target surfaces use SwapperV4.PoolTokens / SwapperV4.FeeSplit (interface bump per versioning rule). \
        \ #34 Phase 8: SWP|C_SmartSwap{With,No}Slippage renamed to SWP|CC_SmartSwap{With,No}Slippage \
        \ (self-searching BFS variant); SWP|C_SmartSwap{With,No}Slippage is reserved for the \
        \ bundle-based, dirty-read-injected variant."

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables  ⟨cannot exist in an interface⟩
    ;;{G4}  capabilities
    ;;{G5}  functions

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    ;;{P2}  schemas
    ;;{P3}  tables  ⟨cannot exist in an interface⟩
    ;;{P4}  capabilities
    ;;{P5}  functions

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;{3.2}  schemas
    ;;{3.3}  tables  ⟨cannot exist in an interface⟩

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
    (defun SWP|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun SWP|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer))
    (defun SWP|C_UpdatePendingBrandingLPs (patron:string executor:string swpair:string entity-pos:integer logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun SWP|C_UpgradeBrandingLPs (patron:string executor:string swpair:string entity-pos:integer months:integer))
    ;;
    (defun SWP|C_ChangeOwnership (patron:string executor:string executee:string swpair:string))
    (defun SWP|C_EnableFrozenLP:string (patron:string executor:string swpair:string))
    (defun SWP|C_EnableSleepingLP:string (patron:string executor:string swpair:string))
    ;;Issue
    (defun SWP|C_IssueStable:list (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool))
    (defun SWP|C_IssueStandard:list (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool))
    (defun SWP|C_IssueWeighted:list (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool))
    ;;Management
    (defun SWP|C_ModifyCanChangeOwner (patron:string executor:string swpair:string new-boolean:bool))
    (defun SWP|C_ModifyWeights (patron:string executor:string swpair:string new-weights:[decimal]))
    (defun SWP|C_ToggleAddLiquidity (patron:string executor:string swpair:string toggle:bool))
    (defun SWP|C_ToggleSwapCapability (patron:string executor:string swpair:string toggle:bool))
    (defun SWP|C_ToggleFeeLock (patron:string executor:string swpair:string toggle:bool))
    (defun SWP|C_UpdateAmplifier (patron:string executor:string swpair:string amp:decimal))
    (defun SWP|C_UpdateFee (patron:string executor:string swpair:string new-fee:decimal lp-or-special:bool))
    (defun SWP|C_UpdateSpecialFeeTargets (patron:string executor:string swpair:string targets:[object{SwapperV5.FeeSplit}]))
    ;;Liquidity
    (defun SWP|C_AddLiquidity:string (patron:string executor:string swpair:string input-amounts:[decimal]))
    (defun SWP|C_AddIcedLiquidity:string (patron:string executor:string swpair:string input-amounts:[decimal]))
    (defun SWP|C_AddGlacialLiquidity:string (patron:string executor:string swpair:string input-amounts:[decimal]))
    (defun SWP|C_AddFrozenLiquidity:string (patron:string executor:string swpair:string frozen-dptf:string input-amount:decimal))
    (defun SWP|C_AddSleepingLiquidity:string (patron:string executor:string swpair:string sleeping-dpof:string nonce:integer))
    (defun SWP|C_RemoveLiquidity (patron:string executor:string swpair:string lp-amount:decimal))
    ;;#70L fix: SWP|C_Fuel/SWP|C_Firestarter are real, public functions on the TS01-C3
    ;;module below but were missing from this interface (interface-completeness gap,
    ;;not a security issue — both were still reachable via the concrete module ref).
    (defun SWP|C_Fuel (patron:string executor:string swpair:string input-amounts:[decimal]))
    (defun SWP|C_Firestarter (executor:string))
    ;;Smart Swap
    (defun SWP|CC_SmartSwapWithSlippage (patron:string executor:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage}))
    (defun SWP|CC_SmartSwapNoSlippage (patron:string executor:string input-id:string input-amount:decimal output-id:string))
    ;;#34 Phase 8: bundle-based, dirty-read-injected Smart Swap — built alongside, not
    ;;replacing, SWP|CC_SmartSwap{With,No}Slippage above, for direct gas comparison.
    (defun SWP|C_SmartSwapWithSlippage
        (patron:string executor:string input-id:string input-amount:decimal output-id:string
         slippage-bounds:object{SwapperUsageV4.Slippage} bundle:object{SwapperUsageV4.SmartSwapPathBundle})
    )
    (defun SWP|C_SmartSwapNoSlippage
        (patron:string executor:string input-id:string input-amount:decimal output-id:string
         bundle:object{SwapperUsageV4.SmartSwapPathBundle})
    )
    ;;Swap
    (defun SWP|C_SingleSwapWithSlippage (patron:string executor:string swpair:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage}))
    (defun SWP|C_SingleSwapNoSlippage (patron:string executor:string swpair:string input-id:string input-amount:decimal output-id:string))
    (defun SWP|C_MultiSwapWithSlippage (patron:string executor:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string slippage-bounds:object{SwapperUsageV4.Slippage}))
    (defun SWP|C_MultiSwapNoSlippage (patron:string executor:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string))

)
;;
(module TS01-C3 GOV
    @doc "TALOS Administrator and Client Module for Stage 1"

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements TalosStageOne_ClientThreeV6)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_TS01-C3                            (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|TS01-C1_ADMIN)))
    (defcap GOV|TS01-C1_ADMIN ()                        (enforce-guard GOV|MD_TS01-C3))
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
    (deftable P|T:{OuronetPolicyV2.P|S})                        ;;Key = <policy-name>
    (deftable P|MT:{OuronetPolicyV2.P|MS})                      ;;Key = P|I (module-identity singleton constant)
    ;;{P4}  capabilities
    (defcap P|TS ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (gap:bool (ref-DALOS::UR_GAP))
            )
            (enforce (not gap) "While Global Administrative Pause is online, no client Functions can be executed")
            (compose-capability (P|TALOS-SUMMONER))
        )
    )
    (defcap P|TALOS-SUMMONER ()
        @doc "Talos Summoner Capability"
        true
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
        (with-capability (GOV|TS01-C1_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|TS01-C1_ADMIN)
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
        (with-capability (GOV|TS01-C1_ADMIN)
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
        (with-capability (GOV|TS01-C1_ADMIN)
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
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (ref-P|LIQUID:module{OuronetPolicyV2} LIQUID)
                (ref-P|ORBR:module{OuronetPolicyV2} OUROBOROS)
                (ref-P|SWPT:module{OuronetPolicyV2} SWPT)
                (ref-P|SWP:module{OuronetPolicyV2} SWP)
                (ref-P|SWPI:module{OuronetPolicyV2} SWPI)
                (ref-P|SWPL:module{OuronetPolicyV2} SWPL)
                (ref-P|SWPLC:module{OuronetPolicyV2} SWPLC)
                (ref-P|SWPU:module{OuronetPolicyV2} SWPU)
                (ref-P|TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|IGNIS::P|A_AddIMP mg)
            (ref-P|LIQUID::P|A_AddIMP mg)
            (ref-P|ORBR::P|A_AddIMP mg)
            ;;
            (ref-P|SWPT::P|A_AddIMP mg)
            (ref-P|SWP::P|A_AddIMP mg)
            (ref-P|SWPI::P|A_AddIMP mg)
            (ref-P|SWPL::P|A_AddIMP mg)
            (ref-P|SWPLC::P|A_AddIMP mg)
            (ref-P|SWPU::P|A_AddIMP mg)
            (ref-P|TS01-A::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;
    ;;  [Swapper_Client]
    (defun SWP|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        @doc "Updates <pending-branding> for SWPair Token <entity-id> costing 400 IGNIS"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-B|SWP:module{BrandingUsagePrimaryV4} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-B|SWP::C_UpdatePendingBranding patron executor entity-id logo description website social)
                )
            )
        )
    )
    (defun SWP|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer)
        @doc "Similar to its DPTF, DPOF, ATS Variants"
        (with-capability (P|TS)
            (let
                (
                    (ref-B|SWP:module{BrandingUsagePrimaryV4} SWP)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (ref-B|SWP::C_UpgradeBranding patron executor entity-id months)
                (ref-TS01-A::XB_DynamicFuelSTOA)
            )
        )
    )
    (defun SWP|C_UpdatePendingBrandingLPs (patron:string executor:string swpair:string entity-pos:integer logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        @doc "Updates <pending-branding> for SWPair LPs (Native LP, Frozen LP or Sleeping LP) Token <entity-id> costing 200 IGNIS \
            \ <entity-pos> 1 = LP Token will be used \
            \ <entity-pos> 2 = Frozen-LP Token will be used \
            \ <entity-pos> 3 = Sleeping-LP Token will be used"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-B|SWPLC:module{BrandingUsageSecondaryV4} SWPLC)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-B|SWPLC::C_UpdatePendingBrandingLPs patron executor swpair entity-pos logo description website social)
                )
            )
        )
    )
    (defun SWP|C_UpgradeBrandingLPs (patron:string executor:string swpair:string entity-pos:integer months:integer)
        @doc "Similar to its DPTF, DPOF, ATS SWP Variants, but for SWPair LPs"
        (with-capability (P|TS)
            (let
                (
                    (ref-B|SWPLC:module{BrandingUsageSecondaryV4} SWPLC)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (ref-B|SWPLC::C_UpgradeBrandingLPs patron executor swpair entity-pos months)
                (ref-TS01-A::XB_DynamicFuelSTOA)
            )
        )
    )
    (defun SWP|C_ChangeOwnership (patron:string executor:string executee:string swpair:string)
        @doc "Changes Ownership of an SWPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWP::C_ChangeOwnership patron executor executee swpair)
                )
                (format "Succesfully changed ownership for SWP-Pair {}" [swpair])
            )
        )
    )
    (defun SWP|C_EnableFrozenLP:string (patron:string executor:string swpair:string)
        @doc "Enables the posibility of using Frozen Tokens to add Liquidity for an SWPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    ;;
                    (lp-id:string (ref-SWP::UR_TokenLP swpair))
                    (current-frozen-link:string (ref-DPTF::UR_Frozen lp-id))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWP::C_EnableFrozenLP patron executor swpair)
                    )
                    (issued-frozen-lp-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (if (= current-frozen-link BAR)
                    (do
                        (ref-TS01-A::XB_DynamicFuelSTOA)
                        (format "Succesfully Issued Frozen LP {} and enabled Frozen LP Functionality on SWP-Pair {}" [issued-frozen-lp-id swpair])
                    )
                    (format 
                        "Succesfully enabled Frozen LP Functionality on SWP-Pair {}, without issuing a Frozen LP, as it allready exists with id {}" 
                        [swpair current-frozen-link]
                    )
                )
            )
        )
    )
    (defun SWP|C_EnableSleepingLP:string (patron:string executor:string swpair:string)
        @doc "Enables the posibility of using Sleeping Tokens to add Liquidity for an SWPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    ;;
                    (lp-id:string (ref-SWP::UR_TokenLP swpair))
                    (current-sleeping-link:string (ref-DPTF::UR_Sleeping lp-id))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWP::C_EnableSleepingLP patron executor swpair)
                    )
                    (issued-sleeping-lp-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (if (= current-sleeping-link BAR)
                    (do
                        (ref-TS01-A::XB_DynamicFuelSTOA)
                        (format "Succesfully Issued Sleeping LP {} and enabled Frozen LP Functionality on SWP-Pair {}" [issued-sleeping-lp-id swpair])
                    )
                    (format 
                        "Succesfully enabled Sleeping LP Functionality on SWP-Pair {}, without issuing a Frozen LP, as it allready exists with id {}" 
                        [swpair current-sleeping-link]
                    )
                )
            )
        )
    )
    (defun SWP|C_IssueStable:list (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool)
        @doc "Issues a Stable Liquidity Pool. First Token in the liquidity Pool must have a connection to a principal Token \
            \ Stable Pools have the S designation. \
            \ Stable Pools can be created with up to 7 Tokens, and have by design equal weighting. \
            \ The <p> boolean defines if The Pool is a Principal Pools. \
            \ Principal Pools are always on, and cant be disabled by low-liquidity."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (weights:[decimal] (make-list (length pool-tokens) 1.0))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPI::C_Issue patron executor pool-tokens fee-lp weights amp p)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (at "output" ico)
            )
        )
    )
    (defun SWP|C_IssueStandard:list (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool)
        @doc "Issues a Standard, Constant Product Pool. \
            \ Constant Product Pools have the P Designation, and they are by design equal weigthed \
            \ Can also be created with up to 7 Tokens, also the <p> boolean determines if its a Principal Pool or not \
            \ The First Token must be a Principal Token \
            \ \
            \ Executor: ENFORCED INDIRECTLY, one line below. This function is a thin alias -- it \
            \ delegates the whole operation to its SIBLING SWP|C_IssueStable with the amplifier \
            \ pinned to -1.0, and that sibling forwards <executor> to SWPI::C_Issue, where the \
            \ proof lives (XE_IssueWrite -> TFT::C_MultiTransfer, named in SWPI::C_Issue's own \
            \ @doc). \
            \ \
            \ The route has to be written down because the delegation is SAME-MODULE: \
            \ _executorenforced's FORWARDED branch matches `ref-X::` hand-offs, which is correct \
            \ -- a foreign module is what would do the proving, and the tool can go and look. An \
            \ internal hop proves nothing by itself. \
            \ (patron/executor canon 2.2, indirect route named, 2026-09-22.)"
        (SWP|C_IssueStable patron executor pool-tokens fee-lp -1.0 p)
    )
    (defun SWP|C_IssueWeighted:list (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool)
        @doc "Issues a Weigthed Constant Liquidity Pool \
            \ Weigthed Pools have the W Designation, and the weights can be changed at will. \
            \ Can also be created with up to 7 Tokens, <p> boolean determines if its a Principal Pool or not \
            \ The First Token must also be a Principal Token"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPI::C_Issue patron executor pool-tokens fee-lp weights -1.0 p)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (at "output" ico)
            )
        )
    )
    (defun SWP|C_ModifyCanChangeOwner (patron:string executor:string swpair:string new-boolean:bool)
        @doc "Modifies the <can-change-owner> parameter of an SWPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWP::C_ModifyCanChangeOwner patron executor swpair new-boolean)
                )
                (format "Succesfully updated SWP-Pair {} <can-change-owner> Parameter" [swpair])
            )
        )
    )
    (defun SWP|C_ModifyWeights (patron:string executor:string swpair:string new-weights:[decimal])
        @doc "Modify weights for an SWPair. Works only for W Pools"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWP::C_ModifyWeights patron executor swpair new-weights)
                )
                (format "Succesfully updated SWP-Pair {} Weigths Parameter" [swpair])
            )
        )
    )
    (defun SWP|C_ToggleAddLiquidity (patron:string executor:string swpair:string toggle:bool)
        @doc "Toggle on or off the Functionality of adding liquidity for an <swpair> \
            \ When <toggle> is <true>, ensures required Mint, Burn, Transfer Roles are set, if not, set them. \
            \ The Roles are: \
            \ Mint and Burn Roles for LP Token (requires LP Token Ownership) \
            \ Fee Exemption Roles for all Tokens of an S-Pool, or \
            \ for all Tokens of a W- or P-Pool, except its first Token (which is principal) \
            \ Roles are needed to SWP|SC_NAME \
            \ \
            \ Requires <swpair> ownership"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWPLC::C_ToggleAddLiquidity patron executor swpair toggle)
                )
                (format "Succesfully toggled Liquidity Provisioning for SWP-Pair {}" [swpair])
            )
        )
    )
    (defun SWP|C_ToggleSwapCapability (patron:string executor:string swpair:string toggle:bool)
        @doc "Toggle on or off the Functionality of swapping for an <swpair> \
            \ When <toggle> is <true>, same setup for roles is executed as for <SWP|C_ToggleAddLiquidity> \
            \ \
            \ <On> Toggle can only be executed is <swpair> surpasses <(ref-SWP::UR_InactiveLimit)> \
            \ \
            \ Requires <swpair> ownership"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWPU::C_ToggleSwapCapability patron executor swpair toggle)
                )
                (format "Succesfully toggled Swap Capability for SWP-Pair {}" [swpair])
            )
        )
    )
    (defun SWP|C_ToggleFeeLock (patron:string executor:string swpair:string toggle:bool)
        @doc "Locks the SPWPair fees in place. Modifying the SWPair fees requires them to be unlocked \
            \ Unlocking costs STOA and is financially discouraged"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWP::C_ToggleFeeLock patron executor swpair toggle)
                    )
                    (collect:bool (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XE_ConditionalFuelSTOA collect)
                (format "Succesfully toggled the Fee Lock for the SWP-Pair {}" [swpair])
            )
        )
    )
    (defun SWP|C_UpdateAmplifier (patron:string executor:string swpair:string amp:decimal)
        @doc "Updates Amplifier Value; Only works on S-Pools (Stable Pools)"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWP::C_UpdateAmplifier patron executor swpair amp)
                )
                (format "Succesfully updated SWP-Pair {} Amplifier Parameter" [swpair])
            )
        )
    )
    (defun SWP|C_UpdateFee (patron:string executor:string swpair:string new-fee:decimal lp-or-special:bool)
        @doc "Updates Fees Values for an SWPair \
            \ The <lp-or-special> boolean defines whether its the LP-Fee or Special-Fee that is changed \
            \ THe LP Fee is the amount of Swap Output kept by the Liquidity Pool, increasing the Value of its LP Token(s) \
            \ The Special-Fee is the Fee that is collected to the Special-Fee-Targets \
            \ The Fee must be between 0.0001 - 320.0 (promile, that would be 32%) \
            \ When <liquid-boost>, an universal SWP Parameter (that can be set only by the admin) is set to true \
            \   an amount equal to the LP-Fee is also used to boost the Liquid Stoa Index \
            \   which is why the fee must be capped at close a third of 100% (320 promile in this case)"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWP::C_UpdateFee patron executor swpair new-fee lp-or-special)
                )
                (format "Succesfully updated SWP-Pair {} Fees" [swpair])
            )
        )
    )
    (defun SWP|C_UpdateSpecialFeeTargets (patron:string executor:string swpair:string targets:[object{SwapperV5.FeeSplit}])
        @doc "Updates the Special Fee Targets, along with their Split, for an SWPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWP::C_UpdateSpecialFeeTargets patron executor swpair targets)
                )
                (format "Succesfully updated SWP-Pair {} Special Fee Targets" [swpair])
            )
        )
    )
    ;;
    (defun SWP|C_Fuel
        (patron:string executor:string swpair:string input-amounts:[decimal])
        @doc "Fuels the <swpair> with <input-amounts> of Tokens. \
            \ Must contain values for all pool tokens, with zero for Tokens that arent used \
            \ Fueling increases Liquidity without issuing LP, therefore increasing LP Value"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWPLC::C_Fuel patron executor swpair input-amounts true true)
                )
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Succesfully fueled SWP-Pair {} with Token Amounts {}" [swpair input-amounts])
            )
        )
    )
    (defun SWP|C_AddLiquidity:string (patron:string executor:string swpair:string input-amounts:[decimal])
        @doc "Adds Liquidity using <input-amounts> on <swpair>, in its default Standard Mode. \
            \ Must Contain 0.0 for Tokens not used; Pool Token Order must be followed for desired <input-amounts> \
            \ 1000 IGNIS Flat Fee Cost for adding liquidity to deincentivize addition of small values \
            \ \
            \ Liquidity can also be added on a completely empty pool, \
            \ if no asymetric liquidity exists in the <input-amounts> \
            \ In this case, the original Token Ratios are used, the SWPair was created with. \
            \ \
            \ DEFAULT MODE \
            \ \
            \ If Asymmetric LP is detected, further IGNIS costs are enforced \
            \ <ignis-gaseous-tax>, <deficit-ignis-tax>, <boost-ignis-tax> \
            \ Also a specific quantity of LP is relinquished as <fuel-lp-tax>"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPLC::STOA-PID|C_AddStandardLiquidity patron executor swpair input-amounts stoa-pid)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Generated {} Native LP Tokens for Swpair {}"
                    [(at 0 (at "output" ico)) swpair]
                )
            )
        )
    )
    (defun SWP|C_AddIcedLiquidity:string (patron:string executor:string swpair:string input-amounts:[decimal])
        @doc "Same as <SWP|C_AddLiquidity>, but using ICED Mode \
            \ \
            \ ICED MODE \
            \ Returns a part of the <asymmetric-lp-amount> as Frozen LP \
            \ <Swpair> must be enabled for Frozen LP for this feature \
            \ Only works when asymetric-liquidity exists in <input-amounts> \
            \ if <input-amounts> have balanced-liquidity, Native LP is returned for it \
            \ \
            \ In ICED MODE, only the IGNIS <ignis-gaseous-tax> is paid \
            \ Therefore the <asymmetric-lp-fee-amount> is returned as native LP \
            \ While the rest of the <asymmetric-lp-amount> is returned as Frozen LP"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPLC::STOA-PID|C_AddIcedLiquidity patron executor swpair input-amounts stoa-pid)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Generated {} Native and {} Frozen LP Tokens for Swpair {}"
                    [(at 0 (at "output" ico)) (at 1 (at "output" ico)) swpair]
                )
            )
        )
    )
    (defun SWP|C_AddGlacialLiquidity:string (patron:string executor:string swpair:string input-amounts:[decimal])
        @doc "Same as <SWP|C_AddLiquidity>, but using GLACIAL Mode \
            \ \
            \ GLACIAL MODE \
            \ Returns all of the <asymmetric-lp-amount> as Frozen LP \
            \ <Swpair> must be enabled for Frozen LP for this feature \
            \ Only works when asymetric-liquidity exists in <input-amounts> \
            \ if <input-amounts> have balanced-liquidity, Native LP is returned for it \
            \ \
            \ In GLACIAL MODE, no further IGNIS taxes are paid"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPLC::STOA-PID|C_AddGlacialLiquidity patron executor swpair input-amounts stoa-pid)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Generated {} Native and {} Frozen LP Tokens for Swpair {}"
                    [(at 0 (at "output" ico)) (at 1 (at "output" ico)) swpair]
                )
            )
        )
    )
    (defun SWP|C_AddFrozenLiquidity:string (patron:string executor:string swpair:string frozen-dptf:string input-amount:decimal)
        @doc "Adds Liquidity using a single <input-amount> of a single <frozen-dptf> \
            \ Since this is an asymetric-liquidity-amount, it is bound by max. deviation rules \
            \ 1000 IGNIS Flat Fee Cost for adding liquidity. \
            \ \
            \ FROZEN MODE \
            \ Returns all LP Tokens as Frozen LP Tokens \
            \ <Swpair> must be enabled for Frozen LP for this feature \
            \ Also, a frozen link for one of the <swpair> Pool Tokens must have been previously created."
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPLC::STOA-PID|C_AddFrozenLiquidity patron executor swpair frozen-dptf input-amount stoa-pid)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Generated {} Frozen LP Tokens for Swpair {}"
                    [(at 0 (at "output" ico)) swpair]
                )
            )
        )
    )
    (defun SWP|C_AddSleepingLiquidity:string (patron:string executor:string swpair:string sleeping-dpof:string nonce:integer)
        @doc "Adds Liquidity using a single <input-amount> of a single <sleeping-dpof> \
        \ Since this is an asymetric-liquidity-amount, it is bound by max. deviation rules \
        \ 1000 IGNIS Flat Fee Cost for adding liquidity. \
        \ \
        \ SLEEPING MODE \
        \ Returns all LP Tokens as Sleeping LP tokens \
        \ <Swpair> must be enabled for Sleeping LP for this feature \
        \ Also, a sleeping link for one of the <swpair> Pool Tokens must have been previously created."
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPLC::STOA-PID|C_AddSleepingLiquidity patron executor swpair sleeping-dpof nonce stoa-pid)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Generated {} Leeping LP Tokens for Swpair {}"
                    [(at 0 (at "output" ico)) swpair]
                )  
            )
        )
    )
    (defun SWP|C_RemoveLiquidity (patron:string executor:string swpair:string lp-amount:decimal)
        @doc "Removes <swpair> Liquidity using <lp-amount> of LP Tokens \
            \ Always returns all Pool Tokens at current Pool Token Ratio \
            \ Removing Liquidty complety leaving the pool exactly empty (0.0 tokens) is fully supported"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPLC::C_RemoveLiquidity patron executor swpair lp-amount)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Removed {} LP Tokens from SWP-Pair {}, yielding {} of all Pool Tokens" [lp-amount swpair (at "output" ico)])
            )
        )
    )
    ;;Swaps
    (defun SWP|C_Firestarter (executor:string)
        @doc "Makes IGNIS for <executor> using 10 native Stoas"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-LIQUID:module{StoaLiquidStakingV3} LIQUID)
                    (ref-ORBR:module{OuroborosV4} OUROBOROS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    ;;
                    (ouro:string (ref-DALOS::UR_OuroborosID))
                    (ignis:string (ref-DALOS::UR_IgnisID))
                    (primordial:string (ref-SWP::UR_PrimordialPool))
                    (fire-starter-ignis:decimal (ref-DPTF::UR_AccountSupply ignis executor))
                    (fire-starter-ouro:decimal (ref-DPTF::UR_AccountSupply ouro executor))
                )
                (enforce
                    (fold (and) true
                        [
                            (< fire-starter-ouro 1.0)
                            (>= fire-starter-ouro 0.0)
                            (< fire-starter-ignis 100.0)
                        ]
                    )
                    "Only empty or allmost empty Ouronet Accounts can firestart"
                )
                (let
                    (
                        (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                        (wstoa:string (ref-DALOS::UR_WrappedStoaID))
                        (ref-SWPI:module{SwapperIssueV5} SWPI)
                        (ico1:object{IgnisCollectorV4.OutputCumulator}
                            (ref-LIQUID::C_WrapStoa executor executor 10.0)
                        )
                        (slippage-bounds:object{SwapperUsageV4.Slippage}
                            (ref-SWPU::UDC_SpawnSlippageBounds primordial [wstoa] [10.0] ouro -1.0)
                        )
                        (ico2:object{IgnisCollectorV4.OutputCumulator}
                            (ref-SWPU::C_Swap 
                                executor executor primordial [wstoa] [10.0] ouro 
                                -1.0 stoa-pid slippage-bounds
                            )
                        )
                        (gained-ouro:decimal (at 0 (at "output" ico2)))
                        (ico3:object{IgnisCollectorV4.OutputCumulator}
                            (ref-ORBR::C_SublimateV2 executor executor gained-ouro)
                        )
                    )
                    (ref-SWP::XE_UpdateStoaValue primordial (at 0 (ref-SWPI::URC_PoolValue primordial)))
                    (format "Used 10 native STOA to generate {} IGNIS with no IGNIS Costs!" [(at 0 (at "output" ico3))])              
                )
            )
        )
    )
    (defun SWP|CC_SmartSwapWithSlippage
        (
            patron:string
            executor:string
            input-id:string
            input-amount:decimal
            output-id:string
            slippage-bounds:object{SwapperUsageV4.Slippage}
        )
        @doc "Executes a Smart Swap from <input-id> to <output-id> with slippage protection. \
            \ Path is traced automatically via BFS across all pool bases. \
            \ #34 Phase 8: renamed from SWP|C_SmartSwapWithSlippage. \
            \ #65bL Phase 4 fix: the STOA-repricing loop below (one URC_PoolValue call \
            \ per distinct pool touched) now fetches the whole topology's raw graph \
            \ ONCE via URC_PoolValueFromRaw's shared <raw-graph>, instead of each \
            \ pool's own URC_PoolValue call independently re-reading and rebuilding \
            \ it. Safe per SWPT::UC_MakeGraphNodes being input/output-independent — \
            \ one fetch against the full <all-swpairs> universe covers every distinct \
            \ pool's own first-token->WSTOA query, not just the one it happened to be \
            \ fetched for (see URCx_HopperFromRaw's own doc). \
            \ #65bL Phase 7 fix: also builds the [GraphNode] graph itself \
            \ (SWPT::UC_MakeGraphFromRaw) ONCE, alongside <raw-graph> — every \
            \ URC_PoolValueFromGraph call below now reuses that same built graph \
            \ instead of each one independently re-deriving it from <raw-graph> \
            \ (a linear scan per node in the whole topology), same reasoning one \
            \ layer deeper (see URC_HopperFromGraph's own doc)."
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (ref-SWPT:module{SwapTracerV4} SWPT)
                    (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage:decimal (at "slippage-percent" slippage-bounds))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPU::CC_SmartSwap
                            patron executor input-id input-amount output-id
                            slippage stoa-pid slippage-bounds
                        )
                    )
                    (out:list (at "output" ico))
                    ;;#27M/M13 fix: removed the dead `path-edges` binding that used to
                    ;;shadow-recompute this via a fresh `URC_Hopper` BFS call (unused here —
                    ;;this loop already correctly used <at 3 out>, the swap's own recorded
                    ;;`distinct-edges`). Pure gas cleanup, no behavior change.
                    ;;
                    ;;#65bL Phase 4: fetched ONCE, shared across every distinct pool
                    ;;below — this is TOPOLOGY only (SWPT|Graph), unaffected by the
                    ;;swap's own reserve changes, so nothing depends on fetching it
                    ;;before or after the swap. Each pool's own reserve-dependent reads
                    ;;still happen live, inside the loop, per pool, as before.
                    (all-swpairs:[string] (ref-SWP::URC_Swpairs))
                    (all-nodes:[string] (ref-U|SWP::UC_MakeGraphNodes BAR BAR all-swpairs))
                    (raw-graph:[object{SwapTracerV4.RawGraphNode}] (ref-SWPT::URC_FetchRawGraph all-nodes))
                    ;;#65bL Phase 7: built ONCE here too — every URC_PoolValueFromGraph
                    ;;call below reused to share the graph-BUILD step, not just the raw
                    ;;read Phase 4 already shared. See URC_HopperFromGraph's own doc.
                    (graph:[object{BreadthFirstSearchV2.GraphNode}]
                        (ref-SWPT::UC_MakeGraphFromRaw BAR BAR all-swpairs raw-graph)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (map
                    (lambda (sp:string)
                        (ref-SWP::XE_UpdateStoaValue sp (at 0 (ref-SWPI::URC_PoolValueFromGraph sp graph)))
                    )
                    ;;G-46: `SWPU`'s slippage floor SOFT-FAILS -- it RETURNS a 1-element cumulator
                    ;;carrying the exceed-message rather than raising. The success arm returns 4
                    ;;elements. Indexing `(at 3 out)` unconditionally therefore turned every refused
                    ;;swap into `Array index out of bounds. Length (1), Index (3)`, destroying the
                    ;;message the guard had already built. The bundle twins have always carried this
                    ;;guard (see C_SmartSwapWithSlippage); the self-searching CC_ twins never got it.
                    ;;Applied to the NoSlippage variant too: its floor branch is unreachable today
                    ;;(the wrapper hardcodes slippage = -1.0), but its bundle twin guards it anyway,
                    ;;and an unreachable branch is what a later change makes reachable.
                    (if (= (length out) 4) (at 3 out) [])
                )
                (if (= (length out) 4)
                    (format "Succesfully smart-swapped {} {} to {} {} via {} Swaps over {} Pools" [input-amount input-id (at 0 out) output-id (at 1 out) (at 2 out)])
                    (format "Smart Swap not executed: {}" [(at 0 out)])
                )
            )
        )
    )
    (defun SWP|CC_SmartSwapNoSlippage
        (
            patron:string
            executor:string
            input-id:string
            input-amount:decimal
            output-id:string
        )
        @doc "Executes a Smart Swap from <input-id> to <output-id> without slippage protection. \
            \ Path is traced automatically via BFS across all pool bases. \
            \ #34 Phase 8: renamed from SWP|C_SmartSwapNoSlippage. \
            \ #65bL Phase 4/7 fix: see SWP|CC_SmartSwapWithSlippage's own doc — same \
            \ shared-raw-graph/shared-graph-build STOA-repricing-loop fixes, \
            \ mirrored here."
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (ref-SWPT:module{SwapTracerV4} SWPT)
                    (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage-bounds:object{SwapperUsageV4.Slippage}
                        (ref-SWPU::UDC_SpawnSmartSwapSlippageBounds input-id input-amount output-id -1.0)
                    )
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPU::CC_SmartSwap
                            patron executor input-id input-amount output-id
                            -1.0 stoa-pid slippage-bounds
                        )
                    )
                    (out:list (at "output" ico))
                    ;;#27M/M13 fix: was a post-swap `URC_Hopper` BFS recompute (`path-edges`)
                    ;;used to pick which pools get refreshed below — wrong, because it re-runs
                    ;;BFS against reserves the swap itself just mutated, so it can pick a
                    ;;different route than the one actually swapped (missed/stale refreshes,
                    ;;or spurious refreshes of untouched pools). Fixed to use <at 3 out>, the
                    ;;`distinct-edges` list XI_SmartSwap already recorded as the real traversed
                    ;;pools (19_SWPU.pact XI_SmartSwap) — matches SmartSwapWithSlippage's
                    ;;(already-correct) pattern above.
                    ;;
                    ;;#65bL Phase 4: fetched ONCE, shared across every distinct pool
                    ;;below — this is TOPOLOGY only (SWPT|Graph), unaffected by the
                    ;;swap's own reserve changes, so nothing depends on fetching it
                    ;;before or after the swap. Each pool's own reserve-dependent reads
                    ;;still happen live, inside the loop, per pool, as before.
                    (all-swpairs:[string] (ref-SWP::URC_Swpairs))
                    (all-nodes:[string] (ref-U|SWP::UC_MakeGraphNodes BAR BAR all-swpairs))
                    (raw-graph:[object{SwapTracerV4.RawGraphNode}] (ref-SWPT::URC_FetchRawGraph all-nodes))
                    ;;#65bL Phase 7: built ONCE here too — every URC_PoolValueFromGraph
                    ;;call below reused to share the graph-BUILD step, not just the raw
                    ;;read Phase 4 already shared. See URC_HopperFromGraph's own doc.
                    (graph:[object{BreadthFirstSearchV2.GraphNode}]
                        (ref-SWPT::UC_MakeGraphFromRaw BAR BAR all-swpairs raw-graph)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (map
                    (lambda (sp:string)
                        (ref-SWP::XE_UpdateStoaValue sp (at 0 (ref-SWPI::URC_PoolValueFromGraph sp graph)))
                    )
                    ;;G-46: `SWPU`'s slippage floor SOFT-FAILS -- it RETURNS a 1-element cumulator
                    ;;carrying the exceed-message rather than raising. The success arm returns 4
                    ;;elements. Indexing `(at 3 out)` unconditionally therefore turned every refused
                    ;;swap into `Array index out of bounds. Length (1), Index (3)`, destroying the
                    ;;message the guard had already built. The bundle twins have always carried this
                    ;;guard (see C_SmartSwapWithSlippage); the self-searching CC_ twins never got it.
                    ;;Applied to the NoSlippage variant too: its floor branch is unreachable today
                    ;;(the wrapper hardcodes slippage = -1.0), but its bundle twin guards it anyway,
                    ;;and an unreachable branch is what a later change makes reachable.
                    (if (= (length out) 4) (at 3 out) [])
                )
                (if (= (length out) 4)
                    (format "Succesfully smart-swapped {} {} to {} {} via {} Swaps over {} Pools" [input-amount input-id (at 0 out) output-id (at 1 out) (at 2 out)])
                    (format "Smart Swap not executed: {}" [(at 0 out)])
                )
            )
        )
    )
    (defun SWP|C_SmartSwapWithSlippage
        (
            patron:string
            executor:string
            input-id:string
            input-amount:decimal
            output-id:string
            slippage-bounds:object{SwapperUsageV4.Slippage}
            bundle:object{SwapperUsageV4.SmartSwapPathBundle}
        )
        @doc "#34 Phase 8: bundle-based Smart Swap with slippage protection — the route, \
            \ boost-path and stoa-paths are all supplied by <bundle> (assembled \
            \ client-side via dirty reads, HANDOFF doc P3.7), zero internal searching. \
            \ P3.4's dumb-writer: <stoa-results> (precomputed by \
            \ SWPU::URC_ComputeStoaValueResults inside SWPU::C_SmartSwap) is mapped \
            \ straight into XE_UpdateStoaValue below — no URC_PoolValue re-derivation \
            \ at the Talos layer at all, unlike SWP|CC_SmartSwapWithSlippage above."
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage:decimal (at "slippage-percent" slippage-bounds))
                    (result:list
                        (ref-SWPU::C_SmartSwap
                            patron executor input-id input-amount output-id
                            slippage stoa-pid slippage-bounds bundle
                        )
                    )
                    (ico:object{IgnisCollectorV4.OutputCumulator} (at 0 result))
                    (stoa-results:list (at 1 result))
                    (out:list (at "output" ico))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (map
                    (lambda (pv:object) (ref-SWP::XE_UpdateStoaValue (at "pool" pv) (at "stoa-value" pv)))
                    stoa-results
                )
                (if (= (length out) 4)
                    (format "Succesfully smart-swapped {} {} to {} {} via {} Swaps over {} Pools" [input-amount input-id (at 0 out) output-id (at 1 out) (at 2 out)])
                    (format "Smart Swap not executed: {}" [(at 0 out)])
                )
            )
        )
    )
    (defun SWP|C_SmartSwapNoSlippage
        (
            patron:string
            executor:string
            input-id:string
            input-amount:decimal
            output-id:string
            bundle:object{SwapperUsageV4.SmartSwapPathBundle}
        )
        @doc "#34 Phase 8: bundle-based Smart Swap without slippage protection. Unlike \
            \ SWP|CC_SmartSwapNoSlippage above, the dummy slippage-bounds object is built \
            \ via SWPU::UDC_Slippage directly (not UDC_SpawnSmartSwapSlippageBounds, \
            \ which itself performs a live URC_HopperActive search — defeating the whole \
            \ point of the bundle-based path)."
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage-bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_Slippage 0.0 0 0.0))
                    (result:list
                        (ref-SWPU::C_SmartSwap
                            patron executor input-id input-amount output-id
                            -1.0 stoa-pid slippage-bounds bundle
                        )
                    )
                    (ico:object{IgnisCollectorV4.OutputCumulator} (at 0 result))
                    (stoa-results:list (at 1 result))
                    (out:list (at "output" ico))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (map
                    (lambda (pv:object) (ref-SWP::XE_UpdateStoaValue (at "pool" pv) (at "stoa-value" pv)))
                    stoa-results
                )
                (if (= (length out) 4)
                    (format "Succesfully smart-swapped {} {} to {} {} via {} Swaps over {} Pools" [input-amount input-id (at 0 out) output-id (at 1 out) (at 2 out)])
                    (format "Smart Swap not executed: {}" [(at 0 out)])
                )
            )
        )
    )
    (defun SWP|C_SingleSwapWithSlippage
        (
            patron:string
            executor:string
            swpair:string
            input-id:string
            input-amount:decimal
            output-id:string
            slippage-bounds:object{SwapperUsageV4.Slippage}
        )
        @doc "Executes A Swap from <input-id> with <input-amount> to <output-id> with <slippage>"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage:decimal (at "slippage-percent" slippage-bounds))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPU::C_Swap 
                            patron executor swpair [input-id] [input-amount] output-id 
                            slippage stoa-pid slippage-bounds
                        )
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                ;;G-47: the refusal payload is ALSO one element here, so `(at 0 ...)` does not
                ;;fault -- it silently interpolates the exceed-message into a sentence that starts
                ;;"Succesfully swapped". The transaction commits, the swap @event has already fired
                ;;(it sits on the `with-capability`, ahead of the floor check), and nothing moved.
                ;;Length cannot discriminate: success is `[o-id-netto]` (a decimal), refusal is
                ;;`[exceed-message]` (a string). The TYPE is the only thing that differs.
                (if (= (typeof (at 0 (at "output" ico))) "string")
                    (format "Swap not executed: {}" [(at 0 (at "output" ico))])
                    (format "Succesfully swapped input(s) to {} {}" [(at 0 (at "output" ico)) output-id])
                )
            )
        )
    )
    (defun SWP|C_SingleSwapNoSlippage
        (
            patron:string
            executor:string
            swpair:string
            input-id:string
            input-amount:decimal
            output-id:string
        )
        @doc "Executes A Swap from <input-id> with <input-amount> to <output-id> without slippage"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage-bounds:object{SwapperUsageV4.Slippage}
                        (ref-SWPU::UDC_SpawnSlippageBounds swpair [input-id] [input-amount] output-id -1.0)
                    )
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPU::C_Swap 
                            patron executor swpair [input-id] [input-amount] output-id 
                            -1.0 stoa-pid slippage-bounds
                        )
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Succesfully swapped input(s) to {} {}" [(at 0 (at "output" ico)) output-id])
            )
        )
    )
    (defun SWP|C_MultiSwapWithSlippage
        (
            patron:string
            executor:string
            swpair:string
            input-ids:[string]
            input-amounts:[decimal]
            output-id:string
            slippage-bounds:object{SwapperUsageV4.Slippage}
        )
        @doc "Executes A Swap from <input-ids> with <input-amounts> to <output-id> with <slippage>"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage:decimal (at "slippage-percent" slippage-bounds))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPU::C_Swap 
                            patron executor swpair input-ids input-amounts output-id 
                            slippage stoa-pid slippage-bounds
                        )
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                ;;G-47: the refusal payload is ALSO one element here, so `(at 0 ...)` does not
                ;;fault -- it silently interpolates the exceed-message into a sentence that starts
                ;;"Succesfully swapped". The transaction commits, the swap @event has already fired
                ;;(it sits on the `with-capability`, ahead of the floor check), and nothing moved.
                ;;Length cannot discriminate: success is `[o-id-netto]` (a decimal), refusal is
                ;;`[exceed-message]` (a string). The TYPE is the only thing that differs.
                (if (= (typeof (at 0 (at "output" ico))) "string")
                    (format "Swap not executed: {}" [(at 0 (at "output" ico))])
                    (format "Succesfully swapped input(s) to {} {}" [(at 0 (at "output" ico)) output-id])
                )
            )
        )
    )
    (defun SWP|C_MultiSwapNoSlippage
        (
            patron:string
            executor:string
            swpair:string
            input-ids:[string]
            input-amounts:[decimal]
            output-id:string
        )
        @doc "Executes A Swap from <input-id> with <input-amount> to <output-id> without slippage"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage-bounds:object{SwapperUsageV4.Slippage}
                        (ref-SWPU::UDC_SpawnSlippageBounds swpair input-ids input-amounts output-id -1.0)
                    )
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPU::C_Swap 
                            patron executor swpair input-ids input-amounts output-id 
                            -1.0 stoa-pid slippage-bounds)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Succesfully swapped input(s) to {} {}" [(at 0 (at "output" ico)) output-id])
            )
        )
    )

)

;; --- tables for 04_TS01-C3.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_01/3_Talos/06_TS01-C4.pact ================
;; TS01-C4 — Talos Stage One Client Four (CODEX + PYTHIA dual-Apollo + Pyth ledger flush).
;; Deploy: load THIS file — TalosStageOne_ClientFourV8 + TS01-C4 module ship together.
;; Historical registry: 1_SOVEREIGN/STAGE_01/0_Interfaces/03_Talos.pact — EMPTY; the frozen-copy
;; convention was retired 2026-09-02 (StoicSyntax §7.10). ClientFour V1–V6 live in git only.
;; Prior live ClientFourV6 lived only in this file (superseded by V7 — patronless A_RevokeLink).
;; Prerequisite: PYTHIA module deployed (22_PYTHIA.pact ships PythiaV5 + PythiaLedgerV3).
;; REPL: REPL/Stage_01/[6.10]_PYTHIA.repl
;;
;; net: v7   ·   dev: v8   ;; bumped by the StoicSyntax refactor — deploy v8 then set net: v8
(interface TalosStageOne_ClientFourV10
    @doc "Talos Stage One Client Four V7 — patronless Cronoton A_RevokeLink (no IGNIS); C_RevokeLink still 1 IGNIS."

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables  ⟨cannot exist in an interface⟩
    ;;{G4}  capabilities
    ;;{G5}  functions

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    ;;{P2}  schemas
    ;;{P3}  tables  ⟨cannot exist in an interface⟩
    ;;{P4}  capabilities
    ;;{P5}  functions

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;{3.2}  schemas
    ;;{3.3}  tables  ⟨cannot exist in an interface⟩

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
    (defun CODEX|A_RegisterCodexIdentity:string
        (
            executor:string
            codex-id:string
            public-standard:string
            public-smart:string
            codex-guard:guard
            registered-by:string
        ))
    (defun CODEX|C_RotateCodexGuard:string (patron:string executor:string codex-id:string new-codex-guard:guard))
    (defun CODEX|C_RecordArweaveUpload:string (patron:string executor:string codex-id:string arweave-tx-id:string uploaded-bytes:integer))
    (defun CODEX|C_RegisterStoicTag:string (patron:string executor:string tag-name:string))
    (defun CODEX|C_ReleaseStoicTag:string (patron:string executor:string tag-name:string))
    ;;
    (defun PYTHIA|C_DeployApiKey:string
        (
            patron:string
            executor:string
            apollo-account:string
            public:string
        ))
    (defun PYTHIA|C_UpdateDualConsumerLane:string
        (
            patron:string
            executor:string
            dual-link-key:string
            new-name:string
        ))
    (defun PYTHIA|C_Link:string
        (
            executor:string
            standard-apollo:string
            smart-apollo:string
            consumer-lane:string
        ))
    (defun PYTHIA|A_Link:string (executor:string standard-apollo:string smart-apollo:string))
    (defun PYTHIA|C_RevokeLink:string
        (
            patron:string
            executor:string
            dual-link-key:string
        ))
    (defun PYTHIA|A_RevokeLink:string (executor:string dual-link-key:string))
    (defun PYTHIA|A_Flush:string
        (executor:string entries:[object{PythiaLedgerV4.PYTHIA|S|PythFlushEntry}]))
    ;;#17H fix: PYTHIA|A_UpdateDeployPrice/A_UpdateRenamePrice were never wired into any Talos
    ;;module - the core PYTHIA functions (GOV|PYTHIA_ADMIN-gated) existed but had no reachable
    ;;client path, permanently frozen at their hardcoded defaults for anyone, even the admin.
    (defun PYTHIA|A_UpdateDeployPrice:string (executor:string new-price:decimal))
    (defun PYTHIA|A_UpdateRenamePrice:string (executor:string new-price:decimal))

)
;;
(module TS01-C4 GOV
    @doc "TALOS Client Module for Stage 1 — CODEX + PYTHIA (Apollo keys + Pyth ledger flush)."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements TalosStageOne_ClientFourV10)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_TS01-C4                            (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|TS01-C1_ADMIN)))
    (defcap GOV|TS01-C1_ADMIN ()                        (enforce-guard GOV|MD_TS01-C4))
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
    (defcap P|TS ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (gap:bool (ref-DALOS::UR_GAP))
            )
            (enforce (not gap) "While Global Administrative Pause is online, no client Functions can be executed")
            (compose-capability (P|TALOS-SUMMONER))
        )
    )
    (defcap P|TALOS-SUMMONER ()
        @doc "Talos Summoner Capability"
        true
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
        (with-capability (GOV|TS01-C1_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|TS01-C1_ADMIN)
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
        (with-capability (GOV|TS01-C1_ADMIN)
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
        (with-capability (GOV|TS01-C1_ADMIN)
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
                (ref-P|CODEX:module{OuronetPolicyV2} CODEX)
                (ref-P|PYTHIA:module{OuronetPolicyV2} PYTHIA)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (ref-P|DALOS:module{OuronetPolicyV2} DALOS)
                (ref-P|TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|CODEX::P|A_AddIMP mg)
            (ref-P|PYTHIA::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|TS01-A::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;
    (defun CODEX|A_RegisterCodexIdentity:string
        ( executor:string
          codex-id:string
          public-standard:string
          public-smart:string
          codex-guard:guard
          registered-by:string )
        @doc "Mnemosyne operator registers a codex identity (CODEX|ADMIN on core module)."
        (with-capability (P|TS)
            (let 
                (
                    (ref-CODEX:module{CodexV5} CODEX)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                ;;THE GASLESS PATRON, RESOLVED LOCALLY. `GASLESS-PATRON` is a defconst in
                ;;01_TS01-A, not something every Talos module has -- writing the bare name here
                ;;made Pact read it as a MODULE reference and the whole file stopped loading
                ;;("Cannot find module: ouronet-ns.GASLESS-PATRON"). It is exactly what TS01-A's
                ;;URC_Gassless returns, so it is read from the same source rather than
                ;;re-declared: one definition, no chance of the two drifting.
                (ref-CODEX::A_RegisterCodexIdentity
                    (ref-DALOS::GOV|DALOS|SC_NAME) executor
                    codex-id public-standard public-smart codex-guard registered-by
                )
            )
        )
    )
    (defun PYTHIA|A_Link:string (executor:string standard-apollo:string smart-apollo:string)
        @doc "Cronoton activates dual link after off-chain Apollo proof (no fee)."
        (with-capability (P|TS)
            (let
                (
                    (ref-PYTHIA:module{PythiaV7} PYTHIA)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-PYTHIA::A_LinkDualApiKey (ref-DALOS::GOV|DALOS|SC_NAME) executor standard-apollo smart-apollo)
            )
        )
    )
    (defun PYTHIA|A_RevokeLink:string (executor:string dual-link-key:string)
        @doc "Cronoton revokes active dual link (no fee; patronless)."
        (with-capability (P|TS)
            (let
                (
                    (ref-PYTHIA:module{PythiaV7} PYTHIA)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-PYTHIA::A_RevokeDualLink (ref-DALOS::GOV|DALOS|SC_NAME) executor dual-link-key)
            )
        )
    )
    (defun PYTHIA|A_Flush:string
        (executor:string entries:[object{PythiaLedgerV4.PYTHIA|S|PythFlushEntry}])
        @doc "Khronoton batch Pyth ledger flush (order-independent day entries; no fee)."
        (with-capability (P|TS)
            (let
                (
                    (ref-LEDGER:module{PythiaLedgerV4} PYTHIA)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-LEDGER::A_Flush (ref-DALOS::GOV|DALOS|SC_NAME) executor entries)
            )
        )
    )
    (defun PYTHIA|A_UpdateDeployPrice:string (executor:string new-price:decimal)
        @doc "Updates the PYTHIA Codex/Apollo deploy price (no fee)."
        (with-capability (P|TS)
            (let
                (
                    (ref-PYTHIA:module{PythiaV7} PYTHIA)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-PYTHIA::A_UpdateDeployPrice (ref-DALOS::GOV|DALOS|SC_NAME) executor new-price)
            )
        )
    )
    (defun PYTHIA|A_UpdateRenamePrice:string (executor:string new-price:decimal)
        @doc "Updates the PYTHIA Codex/Apollo rename price (no fee)."
        (with-capability (P|TS)
            (let
                (
                    (ref-PYTHIA:module{PythiaV7} PYTHIA)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-PYTHIA::A_UpdateRenamePrice (ref-DALOS::GOV|DALOS|SC_NAME) executor new-price)
            )
        )
    )
    (defun CODEX|C_RotateCodexGuard:string (patron:string executor:string codex-id:string new-codex-guard:guard)
        @doc "Rotate codex-guard for <codex-id>."
        (with-capability (P|TS)
            (let 
                (
                    (ref-CODEX:module{CodexV5} CODEX)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (ref-CODEX::C_RotateCodexGuard patron executor codex-id new-codex-guard)
                (ref-IGNIS::XE_CollectIgnis patron (ref-CODEX::URCi_RotateCodexGuard patron))
                (format "Codex {} guard rotated" [codex-id])
            )
        )
    )
    (defun CODEX|C_RecordArweaveUpload:string (patron:string executor:string codex-id:string arweave-tx-id:string uploaded-bytes:integer)
        @doc "Append Arweave upload audit row for <codex-id>."
        (with-capability (P|TS)
            (let 
                (
                    (ref-CODEX:module{CodexV5} CODEX)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (ref-CODEX::C_RecordArweaveUpload patron executor codex-id arweave-tx-id uploaded-bytes)
                (ref-IGNIS::XE_CollectIgnis patron (ref-CODEX::URCi_RecordArweaveUpload patron))
                (format "Upload recorded: {} -> {}" [codex-id arweave-tx-id])
            )
        )
    )
    (defun CODEX|C_RegisterStoicTag:string (patron:string executor:string tag-name:string)
        @doc "Register StoicTag; STOA from patron Stoa, Elite discount from account-address (XB_CollectStoaDiscountedFrom trigger false)."
        (with-capability (P|TS)
            (let
                (
                    (ref-CODEX:module{CodexV5} CODEX)
                    (ref-IGNIS|V2:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (stoa-fee:decimal (ref-CODEX::URCi_RegisterStoicTag tag-name))
                )
                (ref-CODEX::C_RegisterStoicTag patron executor tag-name)
                (ref-IGNIS|V2::XB_CollectStoaDiscountedFrom patron executor stoa-fee false)
                (format "StoicTag §{} registered to account {}"
                    [tag-name (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun CODEX|C_ReleaseStoicTag:string (patron:string executor:string tag-name:string)
        @doc "Release StoicTag; collects UC_StoicTagStoaFee(tag-name) as IGNIS (1 per glyph) from patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-CODEX:module{CodexV5} CODEX)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (tag-fee:decimal (ref-CODEX::URCi_ReleaseStoicTag tag-name))
                )
                (ref-CODEX::C_ReleaseStoicTag patron executor tag-name)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        tag-fee
                        patron
                        (ref-IGNIS::URC_IsVirtualGasZero)
                        []
                    )
                )
                (format "StoicTag §{} released" [tag-name])
            )
        )
    )
    (defun PYTHIA|C_DeployApiKey:string
        ( patron:string
          executor:string
          apollo-account:string
          public:string )
        @doc "Deploy inert Apollo half (₱. or Π.); collects UC_DeployPrice native STOA (500 default)."
        (with-capability (P|TS)
            (let
                (
                    (ref-PYTHIA:module{PythiaV7} PYTHIA)
                    (ref-IGNIS|V2:module{IgnisCollectorV4} IGNIS)
                    (deploy-fee:decimal (ref-PYTHIA::URCi_DeployApiKey))
                    (fee-anchor:string (ref-PYTHIA::UC_FeeDiscountAnchor))
                    (kind:string
                        (if (ref-PYTHIA::UC_IsStandardApollo apollo-account) "Standard" "Smart"))
                )
                (ref-PYTHIA::C_DeployApolloPythiaApiKey patron executor apollo-account public)
                (ref-IGNIS|V2::XB_CollectStoaFull patron deploy-fee false)   ;;PYTHIA fees are NON-discountable (spec)
                (format "Pythia {} Apollo half {} registered (unlinked)" [kind apollo-account])
            )
        )
    )
    (defun PYTHIA|C_UpdateDualConsumerLane:string
        ( patron:string
          executor:string
          dual-link-key:string
          new-name:string )
        @doc "Rename Pythia dual-link consumer-lane; collects UC_RenamePrice native STOA."
        (with-capability (P|TS)
            (let
                (
                    (ref-PYTHIA:module{PythiaV7} PYTHIA)
                    (ref-IGNIS|V2:module{IgnisCollectorV4} IGNIS)
                    (rename-fee:decimal (ref-PYTHIA::URCi_UpdateDualConsumerLane))
                    (fee-anchor:string (ref-PYTHIA::UC_FeeDiscountAnchor))
                )
                (ref-PYTHIA::C_UpdateDualConsumerLane patron executor dual-link-key new-name)
                (ref-IGNIS|V2::XB_CollectStoaFull patron rename-fee false)   ;;PYTHIA fees are NON-discountable (spec)
                (format "Pythia dual link {} lane renamed to {}" [dual-link-key new-name])
            )
        )
    )
    (defun PYTHIA|C_Link:string
        ( executor:string
          standard-apollo:string
          smart-apollo:string
          consumer-lane:string )
        @doc "Both half-owners link deployed Standard+Smart halves into inactive dual row (no fee)."
        (with-capability (P|TS)
            (let
                (
                    (ref-PYTHIA:module{PythiaV7} PYTHIA)
                    (dlk:string (ref-PYTHIA::UC_DualLinkKey standard-apollo smart-apollo))
                )
                (ref-PYTHIA::C_LinkDualApiKey executor standard-apollo smart-apollo consumer-lane)
                (format "Pythia dual link {} created for lane {} (inactive)" [dlk consumer-lane])
            )
        )
    )
    (defun PYTHIA|C_RevokeLink:string
        ( patron:string
          executor:string
          dual-link-key:string )
        @doc "Both half-owners revoke active dual link; collects UC_RevokeIgnisFee IGNIS from patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-PYTHIA:module{PythiaV7} PYTHIA)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (revoke-fee:decimal (ref-PYTHIA::URCi_RevokeLink))
                )
                (ref-PYTHIA::C_RevokeDualLink patron executor dual-link-key)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        revoke-fee
                        patron
                        (ref-IGNIS::URC_IsVirtualGasZero)
                        []
                    )
                )
                (format "Pythia dual link {} revoked by owner" [dual-link-key])
            )
        )
    )

)

;; --- tables for 06_TS01-C4.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_01/3_Talos/05_TS01-P.pact =================
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_01/0_Interfaces/03_Talos.pact
;; NO FROZEN PREDECESSOR HERE. Audit fix #25 (M14/#39M) archived ClientPactsV2 in this
;; file; commit 6833a21 (2026-09-02) deleted it under StoicSyntax-Prefixes §7.10, which
;; retired the frozen-copy convention in favour of git history. The comment that claimed the
;; archive was 'frozen here' outlived the archive by two weeks — documentation that survives
;; what it describes is indistinguishable from correct, from the outside. See DEFECT-LEDGER §8.6.
(interface TalosStageOne_ClientPactsV6
    @doc "Exposes Ouronet Stage One Client Multistep Functions \
        \ Currently including functions from SWP Module. \
        \ V3: pooled issue caps use SwapperV4.PoolTokens (interface bump per versioning rule)."

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables  ⟨cannot exist in an interface⟩
    ;;{G4}  capabilities
    ;;{G5}  functions

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    ;;{P2}  schemas
    ;;{P3}  tables  ⟨cannot exist in an interface⟩
    ;;{P4}  capabilities
    ;;{P5}  functions

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;{3.2}  schemas
    ;;{3.3}  tables  ⟨cannot exist in an interface⟩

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
    ;;Issue
    (defun SWP|C_IssueStablePool (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool))
    (defun SWP|C_IssueWeightedPool (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool))
    (defun SWP|C_IssueStandardPool (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool))
    ;;
    (defun SWP|C_AddStandardLiquidity (patron:string executor:string swpair:string input-amounts:[decimal]))
    (defun SWP|C_AddIcedLiquidity (patron:string executor:string swpair:string input-amounts:[decimal]))
    (defun SWP|C_AddGlacialLiquidity (patron:string executor:string swpair:string input-amounts:[decimal]))
    (defun SWP|C_AddFrozenLiquidity (patron:string executor:string swpair:string frozen-dptf:string input-amount:decimal))
    (defun SWP|C_AddSleepingLiquidity (patron:string executor:string swpair:string sleeping-dpof:string nonce:integer))

)
;;
(module TS01-CP GOV
    @doc "TALOS Administrator and Client Module for Stage 1"

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements TalosStageOne_ClientPactsV6)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_TS01-CP                            (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|TS01-CP_ADMIN)))
    (defcap GOV|TS01-CP_ADMIN ()                        (enforce-guard GOV|MD_TS01-CP))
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
    (defcap P|TS ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (gap:bool (ref-DALOS::UR_GAP))
            )
            (enforce (not gap) "While Global Administrative Pause is online, no client Functions can be executed")
            (compose-capability (P|TALOS-SUMMONER))
        )
    )
    (defcap P|TALOS-SUMMONER ()
        @doc "Talos Summoner Capability"
        true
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
        (with-capability (GOV|TS01-CP_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|TS01-CP_ADMIN)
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
        (with-capability (GOV|TS01-CP_ADMIN)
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
        (with-capability (GOV|TS01-CP_ADMIN)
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
                (ref-P|MTX-SWP:module{OuronetPolicyV2} MTX-SWP)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|MTX-SWP::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    ;;
    (defcap SECURE ()
        true
    )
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
    ;;  [SWP PactStarters]
    (defun SWP|C_IssueStablePool (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool)
        @doc "Similar outcome to <ref-TS01-C2::SWP|C_IssueStable>, but over 3 <steps> (0|1|2) via <defpact> \
            \ Calling this function runs the Step 0 of 2. To finalize SWPair creation, Steps 1 and 2 must also be executed \
            \ \
            \ Step 0: Data Validation, makes sure the input data is correct for SWPair Creation \
            \ Step 1: Collects IGNIS, STOA, and fuels LiquidStaking Index with collected STOA \
            \ Step 2: Executes the actual Pool Creation, Issuing the LP Token, Creating the SWPair, minting the LP Token Supply \
            \   transfering it to its creator, and saves all other relevant data when a Pool Creation takes place"
        (with-capability (P|TS)
            (let
                (
                    (ref-MTX-SWP:module{SwapperMtxV6} MTX-SWP)
                )
                (ref-MTX-SWP::C_IssueStablePool patron executor pool-tokens fee-lp amp p)
            )
        )
    )
    (defun SWP|C_IssueWeightedPool (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool)
        @doc "Similar to <SWP|C_IssueStableMultiStep>, but issues a W (Weighted) Pool"
        (with-capability (P|TS)
            (let
                (
                    (ref-MTX-SWP:module{SwapperMtxV6} MTX-SWP)
                )
                (ref-MTX-SWP::C_IssueWeightedPool patron executor pool-tokens fee-lp weights p)
            )
        )
    )
    (defun SWP|C_IssueStandardPool (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool)
        @doc "Similar to <SWP|C_IssueStableMultiStep>, but issues a P (Standard) Pool"
        (with-capability (P|TS)
            (let
                (
                    (ref-MTX-SWP:module{SwapperMtxV6} MTX-SWP)
                )
                (ref-MTX-SWP::C_IssueStandardPool patron executor pool-tokens fee-lp p)
            )
        )
    )
    ;;
    (defun SWP|C_AddStandardLiquidity
        (patron:string executor:string swpair:string input-amounts:[decimal])
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ref-MTX-SWP:module{SwapperMtxV6} MTX-SWP)
                )
                (ref-MTX-SWP::C_AddStandardLiquidity 
                    patron executor swpair input-amounts stoa-pid
                )
            )
        )
    )
    (defun SWP|C_AddIcedLiquidity
        (patron:string executor:string swpair:string input-amounts:[decimal])
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ref-MTX-SWP:module{SwapperMtxV6} MTX-SWP)
                )
                (ref-MTX-SWP::C_AddIcedLiquidity 
                    patron executor swpair input-amounts stoa-pid
                )
            )
        )
    )
    (defun SWP|C_AddGlacialLiquidity
        (patron:string executor:string swpair:string input-amounts:[decimal])
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ref-MTX-SWP:module{SwapperMtxV6} MTX-SWP)
                )
                (ref-MTX-SWP::C_AddGlacialLiquidity 
                    patron executor swpair input-amounts stoa-pid
                )
            )
        )
    )
    (defun SWP|C_AddFrozenLiquidity
        (patron:string executor:string swpair:string frozen-dptf:string input-amount:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ref-MTX-SWP:module{SwapperMtxV6} MTX-SWP)
                )
                (ref-MTX-SWP::C_AddFrozenLiquidity
                    patron executor swpair frozen-dptf input-amount stoa-pid
                )
            )
        )
    )
    (defun SWP|C_AddSleepingLiquidity
        (patron:string executor:string swpair:string sleeping-dpof:string nonce:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ref-MTX-SWP:module{SwapperMtxV6} MTX-SWP)
                )
                (ref-MTX-SWP::C_AddSleepingLiquidity
                    patron executor swpair sleeping-dpof nonce stoa-pid
                )
            )
        )
    )

)

;; --- tables for 05_TS01-P.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_01/Z_Reads/01_INFO-ZERO.pact ==============
;; Deploy: load THIS file — module ships alone.
;; ============================================================================
;;  OBSOLETE TOMBSTONE — INFO-ZERO
;; ============================================================================
;;  This module has been made OBSOLETE and retained only as a documented,
;;  deployable placeholder (it may already hold a deploy slot / namespace name).
;;  It defines NO client-facing functions and implements NO interfaces.
;;
;;  HISTORY — why it is empty:
;;   - Phase 1.1 (URCi reposition, 2026-08-30): the shared OI|* cost/format
;;     vocabulary that once lived here (OI|UC_ShortAccount, OI|UDC_ClientInfo,
;;     OI|UDC_*IgnisCosts / *StoaCosts, OI|UC_IfpFromOutputCumulator, …) was
;;     RELOCATED into the IGNIS module (02_IGNIS.pact) — the pre-Talos cost hub,
;;     so Talos + every cost module + the Z_Reads presentation layer can reach it.
;;     Callers now bind `module{OuronetInfoV4} IGNIS`.
;;   - Phase 1.2 (INFO consolidation): the 9 DALOS client-op previews that then
;;     lived here (DALOS-INFO|URC_ControlSmartAccount / DeploySmartAccount /
;;     DeployStandardAccount / RotateGovernor / RotateGuard / RotateStoa /
;;     RotateSovereign / UpdateEliteAccount / UpdateEliteAccountSquared) were
;;     RELOCATED into INFO-ONE (Z_Reads/02_INFO-ONE+.pact, InfoOneV2) — the single
;;     Stage-1 INFO module. The `DalosInfoV1` interface was retired with them.
;;
;;  => Nothing references INFO-ZERO. Do not add functions here; new INFO wrappers
;;     go in INFO-ONE (Stage 1) or INFO-TWO (Stage 2), each wrapping its URCi_ reader.
;; ============================================================================
(module INFO-ZERO GOV
    @doc "OBSOLETE TOMBSTONE. Empty by design — OI|* moved to IGNIS (Phase 1.1); DALOS-INFO \
        \ previews moved to INFO-ONE (Phase 1.2). Retained only as a documented deploy-slot \
        \ placeholder; defines no functions and implements no interfaces."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_INFO-ZERO                          (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (enforce-guard GOV|MD_INFO-ZERO))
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

)

