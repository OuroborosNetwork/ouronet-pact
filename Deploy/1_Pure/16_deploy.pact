;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 16 of 19
;; This is STEP 16 of 20 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-15 must have run first, including the init steps between deploys.
;; 2 source file(s), 79,242 gas measured in the REPL gas model, 88,033 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/3_Talos/06_TS02-C4.pact
;;   1_SOVEREIGN/STAGE_02/3_Talos/05_TS02-DPAD.pact
;;
;; TOTAL: 1 interface(s), 2 module(s), 4 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/3_Talos/06_TS02-C4.pact
;;      interface  TalosStageTwo_ClientFourV2
;;      module     TS02-C4
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/3_Talos/05_TS02-DPAD.pact
;;      module     TS02-DPAD
;;      table      P|T
;;      table      P|MT
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/3_Talos/06_TS02-C4.pact ================
(interface TalosStageTwo_ClientFourV2
    @doc "Exposes Stage Two Fourth Batch of Client Functions: every client path that can change an \
        \ account's ELITE-AURYN TOTAL, each followed by the eager resettle of that account's \
        \ DEB-allocated score entities. See the file header for why it cannot live in Stage 1."
    (defun GOV|Demiurgoi ())
    (defun UEV_IzEliteAuryn (id:string))
    (defun UEV_AnyEliteAuryn (ids:[string]))
    (defun UEV_AnyEliteRbt (ats-pairs:[string]))
    (defun ELITE|C_ResettleScores:string (ouronet-account:string))
    (defun XI_ResettleIfDebMoved:string (ouronet-account:string deb-before:decimal))
    (defun ELITE|C_Transfer (patron:string executor:string executee:string id:string transfer-amount:decimal method:bool))
    (defun ELITE|C_BulkTransfer (patron:string executor:string executee-lst:[string] id:string transfer-amount-lst:[decimal]))
    (defun ELITE|C_Mint (patron:string executor:string id:string amount:decimal origin:bool))
    (defun ELITE|C_Burn (patron:string executor:string id:string amount:decimal))
    (defun ELITE|C_Wipe (patron:string executor:string executee:string id:string))
    (defun ELITE|C_WipeSlim (patron:string executor:string executee:string id:string amtbw:decimal))
    (defun ELITE|C_Transmute (patron:string executor:string id:string transmute-amount:decimal))
    (defun ELITE|C_MultiTransfer (patron:string executor:string executee:string id-lst:[string] transfer-amount-lst:[decimal] method:bool))
    (defun ELITE|C_MultiBulkTransfer (patron:string executor:string executee-array:[[string]] id-lst:[string] transfer-amount-array:[[decimal]]))
    (defun ELITE|C_ClearDispo (patron:string executor:string))
    (defun ELITE|C_Coil (patron:string executor:string ats:string rt:string amount:decimal))
    (defun ELITE|C_Curl (patron:string executor:string ats1:string ats2:string rt:string amount:decimal))
    (defun ELITE|C_ColdRecovery (patron:string executor:string ats:string ra:decimal))
    (defun ELITE|C_HotRecovery (patron:string executor:string ats:string ra:decimal))
    (defun ELITE|C_DirectRecovery (patron:string executor:string ats:string ra:decimal))
    (defun ELITE|C_UpdateEliteAccount (patron:string account:string))
    (defun ELITE|C_UpdateEliteAccountSquared (patron:string sender:string receiver:string))
    (defun ELITE|C_AddQuantityOrtoFungible (patron:string executor:string id:string nonce:integer amount:decimal))
    (defun ELITE|C_BurnOrtoFungible (patron:string executor:string id:string nonce:integer amount:decimal))
    (defun ELITE|C_MintOrtoFungible (patron:string executor:string id:string amount:decimal meta-data-chain:[object]))
    (defun ELITE|C_WipeSlimOrtoFungible (patron:string executor:string executee:string id:string nonce:integer amount:decimal))
    (defun ELITE|CC_WipeHeavyOrtoFungible (patron:string executor:string executee:string id:string))
    (defun ELITE|C_WipePureOrtoFungible (patron:string executor:string executee:string id:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces}))
    (defun ELITE|C_WipeCleanOrtoFungible (patron:string executor:string executee:string id:string nonces:[integer]))
    (defun ELITE|Cp_WipeSliceOrtoFungible (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces}))
    (defun ELITE|C_TransmitOrtoFungible (patron:string executor:string executee:string id:string nonces:[integer] amounts:[decimal] method:bool))
    (defun ELITE|C_TransferOrtoFungible (patron:string executor:string executee:string id:string nonces:[integer] method:bool))
    (defun ELITE|C_BulkTransferOrtoFungible (patron:string executor:string executee-lst:[string] id:string nonces-array:[[integer]] method:bool))
    (defun ELITE|C_Freeze (patron:string executor:string freeze-output:string dptf:string amount:decimal))
    (defun ELITE|C_RepurposeFrozen (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string))
    (defun ELITE|C_RepurposeReserved (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string))
    (defun ELITE|C_Bless (patron:string executor:string bless-output:string dptf:string amount:decimal))
    (defun ELITE|C_RepurposeBlessed (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string))
    (defun ELITE|C_Vest (patron:string executor:string target-account:string dptf:string amount:decimal offset:integer seconds:integer milestones:integer))
    (defun ELITE|C_Unvest (patron:string executor:string dpof:string nonce:integer))
    (defun ELITE|C_RepurposeVested (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string))
    (defun ELITE|C_Sleep (patron:string executor:string target-account:string dptf:string amount:decimal seconds:integer))
    (defun ELITE|C_Merge (patron:string executor:string dpof:string nonces:[integer]))
    (defun ELITE|C_RepurposeMerge (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string))
    (defun ELITE|C_RepurposeSleeping (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string))
    (defun ELITE|C_Hibernate (patron:string executor:string target-account:string dptf:string amount:decimal dayz:integer))
    (defun ELITE|C_Awake (patron:string executor:string dpof:string nonce:integer))
    (defun ELITE|C_Slumber (patron:string executor:string dpof:string nonces:[integer]))
    (defun ELITE|C_RepurposeSlumber (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string))
    (defun ELITE|C_RepurposeHibernating (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string))
    (defun ELITE|C_KickStart (patron:string executor:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal))
    (defun ELITE|C_Reverse (patron:string executor:string id:string nonce:integer))
    (defun ELITE|C_VestedCoil (patron:string executor:string ats:string coil-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer))
    (defun ELITE|C_VestedCurl (patron:string executor:string ats1:string ats2:string curl-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer))
    (defun ELITE|C_Constrict (patron:string executor:string ats:string rt:string amount:decimal dayz:integer))
    (defun ELITE|C_Brumate (patron:string executor:string ats1:string ats2:string rt:string amount:decimal dayz:integer))
)
(module TS02-C4 GOV
    (implements OuronetPolicyV2)
    (implements TalosStageTwo_ClientFourV2)
    (defconst GOV|MD_TS02-C4                            (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|TS02-C4_ADMIN)))
    (defcap GOV|TS02-C4_ADMIN ()                        (enforce-guard GOV|MD_TS02-C4))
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
    (defcap P|TS ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        (compose-capability (GOV|TS02-C4_ADMIN))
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
        (with-capability (GOV|TS02-C4_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|TS02-C4_ADMIN)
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
        (with-capability (GOV|TS02-C4_ADMIN)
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
        (with-capability (GOV|TS02-C4_ADMIN)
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
                (ref-P|ELITE:module{OuronetPolicyV2} ELITE)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|RPS:module{OuronetPolicyV2} RPS)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|ELITE::P|A_AddIMP mg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|RPS::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
        )
    )
    (defcap SECURE ()
        true
    )
    (defun UEV_IzEliteAuryn (id:string)
        (let
            (
                (ref-ELITE:module{EliteV3} ELITE)
            )
            (enforce (ref-ELITE::URC_IzIdEA id)
                (format "{} is not an Elite-Auryn class token -- use the TS01-C1 DPTF entrypoints" [id]))
        )
    )
    (defun UEV_AnyEliteAuryn (ids:[string])
        (let
            (
                (ref-ELITE:module{EliteV3} ELITE)
            )
            (enforce
                (< 0 (length (filter (lambda (i:string) (ref-ELITE::URC_IzIdEA i)) ids)))
                (format "No id in {} is an Elite-Auryn class token -- use the TS01-C1 DPTF entrypoints" [ids]))
        )
    )
    (defun UEV_AnyEliteRbt (ats-pairs:[string])
        (let
            (
                (ref-ELITE:module{EliteV3} ELITE)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (enforce
                (< 0 (length
                    (filter (lambda (p:string)
                                (or (ref-ELITE::URC_IzIdEA (ref-ATS::UR_ColdRewardBearingToken p))
                                    (ref-ELITE::URC_IzIdEA (ref-ATS::UR_HotRewardBearingToken p))))
                            ats-pairs)))
                (format "No pair in {} bears an Elite-Auryn reward-bearing token -- use the TS01-C2 ATS entrypoints" [ats-pairs]))
        )
    )
    (defun XI_ResettleIfDebMoved:string (ouronet-account:string deb-before:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (if (= deb-before (ref-DALOS::UR_Elite-DEB ouronet-account))
                "deb unchanged -- no score update needed"
                (ELITE|C_ResettleScores ouronet-account)
            )
        )
    )
    (defun ELITE|C_ResettleScores:string (ouronet-account:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV19} RPS)
                )
                (ref-RPS::XE_ResettleUserDebAllocation ouronet-account)
                ouronet-account
            )
        )
    )
    (defun ELITE|C_Transfer (patron:string executor:string executee:string id:string transfer-amount:decimal method:bool)
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (receiver-amount:decimal (ref-TFT::URC_ReceiverAmount id executor executee transfer-amount))
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_Transfer patron executor executee id transfer-amount method)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (if (= receiver-amount transfer-amount)
                    (format "Succesfully transfered {} {} from {} to {}, moving the Full Amount to the Receiver" [transfer-amount id sa-s sa-r])
                    (format "Succesfully transfered {} {} from {} to {}, moving only {} to the Receiver due to DPTF Fee Settings" [transfer-amount id sa-s sa-r receiver-amount])
                )
            )
        )
    )
    (defun ELITE|C_BulkTransfer (patron:string executor:string executee-lst:[string] id:string transfer-amount-lst:[decimal])
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (touched:[string] (distinct (+ executee-lst [executor])))
                    (debs-pre:[decimal]
                        (map (lambda (a:string) (ref-DALOS::UR_Elite-DEB a)) touched))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_MultiBulkTransfer patron executor [executee-lst] [id] [transfer-amount-lst])
                )
                (zip (lambda (acct:string d:decimal) (XI_ResettleIfDebMoved acct d))
                    touched debs-pre)
                (format "Succesfully bulk-transfered {} DPTF from {} to {} Receivers" [id sa-s (length executee-lst)])
            )
        )
    )
    (defun ELITE|C_Mint (patron:string executor:string id:string amount:decimal origin:bool)
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Mint patron executor id amount origin)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (if origin
                    (format "Succesfully premined {} {} on Account {}" [amount id sa])
                    (format "Succesfully minted {} {} on Account {}" [amount id sa])
                )
            )
        )
    )
    (defun ELITE|C_Burn (patron:string executor:string id:string amount:decimal)
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Burn patron executor id amount)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully burned {} {} on Account {}" [amount id sa])
            )
        )
    )
    (defun ELITE|C_Wipe (patron:string executor:string executee:string id:string)
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Wipe patron executor executee id)
                )
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfully wiped all {} from account {}" [id sa])
            )
        )
    )
    (defun ELITE|C_WipeSlim (patron:string executor:string executee:string id:string amtbw:decimal)
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_WipeSlim patron executor executee id amtbw)
                )
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfully wiped {} {} from account {}" [amtbw id sa])
            )
        )
    )
    (defun ELITE|C_Transmute (patron:string executor:string id:string transmute-amount:decimal)
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                )
                (let
                    (
                        (r (ref-IGNIS::XE_CollectIgnis patron
                               (ref-TFT::C_Transmute patron executor id transmute-amount)))
                    )
                    (XI_ResettleIfDebMoved executor deb-pre-executor)
                    r
                )
            )
        )
    )
    (defun ELITE|C_UpdateEliteAccount (patron:string account:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-account:decimal (ref-DALOS::UR_Elite-DEB account))
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                (ref-ELITE::XE_UpdateEliteSingle ea-id account)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::DALOS|URCi_UpdateEliteAccount patron)
                )
                (XI_ResettleIfDebMoved account deb-pre-account)
                (format "Elite Account Data for {} updated succesfully!" [(ref-I|OURONET::OI|UC_ShortAccount account)])
            )
        )
    )
    (defun ELITE|C_UpdateEliteAccountSquared (patron:string sender:string receiver:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-sender:decimal (ref-DALOS::UR_Elite-DEB sender))
                    (deb-pre-receiver:decimal (ref-DALOS::UR_Elite-DEB receiver))
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                (ref-ELITE::XE_UpdateElite ea-id sender receiver)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::DALOS|URCi_UpdateEliteAccountSquared patron)
                )
                (XI_ResettleIfDebMoved sender deb-pre-sender)
                (XI_ResettleIfDebMoved receiver deb-pre-receiver)
                (format "Elite Account Data for {} and {} updated succesfully!" [(ref-I|OURONET::OI|UC_ShortAccount sender) (ref-I|OURONET::OI|UC_ShortAccount receiver)])
            )
        )
    )
    (defun ELITE|C_AddQuantityOrtoFungible (patron:string executor:string id:string nonce:integer amount:decimal)
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_AddQuantity patron executor id nonce amount)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully increased Elite-Auryn DPOF {} nonce {} quantity on Account {} by {}" [id nonce sa amount])
            )
        )
    )
    (defun ELITE|C_BurnOrtoFungible (patron:string executor:string id:string nonce:integer amount:decimal)
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Burn patron executor id nonce amount)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully burned {} Units of Elite-Auryn DPOF {} Nonce {} on Account {}" [amount id nonce sa])
            )
        )
    )
    (defun ELITE|C_MintOrtoFungible (patron:string executor:string id:string amount:decimal meta-data-chain:[object])
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Mint patron executor id amount meta-data-chain)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully minted {} Elite-Auryn {} on Account {}" [amount id sa])
            )
        )
    )
    (defun ELITE|C_WipeSlimOrtoFungible (patron:string executor:string executee:string id:string nonce:integer amount:decimal)
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_WipeSlim patron executor executee id nonce amount)
                )
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfully wiped {} of Elite-Auryn DPOF {} nonce {} from account {}" [amount id nonce se])
            )
        )
    )
    (defun ELITE|CC_WipeHeavyOrtoFungible (patron:string executor:string executee:string id:string)
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::CC_WipeHeavy patron executor executee id)
                )
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfully heavy-wiped all Elite-Auryn DPOF {} from account {}" [id se])
            )
        )
    )
    (defun ELITE|C_WipePureOrtoFungible (patron:string executor:string executee:string id:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces})
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_WipePure patron executor executee id removable-nonces-obj)
                )
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfully pure-wiped Elite-Auryn DPOF {} from account {}" [id se])
            )
        )
    )
    (defun ELITE|C_WipeCleanOrtoFungible (patron:string executor:string executee:string id:string nonces:[integer])
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_WipeClean patron executor executee id nonces)
                )
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfully clean-wiped Elite-Auryn DPOF {} nonces {} from account {}" [id nonces se])
            )
        )
    )
    (defun ELITE|Cp_WipeSliceOrtoFungible (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces})
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-account:decimal (ref-DALOS::UR_Elite-DEB account))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::Cp_WipeSlice id account removable-nonces-obj)
                )
                (XI_ResettleIfDebMoved account deb-pre-account)
                (format "Succesfully slice-wiped Elite-Auryn DPOF {} from account {}" [id sa])
            )
        )
    )
    (defun ELITE|C_TransmitOrtoFungible (patron:string executor:string executee:string id:string nonces:[integer] amounts:[decimal] method:bool)
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (sx:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Transmit patron executor executee id nonces amounts method)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfuly transmited Elite-Auryn DPOF {} nonces {} from {} to {}" [id nonces sx se])
            )
        )
    )
    (defun ELITE|C_TransferOrtoFungible (patron:string executor:string executee:string id:string nonces:[integer] method:bool)
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (sx:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Transfer patron executor executee id nonces method)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfuly transfered Elite-Auryn DPOF {} nonces {} from {} to {}" [id nonces sx se])
            )
        )
    )
    (defun ELITE|C_BulkTransferOrtoFungible (patron:string executor:string executee-lst:[string] id:string nonces-array:[[integer]] method:bool)
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (touched:[string] (distinct (+ executee-lst [executor])))
                    (debs-pre:[decimal]
                        (map (lambda (a:string) (ref-DALOS::UR_Elite-DEB a)) touched))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_BulkTransfer patron executor executee-lst id nonces-array method)
                )
                (zip (lambda (acct:string d:decimal) (XI_ResettleIfDebMoved acct d))
                    touched debs-pre)
                (format "Succesfully bulk-transfered Elite-Auryn DPOF {} from {} to {} Receivers" [id sa-s (length executee-lst)])
            )
        )
    )
    (defun ELITE|C_Freeze (patron:string executor:string freeze-output:string dptf:string amount:decimal)
        (UEV_IzEliteAuryn dptf)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-output:decimal (ref-DALOS::UR_Elite-DEB freeze-output))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-output:string (ref-I|OURONET::OI|UC_ShortAccount freeze-output))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Freeze patron executor freeze-output dptf amount)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved freeze-output deb-pre-output)
                (format "Succesfully froze {} Elite-Auryn {} from {} to {}" [amount dptf s-executor s-output])
            )
        )
    )
    (defun ELITE|C_RepurposeFrozen (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string)
        (UEV_IzEliteAuryn dptf-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeFrozen patron executor executee dptf-to-repurpose repurpose-to)
                )
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed frozen Elite-Auryn {} from {} to {}" [dptf-to-repurpose s-from s-to])
            )
        )
    )
    (defun ELITE|C_RepurposeReserved (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string)
        (UEV_IzEliteAuryn dptf-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeReserved patron executor executee dptf-to-repurpose repurpose-to)
                )
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed reserved Elite-Auryn {} from {} to {}" [dptf-to-repurpose s-from s-to])
            )
        )
    )
    (defun ELITE|C_Bless (patron:string executor:string bless-output:string dptf:string amount:decimal)
        (UEV_IzEliteAuryn dptf)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-output:decimal (ref-DALOS::UR_Elite-DEB bless-output))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-output:string (ref-I|OURONET::OI|UC_ShortAccount bless-output))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Bless patron executor bless-output dptf amount)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved bless-output deb-pre-output)
                (format "Succesfully blessed {} Elite-Auryn {} from {} to {}" [amount dptf s-executor s-output])
            )
        )
    )
    (defun ELITE|C_RepurposeBlessed (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string)
        (UEV_IzEliteAuryn dptf-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeBlessed patron executor executee dptf-to-repurpose repurpose-to)
                )
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed blessed Elite-Auryn {} from {} to {}" [dptf-to-repurpose s-from s-to])
            )
        )
    )
    (defun ELITE|C_Vest (patron:string executor:string target-account:string dptf:string amount:decimal offset:integer seconds:integer milestones:integer)
        (UEV_IzEliteAuryn dptf)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-target:decimal (ref-DALOS::UR_Elite-DEB target-account))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-target:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Vest patron executor target-account dptf amount offset seconds milestones)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved target-account deb-pre-target)
                (format "Succesfully vested {} Elite-Auryn {} from {} to {}" [amount dptf s-executor s-target])
            )
        )
    )
    (defun ELITE|C_Unvest (patron:string executor:string dpof:string nonce:integer)
        (UEV_IzEliteAuryn dpof)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Unvest patron executor dpof nonce)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully unvested Elite-Auryn {} nonce {} on {}" [dpof nonce s-executor])
            )
        )
    )
    (defun ELITE|C_RepurposeVested (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string)
        (UEV_IzEliteAuryn dpof-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeVested patron executor executee dpof-to-repurpose nonce repurpose-to)
                )
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed vested Elite-Auryn {} nonce {} from {} to {}" [dpof-to-repurpose nonce s-from s-to])
            )
        )
    )
    (defun ELITE|C_Sleep (patron:string executor:string target-account:string dptf:string amount:decimal seconds:integer)
        (UEV_IzEliteAuryn dptf)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-target:decimal (ref-DALOS::UR_Elite-DEB target-account))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-target:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Sleep patron executor target-account dptf amount seconds)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved target-account deb-pre-target)
                (format "Succesfully slept {} Elite-Auryn {} from {} to {}" [amount dptf s-executor s-target])
            )
        )
    )
    (defun ELITE|C_Merge (patron:string executor:string dpof:string nonces:[integer])
        (UEV_IzEliteAuryn dpof)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Merge patron executor dpof nonces)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully merged Elite-Auryn {} nonces {} on {}" [dpof nonces s-executor])
            )
        )
    )
    (defun ELITE|C_RepurposeMerge (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string)
        (UEV_IzEliteAuryn dpof-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeMerge patron executor executee dpof-to-repurpose nonces repurpose-to)
                )
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed merged Elite-Auryn {} nonces {} from {} to {}" [dpof-to-repurpose nonces s-from s-to])
            )
        )
    )
    (defun ELITE|C_RepurposeSleeping (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string)
        (UEV_IzEliteAuryn dpof-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeSleeping patron executor executee dpof-to-repurpose nonce repurpose-to)
                )
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed sleeping Elite-Auryn {} nonce {} from {} to {}" [dpof-to-repurpose nonce s-from s-to])
            )
        )
    )
    (defun ELITE|C_Hibernate (patron:string executor:string target-account:string dptf:string amount:decimal dayz:integer)
        (UEV_IzEliteAuryn dptf)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-target:decimal (ref-DALOS::UR_Elite-DEB target-account))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-target:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Hibernate patron executor target-account dptf amount dayz)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved target-account deb-pre-target)
                (format "Succesfully hibernated {} Elite-Auryn {} from {} to {} for {} dayz" [amount dptf s-executor s-target dayz])
            )
        )
    )
    (defun ELITE|C_Awake (patron:string executor:string dpof:string nonce:integer)
        (UEV_IzEliteAuryn dpof)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Awake patron executor dpof nonce)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully awoke Elite-Auryn {} nonce {} on {}" [dpof nonce s-executor])
            )
        )
    )
    (defun ELITE|C_Slumber (patron:string executor:string dpof:string nonces:[integer])
        (UEV_IzEliteAuryn dpof)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Slumber patron executor dpof nonces)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully slumbered Elite-Auryn {} nonces {} on {}" [dpof nonces s-executor])
            )
        )
    )
    (defun ELITE|C_RepurposeSlumber (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string)
        (UEV_IzEliteAuryn dpof-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeSlumber patron executor executee dpof-to-repurpose nonces repurpose-to)
                )
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed slumbered Elite-Auryn {} nonces {} from {} to {}" [dpof-to-repurpose nonces s-from s-to])
            )
        )
    )
    (defun ELITE|C_RepurposeHibernating (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string)
        (UEV_IzEliteAuryn dpof-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeHibernating patron executor executee dpof-to-repurpose nonce repurpose-to)
                )
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed hibernating Elite-Auryn {} nonce {} from {} to {}" [dpof-to-repurpose nonce s-from s-to])
            )
        )
    )
    (defun ELITE|C_KickStart (patron:string executor:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_KickStart patron executor ats rt-amounts rbt-request-amount)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully kickstarted Elite-Auryn ATS-Pair {} requesting {} RBT" [ats rbt-request-amount])
            )
        )
    )
    (defun ELITE|C_Reverse (patron:string executor:string id:string nonce:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                )
                (UEV_AnyEliteRbt [(ref-DPOF::UR_RewardBearingToken id)])
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_Recover patron executor id nonce)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully reversed Elite-Auryn hot-RBT {} nonce {}" [id nonce])
            )
        )
    )
    (defun ELITE|C_VestedCoil (patron:string executor:string ats:string coil-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer)
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-target:decimal (ref-DALOS::UR_Elite-DEB target-account))
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-VST:module{VestingV5} VST)
                    (coil-data:object{AutostakeV4.CoilData}
                        (ref-ATS::URC_RewardBearingTokenAmounts ats coil-token amount)
                    )
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (s-target:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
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
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved target-account deb-pre-target)
                (format "Succesfully coiled {} {} on Elite ATS-Pair {} vesting {} to {}" [amount coil-token ats c-rbt-amount s-target])
            )
        )
    )
    (defun ELITE|C_VestedCurl (patron:string executor:string ats1:string ats2:string curl-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer)
        (UEV_AnyEliteRbt [ats1 ats2])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-target:decimal (ref-DALOS::UR_Elite-DEB target-account))
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-VST:module{VestingV5} VST)
                    (coil1-data:object{AutostakeV4.CoilData}
                        (ref-ATS::URC_RewardBearingTokenAmounts ats1 curl-token amount)
                    )
                    (coil2-data:object{AutostakeV4.CoilData}
                        (ref-ATS::URC_RewardBearingTokenAmounts ats2 (at "rbt-id" coil1-data) (at "rbt-amount" coil1-data))
                    )
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (s-target:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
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
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved target-account deb-pre-target)
                (format "Succesfully curled {} {} on Elite ATS-Pairs {} and {} vesting {} to {}" [amount curl-token ats1 ats2 c-rbt2-amount s-target])
            )
        )
    )
    (defun ELITE|C_Constrict (patron:string executor:string ats:string rt:string amount:decimal dayz:integer)
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-VST:module{VestingV5} VST)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Constrict patron executor ats rt amount dayz)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully constricted {} {} on Elite ATS-Pair {} for {} dayz" [amount rt ats dayz])
            )
        )
    )
    (defun ELITE|C_Brumate (patron:string executor:string ats1:string ats2:string rt:string amount:decimal dayz:integer)
        (UEV_AnyEliteRbt [ats1 ats2])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-VST:module{VestingV5} VST)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Brumate patron executor ats1 ats2 rt amount dayz)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully brumated {} {} on Elite ATS-Pairs {} and {} for {} dayz" [amount rt ats1 ats2 dayz])
            )
        )
    )
    (defun ELITE|C_MultiTransfer (patron:string executor:string executee:string id-lst:[string] transfer-amount-lst:[decimal] method:bool)
        (UEV_AnyEliteAuryn id-lst)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_MultiTransfer patron executor executee id-lst transfer-amount-lst method)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfully multi-transfered {} DPTFs from {} to {}" [(length id-lst) sa-s sa-r])
            )
        )
    )
    (defun ELITE|C_MultiBulkTransfer (patron:string executor:string executee-array:[[string]] id-lst:[string] transfer-amount-array:[[decimal]])
        (UEV_AnyEliteAuryn id-lst)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (touched:[string]
                        (distinct (+ (fold (+) [] executee-array) [executor])))
                    (debs-pre:[decimal]
                        (map (lambda (a:string) (ref-DALOS::UR_Elite-DEB a)) touched))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_MultiBulkTransfer patron executor executee-array id-lst transfer-amount-array)
                )
                (zip (lambda (acct:string d:decimal) (XI_ResettleIfDebMoved acct d))
                    touched debs-pre)
                (format "Succesfully multi-bulk-transfered {} DPTFs from Sender {} to {} Individual Receiver Lists" [(length id-lst) sa-s (length executee-array)])
            )
        )
    )
    (defun ELITE|C_ClearDispo (patron:string executor:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-TFT:module{TrueFungibleTransferV5} TFT)
                )
                (let
                    (
                        (r (ref-IGNIS::XE_CollectIgnis patron
                               (ref-TFT::C_ClearDispo patron executor executor)))
                    )
                    (XI_ResettleIfDebMoved executor deb-pre-executor)
                    r
                )
            )
        )
    )
    (defun ELITE|C_Coil (patron:string executor:string ats:string rt:string amount:decimal)
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ATSU::C_Coil patron executor ats rt amount)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully coiled {} {} on ATS-Pair {} generating {} RBT Tokens" [amount rt ats (at 0 (at "output" ico))])
            )
        )
    )
    (defun ELITE|C_Curl (patron:string executor:string ats1:string ats2:string rt:string amount:decimal)
        (UEV_AnyEliteRbt [ats1 ats2])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ATSU::C_Curl patron executor ats1 ats2 rt amount)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully curled {} {} on ATS-Pairs {} and {} generating {} RBT Tokens of the second ATS-Pair" 
                    [amount rt ats1 ats2 (at 0 (at "output" ico))]
                )
            )
        )
    )
    (defun ELITE|C_ColdRecovery (patron:string executor:string ats:string ra:decimal)
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_ColdRecovery patron executor ats ra)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully placed {} {} ATS-Pair RBT into Cold Recovery" [ra ats])
            )
        )
    )
    (defun ELITE|C_HotRecovery (patron:string executor:string ats:string ra:decimal)
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_HotRecovery patron executor ats ra)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully converted {} RBT to Hot-RBT on ATS-Pair {}" [ra ats])
            )
        )
    )
    (defun ELITE|C_DirectRecovery (patron:string executor:string ats:string ra:decimal)
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_DirectRecovery patron executor ats ra)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully recovered directly {} RBT Token on ATS-Pair {}" [ra ats])
            )
        )
    ))


