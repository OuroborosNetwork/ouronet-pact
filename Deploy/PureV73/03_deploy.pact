;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 3 of 3
;; This is STEP 3 of 3 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-2 must have run first, including the init steps between deploys.
;; 5 source file(s), 156,577 gas measured in the REPL gas model, 334,658 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact
;;   2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact
;;   2_CITIZEN/Stage_Z/03_DSP+.pact
;;   2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact
;;   2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact
;;
;; TOTAL: 0 interface(s), 5 module(s), 11 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact
;;      module     AQP-INFO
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
;;   -- 2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact
;;      module     O-UI-FOURTEEN
;;   -- 2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact
;;      module     O-UI-FIFTEEN
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact =========
(module AQP-INFO GOV
    (defconst GOV|MD_INFO|AQP                           (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|INFO|AQP_ADMIN)))
    (defcap GOV|INFO|AQP_ADMIN ()                       (enforce-guard GOV|MD_INFO|AQP))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun INFO_AQP-ANK|IssueTrueFungibleAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-name:string dptf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dptf-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Issue a True-Fungible (DPTF) anchor for pool boosting."
                 (if acnoi "Creates a new BoostClass inline (2x STOA)." "Links to an existing BoostClass (1x STOA).")
                 "Executes via TS02-C3.AQP-ANK|C_IssueTrueFungibleAnchor."]
                [(format "Anchor '{}' issued on DPTF {}." [anchor-name dptf-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ANK::URCi_IssueAnchor "AQP-ANK|C_IssueTrueFungibleAnchor" [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ANK::URCi_IssueAnchorStoa acnoi))
                []
            )
        )
    )
    (defun INFO_AQP-ANK|IssueSemiFungibleAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-name:string dpsf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpsf-nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Issue a Semi-Fungible (DPSF) anchor for pool boosting."
                 (if acnoi "Creates a new BoostClass inline (2x STOA)." "Links to an existing BoostClass (1x STOA).")
                 "Executes via TS02-C3.AQP-ANK|C_IssueSemiFungibleAnchor."]
                [(format "Anchor '{}' issued on DPSF {} nonce {}." [anchor-name dpsf-id dpsf-nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ANK::URCi_IssueAnchor "AQP-ANK|C_IssueSemiFungibleAnchor" [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ANK::URCi_IssueAnchorStoa acnoi))
                []
            )
        )
    )
    (defun INFO_AQP-ANK|IssueNonFungibleAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-trait-key:string dpnf-trait-value:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Issue a Non-Fungible (DPNF) trait-anchor for pool boosting."
                 (if acnoi "Creates a new BoostClass inline (2x STOA)." "Links to an existing BoostClass (1x STOA).")
                 "Executes via TS02-C3.AQP-ANK|C_IssueNonFungibleAnchor."]
                [(format "Anchor '{}' issued on DPNF {} trait {}={}." [anchor-name dpnf-id dpnf-trait-key dpnf-trait-value])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ANK::URCi_IssueAnchor "AQP-ANK|C_IssueNonFungibleAnchor" [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ANK::URCi_IssueAnchorStoa acnoi))
                []
            )
        )
    )
    (defun INFO_AQP-ANK|IssueNonFungibleSetAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-nonce-class:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Issue a Non-Fungible (DPNF) set-anchor (by nonce-class) for pool boosting."
                 (if acnoi "Creates a new BoostClass inline (2x STOA)." "Links to an existing BoostClass (1x STOA).")
                 "Executes via TS02-C3.AQP-ANK|C_IssueNonFungibleSetAnchor."]
                [(format "Anchor '{}' issued on DPNF {} nonce-class {}." [anchor-name dpnf-id dpnf-nonce-class])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ANK::URCi_IssueAnchor "AQP-ANK|C_IssueNonFungibleSetAnchor" [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ANK::URCi_IssueAnchorStoa acnoi))
                []
            )
        )
    )
    (defun INFO_AQP-ANK|RevokeAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Revoke an anchor and update its BoostClass bookkeeping."
                 "Executes via TS02-C3.AQP-ANK|C_RevokeAnchor."]
                [(format "Anchor {} revoked." [anchor-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ANK::URCi_RevokeAnchor)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_AQP-ANK|RevokeBoostClass:object{OuronetInfoV4.ClientInfo}
        (patron:string boost-class-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Revoke an empty BoostClass."
                 "Executes via TS02-C3.AQP-ANK|C_RevokeBoostClass."]
                [(format "BoostClass {} revoked." [boost-class-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ANK::URCi_RevokeBoostClass)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_AQP-SCR|IssueLiquidityScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a class-0 (Liquidity) score." "Executes via TS02-C3.AQP-SCR|C_IssueLiquidityScore."]
                    [(format "Liquidity score '{}' issued for {}." [score-name owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScore owner-konto [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SCR::URCi_IssueScoreStoa))
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueTrueFungibleScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer mx-frozen:decimal)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a class-1 (True-Fungible) score." "Executes via TS02-C3.AQP-SCR|C_IssueTrueFungibleScore."]
                    [(format "True-Fungible score '{}' issued for {}." [score-name owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScore owner-konto [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SCR::URCi_IssueScoreStoa))
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueOrtoFungibleScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a class-2 (Orto-Fungible / special) score." "Executes via TS02-C3.AQP-SCR|C_IssueOrtoFungibleScore."]
                    [(format "Orto-Fungible score '{}' issued for {}." [score-name owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScore owner-konto [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SCR::URCi_IssueScoreStoa))
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueSemiFungibleScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer sft-equality:bool)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a class-3 (Semi-Fungible) score." "Executes via TS02-C3.AQP-SCR|C_IssueSemiFungibleScore."]
                    [(format "Semi-Fungible score '{}' issued for {}." [score-name owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScore owner-konto [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SCR::URCi_IssueScoreStoa))
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueNonFungibleScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer nft-score-model:integer)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a class-4 (Non-Fungible) score." "Executes via TS02-C3.AQP-SCR|C_IssueNonFungibleScore."]
                    [(format "Non-Fungible score '{}' issued for {}." [score-name owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScore owner-konto [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SCR::URCi_IssueScoreStoa))
                    [])
            )
        ))
    (defun INFO_AQP-SCR|RotateScoreOwnership:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string new-owner-konto:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Transfer a score's owner-konto." "Executes via TS02-C3.AQP-SCR|C_RotateScoreOwnership."]
                    [(format "Score {} ownership moved to {}." [score-id new-owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_RotateOwnership score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|ControlScore:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Set a score's can-upgrade / can-change-owner flags." "Executes via TS02-C3.AQP-SCR|C_ControlScore."]
                    [(format "Score {} control flags updated." [score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_Control score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|CreateScoreBoostClassLink:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string boost-class-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Link a score to a BoostClass (once)." "Executes via TS02-C3.AQP-SCR|C_CreateScoreBoostClassLink."]
                    [(format "Score {} linked to BoostClass {}." [score-id boost-class-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_CreateBoostClassLink score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|CreateScoreBoostLink:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string boost-score-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Link a score to a boost-score (once)." "Executes via TS02-C3.AQP-SCR|C_CreateScoreBoostLink."]
                    [(format "Score {} boost-linked to {}." [score-id boost-score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_CreateBoostLink score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|SetSingleShareWeight:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string flag:bool)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: set whether an equity collection's raw share (nonce 1) carries weight."
                     "Requires the score to be EMPTY -- vacate the pool employing it first."
                     "Executes via TS02-C3.AQP-SCR|C_SetSingleShareWeight."]
                    [(format "Score {} now weighs a raw single share: {}." [score-id flag])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_SetSingleShareWeight score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|EnableDebBoost:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Enable deb-boost on a score (irreversible)." "Executes via TS02-C3.AQP-SCR|C_EnableDebBoost."]
                    [(format "Score {} deb-boost enabled." [score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_EnableDebBoost score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|LockScoreDrift:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Permanently mark a score drift-proof (irreversible)." "Executes via TS02-C3.AQP-SCR|C_LockScoreDrift."]
                    [(format "Score {} drift-locked: {} -> true. It then refuses deb-boost and any boost-class link, for good."
                        [score-id (ref-SCR::UR_SCR|ScoreDriftLocked score-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_LockScoreDrift score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueTriplet:object{OuronetInfoV4.ClientInfo}
        (patron:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Bundle three scores into one triplet (T|bronze|silver|golden)." "Executes via TS02-C3.AQP-SCR|C_IssueTriplet."]
                    [(format "Triplet issued from {} / {} / {}." [bronze-score-id silver-score-id golden-score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueTriplet silver-score-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueSingleScoreModel:object{OuronetInfoV4.ClientInfo}
        (patron:string model-name:string score-class:integer collectable-id:string precision:integer nonces:[integer] nonce-score-values:[decimal])
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Define a SINGLE score-entity model." "Executes via TS02-C3.AQP-SCR|C_IssueSingleScoreModel."]
                    [(format "Single score model '{}' defined (class {})." [model-name score-class])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScoreModel "AQP-SCR|C_IssueSingleScoreModel" patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|CombineTripletScoreModel:object{OuronetInfoV4.ClientInfo}
        (patron:string model-name:string bronze-model-id:string silver-model-id:string golden-model-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Combine three SINGLE models into a TRIPLET model." "Executes via TS02-C3.AQP-SCR|C_CombineTripletScoreModel."]
                    [(format "Triplet score model '{}' combined." [model-name])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_CombineTripletModel patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueScoreFromModel:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string model-id:string agency-name:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Issue a score/triplet entity conforming to a model." "Executes via TS02-C3.AQP-SCR|C_IssueScoreFromModel."]
                    [(format "Entity '{}' issued from model {} for {}." [agency-name model-id owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScoreModel "AQP-SCR|C_IssueScoreFromModel" patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueSemiFungibleScoreDefinition:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Write Semi-Fungible score definition rows (one per nonce)." "Executes via TS02-C3.AQP-SCR|C_IssueSemiFungibleScoreDefinition."]
                    [(format "Wrote {} SF score-definition rows on score {}." [(length nonces) score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueSemiFungibleScoreDefinition score-id nonces)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueNonFungibleScoreDefinition:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string dpnf-id:string trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Write Non-Fungible trait-score definition rows (one per trait)." "Executes via TS02-C3.AQP-SCR|C_IssueNonFungibleScoreDefinition."]
                    [(format "Wrote {} NF trait-score rows on score {}." [(length trait-keys) score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueNonFungibleScoreDefinition score-id trait-keys)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueNonFungibleSetScoreDefinition:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Write Non-Fungible SET score definition rows (one per nonce-class)." "Executes via TS02-C3.AQP-SCR|C_IssueNonFungibleSetScoreDefinition."]
                    [(format "Wrote {} NF set score-definition rows on score {}." [(length dpnf-nonce-classes) score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueNonFungibleSetScoreDefinition score-id dpnf-nonce-classes)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-name:string asset-id:string aqp-class:integer)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a new staking pool over an asset." "Executes via TS02-C3.AQP-POOL|C_Issue."]
                    [(format "Pool '{}' created over asset {} (class {})." [pool-name asset-id aqp-class])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_Issue [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-AQP::URCi_IssueStoa))
                    [])
            )
        ))
    (defun INFO_AQP-POOL|AddScore:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Assign a score to the pool's first free slot." "Executes via TS02-C3.AQP-POOL|C_AddScore."]
                    [(format "Score {} added to pool {}." [score-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_AddScore [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|RevokeScore:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Clear a score from its pool slot." "Executes via TS02-C3.AQP-POOL|C_RevokeScore."]
                    [(format "Score {} revoked from pool {}." [score-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_RevokeScore [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|EnablePoolStake:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Re-enable new stakes on a pool." "Executes via TS02-C3.AQP-POOL|C_EnablePoolStake."]
                    [(format "Pool {} staking enabled." [pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_SetPoolStake [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|DisablePoolStake:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Pause new stakes on a pool." "Executes via TS02-C3.AQP-POOL|C_DisablePoolStake."]
                    [(format "Pool {} staking disabled." [pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_SetPoolStake [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|SyncTrueFungibleAnchors:object{OuronetInfoV4.ClientInfo}
        (patron:string beneficiary-id:string dptf-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Repair a beneficiary's True-Fungible anchor slots after a stake."
                     "Full IGNIS shown: gas + per-anchor repair + sync-count stamp (reconstructed byte-for-byte)."
                     "Executes via TS02-C3.AQP-POOL|C_SyncTrueFungibleAnchors."]
                    [(format "TF anchors synced for {} on DPTF {}." [(ref-I|OURONET::OI|UC_ShortAccount beneficiary-id) dptf-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-AQP::URCi_SyncTrueFungibleAnchorsFull beneficiary-id dptf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|SyncSemiFungibleAnchors:object{OuronetInfoV4.ClientInfo}
        (patron:string beneficiary-id:string dpsf-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Repair a beneficiary's Semi-Fungible anchor slots after a stake."
                     "Full IGNIS shown: gas + per-anchor repair + sync-count stamp (reconstructed byte-for-byte)."
                     "Executes via TS02-C3.AQP-POOL|C_SyncSemiFungibleAnchors."]
                    [(format "SF anchors synced for {} on DPSF {}." [(ref-I|OURONET::OI|UC_ShortAccount beneficiary-id) dpsf-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-AQP::URCi_SyncCollectableAnchorsFull beneficiary-id dpsf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|SyncNonFungibleAnchors:object{OuronetInfoV4.ClientInfo}
        (patron:string beneficiary-id:string dpnf-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Repair a beneficiary's Non-Fungible anchor slots after a stake."
                     "Full IGNIS shown: gas + per-anchor repair + sync-count stamp (reconstructed byte-for-byte)."
                     "Executes via TS02-C3.AQP-POOL|C_SyncNonFungibleAnchors."]
                    [(format "NF anchors synced for {} on DPNF {}." [(ref-I|OURONET::OI|UC_ShortAccount beneficiary-id) dpnf-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-AQP::URCi_SyncCollectableAnchorsFull beneficiary-id dpnf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|StakeTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Stake a True-Fungible amount into the pool for a beneficiary."
                 "Executes via TS02-C3.AQP-POOL|CC_StakeTrueFungible."]
                [(format "Staked {} of {} into pool {} for {}." [amount dptf-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_TrueFungibleStakeFlow pool-id owner-id beneficiary-id dptf-id amount true))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-POOL|UnstakeTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Unstake a True-Fungible amount from the pool."
                 "Executes via TS02-C3.AQP-POOL|CC_UnstakeTrueFungible."]
                [(format "Unstaked {} of {} from pool {} for {}." [amount dptf-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_TrueFungibleStakeFlow pool-id owner-id beneficiary-id dptf-id amount false))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-POOL|StakeOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Stake whole Orto-Fungible nonces into the pool for a beneficiary."
                 "Executes via TS02-C3.AQP-POOL|CC_StakeOrtoFungible."]
                [(format "Staked {} nonces of {} into pool {} for {}." [(length nonces) dpof-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_OrtoFungibleStakeFlow pool-id owner-id beneficiary-id dpof-id nonces true))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-POOL|UnstakeOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Unstake whole Orto-Fungible nonces from the pool."
                 "Executes via TS02-C3.AQP-POOL|CC_UnstakeOrtoFungible."]
                [(format "Unstaked {} nonces of {} from pool {} for {}." [(length nonces) dpof-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_OrtoFungibleStakeFlow pool-id owner-id beneficiary-id dpof-id nonces false))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-POOL|StakeSpecialCustodial:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Stake sleeping (Z|) LP nonces under POOL CUSTODY — held until the lock matures."
                 "Scores and rewards still accrue to the beneficiary; release is permissionless once matured."
                 "Executes via TS02-C3.AQP-POOL|CCp_StakeSpecialCustodial."]
                [(format "Staked {} sleeping nonce(s) of {} into pool {} under custody for {}."
                    [(length nonces) dpof-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_OrtoFungibleStakeFlow pool-id owner-id beneficiary-id dpof-id nonces true))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-POOL|ReleaseSpecialCustodial:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string beneficiary-id:string dpof-id:string nonce:integer)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Release a MATURED custodial sleeping position — dissolve the batch, send the native asset to the staker."
                     "Permissionless once the lock has matured; refused before."
                     "Executes via TS02-C3.AQP-POOL|CCp_ReleaseSpecialCustodial."]
                    [(format "Released nonce {} of {} from pool {} to {}." [nonce dpof-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-FVT::URCi_ReleaseSpecialCustodial pool-id beneficiary-id dpof-id nonce))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [nonce])
            )
        ))
    (defun INFO_AQP-POOL|ReassignOrtoStakeBeneficiary:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner:string current-beneficiary:string
         new-beneficiary:string dpof-id:string nonce:integer)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Redirect who earns from an already-staked sleeping position — the owner and the position are unchanged."
                     "Requires the OWNER's signature — they decide who earns, as they did at the original stake."
                     "Executes via TS02-C3.AQP-POOL|CC_ReassignOrtoStakeBeneficiary."]
                    [(format "Nonce {} of {} in pool {} now earns for {} instead of {}." [nonce dpof-id pool-id (ref-I|OURONET::OI|UC_ShortAccount new-beneficiary) (ref-I|OURONET::OI|UC_ShortAccount current-beneficiary)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-FVT::URCi_ReassignOrtoStakeBeneficiary pool-id owner current-beneficiary new-beneficiary dpof-id nonce))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [nonce])
            )
        ))
    (defun INFO_AQP-POOL|ReassignCollectableStakeBeneficiary:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner:string current-beneficiary:string
         new-beneficiary:string collectable-id:string son:bool nonce:integer nonce-amount:integer)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Redirect who earns from an already-staked NFT/SFT — the owner and the position are unchanged."
                     "Requires the OWNER's signature — they decide who earns, as they did at the original stake."
                     "Executes via TS02-C3.AQP-POOL|CC_ReassignCollectableStakeBeneficiary."]
                    [(format "Nonce {} of {} in pool {} now earns for {} instead of {}." [nonce collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount new-beneficiary) (ref-I|OURONET::OI|UC_ShortAccount current-beneficiary)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-FVT::URCi_ReassignCollectableStakeBeneficiary pool-id owner current-beneficiary new-beneficiary collectable-id son nonce nonce-amount))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [nonce])
            )
        ))
    (defun INFO_AQP-POOL|ReassignTrueFungibleStakeBeneficiary:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner:string current-beneficiary:string
         new-beneficiary:string dptf-id:string amount:decimal)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Redirect who earns from an already-staked true-fungible position — the owner and the position are unchanged."
                     "Requires the OWNER's signature — they decide who earns, as they did at the original stake."
                     "Executes via TS02-C3.AQP-POOL|CC_ReassignTrueFungibleStakeBeneficiary."]
                    [(format "{} of {} in pool {} now earns for {} instead of {}." [amount dptf-id pool-id (ref-I|OURONET::OI|UC_ShortAccount new-beneficiary) (ref-I|OURONET::OI|UC_ShortAccount current-beneficiary)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-FVT::URCi_ReassignTrueFungibleStakeBeneficiary pool-id owner current-beneficiary new-beneficiary dptf-id amount))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [amount])
            )
        ))
    (defun INFO_AQP-POOL|StakeSemiFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer])
        (let ((ref-DPDC:module{DpdcV4} DPDC))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Stake Semi-Fungible collectable nonces (DPSF) into the pool for a beneficiary."
                     "Executes via TS02-C3.AQP-POOL|CC_StakeSemiFungibleCollectable."]
                    [(format "Staked {} DPSF nonces of {} into pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id true nonces
                            (ref-DPDC::UR_AccountNoncesSupplies owner-id collectable-id true nonces) true))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [(length nonces)])
            )
        ))
    (defun INFO_AQP-POOL|UnstakeSemiFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Unstake Semi-Fungible collectable nonces (DPSF) from the pool."
                 "Executes via TS02-C3.AQP-POOL|CC_UnstakeSemiFungibleCollectable."]
                [(format "Unstaked {} DPSF nonces of {} from pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id true nonces nonce-amounts false))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-POOL|StakeNonFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer])
        (let ((ref-DPDC:module{DpdcV4} DPDC))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Stake Non-Fungible collectable nonces (DPNF) into the pool for a beneficiary."
                     "Executes via TS02-C3.AQP-POOL|CC_StakeNonFungibleCollectable."]
                    [(format "Staked {} DPNF nonces of {} into pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id false nonces
                            (ref-DPDC::UR_AccountNoncesSupplies owner-id collectable-id false nonces) true))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [(length nonces)])
            )
        ))
    (defun INFO_AQP-POOL|UnstakeNonFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Unstake Non-Fungible collectable nonces (DPNF) from the pool."
                 "Executes via TS02-C3.AQP-POOL|CC_UnstakeNonFungibleCollectable."]
                [(format "Unstaked {} DPNF nonces of {} from pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id false nonces nonce-amounts false))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-POOL|BatchVacateTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-vacate one DPTF asset's owner-legs out of the pool."
                     "Executes via TS02-C3.AQP-POOL|CCp_BatchVacateTrueFungible."]
                    [(format "Batch-vacated {} legs of {} from pool {}." [(length legs) dptf-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchVacateTrueFungible pool-id dptf-id legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|BatchVacateOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-vacate one DPOF asset's owner nonce-legs out of the pool."
                     "Executes via TS02-C3.AQP-POOL|CCp_BatchVacateOrtoFungible."]
                    [(format "Batch-vacated {} nonce-legs of {} from pool {}." [(length legs) dpof-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchVacateOrtoFungible pool-id dpof-id legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|BatchVacateCollectables:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-vacate one collectable collection's owner nonce-legs out of the pool."
                     "Executes via TS02-C3.AQP-POOL|CCp_BatchVacateCollectables."]
                    [(format "Batch-vacated {} nonce-legs of {} (son={}) from pool {}." [(length legs) collectable-id son pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchVacateCollectables pool-id collectable-id son legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|BatchDrainTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-drain one DPTF asset's owner-legs out of the pool (score-free)."
                     "Executes via TS02-C3.AQP-POOL|CCp_BatchDrainTrueFungible."]
                    [(format "Batch-drained {} legs of {} from pool {}." [(length legs) dptf-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchDrainTrueFungible pool-id dptf-id legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|BatchDrainOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-drain one DPOF asset's owner nonce-legs out of the pool (score-free)."
                     "Executes via TS02-C3.AQP-POOL|CCp_BatchDrainOrtoFungible."]
                    [(format "Batch-drained {} nonce-legs of {} from pool {}." [(length legs) dpof-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchDrainOrtoFungible pool-id dpof-id legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|BatchDrainCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-drain one collectable collection's owner nonce-legs out of the pool (score-free)."
                     "Executes via TS02-C3.AQP-POOL|CCp_BatchDrainCollectable."]
                    [(format "Batch-drained {} nonce-legs of {} (son={}) from pool {}." [(length legs) collectable-id son pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchDrainCollectable pool-id collectable-id son legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|VacateTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Vacate every TrueFungible lane of a pool, for all owners."
                     "Executes via TS02-C3.AQP-POOL|CC_VacateTrueFungible."]
                    [(format "Vacated the TrueFungible side of Pool {}." [pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_VacateTrueFungible pool-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|VacateOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpof-id:string)
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Vacate ONE OrtoFungible satellite of a pool, for all owners."
                     "Executes via TS02-C3.AQP-POOL|CC_VacateOrtoFungible."]
                    [(format "Vacated OrtoFungible {} of Pool {}." [dpof-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_VacateOrtoFungible pool-id dpof-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|VacateSemiFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpsf-id:string)
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Vacate ONE semi-fungible collection of a pool, for all owners."
                     "Executes via TS02-C3.AQP-POOL|CC_VacateSemiFungible."]
                    [(format "Vacated SemiFungible {} of Pool {}." [dpsf-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_VacateSemiFungible pool-id dpsf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|VacateNonFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpnf-id:string)
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Vacate ONE non-fungible collection of a pool, for all owners."
                     "Executes via TS02-C3.AQP-POOL|CC_VacateNonFungible."]
                    [(format "Vacated NonFungible {} of Pool {}." [dpnf-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_VacateNonFungible pool-id dpnf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|FullVacate:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string
         tf-lanes:[object{AcquisitionSchemasV10.VCT|VacateTfLane}]
         of-lanes:[object{AcquisitionSchemasV10.VCT|VacateNonceLane}]
         coll-lanes:[object{AcquisitionSchemasV10.VCT|VacateNonceLane}]
         coll-son:bool)
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Fully vacate a pool in a single transaction (all assets, all owners)."
                     "Executes via TS02-C3.AQP-POOL|CC_FullVacate."]
                    [(format "Fully vacated pool {} ({} TF + {} OF + {} collectable lanes)."
                        [pool-id (length tf-lanes) (length of-lanes) (length coll-lanes)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_FullVacate pool-id tf-lanes of-lanes coll-lanes coll-son))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|FinalizeVacate:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Finalize a vacate — nuke employed scores, unfreeze FVTs, re-enable stake."
                     "Executes via TS02-C3.AQP-POOL|C_FinalizeVacate."]
                    [(format "Finalized vacate on pool {}." [pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VCT::URCi_FinalizeVacate)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|AbortVacate:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Abort an in-progress vacate (clear the in-progress flag; stake stays disabled)."
                 "Costs you nothing."
                 "Executes via TS02-C3.AQP-POOL|C_AbortVacate."]
                [(format "Aborted vacate on pool {}." [pool-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|UpdateScoreMultipliers:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Re-set a score's frozen, sleeping and hibernating multipliers."
                     "Refused while any frozen or sleeping position exists on the score."
                     "Executes via TS02-C3.AQP-POOL|CC_UpdateScoreMultipliers."]
                    [(format "Score {} multipliers set to frozen={} sleeping={} hibernated={}."
                        [score-id mx-frozen mx-sleeping mx-hibernated])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_UpdateScoreMultipliers [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|BackfillScoreSlice:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string beneficiaries:[string])
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Re-rate one slice of holders after a score was added to a pool."
                     "Order-independent and replay-safe — fire slices in parallel; a converged holder is a no-op."
                     "Executes via TS02-C3.AQP-POOL|CCp_BackfillScoreSlice."]
                    [(format "Re-rated {} holder(s) on score {} of pool {}." [(length beneficiaries) score-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                            (ref-AQP::URCi_BackfillScoreSlice beneficiaries [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [(length beneficiaries)])
            )
        ))
    (defun INFO_AQP-POOL|BeginScoreRevoke:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string slot-index:integer)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Begin revoking a score from a pool (phase 1/3 — vacate the slot, freeze the pool)."
                     "Then drain with Cp_DrainScoreSlice, and finish with CC_FinalizeScoreRevoke."
                     "Executes via TS02-C3.AQP-POOL|C_BeginScoreRevoke."]
                    [(format "Score {} vacated from slot {} of pool {}; pool frozen pending drain." [score-id slot-index pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_BeginScoreRevoke [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|DrainScoreSlice:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string accounts:[string])
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Drain one slice of holders' bases for a score being revoked (phase 2/3)."
                     "Order-independent and replay-safe — fire slices in parallel."
                     "Executes via TS02-C3.AQP-POOL|Cp_DrainScoreSlice."]
                    [(format "Drained {} holder(s) of score {} on pool {}." [(length accounts) score-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                            (ref-AQP::URCi_DrainScoreSlice accounts [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [(length accounts)])
            )
        ))
    (defun INFO_AQP-POOL|FinalizeScoreRevoke:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Finish revoking a score from a pool (phase 3/3 — cut the link, release the freeze)."
                     "Refused while any holder still carries a base for the score."
                     "Executes via TS02-C3.AQP-POOL|CC_FinalizeScoreRevoke."]
                    [(format "Score {} unlinked from pool {}." [score-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_FinalizeScoreRevoke [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-name:string owner-konto:string fvt-class:integer common-denominator:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a Farm / Vault / Treasury." "Executes via TS02-C3.AQP-FVT|C_Issue."]
                    [(format "FVT '{}' created (class {}) for {}." [fvt-name fvt-class owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-FVT::URCi_Issue owner-konto [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-FVT::URCi_IssueStoa))
                    [])
            )
        ))
    (defun INFO_AQP-FVT|RotateOwnership:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string new-owner-konto:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Transfer an FVT's owner-konto." "Executes via TS02-C3.AQP-FVT|C_RotateOwnership."]
                [(format "FVT {} ownership moved to {}." [fvt-id new-owner-konto])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_RotateOwnership fvt-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|Control:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Set an FVT's can-upgrade / can-change-owner flags." "Executes via TS02-C3.AQP-FVT|C_Control."]
                [(format "FVT {} control flags updated." [fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_Control fvt-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|SetCommonDenominator:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string common-denominator:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Set a farm's common-denominator (before any links)." "Executes via TS02-C3.AQP-FVT|C_SetCommonDenominator."]
                [(format "FVT {} common-denominator set to {}." [fvt-id common-denominator])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_SetCommonDenominator fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|SetMosaic:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string mosaic:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Toggle a farm's mosaic membership policy." "Executes via TS02-C3.AQP-FVT|C_SetMosaic."]
                [(format "FVT {} mosaic set to {}." [fvt-id mosaic])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_SetMosaic fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|RecomputeMemberCounts:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Recompute a farm's enabled/disabled member counters from its membership."
                     "Executes via TS02-C3.AQP-FVT|CC_RecomputeMemberCounts. Permissionless."]
                    [(format "FVT {} counters: {} enabled / {} disabled, {} links -- coherent: {}."
                        [fvt-id (ref-RPS::URC_FvtEnabledMemberCount fvt-id)
                         (at "disabled-count" (ref-RPS::UR_FVT-MC|Counts fvt-id))
                         (ref-RPS::UR_FVT|MemberLinkCount fvt-id)
                         (ref-RPS::URC_FvtMemberCountsCoherent fvt-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_RecomputeMemberCounts fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|LatchFarmTemplate:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Pin a farm's score template from its ONE enabled member."
                     "From here the farm admits, and re-enables, only scores of that shape. The ASSET is NOT pinned -- every member stakes a different LP."
                     "Reversible only via C_ClearFarmTemplate, which needs every member disabled first."]
                    [(format "Farm {}: latched={} enabled-members={}. Template would be taken from the single enabled member."
                        [fvt-id (ref-RPS::URC_FvtIzLatched fvt-id) (ref-RPS::URC_FvtEnabledMemberCount fvt-id)])
                     (if (ref-RPS::URC_FvtIzLatched fvt-id)
                         "Already latched -- clear the template first, which needs every member disabled."
                         (let
                             (
                                 (m:[string] (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
                             )
                             (if (!= (length m) 1)
                                 "Latching takes the template from the farm's ONE enabled member: add exactly one first."
                                 (if (at "boosted"
                                         (ref-RPS::URC_ScoreEntityTemplateFields
                                             (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id (at 0 m)) (at 0 m)))
                                     "WARNING: this exemplar carries a BOOST CLASS, so the farm will admit only BOOSTED scores. A pool operator cannot issue one -- C_IssueLiquidityScore has no boost parameter, and the link is made against a boost class somebody else owns. Latch on an unboosted exemplar if this farm is meant to take other people's pools."
                                     "This exemplar is unboosted, so any operator holding a matching LP score can register with this farm."))))]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_LatchFarmTemplate fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|ClearFarmTemplate:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Return a farm to unlatched, so a different exemplar can be pinned."
                     "Requires EVERY member disabled: clearing under live members would leave them admitted against a template that no longer exists."]
                    [(format "Farm {}: latched={} exemplar={} enabled-members={} (must be 0 to clear)."
                        [fvt-id (ref-RPS::URC_FvtIzLatched fvt-id) (ref-RPS::UR_FVT-TPL|ExemplarId fvt-id)
                         (ref-RPS::URC_FvtEnabledMemberCount fvt-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_ClearFarmTemplate fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|RegisterScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (let
                    (
                        (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Offer a score you OWN to a FARM."
                     "If you ARE the farm owner it is admitted in this same transaction; otherwise it becomes a PENDING registration the owner accepts with C_AdmitScoreEntity."
                     "Every admission gate runs HERE either way, so a pending row is already known to be admissible."]
                    [(format "Farm {} (latched={}): registering {} as {} -> {}."
                        [fvt-id (ref-RPS::URC_FvtIzLatched fvt-id) score-entity-id sa
                         (if (= executor (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                             "ADMITTED IMMEDIATELY (you own this farm)"
                             "PENDING the farm owner's admission")])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_RegisterScoreEntity fvt-id executor [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
                )
            )
        ))
    (defun INFO_AQP-FVT|AdmitScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: As the FARM OWNER, accept a standing registration."
                     "The gates re-run: between register and admit the score can have been linked elsewhere, or the farm re-latched."]
                    [(format "Farm {}: admitting {} registered by {}."
                        [fvt-id score-entity-id (ref-RPS::UR_FVT-PND|Registrant fvt-id score-entity-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_AdmitScoreEntity fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|RejectScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (let
                    (
                        (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                        (sr:string (ref-I|OURONET::OI|UC_ShortAccount
                                       (ref-RPS::UR_FVT-PND|Registrant fvt-id score-entity-id)))
                    )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: As the FARM OWNER, decline a standing registration and drop the pending row."
                     "NO admission gate runs: a rejection clears a row that grants nothing, and a registration that has since STOPPED qualifying is exactly the one most worth clearing."
                     "This is not a ban -- there is no deny-list, and the registrant may apply again at their own cost."]
                    [(format "Farm {}: declining {} (registered by {}); pending={}. Declined by {}."
                        [fvt-id score-entity-id sr
                         (ref-RPS::URC_FvtPendingExists fvt-id score-entity-id) sa])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_RejectScoreEntity fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
                )
            )
        ))
    (defun INFO_AQP-FVT|WithdrawScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (let
                    (
                        (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                        (sr:string (ref-I|OURONET::OI|UC_ShortAccount
                                       (ref-RPS::UR_FVT-PND|Registrant fvt-id score-entity-id)))
                    )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: As the REGISTRANT, withdraw your own standing registration."
                     "Without this a registration could only be cleared by a farm owner who may never answer -- and the row keeps the pair blocked, so you could not re-register the same score on the same farm."
                     "Only the account that REGISTERED the score may withdraw it, even if the score has since changed hands."]
                    [(format "Farm {}: withdrawing {} offered by {}; pending={}, you are {} -- {}."
                        [fvt-id score-entity-id sr
                         (ref-RPS::URC_FvtPendingExists fvt-id score-entity-id) sa
                         (if (= executor (ref-RPS::UR_FVT-PND|Registrant fvt-id score-entity-id))
                             "the registrant, so this will be accepted"
                             "NOT the registrant, so this will be refused")])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_WithdrawScoreEntity fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
                )
            )
        ))
    (defun INFO_AQP-FVT|SetSplitMode:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string split-mode:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Set a farm's reward-split mode (SPLIT|STAKED participation | SPLIT|TVL pool-size)." "Executes via TS02-C3.AQP-FVT|C_SetSplitMode."]
                    [(format "Farm {} reward-split mode: {} -> {}." [fvt-id (ref-RPS::UR_FVT|SplitMode fvt-id) split-mode])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_SetSplitMode fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|SetMinInjectAmount:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Set the per-injection floor on one reward lane (future injections only)." "Executes via TS02-C3.AQP-FVT|C_SetMinInjectAmount."]
                    [(format "Lane {} on FVT {} minimum inject: {} -> {}."
                        [reward-dptf-id fvt-id (ref-RPS::UR_FVT-RG|MinInjectAmount fvt-id reward-dptf-id) min-inject-amount])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_ToggleRewardLink fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|LatchStreamEligible:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Permanently latch an FVT as eligible for time-streamed injects (irreversible)." "Executes via TS02-C3.AQP-FVT|CC_LatchStreamEligible."]
                    [(format "FVT {} stream-eligible: {} -> true. Afterwards it admits only drift-locked members."
                        [fvt-id (ref-FVT::UR_FVT|StreamEligible fvt-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-FVT::URCi_LatchStreamEligible fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|AddScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Register a score (type 1) or triplet (type 3) on an FVT." "Executes via TS02-C3.AQP-FVT|C_AddScoreEntity."]
                [(format "Score-entity {} (type {}) registered on FVT {}." [score-entity-id score-entity-type fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_AddScoreEntity fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|ToggleScoreEntityLink:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-type:integer score-entity-id:string enabled:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Enable/disable a ScoreEntityLink on an FVT." "Executes via TS02-C3.AQP-FVT|C_ToggleScoreEntityLink."]
                [(format "FVT {} score-entity {} enabled={}." [fvt-id score-entity-id enabled])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_ToggleScoreEntityLink fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|IssueMultipletFamily:object{OuronetInfoV4.ClientInfo}
        (patron:string token-0-id:string token-1-id:string token-2-id:string ats-0-1-id:string ats-1-2-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Issue a chain-wide MultipletFamily reward ladder." "Executes via TS02-C3.AQP-FVT|C_IssueMultipletFamily."]
                    [(format "MultipletFamily issued: {} -> {} -> {}." [token-0-id token-1-id token-2-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-FVT::URCi_IssueMultipletFamily patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|IssueGenericEarningVault:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
        (let ((ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Stand up a complete earning Vault in one transaction -- score, pool, pool-score link, FVT entity, score admission and reward link."
                     "Executes via TS02-C3.AQP-FVT|C_IssueGenericEarningVault."]
                    [(format "Vault {}: stake {} to earn {}. Creates {}Score, {}Pool, {}Vault."
                        [vault-name stake-dptf-id reward-dptf-id vault-name vault-name vault-name])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                            (ref-TS02-C3::URCi_IssueGenericEarningVault owner-konto vault-name stake-dptf-id reward-dptf-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|AddRewardLink:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-ids:[string] segmentation:bool
         multiplet-family-id:string dominance-split:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Register a reward DPTF on an FVT." "Executes via TS02-C3.AQP-FVT|C_AddRewardLink."]
                [(if dominance-split
                    (format "DOMINANCE-SPLIT reward lane {} on FVT {} (below={} above={})."
                        [(at 0 reward-dptf-ids) fvt-id (at 1 reward-dptf-ids) (at 2 reward-dptf-ids)])
                    (format "Reward {} linked on FVT {} (family {})."
                        [(at 0 reward-dptf-ids) fvt-id multiplet-family-id])
                )]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_AddRewardLink fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|ToggleRewardLink:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string enabled:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Toggle a reward link's enabled flag." "Executes via TS02-C3.AQP-FVT|C_ToggleRewardLink."]
                [(format "FVT {} reward {} enabled={}." [fvt-id reward-dptf-id enabled])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_ToggleRewardLink fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|SetQualitySplit:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Set a MULTIPLET_BASE reward's quality-split mode + matrix." "Executes via TS02-C3.AQP-FVT|C_SetQualitySplit."]
                [(format "FVT {} reward {} quality-split mode={}." [fvt-id reward-dptf-id mode])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_SetQualitySplit fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|InjectStream:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Inject reward tokens as a linear time-stream over the given duration."
                 "Executes via TS02-C3.AQP-FVT|CC_InjectStream."]
                [(format "Streaming {} of {} into FVT {} over {}s." [amount reward-dptf-id fvt-id duration])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_InjectFull "AQP-FVT|CC_InjectStream" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-FVT|Inject:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Enforced-fresh single-tx inject (fixes all stale members first)."
                 "Executes via TS02-C3.AQP-FVT|CC_Inject."]
                [(format "Fresh-injected {} of {} into FVT {}." [amount reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_InjectFull "AQP-FVT|CC_Inject" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-FVT|InjectCurrent:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: LIGHT inject on the CURRENT divisor -- no stale scan, no fix phase."
                 "The caller is responsible for freshness: read URH_FvtStalePresentUsers off-chain\
                 \ and clear it with AQP-FVT|CCp_FvtFixSlice before calling."
                 "Executes via TS02-C3.AQP-FVT|CC_InjectCurrent."]
                [(format "Injected {} of {} into FVT {}." [amount reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_InjectFull "MTX-AQP|2|CC_Inject" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-FVT|InjectFinalize:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Finalize a paginated fresh inject (zero-stale gate, then inject)."
                 "Executes via TS02-C3.AQP-FVT|CC_InjectFinalize."]
                [(format "Finalized fresh inject of {} of {} into FVT {}." [amount reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_InjectFull "AQP-FVT|CC_InjectFinalize" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-FVT|InjectFixChunk:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Page the enforced-fresh FIX phase (up to `chunk` stale members)."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.AQP-FVT|CCp_InjectFixChunk."]
                [(format "Fixed up to {} stale members on FVT {} reward {}." [chunk fvt-id reward-dptf-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|UnstaleAll:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Owner mass deb-unstale (make injection-ready; no inject)."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.AQP-FVT|CCp_UnstaleAll."]
                [(format "Unstaled up to {} members on FVT {}." [chunk fvt-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|UnstaleMyScores:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-ids:[string])
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Self-service deb-unstale of your own scores across FVTs." "Executes via TS02-C3.AQP-FVT|CC_UnstaleMyScores."]
                    [(format "Unstaled your scores across {} FVTs." [(length fvt-ids)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-FVT::URCi_UnstaleMyScores patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|Collect:object{OuronetInfoV4.ClientInfo}
        (patron:string collector:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Collect your claimable reward from this FVT membership."
                 "Full IGNIS shown: payout transfer/ladder + any forced-fix penalty + gas (reconstructed byte-for-byte)."
                 "Executes via TS02-C3.AQP-FVT|CC_Collect."]
                [(format "Collected reward token {} from score-entity {}." [reward-dptf-id score-entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-RPSC::URCi_CollectFull patron collector fvt-id score-entity-type score-entity-id reward-dptf-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|SweepRevokeAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Single-tx re-score sweep retiring an employed anchor."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.AQP-FVT|CC_SweepRevokeAnchor."]
                [(format "Swept + retired anchor {}." [anchor-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|SweepBegin:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Open a paginated re-score sweep (freeze + swept-revoke + cursor)."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.AQP-FVT|CC_SweepBegin."]
                [(format "Opened sweep on anchor {}." [anchor-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|SweepRecomputeChunk:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-id:string chunk:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Page a re-score sweep (recompute the next `chunk` holders; final page unfreezes)."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.AQP-FVT|CCp_SweepRecomputeChunk."]
                [(format "Recomputed up to {} holders on anchor {}'s sweep." [chunk anchor-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|ClearPoolSweep:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Release a pool's sweep freeze once the outstanding work list is empty."
                     "Permissionless — anyone may finish the job; refused while either owner still has work."
                     "Executes via TS02-C3.AQP-FVT|CC_ClearPoolSweep."]
                    [(format "Sweep freeze lifted on pool {}." [pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-FVT::URCi_ClearPoolSweep [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|FvtFixSlice:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string accounts:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Fix one explicit slice of deb-stale FVT members (parallel-safe)."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.AQP-FVT|CCp_FvtFixSlice."]
                [(format "Fixed up to {} stale member(s) on FVT {}." [(length accounts) fvt-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length accounts)])
        )
    )
    (defun INFO_AQP-DSA|DefineDelegationVault:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string model-id:string unit-score:integer)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Bind a class-0 FVT as a DSA delegation vault." "Executes via TS02-C3.AQP-DSA|C_DefineDelegationVault."]
                    [(format "FVT {} bound as delegation vault (model {})." [fvt-id model-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_DefineDelegationVault patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|OpenAgency:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string pool-id:string score-entity-id:string fee-per-mille:integer collectable-id:string stake-nonces:[integer])
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Open a delegation agency (admit + operator-stake + terminal gate)."
                     "Base IGNIS shown; the operator collateral stake adds its legs at execution."
                     "Executes via TS02-C3.AQP-DSA|CC_OpenAgency."]
                    [(format "Agency {} opened on vault {} (fee {} per-mille)." [score-entity-id fvt-id fee-per-mille])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_OpenAgency patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|IssueAgency:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string agency-name:string fee-per-mille:integer
         stake-nonces:[integer] stake-amounts:[integer])
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Issue a delegation agency END TO END -- pool, three scores, three"
                     "employments, then admit + operator-stake + the terminal open gate."
                     "ALL FIVE BILLED LEGS ARE INCLUDED; the operator stake adds its own at execution."
                     "Executes via TS02-C3.AQP-DSA|CC_IssueAgency."]
                    [(format "Agency {} issued on vault {} (fee {} per-mille)."
                        [agency-name fvt-id fee-per-mille])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_IssueAgency patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|CloseAgency:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Close a delegation agency -- it stops admitting and stops earning."
                     "Executes via TS02-C3.AQP-DSA|C_CloseAgency."]
                    [(format "Agency {} closed on vault {}." [score-entity-id fvt-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                            (ref-DSA::URCi_OpenAgency patron [score-entity-id])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|ReopenAgency:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string fee-per-mille:integer
         display-name:string stake-nonces:[integer] stake-amounts:[integer])
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Reopen a closed delegation agency -- re-enable plus the stake leg."
                     "Base IGNIS shown; the operator collateral re-stake adds its legs at execution."
                     "Executes via TS02-C3.AQP-DSA|CC_ReopenAgency."]
                    [(format "Agency {} reopened on vault {} (fee {} per-mille)."
                        [score-entity-id fvt-id fee-per-mille])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                            (ref-DSA::URCi_OpenAgency patron [score-entity-id])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|RecomputeCapture:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Recompute an agency's capture (permissionless; preserves oracle-ts)." "Executes via TS02-C3.AQP-DSA|C_RecomputeCapture."]
                    [(format "Agency {} capture recomputed on vault {}." [score-entity-id fvt-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_RecomputeCapture patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|SetOracleAuth:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string oracle-guard:guard)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Authorize the delegated oracle key + arm the capture expiry." "Executes via TS02-C3.AQP-DSA|C_SetOracleAuth."]
                    [(format "Oracle authority set on vault {}." [fvt-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_SetOracleAuth patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|OracleWrite:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Oracle writes an agency's daily {nodes, uptime} + recomputes its capture." "Executes via TS02-C3.AQP-DSA|C_OracleWrite."]
                    [(format "Oracle wrote nodes {} / uptime {} for agency {}." [nodes uptime score-entity-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_OracleWrite patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|ToggleExternalOracle:object{OuronetInfoV4.ClientInfo}
        (on:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Flip the SINGULAR GLOBAL external-oracle switch for ALL agencies (governance)."
                 "Master-signed governance action — no gas."
                 "Executes via TS02-C3.AQP-DSA|A_ToggleExternalOracle."]
                [(format "Global external-oracle switch set to {}." [on])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|SetOracleValidity:object{OuronetInfoV4.ClientInfo}
        (seconds:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Set the GLOBAL oracle-validity window (freshness horizon; governance)."
                 "Master-signed governance action — no gas."
                 "Executes via TS02-C3.AQP-DSA|A_SetOracleValidity."]
                [(format "Global oracle-validity window set to {} seconds." [seconds])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|WithdrawRoyalty:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Withdraw the whole royalty pool to the FVT owner."
                     "Full IGNIS shown: gas + custody move (reconstructed from the live royalty balance)."
                     "Executes via TS02-C3.AQP-DSA|C_WithdrawRoyalty."]
                    [(format "Royalty pool of reward {} on FVT {} withdrawn to owner." [reward-dptf-id fvt-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-DSA::URCi_WithdrawRoyaltyFull patron fvt-id reward-dptf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|BurnRoyalty:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Burn the whole royalty pool."
                     "Full IGNIS shown: gas + custody burn (reconstructed from the live royalty balance)."
                     "Executes via TS02-C3.AQP-DSA|C_BurnRoyalty."]
                    [(format "Royalty pool of reward {} on FVT {} burned." [reward-dptf-id fvt-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-DSA::URCi_BurnRoyaltyFull patron fvt-id reward-dptf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|FuelRoyalty:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string swpair:string)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Fuel a swap pair with the whole royalty pool (no LP mint)."
                     "Full IGNIS shown: gas + custody fuel (reconstructed from the live royalty balance)."
                     "Executes via TS02-C3.AQP-DSA|C_FuelRoyalty."]
                    [(format "Royalty pool of reward {} on FVT {} fueled into {}." [reward-dptf-id fvt-id swpair])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-DSA::URCi_FuelRoyaltyFull patron fvt-id reward-dptf-id swpair))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|SetAgencyFee:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Change a delegation agency's operator fee (reprices only future injects)." "Executes via TS02-C3.AQP-DSA|C_SetAgencyFee."]
                    [(format "Agency {} fee set to {} per-mille." [score-entity-id fee-per-mille])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_SetAgencyFee patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|SetAgencyAdminName:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string admin-name:string)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Set the administrative name this vault displays for an agency (vault owner only)." "Executes via TS02-C3.AQP-DSA|C_SetAgencyAdminName."]
                    [(if (= admin-name BAR)
                        (format "Agency {} administrative name CLEARED -- the operator's own name shows again." [score-entity-id])
                        (format "Agency {} will display as {}; the operator's own name is unchanged." [score-entity-id admin-name]))]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_SetAgencyAdmin patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|SetAgencySlots:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string slot-limit:integer topup-pct:integer)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (unit:decimal (dec (ref-DSA::UR_DSA-TMP|UnitScore fvt-id)))
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Declare an agency's admission limit (agency operator only)." "Executes via TS02-C3.AQP-DSA|C_SetAgencySlots."]
                    [(if (= slot-limit 0)
                        (format "Agency {} admission limit CLEARED -- no cap; it earns on min(stake, attested nodes)." [score-entity-id])
                        (format "Agency {} admits up to {} base score ({} units + {}% of one unit)."
                            [score-entity-id
                             (+ (* (dec slot-limit) unit) (/ (* (dec topup-pct) unit) 100.0))
                             slot-limit topup-pct]))]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_SetAgencyAdmin patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-MTX|2Inject:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: 2-step enforced-fresh inject (spike fallback for CC_Inject on vault/treasury)."
                 "Executes via TS02-C3.MTX-AQP|2|CC_Inject."]
                [(format "2-step fresh-injected {} of {} into FVT {}." [amount reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_InjectFull "MTX-AQP|2|CC_Inject" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-MTX|2SweepRevokeAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: 2-step paginated sweep retiring an employed anchor (spike fallback for CC_SweepRevokeAnchor)."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.MTX-AQP|2|CC_SweepRevokeAnchor."]
                [(format "2-step swept + retired anchor {}." [anchor-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-EVCT|EvictMultiRewards:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        (let
            (
                (ref-EVCT:module{AcquisitionRewardEvictionV5} AQP-EVCT)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict one slice of this FVT's outstanding rewards to their beneficiaries."
                 "You are paying the IGNIS for collects the beneficiaries would otherwise pay themselves."
                 "Executes via TS02-C3.AQP-EVCT|CCp_EvictMultiRewards."]
                [(format "Evicted {} reward leg(s) on FVT {}." [(length beneficiaries) fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-EVCT::URCi_EvictMultiRewards patron fvt-id beneficiaries
                        score-entity-types score-entity-ids reward-dptf-ids))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-EVCT|EvictSingleReward:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string beneficiary:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (let
            (
                (ref-EVCT:module{AcquisitionRewardEvictionV5} AQP-EVCT)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict ONE reward leg to its beneficiary."
                 "One leg per transaction — the transaction count is the leg count, and no single one can exceed the gas limit."
                 "Executes via TS02-C3.AQP-EVCT|CC_EvictSingleReward."]
                [(format "Evicted {} on FVT {} to {}." [reward-dptf-id fvt-id beneficiary])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-EVCT::URCi_EvictSingleReward patron fvt-id beneficiary
                        score-entity-type score-entity-id reward-dptf-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-EVCT|AdminEvictSingleReward:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string beneficiary:string reward-dptf-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict ONE reward leg as the Ouronet administrator."
                 "Gasless admin path — costs you nothing. Requires the admin keyset AND FVT ownership."
                 "Executes via TS02-C3.AQP-EVCT|AA_EvictSingleReward."]
                [(format "Evicted {} on FVT {} to {} (gasless)." [reward-dptf-id fvt-id beneficiary])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-EVCT|FullEvictRewards:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        (let
            (
                (ref-EVCT:module{AcquisitionRewardEvictionV5} AQP-EVCT)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict EVERY outstanding reward on this FVT in one transaction."
                 "Small FVTs only — the node gas meter is the real ceiling, and this scans before it pays."
                 "Executes via TS02-C3.AQP-EVCT|CC_FullEvictRewards."]
                [(format "Evicted every outstanding reward leg on FVT {}." [fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-EVCT::URCi_FullEvictRewards patron fvt-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-EVCT|AdminEvictMultiRewards:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string beneficiaries:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict one slice of this FVT's rewards as the Ouronet administrator."
                 "Gasless admin path — costs you nothing. Requires the admin keyset AND FVT ownership."
                 "Executes via TS02-C3.AQP-EVCT|AAp_EvictMultiRewards."]
                [(format "Evicted {} reward leg(s) on FVT {} (gasless)." [(length beneficiaries) fvt-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-EVCT|AdminFullEvictRewards:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict EVERY outstanding reward on this FVT as the Ouronet administrator."
                 "Gasless admin path — costs you nothing. Requires the admin keyset AND FVT ownership."
                 "Executes via TS02-C3.AQP-EVCT|AA_FullEvictRewards."]
                [(format "Evicted every outstanding reward leg on FVT {} (gasless)." [fvt-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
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
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
        (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK) (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
            (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
                (with-capability (GOV|AQP_BOOT_ADMIN)
                    (let
                        (
                            (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                            (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
            (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
                (with-capability (GOV|AQP_BOOT_ADMIN)
                    (let
                        (
                            (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                            (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
        (let ((ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3))
            (ref-TS02-C3::AQP-FVT|C_IssueGenericEarningVault
                patron owner-konto vault-name stake-dptf-id reward-dptf-id)
        ))
)


;; ===== 2_CITIZEN/Stage_Z/03_DSP+.pact ==============================
;; DispenserV13: already deployed and unchanged -- see LIVE_INTERFACES

(module DSP GOV
    (implements OuronetPolicyV2)
    (implements DispenserV13)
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
    (defun URC_OuroEmissionRecorded:bool (day:integer)
        (with-default-read OuroEmission (int-to-str 10 day)
            { "day" : 0 } { "day" := d } (!= d 0))
    )
    (defun URC_OuroEmissionFirstUnsettled:integer ()
        (let*
            (
                (ls:integer (URC_OuroEmissionLastSettled))
                (hi:integer (URC_OuroEmissionLastMinted))
            )
            (if (> (+ 1 ls) hi)
                0
                (fold
                    (lambda (acc:integer d:integer)
                        (if (!= acc 0)
                            acc
                            (if (and (URC_OuroEmissionRecorded d) (not (URC_OuroEmissionSettled d)))
                                d
                                acc)))
                    0
                    (enumerate (+ 1 ls) hi)))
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
                (let*
                    (
                        (ls:integer (URC_OuroEmissionLastSettled))
                        (hi:integer (URC_OuroEmissionLastMinted))
                    )
                    (if (> (+ 1 ls) hi)
                        ls
                        (fold
                            (lambda (acc:integer d:integer)
                                (if (!= acc (- d 1))
                                    acc
                                    (if (or (not (URC_OuroEmissionRecorded d))
                                            (URC_OuroEmissionSettled d))
                                        d
                                        acc)))
                            ls
                            (enumerate (+ 1 ls) hi)))) })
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
    (defun AA_OuroMinterStageTwoLeg:string (day:integer leg:integer fresh:bool)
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
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                                (if fresh
                                    (ref-TS02-C3::AQP-FVT|CC_InjectCurrent
                                        GASLESS-PATRON dispenser target rt amount)
                                    (ref-TS02-C3::AQP-FVT|CC_Inject
                                        GASLESS-PATRON dispenser target rt amount)))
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
            (if (and (= 0 (length m)) (= 0 (URC_OuroEmissionFirstUnsettled)))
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
                        (day:integer (URC_OuroEmissionFirstUnsettled))
                    )
                    (map
                        (lambda (leg:integer) (AA_OuroMinterStageTwoLeg day leg false))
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
                        [day (at "amount" (UR_OuroEmissionDay day))
                         (length (URC_OuroEmissionOutstanding day))])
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
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
    (defun AA_CustodiansDrainStep:string (fvt-id:string fresh:bool)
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
                                                (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                                            )
                                            (if fresh
                                                (ref-TS02-C3::AQP-FVT|CC_InjectCurrent
                                                    GASLESS-PATRON CST1|SC_NAME fvt-id ouro amount)
                                                (ref-TS02-C3::AQP-FVT|CC_Inject
                                                    GASLESS-PATRON CST1|SC_NAME fvt-id ouro amount))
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
    (defun URC_IgnisDistributionRecorded:bool (day:integer)
        (with-default-read IgnisDistribution (int-to-str 10 day)
            { "day" : 0 } { "day" := d } (!= d 0))
    )
    (defun URC_IgnisDistributionFirstUnsettled:integer ()
        (let*
            (
                (ls:integer (URC_IgnisDistributionLastSettled))
                (hi:integer (URC_IgnisDistributionLastRecorded))
            )
            (if (> (+ 1 ls) hi)
                0
                (fold
                    (lambda (acc:integer d:integer)
                        (if (!= acc 0)
                            acc
                            (if (and (URC_IgnisDistributionRecorded d) (not (URC_IgnisDistributionSettled d)))
                                d
                                acc)))
                    0
                    (enumerate (+ 1 ls) hi)))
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
                (let*
                    (
                        (ls:integer (URC_IgnisDistributionLastSettled))
                        (hi:integer (URC_IgnisDistributionLastRecorded))
                    )
                    (if (> (+ 1 ls) hi)
                        ls
                        (fold
                            (lambda (acc:integer d:integer)
                                (if (!= acc (- d 1))
                                    acc
                                    (if (or (not (URC_IgnisDistributionRecorded d))
                                            (URC_IgnisDistributionSettled d))
                                        d
                                        acc)))
                            ls
                            (enumerate (+ 1 ls) hi)))) })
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
    (defun AA_IgnisDistributorLeg:string (day:integer leg:integer fresh:bool)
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
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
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
                                (if fresh
                                    (ref-TS02-C3::AQP-FVT|CC_InjectCurrent
                                        GASLESS-PATRON dalos-sc target rt amount)
                                    (ref-TS02-C3::AQP-FVT|CC_Inject
                                        GASLESS-PATRON dalos-sc target rt amount)))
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
            (if (and (= 0 (length r)) (= 0 (URC_IgnisDistributionFirstUnsettled)))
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
                        (day:integer (URC_IgnisDistributionFirstUnsettled))
                    )
                    (map
                        (lambda (leg:integer) (AA_IgnisDistributorLeg day leg false))
                        [ IGNIS-DIST-LEG|CUSTODIANS
                          IGNIS-DIST-LEG|SNAKES
                          IGNIS-DIST-LEG|COMPANYSHARES
                          IGNIS-DIST-LEG|FARM
                          IGNIS-DIST-LEG|SUBSIDIARY
                          IGNIS-DIST-LEG|AUTOSTAKE ])
                    (format
                        "IgnisDistributor day {} complete -- {} IGNIS distributed, {} leg(s)\
                        \ outstanding"
                        [day (at "amount" (UR_IgnisDistributionDay day))
                         (length (URC_IgnisDistributionOutstanding day))])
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
    (defun URC_VestaEmissionRecorded:bool (day:integer)
        (with-default-read VestaEmission (int-to-str 10 day)
            { "day" : 0 } { "day" := d } (!= d 0))
    )
    (defun URC_VestaEmissionFirstUnsettled:integer ()
        (let*
            (
                (ls:integer (URC_VestaEmissionLastSettled))
                (hi:integer (URC_VestaEmissionLastRecorded))
            )
            (if (> (+ 1 ls) hi)
                0
                (fold
                    (lambda (acc:integer d:integer)
                        (if (!= acc 0)
                            acc
                            (if (and (URC_VestaEmissionRecorded d) (not (URC_VestaEmissionSettled d)))
                                d
                                acc)))
                    0
                    (enumerate (+ 1 ls) hi)))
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
                (let*
                    (
                        (ls:integer (URC_VestaEmissionLastSettled))
                        (hi:integer (URC_VestaEmissionLastRecorded))
                    )
                    (if (> (+ 1 ls) hi)
                        ls
                        (fold
                            (lambda (acc:integer d:integer)
                                (if (!= acc (- d 1))
                                    acc
                                    (if (or (not (URC_VestaEmissionRecorded d))
                                            (URC_VestaEmissionSettled d))
                                        d
                                        acc)))
                            ls
                            (enumerate (+ 1 ls) hi)))) })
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
    (defun AA_VestaMinterLeg:string (day:integer leg:integer fresh:bool)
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
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (l:object{VestaEmissionLeg|Schema} (UR_VestaEmissionLeg day leg))
                    )
                    (let
                        (
                            (rt:string (at "rt-id" l))
                            (amount:decimal (at "amount" l))
                            (target:string (at "target" l))
                        )
                        (if fresh
                            (ref-TS02-C3::AQP-FVT|CC_InjectCurrent
                                GASLESS-PATRON DSP1|SC_NAME target rt amount)
                            (ref-TS02-C3::AQP-FVT|CC_Inject
                                GASLESS-PATRON DSP1|SC_NAME target rt amount))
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
            (if (and (= 0 (length r)) (= 0 (URC_VestaEmissionFirstUnsettled)))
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
                        (day:integer (URC_VestaEmissionFirstUnsettled))
                        (n:integer (length (UR_VestaEmissionLegs (URC_VestaEmissionLastRecorded))))
                    )
                    (map
                        (lambda (leg:integer) (AA_VestaMinterLeg day leg false))
                        (enumerate 1 n))
                    (format
                        "VestaMinter day {} complete -- {} PVESTA minted, {} leg(s) outstanding"
                        [day (at "amount" (UR_VestaEmissionDay day))
                         (length (URC_VestaEmissionOutstanding day))])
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

;; ===== 2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact ==
(namespace "ouronet-ns")
;; OUiFourteenV3: already deployed and unchanged -- see LIVE_INTERFACES

(module O-UI-FOURTEEN GOV
    (implements OUiFourteenV3)
    (defconst GOV|MD_O-UI-FOURTEEN          (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_FOURTEEN_ADMIN)))
    (defcap GOV|O_UI_FOURTEEN_ADMIN ()      (enforce-guard GOV|MD_O-UI-FOURTEEN))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )
    (defconst CT_14_SCORE_KINDS:[string] ["lp" "dptf" "dpof" "dpsf" "dpnf"])
    (defun URC_14|ScoreKind:string (score-class:integer)
        (if (and (>= score-class 0) (< score-class (length CT_14_SCORE_KINDS)))
            (at score-class CT_14_SCORE_KINDS)
            "unknown")
    )
    (defun URC_14|PoolLabel:string (pool-id:string)
        (let ((ref-U|LST:module{StringProcessorV2} U|LST))
            (at 0 (ref-U|LST::UC_SplitString "-" pool-id))
        )
    )
    (defun URC_14|ScoreDefinition:object (score-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (let
                (
                    (triplet-id:string (ref-SCR::UR_SCR|ScoreTripletId score-id))
                    (aqpool:string (ref-SCR::UR_SCR|ScoreAqpoolLink score-id))
                )
                {"score-id"        : score-id
                ,"label"           : (URC_14|PoolLabel score-id)
                ,"owner"           : (ref-SCR::UR_SCR|ScoreOwnerKonto score-id)
                ,"score-class"     : (ref-SCR::UR_SCR|ScoreClass score-id)
                ,"kind"            : (URC_14|ScoreKind (ref-SCR::UR_SCR|ScoreClass score-id))
                ,"precision"       : (ref-SCR::UR_SCR|ScorePrecision score-id)
                ,"fvt-link"        : (ref-SCR::UR_SCR|ScoreFvtLink score-id)
                ,"boost-class-link": (ref-SCR::UR_SCR|ScoreBoostClassLink score-id)
                ,"boost-link"      : (ref-SCR::UR_SCR|ScoreBoostLink score-id)
                ,"lp-denominator"  : (ref-SCR::UR_SCR|ScoreLpDenominator score-id)
                ,"deb-boost"       : (ref-SCR::UR_SCR|ScoreDebBoost score-id)
                ,"in-triplet"      : (ref-SCR::UR_SCR|ScoreTriplet score-id)
                ,"triplet-id"      : triplet-id
                ,"true-triplet"    : (if (ref-SCR::URC_TripletExists triplet-id)
                                         (ref-SCR::UR_SCR|TripletTrueTriplet triplet-id)
                                         false)
                ,"aqpool-link"     : aqpool
                ,"asset-id"        : (if (= aqpool (ref-U|CT::CT_BAR))
                                         (ref-U|CT::CT_BAR)
                                         (ref-AQP::UR_AQP|PoolAssetId aqpool))
                ,"fvt-class"       : (if (= (ref-SCR::UR_SCR|ScoreFvtLink score-id)
                                            (ref-U|CT::CT_BAR))
                                         -1
                                         (ref-RPS::UR_FVT|FvtClass
                                             (ref-SCR::UR_SCR|ScoreFvtLink score-id)))
                ,"total-base"      : (ref-SCR::UR_SCR|ScoreTotalBaseScore score-id)
                ,"total-deb"       : (ref-SCR::UR_SCR|ScoreTotalDebScore score-id)
                ,"holders"         : (ref-SCR::UR_SCR|ScoreNzsCount score-id)}
            )
        )
    )
    (defun URC_14|TripletRungs:[string] (triplet-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (if (ref-SCR::URC_TripletExists triplet-id)
                [(ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id)
                 (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id)
                 (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id)]
                [])
        )
    )
    (defun URH_14|AllScoreEntities:[object] ()
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (map (lambda (s:string)
                     (let ((def:object (URC_14|ScoreDefinition s)))
                         (+ def {"rungs": (URC_14|TripletRungs (at "triplet-id" def))})))
                 (ref-SCR::URH_SCR|AllScoreIds))
        )
    )
    (defun URC_14|MyScoreInPool:object (account:string pool-id:string score-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
            )
            (let
                (
                    (base:decimal (ref-SCR::UR_U-SCR|UserScoreBaseScore account pool-id score-id))
                    (boost:decimal (ref-SCR::UR_U-SCR|UserScoreBoostedScore account pool-id score-id))
                    (deb:decimal (ref-SCR::UR_U-SCR|UserScoreDebScore account pool-id score-id))
                )
                (+ (URC_14|ScoreDefinition score-id)
                   {"pool-id"        : pool-id
                   ,"pool-label"     : (URC_14|PoolLabel pool-id)
                   ,"base"           : base
                   ,"boost"          : boost
                   ,"final"          : deb
                   ,"deb-multiplier" : (if (> (+ base boost) 0.0)
                                           (/ deb (+ base boost))
                                           1.0)
                   ,"rungs"          : (URC_14|TripletRungs
                                           (ref-SCR::UR_SCR|ScoreTripletId score-id))
                   ,"needs-sync"     : (ref-SCR::URC_U-SCR|UserScoreDebStale account pool-id score-id)})
            )
        )
    )
    (defun URC_14|ScoreEntityFull:object (account:string pool-id:string score-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (+ (URC_14|MyScoreInPool account pool-id score-id)
               {
                "can-upgrade"       : (ref-SCR::UR_SCR|ScoreCanUpgrade score-id)
               ,"can-change-owner"  : (ref-SCR::UR_SCR|ScoreCanChangeOwner score-id)
               ,"i-am-owner"        : (= account (ref-SCR::UR_SCR|ScoreOwnerKonto score-id))
               ,"boost-link"        : (ref-SCR::UR_SCR|ScoreBoostLink score-id)
               ,"total-boosted"     : (ref-SCR::UR_SCR|ScoreTotalBoostedScore score-id)
               ,"vacate-generation" : (ref-SCR::UR_SCR|ScoreVacateGeneration score-id)
               ,"my-share-promille" : (let
                                          (
                                              (mine:decimal (ref-SCR::UR_U-SCR|UserScoreDebScore
                                                                account pool-id score-id))
                                              (whole:decimal (ref-SCR::UR_SCR|ScoreTotalDebScore
                                                                score-id))
                                          )
                                          (if (> whole 0.0)
                                              (* 1000.0 (/ mine whole))
                                              -1.0))
               ,"account"           : account
               ,"bar"               : (ref-U|CT::CT_BAR)}
            )
        )
    )
    (defun URH_14|PoolForAsset:string (asset-id:string)
        (let*
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (hit:[string]
                    (filter (lambda (p:string) (= (ref-AQP::UR_AQP|PoolAssetId p) asset-id))
                            (ref-AQP::URH_AQP|AllPoolIds)))
            )
            (if (= (length hit) 0) (ref-U|CT::CT_BAR) (at 0 hit))
        )
    )
    (defun URH_14|PoolsForAsset:[string] (asset-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (filter (lambda (p:string) (= (ref-AQP::UR_AQP|PoolAssetId p) asset-id))
                    (ref-AQP::URH_AQP|AllPoolIds))
        )
    )
    (defun URC_14|LpFarmJoinProgress:object
        (account:string fvt-id:string lp-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (let*
                (
                    (bar:string (ref-U|CT::CT_BAR))
                    (latched:bool (ref-RPS::URC_FvtIzLatched fvt-id))
                    (buildable:bool (ref-FVT::URC_FarmTemplateBuildable fvt-id))
                    (tpl:object (if latched (ref-RPS::URC_FarmTemplateFields fvt-id) {}))
                    (owned:[object]
                        (filter (lambda (r:object) (= (at "owner" r) account))
                            (URH_14|AllScoreEntities)))
                    (ents:[object]
                        (distinct
                            (map (lambda (r:object)
                                (if (at "in-triplet" r)
                                    { "t": 3, "i": (at "triplet-id" r) }
                                    { "t": 1, "i": (at "score-id" r) }))
                                owned)))
                    (fits:[string]
                        (if (not latched) []
                            (map (lambda (r:object) (at "i" r))
                                (filter (lambda (r:object)
                                    (= tpl (ref-RPS::URC_ScoreEntityTemplateFields
                                                (at "t" r) (at "i" r))))
                                    ents))))
                    (mine-lp:bool
                        (= (ref-SWP::UR_OwnerKonto (ref-SWP::UR_GetLpSwpair lp-id)) account))
                    (pools:[string] (if mine-lp (URH_14|PoolsForAsset lp-id) []))
                    (joined:[object]
                        (fold (+) []
                            (map (lambda (pid:string)
                                (map (lambda (sid:string) { "s": sid, "p": pid })
                                    (filter (lambda (sid:string)
                                        (contains sid (ref-AQP::URC_PoolActiveScoreIds pid)))
                                        fits)))
                                pools)))
                    (registered:[object]
                        (filter (lambda (r:object)
                            (or (ref-RPS::URC_FvtPendingExists fvt-id (at "s" r))
                                (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id (at "s" r))))
                            joined))
                    (won:object
                        (if (> (length registered) 0) (at 0 registered)
                        (if (> (length joined) 0) (at 0 joined)
                            { "s": (if (> (length fits) 0) (at 0 fits) bar)
                            , "p": (if (> (length pools) 0) (at 0 pools) bar) })))
                    (sid:string (at "s" won))
                    (pid:string (at "p" won))
                    (lp-scoped:bool (> (length joined) 0))
                    (admitted:bool
                        (and lp-scoped (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id sid)))
                    (pending:bool
                        (and lp-scoped (ref-RPS::URC_FvtPendingExists fvt-id sid)))
                )
                { "latched"   : latched
                , "buildable" : buildable
                , "step"      : (if (or admitted pending) 4
                                (if (> (length joined) 0) 3
                                (if (> (length pools) 0) 2
                                (if (> (length fits) 0) 1 0))))
                , "score-id"  : sid
                , "pool-id"   : pid
                , "pending"   : pending
                , "admitted"  : admitted
                , "rival-scores" : (length fits)
                , "rival-pools"  : (length pools)
                , "owns-lp"      : mine-lp
                }
            )
        )
    )
    (defun URH_14|MyPoolIds:[string] (account:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (distinct
                (map (lambda (r:object) (at "pool-id" r))
                     (+ (+ (ref-AQP::URH_AQP|DptfStakesByBeneficiary account)
                           (ref-AQP::URH_AQP|DpofStakesByBeneficiary account))
                        (+ (ref-AQP::URH_AQP|DpsfStakesByBeneficiary account)
                           (ref-AQP::URH_AQP|DpnfStakesByBeneficiary account)))))
        )
    )
    (defun URH_14|MyScoreEntities:[object] (account:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (filter (lambda (r:object) (> (at "final" r) 0.0))
                (fold (+) []
                    (map (lambda (p:string)
                             (map (lambda (s:string) (URC_14|MyScoreInPool account p s))
                                  (ref-AQP::URC_PoolActiveScoreIds p)))
                         (URH_14|MyPoolIds account))))
        )
    )
)


;; ===== 2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact ===
(namespace "ouronet-ns")
;; OUiFifteenV2: already deployed and unchanged -- see LIVE_INTERFACES

(module O-UI-FIFTEEN GOV
    (implements OUiFifteenV2)
    (defconst GOV|MD_O-UI-FIFTEEN           (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_FIFTEEN_ADMIN)))
    (defcap GOV|O_UI_FIFTEEN_ADMIN ()       (enforce-guard GOV|MD_O-UI-FIFTEEN))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )
    (defun URC_15|OracleConfig:object ()
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            {"enabled-globally" : (ref-RPS::UR_ExternalOracle)
            ,"window-seconds"   : (ref-RPS::UR_OracleValidity)}
        )
    )
    (defun URC_15|EffectiveCapture:decimal (fvt-id:string score-entity-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (ref-RPS::URC_MemberEffectiveCapture fvt-id score-entity-id)
        )
    )
    (defun URC_15|AgencyPool:string (score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (let ((parts:[string] (ref-U|LST::UC_SplitString "|" score-entity-id)))
                (if (< (length parts) 2)
                    ""
                    (try "" (ref-SCR::UR_SCR|ScoreAqpoolLink (at 1 parts)))
                )
            )
        )
    )
    (defun URC_15|Agency:object (fvt-id:string agency:object)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-DSA:module{DsaV10} AQP-DSA)
                (see:string (at "score-entity-id" agency))
            )
            {"score-entity-id"          : see
            ,"operator-konto"           : (at "operator-konto" agency)
            ,"fee-per-mille"            : (at "fee-per-mille" agency)
            ,"nodes"                    : (at "nodes" agency)
            ,"uptime"                   : (at "uptime" agency)
            ,"capture-units-ideal"      : (ref-DSA::URC_CaptureUnits fvt-id see)
            ,"capture-weight-effective" : (URC_15|EffectiveCapture fvt-id see)
            ,"quintessence"             : (ref-DSA::URC_AgencyQuintessence see)
            ,"oracle-ts"                : (ref-RPS::UR_FVT-SEL|OracleTs fvt-id see)
            ,"pool-id"                  : (URC_15|AgencyPool see)}
        )
    )
    (defun URH_15|Vaults:[object] ()
        (let
            (
                (ref-DSA:module{DsaV10} AQP-DSA)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT)
            )
            (map
                (lambda (v:string)
                    (let ((u:integer (ref-DSA::UR_DSA-TMP|UnitScore v)))
                        {"fvt-id"       : v
                        ,"unit-score"   : u
                        ,"open-gate"    : (/ u 2)
                        ,"active"       : (ref-DSA::UR_DSA-TMP|Active v)
                        ,"oracle-on"    : (ref-FVT::UR_FVT|OracleOn v)
                        ,"agency-count" : (length (ref-DSA::URH_DSA|AgenciesOfVault v))}
                    )
                )
                (ref-DSA::URH_DSA|AllVaultIds)
            )
        )
    )
    (defun URH_15|AgenciesOfVault:[object] (fvt-id:string)
        (let
            (
                (ref-DSA:module{DsaV10} AQP-DSA)
            )
            (map (lambda (a:object) (URC_15|Agency fvt-id a))
                 (ref-DSA::URH_DSA|AgenciesOfVault fvt-id))
        )
    )
    (defun URH_15|MineToRun:[object] (operator:string)
        (let
            (
                (ref-DSA:module{DsaV10} AQP-DSA)
            )
            (map
                (lambda (a:object)
                    (let ((f:string (at "fvt-id" a)))
                        (+ {"fvt-id"       : f
                           ,"vault-active" : (ref-DSA::UR_DSA-TMP|Active f)}
                           (URC_15|Agency f (+ a {"operator-konto": operator})))
                    )
                )
                (ref-DSA::URH_DSA|AgenciesOfOperator operator)
            )
        )
    )
    (defun URH_15|MyDelegatedPools:[object] (account:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (map
                (lambda (r:object)
                    {"pool-id"   : (at "pool-id" r)
                    ,"dpsf-id"   : (at "dpsf-id" r)
                    ,"balance"   : (at "balance" r)
                    ,"score-ids" : (ref-AQP::URC_PoolActiveScoreIds (at "pool-id" r))}
                )
                (ref-AQP::URH_AQP|DpsfStakesByBeneficiary account)
            )
        )
    )
    (defun URH_15|Delegation:object (account:string)
        (let
            (
                (vaults:[object] (URH_15|Vaults))
            )
            {"vaults"             : vaults
            ,"agencies-by-vault"  : (map (lambda (v:object)
                                            {"fvt-id"   : (at "fvt-id" v)
                                            ,"agencies" : (URH_15|AgenciesOfVault (at "fvt-id" v))})
                                         vaults)
            ,"my-delegated-pools" : (URH_15|MyDelegatedPools account)
            ,"oracle"             : (URC_15|OracleConfig)}
        )
    )
)


