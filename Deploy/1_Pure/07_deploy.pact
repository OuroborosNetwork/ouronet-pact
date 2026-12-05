;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 7 of 23
;; This is STEP 7 of 24 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-6 must have run first, including the init steps between deploys.
;; 5 source file(s), 404,087 gas measured in the REPL gas model, 327,170 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_01/2_Core/19_SWPU.pact
;;   1_SOVEREIGN/STAGE_01/2_Core/20_MTX-SWP.pact
;;   1_SOVEREIGN/STAGE_01/2_Core/21_CODEX.pact
;;   1_SOVEREIGN/STAGE_01/2_Core/22_PYTHIA.pact
;;   1_SOVEREIGN/STAGE_01/3_Talos/01_TS01-A.pact
;;
;; TOTAL: 1 interface(s), 5 module(s), 20 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/19_SWPU.pact
;;      module     SWPU
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/20_MTX-SWP.pact
;;      module     MTX-SWP
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/21_CODEX.pact
;;      interface  CodexV5
;;      module     CODEX
;;      table      P|T
;;      table      P|MT
;;      table      CODEX|T|Identities
;;      table      CODEX|T|ArweaveTracker
;;      table      CODEX|T|StoicTags
;;      table      CODEX|T|StoicTagsByAccount
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/22_PYTHIA.pact
;;      module     PYTHIA
;;      table      P|T
;;      table      P|MT
;;      table      PYTHIA|T|ApiKeys
;;      table      PYTHIA|T|Config
;;      table      PYTHIA|T|DualLinks
;;      table      PYTHIA|T|Revocation
;;      table      PYTHIA|T|PythDaily
;;      table      PYTHIA|T|PythTotal
;;   -- 1_SOVEREIGN/STAGE_01/3_Talos/01_TS01-A.pact
;;      module     TS01-A
;;      table      P|T
;;      table      P|MT
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_01/2_Core/19_SWPU.pact ====================
;; SwapperUsageV4: already deployed and unchanged -- see LIVE_INTERFACES

