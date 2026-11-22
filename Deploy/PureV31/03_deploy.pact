;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 3 of 14   ·   ouronet-ns   ·   CHAIN 0 ONLY
;; ROUND PureV31: 16 transactions -- 00 (all chains), 01-14 (chain 0), 15_setup (chain 0).
;; Order and per-file contents: Deploy/PureV31/README.md.
;; Steps 1-3 must have run first, including the init steps between deploys.
;; 2 source file(s), 535,202 gas measured in the REPL gas model, 322,007 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_01/3_Talos/04_TS01-C3.pact
;;   1_SOVEREIGN/STAGE_01/Z_Reads/02_INFO-ONE+.pact
;;
;; TOTAL: 0 interface(s), 2 module(s), 2 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_01/3_Talos/04_TS01-C3.pact
;;      module     TS01-C3
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/Z_Reads/02_INFO-ONE+.pact
;;      module     INFO-ONE
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_01/3_Talos/04_TS01-C3.pact ================
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_01/0_Interfaces/03_Talos.pact
;; NO FROZEN PREDECESSOR HERE. Audit fix #25 (M14/#39M) archived ClientThreeV2 in this
;; file; commit 6833a21 (2026-09-02) deleted it under StoicSyntax-Prefixes §7.10, which
;; retired the frozen-copy convention in favour of git history. The comment that claimed the
;; archive was 'frozen here' outlived the archive by two weeks — documentation that survives
;; what it describes is indistinguishable from correct, from the outside. See DEFECT-LEDGER §8.6.
;; TalosStageOne_ClientThreeV6: already deployed and unchanged -- see LIVE_INTERFACES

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
    (deftable P|T:{OuronetPolicyV2.P|S})                        ;;Key = <policy-name>
    (deftable P|MT:{OuronetPolicyV2.P|MS})                      ;;Key = P|I (module-identity singleton constant)
    ;;{P4}  capabilities
    (defcap P|TS ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
                (ref-P|TS01-A:module{TalosStageOne_AdminV2} TS01-A)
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
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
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
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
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
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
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
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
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
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (weights:[decimal] (make-list (length pool-tokens) 1.0))
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPI::C_Issue patron executor pool-tokens fee-lp weights amp p)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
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
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SWPI::C_Issue patron executor pool-tokens fee-lp weights -1.0 p)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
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
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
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
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-LIQUID:module{StoaLiquidStakingV4} LIQUID)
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

;; --- tables for 04_TS01-C3.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_01/Z_Reads/02_INFO-ONE+.pact ==============
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; InfoOneV5: already deployed and unchanged -- see LIVE_INTERFACES

