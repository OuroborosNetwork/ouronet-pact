;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 1 of 2   ·   ouronet-ns   ·   CHAIN 0 ONLY
;; This is STEP 1 of 2 in the full sequence (see Deploy/MANIFEST.md).
;; NOTHING precedes it.
;; 2 source file(s), 155,018 gas measured in the REPL gas model, 130,738 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_01/2_Core/12_LIQUID.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/02_DEMIPAD/00_Demipad.pact
;;
;; TOTAL: 0 interface(s), 2 module(s), 6 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/12_LIQUID.pact
;;      module     LIQUID
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/02_DEMIPAD/00_Demipad.pact
;;      module     DEMIPAD
;;      table      P|T
;;      table      P|MT
;;      table      DEMIPAD|T|Ledger
;;      table      DEMIPAD|T|Properties
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_01/2_Core/12_LIQUID.pact ==================
;(namespace "n_9d612bcfe2320d6ecbbaa99b47aab60138a2adea")
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_01/0_Interfaces/02_Core.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; StoaLiquidStakingV5: already deployed and unchanged -- see LIVE_INTERFACES

;;
(module LIQUID GOV
    @doc "LIQUID — the Stoa liquid-staking core, implementing StoaLiquidStakingV2. It wraps \
        \ and unwraps native STOA into liquid-staking tokens and their URSTOA counterparts \
        \ (C_WrapStoa/C_UnwrapStoa and C_WrapUrStoa/C_UnwrapUrStoa, with matching URCi cost \
        \ readers), gated by a liquid-staking-live check, plus an A_MigrateLiquidFunds admin \
        \ migration path."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements StoaLiquidStakingV5)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_LIQUID                             (keyset-ref-guard (GOV|Demiurgoi)))
    (defconst GOV|SC_LIQUID                             (keyset-ref-guard LIQUID|SC_KEY))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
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
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (target-balance:decimal (ref-coin::get-balance migration-target-stoa-account))
                (gap:bool (ref-DALOS::UR_GAP))
            )
            ;;WORDING CORRECTED 2026-09-12 (owner-authorised message-repair class): this said
            ;;"offline" while enforcing `gap`, i.e. the exact opposite of its own condition. Five
            ;;sites elsewhere -- TS01-C2:197, C3:158, C4:145, TS01-P:111, TS02-CPAD:110 -- use
            ;;"online" to mean the pause is ON, which is the convention followed here. The same line
            ;;also wrapped its message in a one-argument `(format …)`, so the sentence never reached
            ;;a caller at all; that is fixed too, and pinned by modules/LIQUID.repl <<LQD-03pre>>.
            (enforce gap "Migration can only be executed when Global Administrative Pause is online")
            (enforce (= target-balance 0.0) "Migration can only be executed to an empty stoa account")
            (compose-capability (LIQUID|NATIVE-AUTOMATIC))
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
    (defun GOV|LiquidKey ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|LiquidKey)
        )
    )
    (defun GOV|LIQUID|SC_NAME ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|LIQUID|SC_NAME)
        )
    )
    (defun GOV|LIQUID|SC_STOA-NAME () (create-principal (GOV|LIQUID|GUARD)))
    (defun GOV|LIQUID|GUARD ()                          (create-capability-guard (LIQUID|NATIVE-AUTOMATIC)))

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
    (defcap P|LQD|CALLER ()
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
        (with-capability (GOV|LIQUID_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|LIQUID_ADMIN)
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
        (with-capability (GOV|LIQUID_ADMIN)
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
                ;(ref-P|DPOF:module{OuronetPolicyV2} DPOF)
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
            ;(ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|ATS::P|A_AddIMP mg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            (ref-P|VST::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )
    (defun P|A_DefineUnity ()
        @doc "Registers THIS module as a trusted inter-module caller of UNITY. \
            \ \
            \ WHAT IT UNLOCKS: both halves of the Unity wrap. `XE_WrapDeposit` and \
            \ `XE_UnwrapWithdraw` are IMC-gated and satisfied from the CALL STACK, so without \
            \ this row every wrap and every unwrap aborts with \"None of the guards passed\". \
            \ \
            \ SEPARATE FROM `P|A_Define` AND SIGNED BY A STOA MASTER, like TFT's and AQP-SCORE's \
            \ twins: UNITY gates `P|A_AddIMP` on `GOV|STOA_MASTERS`, which Ouronet does not \
            \ hold, and folding it in would put a STOA signing requirement on every policy \
            \ definition in every deploy and every fixture."
        (let
            (
                (ref-P|UNITY:module{stoa-ns.StoaPolicyV1} stoa-ns.UNITY)
                (mg:guard (create-capability-guard (P|LQD|CALLER)))
            )
            (ref-P|UNITY::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;
    (defconst LIQUID|SC_KEY                             (GOV|LiquidKey))
    (defconst LIQUID|SC_NAME                            (GOV|LIQUID|SC_NAME))
    (defconst LIQUID|SC_STOA-NAME                       (GOV|LIQUID|SC_STOA-NAME))
    (defconst BAR                                       (CT_Bar))
    (defconst LIQUID|INFO                               (CT_Info))
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    (defcap LIQUID|GOV ()
        @doc "Governor Capability for the Liquid Smart DALOS Account"
        true
    )
    (defcap LIQUID|NATIVE-AUTOMATIC ()
        @doc "Autonomic management of <kadena-konto> of LIQUID Smart Account"
        true
    )
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    (defcap LIQUID|C>WRAP (account:string)
        @doc "Capability needed to wrap STOA to Ouronet Wrapped Stoa"
        @event
        (compose-capability (LIQUID|C>X_WRAPPER account))
    )
    (defcap LIQUID|C>UNWRAP (account:string)
        @doc "Capability needed to unwrap STOA to Ouronet Wrapped Stoa"
        @event
        (compose-capability (LIQUID|CONVERTER))
        (compose-capability (LIQUID|NATIVE-AUTOMATIC))
    )
    (defcap LIQUID|C>UNITY-WRAP (account:string)
        @doc "Capability needed to wrap native UNITY into its Ouronet DPTF."
        @event
        (compose-capability (LIQUID|C>X_WRAPPER account))
    )
    (defcap LIQUID|C>UNITY-UNWRAP (account:string)
        @doc "Capability needed to unwrap the Unity DPTF back to native UNITY."
        @event
        (compose-capability (LIQUID|CONVERTER))
        (compose-capability (LIQUID|NATIVE-AUTOMATIC))
    )
    (defcap LIQUID|C>UR-WRAP (account:string)
        @doc "Capability needed to wrap URSTOA to Ouronet Wrapped UrStoa"
        @event
        (compose-capability (LIQUID|C>X_WRAPPER account))
    )
    (defcap LIQUID|C>UR-UNWRAP (account:string)
        @doc "Capability needed to unwrap URSTOA to Ouronet Wrapped UrStoa"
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
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership account)
            (compose-capability (LIQUID|CONVERTER))
        )
    )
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
    (defun CT_Info ()                                   (at 0 ["LiquidInformation"]))
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    (defun UR_IzOuronetAccountRegisteredForUrstoaHoldings:bool (ouronet-account:string)
        (let
            (
                (ref-ur-coin:module{stoa-ns.ur-stoic-fungible-v1} coin)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (stoa-patron:string (ref-DALOS::UR_AccountStoa ouronet-account))
                (trial (try false (ref-ur-coin::UR_UR|Details stoa-patron)))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun URCi_UnwrapStoa:object{IgnisCollectorV4.OutputCumulator}
        (unwrapper:string amount:decimal)
        @doc "Cost preview for C_UnwrapStoa: unwrapper->LIQUID wrapped-STOA transfer + burn, \
            \ re-derived purely (the STOA fuel payout is a separate side effect)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
        @doc "Cost preview for C_WrapStoa: mint wrapped-STOA on LIQUID + LIQUID->wrapper \
            \ transfer, re-derived purely (the STOA fuel intake is a separate side effect)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
        @doc "Cost preview for `C_WrapUnity`: mint the Unity DPTF on LIQUID + LIQUID->wrapper \
            \ transfer, re-derived purely. Same two legs as `URCi_WrapStoa`, on `UR_UnityID`. \
            \ \
            \ THE NATIVE DEPOSIT IS NOT PRICED HERE, and that is not an omission. `C_WrapUnity` \
            \ ends on `UNITY::XE_WrapDeposit`, which moves native Unity on the STOA side -- it \
            \ costs no IGNIS and contributes no leg, exactly as the STOA fuel intake does not \
            \ appear in `URCi_WrapStoa`. A preview that invented a leg for it would quote a \
            \ price the collector never charges. \
            \ \
            \ WRAPPING IS UNTAXED ON BOTH HALVES, so there is no volumetric fee to add. The \
            \ deposit goes through `XE_WrapDeposit` rather than `transfer` precisely because \
            \ `transfer` would route through `XI_UnitySpend` and take one -- which would break \
            \ the peg, not merely change the price."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
        @doc "Cost preview for `C_UnwrapUnity`: unwrapper->LIQUID Unity-DPTF transfer + burn, \
            \ re-derived purely. Same two legs as `URCi_UnwrapStoa`, on `UR_UnityID`. \
            \ \
            \ THE RELEASE IS NOT PRICED HERE: `C_UnwrapUnity` ends on \
            \ `UNITY::XE_UnwrapWithdraw`, a STOA-side movement that costs no IGNIS -- the same \
            \ reason `URCi_UnwrapStoa` omits the STOA fuel payout. \
            \ \
            \ THE TRANSFER LEG IS PRICED AT ITS FULL AMOUNT even though this token carries a \
            \ VOLUMETRIC fee, because the fee is paid in Unity and not in IGNIS. `URCi_Transfer` \
            \ quotes the IGNIS cost of moving <amount>; what the holder additionally loses to \
            \ the volumetric fee is a property of the token, is readable from \
            \ `DPTF::UR_FeePromile`, and is not a cumulator leg. Folding it in here would mix \
            \ two currencies in one figure."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
        @doc "Cost preview for C_UnwrapUrStoa: unwrapper->LIQUID Ur-STOA transfer + burn, \
            \ re-derived purely (the Ur-STOA transmit payout is a separate side effect)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
        @doc "Cost preview for C_WrapUrStoa: mint Ur-STOA on LIQUID + LIQUID->wrapper transfer, \
            \ re-derived purely (the Ur-STOA intake is a separate side effect)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
    ;;{5.4}  Validate [UEV/CAP]
    (defun UEV_IzLiquidStakingLive ()
        @doc "Enforces Liquid Staking is live with an existing Autostake Pair"
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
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
        @doc "Enforces amount to coin (Stoa) Precision, which uses 12 decimal"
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
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    (defun A_MigrateLiquidFunds:decimal (patron:string executor:string migration-target-stoa-account:string)
        @doc "ATTRIBUTION (patron/executor canon 2.2, 2026-09-21). The AUTHORITY here is the admin \
            \ key, composed by GOV|MIGRATE via GOV|LIQUID_ADMIN; the executor is the ACTOR among \
            \ the keyholders and is proven by CAP_EnforceAccountOwnership, exactly as in the \
            \ already-swept twin DALOS::A_MigrateLiquidFunds. Authority and attribution are \
            \ orthogonal -- neither substitutes for the other."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (GOV|MIGRATE migration-target-stoa-account)
            (let
                (
                    (ref-coin:module{stoa-ns.fungible-v1} coin)    
                    ;;XB_MoveDalosFuel lives in IGNIS, not DALOS — it was called through the
                    ;;DALOS ref, which DOES NOT have that member, so this admin migration path
                    ;;died on every call (modref members resolve at runtime, so it still loaded).
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (lq-stoa:string LIQUID|SC_STOA-NAME)
                    (present-stoa-balance:decimal (ref-coin::get-balance lq-stoa))
                )
                ;;NO install-capability: XB_MoveDalosFuel moves through coin's UNMANAGED
                ;;mover now, so there is no managed cap to install -- and a STALE install is not
                ;;harmless. Measured 2026-11-26: installing an unsigned managed capability THROWS
                ;;when the signer is unscoped, which is the exact case this change exists to
                ;;enable. modules/stoa/native-movers.md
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
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
                    ;;NO install-capability AND NO CAPABILITY IN THE CLIENT, since 2026-11-26.
                    ;;This was `;;(install-capability (ref-coin::TRANSFER ...))` over the comment
                    ;;"Capability is added instead in the JavaCode" -- both now obsolete:
                    ;;XB_MoveDalosFuel moves through coin's UNMANAGED mover, so there is no
                    ;;amount to install or to sign. See its note in 02_IGNIS.pact.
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
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
                    ;;The direction that debits the USER: their signature still has to satisfy
                    ;;their own guard, which is unchanged. What it no longer has to carry is
                    ;;`coin.TRANSFER` scoped to an exact amount.
                    (ref-IGNIS::XB_MoveDalosFuel stoa-patron lq-stoa amount)
                    output
                )
            )
        )
    )
    (defun C_WrapUnity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string amount:decimal)
        @doc "Wrap <amount> of NATIVE Unity into the Unity DPTF. The same shape as \
            \ `C_WrapStoa`, with two forced substitutions and no third. \
            \ \
            \ 1. THE TOKEN. `UR_WrappedStoaID` becomes `UR_UnityID`. \
            \ 2. THE NATIVE MOVER. `IGNIS::XB_MoveDalosFuel` is hardwired to `coin`, and in \
            \    any case an ordinary transfer is the WRONG instrument here: UNITY's \
            \    `transfer` applies the VOLUMETRIC FEE, so the backing would arrive short by \
            \    exactly the fee while the mint above is for the full amount. The peg would \
            \    break on the first wrap. `XE_WrapDeposit` is the untaxed equivalent, and it \
            \    still enforces the DEPOSITOR's own guard -- this module cannot wrap somebody \
            \    else's Unity."
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
                    ;;`XE_WrapDeposit`, NOT a plain transfer. UNITY's `transfer` routes
                    ;;through `XI_UnitySpend` and applies the VOLUMETRIC FEE, so the backing
                    ;;would arrive short by exactly the fee while the mint above is for the
                    ;;full amount -- the peg would break on the first wrap. Wrapping is one
                    ;;holder swapping a representation of their own Unity, not a transfer
                    ;;between parties, so it is untaxed on both halves.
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
        @doc "Unwrap <amount> of the Unity DPTF back to NATIVE Unity. The same shape as \
            \ `C_UnwrapStoa`, with one substitution that is not cosmetic. \
            \ \
            \ THE RELEASE IS AN ENTRYPOINT ON UNITY, not a transfer made here. `C_UnwrapStoa` \
            \ moves native STOA out of LIQUID's own `c:` account, which LIQUID can do because \
            \ it holds `LIQUID|NATIVE-AUTOMATIC`. The Unity backing is held by UNITY instead, \
            \ so the release goes through `XE_UnwrapWithdraw`. \
            \ \
            \ WHY THE BACKING IS NOT IN LIQUID'S ACCOUNT, when the shared `c:` principal exists \
            \ and already backs WSTOA and UrStoa: because of the FEE, not the wrap. A wrapped \
            \ Unity transfer burns its volumetric fee and the matching native Unity must reach \
            \ the Vesta Vault in the SAME transaction. That settlement runs in `TFT`, module \
            \ 09, and this module is 12. TFT cannot acquire `LIQUID|NATIVE-AUTOMATIC`, cannot \
            \ call into here, and cannot be reordered past this module's dependencies. \
            \ \
            \ THE BURN AND THE RELEASE ARE ONE TRANSACTION. Between them the peg reads \
            \ over-collateralised, which is harmless in itself and indistinguishable from a \
            \ real fault to anything auditing it."
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
                    ;;THE GUARD COMES FROM THE LEDGER, not from the caller. `details` is on
                    ;;`fungible-v1`, so this reads the redeemer's OWN existing guard rather
                    ;;than letting a caller nominate one -- a supplied guard would let the
                    ;;wrapper redirect someone else's redemption.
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
        @doc "Executor is the Ouronet Account doing the Unwrapping (renamed from `unwrapper`, \
            \ patron/executor canon 2.2, 2026-09-21). \
            \ Its attached Stoa address k:xxx must be registered in the UrStoa Account Table for this to work. \
            \ If its not registered there yet, the UI constructs a bespoke tx that creates the \
            \ account with the real signer's own (read-keyset \"ks\") immediately before this \
            \ call, the same pattern already used for native Stoa unwrap - there is no \
            \ standalone Pact function for this (see #13H, ROUND-02-FIXES.md)."
        (P|UEV_IMC)
        (let
            (
                (ref-ur-coin:module{stoa-ns.ur-stoic-fungible-v1} coin)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
                    ;;NO install-capability AND NO CAPABILITY IN THE CLIENT, since 2026-11-26.
                    ;;C_UR|Transmit is coin's UNMANAGED mover: nothing to install, nothing to
                    ;;sign. Same pair as C_UnwrapStoa above. See its note in 02_IGNIS.pact.
                    (ref-ur-coin::C_UR|Transmit lq-stoa stoa-patron amount)
                    output
                )
            )
        )
    )
    (defun C_WrapUrStoa:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string amount:decimal)
        @doc "Executor is the Ouronet Account doing the Wrapping (renamed from `wrapper`, \
            \ patron/executor canon 2.2, 2026-09-21). \
            \ Its attached Stoa address k:xxx must be registered in the UrStoa Account Table for this to work. \
            \ If its not registered there yet, the UI constructs a bespoke tx that creates the \
            \ account with the real signer's own (read-keyset \"ks\") immediately before this \
            \ call, the same pattern already used for native Stoa unwrap - there is no \
            \ standalone Pact function for this (see #13H, ROUND-02-FIXES.md)."
        (P|UEV_IMC)
        (let
            (
                (ref-ur-coin:module{stoa-ns.ur-stoic-fungible-v1} coin)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
                    ;;C_UR|Transmit, not C_UR|Transfer, 2026-11-26 -- the two urStoa halves were
                    ;;asymmetric and nothing recorded why. C_UnwrapUrStoa has always used the
                    ;;unmanaged mover; this one made the IN direction need a managed capability
                    ;;installed with an exact amount. Same X_UR|TRANSFER, same sender guard.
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

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/02_DEMIPAD/00_Demipad.pact ======
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; DemiourgosLaunchpadV3: already deployed and unchanged -- see LIVE_INTERFACES

(module DEMIPAD GOV
    @doc "Demiourgos Launchpad, is a permissioned Launchpad operated by Demiourgos.Holdings  \
        \ allowing the Company to sell Assets (DPTFs, DPMFs, DPSFs and DPNFs) \
        \ \
        \ HOW IT WORKS: \
        \ The Launchpad Admin registers an Asset for Sale, this Asset is then Permanently registered to the Launchpad \
        \ Sale is executed via Functions, in Modules created by Demiourgos Holdings, specific to each Asset \
        \ \
        \ For Sale, both Native STOA and WSTOA are accepted, but also SSTOA or OURO \
        \ \
        \ From the incoming funds, The Launchpad Retains a Royalty Fee. This starts at 15%. \
        \ The Royalty Decreases going as low as 0.3% the more an asset sales for. \
        \ One THIRD of Royalty goes to the Enviroment as Native STOA (Unwrap would be executed if WSTOA Input is used): \
        \       = 10% to Ouronet Gas Station \
        \       = 20% to Demiourgos.Holdings Treasury \
        \       = 30$ to Launchpad Maintanance \
        \       = 40% to Liquid Staking \
        \ TWO THIRDS is injected to Coding Division Pot (half to Coding Division Collection, half to Shareholders Collection) \
        \       when acquisitions pool are coming Live \
        \       Until then, it will be retained in the Pool as Resident WSTOA, SSTOA or OURO \
        \ \
        \ If Assets are Sold for SSTOA or OURO, then a third of the Royalty Fee, must be supplied as Native Stoa to satisfy the Enviroment \
        \ \
        \ Remaining Tokens (after Royalty deduction) can be withdrawn by Asset Owner or Creator (for SFTs and NFTs), or Launchpad Admin \
        \ \
        \ Launchpad Admin can update <open-for-business>, <price> and <retrieval> for each registered Asset \
        \ \
        \ <open-for-business>   = Determines if the Asset is on sale and if it can be bought by those that want to acquire it \
        \ <price> object        = Holds information regarding the Sale Price. This is then used by the Individual Asset Modules in the Sale Function \
        \ <retrieval> parameter = Defines if Asset Owners or Creators can withdraw their Assets from the Launchpad (default false) \
        \                       If set to <false> the only way to retrieve Assets is to execute a buy(sale). \
        \ \
        \ Each Asset has its own Sale Module, that defines the logic of the Buy Functions, allowing for individual custom logic to be implemented for each Sale \
        \ Which is the reason this is a permissioned Launchpad, as each Sale can have its own specific logic regarding Asset Acquisition \
        \ \
        \ \
        \ \
        \ Permissioned Launchpad, means its part of the Core Modules from Stage 2 \
        \ A permissionless Launchpad, in the form of the IGNIS Market Place will be launched after the Acquisition Pools Deployment"

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements DemiourgosLaunchpadV3)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DEMIPAD                            (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|DEMIPAD_ADMIN)))
    (defcap GOV|DEMIPAD_ADMIN ()                        (enforce-guard GOV|MD_DEMIPAD))
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|LaunchpadKey ()                          (+ (CT_Namespace) ".dh_sc_mb-keyset"))
    ;;(defun GOV|LaunchpadKey ()              (+ (CT_Namespace) ".dh_sc_demipad-keyset"))
    ;;
    ;; [SC-Names]
    (defun GOV|DEMIPAD|SC_NAME ()                       (at 0 ["Σ.Îäć$ЬчýφVεÎÿůпΨÖůηüηŞйnюŽXΣşpЩß5ςĂκ£RäbE₳èËłŹŘYшÆgлoюýRαѺÑÏρζt∇ŹÏýжIŒațэVÞÛщŹЭδźvëȘĂтPЖÃÇЭiërđÈÝДÖšжzČđзUĚĂsкιnãñOÔIKпŞΛI₳zÄû$ρśθ6ΨЬпYпĞHöÝйÏюşí2ćщÞΔΔŻTж€₿ŞhTțŽ"]))
    ;;
    ;; [PBLs]
    (defun GOV|DEMIPAD|PBL ()                           (at 0 ["9F.gGCkuc2wMAnFAjuFphikftLdl6qFqBD4yfeMEe9u65yMqf4r340Jd6dphh1d7E1cE20btMwl4HJ2cBEMvp209GA1eD4syB96hu4nmpFbB7dKnJEMz4p8fGLcmhvrBCfDmM0axnGin8qedl5vDtwbgL3l1aK5BsmjkEEJartqCH8qG8ialtjxwCcIMf50t2lkeww6Dct5LlmmLG25FmfpcgnwMMnkJl4Gfn9gwoA6vm0jKebjhodeJLjxnh9L11ss8f26866dqv1tEphxFFqutGetH4Itj3rHkrcrGsnlqpf4gfJp94b0gBwIBe4vCj6ha8jm6kd3f8B6pEaJtkJ3fbs6rCcGibltz1BAMn0vvKME5ddFyGBnzssk1s2s0vFzwxs6vjC61Ma2l1xDxqdg1thAk2u01hDiGndLhzK73HAfgtk7bxscn0qKhymG6JAqnEFt282pyHAq5nIthK9bA8nH76x7FEpLz4eK9tLIBsyjb8M5DxaeEei6pEnLxFCAg7ulacgtjjpjMiAaqhpmM1jEHqjt4G85q4L33zrME7whgIkIpIgwnF2qKd4"]))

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
    (defcap P|DEMIPAD|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DEMIPAD|CALLER))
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
        (with-capability (GOV|DEMIPAD_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DEMIPAD_ADMIN)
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
        (with-capability (GOV|DEMIPAD_ADMIN)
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

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;
    (defconst DEMIPAD|SC_KEY                            (GOV|LaunchpadKey))
    (defconst DEMIPAD|SC_NAME                           (GOV|DEMIPAD|SC_NAME))
    (defconst MB|SC_STOA-NAME                           "k:xxx")
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst TF                                        [true true])
    (defconst OF                                        [true false])
    (defconst SF                                        [false true])
    (defconst NF                                        [false false])
    ;;
    (defconst PP                                        "Launchpad-Properties")
    ;;{3.2}  schemas
    ;;{3.3}  tables
    ;;
    (deftable DEMIPAD|T|Properties:{DemiourgosLaunchpadV3.DEMIPAD|Properties})
    (deftable DEMIPAD|T|Ledger:{DemiourgosLaunchpadV3.DEMIPAD|Holdings})

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    (defcap DEMIPAD|GOV ()
        @doc "Governor Capability for the DEMIPAD Smart DALOS Account"
        true
    )
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;
    ;;#2H: the retrieval lock the launchpad advertises to buyers. A non-admin Owner/Creator may pull
    ;;    deposited assets back out ONLY when retrieval is enabled; the Launchpad admin may always
    ;;    retrieve. FUEL (deposit) is never gated — only RETRIEVE composes this. (Option A: admin override.)
    (defcap DEMIPAD|C>RETRIEVAL-GATE (asset-id:string)
        (enforce-one
            (format "Asset {} retrieval is LOCKED (retrieval=false) — only the Launchpad admin may retrieve until a sale or an admin re-enable" [asset-id])
            [
                (enforce-guard GOV|MD_DEMIPAD)
                (enforce (UR_Retrieval asset-id) "retrieval disabled")
            ]
        )
    )
    ;;{C3}  Composed
    (defcap DEMIPAD|C>REGISTER (asset-id:string fungibility:[bool])
        @event
        (compose-capability (DEMIPAD|C>SECURE-ADMIN))
        (UEV_Fungibility fungibility)
    )
    (defcap DEMIPAD|C>SECURE-ADMIN ()
        (compose-capability (GOV|DEMIPAD_ADMIN))
        (compose-capability (SECURE))
    )
    ;;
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
    ;;
    ;;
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
    ;;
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
    ;;
    (defcap DEMIPAD|C>REGISTERED-ACCESS-BY-TYPE (asset-id:string fungibility:[bool])
        (compose-capability (DEMIPAD|C>REGISTERED-ACCESS asset-id))
        (UEV_AssetFungibility asset-id fungibility)
    )
    ;;
    (defcap DEMIPAD|C>REGISTERED-ACCESS (asset-id:string)
        @doc "Fails is <asset-id> is not registered to Launchpad"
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
    ;;Deposti and Withdrawal
    ;;Module-local (no interface change): the single source for "is this a spendable dollar
    ;;amount". Shared by DEMIPAD|C>DEPOSIT and URCi_Deposit so every launchpad quote and the
    ;;deposit it previews refuse the same inputs, in the same words.
    ;;Pinned by RedTeam/[RT-K]_PreviewParity.repl <<RT-K-006b/c>>.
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
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (iz-type:bool (contains type [0 1 2 3]))
                (iz-registered:bool (UR_CheckRegistration asset-id))
                (ofb:bool (UR_OpenForBusiness asset-id))
                (iz-sstoa:bool (UR_IzSSTOA asset-id))
                (iz-ouro:bool (UR_IzOURO asset-id))
            )
            ;;Validate <donor> to be Standard Ouronet Account
            (ref-DALOS::UEV_EnforceAccountType donor false)
            ;;Validate <asset-id> to be a Launchpad registered Asset
            ;;FIXED 2026-09-12, owner-ruled. This message used to be UNREACHABLE: the `let` above
            ;;binds FOUR reads of this same Ledger row and a `let` is EAGER, so `ofb`, `iz-sstoa` and
            ;;`iz-ouro` -- then bare `read`s -- ran BEFORE this enforce and aborted the transaction
            ;;with `No value found in table ... DEMIPAD|T|Ledger for key: <asset>`. The deposit was
            ;;still refused (never a funds hole), but the sentence written for exactly that case
            ;;never arrived. Owner ruling: make every reader SUCCEED to true/false rather than abort.
            ;;All three are now `with-default-read`, matching what UR_CheckRegistration already did
            ;;with its `(try false ...)`. Pinned by REPL/Stage_02/[5.3]_Launchpad.repl <<TX-DEP-02>>
            ;;01b. See memories/2026-09-12-eager-let-mute-guards.md
            (enforce iz-registered (format "Asset {} is not registered to the Demiourgos Lauchpad. Deposit unallowed" [asset-id]))
            ;;Validate the <amount-in-dollars> to be greater than zero with 3 decimals.
            ;;REFUSAL PARITY (family K, 2026-09-16): this enforce used to be written out here, so
            ;;URCi_Deposit -- and therefore EVERY launchpad preview that prices a purchase through
            ;;it -- had no way to share it. INFO_BuySparks quoted a buy of ZERO Sparks that this
            ;;line refuses, and for a NEGATIVE amount the preview refused with someone else's
            ;;message ("Deposit amount must be non-negative", reached incidentally from
            ;;UCv_ComputeDepositRoyalty). Now in UEV_DepositDollarAmount, called by both.
            (UEV_DepositDollarAmount amount-in-dollars)
            ;;Slippage bound (Variant 1): the live-computed dollar cost must not exceed the buyer's
            ;;signed ceiling <max-cost>. Sentinel <max-cost> < 0 = no bound (Variant 2, slippage off).
            (UEV_SlippageCost amount-in-dollars max-cost)
            ;;Validate <type> to be either 0, 1, 2 or 3, and that the required Token Deposit is turned on
            (enforce iz-type "Invalid Deposit type")
            ;;MESSAGE FIXED 2026-09-14. The type-3 branch enforces <iz-ouro> and used to report
            ;;"SSTOA Deposits must be turned on" -- naming a DIFFERENT, separately-togglable admin
            ;;flag. That is the actively-misleading shape, not merely a terse one: the operator CAN
            ;;carry out the suggested remedy, turn SSTOA deposits on, observe nothing change, and
            ;;retry forever. Same class as DALOS GOV|MIGRATE's inverted pause message, fixed the
            ;;same day. Each branch now names the flag it actually reads.
            (if (not (or (= type 0) (= type 1)))
                (if (= type 2)
                    (enforce iz-sstoa "SSTOA Deposits must be turned on for exec")
                    (enforce iz-ouro "OURO Deposits must be turned on for exec")
                )
                true
            )
            ;;Direct-Injection is an unbuilt feature (routes the <cod> royalty into an
            ;;injection profile once AQP vaults are live). It is HARD-BLOCKED here so no
            ;;admin flag can half-enable the unfinished path (prevents phantom seller funds).
            (UEV_DirectInjection direct-injection)
            ;;<open-for-business> must be turned on to allow Deposits
            (enforce ofb (format "{} is not open for business, to allow deposits" [asset-id]))
            ;;Acces Capabilities
            (compose-capability (DEMIPAD|GOV))
            (compose-capability (P|SECURE-CALLER))
        )
    )
    (defcap DEMIPAD|C>WITHDRAW (asset-id:string type:integer retrieval-amount:decimal destination:string )
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (iz-type:bool (contains type [1 2 3]))
            )
            ;;Validate <type> to be either 1, 2 or 3, and that the required Token Deposit is on.
            ;;
            ;;SHADOWED AT TODAY'S ONLY CALL SITE - kept deliberately. C_Withdraw binds
            ;;(URv_Funds asset-id type) BEFORE acquiring this capability, and URv_Funds opens with
            ;;the IDENTICAL predicate under a different message, so an out-of-range <type> always
            ;;aborts there with "Invalid Read Type" and this line never fires. It is NOT a hole:
            ;;the input is still rejected, only the message is less specific.
            ;;
            ;;Not removed, and not "fixed" by restructuring: <retrieval-amount> is a parameter of
            ;;this @event capability and the body needs it for the transfer, so the read must
            ;;happen first - and moving it inside would change an EVENT SIGNATURE that indexers
            ;;consume. This enforce is the defence-in-depth that makes the capability correct on
            ;;its own terms for any FUTURE caller that does not read first. Pinned as-is in
            ;;REPL/Stage_02/[5.3]_Launchpad.repl <<TX-DEP-02>>.
            ;;UNREACHABLE (shadowed) -- the analysis above is the proof; this marker is what keeps
            ;;it out of the pinning worklist. Same category as 05_DPTF:1004: not dead, not a hole,
            ;;simply answered earlier by an identical predicate on every path that exists today.
            ;;Revisit if a call site is ever added that does NOT read URv_Funds first.
            (enforce iz-type "Invalid Withdrawal type")
            ;;Validate <retrieval-amount> to be non-zero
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
            ;;Validate <destination> to be Standard Ouronet Account
            (ref-DALOS::UEV_EnforceAccountType destination false)
            ;;Only <asset-id> Owner|Creator, or Launchpad Admin can retrieve Launchpad Funds
            (compose-capability (DEMIPAD|C>REGISTERED-ACCESS asset-id))
        )
    )
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;
    ;; [Keys]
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
    ;;
    ;;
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
        ;;
        ,"iz-sstoa"                      : h
        ,"iz-ouro"                      : i
        ;;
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
    ;;{5.2}  Compute [UC]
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
        @doc "Generate list of fee intervals until fee reaches 3 promille"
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
        @doc "Pure slippage multiplier: (1 + slippage/100). slippage is a percent (1.0 = 1%). \
            \ Pads <max-cost>, which since 2026-11-28 is the ONLY ceiling on an acquisition -- \
            \ it used to pad the per-leg coin.TRANSFER caps URC_Acquire described. NEGATIVE \
            \ slippage shrinks it below cost and the buy can then only fail; left unguarded \
            \ because a UC_ takes no enforce and promoting it to UCv_ bumps the interface."
        (+ 1.0 (/ slippage 100.0))
    )
    (defun UCv_ComputeDepositRoyalty:decimal (current-balance:decimal deposit-amount:decimal)
        @doc "Compute fee for a deposit given current balance and deposit amount"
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
                ;;Interval Fees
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
                ;;Beyond Fees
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
        @doc "Outputs the Launchpad Enviroment Split, whic is a \
        \ 10%, 20%, 30%, 40% Split, outputed as a 4 element list."
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
            )
            (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit amount-in-stoa stoa-prec)
        )
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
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
    ;;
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
    ;;
    (defun UR_IzSSTOA:bool (asset-id:string)
        ;;with-default-read, not read: an UNREGISTERED asset has no row, and a bare read would abort
        ;;the transaction before any caller's `enforce` could speak. See the note on UR_CheckRegistration.
        (with-default-read DEMIPAD|T|Ledger asset-id
            { "iz-sstoa" : false } { "iz-sstoa" := x } x)
    )
    (defun UR_IzOURO:bool (asset-id:string)
        ;;with-default-read, not read -- same reason as UR_IzSSTOA above.
        (with-default-read DEMIPAD|T|Ledger asset-id
            { "iz-ouro" : false } { "iz-ouro" := x } x)
    )
    (defun UR_Fungibility:[bool] (asset-id:string)
        (at "fungibility" (read DEMIPAD|T|Ledger asset-id ["fungibility"]))
    )
    (defun UR_OpenForBusiness:bool (asset-id:string)
        ;;with-default-read, not read. FALSE is the semantically correct answer for an asset with no
        ;;Ledger row -- a thing that is not registered is certainly not open for business -- and it
        ;;lets DEMIPAD|C>DEPOSIT's registration enforce actually be reached. All four call sites were
        ;;checked: the two in this module, 2_CITIZEN/.../01_Spark.pact and Stage_Z/01_DPL-UR.pact;
        ;;every one of them is better served by `false` than by an aborted transaction.
        (with-default-read DEMIPAD|T|Ledger asset-id
            { "open-for-business" : false } { "open-for-business" := x } x)
    )
    (defun UR_Price:object (asset-id:string)
        (at "price" (read DEMIPAD|T|Ledger asset-id ["price"]))
    )
    (defun UR_Retrieval:bool (asset-id:string)
        (at "retrieval" (read DEMIPAD|T|Ledger asset-id ["retrieval"]))
    )
    ;;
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
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                ;;
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (sstoa-id:string (ref-DALOS::UR_SilverStoaID))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                ;;
                (wstoa-prec:integer (ref-DPTF::UR_Decimals wstoa-id))
                (sstoa-prec:integer (ref-DPTF::UR_Decimals sstoa-id))
                (ouro-prec:integer (ref-DPTF::UR_Decimals ouro-id))
                ;;
                (total-dollarz-raised:decimal (UR_TotalDollarzRaised asset-id))
                (deposit-royalty:decimal (UCv_ComputeDepositRoyalty total-dollarz-raised amount-in-dollars))
                (five-percent-dollarz:decimal (floor (/ deposit-royalty 3.0) 5))
                (ten-percent-dollarz:decimal (- deposit-royalty five-percent-dollarz))
                (remainder-percent-dollarz:decimal (- amount-in-dollars deposit-royalty))

                ;;
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (wstoa-pid:decimal (ref-SWPI::URC_TokenDollarPrice wstoa-id stoa-pid))
                (sstoa-pid:decimal (ref-SWPI::URC_TokenDollarPrice sstoa-id stoa-pid))
                (ouro-pid:decimal (ref-SWPI::URC_OuroPrimordialPrice))
                ;;
                (five-percent-dollarz-as-stoa:decimal (floor (/ five-percent-dollarz wstoa-pid) wstoa-prec))
                (env-split:[decimal] (UC_LaunchpadEnviromentSplit five-percent-dollarz-as-stoa))
                ;;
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
                ;;Enviroment Split with native STOA amounts
                (ref-DALOS::UR_AccountStoa (ref-DALOS::GOV|DALOS|SC_NAME))      ;;Gas-Station 10%
                (ref-DALOS::UR_AccountStoa (at 2 (ref-DALOS::UR_DemiurgoiID)))  ;;HOV 20%
                (ref-DALOS::UR_AccountStoa (at 1 (ref-DALOS::UR_DemiurgoiID)))  ;;CTO 30%
                (ref-DALOS::UR_AccountStoa (ref-DALOS::GOV|OUROBOROS|SC_NAME))  ;;Liquid Staking 40%
                (at 0 env-split)
                (at 1 env-split)
                (at 2 env-split)
                (at 3 env-split)
                ;;Total Enviroment Amount in native STOA
                five-percent-dollarz-as-stoa
                ;;CodingDivision and Remainder Split in WSTOA, SSTOA or OURO, depending on <type>
                (floor (/ ten-percent-dollarz type-pid) type-prec)
                (floor (/ remainder-percent-dollarz type-pid) type-prec)
            )
        )
    )
    (defun URC_Acquire:[string]
        (buyer:string asset-id:string buy-amount-in-dollarz:decimal type:integer slippage:decimal)
        @doc "EMPTY since 2026-11-28, and kept rather than deleted (it is declared on this \
            \ interface and on four citizen launchpad interfaces; removing it cascades). \
            \ \
            \ It returned the coin.TRANSFER cap descriptions a client had to SIGN, one per \
            \ acquisition leg. Those legs are now coin's UNMANAGED C_Transmit, which reaches a \
            \ bare enforce-guard on the buyer's stoa account -- so there is no managed cap to \
            \ name, and a SCOPED signature listing one cannot satisfy that guard. Sign UNSCOPED \
            \ and bound the spend with <max-cost>. Returning the old strings was not merely \
            \ useless: OuronetUI signed exactly them and the buy was refused. \
            \ See OuronetInformational/modules/stoa/native-movers.md."
        []
    )
    (defun URCi_Deposit:object{IgnisCollectorV4.OutputCumulator}
        (donor:string asset-id:string amount-in-dollars:decimal type:integer direct-injection:bool)
        @doc "Cost preview for C_Deposit: (type 0) wrap-STOA of the non-environment amount, \
            \ (type 1) unwrap-STOA of the environment amount, and (unless direct-injection) the \
            \ donor->launchpad transfer of the working token. The Satisfy/Deposit writes are \
            \ free. Re-derived purely from URC_Prices."
        ;;The op's own gate, not a copy of it -- see UEV_DepositDollarAmount above.
        (UEV_DepositDollarAmount amount-in-dollars)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                ;;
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
        @doc "Cost preview for C_TransmitSemiFungibles: the single collectable multi-transfer \
            \ (client->launchpad on fuel, launchpad->client on retrieve), son=true."
        (URCi_TransmitCollectables client asset-id true nonces amounts fuel-or-retrieve)
    )
    (defun URCi_TransmitNonFungibles:object{IgnisCollectorV4.OutputCumulator}
        (client:string asset-id:string nonces:[integer] amounts:[integer] fuel-or-retrieve:bool)
        @doc "Cost preview for C_TransmitNonFungibles: as URCi_TransmitSemiFungibles with son=false."
        (URCi_TransmitCollectables client asset-id false nonces amounts fuel-or-retrieve)
    )
    (defun URCi_TransmitCollectables:object{IgnisCollectorV4.OutputCumulator}
        (client:string asset-id:string son:bool nonces:[integer] amounts:[integer] fuel-or-retrieve:bool)
        @doc "Shared cost preview for the collectable transmit legs (mirrors XI_TransmitCollectables): \
            \ one DPDC-T multi-transfer, sender/receiver flipped by fuel-or-retrieve."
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
    ;;{5.4}  Validate [UEV/CAP]
    (defun CAP_Acquire
        (buyer:string asset-id:string buy-amount-in-dollarz:decimal type:integer)
        @doc "NO-OP since 2026-11-26, and KEPT rather than deleted. \
            \ \
            \ Its whole body was fourteen `install-capability (coin.TRANSFER ...)` forms, \
            \ pre-installing the managed caps the native movers used to need. Those movers now \
            \ use coin's UNMANAGED `C_Transmit`, so there is nothing to install -- and a STALE \
            \ install is NOT harmless: measured 2026-11-26, installing an unsigned managed \
            \ capability THROWS when the signer is unscoped, which is precisely the case the \
            \ switch to transmit exists to enable. Leaving the body in would have broken every \
            \ launchpad purchase made with a dynamic amount. \
            \ \
            \ WHY NOT DELETED: it is declared on `DemiourgosLaunchpadV3` and called by four \
            \ citizen launchpad modules (Spark, Snakes, StoicPay, StoicIco). Removing it bumps \
            \ the interface and churns all four for no functional gain. The signature stays, \
            \ the work is gone. modules/stoa/native-movers.md"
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
        @doc "Direct-Injection is an unbuilt feature: once AQP vaults are live it will route the \
            \ <cod> royalty portion of a deposit into an injection profile (or collect-then-drip \
            \ once/day via an automaton). Until it is built it is HARD-BLOCKED here — this enforces \
            \ a deposit does not request it, UNCONDITIONALLY (no admin flag can enable the \
            \ unfinished path). This is what prevents the half-wired branch from crediting seller \
            \ funds with no tokens in custody (phantom funds). The <UR_DirectInjection> state is \
            \ kept reserved to gate the real path when it is implemented."
        (enforce (not direct-injection) "Direct Injection is not yet available")
    )
    (defun UEV_SlippageCost (amount-in-dollars:decimal max-cost:decimal)
        @doc "Slippage guard for a buy (Variant 1). The dollar cost computed live at execution \
            \ (<amount-in-dollars>) must not exceed the buyer's signed ceiling <max-cost>, which the UI \
            \ sets to displayed-cost x (1 + slippage/100). A sentinel <max-cost> below zero means NO \
            \ bound — the slippage-off path (Variant 2), where the buyer accepts the live price via \
            \ install-capability and is warned by the UI. Mirrors SWP's slippage protection, adapted to \
            \ bound a cost instead of a min output; the 50%% tolerance ceiling is a UI policy (the \
            \ on-chain code holds no poll-time baseline to recover the percent from)."
        (enforce
            (or (< max-cost 0.0) (<= amount-in-dollars max-cost))
            (format "Slippage: live cost {} exceeds the accepted maximum {}" [amount-in-dollars max-cost])
        )
    )
    (defun CAP_Owner (asset-id:string)
        @doc "Enforces <asset-id> ownership \
        \ Automaticaly enforces <asset-id> is registered, via <UR_Fungibility>"
        (let
            (
                (fungibility:[bool] (UR_Fungibility asset-id))
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (ref-DPDC:module{DpdcV3} DPDC)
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
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;
    ;;
    ;;Protection: Class 2 — SECURE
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
    ;;Protection: Class 2 — SECURE
    (defun XI_U|TotalDollarzRaised (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"total-dollarz-raised" : value})
    )
    ;;Protection: Class 1 — Innate protection offered by XI_U|TotalWSTOARaised,
    ;;Protection:          XI_U|TotalSSTOARaised, XI_U|TotalOURORaised
    (defun XI_U|TotalRaised (asset-id:string value:decimal type:integer)
        (cond
            ((= type 1) (XI_U|TotalWSTOARaised asset-id value))
            ((= type 2) (XI_U|TotalSSTOARaised asset-id value))
            ((= type 3) (XI_U|TotalOURORaised asset-id value))
            true
        )
    )
    ;;Protection: Class 1 — Innate protection offered by XI_U|FundsWSTOA, XI_U|FundsSSTOA,
    ;;Protection:          XI_U|FundsOURO
    (defun XI_U|Funds (asset-id:string value:decimal type:integer)
        (cond
            ((= type 1) (XI_U|FundsWSTOA asset-id value))
            ((= type 2) (XI_U|FundsSSTOA asset-id value))
            ((= type 3) (XI_U|FundsOURO asset-id value))
            true
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|TotalWSTOARaised (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"total-wstoa-raised" : value})
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|TotalSSTOARaised (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"total-sstoa-raised" : value})
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|TotalOURORaised (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"total-ouro-raised" : value})
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|FundsWSTOA (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"funds-wstoa" : value})
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|FundsSSTOA (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"funds-sstoa" : value})
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|FundsOURO (asset-id:string value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"funds-ouro" : value})
    )
    ;;
    ;;Protection: Class 2 — SECURE
    (defun XI_U|OpenForBusiness (asset-id:string toggle:bool)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"open-for-business" : toggle})
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|Price (asset-id:string price:object)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"price" : price})
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|Retrieval (asset-id:string retrieval:bool)
        (require-capability (SECURE))
        (update DEMIPAD|T|Ledger asset-id {"retrieval" : retrieval})
    )
    ;;
    ;;Protection: Class 2 — SECURE
    (defun XI_W|DirectInjection (value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Properties PP {"direct-injection" : value})
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|WSTOA (value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Properties PP {"resident-wstoa" : value})
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|SSTOA (value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Properties PP {"resident-sstoa" : value})
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|OURO (value:decimal)
        (require-capability (SECURE))
        (update DEMIPAD|T|Properties PP {"resident-ouro" : value})
    )
    ;;
    ;;Protection: Class 2 — SECURE
    (defun XI_SatisfyEnviroment (donor:string prices:object{DemiourgosLaunchpadV3.DEMIPAD|Prices})
        (require-capability (SECURE))
        (let
            (
                (ref-coin:module{stoa-ns.stoic-fungible-v1} coin)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                ;;
                (donor-stoa:string (ref-DALOS::UR_AccountStoa donor))
            )
            ;;TRANSMIT x4: a donor had to sign FOUR managed caps with exact split amounts.
            ;;Same X_TRANSFER, same DEBIT guard. modules/stoa/native-movers.md
            (ref-coin::C_Transmit donor-stoa (at "receiver-one" prices)    (at "amount-one" prices))     ;;for GasStation
            (ref-coin::C_Transmit donor-stoa (at "receiver-two" prices)    (at "amount-two" prices))     ;;for HOV
            (ref-coin::C_Transmit donor-stoa (at "receiver-three" prices)  (at "amount-three" prices))   ;;for CTO
            (ref-coin::C_Transmit donor-stoa (at "receiver-four" prices)   (at "amount-four" prices))    ;;for LQ-St
        )
    )
    ;;Protection: Class 2 — SECURE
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
    ;;Protection: Class 1 — Innate protection offered by XI_U|TotalDollarzRaised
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
    ;;
    ;;Protection: Class 2 — SECURE
    (defun XI_TransmitCollectables:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string asset-id:string son:bool nonces:[integer] amounts:[integer] fuel-or-retrieve:bool)
        (require-capability (SECURE))
        (let
            (
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (lpad:string DEMIPAD|SC_NAME)
            )
            ;;#7M: open the capability matching the collectable KIND (son true = Semi-Fungible [false true],
            ;;     false = Non-Fungible [false false]). Previously both branches hardcoded the SEMI cap, so a
            ;;     real NF asset always failed UEV_AssetFungibility (dead) and an SF routed via the NF entry
            ;;     transferred with son=false (type mismatch). The NON caps existed but were wired to nothing.
            (if fuel-or-retrieve
                ;;FUEL — deposit collectables INTO the launchpad
                (if son
                    (with-capability (DEMIPAD|C>FUEL-SEMI-FUNGIBLE asset-id)
                        (ref-DPDC-T::C_Transfer patron executor lpad [asset-id] [son] [nonces] [amounts] true)
                    )
                    (with-capability (DEMIPAD|C>FUEL-NON-FUNGIBLE asset-id)
                        (ref-DPDC-T::C_Transfer patron executor lpad [asset-id] [son] [nonces] [amounts] true)
                    )
                )
                ;;RETRIEVE — withdraw collectables FROM the launchpad (NF path now also inherits the #2H lock)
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
    ;;{5.7}  User [A/C]
    ;;
    (defun A_RegisterAssetToLaunchpad (patron:string executor:string asset-id:string fungibility:[bool])
        @doc "Registers <asset-id> with the Launchpad, opening its ledger row. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the admin \
            \ key: DEMIPAD|C>SECURE-ADMIN composes GOV|DEMIPAD_ADMIN, and that is what decides \
            \ whether the call proceeds. The EXECUTOR is the ACTOR among the keyholders, proven \
            \ by CAP_EnforceAccountOwnership -- authority and attribution are orthogonal and \
            \ neither substitutes for the other. Same treatment as LIQUID::A_MigrateLiquidFunds \
            \ and DALOS's admin band. Without it the event records that AN admin acted and \
            \ never which one, which HANDOFF 4f calls worse than no executor at all."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (DEMIPAD|C>REGISTER asset-id fungibility)
            (XI_RegisterAsset asset-id fungibility)
            (format "{} {} registered succesfuly to Demiourgos Launchpad!" [(UC_Type asset-id fungibility) asset-id])
        )
    )
    ;;
    (defun A_ToggleOpenForBusiness (patron:string executor:string asset-id:string toggle:bool)
        @doc "Opens or closes <asset-id>'s sale. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the admin \
            \ key: DEMIPAD|C>SECURE-ADMIN composes GOV|DEMIPAD_ADMIN, and that is what decides \
            \ whether the call proceeds. The EXECUTOR is the ACTOR among the keyholders, proven \
            \ by CAP_EnforceAccountOwnership -- authority and attribution are orthogonal and \
            \ neither substitutes for the other. Same treatment as LIQUID::A_MigrateLiquidFunds \
            \ and DALOS's admin band. Without it the event records that AN admin acted and \
            \ never which one, which HANDOFF 4f calls worse than no executor at all."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (DEMIPAD|C>TOGGLE-SALE asset-id toggle)
            (XI_U|OpenForBusiness asset-id toggle)
            (format "Asset {} sale succesfully toggled to {}" [asset-id toggle])
        )
    )
    (defun A_DefinePrice (patron:string executor:string asset-id:string price:object)
        @doc "Sets <asset-id>'s price object. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the admin \
            \ key: DEMIPAD|C>SECURE-ADMIN composes GOV|DEMIPAD_ADMIN, and that is what decides \
            \ whether the call proceeds. The EXECUTOR is the ACTOR among the keyholders, proven \
            \ by CAP_EnforceAccountOwnership -- authority and attribution are orthogonal and \
            \ neither substitutes for the other. Same treatment as LIQUID::A_MigrateLiquidFunds \
            \ and DALOS's admin band. Without it the event records that AN admin acted and \
            \ never which one, which HANDOFF 4f calls worse than no executor at all."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (DEMIPAD|C>DEFINE-PRICE asset-id price)
            (XI_U|Price asset-id price)
            (format "Asset {} price succesfully updated with the Price Object {}" [asset-id price])
        )
    )
    (defun A_ToggleRetrieval (patron:string executor:string asset-id:string toggle:bool)
        @doc "Enables or disables retrieval of <asset-id> from the Launchpad. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the admin \
            \ key: DEMIPAD|C>SECURE-ADMIN composes GOV|DEMIPAD_ADMIN, and that is what decides \
            \ whether the call proceeds. The EXECUTOR is the ACTOR among the keyholders, proven \
            \ by CAP_EnforceAccountOwnership -- authority and attribution are orthogonal and \
            \ neither substitutes for the other. Same treatment as LIQUID::A_MigrateLiquidFunds \
            \ and DALOS's admin band. Without it the event records that AN admin acted and \
            \ never which one, which HANDOFF 4f calls worse than no executor at all."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Deposits Funds into the Launchpad, for a registered Asset \
            \ \
            \ Executor: PROVEN FORWARDED. DEMIPAD|C>DEPOSIT only TYPE-checks the account \
            \ (UEV_EnforceAccountType executor false) -- it never proves ownership. The proof \
            \ comes from the leg that actually spends: every branch hands <executor> to \
            \ TFT::C_Transfer or LIQUID::C_WrapStoa / C_UnwrapStoa in the executor slot, and \
            \ those open on CAP_EnforceAccountOwnership. A deposit that did not move the \
            \ depositor's own funds would not be a deposit. \
            \ (patron/executor canon 2.2, 2026-09-22.) \
            \ Type 0 = Native Stoa \
            \ Type 1 = WSTOA \
            \ Type 2 = SSTOA \
            \ Type 3 = OURO \
            \ \
            \ <max-cost> is the buyer's slippage ceiling in dollars (Variant 1): the live-computed \
            \ <amount-in-dollars> must be <= <max-cost>. Pass a sentinel below zero for the slippage-off \
            \ path (Variant 2). \
            \ \
            \ Outputs: \
            \ <type 0> = STOA Split ENV + WSTOA for CD (needs wrapping) + WSTOA for Sale (needs wrapping) \
            \ <type 1> = STOA Split ENV (needs unwrapping) + WSTOA for CD + WSTOA for Sale \
            \ <type 2> = STOA Split ENV + SSTOA for CD + SSTOA for Sale \
            \ <type 3> = STOA Split ENV + OURO for CD + OURO for Sale "
        (P|UEV_IMC)
        (with-capability (DEMIPAD|C>DEPOSIT executor asset-id amount-in-dollars type direct-injection max-cost)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                    ;;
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
                    ;;
                    (env:decimal (at "enviroment-amount" prices))
                    (cod:decimal (at "coding-amount" prices))
                    (rem:decimal (at "remainder-amount" prices))
                    (non-enviroment:decimal (+ cod rem))
                    ;;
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
                            ;;When AQP LIVE, to be replaced by:
                            ;;(ref-AQP::C_Inject <pool-id> <working-id> <cod> <injection-type>)
                            ;;(ref-TFT::C_Transfer patron executor DEMIPAD|SC_NAME working-id rem true)
                        )
                    )
                )
                ;;1]Satisfy Enviroment (Stoa was Unwraped prior if <type> = 1)
                (XI_SatisfyEnviroment executor prices)
                ;;2]Update Internal Launchpad with deposit Data
                    ;;2.1]When (not direct-injection) save <cod> amount in Launchpad Properties
                (if (not direct-injection)
                    ;;Update Resident Amounts in DEMIPAD|Properties (they may be later injected to Acquisition Pool)
                    (XI_DepositResidents prices type)
                    true
                )
                    ;;2.2]Save <rem> in <DEMIPAD|T|Ledger> (so that it may be withdrawed by Asset Seller)
                    ;;    Guarded on (not direct-injection): crediting the seller ledger is only
                    ;;    valid once <rem> tokens actually enter custody (ico3 above). The cap
                    ;;    hard-blocks direct-injection today, so this branch is unreachable; the
                    ;;    guard stays as defense-in-depth so the future direct-injection build
                    ;;    must wire the <rem> transfer before this credit can ever fire (no
                    ;;    phantom funds).
                (if (not direct-injection)
                    (XI_DepositForAsset asset-id amount-in-dollars rem type)
                    true
                )
                ;;3]Output Cumulator
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [])
            )
        )
    )
    (defun C_Withdraw
        (patron:string executor:string asset-id:string type:integer destination:string)
        @doc "Withdraws all cumulated Tokens in the Launchpad, gathered through sale \
        \ Type 1 = WSTOA \
        \ Type 2 = SSTOA \
        \ Type 3 = OURO \
        \ \
        \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). DEMIPAD|C>WITHDRAW composes \
        \ DEMIPAD|C>REGISTERED-ACCESS, whose authority is an enforce-one over TWO guards: the \
        \ asset owner (a DERIVED account, via a user-guard on CAP_Owner) or the Launchpad admin \
        \ keyset. Either may withdraw, so no single binder can name the actor -- HANDOFF 4g with \
        \ a disjunction. The executor is therefore proven on its OWN terms, by \
        \ CAP_EnforceAccountOwnership, which says the named account signed WITHOUT claiming \
        \ which of the two branches it satisfied. That is the honest statement and it is the \
        \ one the ledger needs: the funds leave the Launchpad, and the event should say who \
        \ sent them where."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS-X:module{OuronetDalosV3} DALOS)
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
                        (ref-DALOS:module{OuronetDalosV3} DALOS)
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
                    ;;1]Withdraw Tokens to Destination
                    (ref-TS01-C1::DPTF|C_Transfer patron DEMIPAD|SC_NAME destination working-id retrieval-amount true)
                    ;;2]Reset Holdings to 0.0 after withdrawal
                    (XI_U|Funds asset-id 0.0 type)
                )
            )
        )
    )
    ;;Fuel|Retrieve Assets to|from Launchpad to be made after Upgrade.
    (defun C_TransmitTrueFungible (patron:string executor:string asset-id:string amount:decimal fuel-or-retrieve:bool)
        @doc "Moves <amount> of true-fungible <asset-id> into or out of the Launchpad. \
            \ \
            \ Executor: PROVEN FORWARDED. The DEMIPAD|C>FUEL-* / C>RETRIEVE-* capabilities gate \
            \ on the ASSET (registration and fungibility) and prove no account. <executor> is \
            \ handed to TS01-C1::DPTF|C_Transfer in the executor slot on the fuel leg, and that call opens on \
            \ CAP_EnforceAccountOwnership. On the RETRIEVE leg the Launchpad account is the \
            \ sender and <executor> is the recipient, which is why the asset-side capability \
            \ carries the authority there. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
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
        @doc "Moves <nonces> of orto-fungible <asset-id> into or out of the Launchpad. \
            \ \
            \ Executor: PROVEN FORWARDED. The DEMIPAD|C>FUEL-* / C>RETRIEVE-* capabilities gate \
            \ on the ASSET (registration and fungibility) and prove no account. <executor> is \
            \ handed to TS01-C1::DPOF|C_Transfer in the executor slot on the fuel leg, and that call opens on \
            \ CAP_EnforceAccountOwnership. On the RETRIEVE leg the Launchpad account is the \
            \ sender and <executor> is the recipient, which is why the asset-side capability \
            \ carries the authority there. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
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
        @doc "Moves <nonces>/<amounts> of semi-fungible collectable <asset-id> into or out of the Launchpad. \
            \ \
            \ Executor: PROVEN FORWARDED. The DEMIPAD|C>FUEL-* / C>RETRIEVE-* capabilities gate \
            \ on the ASSET (registration and fungibility) and prove no account. <executor> is \
            \ handed to DPDC-T::C_Transfer (through XI_TransmitCollectables) in the executor slot on the fuel leg, and that call opens on \
            \ CAP_EnforceAccountOwnership. On the RETRIEVE leg the Launchpad account is the \
            \ sender and <executor> is the recipient, which is why the asset-side capability \
            \ carries the authority there. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_TransmitCollectables patron executor asset-id true nonces amounts fuel-or-retrieve)
        )
    )
    (defun C_TransmitNonFungibles:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string asset-id:string nonces:[integer] amounts:[integer] fuel-or-retrieve:bool)
        @doc "Moves <nonces>/<amounts> of non-fungible collectable <asset-id> into or out of the \
            \ Launchpad. \
            \ \
            \ Executor: PROVEN FORWARDED. The DEMIPAD|C>FUEL-* / C>RETRIEVE-* capabilities gate \
            \ on the ASSET (registration and fungibility) and prove no account. <executor> is \
            \ handed to DPDC-T::C_Transfer (through XI_TransmitCollectables) in the executor \
            \ slot on the fuel leg, and that call opens on CAP_EnforceAccountOwnership. On the \
            \ RETRIEVE leg the Launchpad account is the sender and <executor> is the recipient, \
            \ which is why the asset-side capability carries the authority there. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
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

