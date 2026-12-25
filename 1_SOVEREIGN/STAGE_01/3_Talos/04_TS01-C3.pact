;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_01/0_Interfaces/03_Talos.pact
;; NO FROZEN PREDECESSOR HERE. Audit fix #25 (M14/#39M) archived ClientThreeV2 in this
;; file; commit 6833a21 (2026-09-02) deleted it under StoicSyntax-Prefixes §7.10, which
;; retired the frozen-copy convention in favour of git history. The comment that claimed the
;; archive was 'frozen here' outlived the archive by two weeks — documentation that survives
;; what it describes is indistinguishable from correct, from the outside. See DEFECT-LEDGER §8.6.
(interface TalosStageOne_ClientThreeV6
    @doc "Exposes Ouronet Stage One Third Batch of Client Functions \
        \ Modules: SWP are included in the Second Batch\
        \ V2: Added Smart Swap entry points - SWP|CC_SmartSwapWithSlippage and SWP|CC_SmartSwapNoSlippage \
        \ for multi-hop token swaps across the entire pool base using BFS path tracing. \
        \ V3: Issue and fee-target surfaces use SwapperV4.PoolTokens / SwapperV4.FeeSplit (interface bump per versioning rule). \
        \ #34 Phase 8: SWP|C_SmartSwap{With,No}Slippage renamed to SWP|CC_SmartSwap{With,No}Slippage \
        \ (self-searching BFS variant); SWP|C_SmartSwap{With,No}Slippage is reserved for the \
        \ bundle-based, dirty-read-injected variant."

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
    (defun SWP|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun SWP|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer))
    (defun SWP|C_UpdatePendingBrandingLPs (patron:string executor:string swpair:string entity-pos:integer logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun SWP|C_UpgradeBrandingLPs (patron:string executor:string swpair:string entity-pos:integer months:integer))
    ;;
    (defun SWP|C_ChangeOwnership (patron:string executor:string executee:string swpair:string))
    (defun SWP|C_EnableFrozenLP:string (patron:string executor:string swpair:string))
    (defun SWP|C_EnableSleepingLP:string (patron:string executor:string swpair:string))
    ;;Issue
    (defun SWP|C_IssueStable:list (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool))
    (defun SWP|C_IssueStandard:list (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool))
    (defun SWP|C_IssueWeighted:list (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool))
    ;;Management
    (defun SWP|C_ModifyCanChangeOwner (patron:string executor:string swpair:string new-boolean:bool))
    (defun SWP|C_ModifyWeights (patron:string executor:string swpair:string new-weights:[decimal]))
    (defun SWP|C_ToggleAddLiquidity (patron:string executor:string swpair:string toggle:bool))
    (defun SWP|C_ToggleSwapCapability (patron:string executor:string swpair:string toggle:bool))
    (defun SWP|C_ToggleFeeLock (patron:string executor:string swpair:string toggle:bool))
    (defun SWP|C_UpdateAmplifier (patron:string executor:string swpair:string amp:decimal))
    (defun SWP|C_UpdateFee (patron:string executor:string swpair:string new-fee:decimal lp-or-special:bool))
    (defun SWP|C_UpdateSpecialFeeTargets (patron:string executor:string swpair:string targets:[object{SwapperV5.FeeSplit}]))
    ;;Liquidity
    (defun SWP|C_AddLiquidity:string (patron:string executor:string swpair:string input-amounts:[decimal]))
    (defun SWP|C_AddIcedLiquidity:string (patron:string executor:string swpair:string input-amounts:[decimal]))
    (defun SWP|C_AddGlacialLiquidity:string (patron:string executor:string swpair:string input-amounts:[decimal]))
    (defun SWP|C_AddFrozenLiquidity:string (patron:string executor:string swpair:string frozen-dptf:string input-amount:decimal))
    (defun SWP|C_AddSleepingLiquidity:string (patron:string executor:string swpair:string sleeping-dpof:string nonce:integer))
    (defun SWP|C_RemoveLiquidity (patron:string executor:string swpair:string lp-amount:decimal))
    ;;#70L fix: SWP|C_Fuel/SWP|C_Firestarter are real, public functions on the TS01-C3
    ;;module below but were missing from this interface (interface-completeness gap,
    ;;not a security issue — both were still reachable via the concrete module ref).
    (defun SWP|C_Fuel (patron:string executor:string swpair:string input-amounts:[decimal]))
    (defun SWP|C_Firestarter (executor:string))
    ;;Smart Swap
    (defun SWP|CC_SmartSwapWithSlippage (patron:string executor:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage}))
    (defun SWP|CC_SmartSwapNoSlippage (patron:string executor:string input-id:string input-amount:decimal output-id:string))
    ;;#34 Phase 8: bundle-based, dirty-read-injected Smart Swap — built alongside, not
    ;;replacing, SWP|CC_SmartSwap{With,No}Slippage above, for direct gas comparison.
    (defun SWP|C_SmartSwapWithSlippage
        (patron:string executor:string input-id:string input-amount:decimal output-id:string
         slippage-bounds:object{SwapperUsageV4.Slippage} bundle:object{SwapperUsageV4.SmartSwapPathBundle})
    )
    (defun SWP|C_SmartSwapNoSlippage
        (patron:string executor:string input-id:string input-amount:decimal output-id:string
         bundle:object{SwapperUsageV4.SmartSwapPathBundle})
    )
    ;;Swap
    (defun SWP|C_SingleSwapWithSlippage (patron:string executor:string swpair:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage}))
    (defun SWP|C_SingleSwapNoSlippage (patron:string executor:string swpair:string input-id:string input-amount:decimal output-id:string))
    (defun SWP|C_MultiSwapWithSlippage (patron:string executor:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string slippage-bounds:object{SwapperUsageV4.Slippage}))
    (defun SWP|C_MultiSwapNoSlippage (patron:string executor:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string))

)
;;
(module TS01-C3 GOV
    @doc "TALOS Administrator and Client Module for Stage 1"

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements TalosStageOne_ClientThreeV6)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_TS01-C3                            (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|TS01-C1_ADMIN)))
    (defcap GOV|TS01-C1_ADMIN ()                        (enforce-guard GOV|MD_TS01-C3))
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
    (deftable P|T:{OuronetPolicyV2.P|S})                        ;;Key = <policy-name>
    (deftable P|MT:{OuronetPolicyV2.P|MS})                      ;;Key = P|I (module-identity singleton constant)
    ;;{P4}  capabilities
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
        @doc "Talos Summoner Capability"
        true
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
        (with-capability (GOV|TS01-C1_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|TS01-C1_ADMIN)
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
        (with-capability (GOV|TS01-C1_ADMIN)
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
                (ref-P|LIQUID:module{OuronetPolicyV2} LIQUID)
                (ref-P|ORBR:module{OuronetPolicyV2} OUROBOROS)
                (ref-P|SWPT:module{OuronetPolicyV2} SWPT)
                (ref-P|SWP:module{OuronetPolicyV2} SWP)
                (ref-P|SWPI:module{OuronetPolicyV2} SWPI)
                (ref-P|SWPL:module{OuronetPolicyV2} SWPL)
                (ref-P|SWPLC:module{OuronetPolicyV2} SWPLC)
                (ref-P|SWPU:module{OuronetPolicyV2} SWPU)
                (ref-P|TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|IGNIS::P|A_AddIMP mg)
            (ref-P|LIQUID::P|A_AddIMP mg)
            (ref-P|ORBR::P|A_AddIMP mg)
            ;;
            (ref-P|SWPT::P|A_AddIMP mg)
            (ref-P|SWP::P|A_AddIMP mg)
            (ref-P|SWPI::P|A_AddIMP mg)
            (ref-P|SWPL::P|A_AddIMP mg)
            (ref-P|SWPLC::P|A_AddIMP mg)
            (ref-P|SWPU::P|A_AddIMP mg)
            (ref-P|TS01-A::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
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
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;
    ;;  [Swapper_Client]
    (defun SWP|C_UpdatePendingBranding (patron:string executor:string entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        @doc "Updates <pending-branding> for SWPair Token <entity-id> costing 400 IGNIS"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-B|SWP:module{BrandingUsagePrimaryV4} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-B|SWP::C_UpdatePendingBranding patron executor entity-id logo description website social)
                )
            )
        )
    )
    (defun SWP|C_UpgradeBranding (patron:string executor:string entity-id:string months:integer)
        @doc "Similar to its DPTF, DPOF, ATS Variants"
        (with-capability (P|TS)
            (let
                (
                    (ref-B|SWP:module{BrandingUsagePrimaryV4} SWP)
                    (ref-TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                )
                (ref-B|SWP::C_UpgradeBranding patron executor entity-id months)
                (ref-TS01-A::XB_DynamicFuelSTOA)
            )
        )
    )
    (defun SWP|C_UpdatePendingBrandingLPs (patron:string executor:string swpair:string entity-pos:integer logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        @doc "Updates <pending-branding> for SWPair LPs (Native LP, Frozen LP or Sleeping LP) Token <entity-id> costing 200 IGNIS \
            \ <entity-pos> 1 = LP Token will be used \
            \ <entity-pos> 2 = Frozen-LP Token will be used \
            \ <entity-pos> 3 = Sleeping-LP Token will be used"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-B|SWPLC:module{BrandingUsageSecondaryV4} SWPLC)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-B|SWPLC::C_UpdatePendingBrandingLPs patron executor swpair entity-pos logo description website social)
                )
            )
        )
    )
    (defun SWP|C_UpgradeBrandingLPs (patron:string executor:string swpair:string entity-pos:integer months:integer)
        @doc "Similar to its DPTF, DPOF, ATS SWP Variants, but for SWPair LPs"
        (with-capability (P|TS)
            (let
                (
                    (ref-B|SWPLC:module{BrandingUsageSecondaryV4} SWPLC)
                    (ref-TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                )
                (ref-B|SWPLC::C_UpgradeBrandingLPs patron executor swpair entity-pos months)
                (ref-TS01-A::XB_DynamicFuelSTOA)
            )
        )
    )
    (defun SWP|C_ChangeOwnership (patron:string executor:string executee:string swpair:string)
        @doc "Changes Ownership of an SWPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWP::C_ChangeOwnership patron executor executee swpair)
                )
                (format "Succesfully changed ownership for SWP-Pair {}" [swpair])
            )
        )
    )
    (defun SWP|C_EnableFrozenLP:string (patron:string executor:string swpair:string)
        @doc "Enables the posibility of using Frozen Tokens to add Liquidity for an SWPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                    ;;
                    (lp-id:string (ref-SWP::UR_TokenLP swpair))
                    (current-frozen-link:string (ref-DPTF::UR_Frozen lp-id))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWP::C_EnableFrozenLP patron executor swpair)
                    )
                    (issued-frozen-lp-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (if (= current-frozen-link BAR)
                    (do
                        (ref-TS01-A::XB_DynamicFuelSTOA)
                        (format "Succesfully Issued Frozen LP {} and enabled Frozen LP Functionality on SWP-Pair {}" [issued-frozen-lp-id swpair])
                    )
                    (format 
                        "Succesfully enabled Frozen LP Functionality on SWP-Pair {}, without issuing a Frozen LP, as it allready exists with id {}" 
                        [swpair current-frozen-link]
                    )
                )
            )
        )
    )
    (defun SWP|C_EnableSleepingLP:string (patron:string executor:string swpair:string)
        @doc "Enables the posibility of using Sleeping Tokens to add Liquidity for an SWPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                    ;;
                    (lp-id:string (ref-SWP::UR_TokenLP swpair))
                    (current-sleeping-link:string (ref-DPTF::UR_Sleeping lp-id))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWP::C_EnableSleepingLP patron executor swpair)
                    )
                    (issued-sleeping-lp-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (if (= current-sleeping-link BAR)
                    (do
                        (ref-TS01-A::XB_DynamicFuelSTOA)
                        (format "Succesfully Issued Sleeping LP {} and enabled Frozen LP Functionality on SWP-Pair {}" [issued-sleeping-lp-id swpair])
                    )
                    (format 
                        "Succesfully enabled Sleeping LP Functionality on SWP-Pair {}, without issuing a Frozen LP, as it allready exists with id {}" 
                        [swpair current-sleeping-link]
                    )
                )
            )
        )
    )
    (defun SWP|C_IssueStable:list (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool)
        @doc "Issues a Stable Liquidity Pool. First Token in the liquidity Pool must have a connection to a principal Token \
            \ Stable Pools have the S designation. \
            \ Stable Pools can be created with up to 7 Tokens, and have by design equal weighting. \
            \ The <p> boolean defines if The Pool is a Principal Pools. \
            \ Principal Pools are always on, and cant be disabled by low-liquidity."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                    (ref-SWP:module{SwapperV5} SWP)
                    (weights:[decimal] (make-list (length pool-tokens) 1.0))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPI::C_Issue patron executor pool-tokens fee-lp weights amp p)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                ;;THE POOL'S STOA VALUE IS WRITTEN AT ISSUANCE, and before 2026-12-20 it was
                ;;not -- `SWP|Pairs.stoa-value` says so in its own schema comment, "0.0 at
                ;;issue". Every OTHER mutation maintains it: `C_Fuel`, all five `Add*Liquidity`,
                ;;`RemoveLiquidity`, `Firestarter` and the swaps each end on this exact line.
                ;;Issuance is the one path that CREATES a pool, and it was the only one that
                ;;left the field behind -- because WSTOA worth was added later and every site
                ;;that maintains it was written for a pool that already existed.
                ;;
                ;;THE POOL IS NOT WORTHLESS, THE FIELD WAS JUST NEVER WRITTEN. Measured on a
                ;;freshly issued OURO/WSTOA pair: reserves [100.0 100.0], `URC_PoolValue` ->
                ;;1819.217382956400000000000000, stored `stoa-value` -> 0.0.
                ;;
                ;;WHAT IT BREAKS WHEN IT IS ZERO. `RPS::URC_ResolveScoreEntityGhostWeight` reads
                ;;this field for an LP farm, and `URC_InjectDenominator` makes the sum of those
                ;;weights the DENOMINATOR of the farm's reward split. So enrolment enforces
                ;;`(> ghost-weight 0.0)` -- a zero-weight member would earn nothing and, as the
                ;;only member, divide by zero. A pool therefore could not be offered to a farm
                ;;until something else happened to it first, which no caller could be expected
                ;;to deduce from "Farm triplet: lp-denominator and ghost weight required".
                ;;
                ;;SAFE BEFORE ANYTHING HAS TRADED, which is the whole reason it can go here:
                ;;`URC_PoolValue` branches on `URC_LpCapacity = 0.0` and values the pool from
                ;;`UR_PoolGenesisSupplies`/`UR_GenesisWeigths` instead. It was written to value a
                ;;pool that has never traded.
                ;;
                ;;AND SAFE WITH NO ROUTE TO WSTOA, which is what makes it safe at GENESIS. The
                ;;first pool on a fresh chain has nothing to be valued against: `URC_WorthWSTOA`
                ;;returns `amount` directly for WSTOA itself, guards the OURO branch on
                ;;`(!= (UR_PrimordialPool) BAR)`, and otherwise falls back to a graph search
                ;;whose empty result is `0.0` -- `(if (= (length ovs) 0) 0.0 ...)`. It cannot
                ;;abort, so an unvaluable pool writes 0.0 and behaves exactly as it does today.
                ;;Ordering is therefore unchanged: the primordial pool still comes first, and
                ;;every pool after it values through the graph it anchors.
                ;;
                ;;LAST, AFTER `XB_DynamicFuelSTOA`, deliberately. That call can move STOA through
                ;;pools, so a value written before it would be a figure the transaction then
                ;;invalidated. The other nine sites have no such neighbour and read as collect->
                ;;update; here the rule that matters is that the stored value is the one true at
                ;;the END of the transaction.
                (let ((swpair:string (at 0 (at "output" ico))))
                    (ref-SWP::XE_UpdateStoaValue swpair
                        (at 0 (ref-SWPI::URC_PoolValue swpair))))
                (at "output" ico)
            )
        )
    )
    (defun SWP|C_IssueStandard:list (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool)
        @doc "Issues a Standard, Constant Product Pool. \
            \ Constant Product Pools have the P Designation, and they are by design equal weigthed \
            \ Can also be created with up to 7 Tokens, also the <p> boolean determines if its a Principal Pool or not \
            \ The First Token must be a Principal Token \
            \ \
            \ Executor: ENFORCED INDIRECTLY, one line below. This function is a thin alias -- it \
            \ delegates the whole operation to its SIBLING SWP|C_IssueStable with the amplifier \
            \ pinned to -1.0, and that sibling forwards <executor> to SWPI::C_Issue, where the \
            \ proof lives (XE_IssueWrite -> TFT::C_MultiTransfer, named in SWPI::C_Issue's own \
            \ @doc). \
            \ \
            \ The route has to be written down because the delegation is SAME-MODULE: \
            \ _executorenforced's FORWARDED branch matches `ref-X::` hand-offs, which is correct \
            \ -- a foreign module is what would do the proving, and the tool can go and look. An \
            \ internal hop proves nothing by itself. \
            \ (patron/executor canon 2.2, indirect route named, 2026-09-22.)"
        (SWP|C_IssueStable patron executor pool-tokens fee-lp -1.0 p)
    )
    (defun SWP|C_IssueWeighted:list (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool)
        @doc "Issues a Weigthed Constant Liquidity Pool \
            \ Weigthed Pools have the W Designation, and the weights can be changed at will. \
            \ Can also be created with up to 7 Tokens, <p> boolean determines if its a Principal Pool or not \
            \ The First Token must also be a Principal Token"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPI::C_Issue patron executor pool-tokens fee-lp weights -1.0 p)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                ;;THE POOL'S STOA VALUE IS WRITTEN AT ISSUANCE. The reasoning -- why issuance
                ;;was the one mutation of ten that never wrote it, what a 0.0 breaks in LP-farm
                ;;enrolment, why it is safe before anything has traded AND at genesis, and why
                ;;this goes LAST after XB_DynamicFuelSTOA -- is written out ONCE, at the
                ;;sibling SWP|C_IssueStable above. Deliberately not repeated: a 40-line
                ;;rationale duplicated verbatim in two adjacent functions is a thing that
                ;;drifts, and the two sites are the same decision, not two decisions.
                ;;(PureV75, 2026-12-20.)
                (let ((swpair:string (at 0 (at "output" ico))))
                    (ref-SWP::XE_UpdateStoaValue swpair
                        (at 0 (ref-SWPI::URC_PoolValue swpair))))
                (at "output" ico)
            )
        )
    )
    (defun SWP|C_ModifyCanChangeOwner (patron:string executor:string swpair:string new-boolean:bool)
        @doc "Modifies the <can-change-owner> parameter of an SWPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWP::C_ModifyCanChangeOwner patron executor swpair new-boolean)
                )
                (format "Succesfully updated SWP-Pair {} <can-change-owner> Parameter" [swpair])
            )
        )
    )
    (defun SWP|C_ModifyWeights (patron:string executor:string swpair:string new-weights:[decimal])
        @doc "Modify weights for an SWPair. Works only for W Pools"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWP::C_ModifyWeights patron executor swpair new-weights)
                )
                (format "Succesfully updated SWP-Pair {} Weigths Parameter" [swpair])
            )
        )
    )
    (defun SWP|C_ToggleAddLiquidity (patron:string executor:string swpair:string toggle:bool)
        @doc "Toggle on or off the Functionality of adding liquidity for an <swpair> \
            \ When <toggle> is <true>, ensures required Mint, Burn, Transfer Roles are set, if not, set them. \
            \ The Roles are: \
            \ Mint and Burn Roles for LP Token (requires LP Token Ownership) \
            \ Fee Exemption Roles for all Tokens of an S-Pool, or \
            \ for all Tokens of a W- or P-Pool, except its first Token (which is principal) \
            \ Roles are needed to SWP|SC_NAME \
            \ \
            \ Requires <swpair> ownership"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWPLC::C_ToggleAddLiquidity patron executor swpair toggle)
                )
                (format "Succesfully toggled Liquidity Provisioning for SWP-Pair {}" [swpair])
            )
        )
    )
    (defun SWP|C_ToggleSwapCapability (patron:string executor:string swpair:string toggle:bool)
        @doc "Toggle on or off the Functionality of swapping for an <swpair> \
            \ When <toggle> is <true>, same setup for roles is executed as for <SWP|C_ToggleAddLiquidity> \
            \ \
            \ <On> Toggle can only be executed is <swpair> surpasses <(ref-SWP::UR_InactiveLimit)> \
            \ \
            \ Requires <swpair> ownership"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWPU::C_ToggleSwapCapability patron executor swpair toggle)
                )
                (format "Succesfully toggled Swap Capability for SWP-Pair {}" [swpair])
            )
        )
    )
    (defun SWP|C_ToggleFeeLock (patron:string executor:string swpair:string toggle:bool)
        @doc "Locks the SPWPair fees in place. Modifying the SWPair fees requires them to be unlocked \
            \ Unlocking costs STOA and is financially discouraged"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-TS01-A:module{TalosStageOne_AdminV3} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWP::C_ToggleFeeLock patron executor swpair toggle)
                    )
                    (collect:bool (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XE_ConditionalFuelSTOA collect)
                (format "Succesfully toggled the Fee Lock for the SWP-Pair {}" [swpair])
            )
        )
    )
    (defun SWP|C_UpdateAmplifier (patron:string executor:string swpair:string amp:decimal)
        @doc "Updates Amplifier Value; Only works on S-Pools (Stable Pools)"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWP::C_UpdateAmplifier patron executor swpair amp)
                )
                (format "Succesfully updated SWP-Pair {} Amplifier Parameter" [swpair])
            )
        )
    )
    (defun SWP|C_UpdateFee (patron:string executor:string swpair:string new-fee:decimal lp-or-special:bool)
        @doc "Updates Fees Values for an SWPair \
            \ The <lp-or-special> boolean defines whether its the LP-Fee or Special-Fee that is changed \
            \ THe LP Fee is the amount of Swap Output kept by the Liquidity Pool, increasing the Value of its LP Token(s) \
            \ The Special-Fee is the Fee that is collected to the Special-Fee-Targets \
            \ The Fee must be between 0.0001 - 320.0 (promile, that would be 32%) \
            \ When <liquid-boost>, an universal SWP Parameter (that can be set only by the admin) is set to true \
            \   an amount equal to the LP-Fee is also used to boost the Liquid Stoa Index \
            \   which is why the fee must be capped at close a third of 100% (320 promile in this case)"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWP::C_UpdateFee patron executor swpair new-fee lp-or-special)
                )
                (format "Succesfully updated SWP-Pair {} Fees" [swpair])
            )
        )
    )
    (defun SWP|C_UpdateSpecialFeeTargets (patron:string executor:string swpair:string targets:[object{SwapperV5.FeeSplit}])
        @doc "Updates the Special Fee Targets, along with their Split, for an SWPair"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWP::C_UpdateSpecialFeeTargets patron executor swpair targets)
                )
                (format "Succesfully updated SWP-Pair {} Special Fee Targets" [swpair])
            )
        )
    )
    ;;
    (defun SWP|C_Fuel
        (patron:string executor:string swpair:string input-amounts:[decimal])
        @doc "Fuels the <swpair> with <input-amounts> of Tokens. \
            \ Must contain values for all pool tokens, with zero for Tokens that arent used \
            \ Fueling increases Liquidity without issuing LP, therefore increasing LP Value"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SWPLC::C_Fuel patron executor swpair input-amounts true true)
                )
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Succesfully fueled SWP-Pair {} with Token Amounts {}" [swpair input-amounts])
            )
        )
    )
    (defun SWP|C_AddLiquidity:string (patron:string executor:string swpair:string input-amounts:[decimal])
        @doc "Adds Liquidity using <input-amounts> on <swpair>, in its default Standard Mode. \
            \ Must Contain 0.0 for Tokens not used; Pool Token Order must be followed for desired <input-amounts> \
            \ 1000 IGNIS Flat Fee Cost for adding liquidity to deincentivize addition of small values \
            \ \
            \ Liquidity can also be added on a completely empty pool, \
            \ if no asymetric liquidity exists in the <input-amounts> \
            \ In this case, the original Token Ratios are used, the SWPair was created with. \
            \ \
            \ DEFAULT MODE \
            \ \
            \ If Asymmetric LP is detected, further IGNIS costs are enforced \
            \ <ignis-gaseous-tax>, <deficit-ignis-tax>, <boost-ignis-tax> \
            \ Also a specific quantity of LP is relinquished as <fuel-lp-tax>"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPLC::STOA-PID|C_AddStandardLiquidity patron executor swpair input-amounts stoa-pid)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Generated {} Native LP Tokens for Swpair {}"
                    [(at 0 (at "output" ico)) swpair]
                )
            )
        )
    )
    (defun SWP|C_AddIcedLiquidity:string (patron:string executor:string swpair:string input-amounts:[decimal])
        @doc "Same as <SWP|C_AddLiquidity>, but using ICED Mode \
            \ \
            \ ICED MODE \
            \ Returns a part of the <asymmetric-lp-amount> as Frozen LP \
            \ <Swpair> must be enabled for Frozen LP for this feature \
            \ Only works when asymetric-liquidity exists in <input-amounts> \
            \ if <input-amounts> have balanced-liquidity, Native LP is returned for it \
            \ \
            \ In ICED MODE, only the IGNIS <ignis-gaseous-tax> is paid \
            \ Therefore the <asymmetric-lp-fee-amount> is returned as native LP \
            \ While the rest of the <asymmetric-lp-amount> is returned as Frozen LP"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPLC::STOA-PID|C_AddIcedLiquidity patron executor swpair input-amounts stoa-pid)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Generated {} Native and {} Frozen LP Tokens for Swpair {}"
                    [(at 0 (at "output" ico)) (at 1 (at "output" ico)) swpair]
                )
            )
        )
    )
    (defun SWP|C_AddGlacialLiquidity:string (patron:string executor:string swpair:string input-amounts:[decimal])
        @doc "Same as <SWP|C_AddLiquidity>, but using GLACIAL Mode \
            \ \
            \ GLACIAL MODE \
            \ Returns all of the <asymmetric-lp-amount> as Frozen LP \
            \ <Swpair> must be enabled for Frozen LP for this feature \
            \ Only works when asymetric-liquidity exists in <input-amounts> \
            \ if <input-amounts> have balanced-liquidity, Native LP is returned for it \
            \ \
            \ In GLACIAL MODE, no further IGNIS taxes are paid"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPLC::STOA-PID|C_AddGlacialLiquidity patron executor swpair input-amounts stoa-pid)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Generated {} Native and {} Frozen LP Tokens for Swpair {}"
                    [(at 0 (at "output" ico)) (at 1 (at "output" ico)) swpair]
                )
            )
        )
    )
    (defun SWP|C_AddFrozenLiquidity:string (patron:string executor:string swpair:string frozen-dptf:string input-amount:decimal)
        @doc "Adds Liquidity using a single <input-amount> of a single <frozen-dptf> \
            \ Since this is an asymetric-liquidity-amount, it is bound by max. deviation rules \
            \ 1000 IGNIS Flat Fee Cost for adding liquidity. \
            \ \
            \ FROZEN MODE \
            \ Returns all LP Tokens as Frozen LP Tokens \
            \ <Swpair> must be enabled for Frozen LP for this feature \
            \ Also, a frozen link for one of the <swpair> Pool Tokens must have been previously created."
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPLC::STOA-PID|C_AddFrozenLiquidity patron executor swpair frozen-dptf input-amount stoa-pid)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Generated {} Frozen LP Tokens for Swpair {}"
                    [(at 0 (at "output" ico)) swpair]
                )
            )
        )
    )
    (defun SWP|C_AddSleepingLiquidity:string (patron:string executor:string swpair:string sleeping-dpof:string nonce:integer)
        @doc "Adds Liquidity using a single <input-amount> of a single <sleeping-dpof> \
        \ Since this is an asymetric-liquidity-amount, it is bound by max. deviation rules \
        \ 1000 IGNIS Flat Fee Cost for adding liquidity. \
        \ \
        \ SLEEPING MODE \
        \ Returns all LP Tokens as Sleeping LP tokens \
        \ <Swpair> must be enabled for Sleeping LP for this feature \
        \ Also, a sleeping link for one of the <swpair> Pool Tokens must have been previously created."
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPLC::STOA-PID|C_AddSleepingLiquidity patron executor swpair sleeping-dpof nonce stoa-pid)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Generated {} Leeping LP Tokens for Swpair {}"
                    [(at 0 (at "output" ico)) swpair]
                )  
            )
        )
    )
    (defun SWP|C_RemoveLiquidity (patron:string executor:string swpair:string lp-amount:decimal)
        @doc "Removes <swpair> Liquidity using <lp-amount> of LP Tokens \
            \ Always returns all Pool Tokens at current Pool Token Ratio \
            \ Removing Liquidty complety leaving the pool exactly empty (0.0 tokens) is fully supported"
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPLC::C_RemoveLiquidity patron executor swpair lp-amount)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Removed {} LP Tokens from SWP-Pair {}, yielding {} of all Pool Tokens" [lp-amount swpair (at "output" ico)])
            )
        )
    )
    ;;Swaps
    (defun SWP|C_Firestarter (executor:string)
        @doc "Makes IGNIS for <executor> using 10 native Stoas"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                    (ref-ORBR:module{OuroborosV4} OUROBOROS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    ;;
                    (ouro:string (ref-DALOS::UR_OuroborosID))
                    (ignis:string (ref-DALOS::UR_IgnisID))
                    (primordial:string (ref-SWP::UR_PrimordialPool))
                    (fire-starter-ignis:decimal (ref-DPTF::UR_AccountSupply ignis executor))
                    (fire-starter-ouro:decimal (ref-DPTF::UR_AccountSupply ouro executor))
                )
                (enforce
                    (fold (and) true
                        [
                            (< fire-starter-ouro 1.0)
                            (>= fire-starter-ouro 0.0)
                            (< fire-starter-ignis 100.0)
                        ]
                    )
                    "Only empty or allmost empty Ouronet Accounts can firestart"
                )
                (let
                    (
                        (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                        (wstoa:string (ref-DALOS::UR_WrappedStoaID))
                        (ref-SWPI:module{SwapperIssueV5} SWPI)
                        (ico1:object{IgnisCollectorV4.OutputCumulator}
                            (ref-LIQUID::C_WrapStoa executor executor 10.0)
                        )
                        (slippage-bounds:object{SwapperUsageV4.Slippage}
                            (ref-SWPU::UDC_SpawnSlippageBounds primordial [wstoa] [10.0] ouro -1.0)
                        )
                        (ico2:object{IgnisCollectorV4.OutputCumulator}
                            (ref-SWPU::C_Swap 
                                executor executor primordial [wstoa] [10.0] ouro 
                                -1.0 stoa-pid slippage-bounds
                            )
                        )
                        (gained-ouro:decimal (at 0 (at "output" ico2)))
                        (ico3:object{IgnisCollectorV4.OutputCumulator}
                            (ref-ORBR::C_SublimateV2 executor executor gained-ouro)
                        )
                    )
                    (ref-SWP::XE_UpdateStoaValue primordial (at 0 (ref-SWPI::URC_PoolValue primordial)))
                    (format "Used 10 native STOA to generate {} IGNIS with no IGNIS Costs!" [(at 0 (at "output" ico3))])              
                )
            )
        )
    )
    (defun SWP|CC_SmartSwapWithSlippage
        (
            patron:string
            executor:string
            input-id:string
            input-amount:decimal
            output-id:string
            slippage-bounds:object{SwapperUsageV4.Slippage}
        )
        @doc "Executes a Smart Swap from <input-id> to <output-id> with slippage protection. \
            \ Path is traced automatically via BFS across all pool bases. \
            \ #34 Phase 8: renamed from SWP|C_SmartSwapWithSlippage. \
            \ #65bL Phase 4 fix: the STOA-repricing loop below (one URC_PoolValue call \
            \ per distinct pool touched) now fetches the whole topology's raw graph \
            \ ONCE via URC_PoolValueFromRaw's shared <raw-graph>, instead of each \
            \ pool's own URC_PoolValue call independently re-reading and rebuilding \
            \ it. Safe per SWPT::UC_MakeGraphNodes being input/output-independent — \
            \ one fetch against the full <all-swpairs> universe covers every distinct \
            \ pool's own first-token->WSTOA query, not just the one it happened to be \
            \ fetched for (see URCx_HopperFromRaw's own doc). \
            \ #65bL Phase 7 fix: also builds the [GraphNode] graph itself \
            \ (SWPT::UC_MakeGraphFromRaw) ONCE, alongside <raw-graph> — every \
            \ URC_PoolValueFromGraph call below now reuses that same built graph \
            \ instead of each one independently re-deriving it from <raw-graph> \
            \ (a linear scan per node in the whole topology), same reasoning one \
            \ layer deeper (see URC_HopperFromGraph's own doc)."
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (ref-SWPT:module{SwapTracerV4} SWPT)
                    (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage:decimal (at "slippage-percent" slippage-bounds))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPU::CC_SmartSwap
                            patron executor input-id input-amount output-id
                            slippage stoa-pid slippage-bounds
                        )
                    )
                    (out:list (at "output" ico))
                    ;;#27M/M13 fix: removed the dead `path-edges` binding that used to
                    ;;shadow-recompute this via a fresh `URC_Hopper` BFS call (unused here —
                    ;;this loop already correctly used <at 3 out>, the swap's own recorded
                    ;;`distinct-edges`). Pure gas cleanup, no behavior change.
                    ;;
                    ;;#65bL Phase 4: fetched ONCE, shared across every distinct pool
                    ;;below — this is TOPOLOGY only (SWPT|Graph), unaffected by the
                    ;;swap's own reserve changes, so nothing depends on fetching it
                    ;;before or after the swap. Each pool's own reserve-dependent reads
                    ;;still happen live, inside the loop, per pool, as before.
                    (all-swpairs:[string] (ref-SWP::URC_Swpairs))
                    (all-nodes:[string] (ref-U|SWP::UC_MakeGraphNodes BAR BAR all-swpairs))
                    (raw-graph:[object{SwapTracerV4.RawGraphNode}] (ref-SWPT::URC_FetchRawGraph all-nodes))
                    ;;#65bL Phase 7: built ONCE here too — every URC_PoolValueFromGraph
                    ;;call below reused to share the graph-BUILD step, not just the raw
                    ;;read Phase 4 already shared. See URC_HopperFromGraph's own doc.
                    (graph:[object{BreadthFirstSearchV2.GraphNode}]
                        (ref-SWPT::UC_MakeGraphFromRaw BAR BAR all-swpairs raw-graph)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (map
                    (lambda (sp:string)
                        (ref-SWP::XE_UpdateStoaValue sp (at 0 (ref-SWPI::URC_PoolValueFromGraph sp graph)))
                    )
                    ;;G-46: `SWPU`'s slippage floor SOFT-FAILS -- it RETURNS a 1-element cumulator
                    ;;carrying the exceed-message rather than raising. The success arm returns 4
                    ;;elements. Indexing `(at 3 out)` unconditionally therefore turned every refused
                    ;;swap into `Array index out of bounds. Length (1), Index (3)`, destroying the
                    ;;message the guard had already built. The bundle twins have always carried this
                    ;;guard (see C_SmartSwapWithSlippage); the self-searching CC_ twins never got it.
                    ;;Applied to the NoSlippage variant too: its floor branch is unreachable today
                    ;;(the wrapper hardcodes slippage = -1.0), but its bundle twin guards it anyway,
                    ;;and an unreachable branch is what a later change makes reachable.
                    (if (= (length out) 4) (at 3 out) [])
                )
                (if (= (length out) 4)
                    (format "Succesfully smart-swapped {} {} to {} {} via {} Swaps over {} Pools" [input-amount input-id (at 0 out) output-id (at 1 out) (at 2 out)])
                    (format "Smart Swap not executed: {}" [(at 0 out)])
                )
            )
        )
    )
    (defun SWP|CC_SmartSwapNoSlippage
        (
            patron:string
            executor:string
            input-id:string
            input-amount:decimal
            output-id:string
        )
        @doc "Executes a Smart Swap from <input-id> to <output-id> without slippage protection. \
            \ Path is traced automatically via BFS across all pool bases. \
            \ #34 Phase 8: renamed from SWP|C_SmartSwapNoSlippage. \
            \ #65bL Phase 4/7 fix: see SWP|CC_SmartSwapWithSlippage's own doc — same \
            \ shared-raw-graph/shared-graph-build STOA-repricing-loop fixes, \
            \ mirrored here."
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (ref-SWPT:module{SwapTracerV4} SWPT)
                    (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage-bounds:object{SwapperUsageV4.Slippage}
                        (ref-SWPU::UDC_SpawnSmartSwapSlippageBounds input-id input-amount output-id -1.0)
                    )
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPU::CC_SmartSwap
                            patron executor input-id input-amount output-id
                            -1.0 stoa-pid slippage-bounds
                        )
                    )
                    (out:list (at "output" ico))
                    ;;#27M/M13 fix: was a post-swap `URC_Hopper` BFS recompute (`path-edges`)
                    ;;used to pick which pools get refreshed below — wrong, because it re-runs
                    ;;BFS against reserves the swap itself just mutated, so it can pick a
                    ;;different route than the one actually swapped (missed/stale refreshes,
                    ;;or spurious refreshes of untouched pools). Fixed to use <at 3 out>, the
                    ;;`distinct-edges` list XI_SmartSwap already recorded as the real traversed
                    ;;pools (19_SWPU.pact XI_SmartSwap) — matches SmartSwapWithSlippage's
                    ;;(already-correct) pattern above.
                    ;;
                    ;;#65bL Phase 4: fetched ONCE, shared across every distinct pool
                    ;;below — this is TOPOLOGY only (SWPT|Graph), unaffected by the
                    ;;swap's own reserve changes, so nothing depends on fetching it
                    ;;before or after the swap. Each pool's own reserve-dependent reads
                    ;;still happen live, inside the loop, per pool, as before.
                    (all-swpairs:[string] (ref-SWP::URC_Swpairs))
                    (all-nodes:[string] (ref-U|SWP::UC_MakeGraphNodes BAR BAR all-swpairs))
                    (raw-graph:[object{SwapTracerV4.RawGraphNode}] (ref-SWPT::URC_FetchRawGraph all-nodes))
                    ;;#65bL Phase 7: built ONCE here too — every URC_PoolValueFromGraph
                    ;;call below reused to share the graph-BUILD step, not just the raw
                    ;;read Phase 4 already shared. See URC_HopperFromGraph's own doc.
                    (graph:[object{BreadthFirstSearchV2.GraphNode}]
                        (ref-SWPT::UC_MakeGraphFromRaw BAR BAR all-swpairs raw-graph)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (map
                    (lambda (sp:string)
                        (ref-SWP::XE_UpdateStoaValue sp (at 0 (ref-SWPI::URC_PoolValueFromGraph sp graph)))
                    )
                    ;;G-46: `SWPU`'s slippage floor SOFT-FAILS -- it RETURNS a 1-element cumulator
                    ;;carrying the exceed-message rather than raising. The success arm returns 4
                    ;;elements. Indexing `(at 3 out)` unconditionally therefore turned every refused
                    ;;swap into `Array index out of bounds. Length (1), Index (3)`, destroying the
                    ;;message the guard had already built. The bundle twins have always carried this
                    ;;guard (see C_SmartSwapWithSlippage); the self-searching CC_ twins never got it.
                    ;;Applied to the NoSlippage variant too: its floor branch is unreachable today
                    ;;(the wrapper hardcodes slippage = -1.0), but its bundle twin guards it anyway,
                    ;;and an unreachable branch is what a later change makes reachable.
                    (if (= (length out) 4) (at 3 out) [])
                )
                (if (= (length out) 4)
                    (format "Succesfully smart-swapped {} {} to {} {} via {} Swaps over {} Pools" [input-amount input-id (at 0 out) output-id (at 1 out) (at 2 out)])
                    (format "Smart Swap not executed: {}" [(at 0 out)])
                )
            )
        )
    )
    (defun SWP|C_SmartSwapWithSlippage
        (
            patron:string
            executor:string
            input-id:string
            input-amount:decimal
            output-id:string
            slippage-bounds:object{SwapperUsageV4.Slippage}
            bundle:object{SwapperUsageV4.SmartSwapPathBundle}
        )
        @doc "#34 Phase 8: bundle-based Smart Swap with slippage protection — the route, \
            \ boost-path and stoa-paths are all supplied by <bundle> (assembled \
            \ client-side via dirty reads, HANDOFF doc P3.7), zero internal searching. \
            \ P3.4's dumb-writer: <stoa-results> (precomputed by \
            \ SWPU::URC_ComputeStoaValueResults inside SWPU::C_SmartSwap) is mapped \
            \ straight into XE_UpdateStoaValue below — no URC_PoolValue re-derivation \
            \ at the Talos layer at all, unlike SWP|CC_SmartSwapWithSlippage above."
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage:decimal (at "slippage-percent" slippage-bounds))
                    (result:list
                        (ref-SWPU::C_SmartSwap
                            patron executor input-id input-amount output-id
                            slippage stoa-pid slippage-bounds bundle
                        )
                    )
                    (ico:object{IgnisCollectorV4.OutputCumulator} (at 0 result))
                    (stoa-results:list (at 1 result))
                    (out:list (at "output" ico))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (map
                    (lambda (pv:object) (ref-SWP::XE_UpdateStoaValue (at "pool" pv) (at "stoa-value" pv)))
                    stoa-results
                )
                (if (= (length out) 4)
                    (format "Succesfully smart-swapped {} {} to {} {} via {} Swaps over {} Pools" [input-amount input-id (at 0 out) output-id (at 1 out) (at 2 out)])
                    (format "Smart Swap not executed: {}" [(at 0 out)])
                )
            )
        )
    )
    (defun SWP|C_SmartSwapNoSlippage
        (
            patron:string
            executor:string
            input-id:string
            input-amount:decimal
            output-id:string
            bundle:object{SwapperUsageV4.SmartSwapPathBundle}
        )
        @doc "#34 Phase 8: bundle-based Smart Swap without slippage protection. Unlike \
            \ SWP|CC_SmartSwapNoSlippage above, the dummy slippage-bounds object is built \
            \ via SWPU::UDC_Slippage directly (not UDC_SpawnSmartSwapSlippageBounds, \
            \ which itself performs a live URC_HopperActive search — defeating the whole \
            \ point of the bundle-based path)."
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage-bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_Slippage 0.0 0 0.0))
                    (result:list
                        (ref-SWPU::C_SmartSwap
                            patron executor input-id input-amount output-id
                            -1.0 stoa-pid slippage-bounds bundle
                        )
                    )
                    (ico:object{IgnisCollectorV4.OutputCumulator} (at 0 result))
                    (stoa-results:list (at 1 result))
                    (out:list (at "output" ico))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (map
                    (lambda (pv:object) (ref-SWP::XE_UpdateStoaValue (at "pool" pv) (at "stoa-value" pv)))
                    stoa-results
                )
                (if (= (length out) 4)
                    (format "Succesfully smart-swapped {} {} to {} {} via {} Swaps over {} Pools" [input-amount input-id (at 0 out) output-id (at 1 out) (at 2 out)])
                    (format "Smart Swap not executed: {}" [(at 0 out)])
                )
            )
        )
    )
    (defun SWP|C_SingleSwapWithSlippage
        (
            patron:string
            executor:string
            swpair:string
            input-id:string
            input-amount:decimal
            output-id:string
            slippage-bounds:object{SwapperUsageV4.Slippage}
        )
        @doc "Executes A Swap from <input-id> with <input-amount> to <output-id> with <slippage>"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage:decimal (at "slippage-percent" slippage-bounds))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPU::C_Swap 
                            patron executor swpair [input-id] [input-amount] output-id 
                            slippage stoa-pid slippage-bounds
                        )
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                ;;G-47: the refusal payload is ALSO one element here, so `(at 0 ...)` does not
                ;;fault -- it silently interpolates the exceed-message into a sentence that starts
                ;;"Succesfully swapped". The transaction commits, the swap @event has already fired
                ;;(it sits on the `with-capability`, ahead of the floor check), and nothing moved.
                ;;Length cannot discriminate: success is `[o-id-netto]` (a decimal), refusal is
                ;;`[exceed-message]` (a string). The TYPE is the only thing that differs.
                (if (= (typeof (at 0 (at "output" ico))) "string")
                    (format "Swap not executed: {}" [(at 0 (at "output" ico))])
                    (format "Succesfully swapped input(s) to {} {}" [(at 0 (at "output" ico)) output-id])
                )
            )
        )
    )
    (defun SWP|C_SingleSwapNoSlippage
        (
            patron:string
            executor:string
            swpair:string
            input-id:string
            input-amount:decimal
            output-id:string
        )
        @doc "Executes A Swap from <input-id> with <input-amount> to <output-id> without slippage"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage-bounds:object{SwapperUsageV4.Slippage}
                        (ref-SWPU::UDC_SpawnSlippageBounds swpair [input-id] [input-amount] output-id -1.0)
                    )
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPU::C_Swap 
                            patron executor swpair [input-id] [input-amount] output-id 
                            -1.0 stoa-pid slippage-bounds
                        )
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Succesfully swapped input(s) to {} {}" [(at 0 (at "output" ico)) output-id])
            )
        )
    )
    (defun SWP|C_MultiSwapWithSlippage
        (
            patron:string
            executor:string
            swpair:string
            input-ids:[string]
            input-amounts:[decimal]
            output-id:string
            slippage-bounds:object{SwapperUsageV4.Slippage}
        )
        @doc "Executes A Swap from <input-ids> with <input-amounts> to <output-id> with <slippage>"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage:decimal (at "slippage-percent" slippage-bounds))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPU::C_Swap 
                            patron executor swpair input-ids input-amounts output-id 
                            slippage stoa-pid slippage-bounds
                        )
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                ;;G-47: the refusal payload is ALSO one element here, so `(at 0 ...)` does not
                ;;fault -- it silently interpolates the exceed-message into a sentence that starts
                ;;"Succesfully swapped". The transaction commits, the swap @event has already fired
                ;;(it sits on the `with-capability`, ahead of the floor check), and nothing moved.
                ;;Length cannot discriminate: success is `[o-id-netto]` (a decimal), refusal is
                ;;`[exceed-message]` (a string). The TYPE is the only thing that differs.
                (if (= (typeof (at 0 (at "output" ico))) "string")
                    (format "Swap not executed: {}" [(at 0 (at "output" ico))])
                    (format "Succesfully swapped input(s) to {} {}" [(at 0 (at "output" ico)) output-id])
                )
            )
        )
    )
    (defun SWP|C_MultiSwapNoSlippage
        (
            patron:string
            executor:string
            swpair:string
            input-ids:[string]
            input-amounts:[decimal]
            output-id:string
        )
        @doc "Executes A Swap from <input-id> with <input-amount> to <output-id> without slippage"
        (with-capability (P|TS)
            (let
                (
                    (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (ref-SWPU:module{SwapperUsageV4} SWPU)
                    (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                    (slippage-bounds:object{SwapperUsageV4.Slippage}
                        (ref-SWPU::UDC_SpawnSlippageBounds swpair input-ids input-amounts output-id -1.0)
                    )
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPU::C_Swap 
                            patron executor swpair input-ids input-amounts output-id 
                            -1.0 stoa-pid slippage-bounds)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
                (format "Succesfully swapped input(s) to {} {}" [(at 0 (at "output" ico)) output-id])
            )
        )
    )

)

(create-table P|T)
(create-table P|MT)