(module SWPU GOV
    @doc "SWPU (SwapperUsageV3) is the user-facing swapping module for SWP. It provides \
        \ single/multi-token swaps and SmartSwap (multi-hop) — both a self-searching path \
        \ (CC_SmartSwap, via Hopper/BFS) and a dirty-read bundle-injected path (C_SmartSwap \
        \ using a client-supplied path bundle to avoid on-chain graph search) — plus \
        \ slippage-bound construction and swap-capability toggling. It handles per-hop fee \
        \ splitting, special-fee-target flushing, and liquid-boost pumps, with STOA-value \
        \ repricing of touched pools."
    (implements OuronetPolicyV2)
    (implements SwapperUsageV4)
    (defconst GOV|MD_SWPU                               (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|SWPU_ADMIN)))
    (defcap GOV|SWPU_ADMIN ()                           (enforce-guard GOV|MD_SWPU))
    (defun GOV|SWP|SC_NAME ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|SWP|SC_NAME)
        )
    )
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})                        
    (deftable P|MT:{OuronetPolicyV2.P|MS})                      
    (defcap P|SWPU|CALLER ()
        true
    )
    (defcap P|SWPU|REMOTE-GOV ()
        true
    )
    (defcap P|DT ()
        (compose-capability (P|SWPU|REMOTE-GOV))
        (compose-capability (P|SWPU|CALLER))
    )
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
                (mp:[guard] (P|UR_IMP))
                (g:guard (ref-U|G::UEV_GuardOfAny mp))
            )
            (enforce-guard g)
        )
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        (with-capability (GOV|SWPU_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|SWPU_ADMIN)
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|SWPU_ADMIN)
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
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
        (with-capability (GOV|SWPU_ADMIN)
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
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|ATS:module{OuronetPolicyV2} ATS)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (ref-P|VST:module{OuronetPolicyV2} VST)
                (ref-P|LIQUID:module{OuronetPolicyV2} LIQUID)
                (ref-P|ORBR:module{OuronetPolicyV2} OUROBOROS)
                (ref-P|SWPT:module{OuronetPolicyV2} SWPT)
                (ref-P|SWP:module{OuronetPolicyV2} SWP)
                (mg:guard (create-capability-guard (P|SWPU|CALLER)))
            )
            (ref-P|DALOS::P|A_Add
                "SWPU|RemoteDalosGov"
                (create-capability-guard (P|SWPU|REMOTE-GOV))
            )
            (ref-P|VST::P|A_Add
                "SWPU|RemoteSwpGov"
                (create-capability-guard (P|SWPU|REMOTE-GOV))
            )
            (ref-P|SWP::P|A_Add
                "SWPU|RemoteSwpGov"
                (create-capability-guard (P|SWPU|REMOTE-GOV))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|ATS::P|A_AddIMP mg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            (ref-P|VST::P|A_AddIMP mg)
            (ref-P|LIQUID::P|A_AddIMP mg)
            (ref-P|ORBR::P|A_AddIMP mg)
            (ref-P|SWPT::P|A_AddIMP mg)
            (ref-P|SWP::P|A_AddIMP mg)
        )
    )
    (defconst SWP|SC_NAME                               (GOV|SWP|SC_NAME))
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst NO_PATH                                   {"nodes" : [BAR], "edges" : [], "is-new" : false})
    (defcap SECURE ()
        true
    )
    (defcap SWPU|S>LIQUID-BOOST (id:string total-amount:decimal idx-increment:decimal)
        @event
        true
    )
    (defcap SWPU|S>FEED-SPECIAL-TARGETS 
        (id:string total-amount:decimal targets:[string] target-proportions:[decimal] target-amounts:[decimal])
        @event
        (compose-capability (P|SWPU|REMOTE-GOV))
    )
    (defcap SPWU|C>TOGGLE-SWAP (swpair:string toggle:bool)
        (if toggle
            (let
                (
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (pool-worth:decimal (at 0 (ref-SWPI::URC_PoolValue swpair)))
                    (inactive-limit:decimal (ref-SWP::UR_InactiveLimit))
                )
                (enforce
                    (> pool-worth inactive-limit)
                    (format "Pool {} cannot have its Swap Functionality turned on because its worth is {} WSTOA, and a {} WSTOA Value is required for swap" [swpair pool-worth inactive-limit])
                )
            )
            true
        )
        (compose-capability (P|SWPU|CALLER))
    )
    (defcap SWPU|OPU|C>SINGL-SWAP-WITH-SLIPPAGE
        (account:string swpair:string dsid:object{UtilitySwpV3.DirectSwapInputData} slippage:decimal slippage-bounds:object{SwapperUsageV4.Slippage})
        @event
        (UEV_Slippage slippage)
        (compose-capability (SWPU|X>SWAP swpair dsid))
    )
    (defcap SWPU|OPU|C>SINGL-SWAP-NO-SLIPPAGE
        (account:string swpair:string dsid:object{UtilitySwpV3.DirectSwapInputData} slippage:decimal)
        @event
        (compose-capability (SWPU|X>SWAP swpair dsid))
    )
    (defcap SWPU|OPU|C>MULTI-SWAP-WITH-SLIPPAGE
        (account:string swpair:string dsid:object{UtilitySwpV3.DirectSwapInputData} slippage:decimal slippage-bounds:object{SwapperUsageV4.Slippage})
        @event
        (UEV_Slippage slippage)
        (compose-capability (SWPU|X>SWAP swpair dsid))
    )
    (defcap SWPU|OPU|C>MULTI-SWAP-NO-SLIPPAGE
        (account:string swpair:string dsid:object{UtilitySwpV3.DirectSwapInputData} slippage:decimal)
        @event
        (compose-capability (SWPU|X>SWAP swpair dsid))
    )
    (defcap SWPU|C>SINGL-SWAP-WITH-SLIPPAGE
        (account:string swpair:string dsid:object{UtilitySwpV3.DirectSwapInputData} slippage:decimal slippage-bounds:object{SwapperUsageV4.Slippage})
        @event
        (UEV_Slippage slippage)
        (compose-capability (SWPU|X>SWAP swpair dsid))
    )
    (defcap SWPU|C>SINGL-SWAP-NO-SLIPPAGE
        (account:string swpair:string dsid:object{UtilitySwpV3.DirectSwapInputData} slippage:decimal)
        @event
        (compose-capability (SWPU|X>SWAP swpair dsid))
    )
    (defcap SWPU|C>MULTI-SWAP-WITH-SLIPPAGE
        (account:string swpair:string dsid:object{UtilitySwpV3.DirectSwapInputData} slippage:decimal slippage-bounds:object{SwapperUsageV4.Slippage})
        @event
        (UEV_Slippage slippage)
        (compose-capability (SWPU|X>SWAP swpair dsid))
    )
    (defcap SWPU|C>MULTI-SWAP-NO-SLIPPAGE
        (account:string swpair:string dsid:object{UtilitySwpV3.DirectSwapInputData} slippage:decimal)
        @event
        (compose-capability (SWPU|X>SWAP swpair dsid))
    )
    (defcap SWPU|X>SWAP (swpair:string dsid:object{UtilitySwpV3.DirectSwapInputData})
        (let
            (
                (input-ids:[string] (at "input-ids" dsid))
                (input-amounts:[decimal] (at "input-amounts" dsid))
                (output-id:string (at "output-id" dsid))
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
                (l1:integer (length input-ids))
                (l2:integer (length input-amounts))
                (can-swap:bool (ref-SWP::UR_CanSwap swpair))
                (izo:bool (ref-U|SWP::UC_IzOnPool output-id swpair))
            )
            (enforce izo (format "{} is not part of SwapPool {}" [output-id swpair]))
            (enforce can-swap (format "Pool {} swap functionality is inactive: cannot Swap Tokens" [swpair]))
            (enforce (= l1 l2) "Invalid input Values")
            (enforce
                (not (contains output-id input-ids))
                (format "Output Token {} cannot also be an Input Token on SwapPool {}"
                    [output-id swpair])
            )
            (ref-U|LST::UEV_IzUnique input-ids)
            (map
                (lambda
                    (idx:integer)
                    (let*
                        (
                            (id:string (at idx input-ids))
                            (amount:decimal (at idx input-amounts))
                            (iop:bool (ref-U|SWP::UC_IzOnPool id swpair))
                        )
                        (enforce iop (format "Input Token id {} is not part of Liquidity Pool {}" [id swpair]))
                        (ref-DPTF::UEV_Amount id amount)
                    )
                )
                (enumerate 0 (- l1 1))
            )
            (compose-capability (P|DT))
            (compose-capability (SECURE))
        )
    )
    (defcap SWPU|C>SMART-SWAP-WITH-SLIPPAGE
        (
            account:string input-id:string input-amount:decimal output-id:string slippage:decimal
            slippage-bounds:object{SwapperUsageV4.Slippage} h-obj:object{SwapperIssueV5.Hopper}
        )
        @event
        (compose-capability (SWPU|X>SMART-SWAP account input-id input-amount output-id h-obj))
    )
    (defcap SWPU|C>SMART-SWAP-NO-SLIPPAGE
        (
            account:string input-id:string input-amount:decimal output-id:string slippage:decimal
            h-obj:object{SwapperIssueV5.Hopper}
        )
        @event
        (compose-capability (SWPU|X>SMART-SWAP account input-id input-amount output-id h-obj))
    )
    (defcap SWPU|X>SMART-SWAP
        (account:string input-id:string input-amount:decimal output-id:string h-obj:object{SwapperIssueV5.Hopper})
        @doc "#65L fix: <h-obj> (the BFS path search) is now computed exactly ONCE by the \
            \ caller (CC_SmartSwap) and passed in here, instead of this defcap \
            \ independently re-running SWPI::URC_HopperActive's full-graph search and \
            \ XI_SmartSwapRouter running the same search again right after — a genuine \
            \ double-heavy-read, against the rule that a defcap must never repeat a heavy \
            \ read the function body also performs. Mirrors \
            \ SWPU|X>SMART-SWAP-EXPLICIT-ROUTE's own pattern of validating an \
            \ already-known route instead of searching twice."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
                (all-pool-tokens:[string] (ref-SWP::URC_AllPoolTokens))
                (edges:[string] (at "edges" h-obj))
            )
            (enforce (!= input-id output-id) "Input and Output tokens must differ")
            (enforce (contains input-id all-pool-tokens) (format "Input token {} does not exist in any Swap Pool" [input-id]))
            (enforce (contains output-id all-pool-tokens) (format "Output token {} does not exist in any Swap Pool" [output-id]))
            (enforce (!= (length edges) 0) (format "No path found between {} and {}" [input-id output-id]))
            (ref-DPTF::UEV_Amount input-id input-amount)
            (map
                (lambda
                    (edge:string)
                    (let
                        (
                            (can-swap:bool (ref-SWP::UR_CanSwap edge))
                        )
                        (enforce can-swap (format "Pool {} along the Smart Swap path has swap functionality inactive" [edge]))
                    )
                )
                edges
            )
            (compose-capability (P|DT))
            (compose-capability (SECURE))
        )
    )
    (defcap SWPU|C>SMART-SWAP-EXPLICIT-ROUTE-WITH-SLIPPAGE
        (
            account:string input-id:string input-amount:decimal output-id:string slippage:decimal
            slippage-bounds:object{SwapperUsageV4.Slippage} bundle:object{SwapperUsageV4.SmartSwapPathBundle}
        )
        @event
        (compose-capability (SWPU|X>SMART-SWAP-EXPLICIT-ROUTE account input-id input-amount output-id bundle))
    )
    (defcap SWPU|C>SMART-SWAP-EXPLICIT-ROUTE-NO-SLIPPAGE
        (
            account:string input-id:string input-amount:decimal output-id:string slippage:decimal
            bundle:object{SwapperUsageV4.SmartSwapPathBundle}
        )
        @event
        (compose-capability (SWPU|X>SMART-SWAP-EXPLICIT-ROUTE account input-id input-amount output-id bundle))
    )
    (defcap SWPU|X>SMART-SWAP-EXPLICIT-ROUTE
        (account:string input-id:string input-amount:decimal output-id:string bundle:object{SwapperUsageV4.SmartSwapPathBundle})
        @doc "All authorization/validation for the bundle-based path lives here, per this \
            \ codebase's client-defcap convention — XI_SmartSwapExplicitRoute below does \
            \ writes only, no enforce. Validates the SUPPLIED swap-route (structural \
            \ connectivity + active-required + depth-cap, all in ONE cheap \
            \ SWPI::URC_ValidatePathActive call — no full-graph search), and that it \
            \ actually starts/ends at <input-id>/<output-id> — a structurally-valid but \
            \ wrong-pair route must never be silently accepted."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (nodes:[string] (at "nodes" (at "swap-route" bundle)))
                (edges:[string] (at "edges" (at "swap-route" bundle)))
                (le:integer (length nodes))
            )
            (enforce (!= input-id output-id) "Input and Output tokens must differ")
            (enforce (!= le 0) (format "No path supplied between {} and {}" [input-id output-id]))
            (enforce (= (at 0 nodes) input-id) "swap-route in bundle does not start at input-id")
            (enforce (= (at (- le 1) nodes) output-id) "swap-route in bundle does not end at output-id")
            (enforce (ref-SWPI::URC_ValidatePathActive nodes edges) "swap-route in bundle is not a valid, fully active path")
            (ref-DPTF::UEV_Amount input-id input-amount)
            (compose-capability (P|DT))
            (compose-capability (SECURE))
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
    (defun CT_EmptyCumulator ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )
    (defun UDC_SpawnSmartSwapSlippageBounds:object{SwapperUsageV4.Slippage}
        (
            input-id:string 
            input-amount:decimal 
            output-id:string 
            slippage:decimal
        )
        @doc "Creates a Slippage object for Smart Swap, using fee-less multi-hop output via URC_Hopper. \
            \ Called by the UI to generate the slippage-bounds object before submitting the Smart Swap transaction."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (h-obj:object{SwapperIssueV5.Hopper} (ref-SWPI::URC_HopperActive input-id output-id input-amount))
                (ovs:[decimal] (at "output-values" h-obj))
                (expected:decimal (at 0 (take -1 ovs)))
                (o-prec:integer (ref-DPTF::UR_Decimals output-id))
            )
            (enforce
                (= (floor slippage 2) slippage)
                (format "{} is not slippage conform decimal wise (max 2 decimals allowed)" [slippage])
            )
            (enforce
                (or
                    (= slippage -1.0)
                    (and
                        (> slippage 0.0)
                        (<= slippage 50.0)
                    )
                )
                "Slippage must be greater than 0.0 and maximum 50.0, or -1.0 for no slippage"
            )
            (UDC_Slippage expected o-prec slippage)
        )
    )
    (defun UDC_SpawnSlippageBounds:object{SwapperUsageV4.Slippage}
        (
            swpair:string 
            input-ids:[string]
            input-amounts:[decimal]
            output-id:string
            slippage:decimal
        )
        @doc "Creates the <slippage-bounds:object{SwapperUsageV4.Slippage}> \
            \ that needs to be passed to the Slippage Swap Functions,\
            \ using data from the UI"
        (let
            (
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (dsid:object{UtilitySwpV3.DirectSwapInputData}
                    (ref-U|SWP::UDC_DirectSwapInputData input-ids input-amounts output-id)
                )
            )
            (UDC_SlippageObject swpair dsid slippage)
        )
    )
    (defun UDC_Slippage:object{SwapperUsageV4.Slippage}
        (a:decimal b:integer c:decimal)
        {"expected-output-amount"   : a
        ,"output-precision"         : b
        ,"slippage-percent"         : c}
    )
    (defun UDC_SlippageObject:object{SwapperUsageV4.Slippage}
        (swpair:string dsid:object{UtilitySwpV3.DirectSwapInputData} slippage-value:decimal)
        @doc "Makes a Slippage Object from <input amounts>"
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (o-prec:integer (ref-DPTF::UR_Decimals (at "output-id" dsid)))
                (expected:decimal (ref-SWPI::URCv_Swap swpair dsid false))
            )
            (enforce
                (= (floor slippage-value 2) slippage-value)
                (format "{} is not slippage conform decimal wise (max 2 decimals allowed)" [slippage-value])
            )
            (enforce
                (or
                    (= slippage-value -1.0)
                    (and
                        (> slippage-value 0.0)
                        (<= slippage-value 50.0)
                    )
                )
                "Slippage must be greater than 0.0 and maximum 50.0, or -1.0 for no slippage"
            )
            (UDC_Slippage expected o-prec slippage-value)
        )
    )
    (defun UC_SlippageMinMax:[decimal] (input:object{SwapperUsageV4.Slippage})
        (let
            (
                (expected:decimal (at "expected-output-amount" input))
                (o-prec:integer (at "output-precision" input))
                (sp:decimal (at "slippage-percent" input))
                (slippage:decimal (floor (/ sp 100.0) 4))
                (plus-minus-value:decimal (floor (* slippage expected) o-prec))
                (min:decimal (- expected plus-minus-value))
                (max:decimal (+ expected plus-minus-value))
            )
            [min max]
        )
    )
    (defun UC_FilterSelfFromTargets:list (account:string targets:[string] amounts:[decimal])
        @doc "If <account> is in <targets>, removes it and returns [filtered-targets filtered-amounts retained-amount]. \
            \ Otherwise returns [targets amounts 0.0]. Prevents duplicate receivers in bulk transfers."
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (search:[integer] (ref-U|LST::UC_Search targets account))
            )
            (if (!= (length search) 0)
                (let
                    (
                        (pos:integer (at 0 search))
                        (retained:decimal (at pos amounts))
                    )
                    [
                        (ref-U|LST::UC_RemoveItemAt targets pos)
                        (ref-U|LST::UC_RemoveItemAt amounts pos)
                        retained
                    ]
                )
                [targets amounts 0.0]
            )
        )
    )
    (defun UC_FindStoaPath:object{SwapperUsageV4.CachedPathOrMiss} (stoa-paths:[object{SwapperUsageV4.TokenPathPair}] first-token:string)
        @doc "#34 Phase 7: linear search of a bundle's (already deduped, at most 6-7 \
            \ entries) <stoa-paths> for the entry matching <first-token>. Returns the \
            \ [BAR]-sentinel shape (is-new=false — nothing to register for a lookup \
            \ miss, that's a bundle-construction error, not a fresh discovery) if the \
            \ bundle didn't include an entry for this token at all — Phase 8's caller \
            \ must treat that the same as any other invalid/missing path, not silently \
            \ skip stoa-value pricing for that pool."
        (let*
            (
                (matches:[object{SwapperUsageV4.TokenPathPair}]
                    (filter (lambda (tp:object{SwapperUsageV4.TokenPathPair}) (= (at "first-token" tp) first-token)) stoa-paths)
                )
            )
            (if (= (length matches) 0)
                {"nodes": [BAR], "edges": [], "is-new": false}
                (at "path" (at 0 matches))
            )
        )
    )
    (defun URC_DedupFirstTokens:[string] (distinct-edges:[string])
        @doc "#34 Phase 7 (validated with real evidence, P0.6/Phase 5): given the swap's \
            \ own <distinct-edges> (the pools actually traversed), returns the DEDUPED \
            \ list of their first tokens — one entry per distinct first token, not one \
            \ per pool. Two pools sharing a first token (confirmed real in the P2-scale \
            \ topology: two W-chain pools both first=W4, identical 673,080 gas each to \
            \ price independently) collapse to a single lookup here."
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            (distinct (map (lambda (sp:string) (at 0 (ref-SWP::UR_PoolTokens sp))) distinct-edges))
        )
    )
    (defun URC_PoolStoaValueFromPath:decimal (swpair:string stoa-paths:[object{SwapperUsageV4.TokenPathPair}])
        @doc "#34 Phase 8 — the 'dumb-writer' replacement for URC_PoolValue's own \
            \ URC_WorthWSTOA(first-token, first-token-supply) call. Reproduces \
            \ URC_PoolValue's EXACT pool-worth formula (same current-lp-supply/genesis \
            \ branch, same per-pool-type math), but sources <first-worth> from the \
            \ bundle's <stoa-paths> instead of a fresh first-token->WSTOA search — that \
            \ search is the actual redundant cost this whole helper exists to remove \
            \ (P0.6: 56.9% of the 102-pool worst-case total, more than 3x routing+boost \
            \ combined). Target is WSTOA (DALOS::UR_WrappedStoaID), matching \
            \ URC_PoolValue's own doc ('Outputs the Pool Value in WSTOA') — NOT SSTOA (see \
            \ CachedPathOrMiss's doc, caught 2026-08-21 before this was built). \
            \ Returns -1.0 (impossible pool-worth, easy sentinel) when the bundle didn't \
            \ supply a usable path for this pool's first token — same graceful-degrade \
            \ principle as the rest of Phase 8: a bad/missing entry just means this ONE \
            \ pool's stoa-value doesn't get refreshed this round, never a crash or an \
            \ aborted swap. Every path is re-validated here regardless of the bundle's \
            \ own <is-new> claim (P3.1: even a cache hit always re-validates) — \
            \ exists-only (SWPT::URC_ValidatePathStructure), matching URC_WorthWSTOA's own \
            \ URC_Hopper (unfiltered universe, not URC_HopperActive) — pricing paths were \
            \ never required to route over can-swap=true pools only."
        (let*
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPT:module{SwapTracerV4} SWPT)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (wstoa:string (ref-DALOS::UR_WrappedStoaID))
                (sstoa:string (ref-DALOS::UR_SilverStoaID))
                (current-lp-supply:decimal (ref-SWP::URC_LpCapacity swpair))
                (pool-token-supplies:[decimal]
                    (if (= current-lp-supply 0.0)
                        (ref-SWP::UR_PoolGenesisSupplies swpair)
                        (ref-SWP::UR_PoolTokenSupplies swpair)
                    )
                )
                (w:[decimal]
                    (if (= current-lp-supply 0.0)
                        (ref-SWP::UR_GenesisWeigths swpair)
                        (ref-SWP::UR_Weigths swpair)
                    )
                )
                (pool-type:string (ref-U|SWP::UC_PoolType swpair))
                (pool-tokens:[string] (ref-SWP::UR_PoolTokens swpair))
                (how-many:integer (length pool-tokens))
                (first-token:string (at 0 pool-tokens))
                (first-token-supply:decimal (at 0 pool-token-supplies))
                (first-token-precision:integer (ref-DPTF::UR_Decimals first-token))
                (first-weigth:decimal (at 0 w))
                (first-worth:decimal
                    (if (= first-token wstoa)
                        first-token-supply
                        (if (= first-token sstoa)
                            (let
                                (
                                    (ats-pairs-with-sstoa-id:[string] (ref-DPTF::UR_RewardBearingToken sstoa))
                                    (stoaliquindex:string (at 0 ats-pairs-with-sstoa-id))
                                    (index-value:decimal (ref-ATS::URC_Index stoaliquindex))
                                    (sstoa-prec:integer (ref-DPTF::UR_Decimals sstoa))
                                )
                                (floor (* first-token-supply index-value) sstoa-prec)
                            )
                            (let*
                                (
                                    (path:object{SwapperUsageV4.CachedPathOrMiss} (UC_FindStoaPath stoa-paths first-token))
                                    (nodes:[string] (at "nodes" path))
                                    (edges:[string] (at "edges" path))
                                    (le:integer (length nodes))
                                    (is-valid:bool
                                        (if (= nodes [BAR])
                                            false
                                            (and
                                                (ref-SWPT::URC_ValidatePathStructure nodes edges)
                                                (and
                                                    (= (at 0 nodes) first-token)
                                                    (= (at (- le 1) nodes) wstoa)
                                                )
                                            )
                                        )
                                    )
                                )
                                (if (not is-valid)
                                    -1.0
                                    (let*
                                        (
                                            (h-obj:object{SwapperIssueV5.Hopper}
                                                (ref-SWPI::URC_HopperForKnownRoute nodes edges first-token-supply)
                                            )
                                            (ovs:[decimal] (at "output-values" h-obj))
                                        )
                                        (if (= (length ovs) 0)
                                            first-token-supply
                                            (at 0 (take -1 ovs))
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
            (if (= first-worth -1.0)
                -1.0
                (if (or (= pool-type "S") (= pool-type "P"))
                    (floor (* (dec how-many) first-worth) first-token-precision)
                    (floor (/ first-worth first-weigth) first-token-precision)
                )
            )
        )
    )
    (defun URC_ComputeStoaValueResults:list
        (distinct-edges:[string] stoa-paths:[object{SwapperUsageV4.TokenPathPair}])
        @doc "#34 Phase 8 (P3.3/P3.4) — emits [{pool, stoa-value}, ...] for every pool in \
            \ <distinct-edges> the bundle could actually price (skips any pool whose \
            \ first-token has no valid <stoa-paths> entry — URC_PoolStoaValueFromPath's \
            \ -1.0 sentinel — rather than fail the whole swap over one unpriceable pool). \
            \ Does NOT assume <distinct-edges> or <stoa-paths> were perfectly deduped by \
            \ the caller (P3.3: worst case, redundant but harmless per-pool lookups \
            \ against an already-supplied path — no correctness risk, only a missed \
            \ optimization if the caller's own dedup was sloppy)."
        (if (= (length distinct-edges) 0)
            []
            (let
                (
                    (results:[decimal] (map (lambda (sp:string) (URC_PoolStoaValueFromPath sp stoa-paths)) distinct-edges))
                )
                (fold
                    (lambda (acc:list idx:integer)
                        (if (= (at idx results) -1.0)
                            acc
                            (+ acc [{"pool" : (at idx distinct-edges), "stoa-value" : (at idx results)}])
                        )
                    )
                    []
                    (enumerate 0 (- (length distinct-edges) 1))
                )
            )
        )
    )
    (defun URCi_ToggleSwapCapability:object{IgnisCollectorV4.OutputCumulator}
        (swpair:string toggle:bool)
        @doc "Cost preview for C_ToggleSwapCapability: delegates to SWP's add-or-swap toggle \
            \ cost (add-or-swap = false)."
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-SWP::URCi_ToggleAddOrSwap swpair toggle false)
        )
    )
    (defun URCi_SmartSwapCore:list
        (account:string input-amount:decimal ico-input:object{IgnisCollectorV4.OutputCumulator} nodes:[string] edges:[string] boost-path:object{SwapperUsageV4.CachedPathOrMiss})
        @doc "Exact cost of XI_SmartSwapCore's hop fold. Intermediate hops keep tokens inside \
            \ SWP and contribute only EOC; only the LAST hop emits the batched special-fee flush \
            \ (URCi_MultiBulkTransferCumulator over every earlier hop's targets), its own output \
            \ payout, and the single liquid-boost burn against the accumulated carried boost. \
            \ The cost is amount-INDEPENDENT (which tokens/pools + each pool's fee config decide \
            \ every leg); amounts are still threaded via the PURE swap math so output == exec. \
            \ Returns [final-netto all-icos]. The dra/new-balances/XE_UpdateSupplies writes and \
            \ the per-hop FEED-SPECIAL-TARGETS events carry no cumulator cost and are omitted."
        (let
            (
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (le:integer (length edges))
            )
            (take 2
                (fold
                    (lambda
                        (acc:list idx:integer)
                        (let*
                            (
                                (current-input:decimal (at 0 acc))
                                (acc-icos:[object{IgnisCollectorV4.OutputCumulator}] (at 1 acc))
                                (carried-boost-in:decimal (at 2 acc))
                                (sp-id-lst-in:[string] (at 3 acc))
                                (sp-receiver-arr-in:[[string]] (at 4 acc))
                                (sp-amount-arr-in:[[decimal]] (at 5 acc))
                                (i-id:string (at idx nodes))
                                (o-id:string (at (+ idx 1) nodes))
                                (swpair:string (at idx edges))
                                (iz-last:bool (= idx (- le 1)))
                                (pool-type:string (ref-U|SWP::UC_PoolType swpair))
                                (fees:object{UtilitySwpV3.SwapFeez} (ref-SWPL::UDC_PoolFees swpair))
                                (A:decimal (ref-SWP::UR_Amplifier swpair))
                                (X:[decimal] (ref-SWP::UR_PoolTokenSupplies swpair))
                                (X-prec:[integer] (ref-SWP::UR_PoolTokenPrecisions swpair))
                                (input-positions:[integer] (ref-SWPI::URCv_PoolTokenPositions swpair [i-id]))
                                (output-position:integer (ref-SWP::URv_PoolTokenPosition swpair o-id))
                                (W:[decimal] (ref-SWP::UR_Weigths swpair))
                                (dtso:object{UtilitySwpV3.DirectTaxedSwapOutput}
                                    (ref-SWPI::UC_BareboneSwapWithFeez account pool-type
                                        (ref-U|SWP::UDC_DirectSwapInputData [i-id] [current-input] o-id)
                                        fees A X X-prec input-positions output-position W))
                                (lp-fuel:[decimal] (at "lp-fuel" dtso))
                                (o-id-special:decimal (at "o-id-special" dtso))
                                (o-id-liquid:decimal (at "o-id-liquid" dtso))
                                (o-id-netto:decimal (at "o-id-netto" dtso))
                                (ico-fuel:object{IgnisCollectorV4.OutputCumulator}
                                    (ref-SWPLC::URCi_Fuel account swpair lp-fuel false))
                                (carried-boost-out:decimal
                                    (+
                                        (if (= carried-boost-in 0.0)
                                            0.0
                                            (ref-SWPI::URCv_Swap swpair (ref-U|SWP::UDC_DirectSwapInputData [i-id] [carried-boost-in] o-id) false)
                                        )
                                        o-id-liquid
                                    )
                                )
                                (sp-hop-targets:list
                                    (if (and (!= o-id-special 0.0) (not iz-last))
                                        (let
                                            (
                                                (fsft:list (UC_FilterSelfFromTargets account (ref-SWP::UR_SpecialFeeTargets swpair)
                                                    (ref-U|SWP::UC_SpecialFeeOutputs (ref-SWP::UR_SpecialFeeTargetsProportions swpair) o-id-special (at output-position X-prec))))
                                            )
                                            [(at 0 fsft) (at 1 fsft)]
                                        )
                                        [[] []]
                                    )
                                )
                                (hop-f-targets:[string] (at 0 sp-hop-targets))
                                (hop-f-amounts:[decimal] (at 1 sp-hop-targets))
                                (sp-id-lst-out:[string]
                                    (if (!= (length hop-f-targets) 0) (+ sp-id-lst-in [o-id]) sp-id-lst-in))
                                (sp-receiver-arr-out:[[string]]
                                    (if (!= (length hop-f-targets) 0) (+ sp-receiver-arr-in [hop-f-targets]) sp-receiver-arr-in))
                                (sp-amount-arr-out:[[decimal]]
                                    (if (!= (length hop-f-targets) 0) (+ sp-amount-arr-in [hop-f-amounts]) sp-amount-arr-in))
                                (sp-flush:object{IgnisCollectorV4.OutputCumulator}
                                    (if (and iz-last (!= (length sp-id-lst-in) 0))
                                        (ref-TFT::URCi_MultiBulkTransferCumulator sp-id-lst-in SWP|SC_NAME sp-receiver-arr-in sp-amount-arr-in)
                                        EOC))
                                (ico-special:object{IgnisCollectorV4.OutputCumulator}
                                    (if iz-last
                                        (if (!= o-id-special 0.0)
                                            (let
                                                (
                                                    (fsft:list (UC_FilterSelfFromTargets account (ref-SWP::UR_SpecialFeeTargets swpair)
                                                        (ref-U|SWP::UC_SpecialFeeOutputs (ref-SWP::UR_SpecialFeeTargetsProportions swpair) o-id-special (at output-position X-prec))))
                                                )
                                                (let
                                                    (
                                                        (f-targets:[string] (at 0 fsft))
                                                        (adjusted-netto:decimal (+ o-id-netto (at 2 fsft)))
                                                    )
                                                    (if (!= (length f-targets) 0)
                                                        (ref-TFT::URCi_MultiBulkTransferCumulator [o-id] SWP|SC_NAME [(+ [account] f-targets)] [(+ [adjusted-netto] (at 1 fsft))])
                                                        (ref-TFT::URCi_Transfer o-id SWP|SC_NAME account adjusted-netto)
                                                    )
                                                )
                                            )
                                            (ref-TFT::URCi_Transfer o-id SWP|SC_NAME account o-id-netto)
                                        )
                                        EOC))
                                (boost:object{IgnisCollectorV4.OutputCumulator}
                                    (if (and iz-last (!= carried-boost-out 0.0))
                                        (URCi_RawLiquidPump o-id carried-boost-out boost-path)
                                        EOC))
                            )
                            [
                                o-id-netto
                                (+ acc-icos [ico-fuel sp-flush ico-special boost])
                                carried-boost-out
                                sp-id-lst-out
                                sp-receiver-arr-out
                                sp-amount-arr-out
                            ]
                        )
                    )
                    [input-amount [ico-input] 0.0 [] [] []]
                    (enumerate 0 (- le 1))
                )
            )
        )
    )
    (defun URCi_SmartSwapExec:object{IgnisCollectorV4.OutputCumulator}
        (account:string input-id:string input-amount:decimal output-id:string nodes:[string] edges:[string] boost-path:object{SwapperUsageV4.CachedPathOrMiss})
        @doc "Exact cost of XI_SmartSwap: the user->SWP input transfer + the hop-fold cost + the \
            \ [final-netto hops pools distinct-edges] output. The STOA-pid OPU is a free write."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (hop-result:list
                    (URCi_SmartSwapCore account input-amount
                        (ref-TFT::URCi_Transfer input-id account SWP|SC_NAME input-amount)
                        nodes edges boost-path))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                (at 1 hop-result)
                [(at 0 hop-result) (length edges) (length (distinct edges)) (distinct edges)]
            )
        )
    )
    (defun URCi_SmartSwap:object{IgnisCollectorV4.OutputCumulator}
        (account:string input-id:string input-amount:decimal output-id:string slippage:decimal slippage-bounds:object{SwapperUsageV4.Slippage})
        @doc "Exact cost preview for CC_SmartSwap (self-searching). Traces the route read-only via \
            \ URC_HopperActive, applies the same fee-less-output slippage floor vs the client-supplied \
            \ bounds, then prices the hop fold with NO_PATH (the boost route is re-derived read-only)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (h-obj:object{SwapperIssueV5.Hopper} (ref-SWPI::URC_HopperActive input-id output-id input-amount))
            )
            (if (!= slippage -1.0)
                (if (>= (at 0 (take -1 (at "output-values" h-obj))) (at 0 (UC_SlippageMinMax slippage-bounds)))
                    (URCi_SmartSwapExec account input-id input-amount output-id (at "nodes" h-obj) (at "edges" h-obj) NO_PATH)
                    (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 BAR true [])
                )
                (URCi_SmartSwapExec account input-id input-amount output-id (at "nodes" h-obj) (at "edges" h-obj) NO_PATH)
            )
        )
    )
    (defun URCi_SmartSwapWithBundle:object{IgnisCollectorV4.OutputCumulator}
        (account:string input-id:string input-amount:decimal output-id:string slippage:decimal slippage-bounds:object{SwapperUsageV4.Slippage} bundle:object{SwapperUsageV4.SmartSwapPathBundle})
        @doc "Exact cost preview for C_SmartSwap (bundle-based). Uses the dirty-read bundle's own \
            \ swap-route + boost-path (fed identically to exec and preview), validates the fee-less \
            \ output vs the client bounds, then prices the hop fold with the supplied boost-path. \
            \ Returns the OutputCumulator only (C_SmartSwap's extra stoa-results is a Talos-side \
            \ precompute, not a cumulator cost)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (nodes:[string] (at "nodes" (at "swap-route" bundle)))
                (edges:[string] (at "edges" (at "swap-route" bundle)))
            )
            (if (!= slippage -1.0)
                (if (>= (at 0 (take -1 (at "output-values" (ref-SWPI::URC_HopperForKnownRoute nodes edges input-amount)))) (at 0 (UC_SlippageMinMax slippage-bounds)))
                    (URCi_SmartSwapExec account input-id input-amount output-id nodes edges (at "boost-path" bundle))
                    (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 BAR true [])
                )
                (URCi_SmartSwapExec account input-id input-amount output-id nodes edges (at "boost-path" bundle))
            )
        )
    )
    (defun URCi_RawLiquidPump:object{IgnisCollectorV4.OutputCumulator}
        (id:string amount:decimal boost-path:object{SwapperUsageV4.CachedPathOrMiss})
        @doc "Exact cost of XI_RawLiquidPump's boost leg. The whole boost — regardless of route \
            \ length — is ONE SSTOA burn on SWP (or EOC when there is no active route to SSTOA). \
            \ The route search only decides existence + amount, both read-only; it never changes \
            \ the cumulator. Mirrors the exec exactly: direct burn when id==SSTOA; otherwise \
            \ NO_PATH sentinel => URC_HopperActiveShortest search, or a validated bundle-supplied \
            \ path => URC_HopperForKnownRoute; empty output-values => EOC."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sstoa:string (ref-DALOS::UR_SilverStoaID))
            )
            (if (= id sstoa)
                (ref-DPTF::URCi_Burn sstoa SWP|SC_NAME)
                (let
                    (
                        (ref-SWPI:module{SwapperIssueV5} SWPI)
                        (is-sentinel:bool (= (at "nodes" boost-path) [BAR]))
                    )
                    (let
                        (
                            (ovs:[decimal]
                                (if is-sentinel
                                    (at "output-values" (ref-SWPI::URC_HopperActiveShortest id sstoa amount))
                                    (if (and
                                            (ref-SWPI::URC_ValidatePathActive (at "nodes" boost-path) (at "edges" boost-path))
                                            (and
                                                (= (at 0 (at "nodes" boost-path)) id)
                                                (= (at (- (length (at "nodes" boost-path)) 1) (at "nodes" boost-path)) sstoa)
                                            )
                                        )
                                        (at "output-values" (ref-SWPI::URC_HopperForKnownRoute (at "nodes" boost-path) (at "edges" boost-path) amount))
                                        []
                                    )
                                )
                            )
                        )
                        (if (= (length ovs) 0)
                            EOC
                            (ref-DPTF::URCi_Burn sstoa SWP|SC_NAME)
                        )
                    )
                )
            )
        )
    )
    (defun URCi_SwapCore:object{IgnisCollectorV4.OutputCumulator}
        (account:string swpair:string dsid:object{UtilitySwpV3.DirectSwapInputData} boost-path:object{SwapperUsageV4.CachedPathOrMiss})
        @doc "Exact cost of a single XI_Swap: input multi-transfer in + LP fuel (indirect => EOC) \
            \ + the output leg (special-fee bulk split or a plain netto transfer) + the liquid \
            \ boost. All amounts come from the PURE UC_BareboneSwapWithFeez swap math; output == \
            \ [o-id-netto]. The XE_UpdateSupplies / autonomous-swap-management writes carry no cost."
        (let
            (
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (input-ids:[string] (at "input-ids" dsid))
                (input-amounts:[decimal] (at "input-amounts" dsid))
                (output-id:string (at "output-id" dsid))
                (pool-type:string (ref-U|SWP::UC_PoolType swpair))
                (fees:object{UtilitySwpV3.SwapFeez} (ref-SWPL::UDC_PoolFees swpair))
                (A:decimal (ref-SWP::UR_Amplifier swpair))
                (X:[decimal] (ref-SWP::UR_PoolTokenSupplies swpair))
                (X-prec:[integer] (ref-SWP::UR_PoolTokenPrecisions swpair))
                (input-positions:[integer] (ref-SWPI::URCv_PoolTokenPositions swpair input-ids))
                (output-position:integer (ref-SWP::URv_PoolTokenPosition swpair output-id))
                (W:[decimal] (ref-SWP::UR_Weigths swpair))
                (dtso:object{UtilitySwpV3.DirectTaxedSwapOutput}
                    (ref-SWPI::UC_BareboneSwapWithFeez account pool-type dsid fees A X X-prec input-positions output-position W))
                (lp-fuel:[decimal] (at "lp-fuel" dtso))
                (o-id-special:decimal (at "o-id-special" dtso))
                (o-id-liquid:decimal (at "o-id-liquid" dtso))
                (o-id-netto:decimal (at "o-id-netto" dtso))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_MultiTransferCumulator input-ids account SWP|SC_NAME input-amounts))
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-SWPLC::URCi_Fuel account swpair lp-fuel false))
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (if (!= o-id-special 0.0)
                        (let
                            (
                                (o-prec:integer (at output-position X-prec))
                                (target-proportions:[decimal] (ref-SWP::UR_SpecialFeeTargetsProportions swpair))
                                (target-amounts:[decimal] (ref-U|SWP::UC_SpecialFeeOutputs target-proportions o-id-special o-prec))
                                (fsft:list (UC_FilterSelfFromTargets account (ref-SWP::UR_SpecialFeeTargets swpair) target-amounts))
                                (f-targets:[string] (at 0 fsft))
                                (f-amounts:[decimal] (at 1 fsft))
                                (adjusted-netto:decimal (+ o-id-netto (at 2 fsft)))
                            )
                            (if (!= (length f-targets) 0)
                                (ref-TFT::URCi_MultiBulkTransferCumulator
                                    [output-id] SWP|SC_NAME [(+ [account] f-targets)] [(+ [adjusted-netto] f-amounts)])
                                (ref-TFT::URCi_Transfer output-id SWP|SC_NAME account adjusted-netto)
                            )
                        )
                        (ref-TFT::URCi_Transfer output-id SWP|SC_NAME account o-id-netto)
                    )
                )
                (boost:object{IgnisCollectorV4.OutputCumulator}
                    (if (!= o-id-liquid 0.0)
                        (URCi_RawLiquidPump output-id o-id-liquid boost-path)
                        EOC
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3 boost] [o-id-netto])
        )
    )
    (defun URCi_Swap:object{IgnisCollectorV4.OutputCumulator}
        (account:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string slippage:decimal slippage-bounds:object{SwapperUsageV4.Slippage})
        @doc "Exact cost preview for C_Swap (direct single/multi-pool swap; the STOA-pid OPU is a \
            \ free write). When slippage != -1.0, the read-only URCv_Swap actual output is checked \
            \ against the client-supplied (dirty-read) slippage-bounds min — exactly as the exec — \
            \ and a below-floor swap returns the zero-cost exceed cumulator without executing. The \
            \ direct swap self-searches its boost route, so NO_PATH is passed (URCi_SwapCore then \
            \ re-derives the route read-only)."
        (let
            (
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (dsid:object{UtilitySwpV3.DirectSwapInputData}
                    (ref-U|SWP::UDC_DirectSwapInputData input-ids input-amounts output-id))
            )
            (if (= slippage -1.0)
                (URCi_SwapCore account swpair dsid NO_PATH)
                (if (>= (ref-SWPI::URCv_Swap swpair dsid true) (at 0 (UC_SlippageMinMax slippage-bounds)))
                    (URCi_SwapCore account swpair dsid NO_PATH)
                    (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 BAR true [])
                )
            )
        )
    )
    (defun UEV_Slippage (slippage:decimal)
        @doc "RT-H-002 / Stage-0 target V-01 (2026-09-15). The <= 50 ceiling existed ONLY inside \
            \ UDC_SpawnSmartSwapSlippageBounds and UDC_SlippageObject -- CONSTRUCTORS, whose own \
            \ @doc says they are called by the UI. The client surface takes the BUILT OBJECT: \
            \ SWP|CC_SmartSwapWithSlippage receives slippage-bounds, and TS01-C3 reads the number \
            \ back out of it. An integrator who hand-builds the object never calls the constructor, \
            \ and nothing downstream re-checked it -- UEV_SwapData validates token sets and lengths \
            \ only. MEASURED at RedTeam/[RT-H]_InputDomain.repl <<RT-H-002>>: a forged 9999% drives \
            \ UC_SlippageMinMax's floor to -98990.0, so no output can breach it and the bound is \
            \ inoperative -- precisely what the ceiling exists to prevent. The rule mirrors the \
            \ constructor's exactly, -1.0 included, so a WITH-SLIPPAGE cap that legitimately \
            \ receives the no-slippage sentinel is unaffected."
        (enforce
            (= (floor slippage 2) slippage)
            (format "{} is not slippage conform decimal wise (max 2 decimals allowed)" [slippage])
        )
        (enforce
            (or
                (= slippage -1.0)
                (and
                    (> slippage 0.0)
                    (<= slippage 50.0)
                )
            )
            "Slippage must be greater than 0.0 and maximum 50.0, or -1.0 for no slippage"
        )
    )
    (defun XI_SmartSwapAndRegister:list
        (patron:string 
            account:string input-id:string input-amount:decimal output-id:string slippage:decimal
            stoa-pid:decimal slippage-bounds:object{SwapperUsageV4.Slippage} bundle:object{SwapperUsageV4.SmartSwapPathBundle}
        )
        @doc "#34 Phase 8: C_SmartSwap's body, factored out so it runs entirely INSIDE \
            \ the caller's with-capability block (required for XI_RegisterBundlePaths' \
            \ own require-capability (SECURE) to see a granted capability — see \
            \ C_SmartSwap's doc for why this had to be restructured this way)."
        (require-capability (SECURE))
        (let*
            (
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (XI_SmartSwapExplicitRoute patron account input-id input-amount output-id slippage stoa-pid slippage-bounds bundle)
                )
                (out:list (at "output" ico))
                (stoa-results:list
                    (if (= (length out) 4)
                        (URC_ComputeStoaValueResults (at 3 out) (at "stoa-paths" bundle))
                        []
                    )
                )
            )
            (if (= (length out) 4)
                (XI_RegisterBundlePaths input-id output-id (at 3 out) bundle)
                "no registration — swap did not execute"
            )
            [ico stoa-results]
        )
    )
    (defun XI_SmartSwapRouter:object{IgnisCollectorV4.OutputCumulator}
        (patron:string 
            account:string input-id:string input-amount:decimal output-id:string slippage:decimal
            stoa-pid:decimal slippage-bounds:object{SwapperUsageV4.Slippage} h-obj:object{SwapperIssueV5.Hopper}
        )
        @doc "Routes Smart Swap: performs slippage check using fee-less multi-hop output, then executes. \
            \ #65L fix: <h-obj> is now supplied by the caller (CC_SmartSwap), computed \
            \ once and shared with the defcap — this function no longer re-runs \
            \ SWPI::URC_HopperActive's full-graph search a second time."
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (nodes:[string] (at "nodes" h-obj))
                (edges:[string] (at "edges" h-obj))
                (ovs:[decimal] (at "output-values" h-obj))
                (feeless-final:decimal (at 0 (take -1 ovs)))
            )
            (if (!= slippage -1.0)
                (let
                    (
                        (min-max:[decimal] (UC_SlippageMinMax slippage-bounds))
                        (min:decimal (at 0 min-max))
                        (max:decimal (at 1 min-max))
                        (exceed-message:string
                            (format "Smart Swap Expected Output of {} out of Slippage bounds min of {} - max of {}" [feeless-final min max])
                        )
                    )
                    (if
                        (>= feeless-final min)
                        (XI_SmartSwap patron account input-id input-amount output-id nodes edges stoa-pid NO_PATH)
                        (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 BAR true [exceed-message])
                    )
                )
                (XI_SmartSwap patron account input-id input-amount output-id nodes edges stoa-pid NO_PATH)
            )
        )
    )
    (defun XI_SmartSwapExplicitRoute:object{IgnisCollectorV4.OutputCumulator}
        (patron:string 
            account:string input-id:string input-amount:decimal output-id:string slippage:decimal
            stoa-pid:decimal slippage-bounds:object{SwapperUsageV4.Slippage} bundle:object{SwapperUsageV4.SmartSwapPathBundle}
        )
        @doc "#34 Phase 8 — the bundle-based counterpart to XI_SmartSwapRouter: zero \
            \ internal searching. The route (structural connectivity, active-required, \
            \ depth-cap, correct endpoints) is already fully validated by the calling \
            \ defcap (SWPU|X>SMART-SWAP-EXPLICIT-ROUTE) before this function ever runs — \
            \ matching this codebase's client-defcap-does-all-validation convention, this \
            \ XI_* does no enforce of its own. The feeless quote for the slippage floor \
            \ check is computed via URC_HopperForKnownRoute over the bundle's EXACT \
            \ edges (not a re-derived 'best' edge — see that function's own doc for why \
            \ this matters for keeping the quote and real execution consistent)."
        (require-capability (SECURE))
        (let
            (
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (nodes:[string] (at "nodes" (at "swap-route" bundle)))
                (edges:[string] (at "edges" (at "swap-route" bundle)))
                (h-obj:object{SwapperIssueV5.Hopper} (ref-SWPI::URC_HopperForKnownRoute nodes edges input-amount))
                (ovs:[decimal] (at "output-values" h-obj))
                (feeless-final:decimal (at 0 (take -1 ovs)))
            )
            (if (!= slippage -1.0)
                (let
                    (
                        (min-max:[decimal] (UC_SlippageMinMax slippage-bounds))
                        (min:decimal (at 0 min-max))
                        (max:decimal (at 1 min-max))
                        (exceed-message:string
                            (format "Smart Swap Expected Output of {} out of Slippage bounds min of {} - max of {}" [feeless-final min max])
                        )
                    )
                    (if
                        (>= feeless-final min)
                        (XI_SmartSwap patron account input-id input-amount output-id nodes edges stoa-pid (at "boost-path" bundle))
                        (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 BAR true [exceed-message])
                    )
                )
                (XI_SmartSwap patron account input-id input-amount output-id nodes edges stoa-pid (at "boost-path" bundle))
            )
        )
    )
    (defun XI_RegisterBundlePaths (input-id:string output-id:string distinct-edges:[string] bundle:object{SwapperUsageV4.SmartSwapPathBundle})
        @doc "#34 Phase 8: cache self-warming — registers a bundle's <boost-path> and \
            \ each <stoa-paths> entry into SWPT|PathCache, ONLY when (a) the bundle \
            \ claims <is-new>=true AND (b) re-validated here from scratch (never trusting \
            \ the caller's claim — P3.1) AND (c), for stoa-paths, the first-token was \
            \ genuinely among THIS swap's own touched pools (URC_DedupFirstTokens of the \
            \ real <distinct-edges>, never blindly every entry a caller stuffed into the \
            \ bundle — matches P3.1's 'writes only as a side-effect of a real, validated, \
            \ USED path' rule, not just 'a real, validated path'). Registers via \
            \ SWPT::XE_RegisterPath (the forward-module writer, P|UEV_IMC + internal \
            \ SECURE composition) — never a caller-side grant of SWPT's own SECURE cap \
            \ directly (see XE_RegisterPath's own doc for why that would be unsafe). \
            \ XI_RegisterPath's own version-checked-refresh (#65bL Phase 1) makes every \
            \ call here safe regardless of whether an entry already exists. \
            \ #65bL fix: also registers the bundle's own <swap-route> (input-id-> \
            \ output-id) — previously never cached at all (see SwapRoute's own doc for \
            \ the ORIGINAL reason, and why #65bL's Phase 5 resolved it): the concern was \
            \ that the 'best' route is amount-sensitive (a real, value-comparing search \
            \ could legitimately prefer a different route for a different trade size), \
            \ so caching one amount's answer and serving it for another's could have been \
            \ wrong. Phase 5 already removed value-comparison from the live on-chain \
            \ default (best-of-3 -> first-found) — first-found is PURE topology \
            \ (SWPT::URC_ComputeGraphPath takes no amount parameter at all), so the \
            \ structural route itself is now provably amount-independent regardless of \
            \ which amount it was originally discovered for. Serving a cached, \
            \ off-chain-exhaustive-search-discovered route to a live first-found query is \
            \ therefore never WORSE than a fresh first-found search (same structural \
            \ validity for any amount) and is very plausibly better (a genuine exhaustive \
            \ search found it, not a first-hit BFS) — real value is still always computed \
            \ fresh, live, at execution time regardless, exactly as every other cached \
            \ entry already works."
        (require-capability (SECURE))
        (let*
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-SWPT:module{SwapTracerV4} SWPT)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sstoa:string (ref-DALOS::UR_SilverStoaID))
                (wstoa:string (ref-DALOS::UR_WrappedStoaID))
                (swap-route:object{SwapperUsageV4.SwapRoute} (at "swap-route" bundle))
                (route-nodes:[string] (at "nodes" swap-route))
                (route-edges:[string] (at "edges" swap-route))
                (route-le:integer (length route-nodes))
                (route-eligible:bool
                    (if (= route-nodes [BAR])
                        false
                        (fold (and) true
                            [
                                (ref-SWPI::URC_ValidatePathActive route-nodes route-edges)
                                (= (at 0 route-nodes) input-id)
                                (= (at (- route-le 1) route-nodes) output-id)
                            ]
                        )
                    )
                )
                (boost-path:object{SwapperUsageV4.CachedPathOrMiss} (at "boost-path" bundle))
                (boost-nodes:[string] (at "nodes" boost-path))
                (boost-edges:[string] (at "edges" boost-path))
                (boost-le:integer (length boost-nodes))
                (boost-eligible:bool
                    (if (or (not (at "is-new" boost-path)) (= boost-nodes [BAR]))
                        false
                        (fold (and) true
                            [
                                (ref-SWPI::URC_ValidatePathActive boost-nodes boost-edges)
                                (= (at 0 boost-nodes) output-id)
                                (= (at (- boost-le 1) boost-nodes) sstoa)
                            ]
                        )
                    )
                )
            )
            (if route-eligible
                (ref-SWPT::XE_RegisterPath input-id output-id route-nodes route-edges)
                "swap-route not registered (invalid or sentinel)"
            )
            (if boost-eligible
                (ref-SWPT::XE_RegisterPath output-id sstoa boost-nodes boost-edges)
                "boost-path not registered (not new, invalid, or sentinel)"
            )
            (map
                (lambda (ft:string)
                    (let*
                        (
                            (path:object{SwapperUsageV4.CachedPathOrMiss} (UC_FindStoaPath (at "stoa-paths" bundle) ft))
                            (nodes:[string] (at "nodes" path))
                            (edges:[string] (at "edges" path))
                            (le:integer (length nodes))
                            (eligible:bool
                                (if (or (not (at "is-new" path)) (= nodes [BAR]))
                                    false
                                    (fold (and) true
                                        [
                                            (ref-SWPT::URC_ValidatePathStructure nodes edges)
                                            (= (at 0 nodes) ft)
                                            (= (at (- le 1) nodes) wstoa)
                                        ]
                                    )
                                )
                            )
                        )
                        (if eligible
                            (ref-SWPT::XE_RegisterPath ft wstoa nodes edges)
                            "stoa-path not registered (not new, invalid, or sentinel)"
                        )
                    )
                )
                (URC_DedupFirstTokens distinct-edges)
            )
        )
    )
    (defun XI_SmartSwap:object{IgnisCollectorV4.OutputCumulator}
        (patron:string 
            account:string input-id:string input-amount:decimal output-id:string
            nodes:[string] edges:[string] stoa-pid:decimal boost-path:object{SwapperUsageV4.CachedPathOrMiss}
        )
        @doc "Executes the multi-hop Smart Swap. Transfers input from user, delegates hop iteration \
            \ to XI_SmartSwapCore, handles stoa-pid OURO price update, and returns final OutputCumulator. \
            \ #34 Phase 8: <boost-path> passthrough to XI_SmartSwapCore — NO_PATH sentinel from the \
            \ self-searching XI_SmartSwapRouter caller above, or a real bundle-supplied path from the \
            \ new dirty-read-injected XI_SmartSwapExplicitRoute caller. Shared unchanged by both — \
            \ nothing in this function searches for anything itself, so nothing here needed to change \
            \ beyond accepting and forwarding the one new parameter."
        (require-capability (SECURE))
        (let*
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-SWP:module{SwapperV5} SWP)
                (pp:string (ref-SWP::UR_PrimordialPool))
                (ico-input:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::C_Transfer patron account SWP|SC_NAME input-id input-amount true)
                )
                (hop-result:list
                    (XI_SmartSwapCore patron account input-amount ico-input nodes edges boost-path)
                )
                (final-netto:decimal (at 0 hop-result))
                (all-icos:[object{IgnisCollectorV4.OutputCumulator}] (at 1 hop-result))
                (hops:integer (length edges))
                (distinct-edges:[string] (distinct edges))
                (pools:integer (length distinct-edges))
                (final-ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators all-icos [final-netto hops pools distinct-edges])
                )
            )
            (if (> stoa-pid 0.0)
                (let
                    (
                        (iz-on-path:bool
                            (fold
                                (lambda (acc:bool edge:string) (or acc (= edge pp)))
                                false
                                edges
                            )
                        )
                    )
                    (if iz-on-path
                        (XI_STOA-PID|OPU pp stoa-pid)
                        true
                    )
                )
                true
            )
            final-ico
        )
    )
    (defun XI_SmartSwapCore:list
        (patron:string 
            account:string input-amount:decimal ico-input:object{IgnisCollectorV4.OutputCumulator}
            nodes:[string] edges:[string] boost-path:object{SwapperUsageV4.CachedPathOrMiss}
        )
        @doc "#34 Phase 8: <boost-path> — NO_PATH sentinel (self-searching caller, \
            \ XI_LiquidIndexPump searches internally as before) or a real bundle-supplied \
            \ id->SSTOA path (new dirty-read-injected caller) — passed through unchanged to \
            \ whichever XI_LiquidIndexPump call the last hop below fires (closure-captured \
            \ from this outer let, not threaded through the fold's own accumulator, since \
            \ it's a constant for the whole call, not something that varies per hop). \
            \ Iterates over all hops of a Smart Swap path. For each hop: computes fee-aware swap, fuels LP, \
            \ updates pool supplies, pays special targets, carries the Liquid Boost slice forward. \
            \ P0.6 direction 5 (SWP exhaustive-path-search HANDOFF doc): the Liquid Boost cut is no \
            \ longer priced-and-burned on every hop (6 independent full-graph searches on a 6-hop \
            \ route). Instead each hop converts the running carried amount into its own output token \
            \ via <SWPI::URCv_Swap> over the SAME <swpair> edge the hop's real swap already used (raw, \
            \ fee-free curve math, no search), adds this hop's own boost cut, and passes the total \
            \ forward. Only the LAST hop actually prices-and-burns, via <XI_LiquidIndexPump>, against \
            \ the single accumulated total — one graph search per SmartSwap instead of one per hop. \
            \ This intentionally does NOT reproduce the old per-hop totals (it follows the swap's own \
            \ route instead of each hop's individually-best route to SSTOA) — acceptable since this is \
            \ internal index-pump accounting, not user-facing swap output. \
            \ Returns [final-netto all-icos-list ...] — callers (<XI_SmartSwap>) only read indices \
            \ 0/1; the fold's own accumulator carries further elements (running carried-boost, and \
            \ the batched special-fee-target lists below) that have already been fully consumed by \
            \ the last hop by the time the fold finishes. \
            \ Special-fee-target batching (owner's design, 2026-08-21, P0.6-adjacent — same \
            \ HANDOFF doc; rebuilt after the original worst-case test was found to never have \
            \ exercised this path at all, since <fee-special> defaulted to 0.0): every hop still \
            \ emits its own <SWPU|S>FEED-SPECIAL-TARGETS> event (the per-hop audit trail is \
            \ unchanged), but only the LAST hop pays it — every earlier hop's targets/amounts are \
            \ appended to a running list instead, and the whole batch is paid in ONE combined \
            \ multi-token <TFT::C_MultiBulkTransfer> fired on the last hop, alongside (not instead \
            \ of) that hop's own unchanged netto+targets payout."
        (require-capability (SECURE))
        (let
            (
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (le:integer (length edges))
            )
            (fold
                (lambda
                    (acc:list idx:integer)
                    (let*
                        (
                            (current-input:decimal (at 0 acc))
                            (acc-icos:[object{IgnisCollectorV4.OutputCumulator}] (at 1 acc))
                            (carried-boost-in:decimal (at 2 acc))
                            (sp-id-lst-in:[string] (at 3 acc))
                            (sp-receiver-arr-in:[[string]] (at 4 acc))
                            (sp-amount-arr-in:[[decimal]] (at 5 acc))
                            (i-id:string (at idx nodes))
                            (o-id:string (at (+ idx 1) nodes))
                            (swpair:string (at idx edges))
                            (iz-last:bool (= idx (- le 1)))
                            (pool-type:string (ref-U|SWP::UC_PoolType swpair))
                            (fees:object{UtilitySwpV3.SwapFeez} (ref-SWPL::UDC_PoolFees swpair))
                            (A:decimal (ref-SWP::UR_Amplifier swpair))
                            (X:[decimal] (ref-SWP::UR_PoolTokenSupplies swpair))
                            (X-prec:[integer] (ref-SWP::UR_PoolTokenPrecisions swpair))
                            (input-positions:[integer] (ref-SWPI::URCv_PoolTokenPositions swpair [i-id]))
                            (output-position:integer (ref-SWP::URv_PoolTokenPosition swpair o-id))
                            (W:[decimal] (ref-SWP::UR_Weigths swpair))
                            (dsid:object{UtilitySwpV3.DirectSwapInputData}
                                (ref-U|SWP::UDC_DirectSwapInputData [i-id] [current-input] o-id)
                            )
                            (dtso:object{UtilitySwpV3.DirectTaxedSwapOutput}
                                (ref-SWPI::UC_BareboneSwapWithFeez account pool-type dsid fees A X X-prec input-positions output-position W)
                            )
                            (lp-fuel:[decimal] (at "lp-fuel" dtso))
                            (o-id-special:decimal (at "o-id-special" dtso))
                            (o-id-liquid:decimal (at "o-id-liquid" dtso))
                            (o-id-netto:decimal (at "o-id-netto" dtso))
                            (ico-fuel:object{IgnisCollectorV4.OutputCumulator}
                                (ref-SWPLC::C_Fuel patron account swpair lp-fuel false false)
                            )
                            (pt-amounts-after-fuel:[decimal] (ref-SWP::UR_PoolTokenSupplies swpair))
                            (dra:[decimal] (ref-SWPI::URC_DirectRefillAmounts swpair [i-id] [current-input]))
                            (dra-o:[decimal] (ref-SWPI::URC_DirectRefillAmounts swpair [o-id] [(fold (+) 0.0 [o-id-special o-id-liquid o-id-netto])]))
                            (remaining:[decimal] (zip (-) (zip (-) dra lp-fuel) dra-o))
                            (new-balances:[decimal] (zip (+) pt-amounts-after-fuel remaining))
                            (converted-carry:decimal
                                (if (= carried-boost-in 0.0)
                                    0.0
                                    (ref-SWPI::URCv_Swap
                                        swpair
                                        (ref-U|SWP::UDC_DirectSwapInputData [i-id] [carried-boost-in] o-id)
                                        false
                                    )
                                )
                            )
                            (carried-boost-out:decimal (+ converted-carry o-id-liquid))
                            (sp-hop-targets:list
                                (if (and (!= o-id-special 0.0) (not iz-last))
                                    (let*
                                        (
                                            (o-prec:integer (at output-position X-prec))
                                            (special-fee-targets:[string] (ref-SWP::UR_SpecialFeeTargets swpair))
                                            (target-proportions:[decimal] (ref-SWP::UR_SpecialFeeTargetsProportions swpair))
                                            (target-amounts:[decimal] (ref-U|SWP::UC_SpecialFeeOutputs target-proportions o-id-special o-prec))
                                            (fsft:list (UC_FilterSelfFromTargets account special-fee-targets target-amounts))
                                            (f-targets:[string] (at 0 fsft))
                                            (f-amounts:[decimal] (at 1 fsft))
                                        )
                                        (with-capability (SWPU|S>FEED-SPECIAL-TARGETS o-id o-id-special f-targets target-proportions f-amounts)
                                            [f-targets f-amounts]
                                        )
                                    )
                                    [[] []]
                                )
                            )
                            (hop-f-targets:[string] (at 0 sp-hop-targets))
                            (hop-f-amounts:[decimal] (at 1 sp-hop-targets))
                            (sp-id-lst-out:[string]
                                (if (!= (length hop-f-targets) 0) (+ sp-id-lst-in [o-id]) sp-id-lst-in)
                            )
                            (sp-receiver-arr-out:[[string]]
                                (if (!= (length hop-f-targets) 0) (+ sp-receiver-arr-in [hop-f-targets]) sp-receiver-arr-in)
                            )
                            (sp-amount-arr-out:[[decimal]]
                                (if (!= (length hop-f-targets) 0) (+ sp-amount-arr-in [hop-f-amounts]) sp-amount-arr-in)
                            )
                            (sp-flush:object{IgnisCollectorV4.OutputCumulator}
                                (if (and iz-last (!= (length sp-id-lst-in) 0))
                                    (ref-TFT::C_MultiBulkTransfer patron SWP|SC_NAME sp-receiver-arr-in sp-id-lst-in sp-amount-arr-in)
                                    EOC
                                )
                            )
                            (ico-special:object{IgnisCollectorV4.OutputCumulator}
                                (if iz-last
                                    (if (!= o-id-special 0.0)
                                        (let*
                                            (
                                                (o-prec:integer (at output-position X-prec))
                                                (special-fee-targets:[string] (ref-SWP::UR_SpecialFeeTargets swpair))
                                                (target-proportions:[decimal] (ref-SWP::UR_SpecialFeeTargetsProportions swpair))
                                                (target-amounts:[decimal] (ref-U|SWP::UC_SpecialFeeOutputs target-proportions o-id-special o-prec))
                                                (fsft:list (UC_FilterSelfFromTargets account special-fee-targets target-amounts))
                                                (f-targets:[string] (at 0 fsft))
                                                (f-amounts:[decimal] (at 1 fsft))
                                                (retained:decimal (at 2 fsft))
                                                (adjusted-netto:decimal (+ o-id-netto retained))
                                            )
                                            (with-capability (SWPU|S>FEED-SPECIAL-TARGETS o-id o-id-special f-targets target-proportions f-amounts)
                                                (if (!= (length f-targets) 0)
                                                    (ref-TFT::C_MultiBulkTransfer
                                                        patron
                                                        SWP|SC_NAME
                                                        [(+ [account] f-targets)]
                                                        [o-id]
                                                        [(+ [adjusted-netto] f-amounts)]
                                                    )
                                                    (ref-TFT::C_Transfer patron SWP|SC_NAME account o-id adjusted-netto true)
                                                )
                                            )
                                        )
                                        (ref-TFT::C_Transfer patron SWP|SC_NAME account o-id o-id-netto true)
                                    )
                                    EOC
                                )
                            )
                        )
                        (ref-SWP::XE_UpdateSupplies swpair new-balances)
                        [
                            o-id-netto
                            (+
                                acc-icos
                                [
                                    ico-fuel
                                    sp-flush
                                    ico-special
                                    (if (and iz-last (!= carried-boost-out 0.0))
                                        (XI_LiquidIndexPump patron o-id carried-boost-out boost-path)
                                        EOC
                                    )
                                ]
                            )
                            carried-boost-out
                            sp-id-lst-out
                            sp-receiver-arr-out
                            sp-amount-arr-out
                        ]
                    )
                )
                [input-amount [ico-input] 0.0 [] [] []]
                (enumerate 0 (- le 1))
            )
        )
    )
    (defun XI_STOA-PID|Swap:object{IgnisCollectorV4.OutputCumulator}
        (patron:string 
            account:string swpair:string dsid:object{UtilitySwpV3.DirectSwapInputData}
            slippage:decimal stoa-pid:decimal slippage-bounds:object{SwapperUsageV4.Slippage}
        )
        @doc "Swap with optional slippage. When slippage != -1.0, min/max are taken from client-supplied slippage-bounds (computed off-chain at quote time), so the check reflects pool state at execution time."
        (let
            (
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (if (= slippage -1.0)
                        (XI_Swap patron account swpair dsid)
                        (let
                            (
                                (ref-SWPI:module{SwapperIssueV5} SWPI)
                                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                                (max-toa:decimal
                                    (ref-SWPI::URCv_Swap swpair dsid true)
                                )
                                (min-max:[decimal] 
                                    (UC_SlippageMinMax slippage-bounds)
                                )
                                (min:decimal (at 0 min-max))
                                (max:decimal (at 1 min-max))
                                (exceed-message:string
                                    (format
                                        "Expected Output of {} out of Slippage bounds min of {} - max of {}"
                                        [max-toa min max]
                                    )
                                )
                            )
                            (if
                                (>= max-toa min)
                                (XI_Swap patron account swpair dsid)
                                (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 BAR true [exceed-message])
                            )
                        )
                    )
                )
            )
            (if (> stoa-pid 0.0)
                (XI_STOA-PID|OPU swpair stoa-pid)
                true
            )
            ico
        )
    )
    (defun XI_Swap:object{IgnisCollectorV4.OutputCumulator}
        (patron:string account:string swpair:string dsid:object{UtilitySwpV3.DirectSwapInputData})
        (require-capability (SWPU|X>SWAP swpair dsid))
        (let
            (
                (input-ids:[string] (at "input-ids" dsid))
                (input-amounts:[decimal] (at "input-amounts" dsid))
                (output-id:string (at "output-id" dsid))
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (pool-type:string (ref-U|SWP::UC_PoolType swpair))
                (fees:object{UtilitySwpV3.SwapFeez} (ref-SWPL::UDC_PoolFees swpair))
                (A:decimal (ref-SWP::UR_Amplifier swpair))
                (X:[decimal] (ref-SWP::UR_PoolTokenSupplies swpair))
                (X-prec:[integer] (ref-SWP::UR_PoolTokenPrecisions swpair))
                (input-positions:[integer] (ref-SWPI::URCv_PoolTokenPositions swpair input-ids))
                (output-position:integer (ref-SWP::URv_PoolTokenPosition swpair output-id))
                (W:[decimal] (ref-SWP::UR_Weigths swpair))
                (dtso:object{UtilitySwpV3.DirectTaxedSwapOutput}
                    (ref-SWPI::UC_BareboneSwapWithFeez account pool-type dsid fees A X X-prec input-positions output-position W)
                )
                (lp-fuel:[decimal] (at "lp-fuel" dtso))
                (o-id-special:decimal (at "o-id-special" dtso))
                (o-id-liquid:decimal (at "o-id-liquid" dtso))
                (o-id-netto:decimal (at "o-id-netto" dtso))
                (ico1:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::C_MultiTransfer patron account SWP|SC_NAME input-ids input-amounts true)
                )
                (ico2:object{IgnisCollectorV4.OutputCumulator}
                    (ref-SWPLC::C_Fuel patron account swpair lp-fuel false false)
                )
                (pt-amounts-after-fuel-update:[decimal] (ref-SWP::UR_PoolTokenSupplies swpair))
                (dra:[decimal] (ref-SWPI::URC_DirectRefillAmounts swpair input-ids input-amounts))
                (dra-o:[decimal] (ref-SWPI::URC_DirectRefillAmounts swpair [output-id] [(fold (+) 0.0 [o-id-special o-id-liquid o-id-netto])]))
                (remaining-amounts-for-update:[decimal] (zip (-) (zip (-) dra lp-fuel) dra-o))
                (new-balances:[decimal] (zip (+) pt-amounts-after-fuel-update remaining-amounts-for-update))
                (ico3:object{IgnisCollectorV4.OutputCumulator}
                    (if (!= o-id-special 0.0)
                        (let*
                            (
                                (o-prec:integer (at output-position X-prec))
                                (special-fee-targets:[string] (ref-SWP::UR_SpecialFeeTargets swpair))
                                (target-proportions:[decimal] (ref-SWP::UR_SpecialFeeTargetsProportions swpair))
                                (target-amounts:[decimal] (ref-U|SWP::UC_SpecialFeeOutputs target-proportions o-id-special o-prec))
                                (fsft:list (UC_FilterSelfFromTargets account special-fee-targets target-amounts))
                                (f-targets:[string] (at 0 fsft))
                                (f-amounts:[decimal] (at 1 fsft))
                                (retained:decimal (at 2 fsft))
                                (adjusted-netto:decimal (+ o-id-netto retained))
                            )
                            (with-capability (SWPU|S>FEED-SPECIAL-TARGETS output-id o-id-special f-targets target-proportions f-amounts)
                                (if (!= (length f-targets) 0)
                                    (ref-TFT::C_MultiBulkTransfer
                                        patron
                                        SWP|SC_NAME
                                        [(+ [account] f-targets)]
                                        [output-id]
                                        [(+ [adjusted-netto] f-amounts)]
                                    )
                                    (ref-TFT::C_Transfer patron SWP|SC_NAME account output-id adjusted-netto true)
                                )
                            )
                        )
                        (ref-TFT::C_Transfer patron SWP|SC_NAME account output-id o-id-netto true)
                    )
                )
            )
            (ref-SWP::XE_UpdateSupplies swpair new-balances)
            (ref-IGNIS::UDC_ConcatenateOutputCumulators 
                [
                    ico1 ico2 ico3
                    (if (!= o-id-liquid 0.0)
                        (XI_LiquidIndexPump patron output-id o-id-liquid NO_PATH)
                        EOC
                    )
                ] 
                [o-id-netto]
            )
        )
    )
    (defun XI_LiquidIndexPump:object{IgnisCollectorV4.OutputCumulator}
        (patron:string id:string amount:decimal boost-path:object{SwapperUsageV4.CachedPathOrMiss})
        @doc "#34 Phase 8: <boost-path> passthrough — NO_PATH sentinel from the \
            \ self-searching caller, or a real bundle-supplied path from the new \
            \ dirty-read-injected caller. See XI_RawLiquidPump's doc for validation."
        (require-capability (SECURE))
        (let
            (
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (XI_RawLiquidPump patron id amount boost-path)
                )
                (raw-liquid-pump-data:list (at "output" ico))
            )
            (if (= (length raw-liquid-pump-data) 0)
                ico
                (let
                    (
                        (increment:decimal (at 0 raw-liquid-pump-data))
                    )
                    (with-capability (SWPU|S>LIQUID-BOOST id amount increment)
                        (XI_Pumpdate raw-liquid-pump-data)
                    )
                    ico
                )
            )
        )
    )
    (defun XI_RawLiquidPump:object{IgnisCollectorV4.OutputCumulator}
        (patron:string id:string amount:decimal boost-path:object{SwapperUsageV4.CachedPathOrMiss})
        @doc "Operation that pumps LiquidIndex, returns the Pump Increment in the output object \
            \ Can be used for a Pool Token that already exists in the SWP|SC_NAME. \
            \ P0.6 fix (SWP exhaustive-path-search HANDOFF doc): routes via \
            \ <SWPI::URC_HopperActiveShortest> (single shortest BFS route), not \
            \ <URC_HopperActive> (best-of-3 alternate-route search) — this fires once \
            \ per SmartSwap hop, so the best-of-3 search's cost was being multiplied \
            \ by hop-count x 3 to price a residual fee slice that only needs *a* \
            \ valid route to SSTOA, not the optimal one. \
            \ #34 Phase 8: <boost-path> is NO_PATH (the [BAR]-nodes sentinel) for the \
            \ self-searching CC_SmartSwap caller (searches internally, as above) or a \
            \ real bundle-supplied id->SSTOA path for the new dirty-read-injected caller \
            \ (validated here — active-required, same standard <URC_HopperActiveShortest> \
            \ already enforced — before being trusted; an invalid or malformed supplied \
            \ path degrades to 'no boost pumped this time', same graceful EOC fallback \
            \ as a genuine no-route-found case, never a crash or an aborted swap)."
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (sstoa:string (ref-DALOS::UR_SilverStoaID))
                (liquidindex:string (at 0 (ref-DPTF::UR_RewardBearingToken sstoa)))
                (lqi:decimal (ref-ATS::URC_Index liquidindex))
            )
            (if (= id sstoa)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [(ref-DPTF::C_Burn patron SWP|SC_NAME sstoa amount)]
                    [(- (ref-ATS::URC_Index liquidindex) lqi)]
                )
                (let
                    (
                        (ref-SWPI:module{SwapperIssueV5} SWPI)
                        (is-sentinel:bool (= (at "nodes" boost-path) [BAR]))
                        (is-valid-supplied:bool
                            (if is-sentinel
                                false
                                (and
                                    (ref-SWPI::URC_ValidatePathActive (at "nodes" boost-path) (at "edges" boost-path))
                                    (and
                                        (= (at 0 (at "nodes" boost-path)) id)
                                        (= (at (- (length (at "nodes" boost-path)) 1) (at "nodes" boost-path)) sstoa)
                                    )
                                )
                            )
                        )
                        (h-obj:object{SwapperIssueV5.Hopper}
                            (if is-sentinel
                                (ref-SWPI::URC_HopperActiveShortest id sstoa amount)
                                (if is-valid-supplied
                                    (ref-SWPI::URC_HopperForKnownRoute (at "nodes" boost-path) (at "edges" boost-path) amount)
                                    {"nodes" : [], "edges" : [], "output-values" : []}
                                )
                            )
                        )
                        (path-to-sstoa:[string] (at "nodes" h-obj))
                        (edges:[string] (at "edges" h-obj))
                        (ovs:[decimal] (at "output-values" h-obj))
                    )
                    (if (= (length ovs) 0)
                        EOC
                        (let
                            (
                                (final-boost-output:decimal (at 0 (take -1 ovs)))
                                (ico:object{IgnisCollectorV4.OutputCumulator}
                                    (ref-DPTF::C_Burn patron SWP|SC_NAME sstoa final-boost-output)
                                )
                            )
                            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                [ico]
                                [(- (ref-ATS::URC_Index liquidindex) lqi) path-to-sstoa edges ovs amount]
                            )
                        )
                    )
                )
            )
        )
    )
    (defun XI_Pumpdate (raw-liquid-pump-data:list)
        (require-capability (SECURE))
        (if (= (length raw-liquid-pump-data) 5)
            (let
                (
                    (ref-SWP:module{SwapperV5} SWP)
                    (path-to-sstoa:[string] (at 1 raw-liquid-pump-data))
                    (edges:[string] (at 2 raw-liquid-pump-data))
                    (ovs:[decimal] (at 3 raw-liquid-pump-data))
                    (amount:decimal (at 4 raw-liquid-pump-data))
                    (le:integer (length edges))
                )
                (map
                    (lambda
                        (idx:integer)
                        (let
                            (
                                (first-id:string (at idx path-to-sstoa))
                                (second-id:string (at (+ idx 1) path-to-sstoa))
                                (hop:string (at idx edges))
                                (first-amount:decimal
                                    (if (= idx 0)
                                        amount
                                        (at (- idx 1) ovs)
                                    )
                                )
                                (second-amount:decimal (at idx ovs))
                                (f-id-hop-a:decimal (ref-SWP::UR_PoolTokenSupply hop first-id))
                                (s-id-hop-a:decimal (ref-SWP::UR_PoolTokenSupply hop second-id))
                            )
                            (ref-SWP::XE_UpdateSupply hop first-id (+ f-id-hop-a first-amount))
                            (ref-SWP::XE_UpdateSupply hop second-id (- s-id-hop-a second-amount))
                        )
                    )
                    (enumerate 0 (- le 1))
                )
            )
            true
        )
    )
    (defun XI_STOA-PID|OPU (swpair:string stoa-pid:decimal)
        @doc "If <swpair> is primordial, <ouro-auto-price-via-swaps> is true, and \
            \ Ouro price moves more that 1 promile, update price"
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (iz-auto:bool (ref-DALOS::UR_OuroAutoPriceUpdate))
            )
            (if iz-auto
                (let
                    (
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                        (ref-SWPI:module{SwapperIssueV5} SWPI)
                        (ouro-id:string (ref-DALOS::UR_OuroborosID))
                        (ouro-prec:integer (ref-DPTF::UR_Decimals ouro-id))
                        (stored-ouro-price:decimal (ref-DALOS::UR_OuroborosPrice))
                        (current-ouro-price:decimal (ref-SWPI::URC_OuroPrimordialPrice))
                        (dev:decimal 0.001)
                        (min:decimal (floor (* stored-ouro-price (- 1.0 dev)) ouro-prec))
                        (max:decimal (floor (* stored-ouro-price (+ 1.0 dev)) ouro-prec))
                        (iz-update:bool
                            (if (or (< current-ouro-price min) (> current-ouro-price max))
                                true false
                            )
                        )
                    )
                    (if iz-update
                        (ref-DALOS::XB_UpdateOuroPrice current-ouro-price)
                        true
                    )
                )
                true
            )
        )
    )
    (defun C_ToggleSwapCapability:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string swpair:string toggle:bool)
        @doc "Executor: ENFORCED INDIRECTLY, downstream, and nothing here proves it: SPWU|C>TOGGLE-SWAP \
            \ enforces only the pool-worth floor and takes no account at all. The proof is \
            \ SWP::C_ToggleAddOrSwap, whose UEV_ExecutorIsOwnerKonto binds <executor> to \
            \ (UR_OwnerKonto swpair) and whose SWP|C>ADD-OR-SWAP enforces CAP_Owner on that \
            \ same pool -- its own @doc names itself the ONLY ownership check in this chain. \
            \ (patron/executor canon 2.2, indirect route named, 2026-09-22.)"
        (P|UEV_IMC)
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            (with-capability (SPWU|C>TOGGLE-SWAP swpair toggle)
                (ref-SWP::C_ToggleAddOrSwap patron executor swpair toggle false)
            )
        )
    )
    (defun CC_SmartSwap:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string input-id:string input-amount:decimal output-id:string slippage:decimal stoa-pid:decimal slippage-bounds:object{SwapperUsageV4.Slippage})
        @doc "Executes a Smart Swap from <input-id> to <output-id> across multiple pools using BFS path tracing. \
            \ Each hop executes a full swap with fees (LP, special, boost via Option B). \
            \ When slippage != -1.0, slippage-bounds must be the pre-computed object from UDC_SpawnSmartSwapSlippageBounds. \
            \ When slippage == -1.0, pass a dummy object (e.g. UDC_Slippage 0.0 0 0.0). \
            \ #34 Phase 8: renamed from C_SmartSwap — this is the self-searching (BFS in-transaction) \
            \ variant, kept for comparison/fallback. The bundle-based, dirty-read-injected variant \
            \ takes the freed C_SmartSwap name. \
            \ #65L fix: the BFS path search (<h-obj>) is computed exactly ONCE here and \
            \ threaded through the defcap and XI_SmartSwapRouter, instead of each \
            \ independently re-running SWPI::URC_HopperActive's full-graph search. \
            \ \
            \ Executor: ENFORCED INDIRECTLY. No capability here proves it -- the swap caps take the \
            \ account only to EXPOSE it in their @event, and SWPU|X>SWAP validates the swap SHAPE. \
            \ The proof is the DEBIT: XI_Swap calls TFT::C_MultiTransfer with <executor> in the \
            \ executor slot, moving the input tokens OUT of it, which enforces \
            \ CAP_EnforceAccountOwnership once per leg via DPTF|C>MULTI-TRANSFER -> \
            \ XB_DebitTrueFungible -> DPTF|C>DEBIT. \
            \ (patron/executor canon 2.2, indirect route named, 2026-09-22.)"
        (P|UEV_IMC)
        (let
            (
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (h-obj:object{SwapperIssueV5.Hopper} (ref-SWPI::URC_HopperActive input-id output-id input-amount))
            )
            (if (!= slippage -1.0)
                (with-capability (SWPU|C>SMART-SWAP-WITH-SLIPPAGE executor input-id input-amount output-id slippage slippage-bounds h-obj)
                    (XI_SmartSwapRouter patron executor input-id input-amount output-id slippage stoa-pid slippage-bounds h-obj)
                )
                (with-capability (SWPU|C>SMART-SWAP-NO-SLIPPAGE executor input-id input-amount output-id slippage h-obj)
                    (XI_SmartSwapRouter patron executor input-id input-amount output-id slippage stoa-pid slippage-bounds h-obj)
                )
            )
        )
    )
    (defun C_SmartSwap:list
        (patron:string 
            executor:string input-id:string input-amount:decimal output-id:string slippage:decimal
            stoa-pid:decimal slippage-bounds:object{SwapperUsageV4.Slippage} bundle:object{SwapperUsageV4.SmartSwapPathBundle}
        )
        @doc "#34 Phase 8 — the bundle-based, dirty-read-injected SmartSwap: performs \
            \ ZERO internal searching. <bundle> (SmartSwapPathBundle) is assembled \
            \ entirely client-side per the exhaustive-path-search HANDOFF doc's P3.7 \
            \ orchestration sequence — swap-route (A->B), boost-path (B->SSTOA) and \
            \ stoa-paths (each distinct pool's first-token->WSTOA) are all dirty-read \
            \ off-chain before this transaction is ever submitted. Built ALONGSIDE, not \
            \ replacing, CC_SmartSwap (the original self-searching variant) for direct \
            \ A/B gas comparison (P3.5.2) — same slippage/no-slippage split, same \
            \ IGNIS-billing shape at the Talos layer. \
            \ Returns [ico stoa-results] — a WIDER container, not a schema change to the \
            \ shared IgnisCollectorV3.OutputCumulator (P3.10, settled 2026-08-21): <ico> \
            \ carries the same [final-netto hops pools distinct-edges] output shape \
            \ CC_SmartSwap already does (for like-for-like comparison), <stoa-results> is \
            \ the P3.4 dumb-writer's precomputed [{pool, stoa-value}, ...] list — Talos \
            \ maps it straight into XE_UpdateStoaValue with no URC_PoolValue re-derivation \
            \ at all, for every pool this call actually priced. \
            \ Cache self-warming: after a real execution, XI_RegisterBundlePaths \
            \ registers whichever of <swap-route>/<boost-path>/<stoa-paths> are valid \
            \ and actually used this round — via SWPT::XE_RegisterPath (the proper \
            \ forward-module writer), never a caller-side grant of SWPT's own SECURE \
            \ cap directly (see XE_RegisterPath's own doc for why that would be unsafe — \
            \ confirmed against this codebase's own ATS audit findings before landing). \
            \ #65bL fix: <swap-route> registration is new — see SwapRoute's own doc for \
            \ why it's now safe to cache (Phase 5 dropped the live default from best-of-3 \
            \ to first-found, making the structural route amount-independent). \
            \ Runs INSIDE the with-capability block below via XI_SmartSwapAndRegister — \
            \ a granted capability's scope is its own dynamic extent, not the rest of \
            \ the transaction (confirmed the hard way: 'require-capability: not granted' \
            \ when this was first tried as a separate call after the with-capability \
            \ block had already returned). \
            \ \
            \ Executor: ENFORCED INDIRECTLY, exactly as its CC_SmartSwap twin. No capability here \
            \ proves it. The proof is the DEBIT inside XI_Swap -- TFT::C_MultiTransfer with \
            \ <executor> in the executor slot -- reached through XI_STOA-PID|Swap. Note this is an \
            \ INTERNAL hop, so _executorenforced's FORWARDED branch cannot see it: that branch \
            \ matches cross-module `ref-X::` hand-offs, which is correct, because a foreign module \
            \ is what would do the proving. An internal hop has to be traced by a human and \
            \ written down, which is what this paragraph is. \
            \ (patron/executor canon 2.2, indirect route named, 2026-09-22.)"
        (P|UEV_IMC)
        (if (!= slippage -1.0)
            (with-capability
                (SWPU|C>SMART-SWAP-EXPLICIT-ROUTE-WITH-SLIPPAGE executor input-id input-amount output-id slippage slippage-bounds bundle)
                (XI_SmartSwapAndRegister patron executor input-id input-amount output-id slippage stoa-pid slippage-bounds bundle)
            )
            (with-capability
                (SWPU|C>SMART-SWAP-EXPLICIT-ROUTE-NO-SLIPPAGE executor input-id input-amount output-id slippage bundle)
                (XI_SmartSwapAndRegister patron executor input-id input-amount output-id slippage stoa-pid slippage-bounds bundle)
            )
        )
    )
    (defun C_Swap:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string slippage:decimal stoa-pid:decimal slippage-bounds:object{SwapperUsageV4.Slippage})
        @doc "Execute swap. When slippage != -1.0, slippage-bounds must be the pre-computed slippage object from quote time (e.g. UDC_SlippageObject); when slippage == -1.0, pass a dummy object (e.g. UDC_Slippage 0.0 0 0.0). \
            \ \
            \ Executor: ENFORCED INDIRECTLY. No capability here proves it -- the swap caps take the \
            \ account only to EXPOSE it in their @event, and SWPU|X>SWAP validates the swap SHAPE. \
            \ The proof is the DEBIT: XI_Swap calls TFT::C_MultiTransfer with <executor> in the \
            \ executor slot, moving the input tokens OUT of it, which enforces \
            \ CAP_EnforceAccountOwnership once per leg via DPTF|C>MULTI-TRANSFER -> \
            \ XB_DebitTrueFungible -> DPTF|C>DEBIT. \
            \ (patron/executor canon 2.2, indirect route named, 2026-09-22.)"
        (P|UEV_IMC)
        (let
            (
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (ref-SWP:module{SwapperV5} SWP)
                (dsid:object{UtilitySwpV3.DirectSwapInputData}
                    (ref-U|SWP::UDC_DirectSwapInputData input-ids input-amounts output-id)
                )
                (pp:string (ref-SWP::UR_PrimordialPool))
                (l:integer (length input-ids))
                (s-or-m:bool (if (= l 1) true false))
            )
            (if (= swpair pp)
                (if s-or-m
                    (if (!= slippage -1.0)
                        (with-capability (SWPU|OPU|C>SINGL-SWAP-WITH-SLIPPAGE executor swpair dsid slippage slippage-bounds)
                            (XI_STOA-PID|Swap patron executor swpair dsid slippage stoa-pid slippage-bounds)
                        )
                        (with-capability (SWPU|OPU|C>SINGL-SWAP-NO-SLIPPAGE executor swpair dsid slippage)
                            (XI_STOA-PID|Swap patron executor swpair dsid slippage stoa-pid slippage-bounds)
                        )
                    )
                    (if (!= slippage -1.0)
                        (with-capability (SWPU|OPU|C>MULTI-SWAP-WITH-SLIPPAGE executor swpair dsid slippage slippage-bounds)
                            (XI_STOA-PID|Swap patron executor swpair dsid slippage stoa-pid slippage-bounds)
                        )
                        (with-capability (SWPU|OPU|C>MULTI-SWAP-NO-SLIPPAGE executor swpair dsid slippage)
                            (XI_STOA-PID|Swap patron executor swpair dsid slippage stoa-pid slippage-bounds)
                        )
                    )
                )
                (if s-or-m
                    (if (!= slippage -1.0)
                        (with-capability (SWPU|C>SINGL-SWAP-WITH-SLIPPAGE executor swpair dsid slippage slippage-bounds)
                            (XI_STOA-PID|Swap patron executor swpair dsid slippage -1.0 slippage-bounds)
                        )
                        (with-capability (SWPU|C>SINGL-SWAP-NO-SLIPPAGE executor swpair dsid slippage)
                            (XI_STOA-PID|Swap patron executor swpair dsid slippage -1.0 slippage-bounds)
                        )
                    )
                    (if (!= slippage -1.0)
                        (with-capability (SWPU|C>MULTI-SWAP-WITH-SLIPPAGE executor swpair dsid slippage slippage-bounds)
                            (XI_STOA-PID|Swap patron executor swpair dsid slippage -1.0 slippage-bounds)
                        )
                        (with-capability (SWPU|C>MULTI-SWAP-NO-SLIPPAGE executor swpair dsid slippage)
                            (XI_STOA-PID|Swap patron executor swpair dsid slippage -1.0 slippage-bounds)
                        )
                    )
                )
            )
        )
    )
)

