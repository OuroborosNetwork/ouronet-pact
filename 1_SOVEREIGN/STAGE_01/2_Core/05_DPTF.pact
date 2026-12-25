;(namespace "n_9d612bcfe2320d6ecbbaa99b47aab60138a2adea")
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_01/0_Interfaces/02_Core.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface BrandingUsagePrimaryV4
    @doc "Exposes Branding Functions for True-Fungibles (T), Orto-Fungibles (M), ATS-Pairs (A) and SWP-Pairs (S)"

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
    (defun C_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun C_UpgradeBranding (patron:string executor:string entity-id:string months:integer))

)

;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface DemiourgosPactTrueFungibleV6
    @doc "Exposes most of the Functions related to True-Fungibles"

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
    ;;
    ;;  [UDC]
    ;;
    (defun UDC_TrueFungibleAccount:object{OuronetDalosV5.DPTF|BalanceSchema} (a:decimal b:bool c:bool d:bool e:bool f:bool g:string h:string))
    ;;{5.2}  Compute [UC]
    (defun UC_IdAccount:string (id:string account:string))
    (defun UC_VolumetricTax (id:string amount:decimal))
    (defun UC_TreasuryLowestDispo (ouro-supply:decimal ouro-precision:integer dispo-type:integer tdp:decimal tds:decimal))
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;  [UC]
    ;;
    (defun URU_UpgradeTruefungibleToV2 (ids:[string]))
    ;;
    ;;  [UR]
    ;;
    (defun UR_P-KEYS:[string] ())
    (defun UR_KEYS:[string] ())
    (defun URC_RecomputeEliteIdSet:[string] ())
    ;;
    ;;  [0] DPTF|PropertiesTable:{DPTF|PropertiesSchema}
    (defun UR_Konto:string (id:string))
    (defun UR_Name:string (id:string))
    (defun UR_Ticker:string (id:string))
    (defun UR_Decimals:integer (id:string))
    (defun UR_CanUpgrade:bool (id:string))
    (defun UR_CanChangeOwner:bool (id:string))
    (defun UR_CanAddSpecialRole:bool (id:string))
    (defun UR_CanFreeze:bool (id:string))
    (defun UR_CanWipe:bool (id:string))
    (defun UR_CanPause:bool (id:string))
    (defun UR_Paused:bool (id:string))
    (defun UR_Supply:decimal (id:string))
    (defun UR_OriginMint:bool (id:string))
    (defun UR_OriginAmount:decimal (id:string))
    (defun UR_FeeToggle:bool (id:string))
    (defun UR_MinMove:decimal (id:string))
    (defun UR_FeePromile:decimal (id:string))
    (defun UR_FeeTarget:string (id:string))
    (defun UR_FeeLock:bool (id:string))
    (defun UR_FeeUnlocks:integer (id:string))
    (defun UR_PrimaryFeeVolume:decimal (id:string))
    (defun UR_SecondaryFeeVolume:decimal (id:string))
    (defun UR_RewardToken:[string] (id:string))
    (defun UR_RewardBearingToken:[string] (id:string))
    (defun UR_Vesting:string (id:string))
    (defun UR_Sleeping:string (id:string))
    (defun UR_Hibernation:string (id:string))
    (defun UR_Frozen:string (id:string))
    (defun UR_Reservation:string (id:string))
    (defun UR_IzReservationOpen:bool (id:string))
    (defun UR_IzId:bool (id:string))
    ;;  [1]     DPTF|RoleTable:{DPTF|RoleSchema}
    (defun UR_Verum1:[string] (id:string))
    (defun UR_Verum2:[string] (id:string))
    (defun UR_Verum3:[string] (id:string))
    (defun UR_Verum4:[string] (id:string))
    (defun UR_Verum5:[string] (id:string))
    ;;  [2]     DPTF|BalanceTable:{OuronetDalosV5.DPTF|BalanceSchema}
    (defun UR_IzAccount:bool (id:string account:string))
    (defun UR_AccountSupply:decimal (id:string account:string))
    (defun UR_AccountFrozenState:bool (id:string account:string))
    (defun UR_AccountRoleBurn:bool (id:string account:string))
    (defun UR_AccountRoleMint:bool (id:string account:string))
    (defun UR_AccountRoleTransfer:bool (id:string account:string))
    (defun UR_AccountRoleFeeExemption:bool (id:string account:string))
    ;;
    ;;  [URC]
    ;;
    (defun URC_IzRT:bool (reward-token:string))
    (defun URC_IzRTg:bool (atspair:string reward-token:string))
    (defun URC_IzRBT:bool (reward-bearing-token:string))
    (defun URC_IzRBTg:bool (atspair:string reward-bearing-token:string))
    (defun URC_IzCoreDPTF:bool (id:string))
    (defun URC_Fee:[decimal] (id:string amount:decimal))
        ;;
    (defun URC_HasVesting:bool (id:string))
    (defun URC_HasSleeping:bool (id:string))
    (defun URC_HasHibernation:bool (id:string))
    (defun URC_HasFrozen:bool (id:string))
    (defun URC_HasReserved:bool (id:string))
    ;;ADDED BY HAND. `_ifacemembership.py` flagged UR_Blessing / UEV_Blessing / UEV_FeeIsMutable
    ;;as gaps but not this one, so `_ifacebump.py` carried three stubs where four were owed. Its
    ;;siblings URC_HasFrozen and URC_HasReserved are both declared here; leaving this one out
    ;;would make the Blessed surface the only incomplete one of the three.
    (defun URC_HasBlessing:bool (id:string))
    (defun URCv_Parent:string (dptf:string))
    (defun URC_TreasuryLowestDispo:decimal ())
    ;;
    ;;  [URD]
    ;;
    (defun URH_HeldTrueFungibles:[string] (account:string))
    (defun URH_ExistingTrueFungibles:[string] (dptf:string))
    (defun URH_OwnedTrueFungibles:[string] (account:string))
    ;;
    ;;  [URCi] cost readers — single source per op (the C_ bills them, INFO previews from them)
    (defun URCi_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator} (entity-id:string))
    (defun URCi_RotateOwnership:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_Control:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_TogglePause:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_ToggleReservation:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_ToggleFee:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_SetMinMove:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_SetFee:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_SetFeeTarget:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_ToggleFreezeAccount:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_ToggleBurnRole:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_ToggleMintRole:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_ToggleFeeExemptionRole:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_ToggleTransferRole:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_WipeSlim:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_Wipe:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_Burn:object{IgnisCollectorV4.OutputCumulator} (id:string account:string))
    (defun URCi_Mint:object{IgnisCollectorV4.OutputCumulator} (id:string account:string origin:bool))
    (defun URCi_UpdateSpecialTrueFungible:object{IgnisCollectorV4.OutputCumulator} (main-dptf:string))
    (defun URCi_ToggleFeeLock:object{IgnisCollectorV4.OutputCumulator} (id:string toggle:bool))
    (defun URCi_IssueGas:decimal (token-count:integer))
    (defun URCi_IssueStoa:decimal (token-count:integer))
    (defun URCi_UpgradeBranding:decimal (months:integer))
    (defun URCi_DeployAccount:object{IgnisCollectorV4.OutputCumulator} (account:string))
    (defun URCi_ToggleFeeLockStoa:decimal (id:string toggle:bool))
    ;;{5.4}  Validate [UEV/CAP]
    ;;
    ;;  [UEV]
    ;;
    (defun UEV_ParentOwnership (dptf:string))
    (defun UEV_ExecutorIsKonto (executor:string id:string))
    (defun UEV_ExecutorIsParentKonto (executor:string entity-id:string))
    (defun UEV_id (id:string))
    (defun UEV_CheckID:bool (id:string))
    (defun UEV_Amount (id:string amount:decimal))
    (defun UEV_CheckAmount:bool (id:string amount:decimal))
        ;;
    (defun UEV_CanChangeOwnerON (id:string))
    (defun UEV_CanUpgradeON (id:string))
    (defun UEV_CanAddSpecialRoleON (id:string))
    (defun UEV_CanFreezeON (id:string))
    (defun UEV_CanWipeON (id:string))
    (defun UEV_CanPauseON (id:string))
        ;;
    (defun UEV_PauseState (id:string state:bool))
    (defun UEV_ReservationState (id:string state:bool))
    (defun UEV_AccountBurnState (id:string account:string state:bool))
    (defun UEV_AccountTransferState (id:string account:string state:bool))
    (defun UEV_AccountFreezeState (id:string account:string state:bool))
    (defun UEV_Virgin (id:string))
    (defun UEV_FeeLockState (id:string state:bool))
    (defun UEV_FeeToggleState (id:string state:bool))
    (defun UEV_AccountMintState (id:string account:string state:bool))
    (defun UEV_AccountFeeExemptionState (id:string account:string state:bool))
    (defun UEV_Vesting (id:string existance:bool))
    (defun UEV_Sleeping (id:string existance:bool))
    (defun UEV_Hibernation (id:string existance:bool))
    (defun UEV_Frozen (id:string existance:bool))
    (defun UEV_Reserved (id:string existance:bool))
    ;;
    ;;  [CAP]
    ;;
    (defun CAP_Owner (id:string))
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;
    ;;  [X]
    ;;
    (defun XE_IssueLP:object{IgnisCollectorV4.OutputCumulator} (name:string ticker:string))
    (defun XB_IssueFree:object{IgnisCollectorV4.OutputCumulator}
        (
            account:string
            name:[string]
            ticker:[string]
            decimals:[integer]
            ;;
            can-upgrade:[bool]
            can-change-owner:[bool]
            can-add-special-role:[bool]
            ;;
            can-freeze:[bool]
            can-wipe:[bool]
            can-pause:[bool]
            ;;
            iz-special:[bool]
        )
    )
    (defun XBv_DeployAccount (id:string account:string))
    (defun XB_DeployAccountWNE (account:string id:string))
    (defun XBv_UpdateSupply (id:string amount:decimal direction:bool))
    (defun XE_UpdateFeeVolume (id:string amount:decimal primary:bool))
    (defun XE_UpdateRewardToken (atspair:string id:string direction:bool))
    (defun XE_UpdateRewardBearingToken (atspair:string id:string))
    (defun XE_UpdateVesting (dptf:string dpof:string))
    (defun XE_UpdateSleeping (dptf:string dpof:string))
    (defun XE_UpdateHibernation (dptf:string dpof:string))
    (defun XE_UpdateSpecialTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (main-dptf:string secondary-dptf:string fr-tag:integer)
    )
    (defun XB_DebitTrueFungible (id:string account:string amount:decimal dispo-data:object{UtilityDptfV2.DispoData} wipe-mode:bool))
    (defun XB_CreditTrueFungible (id:string account:string amount:decimal))
    ;;{5.7}  User [A/C]
    ;;
    ;;  [A]
    ;;
    (defun A_RefreshEliteIdSet (patron:string executor:string))
    (defun A_UpdateTreasury (patron:string executor:string type:integer tdp:decimal tds:decimal))
    (defun A_WipeTreasuryDebt (patron:string executor:string))
    (defun A_WipeTreasuryDebtPartial (patron:string executor:string debt-to-be-wiped:decimal))
    ;;
    ;;  [C]
    ;;
    (defun C_Issue:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string 
            name:[string] ticker:[string] decimals:[integer] 
            can-upgrade:[bool] can-change-owner:[bool] can-add-special-role:[bool] 
            can-freeze:[bool] can-wipe:[bool] can-pause:[bool]
        )
    )
    (defun C_RotateOwnership:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string))
    (defun C_Control:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string cu:bool cco:bool casr:bool cf:bool cw:bool cp:bool))
    (defun C_TogglePause:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string toggle:bool))
    (defun C_ToggleReservation:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string toggle:bool))
        ;;
    (defun C_ToggleFee:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string toggle:bool))
    (defun C_SetMinMove:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string min-move-value:decimal))
    (defun C_SetFee:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string fee:decimal))
    (defun C_SetFeeTarget:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string target:string))
    (defun C_ToggleFeeLock:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string toggle:bool))
        ;;
    (defun C_ToggleFreezeAccount:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string toggle:bool))
    (defun C_ToggleBurnRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string toggle:bool))
    (defun C_ToggleMintRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string toggle:bool))
    (defun C_ToggleFeeExemptionRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string toggle:bool))
    (defun C_ToggleTransferRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string toggle:bool))
        ;;
    (defun C_Burn:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string amount:decimal))
    (defun C_Mint:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string amount:decimal origin:bool))
    (defun C_WipeSlim:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string amount-to-be-wiped:decimal))
    (defun C_Wipe:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string))


    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun UEV_Blessing (id:string existance:bool))
    (defun UEV_FeeIsMutable (id:string))
    (defun UEV_TransferRoleIsMutable (id:string))
    (defun URC_ActiveTransferRoles:integer (id:string))
    (defun UR_Blessing:string (id:string))

    (defun URH_PropertiesCount:integer ())
)
;;
(module DPTF GOV
    @doc "DPTF — the True-Fungible token core, implementing DemiourgosPactTrueFungibleV2 and \
        \ the primary branding interface. It owns a properties table (ownership, decimals, \
        \ control flags, supply, fee config, reward-token/RBT and \
        \ vesting/sleeping/frozen/reservation links), a role table and a balance table. \
        \ Client ops include issue, mint/burn, control flags, pause, reservation, fee \
        \ set/target/lock/exemption, account freeze, mint/burn/transfer roles, wipe, \
        \ ownership rotation and treasury-debt admin."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements BrandingUsagePrimaryV4)
    (implements DemiourgosPactTrueFungibleV6)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DPTF                               (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|DPTF_ADMIN)))
    (defcap GOV|DPTF_ADMIN ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (master:string "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
                (g1:guard GOV|MD_DPTF)
                (g2:guard (ref-DALOS::UR_AccountGuard master))
            )
            (enforce-one
                "DPTF Ownership not verified"
                [
                    (enforce-guard g1)
                    (enforce-guard g2)
                ]
            )
        )
    )
    (defcap GOV|REFRESH_ELITE-ID-SET ()
        @doc "ADMIN gate on the manual Elite-Auryn-class cache refresh. \
            \ \
            \ NO BUSINESS VALIDATION, and that is the point: a recompute from the registry is \
            \ IDEMPOTENT and cannot be wrong in a way an enforce here could catch. Adding a \
            \ precondition would only create the shadowing hazard the 2026-09-14 ruling is \
            \ about -- a business rule in front of an admin gate means a failing test proves \
            \ nothing about the gate."
        @event
        (compose-capability (GOV|DPTF_ADMIN))
    )
    (defcap GOV|SET_TREASURY-DISPO (type:integer tdp:decimal tds:decimal)
        @event
        (compose-capability (GOV|DPTF_ADMIN))
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (ouro-supply:decimal (UR_Supply ouro))
                (op:integer (UR_Decimals ouro))
                (treasury:string (at 0 (ref-DALOS::UR_DemiurgoiID)))
                (treasury-supply:decimal (UR_AccountSupply ouro treasury))
            )
            ;;Type can only pe 0, 1, 2 or 3
            ;;Type 0 = No Treasury Dispo
            ;;Type 1 = Maximum Dispo equal to Total Supply
            ;;Type 2 = Percent Based Dispo
            ;:Type 3 = Absolute Value Dispo in Thousands
            (enforce (= (contains type (enumerate 0 3)) true) "Treasury Dispo Type can only be 0, 1, 2 or 3!")
            (let
                (
                    (lowest-dispo:decimal (UC_TreasuryLowestDispo ouro-supply op type tdp tds))
                )
                (enforce
                    (<= lowest-dispo treasury-supply)
                    (format "A Type {} Treasury Dispo cannot be set at {} because it surpases the Current Treasury Value of {}" [type tdp treasury-supply])
                )
            )
        )
    )
    (defcap GOV|WIPE_ALL-TREASURY-DEBT ()
        @event
        (compose-capability (GOV|DPTF_ADMIN))
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (ouro-supply:decimal (UR_Supply ouro))
                (op:integer (UR_Decimals ouro))
                (treasury:string (at 0 (ref-DALOS::UR_DemiurgoiID)))
                (treasury-supply:decimal (UR_AccountSupply ouro treasury))
            )
            (enforce (< treasury-supply 0.0) "Cannot Wipe Positive Treasury Balance")
            (compose-capability (SECURE))
        )
    )
    (defcap GOV|WIPE_PARTIAL-TREASURY-DEBT (debt-to-be-wiped:decimal)
        @event
        (compose-capability (GOV|DPTF_ADMIN))
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (ouro-supply:decimal (UR_Supply ouro))
                (op:integer (UR_Decimals ouro))
                (treasury:string (at 0 (ref-DALOS::UR_DemiurgoiID)))
                (treasury-supply:decimal (UR_AccountSupply ouro treasury))
            )
            (enforce (< treasury-supply 0.0) "Cannot Wipe Positive Treasury Balance")
            (enforce (<= debt-to-be-wiped (abs treasury-supply))
                "Debt to be wiped must be smaller than or equal to the absolute value of the current Treasury Debt"
            )
            (compose-capability (SECURE))
        )
    )
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
    (defcap P|DPTF|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPTF|CALLER))
        (compose-capability (SECURE))
    )
    ;;{P5}  functions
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
        (with-capability (GOV|DPTF_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPTF_ADMIN)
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
        (with-capability (GOV|DPTF_ADMIN)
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
        (with-capability (GOV|DPTF_ADMIN)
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
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|DPTF|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    (defconst DALOS|SC_NAME
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|DALOS|SC_NAME)
        )
    )
    ;;THE BLESSED TYPE'S INNATE FEE. Owner, 2026-11-18: *"has a flat 25% transfer fee, collected
    ;;similary (same target) as Ignis gas"* and *"must be innate and unchangeable ... set at link
    ;;definition and is later unchangeable for the blessed type."*
    ;;
    ;;IT IS SET WHERE THE ROW IS BORN, in XB_IssueFree below, not applied afterwards by a setter.
    ;;That is what makes it innate rather than configured: there is no moment at which a B| token
    ;;exists without it, so there is no window and no sequencing to get wrong. `UEV_FeeIsMutable`
    ;;then refuses every later mutation.
    ;;
    ;;250.0 promile = 25%. The target is DALOS|SC_NAME, which is where IGNIS gas is collected --
    ;;the same destination, as specified, rather than a parallel pot.
    (defconst BLESSED|FEE_PROMILE                       250.0)
    (defconst BLESSED|PREFIX                            "B|")
    (defconst OUROBOROS|SC_NAME
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|OUROBOROS|SC_NAME)
        )
    )
    ;;{3.2}  schemas
    ;;
    (defschema DPTF|PropertiesSchema
        id:string
        owner-konto:string
        name:string
        ticker:string
        decimals:integer
        ;;
        can-upgrade:bool
        can-change-owner:bool
        can-add-special-role:bool
        can-freeze:bool
        can-wipe:bool
        can-pause:bool
        ;;
        is-paused:bool
        ;;
        supply:decimal
        origin-mint:bool
        origin-mint-amount:decimal
        ;;
        fee-toggle:bool
        min-move:decimal
        fee-promile:decimal
        fee-target:string
        fee-lock:bool
        fee-unlocks:integer
        primary-fee-volume:decimal
        secondary-fee-volume:decimal
        ;;
        reward-token:[string]
        reward-bearing-token:[string]
        ;;
        vesting-link:string
        sleeping-link:string
        hibernation-link:string
        frozen-link:string
        reservation-link:string
        ;;ADDED with the Blessed <B|> variant. A LATE FIELD ON A DEPLOYED SCHEMA, which does not
        ;;retroactively backfill existing rows -- the same situation `hibernation-link` was in,
        ;;and `UR_Blessing` carries the identical in-memory default so a row written before this
        ;;field existed reads BAR instead of failing. The repair transaction populates them for
        ;;real; the reader is what makes the two orderings both safe.
        blessing-link:string
        reservation:bool
    )
    (defschema DPTF|RoleSchema
        a-frozen:[string]
        r-burn:[string]
        r-mint:[string]
        r-fee-exemption:[string]
        r-transfer:[string]
    )
    ;;{3.3}  tables
    (deftable DPTF|PropertiesTable:{DPTF|PropertiesSchema})             ;;Key = <DPTF-id>
    (deftable DPTF|RoleTable:{DPTF|RoleSchema})                         ;;Key = <DPTF-id>
    (deftable DPTF|BalanceTable:{OuronetDalosV5.DPTF|BalanceSchema})    ;;Key = <DPTF-id> + BAR + <account> 

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    (defcap DPTF|S>ROTATE-OWNERSHIP (id:string new-owner:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::UEV_SenderWithReceiver (UR_Konto id) new-owner)
            (ref-DALOS::UEV_EnforceAccountExists new-owner)
            (CAP_Owner id)
            (UEV_CanChangeOwnerON id)
        )
    )
    (defcap DPTF|S>CONTROL (id:string)
        @event
        (CAP_Owner id)
        (UEV_CanUpgradeON id)
    )
    (defcap DPTF|S>TOGGLE_PAUSE (id:string pause:bool)
        @event
        (if pause
            (UEV_CanPauseON id)
            true
        )
        (CAP_Owner id)
        (UEV_PauseState id (not pause))
    )
    (defcap DPTF|S>TOGGLE_RESERVATION (id:string toggle:bool)
        @event
        (CAP_Owner id)
        (UEV_ReservationState id (not toggle))
    )
    ;;
    (defcap DPTF|S>SET_FEE (id:string fee:decimal)
        @event
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-U|DALOS::UEV_Fee fee)
            (CAP_Owner id)
            (UEV_FeeIsMutable id)
            (UEV_FeeLockState id false)
        )
    )
    (defcap DPTF|S>SET_FEE-TARGET (id:string target:string) ;;add blacklisted accounts. eventual D Accounts.
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (current-fee-target:string (UR_FeeTarget id))
                (target-type:bool (ref-DALOS::UR_AccountType target))
                (dalos-sc:string (ref-DALOS::GOV|DALOS|SC_NAME))
                (orbr-sc:string (ref-DALOS::GOV|OUROBOROS|SC_NAME))
            )
            (UEV_FeeIsMutable id)
            (enforce (!= target current-fee-target) "New Fee Target must be different than the current <fee-target>")
            (if target-type
                (enforce (or (= target dalos-sc)(= target orbr-sc)) "As Smart OURONET Accounts, only DALOS and OUROBOROS can be set as as fee Target")
                (ref-DALOS::UEV_EnforceAccountExists target)
            )
            (CAP_Owner id)
            (UEV_FeeLockState id false)
        )
    )
    (defcap DPTF|S>SET_MIN-MOVE (id:string min-move-value:decimal)
        @event
        (let
            (
                (decimals:integer (UR_Decimals id))
            )
            (enforce
                (= (floor min-move-value decimals) min-move-value)
                (format "Min tr amount {} does not conform with the {} DPTF dec. no." [min-move-value id])
            )
            (enforce (or (= min-move-value -1.0) (> min-move-value 0.0)) "Min-Move Value does not compute")
            (CAP_Owner id)
            (UEV_FeeLockState id false)
        )
    )
    (defcap DPTF|S>TOGGLE_FEE (id:string toggle:bool)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (fee-promile:decimal (UR_FeePromile id))
            )
            (enforce (or (= fee-promile -1.0) (and (>= fee-promile 0.0) (<= fee-promile 1000.0))) "Please Set up Fee Promile before Turning Fee Collection on !")
            (ref-DALOS::UEV_EnforceAccountExists (UR_FeeTarget id))
            (UEV_FeeIsMutable id)
            (CAP_Owner id)
            (UEV_FeeLockState id false)
            (UEV_FeeToggleState id (not toggle))
        )
    )
    (defcap DPTF|S>X_TG_FEE-LOCK (id:string toggle:bool)
        ;;THE UNLOCK PATH IS THE ONE THAT MATTERS MOST HERE. `fee-lock` alone is a DETERRENT, not
        ;;a guarantee: `C_ToggleFeeLock` with toggle=false reopens the fee for
        ;;`UC_FeeUnlockPrice` and increments `fee-unlocks`, which permanently raises the
        ;;secondary fee. For a Blessed token the 25% is INNATE -- a property of the type, fixed
        ;;at link definition -- so the lock must not be openable at any price.
        (UEV_FeeIsMutable id)
        (CAP_Owner id)
        (UEV_FeeLockState id (not toggle))
    )
    ;;{C3}  Composed
    ;;
    ;;
    (defcap AHU ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ah:string "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
            )
            (ref-DALOS::CAP_EnforceAccountOwnership ah)
            (compose-capability (SECURE))
        )
    )
    ;;
    (defcap DPTF|C>UPDATE-BRD (dptf:string)
        @event
        (UEV_ParentOwnership dptf)
        (compose-capability (P|DPTF|CALLER))
    )
    (defcap DPTF|C>UPGRADE-BRD (dptf:string)
        @event
        (UEV_ParentOwnership dptf)
        (compose-capability (P|DPTF|CALLER))
    )
    ;;
    (defcap DPTF|C>ISSUE (account:string name:[string] ticker:[string] decimals:[integer] can-change-owner:[bool] can-upgrade:[bool] can-add-special-role:[bool] can-freeze:[bool] can-wipe:[bool] can-pause:[bool])
        @event
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-U|INT:module{OuronetIntegersV2} U|INT)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (l1:integer (length name))
                (l2:integer (length ticker))
                (l3:integer (length decimals))
                (l4:integer (length can-change-owner))
                (l5:integer (length can-upgrade))
                (l6:integer (length can-add-special-role))
                (l7:integer (length can-freeze))
                (l8:integer (length can-wipe))
                (l9:integer (length can-pause))
                (lengths:[integer] [l1 l2 l3 l4 l5 l6 l7 l8 l9])
            )
            (ref-U|INT::UEV_UniformList lengths)
            (ref-U|LST::UEV_IzUnique name)
            (ref-U|LST::UEV_IzUnique ticker)
            (ref-DALOS::CAP_EnforceAccountOwnership account)
            (compose-capability (P|SECURE-CALLER))
        )
    )
    ;;
    (defcap DPTF|C>TOGGLE_FEE-LOCK (id:string toggle:bool)
        @event
        (compose-capability (DPTF|S>X_TG_FEE-LOCK id toggle))
        (compose-capability (SECURE))
    )
    ;;
    (defcap DPTF|C>FREEZE (id:string account:string frozen:bool)
        @doc "Toggle Verum 1"
        @event
        (compose-capability (DPTF|C>X_FREEZE id account frozen))
        (compose-capability (SECURE))
    )
    (defcap DPTF|C>X_FREEZE (id:string account:string frozen:bool)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::UEV_NotSmartOuronetAccount account)
            (CAP_Owner id)
            (UEV_AccountFreezeState id account (not frozen))
            (if frozen
                (UEV_CanFreezeON id)
                true
            )
            (compose-capability (P|DPTF|CALLER))
        )
    )
    (defcap DPTF|C>TOGGLE-BURN-ROLE (id:string account:string toggle:bool)
        @doc "Toggle Verum 2"
        @event
        (compose-capability (DPTF|C>X_TOGGLE-BURN-ROLE id account toggle))
        (compose-capability (SECURE))
    )
    (defcap DPTF|C>X_TOGGLE-BURN-ROLE (id:string account:string toggle:bool)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::UEV_NotSmartOuronetAccount account)
            (CAP_Owner id)
            (UEV_AccountBurnState id account (not toggle))
            (if toggle
                (UEV_CanAddSpecialRoleON id)
                true
            )
            (compose-capability (P|DPTF|CALLER))
        )
    )
    (defcap DPTF|C>TOGGLE-MINT-ROLE (id:string account:string toggle:bool)
        @doc "Toggle Verum 3"
        @event
        (compose-capability (DPTF|C>X_TOGGLE-MINT-ROLE id account toggle))
        (compose-capability (SECURE))
    )
    (defcap DPTF|C>X_TOGGLE-MINT-ROLE (id:string account:string toggle:bool)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::UEV_NotSmartOuronetAccount account)
            (CAP_Owner id)
            (UEV_AccountMintState id account (not toggle))
            (if toggle
                (UEV_CanAddSpecialRoleON id)
                true
            )
        )
        (compose-capability (P|DPTF|CALLER))
    )
    (defcap DPTF|C>TOGGLE-FEE-EXEMPTION-ROLE (id:string account:string toggle:bool)
        @doc "Toggle Verum 4"
        @event
        (compose-capability (DPTF|C>X_TOGGLE-FEE-EXEMPTION-ROLE id account toggle))
        (compose-capability (SECURE))
    )
    (defcap DPTF|C>X_TOGGLE-FEE-EXEMPTION-ROLE (id:string account:string toggle:bool)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::UEV_NotSmartOuronetAccount account)
            (ref-DALOS::UEV_EnforceAccountType account true)
            (CAP_Owner id)
            (UEV_AccountFeeExemptionState id account (not toggle))
            (if toggle
                (UEV_CanAddSpecialRoleON id)
                true
            )
            (compose-capability (P|DPTF|CALLER))
        )
    )
    (defcap DPTF|C>TOGGLE_TRANSFER-ROLE (id:string account:string toggle:bool)
        @doc "Toggle Verum 5"
        @event
        (compose-capability (DPTF|C>X_TOGGLE-TRANSFER-ROLE id account toggle))
        (compose-capability (SECURE))
    )
    (defcap DPTF|C>X_TOGGLE-TRANSFER-ROLE (id:string account:string toggle:bool)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;B| ADDED 2026-11-18 with the Blessed variant. Every special true fungible is
                ;;issued BY, and owned by, VST|SC_NAME -- a Smart Ouronet Account -- and the last
                ;;act of creating the link is VST granting itself the transfer role so the token
                ;;is transfer-restricted. Without B| here that final step refused its own creator
                ;;with "Non Smart Ouronet Accounts required for exec", and the whole link
                ;;creation aborted.
                ;;
                ;;FOUND BY RUNNING IT, NOT BY READING IT. `Z.repl` loaded green with this list
                ;;reading ["F|" "R|"] -- loading never reaches the branch. It is the second guard
                ;;in this file keyed on a literal variant list that the Blessed work had to widen
                ;;(see DPTF|C>UPDATE-SPECIAL's fr-tag), and both were invisible until a test
                ;;actually created a B| token.
                (special:[string] ["F|" "R|"])
                (ft:string (take 2 id))
                (iz-special:bool (contains ft special))
            )
            ;;Frozen and Reserved Special Tokens can use Core Smart Ouronet Accounts for Transfer Roles Setup.
            ;;
            ;;BLESSED IS REFUSED OUTRIGHT, not exempted. It is FREELY TRANSFERABLE by design
            ;;(owner, 2026-11-18) and that has to be as innate as its fee: a transfer role set
            ;;after the fact would restrict it, and a 25% tax on a token nobody can move
            ;;collects from nobody. So the toggle is not merely skipped at creation -- it is
            ;;closed for the lifetime of the token.
            (UEV_TransferRoleIsMutable id)
            (if (not iz-special)
                (do
                    (ref-DALOS::UEV_NotSmartOuronetAccount account)
                    (UEV_AccountTransferState id account (not toggle))
                )
                true
            )
            (CAP_Owner id)
            (if toggle
                (UEV_CanAddSpecialRoleON id)
                true
            )
            (compose-capability (P|DPTF|CALLER))
        )
    )
    (defcap DPTF|C>BURN (id:string client:string amount:decimal)
        @event
        (let
            (
                (ref-U|DPTF:module{UtilityDptfV2} U|DPTF)
            )
            (UEV_AccountBurnState id client true)
            (compose-capability (DPTF|C>DEBIT client id amount (ref-U|DPTF::UDC_EmptyDispo) false))
        )
    )
    (defcap DPTF|C>MINT (id:string client:string amount:decimal origin:bool)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (lp-prefix:[string] ["S|" "W|" "P|"])
                (ft:string (take 2 id))
                (iz-lp:bool (contains ft lp-prefix))
            )
            (ref-DALOS::CAP_EnforceAccountOwnership client)
            (if origin
                (do
                    (CAP_Owner id)
                    (UEV_Virgin id)
                    (if (not iz-lp)
                        (ref-DALOS::UEV_NotSmartOuronetAccount client)
                        true
                    )
                )
                (UEV_AccountMintState id client true)  
            )
            (compose-capability (DPTF|C>CREDIT client id amount))
        )
    )
    (defcap DPTF|C>WIPE-SLIM (id:string account-to-be-wiped:string amount:decimal)
        @event
        (compose-capability (DPTF|C>X_WIPE id account-to-be-wiped amount))
    )
    (defcap DPTF|C>WIPE (id:string account-to-be-wiped:string)
        @event
        (compose-capability (DPTF|C>X_WIPE id account-to-be-wiped (UR_AccountSupply id account-to-be-wiped)))
    )
    (defcap DPTF|C>X_WIPE (id:string account-to-be-wiped:string amount:decimal)
        (let
            (
                (ref-U|DPTF:module{UtilityDptfV2} U|DPTF)
            )
            (UEV_CanWipeON id)
            (UEV_AccountFreezeState id account-to-be-wiped true)
            (compose-capability (DPTF|C>DEBIT account-to-be-wiped id amount (ref-U|DPTF::UDC_EmptyDispo) true))
        )
    )
    ;;
    (defcap DPTF|C>DEBIT (account:string id:string amount:decimal dispo-data:object{UtilityDptfV2.DispoData} wipe-mode:bool)
        (UEV_Amount id amount)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (current-supply:decimal (UR_AccountSupply id account))
                (debit-result:decimal (- current-supply amount))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
            )
            (if (= id ouro-id)
                (let
                    (
                        (ref-U|DPTF:module{UtilityDptfV2} U|DPTF)
                        (ea-id:string (ref-DALOS::UR_EliteAurynID))
                        (treasury:string (at 0 (ref-DALOS::UR_DemiurgoiID)))
                        (account-type:bool (ref-DALOS::UR_AccountType account))
                        (lowest-dispo:decimal
                            (if account-type
                                (if (= account treasury)
                                    (URC_TreasuryLowestDispo)
                                    0.0
                                )
                                (if (= ea-id BAR)
                                    0.0
                                    (- (ref-U|DPTF::UC_OuroDispo dispo-data))
                                )
                            )
                        )
                    )
                    (enforce (>= debit-result lowest-dispo) (format "Cannot Debit OURO from {}, dispo capabilities exceeded!" [account]))
                )
                (enforce (>= debit-result 0.0) (format "Cannot Debit DPTF {} from {} into the negatives" [id account]))
            )
            (if wipe-mode
                (CAP_Owner id)
                (ref-DALOS::CAP_EnforceAccountOwnership account)
            )
            (if (and (= id ouro-id) wipe-mode)
                ;;UNREACHABLE -- a fail-closed backstop that no input can trip. Proven in
                ;;REPL/modules/DPTF.repl <<DPTF-G7>> section 02, four facts: (a) wipe-mode TRUE
                ;;implies the wipe path (all five external callers in 09_TFT pass FALSE);
                ;;(b) the wipe path always passes UDC_EmptyDispo, so the floor is 0.0;
                ;;(c) the treasury -- the only account with a non-zero floor -- is a SMART account
                ;;and can never be frozen, hence never wiped; (d) UEV_Amount forces amount > 0.0.
                ;;Compose (b)+(d): reaching this line at all requires current-supply > 0, which is
                ;;exactly what it tests. NOTE: the condition tests current-supply while the message
                ;;names the amount; if `(> amount 0.0)` was intended, (d) already enforces it.
                (enforce (> current-supply 0.0) "Can only Debit positive OURO Amounts")
                true
            )
            (compose-capability (SECURE))
        )
    )
    (defcap DPTF|C>CREDIT (account:string id:string amount:decimal)
        (UEV_Amount id amount)
        (compose-capability (SECURE))
    )
    (defcap DPTF|C>UPDATE-SPECIAL (main-dptf:string secondary-dptf:string fr-tag:integer)
        ;;UNREACHABLE BY CONSTRUCTION, and a DUPLICATE. The only path in is
        ;;VST::XI_CreateSpecialTrueFungibleLink -> XE_UpdateSpecialTrueFungible, and VST already
        ;;runs the identical check under the identical message in VST|C>REPURPOSE-TRUE-FUNGIBLE.
        ;;Every caller passes a literal 1, 2 or 3 and no client supplies <fr-tag>. Kept as this
        ;;module's own fail-closed backstop for a future external caller; because the wording is
        ;;shared with VST it also cannot be pinned distinctly by message.
        ;;
        ;;TAG 3 (BLESSED) ADDED 2026-11-18 -- and this guard is the reason the Blessed link could
        ;;not be created at all until it was. It is described above as "UNREACHABLE BY
        ;;CONSTRUCTION", which was true of tags 1 and 2 and made it easy to miss: nothing in the
        ;;gate can reach an unreachable guard, and `Z.repl` loaded green with this still reading
        ;;[1 2]. Only running the Blessed path found it. A backstop that no test can reach is a
        ;;backstop nobody updates.
        (enforce (contains fr-tag [1 2 3]) "Invalid Frozen|Reserve Tag")
        (let
            (
                (main-special-id:string
                    (cond
                        ((= fr-tag 1) (UR_Frozen main-dptf))
                        ((= fr-tag 2) (UR_Reservation main-dptf))
                        ((= fr-tag 3) (UR_Blessing main-dptf))
                        BAR
                    )
                )
                (secondary-special-id:string
                    (cond
                        ((= fr-tag 1) (UR_Frozen secondary-dptf))
                        ((= fr-tag 2) (UR_Reservation secondary-dptf))
                        ((= fr-tag 3) (UR_Blessing secondary-dptf))
                        BAR
                    )
                )
                (iz-secondary-rt:bool (URC_IzRT secondary-dptf))
                (iz-secondary-rbt:bool (URC_IzRBT secondary-dptf))
                (main-dptf-ftc:string (take 2 main-dptf))
            )
            (CAP_Owner main-dptf)
            (CAP_Owner secondary-dptf)
            (enforce
                (and (= main-special-id BAR) (= secondary-special-id BAR) )
                "Special True Fungible Links (Frozen, Reserved or Blessed) are immutable !"
            )
            ;;UNREACHABLE -- <secondary-dptf> is ALWAYS a token issued moments earlier, and a
            ;;just-issued token can be neither an RT nor a Cold-RBT (both require registration on
            ;;an ATS pair, which cannot have happened yet). The single caller,
            ;;VST::XI_CreateSpecialTrueFungibleLink, calls DPTF::XB_IssueFree and passes THAT id
            ;;straight into XE_UpdateSpecialTrueFungible in the same expression -- there is no input
            ;;by which a client names the secondary. Fail-closed backstop for a future caller that
            ;;does. Its sibling one `cond` below (the Special/LP prefix rule on the MAIN token) IS
            ;;reachable and is pinned by REPL/modules/VST.repl <<VST-G9>>.
            (enforce
                (and (not iz-secondary-rt) (not iz-secondary-rbt))
                "Special True Fungible cannot be RTs or Cold-RBTs"
            )
            (cond
                ((= fr-tag 1)
                    (enforce
                        (not (contains main-dptf-ftc ["R|" "F|"]))
                        (format "When setting a Frozen Link, the main DPTF {} cannot be a Special Token" [main-dptf])
                        ;;But can be an LP Token
                    )
                )
                ((= fr-tag 2)
                    (enforce
                        (not (contains main-dptf-ftc ["R|" "F|" "S|" "W|" "P|"]))
                        (format "When setting a Reserve Link, the main DPTF {} cannot be a Special or LP Token" [main-dptf])
                    )
                )
                true
            )
            (compose-capability (SECURE))
        )
    )
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    ;;
    (defun UDC_VerumRoles:object{DPTF|RoleSchema}
        (a:[string] b:[string] c:[string] d:[string] e:[string])
        {"a-frozen"             : a
        ,"r-burn"               : b
        ,"r-mint"               : c
        ,"r-fee-exemption"      : d
        ,"r-transfer"           : e}
    )
    (defun UDC_TrueFungibleAccount:object{OuronetDalosV5.DPTF|BalanceSchema}
        (a:decimal b:bool c:bool d:bool e:bool f:bool g:string h:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::UDC_TrueFungibleAccount a b c d e f g h)
        )
    )
    ;;{5.2}  Compute [UC]
    (defun UC_IdAccount:string (id:string account:string)
        (format "{}{}{}" [id BAR account])
    )
    (defun UC_VolumetricTax (id:string amount:decimal)
        (let
            (
                (ref-U|DPTF:module{UtilityDptfV2} U|DPTF)
            )
            (UEV_Amount id amount)
            (ref-U|DPTF::UC_VolumetricTax (UR_Decimals id) amount)
        )
    )
    (defun UC_TreasuryLowestDispo
        (ouro-supply:decimal ouro-precision:integer dispo-type:integer tdp:decimal tds:decimal)
        (let
            (
                (max-dispo:decimal
                    (cond
                        ((= dispo-type 1) ouro-supply)
                        ((= dispo-type 2) (floor (/ (* tdp ouro-supply) 1000.0) ouro-precision))
                        ((= dispo-type 3) (floor (* tds 1000.0) ouro-precision))
                        0.0
                    )
                )
            )
            (- 0.0 max-dispo)
        )
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    (defun URU_UpgradeTruefungibleToV2 (ids:[string])
        (map
            (lambda
                (id:string)
                (UR_Hibernation id)
            )
            ids
        )
    )
    (defun UR_P-KEYS:[string] ()
        (keys DPTF|PropertiesTable)
    )
    (defun UR_KEYS:[string] ()
        (keys DPTF|BalanceTable)
    )
    ;;
    ;;
    (defun UR_Konto:string (id:string)
        (at "owner-konto" (read DPTF|PropertiesTable id ["owner-konto"]))
    )
    (defun UR_Name:string (id:string)
        (at "name" (read DPTF|PropertiesTable id ["name"]))
    )
    (defun UR_Ticker:string (id:string)
        (at "ticker" (read DPTF|PropertiesTable id ["ticker"]))
    )
    (defun UR_Decimals:integer (id:string)
        (at "decimals" (read DPTF|PropertiesTable id ["decimals"]))
    )
    ;;
    (defun UR_CanUpgrade:bool (id:string)
        (at "can-upgrade" (read DPTF|PropertiesTable id ["can-upgrade"]))
    )
    (defun UR_CanChangeOwner:bool (id:string)
        (at "can-change-owner" (read DPTF|PropertiesTable id ["can-change-owner"]))
    )
    (defun UR_CanAddSpecialRole:bool (id:string)
        (at "can-add-special-role" (read DPTF|PropertiesTable id ["can-add-special-role"]))
    )
    (defun UR_CanFreeze:bool (id:string)
        (at "can-freeze" (read DPTF|PropertiesTable id ["can-freeze"]))
    )
    (defun UR_CanWipe:bool (id:string)
        (at "can-wipe" (read DPTF|PropertiesTable id ["can-wipe"]))
    )
    (defun UR_CanPause:bool (id:string)
        (at "can-pause" (read DPTF|PropertiesTable id ["can-pause"]))
    )
    ;;
    (defun UR_Paused:bool (id:string)
        (at "is-paused" (read DPTF|PropertiesTable id ["is-paused"]))
    )
    ;;
    (defun UR_Supply:decimal (id:string)
        (at "supply" (read DPTF|PropertiesTable id ["supply"]))
    )
    (defun UR_OriginMint:bool (id:string)
        (at "origin-mint" (read DPTF|PropertiesTable id ["origin-mint"]))
    )
    (defun UR_OriginAmount:decimal (id:string)
        (at "origin-mint-amount" (read DPTF|PropertiesTable id ["origin-mint-amount"]))
    )
    ;;
    (defun UR_FeeToggle:bool (id:string)
        (at "fee-toggle" (read DPTF|PropertiesTable id ["fee-toggle"]))
    )
    (defun UR_MinMove:decimal (id:string)
        (at "min-move" (read DPTF|PropertiesTable id ["min-move"]))
    )
    (defun UR_FeePromile:decimal (id:string)
        (at "fee-promile" (read DPTF|PropertiesTable id ["fee-promile"]))
    )
    (defun UR_FeeTarget:string (id:string)
        (at "fee-target" (read DPTF|PropertiesTable id ["fee-target"]))
    )
    (defun UR_FeeLock:bool (id:string)
        (at "fee-lock" (read DPTF|PropertiesTable id ["fee-lock"]))
    )
    (defun UR_FeeUnlocks:integer (id:string)
        (at "fee-unlocks" (read DPTF|PropertiesTable id ["fee-unlocks"]))
    )
    (defun UR_PrimaryFeeVolume:decimal (id:string)
        (at "primary-fee-volume" (read DPTF|PropertiesTable id ["primary-fee-volume"]))
    )
    (defun UR_SecondaryFeeVolume:decimal (id:string)
        (at "secondary-fee-volume" (read DPTF|PropertiesTable id ["secondary-fee-volume"]))
    )
    ;;
    (defun UR_RewardToken:[string] (id:string)
        (at "reward-token" (read DPTF|PropertiesTable id ["reward-token"]))
    )
    (defun UR_RewardBearingToken:[string] (id:string)
        (at "reward-bearing-token" (read DPTF|PropertiesTable id ["reward-bearing-token"]))
    )
    ;;
    (defun UR_Vesting:string (id:string)
        (at "vesting-link" (read DPTF|PropertiesTable id ["vesting-link"]))
    )
    (defun UR_Sleeping:string (id:string)
        (at "sleeping-link" (read DPTF|PropertiesTable id ["sleeping-link"]))
    )
    (defun UR_Hibernation:string (id:string)
        ;;#30M fix: was a "read" that silently backfilled a missing hibernation-link with a
        ;;live table `update` - a read/write-separation violation of the UR_* prefix contract.
        ;;Confirmed via a live StoaChain dirty-read (2026-08-28, see
        ;;OuronetInformational/memories/2026-08-28-querying-live-stoachain-via-pythia-dirty-read.md)
        ;;that every one of the 18 real deployed DPTF tokens already has this field populated -
        ;;the backfill branch was fully dead code, so no migration step was needed. The write is
        ;;removed; the in-memory default-value fallback (for any future schema-incomplete row)
        ;;is kept, so the return value is unchanged for every caller.
        (let
            (
                (default-value:string BAR)
                (temp (read DPTF|PropertiesTable id ["hibernation-link"]))
                (needs-populate:bool (= temp {}))
            )
            (if needs-populate default-value (at "hibernation-link" temp))
        )
    )
    (defun UR_Frozen:string (id:string)
        (at "frozen-link" (read DPTF|PropertiesTable id ["frozen-link"]))
    )
    (defun UR_Reservation:string (id:string)
        (at "reservation-link" (read DPTF|PropertiesTable id ["reservation-link"]))
    )
    (defun UR_Blessing:string (id:string)
        @doc "Blessed <B|> sibling of <id>, or BAR when it has none."
        ;;THE IN-MEMORY DEFAULT IS NOT OPTIONAL, and `UR_Hibernation` above is the precedent that
        ;;says why: `blessing-link` is a field added to an ALREADY-DEPLOYED schema, and a field
        ;;added to a deployed schema does not retroactively appear on existing rows. Every DPTF
        ;;issued before this round has a row with no such field, and `read` returns {} for it.
        ;;Read it bare and every one of those rows fails -- not this token's reads, EVERY token's.
        ;;
        ;;NO WRITE HERE. `UR_Hibernation` used to backfill from inside the reader and that was
        ;;removed as a read/write-separation violation of the UR_ contract. The repair
        ;;transaction owns the write; this owns only the answer.
        (let
            (
                (default-value:string BAR)
                (temp (read DPTF|PropertiesTable id ["blessing-link"]))
                (needs-populate:bool (= temp {}))
            )
            (if needs-populate default-value (at "blessing-link" temp))
        )
    )
    (defun URC_RecomputeEliteIdSet:[string] ()
        @doc "Derive the Elite-Auryn-class id set from THE REGISTRY -- the native id plus every \
            \ counterpart that exists, with BAR filtered out. \
            \ \
            \ THIS IS THE AUTHORITY; `DALOS::UR_EliteIdSet` is a cache of it. Seven table reads, \
            \ which is \
            \ exactly why it is not called from the balance choke point: that question is asked on \
            \ every per-account balance write in the system, and seven reads there would be a \
            \ chain-wide tax levied to protect one token. Called instead by `A_RefreshEliteIdSet` \
            \ and by `XI_SyncEliteIdSet`, i.e. only when a counterpart LINK is created. \
            \ \
            \ DEFINED HERE, after `UR_Blessing`, because Pact resolves within a module in source \
            \ order and this reads all six counterpart readers. \
            \ \
            \ THE REGISTRY STAYS HERE; THE CACHE LIVES IN DALOS. This module owns the counterpart \
            \ columns, so the derivation belongs here -- but the QUESTION \"is this id \
            \ Elite-class\" is asked from DPOF, ELITE, TFT and every Talos guard, and DALOS is the \
            \ only module all of them sit above. Writes as deep as the data, reads as low as the \
            \ readers."
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (let
                (
                    (ea:string (ref-DALOS::UR_EliteAurynID))
                )
                ;;`filter`, not `U|LST::UC_RemoveItem`, for one typing reason: that helper is
                ;;declared `:list` and this must answer `:[string]`, which the cache column is.
                (filter (lambda (i:string) (!= i BAR))
                    [ea
                     (UR_Frozen ea)
                     (UR_Reservation ea)
                     (UR_Vesting ea)
                     (UR_Sleeping ea)
                     (UR_Hibernation ea)
                     (UR_Blessing ea)]
                )
            )
        )
    )
    (defun UR_IzReservationOpen:bool (id:string)
        (at "reservation" (read DPTF|PropertiesTable id ["reservation"]))
    )
    ;;
    (defun UR_IzId:bool (id:string)
        (let
            (
                (trial (try false (read DPTF|PropertiesTable id))) 
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    ;;
    ;;
    (defun UR_Verum1:[string] (id:string)
        (at "a-frozen" (read DPTF|RoleTable id ["a-frozen"]))
    )
    (defun UR_Verum2:[string] (id:string)
        (at "r-burn" (read DPTF|RoleTable id ["r-burn"]))
    )
    (defun UR_Verum3:[string] (id:string)
        (at "r-mint" (read DPTF|RoleTable id ["r-mint"]))
    )
    (defun UR_Verum4:[string] (id:string)
        (at "r-fee-exemption" (read DPTF|RoleTable id ["r-fee-exemption"]))
    )
    (defun UR_Verum5:[string] (id:string)
        (at "r-transfer" (read DPTF|RoleTable id ["r-transfer"]))
    )
    ;;
    ;;
    (defun UR_IzAccount:bool (id:string account:string)
        (let
            (
                (trial (try false (read DPTF|BalanceTable (UC_IdAccount id account))))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun UR_AccountSupply:decimal (id:string account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (if (URC_IzCoreDPTF id)
                (ref-DALOS::UR_TF_AccountSupply account (= id (ref-DALOS::UR_OuroborosID)))
                (with-default-read DPTF|BalanceTable (UC_IdAccount id account)
                    { "balance" : 0.0 }
                    { "balance" := b}
                    b
                )
            )
        )
    )
    (defun UR_AccountFrozenState:bool (id:string account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (and
                (if (URC_IzCoreDPTF id)
                    (ref-DALOS::UR_TF_AccountFreezeState account (= id (ref-DALOS::UR_OuroborosID)))
                    (with-default-read DPTF|BalanceTable (UC_IdAccount id account)
                        { "frozen" : false}
                        { "frozen" := fr }
                        fr
                    )
                )
                (not (ref-DALOS::UR_AutonomicRoles account))
            )
        )
    )
    (defun UR_AccountRoleBurn:bool (id:string account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (or
                (if (URC_IzCoreDPTF id)
                    (ref-DALOS::UR_TF_AccountRoleBurn account (= id (ref-DALOS::UR_OuroborosID)))
                    (with-default-read DPTF|BalanceTable (UC_IdAccount id account)
                        { "role-burn" : false}
                        { "role-burn" := rb }
                        rb
                    )
                )
                (ref-DALOS::UR_AutonomicRoles account)
            )
            
        )
    )
    (defun UR_AccountRoleMint:bool (id:string account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (or
                (if (URC_IzCoreDPTF id)
                    (ref-DALOS::UR_TF_AccountRoleMint account (= id (ref-DALOS::UR_OuroborosID)))
                    (with-default-read DPTF|BalanceTable (UC_IdAccount id account)
                        { "role-mint" : false}
                        { "role-mint" := rm }
                        rm
                    )
                )
                (ref-DALOS::UR_AutonomicRoles account)
            )
        )
    )
    (defun UR_AccountRoleTransfer:bool (id:string account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (or
                (if (URC_IzCoreDPTF id)
                    (ref-DALOS::UR_TF_AccountRoleTransfer account (= id (ref-DALOS::UR_OuroborosID)))
                    (with-default-read DPTF|BalanceTable (UC_IdAccount id account)
                        { "role-transfer" : false}
                        { "role-transfer" := rt }
                        rt
                    )
                )
                (ref-DALOS::UR_AutonomicRoles account)
            )
            
        )
    )
    (defun UR_AccountRoleFeeExemption:bool (id:string account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (owner:string (UR_Konto id))
            )
            (fold (or) false
                [
                    (if (URC_IzCoreDPTF id)
                        (ref-DALOS::UR_TF_AccountRoleFeeExemption account (= id (ref-DALOS::UR_OuroborosID)))
                        (with-default-read DPTF|BalanceTable (UC_IdAccount id account)
                            { "role-fee-exemption" : false}
                            { "role-fee-exemption" := rfe }
                            rfe
                        )
                    )
                    (= account owner)
                    (ref-DALOS::UR_AutonomicRoles account)
                ]
            )
        )
    )
    (defun URC_IzRT:bool (reward-token:string)
        @doc "Returns a boolean, if token id is RT in any atspair"
        (UEV_id reward-token)
        (if (= (UR_RewardToken reward-token) [BAR])
            false
            true
        )
    )
    (defun URC_IzRTg:bool (atspair:string reward-token:string)
        @doc "Returns a boolean, if token id is RT in a specific atspair"
        (UEV_id reward-token)
        (if (= (UR_RewardToken reward-token) [BAR])
            false
            (if (= (contains atspair (UR_RewardToken reward-token)) true)
                true
                false
            )
        )
    )
    (defun URC_IzRBT:bool (reward-bearing-token:string)
        @doc "Returns a boolean, if token id is RBT in any atspair"
        (UEV_id reward-bearing-token)
        (if (= (UR_RewardBearingToken reward-bearing-token) [BAR])
            false
            true
        )
    )
    (defun URC_IzRBTg:bool (atspair:string reward-bearing-token:string)
        @doc "Returns a boolean, if token id is RBT in a specific atspair"
        (UEV_id reward-bearing-token)
        (if (= (UR_RewardBearingToken reward-bearing-token) [BAR])
            false
            (if (contains atspair (UR_RewardBearingToken reward-bearing-token))
                true
                false
            )
        )
    )
    (defun URC_IzCoreDPTF:bool (id:string)
        @doc "Returns a boolean, if id is a Core DPTF \
            \ Core DPTFs are OUROBOROS and IGNIS"
        (UEV_id id)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (iz-ouro-defined:bool (not (= ouro-id BAR)))
                (iz-ignis-defined:bool (not (= ignis-id BAR)))
            )
            (if (not iz-ouro-defined)
                (if (not iz-ignis-defined)
                        false
                        (= id ignis-id)
                    )
                (if (= id ouro-id)
                    true
                    (if (not iz-ignis-defined)
                        false
                        (= id ignis-id)
                    )
                )
            )
        )
    )
    (defun URC_Fee:[decimal] (id:string amount:decimal)
        @doc "Computes the DPTF transfer fee split given a DPTF Id and amount \
            \ Returns a list of decimals: \
            \ <primary-fee-value> - the actual transfer fee \
            \ <secondary-fee-value> - results when to many Fee-Unlocks have been executed \
            \ <remainder> - the Token amount that reaches the target"
        (let
            (
                (fee-toggle:bool (UR_FeeToggle id))
            )
            (if (= fee-toggle false)
                [0.0 0.0 amount]
                (let
                    (
                        (precision:integer (UR_Decimals id))
                        (fee-promile:decimal (UR_FeePromile id))
                        (fee-unlocks:integer (UR_FeeUnlocks id))
                        (volumetric-fee:decimal (UC_VolumetricTax id amount))
                        (primary-fee-value:decimal
                            (if (= fee-promile -1.0)
                                volumetric-fee
                                (floor (* (/ fee-promile 1000.0) amount) precision)
                            )
                        )
                        (secondary-fee-value:decimal
                            (if (= fee-unlocks 0)
                                0.0
                                (* (dec fee-unlocks) volumetric-fee)
                            )
                        )
                        (remainder:decimal (- amount (+ primary-fee-value secondary-fee-value)))
                    )
                    [primary-fee-value secondary-fee-value remainder]
                )
            )
        )
    )
    ;;
    (defun URC_HasVesting:bool (id:string)
        @doc "Returns a boolean if DPTF has a vesting counterpart"
        (if (= (UR_Vesting id) BAR)
            false
            true
        )
    )
    (defun URC_HasSleeping:bool (id:string)
        @doc "Returns a boolean if DPTF has a sleeping counterpart"
        (if (= (UR_Sleeping id) BAR)
            false
            true
        )
    )
    (defun URC_HasHibernation:bool (id:string)
        @doc "Returns a boolean if DPTF has a hibernation counterpart"
        (if (= (UR_Hibernation id) BAR)
            false
            true
        )
    )
    (defun URC_HasBlessing:bool (id:string)
        @doc "Returns a boolean if DPTF has a blessed counterpart"
        (if (= (UR_Blessing id) BAR)
            false
            true
        )
    )
    (defun URC_HasFrozen:bool (id:string)
        @doc "Returns a boolean if DPTF has a frozen counterpart"
        (if (= (UR_Frozen id) BAR)
            false
            true
        )
    )
    (defun URC_HasReserved:bool (id:string)
        @doc "Returns a boolean if DPTF has a reserved counterpart"
        (if (= (UR_Reservation id) BAR)
            false
            true
        )
    )
    (defun URCv_Parent:string (dptf:string)
        @doc "Computes <dptf> parent"
        (let
            (
                (fourth:string (drop 3 (take 4 dptf)))
            )
            (enforce (!= fourth BAR) "Frozen LP Tokens not allowed for this operation")
            (let
                (
                    (first-two:string (take 2 dptf))
                )
                (cond
                    ((= first-two "F|") (UR_Frozen dptf))
                    ((= first-two "R|") (UR_Reservation dptf))
                    ((= first-two "B|") (UR_Blessing dptf))
                    dptf
                )
            )
        )
    )
    (defun URC_TreasuryLowestDispo:decimal ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ouro:string (ref-DALOS::UR_OuroborosID))
            )
            (UC_TreasuryLowestDispo
                (UR_Supply ouro)
                (UR_Decimals ouro)
                (ref-DALOS::UR_DispoType)
                (ref-DALOS::UR_DispoTDP)
                (ref-DALOS::UR_DispoTDS)
            )
        )
    )
    ;;
    ;;  [URD]
    ;;
    ;;1] Returns True Fungibles held by Account
    (defun URH_HeldTrueFungibles:[string] (account:string)
        @doc "Returns all True Fungibles that are registered for a given <account>"
        (map (at "id")
            (select DPTF|BalanceTable ["id"]
                (where "account" (= account))
            )
        )
    )
    ;;2]Returns Accounts that are registered for a given DPTF
    (defun URH_ExistingTrueFungibles:[string] (dptf:string)
        @doc "Returns all Ouronet Accounts that are registered for a given <dptf>"
        (map (at "account")
            (select DPTF|BalanceTable ["account"]
                (where "id" (= dptf))
            )
        )
    )
    ;;3]Returns a List of DPTFs that are owned by a given Account for Management Purposes
    (defun URH_OwnedTrueFungibles:[string] (account:string)
        @doc "Returns all True Fungibles that can be managed by the given <account>"
        (map (at "id")
            (select DPTF|PropertiesTable ["id"]
                (where "owner-konto" (= account))
            )
        )
    )
    (defun URH_PropertiesCount:integer ()
        @doc "Row count. A FULL KEY SCAN, hence `URH_`. It exists so a reader in ANOTHER \
            \ module does not reach into this table directly: `(length (keys DPTF|PropertiesTable))` \
            \ written from outside is a cross-module TABLE touch, and NO interface can \
            \ declare a table, so `::` cannot express it at all -- the AppReads dashboard \
            \ counters were doing exactly that. Counts every TRUE-fungible that exists."
        (length (keys DPTF|PropertiesTable)))
    ;;
    ;;[URCi] cost readers — the single cost source per client/forward op. The C_/XE_ returns its URCi
    ;;  (billing); Phase 1.2 INFO previews from the same reader. Each == the prior inline cumulator.
    (defun URCi_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator} (entity-id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_BrandingCumulator (UR_Konto entity-id) 1.0)
        )
    )
    (defun URCi_RotateOwnership:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_RotateOwnership" "auth")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_Control:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_Control" "setup")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_TogglePause:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_TogglePause" "setup")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleReservation:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_ToggleReservation" "setup")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleFee:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_ToggleFee" "fee")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_SetMinMove:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_SetMinMove" "setup")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_SetFee:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_SetFee" "fee")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_SetFeeTarget:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_SetFeeTarget" "fee")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleFreezeAccount:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_ToggleFreezeAccount" "setup")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleBurnRole:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_ToggleBurnRole" "auth")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleMintRole:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_ToggleMintRole" "auth")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleFeeExemptionRole:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_ToggleFeeExemptionRole" "fee")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleTransferRole:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_ToggleTransferRole" "usage")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_WipeSlim:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_WipeSlim" "setup")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_Wipe:object{IgnisCollectorV4.OutputCumulator} (id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_Wipe" "setup")
                (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_Burn:object{IgnisCollectorV4.OutputCumulator} (id:string account:string)
        ;;REFUSAL PARITY (family K, 2026-09-15): this reader is shared by the exec's cumulator and
        ;;by INFO_DPTF|Burn, and without this line the PREVIEW narrated
        ;;"Succesfully burned 1.0 NOSUCHTOKEN-98c486052a51 on Account ..." for a token that does not
        ;;exist, while C_Burn refuses with UEV_id's own message. A non-existent token is a
        ;;STRUCTURAL impossibility -- no action by the caller makes the op available -- so the quote
        ;;was simply wrong, not merely optimistic about a balance. Guarded HERE rather than in the
        ;;INFO wrapper so both paths keep using one message.
        ;;Pinned by RedTeam/[RT-K]_PreviewParity.repl <<RT-K-002b>>.
        (UEV_id id)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator (ref-IGNIS::UC_IgnisPrice "DPTF|C_Burn" "usage") account (ref-IGNIS::URC_ZeroGAS id account) [])
        )
    )
    (defun URCi_Mint:object{IgnisCollectorV4.OutputCumulator} (id:string account:string origin:bool)
        ;;REFUSAL PARITY (family K, 2026-09-15): this reader is shared by the exec's cumulator and
        ;;by INFO_DPTF|Mint, and without this line the PREVIEW narrated
        ;;"Succesfully minted 1.0 NOSUCHTOKEN-98c486052a51 on Account ..." for a token that does not
        ;;exist, while C_Mint refuses with UEV_id's own message. A non-existent token is a
        ;;STRUCTURAL impossibility -- no action by the caller makes the op available -- so the quote
        ;;was simply wrong, not merely optimistic about a balance. Guarded HERE rather than in the
        ;;INFO wrapper so both paths keep using one message.
        ;;Pinned by RedTeam/[RT-K]_PreviewParity.repl <<RT-K-002c>>.
        (UEV_id id)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_Mint" "usage")
                account (ref-IGNIS::URC_ZeroGAS id account) []
            )
        )
    )
    (defun URCi_UpdateSpecialTrueFungible:object{IgnisCollectorV4.OutputCumulator} (main-dptf:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_LegCumulator "special-tf-link" (UR_Konto main-dptf))
        )
    )
    ;;  Group C — pure cost readers whose cumulator/price were previously coupled to a write.
    ;;  ToggleFeeLock: full cumulator, re-derived from fee-unlocks (must be read PRE-increment — see C_).
    (defun URCi_ToggleFeeLock:object{IgnisCollectorV4.OutputCumulator} (id:string toggle:bool)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (unlock-costs:[decimal] (if toggle [0.0 0.0] (ref-IGNIS::UC_FeeUnlockPrice)))
                (gas-costs:decimal (+ (ref-IGNIS::UC_IgnisLeg "tier-small") (at 0 unlock-costs)))
                (output:bool (> (at 1 unlock-costs) 0.0))
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator gas-costs (UR_Konto id) (ref-IGNIS::URC_IsVirtualGasZero) [output])
        )
    )
    ;;  Issue: two native/gas price rails per issued token; the cumulator's output (created IDs) stays in XB_IssueFree.
    (defun URCi_IssueGas:decimal (token-count:integer)
        @doc "IGNIS issuance price per token. Sourced from the CENTRAL IG|DETER map in the \
            \ IGNIS module (rehaul substage 5, 1 ignis = 1 cent): true fungible issuance = $10 = 1000 ignis/token (owner 2026-09-05). \
            \ Shared by the exec path and its INFO_* preview, so both move as one."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            ;;deterrence scales PER TOKEN; the op's own compute is charged ONCE
            (+ (* (dec token-count) (ref-IGNIS::UC_IgnisDeter "issue-tf"))
               (ref-IGNIS::UC_IgnisComponents "DPTF|C_Issue"))
        )
    )
    (defun URCi_IssueStoa:decimal (token-count:integer)
        @doc "STOA leg of issuance, per token. Carries the SAME DOLLAR VALUE as the IGNIS deter \
            \ (true fungible = $10 => 100 STOA), converted at the live STOA price by UC_StoaPrice — so \
            \ when a real STOA price replaces the $0.10 peg the AMOUNT moves but the value the \
            \ user pays does not. Shared by the exec path and its INFO_* preview."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (* (dec token-count) (ref-IGNIS::UC_StoaPrice "issue-tf"))
        )
    )
    ;;  UpgradeBranding: STOA price is unconditionally months x "blue" (BRD's XE_UpgradeBranding returns the same).
    (defun URCi_UpgradeBranding:decimal (months:integer)
        (let
            (
                (ref-BRD:module{BrandingV3} BRD)
            )
            (ref-BRD::URCi_UpgradeBranding months)
        )
    )
    ;;  DeployAccount: CORE XBv_DeployAccount returns no cumulator; the ignis|small toll is billed
    ;;  by Talos keyed on the deployed account. This reader single-sources that toll for exec + INFO.
    (defun URCi_DeployAccount:object{IgnisCollectorV4.OutputCumulator} (account:string)
        @doc "IGNIS cost of DELIBERATE token-account creation (the explicit DPTF|C_DeployAccount \
            \ entrypoint, billed at its Talos wrapper): the central IG|DETER token-account tier \
            \ (50) — an anti-spam deterrent per owner 2026-09-05. Auto-creation inside a transfer \
            \ never reaches this reader and stays FREE (S1 constraint). Shared by exec + INFO_*."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPTF|C_DeployAccount" "token-account")
                account (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    ;;  ToggleFeeLock STOA leg: the unlock price rail (0.0 when locking); mirrors the STOA amount
    ;;  C_ToggleFeeLock collects (at 1 (IGNIS::UC_FeeUnlockPrice)) — FLAT since 2026-09-06; the
    ;;  <fee-unlocks> count no longer scales it (this line described the retired ladder). Pure.
    (defun URCi_ToggleFeeLockStoa:decimal (id:string toggle:bool)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (if toggle 0.0 (at 1 (ref-IGNIS::UC_FeeUnlockPrice)))
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    (defun UEV_ParentOwnership (dptf:string)
        @doc "Enforces: \
            \ <dptf> Ownership, if <dptf> is pure \
            \ <(UR_Frozen dptf)>, if its a f|dptf \
            \ (UR_Reservation dptf), if its a r|dptf \
            \ While ensuring a Frozen LP cant be used for this operation."
        (CAP_Owner (URCv_Parent dptf))
    )
    (defun UEV_ExecutorIsKonto (executor:string id:string)
        @doc "BINDS the named <executor> to DPTF <id>'s owner. \
            \ \
            \ Ownership of <executor> is proven INDIRECTLY: every entrypoint that calls this \
            \ reaches <CAP_Owner id>, which enforces ownership of <(UR_Konto id)>. This supplies \
            \ the other half -- that the account the caller NAMED is that same owner. Without \
            \ it the executor parameter would be DECORATIVE, a name the function never reads, \
            \ which is worse than absent because it reads as verified. \
            \ (patron/executor canon 2.2: an indirect route is permitted and MUST be named.) \
            \ \
            \ NOT used by C_Mint / C_Burn. Their capabilities enforce \
            \ CAP_EnforceAccountOwnership on the executor DIRECTLY and unconditionally, so the \
            \ executor is already proven there and a binding would re-check a settled fact."
        (enforce (= executor (UR_Konto id)) "Executor is not the Token Owner")
    )
    (defun UEV_ExecutorIsParentKonto (executor:string entity-id:string)
        @doc "The <UEV_ExecutorIsKonto> binding for the BRANDING entrypoints, whose authority is \
            \ the PARENT token's owner rather than the entity's own -- branding an f|/r| variant \
            \ is the pure parent's right. Mirrors <UEV_ParentOwnership>, which is the capability \
            \ half of the same pair."
        (enforce (= executor (UR_Konto (URCv_Parent entity-id))) "Executor is not the Parent Token Owner")
    )
    (defun UEV_id (id:string)
        (with-default-read DPTF|PropertiesTable id
            { "supply" : -1.0 }
            { "supply" := s }
            (enforce
                (>= s 0.0)
                (format "DPTF ID {} does not exist" [id])
            )
        )
    )
    (defun UEV_CheckID:bool (id:string)
        (with-default-read DPTF|PropertiesTable id
            { "supply" : -1.0 }
            { "supply" := s }
            (if (>= s 0.0)
                true
                false
            )
        )
    )
    (defun UEV_Amount (id:string amount:decimal)
        (let
            (
                (decimals:integer (UR_Decimals id))
            )
            (enforce
                (= (floor amount decimals) amount)
                (format "{} is not conform with the {} prec." [amount id])
            )
            (enforce
                (> amount 0.0)
                (format "{} is not a Valid Transaction amount" [amount])
            )
        )
    )
    (defun UEV_CheckAmount:bool (id:string amount:decimal)
        (let
            (
                (decimals:integer (UR_Decimals id))
                (decimal-check:bool (if (= (floor amount decimals) amount) true false))
                (positivity-check:bool (if (> amount 0.0) true false))
                (result:bool (and decimal-check positivity-check))
            )
            result
        )
    )
    (defun UEV_CanChangeOwnerON (id:string)
        (let
            (
                (x:bool (UR_CanChangeOwner id))
            )
            (enforce x (format "{} ownership cannot be changed" [id]))
        )
    )
    (defun UEV_CanUpgradeON (id:string)
        (let
            (
                (x:bool (UR_CanUpgrade id))
            )
            (enforce x (format "{} properties cannot be upgraded" [id]))
        )
    )
    (defun UEV_CanAddSpecialRoleON (id:string)
        (let
            (
                (x:bool (UR_CanAddSpecialRole id))
            )
            (enforce x (format "For {} no special roles can be added" [id])
            )
        )
    )
    (defun UEV_CanFreezeON (id:string)
        (let
            (
                (x:bool (UR_CanFreeze id))
            )
            (enforce x (format "{} cannot be freezed" [id])
            )
        )
    )
    (defun UEV_CanWipeON (id:string)
        (let
            (
                (x:bool (UR_CanWipe id))
            )
            (enforce x (format "{} cannot be wiped" [id])
            )
        )
    )
    (defun UEV_CanPauseON (id:string)
        (let
            (
                (x:bool (UR_CanPause id))
            )
            (enforce x (format "{} cannot be paused" [id])
            )
        )
    )
    (defun UEV_PauseState (id:string state:bool)
        (let
            (
                (x:bool (UR_Paused id))
            )
            ;;Arm 1 fires when the token is NOT paused (it enforces x = is-paused), so the old
            ;;wording "must not be paused for action" said the opposite of the condition that
            ;;produced it. Aligned with DPOF/DPDC/DPMF, which all word this arm "is already
            ;;unpaused". Arm 2 was already correct and is left as-is.
            (if state
                (enforce x (format "{} is already unpaused" [id]))
                (enforce (not x) (format "{} is paused; transfers are paused" [id]))
            )
        )
    )
    (defun UEV_ReservationState (id:string state:bool)
        (let
            (
                (x:bool (UR_IzReservationOpen id))
            )
            ;;Both messages were INVERTED: arm 1 enforces x (= is-open) so it fires when
            ;;reservations are CLOSED, yet reported "already open"; arm 2 fires when they are
            ;;OPEN and reported "already closed". Swapped, so each names the state that actually
            ;;tripped it -- the same "is already <current state>" shape the sibling
            ;;UEV_PauseState guards use across DPOF/DPDC/DPMF.
            (if state
                (enforce x (format "{} is already closed for reservations" [id]))
                (enforce (not x) (format "{} is already open for reservations" [id]))
            )
        )
    )
    (defun UEV_AccountBurnState (id:string account:string state:bool)
        (let
            (
                (x:bool (UR_AccountRoleBurn id account))
            )
            (enforce (= x state) (format "Burn Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountTransferState (id:string account:string state:bool)
        (let
            (
                (x:bool (UR_AccountRoleTransfer id account))
            )
            (enforce (= x state) (format "Transfer Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountFreezeState (id:string account:string state:bool)
        (let
            (
                (x:bool (UR_AccountFrozenState id account))
            )
            (enforce (= x state) (format "Frozen for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_Virgin (id:string)
        (let
            (
                (om:bool (UR_OriginMint id))
                (oma:decimal (UR_OriginAmount id))
            )
            (enforce
                (and (= om false) (= oma 0.0))
                (format "Origin Mint for {} is offline" [id])
            )
        )
    )
    (defun URC_ActiveTransferRoles:integer (id:string)
        @doc "How many accounts actually hold the transfer role -- BAR-aware."
        ;;KEPT AFTER A REVERTED GUARD, because the number is worth being able to read even
        ;;though nothing enforces on it.
        ;;
        ;;It arrived with `UEV_SpecialTransferRoleFloor`, which refused to let a Frozen token's
        ;;LAST transfer role be lifted on the grounds that doing so silently un-restricts the
        ;;token. The observation was correct and the conclusion was wrong:
        ;;`VST|C_ToggleTransferRoleFrozenDPTF` exists PRECISELY so the parent owner can manage
        ;;that role, lifting included. Owner, 2026-11-18: *"if there is a function specially
        ;;created to lift the role, then that must be permitted."* A capability built on purpose
        ;;is not a gap, and a guard that closes one is a regression wearing a fix's clothes.
        ;;
        ;;`VST-B6` now pins the lift as DELIBERATE, using this reader to show it genuinely
        ;;reaches zero -- so the next reader who notices what it allows finds a decision rather
        ;;than an oversight.
        ;;THE BAR-AWARE COUNT, AND IT IS NOT THE LIST LENGTH. `09_TFT.pact` decides whether a
        ;;token is transfer-restricted with
        ;;    (if (and (= lvf 1) (= verum-five [BAR])) 0 lvf)
        ;;because a role list that has been emptied reads [BAR], not []. Any guard that counted
        ;;`length` instead would see 1 where the transfer path sees 0, and would be guarding a
        ;;number nothing else uses. Duplicated here rather than imported because DPTF cannot
        ;;call forward into TFT.
        (let
            (
                (v5:[string] (UR_Verum5 id))
            )
            (if (and (= (length v5) 1) (= v5 [BAR]))
                0
                (length v5)
            )
        )
    )
    (defun UEV_TransferRoleIsMutable (id:string)
        @doc "Refuses any transfer-role mutation on a Blessed <B|> true fungible."
        ;;FREE TRANSFERABILITY IS A PROPERTY OF THE TYPE, exactly as the 25% fee is, and for the
        ;;same reason: the two only make sense together. `XI_CreateSpecialTrueFungibleLink`
        ;;declines to grant the role for fr-tag 3; this is what stops anyone granting it
        ;;afterwards. Without it, "not restricted" would mean "not restricted YET".
        (enforce (!= (take 2 id) BLESSED|PREFIX)
            "Blessed Tokens are freely transferable and cannot be transfer restricted")
    )
    (defun UEV_FeeIsMutable (id:string)
        @doc "Refuses any fee mutation on a Blessed <B|> true fungible."
        ;;THE BLESSED FEE IS INNATE, NOT CONFIGURED. Owner, 2026-11-18: *"The fee for the bless
        ;;variant must be innate and unchangeable. That's how it should work, so it's set at link
        ;;definition and is later unchangeable for the blessed type."*
        ;;
        ;;A STRUCTURAL REFUSAL, NOT `fee-lock`. The lock was the obvious lever and it is the
        ;;wrong one: it can be reopened through `DPTF|S>X_TG_FEE-LOCK` for a price. Innate means
        ;;there is no price, so the refusal keys on what the token IS -- its `B|` prefix -- and
        ;;is composed into all four fee-mutating capabilities (SET_FEE, SET_FEE-TARGET,
        ;;TOGGLE_FEE, X_TG_FEE-LOCK). Missing any one of them would leave a way around the
        ;;other three.
        ;;
        ;;`(take 2 id)` is this module's own prefix idiom -- see `URCv_Parent`, which dispatches
        ;;F| / R| / B| the same way.
        (enforce (!= (take 2 id) "B|")
            "Blessed Tokens carry an innate transfer fee that cannot be changed")
    )
    (defun UEV_FeeLockState (id:string state:bool)
        (let
            (
                (x:bool (UR_FeeLock id))
            )
            (enforce (= x state) (format "Fee-lock for {} must be set to {} for exec" [id state]))
        )
    )
    (defun UEV_FeeToggleState (id:string state:bool)
        (let
            (
                (x:bool (UR_FeeToggle id))
            )
            (enforce (= x state) (format "Fee-Toggle for {} must be set to {} for exec" [id state]))
        )
    )
    (defun UEV_AccountMintState (id:string account:string state:bool)
        (let
            (
                (x:bool (UR_AccountRoleMint id account))
            )
            (enforce (= x state) (format "Mint Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountFeeExemptionState (id:string account:string state:bool)
        (let
            (
                (x:bool (UR_AccountRoleFeeExemption id account))
            )
            (enforce (= x state) (format "Fee-Exemption Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_Vesting (id:string existance:bool)
        (let
            (
                (has-vesting:bool (URC_HasVesting id))
            )
            (enforce (= has-vesting existance) (format "Vesting for the Token {} is not satisfied with existance {}" [id existance]))
        )
    )
    (defun UEV_Sleeping (id:string existance:bool)
        (let
            (
                (has-sleeping:bool (URC_HasSleeping id))
            )
            (enforce (= has-sleeping existance) (format "Sleeping for the Token {} is not satisfied with existance {}" [id existance]))
        )
    )
    (defun UEV_Hibernation (id:string existance:bool)
        (let
            (
                (has-hibernation:bool (URC_HasHibernation id))
            )
            (enforce (= has-hibernation existance) (format "Hibernation for the Token {} is not satisfied with existance {}" [id existance]))
        )
    )
    (defun UEV_Blessing (id:string existance:bool)
        (let
            (
                (has-blessing:bool (URC_HasBlessing id))
            )
            (enforce (= has-blessing existance) (format "Blessing for the Token {} is not satisfied with existance {}" [id existance]))
        )
    )
    (defun UEV_Frozen (id:string existance:bool)
        (let
            (
                (has-frozen:bool (URC_HasFrozen id))
            )
            (enforce (= has-frozen existance) (format "Frozen for the Token {} is not satisfied with existance {}" [id existance]))
        )
    )
    (defun UEV_Reserved (id:string existance:bool)
        (let
            (
                (has-reserved:bool (URC_HasReserved id))
            )
            (enforce (= has-reserved existance) (format "Reserved for the Token {} is not satisfied with existance {}" [id existance]))
        )
    )
    (defun CAP_Owner (id:string)
        @doc "Enforces DPTF Token ID Ownership"
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (UR_Konto id))
        )
    )
    ;;{5.5}  Write [W]
    (defun WW_UpdateBalance (id:string account:string new-balance:decimal)
        (require-capability (SECURE))
        (let
            (
                (tk:string (UC_IdAccount id account))
                (data-obj:object (read DPTF|BalanceTable tk))
                (has-removable:bool (contains "exist" data-obj))
                (new-balance-obj:object
                    (+
                        {"balance" : new-balance}
                        (remove "balance" data-obj)
                    )
                )
            )
            (write DPTF|BalanceTable tk
                (if has-removable
                    (remove "exist" new-balance-obj)
                    new-balance-obj
                )
            )
        )
    )
    ;;{5.6}  Aux/X
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_IssueLP:object{IgnisCollectorV4.OutputCumulator}
        (name:string ticker:string)
        @doc "Issues a DPTF Token as a Liquidity Pool Token. A LP DPTF follows specific rules in naming."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (swp-sc:string (ref-DALOS::GOV|SWP|SC_NAME))
                )
                (XB_IssueFree swp-sc [name] [ticker] [24] [false] [false] [true] [false] [false] [false] [true])
            )
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPTF|C>ISSUE
    (defun XB_IssueFree:object{IgnisCollectorV4.OutputCumulator}
        (
            account:string
            name:[string]
            ticker:[string]
            decimals:[integer]
            ;;
            can-upgrade:[bool]
            can-change-owner:[bool]
            can-add-special-role:[bool]
            ;;
            can-freeze:[bool]
            can-wipe:[bool]
            can-pause:[bool]
            ;;
            iz-special:[bool]
        )
        (P|UEV_IMC)
        (with-capability (DPTF|C>ISSUE account name ticker decimals can-change-owner can-upgrade can-add-special-role can-freeze can-wipe can-pause)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-BRD:module{BrandingV3} BRD)
                    (l1:integer (length name))
                    (gas-costs:decimal (URCi_IssueGas l1))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    (folded-lst:[string]
                        (fold
                            (lambda
                                (acc:[string] index:integer)
                                (let
                                    (
                                        (id:string
                                            (XIv_Issue
                                                account
                                                (at index name)
                                                (at index ticker)
                                                (at index decimals)
                                                (at index can-change-owner)
                                                (at index can-upgrade)
                                                (at index can-add-special-role)
                                                (at index can-freeze)
                                                (at index can-wipe)
                                                (at index can-pause)
                                                (at index iz-special)
                                            )
                                        )
                                    )
                                    (ref-BRD::XE_Issue id)
                                    (ref-U|LST::UC_AppL acc id)
                                )
                            )
                            []
                            (enumerate 0 (- l1 1))
                        )
                    )
                )
                (ref-IGNIS::UDC_ConstructOutputCumulator gas-costs account trigger folded-lst)
            )
        )
    )
    ;;Enforce: <account> existence cannot be relocated. There is no defcap on this path to
    ;;          host it, and the two Talos doors differ precisely here: the CLIENT door proves
    ;;          existence as a side effect of CAP_EnforceAccountOwnership, but the ADMIN door
    ;;          deliberately has NO ownership check on the target -- that absence is its reason
    ;;          to exist. Hoisting the check into the doors would therefore duplicate it into
    ;;          one that does not need it and one that does, and would leave XB_DeployAccountWNE's
    ;;          external callers (ATS/SWP/VST) unguarded. It guards the write, so it lives here.
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XBv_DeployAccount (id:string account:string)
        @doc "Activates DPTF <id> on <account> -- writes the zero balance row if absent, \
            \ preserving an existing row's fields. \
            \ \
            \ RECLASSIFIED FROM `C_DeployAccount` 2026-09-21 (owner). It was never a client \
            \ function: it builds no OutputCumulator, and it was called by `XIv_Issue` and \
            \ `XB_DeployAccountWNE` -- an X_ reaching into a C_, which inverts the layering. \
            \ A `C_` and an `A_` are the FINAL functions of a module, the ones Talos wraps; \
            \ nothing inside the module may call them. Both Talos doors now wrap this X_ \
            \ instead, and they are where the two policies differ: \
            \ \
            \   DPTF|C_DeployAccount  self-service. The caller must own <account>, and PAYS. \
            \   DPTF|A_DeployAccount  admin only. Deploys for SOMEONE ELSE, no ownership check \
            \                         on the target -- the case a user cannot serve. \
            \ \
            \ Neither is usually needed: an account is created automatically as required. Both \
            \ exist for flexibility."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (f:bool false)
                (tk:string (UC_IdAccount id account))
            )
            (ref-DALOS::UEV_EnforceAccountExists account)
            (UEV_id id)
            (with-default-read DPTF|BalanceTable tk
                (UDC_TrueFungibleAccount 0.0 f f f f f id account)
                {"balance"                  := b
                ,"frozen"                   := f
                ,"role-burn"                := rb
                ,"role-mint"                := rm
                ,"role-transfer"            := rt
                ,"role-fee-exemption"       := rfe
                ,"id"                       := i
                ,"account"                  := a
                }
                (write DPTF|BalanceTable tk
                    (UDC_TrueFungibleAccount b f rb rm rt rfe i a)
                )
            )
        )
    )
    ;;Enforce: per-element-in-map -- XB_IssueFree maps this over LISTS (name/ticker/decimals), so
    ;;          UEV_Decimals validates one element. DPTF|C>ISSUE receives the whole [integer] list and has
    ;;          no per-element loop; adding one purely for decimals is more code. (ATS does have such a
    ;;          loop, so ATS's copy was a true duplicate and was deleted.)
    ;;Protection: Class 2 — SECURE
    (defun XIv_Issue:string
        (
            account:string
            name:string
            ticker:string
            decimals:integer
            can-change-owner:bool
            can-upgrade:bool
            can-add-special-role:bool
            can-freeze:bool
            can-wipe:bool
            can-pause:bool
            iz-special:bool
        )
        (require-capability (SECURE))
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (id:string (ref-U|DALOS::UDC_Makeid ticker))
            )
            (ref-U|DALOS::UEV_Decimals decimals)
            (ref-U|DALOS::UEV_NameOrTicker name true iz-special)
            (ref-U|DALOS::UEV_NameOrTicker ticker false iz-special)
            (insert DPTF|PropertiesTable id
                {"id"                   : id
                ,"owner-konto"          : account
                ,"name"                 : name
                ,"ticker"               : ticker
                ,"decimals"             : decimals
                ;;
                ,"can-upgrade"          : can-upgrade
                ,"can-change-owner"     : can-change-owner
                ,"can-add-special-role" : can-add-special-role
                ,"can-freeze"           : can-freeze
                ,"can-wipe"             : can-wipe
                ,"can-pause"            : can-pause
                ;;
                ,"is-paused"            : false
                ;;
                ,"supply"               : 0.0
                ,"origin-mint"          : false
                ,"origin-mint-amount"   : 0.0
                ;;
                ;;THE BLESSED BRANCH IS THE WHOLE INNATE-FEE MECHANISM. Every other token is
                ;;issued fee-less and configured later by its owner; a B| token is issued WITH
                ;;its fee, because for that type the fee is not a setting, it is what the type
                ;;IS. `fee-lock` goes on in the same breath, and `UEV_FeeIsMutable` refuses the
                ;;unlock -- lock alone is only a price, not a guarantee.
                ,"fee-toggle"           : (= (take 2 id) BLESSED|PREFIX)
                ,"min-move"             : -1.0
                ,"fee-promile"          : (if (= (take 2 id) BLESSED|PREFIX) BLESSED|FEE_PROMILE 0.0)
                ,"fee-target"           : (if (= (take 2 id) BLESSED|PREFIX) DALOS|SC_NAME OUROBOROS|SC_NAME)
                ,"fee-lock"             : (= (take 2 id) BLESSED|PREFIX)
                ,"fee-unlocks"          : 0
                ,"primary-fee-volume"   : 0.0
                ,"secondary-fee-volume" : 0.0
                ;;
                ,"reward-token"         : [BAR]
                ,"reward-bearing-token" : [BAR]
                ;;
                ,"vesting-link"         : BAR
                ,"sleeping-link"        : BAR
                ,"frozen-link"          : BAR
                ,"blessing-link"        : BAR
                ,"reservation-link"     : BAR
                ,"hibernation-link"     : BAR
                ,"reservation"          : false}
            )
            (XI_WriteRoles id
                (UDC_VerumRoles
                    [BAR]
                    [BAR]
                    [BAR]
                    [BAR]
                    [BAR]
                )
            )
            (XBv_DeployAccount id account)
            id
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XB_DeployAccountWNE (account:string id:string)
        (P|UEV_IMC)
        (let
            (
                (exist-account:bool (UR_IzAccount id account))
            )
            (if (not exist-account)
                (XBv_DeployAccount id account)
                true
            )
        )
    )
    ;;1]DPTF|PropertiesTable
    ;;Protection: Class 3 — Custom: DPTF|S>ROTATE-OWNERSHIP
    (defun XI_ChangeOwnership (id:string new-owner:string)
        (require-capability (DPTF|S>ROTATE-OWNERSHIP id new-owner))
        (update DPTF|PropertiesTable id
            {"owner-konto"                      : new-owner}
        )
    )
    ;;Protection: Class 3 — Custom: DPTF|S>CONTROL
    (defun XI_Control (id:string can-upgrade:bool can-change-owner:bool can-add-special-role:bool can-freeze:bool can-wipe:bool can-pause:bool)
        (require-capability (DPTF|S>CONTROL id))
        (update DPTF|PropertiesTable id
            {"can-upgrade"                      : can-upgrade
            ,"can-change-owner"                 : can-change-owner
            ,"can-add-special-role"             : can-add-special-role
            ,"can-freeze"                       : can-freeze
            ,"can-wipe"                         : can-wipe
            ,"can-pause"                        : can-pause}
        )
    )
    ;;Protection: Class 3 — Custom: DPTF|S>TOGGLE_PAUSE
    (defun XI_TogglePause (id:string toggle:bool)
        (require-capability (DPTF|S>TOGGLE_PAUSE id toggle))
        (update DPTF|PropertiesTable id
            { "is-paused" : toggle}
        )
    )
    ;;Enforce: 5 call sites (C_Burn, C_Mint, C_Wipe, C_WipeSlim, XI_CPF_BurnFee) -- relocating UEV_Amount
    ;;          duplicates it 5x. AND read-and-write-in-one: the supply-underflow guard reads <supply> and
    ;;          writes it back, so a defcap would have to re-read the same row.
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XBv_UpdateSupply (id:string amount:decimal direction:bool)
        (P|UEV_IMC)
        (UEV_Amount id amount)
        (if (= direction true)
            (with-read DPTF|PropertiesTable id
                { "supply" := s }
                ;;UNREACHABLE BY ARITHMETIC -- unlike its twin on the debit branch below, which is a
                ;;live backstop. `UEV_Amount` runs FIRST (two lines up) and enforces `amount > 0.0`,
                ;;and a supply is never negative (this very pair of guards is what keeps it so). So
                ;;`(+ s amount)` is a positive added to a non-negative and cannot be < 0.0.
                ;;The DEBIT branch IS reachable -- `(- s amount)` goes negative when an account holds
                ;;more than the token's total supply -- and is driven by
                ;;REPL/modules/DPTF.repl <<DPTF-G12>>, which forces that corruption and watches this
                ;;message stop the burn. Both sites share the wording, so only that test proves one.
                (enforce (>= (+ s amount) 0.0) "DPTF Token Supply cannot be updated to negative values!")
                (update DPTF|PropertiesTable id { "supply" : (+ s amount)})
            )
            (with-read DPTF|PropertiesTable id
                { "supply" := s }
                (enforce (>= (- s amount) 0.0) "DPTF Token Supply cannot be updated to negative values!")
                (update DPTF|PropertiesTable id { "supply" : (- s amount)})
            )
        )
    )
    ;;
    ;;Protection: Class 3 — Custom: DPTF|S>TOGGLE_FEE
    (defun XI_ToggleFee(id:string toggle:bool)
        (require-capability (DPTF|S>TOGGLE_FEE id toggle))
        (update DPTF|PropertiesTable id
            { "fee-toggle" : toggle}
        )
    )
    ;;Protection: Class 3 — Custom: DPTF|S>SET_MIN-MOVE
    (defun XI_SetMinMove (id:string min-move-value:decimal)
        (require-capability (DPTF|S>SET_MIN-MOVE id min-move-value))
        (update DPTF|PropertiesTable id
            { "min-move" : min-move-value}
        )
    )
    ;;Protection: Class 3 — Custom: DPTF|S>SET_FEE
    (defun XI_SetFee (id:string fee:decimal)
        (require-capability (DPTF|S>SET_FEE id fee))
        (update DPTF|PropertiesTable id
            { "fee-promile" : fee}
        )
    )
    ;;Protection: Class 3 — Custom: DPTF|S>SET_FEE-TARGET
    (defun XI_SetFeeTarget (id:string target:string)
        (require-capability (DPTF|S>SET_FEE-TARGET id target))
        (update DPTF|PropertiesTable id
            { "fee-target" : target}
        )
    )
    ;;Protection: Class 3 — Custom: DPTF|S>X_TG_FEE-LOCK
    (defun XI_ToggleFeeLock:[decimal] (id:string toggle:bool)
        (require-capability (DPTF|S>X_TG_FEE-LOCK id toggle))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (update DPTF|PropertiesTable id
                { "fee-lock" : toggle}
            )
            (if (= toggle true)
                [0.0 0.0]
                (ref-IGNIS::UC_FeeUnlockPrice)
            )
        )
    )
    ;;Enforce: read-and-write-in-one -- <fee-unlocks> is read here and written back incremented, so a
    ;;          defcap would have to re-read the same row. The cap is economic, not cosmetic: URC_Fee
    ;;          prices every transfer's secondary fee at (fee-unlocks - 1) x volumetric-fee.
    ;;Protection: Class 2 — SECURE
    (defun XIv_IncrementFeeUnlocks (id:string)
        (require-capability (SECURE))
        (with-read DPTF|PropertiesTable id
            { "fee-unlocks" := fu }
            ;;UNTESTABLE-EXTERNALLY: XIv_IncrementFeeUnlocks sits behind (require-capability (SECURE)), and SECURE cannot be acquired from outside
            ;;this module -- so no REPL negative test can reach this line. The guard is LIVE and
            ;;does real work on the in-module path; it is NOT dead code. Distinguished from
            ;;the UNREACHABLE marker deliberately: that marker means no input can trip the guard at all.
            (enforce (< fu 7) (format "Cannot increment Fee Unlocks for Token {}" [id]))
            (update DPTF|PropertiesTable id
                {"fee-unlocks" : (+ fu 1)}
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateFeeVolume (id:string amount:decimal primary:bool)
        (P|UEV_IMC)
        (UEV_Amount id amount)
        (if primary
            (with-read DPTF|PropertiesTable id
                { "primary-fee-volume" := pfv }
                (update DPTF|PropertiesTable id
                    {"primary-fee-volume" : (+ pfv amount)}
                )
            )
            (with-read DPTF|PropertiesTable id
                { "secondary-fee-volume" := sfv }
                (update DPTF|PropertiesTable id
                    {"secondary-fee-volume" : (+ sfv amount)}
                )
            )
        )
    )
    ;;
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateRewardToken (atspair:string id:string direction:bool)
        (P|UEV_IMC)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (with-read DPTF|PropertiesTable id
                {"reward-token" := rt}
                (if (= direction true)
                    (if (= (at 0 rt) BAR)
                        (update DPTF|PropertiesTable id
                            {"reward-token" : [atspair]}
                        )
                        (update DPTF|PropertiesTable id
                            {"reward-token" : (ref-U|LST::UC_AppL rt atspair)}
                        )
                    )
                    ;;SENTINEL RESTORED ON REMOVE (2026-09-13). `UC_RemoveItem` is
                    ;;`(filter (!= item) in)`, so removing the LAST remaining atspair yields the bare
                    ;;empty list -- breaking the `[BAR]`-sentinel invariant that the ADD branch
                    ;;directly above this one is careful to maintain. The two branches were
                    ;;asymmetric: ADD understood the sentinel, REMOVE did not.
                    ;;
                    ;;WHY IT MATTERED. `URC_IzRT` decides "is this token a reward token anywhere?" by
                    ;;`(if (= (UR_RewardToken id) [BAR]) false true)`. An empty list is not `[BAR]`,
                    ;;so the token would answer TRUE -- claiming to be a reward token while holding
                    ;;no pairs -- and every transfer of it routes into `TFT::URCx_CPF_RT`, which does
                    ;;`(enumerate 0 (- (length ats-pairs) 1))`. On an empty list that is
                    ;;`(enumerate 0 -1)` = the DESCENDING PAIR `[0, -1]`, so `(at 0 [])` faults.
                    ;;The token becomes permanently untransferable -- and un-repairable, because the
                    ;;ADD branch opens with `(at 0 rt)`, which faults on `[]` too.
                    ;;
                    ;;The `(> rt-position 0)` guard in `ATSU|C>X_REMOVE-SECONDARY` does NOT prevent
                    ;;this: it protects position 0 of the ATS PAIR's reward-token list, a different
                    ;;list from the DPTF's list of pairs. A token that is the sole SECONDARY RT of
                    ;;one pair passes that guard; the precondition is reachable through the ordinary
                    ;;`ATS|C_AddSecondary` client path (verified live).
                    ;;
                    ;;Restoring the sentinel is the minimal repair and is symmetric with ADD: lists
                    ;;of length >= 1 after the filter are untouched, so this changes behaviour ONLY
                    ;;in the case that was broken. Invariant swept by REPL/modules/ATS.repl <<ATS-F1>>.
                    (update DPTF|PropertiesTable id
                        {"reward-token" :
                            (let
                                (
                                    (remaining:[string] (ref-U|LST::UC_RemoveItem rt atspair))
                                )
                                (if (= (length remaining) 0) [BAR] remaining)
                            )
                        }
                    )
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateRewardBearingToken (atspair:string id:string)
        (P|UEV_IMC)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (with-read DPTF|PropertiesTable id
                {"reward-bearing-token" := rbt}
                (if (= (at 0 rbt) BAR)
                    (update DPTF|PropertiesTable id
                        {"reward-bearing-token" : [atspair]}
                    )
                    (update DPTF|PropertiesTable id
                        {"reward-bearing-token" : (ref-U|LST::UC_AppL rbt atspair)}
                    )
                )
            )
        )
    )
    ;;
    ;;Protection: Class 2 — SECURE
    (defun XI_SyncEliteIdSet (id:string)
        @doc "Refresh the Elite-Auryn-class id cache IF <id> is the Elite-Auryn native id. \
            \ \
            \ CALLED FROM ALL SIX COUNTERPART-LINK WRITERS, which is the only place the set can \
            \ change: a counterpart id enters the class exactly when its link is created, links \
            \ are create-only, and creation is admin-gated. So this is the complete set of write \
            \ paths -- not a sample of them, which is what makes the cache safe to read. \
            \ \
            \ IT GUARDS ON THE ID RATHER THAN BEING CALLED CONDITIONALLY, deliberately. A caller \
            \ that has to remember `(if (= dptf ea) (XI_SyncEliteIdSet dptf) true)` is a caller \
            \ that can forget, and the forgetting is INVISIBLE -- the cache simply stays one \
            \ counterpart short and every guard waves that counterpart through. One read here \
            \ costs nothing on the five-in-a-lifetime path it sits on. \
            \ \
            \ BLESSING IS WHY THIS EXISTS AT ALL: on 2026-12-25 two of the three hand-written \
            \ counterpart lists omitted it, and the only thing hiding the consequence was that \
            \ the blessed Elite counterpart had never been created."
        ;;`SECURE` AND NOT `P|UEV_IMC`, and the distinction cost a load failure to learn. The
        ;;`;;Protection: Class 4 - IMC (P|UEV_IMC, which composes SECURE)` note on the three
        ;;`XE_Update*` callers describes the protection TAXONOMY, not a runtime grant: `P|UEV_IMC`
        ;;is a validator DEFUN, so it enforces who may call and grants nothing. Every one of the
        ;;six callers therefore wraps this in `(with-capability (SECURE) ...)` -- including the
        ;;three `XI_` ones that already hold it, so the six sites read identically and none of
        ;;them looks like the exception.
        (require-capability (SECURE))
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (if (= id (ref-DALOS::UR_EliteAurynID))
                ;;`P|DPTF|CALLER` must be IN SCOPE, not merely registered. DALOS's `P|UEV_IMC`
                ;;checks that one of its registered IMP guards is SATISFIABLE, and DPTF's guard is
                ;;`(create-capability-guard (P|DPTF|CALLER))` -- so the registration made by
                ;;`P|A_Define` is necessary and not sufficient. Same shape as
                ;;`XI_ToggleFreezeAccount`, which reaches `DALOS::XE_UpdateFreeze` through a
                ;;capability that composes this one.
                (with-capability (P|DPTF|CALLER)
                    (ref-DALOS::XE_SetEliteIdSet (URC_RecomputeEliteIdSet))
                )
                "not the Elite-Auryn id -- the class cache is unaffected"
            )
        )
    )
    ;;
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateVesting (dptf:string dpof:string)
        (P|UEV_IMC)
        (update DPTF|PropertiesTable dptf
            {"vesting-link" : dpof}
        )
        (with-capability (SECURE) (XI_SyncEliteIdSet dptf))
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateSleeping (dptf:string dpof:string)
        (P|UEV_IMC)
        (update DPTF|PropertiesTable dptf
            {"sleeping-link" : dpof}
        )
        (with-capability (SECURE) (XI_SyncEliteIdSet dptf))
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateHibernation (dptf:string dpof:string)
        (P|UEV_IMC)
        (update DPTF|PropertiesTable dptf
            {"hibernation-link" : dpof}
        )
        (with-capability (SECURE) (XI_SyncEliteIdSet dptf))
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateFrozen (core-dptf:string frozen-dptf:string)
        (require-capability (SECURE))
        (update DPTF|PropertiesTable core-dptf
            {"frozen-link" : frozen-dptf}
        )
        (with-capability (SECURE) (XI_SyncEliteIdSet core-dptf))
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateBlessing (core-dptf:string blessed-dptf:string)
        (require-capability (SECURE))
        (update DPTF|PropertiesTable core-dptf
            {"blessing-link" : blessed-dptf}
        )
        (with-capability (SECURE) (XI_SyncEliteIdSet core-dptf))
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateReserved (core-dptf:string reserved-dptf:string)
        (require-capability (SECURE))
        (update DPTF|PropertiesTable core-dptf
            {"reservation-link" : reserved-dptf}
        )
        (with-capability (SECURE) (XI_SyncEliteIdSet core-dptf))
    )
    ;;Protection: Class 3 — Custom: DPTF|S>TOGGLE_RESERVATION
    (defun XI_ToggleReservation (id:string toggle:bool)
        (require-capability (DPTF|S>TOGGLE_RESERVATION id toggle))
        (update DPTF|PropertiesTable id
            { "reservation" : toggle}
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPTF|C>UPDATE-SPECIAL
    (defun XE_UpdateSpecialTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (main-dptf:string secondary-dptf:string fr-tag:integer)
        (P|UEV_IMC)
        (with-capability (DPTF|C>UPDATE-SPECIAL main-dptf secondary-dptf fr-tag)
            (cond
                ((= fr-tag 1)
                    (do
                        (XI_UpdateFrozen main-dptf secondary-dptf)
                        (XI_UpdateFrozen secondary-dptf main-dptf)
                    )
                )
                ((= fr-tag 2)
                    (do
                        (XI_UpdateReserved main-dptf secondary-dptf)
                        (XI_UpdateReserved secondary-dptf main-dptf)
                    )
                )
                ((= fr-tag 3)
                    (do
                        (XI_UpdateBlessing main-dptf secondary-dptf)
                        (XI_UpdateBlessing secondary-dptf main-dptf)
                    )
                )
                true
            )
            (URCi_UpdateSpecialTrueFungible main-dptf)
        )
    )
    ;;2]DPTF|RoleTable
    ;;Protection: Class 2 — SECURE
    (defun XI_WriteRoles (id:string verum-roles:object{DPTF|RoleSchema})
        (require-capability (SECURE))
        (write DPTF|RoleTable id verum-roles)
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateVerum1 (id:string new-verum1:[string])
        (require-capability (SECURE))  
        (update DPTF|RoleTable id
            {"a-frozen" : new-verum1}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateVerum2 (id:string new-verum2:[string])
        (require-capability (SECURE))  
        (update DPTF|RoleTable id
            {"r-burn" : new-verum2}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateVerum3 (id:string new-verum3:[string])
        (require-capability (SECURE))  
        (update DPTF|RoleTable id
            {"r-mint" : new-verum3}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateVerum4 (id:string new-verum4:[string])
        (require-capability (SECURE))  
        (update DPTF|RoleTable id
            {"r-fee-exemption" : new-verum4}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateVerum5 (id:string new-verum5:[string])
        (require-capability (SECURE))  
        (update DPTF|RoleTable id
            {"r-transfer" : new-verum5}
        )
    )
    ;;3]DPTF|BalanceTable
    ;;Protection: Class 3 — Custom: DPTF|C>X_FREEZE
    (defun XI_ToggleFreezeAccount (id:string account:string toggle:bool)
        @doc "Toggle Verum 1"
        (require-capability (DPTF|C>X_FREEZE id account toggle))
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (if (URC_IzCoreDPTF id)
                (ref-DALOS::XE_UpdateFreeze account (= id (ref-DALOS::UR_OuroborosID)) toggle)
                (update DPTF|BalanceTable (UC_IdAccount id account)
                    { "frozen" : toggle}
                )
            )
        )
    )
    ;;Protection: Class 3 — Custom: DPTF|C>X_TOGGLE-BURN-ROLE
    (defun XI_ToggleBurnRole (id:string account:string toggle:bool)
        @doc "Toggle Verum 2"
        (require-capability (DPTF|C>X_TOGGLE-BURN-ROLE id account toggle))
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (if (URC_IzCoreDPTF id)
                (ref-DALOS::XE_UpdateBurnRole account (= id (ref-DALOS::UR_OuroborosID)) toggle)
                (update DPTF|BalanceTable (UC_IdAccount id account)
                    {"role-burn" : toggle}
                )
            )
        )
    )
    ;;Protection: Class 3 — Custom: DPTF|C>X_TOGGLE-MINT-ROLE
    (defun XI_ToggleMintRole (id:string account:string toggle:bool)
        @doc "Toggle Verum 3"
        (require-capability (DPTF|C>X_TOGGLE-MINT-ROLE id account toggle))
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (if (URC_IzCoreDPTF id)
                (ref-DALOS::XE_UpdateMintRole account (= id (ref-DALOS::UR_OuroborosID)) toggle)
                (update DPTF|BalanceTable (UC_IdAccount id account)
                    {"role-mint" : toggle}
                )
            )
        )
    )
    ;;Protection: Class 3 — Custom: DPTF|C>X_TOGGLE-FEE-EXEMPTION-ROLE
    (defun XI_ToggleFeeExemptionRole (id:string account:string toggle:bool)
        @doc "Toggle Verum 4"
        (require-capability (DPTF|C>X_TOGGLE-FEE-EXEMPTION-ROLE id account toggle))
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (if (URC_IzCoreDPTF id)
                (ref-DALOS::XE_UpdateFeeExemptionRole account (= id (ref-DALOS::UR_OuroborosID)) toggle)
                (update DPTF|BalanceTable (UC_IdAccount id account)
                    {"role-fee-exemption" : toggle}
                )
            )
        )
    )
    ;;Protection: Class 3 — Custom: DPTF|C>X_TOGGLE-TRANSFER-ROLE
    (defun XI_ToggleTransferRole (id:string account:string toggle:bool)
        @doc "Toggle Verum 5"                
        (require-capability (DPTF|C>X_TOGGLE-TRANSFER-ROLE id account toggle))
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (if (URC_IzCoreDPTF id)
                (ref-DALOS::XE_UpdateTransferRole account (= id (ref-DALOS::UR_OuroborosID)) toggle)
                (update DPTF|BalanceTable (UC_IdAccount id account)
                    {"role-transfer" : toggle}
                )
            )
        )
    )
    ;;
    ;;
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPTF|C>DEBIT
    (defun XB_DebitTrueFungible (id:string account:string amount:decimal dispo-data:object{UtilityDptfV2.DispoData} wipe-mode:bool)
        @doc "Debit DPTF <id> on <account> with <amount> \
            \ Ouronet Account <account> must exist \
            \ Assumes DPTF Account with key <(UC_IdAccount id account)> exists\
            \ Only Performs Debitation, does not update supply"
        (P|UEV_IMC)
        (with-capability (DPTF|C>DEBIT account id amount dispo-data wipe-mode)
            (let
                (
                    (current-supply:decimal (UR_AccountSupply id account))
                )
                (XI_UpdateBalance id account (- current-supply amount))
            )
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPTF|C>CREDIT
    (defun XB_CreditTrueFungible (id:string account:string amount:decimal)
        @doc "Debit DPTF <id> on <account> with <amount> \
            \ Ouronet Account <account> must exist \
            \ DPTF Account with key <(UC_IdAccount id account)> may exist or not\
            \ Only Performs Creditation, does not update supply"
        (P|UEV_IMC)
        (with-capability (DPTF|C>CREDIT account id amount)
            (XB_DeployAccountWNE account id)
            (let
                (
                    (current-supply:decimal (UR_AccountSupply id account))
                )
                (XI_UpdateBalance id account (+ current-supply amount))
            )
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateBalance (id:string account:string new-balance:decimal)
        (require-capability (SECURE))
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
        ;;=== THE ELITE-AURYN CHOKE POINT ============================================
        ;;OWNER RULE, 2026-12-25: *"If an operation modifies the amount of total elite auryn on an
        ;;account or on multiple accounts, it must trigger elite account update and with it the
        ;;update of scores."*
        ;;
        ;;WHY HERE AND NOWHERE ELSE. This function and `DPOF::XI_UpdateAccountSupply` are the ONLY
        ;;per-account balance writers in the system -- measured, not assumed: this one has exactly
        ;;two callers (`XB_DebitTrueFungible`, `XB_CreditTrueFungible`) and that one exactly four,
        ;;all internal to their own modules. So an operation that changes an account's Elite-Auryn
        ;;total without passing through here would have to change it without writing a balance,
        ;;which means it did not change it. The 34 guards ENUMERATE the doors; this ENCLOSES them.
        ;;
        ;;IT IS WHY THE EXEMPTIONS ARE SAFE. `DEMIPAD|C_Deposit` reaches `TFT::C_Transfer` directly
        ;;and bypasses the guarded TS01-C1 door entirely; `ATS|A_KickStart` and the frozen-liquidity
        ;;doors are exempt by owner ruling rather than by proof. All of them write a balance, so
        ;;all of them land here. Discipline becomes correctness.
        ;;
        ;;THE DELTA IS COMPUTED, NOT PASSED. Both choke points take an ABSOLUTE new balance, so the
        ;;old one is read first -- which also fixes the order for free: the adjust must happen
        ;;BEFORE the write, or the "old" balance is the new one and every delta is zero.
        ;;
        ;;ONE READ ON THE COMMON PATH. `URC_IzEliteAurynClass` is a single read of a cached id set
        ;;plus a `contains`; computed from the counterpart registry it would be SEVEN reads, on
        ;;every balance write of every token in the system. That is why the cache exists.
        ;;
        ;;WHAT IT CANNOT DO. The score resettle lives on TS02-C4, in Stage 2, and Stage 1 calling
        ;;Stage 2 is the forbidden direction. This owns the TIER; the `ELITE|` twins own the
        ;;SCORES. Neither replaces the other.
        ;;============================================================================
            (if (ref-DALOS::URC_IzEliteAurynClass id)
                (with-capability (P|DPTF|CALLER)
                    (ref-DALOS::XE_AdjustEliteTotal account
                        (- new-balance (UR_AccountSupply id account)))
                )
                true
            )
            (if (URC_IzCoreDPTF id)
                ;;Updates for Core Tokens
                (with-capability (P|DPTF|CALLER)
                    (ref-DALOS::XB_UpdateBalance account (= id (ref-DALOS::UR_OuroborosID)) new-balance)
                )
                ;;Updates for Non Core Tokens
                (WW_UpdateBalance id account new-balance)
            )
        )
    )
    ;;{5.7}  User [A/C]
    ;;
    (defun A_RefreshEliteIdSet (patron:string executor:string)
        @doc "ADMIN op. Recompute the Elite-Auryn-class id cache from the counterpart registry. \
            \ Executor: ENFORCED DIRECTLY below, for ATTRIBUTION -- the GOV gate decides whether, \
            \ <executor> records who. (patron/executor canon 2.2.) \
            \ \
            \ THREE JOBS, AND ONLY THE FIRST IS ROUTINE. \
            \ \
            \ 1] IT SEEDS THE CACHE. The table starts empty and `DALOS::UR_EliteIdSet` answers `[]` for \
            \    an absent row -- which every guard reads as \"no token is Elite-class\". So this \
            \    MUST be called in the same transaction that creates the table, never in a later \
            \    one: an empty cache does not degrade, it LIES, and the window in which it lies is \
            \    a window in which every Elite movement is waved through. \
            \ \
            \ 2] IT IS THE FALLBACK. `XI_SyncEliteIdSet` fires from all six link writers, which is \
            \    the complete set of paths that can change the class -- but a cache whose only \
            \    repair is a redeploy is a cache nobody can fix. \
            \ \
            \ 3] IT IS THE RECONCILIATION'S OTHER HALF. `_elitedrift.py` compares the cache to the \
            \    registry off chain; this is what acts on a disagreement."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (with-capability (GOV|REFRESH_ELITE-ID-SET)
                (with-capability (P|DPTF|CALLER)
                    (ref-DALOS::XE_SetEliteIdSet (URC_RecomputeEliteIdSet))
                )
            )
        )
    )
    (defun A_UpdateTreasury (patron:string executor:string type:integer tdp:decimal tds:decimal)
        @doc "ADMIN op. Executor: ENFORCED DIRECTLY below -- and it is enforced for \
            \ ATTRIBUTION, not for authority: the GOV|*_ADMIN gate inside the capability decides \
            \ WHETHER this may happen, while <executor> records WHO made it happen. Before the \
            \ 2026-09-21 attribution ruling this parameter was present and never checked, which \
            \ is strictly worse than absent -- the caller could name any account and the event \
            \ would implicate it. (patron/executor canon 2.2.)"
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (with-capability (GOV|SET_TREASURY-DISPO type tdp tds)
                (ref-DALOS::XE_UpdateTreasury type tdp tds)
            )
        )
    )
    (defun A_WipeTreasuryDebt (patron:string executor:string)
        @doc "ADMIN op. Executor: ENFORCED DIRECTLY below -- and it is enforced for \
            \ ATTRIBUTION, not for authority: the GOV|*_ADMIN gate inside the capability decides \
            \ WHETHER this may happen, while <executor> records WHO made it happen. Before the \
            \ 2026-09-21 attribution ruling this parameter was present and never checked, which \
            \ is strictly worse than absent -- the caller could name any account and the event \
            \ would implicate it. (patron/executor canon 2.2.)"
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (treasury:string (at 0 (ref-DALOS::UR_DemiurgoiID)))
                (treasury-supply:decimal (UR_AccountSupply ouro treasury))
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (with-capability (GOV|WIPE_ALL-TREASURY-DEBT)
                (C_Mint patron treasury ouro (abs treasury-supply) false)
                (ref-DALOS::XE_UpdateTreasury 0 0.0 0.0)
            )
        )
    )
    (defun A_WipeTreasuryDebtPartial (patron:string executor:string debt-to-be-wiped:decimal)
        @doc "ADMIN op. Executor: ENFORCED DIRECTLY below -- and it is enforced for \
            \ ATTRIBUTION, not for authority: the GOV|*_ADMIN gate inside the capability decides \
            \ WHETHER this may happen, while <executor> records WHO made it happen. Before the \
            \ 2026-09-21 attribution ruling this parameter was present and never checked, which \
            \ is strictly worse than absent -- the caller could name any account and the event \
            \ would implicate it. (patron/executor canon 2.2.)"
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (treasury:string (at 0 (ref-DALOS::UR_DemiurgoiID)))
                (treasury-supply:decimal (UR_AccountSupply ouro treasury))
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (with-capability (GOV|WIPE_PARTIAL-TREASURY-DEBT debt-to-be-wiped)
                (C_Mint patron treasury ouro debt-to-be-wiped false)
            )
        )
    )
    (defun AU_TrueFungibleAccounts (keyz:[string])
        @doc "Get <keyz> with <(UR_KEYS)>, or update one a time"
        (with-capability (AHU)
            (map (AU_TrueFungibleAccount) keyz)
        )
    )
    (defun AU_TrueFungibleAccount (ky:string)
        (require-capability (SECURE))
        (let
            (
                (input-obj:object (read DPTF|BalanceTable ky))
                (has-exist:bool (contains "exist" input-obj))
                (v1:object
                    (+
                        {"id" : (drop -163 ky)}
                        (remove "id" input-obj)
                    )
                )
                (v2:object
                    (+
                        {"account" : (take -162 ky)}
                        (remove "account" v1)
                    )
                )
                (v3:object
                    (if has-exist
                        (remove "exist" v2)
                        v2
                    )
                )
            )
            (write DPTF|BalanceTable ky v3)
        )
    )
    (defun AU_TrueFungibles (ids:[string])
        @doc "Get <ids> with <(UR_P-KEYS)>, or update one a time"
        (with-capability (AHU)
            (map (AU_TrueFungible) ids)
        )
    )
    (defun AU_TrueFungible (id:string)
        (require-capability (SECURE))
        (update DPTF|PropertiesTable id
            {"id"       : id}
        )
    )
    (defun C_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        (P|UEV_IMC)
        (UEV_ExecutorIsParentKonto executor entity-id)
        (let
            (
                (ref-BRD:module{BrandingV3} BRD)
            )
            (with-capability (DPTF|C>UPDATE-BRD entity-id)
                (ref-BRD::XE_UpdatePendingBranding entity-id logo description website social)
                (URCi_UpdatePendingBranding entity-id)
            )
        )
    )
    (defun C_UpgradeBranding (patron:string executor:string entity-id:string months:integer)
        (P|UEV_IMC)
        (UEV_ExecutorIsParentKonto executor entity-id)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-BRD:module{BrandingV3} BRD)
                (parent:string (URCv_Parent entity-id))
                (parent-owner:string (UR_Konto parent))
            )
            ;;Perform the branding upgrade (side effect); bill the STOA via the URCi (== XE_UpgradeBranding's price)
            (with-capability (DPTF|C>UPGRADE-BRD entity-id)
                (ref-BRD::XE_UpgradeBranding entity-id parent-owner months)
            )
            (ref-IGNIS::XB_CollectStoaWithTrigger patron (URCi_UpgradeBranding months) false)
        )
    )
    ;;
    (defun C_Issue:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string name:[string] ticker:[string] decimals:[integer] can-upgrade:[bool] can-change-owner:[bool] can-add-special-role:[bool] can-freeze:[bool] can-wipe:[bool] can-pause:[bool])
        @doc "Issues one or more DPTF tokens owned by <executor>, charging STOA to <patron>. \
            \ \
            \ Executor: ENFORCED INDIRECTLY -- XB_IssueFree -> DPTF|C>ISSUE -> \
            \ CAP_EnforceAccountOwnership <executor>. Note that the (SECURE) capability wrapping \
            \ the call provides NO protection (SECURE is `true`); the real gate is the one named \
            \ above, inside XB_IssueFree. Without it anyone could mint a token into someone \
            \ else's ownership. (patron/executor canon 2.2, indirect route named.)"
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (l1:integer (length name))
                (tl:[bool] (make-list l1 false))
                (stoa-costs:decimal (URCi_IssueStoa l1))
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (with-capability (SECURE)
                        (XB_IssueFree executor name ticker decimals can-upgrade can-change-owner can-add-special-role can-freeze can-wipe can-pause tl)
                    )
                )
            )
            (ref-IGNIS::XE_CollectStoa patron stoa-costs)
            ico
        )
    )
    (defun C_RotateOwnership:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|S>ROTATE-OWNERSHIP id executee)
            (XI_ChangeOwnership id executee)
            (URCi_RotateOwnership id)
        )
    )
    (defun C_Control:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string cu:bool cco:bool casr:bool cf:bool cw:bool cp:bool)
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|S>CONTROL id)
            (XI_Control id cu cco casr cf cw cp)
            (URCi_Control id)
        )
    )
    (defun C_TogglePause:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string toggle:bool)
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|S>TOGGLE_PAUSE id toggle)
            (XI_TogglePause id toggle)
            (URCi_TogglePause id)
        )
    )
    (defun C_ToggleReservation:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string toggle:bool)
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|S>TOGGLE_RESERVATION id toggle)
            (XI_ToggleReservation id toggle)
            (URCi_ToggleReservation id)
        )
    )
    ;;
    (defun C_ToggleFee:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string toggle:bool)
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|S>TOGGLE_FEE id toggle)
            (XI_ToggleFee id toggle)
            (URCi_ToggleFee id)
        )
    )
    (defun C_SetMinMove:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string min-move-value:decimal)
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|S>SET_MIN-MOVE id min-move-value)
            (XI_SetMinMove id min-move-value)
            (URCi_SetMinMove id)
        )
    )
    (defun C_SetFee:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string fee:decimal)
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|S>SET_FEE id fee)
            (XI_SetFee id fee)
            (URCi_SetFee id)
        )
    )
    (defun C_SetFeeTarget:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string target:string)
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|S>SET_FEE-TARGET id target)
            (XI_SetFeeTarget id target)
            (URCi_SetFeeTarget id)
        )
    )
    (defun C_ToggleFeeLock:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string toggle:bool)
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|C>TOGGLE_FEE-LOCK id toggle)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (toggle-costs:[decimal] (XI_ToggleFeeLock id toggle))
                    (stoa-costs:decimal (at 1 toggle-costs))
                    ;;URCi computed HERE — reads fee-unlocks BEFORE XIv_IncrementFeeUnlocks below mutates it
                    (cumulator:object{IgnisCollectorV4.OutputCumulator} (URCi_ToggleFeeLock id toggle))
                )
                (if (> stoa-costs 0.0)
                    (do
                        (XIv_IncrementFeeUnlocks id)
                        (ref-IGNIS::XE_CollectStoa patron stoa-costs)
                    )
                    true
                )
                cumulator
            )
        )
    )
    ;;
    (defun C_ToggleFreezeAccount:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string toggle:bool)
        @doc "Toggle Verum 1"
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|C>FREEZE id executee toggle)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (verum-one:[string] (UR_Verum1 id))
                    (updated-verum-one:[string] (ref-U|DALOS::UCv_NewRoleList verum-one executee toggle))
                )
                ;;Deploy WNE
                (XB_DeployAccountWNE executee id)
                ;;Update Verum Roles
                (XI_UpdateVerum1 id updated-verum-one)
                ;;Update Account Roles
                (XI_ToggleFreezeAccount id executee toggle)
                ;;Output
                (URCi_ToggleFreezeAccount id)
            )
        )
    )
    (defun C_ToggleBurnRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string toggle:bool)
        @doc "Toggle Verum 2"
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|C>TOGGLE-BURN-ROLE id executee toggle)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (verum-two:[string] (UR_Verum2 id))
                    (updated-verum-two:[string] (ref-U|DALOS::UCv_NewRoleList verum-two executee toggle))
                )
                ;;Deploy WNE
                (XB_DeployAccountWNE executee id)
                ;;Update Verum Roles
                (XI_UpdateVerum2 id updated-verum-two)
                ;;Update Account Roles
                (XI_ToggleBurnRole id executee toggle)
                ;;Output
                (URCi_ToggleBurnRole id)
            )
        )
    )
    (defun C_ToggleMintRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string toggle:bool)
        @doc "Toggle Verum 3"
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|C>TOGGLE-MINT-ROLE id executee toggle)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (verum-three:[string] (UR_Verum3 id))
                    (updated-verum-three:[string] (ref-U|DALOS::UCv_NewRoleList verum-three executee toggle))
                )
                ;;Deploy WNE
                (XB_DeployAccountWNE executee id)
                ;;Update Verum Roles
                (XI_UpdateVerum3 id updated-verum-three)
                ;;Update Account Roles
                (XI_ToggleMintRole id executee toggle)
                ;;Output
                (URCi_ToggleMintRole id)
            )
        )
    )
    ;;Toggle Verum 4
    (defun C_ToggleFeeExemptionRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string toggle:bool)
        @doc "Toggle Verum 4"
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|C>TOGGLE-FEE-EXEMPTION-ROLE id executee toggle)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (verum-four:[string] (UR_Verum4 id))
                    (updated-verum-four:[string] (ref-U|DALOS::UCv_NewRoleList verum-four executee toggle))
                )
                ;;Deploy WNE
                (XB_DeployAccountWNE executee id)
                ;;Update Verum Roles
                (XI_UpdateVerum4 id updated-verum-four)
                ;;Update Account Roles
                (XI_ToggleFeeExemptionRole id executee toggle)
                ;;Output
                (URCi_ToggleFeeExemptionRole id)
            )
        )
    )
    ;;Toggle Verum 5
    (defun C_ToggleTransferRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string toggle:bool)
        @doc "Toggle Verum 5"
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (with-capability (DPTF|C>TOGGLE_TRANSFER-ROLE id executee toggle)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (verum-five:[string] (UR_Verum5 id))
                    (updated-verum-five:[string] (ref-U|DALOS::UCv_NewRoleList verum-five executee toggle))
                )
                ;;Deploy WNE
                (XB_DeployAccountWNE executee id)
                ;;Update Verum Roles
                (XI_UpdateVerum5 id updated-verum-five)
                ;;Update Account Roles
                (XI_ToggleTransferRole id executee toggle)
                ;;Output
                (URCi_ToggleTransferRole id)
            )
        )
    )
    ;;
    (defun C_Burn:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-U|DPTF:module{UtilityDptfV2} U|DPTF)
            )
            (with-capability (DPTF|C>BURN id executor amount)
                (XB_DebitTrueFungible id executor amount (ref-U|DPTF::UDC_EmptyDispo) false)
                (XBv_UpdateSupply id amount false)
                (URCi_Burn id executor)
            )
        )
    )
    (defun C_Mint:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string amount:decimal origin:bool)
        (P|UEV_IMC)
        (with-capability (DPTF|C>MINT id executor amount origin)
            (XB_CreditTrueFungible id executor amount)
            (XBv_UpdateSupply id amount true)
            (if origin
                (update DPTF|PropertiesTable id
                    {"origin-mint"          : false
                    ,"origin-mint-amount"   : amount}
                )
                true
            )
            (URCi_Mint id executor origin)
        )
    )
    ;;
    (defun C_WipeSlim:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string amount-to-be-wiped:decimal)
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (let
            (
                (ref-U|DPTF:module{UtilityDptfV2} U|DPTF)
            )
            (with-capability (DPTF|C>WIPE-SLIM id executee amount-to-be-wiped)
                (XB_DebitTrueFungible id executee amount-to-be-wiped (ref-U|DPTF::UDC_EmptyDispo) true)
                (XBv_UpdateSupply id amount-to-be-wiped false)
                (URCi_WipeSlim id)
            )
        )
    )
    (defun C_Wipe:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIsKonto executor id)
        (let
            (
                (ref-U|DPTF:module{UtilityDptfV2} U|DPTF)
                (amount-to-be-wiped:decimal (UR_AccountSupply id executee))
            )
            (with-capability (DPTF|C>WIPE id executee)
                (XB_DebitTrueFungible id executee amount-to-be-wiped (ref-U|DPTF::UDC_EmptyDispo) true)
                (XBv_UpdateSupply id amount-to-be-wiped false)
                (URCi_Wipe id)
            )
        )
    )

)

(create-table P|T)
(create-table P|MT)
(create-table DPTF|PropertiesTable)
(create-table DPTF|BalanceTable)
(create-table DPTF|RoleTable)