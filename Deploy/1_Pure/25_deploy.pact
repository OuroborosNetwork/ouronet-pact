;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 25 of 28
;; This is STEP 25 of 29 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-24 must have run first, including the init steps between deploys.
;; 2 source file(s), 27,355 gas measured in the REPL gas model, 179,375 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact
;;   1_SOVEREIGN/STAGE_02/3_Talos/05_TS02-DPAD.pact
;;
;; TOTAL: 0 interface(s), 2 module(s), 2 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact
;;      module     AQP-INFO
;;   -- 1_SOVEREIGN/STAGE_02/3_Talos/05_TS02-DPAD.pact
;;      module     TS02-DPAD
;;      table      P|T
;;      table      P|MT
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact =========
;; ================================================================================
;; AQP-INFO — pre-execution COST PREVIEW surface for the AQP modules.
;;
;; Each AQP-<MOD>|INFO_<Fn> is the read-only counterpart of a TS02-C3 execution
;; wrapper. It returns object{OuronetInfoV4.ClientInfo} describing what the op does,
;; which execution function runs it, and the EXACT IGNIS + STOA price for a given
;; account (mirroring the execution's own cost logic byte-for-byte — same GAS| const,
;; same UsagePrice tier, same multipliers/branches, same zero-gas toggle gate).
;;
;; Procedure: OuronetInformational/skills/aqp-info-module-procedure.md
;; Surface  : OuronetInformational/skills/aqp-entrypoint-surface.md
;; Deploys AFTER 01_ANK..07_DSA + TS02-C3 (reads their state + GAS| constants; never writes).
;; No interface: this is a leaf read-only preview module — nothing references it via module{}.
;; ================================================================================
(module AQP-INFO GOV
    @doc "Read-only pre-execution cost-preview module for the AQP family. Each INFO_ \
        \ function mirrors a TS02-C3 execution wrapper and returns an \
        \ OuronetInfoV2.ClientInfo describing the operation, its execution function, and the \
        \ exact IGNIS+STOA price for an account — sourced from each AQP module's URCi_ cost \
        \ readers so previews match execution byte-for-byte. A leaf module with no \
        \ interface; never writes; deploys after all AQP cores and TS02-C3."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_INFO|AQP                           (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|INFO|AQP_ADMIN)))
    (defcap GOV|INFO|AQP_ADMIN ()                       (enforce-guard GOV|MD_INFO|AQP))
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
    (defconst BAR                                       (CT_Bar))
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
    ;;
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
    ;;
    ;;
    ;;   (AQP-{ANK,SCORE,POOL,FVT,VCT,DSA}.URCi_*, via OI|UC_IfpFromOutputCumulator / OI|UDC_DynamicStoaCost),
    ;;   so the local price-tier gates (UC_GasPrice / SIP|URC_* / SKP|URC_*) are no longer used here.
    ;;
    ;;[AQP-ANK] Anchors
    (defun INFO_AQP-ANK|IssueTrueFungibleAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-name:string dptf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dptf-amount:decimal)
        @doc "Cost preview for AQP-ANK|C_IssueTrueFungibleAnchor. IGNIS 1000 (inline) + STOA 'standard' x(2 if acnoi else 1)."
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
        @doc "Cost preview for AQP-ANK|C_IssueSemiFungibleAnchor. IGNIS 1000 + STOA 'standard' x(2 if acnoi else 1)."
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
        @doc "Cost preview for AQP-ANK|C_IssueNonFungibleAnchor. IGNIS 1000 + STOA 'standard' x(2 if acnoi else 1)."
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
        @doc "Cost preview for AQP-ANK|C_IssueNonFungibleSetAnchor. IGNIS 1000 + STOA 'standard' x(2 if acnoi else 1)."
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
        @doc "Cost preview for AQP-ANK|C_RevokeAnchor. IGNIS 'ignis|biggest' tier; no STOA."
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
        @doc "Cost preview for AQP-ANK|C_RevokeBoostClass. IGNIS 'ignis|biggest' tier; no STOA."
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
    ;;
    ;;[AQP-SCR] Scores
    (defun INFO_AQP-SCR|IssueLiquidityScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
        @doc "Cost preview for AQP-SCR|C_IssueLiquidityScore. IGNIS GAS|ISSUE-SCORE + STOA 'smart'."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Create a class-0 (Liquidity) score." "Executes via TS02-C3.AQP-SCR|C_IssueLiquidityScore."]
                [(format "Liquidity score '{}' issued for {}." [score-name owner-konto])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_IssueScore owner-konto [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (AQP-SCORE.URCi_IssueScoreStoa))
                [])
        )
    )
    (defun INFO_AQP-SCR|IssueTrueFungibleScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer mx-frozen:decimal)
        @doc "Cost preview for AQP-SCR|C_IssueTrueFungibleScore. IGNIS GAS|ISSUE-SCORE + STOA 'smart'."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Create a class-1 (True-Fungible) score." "Executes via TS02-C3.AQP-SCR|C_IssueTrueFungibleScore."]
                [(format "True-Fungible score '{}' issued for {}." [score-name owner-konto])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_IssueScore owner-konto [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (AQP-SCORE.URCi_IssueScoreStoa))
                [])
        )
    )
    (defun INFO_AQP-SCR|IssueOrtoFungibleScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
        @doc "Cost preview for AQP-SCR|C_IssueOrtoFungibleScore. IGNIS GAS|ISSUE-SCORE + STOA 'smart'."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Create a class-2 (Orto-Fungible / special) score." "Executes via TS02-C3.AQP-SCR|C_IssueOrtoFungibleScore."]
                [(format "Orto-Fungible score '{}' issued for {}." [score-name owner-konto])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_IssueScore owner-konto [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (AQP-SCORE.URCi_IssueScoreStoa))
                [])
        )
    )
    (defun INFO_AQP-SCR|IssueSemiFungibleScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer sft-equality:bool)
        @doc "Cost preview for AQP-SCR|C_IssueSemiFungibleScore. IGNIS GAS|ISSUE-SCORE + STOA 'smart'."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Create a class-3 (Semi-Fungible) score." "Executes via TS02-C3.AQP-SCR|C_IssueSemiFungibleScore."]
                [(format "Semi-Fungible score '{}' issued for {}." [score-name owner-konto])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_IssueScore owner-konto [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (AQP-SCORE.URCi_IssueScoreStoa))
                [])
        )
    )
    (defun INFO_AQP-SCR|IssueNonFungibleScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer nft-score-model:integer)
        @doc "Cost preview for AQP-SCR|C_IssueNonFungibleScore. IGNIS GAS|ISSUE-SCORE + STOA 'smart'."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Create a class-4 (Non-Fungible) score." "Executes via TS02-C3.AQP-SCR|C_IssueNonFungibleScore."]
                [(format "Non-Fungible score '{}' issued for {}." [score-name owner-konto])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_IssueScore owner-konto [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (AQP-SCORE.URCi_IssueScoreStoa))
                [])
        )
    )
    (defun INFO_AQP-SCR|RotateScoreOwnership:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string new-owner-konto:string)
        @doc "Cost preview for AQP-SCR|C_RotateScoreOwnership. IGNIS 'ignis|medium' tier; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Transfer a score's owner-konto." "Executes via TS02-C3.AQP-SCR|C_RotateScoreOwnership."]
                [(format "Score {} ownership moved to {}." [score-id new-owner-konto])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_RotateOwnership score-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|ControlScore:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string new-can-upgrade:bool new-can-change-owner:bool)
        @doc "Cost preview for AQP-SCR|C_ControlScore. IGNIS 'ignis|medium' tier; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Set a score's can-upgrade / can-change-owner flags." "Executes via TS02-C3.AQP-SCR|C_ControlScore."]
                [(format "Score {} control flags updated." [score-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_Control score-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|CreateScoreBoostClassLink:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string boost-class-id:string)
        @doc "Cost preview for AQP-SCR|C_CreateScoreBoostClassLink. IGNIS 'ignis|biggest' tier; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Link a score to a BoostClass (once)." "Executes via TS02-C3.AQP-SCR|C_CreateScoreBoostClassLink."]
                [(format "Score {} linked to BoostClass {}." [score-id boost-class-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_CreateBoostClassLink score-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|CreateScoreBoostLink:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string boost-score-id:string)
        @doc "Cost preview for AQP-SCR|C_CreateScoreBoostLink. IGNIS 'ignis|biggest' tier; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Link a score to a boost-score (once)." "Executes via TS02-C3.AQP-SCR|C_CreateScoreBoostLink."]
                [(format "Score {} boost-linked to {}." [score-id boost-score-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_CreateBoostLink score-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|SetSingleShareWeight:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string flag:bool)
        @doc "Cost preview for AQP-SCR|C_SetSingleShareWeight. IGNIS 'ignis|medium' tier; no STOA. \
            \ Reversible, but refused unless the score is empty (vacate first) and not drift-locked."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: set whether an equity collection's raw share (nonce 1) carries weight."
                 "Requires the score to be EMPTY -- vacate the pool employing it first."
                 "Executes via TS02-C3.AQP-SCR|C_SetSingleShareWeight."]
                [(format "Score {} now weighs a raw single share: {}." [score-id flag])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_SetSingleShareWeight score-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|EnableDebBoost:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string)
        @doc "Cost preview for AQP-SCR|C_EnableDebBoost. IGNIS 'ignis|medium' tier; no STOA. Irreversible."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Enable deb-boost on a score (irreversible)." "Executes via TS02-C3.AQP-SCR|C_EnableDebBoost."]
                [(format "Score {} deb-boost enabled." [score-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_EnableDebBoost score-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|LockScoreDrift:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string)
        @doc "Cost preview for AQP-SCR|C_LockScoreDrift. IGNIS only; no STOA. IRREVERSIBLE -- and \
            \ the preview says what it costs the score afterwards, not just what it costs now: a \
            \ locked score can never acquire deb-boost or a boost-class link."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Permanently mark a score drift-proof (irreversible)." "Executes via TS02-C3.AQP-SCR|C_LockScoreDrift."]
                [(format "Score {} drift-locked: {} -> true. It then refuses deb-boost and any boost-class link, for good."
                    [score-id (AQP-SCORE.UR_SCR|ScoreDriftLocked score-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_LockScoreDrift score-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|IssueTriplet:object{OuronetInfoV4.ClientInfo}
        (patron:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        @doc "Cost preview for AQP-SCR|C_IssueTriplet. IGNIS GAS|ISSUE-TRIPLET; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Bundle three scores into one triplet (T|bronze|silver|golden)." "Executes via TS02-C3.AQP-SCR|C_IssueTriplet."]
                [(format "Triplet issued from {} / {} / {}." [bronze-score-id silver-score-id golden-score-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_IssueTriplet silver-score-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|IssueSingleScoreModel:object{OuronetInfoV4.ClientInfo}
        (patron:string model-name:string score-class:integer collectable-id:string precision:integer nonces:[integer] nonce-score-values:[decimal])
        @doc "Cost preview for AQP-SCR|C_IssueSingleScoreModel. IGNIS GAS|ISSUE-SCORE-MODEL; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Define a SINGLE score-entity model." "Executes via TS02-C3.AQP-SCR|C_IssueSingleScoreModel."]
                [(format "Single score model '{}' defined (class {})." [model-name score-class])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_IssueScoreModel "AQP-SCR|C_IssueSingleScoreModel" patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|CombineTripletScoreModel:object{OuronetInfoV4.ClientInfo}
        (patron:string model-name:string bronze-model-id:string silver-model-id:string golden-model-id:string)
        @doc "Cost preview for AQP-SCR|C_CombineTripletScoreModel. IGNIS GAS|ISSUE-SCORE-MODEL; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Combine three SINGLE models into a TRIPLET model." "Executes via TS02-C3.AQP-SCR|C_CombineTripletScoreModel."]
                [(format "Triplet score model '{}' combined." [model-name])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_CombineTripletModel patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|IssueScoreFromModel:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string model-id:string agency-name:string)
        @doc "Cost preview for AQP-SCR|C_IssueScoreFromModel. IGNIS GAS|ISSUE-SCORE-MODEL; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Issue a score/triplet entity conforming to a model." "Executes via TS02-C3.AQP-SCR|C_IssueScoreFromModel."]
                [(format "Entity '{}' issued from model {} for {}." [agency-name model-id owner-konto])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_IssueScoreModel "AQP-SCR|C_IssueScoreFromModel" patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|IssueSemiFungibleScoreDefinition:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        @doc "Cost preview for AQP-SCR|C_IssueSemiFungibleScoreDefinition. IGNIS = count × 'ignis|big'; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Write Semi-Fungible score definition rows (one per nonce)." "Executes via TS02-C3.AQP-SCR|C_IssueSemiFungibleScoreDefinition."]
                [(format "Wrote {} SF score-definition rows on score {}." [(length nonces) score-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_IssueSemiFungibleScoreDefinition score-id nonces)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|IssueNonFungibleScoreDefinition:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string dpnf-id:string trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
        @doc "Cost preview for AQP-SCR|C_IssueNonFungibleScoreDefinition. IGNIS = count × 'ignis|biggest'; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Write Non-Fungible trait-score definition rows (one per trait)." "Executes via TS02-C3.AQP-SCR|C_IssueNonFungibleScoreDefinition."]
                [(format "Wrote {} NF trait-score rows on score {}." [(length trait-keys) score-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_IssueNonFungibleScoreDefinition score-id trait-keys)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|IssueNonFungibleSetScoreDefinition:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
        @doc "Cost preview for AQP-SCR|C_IssueNonFungibleSetScoreDefinition. IGNIS = count × 'ignis|biggest'; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Write Non-Fungible SET score definition rows (one per nonce-class)." "Executes via TS02-C3.AQP-SCR|C_IssueNonFungibleSetScoreDefinition."]
                [(format "Wrote {} NF set score-definition rows on score {}." [(length dpnf-nonce-classes) score-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-SCORE.URCi_IssueNonFungibleSetScoreDefinition score-id dpnf-nonce-classes)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    ;;
    ;;[AQP-POOL] Pools (config)
    (defun INFO_AQP-POOL|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-name:string asset-id:string aqp-class:integer)
        @doc "Cost preview for AQP-POOL|C_Issue. IGNIS GAS|ISSUE-POOL + STOA 'smart'."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Create a new staking pool over an asset." "Executes via TS02-C3.AQP-POOL|C_Issue."]
                [(format "Pool '{}' created over asset {} (class {})." [pool-name asset-id aqp-class])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-POOL.URCi_Issue [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (AQP-POOL.URCi_IssueStoa))
                [])
        )
    )
    (defun INFO_AQP-POOL|AddScore:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string)
        @doc "Cost preview for AQP-POOL|C_AddScore. IGNIS GAS|ADD-SCORE; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Assign a score to the pool's first free slot." "Executes via TS02-C3.AQP-POOL|C_AddScore."]
                [(format "Score {} added to pool {}." [score-id pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-POOL.URCi_AddScore [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|RevokeScore:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string)
        @doc "Cost preview for AQP-POOL|C_RevokeScore. IGNIS GAS|REVOKE-SCORE; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Clear a score from its pool slot." "Executes via TS02-C3.AQP-POOL|C_RevokeScore."]
                [(format "Score {} revoked from pool {}." [score-id pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-POOL.URCi_RevokeScore [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|EnablePoolStake:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        @doc "Cost preview for AQP-POOL|C_EnablePoolStake. IGNIS GAS|SET-POOL-STAKE; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Re-enable new stakes on a pool." "Executes via TS02-C3.AQP-POOL|C_EnablePoolStake."]
                [(format "Pool {} staking enabled." [pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-POOL.URCi_SetPoolStake [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|DisablePoolStake:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        @doc "Cost preview for AQP-POOL|C_DisablePoolStake. IGNIS GAS|SET-POOL-STAKE; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Pause new stakes on a pool." "Executes via TS02-C3.AQP-POOL|C_DisablePoolStake."]
                [(format "Pool {} staking disabled." [pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-POOL.URCi_SetPoolStake [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|SyncTrueFungibleAnchors:object{OuronetInfoV4.ClientInfo}
        (patron:string beneficiary-id:string dptf-id:string)
        @doc "Cost preview for AQP-POOL|C_SyncTrueFungibleAnchors. FULL IGNIS: GAS|SYNC-TF-ANCHORS gas leg + \
            \ state-dependent ANK anchor-repair (ignis|small x live TF anchors) + biggest-tier sync-count stamp; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Repair a beneficiary's True-Fungible anchor slots after a stake."
                 "Full IGNIS shown: gas + per-anchor repair + sync-count stamp (reconstructed byte-for-byte)."
                 "Executes via TS02-C3.AQP-POOL|C_SyncTrueFungibleAnchors."]
                [(format "TF anchors synced for {} on DPTF {}." [(ref-I|OURONET::OI|UC_ShortAccount beneficiary-id) dptf-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (AQP-POOL.URCi_SyncTrueFungibleAnchorsFull beneficiary-id dptf-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|SyncSemiFungibleAnchors:object{OuronetInfoV4.ClientInfo}
        (patron:string beneficiary-id:string dpsf-id:string)
        @doc "Cost preview for AQP-POOL|C_SyncSemiFungibleAnchors. FULL IGNIS: GAS|SYNC-COLLECTABLE-ANCHORS gas leg + \
            \ state-dependent ANK anchor-repair (ignis|small x live SF anchors) + biggest-tier sync-count stamp; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Repair a beneficiary's Semi-Fungible anchor slots after a stake."
                 "Full IGNIS shown: gas + per-anchor repair + sync-count stamp (reconstructed byte-for-byte)."
                 "Executes via TS02-C3.AQP-POOL|C_SyncSemiFungibleAnchors."]
                [(format "SF anchors synced for {} on DPSF {}." [(ref-I|OURONET::OI|UC_ShortAccount beneficiary-id) dpsf-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (AQP-POOL.URCi_SyncCollectableAnchorsFull beneficiary-id dpsf-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|SyncNonFungibleAnchors:object{OuronetInfoV4.ClientInfo}
        (patron:string beneficiary-id:string dpnf-id:string)
        @doc "Cost preview for AQP-POOL|C_SyncNonFungibleAnchors. FULL IGNIS: GAS|SYNC-COLLECTABLE-ANCHORS gas leg + \
            \ state-dependent ANK anchor-repair (ignis|small x live NF anchors) + biggest-tier sync-count stamp; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Repair a beneficiary's Non-Fungible anchor slots after a stake."
                 "Full IGNIS shown: gas + per-anchor repair + sync-count stamp (reconstructed byte-for-byte)."
                 "Executes via TS02-C3.AQP-POOL|C_SyncNonFungibleAnchors."]
                [(format "NF anchors synced for {} on DPNF {}." [(ref-I|OURONET::OI|UC_ShortAccount beneficiary-id) dpnf-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (AQP-POOL.URCi_SyncCollectableAnchorsFull beneficiary-id dpnf-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    ;;<---- stake / unstake (multi-leg reconstructed cost) ---->
    (defun INFO_AQP-POOL|StakeTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @doc "Cost preview for AQP-POOL|CC_StakeTrueFungible. Full multi-leg IGNIS (transfer + tracker + rollup \
            \ + RPS + anchor + score-delta + book + checkpoint); no STOA. Cost reconstructed byte-for-byte."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-POOL|CC_UnstakeTrueFungible. Same legs as stake with the custody transfer \
            \ reversed (vault→owner); no STOA. Cost reconstructed byte-for-byte."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-POOL|CC_StakeOrtoFungible. Multi-leg IGNIS (transfer + tracker×|nonces| + RPS \
            \ + class-matched score-delta + book + checkpoint); no STOA. Reconstructed byte-for-byte."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-POOL|CC_UnstakeOrtoFungible. Same legs as OF stake; no STOA. Reconstructed byte-for-byte."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-POOL|CCp_StakeSpecialCustodial. \
            \ IDENTICAL IGNIS TO AN ORDINARY ORTO STAKE, and that is a fact about the code rather \
            \ than an approximation: custody runs the SAME phase chain (`XI_OrtoStakePhases`) and \
            \ differs only in which account goes in the tracker's owner column. \
            \ `URCi_OrtoFungibleStakeFlow` does not read that column -- its legs are the transfer, \
            \ the per-nonce tracker write, the settle bundle, the score delta, the book and the \
            \ checkpoint -- so the quote is exact, not a stand-in. No STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-POOL|CCp_ReleaseSpecialCustodial. TWO LEGS, because the release \
            \ does two things: it unwinds the stake (the orto flow in the UNSTAKE direction, over \
            \ the single nonce) and it dissolves the batch through `VST::XE_Unsleep`. Both legs \
            \ are reconstructed from the same cost readers the execution path calls. No STOA. \
            \ \
            \ PERMISSIONLESS, so the patron quoted here need not be the beneficiary -- anyone may \
            \ pay to finish a matured release, and the native tokens still go to the staker."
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
                    (AQP-FVT.URCi_ReleaseSpecialCustodial pool-id beneficiary-id dpof-id nonce))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [nonce])
        )
    )
    (defun INFO_AQP-POOL|ReassignOrtoStakeBeneficiary:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner:string current-beneficiary:string
         new-beneficiary:string dpof-id:string nonce:integer)
        @doc "Cost preview for AQP-POOL|CC_ReassignOrtoStakeBeneficiary. RENAMED from \
            \ INFO_AQP-POOL|ReassignCustodialBeneficiary, 2026-10-11 -- custody is retired, \
            \ this covers any staked sleeping position. The orto phase chain priced TWICE over \
            \ one nonce, reconstructed from the same reader the execution path uses. No STOA. \
            \ \
            \ NO ASSET MOVES, but the quote still carries a transfer leg per run, because \
            \ `URCi_OrtoFungibleStakeFlow` prices that leg direction-independently."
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
                    (AQP-FVT.URCi_ReassignOrtoStakeBeneficiary pool-id owner current-beneficiary new-beneficiary dpof-id nonce))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [nonce])
        )
    )
    (defun INFO_AQP-POOL|ReassignCollectableStakeBeneficiary:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner:string current-beneficiary:string
         new-beneficiary:string collectable-id:string son:bool nonce:integer nonce-amount:integer)
        @doc "Cost preview for AQP-POOL|CC_ReassignCollectableStakeBeneficiary -- the NFT/SFT \
            \ counterpart of INFO_AQP-POOL|ReassignOrtoStakeBeneficiary. No maturity lock applies \
            \ to a collectable; this previews redirecting earnings on an already-staked nonce. \
            \ No STOA."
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
                    (AQP-FVT.URCi_ReassignCollectableStakeBeneficiary pool-id owner current-beneficiary new-beneficiary collectable-id son nonce nonce-amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [nonce])
        )
    )
    (defun INFO_AQP-POOL|ReassignTrueFungibleStakeBeneficiary:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner:string current-beneficiary:string
         new-beneficiary:string dptf-id:string amount:decimal)
        @doc "Cost preview for AQP-POOL|CC_ReassignTrueFungibleStakeBeneficiary -- the TF \
            \ counterpart of INFO_AQP-POOL|ReassignOrtoStakeBeneficiary. The TF phase chain priced \
            \ TWICE over <amount>, reconstructed from the same reader the execution path uses. \
            \ No STOA. \
            \ \
            \ NO ASSET MOVES, but the quote still carries a transfer leg per run, because \
            \ `URCi_TrueFungibleStakeFlow` prices that leg direction-independently."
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
                    (AQP-FVT.URCi_ReassignTrueFungibleStakeBeneficiary pool-id owner current-beneficiary new-beneficiary dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-POOL|StakeSemiFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer])
        @doc "Cost preview for AQP-POOL|CC_StakeSemiFungibleCollectable (DPSF, son=true / class-3). Multi-leg IGNIS \
            \ (transfer + tracker×|nonces| + rollup×|nonces| + RPS + flat anchor + class-3 score-delta + book + checkpoint); no STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Stake Semi-Fungible collectable nonces (DPSF) into the pool for a beneficiary."
                 "Executes via TS02-C3.AQP-POOL|CC_StakeSemiFungibleCollectable."]
                [(format "Staked {} DPSF nonces of {} into pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id true nonces
                        (DPDC.UR_AccountNoncesSupplies owner-id collectable-id true nonces) true))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-POOL|UnstakeSemiFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @doc "Cost preview for AQP-POOL|CC_UnstakeSemiFungibleCollectable (DPSF, son=true / class-3). Same legs as SF stake; \
            \ nonce-amounts is caller-supplied (the staked quantities — owner no longer holds them). No STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-POOL|CC_StakeNonFungibleCollectable (DPNF, son=false / class-4). Multi-leg IGNIS \
            \ (transfer + tracker×|nonces| + rollup×|nonces| + RPS + flat anchor + class-4 score-delta + book + checkpoint); no STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Stake Non-Fungible collectable nonces (DPNF) into the pool for a beneficiary."
                 "Executes via TS02-C3.AQP-POOL|CC_StakeNonFungibleCollectable."]
                [(format "Staked {} DPNF nonces of {} into pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id false nonces
                        (DPDC.UR_AccountNoncesSupplies owner-id collectable-id false nonces) true))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-POOL|UnstakeNonFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @doc "Cost preview for AQP-POOL|CC_UnstakeNonFungibleCollectable (DPNF, son=false / class-4). Same legs as NF stake; \
            \ nonce-amounts is caller-supplied (the staked quantities — owner no longer holds them). No STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
    ;;<---- vacate lifecycle (fixed-cost endpoints) ---->
    (defun INFO_AQP-POOL|BatchVacateTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "Cost preview for AQP-POOL|CCp_BatchVacateTrueFungible. Multi-leg IGNIS (per-leg \
            \ tracker-zero + per-beneficiary unwind + one bulk transfer); no STOA. Fed the same \
            \ dirty-read <legs> slice the exec is fed."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Batch-vacate one DPTF asset's owner-legs out of the pool."
                 "Executes via TS02-C3.AQP-POOL|CCp_BatchVacateTrueFungible."]
                [(format "Batch-vacated {} legs of {} from pool {}." [(length legs) dptf-id pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (AQP-VCT.URCi_BatchVacateTrueFungible pool-id dptf-id legs))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|BatchVacateOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Cost preview for AQP-POOL|CCp_BatchVacateOrtoFungible. Multi-leg IGNIS (bulk DPOF \
            \ transfer + per-nonce tracker + per-beneficiary score unwind); no STOA. Fed the same \
            \ dirty-read nonce <legs> slice the exec is fed."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Batch-vacate one DPOF asset's owner nonce-legs out of the pool."
                 "Executes via TS02-C3.AQP-POOL|CCp_BatchVacateOrtoFungible."]
                [(format "Batch-vacated {} nonce-legs of {} from pool {}." [(length legs) dpof-id pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (AQP-VCT.URCi_BatchVacateOrtoFungible pool-id dpof-id legs))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|BatchVacateCollectables:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Cost preview for AQP-POOL|CCp_BatchVacateCollectables (son=DPSF true / DPNF false). \
            \ Multi-leg IGNIS (bulk transfer + per-nonce tracker + rollup + flat anchor + per- \
            \ beneficiary class-matched score unwind); no STOA. Fed the dirty-read nonce <legs>."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Batch-vacate one collectable collection's owner nonce-legs out of the pool."
                 "Executes via TS02-C3.AQP-POOL|CCp_BatchVacateCollectables."]
                [(format "Batch-vacated {} nonce-legs of {} (son={}) from pool {}." [(length legs) collectable-id son pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (AQP-VCT.URCi_BatchVacateCollectables pool-id collectable-id son legs))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|BatchDrainTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "Cost preview for AQP-POOL|CCp_BatchDrainTrueFungible. Score-free drain: per-leg \
            \ tracker-zero + rollup, settle-on-last-drain only for beneficiaries fully drained \
            \ this round (live UserUnn), then one bulk transfer; no STOA. Fed the dirty-read legs."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Batch-drain one DPTF asset's owner-legs out of the pool (score-free)."
                 "Executes via TS02-C3.AQP-POOL|CCp_BatchDrainTrueFungible."]
                [(format "Batch-drained {} legs of {} from pool {}." [(length legs) dptf-id pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (AQP-VCT.URCi_BatchDrainTrueFungible pool-id dptf-id legs))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|BatchDrainOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Cost preview for AQP-POOL|CCp_BatchDrainOrtoFungible. Score-free drain: bulk DPOF \
            \ transfer + per-nonce tracker + settle-on-last-drain (no anchor); no STOA. Fed the legs."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Batch-drain one DPOF asset's owner nonce-legs out of the pool (score-free)."
                 "Executes via TS02-C3.AQP-POOL|CCp_BatchDrainOrtoFungible."]
                [(format "Batch-drained {} nonce-legs of {} from pool {}." [(length legs) dpof-id pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (AQP-VCT.URCi_BatchDrainOrtoFungible pool-id dpof-id legs))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|BatchDrainCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Cost preview for AQP-POOL|CCp_BatchDrainCollectable (son=DPSF true / DPNF false). \
            \ Score-free drain: bulk transfer + per-leg tracker + rollup + flat anchor + settle- \
            \ on-last-drain; no STOA. Fed the dirty-read nonce <legs>."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Batch-drain one collectable collection's owner nonce-legs out of the pool (score-free)."
                 "Executes via TS02-C3.AQP-POOL|CCp_BatchDrainCollectable."]
                [(format "Batch-drained {} nonce-legs of {} (son={}) from pool {}." [(length legs) collectable-id son pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (AQP-VCT.URCi_BatchDrainCollectable pool-id collectable-id son legs))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|VacateTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        @doc "Cost preview for AQP-POOL|CC_VacateTrueFungible -- the pool's WHOLE TrueFungible \
            \ side, every live DPTF lane including the F| frozen ones. No STOA. \
            \ \
            \ TAKES ONLY A POOL ID, unlike INFO_AQP-POOL|FullVacate, which is handed its lane \
            \ plan because its caller has already scanned. `URCi_VacateTrueFungible` performs \
            \ the same scan the exec does, so this is previewable from what the user has in \
            \ front of them."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Vacate every TrueFungible lane of a pool, for all owners."
                 "Executes via TS02-C3.AQP-POOL|CC_VacateTrueFungible."]
                [(format "Vacated the TrueFungible side of Pool {}." [pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (AQP-VCT.URCi_VacateTrueFungible pool-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|VacateOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpof-id:string)
        @doc "Cost preview for AQP-POOL|CC_VacateOrtoFungible -- ONE OrtoFungible satellite of a \
            \ pool, not the pool. A class-1 pool has a TF leg plus one or more OF satellites; \
            \ this prices one of them. No STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Vacate ONE OrtoFungible satellite of a pool, for all owners."
                 "Executes via TS02-C3.AQP-POOL|CC_VacateOrtoFungible."]
                [(format "Vacated OrtoFungible {} of Pool {}." [dpof-id pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (AQP-VCT.URCi_VacateOrtoFungible pool-id dpof-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|VacateSemiFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpsf-id:string)
        @doc "Cost preview for AQP-POOL|CC_VacateSemiFungible -- ONE DPSF collection of a pool. \
            \ The DPSF and DPNF previews differ only in which side of the shared reader they \
            \ select, so they are separate functions rather than one with a flag: a client that \
            \ passed the wrong flag would quote the other asset's cost and never know."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Vacate ONE semi-fungible collection of a pool, for all owners."
                 "Executes via TS02-C3.AQP-POOL|CC_VacateSemiFungible."]
                [(format "Vacated SemiFungible {} of Pool {}." [dpsf-id pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (AQP-VCT.URCi_VacateSemiFungible pool-id dpsf-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|VacateNonFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpnf-id:string)
        @doc "Cost preview for AQP-POOL|CC_VacateNonFungible -- ONE DPNF collection of a pool. \
            \ See the DPSF sibling for why these are two functions and not one."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Vacate ONE non-fungible collection of a pool, for all owners."
                 "Executes via TS02-C3.AQP-POOL|CC_VacateNonFungible."]
                [(format "Vacated NonFungible {} of Pool {}." [dpnf-id pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (AQP-VCT.URCi_VacateNonFungible pool-id dpnf-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|FullVacate:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string
         tf-lanes:[object{AcquisitionSchemasV10.VCT|VacateTfLane}]
         of-lanes:[object{AcquisitionSchemasV10.VCT|VacateNonceLane}]
         coll-lanes:[object{AcquisitionSchemasV10.VCT|VacateNonceLane}]
         coll-son:bool)
        @doc "Cost preview for AQP-POOL|CC_FullVacate — the single-tx whole-pool vacate. Sums the \
            \ per-asset vacate cost across every dirty-read lane (TF + OF satellites + collectables); \
            \ no STOA. Fed the same lane plan the exec's phase-1 scan builds."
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
                    (AQP-VCT.URCi_FullVacate pool-id tf-lanes of-lanes coll-lanes coll-son))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|FinalizeVacate:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        @doc "Cost preview for AQP-POOL|C_FinalizeVacate. IGNIS one flat 'ignis|medium' tier (05_VCT:3016); no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Finalize a vacate — nuke employed scores, unfreeze FVTs, re-enable stake."
                 "Executes via TS02-C3.AQP-POOL|C_FinalizeVacate."]
                [(format "Finalized vacate on pool {}." [pool-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-VCT.URCi_FinalizeVacate)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|AbortVacate:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        @doc "Cost preview for AQP-POOL|C_AbortVacate. Empty cumulator (05_VCT:2989) — costs you nothing."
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
    ;;
    (defun INFO_AQP-POOL|UpdateScoreMultipliers:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        @doc "Cost preview for AQP-POOL|CC_UpdateScoreMultipliers. Flat 'setup' component — a \
            \ settings write, priced with the other one-shot score settings. No STOA. \
            \ \
            \ THE OP IS REFUSED while any frozen or sleeping position exists on the score, and \
            \ this quote does not try to predict that: a preview prices the transaction, and the \
            \ emptiness gate is a condition the caller discovers by reading the pool. Quoting \
            \ zero for a call that will abort would be worse than quoting its real price."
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
                    (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-POOL.URCi_UpdateScoreMultipliers [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|BackfillScoreSlice:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string beneficiaries:[string])
        @doc "Cost preview for AQP-POOL|CCp_BackfillScoreSlice — one fed slice of the re-rate sweep. \
            \ PRICED PER HOLDER, matching the execution path exactly: the transaction recomputes \
            \ one target and writes one delta per account. So the quote SCALES with the slice the \
            \ caller intends to send, which is what makes it usable for sizing -- a flat price \
            \ would make a 1-account slice cost what a 40-account slice costs. No STOA."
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
                        (AQP-POOL.URCi_BackfillScoreSlice beneficiaries [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length beneficiaries)])
        )
    )
    (defun INFO_AQP-POOL|BeginScoreRevoke:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string slot-index:integer)
        @doc "Cost preview for AQP-POOL|C_BeginScoreRevoke — phase 1 of 3. Flat 'setup' component: \
            \ vacate the score's pool slot and freeze the pool. No STOA."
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
                    (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-POOL.URCi_BeginScoreRevoke [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|DrainScoreSlice:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string accounts:[string])
        @doc "Cost preview for AQP-POOL|Cp_DrainScoreSlice — phase 2 of 3, one fed slice. \
            \ PRICED PER HOLDER for the same reason as the re-rate slice: one read and one delta \
            \ write each, so the quote tracks the slice the caller means to send. No STOA."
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
                        (AQP-POOL.URCi_DrainScoreSlice accounts [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length accounts)])
        )
    )
    (defun INFO_AQP-POOL|FinalizeScoreRevoke:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string)
        @doc "Cost preview for AQP-POOL|CC_FinalizeScoreRevoke — phase 3 of 3. Flat 'setup' \
            \ component: cut the aqpool-link once the drain has reached zero. Refused while any \
            \ holder still carries a base for the score. No STOA."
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
                    (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-POOL.URCi_FinalizeScoreRevoke [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    ;;
    ;;[AQP-FVT] Farms / Vaults / Treasuries (config + rewards)
    (defun INFO_AQP-FVT|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-name:string owner-konto:string fvt-class:integer common-denominator:string)
        @doc "Cost preview for AQP-FVT|C_Issue. IGNIS GAS|ISSUE-FVT + STOA 'smart'."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Create a Farm / Vault / Treasury." "Executes via TS02-C3.AQP-FVT|C_Issue."]
                [(format "FVT '{}' created (class {}) for {}." [fvt-name fvt-class owner-konto])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-FVT.URCi_Issue owner-konto [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (AQP-FVT.URCi_IssueStoa))
                [])
        )
    )
    (defun INFO_AQP-FVT|RotateOwnership:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string new-owner-konto:string)
        @doc "Cost preview for AQP-FVT|C_RotateOwnership. IGNIS 'ignis|medium'; no STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-FVT|C_Control. IGNIS 'ignis|medium'; no STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-FVT|C_SetCommonDenominator. IGNIS GAS|SET-COMMON-DENOMINATOR; no STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-FVT|C_SetMosaic. IGNIS GAS|SET-MOSAIC; no STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-FVT|CC_RecomputeMemberCounts. PERMISSIONLESS -- anyone may \
            \ call it; the FVT OWNER is billed, because a stranger fixing somebody's counters \
            \ should not pay for the privilege."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Recompute a farm's enabled/disabled member counters from its membership."
                 "Executes via TS02-C3.AQP-FVT|CC_RecomputeMemberCounts. Permissionless."]
                [(format "FVT {} counters: {} enabled / {} disabled, {} links -- coherent: {}."
                    [fvt-id (RPS.URC_FvtEnabledMemberCount fvt-id)
                     (at "disabled-count" (RPS.UR_FVT-MC|Counts fvt-id))
                     (RPS.UR_FVT|MemberLinkCount fvt-id)
                     (RPS.URC_FvtMemberCountsCoherent fvt-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_RecomputeMemberCounts fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|LatchFarmTemplate:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        @doc "Cost preview for AQP-FVT|CC_LatchFarmTemplate. Reports what the template WOULD be \
            \ pinned to, so the owner sees the shape before committing the farm to it."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Pin a farm's score template from its ONE enabled member."
                 "From here the farm admits, and re-enables, only scores of that shape. The ASSET is NOT pinned -- every member stakes a different LP."
                 "Reversible only via C_ClearFarmTemplate, which needs every member disabled first."]
                [(format "Farm {}: latched={} enabled-members={}. Template would be taken from the single enabled member."
                    [fvt-id (RPS.URC_FvtIzLatched fvt-id) (RPS.URC_FvtEnabledMemberCount fvt-id)])
                 ;;THE BOOST WARNING, and it exists because the alternative is a SILENT TRAP.
                 ;;`boosted` is part of the template, so latching on an exemplar that carries a
                 ;;boost-class link makes the farm admit only BOOSTED scores -- and a pool
                 ;;operator cannot simply issue one: `C_IssueLiquidityScore` has no boost
                 ;;parameter, the link is made afterwards against a class SOMEBODY ELSE owns.
                 ;;A farm owner latching their own boosted score would therefore close the farm
                 ;;to the very strangers it was opened for, and nothing on chain would say so.
                 ;;Measured (farm-mixed-scores <<FMS-9>>): boost moves WITHIN-member staker
                 ;;distribution and never the between-member split, so this is a comparability
                 ;;choice rather than a safety one -- which is exactly why the owner should be
                 ;;told at the moment of the decision instead of discovering it later.
                 (if (RPS.URC_FvtIzLatched fvt-id)
                     "Already latched -- clear the template first, which needs every member disabled."
                     (let
                         (
                             (m:[string] (RPS.URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
                         )
                         (if (!= (length m) 1)
                             "Latching takes the template from the farm's ONE enabled member: add exactly one first."
                             (if (at "boosted"
                                     (RPS.URC_ScoreEntityTemplateFields
                                         (RPS.UR_FVT-SEL|ScoreEntityType fvt-id (at 0 m)) (at 0 m)))
                                 "WARNING: this exemplar carries a BOOST CLASS, so the farm will admit only BOOSTED scores. A pool operator cannot issue one -- C_IssueLiquidityScore has no boost parameter, and the link is made against a boost class somebody else owns. Latch on an unboosted exemplar if this farm is meant to take other people's pools."
                                 "This exemplar is unboosted, so any operator holding a matching LP score can register with this farm."))))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_LatchFarmTemplate fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|ClearFarmTemplate:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        @doc "Cost preview for AQP-FVT|C_ClearFarmTemplate. Reports whether the farm is empty \
            \ enough to clear, since that is the condition most likely to refuse."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Return a farm to unlatched, so a different exemplar can be pinned."
                 "Requires EVERY member disabled: clearing under live members would leave them admitted against a template that no longer exists."]
                [(format "Farm {}: latched={} exemplar={} enabled-members={} (must be 0 to clear)."
                    [fvt-id (RPS.URC_FvtIzLatched fvt-id) (RPS.UR_FVT-TPL|ExemplarId fvt-id)
                     (RPS.URC_FvtEnabledMemberCount fvt-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_ClearFarmTemplate fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|RegisterScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
        @doc "Cost preview for AQP-FVT|C_RegisterScoreEntity. Says WHICH of the two outcomes the \
            \ caller will get -- admitted now, or pending -- because that is decided by whether \
            \ the registrant is the farm owner and is the thing a caller most needs to know."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            ;;SHORTENED ACCOUNT (StoicSyntax §7.22): an Ouronet account is ~60 characters and
            ;;runs off the edge of every panel that shows it. `enforce` messages are exempt --
            ;;there the full account IS the point -- but a client-facing preview is not.
            (let
                (
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Offer a score you OWN to a FARM."
                 "If you ARE the farm owner it is admitted in this same transaction; otherwise it becomes a PENDING registration the owner accepts with C_AdmitScoreEntity."
                 "Every admission gate runs HERE either way, so a pending row is already known to be admissible."]
                [(format "Farm {} (latched={}): registering {} as {} -> {}."
                    [fvt-id (RPS.URC_FvtIzLatched fvt-id) score-entity-id sa
                     (if (= executor (RPS.UR_FVT|OwnerKonto fvt-id))
                         "ADMITTED IMMEDIATELY (you own this farm)"
                         "PENDING the farm owner's admission")])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_RegisterScoreEntity fvt-id executor [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
            )
        )
    )
    (defun INFO_AQP-FVT|AdmitScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string)
        @doc "Cost preview for AQP-FVT|C_AdmitScoreEntity. Reports who registered it, since the \
            \ farm owner is accepting somebody else's score and that is the decision being made."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: As the FARM OWNER, accept a standing registration."
                 "The gates re-run: between register and admit the score can have been linked elsewhere, or the farm re-latched."]
                [(format "Farm {}: admitting {} registered by {}."
                    [fvt-id score-entity-id (RPS.UR_FVT-PND|Registrant fvt-id score-entity-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_AdmitScoreEntity fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|RejectScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        @doc "Cost preview for AQP-FVT|C_RejectScoreEntity. Reports whether a row is actually \
            \ THERE to decline, because \"no standing registration\" is the only way this \
            \ refuses -- no admission gate runs on a rejection, so nothing else can turn it \
            \ away. Takes `executor` where INFO_AQP-FVT|AdmitScoreEntity does not: the panel \
            \ that offers reject and withdraw side by side needs to say which of the two the \
            \ signed-in account is entitled to, and that is decided by who it is."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            ;;SHORTENED ACCOUNTS (StoicSyntax §7.22): an Ouronet account is ~60 characters and
            ;;runs off the edge of every panel that shows it. `enforce` messages are exempt --
            ;;there the full account IS the point -- but a client-facing preview is not.
            (let
                (
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (sr:string (ref-I|OURONET::OI|UC_ShortAccount
                                   (RPS.UR_FVT-PND|Registrant fvt-id score-entity-id)))
                )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: As the FARM OWNER, decline a standing registration and drop the pending row."
                 "NO admission gate runs: a rejection clears a row that grants nothing, and a registration that has since STOPPED qualifying is exactly the one most worth clearing."
                 "This is not a ban -- there is no deny-list, and the registrant may apply again at their own cost."]
                [(format "Farm {}: declining {} (registered by {}); pending={}. Declined by {}."
                    [fvt-id score-entity-id sr
                     (RPS.URC_FvtPendingExists fvt-id score-entity-id) sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_RejectScoreEntity fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
            )
        )
    )
    (defun INFO_AQP-FVT|WithdrawScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        @doc "Cost preview for AQP-FVT|C_WithdrawScoreEntity. Reports whether THIS executor is \
            \ the stored registrant, which is the whole gate: the row records who OFFERED the \
            \ score, not who owns it now, so a score that changed hands leaves the new owner \
            \ unable to withdraw and the original registrant still able to. That distinction \
            \ is invisible from the outside, so the preview states it."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            ;;SHORTENED ACCOUNTS (StoicSyntax §7.22) -- see INFO_AQP-FVT|RejectScoreEntity above.
            (let
                (
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (sr:string (ref-I|OURONET::OI|UC_ShortAccount
                                   (RPS.UR_FVT-PND|Registrant fvt-id score-entity-id)))
                )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: As the REGISTRANT, withdraw your own standing registration."
                 "Without this a registration could only be cleared by a farm owner who may never answer -- and the row keeps the pair blocked, so you could not re-register the same score on the same farm."
                 "Only the account that REGISTERED the score may withdraw it, even if the score has since changed hands."]
                [(format "Farm {}: withdrawing {} offered by {}; pending={}, you are {} -- {}."
                    [fvt-id score-entity-id sr
                     (RPS.URC_FvtPendingExists fvt-id score-entity-id) sa
                     (if (= executor (RPS.UR_FVT-PND|Registrant fvt-id score-entity-id))
                         "the registrant, so this will be accepted"
                         "NOT the registrant, so this will be refused")])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_WithdrawScoreEntity fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
            )
        )
    )
    (defun INFO_AQP-FVT|SetSplitMode:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string split-mode:string)
        @doc "Cost preview for AQP-FVT|C_SetSplitMode. IGNIS GAS|SET-SPLIT-MODE; no STOA. Reports the farm's current \
            \ reward-split mode alongside the requested one."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Set a farm's reward-split mode (SPLIT|STAKED participation | SPLIT|TVL pool-size)." "Executes via TS02-C3.AQP-FVT|C_SetSplitMode."]
                [(format "Farm {} reward-split mode: {} -> {}." [fvt-id (RPS.UR_FVT|SplitMode fvt-id) split-mode])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_SetSplitMode fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|SetMinInjectAmount:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
        @doc "Cost preview for AQP-FVT|C_SetMinInjectAmount. Reports the lane's current floor \
            \ alongside the requested one. \
            \ \
            \ ADDED 2026-10-25, and it is a GAP BEING CLOSED rather than a new feature: the \
            \ entrypoint shipped in the 2026-10-23 round with no preview at all, which is why the \
            \ registry carried 440 entrypoints against 439 previews. \
            \ \
            \ QUOTES URCi_ToggleRewardLink BECAUSE THE CLIENT DOES. C_SetMinInjectAmount builds \
            \ its cumulator from that same reader (it is a one-field write on the same lane row, \
            \ priced as AQP-FVT|C_ToggleRewardLink), so quoting anything else here would preview a \
            \ number the execution does not charge -- which is the one thing a preview must never \
            \ do."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Set the per-injection floor on one reward lane (future injections only)." "Executes via TS02-C3.AQP-FVT|C_SetMinInjectAmount."]
                [(format "Lane {} on FVT {} minimum inject: {} -> {}."
                    [reward-dptf-id fvt-id (RPS.UR_FVT-RG|MinInjectAmount fvt-id reward-dptf-id) min-inject-amount])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_ToggleRewardLink fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|LatchStreamEligible:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        @doc "Cost preview for AQP-FVT|CC_LatchStreamEligible -- the one-way streaming latch. HEAVY: \
            \ latching scans every enabled member and requires each to be drift-locked, so the \
            \ quoted cost carries that scan. Irreversible, and it permanently narrows what the FVT \
            \ may admit afterwards."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Permanently latch an FVT as eligible for time-streamed injects (irreversible)." "Executes via TS02-C3.AQP-FVT|CC_LatchStreamEligible."]
                [(format "FVT {} stream-eligible: {} -> true. Afterwards it admits only drift-locked members."
                    [fvt-id (AQP-FVT.UR_FVT|StreamEligible fvt-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-FVT.URCi_LatchStreamEligible fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|AddScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-type:integer score-entity-id:string)
        @doc "Cost preview for AQP-FVT|C_AddScoreEntity. IGNIS GAS|ADD-SCORE-ENTITY; no STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-FVT|C_ToggleScoreEntityLink. IGNIS GAS|TOGGLE-SCORE-ENTITY-LINK; no STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-FVT|C_IssueMultipletFamily. IGNIS GAS|ISSUE-MULTIPLET-FAMILY; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Issue a chain-wide MultipletFamily reward ladder." "Executes via TS02-C3.AQP-FVT|C_IssueMultipletFamily."]
                [(format "MultipletFamily issued: {} -> {} -> {}." [token-0-id token-1-id token-2-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-FVT.URCi_IssueMultipletFamily patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|IssueGenericEarningVault:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
        @doc "Cost preview for AQP-FVT|C_IssueGenericEarningVault -- the whole six-operation vault \
            \ as ONE charge. IGNIS only; no STOA."
        ;;The cost comes from TS02-C3.URCi_IssueGenericEarningVault, which concatenates the SAME six
        ;;component readers the operation's own cumulators come from. Preview and charge therefore
        ;;agree by construction rather than by a number kept in step by hand.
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
                        (TS02-C3.URCi_IssueGenericEarningVault owner-konto vault-name stake-dptf-id reward-dptf-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|AddRewardLink:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-ids:[string] segmentation:bool
         multiplet-family-id:string dominance-split:bool)
        @doc "Cost preview for AQP-FVT|C_AddRewardLink. IGNIS GAS|ADD-REWARD-LINK; no STOA. \
            \ <reward-dptf-ids> holds ONE token normally, or THREE -- [lane below above] -- when \
            \ <dominance-split>, exactly as the entrypoint takes them. \
            \ CORRECTED 2026-12-03. The V52 round moved the ENTRYPOINT to the list plus the flag \
            \ and left this reader on the pre-V52 (reward-dptf-id:string) shape, five parameters \
            \ against seven. Nothing in the Pact tree compares an INFO_ reader to the C_ it \
            \ prices, so the tree compiled and deployed; what broke is every client that maps an \
            \ execution's arguments onto its preview, because the name it had to map onto no \
            \ longer existed -- and a DOMINANCE-SPLIT lane could not be priced at all, the one \
            \ shape the round was added to support. \
            \ The COST is flat (UC_IgnisPrice add-reward-link) and never depended on the token \
            \ count, so no price moves here; the signature and the summary line do."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Register a reward DPTF on an FVT." "Executes via TS02-C3.AQP-FVT|C_AddRewardLink."]
                ;;THE MESSAGE NAMES THE SPLIT, mirroring the Talos receipt -- the two shapes are
                ;;not interchangeable and a client pricing one must see which it priced.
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
        @doc "Cost preview for AQP-FVT|C_ToggleRewardLink. IGNIS GAS|TOGGLE-REWARD-LINK; no STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-FVT|C_SetQualitySplit. IGNIS GAS|SET-QUALITY-SPLIT; no STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-FVT|CC_InjectStream. IGNIS GAS|INJECT; STOA none (custody transfer)."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Inject reward tokens as a linear time-stream over the given duration."
                 "Executes via TS02-C3.AQP-FVT|CC_InjectStream."]
                [(format "Streaming {} of {} into FVT {} over {}s." [amount reward-dptf-id fvt-id duration])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    ;;MISSING LEG FIXED (2026-09-14) — same defect as INFO_AQP-FVT|Inject, same cause.
                    ;;This quoted only RPS.URCi_Inject (the gas leg) while the exec also collects the
                    ;;custody transfer of the reward principal: XIv_FvtAddStream PHASE 1 runs
                    ;;`(ref-TFT::C_Transfer patron patron AQP|SC_NAME reward-dptf-id amount true)` ahead of the
                    ;;gas leg, and that transfer carries its own cumulator. All FOUR members of the
                    ;;inject family shared this. Measured and pinned for CC_Inject at
                    ;;`Stage_02/[6.5.1]_AQP-INFO-GROUNDTRUTH.repl <<TX-INFO-GT-INJECT>>`; the other
                    ;;three route through the identical core, so the same reader fixes them.
                    (ref-RPSC::URCi_InjectFull "AQP-FVT|CC_InjectStream" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-FVT|Inject:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "Cost preview for AQP-FVT|CC_Inject (enforced-fresh single-tx inject). IGNIS GAS|INJECT; STOA none."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Enforced-fresh single-tx inject (fixes all stale members first)."
                 "Executes via TS02-C3.AQP-FVT|CC_Inject."]
                [(format "Fresh-injected {} of {} into FVT {}." [amount reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    ;;MISSING LEG FIXED (2026-09-14). This quoted only RPS.URCi_Inject -- the gas leg --
                    ;;while CC_Inject also collects the custody transfer of the reward principal
                    ;;(XI_FvtInjectCore PHASE 1, 04_RPS.pact). Measured short by exactly the transfer
                    ;;cumulator. URCi_InjectFull counts both, matching how URCi_CollectFull and
                    ;;URCi_TrueFungibleStakeFlow already count theirs. Pinned by
                    ;;`Stage_02/[6.5.1]_AQP-INFO-GROUNDTRUTH.repl <<TX-INFO-GT-INJECT>>`.
                    (ref-RPSC::URCi_InjectFull "AQP-FVT|CC_Inject" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-FVT|InjectFinalize:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "Cost preview for AQP-FVT|CC_InjectFinalize. IGNIS GAS|INJECT; STOA none."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Finalize a paginated fresh inject (zero-stale gate, then inject)."
                 "Executes via TS02-C3.AQP-FVT|CC_InjectFinalize."]
                [(format "Finalized fresh inject of {} of {} into FVT {}." [amount reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    ;;MISSING LEG FIXED (2026-09-14) — same defect as INFO_AQP-FVT|Inject, same cause.
                    ;;This quoted only RPS.URCi_Inject (the gas leg) while the exec also collects the
                    ;;custody transfer of the reward principal: XI_FvtInjectCore PHASE 1, via XE_FvtInjectCore runs
                    ;;`(ref-TFT::C_Transfer patron patron AQP|SC_NAME reward-dptf-id amount true)` ahead of the
                    ;;gas leg, and that transfer carries its own cumulator. All FOUR members of the
                    ;;inject family shared this. Measured and pinned for CC_Inject at
                    ;;`Stage_02/[6.5.1]_AQP-INFO-GROUNDTRUTH.repl <<TX-INFO-GT-INJECT>>`; the other
                    ;;three route through the identical core, so the same reader fixes them.
                    (ref-RPSC::URCi_InjectFull "AQP-FVT|CC_InjectFinalize" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-FVT|InjectFixChunk:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        @doc "Cost preview for AQP-FVT|CCp_InjectFixChunk. Gas-station subsidised — no IGNIS/STOA to the patron."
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
        @doc "Cost preview for AQP-FVT|CCp_UnstaleAll. Gas-station subsidised — no IGNIS/STOA to the patron."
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
        @doc "Cost preview for AQP-FVT|CC_UnstaleMyScores. IGNIS GAS|UNSTALE; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Self-service deb-unstale of your own scores across FVTs." "Executes via TS02-C3.AQP-FVT|CC_UnstaleMyScores."]
                [(format "Unstaled your scores across {} FVTs." [(length fvt-ids)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-FVT.URCi_UnstaleMyScores patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|Collect:object{OuronetInfoV4.ClientInfo}
        (patron:string collector:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "Cost preview for AQP-FVT|CC_Collect. FULL IGNIS: reward-payout leg (plain TFT transfer, or a \
            \ MULTIPLET_BASE triplet ladder) + Phase-7 forced-fix penalty + GAS|COLLECT; STOA none. \
            \ Reconstructed on the current claimable state (exact for un-streamed / settled lanes). \
            \ \
            \ <collector> ADDED 2026-10-29, and it is the parameter this preview was missing. Every figure \
            \ here is a property of the account being PAID -- its claimable, its triplet lane split read \
            \ from its own deb scores, its fee-exemption deciding the transfer class, its forced-fix count \
            \ -- while <patron> only supplies the IGNIS discount. Quoting one account for both was correct \
            \ for a self-collect and wrong for a sponsored one. It mirrors the execution's <executor>, \
            \ which is what AQP-FVT|CC_Collect credits."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Cost preview for AQP-FVT|CC_SweepRevokeAnchor. Gas-station subsidised — no IGNIS/STOA to the patron."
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
        @doc "Cost preview for AQP-FVT|CC_SweepBegin. Gas-station subsidised — no IGNIS/STOA to the patron."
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
        @doc "Cost preview for AQP-FVT|CCp_SweepRecomputeChunk. Gas-station subsidised — no IGNIS/STOA to the patron."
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
    ;;
    (defun INFO_AQP-FVT|ClearPoolSweep:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        @doc "Cost preview for AQP-FVT|CC_ClearPoolSweep. Flat 'backfill' component — priced as \
            \ sweep maintenance rather than a settings change, because it is the last step of a \
            \ job ANYBODY may finish. No STOA. \
            \ \
            \ IT LIVES IN AQP-FVT, not AQP-POOL, and the preview sits here for the same reason: \
            \ the pool's sweep flag has two owners (the add-score re-rate and the FVT anchor \
            \ sweep) and AQP-FVT is the only module that can see both, so it is the only one that \
            \ can refuse to lift a freeze whose other owner is still running."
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
                    (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-FVT.URCi_ClearPoolSweep [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|FvtFixSlice:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string accounts:[string])
        @doc "Cost preview for AQP-FVT|CCp_FvtFixSlice. Gas-station subsidised — no IGNIS/STOA to \
            \ the patron, exactly like the sequential fixer it parallelises. \
            \ \
            \ THE FED-SLICE FORM IS WHY IT EXISTS: the cursor pager takes a `chunk` and computes \
            \ its own window, so two concurrent sends pick the SAME members and charge the \
            \ forced-fix penalty twice. This one takes the accounts explicitly and re-checks \
            \ staleness in-transaction, so an overlapping or replayed slice skips rather than \
            \ re-penalising."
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
    ;;
    ;;[AQP-DSA] Delegated Staking Agencies
    (defun INFO_AQP-DSA|DefineDelegationVault:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string model-id:string unit-score:integer)
        @doc "Cost preview for AQP-DSA|C_DefineDelegationVault. IGNIS GAS|DEFINE-VAULT; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Bind a class-0 FVT as a DSA delegation vault." "Executes via TS02-C3.AQP-DSA|C_DefineDelegationVault."]
                [(format "FVT {} bound as delegation vault (model {})." [fvt-id model-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-DSA.URCi_DefineDelegationVault patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|OpenAgency:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string pool-id:string score-entity-id:string fee-per-mille:integer collectable-id:string stake-nonces:[integer])
        @doc "Cost preview for AQP-DSA|CC_OpenAgency. IGNIS GAS|OPEN-AGENCY base; the atomic open also stakes the \
            \ operator's collateral (staking legs added at execution). No STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Open a delegation agency (admit + operator-stake + terminal gate)."
                 "Base IGNIS shown; the operator collateral stake adds its legs at execution."
                 "Executes via TS02-C3.AQP-DSA|CC_OpenAgency."]
                [(format "Agency {} opened on vault {} (fee {} per-mille)." [score-entity-id fvt-id fee-per-mille])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-DSA.URCi_OpenAgency patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|IssueAgency:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string agency-name:string fee-per-mille:integer
         stake-nonces:[integer] stake-amounts:[integer])
        @doc "Cost preview for the FUSED flow AQP-DSA|CC_IssueAgency -- pool + 3 scores + \
            \ 3 employments + admit/stake/gate, in one transaction. The figure is the \
            \ CONCATENATION of all five billed legs' own cumulators, not a re-derived total, \
            \ so it cannot drift from what execution charges. ~3,240 IGNIS at current prices. \
            \ No STOA. \
            \ THIS PREVIEW DID NOT EXIST UNTIL PureV52. CC_IssueAgency shipped in PureV38 \
            \ ahead of it, registered in PREVIEW_EXEMPT -- so a client with too little IGNIS \
            \ saw no figure at all and the UI could not engage. Billed correctly throughout; \
            \ what was missing was the number."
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
                    (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-DSA.URCi_IssueAgency patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|CloseAgency:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string)
        @doc "Cost preview for AQP-DSA|C_CloseAgency. Prices through URCi_OpenAgency because \
            \ that is LITERALLY what C_CloseAgency bills -- its body ends on \
            \ `(URCi_OpenAgency patron [score-entity-id])`, sharing the issue-dsa-agency \
            \ deterrent rather than carrying one of its own. No STOA. \
            \ Shipped previewless by PureV38; this closes it."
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
                        (AQP-DSA.URCi_OpenAgency patron [score-entity-id])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|ReopenAgency:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string fee-per-mille:integer
         display-name:string stake-nonces:[integer] stake-amounts:[integer])
        @doc "Cost preview for AQP-DSA|CC_ReopenAgency. Prices through URCi_OpenAgency, which \
            \ is what C_ReopenAgency's own body bills, plus the re-stake legs at execution. \
            \ No STOA. Shipped previewless by PureV38; this closes it."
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
                        (AQP-DSA.URCi_OpenAgency patron [score-entity-id])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|RecomputeCapture:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string)
        @doc "Cost preview for AQP-DSA|C_RecomputeCapture. IGNIS GAS|RECOMPUTE-CAPTURE; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Recompute an agency's capture (permissionless; preserves oracle-ts)." "Executes via TS02-C3.AQP-DSA|C_RecomputeCapture."]
                [(format "Agency {} capture recomputed on vault {}." [score-entity-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-DSA.URCi_RecomputeCapture patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|SetOracleAuth:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string oracle-guard:guard)
        @doc "Cost preview for AQP-DSA|C_SetOracleAuth. IGNIS GAS|SET-ORACLE-AUTH; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Authorize the delegated oracle key + arm the capture expiry." "Executes via TS02-C3.AQP-DSA|C_SetOracleAuth."]
                [(format "Oracle authority set on vault {}." [fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-DSA.URCi_SetOracleAuth patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|OracleWrite:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        @doc "Cost preview for AQP-DSA|C_OracleWrite. IGNIS GAS|ORACLE-WRITE; no STOA."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Oracle writes an agency's daily {nodes, uptime} + recomputes its capture." "Executes via TS02-C3.AQP-DSA|C_OracleWrite."]
                [(format "Oracle wrote nodes {} / uptime {} for agency {}." [nodes uptime score-entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-DSA.URCi_OracleWrite patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|ToggleExternalOracle:object{OuronetInfoV4.ClientInfo}
        (on:bool)
        @doc "Cost preview for AQP-DSA|A_ToggleExternalOracle. Chain-wide GOV switch — no IGNIS/STOA."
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
        @doc "Cost preview for AQP-DSA|A_SetOracleValidity. Chain-wide GOV switch — no IGNIS/STOA."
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
        @doc "Cost preview for AQP-DSA|C_WithdrawRoyalty. FULL IGNIS: GAS|WITHDRAW-ROYALTY gas leg + the state- \
            \ dependent custody-move leg (normalize + TFT transfer of the live royalty pool to the FVT owner); STOA none."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Withdraw the whole royalty pool to the FVT owner."
                 "Full IGNIS shown: gas + custody move (reconstructed from the live royalty balance)."
                 "Executes via TS02-C3.AQP-DSA|C_WithdrawRoyalty."]
                [(format "Royalty pool of reward {} on FVT {} withdrawn to owner." [reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (AQP-DSA.URCi_WithdrawRoyaltyFull patron fvt-id reward-dptf-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|BurnRoyalty:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string)
        @doc "Cost preview for AQP-DSA|C_BurnRoyalty. FULL IGNIS: GAS|BURN-ROYALTY gas leg + the state-dependent \
            \ custody-burn leg (normalize + DPTF burn of the live royalty pool); STOA none."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Burn the whole royalty pool."
                 "Full IGNIS shown: gas + custody burn (reconstructed from the live royalty balance)."
                 "Executes via TS02-C3.AQP-DSA|C_BurnRoyalty."]
                [(format "Royalty pool of reward {} on FVT {} burned." [reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (AQP-DSA.URCi_BurnRoyaltyFull patron fvt-id reward-dptf-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|FuelRoyalty:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string swpair:string)
        @doc "Cost preview for AQP-DSA|C_FuelRoyalty. FULL IGNIS: GAS|FUEL-ROYALTY gas leg + the state-dependent \
            \ custody-fuel leg (normalize + SWPLC fuel of the live royalty pool into the swpair); STOA none."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Fuel a swap pair with the whole royalty pool (no LP mint)."
                 "Full IGNIS shown: gas + custody fuel (reconstructed from the live royalty balance)."
                 "Executes via TS02-C3.AQP-DSA|C_FuelRoyalty."]
                [(format "Royalty pool of reward {} on FVT {} fueled into {}." [reward-dptf-id fvt-id swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (AQP-DSA.URCi_FuelRoyaltyFull patron fvt-id reward-dptf-id swpair))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|SetAgencyFee:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Cost preview for AQP-DSA|C_SetAgencyFee. IGNIS GAS|SET-AGENCY-FEE; no STOA. O(1) reprice."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Change a delegation agency's operator fee (reprices only future injects)." "Executes via TS02-C3.AQP-DSA|C_SetAgencyFee."]
                [(format "Agency {} fee set to {} per-mille." [score-entity-id fee-per-mille])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-DSA.URCi_SetAgencyFee patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|SetAgencyAdminName:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string admin-name:string)
        @doc "Cost preview for AQP-DSA|C_SetAgencyAdminName. IGNIS GAS|SET-AGENCY-ADMIN; no STOA. \
            \ VAULT-OWNER ONLY, and the summary says so -- the one thing a reader needs that the \
            \ price does not tell them is whether they are allowed to run it at all."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Set the administrative name this vault displays for an agency (vault owner only)." "Executes via TS02-C3.AQP-DSA|C_SetAgencyAdminName."]
                [(if (= admin-name BAR)
                    (format "Agency {} administrative name CLEARED -- the operator's own name shows again." [score-entity-id])
                    (format "Agency {} will display as {}; the operator's own name is unchanged." [score-entity-id admin-name]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-DSA.URCi_SetAgencyAdmin patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|SetAgencySlots:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string slot-limit:integer topup-pct:integer)
        @doc "Cost preview for AQP-DSA|C_SetAgencySlots. IGNIS GAS|SET-AGENCY-ADMIN; no STOA. \
            \ OPERATOR ONLY. The summary resolves the limit into BARE SCORE, because `15 units` \
            \ is not a number anyone can compare a stake against -- the admission test is in \
            \ score, so the preview is too."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (unit:decimal (dec (AQP-DSA.UR_DSA-TMP|UnitScore fvt-id)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Declare an agency's admission limit (agency operator only)." "Executes via TS02-C3.AQP-DSA|C_SetAgencySlots."]
                [(if (= slot-limit 0)
                    (format "Agency {} admission limit CLEARED -- no cap; it earns on min(stake, attested nodes)." [score-entity-id])
                    (format "Agency {} admits up to {} base score ({} units + {}% of one unit)."
                        [score-entity-id
                         (+ (* (dec slot-limit) unit) (/ (* (dec topup-pct) unit) 100.0))
                         slot-limit topup-pct]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (AQP-DSA.URCi_SetAgencyAdmin patron [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    ;;
    ;;[AQP-MTX] Matrix drivers (spike-fallback defpacts)
    (defun INFO_AQP-MTX|2Inject:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "Cost preview for MTX-AQP|2|CC_Inject (2-step enforced-fresh inject). IGNIS GAS|INJECT (inner XB_FvtInject); STOA none."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: 2-step enforced-fresh inject (spike fallback for CC_Inject on vault/treasury)."
                 "Executes via TS02-C3.MTX-AQP|2|CC_Inject."]
                [(format "2-step fresh-injected {} of {} into FVT {}." [amount reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    ;;MISSING LEG FIXED (2026-09-14) — same defect as INFO_AQP-FVT|Inject, same cause.
                    ;;This quoted only RPS.URCi_Inject (the gas leg) while the exec also collects the
                    ;;custody transfer of the reward principal: XI_FvtInjectCore PHASE 1, via XB_FvtInject runs
                    ;;`(ref-TFT::C_Transfer patron patron AQP|SC_NAME reward-dptf-id amount true)` ahead of the
                    ;;gas leg, and that transfer carries its own cumulator. All FOUR members of the
                    ;;inject family shared this. Measured and pinned for CC_Inject at
                    ;;`Stage_02/[6.5.1]_AQP-INFO-GROUNDTRUTH.repl <<TX-INFO-GT-INJECT>>`; the other
                    ;;three route through the identical core, so the same reader fixes them.
                    (ref-RPSC::URCi_InjectFull "MTX-AQP|2|CC_Inject" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-MTX|2SweepRevokeAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-id:string)
        @doc "Cost preview for MTX-AQP|2|CC_SweepRevokeAnchor. Gas-station subsidised — no IGNIS/STOA to the patron."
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
    ;;
    ;;  [AQP-EVCT — Reward Eviction, 2026-10-29]
    ;;
    ;;FOUR WRAPPERS, FOUR PREVIEWS, and two of them quote ZERO on purpose. The gasless admin pair
    ;;charges the patron nothing because the core's patron slot carries the Ouronet system account,
    ;;which IGNIS::XE_CollectIgnis exempts -- so a preview that reported the C-variant's figure for
    ;;them would be wrong in the direction that matters, telling the daily automaton it cannot
    ;;afford the run it is about to make for free. The IGNIS still has a shape; it just is not
    ;;billed, which is what the FREE note in each says.
    (defun INFO_AQP-EVCT|EvictMultiRewards:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        @doc "Cost preview for AQP-EVCT|CCp_EvictMultiRewards -- one eviction slice. FULL IGNIS: the sum of \
            \ each leg's collect cost, read PER BENEFICIARY rather than per patron; no STOA. Fed the \
            \ same four parallel arrays the exec is fed, from the same \
            \ AQP-EVCT::URHC_BuildEvictSlicePlan dirty read. \
            \ \
            \ RESIDUAL inherited from the collect preview, stated rather than hidden: exact for \
            \ un-streamed or already-settled lanes, and able to shift a transfer tier on a lane with a \
            \ live stream, because the payout is read pre-drip."
        (let
            (
                (ref-EVCT:module{AcquisitionRewardEvictionV4} AQP-EVCT)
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
        @doc "Cost preview for AQP-EVCT|CC_EvictSingleReward — ONE leg, one transaction. FULL IGNIS \
            \ for that leg, read per BENEFICIARY rather than per patron; no STOA. \
            \ \
            \ THE ONE A FAN-OUT MULTIPLIES. A client sending 120 of these shows 120 x this figure, \
            \ and that total equals INFO_AQP-EVCT|EvictMultiRewards' quote for the same 120 legs — \
            \ both resolve to AQP-RPSC::URCi_CollectFull per leg with no cross-leg term, so the \
            \ choice between the two paths is not a choice between two prices. \
            \ \
            \ RESIDUAL inherited from the collect preview: exact for un-streamed or already-settled \
            \ lanes, and able to shift a transfer tier on a lane with a live stream, because the \
            \ payout is read pre-drip."
        (let
            (
                (ref-EVCT:module{AcquisitionRewardEvictionV4} AQP-EVCT)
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
        @doc "Cost preview for AQP-EVCT|AA_EvictSingleReward — the GASLESS single-leg eviction. FREE: \
            \ the core's patron slot carries the Ouronet system account, the one account \
            \ IGNIS::XE_CollectIgnis exempts, so no IGNIS and no STOA reach <patron>. \
            \ \
            \ THE AUTOMATON'S PREVIEW, and the figure it shows for a 120-leg campaign is zero rather \
            \ than 120 x something. <patron> stays in the signature and is deliberately unused: every \
            \ INFO_ here takes it first, and the score-entity is omitted because it cannot change a \
            \ figure that is zero."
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
        @doc "Cost preview for AQP-EVCT|CC_FullEvictRewards -- the whole-FVT, single-transaction variant. \
            \ HEAVY: it runs the same leg scan the exec runs, then prices every leg. `/local` only. \
            \ \
            \ Unlike INFO_AQP-POOL|FullVacate, which is HANDED its lane plan, this one scans. The \
            \ asymmetry follows the cores: AQP-VCT::URCi_FullVacate takes lanes, AQP-EVCT's takes an \
            \ fvt-id, because a vacate's lanes come from several asset classes while an eviction's legs \
            \ come from one reader."
        (let
            (
                (ref-EVCT:module{AcquisitionRewardEvictionV4} AQP-EVCT)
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
        @doc "Cost preview for AQP-EVCT|AAp_EvictMultiRewards -- the GASLESS admin eviction slice. FREE: the \
            \ core's patron slot carries the Ouronet system account, the one account \
            \ IGNIS::XE_CollectIgnis exempts, so no IGNIS and no STOA reach <patron>. \
            \ \
            \ <patron> is still in the signature, and is deliberately unused: every INFO_ reader in \
            \ this module takes it first, and a preview that dropped it would need its own call shape \
            \ in every client. <beneficiaries> is taken for the result line only -- the other three \
            \ arrays cannot change a figure that is zero."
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
        @doc "Cost preview for AQP-EVCT|AA_FullEvictRewards -- the GASLESS admin whole-FVT eviction. \
            \ FREE, for the reason INFO_AQP-EVCT|AdminEvictMultiRewards gives."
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
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]

)

;; ===== 1_SOVEREIGN/STAGE_02/3_Talos/05_TS02-DPAD.pact ==============
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_02/0_Interfaces/03_Talos.pact
;;
;; SOVEREIGN launchpad Talos. Holds ONLY the sovereign DEMIPAD orchestration
;; (asset registration/config + deposit/fuel/retrieve/withdraw). The per-sale
;; CITIZEN user wrappers (SPARK|/SNAKES|/CUSTODIANS|/KPAY|/STOAICO|) live in the
;; citizen Talos 2_CITIZEN/7_Launchpad/99_TS02-CPAD.pact, deployed AFTER the
;; citizen sales. Deploy order: DEMIPAD core -> TS02-C1/C2/C3 -> THIS (sovereign)
;; -> citizen sales -> TS02-CPAD (citizen Talos).
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; TalosStageTwo_DemiPadV4: already deployed and unchanged -- see LIVE_INTERFACES

;;
(module TS02-DPAD GOV
    @doc "TALOS Stage 2 Demiourgos Launchpad SOVEREIGN Functions"

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements TalosStageTwo_DemiPadV4)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_TS02-DPAD                          (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|TS02-DPAD_ADMIN)))
    (defcap GOV|TS02-DPAD_ADMIN ()                      (enforce-guard GOV|MD_TS02-DPAD))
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
            (enforce (not gap) "While Global Administrative Pause is online, no executor Functions can be executed")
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
        (with-capability (GOV|TS02-DPAD_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|TS02-DPAD_ADMIN)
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
        (with-capability (GOV|TS02-DPAD_ADMIN)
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
        @doc "Registers THIS sovereign launchpad Talos' summoner guard as a trusted IMP peer of the \
            \ sovereign modules it drives (DEMIPAD core + DPDC for direct XB_DeployAccount). The \
            \ per-sale CITIZEN modules are registered by the citizen Talos (TS02-CPAD)."
        (let
            (
                (ref-P|TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                (ref-P|DPAD:module{OuronetPolicyV2} DEMIPAD)
                (ref-P|DPDC:module{OuronetPolicyV2} DPDC)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|TS01-A::P|A_AddIMP mg)
            (ref-P|DPAD::P|A_AddIMP mg)
            ;;DPDC Audit #35M: TS02-DPAD calls DPDC::XBv_DeployAccountSFT/NFT directly (the removed
            ;;DPSF|C_DeployAccount/DPNF|C_DeployAccount Talos wrappers previously carried TS02-C1/C2's
            ;;own registered guard through the call chain instead) -- register this module's own guard
            ;;as a trusted DPDC peer so P|UEV_IMC recognizes the direct call.
            (ref-P|DPDC::P|A_AddIMP mg)
            ;;IGNIS RESTRUCTURE 2026-09-20: the collectors became protected X_ functions
            ;;behind `P|UEV_IMC`, so every module that bills must be a registered IMP peer
            ;;of IGNIS or the fee call dies with "None of the guards passed".
            (ref-P|IGNIS::P|A_AddIMP mg)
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
    ;;
    (defun UC_ShortAccount:string (account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UC_ShortAccount account)
        )
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    (defun A_RegisterAssetToLaunchpad (patron:string executor:string asset-id:string fungibility:[bool])
        @doc "Registers an Asset to Launchpad; \
            \ An Asset can be a DPTF, DPMF, DPSF or DPNF \
            \   Asset-type can be designated via the double-boolean <fungibility> \
            \   \
            \   DPFT >> [true true] \
            \   DPMF >> [true false] \
            \   DPSF >> [false true] \
            \   DPNF >> [false false]"
        (with-capability (P|TALOS-SUMMONER)
            (let
                (
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-DPDC:module{DpdcV3} DPDC)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                    (lpad:string (ref-DEMIPAD::GOV|DEMIPAD|SC_NAME))
                    (tf:[bool] [true true])
                    (of:[bool] [true false])
                    (sf:[bool] [false true])
                    (nf:[bool] [false false])
                    (f:bool false)
                )
                (ref-DEMIPAD::A_RegisterAssetToLaunchpad patron executor asset-id fungibility)
                ;;Reconciles two audits' DeployAccount hardening (dptf-dpof #N2 + DPDC #35M):
                ;; #N2: lpad is DEMIPAD's own system smart account (not patron's) — tf/of use the ADMIN
                ;;   variant (TS01-A, no ownership check on <account>); the self-service C_ variant now
                ;;   requires the caller to own <account>, which they don't for lpad.
                ;; #35M: the public DPSF|C_DeployAccount/DPNF|C_DeployAccount Talos wrappers were REMOVED
                ;;   (any signer could force any account onto any collection); sf/nf now call
                ;;   DPDC::XBv_DeployAccountSFT/NFT directly, module-to-module — the pattern every
                ;;   legitimate internal caller (DPDC-C/DPDC-F/DPDC-R/DPDC-S) already uses.
                ;;PROVISIONAL EXECUTOR SLOTS (HANDOFF 4e, 2026-09-22). 01_TS01-A's turn gave the
                ;;two admin DeployAccount wrappers an <executor>, proven by
                ;;CAP_EnforceAccountOwnership, and an <executee> -- the account deployed FOR,
                ;;which is <lpad> here. This module's own turn has not come, so there is no
                ;;<executor> parameter to thread and the rule is to pass the account that
                ;;actually initiates. That is <patron>: the @doc above records that running this
                ;;requires TS01-A's admin keyset, so the caller IS the admin and the admin is
                ;;paying. Correct today, and it must become this module's own <executor> at its
                ;;turn -- `executor = patron` is a considered choice here, never a default.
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
        @doc "Toggle Open For Bussines. Must be on to acquire Assets"
        (with-capability (P|TALOS-SUMMONER)
            (let
                (
                    (ref-DALOS-G:module{OuronetDalosV3} DALOS)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                )
                ;;GASLESS admin path: this Talos A_ wrapper takes no patron, so the core's patron
                ;;slot carries the Ouronet system account, read from the same source
                ;;TS01-A's GASLESS-PATRON constant resolves to. The EXECUTOR is threaded: the
                ;;admin keyset says the call MAY happen, the executor says who made it happen.
                (ref-DEMIPAD::A_ToggleOpenForBusiness (ref-DALOS-G::GOV|DALOS|SC_NAME) executor asset-id toggle)
            )
        )
    )
    (defun A_DefinePrice (executor:string asset-id:string price:object)
        @doc "Updates Price Object for an Asset"
        (with-capability (P|TALOS-SUMMONER)
            (let
                (
                    (ref-DALOS-G:module{OuronetDalosV3} DALOS)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                )
                ;;GASLESS admin path: this Talos A_ wrapper takes no patron, so the core's patron
                ;;slot carries the Ouronet system account, read from the same source
                ;;TS01-A's GASLESS-PATRON constant resolves to. The EXECUTOR is threaded: the
                ;;admin keyset says the call MAY happen, the executor says who made it happen.
                (ref-DEMIPAD::A_DefinePrice (ref-DALOS-G::GOV|DALOS|SC_NAME) executor asset-id price)
            )
        )
    )
    (defun A_ToggleRetrieval (executor:string asset-id:string toggle:bool)
        @doc "Retrieval ON allows Asset Owners to retrieve their Asssets that still exist on the Launchpad"
        (with-capability (P|TALOS-SUMMONER)
            (let
                (
                    (ref-DALOS-G:module{OuronetDalosV3} DALOS)
                    (ref-DEMIPAD:module{DemiourgosLaunchpadV3} DEMIPAD)
                )
                ;;GASLESS admin path: this Talos A_ wrapper takes no patron, so the core's patron
                ;;slot carries the Ouronet system account, read from the same source
                ;;TS01-A's GASLESS-PATRON constant resolves to. The EXECUTOR is threaded: the
                ;;admin keyset says the call MAY happen, the executor says who made it happen.
                (ref-DEMIPAD::A_ToggleRetrieval (ref-DALOS-G::GOV|DALOS|SC_NAME) executor asset-id toggle)
            )
        )
    )
    (defun DEMIPAD|C_Deposit (patron:string executor:string asset-id:string amount-in-dollars:decimal type:integer direct-injection:bool max-cost:decimal)
        @doc "Sovereign launchpad DEPOSIT Talos op — the citizen sales call this to move a buyer's \
            \ STOA/OURS working-token into the Launchpad against <asset-id>. <type> 0 = Native STOA \
            \ (wrapped), 1 = OWS; <max-cost> is the buyer's dollar slippage ceiling (sentinel < 0 = \
            \ slippage off). IGNIS billed on patron here; the sale composes it Sigma-wise with its \
            \ asset-transfer Talos op."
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
    ;;
    (defun DEMIPAD|C_Withdraw (patron:string executor:string asset-id:string type:integer destination:string)
        @doc "Withdraws all cumulated Tokens in the Launchpad, gathered through sale \
            \ Type 1 = WSTOA \
            \ Type 2 = SSTOA \
            \ Type 3 = OURO "
        (with-capability (P|TS)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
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
    ;;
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
    ;;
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

