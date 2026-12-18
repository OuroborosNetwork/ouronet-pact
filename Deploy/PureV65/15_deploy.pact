;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 15 of 15
;; This is STEP 15 of 15 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-14 must have run first, including the init steps between deploys.
;; 4 source file(s), 370,101 gas measured in the REPL gas model, 271,724 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/Z_Reads/01_INFO-TWO.pact
;;   2_CITIZEN/4_BunniesMinter/02_KBunnies.pact
;;   2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact
;;   2_CITIZEN/Stage_Z/03_DSP+.pact
;;
;; TOTAL: 1 interface(s), 4 module(s), 11 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/Z_Reads/01_INFO-TWO.pact
;;      module     INFO-TWO
;;   -- 2_CITIZEN/4_BunniesMinter/02_KBunnies.pact
;;      interface  KBunniesV1
;;      module     KBN
;;   -- 2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact
;;      module     AQP-BOOT
;;   -- 2_CITIZEN/Stage_Z/03_DSP+.pact
;;      module     DSP
;;      table      P|T
;;      table      P|MT
;;      table      OuroEmission
;;      table      OuroEmission|Cursor
;;      table      IgnisDistribution
;;      table      IgnisDistribution|Cursor
;;      table      IgnisDistribution|Config
;;      table      VestaForge|Config
;;      table      VestaForge|Ledger
;;      table      VestaEmission
;;      table      VestaEmission|Cursor
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/Z_Reads/01_INFO-TWO.pact ===============
;; InfoTwoV4: already deployed and unchanged -- see LIVE_INTERFACES

(module INFO-TWO GOV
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
                (ref-DALOS:module{OuronetDalosV4} DALOS)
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
(interface KBunniesV1
    @doc "Interface for the KBunnies citizen minter. AUTHORED 2026-12-05 for one reason: `04_AQP-BOOT.pact` reached `A_BunnyRGBSet` with a DOT call, which pins KBN's compiled code into AQP-BOOT -- the exact edge that caused the 2026-10-02 incident, where KBN was upgraded at block 621,458 and AQP-BOOT's Step 1 ran fourteen blocks later still writing the OLD placeholder artwork. KBN survived only because it owns no tables; a dot edge whose callee touches its own tables ABORTS instead. Citizen modules are free to shape their own functions (owner ruling 2026-09-26), but a function another module CALLS must be declarable, so this exists to make that call expressible as `::`."
    (defun A_BunnyRGBSet (patron:string kbn-id:string))
)
(module KBN GOV
    (implements KBunniesV1)
    (defconst GOV|MD_KBN                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DPL_NFT_ADMIN)))
    (defcap GOV|DPL_NFT_ADMIN ()                        (enforce-guard GOV|MD_KBN))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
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


;; ===== 2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact ===================
;; AcquisitionPoolBootV4: already deployed and unchanged -- see LIVE_INTERFACES