;;INFO_LIQUID|UnwrapStoa
;;INFO_LIQUID|WrapStoa
;;INFO_LIQUID|UnwrapUrStoa
(module INFO-ONE GOV
    @doc "INFO-ONE (InfoOneV2) is a read-only Stage-1 UI info module exposing INFO_ preview \
        \ functions that return ClientInfo objects (operation description, result text, \
        \ IGNIS/STOA cost estimates) for client operations across DALOS, DPTF, DPOF, VST, \
        \ ATS, SWP, LIQUID and ORBR. It re-derives costs purely via gas-price helpers and \
        \ each core module's URCi_ cost readers, with UC helpers for gas-price triggering \
        \ and output formatting; it performs no state writes."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements InfoOneV5)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_INFO|DPTF                          (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|INFO|DPTF_ADMIN)))
    (defcap GOV|INFO|DPTF_ADMIN ()                      (enforce-guard GOV|MD_INFO|DPTF))
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|SWP|SC_NAME ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|SWP|SC_NAME)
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
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst SWP|SC_NAME                               (GOV|SWP|SC_NAME))
    ;;{3.2}  schemas
    ;;
    ;;
    (defschema HibernatedNoncesView
        nonce:integer
        nonce-supply:decimal
        mint-time:time
        release-time:time
        hibernating-fee-promile:decimal
        remainder:decimal
        hibernating-fee:decimal
    )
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
    ;;
    ;;
    ;;
    ;;{5.2}  Compute [UC]
    (defun UC_GasPrice:decimal (full-price:decimal trigger:bool)
        (if trigger 0.0 full-price)
    )
    ;;
    (defun UC_TrimDecimalTrailingZeros:string (number:decimal)
        @doc "Trims trailing zeros from a decimal number"
        (let* 
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (number-as-string:string (format "{}" [number]))
                (split-nas:[string] (ref-U|LST::UC_SplitString "." number-as-string))
                (integer-part:string (at 0 split-nas))
                (decimal-part:string (at 1 split-nas))
                (ldp:integer (length decimal-part))
                ;;
                (trimmed-decimal-part:string
                    (fold
                        (lambda
                            (acc:string idx:integer)
                            (if (= (take -1 acc) "0")
                                (drop -1 acc)
                                acc
                            )    
                        )
                        decimal-part
                        (enumerate 0 (- ldp 1))
                    )
                )
                (resulted-string:string
                    (if (= trimmed-decimal-part "")
                        (+ integer-part ".0")
                        (concat [integer-part "." trimmed-decimal-part])
                    )
                )
            )
            resulted-string
        )
    )
    ;;
    (defun UC_LiquidityTaxDeclaration:[string]
        (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData})
        @doc "The pre-text lines that DECLARE what an add-liquidity takes BEYOND its gas quote. \
            \ Adding liquidity charges the caller TWO different ways. Gas travels through the \
            \ OutputCumulator and lands in <ignis-need>, which every INFO_ already reports. The \
            \ Asymmetric-Liquidity TAX does not: it is IGNIS moved as PRINCIPAL (and LP \
            \ relinquished to the pool), so it never touches a cumulator and no ClientInfo field \
            \ saw it. Until 2026-09-14 that made the add-liquidity previews quote a number that \
            \ was correct and incomplete at the same time -- measured at modules/SWP.repl \
            \ <<SWP-I14>>, where 1118.83 was quoted and 1318.83 left the account. \
            \ The CLAD already computes both the figures and the per-leg wording; this only \
            \ presents them, which is why it is a UC_ over an argument and reads nothing. \
            \ NOTE the gaseous leg is NOT part of the tax total: it is billed as gas and is \
            \ therefore already inside <ignis-need>. Its text is carried for completeness."
        (let
            (
                (tax:decimal (at "total-ignis-tax-needed" clad))
                (relinquish:decimal (at "relinquish-lp" clad))
            )
            (+
                [
                    (if (> tax 0.0)
                        (format "PRINCIPAL, NOT included in the IGNIS cost below: {} IGNIS of Asymmetric-Liquidity TAX, transferred out of the account on top of the gas."
                            [tax])
                        "No Asymmetric-Liquidity TAX: this addition costs gas only."
                    )
                ]
                (+
                    (if (> relinquish 0.0)
                        [(format "PRINCIPAL, NOT included in the IGNIS cost below: {} LP relinquished to the pool."
                            [relinquish])]
                        []
                    )
                    [
                        (at "gaseous-text" clad)
                        (at "deficit-text" clad)
                        (at "special-text" clad)
                        (at "lqboost-text" clad)
                        (at "fueling-text" clad)
                    ]
                )
            )
        )
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;  [SIP|URC] - Simple Ignis Price >> dependent on a single trigger
    ;;
    ;;
    ;;  [SKP|URC] - Simple Stoa Price 
    ;;
    ;;
    ;;  [INFO] - Informational URC Functions
    ;;
    ;;  [DPTF]
    (defun INFO_DPTF|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo}
        (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Update Pending Branding for {} DPTF" [entity-id])]
                [(format "Pending Branding for DPTF {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|UpgradeBranding:object{OuronetInfoV4.ClientInfo}
        (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrade Branding for {} DPTF for {} month(s)" [entity-id months])]
                [(format "DPTF {} succesfully upgraded for {} months(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPTF::URCi_UpgradeBranding months))
                []
            )
        )
    )
    (defun INFO_DPTF|Burn:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Burn {} {} on Account {}" [amount id sa])]
                [(format "Succesfully burned {} {} on Account {}" [amount id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Burn id account)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPTF|Control:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Control DPTF {} Boolean Properties" [id])]
                [(format "Succesfully controlled Properties of {}" [id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Control id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|DeployAccount:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Deploys a new {} DPTF Account." [id])
                    (format "Deploys Token {} on the Ouronet Account {}" [id sa])
                ]
                [(format "DPTF {} added to {} Ouronet Account succesfully!" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_DeployAccount account)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|DonateFees:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount (ref-DALOS::GOV|DALOS|SC_NAME)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Donates {} collected Fees" [id])
                    (format "Collection Location: Ouronet Gas Station: {}" [sa])
                ]
                [(format "Fee Collection succesfully set to {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetFeeTarget id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string name:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Issues {} DPTF(s)" [name])
                    (format "Also issues DPTF Accounts on {} Account" [sa])
                ]
                [(format "DPTF Issuance of {} succesfully completed" [name])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-DPTF::URCi_IssueGas (length name)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPTF::URCi_IssueStoa (length name)))
                []
            )
        )
    )
    (defun INFO_DPTF|Mint:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string amount:decimal origin:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if origin
                        (format "Operation: Premine {} {} on Account {}" [amount id sa])
                        (format "Operation: Mint {} {} on Account {}" [amount id sa])
                    )
                ]
                [
                    (if origin
                        (format "Succesfully premined {} {} on Account {}" [amount id sa])
                        (format "Succesfully minted {} {} on Account {}" [amount id sa])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Mint id account origin)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPTF|ResetFeeTarget:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount (ref-DALOS::GOV|OUROBOROS|SC_NAME)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Resets Collection of Fees for {}" [id])
                    (format "Collection Location: Ouroboros Smart Ouronet Account {}" [sa])
                ]
                [(format "Fee Collection succesfully set to {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetFeeTarget id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|RotateOwnership:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string new-owner:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount new-owner))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Changes Ownership for {} to {}" [id sa])]
                [(format "ID {} Ownership succesfully set to {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_RotateOwnership id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|SetFee:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string fee:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets fee for {} to {} Promille" [id fee])]
                [(format "Fee Promille succesfully set to {} Promille for {}" [fee id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetFee id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [fee]
            )
        )
    )
    (defun INFO_DPTF|SetFeeTarget:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string target:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets fee target for {} to {} " [id sa])]
                [(format "Fee Target succesfully set for {} to {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetFeeTarget id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [target]
            )
        )
    )
    (defun INFO_DPTF|SetMinMove:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string min-move-value:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets MinMove Value target for {} to {} " [id min-move-value])]
                [(format "MinMove Value succesfully set for {} to {}" [id min-move-value])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetMinMove id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [min-move-value]
            )
        )
    )
    (defun INFO_DPTF|ToggleFee:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Activates Fee Collection for {}" [id])
                        (format "Operation: Deactivates Fee Collection for {}" [id])
                    )
                ]
                [
                    (if toggle
                        (format "Fee Collection activated succesfully for {}" [id])
                        (format "Fee Collection deactivated succesfully for {}" [id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFee id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleFeeLock:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string toggle:bool fee-unlocks:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Locks Fee Settings for {}" [id])
                        (format "Operation: Unlocks Fee Collection for {}" [id])
                    )
                ]
                [
                    (if toggle
                        (format "Fee Settings succesfully locked for {}" [id])
                        (format "Fee Settings succesfully unlocked  for {}" [id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFeeLock id toggle)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPTF::URCi_ToggleFeeLockStoa id toggle))
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleFreezeAccount:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Freezes ID {} on Account" [id sa])
                        (format "Operation: Unfreezes ID {} on Account" [id sa])
                    )
                ]
                [
                    (if toggle
                        (format "Account {} succesfully frozen for {}" [sa id])
                        (format "Account {} succesfuly unfrozen for {}" [sa id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFreezeAccount id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|TogglePause:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Pauses ID {}" [id])
                        (format "Operation: Unpauses ID {}" [id])
                    )
                ]
                [
                    (if toggle
                        (format "ID {} succesfully pauses" [id])
                        (format "ID {} succesfully unpauses" [id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_TogglePause id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleReservation:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Opens Reservations for {}" [id])
                        (format "Operation: Closes Reservations for {}" [id])
                    )
                ]
                [
                    (if toggle
                        (format "Reservations succesfully opened for {}" [id])
                        (format "Reservations succesfully closed for {}" [id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleReservation id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleTransferRole:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Adds Transfer Role for {} to {}" [id sa])
                        (format "Operation: Removes Transfer Role for {} to {}" [id sa])
                    )
                ]
                [
                    (if toggle
                        (format "Transfer Role succesfuly added for {} to {}" [id sa])
                        (format "Transfer Role succesfuly removed for {} to {}" [id sa])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleTransferRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|Wipe:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string atbw:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount atbw))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wipes all {} from account {}" [id sa])]
                [(format "Succesfully wiped all {} from account {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Wipe id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [atbw]
            )
        )
    )
    (defun INFO_DPTF|WipeSlim:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string atbw:string amtbw:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount atbw))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wipes {} {} from account {}" [amtbw id sa])]
                [(format "Succesfully wiped {} {} from account {}" [amtbw id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_WipeSlim id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [atbw amtbw]
            )
        )
    )
    (defun INFO_DPTF|Transfer:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string sender:string receiver:string transfer-amount:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                ;;
                (what-type:integer (at "type" (ref-TFT::URC_TransferClasses id sender receiver transfer-amount)))
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_TransferCumulator what-type id sender receiver)
                )
                (receiver-amount:decimal (ref-TFT::URC_ReceiverAmount id sender receiver transfer-amount))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                ;;
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
                ;;
                (ea:string (ref-DALOS::UR_EliteAurynID))
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (sender-ouro-supply:decimal (ref-DALOS::UR_TF_AccountSupply sender true))
                (dispo-check:bool (fold (and) true [(= id ea) (< sender-ouro-supply 0.0)]))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (if dispo-check
                    [
                        (format "Operation: Attempts to transfer {} {} from {} to {}" [transfer-amount id sa-s sa-r])
                        (format "This operation cannot execute for {} when {} {} Supply is Negative (current supply {})" [ea sa-s ouro sender-ouro-supply])
                        (format "In order to transfer {}, an {} supply of at least 0.0 is required." [ea ouro])
                    ]
                    [
                        (format "Operation: Transfers {} {} from {} to {}" [transfer-amount id sa-s sa-r])
                        (if (= receiver-amount transfer-amount)
                            (format "Receiver will receiver the full amount of {} {}" [transfer-amount id])
                            (format "Due to Fee Settings, Receiver will receive only {} {}" [receiver-amount id])
                        )
                    ]
                )
                [
                    (if (= receiver-amount transfer-amount)
                        (format "Succesfully transfered {} {} from {} to {}, moving the Full Amount to the Receiver" [transfer-amount id sa-s sa-r])
                        (format "Succesfully transfered {} {} from {} to {}, moving only {} to the Receiver due to DPTF Fee Settings" [transfer-amount id sa-s sa-r receiver-amount])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount receiver-amount)]
            )
        )
    )
    (defun INFO_DPTF|MultiTransfer:object{OuronetInfoV4.ClientInfo}
        (patron:string id-lst:[string] sender:string receiver:string transfer-amount-lst:[decimal])
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_MultiTransferCumulator id-lst sender receiver transfer-amount-lst)
                )
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                ;;
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
                ;;
                (ea:string (ref-DALOS::UR_EliteAurynID))
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (sender-ouro-supply:decimal (ref-DALOS::UR_TF_AccountSupply sender true))
                (has-ea:bool (contains ea id-lst))
                (dispo-check:bool (fold (and) true [has-ea (< sender-ouro-supply 0.0)]))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (if dispo-check
                    [
                        (format "Operation: Transfers {} DPTFs as a Multi-Transfer" [(length id-lst)])
                        (format "DPTFs are: {}" [id-lst])
                        (format "Transfer cannot execute, as moving {} requires at least 0.0 {} Balance on {}" [ea ouro sa-s])
                        (format "To proceed, either remove {} from the list, or bring the {} Balance on {} to at least 0.0" [ea ouro sa-s])
                    ]
                    [
                        (format "Operation: Transfers {} DPTFs as a Multi-Transfer" [(length id-lst)])
                        (format "DPTFs are: {}" [id-lst])
                        (format "Amounts are in their order: {}" [transfer-amount-lst])
                        (format "Movement occurs from {} to {}" [sa-s sa-r])
                    ]
                )
                
                [(format "Succesfully multi-transfered {} DPTFs from {} to {}" [(length id-lst) sa-s sa-r])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [id-lst transfer-amount-lst]
            )
        )
    )
    (defun INFO_DPTF|BulkTransfer:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string sender:string receiver-lst:[string] transfer-amount-lst:[decimal])
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                ;;
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_BulkTransferCumulator id sender receiver-lst transfer-amount-lst)
                )
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                ;;
                (ea:string (ref-DALOS::UR_EliteAurynID))
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (sender-ouro-supply:decimal (ref-DALOS::UR_TF_AccountSupply sender true))
                (dispo-check:bool (fold (and) true [(= id ea) (< sender-ouro-supply 0.0)]))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (if dispo-check
                    [
                        (format "Operation: Transfers {} DPTF in Bulk" [id])
                        (format "Operation cannot execute, as moving {} requires at least 0.0 {} Balance on {}" [ea ouro sa-s])
                        (format "To proceed, bring the {} Balance on {} to at least 0.0" [ouro sa-s])
                    ]
                    [
                        (format "Operation: Transfers {} DPTF in Bulk" [id])
                        (format "Bulk Transfer means from one Sender, {} to multiple receivers" [sa-s])
                    ]
                )
                [(format "Succesfully bulk-transfered {} DPTF from {} to {} Receivers" [id sa-s (length receiver-lst)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [receiver-lst transfer-amount-lst]
            )
        )
    )
    (defun INFO_DPTF|MultiBulkTransfer:object{OuronetInfoV4.ClientInfo}
        (patron:string id-lst:[string] sender:string receiver-array:[[string]] transfer-amount-array:[[decimal]])
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                ;;
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_MultiBulkTransferCumulator id-lst sender receiver-array transfer-amount-array)
                )
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                ;;
                (ea:string (ref-DALOS::UR_EliteAurynID))
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (sender-ouro-supply:decimal (ref-DALOS::UR_TF_AccountSupply sender true))
                (has-ea:bool (contains ea id-lst))
                (dispo-check:bool (fold (and) true [has-ea (< sender-ouro-supply 0.0)]))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (if dispo-check
                    [
                        (format "Operation: Transfers {} DPTFs in MultiBulk at once" [(length id-lst)])
                        (format "DPTFs are: {}" [id-lst])
                        (format "MultiBulkTransfer cannot execute, as moving {} requires at least 0.0 {} Balance on {}" [ea ouro sa-s])
                        (format "To proceed, either remove {} from the list, or bring the {} Balance on {} to at least 0.0" [ea ouro sa-s])
                    ]
                    [
                        (format "Operation: Transfers {} DPTFs in Bulk at once" [(length id-lst)])
                        (format "DPTFs are: {}" [id-lst])
                        (format "Transfer occurs from Sender, {} to multiple receivers, specific for each DPTF" [sa-s])
                        (format "Bulk Transfer DPTFs are {}" [id-lst])
                    ]
                )
                [(format "Succesfully multi-bulk-transfered {} DPTFs from Sender {} to {} Individual Receiver Lists" [(length id-lst) sa-s (length receiver-array)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [id-lst receiver-array transfer-amount-array]
            )
        )
    )
    (defun INFO_DPTF|ClearDispo:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                ;;
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (a-id:string (ref-DALOS::UR_AurynID))
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
                (ouro-a:decimal (ref-DPTF::UR_AccountSupply ouro-id account))
                (ouro-amount:decimal (abs ouro-a))
            )
            (enforce (< ouro-a 0.0) "Dispo Clear requires Negative OURO")
            (let
                (
                    ;;
                    (auryndex:string (at 0 (ref-DPTF::UR_RewardToken ouro-id)))
                    (elite-auryndex:string (at 0 (ref-DPTF::UR_RewardToken a-id)))
                    (auryndex-value:decimal (ref-ATS::URC_Index auryndex))
                    (elite-auryndex-value:decimal (ref-ATS::URC_Index elite-auryndex))
                    ;;
                    (a-prec:integer (ref-DPTF::UR_Decimals a-id))
                    (ea-prec:integer (ref-DPTF::UR_Decimals ea-id))
                    ;;
                    (burn-auryn-amount:decimal (floor (/ ouro-amount auryndex-value) a-prec))
                    (burn-elite-auryn-amount:decimal (floor (/ burn-auryn-amount elite-auryndex-value) ea-prec))
                    (total-ea:decimal (floor (* burn-elite-auryn-amount 2.5) ea-prec))
                    ;;
                    (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-TFT::URCi_ClearDispo account)))
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    [
                        (format "Operation: Clear the Negative Dispo of {} {} by leveraging EliteAuryn Supply" [ouro-amount ouro-id])
                        (format "{} {} is used to cover the Debt" [burn-elite-auryn-amount ea-id])
                        (format "{} {} is used as extra cost for the operation set to increase the {} Index" [(- total-ea burn-elite-auryn-amount) ea-id elite-auryndex])
                    ]
                    [(format "Succesfully cleared negative {} using {} {}" [ouro-id total-ea ea-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    []
                )
            )
        )
    )
    (defun INFO_DPTF|ClearDispoForeign:object{OuronetInfoV4.ClientInfo}
        (patron:string executor:string executee:string)
        @doc "Cost + narrative preview for TS01-C1's DPTF|C_ClearDispoForeign -- the DELEGATED \
            \ dispo clear, where <executor> settles <executee>'s negative OURO. \
            \ \
            \ The FIGURES are identical to INFO_DPTF|ClearDispo's, and deliberately so: both \
            \ Talos wrappers call the same TFT::C_ClearDispo, and the cost single-source \
            \ URCi_ClearDispo is keyed on the account being CLEARED. So this reader passes \
            \ <executee>, not <executor> -- passing the executor would price the wrong \
            \ account's debt, and since both are valid account ids it would price something \
            \ plausible rather than fail. Both are 51.0 IGNIS flat in the price table. \
            \ \
            \ What differs is the NARRATIVE: it names who executes, because that audit trail \
            \ is the only thing the foreign variant adds over the self variant."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                ;;
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (a-id:string (ref-DALOS::UR_AurynID))
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
                (ouro-a:decimal (ref-DPTF::UR_AccountSupply ouro-id executee))
                (ouro-amount:decimal (abs ouro-a))
            )
            (enforce (< ouro-a 0.0) "Dispo Clear requires Negative OURO")
            (let
                (
                    ;;
                    (auryndex:string (at 0 (ref-DPTF::UR_RewardToken ouro-id)))
                    (elite-auryndex:string (at 0 (ref-DPTF::UR_RewardToken a-id)))
                    (auryndex-value:decimal (ref-ATS::URC_Index auryndex))
                    (elite-auryndex-value:decimal (ref-ATS::URC_Index elite-auryndex))
                    ;;
                    (a-prec:integer (ref-DPTF::UR_Decimals a-id))
                    (ea-prec:integer (ref-DPTF::UR_Decimals ea-id))
                    ;;
                    (burn-auryn-amount:decimal (floor (/ ouro-amount auryndex-value) a-prec))
                    (burn-elite-auryn-amount:decimal (floor (/ burn-auryn-amount elite-auryndex-value) ea-prec))
                    (total-ea:decimal (floor (* burn-elite-auryn-amount 2.5) ea-prec))
                    ;;
                    (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-TFT::URCi_ClearDispo executee)))
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    [
                        (format "Operation: {} clears the Negative Dispo of {} {} held by {}, by leveraging that account's EliteAuryn Supply" [(ref-I|OURONET::OI|UC_ShortAccount executor) ouro-amount ouro-id (ref-I|OURONET::OI|UC_ShortAccount executee)])
                        (format "{} {} is used to cover the Debt" [burn-elite-auryn-amount ea-id])
                        (format "{} {} is used as extra cost for the operation set to increase the {} Index" [(- total-ea burn-elite-auryn-amount) ea-id elite-auryndex])
                        "Both ownerships are enforced on execution: this force-spends the executee's EliteAuryn at 2.5x the debt, so it is not a favour the executor can do unilaterally"
                    ]
                    [(format "Succesfully cleared negative {} of {} using {} {}" [ouro-id (ref-I|OURONET::OI|UC_ShortAccount executee) total-ea ea-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    []
                )
            )
        )
    )
    (defun INFO_DPTF|ToggleBurnRole:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Burn Role for {} to {}" [id sa]) (format "Operation: Removes Burn Role for {} to {}" [id sa]))]
                [(if toggle (format "Burn Role succesfuly added for {} to {}" [id sa]) (format "Burn Role succesfuly removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleBurnRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleMintRole:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Mint Role for {} to {}" [id sa]) (format "Operation: Removes Mint Role for {} to {}" [id sa]))]
                [(if toggle (format "Mint Role succesfuly added for {} to {}" [id sa]) (format "Mint Role succesfuly removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleMintRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleFeeExemptionRole:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Fee-Exemption Role for {} to {}" [id sa]) (format "Operation: Removes Fee-Exemption Role for {} to {}" [id sa]))]
                [(if toggle (format "Fee-Exemption Role succesfuly added for {} to {}" [id sa]) (format "Fee-Exemption Role succesfuly removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFeeExemptionRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|Transmute:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string transmuter:string transmute-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount transmuter))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Transmutes {} {} on Account {}" [transmute-amount id sa])]
                [(format "Succesfully transmuted {} {} on Account {}" [transmute-amount id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-TFT::URCi_Transmute id transmuter)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount transmute-amount)]
            )
        )
    )
    ;;  [DPOF]
    (defun INFO_DPOF|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo}
        (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Update Pending Branding for {} DPOF" [entity-id])]
                [(format "Pending Branding for DPOF {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|UpgradeBranding:object{OuronetInfoV4.ClientInfo}
        (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrade Branding for {} DPOF for {} month(s)" [entity-id months])]
                [(format "DPOF {} succesfully upgraded for {} months(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPOF::URCi_UpgradeBranding months))
                []
            )
        )
    )
    (defun INFO_DPOF|AddQuantity:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string nonce:integer account:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Adds {} to DPOF {} Nonce {} on Account {}" [amount id nonce sa])]
                [(format "Succesfully increased DPOF {} nonce {} quantity on Account {} by {}" [id nonce sa amount])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_AddQuantity id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPOF|Burn:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string nonce:integer account:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Burns {} Units of DPOF {} Nonce {} on Account {}" [amount id nonce sa])]
                [(format "Succesfully burned {} Units of DPOF {} Nonce {} on Account {}" [amount id nonce sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_Burn id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPOF|Control:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Controls DPOF {} Boolean Properties" [id])]
                [(format "Succesfully controlled DPOF {} Boolean Properties" [id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_Control id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    ;; NOTE: the former INFO_DPOF|Create was an orphan preview — DPOF has no C_Create client
    ;; op (create-without-quantity is not a gas-funded path; Mint creates+adds in one op).
    ;; Dropped in the URCi rehaul; re-add alongside a real client op if one is ever introduced.
    (defun INFO_DPOF|DeployAccount:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            ;;The op's own existence check. Without it this preview returned a full quote narrating
            ;;"Succesfully deployed a New DPOF Account for DPOF NOSUCHOFT-98c486052a51 ..." for a
            ;;token that does not exist -- the wrapper only ever FORMATS <id>, so nothing here
            ;;touched it. Same function the exec calls, so the refusal is identical by construction.
            ;;Pinned by RedTeam/[RT-K]_PreviewParity.repl <<RT-K-003a>>.
            (ref-DPOF::UEV_id id)
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Deploy a DPOF Account for DPOF {} on Ouronet Account {}" [id sa])]
                [(format "Succesfully deployed a New DPOF Account for DPOF {} on Ouronet Account {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_DeployAccount account)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string name:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                ;;
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Issues {} DPOF(s)" [name])
                    (format "Also issues DPTF Accounts on {} Account" [sa])
                ]
                [(format "DPOF Issuance of {} succesfully completed" [name])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-DPOF::URCi_IssueGas (length name)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPOF::URCi_IssueStoa (length name)))
                []
            )
        )
    )
    (defun INFO_DPOF|Mint:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                ;;
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_Mint id)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Mint {} {} on Account {}, on a new Nonce" [amount id sa])]
                [(format "Succesfully minted {} {} on Account {}, on a new Nonce" [amount id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    ;; ---- DPOF entity-completion: ownership/role toggles (1:1 URCi) ----
    (defun INFO_DPOF|RotateOwnership:object{OuronetInfoV4.ClientInfo} (patron:string id:string new-owner:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount new-owner))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Changes Ownership for DPOF {} to {}" [id sa])]
                [(format "DPOF {} Ownership succesfully set to {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_RotateOwnership id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|MoveCreateRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string receiver:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Moves the Create-Role of DPOF {} to {}" [id sa])]
                [(format "Create-Role of DPOF {} succesfully moved to {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCreateRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|ToggleAddQuantityRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Add-Quantity Role for {} to {}" [id sa]) (format "Operation: Removes Add-Quantity Role for {} to {}" [id sa]))]
                [(if toggle (format "Add-Quantity Role added for {} to {}" [id sa]) (format "Add-Quantity Role removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_ToggleAddQuantityRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|ToggleBurnRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Burn Role for {} to {}" [id sa]) (format "Operation: Removes Burn Role for {} to {}" [id sa]))]
                [(if toggle (format "Burn Role added for {} to {}" [id sa]) (format "Burn Role removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_ToggleBurnRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|ToggleFreezeAccount:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Freezes DPOF {} on Account {}" [id sa]) (format "Operation: Unfreezes DPOF {} on Account {}" [id sa]))]
                [(if toggle (format "Account {} succesfully frozen for {}" [sa id]) (format "Account {} succesfully unfrozen for {}" [sa id]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_ToggleFreezeAccount id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|TogglePause:object{OuronetInfoV4.ClientInfo} (patron:string id:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Pauses DPOF {}" [id]) (format "Operation: Unpauses DPOF {}" [id]))]
                [(if toggle (format "DPOF {} succesfully paused" [id]) (format "DPOF {} succesfully unpaused" [id]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_TogglePause id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|ToggleTransferRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for {} to {}" [id sa]) (format "Operation: Removes Transfer Role for {} to {}" [id sa]))]
                [(if toggle (format "Transfer Role added for {} to {}" [id sa]) (format "Transfer Role removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_ToggleTransferRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    ;; ---- DPOF entity-completion: transfer family (URCi_MoveCumulator: transmit=ignis|small, transfer=ignis|smallest per nonce) ----
    (defun INFO_DPOF|Transfer:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces:[integer] sender:string receiver:string method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Transfers DPOF {} Nonces {} from {} to {}" [id nonces sa-s sa-r])]
                [(format "Succesfully transferred DPOF {} Nonces {} from {} to {}" [id nonces sa-s sa-r])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCumulator id nonces false)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [nonces]
            )
        )
    )
    (defun INFO_DPOF|Transmit:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces:[integer] amounts:[decimal] sender:string receiver:string method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Transmits DPOF {} Nonces {} Amounts {} from {} to {}" [id nonces amounts sa-s sa-r])]
                [(format "Succesfully transmitted DPOF {} Nonces {} from {} to {}" [id nonces sa-s sa-r])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCumulator id nonces true)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [nonces amounts]
            )
        )
    )
    (defun INFO_DPOF|BulkTransfer:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces-array:[[integer]] sender:string receiver-lst:[string] method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (all-nonces:[integer] (fold (+) [] nonces-array))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Bulk-transfers DPOF {} from {} to {} Receivers" [id sa-s (length receiver-lst)])]
                [(format "Succesfully bulk-transferred DPOF {} from {} to {} Receivers" [id sa-s (length receiver-lst)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCumulator id all-nonces false)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [receiver-lst]
            )
        )
    )
    ;; ---- DPOF entity-completion: wipe family (WipeSlim flat; Pure/Heavy/Clean per-nonce via URCi_WipeCumulator) ----
    (defun INFO_DPOF|WipeSlim:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wipes {} of DPOF {} Nonce {} from Account {}" [amount id nonce sa])]
                [(format "Succesfully wiped {} of DPOF {} Nonce {} from Account {}" [amount id nonce sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeSlim id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPOF|WipePure:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Pure-wipes DPOF {} on Account {} (pre-read removable nonces)" [id sa])]
                [(format "Succesfully pure-wiped DPOF {} on Account {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id removable-nonces-obj)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|WipeHeavy:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Heavy-wipes all viable DPOF {} Nonces from Account {}" [id sa])]
                [(format "Succesfully heavy-wiped DPOF {} from Account {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id (ref-DPOF::URHC_WipePure account id))))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|WipeClean:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonces:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Clean-wipes DPOF {} Nonces {} from Account {}" [id nonces sa])]
                [(format "Succesfully clean-wiped DPOF {} Nonces {} from Account {}" [id nonces sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id (ref-DPOF::UDC_RemovableNonces nonces (ref-DPOF::UR_NoncesSupplies id nonces)))))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [nonces]
            )
        )
    )
    (defun INFO_DPOF|WipeSlice:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces})
        @doc "Hydra wipe SLICE preview: exact IGNIS cost of one <Cp_WipeSlice> tx, computed \
            \ from the slice's own payload via the same URCi the executor bills from."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (n:integer (length (at "r-nonces" removable-nonces-obj)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Hydra wipe slice of {} DPOF {} Nonce(s) from Account {}" [n id sa])]
                [(format "Succesfully sliced-wiped {} DPOF {} Nonce(s) from Account {}" [n id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id removable-nonces-obj)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [n]
            )
        )
    )
    (defun INFO_DPOF|WipeFull:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string plan:object{DpofUdcV2.DPOF|WipeSlicePlan})
        @doc "Hydra wipe FULL preview: grand-total IGNIS across the whole <URHC_BuildWipeSlicePlan> \
            \ plan = the sum of every slice's own <INFO_DPOF|WipeSlice> cost (per-slice ifp sums \
            \ mirror the executor byte-for-byte)."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (slices:[object{DpofUdcV2.RemovableNonces}] (at "slices" plan))
                (total-ifp:decimal
                    (fold (+) 0.0
                        (map
                            (lambda
                                (slice:object{DpofUdcV2.RemovableNonces})
                                (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id slice))
                            )
                            slices
                        )
                    )
                )
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Hydra wipe campaign of DPOF {} on Account {} over {} slice tx(s)" [id sa (at "slice-count" plan)])]
                [(format "Succesfully hydra-wiped DPOF {} on Account {} in {} slice tx(s)" [id sa (at "slice-count" plan)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron total-ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(at "slice-count" plan)]
            )
        )
    )
    ;;  [VST]
    (defun INFO_VST|Hibernate:object{OuronetInfoV4.ClientInfo}
        (patron:string hibernator:string target-account:string dptf:string amount:decimal dayz:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                ;;
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Hibernate hibernator target-account dptf amount dayz)))
                (sa-hibernator:string (ref-I|OURONET::OI|UC_ShortAccount hibernator))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Hibernates {} {} for {} Days" [amount dptf dayz])
                ]
                [
                    (format "Sucesfully hibernated {} {} on Account {} for a Duration of {} days." [amount dptf sa-hibernator dayz])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount) dayz]
            )
        )
    )
    (defun INFO_VST|Awake:object{OuronetInfoV4.ClientInfo}
        (patron:string awaker:string dpof:string nonce:integer)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (ref-VST:module{VestingV5} VST)
                ;;
                (dptf-id:string (ref-DPOF::UR_Hibernation dpof))
                (precision:integer (ref-DPOF::UR_Decimals dpof))
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                (meta-data-chain:[object] (ref-DPOF::UR_NonceMetaData dpof nonce))
                ;;
                (mint-time:time (at "mint-time" (at 0 meta-data-chain)))
                (release-time:time (at "release-date" (at 0 meta-data-chain)))
                (hibernating-period:decimal (diff-time release-time mint-time))
                ;;
                (present-time:time (at "block-time" (chain-data)))
                (elapsed-time:decimal (diff-time present-time mint-time))
                ;;
                (hibernating-fee-promile:decimal
                    (if (>= elapsed-time hibernating-period)
                        0.0
                        (floor (- 800.0 (* 800.0 (/ elapsed-time hibernating-period))) 4)
                    )
                )
                (remainder:decimal
                    (if (= hibernating-fee-promile 0.0)
                        nonce-supply
                        (at 0 (ref-U|ATS::UC_PromilleSplit hibernating-fee-promile nonce-supply precision))
                    )
                )
                (hibernating-fee:decimal (- nonce-supply remainder))
                ;;
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Awake awaker dpof nonce)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Awakens {} Nonce {}, returning its underlying DPTF, {}." [dpof nonce dptf-id])
                    (format "The maximum awakening fee of 800‰ (promille) is currently at {}‰." [hibernating-fee-promile])
                    (if (= hibernating-fee 0.0)
                        (format "This will release {} DPTF Tokens, with no awakening fee." [remainder])  
                        (format "This will release {} DPTF Tokens, while witholding {} as awakening fee." [remainder hibernating-fee])
                    )
                ]
                [
                    (format "Succesfully awakend {} Nonce {} returning {} {}." [dpof nonce dptf-id remainder])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|Slumber:object{OuronetInfoV4.ClientInfo}
        (patron:string merger:string dpof:string nonces:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (ref-VST:module{VestingV5} VST)
                ;;
                (dptf:string (ref-DPOF::UR_Hibernation dpof))
                (sm:string (ref-I|OURONET::OI|UC_ShortAccount merger))
                ;;
                (nonces-supplies:[decimal] (ref-DPOF::UR_NoncesSupplies dpof nonces))
                (how-many:decimal (dec (length nonces)))
                ;;
                (stu:[decimal] (ref-VST::URC_SecondsToUnlock dpof nonces))
                (compute-merge-all:[decimal] (ref-VST::UC_MergeAll nonces-supplies stu))
                ;;
                (free-amount:decimal (at 0 compute-merge-all))
                (locked-amount:decimal (at 1 compute-merge-all))
                (weigthed-locked-amount-in-seconds:integer (floor (at 2 compute-merge-all)))
                ;;
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_MergeNonces dpof merger nonces 3)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Slumbers {} {} Nonces {}, merging and awakening then." [how-many dpof nonces])
                    (format "Awakening happens automatically for all nonces at {}% fee" [0.0])
                    (if (!= free-amount 0.0)
                        (format "Released Amount will be {}!" [free-amount])
                        "There will be no release amount, as none of the selected Nonces are ripe!"
                    )
                    (if (!= locked-amount 0.0)
                        (let
                            (
                                (ref-U|VST:module{UtilityVstV3} U|VST)
                                (release-date:time (at 0 (ref-U|VST::UC_MakeVestingDateList 0 weigthed-locked-amount-in-seconds 1)))
                            )
                            (format "An amount of {} due for release at {} still remains locked!" [locked-amount release-date])
                        )
                        "There will be no locked amount, as all selected Nonces are ripe!"
                    )
                ]
                [
                    (format "Succesfully merged Hibernated DPOF {} Nonces {} to Account {}" [dpof nonces sm])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    ;; ---- Special-link creation ----
    ;;DEFECT FIXED 2026-09-14. This block used to be headed "(IGNIS only; STOA auto-fuel is protocol,
    ;;not a patron charge)" and all five previews returned OI|UDC_NoStoaCosts on the strength of it.
    ;;The comment conflates two different things. The PROTOCOL auto-fuel (TS01-A::XB_DynamicFuelSTOA)
    ;;really is not a patron charge -- and is inert anyway while <native-gas-pump> is false. But
    ;;XI_CreateSpecialTrueFungibleLink (11_VST.pact:1489) and XI_CreateSpecialOrtoFungibleLink
    ;;(11_VST.pact:1553) each run `(ref-IGNIS::XE_CollectStoa patron stoa-costs)` -- a direct,
    ;;discounted charge to the patron of UR_UsagePrice "dptf"/"dpmf". So all five ops DO cost STOA,
    ;;and every one of them was previewed as free. `REPL/modules/VST.repl` proved it the whole time:
    ;;VST-02 cannot run without signing four managed coin.TRANSFER caps built from
    ;;`URC_SplitSTOAPrices patron (UR_UsagePrice "dpmf")`.
    ;;Same shape as INFO_EQUITY|IssueCompany, INFO_SWP|ToggleFeeLock and INFO_ATS|ToggleParameterLock.
    ;;Pinned by `REPL/modules/VST.repl <<VST-I1>>`.
    (defun INFO_VST|CreateFrozenLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialTrueFungibleLink dptf)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Frozen Special-DPTF link for {}" [dptf])]
                [(format "Frozen Special-DPTF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialTrueFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateReservationLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialTrueFungibleLink dptf)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Reservation Special-DPTF link for {}" [dptf])]
                [(format "Reservation Special-DPTF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialTrueFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateBlessedLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialTrueFungibleLink dptf)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Blessed Special-DPTF link for {}" [dptf])]
                [(format "Blessed Special-DPTF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialTrueFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateVestingLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialOrtoFungibleLink dptf 1)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Vesting Special-DPOF link for {}" [dptf])]
                [(format "Vesting Special-DPOF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialOrtoFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateSleepingLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialOrtoFungibleLink dptf 2)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Sleeping Special-DPOF link for {}" [dptf])]
                [(format "Sleeping Special-DPOF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialOrtoFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateHibernatingLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialOrtoFungibleLink dptf 3)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Hibernating Special-DPOF link for {}" [dptf])]
                [(format "Hibernating Special-DPOF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialOrtoFungibleLinkStoa))
                []
            )
        )
    )
    ;; ---- Frozen family ----
    (defun INFO_VST|Freeze:object{OuronetInfoV4.ClientInfo} (patron:string freezer:string freeze-output:string dptf:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Freeze freezer freeze-output dptf amount)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount freezer))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Freezes {} {} on Account {}" [amount dptf sa])]
                [(format "Succesfully froze {} {} on Account {}" [amount dptf sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_VST|RepurposeFrozen:object{OuronetInfoV4.ClientInfo} (patron:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeTrueFungible dptf-to-repurpose repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Frozen {} from {} to {}" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Frozen {} repurposed from {} to {} succesfully" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|ToggleTransferRoleFrozenDPTF:object{OuronetInfoV4.ClientInfo} (patron:string s-dptf:string target:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_ToggleTransferRoleFrozenDPTF s-dptf)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for Frozen {} to {}" [s-dptf sa]) (format "Operation: Removes Transfer Role for Frozen {} to {}" [s-dptf sa]))]
                [(if toggle (format "Transfer Role for Frozen {} added to {}" [s-dptf sa]) (format "Transfer Role for Frozen {} removed from {}" [s-dptf sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    ;; ---- Reserved family ----
    (defun INFO_VST|Reserve:object{OuronetInfoV4.ClientInfo} (patron:string reserver:string dptf:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Reserve reserver dptf amount)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount reserver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Reserves {} {} on Account {}" [amount dptf sa])]
                [(format "Succesfully reserved {} {} on Account {}" [amount dptf sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_VST|Unreserve:object{OuronetInfoV4.ClientInfo} (patron:string unreserver:string r-dptf:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Unreserve unreserver r-dptf amount)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount unreserver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unreserves {} {} on Account {}" [amount r-dptf sa])]
                [(format "Succesfully unreserved {} {} on Account {}" [amount r-dptf sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_VST|RepurposeReserved:object{OuronetInfoV4.ClientInfo} (patron:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeTrueFungible dptf-to-repurpose repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Reserved {} from {} to {}" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Reserved {} repurposed from {} to {} succesfully" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|ToggleTransferRoleReservedDPTF:object{OuronetInfoV4.ClientInfo} (patron:string s-dptf:string target:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_ToggleTransferRoleReservedDPTF s-dptf)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for Reserved {} to {}" [s-dptf sa]) (format "Operation: Removes Transfer Role for Reserved {} to {}" [s-dptf sa]))]
                [(if toggle (format "Transfer Role for Reserved {} added to {}" [s-dptf sa]) (format "Transfer Role for Reserved {} removed from {}" [s-dptf sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    ;; ---- Vested family ----
    (defun INFO_VST|Bless:object{OuronetInfoV4.ClientInfo} (patron:string blesser:string bless-output:string dptf:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Bless blesser bless-output dptf amount)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount blesser))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Blesses {} {} on Account {}" [amount dptf sa])]
                [(format "Succesfully blessed {} {} on Account {}" [amount dptf sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_VST|RepurposeBlessed:object{OuronetInfoV4.ClientInfo} (patron:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeTrueFungible dptf-to-repurpose repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Blessed {} from {} to {}" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Blessed {} repurposed from {} to {} succesfully" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|Vest:object{OuronetInfoV4.ClientInfo} (patron:string vester:string target-account:string dptf:string amount:decimal offset:integer seconds:integer milestones:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Vest vester target-account dptf amount offset seconds milestones)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Vests {} {} to {} across {} milestone(s)" [amount dptf sa milestones])]
                [(format "Succesfully vested {} {} to {} across {} milestone(s)" [amount dptf sa milestones])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount) milestones]
            )
        )
    )
    (defun INFO_VST|Unvest:object{OuronetInfoV4.ClientInfo} (patron:string unvester:string dpof:string nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Unvest unvester dpof nonce)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unvests {} Nonce {}, releasing its matured underlying DPTF" [dpof nonce])]
                [(format "Succesfully unvested {} Nonce {}" [dpof nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|RepurposeVested:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeOrtoFungible dpof-to-repurpose nonce repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Vested {} Nonce {} from {} to {}" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Vested {} Nonce {} repurposed from {} to {} succesfully" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    ;; ---- Sleeping family ----
    (defun INFO_VST|Sleep:object{OuronetInfoV4.ClientInfo} (patron:string sleeper:string target-account:string dptf:string amount:decimal seconds:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Sleep sleeper target-account dptf amount seconds)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sleeps {} {} to {} for {} second(s)" [amount dptf sa seconds])]
                [(format "Succesfully slept {} {} to {} for {} second(s)" [amount dptf sa seconds])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount) seconds]
            )
        )
    )
    (defun INFO_VST|Unsleep:object{OuronetInfoV4.ClientInfo} (patron:string unsleeper:string dpof:string nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Unsleep unsleeper dpof nonce)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unsleeps {} Nonce {}, returning its underlying DPTF" [dpof nonce])]
                [(format "Succesfully unslept {} Nonce {}" [dpof nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|Merge:object{OuronetInfoV4.ClientInfo} (patron:string merger:string dpof:string nonces:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_MergeNonces dpof merger nonces 2)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount merger))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Merges Sleeping {} Nonces {} on Account {}" [dpof nonces sa])]
                [(format "Succesfully merged Sleeping {} Nonces {} on Account {}" [dpof nonces sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|RepurposeMerge:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonces:[integer] repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_MergeNonces dpof-to-repurpose repurpose-to nonces 2)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes-merges Sleeping {} Nonces {} from {} to {}" [dpof-to-repurpose nonces repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Sleeping {} Nonces {} repurpose-merged from {} to {} succesfully" [dpof-to-repurpose nonces repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|RepurposeSleeping:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeOrtoFungible dpof-to-repurpose nonce repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Sleeping {} Nonce {} from {} to {}" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Sleeping {} Nonce {} repurposed from {} to {} succesfully" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|ToggleTransferRoleSleepingDPOF:object{OuronetInfoV4.ClientInfo} (patron:string s-dpof:string target:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_ToggleTransferRoleSleepingDPOF s-dpof)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for Sleeping {} to {}" [s-dpof sa]) (format "Operation: Removes Transfer Role for Sleeping {} to {}" [s-dpof sa]))]
                [(if toggle (format "Transfer Role for Sleeping {} added to {}" [s-dpof sa]) (format "Transfer Role for Sleeping {} removed from {}" [s-dpof sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    ;; ---- Hibernating family (Hibernate/Awake/Slumber above) ----
    (defun INFO_VST|RepurposeSlumber:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonces:[integer] repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_MergeNonces dpof-to-repurpose repurpose-to nonces 3)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes-slumbers Hibernating {} Nonces {} from {} to {}" [dpof-to-repurpose nonces repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Hibernating {} Nonces {} repurpose-slumbered from {} to {} succesfully" [dpof-to-repurpose nonces repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|RepurposeHibernating:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeOrtoFungible dpof-to-repurpose nonce repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Hibernating {} Nonce {} from {} to {}" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Hibernating {} Nonce {} repurposed from {} to {} succesfully" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|ToggleTransferRoleHibernatingDPOF:object{OuronetInfoV4.ClientInfo} (patron:string s-dpof:string target:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_ToggleTransferRoleHibernatingDPOF s-dpof)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for Hibernating {} to {}" [s-dpof sa]) (format "Operation: Removes Transfer Role for Hibernating {} to {}" [s-dpof sa]))]
                [(if toggle (format "Transfer Role for Hibernating {} added to {}" [s-dpof sa]) (format "Transfer Role for Hibernating {} removed from {}" [s-dpof sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun UDC_HibernatedNoncesView:object{HibernatedNoncesView}
        (n:integer a:decimal b:time c:time d:decimal e:decimal f:decimal)
        {"nonce"                    : n
        ,"nonce-supply"             : a
        ,"mint-time"                : b
        ,"release-time"             : c
        ,"hibernating-fee-promile"  : d
        ,"remainder"                : e
        ,"hibernating-fee"          : f}
    )
    (defun INFO_VST|HibernatedNoncesDisplay:[object{HibernatedNoncesView}]
        (account:string dpof:string)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                ;;
                (owned-nonces:[integer] (sort (ref-DPOF::URH_AccountNonces account dpof)))
                (l:integer (length owned-nonces))
            )
            (map
                (lambda
                    (idx:integer)
                    (INFO_VST|HibernatedNonceDisplay dpof (at idx owned-nonces))
                )
                (enumerate 0 (- l 1))
            )
        )
    )
    (defun INFO_VST|HibernatedNonceDisplay:object{HibernatedNoncesView}
        (dpof:string nonce:integer)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                ;;
                (precision:integer (ref-DPOF::UR_Decimals dpof))
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                (meta-data-chain:[object] (ref-DPOF::UR_NonceMetaData dpof nonce))
                ;;
                (mint-time:time (at "mint-time" (at 0 meta-data-chain)))
                (release-time:time (at "release-date" (at 0 meta-data-chain)))
                (hibernating-period:decimal (diff-time release-time mint-time))
                ;;
                (present-time:time (at "block-time" (chain-data)))
                (elapsed-time:decimal (diff-time present-time mint-time))
                ;;
                (hibernating-fee-promile:decimal
                    (if (>= elapsed-time hibernating-period)
                        0.0
                        (floor (- 800.0 (* 800.0 (/ elapsed-time hibernating-period))) 4)
                    )
                )
                (remainder:decimal 
                    (if (= hibernating-fee-promile 0.0)
                        nonce-supply
                        (at 0 (ref-U|ATS::UC_PromilleSplit hibernating-fee-promile nonce-supply precision))
                    )
                )
                (hibernating-fee:decimal (- nonce-supply remainder))
            )
            (UDC_HibernatedNoncesView
                nonce nonce-supply mint-time release-time hibernating-fee-promile remainder hibernating-fee
            )
        )
    )
    ;;  [ATS]
    (defun INFO_ATS|Coil:object{OuronetInfoV4.ClientInfo}
        (patron:string coiler:string ats:string rt:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                ;;
                (coil-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats rt amount)
                )
                (royalty-fee:decimal (at "royalty-fee" coil-data))
                (c-rbt:string (at "rbt-id" coil-data))
                (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                ;;
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Coil coiler ats rt amount)))
                (sa-coiler:string (ref-I|OURONET::OI|UC_ShortAccount coiler))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    ;;<ATS1>
                    (format "Operation: Autostakes {} {} on the {} ATS-Pair." [amount rt ats])
                    (if (= royalty-fee 0.0)
                        (format "Deposit will be executed without any {} Royalty." [rt])
                        (format "{} {} will be retained as Royalty on the Autostake Pool." [royalty-fee rt])
                    )
                    (format "Coil will generate {} {} as final output." [c-rbt-amount c-rbt])
                ]
                [
                    (format "Succesfully coiled {} {} on ATS-Pair {} generating {} {} on {} Account." [amount rt ats c-rbt-amount c-rbt sa-coiler])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt-amount)]
            )
        )
    )
    (defun INFO_ATS|Constrict:object{OuronetInfoV4.ClientInfo}
        (patron:string constricter:string ats:string rt:string amount:decimal dayz:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-VST:module{VestingV5} VST)
                ;;
                (coil-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmountsWithHibernation ats rt amount dayz)
                )
                (royalty-fee:decimal (at "royalty-fee" coil-data))
                (c-rbt:string (at "rbt-id" coil-data))
                (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                ;;
                (peak:decimal (ref-ATS::UR_PeakHibernatePromile ats))
                (decay:decimal (ref-ATS::UR_HibernateDecay ats))
                (v2:decimal (- peak (* (dec dayz) decay)))
                (fee-promile:decimal
                    (if (<= v2 0.0)
                        0.0
                        v2
                    )
                )
                (hibernate-entry-percent:string (format "{}%" [(/ fee-promile 10.0)]))
                ;;
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Constrict constricter ats rt amount dayz)))
                (sa-constricter:string (ref-I|OURONET::OI|UC_ShortAccount constricter))
                (ht:string (ref-DPTF::UR_Hibernation c-rbt))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    ;;<ATS1>
                    (format "Operation: Autostakes {} {} on the {} ATS-Pair." [amount rt ats])
                    (if (= royalty-fee 0.0)
                        (format "Deposit will be executed without any {} Royalty." [rt])
                        (format "{} {} will be retained as Royalty on the Autostake Pool." [royalty-fee rt])
                    )
                    (format "Constricting for {} Days will incurr a hibernation fee of {} on the Input {} after Royalty" [dayz hibernate-entry-percent c-rbt])
                    (format "Constricting will generate {} {} as final output." [c-rbt-amount ht])
                ]
                [
                    (format "Succesfully constricted {} {} on ATS-Pair {} generating {} {} on {} Account." [amount rt ats c-rbt-amount ht sa-constricter])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt-amount)]
            )
        )
    )
    (defun INFO_ATS|Curl:object{OuronetInfoV4.ClientInfo}
        (patron:string curler:string ats1:string ats2:string rt:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                ;;
                ;;<ats1>
                (coil1-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats1 rt amount)
                )
                (royalty1-fee:decimal (at "royalty-fee" coil1-data))
                (c-rbt1:string (at "rbt-id" coil1-data))
                (c-rbt1-amount:decimal (at "rbt-amount" coil1-data))
                ;;
                ;;<ats2>
                (coil2-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats2 c-rbt1 c-rbt1-amount)
                )
                (royalty2-fee:decimal (at "royalty-fee" coil2-data))
                (c-rbt2:string (at "rbt-id" coil2-data))
                (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                ;;
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Curl curler ats1 ats2 rt amount)))
                (sa-curler:string (ref-I|OURONET::OI|UC_ShortAccount curler))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    ;;<ATS1>
                    (format "Operation: Autostakes {} {} on the {} ATS-Pair." [amount rt ats1])
                    (if (= royalty1-fee 0.0)
                        (format "Deposit in the first Autostake Pool will be executed without any {} Royalty." [rt])
                        (format "{} {} will be retained as Royalty on the First Autostake Pool." [royalty1-fee rt])
                    )
                    (format "An Intermediary Output of {} {} will be generated" [c-rbt1-amount c-rbt1])
                    ;;<ATS2>
                    (format "The Output {} will then be further autostaked on the second ATS-Pair, the {}." [c-rbt1 ats2])
                    (if (= royalty2-fee 0.0)
                        (format "Deposit in the second Autostake Pool will be executed without any {} Royalty." [c-rbt1])
                        (format "{} {} will be retained as Royalty on the Second Autostake Pool." [royalty2-fee c-rbt1])
                    )
                    (format "Curl will generate {} {} as final output." [c-rbt2-amount c-rbt2])
                ]
                [
                    (format "Succesfully curled {} {} on ATS-Pairs {} and {} generating {} {} on {} Account." [amount rt ats1 ats2 c-rbt2-amount c-rbt2 sa-curler])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt2-amount)]
            )
        )
    )
    (defun INFO_ATS|Brumate:object{OuronetInfoV4.ClientInfo}
        (patron:string brumator:string ats1:string ats2:string rt:string amount:decimal dayz:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-VST:module{VestingV5} VST)
                ;;
                ;;<ats1>
                (coil1-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats1 rt amount)
                )
                (royalty1-fee:decimal (at "royalty-fee" coil1-data))
                (c-rbt1:string (at "rbt-id" coil1-data))
                (c-rbt1-amount:decimal (at "rbt-amount" coil1-data))
                ;;
                ;;<ats2>
                (coil2-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmountsWithHibernation ats2 c-rbt1 c-rbt1-amount dayz)
                )
                (royalty2-fee:decimal (at "royalty-fee" coil2-data))
                (c-rbt2:string (at "rbt-id" coil2-data))
                (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                ;;
                (peak:decimal (ref-ATS::UR_PeakHibernatePromile ats2))
                (decay:decimal (ref-ATS::UR_HibernateDecay ats2))
                (v2:decimal (- peak (* (dec dayz) decay)))
                (fee-promile:decimal
                    (if (<= v2 0.0)
                        0.0
                        v2
                    )
                )
                (hibernate-entry-percent:string (format "{}%" [(/ fee-promile 10.0)]))
                ;;
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Brumate brumator ats1 ats2 rt amount dayz)))
                (sa-brumator:string (ref-I|OURONET::OI|UC_ShortAccount brumator))
                (ht:string (ref-DPTF::UR_Hibernation c-rbt2))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    ;;<ATS1>
                    (format "Operation: Autostakes {} {} on the {} ATS-Pair." [amount rt ats1])
                    (if (= royalty1-fee 0.0)
                        (format "Deposit in the first Autostake Pool will be executed without any {} Royalty." [rt])
                        (format "{} {} will be retained as Royalty on the First Autostake Pool." [royalty1-fee rt])
                    )
                    (format "An Intermediary Output of {} {} will be generated" [c-rbt1-amount c-rbt1])
                    ;;<ATS2>
                    (format "The Output {} will then be further autostaked on the second ATS-Pair, the {}." [c-rbt1 ats2])
                    (if (= royalty2-fee 0.0)
                        (format "Deposit in the second Autostake Pool will be executed without any {} Royalty." [c-rbt1])
                        (format "{} {} will be retained as Royalty on the Second Autostake Pool." [royalty2-fee c-rbt1])
                    )
                    (format "Brumating for {} Days will incurr a hibernation fee of {} on the Input {} after Royalty" [dayz hibernate-entry-percent c-rbt1])
                    (format "Brumating will generate {} {} as final output." [c-rbt2-amount ht])
                ]
                [
                    (format "Succesfully brumated {} {} on ATS-Pairs {} and {} generating {} {} on {} Account." [amount rt ats1 ats2 c-rbt2-amount ht sa-brumator])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt2-amount)]
            )
        )
    )
    (defun INFO_ATS|ColdRecovery:object{OuronetInfoV4.ClientInfo}
        (patron:string recoverer:string ats:string ra:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                ;;
                (index-name:string (ref-ATS::UR_IndexName ats))
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
                (c-fr:bool (ref-ATS::UR_ColdRecoveryFeeRedirection ats))
                (elite:bool (ref-ATS::UR_EliteMode ats))
                ;;
                (c-rbt-precision:integer (ref-DPTF::UR_Decimals c-rbt))
                (usable-cold-recovery-position:integer (ref-ATS::URC_WhichPosition ats ra recoverer))
                (fee-promile:decimal (ref-ATS::URCv_ColdRecoveryFee ats ra usable-cold-recovery-position))
                (c-rbt-fee-split:[decimal] (ref-U|ATS::UC_PromilleSplit fee-promile ra c-rbt-precision))
                (c-rbt-remainder:decimal (at 0 c-rbt-fee-split))
                (c-rbt-fee:decimal (at 1 c-rbt-fee-split))
                ;;
                ;;Time Computation for Cold Recovery (display: recoverable-after hours)
                (major:integer (ref-DALOS::UR_Elite-Tier-Major recoverer))
                (minor:integer (ref-DALOS::UR_Elite-Tier-Minor recoverer))
                (position:integer
                    (if (= major 0)
                        0
                        (+ (* (- major 1) 7) minor)
                    )
                )
                (crd:[integer] (ref-ATS::UR_ColdRecoveryDuration ats))
                (h:integer (at position crd))
                ;;
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_ColdRecovery recoverer ats ra)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Places {} {} into Cold Recovery" [ra c-rbt])
                    (if (= usable-cold-recovery-position -1)
                        (format "You have {} Recovery Slots" [250])
                        (if elite
                            (format "You have up to {} Recovery Slots" [7])
                            (format "You have {} Recovery Slots" [7])
                        )
                    )
                    (if (!= c-rbt-fee 0.0)
                        (format "{}\n{}\n{}"
                            [
                                (format "Cold Recovery will incurr a Cold-Recovery-Fee of {}‰ (promile)" [fee-promile])
                                (if c-fr
                                    (format "This Fee is collected by strengthening the {}" [index-name])
                                    (format "This Fee is collected by burning the Reward Tokens {}" [rt-lst])
                                )
                                (format "And Amounts to {} {}" [(ref-ATS::URCv_RTSplitAmounts ats c-rbt-fee) rt-lst])
                            ]
                        )
                        (format "Cold Recovery will be executed {} Cold-Recovery-Fee" [0])
                    )
                    (format "{} {} will be recovarable after {} hour(s)" [(ref-ATS::URCv_RTSplitAmounts ats c-rbt-remainder) rt-lst h])
                ]
                [
                    (format "Succesfully placed {} {} ATS-Pair RBT into Cold Recovery" [ra ats])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount ra)]
            )
        )
    )
    (defun INFO_ATS|Cull:object{OuronetInfoV4.ClientInfo}
        (patron:string culler:string ats:string)
        (let
            (
                (ref-U|DEC:module{OuronetDecimalsV2} U|DEC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                ;;
                (c0:[decimal] (at "summed-culled-values" (ref-ATSU::URC_MultiCull ats culler)))
                (c1:[decimal] (ref-ATSU::URC_SingleCull ats culler 1))
                (c2:[decimal] (ref-ATSU::URC_SingleCull ats culler 2))
                (c3:[decimal] (ref-ATSU::URC_SingleCull ats culler 3))
                (c4:[decimal] (ref-ATSU::URC_SingleCull ats culler 4))
                (c5:[decimal] (ref-ATSU::URC_SingleCull ats culler 5))
                (c6:[decimal] (ref-ATSU::URC_SingleCull ats culler 6))
                (c7:[decimal] (ref-ATSU::URC_SingleCull ats culler 7))
                (ca:[[decimal]] [c0 c1 c2 c3 c4 c5 c6 c7])
                (cw:[decimal] (ref-U|DEC::UC_AddHybridArray ca))
                ;;
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (how-many-tokens:integer (length rt-lst))
                (empty:[decimal] (make-list how-many-tokens 0.0))
                ;;
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Cull culler ats)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    "Operation: Culls the Cold Recovery Positions, recovering RTs"
                    (if (= cw empty)
                        "Currently no RTs can be collected"
                        (format "Currently RTs {} can be recovered with amounts of: {}" [rt-lst cw])
                    )
                ]
                [
                    (format "Succesfully Culled {} RT(s) Tokens with amounts of {} from ATS-Pair {}" [how-many-tokens cw ats])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(map (ref-I|OURONET::OI|UC_FormatTokenAmount) cw)]
            )
        )
    )
    (defun INFO_ATS|DirectRecovery:object{OuronetInfoV4.ClientInfo}
        (patron:string recoverer:string ats:string ra:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                ;;
                ;;THE COST READER IS BOUND FIRST, and that ordering is load-bearing. URCi_
                ;;DirectRecovery carries the op's own state guard, so binding it first makes this
                ;;preview refuse exactly where C_DirectRecovery refuses. Bound last -- as it was --
                ;;the derivations below ran first and a pair with a zero index died on
                ;;"Arithmetic exception: div by zero, decimal" while the op itself gives a clean
                ;;refusal. Pinned by RedTeam/[RT-K]_PreviewParity.repl <<RT-K-001f>>.
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_DirectRecovery recoverer ats ra)))
                ;;
                (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
                (fee:decimal (ref-ATS::UR_DirectRecoveryFee ats))
                (c-rbt-remainder:decimal
                    (if (= fee 0.0)
                        ra
                        (at 0 (ref-U|ATS::UC_PromilleSplit fee ra (ref-DPTF::UR_Decimals c-rbt)))
                    )
                )
                (reward-tokens:[string] (ref-ATS::UR_RewardTokenList ats))
                (release-amounts:[decimal] (ref-ATS::URCv_RTSplitAmounts ats c-rbt-remainder))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Directly Recovers {} {}" [ra c-rbt])
                    (if (= fee 0.0)
                        "Direct Recovery will be executed without any Direct-Recovery Fee"
                        (format "Direct Recovery will be executed with {}‰ (promile) Direct Recovery Fee" [fee])
                    )
                    (format "Direct Recovery will yield {} {} Tokens" [release-amounts reward-tokens])
                ]
                [
                    (format "Succesfully recovered directly {} RBT Token on ATS-Pair" [ra ats])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(map (ref-I|OURONET::OI|UC_FormatTokenAmount) release-amounts)]
            )
        )
    )
    ;; ---- ATS entity-completion: pool config ops (1:1 ATS URCi, IGNIS) ----
    (defun INFO_ATS|RotateOwnership:object{OuronetInfoV4.ClientInfo} (patron:string ats:string new-owner:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount new-owner))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Changes Ownership of ATS-Pair {} to {}" [ats sa])]
                [(format "ATS-Pair {} Ownership succesfully set to {}" [ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_RotateOwnership ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|Control:object{OuronetInfoV4.ClientInfo} (patron:string ats:string can-change-owner:bool syphoning:bool hibernate:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Controls Boolean Properties of ATS-Pair {}" [ats])]
                [(format "Succesfully controlled Properties of ATS-Pair {}" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_Control ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|UpdateRoyalty:object{OuronetInfoV4.ClientInfo} (patron:string ats:string royalty:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Royalty of ATS-Pair {} to {}" [ats royalty])]
                [(format "Royalty of ATS-Pair {} succesfully set to {}" [ats royalty])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_UpdateRoyalty ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [royalty])
        ))
    (defun INFO_ATS|UpdateSyphon:object{OuronetInfoV4.ClientInfo} (patron:string ats:string syphon:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Syphon of ATS-Pair {} to {}" [ats syphon])]
                [(format "Syphon of ATS-Pair {} succesfully set to {}" [ats syphon])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_UpdateSyphon ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [syphon])
        ))
    (defun INFO_ATS|SetHibernationFees:object{OuronetInfoV4.ClientInfo} (patron:string ats:string peak:decimal decay:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Hibernation Fees of ATS-Pair {} (peak {}, decay {})" [ats peak decay])]
                [(format "Hibernation Fees of ATS-Pair {} succesfully set" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetHibernationFees ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [peak decay])
        ))
    (defun INFO_ATS|ToggleParameterLock:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Locks Parameters of ATS-Pair {}" [ats]) (format "Operation: Unlocks Parameters of ATS-Pair {}" [ats]))]
                [(if toggle (format "Parameters of ATS-Pair {} succesfully locked" [ats]) (format "Parameters of ATS-Pair {} succesfully unlocked" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ToggleParameterLock ats toggle)))
                ;;UNLOCKING is not free: ATS::C_ToggleParameterLock hands XI_ToggleParameterLock's
                ;;STOA leg to XE_CollectStoa. Previously hardcoded NoStoaCosts.
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ATS::URCi_ToggleParameterLockStoa ats toggle)) [toggle])
        ))
    (defun INFO_ATS|AddSecondary:object{OuronetInfoV4.ClientInfo} (patron:string ats:string reward-token:string rt-nfr:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Adds Secondary Reward-Token {} to ATS-Pair {}" [reward-token ats])]
                [(format "Secondary Reward-Token {} succesfully added to ATS-Pair {}" [reward-token ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_AddSecondary)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|ControlColdRecoveryFees:object{OuronetInfoV4.ClientInfo} (patron:string ats:string c-nfr:bool c-fr:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Controls Cold-Recovery Fee flags of ATS-Pair {}" [ats])]
                [(format "Cold-Recovery Fee flags of ATS-Pair {} succesfully controlled" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ControlColdRecoveryFees ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|SetColdRecoveryFees:object{OuronetInfoV4.ClientInfo} (patron:string ats:string fee-positions:integer fee-thresholds:[decimal] fee-array:[[decimal]])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets the {} Cold-Recovery Fee positions of ATS-Pair {}" [fee-positions ats])]
                [(format "Cold-Recovery Fees of ATS-Pair {} succesfully set" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetColdRecoveryFees)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|SetColdRecoveryDuration:object{OuronetInfoV4.ClientInfo} (patron:string ats:string soft-or-hard:bool base:integer growth:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Cold-Recovery Duration of ATS-Pair {} (base {}, growth {})" [ats base growth])]
                [(format "Cold-Recovery Duration of ATS-Pair {} succesfully set" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetColdRecoveryDuration ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|ToggleElite:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Elite Mode on ATS-Pair {}" [ats]) (format "Operation: Disables Elite Mode on ATS-Pair {}" [ats]))]
                [(if toggle (format "Elite Mode enabled on ATS-Pair {}" [ats]) (format "Elite Mode disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ToggleElite ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|ToggleUpgrade:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Upgradeability on ATS-Pair {}" [ats]) (format "Operation: Disables Upgradeability on ATS-Pair {}" [ats]))]
                [(if toggle (format "Upgradeability enabled on ATS-Pair {}" [ats]) (format "Upgradeability disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ToggleUpgrade ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|SwitchColdRecovery:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Cold-Recovery on ATS-Pair {}" [ats]) (format "Operation: Disables Cold-Recovery on ATS-Pair {}" [ats]))]
                [(if toggle (format "Cold-Recovery enabled on ATS-Pair {}" [ats]) (format "Cold-Recovery disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SwitchColdRecovery ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|ControlHotRecoveryFee:object{OuronetInfoV4.ClientInfo} (patron:string ats:string h-fr:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Controls Hot-Recovery Fee flag of ATS-Pair {}" [ats])]
                [(format "Hot-Recovery Fee flag of ATS-Pair {} succesfully controlled" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ControlHotRecoveryFee ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|SetHotRecoveryFee:object{OuronetInfoV4.ClientInfo} (patron:string ats:string promile:decimal decay:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Hot-Recovery Fee of ATS-Pair {} ({}‰, decay {})" [ats promile decay])]
                [(format "Hot-Recovery Fee of ATS-Pair {} succesfully set" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetHotRecoveryFees ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [promile])
        ))
    (defun INFO_ATS|SwitchHotRecovery:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Hot-Recovery on ATS-Pair {}" [ats]) (format "Operation: Disables Hot-Recovery on ATS-Pair {}" [ats]))]
                [(if toggle (format "Hot-Recovery enabled on ATS-Pair {}" [ats]) (format "Hot-Recovery disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SwitchHotRecovery ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|SetDirectRecoveryFee:object{OuronetInfoV4.ClientInfo} (patron:string ats:string promile:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Direct-Recovery Fee of ATS-Pair {} to {}‰" [ats promile])]
                [(format "Direct-Recovery Fee of ATS-Pair {} succesfully set to {}‰" [ats promile])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetDirectRecoveryFee ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [promile])
        ))
    (defun INFO_ATS|SwitchDirectRecovery:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Direct-Recovery on ATS-Pair {}" [ats]) (format "Operation: Disables Direct-Recovery on ATS-Pair {}" [ats]))]
                [(if toggle (format "Direct-Recovery enabled on ATS-Pair {}" [ats]) (format "Direct-Recovery disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SwitchDirectRecovery ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Pending Branding for ATS-Pair {}" [entity-id])]
                [(format "Pending Branding for ATS-Pair {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrades Branding for ATS-Pair {} for {} month(s)" [entity-id months])]
                [(format "ATS-Pair {} succesfully upgraded for {} month(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ATS::URCi_UpgradeBranding months)) [])
        ))
    (defun INFO_ATS|Issue:object{OuronetInfoV4.ClientInfo} (patron:string account:string ats:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues {} ATS-Pair(s) on Account {}" [(length ats) sa])]
                [(format "ATS-Pair Issuance of {} succesfully completed" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-ATS::URCi_IssueGas (length ats)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ATS::URCi_IssueStoa (length ats))) [])
        ))
    ;; ---- ATS entity-completion: staking / recovery ops (1:1 ATSU URCi, IGNIS) ----
    (defun INFO_ATS|Fuel:object{OuronetInfoV4.ClientInfo} (patron:string fueler:string ats:string reward-token:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount fueler))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Fuels {} {} into ATS-Pair {}" [amount reward-token ats])]
                [(format "Succesfully fueled {} {} into ATS-Pair {} from Account {}" [amount reward-token ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Fuel fueler ats reward-token amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)])
        ))
    (defun INFO_ATS|HotRecovery:object{OuronetInfoV4.ClientInfo} (patron:string recoverer:string ats:string ra:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Places {} into Hot Recovery on ATS-Pair {}" [ra ats])]
                [(format "Succesfully placed {} into Hot Recovery on ATS-Pair {}" [ra ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_HotRecovery recoverer ats ra)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [(ref-I|OURONET::OI|UC_FormatTokenAmount ra)])
        ))
    (defun INFO_ATS|KickStart:object{OuronetInfoV4.ClientInfo} (patron:string kickstarter:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: KickStarts ATS-Pair {} with RT amounts {} for {} RBT" [ats rt-amounts rbt-request-amount])]
                [(format "Succesfully kickstarted ATS-Pair {}" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_KickStart kickstarter ats rt-amounts rbt-request-amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [(ref-I|OURONET::OI|UC_FormatTokenAmount rbt-request-amount)])
        ))
    (defun INFO_ATS|Redeem:object{OuronetInfoV4.ClientInfo} (patron:string redeemer:string id:string nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Redeems {} Nonce {} on its ATS-Pair" [id nonce])]
                [(format "Succesfully redeemed {} Nonce {}" [id nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Redeem redeemer id nonce)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|Reverse:object{OuronetInfoV4.ClientInfo} (patron:string recoverer:string id:string nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Reverses (Recovers) {} Nonce {}" [id nonce])]
                [(format "Succesfully reversed {} Nonce {}" [id nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Recover recoverer id nonce)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|Syphon:object{OuronetInfoV4.ClientInfo} (patron:string syphon-target:string ats:string syphon-amounts:[decimal])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount syphon-target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Syphons {} from ATS-Pair {} to {}" [syphon-amounts ats sa])]
                [(format "Succesfully syphoned from ATS-Pair {} to {}" [ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Syphon syphon-target ats syphon-amounts)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [syphon-amounts])
        ))
    (defun INFO_ATS|WithdrawRoyalties:object{OuronetInfoV4.ClientInfo} (patron:string ats:string target:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Withdraws accrued Royalties of ATS-Pair {} to {}" [ats sa])]
                [(format "Succesfully withdrew Royalties of ATS-Pair {} to {}" [ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_WithdrawRoyalties ats target)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    ;; ---- ATS entity-completion: composite / hot-rbt ops (reuse existing readers) ----
    (defun INFO_ATS|VestedCoil:object{OuronetInfoV4.ClientInfo}
        (patron:string coiler-vester:string ats:string coil-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-VST:module{VestingV5} VST)
                ;;
                (coil-data:object{AutostakeV4.CoilData} (ref-ATS::URC_RewardBearingTokenAmounts ats coil-token amount))
                (c-rbt:string (at "rbt-id" coil-data))
                (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (ref-ATSU::URCi_Coil coiler-vester ats coil-token amount)
                          (ref-VST::URCi_Vest coiler-vester target-account c-rbt c-rbt-amount offset duration milestones) ] []))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Coils {} {} on ATS-Pair {} and Vests the {} output to {} across {} milestone(s)" [amount coil-token ats c-rbt sa milestones])]
                [(format "Succesfully coiled and vested {} {} generating {} {} to {}" [amount coil-token c-rbt-amount c-rbt sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt-amount) milestones])
        ))
    (defun INFO_ATS|VestedCurl:object{OuronetInfoV4.ClientInfo}
        (patron:string curler-vester:string ats1:string ats2:string curl-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-VST:module{VestingV5} VST)
                ;;
                (coil1-data:object{AutostakeV4.CoilData} (ref-ATS::URC_RewardBearingTokenAmounts ats1 curl-token amount))
                (coil2-data:object{AutostakeV4.CoilData} (ref-ATS::URC_RewardBearingTokenAmounts ats2 (at "rbt-id" coil1-data) (at "rbt-amount" coil1-data)))
                (c-rbt2:string (at "rbt-id" coil2-data))
                (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (ref-ATSU::URCi_Curl curler-vester ats1 ats2 curl-token amount)
                          (ref-VST::URCi_Vest curler-vester target-account c-rbt2 c-rbt2-amount offset duration milestones) ] []))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Curls {} {} across ATS-Pairs {} and {} and Vests the {} output to {} across {} milestone(s)" [amount curl-token ats1 ats2 c-rbt2 sa milestones])]
                [(format "Succesfully curled and vested {} {} generating {} {} to {}" [amount curl-token c-rbt2-amount c-rbt2 sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt2-amount) milestones])
        ))
    (defun INFO_ATS|HOT-RBT|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Pending Branding for Hot-RBT {}" [entity-id])]
                [(format "Pending Branding for Hot-RBT {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|HOT-RBT|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrades Branding for Hot-RBT {} for {} month(s)" [entity-id months])]
                [(format "Hot-RBT {} succesfully upgraded for {} month(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPOF::URCi_UpgradeBranding months)) [])
        ))
    (defun INFO_ATS|HOT-RBT|Repurpose:object{OuronetInfoV4.ClientInfo} (patron:string hot-rbt:string nonce:integer repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (ref-VST:module{VestingV5} VST)
                (nonce-holder:string (ref-DPOF::UR_NonceHolder hot-rbt nonce))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Hot-RBT {} Nonce {} to {}" [hot-rbt nonce sa])]
                [(format "Hot-RBT {} Nonce {} succesfully repurposed to {}" [hot-rbt nonce sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeOrtoFungible hot-rbt nonce nonce-holder repurpose-to)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|AddHotRBT:object{OuronetInfoV4.ClientInfo} (patron:string ats:string hot-rbt:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Adds Hot-RBT {} to ATS-Pair {}" [hot-rbt ats])]
                [(format "Hot-RBT {} succesfully added to ATS-Pair {}" [hot-rbt ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_AddHotRBT ats hot-rbt)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|RemoveSecondary:object{OuronetInfoV4.ClientInfo} (patron:string remover:string ats:string reward-token:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount remover))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Removes Secondary Reward-Token {} from ATS-Pair {}" [reward-token ats])]
                [(format "Secondary Reward-Token {} succesfully removed from ATS-Pair {} (balance returned to {})" [reward-token ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_RemoveSecondary remover ats reward-token)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    ;; [LIQUID]
    (defun INFO_LIQUID|UnwrapUrStoa:object{OuronetInfoV4.ClientInfo}
        (patron:string unwrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV4} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount unwrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unwraps {} UrStoa to the Payment Key of the Unwrapper {}" [amount uw])]
                [(format "Succesfully unwrapped {} UrStoa to the Payment Key of the Unwrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_UnwrapUrStoa unwrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|WrapUrStoa:object{OuronetInfoV4.ClientInfo}
        (patron:string wrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV4} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount wrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wraps {} UrStoa to the Payment Key of the Wrapper {}" [amount uw])]
                [(format "Succesfully wrapped {} UrStoa to the Payment Key of the Wrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_WrapUrStoa wrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|UnwrapStoa:object{OuronetInfoV4.ClientInfo}
        (patron:string unwrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV4} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount unwrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unwraps {} Stoa to the Payment Key of the Unwrapper {}" [amount uw])]
                [(format "Succesfully unwrapped {} Stoa to the Payment Key of the Unwrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_UnwrapStoa unwrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|WrapStoa:object{OuronetInfoV4.ClientInfo}
        (patron:string wrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV4} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount wrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wraps {} Stoa to the Payment Key of the Wrapper {}" [amount uw])]
                [(format "Succesfully wrapped {} Stoa to the Payment Key of the Wrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_WrapStoa wrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    ;;
    (defun INFO_ORBR|Compress:object{OuronetInfoV4.ClientInfo}
        (client:string ignis-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount client))
                (ignis-to-ouro:[decimal] (ref-ORBR::URCv_Compress ignis-amount))
                (ouro-remainder-amount:decimal (at 0 ignis-to-ouro))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Compresses {} Ignis GAS generating Ouroboros on {} with 98.5% efficiency; 1.5% is lost as Compression Fee" [ignis-amount sa])
                    "Only whole Ignis GAS Amounts greater than or equal to 1.0 can be used for Compression"
                    "Output depends on Ouroboros Price. A price of less than 1.00$ is treated as 1.00$ for Compression Math."
                ]
                [(format "Succesfully compressed {} Ignis GAS generating {} Ouroboros on {}" [ignis-amount ouro-remainder-amount sa])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_ORBR|Sublimate:object{OuronetInfoV4.ClientInfo}
        (client:string target:string ouro-amount:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (sa1:string (ref-I|OURONET::OI|UC_ShortAccount client))
                (sa2:string (ref-I|OURONET::OI|UC_ShortAccount target))
                ;;
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ouro-precision:integer (ref-DPTF::UR_Decimals ouro-id))
                (ouro-split:[decimal] (ref-U|ATS::UC_PromilleSplit 10.0 ouro-amount ouro-precision))
                (ouro-remainder-amount:decimal (at 0 ouro-split))
                (ignis-amount:decimal (ref-ORBR::URCv_Sublimate ouro-remainder-amount))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if (= client target)
                        (format "Operation: Sublimates {} Ouroboros from {} for self usage, generating IGNIS with 99.0% efficiency; 1.0% is lost as Sublimation Fee" [ouro-amount sa1])
                        (format "Operation: Sublimates {} Ouroboros from {}, generating IGNIS on {} with 99.0% efficiency; 1.0% is lost as Sublimation Fee." [ouro-amount sa1 sa2])
                    )
                    "Only Ouroboros Amounts greater than or equal to 1.0 can be used for Sublimation"
                    "Output depends on Ouroboros Price. A price of less than 1.00$ is treated as 1.00$ for Sublimation Math."
                ]
                [
                    (if (= client target)
                        (format "Succesfully sublimated {} Ouro for self usage, generating {} Ignis GAS on {}" [ouro-amount ignis-amount sa1])
                        (format "Succesfully sublimated {} Ouro from {} to {}, generating {} Ignis GAS" [ouro-amount sa1 sa2 ignis-amount])
                    )
                   
                ]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_ORBR|SublimateV2:object{OuronetInfoV4.ClientInfo}
        (client:string target:string ouro-amount:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (sa1:string (ref-I|OURONET::OI|UC_ShortAccount client))
                (sa2:string (ref-I|OURONET::OI|UC_ShortAccount target))
                ;;
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ouro-remainder-amount:decimal (at 0 (ref-U|ATS::UC_PromilleSplit 10.0 ouro-amount (ref-DPTF::UR_Decimals ouro-id))))
                (ignis-amount:decimal (ref-ORBR::URCv_Sublimate ouro-remainder-amount))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sublimates {} Ouroboros (positive-supply V2) from {} generating IGNIS on {} at 99.0% efficiency; 1.0% Sublimation Fee" [ouro-amount sa1 sa2])]
                [(format "Succesfully sublimated {} Ouro from {} to {}, generating {} Ignis GAS" [ouro-amount sa1 sa2 ignis-amount])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_ORBR|WithdrawFees:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string target:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (st:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Withdraws collected standard-mode DPTF Fees of {} to {}" [id st])]
                [(format "Succesfully withdrew DPTF Fees for {} to Account {}" [id st])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ORBR::URCi_WithdrawFees id target)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    ;;  [SWP]
    (defun INFO_SWP|ChangeOwnership:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string new-owner:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount new-owner))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Changes Ownership of SWP-Pair {} to {}" [swpair sa])]
                [(format "Succesfully changed ownership of SWP-Pair {} to {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_ChangeOwnership swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|ModifyCanChangeOwner:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string new-boolean:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Modifies <can-change-owner> of SWP-Pair {} to {}" [swpair new-boolean])]
                [(format "Succesfully updated <can-change-owner> of SWP-Pair {} to {}" [swpair new-boolean])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_ModifyCanChangeOwner swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|ModifyWeights:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string new-weights:[decimal])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Modifies weights of SWP-Pair {} to {}" [swpair new-weights])]
                [(format "Succesfully updated SWP-Pair {} weights to {}" [swpair new-weights])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_ModifyWeights swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|ToggleAddLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_ToggleAddLiquidity swpair toggle)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Enables adding liquidity for SWP-Pair {}" [swpair])
                        (format "Operation: Disables adding liquidity for SWP-Pair {}" [swpair])
                    )
                ]
                [
                    (if toggle
                        (format "Succesfully enabled adding liquidity for SWP-Pair {}" [swpair])
                        (format "Succesfully disabled adding liquidity for SWP-Pair {}" [swpair])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_SWP|ToggleSwapCapability:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_ToggleSwapCapability swpair toggle)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Enables swapping for SWP-Pair {}" [swpair])
                        (format "Operation: Disables swapping for SWP-Pair {}" [swpair])
                    )
                ]
                [
                    (if toggle
                        (format "Succesfully enabled swapping for SWP-Pair {}" [swpair])
                        (format "Succesfully disabled swapping for SWP-Pair {}" [swpair])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_SWP|EnableFrozenLP:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
                ;;
                (lp-id:string (ref-SWP::UR_TokenLP swpair))
                (current-frozen-link:string (ref-DPTF::UR_Frozen lp-id))
                (is-stoa-zero:bool (ref-IGNIS::URC_IsNativeGasZero))
                ;;
                (kfp-issue:decimal (ref-DALOS::UR_UsagePrice "dptf"))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_EnableFrozenLP patron swpair)))
                (kfp:decimal
                    (if is-stoa-zero
                        0.0
                        (if (= current-frozen-link BAR)
                            kfp-issue 0.0
                        )
                    )
                )
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    
                    (format "Operation: Enables the Frozen LP Functionality for the SWP-Pair {} " [swpair])
                    (if (= current-frozen-link BAR)
                        (format "Also Issues a Frozen Link for the LP {}" [lp-id])
                        (format "Doesnt Issue a Frozen Link for the LP {} as it already exists with {}" 
                            [lp-id current-frozen-link]
                        )
                    )
                ]
                [
                    (if (= current-frozen-link BAR)
                        (format 
                            "Succesfully Issued Frozen LP and enabled Frozen LP Functionality on SWP-Pair {}" 
                            [swpair]
                        )
                        (format 
                            "Succesfully enabled Frozen LP Functionality on SWP-Pair {}, without issuing a Frozen LP, as it allready exists with id {}" 
                            [swpair current-frozen-link]
                        )
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron kfp)
                []
            )
        )
    )
    (defun INFO_SWP|EnableSleepingLP:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
                ;;
                (lp-id:string (ref-SWP::UR_TokenLP swpair))
                (current-sleeping-link:string (ref-DPTF::UR_Sleeping lp-id))
                (is-stoa-zero:bool (ref-IGNIS::URC_IsNativeGasZero))
                ;;
                (kfp-issue:decimal (ref-DALOS::UR_UsagePrice "dpmf"))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_EnableSleepingLP patron swpair)))
                (kfp:decimal
                    (if is-stoa-zero
                        0.0
                        (if (= current-sleeping-link BAR)
                            kfp-issue 0.0
                        )
                    )
                )
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    
                    (format "Operation: Enables the Sleeping LP Functionality for the SWP-Pair {} " [swpair])
                    (if (= current-sleeping-link BAR)
                        (format "Also Issues a Sleeping Link for the LP {}" [lp-id])
                        (format "Doesnt Issue a Sleeping Link for the LP {} as it already exists with {}" 
                            [lp-id current-sleeping-link]
                        )
                    )
                ]
                [
                    (if (= current-sleeping-link BAR)
                        (format 
                            "Succesfully Issued Sleeping LP and enabled Sleeping LP Functionality on SWP-Pair {}" 
                            [swpair]
                        )
                        (format 
                            "Succesfully enabled Sleeping LP Functionality on SWP-Pair {}, without issuing a Sleeping LP, as it allready exists with id {}" 
                            [swpair current-sleeping-link]
                        )
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron kfp)
                []
            )
        )
    )
    (defun INFO_SWP|UpdateAmplifier:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string amp:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Amplifier of SWP-Pair {} to {}" [swpair amp])]
                [(format "Amplifier of SWP-Pair {} succesfully set to {}" [swpair amp])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_UpdateAmplifier swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [amp])
        ))
    (defun INFO_SWP|UpdateFee:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string new-fee:decimal lp-or-special:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates {} Fee of SWP-Pair {} to {}" [(if lp-or-special "LP" "Special") swpair new-fee])]
                [(format "Fee of SWP-Pair {} succesfully set to {}" [swpair new-fee])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_UpdateFee swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [new-fee])
        ))
    (defun INFO_SWP|UpdateSpecialFeeTargets:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string targets:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Special-Fee targets of SWP-Pair {} to {}" [swpair targets])]
                [(format "Special-Fee targets of SWP-Pair {} succesfully updated" [swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_UpdateSpecialFeeTargets swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [targets])
        ))
    (defun INFO_SWP|ToggleFeeLock:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Locks Fee Settings of SWP-Pair {}" [swpair]) (format "Operation: Unlocks Fee Settings of SWP-Pair {}" [swpair]))]
                [(if toggle (format "Fee Settings of SWP-Pair {} succesfully locked" [swpair]) (format "Fee Settings of SWP-Pair {} succesfully unlocked" [swpair]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_ToggleFeeLock swpair toggle)))
                ;;UNLOCKING is not free: SWP::C_ToggleFeeLock hands XI_ToggleFeeLock's STOA leg to
                ;;XE_CollectStoa. Previously hardcoded NoStoaCosts, which quoted the unlock as free.
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SWP::URCi_ToggleFeeLockStoa swpair toggle)) [toggle])
        ))
    (defun INFO_SWP|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Pending Branding for SWP-Pair {}" [entity-id])]
                [(format "Pending Branding for SWP-Pair {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrades Branding for SWP-Pair {} for {} month(s)" [entity-id months])]
                [(format "SWP-Pair {} succesfully upgraded for {} month(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SWP::URCi_UpgradeBranding months)) [])
        ))
    (defun INFO_SWP|UpdatePendingBrandingLPs:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string entity-pos:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Pending LP-Branding for SWP-Pair {} entity-position {}" [swpair entity-pos])]
                [(format "Pending LP-Branding for SWP-Pair {} entity-position {} updated" [swpair entity-pos])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_UpdatePendingBrandingLPs swpair entity-pos)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|UpgradeBrandingLPs:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string entity-pos:integer months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrades LP-Branding for SWP-Pair {} entity-position {} for {} month(s)" [swpair entity-pos months])]
                [(format "LP-Branding for SWP-Pair {} entity-position {} upgraded for {} month(s)!" [swpair entity-pos months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SWPLC::URCi_UpgradeBrandingLPs months)) [])
        ))
    (defun INFO_SWP|Fuel:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                ;;
                (pool-tokens:[string] (ref-SWP::UR_PoolTokens swpair))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_Fuel account swpair input-amounts true)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    
                    (format "Operation: Fuels SWP-Pair {} " [swpair])
                    (format "Fueling with {} {} without issuing LP Tokens, increases LP Value" [input-amounts pool-tokens])
                    "WARNING: Spent tokens can never be recovered, permanently increasing LP Value"
                ]
                [(format "Succesfully fueled SWP-Pair {} with Token Amounts {}" [swpair input-amounts])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|Firestarter:object{OuronetInfoV4.ClientInfo}
        (firestarter:string)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                ;;
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                ;;
                (input-ids:[string] [wstoa-id])
                (input-amounts:[decimal] [10.0])
                (output-id:string ouro-id)
                ;;
                (swpair:string (ref-SWP::UR_PrimordialPool))
                (pool-type:string (ref-U|SWP::UC_PoolType swpair))
                (dsid:object{UtilitySwpV3.DirectSwapInputData}
                    (ref-U|SWP::UDC_DirectSwapInputData input-ids input-amounts output-id)
                )
                ;;
                (fees:object{UtilitySwpV3.SwapFeez} (ref-SWPL::UDC_PoolFees swpair))
                (A:decimal (ref-SWP::UR_Amplifier swpair))
                (X:[decimal] (ref-SWP::UR_PoolTokenSupplies swpair))
                (X-prec:[integer] (ref-SWP::UR_PoolTokenPrecisions swpair))
                
                (input-positions:[integer] (ref-SWPI::URCv_PoolTokenPositions swpair input-ids))
                (output-position:integer (ref-SWP::URv_PoolTokenPosition swpair output-id))
                (W:[decimal] (ref-SWP::UR_Weigths swpair))
                (dtso:object{UtilitySwpV3.DirectTaxedSwapOutput}
                    (ref-SWPI::UC_BareboneSwapWithFeez firestarter pool-type dsid fees A X X-prec input-positions output-position W)
                )
                (gained-ouro:decimal (at "o-id-netto" dtso))
                ;;
                (ouro-precision:integer (ref-DPTF::UR_Decimals ouro-id))
                (ouro-split:[decimal] (ref-U|ATS::UC_PromilleSplit 10.0 gained-ouro ouro-precision))
                (ouro-remainder-amount:decimal (at 0 ouro-split))
                (ignis-amount:decimal (ref-ORBR::URCv_Sublimate ouro-remainder-amount))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Uses 10 Native Stoa as Fuel to create Ignis GAS"]
                [(format "Succesfully used 10 Stoa to generate {} IGNIS with no IGNIS Costs" [ignis-amount])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    ;;
    ;; ---- SWP entity-completion: issue ops (all share SWPI|URCi_Issue [IGNIS] + dptf+swp [STOA]) ----
    (defun INFO_SWP|IssueStable:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Stable SWP-Pair with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Stable SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_Issue account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron
                    ;;OVER-QUOTE FIXED (2026-09-14). This quoted (+ UsagePrice "dptf" "swp") -- the
                    ;;figure the DEFPACT pool-issue path (MTX-SWP) charges -- while the SINGLE-TX path
                    ;;this previews charges UC_StoaPrice "issue-swp-pair" via SWPI::C_Issue. Measured
                    ;;600.0 quoted against 500.0 charged. The three *Pool previews keep the MTX figure,
                    ;;because for them it is the right one. Pinned by
                    ;;`Stage_01/[6.2+3]_DPTF-SWP_Issuance-Only.repl <<SWP-ISSUE-INFO>>`.
                    (ref-SWPI::URCi_IssueStoa)) [])
        ))
    (defun INFO_SWP|IssueStandard:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Standard SWP-Pair with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Standard SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_Issue account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron
                    ;;OVER-QUOTE FIXED (2026-09-14). This quoted (+ UsagePrice "dptf" "swp") -- the
                    ;;figure the DEFPACT pool-issue path (MTX-SWP) charges -- while the SINGLE-TX path
                    ;;this previews charges UC_StoaPrice "issue-swp-pair" via SWPI::C_Issue. Measured
                    ;;600.0 quoted against 500.0 charged. The three *Pool previews keep the MTX figure,
                    ;;because for them it is the right one. Pinned by
                    ;;`Stage_01/[6.2+3]_DPTF-SWP_Issuance-Only.repl <<SWP-ISSUE-INFO>>`.
                    (ref-SWPI::URCi_IssueStoa)) [])
        ))
    (defun INFO_SWP|IssueWeighted:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Weighted SWP-Pair with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Weighted SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_Issue account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron
                    ;;OVER-QUOTE FIXED (2026-09-14). This quoted (+ UsagePrice "dptf" "swp") -- the
                    ;;figure the DEFPACT pool-issue path (MTX-SWP) charges -- while the SINGLE-TX path
                    ;;this previews charges UC_StoaPrice "issue-swp-pair" via SWPI::C_Issue. Measured
                    ;;600.0 quoted against 500.0 charged. The three *Pool previews keep the MTX figure,
                    ;;because for them it is the right one. Pinned by
                    ;;`Stage_01/[6.2+3]_DPTF-SWP_Issuance-Only.repl <<SWP-ISSUE-INFO>>`.
                    (ref-SWPI::URCi_IssueStoa)) [])
        ))
    (defun INFO_SWP|IssueStablePool:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Stable SWP-Pair (multistep) with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Stable SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_IssuePool account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (+ (ref-DALOS::UR_UsagePrice "dptf") (ref-DALOS::UR_UsagePrice "swp"))) [])
        ))
    (defun INFO_SWP|IssueStandardPool:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Standard SWP-Pair (multistep) with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Standard SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_IssuePool account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (+ (ref-DALOS::UR_UsagePrice "dptf") (ref-DALOS::UR_UsagePrice "swp"))) [])
        ))
    (defun INFO_SWP|IssueWeightedPool:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Weighted SWP-Pair (multistep) with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Weighted SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_IssuePool account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (+ (ref-DALOS::UR_UsagePrice "dptf") (ref-DALOS::UR_UsagePrice "swp"))) [])
        ))
    ;; ---- SWP entity-completion: swaps (direct -> SWPU|URCi_Swap ; smart -> URCi_SmartSwap / URCi_SmartSwapWithBundle) ----
    (defun INFO_SWP|SingleSwapNoSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-id:string input-amount:decimal output-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_SpawnSlippageBounds swpair [input-id] [input-amount] output-id -1.0))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Swaps {} {} to {} on SWP-Pair {} (no slippage protection)" [input-amount input-id output-id swpair])]
                [(format "Succesfully swapped {} {} to {} on SWP-Pair {}" [input-amount input-id output-id swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_Swap account swpair [input-id] [input-amount] output-id -1.0 bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SingleSwapWithSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (slippage:decimal (at "slippage-percent" slippage-bounds))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Swaps {} {} to {} on SWP-Pair {} (slippage {}%)" [input-amount input-id output-id swpair slippage])]
                [(format "Succesfully swapped {} {} to {} on SWP-Pair {}" [input-amount input-id output-id swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_Swap account swpair [input-id] [input-amount] output-id slippage slippage-bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|MultiSwapNoSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_SpawnSlippageBounds swpair input-ids input-amounts output-id -1.0))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Multi-swaps {} to {} on SWP-Pair {} (no slippage protection)" [input-ids output-id swpair])]
                [(format "Succesfully multi-swapped {} to {} on SWP-Pair {}" [input-ids output-id swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_Swap account swpair input-ids input-amounts output-id -1.0 bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|MultiSwapWithSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string slippage-bounds:object{SwapperUsageV4.Slippage})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (slippage:decimal (at "slippage-percent" slippage-bounds))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Multi-swaps {} to {} on SWP-Pair {} (slippage {}%)" [input-ids output-id swpair slippage])]
                [(format "Succesfully multi-swapped {} to {} on SWP-Pair {}" [input-ids output-id swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_Swap account swpair input-ids input-amounts output-id slippage slippage-bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SmartSwapNoSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string input-id:string input-amount:decimal output-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_SpawnSmartSwapSlippageBounds input-id input-amount output-id -1.0))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Smart-swaps {} {} to {} (auto-routed, no slippage protection)" [input-amount input-id output-id])]
                [(format "Succesfully smart-swapped {} {} to {}" [input-amount input-id output-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_SmartSwap account input-id input-amount output-id -1.0 bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SmartSwapWithSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (slippage:decimal (at "slippage-percent" slippage-bounds))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Smart-swaps {} {} to {} (auto-routed, slippage {}%)" [input-amount input-id output-id slippage])]
                [(format "Succesfully smart-swapped {} {} to {}" [input-amount input-id output-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_SmartSwap account input-id input-amount output-id slippage slippage-bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SmartSwapNoSlippageBundle:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string input-id:string input-amount:decimal output-id:string bundle:object{SwapperUsageV4.SmartSwapPathBundle})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_Slippage 0.0 0 0.0))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Smart-swaps {} {} to {} via a provided route bundle (no slippage protection)" [input-amount input-id output-id])]
                [(format "Succesfully smart-swapped {} {} to {} via bundle" [input-amount input-id output-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_SmartSwapWithBundle account input-id input-amount output-id -1.0 bounds bundle)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SmartSwapWithSlippageBundle:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage} bundle:object{SwapperUsageV4.SmartSwapPathBundle})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (slippage:decimal (at "slippage-percent" slippage-bounds))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Smart-swaps {} {} to {} via a provided route bundle (slippage {}%)" [input-amount input-id output-id slippage])]
                [(format "Succesfully smart-swapped {} {} to {} via bundle" [input-amount input-id output-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_SmartSwapWithBundle account input-id input-amount output-id slippage slippage-bounds bundle)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    ;;
    (defun INFO_SWP|AddLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                ;;the CLAD is read from SWPLC's own twin of the pricing reader, so the DECLARED tax
                ;;and the CHARGED tax come from one place and the two collection flags are never
                ;;restated here. See UC_LiquidityTaxDeclaration.
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddStandardLiquidityClad account swpair input-amounts stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Standard (native-LP) Liquidity to SWP-Pair {} with amounts {}" [swpair input-amounts])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Standard Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddStandardLiquidity account swpair input-amounts stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [input-amounts])
        ))
    (defun INFO_SWP|AddStandardLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                ;;the CLAD is read from SWPLC's own twin of the pricing reader, so the DECLARED tax
                ;;and the CHARGED tax come from one place and the two collection flags are never
                ;;restated here. See UC_LiquidityTaxDeclaration.
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddStandardLiquidityClad account swpair input-amounts stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Standard (native-LP) Liquidity to SWP-Pair {} with amounts {} (multistep)" [swpair input-amounts])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Standard Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddStandardLiquidity account swpair input-amounts stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [input-amounts])
        ))
    (defun INFO_SWP|AddIcedLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        ;;THE POOL'S OWN GATE, RUN BEFORE THE QUOTE IS PRICED. `UEV_AddChilledLiquidity` refuses
        ;;this door on a pair without frozen LP, with the message reproduced below -- but it refuses
        ;;in STEP 1 of the defpact, after step 0 has already collected the initiation fee. So the
        ;;quote is the only chance the caller has to learn the door is shut before paying for it.
        ;;Until this line, the preview instead died on `DPTF ID | does not exist`: with frozen LP
        ;;off, the frozen-token getter returns the BAR sentinel and it reached a token-existence
        ;;check -- true, and naming the separator as if it were a token.
        ;;It must precede the binding group below, which prices the CLAD and reads that very token.
        ;;Only the frozen-LP half is checked here: the asymmetry half of UEV_AddChilledLiquidity
        ;;depends on the amounts, which is transient, and family K validates what the caller cannot
        ;;change. Pinned by RedTeam/[RT-K]_PreviewParity.repl <<RT-K-005a/b>>.
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            (enforce
                (ref-SWP::UR_IzFrozenLP swpair)
                (format "Frozen LP Functionality is not enabled on Swpair {}" [swpair])
            )
        )
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                ;;the CLAD is read from SWPLC's own twin of the pricing reader, so the DECLARED tax
                ;;and the CHARGED tax come from one place and the two collection flags are never
                ;;restated here. See UC_LiquidityTaxDeclaration.
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddIcedLiquidityClad account swpair input-amounts stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Iced Liquidity to SWP-Pair {} with amounts {}" [swpair input-amounts])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Iced Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddIcedLiquidity account swpair input-amounts stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [input-amounts])
        ))
    (defun INFO_SWP|AddGlacialLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        ;;THE POOL'S OWN GATE, RUN BEFORE THE QUOTE IS PRICED. `UEV_AddChilledLiquidity` refuses
        ;;this door on a pair without frozen LP, with the message reproduced below -- but it refuses
        ;;in STEP 1 of the defpact, after step 0 has already collected the initiation fee. So the
        ;;quote is the only chance the caller has to learn the door is shut before paying for it.
        ;;Until this line, the preview instead died on `DPTF ID | does not exist`: with frozen LP
        ;;off, the frozen-token getter returns the BAR sentinel and it reached a token-existence
        ;;check -- true, and naming the separator as if it were a token.
        ;;It must precede the binding group below, which prices the CLAD and reads that very token.
        ;;Only the frozen-LP half is checked here: the asymmetry half of UEV_AddChilledLiquidity
        ;;depends on the amounts, which is transient, and family K validates what the caller cannot
        ;;change. Pinned by RedTeam/[RT-K]_PreviewParity.repl <<RT-K-005a/b>>.
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            (enforce
                (ref-SWP::UR_IzFrozenLP swpair)
                (format "Frozen LP Functionality is not enabled on Swpair {}" [swpair])
            )
        )
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                ;;the CLAD is read from SWPLC's own twin of the pricing reader, so the DECLARED tax
                ;;and the CHARGED tax come from one place and the two collection flags are never
                ;;restated here. See UC_LiquidityTaxDeclaration.
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddGlacialLiquidityClad account swpair input-amounts stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Glacial Liquidity to SWP-Pair {} with amounts {}" [swpair input-amounts])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Glacial Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddGlacialLiquidity account swpair input-amounts stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [input-amounts])
        ))
    (defun INFO_SWP|AddFrozenLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string frozen-dptf:string input-amount:decimal stoa-pid:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                ;;the CLAD is read from SWPLC's own twin of the pricing reader, so the DECLARED tax
                ;;and the CHARGED tax come from one place and the two collection flags are never
                ;;restated here. See UC_LiquidityTaxDeclaration.
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddFrozenLiquidityClad account swpair frozen-dptf input-amount stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Frozen Liquidity ({} {}) to SWP-Pair {}" [input-amount frozen-dptf swpair])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Frozen Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddFrozenLiquidity account swpair frozen-dptf input-amount stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [(ref-I|OURONET::OI|UC_FormatTokenAmount input-amount)])
        ))
    (defun INFO_SWP|AddSleepingLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string sleeping-dpof:string nonce:integer stoa-pid:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                ;;the CLAD is read from SWPLC's own twin of the pricing reader, so the DECLARED tax
                ;;and the CHARGED tax come from one place and the two collection flags are never
                ;;restated here. See UC_LiquidityTaxDeclaration.
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddSleepingLiquidityClad account swpair sleeping-dpof nonce stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Sleeping Liquidity ({} Nonce {}) to SWP-Pair {}" [sleeping-dpof nonce swpair])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Sleeping Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddSleepingLiquidity account swpair sleeping-dpof nonce stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [nonce])
        ))
    (defun INFO_SWP|RemoveLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string lp-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                ;;
                (pool-token-ids:[string] (ref-SWP::UR_PoolTokens swpair))
                (lp-id:string (ref-SWP::UR_TokenLP swpair))
                (pt-output-amounts:[decimal] (ref-SWPL::URC_LpBreakAmounts swpair lp-amount))
                ;;
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_RemoveLiquidity account swpair lp-amount)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    
                    (format "Operation: Removes Liquidity on SWP-Pair {}" [swpair])
                    (format "Unfolding {} {} (LP-Tokens)." [lp-amount lp-id])
                    (format "This generates {} {}" [pt-output-amounts pool-token-ids])
                ]
                [(format "Removed {} LP Tokens from SWP-Pair {}, yielding {} of all Pool Tokens" [lp-amount swpair pt-output-amounts])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    ;;
    ;;[DALOS-INFO] — relocated from INFO-ZERO (Phase 1.2). Pure presentation; wrap IGNIS's DALOS|URCi_*.
    (defun INFO_DALOS|ControlSmartAccount:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                ;;
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_ControlSmartAccount account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Execute Smart Account Control."]
                [(format "Smart Ouronet Account {} controlled succesfully" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|DeploySmartAccount:object{OuronetInfoV4.ClientInfo} (account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                ;;
                (is-stoa-zero:bool (ref-IGNIS::URC_IsNativeGasZero))
                (kfp:decimal (ref-IGNIS::DALOS|URCi_DeploySmartAccount))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Deploy a Smart Ouronet Account."]
                [(format "Smart Ouronet Account {} deployed succesfully" [sa])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (if is-stoa-zero (ref-I|OURONET::OI|UDC_NoStoaCosts) (ref-I|OURONET::OI|UDC_FullStoaCosts kfp))
                []
            )
        )
    )
    (defun INFO_DALOS|DeployStandardAccount:object{OuronetInfoV4.ClientInfo} (account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                ;;
                (is-stoa-zero:bool (ref-IGNIS::URC_IsNativeGasZero))
                (kfp:decimal (ref-IGNIS::DALOS|URCi_DeployStandardAccount))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Deploy a Standard Ouronet Account."]
                [(format "Standard Ouronet Account {} deployed succesfully" [sa])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (if is-stoa-zero (ref-I|OURONET::OI|UDC_NoStoaCosts) (ref-I|OURONET::OI|UDC_FullStoaCosts kfp))
                []
            )
        )
    )
    (defun INFO_DALOS|RotateGovernor:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                ;;
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_RotateGovernor account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Rotate the Governor-Guard of an Ouronet Account."]
                [(format "Ouronet Account {} Governor-Guard rotated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|RotateGuard:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                ;;
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_RotateGuard account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Rotate the Primary-Guard of an Ouronet Account."]
                [(format "Ouronet Account {} Primary-Guard rotated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|RotateStoa:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                ;;
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_RotateStoa account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Rotate the Attached STOA-Address of an Ouronet Account."]
                [(format "Ouronet Account {} Attached Stoa-Address rotated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|RotateSovereign:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                ;;
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_RotateSovereign account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Rotate the Sovereign of a Smart Ouronet Account."]
                [(format "Smart Ouronet Account {} Sovereign rotated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|UpdateEliteAccount:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                ;;
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_UpdateEliteAccount patron)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Update Elite Account Data for a single Ouronet Account"]
                [(format "Elite Account Data for {} updated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|UpdateEliteAccountSquared:object{OuronetInfoV4.ClientInfo} (patron:string sender:string receiver:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                ;;
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_UpdateEliteAccountSquared patron)))
                (sa1:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa2:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Update Elite Account Data for a two Ouronet Accounts"]
                [(format "Elite Account Data for {} and {} updated succesfully!" [sa1 sa2])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]

)

