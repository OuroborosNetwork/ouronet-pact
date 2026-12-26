;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 15 of 16
;; This is STEP 15 of 16 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-14 must have run first, including the init steps between deploys.
;; 10 source file(s), 308,271 gas measured in the REPL gas model, 302,684 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/3_Talos/06_TS02-C4.pact
;;   1_SOVEREIGN/STAGE_02/3_Talos/05_TS02-DPAD.pact
;;   2_CITIZEN/7_Launchpad/1_Spark/01_Spark.pact
;;   2_CITIZEN/7_Launchpad/2_Snakes/02_Snakes.pact
;;   2_CITIZEN/7_Launchpad/3_Custodians/03_Custodians.pact
;;   2_CITIZEN/7_Launchpad/4_StoicPay/04_STOICPAY.pact
;;   2_CITIZEN/7_Launchpad/5_StoicIco/05_STOAICO.pact
;;   2_CITIZEN/7_Launchpad/99_TS02-CPAD.pact
;;   1_SOVEREIGN/STAGE_02/Z_Reads/01_INFO-TWO.pact
;;   2_CITIZEN/4_BunniesMinter/02_KBunnies.pact
;;
;; TOTAL: 1 interface(s), 10 module(s), 22 table(s)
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
;;   -- 2_CITIZEN/7_Launchpad/1_Spark/01_Spark.pact
;;      module     DEMIPAD-SPARK
;;      table      P|T
;;      table      P|MT
;;      table      SPARK|T|Properties
;;   -- 2_CITIZEN/7_Launchpad/2_Snakes/02_Snakes.pact
;;      module     DEMIPAD-SNAKES
;;      table      P|T
;;      table      P|MT
;;      table      SNAKES|T|Properties
;;   -- 2_CITIZEN/7_Launchpad/3_Custodians/03_Custodians.pact
;;      module     DEMIPAD-CUSTODIANS
;;      table      P|T
;;      table      P|MT
;;      table      CUSTODIANS|T|Properties
;;   -- 2_CITIZEN/7_Launchpad/4_StoicPay/04_STOICPAY.pact
;;      module     DEMIPAD-STOICPAY
;;      table      P|T
;;      table      P|MT
;;      table      KPAY|T|Properties
;;   -- 2_CITIZEN/7_Launchpad/5_StoicIco/05_STOAICO.pact
;;      module     STOAICO
;;      table      P|T
;;      table      P|MT
;;      table      STOAICO|T|User
;;      table      STOAICO|T|General
;;   -- 2_CITIZEN/7_Launchpad/99_TS02-CPAD.pact
;;      module     TS02-CPAD
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/Z_Reads/01_INFO-TWO.pact
;;      module     INFO-TWO
;;   -- 2_CITIZEN/4_BunniesMinter/02_KBunnies.pact
;;      module     KBN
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
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Mint patron executor id amount origin)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executor)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Burn patron executor id amount)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executor)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Wipe patron executor executee id)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executee)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_WipeSlim patron executor executee id amtbw)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executee)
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
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_AddQuantity patron executor id nonce amount)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executor)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Burn patron executor id nonce amount)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executor)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Mint patron executor id amount meta-data-chain)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executor)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_WipeSlim patron executor executee id nonce amount)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executee)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::CC_WipeHeavy patron executor executee id)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executee)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_WipePure patron executor executee id removable-nonces-obj)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executee)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_WipeClean patron executor executee id nonces)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executee)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::Cp_WipeSlice id account removable-nonces-obj)
                )
                (ref-ELITE::XE_UpdateEliteSingle id account)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sx:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Transmit patron executor executee id nonces amounts method)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executor)
                (ref-ELITE::XE_UpdateEliteSingle id executee)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sx:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Transfer patron executor executee id nonces method)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executor)
                (ref-ELITE::XE_UpdateEliteSingle id executee)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_BulkTransfer patron executor executee-lst id nonces-array method)
                )
                (map (lambda (a:string) (ref-ELITE::XE_UpdateEliteSingle id a)) touched)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-output:string (ref-I|OURONET::OI|UC_ShortAccount freeze-output))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Freeze patron executor freeze-output dptf amount)
                )
                (ref-ELITE::XE_UpdateEliteSingle dptf executor)
                (ref-ELITE::XE_UpdateEliteSingle dptf freeze-output)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeFrozen patron executor executee dptf-to-repurpose repurpose-to)
                )
                (ref-ELITE::XE_UpdateEliteSingle dptf-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dptf-to-repurpose repurpose-to)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeReserved patron executor executee dptf-to-repurpose repurpose-to)
                )
                (ref-ELITE::XE_UpdateEliteSingle dptf-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dptf-to-repurpose repurpose-to)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-output:string (ref-I|OURONET::OI|UC_ShortAccount bless-output))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Bless patron executor bless-output dptf amount)
                )
                (ref-ELITE::XE_UpdateEliteSingle dptf executor)
                (ref-ELITE::XE_UpdateEliteSingle dptf bless-output)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeBlessed patron executor executee dptf-to-repurpose repurpose-to)
                )
                (ref-ELITE::XE_UpdateEliteSingle dptf-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dptf-to-repurpose repurpose-to)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-target:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Vest patron executor target-account dptf amount offset seconds milestones)
                )
                (ref-ELITE::XE_UpdateEliteSingle dptf executor)
                (ref-ELITE::XE_UpdateEliteSingle dptf target-account)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Unvest patron executor dpof nonce)
                )
                (ref-ELITE::XE_UpdateEliteSingle dpof executor)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeVested patron executor executee dpof-to-repurpose nonce repurpose-to)
                )
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose repurpose-to)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-target:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Sleep patron executor target-account dptf amount seconds)
                )
                (ref-ELITE::XE_UpdateEliteSingle dptf executor)
                (ref-ELITE::XE_UpdateEliteSingle dptf target-account)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Merge patron executor dpof nonces)
                )
                (ref-ELITE::XE_UpdateEliteSingle dpof executor)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeMerge patron executor executee dpof-to-repurpose nonces repurpose-to)
                )
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose repurpose-to)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeSleeping patron executor executee dpof-to-repurpose nonce repurpose-to)
                )
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose repurpose-to)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-target:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Hibernate patron executor target-account dptf amount dayz)
                )
                (ref-ELITE::XE_UpdateEliteSingle dptf executor)
                (ref-ELITE::XE_UpdateEliteSingle dptf target-account)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Awake patron executor dpof nonce)
                )
                (ref-ELITE::XE_UpdateEliteSingle dpof executor)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Slumber patron executor dpof nonces)
                )
                (ref-ELITE::XE_UpdateEliteSingle dpof executor)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeSlumber patron executor executee dpof-to-repurpose nonces repurpose-to)
                )
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose repurpose-to)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeHibernating patron executor executee dpof-to-repurpose nonce repurpose-to)
                )
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose repurpose-to)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_KickStart patron executor ats rt-amounts rbt-request-amount)
                )
                (ref-ELITE::XE_UpdateEliteSingle ea-id executor)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                (UEV_AnyEliteRbt [(ref-DPOF::UR_RewardBearingToken id)])
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_Recover patron executor id nonce)
                )
                (ref-ELITE::XE_UpdateEliteSingle ea-id executor)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-VST:module{VestingV5} VST)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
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
                (ref-ELITE::XE_UpdateEliteSingle ea-id executor)
                (ref-ELITE::XE_UpdateEliteSingle ea-id target-account)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-VST:module{VestingV5} VST)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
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
                (ref-ELITE::XE_UpdateEliteSingle ea-id executor)
                (ref-ELITE::XE_UpdateEliteSingle ea-id target-account)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ref-VST:module{VestingV5} VST)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Constrict patron executor ats rt amount dayz)
                )
                (ref-ELITE::XE_UpdateEliteSingle ea-id executor)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ref-VST:module{VestingV5} VST)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Brumate patron executor ats1 ats2 rt amount dayz)
                )
                (ref-ELITE::XE_UpdateEliteSingle ea-id executor)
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
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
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
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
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

;; ===== 2_CITIZEN/7_Launchpad/1_Spark/01_Spark.pact =================
;; SparksV4: already deployed and unchanged -- see LIVE_INTERFACES

(module DEMIPAD-SPARK GOV
    (implements OuronetPolicyV2)
    (implements SparksV4)
    (defconst GOV|MD_SPARK                              (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|SPARK_ADMIN)))
    (defcap GOV|SPARK_ADMIN ()                          (enforce-guard GOV|MD_SPARK))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|DEMIPAD|SC_NAME ()
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
            )
            (ref-DEMIPAD::GOV|DEMIPAD|SC_NAME)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|SPARK|CALLER ()
        true
    )
    (defcap P|PAD-SPARK|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|SPARK|CALLER))
        (compose-capability (SECURE))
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
        (with-capability (GOV|SPARK_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|SPARK_ADMIN)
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
        (with-capability (GOV|SPARK_ADMIN)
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
        (with-capability (GOV|SPARK_ADMIN)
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
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|VST:module{OuronetPolicyV2} VST)
                (ref-P|DPAD:module{OuronetPolicyV2} DEMIPAD)
                (mg:guard (create-capability-guard (P|SPARK|CALLER)))
            )
            (ref-P|DPAD::P|A_Add
                "SPARK|RemoteGov"
                (create-capability-guard (P|PAD-SPARK|REMOTE-GOV))
            )
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|VST::P|A_AddIMP mg)
            (ref-P|DPAD::P|A_AddIMP mg)
        )
    )
    (defconst DEMIPAD|SC_NAME                           (GOV|DEMIPAD|SC_NAME))
    (defconst SPARK|INFO                                (CT_Info))
    (defconst BAR                                       (CT_Bar))
    (defschema SPARK|PropertiesSchema
        spark-id:string
    )
    (deftable SPARK|T|Properties:{SPARK|PropertiesSchema})
    (defcap SECURE ()
        true
    )
    (defcap SPARK|C>BUY (sparks-amount:integer)
        @event
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (spark-id:string (UR_SparkID))
                (remaining-supply:decimal (ref-DPTF::UR_AccountSupply spark-id DEMIPAD|SC_NAME))
                (amount:decimal (dec sparks-amount))
            )
            (enforce (<= amount remaining-supply) "Remaining Amount surpassed!")
            (compose-capability (P|PAD-SPARK|REMOTE-GOV))
            (compose-capability (P|SECURE-CALLER))
        )
    )
    (defcap SPARK|C>REEDEM-ALL (account-to-redeem:string)
        @event
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (spark-id:string (UR_SparkID))
                (supply:decimal (ref-DPTF::UR_AccountSupply spark-id account-to-redeem))
            )
            (compose-capability (SPARK|C>X_REEDEM account-to-redeem supply))
        )
    )
    (defcap SPARK|C>REEDEM-FEW (account-to-redeem:string redemption-quantity:decimal)
        @event
        (compose-capability (SPARK|C>X_REEDEM account-to-redeem redemption-quantity))
    )
    (defcap SPARK|C>X_REEDEM (account-to-redeem:string redemption-quantity:decimal)
        (compose-capability (GOV|SPARK_ADMIN))
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (spark-id:string (UR_SparkID))
                (supply:decimal (ref-DPTF::UR_AccountSupply spark-id account-to-redeem))
            )
            (ref-DPTF::CAP_Owner spark-id)
            (enforce 
                (and
                    (> redemption-quantity 0.0)
                    (<= redemption-quantity supply)
                )
                "Invalid Redemmption Amount"
            )
            (compose-capability (P|SECURE-CALLER))
            (compose-capability (P|PAD-SPARK|REMOTE-GOV))
        )
    )
    (defun CT_Info ()                                   (at 0 ["spark-data-key"]))
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UR_SparkID:string ()
        (at "spark-id" (read SPARK|T|Properties SPARK|INFO ["spark-id"]))
    )
    (defun UR_BoostPromille:decimal ()
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
            )
            (at "boost" (ref-DEMIPAD::UR_Price (UR_SparkID)))
        )
    )
    (defun UR_IzOpenForBusiness:bool ()
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
            )
            (ref-DEMIPAD::UR_OpenForBusiness (UR_SparkID))
        )
    )
    (defun UR_FrozenSparkID:string ()
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (ref-DPTF::UR_Frozen (UR_SparkID))
        )
    )
    (defun UR_Sparks (account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (spark-id:string (UR_SparkID))
                (f-spark-id:string (UR_FrozenSparkID))
            )
            {"spark-id"         : spark-id
            ,"f-spark-id"       : f-spark-id
            ,"spark-supply"     : (ref-DPTF::UR_AccountSupply spark-id account)
            ,"f-spark-supply"   : (ref-DPTF::UR_AccountSupply f-spark-id account)
            ,"iz-sale"          : (UR_IzOpenForBusiness)
            ,"boost-promile"    : (UR_BoostPromille)
            ,"left-for-sale"    : (ref-DPTF::UR_AccountSupply spark-id DEMIPAD|SC_NAME)
            ,"sparks-supply"    : (ref-DPTF::UR_Supply spark-id)
            ,"f-sparks-supply"  : (ref-DPTF::UR_Supply f-spark-id)
            ,"stoa-spark-cost"   : (URC_SparkCost)
            ,"redemption-value" : (URC_SparkRedemptionCost)
            ,"native-max"       : (URC_GetMaxBuy account true)
            ,"wstoa-max"         : (URC_GetMaxBuy account false)
            ,"account-ignis"    : (ref-DPTF::UR_AccountSupply (ref-DALOS::UR_IgnisID) account)
            ,"ignis-collection" : (ref-DALOS::UR_VirtualToggle)}
        )
    )
    (defun URC_GetMaxBuy:integer (account:string native:bool)
        (let
            (
                (ref-coin:module{stoa-ns.fungible-v1} coin)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (k-account:string (ref-DALOS::UR_AccountStoa account))
                (wstoa:string (ref-DALOS::UR_WrappedStoaID))
                (spark-id:string (UR_SparkID))
                (spark-price:decimal (at "pid" (ref-DEMIPAD::UR_Price spark-id)))
                (still-for-sale:decimal (ref-DPTF::UR_AccountSupply spark-id DEMIPAD|SC_NAME))
                (client-stoa-supply:decimal
                    (if native
                        (ref-coin::get-balance k-account)
                        (ref-DPTF::UR_AccountSupply wstoa account)
                    )
                )
                (client-stoa-value-in-dollarz:decimal (floor (* client-stoa-supply stoa-pid) 2))
                (can-buy-with-client-supply:decimal (floor (/ client-stoa-value-in-dollarz spark-price)))
            )
            (floor
                (if (<= can-buy-with-client-supply still-for-sale)
                    can-buy-with-client-supply
                    still-for-sale
                )
            )
        )
    )
    (defun URC_SparkCost:decimal ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (spark-id:string (UR_SparkID))
                (spark-price:decimal (at "pid" (ref-DEMIPAD::UR_Price spark-id)))
            )
            (floor (/ spark-price stoa-pid) stoa-prec)
        )
    )
    (defun URC_SparkRedemptionCost:decimal ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (boost:decimal (UR_BoostPromille))
            )
            (floor (/ (+ 1.0 (/ boost 1000.0)) stoa-pid) stoa-prec)
        )
    )
    (defun URC_CustomSparkRedemptionCost:decimal (custom-stoa-pid:decimal)
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
                (boost:decimal (UR_BoostPromille))
            )
            (floor (/ (+ 1.0 (/ boost 1000.0)) custom-stoa-pid) stoa-prec)
        )
    )
    (defun URC_AccountRedemptionAmount:decimal (account:string)
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (spark-id:string (UR_SparkID))
                (supply:decimal (ref-DPTF::UR_AccountSupply spark-id account))
                (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
                (rc:decimal (URC_SparkRedemptionCost))
            )
            (floor (* supply rc) stoa-prec)
        )
    )
    (defun URC_SparkAmountCosts:object{DemiourgosLaunchpadV3.Costs} (amount:integer)
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (spark-id:string (UR_SparkID))
                (spark-price:decimal (at "pid" (ref-DEMIPAD::UR_Price spark-id)))
            )
            (ref-DEMIPAD::UDC_Costs
                (* (dec amount) spark-price)
                (floor (* (/ spark-price stoa-pid) (dec amount)) stoa-prec)
            )
        )
    )
    (defun URCi_BuySparks:decimal (buyer:string sparks-amount:integer iz-native:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (spark-id:string (UR_SparkID))
                (pid:decimal (at "pid" (URC_SparkAmountCosts sparks-amount)))
                (type:integer (if iz-native 0 1))
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                   (ref-DEMIPAD::URCi_Deposit buyer spark-id pid type false))
               (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                   (ref-TFT::URCi_Transfer spark-id DEMIPAD|SC_NAME buyer (dec sparks-amount))))
        )
    )
    (defun INFO_BuySparks:object{OuronetInfoV4.ClientInfo} (patron:string buyer:string sparks-amount:integer iz-native:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (spark-id:string (UR_SparkID))
                (costs:object{DemiourgosLaunchpadV3.Costs} (URC_SparkAmountCosts sparks-amount))
                (pid:decimal (at "pid" costs))
                (wstoa:decimal (at "wstoa" costs))
                (pay:string (if iz-native "Native STOA" "OWS (Wrapped STOA)"))
                (sb:string (ref-I|OURONET::OI|UC_ShortAccount buyer))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [ (format "Operation: Buy {} {} Sparks for {} (pure-citizen, Sigma-billed)." [sparks-amount spark-id sb])
                  (format "Acquisition cost: {} $ paid as {} {} (not a protocol fee)." [pid wstoa pay])
                  "Executes via TS02-CPAD.SPARK|C_BuySparks (the sole gas-funded path)." ]
                [ (format "Acquired {} {} Sparks." [sparks-amount spark-id]) ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (URCi_BuySparks buyer sparks-amount iz-native))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun URCi_RedeemSparks:decimal (redemption-payer:string account-to-redeem:string redemption-quantity:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-VST:module{VestingV5} VST)
                (spark-id:string (UR_SparkID))
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (redemption-value:decimal (floor (* (URC_SparkRedemptionCost) redemption-quantity) 12))
            )
            (fold (+) 0.0
                [ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                      (ref-TFT::URCi_Transfer wstoa-id redemption-payer account-to-redeem redemption-value))
                  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFreezeAccount spark-id))
                  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_WipeSlim spark-id))
                  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFreezeAccount spark-id))
                  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Mint spark-id DEMIPAD|SC_NAME false))
                  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                      (ref-VST::URCi_Freeze DEMIPAD|SC_NAME account-to-redeem spark-id redemption-quantity)) ])
        )
    )
    (defun INFO_RedeemSparks:object{OuronetInfoV4.ClientInfo} (patron:string redemption-payer:string account-to-redeem:string redemption-quantity:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (spark-id:string (UR_SparkID))
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (redemption-value:decimal (floor (* (URC_SparkRedemptionCost) redemption-quantity) 12))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account-to-redeem))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [ (format "Operation: Redeem {} {} from {} (pure-citizen, Sigma-billed)." [redemption-quantity spark-id sa])
                  (format "Returns {} {} to the account (a refund, not a cost)." [redemption-value wstoa-id]) ]
                [ (format "Redeemed {} {} for {} {}." [redemption-quantity spark-id redemption-value wstoa-id]) ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (URCi_RedeemSparks redemption-payer account-to-redeem redemption-quantity))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun URC_Acquire:[string]
        (buyer:string amount:integer iz-native:bool slippage:decimal)
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (asset-id:string (UR_SparkID))
                (type:integer (if iz-native 0 1))
                (pid:decimal (at "pid" (URC_SparkAmountCosts amount)))
            )
            (ref-DEMIPAD::URC_Acquire buyer asset-id pid type slippage)
        )
    )
    (defun CAP_Acquire
        (buyer:string amount:integer iz-native:bool)
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (asset-id:string (UR_SparkID))
                (type:integer (if iz-native 0 1))
                (pid:decimal (at "pid" (URC_SparkAmountCosts amount)))
            )
            (ref-DEMIPAD::CAP_Acquire buyer asset-id pid type)
        )
    )
    (defun XI_RedeemSparks 
        (patron:string redemption-payer:string account-to-redeem:string redemption-quantity:decimal)
        (let ((ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF))
            (require-capability (SECURE))
            (let
                (
                    (ref-U|CT:module{OuronetConstantsV2} U|CT)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV5} TS01-C1)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV8} TS01-C2)
                    (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
                    (spark-id:string (UR_SparkID))
                    (spark-redemption-cost:decimal (URC_SparkRedemptionCost))
                    (redemption-value:decimal (floor (* spark-redemption-cost redemption-quantity) stoa-prec))
                    (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                    (sa-atr:string (ref-I|OURONET::OI|UC_ShortAccount account-to-redeem))
                )
                (ref-TS01-C1::DPTF|C_Transfer patron redemption-payer account-to-redeem wstoa-id redemption-value true)
                (ref-TS01-C1::DPTF|C_ToggleFreezeAccount patron (ref-DPTF::UR_Konto spark-id) account-to-redeem spark-id true)
                (ref-TS01-C1::DPTF|C_WipeSlim patron (ref-DPTF::UR_Konto spark-id) account-to-redeem spark-id redemption-quantity)
                (ref-TS01-C1::DPTF|C_ToggleFreezeAccount patron (ref-DPTF::UR_Konto spark-id) account-to-redeem spark-id false)
                (ref-TS01-C1::DPTF|C_Mint patron DEMIPAD|SC_NAME spark-id redemption-quantity false)
                (ref-TS01-C2::VST|C_Freeze patron DEMIPAD|SC_NAME account-to-redeem spark-id redemption-quantity)
                (format "Succesfully Redeemed {} {} for {} {} on Account {}"
                    [redemption-quantity spark-id redemption-value wstoa-id sa-atr]
                )
            )
        ))
    (defun XI_CustomRedeemSparks 
        (patron:string redemption-payer:string account-to-redeem:string redemption-quantity:decimal custom-stoa-pid:decimal)
        (let ((ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF))
            (require-capability (SECURE))
            (let
                (
                    (ref-U|CT:module{OuronetConstantsV2} U|CT)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV5} TS01-C1)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV8} TS01-C2)
                    (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
                    (spark-id:string (UR_SparkID))
                    (spark-redemption-cost:decimal (URC_CustomSparkRedemptionCost custom-stoa-pid))
                    (redemption-value:decimal (floor (* spark-redemption-cost redemption-quantity) stoa-prec))
                    (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                    (sa-atr:string (ref-I|OURONET::OI|UC_ShortAccount account-to-redeem))
                )
                (ref-TS01-C1::DPTF|C_Transfer patron redemption-payer account-to-redeem wstoa-id redemption-value true)
                (ref-TS01-C1::DPTF|C_ToggleFreezeAccount patron (ref-DPTF::UR_Konto spark-id) account-to-redeem spark-id true)
                (ref-TS01-C1::DPTF|C_WipeSlim patron (ref-DPTF::UR_Konto spark-id) account-to-redeem spark-id redemption-quantity)
                (ref-TS01-C1::DPTF|C_ToggleFreezeAccount patron (ref-DPTF::UR_Konto spark-id) account-to-redeem spark-id false)
                (ref-TS01-C1::DPTF|C_Mint patron DEMIPAD|SC_NAME spark-id redemption-quantity false)
                (ref-TS01-C2::VST|C_Freeze patron DEMIPAD|SC_NAME account-to-redeem spark-id redemption-quantity)
                (format "Succesfully Redeemed {} {} for {} {} on Account {}"
                    [redemption-quantity spark-id redemption-value wstoa-id sa-atr]
                )
            )
        ))
    (defun C_BuySparks (patron:string buyer:string sparks-amount:integer iz-native:bool max-cost:decimal)
        (with-capability (SPARK|C>BUY sparks-amount)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TS02-DPAD:module{TalosStageTwo_DemiPadV4} TS02-DPAD)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV5} TS01-C1)
                    (spark-id:string (UR_SparkID))
                    (costs:object{DemiourgosLaunchpadV3.Costs} (URC_SparkAmountCosts sparks-amount))
                    (pid:decimal (at "pid" costs))
                    (type:integer (if iz-native 0 1))
                    (sb:string (ref-I|OURONET::OI|UC_ShortAccount buyer))
                )
                (ref-TS02-DPAD::DEMIPAD|C_Deposit patron buyer spark-id pid type false max-cost)
                (ref-TS01-C1::DPTF|C_Transfer patron DEMIPAD|SC_NAME buyer spark-id (dec sparks-amount) true)
                (format "User {} succesfuly acquired {} {} Tokens" [sb sparks-amount spark-id])
            )
        )
    )
    (defun C_RedemAllSparks (patron:string redemption-payer:string account-to-redeem:string)
        (with-capability (SPARK|C>REEDEM-ALL account-to-redeem)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (spark-id:string (UR_SparkID))
                    (supply:decimal (ref-DPTF::UR_AccountSupply spark-id account-to-redeem))
                )
                (XI_RedeemSparks patron redemption-payer account-to-redeem supply)
            )
        )
    )
    (defun C_CustomRedemAllSparks (patron:string redemption-payer:string account-to-redeem:string custom-stoa-pid:decimal)
        (with-capability (SPARK|C>REEDEM-ALL account-to-redeem)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (spark-id:string (UR_SparkID))
                    (supply:decimal (ref-DPTF::UR_AccountSupply spark-id account-to-redeem))
                )
                (XI_CustomRedeemSparks patron redemption-payer account-to-redeem supply custom-stoa-pid)
            )
        )
    )
    (defun C_RedemFewSparks (patron:string redemption-payer:string account-to-redeem:string redemption-quantity:decimal)
        (with-capability (SPARK|C>REEDEM-FEW account-to-redeem redemption-quantity)
            (XI_RedeemSparks patron redemption-payer account-to-redeem redemption-quantity)
        )
    )
    (defun C_CustomRedemFewSparks (patron:string redemption-payer:string account-to-redeem:string redemption-quantity:decimal custom-stoa-pid:decimal)
        (with-capability (SPARK|C>REEDEM-FEW account-to-redeem redemption-quantity)
            (XI_CustomRedeemSparks patron redemption-payer account-to-redeem redemption-quantity custom-stoa-pid)
        )
    )
)


