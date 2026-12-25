;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_02/0_Interfaces/02_Core.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface BrandingUsageTertiaryV4
    @doc "Exposes Branding Functions for Semi-Fungibles (S) and Non-Fungibles (N)"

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
    (defun C_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string entity-id:string son:bool logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun C_UpgradeBranding (patron:string executor:string entity-id:string son:bool months:integer))

)

;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface DpdcV4
    @doc "Exposes Collectables Functions"

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables  ⟨cannot exist in an interface⟩
    ;;{G4}  capabilities
    ;;{G5}  functions
    (defun GOV|DPDC|SC_NAME ())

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
    ;; [UDC]
    ;;
    (defun UDC_Control:object{DpdcUdcV2.DPDC|Properties} (id:string son:bool cu:bool cco:bool ccc:bool casr:bool ctncr:bool cf:bool cw:bool cp:bool))
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;  [UR]
    ;;
    ;;  [1]
    (defun UR_Properties:object{DpdcUdcV2.DPDC|Properties} (id:string son:bool))
    (defun UR_OwnerKonto:string (id:string son:bool))
    (defun UR_CreatorKonto:string (id:string son:bool))
    (defun UR_Name:string (id:string son:bool))
    (defun UR_Ticker:string (id:string son:bool))
    (defun UR_CanUpgrade:bool (id:string son:bool))
    (defun UR_CanChangeOwner:bool (id:string son:bool))
    (defun UR_CanChangeCreator:bool (id:string son:bool))
    (defun UR_CanAddSpecialRole:bool (id:string son:bool))
    (defun UR_CanTransferNftCreateRole:bool (id:string son:bool))
    (defun UR_CanFreeze:bool (id:string son:bool))
    (defun UR_CanWipe:bool (id:string son:bool))
    (defun UR_CanPause:bool (id:string son:bool))
    (defun UR_IsPaused:bool (id:string son:bool))
    (defun UR_NoncesUsed:integer (id:string son:bool))
    (defun UR_SetClassesUsed:integer (id:string son:bool))
    ;;  [2]
    (defun UR_NonceElement:object{DpdcUdcV2.DPDC|NonceElement} (id:string son:bool nonce:integer))
    (defun UR_NonceClass:integer (id:string son:bool nonce:integer))
    (defun UR_NonceValue:integer (id:string son:bool nonce:integer))
    (defun UR_NonceSupply:integer (id:string son:bool nonce:integer))
    (defun UR_NonceHolder:string (id:string son:bool nonce:integer))
    (defun UR_NativeNonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool nonce:integer))
    (defun UR_SplitNonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool nonce:integer))
    (defun UR_NonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool nonce:integer))
    ;;  [2.1]
    (defun UR_N|Royalty:decimal (n:object{DpdcUdcV2.DPDC|NonceData}))
    (defun UR_N|IgnisRoyalty:decimal (n:object{DpdcUdcV2.DPDC|NonceData}))
    (defun UR_N|Name:string (n:object{DpdcUdcV2.DPDC|NonceData}))
    (defun UR_N|Description:string (n:object{DpdcUdcV2.DPDC|NonceData}))
    (defun UR_N|MetaData:object{DpdcUdcV2.NonceMetaData} (n:object{DpdcUdcV2.DPDC|NonceData}))
    (defun UR_N|AssetType:object{DpdcUdcV2.URI|Type} (n:object{DpdcUdcV2.DPDC|NonceData}))
    (defun UR_N|Primary:object{DpdcUdcV2.URI|Data} (n:object{DpdcUdcV2.DPDC|NonceData}))
    (defun UR_N|Secondary:object{DpdcUdcV2.URI|Data} (n:object{DpdcUdcV2.DPDC|NonceData}))
    (defun UR_N|Tertiary:object{DpdcUdcV2.URI|Data} (n:object{DpdcUdcV2.DPDC|NonceData}))
    ;;  [2.1.1]
    (defun UR_N|RawScore:decimal (n:object{DpdcUdcV2.DPDC|NonceData}))
    (defun UR_N|Composition:[integer] (n:object{DpdcUdcV2.DPDC|NonceData}))
    (defun UR_N|RawMetaData:object (n:object{DpdcUdcV2.DPDC|NonceData}))
    ;;  [3]
    (defun UR_VerumRoles:object{DpdcUdcV2.DPDC|VerumRoles} (id:string son:bool))
    (defun UR_Verum1:[string] (id:string son:bool))
    (defun UR_Verum2:[string] (id:string son:bool))
    (defun UR_Verum3:[string] (id:string son:bool))
    (defun UR_Verum4:[string] (id:string son:bool))
    (defun UR_Verum5:string (id:string son:bool))
    (defun UR_Verum6:string (id:string son:bool))
    (defun UR_Verum7:[string] (id:string son:bool))
    (defun UR_Verum8:[string] (id:string son:bool))
    (defun UR_Verum9:[string] (id:string son:bool))
    (defun UR_Verum10:string (id:string son:bool))
    (defun UR_Verum11:[string] (id:string son:bool))
    (defun URv_GetVerumChain:[string] (id:string son:bool rp:integer))
    ;;  [4]
    (defun UR_IzAccount:bool (account:string id:string son:bool))
    (defun UR_CA|R:object{DpdcUdcV2.AccountRoles} (id:string son:bool account:string))
    (defun UR_CA|R-AddQuantity:bool (id:string account:string))
    (defun UR_CA|R-Frozen:bool (id:string son:bool account:string))
    (defun UR_CA|R-Exemption:bool (id:string son:bool account:string))
    (defun UR_CA|R-Burn:bool (id:string son:bool account:string))
    (defun UR_CA|R-Create:bool (id:string son:bool account:string))
    (defun UR_CA|R-Recreate:bool (id:string son:bool account:string))
    (defun UR_CA|R-Update:bool (id:string son:bool account:string))
    (defun UR_CA|R-ModifyCreator:bool (id:string son:bool account:string))
    (defun UR_CA|R-ModifyRoyalties:bool (id:string son:bool account:string))
    (defun UR_CA|R-SetUri:bool (id:string son:bool account:string))
    (defun UR_CA|R-Transfer:bool (id:string son:bool account:string))
    ;;  [5]
    (defun UR_AccountSupply:object{DpdcUdcV2.DPDC|AccountSupply} (account:string id:string son:bool nonce:integer))
    (defun UR_AccountNonceSupply:integer (account:string id:string son:bool nonce:integer))
    (defun UR_AccountNoncesSupplies:[integer] (account:string id:string son:bool nonces:[integer]))
    ;;
    (defun URH_HeldCollectables:[string] (account:string son:bool))
    (defun URH_ExistingCollectables:[string] (dpdc:string son:bool))
    (defun URH_OwnedCollectables:[string] (account:string son:bool))
    (defun URH_AccountNonces:[integer] (account:string id:string son:bool))
    (defun URH_AccountNoncesWithSupplies:[object] (account:string id:string son:bool))
    ;;
    ;;  [URCi]  Branding cost readers — single source for exec billing + INFO preview
    (defun URCi_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator} (entity-id:string son:bool))
    (defun URCi_UpgradeBranding:decimal (months:integer))
    ;;{5.4}  Validate [UEV/CAP]
    ;;
    ;;  [UEV]
    ;;
    (defun UEV_id (id:string son:bool))
    (defun UEV_NonceMapper (id:string son:bool nonces:[integer]))
    (defun UEV_Nonce (id:string son:bool nonce:integer))
        ;;
    (defun UEV_CanUpgradeON (id:string son:bool))
    (defun UEV_CanPauseON (id:string son:bool))
    (defun UEV_CanAddSpecialRoleON (id:string son:bool))
    (defun UEV_ToggleSpecialRole (id:string son:bool toggle:bool))
    (defun UEV_CanFreezeON (id:string son:bool))
    (defun UEV_CanWipeON (id:string son:bool))
    (defun UEV_PauseState (id:string son:bool state:bool))
    (defun UEV_AccountAddQuantityState (id:string account:string state:bool))
    (defun UEV_AccountFreezeState (id:string son:bool account:string state:bool))
    (defun UEV_AccountExemptionState (id:string son:bool account:string state:bool))
    (defun UEV_AccountBurnState (id:string son:bool account:string state:bool))
    (defun UEV_AccountUpdateState (id:string son:bool account:string state:bool))
    (defun UEV_AccountModifyCreatorState (id:string son:bool account:string state:bool))
    (defun UEV_AccountModifyRoyaltiesState (id:string son:bool account:string state:bool))
    (defun UEV_AccountTransferState (id:string son:bool account:string state:bool))
    (defun UEV_AccountCreateState (id:string son:bool account:string state:bool))
    (defun UEV_AccountRecreateState (id:string son:bool account:string state:bool))
    (defun UEV_AccountSetUriState (id:string son:bool account:string state:bool))
    (defun UEV_Royalty (royalty:decimal))
    (defun UEV_IgnisRoyalty (royalty:decimal))
    (defun UEV_Name (name:string))
    (defun UEV_Description (description:string))
    (defun UEV_MetaDataBag (meta-data:object))
    (defun UEV_AssetType (asset-type:object{DpdcUdcV2.URI|Type}))
    (defun UEV_UriData (u:object{DpdcUdcV2.URI|Data}))
    (defun UEV_NftNonceExistance (id:string nonce:integer existance:bool))
    (defun UEV_NonceQuantityInclusion (account:string id:string son:bool nonce:integer amount:integer))
    (defun UEV_NonceQuantityInclusionMapper (account:string id:string son:bool nonces:[integer] amounts:[integer]))
    ;;
    ;;  [CAP]
    ;;
    (defun UEV_ExecutorIsOwnerKonto (executor:string entity-id:string son:bool))
    (defun CAP_Owner (id:string son:bool))
    (defun CAP_Creator (id:string son:bool))
    (defun CAP_OwnerOrCreator (id:string son:bool))
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;
    ;;  [X]
    ;;
    ;; [<AccountsTable> Writings] [0]
    ;;
    (defun XBv_DeployAccountSFT
        (
            account:string id:string
            input-rnaq:bool f:bool re:bool rnb:bool rnc:bool rnr:bool
            rnu:bool rmc:bool rmr:bool rsnu:bool rt:bool
        )
    )
    (defun XBv_DeployAccountNFT 
        (
            account:string id:string
            f:bool re:bool rnb:bool rnc:bool rnr:bool
            rnu:bool rmc:bool rmr:bool rsnu:bool rt:bool
        )
    )
    (defun XE_DeployAccountWNE (account:string id:string son:bool))
    (defun XE_U|Rnaq (id:string account:string toggle))
    (defun XI_U|AccountRoles (id:string son:bool account:string new-roles:object{DpdcUdcV2.AccountRoles}))
    ;;
    ;; [<PropertiesTable> Writings] [1]
    ;;
    (defun XE_I|Collection (id:string son:bool idp:object{DpdcUdcV2.DPDC|Properties}))
    (defun XE_U|Specs (id:string son:bool specs:object{DpdcUdcV2.DPDC|Properties}))
    (defun XE_U|IsPaused (id:string son:bool toggle:bool))
    (defun XE_U|NoncesUsed (id:string son:bool new-nv:integer))
    (defun XE_U|SetClassesUsed (id:string son:bool new-nsc:integer))
    ;;
    ;; [<NoncesTable> Writings] [2]
    ;;
    (defun XE_I|CollectionElement (id:string son:bool nonce-value:integer ned:object{DpdcUdcV2.DPDC|NonceElement}))
    (defun XE_U|NonceSupply (id:string nonce-value:integer new-supply:integer))
    (defun XE_U|NonceHolder (id:string nonce-value:integer new-holder-account:string))
    (defun XE_U|NonceOrSplitData (id:string son:bool nonce-value:integer nos:bool nd:object{DpdcUdcV2.DPDC|NonceData}))
    ;;
    ;; [<VerumRolesTable> Writings] [3]
    ;;
    (defun XE_I|VerumRoles (id:string son:bool verum-chain:object{DpdcUdcV2.DPDC|VerumRoles}))
    ;;
    ;;  [Indirect Writings]
    ;;
    (defun XE_U|Frozen (id:string son:bool account:string toggle:bool))
    (defun XE_U|Exemption (id:string son:bool account:string toggle:bool))
    (defun XE_U|Burn (id:string son:bool account:string toggle:bool))
    (defun XE_U|Create (id:string son:bool account:string toggle:bool))
    (defun XE_U|Recreate (id:string son:bool account:string toggle:bool))
    (defun XE_U|Update (id:string son:bool account:string toggle:bool))
    (defun XE_U|ModifyCreator (id:string son:bool account:string toggle:bool))
    (defun XE_U|ModifyRoyalties (id:string son:bool account:string toggle:bool))
    (defun XE_U|SetNewUri (id:string son:bool account:string toggle:bool))
    (defun XE_U|Transfer (id:string son:bool account:string toggle:bool))
    (defun XE_U|VerumRoles (id:string son:bool rp:integer aor:bool account:string))
    ;;
    ;; [<AccountSuppliesTable> Writings] [4]
    ;;
    (defun XE_W|Supply (account:string id:string son:bool nonce-value:integer amount:integer))
    ;;{5.7}  User [A/C]


    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun UC_ParseSignedInteger:integer (value:string))
    (defun URH_AS-Keys:[string] (son:bool))

    (defun URH_DpsfPropertiesCount:integer ())
    (defun URH_DpsfNoncesCount:integer ())
    (defun URH_DpnfPropertiesCount:integer ())
    (defun URH_DpnfNoncesCount:integer ())
)
;;
(module DPDC GOV
    @doc "DPDC is the central collectables (NFT/SFT) state module, implementing DpdcV2, \
        \ BrandingUsageTertiaryV2 and OuronetPolicyV2. It owns all the domain tables — \
        \ separate DPSF (SFT) and DPNF (NFT) tables for Properties, Nonces, VerumRoles, \
        \ per-account Roles and AccountSupplies — and is the sole home of the UR_/URH_ \
        \ readers, UEV_ validators, CAP_Owner/Creator gates, and the XE_/XI_/XB_ write \
        \ primitives every other DPDC module routes persistence through. It also handles \
        \ collection branding and exposes the DPDC smart-account governor."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements BrandingUsageTertiaryV4)
    (implements DpdcV4)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DPDC                               (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|DPDC_ADMIN)))
    (defcap GOV|DPDC_ADMIN ()                           (enforce-guard GOV|MD_DPDC))
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|CollectiblesKey ()                       (+ (CT_Namespace) ".dh_sc_dpdc-keyset"))
    ;;
    ;; [SC-Names]
    (defun GOV|DPDC|SC_NAME ()                          (at 0 ["Σ.μЖâAáпδÃàźфнMAŸôIÌjȘЛδεЬÍБЮoзξ4κΩøΠÒçѺłœщÌĘчoãueUøVlßHšδLτε£σž£ЙLÛòCÎcďьčfğÅηвČïnÊвÞIwÇÝмÉŠвRмWć5íЮzGWYвьżΨπûEÃdйdGЫŁŤČçПχĘŚślьЙŤğLУ0SýЭψȘÔÜнìÆkČѺȘÍÍΛ4шεнÄtИςȘ4"]))
    ;;
    ;;
    ;; [PBLs]
    (defun GOV|DPDC|PBL ()                              (at 0 ["9G.2j95rkomKqd207CDg5yycyKcAy1AqFhjy6D0rCr0Kbwe9E6libtveIHsAIw9F2c43v6IHILIBf62r2LD58xHE09kypyoevL62E81wHL4zj9tIyspf5df82upuBGGKmIsHGuvH86fHMMi99n0htsypL9h3dMHFCIx8ogeynkmCIghxK871rlkas8iDfce7AwAbiajr7H1LHi17mLD7aJu6m7xmcAABkhxtwb4Kqbk8xLpehakyu3AvajgJvtfeysoH67irvplA0as86Jls1r3d3oHms9Maaja9856wzybpthMGs6qDAzacE24skcA30wvm77BLhrdh0ymkl3vbJ9lG641J7ofg5K9gEbHD4ioFHLEajL28qsD4cFEhdDthDzwF8EnBBc74Dikqn9xixFap5Jxhl7D0owz5d9MDJzfjgx3jbdpD3zglsq83iC4fhcpbz3KeAi11Ig2pgIqnmwwqA0Exr5073w7lgzlrw3Ff7Co9uuxbnLuJvlFzgfGeIwM2Dmev1JskqEGK0Ck0B87iagsHFI76HC6sKnwrHnkl0sl8pAf0pbBaw9MbqLs"]))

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
    (defcap P|DPDC|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC|CALLER))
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
        (with-capability (GOV|DPDC_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPDC_ADMIN)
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
        (with-capability (GOV|DPDC_ADMIN)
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
        (with-capability (GOV|DPDC_ADMIN)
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
                (mg:guard (create-capability-guard (P|DPDC|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;
    (defconst DPDC|SC_KEY                               (GOV|CollectiblesKey))
    (defconst DPDC|SC_NAME                              (GOV|DPDC|SC_NAME))
    (defconst DPDC|SC_STOA-NAME                         "k:xxx")
    (defconst BAR                                       (CT_Bar))
    (defconst FRG                                       1000)
    ;;{3.2}  schemas
    ;;{3.3}  tables
    ;;
    (deftable DPSF|T|Properties:{DpdcUdcV2.DPDC|Properties})            ;;Key = <DPSF-id>      
    (deftable DPSF|T|Nonces:{DpdcUdcV2.DPDC|NonceElement})              ;;Key = <DPSF-id> + BAR + <nonce>
    (deftable DPSF|T|VerumRoles:{DpdcUdcV2.DPDC|VerumRoles})            ;;Key = <DPSF-id>
    (deftable DPSF|T|Account:{DpdcUdcV2.DPSF|AccountRoles})             ;;Key = <DPSF-id> + BAR + <account>
    (deftable DPSF|T|AccountSupplies:{DpdcUdcV2.DPDC|AccountSupply})    ;;Key = <account> + BAR + <DPSF-id> + BAR + <nonce>
    ;;
    (deftable DPNF|T|Properties:{DpdcUdcV2.DPDC|Properties})            ;;Key = <DPNF-id>      
    (deftable DPNF|T|Nonces:{DpdcUdcV2.DPDC|NonceElement})              ;;Key = <DSNF-id> + BAR + <nonce>
    (deftable DPNF|T|VerumRoles:{DpdcUdcV2.DPDC|VerumRoles})            ;;Key = <DPNF-id>
    (deftable DPNF|T|Account:{DpdcUdcV2.DPNF|AccountRoles})             ;;Key = <DPNF-id> + BAR + <account> 
    (deftable DPNF|T|AccountSupplies:{DpdcUdcV2.DPDC|AccountSupply})    ;;Key = <account> + BAR + <DPNF-id> + BAR + <nonce>

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    (defcap DPDC|GOV ()
        @doc "Governor Capability for the DPDC Smart DALOS Account"
        true
    )
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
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
    (defcap DPDC|C>UPDATE-BRD (entity-id:string son:bool)
        @event
        (CAP_Owner entity-id son)
        (compose-capability (P|DPDC|CALLER))
    )
    (defcap DPDC|C>UPGRADE-BRD (entity-id:string son:bool)
        @event
        (CAP_Owner entity-id son)
        (compose-capability (P|DPDC|CALLER))
    )
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;
    ;; [Keys]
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
    ;;
    (defun UDC_Control:object{DpdcUdcV2.DPDC|Properties}
        (id:string son:bool cu:bool cco:bool ccc:bool casr:bool ctncr:bool cf:bool cw:bool cp:bool)
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
            )
            (ref-DPDC-UDC::UDC_DPDC|Properties
                id
                (UR_OwnerKonto id son)
                (UR_CreatorKonto id son)
                (UR_Name id son)
                (UR_Ticker id son)
                cu cco ccc casr ctncr cf cw cp
                (UR_IsPaused id son)
                (UR_NoncesUsed id son)
                (UR_SetClassesUsed id son)
            )
        )
    )
    ;;{5.2}  Compute [UC]
    (defun UC_ParseSignedInteger:integer (value:string)
        @doc "Converts an integer written as string, to integer, working for negative values aswell."
        (let
            (
                (is-negative:bool (= (take 1 value) "-"))
                (abs-str:string (if is-negative (drop 1 value) value))
                (parsed-int:integer (str-to-int abs-str))
            )
            (if is-negative
                (- parsed-int)
                parsed-int
            )
        )
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;prefix (dirty/scan-tier reads), not UR_ (point reads); matches this file's other URH_* scans.
    (defun URH_AS-Keys:[string] (son:bool)
        (keys (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies))
    )
    ;;
    ;; [1] - [Properties]
    (defun UR_Properties:object{DpdcUdcV2.DPDC|Properties} (id:string son:bool)
        (read (if son DPSF|T|Properties DPNF|T|Properties) id)
    )
    (defun UR_OwnerKonto:string (id:string son:bool)
        (at "owner-konto" (UR_Properties id son))
    )
    (defun UR_CreatorKonto:string (id:string son:bool)
        (at "creator-konto" (UR_Properties id son))
    )
    (defun UR_Name:string (id:string son:bool)
        (at "name" (UR_Properties id son))
    )
    (defun UR_Ticker:string (id:string son:bool)
        (at "ticker" (UR_Properties id son))
    )
    (defun UR_CanUpgrade:bool (id:string son:bool)
        (at "can-upgrade" (UR_Properties id son))
    )
    (defun UR_CanChangeOwner:bool (id:string son:bool)
        (at "can-change-owner" (UR_Properties id son))
    )
    (defun UR_CanChangeCreator:bool (id:string son:bool)
        (at "can-change-creator" (UR_Properties id son))
    )
    (defun UR_CanAddSpecialRole:bool (id:string son:bool)
        (at "can-add-special-role" (UR_Properties id son))
    )
    (defun UR_CanTransferNftCreateRole:bool (id:string son:bool)
        (at "can-transfer-nft-create-role" (UR_Properties id son))
    )
    (defun UR_CanFreeze:bool (id:string son:bool)
        (at "can-freeze" (UR_Properties id son))
    )
    (defun UR_CanWipe:bool (id:string son:bool)
        (at "can-wipe" (UR_Properties id son))
    )
    (defun UR_CanPause:bool (id:string son:bool)
        (at "can-pause" (UR_Properties id son))
    )
    (defun UR_IsPaused:bool (id:string son:bool)
        (at "is-paused" (UR_Properties id son))
    )
    (defun UR_NoncesUsed:integer (id:string son:bool)
        (at "nonces-used" (UR_Properties id son))
    )
    (defun UR_SetClassesUsed:integer (id:string son:bool)
        (at "set-classes-used" (UR_Properties id son))
    )
    ;; [2] - [Nonce Element] - Only positive nonces can be read this way; Negative Nonces will error out except for <UR_NonceSupply>
    (defun UR_NonceElement:object{DpdcUdcV2.DPDC|NonceElement} (id:string son:bool nonce:integer)
        (read (if son DPSF|T|Nonces DPNF|T|Nonces) (concat [id BAR (format "{}" [nonce])]))
    )
    (defun UR_NonceClass:integer (id:string son:bool nonce:integer)
        (at "nonce-class" (UR_NonceElement id son (abs nonce)))
    )
    (defun UR_NonceValue:integer (id:string son:bool nonce:integer)
        (at "nonce-value" (UR_NonceElement id son nonce))
    )
    (defun UR_NonceSupply:integer (id:string son:bool nonce:integer)
        @doc "Can be used with negative Nonce Value"
        (if son
            (if (< nonce 0)
                (* FRG (UR_AccountNonceSupply DPDC|SC_NAME id son (abs nonce)))
                (at "nonce-supply" (UR_NonceElement id son (abs nonce)))
            )
            (if (< nonce 0)
                FRG
                (at "nonce-supply" (UR_NonceElement id son (abs nonce)))
            )
        )
    )
    (defun UR_NonceHolder:string (id:string son:bool nonce:integer)
        (at "nonce-holder" (UR_NonceElement id son nonce))
    )
    (defun UR_NativeNonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool nonce:integer)
        (at "nonce-data" (UR_NonceElement id son nonce))
    )
    (defun UR_SplitNonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool nonce:integer)
        (at "split-data" (UR_NonceElement id son nonce))
    )
    (defun UR_NonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool nonce:integer)
        (if (< nonce 0)
            (UR_SplitNonceData id son (abs nonce))
            (UR_NativeNonceData id son nonce)
        )
    )
    ;;
    ;; [2.1] - [Generic Nonce-Data Read]
    (defun UR_N|Royalty:decimal (n:object{DpdcUdcV2.DPDC|NonceData})
        @doc "Forward-looking hook for the upcoming Escrow/NFT marketplace (not yet built) — no on-chain \
            \ consumer reads this today, unlike UR_N|IgnisRoyalty below, which DPDC-T's transfer pricing \
            \ actively consumes. Confirmed intentional, not dead/unfinished code. DPDC Audit #26M."
        (at "royalty" n)
    )
    (defun UR_N|IgnisRoyalty:decimal (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "ignis" n)
    )
    (defun UR_N|Name:string (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "name" n)
    )
    (defun UR_N|Description:string (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "description" n)
    )
    (defun UR_N|MetaData:object{DpdcUdcV2.NonceMetaData} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "meta-data" n)
    )
    (defun UR_N|AssetType:object{DpdcUdcV2.URI|Type} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "asset-type" n)
    )
    (defun UR_N|Primary:object{DpdcUdcV2.URI|Data} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "uri-primary" n)
    )
    (defun UR_N|Secondary:object{DpdcUdcV2.URI|Data} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "uri-secondary" n)
    )
    (defun UR_N|Tertiary:object{DpdcUdcV2.URI|Data} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "uri-tertiary" n)
    )
    ;;  [2.1.1] - [Generic Nonce-MetaData Read]
    (defun UR_N|RawScore:decimal (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "score" (UR_N|MetaData n))
    )
    (defun UR_N|Composition:[integer] (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "composition" (UR_N|MetaData n))
    )
    (defun UR_N|RawMetaData:object (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "meta-data" (UR_N|MetaData n))
    )
    ;;  [2.2] - [Existing Nonce-Data Read]
    ;;  [Uses Above Functions, instead of <n> would use <(UR_NativeNonceData id son nonce)> or <(UR_SplitNonceData id son nonce)>]
    ;;
    ;;  [3] - [VerumRoles]
    (defun UR_VerumRoles:object{DpdcUdcV2.DPDC|VerumRoles} (id:string son:bool)
        (if son
            (read DPSF|T|VerumRoles id)
            (read DPNF|T|VerumRoles id)
        )
    )
    (defun UR_Verum1:[string] (id:string son:bool)
        (at "a-frozen" (UR_VerumRoles id son))
    )
    (defun UR_Verum2:[string] (id:string son:bool)
        (at "r-exemption" (UR_VerumRoles id son))
    )
    (defun UR_Verum3:[string] (id:string son:bool)
        (at "r-nft-add-quantity" (UR_VerumRoles id son))
    )
    (defun UR_Verum4:[string] (id:string son:bool)
        (at "r-nft-burn" (UR_VerumRoles id son))
    )
    (defun UR_Verum5:string (id:string son:bool)
        (at "r-nft-create" (UR_VerumRoles id son))
    )
    (defun UR_Verum6:string (id:string son:bool)
        (at "r-nft-recreate" (UR_VerumRoles id son))
    )
    (defun UR_Verum7:[string] (id:string son:bool)
        (at "r-nft-update" (UR_VerumRoles id son))
    )
    (defun UR_Verum8:[string] (id:string son:bool)
        (at "r-modify-creator" (UR_VerumRoles id son))
    )
    (defun UR_Verum9:[string] (id:string son:bool)
        (at "r-modify-royalties" (UR_VerumRoles id son))
    )
    (defun UR_Verum10:string (id:string son:bool)
        (at "r-set-new-uri" (UR_VerumRoles id son))
    )
    (defun UR_Verum11:[string] (id:string son:bool)
        (at "r-transfer" (UR_VerumRoles id son))
    )
    (defun URv_GetVerumChain:[string] (id:string son:bool rp:integer)
        (enforce (contains rp [1 2 3 4 7 8 9 11]) "Invalid Position for Multi Verum")
        (cond
            ((= rp 1) (UR_Verum1 id son))
            ((= rp 2) (UR_Verum2 id son))
            ((= rp 3) (UR_Verum3 id son))
            ((= rp 4) (UR_Verum4 id son))
            ((= rp 7) (UR_Verum7 id son))
            ((= rp 8) (UR_Verum8 id son))
            ((= rp 9) (UR_Verum9 id son))
            ((= rp 11) (UR_Verum11 id son))
            [BAR]
        )
    )
    ;; [4] - [Account]
    (defun UR_IzAccount:bool (account:string id:string son:bool)
        (let
            (
                (trial 
                    (if son
                        (try false (read DPSF|T|Account (concat [id BAR account])))
                        (try false (read DPNF|T|Account (concat [id BAR account])))
                    )
                ) 
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun UR_CA|R:object{DpdcUdcV2.AccountRoles} (id:string son:bool account:string)
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (f:bool false)
            )
            (if son
                (with-default-read DPSF|T|Account (concat [id BAR account])
                    { "roles" : (ref-DPDC-UDC::UDC_AccountRoles f f f f f f f f f f)}
                    { "roles" := rolez}
                    rolez
                )
                (with-default-read DPNF|T|Account (concat [id BAR account])
                    { "roles" : (ref-DPDC-UDC::UDC_AccountRoles f f f f f f f f f f)}
                    { "roles" := rolez}
                    rolez
                )
            )
        )
    )
    (defun UR_CA|R-AddQuantity:bool (id:string account:string)
        (with-default-read DPSF|T|Account (concat [id BAR account])
            { "role-nft-add-quantity" : false}
            { "role-nft-add-quantity" := rnaq }
            rnaq
        )
    )
    (defun UR_CA|R-Frozen:bool (id:string son:bool account:string)
        (at "frozen" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Exemption:bool (id:string son:bool account:string)
        (at "role-exemption" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Burn:bool (id:string son:bool account:string)
        (at "role-nft-burn" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Create:bool (id:string son:bool account:string)
        (at "role-nft-create" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Recreate:bool (id:string son:bool account:string)
        (at "role-nft-recreate" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Update:bool (id:string son:bool account:string)
        (at "role-nft-update" (UR_CA|R id son account))
    )
    (defun UR_CA|R-ModifyCreator:bool (id:string son:bool account:string)
        (at "role-modify-creator" (UR_CA|R id son account))
    )
    (defun UR_CA|R-ModifyRoyalties:bool (id:string son:bool account:string)
        (at "role-modify-royalties" (UR_CA|R id son account))
    )
    (defun UR_CA|R-SetUri:bool (id:string son:bool account:string)
        (at "role-set-new-uri" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Transfer:bool (id:string son:bool account:string)
        (at "role-transfer" (UR_CA|R id son account))
    )
    ;; [5] - [AccountSupplies]
    (defun UR_AccountSupply:object{DpdcUdcV2.DPDC|AccountSupply} (account:string id:string son:bool nonce:integer)
        (read
            (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies)
            (concat [account BAR id BAR (format "{}" [nonce])])
        )
    )
    (defun UR_AccountNonceSupply:integer (account:string id:string son:bool nonce:integer)
        @doc "Returns the Supply of a Nonce on an account, returning -1 if no supply is detected \
        \ If the Account exists and has no supply, it would return as 0."
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (zs:object{DpdcUdcV2.DPDC|AccountSupply} (ref-DPDC-UDC::UDC_DPDC|AccountSupply BAR BAR -1 -1))
            )
            (at "supply" (try zs (UR_AccountSupply account id son nonce)))
        )
    )
    (defun UR_AccountNoncesSupplies:[integer] (account:string id:string son:bool nonces:[integer])
        @doc "Returns the Supplies of the <nonces> used in the input"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (fold
                (lambda
                    (acc:[integer] element:integer)
                    (ref-U|LST::UC_AppL acc (UR_AccountNonceSupply account id son element))
                )
                []
                nonces
            )
        ) 
    )
    ;;
    ;;  [URD]
    ;;
    ;;1] Returns Collectables held by Account
    (defun URH_HeldCollectables:[string] (account:string son:bool)
        @doc "Returns all Collectables that are registered for a given <account>"
        (map (at "id")
            (select (if son DPSF|T|Account DPNF|T|Account) ["id"]
                (where "account" (= account))
            )
        )
    )
    ;;2]Returns Accounts that are registered for a given Collectable
    (defun URH_ExistingCollectables:[string] (dpdc:string son:bool)
        @doc "Returns all Ouronet Accounts that are registered for a given <dpdc>"
        (map (at "account")
            (select (if son DPSF|T|Account DPNF|T|Account) ["account"]
                (where "id" (= dpdc))
            )
        )
    )
    ;;3]Returns a List of DPTFs that are owned by a given Account for Management Purposes
    (defun URH_OwnedCollectables:[string] (account:string son:bool)
        @doc "Returns all Collectables that can be managed by the given <account>"
        (map (at "id")
            (select (if son DPSF|T|Properties DPNF|T|Properties) ["id"]
                (where "owner-konto" (= account))
            )
        )
    )
    ;;
    (defun URH_AccountNonces:[integer] (account:string id:string son:bool)
        (let 
            (
                (tbl (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies))
                (results 
                    (map (at "nonce")
                        (filter
                            (lambda (x) (> (at "supply" x) 0))
                            (select tbl ["nonce" "supply"]
                                (and?
                                    (where "id" (= id))
                                    (where "account" (= account))
                                )
                            )
                        )
                        
                    )
                )
            )
            (if (= (length results) 0) 
                [] 
                results
            )
        )
    )
    (defun URH_AccountNoncesWithSupplies:[object] (account:string id:string son:bool)
        @doc "Returns an object with keys <nonce> and <supply> with the required data"
        (let 
            (
                (tbl (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies))
                (results 
                    (select tbl ["nonce" "supply"]
                        (and?
                            (where "id" (= id))
                            (where "account" (= account))
                        )
                    )
                )
            )
            ;;DPDC Audit #34M: was [{}] (a 1-element list of an empty object with no "nonce"/"supply"
            ;;keys) -- a phantom result that inflates any caller's (length ...) count by 1 for an
            ;;account holding zero nonces. Mirror URH_AccountNonces's correct [] for the empty case.
            (if (= (length results) 0)
                []
                (filter (lambda (x) (> (at "supply" x) 0)) results)
            )
        )
    )
    (defun URH_DpsfPropertiesCount:integer ()
        @doc "Row count. A FULL KEY SCAN, hence `URH_`. It exists so a reader in ANOTHER \
            \ module does not reach into this table directly: `(length (keys DPSF|T|Properties))` \
            \ written from outside is a cross-module TABLE touch, and no interface can \
            \ declare a table, so `::` cannot express it at all -- the AppReads dashboard \
            \ counters were doing exactly that. Counts every SEMI-fungible collectable that exists."
        (length (keys DPSF|T|Properties)))
    (defun URH_DpsfNoncesCount:integer ()
        @doc "Row count. A FULL KEY SCAN, hence `URH_`. It exists so a reader in ANOTHER \
            \ module does not reach into this table directly: `(length (keys DPSF|T|Nonces))` \
            \ written from outside is a cross-module TABLE touch, and no interface can \
            \ declare a table, so `::` cannot express it at all -- the AppReads dashboard \
            \ counters were doing exactly that. Counts every SEMI-fungible nonce element that exists."
        (length (keys DPSF|T|Nonces)))
    (defun URH_DpnfPropertiesCount:integer ()
        @doc "Row count. A FULL KEY SCAN, hence `URH_`. It exists so a reader in ANOTHER \
            \ module does not reach into this table directly: `(length (keys DPNF|T|Properties))` \
            \ written from outside is a cross-module TABLE touch, and no interface can \
            \ declare a table, so `::` cannot express it at all -- the AppReads dashboard \
            \ counters were doing exactly that. Counts every NON-fungible collectable that exists."
        (length (keys DPNF|T|Properties)))
    (defun URH_DpnfNoncesCount:integer ()
        @doc "Row count. A FULL KEY SCAN, hence `URH_`. It exists so a reader in ANOTHER \
            \ module does not reach into this table directly: `(length (keys DPNF|T|Nonces))` \
            \ written from outside is a cross-module TABLE touch, and no interface can \
            \ declare a table, so `::` cannot express it at all -- the AppReads dashboard \
            \ counters were doing exactly that. Counts every NON-fungible nonce element that exists."
        (length (keys DPNF|T|Nonces)))
    ;;
    (defun URCi_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator}
        (entity-id:string son:bool)
        @doc "Cost preview for C_UpdatePendingBranding (Branding tier; son->4.0 else 5.0)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner:string (UR_OwnerKonto entity-id son))
                (multiplier:decimal (if son 4.0 5.0))
            )
            (ref-IGNIS::UDC_BrandingCumulator owner multiplier)
        )
    )
    (defun URCi_UpgradeBranding:decimal (months:integer)
        @doc "Cost preview for C_UpgradeBranding (delegates to BRD single source; \
            \ the exec path bills the same value via ref-BRD::XE_UpgradeBranding)."
        (let
            (
                (ref-BRD:module{BrandingV3} BRD)
            )
            (ref-BRD::URCi_UpgradeBranding months)
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    (defun UEV_id (id:string son:bool)
        (if son
            (with-default-read DPSF|T|Properties id
                { "nonces-used"   : -1 }
                { "nonces-used"   := ne }
                (enforce (>= ne 0) (format "DPSF ID {} does not exist" [id]))
            )
            (with-default-read DPNF|T|Properties id
                { "nonces-used"   : -1 }
                { "nonces-used"   := ne }
                (enforce (>= ne 0) (format "DPNF ID {} does not exist" [id]))
            )
        )
    )
    (defun UEV_NonceMapper (id:string son:bool nonces:[integer])
        (map
            (lambda
                (idx:integer)
                (UEV_Nonce id son (at idx nonces))
            )
            (enumerate 0 (- (length nonces) 1))
        )
    )
    (defun UEV_Nonce (id:string son:bool nonce:integer)
        @doc "Validates a nonce for the given DPDC id. \
            \ SHADOWED-GUARD FIX: all three predicates used to sit in ONE enforce BELOW a \
            \ <UR_NonceValue> binding. That reader hard-reads DPSF|T|Nonces / DPNF|T|Nonces \
            \ keyed by the nonce itself, and Pact evaluates let bindings before the body - so \
            \ nonce 0 or any nonce above <nonces-used> aborted on 'row not found' and NONE of \
            \ the three predicates was reachable for any input. \
            \ The two INPUT guards now run before the keyed read; the third is kept after it as \
            \ a data-integrity assertion. Message is unchanged on every path."
        (let
            (
                (an:integer (abs nonce))
                (nu:integer (UR_NoncesUsed id son))
            )
            ;;Split rather than folded into one enforce on purpose: the second predicate needs a
            ;;read keyed BY <an>, so it can only be evaluated once <an> is known to be in range.
            (enforce (and (!= an 0) (<= an nu)) "Invalid Nonce Value")
            (enforce (= an (UR_NonceValue id son an)) "Invalid Nonce Value")
        )
    )
    (defun UEV_CanUpgradeON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanUpgrade id son))
            )
            (enforce x (format "{} properties cannot be upgraded" [id]))
        )
    )
    (defun UEV_CanPauseON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanPause id son))
            )
            (enforce x (format "{} cannot be paused" [id]))
        )
    )
    (defun UEV_CanAddSpecialRoleON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanAddSpecialRole id son))
            )
            (enforce x (format "For {} no special roles can be added" [id]))
        )
    )
    (defun UEV_ToggleSpecialRole (id:string son:bool toggle:bool)
        (if toggle
            (UEV_CanAddSpecialRoleON id son)
            true
        )
    )
    (defun UEV_CanFreezeON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanFreeze id son))
            )
            (enforce x (format "{} cannot be freezed" [id]))
        )
    )
    (defun UEV_CanWipeON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanWipe id son))
            )
            (enforce x (format "{} cannot be wiped" [id]))
        )
    )
    (defun UEV_PauseState (id:string son:bool state:bool)
        (let
            (
                (x:bool (UR_IsPaused id son)) ;;false
            )
            (if state
                (enforce x (format "{} is already unpaused" [id]))
                (enforce (not x) (format "{} is already paused" [id]))
            )
        )
    )
    (defun UEV_AccountAddQuantityState (id:string account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-AddQuantity id account))
            )
            (enforce (= x state) (format "Add Quantity Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountFreezeState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Frozen id son account))
            )
            (enforce (= x state) (format "Frozen for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountExemptionState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Exemption id son account))
            )
            (enforce (= x state) (format "Exemption Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountBurnState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Burn id son account))
            )
            (enforce (= x state) (format "NFT Burn Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountUpdateState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Update id son account))
            )
            (enforce (= x state) (format "NFT Update Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountModifyCreatorState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-ModifyCreator id son account))
            )
            (enforce (= x state) (format "Modify Creator Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountModifyRoyaltiesState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-ModifyRoyalties id son account))
            )
            (enforce (= x state) (format "Modify Royalties Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountTransferState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Transfer id son account))
            )
            (enforce (= x state) (format "Transfer Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountCreateState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Create id son account))
            )
            (enforce (= x state) (format "Create Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountRecreateState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Recreate id son account))
            )
            (enforce (= x state) (format "Recreate Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountSetUriState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-SetUri id son account))
            )
            (enforce (= x state) (format "Set Uri Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_Royalty (royalty:decimal)
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-U|DALOS::UEV_Fee royalty)
        )
    )
    (defun UEV_IgnisRoyalty (royalty:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                ;;
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (ignis-pr:integer (ref-DPTF::UR_Decimals ignis-id))
            )
            (enforce
                (= (floor royalty ignis-pr) royalty)
                (format "The Ignis input amount of {} is not conform with its precision" [royalty])
            )
        )
    )
    (defun UEV_Name (name:string)
        @doc "Bounds a nonce's free-text name. See DPDC Audit #12Hb."
        (enforce
            (<= (length name) 256)
            (format "Nonce name cannot exceed 256 characters (got {})" [(length name)])
        )
    )
    (defun UEV_Description (description:string)
        @doc "Bounds a nonce's free-text description: max 1024 words, max 256 characters per \
            \ word. See DPDC Audit #12Hb."
        (let*
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (words:[string]
                    (if (= (length description) 0)
                        []
                        (ref-U|LST::UC_SplitString " " description)
                    )
                )
                (word-count:integer (length words))
            )
            (enforce
                (<= word-count 1024)
                (format "Nonce description cannot exceed 1024 words (got {})" [word-count])
            )
            (enforce
                (fold (and) true (map (lambda (w:string) (<= (length w) 256)) words))
                "Every word in a nonce description must be 256 characters or fewer"
            )
        )
    )
    (defun UEV_MetaDataBag (meta-data:object)
        @doc "Coarse anti-bloat ceiling on the free-form NFT trait bag consumed by AQP-ANK/AQP-SCORE \
            \ for trait scoring — total serialized size, since Pact cannot enumerate an untyped \
            \ object's keys for a precise per-key/per-value check. See DPDC Audit #12Hb."
        (enforce
            (<= (length (format "{}" [meta-data])) 8192)
            "Nonce meta-data is too large (8192 character serialized ceiling)"
        )
    )
    (defun UEV_AssetType (asset-type:object{DpdcUdcV2.URI|Type})
        @doc "At least one of the 7 asset-type flags must be set; any combination up to all 7 \
            \ simultaneously is valid. See DPDC Audit #12Hb."
        (enforce
            (fold (or) false
                [
                    (at "image" asset-type)    (at "audio" asset-type)
                    (at "video" asset-type)    (at "document" asset-type)
                    (at "archive" asset-type)  (at "model" asset-type)
                    (at "exotic" asset-type)
                ]
            )
            "At least one asset-type flag must be set"
        )
    )
    (defun UEV_UriData (u:object{DpdcUdcV2.URI|Data})
        @doc "Bounds every link string in a URI|Data bundle (uri-primary/secondary/tertiary each \
            \ carry one — primary/high-res/thumbnail tiers of the same element) to 2048 characters — \
            \ generous for any real link/CID, blocks raw payloads hiding in a link field. \
            \ See DPDC Audit #12Hb."
        (enforce
            (fold (and) true
                (map (lambda (l:string) (<= (length l) 2048))
                    [
                        (at "image" u)    (at "audio" u)
                        (at "video" u)    (at "document" u)
                        (at "archive" u)  (at "model" u)
                        (at "exotic" u)
                    ]
                )
            )
            "A URI link string exceeds the 2048 character limit"
        )
    )
    (defun UEV_NftNonceExistance (id:string nonce:integer existance:bool)
        (let
            (
                (x:string (UR_NonceHolder id false nonce))
                (ft:string (format "NFT {} Nonce {} must have Existance set to {} for Operation" [id nonce existance]))
            )
            (if (> nonce 0)
                (if existance
                    (enforce (!= x BAR) ft)
                    (enforce (= x BAR) ft)
                )
                (let
                    (
                        (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                        (split-data:object{DpdcUdcV2.DPDC|NonceData} (UR_SplitNonceData id false nonce))
                        (znd:object{DpdcUdcV2.DPDC|NonceData} (ref-DPDC-UDC::UDC_ZeroNonceData))
                    )
                    (if existance
                        (enforce (!= split-data znd) ft)
                        (enforce (= split-data znd) ft)
                    )
                )
            )
        )
    )
    (defun UEV_NonceQuantityInclusion (account:string id:string son:bool nonce:integer amount:integer)
        (let
            (
                (nonce-supply:integer (UR_AccountNonceSupply account id son nonce))
            )
            (if (or son (< nonce 0))
                (enforce 
                    (<= amount nonce-supply) 
                    (format 
                        "Account {} doesnt hold {} {} Nonce {} in sufficient quantity for Operation!" 
                        [account (if son "SFT" "NFT") id nonce]
                    )
                )
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (nft-holder:string (UR_NonceHolder id false nonce))
                        (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                    )
                    ;;1] ACTIVE-NONCE check, and the ORIGINAL check on this branch. Kept FIRST and
                    ;;with its ORIGINAL MESSAGE, so every refusal that fired here before still fires
                    ;;here, with the same wording: [6.4]_AQP-EXHAUSTIVE-DPNF <<TX-AQP-NF01>> pins it
                    ;;by message, and reordering these two broke that pin the first time round. It
                    ;;is also the only check that distinguishes an INACTIVATED nonce, which stores
                    ;;BAR here. But it must never be the ONLY gate, because it compares an
                    ;;ABBREVIATION, not an identity. <nonce-holder> stores
                    ;;OI|UC_ShortAccount = (take 5) + "..." + (take -3) = 11 characters, two of
                    ;;which are the fixed `Ѻ.` prefix. Any two glyph-valid accounts sharing three
                    ;;leading and three trailing body characters are IDENTICAL to it, and the
                    ;;account string is chosen freely by whoever deploys it -- GLYPH|UEV_DalosAccount
                    ;;checks length, prefix, separator and charset, and does not bind the string to
                    ;;the guard.
                    ;;2] FULL-ACCOUNT possession, and the fix. <nonce-supply> is read from the
                    ;;AccountSupplies table, whose key carries the COMPLETE 162-character account
                    ;;string, so it is the only value in scope that can tell two accounts apart. It
                    ;;was already bound at the top of this function and, on this branch alone, was
                    ;;never spent. Added AFTER line 1 and with a DISTINCT message, so the two
                    ;;refusals stay tellable apart -- the RT-C-001 lesson.
                    ;;Pinned by RedTeam/[RT-D2]_Ownership-Collectables.repl <<RT-D-002d>>.
                    (enforce (= sa nft-holder)
                        (format "Account {} doesnt hold NFT {} Nonce {}" [account id nonce]))
                    (enforce (<= amount nonce-supply)
                        (format "Account {} is not the full-account holder of NFT {} Nonce {}"
                            [account id nonce]))
                )
            )
        )
    )
    (defun UEV_NonceQuantityInclusionMapper (account:string id:string son:bool nonces:[integer] amounts:[integer])
        (map
            (lambda
                (idx:integer)
                (UEV_NonceQuantityInclusion account id son (at idx nonces) (at idx amounts))
            )
            (enumerate 0 (- (length nonces) 1))
        )
    )
    ;;
    (defun UEV_ExecutorIsOwnerKonto (executor:string entity-id:string son:bool)
        @doc "BINDS <executor> to <entity-id>'s owner, across BOTH collectable kinds. \
            \ \
            \ Ownership is proven INDIRECTLY: DPDC|C>UPDATE-BRD / C>UPGRADE-BRD call CAP_Owner, \
            \ which enforces ownership of the DERIVED (UR_OwnerKonto entity-id son) -- HANDOFF \
            \ 4g. This supplies the other half, that the account the caller NAMED is that owner. \
            \ \
            \ <son> IS PART OF THE KEY, not decoration. DPSF and DPNF are separate tables and a \
            \ given id can exist in both, so an owner lookup without <son> is a lookup of a \
            \ different token. Reading through UR_OwnerKonto with the same pair the capability \
            \ uses is what stops the binder and the enforce disagreeing about which token they \
            \ are talking about. \
            \ (patron/executor canon 2.2, indirect route named.)"
        (enforce (= executor (UR_OwnerKonto entity-id son))
            "Executor is not the Entity Owner")
    )
    (defun CAP_Owner (id:string son:bool)
        @doc "Enforces DPSF or DPNF Token ID Ownership"
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (UR_OwnerKonto id son))
        )
    )
    (defun CAP_Creator (id:string son:bool)
        @doc "Enforces DPSF or DPNF Token ID Creator Ownership"
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (UR_CreatorKonto id son))
        )
    )
    (defun CAP_OwnerOrCreator (id:string son:bool)
        @doc "Enforces DPSF or DPNF Token ID Owner or Creator Ownership"
        (enforce-one
            (format "Owner or Creator for {} {} not verified" [(if son "DPSF" "DPNF") id])
            [
                (enforce-guard (create-user-guard (CAP_Owner id son)))
                (enforce-guard (create-user-guard (CAP_Creator id son)))
            ]
        )
    )
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;
    ;; [<AccountsTable> Writings] [0]
    ;;Enforce: 5 call sites (C_IssueDigitalCollection, A_RegisterAssetToLaunchpad, XE_DeployAccountWNE,
    ;;          DPDC-I, TS02-DPAD) -- relocating UEV_EnforceAccountExists duplicates it 5x.
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XBv_DeployAccountSFT
        (
            account:string id:string
            input-rnaq:bool f:bool re:bool rnb:bool rnc:bool rnr:bool
            rnu:bool rmc:bool rmr:bool rsnu:bool rt:bool
        )
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
            )
            (ref-DALOS::UEV_EnforceAccountExists account)
            (UEV_id id true)
            (with-default-read DPSF|T|Account (concat [id BAR account])
                (ref-DPDC-UDC::UDC_DPSF|AccountRoles
                    (ref-DPDC-UDC::UDC_AccountRoles f re rnb rnc rnr rnu rmc rmr rsnu rt)
                    input-rnaq
                    id account
                )
                {"roles"                    := r
                ,"role-nft-add-quantity"    := rnaq
                ,"id"                       := i
                ,"account"                  := a}
                (write DPSF|T|Account (concat [id BAR account])
                    (ref-DPDC-UDC::UDC_DPSF|AccountRoles r rnaq i a)
                )
            )
        )
    )
    ;;Enforce: 5 call sites (C_IssueDigitalCollection, A_RegisterAssetToLaunchpad, XE_DeployAccountWNE,
    ;;          DPDC-I, TS02-DPAD) -- relocating UEV_EnforceAccountExists duplicates it 5x.
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XBv_DeployAccountNFT 
        (
            account:string id:string
            f:bool re:bool rnb:bool rnc:bool rnr:bool
            rnu:bool rmc:bool rmr:bool rsnu:bool rt:bool
        )
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
            )
            (ref-DALOS::UEV_EnforceAccountExists account)
            (UEV_id id false)
            (with-default-read DPNF|T|Account (concat [id BAR account])
                (ref-DPDC-UDC::UDC_DPNF|AccountRoles
                    (ref-DPDC-UDC::UDC_AccountRoles f re rnb rnc rnr rnu rmc rmr rsnu rt)
                    id account
                )
                {"roles"                    := r
                ,"id"                       := i
                ,"account"                  := a}
                (write DPNF|T|Account (concat [id BAR account])
                    (ref-DPDC-UDC::UDC_DPNF|AccountRoles r i a)
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_DeployAccountWNE (account:string id:string son:bool)
        (P|UEV_IMC)
        (let
            (
                (collection-account-exists:bool (UR_IzAccount account id son))
                (f:bool false)
            )
            (if (not collection-account-exists)
                (if son
                    (XBv_DeployAccountSFT account id f f f f f f f f f f f)
                    (XBv_DeployAccountNFT account id f f f f f f f f f f)
                )
                true
            )
        )
    )
    ;;
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Rnaq (id:string account:string toggle)
        (P|UEV_IMC)
        (update DPSF|T|Account (concat [id BAR account])
            {"role-nft-add-quantity" : toggle}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|AccountRoles (id:string son:bool account:string new-roles:object{DpdcUdcV2.AccountRoles})
        (require-capability (SECURE))
        (if son
            (update DPSF|T|Account (concat [id BAR account])
                {"roles" : new-roles}
            )
            (update DPNF|T|Account (concat [id BAR account])
                {"roles" : new-roles}
            )
        )
    )
    ;; [<PropertiesTable> Writings] [1]
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_I|Collection
        (id:string son:bool idp:object{DpdcUdcV2.DPDC|Properties})
        (P|UEV_IMC)
        (if son
            (insert DPSF|T|Properties id idp)
            (insert DPNF|T|Properties id idp)
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Specs (id:string son:bool specs:object{DpdcUdcV2.DPDC|Properties})
        (P|UEV_IMC)
        (if son
            (update DPSF|T|Properties id specs)
            (update DPNF|T|Properties id specs)
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|IsPaused (id:string son:bool toggle:bool)
        (P|UEV_IMC)
        (if son
            (update DPSF|T|Properties id {"is-paused" : toggle})
            (update DPNF|T|Properties id {"is-paused" : toggle})
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|NoncesUsed (id:string son:bool new-nv:integer)
        (P|UEV_IMC)
        (if son
            (update DPSF|T|Properties id {"nonces-used" : new-nv})
            (update DPNF|T|Properties id {"nonces-used" : new-nv})
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|SetClassesUsed (id:string son:bool new-nsc:integer)
        (P|UEV_IMC)
        (if son
            (update DPSF|T|Properties id {"set-classes-used" : new-nsc})
            (update DPNF|T|Properties id {"set-classes-used" : new-nsc})
        )
    )
    ;; [<NoncesTable> Writings] [2]
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_I|CollectionElement (id:string son:bool nonce-value:integer ned:object{DpdcUdcV2.DPDC|NonceElement})
        (P|UEV_IMC)
        (if son
            (insert DPSF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) ned)
            (insert DPNF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) ned)
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|NonceSupply (id:string nonce-value:integer new-supply:integer)
        (P|UEV_IMC)
        (update DPSF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"nonce-supply" : new-supply})
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|NonceHolder (id:string nonce-value:integer new-holder-account:string)
        (P|UEV_IMC)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (iz-bar:bool (if (= new-holder-account BAR) true false))
                (sh:string
                    (if iz-bar
                        BAR
                        (ref-I|OURONET::OI|UC_ShortAccount new-holder-account)
                    )
                )
            )
            (update DPNF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"nonce-holder" : sh})
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|NonceOrSplitData (id:string son:bool nonce-value:integer nos:bool nd:object{DpdcUdcV2.DPDC|NonceData} )
        (P|UEV_IMC)
        (if nos
            (if son
                (update DPSF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"nonce-data" : nd})
                (update DPNF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"nonce-data" : nd})
            )
            (if son
                (update DPSF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"split-data" : nd})
                (update DPNF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"split-data" : nd})
            )
        )
    )
    ;; [<VerumRolesTable> Writings] [3]
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_I|VerumRoles (id:string son:bool verum-chain:object{DpdcUdcV2.DPDC|VerumRoles})
        (P|UEV_IMC)
        (if son
            (insert DPSF|T|VerumRoles id verum-chain)
            (insert DPNF|T|VerumRoles id verum-chain)
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole1 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"a-frozen" : ul})
            (update DPNF|T|VerumRoles id {"a-frozen" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole2 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-exemption" : ul})
            (update DPNF|T|VerumRoles id {"r-exemption" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole3 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-add-quantity" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-add-quantity" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole4 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-burn" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-burn" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole5 (id:string son:bool ul:string)
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-create" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-create" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole6 (id:string son:bool ul:string)
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-recreate" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-recreate" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole7 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-update" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-update" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole8 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-modify-creator" : ul})
            (update DPNF|T|VerumRoles id {"r-modify-creator" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole9 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-modify-royalties" : ul})
            (update DPNF|T|VerumRoles id {"r-modify-royalties" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole10 (id:string son:bool ul:string)
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-set-new-uri" : ul})
            (update DPNF|T|VerumRoles id {"r-set-new-uri" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole11 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-transfer" : ul})
            (update DPNF|T|VerumRoles id {"r-transfer" : ul})
        )
    )
    ;;
    ;;  [Indirect Writings]
    ;;
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Frozen (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"frozen" : toggle}
                    (remove "frozen" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Exemption (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-exemption" : toggle}
                    (remove "role-exemption" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Burn (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-nft-burn" : toggle}
                    (remove "role-nft-burn" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Create (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-nft-create" : toggle}
                    (remove "role-nft-create" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Recreate (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-nft-recreate" : toggle}
                    (remove "role-nft-recreate" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Update (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-nft-update" : toggle}
                    (remove "role-nft-update" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|ModifyCreator (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-modify-creator" : toggle}
                    (remove "role-modify-creator" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|ModifyRoyalties (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-modify-royalties" : toggle}
                    (remove "role-modify-royalties" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|SetNewUri (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-set-new-uri" : toggle}
                    (remove "role-set-new-uri" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Transfer (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-transfer" : toggle}
                    (remove "role-transfer" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|VerumRoles (id:string son:bool rp:integer aor:bool account:string)
        (P|UEV_IMC)
        (if (contains rp [5 6 10])
            (if aor
                (with-capability (SECURE)
                    (cond
                        ((= rp 5) (XI_U|VerumRole5 id son account))
                        ((= rp 6) (XI_U|VerumRole6 id son account))
                        ((= rp 10) (XI_U|VerumRole10 id son account))
                        true
                    )
                )
                true
            )
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (current-verum-chain:[string] (URv_GetVerumChain id son rp))
                    (ul:[string] (ref-U|DALOS::UCv_NewRoleList current-verum-chain account aor))
                )
                (with-capability (SECURE)
                    (cond
                        ((= rp 1) (XI_U|VerumRole1 id son ul))
                        ((= rp 2) (XI_U|VerumRole2 id son ul))
                        ((= rp 3) (XI_U|VerumRole3 id son ul))
                        ((= rp 4) (XI_U|VerumRole4 id son ul))
                        ((= rp 7) (XI_U|VerumRole7 id son ul))
                        ((= rp 8) (XI_U|VerumRole8 id son ul))
                        ((= rp 9) (XI_U|VerumRole9 id son ul))
                        ((= rp 11) (XI_U|VerumRole11 id son ul))
                        true
                    )
                )
            )
        )
    )
    ;;
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_W|Supply (account:string id:string son:bool nonce-value:integer amount:integer)
        (P|UEV_IMC)
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (tbl (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies))
                (ki:string (concat [account BAR id BAR (format "{}" [nonce-value])]) )
            )
            (with-default-read tbl ki
                (ref-DPDC-UDC::UDC_DPDC|AccountSupply account id nonce-value -1)
                {"account"  := a
                ,"id"       := b
                ,"nonce"    := c
                ,"supply"   := d}
                (write tbl ki
                    (ref-DPDC-UDC::UDC_DPDC|AccountSupply a b c amount)
                )
            )
            
        )
    )
    ;;{5.7}  User [A/C]
    ;;get keys with (URH_AS-Keys son)
    (defun AU_SFTs (kis:[string])
        (with-capability (AHU)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                )
                (map
                    (lambda
                        (ki:string)
                        (let
                            (
                                (str-lst:[string] (ref-U|LST::UC_SplitString BAR ki))
                                (l:integer (length str-lst))
                                (account:string 
                                    (at 0 str-lst))
                                
                                (id:string 
                                    (if (= l 3)
                                        (at 1 str-lst)
                                        (concat [(at 1 str-lst) BAR (at 2 str-lst)])
                                    )
                                )
                                (read-nonce:string
                                    (if (= l 3)
                                        (at 2 str-lst)
                                        (at 3 str-lst)
                                    )
                                )   
                                (nonce:integer (UC_ParseSignedInteger read-nonce))
                            )
                            (update DPSF|T|AccountSupplies ki
                                {"account"  : account
                                ,"id"       : id
                                ,"nonce"    : nonce}
                            )
                        )
                    )
                    kis
                )
            )
        )
    )
    (defun AU_NFTs (kis:[string])
        (with-capability (AHU)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                )
                (map
                    (lambda
                        (ki:string)
                        (let
                            (
                                (str-lst:[string] (ref-U|LST::UC_SplitString BAR ki))
                                (account:string (at 0 str-lst))
                                (id:string  (at 1 str-lst)) 
                                (nonce:integer (UC_ParseSignedInteger (at 2 str-lst)))
                            )
                            (update DPNF|T|AccountSupplies ki
                                {"account"  : account
                                ,"id"       : id
                                ,"nonce"    : nonce}
                            )
                        )
                    )
                    kis
                )
            )
        )
    )
    (defun AU_Accounts (keyz:[string] son:bool)
        @doc "Get <keyz> with <(keys (if son DPSF|T|Account DPNF|T|Account))>, or update one a time"
        (with-capability (AHU)
            (map
                (lambda
                    (idx:integer)
                    (AU_Account (at idx keyz) son)
                )
                (enumerate 0 (- (length keyz) 1))
            )
        )
    )
    (defun AU_Account (ky:string son:bool)
        (require-capability (SECURE))
        (update (if son DPSF|T|Account DPNF|T|Account) ky
            {"id"       : (drop -163 ky)
            ,"account"  : (take -162 ky)}
        )
    )
    (defun AU_Properties (ids:[string] son:bool)
        @doc "Get <ids> with <(keys (if son DPSF|T|Properties DPNF|T|Properties))>, or update one a time"
        (with-capability (AHU)
            (map
                (lambda
                    (idx:integer)
                    (AU_Property (at idx ids) son)
                )
                (enumerate 0 (- (length ids) 1))
            )
        )
    )
    (defun AU_Property (id:string son:bool)
        (require-capability (SECURE))
        (update (if son DPSF|T|Properties DPNF|T|Properties) id
            {"id"       : id}
        )
    )
    (defun C_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string entity-id:string son:bool logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        @doc "ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is collectable \
            \ ownership -- DPDC|C>UPDATE-BRD calls CAP_Owner, which enforces on the DERIVED \
            \ (UR_OwnerKonto entity-id son) and names no actor: HANDOFF 4g. \
            \ UEV_ExecutorIsOwnerKonto supplies the missing half and the ownership enforce is \
            \ KEPT, not replaced."
        (P|UEV_IMC)
        (UEV_ExecutorIsOwnerKonto executor entity-id son)
        (let
            (
                (ref-BRD:module{BrandingV3} BRD)
                (owner:string (UR_OwnerKonto entity-id son))
                (multiplier:decimal (if son 4.0 5.0))
            )
            (with-capability (DPDC|C>UPDATE-BRD entity-id son)
                (ref-BRD::XE_UpdatePendingBranding entity-id logo description website social)
                (URCi_UpdatePendingBranding entity-id son)
            )
        )
    )
    (defun C_UpgradeBranding (patron:string executor:string entity-id:string son:bool months:integer)
        @doc "ATTRIBUTION: as C_UpdatePendingBranding -- CAP_Owner enforces on the DERIVED \
            \ (UR_OwnerKonto entity-id son), so the actor is supplied by \
            \ UEV_ExecutorIsOwnerKonto. (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsOwnerKonto executor entity-id son)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-BRD:module{BrandingV3} BRD)
                (owner:string (UR_OwnerKonto entity-id son))
                (stoa-payment:decimal
                    (with-capability (DPDC|C>UPGRADE-BRD entity-id son)
                        (ref-BRD::XE_UpgradeBranding entity-id owner months)
                    )
                )
            )
            (ref-IGNIS::XB_CollectStoaWithTrigger patron stoa-payment false)
        )
    )

)

(create-table P|T)
(create-table P|MT)
;;DPSF
(create-table DPSF|T|Properties)
(create-table DPSF|T|Nonces)
(create-table DPSF|T|VerumRoles)
(create-table DPSF|T|Account)
(create-table DPSF|T|AccountSupplies)
;;DPNF
(create-table DPNF|T|Properties)
(create-table DPNF|T|Nonces)
(create-table DPNF|T|VerumRoles)
(create-table DPNF|T|Account)
(create-table DPNF|T|AccountSupplies)