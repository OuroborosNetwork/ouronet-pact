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
                (ref-DALOS:module{OuronetDalosV4} DALOS)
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
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_IssueTrueFungibleScore. IGNIS GAS|ISSUE-SCORE + STOA 'smart'."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_IssueOrtoFungibleScore. IGNIS GAS|ISSUE-SCORE + STOA 'smart'."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_IssueSemiFungibleScore. IGNIS GAS|ISSUE-SCORE + STOA 'smart'."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_IssueNonFungibleScore. IGNIS GAS|ISSUE-SCORE + STOA 'smart'."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
    (defun INFO_AQP-SCR|SetDebSlot:object{OuronetInfoV4.ClientInfo}
        (patron:string ouronet-account:string position:integer score-entity-id:string)
        @doc "Cost preview for AQP-SCR|C_SetDebSlot. Reports the account's CURRENT capacity and \
            \ occupancy, because the only thing that can refuse this call -- other than ownership \
            \ -- is a position outside what the live Elite tier grants."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: allocate (or clear, with BAR) one DEB slot."
                 "An entity in a slot has your Elite DEB applied to it. An entity NOT in one is multiplied by 1.0 -- unboosted, which is a value, not a fault."
                 "Capacity is 1 + your small Elite tier. Slots auto-fill as you stake; when full nothing is evicted, so this is how you choose."]
                [(format "Account {}: {} of {} slot(s) in use. Setting position {} to {}."
                    [(ref-I|OURONET::OI|UC_ShortAccount ouronet-account)
                     (at "active" (ref-SCR::UR_DebAllocation ouronet-account))
                     (ref-SCR::URC_DebSlotCapacityOf ouronet-account)
                     position score-entity-id])
                 (if (>= position (ref-SCR::URC_DebSlotCapacityOf ouronet-account))
                     "REFUSED: that position is beyond what your current Elite tier grants. Raise the tier or pick a lower position."
                     "Position is within your current capacity.")]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                        (ref-SCR::URCi_SetDebSlot ouronet-account [score-entity-id])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|SetBoostSlot:object{OuronetInfoV4.ClientInfo}
        (patron:string ouronet-account:string boost-class-id:string position:integer
         score-entity-id:string)
        @doc "Cost preview for AQP-SCR|C_SetBoostSlot. Seven slots per boost class, flat -- so \
            \ unlike the DEB allocation the capacity never moves and the only refusals are \
            \ ownership, an out-of-range position, and an entity that does not exist."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: allocate (or clear, with BAR) one of seven boost slots for ONE boost class."
                 "An entity in a slot takes your aggregate promile in that class. An entity not in one takes 0.0 -- no boost."
                 "Seven is a flat bound per class and does not change with your Elite tier."]
                [(format "Account {}, class {}: {} of 7 slot(s) in use. Setting position {} to {}."
                    [(ref-I|OURONET::OI|UC_ShortAccount ouronet-account) boost-class-id
                     (at "active" (ref-SCR::UR_BoostAllocation ouronet-account boost-class-id))
                     position score-entity-id])
                 (if (>= position 7)
                     "REFUSED: positions are 0..6."
                     "Position is in range.")]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                        (ref-SCR::URCi_SetBoostSlot ouronet-account [boost-class-id score-entity-id])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-SCR|RotateScoreOwnership:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string new-owner-konto:string)
        @doc "Cost preview for AQP-SCR|C_RotateScoreOwnership. IGNIS 'ignis|medium' tier; no STOA."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_ControlScore. IGNIS 'ignis|medium' tier; no STOA."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_CreateScoreBoostClassLink. IGNIS 'ignis|biggest' tier; no STOA."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_CreateScoreBoostLink. IGNIS 'ignis|biggest' tier; no STOA."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_SetSingleShareWeight. IGNIS 'ignis|medium' tier; no STOA. \
            \ Reversible, but refused unless the score is empty (vacate first) and not drift-locked."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_EnableDebBoost. IGNIS 'ignis|medium' tier; no STOA. Irreversible."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_LockScoreDrift. IGNIS only; no STOA. IRREVERSIBLE -- and \
            \ the preview says what it costs the score afterwards, not just what it costs now: a \
            \ locked score can never acquire deb-boost or a boost-class link."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_IssueTriplet. IGNIS GAS|ISSUE-TRIPLET; no STOA."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_IssueSingleScoreModel. IGNIS GAS|ISSUE-SCORE-MODEL; no STOA."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_CombineTripletScoreModel. IGNIS GAS|ISSUE-SCORE-MODEL; no STOA."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_IssueScoreFromModel. IGNIS GAS|ISSUE-SCORE-MODEL; no STOA."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_IssueSemiFungibleScoreDefinition. IGNIS = count × 'ignis|big'; no STOA."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_IssueNonFungibleScoreDefinition. IGNIS = count × 'ignis|biggest'; no STOA."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
        @doc "Cost preview for AQP-SCR|C_IssueNonFungibleSetScoreDefinition. IGNIS = count × 'ignis|biggest'; no STOA."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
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
    ;;
    ;;[AQP-POOL] Pools (config)
    (defun INFO_AQP-POOL|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-name:string asset-id:string aqp-class:integer)
        @doc "Cost preview for AQP-POOL|C_Issue. IGNIS GAS|ISSUE-POOL + STOA 'smart'."
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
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
        @doc "Cost preview for AQP-POOL|C_AddScore. IGNIS GAS|ADD-SCORE; no STOA."
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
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
        @doc "Cost preview for AQP-POOL|C_RevokeScore. IGNIS GAS|REVOKE-SCORE; no STOA."
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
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
        @doc "Cost preview for AQP-POOL|C_EnablePoolStake. IGNIS GAS|SET-POOL-STAKE; no STOA."
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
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
        @doc "Cost preview for AQP-POOL|C_DisablePoolStake. IGNIS GAS|SET-POOL-STAKE; no STOA."
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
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
        @doc "Cost preview for AQP-POOL|C_SyncTrueFungibleAnchors. FULL IGNIS: GAS|SYNC-TF-ANCHORS gas leg + \
            \ state-dependent ANK anchor-repair (ignis|small x live TF anchors) + biggest-tier sync-count stamp; no STOA."
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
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
        @doc "Cost preview for AQP-POOL|CC_SyncSemiFungibleAnchors. FULL IGNIS: GAS|SYNC-COLLECTABLE-ANCHORS gas leg + \
            \ state-dependent ANK anchor-repair (ignis|small x live SF anchors) + biggest-tier sync-count stamp; no STOA."
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Repair a beneficiary's Semi-Fungible anchor slots after a stake."
                     "Full IGNIS shown: gas + per-anchor repair + sync-count stamp (reconstructed byte-for-byte)."
                     "Executes via TS02-C3.AQP-POOL|CC_SyncSemiFungibleAnchors."]
                    [(format "SF anchors synced for {} on DPSF {}." [(ref-I|OURONET::OI|UC_ShortAccount beneficiary-id) dpsf-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-AQP::URCi_SyncCollectableAnchorsFull beneficiary-id dpsf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        
        ))
    (defun INFO_AQP-POOL|SyncNonFungibleAnchors:object{OuronetInfoV4.ClientInfo}
        (patron:string beneficiary-id:string dpnf-id:string)
        @doc "Cost preview for AQP-POOL|CC_SyncNonFungibleAnchors. FULL IGNIS: GAS|SYNC-COLLECTABLE-ANCHORS gas leg + \
            \ state-dependent ANK anchor-repair (ignis|small x live NF anchors) + biggest-tier sync-count stamp; no STOA."
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Repair a beneficiary's Non-Fungible anchor slots after a stake."
                     "Full IGNIS shown: gas + per-anchor repair + sync-count stamp (reconstructed byte-for-byte)."
                     "Executes via TS02-C3.AQP-POOL|CC_SyncNonFungibleAnchors."]
                    [(format "NF anchors synced for {} on DPNF {}." [(ref-I|OURONET::OI|UC_ShortAccount beneficiary-id) dpnf-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-AQP::URCi_SyncCollectableAnchorsFull beneficiary-id dpnf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        
        ))
    ;;<---- stake / unstake (multi-leg reconstructed cost) ---->
    (defun INFO_AQP-POOL|StakeTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @doc "Cost preview for AQP-POOL|CC_StakeTrueFungible. Full multi-leg IGNIS (transfer + tracker + rollup \
            \ + RPS + anchor + score-delta + book + checkpoint); no STOA. Cost reconstructed byte-for-byte."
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
        @doc "Cost preview for AQP-POOL|CC_UnstakeTrueFungible. Same legs as stake with the custody transfer \
            \ reversed (vault→owner); no STOA. Cost reconstructed byte-for-byte."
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
        @doc "Cost preview for AQP-POOL|CC_StakeOrtoFungible. Multi-leg IGNIS (transfer + tracker×|nonces| + RPS \
            \ + class-matched score-delta + book + checkpoint); no STOA. Reconstructed byte-for-byte."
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
        @doc "Cost preview for AQP-POOL|CC_UnstakeOrtoFungible. Same legs as OF stake; no STOA. Reconstructed byte-for-byte."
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
        @doc "Cost preview for AQP-POOL|CCp_StakeSpecialCustodial. \
            \ IDENTICAL IGNIS TO AN ORDINARY ORTO STAKE, and that is a fact about the code rather \
            \ than an approximation: custody runs the SAME phase chain (`XI_OrtoStakePhases`) and \
            \ differs only in which account goes in the tracker's owner column. \
            \ `URCi_OrtoFungibleStakeFlow` does not read that column -- its legs are the transfer, \
            \ the per-nonce tracker write, the settle bundle, the score delta, the book and the \
            \ checkpoint -- so the quote is exact, not a stand-in. No STOA."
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
        @doc "Cost preview for AQP-POOL|CCp_ReleaseSpecialCustodial. TWO LEGS, because the release \
            \ does two things: it unwinds the stake (the orto flow in the UNSTAKE direction, over \
            \ the single nonce) and it dissolves the batch through `VST::XE_Unsleep`. Both legs \
            \ are reconstructed from the same cost readers the execution path calls. No STOA. \
            \ \
            \ PERMISSIONLESS, so the patron quoted here need not be the beneficiary -- anyone may \
            \ pay to finish a matured release, and the native tokens still go to the staker."
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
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
        @doc "Cost preview for AQP-POOL|CC_ReassignOrtoStakeBeneficiary. RENAMED from \
            \ INFO_AQP-POOL|ReassignCustodialBeneficiary, 2026-10-11 -- custody is retired, \
            \ this covers any staked sleeping position. The orto phase chain priced TWICE over \
            \ one nonce, reconstructed from the same reader the execution path uses. No STOA. \
            \ \
            \ NO ASSET MOVES, but the quote still carries a transfer leg per run, because \
            \ `URCi_OrtoFungibleStakeFlow` prices that leg direction-independently."
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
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
        @doc "Cost preview for AQP-POOL|CC_ReassignCollectableStakeBeneficiary -- the NFT/SFT \
            \ counterpart of INFO_AQP-POOL|ReassignOrtoStakeBeneficiary. No maturity lock applies \
            \ to a collectable; this previews redirecting earnings on an already-staked nonce. \
            \ No STOA."
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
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
        @doc "Cost preview for AQP-POOL|CC_ReassignTrueFungibleStakeBeneficiary -- the TF \
            \ counterpart of INFO_AQP-POOL|ReassignOrtoStakeBeneficiary. The TF phase chain priced \
            \ TWICE over <amount>, reconstructed from the same reader the execution path uses. \
            \ No STOA. \
            \ \
            \ NO ASSET MOVES, but the quote still carries a transfer leg per run, because \
            \ `URCi_TrueFungibleStakeFlow` prices that leg direction-independently."
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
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
        @doc "Cost preview for AQP-POOL|CC_StakeSemiFungibleCollectable (DPSF, son=true / class-3). Multi-leg IGNIS \
            \ (transfer + tracker×|nonces| + rollup×|nonces| + RPS + flat anchor + class-3 score-delta + book + checkpoint); no STOA."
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
        @doc "Cost preview for AQP-POOL|CC_UnstakeSemiFungibleCollectable (DPSF, son=true / class-3). Same legs as SF stake; \
            \ nonce-amounts is caller-supplied (the staked quantities — owner no longer holds them). No STOA."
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
        @doc "Cost preview for AQP-POOL|CC_StakeNonFungibleCollectable (DPNF, son=false / class-4). Multi-leg IGNIS \
            \ (transfer + tracker×|nonces| + rollup×|nonces| + RPS + flat anchor + class-4 score-delta + book + checkpoint); no STOA."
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
        @doc "Cost preview for AQP-POOL|CC_UnstakeNonFungibleCollectable (DPNF, son=false / class-4). Same legs as NF stake; \
            \ nonce-amounts is caller-supplied (the staked quantities — owner no longer holds them). No STOA."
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
    ;;<---- vacate lifecycle (fixed-cost endpoints) ---->
    (defun INFO_AQP-POOL|BatchVacateTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV12.VCT|VacateTfLeg}])
        @doc "Cost preview for AQP-POOL|Cp_BatchVacateTrueFungible. Multi-leg IGNIS (per-leg \
            \ tracker-zero + per-beneficiary unwind + one bulk transfer); no STOA. Fed the same \
            \ dirty-read <legs> slice the exec is fed."
        (let ((ref-VCT:module{AcquisitionVacateV14} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-vacate one DPTF asset's owner-legs out of the pool."
                     "Executes via TS02-C3.AQP-POOL|Cp_BatchVacateTrueFungible."]
                    [(format "Batch-vacated {} legs of {} from pool {}." [(length legs) dptf-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchVacateTrueFungible pool-id dptf-id legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        
        ))
    (defun INFO_AQP-POOL|BatchVacateOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV12.VCT|VacateNonceLeg}])
        @doc "Cost preview for AQP-POOL|Cp_BatchVacateOrtoFungible. Multi-leg IGNIS (bulk DPOF \
            \ transfer + per-nonce tracker + per-beneficiary score unwind); no STOA. Fed the same \
            \ dirty-read nonce <legs> slice the exec is fed."
        (let ((ref-VCT:module{AcquisitionVacateV14} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-vacate one DPOF asset's owner nonce-legs out of the pool."
                     "Executes via TS02-C3.AQP-POOL|Cp_BatchVacateOrtoFungible."]
                    [(format "Batch-vacated {} nonce-legs of {} from pool {}." [(length legs) dpof-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchVacateOrtoFungible pool-id dpof-id legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        
        ))
    (defun INFO_AQP-POOL|BatchVacateCollectables:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV12.VCT|VacateNonceLeg}])
        @doc "Cost preview for AQP-POOL|Cp_BatchVacateCollectables (son=DPSF true / DPNF false). \
            \ Multi-leg IGNIS (bulk transfer + per-nonce tracker + rollup + flat anchor + per- \
            \ beneficiary class-matched score unwind); no STOA. Fed the dirty-read nonce <legs>."
        (let ((ref-VCT:module{AcquisitionVacateV14} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-vacate one collectable collection's owner nonce-legs out of the pool."
                     "Executes via TS02-C3.AQP-POOL|Cp_BatchVacateCollectables."]
                    [(format "Batch-vacated {} nonce-legs of {} (son={}) from pool {}." [(length legs) collectable-id son pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchVacateCollectables pool-id collectable-id son legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        
        ))
    (defun INFO_AQP-POOL|BatchDrainTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV12.VCT|VacateTfLeg}])
        @doc "Cost preview for AQP-POOL|CCp_BatchDrainTrueFungible. Score-free drain: per-leg \
            \ tracker-zero + rollup, settle-on-last-drain only for beneficiaries fully drained \
            \ this round (live UserUnn), then one bulk transfer; no STOA. Fed the dirty-read legs."
        (let ((ref-VCT:module{AcquisitionVacateV14} AQP-VCT))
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
        (patron:string pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV12.VCT|VacateNonceLeg}])
        @doc "Cost preview for AQP-POOL|Cp_BatchDrainOrtoFungible. Score-free drain: bulk DPOF \
            \ transfer + per-nonce tracker + settle-on-last-drain (no anchor); no STOA. Fed the legs."
        (let ((ref-VCT:module{AcquisitionVacateV14} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-drain one DPOF asset's owner nonce-legs out of the pool (score-free)."
                     "Executes via TS02-C3.AQP-POOL|Cp_BatchDrainOrtoFungible."]
                    [(format "Batch-drained {} nonce-legs of {} from pool {}." [(length legs) dpof-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchDrainOrtoFungible pool-id dpof-id legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        
        ))
    (defun INFO_AQP-POOL|BatchDrainCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV12.VCT|VacateNonceLeg}])
        @doc "Cost preview for AQP-POOL|Cp_BatchDrainCollectable (son=DPSF true / DPNF false). \
            \ Score-free drain: bulk transfer + per-leg tracker + rollup + flat anchor + settle- \
            \ on-last-drain; no STOA. Fed the dirty-read nonce <legs>."
        (let ((ref-VCT:module{AcquisitionVacateV14} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-drain one collectable collection's owner nonce-legs out of the pool (score-free)."
                     "Executes via TS02-C3.AQP-POOL|Cp_BatchDrainCollectable."]
                    [(format "Batch-drained {} nonce-legs of {} (son={}) from pool {}." [(length legs) collectable-id son pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchDrainCollectable pool-id collectable-id son legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        
        ))
    (defun INFO_AQP-POOL|VacateTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        @doc "Cost preview for AQP-POOL|CC_VacateTrueFungible -- the pool's WHOLE TrueFungible \
            \ side, every live DPTF lane including the F| frozen ones. No STOA. \
            \ \
            \ TAKES ONLY A POOL ID, unlike INFO_AQP-POOL|FullVacate, which is handed its lane \
            \ plan because its caller has already scanned. `URCi_VacateTrueFungible` performs \
            \ the same scan the exec does, so this is previewable from what the user has in \
            \ front of them."
        (let ((ref-VCT:module{AcquisitionVacateV14} AQP-VCT))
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
        @doc "Cost preview for AQP-POOL|CC_VacateOrtoFungible -- ONE OrtoFungible satellite of a \
            \ pool, not the pool. A class-1 pool has a TF leg plus one or more OF satellites; \
            \ this prices one of them. No STOA."
        (let ((ref-VCT:module{AcquisitionVacateV14} AQP-VCT))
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
        @doc "Cost preview for AQP-POOL|CC_VacateSemiFungible -- ONE DPSF collection of a pool. \
            \ The DPSF and DPNF previews differ only in which side of the shared reader they \
            \ select, so they are separate functions rather than one with a flag: a client that \
            \ passed the wrong flag would quote the other asset's cost and never know."
        (let ((ref-VCT:module{AcquisitionVacateV14} AQP-VCT))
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
        @doc "Cost preview for AQP-POOL|CC_VacateNonFungible -- ONE DPNF collection of a pool. \
            \ See the DPSF sibling for why these are two functions and not one."
        (let ((ref-VCT:module{AcquisitionVacateV14} AQP-VCT))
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
         tf-lanes:[object{AcquisitionSchemasV12.VCT|VacateTfLane}]
         of-lanes:[object{AcquisitionSchemasV12.VCT|VacateNonceLane}]
         coll-lanes:[object{AcquisitionSchemasV12.VCT|VacateNonceLane}]
         coll-son:bool)
        @doc "Cost preview for AQP-POOL|CC_FullVacate — the single-tx whole-pool vacate. Sums the \
            \ per-asset vacate cost across every dirty-read lane (TF + OF satellites + collectables); \
            \ no STOA. Fed the same lane plan the exec's phase-1 scan builds."
        (let ((ref-VCT:module{AcquisitionVacateV14} AQP-VCT))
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
        @doc "Cost preview for AQP-POOL|C_FinalizeVacate. IGNIS one flat 'ignis|medium' tier (05_VCT:3016); no STOA."
        (let ((ref-VCT:module{AcquisitionVacateV14} AQP-VCT))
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
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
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
        @doc "Cost preview for AQP-POOL|CCp_BackfillScoreSlice — one fed slice of the re-rate sweep. \
            \ PRICED PER HOLDER, matching the execution path exactly: the transaction recomputes \
            \ one target and writes one delta per account. So the quote SCALES with the slice the \
            \ caller intends to send, which is what makes it usable for sizing -- a flat price \
            \ would make a 1-account slice cost what a 40-account slice costs. No STOA."
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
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
        @doc "Cost preview for AQP-POOL|C_BeginScoreRevoke — phase 1 of 3. Flat 'setup' component: \
            \ vacate the score's pool slot and freeze the pool. No STOA."
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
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
        @doc "Cost preview for AQP-POOL|Cp_DrainScoreSlice — phase 2 of 3, one fed slice. \
            \ PRICED PER HOLDER for the same reason as the re-rate slice: one read and one delta \
            \ write each, so the quote tracks the slice the caller means to send. No STOA."
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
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
        @doc "Cost preview for AQP-POOL|CC_FinalizeScoreRevoke — phase 3 of 3. Flat 'setup' \
            \ component: cut the aqpool-link once the drain has reached zero. Refused while any \
            \ holder still carries a base for the score. No STOA."
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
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
    ;;
    ;;[AQP-FVT] Farms / Vaults / Treasuries (config + rewards)
    ;;==========================================================================================
    ;;THE ELEVEN AQP-STAKE PREVIEWS, 2026-12-22
    ;;==========================================================================================
    ;;WHY THEY EXIST. PureV76 shipped `AQP-STAKE`|s eleven SHORT client twins ahead of their cost
    ;;previews, and `_registry.py --check` is fatal on an entrypoint a client cannot quote:
    ;;`generate-execution-specs.py` emits such an entrypoint as the string `"no INFO preview"`
    ;;rather than a spec, so the Papyrus has nothing to render and the cheap path cannot be driven
    ;;from the UI AT ALL. The round|s own Integration chapter had predicted exactly this -- "a
    ;;client that assumes a preview exists because the count says so today is relying on a
    ;;coincidence this chapter has already watched break once" -- and this is the second break,
    ;;eleven at once. A PREVIEW BELONGS IN THE SAME ROUND AS THE ENTRYPOINT IT PRICES.
    ;;
    ;;EACH IS ITS LONG SIBLING|S BODY WITH TWO STRINGS CHANGED -- the function name and the
    ;;"Executes via" line. Nothing else moves, and that is the point rather than laziness: the
    ;;golden rule of `info-module-procedure.md` is that a preview mirrors the execution|s cost
    ;;logic BYTE FOR BYTE, and here the two executions bill IDENTICALLY. `AQP-STAKE|C_*` reaches
    ;;the same `XE_*WithBundle(s)` door its `AQP-POOL|CC_*` sibling|s flow ends at, returns the
    ;;cumulator that door builds, and quotes through the SAME `URCi_`. The twins differ only in
    ;;building their settle bundle from an index instead of scanning every reward lane -- a GAS
    ;;difference the station pays, never an IGNIS one the user pays.
    ;;
    ;;SO A DIVERGENCE HERE IS A DEFECT, NOT A DESIGN CHOICE. If a sibling|s price logic changes,
    ;;both previews must move together; they were generated from the siblings mechanically so the
    ;;first version could not drift by transcription.
    ;;==========================================================================================
    (defun INFO_AQP-STAKE|StakeTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @doc "Cost preview for AQP-STAKE|C_StakeTrueFungible. Full multi-leg IGNIS (transfer + tracker + rollup \
            \ + RPS + anchor + score-delta + book + checkpoint); no STOA. Cost reconstructed byte-for-byte."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Stake a True-Fungible amount into the pool for a beneficiary."
                 "Executes via TS02-C3.AQP-STAKE|C_StakeTrueFungible."]
                [(format "Staked {} of {} into pool {} for {}." [amount dptf-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_TrueFungibleStakeFlow pool-id owner-id beneficiary-id dptf-id amount true))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-STAKE|UnstakeTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @doc "Cost preview for AQP-STAKE|C_UnstakeTrueFungible. Same legs as stake with the custody transfer \
            \ reversed (vault→owner); no STOA. Cost reconstructed byte-for-byte."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Unstake a True-Fungible amount from the pool."
                 "Executes via TS02-C3.AQP-STAKE|C_UnstakeTrueFungible."]
                [(format "Unstaked {} of {} from pool {} for {}." [amount dptf-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_TrueFungibleStakeFlow pool-id owner-id beneficiary-id dptf-id amount false))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-STAKE|StakeOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer])
        @doc "Cost preview for AQP-STAKE|C_StakeOrtoFungible. Multi-leg IGNIS (transfer + tracker×|nonces| + RPS \
            \ + class-matched score-delta + book + checkpoint); no STOA. Reconstructed byte-for-byte."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Stake whole Orto-Fungible nonces into the pool for a beneficiary."
                 "Executes via TS02-C3.AQP-STAKE|C_StakeOrtoFungible."]
                [(format "Staked {} nonces of {} into pool {} for {}." [(length nonces) dpof-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_OrtoFungibleStakeFlow pool-id owner-id beneficiary-id dpof-id nonces true))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-STAKE|UnstakeOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer])
        @doc "Cost preview for AQP-STAKE|C_UnstakeOrtoFungible. Same legs as OF stake; no STOA. Reconstructed byte-for-byte."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Unstake whole Orto-Fungible nonces from the pool."
                 "Executes via TS02-C3.AQP-STAKE|C_UnstakeOrtoFungible."]
                [(format "Unstaked {} nonces of {} from pool {} for {}." [(length nonces) dpof-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_OrtoFungibleStakeFlow pool-id owner-id beneficiary-id dpof-id nonces false))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-STAKE|StakeSemiFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer])
        @doc "Cost preview for AQP-STAKE|C_StakeSemiFungibleCollectable (DPSF, son=true / class-3). Multi-leg IGNIS \
            \ (transfer + tracker×|nonces| + rollup×|nonces| + RPS + flat anchor + class-3 score-delta + book + checkpoint); no STOA."
        (let ((ref-DPDC:module{DpdcV4} DPDC))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Stake Semi-Fungible collectable nonces (DPSF) into the pool for a beneficiary."
                     "Executes via TS02-C3.AQP-STAKE|C_StakeSemiFungibleCollectable."]
                    [(format "Staked {} DPSF nonces of {} into pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id true nonces
                            (ref-DPDC::UR_AccountNoncesSupplies owner-id collectable-id true nonces) true))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [(length nonces)])
            )
        
        ))
    (defun INFO_AQP-STAKE|UnstakeSemiFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @doc "Cost preview for AQP-STAKE|C_UnstakeSemiFungibleCollectable (DPSF, son=true / class-3). Same legs as SF stake; \
            \ nonce-amounts is caller-supplied (the staked quantities — owner no longer holds them). No STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Unstake Semi-Fungible collectable nonces (DPSF) from the pool."
                 "Executes via TS02-C3.AQP-STAKE|C_UnstakeSemiFungibleCollectable."]
                [(format "Unstaked {} DPSF nonces of {} from pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id true nonces nonce-amounts false))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-STAKE|StakeNonFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer])
        @doc "Cost preview for AQP-STAKE|C_StakeNonFungibleCollectable (DPNF, son=false / class-4). Multi-leg IGNIS \
            \ (transfer + tracker×|nonces| + rollup×|nonces| + RPS + flat anchor + class-4 score-delta + book + checkpoint); no STOA."
        (let ((ref-DPDC:module{DpdcV4} DPDC))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Stake Non-Fungible collectable nonces (DPNF) into the pool for a beneficiary."
                     "Executes via TS02-C3.AQP-STAKE|C_StakeNonFungibleCollectable."]
                    [(format "Staked {} DPNF nonces of {} into pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id false nonces
                            (ref-DPDC::UR_AccountNoncesSupplies owner-id collectable-id false nonces) true))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [(length nonces)])
            )
        
        ))
    (defun INFO_AQP-STAKE|UnstakeNonFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @doc "Cost preview for AQP-STAKE|C_UnstakeNonFungibleCollectable (DPNF, son=false / class-4). Same legs as NF stake; \
            \ nonce-amounts is caller-supplied (the staked quantities — owner no longer holds them). No STOA."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Unstake Non-Fungible collectable nonces (DPNF) from the pool."
                 "Executes via TS02-C3.AQP-STAKE|C_UnstakeNonFungibleCollectable."]
                [(format "Unstaked {} DPNF nonces of {} from pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id false nonces nonce-amounts false))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-STAKE|ReassignOrtoStakeBeneficiary:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner:string current-beneficiary:string
         new-beneficiary:string dpof-id:string nonce:integer)
        @doc "Cost preview for AQP-STAKE|C_ReassignOrtoStakeBeneficiary. RENAMED from \
            \ INFO_AQP-POOL|ReassignCustodialBeneficiary, 2026-10-11 -- custody is retired, \
            \ this covers any staked sleeping position. The orto phase chain priced TWICE over \
            \ one nonce, reconstructed from the same reader the execution path uses. No STOA. \
            \ \
            \ NO ASSET MOVES, but the quote still carries a transfer leg per run, because \
            \ `URCi_OrtoFungibleStakeFlow` prices that leg direction-independently."
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Redirect who earns from an already-staked sleeping position — the owner and the position are unchanged."
                     "Requires the OWNER's signature — they decide who earns, as they did at the original stake."
                     "Executes via TS02-C3.AQP-STAKE|C_ReassignOrtoStakeBeneficiary."]
                    [(format "Nonce {} of {} in pool {} now earns for {} instead of {}." [nonce dpof-id pool-id (ref-I|OURONET::OI|UC_ShortAccount new-beneficiary) (ref-I|OURONET::OI|UC_ShortAccount current-beneficiary)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-FVT::URCi_ReassignOrtoStakeBeneficiary pool-id owner current-beneficiary new-beneficiary dpof-id nonce))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [nonce])
            )
        
        ))
    (defun INFO_AQP-STAKE|ReassignTrueFungibleStakeBeneficiary:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner:string current-beneficiary:string
         new-beneficiary:string dptf-id:string amount:decimal)
        @doc "Cost preview for AQP-STAKE|C_ReassignTrueFungibleStakeBeneficiary -- the TF \
            \ counterpart of INFO_AQP-POOL|ReassignOrtoStakeBeneficiary. The TF phase chain priced \
            \ TWICE over <amount>, reconstructed from the same reader the execution path uses. \
            \ No STOA. \
            \ \
            \ NO ASSET MOVES, but the quote still carries a transfer leg per run, because \
            \ `URCi_TrueFungibleStakeFlow` prices that leg direction-independently."
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Redirect who earns from an already-staked true-fungible position — the owner and the position are unchanged."
                     "Requires the OWNER's signature — they decide who earns, as they did at the original stake."
                     "Executes via TS02-C3.AQP-STAKE|C_ReassignTrueFungibleStakeBeneficiary."]
                    [(format "{} of {} in pool {} now earns for {} instead of {}." [amount dptf-id pool-id (ref-I|OURONET::OI|UC_ShortAccount new-beneficiary) (ref-I|OURONET::OI|UC_ShortAccount current-beneficiary)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-FVT::URCi_ReassignTrueFungibleStakeBeneficiary pool-id owner current-beneficiary new-beneficiary dptf-id amount))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [amount])
            )
        
        ))
    (defun INFO_AQP-STAKE|ReassignCollectableStakeBeneficiary:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner:string current-beneficiary:string
         new-beneficiary:string collectable-id:string son:bool nonce:integer nonce-amount:integer)
        @doc "Cost preview for AQP-STAKE|C_ReassignCollectableStakeBeneficiary -- the NFT/SFT \
            \ counterpart of INFO_AQP-POOL|ReassignOrtoStakeBeneficiary. No maturity lock applies \
            \ to a collectable; this previews redirecting earnings on an already-staked nonce. \
            \ No STOA."
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Redirect who earns from an already-staked NFT/SFT — the owner and the position are unchanged."
                     "Requires the OWNER's signature — they decide who earns, as they did at the original stake."
                     "Executes via TS02-C3.AQP-STAKE|C_ReassignCollectableStakeBeneficiary."]
                    [(format "Nonce {} of {} in pool {} now earns for {} instead of {}." [nonce collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount new-beneficiary) (ref-I|OURONET::OI|UC_ShortAccount current-beneficiary)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-FVT::URCi_ReassignCollectableStakeBeneficiary pool-id owner current-beneficiary new-beneficiary collectable-id son nonce nonce-amount))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [nonce])
            )
        
        ))
    (defun INFO_AQP-FVT|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-name:string owner-konto:string fvt-class:integer common-denominator:string)
        @doc "Cost preview for AQP-FVT|C_Issue. IGNIS GAS|ISSUE-FVT + STOA 'smart'."
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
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
        @doc "Cost preview for AQP-FVT|C_RotateOwnership. IGNIS 'ignis|medium'; no STOA."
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
        @doc "Cost preview for AQP-FVT|C_Control. IGNIS 'ignis|medium'; no STOA."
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
        @doc "Cost preview for AQP-FVT|C_SetCommonDenominator. IGNIS GAS|SET-COMMON-DENOMINATOR; no STOA."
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
        @doc "Cost preview for AQP-FVT|C_SetMosaic. IGNIS GAS|SET-MOSAIC; no STOA."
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
        @doc "Cost preview for AQP-FVT|C_RecomputeMemberCounts. PERMISSIONLESS -- anyone may \
            \ call it; the FVT OWNER is billed, because a stranger fixing somebody's counters \
            \ should not pay for the privilege."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Recompute a farm's enabled/disabled member counters from its membership."
                     "Executes via TS02-C3.AQP-FVT|C_RecomputeMemberCounts. Permissionless."]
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
        @doc "Cost preview for AQP-FVT|C_LatchFarmTemplate. Reports what the template WOULD be \
            \ pinned to, so the owner sees the shape before committing the farm to it."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
                     (if (ref-RPS::URC_FvtIzLatched fvt-id)
                         "Already latched -- clear the template first, which needs every member disabled."
                         (let
                             (
                                 (m:[string] (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id))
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
        @doc "Cost preview for AQP-FVT|C_ClearFarmTemplate. Reports whether the farm is empty \
            \ enough to clear, since that is the condition most likely to refuse."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        @doc "Cost preview for AQP-FVT|C_RegisterScoreEntity. Says WHICH of the two outcomes the \
            \ caller will get -- admitted now, or pending -- because that is decided by whether \
            \ the registrant is the farm owner and is the thing a caller most needs to know."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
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
        @doc "Cost preview for AQP-FVT|C_AdmitScoreEntity. Reports who registered it, since the \
            \ farm owner is accepting somebody else's score and that is the decision being made."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        @doc "Cost preview for AQP-FVT|C_RejectScoreEntity. Reports whether a row is actually \
            \ THERE to decline, because \"no standing registration\" is the only way this \
            \ refuses -- no admission gate runs on a rejection, so nothing else can turn it \
            \ away. Takes `executor` where INFO_AQP-FVT|AdmitScoreEntity does not: the panel \
            \ that offers reject and withdraw side by side needs to say which of the two the \
            \ signed-in account is entitled to, and that is decided by who it is."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                ;;SHORTENED ACCOUNTS (StoicSyntax §7.22): an Ouronet account is ~60 characters and
                ;;runs off the edge of every panel that shows it. `enforce` messages are exempt --
                ;;there the full account IS the point -- but a client-facing preview is not.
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
        @doc "Cost preview for AQP-FVT|C_WithdrawScoreEntity. Reports whether THIS executor is \
            \ the stored registrant, which is the whole gate: the row records who OFFERED the \
            \ score, not who owns it now, so a score that changed hands leaves the new owner \
            \ unable to withdraw and the original registrant still able to. That distinction \
            \ is invisible from the outside, so the preview states it."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                ;;SHORTENED ACCOUNTS (StoicSyntax §7.22) -- see INFO_AQP-FVT|RejectScoreEntity above.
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
        @doc "Cost preview for AQP-FVT|C_SetSplitMode. IGNIS GAS|SET-SPLIT-MODE; no STOA. Reports the farm's current \
            \ reward-split mode alongside the requested one."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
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
        @doc "Cost preview for AQP-FVT|C_LatchStreamEligible -- the one-way streaming latch. HEAVY: \
            \ latching scans every enabled member and requires each to be drift-locked, so the \
            \ quoted cost carries that scan. Irreversible, and it permanently narrows what the FVT \
            \ may admit afterwards."
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Permanently latch an FVT as eligible for time-streamed injects (irreversible)." "Executes via TS02-C3.AQP-FVT|C_LatchStreamEligible."]
                    [(format "FVT {} stream-eligible: {} -> true. Afterwards it admits only drift-locked members."
                        [fvt-id (ref-FVT::UR_FVT|StreamEligible fvt-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-FVT::URCi_LatchStreamEligible fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        
        ))
    (defun INFO_AQP-FVT|AddScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-type:integer score-entity-id:string)
        @doc "Cost preview for AQP-FVT|C_AddScoreEntity. IGNIS GAS|ADD-SCORE-ENTITY; no STOA."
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
        @doc "Cost preview for AQP-FVT|C_ToggleScoreEntityLink. IGNIS GAS|TOGGLE-SCORE-ENTITY-LINK; no STOA."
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
        @doc "Cost preview for AQP-FVT|C_IssueMultipletFamily. IGNIS GAS|ISSUE-MULTIPLET-FAMILY; no STOA."
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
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
        @doc "Cost preview for AQP-FVT|C_IssueGenericEarningVault -- the whole six-operation vault \
            \ as ONE charge. IGNIS only; no STOA."
        ;;The cost comes from TS02-C3.URCi_IssueGenericEarningVault, which concatenates the SAME six
        ;;component readers the operation's own cumulators come from. Preview and charge therefore
        ;;agree by construction rather than by a number kept in step by hand.
        (let ((ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3))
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
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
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
        @doc "Cost preview for AQP-FVT|C_SetQualitySplit. IGNIS GAS|SET-QUALITY-SPLIT; no STOA."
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
        @doc "Cost preview for AQP-FVT|C_InjectStream. IGNIS GAS|INJECT; STOA none (custody transfer)."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Inject reward tokens as a linear time-stream over the given duration."
                 "Executes via TS02-C3.AQP-FVT|C_InjectStream."]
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
                    (ref-RPSC::URCi_InjectFull "AQP-FVT|C_InjectStream" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-FVT|Inject:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "Cost preview for AQP-FVT|CC_Inject (enforced-fresh single-tx inject). IGNIS GAS|INJECT; STOA none."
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
    (defun INFO_AQP-FVT|InjectCurrent:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "Cost preview for AQP-FVT|C_InjectCurrent -- the LIGHT inject, on the CURRENT divisor. \
            \ IGNIS GAS|INJECT; STOA none. \
            \ \
            \ QUOTES THE `MTX-AQP|2|CC_Inject` OP-KEY, NOT A KEY OF ITS OWN, and that is the \
            \ execution path's own key rather than an approximation: AQP-FVT|C_InjectCurrent routes to \
            \ XB_FvtInject, whose body bills XE_FvtInjectCore under exactly that string. A \
            \ preview must quote what the exec will charge, so the two are the same literal. \
            \ \
            \ WHY NOT ADD `AQP-FVT|C_InjectCurrent` TO IG|COMPONENTS. It would be the honest name, and \
            \ it costs an IGNIS redeploy -- UC_IgnisComponents is `(at op-key IG|COMPONENTS)` on \
            \ a defconst and FAILS FAST on an unknown op, so the key cannot simply be passed. \
            \ IGNIS sits near the root of the deploy order, so a new key there is a far deeper \
            \ round than this one. The existing key is also the RIGHT PRICE rather than merely a \
            \ convenient one: it is the defpact terminal step's key -- inject only, no fix phase \
            \ -- which is precisely the work this entrypoint does. Measured live 2026-12-14: \
            \ MTX-AQP|2|CC_Inject = 11 components, AQP-FVT|CC_Inject = 21, the difference being \
            \ the fix loop this path does not run. \
            \ \
            \ THE LEDGER THEREFORE RECORDS A NAME FROM ANOTHER MODULE, and that is a wart worth \
            \ stating rather than hiding: an operator reading IGNIS history will see \
            \ `MTX-AQP|2|CC_Inject` for a call that went through AQP-FVT|C_InjectCurrent. Fix it when \
            \ IGNIS next ships for its own reasons; do not ship IGNIS for this."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: LIGHT inject on the CURRENT divisor -- no stale scan, no fix phase."
                 "The caller is responsible for freshness: read URH_FvtStalePresentUsers off-chain\
                 \ and clear it with AQP-FVT|Cp_FvtFixSlice before calling."
                 "Executes via TS02-C3.AQP-FVT|C_InjectCurrent."]
                [(format "Injected {} of {} into FVT {}." [amount reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_InjectFull "MTX-AQP|2|CC_Inject" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-FVT|InjectFinalize:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "Cost preview for AQP-FVT|CC_InjectFinalize. IGNIS GAS|INJECT; STOA none."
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
        @doc "Cost preview for AQP-FVT|C_UnstaleMyScores. IGNIS GAS|UNSTALE; no STOA."
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Self-service deb-unstale of your own scores across FVTs." "Executes via TS02-C3.AQP-FVT|C_UnstaleMyScores."]
                    [(format "Unstaled your scores across {} FVTs." [(length fvt-ids)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-FVT::URCi_UnstaleMyScores patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        
        ))
    (defun INFO_AQP-FVT|Collect:object{OuronetInfoV4.ClientInfo}
        (patron:string collector:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "Cost preview for AQP-FVT|C_Collect. FULL IGNIS: reward-payout leg (plain TFT transfer, or a \
            \ MULTIPLET_BASE triplet ladder) + Phase-7 forced-fix penalty + GAS|COLLECT; STOA none. \
            \ Reconstructed on the current claimable state (exact for un-streamed / settled lanes). \
            \ \
            \ <collector> ADDED 2026-10-29, and it is the parameter this preview was missing. Every figure \
            \ here is a property of the account being PAID -- its claimable, its triplet lane split read \
            \ from its own deb scores, its fee-exemption deciding the transfer class, its forced-fix count \
            \ -- while <patron> only supplies the IGNIS discount. Quoting one account for both was correct \
            \ for a self-collect and wrong for a sponsored one. It mirrors the execution's <executor>, \
            \ which is what AQP-FVT|C_Collect credits."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Collect your claimable reward from this FVT membership."
                 "Full IGNIS shown: payout transfer/ladder + any forced-fix penalty + gas (reconstructed byte-for-byte)."
                 "Executes via TS02-C3.AQP-FVT|C_Collect."]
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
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
        @doc "Cost preview for AQP-FVT|Cp_FvtFixSlice. Gas-station subsidised — no IGNIS/STOA to \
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
                 "Executes via TS02-C3.AQP-FVT|Cp_FvtFixSlice."]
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
        @doc "Cost preview for AQP-DSA|CC_OpenAgency. IGNIS GAS|OPEN-AGENCY base; the atomic open also stakes the \
            \ operator's collateral (staking legs added at execution). No STOA."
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
        @doc "Cost preview for the FUSED flow AQP-DSA|CC_IssueAgency -- pool + 3 scores + \
            \ 3 employments + admit/stake/gate, in one transaction. The figure is the \
            \ CONCATENATION of all five billed legs' own cumulators, not a re-derived total, \
            \ so it cannot drift from what execution charges. ~3,240 IGNIS at current prices. \
            \ No STOA. \
            \ THIS PREVIEW DID NOT EXIST UNTIL PureV52. CC_IssueAgency shipped in PureV38 \
            \ ahead of it, registered in PREVIEW_EXEMPT -- so a client with too little IGNIS \
            \ saw no figure at all and the UI could not engage. Billed correctly throughout; \
            \ what was missing was the number."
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
        @doc "Cost preview for AQP-DSA|C_CloseAgency. Prices through URCi_OpenAgency because \
            \ that is LITERALLY what C_CloseAgency bills -- its body ends on \
            \ `(URCi_OpenAgency patron [score-entity-id])`, sharing the issue-dsa-agency \
            \ deterrent rather than carrying one of its own. No STOA. \
            \ Shipped previewless by PureV38; this closes it."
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
        @doc "Cost preview for AQP-DSA|CC_ReopenAgency. Prices through URCi_OpenAgency, which \
            \ is what C_ReopenAgency's own body bills, plus the re-stake legs at execution. \
            \ No STOA. Shipped previewless by PureV38; this closes it."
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
        @doc "Cost preview for AQP-DSA|C_RecomputeCapture. IGNIS GAS|RECOMPUTE-CAPTURE; no STOA."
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
        @doc "Cost preview for AQP-DSA|C_SetOracleAuth. IGNIS GAS|SET-ORACLE-AUTH; no STOA."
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
        @doc "Cost preview for AQP-DSA|C_OracleWrite. IGNIS GAS|ORACLE-WRITE; no STOA."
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
        @doc "Cost preview for AQP-DSA|C_BurnRoyalty. FULL IGNIS: GAS|BURN-ROYALTY gas leg + the state-dependent \
            \ custody-burn leg (normalize + DPTF burn of the live royalty pool); STOA none."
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
        @doc "Cost preview for AQP-DSA|C_FuelRoyalty. FULL IGNIS: GAS|FUEL-ROYALTY gas leg + the state-dependent \
            \ custody-fuel leg (normalize + SWPLC fuel of the live royalty pool into the swpair); STOA none."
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
        @doc "Cost preview for AQP-DSA|C_SetAgencyFee. IGNIS GAS|SET-AGENCY-FEE; no STOA. O(1) reprice."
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
        @doc "Cost preview for AQP-DSA|C_SetAgencyAdminName. IGNIS GAS|SET-AGENCY-ADMIN; no STOA. \
            \ VAULT-OWNER ONLY, and the summary says so -- the one thing a reader needs that the \
            \ price does not tell them is whether they are allowed to run it at all."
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
        @doc "Cost preview for AQP-DSA|C_SetAgencySlots. IGNIS GAS|SET-AGENCY-ADMIN; no STOA. \
            \ OPERATOR ONLY. The summary resolves the limit into BARE SCORE, because `15 units` \
            \ is not a number anyone can compare a stake against -- the admission test is in \
            \ score, so the preview is too."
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
    ;;
    ;;[AQP-MTX] Matrix drivers (spike-fallback defpacts)
    (defun INFO_AQP-MTX|2Inject:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "Cost preview for MTX-AQP|2|CC_Inject (2-step enforced-fresh inject). IGNIS GAS|INJECT (inner XB_FvtInject); STOA none."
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
        @doc "Cost preview for AQP-EVCT|Cp_EvictMultiRewards -- one eviction slice. FULL IGNIS: the sum of \
            \ each leg's collect cost, read PER BENEFICIARY rather than per patron; no STOA. Fed the \
            \ same four parallel arrays the exec is fed, from the same \
            \ AQP-EVCT::URHC_BuildEvictSlicePlan dirty read. \
            \ \
            \ RESIDUAL inherited from the collect preview, stated rather than hidden: exact for \
            \ un-streamed or already-settled lanes, and able to shift a transfer tier on a lane with a \
            \ live stream, because the payout is read pre-drip."
        (let
            (
                (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict one slice of this FVT's outstanding rewards to their beneficiaries."
                 "You are paying the IGNIS for collects the beneficiaries would otherwise pay themselves."
                 "Executes via TS02-C3.AQP-EVCT|Cp_EvictMultiRewards."]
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
        @doc "Cost preview for AQP-EVCT|C_EvictSingleReward — ONE leg, one transaction. FULL IGNIS \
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
                (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict ONE reward leg to its beneficiary."
                 "One leg per transaction — the transaction count is the leg count, and no single one can exceed the gas limit."
                 "Executes via TS02-C3.AQP-EVCT|C_EvictSingleReward."]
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
        @doc "Cost preview for AQP-EVCT|A_EvictSingleReward — the GASLESS single-leg eviction. FREE: \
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
                 "Executes via TS02-C3.AQP-EVCT|A_EvictSingleReward."]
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
                (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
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
        @doc "Cost preview for AQP-EVCT|Ap_EvictMultiRewards -- the GASLESS admin eviction slice. FREE: the \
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
                 "Executes via TS02-C3.AQP-EVCT|Ap_EvictMultiRewards."]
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