;; --- tables for 01_Spark.pact (3 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table SPARK|T|Properties)

;; ===== 2_CITIZEN/7_Launchpad/2_Snakes/02_Snakes.pact ===============
;; SaleSnakesV4: already deployed and unchanged -- see LIVE_INTERFACES

(module DEMIPAD-SNAKES GOV
    (implements OuronetPolicyV2)
    (implements SaleSnakesV4)
    (defconst GOV|MD_SNAKES                             (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|SNAKES_ADMIN)))
    (defcap GOV|SNAKES_ADMIN ()                         (enforce-guard GOV|MD_SNAKES))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|DEMIPAD|SC_NAME ()
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
            )
            (ref-DEMIPAD::GOV|DEMIPAD|SC_NAME)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|SNAKES|CALLER ()
        true
    )
    (defcap P|SNAKES|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|SNAKES|CALLER))
        (compose-capability (SECURE))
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
        (with-capability (GOV|SNAKES_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|SNAKES_ADMIN)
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
        (with-capability (GOV|SNAKES_ADMIN)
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
        (with-capability (GOV|SNAKES_ADMIN)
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
                (ref-P|DPDC-T:module{OuronetPolicyV2} DPDC-T)
                (ref-P|DPAD:module{OuronetPolicyV2} DEMIPAD)
                (mg:guard (create-capability-guard (P|SNAKES|CALLER)))
            )
            (ref-P|DPAD::P|A_Add
                "SNAKES|RemoteGov"
                (create-capability-guard (P|SNAKES|REMOTE-GOV))
            )
            (ref-P|DPDC-T::P|A_AddIMP mg)
            (ref-P|DPAD::P|A_AddIMP mg)
        )
    )
    (defconst DEMIPAD|SC_NAME                           (GOV|DEMIPAD|SC_NAME))
    (defconst SNAKES|INFO                               (CT_Info))
    (defconst BAR                                       (CT_Bar))
    (defschema SNAKES|PropertiesSchema
        asset-id:string
    )
    (deftable SNAKES|T|Properties:{SNAKES|PropertiesSchema})
    (defcap SECURE ()
        true
    )
    (defcap SNAKES|C>INITIALISE ()
        @event
        (compose-capability (GOV|SNAKES_ADMIN))
    )
    (defcap SNAKES|ACQUIRE (nonce:integer amount:integer)
        @event
        (let
            (
                (available-supply-to-acquire:integer (UR_NonceSaleAvailability nonce))
            )
            (UEV_AcquisitionNonce nonce)
            (enforce (<= amount available-supply-to-acquire) "Insufficient Assets for Acquisiton!")
            (compose-capability (P|SNAKES|CALLER))
            (compose-capability (P|SNAKES|REMOTE-GOV))
        )
    )
    (defun CT_Info ()                                   (at 0 ["Shareholders"]))
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UR_AssetID ()
        (at "asset-id" (read SNAKES|T|Properties SNAKES|INFO ["asset-id"]))
    )
    (defun UR_DollarSharePrice:decimal ()
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
            )
            (at "price-per-share-in-dollars" (ref-DEMIPAD::UR_Price (UR_AssetID)))
        )
    )
    (defun UR_NonceSaleAvailability:integer (nonce:integer)
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (lpad:string (ref-DEMIPAD::GOV|DEMIPAD|SC_NAME))
                (asset:string (UR_AssetID))
            )
            (ref-DPDC::UR_AccountNonceSupply lpad asset true nonce)
        )
    )
    (defun URC_NonceValueInShares:integer (nonce:integer)
        (if (= nonce 1)
            1
            (let
                (
                    (ref-EQUITY:module{EquityV7} EQUITY)
                    (asset:string (UR_AssetID))
                    (tier:integer (- nonce 1))
                )
                (ref-EQUITY::URC_SingleSharePerMillions asset tier)
            )
        )
    )
    (defun URC_ShareCosts:object{DemiourgosLaunchpadV3.Costs} ()
        (let
            (
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (share-pid:decimal (UR_DollarSharePrice))
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (wstoa-prec:integer (ref-DPTF::UR_Decimals wstoa-id))
            )
            (ref-DEMIPAD::UDC_Costs
                share-pid
                (floor (/ share-pid stoa-pid) wstoa-prec)
            )
        )
    )
    (defun URC_NonceCosts:object{DemiourgosLaunchpadV3.Costs} (nonce:integer)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (share-costs:object{DemiourgosLaunchpadV3.Costs} (URC_ShareCosts))
                (nonce-value-in-shares:integer (URC_NonceValueInShares nonce))
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (wstoa-prec:integer (ref-DPTF::UR_Decimals wstoa-id))
            )
            (ref-DEMIPAD::UDC_Costs
                (floor (* (at "pid" share-costs) (dec nonce-value-in-shares)) 2)
                (floor (* (at "wstoa" share-costs) (dec nonce-value-in-shares)) wstoa-prec)
            )
        )
    )
    (defun URC_NonceAmountCosts:object{DemiourgosLaunchpadV3.Costs} (nonce:integer amount:integer)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (nonce-costs:object{DemiourgosLaunchpadV3.Costs} (URC_NonceCosts nonce))
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (wstoa-prec:integer (ref-DPTF::UR_Decimals wstoa-id))
            )
            (ref-DEMIPAD::UDC_Costs
                (floor (* (at "pid" nonce-costs) (dec amount)) 2)
                (floor (* (at "wstoa" nonce-costs) (dec amount)) wstoa-prec)
            )
        )
    )
    (defun URCi_Acquire:decimal (buyer:string nonce:integer amount:integer iz-native:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (asset:string (UR_AssetID))
                (pid:decimal (at "pid" (URC_NonceAmountCosts nonce amount)))
                (type:integer (if iz-native 0 1))
            )
            (+ (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                      (ref-DEMIPAD::URCi_Deposit buyer asset pid type false))
                  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                      (ref-DPDC-T::URCi_MultiTransferCumulator [asset] [true] DEMIPAD|SC_NAME buyer [[nonce]] [[amount]])))
               (if (ref-IGNIS::URC_IsVirtualGasZero)
                   0.0
                   (ref-DPDC-T::URC_SummedIgnisRoyalty DEMIPAD|SC_NAME asset true [nonce] [amount])))
        )
    )
    (defun INFO_Acquire:object{OuronetInfoV4.ClientInfo} (patron:string buyer:string nonce:integer amount:integer iz-native:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (asset:string (UR_AssetID))
                (costs:object{DemiourgosLaunchpadV3.Costs} (URC_NonceAmountCosts nonce amount))
                (pid:decimal (at "pid" costs))
                (wstoa:decimal (at "wstoa" costs))
                (pay:string (if iz-native "Native STOA" "OWS (Wrapped STOA)"))
                (sb:string (ref-I|OURONET::OI|UC_ShortAccount buyer))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [ (format "Operation: Acquire {} of {} nonce {} for {} (pure-citizen, Sigma-billed)." [amount asset nonce sb])
                  (format "Acquisition cost: {} $ paid as {} {} (not a protocol fee)." [pid wstoa pay])
                  "Executes via TS02-CPAD.SNAKES|C_Acquire (the sole gas-funded path)." ]
                [ (format "Acquired {} of {} nonce {}." [amount asset nonce]) ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (URCi_Acquire buyer nonce amount iz-native))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun URC_Acquire:[string]
        (buyer:string nonce:integer amount:integer iz-native:bool slippage:decimal)
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (asset-id:string (UR_AssetID))
                (type:integer (if iz-native 0 1))
                (pid:decimal (at "pid" (URC_NonceAmountCosts nonce amount)))
            )
            (ref-DEMIPAD::URC_Acquire buyer asset-id pid type slippage)
        )
    )
    (defun UEV_AcquisitionNonce (nonce:integer)
        (let
            (
                (acquisition-nonces:[integer] (enumerate 1 8))
                (iz-acquisition-nonce:bool (contains nonce acquisition-nonces))
            )
            (enforce iz-acquisition-nonce "Invalid Snakes Acquisition Nonce")
        )
    )
    (defun CAP_Acquire
        (buyer:string nonce:integer amount:integer iz-native:bool)
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (asset-id:string (UR_AssetID))
                (type:integer (if iz-native 0 1))
                (pid:decimal (at "pid" (URC_NonceAmountCosts nonce amount)))
            )
            (ref-DEMIPAD::CAP_Acquire buyer asset-id pid type)
        )
    )
    (defun A_UpdateSharePrice (patron:string executor:string price:decimal)
        (with-capability (P|SECURE-CALLER)
            (let
                (
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (asset:string (UR_AssetID))
                )
                (ref-DEMIPAD::A_DefinePrice patron executor asset
                    {"price-per-share-in-dollars" : price}
                )
            )
        )
    )
    (defun C_Acquire (patron:string buyer:string nonce:integer amount:integer iz-native:bool max-cost:decimal)
        (with-capability (SNAKES|ACQUIRE nonce amount)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TS02-DPAD:module{TalosStageTwo_DemiPadV4} TS02-DPAD)
                    (ref-TS02-C1:module{TalosStageTwo_ClientOneV7} TS02-C1)
                    (asset:string (UR_AssetID))
                    (costs:object{DemiourgosLaunchpadV3.Costs} (URC_NonceAmountCosts nonce amount))
                    (pid:decimal (at "pid" costs))
                    (type:integer (if iz-native 0 1))
                    (sb:string (ref-I|OURONET::OI|UC_ShortAccount buyer))
                )
                (ref-TS02-DPAD::DEMIPAD|C_Deposit patron buyer asset pid type false max-cost)
                (ref-TS02-C1::DPDC|C_MultiTransfer patron DEMIPAD|SC_NAME buyer [asset] [true] [[nonce]] [[amount]] true)
                (format "User {} succesfuly acquired {} Nonce {} {} SFTs" [sb amount nonce asset])
            )
        )
    )
)


;; --- tables for 02_Snakes.pact (3 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table SNAKES|T|Properties)

;; ===== 2_CITIZEN/7_Launchpad/3_Custodians/03_Custodians.pact =======
;; SaleCustodiansV4: already deployed and unchanged -- see LIVE_INTERFACES