;; --- tables for 19_SWPU.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_01/2_Core/20_MTX-SWP.pact =================
;; SwapperMtxV6: already deployed and unchanged -- see LIVE_INTERFACES

(module MTX-SWP GOV
    @doc "MTX-SWP (SwapperMtxV4) provides multi-step (defpact) versions of SWP pool issuance \
        \ and liquidity addition, originally to split work under an old per-transaction gas \
        \ ceiling (now kept for continuity/example, no longer strictly required). Its \
        \ defpacts stage validation, IGNIS/STOA collection, LP minting, and LP \
        \ transfer/freeze/sleep across steps with rollback, delegating writes to SWPL and \
        \ SWPI::XE_IssueWrite."
    (implements OuronetPolicyV2)
    (implements SwapperMtxV6)
    (defconst GOV|MD_MTX-SWP                            (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|MTX-SWP_ADMIN)))
    (defcap GOV|MTX-SWP_ADMIN ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (master:string "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
                (g1:guard GOV|MD_MTX-SWP)
                (g2:guard (ref-DALOS::UR_AccountGuard master))
            )
            (enforce-one
                "MTX-SWP Ownership not verified"
                [
                    (enforce-guard g1)
                    (enforce-guard g2)
                ]
            )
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
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})                        
    (deftable P|MT:{OuronetPolicyV2.P|MS})                      
    (defcap P|MTX-SWP|CALLER ()
        @doc "This module's identity as an inter-module caller: the guard registered into other \
        \ modules' IMPs by <P|A_Define> is `(create-capability-guard (P|MTX-SWP|CALLER))`, so \
        \ `P|UEV_IMC` over there passes exactly when THIS is in scope over here. \
        \ \
        \ IT IS ACQUIRED DIRECTLY AT EVERY BILLING SITE IN THIS MODULE, and that is not \
        \ redundancy. The IGNIS collectors became `P|UEV_IMC`-protected on 2026-09-20. On the \
        \ ordinary path nothing has to do this: Talos acquires <P|TALOS-SUMMONER> at the top, \
        \ `P|UEV_IMC` is depth-invariant, and every nested core call inherits it. A DEFPACT \
        \ STEP INHERITS NOTHING -- it arrives in its own transaction through <continue-pact> \
        \ with an empty capability scope -- and this module is almost entirely defpacts that \
        \ bill. Hence the explicit acquire, scoped to the collect call and nothing wider."
        true
    )
    (defcap P|MTX-SWP|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|MTX-SWP|CALLER))
        (compose-capability (SECURE))
    )
    (defcap P|DT ()
        (compose-capability (P|MTX-SWP|REMOTE-GOV))
        (compose-capability (P|MTX-SWP|CALLER))
    )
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
        (with-capability (GOV|MTX-SWP_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|MTX-SWP_ADMIN)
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|MTX-SWP_ADMIN)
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
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
        (with-capability (GOV|MTX-SWP_ADMIN)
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
                (ref-P|BRD:module{OuronetPolicyV2} BRD)
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|VST:module{OuronetPolicyV2} VST)
                (ref-P|ORBR:module{OuronetPolicyV2} OUROBOROS)
                (ref-P|SWPT:module{OuronetPolicyV2} SWPT)
                (ref-P|SWP:module{OuronetPolicyV2} SWP)
                (ref-P|SWPL:module{OuronetPolicyV2} SWPL)
                (ref-P|SWPI:module{OuronetPolicyV2} SWPI)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|MTX-SWP|CALLER)))
            )
            (ref-P|VST::P|A_Add
                "MTX-SWP|RemoteSwpGov"
                (create-capability-guard (P|MTX-SWP|REMOTE-GOV))
            )
            (ref-P|SWP::P|A_Add
                "MTX-SWP|RemoteSwpGov"
                (create-capability-guard (P|MTX-SWP|REMOTE-GOV))
            )
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|ORBR::P|A_AddIMP mg)
            (ref-P|VST::P|A_AddIMP mg)
            (ref-P|SWPT::P|A_AddIMP mg)
            (ref-P|SWP::P|A_AddIMP mg)
            (ref-P|SWPL::P|A_AddIMP mg)
            (ref-P|SWPI::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )
    (defconst SWP|SC_NAME                               (GOV|SWP|SC_NAME))
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst LQ|INITIATION-FEE:decimal                  100.0)
    (defcap SECURE ()
        true
    )
    (defcap MTX-SWP|C>ISSUE-S-POOL (pool-tokens:[object{SwapperV5.PoolTokens}])
        @event
        (compose-capability (SECURE))
    )
    (defcap MTX-SWP|C>ISSUE-W-POOL (pool-tokens:[object{SwapperV5.PoolTokens}])
        @event
        (compose-capability (SECURE))
    )
    (defcap MTX-SWP|C>ISSUE-P-POOL (pool-tokens:[object{SwapperV5.PoolTokens}])
        @event
        (compose-capability (SECURE))
    )
    (defcap MTX-SWP|S>ADD-LQ (stoa-pid:decimal)
        @doc "Records the STOA-PID the MTX was initiated with"
        @event
        true
    )
    (defcap MTX-SWP|C>ISSUE (p:bool)
        (compose-capability (P|DT))
        (if p
            (compose-capability (GOV|MTX-SWP_ADMIN))
            true
        )
    )
    (defcap MTX-SWP|C>ADD-STANDARD-LQ (swpair:string ld:object{SwapperLiquidityV4.LiquidityData})
        @event
        (compose-capability (MTX-SWP|C>X-ADD-LQ swpair ld))
    )
    (defcap MTX-SWP|C>ADD-ICED-LQ (swpair:string ld:object{SwapperLiquidityV4.LiquidityData})
        @event
        (compose-capability (MTX-SWP|C-ADD-CHILLED-LQ swpair ld))
    )
    (defcap MTX-SWP|C>ADD-GLACIAL-LQ (swpair:string ld:object{SwapperLiquidityV4.LiquidityData})
        @event
        (compose-capability (MTX-SWP|C-ADD-CHILLED-LQ swpair ld))
    )
    (defcap MTX-SWP|C>ADD-FROZEN-LQ 
        (swpair:string frozen-dptf:string ld:object{SwapperLiquidityV4.LiquidityData})
        @event
        (let
            (
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC) 
            )
            (ref-SWPLC::UEV_AddFrozenLiquidity swpair frozen-dptf)
            (compose-capability (MTX-SWP|C-ADD-CHILLED-LQ swpair ld))
        )
    )
    (defcap MTX-SWP|C>ADD-SLEEPING-LQ 
        (account:string swpair:string sleeping-dpof:string nonce:integer ld:object{SwapperLiquidityV4.LiquidityData})
        @event
        (let
            (
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
            )
            (ref-SWPLC::UEV_AddSleepingLiquidity account swpair sleeping-dpof nonce)
            (compose-capability (MTX-SWP|C-ADD-DORMANT-LQ swpair ld))
        )
    )
    (defcap MTX-SWP|C-ADD-DORMANT-LQ (swpair:string ld:object{SwapperLiquidityV4.LiquidityData})
        (let
            (
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
            )
            (ref-SWPLC::UEV_AddDormantLiquidity swpair)
            (compose-capability (MTX-SWP|C>X-ADD-LQ swpair ld))
        )
    )
    (defcap MTX-SWP|C-ADD-CHILLED-LQ (swpair:string ld:object{SwapperLiquidityV4.LiquidityData})
        (let
            (
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC) 
            )
            (ref-SWPLC::UEV_AddChilledLiquidity swpair ld)
            (compose-capability (MTX-SWP|C>X-ADD-LQ swpair ld))
        )
    )
    (defcap MTX-SWP|C>X-ADD-LQ (swpair:string ld:object{SwapperLiquidityV4.LiquidityData})
        (let
            (
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC) 
            )
            (ref-SWPLC::UEV_AddLiquidity swpair ld)
            (compose-capability (P|DT))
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
    (defun CT_EmptyCumulator ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )
    (defun UR_PoolState:object{SwapperLiquidityV4.PoolState} (swpair:string)
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPL:module{SwapperLiquidityV4} SWPL)
            )
            (ref-SWPL::UDC_PoolState
                (ref-SWP::UR_Amplifier swpair)
                (ref-SWPL::UDC_PoolFees swpair)
                (ref-SWP::UR_PoolTokenSupplies swpair)
                (ref-SWP::UR_Weigths swpair)
                (ref-SWP::URC_LpCapacity swpair)
                (ref-SWP::UR_SpecialFeeTargets swpair)
                (ref-SWP::UR_SpecialFeeTargetsProportions swpair)
            )
        )
    )
    (defun C_IssueStablePool
        (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool)
        @doc "Multi-transaction door to a STABLE pool issuance -- the defpact twin of \
            \ <SWPI|C_Issue>, for when the single-transaction form will not fit in one TX. \
            \ EXECUTOR PROOF (indirect, via a defpact): <MTX|C_Issue> forwards <executor> into \
            \ <SWPI::XE_IssueWrite>, whose <TFT::C_MultiTransfer> DEBITS the pool's seed tokens \
            \ from it. The debit is the proof -- a caller naming an account it does not own \
            \ cannot fund the pool. Invisible to the FORWARDED check because the first hop is a \
            \ SAME-MODULE defpact, not a <ref-X::> call."
        (P|UEV_IMC)
        (with-capability (MTX-SWP|C>ISSUE-S-POOL pool-tokens)
            (MTX|C_Issue
                patron executor pool-tokens fee-lp
                (make-list (length pool-tokens) 1.0)
                amp p
            )
        )
    )
    (defun C_IssueWeightedPool
        (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool)
        @doc "Multi-transaction door to a WEIGHTED pool issuance -- the defpact twin of \
            \ <SWPI|C_Issue>, for when the single-transaction form will not fit in one TX. \
            \ EXECUTOR PROOF (indirect, via a defpact): <MTX|C_Issue> forwards <executor> into \
            \ <SWPI::XE_IssueWrite>, whose <TFT::C_MultiTransfer> DEBITS the pool's seed tokens \
            \ from it. The debit is the proof -- a caller naming an account it does not own \
            \ cannot fund the pool. Invisible to the FORWARDED check because the first hop is a \
            \ SAME-MODULE defpact, not a <ref-X::> call."
        (P|UEV_IMC)
        (with-capability (MTX-SWP|C>ISSUE-W-POOL pool-tokens)
            (MTX|C_Issue
                patron executor pool-tokens fee-lp
                weights
                -1.0 p
            )
        )
    )
    (defun C_IssueStandardPool
        (patron:string executor:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool)
        @doc "Multi-transaction door to a STANDARD pool issuance -- the defpact twin of \
            \ <SWPI|C_Issue>, for when the single-transaction form will not fit in one TX. \
            \ EXECUTOR PROOF (indirect, via a defpact): <MTX|C_Issue> forwards <executor> into \
            \ <SWPI::XE_IssueWrite>, whose <TFT::C_MultiTransfer> DEBITS the pool's seed tokens \
            \ from it. The debit is the proof -- a caller naming an account it does not own \
            \ cannot fund the pool. Invisible to the FORWARDED check because the first hop is a \
            \ SAME-MODULE defpact, not a <ref-X::> call."
        (P|UEV_IMC)
        (with-capability (MTX-SWP|C>ISSUE-P-POOL pool-tokens)
            (MTX|C_Issue
                patron executor pool-tokens fee-lp
                (make-list (length pool-tokens) 1.0)
                -1.0 p
            )
        )
    )
    (defun C_AddStandardLiquidity
        (patron:string executor:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        @doc "Multi-transaction door to a STANDARD (asymmetric, gaseous) liquidity addition. \
            \ EXECUTOR PROOF (indirect, via a defpact): <MTX|C_AddLiquidity> forwards <executor> \
            \ into <SWPL::XE_STOA-PID|AddLiquidity>, which reaches <XI_AddLiqSendAndMint>, where \
            \ <TFT::C_MultiTransfer> DEBITS the supplied liquidity from it. The debit is the \
            \ proof. Invisible to the FORWARDED check because the first hop is a SAME-MODULE \
            \ defpact, not a <ref-X::> call."
        (P|UEV_IMC)
        (with-capability (MTX-SWP|S>ADD-LQ stoa-pid)
            (MTX|C_AddLiquidity patron executor swpair input-amounts true true stoa-pid)
        )
    )
    (defun C_AddIcedLiquidity
        (patron:string executor:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        @doc "Multi-transaction door to an ICED (balanced, gaseous) liquidity addition. \
            \ EXECUTOR PROOF (indirect, via a defpact): <MTX|C_AddLiquidity> forwards <executor> \
            \ into <SWPL::XE_STOA-PID|AddLiquidity>, which reaches <XI_AddLiqSendAndMint>, where \
            \ <TFT::C_MultiTransfer> DEBITS the supplied liquidity from it. The debit is the \
            \ proof. Invisible to the FORWARDED check because the first hop is a SAME-MODULE \
            \ defpact, not a <ref-X::> call."
        (P|UEV_IMC)
        (with-capability (MTX-SWP|S>ADD-LQ stoa-pid)
            (MTX|C_AddLiquidity patron executor swpair input-amounts false true stoa-pid)
        )
    )
    (defun C_AddGlacialLiquidity
        (patron:string executor:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        @doc "Multi-transaction door to a GLACIAL (balanced, non-gaseous) liquidity addition. \
            \ EXECUTOR PROOF (indirect, via a defpact): <MTX|C_AddLiquidity> forwards <executor> \
            \ into <SWPL::XE_STOA-PID|AddLiquidity>, which reaches <XI_AddLiqSendAndMint>, where \
            \ <TFT::C_MultiTransfer> DEBITS the supplied liquidity from it. The debit is the \
            \ proof. Invisible to the FORWARDED check because the first hop is a SAME-MODULE \
            \ defpact, not a <ref-X::> call."
        (P|UEV_IMC)
        (with-capability (MTX-SWP|S>ADD-LQ stoa-pid)
            (MTX|C_AddLiquidity patron executor swpair input-amounts false false stoa-pid)
        )
    )
    (defun C_AddFrozenLiquidity
        (patron:string executor:string swpair:string frozen-dptf:string input-amount:decimal stoa-pid:decimal)
        @doc "Multi-transaction door to a FROZEN-DPTF liquidity addition -- the VST unwrap path. \
            \ EXECUTOR PROOF (indirect, via a defpact): <MTX|C_AddFrozenLiquidity> moves the \
            \ frozen token with <TFT::C_Transfer>, which DEBITS <executor> before the VST burn \
            \ that releases the underlying. The debit is the proof. Invisible to the FORWARDED \
            \ check because the first hop is a SAME-MODULE defpact, not a <ref-X::> call."
        (P|UEV_IMC)
        (with-capability (MTX-SWP|S>ADD-LQ stoa-pid)
            (MTX|C_AddFrozenLiquidity patron executor swpair frozen-dptf input-amount stoa-pid)
        )
    )
    (defun C_AddSleepingLiquidity
        (patron:string executor:string swpair:string sleeping-dpof:string nonce:integer stoa-pid:decimal)
        @doc "Multi-transaction door to a SLEEPING-DPOF liquidity addition -- the VST unwrap \
            \ path. EXECUTOR PROOF (indirect, via a defpact): <MTX|C_AddSleepingLiquidity> moves \
            \ the sleeping nonce with <DPOF::C_Transfer>, which DEBITS <executor> before the \
            \ burn that releases the underlying. The debit is the proof. Invisible to the \
            \ FORWARDED check because the first hop is a SAME-MODULE defpact, not a <ref-X::> \
            \ call."
        (P|UEV_IMC)
        (with-capability (MTX-SWP|S>ADD-LQ stoa-pid)
            (MTX|C_AddSleepingLiquidity patron executor swpair sleeping-dpof nonce stoa-pid)
        )
    )
    (defun UC_AddLiquidityChurnKey:string (asymmetric-collection:bool gaseous-collection:bool)
        @doc "The IGNIS price key MTX|C_AddLiquidity must bill, chosen by the SAME two collection \
            \ flags that decide which variant it is running -- (t,t) Standard, (f,t) Iced, \
            \ (f,f) Glacial, matching the C_Add*Liquidity wrappers above and SWPLC's twins. \
            \ ADDED 2026-09-14 with the lp-churn repair below; see the step-0 comment."
        (cond
            ((and asymmetric-collection gaseous-collection) "SWP|C_AddStandardLiquidity")
            ((and (not asymmetric-collection) gaseous-collection) "SWP|C_AddIcedLiquidity")
            "SWP|C_AddGlacialLiquidity"
        )
    )
    (defun URCi_AddLiquidityInitiation:object{IgnisCollectorV4.OutputCumulator} ()
        @doc "The INITIATION slice every multi-step add-liquidity pays in step 0, before \
            \ anything is validated. Deliberately small: step 0 only QUOTES, and a quote \
            \ that a stranger's ordinary trade can invalidate must not cost the quoter the \
            \ whole deterrent. The remainder is taken by URCi_AddLiquidityChurnRemainder in \
            \ the step that succeeds, so the TOTAL is unchanged."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                LQ|INITIATION-FEE SWP|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) []
            )
        )
    )
    (defun URCi_AddLiquidityChurnRemainder:object{IgnisCollectorV4.OutputCumulator}
        (op-key:string)
        @doc "The rest of OP-KEY's lp-churn deterrent, after the step-0 initiation slice. \
            \ Charged in the EXECUTION step, i.e. only once the pool state has been checked \
            \ and the liquidity is actually being added. LQ|INITIATION-FEE + this = the full \
            \ UC_IgnisPrice the single-tx twin in 18_SWPLC.pact bills in one go; the split is \
            \ a timing change, not a discount. Pinned by modules/SWP.repl <<SWPX-LQSPLIT>>."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (- (ref-IGNIS::UC_IgnisPrice op-key "lp-churn") LQ|INITIATION-FEE)
                SWP|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) []
            )
        )
    )
    (defpact MTX|C_AddLiquidity 
        (
            patron:string account:string swpair:string input-amounts:[decimal] 
            asymmetric-collection:bool gaseous-collection:bool stoa-pid:decimal
        )
        (step
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                    (pool-state:object{SwapperLiquidityV4.PoolState}
                        (UR_PoolState swpair)
                    )
                    (ld:object{SwapperLiquidityV4.LiquidityData}
                        (ref-SWPL::URC_LD swpair input-amounts)
                    )
                    (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                        (ref-SWPL::URC_STOA-PID|CLAD 
                            account swpair ld asymmetric-collection gaseous-collection stoa-pid
                        )
                    )
                )
                (require-capability (MTX-SWP|S>ADD-LQ stoa-pid))
                (yield
                    {"pool-state"   : pool-state
                    ,"ld"           : ld
                    ,"clad"         : clad}
                )
                (with-capability (P|MTX-SWP|CALLER)
                    (ref-IGNIS::XE_CollectIgnis patron (URCi_AddLiquidityInitiation))
                )
                (format "MTX LqAdd. computed succesfully and collected {} IGNIS before discounts; 1|3"
                    [LQ|INITIATION-FEE])
            )
        )
        (step-with-rollback
            (resume
                {"pool-state"   := prev-pool-state
                ,"ld"           := ld
                ,"clad"         := clad
                }
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                        (current-pool-state:object{SwapperLiquidityV4.PoolState} (UR_PoolState swpair))
                        (primary:decimal (at "primary-lp" clad))
                        (secondary:decimal (at "secondary-lp" clad))
                        (sum-lp:decimal (+ primary secondary))
                    )
                    (enforce 
                        (= prev-pool-state current-pool-state) 
                        "Execution Step of Adding Liquidity cannot execute on altered pool state!"
                    )
                    (with-capability (P|MTX-SWP|CALLER)
                        (ref-IGNIS::XE_CollectIgnis patron
                            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                [(URCi_AddLiquidityChurnRemainder
                                    (UC_AddLiquidityChurnKey asymmetric-collection gaseous-collection))
                                 (at "perfect-ignis-fee" (at "clad-op" clad))]
                                []
                            )
                        )
                    )
                    (if (and asymmetric-collection gaseous-collection)
                        (with-capability (MTX-SWP|C>ADD-STANDARD-LQ swpair ld)
                            (ref-SWPL::XE_STOA-PID|AddLiquidity 
                                patron account swpair asymmetric-collection gaseous-collection stoa-pid ld clad
                            )
                        )
                        (if gaseous-collection
                            (with-capability (MTX-SWP|C>ADD-ICED-LQ swpair ld)
                                (ref-SWPL::XE_STOA-PID|AddLiquidity 
                                    patron account swpair asymmetric-collection gaseous-collection stoa-pid ld clad
                                )
                            )
                            (with-capability (MTX-SWP|C>ADD-GLACIAL-LQ swpair ld)
                                (ref-SWPL::XE_STOA-PID|AddLiquidity 
                                    patron account swpair asymmetric-collection gaseous-collection stoa-pid ld clad
                                )
                            )
                        )
                    )
                    (yield
                        {"primary-lp-amount"    : primary
                        ,"secondary-lp-amount"  : secondary}
                    )
                    (format "Succesfully Added Liquidity on {} and minted {} LP; 2|3" [swpair sum-lp])
                )
            )
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (with-capability (P|MTX-SWP|CALLER)
                    (ref-IGNIS::XE_CollectIgnis patron 
                        (ref-IGNIS::UDC_ConstructOutputCumulator
                            LQ|INITIATION-FEE SWP|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) []
                        )
                    )
                )
                (format "Inconsistent Pool State detected: Adding Liquidity not allowed; Stepped rolled back; 2|3" [swpair])
            )
        )
        (step
            (resume
                {"primary-lp-amount"    := primary
                ,"secondary-lp-amount"  := secondary
                }
                (with-capability (P|DT)
                    (let
                        (
                            (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                            (ref-TFT:module{TrueFungibleTransferV4} TFT)
                            (ref-VST:module{VestingV5} VST)
                            (ref-SWP:module{SwapperV5} SWP)
                            (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                            (lp-id:string (ref-SWP::UR_TokenLP swpair))
                            (ico1:object{IgnisCollectorV4.OutputCumulator}
                                (if (!= primary 0.0)
                                    (ref-TFT::C_Transfer patron SWP|SC_NAME account lp-id primary true)
                                    EOC
                                )
                            )
                            (ico2:object{IgnisCollectorV4.OutputCumulator}
                                (if (not asymmetric-collection)
                                    (ref-VST::C_Freeze patron SWP|SC_NAME account lp-id secondary)
                                    EOC
                                )
                            )
                        )
                        (ref-SWPL::XE_AutonomousSwapManagement swpair)
                        (with-capability (P|MTX-SWP|CALLER)
                            (ref-IGNIS::XE_CollectIgnis patron 
                                (ref-IGNIS::UDC_ConcatenateOutputCumulators 
                                    [ico1 ico2] 
                                    []
                                ) 
                            )
                        )
                        (if (not asymmetric-collection)
                            (format "Succesfully moved {} Native LP and {} Frozen LP to client; 3|3" [primary secondary])
                            (format "Succesfully moved {} Native LP to client; 2|2" [primary])
                        )
                    )
                )
            )
        )
    )
    (defpact MTX|C_AddFrozenLiquidity
        (patron:string account:string swpair:string frozen-dptf:string input-amount:decimal stoa-pid:decimal)
        (step
            (let
                (
                    (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                    (pool-state:object{SwapperLiquidityV4.PoolState}
                        (UR_PoolState swpair)
                    )
                    (dptf:string (ref-DPTF::UR_Frozen frozen-dptf))
                    (ptp:integer (ref-SWP::URv_PoolTokenPosition swpair dptf))
                    (lq-lst:[decimal] (ref-U|SWP::UC_MakeLiquidityList swpair ptp input-amount))
                    (ld:object{SwapperLiquidityV4.LiquidityData}
                        (ref-SWPL::URC_LD swpair lq-lst)
                    )
                    (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                        (ref-SWPL::URC_STOA-PID|CLAD account swpair ld false false stoa-pid)
                    )
                )
                (require-capability (MTX-SWP|S>ADD-LQ stoa-pid))
                (yield
                    {"pool-state"   : pool-state
                    ,"ld"           : ld
                    ,"clad"         : clad}
                )
                (with-capability (P|MTX-SWP|CALLER)
                    (ref-IGNIS::XE_CollectIgnis patron (URCi_AddLiquidityInitiation))
                )
                (format "MTX Frozen LqAdd. computed succesfully and collected {} IGNIS before discounts; 1|3"
                    [LQ|INITIATION-FEE])
            )
        )
        (step-with-rollback
            (resume
                {"pool-state"   := prev-pool-state
                ,"ld"           := ld
                ,"clad"         := clad
                }
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (current-pool-state:object{SwapperLiquidityV4.PoolState} (UR_PoolState swpair))
                        (secondary:decimal (at "secondary-lp" clad))
                    )
                    (enforce 
                        (= prev-pool-state current-pool-state) 
                        "Execution Step of Adding Liquidity cannot execute on altered pool state!"
                    )
                    (with-capability (MTX-SWP|C>ADD-FROZEN-LQ swpair frozen-dptf ld)
                        (let
                            (
                                (ref-DALOS:module{OuronetDalosV3} DALOS)
                                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                                (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                                (vst-sc:string (ref-DALOS::GOV|VST|SC_NAME))
                                (ico1:object{IgnisCollectorV4.OutputCumulator}
                                    (ref-TFT::C_Transfer patron account vst-sc frozen-dptf input-amount true)
                                )
                                (ico2:object{IgnisCollectorV4.OutputCumulator}
                                    (ref-DPTF::C_Burn patron vst-sc frozen-dptf input-amount)
                                )
                                (ico3:object{IgnisCollectorV4.OutputCumulator}
                                    (at "perfect-ignis-fee" (at "clad-op" clad))
                                )
                            )
                            (with-capability (P|MTX-SWP|CALLER)
                                (ref-IGNIS::XE_CollectIgnis patron 
                                    (ref-IGNIS::UDC_ConcatenateOutputCumulators 
                                        [(URCi_AddLiquidityChurnRemainder "SWP|C_AddFrozenLiquidity")
                                         ico1 ico2 ico3] []
                                    )
                                )
                            )
                            (ref-SWPL::XE_STOA-PID|AddLiquidity patron vst-sc swpair false false stoa-pid ld clad)
                            (yield
                                {"secondary-lp-amount"  : secondary}
                            )
                            (format "Succesfully Added Frozen Liquidity on {} and minted {} LP; Stepped rolled back; 2|3" [swpair secondary])
                        )
                    )
                )
            )
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (with-capability (P|MTX-SWP|CALLER)
                    (ref-IGNIS::XE_CollectIgnis patron 
                        (ref-IGNIS::UDC_ConstructOutputCumulator
                            LQ|INITIATION-FEE SWP|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) []
                        )
                    )
                )
                (format "Inconsistent Pool State detected: Adding Liquidity not allowed; 2|3" [swpair])
            )
        )
        (step
            (resume
                {"secondary-lp-amount"  := secondary}
                (with-capability (P|DT)
                    (let
                        (
                            (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                            (ref-VST:module{VestingV5} VST)
                            (ref-SWP:module{SwapperV5} SWP)
                            (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                            (lp-id:string (ref-SWP::UR_TokenLP swpair))
                            (ico:object{IgnisCollectorV4.OutputCumulator}
                                (ref-VST::C_Freeze patron SWP|SC_NAME account lp-id secondary)
                            )
                        )
                        (ref-SWPL::XE_AutonomousSwapManagement swpair)
                        (with-capability (P|MTX-SWP|CALLER)
                            (ref-IGNIS::XE_CollectIgnis patron ico)
                        )
                        (format "Succesfuly frozen {} LP to Client; 3|3" [secondary])
                    )
                )
            )
        )
    )
    (defpact MTX|C_AddSleepingLiquidity
        (patron:string account:string swpair:string sleeping-dpof:string nonce:integer stoa-pid:decimal)
        (step
            (let
                (
                    (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                    (pool-state:object{SwapperLiquidityV4.PoolState}
                        (UR_PoolState swpair)
                    )
                    (dptf:string (ref-DPOF::UR_Sleeping sleeping-dpof))
                    (ptp:integer (ref-SWP::URv_PoolTokenPosition swpair dptf))
                    (batch-amount:decimal (ref-DPOF::UR_NonceSupply sleeping-dpof nonce))
                    (lq-lst:[decimal] (ref-U|SWP::UC_MakeLiquidityList swpair ptp batch-amount))
                    (ld:object{SwapperLiquidityV4.LiquidityData}
                        (ref-SWPL::URC_LD swpair lq-lst)
                    )
                    (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                        (ref-SWPL::URC_STOA-PID|CLAD account swpair ld true true stoa-pid)
                    )
                )
                (require-capability (MTX-SWP|S>ADD-LQ stoa-pid))
                (yield
                    {"pool-state"   : pool-state
                    ,"ld"           : ld
                    ,"clad"         : clad
                    ,"ba"           : batch-amount}
                )
                (with-capability (P|MTX-SWP|CALLER)
                    (ref-IGNIS::XE_CollectIgnis patron (URCi_AddLiquidityInitiation))
                )
                (format "MTX Sleeping LqAdd. computed succesfully and collected {} IGNIS before discounts; 1|3"
                    [LQ|INITIATION-FEE])
            )
        )
        (step-with-rollback
            (resume
                {"pool-state"   := prev-pool-state
                ,"ld"           := ld
                ,"clad"         := clad
                ,"ba"           := batch-amount
                }
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (current-pool-state:object{SwapperLiquidityV4.PoolState} (UR_PoolState swpair))
                        (primary:decimal (at "primary-lp" clad))
                    )
                    (enforce 
                        (= prev-pool-state current-pool-state) 
                        "Execution Step of Adding Liquidity cannot execute on altered pool state!"
                    )
                    (with-capability (MTX-SWP|C>ADD-SLEEPING-LQ account swpair sleeping-dpof nonce ld)
                        (let
                            (
                                (ref-DALOS:module{OuronetDalosV3} DALOS)
                                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                                (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                                (vst-sc:string (ref-DALOS::GOV|VST|SC_NAME))
                                (ignis-id:string (ref-DALOS::UR_IgnisID))
                                (nonce-md:[object] (ref-DPOF::UR_NonceMetaData sleeping-dpof nonce))
                                (release-date:time (at "release-date" (at 0 nonce-md)))
                                (present-time:time (at "block-time" (chain-data)))
                                (dt:integer (floor (diff-time release-date present-time)))
                                (ico1:object{IgnisCollectorV4.OutputCumulator}
                                    (ref-DPOF::C_Transfer patron account vst-sc sleeping-dpof [nonce] true)
                                )
                                (ico2:object{IgnisCollectorV4.OutputCumulator}
                                    (ref-DPOF::C_Burn patron vst-sc sleeping-dpof nonce batch-amount)
                                )
                                (ico3:object{IgnisCollectorV4.OutputCumulator}
                                    (at "perfect-ignis-fee" (at "clad-op" clad))
                                )
                                (ico4:object{IgnisCollectorV4.OutputCumulator}
                                    (ref-TFT::C_Transfer patron account vst-sc ignis-id (at "total-ignis-tax-needed" clad) true)
                                )
                            )
                            (with-capability (P|MTX-SWP|CALLER)
                                (ref-IGNIS::XE_CollectIgnis patron 
                                    (ref-IGNIS::UDC_ConcatenateOutputCumulators 
                                        [(URCi_AddLiquidityChurnRemainder "SWP|C_AddSleepingLiquidity")
                                         ico1 ico2 ico3 ico4] []
                                    )
                                )
                            )
                            (ref-SWPL::XE_STOA-PID|AddLiquidity patron vst-sc swpair true true stoa-pid ld clad)
                            (yield
                                {"primary-lp-amount"    : primary
                                ,"time-diff"            : dt}
                            )
                            (format "Succesfully Added Sleeping Liquidity on {} and minted {} LP; 2|3" [swpair primary])
                        )
                    )
                )
            )
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (with-capability (P|MTX-SWP|CALLER)
                    (ref-IGNIS::XE_CollectIgnis patron 
                        (ref-IGNIS::UDC_ConstructOutputCumulator
                            LQ|INITIATION-FEE SWP|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) []
                        )
                    )
                )
                (format "Inconsistent Pool State detected: Adding Liquidity not allowed; Stepped rolled back; 2|3" [swpair])
            )
        )
        (step
            (resume
                {"primary-lp-amount"    := primary
                ,"time-diff"            := dt}
                (with-capability (P|DT)
                    (let
                        (
                            (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                            (ref-VST:module{VestingV5} VST)
                            (ref-SWP:module{SwapperV5} SWP)
                            (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                            (lp-id:string (ref-SWP::UR_TokenLP swpair))
                            (ico:object{IgnisCollectorV4.OutputCumulator}
                                (ref-VST::C_Sleep patron SWP|SC_NAME account lp-id primary dt)
                            )
                        )
                        (ref-SWPL::XE_AutonomousSwapManagement swpair)
                        (with-capability (P|MTX-SWP|CALLER)
                            (ref-IGNIS::XE_CollectIgnis patron ico)
                        )
                        (format "Succesfuly put to sleep {} LP to Client; 3|3" [primary])
                    )
                )
            )
        )
    )
    (defpact MTX|C_Issue
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] amp:decimal p:bool)
        (step
            (let
                (
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                )
                (require-capability (SECURE))
                (if p
                    (with-capability (GOV|MTX-SWP_ADMIN) true)
                    true
                )
                (ref-SWPI::UEV_Issue account pool-tokens fee-lp weights amp p)
            )
        )
        (step-with-rollback
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-SWPI:module{SwapperIssueV5} SWPI)
                    (sum-ignis:decimal (ref-SWPI::URC_IssuePoolIgnis))
                    (stoa-costs:decimal 
                        (+ 
                            (ref-DALOS::UR_UsagePrice "dptf")
                            (ref-DALOS::UR_UsagePrice "swp")
                        )
                    )
                )
                (with-capability (P|MTX-SWP|CALLER)
                    (ref-IGNIS::XE_CollectIgnis patron (ref-SWPI::URCi_IssuePool account pool-tokens))
                    (ref-IGNIS::XE_CollectStoa patron stoa-costs)
                )
                (let
                    (
                        (ref-ORBR:module{OuroborosV4} OUROBOROS)
                        (auto-fuel:bool (ref-DALOS::UR_AutoFuel))
                    )
                    (if auto-fuel
                        (do
                            (with-capability (P|DT)
                                (ref-ORBR::C_Fuel patron)
                            )
                            (format "{} IGNIS and {} STOA collected (raising SSTOA Index) succesfully; 2|3" [sum-ignis stoa-costs])
                        )
                        (format "{} IGNIS collected, with {} STOA collected (in reserves) succesfully; 2|3" [sum-ignis stoa-costs])
                    )
                )
            )
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (with-capability (P|MTX-SWP|CALLER)
                    (ref-IGNIS::XE_CollectIgnis patron 
                        (ref-IGNIS::UDC_ConstructOutputCumulator
                            100.0 SWP|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) []
                        )
                    )
                )
                (format "Insufficient IGNIS and STOA for Collection; Stepped rolled back{} 2|3" [";"])
            )
        )
        (step
            (with-capability (MTX-SWP|C>ISSUE p)
                (let
                    (
                        (ref-SWPI:module{SwapperIssueV5} SWPI)
                        (write-result:list (ref-SWPI::XE_IssueWrite patron account pool-tokens fee-lp weights amp p))
                        (swpair:string (at 0 write-result))
                        (token-lp:string (at 1 write-result))
                    )
                    (format "Swpair with ID {} and LP Token {} ID created succesfully" [swpair token-lp])
                )
            )
        )
    )
)

