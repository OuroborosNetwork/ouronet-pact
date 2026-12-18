;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 1 of 1
;; This is STEP 1 of 1 in the full sequence (see Deploy/MANIFEST.md).
;; NOTHING precedes it.
;; 1 source file(s), 0 gas measured in the REPL gas model, 123,727 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact
;;
;; TOTAL: 0 interface(s), 1 module(s), 0 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact
;;      module     AQP-INFO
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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