(module DEMIPAD-CUSTODIANS GOV
    (implements OuronetPolicyV2)
    (implements SaleCustodiansV4)
    (defconst GOV|MD_CUSTODIANS                         (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|CUSTODIANS_ADMIN)))
    (defcap GOV|CUSTODIANS_ADMIN ()                     (enforce-guard GOV|MD_CUSTODIANS))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|DEMIPAD|SC_NAME ()
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
            )
            (ref-DEMIPAD::GOV|DEMIPAD|SC_NAME)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|CUSTODIANS|CALLER ()
        true
    )
    (defcap P|CUSTODIANS|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|CUSTODIANS|CALLER))
        (compose-capability (SECURE))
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
        (with-capability (GOV|CUSTODIANS_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|CUSTODIANS_ADMIN)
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
        (with-capability (GOV|CUSTODIANS_ADMIN)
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
        (with-capability (GOV|CUSTODIANS_ADMIN)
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
                (ref-P|DPDC-T:module{OuronetPolicyV2} DPDC-T)
                (ref-P|DPAD:module{OuronetPolicyV2} DEMIPAD)
                (mg:guard (create-capability-guard (P|CUSTODIANS|CALLER)))
            )
            (ref-P|DPAD::P|A_Add
                "CUSTODIANS|RemoteGov"
                (create-capability-guard (P|CUSTODIANS|REMOTE-GOV))
            )
            (ref-P|DPDC-T::P|A_AddIMP mg)
            (ref-P|DPAD::P|A_AddIMP mg)
        )
    )
    (defconst DEMIPAD|SC_NAME                           (GOV|DEMIPAD|SC_NAME))
    (defconst CUSTODIANS|INFO                           (CT_Info))
    (defconst BAR                                       (CT_Bar))
    (defschema CUSTODIANS|PropertiesSchema
        asset-id:string
    )
    (deftable CUSTODIANS|T|Properties:{CUSTODIANS|PropertiesSchema})
    (defcap SECURE ()
        true
    )
    (defcap CUSTODIANS|C>INITIALISE ()
        @event
        (compose-capability (GOV|CUSTODIANS_ADMIN))
    )
    (defcap CUSTODIANS|ACQUIRE (nonce:integer amount:integer)
        @event
        (UEV_AcquisitionNonce nonce)
        (let
            (
                (available-supply-to-acquire:integer (UR_NonceSaleAvailability nonce))
            )
            (enforce (<= amount available-supply-to-acquire) "Insufficient Assets for Acquisiton!")
            (compose-capability (P|CUSTODIANS|CALLER))
            (compose-capability (P|CUSTODIANS|REMOTE-GOV))
        )
    )
    (defun CT_Info ()                                   (at 0 ["Custodians"]))
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UC_NonceQuintessence:integer (nonce:integer)
        (if (= nonce -1)
            1
            (if (= nonce -2)
                10
                100
            )
        )
    )
    (defun UR_AssetID ()
        (at "asset-id" (read CUSTODIANS|T|Properties CUSTODIANS|INFO ["asset-id"]))
    )
    (defun UR_QuitessencePrice:decimal ()
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
            )
            (at "quintessence-price" (ref-DEMIPAD::UR_Price (UR_AssetID)))
        )
    )
    (defun UR_NonceSaleAvailability:integer (nonce:integer)
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (lpad:string (ref-DEMIPAD::GOV|DEMIPAD|SC_NAME))
                (asset:string (UR_AssetID))
            )
            (ref-DPDC::UR_AccountNonceSupply lpad asset true nonce)
        )
    )
    (defun URC_QuintessenceCosts:object{DemiourgosLaunchpadV3.Costs} ()
        (let
            (
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (q-pid:decimal (UR_QuitessencePrice))
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (wstoa-prec:integer (ref-DPTF::UR_Decimals wstoa-id))
            )
            (ref-DEMIPAD::UDC_Costs
                q-pid
                (floor (/ q-pid stoa-pid) wstoa-prec)
            )
        )
    )
    (defun URC_NonceCosts:object{DemiourgosLaunchpadV3.Costs} (nonce:integer)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (q-costs:object{DemiourgosLaunchpadV3.Costs} (URC_QuintessenceCosts))
                (nonce-value-in-quintessence:integer (UC_NonceQuintessence nonce))
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (wstoa-prec:integer (ref-DPTF::UR_Decimals wstoa-id))
            )
            (ref-DEMIPAD::UDC_Costs
                (floor (* (at "pid" q-costs) (dec nonce-value-in-quintessence)) 2)
                (floor (* (at "wstoa" q-costs) (dec nonce-value-in-quintessence)) wstoa-prec)
            )
        )
    )
    (defun URC_NonceAmountCosts:object{DemiourgosLaunchpadV3.Costs} (nonce:integer amount:integer)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (nonce-costs:object{DemiourgosLaunchpadV3.Costs} (URC_NonceCosts nonce))
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (wstoa-prec:integer (ref-DPTF::UR_Decimals wstoa-id))
            )
            (ref-DEMIPAD::UDC_Costs
                (floor (* (at "pid" nonce-costs) (dec amount)) 2)
                (floor (* (at "wstoa" nonce-costs) (dec amount)) wstoa-prec)
            )
        )
    )
    (defun URCi_Acquire:decimal (buyer:string nonce:integer amount:integer iz-native:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (asset:string (UR_AssetID))
                (pid:decimal (at "pid" (URC_NonceAmountCosts nonce amount)))
                (type:integer (if iz-native 0 1))
            )
            (+ (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                      (ref-DEMIPAD::URCi_Deposit buyer asset pid type false))
                  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                      (ref-DPDC-T::URCi_MultiTransferCumulator [asset] [true] DEMIPAD|SC_NAME buyer [[nonce]] [[amount]])))
               (if (ref-IGNIS::URC_IsVirtualGasZero)
                   0.0
                   (ref-DPDC-T::URC_SummedIgnisRoyalty DEMIPAD|SC_NAME asset true [nonce] [amount])))
        )
    )
    (defun INFO_Acquire:object{OuronetInfoV4.ClientInfo} (patron:string buyer:string nonce:integer amount:integer iz-native:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (asset:string (UR_AssetID))
                (costs:object{DemiourgosLaunchpadV3.Costs} (URC_NonceAmountCosts nonce amount))
                (pid:decimal (at "pid" costs))
                (wstoa:decimal (at "wstoa" costs))
                (pay:string (if iz-native "Native STOA" "OWS (Wrapped STOA)"))
                (sb:string (ref-I|OURONET::OI|UC_ShortAccount buyer))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [ (format "Operation: Acquire {} of {} nonce {} for {} (pure-citizen, Sigma-billed)." [amount asset nonce sb])
                  (format "Acquisition cost: {} $ paid as {} {} (not a protocol fee)." [pid wstoa pay])
                  "Executes via TS02-CPAD.CUSTODIANS|C_Acquire (the sole gas-funded path)." ]
                [ (format "Acquired {} of {} nonce {}." [amount asset nonce]) ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (URCi_Acquire buyer nonce amount iz-native))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun URC_Acquire:[string]
        (buyer:string nonce:integer amount:integer iz-native:bool slippage:decimal)
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (asset-id:string (UR_AssetID))
                (type:integer (if iz-native 0 1))
                (pid:decimal (at "pid" (URC_NonceAmountCosts nonce amount)))
            )
            (ref-DEMIPAD::URC_Acquire buyer asset-id pid type slippage)
        )
    )
    (defun CAP_Acquire
        (buyer:string nonce:integer amount:integer iz-native:bool)
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (asset-id:string (UR_AssetID))
                (type:integer (if iz-native 0 1))
                (pid:decimal (at "pid" (URC_NonceAmountCosts nonce amount)))
            )
            (ref-DEMIPAD::CAP_Acquire buyer asset-id pid type)
        )
    )
    (defun UEV_AcquisitionNonce (nonce:integer)
        (let
            (
                (acquisition-nonces:[integer] [-3 -2 -1])
                (iz-acquisition-nonce:bool (contains nonce acquisition-nonces))
            )
            (enforce iz-acquisition-nonce "Invalid Custodian Acquisition Nonce")
        )
    )
    (defun XI_I|AssetId (asset-id:string)
        (require-capability (GOV|CUSTODIANS_ADMIN))
        (insert CUSTODIANS|T|Properties CUSTODIANS|INFO
            {"asset-id"     : asset-id}
        )
    )
    (defun A_UpdateQuintessencePrice (patron:string executor:string price:decimal)
        (with-capability (P|SECURE-CALLER)
            (let
                (
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (asset:string (UR_AssetID))
                )
                (ref-DEMIPAD::A_DefinePrice patron executor asset
                    {"quintessence-price" : price}
                )
            )
        )
    )
    (defun C_Acquire (patron:string buyer:string nonce:integer amount:integer iz-native:bool max-cost:decimal)
        (with-capability (CUSTODIANS|ACQUIRE nonce amount)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TS02-DPAD:module{TalosStageTwo_DemiPadV4} TS02-DPAD)
                    (ref-TS02-C1:module{TalosStageTwo_ClientOneV7} TS02-C1)
                    (asset:string (UR_AssetID))
                    (costs:object{DemiourgosLaunchpadV3.Costs} (URC_NonceAmountCosts nonce amount))
                    (pid:decimal (at "pid" costs))
                    (type:integer (if iz-native 0 1))
                    (sb:string (ref-I|OURONET::OI|UC_ShortAccount buyer))
                )
                (ref-TS02-DPAD::DEMIPAD|C_Deposit patron buyer asset pid type false max-cost)
                (ref-TS02-C1::DPDC|C_MultiTransfer patron DEMIPAD|SC_NAME buyer [asset] [true] [[nonce]] [[amount]] true)
                (format "User {} succesfuly acquired {} Nonce {} {} SFTs" [sb amount nonce asset])
            )
        )
    )
)


;; --- tables for 03_Custodians.pact (3 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table CUSTODIANS|T|Properties)

;; ===== 2_CITIZEN/7_Launchpad/4_StoicPay/04_STOICPAY.pact ===========
;; StoicPayV5: already deployed and unchanged -- see LIVE_INTERFACES

(module DEMIPAD-STOICPAY GOV
    (implements OuronetPolicyV2)
    (implements StoicPayV5)
    (defconst GOV|MD_KPAY                               (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|KPAY_ADMIN)))
    (defcap GOV|KPAY_ADMIN ()                           (enforce-guard GOV|MD_KPAY))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|DEMIPAD|SC_NAME ()
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
            )
            (ref-DEMIPAD::GOV|DEMIPAD|SC_NAME)
        )
    )
    (defun GOV|COMPANY ()                               (at 0 ["Ѻ.ъΦĞρλξäFφVПÉЫÍЬÙGěЭыц¥ĄïsKзŤ8£ΞδĚãlÍŃÝþáΩĘΞȘĎĄЛδůÖîĎĄΠДÈrЪqyςkѺδKłĄρțØänÀŚxчtÍςÃΩ₳9ť7ÇяŠΛδÓdťЗΞŻÛπΩ∇цжuлiØłÛáYπOкæáYoùχmŒуŞËЛΞьPĘáÛÝaBÑБžя₳țςhrĚë₱dÑLÞЛεñeîÓУłëΦ"]))
    (defun GOV|VENTURE1 ()                              (at 0 ["Ѻ.CЭΞŸNGúůρhãmИΘÛ¢₳šШдìAÚwŚGýηЗПAÊУÔȘřŽÍζЗηmΔφDmcдΛъ₳tĂýăŮsПÞ$öœGθeBŽvąαÃfçл¢ĎĆď$şbsЦэΘNÄëÍĂνуãöž¥àZjÆůšÁœôñχŽâЩåτâн4μфAOçĎΓuЗŮnøЙãĚè6Дżîþż$цÑûρψŻïZÉλûæřΨeèÎígςeL"]))
    (defun GOV|VENTURE2 ()                              (at 0 ["Ѻ.ĄÀтмωωàŹČлďÜhÍηЛνÙνûĘõțЫåÒÛHážNÍЧψξïžŹЬΛξП¥ЮςĄEйNĄЧ9óпиÃЗ2äÔвœ₿£ČóΩÞдréě7νшDÅЬXтBørŸĂBςąЙęìvÆлμЛáΩγĘЗôåУțτжéδÚνpÍżȘĘï4ąŹȘkφNθþÀωΞÀWžIи5ь€ÊOôΣëñэÔÿνÜw1юÔzźцξńѺfś"]))
    (defun GOV|VENTURE3 ()                              (at 0 ["Ѻ.ìѺďΘčμЮÚşŁì92lźřWмPòíFùЛgßCÊȚδğďŘTπΠrπмЮ6ŁYŘэHóęÀSăλьПO€ЮrØòш2ΓεîțůOÂŁŻДÍ¥ôWxí4ïçдå₿ЙÒεЗzÝăÚÆπБцìcÕyьΘæěЖù₱фщđÝKÚßzUÉÍЬŒΠYvVŻUЫýčWŘвůćCČΦú2ãбşèуÓçË€ïmôrýмúüÄЬáó"]))
    (defun GOV|VENTURE4 ()                              (at 0 ["Ѻ.BPΩÉ5eønDMRзΣÛł4áÃÄПNΩFзÌõãBЙĞńŒμЗŽτЯÈЙÓDд5țσÆďΔÂиĂqtVŒ3ЦтòȚиåâ8юđhýZNтě∇ŹÀĂkÖѺζEğOüбĆ6мθÈSoш∇ŠmHŒДiÖĎďнÈèTuĎSжğĎЫěIťčç$ÇíżùàĐZξÁτÞFxPÎÎπÿWÖàыДŤγEψàýÔу€эjĆ2ĎżÃς"]))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|KPAY|CALLER ()
        true
    )
    (defcap P|PAD-KPAY|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|KPAY|CALLER))
        (compose-capability (SECURE))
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
        (with-capability (GOV|KPAY_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|KPAY_ADMIN)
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
        (with-capability (GOV|KPAY_ADMIN)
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
        (with-capability (GOV|KPAY_ADMIN)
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
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|DPAD:module{OuronetPolicyV2} DEMIPAD)
                (mg:guard (create-capability-guard (P|KPAY|CALLER)))
            )
            (ref-P|DPAD::P|A_Add
                "KPAY|RemoteGov"
                (create-capability-guard (P|PAD-KPAY|REMOTE-GOV))
            )
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|DPAD::P|A_AddIMP mg)
        )
    )
    (defconst DEMIPAD|SC_NAME                           (GOV|DEMIPAD|SC_NAME))
    (defconst KPAY|INFO                                 (CT_Info))
    (defconst BAR                                       (CT_Bar))
    (defschema KPAY|PropertiesSchema
        asset-id:string
    )
    (deftable KPAY|T|Properties:{KPAY|PropertiesSchema})
    (defcap SECURE ()
        true
    )
    (defcap KPAY|C>BUY (kpay-amount:integer)
        @event
        (let
            (
                (KpayID:string (UR_KpayID))
                (remaining-supply:decimal (UR_KpayLeft))
                (amount:decimal (dec kpay-amount))
                (future-ten-minute-price:decimal (UR_KpayPID 600.0))
                (kpay-price:decimal
                    (if (= future-ten-minute-price -1.0)
                        (UR_KpayPID 0.0)
                        (UR_KpayPID 600.0)
                    )
                )
            )
            (enforce (<= amount remaining-supply) "Remaining Amount surpassed!")
            (enforce (> kpay-price 0.0) "Kpay Sale has Concluded!")
            (compose-capability (P|PAD-KPAY|REMOTE-GOV))
            (compose-capability (P|KPAY|CALLER))
        )
    )
    (defun CT_Info ()                                   (at 0 ["StoicPayV3"]))
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UR_KpayID:string ()
        (at "asset-id" (read KPAY|T|Properties KPAY|INFO ["asset-id"]))
    )
    (defun UR_GetPeriod:integer ()
        (let
            (
                (ref-DPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (KpayID:string (UR_KpayID))
                (starting-tm:time (at "starting-time" (ref-DPAD::UR_Price KpayID)))
                (present-tm:time (at "block-time" (chain-data)))
                (three-years:decimal 94608000.0)
                (period-length:decimal (/ three-years 25.0))  
                (elapsed:decimal (diff-time present-tm starting-tm))  
            )
            (if (< elapsed 0.0)
                -1 
                (if (>= elapsed three-years)
                    0 
                    (if (= elapsed 0.0)
                        1
                        (let
                            (
                                (p:integer (ceiling (/ elapsed period-length)))
                            )
                            (if (> p 25)
                                25
                                p
                            )
                        )
                    )
                )
            )
        )
    )
    (defun URv_PeriodAllocation:decimal (period:integer)
        (enforce (and (>= period -1) (<= period 25)) "Invalid Period")
        (if (or (= period -1) (= period 0))
            0.0
            (let
                (
                    (a1:decimal 4.4)
                    (ak:decimal (- 4.5 (* 0.1 (dec period))))
                    (sk:decimal (* (/ (dec period) 2.0)(+ a1 ak)))
                )
                (+ 20000000 (* sk 1000000.0))
            )
        )
    )
    (defun UR_KpayLeft:decimal ()
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (KpayID:string (UR_KpayID))
                (resident-amount:decimal (ref-DPTF::UR_AccountSupply KpayID DEMIPAD|SC_NAME))
                (left-for-sale:decimal (* 0.4 resident-amount))
                (sold:decimal (- 100000000.0 left-for-sale))
                (period:integer (UR_GetPeriod))
                (period-allocation:decimal (URv_PeriodAllocation period))
            )
            (if (or (= period -1)(= period 0))
                0.0
                (- period-allocation sold)
            )
        )
    )
    (defun UR_KpayPID:decimal (offset:decimal)
        (let
            (
                (ref-DPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (KpayID:string (UR_KpayID))
                (starting-tm:time (at "starting-time" (ref-DPAD::UR_Price KpayID)))
                (present-tm:time (add-time (at "block-time" (chain-data)) offset))
                (elapsed-tm:decimal (diff-time present-tm starting-tm))
                (three-years:decimal 94608000.0)
            )
            (if (<= elapsed-tm 0.0)
                0.01
                (if (> elapsed-tm three-years)
                    1.0
                    (floor (+ 0.01 (* 0.99 (/ elapsed-tm three-years))) 24)
                )
            )
        )
    )
    (defun UR_PAD_LEDGER_ACCOUNT:string ()
        DEMIPAD|SC_NAME
    )
    (defun URC_KpayAmountCosts:object{DemiourgosLaunchpadV3.Costs} (amount:integer offset:decimal)
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (KpayID:string (UR_KpayID))
                (Kpay-price:decimal (UR_KpayPID offset))
            )
            (ref-DEMIPAD::UDC_Costs
                (* (dec amount) Kpay-price)
                (floor (* (/ Kpay-price stoa-pid) (dec amount)) stoa-prec)
            )
        )
    )
    (defun URC_Acquire:[string]
        (buyer:string amount:integer iz-native:bool slippage:decimal)
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (KpayID:string (UR_KpayID))
                (type:integer (if iz-native 0 1))
                (pid:decimal (at "pid" (URC_KpayAmountCosts amount 900.0)))
            )
            (ref-DEMIPAD::URC_Acquire buyer KpayID pid type slippage)
        )
    )
    (defun URC_GetMaxBuy:integer (account:string native:bool)
        (let
            (
                (ref-coin:module{stoa-ns.fungible-v1} coin)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (k-account:string (ref-DALOS::UR_AccountStoa account))
                (wstoa:string (ref-DALOS::UR_WrappedStoaID))
                (KpayID:string (UR_KpayID))
                (future-ten-minute-price:decimal (UR_KpayPID 600.0))
                (present-price:decimal (UR_KpayPID 0.0))
                (kpay-price:decimal
                    (if (= present-price future-ten-minute-price)
                        present-price
                        future-ten-minute-price
                    )
                )
                (still-for-sale:integer (floor (UR_KpayLeft)))
                (client-stoa-supply:decimal
                    (if native
                        (ref-coin::get-balance k-account)
                        (ref-DPTF::UR_AccountSupply wstoa account)
                    )
                )
                (client-stoa-value-in-dollarz:decimal (floor (* client-stoa-supply stoa-pid) 2))
                (can-buy-with-client-supply:integer 
                    (if (= kpay-price -1.0)
                        0
                        (floor (/ client-stoa-value-in-dollarz kpay-price))
                    )
                )
                (period:integer (UR_GetPeriod))
            )
            (if (or (= period -1) (= period 0))
                0
                (if (<= can-buy-with-client-supply still-for-sale)
                    can-buy-with-client-supply
                    still-for-sale
                )
            )
        )
    )
    (defun URCi_BuyStoicPay:decimal (buyer:string kpay-amount:integer iz-native:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (KpayID:string (UR_KpayID))
                (pid:decimal (at "pid" (URC_KpayAmountCosts kpay-amount 0.0)))
                (type:integer (if iz-native 0 1))
                (ten-p:decimal (* 0.25 (dec kpay-amount)))
                (twenty-p:decimal (* 0.5 (dec kpay-amount)))
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                   (ref-DEMIPAD::URCi_Deposit buyer KpayID pid type false))
               (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                      (ref-TFT::URCi_Transfer KpayID DEMIPAD|SC_NAME buyer (dec kpay-amount)))
                  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                      (ref-TFT::URCi_MultiBulkTransferCumulator [KpayID] DEMIPAD|SC_NAME
                          [[(GOV|COMPANY) (GOV|VENTURE1) (GOV|VENTURE2) (GOV|VENTURE3) (GOV|VENTURE4)]]
                          [[twenty-p ten-p ten-p ten-p ten-p]]))))
        )
    )
    (defun INFO_BuyStoicPay:object{OuronetInfoV4.ClientInfo} (patron:string buyer:string kpay-amount:integer iz-native:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (KpayID:string (UR_KpayID))
                (costs:object{DemiourgosLaunchpadV3.Costs} (URC_KpayAmountCosts kpay-amount 0.0))
                (pid:decimal (at "pid" costs))
                (wstoa:decimal (at "wstoa" costs))
                (pay:string (if iz-native "Native STOA" "OWS (Wrapped STOA)"))
                (sb:string (ref-I|OURONET::OI|UC_ShortAccount buyer))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [ (format "Operation: Buy {} {} StoicPay for {} (pure-citizen, Sigma-billed)." [kpay-amount KpayID sb])
                  (format "Acquisition cost: {} $ paid as {} {} (not a protocol fee)." [pid wstoa pay])
                  "Executes via TS02-CPAD.KPAY|C_BuyStoicPay (the sole gas-funded path)." ]
                [ (format "Acquired {} {} StoicPay." [kpay-amount KpayID]) ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (URCi_BuyStoicPay buyer kpay-amount iz-native))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun CAP_Acquire
        (buyer:string amount:integer iz-native:bool)
        (let
            (
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (KpayID:string (UR_KpayID))
                (type:integer (if iz-native 0 1))
                (pid:decimal (at "pid" (URC_KpayAmountCosts amount 900.0)))
            )
            (ref-DEMIPAD::CAP_Acquire buyer KpayID pid type)
        )
    )
    (defun C_BuyStoicPay (patron:string buyer:string kpay-amount:integer iz-native:bool max-cost:decimal)
        (with-capability (KPAY|C>BUY kpay-amount)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TS02-DPAD:module{TalosStageTwo_DemiPadV4} TS02-DPAD)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV5} TS01-C1)
                    (KpayID:string (UR_KpayID))
                    (costs:object{DemiourgosLaunchpadV3.Costs} (URC_KpayAmountCosts kpay-amount 0.0))
                    (pid:decimal (at "pid" costs))
                    (type:integer (if iz-native 0 1))
                    (ten-p:decimal (* 0.25 (dec kpay-amount)))
                    (twenty-p:decimal (* 0.5 (dec kpay-amount)))
                    (sb:string (ref-I|OURONET::OI|UC_ShortAccount buyer))
                    (present-kpay-price:decimal (UR_KpayPID 0.0))
                    (paid:decimal (at "wstoa" costs))
                )
                (ref-TS02-DPAD::DEMIPAD|C_Deposit patron buyer KpayID pid type false max-cost)
                (ref-TS01-C1::DPTF|C_Transfer patron DEMIPAD|SC_NAME buyer KpayID (dec kpay-amount) true)
                (ref-TS01-C1::DPTF|C_MultiBulkTransfer patron DEMIPAD|SC_NAME [[(GOV|COMPANY) (GOV|VENTURE1) (GOV|VENTURE2) (GOV|VENTURE3) (GOV|VENTURE4)]] [KpayID] [[twenty-p ten-p ten-p ten-p ten-p]])
                (if iz-native
                    (format "Account {} succesfully acquired {} STOICPAY at {} $ per Unit with {} Native STOA"
                        [sb kpay-amount present-kpay-price paid]
                    )
                    (format "Account {} succesfully acquired {} STOICPAY at {} $ per Unit with {} OWS"
                        [sb kpay-amount present-kpay-price paid]
                    )
                )
            )
        )
    )
)