;; --- tables for 06_TS02-C4.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/3_Talos/05_TS02-DPAD.pact ==============
;; TalosStageTwo_DemiPadV4: already deployed and unchanged -- see LIVE_INTERFACES

(module TS02-DPAD GOV
    (implements OuronetPolicyV2)
    (implements TalosStageTwo_DemiPadV4)
    (defconst GOV|MD_TS02-DPAD                          (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|TS02-DPAD_ADMIN)))
    (defcap GOV|TS02-DPAD_ADMIN ()                      (enforce-guard GOV|MD_TS02-DPAD))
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
    (defcap P|TS ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (gap:bool (ref-DALOS::UR_GAP))
            )
            (enforce (not gap) "While Global Administrative Pause is online, no executor Functions can be executed")
            (compose-capability (P|TALOS-SUMMONER))
        )
    )
    (defcap P|TALOS-SUMMONER ()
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
        (with-capability (GOV|TS02-DPAD_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|TS02-DPAD_ADMIN)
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
        (with-capability (GOV|TS02-DPAD_ADMIN)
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
        (with-capability (GOV|TS02-DPAD_ADMIN)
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
                (ref-P|TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                (ref-P|DPAD:module{OuronetPolicyV2} DEMIPAD)
                (ref-P|DPDC:module{OuronetPolicyV2} DPDC)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|TS01-A::P|A_AddIMP mg)
            (ref-P|DPAD::P|A_AddIMP mg)
            (ref-P|DPDC::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )
    (defcap SECURE ()
        true
    )
    (defun UC_ShortAccount:string (account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UC_ShortAccount account)
        )
    )
    (defun A_RegisterAssetToLaunchpad (patron:string executor:string asset-id:string fungibility:[bool])
        (with-capability (P|TALOS-SUMMONER)
            (let
                (
                    (ref-TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                    (ref-DPDC:module{DpdcV4} DPDC)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (lpad:string (ref-DEMIPAD::GOV|DEMIPAD|SC_NAME))
                    (tf:[bool] [true true])
                    (of:[bool] [true false])
                    (sf:[bool] [false true])
                    (nf:[bool] [false false])
                    (f:bool false)
                )
                (ref-DEMIPAD::A_RegisterAssetToLaunchpad patron executor asset-id fungibility)
                (cond
                    ((= fungibility tf) (ref-TS01-A::DPTF|A_DeployAccount patron patron lpad asset-id))
                    ((= fungibility of) (ref-TS01-A::DPOF|A_DeployAccount patron patron lpad asset-id))
                    ((= fungibility sf) (ref-DPDC::XBv_DeployAccountSFT lpad asset-id f f f f f f f f f f f))
                    ((= fungibility nf) (ref-DPDC::XBv_DeployAccountNFT lpad asset-id f f f f f f f f f f))
                    true
                )
            )
        )
    )
    (defun A_ToggleOpenForBusiness (executor:string asset-id:string toggle:bool)
        (with-capability (P|TALOS-SUMMONER)
            (let
                (
                    (ref-DALOS-G:module{OuronetDalosV5} DALOS)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                )
                (ref-DEMIPAD::A_ToggleOpenForBusiness (ref-DALOS-G::GOV|DALOS|SC_NAME) executor asset-id toggle)
            )
        )
    )
    (defun A_DefinePrice (executor:string asset-id:string price:object)
        (with-capability (P|TALOS-SUMMONER)
            (let
                (
                    (ref-DALOS-G:module{OuronetDalosV5} DALOS)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                )
                (ref-DEMIPAD::A_DefinePrice (ref-DALOS-G::GOV|DALOS|SC_NAME) executor asset-id price)
            )
        )
    )
    (defun A_ToggleRetrieval (executor:string asset-id:string toggle:bool)
        (with-capability (P|TALOS-SUMMONER)
            (let
                (
                    (ref-DALOS-G:module{OuronetDalosV5} DALOS)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                )
                (ref-DEMIPAD::A_ToggleRetrieval (ref-DALOS-G::GOV|DALOS|SC_NAME) executor asset-id toggle)
            )
        )
    )
    (defun DEMIPAD|C_Deposit (patron:string executor:string asset-id:string amount-in-dollars:decimal type:integer direct-injection:bool max-cost:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (sd:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DEMIPAD::C_Deposit patron executor asset-id amount-in-dollars type direct-injection max-cost)
                )
                (format "Succesfuly deposited {} $ worth against {} into Demipad from {}." [amount-in-dollars asset-id sd])
            )
        )
    )
    (defun DEMIPAD|C_Withdraw (patron:string executor:string asset-id:string type:integer destination:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (retrieval-amount:decimal (ref-DEMIPAD::URv_Funds asset-id type))
                    (working-id:string
                        (if (= type 1)
                            (ref-DALOS::UR_WrappedStoaID)
                            (if (= type 2)
                                (ref-DALOS::UR_SilverStoaID)
                                (ref-DALOS::UR_OuroborosID)
                            )
                        )
                    )
                    (sd:string (ref-I|OURONET::OI|UC_ShortAccount destination))
                )
                (ref-DEMIPAD::C_Withdraw patron executor asset-id type destination)
                (format "Succesfuly withdrawn {} {} from Demipad to {}." [retrieval-amount working-id sd])
            )
        )
    )
    (defun DEMIPAD|C_FuelTrueFungible (patron:string executor:string asset-id:string amount:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-DEMIPAD::C_TransmitTrueFungible patron executor asset-id amount true)
                (format "Succesfuly fueled {} {} to Demiourgos Launchpad from Account {}" [amount asset-id sa-s])
            )
        )
    )
    (defun DEMIPAD|C_FuelOrtoFungible (patron:string executor:string asset-id:string nonces:[integer])
        (with-capability (P|TS)
            (let
                (
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-DEMIPAD::C_TransmitOrtoFungible patron executor asset-id nonces true)
                (format "Succesfuly fueled {} Nonces {} to Demiourgos Launchpad from Account {}" [asset-id nonces sa-s])
            )
        )
    )
    (defun DEMIPAD|C_FuelSemiFungible (patron:string executor:string asset-id:string nonces:[integer] amounts:[integer])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (c:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DEMIPAD::C_TransmitSemiFungibles patron executor asset-id nonces amounts true)
                )
                (format "Succesfuly fueled {} Nonces {} with Amounts {} to Demiourgos Launchpad from Account {}" [asset-id nonces amounts c])
            )
        )
    )
    (defun DEMIPAD|C_FuelNonFungible (patron:string executor:string asset-id:string nonces:[integer] amounts:[integer])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (c:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DEMIPAD::C_TransmitNonFungibles patron executor asset-id nonces amounts true)
                )
                (format "Succesfuly fueled {} Nonces {} with Amounts {} to Demiourgos Launchpad from Account {}" [asset-id nonces amounts c])
            )
        )
    )
    (defun DEMIPAD|C_RetrieveTrueFungible (patron:string executor:string asset-id:string amount:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-DEMIPAD::C_TransmitTrueFungible patron executor asset-id amount false)
                (format "Succesfuly retrieved {} {} from Demiourgos Launchpad to Account {}" [amount asset-id sa-s])
            )
        )
    )
    (defun DEMIPAD|C_RetrieveOrtoFungible (patron:string executor:string asset-id:string nonces:[integer])
        (with-capability (P|TS)
            (let
                (
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-DEMIPAD::C_TransmitOrtoFungible patron executor asset-id nonces false)
                (format "Succesfuly retrieved {} Nonces {} from Demiourgos Launchpad to Account {}" [asset-id nonces sa-s])
            )
        )
    )
    (defun DEMIPAD|C_RetrieveSemiFungible (patron:string executor:string asset-id:string nonces:[integer] amounts:[integer])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (c:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DEMIPAD::C_TransmitSemiFungibles patron executor asset-id nonces amounts false)
                )
                (format "Succesfuly retrieved {} Nonces {} with Amounts {} from Demiourgos Launchpad to Account {}" [asset-id nonces amounts c])
            )
        )
    )
    (defun DEMIPAD|C_RetrieveNonFungible (patron:string executor:string asset-id:string nonces:[integer] amounts:[integer])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (c:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DEMIPAD::C_TransmitNonFungibles patron executor asset-id nonces amounts false)
                )
                (format "Succesfuly retrieved {} Nonces {} with Amounts {} from Demiourgos Launchpad to Account {}" [asset-id nonces amounts c])
            )
        )
    )
)


;; --- tables for 05_TS02-DPAD.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