(module AQP-BOOT GOV
    (implements AcquisitionPoolBootV4)
    (defconst GOV|MD_AQP-BOOT                           (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|AQP_BOOT_ADMIN)))
    (defcap GOV|AQP_BOOT_ADMIN ()                       (enforce-guard GOV|MD_AQP-BOOT))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst BOOT|SCORE_SILVER:string                  "SilverSnakePower")
    (defconst BOOT|SCORE_BRONZE:string                  "BronzeSnakePower")
    (defconst BOOT|SCORE_GOLDEN:string                  "GoldenSnakePower")
    (defconst BOOT|PRECISION:integer                    6)
    (defconst BOOT|MX_FROZEN:decimal                    2.998)
    (defconst BOOT|MX_SLEEPING:decimal                  1.999)
    (defconst BOOT|FVT_OURO_LP_FARM:string              "OuroLpFarm")
    (defconst BOOT|FVT_SUBSIDIARY_TREASURY:string       "SubsidiaryTreasury")
    (defconst BOOT|FVT_CODING_TREASURY:string           "CodingDivisionTreasury")
    (defconst BOOT|FVT_SNAKES_TREASURY:string           "SnakesTreasury")
    (defconst BOOT|FVT_SHARES_TREASURY:string           "CompanySharesTreasury")
    (defconst BOOT|FVT_BLOODSHED_TREASURY:string "BloodshedTreasury")
    (defconst BOOT|FVT_NOSFERATU_TREASURY:string        "NosferatuTreasury")
    (defconst BOOT|FVT_WONDERCOACH_TREASURY:string      "WonderCoachTreasury")
    (defconst BOOT|FVT_STOICISM_VAULT:string            "StoicismVault")
    (defconst BOOT|POOL_STOICISM:string                 "StoicismPool")
    (defconst BOOT|POOL_VESTA:string                    "VestaPool")
    (defconst BOOT|SCORE_UNIFIED_MINING:string          "UnifiedMiningIndex")
    (defconst BOOT|SCORE_VESTA_POWER:string             "VestaPower")
    (defconst BOOT|FVT_VESTA_MINER:string               "VestaMinerVault")
    (defconst BOOT|FVT_VESTA_MAKER:string               "VestaMakerVault")
    (defconst BOOT|POOL_UNITY:string                    "UnityPool")
    (defconst BOOT|SCORE_UNITY_POWER:string             "UnityPower")
    (defconst BOOT|FVT_UNITY_VAULT:string               "UnityVault")
    (defconst BOOT|POOL_SSTOA_LP:string                 "SStoaLpPool")
    (defconst BOOT|SCORE_SSTOA_LP:string                "SStoaLpPower")
    (defconst BOOT|FVT_SILVER_STOA_LP_FARM:string       "SilverStoaLpFarm")
    (defconst BOOT|FVT_CLASS_FARM:integer               0)
    (defconst BOOT|VESTA_SPLIT_UNITY_VAULT:decimal      0.06)
    (defconst BOOT|VESTA_SPLIT_VESTA_MAKER:decimal      0.13)
    (defconst BOOT|VESTA_SPLIT_STOICISM:decimal         0.20)
    (defconst BOOT|VESTA_SPLIT_OURO_LP:decimal          0.27)
    (defconst BOOT|FVT_CLASS_VAULT:integer              1)
    (defconst BOOT|FVT_CLASS_TREASURY:integer           2)
    (defconst BOOT|POOL_CLASS_TF:integer                1)
    (defconst BOOT|FVT_CUSTODIANS_VAULT:string          "CustodiansVault")
    (defconst BOOT|MODEL_CUSTODIANS_BRONZE:string       "CustodiansBronzeQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_SILVER:string       "CustodiansSilverQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_GOLDEN:string       "CustodiansGoldenQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_TRIPLET:string      "CustodiansQuintessenceTriplet")
    (defconst BOOT|CUSTODIANS_UNIT_SCORE:integer        20000)
    (defconst BOOT|CUSTODIANS_SPLIT_BRONZE:[integer]    [200 400 400])
    (defconst BOOT|CUSTODIANS_SPLIT_SILVER:[integer]    [400 300 300])
    (defconst BOOT|CUSTODIANS_SPLIT_GOLDEN:[integer]    [600 200 200])
    (defconst BOOT|CUSTODIANS_NONCES_BRONZE:[integer]   [1 -1])
    (defconst BOOT|CUSTODIANS_NONCES_SILVER:[integer]   [2 -2])
    (defconst BOOT|CUSTODIANS_NONCES_GOLDEN:[integer]   [3 -3 4])
    (defconst BOOT|CUSTODIANS_VALUE_BRONZE:[decimal]    [1000.0 1000.0])
    (defconst BOOT|CUSTODIANS_VALUE_SILVER:[decimal]    [10000.0 10000.0])
    (defconst BOOT|CUSTODIANS_VALUE_GOLDEN:[decimal]    [100000.0 100000.0 1000.0])
    (defconst BOOT|CUSTODIANS_OG_ANCHOR:string          "CustodiansOgFounder")
    (defconst BOOT|CUSTODIANS_OG_BOOST_CLASS:string     "CustodiansOgBoost")
    (defconst BOOT|CUSTODIANS_OG_PROMILE:decimal        50.0)
    (defconst BOOT|CUSTODIANS_OG_NONCE:integer          4)
    (defconst BOOT|CUSTODIANS_ANK_PRECISION:integer     3)
    (defconst BOOT|CUSTODIANS_PRECISION:integer         24)
    (defconst BOOT|REWARD_MODE_HETEROGENEOUS:string     "HETEROGENEOUS")
    (defconst BOOT|TREASURY_COMMON:string               "|")
    (defconst BOOT|SCORE_ENTITY_SCORE:integer           1)
    (defconst BOOT|SCORE_ENTITY_TRIPLET:integer         3)
    (defun UEV_BootStepState (step-name:string what:string actual:integer expected:integer)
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
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-P|AQP:module{OuronetPolicyV2} AQP-POOL)
                        (ref-P|RPS:module{OuronetPolicyV2} RPS)
                        (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                        (ref-P|VCT:module{OuronetPolicyV2} AQP-VCT)
                        (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                        (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                        (aqp-sc:string (ref-ANK::GOV|AQP|SC_NAME))
                    )
                    (ref-P|AQP::P|A_Define)
                    (ref-P|RPS::P|A_Define)   
                    (ref-P|FVT::P|A_Define)
                    (ref-P|VCT::P|A_Define)
                    (ref-TS01-C1::DALOS|C_RotateGovernor patron aqp-sc
                        (let
                            (
                                (ref-U|G:module{OuronetGuardsV2} U|G)
                            )
                            (ref-U|G::UEV_GuardOfAny
                                [
                                    (ref-AQP::GOV|AQP|GUARD)
                                    (ref-P|AQP::P|UR "FVT|RemoteAqpGov")
                                    (ref-P|AQP::P|UR "VCT|RemoteAqpGov")
                                ]
                            )
                        )
                    )
                    (format "AQP-BOOT Step 0 done. aqp-sc={}. TFT+DPOF IMC + gov wired. NEXT=Step1 or client txs." [aqp-sc])
                )
            )
        ))
    (defun C_Step1_CreateBunnySet:string
        (patron:string kbn-id:string)
        (let ((ref-KBN:module{KBunniesV1} KBN))
            (let ((ref-DPDC:module{DpdcV4} DPDC))
                (with-capability (GOV|AQP_BOOT_ADMIN)
                    (UEV_BootStepState "Step1" "set-classes-used on the collection"
                        (ref-DPDC::UR_SetClassesUsed kbn-id false) 0)
                    (ref-KBN::A_BunnyRGBSet patron kbn-id)
                    (format "AQP-BOOT Step 1 done. kbn-id={}. NEXT=Step2,Step3:kbn-id={}." [kbn-id kbn-id])
                )
            )
        ))
    (defun C_Step2_CreateSnakePowerAnchorClasses:string
        (patron:string kbn-id:string)
        (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (UEV_BootStepState "Step2" "anchors-active on the collection"
                    (ref-ANK::UR_AA|AnchorsActive kbn-id) 0)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                        (bronze-boost-class-id:string (ref-U|DALOS::UDC_Makeid "BronzeSnakePower"))
                        (silver-boost-class-id:string (ref-U|DALOS::UDC_Makeid "SilverSnakePower"))
                        (golden-boost-class-id:string (ref-U|DALOS::UDC_Makeid "GoldenSnakePower"))
                        (anchor-ouroboros-rain-id:string (ref-U|DALOS::UDC_Makeid "OuroborosRain"))
                        (anchor-auryn-rain-id:string (ref-U|DALOS::UDC_Makeid "AurynRain"))
                        (anchor-elite-auryn-rain-id:string (ref-U|DALOS::UDC_Makeid "EliteAurynRain"))
                        (anchor-legendary-snake-token-rain-id:string (ref-U|DALOS::UDC_Makeid "LegendarySnakeTokenRain"))
                        (kbn-owner:string (ref-ANK::URC_AnchorableAssetOwner kbn-id [false false]))
                    )
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "OuroborosRain" kbn-id true "BronzeSnakePower" 3 50.0 "Background" "Ouroboros Rain")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "AurynRain" kbn-id true "SilverSnakePower" 3 100.0 "Background" "Auryn Rain")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "EliteAurynRain" kbn-id true "GoldenSnakePower" 3 200.0 "Background" "Elite-Auryn Rain")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendarySnakeTokenRain" kbn-id false golden-boost-class-id 3 400.0 "Rarity" "Legendary")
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
        ))
    (defun C_Step3_CreateBoosterAnchorClasses:string
        (patron:string kbn-id:string)
        (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (UEV_BootStepState "Step3" "anchors-active on the collection"
                    (ref-ANK::UR_AA|AnchorsActive kbn-id) 4)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                        (unity-boost-class-id:string (ref-U|DALOS::UDC_Makeid "UnityBooster"))
                        (stoa-boost-class-id:string (ref-U|DALOS::UDC_Makeid "StoaBooster"))
                        (vesta-boost-class-id:string (ref-U|DALOS::UDC_Makeid "VestaBooster"))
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
                        (kbn-owner:string (ref-ANK::URC_AnchorableAssetOwner kbn-id [false false]))
                    )
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Elk0nite" kbn-id true "UnityBooster" 3 100.0 "Eyes" "Elk0nite Unity Glasses")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Osmiridium" kbn-id false unity-boost-class-id 3 300.0 "Eyes" "Osmiridium Unity Glasses")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Titanium" kbn-id false unity-boost-class-id 3 900.0 "Eyes" "Titaniumgold Unity Glasses")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendaryUnityBooster" kbn-id false unity-boost-class-id 3 1000.0 "Rarity" "Legendary")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "VegoldEyes" kbn-id true "StoaBooster" 3 1000.0 "Eyes" "vEGLD Focus")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendaryStoaBooster" kbn-id false stoa-boost-class-id 3 3500.0 "Rarity" "Legendary")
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
        ))
    (defun C_Step4_CreateCoreScores:string
        (patron:string owner-konto:string)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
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
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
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
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (enforce (= (length boost-class-ids) 3) "Step 6 expects boost-class-ids=[silver bronze golden].")
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                    (silver-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_SILVER))
                    (bronze-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_BRONZE))
                    (golden-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_GOLDEN))
                    (silver-boost-class-id:string (at 0 boost-class-ids))
                    (bronze-boost-class-id:string (at 1 boost-class-ids))
                    (golden-boost-class-id:string (at 2 boost-class-ids))
                )
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_SILVER BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto silver-id silver-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_BRONZE BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto bronze-id bronze-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostLink patron owner-konto bronze-id silver-id)
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_GOLDEN BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto golden-id golden-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostLink patron owner-konto golden-id silver-id)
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
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                    (enforce (= (length dh-asset-ids) 6) "Step 7 expects dh-asset-ids=[coding bloodshed company wondercoach nosferatu bunnies].")
                    (enforce (= (length dh-score-ids) 11) "Step 7 expects dh-score-ids=[coding sub-coding bloodshed sub-bloodshed company-share company-snakes sub-wondercoach sub-nosferatu sub-bunnies core-wondercoach core-nosferatu].")
                    (enforce (= (length ouro-triplet-score-ids) 3) "Step 7 expects ouro-triplet-score-ids=[silver bronze golden].")
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (asset-coding:string (at 0 dh-asset-ids))
                        (asset-coding-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 3 asset-coding))
                        (asset-bloodshed:string (at 1 dh-asset-ids))
                        (asset-bloodshed-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 4 asset-bloodshed))
                        (asset-company:string (at 2 dh-asset-ids))
                        (asset-company-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 3 asset-company))
                        (asset-wondercoach:string (at 3 dh-asset-ids))
                        (asset-wondercoach-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 3 asset-wondercoach))
                        (asset-nosferatu:string (at 4 dh-asset-ids))
                        (asset-nosferatu-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 4 asset-nosferatu))
                        (asset-bunnies:string (at 5 dh-asset-ids))
                        (asset-bunnies-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 4 asset-bunnies))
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
                        (score-coding:string (at 0 dh-score-ids))
                        (score-sub-coding:string (at 1 dh-score-ids))
                        (score-bloodshed:string (at 2 dh-score-ids))
                        (score-sub-bloodshed:string (at 3 dh-score-ids))
                        (score-company-share:string (at 4 dh-score-ids))
                        (score-company-snakes:string (at 5 dh-score-ids))
                        (score-sub-wondercoach:string (at 6 dh-score-ids))
                        (score-sub-nosferatu:string (at 7 dh-score-ids))
                        (score-core-wondercoach:string (at 9 dh-score-ids))
                        (score-core-nosferatu:string (at 10 dh-score-ids))
                        (score-sub-bunnies:string (at 8 dh-score-ids))
                        (score-silver:string (at 0 ouro-triplet-score-ids))
                        (score-bronze:string (at 1 ouro-triplet-score-ids))
                        (score-golden:string (at 2 ouro-triplet-score-ids))
                        (ouro-lp-asset-owner:string
                            (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 0 ouro-lp-asset-id))
                    )
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-coding-owner "DHCodingDivision" asset-coding 3)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-coding-owner pool-coding score-coding)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-coding-owner pool-coding score-sub-coding)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-bloodshed-owner "DHBloodshed" asset-bloodshed 4)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bloodshed-owner pool-bloodshed score-bloodshed)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bloodshed-owner pool-bloodshed score-sub-bloodshed)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-company-owner "DHCompany" asset-company 3)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-company-owner pool-company score-company-share)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-company-owner pool-company score-company-snakes)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-wondercoach-owner "DHWonderCoach" asset-wondercoach 3)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-wondercoach-owner pool-wondercoach score-sub-wondercoach)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-wondercoach-owner pool-wondercoach score-core-wondercoach)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-nosferatu-owner "DHNosferatu" asset-nosferatu 4)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-nosferatu-owner pool-nosferatu score-sub-nosferatu)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-nosferatu-owner pool-nosferatu score-core-nosferatu)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-bunnies-owner "DHBunnies" asset-bunnies 4)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bunnies-owner pool-bunnies score-sub-bunnies)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron ouro-lp-asset-owner "DHOuroLp" ouro-lp-asset-id 0)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-silver)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-bronze)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-golden)
                    (format "AQP-BOOT Step 7 done. pool-ids=[coding={} bloodshed={} company={} wondercoach={} nosferatu={} bunnies={} ouro-lp={}]. ouro-lp-asset-id={}. score-slots-wired=14. NEXT=Step8:C_Step8_IssueFvtEntities."
                        [
                            pool-coding pool-bloodshed pool-company pool-wondercoach pool-nosferatu pool-bunnies pool-ouro-lp
                            ouro-lp-asset-id
                        ]
                    )
                )
            )
        ))
    (defun C_Step7b_CreateStoicismPool:string
        (patron:string stoicism-dptf-id:string stoic-power-score-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                        (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_STOICISM))
                        (stake-asset-owner:string
                            (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset
                                BOOT|POOL_CLASS_TF stoicism-dptf-id))
                    )
                    (ref-TS02-C3::AQP-POOL|C_Issue
                        patron stake-asset-owner BOOT|POOL_STOICISM stoicism-dptf-id BOOT|POOL_CLASS_TF)
                    (ref-TS02-C3::AQP-POOL|C_AddScore
                        patron stake-asset-owner pool-id stoic-power-score-id)
                    (format "AQP-BOOT Step 7b done. pool={} asset={} score={}. NEXT=Step8b:C_IssueLateFvtEntities."
                        [pool-id stoicism-dptf-id stoic-power-score-id]
                    )
                )
            )
        ))
    (defun C_Step8_IssueFvtEntities:string
        (patron:string owner-konto:string lp-denominator:string)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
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
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                    )
                    (enforce (= (length subsidiary-score-ids) 5) "Step 9 expects subsidiary-score-ids×5.")
                    (map
                        (lambda (score-id:string)
                            (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto sub-treasury-id) sub-treasury-id BOOT|SCORE_ENTITY_SCORE score-id)
                        )
                        subsidiary-score-ids
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto coding-treasury-id) coding-treasury-id BOOT|SCORE_ENTITY_SCORE coding-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto snakes-treasury-id) snakes-treasury-id BOOT|SCORE_ENTITY_SCORE snakes-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto shares-treasury-id) shares-treasury-id BOOT|SCORE_ENTITY_SCORE shares-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id BOOT|SCORE_ENTITY_SCORE bloodshed-score-id)
                    (format "AQP-BOOT Step 9 done. score-entities=[sub=5 coding=1 snakes=1 shares=1]. fvt-ids=[sub-treasury={} coding-treasury={} snakes-treasury={} shares-treasury={}]. NEXT=Step10:C_IssueMultipletFamily."
                        [
                            sub-treasury-id coding-treasury-id snakes-treasury-id shares-treasury-id
                        ]
                    )
                )
            )
        ))
    (defun C_Step9b_AddLateFvtScoreEntities:string
        (patron:string nosferatu-treasury-id:string wondercoach-treasury-id:string stoicism-vault-id:string core-nosferatu-score-id:string core-wondercoach-score-id:string stoic-power-score-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                        (ref-FVT::UR_FVT|OwnerKonto nosferatu-treasury-id)
                        nosferatu-treasury-id BOOT|SCORE_ENTITY_SCORE core-nosferatu-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                        (ref-FVT::UR_FVT|OwnerKonto wondercoach-treasury-id)
                        wondercoach-treasury-id BOOT|SCORE_ENTITY_SCORE core-wondercoach-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                        (ref-FVT::UR_FVT|OwnerKonto stoicism-vault-id)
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
        ))
    (defun C_Step10_IssueMultipletFamily:string
        (patron:string ouro-id:string auryn-id:string elite-auryn-id:string ats-0-1-id:string ats-1-2-id:string)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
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
                            (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto farm-id) farm-id BOOT|SCORE_ENTITY_TRIPLET triplet-id)
                            (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto farm-id) farm-id [ouro-id] false multiplet-family-id false)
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
        ))
    (defun C_Step12_AddFvtRewardLinks:string
        (patron:string sub-treasury-id:string coding-treasury-id:string snakes-treasury-id:string shares-treasury-id:string bloodshed-treasury-id:string reward-auryn-id:string reward-ouroboros-id:string reward-wstoa-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                        (ref-U|CT:module{OuronetConstantsV2} U|CT)
                        (bar:string (ref-U|CT::CT_BAR))
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto sub-treasury-id) sub-treasury-id [reward-auryn-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto coding-treasury-id) coding-treasury-id [reward-wstoa-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto snakes-treasury-id) snakes-treasury-id [reward-auryn-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto shares-treasury-id) shares-treasury-id [reward-ouroboros-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id [reward-auryn-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id [reward-wstoa-id] false bar false)
                    (format "AQP-BOOT Step 12 done. reward-links=[{}<-auryn {}<-wstoa {}<-auryn {}<-ouroboros {}<-auryn+wstoa]. rewards=[auryn={} wstoa={} ouroboros={}]. Bootstrap complete — ready for inject/stake/collect."
                        [
                            sub-treasury-id coding-treasury-id snakes-treasury-id shares-treasury-id
                            bloodshed-treasury-id
                            reward-auryn-id reward-wstoa-id reward-ouroboros-id
                        ]
                    )
                )
            )
        ))
    (defun C_Step12b_AddLateFvtRewardLinks:string
        (patron:string nosferatu-treasury-id:string wondercoach-treasury-id:string stoicism-vault-id:string nosferatu-reward-id:string wondercoach-reward-id:string stoicism-reward-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                        (ref-U|CT:module{OuronetConstantsV2} U|CT)
                        (bar:string (ref-U|CT::CT_BAR))
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto nosferatu-treasury-id)
                        nosferatu-treasury-id [nosferatu-reward-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto wondercoach-treasury-id)
                        wondercoach-treasury-id [wondercoach-reward-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto stoicism-vault-id)
                        stoicism-vault-id [stoicism-reward-id] false bar false)
                    (format "AQP-BOOT Step 12b done. reward-links=[{}<-{} {}<-{} {}<-{}]. The three late entities are now stakeable. NEXT=Step13:C_Step13_CreateCustodiansVault."
                        [
                            nosferatu-treasury-id nosferatu-reward-id
                            wondercoach-treasury-id wondercoach-reward-id
                            stoicism-vault-id stoicism-reward-id
                        ]
                    )
                )
            )
        ))
    (defun C_Step13_CreateCustodiansVault:string
        (patron:string owner-konto:string custodians-dpsf-id:string ouro-id:string multiplet-family-id:string)
        (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK) (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                        (fvt-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_CUSTODIANS_VAULT))
                        (bronze-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_BRONZE))
                        (silver-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_SILVER))
                        (golden-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_GOLDEN))
                        (triplet-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_TRIPLET))
                        (og-boost-class-id:string (ref-U|DALOS::UDC_Makeid BOOT|CUSTODIANS_OG_BOOST_CLASS))
                        (custodians-dpsf-owner:string
                            (ref-ANK::URC_AnchorableAssetOwner custodians-dpsf-id [false true]))
                    )
                    (ref-TS02-C3::AQP-ANK|C_IssueSemiFungibleAnchor patron custodians-dpsf-owner BOOT|CUSTODIANS_OG_ANCHOR
                        custodians-dpsf-id true BOOT|CUSTODIANS_OG_BOOST_CLASS
                        BOOT|CUSTODIANS_ANK_PRECISION BOOT|CUSTODIANS_OG_PROMILE BOOT|CUSTODIANS_OG_NONCE)
                    (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_BRONZE
                        3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                        BOOT|CUSTODIANS_NONCES_BRONZE BOOT|CUSTODIANS_VALUE_BRONZE og-boost-class-id)
                    (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_SILVER
                        3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                        BOOT|CUSTODIANS_NONCES_SILVER BOOT|CUSTODIANS_VALUE_SILVER og-boost-class-id)
                    (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_GOLDEN
                        3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                        BOOT|CUSTODIANS_NONCES_GOLDEN BOOT|CUSTODIANS_VALUE_GOLDEN og-boost-class-id)
                    (ref-TS02-C3::AQP-SCR|C_CombineTripletScoreModel patron patron BOOT|MODEL_CUSTODIANS_TRIPLET
                        bronze-model-id silver-model-id golden-model-id)
                    (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_CUSTODIANS_VAULT 0 ouro-id)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id [ouro-id] false multiplet-family-id false)
                    (ref-TS02-C3::AQP-FVT|C_SetQualitySplit patron (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id ouro-id
                        BOOT|REWARD_MODE_HETEROGENEOUS
                        BOOT|CUSTODIANS_SPLIT_BRONZE BOOT|CUSTODIANS_SPLIT_SILVER BOOT|CUSTODIANS_SPLIT_GOLDEN)
                    (ref-TS02-C3::AQP-DSA|C_DefineDelegationVault patron patron fvt-id triplet-model-id
                        BOOT|CUSTODIANS_UNIT_SCORE multiplet-family-id)
                    (format "AQP-BOOT Step 13 done. fvt={} triplet-model={} models=[bronze={} silver={} golden={}] og-boost-class={} (+5%% on nonce 4) unit-score={} (agency gate {}). Each agency now brings its OWN stamped pool -- Step 14 issues it. NEXT=Step13a:C_Step13a_ConfigureDsaOracleGlobals -- RUN IT WITH external-oracle-on=false BEFORE any agency opens, or every agency captures ZERO: the switch DEFAULTS TO TRUE and TRUE with no oracle write means an effective capture of 0."
                        [
                            fvt-id triplet-model-id
                            bronze-model-id silver-model-id golden-model-id
                            (ref-U|DALOS::UDC_Makeid BOOT|CUSTODIANS_OG_BOOST_CLASS)
                            BOOT|CUSTODIANS_UNIT_SCORE (/ (dec BOOT|CUSTODIANS_UNIT_SCORE) 2.0)
                        ]
                    )
                )
            )
        ))
    (defun C_Step13a_ConfigureDsaOracleGlobals:string
        (patron:string executor:string external-oracle-on:bool oracle-validity-seconds:integer)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                )
                (ref-TS02-C3::AQP-DSA|A_ToggleExternalOracle patron executor external-oracle-on)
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
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                )
                (ref-TS02-C3::AQP-DSA|C_SetOracleAuth patron executor fvt-id oracle-guard)
                (format "AQP-BOOT Step 13b done. Oracle authority registered on vault {} and the oracle-on expiry is ARMED. Capture now requires a write fresher than the global validity window. NEXT=Step14:CC_Step14_OpenCustodiansAgency (per operator), then Step14b per agency."
                    [fvt-id]
                )
            )
        )
    )
    (defun CC_Step14_OpenCustodiansAgency:string
        (patron:string agency-name:string fvt-id:string stake-nonces:[integer]
         fee-per-mille:integer)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let*
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ref-DPDC:module{DpdcV4} DPDC)
                    (collectable-id:string
                        (ref-SCR::URC_ModelCollectableId (ref-DSA::UR_DSA-TMP|ModelId fvt-id)))
                )
                (format "AQP-BOOT Step 14 done (V60: via CC_IssueAgency, one stamped pool per agency). {} NEXT=Step15:C_Step15_CreateVestaPoolAndScores while oracling is OFF -- Step14b (the oracle write) only matters once Step13b has armed it. Repeat THIS step per operator first."
                    [ (ref-TS02-C3::AQP-DSA|CC_IssueAgency patron patron fvt-id agency-name
                          fee-per-mille stake-nonces
                          (ref-DPDC::UR_AccountNoncesSupplies patron collectable-id true stake-nonces)) ]
                )
            )
        )
    )
    (defun C_Step14b_WriteCustodiansOracle:string
        (patron:string fvt-id:string triplet-id:string nodes:integer uptime:integer)
        (let
            (
                (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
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
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                        (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_VESTA))
                        (umi-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_UNIFIED_MINING))
                        (vp-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_VESTA_POWER))
                        (stake-asset-owner:string
                            (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset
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
        ))
    (defun C_Step16_CreateVestaVaults:string
        (patron:string owner-konto:string unified-mining-score-id:string vesta-power-score-id:string vesta-id:string wstoa-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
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
                            (ref-FVT::UR_FVT|OwnerKonto miner-id)
                            miner-id BOOT|SCORE_ENTITY_SCORE unified-mining-score-id)
                        (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                            (ref-FVT::UR_FVT|OwnerKonto maker-id)
                            maker-id BOOT|SCORE_ENTITY_SCORE vesta-power-score-id)
                        (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                            (ref-FVT::UR_FVT|OwnerKonto miner-id) miner-id [wstoa-id] false bar false)
                        (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                            (ref-FVT::UR_FVT|OwnerKonto maker-id) maker-id [vesta-id] false bar false)
                        (format "AQP-BOOT Step 16 done. vesta-miner={} (score {}, lane wstoa={}, plus the VIRTUAL native-Unity lane via the UVV) vesta-maker={} (score {}, lane vesta={} -- the 13%% share). NEXT=Step17:C_CreateUnityVault."
                            [miner-id unified-mining-score-id wstoa-id
                             maker-id vesta-power-score-id vesta-id]
                        )
                    )
                )
            )
        ))
    (defun C_Step17_CreateUnityVault:string
        (patron:string owner-konto:string unity-dptf-id:string unity-boost-class-id:string vesta-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT))
                (with-capability (GOV|AQP_BOOT_ADMIN)
                    (let
                        (
                            (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                            (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                            (ref-U|CT:module{OuronetConstantsV2} U|CT)
                            (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_UNITY))
                            (score-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_UNITY_POWER))
                            (fvt-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_UNITY_VAULT))
                            (stake-asset-owner:string
                                (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset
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
                                (ref-FVT::UR_FVT|OwnerKonto fvt-id)
                                fvt-id BOOT|SCORE_ENTITY_SCORE score-id)
                            (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                                (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id [vesta-id] false bar false)
                            (format "AQP-BOOT Step 17 done. vault={} pool={} asset={} score={} (UnityBooster {}) lane vesta={} -- the 6%% share. NEXT=Step18:C_CreateSilverStoaLpFarm."
                                [fvt-id pool-id unity-dptf-id score-id unity-boost-class-id vesta-id]
                            )
                        )
                    )
                )
            )
        ))
    (defun C_Step18_CreateSilverStoaLpFarm:string
        (patron:string owner-konto:string sstoa-lp-id:string lp-denominator-id:string stoa-boost-class-id:string vesta-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT))
                (with-capability (GOV|AQP_BOOT_ADMIN)
                    (let
                        (
                            (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                            (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                            (ref-U|CT:module{OuronetConstantsV2} U|CT)
                            (fvt-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_SILVER_STOA_LP_FARM))
                            (pool:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_SSTOA_LP))
                            (score:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_SSTOA_LP))
                        )
                        (let
                            (
                                (bar:string (ref-U|CT::CT_BAR))
                                (pool-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset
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
                                (ref-FVT::UR_FVT|OwnerKonto fvt-id)
                                fvt-id BOOT|SCORE_ENTITY_SCORE score)
                            (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                                (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id [vesta-id] false bar false)
                            (format "AQP-BOOT Step 18 done. farm={} (lane vesta={} -- the 34%% share) pool={} score={} lp={} denominated in {}, boosted by StoaBooster {}. The LP is the SSTOA-OURO-WSTOA triple pair LP -- the SAME token the OuroLpFarm takes, in a SEPARATE pool, so staking it is a CHOICE of farm. NEXT=Step19:C_AddLegacyVestaLanes."
                                [fvt-id vesta-id pool score sstoa-lp-id lp-denominator-id
                                 stoa-boost-class-id]
                            )
                        )
                    )
                )
            )
        ))
    (defun C_Step19_AddLegacyVestaLanes:string
        (patron:string ouro-lp-farm-id:string stoicism-vault-id:string vesta-id:string unity-dptf-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                        (ref-U|CT:module{OuronetConstantsV2} U|CT)
                        (bar:string (ref-U|CT::CT_BAR))
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto ouro-lp-farm-id)
                        ouro-lp-farm-id [vesta-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto stoicism-vault-id)
                        stoicism-vault-id [vesta-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto stoicism-vault-id)
                        stoicism-vault-id [unity-dptf-id] false bar false)
                    (format "AQP-BOOT Step 19 done. vesta={} lanes on [ouro-lp-farm={} (27%%) stoicism-vault={} (20%%)], plus a unity={} lane on the stoicism vault. NEXT=Step20:CC_SplitVestaEmission."
                        [vesta-id ouro-lp-farm-id stoicism-vault-id unity-dptf-id]
                    )
                )
            )
        ))
    (defun CC_Step20_SplitVestaEmission:string
        (patron:string executor:string unity-vault-id:string vesta-maker-id:string stoicism-vault-id:string ouro-lp-farm-id:string silver-lp-farm-id:string vesta-id:string amount:decimal)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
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
        (let ((ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3))
            (ref-TS02-C3::AQP-FVT|C_IssueGenericEarningVault
                patron owner-konto vault-name stake-dptf-id reward-dptf-id)
        ))
)