;; --- tables for 04_STOICPAY.pact (3 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table KPAY|T|Properties)

;; ===== 2_CITIZEN/7_Launchpad/5_StoicIco/05_STOAICO.pact ============
;; StoicIcoV1: already deployed and unchanged -- see LIVE_INTERFACES

(module STOAICO GOV
    (implements OuronetPolicyV2)
    (implements StoicIcoV1)
    (defconst GOV|MD_STOAICO                            (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|STOAICO_ADMIN)))
    (defcap GOV|STOAICO_ADMIN ()                        (enforce-guard GOV|MD_STOAICO))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|LaunchpadKey ()                          (+ (CT_Namespace) ".dh_sc_mb-keyset"))
    (defun GOV|DEMIPAD|SC_NAME ()                       (at 0 ["Σ.Îäć$ЬчýφVεÎÿůпΨÖůηüηŞйnюŽXΣşpЩß5ςĂκ£RäbE₳èËłŹŘYшÆgлoюýRαѺÑÏρζt∇ŹÏýжIŒațэVÞÛщŹЭδźvëȘĂтPЖÃÇЭiërđÈÝДÖšжzČđзUĚĂsкιnãñOÔIKпŞΛI₳zÄû$ρśθ6ΨЬпYпĞHöÝйÏюşí2ćщÞΔΔŻTж€₿ŞhTțŽ"]))
    (defun GOV|DEMIPAD|PBL ()                           (at 0 ["9F.gGCkuc2wMAnFAjuFphikftLdl6qFqBD4yfeMEe9u65yMqf4r340Jd6dphh1d7E1cE20btMwl4HJ2cBEMvp209GA1eD4syB96hu4nmpFbB7dKnJEMz4p8fGLcmhvrBCfDmM0axnGin8qedl5vDtwbgL3l1aK5BsmjkEEJartqCH8qG8ialtjxwCcIMf50t2lkeww6Dct5LlmmLG25FmfpcgnwMMnkJl4Gfn9gwoA6vm0jKebjhodeJLjxnh9L11ss8f26866dqv1tEphxFFqutGetH4Itj3rHkrcrGsnlqpf4gfJp94b0gBwIBe4vCj6ha8jm6kd3f8B6pEaJtkJ3fbs6rCcGibltz1BAMn0vvKME5ddFyGBnzssk1s2s0vFzwxs6vjC61Ma2l1xDxqdg1thAk2u01hDiGndLhzK73HAfgtk7bxscn0qKhymG6JAqnEFt282pyHAq5nIthK9bA8nH76x7FEpLz4eK9tLIBsyjb8M5DxaeEei6pEnLxFCAg7ulacgtjjpjMiAaqhpmM1jEHqjt4G85q4L33zrME7whgIkIpIgwnF2qKd4"]))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|STOAICO|CALLER ()
        true
    )
    (defcap P|PAD-STOAICO|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|STOAICO|CALLER))
        (compose-capability (SECURE))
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
        (with-capability (GOV|STOAICO_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|STOAICO_ADMIN)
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
        (with-capability (GOV|STOAICO_ADMIN)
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
        (with-capability (GOV|STOAICO_ADMIN)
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
                (ref-P|DPAD:module{OuronetPolicyV2} DEMIPAD)
                (mg:guard (create-capability-guard (P|STOAICO|CALLER)))
            )
            (ref-P|DPAD::P|A_Add
                "STOAICO|RemoteGov"
                (create-capability-guard (P|PAD-STOAICO|REMOTE-GOV))
            )
            (ref-P|DPAD::P|A_AddIMP mg)
        )
    )
    (defconst DEMIPAD|SC_NAME                           (GOV|DEMIPAD|SC_NAME))
    (defconst BAR                                       (CT_Bar))
    (defconst STOAICO|INFO                              (CT_Info))
    (defconst STOA_PREC                                 12)
    (defschema UserContributionSchema
        dollarz:decimal             
        urstoa-earned:integer       
        last-rps:decimal            
        pending-rewards:decimal     
        last-collected-round:integer 
        owner-id:string             
    )
    (defschema GeneralContributionSchema
        dollarz:decimal             
        urstoa-left:integer         
        users:integer               
        wstoa-supply:decimal        
        nzs-count:integer           
        current-rps:decimal         
        unclaimed-count:integer     
        distribution-round:integer  
        zombie-rewards:decimal      
        wstoa:string
        wurstoa:string
        vusd:string
    )
    (deftable STOAICO|T|User:{UserContributionSchema})          
    (deftable STOAICO|T|General:{GeneralContributionSchema})    
    (defcap SECURE ()
        true
    )
    (defcap INIT-ICO-DISTRIBUTION ()
        @event
        (compose-capability (SECURE))
        (compose-capability (GOV))
    )
    (defcap STOAICO|INJECT (account:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership account)
            (compose-capability (STOAICO|ADMIN))
        )
    )
    (defcap STOAICO|ADD-CONTRIBUTION (account:string v-usd-amount:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (v-usd-id:string (UR_Global10))
            )
            (ref-DALOS::UEV_EnforceAccountExists account)
            (ref-DPTF::UEV_Amount v-usd-id v-usd-amount)
            (compose-capability (STOAICO|ADMIN))
        )
    )
    (defcap STOAICO|REMOVE-CONTRIBUTION (account:string v-usd-amount:decimal)
        @event
        (compose-capability (STOAICO|ADMIN))
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (v-usd-id:string (UR_Global10))
                (user-score:decimal (UR_User1 account))
            )
            (ref-DPTF::UEV_Amount v-usd-id v-usd-amount)
            (enforce 
                (<= v-usd-amount user-score) 
                (format "Removing {} from Account {} exceeds its existing balance" [v-usd-amount account])
            )
        )
    )
    (defcap STOAICO|REDEEM-CONTRIBUTION (account:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (iz-account:bool (UR_IzAccount account))
            )
            (ref-DALOS::CAP_EnforceAccountOwnership account)
            (enforce iz-account (format "Account {} cannot be redeemed" [account]))
            (enforce
                (< (UR_User5 account) (UR_Global11))
                (format "Account {} has already collected this distribution round" [account]))
            (compose-capability (SECURE))
            (compose-capability (P|PAD-STOAICO|REMOTE-GOV))
        )
    )
    (defcap STOAICO|ADMIN ()
        (compose-capability (GOV))
        (compose-capability (SECURE))
        (compose-capability (P|PAD-STOAICO|REMOTE-GOV))
    )
    (defcap STOAICO|FLUSH ()
        @event
        (compose-capability (STOAICO|ADMIN))
    )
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
    (defun CT_Info ()                                   (at 0 ["StoaIcoInformation"]))
    (defun UDC_UserData:object{UserContributionSchema}
        (a:decimal b:integer c:decimal d:decimal f:integer e:string)
        {"dollarz"              : a
        ,"urstoa-earned"        : b
        ,"last-rps"             : c
        ,"pending-rewards"      : d
        ,"last-collected-round" : f
        ,"owner-id"             : e}
    )
    (defun UR_User0:object{UserContributionSchema} (account:string)
        (let
            (
                (current-rps:decimal (UR_Global6))
            )
            (with-default-read STOAICO|T|User account
                (UDC_UserData 0.0 0 current-rps 0.0 0 account)
                {"dollarz":= d, "urstoa-earned" := ue, "last-rps" := lrps, "pending-rewards" := pr, "last-collected-round" := lcr, "owner-id" := id}
                (UDC_UserData d ue lrps pr lcr id)
            )
        )   
    )
    (defun UR_User1:decimal (account:string)
        (with-default-read STOAICO|T|User account
            {"dollarz" : 0.0}
            {"dollarz" := d}
            d
        )
    )
    (defun UR_User2:integer (account:string)
        (with-default-read STOAICO|T|User account
            {"urstoa-earned" : 0}
            {"urstoa-earned" := ue}
            ue
        )
    )
    (defun UR_User3:decimal (account:string)
        (let
            (
                (current-rps:decimal (UR_Global6))
            )
            (with-default-read STOAICO|T|User account
                {"last-rps" : current-rps}
                {"last-rps" := l-rps}
                l-rps
            )
        )
    )
    (defun UR_User4:decimal (account:string)
        (with-default-read STOAICO|T|User account
            {"pending-rewards" : 0.0}
            {"pending-rewards" := pr}
            pr
        )
    )
    (defun UR_User5:integer (account:string)
        (with-default-read STOAICO|T|User account
            {"last-collected-round" : 0}
            {"last-collected-round" := lcr}
            lcr
        )
    )
    (defun UR_Global0:object{GeneralContributionSchema} ()
        (read STOAICO|T|General STOAICO|INFO)
    )
    (defun UR_Global1:decimal ()
        (at "dollarz" (read STOAICO|T|General STOAICO|INFO ["dollarz"]))
    )
    (defun UR_Global2:integer ()
        (at "urstoa-left" (read STOAICO|T|General STOAICO|INFO ["urstoa-left"]))
    )
    (defun UR_Global3:integer ()
        (at "users" (read STOAICO|T|General STOAICO|INFO ["users"]))
    )
    (defun UR_Global4:decimal ()
        (at "wstoa-supply" (read STOAICO|T|General STOAICO|INFO ["wstoa-supply"]))
    )
    (defun UR_Global5:integer ()
        (at "nzs-count" (read STOAICO|T|General STOAICO|INFO ["nzs-count"]))
    )
    (defun UR_Global6:decimal ()
        (at "current-rps" (read STOAICO|T|General STOAICO|INFO ["current-rps"]))
    )
    (defun UR_Global7:integer ()
        (at "unclaimed-count" (read STOAICO|T|General STOAICO|INFO ["unclaimed-count"]))
    )
    (defun UR_Global8:string ()
        (at "wstoa" (read STOAICO|T|General STOAICO|INFO ["wstoa"]))
    )
    (defun UR_Global9:string ()
        (at "wurstoa" (read STOAICO|T|General STOAICO|INFO ["wurstoa"]))
    )
    (defun UR_Global10:string ()
        (at "vusd" (read STOAICO|T|General STOAICO|INFO ["vusd"]))
    )
    (defun UR_Global11:integer ()
        (at "distribution-round" (read STOAICO|T|General STOAICO|INFO ["distribution-round"]))
    )
    (defun UR_Global12:decimal ()
        (at "zombie-rewards" (read STOAICO|T|General STOAICO|INFO ["zombie-rewards"]))
    )
    (defun UR_IzAccount:bool (account:string)
        (let
            (
                (trial (try false (read STOAICO|T|User account)))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun URC_IzDustSweepClaimant:bool (account:string)
        (fold (and) true
            [
                (= (UR_Global7) 1)
                (> (UR_User1 account) 0.0)
                (< (UR_User5 account) (UR_Global11))
            ]
        )
    )
    (defun URC_ClaimableRewards (account:string)
        (if (URC_IzDustSweepClaimant account)
            (UR_Global4)
            (URC_AvailableRewards account)
        )
    )
    (defun URC_AvailableRewards (account:string)
        (let
            (
                (current-pending-rewards:decimal (UR_User4 account))
                (current-score:decimal (UR_User1 account))
                (last-rps:decimal (UR_User3 account))
                (current-rps:decimal (UR_Global6))
                (diff-rps:decimal (- current-rps last-rps))
                (gained-pending-rewards:decimal (floor (* current-score diff-rps) STOA_PREC))
            )
            (+ current-pending-rewards gained-pending-rewards)
        )
    )
    (defun URH_UncollectedAccounts:[string] ()
        (let
            (
                (cur-round:integer (UR_Global11))
            )
            (map
                (lambda (row:object{UserContributionSchema}) (at "owner-id" row))
                (select STOAICO|T|User
                    (and?
                        (where "last-collected-round" (> cur-round))
                        (where "dollarz" (< 0.0))
                    )
                )
            )
        )
    )
    (defun URCi_Collect:decimal (account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (wSTOA-supply:decimal (URC_ClaimableRewards account))
                (urSTOA-supply:decimal (dec (UR_User2 account)))
                (wSTOA-id:string (UR_Global8))
                (urSTOA-id:string (UR_Global9))
            )
            (if (!= urSTOA-supply 0.0)
                (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Mint urSTOA-id DEMIPAD|SC_NAME false))
                   (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                       (ref-TFT::URCi_MultiTransferCumulator [wSTOA-id urSTOA-id] DEMIPAD|SC_NAME account [wSTOA-supply urSTOA-supply])))
                (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                    (ref-TFT::URCi_Transfer wSTOA-id DEMIPAD|SC_NAME account wSTOA-supply)))
        )
    )
    (defun INFO_Collect:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (wSTOA-supply:decimal (URC_ClaimableRewards account))
                (urSTOA-supply:decimal (dec (UR_User2 account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [ (format "Operation: Collect distribution rewards for {} (pure-citizen, Sigma-billed)." [sa])
                  (format "Delivers {} wSTOA + {} urSTOA to the account (a payout, not a cost)." [wSTOA-supply urSTOA-supply]) ]
                [ (format "Collected {} wSTOA + {} urSTOA." [wSTOA-supply urSTOA-supply]) ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (URCi_Collect account))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun XI_CollectFor:string (patron:string account:string)
        (require-capability (SECURE))
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TS01-C1:module{TalosStageOne_ClientOneV5} TS01-C1)
                (wSTOA-supply:decimal (URC_ClaimableRewards account))
                (urSTOA-supply:decimal (dec (UR_User2 account)))
                (wSTOA-id:string (UR_Global8))
                (urSTOA-id:string (UR_Global9))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (if (!= urSTOA-supply 0.0)
                (do
                    (ref-TS01-C1::DPTF|C_Mint patron DEMIPAD|SC_NAME urSTOA-id urSTOA-supply false)
                    (if (!= wSTOA-supply 0.0)
                        (ref-TS01-C1::DPTF|C_MultiTransfer patron DEMIPAD|SC_NAME account [wSTOA-id urSTOA-id] [wSTOA-supply urSTOA-supply] true)
                        (ref-TS01-C1::DPTF|C_Transfer patron DEMIPAD|SC_NAME account urSTOA-id urSTOA-supply true)
                    )
                )
                (if (!= wSTOA-supply 0.0)
                    (ref-TS01-C1::DPTF|C_Transfer patron DEMIPAD|SC_NAME account wSTOA-id wSTOA-supply true)
                    "STOAICO: nothing owed this round -- settle-only, no delivery"
                )
            )
            (XI_ResetPendingRewards account)
            (XI_UpdateUnclaimedCount false)
            (XI_UpdateUserRPS account (UR_Global6))
            (XI_UpdateVaultSupply wSTOA-supply false)
            (XI_ResetUrstoaEarned account)
            (XI_MarkCollected account)
            (if (!= urSTOA-supply 0.0)
                (format
                    "Account {} succesfully claimed {} {} and {} {}"
                    [sa wSTOA-supply wSTOA-id urSTOA-supply urSTOA-id]
                )
                (format
                    "Account {} succesfully claimed {} {} and no {}"
                    [sa wSTOA-supply wSTOA-id urSTOA-id]
                )
            )
        )
    )
    (defun XI_ResetPendingRewards (account:string)
        (require-capability (SECURE))
        (update STOAICO|T|User account
            {"pending-rewards" : 0.0}
        )
    )
    (defun XI_UpdateUnclaimedCount (direction:bool)
        (require-capability (SECURE))
        (let
            (
                (uc:integer (UR_Global7))
                (new-uc:integer
                    (if direction
                        (+ uc 1)
                        (- uc 1)
                    )
                )
            )
            (update STOAICO|T|General STOAICO|INFO
                {"unclaimed-count" : new-uc}
            )
        )
    )
    (defun XI_InitialiseDistributionVault (dptf-ids:[string])
        (require-capability (SECURE))
        (insert STOAICO|T|General STOAICO|INFO
            {"dollarz"          : 0.0
            ,"urstoa-left"      : 250000
            ,"users"            : 0
            ,"wstoa-supply"     : 0.0
            ,"nzs-count"        : 0
            ,"current-rps"      : 0.0
            ,"unclaimed-count"  : 0
            ,"distribution-round" : 0
            ,"zombie-rewards"   : 0.0
            ,"wstoa"            : (at 0 dptf-ids)
            ,"wurstoa"          : (at 1 dptf-ids)
            ,"vusd"             : (at 2 dptf-ids)
            }
        )
    )
    (defun XI_UpdateUserScore (account:string amount:decimal direction:bool)
        (require-capability (SECURE))
        (let
            (
                (user-score:decimal (UR_User1 account))
                (new-user-score:decimal
                    (if direction
                        (+ user-score amount)
                        (- user-score amount)
                    )
                )
            )
            (update STOAICO|T|User account
                {"dollarz" : new-user-score}
            )
        )
    )
    (defun XI_UpdateUserRPS (account:string new-rps:decimal)
        (require-capability (SECURE))
        (update STOAICO|T|User account
            {"last-rps" : new-rps}
        )
    )
    (defun XI_MarkCollected (account:string)
        (require-capability (SECURE))
        (update STOAICO|T|User account
            {"last-collected-round" : (UR_Global11)}
        )
    )
    (defun XI_UpdatePendingRewards (account:string)
        (require-capability (SECURE))
        (update STOAICO|T|User account
            {"pending-rewards" : (URC_AvailableRewards account)}
        )
    )
    (defun XI_UpdateVaultScore (amount:decimal direction:bool)
        (require-capability (SECURE))
        (let
            (
                (vault-score:decimal (UR_Global1))
                (new-vault-score:decimal
                    (if direction
                        (+ vault-score amount)
                        (- vault-score amount)
                    )
                )
            )
            (update STOAICO|T|General STOAICO|INFO
                {"dollarz" : new-vault-score}
            )
        )
    )
    (defun XI_UpdateVaultSupply (amount:decimal direction:bool)
        (require-capability (SECURE))
        (let
            (
                (vault-supply:decimal (UR_Global4))
                (new-vault-supply:decimal
                    (if direction
                        (+ vault-supply amount)
                        (- vault-supply amount)
                    )
                )
            )
            (update STOAICO|T|General STOAICO|INFO
                {"wstoa-supply" : new-vault-supply}
            )
        )
    )
    (defun XI_UpdateNZS (direction:bool)
        (require-capability (SECURE))
        (let
            (
                (nzs:integer (UR_Global5))
                (new-nzs:integer
                    (if direction
                        (+ nzs 1)
                        (- nzs 1)
                    )
                )
            )
            (update STOAICO|T|General STOAICO|INFO
                {"nzs-count" : new-nzs}
            )
        )
    )
    (defun XI_UpdateVaultRPS (new-rps:decimal)
        (require-capability (SECURE))
        (update STOAICO|T|General STOAICO|INFO
            {"current-rps" : new-rps}
        )
    )
    (defun XI_ResetUnclaimedCount ()
        (require-capability (SECURE))
        (update STOAICO|T|General STOAICO|INFO
            {"unclaimed-count" : (UR_Global5)}
        )
    )
    (defun XI_IncrementDistributionRound ()
        (require-capability (SECURE))
        (update STOAICO|T|General STOAICO|INFO
            {"distribution-round" : (+ 1 (UR_Global11))}
        )
    )
    (defun XI_SetZombieRewards (amount:decimal)
        (require-capability (SECURE))
        (update STOAICO|T|General STOAICO|INFO
            {"zombie-rewards" : amount}
        )
    )
    (defun XI_ResetUrstoaEarned (account:string)
        (require-capability (SECURE))
        (update STOAICO|T|User account
            {"urstoa-earned"    : 0}
        )
    )
    (defun XI_UpdateUrstoaEarned (account:string v-usd-amount:decimal direction:bool)
        (require-capability (SECURE))
        (let
            (
                (user-score:decimal (UR_User1 account))
                (new-user-score:decimal
                    (if direction
                        (+ user-score v-usd-amount)
                        (- user-score v-usd-amount)
                    )
                )
                (vault-score:decimal (UR_Global1))
                (new-vault-score:decimal
                    (if direction
                        (+ vault-score v-usd-amount)
                        (- vault-score v-usd-amount)
                    )
                )
                (urstoa-left:integer (UR_Global2))
                (present-urstoa-earned:integer (UR_User2 account))
                (new-urstoa-earned:integer (floor (/ new-user-score 5.0)))
                (diff-urstoa:integer (- new-urstoa-earned present-urstoa-earned))
            )
            (if (= diff-urstoa 0)
                true
                (let
                    (
                        (final-urstoa-earned:integer
                            (if (< urstoa-left diff-urstoa)
                                (+ present-urstoa-earned urstoa-left)
                                new-urstoa-earned
                            )
                        )
                        (final-urstoa-left:integer
                            (if (< urstoa-left diff-urstoa)
                                0
                                (- urstoa-left diff-urstoa)
                            )
                        )
                    )
                    (update STOAICO|T|User account
                        {"urstoa-earned"    : final-urstoa-earned}
                    )
                    (update STOAICO|T|General STOAICO|INFO
                        {"urstoa-left"      : final-urstoa-left}
                    )
                )
            )
        )
    )
    (defun A_InitialiseDistributionVault (account:string)
        (let ((ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF))
            (with-capability (INIT-ICO-DISTRIBUTION)
                (let
                    (
                        (ref-DALOS:module{OuronetDalosV5} DALOS)
                        (ref-TS01-C1:module{TalosStageOne_ClientOneV5} TS01-C1)
                        (dptf-ids:list 
                            (ref-TS01-C1::DPTF|C_Issue account account
                                ["WrappedUrStoa" "VirtualIcoDollars"]
                                ["WURSTOA" "VUSDC"]
                                [3 2]
                                [true true]
                                [true true]
                                [true true]
                                [false false]
                                [false false]
                                [false false]
                            )
                        )
                        (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                        (wurstoa-id:string (at 0 dptf-ids))
                        (vusd-id:string (at 1 dptf-ids))
                    )
                    (ref-TS01-C1::DPTF|C_ToggleMintRole account (ref-DPTF::UR_Konto vusd-id) DEMIPAD|SC_NAME vusd-id true)
                    (ref-TS01-C1::DPTF|C_ToggleBurnRole account (ref-DPTF::UR_Konto vusd-id) DEMIPAD|SC_NAME vusd-id true)
                    (ref-TS01-C1::DPTF|C_ToggleMintRole account (ref-DPTF::UR_Konto wstoa-id) account wstoa-id true)
                    (ref-TS01-C1::DPTF|C_ToggleMintRole account (ref-DPTF::UR_Konto wurstoa-id) DEMIPAD|SC_NAME wurstoa-id true)
                    (ref-TS01-C1::DPTF|C_Mint account account wstoa-id 10000000.0 true)
                    (XI_InitialiseDistributionVault [wstoa-id wurstoa-id vusd-id])
                    [wurstoa-id vusd-id]
                )
            )
        ))
    (defun A_Inject (patron:string account:string wstoa-amount:decimal)
        (with-capability (STOAICO|INJECT account)
            (let
                (
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV5} TS01-C1)
                    (wSTOA-ID:string (UR_Global8))
                    (vault-score:decimal (UR_Global1))
                    (zombie:decimal (UR_Global12))
                )
                (if (> vault-score 0.0)
                    (let
                        (
                            (eff:decimal (+ wstoa-amount zombie))
                        )
                        (enforce
                            (= (UR_Global7) 0)
                            "STOAICO: previous distribution-round not fully collected — flush the stragglers (or wait for collections) before injecting again")
                        (ref-TS01-C1::DPTF|C_Transfer patron account DEMIPAD|SC_NAME wSTOA-ID wstoa-amount true)
                        (XI_UpdateVaultSupply wstoa-amount true)
                        (XI_UpdateVaultRPS (+ (UR_Global6) (floor (/ eff vault-score) STOA_PREC)))
                        (if (> zombie 0.0) (XI_SetZombieRewards 0.0) true)
                        (XI_ResetUnclaimedCount)
                        (XI_IncrementDistributionRound)
                    )
                    (do
                        (ref-TS01-C1::DPTF|C_Transfer patron account DEMIPAD|SC_NAME wSTOA-ID wstoa-amount true)
                        (XI_UpdateVaultSupply wstoa-amount true)
                        (XI_SetZombieRewards (+ zombie wstoa-amount))
                    )
                )
            )
        )
    )
    (defun A_Stake (patron:string account:string v-usd-amount:decimal)
        (with-capability (STOAICO|ADD-CONTRIBUTION account v-usd-amount)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV5} TS01-C1)
                    (v-usd-id:string (UR_Global10))
                    (user-score:decimal (UR_User1 account))
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                )
                (ref-TS01-C1::DPTF|C_Mint patron DEMIPAD|SC_NAME v-usd-id v-usd-amount false)
                (if (not (UR_IzAccount account))
                    (do
                        (insert STOAICO|T|User account
                            (UDC_UserData 0.0 0 (UR_Global6) 0.0 (UR_Global11) account)
                        )
                        (update STOAICO|T|General STOAICO|INFO
                            {"users" : (+ 1 (UR_Global3))}
                        )
                    )                
                    true
                )
                (XI_UpdatePendingRewards account)
                (if (= user-score 0.0)
                    (XI_UpdateNZS true)
                    true
                )
                (XI_UpdateUserRPS account (UR_Global6))
                (if (= (UR_Global11) 0)
                    (XI_UpdateUrstoaEarned account v-usd-amount true)
                    true)
                (XI_UpdateVaultScore v-usd-amount true)
                (XI_UpdateUserScore account v-usd-amount true)
                (format "Succesfully contributed {} $ for Ouronet Account {}"
                    [v-usd-amount sa]
                )
            )
        )
    )
    (defun A_Unstake (patron:string account:string v-usd-amount:decimal)
        (with-capability (STOAICO|REMOVE-CONTRIBUTION account v-usd-amount)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV5} TS01-C1)
                    (v-usd-id:string (UR_Global10))
                    (user-score:decimal (UR_User1 account))
                    (remaining:decimal (- user-score v-usd-amount))
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                )
                (ref-TS01-C1::DPTF|C_Burn patron DEMIPAD|SC_NAME v-usd-id v-usd-amount)
                (XI_UpdatePendingRewards account)
                (if (= remaining 0.0)
                    (XI_UpdateNZS false)
                    true
                )
                (XI_UpdateUserRPS account (UR_Global6))
                (if (= (UR_Global11) 0)
                    (XI_UpdateUrstoaEarned account v-usd-amount false)
                    true)
                (XI_UpdateVaultScore v-usd-amount false)
                (XI_UpdateUserScore account v-usd-amount false)
                (format "Succesfully uncontributed {} $ for Ouronet Account {}"
                    [v-usd-amount sa]
                )
            )
        )
    )
    (defun Ap_FlushUncollectedSlice:string (patron:string accounts:[string])
        (with-capability (STOAICO|FLUSH)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (cur-round:integer (UR_Global11))
                )
                (map
                    (lambda (account:string)
                        (if (< (UR_User5 account) cur-round)
                            (XI_CollectFor patron account)
                            (format "Account {} already collected — skipped" [(ref-I|OURONET::OI|UC_ShortAccount account)])
                        )
                    )
                    accounts
                )
                (format "Flush slice processed {} account(s)" [(length accounts)])
            )
        )
    )
    (defun AA_FlushUncollected:string (patron:string)
        (with-capability (STOAICO|FLUSH)
            (let
                (
                    (accounts:[string] (URH_UncollectedAccounts))
                )
                (map (lambda (account:string) (XI_CollectFor patron account)) accounts)
                (format "Flushed {} uncollected account(s)" [(length accounts)])
            )
        )
    )
    (defun C_Collect (patron:string account:string)
        (with-capability (STOAICO|REDEEM-CONTRIBUTION account)
            (XI_CollectFor patron account)
        )
    )
)