;; --- tables for 20_MTX-SWP.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_01/2_Core/21_CODEX.pact ===================
(interface CodexV5
    @doc "CodexV2 is the interface for the CODEX module — the on-chain Codex Identity \
        \ registry, Arweave upload audit log, and StoicTag name registry. It declares UC \
        \ validators (Apollo composite id, Arweave tx-id, StoicTag name/fee), UR field \
        \ accessors and DataOrNull readers over the CODEX tables, URCi cost single-sources \
        \ for StoicTag register/release, plus A_/C_ entrypoints to \
        \ register identities, rotate codex guards, record Arweave uploads, and \
        \ register/release StoicTags. Client entrypoints are wired through Talos TS01-C4."
    (defun GOV|CodexKey ())
    (defun UC_ValidateArweaveTxId:bool (tx-id:string))
    (defun UC_StoicTagStoaFee:decimal (tag-name:string))
    (defun UC_ValidateStoicTagName:bool (tag-name:string))
    (defun UC_CodexIdStandard:string (codex-id:string))
    (defun UC_CodexIdSmart:string (codex-id:string))
    (defun UC_ValidateCompositeCodexId:bool (codex-id:string))
    (defun UC_ArweaveTrackerKey:string (codex-id:string arweave-tx-id:string))
    (defun URCi_RegisterStoicTag:decimal (tag-name:string))
    (defun URCi_ReleaseStoicTag:decimal (tag-name:string))
    (defun URCi_RotateCodexGuard:object{IgnisCollectorV4.OutputCumulator} (patron:string))
    (defun URCi_RecordArweaveUpload:object{IgnisCollectorV4.OutputCumulator} (patron:string))
    (defun UR_CIX|CodexIdStandard:string (codex-id:string))
    (defun UR_CIX|CodexIdSmart:string (codex-id:string))
    (defun UR_CIX|PublicStandard:string (codex-id:string))
    (defun UR_CIX|PublicSmart:string (codex-id:string))
    (defun UR_CIX|CodexGuard:guard (codex-id:string))
    (defun UR_CIX|RegisteredAt:time (codex-id:string))
    (defun UR_CIX|RegisteredBy:string (codex-id:string))
    (defun UR_CIX|CodexId:string (codex-id:string))
    (defun UR_CIX|DataOrNull:object (codex-id:string))
    (defun UR_AWT|UploadTime:time (codex-id:string arweave-tx-id:string))
    (defun UR_AWT|UploadedBytes:integer (codex-id:string arweave-tx-id:string))
    (defun UR_AWT|CodexId:string (codex-id:string arweave-tx-id:string))
    (defun UR_AWT|ArweaveTxId:string (codex-id:string arweave-tx-id:string))
    (defun UR_AWT|ListByCodex:[object] (codex-id:string))
    (defun UR_STG|AccountAddress:string (tag-name:string))
    (defun UR_STG|RegisteredAt:time (tag-name:string))
    (defun UR_STG|IzActive:bool (tag-name:string))
    (defun UR_STG|TagName:string (tag-name:string))
    (defun UR_STG|DataOrNull:object (tag-name:string))
    (defun UR_STBA|TagName:string (account-address:string))
    (defun UR_STBA|AccountAddress:string (account-address:string))
    (defun UR_STBA|IzActive:bool (account-address:string))
    (defun UR_STBA|DataOrNull:object (account-address:string))
    (defun URC_AWT|LatestUpload:object (codex-id:string))
    (defun UEV_ExecutorIsTagAccount (executor:string tag-name:string))
    (defun A_RegisterCodexIdentity:string
        ( patron:string
          executor:string
          codex-id:string
          public-standard:string
          public-smart:string
          codex-guard:guard
          registered-by:string ))
    (defun C_RotateCodexGuard (patron:string executor:string codex-id:string new-codex-guard:guard))
    (defun C_RecordArweaveUpload (patron:string executor:string codex-id:string arweave-tx-id:string uploaded-bytes:integer))
    (defun C_RegisterStoicTag (patron:string executor:string tag-name:string))
    (defun C_ReleaseStoicTag (patron:string executor:string tag-name:string))
    (defun UC_IsBase64urlChar:bool (c:string))
    (defun UDC_AWT|EmptyLatest:object (codex-id:string))
    (defun UDC_CIX|GuardUpdate:object (new-codex-guard:guard))
    (defun UDC_CIX|Unregistered:object ())
    (defun UDC_STBA|IzActiveUpdate:object (iz-active:bool))
    (defun UDC_STBA|Unregistered:object ())
    (defun UDC_STG|IzActiveUpdate:object (iz-active:bool))
    (defun UDC_STG|Unregistered:object ())
)
(module CODEX GOV
    @doc "On-chain Codex Identity registry, Arweave upload audit log, and StoicTag \
         \ name registry. Apollo cosign is off-chain only; chain enforces Stoa guards."
    (implements CodexV5)
    (implements OuronetPolicyV2)
    (defconst GOV|MD_CODEX                              (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|CODEX_ADMIN)))
    (defcap GOV|CODEX_ADMIN ()                          (enforce-guard GOV|MD_CODEX))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|CodexKey ()                              (+ (CT_Namespace) ".codex-keyset"))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|CODEX|CALLER ()
        true
    )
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
        (with-capability (GOV|CODEX_ADMIN)
            (write P|T policy-name {"policy" : policy-guard})
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|CODEX_ADMIN)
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|CODEX_ADMIN)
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
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
        (with-capability (GOV|CODEX_ADMIN)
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
                (mg:guard (create-capability-guard (P|CODEX|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst CODEX|EPOCH:time                          (time "1970-01-01T00:00:00Z"))
    (defconst CODEX|APOLLO-HALF-LEN:integer             162)
    (defconst CODEX|COMPOSITE-SEP:string                ":")
    (defconst CODEX|APOLLO-COMPOSITE-LEN:integer
        (fold (+) 0 [CODEX|APOLLO-HALF-LEN 1 CODEX|APOLLO-HALF-LEN])
    )
    (defschema CODEX|S|Identity
        @doc "One Mnemosyne-registered codex identity. Immutable except codex-guard."
        codex-id-standard:string            
        codex-id-smart:string               
        public-standard:string              
        public-smart:string                 
        codex-guard:guard                   
        registered-at:time                  
        registered-by:string                
        codex-id:string                     
    )
    (defschema CODEX|S|ArweaveTracker
        @doc "Append-only Arweave backup row for one codex."
        upload-time:time                    
        uploaded-bytes:integer              
        codex-id:string                     
        arweave-tx-id:string                
    )
    (defschema CODEX|S|StoicTag
        @doc "Human-readable name → Ouronet account (codex-agnostic). Release sets iz-active false."
        account-address:string              
        registered-at:time                  
        iz-active:bool                      
        tag-name:string                     
    )
    (defschema CODEX|S|StoicTagByAccount
        @doc "Reverse index: one active StoicTag per account when iz-active is true."
        tag-name:string                     
        iz-active:bool                      
        account-address:string              
    )
    (deftable CODEX|T|Identities:{CODEX|S|Identity})                    
    (deftable CODEX|T|ArweaveTracker:{CODEX|S|ArweaveTracker})          
    (deftable CODEX|T|StoicTags:{CODEX|S|StoicTag})                     
    (deftable CODEX|T|StoicTagsByAccount:{CODEX|S|StoicTagByAccount})   
    (defcap SECURE ()
        true
    )
    (defcap CODEX|ADMIN ()                              (enforce-guard (keyset-ref-guard (GOV|CodexKey))))
    (defcap CODEX|OWNER (codex-id:string)
        (let 
            (
                (codex-guard:guard (UR_CIX|CodexGuard codex-id))
            )
            (enforce-guard codex-guard)
        )
    )
    (defcap CODEX|A>REGISTER-IDENTITY
        ( codex-id:string
          public-standard:string
          public-smart:string
          codex-guard:guard
          registered-by:string )
        @doc "Mnemosyne operator registers a new codex identity. Derives Apollo halves from composite codex-id."
        @event
        (compose-capability (CODEX|ADMIN))
        (enforce
            (= (length codex-id) CODEX|APOLLO-COMPOSITE-LEN)
            "Invalid codex identity: composite Apollo codex-id must be 325 characters"
        )
        (let
            (
                (ref-U|DALOS:module{UtilityDalosGlyphsV3} U|DALOS)
                (codex-len:integer (length codex-id))
                (codex-id-standard:string (UC_CodexIdStandard codex-id))
                (codex-id-smart:string (UC_CodexIdSmart codex-id))
                (iz-composite-len:bool (= codex-len CODEX|APOLLO-COMPOSITE-LEN))
                (iz-separator:bool
                    (= CODEX|COMPOSITE-SEP (take 1 (drop CODEX|APOLLO-HALF-LEN codex-id)))
                )
                (iz-standard-valid:bool
                    (ref-U|DALOS::GLYPH|UEV_ApolloAccountCheck codex-id-standard false)
                )
                (iz-smart-valid:bool
                    (ref-U|DALOS::GLYPH|UEV_ApolloAccountCheck codex-id-smart true)
                )
                (iz-reconcat:bool
                    (= codex-id (format "{}{}{}" [codex-id-standard CODEX|COMPOSITE-SEP codex-id-smart]))
                )
                (iz-nonempty-pub-std:bool (!= public-standard ""))
                (iz-nonempty-pub-smt:bool (!= public-smart ""))
            )
            (enforce
                (fold (and) true
                    [
                        iz-composite-len
                        iz-separator
                        iz-standard-valid
                        iz-smart-valid
                        iz-reconcat
                        iz-nonempty-pub-std
                        iz-nonempty-pub-smt
                    ]
                )
                "Invalid codex identity: composite Apollo codex-id or pubkey material"
            )
            (compose-capability (SECURE))
        )
    )
    (defcap CODEX|C>ROTATE-GUARD (codex-id:string new-codex-guard:guard)
        @doc "Rotate codex-guard: current owner + new guard must sign. Composes SECURE for XI."
        @event
        (compose-capability (CODEX|OWNER codex-id))
        (enforce-guard new-codex-guard)
        (compose-capability (SECURE))
    )
    (defcap CODEX|C>RECORD-ARWEAVE (codex-id:string arweave-tx-id:string uploaded-bytes:integer)
        @doc "Append Arweave tracker row for registered codex. Composes OWNER + SECURE for XI."
        @event
        (let
            (
                (iz-valid-tx-id:bool (UC_ValidateArweaveTxId arweave-tx-id))
                (iz-positive-bytes:bool (> uploaded-bytes 0))
            )
            (compose-capability (CODEX|OWNER codex-id))
            (enforce
                (and iz-valid-tx-id iz-positive-bytes)
                "Invalid arweave upload: bad tx-id format or non-positive uploaded-bytes"
            )
            (compose-capability (SECURE))
        )
    )
    (defcap CODEX|C>REGISTER-STOICTAG (tag-name:string account-address:string)
        @doc "Register or re-activate StoicTag. Fails if name or account slot is already active. Composes SECURE for XI."
        @event
        (let
            (
                (ref-U|DALOS:module{UtilityDalosGlyphsV3} U|DALOS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (tag-row-found:bool (not (= (try false (UR_STG|Data tag-name)) false)))
                (tag-iz-active:bool
                    (if tag-row-found
                        (UR_STG|IzActive tag-name)
                        false
                    )
                )
                (acct-row-found:bool (not (= (try false (UR_STBA|Data account-address)) false)))
                (acct-iz-active:bool
                    (if acct-row-found
                        (UR_STBA|IzActive account-address)
                        false
                    )
                )
            )
            (ref-U|DALOS::UEV_StoicTagName tag-name)
            (ref-DALOS::UEV_EnforceAccountExists account-address)
            (enforce (not tag-iz-active) "StoicTag name is already active")
            (enforce (not acct-iz-active) "Account already has an active StoicTag")
            (compose-capability (CODEX|STOICTAG-DALOS-OWNER account-address))
            (compose-capability (SECURE))
        )
    )
    (defcap CODEX|C>RELEASE-STOICTAG (executor:string tag-name:string)
        @doc "Release (deactivate) StoicTag: must exist and be active. Composes SECURE for XI."
        @event
        (let
            (
                (tag-row-found:bool (not (= (try false (UR_STG|Data tag-name)) false)))
                (tag-iz-active:bool
                    (if tag-row-found
                        (UR_STG|IzActive tag-name)
                        false
                    )
                )
                (account-address:string
                    (if tag-row-found
                        (UR_STG|AccountAddress tag-name)
                        ""
                    )
                )
            )
            (enforce tag-row-found "StoicTag not found")
            (enforce tag-iz-active "StoicTag is not active")
            (UEV_ExecutorIsTagAccount executor tag-name)
            (compose-capability (CODEX|STOICTAG-DALOS-OWNER account-address))
            (compose-capability (SECURE))
        )
    )
    (defcap CODEX|STOICTAG-DALOS-OWNER (account-address:string)
        @doc "Caller controls the Ouronet (DALOS) account — Standard or Smart, not Stoa coin.details."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership account-address)
        )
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
    (defun UDC_CIX|Identity:object{CODEX|S|Identity}
        ( codex-id-standard:string
          codex-id-smart:string
          public-standard:string
          public-smart:string
          codex-guard:guard
          registered-at:time
          registered-by:string
          codex-id:string )
        @doc "Constructor for object{CODEX|S|Identity}."
        { "codex-id-standard": codex-id-standard
        , "codex-id-smart":    codex-id-smart
        , "public-standard":   public-standard
        , "public-smart":      public-smart
        , "codex-guard":       codex-guard
        , "registered-at":     registered-at
        , "registered-by":     registered-by
        , "codex-id":          codex-id
        }
    )
    (defun UDC_CIX|GuardUpdate:object (new-codex-guard:guard)
        @doc "Partial update object for codex-guard rotation."
        { "codex-guard": new-codex-guard }
    )
    (defun UDC_CIX|Unregistered:object ()
        @doc "Sentinel for UR_CIX|DataOrNull when codex-id is absent."
        { "codex-id":           ""
        , "codex-id-standard":  ""
        , "codex-id-smart":     ""
        , "public-standard":    ""
        , "public-smart":       ""
        , "registered-at":      CODEX|EPOCH
        , "registered-by":      ""
        , "is-registered":      false
        }
    )
    (defun UDC_CIX|WithRegisteredFlag:object (row:object{CODEX|S|Identity})
        (+ row { "is-registered": true })
    )
    (defun UDC_AWT|Tracker:object{CODEX|S|ArweaveTracker}
        ( codex-id:string
          arweave-tx-id:string
          upload-time:time
          uploaded-bytes:integer )
        { "codex-id":       codex-id
        , "arweave-tx-id":  arweave-tx-id
        , "upload-time":    upload-time
        , "uploaded-bytes": uploaded-bytes
        }
    )
    (defun UDC_AWT|EmptyLatest:object (codex-id:string)
        (UDC_AWT|Tracker codex-id "" CODEX|EPOCH 0)
    )
    (defun UDC_STG|StoicTag:object{CODEX|S|StoicTag}
        ( account-address:string registered-at:time iz-active:bool tag-name:string )
        { "account-address": account-address
        , "registered-at":   registered-at
        , "iz-active":         iz-active
        , "tag-name":        tag-name
        }
    )
    (defun UDC_STG|IzActiveUpdate:object (iz-active:bool)
        { "iz-active": iz-active }
    )
    (defun UDC_STG|Unregistered:object ()
        { "tag-name":        ""
        , "account-address": ""
        , "registered-at":   CODEX|EPOCH
        , "iz-active":         false
        , "is-registered":   false
        }
    )
    (defun UDC_STG|WithRegisteredFlag:object (row:object{CODEX|S|StoicTag})
        (+ row { "is-registered": true })
    )
    (defun UDC_STBA|StoicTagByAccount:object{CODEX|S|StoicTagByAccount}
        ( tag-name:string iz-active:bool account-address:string )
        { "tag-name":        tag-name
        , "iz-active":         iz-active
        , "account-address": account-address
        }
    )
    (defun UDC_STBA|IzActiveUpdate:object (iz-active:bool)
        { "iz-active": iz-active }
    )
    (defun UDC_STBA|Unregistered:object ()
        { "account-address": ""
        , "tag-name":        ""
        , "iz-active":         false
        , "has-stoictag":    false
        }
    )
    (defun UDC_STBA|WithHasStoicTagFlag:object (row:object{CODEX|S|StoicTagByAccount})
        (+ row { "has-stoictag": true })
    )
    (defun UC_IsBase64urlChar:bool (c:string)
        (or (and (>= c "A") (<= c "Z"))
            (or (and (>= c "a") (<= c "z"))
                (or (and (>= c "0") (<= c "9"))
                    (contains c ["_" "-"])
                )
            )
        )
    )
    (defun UC_ValidateArweaveTxId:bool (tx-id:string)
        @doc "True when tx-id is 43-char Arweave base64url (length + charset)."
        (and (= (length tx-id) 43)
            (fold
                (lambda (ok:bool c:string) (and ok (UC_IsBase64urlChar c)))
                true
                (str-to-list tx-id)
            )
        )
    )
    (defun UC_StoicTagStoaFee:decimal (tag-name:string)
        @doc "Native STOA due for registering <tag-name>: exactly 1 STOA per glyph (= string \
            \ length). E.g. bytales -> 7.0 STOA. DELIBERATE EXCEPTION to the dollar rule (owner \
            \ 2026-09-07): this toll is FIXED IN STOA UNITS, not denominated in dollars and \
            \ converted, so a glyph always costs one STOA whatever the oracle says. It is also \
            \ non-discountable. Do NOT change it to derive from IG|DETER."
        (dec (length tag-name))
    )
    (defun UC_ValidateStoicTagName:bool (tag-name:string)
        @doc "True when tag-name is 3–256 glyphs from DALOS|CHARSET (U|DALOS)."
        (let 
            (
                (ref-U|DALOS:module{UtilityDalosGlyphsV3} U|DALOS)
            )
            (ref-U|DALOS::UC_IzStoicTagName tag-name)
        )
    )
    (defun UC_CodexIdStandard:string (codex-id:string)
        @doc "Standard Apollo half of composite codex-id (first 162 chars)."
        (take CODEX|APOLLO-HALF-LEN codex-id)
    )
    (defun UC_CodexIdSmart:string (codex-id:string)
        @doc "Smart Apollo half of composite codex-id (chars after separator ':')."
        (drop (+ CODEX|APOLLO-HALF-LEN 1) codex-id)
    )
    (defun UC_ValidateCompositeCodexId:bool (codex-id:string)
        @doc "True when codex-id is 325 chars: valid ₱. standard + ':' + valid Π. smart Apollo strings."
        (let
            (
                (ref-U|DALOS:module{UtilityDalosGlyphsV3} U|DALOS)
                (standard:string (UC_CodexIdStandard codex-id))
                (smart:string (UC_CodexIdSmart codex-id))
            )
            (fold (and) true
                [
                    (= (length codex-id) CODEX|APOLLO-COMPOSITE-LEN)
                    (= CODEX|COMPOSITE-SEP (take 1 (drop CODEX|APOLLO-HALF-LEN codex-id)))
                    (ref-U|DALOS::GLYPH|UEV_ApolloAccountCheck standard false)
                    (ref-U|DALOS::GLYPH|UEV_ApolloAccountCheck smart true)
                    (= codex-id (format "{}{}{}" [standard CODEX|COMPOSITE-SEP smart]))
                ]
            )
        )
    )
    (defun UC_ArweaveTrackerKey:string (codex-id:string arweave-tx-id:string)
        @doc "Composite table key for CODEX|T|ArweaveTracker."
        (format "{}|{}" [codex-id arweave-tx-id])
    )
    (defun URCi_RegisterStoicTag:decimal (tag-name:string)
        @doc "Cost single-source for CODEX|C_RegisterStoicTag — RAW native STOA toll \
            \ (1/glyph). Elite discount is applied at collect against the tagged account, \
            \ so this returns the pre-discount amount. Consumed by TS01-C4 exec + INFO."
        (UC_StoicTagStoaFee tag-name)
    )
    (defun URCi_RotateCodexGuard:object{IgnisCollectorV4.OutputCumulator} (patron:string)
        @doc "Cost single-source for CODEX|C_RotateCodexGuard — deter(usage) + components, on the \
            \ patron (the codex row carries no konto of its own). USAGE tier (deterrence 1x, owner \
            \ 2026-09-07): CODEX ops pay what they structurally cost and carry no deterrent premium. \
            \ Consumed by the TS01-C4 exec path + INFO, so the two cannot drift."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "CODEX|C_RotateCodexGuard" "usage")
                patron (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_RecordArweaveUpload:object{IgnisCollectorV4.OutputCumulator} (patron:string)
        @doc "Cost single-source for CODEX|C_RecordArweaveUpload — deter(usage) + components, on \
            \ the patron. USAGE tier: recording an upload is routine activity, not a config \
            \ change. Consumed by the TS01-C4 exec path + INFO."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "CODEX|C_RecordArweaveUpload" "usage")
                patron (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ReleaseStoicTag:decimal (tag-name:string)
        @doc "Cost single-source for CODEX|C_ReleaseStoicTag — flat IGNIS toll (1/glyph), \
            \ collected via IGNIS::XE_CollectIgnis in TS01-C4. Consumed by exec + INFO."
        (UC_StoicTagStoaFee tag-name)
    )
    (defun UR_CIX|Data:object{CODEX|S|Identity} (codex-id:string)
        @doc "Full codex identity row."
        (read CODEX|T|Identities codex-id)
    )
    (defun UR_CIX|CodexIdStandard:string (codex-id:string)
        (at "codex-id-standard" (read CODEX|T|Identities codex-id ["codex-id-standard"]))
    )
    (defun UR_CIX|CodexIdSmart:string (codex-id:string)
        (at "codex-id-smart" (read CODEX|T|Identities codex-id ["codex-id-smart"]))
    )
    (defun UR_CIX|PublicStandard:string (codex-id:string)
        (at "public-standard" (read CODEX|T|Identities codex-id ["public-standard"]))
    )
    (defun UR_CIX|PublicSmart:string (codex-id:string)
        (at "public-smart" (read CODEX|T|Identities codex-id ["public-smart"]))
    )
    (defun UR_CIX|CodexGuard:guard (codex-id:string)
        (at "codex-guard" (read CODEX|T|Identities codex-id ["codex-guard"]))
    )
    (defun UR_CIX|RegisteredAt:time (codex-id:string)
        (at "registered-at" (read CODEX|T|Identities codex-id ["registered-at"]))
    )
    (defun UR_CIX|RegisteredBy:string (codex-id:string)
        (at "registered-by" (read CODEX|T|Identities codex-id ["registered-by"]))
    )
    (defun UR_CIX|CodexId:string (codex-id:string)
        (at "codex-id" (UR_CIX|Data codex-id))
    )
    (defun UR_CIX|DataOrNull:object (codex-id:string)
        @doc "Like UR_CIX|Data but returns is-registered:false when absent."
        (if (= (try false (UR_CIX|Data codex-id)) false)
            (UDC_CIX|Unregistered)
            (UDC_CIX|WithRegisteredFlag (UR_CIX|Data codex-id))
        )
    )
    (defun UR_AWT|Data:object{CODEX|S|ArweaveTracker} (codex-id:string arweave-tx-id:string)
        @doc "One Arweave tracker row."
        (read CODEX|T|ArweaveTracker (UC_ArweaveTrackerKey codex-id arweave-tx-id))
    )
    (defun UR_AWT|UploadTime:time (codex-id:string arweave-tx-id:string)
        (at "upload-time"
            (read CODEX|T|ArweaveTracker (UC_ArweaveTrackerKey codex-id arweave-tx-id) ["upload-time"])
        )
    )
    (defun UR_AWT|UploadedBytes:integer (codex-id:string arweave-tx-id:string)
        (at "uploaded-bytes"
            (read CODEX|T|ArweaveTracker (UC_ArweaveTrackerKey codex-id arweave-tx-id) ["uploaded-bytes"])
        )
    )
    (defun UR_AWT|CodexId:string (codex-id:string arweave-tx-id:string)
        (at "codex-id" (UR_AWT|Data codex-id arweave-tx-id))
    )
    (defun UR_AWT|ArweaveTxId:string (codex-id:string arweave-tx-id:string)
        (at "arweave-tx-id" (UR_AWT|Data codex-id arweave-tx-id))
    )
    (defun UR_AWT|ListByCodex:[object] (codex-id:string)
        @doc "All tracker rows for codex-id (select scan)."
        (select CODEX|T|ArweaveTracker
            ["codex-id" "arweave-tx-id" "upload-time" "uploaded-bytes"]
            (where "codex-id" (= codex-id))
        )
    )
    (defun UR_STG|Data:object{CODEX|S|StoicTag} (tag-name:string)
        (read CODEX|T|StoicTags tag-name)
    )
    (defun UR_STG|AccountAddress:string (tag-name:string)
        (at "account-address" (read CODEX|T|StoicTags tag-name ["account-address"]))
    )
    (defun UR_STG|RegisteredAt:time (tag-name:string)
        (at "registered-at" (read CODEX|T|StoicTags tag-name ["registered-at"]))
    )
    (defun UR_STG|IzActive:bool (tag-name:string)
        (at "iz-active" (read CODEX|T|StoicTags tag-name ["iz-active"]))
    )
    (defun UR_STG|TagName:string (tag-name:string)
        (at "tag-name" (UR_STG|Data tag-name))
    )
    (defun UR_STG|DataOrNull:object (tag-name:string)
        (if (= (try false (UR_STG|Data tag-name)) false)
            (UDC_STG|Unregistered)
            (if (UR_STG|IzActive tag-name)
                (UDC_STG|WithRegisteredFlag (UR_STG|Data tag-name))
                (UDC_STG|Unregistered)
            )
        )
    )
    (defun UR_STBA|Data:object{CODEX|S|StoicTagByAccount} (account-address:string)
        (read CODEX|T|StoicTagsByAccount account-address)
    )
    (defun UR_STBA|TagName:string (account-address:string)
        (at "tag-name" (read CODEX|T|StoicTagsByAccount account-address ["tag-name"]))
    )
    (defun UR_STBA|AccountAddress:string (account-address:string)
        (at "account-address" (UR_STBA|Data account-address))
    )
    (defun UR_STBA|IzActive:bool (account-address:string)
        (at "iz-active" (read CODEX|T|StoicTagsByAccount account-address ["iz-active"]))
    )
    (defun UR_STBA|DataOrNull:object (account-address:string)
        (if (= (try false (UR_STBA|Data account-address)) false)
            (UDC_STBA|Unregistered)
            (if (UR_STBA|IzActive account-address)
                (UDC_STBA|WithHasStoicTagFlag (UR_STBA|Data account-address))
                (UDC_STBA|Unregistered)
            )
        )
    )
    (defun URC_AWT|LatestUpload:object (codex-id:string)
        @doc "Newest arweave-tracker row for codex-id, or empty object if none."
        (let 
            (
                (rows:[object] (UR_AWT|ListByCodex codex-id))
            )
            (if (= (length rows) 0)
                (UDC_AWT|EmptyLatest codex-id)
                (fold
                    (lambda (best:object row:object)
                        (if (> (at "upload-time" row) (at "upload-time" best))
                            row
                            best
                        )
                    )
                    (at 0 rows)
                    (drop 1 rows)
                )
            )
        )
    )
    (defun INFO_CODEX|RegisterStoicTag:object{OuronetInfoV4.ClientInfo}
        (patron:string tag-name:string account-address:string)
        @doc "ClientInfo preview for TS01-C4 CODEX|C_RegisterStoicTag — STOA from patron; Elite discount on account-address."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (stoa-fee:decimal (URCi_RegisterStoicTag tag-name))
                (glyph-count:integer (length tag-name))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account-address))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Register StoicTag §{} to Ouronet account {}." [tag-name sa])
                    (format "Native STOA fee: {} (1 per glyph, {} glyphs; Elite discount on tagged account)." [stoa-fee glyph-count])
                ]
                [(format "StoicTag §{} registered to account {}." [tag-name (ref-I|OURONET::OI|UC_ShortAccount account-address)])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_StoaCosts account-address stoa-fee)
                []
            )
        )
    )
    (defun INFO_CODEX|RotateCodexGuard:object{OuronetInfoV4.ClientInfo}
        (patron:string codex-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Rotate the Codex Guard of Codex {}." [codex-id])]
                [(format "Codex Guard of Codex {} rotated." [codex-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_RotateCodexGuard patron)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_CODEX|RecordArweaveUpload:object{OuronetInfoV4.ClientInfo}
        (patron:string codex-id:string arweave-tx-id:string uploaded-bytes:integer)
        @doc "ClientInfo preview for TS01-C4 CODEX|C_RecordArweaveUpload — deter(usage) + \
            \ components via URCi_RecordArweaveUpload, so preview and execution cannot drift. \
            \ Records the Arweave transaction id and the uploaded byte count."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Record Arweave upload {} ({} bytes) for Codex {}."
                    [arweave-tx-id uploaded-bytes codex-id])]
                [(format "Arweave upload {} recorded for Codex {}." [arweave-tx-id codex-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_RecordArweaveUpload patron)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_CODEX|ReleaseStoicTag:object{OuronetInfoV4.ClientInfo}
        (patron:string tag-name:string)
        @doc "ClientInfo preview for TS01-C4 CODEX|C_ReleaseStoicTag (IGNIS = UC_StoicTagStoaFee per glyph)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (tag-fee:decimal (URCi_ReleaseStoicTag tag-name))
                (glyph-count:integer (length tag-name))
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Release StoicTag §{}." [tag-name])
                    (format "IGNIS fee: {} (1 per glyph, {} glyphs)." [tag-fee glyph-count])
                ]
                [(format "StoicTag §{} released." [tag-name])]
                (if is-ignis-zero
                    (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                    (ref-I|OURONET::OI|UDC_IgnisCosts patron tag-fee)
                )
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun UEV_ExecutorIsTagAccount (executor:string tag-name:string)
        @doc "BINDS <executor> to the account that holds StoicTag <tag-name>. \
            \ \
            \ Ownership is proven INDIRECTLY: CODEX|C>RELEASE-STOICTAG composes \
            \ CODEX|STOICTAG-DALOS-OWNER on (UR_STG|AccountAddress tag-name), which is \
            \ CAP_EnforceAccountOwnership. This supplies the other half -- that the account the \
            \ caller NAMED is that same holder. Without it the executor would be a name the \
            \ function never reads, which is worse than absent because it reads as verified. \
            \ \
            \ Reads the row through UR_STG|AccountAddress rather than re-deriving it, so the \
            \ binder and the capability cannot disagree about which account the tag belongs to. \
            \ (patron/executor canon 2.2, indirect route named.)"
        (enforce (= executor (UR_STG|AccountAddress tag-name))
            "Executor is not the StoicTag account")
    )
    (defun XI_InsertIdentity:string
        ( codex-id:string
          public-standard:string
          public-smart:string
          codex-guard:guard
          registered-by:string )
        @doc "Under SECURE (from CODEX|A>REGISTER-IDENTITY): insert identity row. Write only."
        (require-capability (SECURE))
        (insert CODEX|T|Identities codex-id
            (UDC_CIX|Identity
                (UC_CodexIdStandard codex-id)
                (UC_CodexIdSmart codex-id)
                public-standard public-smart
                codex-guard (at "block-time" (chain-data)) registered-by codex-id
            )
        )
    )
    (defun XI_UpdateCodexGuard:string (codex-id:string new-codex-guard:guard)
        @doc "Under SECURE (from CODEX|C>ROTATE-GUARD): update codex-guard only. Write only."
        (require-capability (SECURE))
        (update CODEX|T|Identities codex-id (UDC_CIX|GuardUpdate new-codex-guard))
    )
    (defun XI_InsertArweaveTracker:string (codex-id:string arweave-tx-id:string uploaded-bytes:integer)
        @doc "Under SECURE (from CODEX|C>RECORD-ARWEAVE): append tracker row. Write only."
        (require-capability (SECURE))
        (insert CODEX|T|ArweaveTracker (UC_ArweaveTrackerKey codex-id arweave-tx-id)
            (UDC_AWT|Tracker
                codex-id arweave-tx-id (at "block-time" (chain-data)) uploaded-bytes
            )
        )
    )
    (defun XI_UpsertStoicTag:string (tag-name:string account-address:string)
        @doc "Under SECURE (from CODEX|C>REGISTER-STOICTAG): insert new or re-activate released rows. Write only."
        (require-capability (SECURE))
        (let 
            (
                (now:time (at "block-time" (chain-data)))
            )
            (if (= (try false (UR_STG|Data tag-name)) false)
                (insert CODEX|T|StoicTags tag-name
                    (UDC_STG|StoicTag account-address now true tag-name))
                (update CODEX|T|StoicTags tag-name
                    (UDC_STG|StoicTag account-address now true tag-name))
            )
            (if (= (try false (UR_STBA|Data account-address)) false)
                (insert CODEX|T|StoicTagsByAccount account-address
                    (UDC_STBA|StoicTagByAccount tag-name true account-address))
                (update CODEX|T|StoicTagsByAccount account-address
                    (UDC_STBA|StoicTagByAccount tag-name true account-address))
            )
        )
    )
    (defun XI_DeactivateStoicTag:string (tag-name:string)
        @doc "Under SECURE (from CODEX|C>RELEASE-STOICTAG): set iz-active false on both tables. Write only."
        (require-capability (SECURE))
        (let
            (
                (account-address:string (UR_STG|AccountAddress tag-name))
            )
            (update CODEX|T|StoicTags tag-name (UDC_STG|IzActiveUpdate false))
            (update CODEX|T|StoicTagsByAccount account-address (UDC_STBA|IzActiveUpdate false))
        )
    )
    (defun A_RegisterCodexIdentity:string
        ( patron:string
          executor:string
          codex-id:string
          public-standard:string
          public-smart:string
          codex-guard:guard
          registered-by:string )
        @doc "ADMIN-only insert into CODEX|T|Identities; standard/smart halves derived from codex-id. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the Mnemosyne \
            \ keyset, composed as CODEX|ADMIN; <executor> is the ACTOR among its holders and is \
            \ proven by CAP_EnforceAccountOwnership. Authority and attribution are orthogonal. \
            \ \
            \ <registered-by> IS NOT THE EXECUTOR, despite reading like one. It is a free-form \
            \ operator LABEL -- the schema calls it an \"Operator observability string\" and the \
            \ suite passes a human name -- and NOTHING enforces it: it appears in this \
            \ capability's parameter list and nowhere in its body. It is nonetheless PERSISTED \
            \ and readable via UR_CIX|RegisteredBy, which makes it the worst version of a \
            \ decorative actor: a self-declared provenance field that looks verified and is \
            \ not. It is deliberately left alone rather than promoted -- enforcing it would \
            \ change its TYPE (an Ouronet account, not a label) and require every Mnemosyne \
            \ operator to hold one. Treat the ROW's provenance as unverified; the executor \
            \ above is the verified half."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (CODEX|A>REGISTER-IDENTITY codex-id public-standard public-smart codex-guard registered-by)
            (XI_InsertIdentity
                codex-id public-standard public-smart codex-guard registered-by
            )
        )
        (format "Codex Identity {} registered" [codex-id])
    )
    (defun C_RotateCodexGuard (patron:string executor:string codex-id:string new-codex-guard:guard)
        @doc "Rotate codex-guard; validation in CODEX|C>ROTATE-GUARD; XI writes only. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY here is a raw \
            \ GUARD -- CODEX|OWNER enforce-guards (UR_CIX|CodexGuard codex-id) -- so there is no \
            \ account in the authority path at all, and no account for a binder to bind to. \
            \ <executor> is therefore proven DIRECTLY, by CAP_EnforceAccountOwnership: it records \
            \ which Ouronet account drove the rotation, which the guard alone cannot say. \
            \ Orthogonal by construction -- holding the codex guard and owning the executor \
            \ account are two separate proofs, and BOTH are now required."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (CODEX|C>ROTATE-GUARD codex-id new-codex-guard)
            (XI_UpdateCodexGuard codex-id new-codex-guard)
        )
    )
    (defun C_RecordArweaveUpload (patron:string executor:string codex-id:string arweave-tx-id:string uploaded-bytes:integer)
        @doc "Append one row to CODEX|T|ArweaveTracker; validation in CODEX|C>RECORD-ARWEAVE. \
            \ \
            \ ATTRIBUTION: as C_RotateCodexGuard -- the authority is the codex GUARD, which names \
            \ no account, so <executor> is proven directly by CAP_EnforceAccountOwnership. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (CODEX|C>RECORD-ARWEAVE codex-id arweave-tx-id uploaded-bytes)
            (XI_InsertArweaveTracker codex-id arweave-tx-id uploaded-bytes)
        )
    )
    (defun C_RegisterStoicTag (patron:string executor:string tag-name:string)
        @doc "Register StoicTag; validation in CODEX|C>REGISTER-STOICTAG; XI writes only (1 STOA/glyph fee in TS01-C4). \
            \ \
            \ A RENAME, not an addition (patron/executor canon 2.2, 2026-09-22): the old \
            \ <account-address> was ALREADY the executor. CODEX|C>REGISTER-STOICTAG composes \
            \ CODEX|STOICTAG-DALOS-OWNER on it, which is CAP_EnforceAccountOwnership -- a \
            \ PARAMETER, directly proven, which is the rarest shape in this sweep. \
            \ \
            \ It is the EXECUTOR and not an executee even though the tag is bestowed upon it, \
            \ because an executee is merely credited and needs no signature, whereas this \
            \ account must own itself to the chain. Actor and subject coincide here."
        (P|UEV_IMC)
        (with-capability (CODEX|C>REGISTER-STOICTAG tag-name executor)
            (XI_UpsertStoicTag tag-name executor)
        )
    )
    (defun C_ReleaseStoicTag (patron:string executor:string tag-name:string)
        @doc "Release StoicTag (iz-active false); validation in CODEX|C>RELEASE-STOICTAG; XI updates only. \
            \ \
            \ HANDOFF 4g, and the contrast with its own sibling is the clearest illustration of \
            \ the shape in this codebase. C_RegisterStoicTag takes the account as a PARAMETER \
            \ and CAP_EnforceAccountOwnership proves that parameter. This function takes only \
            \ <tag-name>, and CODEX|C>RELEASE-STOICTAG DERIVES the account from the tag row -- \
            \ (UR_STG|AccountAddress tag-name) -- then proves ownership of THAT. Same authority, \
            \ same enforce, and the actor vanishes from the signature. Two functions on the same \
            \ table, one attributed and one not, differing only in whether the account was \
            \ passed or looked up. \
            \ \
            \ UEV_ExecutorIsTagAccount supplies the missing half; the derived enforce is KEPT."
        (P|UEV_IMC)
        (with-capability (CODEX|C>RELEASE-STOICTAG executor tag-name)
            (XI_DeactivateStoicTag tag-name)
        )
    )
)

