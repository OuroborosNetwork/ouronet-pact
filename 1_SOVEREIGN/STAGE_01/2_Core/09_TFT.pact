;(namespace "n_9d612bcfe2320d6ecbbaa99b47aab60138a2adea")
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_01/0_Interfaces/02_Core.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface TrueFungibleTransferV4
    @doc "Exposes True Fungible Transfer Functions"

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
    ;;
    ;;  SCHEMAS
    ;;
    (defschema TransferClass
        type:integer
        iz-it-simple:bool
    )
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
    ;;
    ;;  [UDC]
    ;;
    (defun UDC_GetDispoData:object{UtilityDptfV2.DispoData} (account:string))
    ;;{5.2}  Compute [UC]
    ;;
    ;;  [UC]
    ;;
    (defun UC_ContainsEliteAurynz:bool (id-lst:[string]))
    (defun UC_BulkRemainders:[decimal] (id:string transfer-amount-lst:[decimal]))
    (defun UC_BulkFees:[decimal] (id:string transfer-amount-lst:[decimal]))
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;  [URC]
    ;;
    (defun URC_MinimumOuro:decimal (account:string))
    (defun URC_VirtualOuro:decimal (account:string))
    (defun URC_ReceiverAmount:decimal (id:string sender:string receiver:string amount:decimal))
    (defun URC_UnityTransferIgnisPrice (transfer-amount:decimal))
        ;;
    (defun URC_TransferClasses:object{TransferClass} (id:string sender:string receiver:string amount:decimal))
    (defun URC_IzSimpleTransfer:bool (id:string sender:string receiver:string amount:decimal))
    (defun URC_TransferClassesForBulk:object{TransferClass} (id:string sender:string transfer-amount-lst:[decimal]))
    (defun URC_IzSimpleTransferForBulk:bool (id:string sender:string transfer-amount-lst:[decimal]))
        ;;
    (defun URC_IzTrueFungibleEliteAuryn:bool (id:string))
    (defun URC_IzTrueFungibleUnity:bool (id:string))
    (defun URC_AreTrueFungiblesEliteAurynz:bool (id:string))
    (defun URCi_SmallTransmuteCumulator:object{IgnisCollectorV4.OutputCumulator} (id:string transmuter:string))
    (defun URCi_LargeTransmuteCumulator:object{IgnisCollectorV4.OutputCumulator} (id:string transmuter:string))
    (defun URCi_Transmute:object{IgnisCollectorV4.OutputCumulator} (id:string transmuter:string))
    (defun URCi_ClearDispo:object{IgnisCollectorV4.OutputCumulator} (account:string))
    (defun URCi_UnityTransferCumulator:object{IgnisCollectorV4.OutputCumulator} (sender:string receiver:string amount:decimal))
        ;;
    (defun URCi_TransferCumulator:object{IgnisCollectorV4.OutputCumulator} (type:integer id:string sender:string receiver:string))
    (defun URCi_Transfer:object{IgnisCollectorV4.OutputCumulator} (id:string sender:string receiver:string transfer-amount:decimal))
    (defun URCi_SmallTransferCumulator:object{IgnisCollectorV4.OutputCumulator} (id:string sender:string receiver:string))
    (defun URCi_MediumTransferCumulator:object{IgnisCollectorV4.OutputCumulator} (id:string sender:string receiver:string))
    (defun URCi_LargeTransferCumulator:object{IgnisCollectorV4.OutputCumulator} (sender:string receiver:string))
        ;;
    (defun URCi_MultiTransferCumulator:object{IgnisCollectorV4.OutputCumulator} (id-lst:[string] sender:string receiver:string transfer-amount-lst:[decimal]))
        ;;
    (defun URCi_MultiBulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator} (id-lst:[string] sender:string receiver-array:[[string]] transfer-amount-array:[[decimal]]))
    (defun URCi_BulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator} (id:string sender:string receiver-lst:[string] transfer-amount-lst:[decimal]))
    (defun URCi_UnityBulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator} (sender:string receiver-lst:[string] transfer-amount-lst:[decimal]))
    (defun URCi_SimpleBulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator} (id:string sender:string size:integer))
    (defun URCi_ComplexBulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator} (id:string sender:string size:integer))
    (defun URCi_EliteBulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator} (id:string sender:string size:integer))
    ;;{5.4}  Validate [UEV/CAP]
    ;;
    ;;  [UEV]
    ;;
    (defun UEV_MinimumMapperForBulk (id:string transfer-amount-lst:[decimal]))
    (defun UEV_IgnisTransmuteMinimum (id:string amount:decimal))
    (defun UEV_Minimum (id:string amount:decimal))
    (defun UEV_DispoLocker (id:string account:string))
    (defun UEV_MoveRoleCheck (id:string sender:string receiver:string))
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;  [C]
    ;;
    (defun C_ClearDispo:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string))
    (defun C_Transmute:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string transmute-amount:decimal))
    (defun C_Transfer:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string transfer-amount:decimal method:bool))
    (defun C_MultiTransfer:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id-lst:[string] transfer-amount-lst:[decimal] method:bool))
    (defun C_MultiBulkTransfer:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee-array:[[string]] id-lst:[string] transfer-amount-array:[[decimal]]))

)
;;
(module TFT GOV
    @doc "TFT — the True-Fungible transfer core, the movement layer over DPTF, implementing \
        \ TrueFungibleTransferV2. It computes transfer classes, fees and remainders \
        \ (including Elite-Auryn detection) and exposes client ops C_Transfer, \
        \ C_MultiTransfer, C_MultiBulkTransfer, C_Transmute (mint/burn conversion) and \
        \ C_ClearDispo, handling fee-bearing transfers and multi-token batched sends."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements TrueFungibleTransferV4)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_TFT                                (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|TFT_ADMIN)))
    (defcap GOV|TFT_ADMIN ()                            (enforce-guard GOV|MD_TFT))
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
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
    (defcap P|TFT|CALLER ()
        true
    )
    (defcap P|ATS|REMOTE-GOV ()
        @doc "Autostake Remote Governor Capability"
        true
    )
    (defcap P|DALOS|REMOTE-GOV ()
        @doc "Dalos Remote Governor Capability"
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|TFT|CALLER))
        (compose-capability (SECURE))
    )
    ;;{P5}  functions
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
        (with-capability (GOV|TFT_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|TFT_ADMIN)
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
        (with-capability (GOV|TFT_ADMIN)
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
        (with-capability (GOV|TFT_ADMIN)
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
                (mg:guard (create-capability-guard (P|TFT|CALLER)))
            )
            (ref-P|DALOS::P|A_Add
                "TFT|RemoteDalosGov"
                (create-capability-guard (P|DALOS|REMOTE-GOV))
            )
            (ref-P|ATS::P|A_Add
                "TFT|RemoteAtsGov"
                (create-capability-guard (P|ATS|REMOTE-GOV))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|ATS::P|A_AddIMP mg)
        )
    )
    (defun P|A_DefineUnity ()
        @doc "Registers THIS module as a trusted inter-module caller of UNITY. \
            \ \
            \ WHAT IT UNLOCKS: `XI_CreditPrimaryFee`'s Unity branch, whose whole job is to \
            \ burn the wrapped fee and call UNITY's IMC-gated `XE_SettleWrappedFee`. That \
            \ gate is satisfied from the CALL STACK, so without this row every wrapped-Unity \
            \ transfer aborts with \"None of the guards passed\" -- not a lost fee, a dead \
            \ token. \
            \ \
            \ IT CANNOT RIDE INHERITANCE. `P|UEV_IMC` is depth-invariant, so a guard acquired \
            \ higher up would do -- but the one acquired above a DPTF transfer belongs to \
            \ TS01-C1, and only TS02-C3's and AQP-SCORE's guards are registered on UNITY's \
            \ chain. Nothing on this path carries one. \
            \ \
            \ SEPARATE FROM `P|A_Define` AND SIGNED BY A STOA MASTER. UNITY lives in \
            \ `stoa-ns` and gates `P|A_AddIMP` on `GOV|STOA_MASTERS`, which Ouronet does not \
            \ hold. Folding it in would put a STOA signing requirement on every policy \
            \ definition in every deploy and every fixture."
        (let
            (
                (ref-P|UNITY:module{stoa-ns.StoaPolicyV1} stoa-ns.UNITY)
                (mg:guard (create-capability-guard (P|TFT|CALLER)))
            )
            (ref-P|UNITY::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst TF                                        (at 0 ["True-Fungible"]))
    ;;THE GAS-STATION FLOOR. Transmuting the IGNIS DPTF is deliberately IGNIS-FREE
    ;;(URC_IsVirtualGasZeroAbsolutely zeroes the leg when id = gas-id) and its STOA gas is paid by
    ;;the Ouronet gas station. Free + sponsored + NO MINIMUM = a free sponsored transaction for a
    ;;0.001 transmute, repeatable until the station is drained. The 1000 min-move that guards
    ;;TRANSFERS does not apply, because transmute is not a transfer and never calls UEV_Minimum --
    ;;measured 2026-09-20: a 25.0 transmute moved exactly 25.0 against a min-move of 1000.0.
    ;;This floor closes that, and 25 is also what the sponsored-let form charges: same number,
    ;;on purpose.
    (defconst CT_IGNIS_TRANSMUTE_MINIMUM:decimal 25.0)
    (defconst DALOS|SC_NAME
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|DALOS|SC_NAME)
        )
    )
    (defconst ATS|SC_NAME
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|ATS|SC_NAME)
        )
    )
    (defconst OUROBOROS|SC_NAME
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|OUROBOROS|SC_NAME)
        )
    )
    (defconst VST|SC_NAME
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|VST|SC_NAME)
        )
    )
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
    ;;1]    Clear Dispo
    (defcap DPTF|C>CLEAR-DISPO (executor:string executee:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ouro-amount:decimal (ref-DALOS::UR_TF_AccountSupply executee true))
                (account-type:bool (ref-DALOS::UR_AccountType executee))
            )
            ;;1]Ownership -- BOTH sides, and this is the SECURITY FIX of the canon sweep.
            ;;Before the sweep this capability enforced ownership of NEITHER account, so any
            ;;caller could clear any qualifying account's dispo -- which force-spends that
            ;;account's Elite-Auryn (2.5x the debt, see C_ClearDispo's total-ea) to settle a
            ;;debt it never asked to settle. Bob could liquidate Emma. The only thing that
            ;;stopped it in practice was that the victim usually could not afford it, which is
            ;;a balance, not a gate. Pinned by REPL/modules/DPTF.repl <<DPTF-G10c>>.
            ;;
            ;;Authorisation precedes validation (CLAUDE.md, owner ruling 2026-09-14): the two
            ;;business enforces below are state-dependent and would otherwise SHADOW the gate --
            ;;an account in credit is the normal state, so every attempt, owner or stranger,
            ;;would be turned away by "requires Negative OURO" and the ownership check would
            ;;never be reached. That is exactly the GOV|WIPE_ALL-TREASURY-DEBT shape.
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            ;;AND THEY MUST BE THE SAME ACCOUNT. Owner ruling, 2026-12-24: *"the Clear Dispo is
            ;;triggered by the user on himself... No one can execute a dispo clearing on someone
            ;;else."*
            ;;
            ;;WHAT THIS REPLACES, and why the old form was not already enough. It read
            ;;`(if (!= executor executee) (CAP_EnforceAccountOwnership executee) true)` -- a
            ;;FOREIGN clear was permitted provided BOTH accounts signed. That was itself the
            ;;security fix of the canon sweep (before it, neither side was checked and any caller
            ;;could liquidate any qualifying account), so the conditional looked like the finished
            ;;answer. It is not: two signatures make a foreign clear CONSENTED, not NECESSARY, and
            ;;the owner's position is that the operation has no legitimate third party at all --
            ;;anyone able to run it as the executee could simply run it AS the executee.
            ;;
            ;;IT IS ENFORCED HERE, IN THE CORE, AND NOT ONLY IN TALOS. The dispo clear force-spends
            ;;Elite-Auryn at 2.5x the debt, which moves the holder's Elite tier and therefore every
            ;;score their DEB multiplies -- so since V80 it must run through TS02-C4, which appends
            ;;the resettle. A Talos-only rule would be sufficient against any supported client, but
            ;;this one is cheap, names no new member, and makes the property true of the operation
            ;;rather than of one route to it.
            (enforce (= executor executee)
                "A dispo clear can only be run by the account on itself")
            ;;2]Business rules
            ;;#66L: dropped the dead `ouro-id` and `treasury` bindings -- bound here, referenced
            ;;nowhere in this capability. Same class as the #58L/#61L removals.
            (enforce (< ouro-amount 0.0) "Dispo Clear requires Negative OURO")
            (enforce (not account-type) "Standard Dispo can only be cleared on Standard Ouronet Accounts")
            (compose-capability (P|DALOS|REMOTE-GOV))
            (compose-capability (P|ATS|REMOTE-GOV))
            (compose-capability (P|SECURE-CALLER))
        )
    )
    ;;2]    Transmute
    (defcap DPTF|C>TRANSMUTE (id:string transmuter:string amount:decimal)
        @event
        (compose-capability (DPTF|C>X-TRANSMUTE id transmuter amount))
    )
    (defcap DPTF|C>ELITE-TRANSMUTE (id:string transmuter:string amount:decimal)
        @event
        (UEV_DispoLocker id transmuter)
        (compose-capability (DPTF|C>X-TRANSMUTE id transmuter amount))
    )
    (defcap DPTF|C>X-TRANSMUTE (id:string transmuter:string amount:decimal) 
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            ;;1]Ownership (included in the <XB_DebitTrueFungible>)
            ;;2]Transferability (not needed for transmute)
            ;;3];;3]<id> Pause State and <sender> Frozen State
            (UEV_IgnisTransmuteMinimum id amount)
            (ref-DPTF::UEV_PauseState id false)
            (ref-DPTF::UEV_AccountFreezeState id transmuter false)
            ;;4]Only Standard Ouronet Account can transmute,
            ;;Amount is not subject to <min-move> amount, and transfer-role restrictions --
            ;;EXCEPT for the IGNIS DPTF, which carries its own floor (see
            ;;UEV_IgnisTransmuteMinimum above). That exception exists because an IGNIS transmute
            ;;is BOTH ignis-free and gas-station-sponsored, so without a floor it is a free
            ;;transaction pump.
            (ref-DALOS::UEV_EnforceAccountType transmuter false)
            (compose-capability (P|SECURE-CALLER))
        )
    )
    ;;3]    TRANSFER
    (defcap DPTF|C>CLASS-1-TRANSFER 
        (id:string sender:string receiver:string transfer-amount:decimal method:bool)
        @event
        (compose-capability (DPTF|C>X-TRANSFER id sender receiver method))
    )
    (defcap DPTF|C>CLASS-1-TRANSFER-UNITY
        (id:string sender:string receiver:string transfer-amount:decimal method:bool)
        @event
        (compose-capability (DPTF|C>X-TRANSFER id sender receiver method))
    )
    (defcap DPTF|C>CLASS-2-TRANSFER
        (id:string sender:string receiver:string transfer-amount:decimal method:bool)
        @event
        (UEV_Minimum id transfer-amount)
        (compose-capability (DPTF|C>X-TRANSFER id sender receiver method))
    )
    (defcap DPTF|C>CLASS-2-TRANSFER-UNITY
        (id:string sender:string receiver:string transfer-amount:decimal method:bool)
        @event
        (UEV_Minimum id transfer-amount)
        (compose-capability (DPTF|C>X-TRANSFER id sender receiver method))
    )
    (defcap DPTF|C>CLASS-2-TRANSFER-ELITE
        (id:string sender:string receiver:string transfer-amount:decimal method:bool)
        @event
        (UEV_DispoLocker id sender)
        (compose-capability (DPTF|C>X-TRANSFER id sender receiver method))
    )
    (defcap DPTF|C>CLASS-3-TRANSFER-ELITE
        (id:string sender:string receiver:string transfer-amount:decimal method:bool)
        @event
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (min-move:decimal (ref-DPTF::UR_MinMove id))
            )
            (if (!= min-move 0.0)
                (UEV_Minimum id transfer-amount)
                true
            )
            (UEV_DispoLocker id sender)
            (compose-capability (DPTF|C>X-TRANSFER id sender receiver method))
        )
    )
    ;;
    (defcap DPTF|C>X-TRANSFER
        (id:string sender:string receiver:string method:bool)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            ;;1]Ownership
            (ref-DALOS::CAP_EnforceAccountOwnership sender)
            (if (and method (ref-DALOS::UR_AccountType receiver))
                (ref-DALOS::CAP_EnforceAccountOwnership receiver)
                true
            )
            ;;2]Transferability
            (ref-DALOS::UEV_EnforceTransferability sender receiver method)
            ;;3]<id> Pause State and <sender> <receiver> Frozen State
            (ref-DPTF::UEV_PauseState id false)
            (ref-DPTF::UEV_AccountFreezeState id sender false)
            (ref-DPTF::UEV_AccountFreezeState id receiver false)
            ;;4]Transfer Roles Check
            (UEV_MoveRoleCheck id sender receiver)
            (compose-capability (P|SECURE-CALLER))
        )
    )
    ;;4]    MULTI-TRANSFER
    (defcap DPTF|C>MULTI-TRANSFER
        (id-lst:[string] sender:string receiver:string transfer-amount-lst:[decimal] method:bool)
        @event
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                ;;
                (l1:integer (length id-lst))
                (l2:integer (length transfer-amount-lst))
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
                (has-ea:bool (contains ea-id id-lst))
            )
            ;;A]SINGLE VALIDATIONS
            ;;0]General
            (ref-U|LST::UEV_IzUnique id-lst)
            (enforce (= l1 l2) "Invalid Multi Transfer Lists")
            ;;1]Dispo Locker if EA is involved
            (if has-ea
                (UEV_DispoLocker ea-id sender)
                true
            )
            ;;2]Ownership (sender ownership within the DPTF Debit Function)
            (if (and method (ref-DALOS::UR_AccountType receiver))
                (ref-DALOS::CAP_EnforceAccountOwnership receiver)
                true
            )
            ;;3]Transferability
            (ref-DALOS::UEV_EnforceTransferability sender receiver method)
            ;;B]MULTI VALIDATIONS (mapper)
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (id:string (at idx id-lst))
                        )
                        ;;4]<id> Pause State and <sender> <receiver> Frozen State
                        (ref-DPTF::UEV_PauseState id false)
                        (ref-DPTF::UEV_AccountFreezeState id sender false)
                        (ref-DPTF::UEV_AccountFreezeState id receiver false)
                        ;;5]Transfer Role Checker
                        (UEV_MoveRoleCheck id sender receiver)
                    )
                )
                (enumerate 0 (- l2 1))
            )
            (compose-capability (P|SECURE-CALLER))
        )
    )
    ;;5]    BULK-TRANSFER
    (defcap DPTF|C>CLASS-0-BULK (id:string sender:string receiver-lst:[string] transfer-amount-lst:[decimal] iz-it-simple:bool)
        @event
        (if (not iz-it-simple)
            (UEV_MinimumMapperForBulk id transfer-amount-lst)
            true
        )
        (compose-capability (DPTF|C>X-BULK-TRANSFER id sender receiver-lst transfer-amount-lst))
    )
    (defcap DPTF|C>CLASS-0-BULK-UNITY (id:string sender:string receiver-lst:[string] transfer-amount-lst:[decimal] iz-it-simple:bool)
        @event
        (if (not iz-it-simple)
            (UEV_MinimumMapperForBulk id transfer-amount-lst)
            true
        )
        (compose-capability (DPTF|C>X-BULK-TRANSFER id sender receiver-lst transfer-amount-lst))
    )
    (defcap DPTF|C>CLASS-1-BULK (id:string sender:string receiver-lst:[string] transfer-amount-lst:[decimal])
        @event
        (compose-capability (DPTF|C>X-BULK-TRANSFER id sender receiver-lst transfer-amount-lst))
    )
    (defcap DPTF|C>CLASS-2-BULK (id:string sender:string receiver-lst:[string] transfer-amount-lst:[decimal])
        @event
        (UEV_MinimumMapperForBulk id transfer-amount-lst)
        (compose-capability (DPTF|C>X-BULK-TRANSFER id sender receiver-lst transfer-amount-lst))
    )
    (defcap DPTF|C>CLASS-2-BULK-ELITE (id:string sender:string receiver-lst:[string] transfer-amount-lst:[decimal])
        @event
        (UEV_DispoLocker id sender)
        (compose-capability (DPTF|C>X-BULK-TRANSFER id sender receiver-lst transfer-amount-lst))
    )
    (defcap DPTF|C>CLASS-3-BULK-ELITE (id:string sender:string receiver-lst:[string] transfer-amount-lst:[decimal])
        @event
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (min-move:decimal (ref-DPTF::UR_MinMove id))
            )
            (if (!= min-move 0.0)
                (UEV_MinimumMapperForBulk id transfer-amount-lst)
                true
            )
            (UEV_DispoLocker id sender)
            (compose-capability (DPTF|C>X-BULK-TRANSFER id sender receiver-lst transfer-amount-lst))
        )
    )
    ;;
    (defcap DPTF|C>X-BULK-TRANSFER
        (id:string sender:string receiver-lst:[string] transfer-amount-lst:[decimal])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (l1:integer (length receiver-lst))
                (l2:integer (length transfer-amount-lst))
            )
            ;;A]SINGLE VALIDATIONS
            ;;0]General
            (ref-U|LST::UEV_IzUnique receiver-lst)
            (enforce (= l1 l2) "Invalid Bulk Transfer Lists")
            ;;1]<id> Pause State and <sender> Frozen State
            (ref-DPTF::UEV_PauseState id false)
            (ref-DPTF::UEV_AccountFreezeState id sender false)
            ;;B]MULTI VALIDATIONS (mapper)
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (receiver:string (at idx receiver-lst))
                        )
                        ;;1]<receiver> Frozen State
                        (ref-DPTF::UEV_AccountFreezeState id receiver false)
                        ;;2]Transfer Role Checker
                        (UEV_MoveRoleCheck id sender receiver)
                        ;;3]All Receivers must be Standard Ouronet Accounts
                        (ref-DALOS::UEV_EnforceAccountType receiver false)
                    )
                )
                (enumerate 0 (- l2 1))
            )
            (compose-capability (P|SECURE-CALLER))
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
    (defun CT_EmptyCumulator ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )
    ;;
    (defun UDC_GetDispoData:object{UtilityDptfV2.DispoData} (account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (a-id:string (ref-DALOS::UR_AurynID))
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (auryndex:string (at 0 (ref-DPTF::UR_RewardToken ouro-id)))
                (elite-auryndex:string (at 0 (ref-DPTF::UR_RewardToken a-id)))
            )
            {"elite-auryn-amount"   : (ref-DPTF::UR_AccountSupply ea-id account)
            ,"auryndex-value"       : (ref-ATS::URC_Index auryndex)
            ,"elite-auryndex-value" : (ref-ATS::URC_Index elite-auryndex)
            ,"major-tier"           : (ref-DALOS::UR_Elite-Tier-Major account)
            ,"minor-tier"           : (ref-DALOS::UR_Elite-Tier-Minor account)
            ,"ouroboros-precision"  : (ref-DPTF::UR_Decimals ouro-id)}
        )
    )
    (defun UDCx_BulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string sender:string size:integer price:decimal)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (l-dec:decimal (dec size))
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (* l-dec price) sender
                (ref-IGNIS::URC_ZeroGAS id sender ) []
            )
        )
    )
    ;;{5.2}  Compute [UC]
    (defun UC_ContainsEliteAurynz:bool (id-lst:[string])
        (fold
            (lambda
                (acc:bool idx:integer)
                (or acc (URC_AreTrueFungiblesEliteAurynz (at idx id-lst)))
            )
            false
            (enumerate 0 (- (length id-lst) 1))
        )
    )
    (defun UC_BulkRemainders:[decimal] (id:string transfer-amount-lst:[decimal])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (fold
                (lambda
                    (acc:[decimal] idx:integer)
                    (ref-U|LST::UC_AppL acc (at 2 (ref-DPTF::URC_Fee id (at idx transfer-amount-lst))))
                )
                []
                (enumerate 0 (- (length transfer-amount-lst) 1))
            )
        )
    )
    (defun UC_BulkFees:[decimal] (id:string transfer-amount-lst:[decimal])
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (fold
                (lambda
                    (acc:[decimal] idx:integer)
                    (zip (+) acc (ref-DPTF::URC_Fee id (at idx transfer-amount-lst)))
                )
                [0.0 0.0 0.0]
                (enumerate 0 (- (length transfer-amount-lst) 1))
            )
        )
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    (defun URC_MinimumOuro:decimal (account:string)
        @doc "Computes the minimum Negative Ouroboros amount an Account is able to overconsume \
        \ Using the Standard Dispo mechanics"
        (let
            (
                (ref-U|DPTF:module{UtilityDptfV2} U|DPTF)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (dispo-data:object{UtilityDptfV2.DispoData} (UDC_GetDispoData account))
                (max-dispo:decimal (ref-U|DPTF::UC_OuroDispo dispo-data))
                (account-type:bool (ref-DALOS::UR_AccountType account))
            )
            (if account-type
                0.0
                (- 0.0 max-dispo)
            )
        )
    )
    (defun URC_VirtualOuro:decimal (account:string)
        @doc "Computes the Account Virtual Ouro. \
            \ The Virtual Ouro is the maximum Ouro the Account is able to spend"
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ouro:decimal (ref-DPTF::UR_AccountSupply ouro-id account))
                (smart-treasury:string (at 0 (ref-DALOS::UR_DemiurgoiID)))
                (zero:decimal 
                    (if (= account smart-treasury)
                        (ref-DPTF::URC_TreasuryLowestDispo)
                        (URC_MinimumOuro account)
                    )
                ) 
            )
            (+ (abs zero) ouro)
        )
    )
    ;;
    (defun URC_ReceiverAmount:decimal (id:string sender:string receiver:string amount:decimal)
        @doc "Computes the amount the <receiver> gets when transfering DPTFs"
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                ;;
                (tc:integer (at "type" (URC_TransferClasses id sender receiver amount)))
            )
            (if (contains tc [1 2 5])
                amount
                (at 2 (ref-DPTF::URC_Fee id amount))
            )
        )
    )
    (defun URC_UnityTransferIgnisPrice (transfer-amount:decimal)
        @doc "UNITY will only be used with Complex Transfers, as it will have a VTT"
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (if (<= transfer-amount 10.0) (ref-IGNIS::UC_IgnisLeg "tier-small") 0.0)
        )
    )
    (defun URC_TransferClasses:object{TrueFungibleTransferV4.TransferClass}
        (id:string sender:string receiver:string amount:decimal)
        @doc "Computes the Transfer Class \
        \ Class 1   : [DPTF|C>CLASS-1-TRANSFER]         [1]     Simple (T)\
        \           : [DPTF|C>CLASS-1-TRANSFER-UNITY]   [2]     Free Unity (T) \
        \ Class 2   : [DPTF|C>CLASS-2-TRANSFER]         [3]     Complex (T + F) \
        \           : [DPTF|C>CLASS-2-TRANSFER-UNITY]   [4]     Unity (T + F) \
        \           : [DPTF|C>CLASS-2-TRANSFER-ELITE]   [5]     Free Elite (T + U) \
        \ Class 3   : [DPTF|C>CLASS-3-TRANSFER-ELITE]   [6]     Elite (T + F + U)"
        (let
            (
                (iz-simple-transfer:bool (URC_IzSimpleTransfer id sender receiver amount))
                (are-e:bool (URC_AreTrueFungiblesEliteAurynz id))
                (iz-un:bool (URC_IzTrueFungibleUnity id))
                (output-type:integer
                    (if iz-simple-transfer
                        (if are-e 5 (if iz-un 2 1))
                        (if are-e 6 (if iz-un 4 3))
                    )
                )
            )
            {"type"         : output-type
            ,"iz-it-simple" : iz-simple-transfer}
        )
    )
    (defun URC_IzSimpleTransfer:bool (id:string sender:string receiver:string amount:decimal)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                ;;
                (fee-toggle:bool (ref-DPTF::UR_FeeToggle id))
                (fee-promile:decimal (ref-DPTF::UR_FeePromile id))
                (fee-unlocks:integer (ref-DPTF::UR_FeeUnlocks id))
            )
            (cond
                ((not fee-toggle) true)
                ((and (= fee-promile 0.0) (= fee-unlocks 0)) true)
                ((and (= fee-promile -1.0) (< amount 10.0)) true)
                ((ref-DPTF::UR_AccountRoleFeeExemption id sender) true)
                ((ref-DPTF::UR_AccountRoleFeeExemption id receiver) true)
                false
            )
        )
    )
    (defun URC_TransferClassesForBulk:object{TrueFungibleTransferV4.TransferClass}
        (id:string sender:string transfer-amount-lst:[decimal])
        @doc "Computes the Bulk Transfer Class, assuming Elite Auryns will never have VTT \
        \ Class 0   : VTT (Volumetric Transfer Tax) Class \
        \           : [DPTF|C>CLASS-0-BULK]             [1]     (T + vF) Variable Fee \
        \           : [DPTF|C>CLASS-0-BULK-UNITY]       [2]     (T + vF) Variable Fee Unity \
        \ Class 1   : [DPTF|C>CLASS-1-BULK]             [3]     (T) No Fee \
        \ Class 2   : [DPTF|C>CLASS-2-BULK]             [4]     (T + F) With Fee \
        \           : [DPTF|C>CLASS-2-BULK-ELITE]       [5]     (T + U) No Fee + Update Elite \
        \ Class 3   : [DPTF|C>CLASS-3-BULK-ELITE]       [6]     (T + F + U) With Fee + Update"
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                ;;
                (iz-simple-transfer-for-bulk:bool 
                    (URC_IzSimpleTransferForBulk id sender transfer-amount-lst)
                )
                (are-e:bool (URC_AreTrueFungiblesEliteAurynz id))
                (fee-promile:decimal (ref-DPTF::UR_FeePromile id))
                (iz-un:bool (URC_IzTrueFungibleUnity id))
                (not-vtt:bool (not (= -1.0 fee-promile)))
                (vtt-type:integer (if iz-un 2 1))
                ;;
                (output-type:integer
                    (if iz-simple-transfer-for-bulk
                        (if are-e 5 (if not-vtt 3 vtt-type))
                        (if are-e 6 (if not-vtt 4 vtt-type))
                    )
                )
            )
            {"type"         : output-type
            ,"iz-it-simple" : iz-simple-transfer-for-bulk}
        )
    )
    (defun URC_IzSimpleTransferForBulk:bool (id:string sender:string transfer-amount-lst:[decimal])
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                ;;
                (fee-toggle:bool (ref-DPTF::UR_FeeToggle id))
                (fee-promile:decimal (ref-DPTF::UR_FeePromile id))
                (fee-unlocks:integer (ref-DPTF::UR_FeeUnlocks id))
            )
            (or 
                (cond
                    ((not fee-toggle) true)
                    ((and (= fee-promile 0.0) (= fee-unlocks 0)) true)
                    ((ref-DPTF::UR_AccountRoleFeeExemption id sender) true)
                    false
                ) 
                (fold
                    (lambda
                        (acc:[bool] amount:decimal)
                        (or acc
                            (and (= fee-promile -1.0) (< amount 10.0))
                        )
                    )
                    false
                    transfer-amount-lst
                )
            )
        )
    )
    ;;
    (defun URC_IzTrueFungibleEliteAuryn:bool (id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
            )
            (if (= id ea-id) true false)
        )
    )
    (defun URC_IzTrueFungibleUnity:bool (id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (u-id:string (ref-DALOS::UR_UnityID))
            )
            (if (= id u-id) true false)
        )
    )
    (defun URC_AreTrueFungiblesEliteAurynz:bool (id:string)
        @doc "Is <id> an Elite-Auryn TRUE-fungible -- the token itself, or its frozen or \
            \ reservation counterpart? \
            \ \
            \ BAR IS EXCLUDED FIRST, AND THIS IS THE SECOND COPY OF A FIX (2026-12-25). \
            \ `ELITE::URC_IzIdEA` was given exactly this guard on 2026-12-23 after the raw \
            \ `contains` answered TRUE for BAR -- and therefore for every \"this slot is unset\" \
            \ sentinel in the system. This predicate had the identical fault and did not get the \
            \ fix, because nothing connected the two copies. Live, `rea` IS BAR, so before this \
            \ line the function answered TRUE for `id = BAR`. No live caller passes BAR, which is \
            \ why it was never seen -- the same thing that was true of the first copy until a \
            \ measurement found it. \
            \ \
            \ TWO COPIES OF A PREDICATE IS THE DEFECT; the guard is only the symptom. Prefer \
            \ `ELITE::URC_IzIdEA` in new code -- it covers all SIX buckets rather than three."
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
                (fea:string (ref-DPTF::UR_Frozen ea-id))
                (rea:string (ref-DPTF::UR_Reservation ea-id))
                ;;BLESSED, added 2026-12-25. It belongs HERE and not in the DPOF half because the
                ;;`B|` sibling is a TRUE fungible -- `UR_Blessing` is declared on DPTF, next to
                ;;`UR_Frozen` and `UR_Reservation`, while vesting/sleeping/hibernation resolve to
                ;;DPOF tokens and are outside this predicate's remit by construction.
                ;;`VST::C_Bless` leg 3 is a `TFT::C_Transfer` of `B|dptf`, so without this term
                ;;THIS MODULE did not recognise the token it was being asked to move.
                (bea:string (ref-DPTF::UR_Blessing ea-id))
            )
            (and (!= id BAR) (contains id [ea-id fea rea bea]))
        )
    )
    ;;
    (defun URCx_CPF_RT-RBT:[decimal] (id:string native-fee-amount:decimal)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (rt-ats-pairs:[string] (ref-DPTF::UR_RewardToken id))
                (rbt-ats-pairs:[string] (ref-DPTF::UR_RewardBearingToken id))
                (length-rt:integer (length rt-ats-pairs))
                (length-rbt:integer (length rbt-ats-pairs))
                (rt-boolean:[bool] (URCx_NFR-Boolean_RT-RBT id rt-ats-pairs true))
                (rbt-boolean:[bool] (URCx_NFR-Boolean_RT-RBT id rbt-ats-pairs false))
                (rt-milestones:integer (length (ref-U|LST::UC_Search rt-boolean true)))
                (rbt-milestones:integer (length (ref-U|LST::UC_Search rbt-boolean true)))
                (milestones:integer (+ rt-milestones rbt-milestones))
            )
            (if (!= milestones 0)
                (let
                    (
                        (truths:[bool] (+ rt-boolean rbt-boolean))
                        (split-with-truths:[decimal] (URCx_BooleanDecimalCombiner id native-fee-amount milestones truths))
                    )
                    (if (!= rt-milestones 0)
                        (let
                            (
                                (credit-sum:decimal
                                    (fold
                                        (lambda
                                            (acc:decimal index:integer)
                                            (if (at index rt-boolean)
                                                (do
                                                    (ref-ATS::XE_UpdateRUR (at index rt-ats-pairs) id 1 true (at index split-with-truths))
                                                    (+ acc (at index split-with-truths))
                                                )
                                                acc
                                            )
                                        )
                                        0.0
                                        (enumerate 0 (- (length rt-ats-pairs) 1))
                                    )
                                )
                            )
                            (if (= credit-sum 0.0)
                                [0.0 0.0 native-fee-amount]
                                [0.0 credit-sum (- native-fee-amount credit-sum)]
                            )
                        )
                        [0.0 0.0 native-fee-amount]
                    )
                )
                [native-fee-amount 0.0 0.0]
            )
        )
    )
    (defun URCx_CPF_RBT:decimal (id:string native-fee-amount:decimal)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ats-pairs:[string] (ref-DPTF::UR_RewardBearingToken id))
                (ats-pairs-bool:[bool] (URCx_NFR-Boolean_RT-RBT id ats-pairs false))
                (milestones:integer (length (ref-U|LST::UC_Search ats-pairs-bool true)))
            )
            (if (!= milestones 0)
                0.0
                native-fee-amount
            )
        )
    )
    (defun URCx_CPF_RT:decimal (id:string native-fee-amount:decimal)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ats-pairs:[string] (ref-DPTF::UR_RewardToken id))
                (ats-pairs-bool:[bool] (URCx_NFR-Boolean_RT-RBT id ats-pairs true))
                (milestones:integer (length (ref-U|LST::UC_Search ats-pairs-bool true)))
            )
            (if (!= milestones 0)
                (let
                    (
                        (rt-split-with-boolean:[decimal] (URCx_BooleanDecimalCombiner id native-fee-amount milestones ats-pairs-bool))
                        (number-of-zeroes:integer (length (ref-U|LST::UC_Search rt-split-with-boolean 0.0)))
                    )
                    (map
                        (lambda
                            (index:integer)
                            (if (at index ats-pairs-bool)
                                (ref-ATS::XE_UpdateRUR (at index ats-pairs) id 1 true (at index rt-split-with-boolean))
                                true
                            )
                        )
                        (enumerate 0 (- (length ats-pairs) 1))
                    )
                    0.0
                )
                native-fee-amount
            )
        )
    )
    (defun URCx_NFR-Boolean_RT-RBT:[bool] (id:string ats-pairs:[string] rt-or-rbt:bool)
        @doc "Makes a [bool] using RT or RBT <nfr> values from a list of ATS Pair"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (fold
                (lambda
                    (acc:[bool] index:integer)
                    (if rt-or-rbt
                        (if (ref-ATS::UR_SingleRewardTokenNFR (at index ats-pairs) id)
                            (ref-U|LST::UC_AppL acc true)
                            (ref-U|LST::UC_AppL acc false)
                        )
                        (if (ref-ATS::UR_ColdNativeFeeRedirection (at index ats-pairs))
                            (ref-U|LST::UC_AppL acc true)
                            (ref-U|LST::UC_AppL acc false)
                        )
                    )
                )
                []
                (enumerate 0 (- (length ats-pairs) 1))
            )
        )
    )
    (defun URCx_BooleanDecimalCombiner:[decimal] (id:string amount:decimal milestones:integer boolean:[bool])
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (prec:integer (ref-DPTF::UR_Decimals id))
            )
            (ref-U|ATS::UCv_SplitBalanceWithBooleans prec amount milestones boolean)
        )
    )
    ;;
    (defun URCi_SmallTransmuteCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string transmuter:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisLeg "tier-small") transmuter
                (ref-IGNIS::URC_IsVirtualGasZeroAbsolutely id) []
            )
        )
    )
    (defun URCi_LargeTransmuteCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string transmuter:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisLeg "tier-medium") transmuter
                (ref-IGNIS::URC_IsVirtualGasZeroAbsolutely id) []
            )
        )
    )
    (defun URCi_Transmute:object{IgnisCollectorV4.OutputCumulator}
        (id:string transmuter:string)
        @doc "Cost single-source for C_Transmute — the same class choice C_Transmute makes: \
            \ Elite-Auryn transmute bills the Large (ignis|medium) rail, else the Small \
            \ (ignis|small) rail. Consumed by INFO (C_Transmute already returns this cumulator)."
        (if (URC_IzTrueFungibleEliteAuryn id)
            (URCi_LargeTransmuteCumulator id transmuter)
            (URCi_SmallTransmuteCumulator id transmuter)
        )
    )
    (defun URCi_ClearDispo:object{IgnisCollectorV4.OutputCumulator}
        (account:string)
        @doc "Cost single-source for C_ClearDispo — pure re-derivation of the 5-leg concat: \
            \ (conditional EA freeze) + EA WipeSlim + (conditional EA unfreeze) + Auryn burn + \
            \ Ouroboros burn. Freeze legs are EOC when the EA account is already frozen."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                ;;
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (a-id:string (ref-DALOS::UR_AurynID))
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
                (ats-sc:string (ref-DALOS::GOV|ATS|SC_NAME))
                (frozen-state:bool (ref-DPTF::UR_AccountFrozenState ea-id account))
                (toggle-leg:object{IgnisCollectorV4.OutputCumulator}
                    (if (not frozen-state) (ref-DPTF::URCi_ToggleFreezeAccount ea-id) EOC)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    toggle-leg
                    (ref-DPTF::URCi_WipeSlim ea-id)
                    toggle-leg
                    (ref-DPTF::URCi_Burn a-id ats-sc)
                    (ref-DPTF::URCi_Burn ouro-id ats-sc)
                ]
                []
            )
        )
    )
    ;;
    (defun URCi_UnityTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (sender:string receiver:string amount:decimal)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (price:decimal
                    (if (< amount 10.0)
                        (ref-IGNIS::UC_IgnisLeg "tier-smallest")
                        0.0
                    )
                )
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                price sender
                (ref-IGNIS::URC_ZeroEliteGAZ sender receiver) []
            )
        )
    )
    ;;
    (defun URCi_Transfer:object{IgnisCollectorV4.OutputCumulator}
        (id:string sender:string receiver:string transfer-amount:decimal)
        @doc "Pure cost of a single C_Transfer, keyed on the SAME inputs C_Transfer takes: \
            \ compute the transfer class then dispatch via URCi_TransferCumulator. Lets \
            \ composers (e.g. ATSU URCi_Coil) total transfer cost WITHOUT performing the \
            \ transfer — the flavor-B preview counterpart of C_Transfer's billed cost."
        (URCi_TransferCumulator
            (at "type" (URC_TransferClasses id sender receiver transfer-amount))
            id sender receiver
        )
    )
    (defun URCi_TransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (type:integer id:string sender:string receiver:string)
        (cond
            ((contains type [1 2]) (URCi_SmallTransferCumulator id sender receiver))
            ((contains type [3 4 5]) (URCi_MediumTransferCumulator id sender receiver))
            ((= type 6) (URCi_LargeTransferCumulator sender receiver))
            EOC
        )
    )
    (defun URCi_SmallTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string sender:string receiver:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisLeg "tier-smallest")  sender
                (ref-IGNIS::URC_ZeroGAZ id sender receiver) []
            )
        )
    )
    (defun URCi_MediumTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string sender:string receiver:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisLeg "tier-small") sender
                (ref-IGNIS::URC_ZeroGAZ id sender receiver) []
            )
        )
    )
    (defun URCi_LargeTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (sender:string receiver:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisLeg "tier-medium") sender
                (ref-IGNIS::URC_ZeroEliteGAZ sender receiver) []
            )
        )
    )
    ;;Multi
    (defun URCi_MultiTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id-lst:[string] sender:string receiver:string transfer-amount-lst:[decimal])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (l:integer (length id-lst))
                (folded-obj:[object{IgnisCollectorV4.OutputCumulator}]
                    (fold
                        (lambda
                            (acc:[object{IgnisCollectorV4.OutputCumulator}] idx:integer)
                            (let
                                (
                                    (id:string (at idx id-lst))
                                    (transfer-amount:decimal (at idx transfer-amount-lst))
                                    (what-type:integer (at "type" (URC_TransferClasses id sender receiver transfer-amount)))
                                    (ico:object{IgnisCollectorV4.OutputCumulator}
                                        (URCi_TransferCumulator what-type id sender receiver)
                                    )
                                )
                                (ref-U|LST::UC_AppL acc ico)
                            )
                        )
                        []
                        (enumerate 0 (- l 1))
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators folded-obj [])
        )
    )
    ;;Bulk
    (defun URCi_MultiBulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id-lst:[string] sender:string receiver-array:[[string]] transfer-amount-array:[[decimal]])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (l:integer (length id-lst))
                (folded-obj:[object{IgnisCollectorV4.OutputCumulator}]
                    (fold
                        (lambda
                            (acc:[object{IgnisCollectorV4.OutputCumulator}] idx:integer)
                            (ref-U|LST::UC_AppL acc
                                (URCi_BulkTransferCumulator
                                    (at idx id-lst)
                                    sender
                                    (at idx receiver-array)
                                    (at idx transfer-amount-array)
                                )
                            )
                        )
                        []
                        (enumerate 0 (- l 1))
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators folded-obj [])
        )
    )
    (defun URCi_BulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string sender:string receiver-lst:[string] transfer-amount-lst:[decimal])
        (let
            (
                (what-type:integer (at "type" (URC_TransferClassesForBulk id sender transfer-amount-lst)))
                (size:integer (length receiver-lst))
            )
            (cond
                ((contains what-type [1 4 5]) (URCi_ComplexBulkTransferCumulator id sender size))
                ((= what-type 2) (URCi_UnityBulkTransferCumulator sender receiver-lst transfer-amount-lst))
                ((= what-type 3) (URCi_SimpleBulkTransferCumulator id sender size))
                ((= what-type 6) (URCi_EliteBulkTransferCumulator id sender size))
                EOC
            )
        )
    )
    ;;
    (defun URCi_UnityBulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (sender:string receiver-lst:[string] transfer-amount-lst:[decimal])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (l:integer (length receiver-lst))
                (folded-obj:[object{IgnisCollectorV4.OutputCumulator}]
                    (fold
                        (lambda
                            (acc:[object{IgnisCollectorV4.OutputCumulator}] idx:integer)
                            (let
                                (
                                    (transfer-amount:decimal (at idx transfer-amount-lst))
                                    (receiver:string (at idx receiver-lst))
                                    (ico:object{IgnisCollectorV4.OutputCumulator}
                                        (URCi_UnityTransferCumulator sender receiver transfer-amount)
                                    )
                                )
                                (ref-U|LST::UC_AppL acc ico)
                            )
                        )
                        []
                        (enumerate 0 (- l 1))
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators folded-obj [])
        )
    )
    (defun URCi_SimpleBulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string sender:string size:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (UDCx_BulkTransferCumulator id sender size (ref-IGNIS::UC_IgnisLeg "tier-smallest"))
        )
    )
    (defun URCi_ComplexBulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string sender:string size:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (UDCx_BulkTransferCumulator id sender size (ref-IGNIS::UC_IgnisLeg "tier-small"))
        )
    )
    (defun URCi_EliteBulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string sender:string size:integer)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (UDCx_BulkTransferCumulator id sender size (ref-IGNIS::UC_IgnisLeg "tier-medium"))
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    ;;
    (defun UEV_MinimumMapperForBulk
        (id:string transfer-amount-lst:[decimal])
        (map
            (lambda
                (idx:integer)
                (UEV_Minimum id (at idx transfer-amount-lst))
            )
            (enumerate 0 (- (length transfer-amount-lst) 1))
        )
    )
    (defun UEV_IgnisTransmuteMinimum (id:string amount:decimal)
        @doc "Floor for transmuting the IGNIS DPTF: at least CT_IGNIS_TRANSMUTE_MINIMUM. Applies \
            \ ONLY to the gas id -- every other DPTF transmutes as before. See the constant for \
            \ why an operation that costs nothing still needs a minimum."
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (if (= id (ref-DALOS::UR_IgnisID))
                (enforce (>= amount CT_IGNIS_TRANSMUTE_MINIMUM)
                    (format "Transmuting IGNIS requires at least {} -- it is gas-station sponsored and costs no IGNIS, so a floor is what stops it being a free transaction pump" [CT_IGNIS_TRANSMUTE_MINIMUM]))
                true
            )
        )
    )
    (defun UEV_Minimum (id:string amount:decimal)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (min-move-read:decimal (ref-DPTF::UR_MinMove id))
                (precision:integer (ref-DPTF::UR_Decimals id))
                (min-move:decimal
                    (if (= min-move-read -1.0)
                        (floor (/ 1.0 (^ 10.0 (dec precision))) precision)
                        min-move-read
                    )
                )
            )
            (enforce (>= amount min-move) (format "{} is not a valid {} min move amount" [amount id]))
        )
    )
    (defun UEV_DispoLocker (id:string account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (type:bool (ref-DALOS::UR_AccountType account))
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
                (ouro-amount:decimal (ref-DALOS::UR_TF_AccountSupply account true))
            )
            (if (and (= id ea-id) (not type))
                (enforce (not (< ouro-amount 0.0)) "When Account has negative OURO, Elite-Auryn is dispo-locked and cannot be moved")
                true
            )
        )
    )
    (defun UEV_MoveRoleCheck (id:string sender:string receiver:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (verum-five:[string] (ref-DPTF::UR_Verum5 id))
                (lvf:integer (length verum-five))
                (transfer-roles:integer
                    (if (and (= lvf 1) (= verum-five [BAR]))
                        0 lvf
                    )
                )
                (are-transfer-roles-active:bool (if (> transfer-roles 0) true false))
                (ss:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sr:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
                (allow:string (format "{} Transfer from {} to {} is allowed" [TF ss sr]))
            )
            (if are-transfer-roles-active
                (let
                    (
                        (ouroboros:string OUROBOROS|SC_NAME)
                        (dalos:string DALOS|SC_NAME)
                        ;;
                        (sender-transfer-role:bool (ref-DPTF::UR_AccountRoleTransfer id sender))
                        (receiver-transfer-role:bool (ref-DPTF::UR_AccountRoleTransfer id receiver))
                    )
                    (enforce-one
                        (format "Incompatible Transfer Roles from {} to {}" [ss sr])
                        [
                            (enforce sender-transfer-role (format "Incompatible Transfer Role for Sender {}" [ss]))
                            (enforce receiver-transfer-role (format "Incompatible Transfer Role for Receiver {}" [sr]))
                        ]
                    )
                )
                allow
            )
        )
    )
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;Protection: Class 3 — Custom: DPTF|C>X-TRANSMUTE
    (defun XI_Transmute (id:string transmuter:string transmute-amount:decimal)
        (require-capability (DPTF|C>X-TRANSMUTE id transmuter transmute-amount))
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (dispo-data:object{UtilityDptfV2.DispoData} (UDC_GetDispoData transmuter))
            )
            (ref-DPTF::XB_DebitTrueFungible id transmuter transmute-amount dispo-data false)
            (XI_CreditPrimaryFee id transmute-amount false)
        )
    )
    ;;
    ;;Protection: Class 3 — Custom: DPTF|C>X-TRANSFER
    (defun XI_SimpleTransfer (id:string sender:string receiver:string transfer-amount:decimal method:bool)
        (require-capability (DPTF|C>X-TRANSFER id sender receiver method))
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (dispo-data:object{UtilityDptfV2.DispoData} (UDC_GetDispoData sender))
            )
            (ref-DPTF::XB_DebitTrueFungible id sender transfer-amount dispo-data false)
            (ref-DPTF::XB_CreditTrueFungible id receiver transfer-amount)
        )
    )
    ;;Protection: Class 3 — Custom: DPTF|C>X-TRANSFER
    (defun XI_ComplexTransfer (id:string sender:string receiver:string transfer-amount:decimal method:bool)
        (require-capability (DPTF|C>X-TRANSFER id sender receiver method))
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (dispo-data:object{UtilityDptfV2.DispoData} (UDC_GetDispoData sender))
            )
            (ref-DPTF::XB_DebitTrueFungible id sender transfer-amount dispo-data false)
            (XI_ComplexCredit id receiver transfer-amount)
        )
    )
    ;;Protection: Class 1 — Innate protection offered by XI_CreditPrimaryFee,
    ;;Protection:          XB_CreditTrueFungible, XE_UpdateFeeVolume
    (defun XI_ComplexCredit (id:string receiver:string transfer-amount:decimal)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (dalos:string DALOS|SC_NAME)
                (fees:[decimal] (ref-DPTF::URC_Fee id transfer-amount))
                (primary-fee:decimal (at 0 fees))
                (secondary-fee:decimal (at 1 fees))
                (remainder:decimal (at 2 fees))
            )
            (if (!= primary-fee 0.0)
                (XI_CreditPrimaryFee id primary-fee true)
                true
            )
            (if (!= secondary-fee 0.0)
                (do
                    (ref-DPTF::XB_CreditTrueFungible id dalos secondary-fee)
                    (ref-DPTF::XE_UpdateFeeVolume id secondary-fee false)
                )
                true
            )
            (ref-DPTF::XB_CreditTrueFungible id receiver remainder)
        )
    )
    ;;Protection: Class 1 — Innate protection offered by XI_DirectUpdateEliteAccount
    (defun XI_DynamicUpdateEliteAccount (account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (type:bool (ref-DALOS::UR_AccountType account))
            )
            (if (not type)
                (XI_DirectUpdateEliteAccount account)
                true
            )
        )
    )
    ;;Protection: Class 1 — Innate protection offered by XE_UpdateElite
    (defun XI_DirectUpdateEliteAccount (account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-ELITE:module{EliteV3} ELITE)
                (elite-aurynz:decimal (ref-ELITE::URC_EliteAurynzSupply account))
            )
            (ref-DALOS::XE_UpdateElite account elite-aurynz)
        )
    )
    ;;
    ;;Protection: Class 2 — SECURE
    (defun XI_BulkCredit
        (id:string receiver-lst:[string] transfer-amount-lst:[decimal] complexity:bool elite:bool)
        (require-capability (SECURE))
        (let
            (
                (size:integer (length receiver-lst))
            )
            (if (not complexity)
                (do
                    (XI_BulkCreditAmounts id receiver-lst transfer-amount-lst)
                    (if elite (XI_BulkUpdateElite receiver-lst) true)
                )
                (let
                    (
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                        (dalos:string DALOS|SC_NAME)
                        (fees:[decimal] (UC_BulkFees id transfer-amount-lst))
                        (primary-fee:decimal (at 0 fees))
                        (secondary-fee:decimal (at 1 fees))
                        (bulk-remainders:[decimal] (UC_BulkRemainders id transfer-amount-lst))
                    )
                    (if (!= primary-fee 0.0)
                        (XI_CreditPrimaryFee id primary-fee true)
                        true
                    )
                    (if (!= secondary-fee 0.0)
                        (do
                            (ref-DPTF::XB_CreditTrueFungible id dalos secondary-fee)
                            (ref-DPTF::XE_UpdateFeeVolume id secondary-fee false)
                        )
                        true
                    )
                    (XI_BulkCreditAmounts id receiver-lst bulk-remainders)
                    (if elite (XI_BulkUpdateElite receiver-lst) true)
                )
            )
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_BulkCreditAmounts (id:string receiver-lst:[string] amounts:[decimal])
        (require-capability (SECURE))
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (map
                (lambda
                    (idx:integer)
                    (ref-DPTF::XB_CreditTrueFungible id (at idx receiver-lst) (at idx amounts))
                )
                (enumerate 0 (- (length receiver-lst) 1))
            )
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_BulkUpdateElite (receiver-lst:[string])
        (require-capability (SECURE))
        (map
            (lambda
                (idx:integer)
                (XI_DirectUpdateEliteAccount (at idx receiver-lst))
            )
            (enumerate 0 (- (length receiver-lst) 1))
        )
    )
    ;;  [Aux Credit-Primary-Fee]
    ;;Protection: Class 3 — Custom: P|TFT|CALLER
    (defun XI_CreditPrimaryFee (id:string pf:decimal native:bool)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (rt:bool (ref-DPTF::URC_IzRT id))
                (rbt:bool (ref-DPTF::URC_IzRBT id))
                (target:string (ref-DPTF::UR_FeeTarget id))
            )
            ;;THE WRAPPED-UNITY BRANCH, AND IT COMES FIRST because Unity is neither an RT
            ;;nor an RBT and would otherwise fall through to the plain credit below.
            ;;
            ;;BURN HERE, SETTLE NATIVELY THERE. The fee is taken in the WRAPPED token and
            ;;burned, so the Ouronet-side supply falls by <pf>. UNITY's backing konto is then
            ;;over-collateralised by exactly that, and `XE_SettleWrappedFee` moves the excess
            ;;to wherever a native Unity fee of the same size would go -- the vault on the home
            ;;chain, the escrow elsewhere. Supply falls, backing falls, the peg holds, and
            ;;nothing was ever unwrapped.
            ;;
            ;;WHICH IS THE POINT: unwrapping would have needed LIQUID, module 12, and this is
            ;;module 09. Burn-and-settle needs only UNITY, which deploys before Core.
            ;;
            ;;ONE BRANCH COVERS EVERY ROUTE. This function is reached by `XI_ComplexCredit`
            ;;(single transfer), the bulk credit block, and the transmute path -- so single,
            ;;bulk and transmute all settle identically and there is no second site to keep in
            ;;step.
            ;;
            ;;`UR_UnityID` IS BAR UNTIL THE TOKEN IS ISSUED, and a BAR id matches nothing, so
            ;;this branch is inert on a chain where Unity does not exist yet. It does not need
            ;;a separate "is it configured" test.
            (if (= id (ref-DALOS::UR_UnityID))
                (let
                    (
                        (ref-wrap:module{stoa-ns.UnityWrapV1} stoa-ns.UNITY)
                    )
                    (XI_CPF_BurnFee id target pf)
                    ;;`P|TFT|CALLER` IS WHAT SATISFIES UNITY'S GATE -- registered by
                    ;;`P|A_DefineUnity`. Acquired here rather than inherited, because nothing
                    ;;on a DPTF transfer's call stack carries a guard UNITY knows.
                    (with-capability (P|TFT|CALLER)
                        (ref-wrap::XE_SettleWrappedFee pf)
                    )
                )
            (if (and rt rbt)
                (let
                    (
                        (v:[decimal] (URCx_CPF_RT-RBT id pf))
                        (v1:decimal (at 0 v))
                        (v2:decimal (at 1 v))
                        (v3:decimal (at 2 v))
                    )
                    (XI_CPF_StillFee id target v1)
                    (XI_CPF_CreditFee id target v2)
                    (XI_CPF_BurnFee id target v3)
                )
                (if rt
                    (let
                        (
                            (v1:decimal (URCx_CPF_RT id pf))
                            (v2:decimal (- pf v1))
                        )
                        (XI_CPF_StillFee id target v1)
                        (XI_CPF_CreditFee id target v2)
                    )
                    (if rbt
                        (let
                            (
                                (v1:decimal (URCx_CPF_RBT id pf))
                                (v2:decimal (- pf v1))
                            )
                            (XI_CPF_StillFee id target v1)
                            (XI_CPF_BurnFee id target v2)
                        )
                        (ref-DPTF::XB_CreditTrueFungible id target pf)
                    )
                )
            ))
            (if native
                (ref-DPTF::XE_UpdateFeeVolume id pf true)
                true
            )
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_CPF_StillFee (id:string target:string still-fee:decimal)
        (require-capability (SECURE))
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (if (!= still-fee 0.0)
                (ref-DPTF::XB_CreditTrueFungible id target still-fee)
                true
            )
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_CPF_BurnFee (id:string target:string burn-fee:decimal)
        (require-capability (SECURE))
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (if (!= burn-fee 0.0)
                (ref-DPTF::XBv_UpdateSupply id burn-fee false)
                true
            )
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_CPF_CreditFee (id:string target:string credit-fee:decimal)
        (require-capability (SECURE))
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ats:string (ref-ATS::GOV|ATS|SC_NAME))
            )
            (if (!= credit-fee 0.0)
                (ref-DPTF::XB_CreditTrueFungible id ats credit-fee)
                true
            )
        )
    )
    ;;{5.7}  User [A/C]
    ;;
    ;;Clear Dispo
    (defun C_ClearDispo:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string)
        @doc "Settles <executee>'s OURO dispo (a negative OURO balance) by force-converting \
            \ 2.5x its Elite-Auryn equivalent, then zeroing the debt. \
            \ \
            \ Executor: ENFORCED DIRECTLY in DPTF|C>CLEAR-DISPO, and so is <executee> when the \
            \ two differ -- clearing a dispo SPENDS the executee's Elite-Auryn, so a foreign \
            \ clear needs both signatures. The self case (executor = executee, the Talos \
            \ DPTF|C_ClearDispo wrapper) enforces once; the foreign case (DPTF|C_ClearDispoForeign) \
            \ is the stranded-owner recipe: the executee hands their key to a friend who \
            \ executes for them. (patron/executor canon 2.2.)"
        (P|UEV_IMC)
        (with-capability (DPTF|C>CLEAR-DISPO executor executee)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-ATS:module{AutostakeV4} ATS)
                    ;;
                    (ouro-id:string (ref-DALOS::UR_OuroborosID))
                    (a-id:string (ref-DALOS::UR_AurynID))
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                    (ouro-amount:decimal (abs (ref-DPTF::UR_AccountSupply ouro-id executee)))
                    ;;#58L fix: removed the dead `account-ea-supply` binding (bound, never
                    ;;referenced anywhere in the function body). No functional change.
                    (frozen-state:bool (ref-DPTF::UR_AccountFrozenState ea-id executee))
                    ;;
                    (auryndex:string (at 0 (ref-DPTF::UR_RewardToken ouro-id)))
                    (elite-auryndex:string (at 0 (ref-DPTF::UR_RewardToken a-id)))
                    (auryndex-value:decimal (ref-ATS::URC_Index auryndex))
                    (elite-auryndex-value:decimal (ref-ATS::URC_Index elite-auryndex))
                    ;;
                    (o-prec:integer (ref-DPTF::UR_Decimals ouro-id))
                    (a-prec:integer (ref-DPTF::UR_Decimals a-id))
                    (ea-prec:integer (ref-DPTF::UR_Decimals ea-id))
                    ;;
                    (burn-auryn-amount:decimal (floor (/ ouro-amount auryndex-value) a-prec))
                    (burn-elite-auryn-amount:decimal (floor (/ burn-auryn-amount elite-auryndex-value) ea-prec))
                    (total-ea:decimal (floor (* burn-elite-auryn-amount 2.5) ea-prec))
                    (ats-sc:string (ref-DALOS::GOV|ATS|SC_NAME))
                    ;;
                    ;;Ignis Cumulation
                    (ico1:object{IgnisCollectorV4.OutputCumulator}
                        (if (not frozen-state)
                            (ref-DPTF::C_ToggleFreezeAccount patron (ref-DPTF::UR_Konto ea-id) executee ea-id true)
                            EOC
                        )
                    )
                    (ico2:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DPTF::C_WipeSlim patron (ref-DPTF::UR_Konto ea-id) executee ea-id total-ea)
                    )
                    ;;#28M fix: only unfreeze if this function was the one that froze it (mirrors
                    ;;ico1's own condition) - otherwise a pre-existing, unrelated freeze on this
                    ;;executee gets silently lifted by ClearDispo.
                    (ico3:object{IgnisCollectorV4.OutputCumulator}
                        (if (not frozen-state)
                            (ref-DPTF::C_ToggleFreezeAccount patron (ref-DPTF::UR_Konto ea-id) executee ea-id false)
                            EOC
                        )
                    )
                    (ico4:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DPTF::C_Burn patron ats-sc a-id burn-auryn-amount)
                    )
                    (ico5:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DPTF::C_Burn patron ats-sc ouro-id ouro-amount)
                    )
                )
            ;;1] Freeze EA on executee
                ;;via ico1
            ;;2] Partial Wipe EA on executee
                ;;via ico2
            ;;3] Unfreeze EA on executee
                ;;via ico3
            ;;4] <ATS|SC-NAME> burns <burn-auryn-amount> Auryn amount and decrease Resident Amount by it on <elite-auryndex>
                ;via ico4
                (ref-ATS::XE_UpdateRUR elite-auryndex a-id 1 false burn-auryn-amount)
            ;;5] <ATS|SC-NAME> burns <ouro-amount> OURO amount and decrease Resident Amount by it on <auryndex>
                ;;via ico5
                (ref-ATS::XE_UpdateRUR auryndex ouro-id 1 false ouro-amount)
            ;;6] Finally clears dispo setting OURO <acount> amount to zero
                ;;A dispo IS a negative OURO balance -- the defcap above refuses anything else --
                ;;and <UR_Supply> counts it as negative: the sublimation that opened the dispo
                ;;decremented supply by the very amount it drove the balance below zero. So
                ;;zeroing the balance RETURNS <ouro-amount> to the ledger and supply must follow
                ;;it. Without the second line, ico5's burn is the only supply move in this
                ;;function and it is counted TWICE -- once against ATS's real OURO, once against
                ;;the phantom OURO the dispo represented -- leaving total supply permanently
                ;;BELOW the sum of all balances, by the amount of every dispo ever cleared.
                ;;This is the ONLY one-sided call to DALOS::XB_UpdateBalance in the tree; the
                ;;other four sites are the two halves of a transfer, or DPTF's own dispatch.
                ;;Pinned by RedTeam/[RT-J]_Conservation.repl <<RT-J-001c>>/<<RT-J-001d>>.
                (ref-DALOS::XB_UpdateBalance executee true 0.0)
                (ref-DPTF::XBv_UpdateSupply ouro-id ouro-amount true)
            ;;7] Updating Elite Account and Constructing the Output: Pleasure doing business with you !
                (XI_DirectUpdateEliteAccount executee)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3  ico4 ico5] [])
            )
        )
    )
    ;;Transmute
    (defun C_Transmute:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string transmute-amount:decimal)
        @doc "Convert <transmute-amount> of <id> out of <executor>'s balance and into the \
            \ protocol's primary fee pool. \
            \ \
            \ Executor: ENFORCED INDIRECTLY, by the debit that is this operation's own first act \
            \ -- XI_Transmute -> DPTF::XB_DebitTrueFungible -> DPTF|C>DEBIT -> \
            \ CAP_EnforceAccountOwnership. No executee. (patron/executor canon 2.2, indirect \
            \ route named.) \
            \ \
            \ What the operation IS: a DEBIT plus XI_CreditPrimaryFee, which is exactly \
            \ what a collected fee does. That equivalence is the point: transmuting is how a \
            \ holder gives value to the protocol voluntarily. \
            \ \
            \ TRANSMUTING THE IGNIS DPTF IS THE IGNIS DONATION, and it has three properties that \
            \ only make sense read together -- they live in three different files, so this \
            \ paragraph is where they are written down as one thing: \
            \ \
            \   1. it costs NO IGNIS. URC_IsVirtualGasZeroAbsolutely zeroes the leg when the id \
            \      IS the gas id, so the 101-IGNIS price on DPTF|C_Transmute does not apply. \
            \      Charging IGNIS to donate IGNIS would be absurd. \
            \   2. its minimum is 25, not the 1000 min-move. Transmute is not a transfer and \
            \      never calls UEV_Minimum; the floor is UEV_IgnisTransmuteMinimum, and it exists \
            \      BECAUSE of (1) -- free plus gas-station-sponsored plus no minimum is a free \
            \      transaction pump. \
            \   3. the Ouronet gas station whitelists this call as the paid door to a SPONSORED \
            \      ARBITRARY LET BLOCK. Pay 25 IGNIS here, and the station funds whatever the \
            \      appended form does. That is the product, not a leak. \
            \ \
            \ Anyone tightening UEV_Minimum, repricing DPTF|C_Transmute, or editing the gas \
            \ station's form list is touching one leg of that tripod. All three legs are needed."
        (P|UEV_IMC)
        (let
            (
                (iz-ea:bool (URC_IzTrueFungibleEliteAuryn id))
            )
            (if iz-ea
                (with-capability (DPTF|C>ELITE-TRANSMUTE id executor transmute-amount)
                    (XI_Transmute id executor transmute-amount)
                    (XI_DirectUpdateEliteAccount executor)
                    (URCi_LargeTransmuteCumulator id executor)
                )
                (with-capability (DPTF|C>TRANSMUTE id executor transmute-amount)
                    (XI_Transmute id executor transmute-amount)
                    (URCi_SmallTransmuteCumulator id executor)
                )
            )
        )
    )
    ;;Transfer
    (defun C_Transfer:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string transfer-amount:decimal method:bool)
        @doc "Moves <transfer-amount> of <id> from <executor> to <executee>, picking one of six \
            \ transfer variants across three classes from URC_TransferClasses. \
            \ \
            \ Executor: ENFORCED DIRECTLY -- every branch composes DPTF|C>X-TRANSFER, which \
            \ calls CAP_EnforceAccountOwnership on the executor unconditionally. \
            \ Executee: ENFORCED CONDITIONALLY, in the same capability -- only when <method> is \
            \ true AND the executee is a SMART account, because crediting a contract-owned \
            \ account is an act upon that contract. A standard executee is merely credited and \
            \ needs no signature. (patron/executor canon 2.2, conditional executee named.)"
        (P|UEV_IMC)
        (let
            (
                (what-type:integer (at "type" (URC_TransferClasses id executor executee transfer-amount)))
            )
            (cond
                ((= what-type 1) 
                    (with-capability (DPTF|C>CLASS-1-TRANSFER id executor executee transfer-amount method)
                        (XI_SimpleTransfer id executor executee transfer-amount method)
                    )
                )
                ((= what-type 2) 
                    (with-capability (DPTF|C>CLASS-1-TRANSFER-UNITY id executor executee transfer-amount method)
                        (XI_SimpleTransfer id executor executee transfer-amount method)
                    )
                )
                ((= what-type 3) 
                    (with-capability (DPTF|C>CLASS-2-TRANSFER id executor executee transfer-amount method)
                        (XI_ComplexTransfer id executor executee transfer-amount method)
                    )
                )
                ((= what-type 4) 
                    (with-capability (DPTF|C>CLASS-2-TRANSFER-UNITY id executor executee transfer-amount method)
                        (XI_ComplexTransfer id executor executee transfer-amount method)
                    )
                )
                ((= what-type 5) 
                    (with-capability (DPTF|C>CLASS-2-TRANSFER-ELITE id executor executee transfer-amount method)    
                        (XI_SimpleTransfer id executor executee transfer-amount method)
                        (XI_DynamicUpdateEliteAccount executor)
                        (XI_DynamicUpdateEliteAccount executee)
                    )
                )
                ((= what-type 6) 
                    (with-capability (DPTF|C>CLASS-3-TRANSFER-ELITE id executor executee transfer-amount method)   
                        (XI_ComplexTransfer id executor executee transfer-amount method)
                        (XI_DynamicUpdateEliteAccount executor)
                        (XI_DynamicUpdateEliteAccount executee)
                    )
                )
                true
            )
            (URCi_TransferCumulator what-type id executor executee)
        )
    )
    ;;Multi Transfer
    (defun C_MultiTransfer:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id-lst:[string] transfer-amount-lst:[decimal] method:bool)
        @doc "Moves one amount of each <id-lst> token from <executor> to <executee> in a single \
            \ transaction. \
            \ \
            \ Executor: ENFORCED INDIRECTLY -- DPTF|C>MULTI-TRANSFER says so in its own comment \
            \ (\"sender ownership within the DPTF Debit Function\") and the path is \
            \ DPTF::XB_DebitTrueFungible -> DPTF|C>DEBIT -> CAP_EnforceAccountOwnership, run \
            \ once per leg. Executee: ENFORCED CONDITIONALLY in DPTF|C>MULTI-TRANSFER, on the \
            \ same method-and-smart test C_Transfer uses. (patron/executor canon 2.2.)"
        (P|UEV_IMC)
        (with-capability (DPTF|C>MULTI-TRANSFER id-lst executor executee transfer-amount-lst method)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (contains-eazs:bool (UC_ContainsEliteAurynz id-lst))
                    (l:integer (length id-lst))
                    (folded-obj:[object{IgnisCollectorV4.OutputCumulator}]
                        (fold
                            (lambda
                                (acc:[object{IgnisCollectorV4.OutputCumulator}] idx:integer)
                                (let
                                    (
                                        (id:string (at idx id-lst))
                                        (transfer-amount:decimal (at idx transfer-amount-lst))
                                        (what-type-obj:object{TrueFungibleTransferV4.TransferClass} (URC_TransferClasses id executor executee transfer-amount))
                                        (what-type:integer (at "type" what-type-obj))
                                        (ico:object{IgnisCollectorV4.OutputCumulator}
                                            (URCi_TransferCumulator what-type id executor executee)
                                        )
                                        (iz-simple-transfer:bool (at "iz-it-simple" what-type-obj))
                                        ;;#29M fix: recompute dispo-data fresh for EACH leg (was
                                        ;;snapshotted once before the fold and reused for every
                                        ;;leg) - otherwise an earlier/later leg in this same batch
                                        ;;that reduces executor's Elite-Auryn holdings leaves this
                                        ;;leg's OURO-overdraft check using a stale, too-generous
                                        ;;dispo limit.
                                        (dispo-data:object{UtilityDptfV2.DispoData} (UDC_GetDispoData executor))
                                    )
                                    ;;Debit
                                    (ref-DPTF::XB_DebitTrueFungible id executor transfer-amount dispo-data false)
                                    ;;Credit
                                    (if iz-simple-transfer
                                        (ref-DPTF::XB_CreditTrueFungible id executee transfer-amount)
                                        (XI_ComplexCredit id executee transfer-amount)
                                    )
                                    (ref-U|LST::UC_AppL acc ico)
                                )
                            )
                            []
                            (enumerate 0 (- l 1))
                        )
                    )
                )
                (if contains-eazs
                    (do
                        (XI_DynamicUpdateEliteAccount executor)
                        (XI_DynamicUpdateEliteAccount executee)
                    )
                    true
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators folded-obj [])
            )
        )
    )
    ;;Bulk Transfer
    (defun C_MultiBulkTransfer:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee-array:[[string]] id-lst:[string] transfer-amount-array:[[decimal]])
        @doc "Runs one bulk transfer per <id-lst> token: leg i sends <transfer-amount-array>[i] \
            \ from <executor> to the receivers in <executee-array>[i]. \
            \ \
            \ Executor: ENFORCED INDIRECTLY -- each leg debits through \
            \ DPTF::XB_DebitTrueFungible -> DPTF|C>DEBIT -> CAP_EnforceAccountOwnership. \
            \ Executee: NOT enforced, and cannot be -- bulk receivers may never be smart \
            \ accounts (that is why this entrypoint has no <method> parameter), so every \
            \ executee is a standard account being credited. (patron/executor canon 2.2.)"
        (P|UEV_IMC)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (contains-eazs:bool (UC_ContainsEliteAurynz id-lst))
                (l:integer (length id-lst))
                (folded-obj:[object{IgnisCollectorV4.OutputCumulator}]
                    (fold
                        (lambda
                            (acc:[object{IgnisCollectorV4.OutputCumulator}] idx:integer)
                            (let
                                (
                                    (id:string (at idx id-lst))
                                    (receiver-lst:[string] (at idx executee-array))
                                    (transfer-amount-lst:[decimal] (at idx transfer-amount-array))
                                    (size:integer (length receiver-lst))
                                    (what-type-obj:object{TrueFungibleTransferV4.TransferClass}
                                        (URC_TransferClassesForBulk id executor transfer-amount-lst)
                                    )
                                    (what-type:integer (at "type" what-type-obj))
                                    (iz-it-simple:bool (at "iz-it-simple" what-type-obj))
                                    (total-debit:decimal (fold (+) 0.0 transfer-amount-lst))
                                    (ico:object{IgnisCollectorV4.OutputCumulator}
                                        (cond
                                            ((contains what-type [1 4 5]) (URCi_ComplexBulkTransferCumulator id executor size))
                                            ((= what-type 2) (URCi_UnityBulkTransferCumulator executor receiver-lst transfer-amount-lst))
                                            ((= what-type 3) (URCi_SimpleBulkTransferCumulator id executor size))
                                            ((= what-type 6) (URCi_EliteBulkTransferCumulator id executor size))
                                            EOC
                                        )
                                    )
                                    ;;#29M fix: recompute dispo-data fresh for EACH leg, same
                                    ;;reasoning as C_MultiTransfer above.
                                    (dispo-data:object{UtilityDptfV2.DispoData} (UDC_GetDispoData executor))
                                )
                                ;;Debit
                                (with-capability (P|TFT|CALLER)
                                    (ref-DPTF::XB_DebitTrueFungible id executor total-debit dispo-data false)
                                )
                                ;;Credit
                                (cond
                                    ((= what-type 1) 
                                        (with-capability (DPTF|C>CLASS-0-BULK id executor receiver-lst transfer-amount-lst iz-it-simple) 
                                            (XI_BulkCredit id receiver-lst transfer-amount-lst true false)
                                        )
                                    )
                                    ((= what-type 2) 
                                        (with-capability (DPTF|C>CLASS-0-BULK-UNITY id executor receiver-lst transfer-amount-lst iz-it-simple)
                                            (XI_BulkCredit id receiver-lst transfer-amount-lst true false)
                                        )
                                    )
                                    ((= what-type 3) 
                                        (with-capability (DPTF|C>CLASS-1-BULK id executor receiver-lst transfer-amount-lst)
                                            (XI_BulkCredit id receiver-lst transfer-amount-lst false false)
                                        )
                                    )
                                    ((= what-type 4) 
                                        (with-capability (DPTF|C>CLASS-2-BULK id executor receiver-lst transfer-amount-lst)
                                            (XI_BulkCredit id receiver-lst transfer-amount-lst true false)
                                        )
                                    )
                                    ((= what-type 5) 
                                        (with-capability (DPTF|C>CLASS-2-BULK-ELITE id executor receiver-lst transfer-amount-lst)    
                                            (XI_BulkCredit id receiver-lst transfer-amount-lst false true)
                                        )
                                    )
                                    ((= what-type 6) 
                                        (with-capability (DPTF|C>CLASS-3-BULK-ELITE id executor receiver-lst transfer-amount-lst)    
                                            (XI_BulkCredit id receiver-lst transfer-amount-lst true true)
                                        )
                                    )
                                    true
                                )
                                (ref-U|LST::UC_AppL acc ico)
                            )
                        )
                        []
                        (enumerate 0 (- l 1))
                    )
                )
            )
            ;;Refresh the executor's own Elite tier once, if any leg touched an Elite-Auryn
            ;;class token — the receiver side is already refreshed per-leg inside
            ;;XI_BulkCredit (via its `elite` flag -> XI_BulkUpdateElite).
            (if contains-eazs
                (XI_DynamicUpdateEliteAccount executor)
                true
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators folded-obj [])
        )
    )

)

(create-table P|T)
(create-table P|MT)