;; --- tables for 05_STOAICO.pact (4 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table STOAICO|T|User)
;; (create-table STOAICO|T|General)

;; ===== 2_CITIZEN/7_Launchpad/99_TS02-CPAD.pact =====================
;; CitizenLaunchpadTalosV1: already deployed and unchanged -- see LIVE_INTERFACES

(module TS02-CPAD GOV
    (implements OuronetPolicyV2)
    (implements CitizenLaunchpadTalosV1)
    (defconst GOV|MD_TS02-CPAD                          (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|TS02-CPAD_ADMIN)))
    (defcap GOV|TS02-CPAD_ADMIN ()                      (enforce-guard GOV|MD_TS02-CPAD))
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
        (with-capability (GOV|TS02-CPAD_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|TS02-CPAD_ADMIN)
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
        (with-capability (GOV|TS02-CPAD_ADMIN)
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
        (with-capability (GOV|TS02-CPAD_ADMIN)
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
                (ref-P|SPARK:module{OuronetPolicyV2} DEMIPAD-SPARK)
                (ref-P|SNAKES:module{OuronetPolicyV2} DEMIPAD-SNAKES)
                (ref-P|CUSTODIANS:module{OuronetPolicyV2} DEMIPAD-CUSTODIANS)
                (ref-P|KPAY:module{OuronetPolicyV2} DEMIPAD-STOICPAY)
                (ref-P|STOAICO:module{OuronetPolicyV2} STOAICO)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|SPARK::P|A_AddIMP mg)
            (ref-P|SNAKES::P|A_AddIMP mg)
            (ref-P|CUSTODIANS::P|A_AddIMP mg)
            (ref-P|KPAY::P|A_AddIMP mg)
            (ref-P|STOAICO::P|A_AddIMP mg)
            (ref-P|TS01-A::P|A_AddIMP mg)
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
    (defun SPARK|C_BuySparks (patron:string buyer:string sparks-amount:integer iz-native:bool max-cost:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                    (ref-SPARK:module{SparksV4} DEMIPAD-SPARK)
                )
                (ref-SPARK::C_BuySparks patron buyer sparks-amount iz-native max-cost)
                (ref-TS01-A::XB_DynamicFuelSTOA)
            )
        )
    )
    (defun SPARK|C_RedemAllSparks (patron:string redemption-payer:string account-to-redeem:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-SPARK:module{SparksV4} DEMIPAD-SPARK)
                )
                (ref-SPARK::C_RedemAllSparks patron redemption-payer account-to-redeem)
            )
        )
    )
    (defun SPARK|C_RedemFewSparks (patron:string redemption-payer:string account-to-redeem:string redemption-quantity:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-SPARK:module{SparksV4} DEMIPAD-SPARK)
                )
                (ref-SPARK::C_RedemFewSparks patron redemption-payer account-to-redeem redemption-quantity)
            )
        )
    )
    (defun SNAKES|C_Acquire (patron:string buyer:string nonce:integer amount:integer iz-native:bool max-cost:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                    (ref-SNAKES:module{SaleSnakesV4} DEMIPAD-SNAKES)
                )
                (ref-SNAKES::C_Acquire patron buyer nonce amount iz-native max-cost)
                (ref-TS01-A::XB_DynamicFuelSTOA)
            )
        )
    )
    (defun CUSTODIANS|C_Acquire (patron:string buyer:string nonce:integer amount:integer iz-native:bool max-cost:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                    (ref-CUSTODIANS:module{SaleCustodiansV4} DEMIPAD-CUSTODIANS)
                )
                (ref-CUSTODIANS::C_Acquire patron buyer nonce amount iz-native max-cost)
                (ref-TS01-A::XB_DynamicFuelSTOA)
            )
        )
    )
    (defun KPAY|C_BuyStoicPay (patron:string buyer:string kpay-amount:integer iz-native:bool max-cost:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                    (ref-KPAY:module{StoicPayV5} DEMIPAD-STOICPAY)
                    (acquisition-text:string (ref-KPAY::C_BuyStoicPay patron buyer kpay-amount iz-native max-cost))
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                acquisition-text
            )
        )
    )
    (defun STOAICO|C_Collect (patron:string account:string)
        (let ((ref-P|STOAICO:module{StoicIcoV1} STOAICO))
            (with-capability (P|TS)
                (ref-P|STOAICO::C_Collect patron account)
            )
        ))
)


;; --- tables for 99_TS02-CPAD.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/Z_Reads/01_INFO-TWO.pact ===============
;; InfoTwoV4: already deployed and unchanged -- see LIVE_INTERFACES