;; --- tables for 21_CODEX.pact (6 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table CODEX|T|Identities)
;; (create-table CODEX|T|ArweaveTracker)
;; (create-table CODEX|T|StoicTags)
;; (create-table CODEX|T|StoicTagsByAccount)

;; ===== 1_SOVEREIGN/STAGE_01/2_Core/22_PYTHIA.pact ==================
;; PythiaV7: already deployed and unchanged -- see LIVE_INTERFACES

;; PythiaLedgerV4: already deployed and unchanged -- see LIVE_INTERFACES

(module PYTHIA GOV
    @doc "Dual-Apollo Pythia registry + on-chain Pyth work ledger (daily flush / running total)."
    (implements PythiaV7)
    (implements PythiaLedgerV4)
    (implements OuronetPolicyV2)
    (defconst GOV|MD_PYTHIA                             (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|PYTHIA_ADMIN)))
    (defcap GOV|PYTHIA_ADMIN ()                         (enforce-guard GOV|MD_PYTHIA))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|CronotonKey ()                           (+ (CT_Namespace) ".pythia-cronoton-keyset"))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|PYTHIA|CALLER ()
        true
    )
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
        (with-capability (GOV|PYTHIA_ADMIN)
            (write P|T policy-name {"policy" : policy-guard})
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|PYTHIA_ADMIN)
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|PYTHIA_ADMIN)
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
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
        (with-capability (GOV|PYTHIA_ADMIN)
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
                (mg:guard (create-capability-guard (P|PYTHIA|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
        )
    )
    (defconst BAR:string                                (CT_Bar))
    (defconst PYTHIA|EPOCH:time                         (time "1970-01-01T00:00:00Z"))
    (defconst PYTHIA|LEDGER-EPOCH-START:time            (time "2026-08-01T00:00:00Z"))
    (defconst PYTHIA|SECONDS-PER-DAY:decimal            86400.0)
    (defconst PYTHIA|APOLLO-LEN:integer                 162)
    (defconst PYTHIA|DUAL-LINK-LEN:integer              325)
    (defconst PYTHIA|INFO:string                        "config")
    (defconst PYTHIA|REVOCATION:string                  "revocation")
    (defconst PYTHIA|STOACHAIN:string                   "stoachain")
    (defconst PYTHIA|REVOKE-IGNIS-FEE:decimal           1.0)
    (defconst PYTHIA|EPOCH-BLOCKS:integer               120)
    (defconst PYTHIA|APOLLO-STANDARD:string             "₱")
    (defconst PYTHIA|APOLLO-SMART:string                "Π")
    (defconst PYTHIA|MAX-DAILY-RANGE:integer            365)
    (defconst PYTHIA|MAX-FLUSH-BATCH:integer            1000)
    (defschema PYTHIA|S|ApiKey
        @doc "One Apollo half (₱. slot or Π. consumer). Table key = apollo-account."
        public:string                                   
        counterpart:string                              
        owner-account:string                            
        registered-at:time                              
        updated-at:time                                 
        apollo-account:string                           
    )
    (defschema PYTHIA|S|DualLink
        @doc "Dual-Apollo pair. Table key = standard + BAR + smart composite (325 chars)."
        standard-apollo:string                          
        smart-apollo:string                             
        consumer-lane:string                            
        iz-active:bool                                  
        linked-at:time                                  
        updated-at:time                                 
        dual-link-key:string                            
    )
    (defschema PYTHIA|S|Config
        deploy-price:decimal
        rename-price:decimal
    )
    (defschema PYTHIA|S|Revocation
        @doc "Last dual-link revoke anchor: block height at revoke (epoch = floor(height / 120))."
        revoked-at-height:integer
    )
    (deftable PYTHIA|T|ApiKeys:{PYTHIA|S|ApiKey})                       
    (deftable PYTHIA|T|DualLinks:{PYTHIA|S|DualLink})                   
    (deftable PYTHIA|T|Config:{PYTHIA|S|Config})                        
    (deftable PYTHIA|T|Revocation:{PYTHIA|S|Revocation})                
    (deftable PYTHIA|T|PythDaily:{PythiaLedgerV4.PYTHIA|S|PythDaily})   
    (deftable PYTHIA|T|PythTotal:{PythiaLedgerV4.PYTHIA|S|PythTotal})   
    (defcap SECURE ()
        true
    )
    (defcap PYTHIA|CRONOTON ()                          (enforce-guard (keyset-ref-guard (GOV|CronotonKey))))
    (defcap PYTHIA|C>DEPLOY-API-KEY
        (
            owner-account:string
            apollo-account:string
            public:string
        )
        @doc "Owner deploys inert Apollo half (₱. or Π.). Composes SECURE for WI_ApiKey."
        @event
        (let
            (
                (ref-U|DALOS:module{UtilityDalosGlyphsV3} U|DALOS)
                (is-smart:bool (not (UC_IsStandardApollo apollo-account)))
            )
            (enforce (!= public "") "Public key material must be non-empty")
            (ref-U|DALOS::GLYPH|UEV_ApolloAccount apollo-account is-smart)
            (compose-capability (PYTHIA|OWNER owner-account))
            (compose-capability (SECURE))
        )
    )
    (defcap PYTHIA|C>LINK-DUAL
        (
            executor:string
            standard-apollo:string
            smart-apollo:string
            consumer-lane:string
        )
        @doc "Both Apollo half-owners link deployed halves into inactive dual row with lane label."
        @event
        (let
            (
                (ref-U|DALOS:module{UtilityDalosGlyphsV3} U|DALOS)
            )
            (ref-U|DALOS::UEV_StoicTagName consumer-lane)
            (UEV_DualPairForLink standard-apollo smart-apollo)
            (UEV_ExecutorIsHalfOwner executor standard-apollo smart-apollo)
            (compose-capability (PYTHIA|OWNER (UR_OwnerAccount standard-apollo)))
            (compose-capability (PYTHIA|OWNER (UR_OwnerAccount smart-apollo)))
            (compose-capability (SECURE))
        )
    )
    (defcap PYTHIA|A>LINK-DUAL (standard-apollo:string smart-apollo:string)
        @doc "Cronoton create-or-activate: insert active dual row (auto lane) or flip inactive→true."
        @event
        (let
            (
                (dlk:string (UC_DualLinkKey standard-apollo smart-apollo))
                (row-missing:bool (= (try false (UR_DLK|Data dlk)) false))
            )
            (if row-missing
                (UEV_DualPairForLink standard-apollo smart-apollo)
                (enforce
                    (fold (and) true
                        [
                            (not (UR_DualLinkIzActive dlk))
                            (= (UR_Counterpart standard-apollo) smart-apollo)
                            (= (UR_Counterpart smart-apollo) standard-apollo)
                        ]
                    )
                    "Dual link not ready for Cronoton activate (must exist inactive with counterparts)"
                )
            )
            (compose-capability (PYTHIA|CRONOTON))
            (compose-capability (SECURE))
        )
    )
    (defcap PYTHIA|C>REVOKE-DUAL (executor:string dual-link-key:string)
        @doc "Both Apollo half-owners revoke active dual link (iz-active false)."
        @event
        (let
            (
                (row:object{PYTHIA|S|DualLink} (UR_DLK|Data dual-link-key))
                (standard:string (at "standard-apollo" row))
                (smart:string (at "smart-apollo" row))
                (iz-active:bool (at "iz-active" row))
            )
            (enforce iz-active "Dual link is already inactive")
            (UEV_ExecutorIsHalfOwner executor standard smart)
            (compose-capability (PYTHIA|OWNER (UR_OwnerAccount standard)))
            (compose-capability (PYTHIA|OWNER (UR_OwnerAccount smart)))
            (compose-capability (SECURE))
        )
    )
    (defcap PYTHIA|A>REVOKE-DUAL (dual-link-key:string)
        @doc "Cronoton revokes active dual link (Pythia authority)."
        @event
        (let
            (
                (iz-active:bool (UR_DualLinkIzActive dual-link-key))
            )
            (enforce iz-active "Dual link is already inactive")
            (compose-capability (PYTHIA|CRONOTON))
            (compose-capability (SECURE))
        )
    )
    (defcap PYTHIA|C>UPDATE-DUAL-LANE (executor:string dual-link-key:string new-name:string)
        @doc "Both half-owners rename consumer-lane on the dual link row."
        @event
        (let
            (
                (ref-U|DALOS:module{UtilityDalosGlyphsV3} U|DALOS)
                (row:object{PYTHIA|S|DualLink} (UR_DLK|Data dual-link-key))
                (standard:string (at "standard-apollo" row))
                (smart:string (at "smart-apollo" row))
            )
            (ref-U|DALOS::UEV_StoicTagName new-name)
            (UEV_ExecutorIsHalfOwner executor standard smart)
            (compose-capability (PYTHIA|OWNER (UR_OwnerAccount standard)))
            (compose-capability (PYTHIA|OWNER (UR_OwnerAccount smart)))
            (compose-capability (SECURE))
        )
    )
    (defcap PYTHIA|A>FLUSH
        (entries:[object{PythiaLedgerV4.PYTHIA|S|PythFlushEntry}])
        @doc "Cronoton batch Pyth ledger flush; each entry is one calendar day (order-independent across txs)."
        @event
        (let
            (
                (entry-count:integer (length entries))
            )
            (enforce
                (fold (and) true
                    [
                        (> entry-count 0)
                        (<= entry-count PYTHIA|MAX-FLUSH-BATCH)
                        (UEV_FlushEntries entries)
                    ]
                )
                (format "Pyth flush batch invalid or exceeds max {} entries per tx" [PYTHIA|MAX-FLUSH-BATCH])
            )
            (compose-capability (PYTHIA|CRONOTON))
            (compose-capability (SECURE))
        )
    )
    (defun UEV_ExecutorIsHalfOwner (executor:string standard-apollo:string smart-apollo:string)
        @doc "BINDS <executor> to ONE of the two Apollo half-owners. \
            \ \
            \ Every dual-link operation requires BOTH halves' owners to sign -- the capability \
            \ composes PYTHIA|OWNER twice, on two DERIVED accounts read out of the ApiKeys \
            \ table. That proves the AUTHORITY completely and records no ACTOR at all: the two \
            \ signatures say the operation was permitted, not which side asked for it. \
            \ \
            \ So the binder is a DISJUNCTION, deliberately. Requiring the executor to be a \
            \ specific half would be a new business rule -- either owner may legitimately \
            \ initiate -- while requiring it to be BOTH is impossible. What it rules out is the \
            \ thing worth ruling out: naming a THIRD account, unrelated to the link, as the \
            \ actor on an operation two other people authorised. \
            \ (patron/executor canon 2.2; authority is unchanged, attribution is added.)"
        (enforce
            (or (= executor (UR_OwnerAccount standard-apollo))
                (= executor (UR_OwnerAccount smart-apollo)))
            "Executor owns neither Apollo half"
        )
    )
    (defcap PYTHIA|OWNER (owner-account:string)
        @doc "Caller controls the Ouronet (DALOS) account."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-account)
        )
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
    (defun UDC_AKY|ApiKey:object{PYTHIA|S|ApiKey}
        (
            public:string
            counterpart:string
            owner-account:string
            apollo-account:string
        )
        @doc "Constructor for object{PYTHIA|S|ApiKey}; WI_ApiKey stamps registered-at/updated-at."
        { "public"         : public
        , "counterpart"    : counterpart
        , "owner-account"  : owner-account
        , "registered-at"  : PYTHIA|EPOCH
        , "updated-at"     : PYTHIA|EPOCH
        , "apollo-account" : apollo-account
        }
    )
    (defun UDC_AKY|Unregistered:object ()
        @doc "Sentinel for UR_ApiKeyRowOrNull when apollo-account is absent."
        { "apollo-account" : ""
        , "public"         : ""
        , "counterpart"    : BAR
        , "owner-account"  : ""
        , "registered-at"  : PYTHIA|EPOCH
        , "updated-at"     : PYTHIA|EPOCH
        , "is-registered"  : false
        }
    )
    (defun UDC_AKY|WithRegisteredFlag:object (row:object{PYTHIA|S|ApiKey})
        (+ row { "is-registered": true })
    )
    (defun UDC_DLK|DualLink:object{PYTHIA|S|DualLink}
        (
            standard-apollo:string
            smart-apollo:string
            consumer-lane:string
            iz-active:bool
            dual-link-key:string
        )
        @doc "Constructor for object{PYTHIA|S|DualLink}; WI_DualLink stamps linked-at/updated-at."
        { "standard-apollo" : standard-apollo
        , "smart-apollo"    : smart-apollo
        , "consumer-lane"   : consumer-lane
        , "iz-active"       : iz-active
        , "linked-at"       : PYTHIA|EPOCH
        , "updated-at"      : PYTHIA|EPOCH
        , "dual-link-key"   : dual-link-key
        }
    )
    (defun UDC_DLK|Unregistered:object ()
        @doc "Sentinel for UR_DualLinkRowOrNull when dual-link-key is absent."
        { "dual-link-key"   : ""
        , "standard-apollo" : ""
        , "smart-apollo"    : ""
        , "consumer-lane"   : BAR
        , "iz-active"       : false
        , "linked-at"       : PYTHIA|EPOCH
        , "updated-at"      : PYTHIA|EPOCH
        , "is-registered"   : false
        }
    )
    (defun UDC_DLK|WithRegisteredFlag:object (row:object{PYTHIA|S|DualLink})
        (+ row { "is-registered": true })
    )
    (defun UDC_DualLinkView:object
        (
            dual-link-key:string
            standard-apollo:string
            smart-apollo:string
            iz-active:bool
            standard-owner:string
            smart-owner:string
            consumer-lane:string
        )
        @doc "Composite dual-link view (owners from ApiKeys halves)."
        { "dual-link-key"    : dual-link-key
        , "standard-apollo"  : standard-apollo
        , "smart-apollo"     : smart-apollo
        , "consumer-apollo"  : smart-apollo
        , "iz-active"        : iz-active
        , "standard-owner"   : standard-owner
        , "smart-owner"      : smart-owner
        , "consumer-lane"    : consumer-lane
        }
    )
    (defun UDC_PythMetrics:object{PythiaLedgerV4.PYTHIA|S|PythMetrics}
        (
            petitions:integer
            pondus:decimal
            transactions:integer
            gas-reserved:integer
            failed-transactions:integer
            wasted-gas-reserved:integer
        )
        @doc "Constructor for object{PythiaLedgerV4.PYTHIA|S|PythMetrics}."
        { "petitions": petitions
        , "pondus": pondus
        , "transactions": transactions
        , "gas-reserved": gas-reserved
        , "failed-transactions": failed-transactions
        , "wasted-gas-reserved": wasted-gas-reserved
        }
    )
    (defun UDC_PythMetrics|Zero:object{PythiaLedgerV4.PYTHIA|S|PythMetrics} ()
        @doc "Zeroed six-metric blob."
        (UDC_PythMetrics 0 0.0 0 0 0 0)
    )
    (defun UDC_PythTotal:object{PythiaLedgerV4.PYTHIA|S|PythTotal}
        (
            total-metrics:object{PythiaLedgerV4.PYTHIA|S|PythMetrics}
            last-day:integer
        )
        @doc "Constructor for object{PythiaLedgerV4.PYTHIA|S|PythTotal}."
        { "total-metrics": total-metrics
        , "last-day": last-day
        }
    )
    (defun UDC_PythTotal|Zero:object{PythiaLedgerV4.PYTHIA|S|PythTotal} ()
        @doc "Zeroed Pyth running total (default before first flush)."
        (UDC_PythTotal (UDC_PythMetrics|Zero) 0)
    )
    (defun UDC_PythDaily:object{PythiaLedgerV4.PYTHIA|S|PythDaily}
        (
            day:integer
            flushed-at:time
            iz-sealed:bool
            metrics:object{PythiaLedgerV4.PYTHIA|S|PythMetrics}
        )
        @doc "Constructor for object{PythiaLedgerV4.PYTHIA|S|PythDaily}."
        { "day": day
        , "flushed-at": flushed-at
        , "iz-sealed": iz-sealed
        , "metrics": metrics
        }
    )
    (defun UDC_PythFlushEntry:object{PythiaLedgerV4.PYTHIA|S|PythFlushEntry}
        (
            day:integer
            iz-complete:bool
            petitions:integer
            pondus:decimal
            transactions:integer
            gas-reserved:integer
            failed-transactions:integer
            wasted-gas-reserved:integer
        )
        @doc "Constructor for object{PythiaLedgerV4.PYTHIA|S|PythFlushEntry}."
        { "day": day
        , "iz-complete": iz-complete
        , "petitions": petitions
        , "pondus": pondus
        , "transactions": transactions
        , "gas-reserved": gas-reserved
        , "failed-transactions": failed-transactions
        , "wasted-gas-reserved": wasted-gas-reserved
        }
    )
    (defun UC_DeployPrice:decimal ()
        @doc "Alias → UR_DeployPrice (kept for Talos/INFO call sites)."
        (UR_DeployPrice)
    )
    (defun UC_RenamePrice:decimal ()
        @doc "Alias → UR_RenamePrice (kept for Talos/INFO call sites)."
        (UR_RenamePrice)
    )
    (defun UC_IsStandardApollo:bool (apollo-account:string)
        @doc "True when apollo-account begins with Standard ₱. (false = Smart Π.)."
        (= PYTHIA|APOLLO-STANDARD (take 1 apollo-account))
    )
    (defun UC_FeeDiscountAnchor:string ()
        @doc "STOA fee discount anchor — BAR yields tier 0.0; Elite discounts never apply."
        BAR
    )
    (defun UC_RevokeIgnisFee:decimal ()
        @doc "Fixed IGNIS toll for owner or Cronoton dual-link revoke (1 IGNIS; collected in TS01-C4)."
        PYTHIA|REVOKE-IGNIS-FEE
    )
    (defun UC_DualLinkKey:string (standard-apollo:string smart-apollo:string)
        @doc "Composite dual-link key: Standard ₱. + BAR + Smart Π."
        (+ standard-apollo (+ BAR smart-apollo))
    )
    (defun UC_DualLinkStandard:string (dual-link-key:string)
        @doc "Standard ₱. half of composite dual-link key."
        (take PYTHIA|APOLLO-LEN dual-link-key)
    )
    (defun UC_DualLinkSmart:string (dual-link-key:string)
        @doc "Smart Π. half of composite dual-link key."
        (drop (+ PYTHIA|APOLLO-LEN (length BAR)) dual-link-key)
    )
    (defun UC_ChainEpoch:integer (block-height:integer)
        @doc "Stoa chain epoch: block-height / 120 (int div) — matches explorer (e.g. 378734 → 3156)."
        (/ block-height PYTHIA|EPOCH-BLOCKS)
    )
    (defun UC_CurrentChainEpoch:integer ()
        @doc "Chain epoch for the executing block."
        (UC_ChainEpoch (at "block-height" (chain-data)))
    )
    (defun UC_AutonomousConsumerLane:string ()
        @doc "Token-style auto lane PYTHIA-<first 12 of prev-block-hash> via U|DALOS.UDC_Makeid; rename later via C_UpdateDualConsumerLane."
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-U|DALOS::UDC_Makeid "PYTHIA")
        )
    )
    (defun UCk_PythDaily:string (day:integer)
        @doc "PYTHIA|T|PythDaily key = decimal string of day ordinal."
        (int-to-str 10 day)
    )
    (defun UC_PythDayOrdinal:integer (stamp:time)
        @doc "Calendar operating day: 1 = PYTHIA|LEDGER-EPOCH-START (UTC midnight boundary)."
        (+ 1 (floor (/ (diff-time stamp PYTHIA|LEDGER-EPOCH-START) PYTHIA|SECONDS-PER-DAY)))
    )
    (defun UC_AddPythMetrics:object{PythiaLedgerV4.PYTHIA|S|PythMetrics}
        (
            a:object{PythiaLedgerV4.PYTHIA|S|PythMetrics}
            b:object{PythiaLedgerV4.PYTHIA|S|PythMetrics}
        )
        @doc "Element-wise sum — A_Flush ADDs each entry (gateway drain delta) onto day row and grand total."
        { "petitions": (+ (at "petitions" a) (at "petitions" b))
        , "pondus": (+ (at "pondus" a) (at "pondus" b))
        , "transactions": (+ (at "transactions" a) (at "transactions" b))
        , "gas-reserved": (+ (at "gas-reserved" a) (at "gas-reserved" b))
        , "failed-transactions": (+ (at "failed-transactions" a) (at "failed-transactions" b))
        , "wasted-gas-reserved": (+ (at "wasted-gas-reserved" a) (at "wasted-gas-reserved" b))
        }
    )
    (defun UC_FlushAccFromTotal:object{PythiaLedgerV4.PYTHIA|S|PythFlushAcc}
        (tot:object{PythiaLedgerV4.PYTHIA|S|PythTotal})
        @doc "Seed batch fold from current PYTHIA|T|PythTotal row."
        { "total-metrics": (at "total-metrics" tot)
        , "last-day": (at "last-day" tot) }
    )
    (defun UC_FlushEntryMetrics:object{PythiaLedgerV4.PYTHIA|S|PythMetrics}
        (entry:object{PythiaLedgerV4.PYTHIA|S|PythFlushEntry})
        @doc "Extract six-metric blob from a flush entry."
        (UDC_PythMetrics
            (at "petitions" entry)
            (at "pondus" entry)
            (at "transactions" entry)
            (at "gas-reserved" entry)
            (at "failed-transactions" entry)
            (at "wasted-gas-reserved" entry)
        )
    )
    (defun UC_MaxDay:integer (a:integer b:integer)
        @doc "Greater of two day ordinals."
        (if (> a b) a b)
    )
    (defun URCi_DeployApiKey:decimal ()
        @doc "Cost single-source for PYTHIA|C_DeployApiKey — RAW native STOA toll \
            \ (UC_DeployPrice, default 500). Discount anchor is BAR (no Elite discount). \
            \ Consumed by TS01-C4 exec collect + INFO preview."
        (UC_DeployPrice)
    )
    (defun URCi_UpdateDualConsumerLane:decimal ()
        @doc "Cost single-source for PYTHIA|C_UpdateDualConsumerLane — RAW native STOA \
            \ rename toll (UC_RenamePrice). Consumed by exec collect + INFO preview."
        (UC_RenamePrice)
    )
    (defun URCi_RevokeLink:decimal ()
        @doc "Cost single-source for PYTHIA|C_RevokeLink — flat IGNIS toll \
            \ (UC_RevokeIgnisFee), collected via IGNIS::XE_CollectIgnis in TS01-C4. \
            \ Consumed by exec + INFO."
        (UC_RevokeIgnisFee)
    )
    (defun UR_AKY|Data:object{PYTHIA|S|ApiKey} (apollo-account:string)
        @doc "Full Apollo half row."
        (read PYTHIA|T|ApiKeys apollo-account)
    )
    (defun UR_Public:string (apollo-account:string)
        (at "public" (read PYTHIA|T|ApiKeys apollo-account ["public"]))
    )
    (defun UR_Counterpart:string (apollo-account:string)
        (at "counterpart" (read PYTHIA|T|ApiKeys apollo-account ["counterpart"]))
    )
    (defun UR_OwnerAccount:string (apollo-account:string)
        (at "owner-account" (read PYTHIA|T|ApiKeys apollo-account ["owner-account"]))
    )
    (defun UR_RegisteredAt:time (apollo-account:string)
        (at "registered-at" (read PYTHIA|T|ApiKeys apollo-account ["registered-at"]))
    )
    (defun UR_UpdatedAt:time (apollo-account:string)
        (at "updated-at" (read PYTHIA|T|ApiKeys apollo-account ["updated-at"]))
    )
    (defun UR_ApiKeyRowOrNull:object (apollo-account:string)
        @doc "ApiKey row with is-registered flag, or unregistered sentinel."
        (if (= (try false (UR_AKY|Data apollo-account)) false)
            (UDC_AKY|Unregistered)
            (UDC_AKY|WithRegisteredFlag (UR_AKY|Data apollo-account))
        )
    )
    (defun UR_DLK|Data:object{PYTHIA|S|DualLink} (dual-link-key:string)
        @doc "Full dual-link row."
        (read PYTHIA|T|DualLinks dual-link-key)
    )
    (defun UR_DualLinkIzActive:bool (dual-link-key:string)
        (at "iz-active" (read PYTHIA|T|DualLinks dual-link-key ["iz-active"]))
    )
    (defun UR_DualLinkRowOrNull:object (dual-link-key:string)
        @doc "DualLink row with is-registered flag, or unregistered sentinel."
        (if (= (try false (UR_DLK|Data dual-link-key)) false)
            (UDC_DLK|Unregistered)
            (UDC_DLK|WithRegisteredFlag (UR_DLK|Data dual-link-key))
        )
    )
    (defun UR_DualLinkIzActiveOrFalse:bool (dual-link-key:string)
        @doc "iz-active when dual row exists; false when absent (default-read)."
        (with-default-read PYTHIA|T|DualLinks dual-link-key
            {"iz-active" : false}
            {"iz-active" := iz}
            iz
        )
    )
    (defun UR_DualLinkConsumerLane:string (dual-link-key:string)
        @doc "Stoic lane on dual link row; BAR when row absent."
        (with-default-read PYTHIA|T|DualLinks dual-link-key
            {"consumer-lane" : BAR}
            {"consumer-lane" := lane}
            lane
        )
    )
    (defun UR_Config ()
        @doc "Full Config row (deploy-price + rename-price); defaults when unset. The defaults \
            \ are DERIVED, not hardcoded: every Ouronet price is denominated in DOLLARS and \
            \ converted to STOA at the oracle, so these read $50 deploy / $10 rename out of \
            \ IG|DETER through UC_StoaPrice (= 500 / 100 STOA at the $0.10 peg, unchanged from \
            \ the raw constants they replace). Governance may still override either in-table."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (with-default-read PYTHIA|T|Config PYTHIA|INFO
                {"deploy-price" : (ref-IGNIS::UC_StoaPrice "pythia-deploy")
                ,"rename-price" : (ref-IGNIS::UC_StoaPrice "pythia-rename")}
                {"deploy-price" := d, "rename-price" := r}
                {"deploy-price" : d, "rename-price" : r}
            )
        )
    )
    (defun UR_DeployPrice:decimal ()
        @doc "Governance-tunable deploy toll (default $50 = 500 STOA per Apollo half; collected in TS01-C4)."
        (at "deploy-price" (UR_Config))
    )
    (defun UR_RenamePrice:decimal ()
        @doc "Governance-tunable consumer-lane rename toll (default $10 = 100 STOA; collected in TS01-C4)."
        (at "rename-price" (UR_Config))
    )
    (defun UR_RevocationAtHeight:integer ()
        @doc "Block height recorded at last dual-link revoke; 0 when never revoked."
        (with-default-read PYTHIA|T|Revocation PYTHIA|REVOCATION
            {"revoked-at-height" : 0}
            {"revoked-at-height" := h}
            h
        )
    )
    (defun UR_RevocationEpoch:integer ()
        @doc "Chain epoch at last revoke: floor(revoked-at-height / 120); 0 when never revoked."
        (let
            (
                (h:integer (UR_RevocationAtHeight))
            )
            (if (= h 0)
                0
                (UC_ChainEpoch h)
            )
        )
    )
    (defun UR_PythDay:object{PythiaLedgerV4.PYTHIA|S|PythDaily} (day:integer)
        @doc "Full Pyth daily delta row for day ordinal; zeroed row for un-flushed / gap \
            \ days (never aborts, so range reads survive holes in the ledger)."
        (with-default-read PYTHIA|T|PythDaily (UCk_PythDaily day)
            { "day":         day
            , "flushed-at":  PYTHIA|LEDGER-EPOCH-START
            , "iz-sealed":   false
            , "metrics":     (UDC_PythMetrics|Zero) }
            { "day"        := d
            , "flushed-at" := fa
            , "iz-sealed"  := iz
            , "metrics"    := m }
            (UDC_PythDaily d fa iz m)
        )
    )
    (defun UR_PythTotal:object{PythiaLedgerV4.PYTHIA|S|PythTotal} ()
        @doc "Running Pyth ledger totals; zeros when never flushed."
        (with-default-read PYTHIA|T|PythTotal PYTHIA|STOACHAIN
            { "total-metrics":
                { "petitions": 0
                , "pondus": 0.0
                , "transactions": 0
                , "gas-reserved": 0
                , "failed-transactions": 0
                , "wasted-gas-reserved": 0 }
            , "last-day": 0 }
            { "total-metrics" := total-metrics
            , "last-day" := last-day }
            (UDC_PythTotal total-metrics last-day)
        )
    )
    (defun UR_PythTotal|TotalMetrics:object{PythiaLedgerV4.PYTHIA|S|PythMetrics} ()
        @doc "Six-metric running totals blob; zeros when never flushed."
        (at "total-metrics" (UR_PythTotal))
    )
    (defun UR_PythTotal|LastDay:integer ()
        @doc "Highest calendar day ordinal with a daily row; 0 before first flush."
        (with-default-read PYTHIA|T|PythTotal PYTHIA|STOACHAIN
            {"last-day": 0}
            {"last-day" := last-day}
            last-day
        )
    )
    (defun UR_PythCurrentDay:integer ()
        @doc "Calendar day ordinal for the executing block-time (UTC; helper for Khronoton)."
        (UC_PythDayOrdinal (at "block-time" (chain-data)))
    )
    (defun UR_PythLedgerEpochStart:time ()
        @doc "UTC midnight anchor for calendar day 1; keyless read for off-chain day math."
        PYTHIA|LEDGER-EPOCH-START
    )
    (defun UR_PythMaxFlushBatch:integer ()
        @doc "Max calendar-day entries per A_Flush tx (tuned for ~2M gas; see HANDOFF)."
        PYTHIA|MAX-FLUSH-BATCH
    )
    (defun UR_PythDailyExists:bool (day:integer)
        @doc "True when PYTHIA|T|PythDaily has a row for day ordinal."
        (with-default-read PYTHIA|T|PythDaily (UCk_PythDaily day)
            { "day": -1 }
            { "day" := d }
            (!= d -1)
        )
    )
    (defun UR_ApiKeyBySlot:object (standard-apollo:string)
        @doc "Dual-link view keyed by Standard ₱. slot (owner/status reads)."
        (let
            (
                (counterpart:string (UR_Counterpart standard-apollo))
                (dlk:string
                    (if (= counterpart BAR)
                        BAR
                        (UC_DualLinkKey standard-apollo counterpart)
                    )
                )
            )
            (if (= dlk BAR)
                (UDC_DualLinkView BAR standard-apollo BAR false BAR BAR BAR)
                (let
                    (
                        (row:object{PYTHIA|S|DualLink} (UR_DLK|Data dlk))
                        (standard:string (at "standard-apollo" row))
                        (smart:string (at "smart-apollo" row))
                        (lane:string (at "consumer-lane" row))
                    )
                    (UDC_DualLinkView
                        dlk
                        standard
                        smart
                        (at "iz-active" row)
                        (UR_OwnerAccount standard)
                        (UR_OwnerAccount smart)
                        lane
                    )
                )
            )
        )
    )
    (defun URH_ApiKeyCount:integer ()
        (length (keys PYTHIA|T|ApiKeys))
    )
    (defun URH_ApiKeyCountStr:string ()
        (format "Pythia Apollo halves registered: {}" [(URH_ApiKeyCount)])
    )
    (defun URH_DualLinkCount:integer ()
        (length (keys PYTHIA|T|DualLinks))
    )
    (defun URH_ListAllApiKeys:[object] ()
        (select PYTHIA|T|ApiKeys
            [ "apollo-account" "public" "counterpart" "owner-account"
              "registered-at" "updated-at" ]
            (constantly true)
        )
    )
    (defun URH_ListAllDualLinks:[object] ()
        (select PYTHIA|T|DualLinks
            [ "dual-link-key" "standard-apollo" "smart-apollo" "consumer-lane" "iz-active"
              "linked-at" "updated-at" ]
            (constantly true)
        )
    )
    (defun URH_ListActiveDualLinks:[object] ()
        (select PYTHIA|T|DualLinks
            [ "dual-link-key" "standard-apollo" "smart-apollo" "consumer-lane" "iz-active"
              "linked-at" "updated-at" ]
            (where "iz-active" (= true))
        )
    )
    (defun URH_ListInactiveDualLinks:[object] ()
        (select PYTHIA|T|DualLinks
            [ "dual-link-key" "standard-apollo" "smart-apollo" "consumer-lane" "iz-active"
              "linked-at" "updated-at" ]
            (where "iz-active" (= false))
        )
    )
    (defun URH_ActiveDualLinkSet:[string] ()
        @doc "Active dual-link-key strings for Pythia cache mirror."
        (map
            (lambda (row:object) (at "dual-link-key" row))
            (select PYTHIA|T|DualLinks ["dual-link-key"] (where "iz-active" (= true)))
        )
    )
    (defun URH_ApiKeyByConsumer:object (smart-apollo:string)
        @doc "Auth-path lookup by Smart Π. consumer half (select on DualLinks)."
        (let
            (
                (rows:[object] (select PYTHIA|T|DualLinks
                    [ "dual-link-key" "standard-apollo" "smart-apollo" "iz-active" "consumer-lane" ]
                    (where "smart-apollo" (= smart-apollo))
                ))
            )
            (if (= (length rows) 0)
                (UDC_DualLinkView BAR BAR smart-apollo false BAR BAR BAR)
                (let
                    (
                        (row:object (at 0 rows))
                        (dlk:string (at "dual-link-key" row))
                        (standard:string (at "standard-apollo" row))
                        (lane:string (at "consumer-lane" row))
                    )
                    (UDC_DualLinkView
                        dlk
                        standard
                        smart-apollo
                        (at "iz-active" row)
                        (UR_OwnerAccount standard)
                        (UR_OwnerAccount smart-apollo)
                        lane
                    )
                )
            )
        )
    )
    (defun URH_ListPythDaily:[object{PythiaLedgerV4.PYTHIA|S|PythDaily}] (from:integer to:integer)
        @doc "Bounded daily delta rows for charting (inclusive range; empty when invalid)."
        (if
            (fold (or) false
                [
                    (< from 1)
                    (< to from)
                    (> (- to from) PYTHIA|MAX-DAILY-RANGE)
                ]
            )
            []
            (map
                (lambda (d:integer) (UR_PythDay d))
                (enumerate from to)
            )
        )
    )
    (defun INFO_PYTHIA|DeployApiKey:object{OuronetInfoV4.ClientInfo}
        (
            patron:string
            owner-account:string
            apollo-account:string
            public:string
        )
        @doc "ClientInfo for TS01-C4 PYTHIA|C_DeployApiKey (500 STOA per half)."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (deploy-fee:decimal (UR_DeployPrice))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount owner-account))
                (kind:string
                    (if (UC_IsStandardApollo apollo-account) "Standard (₱.)" "Smart (Π.)")
                )
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Deploy {} Pythia Apollo half (unlinked)." [kind])
                    (format "Owner Ouronet account: {}." [sa])
                    (format "Native STOA deploy fee: {} per half (full price; Elite discounts do not apply)." [deploy-fee])
                    "Consumer lane is set at C_Link when both halves are paired."
                ]
                [(format "Pythia {} Apollo half registered (unlinked)." [kind])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_StoaCosts (UC_FeeDiscountAnchor) deploy-fee)
                []
            )
        )
    )
    (defun INFO_PYTHIA|Link:object{OuronetInfoV4.ClientInfo}
        (
            standard-apollo:string
            smart-apollo:string
            consumer-lane:string
        )
        @doc "ClientInfo for TS01-C4 PYTHIA|C_Link (inactive dual row; no fee)."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (dlk:string (UC_DualLinkKey standard-apollo smart-apollo))
                (std-owner:string (UR_OwnerAccount standard-apollo))
                (smt-owner:string (UR_OwnerAccount smart-apollo))
                (sa-std:string (ref-I|OURONET::OI|UC_ShortAccount std-owner))
                (sa-smt:string (ref-I|OURONET::OI|UC_ShortAccount smt-owner))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Link Standard {} to Smart {} for lane {} (inactive dual row)." [standard-apollo smart-apollo consumer-lane])
                    (format "Standard half owner: {}." [sa-std])
                    (format "Smart half owner: {}." [sa-smt])
                    (format "Dual link key: {}." [dlk])
                    "No STOA or IGNIS fee. Cronoton activates after off-chain proof."
                ]
                [(format "Pythia dual link {} created for lane {} (inactive)." [dlk consumer-lane])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_PYTHIA|RevokeLink:object{OuronetInfoV4.ClientInfo}
        (
            patron:string
            dual-link-key:string
        )
        @doc "ClientInfo for TS01-C4 PYTHIA|C_RevokeLink / A_RevokeLink (1 IGNIS)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (revoke-fee:decimal (UC_RevokeIgnisFee))
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (row:object{PYTHIA|S|DualLink} (UR_DLK|Data dual-link-key))
                (standard:string (at "standard-apollo" row))
                (smart:string (at "smart-apollo" row))
                (sa-std:string (ref-I|OURONET::OI|UC_ShortAccount (UR_OwnerAccount standard)))
                (sa-smt:string (ref-I|OURONET::OI|UC_ShortAccount (UR_OwnerAccount smart)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Revoke (deactivate) dual link {}." [dual-link-key])
                    (format "Standard half owner: {}." [sa-std])
                    (format "Smart half owner: {}." [sa-smt])
                    (format "IGNIS fee: {} (minimum unit)." [revoke-fee])
                    "Counterpart fields remain immutable; deploy fresh halves to re-pair."
                ]
                [(format "Pythia dual link {} deactivated." [dual-link-key])]
                (if is-ignis-zero
                    (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                    (ref-I|OURONET::OI|UDC_IgnisCosts patron revoke-fee)
                )
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_PYTHIA|UpdateDualConsumerLane:object{OuronetInfoV4.ClientInfo}
        (
            patron:string
            dual-link-key:string
            new-name:string
        )
        @doc "ClientInfo for TS01-C4 PYTHIA|C_UpdateDualConsumerLane."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (rename-fee:decimal (UR_RenamePrice))
                (row:object{PYTHIA|S|DualLink} (UR_DLK|Data dual-link-key))
                (standard:string (at "standard-apollo" row))
                (smart:string (at "smart-apollo" row))
                (sa-std:string (ref-I|OURONET::OI|UC_ShortAccount (UR_OwnerAccount standard)))
                (sa-smt:string (ref-I|OURONET::OI|UC_ShortAccount (UR_OwnerAccount smart)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Rename Pythia dual link consumer-lane to {}." [new-name])
                    (format "Dual link key: {}." [dual-link-key])
                    (format "Standard half owner: {}." [sa-std])
                    (format "Smart half owner: {}." [sa-smt])
                    (format "Native STOA rename fee: {} (full price; Elite discounts do not apply)." [rename-fee])
                ]
                [(format "Pythia dual link lane renamed to {}." [new-name])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_StoaCosts (UC_FeeDiscountAnchor) rename-fee)
                []
            )
        )
    )
    (defun UEV_FlushEntries:bool (entries:[object{PythiaLedgerV4.PYTHIA|S|PythFlushEntry}])
        @doc "Validate flush batch: fold over entries; pure bool (no enforce)."
        (fold
            (lambda (acc:bool entry:object{PythiaLedgerV4.PYTHIA|S|PythFlushEntry})
                (let
                    (
                        (day:integer (at "day" entry))
                        (pondus:decimal (at "pondus" entry))
                        (sealed-ok:bool
                            (if (UR_PythDailyExists day)
                                (= (at "iz-sealed" (UR_PythDay day)) false)
                                true
                            )
                        )
                        (entry-ok:bool
                            (fold (and) true
                                [
                                    (> day 0)
                                    (>= (at "petitions" entry) 0)
                                    (>= pondus 0.0)
                                    (= pondus (floor pondus 3))
                                    (>= (at "transactions" entry) 0)
                                    (>= (at "gas-reserved" entry) 0)
                                    (>= (at "failed-transactions" entry) 0)
                                    (>= (at "wasted-gas-reserved" entry) 0)
                                    sealed-ok
                                ]
                            )
                        )
                    )
                    (and acc entry-ok)
                )
            )
            true
            entries
        )
    )
    (defun UEV_ValidateCompositeDualLinkKey:bool (dual-link-key:string)
        @doc "Dual-link-key is 325 chars: valid ₱. standard + BAR + valid Π. smart."
        (let
            (
                (ref-U|DALOS:module{UtilityDalosGlyphsV3} U|DALOS)
                (standard:string (UC_DualLinkStandard dual-link-key))
                (smart:string (UC_DualLinkSmart dual-link-key))
                (sep:string (take (length BAR) (drop PYTHIA|APOLLO-LEN dual-link-key)))
            )
            (enforce (= (length dual-link-key) PYTHIA|DUAL-LINK-LEN) "Dual link key length must be 325")
            (enforce (= sep BAR) "Dual link key separator must be BAR")
            (and
                (ref-U|DALOS::GLYPH|UEV_ApolloAccountCheck standard false)
                (ref-U|DALOS::GLYPH|UEV_ApolloAccountCheck smart true)
            )
        )
    )
    (defun UEV_DualPairForLink
        (
            standard-apollo:string
            smart-apollo:string
        )
        @doc "Both halves deployed, unlinked, valid glyphs, dual row absent."
        (let 
            (
                (dlk:string (UC_DualLinkKey standard-apollo smart-apollo))
            )
            (UEV_ValidateCompositeDualLinkKey dlk)
            (enforce (= (UR_Counterpart standard-apollo) BAR) "Standard half is already linked")
            (enforce (= (UR_Counterpart smart-apollo) BAR) "Smart half is already linked")
            (enforce
                (= (try false (UR_DLK|Data dlk)) false)
                "Dual link row already exists for this pair"
            )
        )
    )
    (defun UEV_DualPairReadyForActivate
        (
            standard-apollo:string
            smart-apollo:string
        )
        @doc "Both halves exist and counterparts match (linked metadata present)."
        (let 
            (
                (dlk:string (UC_DualLinkKey standard-apollo smart-apollo))
            )
            (enforce (= (UR_Counterpart standard-apollo) smart-apollo) "Standard half not linked to Smart")
            (enforce (= (UR_Counterpart smart-apollo) standard-apollo) "Smart half not linked to Standard")
            dlk
        )
    )
    (defun WI_ApiKey:string
        (
            apollo-account:string
            row:object{PYTHIA|S|ApiKey}
        )
        @doc "Insert PYTHIA|T|ApiKeys full row (deploy only); stamps registered-at/updated-at from block time."
        (require-capability (SECURE))
        (let
            (
                (now:time (at "block-time" (chain-data)))
            )
            (insert PYTHIA|T|ApiKeys apollo-account
                (+ {"registered-at": now, "updated-at": now} row)
            )
        )
    )
    (defun WU_ApiKey|Counterpart:string (apollo-account:string counterpart:string)
        @doc "Set counterpart on PYTHIA|T|ApiKeys (link only; immutability enforced in event caps)."
        (require-capability (SECURE))
        (update PYTHIA|T|ApiKeys apollo-account
            { "counterpart": counterpart
            , "updated-at": (at "block-time" (chain-data))
            }
        )
    )
    (defun WI_DualLink:string
        (
            dual-link-key:string
            row:object{PYTHIA|S|DualLink}
        )
        @doc "Insert PYTHIA|T|DualLinks full row (C_Link inactive or A_Link create+active); stamps linked-at/updated-at."
        (require-capability (SECURE))
        (let
            (
                (now:time (at "block-time" (chain-data)))
            )
            (insert PYTHIA|T|DualLinks dual-link-key
                (+ {"linked-at": now, "updated-at": now} row)
            )
        )
    )
    (defun WU_DualLink|ConsumerLane:string (dual-link-key:string consumer-lane:string)
        @doc "Update consumer-lane on PYTHIA|T|DualLinks."
        (require-capability (SECURE))
        (update PYTHIA|T|DualLinks dual-link-key
            { "consumer-lane": consumer-lane
            , "updated-at": (at "block-time" (chain-data))
            }
        )
    )
    (defun WU_DualLink|IzActive:string (dual-link-key:string iz-active:bool)
        @doc "Update iz-active on PYTHIA|T|DualLinks."
        (require-capability (SECURE))
        (update PYTHIA|T|DualLinks dual-link-key
            { "iz-active": iz-active
            , "updated-at": (at "block-time" (chain-data))
            }
        )
    )
    (defun WW_Config:string (deploy-price:decimal rename-price:decimal)
        @doc "Upsert PYTHIA|T|Config full row (governance price updates)."
        (require-capability (SECURE))
        (write PYTHIA|T|Config PYTHIA|INFO
            {"deploy-price": deploy-price, "rename-price": rename-price}
        )
    )
    (defun WW_Revocation:string (revoked-at-height:integer)
        @doc "Upsert PYTHIA|T|Revocation block height anchor (set on each revoke)."
        (require-capability (SECURE))
        (write PYTHIA|T|Revocation PYTHIA|REVOCATION
            {"revoked-at-height": revoked-at-height}
        )
    )
    (defun WI_PythDaily:string
        (
            day:integer
            row:object{PythiaLedgerV4.PYTHIA|S|PythDaily}
        )
        @doc "Insert PYTHIA|T|PythDaily full row (first flush of calendar day only)."
        (require-capability (SECURE))
        (insert PYTHIA|T|PythDaily (UCk_PythDaily day) row)
    )
    (defun WU_PythDaily|Metrics:string
        (
            day:integer
            metrics:object{PythiaLedgerV4.PYTHIA|S|PythMetrics}
        )
        @doc "Replace same-day metrics snapshot (open day re-flush)."
        (require-capability (SECURE))
        (update PYTHIA|T|PythDaily (UCk_PythDaily day) {"metrics": metrics})
    )
    (defun WU_PythDaily|FlushedAt:string (day:integer flushed-at:time)
        @doc "Stamp latest flush time on the open calendar day row."
        (require-capability (SECURE))
        (update PYTHIA|T|PythDaily (UCk_PythDaily day) {"flushed-at": flushed-at})
    )
    (defun WU_PythDaily|IzSealed:string (day:integer iz-sealed:bool)
        @doc "Seal a calendar day when advancing to the next day."
        (require-capability (SECURE))
        (update PYTHIA|T|PythDaily (UCk_PythDaily day) {"iz-sealed": iz-sealed})
    )
    (defun WW_PythTotal:string (row:object{PythiaLedgerV4.PYTHIA|S|PythTotal})
        @doc "Upsert PYTHIA|T|PythTotal full row (A_Flush total-metrics + last-day)."
        (require-capability (SECURE))
        (write PYTHIA|T|PythTotal PYTHIA|STOACHAIN row)
    )
    (defun XI_RecordRevocationAtHeight:integer ()
        @doc "Record executing block height at revoke (fast-lane poll via UR_RevocationAtHeight)."
        (let
            (
                (bh:integer (at "block-height" (chain-data)))
            )
            (WW_Revocation bh)
            bh
        )
    )
    (defun XI_ApplyDualCounterparts:string
        (
            standard-apollo:string
            smart-apollo:string
        )
        @doc "Fill immutable counterpart fields on both Apollo halves."
        (WU_ApiKey|Counterpart standard-apollo smart-apollo)
        (WU_ApiKey|Counterpart smart-apollo standard-apollo)
        (format "Counterparts linked: {} <-> {}" [standard-apollo smart-apollo])
    )
    (defun XI_FlushPythLedger:string
        (entries:[object{PythiaLedgerV4.PYTHIA|S|PythFlushEntry}])
        @doc "Process batch entries; commit running total once (entries may land in any tx order)."
        (let
            (
                (now:time (at "block-time" (chain-data)))
                (tot:object{PythiaLedgerV4.PYTHIA|S|PythTotal} (UR_PythTotal))
                (init:object{PythiaLedgerV4.PYTHIA|S|PythFlushAcc} (UC_FlushAccFromTotal tot))
                (final:object{PythiaLedgerV4.PYTHIA|S|PythFlushAcc}
                    (fold
                        (lambda
                            (
                                acc:object{PythiaLedgerV4.PYTHIA|S|PythFlushAcc}
                                entry:object{PythiaLedgerV4.PYTHIA|S|PythFlushEntry}
                            )
                            (XI_1|ApplyOneFlushEntry acc entry now)
                        )
                        init
                        entries
                    )
                )
            )
            (WW_PythTotal
                (UDC_PythTotal
                    (at "total-metrics" final)
                    (at "last-day" final)
                )
            )
            (format "batch {} entries" [(length entries)])
        )
    )
    (defun XI_1|ApplyOneFlushEntry:object{PythiaLedgerV4.PYTHIA|S|PythFlushAcc}
        (
            acc:object{PythiaLedgerV4.PYTHIA|S|PythFlushAcc}
            entry:object{PythiaLedgerV4.PYTHIA|S|PythFlushEntry}
            now:time
        )
        @doc "Fold step: ADD entry metrics (gateway drain delta) onto day row + grand total; seal flag only."
        (let
            (
                (day:integer (at "day" entry))
                (iz-complete:bool (at "iz-complete" entry))
                (delta:object{PythiaLedgerV4.PYTHIA|S|PythMetrics}
                    (UC_FlushEntryMetrics entry)
                )
                (total-metrics:object{PythiaLedgerV4.PYTHIA|S|PythMetrics}
                    (at "total-metrics" acc)
                )
                (last-day:integer (at "last-day" acc))
                (next-last:integer (UC_MaxDay last-day day))
                (next-total:object{PythiaLedgerV4.PYTHIA|S|PythMetrics}
                    (UC_AddPythMetrics total-metrics delta)
                )
            )
            (if (UR_PythDailyExists day)
                (let
                    (
                        (old-row:object{PythiaLedgerV4.PYTHIA|S|PythDaily} (UR_PythDay day))
                        (day-metrics:object{PythiaLedgerV4.PYTHIA|S|PythMetrics}
                            (UC_AddPythMetrics (at "metrics" old-row) delta)
                        )
                    )
                    (WU_PythDaily|Metrics day day-metrics)
                    (WU_PythDaily|FlushedAt day now)
                    (if iz-complete (WU_PythDaily|IzSealed day true) true)
                    { "total-metrics": next-total
                    , "last-day": next-last }
                )
                (let
                    (
                        (_:string (WI_PythDaily day (UDC_PythDaily day now iz-complete delta)))
                    )
                    { "total-metrics": next-total
                    , "last-day": next-last }
                )
            )
        )
    )
    (defun A_LinkDualApiKey:string (patron:string executor:string standard-apollo:string smart-apollo:string)
        @doc "Cronoton create-or-activate (no fee): create active dual with auto PYTHIA-<hash12> lane, or flip inactive C_Link row to true. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the CRONOTON \
            \ KEYSET -- PYTHIA|CRONOTON enforce-guards it -- so there is no account anywhere in \
            \ the authority path and nothing for a binder to bind to. <executor> is therefore \
            \ proven DIRECTLY, and records which Ouronet account drove an automaton action that \
            \ the keyset alone cannot attribute. Both proofs are now required."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (let
            (
                (dlk:string (UC_DualLinkKey standard-apollo smart-apollo))
                (row-missing:bool (= (try false (UR_DLK|Data dlk)) false))
            )
            (with-capability (PYTHIA|A>LINK-DUAL standard-apollo smart-apollo)
                (if row-missing
                    (let
                        (
                            (lane:string (UC_AutonomousConsumerLane))
                        )
                        (XI_ApplyDualCounterparts standard-apollo smart-apollo)
                        (WI_DualLink dlk
                            (UDC_DLK|DualLink
                                standard-apollo smart-apollo lane true dlk
                            )
                        )
                        (format "Pythia dual link {} created+activated with lane {}" [dlk lane])
                    )
                    (let
                        (
                            (msg:string
                                (format "Pythia dual link {} activated" [dlk])
                            )
                        )
                        (WU_DualLink|IzActive dlk true)
                        msg
                    )
                )
            )
        )
    )
    (defun A_RevokeDualLink:string (patron:string executor:string dual-link-key:string)
        @doc "Cronoton revokes active dual link. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the CRONOTON \
            \ KEYSET -- PYTHIA|CRONOTON enforce-guards it -- so there is no account anywhere in \
            \ the authority path and nothing for a binder to bind to. <executor> is therefore \
            \ proven DIRECTLY, and records which Ouronet account drove an automaton action that \
            \ the keyset alone cannot attribute. Both proofs are now required."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (PYTHIA|A>REVOKE-DUAL dual-link-key)
            (WU_DualLink|IzActive dual-link-key false)
            (XI_RecordRevocationAtHeight)
        )
        (format "Pythia dual link {} revoked by Cronoton" [dual-link-key])
    )
    (defun A_UpdateDeployPrice:string (patron:string executor:string new-price:decimal)
@doc "Sets the Pythia DEPLOY price. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is GOV|PYTHIA_ADMIN, \
            \ a Demiurgoi keyset guard naming no account; <executor> is the ACTOR among its holders \
            \ and is proven by CAP_EnforceAccountOwnership. This function had NO @doc at all before \
            \ this turn -- one of two in the module -- so the price surface was undocumented as well \
            \ as unattributed."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (GOV|PYTHIA_ADMIN)
            (with-capability (SECURE)
                (WW_Config new-price (UR_RenamePrice))
            )
        )
        (format "Pythia deploy price set to {}" [new-price])
    )
    (defun A_UpdateRenamePrice:string (patron:string executor:string new-price:decimal)
@doc "Sets the Pythia RENAME price. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is GOV|PYTHIA_ADMIN, \
            \ a Demiurgoi keyset guard naming no account; <executor> is the ACTOR among its holders \
            \ and is proven by CAP_EnforceAccountOwnership. This function had NO @doc at all before \
            \ this turn -- one of two in the module -- so the price surface was undocumented as well \
            \ as unattributed."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (GOV|PYTHIA_ADMIN)
            (with-capability (SECURE)
                (WW_Config (UR_DeployPrice) new-price)
            )
        )
        (format "Pythia rename price set to {}" [new-price])
    )
    (defun A_Flush:string (patron:string executor:string entries:[object{PythiaLedgerV4.PYTHIA|S|PythFlushEntry}])
        @doc "Cronoton batch flush: each entry is a drain DELTA — ADD onto day row + grand total; iz-complete seals only. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the CRONOTON \
            \ KEYSET -- PYTHIA|CRONOTON enforce-guards it -- so there is no account anywhere in \
            \ the authority path and nothing for a binder to bind to. <executor> is therefore \
            \ proven DIRECTLY, and records which Ouronet account drove an automaton action that \
            \ the keyset alone cannot attribute. Both proofs are now required."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (PYTHIA|A>FLUSH entries)
            (XI_FlushPythLedger entries)
        )
        (format "Pythia ledger flushed {} day entries" [(length entries)])
    )
    (defun C_DeployApolloPythiaApiKey
        (
            patron:string
            executor:string
            apollo-account:string
            public:string
        )
        @doc "Owner deploys inert Apollo half (₱. or Π.). Fee in TS01-C4. \
            \ \
            \ A RENAME, not an addition (patron/executor canon 2.2, 2026-09-22): the old \
            \ <owner-account> was ALREADY the executor. PYTHIA|C>DEPLOY-API-KEY composes \
            \ PYTHIA|OWNER on it, which is CAP_EnforceAccountOwnership -- a PARAMETER, proven \
            \ directly. \
            \ \
            \ THIS IS THE FUNCTION THAT CREATES THE DERIVED ACCOUNT EVERY OTHER PYTHIA \
            \ ENTRYPOINT LATER READS. The value is written into the ApiKeys row and comes back \
            \ as (UR_OwnerAccount apollo-account), which is what PYTHIA|OWNER is composed on in \
            \ the three dual-link capabilities. So the one place the account is a parameter is \
            \ the place it is first recorded; everywhere after, it is a lookup, and the actor \
            \ went missing with it. That progression -- passed once, derived forever -- is the \
            \ mechanism behind HANDOFF 4g, visible end to end in one module."
        (P|UEV_IMC)
        (let
            (
                (kind:string (if (UC_IsStandardApollo apollo-account) "Standard" "Smart"))
            )
            (with-capability (PYTHIA|C>DEPLOY-API-KEY executor apollo-account public)
                (WI_ApiKey apollo-account
                    (UDC_AKY|ApiKey public BAR executor apollo-account)
                )
            )
        )
    )
    (defun C_LinkDualApiKey
        (
            executor:string
            standard-apollo:string
            smart-apollo:string
            consumer-lane:string
        )
        @doc "Both half-owners link deployed halves into inactive dual row with lane (no fee). \
            \ \
            \ PATRONLESS BY DESIGN, and it is the only client op in this module that is. Its \
            \ Talos wrapper PYTHIA|C_Link takes no patron and collects nothing, while all three \
            \ of its siblings charge. That is safe because it is BOUNDED, not because it is \
            \ cheap: linking needs two already-deployed Apollo halves at 500 native STOA each, \
            \ UEV_DualPairForLink refuses a half whose counterpart is set, and counterparts are \
            \ never cleared -- so the free call is one-shot per pair, forever. Pinned by \
            \ modules/PYTHIA.repl <<PYTHIA-LINK-ECON>>; if counterparts ever become clearable, \
            \ the patronless design stops being safe. \
            \ \
            \ The executor is bound by UEV_ExecutorIsHalfOwner inside PYTHIA|C>LINK-DUAL. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (let
            (
                (dlk:string (UC_DualLinkKey standard-apollo smart-apollo))
            )
            (with-capability (PYTHIA|C>LINK-DUAL executor standard-apollo smart-apollo consumer-lane)
                (XI_ApplyDualCounterparts standard-apollo smart-apollo)
                (WI_DualLink dlk
                    (UDC_DLK|DualLink
                        standard-apollo smart-apollo consumer-lane false dlk
                    )
                )
            )
        )
    )
    (defun C_RevokeDualLink (patron:string executor:string dual-link-key:string)
        @doc "Both half-owners revoke active dual link. Fee in TS01-C4 (IGNIS). \
            \ \
            \ HANDOFF 4g, in its two-signature form. The capability composes PYTHIA|OWNER TWICE, on \
            \ two accounts DERIVED from the link row -- (UR_OwnerAccount standard) and \
            \ (UR_OwnerAccount smart) -- so the authority is fully proven and the ACTOR is absent. \
            \ Two signatures say the operation was permitted; they do not say which side asked. \
            \ UEV_ExecutorIsHalfOwner, inside the capability, supplies that half as a DISJUNCTION. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (PYTHIA|C>REVOKE-DUAL executor dual-link-key)
            (WU_DualLink|IzActive dual-link-key false)
            (XI_RecordRevocationAtHeight)
        )
    )
    (defun C_UpdateDualConsumerLane
        (
            patron:string
            executor:string
            dual-link-key:string
            new-name:string
        )
        @doc "Both half-owners rename consumer-lane on dual link row. Fee in TS01-C4. \
            \ \
            \ HANDOFF 4g, in its two-signature form. The capability composes PYTHIA|OWNER TWICE, on \
            \ two accounts DERIVED from the link row -- (UR_OwnerAccount standard) and \
            \ (UR_OwnerAccount smart) -- so the authority is fully proven and the ACTOR is absent. \
            \ Two signatures say the operation was permitted; they do not say which side asked. \
            \ UEV_ExecutorIsHalfOwner, inside the capability, supplies that half as a DISJUNCTION. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (PYTHIA|C>UPDATE-DUAL-LANE executor dual-link-key new-name)
            (WU_DualLink|ConsumerLane dual-link-key new-name)
        )
    )
)

