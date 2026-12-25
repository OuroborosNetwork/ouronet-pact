;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_01/0_Interfaces/03_Talos.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface TalosStageOne_ClientTwoV7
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
    (defun UEV_IzNotEliteAuryn (id:string))
    (defun UEV_NoEliteRbt (ats-pairs:[string]))
    (defun UEV_OrchestrationLive:bool ())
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

    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun LQD|C_UnwrapUnity (patron:string executor:string amount:decimal))
    (defun LQD|C_WrapUnity (patron:string executor:string amount:decimal))
)
;;
(module TS01-C2 GOV
    @doc "TALOS Client Module for Stage 1, namely ATS VST LIQUID and OUROBOROS Modules"

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements TalosStageOne_ClientTwoV7)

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
        @doc "Talos Summoner Capability"
        true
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
        ;;ELITE-AURYN REFUSED, PAIR-KEYED (2026-12-25). This door moves the pair's COLD
        ;;REWARD-BEARING TOKEN, which on `EliteAuryndex` IS `ELITEAURYN` -- and the user never
        ;;types it, so an id-keyed guard would read false on every call. `10_ATSU.pact:1486`
        ;;credits `rbt-id` out of `ATS|SC_NAME` (a smart account, no deb) into `kickstarter`
        ;;(real), with the offsetting debit being the pair's REWARD token at :1471 -- so the
        ;;account is left holding a strictly LARGER Elite total and nothing resettled.
        ;;Reachable on a live pair once `URC_Index` returns -1.0 (a full unwind), or on any
        ;;second pair issued with `ELITEAURYN` as its reward-bearing token.
        (if (UEV_OrchestrationLive) (UEV_NoEliteRbt [ats]) true)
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
    (defun UEV_OrchestrationLive:bool ()
        @doc "Is the Elite-Auryn redirect armed? One read, wrapped so each guard below does not \
            \ need its own ELITE modref binding."
        (let
            (
                (ref-ELITE:module{EliteV3} ELITE)
            )
            (ref-ELITE::UR_OrchestrationLive)
        )
    )
    (defun UEV_IzNotEliteAuryn (id:string)
        @doc "Refuse an Elite-Auryn class token on the GENERIC vesting client surface. \
            \ Added 2026-12-25 -- the ID-KEYED sibling of `UEV_NoEliteRbt` below. \
            \ \
            \ TWO GUARDS ON ONE MODULE, BECAUSE THE VST AND ATS HALVES KEY ON DIFFERENT THINGS. \
            \ An autostake op names a PAIR and the Elite exposure is the pair's reward-bearing \
            \ token, which the user never types -- that is `UEV_NoEliteRbt`. A vesting op names \
            \ the TOKEN directly, so the id in the call IS the subject, exactly as on the \
            \ true-fungible surface. Conflating the two would have left every `VST|C_*` door \
            \ unguarded, because the pair predicate reads false for every vesting call. \
            \ \
            \ IT COVERS ALL SEVEN BUCKETS, true-fungible and ortofungible alike, because \
            \ `ELITE::URC_IzIdEA` does -- native, frozen, reservation, blessed (DPTF) and \
            \ vesting, sleeping, hibernation (DPOF). So one predicate serves `C_Freeze` (a DPTF \
            \ id) and `C_Unvest` (a DPOF id) without the caller distinguishing them. \
            \ \
            \ WHY A REFUSAL AND NOT A REDIRECT: rerouting would be a Stage-1 module calling \
            \ Stage 2, which the layer cake forbids outright. The refusal NAMES its replacement."
        (let
            (
                (ref-ELITE:module{EliteV3} ELITE)
            )
            (enforce
                (not (ref-ELITE::URC_IzIdEA id))
                (format "{} is an Elite-Auryn class token: use the TS02-C4 ELITE|C_* entrypoints, which recompute the affected scores" [id]))
        )
    )
    (defun UEV_NoEliteRbt (ats-pairs:[string])
        @doc "NOT ONE of the named ATS pairs may bear an Elite variant as a reward-bearing token. \
            \ The autostake half of the generic surface's refusal. \
            \ \
            \ IT KEYS ON THE PAIR, NOT ON THE TOKEN. A coil's caller names a REWARD token and \
            \ `08_ATS.pact`'s mainnet note records that Elite-Auryn is *\"a reward token \
            \ nowhere\"*, so a token-level test reads FALSE on every coil and guards nothing. What \
            \ moves an Elite total here is the REWARD-BEARING token the pair mints or burns -- a \
            \ property of the pair. Measured 2026-12-23: 4 pairs on chain, exactly one \
            \ (`EliteAuryndex`) bears ELITEAURYN, as its cold rbt. \
            \ \
            \ COLD **AND** HOT are both tested. Only the cold one is Elite today; keying the guard \
            \ on that measurement would make it silently wrong the first time a pair is issued \
            \ with an Elite hot rbt. `TS02-C4::UEV_AnyEliteRbt` is the exact complement."
        (let
            (
                (ref-ELITE:module{EliteV3} ELITE)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (enforce
                (= 0 (length
                    (filter (lambda (p:string)
                                (or (ref-ELITE::URC_IzIdEA (ref-ATS::UR_ColdRewardBearingToken p))
                                    (ref-ELITE::URC_IzIdEA (ref-ATS::UR_HotRewardBearingToken p))))
                            ats-pairs)))
                (format "{} bears an Elite-Auryn reward-bearing token: use the TS02-C4 ELITE|C_* entrypoints, which recompute the affected scores" [ats-pairs]))
        )
    )
    (defun ATS|C_Coil (patron:string executor:string ats:string rt:string amount:decimal)
        @doc "Coils an RT Token from a specific ATS-Pair, generating a RBT Token \
        \ Only works if <ats> has hibernation off."
        ;;ELITE-AURYN IS NOT TRANSACTED HERE (V80). This pair bears an Elite variant as its
        ;;reward-bearing token, so the operation changes an account's Elite-Aurynz TOTAL and the
        ;;tier it derives -- route it through TS02-C4, which runs the same op and then resettles
        ;;the affected account's DEB-allocated scores. Behind the switch for the same deploy-order
        ;;reason as every other guard in this family: the twin is Stage 2 and lands after this.
        (if (UEV_OrchestrationLive)
            (UEV_NoEliteRbt [ats])
            true
        )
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
        ;;ELITE-AURYN IS NOT TRANSACTED HERE (V80). This pair bears an Elite variant as its
        ;;reward-bearing token, so the operation changes an account's Elite-Aurynz TOTAL and the
        ;;tier it derives -- route it through TS02-C4, which runs the same op and then resettles
        ;;the affected account's DEB-allocated scores. Behind the switch for the same deploy-order
        ;;reason as every other guard in this family: the twin is Stage 2 and lands after this.
        (if (UEV_OrchestrationLive)
            (UEV_NoEliteRbt [ats1 ats2])
            true
        )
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
        ;;ELITE-AURYN REFUSED, PAIR-KEYED -- see `ATS|C_KickStart`.
        (if (UEV_OrchestrationLive) (UEV_NoEliteRbt [ats]) true)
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
        ;;ELITE-AURYN REFUSED, PAIR-KEYED -- see `ATS|C_KickStart`.
        (if (UEV_OrchestrationLive) (UEV_NoEliteRbt [ats1 ats2]) true)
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
        ;;ELITE-AURYN REFUSED, PAIR-KEYED -- see `ATS|C_KickStart`.
        (if (UEV_OrchestrationLive) (UEV_NoEliteRbt [ats]) true)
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
        ;;ELITE-AURYN REFUSED, PAIR-KEYED -- see `ATS|C_KickStart`.
        (if (UEV_OrchestrationLive) (UEV_NoEliteRbt [ats1 ats2]) true)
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
        ;;ELITE-AURYN IS NOT TRANSACTED HERE (V80). This pair bears an Elite variant as its
        ;;reward-bearing token, so the operation changes an account's Elite-Aurynz TOTAL and the
        ;;tier it derives -- route it through TS02-C4, which runs the same op and then resettles
        ;;the affected account's DEB-allocated scores. Behind the switch for the same deploy-order
        ;;reason as every other guard in this family: the twin is Stage 2 and lands after this.
        (if (UEV_OrchestrationLive)
            (UEV_NoEliteRbt [ats])
            true
        )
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
        ;;ELITE-AURYN IS NOT TRANSACTED HERE (V80). This pair bears an Elite variant as its
        ;;reward-bearing token, so the operation changes an account's Elite-Aurynz TOTAL and the
        ;;tier it derives -- route it through TS02-C4, which runs the same op and then resettles
        ;;the affected account's DEB-allocated scores. Behind the switch for the same deploy-order
        ;;reason as every other guard in this family: the twin is Stage 2 and lands after this.
        (if (UEV_OrchestrationLive)
            (UEV_NoEliteRbt [ats])
            true
        )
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
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ats:string (ref-DPOF::UR_RewardBearingToken id))
                )
                ;;ELITE-AURYN REFUSED, PAIR-KEYED -- and it must sit INSIDE the `let`,
                ;;because this door takes a hot-RBT `id` and not an `ats`, so the pair is
                ;;DERIVED above. The id itself can never be Elite-class (`ATS|C>ADD-HOT-RBT`
                ;;bars the `V|`/`Z|`/`H|` prefixes, which is exactly the Elite DPOF set), so
                ;;guarding the argument would guard nothing. The exposure is the COLD rbt
                ;;credited at `10_ATSU.pact:2301`. THIS IS THE EXACT INVERSE OF
                ;;`ATS|C_HotRecovery`, which has been guarded since V80 under the identical
                ;;latency precondition -- so the Elite OUTFLOW was guarded and the INFLOW
                ;;was not.
                ;;`!= ats BAR` IS LOAD-BEARING, not defensive. `UR_RewardBearingToken` answers
                ;;BAR for an id that is not a hot-RBT at all, and `UEV_NoEliteRbt` READS THE PAIR
                ;;ROW -- so without this the guard died on "No value found in table ATS|Pairs for
                ;;key: |" and SHADOWED the core's own `Invalid Hot-RBT` message. Caught by
                ;;`<<ATS-G14>>`, which asserts that message by its TEXT: a guard that aborts first
                ;;turns a precise error into a confusing one, which is the same harm as a
                ;;shadowed authorisation gate.
                (if (and (UEV_OrchestrationLive) (!= ats BAR)) (UEV_NoEliteRbt [ats]) true)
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
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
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
        ;;ELITE-AURYN IS NOT TRANSACTED HERE (V80). This pair bears an Elite variant as its
        ;;reward-bearing token, so the operation changes an account's Elite-Aurynz TOTAL and the
        ;;tier it derives -- route it through TS02-C4, which runs the same op and then resettles
        ;;the affected account's DEB-allocated scores. Behind the switch for the same deploy-order
        ;;reason as every other guard in this family: the twin is Stage 2 and lands after this.
        (if (UEV_OrchestrationLive)
            (UEV_NoEliteRbt [ats])
            true
        )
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
        ;;ELITE-AURYN IS REFUSED HERE (2026-12-25) -- owner master rule: a function that
        ;;leaves an account holding a DIFFERENT TOTAL of Elite-Auryn must update the tier and
        ;;recompute the scores it multiplies. This door cannot; the resettle lives on TS02-C4
        ;;and Stage 1 calling Stage 2 is the forbidden direction. So it refuses and NAMES the
        ;;replacement. NOTE THE ID KEY, not the pair key: a vesting op names its token, so
        ;;`UEV_NoEliteRbt` would read false on every call here.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dptf) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dptf-to-repurpose) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dptf-to-repurpose) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dptf) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dptf-to-repurpose) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dptf) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dpof) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dpof-to-repurpose) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dptf) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dpof) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dpof-to-repurpose) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dpof-to-repurpose) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dptf) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dpof) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dpof) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dpof-to-repurpose) true)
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
        ;;ELITE-AURYN REFUSED -- see `VST|C_Freeze` for the rule.
        (if (UEV_OrchestrationLive) (UEV_IzNotEliteAuryn dpof-to-repurpose) true)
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
                    (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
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
                    (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                    (sw:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-LIQUID::C_WrapStoa patron executor amount)
                )
                (format "Succesfully Wrapped {} STOA on Account {}" [amount sw])
            )
        )
    )
    (defun LQD|C_WrapUnity (patron:string executor:string amount:decimal)
        @doc "Wraps NATIVE Unity into the Unity DPTF. The client door to the Unity peg."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                    (sw:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-LIQUID::C_WrapUnity patron executor amount)
                )
                (format "Succesfully Wrapped {} UNITY on Account {}" [amount sw])
            )
        )
    )
    (defun LQD|C_UnwrapUnity (patron:string executor:string amount:decimal)
        @doc "Unwraps the Unity DPTF back to NATIVE Unity. \
            \ \
            \ UNTAXED, unlike a transfer: the volumetric fee applies to value moving between \
            \ parties, and a redemption is the same holder swapping one representation of \
            \ their own Unity for the other."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                    (sw:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-LIQUID::C_UnwrapUnity patron executor amount)
                )
                (format "Succesfully Unwrapped {} UNITY on Account {}" [amount sw])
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
                    (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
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
                    (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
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

(create-table P|T)
(create-table P|MT)