;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 2 of 10
;; This is STEP 2 of 10 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-1 must have run first, including the init steps between deploys.
;; 3 source file(s), 608,022 gas measured in the REPL gas model, 324,470 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_01/3_Talos/03_TS01-C2.pact
;;   1_SOVEREIGN/STAGE_01/Z_Reads/02_INFO-ONE+.pact
;;   2_CITIZEN/1_AOZ/01_AOZ+.pact
;;
;; TOTAL: 1 interface(s), 3 module(s), 10 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_01/3_Talos/03_TS01-C2.pact
;;      interface  TalosStageOne_ClientTwoV7
;;      module     TS01-C2
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/Z_Reads/02_INFO-ONE+.pact
;;      module     INFO-ONE
;;   -- 2_CITIZEN/1_AOZ/01_AOZ+.pact
;;      module     AOZ
;;      table      AOZ|T|AssetCounter
;;      table      AOZ|T|PrimalTrueFungibles
;;      table      AOZ|T|PrimalOrtoFungibles
;;      table      AOZ|T|AutostakePairs
;;      table      AOZ|T|TrueFungibles
;;      table      AOZ|T|OrtoFungibles
;;      table      AOZ|T|SemiFungibles
;;      table      AOZ|T|NonFungibles
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_01/3_Talos/03_TS01-C2.pact ================
(interface TalosStageOne_ClientTwoV7
    @doc "Exposes Ouronet Stage One Second Batch of Client Functions \
        \ Modules: ATS, VST, LQD and ORBR are included in the Second Batch"
    (defun ATS|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun ATS|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer))
    (defun ATS|HOT-RBT|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun ATS|HOT-RBT|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer))
    (defun ATS|HOT-RBT|C_Repurpose (patron:string executor:string executee:string hot-rbt:string nonce:integer))
    (defun ATS|C_Issue:list (patron:string executor:string ats:[string] index-decimals:[integer] reward-token:[string] rt-nfr:[bool] reward-bearing-token:[string] rbt-nfr:[bool]))
    (defun ATS|C_RotateOwnership (patron:string executor:string executee:string ats:string))
    (defun ATS|C_Control (patron:string executor:string ats:string can-change-owner:bool syphoning:bool hibernate:bool))
    (defun ATS|C_UpdateRoyalty (patron:string executor:string ats:string royalty:decimal))
    (defun ATS|C_UpdateSyphon (patron:string executor:string ats:string syphon:decimal))
    (defun ATS|C_SetHibernationFees (patron:string executor:string ats:string peak:decimal decay:decimal))
    (defun ATS|C_ToggleParameterLock (patron:string executor:string ats:string toggle:bool))
    (defun ATS|C_AddSecondary (patron:string executor:string ats:string reward-token:string rt-nfr:bool))
    (defun ATS|C_ControlColdRecoveryFees (patron:string executor:string ats:string c-nfr:bool c-fr:bool))
    (defun ATS|C_SetColdRecoveryFees (patron:string executor:string ats:string fee-positions:integer fee-thresholds:[decimal] fee-array:[[decimal]]))
    (defun ATS|C_SetColdRecoveryDuration (patron:string executor:string ats:string soft-or-hard:bool base:integer growth:integer))
    (defun ATS|C_ToggleElite (patron:string executor:string ats:string toggle:bool))
    (defun ATS|C_ToggleUpgrade (patron:string executor:string ats:string toggle:bool))
    (defun ATS|C_SwitchColdRecovery (patron:string executor:string ats:string toggle:bool))
    (defun ATS|C_AddHotRBT (patron:string executor:string ats:string hot-rbt:string))
    (defun ATS|C_ControlHotRecoveryFee (patron:string executor:string ats:string h-fr:bool))
    (defun ATS|C_SetHotRecoveryFee (patron:string executor:string ats:string promile:decimal decay:integer))
    (defun ATS|C_SwitchHotRecovery (patron:string executor:string ats:string toggle:bool))
    (defun ATS|C_SetDirectRecoveryFee (patron:string executor:string ats:string promile:decimal))
    (defun ATS|C_SwitchDirectRecovery (patron:string executor:string ats:string toggle:bool))
    (defun ATS|CC_RemoveSecondary (patron:string executor:string ats:string reward-token:string))
    (defun ATS|C_WithdrawRoyalties (patron:string executor:string executee:string ats:string))
    (defun ATS|C_KickStart (patron:string executor:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal))
    (defun ATS|C_Fuel (patron:string executor:string ats:string reward-token:string amount:decimal))
    (defun UEV_NoEliteRbt (ats-pairs:[string]))
    (defun UEV_OrchestrationLive:bool ())
    (defun ATS|C_Coil (patron:string executor:string ats:string rt:string amount:decimal))
    (defun ATS|C_Curl (patron:string executor:string ats1:string ats2:string rt:string amount:decimal))
    (defun ATS|C_VestedCoil (patron:string executor:string ats:string coil-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer))
    (defun ATS|C_VestedCurl (patron:string executor:string ats1:string ats2:string curl-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer))
    (defun ATS|C_Constrict (patron:string executor:string ats:string rt:string amount:decimal dayz:integer))
    (defun ATS|C_Brumate (patron:string executor:string ats1:string ats2:string rt:string amount:decimal dayz:integer))
    (defun ATS|C_Syphon (patron:string executor:string executee:string ats:string syphon-amounts:[decimal]))
    (defun ATS|C_ColdRecovery (patron:string executor:string ats:string ra:decimal))
    (defun ATS|C_Cull (patron:string executor:string ats:string))
    (defun ATS|C_HotRecovery (patron:string executor:string ats:string ra:decimal))
    (defun ATS|C_Reverse (patron:string executor:string id:string nonce:integer))
    (defun ATS|C_Redeem (patron:string executor:string id:string nonce:integer))
    (defun ATS|C_DirectRecovery (patron:string executor:string ats:string ra:decimal))
    (defun VST|C_CreateFrozenLink:[string] (patron:string executor:string dptf:string))
    (defun VST|C_CreateReservationLink:[string] (patron:string executor:string dptf:string))
    (defun VST|C_CreateBlessedLink:[string] (patron:string executor:string dptf:string))
    (defun VST|C_CreateVestingLink:[string] (patron:string executor:string dptf:string))
    (defun VST|C_CreateSleepingLink:[string] (patron:string executor:string dptf:string))
    (defun VST|C_CreateHibernatingLink:[string] (patron:string executor:string dptf:string))
    (defun VST|C_Freeze (patron:string executor:string freeze-output:string dptf:string amount:decimal))
    (defun VST|C_RepurposeFrozen (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string))
    (defun VST|C_ToggleTransferRoleFrozenDPTF (patron:string executor:string s-dptf:string target:string toggle:bool))
    (defun VST|C_Reserve (patron:string executor:string dptf:string amount:decimal))
    (defun VST|C_Unreserve (patron:string executor:string r-dptf:string amount:decimal))
    (defun VST|C_RepurposeReserved (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string))
    (defun VST|C_ToggleTransferRoleReservedDPTF (patron:string executor:string s-dptf:string target:string toggle:bool))
    (defun VST|C_Bless (patron:string executor:string bless-output:string dptf:string amount:decimal))
    (defun VST|C_RepurposeBlessed (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string))
    (defun VST|C_Vest (patron:string executor:string target-account:string dptf:string amount:decimal offset:integer seconds:integer milestones:integer))
    (defun VST|C_Unvest (patron:string executor:string dpof:string nonce:integer))
    (defun VST|C_RepurposeVested (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string))
    (defun VST|C_Sleep (patron:string executor:string target-account:string dptf:string amount:decimal seconds:integer))
    (defun VST|C_Unsleep (patron:string executor:string dpof:string nonce:integer))
    (defun VST|C_Merge(patron:string executor:string dpof:string nonces:[integer]))
    (defun VST|C_RepurposeMerge (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string))
    (defun VST|C_RepurposeSleeping (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string))
    (defun VST|C_ToggleTransferRoleSleepingDPOF (patron:string executor:string s-dpof:string target:string toggle:bool))
    (defun VST|C_Hibernate (patron:string executor:string target-account:string dptf:string amount:decimal dayz:integer))
    (defun VST|C_Awake (patron:string executor:string dpof:string nonce:integer))
    (defun VST|C_Slumber (patron:string executor:string dpof:string nonces:[integer]))
    (defun VST|C_RepurposeSlumber (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string))
    (defun VST|C_RepurposeHibernating (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string))
    (defun VST|C_ToggleTransferRoleHibernatingDPOF (patron:string executor:string s-dpof:string target:string toggle:bool))
    (defun LQD|C_UnwrapStoa (patron:string executor:string amount:decimal))
    (defun LQD|C_WrapStoa (patron:string executor:string amount:decimal))
    (defun LQD|C_UnwrapUrStoa (patron:string executor:string amount:decimal))
    (defun LQD|C_WrapUrStoa (patron:string executor:string amount:decimal))
    (defun ORBR|C_Compress (executor:string ignis-amount:decimal))
    (defun ORBR|C_Sublimate (executor:string executee:string ouro-amount:decimal))
    (defun ORBR|C_SublimateV2 (executor:string executee:string ouro-amount:decimal))
    (defun ORBR|C_WithdrawFees (patron:string executor:string executee:string id:string))
    (defun LQD|C_UnwrapUnity (patron:string executor:string amount:decimal))
    (defun LQD|C_WrapUnity (patron:string executor:string amount:decimal))
)
(module TS01-C2 GOV
    (implements OuronetPolicyV2)
    (implements TalosStageOne_ClientTwoV7)
    (defconst GOV|MD_TS01-C2                            (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|TS01-C1_ADMIN)))
    (defcap GOV|TS01-C1_ADMIN ()                        (enforce-guard GOV|MD_TS01-C2))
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
        (with-capability (GOV|TS01-C1_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|TS01-C1_ADMIN)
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
        (with-capability (GOV|TS01-C1_ADMIN)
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
            (ref-P|SWPT::P|A_AddIMP mg)
            (ref-P|SWP::P|A_AddIMP mg)
            (ref-P|SWPI::P|A_AddIMP mg)
            (ref-P|SWPL::P|A_AddIMP mg)
            (ref-P|SWPLC::P|A_AddIMP mg)
            (ref-P|SWPU::P|A_AddIMP mg)
            (ref-P|TS01-A::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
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
    (defun ATS|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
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
    (defun ATS|HOT-RBT|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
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
    (defun ATS|C_Issue:list (patron:string executor:string ats:[string] index-decimals:[integer] reward-token:[string] rt-nfr:[bool] reward-bearing-token:[string] rbt-nfr:[bool])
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
    (defun ATS|C_ToggleParameterLock (patron:string executor:string ats:string toggle:bool)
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
    (defun ATS|C_ControlColdRecoveryFees (patron:string executor:string ats:string c-nfr:bool c-fr:bool)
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
    (defun ATS|C_AddHotRBT (patron:string executor:string ats:string hot-rbt:string)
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
    (defun ATS|C_SetDirectRecoveryFee (patron:string executor:string ats:string promile:decimal)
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
    (defun ATS|CC_RemoveSecondary (patron:string executor:string ats:string reward-token:string)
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
        (let
            (
                (ref-ELITE:module{EliteV3} ELITE)
            )
            (ref-ELITE::UR_OrchestrationLive)
        )
    )
    (defun UEV_NoEliteRbt (ats-pairs:[string])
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-VST:module{VestingV5} VST)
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
        (with-capability (P|TS)
            (let*
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-VST:module{VestingV5} VST)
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
    (defun ATS|C_ColdRecovery (patron:string executor:string ats:string ra:decimal)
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
    (defun ATS|C_HotRecovery (patron:string executor:string ats:string ra:decimal)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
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
    (defun ATS|C_DirectRecovery (patron:string executor:string ats:string ra:decimal)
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
    (defun VST|C_CreateFrozenLink:[string] (patron:string executor:string dptf:string)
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
    (defun VST|C_Freeze (patron:string executor:string freeze-output:string dptf:string amount:decimal)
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
    (defun VST|C_Reserve (patron:string executor:string dptf:string amount:decimal)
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
    (defun VST|C_Bless (patron:string executor:string bless-output:string dptf:string amount:decimal)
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
    (defun VST|C_Sleep (patron:string executor:string target-account:string dptf:string amount:decimal seconds:integer)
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
    (defun VST|C_Hibernate (patron:string executor:string target-account:string dptf:string amount:decimal dayz:integer)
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
    (defun LQD|C_UnwrapStoa (patron:string executor:string amount:decimal)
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
    (defun ORBR|C_Compress (executor:string ignis-amount:decimal)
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

;; ===== 1_SOVEREIGN/STAGE_01/Z_Reads/02_INFO-ONE+.pact ==============
;; InfoOneV6: already deployed and unchanged -- see LIVE_INTERFACES

(module INFO-ONE GOV
    (implements InfoOneV6)
    (defconst GOV|MD_INFO|DPTF                          (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|INFO|DPTF_ADMIN)))
    (defcap GOV|INFO|DPTF_ADMIN ()                      (enforce-guard GOV|MD_INFO|DPTF))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|SWP|SC_NAME ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|SWP|SC_NAME)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst SWP|SC_NAME                               (GOV|SWP|SC_NAME))
    (defschema HibernatedNoncesView
        nonce:integer
        nonce-supply:decimal
        mint-time:time
        release-time:time
        hibernating-fee-promile:decimal
        remainder:decimal
        hibernating-fee:decimal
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
    (defun UC_GasPrice:decimal (full-price:decimal trigger:bool)
        (if trigger 0.0 full-price)
    )
    (defun UC_TrimDecimalTrailingZeros:string (number:decimal)
        (let* 
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (number-as-string:string (format "{}" [number]))
                (split-nas:[string] (ref-U|LST::UC_SplitString "." number-as-string))
                (integer-part:string (at 0 split-nas))
                (decimal-part:string (at 1 split-nas))
                (ldp:integer (length decimal-part))
                (trimmed-decimal-part:string
                    (fold
                        (lambda
                            (acc:string idx:integer)
                            (if (= (take -1 acc) "0")
                                (drop -1 acc)
                                acc
                            )    
                        )
                        decimal-part
                        (enumerate 0 (- ldp 1))
                    )
                )
                (resulted-string:string
                    (if (= trimmed-decimal-part "")
                        (+ integer-part ".0")
                        (concat [integer-part "." trimmed-decimal-part])
                    )
                )
            )
            resulted-string
        )
    )
    (defun UC_LiquidityTaxDeclaration:[string]
        (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData})
        (let
            (
                (tax:decimal (at "total-ignis-tax-needed" clad))
                (relinquish:decimal (at "relinquish-lp" clad))
            )
            (+
                [
                    (if (> tax 0.0)
                        (format "PRINCIPAL, NOT included in the IGNIS cost below: {} IGNIS of Asymmetric-Liquidity TAX, transferred out of the account on top of the gas."
                            [tax])
                        "No Asymmetric-Liquidity TAX: this addition costs gas only."
                    )
                ]
                (+
                    (if (> relinquish 0.0)
                        [(format "PRINCIPAL, NOT included in the IGNIS cost below: {} LP relinquished to the pool."
                            [relinquish])]
                        []
                    )
                    [
                        (at "gaseous-text" clad)
                        (at "deficit-text" clad)
                        (at "special-text" clad)
                        (at "lqboost-text" clad)
                        (at "fueling-text" clad)
                    ]
                )
            )
        )
    )
    (defun INFO_DPTF|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo}
        (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Update Pending Branding for {} DPTF" [entity-id])]
                [(format "Pending Branding for DPTF {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|UpgradeBranding:object{OuronetInfoV4.ClientInfo}
        (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrade Branding for {} DPTF for {} month(s)" [entity-id months])]
                [(format "DPTF {} succesfully upgraded for {} months(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPTF::URCi_UpgradeBranding months))
                []
            )
        )
    )
    (defun INFO_DPTF|Burn:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Burn {} {} on Account {}" [amount id sa])]
                [(format "Succesfully burned {} {} on Account {}" [amount id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Burn id account)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPTF|Control:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Control DPTF {} Boolean Properties" [id])]
                [(format "Succesfully controlled Properties of {}" [id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Control id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|DeployAccount:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Deploys a new {} DPTF Account." [id])
                    (format "Deploys Token {} on the Ouronet Account {}" [id sa])
                ]
                [(format "DPTF {} added to {} Ouronet Account succesfully!" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_DeployAccount account)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|DonateFees:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount (ref-DALOS::GOV|DALOS|SC_NAME)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Donates {} collected Fees" [id])
                    (format "Collection Location: Ouronet Gas Station: {}" [sa])
                ]
                [(format "Fee Collection succesfully set to {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetFeeTarget id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string name:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Issues {} DPTF(s)" [name])
                    (format "Also issues DPTF Accounts on {} Account" [sa])
                ]
                [(format "DPTF Issuance of {} succesfully completed" [name])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-DPTF::URCi_IssueGas (length name)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPTF::URCi_IssueStoa (length name)))
                []
            )
        )
    )
    (defun INFO_DPTF|Mint:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string amount:decimal origin:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if origin
                        (format "Operation: Premine {} {} on Account {}" [amount id sa])
                        (format "Operation: Mint {} {} on Account {}" [amount id sa])
                    )
                ]
                [
                    (if origin
                        (format "Succesfully premined {} {} on Account {}" [amount id sa])
                        (format "Succesfully minted {} {} on Account {}" [amount id sa])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Mint id account origin)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPTF|ResetFeeTarget:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount (ref-DALOS::GOV|OUROBOROS|SC_NAME)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Resets Collection of Fees for {}" [id])
                    (format "Collection Location: Ouroboros Smart Ouronet Account {}" [sa])
                ]
                [(format "Fee Collection succesfully set to {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetFeeTarget id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|RotateOwnership:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string new-owner:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount new-owner))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Changes Ownership for {} to {}" [id sa])]
                [(format "ID {} Ownership succesfully set to {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_RotateOwnership id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|SetFee:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string fee:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets fee for {} to {} Promille" [id fee])]
                [(format "Fee Promille succesfully set to {} Promille for {}" [fee id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetFee id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [fee]
            )
        )
    )
    (defun INFO_DPTF|SetFeeTarget:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string target:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets fee target for {} to {} " [id sa])]
                [(format "Fee Target succesfully set for {} to {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetFeeTarget id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [target]
            )
        )
    )
    (defun INFO_DPTF|SetMinMove:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string min-move-value:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets MinMove Value target for {} to {} " [id min-move-value])]
                [(format "MinMove Value succesfully set for {} to {}" [id min-move-value])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetMinMove id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [min-move-value]
            )
        )
    )
    (defun INFO_DPTF|ToggleFee:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Activates Fee Collection for {}" [id])
                        (format "Operation: Deactivates Fee Collection for {}" [id])
                    )
                ]
                [
                    (if toggle
                        (format "Fee Collection activated succesfully for {}" [id])
                        (format "Fee Collection deactivated succesfully for {}" [id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFee id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleFeeLock:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string toggle:bool fee-unlocks:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Locks Fee Settings for {}" [id])
                        (format "Operation: Unlocks Fee Collection for {}" [id])
                    )
                ]
                [
                    (if toggle
                        (format "Fee Settings succesfully locked for {}" [id])
                        (format "Fee Settings succesfully unlocked  for {}" [id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFeeLock id toggle)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPTF::URCi_ToggleFeeLockStoa id toggle))
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleFreezeAccount:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Freezes ID {} on Account" [id sa])
                        (format "Operation: Unfreezes ID {} on Account" [id sa])
                    )
                ]
                [
                    (if toggle
                        (format "Account {} succesfully frozen for {}" [sa id])
                        (format "Account {} succesfuly unfrozen for {}" [sa id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFreezeAccount id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|TogglePause:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Pauses ID {}" [id])
                        (format "Operation: Unpauses ID {}" [id])
                    )
                ]
                [
                    (if toggle
                        (format "ID {} succesfully pauses" [id])
                        (format "ID {} succesfully unpauses" [id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_TogglePause id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleReservation:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Opens Reservations for {}" [id])
                        (format "Operation: Closes Reservations for {}" [id])
                    )
                ]
                [
                    (if toggle
                        (format "Reservations succesfully opened for {}" [id])
                        (format "Reservations succesfully closed for {}" [id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleReservation id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleTransferRole:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Adds Transfer Role for {} to {}" [id sa])
                        (format "Operation: Removes Transfer Role for {} to {}" [id sa])
                    )
                ]
                [
                    (if toggle
                        (format "Transfer Role succesfuly added for {} to {}" [id sa])
                        (format "Transfer Role succesfuly removed for {} to {}" [id sa])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleTransferRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|Wipe:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string atbw:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount atbw))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wipes all {} from account {}" [id sa])]
                [(format "Succesfully wiped all {} from account {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Wipe id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [atbw]
            )
        )
    )
    (defun INFO_DPTF|WipeSlim:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string atbw:string amtbw:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount atbw))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wipes {} {} from account {}" [amtbw id sa])]
                [(format "Succesfully wiped {} {} from account {}" [amtbw id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_WipeSlim id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [atbw amtbw]
            )
        )
    )
    (defun INFO_DPTF|Transfer:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string sender:string receiver:string transfer-amount:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (what-type:integer (at "type" (ref-TFT::URC_TransferClasses id sender receiver transfer-amount)))
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_TransferCumulator what-type id sender receiver)
                )
                (receiver-amount:decimal (ref-TFT::URC_ReceiverAmount id sender receiver transfer-amount))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
                (ea:string (ref-DALOS::UR_EliteAurynID))
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (sender-ouro-supply:decimal (ref-DALOS::UR_TF_AccountSupply sender true))
                (dispo-check:bool (fold (and) true [(= id ea) (< sender-ouro-supply 0.0)]))
                (ref-ELITE:module{EliteV3} ELITE)
                (iz-elite:bool (ref-ELITE::URC_IzIdEA id))
                (sender-moves:bool
                    (and iz-elite (ref-ELITE::URC_DebWouldMove sender (* -1.0 transfer-amount))))
                (receiver-moves:bool
                    (and iz-elite (ref-ELITE::URC_DebWouldMove receiver transfer-amount)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (if dispo-check
                    [
                        (format "Operation: Attempts to transfer {} {} from {} to {}" [transfer-amount id sa-s sa-r])
                        (format "This operation cannot execute for {} when {} {} Supply is Negative (current supply {})" [ea sa-s ouro sender-ouro-supply])
                        (format "In order to transfer {}, an {} supply of at least 0.0 is required." [ea ouro])
                    ]
                    [
                        (format "Operation: Transfers {} {} from {} to {}" [transfer-amount id sa-s sa-r])
                        (if (= receiver-amount transfer-amount)
                            (format "Receiver will receiver the full amount of {} {}" [transfer-amount id])
                            (format "Due to Fee Settings, Receiver will receive only {} {}" [receiver-amount id])
                        )
                        (if (not iz-elite)
                            ""
                            (if (and (not sender-moves) (not receiver-moves))
                                (format "{} moves here, but neither Elite tier crosses -- no score update is triggered." [ea])
                                (format "This moves an Elite tier ({}{}{}), so every score that account has allocated its DEB to is re-settled in the same transaction."
                                    [ (if sender-moves sa-s "")
                                      (if (and sender-moves receiver-moves) " and " "")
                                      (if receiver-moves sa-r "") ])
                            )
                        )
                    ]
                )
                [
                    (if (= receiver-amount transfer-amount)
                        (format "Succesfully transfered {} {} from {} to {}, moving the Full Amount to the Receiver" [transfer-amount id sa-s sa-r])
                        (format "Succesfully transfered {} {} from {} to {}, moving only {} to the Receiver due to DPTF Fee Settings" [transfer-amount id sa-s sa-r receiver-amount])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount receiver-amount)]
            )
        )
    )
    (defun INFO_DPTF|MultiTransfer:object{OuronetInfoV4.ClientInfo}
        (patron:string id-lst:[string] sender:string receiver:string transfer-amount-lst:[decimal])
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_MultiTransferCumulator id-lst sender receiver transfer-amount-lst)
                )
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
                (ea:string (ref-DALOS::UR_EliteAurynID))
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (sender-ouro-supply:decimal (ref-DALOS::UR_TF_AccountSupply sender true))
                (has-ea:bool (contains ea id-lst))
                (dispo-check:bool (fold (and) true [has-ea (< sender-ouro-supply 0.0)]))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (if dispo-check
                    [
                        (format "Operation: Transfers {} DPTFs as a Multi-Transfer" [(length id-lst)])
                        (format "DPTFs are: {}" [id-lst])
                        (format "Transfer cannot execute, as moving {} requires at least 0.0 {} Balance on {}" [ea ouro sa-s])
                        (format "To proceed, either remove {} from the list, or bring the {} Balance on {} to at least 0.0" [ea ouro sa-s])
                    ]
                    [
                        (format "Operation: Transfers {} DPTFs as a Multi-Transfer" [(length id-lst)])
                        (format "DPTFs are: {}" [id-lst])
                        (format "Amounts are in their order: {}" [transfer-amount-lst])
                        (format "Movement occurs from {} to {}" [sa-s sa-r])
                    ]
                )
                [(format "Succesfully multi-transfered {} DPTFs from {} to {}" [(length id-lst) sa-s sa-r])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [id-lst transfer-amount-lst]
            )
        )
    )
    (defun INFO_DPTF|BulkTransfer:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string sender:string receiver-lst:[string] transfer-amount-lst:[decimal])
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_BulkTransferCumulator id sender receiver-lst transfer-amount-lst)
                )
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (ea:string (ref-DALOS::UR_EliteAurynID))
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (sender-ouro-supply:decimal (ref-DALOS::UR_TF_AccountSupply sender true))
                (dispo-check:bool (fold (and) true [(= id ea) (< sender-ouro-supply 0.0)]))
                (ref-ELITE:module{EliteV3} ELITE)
                (iz-elite:bool (ref-ELITE::URC_IzIdEA id))
                (sender-moves:bool
                    (and iz-elite
                         (ref-ELITE::URC_DebWouldMove sender
                             (* -1.0 (fold (+) 0.0 transfer-amount-lst)))))
                (receiver-moves:bool false)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (if dispo-check
                    [
                        (format "Operation: Transfers {} DPTF in Bulk" [id])
                        (format "Operation cannot execute, as moving {} requires at least 0.0 {} Balance on {}" [ea ouro sa-s])
                        (format "To proceed, bring the {} Balance on {} to at least 0.0" [ouro sa-s])
                    ]
                    [
                        (format "Operation: Transfers {} DPTF in Bulk" [id])
                        (format "Bulk Transfer means from one Sender, {} to multiple receivers" [sa-s])
                    ]
                )
                [(format "Succesfully bulk-transfered {} DPTF from {} to {} Receivers" [id sa-s (length receiver-lst)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [receiver-lst transfer-amount-lst]
            )
        )
    )
    (defun INFO_DPTF|MultiBulkTransfer:object{OuronetInfoV4.ClientInfo}
        (patron:string id-lst:[string] sender:string receiver-array:[[string]] transfer-amount-array:[[decimal]])
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_MultiBulkTransferCumulator id-lst sender receiver-array transfer-amount-array)
                )
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (ea:string (ref-DALOS::UR_EliteAurynID))
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (sender-ouro-supply:decimal (ref-DALOS::UR_TF_AccountSupply sender true))
                (has-ea:bool (contains ea id-lst))
                (dispo-check:bool (fold (and) true [has-ea (< sender-ouro-supply 0.0)]))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (if dispo-check
                    [
                        (format "Operation: Transfers {} DPTFs in MultiBulk at once" [(length id-lst)])
                        (format "DPTFs are: {}" [id-lst])
                        (format "MultiBulkTransfer cannot execute, as moving {} requires at least 0.0 {} Balance on {}" [ea ouro sa-s])
                        (format "To proceed, either remove {} from the list, or bring the {} Balance on {} to at least 0.0" [ea ouro sa-s])
                    ]
                    [
                        (format "Operation: Transfers {} DPTFs in Bulk at once" [(length id-lst)])
                        (format "DPTFs are: {}" [id-lst])
                        (format "Transfer occurs from Sender, {} to multiple receivers, specific for each DPTF" [sa-s])
                        (format "Bulk Transfer DPTFs are {}" [id-lst])
                    ]
                )
                [(format "Succesfully multi-bulk-transfered {} DPTFs from Sender {} to {} Individual Receiver Lists" [(length id-lst) sa-s (length receiver-array)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [id-lst receiver-array transfer-amount-array]
            )
        )
    )
    (defun INFO_DPTF|ClearDispo:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (a-id:string (ref-DALOS::UR_AurynID))
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
                (ouro-a:decimal (ref-DPTF::UR_AccountSupply ouro-id account))
                (ouro-amount:decimal (abs ouro-a))
            )
            (enforce (< ouro-a 0.0) "Dispo Clear requires Negative OURO")
            (let
                (
                    (auryndex:string (at 0 (ref-DPTF::UR_RewardToken ouro-id)))
                    (elite-auryndex:string (at 0 (ref-DPTF::UR_RewardToken a-id)))
                    (auryndex-value:decimal (ref-ATS::URC_Index auryndex))
                    (elite-auryndex-value:decimal (ref-ATS::URC_Index elite-auryndex))
                    (a-prec:integer (ref-DPTF::UR_Decimals a-id))
                    (ea-prec:integer (ref-DPTF::UR_Decimals ea-id))
                    (burn-auryn-amount:decimal (floor (/ ouro-amount auryndex-value) a-prec))
                    (burn-elite-auryn-amount:decimal (floor (/ burn-auryn-amount elite-auryndex-value) ea-prec))
                    (total-ea:decimal (floor (* burn-elite-auryn-amount 2.5) ea-prec))
                    (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-TFT::URCi_ClearDispo account)))
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    [
                        (format "Operation: Clear the Negative Dispo of {} {} by leveraging EliteAuryn Supply" [ouro-amount ouro-id])
                        (format "{} {} is used to cover the Debt" [burn-elite-auryn-amount ea-id])
                        (format "{} {} is used as extra cost for the operation set to increase the {} Index" [(- total-ea burn-elite-auryn-amount) ea-id elite-auryndex])
                    ]
                    [(format "Succesfully cleared negative {} using {} {}" [ouro-id total-ea ea-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    []
                )
            )
        )
    )
    (defun INFO_DPTF|ToggleBurnRole:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Burn Role for {} to {}" [id sa]) (format "Operation: Removes Burn Role for {} to {}" [id sa]))]
                [(if toggle (format "Burn Role succesfuly added for {} to {}" [id sa]) (format "Burn Role succesfuly removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleBurnRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleMintRole:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Mint Role for {} to {}" [id sa]) (format "Operation: Removes Mint Role for {} to {}" [id sa]))]
                [(if toggle (format "Mint Role succesfuly added for {} to {}" [id sa]) (format "Mint Role succesfuly removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleMintRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleFeeExemptionRole:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Fee-Exemption Role for {} to {}" [id sa]) (format "Operation: Removes Fee-Exemption Role for {} to {}" [id sa]))]
                [(if toggle (format "Fee-Exemption Role succesfuly added for {} to {}" [id sa]) (format "Fee-Exemption Role succesfuly removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFeeExemptionRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|Transmute:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string transmuter:string transmute-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount transmuter))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Transmutes {} {} on Account {}" [transmute-amount id sa])]
                [(format "Succesfully transmuted {} {} on Account {}" [transmute-amount id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-TFT::URCi_Transmute id transmuter)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount transmute-amount)]
            )
        )
    )
    (defun INFO_DPOF|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo}
        (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Update Pending Branding for {} DPOF" [entity-id])]
                [(format "Pending Branding for DPOF {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|UpgradeBranding:object{OuronetInfoV4.ClientInfo}
        (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrade Branding for {} DPOF for {} month(s)" [entity-id months])]
                [(format "DPOF {} succesfully upgraded for {} months(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPOF::URCi_UpgradeBranding months))
                []
            )
        )
    )
    (defun INFO_DPOF|AddQuantity:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string nonce:integer account:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Adds {} to DPOF {} Nonce {} on Account {}" [amount id nonce sa])]
                [(format "Succesfully increased DPOF {} nonce {} quantity on Account {} by {}" [id nonce sa amount])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_AddQuantity id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPOF|Burn:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string nonce:integer account:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Burns {} Units of DPOF {} Nonce {} on Account {}" [amount id nonce sa])]
                [(format "Succesfully burned {} Units of DPOF {} Nonce {} on Account {}" [amount id nonce sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_Burn id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPOF|Control:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Controls DPOF {} Boolean Properties" [id])]
                [(format "Succesfully controlled DPOF {} Boolean Properties" [id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_Control id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|DeployAccount:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-DPOF::UEV_id id)
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Deploy a DPOF Account for DPOF {} on Ouronet Account {}" [id sa])]
                [(format "Succesfully deployed a New DPOF Account for DPOF {} on Ouronet Account {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_DeployAccount account)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string name:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Issues {} DPOF(s)" [name])
                    (format "Also issues DPTF Accounts on {} Account" [sa])
                ]
                [(format "DPOF Issuance of {} succesfully completed" [name])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-DPOF::URCi_IssueGas (length name)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPOF::URCi_IssueStoa (length name)))
                []
            )
        )
    )
    (defun INFO_DPOF|Mint:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_Mint id)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Mint {} {} on Account {}, on a new Nonce" [amount id sa])]
                [(format "Succesfully minted {} {} on Account {}, on a new Nonce" [amount id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_DPOF|RotateOwnership:object{OuronetInfoV4.ClientInfo} (patron:string id:string new-owner:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount new-owner))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Changes Ownership for DPOF {} to {}" [id sa])]
                [(format "DPOF {} Ownership succesfully set to {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_RotateOwnership id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|MoveCreateRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string receiver:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Moves the Create-Role of DPOF {} to {}" [id sa])]
                [(format "Create-Role of DPOF {} succesfully moved to {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCreateRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|ToggleAddQuantityRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Add-Quantity Role for {} to {}" [id sa]) (format "Operation: Removes Add-Quantity Role for {} to {}" [id sa]))]
                [(if toggle (format "Add-Quantity Role added for {} to {}" [id sa]) (format "Add-Quantity Role removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_ToggleAddQuantityRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|ToggleBurnRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Burn Role for {} to {}" [id sa]) (format "Operation: Removes Burn Role for {} to {}" [id sa]))]
                [(if toggle (format "Burn Role added for {} to {}" [id sa]) (format "Burn Role removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_ToggleBurnRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|ToggleFreezeAccount:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Freezes DPOF {} on Account {}" [id sa]) (format "Operation: Unfreezes DPOF {} on Account {}" [id sa]))]
                [(if toggle (format "Account {} succesfully frozen for {}" [sa id]) (format "Account {} succesfully unfrozen for {}" [sa id]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_ToggleFreezeAccount id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|TogglePause:object{OuronetInfoV4.ClientInfo} (patron:string id:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Pauses DPOF {}" [id]) (format "Operation: Unpauses DPOF {}" [id]))]
                [(if toggle (format "DPOF {} succesfully paused" [id]) (format "DPOF {} succesfully unpaused" [id]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_TogglePause id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|ToggleTransferRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for {} to {}" [id sa]) (format "Operation: Removes Transfer Role for {} to {}" [id sa]))]
                [(if toggle (format "Transfer Role added for {} to {}" [id sa]) (format "Transfer Role removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_ToggleTransferRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|Transfer:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces:[integer] sender:string receiver:string method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Transfers DPOF {} Nonces {} from {} to {}" [id nonces sa-s sa-r])]
                [(format "Succesfully transferred DPOF {} Nonces {} from {} to {}" [id nonces sa-s sa-r])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCumulator id nonces false)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [nonces]
            )
        )
    )
    (defun INFO_DPOF|Transmit:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces:[integer] amounts:[decimal] sender:string receiver:string method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Transmits DPOF {} Nonces {} Amounts {} from {} to {}" [id nonces amounts sa-s sa-r])]
                [(format "Succesfully transmitted DPOF {} Nonces {} from {} to {}" [id nonces sa-s sa-r])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCumulator id nonces true)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [nonces amounts]
            )
        )
    )
    (defun INFO_DPOF|BulkTransfer:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces-array:[[integer]] sender:string receiver-lst:[string] method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (all-nonces:[integer] (fold (+) [] nonces-array))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Bulk-transfers DPOF {} from {} to {} Receivers" [id sa-s (length receiver-lst)])]
                [(format "Succesfully bulk-transferred DPOF {} from {} to {} Receivers" [id sa-s (length receiver-lst)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCumulator id all-nonces false)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [receiver-lst]
            )
        )
    )
    (defun INFO_DPOF|WipeSlim:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wipes {} of DPOF {} Nonce {} from Account {}" [amount id nonce sa])]
                [(format "Succesfully wiped {} of DPOF {} Nonce {} from Account {}" [amount id nonce sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeSlim id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPOF|WipePure:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Pure-wipes DPOF {} on Account {} (pre-read removable nonces)" [id sa])]
                [(format "Succesfully pure-wiped DPOF {} on Account {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id removable-nonces-obj)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|WipeHeavy:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Heavy-wipes all viable DPOF {} Nonces from Account {}" [id sa])]
                [(format "Succesfully heavy-wiped DPOF {} from Account {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id (ref-DPOF::URHC_WipePure account id))))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|WipeClean:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonces:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Clean-wipes DPOF {} Nonces {} from Account {}" [id nonces sa])]
                [(format "Succesfully clean-wiped DPOF {} Nonces {} from Account {}" [id nonces sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id (ref-DPOF::UDC_RemovableNonces nonces (ref-DPOF::UR_NoncesSupplies id nonces)))))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [nonces]
            )
        )
    )
    (defun INFO_DPOF|WipeSlice:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (n:integer (length (at "r-nonces" removable-nonces-obj)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Hydra wipe slice of {} DPOF {} Nonce(s) from Account {}" [n id sa])]
                [(format "Succesfully sliced-wiped {} DPOF {} Nonce(s) from Account {}" [n id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id removable-nonces-obj)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [n]
            )
        )
    )
    (defun INFO_DPOF|WipeFull:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string plan:object{DpofUdcV2.DPOF|WipeSlicePlan})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (slices:[object{DpofUdcV2.RemovableNonces}] (at "slices" plan))
                (total-ifp:decimal
                    (fold (+) 0.0
                        (map
                            (lambda
                                (slice:object{DpofUdcV2.RemovableNonces})
                                (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id slice))
                            )
                            slices
                        )
                    )
                )
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Hydra wipe campaign of DPOF {} on Account {} over {} slice tx(s)" [id sa (at "slice-count" plan)])]
                [(format "Succesfully hydra-wiped DPOF {} on Account {} in {} slice tx(s)" [id sa (at "slice-count" plan)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron total-ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(at "slice-count" plan)]
            )
        )
    )
    (defun INFO_VST|Hibernate:object{OuronetInfoV4.ClientInfo}
        (patron:string hibernator:string target-account:string dptf:string amount:decimal dayz:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Hibernate hibernator target-account dptf amount dayz)))
                (sa-hibernator:string (ref-I|OURONET::OI|UC_ShortAccount hibernator))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Hibernates {} {} for {} Days" [amount dptf dayz])
                ]
                [
                    (format "Sucesfully hibernated {} {} on Account {} for a Duration of {} days." [amount dptf sa-hibernator dayz])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount) dayz]
            )
        )
    )
    (defun INFO_VST|Awake:object{OuronetInfoV4.ClientInfo}
        (patron:string awaker:string dpof:string nonce:integer)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-VST:module{VestingV5} VST)
                (dptf-id:string (ref-DPOF::UR_Hibernation dpof))
                (precision:integer (ref-DPOF::UR_Decimals dpof))
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                (meta-data-chain:[object] (ref-DPOF::UR_NonceMetaData dpof nonce))
                (mint-time:time (at "mint-time" (at 0 meta-data-chain)))
                (release-time:time (at "release-date" (at 0 meta-data-chain)))
                (hibernating-period:decimal (diff-time release-time mint-time))
                (present-time:time (at "block-time" (chain-data)))
                (elapsed-time:decimal (diff-time present-time mint-time))
                (hibernating-fee-promile:decimal
                    (if (>= elapsed-time hibernating-period)
                        0.0
                        (floor (- 800.0 (* 800.0 (/ elapsed-time hibernating-period))) 4)
                    )
                )
                (remainder:decimal
                    (if (= hibernating-fee-promile 0.0)
                        nonce-supply
                        (at 0 (ref-U|ATS::UC_PromilleSplit hibernating-fee-promile nonce-supply precision))
                    )
                )
                (hibernating-fee:decimal (- nonce-supply remainder))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Awake awaker dpof nonce)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Awakens {} Nonce {}, returning its underlying DPTF, {}." [dpof nonce dptf-id])
                    (format "The maximum awakening fee of 800‰ (promille) is currently at {}‰." [hibernating-fee-promile])
                    (if (= hibernating-fee 0.0)
                        (format "This will release {} DPTF Tokens, with no awakening fee." [remainder])  
                        (format "This will release {} DPTF Tokens, while witholding {} as awakening fee." [remainder hibernating-fee])
                    )
                ]
                [
                    (format "Succesfully awakend {} Nonce {} returning {} {}." [dpof nonce dptf-id remainder])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|Slumber:object{OuronetInfoV4.ClientInfo}
        (patron:string merger:string dpof:string nonces:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-VST:module{VestingV5} VST)
                (dptf:string (ref-DPOF::UR_Hibernation dpof))
                (sm:string (ref-I|OURONET::OI|UC_ShortAccount merger))
                (nonces-supplies:[decimal] (ref-DPOF::UR_NoncesSupplies dpof nonces))
                (how-many:decimal (dec (length nonces)))
                (stu:[decimal] (ref-VST::URC_SecondsToUnlock dpof nonces))
                (compute-merge-all:[decimal] (ref-VST::UC_MergeAll nonces-supplies stu))
                (free-amount:decimal (at 0 compute-merge-all))
                (locked-amount:decimal (at 1 compute-merge-all))
                (weigthed-locked-amount-in-seconds:integer (floor (at 2 compute-merge-all)))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_MergeNonces dpof merger nonces 3)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Slumbers {} {} Nonces {}, merging and awakening then." [how-many dpof nonces])
                    (format "Awakening happens automatically for all nonces at {}% fee" [0.0])
                    (if (!= free-amount 0.0)
                        (format "Released Amount will be {}!" [free-amount])
                        "There will be no release amount, as none of the selected Nonces are ripe!"
                    )
                    (if (!= locked-amount 0.0)
                        (let
                            (
                                (ref-U|VST:module{UtilityVstV3} U|VST)
                                (release-date:time (at 0 (ref-U|VST::UC_MakeVestingDateList 0 weigthed-locked-amount-in-seconds 1)))
                            )
                            (format "An amount of {} due for release at {} still remains locked!" [locked-amount release-date])
                        )
                        "There will be no locked amount, as all selected Nonces are ripe!"
                    )
                ]
                [
                    (format "Succesfully merged Hibernated DPOF {} Nonces {} to Account {}" [dpof nonces sm])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|CreateFrozenLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialTrueFungibleLink dptf)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Frozen Special-DPTF link for {}" [dptf])]
                [(format "Frozen Special-DPTF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialTrueFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateReservationLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialTrueFungibleLink dptf)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Reservation Special-DPTF link for {}" [dptf])]
                [(format "Reservation Special-DPTF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialTrueFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateBlessedLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialTrueFungibleLink dptf)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Blessed Special-DPTF link for {}" [dptf])]
                [(format "Blessed Special-DPTF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialTrueFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateVestingLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialOrtoFungibleLink dptf 1)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Vesting Special-DPOF link for {}" [dptf])]
                [(format "Vesting Special-DPOF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialOrtoFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateSleepingLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialOrtoFungibleLink dptf 2)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Sleeping Special-DPOF link for {}" [dptf])]
                [(format "Sleeping Special-DPOF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialOrtoFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateHibernatingLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialOrtoFungibleLink dptf 3)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Hibernating Special-DPOF link for {}" [dptf])]
                [(format "Hibernating Special-DPOF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialOrtoFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|Freeze:object{OuronetInfoV4.ClientInfo} (patron:string freezer:string freeze-output:string dptf:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Freeze freezer freeze-output dptf amount)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount freezer))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Freezes {} {} on Account {}" [amount dptf sa])]
                [(format "Succesfully froze {} {} on Account {}" [amount dptf sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_VST|RepurposeFrozen:object{OuronetInfoV4.ClientInfo} (patron:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeTrueFungible dptf-to-repurpose repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Frozen {} from {} to {}" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Frozen {} repurposed from {} to {} succesfully" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|ToggleTransferRoleFrozenDPTF:object{OuronetInfoV4.ClientInfo} (patron:string s-dptf:string target:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_ToggleTransferRoleFrozenDPTF s-dptf)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for Frozen {} to {}" [s-dptf sa]) (format "Operation: Removes Transfer Role for Frozen {} to {}" [s-dptf sa]))]
                [(if toggle (format "Transfer Role for Frozen {} added to {}" [s-dptf sa]) (format "Transfer Role for Frozen {} removed from {}" [s-dptf sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_VST|Reserve:object{OuronetInfoV4.ClientInfo} (patron:string reserver:string dptf:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Reserve reserver dptf amount)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount reserver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Reserves {} {} on Account {}" [amount dptf sa])]
                [(format "Succesfully reserved {} {} on Account {}" [amount dptf sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_VST|Unreserve:object{OuronetInfoV4.ClientInfo} (patron:string unreserver:string r-dptf:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Unreserve unreserver r-dptf amount)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount unreserver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unreserves {} {} on Account {}" [amount r-dptf sa])]
                [(format "Succesfully unreserved {} {} on Account {}" [amount r-dptf sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_VST|RepurposeReserved:object{OuronetInfoV4.ClientInfo} (patron:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeTrueFungible dptf-to-repurpose repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Reserved {} from {} to {}" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Reserved {} repurposed from {} to {} succesfully" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|ToggleTransferRoleReservedDPTF:object{OuronetInfoV4.ClientInfo} (patron:string s-dptf:string target:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_ToggleTransferRoleReservedDPTF s-dptf)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for Reserved {} to {}" [s-dptf sa]) (format "Operation: Removes Transfer Role for Reserved {} to {}" [s-dptf sa]))]
                [(if toggle (format "Transfer Role for Reserved {} added to {}" [s-dptf sa]) (format "Transfer Role for Reserved {} removed from {}" [s-dptf sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_VST|Bless:object{OuronetInfoV4.ClientInfo} (patron:string blesser:string bless-output:string dptf:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Bless blesser bless-output dptf amount)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount blesser))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Blesses {} {} on Account {}" [amount dptf sa])]
                [(format "Succesfully blessed {} {} on Account {}" [amount dptf sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_VST|RepurposeBlessed:object{OuronetInfoV4.ClientInfo} (patron:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeTrueFungible dptf-to-repurpose repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Blessed {} from {} to {}" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Blessed {} repurposed from {} to {} succesfully" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|Vest:object{OuronetInfoV4.ClientInfo} (patron:string vester:string target-account:string dptf:string amount:decimal offset:integer seconds:integer milestones:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Vest vester target-account dptf amount offset seconds milestones)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Vests {} {} to {} across {} milestone(s)" [amount dptf sa milestones])]
                [(format "Succesfully vested {} {} to {} across {} milestone(s)" [amount dptf sa milestones])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount) milestones]
            )
        )
    )
    (defun INFO_VST|Unvest:object{OuronetInfoV4.ClientInfo} (patron:string unvester:string dpof:string nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Unvest unvester dpof nonce)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unvests {} Nonce {}, releasing its matured underlying DPTF" [dpof nonce])]
                [(format "Succesfully unvested {} Nonce {}" [dpof nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|RepurposeVested:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeOrtoFungible dpof-to-repurpose nonce repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Vested {} Nonce {} from {} to {}" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Vested {} Nonce {} repurposed from {} to {} succesfully" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|Sleep:object{OuronetInfoV4.ClientInfo} (patron:string sleeper:string target-account:string dptf:string amount:decimal seconds:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Sleep sleeper target-account dptf amount seconds)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sleeps {} {} to {} for {} second(s)" [amount dptf sa seconds])]
                [(format "Succesfully slept {} {} to {} for {} second(s)" [amount dptf sa seconds])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount) seconds]
            )
        )
    )
    (defun INFO_VST|Unsleep:object{OuronetInfoV4.ClientInfo} (patron:string unsleeper:string dpof:string nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Unsleep unsleeper dpof nonce)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unsleeps {} Nonce {}, returning its underlying DPTF" [dpof nonce])]
                [(format "Succesfully unslept {} Nonce {}" [dpof nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|Merge:object{OuronetInfoV4.ClientInfo} (patron:string merger:string dpof:string nonces:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_MergeNonces dpof merger nonces 2)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount merger))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Merges Sleeping {} Nonces {} on Account {}" [dpof nonces sa])]
                [(format "Succesfully merged Sleeping {} Nonces {} on Account {}" [dpof nonces sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|RepurposeMerge:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonces:[integer] repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_MergeNonces dpof-to-repurpose repurpose-to nonces 2)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes-merges Sleeping {} Nonces {} from {} to {}" [dpof-to-repurpose nonces repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Sleeping {} Nonces {} repurpose-merged from {} to {} succesfully" [dpof-to-repurpose nonces repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|RepurposeSleeping:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeOrtoFungible dpof-to-repurpose nonce repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Sleeping {} Nonce {} from {} to {}" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Sleeping {} Nonce {} repurposed from {} to {} succesfully" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|ToggleTransferRoleSleepingDPOF:object{OuronetInfoV4.ClientInfo} (patron:string s-dpof:string target:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_ToggleTransferRoleSleepingDPOF s-dpof)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for Sleeping {} to {}" [s-dpof sa]) (format "Operation: Removes Transfer Role for Sleeping {} to {}" [s-dpof sa]))]
                [(if toggle (format "Transfer Role for Sleeping {} added to {}" [s-dpof sa]) (format "Transfer Role for Sleeping {} removed from {}" [s-dpof sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_VST|RepurposeSlumber:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonces:[integer] repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_MergeNonces dpof-to-repurpose repurpose-to nonces 3)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes-slumbers Hibernating {} Nonces {} from {} to {}" [dpof-to-repurpose nonces repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Hibernating {} Nonces {} repurpose-slumbered from {} to {} succesfully" [dpof-to-repurpose nonces repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|RepurposeHibernating:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeOrtoFungible dpof-to-repurpose nonce repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Hibernating {} Nonce {} from {} to {}" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Hibernating {} Nonce {} repurposed from {} to {} succesfully" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|ToggleTransferRoleHibernatingDPOF:object{OuronetInfoV4.ClientInfo} (patron:string s-dpof:string target:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_ToggleTransferRoleHibernatingDPOF s-dpof)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for Hibernating {} to {}" [s-dpof sa]) (format "Operation: Removes Transfer Role for Hibernating {} to {}" [s-dpof sa]))]
                [(if toggle (format "Transfer Role for Hibernating {} added to {}" [s-dpof sa]) (format "Transfer Role for Hibernating {} removed from {}" [s-dpof sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun UDC_HibernatedNoncesView:object{HibernatedNoncesView}
        (n:integer a:decimal b:time c:time d:decimal e:decimal f:decimal)
        {"nonce"                    : n
        ,"nonce-supply"             : a
        ,"mint-time"                : b
        ,"release-time"             : c
        ,"hibernating-fee-promile"  : d
        ,"remainder"                : e
        ,"hibernating-fee"          : f}
    )
    (defun INFO_VST|HibernatedNoncesDisplay:[object{HibernatedNoncesView}]
        (account:string dpof:string)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (owned-nonces:[integer] (sort (ref-DPOF::URH_AccountNonces account dpof)))
                (l:integer (length owned-nonces))
            )
            (map
                (lambda
                    (idx:integer)
                    (INFO_VST|HibernatedNonceDisplay dpof (at idx owned-nonces))
                )
                (enumerate 0 (- l 1))
            )
        )
    )
    (defun INFO_VST|HibernatedNonceDisplay:object{HibernatedNoncesView}
        (dpof:string nonce:integer)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (precision:integer (ref-DPOF::UR_Decimals dpof))
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                (meta-data-chain:[object] (ref-DPOF::UR_NonceMetaData dpof nonce))
                (mint-time:time (at "mint-time" (at 0 meta-data-chain)))
                (release-time:time (at "release-date" (at 0 meta-data-chain)))
                (hibernating-period:decimal (diff-time release-time mint-time))
                (present-time:time (at "block-time" (chain-data)))
                (elapsed-time:decimal (diff-time present-time mint-time))
                (hibernating-fee-promile:decimal
                    (if (>= elapsed-time hibernating-period)
                        0.0
                        (floor (- 800.0 (* 800.0 (/ elapsed-time hibernating-period))) 4)
                    )
                )
                (remainder:decimal 
                    (if (= hibernating-fee-promile 0.0)
                        nonce-supply
                        (at 0 (ref-U|ATS::UC_PromilleSplit hibernating-fee-promile nonce-supply precision))
                    )
                )
                (hibernating-fee:decimal (- nonce-supply remainder))
            )
            (UDC_HibernatedNoncesView
                nonce nonce-supply mint-time release-time hibernating-fee-promile remainder hibernating-fee
            )
        )
    )
    (defun INFO_ATS|Coil:object{OuronetInfoV4.ClientInfo}
        (patron:string coiler:string ats:string rt:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (coil-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats rt amount)
                )
                (royalty-fee:decimal (at "royalty-fee" coil-data))
                (c-rbt:string (at "rbt-id" coil-data))
                (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Coil coiler ats rt amount)))
                (sa-coiler:string (ref-I|OURONET::OI|UC_ShortAccount coiler))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Autostakes {} {} on the {} ATS-Pair." [amount rt ats])
                    (if (= royalty-fee 0.0)
                        (format "Deposit will be executed without any {} Royalty." [rt])
                        (format "{} {} will be retained as Royalty on the Autostake Pool." [royalty-fee rt])
                    )
                    (format "Coil will generate {} {} as final output." [c-rbt-amount c-rbt])
                ]
                [
                    (format "Succesfully coiled {} {} on ATS-Pair {} generating {} {} on {} Account." [amount rt ats c-rbt-amount c-rbt sa-coiler])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt-amount)]
            )
        )
    )
    (defun INFO_ATS|Constrict:object{OuronetInfoV4.ClientInfo}
        (patron:string constricter:string ats:string rt:string amount:decimal dayz:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-VST:module{VestingV5} VST)
                (coil-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmountsWithHibernation ats rt amount dayz)
                )
                (royalty-fee:decimal (at "royalty-fee" coil-data))
                (c-rbt:string (at "rbt-id" coil-data))
                (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                (peak:decimal (ref-ATS::UR_PeakHibernatePromile ats))
                (decay:decimal (ref-ATS::UR_HibernateDecay ats))
                (v2:decimal (- peak (* (dec dayz) decay)))
                (fee-promile:decimal
                    (if (<= v2 0.0)
                        0.0
                        v2
                    )
                )
                (hibernate-entry-percent:string (format "{}%" [(/ fee-promile 10.0)]))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Constrict constricter ats rt amount dayz)))
                (sa-constricter:string (ref-I|OURONET::OI|UC_ShortAccount constricter))
                (ht:string (ref-DPTF::UR_Hibernation c-rbt))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Autostakes {} {} on the {} ATS-Pair." [amount rt ats])
                    (if (= royalty-fee 0.0)
                        (format "Deposit will be executed without any {} Royalty." [rt])
                        (format "{} {} will be retained as Royalty on the Autostake Pool." [royalty-fee rt])
                    )
                    (format "Constricting for {} Days will incurr a hibernation fee of {} on the Input {} after Royalty" [dayz hibernate-entry-percent c-rbt])
                    (format "Constricting will generate {} {} as final output." [c-rbt-amount ht])
                ]
                [
                    (format "Succesfully constricted {} {} on ATS-Pair {} generating {} {} on {} Account." [amount rt ats c-rbt-amount ht sa-constricter])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt-amount)]
            )
        )
    )
    (defun INFO_ATS|Curl:object{OuronetInfoV4.ClientInfo}
        (patron:string curler:string ats1:string ats2:string rt:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (coil1-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats1 rt amount)
                )
                (royalty1-fee:decimal (at "royalty-fee" coil1-data))
                (c-rbt1:string (at "rbt-id" coil1-data))
                (c-rbt1-amount:decimal (at "rbt-amount" coil1-data))
                (coil2-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats2 c-rbt1 c-rbt1-amount)
                )
                (royalty2-fee:decimal (at "royalty-fee" coil2-data))
                (c-rbt2:string (at "rbt-id" coil2-data))
                (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Curl curler ats1 ats2 rt amount)))
                (sa-curler:string (ref-I|OURONET::OI|UC_ShortAccount curler))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Autostakes {} {} on the {} ATS-Pair." [amount rt ats1])
                    (if (= royalty1-fee 0.0)
                        (format "Deposit in the first Autostake Pool will be executed without any {} Royalty." [rt])
                        (format "{} {} will be retained as Royalty on the First Autostake Pool." [royalty1-fee rt])
                    )
                    (format "An Intermediary Output of {} {} will be generated" [c-rbt1-amount c-rbt1])
                    (format "The Output {} will then be further autostaked on the second ATS-Pair, the {}." [c-rbt1 ats2])
                    (if (= royalty2-fee 0.0)
                        (format "Deposit in the second Autostake Pool will be executed without any {} Royalty." [c-rbt1])
                        (format "{} {} will be retained as Royalty on the Second Autostake Pool." [royalty2-fee c-rbt1])
                    )
                    (format "Curl will generate {} {} as final output." [c-rbt2-amount c-rbt2])
                ]
                [
                    (format "Succesfully curled {} {} on ATS-Pairs {} and {} generating {} {} on {} Account." [amount rt ats1 ats2 c-rbt2-amount c-rbt2 sa-curler])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt2-amount)]
            )
        )
    )
    (defun INFO_ATS|Brumate:object{OuronetInfoV4.ClientInfo}
        (patron:string brumator:string ats1:string ats2:string rt:string amount:decimal dayz:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-VST:module{VestingV5} VST)
                (coil1-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats1 rt amount)
                )
                (royalty1-fee:decimal (at "royalty-fee" coil1-data))
                (c-rbt1:string (at "rbt-id" coil1-data))
                (c-rbt1-amount:decimal (at "rbt-amount" coil1-data))
                (coil2-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmountsWithHibernation ats2 c-rbt1 c-rbt1-amount dayz)
                )
                (royalty2-fee:decimal (at "royalty-fee" coil2-data))
                (c-rbt2:string (at "rbt-id" coil2-data))
                (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                (peak:decimal (ref-ATS::UR_PeakHibernatePromile ats2))
                (decay:decimal (ref-ATS::UR_HibernateDecay ats2))
                (v2:decimal (- peak (* (dec dayz) decay)))
                (fee-promile:decimal
                    (if (<= v2 0.0)
                        0.0
                        v2
                    )
                )
                (hibernate-entry-percent:string (format "{}%" [(/ fee-promile 10.0)]))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Brumate brumator ats1 ats2 rt amount dayz)))
                (sa-brumator:string (ref-I|OURONET::OI|UC_ShortAccount brumator))
                (ht:string (ref-DPTF::UR_Hibernation c-rbt2))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Autostakes {} {} on the {} ATS-Pair." [amount rt ats1])
                    (if (= royalty1-fee 0.0)
                        (format "Deposit in the first Autostake Pool will be executed without any {} Royalty." [rt])
                        (format "{} {} will be retained as Royalty on the First Autostake Pool." [royalty1-fee rt])
                    )
                    (format "An Intermediary Output of {} {} will be generated" [c-rbt1-amount c-rbt1])
                    (format "The Output {} will then be further autostaked on the second ATS-Pair, the {}." [c-rbt1 ats2])
                    (if (= royalty2-fee 0.0)
                        (format "Deposit in the second Autostake Pool will be executed without any {} Royalty." [c-rbt1])
                        (format "{} {} will be retained as Royalty on the Second Autostake Pool." [royalty2-fee c-rbt1])
                    )
                    (format "Brumating for {} Days will incurr a hibernation fee of {} on the Input {} after Royalty" [dayz hibernate-entry-percent c-rbt1])
                    (format "Brumating will generate {} {} as final output." [c-rbt2-amount ht])
                ]
                [
                    (format "Succesfully brumated {} {} on ATS-Pairs {} and {} generating {} {} on {} Account." [amount rt ats1 ats2 c-rbt2-amount ht sa-brumator])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt2-amount)]
            )
        )
    )
    (defun INFO_ATS|ColdRecovery:object{OuronetInfoV4.ClientInfo}
        (patron:string recoverer:string ats:string ra:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (index-name:string (ref-ATS::UR_IndexName ats))
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
                (c-fr:bool (ref-ATS::UR_ColdRecoveryFeeRedirection ats))
                (elite:bool (ref-ATS::UR_EliteMode ats))
                (c-rbt-precision:integer (ref-DPTF::UR_Decimals c-rbt))
                (usable-cold-recovery-position:integer (ref-ATS::URC_WhichPosition ats ra recoverer))
                (fee-promile:decimal (ref-ATS::URCv_ColdRecoveryFee ats ra usable-cold-recovery-position))
                (c-rbt-fee-split:[decimal] (ref-U|ATS::UC_PromilleSplit fee-promile ra c-rbt-precision))
                (c-rbt-remainder:decimal (at 0 c-rbt-fee-split))
                (c-rbt-fee:decimal (at 1 c-rbt-fee-split))
                (major:integer (ref-DALOS::UR_Elite-Tier-Major recoverer))
                (minor:integer (ref-DALOS::UR_Elite-Tier-Minor recoverer))
                (position:integer
                    (if (= major 0)
                        0
                        (+ (* (- major 1) 7) minor)
                    )
                )
                (crd:[integer] (ref-ATS::UR_ColdRecoveryDuration ats))
                (h:integer (at position crd))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_ColdRecovery recoverer ats ra)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Places {} {} into Cold Recovery" [ra c-rbt])
                    (if (= usable-cold-recovery-position -1)
                        (format "You have {} Recovery Slots" [250])
                        (if elite
                            (format "You have up to {} Recovery Slots" [7])
                            (format "You have {} Recovery Slots" [7])
                        )
                    )
                    (if (!= c-rbt-fee 0.0)
                        (format "{}\n{}\n{}"
                            [
                                (format "Cold Recovery will incurr a Cold-Recovery-Fee of {}‰ (promile)" [fee-promile])
                                (if c-fr
                                    (format "This Fee is collected by strengthening the {}" [index-name])
                                    (format "This Fee is collected by burning the Reward Tokens {}" [rt-lst])
                                )
                                (format "And Amounts to {} {}" [(ref-ATS::URCv_RTSplitAmounts ats c-rbt-fee) rt-lst])
                            ]
                        )
                        (format "Cold Recovery will be executed {} Cold-Recovery-Fee" [0])
                    )
                    (format "{} {} will be recovarable after {} hour(s)" [(ref-ATS::URCv_RTSplitAmounts ats c-rbt-remainder) rt-lst h])
                ]
                [
                    (format "Succesfully placed {} {} ATS-Pair RBT into Cold Recovery" [ra ats])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount ra)]
            )
        )
    )
    (defun INFO_ATS|Cull:object{OuronetInfoV4.ClientInfo}
        (patron:string culler:string ats:string)
        (let
            (
                (ref-U|DEC:module{OuronetDecimalsV2} U|DEC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (c0:[decimal] (at "summed-culled-values" (ref-ATSU::URC_MultiCull ats culler)))
                (c1:[decimal] (ref-ATSU::URC_SingleCull ats culler 1))
                (c2:[decimal] (ref-ATSU::URC_SingleCull ats culler 2))
                (c3:[decimal] (ref-ATSU::URC_SingleCull ats culler 3))
                (c4:[decimal] (ref-ATSU::URC_SingleCull ats culler 4))
                (c5:[decimal] (ref-ATSU::URC_SingleCull ats culler 5))
                (c6:[decimal] (ref-ATSU::URC_SingleCull ats culler 6))
                (c7:[decimal] (ref-ATSU::URC_SingleCull ats culler 7))
                (ca:[[decimal]] [c0 c1 c2 c3 c4 c5 c6 c7])
                (cw:[decimal] (ref-U|DEC::UC_AddHybridArray ca))
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (how-many-tokens:integer (length rt-lst))
                (empty:[decimal] (make-list how-many-tokens 0.0))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Cull culler ats)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    "Operation: Culls the Cold Recovery Positions, recovering RTs"
                    (if (= cw empty)
                        "Currently no RTs can be collected"
                        (format "Currently RTs {} can be recovered with amounts of: {}" [rt-lst cw])
                    )
                ]
                [
                    (format "Succesfully Culled {} RT(s) Tokens with amounts of {} from ATS-Pair {}" [how-many-tokens cw ats])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(map (ref-I|OURONET::OI|UC_FormatTokenAmount) cw)]
            )
        )
    )
    (defun INFO_ATS|DirectRecovery:object{OuronetInfoV4.ClientInfo}
        (patron:string recoverer:string ats:string ra:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_DirectRecovery recoverer ats ra)))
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
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Directly Recovers {} {}" [ra c-rbt])
                    (if (= fee 0.0)
                        "Direct Recovery will be executed without any Direct-Recovery Fee"
                        (format "Direct Recovery will be executed with {}‰ (promile) Direct Recovery Fee" [fee])
                    )
                    (format "Direct Recovery will yield {} {} Tokens" [release-amounts reward-tokens])
                ]
                [
                    (format "Succesfully recovered directly {} RBT Token on ATS-Pair" [ra ats])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(map (ref-I|OURONET::OI|UC_FormatTokenAmount) release-amounts)]
            )
        )
    )
    (defun INFO_ATS|RotateOwnership:object{OuronetInfoV4.ClientInfo} (patron:string ats:string new-owner:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount new-owner))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Changes Ownership of ATS-Pair {} to {}" [ats sa])]
                [(format "ATS-Pair {} Ownership succesfully set to {}" [ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_RotateOwnership ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|Control:object{OuronetInfoV4.ClientInfo} (patron:string ats:string can-change-owner:bool syphoning:bool hibernate:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Controls Boolean Properties of ATS-Pair {}" [ats])]
                [(format "Succesfully controlled Properties of ATS-Pair {}" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_Control ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|UpdateRoyalty:object{OuronetInfoV4.ClientInfo} (patron:string ats:string royalty:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Royalty of ATS-Pair {} to {}" [ats royalty])]
                [(format "Royalty of ATS-Pair {} succesfully set to {}" [ats royalty])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_UpdateRoyalty ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [royalty])
        ))
    (defun INFO_ATS|UpdateSyphon:object{OuronetInfoV4.ClientInfo} (patron:string ats:string syphon:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Syphon of ATS-Pair {} to {}" [ats syphon])]
                [(format "Syphon of ATS-Pair {} succesfully set to {}" [ats syphon])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_UpdateSyphon ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [syphon])
        ))
    (defun INFO_ATS|SetHibernationFees:object{OuronetInfoV4.ClientInfo} (patron:string ats:string peak:decimal decay:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Hibernation Fees of ATS-Pair {} (peak {}, decay {})" [ats peak decay])]
                [(format "Hibernation Fees of ATS-Pair {} succesfully set" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetHibernationFees ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [peak decay])
        ))
    (defun INFO_ATS|ToggleParameterLock:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Locks Parameters of ATS-Pair {}" [ats]) (format "Operation: Unlocks Parameters of ATS-Pair {}" [ats]))]
                [(if toggle (format "Parameters of ATS-Pair {} succesfully locked" [ats]) (format "Parameters of ATS-Pair {} succesfully unlocked" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ToggleParameterLock ats toggle)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ATS::URCi_ToggleParameterLockStoa ats toggle)) [toggle])
        ))
    (defun INFO_ATS|AddSecondary:object{OuronetInfoV4.ClientInfo} (patron:string ats:string reward-token:string rt-nfr:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Adds Secondary Reward-Token {} to ATS-Pair {}" [reward-token ats])]
                [(format "Secondary Reward-Token {} succesfully added to ATS-Pair {}" [reward-token ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_AddSecondary)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|ControlColdRecoveryFees:object{OuronetInfoV4.ClientInfo} (patron:string ats:string c-nfr:bool c-fr:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Controls Cold-Recovery Fee flags of ATS-Pair {}" [ats])]
                [(format "Cold-Recovery Fee flags of ATS-Pair {} succesfully controlled" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ControlColdRecoveryFees ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|SetColdRecoveryFees:object{OuronetInfoV4.ClientInfo} (patron:string ats:string fee-positions:integer fee-thresholds:[decimal] fee-array:[[decimal]])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets the {} Cold-Recovery Fee positions of ATS-Pair {}" [fee-positions ats])]
                [(format "Cold-Recovery Fees of ATS-Pair {} succesfully set" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetColdRecoveryFees)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|SetColdRecoveryDuration:object{OuronetInfoV4.ClientInfo} (patron:string ats:string soft-or-hard:bool base:integer growth:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Cold-Recovery Duration of ATS-Pair {} (base {}, growth {})" [ats base growth])]
                [(format "Cold-Recovery Duration of ATS-Pair {} succesfully set" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetColdRecoveryDuration ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|ToggleElite:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Elite Mode on ATS-Pair {}" [ats]) (format "Operation: Disables Elite Mode on ATS-Pair {}" [ats]))]
                [(if toggle (format "Elite Mode enabled on ATS-Pair {}" [ats]) (format "Elite Mode disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ToggleElite ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|ToggleUpgrade:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Upgradeability on ATS-Pair {}" [ats]) (format "Operation: Disables Upgradeability on ATS-Pair {}" [ats]))]
                [(if toggle (format "Upgradeability enabled on ATS-Pair {}" [ats]) (format "Upgradeability disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ToggleUpgrade ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|SwitchColdRecovery:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Cold-Recovery on ATS-Pair {}" [ats]) (format "Operation: Disables Cold-Recovery on ATS-Pair {}" [ats]))]
                [(if toggle (format "Cold-Recovery enabled on ATS-Pair {}" [ats]) (format "Cold-Recovery disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SwitchColdRecovery ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|ControlHotRecoveryFee:object{OuronetInfoV4.ClientInfo} (patron:string ats:string h-fr:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Controls Hot-Recovery Fee flag of ATS-Pair {}" [ats])]
                [(format "Hot-Recovery Fee flag of ATS-Pair {} succesfully controlled" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ControlHotRecoveryFee ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|SetHotRecoveryFee:object{OuronetInfoV4.ClientInfo} (patron:string ats:string promile:decimal decay:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Hot-Recovery Fee of ATS-Pair {} ({}‰, decay {})" [ats promile decay])]
                [(format "Hot-Recovery Fee of ATS-Pair {} succesfully set" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetHotRecoveryFees ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [promile])
        ))
    (defun INFO_ATS|SwitchHotRecovery:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Hot-Recovery on ATS-Pair {}" [ats]) (format "Operation: Disables Hot-Recovery on ATS-Pair {}" [ats]))]
                [(if toggle (format "Hot-Recovery enabled on ATS-Pair {}" [ats]) (format "Hot-Recovery disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SwitchHotRecovery ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|SetDirectRecoveryFee:object{OuronetInfoV4.ClientInfo} (patron:string ats:string promile:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Direct-Recovery Fee of ATS-Pair {} to {}‰" [ats promile])]
                [(format "Direct-Recovery Fee of ATS-Pair {} succesfully set to {}‰" [ats promile])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetDirectRecoveryFee ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [promile])
        ))
    (defun INFO_ATS|SwitchDirectRecovery:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Direct-Recovery on ATS-Pair {}" [ats]) (format "Operation: Disables Direct-Recovery on ATS-Pair {}" [ats]))]
                [(if toggle (format "Direct-Recovery enabled on ATS-Pair {}" [ats]) (format "Direct-Recovery disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SwitchDirectRecovery ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Pending Branding for ATS-Pair {}" [entity-id])]
                [(format "Pending Branding for ATS-Pair {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrades Branding for ATS-Pair {} for {} month(s)" [entity-id months])]
                [(format "ATS-Pair {} succesfully upgraded for {} month(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ATS::URCi_UpgradeBranding months)) [])
        ))
    (defun INFO_ATS|Issue:object{OuronetInfoV4.ClientInfo} (patron:string account:string ats:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues {} ATS-Pair(s) on Account {}" [(length ats) sa])]
                [(format "ATS-Pair Issuance of {} succesfully completed" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-ATS::URCi_IssueGas (length ats)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ATS::URCi_IssueStoa (length ats))) [])
        ))
    (defun INFO_ATS|Fuel:object{OuronetInfoV4.ClientInfo} (patron:string fueler:string ats:string reward-token:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount fueler))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Fuels {} {} into ATS-Pair {}" [amount reward-token ats])]
                [(format "Succesfully fueled {} {} into ATS-Pair {} from Account {}" [amount reward-token ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Fuel fueler ats reward-token amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)])
        ))
    (defun INFO_ATS|HotRecovery:object{OuronetInfoV4.ClientInfo} (patron:string recoverer:string ats:string ra:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Places {} into Hot Recovery on ATS-Pair {}" [ra ats])]
                [(format "Succesfully placed {} into Hot Recovery on ATS-Pair {}" [ra ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_HotRecovery recoverer ats ra)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [(ref-I|OURONET::OI|UC_FormatTokenAmount ra)])
        ))
    (defun INFO_ATS|KickStart:object{OuronetInfoV4.ClientInfo} (patron:string kickstarter:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: KickStarts ATS-Pair {} with RT amounts {} for {} RBT" [ats rt-amounts rbt-request-amount])]
                [(format "Succesfully kickstarted ATS-Pair {}" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_KickStart kickstarter ats rt-amounts rbt-request-amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [(ref-I|OURONET::OI|UC_FormatTokenAmount rbt-request-amount)])
        ))
    (defun INFO_ATS|Redeem:object{OuronetInfoV4.ClientInfo} (patron:string redeemer:string id:string nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Redeems {} Nonce {} on its ATS-Pair" [id nonce])]
                [(format "Succesfully redeemed {} Nonce {}" [id nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Redeem redeemer id nonce)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|Reverse:object{OuronetInfoV4.ClientInfo} (patron:string recoverer:string id:string nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Reverses (Recovers) {} Nonce {}" [id nonce])]
                [(format "Succesfully reversed {} Nonce {}" [id nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Recover recoverer id nonce)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|Syphon:object{OuronetInfoV4.ClientInfo} (patron:string syphon-target:string ats:string syphon-amounts:[decimal])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount syphon-target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Syphons {} from ATS-Pair {} to {}" [syphon-amounts ats sa])]
                [(format "Succesfully syphoned from ATS-Pair {} to {}" [ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Syphon syphon-target ats syphon-amounts)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [syphon-amounts])
        ))
    (defun INFO_ATS|WithdrawRoyalties:object{OuronetInfoV4.ClientInfo} (patron:string ats:string target:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Withdraws accrued Royalties of ATS-Pair {} to {}" [ats sa])]
                [(format "Succesfully withdrew Royalties of ATS-Pair {} to {}" [ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_WithdrawRoyalties ats target)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|VestedCoil:object{OuronetInfoV4.ClientInfo}
        (patron:string coiler-vester:string ats:string coil-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-VST:module{VestingV5} VST)
                (coil-data:object{AutostakeV4.CoilData} (ref-ATS::URC_RewardBearingTokenAmounts ats coil-token amount))
                (c-rbt:string (at "rbt-id" coil-data))
                (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (ref-ATSU::URCi_Coil coiler-vester ats coil-token amount)
                          (ref-VST::URCi_Vest coiler-vester target-account c-rbt c-rbt-amount offset duration milestones) ] []))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Coils {} {} on ATS-Pair {} and Vests the {} output to {} across {} milestone(s)" [amount coil-token ats c-rbt sa milestones])]
                [(format "Succesfully coiled and vested {} {} generating {} {} to {}" [amount coil-token c-rbt-amount c-rbt sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt-amount) milestones])
        ))
    (defun INFO_ATS|VestedCurl:object{OuronetInfoV4.ClientInfo}
        (patron:string curler-vester:string ats1:string ats2:string curl-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-VST:module{VestingV5} VST)
                (coil1-data:object{AutostakeV4.CoilData} (ref-ATS::URC_RewardBearingTokenAmounts ats1 curl-token amount))
                (coil2-data:object{AutostakeV4.CoilData} (ref-ATS::URC_RewardBearingTokenAmounts ats2 (at "rbt-id" coil1-data) (at "rbt-amount" coil1-data)))
                (c-rbt2:string (at "rbt-id" coil2-data))
                (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (ref-ATSU::URCi_Curl curler-vester ats1 ats2 curl-token amount)
                          (ref-VST::URCi_Vest curler-vester target-account c-rbt2 c-rbt2-amount offset duration milestones) ] []))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Curls {} {} across ATS-Pairs {} and {} and Vests the {} output to {} across {} milestone(s)" [amount curl-token ats1 ats2 c-rbt2 sa milestones])]
                [(format "Succesfully curled and vested {} {} generating {} {} to {}" [amount curl-token c-rbt2-amount c-rbt2 sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt2-amount) milestones])
        ))
    (defun INFO_ATS|HOT-RBT|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Pending Branding for Hot-RBT {}" [entity-id])]
                [(format "Pending Branding for Hot-RBT {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|HOT-RBT|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrades Branding for Hot-RBT {} for {} month(s)" [entity-id months])]
                [(format "Hot-RBT {} succesfully upgraded for {} month(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPOF::URCi_UpgradeBranding months)) [])
        ))
    (defun INFO_ATS|HOT-RBT|Repurpose:object{OuronetInfoV4.ClientInfo} (patron:string hot-rbt:string nonce:integer repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-VST:module{VestingV5} VST)
                (nonce-holder:string (ref-DPOF::UR_NonceHolder hot-rbt nonce))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Hot-RBT {} Nonce {} to {}" [hot-rbt nonce sa])]
                [(format "Hot-RBT {} Nonce {} succesfully repurposed to {}" [hot-rbt nonce sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeOrtoFungible hot-rbt nonce nonce-holder repurpose-to)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|AddHotRBT:object{OuronetInfoV4.ClientInfo} (patron:string ats:string hot-rbt:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Adds Hot-RBT {} to ATS-Pair {}" [hot-rbt ats])]
                [(format "Hot-RBT {} succesfully added to ATS-Pair {}" [hot-rbt ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_AddHotRBT ats hot-rbt)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|RemoveSecondary:object{OuronetInfoV4.ClientInfo} (patron:string remover:string ats:string reward-token:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount remover))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Removes Secondary Reward-Token {} from ATS-Pair {}" [reward-token ats])]
                [(format "Secondary Reward-Token {} succesfully removed from ATS-Pair {} (balance returned to {})" [reward-token ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_RemoveSecondary remover ats reward-token)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|UnwrapUrStoa:object{OuronetInfoV4.ClientInfo}
        (patron:string unwrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount unwrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unwraps {} UrStoa to the Payment Key of the Unwrapper {}" [amount uw])]
                [(format "Succesfully unwrapped {} UrStoa to the Payment Key of the Unwrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_UnwrapUrStoa unwrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|WrapUrStoa:object{OuronetInfoV4.ClientInfo}
        (patron:string wrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount wrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wraps {} UrStoa to the Payment Key of the Wrapper {}" [amount uw])]
                [(format "Succesfully wrapped {} UrStoa to the Payment Key of the Wrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_WrapUrStoa wrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|UnwrapStoa:object{OuronetInfoV4.ClientInfo}
        (patron:string unwrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount unwrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unwraps {} Stoa to the Payment Key of the Unwrapper {}" [amount uw])]
                [(format "Succesfully unwrapped {} Stoa to the Payment Key of the Unwrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_UnwrapStoa unwrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|WrapStoa:object{OuronetInfoV4.ClientInfo}
        (patron:string wrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount wrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wraps {} Stoa to the Payment Key of the Wrapper {}" [amount uw])]
                [(format "Succesfully wrapped {} Stoa to the Payment Key of the Wrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_WrapStoa wrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|WrapUnity:object{OuronetInfoV4.ClientInfo}
        (patron:string wrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount wrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wraps {} native Unity into the Unity DPTF for the Wrapper {}" [amount uw])
                 "Wrapping is UNTAXED on both halves -- the native deposit bypasses the volumetric fee, so the DPTF you receive matches the Unity you gave exactly"]
                [(format "Succesfully wrapped {} native Unity for the Wrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_WrapUnity wrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|UnwrapUnity:object{OuronetInfoV4.ClientInfo}
        (patron:string unwrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount unwrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unwraps {} Unity DPTF back to native Unity for the Unwrapper {}" [amount uw])
                 "The REDEMPTION is untaxed -- it debits the backing directly rather than through a transfer, so no volumetric fee applies to the unwrap itself"
                 "The IGNIS figure below prices the DPTF transfer and burn. It does NOT include the token's volumetric fee, which is paid in Unity and not in IGNIS"]
                [(format "Succesfully unwrapped {} Unity DPTF for the Unwrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_UnwrapUnity unwrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ORBR|Compress:object{OuronetInfoV4.ClientInfo}
        (client:string ignis-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount client))
                (ignis-to-ouro:[decimal] (ref-ORBR::URCv_Compress ignis-amount))
                (ouro-remainder-amount:decimal (at 0 ignis-to-ouro))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Compresses {} Ignis GAS generating Ouroboros on {} with 98.5% efficiency; 1.5% is lost as Compression Fee" [ignis-amount sa])
                    "Only whole Ignis GAS Amounts greater than or equal to 1.0 can be used for Compression"
                    "Output depends on Ouroboros Price. A price of less than 1.00$ is treated as 1.00$ for Compression Math."
                ]
                [(format "Succesfully compressed {} Ignis GAS generating {} Ouroboros on {}" [ignis-amount ouro-remainder-amount sa])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_ORBR|Sublimate:object{OuronetInfoV4.ClientInfo}
        (client:string target:string ouro-amount:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (sa1:string (ref-I|OURONET::OI|UC_ShortAccount client))
                (sa2:string (ref-I|OURONET::OI|UC_ShortAccount target))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ouro-precision:integer (ref-DPTF::UR_Decimals ouro-id))
                (ouro-split:[decimal] (ref-U|ATS::UC_PromilleSplit 10.0 ouro-amount ouro-precision))
                (ouro-remainder-amount:decimal (at 0 ouro-split))
                (ignis-amount:decimal (ref-ORBR::URCv_Sublimate ouro-remainder-amount))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if (= client target)
                        (format "Operation: Sublimates {} Ouroboros from {} for self usage, generating IGNIS with 99.0% efficiency; 1.0% is lost as Sublimation Fee" [ouro-amount sa1])
                        (format "Operation: Sublimates {} Ouroboros from {}, generating IGNIS on {} with 99.0% efficiency; 1.0% is lost as Sublimation Fee." [ouro-amount sa1 sa2])
                    )
                    "Only Ouroboros Amounts greater than or equal to 1.0 can be used for Sublimation"
                    "Output depends on Ouroboros Price. A price of less than 1.00$ is treated as 1.00$ for Sublimation Math."
                ]
                [
                    (if (= client target)
                        (format "Succesfully sublimated {} Ouro for self usage, generating {} Ignis GAS on {}" [ouro-amount ignis-amount sa1])
                        (format "Succesfully sublimated {} Ouro from {} to {}, generating {} Ignis GAS" [ouro-amount sa1 sa2 ignis-amount])
                    )
                ]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_ORBR|SublimateV2:object{OuronetInfoV4.ClientInfo}
        (client:string target:string ouro-amount:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (sa1:string (ref-I|OURONET::OI|UC_ShortAccount client))
                (sa2:string (ref-I|OURONET::OI|UC_ShortAccount target))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ouro-remainder-amount:decimal (at 0 (ref-U|ATS::UC_PromilleSplit 10.0 ouro-amount (ref-DPTF::UR_Decimals ouro-id))))
                (ignis-amount:decimal (ref-ORBR::URCv_Sublimate ouro-remainder-amount))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sublimates {} Ouroboros (positive-supply V2) from {} generating IGNIS on {} at 99.0% efficiency; 1.0% Sublimation Fee" [ouro-amount sa1 sa2])]
                [(format "Succesfully sublimated {} Ouro from {} to {}, generating {} Ignis GAS" [ouro-amount sa1 sa2 ignis-amount])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_ORBR|WithdrawFees:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string target:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (st:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Withdraws collected standard-mode DPTF Fees of {} to {}" [id st])]
                [(format "Succesfully withdrew DPTF Fees for {} to Account {}" [id st])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ORBR::URCi_WithdrawFees id target)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|ChangeOwnership:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string new-owner:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount new-owner))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Changes Ownership of SWP-Pair {} to {}" [swpair sa])]
                [(format "Succesfully changed ownership of SWP-Pair {} to {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_ChangeOwnership swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|ModifyCanChangeOwner:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string new-boolean:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Modifies <can-change-owner> of SWP-Pair {} to {}" [swpair new-boolean])]
                [(format "Succesfully updated <can-change-owner> of SWP-Pair {} to {}" [swpair new-boolean])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_ModifyCanChangeOwner swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|ModifyWeights:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string new-weights:[decimal])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Modifies weights of SWP-Pair {} to {}" [swpair new-weights])]
                [(format "Succesfully updated SWP-Pair {} weights to {}" [swpair new-weights])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_ModifyWeights swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|ToggleAddLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_ToggleAddLiquidity swpair toggle)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Enables adding liquidity for SWP-Pair {}" [swpair])
                        (format "Operation: Disables adding liquidity for SWP-Pair {}" [swpair])
                    )
                ]
                [
                    (if toggle
                        (format "Succesfully enabled adding liquidity for SWP-Pair {}" [swpair])
                        (format "Succesfully disabled adding liquidity for SWP-Pair {}" [swpair])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_SWP|ToggleSwapCapability:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_ToggleSwapCapability swpair toggle)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Enables swapping for SWP-Pair {}" [swpair])
                        (format "Operation: Disables swapping for SWP-Pair {}" [swpair])
                    )
                ]
                [
                    (if toggle
                        (format "Succesfully enabled swapping for SWP-Pair {}" [swpair])
                        (format "Succesfully disabled swapping for SWP-Pair {}" [swpair])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_SWP|EnableFrozenLP:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
                (lp-id:string (ref-SWP::UR_TokenLP swpair))
                (current-frozen-link:string (ref-DPTF::UR_Frozen lp-id))
                (is-stoa-zero:bool (ref-IGNIS::URC_IsNativeGasZero))
                (kfp-issue:decimal (ref-DALOS::UR_UsagePrice "dptf"))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_EnableFrozenLP patron swpair)))
                (kfp:decimal
                    (if is-stoa-zero
                        0.0
                        (if (= current-frozen-link BAR)
                            kfp-issue 0.0
                        )
                    )
                )
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Enables the Frozen LP Functionality for the SWP-Pair {} " [swpair])
                    (if (= current-frozen-link BAR)
                        (format "Also Issues a Frozen Link for the LP {}" [lp-id])
                        (format "Doesnt Issue a Frozen Link for the LP {} as it already exists with {}" 
                            [lp-id current-frozen-link]
                        )
                    )
                ]
                [
                    (if (= current-frozen-link BAR)
                        (format 
                            "Succesfully Issued Frozen LP and enabled Frozen LP Functionality on SWP-Pair {}" 
                            [swpair]
                        )
                        (format 
                            "Succesfully enabled Frozen LP Functionality on SWP-Pair {}, without issuing a Frozen LP, as it allready exists with id {}" 
                            [swpair current-frozen-link]
                        )
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron kfp)
                []
            )
        )
    )
    (defun INFO_SWP|EnableSleepingLP:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
                (lp-id:string (ref-SWP::UR_TokenLP swpair))
                (current-sleeping-link:string (ref-DPTF::UR_Sleeping lp-id))
                (is-stoa-zero:bool (ref-IGNIS::URC_IsNativeGasZero))
                (kfp-issue:decimal (ref-DALOS::UR_UsagePrice "dpmf"))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_EnableSleepingLP patron swpair)))
                (kfp:decimal
                    (if is-stoa-zero
                        0.0
                        (if (= current-sleeping-link BAR)
                            kfp-issue 0.0
                        )
                    )
                )
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Enables the Sleeping LP Functionality for the SWP-Pair {} " [swpair])
                    (if (= current-sleeping-link BAR)
                        (format "Also Issues a Sleeping Link for the LP {}" [lp-id])
                        (format "Doesnt Issue a Sleeping Link for the LP {} as it already exists with {}" 
                            [lp-id current-sleeping-link]
                        )
                    )
                ]
                [
                    (if (= current-sleeping-link BAR)
                        (format 
                            "Succesfully Issued Sleeping LP and enabled Sleeping LP Functionality on SWP-Pair {}" 
                            [swpair]
                        )
                        (format 
                            "Succesfully enabled Sleeping LP Functionality on SWP-Pair {}, without issuing a Sleeping LP, as it allready exists with id {}" 
                            [swpair current-sleeping-link]
                        )
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron kfp)
                []
            )
        )
    )
    (defun INFO_SWP|UpdateAmplifier:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string amp:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Amplifier of SWP-Pair {} to {}" [swpair amp])]
                [(format "Amplifier of SWP-Pair {} succesfully set to {}" [swpair amp])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_UpdateAmplifier swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [amp])
        ))
    (defun INFO_SWP|UpdateFee:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string new-fee:decimal lp-or-special:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates {} Fee of SWP-Pair {} to {}" [(if lp-or-special "LP" "Special") swpair new-fee])]
                [(format "Fee of SWP-Pair {} succesfully set to {}" [swpair new-fee])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_UpdateFee swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [new-fee])
        ))
    (defun INFO_SWP|UpdateSpecialFeeTargets:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string targets:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Special-Fee targets of SWP-Pair {} to {}" [swpair targets])]
                [(format "Special-Fee targets of SWP-Pair {} succesfully updated" [swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_UpdateSpecialFeeTargets swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [targets])
        ))
    (defun INFO_SWP|ToggleFeeLock:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Locks Fee Settings of SWP-Pair {}" [swpair]) (format "Operation: Unlocks Fee Settings of SWP-Pair {}" [swpair]))]
                [(if toggle (format "Fee Settings of SWP-Pair {} succesfully locked" [swpair]) (format "Fee Settings of SWP-Pair {} succesfully unlocked" [swpair]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_ToggleFeeLock swpair toggle)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SWP::URCi_ToggleFeeLockStoa swpair toggle)) [toggle])
        ))
    (defun INFO_SWP|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Pending Branding for SWP-Pair {}" [entity-id])]
                [(format "Pending Branding for SWP-Pair {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrades Branding for SWP-Pair {} for {} month(s)" [entity-id months])]
                [(format "SWP-Pair {} succesfully upgraded for {} month(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SWP::URCi_UpgradeBranding months)) [])
        ))
    (defun INFO_SWP|UpdatePendingBrandingLPs:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string entity-pos:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Pending LP-Branding for SWP-Pair {} entity-position {}" [swpair entity-pos])]
                [(format "Pending LP-Branding for SWP-Pair {} entity-position {} updated" [swpair entity-pos])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_UpdatePendingBrandingLPs swpair entity-pos)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|UpgradeBrandingLPs:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string entity-pos:integer months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrades LP-Branding for SWP-Pair {} entity-position {} for {} month(s)" [swpair entity-pos months])]
                [(format "LP-Branding for SWP-Pair {} entity-position {} upgraded for {} month(s)!" [swpair entity-pos months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SWPLC::URCi_UpgradeBrandingLPs months)) [])
        ))
    (defun INFO_SWP|Fuel:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (pool-tokens:[string] (ref-SWP::UR_PoolTokens swpair))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_Fuel account swpair input-amounts true)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Fuels SWP-Pair {} " [swpair])
                    (format "Fueling with {} {} without issuing LP Tokens, increases LP Value" [input-amounts pool-tokens])
                    "WARNING: Spent tokens can never be recovered, permanently increasing LP Value"
                ]
                [(format "Succesfully fueled SWP-Pair {} with Token Amounts {}" [swpair input-amounts])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|Firestarter:object{OuronetInfoV4.ClientInfo}
        (firestarter:string)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (input-ids:[string] [wstoa-id])
                (input-amounts:[decimal] [10.0])
                (output-id:string ouro-id)
                (swpair:string (ref-SWP::UR_PrimordialPool))
                (pool-type:string (ref-U|SWP::UC_PoolType swpair))
                (dsid:object{UtilitySwpV3.DirectSwapInputData}
                    (ref-U|SWP::UDC_DirectSwapInputData input-ids input-amounts output-id)
                )
                (fees:object{UtilitySwpV3.SwapFeez} (ref-SWPL::UDC_PoolFees swpair))
                (A:decimal (ref-SWP::UR_Amplifier swpair))
                (X:[decimal] (ref-SWP::UR_PoolTokenSupplies swpair))
                (X-prec:[integer] (ref-SWP::UR_PoolTokenPrecisions swpair))
                (input-positions:[integer] (ref-SWPI::URCv_PoolTokenPositions swpair input-ids))
                (output-position:integer (ref-SWP::URv_PoolTokenPosition swpair output-id))
                (W:[decimal] (ref-SWP::UR_Weigths swpair))
                (dtso:object{UtilitySwpV3.DirectTaxedSwapOutput}
                    (ref-SWPI::UC_BareboneSwapWithFeez firestarter pool-type dsid fees A X X-prec input-positions output-position W)
                )
                (gained-ouro:decimal (at "o-id-netto" dtso))
                (ouro-precision:integer (ref-DPTF::UR_Decimals ouro-id))
                (ouro-split:[decimal] (ref-U|ATS::UC_PromilleSplit 10.0 gained-ouro ouro-precision))
                (ouro-remainder-amount:decimal (at 0 ouro-split))
                (ignis-amount:decimal (ref-ORBR::URCv_Sublimate ouro-remainder-amount))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Uses 10 Native Stoa as Fuel to create Ignis GAS"]
                [(format "Succesfully used 10 Stoa to generate {} IGNIS with no IGNIS Costs" [ignis-amount])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|IssueStable:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Stable SWP-Pair with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Stable SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_Issue account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron
                    (ref-SWPI::URCi_IssueStoa)) [])
        ))
    (defun INFO_SWP|IssueStandard:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Standard SWP-Pair with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Standard SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_Issue account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron
                    (ref-SWPI::URCi_IssueStoa)) [])
        ))
    (defun INFO_SWP|IssueWeighted:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Weighted SWP-Pair with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Weighted SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_Issue account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron
                    (ref-SWPI::URCi_IssueStoa)) [])
        ))
    (defun INFO_SWP|IssueStablePool:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Stable SWP-Pair (multistep) with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Stable SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_IssuePool account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (+ (ref-DALOS::UR_UsagePrice "dptf") (ref-DALOS::UR_UsagePrice "swp"))) [])
        ))
    (defun INFO_SWP|IssueStandardPool:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Standard SWP-Pair (multistep) with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Standard SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_IssuePool account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (+ (ref-DALOS::UR_UsagePrice "dptf") (ref-DALOS::UR_UsagePrice "swp"))) [])
        ))
    (defun INFO_SWP|IssueWeightedPool:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Weighted SWP-Pair (multistep) with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Weighted SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_IssuePool account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (+ (ref-DALOS::UR_UsagePrice "dptf") (ref-DALOS::UR_UsagePrice "swp"))) [])
        ))
    (defun INFO_SWP|SingleSwapNoSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-id:string input-amount:decimal output-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_SpawnSlippageBounds swpair [input-id] [input-amount] output-id -1.0))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Swaps {} {} to {} on SWP-Pair {} (no slippage protection)" [input-amount input-id output-id swpair])]
                [(format "Succesfully swapped {} {} to {} on SWP-Pair {}" [input-amount input-id output-id swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_Swap account swpair [input-id] [input-amount] output-id -1.0 bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SingleSwapWithSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (slippage:decimal (at "slippage-percent" slippage-bounds))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Swaps {} {} to {} on SWP-Pair {} (slippage {}%)" [input-amount input-id output-id swpair slippage])]
                [(format "Succesfully swapped {} {} to {} on SWP-Pair {}" [input-amount input-id output-id swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_Swap account swpair [input-id] [input-amount] output-id slippage slippage-bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|MultiSwapNoSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_SpawnSlippageBounds swpair input-ids input-amounts output-id -1.0))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Multi-swaps {} to {} on SWP-Pair {} (no slippage protection)" [input-ids output-id swpair])]
                [(format "Succesfully multi-swapped {} to {} on SWP-Pair {}" [input-ids output-id swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_Swap account swpair input-ids input-amounts output-id -1.0 bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|MultiSwapWithSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string slippage-bounds:object{SwapperUsageV4.Slippage})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (slippage:decimal (at "slippage-percent" slippage-bounds))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Multi-swaps {} to {} on SWP-Pair {} (slippage {}%)" [input-ids output-id swpair slippage])]
                [(format "Succesfully multi-swapped {} to {} on SWP-Pair {}" [input-ids output-id swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_Swap account swpair input-ids input-amounts output-id slippage slippage-bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SmartSwapNoSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string input-id:string input-amount:decimal output-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_SpawnSmartSwapSlippageBounds input-id input-amount output-id -1.0))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Smart-swaps {} {} to {} (auto-routed, no slippage protection)" [input-amount input-id output-id])]
                [(format "Succesfully smart-swapped {} {} to {}" [input-amount input-id output-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_SmartSwap account input-id input-amount output-id -1.0 bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SmartSwapWithSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (slippage:decimal (at "slippage-percent" slippage-bounds))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Smart-swaps {} {} to {} (auto-routed, slippage {}%)" [input-amount input-id output-id slippage])]
                [(format "Succesfully smart-swapped {} {} to {}" [input-amount input-id output-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_SmartSwap account input-id input-amount output-id slippage slippage-bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SmartSwapNoSlippageBundle:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string input-id:string input-amount:decimal output-id:string bundle:object{SwapperUsageV4.SmartSwapPathBundle})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_Slippage 0.0 0 0.0))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Smart-swaps {} {} to {} via a provided route bundle (no slippage protection)" [input-amount input-id output-id])]
                [(format "Succesfully smart-swapped {} {} to {} via bundle" [input-amount input-id output-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_SmartSwapWithBundle account input-id input-amount output-id -1.0 bounds bundle)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SmartSwapWithSlippageBundle:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage} bundle:object{SwapperUsageV4.SmartSwapPathBundle})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (slippage:decimal (at "slippage-percent" slippage-bounds))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Smart-swaps {} {} to {} via a provided route bundle (slippage {}%)" [input-amount input-id output-id slippage])]
                [(format "Succesfully smart-swapped {} {} to {} via bundle" [input-amount input-id output-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_SmartSwapWithBundle account input-id input-amount output-id slippage slippage-bounds bundle)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|AddLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddStandardLiquidityClad account swpair input-amounts stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Standard (native-LP) Liquidity to SWP-Pair {} with amounts {}" [swpair input-amounts])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Standard Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddStandardLiquidity account swpair input-amounts stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [input-amounts])
        ))
    (defun INFO_SWP|AddStandardLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddStandardLiquidityClad account swpair input-amounts stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Standard (native-LP) Liquidity to SWP-Pair {} with amounts {} (multistep)" [swpair input-amounts])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Standard Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddStandardLiquidity account swpair input-amounts stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [input-amounts])
        ))
    (defun INFO_SWP|AddIcedLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            (enforce
                (ref-SWP::UR_IzFrozenLP swpair)
                (format "Frozen LP Functionality is not enabled on Swpair {}" [swpair])
            )
        )
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddIcedLiquidityClad account swpair input-amounts stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Iced Liquidity to SWP-Pair {} with amounts {}" [swpair input-amounts])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Iced Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddIcedLiquidity account swpair input-amounts stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [input-amounts])
        ))
    (defun INFO_SWP|AddGlacialLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            (enforce
                (ref-SWP::UR_IzFrozenLP swpair)
                (format "Frozen LP Functionality is not enabled on Swpair {}" [swpair])
            )
        )
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddGlacialLiquidityClad account swpair input-amounts stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Glacial Liquidity to SWP-Pair {} with amounts {}" [swpair input-amounts])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Glacial Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddGlacialLiquidity account swpair input-amounts stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [input-amounts])
        ))
    (defun INFO_SWP|AddFrozenLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string frozen-dptf:string input-amount:decimal stoa-pid:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddFrozenLiquidityClad account swpair frozen-dptf input-amount stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Frozen Liquidity ({} {}) to SWP-Pair {}" [input-amount frozen-dptf swpair])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Frozen Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddFrozenLiquidity account swpair frozen-dptf input-amount stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [(ref-I|OURONET::OI|UC_FormatTokenAmount input-amount)])
        ))
    (defun INFO_SWP|AddSleepingLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string sleeping-dpof:string nonce:integer stoa-pid:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddSleepingLiquidityClad account swpair sleeping-dpof nonce stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Sleeping Liquidity ({} Nonce {}) to SWP-Pair {}" [sleeping-dpof nonce swpair])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Sleeping Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddSleepingLiquidity account swpair sleeping-dpof nonce stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [nonce])
        ))
    (defun INFO_SWP|RemoveLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string lp-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (pool-token-ids:[string] (ref-SWP::UR_PoolTokens swpair))
                (lp-id:string (ref-SWP::UR_TokenLP swpair))
                (pt-output-amounts:[decimal] (ref-SWPL::URC_LpBreakAmounts swpair lp-amount))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_RemoveLiquidity account swpair lp-amount)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Removes Liquidity on SWP-Pair {}" [swpair])
                    (format "Unfolding {} {} (LP-Tokens)." [lp-amount lp-id])
                    (format "This generates {} {}" [pt-output-amounts pool-token-ids])
                ]
                [(format "Removed {} LP Tokens from SWP-Pair {}, yielding {} of all Pool Tokens" [lp-amount swpair pt-output-amounts])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|ControlSmartAccount:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_ControlSmartAccount account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Execute Smart Account Control."]
                [(format "Smart Ouronet Account {} controlled succesfully" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|DeploySmartAccount:object{OuronetInfoV4.ClientInfo} (account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-stoa-zero:bool (ref-IGNIS::URC_IsNativeGasZero))
                (kfp:decimal (ref-IGNIS::DALOS|URCi_DeploySmartAccount))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Deploy a Smart Ouronet Account."]
                [(format "Smart Ouronet Account {} deployed succesfully" [sa])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (if is-stoa-zero (ref-I|OURONET::OI|UDC_NoStoaCosts) (ref-I|OURONET::OI|UDC_FullStoaCosts kfp))
                []
            )
        )
    )
    (defun INFO_DALOS|DeployStandardAccount:object{OuronetInfoV4.ClientInfo} (account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-stoa-zero:bool (ref-IGNIS::URC_IsNativeGasZero))
                (kfp:decimal (ref-IGNIS::DALOS|URCi_DeployStandardAccount))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Deploy a Standard Ouronet Account."]
                [(format "Standard Ouronet Account {} deployed succesfully" [sa])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (if is-stoa-zero (ref-I|OURONET::OI|UDC_NoStoaCosts) (ref-I|OURONET::OI|UDC_FullStoaCosts kfp))
                []
            )
        )
    )
    (defun INFO_DALOS|RotateGovernor:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_RotateGovernor account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Rotate the Governor-Guard of an Ouronet Account."]
                [(format "Ouronet Account {} Governor-Guard rotated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|RotateGuard:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_RotateGuard account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Rotate the Primary-Guard of an Ouronet Account."]
                [(format "Ouronet Account {} Primary-Guard rotated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|RotateStoa:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_RotateStoa account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Rotate the Attached STOA-Address of an Ouronet Account."]
                [(format "Ouronet Account {} Attached Stoa-Address rotated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|RotateSovereign:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_RotateSovereign account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Rotate the Sovereign of a Smart Ouronet Account."]
                [(format "Smart Ouronet Account {} Sovereign rotated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|UpdateEliteAccount:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_UpdateEliteAccount patron)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Update Elite Account Data for a single Ouronet Account"]
                [(format "Elite Account Data for {} updated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|UpdateEliteAccountSquared:object{OuronetInfoV4.ClientInfo} (patron:string sender:string receiver:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_UpdateEliteAccountSquared patron)))
                (sa1:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa2:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Update Elite Account Data for a two Ouronet Accounts"]
                [(format "Elite Account Data for {} and {} updated succesfully!" [sa1 sa2])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
)


;; ===== 2_CITIZEN/1_AOZ/01_AOZ+.pact ================================
;; AgeOfZalmoxis: already deployed and unchanged -- see LIVE_INTERFACES

(module AOZ GOV
    (implements AgeOfZalmoxis)
    (defconst GOV|MD_AOZ                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defconst GOV|SC_AOZ                                (keyset-ref-guard AOZ|SC_KEY))
    (defcap GOV ()                                      (compose-capability (GOV|AOZ_ADMIN)))
    (defcap GOV|AOZ_ADMIN ()
        (enforce-one
            "AOZ Admin not satisfed"
            [
                (enforce-guard GOV|MD_AOZ)
                (enforce-guard GOV|SC_AOZ)
            ]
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
    (defconst AOZ|SC_KEY                                (+ (CT_Namespace) ".us-0000_aozt-keyset"))
    (defconst AOZ|SC_NAME                               "Ѻ.ÅτhGźνΣhςвiàÁĘĚДÏWÉΨTěCÃŒnæi9цéŘQí¢лΞÛIчмfÓeżÜýЯàDÖ5αȚÞVđσγ₱0ęЬÔĄsĄLлKùvåH£ΞMFУûÊyđÜqdŽŚЖsĘъsПÂÔØŹÞŮγŚΣЧ6Ïж¢чPyòлБ14ÚęŃĄåîêтηΛbΦđkûÇĂζsБúĎdŸUЛзÙÂÚJηXťćж¥zщòÁŸRĘ")
    (defconst AOZ|SC_STOA-NAME                          "k:95a59029029524ebb250b2fafe6826ff88bb59c527d661cba3279d09a51d3bdf")
    (defconst AOZ|PBL                                   "9G.29k17uqiwBF7mbc3rzr5gz228lxepz7a0fwrja2Bgzk1czjCLja3wg9q1ey10ftFhxIAiFBHCtvotkmKIIxFisMni8EA6esncL3lg2uLLH2u89Er9sgbeGmK0k7b63xujf1nAIf5GB583fcE6pzFak2CwhEi1dHzI0F14tvtxv4H8r1ABk5weoJ7HfCoadMm1h8MjIwjzbDKo80H25AJL8I1JiFF66Iwjcj3sFrD9xaqz1ziEEBJICF2k81pG9ABpDk2rK4ooglCK3kmC0h7yvvakjIvMpGp00jnw2Cpg1HoxjK0HoqzuKciIIczGsEzCjoB43x7lKsxkzAm7op2urv0I85Kon7uIBmg328cuKMc8driw8boAFnrdqHEFhx4sFjm8DM44FutCykKGx7GGLnoeJLaC707lot9tM51krmp6KDG8Ii318fIc1L5iuzqEwDnkro35JthzlDD1GkJaGgze3kDApAckn3uMcBypdz4LxbDGrg5K2GdiFBdFHqdpHyssrH8t694BkBtM9EB3yI3ojbnrbKrEM8fMaHAH2zl4x5gdkHnpjAeo8nz")
    (defconst AOZ|COUNTER "AOZ-AssetCount")
    (defschema AOZ|AssetCounter
        primal-tfs:integer
        primal-ofs:integer
        atspairs:integer
        tfs:integer
        ofs:integer
        sfs:integer
        nfs:integer
    )
    (defschema AOZ|PrimalTrueFungibles
        primal-tf-id:string
    )
    (defschema AOZ|PrimalOrtoFungibles
        primal-of-id:string
    )
    (defschema AOZ|AutostakePairs
        atspair-id:string
    )
    (defschema AOZ|TrueFungibles
        tf-asset:string
    )
    (defschema AOZ|OrtoFungibles
        of-asset:string
    )
    (defschema AOZ|SemiFungibles
        sf-asset:string
    )
    (defschema AOZ|NonFungibles
        nf-asset:string
    )
    (deftable AOZ|T|AssetCounter:{AOZ|AssetCounter})                
    (deftable AOZ|T|PrimalTrueFungibles:{AOZ|PrimalTrueFungibles})  
    (deftable AOZ|T|PrimalOrtoFungibles:{AOZ|PrimalOrtoFungibles})  
    (deftable AOZ|T|AutostakePairs:{AOZ|AutostakePairs})            
    (deftable AOZ|T|TrueFungibles:{AOZ|TrueFungibles})              
    (deftable AOZ|T|OrtoFungibles:{AOZ|OrtoFungibles})              
    (deftable AOZ|T|SemiFungibles:{AOZ|SemiFungibles})              
    (deftable AOZ|T|NonFungibles:{AOZ|NonFungibles})                
    (defcap SECURE ()
        true
    )
    (defcap SECURE-ADMIN ()
        (compose-capability (SECURE))
        (compose-capability (GOV|AOZ_ADMIN))
    )
    (defun CT_Namespace ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_NS_USE)
        )
    )
    (defun UC_Str:string (n:integer)
        (int-to-str 10 n)
    )
    (defun UR_CountPrimalTrueFungibles:integer ()
        (at "primal-tfs" (read AOZ|T|AssetCounter AOZ|COUNTER ["primal-tfs"]))
    )
    (defun UR_CountPrimalOrtoFungibles:integer ()
        (at "primal-ofs" (read AOZ|T|AssetCounter AOZ|COUNTER ["primal-ofs"]))
    )
    (defun UR_CountATSPairs:integer ()
        (at "atspairs" (read AOZ|T|AssetCounter AOZ|COUNTER ["atspairs"]))
    )
    (defun UR_CountTrueFungibles:integer ()
        (at "tfs" (read AOZ|T|AssetCounter AOZ|COUNTER ["tfs"]))
    )
    (defun UR_CountOrtoFungibles:integer ()
        (at "ofs" (read AOZ|T|AssetCounter AOZ|COUNTER ["ofs"]))
    )
    (defun UR_CountSemiFungibles:integer ()
        (at "sfs" (read AOZ|T|AssetCounter AOZ|COUNTER ["sfs"]))
    )
    (defun UR_CountNonFungibles:integer ()
        (at "nfs" (read AOZ|T|AssetCounter AOZ|COUNTER ["nfs"]))
    )
    (defun UR_PrimalTrueFungible:string (position:integer)
        (at "primal-tf-id" (read AOZ|T|PrimalTrueFungibles (UC_Str position) ["primal-tf-id"]))
    )
    (defun UR_PrimalOrtoFungible:string (position:integer)
        (at "primal-of-id" (read AOZ|T|PrimalOrtoFungibles (UC_Str position) ["primal-of-id"]))
    )
    (defun UR_AutostakePair:string (position:integer)
        (at "atspair-id" (read AOZ|T|AutostakePairs (UC_Str position) ["atspair-id"]))
    )
    (defun UR_TrueFungible:string (position:integer)
        (at "tf-asset" (read AOZ|T|TrueFungibles (UC_Str position) ["tf-asset"]))
    )
    (defun UR_OrtoFungible:string (position:integer)
        (at "of-asset" (read AOZ|T|OrtoFungibles (UC_Str position) ["of-asset"]))
    )
    (defun UR_SemiFungible:string (position:integer)
        (at "sf-asset" (read AOZ|T|SemiFungibles (UC_Str position) ["sf-asset"]))
    )
    (defun UR_NonFungible:string (position:integer)
        (at "nf-asset" (read AOZ|T|NonFungibles (UC_Str position) ["nf-asset"]))
    )
    (defun XI_IncrementPrimalTrueFungiblesCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "primal-tfs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"primal-tfs" : (+ x 1)}
            )
        )
    )
    (defun XI_IncrementPrimalOrtoFungiblesCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "primal-ofs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"primal-ofs" : (+ x 1)}
            )
        )
    )
    (defun XI_IncrementATSPairsCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "atspairs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"atspairs" : (+ x 1)}
            )
        )
    )
    (defun XI_IncrementTrueFungiblesCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "tfs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"tfs" : (+ x 1)}
            )
        )
    )
    (defun XI_IncrementOrtoFungiblesCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "ofs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"ofs" : (+ x 1)}
            )
        )
    )
    (defun XI_IncrementSemiFungiblesCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "sfs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"sfs" : (+ x 1)}
            )
        )
    )
    (defun XI_IncrementNonFungiblesCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "nfs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"nfs" : (+ x 1)}
            )
        )
    )
    (defun XI_W|PrimalTrueFungible (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|PrimalTrueFungibles (UC_Str position)
            {"primal-tf-id" : id}
        )
    )
    (defun XI_W|PrimalOrtoFungible (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|PrimalOrtoFungibles (UC_Str position)
            {"primal-of-id" : id}
        )
    )
    (defun XI_W|AutostakePair (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|AutostakePairs (UC_Str position)
            {"atspair-id" : id}
        )
    )
    (defun XI_W|TrueFungible (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|TrueFungibles (UC_Str position)
            {"tf-asset" : id}
        )
    )
    (defun XI_W|OrtoFungible (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|OrtoFungibles (UC_Str position)
            {"of-asset" : id}
        )
    )
    (defun XI_W|SemiFungible (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|SemiFungibles (UC_Str position)
            {"sf-asset" : id}
        )
    )
    (defun XI_W|NonFungible (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|NonFungibles (UC_Str position)
            {"nf-asset" : id}
        )
    )
    (defun A_InitialiseCounters ()
        (with-capability (GOV|AOZ_ADMIN)
            (insert AOZ|T|AssetCounter AOZ|COUNTER
                {"primal-tfs"   : 0
                ,"primal-ofs"   : 0
                ,"atspairs"     : 0
                ,"tfs"          : 0
                ,"ofs"          : 0
                ,"sfs"          : 0
                ,"nfs"          : 0
                }
            )
        )
    )
    (defun A_RegisterPrimalTrueFungible (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|PrimalTrueFungible id (+ (UR_CountPrimalTrueFungibles) 1))
            (XI_IncrementPrimalTrueFungiblesCounter)
        )
    )
    (defun A_RegisterPrimalOrtoFungible (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|PrimalOrtoFungible id (+ (UR_CountPrimalOrtoFungibles) 1))
            (XI_IncrementPrimalOrtoFungiblesCounter)
        )
    )
    (defun A_RegisterAutostakePair (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|AutostakePair id (+ (UR_CountATSPairs) 1))
            (XI_IncrementATSPairsCounter)
        )
    )
    (defun A_RegisterTrueFungible (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|TrueFungible id (+ (UR_CountTrueFungibles) 1))
            (XI_IncrementTrueFungiblesCounter)
        )
    )
    (defun A_RegisterOrtoFungible (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|OrtoFungible id (+ (UR_CountOrtoFungibles) 1))
            (XI_IncrementOrtoFungiblesCounter)
        )
    )
    (defun A_RegisterSemiFungible (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|SemiFungible id (+ (UR_CountSemiFungibles) 1))
            (XI_IncrementSemiFungiblesCounter)
        )
    )
    (defun A_RegisterNonFungible (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|NonFungible id (+ (UR_CountNonFungibles) 1))
            (XI_IncrementNonFungiblesCounter)
        )
    )
    (defun C_SetupKosonicATS (index-name:string hot-rbt:string decay:integer)
        (let ((ref-ATS:module{AutostakeV4} ATS))
            (let
                (
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV7} TS01-C2)
                    (patron:string AOZ|SC_NAME)
                    (EsothericKosonID:string (UR_PrimalTrueFungible 2))
                    (AncientKosonID:string (UR_PrimalTrueFungible 3))
                )
                (ref-TS01-C2::ATS|C_AddSecondary patron (ref-ATS::UR_OwnerKonto index-name) index-name EsothericKosonID false)
                (ref-TS01-C2::ATS|C_AddSecondary patron (ref-ATS::UR_OwnerKonto index-name) index-name AncientKosonID false)
                (ref-TS01-C2::ATS|C_AddHotRBT patron (ref-ATS::UR_OwnerKonto index-name) index-name hot-rbt)
                (if (!= decay 0)
                    (ref-TS01-C2::ATS|C_SetHotRecoveryFee patron (ref-ATS::UR_OwnerKonto index-name) index-name 900.0 decay)
                    true
                )
                (ref-TS01-C2::ATS|C_SwitchHotRecovery patron (ref-ATS::UR_OwnerKonto index-name) index-name true)
            )
        ))
)


;; --- tables for 01_AOZ+.pact (8 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table AOZ|T|AssetCounter)
;; (create-table AOZ|T|PrimalTrueFungibles)
;; (create-table AOZ|T|PrimalOrtoFungibles)
;; (create-table AOZ|T|AutostakePairs)
;; (create-table AOZ|T|TrueFungibles)
;; (create-table AOZ|T|OrtoFungibles)
;; (create-table AOZ|T|SemiFungibles)
;; (create-table AOZ|T|NonFungibles)