;; --- tables for 22_PYTHIA.pact (8 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table PYTHIA|T|ApiKeys)
;; (create-table PYTHIA|T|Config)
;; (create-table PYTHIA|T|DualLinks)
;; (create-table PYTHIA|T|Revocation)
;; (create-table PYTHIA|T|PythDaily)
;; (create-table PYTHIA|T|PythTotal)

;; ===== 1_SOVEREIGN/STAGE_01/3_Talos/01_TS01-A.pact =================
;; TalosStageOne_AdminV2: already deployed and unchanged -- see LIVE_INTERFACES

(module TS01-A GOV
    @doc "TALOS Stage 1 Administrator Functions \
        \ Contains All Administrator functions [DALOS BRD ORBR SWP]\
        \ Also contains Fueling Functions needed in all subsequent TALOS Modules"
    (implements OuronetPolicyV2)
    (implements TalosStageOne_AdminV2)
    (defconst GOV|MD_TS01-A                             (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|TS01-A_ADMIN)))
    (defcap GOV|TS01-A_ADMIN ()                         (enforce-guard GOV|MD_TS01-A))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|TS ()
        @doc "Talos Summoner Capability"
        true
    )
    (defcap P|TRG ()
        @doc "Talos Remote Governor Capability"
        true
    )
    (defcap P|ADMINISTRATIVE-SUMMONER ()
        (compose-capability (P|TS))
        (compose-capability (GOV|TS01-A_ADMIN))
    )
    (defcap P|GOVERNING-SUMMONER ()
        (compose-capability (P|TS))
        (compose-capability (P|TRG))
    )
    (defcap P|SECURE-SUMMONER ()
        (compose-capability (P|TS))
        (compose-capability (SECURE))
    )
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
        (with-capability (GOV|TS01-A_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|TS01-A_ADMIN)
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|TS01-A_ADMIN)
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
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
        (with-capability (GOV|TS01-A_ADMIN)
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
        @doc "Fix (audit finding #22L test-coverage sweep): ATS and ATSU were never \
            \ registered as permitted callers here (ATS was even bound - ref-P|ATS - \
            \ but never used), so any TS01-A admin function routing into either module \
            \ (e.g. ATS|AA_RemoveSecondary, ATS|A_KickStart) always failed P|UEV_IMC's \
            \ whitelist check - unconditionally, regardless of caller/key. Never caught \
            \ because those functions had zero test coverage. Every other Talos module's \
            \ own P|A_Define already registers into both ATS and ATSU; this just matches \
            \ that existing pattern."
        (let
            (
                (ref-P|DALOS:module{OuronetPolicyV2} DALOS)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (ref-P|BRD:module{OuronetPolicyV2} BRD)
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (ref-P|ATS:module{OuronetPolicyV2} ATS)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (ref-P|LIQUID:module{OuronetPolicyV2} LIQUID)
                (ref-P|ORBR:module{OuronetPolicyV2} OUROBOROS)
                (ref-P|SWP:module{OuronetPolicyV2} SWP)
                (mg:guard (create-capability-guard (P|TS)))
            )
            (ref-P|DALOS::P|A_Add
                "TS01-A|RemoteDalosGov"
                (create-capability-guard (P|TRG))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|ATS::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            (ref-P|LIQUID::P|A_AddIMP mg)
            (ref-P|ORBR::P|A_AddIMP mg)
            (ref-P|SWP::P|A_AddIMP mg)
        )
    )
    (defconst GASLESS-PATRON                            (URC_Gassless))
    (defcap SECURE ()
        true
    )
    (defun URC_Gassless ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|DALOS|SC_NAME)
        )
    )
    (defun XB_DynamicFuelSTOA ()
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (if (ref-DALOS::UR_AutoFuel)
                (with-capability (SECURE)
                    (XI_DirectFuelSTOA)
                )
                true
            )
        )
    )
    (defun XE_ConditionalFuelSTOA (condition:bool)
        (P|UEV_IMC)
        (if condition
            (with-capability (SECURE)
                (XB_DynamicFuelSTOA)
            )
            true
        )
    )
    (defun XI_DirectFuelSTOA ()
        (require-capability (SECURE))
        (let
            (
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
            )
            (with-capability (P|TS)
                (ref-ORBR::C_Fuel GASLESS-PATRON)
            )
        )
    )
    (defun DALOS|A_MigrateLiquidFunds:decimal (executor:string migration-target-stoa-account:string)
        @doc "Migrates Ouronet Gas Station Funds, to another stoa adress, \
        \ if needed due to a migration to a new namespace and new module code \
        \ Outputs the migrated amount"
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-DALOS::A_MigrateLiquidFunds GASLESS-PATRON executor migration-target-stoa-account)
            )
        )
    )
    (defun DALOS|A_ToggleOAPU (executor:string oapu:bool)
        @doc "Toggles the Ouroboros Autonomous Price Update to <oapu>"
        (with-capability (P|TS)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-DALOS::A_ToggleOAPU GASLESS-PATRON executor oapu)
                (if oapu
                    "Ouroboros Autonomous Price Update successfully turned ON"
                    "Ouroboros Autonomous Price Update successfully turned OFF"
                )
            )
        )
    )
    (defun DALOS|A_ToggleGAP (executor:string gap:bool)
        @doc "Toggles the Global administrative Pause, the GAP, to <toggle>"
        (with-capability (P|TS)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-DALOS::A_ToggleGAP GASLESS-PATRON executor gap)
                (if gap
                    "Global Administrative Pause successfully turned ON"
                    "Global Administrative Pause successfully turned OFF"
                )
            )
        )
    )
    (defun DALOS|A_DeploySmartAccount (executor:string guard:guard stoa:string sovereign:string public:string)
        @doc "Deploys a Smart Ouronet Account in Administrator Mode, without collection STOA. \
            \ \
            \ Executor: SELF-PROVING, the base case of the attribution rule (owner ruling, \
            \ 2026-09-21). The executor IS the account being created, so its ownership cannot be \
            \ read from a table -- there is no row yet. It does not need to be. The <guard> the \
            \ account will be governed by travels in the same call, and \
            \ DALOS|C>DEPLOY-SMART-OURONET-ACCOUNT enforces it through U|G::UEV_Any -- an \
            \ enforce-ONE over [guard, (create-capability-guard (GOV))] -- FIRST, before the glyph \
            \ and format checks. Same proof UEV_SmartAccOwn performs on an existing account, same \
            \ key; the guard is supplied in the call because at creation there is nowhere else it \
            \ could come from. The second list element is the governance door genesis uses to \
            \ make the first account. \
            \ \
            \ That the UEV_Any runs FIRST is not incidental -- it is what makes the proof a proof \
            \ rather than a check some other refusal could shadow -- and it is pinned by \
            \ <<DALOS-G4b>>, which pairs a held guard (format refusal) against an unheld one \
            \ (guard refusal). \
            \ (patron/executor canon 2.2; route named here because check 7 requires it to be, and \
            \ found it missing at 01_TS01-A's own turn, 2026-09-22.)"
        (with-capability (P|TS)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-DALOS::A_DeploySmartAccount executor guard stoa sovereign public)
                (format "Succesfuly deployed Smart Account {} in Admin Mode!" [sa])
            )
        )
    )
    (defun DALOS|A_DeployStandardAccount (executor:string guard:guard stoa:string public:string)
        @doc "Deploys a Standard Ouronet Account in Administrator Mode, without collection STOA. \
            \ \
            \ Executor: SELF-PROVING, the base case of the attribution rule (owner ruling, \
            \ 2026-09-21). The executor IS the account being created, so its ownership cannot be \
            \ read from a table -- there is no row yet. It does not need to be. The <guard> the \
            \ account will be governed by travels in the same call, and \
            \ DALOS|C>DEPLOY-STANDARD-OURONET-ACCOUNT enforces it through U|G::UEV_Any -- an \
            \ enforce-ONE over [guard, (create-capability-guard (GOV))] -- FIRST, before the glyph \
            \ and format checks. Same proof UEV_StandardAccOwn performs on an existing account, same \
            \ key; the guard is supplied in the call because at creation there is nowhere else it \
            \ could come from. The second list element is the governance door genesis uses to \
            \ make the first account. \
            \ \
            \ That the UEV_Any runs FIRST is not incidental -- it is what makes the proof a proof \
            \ rather than a check some other refusal could shadow -- and it is pinned by \
            \ <<DALOS-G4b>>, which pairs a held guard (format refusal) against an unheld one \
            \ (guard refusal). \
            \ (patron/executor canon 2.2; route named here because check 7 requires it to be, and \
            \ found it missing at 01_TS01-A's own turn, 2026-09-22.)"
        (with-capability (P|TS)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-DALOS::A_DeployStandardAccount executor guard stoa public)
                (format "Succesfuly deployed Standard Account {} in Admin Mode!" [sa])
            )
        )
    )
    (defun DALOS|A_AccountCreationStoaToggle (executor:string toggle:bool)
        @doc "ADMIN: switch STOA collection on Ouronet ACCOUNT CREATION on/off, INDEPENDENTLY \
            \ of the global STOA switch (DALOS|A_IgnisToggle native=true). OFF — the default — \
            \ keeps onboarding free while global STOA collection is ON. Admin op, so this \
            \ entrypoint is itself IGNIS+STOA exempt."
        (with-capability (P|TS)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-DALOS::A_ToggleAccountCreationStoa GASLESS-PATRON executor toggle)
                (if toggle
                    "Account-Creation STOA Collection succesfully turned ON"
                    "Account-Creation STOA Collection succesfully turned OFF"
                )
            )
        )
    )
    (defun DALOS|A_IgnisToggle (executor:string native:bool toggle:bool)
        @doc "Toggles Ouronet Gas Collection \
        \ <native> true is STOA Collection for Specific Usage Actions \
        \ <native> false is IGNIS Collection for Client Functions"
        (with-capability (P|TS)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-DALOS::A_ToggleGasCollection GASLESS-PATRON executor native toggle)
                (if native
                    (if toggle
                        "STOA Collection succesfully turned ON"
                        "STOA Collection succesfully turned OFF"
                    )
                    (if toggle
                        "IGNIS Collection succesfully turned ON"
                        "IGNIS Collection succesfully turned OFF"
                    )
                )
            )
        )
    )
    (defun DALOS|A_SetIgnisSourcePrice (executor:string price:decimal)
        @doc "Sets OUROBOROS Price in $. Used in Compresion and Sublimation"
        (with-capability (P|TS)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-DALOS::A_SetIgnisSourcePrice GASLESS-PATRON executor price)
                (format "Succesfuly set IGNIS price to {}" [price])
            )
        )
    )
    (defun DALOS|A_SetAutoFueling (executor:string toggle:bool)
        @doc "Sets Automatic fueling of Collected STOA for the Increase of the <StoaLiquindex>"
        (with-capability (P|TS)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-DALOS::A_SetAutoFueling GASLESS-PATRON executor toggle)
                (if toggle
                    "LiquidStaking Autofueling successfully turned ON"
                    "LiquidStaking Autofueling successfully turned OFF"
                )
            )
        )
    )
    (defun DALOS|A_UpdatePublicKey (executor:string new-public:string)
        @doc "Updates Public Key; To be used only as failsafe by the Admin"
        (with-capability (P|TS)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-DALOS::A_UpdatePublicKey GASLESS-PATRON executor new-public)
                (format "Public Key for Account {} successfully updated!" [sa])
            )
        )
    )
    (defun DALOS|A_UpdateUsagePrice (executor:string action:string new-price:decimal)
        @doc "Updates specific Usage Price in STOA"
        (with-capability (P|TS)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                )
                (ref-DALOS::A_UpdateUsagePrice GASLESS-PATRON executor action new-price)
                (format "Price for Action {} successfully updated with {}" [action new-price])
            )
        )
    )
    (defun BRD|A_Live (executor:string entity-id:string)
        @doc "Sets <pending-branding> for an <entity-id> to <live-branding>, reseting <pending-branding> data \
            \ Resetting <pending-branding> data does not reset its last 3 keys \
            \ Can only be done by Branding Administrator"
        (with-capability (P|TS)
            (let
                (
                    (ref-BRD:module{BrandingV3} BRD)
                )
                (ref-BRD::A_Live GASLESS-PATRON executor entity-id)
            )
        )
    )
    (defun BRD|A_SetFlag (executor:string entity-id:string flag:integer)
        @doc "Forcibly (in administrator mode) sets a Branding Flag for <entity-id> \
            \ <0> Flag = Golden Flag        Premium Flag reserved for Demiourgos Entity IDs \
            \ <1> Flag = Blue Flag          Premium Flag for Entity IDs (non-Demiourgos); \
            \                               Premium Flags are paid live branded Entity-IDs that are not labeled as problematic \
            \                               Paid live branded Entity IDs can still be flaged Red by the Branding Administrator \
            \ <2> Flag = Green Flag         Standard Flag for Entity IDs (non-Demiourgos) that have their Branding set to Live \
            \ <3> Flag = Gray Flag          Default Flag for newly-issued Entity-IDs (non-Demiourgos) that dont have their Branding Live yet \
            \ <4> Flag = Red Flag           Problem Flag for Entity IDs, marking potential dangerous or scam Entity IDs"
        (with-capability (P|TS)
            (let
                (
                    (ref-BRD:module{BrandingV3} BRD)
                )
                (ref-BRD::A_SetFlag GASLESS-PATRON executor entity-id flag)
            )
        )
    )
    (defun DPTF|A_UpdateTreasuryDispoParameters (executor:string type:integer tdp:decimal tds:decimal)
        @doc "Updates Treasury Dispo Parameters, that dictate how much OURO Debt the Treasury can incurr \
            \ Type can only be 0 1 2 3 \
            \ Type 0 = No Treasury Dispo \
            \ Type 1 = Maximum Dispo equal to Total Supply \
            \ Type 2 = Promile Based Dispo; A <tdp> value of 320.0 means up to 32% of Total Supply can be overspent\
            \ Type 3 = Absolute Value Dispo in Thousands; A <tds> value of 250.0 means up to 250 Thousands can be overspent"
        (with-capability (P|TS)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                )
                (ref-DPTF::A_UpdateTreasury GASLESS-PATRON executor type tdp tds)
            )
        )
    )
    (defun DPTF|A_WipeTreasuryDebt (executor:string)
        @doc "Wipes all Treasury Debt, increasing OURO supply by the Debt Amount, \
            \ and setting Treasury Dispo Parameters to neutral (no overspend capability)"
        (with-capability (P|TS)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                )
                (ref-DPTF::A_WipeTreasuryDebt GASLESS-PATRON executor)
            )
        )
    )
    (defun DPTF|A_WipeTreasuryDebtPartial (executor:string debt-to-be-wiped:decimal)
        @doc "Wipes all partialy the Treasury Debt, increasing OURO supply by the <debt-to-be-wiped> amount \
        \ Treasury Dispo Parameters are left as they are, this function simply wipe a part of the Treasury Debt through mint."
        (with-capability (P|TS)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                )
                (ref-DPTF::A_WipeTreasuryDebtPartial GASLESS-PATRON executor debt-to-be-wiped)
            )
        )
    )
    (defun DPTF|A_DeployAccount (patron:string executor:string executee:string id:string)
        @doc "Administrative variant of DPTF|C_DeployAccount (TS01-C1) - deploys a DPTF \
            \ Account for <account> with no ownership check on <account>. For \
            \ system/infrastructure account setup only (a smart account governed by \
            \ another module, e.g. a pool/vault/dispenser account), where the caller \
            \ legitimately cannot hold <account>'s own guard. End-user self-service \
            \ activation must use the ownership-gated DPTF|C_DeployAccount instead. \
            \ ONLY THE ADMIN may deploy for someone else (owner, 2026-09-21); the absence of an \
            \ ownership check on <account> is the entire reason this door exists, and \
            \ P|ADMINISTRATIVE-SUMMONER is what confines it. \
            \ Wraps XB_DeployAccount -- the core was reclassified out of the C_ band, since it \
            \ builds no cumulator and was called from inside its own module. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the admin keyset, \
            \ composed as P|ADMINISTRATIVE-SUMMONER, which names no account; <executor> is the ACTOR \
            \ among its holders and is proven HERE by CAP_EnforceAccountOwnership, because the core \
            \ this forwards to is an XB_ outside the canon and proves nothing about any caller. \
            \ \
            \ <account> became <executee>: it is the account the deployment is BESTOWED UPON, and \
            \ this variant exists PRECISELY so that no ownership check runs on it. It satisfies the \
            \ executee test exactly -- acted upon, needing no signature -- and calling it the \
            \ executor would have named the beneficiary as the actor on the one door in the system \
            \ built to let somebody else act for them. \
            \ \
            \ THIS WRAPPER KEEPS ITS PATRON. The rule that a Talos A_ has none is a statement about \
            \ GASLESS ops -- the blessed path supplying GASLESS-PATRON -- not about admin ops. This \
            \ one ends in XE_CollectIgnis on a real patron, so it has all three."
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-DALOS::CAP_EnforceAccountOwnership executor)
                (ref-DPTF::XBv_DeployAccount id executee)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::URCi_DeployAccount executee)
                )
                (format "DPTF {} added to {} Ouronet Account succesfully! (admin)" [id sa])
            )
        )
    )
    (defun DPOF|A_DeployAccount (patron:string executor:string executee:string id:string)
        @doc "Administrative variant of DPOF|C_DeployAccount (TS01-C1) - deploys a DPOF \
            \ Account for <account> with no ownership check on <account>. For \
            \ system/infrastructure account setup only (a smart account governed by \
            \ another module, e.g. a pool/vault/dispenser account), where the caller \
            \ legitimately cannot hold <account>'s own guard. End-user self-service \
            \ activation must use the ownership-gated DPOF|C_DeployAccount instead. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the admin keyset, \
            \ composed as P|ADMINISTRATIVE-SUMMONER, which names no account; <executor> is the ACTOR \
            \ among its holders and is proven HERE by CAP_EnforceAccountOwnership, because the core \
            \ this forwards to is an XB_ outside the canon and proves nothing about any caller. \
            \ \
            \ <account> became <executee>: it is the account the deployment is BESTOWED UPON, and \
            \ this variant exists PRECISELY so that no ownership check runs on it. It satisfies the \
            \ executee test exactly -- acted upon, needing no signature -- and calling it the \
            \ executor would have named the beneficiary as the actor on the one door in the system \
            \ built to let somebody else act for them. \
            \ \
            \ THIS WRAPPER KEEPS ITS PATRON. The rule that a Talos A_ has none is a statement about \
            \ GASLESS ops -- the blessed path supplying GASLESS-PATRON -- not about admin ops. This \
            \ one ends in XE_CollectIgnis on a real patron, so it has all three."
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-DALOS::CAP_EnforceAccountOwnership executor)
                (ref-DPOF::XBv_DeployAccount id executee)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::URCi_DeployAccount executee)
                )
                (format "Succesfully deployed a New DPOF Account for DPOF {} on Ouronet Account {} (admin)" [id sa])
            )
        )
    )
    (defun ATS|AA_RemoveSecondary (patron:string executor:string ats:string reward-token:string accounts-with-ats-data:[string])
        @doc "Administrative Variant, queries <accounts-with-ats-data> via <DPTF-DPOF-ATS|UR_FilterKeysForInfo>"
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::AA_RemoveSecondary patron executor ats reward-token accounts-with-ats-data)
                )
            )
        )
    )
    (defun ATS|A_KickStart (executor:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        @doc "Administrative Variant (audit finding #11M / M2): forgoes pool ownership \
            \ for module governance, with no upper bound on the resulting KickStart \
            \ index (still subject to the shared 0.1 floor) - for legitimate ratios \
            \ above the owner-facing ATS|C_KickStart's 100.0 ceiling."
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                )
                (ref-IGNIS::XE_CollectIgnis GASLESS-PATRON
                    (ref-ATSU::A_KickStart GASLESS-PATRON executor ats rt-amounts rbt-request-amount)
                )
            )
        )
    )
    (defun LIQUID|A_MigrateLiquidFunds:decimal (executor:string migration-target-stoa-account:string)
        @doc "Migrates Stoa Liquid Staking STOA Funds, to another stoa adress, \
        \ if needed due to a migration to a new namespace and new module code \
        \ Outputs the migrated amount"
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                )
                (ref-LIQUID::A_MigrateLiquidFunds GASLESS-PATRON executor migration-target-stoa-account)
            )
        )
    )
    (defun ORBR|A_Fuel (executor:string)
        @doc "Uses up all collected Native STOA on the Ouroboros Account, wraps it, and fuels the Stoa Liquid Index \
            \ Transaction fee must be paid for by the Ouronet Gas Station, so that all available balance may be used. \
            \ Is Part of all the Functions that collect native STOA as fee, \
            \ boosting the STOA Liquid Index, from 40% of the collected STOA \
            \ As Stand-Alone Function, can only be used by the Admin. \
            \ In normal condition, there is no need for using it on itself, as all collected STOA is automatically used up \
            \ by implementing this function at the end of those funtions that collect the STOA. \
            \ Dalos-Patron is the only gass"
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (with-capability (SECURE)
                (XI_DirectFuelSTOA)
            )
        )
    )
    (defun SWP|A_UpdatePrincipal (executor:string principal:string add-or-remove:bool)
        @doc "Adds <principal> (while under the 7 maximum) or removes it (while at \
        \ least 2 would remain defined, and <principal> isn't a 'major' principal \
        \ — #65eL). A principal is a token that must exist once in every W or P \
        \ Swpiar, on the first position. Also, the S Pools, must have at least \
        \ one Token dtied directly to a principal Token. SWPT's storage is \
        \ principal-agnostic (#21H), so removal of a minor principal is safe — it \
        \ only affects future pool-issuance principal-anchoring validation, never \
        \ existing routing. A major principal (currently a member of the \
        \ primordial pool — always OURO/WSTOA/SSTOA in practice) can never be removed \
        \ this way; retiring one requires redefining the primordial pool itself \
        \ (SWP|A_DefinePrimordialPool). SWP|A_RotatePrincipal remains available as \
        \ an atomic, count-preserving alternative for minor principals — it never \
        \ touches the floor or cap, but is equally blocked from rotating a major \
        \ principal away."
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-SWP::A_UpdatePrincipal GASLESS-PATRON executor principal add-or-remove)
            )
        )
    )
    (defun SWP|A_RotatePrincipal (executor:string old:string new:string)
        @doc "Atomically replaces principal <old> with <new> in one step, without \
        \ touching the 2-minimum floor or 7-maximum cap. Safe with respect to \
        \ SWPT's routing graph (#21H fix): SWPT's storage is principal-agnostic, \
        \ so this never orphans anything there — the only effect is on future \
        \ pool-issuance principal-anchoring validation. Rejects rotating a \
        \ principal into itself, rejects <new> already being a principal, and \
        \ rejects <old> being a 'major' principal (currently a member of the \
        \ primordial pool — always OURO/WSTOA/SSTOA in practice, #65eL) — majors are \
        \ fixed, retirable only by redefining the primordial pool itself \
        \ (SWP|A_DefinePrimordialPool)."
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-SWP::A_RotatePrincipal GASLESS-PATRON executor old new)
            )
        )
    )
    (defun SWP|A_UpdateLimit (executor:string limit:decimal spawn:bool)
        @doc "Updates either the <spawn-limit> or <inactive-limit> for the SWP Module \
        \ The <spawn-limit> is the minimum number in STOA that a pool must be created with, in order to be opened for swap \
        \ The <inactive-limit> is the minimum number in STOA as total pool liquidity value, that trigger autonomic disable of the swap mechanism"
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-SWP::A_UpdateLimit GASLESS-PATRON executor limit spawn)
            )
        )
    )
    (defun SWP|A_UpdateLiquidBoost (executor:string new-boost-variable:bool)
        @doc "Updates Liquid Boost switch. When set to true, every swap is set to pump the Index for Stoa Liquid Staking"
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-SWP::A_UpdateLiquidBoost GASLESS-PATRON executor new-boost-variable)
            )
        )
    )
    (defun SWP|A_DefinePrimordialPool (executor:string primordial-pool:string)
        @doc "Updates the Primordial Pool"
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-SWP::A_DefinePrimordialPool GASLESS-PATRON executor primordial-pool)
            )
        )
    )
    (defun SWP|A_ToggleAsymetricLiquidityAddition (executor:string toggle:bool)
        @doc "Updates the Primordial Pool"
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-SWP:module{SwapperV5} SWP)
                )
                (ref-SWP::A_ToggleAsymetricLiquidityAddition GASLESS-PATRON executor toggle)
            )
        )
    )
)

;; --- tables for 01_TS01-A.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