(module INFO-TWO GOV
    (defconst GOV|MD_INFO|DPTF                          (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|INFO|DPTF_ADMIN)))
    (defcap GOV|INFO|DPTF_ADMIN ()                      (enforce-guard GOV|MD_INFO|DPTF))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|SWP|SC_NAME ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|SWP|SC_NAME)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst SWP|SC_NAME                               (GOV|SWP|SC_NAME))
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
    (defun INFO_DPDC-R|Toggle:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string son:bool label:string ico:object{IgnisCollectorV4.OutputCumulator} toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds {} Role for {} {} to {}" [label (if son "SFT" "NFT") id sa]) (format "Operation: Removes {} Role for {} {} to {}" [label (if son "SFT" "NFT") id sa]))]
                [(if toggle (format "{} Role added for {} to {}" [label id sa]) (format "{} Role removed for {} to {}" [label id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_DPNF|ToggleBurnRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account false "Burn" (r::URCi_ToggleBurnRole id false) toggle)
        )
    )
    (defun INFO_DPSF|ToggleBurnRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account true "Burn" (r::URCi_ToggleBurnRole id true) toggle)
        )
    )
    (defun INFO_DPNF|ToggleExemptionRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account false "Fee-Exemption" (r::URCi_ToggleExemptionRole id false) toggle)
        )
    )
    (defun INFO_DPSF|ToggleExemptionRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account true "Fee-Exemption" (r::URCi_ToggleExemptionRole id true) toggle)
        )
    )
    (defun INFO_DPNF|ToggleFreezeAccount:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account false "Freeze" (r::URCi_ToggleFreezeAccount id false) toggle)
        )
    )
    (defun INFO_DPSF|ToggleFreezeAccount:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account true "Freeze" (r::URCi_ToggleFreezeAccount id true) toggle)
        )
    )
    (defun INFO_DPNF|ToggleModifyCreatorRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account false "Modify-Creator" (r::URCi_ToggleModifyCreatorRole id false) toggle)
        )
    )
    (defun INFO_DPSF|ToggleModifyCreatorRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account true "Modify-Creator" (r::URCi_ToggleModifyCreatorRole id true) toggle)
        )
    )
    (defun INFO_DPNF|ToggleModifyRoyaltiesRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account false "Modify-Royalties" (r::URCi_ToggleModifyRoyaltiesRole id false) toggle)
        )
    )
    (defun INFO_DPSF|ToggleModifyRoyaltiesRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account true "Modify-Royalties" (r::URCi_ToggleModifyRoyaltiesRole id true) toggle)
        )
    )
    (defun INFO_DPNF|ToggleTransferRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account false "Transfer" (r::URCi_ToggleTransferRole id false) toggle)
        )
    )
    (defun INFO_DPSF|ToggleTransferRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account true "Transfer" (r::URCi_ToggleTransferRole id true) toggle)
        )
    )
    (defun INFO_DPNF|ToggleUpdateRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account false "Update" (r::URCi_ToggleUpdateRole id false) toggle)
        )
    )
    (defun INFO_DPSF|ToggleUpdateRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account true "Update" (r::URCi_ToggleUpdateRole id true) toggle)
        )
    )
    (defun INFO_DPSF|ToggleAddQuantityRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Toggle patron id account true "Add-Quantity" (r::URCi_ToggleAddQuantityRole id) toggle)
        )
    )
    (defun INFO_DPDC-R|Move:object{OuronetInfoV4.ClientInfo} (patron:string id:string new-account:string son:bool label:string ico:object{IgnisCollectorV4.OutputCumulator})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount new-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Moves the {} Role of {} {} to {}" [label (if son "SFT" "NFT") id sa])]
                [(format "{} Role of {} succesfully moved to {}" [label id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_DPNF|MoveCreateRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string new-account:string)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Move patron id new-account false "Create" (r::URCi_MoveCreateRole id false))
        )
    )
    (defun INFO_DPSF|MoveCreateRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string new-account:string)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Move patron id new-account true "Create" (r::URCi_MoveCreateRole id true))
        )
    )
    (defun INFO_DPNF|MoveRecreateRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string new-account:string)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Move patron id new-account false "Recreate" (r::URCi_MoveRecreateRole id false))
        )
    )
    (defun INFO_DPSF|MoveRecreateRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string new-account:string)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Move patron id new-account true "Recreate" (r::URCi_MoveRecreateRole id true))
        )
    )
    (defun INFO_DPNF|MoveSetUriRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string new-account:string)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Move patron id new-account false "Set-URI" (r::URCi_MoveSetUriRole id false))
        )
    )
    (defun INFO_DPSF|MoveSetUriRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string new-account:string)
        (let
            (
                (r:module{DpdcRolesV3} DPDC-R)
            )
            (INFO_DPDC-R|Move patron id new-account true "Set-URI" (r::URCi_MoveSetUriRole id true))
        )
    )
    (defun INFO_DPDC-MNG|Simple:object{OuronetInfoV4.ClientInfo} (patron:string desc:string result:string ico:object{IgnisCollectorV4.OutputCumulator})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo [desc] [result]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_DPNF|Control:object{OuronetInfoV4.ClientInfo} (patron:string id:string cu:bool cco:bool ccc:bool casr:bool ctncr:bool cf:bool cw:bool cp:bool)
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Controls Boolean Properties of NFT {}" [id]) (format "Succesfully controlled Properties of NFT {}" [id]) (r::URCi_Control id false))
        )
    )
    (defun INFO_DPSF|Control:object{OuronetInfoV4.ClientInfo} (patron:string id:string cu:bool cco:bool ccc:bool casr:bool ctncr:bool cf:bool cw:bool cp:bool)
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Controls Boolean Properties of SFT {}" [id]) (format "Succesfully controlled Properties of SFT {}" [id]) (r::URCi_Control id true))
        )
    )
    (defun INFO_DPNF|TogglePause:object{OuronetInfoV4.ClientInfo} (patron:string id:string toggle:bool)
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|Simple patron (if toggle (format "Operation: Pauses NFT {}" [id]) (format "Operation: Unpauses NFT {}" [id])) (format "NFT {} pause toggled" [id]) (r::URCi_TogglePause id false))
        )
    )
    (defun INFO_DPSF|TogglePause:object{OuronetInfoV4.ClientInfo} (patron:string id:string toggle:bool)
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|Simple patron (if toggle (format "Operation: Pauses SFT {}" [id]) (format "Operation: Unpauses SFT {}" [id])) (format "SFT {} pause toggled" [id]) (r::URCi_TogglePause id true))
        )
    )
    (defun INFO_DPNF|Respawn:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer)
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Respawns NFT {} Nonce {}" [id nonce]) (format "Succesfully respawned NFT {} Nonce {}" [id nonce]) (r::URCi_RespawnNFT id))
        )
    )
    (defun INFO_DPSF|AddQuantity:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer amount:integer)
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Adds {} quantity to SFT {} Nonce {}" [amount id nonce]) (format "Succesfully added {} quantity to SFT {} Nonce {}" [amount id nonce]) (r::URCi_AddQuantity id))
        )
    )
    (defun INFO_DPDC-N|Field:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string son:bool label:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (r:module{DpdcNonceV3} DPDC-N)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates the {} of {} {}" [label (if son "SFT" "NFT") id])]
                [(format "{} of {} {} succesfully updated" [label (if son "SFT" "NFT") id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (r::URCi_UpdateNonceField account)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_DPDC-N|Bulk:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string son:bool label:string count:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (r:module{DpdcNonceV3} DPDC-N)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates {} {} of {} {}" [count label (if son "SFT" "NFT") id])]
                [(format "{} {} of {} {} succesfully updated" [count label (if son "SFT" "NFT") id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (r::URCi_UpdateNonces account count)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_DPNF|UpdateNonceName:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool name:string) (INFO_DPDC-N|Field patron id account false (format "Name (Nonce {})" [nonce])))
    (defun INFO_DPNF|UpdateNonceDescription:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool description:string) (INFO_DPDC-N|Field patron id account false (format "Description (Nonce {})" [nonce])))
    (defun INFO_DPNF|UpdateNonceRoyalty:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool royalty-value:decimal) (INFO_DPDC-N|Field patron id account false (format "Royalty (Nonce {})" [nonce])))
    (defun INFO_DPNF|UpdateNonceIgnisRoyalty:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool royalty-value:decimal) (INFO_DPDC-N|Field patron id account false (format "Ignis-Royalty (Nonce {})" [nonce])))
    (defun INFO_DPNF|UpdateNonceURI:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool ay:object{DpdcUdcV2.URI|Type} u1:object{DpdcUdcV2.URI|Data} u2:object{DpdcUdcV2.URI|Data} u3:object{DpdcUdcV2.URI|Data}) (INFO_DPDC-N|Field patron id account false (format "URI (Nonce {})" [nonce])))
    (defun INFO_DPNF|UpdateNonceMetaData:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool meta-data:object) (INFO_DPDC-N|Field patron id account false (format "Meta-Data (Nonce {})" [nonce])))
    (defun INFO_DPNF|UpdateNonceScore:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool score:decimal) (INFO_DPDC-N|Field patron id account false (format "Score (Nonce {})" [nonce])))
    (defun INFO_DPNF|RemoveNonceScore:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool) (INFO_DPDC-N|Field patron id account false (format "Score-Removal (Nonce {})" [nonce])))
    (defun INFO_DPNF|UpdateSetNonceName:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool name:string) (INFO_DPDC-N|Field patron id account false (format "Name (Set-Class {})" [set-class])))
    (defun INFO_DPNF|UpdateSetNonceDescription:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool description:string) (INFO_DPDC-N|Field patron id account false (format "Description (Set-Class {})" [set-class])))
    (defun INFO_DPNF|UpdateSetNonceRoyalty:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool royalty-value:decimal) (INFO_DPDC-N|Field patron id account false (format "Royalty (Set-Class {})" [set-class])))
    (defun INFO_DPNF|UpdateSetNonceIgnisRoyalty:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool royalty-value:decimal) (INFO_DPDC-N|Field patron id account false (format "Ignis-Royalty (Set-Class {})" [set-class])))
    (defun INFO_DPNF|UpdateSetNonceURI:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool ay:object{DpdcUdcV2.URI|Type} u1:object{DpdcUdcV2.URI|Data} u2:object{DpdcUdcV2.URI|Data} u3:object{DpdcUdcV2.URI|Data}) (INFO_DPDC-N|Field patron id account false (format "URI (Set-Class {})" [set-class])))
    (defun INFO_DPNF|UpdateSetNonceMetaData:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool meta-data:object) (INFO_DPDC-N|Field patron id account false (format "Meta-Data (Set-Class {})" [set-class])))
    (defun INFO_DPNF|UpdateSetNonceScore:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool score:decimal) (INFO_DPDC-N|Field patron id account false (format "Score (Set-Class {})" [set-class])))
    (defun INFO_DPNF|RemoveSetNonceScore:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool) (INFO_DPDC-N|Field patron id account false (format "Score-Removal (Set-Class {})" [set-class])))
    (defun INFO_DPNF|UpdateNonce:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool new-nonce-data:object{DpdcUdcV2.DPDC|NonceData}) (INFO_DPDC-N|Bulk patron id account false "Nonce" 1))
    (defun INFO_DPNF|UpdateNonces:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonces:[integer] nos:bool new-nonces-data:[object{DpdcUdcV2.DPDC|NonceData}]) (INFO_DPDC-N|Bulk patron id account false "Nonces" (length nonces)))
    (defun INFO_DPNF|UpdateSetNonce:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool new-nonce-data:object{DpdcUdcV2.DPDC|NonceData}) (INFO_DPDC-N|Bulk patron id account false "Set-Nonce" 1))
    (defun INFO_DPNF|UpdateSetNonces:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-classes:[integer] nos:bool new-nonces-data:[object{DpdcUdcV2.DPDC|NonceData}]) (INFO_DPDC-N|Bulk patron id account false "Set-Nonces" (length set-classes)))
    (defun INFO_DPSF|UpdateNonceName:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool name:string) (INFO_DPDC-N|Field patron id account true (format "Name (Nonce {})" [nonce])))
    (defun INFO_DPSF|UpdateNonceDescription:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool description:string) (INFO_DPDC-N|Field patron id account true (format "Description (Nonce {})" [nonce])))
    (defun INFO_DPSF|UpdateNonceRoyalty:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool royalty-value:decimal) (INFO_DPDC-N|Field patron id account true (format "Royalty (Nonce {})" [nonce])))
    (defun INFO_DPSF|UpdateNonceIgnisRoyalty:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool royalty-value:decimal) (INFO_DPDC-N|Field patron id account true (format "Ignis-Royalty (Nonce {})" [nonce])))
    (defun INFO_DPSF|UpdateNonceURI:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool ay:object{DpdcUdcV2.URI|Type} u1:object{DpdcUdcV2.URI|Data} u2:object{DpdcUdcV2.URI|Data} u3:object{DpdcUdcV2.URI|Data}) (INFO_DPDC-N|Field patron id account true (format "URI (Nonce {})" [nonce])))
    (defun INFO_DPSF|UpdateNonceMetaData:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool meta-data:object) (INFO_DPDC-N|Field patron id account true (format "Meta-Data (Nonce {})" [nonce])))
    (defun INFO_DPSF|UpdateNonceScore:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool score:decimal) (INFO_DPDC-N|Field patron id account true (format "Score (Nonce {})" [nonce])))
    (defun INFO_DPSF|RemoveNonceScore:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool) (INFO_DPDC-N|Field patron id account true (format "Score-Removal (Nonce {})" [nonce])))
    (defun INFO_DPSF|UpdateSetNonceName:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool name:string) (INFO_DPDC-N|Field patron id account true (format "Name (Set-Class {})" [set-class])))
    (defun INFO_DPSF|UpdateSetNonceDescription:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool description:string) (INFO_DPDC-N|Field patron id account true (format "Description (Set-Class {})" [set-class])))
    (defun INFO_DPSF|UpdateSetNonceRoyalty:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool royalty-value:decimal) (INFO_DPDC-N|Field patron id account true (format "Royalty (Set-Class {})" [set-class])))
    (defun INFO_DPSF|UpdateSetNonceIgnisRoyalty:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool royalty-value:decimal) (INFO_DPDC-N|Field patron id account true (format "Ignis-Royalty (Set-Class {})" [set-class])))
    (defun INFO_DPSF|UpdateSetNonceURI:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool ay:object{DpdcUdcV2.URI|Type} u1:object{DpdcUdcV2.URI|Data} u2:object{DpdcUdcV2.URI|Data} u3:object{DpdcUdcV2.URI|Data}) (INFO_DPDC-N|Field patron id account true (format "URI (Set-Class {})" [set-class])))
    (defun INFO_DPSF|UpdateSetNonceMetaData:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool meta-data:object) (INFO_DPDC-N|Field patron id account true (format "Meta-Data (Set-Class {})" [set-class])))
    (defun INFO_DPSF|UpdateSetNonceScore:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool score:decimal) (INFO_DPDC-N|Field patron id account true (format "Score (Set-Class {})" [set-class])))
    (defun INFO_DPSF|RemoveSetNonceScore:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool) (INFO_DPDC-N|Field patron id account true (format "Score-Removal (Set-Class {})" [set-class])))
    (defun INFO_DPSF|UpdateNonce:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer nos:bool new-nonce-data:object{DpdcUdcV2.DPDC|NonceData}) (INFO_DPDC-N|Bulk patron id account true "Nonce" 1))
    (defun INFO_DPSF|UpdateNonces:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonces:[integer] nos:bool new-nonces-data:[object{DpdcUdcV2.DPDC|NonceData}]) (INFO_DPDC-N|Bulk patron id account true "Nonces" (length nonces)))
    (defun INFO_DPSF|UpdateSetNonce:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-class:integer nos:bool new-nonce-data:object{DpdcUdcV2.DPDC|NonceData}) (INFO_DPDC-N|Bulk patron id account true "Set-Nonce" 1))
    (defun INFO_DPSF|UpdateSetNonces:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string set-classes:[integer] nos:bool new-nonces-data:[object{DpdcUdcV2.DPDC|NonceData}]) (INFO_DPDC-N|Bulk patron id account true "Set-Nonces" (length set-classes)))
    (defun INFO_DPDC-MNG|WipeMulti:object{OuronetInfoV4.ClientInfo} (patron:string id:string son:bool obj:object{DpdcManagementV4.RemovableNonces} label:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (r:module{DpdcManagementV4} DPDC-MNG)
                (n:integer (length (at "r-nonces" obj)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: {} wipe of {} {} Nonces of {}" [label (if son "SFT" "NFT") n id])]
                [(format "{} wipe of {} {} Nonces of {} succesful" [label (if son "SFT" "NFT") n id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (r::URCi_WipeCumulator id son obj)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_DPNF|WipeNonce:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer)
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Wipes NFT {} Nonce {}" [id nonce]) (format "NFT {} Nonce {} wiped" [id nonce]) (r::URCi_WipeNonce id false))
        )
    )
    (defun INFO_DPSF|WipeNonce:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer)
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Wipes SFT {} Nonce {}" [id nonce]) (format "SFT {} Nonce {} wiped" [id nonce]) (r::URCi_WipeNonce id true))
        )
    )
    (defun INFO_DPSF|WipeNoncePartialy:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer amount:integer)
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Partially wipes {} of SFT {} Nonce {}" [amount id nonce]) (format "Partially wiped {} of SFT {} Nonce {}" [amount id nonce]) (r::URCi_WipeSlim id))
        )
    )
    (defun INFO_DPNF|WipeHeavy:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string)
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|WipeMulti patron id false (r::URHC_WipePure account id false) "Heavy")
        )
    )
    (defun INFO_DPSF|WipeHeavy:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string)
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|WipeMulti patron id true (r::URHC_WipePure account id true) "Heavy")
        )
    )
    (defun INFO_DPNF|WipePure:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string removable-nonces-obj:object{DpdcManagementV4.RemovableNonces}) (INFO_DPDC-MNG|WipeMulti patron id false removable-nonces-obj "Pure"))
    (defun INFO_DPSF|WipePure:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string removable-nonces-obj:object{DpdcManagementV4.RemovableNonces}) (INFO_DPDC-MNG|WipeMulti patron id true removable-nonces-obj "Pure"))
    (defun INFO_DPNF|WipeClean:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string nonces:[integer])
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
                (d:module{DpdcV4} DPDC)
            )
            (INFO_DPDC-MNG|WipeMulti patron id false (r::UDC_RemovableNonces nonces (d::UR_AccountNoncesSupplies account id false nonces)) "Clean")
        )
    )
    (defun INFO_DPSF|WipeClean:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string nonces:[integer])
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
                (d:module{DpdcV4} DPDC)
            )
            (INFO_DPDC-MNG|WipeMulti patron id true (r::UDC_RemovableNonces nonces (d::UR_AccountNoncesSupplies account id true nonces)) "Clean")
        )
    )
    (defun INFO_DPNF|WipeDirty:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string nonces:[integer])
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|WipeMulti patron id false (r::URC_FilterAccountViableNonces account id false nonces) "Dirty")
        )
    )
    (defun INFO_DPSF|WipeDirty:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string nonces:[integer])
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|WipeMulti patron id true (r::URC_FilterAccountViableNonces account id true nonces) "Dirty")
        )
    )
    (defun INFO_DPNF|WipeSlice:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string removable-nonces-obj:object{DpdcManagementV4.RemovableNonces}) (INFO_DPDC-MNG|WipeMulti patron id false removable-nonces-obj "Hydra-Slice"))
    (defun INFO_DPSF|WipeSlice:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string removable-nonces-obj:object{DpdcManagementV4.RemovableNonces}) (INFO_DPDC-MNG|WipeMulti patron id true removable-nonces-obj "Hydra-Slice"))
    (defun INFO_DPDC-MNG|WipeFull:object{OuronetInfoV4.ClientInfo} (patron:string id:string son:bool plan:object{DpdcManagementV4.DPDC-MNG|WipeSlicePlan})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (r:module{DpdcManagementV4} DPDC-MNG)
                (slice-count:integer (at "slice-count" plan))
                (total-ifp:decimal
                    (fold (+) 0.0
                        (map
                            (lambda
                                (slice:object{DpdcManagementV4.RemovableNonces})
                                (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (r::URCi_WipeCumulator id son slice))
                            )
                            (at "slices" plan)
                        )
                    )
                )
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Hydra wipe campaign of {} {} over {} slice tx(s)" [(if son "SFT" "NFT") id slice-count])]
                [(format "Hydra wipe campaign of {} {} over {} slice tx(s) succesful" [(if son "SFT" "NFT") id slice-count])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron total-ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [slice-count])
        ))
    (defun INFO_DPNF|WipeFull:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string plan:object{DpdcManagementV4.DPDC-MNG|WipeSlicePlan}) (INFO_DPDC-MNG|WipeFull patron id false plan))
    (defun INFO_DPSF|WipeFull:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string plan:object{DpdcManagementV4.DPDC-MNG|WipeSlicePlan}) (INFO_DPDC-MNG|WipeFull patron id true plan))
    (defun INFO_DPNF|Burn:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer)
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
                (d:module{DpdcV4} DPDC)
            )
            (d::UEV_id id false)
            (INFO_DPDC-MNG|Simple patron (format "Operation: Burns NFT {} Nonce {}" [id nonce]) (format "NFT {} Nonce {} burned" [id nonce]) (r::URCi_BurnNFT id))
        )
    )
    (defun INFO_DPSF|Burn:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer amount:integer)
        (let
            (
                (r:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Burns {} of SFT {} Nonce {}" [amount id nonce]) (format "Burned {} of SFT {} Nonce {}" [amount id nonce]) (r::URCi_BurnSFT id))
        )
    )
    (defun INFO_DPNF|TransferNonce:object{OuronetInfoV4.ClientInfo} (patron:string id:string sender:string receiver:string nonce:integer amount:integer method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (t:module{DpdcTransferV3} DPDC-T)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Transfers {} of NFT {} Nonce {} to {}" [amount id nonce (ref-I|OURONET::OI|UC_ShortAccount receiver)]) (format "Transferred {} of NFT {} Nonce {}" [amount id nonce]) (t::URCi_MultiTransferCumulator [id] [false] sender receiver [[nonce]] [[amount]]))
        )
    )
    (defun INFO_DPSF|TransferNonce:object{OuronetInfoV4.ClientInfo} (patron:string id:string sender:string receiver:string nonce:integer amount:integer method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (t:module{DpdcTransferV3} DPDC-T)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Transfers {} of SFT {} Nonce {} to {}" [amount id nonce (ref-I|OURONET::OI|UC_ShortAccount receiver)]) (format "Transferred {} of SFT {} Nonce {}" [amount id nonce]) (t::URCi_MultiTransferCumulator [id] [true] sender receiver [[nonce]] [[amount]]))
        )
    )
    (defun INFO_DPNF|TransferNonces:object{OuronetInfoV4.ClientInfo} (patron:string id:string sender:string receiver:string nonces:[integer] amounts:[integer] method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (t:module{DpdcTransferV3} DPDC-T)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Transfers {} Nonces of NFT {} to {}" [(length nonces) id (ref-I|OURONET::OI|UC_ShortAccount receiver)]) (format "Transferred {} Nonces of NFT {}" [(length nonces) id]) (t::URCi_MultiTransferCumulator [id] [false] sender receiver [nonces] [amounts]))
        )
    )
    (defun INFO_DPSF|TransferNonces:object{OuronetInfoV4.ClientInfo} (patron:string id:string sender:string receiver:string nonces:[integer] amounts:[integer] method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (t:module{DpdcTransferV3} DPDC-T)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Transfers {} Nonces of SFT {} to {}" [(length nonces) id (ref-I|OURONET::OI|UC_ShortAccount receiver)]) (format "Transferred {} Nonces of SFT {}" [(length nonces) id]) (t::URCi_MultiTransferCumulator [id] [true] sender receiver [nonces] [amounts]))
        )
    )
    (defun INFO_DPDC|MultiTransfer:object{OuronetInfoV4.ClientInfo} (patron:string ids:[string] sons:[bool] sender:string receiver:string nonces-array:[[integer]] amounts-array:[[integer]] method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (t:module{DpdcTransferV3} DPDC-T)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Multi-transfers {} Collectable(s) to {}" [(length ids) (ref-I|OURONET::OI|UC_ShortAccount receiver)]) (format "Multi-transferred {} Collectable(s) to {}" [(length ids) (ref-I|OURONET::OI|UC_ShortAccount receiver)]) (t::URCi_MultiTransferCumulator ids sons sender receiver nonces-array amounts-array))
        )
    )
    (defun INFO_DPDC|BulkTransfer:object{OuronetInfoV4.ClientInfo} (patron:string id:string son:bool nonces-array:[[integer]] amounts-array:[[integer]] sender:string receiver-lst:[string] method:bool)
        (let
            (
                (t:module{DpdcTransferV3} DPDC-T)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Bulk-transfers Collectable {} to {} receivers" [id (length receiver-lst)]) (format "Bulk-transferred Collectable {} to {} receivers" [id (length receiver-lst)]) (t::URCi_BulkTransferCumulator id son sender receiver-lst nonces-array amounts-array))
        )
    )
    (defun INFO_DPNF|BulkTransfer:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces-array:[[integer]] amounts-array:[[integer]] sender:string receiver-lst:[string] method:bool)
        (let
            (
                (t:module{DpdcTransferV3} DPDC-T)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Bulk-transfers NFT {} to {} receivers" [id (length receiver-lst)]) (format "Bulk-transferred NFT {} to {} receivers" [id (length receiver-lst)]) (t::URCi_BulkTransferCumulator id false sender receiver-lst nonces-array amounts-array))
        )
    )
    (defun INFO_DPSF|BulkTransfer:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces-array:[[integer]] amounts-array:[[integer]] sender:string receiver-lst:[string] method:bool)
        (let
            (
                (t:module{DpdcTransferV3} DPDC-T)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Bulk-transfers SFT {} to {} receivers" [id (length receiver-lst)]) (format "Bulk-transferred SFT {} to {} receivers" [id (length receiver-lst)]) (t::URCi_BulkTransferCumulator id true sender receiver-lst nonces-array amounts-array))
        )
    )
    (defun INFO_DPNF|Repurpose:object{OuronetInfoV4.ClientInfo} (patron:string id:string repurpose-from:string repurpose-to:string nonces:[integer] amounts:[integer])
        (let
            (
                (t:module{DpdcTransferV3} DPDC-T)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Repurposes {} Nonces of NFT {}" [(length nonces) id]) (format "Repurposed {} Nonces of NFT {}" [(length nonces) id]) (t::URCi_RepurposeCollectable id false amounts))
        )
    )
    (defun INFO_DPSF|Repurpose:object{OuronetInfoV4.ClientInfo} (patron:string id:string repurpose-from:string repurpose-to:string nonces:[integer] amounts:[integer])
        (let
            (
                (t:module{DpdcTransferV3} DPDC-T)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Repurposes {} Nonces of SFT {}" [(length nonces) id]) (format "Repurposed {} Nonces of SFT {}" [(length nonces) id]) (t::URCi_RepurposeCollectable id true amounts))
        )
    )
    (defun INFO_DPNF|RepurposeFragments:object{OuronetInfoV4.ClientInfo} (patron:string id:string repurpose-from:string repurpose-to:string nonces:[integer] amounts:[integer])
        (let
            (
                (fr:module{DpdcFragmentsV4} DPDC-F)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Repurposes {} Fragment-Nonces of NFT {}" [(length nonces) id]) (format "Repurposed {} Fragment-Nonces of NFT {}" [(length nonces) id]) (fr::URCi_RepurposeCollectableFragments id false amounts))
        )
    )
    (defun INFO_DPSF|RepurposeFragments:object{OuronetInfoV4.ClientInfo} (patron:string id:string repurpose-from:string repurpose-to:string nonces:[integer] amounts:[integer])
        (let
            (
                (fr:module{DpdcFragmentsV4} DPDC-F)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Repurposes {} Fragment-Nonces of SFT {}" [(length nonces) id]) (format "Repurposed {} Fragment-Nonces of SFT {}" [(length nonces) id]) (fr::URCi_RepurposeCollectableFragments id true amounts))
        )
    )
    (defun INFO_DPNF|Make:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string nonces:[integer] set-class:integer)
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Makes an NFT {} Set (class {}) from {} Nonces" [id set-class (length nonces)]) (format "NFT {} Set (class {}) made" [id set-class]) (s::URCi_MakeNonFungibleSet account id nonces))
        )
    )
    (defun INFO_DPSF|Make:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string nonces:[integer] set-class:integer how-many-sets:integer)
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Makes {} SFT {} Sets (class {}) from {} Nonces" [how-many-sets id set-class (length nonces)]) (format "{} SFT {} Sets (class {}) made" [how-many-sets id set-class]) (s::URCi_MakeSemiFungibleSet account id nonces how-many-sets))
        )
    )
    (defun INFO_DPNF|Break:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string nonce:integer)
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Breaks NFT {} Set-Nonce {}" [id nonce]) (format "NFT {} Set-Nonce {} broken" [id nonce]) (s::URCi_BreakNonFungibleSet account id nonce))
        )
    )
    (defun INFO_DPSF|Break:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string nonce:integer how-many-sets:integer)
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Breaks {} SFT {} Set-Nonce {}" [how-many-sets id nonce]) (format "{} SFT {} Set-Nonce {} broken" [how-many-sets id nonce]) (s::URCi_BreakSemiFungibleSet account id nonce how-many-sets))
        )
    )
    (defun INFO_DPNF|DefinePrimordialSet:object{OuronetInfoV4.ClientInfo} (patron:string id:string set-name:string score-multiplier:decimal set-definition:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}] ind:object{DpdcUdcV2.DPDC|NonceData})
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Defines Primordial Set '{}' for NFT {}" [set-name id]) (format "Primordial Set '{}' defined for NFT {}" [set-name id]) (s::URCi_DefinePrimordialSet id false))
        )
    )
    (defun INFO_DPSF|DefinePrimordialSet:object{OuronetInfoV4.ClientInfo} (patron:string id:string set-name:string score-multiplier:decimal set-definition:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}] ind:object{DpdcUdcV2.DPDC|NonceData})
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Defines Primordial Set '{}' for SFT {}" [set-name id]) (format "Primordial Set '{}' defined for SFT {}" [set-name id]) (s::URCi_DefinePrimordialSet id true))
        )
    )
    (defun INFO_DPNF|DefineCompositeSet:object{OuronetInfoV4.ClientInfo} (patron:string id:string set-name:string score-multiplier:decimal set-definition:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}] ind:object{DpdcUdcV2.DPDC|NonceData})
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Defines Composite Set '{}' for NFT {}" [set-name id]) (format "Composite Set '{}' defined for NFT {}" [set-name id]) (s::URCi_DefineCompositeSet id false))
        )
    )
    (defun INFO_DPSF|DefineCompositeSet:object{OuronetInfoV4.ClientInfo} (patron:string id:string set-name:string score-multiplier:decimal set-definition:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}] ind:object{DpdcUdcV2.DPDC|NonceData})
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Defines Composite Set '{}' for SFT {}" [set-name id]) (format "Composite Set '{}' defined for SFT {}" [set-name id]) (s::URCi_DefineCompositeSet id true))
        )
    )
    (defun INFO_DPNF|DefineHybridSet:object{OuronetInfoV4.ClientInfo} (patron:string id:string set-name:string score-multiplier:decimal primordial-sd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}] composite-sd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}] ind:object{DpdcUdcV2.DPDC|NonceData})
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Defines Hybrid Set '{}' for NFT {}" [set-name id]) (format "Hybrid Set '{}' defined for NFT {}" [set-name id]) (s::URCi_DefineHybridSet id false))
        )
    )
    (defun INFO_DPSF|DefineHybridSet:object{OuronetInfoV4.ClientInfo} (patron:string id:string set-name:string score-multiplier:decimal primordial-sd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}] composite-sd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}] ind:object{DpdcUdcV2.DPDC|NonceData})
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Defines Hybrid Set '{}' for SFT {}" [set-name id]) (format "Hybrid Set '{}' defined for SFT {}" [set-name id]) (s::URCi_DefineHybridSet id true))
        )
    )
    (defun INFO_DPNF|RenameSet:object{OuronetInfoV4.ClientInfo} (patron:string id:string set-class:integer new-name:string)
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Renames NFT {} Set-Class {} to '{}'" [id set-class new-name]) (format "NFT {} Set-Class {} renamed to '{}'" [id set-class new-name]) (s::URCi_RenameSet id false))
        )
    )
    (defun INFO_DPSF|RenameSet:object{OuronetInfoV4.ClientInfo} (patron:string id:string set-class:integer new-name:string)
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Renames SFT {} Set-Class {} to '{}'" [id set-class new-name]) (format "SFT {} Set-Class {} renamed to '{}'" [id set-class new-name]) (s::URCi_RenameSet id true))
        )
    )
    (defun INFO_DPNF|ToggleSet:object{OuronetInfoV4.ClientInfo} (patron:string id:string set-class:integer toggle:bool)
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Toggles NFT {} Set-Class {}" [id set-class]) (format "NFT {} Set-Class {} toggled" [id set-class]) (s::URCi_ToggleSet id false))
        )
    )
    (defun INFO_DPSF|ToggleSet:object{OuronetInfoV4.ClientInfo} (patron:string id:string set-class:integer toggle:bool)
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Toggles SFT {} Set-Class {}" [id set-class]) (format "SFT {} Set-Class {} toggled" [id set-class]) (s::URCi_ToggleSet id true))
        )
    )
    (defun INFO_DPNF|EnableNonceFragmentation:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonce:integer fragmentation-ind:object{DpdcUdcV2.DPDC|NonceData})
        (let
            (
                (fr:module{DpdcFragmentsV4} DPDC-F)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Enables Fragmentation of NFT {} Nonce {}" [id nonce]) (format "Fragmentation enabled for NFT {} Nonce {}" [id nonce]) (fr::URCi_EnableNonceFragmentation id false))
        )
    )
    (defun INFO_DPSF|EnableNonceFragmentation:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonce:integer fragmentation-ind:object{DpdcUdcV2.DPDC|NonceData})
        (let
            (
                (fr:module{DpdcFragmentsV4} DPDC-F)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Enables Fragmentation of SFT {} Nonce {}" [id nonce]) (format "Fragmentation enabled for SFT {} Nonce {}" [id nonce]) (fr::URCi_EnableNonceFragmentation id true))
        )
    )
    (defun INFO_DPNF|EnableSetClassFragmentation:object{OuronetInfoV4.ClientInfo} (patron:string id:string set-class:integer fragmentation-ind:object{DpdcUdcV2.DPDC|NonceData})
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Enables Fragmentation of NFT {} Set-Class {}" [id set-class]) (format "Fragmentation enabled for NFT {} Set-Class {}" [id set-class]) (s::URCi_EnableSetClassFragmentation id false))
        )
    )
    (defun INFO_DPSF|EnableSetClassFragmentation:object{OuronetInfoV4.ClientInfo} (patron:string id:string set-class:integer fragmentation-ind:object{DpdcUdcV2.DPDC|NonceData})
        (let
            (
                (s:module{DpdcSetsV3} DPDC-S)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Enables Fragmentation of SFT {} Set-Class {}" [id set-class]) (format "Fragmentation enabled for SFT {} Set-Class {}" [id set-class]) (s::URCi_EnableSetClassFragmentation id true))
        )
    )
    (defun INFO_DPNF|MakeFragments:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string nonce:integer amount:integer)
        (let
            (
                (fr:module{DpdcFragmentsV4} DPDC-F)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Makes {} Fragments of NFT {} Nonce {}" [amount id nonce]) (format "{} Fragments made of NFT {} Nonce {}" [amount id nonce]) (fr::URCi_MakeFragments id false))
        )
    )
    (defun INFO_DPSF|MakeFragments:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string nonce:integer amount:integer)
        (let
            (
                (fr:module{DpdcFragmentsV4} DPDC-F)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Makes {} Fragments of SFT {} Nonce {}" [amount id nonce]) (format "{} Fragments made of SFT {} Nonce {}" [amount id nonce]) (fr::URCi_MakeFragments id true))
        )
    )
    (defun INFO_DPNF|MergeFragments:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string nonce:integer amount:integer)
        (let
            (
                (fr:module{DpdcFragmentsV4} DPDC-F)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Merges {} Fragments of NFT {} Nonce {}" [amount id nonce]) (format "{} Fragments merged of NFT {} Nonce {}" [amount id nonce]) (fr::URCi_MergeFragments id false))
        )
    )
    (defun INFO_DPSF|MergeFragments:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string nonce:integer amount:integer)
        (let
            (
                (fr:module{DpdcFragmentsV4} DPDC-F)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Merges {} Fragments of SFT {} Nonce {}" [amount id nonce]) (format "{} Fragments merged of SFT {} Nonce {}" [amount id nonce]) (fr::URCi_MergeFragments id true))
        )
    )
    (defun INFO_DPNF|Create:object{OuronetInfoV4.ClientInfo} (patron:string id:string input-nonce-data:[object{DpdcUdcV2.DPDC|NonceData}])
        (let
            (
                (c:module{DpdcCreateV4} DPDC-C)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Creates {} new Nonces for NFT {}" [(length input-nonce-data) id]) (format "{} new Nonces created for NFT {}" [(length input-nonce-data) id]) (c::URCi_CreateNewNonces id false (make-list (length input-nonce-data) 1)))
        )
    )
    (defun INFO_DPSF|Create:object{OuronetInfoV4.ClientInfo} (patron:string id:string amount:[integer] input-nonce-data:[object{DpdcUdcV2.DPDC|NonceData}])
        (let
            (
                (c:module{DpdcCreateV4} DPDC-C)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Creates {} new Nonces for SFT {}" [(length input-nonce-data) id]) (format "{} new Nonces created for SFT {}" [(length input-nonce-data) id]) (c::URCi_CreateNewNonces id true amount))
        )
    )
    (defun INFO_DPDC-I|Issue:object{OuronetInfoV4.ClientInfo} (patron:string owner-account:string collection-name:string son:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (i:module{DpdcIssueV4} DPDC-I)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a new {} Collection '{}' for {}" [(if son "SemiFungible" "NonFungible") collection-name (ref-I|OURONET::OI|UC_ShortAccount owner-account)])]
                [(format "{} Collection '{}' succesfully issued" [(if son "SemiFungible" "NonFungible") collection-name])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (i::URCi_IssueDigitalCollection son owner-account)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (i::URCi_IssueCollectionStoa son)) [])
        ))
    (defun INFO_DPNF|Issue:object{OuronetInfoV4.ClientInfo} (patron:string owner-account:string creator-account:string collection-name:string collection-ticker:string can-upgrade:bool can-change-owner:bool can-change-creator:bool can-add-special-role:bool can-transfer-nft-create-role:bool can-freeze:bool can-wipe:bool can-pause:bool) (INFO_DPDC-I|Issue patron owner-account collection-name false))
    (defun INFO_DPSF|Issue:object{OuronetInfoV4.ClientInfo} (patron:string owner-account:string creator-account:string collection-name:string collection-ticker:string can-upgrade:bool can-change-owner:bool can-change-creator:bool can-add-special-role:bool can-transfer-nft-create-role:bool can-freeze:bool can-wipe:bool can-pause:bool) (INFO_DPDC-I|Issue patron owner-account collection-name true))
    (defun INFO_DPNF|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        (let
            (
                (d:module{DpdcV4} DPDC)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Updates pending Branding of NFT {}" [entity-id]) (format "Pending Branding of NFT {} updated" [entity-id]) (d::URCi_UpdatePendingBranding entity-id false))
        )
    )
    (defun INFO_DPSF|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        (let
            (
                (d:module{DpdcV4} DPDC)
            )
            (INFO_DPDC-MNG|Simple patron (format "Operation: Updates pending Branding of SFT {}" [entity-id]) (format "Pending Branding of SFT {} updated" [entity-id]) (d::URCi_UpdatePendingBranding entity-id true))
        )
    )
    (defun INFO_DPDC|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer son:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (d:module{DpdcV4} DPDC)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrades Branding of {} {} for {} months" [(if son "SFT" "NFT") entity-id months])]
                [(format "Branding of {} {} upgraded for {} months" [(if son "SFT" "NFT") entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (d::URCi_UpgradeBranding months)) [])
        ))
    (defun INFO_DPNF|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer) (INFO_DPDC|UpgradeBranding patron entity-id months false))
    (defun INFO_DPSF|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer) (INFO_DPDC|UpgradeBranding patron entity-id months true))
    (defun INFO_DPSF|IssueCompany:object{OuronetInfoV4.ClientInfo} (patron:string creator-account:string collection-name:string collection-ticker:string royalty:decimal ignis-royalty:decimal ipfs-links:[string]) (INFO_EQUITY|IssueCompany patron creator-account collection-name))
    (defun INFO_DPSF|MorphEquity:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string input-nonce:integer input-amount:integer output-nonce:integer) (INFO_EQUITY|MorphEquity patron account id input-nonce input-amount output-nonce))
    (defun INFO_EQUITY|ShareMove:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string id:string millions:integer issuing:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-MNG:module{DpdcManagementV4} DPDC-MNG)
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (ref-EQUITY:module{EquityV7} EQUITY)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
                (leg:integer (at 1 (ref-EQUITY::UC_ShareSplit millions (ref-EQUITY::URC_PackageConstant id))))
                (supply-leg:object{IgnisCollectorV4.OutputCumulator}
                    (if issuing (ref-MNG::URCi_AddQuantity id) (ref-MNG::URCi_BurnSFT id)))
                (move-leg:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPDC-T::URCi_MultiTransferCumulator
                        [id] [true] (if issuing dpdc account) (if issuing account dpdc) [[1]] [[leg]]))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if issuing
                    (format "Operation: Issues {} million new shares of Company {} to {}" [millions id sa])
                    (format "Operation: Retires {} million shares of Company {}, {} of them from {}" [millions id leg sa]))]
                [(if issuing
                    (format "Succesfully issued {} million shares of Company {}; {} released to {}" [millions id leg sa])
                    (format "Succesfully retired {} million shares of Company {}" [millions id]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                        (ref-IGNIS::UDC_ConcatenateOutputCumulators [supply-leg move-leg] [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_DPSF|IssueShares:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string millions:integer)
        (INFO_EQUITY|ShareMove patron account id millions true))
    (defun INFO_DPSF|RetireShares:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string millions:integer)
        (INFO_EQUITY|ShareMove patron account id millions false))
    (defun INFO_DPSF|PauseCompany:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string toggle:bool)
        (let
            (
                (ref-MNG:module{DpdcManagementV4} DPDC-MNG)
            )
            (INFO_DPDC-MNG|Simple patron
                (if toggle
                    (format "Operation: HALTS all movement of Company {} shares -- transfers, and with them Make, Break and Convert" [id])
                    (format "Operation: Resumes trading in Company {} shares" [id]))
                (if toggle
                    (format "Company {} shares are now halted" [id])
                    (format "Company {} shares are trading again" [id]))
                (ref-MNG::URCi_TogglePause id true))
        ))
    (defun INFO_DPSF|SetCompanyBranding:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string)
        (let
            (
                (d:module{DpdcV4} DPDC)
            )
            (INFO_DPDC-MNG|Simple patron
                (format "Operation: Updates the public identity of Company {}" [id])
                (format "Branding of Company {} updated" [id])
                (d::URCi_UpdatePendingBranding id true))
        ))
    (defun INFO_DPSF|UpgradeCompanyBranding:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string months:integer)
        (INFO_DPDC|UpgradeBranding patron id months true))
    (defun INFO_DPSF|RotateCompanyCreator:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string id:string new-creator:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (so:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (sn:string (ref-I|OURONET::OI|UC_ShortAccount new-creator))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Hands Company {} from {} to {}. BOTH accounts must sign this transaction" [id so sn])]
                [(format "Company {} handed over to {}" [id sn])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_DEMIPAD|Deposit:object{OuronetInfoV4.ClientInfo} (patron:string donor:string asset-id:string amount-in-dollars:decimal type:integer direct-injection:bool max-cost:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (sd:string (ref-I|OURONET::OI|UC_ShortAccount donor))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Deposits {} $ worth against {} into the Launchpad from {}" [amount-in-dollars asset-id sd])]
                [(format "Succesfully deposited {} $ worth against {} into Demipad from {}" [amount-in-dollars asset-id sd])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DEMIPAD::URCi_Deposit donor asset-id amount-in-dollars type direct-injection)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_DEMIPAD|Withdraw:object{OuronetInfoV4.ClientInfo} (patron:string asset-id:string type:integer destination:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (lpad:string (ref-DEMIPAD::GOV|DEMIPAD|SC_NAME))
                (amount:decimal (ref-DEMIPAD::URv_Funds asset-id type))
                (working-id:string (if (= type 1) (ref-DALOS::UR_WrappedStoaID) (if (= type 2) (ref-DALOS::UR_SilverStoaID) (ref-DALOS::UR_OuroborosID))))
                (sd:string (ref-I|OURONET::OI|UC_ShortAccount destination))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Withdraws {} {} accumulated in the Launchpad to {}" [amount working-id sd])]
                [(format "Succesfully withdrawn {} {} from Demipad to {}" [amount working-id sd])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-TFT::URCi_Transfer working-id lpad destination amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_DEMIPAD|FuelTrueFungible:object{OuronetInfoV4.ClientInfo} (patron:string client:string asset-id:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (lpad:string (ref-DEMIPAD::GOV|DEMIPAD|SC_NAME))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount client))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Fuels {} {} (TrueFungible) to the Launchpad from {}" [amount asset-id sa])]
                [(format "Succesfully fueled {} {} to the Launchpad from {}" [amount asset-id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-TFT::URCi_Transfer asset-id client lpad amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_DEMIPAD|RetrieveTrueFungible:object{OuronetInfoV4.ClientInfo} (patron:string client:string asset-id:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (lpad:string (ref-DEMIPAD::GOV|DEMIPAD|SC_NAME))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount client))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Retrieves {} {} (TrueFungible) from the Launchpad to {}" [amount asset-id sa])]
                [(format "Succesfully retrieved {} {} from the Launchpad to {}" [amount asset-id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-TFT::URCi_Transfer asset-id lpad client amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_DEMIPAD|FuelOrtoFungible:object{OuronetInfoV4.ClientInfo} (patron:string client:string asset-id:string nonces:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount client))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Fuels {} Nonces {} (OrtoFungible) to the Launchpad from {}" [asset-id nonces sa])]
                [(format "Succesfully fueled {} Nonces {} to the Launchpad from {}" [asset-id nonces sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCumulator asset-id nonces false)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [nonces])
        ))
    (defun INFO_DEMIPAD|RetrieveOrtoFungible:object{OuronetInfoV4.ClientInfo} (patron:string client:string asset-id:string nonces:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount client))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Retrieves {} Nonces {} (OrtoFungible) from the Launchpad to {}" [asset-id nonces sa])]
                [(format "Succesfully retrieved {} Nonces {} from the Launchpad to {}" [asset-id nonces sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCumulator asset-id nonces false)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [nonces])
        ))
    (defun INFO_DEMIPAD|FuelSemiFungible:object{OuronetInfoV4.ClientInfo} (patron:string client:string asset-id:string nonces:[integer] amounts:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount client))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Fuels {} Nonces {} Amounts {} (SemiFungible) to the Launchpad from {}" [asset-id nonces amounts sa])]
                [(format "Succesfully fueled {} Nonces {} to the Launchpad from {}" [asset-id nonces sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DEMIPAD::URCi_TransmitSemiFungibles client asset-id nonces amounts true)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [amounts])
        ))
    (defun INFO_DEMIPAD|RetrieveSemiFungible:object{OuronetInfoV4.ClientInfo} (patron:string client:string asset-id:string nonces:[integer] amounts:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount client))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Retrieves {} Nonces {} Amounts {} (SemiFungible) from the Launchpad to {}" [asset-id nonces amounts sa])]
                [(format "Succesfully retrieved {} Nonces {} from the Launchpad to {}" [asset-id nonces sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DEMIPAD::URCi_TransmitSemiFungibles client asset-id nonces amounts false)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [amounts])
        ))
    (defun INFO_DEMIPAD|FuelNonFungible:object{OuronetInfoV4.ClientInfo} (patron:string client:string asset-id:string nonces:[integer] amounts:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount client))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Fuels {} Nonces {} (NonFungible) to the Launchpad from {}" [asset-id nonces sa])]
                [(format "Succesfully fueled {} Nonces {} to the Launchpad from {}" [asset-id nonces sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DEMIPAD::URCi_TransmitNonFungibles client asset-id nonces amounts true)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [nonces])
        ))
    (defun INFO_DEMIPAD|RetrieveNonFungible:object{OuronetInfoV4.ClientInfo} (patron:string client:string asset-id:string nonces:[integer] amounts:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount client))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Retrieves {} Nonces {} (NonFungible) from the Launchpad to {}" [asset-id nonces sa])]
                [(format "Succesfully retrieved {} Nonces {} from the Launchpad to {}" [asset-id nonces sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DEMIPAD::URCi_TransmitNonFungibles client asset-id nonces amounts false)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [nonces])
        ))
    (defun INFO_EQUITY|IssueCompany:object{OuronetInfoV4.ClientInfo} (patron:string creator-account:string collection-name:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC-I:module{DpdcIssueV4} DPDC-I)
                (ref-EQUITY:module{EquityV7} EQUITY)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount creator-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues the 8-element Shareholder (Equity) SFT Collection '{}' on Account {}" [collection-name sa])]
                [(format "Shareholder Collection '{}' issued succesfully on Account {}" [collection-name sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-EQUITY::URCi_IssueShareholderCollection)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron
                    (+ (ref-DPDC-I::URCi_IssueCollectionStoa true)
                       (ref-IGNIS::UC_StoaPrice "issue-shareholder"))) [])
        ))
    (defun INFO_EQUITY|MorphEquity:object{OuronetInfoV4.ClientInfo} (patron:string account:string id:string input-nonce:integer input-amount:integer output-nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-EQUITY:module{EquityV7} EQUITY)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Morphs {} shares of {} Nonce {} into Nonce {} on Account {}" [input-amount id input-nonce output-nonce sa])]
                [(format "Succesfully morphed {} {} Nonce {} shares into Nonce {} on {}" [input-amount id input-nonce output-nonce sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-EQUITY::URCi_MorphPackageShares account id input-nonce input-amount output-nonce)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
)


;; ===== 2_CITIZEN/4_BunniesMinter/02_KBunnies.pact ==================
;; KBunniesV1: already deployed and unchanged -- see LIVE_INTERFACES

(module KBN GOV
    (implements KBunniesV1)
    (defconst GOV|MD_KBN                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DPL_NFT_ADMIN)))
    (defcap GOV|DPL_NFT_ADMIN ()                        (enforce-guard GOV|MD_KBN))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst B                                         (CT_Bar))
    (defconst R                                         100.0)  
    (defconst IR-L                                      1600.0) 
    (defconst IR-C                                      20.0)   
    (defconst T true)
    (defconst F false)
    (defconst D-L "Golden Bunnies, the most precious Bunnies in the whole of Existance, makes the dreams come true for their Owners")
    (defconst D-C "Born on MultiversX, fled to Ouronet, ready for Unity, primed for Cryptoplasm, the Bunny Collection is here to make your dreams come true.")
    (defconst TYPE
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
            )
            (ref-DPDC-UDC::UDC_URI|Type T F F F F F F)
        )
    )
    (defconst ZD
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
            )
            (ref-DPDC-UDC::UDC_ZeroURI|Data)
        )
    )
    (defschema BunnyMetaData
        Rarity:string
        Background:string
        Clothes:string
        Ear:string
        Eyes:string
        Hats:string
        Mouth:string
    )
    (defcap SECURE ()
        true
    )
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
    (defun UDC_MetaData:object{BunnyMetaData} (a:[string])
        {"Rarity"       : (at 0 a)
        ,"Background"   : (at 1 a)
        ,"Clothes"      : (at 2 a)
        ,"Ear"          : (at 3 a)
        ,"Eyes"         : (at 4 a)
        ,"Hats"         : (at 5 a)
        ,"Mouth"        : (at 6 a)
        }
    )
    (defun UC_IpfsLink:string (starting-position:integer idx:integer small-or-big:bool)
        (let
            (
                (ipfs:string "https://ipfs.io/ipfs/QmYjHPWPxCeHGu9vgYUbzjmWo34A2z3CNuYmU6MEzgUSzP/")
                (type:string (if small-or-big "512x512" "FULL"))
                (folder:string "/06_DemiBunnies/")
                (number:integer (+ starting-position idx))
                (num-str:string (format "{}" [number]))
                (padded-num:string
                    (if (< number 1000)
                        (if (< number 100)
                            (if (< number 10)
                                (+ "000" num-str)
                                (+ "00" num-str)
                            )
                            (+ "0" num-str)
                        )
                        num-str
                    )
                )
                (jpg:string ".jpg")
            )
            (concat [ipfs type folder padded-num jpg])
        )
    )
    (defun A_Step01 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 1 70 mdm)
    )
    (defun A_Step02 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 71 70 mdm)
    )
    (defun A_Step03 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 141 70 mdm)
    )
    (defun A_Step04 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 211 70 mdm)
    )
    (defun A_Step05 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 281 70 mdm)
    )
    (defun A_Step06 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 351 70 mdm)
    )
    (defun A_Step07 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 421 70 mdm)
    )
    (defun A_Step08 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 491 70 mdm)
    )
    (defun A_Step09 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 561 70 mdm)
    )
    (defun A_Step10 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 631 70 mdm)
    )
    (defun A_Step11 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 701 70 mdm)
    )
    (defun A_Step12 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 771 70 mdm)
    )
    (defun A_Step13 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 841 70 mdm)
    )
    (defun A_Step14 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 911 70 mdm)
    )
    (defun A_Step15 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 981 70 mdm)
    )
    (defun A_Step16 (patron:string kbn-id:string mdm:[[string]])
        (C_Spawn patron kbn-id 1051 70 mdm)
    )
    (defun A_BunnyRGBSet (patron:string kbn-id:string)
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (ref-TS02-C2:module{TalosStageTwo_ClientTwoV4} TS02-C2)
                (native-royalty:decimal (* 0.9 R))
                (ignis-royalty:decimal (fold (*) 1.0 [0.9 3.0 IR-C]))
                (md:object{DpdcUdcV2.NonceMetaData} (ref-DPDC-UDC::UDC_NoMetaData))
                (set-image-small:string
                    "https://arweave.net/O8Qy9Lv4BqtYcZSfjsv6IbTU-arQN8fb0S10F9q2Tn0")
                (set-image-big:string
                    "https://arweave.net/C0PgEGQdK_PGtvnit2jZuVttup2GJtVmZ6MScvYL8Ac")
            )
            (ref-TS02-C2::DPNF|C_DefinePrimordialSet
                patron (ref-DPDC::UR_OwnerKonto kbn-id false) kbn-id
                "Bunny RGB Set"
                1.0
                [
                    (ref-DPDC-UDC::UDC_DPDC|AllowedNonceForSetPosition [26 56 81 110 132 138 148 197 231 242 293 315 318 404 416 490 529 656 676 680 688 693 711 725 799 808 812 823 867 887 926 927 950 965 970 998 1031 1034 1094 1108])
                    (ref-DPDC-UDC::UDC_DPDC|AllowedNonceForSetPosition [29 84 113 120 152 169 193 245 262 296 338 346 357 359 366 380 389 410 426 459 499 513 542 586 607 642 647 653 704 721 724 766 810 813 855 861 912 931 933 1008])
                    (ref-DPDC-UDC::UDC_DPDC|AllowedNonceForSetPosition [9 55 74 111 140 151 157 246 276 300 327 341 376 425 431 435 464 517 530 596 603 630 648 662 671 684 699 731 768 803 830 884 897 907 918 935 996 1014 1032 1096])
                ]
                (ref-DPDC-UDC::UDC_NonceData
                    native-royalty
                    ignis-royalty
                    "Bunny RGB Set"
                    "Red, Green and Blue eyed Bunnies in a Set. 9.0% (90% of Native Bunny Royalty) Royalty and 90% Ignis-Royalty relative to individual Elements"
                    md
                    (ref-DPDC-UDC::UDC_URI|Type true false false false false false false)
                    (ref-DPDC-UDC::UDC_URI|Data set-image-small B B B B B B)
                    (ref-DPDC-UDC::UDC_URI|Data set-image-big B B B B B B)
                    (ref-DPDC-UDC::UDC_ZeroURI|Data)
                )
            )
        )
    )
    (defun C_Spawn (patron:string kbn-id:string starting-position:integer number-of-positions:integer mdm:[[string]])
        (let ((ref-DPDC:module{DpdcV4} DPDC))
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                    (ref-TS02-C2:module{TalosStageTwo_ClientTwoV4} TS02-C2)
                    (l:integer (length mdm))
                    (legendary:[integer] [25 175 274 388 407 873 880 954 1033 1095])
                    (iz-legendary ())
                )
                (enforce (= l number-of-positions) "Invalid Number of Positions")
                (ref-TS02-C2::DPNF|C_Create
                    patron (ref-DPDC::UR_Verum5 kbn-id false) kbn-id
                    (fold
                        (lambda
                            (acc:[object{DpdcUdcV2.DPDC|NonceData}] idx:integer)
                            (let
                                (
                                    (element-number:integer (+ starting-position idx))
                                    (iz-legendary:bool (contains element-number legendary))
                                    (rarity:string (if iz-legendary "Legendary" "Common"))
                                    (ignis-royalty:decimal (if iz-legendary IR-L IR-C))
                                    (element-name:string (format "{} Bunny #{}" [rarity element-number]))
                                    (description:string (if iz-legendary D-L D-C))
                                )
                                (ref-U|LST::UC_AppL acc
                                    (ref-DPDC-UDC::UDC_NonceData
                                        R
                                        ignis-royalty
                                        element-name
                                        description
                                        (ref-DPDC-UDC::UDC_MetaData (UDC_MetaData (at idx mdm)))
                                        TYPE
                                        (ref-DPDC-UDC::UDC_URI|Data (UC_IpfsLink starting-position idx true) B B B B B B)
                                        (ref-DPDC-UDC::UDC_URI|Data (UC_IpfsLink starting-position idx false) B B B B B B)
                                        ZD
                                    )
                                )
                            )
                        )
                        []
                        (enumerate 0 (- (length mdm) 1))
                    )
                )
            )
        ))
)