;; ===== 2_CITIZEN/Stage_Z/03_DSP+.pact ==============================
;; DispenserV11: already deployed and unchanged -- see LIVE_INTERFACES

(module DSP GOV
    (implements OuronetPolicyV2)
    (implements DispenserV11)
    (defconst GOV|MD_DSP                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defconst GOV|SC_DSP                                (keyset-ref-guard DSP|SC_KEY))
    (defcap GOV ()                                      (compose-capability (GOV|DSP_ADMIN)))
    (defcap GOV|DSP_ADMIN ()
        (enforce-one
            "DSP Dispencer Admin not satisfed"
            [
                (enforce-guard GOV|MD_DSP)
                (enforce-guard GOV|SC_DSP)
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
    (defun GOV|DSPKey ()                                (+ (CT_Namespace) ".dh_sc_dispenser-keyset"))
    (defun GOV|CSTKey ()                                (+ (CT_Namespace) ".dh_sc_custodians-keyset"))
    (defun GOV|DSP1|SC_NAME ()                          (at 0 ["Ѻ.hÜ5ĞÊÜεŞΓõè1Ă₳äàÄìãÓЦφLÕзЯŮμĞ₿мK6àŘуVćχδдзηφыβэÎχUHRêγBğΛ∇VŒižďЬШ£îOÜøE4ÖFSõЩЩAłκè1ččΨΦŻЖэч6Iчη₱ØćнúŒψУćÀyпãЗцÚäδÏÍtςřïçγț6γÎęôigFzÝûηы₿ÏЬüБэΞčмŃт₳ŘчjζsŠȚHъĘïЦ0"]))
    (defun GOV|CST1|SC_NAME ()                          (at 0 ["Ѻ.Щę7ãŽÓλ4ěПîЭđЮЫAďбQOχnиИДχѺNŽł6ПžιéИąĞuπЙůÞ1ęrПΔżæÍžăζàïαŮŘDzΘ€ЦBGÝŁЭЭςșúÜđŻõËŻκΩÎzŁÇÉΠмłÔÝÖθσ7₱в£μŻzéΘÚĂИüyćťξюWc2И7кςαTnÿЩE3MVTÀεPβafÖôoъBσÂбýжõÞ7ßzŁŞε0âłXâÃЛ"]))
    (defun GOV|DSP2|SC_NAME ()                          (+ "Σ" (drop 1 (GOV|DSP1|SC_NAME))))
    (defun GOV|CST2|SC_NAME ()                          (+ "Σ" (drop 1 (GOV|CST1|SC_NAME))))
    (defun GOV|DSP|PBL ()                               (at 0 ["9G.o0n0iHmGhkch5aEqr0wcpEKpuqgGt5uvFapDLb94GwCbJvBga5H4xrFAx41CbMMH0M7AHmqFnrafceFmaHBfjsH51ggCxJmu5DMpK4jGg0rpogpD26r4yiykAIkaqDz61sHGewpxl1tly780ahKxbEB7uD8FlvA1nGppsttz3AhIhbxlhJ3BpI3Hehf5tCM6bfqF9o6ryb3bErqJwEDJmMGFC9HEeDiLKAtMgqaajzK2b0yg2sE0lJMp2K8I6sjfwnyhyL5vnycpMpeCgagdlnbMMMaA9trHLx4FxLym6KqCFAxCFwFHohfbcolG3u5wGo06M1fMBKpC64Mgm4584tH93Hpmop4tLpD7157GLo7mejJk8ryrA229K07D2hbhtanzCgdtjziBs9yqvHLq78EFEsD1fpEeD0pMhJeLEMEsqu8zf816cLErk4aDC22GnsC9774C59iaLFKkzKzh11xnAEalcpGcLf7aecGBHu5IABIGq8sEFa9Ahi5inermzrys3HcLpz2degMmAEy8hKsI83zvaCta8Ksimgn3qmv4r4jocMsIAwDeEfzE"]))
    (defun GOV|CST|PBL ()                               (at 0 ["9H.abeq3vvcwJp9gl2Kdt5xb7djJwdB35bCgkIaF3r0k38kBF6La1M6ci0ma2e5exMehsmwe1x3d6EpsIjxv95hAvc3uJweirnitcAAryxn9HaHJ1f0ya36BDfsrfaIBL4moIF3B8glb5pDBhta7pyxigEdt13ccEIKtCdyC6krMhB5iyqfEyB70zf5tjqn2xpDDzg9nA7auzzjxxtwLH80Lmdp4wAEcnqprGishhMLLefMnzDv9dFyM0n31fAcziHogCIM4kktFgydhHah7hmJurs3xCrGrs5qAEtjid0zioLHM58l8wogL2j0L9LIH21wI4lD1BlKq4445nos849CEzcm3DC9t67IH1r63pkgc9xFEGr8K6H3CCfg9aqDcApxaDuEomaKjEj6ft71gtEwbEJJmrAzfDolHrFfubcertjF2rE2wMywhv7HqIoHMCKEznMFCy2C6eyGyh1mIMeKJDDhwqIDIA5a2wvtt0HedKxmgDldafrrGdn5yDGHMexLFCrGv9aG50G82zIlE5z7cksfplf5taeiz8vlydDKmLaCcMgA7ne77hsbGHuu"]))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DSP|CALLER ()
        true
    )
    (defcap P|DRG ()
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
        (with-capability (GOV|DSP_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|DSP_ADMIN)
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
        (with-capability (GOV|DSP_ADMIN)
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
        (with-capability (GOV|DSP_ADMIN)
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
                (mg:guard (create-capability-guard (P|DSP|CALLER)))
            )
            (ref-P|DALOS::P|A_Add
                "DSP|RemoteDalosGov"
                (create-capability-guard (P|DRG))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
        )
    )
    (defconst DSP|SC_STOA-NAME                          "k:78567097b68c98bf0c86a1938e60111a3bfc0ccadb858cc7f3630bc9da9dad99")
    (defconst CST|SC_STOA-NAME                          "k:309a1052856018a954d9692560934a3b8bb6fd0f283ab6eee5fc192b61c119a7")
    (defconst DSP|SC_KEY                                (GOV|DSPKey))
    (defconst DSP1|SC_NAME                              (GOV|DSP1|SC_NAME))
    (defconst DSP2|SC_NAME                              (GOV|DSP2|SC_NAME))
    (defconst DSP|PBL                                   (GOV|DSP|PBL))
    (defconst CST|SC_KEY                                (GOV|CSTKey))
    (defconst CST1|SC_NAME                              (GOV|CST1|SC_NAME))
    (defconst CST2|SC_NAME                              (GOV|CST2|SC_NAME))
    (defconst CST|PBL                                   (GOV|CST|PBL))
    (defconst GASLESS-PATRON                            (URC_Gassless))
    (defcap DSP|GOV ()
        true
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
    (defun URC_Gassless ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|DALOS|SC_NAME)
        )
    )
    (defschema EmissionLeg|Schema
        kind:string                 
        rt-id:string                
        amount:decimal              
        target:string               
        executed:bool)              
    (defschema OuroEmission|Schema
        day:integer                 
        block-height:integer        
        ceiling:decimal             
        supply-before:decimal       
        amount:decimal              
        on-time:bool                
        legs:[object{EmissionLeg|Schema}])  
    (defschema OuroEmission|CursorSchema
        last-minted-day:integer
        last-settled-day:integer)
    (deftable OuroEmission:{OuroEmission|Schema})
    (deftable OuroEmission|Cursor:{OuroEmission|CursorSchema})
    (defconst DSP-S2|SC_NAME                            (GOV|DSP-S2|SC_NAME))
    (defconst S2-BUCKET|SC_NAME                         DSP-S2|SC_NAME)
    (defconst OURO|EMISSION-GENESIS-BLOCK:integer 800000)
    (defconst OURO|EMISSION-BLOCKS-PER-DAY:integer 2880)
    (defconst OURO|EMISSION-CEILING-PER-BLOCK:decimal 0.1)
    (defconst OURO|MAX-SUPPLY:decimal 10000000.0)
    (defconst OURO|EMISSION-SPEED:decimal 10000.0)
    (defconst OURO|STAGE-TWO-SPEED:decimal 10000.0)
    (defconst DH|FVT-CUSTODIANS-VAULT:string      "CustodiansVault-ps_bB-76OYCJ")
    (defconst DH|FVT-SNAKES-TREASURY:string       "SnakesTreasury-x_P-KU2bWWt9")
    (defconst DH|FVT-COMPANYSHARES-TREASURY:string "CompanySharesTreasury-x_P-KU2bWWt9")
    (defconst DH|FVT-OURO-LP-FARM:string          "OuroLpFarm-x_P-KU2bWWt9")
    (defconst DH|FVT-SUBSIDIARY-TREASURY:string   "SubsidiaryTreasury-x_P-KU2bWWt9")
    (defconst EMISSION-LEG|CUSTODIANS:integer 1)
    (defconst EMISSION-LEG|SNAKES:integer 2)
    (defconst EMISSION-LEG|COMPANYSHARES:integer 3)
    (defconst EMISSION-LEG|FARM:integer 4)
    (defconst EMISSION-LEG|SUBSIDIARY:integer 5)
    (defconst EMISSION-LEG|TREASURY:integer 6)
    (defconst EMISSION-LEG|AUTOSTAKE:integer 7)
    (defconst EMISSION-LEG|COUNT:integer 7)
    (defcap DSP|S2-GOV ()
        true
    )
    (defcap DSP|OURO-EMISSION
        (day:integer block-height:integer supply-ceiling:decimal
         supply-before:decimal amount:decimal on-time:bool)
        @event
        true
    )
    (defcap DSP|STAGE-TWO-SETTLE (day:integer leg:integer)
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (compose-capability (DSP|S2-GOV))
    )
    (defcap DSP|STAGE-TWO-FLOW ()
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (compose-capability (DSP|S2-GOV))
    )
    (defcap DSP|STAGE-TWO-MINT ()
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (compose-capability (DSP|S2-GOV))
    )
    (defun GOV|DSP-S2|SC_NAME ()                        (at 0 ["Σ.i₿čУÕнЩťÛБoÛțmbюØДбgΣÞvhÉDτĞШU€ΛρÉycÇŒιЫWвфÓìÙõЙȚcąÅγXμSЛdăœρΣЫœąЛз4ěìvŹ₱OßeЛåγЬÿ5цůăÑœдżÛöÃŁτTĆĚŤйO9лцìŒUμvŤxBãĘΠÒÁõЪЖÌțȚeв¢jþψHtΣŹõÒqúΠğďßżpш2t3Şëχμι3DciüÏγλM"]))
    (defun GOV|DSP-S2|PBL ()                            (at 0 ["9G.Gj8lvMrcDLeieLBirwoqbGtgMlfxrC2840e62L93EfEyDuu8EsqxbMor9ofbK3B8Myv5Kgu3x4HhnukLFdHz8t4B604CEGayHseybKkvixzgvmk3LMpx5gM1yjxliprnnKfk7eyrzn5lrcHBwLvtcd7iM9sj2L85f6va68gns6hd3F5qzeABiKFiJ6vtpDxhGAeLwAov11BgMlbE9uHLv5eife0cathf0zhM25lmlbt6HpGL1wLgCIw035n9Bv7cocz5yF0Ent5os2v8fkJf7hsil7Lnon7FBvq6C9xu0fF641xDBMMC227AgdhLhDHB35t6dibw5tgmHdEiqhweiIlGj3eqMG3vrDBkin2oxDBLrcLjaiGdpLoLB7g5gHt0D2CJDIjzxn93hbF31sbux5B6Iin2K6CJgeo4cyu4a96xEpbE3yGG9mva7r48q4xtu652gm7EunHx58D2pI49b4KiEatxm0cdq1f5xpmqJt1IayBoiBAgwJcIrJC02yCzF1LxguMxcuwuo7i3gd3iHEuslC0gyGvxKCdm5L6pF9F04vhd05AJb3glLzk"]))
    (defun UC_OuroCeiling:decimal (block-height:integer)
        (if (< block-height OURO|EMISSION-GENESIS-BLOCK)
            OURO|MAX-SUPPLY
            (+ OURO|MAX-SUPPLY
               (* OURO|EMISSION-CEILING-PER-BLOCK
                  (dec (- block-height OURO|EMISSION-GENESIS-BLOCK))))
        )
    )
    (defun UC_EmissionDay:integer (block-height:integer)
        (if (< block-height OURO|EMISSION-GENESIS-BLOCK)
            0
            (+ 1 (/ (- block-height OURO|EMISSION-GENESIS-BLOCK) OURO|EMISSION-BLOCKS-PER-DAY))
        )
    )
    (defun UC_EmissionDayFirstBlock:integer (day:integer)
        (+ OURO|EMISSION-GENESIS-BLOCK (* (- day 1) OURO|EMISSION-BLOCKS-PER-DAY))
    )
    (defun UCv_EmissionLegIndex:integer (leg:integer)
        (enforce (and (>= leg 1) (<= leg EMISSION-LEG|COUNT))
            (format "Emission leg must be 1..{}, got {}" [EMISSION-LEG|COUNT leg]))
        (- leg 1)
    )
    (defun UC_DailyOuroEmission:decimal (supply-ceiling:decimal current-ouro-supply:decimal ip:integer)
        (floor (/ (- supply-ceiling current-ouro-supply) OURO|EMISSION-SPEED) ip)
    )
    (defun UC_StageTwoEmission:[decimal] (current-ouro-supply:decimal ip:integer)
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (daily:decimal
                    (UC_DailyOuroEmission
                        (UC_OuroCeiling (at "block-height" (chain-data)))
                        current-ouro-supply ip))
            )
            (+ [daily] (ref-U|DALOS::UC_StageTwoEmissionSplit daily ip))
        )
    )
    (defun UDC_EmissionLeg:object{EmissionLeg|Schema}
        (kind:string rt-id:string amount:decimal target:string)
        { "kind"     : kind
        , "rt-id"    : rt-id
        , "amount"   : amount
        , "target"   : target
        , "executed" : false }
    )
    (defun UDC_EmissionLegs:[object{EmissionLeg|Schema}]
        (ouro:string auryn:string auryndex:string emission:[decimal]
         snakes-auryn:decimal subs-auryn:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            [ (UDC_EmissionLeg "inject"   ouro  (at 1 emission) DH|FVT-CUSTODIANS-VAULT)
              (UDC_EmissionLeg "inject"   auryn snakes-auryn   DH|FVT-SNAKES-TREASURY)
              (UDC_EmissionLeg "inject"   ouro  (at 4 emission) DH|FVT-COMPANYSHARES-TREASURY)
              (UDC_EmissionLeg "inject"   ouro  (at 5 emission) DH|FVT-OURO-LP-FARM)
              (UDC_EmissionLeg "inject"   auryn subs-auryn     DH|FVT-SUBSIDIARY-TREASURY)
              (UDC_EmissionLeg "transfer" ouro  (at 2 emission)
                  (ref-DALOS::GOV|DHV1|SC_NAME))
              (UDC_EmissionLeg "fuel"     ouro  (at 6 emission) auryndex)
            ]
        )
    )
    (defun UR_OuroEmissionDay:object{OuroEmission|Schema} (day:integer)
        (read OuroEmission (int-to-str 10 day))
    )
    (defun URC_OuroEmissionLastMinted:integer ()
        (with-default-read OuroEmission|Cursor "cursor"
            { "last-minted-day" : 0 }
            { "last-minted-day" := d }
            d
        )
    )
    (defun URC_OuroEmissionDue:integer ()
        (let
            (
                (today:integer (UC_EmissionDay (at "block-height" (chain-data))))
                (next:integer (+ 1 (URC_OuroEmissionLastMinted)))
            )
            (if (and (> today 0) (<= next today)) next 0)
        )
    )
    (defun UR_OuroEmissionLegs:[object{EmissionLeg|Schema}] (day:integer)
        (at "legs" (UR_OuroEmissionDay day))
    )
    (defun UR_OuroEmissionLeg:object{EmissionLeg|Schema} (day:integer leg:integer)
        (at (UCv_EmissionLegIndex leg) (UR_OuroEmissionLegs day))
    )
    (defun URC_OuroEmissionLegExecuted:bool (day:integer leg:integer)
        (at "executed" (UR_OuroEmissionLeg day leg))
    )
    (defun URC_OuroEmissionOutstanding:[object{EmissionLeg|Schema}] (day:integer)
        (filter
            (lambda (l:object{EmissionLeg|Schema}) (not (at "executed" l)))
            (UR_OuroEmissionLegs day))
    )
    (defun URC_OuroEmissionSettled:bool (day:integer)
        (= 0 (length (URC_OuroEmissionOutstanding day)))
    )
    (defun URC_OuroEmissionLastSettled:integer ()
        (with-default-read OuroEmission|Cursor "cursor"
            { "last-settled-day" : 0 }
            { "last-settled-day" := d }
            d
        )
    )
    (defun URC_OuroEmissionFirstUnsettled:integer ()
        (let
            (
                (next:integer (+ 1 (URC_OuroEmissionLastSettled)))
            )
            (if (> next (URC_OuroEmissionLastMinted)) 0 next)
        )
    )
    (defun URCv_OuroEmissionRange:[object{OuroEmission|Schema}] (from-day:integer to-day:integer)
        (enforce (>= to-day from-day) "Range end must not precede its start")
        (enforce (<= (- to-day from-day) 365) "Emission range is capped at 366 days per call")
        (let
            (
                (last:integer (URC_OuroEmissionLastMinted))
            )
            (map (lambda (d:integer) (UR_OuroEmissionDay d))
                (filter (lambda (d:integer) (and (>= d 1) (<= d last)))
                    (enumerate from-day to-day)))
        )
    )
    (defun XI_RecordOuroEmission
        (day:integer block-height:integer supply-ceiling:decimal
         supply-before:decimal amount:decimal on-time:bool
         legs:[object{EmissionLeg|Schema}])
        (require-capability (DSP|STAGE-TWO-MINT))
        (insert OuroEmission (int-to-str 10 day)
            { "day"           : day
            , "block-height"  : block-height
            , "ceiling"       : supply-ceiling
            , "supply-before" : supply-before
            , "amount"        : amount
            , "on-time"       : on-time
            , "legs"          : legs })
        (write OuroEmission|Cursor "cursor"
            { "last-minted-day"  : day
            , "last-settled-day" : (URC_OuroEmissionLastSettled) })
    )
    (defun XI_MarkOuroEmissionLeg (day:integer leg:integer)
        (require-capability (DSP|STAGE-TWO-SETTLE day leg))
        (update OuroEmission (int-to-str 10 day)
            { "legs" :
                (map
                    (lambda (i:integer)
                        (let
                            (
                                (l:object{EmissionLeg|Schema} (UR_OuroEmissionLeg day i))
                            )
                            (if (= i leg) (+ { "executed" : true } l) l)
                        ))
                    (enumerate 1 EMISSION-LEG|COUNT)) })
        (write OuroEmission|Cursor "cursor"
            { "last-minted-day"  : (URC_OuroEmissionLastMinted)
            , "last-settled-day" :
                (if (and (URC_OuroEmissionSettled day)
                         (= day (+ 1 (URC_OuroEmissionLastSettled))))
                    day
                    (URC_OuroEmissionLastSettled)) })
    )
    (defun URC_DailyOURO ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ouro:string (ref-DALOS::UR_OuroborosID))
            )
            (at 0 (UC_StageTwoEmission (ref-DPTF::UR_Supply ouro) (ref-DPTF::UR_Decimals ouro)))
        )
    )
    (defun A_OuroMinterStageOne:[decimal] ()
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (ouro:string (ref-DALOS::UR_OuroborosID))
                    (op:integer (ref-DPTF::UR_Decimals ouro))
                    (daily:decimal (URC_DailyOURO))
                    (split:[decimal] (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit daily op))
                    (s1-10p:decimal (at 0 split))
                    (s1-20p:decimal (at 1 split))
                    (s1-30p:decimal (at 2 split))
                    (s1-40p:decimal (at 3 split))
                    (treasury:string (ref-DALOS::GOV|DHV1|SC_NAME))
                    (validators:string CST1|SC_NAME)
                    (dispenser:string DSP1|SC_NAME)
                    (auryn:string (ref-DALOS::UR_AurynID))
                    (elite-auryn:string (ref-DALOS::UR_EliteAurynID))
                    (auryndex:string (at 0 (ref-DPTF::UR_RewardBearingToken auryn)))
                    (elite-auryndex:string (at 0 (ref-DPTF::UR_RewardBearingToken elite-auryn)))
                )
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser ouro daily false)
                (ref-TS01-C1::DPTF|C_BulkTransfer GASLESS-PATRON dispenser [treasury validators] ouro [s1-10p s1-20p])
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser auryndex ouro s1-30p)
                (let
                    (
                        (c-rbt-amount:decimal (ref-ATS::URC_RBT auryndex ouro s1-40p))
                    )
                    (ref-TS01-C2::ATS|C_Coil GASLESS-PATRON dispenser auryndex ouro s1-40p)
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser elite-auryndex auryn c-rbt-amount)
                    [daily s1-10p s1-20p s1-30p s1-40p]
                )
            )
        )
    )
    (defun A_OuroMinterStageTwo_Mint:[decimal] ()
        (with-capability (DSP|STAGE-TWO-MINT)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (ouro:string (ref-DALOS::UR_OuroborosID))
                    (dispenser:string S2-BUCKET|SC_NAME)
                    (bh:integer (at "block-height" (chain-data)))
                )
                (let
                    (
                        (today:integer (UC_EmissionDay bh))
                    )
                    (if (< today 1)
                        []
                        (let
                            (
                                (due:integer (+ 1 (URC_OuroEmissionLastMinted)))
                            )
                            (if (> due today)
                                []
                                (let
                                    (
                                        (supply-ceiling:decimal (UC_OuroCeiling bh))
                                        (supply-before:decimal (ref-DPTF::UR_Supply ouro))
                                        (ip:integer (ref-DPTF::UR_Decimals ouro))
                                    )
                                    (let
                                        (
                                            (daily:decimal
                                                (UC_DailyOuroEmission supply-ceiling supply-before ip))
                                        )
                                        (let
                                            (
                                                (emission:[decimal]
                                                    (+ [daily]
                                                       (ref-U|DALOS::UC_StageTwoEmissionSplit daily ip)))
                                            )
                                            (ref-TS01-C1::DPTF|C_Mint
                                                GASLESS-PATRON dispenser ouro daily false)
                                            (let
                                                (
                                                    (auryn:string (ref-DALOS::UR_AurynID))
                                                    (snakes-ouro:decimal (at 3 emission))
                                                    (subs-ouro:decimal (at 7 emission))
                                                )
                                                (let
                                                    (
                                                        (auryndex:string
                                                            (at 0 (ref-DPTF::UR_RewardBearingToken auryn)))
                                                    )
                                                    (let
                                                        (
                                                            (snakes-auryn:decimal
                                                                (ref-ATS::URC_RBT auryndex ouro snakes-ouro))
                                                            (subs-auryn:decimal
                                                                (ref-ATS::URC_RBT auryndex ouro subs-ouro))
                                                        )
                                                        (ref-TS01-C2::ATS|C_Coil GASLESS-PATRON
                                                            dispenser auryndex ouro snakes-ouro)
                                                        (ref-TS01-C2::ATS|C_Coil GASLESS-PATRON
                                                            dispenser auryndex ouro subs-ouro)
                                                        (XI_RecordOuroEmission
                                                            due bh supply-ceiling supply-before daily
                                                            (= due today)
                                                            (UDC_EmissionLegs
                                                                ouro auryn auryndex emission
                                                                snakes-auryn subs-auryn))
                                                        (emit-event (DSP|OURO-EMISSION
                                                            due bh supply-ceiling supply-before daily
                                                            (= due today)))
                                                        emission
                                                    )
                                                )
                                            )
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        )
    )
    (defun A_OuroMinterStageTwoStepZero:string ()
        (let
            (
                (bh:integer (at "block-height" (chain-data)))
            )
            (let
                (
                    (today:integer (UC_EmissionDay bh))
                )
                (if (< today 1)
                    (format
                        "OuroMinterStageTwo no-op -- the daily emission has not started:\
                        \ block {} of {}, {} block(s) to genesis. Nothing is minted or\
                        \ distributed before then."
                        [bh OURO|EMISSION-GENESIS-BLOCK (- OURO|EMISSION-GENESIS-BLOCK bh)])
                    (let
                        (
                            (minted:[decimal] (A_OuroMinterStageTwo_Mint))
                        )
                        (let
                            (
                                (day:integer (URC_OuroEmissionLastMinted))
                            )
                            (let
                                (
                                    (owed:integer
                                        (length (URC_OuroEmissionOutstanding day)))
                                )
                                (if (= 0 (length minted))
                                    (format
                                        "OuroMinterStageTwo no-op -- day {} is already minted;\
                                        \ {} of {} leg(s) still owed."
                                        [day owed EMISSION-LEG|COUNT])
                                    (format
                                        "OuroMinterStageTwo day {} MINTED {} OURO --\
                                        \ {} leg(s) written, none settled yet."
                                        [day (at 0 minted) owed])
                                )
                            )
                        )
                    )
                )
            )
        )
    )
    (defun AA_OuroMinterStageTwoLeg:string (day:integer leg:integer)
        (if (or (< day 1)
                (or (> day (URC_OuroEmissionLastMinted))
                    (URC_OuroEmissionLegExecuted day leg)))
            (format
                "OuroMinterStageTwo leg no-op -- leg {} of day {} is already settled or not due"
                [leg day])
            (with-capability (DSP|STAGE-TWO-SETTLE day leg)
                (let
                    (
                        (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                        (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                        (dispenser:string S2-BUCKET|SC_NAME)
                        (l:object{EmissionLeg|Schema} (UR_OuroEmissionLeg day leg))
                    )
                    (let
                        (
                            (kind:string (at "kind" l))
                            (rt:string (at "rt-id" l))
                            (amount:decimal (at "amount" l))
                            (target:string (at "target" l))
                        )
                        (cond
                            ((= kind "inject")
                                (ref-TS02-C3::AQP-FVT|CC_Inject
                                    GASLESS-PATRON dispenser target rt amount))
                            ((= kind "transfer")
                                (ref-TS01-C1::DPTF|C_BulkTransfer
                                    GASLESS-PATRON dispenser [target] rt [amount]))
                            ((= kind "fuel")
                                (ref-TS01-C2::ATS|C_Fuel
                                    GASLESS-PATRON dispenser target rt amount))
                            (format "Unknown emission leg kind {}" [kind]))
                        (XI_MarkOuroEmissionLeg day leg)
                        (format
                            "OuroMinterStageTwo day {} leg {} ({}) settled -- {} {} to {}{}"
                            [day leg kind amount rt target
                             (if (URC_OuroEmissionSettled day)
                                 " (day now FULLY distributed)"
                                 (format " ({} leg(s) still owed)"
                                     [(length (URC_OuroEmissionOutstanding day))]))])
                    )
                )
            )
        )
    )
    (defun AA_OuroMinterStageTwoFullFlow:string ()
        (let
            (
                (m:[decimal] (A_OuroMinterStageTwo_Mint))
            )
            (if (= 0 (length m))
                (if (< (UC_EmissionDay (at "block-height" (chain-data))) 1)
                    (format
                        "OuroMinterStageTwo no-op -- the daily emission has not started:\
                        \ block {} of {}, {} block(s) to genesis. Nothing is minted or\
                        \ distributed before then."
                        [(at "block-height" (chain-data))
                         OURO|EMISSION-GENESIS-BLOCK
                         (- OURO|EMISSION-GENESIS-BLOCK (at "block-height" (chain-data)))])
                    (format
                        "OuroMinterStageTwo no-op -- day {} is already minted;\
                        \ {} of {} leg(s) still owed."
                        [(URC_OuroEmissionLastMinted)
                         (length (URC_OuroEmissionOutstanding (URC_OuroEmissionLastMinted)))
                         EMISSION-LEG|COUNT]))
                (let
                    (
                        (day:integer (URC_OuroEmissionLastMinted))
                    )
                    (map
                        (lambda (leg:integer) (AA_OuroMinterStageTwoLeg day leg))
                        [ EMISSION-LEG|CUSTODIANS
                          EMISSION-LEG|SNAKES
                          EMISSION-LEG|COMPANYSHARES
                          EMISSION-LEG|FARM
                          EMISSION-LEG|SUBSIDIARY
                          EMISSION-LEG|TREASURY
                          EMISSION-LEG|AUTOSTAKE ])
                    (format
                        "OuroMinterStageTwo day {} complete -- {} OURO minted, {} leg(s) \
                        \ outstanding"
                        [day (at 0 m) (length (URC_OuroEmissionOutstanding day))])
                )
            )
        )
    )
    (defconst STOICISM|DRAIN-SOURCE:string
        "k:1b440c72007c81f3b2659067d61f95035c53a60dc2ae7a5ea8979d6b6d9fa009")
    (defcap DSP|STOICISM-FLOW ()
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defcap DSP|STOICISM-MINTER (stoicism-amounts:[decimal] stoicism-targets:[string])
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (let
            (
                (l1:integer (length stoicism-amounts))
                (l2:integer (length stoicism-targets))
            )
            (enforce (= l1 l2) "Length of stoicism-amounts and stoicism-targets must be the same")
        )
        (compose-capability (P|DRG))
    )
    (defun A_StoicismMinter (stoicism-amounts:[decimal] stoicism-targets:[string])
        (with-capability (DSP|STOICISM-MINTER stoicism-amounts stoicism-targets)
            (let
                (
                    (stoicism-id:string "STOICISM-hCNmIIxczuBs")
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (dispenser:string DSP1|SC_NAME)
                    (total-stoicism-amount:decimal (fold (+) 0.0 stoicism-amounts))
                    (l1:integer (length stoicism-amounts))
                    (l2:integer (length stoicism-targets))
                    (iz-empty:bool (and (= l1 0) (= l2 0)))
                )
                (if iz-empty
                    "No stoicism to mint or distribute"
                    [
                      (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser stoicism-id total-stoicism-amount false)
                      (ref-TS01-C1::DPTF|C_BulkTransfer GASLESS-PATRON dispenser stoicism-targets stoicism-id stoicism-amounts)
                    ]
                )
            )
        )
    )
    (defun A_StoicismRewardFlowStepOne:decimal ()
        (with-capability (DSP|STOICISM-FLOW)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-coin:module{stoa-ns.stoic-fungible-v1} coin)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (dispenser:string DSP1|SC_NAME)
                )
                (let
                    (
                        (receiver:string (ref-DALOS::UR_AccountStoa dispenser))
                        (amount:decimal (ref-coin::UR_Balance STOICISM|DRAIN-SOURCE))
                    )
                    (if (<= amount 0.0)
                        0.0
                        (let
                            (
                                (drained (ref-coin::C_Transmit
                                    STOICISM|DRAIN-SOURCE receiver amount))
                            )
                            (ref-TS01-C2::LQD|C_WrapStoa GASLESS-PATRON dispenser amount)
                            amount
                        )
                    )
                )
            )
        )
    )
    (defun AA_StoicismFullRewardFlow:string (fvt-id:string)
        (with-capability (DSP|STOICISM-FLOW)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                    (dispenser:string DSP1|SC_NAME)
                    (amount:decimal (A_StoicismRewardFlowStepOne))
                )
                (if (<= amount 0.0)
                    0.0
                    (ref-TS02-C3::AQP-FVT|CC_InjectFinalize GASLESS-PATRON dispenser
                        fvt-id (ref-DALOS::UR_WrappedStoaID) amount))
                (ref-TS02-C3::AQP-EVCT|CC_FullEvictRewards GASLESS-PATRON
                    (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id)
                (if (<= amount 0.0)
                    "StoicismRewardFlow no-op -- the drain source is empty; nothing wrapped or injected, rewards still evicted"
                    (format "StoicismRewardFlow complete -- drained, wrapped, injected and evicted {} WStoa" [amount]))
            )
        )
    )
    (defcap DSP|STAGE-ONE-MINTER ()
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (compose-capability (P|DRG))
    )
    (defun UC_KosonicAutostakeSplit:[decimal] (input:decimal ip:integer)
        (let
            (
                (one:decimal 0.0625)
                (ps:decimal (floor (* one input) ip))
                (cc:decimal (* ps 2.0))
                (pp:decimal (floor (* ps 2.5) ip))
                (tt:decimal (* ps 3.0))
                (sv:decimal (floor (* ps 3.5) ip))
                (aa:decimal (- input (fold (+) 0.0 [ps cc pp tt sv])))
            )
            [ps cc pp tt sv aa]
        )
    )
    (defun URC_DailyKOSON (iz-game-live:bool)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                (PrimordialKosonID:string       (ref-AOZ::UR_PrimalTrueFungible 1))
                (op0:integer                    (ref-DPTF::UR_Decimals PrimordialKosonID))
                (EsothericKosonID:string        (ref-AOZ::UR_PrimalTrueFungible 2))
                (current-EK-supply:decimal      (ref-DPTF::UR_Supply EsothericKosonID))
                (op1:integer                    (ref-DPTF::UR_Decimals EsothericKosonID))
                (AncientKosonID:string          (ref-AOZ::UR_PrimalTrueFungible 3))
                (current-AK-supply:decimal      (ref-DPTF::UR_Supply AncientKosonID))
                (op2:integer                    (ref-DPTF::UR_Decimals AncientKosonID))
                (esoteric-mts:decimal 16180339.887498948482045868343656)
                (esoteric-speed:decimal 7000.0)
                (ancient-mts:decimal 31415926.535897932384626433832795)
                (ancient-speed:decimal 8000.0)
                (esoteric:decimal (floor (/ (- esoteric-mts current-EK-supply) esoteric-speed) op1))
                (ancient:decimal (floor (/ (- ancient-mts current-AK-supply) ancient-speed) op2))
                (primordial:decimal
                    (if iz-game-live
                        (floor (/ (+ esoteric ancient) 5.0) op0)
                        (floor (/ esoteric 5.0) op0)
                    )
                )
            )
            (if iz-game-live
                [primordial esoteric ancient]
                [primordial esoteric]
            )
        )
    )
    (defun A_KosonMinterStageOne ()
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                    (PrimordialKosonID:string      (ref-AOZ::UR_PrimalTrueFungible 1))
                    (EsothericKosonID:string       (ref-AOZ::UR_PrimalTrueFungible 2))
                    (op0:integer (ref-DPTF::UR_Decimals PrimordialKosonID))
                    (op1:integer (ref-DPTF::UR_Decimals EsothericKosonID))
                    (daily:[decimal] (URC_DailyKOSON false))
                    (ps:[decimal] (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit (at 0 daily) op0))
                    (ps10:decimal (at 0 ps))
                    (ps20:decimal (at 1 ps))
                    (ps40:decimal (at 3 ps))
                    (standard-treasury:string (ref-DALOS::GOV|DHV1|SC_NAME))
                    (smart-treasury:string (ref-DALOS::GOV|DHV2|SC_NAME))
                    (validators:string CST1|SC_NAME)
                    (dispenser:string DSP1|SC_NAME)
                )
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser PrimordialKosonID (at 0 daily) false)
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser EsothericKosonID (at 1 daily) false)
                (ref-TS01-C1::DPTF|C_BulkTransfer GASLESS-PATRON dispenser [standard-treasury validators] PrimordialKosonID [ps10 ps40])
                (ref-TS01-C1::DPTF|C_Transfer GASLESS-PATRON dispenser smart-treasury PrimordialKosonID ps20 true)
                (let
                    (
                        (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                        (PlebeicStrengthID:string       (ref-AOZ::UR_AutostakePair 1))
                        (ComatiCommandID:string         (ref-AOZ::UR_AutostakePair 2))
                        (PileatiPowerID:string          (ref-AOZ::UR_AutostakePair 3))
                        (TarabostesTenacityID:string    (ref-AOZ::UR_AutostakePair 4))
                        (StrategonVigorID:string        (ref-AOZ::UR_AutostakePair 5))
                        (AsAuthorityID:string           (ref-AOZ::UR_AutostakePair 6))
                        (daily-primordial-left:decimal (ref-DPTF::UR_AccountSupply PrimordialKosonID dispenser))
                        (primordial-split-for-ats:[decimal] (UC_KosonicAutostakeSplit daily-primordial-left op0))
                        (daily-esoteric:decimal (ref-DPTF::UR_AccountSupply EsothericKosonID dispenser))
                        (esoteric-split-for-ats:[decimal] (UC_KosonicAutostakeSplit daily-esoteric op1))
                    )
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PlebeicStrengthID     PrimordialKosonID (at 0 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser ComatiCommandID       PrimordialKosonID (at 1 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PileatiPowerID        PrimordialKosonID (at 2 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser TarabostesTenacityID  PrimordialKosonID (at 3 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser StrategonVigorID      PrimordialKosonID (at 4 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser AsAuthorityID         PrimordialKosonID (at 5 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PlebeicStrengthID     EsothericKosonID (at 0 esoteric-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser ComatiCommandID       EsothericKosonID (at 1 esoteric-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PileatiPowerID        EsothericKosonID (at 2 esoteric-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser TarabostesTenacityID  EsothericKosonID (at 3 esoteric-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser StrategonVigorID      EsothericKosonID (at 4 esoteric-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser AsAuthorityID         EsothericKosonID (at 5 esoteric-split-for-ats))
                )
            )
        )
    )
    (defun A_KosonMinterStageOne_1of3 ()
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                    (PrimordialKosonID:string      (ref-AOZ::UR_PrimalTrueFungible 1))
                    (EsothericKosonID:string       (ref-AOZ::UR_PrimalTrueFungible 2))
                    (op0:integer (ref-DPTF::UR_Decimals PrimordialKosonID))
                    (daily:[decimal] (URC_DailyKOSON false))
                    (ps:[decimal] (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit (at 0 daily) op0))
                    (ps10:decimal (at 0 ps))
                    (ps20:decimal (at 1 ps))
                    (ps40:decimal (at 3 ps))
                    (standard-treasury:string (ref-DALOS::GOV|DHV1|SC_NAME))
                    (smart-treasury:string (ref-DALOS::GOV|DHV2|SC_NAME))
                    (validators:string CST1|SC_NAME)
                    (dispenser:string DSP1|SC_NAME)
                )
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser PrimordialKosonID (at 0 daily) false)
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser EsothericKosonID (at 1 daily) false)
                (ref-TS01-C1::DPTF|C_BulkTransfer GASLESS-PATRON dispenser [standard-treasury validators] PrimordialKosonID [ps10 ps40])
                (ref-TS01-C1::DPTF|C_Transfer GASLESS-PATRON dispenser smart-treasury PrimordialKosonID ps20 true)
            )
        )
    )
    (defun A_KosonMinterStageOne_2of3 ()
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                    (PrimordialKosonID:string       (ref-AOZ::UR_PrimalTrueFungible 1))
                    (PlebeicStrengthID:string       (ref-AOZ::UR_AutostakePair 1))
                    (ComatiCommandID:string         (ref-AOZ::UR_AutostakePair 2))
                    (PileatiPowerID:string          (ref-AOZ::UR_AutostakePair 3))
                    (TarabostesTenacityID:string    (ref-AOZ::UR_AutostakePair 4))
                    (StrategonVigorID:string        (ref-AOZ::UR_AutostakePair 5))
                    (AsAuthorityID:string           (ref-AOZ::UR_AutostakePair 6))
                    (op0:integer (ref-DPTF::UR_Decimals PrimordialKosonID))
                    (dispenser:string DSP1|SC_NAME)
                    (daily-primordial-left:decimal (ref-DPTF::UR_AccountSupply PrimordialKosonID dispenser))
                    (primordial-split-for-ats:[decimal] (UC_KosonicAutostakeSplit daily-primordial-left op0))
                )
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PlebeicStrengthID     PrimordialKosonID (at 0 primordial-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser ComatiCommandID       PrimordialKosonID (at 1 primordial-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PileatiPowerID        PrimordialKosonID (at 2 primordial-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser TarabostesTenacityID  PrimordialKosonID (at 3 primordial-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser StrategonVigorID      PrimordialKosonID (at 4 primordial-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser AsAuthorityID         PrimordialKosonID (at 5 primordial-split-for-ats))
            )
        )
    )
    (defun A_KosonMinterStageOne_3of3 ()
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                    (EsothericKosonID:string        (ref-AOZ::UR_PrimalTrueFungible 2))
                    (PlebeicStrengthID:string       (ref-AOZ::UR_AutostakePair 1))
                    (ComatiCommandID:string         (ref-AOZ::UR_AutostakePair 2))
                    (PileatiPowerID:string          (ref-AOZ::UR_AutostakePair 3))
                    (TarabostesTenacityID:string    (ref-AOZ::UR_AutostakePair 4))
                    (StrategonVigorID:string        (ref-AOZ::UR_AutostakePair 5))
                    (AsAuthorityID:string           (ref-AOZ::UR_AutostakePair 6))
                    (op1:integer (ref-DPTF::UR_Decimals EsothericKosonID))
                    (dispenser:string DSP1|SC_NAME)
                    (daily-esoteric:decimal (ref-DPTF::UR_AccountSupply EsothericKosonID dispenser))
                    (esoteric-split-for-ats:[decimal] (UC_KosonicAutostakeSplit daily-esoteric op1))
                )
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PlebeicStrengthID     EsothericKosonID (at 0 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser ComatiCommandID       EsothericKosonID (at 1 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PileatiPowerID        EsothericKosonID (at 2 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser TarabostesTenacityID  EsothericKosonID (at 3 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser StrategonVigorID      EsothericKosonID (at 4 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser AsAuthorityID         EsothericKosonID (at 5 esoteric-split-for-ats))
            )
        )
    )
    (defconst CUSTODIANS-DRAIN|GENESIS-BLOCK:integer 800000
        "First block CustodiansDrain is allowed to fire. Matches the OURO emission's own \
        \ genesis today by owner choice, not by shared dependency -- see the note above.")
    (defconst CUSTODIANS-DRAIN|DAILY-AMOUNT:decimal 1000.0
        "OURO moved per firing while CST1 still holds at least this much.")
    (defcap DSP|CUSTODIANS-DRAIN (amount:decimal remaining:decimal)
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defun AA_CustodiansDrainStep:string (fvt-id:string)
        (let
            (
                (bh:integer (at "block-height" (chain-data)))
            )
            (if (< bh CUSTODIANS-DRAIN|GENESIS-BLOCK)
                (format
                    "CustodiansDrain no-op -- not yet started: block {} of {}, {} block(s) to\
                    \ genesis. CST1 keeps its balance untouched until then."
                    [bh CUSTODIANS-DRAIN|GENESIS-BLOCK (- CUSTODIANS-DRAIN|GENESIS-BLOCK bh)])
                (let
                    (
                        (ref-DALOS:module{OuronetDalosV4} DALOS)
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    )
                    (let
                        (
                            (ouro:string (ref-DALOS::UR_OuroborosID))
                        )
                        (let
                            (
                                (balance:decimal (ref-DPTF::UR_AccountSupply ouro CST1|SC_NAME))
                            )
                            (if (<= balance 0.0)
                                "CustodiansDrain no-op -- CST1 is fully drained; nothing left to inject"
                                (let
                                    (
                                        (amount:decimal
                                            (if (< balance CUSTODIANS-DRAIN|DAILY-AMOUNT)
                                                balance
                                                CUSTODIANS-DRAIN|DAILY-AMOUNT))
                                    )
                                    (with-capability (DSP|CUSTODIANS-DRAIN amount (- balance amount))
                                        (let
                                            (
                                                (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                                            )
                                            (ref-TS02-C3::AQP-FVT|CC_Inject
                                                GASLESS-PATRON CST1|SC_NAME fvt-id ouro amount)
                                            (format
                                                "CustodiansDrain injected {} OURO into {} --\
                                                \ {} OURO remaining in CST1"
                                                [amount fvt-id (- balance amount)])
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        )
    )
    (defconst IGNIS-DIST|GENESIS-BLOCK:integer 800000
        "First block IgnisDistributor is allowed to fire. Its OWN constant -- shares a start \
        \ block with the OURO emission's genesis today by owner choice, not by shared \
        \ dependency, same reasoning as CUSTODIANS-DRAIN|GENESIS-BLOCK.")
    (defconst IGNIS-DIST-LEG|CUSTODIANS:integer 1)
    (defconst IGNIS-DIST-LEG|SNAKES:integer 2)
    (defconst IGNIS-DIST-LEG|COMPANYSHARES:integer 3)
    (defconst IGNIS-DIST-LEG|FARM:integer 4)
    (defconst IGNIS-DIST-LEG|SUBSIDIARY:integer 5)
    (defconst IGNIS-DIST-LEG|AUTOSTAKE:integer 6)
    (defconst IGNIS-DIST-LEG|COUNT:integer 6)
    (defschema IgnisDistributionLeg|Schema
        kind:string
        rt-id:string
        amount:decimal
        target:string
        executed:bool)
    (defschema IgnisDistribution|Schema
        day:integer
        block-height:integer
        balance-before:decimal
        amount:decimal
        legs:[object{IgnisDistributionLeg|Schema}])
    (defschema IgnisDistribution|CursorSchema
        last-recorded-day:integer
        last-settled-day:integer)
    (defschema IgnisDistribution|ConfigSchema
        min-threshold:decimal
        max-daily:decimal)
    (deftable IgnisDistribution:{IgnisDistribution|Schema})
    (deftable IgnisDistribution|Cursor:{IgnisDistribution|CursorSchema})
    (deftable IgnisDistribution|Config:{IgnisDistribution|ConfigSchema})
    (defcap DSP|IGNIS-DISTRIBUTOR-CONFIG ()
        @event
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS))
            (let
                (
                    (ref-U|G:module{OuronetGuardsV2} U|G)
                )
                (enforce-guard
                    (ref-U|G::UEV_GuardOfAny
                        [ (ref-DALOS::GOV|MD_DALOS|GUARD) (ref-DALOS::GOV|SC_DALOS|GUARD) GOV|MD_DSP GOV|SC_DSP ]))
            )
        ))
    (defcap DSP|IGNIS-DISTRIBUTOR-RECORD ()
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defcap DSP|IGNIS-DISTRIBUTOR-SETTLE (day:integer leg:integer)
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defun UC_IgnisDistributionDay:integer (block-height:integer)
        (if (< block-height IGNIS-DIST|GENESIS-BLOCK)
            0
            (+ 1 (/ (- block-height IGNIS-DIST|GENESIS-BLOCK) OURO|EMISSION-BLOCKS-PER-DAY))
        )
    )
    (defun UCv_IgnisDistributionLegIndex:integer (leg:integer)
        (enforce (and (>= leg 1) (<= leg IGNIS-DIST-LEG|COUNT))
            (format "Ignis distribution leg must be 1..{}, got {}" [IGNIS-DIST-LEG|COUNT leg]))
        (- leg 1)
    )
    (defun UC_IgnisDistributionSplit:[decimal] (input:decimal ip:integer)
        (let*
            (
                (u:decimal (floor (/ input 800.0) ip))
                (custodians:decimal (* u 560.0))
                (snakes:decimal (* u 21.0))
                (companyshares:decimal (* u 21.0))
                (farm:decimal (* u 66.0))
                (autostake:decimal (floor (* u 66.0) 0))
                (subsidiary:decimal
                    (- input (fold (+) 0.0 [custodians snakes companyshares farm autostake])))
            )
            [custodians snakes companyshares farm subsidiary autostake]
        )
    )
    (defun UDC_IgnisDistributionLegs:[object{IgnisDistributionLeg|Schema}]
        (ignis-id:string auryndex:string split:[decimal])
        [
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 0 split)
          , "target" : DH|FVT-CUSTODIANS-VAULT, "executed" : false }
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 1 split)
          , "target" : DH|FVT-SNAKES-TREASURY, "executed" : false }
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 2 split)
          , "target" : DH|FVT-COMPANYSHARES-TREASURY, "executed" : false }
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 3 split)
          , "target" : DH|FVT-OURO-LP-FARM, "executed" : false }
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 4 split)
          , "target" : DH|FVT-SUBSIDIARY-TREASURY, "executed" : false }
          { "kind" : "compress-fuel", "rt-id" : ignis-id, "amount" : (at 5 split)
          , "target" : auryndex, "executed" : false }
        ]
    )
    (defun UR_IgnisDistributionDay:object{IgnisDistribution|Schema} (day:integer)
        (read IgnisDistribution (int-to-str 10 day))
    )
    (defun UR_IgnisDistributionLegs:[object{IgnisDistributionLeg|Schema}] (day:integer)
        (at "legs" (UR_IgnisDistributionDay day))
    )
    (defun UR_IgnisDistributionLeg:object{IgnisDistributionLeg|Schema} (day:integer leg:integer)
        (at (UCv_IgnisDistributionLegIndex leg) (UR_IgnisDistributionLegs day))
    )
    (defun URC_IgnisDistributionLegExecuted:bool (day:integer leg:integer)
        (at "executed" (UR_IgnisDistributionLeg day leg))
    )
    (defun URC_IgnisDistributionOutstanding:[object{IgnisDistributionLeg|Schema}] (day:integer)
        (filter
            (lambda (l:object{IgnisDistributionLeg|Schema}) (not (at "executed" l)))
            (UR_IgnisDistributionLegs day))
    )
    (defun URC_IgnisDistributionSettled:bool (day:integer)
        (= 0 (length (URC_IgnisDistributionOutstanding day)))
    )
    (defun UR_IgnisDistributionMinThreshold:decimal ()
        (at "min-threshold" (read IgnisDistribution|Config "config"))
    )
    (defun UR_IgnisDistributionMaxDaily:decimal ()
        (at "max-daily" (read IgnisDistribution|Config "config"))
    )
    (defun URC_IgnisDistributionLastRecorded:integer ()
        (with-default-read IgnisDistribution|Cursor "cursor"
            { "last-recorded-day" : 0 }
            { "last-recorded-day" := d }
            d
        )
    )
    (defun URC_IgnisDistributionLastSettled:integer ()
        (with-default-read IgnisDistribution|Cursor "cursor"
            { "last-settled-day" : 0 }
            { "last-settled-day" := d }
            d
        )
    )
    (defun URC_IgnisDistributionFirstUnsettled:integer ()
        (let
            (
                (next:integer (+ 1 (URC_IgnisDistributionLastSettled)))
            )
            (if (> next (URC_IgnisDistributionLastRecorded)) 0 next)
        )
    )
    (defun XI_RecordIgnisDistribution
        (day:integer block-height:integer balance-before:decimal
         amount:decimal legs:[object{IgnisDistributionLeg|Schema}])
        (require-capability (DSP|IGNIS-DISTRIBUTOR-RECORD))
        (insert IgnisDistribution (int-to-str 10 day)
            { "day" : day
            , "block-height" : block-height
            , "balance-before" : balance-before
            , "amount" : amount
            , "legs" : legs })
        (write IgnisDistribution|Cursor "cursor"
            { "last-recorded-day" : day
            , "last-settled-day" : (URC_IgnisDistributionLastSettled) })
    )
    (defun XI_MarkIgnisDistributionLeg (day:integer leg:integer)
        (require-capability (DSP|IGNIS-DISTRIBUTOR-SETTLE day leg))
        (update IgnisDistribution (int-to-str 10 day)
            { "legs" :
                (map
                    (lambda (i:integer)
                        (let
                            (
                                (l:object{IgnisDistributionLeg|Schema} (UR_IgnisDistributionLeg day i))
                            )
                            (if (= i leg) (+ { "executed" : true } l) l)
                        ))
                    (enumerate 1 IGNIS-DIST-LEG|COUNT)) })
        (write IgnisDistribution|Cursor "cursor"
            { "last-recorded-day" : (URC_IgnisDistributionLastRecorded)
            , "last-settled-day" :
                (if (and (URC_IgnisDistributionSettled day)
                         (= day (+ 1 (URC_IgnisDistributionLastSettled))))
                    day
                    (URC_IgnisDistributionLastSettled)) })
    )
    (defun A_SetIgnisDistributionLimits:string (min-threshold:decimal max-daily:decimal)
        (enforce (>= min-threshold 0.0) "min-threshold cannot be negative")
        (enforce (>= max-daily 0.0) "max-daily cannot be negative")
        (with-capability (DSP|IGNIS-DISTRIBUTOR-CONFIG)
            (write IgnisDistribution|Config "config"
                { "min-threshold" : min-threshold, "max-daily" : max-daily })
            (format "IgnisDistributor limits set -- floor {} IGNIS, ceiling {} IGNIS per day"
                [min-threshold max-daily])
        )
    )
    (defun A_IgnisDistributorRecord:[decimal] ()
        (with-capability (DSP|IGNIS-DISTRIBUTOR-RECORD)
            (let
                (
                    (bh:integer (at "block-height" (chain-data)))
                )
                (if (< bh IGNIS-DIST|GENESIS-BLOCK)
                    []
                    (let
                        (
                            (today:integer (UC_IgnisDistributionDay bh))
                        )
                        (if (<= today (URC_IgnisDistributionLastRecorded))
                            []
                            (let
                                (
                                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                                )
                                (let
                                    (
                                        (ignis-id:string (ref-DALOS::UR_IgnisID))
                                        (dalos-sc:string (ref-DALOS::GOV|DALOS|SC_NAME))
                                        (auryn:string (ref-DALOS::UR_AurynID))
                                    )
                                    (let
                                        (
                                            (balance:decimal (ref-DPTF::UR_AccountSupply ignis-id dalos-sc))
                                            (ip:integer (ref-DPTF::UR_Decimals ignis-id))
                                            (auryndex:string (at 0 (ref-DPTF::UR_RewardBearingToken auryn)))
                                        )
                                        (if (< balance (UR_IgnisDistributionMinThreshold))
                                            []
                                            (let
                                                (
                                                    (daily-cap:decimal (UR_IgnisDistributionMaxDaily))
                                                )
                                                (let
                                                    (
                                                        (distributable:decimal
                                                            (if (> balance daily-cap) daily-cap balance))
                                                    )
                                                    (let
                                                        (
                                                            (split:[decimal]
                                                                (UC_IgnisDistributionSplit distributable ip))
                                                        )
                                                        (XI_RecordIgnisDistribution today bh balance distributable
                                                            (UDC_IgnisDistributionLegs ignis-id auryndex split))
                                                        [distributable]
                                                    )
                                                )
                                            )
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        )
    )
    (defun A_IgnisDistributorStepZero:string ()
        (let
            (
                (bh:integer (at "block-height" (chain-data)))
            )
            (if (< bh IGNIS-DIST|GENESIS-BLOCK)
                (format
                    "IgnisDistributor no-op -- not yet started: block {} of {}, {} block(s)\
                    \ to genesis."
                    [bh IGNIS-DIST|GENESIS-BLOCK (- IGNIS-DIST|GENESIS-BLOCK bh)])
                (let
                    (
                        (today:integer (UC_IgnisDistributionDay bh))
                    )
                    (if (<= today (URC_IgnisDistributionLastRecorded))
                        (format
                            "IgnisDistributor no-op -- today's distribution is already\
                            \ recorded; {} of {} leg(s) still owed."
                            [(length (URC_IgnisDistributionOutstanding today)) IGNIS-DIST-LEG|COUNT])
                        (let
                            (
                                (ref-DALOS:module{OuronetDalosV4} DALOS)
                                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                            )
                            (let
                                (
                                    (floor-amount:decimal (UR_IgnisDistributionMinThreshold))
                                    (balance:decimal
                                        (ref-DPTF::UR_AccountSupply
                                            (ref-DALOS::UR_IgnisID) (ref-DALOS::GOV|DALOS|SC_NAME)))
                                )
                                (if (< balance floor-amount)
                                    (format
                                        "IgnisDistributor no-op -- {} IGNIS is below the {}\
                                        \ IGNIS floor; nothing distributed."
                                        [balance floor-amount])
                                    (let
                                        (
                                            (recorded:[decimal] (A_IgnisDistributorRecord))
                                        )
                                        (format
                                            "IgnisDistributor recorded {} IGNIS for day {} --\
                                            \ {} leg(s) written, none settled yet."
                                            [(at 0 recorded) (URC_IgnisDistributionLastRecorded)
                                             IGNIS-DIST-LEG|COUNT])
                                    )
                                )
                            )
                        )
                    )
                )
            )
        )
    )
    (defun AA_IgnisDistributorLeg:string (day:integer leg:integer)
        (if (or (< day 1)
                (or (> day (URC_IgnisDistributionLastRecorded))
                    (URC_IgnisDistributionLegExecuted day leg)))
            (format
                "IgnisDistributor leg no-op -- leg {} of day {} is already settled or not due"
                [leg day])
            (with-capability (DSP|IGNIS-DISTRIBUTOR-SETTLE day leg)
                (let
                    (
                        (ref-DALOS:module{OuronetDalosV4} DALOS)
                        (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                        (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                        (ref-ORBR:module{OuroborosV4} OUROBOROS)
                        (dalos-sc:string (ref-DALOS::GOV|DALOS|SC_NAME))
                        (l:object{IgnisDistributionLeg|Schema} (UR_IgnisDistributionLeg day leg))
                    )
                    (let
                        (
                            (kind:string (at "kind" l))
                            (rt:string (at "rt-id" l))
                            (amount:decimal (at "amount" l))
                            (target:string (at "target" l))
                        )
                        (cond
                            ((= kind "inject")
                                (ref-TS02-C3::AQP-FVT|CC_Inject
                                    GASLESS-PATRON dalos-sc target rt amount))
                            ((= kind "compress-fuel")
                                (let
                                    (
                                        (ouro-amount:decimal (at 0 (ref-ORBR::URCv_Compress amount)))
                                    )
                                    (ref-TS01-C1::DPTF|C_Transfer
                                        GASLESS-PATRON dalos-sc DSP1|SC_NAME rt amount true)
                                    (ref-TS01-C2::ORBR|C_Compress DSP1|SC_NAME amount)
                                    (ref-TS01-C2::ATS|C_Fuel
                                        GASLESS-PATRON DSP1|SC_NAME target
                                        (ref-DALOS::UR_OuroborosID) ouro-amount)
                                ))
                            (format "Unknown Ignis distribution leg kind {}" [kind]))
                        (XI_MarkIgnisDistributionLeg day leg)
                        (format
                            "IgnisDistributor day {} leg {} ({}) settled -- {} {} to {}{}"
                            [day leg kind amount rt target
                             (if (URC_IgnisDistributionSettled day)
                                 " (day now FULLY distributed)"
                                 (format " ({} leg(s) still owed)"
                                     [(length (URC_IgnisDistributionOutstanding day))]))])
                    )
                )
            )
        )
    )
    (defun AA_IgnisDistributorFullFlow:string ()
        (let
            (
                (r:[decimal] (A_IgnisDistributorRecord))
            )
            (if (= 0 (length r))
                (if (< (UC_IgnisDistributionDay (at "block-height" (chain-data))) 1)
                    (format
                        "IgnisDistributor no-op -- not yet started: block {} of {}, {}\
                        \ block(s) to genesis."
                        [(at "block-height" (chain-data)) IGNIS-DIST|GENESIS-BLOCK
                         (- IGNIS-DIST|GENESIS-BLOCK (at "block-height" (chain-data)))])
                    (if (<= (UC_IgnisDistributionDay (at "block-height" (chain-data)))
                            (URC_IgnisDistributionLastRecorded))
                        (format
                            "IgnisDistributor no-op -- today's distribution is already\
                            \ recorded; {} of {} leg(s) still owed."
                            [(length
                                (URC_IgnisDistributionOutstanding (URC_IgnisDistributionLastRecorded)))
                             IGNIS-DIST-LEG|COUNT])
                        (let
                            (
                                (ref-DALOS:module{OuronetDalosV4} DALOS)
                                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                            )
                            (format
                                "IgnisDistributor no-op -- {} IGNIS is below the {} IGNIS\
                                \ floor; nothing distributed."
                                [(ref-DPTF::UR_AccountSupply
                                     (ref-DALOS::UR_IgnisID) (ref-DALOS::GOV|DALOS|SC_NAME))
                                 (UR_IgnisDistributionMinThreshold)])
                        )
                    )
                )
                (let
                    (
                        (day:integer (URC_IgnisDistributionLastRecorded))
                    )
                    (map
                        (lambda (leg:integer) (AA_IgnisDistributorLeg day leg))
                        [ IGNIS-DIST-LEG|CUSTODIANS
                          IGNIS-DIST-LEG|SNAKES
                          IGNIS-DIST-LEG|COMPANYSHARES
                          IGNIS-DIST-LEG|FARM
                          IGNIS-DIST-LEG|SUBSIDIARY
                          IGNIS-DIST-LEG|AUTOSTAKE ])
                    (format
                        "IgnisDistributor day {} complete -- {} IGNIS distributed, {} leg(s)\
                        \ outstanding"
                        [day (at 0 r) (length (URC_IgnisDistributionOutstanding day))])
                )
            )
        )
    )
    (defconst VESTA-FORGE|CONFIG-KEY:string "vesta"
        "Single-row key for VestaForge|Config.")
    (defconst VESTA-FORGE|CONDUIT:string DSP2|SC_NAME
        "The account every forge door passes value through: receive the input, burn it, mint \
        \ the VESTA, hand it on. Flat at the end of every call -- a conduit, not a vault. \
        \ \
        \ IT IS A DISPENSER ACCOUNT, AND NO NEW ACCOUNT EXISTS FOR THE FORGE. DSP2|SC_NAME is \
        \ the Dispenser's own SMART twin -- the Sigma-prefixed sibling of DSP1, declared in this \
        \ module long before the forge and already deployed. The Dispenser mints and burns for \
        \ the forge, exactly as intended; what follows is only WHICH of its two accounts can. \
        \ \
        \ AND IT IS NOT A PERMISSIONS PROBLEM, which is the natural first reading. Roles are \
        \ grantable to DSP1 and PureV52/12 does grant it the Primal mint role. Measured by \
        \ repointing this constant at DSP1 WITH every role granted: the forge still dies at \
        \ `DALOS.pact:1481 Keyset failure (keys-all): [PK_DSP...]`, inside \
        \ UEV_StandardAccOwn. Permission to mint and proof of ownership are separate gates -- \
        \ DPTF|C>MINT runs CAP_EnforceAccountOwnership on the CREDITED account unconditionally, \
        \ before it ever consults UEV_AccountMintState, and DPTF|C>DEBIT does the same on the \
        \ debited one. \
        \ \
        \ SO THE SPLIT IS BY TRUST BOUNDARY, NOT BY CONVENIENCE: \
        \   DSP1 (standard, KEYSET)      minter of Primal + the vault injector. \
        \                                OPERATOR-driven, so the operator signs -- correct, \
        \                                and the same shape A_OuroMinterStageOne already uses. \
        \   DSP2 (smart, CAP GUARD)      the forge conduit. USER-driven, so it must be \
        \                                MODULE-authorised; a user cannot hold the operator key. \
        \ \
        \ NOT DSP1|SC_NAME, AND THIS IS THE ONE STRUCTURAL CONSTRAINT THE FORGE HAS. DSP1 is \
        \ a STANDARD account guarded by the dispenser KEYSET (DALOS::UEV_StandardAccOwn ends \
        \ on a bare enforce-guard), which is right for the minter and the injector -- they \
        \ are cronoton-driven and the operator holds that key. A forge door is driven by a \
        \ USER, who does not, so routing through DSP1 would make every door need the \
        \ operator's co-signature and no user could forge anything at all. Found by \
        \ modules/VESTA-FORGE.repl, which died on exactly that keyset the first time it \
        \ reached C_MintVesta. \
        \ DSP2 is the SMART twin, and DALOS::UEV_SmartAccOwn accepts its GOVERNOR guard as \
        \ one of three ways to own it -- so a capability guard over DSP|VESTA-FORGE-GOV lets \
        \ this module authorise the account itself, with no signature from anybody. Same \
        \ device as S2-BUCKET|SC_NAME one submodule up, and it needs the same post-deploy \
        \ DALOS|C_RotateGovernor to arm it. \
        \ \
        \ AND DSP1 CANNOT BE MADE TO WORK BY ROTATING ITS GOVERNOR. UEV_StandardAccOwn \
        \ enforces `(= account-guard governor)` and then `enforce-guard account-guard`, so for \
        \ a STANDARD account the governor IS the account guard: module-authorising DSP1 would \
        \ mean replacing the keyset on the account that mints the daily OURO and KOSON \
        \ emission and holds its balances. The only other route is the operator co-signing \
        \ every user's forge, which is not a user-facing door.")
    (defconst VESTA-FORGE|SECONDS-PER-YEAR:integer 31536000
        "365 days. NOT a free choice: VST|C>SLEEP caps a sleep at 788,400,000 seconds via \
        \ U|VST::UEV_MilestoneWithTime, and 788400000 / 31536000 is exactly 25 -- the same 25 \
        \ that caps CT_SLEEP_LADDER in AQP-DOM. The two ceilings agree BY ARITHMETIC rather \
        \ than by coincidence, so year 25 is reachable and year 26 is refused twice over.")
    (defschema VestaForge|ConfigSchema
        primal-id:string
        raw-id:string
        condensed-id:string
        native-id:string)
    (defschema VestaForge|LedgerSchema
        raw-burned:decimal
        condensed-burned:decimal
        plain-minted:decimal
        sleeping-minted:decimal
        frozen-minted:decimal
        blessed-minted:decimal)
    (deftable VestaForge|Config:{VestaForge|ConfigSchema})
    (deftable VestaForge|Ledger:{VestaForge|LedgerSchema})
    (defcap DSP|VESTA-FORGE-CONFIG ()
        @event
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS))
            (let
                (
                    (ref-U|G:module{OuronetGuardsV2} U|G)
                )
                (enforce-guard
                    (ref-U|G::UEV_GuardOfAny
                        [ (ref-DALOS::GOV|MD_DALOS|GUARD) (ref-DALOS::GOV|SC_DALOS|GUARD) GOV|MD_DSP GOV|SC_DSP ]))
            )
        ))
    (defcap DSP|VESTA-FORGE-GOV ()
        true
    )
    (defcap DSP|C>MINT-VESTA
        (executor:string input-id:string input-amount:decimal
         output-id:string output-amount:decimal)
        @event
        (compose-capability (SECURE))
        (compose-capability (DSP|VESTA-FORGE-GOV))
        (UEV_VestaForgeConfigured)
    )
    (defcap DSP|C>MINT-SLEEPING-VESTA
        (executor:string input-id:string input-amount:decimal
         output-id:string output-amount:decimal years:integer)
        @event
        (compose-capability (SECURE))
        (compose-capability (DSP|VESTA-FORGE-GOV))
        (UEV_VestaForgeConfigured)
        (UEV_VestaSleepYears executor years)
    )
    (defcap DSP|C>MINT-FROZEN-VESTA
        (executor:string input-id:string input-amount:decimal
         output-id:string output-amount:decimal)
        @event
        (compose-capability (SECURE))
        (compose-capability (DSP|VESTA-FORGE-GOV))
        (UEV_VestaForgeConfigured)
        (UEV_VestaFrozenTier executor)
    )
    (defcap DSP|C>MINT-BLESSED-VESTA
        (executor:string input-id:string input-amount:decimal
         output-id:string output-amount:decimal)
        @event
        (compose-capability (SECURE))
        (compose-capability (DSP|VESTA-FORGE-GOV))
        (UEV_VestaForgeConfigured)
    )
    (defun UC_VestaForgeOutput:decimal (amount:decimal multiplier:decimal precision:integer)
        (floor (* amount multiplier) precision)
    )
    (defun UDC_VestaForgeLedger:object{VestaForge|LedgerSchema}
        (
            raw-burned:decimal
            condensed-burned:decimal
            plain-minted:decimal
            sleeping-minted:decimal
            frozen-minted:decimal
            blessed-minted:decimal
        )
        {"raw-burned"       : raw-burned
        ,"condensed-burned" : condensed-burned
        ,"plain-minted"     : plain-minted
        ,"sleeping-minted"  : sleeping-minted
        ,"frozen-minted"    : frozen-minted
        ,"blessed-minted"   : blessed-minted}
    )
    (defun UR_VestaForgeConfig:object{VestaForge|ConfigSchema} ()
        (read VestaForge|Config VESTA-FORGE|CONFIG-KEY)
    )
    (defun UR_VestaPrimalId:string ()
        (at "primal-id" (read VestaForge|Config VESTA-FORGE|CONFIG-KEY))
    )
    (defun UR_VestaRawId:string ()
        (at "raw-id" (read VestaForge|Config VESTA-FORGE|CONFIG-KEY))
    )
    (defun UR_VestaCondensedId:string ()
        (at "condensed-id" (read VestaForge|Config VESTA-FORGE|CONFIG-KEY))
    )
    (defun UR_VestaNativeId:string ()
        (at "native-id" (read VestaForge|Config VESTA-FORGE|CONFIG-KEY))
    )
    (defun UR_VestaForgeLedger:object{VestaForge|LedgerSchema} ()
        (with-default-read VestaForge|Ledger VESTA-FORGE|CONFIG-KEY
            {"raw-burned"       : 0.0
            ,"condensed-burned" : 0.0
            ,"plain-minted"     : 0.0
            ,"sleeping-minted"  : 0.0
            ,"frozen-minted"    : 0.0
            ,"blessed-minted"   : 0.0}
            {"raw-burned"       := raw-burned
            ,"condensed-burned" := condensed-burned
            ,"plain-minted"     := plain-minted
            ,"sleeping-minted"  := sleeping-minted
            ,"frozen-minted"    := frozen-minted
            ,"blessed-minted"   := blessed-minted}
            (UDC_VestaForgeLedger raw-burned condensed-burned plain-minted
                sleeping-minted frozen-minted blessed-minted)
        )
    )
    (defun UR_VestaRawBurned:decimal ()
        (at "raw-burned" (UR_VestaForgeLedger))
    )
    (defun UR_VestaCondensedBurned:decimal ()
        (at "condensed-burned" (UR_VestaForgeLedger))
    )
    (defun UR_VestaPlainMinted:decimal ()
        (at "plain-minted" (UR_VestaForgeLedger))
    )
    (defun UR_VestaSleepingMinted:decimal ()
        (at "sleeping-minted" (UR_VestaForgeLedger))
    )
    (defun UR_VestaFrozenMinted:decimal ()
        (at "frozen-minted" (UR_VestaForgeLedger))
    )
    (defun UR_VestaBlessedMinted:decimal ()
        (at "blessed-minted" (UR_VestaForgeLedger))
    )
    (defun URC_VestaMaxSleepYears:integer (account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
            )
            (ref-DOM::UC_MaxSleepYears
                (ref-DALOS::UR_Elite-Tier-Major account)
                (ref-DALOS::UR_Elite-Tier-Minor account))
        )
    )
    (defun URCv_VestaSleepingOutput:decimal (account:string amount:decimal years:integer)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
            )
            (UC_VestaForgeOutput amount
                (ref-DOM::UCv_SleepingMultiplier years)
                (ref-DPTF::UR_Decimals (UR_VestaNativeId)))
        )
    )
    (defun URCv_VestaFrozenOutput:decimal (account:string amount:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
            )
            (UC_VestaForgeOutput amount
                (ref-DOM::UCv_FrozenMultiplier
                    (ref-DALOS::UR_Elite-Tier-Major account)
                    (ref-DALOS::UR_Elite-Tier-Minor account))
                (ref-DPTF::UR_Decimals (UR_VestaNativeId)))
        )
    )
    (defun URC_VestaForgeIds:[string] ()
        (with-default-read VestaForge|Config VESTA-FORGE|CONFIG-KEY
            { "primal-id" : "", "raw-id" : "", "condensed-id" : "", "native-id" : "" }
            { "primal-id" := p, "raw-id" := r, "condensed-id" := c, "native-id" := n }
            [p r c n])
    )
    (defun URC_VestaNativePrecision:integer ()
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (native:string (at 3 (URC_VestaForgeIds)))
            )
            (if (= native "") 0 (ref-DPTF::UR_Decimals native))
        )
    )
    (defun URC_VestaSleepingOutputSafe:decimal (amount:decimal years:integer)
        (let
            (
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
            )
            (if (or (< years 1) (> years 25))
                0.0
                (UC_VestaForgeOutput amount
                    (ref-DOM::UCv_SleepingMultiplier years) (URC_VestaNativePrecision)))
        )
    )
    (defun URC_VestaFrozenOutputSafe:decimal (account:string amount:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
                (major:integer (ref-DALOS::UR_Elite-Tier-Major account))
            )
            (if (< major 3)
                0.0
                (UC_VestaForgeOutput amount
                    (ref-DOM::UCv_FrozenMultiplier major
                        (ref-DALOS::UR_Elite-Tier-Minor account))
                    (URC_VestaNativePrecision)))
        )
    )
    (defun URC_VestaForgeInputBurned:decimal ()
        (let
            (
                (row:object{VestaForge|LedgerSchema} (UR_VestaForgeLedger))
            )
            (+ (at "raw-burned" row) (at "condensed-burned" row))
        )
    )
    (defun URC_VestaForgeNativeMinted:decimal ()
        (let
            (
                (row:object{VestaForge|LedgerSchema} (UR_VestaForgeLedger))
            )
            (+ (at "plain-minted" row)
                (+ (at "sleeping-minted" row)
                    (+ (at "frozen-minted" row) (at "blessed-minted" row))))
        )
    )
    (defun URC_VestaForgeUplift:decimal ()
        (let
            (
                (input:decimal (URC_VestaForgeInputBurned))
            )
            (if (<= input 0.0)
                1.0
                (floor (/ (URC_VestaForgeNativeMinted) input) 6))
        )
    )
    (defun UEV_VestaFrozenTier (account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (major:integer (ref-DALOS::UR_Elite-Tier-Major account))
            )
            (enforce (>= major 3)
                (format
                    "Frozen VESTA requires Elite tier 3 or above; this account is tier {}"
                    [major]))
        )
    )
    (defun UEV_VestaForgeConfigured ()
        (enforce
            (with-default-read VestaForge|Config VESTA-FORGE|CONFIG-KEY
                { "native-id" : "" }
                { "native-id" := n }
                (!= n ""))
            "The VESTA forge is not configured -- A_SetVestaTokens must run first")
    )
    (defun UEV_VestaSleepYears (account:string years:integer)
        (let
            (
                (cap-years:integer (URC_VestaMaxSleepYears account))
            )
            (enforce (and (>= years 1) (<= years cap-years))
                (format
                    "Sleeping VESTA takes 1..{} whole years at this account's Elite tier, not {}"
                    [cap-years years]))
        )
    )
    (defun WI_VestaForgeLedger:string
        (raw-burned:decimal condensed-burned:decimal plain-minted:decimal
         sleeping-minted:decimal frozen-minted:decimal blessed-minted:decimal)
        (require-capability (SECURE))
        (let
            (
                (row:object{VestaForge|LedgerSchema} (UR_VestaForgeLedger))
            )
            (write VestaForge|Ledger VESTA-FORGE|CONFIG-KEY
                (UDC_VestaForgeLedger
                    (+ (at "raw-burned" row) raw-burned)
                    (+ (at "condensed-burned" row) condensed-burned)
                    (+ (at "plain-minted" row) plain-minted)
                    (+ (at "sleeping-minted" row) sleeping-minted)
                    (+ (at "frozen-minted" row) frozen-minted)
                    (+ (at "blessed-minted" row) blessed-minted)))
        )
    )
    (defun A_SetVestaTokens:string
        (primal-id:string raw-id:string condensed-id:string native-id:string)
        (with-capability (DSP|VESTA-FORGE-CONFIG)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ids:[string] [primal-id raw-id condensed-id native-id])
                )
                (map (lambda (i:string) (ref-DPTF::UEV_id i)) ids)
                (enforce (= 4 (length (distinct ids)))
                    "The four VESTA token ids must be distinct")
                (enforce
                    (= 1 (length (distinct
                            (map (lambda (i:string) (ref-DPTF::UR_Decimals i)) ids))))
                    "All four VESTA tokens must carry the same number of decimals")
                (write VestaForge|Config VESTA-FORGE|CONFIG-KEY
                    { "primal-id"    : primal-id
                    , "raw-id"       : raw-id
                    , "condensed-id" : condensed-id
                    , "native-id"    : native-id })
                (format
                    "VESTA forge configured -- primal {}, raw {}, condensed {}, native {}"
                    [primal-id raw-id condensed-id native-id])
            )
        )
    )
    (defun C_MintVesta:string (patron:string executor:string amount:decimal)
        (let*
            (
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                (ids:[string] (URC_VestaForgeIds))
                (raw:string (at 1 ids))
                (native:string (at 3 ids))
                (out:decimal (UC_VestaForgeOutput amount 1.0 (URC_VestaNativePrecision)))
            )
            (with-capability (DSP|C>MINT-VESTA executor raw amount native out)
                (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT raw amount true)
                (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT raw amount)
                (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native out false)
                (ref-TS01-C1::DPTF|C_Transfer patron VESTA-FORGE|CONDUIT executor native out true)
                (WI_VestaForgeLedger amount 0.0 out 0.0 0.0 0.0)
                (format "Forged {} RAW VESTA into {} VESTA" [amount out])
            )
        )
    )
    (defun C_MintSleepingVesta:string
        (patron:string executor:string amount:decimal years:integer)
        (let*
            (
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                (ids:[string] (URC_VestaForgeIds))
                (raw:string (at 1 ids))
                (native:string (at 3 ids))
                (out:decimal (URC_VestaSleepingOutputSafe amount years))
            )
            (with-capability (DSP|C>MINT-SLEEPING-VESTA executor raw amount native out years)
                (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT raw amount true)
                (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT raw amount)
                (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native out false)
                (ref-TS01-C2::VST|C_Sleep patron VESTA-FORGE|CONDUIT executor native out
                    (* years VESTA-FORGE|SECONDS-PER-YEAR))
                (WI_VestaForgeLedger amount 0.0 0.0 out 0.0 0.0)
                (format "Forged {} RAW VESTA into {} VESTA, asleep for {} year(s)"
                    [amount out years])
            )
        )
    )
    (defun C_MintFrozenVesta:string (patron:string executor:string amount:decimal)
        (let*
            (
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                (ids:[string] (URC_VestaForgeIds))
                (raw:string (at 1 ids))
                (native:string (at 3 ids))
                (out:decimal (URC_VestaFrozenOutputSafe executor amount))
            )
            (with-capability (DSP|C>MINT-FROZEN-VESTA executor raw amount native out)
                (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT raw amount true)
                (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT raw amount)
                (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native out false)
                (ref-TS01-C2::VST|C_Freeze patron VESTA-FORGE|CONDUIT executor native out)
                (WI_VestaForgeLedger amount 0.0 0.0 0.0 out 0.0)
                (format "Forged {} RAW VESTA into {} FROZEN VESTA" [amount out])
            )
        )
    )
    (defun C_MintBlessedVesta:string (patron:string executor:string amount:decimal)
        (let*
            (
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                (ids:[string] (URC_VestaForgeIds))
                (condensed:string (at 2 ids))
                (native:string (at 3 ids))
                (out:decimal (UC_VestaForgeOutput amount 1.0 (URC_VestaNativePrecision)))
            )
            (with-capability (DSP|C>MINT-BLESSED-VESTA executor condensed amount native out)
                (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT
                    condensed amount true)
                (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT condensed amount)
                (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native out false)
                (ref-TS01-C2::VST|C_Bless patron VESTA-FORGE|CONDUIT executor native out)
                (WI_VestaForgeLedger 0.0 amount 0.0 0.0 0.0 out)
                (format "Forged {} CONDENSED VESTA into {} BLESSED VESTA" [amount out])
            )
        )
    )
    (defconst VESTA-MINT|GENESIS-BLOCK:integer 800000
        "First block VestaMinter is allowed to fire at all. Its OWN constant, independent of \
        \ OURO|EMISSION-GENESIS-BLOCK / IGNIS-DIST|GENESIS-BLOCK / CUSTODIANS-DRAIN|GENESIS- \
        \ BLOCK even though all four share the same value today -- same discipline as every \
        \ other submodule's own genesis constant in this module.")
    (defconst VESTA-MINT|UNITY-GENESIS-BLOCK:integer 1000000
        "UnityVault's OWN, LATER genesis. Below it, UnityVault's leg is not generated: the \
        \ day's row carries four legs, not five, and the daily mint is 94 PVESTA, not 100.")
    (defconst VESTA-MINT|UNITY-VAULT:string "UnityVault-g7T0BfIwYqWN")
    (defconst VESTA-MINT|VESTAMAKER-VAULT:string "VestaMakerVault-u-w5Z6mfnao2")
    (defconst VESTA-MINT|STOICISM-VAULT:string "StoicismVault-VbI5pmK2CWEf")
    (defconst VESTA-MINT|SILVER-STOA-LP-FARM:string "SilverStoaLpFarm-TauC554dYjI9")
    (defconst VESTA-MINT-LEG|VESTAMAKER:integer 1)
    (defconst VESTA-MINT-LEG|STOICISM:integer 2)
    (defconst VESTA-MINT-LEG|OUROLPFARM:integer 3)
    (defconst VESTA-MINT-LEG|SILVERSTOALPFARM:integer 4)
    (defconst VESTA-MINT-LEG|UNITY:integer 5)
    (defschema VestaEmissionLeg|Schema
        kind:string
        rt-id:string
        amount:decimal
        target:string
        executed:bool)
    (defschema VestaEmission|Schema
        day:integer
        block-height:integer
        amount:decimal
        legs:[object{VestaEmissionLeg|Schema}])
    (defschema VestaEmission|CursorSchema
        last-recorded-day:integer
        last-settled-day:integer)
    (deftable VestaEmission:{VestaEmission|Schema})
    (deftable VestaEmission|Cursor:{VestaEmission|CursorSchema})
    (defcap DSP|VESTA-MINTER-RECORD ()
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defcap DSP|VESTA-MINTER-SETTLE (day:integer leg:integer)
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defun UC_VestaEmissionDay:integer (block-height:integer)
        (if (< block-height VESTA-MINT|GENESIS-BLOCK)
            0
            (+ 1 (/ (- block-height VESTA-MINT|GENESIS-BLOCK) OURO|EMISSION-BLOCKS-PER-DAY))
        )
    )
    (defun UDC_VestaEmissionLegs:[object{VestaEmissionLeg|Schema}]
        (primal-id:string unity-active:bool)
        (let
            (
                (four:[object{VestaEmissionLeg|Schema}]
                    [
                      { "kind" : "inject", "rt-id" : primal-id, "amount" : 13.0
                      , "target" : VESTA-MINT|VESTAMAKER-VAULT, "executed" : false }
                      { "kind" : "inject", "rt-id" : primal-id, "amount" : 20.0
                      , "target" : VESTA-MINT|STOICISM-VAULT, "executed" : false }
                      { "kind" : "inject", "rt-id" : primal-id, "amount" : 27.0
                      , "target" : DH|FVT-OURO-LP-FARM, "executed" : false }
                      { "kind" : "inject", "rt-id" : primal-id, "amount" : 34.0
                      , "target" : VESTA-MINT|SILVER-STOA-LP-FARM, "executed" : false }
                    ]
                )
            )
            (if unity-active
                (+ four
                    [ { "kind" : "inject", "rt-id" : primal-id, "amount" : 6.0
                      , "target" : VESTA-MINT|UNITY-VAULT, "executed" : false } ])
                four
            )
        )
    )
    (defun UR_VestaEmissionDay:object{VestaEmission|Schema} (day:integer)
        (read VestaEmission (int-to-str 10 day))
    )
    (defun UR_VestaEmissionLegs:[object{VestaEmissionLeg|Schema}] (day:integer)
        (at "legs" (UR_VestaEmissionDay day))
    )
    (defun UR_VestaEmissionLeg:object{VestaEmissionLeg|Schema} (day:integer leg:integer)
        (at (- leg 1) (UR_VestaEmissionLegs day))
    )
    (defun URC_VestaEmissionLegExists:bool (day:integer leg:integer)
        (<= leg (length (UR_VestaEmissionLegs day)))
    )
    (defun URC_VestaEmissionLegExecuted:bool (day:integer leg:integer)
        (and (URC_VestaEmissionLegExists day leg) (at "executed" (UR_VestaEmissionLeg day leg)))
    )
    (defun URC_VestaEmissionOutstanding:[object{VestaEmissionLeg|Schema}] (day:integer)
        (filter
            (lambda (l:object{VestaEmissionLeg|Schema}) (not (at "executed" l)))
            (UR_VestaEmissionLegs day))
    )
    (defun URC_VestaEmissionSettled:bool (day:integer)
        (= 0 (length (URC_VestaEmissionOutstanding day)))
    )
    (defun URC_VestaEmissionLastRecorded:integer ()
        (with-default-read VestaEmission|Cursor "cursor"
            { "last-recorded-day" : 0 }
            { "last-recorded-day" := d }
            d
        )
    )
    (defun URC_VestaEmissionLastSettled:integer ()
        (with-default-read VestaEmission|Cursor "cursor"
            { "last-settled-day" : 0 }
            { "last-settled-day" := d }
            d
        )
    )
    (defun URC_VestaEmissionFirstUnsettled:integer ()
        (let
            (
                (next:integer (+ 1 (URC_VestaEmissionLastSettled)))
            )
            (if (> next (URC_VestaEmissionLastRecorded)) 0 next)
        )
    )
    (defun XI_RecordVestaEmission
        (day:integer block-height:integer amount:decimal legs:[object{VestaEmissionLeg|Schema}])
        (require-capability (DSP|VESTA-MINTER-RECORD))
        (insert VestaEmission (int-to-str 10 day)
            { "day" : day
            , "block-height" : block-height
            , "amount" : amount
            , "legs" : legs })
        (write VestaEmission|Cursor "cursor"
            { "last-recorded-day" : day
            , "last-settled-day" : (URC_VestaEmissionLastSettled) })
    )
    (defun XI_MarkVestaEmissionLeg (day:integer leg:integer)
        (require-capability (DSP|VESTA-MINTER-SETTLE day leg))
        (let
            (
                (n:integer (length (UR_VestaEmissionLegs day)))
            )
            (update VestaEmission (int-to-str 10 day)
                { "legs" :
                    (map
                        (lambda (i:integer)
                            (let
                                (
                                    (l:object{VestaEmissionLeg|Schema} (UR_VestaEmissionLeg day i))
                                )
                                (if (= i leg) (+ { "executed" : true } l) l)
                            ))
                        (enumerate 1 n)) })
        )
        (write VestaEmission|Cursor "cursor"
            { "last-recorded-day" : (URC_VestaEmissionLastRecorded)
            , "last-settled-day" :
                (if (and (URC_VestaEmissionSettled day)
                         (= day (+ 1 (URC_VestaEmissionLastSettled))))
                    day
                    (URC_VestaEmissionLastSettled)) })
    )
    (defun A_VestaMinterRecord:[decimal] ()
        (with-capability (DSP|VESTA-MINTER-RECORD)
            (let
                (
                    (bh:integer (at "block-height" (chain-data)))
                )
                (if (< bh VESTA-MINT|GENESIS-BLOCK)
                    []
                    (let
                        (
                            (today:integer (UC_VestaEmissionDay bh))
                        )
                        (if (<= today (URC_VestaEmissionLastRecorded))
                            []
                            (let
                                (
                                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                                    (primal-id:string (UR_VestaPrimalId))
                                    (dsp1:string DSP1|SC_NAME)
                                    (unity-active:bool (>= bh VESTA-MINT|UNITY-GENESIS-BLOCK))
                                )
                                (let
                                    (
                                        (legs:[object{VestaEmissionLeg|Schema}]
                                            (UDC_VestaEmissionLegs primal-id unity-active))
                                    )
                                    (let
                                        (
                                            (amount:decimal
                                                (fold (+) 0.0
                                                    (map
                                                        (lambda (l:object{VestaEmissionLeg|Schema}) (at "amount" l))
                                                        legs)))
                                        )
                                        (ref-TS01-C1::DPTF|C_Mint
                                            GASLESS-PATRON dsp1 primal-id amount false)
                                        (XI_RecordVestaEmission today bh amount legs)
                                        [amount]
                                    )
                                )
                            )
                        )
                    )
                )
            )
        )
    )
    (defun A_VestaMinterStepZero:string ()
        (let
            (
                (bh:integer (at "block-height" (chain-data)))
            )
            (if (< bh VESTA-MINT|GENESIS-BLOCK)
                (format
                    "VestaMinter no-op -- not yet started: block {} of {}, {} block(s) to\
                    \ genesis."
                    [bh VESTA-MINT|GENESIS-BLOCK (- VESTA-MINT|GENESIS-BLOCK bh)])
                (let
                    (
                        (today:integer (UC_VestaEmissionDay bh))
                    )
                    (if (<= today (URC_VestaEmissionLastRecorded))
                        (format
                            "VestaMinter no-op -- today's emission is already recorded; {}\
                            \ leg(s) still owed."
                            [(length (URC_VestaEmissionOutstanding today))])
                        (let
                            (
                                (recorded:[decimal] (A_VestaMinterRecord))
                                (day:integer (URC_VestaEmissionLastRecorded))
                            )
                            (format
                                "VestaMinter minted {} PVESTA for day {} -- {} leg(s) written,\
                                \ none settled yet."
                                [(at 0 recorded) day (length (URC_VestaEmissionOutstanding day))])
                        )
                    )
                )
            )
        )
    )
    (defun AA_VestaMinterLeg:string (day:integer leg:integer)
        (if (or (< day 1)
                (or (> day (URC_VestaEmissionLastRecorded))
                    (or (not (URC_VestaEmissionLegExists day leg))
                        (URC_VestaEmissionLegExecuted day leg))))
            (format
                "VestaMinter leg no-op -- leg {} of day {} is already settled, not due, or\
                \ does not exist yet"
                [leg day])
            (with-capability (DSP|VESTA-MINTER-SETTLE day leg)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV18} TS02-C3)
                        (l:object{VestaEmissionLeg|Schema} (UR_VestaEmissionLeg day leg))
                    )
                    (let
                        (
                            (rt:string (at "rt-id" l))
                            (amount:decimal (at "amount" l))
                            (target:string (at "target" l))
                        )
                        (ref-TS02-C3::AQP-FVT|CC_Inject
                            GASLESS-PATRON DSP1|SC_NAME target rt amount)
                        (XI_MarkVestaEmissionLeg day leg)
                        (format
                            "VestaMinter day {} leg {} settled -- {} {} to {}{}"
                            [day leg amount rt target
                             (if (URC_VestaEmissionSettled day)
                                 " (day now FULLY distributed)"
                                 (format " ({} leg(s) still owed)"
                                     [(length (URC_VestaEmissionOutstanding day))]))])
                    )
                )
            )
        )
    )
    (defun AA_VestaMinterFullFlow:string ()
        (let
            (
                (r:[decimal] (A_VestaMinterRecord))
            )
            (if (= 0 (length r))
                (if (< (at "block-height" (chain-data)) VESTA-MINT|GENESIS-BLOCK)
                    (format
                        "VestaMinter no-op -- not yet started: block {} of {}, {} block(s)\
                        \ to genesis."
                        [(at "block-height" (chain-data)) VESTA-MINT|GENESIS-BLOCK
                         (- VESTA-MINT|GENESIS-BLOCK (at "block-height" (chain-data)))])
                    (format
                        "VestaMinter no-op -- today's emission is already recorded; {} leg(s)\
                        \ still owed."
                        [(length
                            (URC_VestaEmissionOutstanding (URC_VestaEmissionLastRecorded)))])
                )
                (let
                    (
                        (day:integer (URC_VestaEmissionLastRecorded))
                        (n:integer (length (UR_VestaEmissionLegs (URC_VestaEmissionLastRecorded))))
                    )
                    (map
                        (lambda (leg:integer) (AA_VestaMinterLeg day leg))
                        (enumerate 1 n))
                    (format
                        "VestaMinter day {} complete -- {} PVESTA minted, {} leg(s) outstanding"
                        [day (at 0 r) (length (URC_VestaEmissionOutstanding day))])
                )
            )
        )
    )
)


;; --- tables for 03_DSP+.pact (11 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table OuroEmission)
;; (create-table OuroEmission|Cursor)
;; (create-table IgnisDistribution)
;; (create-table IgnisDistribution|Cursor)
;; (create-table IgnisDistribution|Config)
;; (create-table VestaForge|Config)
;; (create-table VestaForge|Ledger)
;; (create-table VestaEmission)
;; (create-table VestaEmission|Cursor)

