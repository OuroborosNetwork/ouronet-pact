;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 17 of 23
;; This is STEP 17 of 24 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-16 must have run first, including the init steps between deploys.
;; 3 source file(s), 474,738 gas measured in the REPL gas model, 320,140 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact
;;
;; TOTAL: 0 interface(s), 3 module(s), 11 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact
;;      module     AQP-VCT
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact
;;      module     MTX-AQP
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact
;;      module     AQP-DSA
;;      table      P|T
;;      table      P|MT
;;      table      DSA|T|Template
;;      table      DSA|T|Agency
;;      table      DSA|T|OracleAuth
;;      table      DSA|T|OperatorAgency
;;      table      DSA|T|AgencyAdmin
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact ==============
;; AcquisitionVacateV12: already deployed and unchanged -- see LIVE_INTERFACES

(module AQP-VCT GOV
    @doc "Sovereign vacate module that unwinds an AQP pool by returning every staked \
        \ position to owners. Works over slice-payload/plan and per-leg inventory/lane \
        \ schemas to batch-drain TF/OF/SF/NF stakes in gas-bounded slices. Provides \
        \ XB_Vacate per-fungibility leg writers, the CC_FullVacate paginated drain, and \
        \ owner-gated C_AbortVacate / C_FinalizeVacate; finalize requires the pool empty and \
        \ nukes the employed scores' totals via AQP-SCORE."
    (implements OuronetPolicyV2)
    (implements AcquisitionVacateV12)
    (defconst GOV|MD_VCT (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV () (compose-capability (GOV|VCT_ADMIN)))
    (defcap GOV|VCT_ADMIN () (enforce-guard GOV|MD_VCT))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})                          
    (deftable P|MT:{OuronetPolicyV2.P|MS})                        
    (defcap P|VCT|CALLER ()
        true
    )
    (defcap P|VCT|REMOTE-GOV ()
        @doc "Remote governor for AQP|SC_NAME vault-send (registered on AQP-POOL policy table)."
        true
    )
    (defcap P|VCT|RECIPE ()
        @doc "Vacate custody recipe: TFT/DPOF/DPDC-T transfer (P|VCT|CALLER), AQP|SC_NAME vault-send \
            \ (P|VCT|REMOTE-GOV), cross-module AQP/FVT/SCR writes (SECURE). Composed by all VCT|C>*VACATE* caps."
        (compose-capability (P|VCT|CALLER))
        (compose-capability (P|VCT|REMOTE-GOV))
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
        (with-capability (GOV|VCT_ADMIN)
            (write P|T policy-name {"policy" : policy-guard})
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|VCT_ADMIN)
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
        (with-capability (GOV|VCT_ADMIN)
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
        (with-capability (GOV|VCT_ADMIN)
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
        @doc "Post-deploy: VCT SECURE on AQP-SCORE + AQP-POOL + AQP-FVT IMP; P|VCT|CALLER on TFT/DPOF/DPDC-T; VCT|RemoteAqpGov on AQP-POOL."
        (let
            (
                (ref-P|SCR:module{OuronetPolicyV2} AQP-SCORE)
                (ref-P|AQP:module{OuronetPolicyV2} AQP-POOL)
                (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                (ref-P|RPS:module{OuronetPolicyV2} RPS)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (ref-P|DPDC-T:module{OuronetPolicyV2} DPDC-T)
                (dg:guard (create-capability-guard (SECURE)))
                (mg:guard (create-capability-guard (P|VCT|CALLER)))
                (rg:guard (create-capability-guard (P|VCT|REMOTE-GOV)))
            )
            (ref-P|SCR::P|A_AddIMP dg)
            (ref-P|AQP::P|A_AddIMP dg)
            (ref-P|FVT::P|A_AddIMP dg)
            (ref-P|RPS::P|A_AddIMP dg)
            (ref-P|AQP::P|A_Add "VCT|RemoteAqpGov" rg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|DPDC-T::P|A_AddIMP mg)
        )
    )
    (defconst BAR (CT_Bar))
    (defconst AQP|SC_NAME (CT_AqpScName))
    (defconst VACATE-KIND-TF 1)
    (defconst VACATE-KIND-OF 2)
    (defconst VACATE-KIND-DPSF 3)
    (defconst VACATE-KIND-DPNF 4)
    (defconst VACATE-FULL-MAX-LEGS 128)
    (defconst VACATE-FULL-MAX-NONCES 512)
    (defconst VACATE-GAS-MAX-TF 24)                     
    (defconst VACATE-GAS-MAX-OF 33)                     
    (defconst VACATE-GAS-MAX-DPSF 29)
    (defconst VACATE-GAS-MAX-DPNF 30)
    (defconst VACATE-GAS-BUDGET 2000000)
    (defconst VACATE-GAS-PER-BEN 75000)
    (defconst VACATE-GAS-PER-POS 4000)
    (defcap SECURE () true)
    (defcap VCT|C>TRUE-FUNGIBLE-VACATE
        (
            pool-id:string
            dptf-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            amounts:[decimal]
        )
        @doc "Authorizes a true-fungible vacate batch on <pool-id>/<dptf-id>: validates pool class, asset match, \
            \ per-tx gas bound on the parallel owner/beneficiary/amount arrays, and that every (owner,beneficiary) \
            \ leg is actually staked for the given amount. Enforces pool-owner ownership, that the DPTF stake is \
            \ not reserved, and composes the P|VCT|RECIPE recipe capability for the XB write."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (class-ok:bool (ref-AQP::URC_StakeTrueFungiblePoolClassOk pool-id))
                (asset-ok:bool (ref-AQP::URC_StakeTrueFungibleDptfMatchesPool pool-id dptf-id))
                (gas-ok:bool (URC_TfOwnerArraysGasOk owner-ids beneficiary-ids amounts))
                (legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}]
                    (UC_TfLegsFromParallelArrays owner-ids beneficiary-ids amounts))
                (owners-ok:bool (URC_VacateTfLegsOk pool-id dptf-id legs))
            )
            (enforce (fold (and) true [class-ok asset-ok gas-ok owners-ok]) "Invalid TF vacate cap input")
            (CAP_VctVacatePoolOwner pool-id)
            (UEV_TrueFungibleStakeNotReserved dptf-id)
            (compose-capability (P|VCT|RECIPE))
        )
    )
    (defcap VCT|C>ORTO-FUNGIBLE-VACATE-BATCH
        (
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            nonce-amounts-array:[[decimal]]
        )
        @doc "Authorizes an orto-fungible vacate batch on <pool-id>/<dpof-id>: validates asset match, the per-tx \
            \ gas bound on the owner/beneficiary/nonce arrays, and that every per-owner nonce row is actually \
            \ staked for the given amounts. Enforces pool-owner ownership and composes the P|VCT|RECIPE recipe \
            \ capability for the XB write. \
            \ NO FLAT NONCE CEILING -- the batch is as large as the gas bound admits, which is the only thing \
            \ actually scarce; the former 64-nonce cap bound before that bound did and is gone (2026-11-02)."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (asset-ok:bool (ref-AQP::URC_StakeOrtoFungibleDpofMatchesPool pool-id dpof-id))
                (gas-ok:bool (URC_BatchOwnerArraysGasOk owner-ids beneficiary-ids nonces-array VACATE-GAS-MAX-OF))
                (legs-ok:bool
                    (URC_VacateOrtoLegsOk pool-id dpof-id owner-ids beneficiary-ids nonces-array nonce-amounts-array))
            )
            (enforce (fold (and) true [asset-ok gas-ok legs-ok]) "Invalid OF vacate batch")
            (CAP_VctVacatePoolOwner pool-id)
            (compose-capability (P|VCT|RECIPE))
        )
    )
    (defcap VCT|C>COLLECTABLE-VACATE-BATCH
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        @doc "Authorizes a collectable (SF/NF) vacate batch on <pool-id>/<collectable-id> (<son> = set vs \
            \ non-set): validates pool class, asset match, the per-tx gas bound, and that every per-owner nonce \
            \ row is actually staked for the given amounts. Enforces pool-owner ownership and composes the \
            \ P|VCT|RECIPE recipe capability for the XB write. \
            \ THE `gas-max` ARGUMENT IS VESTIGIAL -- URC_BatchOwnerArraysGasOk ignores it and applies the \
            \ beneficiary-aware model instead; it is still passed only to keep that signature stable. And there \
            \ is no flat nonce ceiling: the 64-nonce cap that bound before the gas bound did is gone (2026-11-02)."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (class-ok:bool (ref-AQP::URC_StakeCollectablePoolClassOk pool-id son))
                (asset-ok:bool (ref-AQP::URC_StakeCollectableMatchesPool pool-id collectable-id))
                (gas-max:integer
                    (if son VACATE-GAS-MAX-DPSF VACATE-GAS-MAX-DPNF)
                )
                (gas-ok:bool (URC_BatchOwnerArraysGasOk owner-ids beneficiary-ids nonces-array gas-max))
                (legs-ok:bool
                    (URC_VacateCollectableLegsOk pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array))
            )
            (enforce (fold (and) true [class-ok asset-ok gas-ok legs-ok]) "Invalid collectable vacate batch")
            (CAP_VctVacatePoolOwner pool-id)
            (compose-capability (P|VCT|RECIPE))
        )
    )
    (defcap VCT|C>LEGS-TRUE-FUNGIBLE-VACATE
        (
            pool-id:string
            dptf-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            amounts:[decimal]
            finalize:bool
        )
        @doc "Master: stateless TF legs batch (+ optional finalize). Composes batch validation + SECURE."
        @event
        (compose-capability
            (VCT|C>TRUE-FUNGIBLE-VACATE pool-id dptf-id owner-ids beneficiary-ids amounts)
        )
        (compose-capability (SECURE))
    )
    (defcap VCT|C>LEGS-ORTO-FUNGIBLE-VACATE
        (
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            nonce-amounts-array:[[decimal]]
            finalize:bool
        )
        @doc "Master: stateless OF legs batch (+ optional finalize)."
        @event
        (compose-capability
            (VCT|C>ORTO-FUNGIBLE-VACATE-BATCH
                pool-id dpof-id owner-ids beneficiary-ids nonces-array nonce-amounts-array
            )
        )
        (compose-capability (SECURE))
    )
    (defcap VCT|C>LEGS-COLLECTABLE-VACATE
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
            finalize:bool
        )
        @doc "Master: stateless DPSF/DPNF legs batch (+ optional finalize)."
        @event
        (compose-capability
            (VCT|C>COLLECTABLE-VACATE-BATCH
                pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array
            )
        )
        (compose-capability (SECURE))
    )
    (defcap VCT|C>ABORT-VACATE-POOL
        (executor:string pool-id:string)
        @doc "Clear vacate-in-progress on pool; stake stays disabled. \
            \ <executor> is BOUND to the derived pool owner beside the key check -- HANDOFF 4g."
        @event
        (CAP_VctVacatePoolOwner pool-id)
        (UEV_ExecutorIzVacatePoolOwner executor pool-id)
        (compose-capability (SECURE))
    )
    (defcap VCT|C>FINALIZE-VACATE (executor:string pool-id:string)
        @doc "Vacate-v2 finalize (nuke) master cap. All validation here, not in the body: the tx sender must own \
            \ the pool (CAP_VctVacatePoolOwner), a vacate must be in progress, AND the pool must be fully drained \
            \ (URC_PoolFullyVacated — nns==0, so every position is out and every beneficiary was already settled \
            \ during the drain). Composes SECURE for the pool re-enable + FVT unfreeze; the per-score nuke goes \
            \ through SCORE's own IMC-gated XE_NukeScoreForVacate."
        @event
        (CAP_VctVacatePoolOwner pool-id)
        (UEV_ExecutorIzVacatePoolOwner executor pool-id)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (enforce (ref-AQP::UR_AQP|PoolVacateInProgress pool-id) "Finalize: no vacate in progress on this pool")
            (enforce (URC_PoolFullyVacated pool-id) "Finalize: pool not fully drained (nns != 0)")
        )
        (compose-capability (SECURE))
    )
    (defcap VCT|C>VACATE (executor:string pool-id:string)
        @doc "Master AGNOSTIC vacate cap (rehaul). Class-agnostic: the new vacate reads the pool's staker legs \
            \ ON-CHAIN (no UI-supplied arrays to tamper/validate), so this gates the pool OWNER, ENFORCES the pool's \
            \ aqp-class is a known class (0-4) — all validation lives here, not in the function body — and composes \
            \ SECURE + P|VCT|RECIPE. Used by the single-tx dispatcher CC_FullVacate and the per-kind XB_Vacate* \
            \ wrappers; the per-kind XI_Vacate*FromLegs / *PoolLegs functions run under it via require P|VCT|RECIPE."
        @event
        (CAP_VctVacatePoolOwner pool-id)
        (UEV_ExecutorIzVacatePoolOwner executor pool-id)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (enforce (contains (ref-AQP::UR_AQP|PoolAqpClass pool-id) [0 1 2 3 4])
                "VCT|C>VACATE: unknown aqp-class")
        )
        (compose-capability (SECURE))
        (compose-capability (P|VCT|RECIPE))
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_AqpScName:string ()
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::GOV|AQP|SC_NAME)
        )
    )
    (defun UDC_TfSlicePayload:object{AcquisitionSchemasV10.VCT|SlicePayload}
        (
            pool-id:string
            asset-id:string
            vacate-asset-kind:integer
            owner-ids:[string]
            beneficiary-ids:[string]
            amounts:[decimal]
        )
        @doc "Construct a TF vacate SlicePayload object: owner / beneficiary / amount parallel arrays with the \
            \ nonce fields left empty."
        {"pool-id"              : pool-id
        ,"asset-id"             : asset-id
        ,"vacate-asset-kind"    : vacate-asset-kind
        ,"owner-ids"            : owner-ids
        ,"beneficiary-ids"      : beneficiary-ids
        ,"amounts"              : amounts
        ,"nonces-array"         : []
        ,"amounts-array"        : []}
    )
    (defun UDC_NonceSlicePayload:object{AcquisitionSchemasV10.VCT|SlicePayload}
        (
            pool-id:string
            asset-id:string
            vacate-asset-kind:integer
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        @doc "Construct a nonce (OF/SF/NF) vacate SlicePayload object: owner / beneficiary arrays plus the \
            \ nonces / amounts matrices, with the TF amounts field left empty."
        {"pool-id"              : pool-id
        ,"asset-id"             : asset-id
        ,"vacate-asset-kind"    : vacate-asset-kind
        ,"owner-ids"            : owner-ids
        ,"beneficiary-ids"      : beneficiary-ids
        ,"amounts"              : []
        ,"nonces-array"         : nonces-array
        ,"amounts-array"        : amounts-array}
    )
    (defun UDC_VacateSlicePlan:object{AcquisitionSchemasV10.VCT|VacateSlicePlan}
        (
            vacate-job-id:string
            pool-id:string
            asset-id:string
            vacate-asset-kind:integer
            slice-count:integer
            slices:[object{AcquisitionSchemasV10.VCT|SlicePayload}]
        )
        @doc "Construct the offline VacateSlicePlan the UI drives: job id, pool / asset, vacate kind, slice \
            \ count, and the per-slice payloads (one gas-bounded batch tx each)."
        {"vacate-job-id"        : vacate-job-id
        ,"pool-id"              : pool-id
        ,"asset-id"             : asset-id
        ,"vacate-asset-kind"    : vacate-asset-kind
        ,"slice-count"          : slice-count
        ,"slices"               : slices}
    )
    (defun UDC_VacateTfLeg:object{AcquisitionSchemasV10.VCT|VacateTfLeg}
        (owner-id:string beneficiary-id:string balance:decimal)
        @doc "Construct a TF vacate leg object (owner, beneficiary, staked balance)."
        {"owner-id" : owner-id, "beneficiary-id" : beneficiary-id, "balance" : balance}
    )
    (defun UDC_VacateNonceRow:object{AcquisitionSchemasV10.VCT|VacateNonceRow}
        (owner-id:string beneficiary-id:string nonce:integer balance:decimal)
        @doc "Construct a single-nonce vacate row object (owner, beneficiary, nonce, balance)."
        {"owner-id" : owner-id, "beneficiary-id" : beneficiary-id, "nonce" : nonce, "balance" : balance}
    )
    (defun UDC_VacateNonceLeg:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}
        (owner-id:string beneficiary-id:string nonces:[integer] amounts:[decimal])
        @doc "Construct a per-owner nonce vacate leg object (owner, beneficiary, nonces, amounts)."
        {"owner-id" : owner-id, "beneficiary-id" : beneficiary-id, "nonces" : nonces, "amounts" : amounts}
    )
    (defun UDC_VacateTfLane:object{AcquisitionSchemasV10.VCT|VacateTfLane}
        (asset-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "Construct a TF vacate lane object (asset-id + its TF legs)."
        {"asset-id" : asset-id, "legs" : legs}
    )
    (defun UDC_VacateNonceLane:object{AcquisitionSchemasV10.VCT|VacateNonceLane}
        (asset-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Construct a nonce vacate lane object (asset-id + its nonce legs)."
        {"asset-id" : asset-id, "legs" : legs}
    )
    (defun UDC_VacateTfInventory:object{AcquisitionSchemasV10.VCT|VacateTfInventory}
        (legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "Construct a TF vacate inventory object (legs + derived leg-count)."
        {"legs" : legs, "leg-count" : (length legs)}
    )
    (defun UDC_VacateNonceLegInventory:object{AcquisitionSchemasV10.VCT|VacateNonceLegInventory}
        (legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Construct a nonce vacate inventory object (legs + derived leg-count)."
        {"legs" : legs, "leg-count" : (length legs)}
    )
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ()
        @doc "The empty OutputCumulator (no IGNIS, no STOA) — the identity result for vacate paths that bill nothing."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )
    (defun UC_CeilDiv:integer (numerator:integer denominator:integer)
        @doc "Ceiling integer division; returns <numerator> unchanged when <denominator> is <= 0 (guard)."
        (if (<= denominator 0)
            numerator
            (let
                (
                    (q:integer (/ numerator denominator))
                    (r:integer (mod numerator denominator))
                )
                (if (= r 0) q (+ q 1))
            )
        )
    )
    (defun UC_GasMaxForKind:integer (vacate-kind:integer)
        @doc "Per-tx gas-max unit budget for a vacate kind (TF / OF / DPSF / DPNF)."
        (if (= vacate-kind VACATE-KIND-TF)
            VACATE-GAS-MAX-TF
            (if (= vacate-kind VACATE-KIND-OF)
                VACATE-GAS-MAX-OF
                (if (= vacate-kind VACATE-KIND-DPSF) VACATE-GAS-MAX-DPSF VACATE-GAS-MAX-DPNF)
            )
        )
    )
    (defun UC_ComputeMinSliceCount:integer (unit-count:integer vacate-kind:integer)
        @doc "UI SEED for the batch-optimization loop (Phase 2 Step 3): minimum slice txs assuming the best case \
            \ (fully concentrated — one beneficiary, so the ~PER-BEN settle is paid once), i.e. slice size = \
            \ (BUDGET - PER-BEN) / PER-POS ~= 481 positions. This is the aggressive starting point; the UI then \
            \ SIMULATES each candidate (/local) against the true gas and ADDS slices if a chunk doesn't fit (a \
            \ spread pool pays the settle per position, so it needs more slices). Kind-agnostic now — the gas \
            \ model is beneficiary/position-based, not per-kind. TF unit-count = owner count; OF/SF/NF = total \
            \ nonces. vacate-kind retained for call-site stability."
        (let
            (
                (slice-size:integer (/ (- VACATE-GAS-BUDGET VACATE-GAS-PER-BEN) VACATE-GAS-PER-POS))
                (raw:integer (UC_CeilDiv unit-count slice-size))
            )
            (if (> raw 1) raw 1)
        )
    )
    (defun UC_BatchNonceTotal:integer (nonces-array:[[integer]])
        @doc "Total nonce count across a nonces-array (sum of each row's length)."
        (fold
            (+)
            0
            (map (lambda (ns:[integer]) (length ns)) nonces-array)
        )
    )
    (defun UC_OwnerRowNonceTotal:integer (owner-rows:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Total nonce count across per-owner vacate nonce rows (sum of each row's nonce count)."
        (fold
            (+)
            0
            (map (lambda (row:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (length (at "nonces" row))) owner-rows)
        )
    )
    (defun UC_SplitNonceOwnerRowToMax:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}]
        (owner-row:object{AcquisitionSchemasV10.VCT|VacateNonceLeg} max-nonces:integer)
        @doc "Split one per-owner nonce row into <= max-nonces-sized chunks (preserving owner/beneficiary), so \
            \ each resulting slice tx stays within the gas budget. Returns [owner-row] unchanged when it already fits."
        (let
            (
                (ns:[integer] (at "nonces" owner-row))
                (ams:[decimal] (at "amounts" owner-row))
                (owner-id:string (at "owner-id" owner-row))
                (beneficiary-id:string (at "beneficiary-id" owner-row))
                (L:integer (length ns))
                (chunk-count:integer (UC_CeilDiv L max-nonces))
            )
            (if (<= L max-nonces)
                [owner-row]
                (map
                    (lambda (chunk-idx:integer)
                        (let
                            (
                                (start:integer (* chunk-idx max-nonces))
                                (cnt:integer
                                    (if (< max-nonces (- L start)) max-nonces (- L start))
                                )
                            )
                            {
                                "owner-id": owner-id,
                                "beneficiary-id": beneficiary-id,
                                "nonces": (take cnt (drop start ns)),
                                "amounts": (take cnt (drop start ams))
                            }
                        )
                    )
                    (enumerate 0 (- chunk-count 1))
                )
            )
        )
    )
    (defun UC_ExpandNonceOwnerRowsForGasMax:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}]
        (owner-rows:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}] max-nonces:integer)
        @doc "Expand per-owner nonce rows into gas-bounded rows by splitting any row whose nonce count exceeds \
            \ <max-nonces> (via UC_SplitNonceOwnerRowToMax)."
        (fold
            (lambda
                (acc:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}]
                    owner-row:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}
                )
                (+ acc (UC_SplitNonceOwnerRowToMax owner-row max-nonces))
            )
            []
            owner-rows
        )
    )
    (defun UC_VacateKindSon:bool (vacate-kind:integer)
        @doc "Collectable tracker son implied by vacate-kind: DPSF=true, all other kinds false."
        (= vacate-kind VACATE-KIND-DPSF)
    )
    (defun UC_ZeroIntAmountsRow:[integer] (nonces:[integer])
        @doc "Zero-amount integer row matching the length of <nonces> (OF vacate carries no per-nonce amount)."
        (map (lambda (_:integer) 0) nonces)
    )
    (defun UC_ZeroIntAmountsMatrix:[[integer]] (nonces-array:[[integer]])
        @doc "Per-row zero-amount integer matrix matching <nonces-array> shape."
        (map UC_ZeroIntAmountsRow nonces-array)
    )
    (defun UC_DecimalAmountsRowToInt:[integer] (amounts:[decimal])
        @doc "Floor each decimal amount in a row to integer (collectable nonce amounts are whole units)."
        (map (lambda (a:decimal) (floor a)) amounts)
    )
    (defun UC_DecimalAmountsMatrixToInt:[[integer]] (rows:[[decimal]])
        @doc "Floor a decimal amounts matrix to integers, row by row."
        (map UC_DecimalAmountsRowToInt rows)
    )
    (defun UC_TfSlicePayloadFromOwnerRows:object{AcquisitionSchemasV10.VCT|SlicePayload}
        (pool-id:string asset-id:string owner-rows:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "Build a TF vacate SlicePayload from per-owner TF legs (projects the owner / beneficiary / balance \
            \ parallel arrays and stamps VACATE-KIND-TF)."
        (UDC_TfSlicePayload
            pool-id
            asset-id
            VACATE-KIND-TF
            (map (lambda (row:object{AcquisitionSchemasV10.VCT|VacateTfLeg}) (at "owner-id" row)) owner-rows)
            (map (lambda (row:object{AcquisitionSchemasV10.VCT|VacateTfLeg}) (at "beneficiary-id" row)) owner-rows)
            (map (lambda (row:object{AcquisitionSchemasV10.VCT|VacateTfLeg}) (at "balance" row)) owner-rows)
        )
    )
    (defun UC_NonceSlicePayloadFromOwnerRows:object{AcquisitionSchemasV10.VCT|SlicePayload}
        (pool-id:string asset-id:string vacate-kind:integer owner-rows:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Build a nonce (OF/SF/NF) vacate SlicePayload from per-owner nonce rows: OF carries zeroed amounts, \
            \ SF/NF floor the decimal amounts to integers."
        (let
            (
                (nonces-array:[[integer]]
                    (map (lambda (row:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "nonces" row)) owner-rows)
                )
                (amounts-array:[[integer]]
                    (if (= vacate-kind VACATE-KIND-OF)
                        (UC_ZeroIntAmountsMatrix nonces-array)
                        (UC_DecimalAmountsMatrixToInt
                            (map (lambda (row:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "amounts" row)) owner-rows)
                        )
                    )
                )
            )
            (UDC_NonceSlicePayload
                pool-id
                asset-id
                vacate-kind
                (map (lambda (row:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "owner-id" row)) owner-rows)
                (map (lambda (row:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "beneficiary-id" row)) owner-rows)
                nonces-array
                amounts-array
            )
        )
    )
    (defun UC_BuildTfVacateSlicePlanFromOwnerRows:object{AcquisitionSchemasV10.VCT|VacateSlicePlan}
        (
            pool-id:string
            asset-id:string
            slice-count:integer
            owner-rows:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}]
        )
        @doc "Pure compute: partition TF owner-rows into slice payloads (no table reads)."
        (let
            (
                (L:integer (length owner-rows))
                (N:integer slice-count)
                (owners-per-slice:integer (UC_CeilDiv L N))
            )
            (UDC_VacateSlicePlan
                ""
                pool-id
                asset-id
                VACATE-KIND-TF
                slice-count
                (map
                    (lambda (slice-idx:integer)
                        (let
                            (
                                (start:integer (* slice-idx owners-per-slice))
                                (count:integer
                                    (if (< owners-per-slice (- L start)) owners-per-slice (- L start))
                                )
                                (slice-owner-rows:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}]
                                    (if (= count 0) [] (take count (drop start owner-rows)))
                                )
                            )
                            (UC_TfSlicePayloadFromOwnerRows pool-id asset-id slice-owner-rows)
                        )
                    )
                    (enumerate 0 (- N 1))
                )
            )
        )
    )
    (defun UC_BuildNonceVacateSlicePlanFromOwnerRows:object{AcquisitionSchemasV10.VCT|VacateSlicePlan}
        (
            pool-id:string
            asset-id:string
            vacate-kind:integer
            slice-count:integer
            owner-rows:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}]
        )
        @doc "Pure compute: partition nonce owner-rows into slice payloads (no table reads)."
        (let
            (
                (L:integer (length owner-rows))
                (N:integer slice-count)
                (owners-per-slice:integer (UC_CeilDiv L N))
            )
            (UDC_VacateSlicePlan
                ""
                pool-id
                asset-id
                vacate-kind
                slice-count
                (map
                    (lambda (slice-idx:integer)
                        (let
                            (
                                (start:integer (* slice-idx owners-per-slice))
                                (count:integer
                                    (if (< owners-per-slice (- L start)) owners-per-slice (- L start))
                                )
                                (slice-owner-rows:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}]
                                    (if (= count 0) [] (take count (drop start owner-rows)))
                                )
                            )
                            (UC_NonceSlicePayloadFromOwnerRows pool-id asset-id vacate-kind slice-owner-rows)
                        )
                    )
                    (enumerate 0 (- N 1))
                )
            )
        )
    )
    (defun UC_MergeVacateNonceRowIntoLegs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}]
        (acc:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}] owner-id:string beneficiary-id:string nonce:integer amount:decimal)
        @doc "Fold step: append one active nonce row into grouped vacate legs (owner × beneficiary)."
        (if (= (length acc) 0)
            [
                (UDC_VacateNonceLeg owner-id beneficiary-id [nonce] [amount])
            ]
            (let
                (
                    (last-idx:integer (- (length acc) 1))
                    (last:object{AcquisitionSchemasV10.VCT|VacateNonceLeg} (at last-idx acc))
                    (last-owner:string (at "owner-id" last))
                    (last-ben:string (at "beneficiary-id" last))
                )
                (if (and (= owner-id last-owner) (= beneficiary-id last-ben))
                    (+ (take last-idx acc)
                        [
                            (UDC_VacateNonceLeg
                                owner-id
                                beneficiary-id
                                (+ (at "nonces" last) [nonce])
                                (+ (at "amounts" last) [amount])
                            )
                        ]
                    )
                    (+ acc
                        [
                            (UDC_VacateNonceLeg owner-id beneficiary-id [nonce] [amount])
                        ]
                    )
                )
            )
        )
    )
    (defun UC_MergeVacateCollectableRowIntoLegs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}]
        (acc:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}] owner-id:string beneficiary-id:string nonce:integer amount:decimal)
        @doc "Fold step for collectable vacate legs — same grouping as UC_MergeVacateNonceRowIntoLegs."
        (if (= (length acc) 0)
            [
                (UDC_VacateNonceLeg owner-id beneficiary-id [nonce] [amount])
            ]
            (let
                (
                    (last-idx:integer (- (length acc) 1))
                    (last:object{AcquisitionSchemasV10.VCT|VacateNonceLeg} (at last-idx acc))
                    (last-owner:string (at "owner-id" last))
                    (last-ben:string (at "beneficiary-id" last))
                )
                (if (and (= owner-id last-owner) (= beneficiary-id last-ben))
                    (+ (take last-idx acc)
                        [
                            (UDC_VacateNonceLeg
                                owner-id
                                beneficiary-id
                                (+ (at "nonces" last) [nonce])
                                (+ (at "amounts" last) [amount])
                            )
                        ]
                    )
                    (+ acc
                        [
                            (UDC_VacateNonceLeg owner-id beneficiary-id [nonce] [amount])
                        ]
                    )
                )
            )
        )
    )
    (defun UC_VacateDecimalAmountsToIntegers:[integer] (amounts:[decimal])
        @doc "Collectable vacate: tracker decimal balances → integer amounts for DPDC-T bulk. \
            \ Delegates to UC_DecimalAmountsRowToInt: same operation, one implementation."
        (UC_DecimalAmountsRowToInt amounts)
    )
    (defun UC_VacateOfLegsToVacateArrays:object (legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Build parallel OF vacate batch arrays from VacateOfInventory legs (object{AcquisitionSchemasV10.VCT|VacateNonceLeg}). Module: AQP-VCT."
        {
            "owner-ids"             : (map (lambda (leg:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "owner-id" leg)) legs)
            ,"beneficiary-ids"      : (map (lambda (leg:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "beneficiary-id" leg)) legs)
            ,"nonces-array"         : (map (lambda (leg:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "nonces" leg)) legs)
            ,"nonce-amounts-array"  : (map (lambda (leg:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "amounts" leg)) legs)
        }
    )
    (defun UC_VacateCollectableLegsToVacateArrays:object (legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Build parallel collectable vacate batch arrays from VacateCollectableInventory legs. \
            \ Integer amounts via UC_VacateDecimalAmountsToIntegers. Module: AQP-VCT."
        {
            "owner-ids"         : (map (lambda (leg:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "owner-id" leg)) legs)
            ,"beneficiary-ids"  : (map (lambda (leg:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "beneficiary-id" leg)) legs)
            ,"nonces-array"     : (map (lambda (leg:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "nonces" leg)) legs)
            ,"amounts-array"    : (map
                (lambda (leg:object{AcquisitionSchemasV10.VCT|VacateNonceLeg})
                    (UC_VacateDecimalAmountsToIntegers (at "amounts" leg))
                )
                legs
            )
        }
    )
    (defun UC_VacateUniqueBeneficiaries:[string] (beneficiary-ids:[string])
        @doc "Order-preserving distinct beneficiary-ids (the merge target set for per-beneficiary rollup)."
        (fold (lambda (acc:[string] b:string) (if (contains b acc) acc (+ acc [b]))) [] beneficiary-ids)
    )
    (defun UC_VacateOrtoDestinations:[string] (owner-ids:[string] beneficiary-ids:[string])
        @doc "Where each vacated DPOF row's nonces must actually be SENT. \
            \ \
            \ For almost every row this is the owner column, and for a CUSTODIAL SLEEPING position \
            \ it cannot be: that column holds `AQP|SC_NAME`, because naming the pool as owner IS \
            \ the custody mechanism (`XI_OrtoStakePhases`). Vacate bulk-transfers OUT OF the pool \
            \ smart account, so sending to the owner column would make the pool both sender and \
            \ recipient -- the batch would never leave, while the tracker row and the score were \
            \ unwound around it. The position would be gone and the asset still inside, with no \
            \ row left to find it by. \
            \ \
            \ The beneficiary is the right destination and not merely an available one: a \
            \ custodial row can only be created by `CCp_StakeSpecialCustodial`, which moves the \
            \ batch FROM the staker and records that same staker as beneficiary. So the \
            \ substitution returns the asset to the account it came from. \
            \ \
            \ IT RETURNS THE STILL-SLEEPING BATCH, not the native counterpart. A vacate is a \
            \ wind-down that may run long before maturity, when unsleeping is impossible; the \
            \ holder keeps both the asset and the remaining lock. Maturity-gated dissolution is \
            \ `CCp_ReleaseSpecialCustodial`'s job, not this one."
        (zip (lambda (o:string b:string) (if (= o AQP|SC_NAME) b o)) owner-ids beneficiary-ids)
    )
    (defun UC_VacateBulkDestinations:[string] (destinations:[string])
        @doc "Order-preserving distinct destination accounts -- the receiver list a bulk transfer \
            \ will accept. Separate from UC_VacateUniqueBeneficiaries, which dedupes the UNWIND's \
            \ target set: same operation, different column, and naming one for the other is how a \
            \ future reader comes to believe the transfer is addressed by beneficiary."
        (fold (lambda (acc:[string] d:string) (if (contains d acc) acc (+ acc [d]))) [] destinations)
    )
    (defun UC_VacateMergeIntRowsByDestination:object
        (destinations:[string] nonces-array:[[integer]] amounts-array:[[integer]])
        @doc "Collapse parallel per-LEG rows into parallel per-DESTINATION rows for a collectable \
            \ bulk transfer: {destinations, nonces-array, amounts-array}, each destination once, \
            \ carrying every nonce and amount addressed to it."
        (if (= (length destinations) 0)
            {"destinations": [], "nonces-array": [], "amounts-array": []}
            (let
                (
                    (uniq:[string] (UC_VacateBulkDestinations destinations))
                    (idxs:[integer] (enumerate 0 (- (length destinations) 1)))
                )
                {
                    "destinations": uniq
                   ,"nonces-array"
                        : (map
                            (lambda (d:string)
                                (fold (lambda (acc:[integer] i:integer)
                                        (if (= d (at i destinations)) (+ acc (at i nonces-array)) acc))
                                      [] idxs))
                            uniq)
                   ,"amounts-array"
                        : (map
                            (lambda (d:string)
                                (fold (lambda (acc:[integer] i:integer)
                                        (if (= d (at i destinations)) (+ acc (at i amounts-array)) acc))
                                      [] idxs))
                            uniq)
                }
            )
        )
    )
    (defun UC_VacateMergeNonceRowsByDestination:object
        (destinations:[string] nonces-array:[[integer]])
        @doc "The OF form of UC_VacateMergeIntRowsByDestination: {destinations, nonces-array}. \
            \ DPOF::C_BulkTransfer takes no amounts column -- an OF position is whole nonces -- so \
            \ there is nothing to merge alongside them."
        (if (= (length destinations) 0)
            {"destinations": [], "nonces-array": []}
            (let
                (
                    (uniq:[string] (UC_VacateBulkDestinations destinations))
                    (idxs:[integer] (enumerate 0 (- (length destinations) 1)))
                )
                {
                    "destinations": uniq
                   ,"nonces-array"
                        : (map
                            (lambda (d:string)
                                (fold (lambda (acc:[integer] i:integer)
                                        (if (= d (at i destinations)) (+ acc (at i nonces-array)) acc))
                                      [] idxs))
                            uniq)
                }
            )
        )
    )
    (defun UC_VacateMergeDecimalNonceRowsForBeneficiary:object
        (beneficiary-id:string beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[decimal]])
        @doc "Concatenate the nonces/amounts (decimal) of every row whose beneficiary equals <beneficiary-id> \
            \ into a single {nonces, amounts} object — per-beneficiary merge for the OF/SF/NF vacate rollup."
        (if (= (length beneficiary-ids) 0)
            {"nonces": [], "amounts": []}
            (fold
                (lambda (acc:object idx:integer)
                    (if (= beneficiary-id (at idx beneficiary-ids))
                        {"nonces": (+ (at "nonces" acc) (at idx nonces-array)), "amounts": (+ (at "amounts" acc) (at idx amounts-array))}
                        acc))
                {"nonces": [], "amounts": []}
                (enumerate 0 (- (length beneficiary-ids) 1))
            )
        )
    )
    (defun UC_VacateMergeIntNonceRowsForBeneficiary:object
        (beneficiary-id:string beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]])
        @doc "Concatenate the nonces/amounts (integer) of every row whose beneficiary equals <beneficiary-id> \
            \ into a single {nonces, amounts} object — per-beneficiary merge for the collectable vacate rollup."
        (if (= (length beneficiary-ids) 0)
            {"nonces": [], "amounts": []}
            (fold
                (lambda (acc:object idx:integer)
                    (if (= beneficiary-id (at idx beneficiary-ids))
                        {"nonces": (+ (at "nonces" acc) (at idx nonces-array)), "amounts": (+ (at "amounts" acc) (at idx amounts-array))}
                        acc))
                {"nonces": [], "amounts": []}
                (enumerate 0 (- (length beneficiary-ids) 1))
            )
        )
    )
    (defun UC_VacateUniqueBeneficiariesFromLegs:[string]
        (legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "Preserve first-seen order; dedupe beneficiaries for score/RPS phases."
        (fold
            (lambda (acc:[string] leg:object{AcquisitionSchemasV10.VCT|VacateTfLeg})
                (let
                    (
                        (b:string (at "beneficiary-id" leg))
                    )
                    (if (contains b acc) acc (+ acc [b]))
                )
            )
            []
            legs
        )
    )
    (defun UC_VacateSumAmountForBeneficiaryFromLegs:decimal
        (beneficiary-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "Sum leg balances for one beneficiary (rollup/score amount for deduped unwind)."
        (fold
            (+)
            0.0
            (map
                (lambda (leg:object{AcquisitionSchemasV10.VCT|VacateTfLeg})
                    (if (= beneficiary-id (at "beneficiary-id" leg))
                        (at "balance" leg)
                        0.0
                    )
                )
                legs
            )
        )
    )
    (defun UC_TfLegsFromParallelArrays:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}]
        (owner-ids:[string] beneficiary-ids:[string] amounts:[decimal])
        @doc "Build leg objects from parallel Legs batch arrays. Empty in, empty out."
        (if (= (length owner-ids) 0)
            []
            (map
                (lambda (idx:integer)
                    (UDC_VacateTfLeg
                        (at idx owner-ids)
                        (at idx beneficiary-ids)
                        (at idx amounts)
                    )
                )
                (enumerate 0 (- (length owner-ids) 1))
            )
        )
    )
    (defun UC_VacateTfLegsToTftBulkArrays:object
        (legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "One DPTF row: parallel receiver/amount inner lists for TFT::C_MultiBulkTransfer, \
            \ ONE ROW PER OWNER -- an owner who staked to several beneficiaries receives the SUM \
            \ of his legs, in a single entry."
        (let
            (
                (owners:[string]
                    (UC_VacateBulkDestinations
                        (map (lambda (leg:object{AcquisitionSchemasV10.VCT|VacateTfLeg}) (at "owner-id" leg)) legs)))
            )
            {
                "receiver-array" : [owners]
                ,"transfer-amount-array"
                    : [
                        (map
                            (lambda (o:string)
                                (fold (+) 0.0
                                    (map
                                        (lambda (leg:object{AcquisitionSchemasV10.VCT|VacateTfLeg})
                                            (if (= o (at "owner-id" leg)) (at "balance" leg) 0.0)
                                        )
                                        legs
                                    )
                                )
                            )
                            owners
                        )
                    ]
            }
        )
    )
    (defun URCi_FinalizeVacate:object{IgnisCollectorV4.OutputCumulator} ()
        @doc "Single source for C_FinalizeVacate + its INFO preview: deter(usage) + the op's \
            \ components. USAGE tier — finalizing a vacate is activity on an already-authorised \
            \ campaign, not a new setup."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-POOL|C_FinalizeVacate" "usage")
                AQP|SC_NAME (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_BatchVacateTrueFungible:decimal
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "Variant-A shared cost estimator for CCp_BatchVacateTrueFungible. Mirrors \
            \ XI_VacateTrueFungibleFromLegs byte-for-byte: per-leg tracker-zero (medium) + per-unique- \
            \ beneficiary unwind (rollup biggest + free RPS-prezero + anchor-refresh [ANK per-live + XB \
            \ biggest] + score-delta + book + checkpoint) + the one bulk DPTF multi-transfer."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (unique-benefs:[string] (UC_VacateUniqueBeneficiariesFromLegs legs))
                (n-live:integer (length (AQP-ANK.UR_ANK|AnchorsForAsset dptf-id)))
                (bulk-arr:object (UC_VacateTfLegsToTftBulkArrays legs))
                (score-delta:decimal (RPS.URC_StakeScoreDeltaSum pool-id))
            )
            (fold (+) 0.0
                [ (* (AQP-RPSC.URC_TierMedium) (dec (length legs)))                                 
                  (fold (+) 0.0
                      (map
                          (lambda (benef:string)
                              (fold (+) 0.0
                                  [ (AQP-RPSC.URC_TierBiggest)                                      
                                    (AQP-RPSC.URC_TierFixed (AQP-ANK.URC_TrueFungibleStakeAnchorRefreshIgnis n-live)) 
                                    (AQP-RPSC.URC_TierBiggest)                                      
                                    (AQP-RPSC.URC_TierFixed score-delta)                            
                                    (AQP-RPSC.URC_TierFixed (RPS.URC_BookStakeUnclaimedIgnis
                                        (at "distinct-fvts" (RPS.URHC_BuildStakeSettleBundle pool-id benef)))) 
                                    (AQP-RPSC.URC_TierFixed (RPS.URC_CheckpointStakeRpsIgnis))  
                                  ]))
                          unique-benefs))
                  (AQP-RPSC.URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               
                      (TFT.URCi_MultiBulkTransferCumulator [dptf-id] AQP-POOL.AQP|SC_NAME
                          (at "receiver-array" bulk-arr) (at "transfer-amount-array" bulk-arr))))
                ])
        )
    )
    (defun URCi_BatchVacateOrtoFungible:decimal
        (pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Variant-A shared cost estimator for CCp_BatchVacateOrtoFungible. Mirrors \
            \ XI_VacateOrtoFungibleBatch: the one bulk DPOF whole-nonce transfer (URCi_MoveCumulator over \
            \ all nonces) + per-owner-row tracker (medium × total-nonce-count) + per-unique-beneficiary \
            \ score unwind = free RPS-prezero + ApplyOFDelta (class-matched {0,2}) + book + checkpoint. \
            \ NO rollup, NO anchor (OF phase-3 N/A)."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (nonces-array:[[integer]] (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "nonces" l)) legs))
                (unique-benefs:[string]
                    (UC_VacateUniqueBeneficiaries
                        (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)))
                (all-nonces:[integer] (fold (+) [] nonces-array))
                (score-delta:decimal (AQP-RPSC.URC_StakeScoreDeltaSumForClasses pool-id [0 2]))
            )
            (fold (+) 0.0
                [ (AQP-RPSC.URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               
                      (DPOF.URCi_MoveCumulator dpof-id all-nonces false)))
                  (* (AQP-RPSC.URC_TierMedium) (dec (length all-nonces)))                            
                  (fold (+) 0.0
                      (map
                          (lambda (benef:string)
                              (fold (+) 0.0
                                  [ (AQP-RPSC.URC_TierFixed score-delta)                             
                                    (AQP-RPSC.URC_TierFixed (RPS.URC_BookStakeUnclaimedIgnis
                                        (at "distinct-fvts" (RPS.URHC_BuildStakeSettleBundle pool-id benef)))) 
                                    (AQP-RPSC.URC_TierFixed (RPS.URC_CheckpointStakeRpsIgnis))   
                                  ]))
                          unique-benefs))
                ])
        )
    )
    (defun URCi_BatchVacateCollectables:decimal
        (pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Variant-A shared cost estimator for CCp_BatchVacateCollectables (son=DPSF/DPNF). Mirrors \
            \ XI_VacateCollectableBatch: the one bulk DPDC-T transfer + per-owner-row (tracker medium× \
            \ |nonces| + rollup medium×|nonces|) + per-unique-beneficiary score unwind = free RPS-prezero \
            \ + FLAT anchor refresh (medium+biggest) + ApplyCollectableDelta (SF [3] / NF [4]) + book + \
            \ checkpoint. Collectable units are whole (amounts floored, matching exec)."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (nonces-array:[[integer]] (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "nonces" l)) legs))
                (amounts-array:[[integer]]
                    (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg})
                            (map (lambda (q:decimal) (floor q)) (at "amounts" l))) legs))
                (unique-benefs:[string]
                    (UC_VacateUniqueBeneficiaries
                        (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)))
                (score-delta:decimal (AQP-RPSC.URC_StakeScoreDeltaSumForClasses pool-id (if son [3] [4])))
                (anchor-flat:decimal (+ (AQP-RPSC.URC_TierMedium) (AQP-RPSC.URC_TierBiggest)))
            )
            (fold (+) 0.0
                [ (AQP-RPSC.URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               
                      (DPDC-T.URCi_BulkTransferCumulator collectable-id son AQP-POOL.AQP|SC_NAME
                          (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "owner-id" l)) legs)
                          nonces-array amounts-array)))
                  (* (* 2.0 (AQP-RPSC.URC_TierMedium)) (dec (length (fold (+) [] nonces-array))))    
                  (fold (+) 0.0
                      (map
                          (lambda (benef:string)
                              (fold (+) 0.0
                                  [ (AQP-RPSC.URC_TierFixed anchor-flat)                             
                                    (AQP-RPSC.URC_TierFixed score-delta)                             
                                    (AQP-RPSC.URC_TierFixed (RPS.URC_BookStakeUnclaimedIgnis
                                        (at "distinct-fvts" (RPS.URHC_BuildStakeSettleBundle pool-id benef)))) 
                                    (AQP-RPSC.URC_TierFixed (RPS.URC_CheckpointStakeRpsIgnis))   
                                  ]))
                          unique-benefs))
                ])
        )
    )
    (defun URCi_BatchDrainTrueFungible:decimal
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "Variant-A shared cost estimator for CCp_BatchDrainTrueFungible. Mirrors \
            \ XI_DrainTrueFungibleFromLegs (score-FREE): Phase A per-leg = tracker-zero (medium) + rollup \
            \ (biggest). Phase B settle-triple (book + checkpoint + anchor-refresh [ANK per-live + XB \
            \ biggest]) fires ONLY for beneficiaries whose UserUnn hits 0 this round — simulate the drain \
            \ read-only as pre-unn minus this batch's leg-count for that beneficiary == 0. Then the one \
            \ bulk DPTF multi-transfer. NO score-delta (drain leaves the score live for finalize)."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (unique-benefs:[string] (UC_VacateUniqueBeneficiariesFromLegs legs))
                (n-live:integer (length (AQP-ANK.UR_ANK|AnchorsForAsset dptf-id)))
                (bulk-arr:object (UC_VacateTfLegsToTftBulkArrays legs))
                (anchor-ifp:decimal (+ (AQP-RPSC.URC_TierFixed (AQP-ANK.URC_TrueFungibleStakeAnchorRefreshIgnis n-live)) (AQP-RPSC.URC_TierBiggest)))
                (checkpoint:decimal (AQP-RPSC.URC_TierFixed (RPS.URC_CheckpointStakeRpsIgnis)))
            )
            (fold (+) 0.0
                [ (* (dec (length legs)) (+ (AQP-RPSC.URC_TierMedium) (AQP-RPSC.URC_TierBiggest)))    
                  (fold (+) 0.0
                      (map
                          (lambda (benef:string)
                              (if (= (- (AQP-POOL.UR_AQP|UserUnn pool-id benef)
                                        (length (filter (lambda (l:object{AcquisitionSchemasV10.VCT|VacateTfLeg}) (= (at "beneficiary-id" l) benef)) legs)))
                                     0)
                                  (+ (AQP-RPSC.URC_TierFixed (RPS.URC_BookStakeUnclaimedIgnis
                                        (at "distinct-fvts" (RPS.URHC_BuildStakeSettleBundle pool-id benef))))
                                     (+ checkpoint anchor-ifp))
                                  0.0))
                          unique-benefs))
                  (AQP-RPSC.URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               
                      (TFT.URCi_MultiBulkTransferCumulator [dptf-id] AQP-POOL.AQP|SC_NAME
                          (at "receiver-array" bulk-arr) (at "transfer-amount-array" bulk-arr))))
                ])
        )
    )
    (defun URCi_BatchDrainOrtoFungible:decimal
        (pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Variant-A shared cost estimator for CCp_BatchDrainOrtoFungible. Mirrors \
            \ XI_DrainOrtoFungibleBatch (score-free): bulk DPOF transfer + per-owner-row tracker (medium × \
            \ total-nonces) + settle-on-last-drain (book + checkpoint, NO anchor for OF) only for \
            \ beneficiaries whose UserUnn hits 0 — OF decrements unn PER WHOLE NONCE, so simulate pre-unn \
            \ minus this benef's total nonce-count == 0. NO rollup, NO anchor, NO score-delta."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (unique-benefs:[string]
                    (UC_VacateUniqueBeneficiaries
                        (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)))
                (all-nonces:[integer] (fold (+) [] (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "nonces" l)) legs)))
                (checkpoint:decimal (AQP-RPSC.URC_TierFixed (RPS.URC_CheckpointStakeRpsIgnis)))
            )
            (fold (+) 0.0
                [ (AQP-RPSC.URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               
                      (DPOF.URCi_MoveCumulator dpof-id all-nonces false)))
                  (* (AQP-RPSC.URC_TierMedium) (dec (length all-nonces)))                            
                  (fold (+) 0.0
                      (map
                          (lambda (benef:string)
                              (if (= (- (AQP-POOL.UR_AQP|UserUnn pool-id benef)
                                        (fold (+) 0 (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (length (at "nonces" l)))
                                                         (filter (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (= (at "beneficiary-id" l) benef)) legs))))
                                     0)
                                  (+ (AQP-RPSC.URC_TierFixed (RPS.URC_BookStakeUnclaimedIgnis
                                        (at "distinct-fvts" (RPS.URHC_BuildStakeSettleBundle pool-id benef))))
                                     checkpoint)
                                  0.0))
                          unique-benefs))
                ])
        )
    )
    (defun URCi_BatchDrainCollectable:decimal
        (pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "Variant-A shared cost estimator for CCp_BatchDrainCollectable. Mirrors \
            \ XI_DrainCollectableBatch (score-free): bulk DPDC-T transfer + per-owner-row Phase A = tracker \
            \ (medium×|nonces|) + rollup (medium×|nonces|) + FLAT anchor-refresh (medium+biggest, per LEG \
            \ here — delta-based) + settle-on-last-drain (book + checkpoint, anchor already done in Phase A) \
            \ only for beneficiaries whose UserUnn hits 0 (per-whole-nonce decrement). NO score-delta."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (nonces-array:[[integer]] (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "nonces" l)) legs))
                (amounts-array:[[integer]]
                    (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg})
                            (map (lambda (q:decimal) (floor q)) (at "amounts" l))) legs))
                (unique-benefs:[string]
                    (UC_VacateUniqueBeneficiaries
                        (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)))
                (checkpoint:decimal (AQP-RPSC.URC_TierFixed (RPS.URC_CheckpointStakeRpsIgnis)))
            )
            (fold (+) 0.0
                [ (AQP-RPSC.URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               
                      (DPDC-T.URCi_BulkTransferCumulator collectable-id son AQP-POOL.AQP|SC_NAME
                          (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "owner-id" l)) legs)
                          nonces-array amounts-array)))
                  (* (* 2.0 (AQP-RPSC.URC_TierMedium)) (dec (length (fold (+) [] nonces-array))))    
                  (* (+ (AQP-RPSC.URC_TierMedium) (AQP-RPSC.URC_TierBiggest)) (dec (length legs)))    
                  (fold (+) 0.0
                      (map
                          (lambda (benef:string)
                              (if (= (- (AQP-POOL.UR_AQP|UserUnn pool-id benef)
                                        (fold (+) 0 (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (length (at "nonces" l)))
                                                         (filter (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (= (at "beneficiary-id" l) benef)) legs))))
                                     0)
                                  (+ (AQP-RPSC.URC_TierFixed (RPS.URC_BookStakeUnclaimedIgnis
                                        (at "distinct-fvts" (RPS.URHC_BuildStakeSettleBundle pool-id benef))))
                                     checkpoint)
                                  0.0))
                          unique-benefs))
                ])
        )
    )
    (defun URCi_VacateTrueFungible:decimal (pool-id:string)
        @doc "Cost of XB_VacateTrueFungible, which is the whole of a pool's TF side. \
            \ \
            \ MIRRORS THE EXEC EXACTLY: the exec scans `URH_VacateTrueFungiblePoolLegs` and feeds \
            \ the lanes to `XI_VacateTrueFungiblePoolLegs`, so the cost is the per-batch reader \
            \ summed over the SAME lanes, read the SAME way. Reading the plan rather than being \
            \ handed it is what makes this previewable from a pool id alone -- `URCi_FullVacate` \
            \ takes its lanes as arguments because its caller has already scanned. \
            \ \
            \ WRITTEN 2026-10-04 BECAUSE NOTHING COULD PRICE THESE. The four per-leg vacates were \
            \ named `AQP-POOL|XB_Vacate*` on Talos, which matches neither the registry's \
            \ entrypoint filter nor the price sheet's, so four BILLED client operations had no \
            \ preview and nobody noticed. Renaming them to `CC_Vacate*` is what made the gap \
            \ visible; this closes it."
        (fold (+) 0.0
            (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateTfLane})
                     (URCi_BatchVacateTrueFungible pool-id (at "asset-id" l) (at "legs" l)))
                 (URH_VacateTrueFungiblePoolLegs pool-id)))
    )
    (defun URCi_VacateOrtoFungible:decimal (pool-id:string dpof-id:string)
        @doc "Cost of XB_VacateOrtoFungible -- ONE OrtoFungible satellite of a pool. Mirrors the \
            \ exec: same `URHC_VacateNonceOwnerRowsRaw pool-id dpof-id VACATE-KIND-OF` scan, fed \
            \ to the same per-batch reader the exec's consume path is priced by."
        (URCi_BatchVacateOrtoFungible pool-id dpof-id
            (URHC_VacateNonceOwnerRowsRaw pool-id dpof-id VACATE-KIND-OF))
    )
    (defun URCi_VacateSemiFungible:decimal (pool-id:string dpsf-id:string)
        @doc "Cost of XB_VacateSemiFungible -- ONE DPSF collection of a pool. Mirrors the exec, \
            \ including `son=true`, which is what selects the DPSF side of the shared reader."
        (URCi_BatchVacateCollectables pool-id dpsf-id true
            (URHC_VacateNonceOwnerRowsRaw pool-id dpsf-id VACATE-KIND-DPSF))
    )
    (defun URCi_VacateNonFungible:decimal (pool-id:string dpnf-id:string)
        @doc "Cost of XB_VacateNonFungible -- ONE DPNF collection of a pool. Mirrors the exec, \
            \ including `son=false`; the DPSF and DPNF paths differ only in that flag and in the \
            \ scan kind, and getting either wrong prices the other asset."
        (URCi_BatchVacateCollectables pool-id dpnf-id false
            (URHC_VacateNonceOwnerRowsRaw pool-id dpnf-id VACATE-KIND-DPNF))
    )
    (defun URCi_FullVacate:decimal
        (pool-id:string
         tf-lanes:[object{AcquisitionSchemasV10.VCT|VacateTfLane}]
         of-lanes:[object{AcquisitionSchemasV10.VCT|VacateNonceLane}]
         coll-lanes:[object{AcquisitionSchemasV10.VCT|VacateNonceLane}]
         coll-son:bool)
        @doc "Variant-A shared cost estimator for CC_FullVacate, fed the same dirty-read lane plan the \
            \ exec's PHASE-1 scan produces. CC_FullVacate = Σ over lanes of the per-asset vacate recipe. \
            \ The auto MaybeFinalizeVacate write's cumulator is discarded by the exec, so it is NOT part \
            \ of this total. Reuses the three per-batch vacate readers."
        (fold (+) 0.0
            [ (fold (+) 0.0
                  (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateTfLane})
                          (URCi_BatchVacateTrueFungible pool-id (at "asset-id" l) (at "legs" l))) tf-lanes))
              (fold (+) 0.0
                  (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLane})
                          (URCi_BatchVacateOrtoFungible pool-id (at "asset-id" l) (at "legs" l))) of-lanes))
              (fold (+) 0.0
                  (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLane})
                          (URCi_BatchVacateCollectables pool-id (at "asset-id" l) coll-son (at "legs" l))) coll-lanes))
            ])
    )
    (defun URC_TfOwnerArraysGasOk:bool
        (owner-ids:[string] beneficiary-ids:[string] amounts:[decimal])
        @doc "TF chunk gas check (vacate-v2 Phase 2, beneficiary-aware): shape valid AND the estimated cost \
            \ unique-beneficiaries × VACATE-GAS-PER-BEN + legs × VACATE-GAS-PER-POS is within VACATE-GAS-BUDGET. \
            \ The settle is per-beneficiary and dominates, so concentrated batches (few beneficiaries, many legs) \
            \ fit ~159 vs the old flat 24; spread (1 leg per beneficiary) stays ~19. Applies to both v1 vacate \
            \ and v2 drain (shared cap)."
        (let
            (
                (l:integer (length owner-ids))
                (bens:integer (length (distinct beneficiary-ids)))
            )
            (fold
                (and)
                true
                [
                    (> l 0)
                    (= l (length beneficiary-ids))
                    (= l (length amounts))
                    (<= (+ (* bens VACATE-GAS-PER-BEN) (* l VACATE-GAS-PER-POS)) VACATE-GAS-BUDGET)
                ]
            )
        )
    )
    (defun URC_BatchOwnerArraysGasOk:bool
        (owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] gas-max:integer)
        @doc "OF/DPSF/DPNF chunk gas (vacate-v2 Phase 2, beneficiary-aware): shape valid AND unique-beneficiaries \
            \ × VACATE-GAS-PER-BEN + total-nonces × VACATE-GAS-PER-POS within VACATE-GAS-BUDGET. The legacy \
            \ gas-max param is retained for call-site stability but no longer used (the settle-per-beneficiary + \
            \ marginal-per-nonce model replaces the flat per-kind cap). Concentrated batches fit ~159 nonces vs \
            \ the old flat ~30; spread stays ~19. Applies to both v1 vacate and v2 drain."
        (let
            (
                (l:integer (length owner-ids))
                (nonce-total:integer (UC_BatchNonceTotal nonces-array))
                (bens:integer (length (distinct beneficiary-ids)))
            )
            (fold
                (and)
                true
                [
                    (> l 0)
                    (> nonce-total 0)
                    (= l (length beneficiary-ids))
                    (= l (length nonces-array))
                    (<= (+ (* bens VACATE-GAS-PER-BEN) (* nonce-total VACATE-GAS-PER-POS)) VACATE-GAS-BUDGET)
                ]
            )
        )
    )
    (defun URC_VacateKindAssetOk:bool
        (pool-id:string asset-id:string vacate-kind:integer)
        @doc "Pool/asset admits the given vacate-kind: dispatches per kind — TF (pool class + dptf match), \
            \ OF (dpof match), DPSF/DPNF (collectable pool class + asset match); unknown kind returns false."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (if (= vacate-kind VACATE-KIND-TF)
                (fold
                    (and)
                    true
                    [
                        (ref-AQP::URC_StakeTrueFungiblePoolClassOk pool-id)
                        (ref-AQP::URC_StakeTrueFungibleDptfMatchesPool pool-id asset-id)
                    ]
                )
                (if (= vacate-kind VACATE-KIND-OF)
                    (ref-AQP::URC_StakeOrtoFungibleDpofMatchesPool pool-id asset-id)
                    (if (= vacate-kind VACATE-KIND-DPSF)
                        (fold
                            (and)
                            true
                            [
                                (ref-AQP::URC_StakeCollectablePoolClassOk pool-id true)
                                (ref-AQP::URC_StakeCollectableMatchesPool pool-id asset-id)
                            ]
                        )
                        (if (= vacate-kind VACATE-KIND-DPNF)
                            (fold
                                (and)
                                true
                                [
                                    (ref-AQP::URC_StakeCollectablePoolClassOk pool-id false)
                                    (ref-AQP::URC_StakeCollectableMatchesPool pool-id asset-id)
                                ]
                            )
                            false
                        )
                    )
                )
            )
        )
    )
    (defun URC_NonceAmountsAreZeroSentinel:bool (amounts-array:[[integer]])
        @doc "True when every amount across the matrix is 0 — the OF sentinel (OF vacate carries no per-nonce amount)."
        (fold
            (and)
            true
            (map
                (lambda (row:[integer])
                    (fold (and) true (map (lambda (x:integer) (= x 0)) row))
                )
                amounts-array
            )
        )
    )
    (defun URC_VacatePoolTfIds:[string] (pool-id:string)
        @doc "The pool's DPTF vacate-lane ids: the native asset-id (always) + its F| frozen counterpart WHEN it \
            \ exists (DPTF::UR_Frozen → BAR if never frozen → dropped). Same existence-filter idea as the OF variant."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (asset-id:string (ref-AQP::UR_AQP|PoolAssetId pool-id))
            )
            (+
                [asset-id]
                (filter
                    (lambda (fid:string) (!= fid BAR))
                    [(ref-DPTF::UR_Frozen asset-id)]
                )
            )
        )
    )
    (defun URC_VacatePoolOfIds:[string] (pool-id:string)
        @doc "The pool's DPOF vacate-lane ids, matching the 3 OF-bearing aqp-classes exactly \
            \ (URC_StakeOrtoFungibleDpofMatchesPool): class 2 → the native ortofungible (the asset-id; special \
            \ Z|/H| are NOT accepted); class 0 → ONLY the sleeping (Z|) LP satellite; class 1 → the sleeping (Z|) \
            \ AND hibernation (H|) DPTF satellites. Satellites read via DPTF::UR_Sleeping / UR_Hibernation on the \
            \ DPTF asset-id (class 0/1 asset-id is a DPTF); BAR (not linked) dropped."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (c:integer (ref-AQP::UR_AQP|PoolAqpClass pool-id))
                (asset-id:string (ref-AQP::UR_AQP|PoolAssetId pool-id))
            )
            (if (= c 2)
                [asset-id]
                (filter
                    (lambda (sat-id:string) (!= sat-id BAR))
                    (if (= c 0)
                        [(ref-DPTF::UR_Sleeping asset-id)]
                        [(ref-DPTF::UR_Sleeping asset-id) (ref-DPTF::UR_Hibernation asset-id)]
                    )
                )
            )
        )
    )
    (defun URC_VacatePoolCollectableIds:[string] (pool-id:string)
        @doc "The pool's collectable vacate-lane id: the single collection = the pool asset-id."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            [(ref-AQP::UR_AQP|PoolAssetId pool-id)]
        )
    )
    (defun URC_ResolveOfDecimalAmountsFromTracker
        (
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
        )
        @doc "Derive whole-nonce decimal amounts from pool tracker for FVT vacate owner-row unwind. \
            \ Empty in, empty out."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (if (= (length owner-ids) 0)
                []
                (map
                    (lambda (idx:integer)
                        (map
                            (lambda (n:integer)
                                (ref-AQP::UR_AQP|DPOFTrackerBalance
                                    pool-id dpof-id (at idx owner-ids) (at idx beneficiary-ids) n
                                )
                            )
                            (at idx nonces-array)
                        )
                    )
                    (enumerate 0 (- (length owner-ids) 1))
                )
            )
        )
    )
    (defun UR_VacateInProgress:bool (pool-id:string)
        (at "vacate-in-progress" (UR_VacateSessionFields pool-id))
    )
    (defun UR_VacateSessionFields:object
        (pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (ref-AQP::UR_AQP|PoolVacateSession pool-id)
        )
    )
    (defun URC_VacateOrtoLegBeneficiaryOk:bool
        (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonces:[integer])
        @doc "Vacate: each DPOF nonce tracker row beneficiary-id must equal the supplied beneficiary-id. \
            \ TAUTOLOGY -- the ortofungible twin of URC_VacateCollectableLegBeneficiaryOk; see its note."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (l:integer (length nonces))
            )
            (fold
                (and)
                true
                (map
                    (lambda (idx:integer)
                        (let
                            (
                                (n:integer (at idx nonces))
                                (row-ben:string
                                    (ref-AQP::UR_AQP|DPOFTrackerBeneficiaryId pool-id dpof-id owner-id beneficiary-id n)
                                )
                            )
                            (= row-ben beneficiary-id)
                        )
                    )
                    (enumerate 0 (- l 1))
                )
            )
        )
    )
    (defun URC_VacateOrtoNoncesSufficient:bool
        (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonces:[integer] nonce-amounts:[decimal])
        @doc "Vacate: each DPOF nonce amount must equal full tracker row (no partial vacate)."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (l:integer (length nonces))
            )
            (fold
                (and)
                true
                (map
                    (lambda (idx:integer)
                        (let
                            (
                                (n:integer (at idx nonces))
                                (q:decimal (at idx nonce-amounts))
                                (bal:decimal
                                    (ref-AQP::UR_AQP|DPOFTrackerBalance pool-id dpof-id owner-id beneficiary-id n)
                                )
                            )
                            (= bal q)
                        )
                    )
                    (enumerate 0 (- l 1))
                )
            )
        )
    )
    (defun URC_VacateTfLegBalancesOk:bool
        (pool-id:string dptf-id:string owner-id:string beneficiary-id:string amount:decimal)
        @doc "Vacate: amount must equal full DPTFTracker row (no partial vacate); rollup must cover amount."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (staked-bal:decimal (ref-AQP::UR_AQP|DPTFTrackerBalance pool-id dptf-id owner-id beneficiary-id))
                (rollup-bal:decimal (ref-AQP::UR_AQP|BenDptfTotalBalance beneficiary-id dptf-id))
            )
            (fold (and) true [(> amount 0.0) (= amount staked-bal) (>= rollup-bal amount)])
        )
    )
    (defun URC_VacateCollectableLegBeneficiaryOk:bool
        (pool-id:string collectable-id:string son:bool owner-id:string beneficiary-id:string nonces:[integer])
        @doc "Vacate: each nonce tracker row beneficiary-id must equal the supplied beneficiary-id. \
            \ TAUTOLOGY -- see the note below; the real binding is enforced by the balance checks."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (l:integer (length nonces))
            )
            (fold
                (and)
                true
                (map
                    (lambda (idx:integer)
                        (let
                            (
                                (n:integer (at idx nonces))
                                (row-ben:string
                                    (if son
                                        (ref-AQP::UR_AQP|DPSFTrackerBeneficiaryId pool-id collectable-id owner-id beneficiary-id n)
                                        (ref-AQP::UR_AQP|DPNFTrackerBeneficiaryId pool-id collectable-id owner-id beneficiary-id n)
                                    )
                                )
                            )
                            (= row-ben beneficiary-id)
                        )
                    )
                    (enumerate 0 (- l 1))
                )
            )
        )
    )
    (defun URC_VacateCollectableNoncesSufficient:bool
        (pool-id:string collectable-id:string son:bool owner-id:string beneficiary-id:string nonces:[integer] nonce-amounts:[integer])
        @doc "Vacate: each nonce amount must equal full DPSF/DPNF tracker row (no partial vacate)."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (l:integer (length nonces))
            )
            (fold
                (and)
                true
                (map
                    (lambda (idx:integer)
                        (let
                            (
                                (n:integer (at idx nonces))
                                (q:integer (at idx nonce-amounts))
                                (bal:decimal
                                    (if son
                                        (ref-AQP::UR_AQP|DPSFTrackerBalance pool-id collectable-id owner-id beneficiary-id n)
                                        (ref-AQP::UR_AQP|DPNFTrackerBalance pool-id collectable-id owner-id beneficiary-id n)
                                    )
                                )
                            )
                            (= bal (dec q))
                        )
                    )
                    (enumerate 0 (- l 1))
                )
            )
        )
    )
    (defun URC_VacateCollectableRollupSufficient:bool
        (pool-id:string collectable-id:string son:bool owner-id:string beneficiary-id:string nonces:[integer] nonce-amounts:[integer])
        @doc "Vacate: each nonce has cross-pool Ben* nonce rollup amount ≥ vacate amount."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (l:integer (length nonces))
            )
            (fold
                (and)
                true
                (map
                    (lambda (idx:integer)
                        (let
                            (
                                (n:integer (at idx nonces))
                                (q:integer (at idx nonce-amounts))
                                (rollup-amt:integer
                                    (if son
                                        (ref-AQP::UR_AQP|BenDpsfNonceAmount beneficiary-id collectable-id n)
                                        (ref-AQP::UR_AQP|BenDpnfNonceAmount beneficiary-id collectable-id n)
                                    )
                                )
                            )
                            (>= rollup-amt q)
                        )
                    )
                    (enumerate 0 (- l 1))
                )
            )
        )
    )
    (defun URC_VacateTfLegsOk:bool
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "Full TF vacate: positive leg count ≤ VACATE-FULL-MAX-LEGS; each leg balance matches tracker + rollup."
        (let
            (
                (l:integer (length legs))
            )
            (fold
                (and)
                true
                [
                    (> l 0)
                    (<= l VACATE-FULL-MAX-LEGS)
                    (fold
                        (lambda (ok:bool leg:object{AcquisitionSchemasV10.VCT|VacateTfLeg})
                            (and
                                ok
                                (URC_VacateTfLegBalancesOk
                                    pool-id
                                    dptf-id
                                    (at "owner-id" leg)
                                    (at "beneficiary-id" leg)
                                    (at "balance" leg)
                                )
                            )
                        )
                        true
                        legs
                    )
                ]
            )
        )
    )
    (defun URC_VacateOrtoLegsOk:bool
        (pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string]
         nonces-array:[[integer]] nonce-amounts-array:[[decimal]])
        @doc "OF Legs vacate: bind every leg to real tracker rows — supplied beneficiary matches the tracker \
            \ row for (owner,beneficiary,nonce), and each amount equals the full staked balance (no partial, \
            \ no redirect to a non-staker). Point reads, gas-bounded by VACATE-GAS-MAX-OF."
        (let
            (
                (l:integer (length owner-ids))
            )
            (if (> l 0)
                (fold (and) true
                    (map
                        (lambda (idx:integer)
                            (and
                                (URC_VacateOrtoLegBeneficiaryOk
                                    pool-id dpof-id (at idx owner-ids) (at idx beneficiary-ids) (at idx nonces-array))
                                (URC_VacateOrtoNoncesSufficient
                                    pool-id dpof-id (at idx owner-ids) (at idx beneficiary-ids) (at idx nonces-array) (at idx nonce-amounts-array))
                            )
                        )
                        (enumerate 0 (- l 1))
                    )
                )
                true
            )
        )
    )
    (defun URC_VacateCollectableLegsOk:bool
        (pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string]
         nonces-array:[[integer]] amounts-array:[[integer]])
        @doc "DPSF/DPNF Legs vacate: bind every leg to real tracker rows — supplied beneficiary matches, each \
            \ amount equals the full staked balance, and the cross-pool rollup covers the amount. Point reads, gas-bounded."
        (let
            (
                (l:integer (length owner-ids))
            )
            (if (> l 0)
                (fold (and) true
                    (map
                        (lambda (idx:integer)
                            (fold (and) true
                                [
                                    (URC_VacateCollectableLegBeneficiaryOk
                                        pool-id collectable-id son (at idx owner-ids) (at idx beneficiary-ids) (at idx nonces-array))
                                    (URC_VacateCollectableNoncesSufficient
                                        pool-id collectable-id son (at idx owner-ids) (at idx beneficiary-ids) (at idx nonces-array) (at idx amounts-array))
                                    (URC_VacateCollectableRollupSufficient
                                        pool-id collectable-id son (at idx owner-ids) (at idx beneficiary-ids) (at idx nonces-array) (at idx amounts-array))
                                ]
                            )
                        )
                        (enumerate 0 (- l 1))
                    )
                )
                true
            )
        )
    )
    (defun URC_PoolFullyVacated:bool (pool-id:string)
        @doc "#FP1 pool-empty oracle. AMOUNT pools (class 0/1, nns = -1): every employed score has nzs-count = 0 — \
            \ amount stakes always score, so nzs is exact. NONCE pools (class 2/3/4): pool nns = 0 — the occupancy \
            \ counter of staked nonce positions, which counts GHOST nonces (0-score assets) that nzs would miss, \
            \ so a vacate can't finalize while ghost stake remains. Bounded point reads, no scan. Gates finalize."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (nns:integer (ref-AQP::UR_AQP|PoolNns pool-id))
            )
            (if (!= nns -1)
                (= nns 0)
                (let
                    (
                        (slots:[string]
                            [
                                (ref-AQP::UR_AQP|PoolScorePrimary pool-id)
                                (ref-AQP::UR_AQP|PoolScoreSecondary pool-id)
                                (ref-AQP::UR_AQP|PoolScoreTertiary pool-id)
                                (ref-AQP::UR_AQP|PoolScoreQuaternary pool-id)
                                (ref-AQP::UR_AQP|PoolScoreQuinary pool-id)
                                (ref-AQP::UR_AQP|PoolScoreSenary pool-id)
                                (ref-AQP::UR_AQP|PoolScoreSeptenary pool-id)
                            ]
                        )
                    )
                    (fold (and) true
                        (map
                            (lambda (score-id:string)
                                (if (= score-id BAR)
                                    true
                                    (= (ref-SCR::UR_SCR|ScoreNzsCount score-id) 0)
                                )
                            )
                            slots
                        )
                    )
                )
            )
        )
    )
    (defun URHC_VacateTfOwnerRows:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}]
        (pool-id:string dptf-id:string)
        @doc "TF vacate owner rows from URH_VacateTfInventory."
        (at "legs" (URH_VacateTfInventory pool-id dptf-id))
    )
    (defun URHC_VacateNonceOwnerRowsRaw:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}]
        (pool-id:string asset-id:string vacate-kind:integer)
        @doc "Grouped nonce vacate owner rows from VCT inventory URD (unexpanded). \
            \ \
            \ THE AGENCY OPERATOR'S OWN LEGS ARE EXCLUDED, and this is the single place that \
            \ does it -- every vacate path (full, batch, per-kind, legs) draws its rows from \
            \ here, so filtering at the source is what makes the exclusion unforgettable rather \
            \ than a rule each caller must remember. \
            \ \
            \ WHY VACATE MUST NOT TOUCH THEM. A DSA agency pool exists because its operator does \
            \ NOT own the asset; they bought the right to create it by locking collateral in, \
            \ and AQP-POOL::UEV_DelegationFloorOk keeps that lock on the unstake path. Vacate \
            \ does NOT travel that path -- it drives XE_ApplyCollectableStakeDelta directly -- \
            \ so without this filter a vacate would quietly return the very collateral the floor \
            \ exists to hold, and the lock would be bypassable in one call by the person it \
            \ binds. \
            \ \
            \ DELEGATORS ARE STILL FULLY VACATED. That is the point: vacate remains a real \
            \ wind-down of everyone else's position, and the agency simply survives it with no \
            \ delegators. The operator leaves through C_CloseAgency, which releases the floor \
            \ deliberately and records that it happened. \
            \ \
            \ A NO-OP ON EVERY ORDINARY POOL: delegation-operator is BAR there, and no owner-id \
            \ is ever BAR, so the filter removes nothing."
        (let*
            (
                (son:bool (UC_VacateKindSon vacate-kind))
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (operator:string (ref-AQP::UR_AQP|PoolDelegationOperator pool-id))
                (rows:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}]
                    (if (= vacate-kind VACATE-KIND-OF)
                        (at "legs" (URH_VacateOfInventory pool-id asset-id))
                        (at "legs" (URH_VacateCollectableInventory pool-id asset-id son))))
            )
            (filter (lambda (r:object{AcquisitionSchemasV10.VCT|VacateNonceLeg})
                        (!= (at "owner-id" r) operator))
                    rows)
        )
    )
    (defun URHC_VacateNonceOwnerRows:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}]
        (pool-id:string asset-id:string vacate-kind:integer)
        @doc "Nonce vacate owner rows gas-expanded for slice/full vacate chunk limits."
        (UC_ExpandNonceOwnerRowsForGasMax
            (URHC_VacateNonceOwnerRowsRaw pool-id asset-id vacate-kind)
            (UC_GasMaxForKind vacate-kind)
        )
    )
    (defun URH_VacateTrueFungiblePoolLegs:[object{AcquisitionSchemasV10.VCT|VacateTfLane}] (pool-id:string)
        @doc "PHASE-1 — the pool's DPTF lanes as {asset-id, legs}: ids from URC_VacatePoolTfIds, legs from \
            \ URHC_VacateTfOwnerRows. An empty lane → the consumer no-ops it."
        (let
            (
                (dptf-ids:[string] (URC_VacatePoolTfIds pool-id))
            )
            (map
                (lambda (dptf-id:string)
                    (UDC_VacateTfLane
                        dptf-id
                        (URHC_VacateTfOwnerRows pool-id dptf-id)
                    )
                )
                dptf-ids
            )
        )
    )
    (defun URH_VacateOrtoFungiblePoolLegs:[object{AcquisitionSchemasV10.VCT|VacateNonceLane}] (pool-id:string)
        @doc "PHASE-1 — the pool's DPOF lanes as {asset-id, legs}: ids from URC_VacatePoolOfIds, legs from \
            \ URHC_VacateNonceOwnerRowsRaw (kind OF)."
        (let
            (
                (dpof-ids:[string] (URC_VacatePoolOfIds pool-id))
            )
            (map
                (lambda (dpof-id:string)
                    (UDC_VacateNonceLane
                        dpof-id
                        (URHC_VacateNonceOwnerRowsRaw pool-id dpof-id VACATE-KIND-OF)
                    )
                )
                dpof-ids
            )
        )
    )
    (defun URH_VacateCollectablesPoolLegs:[object{AcquisitionSchemasV10.VCT|VacateNonceLane}] (pool-id:string son:bool)
        @doc "PHASE-1 — the pool's DPSF (son=true) / DPNF (son=false) collection lane as [{asset-id, legs}]: id \
            \ from URC_VacatePoolCollectableIds, legs from URHC_VacateNonceOwnerRowsRaw (kind DPSF/DPNF)."
        (let
            (
                (collectable-ids:[string] (URC_VacatePoolCollectableIds pool-id))
                (vacate-kind:integer (if son VACATE-KIND-DPSF VACATE-KIND-DPNF))
            )
            (map
                (lambda (collectable-id:string)
                    (UDC_VacateNonceLane
                        collectable-id
                        (URHC_VacateNonceOwnerRowsRaw pool-id collectable-id vacate-kind)
                    )
                )
                collectable-ids
            )
        )
    )
    (defun URHC_BuildVacateSlicePlan:object
        (pool-id:string asset-id:string vacate-kind:integer slice-count:integer)
        @doc "Slice plan from live pool inventory (URDC read + UC partition)."
        (if (= vacate-kind VACATE-KIND-TF)
            (UC_BuildTfVacateSlicePlanFromOwnerRows
                pool-id
                asset-id
                slice-count
                (URHC_VacateTfOwnerRows pool-id asset-id)
            )
            (UC_BuildNonceVacateSlicePlanFromOwnerRows
                pool-id
                asset-id
                vacate-kind
                slice-count
                (URHC_VacateNonceOwnerRows pool-id asset-id vacate-kind)
            )
        )
    )
    (defun URHC_VacateOwnerCountForKind:integer
        (pool-id:string asset-id:string vacate-kind:integer)
        @doc "Owner-row count from live vacate inventory — UI preflight before Full/Legs."
        (let
            (
                (son:bool (UC_VacateKindSon vacate-kind))
            )
            (if (= vacate-kind VACATE-KIND-TF)
                (at "leg-count" (URH_VacateTfInventory pool-id asset-id))
                (if (= vacate-kind VACATE-KIND-OF)
                    (at "leg-count" (URH_VacateOfInventory pool-id asset-id))
                    (at "leg-count" (URH_VacateCollectableInventory pool-id asset-id son))
                )
            )
        )
    )
    (defun URHC_VacateNonceTotalForKind:integer
        (pool-id:string asset-id:string vacate-kind:integer)
        @doc "Sum of nonces across all owner rows — gas unit for OF/DPSF/DPNF slice planning."
        (UC_OwnerRowNonceTotal (URHC_VacateNonceOwnerRowsRaw pool-id asset-id vacate-kind))
    )
    (defun URHC_VacateUnitCountForKind:integer
        (pool-id:string asset-id:string vacate-kind:integer)
        @doc "TF → owner count; OF/DPSF/DPNF → total nonce count (for UC_ComputeMinSliceCount)."
        (if (= vacate-kind VACATE-KIND-TF)
            (URHC_VacateOwnerCountForKind pool-id asset-id vacate-kind)
            (URHC_VacateNonceTotalForKind pool-id asset-id vacate-kind)
        )
    )
    (defun URH_VacateTfInventory:object (pool-id:string dptf-id:string)
        @doc "Live TF vacate inventory for <pool-id>/<dptf-id>: reads the active DPTF tracker rows and builds \
            \ per-owner TF legs. Being a live tracker read, a vacated leg zeroes its slot, so a re-read after a \
            \ partial vacate naturally returns the outstanding remains (the UI's 'construct remains' is implicit)."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (UDC_VacateTfInventory
                (map
                    (lambda (row:object)
                        (UDC_VacateTfLeg (at "owner-id" row) (at "beneficiary-id" row) (at "balance" row))
                    )
                    (ref-AQP::URH_AQP|ActiveDptfTrackerRows pool-id dptf-id)
                )
            )
        )
    )
    (defun URH_VacateOfNonceRows:[object{AcquisitionSchemasV10.VCT|VacateNonceRow}] (pool-id:string dpof-id:string)
        @doc "Live per-nonce OF vacate rows for <pool-id>/<dpof-id> from the active DPOF tracker."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (map
                (lambda (row:object)
                    (UDC_VacateNonceRow (at "owner-id" row) (at "beneficiary-id" row) (at "nonce" row) (at "balance" row))
                )
                (ref-AQP::URH_AQP|ActiveDpofTrackerRows pool-id dpof-id)
            )
        )
    )
    (defun URH_VacateOfInventory:object (pool-id:string dpof-id:string)
        @doc "Live OF vacate inventory: folds the per-nonce rows into per-owner nonce legs (legs + leg-count)."
        (UDC_VacateNonceLegInventory
            (fold
                (lambda (acc:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}] row:object{AcquisitionSchemasV10.VCT|VacateNonceRow})
                    (UC_MergeVacateNonceRowIntoLegs acc (at "owner-id" row) (at "beneficiary-id" row) (at "nonce" row) (at "balance" row))
                )
                []
                (URH_VacateOfNonceRows pool-id dpof-id)
            )
        )
    )
    (defun URH_VacateCollectableNonceRows:[object{AcquisitionSchemasV10.VCT|VacateNonceRow}]
        (pool-id:string collectable-id:string son:bool)
        @doc "Live per-nonce collectable vacate rows for <pool-id>/<collectable-id> (<son> selects the DPSF vs \
            \ DPNF active tracker)."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (map
                (lambda (row:object)
                    (UDC_VacateNonceRow (at "owner-id" row) (at "beneficiary-id" row) (at "nonce" row) (at "balance" row))
                )
                (if son
                    (ref-AQP::URH_AQP|ActiveDpsfTrackerRows pool-id collectable-id)
                    (ref-AQP::URH_AQP|ActiveDpnfTrackerRows pool-id collectable-id)
                )
            )
        )
    )
    (defun URH_VacateCollectableInventory:object
        (pool-id:string collectable-id:string son:bool)
        @doc "Live collectable vacate inventory: folds the per-nonce rows into per-owner nonce legs (legs + leg-count)."
        (UDC_VacateNonceLegInventory
            (fold
                (lambda (acc:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}] row:object{AcquisitionSchemasV10.VCT|VacateNonceRow})
                    (UC_MergeVacateCollectableRowIntoLegs acc (at "owner-id" row) (at "beneficiary-id" row) (at "nonce" row) (at "balance" row))
                )
                []
                (URH_VacateCollectableNonceRows pool-id collectable-id son)
            )
        )
    )
    (defun UEV_ExecutorIzVacatePoolOwner (executor:string pool-id:string)
        @doc "BINDS <executor> to the pool's canonical owner konto -- the SAME value \
            \ CAP_VctVacatePoolOwner resolves and key-checks, read through the same \
            \ ref-AQP::URC_AqpOwnerKonto so the two can never disagree. \
            \ \
            \ It does NOT replace that gate. CAP_VctVacatePoolOwner proves the signer holds the \
            \ owner's key; this proves the account the caller NAMED is that owner. Both are \
            \ needed and they are different questions: an AQP pool's owner is derived from the \
            \ canonical ASSET, which for a sovereign asset is a SMART account whose key a human \
            \ holds -- so the key check passes for an account the caller never names. That is \
            \ HANDOFF 4g, and it is the same reasoning AQP-POOL's own UEV_ExecutorIzPoolOwner \
            \ carries; this is its local twin, declared here because 03_AQP does not expose it \
            \ on AcquisitionPoolsV1. \
            \ (patron/executor canon 2.2, indirect route named, 2026-09-22.)"
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (enforce (= executor (ref-AQP::URC_AqpOwnerKonto pool-id))
                (format "Executor {} is not the owner of pool {} (owner is {})"
                    [executor pool-id (ref-AQP::URC_AqpOwnerKonto pool-id)]))
        )
    )
    (defun CAP_VctVacatePoolOwner (pool-id:string)
        @doc "Vacate operations require tx sender ownership of the pool's canonical owner konto."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-AQP::URC_AqpOwnerKonto pool-id))
        )
    )
    (defun UEV_TrueFungibleStakeNotReserved (dptf-id:string)
        @doc "Enforce <dptf-id> is not a reserved (R|) token — reserved DPTFs cannot be vacated."
        (enforce (not (= (take 2 dptf-id) "R|")) "Reserved DPTF (R|) cannot be vacated")
    )
    (defun XI_SetPoolFvtsVacateFrozen:string (pool-id:string frozen:bool)
        @doc "Freeze (frozen=true at begin) / unfreeze (false at finalize) collect + inject on every FVT the \
            \ vacating pool's employed scores link to: walk URC_PoolActiveScoreIds → UR_SCR|ScoreFvtLink (BAR \
            \ dropped) → distinct FVTs → FVT::XE_SetFvtVacateFrozen. Bounded (≤7 scores). The FVTs are the pool's \
            \ own, so this never freezes another pool. Stake/unstake are frozen pool-side (PoolVacateInProgress)."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV12} AQP-FVT)
                (fvt-ids:[string]
                    (distinct
                        (filter
                            (lambda (fid:string) (!= fid BAR))
                            (map
                                (lambda (score-id:string) (ref-SCR::UR_SCR|ScoreFvtLink score-id))
                                (ref-AQP::URC_PoolActiveScoreIds pool-id)
                            )
                        )
                    )
                )
            )
            (do
                (map
                    (lambda (fvt-id:string) (ref-FVT::XE_SetFvtVacateFrozen fvt-id frozen))
                    fvt-ids
                )
                "pool-fvts-freeze-set"
            )
        )
    )
    (defun XI_EnsureVacateBegun:string (pool-id:string)
        @doc "If vacate not in progress: set vacate-in-progress, disable pool stake (stake+unstake are then blocked \
            \ pool-side), AND freeze collect + inject on the pool's employed-score FVTs (XI_SetPoolFvtsVacateFrozen)."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (if (UR_VacateInProgress pool-id)
                "already-begun"
                (do
                    (ref-AQP::XE_SetVacateJobState pool-id true)
                    (if (ref-AQP::UR_AQP|PoolStakeEnabled pool-id)
                        (ref-AQP::XB_SetPoolStakeEnabled pool-id false)
                        true
                    )
                    (XI_SetPoolFvtsVacateFrozen pool-id true)
                    "begun"
                )
            )
        )
    )
    (defun XI_ClearVacateInProgress:string (pool-id:string)
        @doc "Abort/clear: clear vacate-in-progress AND unfreeze the pool's FVTs (collect+inject). Stake stays \
            \ disabled (ops re-enable via C_EnablePoolStake) — matches C_AbortVacate semantics."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (ref-AQP::XE_SetVacateJobState pool-id false)
            (XI_SetPoolFvtsVacateFrozen pool-id false)
        )
    )
    (defun XI_MaybeFinalizeVacate:string
        (
            pool-id:string
            asset-id:string
            vacate-kind:integer
            finalize:bool
        )
        @doc "If finalize=true AND the pool is verified empty (URC_PoolFullyVacated — every employed score \
            \ nzs=0, so both LP streams are empty): clear vacate-in-progress and unfreeze the pool's FVTs. \
            \ STAKE IS NOT RE-ENABLED — see below. If finalize is requested but inventory remains, the session \
            \ continues (finalize is honoured only when truly empty — audit H3 / fix #6). Write path; the \
            \ emptiness check is a bounded ≤7 point-read URC (no scan, no enforce). asset-id/vacate-kind kept \
            \ for call-site stability. \
            \ \
            \ A SUCCESSFUL VACATE LEAVES THE POOL SHUT, AND THE MODULE USED TO DISAGREE WITH ITSELF ABOUT \
            \ THIS. XI_ClearVacateInProgress — the ABORT exit — has always ended 'Stake stays disabled (ops \
            \ re-enable via C_EnablePoolStake)'. This exit re-enabled it automatically, so a vacate that \
            \ FAILED stayed locked while one that SUCCEEDED sprang open: the opposite ordering of caution. \
            \ \
            \ Owner ruling, 2026-10-30: 'The pool owner has to manually re allow stacking after a vacate \
            \ event.' The point of vacating is to reach an empty, quiet pool and then do score work without \
            \ anyone staking into it mid-way; an automatic reopen is a race against the operator's own next \
            \ step. Clearing the flag still reports the campaign finished — observers see vacate-in-flight, \
            \ then vacate-done-awaiting-reopen — which is the whole reason the flag is worth its writes."
        (if (and finalize (URC_PoolFullyVacated pool-id))
            (let
                (
                    (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                )
                (ref-AQP::XE_SetVacateJobState pool-id false)
                (XI_SetPoolFvtsVacateFrozen pool-id false)
                "finalized"
            )
            (if finalize "finalize-deferred-inventory-remains" "continued")
        )
    )
    (defun XI_3|RpsVacatePreZero:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string settle-bundle:object)
        @doc "TF vacate RPS prelude: bank pending at OLD deb per score plan. Skips ghost-TVL sync and row ensure."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (settle-plans:[object] (at "settle-plans" settle-bundle))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (map
                (lambda (plan:object)
                    (RPS.XE_BankScorePendingRewards beneficiary-id pool-id plan)
                )
                settle-plans
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                0.0
                AQP|SC_NAME
                trigger
                [pool-id beneficiary-id "vacate-rps-pre-zero"]
            )
        )
    )
    (defun XI_2|SettleBeneficiaryRewardsOnly:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string beneficiary-id:string)
        @doc "Vacate-v2 §4 settle-on-last-drain: preserve ONE beneficiary's pending rewards into unclaimed \
            \ WITHOUT touching their score. The asset-agnostic reward triple — Bank (XI_3|RpsVacatePreZero, \
            \ settle pending at live deb) -> Book (XE_BookStakeUnclaimedCounts, unclaimed-count hygiene) -> \
            \ Checkpoint (XE_CheckpointStakeRps, advance RPS) — identical to the v1 beneficiary unwind's reward \
            \ steps but WITHOUT XE_ApplyStakeDelta and WITHOUT the rollup/anchor legs (those are asset-specific \
            \ and handled per-position in the drain). MUST run BEFORE the fast-vacate generation bump: Bank reads \
            \ the beneficiary's LIVE per-user deb, so a stale/zeroed score would bank 0. Same depth-2 no-self-cap \
            \ convention as XI_2|Vacate*BeneficiaryUnwind — the XE_ forward calls each enforce their own IMC."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (settle-bundle:object (RPS.URHC_BuildStakeSettleBundle pool-id beneficiary-id))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (XI_3|RpsVacatePreZero beneficiary-id pool-id settle-bundle)
                    (RPS.XE_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
                    (RPS.XE_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
                ]
                []
            )
        )
    )
    (defun XI_2|VacateTrueFungibleBeneficiaryUnwind:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @doc "TF vacate per beneficiary: rollup → RPS bank → ANK → SCORE unstake → RPS book+checkpoint."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV12} AQP-FVT)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (settle-bundle:object
                    (RPS.URHC_BuildStakeSettleBundle pool-id beneficiary-id)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-AQP::XE_TrueFungibleBeneficiaryRollup
                        pool-id "" beneficiary-id dptf-id amount false
                    )
                    (XI_3|RpsVacatePreZero beneficiary-id pool-id settle-bundle)
                    (ref-FVT::XE_RefreshTrueFungibleStakeAnchors beneficiary-id dptf-id)
                    (ref-SCR::XE_ApplyTrueFungibleStakeDelta
                        pool-id beneficiary-id dptf-id amount false
                        (ref-AQP::URC_PoolActiveScoreIds pool-id)
                        (ref-AQP::URC_DptfStakeIsNativeLeg dptf-id)
                    )
                    (RPS.XE_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
                    (RPS.XE_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
                ]
                []
            )
        )
    )
    (defun XI_1|VacateTrueFungibleUnwindFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "TF vacate phases 2–4: write-only tracker zero per leg; beneficiary unwind deduped by unique beneficiary."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiariesFromLegs legs))
                (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (leg:object{AcquisitionSchemasV10.VCT|VacateTfLeg})
                            (ref-AQP::XE_ZeroDptfTrackerSlot
                                pool-id
                                (at "owner-id" leg)
                                (at "beneficiary-id" leg)
                                dptf-id
                            )
                        )
                        legs
                    )
                )
                (score-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (beneficiary-id:string)
                            (XI_2|VacateTrueFungibleBeneficiaryUnwind
                                pool-id
                                beneficiary-id
                                dptf-id
                                (UC_VacateSumAmountForBeneficiaryFromLegs beneficiary-id legs)
                            )
                        )
                        unique-beneficiaries
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators (+ tracker-ocs score-ocs) [])
        )
    )
    (defun XI_VacateTrueFungibleFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "TF vacate CONSUMER (per DPTF asset) — no scan. Phases 2–4 unwind from the pre-built leg list, then \
            \ phase 0 bulk TFT transfer last. Empty legs → no-op (the batch core is not empty-safe: a zero-leg \
            \ TF vacate would hit a 0.0 debit and abort)."
        (require-capability (P|VCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (unwind-oc:object{IgnisCollectorV4.OutputCumulator}
                        (XI_1|VacateTrueFungibleUnwindFromLegs pool-id dptf-id legs)
                    )
                    (bulk-arr:object (UC_VacateTfLegsToTftBulkArrays legs))
                    (bulk-oc:object{IgnisCollectorV4.OutputCumulator}
                        (ref-TFT::C_MultiBulkTransfer
                            AQP|SC_NAME
                            AQP|SC_NAME
                            (at "receiver-array" bulk-arr)
                            [dptf-id]
                            (at "transfer-amount-array" bulk-arr)
                        )
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [unwind-oc bulk-oc] [])
            )
        )
    )
    (defun XI_1|DrainTrueFungibleFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "Vacate-v2 TF DRAIN phases 2-4 (no score delta). Per leg: zero the tracker row (nns--/unn--) AND \
            \ decrement the cross-pool rollup by the leg amount (amount-linear; owner-id unused in the bump). \
            \ THEN — unn is now decremented — for each unique beneficiary whose unn hit 0 (their LAST position \
            \ drained) refresh anchors + settle their rewards ONCE. Beneficiaries still holding positions are \
            \ left untouched (settled on their own last drain). The per-user score is NEVER decremented here: it \
            \ stays live so this-round settles bank the correct deb, then the finalize generation bump zeroes it \
            \ lazily and the nuke bulk-zeroes the aggregate. Nested lets force the tracker side effects to land \
            \ before the unn==0 gate is read."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV12} AQP-FVT)
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiariesFromLegs legs))
            )
            (let
                (
                    (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                        (map
                            (lambda (leg:object{AcquisitionSchemasV10.VCT|VacateTfLeg})
                                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                    [
                                        (ref-AQP::XE_ZeroDptfTrackerSlot
                                            pool-id (at "owner-id" leg) (at "beneficiary-id" leg) dptf-id)
                                        (ref-AQP::XE_TrueFungibleBeneficiaryRollup
                                            pool-id (at "owner-id" leg) (at "beneficiary-id" leg)
                                            dptf-id (at "balance" leg) false)
                                    ]
                                    []
                                )
                            )
                            legs
                        )
                    )
                )
                (let
                    (
                        (settle-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                            (map
                                (lambda (beneficiary-id:string)
                                    (if (= (ref-AQP::UR_AQP|UserUnn pool-id beneficiary-id) 0)
                                        (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                            [
                                                (XI_2|SettleBeneficiaryRewardsOnly pool-id beneficiary-id)
                                                (ref-FVT::XE_RefreshTrueFungibleStakeAnchors beneficiary-id dptf-id)
                                            ]
                                            []
                                        )
                                        (UC_EmptyOc)
                                    )
                                )
                                unique-beneficiaries
                            )
                        )
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators (+ tracker-ocs settle-ocs) [])
                )
            )
        )
    )
    (defun XI_DrainTrueFungibleFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        @doc "Vacate-v2 TF DRAIN CONSUMER (per DPTF asset) — no scan. Phases 2-4 drain-unwind from the pre-built \
            \ leg list, then phase 0 bulk TFT transfer back to owners last. Empty legs -> no-op. NO finalize: the \
            \ drain leaves the pool frozen; C_FinalizeVacate (nuke) re-enables it once nns==0. require P|VCT|RECIPE."
        (require-capability (P|VCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (unwind-oc:object{IgnisCollectorV4.OutputCumulator}
                        (XI_1|DrainTrueFungibleFromLegs pool-id dptf-id legs)
                    )
                    (bulk-arr:object (UC_VacateTfLegsToTftBulkArrays legs))
                    (bulk-oc:object{IgnisCollectorV4.OutputCumulator}
                        (ref-TFT::C_MultiBulkTransfer
                            AQP|SC_NAME
                            AQP|SC_NAME
                            (at "receiver-array" bulk-arr)
                            [dptf-id]
                            (at "transfer-amount-array" bulk-arr)
                        )
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [unwind-oc bulk-oc] [])
            )
        )
    )
    (defun XI_VacateOrtoFungibleFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "OF vacate CONSUMER (per DPOF asset) — no scan. Unpack the pre-built nonce legs (owner/beneficiary/ \
            \ nonces + the real per-nonce decimal amounts the PHASE-1 URD scan already read off the tracker) into \
            \ the batch arrays and run bulk custody-return + unwind (XI_VacateOrtoFungibleBatch). Empty legs → \
            \ no-op (the batch core is not empty-safe: empty owner-ids → enumerate 0 -1 → out-of-bounds). \
            \ require P|VCT|RECIPE."
        (require-capability (P|VCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (XI_VacateOrtoFungibleBatch patron pool-id dpof-id
                (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "owner-id" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "nonces" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "amounts" l)) legs)
            )
        )
    )
    (defun XI_VacateCollectablesFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        @doc "DPSF/DPNF vacate CONSUMER (per collection, son=DPSF/DPNF) — no scan. Unpack the pre-built nonce legs \
            \ into the batch arrays (collectable units are whole → floor the decimal amounts) and run bulk \
            \ custody-return + unwind (XI_VacateCollectableBatch). Empty legs → no-op. require P|VCT|RECIPE."
        (require-capability (P|VCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (XI_VacateCollectableBatch pool-id collectable-id son
                (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "owner-id" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (at "nonces" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV10.VCT|VacateNonceLeg}) (map (lambda (q:decimal) (floor q)) (at "amounts" l))) legs)
            )
        )
    )
    (defun XI_VacateTrueFungiblePoolLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string lanes:[object{AcquisitionSchemasV10.VCT|VacateTfLane}])
        @doc "TF-lane POOL consumer — no scan. Run XI_VacateTrueFungibleFromLegs on every pre-scanned DPTF lane \
            \ (native / F| frozen) and concatenate. Empty lane list → empty Oc. require P|VCT|RECIPE."
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (if (= (length lanes) 0)
                (UC_EmptyOc)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    (map
                        (lambda (lane:object{AcquisitionSchemasV10.VCT|VacateTfLane})
                            (XI_VacateTrueFungibleFromLegs pool-id (at "asset-id" lane) (at "legs" lane)))
                        lanes)
                    [])
            )
        )
    )
    (defun XI_VacateOrtoFungiblePoolLegs:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string lanes:[object{AcquisitionSchemasV10.VCT|VacateNonceLane}])
        @doc "OF-lane POOL consumer — no scan. Run XI_VacateOrtoFungibleFromLegs on every pre-scanned DPOF lane \
            \ (Z|/H| satellite or class-2 standalone) and concatenate. Empty → empty Oc. require P|VCT|RECIPE."
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (if (= (length lanes) 0)
                (UC_EmptyOc)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    (map
                        (lambda (lane:object{AcquisitionSchemasV10.VCT|VacateNonceLane})
                            (XI_VacateOrtoFungibleFromLegs patron pool-id (at "asset-id" lane) (at "legs" lane)))
                        lanes)
                    [])
            )
        )
    )
    (defun XI_VacateCollectablesPoolLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string son:bool lanes:[object{AcquisitionSchemasV10.VCT|VacateNonceLane}])
        @doc "Collectable-lane POOL consumer — no scan. Run XI_VacateCollectablesFromLegs (son) on every \
            \ pre-scanned DPSF/DPNF lane and concatenate. Empty → empty Oc. require P|VCT|RECIPE."
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (if (= (length lanes) 0)
                (UC_EmptyOc)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    (map
                        (lambda (lane:object{AcquisitionSchemasV10.VCT|VacateNonceLane})
                            (XI_VacateCollectablesFromLegs pool-id (at "asset-id" lane) son (at "legs" lane)))
                        lanes)
                    [])
            )
        )
    )
    (defun XI_2|VacateOrtoFungibleScoreUnwind:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            beneficiary-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
        )
        @doc "Level-2 per-beneficiary OF score unwind: settle at the pre-zero RPS, apply the negative OF stake \
            \ delta across the pool's active scores, book unclaimed counts, and re-checkpoint RPS. Returns the \
            \ concatenated IGNIS cumulator."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (settle-bundle:object
                    (RPS.URHC_BuildStakeSettleBundle pool-id beneficiary-id)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (XI_3|RpsVacatePreZero beneficiary-id pool-id settle-bundle)
                    (ref-SCR::XE_ApplyOrtoFungibleStakeDelta
                        pool-id beneficiary-id dpof-id nonces nonce-amounts false
                        (ref-AQP::URC_PoolActiveScoreIds pool-id)
                    )
                    (RPS.XE_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
                    (RPS.XE_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
                ]
                []
            )
        )
    )
    (defun XI_2|VacateCollectableScoreUnwind:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
        )
        @doc "Level-2 per-beneficiary collectable (SF/NF) score unwind: settle at the pre-zero RPS, refresh the \
            \ stake anchors, apply the negative collectable stake delta across active scores, book unclaimed \
            \ counts, and re-checkpoint RPS. Returns the concatenated IGNIS cumulator."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV12} AQP-FVT)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (settle-bundle:object
                    (RPS.URHC_BuildStakeSettleBundle pool-id beneficiary-id)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (XI_3|RpsVacatePreZero beneficiary-id pool-id settle-bundle)
                    (ref-FVT::XE_RefreshCollectableStakeAnchors beneficiary-id collectable-id son nonces nonce-amounts false)
                    (ref-SCR::XE_ApplyCollectableStakeDelta
                        pool-id beneficiary-id collectable-id son nonces nonce-amounts false
                        (ref-AQP::URC_PoolActiveScoreIds pool-id)
                    )
                    (RPS.XE_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
                    (RPS.XE_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
                ]
                []
            )
        )
    )
    (defun XI_1|VacateOrtoFungibleUnwindBatch:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            nonce-amounts-array:[[decimal]]
        )
        @doc "Level-1 OF unwind batch: drain each owner row's DPOF pool tracker + beneficiary rollup, then run \
            \ the level-2 score unwind once per unique beneficiary. Concatenates every leg's IGNIS cumulator."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (L:integer (length owner-ids))
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiaries beneficiary-ids))
                (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (idx:integer)
                            (ref-AQP::XE_OrtoFungiblePoolTracker
                                pool-id
                                (at idx owner-ids)
                                (at idx beneficiary-ids)
                                dpof-id
                                (at idx nonces-array)
                                (at idx nonce-amounts-array)
                                false
                            )
                        )
                        (enumerate 0 (- L 1))
                    )
                )
                (score-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (beneficiary-id:string)
                            (let
                                (
                                    (merged:object
                                        (UC_VacateMergeDecimalNonceRowsForBeneficiary
                                            beneficiary-id beneficiary-ids nonces-array nonce-amounts-array
                                        )
                                    )
                                )
                                (XI_2|VacateOrtoFungibleScoreUnwind
                                    pool-id
                                    beneficiary-id
                                    dpof-id
                                    (at "nonces" merged)
                                    (at "amounts" merged)
                                )
                            )
                        )
                        unique-beneficiaries
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators (+ tracker-ocs score-ocs) [])
        )
    )
    (defun XI_1|VacateCollectableUnwindBatch:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        @doc "Level-1 collectable (SF/NF) unwind batch: drain each owner row's collectable pool tracker + \
            \ beneficiary rollup, then run the level-2 score unwind once per unique beneficiary. Concatenates \
            \ every leg's IGNIS cumulator."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (L:integer (length owner-ids))
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiaries beneficiary-ids))
                (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (idx:integer)
                            (let
                                (
                                    (ns:[integer] (at idx nonces-array))
                                    (ams:[integer] (at idx amounts-array))
                                )
                                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                    [
                                        (ref-AQP::XE_CollectablePoolTracker
                                            pool-id
                                            (at idx owner-ids)
                                            (at idx beneficiary-ids)
                                            collectable-id
                                            son
                                            ns
                                            ams
                                            false
                                        )
                                        (ref-AQP::XE_CollectableBeneficiaryRollup
                                            pool-id
                                            (at idx owner-ids)
                                            (at idx beneficiary-ids)
                                            collectable-id
                                            son
                                            ns
                                            ams
                                            false
                                        )
                                    ]
                                    []
                                )
                            )
                        )
                        (enumerate 0 (- L 1))
                    )
                )
                (score-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (beneficiary-id:string)
                            (let
                                (
                                    (merged:object
                                        (UC_VacateMergeIntNonceRowsForBeneficiary
                                            beneficiary-id beneficiary-ids nonces-array amounts-array
                                        )
                                    )
                                )
                                (XI_2|VacateCollectableScoreUnwind
                                    pool-id
                                    beneficiary-id
                                    collectable-id
                                    son
                                    (at "nonces" merged)
                                    (at "amounts" merged)
                                )
                            )
                        )
                        unique-beneficiaries
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators (+ tracker-ocs score-ocs) [])
        )
    )
    (defun XI_VacateOrtoFungibleBatch:object{IgnisCollectorV4.OutputCumulator}
        (patron:string 
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            nonce-amounts-array:[[decimal]]
        )
        @doc "Top-level OF vacate batch write (require P|VCT|RECIPE): bulk-transfers each owner's DPOF nonces \
            \ back out of the pool SC, then runs the level-1 unwind batch (tracker/rollup drain + per-beneficiary \
            \ score unwind). Concatenates the transfer + unwind IGNIS cumulators."
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (bulk:object (UC_VacateMergeNonceRowsByDestination
                                 (UC_VacateOrtoDestinations owner-ids beneficiary-ids) nonces-array))
                (bulk-oc:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPOF::C_BulkTransfer patron AQP|SC_NAME
                        (at "destinations" bulk)
                        dpof-id (at "nonces-array" bulk) true)
                )
                (unwind-oc:object{IgnisCollectorV4.OutputCumulator}
                    (XI_1|VacateOrtoFungibleUnwindBatch
                        pool-id dpof-id owner-ids beneficiary-ids nonces-array nonce-amounts-array
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [bulk-oc unwind-oc] [])
        )
    )
    (defun XI_VacateCollectableBatch:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        @doc "Top-level collectable (SF/NF) vacate batch write (require P|VCT|RECIPE): bulk-transfers each \
            \ owner's nonces/amounts back out of the pool SC, then runs the level-1 unwind batch. Concatenates \
            \ the transfer + unwind IGNIS cumulators."
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (bulk:object (UC_VacateMergeIntRowsByDestination owner-ids nonces-array amounts-array))
                (bulk-oc:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPDC-T::C_BulkTransfer
                        AQP|SC_NAME AQP|SC_NAME (at "destinations" bulk) collectable-id son
                        (at "nonces-array" bulk) (at "amounts-array" bulk) true
                    )
                )
                (unwind-oc:object{IgnisCollectorV4.OutputCumulator}
                    (XI_1|VacateCollectableUnwindBatch
                        pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [bulk-oc unwind-oc] [])
        )
    )
    (defun XI_1|DrainOrtoFungibleUnwindBatch:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            nonce-amounts-array:[[decimal]]
        )
        @doc "Vacate-v2 OF DRAIN unwind (no score delta). Phase A per leg: XE_OrtoFungiblePoolTracker(dir=false) \
            \ clears the tracker rows (nns--/unn-- per whole nonce). Phase B — unn now reflects the drain: settle \
            \ ONCE each beneficiary whose unn hit 0 (XI_2|SettleBeneficiaryRewardsOnly). OF has NO rollup and NO \
            \ anchor refresh. NO ApplyStakeDelta — the per-user score stays live for the finalize generation bump. \
            \ Nested lets force the tracker side effects before the unn==0 gate is read."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (L:integer (length owner-ids))
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiaries beneficiary-ids))
            )
            (let
                (
                    (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                        (map
                            (lambda (idx:integer)
                                (ref-AQP::XE_OrtoFungiblePoolTracker
                                    pool-id (at idx owner-ids) (at idx beneficiary-ids)
                                    dpof-id (at idx nonces-array) (at idx nonce-amounts-array) false)
                            )
                            (enumerate 0 (- L 1))
                        )
                    )
                )
                (let
                    (
                        (settle-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                            (map
                                (lambda (beneficiary-id:string)
                                    (if (= (ref-AQP::UR_AQP|UserUnn pool-id beneficiary-id) 0)
                                        (XI_2|SettleBeneficiaryRewardsOnly pool-id beneficiary-id)
                                        (UC_EmptyOc)
                                    )
                                )
                                unique-beneficiaries
                            )
                        )
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators (+ tracker-ocs settle-ocs) [])
                )
            )
        )
    )
    (defun XI_DrainOrtoFungibleBatch:object{IgnisCollectorV4.OutputCumulator}
        (patron:string 
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            nonce-amounts-array:[[decimal]]
        )
        @doc "Vacate-v2 OF DRAIN batch (require P|VCT|RECIPE): bulk-transfer each owner's DPOF nonces back out of \
            \ the pool SC, then the drain unwind (tracker-clear + settle-once). NO score delta, NO finalize."
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (bulk:object (UC_VacateMergeNonceRowsByDestination
                                 (UC_VacateOrtoDestinations owner-ids beneficiary-ids) nonces-array))
                (bulk-oc:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPOF::C_BulkTransfer patron AQP|SC_NAME
                        (at "destinations" bulk)
                        dpof-id (at "nonces-array" bulk) true)
                )
                (unwind-oc:object{IgnisCollectorV4.OutputCumulator}
                    (XI_1|DrainOrtoFungibleUnwindBatch
                        pool-id dpof-id owner-ids beneficiary-ids nonces-array nonce-amounts-array)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [bulk-oc unwind-oc] [])
        )
    )
    (defun XI_1|DrainCollectableUnwindBatch:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        @doc "Vacate-v2 collectable (SF/NF) DRAIN unwind (no score delta). Phase A per leg: clear the tracker \
            \ (XE_CollectablePoolTracker dir=false -> nns--/unn--) + decrement the beneficiary rollup + refresh \
            \ anchors (per-nonce, delta-based, so per leg). Phase B — unn now reflects the drain: settle ONCE each \
            \ beneficiary whose unn hit 0. NO ApplyStakeDelta. The anchor refresh does NOT write the per-user deb \
            \ (verified), so running it in phase A before the last-drain Bank is safe. Nested lets order the \
            \ tracker side effects before the unn==0 gate."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV12} AQP-FVT)
                (L:integer (length owner-ids))
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiaries beneficiary-ids))
            )
            (let
                (
                    (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                        (map
                            (lambda (idx:integer)
                                (let
                                    (
                                        (ns:[integer] (at idx nonces-array))
                                        (ams:[integer] (at idx amounts-array))
                                    )
                                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                        [
                                            (ref-AQP::XE_CollectablePoolTracker
                                                pool-id (at idx owner-ids) (at idx beneficiary-ids)
                                                collectable-id son ns ams false)
                                            (ref-AQP::XE_CollectableBeneficiaryRollup
                                                pool-id (at idx owner-ids) (at idx beneficiary-ids)
                                                collectable-id son ns ams false)
                                            (ref-FVT::XE_RefreshCollectableStakeAnchors
                                                (at idx beneficiary-ids) collectable-id son ns ams false)
                                        ]
                                        []
                                    )
                                )
                            )
                            (enumerate 0 (- L 1))
                        )
                    )
                )
                (let
                    (
                        (settle-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                            (map
                                (lambda (beneficiary-id:string)
                                    (if (= (ref-AQP::UR_AQP|UserUnn pool-id beneficiary-id) 0)
                                        (XI_2|SettleBeneficiaryRewardsOnly pool-id beneficiary-id)
                                        (UC_EmptyOc)
                                    )
                                )
                                unique-beneficiaries
                            )
                        )
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators (+ tracker-ocs settle-ocs) [])
                )
            )
        )
    )
    (defun XI_DrainCollectableBatch:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        @doc "Vacate-v2 collectable DRAIN batch (require P|VCT|RECIPE): bulk-transfer each owner's nonces/amounts \
            \ back out of the pool SC, then the drain unwind (tracker-clear + rollup + anchor refresh + settle- \
            \ once). NO score delta, NO finalize."
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (bulk:object (UC_VacateMergeIntRowsByDestination owner-ids nonces-array amounts-array))
                (bulk-oc:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPDC-T::C_BulkTransfer
                        AQP|SC_NAME AQP|SC_NAME (at "destinations" bulk) collectable-id son
                        (at "nonces-array" bulk) (at "amounts-array" bulk) true
                    )
                )
                (unwind-oc:object{IgnisCollectorV4.OutputCumulator}
                    (XI_1|DrainCollectableUnwindBatch
                        pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [bulk-oc unwind-oc] [])
        )
    )
    (defun XB_VacateTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (executor:string pool-id:string)
        @doc "Vacate rehaul — external per-kind TF vacate for a whole pool (both internal + external, hence XB). \
            \ 2-phase: SCAN every live DPTF lane (URH_VacateTrueFungiblePoolLegs: native + F| frozen) → CONSUME \
            \ (XI_VacateTrueFungiblePoolLegs). The pool's DPOF satellites (Z|/H|) are vacated by XB_VacateOrtoFungible; \
            \ use CC_FullVacate to empty a whole pool of any class in one call."
        (P|UEV_IMC)
        (with-capability (VCT|C>VACATE executor pool-id)
            (XI_VacateTrueFungiblePoolLegs pool-id (URH_VacateTrueFungiblePoolLegs pool-id))
        )
    )
    (defun XB_VacateOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string dpof-id:string)
        @doc "Vacate rehaul — external per-kind OF vacate for ONE OF asset of a pool (both internal + external). \
            \ 2-phase: SCAN that asset's legs (URHC_VacateNonceOwnerRowsRaw) → CONSUME (XI_VacateOrtoFungibleFromLegs). \
            \ A class-1 pool has TF + ≥1 OF satellite; call per satellite, or use CC_FullVacate for the whole pool."
        (P|UEV_IMC)
        (with-capability (VCT|C>VACATE executor pool-id)
            (XI_VacateOrtoFungibleFromLegs patron pool-id dpof-id
                (URHC_VacateNonceOwnerRowsRaw pool-id dpof-id VACATE-KIND-OF))
        )
    )
    (defun XB_VacateSemiFungible:object{IgnisCollectorV4.OutputCumulator}
        (executor:string pool-id:string dpsf-id:string)
        @doc "Vacate rehaul — external per-kind DPSF (semi-fungible collection) vacate for ONE collectable of a \
            \ pool. 2-phase: SCAN (URHC_VacateNonceOwnerRowsRaw, DPSF) → CONSUME (XI_VacateCollectablesFromLegs, \
            \ son=true). Use CC_FullVacate to empty the whole pool in one call."
        (P|UEV_IMC)
        (with-capability (VCT|C>VACATE executor pool-id)
            (XI_VacateCollectablesFromLegs pool-id dpsf-id true
                (URHC_VacateNonceOwnerRowsRaw pool-id dpsf-id VACATE-KIND-DPSF))
        )
    )
    (defun XB_VacateNonFungible:object{IgnisCollectorV4.OutputCumulator}
        (executor:string pool-id:string dpnf-id:string)
        @doc "Vacate rehaul — external per-kind DPNF (non-fungible collection) vacate for ONE collectable of a \
            \ pool. 2-phase: SCAN (URHC_VacateNonceOwnerRowsRaw, DPNF) → CONSUME (XI_VacateCollectablesFromLegs, \
            \ son=false). Use CC_FullVacate to empty the whole pool in one call."
        (P|UEV_IMC)
        (with-capability (VCT|C>VACATE executor pool-id)
            (XI_VacateCollectablesFromLegs pool-id dpnf-id false
                (URHC_VacateNonceOwnerRowsRaw pool-id dpnf-id VACATE-KIND-DPNF))
        )
    )
    (defun CC_FullVacate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string)
        @doc "HEAVY (R3 CC_) AGNOSTIC single-tx full vacate: input is JUST the pool-id. Clean 2-PHASE per aqp-class: \
            \ PHASE 1 URH_Vacate*PoolLegs SCANs the pool's legs (grouped by asset-lane); PHASE 2 XI_Vacate*PoolLegs \
            \ CONSUMEs them. TF-FAMILY (class 0 LP farm / class 1 DPTF family) is MULTI-LANE — up to native TF + F| \
            \ frozen TF + Z|/H| DPOF satellites (class 0 stakes a Z| sleeping-LP DPOF too, NOT TF-only) — so it runs \
            \ BOTH the TF pair AND the OF pair. class 2 → OF; class 3 → DPSF; class 4 → DPNF. Empty lanes no-op. \
            \ Owner-gated (VCT|C>VACATE). \
            \ \
            \ ENDS WITH STAKE DISABLED, AND SETS NO VACATE FLAG. Added 2026-10-30; it previously did neither, \
            \ so the one path that empties a pool outright was also the only one that left it OPEN. Owner: \
            \ 'you vacate, pool end up empty and blocked from stacking'. \
            \ \
            \ NO FLAG, DELIBERATELY. The multi-tx campaign sets vacate-in-progress so an observer between \
            \ batches can see work in flight; here there is no between. Setting and clearing it inside one \
            \ transaction is invisible to every observer and costs two writes, so this states the fact that \
            \ IS observable — the pool is empty and shut — and nothing else. \
            \ \
            \ NOR DOES IT FREEZE THE FVTs, for the same reason: the campaign freezes collect+inject because a \
            \ drain spanning blocks would race them, and a single transaction cannot be raced."
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (c:integer (ref-AQP::UR_AQP|PoolAqpClass pool-id))
                (son:bool (= c 3))
            )
            (with-capability (VCT|C>VACATE executor pool-id)
                (if (ref-AQP::UR_AQP|PoolStakeEnabled pool-id)
                    (ref-AQP::XB_SetPoolStakeEnabled pool-id false)
                    true
                )
                (if (or (= c 0) (= c 1))
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (XI_VacateTrueFungiblePoolLegs pool-id (URH_VacateTrueFungiblePoolLegs pool-id))
                            (XI_VacateOrtoFungiblePoolLegs patron pool-id (URH_VacateOrtoFungiblePoolLegs pool-id))
                        ]
                        [])
                    (if (= c 2)
                        (XI_VacateOrtoFungiblePoolLegs patron pool-id (URH_VacateOrtoFungiblePoolLegs pool-id))
                        (XI_VacateCollectablesPoolLegs pool-id son (URH_VacateCollectablesPoolLegs pool-id son))
                    )
                )
            )
        )
    )
    (defun CCp_BatchVacateOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string 
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
        )
        @doc "OF batch vacate (one UI slice). Amounts are resolved from the live tracker (whole-nonce), so the UI \
            \ passes only owner/beneficiary/nonce arrays. Validates the slice + owner (VCT|C>LEGS-ORTO-FUNGIBLE-VACATE, \
            \ auto-finalize), EnsureVacateBegun (freeze if first), XI_VacateOrtoFungibleBatch, then MaybeFinalizeVacate \
            \ true (unfreezes + finalizes only when the whole pool is empty)."
        (P|UEV_IMC)
        (let
            (
                (of-amounts:[[decimal]]
                    (URC_ResolveOfDecimalAmountsFromTracker pool-id dpof-id owner-ids beneficiary-ids nonces-array)
                )
            )
            (with-capability
                (VCT|C>LEGS-ORTO-FUNGIBLE-VACATE
                    pool-id dpof-id owner-ids beneficiary-ids nonces-array of-amounts true
                )
                (XI_EnsureVacateBegun pool-id)
                (let
                    (
                        (oc:object{IgnisCollectorV4.OutputCumulator}
                            (XI_VacateOrtoFungibleBatch
                                patron pool-id dpof-id owner-ids beneficiary-ids nonces-array of-amounts
                            )
                        )
                    )
                    (XI_MaybeFinalizeVacate pool-id dpof-id VACATE-KIND-OF true)
                    oc
                )
            )
        )
    )
    (defun CCp_BatchVacateTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            dptf-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            amounts:[decimal]
        )
        @doc "TF batch vacate (one UI slice). Validate the slice + owner (VCT|C>LEGS-TRUE-FUNGIBLE-VACATE, \
            \ auto-finalize), EnsureVacateBegun (freeze if first), consume (UC_TfLegsFromParallelArrays → \
            \ XI_VacateTrueFungibleFromLegs), MaybeFinalizeVacate true (unfreezes + finalizes only when the pool \
            \ is fully empty)."
        (P|UEV_IMC)
        (with-capability
            (VCT|C>LEGS-TRUE-FUNGIBLE-VACATE pool-id dptf-id owner-ids beneficiary-ids amounts true)
            (XI_EnsureVacateBegun pool-id)
            (let
                (
                    (oc:object{IgnisCollectorV4.OutputCumulator}
                        (XI_VacateTrueFungibleFromLegs pool-id dptf-id
                            (UC_TfLegsFromParallelArrays owner-ids beneficiary-ids amounts))
                    )
                )
                (XI_MaybeFinalizeVacate pool-id dptf-id VACATE-KIND-TF true)
                oc
            )
        )
    )
    (defun CCp_BatchDrainTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            dptf-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            amounts:[decimal]
        )
        @doc "Vacate-v2 FAST-DRAIN: one TF batch that returns assets to owners and preserves each fully-drained \
            \ beneficiary's rewards, but does NOT touch scores and does NOT finalize. Same validation + owner gate \
            \ as CCp_BatchVacateTrueFungible (VCT|C>LEGS-TRUE-FUNGIBLE-VACATE, finalize=false), EnsureVacateBegun \
            \ (freeze if first), then XI_DrainTrueFungibleFromLegs (per-leg transfer+tracker-zero+rollup; \
            \ settle-once for beneficiaries whose last position drained). The pool stays FROZEN until \
            \ C_FinalizeVacate nukes the scores (generation bump + aggregate zero) once nns==0. Commit-forward: v1 \
            \ CCp_BatchVacateTrueFungible remains the abortable/score-delta path."
        (P|UEV_IMC)
        (with-capability
            (VCT|C>LEGS-TRUE-FUNGIBLE-VACATE pool-id dptf-id owner-ids beneficiary-ids amounts false)
            (XI_EnsureVacateBegun pool-id)
            (XI_DrainTrueFungibleFromLegs pool-id dptf-id
                (UC_TfLegsFromParallelArrays owner-ids beneficiary-ids amounts))
        )
    )
    (defun CCp_BatchDrainOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string 
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
        )
        @doc "Vacate-v2 FAST-DRAIN OF batch: return each owner's DPOF nonces + preserve each fully-drained \
            \ beneficiary's rewards, but does NOT touch scores and does NOT finalize. Amounts resolved from the \
            \ live tracker (whole-nonce). Same validation + owner gate as CCp_BatchVacateOrtoFungible \
            \ (VCT|C>LEGS-ORTO-FUNGIBLE-VACATE, finalize=false), EnsureVacateBegun (freeze if first), then \
            \ XI_DrainOrtoFungibleBatch. Pool stays FROZEN until C_FinalizeVacate nukes scores once nns==0. \
            \ Commit-forward; v1 CCp_BatchVacateOrtoFungible remains the abortable/score-delta path."
        (P|UEV_IMC)
        (let
            (
                (of-amounts:[[decimal]]
                    (URC_ResolveOfDecimalAmountsFromTracker pool-id dpof-id owner-ids beneficiary-ids nonces-array)
                )
            )
            (with-capability
                (VCT|C>LEGS-ORTO-FUNGIBLE-VACATE
                    pool-id dpof-id owner-ids beneficiary-ids nonces-array of-amounts false
                )
                (XI_EnsureVacateBegun pool-id)
                (XI_DrainOrtoFungibleBatch patron pool-id dpof-id owner-ids beneficiary-ids nonces-array of-amounts)
            )
        )
    )
    (defun CCp_BatchDrainCollectable:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        @doc "Vacate-v2 FAST-DRAIN collectable (SF son=true / NF son=false) batch: return each owner's nonces + \
            \ preserve each fully-drained beneficiary's rewards, but does NOT touch scores and does NOT finalize. \
            \ Same validation + owner gate as CCp_BatchVacateCollectables (VCT|C>LEGS-COLLECTABLE-VACATE, \
            \ finalize=false), EnsureVacateBegun (freeze if first), then XI_DrainCollectableBatch. Pool stays \
            \ FROZEN until C_FinalizeVacate nukes scores once nns==0. Commit-forward; v1 CCp_BatchVacateCollectables \
            \ remains the abortable/score-delta path."
        (P|UEV_IMC)
        (with-capability
            (VCT|C>LEGS-COLLECTABLE-VACATE
                pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array false
            )
            (XI_EnsureVacateBegun pool-id)
            (XI_DrainCollectableBatch
                pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array)
        )
    )
    (defun CCp_BatchVacateCollectables:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        @doc "DPSF (son=true) / DPNF (son=false) batch vacate (one UI slice). Validate the slice + owner \
            \ (VCT|C>LEGS-COLLECTABLE-VACATE, auto-finalize), EnsureVacateBegun (freeze if first), \
            \ XI_VacateCollectableBatch, MaybeFinalizeVacate true (unfreezes + finalizes only when the pool is \
            \ fully empty)."
        (P|UEV_IMC)
        (with-capability
            (VCT|C>LEGS-COLLECTABLE-VACATE
                pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array true
            )
            (XI_EnsureVacateBegun pool-id)
            (let
                (
                    (oc:object{IgnisCollectorV4.OutputCumulator}
                        (XI_VacateCollectableBatch
                            pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array
                        )
                    )
                )
                (XI_MaybeFinalizeVacate pool-id collectable-id
                    (if son VACATE-KIND-DPSF VACATE-KIND-DPNF) true)
                oc
            )
        )
    )
    (defun C_AbortVacate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string pool-id:string)
        @doc "Clear vacate-in-progress; stake stays disabled (ops: C_EnablePoolStake). \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. VCT|C>ABORT-VACATE-POOL runs \
            \ CAP_VctVacatePoolOwner, which enforces ownership of the DERIVED \
            \ (URC_AqpOwnerKonto pool-id) and names no actor -- HANDOFF 4g -- and \
            \ UEV_ExecutorIzVacatePoolOwner binds the declared executor to that same owner. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (VCT|C>ABORT-VACATE-POOL executor pool-id)
            (XI_ClearVacateInProgress pool-id)
            (UC_EmptyOc)
        )
    )
    (defun C_FinalizeVacate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string)
        @doc "Vacate-v2 FINALIZE (the nuke) — commit-forward terminal step of a v2 campaign. After the pool has \
            \ been fully drained (nns==0) via Cp_BatchDrain*, bulk-zero every employed score's aggregates + bump \
            \ their vacate-generation (lazily invalidating all per-user rows — the drained beneficiaries were \
            \ already settled during the drain), then clear vacate-in-progress and unfreeze the pool's FVTs. \
            \ Pool-owner + nns==0 gated (in the cap). v1 Cp_BatchVacate* auto-finalizes instead. \
            \ \
            \ STAKE IS NOT RE-ENABLED — see XI_MaybeFinalizeVacate for the ruling. Every exit from a vacate \
            \ campaign now leaves the pool shut and the owner reopens it deliberately with C_EnablePoolStake."
        (P|UEV_IMC)
        (with-capability (VCT|C>FINALIZE-VACATE executor pool-id)
            (let
                (
                    (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                    (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                )
                (map
                    (lambda (score-id:string) (ref-SCR::XE_NukeScoreForVacate score-id))
                    (ref-AQP::URC_PoolActiveScoreIds pool-id)
                )
                (ref-AQP::XE_SetVacateJobState pool-id false)
                (XI_SetPoolFvtsVacateFrozen pool-id false)
                (URCi_FinalizeVacate)
            )
        )
    )
)

;; --- tables for 06_VCT.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact ==========
;; AqpMtxV2: already deployed and unchanged -- see LIVE_INTERFACES

(module MTX-AQP GOV
    @doc "Holds all AQP multi-transaction (defpact) flows. Provides C_2|Inject — a 2-step \
        \ enforced-fresh vault/treasury reward inject that is the spike fallback for \
        \ AQP-FVT::CC_Inject when the deb-stale staker set exceeds one tx — and \
        \ C_2|SweepRevokeAnchor — a 2-step paginated re-score sweep that retires an employed \
        \ anchor. Each step atomically fixes/recomputes a bounded window of holders via \
        \ AQP-FVT XE_ building blocks under its own policy caller guard."
    (implements OuronetPolicyV2)
    (implements AqpMtxV2)
    (defconst GOV|MD_MTX-AQP                            (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|MTX-AQP_ADMIN)))
    (defcap GOV|MTX-AQP_ADMIN ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (master:string "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
                (g1:guard GOV|MD_MTX-AQP)
                (g2:guard (ref-DALOS::UR_AccountGuard master))
            )
            (enforce-one
                "MTX-AQP Ownership not verified"
                [
                    (enforce-guard g1)
                    (enforce-guard g2)
                ]
            )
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
    (defcap P|MTX-AQP|CALLER ()
        true
    )
    (defcap P|MTX-AQP|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|MTX-AQP|CALLER))
        (compose-capability (SECURE))
    )
    (defcap P|DT ()
        (compose-capability (P|MTX-AQP|REMOTE-GOV))
        (compose-capability (P|MTX-AQP|CALLER))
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
        (with-capability (GOV|MTX-AQP_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|MTX-AQP_ADMIN)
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
        (with-capability (GOV|MTX-AQP_ADMIN)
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
        (with-capability (GOV|MTX-AQP_ADMIN)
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
                (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                (ref-P|RPS:module{OuronetPolicyV2} RPS)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|MTX-AQP|CALLER)))
            )
            (ref-P|FVT::P|A_AddIMP mg)
            (ref-P|RPS::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst N_FIX:integer 400)
    (defconst N_SWEEP:integer 300)
    (defcap SECURE ()
        true
    )
    (defcap MTX-AQP|C>INJECT (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "Protects the MTX|n|C_Inject multistep flow. Composes P|SECURE-CALLER so P|MTX-AQP|CALLER is ACTIVE \
            \ while the steps call AQP-FVT's XE_ building blocks (FVT's P|UEV_IMC checks MTX-AQP's registered caller \
            \ guard — see P|A_Define). Acquired fresh per step (steps are separate txs; the pact-id gates continuation)."
        @event
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap MTX-AQP|C>SWEEP-REVOKE (patron:string executor:string anchor-id:string)
        @doc "Protects the MTX|n|C_SweepRevokeAnchor multistep flow. Composes P|SECURE-CALLER so P|MTX-AQP|CALLER is \
            \ ACTIVE while the steps call AQP-FVT's XE_ bracket (freeze/revoke/unfreeze) + recompute-chunk building \
            \ blocks (FVT's P|UEV_IMC checks MTX-AQP's registered caller guard — see P|A_Define). Acquired fresh per \
            \ step (steps are separate txs; the pact-id gates continuation). The anchor owner (= anchored-asset \
            \ owner) is enforced downstream inside ANK|XE>SWEEP-REVOKE; the EXECUTOR is pinned to that same \
            \ authority here, via ANK's shared disjunction helper rather than a second copy of the rule."
        @event
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::UEV_ExecutorIzAnchorAuthority executor anchor-id)
        )
        (compose-capability (P|SECURE-CALLER))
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
    (defun URC_SweepTotalPresent:integer (score-ids:[string])
        @doc "Total present holders across every FVT member employing the swept boost-class — the paginated \
            \ recompute-set size. Read-only; sweep-in-progress keeps it fixed across defpact steps."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (fold (+) 0
                (map
                    (lambda (sid:string) (length (RPS.URH_FvtPresentUsers (ref-SCR::UR_SCR|ScoreFvtLink sid))))
                    score-ids))
        )
    )
    (defun XI_SweepRecomputeWindow:integer
        (score-ids:[string] boost-class-id:string win-lo:integer win-hi:integer)
        @doc "Recompute holders whose GLOBAL flattened index — present users concatenated across score-ids in order \
            \ — falls in [win-lo, win-hi). Per score, slice its present users to the window overlap and forward one \
            \ AQP-FVT::XE_FvtSweepRecomputeChunk. The sweep freeze makes URH_FvtPresentUsers order deterministic \
            \ across steps, so (drop offset) advances the window without re-processing (contrast the inject's \
            \ shrinking (take N) set). Returns the number of holders recomputed. Runs under MTX-AQP|C>SWEEP-REVOKE."
        (at "processed"
            (fold
                (lambda (acc:object sid:string)
                    (let
                        (
                            (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                            (seen-before:integer (at "seen" acc))
                            (fvt:string (ref-SCR::UR_SCR|ScoreFvtLink sid))
                            (member:string
                                (if (ref-SCR::UR_SCR|ScoreTriplet sid) (ref-SCR::UR_SCR|ScoreTripletId sid) sid))
                        )
                        (let
                            (
                                (users:[string] (RPS.URH_FvtPresentUsers fvt))
                            )
                            (let
                                (
                                    (seen-after:integer (+ seen-before (length users)))
                                    (lo:integer (if (> win-lo seen-before) win-lo seen-before))
                                )
                                (let
                                    (
                                        (hi:integer (if (< win-hi seen-after) win-hi seen-after))
                                    )
                                    (if (> hi lo)
                                        (let
                                            (
                                                (slice:[string] (take (- hi lo) (drop (- lo seen-before) users)))
                                            )
                                            (RPS.XE_FvtSweepRecomputeChunk fvt member boost-class-id slice)
                                            {
                                            "seen"
                                            :
                                            seen-after,
                                            "processed"
                                            :
                                            (+ (at "processed" acc) (length slice))
                                            }
                                        )
                                        {"seen": seen-after, "processed": (at "processed" acc)})
                                )
                            )
                        )
                    ))
                {"seen": 0, "processed": 0}
                score-ids))
    )
    (defun C_2|Inject (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "2-step enforced-fresh inject (spike fallback for AQP-FVT::CC_Inject; handles up to 2×N_FIX stale \
            \ stakers). Acquires MTX-AQP|C>INJECT, then runs the MTX|2|C_Inject defpact. Advance with \
            \ (continue-pact 1). Vault/treasury only (the defpact's inject is class≠0). \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. MTX-AQP|C>INJECT validates the CONTEXT and \
            \ proves no account. The executor's tokens are debited inside the defpact's step 0, \
            \ which calls AQP-FVT::XB_FvtInject and bottoms out in \
            \ (TFT::C_Transfer patron executor AQP|SC_NAME reward-dptf-id amount). FORWARDED \
            \ cannot see it: the hop is a DEFPACT STEP, and the tool matches direct modref \
            \ calls in the entrypoint's own body. Renamed from <injector>, which was already the \
            \ right account under a local word -- the same rename 05_FVT's three injects took. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (MTX-AQP|C>INJECT patron fvt-id reward-dptf-id amount)
            (MTX|2|C_Inject patron executor fvt-id reward-dptf-id amount)
        )
    )
    (defun C_2|SweepRevokeAnchor (patron:string executor:string anchor-id:string)
        @doc "2-step paginated re-score SWEEP that retires an employed anchor (Phase 3 closeout; spike fallback for \
            \ AQP-FVT::CC_SweepRevokeAnchor when the recompute set exceeds one tx). Acquires MTX-AQP|C>SWEEP-REVOKE, \
            \ then runs the MTX|2|C_SweepRevokeAnchor defpact. Step 0 brackets (freeze + swept-revoke) + recomputes \
            \ the first window; advance with (continue-pact 1). Owner enforced downstream in ANK|XE>SWEEP-REVOKE."
        (P|UEV_IMC)
        (with-capability (MTX-AQP|C>SWEEP-REVOKE patron executor anchor-id)
            (MTX|2|C_SweepRevokeAnchor patron executor anchor-id)
        )
    )
    (defpact MTX|2|C_Inject (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "Enforced-fresh vault/treasury inject as a 2-step defpact: each step's opening stale scan IS the \
            \ pre-inject freshness proof — atomically fixing a whole scanned set of size <= N_FIX leaves zero \
            \ stale, so no re-scan is needed. Step 0 injects terminally when the stale set fits, else fixes \
            \ N_FIX and continues to step 1. Handles up to 2xN_FIX stale stakers; larger spikes need a higher-n variant."
        (step
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV12} AQP-FVT)
                )
                (require-capability (MTX-AQP|C>INJECT patron fvt-id reward-dptf-id amount))
              (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (stale:[string] (RPS.URH_FvtStalePresentUsers fvt-id))
                    (iz-owner:bool (= executor (RPS.UR_FVT|OwnerKonto fvt-id)))
                )
                (if (<= (length stale) N_FIX)
                    (let
                        (
                            (n:integer (length stale))
                        )
                        (if iz-owner
                            (RPS.XE_FvtFixUserChunk fvt-id reward-dptf-id stale)
                            (map (lambda (u:string) (RPS.XE_FixUserFvtDeb u fvt-id)) stale)
                        )
                        (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::XB_FvtInject patron executor fvt-id reward-dptf-id amount))
                        (yield {"injected" : true})
                        (format "MTX Inject 1|2: fixed {} stale staker(s) and INJECTED {} {} (terminal)." [n amount reward-dptf-id])
                    )
                    (let
                        (
                            (remaining:integer (- (length stale) N_FIX))
                        )
                        (if iz-owner
                            (RPS.XE_FvtFixUserChunk fvt-id reward-dptf-id (take N_FIX stale))
                            (map (lambda (u:string) (RPS.XE_FixUserFvtDeb u fvt-id)) (take N_FIX stale))
                        )
                        (yield {"injected" : false})
                        (format "MTX Inject 1|2: fixed {} of {} stale — {} remain, continue to step 2." [N_FIX (length stale) remaining])
                    )
                )
              )
            )
        )
        (step
            (resume
                {"injected" := injected}
                (if injected
                    "MTX Inject 2|2: already injected in step 1 — no-op."
                    (with-capability (MTX-AQP|C>INJECT patron fvt-id reward-dptf-id amount)
                        (let
                            (
                                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV12} AQP-FVT)
                                (stale:[string] (RPS.URH_FvtStalePresentUsers fvt-id))
                                (iz-owner:bool (= executor (RPS.UR_FVT|OwnerKonto fvt-id)))
                            )
                            (if iz-owner
                                (RPS.XE_FvtFixUserChunk fvt-id reward-dptf-id stale)
                                (map (lambda (u:string) (RPS.XE_FixUserFvtDeb u fvt-id)) stale)
                            )
                            (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::XB_FvtInject patron executor fvt-id reward-dptf-id amount))
                            (format "MTX Inject 2|2: fixed {} remaining stale staker(s) and INJECTED {} {}." [(length stale) amount reward-dptf-id])
                        )
                    )
                )
            )
        )
    )
    (defpact MTX|2|C_SweepRevokeAnchor (patron:string executor:string anchor-id:string)
        @doc "Paginated re-score sweep + anchor revoke as a 2-step defpact (Phase 3 closeout): step 0 brackets \
            \ the sweep (freezes every affected pool + swept-revokes the anchor) then recomputes the first window \
            \ of present holders; sweep-in-progress holds across steps (separate txs) so the flattened holder \
            \ window pages deterministically. Terminal in step 0 when the whole holder set fits (<= N_SWEEP); \
            \ handles up to 2xN_SWEEP holders, larger spikes need a higher-n variant."
        (step
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV12} AQP-FVT)
                )
                (require-capability (MTX-AQP|C>SWEEP-REVOKE patron executor anchor-id))
                (let
                    (
                        (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                    )
                    (let
                        (
                            (score-ids:[string] (ref-ANK::UR_BC|ScoreLinks boost-class-id))
                        )
                        (ref-FVT::XE_SweepBegin anchor-id)
                        (let
                            (
                                (total:integer (URC_SweepTotalPresent score-ids))
                            )
                            (if (<= total N_SWEEP)
                                (let
                                    (
                                        (n:integer (XI_SweepRecomputeWindow score-ids boost-class-id 0 total))
                                    )
                                    (ref-FVT::XE_SweepEnd anchor-id)
                                    (yield {"done": true, "boost-class-id": boost-class-id, "score-ids": score-ids, "offset": 0})
                                    (format "MTX Sweep 1|2: swept-revoked anchor {} and recomputed {} holder(s) across {} score(s) (terminal)." [anchor-id n (length score-ids)])
                                )
                                (let
                                    (
                                        (n:integer (XI_SweepRecomputeWindow score-ids boost-class-id 0 N_SWEEP))
                                    )
                                    (yield {"done": false, "boost-class-id": boost-class-id, "score-ids": score-ids, "offset": N_SWEEP})
                                    (format "MTX Sweep 1|2: swept-revoked anchor {}; recomputed {} of {} holder(s) — {} remain, continue to step 2." [anchor-id n total (- total N_SWEEP)])
                                ))
                        )
                    )
                )
            )
        )
        (step
            (resume
                {"done" := done, "boost-class-id" := boost-class-id, "score-ids" := score-ids, "offset" := offset}
                (if done
                    "MTX Sweep 2|2: already completed in step 1 — no-op."
                    (with-capability (MTX-AQP|C>SWEEP-REVOKE patron executor anchor-id)
                        (let
                            (
                                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV12} AQP-FVT)
                                (total:integer (URC_SweepTotalPresent score-ids))
                            )
                            (let
                                (
                                    (n:integer (XI_SweepRecomputeWindow score-ids boost-class-id offset total))
                                )
                                (ref-FVT::XE_SweepEnd anchor-id)
                                (format "MTX Sweep 2|2: recomputed {} remaining holder(s) — anchor {} retired." [n anchor-id])
                            )
                        )))))
    )
)

;; --- tables for 07_MTX-AQP.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact ==============
;; DsaV9: already deployed and unchanged -- see LIVE_INTERFACES

(module AQP-DSA GOV
    @doc "Delegated Staking Agencies — a delegation layer over AQP-FVT's two-tier farm \
        \ settle. An agency is one FVT member (a triplet for Custodians): delegators stake \
        \ into it, an operator runs nodes to capture reward units and takes a per-mille fee. \
        \ Provides C_DefineDelegationVault, C_AdmitAgency, C_RecomputeCapture, oracle \
        \ auth/write, and royalty withdraw/burn/fuel/fee ops; it writes the member's \
        \ delegation/capture fields through FVT XE_ and reads them at inject. First client: \
        \ Custodians."
    (implements OuronetPolicyV2)
    (implements DsaV9)
    (defconst GOV|MD_DSA                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DSA_ADMIN)))
    (defcap GOV|DSA_ADMIN ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (master:string "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
                (g1:guard GOV|MD_DSA)
                (g2:guard (ref-DALOS::UR_AccountGuard master))
            )
            (enforce-one
                "DSA Ownership not verified"
                [
                    (enforce-guard g1)
                    (enforce-guard g2)
                ]
            )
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
    (defcap P|DSA|CALLER ()
        true
    )
    (defcap P|DSA|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DSA|CALLER))
        (compose-capability (SECURE))
    )
    (defcap P|DT ()
        (compose-capability (P|DSA|REMOTE-GOV))
        (compose-capability (P|DSA|CALLER))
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
        (with-capability (GOV|DSA_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DSA_ADMIN)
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
        (with-capability (GOV|DSA_ADMIN)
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
        (with-capability (GOV|DSA_ADMIN)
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
                (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                (ref-P|RPS:module{OuronetPolicyV2} RPS)
                (mg:guard (create-capability-guard (P|DSA|CALLER)))
            )
            (ref-P|FVT::P|A_AddIMP mg)
            (ref-P|RPS::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst DSA_FEE_MIN:integer 1)
    (defconst DSA_FEE_MAX:integer 500)
    (defconst DSA_UPTIME_FULL:integer 1000)
    (defconst GAS|DEFINE-VAULT:decimal                      (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-dsa-vault")))
    (defconst GAS|OPEN-AGENCY:decimal                       (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-dsa-agency")))
    (defconst GAS|RECOMPUTE-CAPTURE:decimal                 (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "recompute-capture")))
    (defconst GAS|SET-ORACLE-AUTH:decimal                   (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "set-oracle-auth")))
    (defconst GAS|ORACLE-WRITE:decimal                      (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "oracle-write")))
    (defconst GAS|WITHDRAW-ROYALTY:decimal                  (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "royalty-dispose")))
    (defconst GAS|BURN-ROYALTY:decimal                      (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "royalty-dispose")))
    (defconst GAS|FUEL-ROYALTY:decimal                      (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "royalty-fuel")))
    (defconst GAS|SET-AGENCY-FEE:decimal                    (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "set-agency-fee")))
    (defconst GAS|SET-AGENCY-ADMIN:decimal                  (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "set-agency-admin")))
    (defconst DSA_UPTIME_MIN:integer 0)
    (defconst DSA_FEE_FLOOR_BASE:integer 50)
    (defconst DSA_TOPUP_MIN:integer 1)
    (defconst DSA_TOPUP_MAX:integer 99)
    (defconst DSA_SLOTS_UNSET:integer 0)
    (defconst CT_DSA_NO_CAP:decimal -1.0)
    (defschema DSA|AgencyAdmin
        @doc "Key = <FVT-ID> | <Score-Entity-ID>, the same key DSA|Agency uses. THE ADMINISTRATIVE \
            \ OVERLAY: three fields that are NOT the operator's to decide alone, carried apart \
            \ from the agency row because their WRITE PERMISSIONS differ from each other. \
            \ \
            \ A SEPARATE TABLE AND NOT THREE MORE COLUMNS ON DSA|Agency, and the reason is \
            \ mechanical rather than stylistic: a new field on a LIVE table leaves every \
            \ existing row without it, and `with-default-read` defaults an absent ROW, not an \
            \ absent FIELD. A field would need a backfill transaction over every agency that \
            \ already exists; a new table needs none, because every read of a missing row \
            \ legitimately falls through to the default. That is the whole argument. \
            \ \
            \ TWO WRITERS, NEVER THE SAME ONE: \
            \   <admin-name>  the VAULT OWNER only -- an override for an agency whose operator \
            \                 chose a name the vault would rather not display. It does NOT \
            \                 replace DSA|Agency.display-name, which stays readable so a UI can \
            \                 show the true name on hover. Three name layers resolve \
            \                 outermost-first: admin-name -> display-name -> score-id stem. \
            \   <slot-limit>  the AGENCY OPERATOR only -- how many whole capture units of BARE \
            \                 score this agency will admit. 0 = UNSET = no admission cap, which \
            \                 is not the same as a cap of zero. Oracle-ON only. \
            \   <topup-pct>   the AGENCY OPERATOR only -- extra admission headroom as a \
            \                 percentage of ONE unit, 1..99, so it can never manufacture a whole \
            \                 slot. 0 = none. Oracle-ON only; ignored when the oracle is off. \
            \ \
            \ BAR IS THE UNSET SENTINEL FOR <admin-name>, matching DSA|Agency.display-name's own \
            \ convention rather than inventing a second one for the same question."
        admin-name:string                                       
        slot-limit:integer                                      
        topup-pct:integer                                       
        fvt-id:string
        score-entity-id:string
    )
    (deftable DSA|T|Template:{AcquisitionSchemasV10.DSA|Template})                    
    (deftable DSA|T|Agency:{AcquisitionSchemasV10.DSA|Agency})                        
    (deftable DSA|T|OracleAuth:{AcquisitionSchemasV10.DSA|OracleAuth})                
    (deftable DSA|T|OperatorAgency:{AcquisitionSchemasV10.DSA|OperatorAgency})        
    (deftable DSA|T|AgencyAdmin:{DSA|AgencyAdmin})              
    (defcap SECURE ()
        true
    )
    (defcap DSA|C>DEFINE-VAULT
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
        @doc "Bind a class-0 FVT as a DSA delegation vault. Enforces: the FVT exists + is class-0, patron IS the \
            \ FVT owner (+ signs), unit-score positive, no template yet, THE VAULT IS EMPTY, and the multiplet \
            \ family exists + is active. Composes SECURE for the template write. \
            \ \
            \ PureV39 — THE VAULT MANAGER DEFINES WHAT ITS AGENCIES WILL BE, and that is the whole shape of this \
            \ capability now. Owner ruling, 2026-11-24: \"he defines what asset what pool what score family \
            \ (singlett, dobulet, multiplet), that pool, aka the agencies, will have\" -- and explicitly NOT the \
            \ first agency to open: \"The First agency is not the decider of the score, that is decided at the \
            \ point of issuing the Vault.\" \
            \ \
            \ THE MODEL IS NOW VALIDATED HERE rather than left to the SCORE factory at first open. The old doc \
            \ said the model-id's validity is enforced \"when CC_OpenAgency calls the SCORE factory\", which is \
            \ true and far too late: a vault defined against a model that does not exist looks defined, lists as \
            \ a delegation vault, and fails for the first operator who tries to use it -- who did nothing wrong. \
            \ \
            \ EMPTY, BECAUSE A VAULT IS BORN DELEGATED OR NOT AT ALL. Owner: \"i want there to be a clean \
            \ separation between the two models, and one should not be able to convert into another.\" A farm \
            \ already carrying LP members cannot acquire the property that makes a delegation vault coherent -- \
            \ every member standing on one asset and one template -- because its existing members would violate \
            \ it the instant the template bound. `member-link-count` is the exact question and it is already \
            \ maintained for `C_SetMosaic`, so this costs one point read rather than a membership scan."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (fvt-owner:string (RPS.UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (= (RPS.UR_FVT|FvtClass fvt-id) 0) "DSA vault must be a class-0 FVT")
            (enforce (= executor fvt-owner) "Only the FVT owner may define the delegation vault")
            (enforce (> unit-score 0) "unit-score must be positive")
            (enforce (not (URC_DsaTemplateExists fvt-id)) "This FVT is already a DSA vault")
            (enforce (= (RPS.UR_FVT|MemberLinkCount fvt-id) 0)
                "A vault with members cannot become a delegation vault — it is defined as one or not at all")
            (enforce (ref-SCR::URC_ScoreEntityModelExists model-id)
                "The score-entity model every agency instantiates must exist")
            (enforce
                (or (= multiplet-family-id BAR)
                    (and (RPS.URC_MultipletFamilyExists multiplet-family-id)
                         (RPS.UR_FVT-MF|Active multiplet-family-id)))
                "The ladder family every agency's rewards route through must exist and be active, or BAR to pay flat"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>OPEN-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Authorize opening a delegation agency on an active DSA vault. Enforces the vault template exists + \
            \ active and the fee is in [DSA_FEE_MIN, DSA_FEE_MAX]. Composes P|SECURE-CALLER so DSA's registered IMC \
            \ guard + SECURE are active for the FVT admit/delegation/stake calls + the DSA|Agency write. The \
            \ one-time quintessence ≥ unit-score/2 OPEN GATE is NOT here — it is a TERMINAL enforce at the END of \
            \ CC_OpenAgency's body, AFTER the operator's initial stake (the cap runs before the body, when Q is still \
            \ 0; a score can only be staked once admission has linked it, so the stake must live inside open). \
            \ Operator account-ownership is enforced downstream in FVT|XE>ADMIT-DELEGATION."
        @event
        (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
        (UEV_AgencyFeeAllowed executor fee-per-mille)
        (UEV_AgencyMatchesTemplate fvt-id score-entity-id)
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>RECOMPUTE-CAPTURE (patron:string fvt-id:string score-entity-id:string)
        @doc "Recompute an agency's capture from its CURRENT quintessence / nodes / uptime (permissionless — any \
            \ patron may keep an agency's capture fresh after a delegator stake/unstake changed Q). Enforces the \
            \ FVT is a DSA vault + the score entity is a delegation member. Composes P|SECURE-CALLER for the FVT \
            \ XE_SetMemberCapture write."
        @event
        (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
        (enforce (RPS.UR_FVT-SEL|Delegation fvt-id score-entity-id) "Score entity is not a delegation member")
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>SET-ORACLE-AUTH (patron:string executor:string fvt-id:string)
        @doc "Authorize the delegated oracle key for a DSA vault + arm the FVT oracle-on expiry. Owner-gated \
            \ (patron IS the FVT owner + signs). Composes P|SECURE-CALLER for the FVT XE_SetFvtOracleOn write."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (fvt-owner:string (RPS.UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (= executor fvt-owner) "Only the FVT owner may set the oracle authority")
            (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>WITHDRAW-ROYALTY (patron:string executor:string fvt-id:string)
        @doc "Owner-only: withdraw the whole royalty pool of a DSA vault to the FVT owner. Enforces the vault is a \
            \ live DSA vault + patron IS the FVT owner (+ signs). Composes P|SECURE-CALLER so DSA's registered IMC \
            \ guard is active for the FVT XE_WithdrawRoyalty custody call."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (fvt-owner:string (RPS.UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (= executor fvt-owner) "Only the FVT owner may withdraw royalty")
            (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>BURN-ROYALTY (patron:string executor:string fvt-id:string)
        @doc "Owner-only: BURN the whole royalty pool of a DSA vault. Enforces the vault is a live DSA vault + \
            \ patron IS the FVT owner (+ signs). Composes P|SECURE-CALLER so DSA's registered IMC guard is active \
            \ for the FVT XE_BurnRoyalty custody-burn call."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (fvt-owner:string (RPS.UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (= executor fvt-owner) "Only the FVT owner may burn royalty")
            (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>FUEL-ROYALTY (patron:string executor:string fvt-id:string swpair:string)
        @doc "Owner-only: FUEL a swpair with the whole royalty pool of a DSA vault (add liquidity, no LP mint). \
            \ Enforces the vault is a live DSA vault + patron IS the FVT owner (+ signs). Composes P|SECURE-CALLER \
            \ so DSA's registered IMC guard is active for the FVT XE_FuelRoyalty custody-fuel call."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (fvt-owner:string (RPS.UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (= executor fvt-owner) "Only the FVT owner may fuel with royalty")
            (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>SET-AGENCY-ADMIN-NAME
        (patron:string executor:string fvt-id:string score-entity-id:string admin-name:string)
        @doc "VAULT OWNER ONLY: override the name this vault displays for one of its agencies. \
            \ \
            \ THE OPERATOR'S OWN NAME IS NOT TOUCHED. `DSA|Agency.display-name` stays exactly \
            \ as they set it, and `URC_AgencyDisplayName` prefers this override only when it is \
            \ not BAR -- so the true name remains readable (a UI shows it on hover) and the \
            \ override is visibly an override rather than a rewrite of what someone else chose. \
            \ \
            \ WHY THE VAULT OWNER AND NOT THE OPERATOR, which is the whole reason the field \
            \ exists: an agency name is chosen freely by its operator, and a vault owner cannot \
            \ edit it. The owner's recourse for a name they will not display was otherwise to \
            \ close the agency. This gives them the smaller tool. \
            \ \
            \ BAR CLEARS THE OVERRIDE rather than setting the literal string -- the same \
            \ sentinel DSA|Agency.display-name already uses for `unset`, so there is one \
            \ spelling of that idea in this module and not two."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (fvt-owner:string (RPS.UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (= executor fvt-owner) "Only the FVT owner may set an administrative name")
            (enforce (!= (UR_DSA-AGN|Operator fvt-id score-entity-id) BAR)
                "No such agency on this vault")
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>SET-AGENCY-SLOTS
        (patron:string executor:string fvt-id:string score-entity-id:string
         slot-limit:integer topup-pct:integer)
        @doc "AGENCY OPERATOR ONLY: declare how much this agency will admit. \
            \ \
            \ <slot-limit> whole capture units of BARE score. DSA_SLOTS_UNSET (0) means NO \
            \ admission cap, which is not the same as a cap of zero -- an operator who wants to \
            \ admit nobody closes the agency, which says what it means. \
            \ <topup-pct> extra headroom as a percentage of ONE unit, DSA_TOPUP_MIN..MAX \
            \ (1..99), or 0 for none. NEVER 100: a topup that reached a whole unit would be a \
            \ slot the oracle was never asked to attest. \
            \ \
            \ THE OPERATOR AND NOT THE VAULT OWNER, the mirror of the admin name above. How \
            \ many delegators an agency carries is the operator's commercial decision -- they \
            \ are the one running the nodes it has to be in line with -- and the vault owner \
            \ setting it would be the vault deciding someone else's capacity. \
            \ \
            \ BOTH FIELDS ARE ORACLE-ON CONCEPTS. With the external oracle OFF the admission \
            \ cap comes from the operator's Elite tier and these are ignored entirely \
            \ (URC_AgencyAdmissionCap). Setting them while the oracle is off is allowed and \
            \ simply inert -- refusing would strand an operator who is configuring ahead of a \
            \ switch they do not control. \
            \ \
            \ LOWERING IS LEGAL AND BLOCKS RATHER THAN EVICTS. A limit set below what is \
            \ already staked means the next stake fails; nobody is unstaked, and a delegator \
            \ already inside keeps their position."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (!= operator BAR) "No such agency on this vault")
            (enforce (= executor operator) "Only the agency's own operator may set its slots")
            (enforce (>= slot-limit DSA_SLOTS_UNSET)
                (format "slot-limit must be {} (unset) or a positive number of units" [DSA_SLOTS_UNSET]))
            (enforce
                (or (= topup-pct 0)
                    (and (>= topup-pct DSA_TOPUP_MIN) (<= topup-pct DSA_TOPUP_MAX)))
                (format "topup-pct must be 0 (none) or {}..{} percent of one unit"
                        [DSA_TOPUP_MIN DSA_TOPUP_MAX]))
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>SET-AGENCY-FEE (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Owner-only: change a delegation agency's operator fee. Enforces the vault is live, patron IS the FVT \
            \ owner (+ signs), fee in [DSA_FEE_MIN, DSA_FEE_MAX]. A fee change is O(1) — it reprices only FUTURE \
            \ injects (the fee is never baked into a stored weight). Composes P|SECURE-CALLER for the FVT mirror."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (fvt-owner:string (RPS.UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (= executor fvt-owner) "Only the FVT owner may change the agency fee")
            (UEV_AgencyFeeAllowed (UR_DSA-AGN|Operator fvt-id score-entity-id) fee-per-mille)
            (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>CLOSE-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string)
        @doc "OPERATOR-only: wind an agency down. Enforces the vault is live, the agency exists and \
            \ is OPEN, and that <executor> is its operator (+ signs). \
            \ \
            \ NOT the FVT owner, and that asymmetry is deliberate. The vault owner sets the FEE \
            \ (DSA|C>SET-AGENCY-FEE), because the fee is a term of the farm. But the COLLATERAL is \
            \ the operator's own property, locked by their own choice when they opened, so only \
            \ they may decide to take it back. A vault owner who could close agencies could \
            \ confiscate the use of other people's assets at will."
        @event
        (let ((ref-DALOS:module{OuronetDalosV3} DALOS)
              (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id)))
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (not (UR_DSA-AGN|Closed fvt-id score-entity-id)) "Agency is already closed")
            (enforce (= executor operator) "Only the agency's own operator may close it")
            (ref-DALOS::CAP_EnforceAccountOwnership operator)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>REOPEN-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "OPERATOR-only: bring a closed agency back. Enforces the vault is live, the agency is \
            \ CLOSED, <executor> is its operator (+ signs), and the fee is in range. \
            \ \
            \ WHY THIS EXISTS AT ALL, rather than just opening again: admission \
            \ (FVT|XE>ADMIT-DELEGATION) requires all three fvt-links BAR, and an fvt-link is \
            \ written ONCE and never cleared. A closed agency's scores can therefore NEVER be \
            \ re-admitted. Reopening is not admission -- it is re-ENABLING the member that was \
            \ never removed, and re-stamping the floor on the pool that was never deleted. \
            \ \
            \ That constraint is what makes reuse mandatory rather than merely economical: if a \
            \ reopen minted a fresh triplet it would add three more permanent fvt-links to the \
            \ vault every cycle, and the vault's score-entity count is exactly what the open \
            \ flow's stake leg scans."
        @event
        (let ((ref-DALOS:module{OuronetDalosV3} DALOS)
              (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id)))
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (UR_DSA-AGN|Closed fvt-id score-entity-id) "Agency is not closed")
            (enforce (= executor operator) "Only the agency's own operator may reopen it")
            (UEV_AgencyFeeAllowed executor fee-per-mille)
            (ref-DALOS::CAP_EnforceAccountOwnership operator)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|A>ORACLE-WRITE (fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        @doc "The delegated oracle writes an agency's daily {nodes, uptime}. Enforces the registered oracle guard \
            \ (DSA|OracleAuth), the score entity is a delegation member, nodes non-negative, uptime in \
            \ [DSA_UPTIME_MIN, DSA_UPTIME_FULL]. Composes P|SECURE-CALLER for the recompute + FVT capture write."
        @event
        (enforce-guard (UR_DSA-ORA|Guard fvt-id))
        (enforce (RPS.UR_FVT-SEL|Delegation fvt-id score-entity-id) "Score entity is not a delegation member")
        (enforce (fold (and) true
            [ (>= nodes 0)
              (>= uptime DSA_UPTIME_MIN)
              (<= uptime DSA_UPTIME_FULL) ]) "Oracle values out of range (nodes >= 0, uptime 0..1000)")
        (compose-capability (P|SECURE-CALLER))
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
    (defun UDC_DSA|Template:object{AcquisitionSchemasV10.DSA|Template}
        (model-id:string unit-score:integer active:bool fvt-id:string)
        @doc "Core constructor for object{AcquisitionSchemasV10.DSA|Template}."
        {"model-id"            : model-id
        ,"unit-score"          : unit-score
        ,"active"              : active
        ,"fvt-id"              : fvt-id}
    )
    (defun UDC_DSA|Agency:object{AcquisitionSchemasV10.DSA|Agency}
        (operator-konto:string fee-per-mille:integer nodes:integer uptime:integer fvt-id:string score-entity-id:string)
        @doc "Core constructor for object{AcquisitionSchemasV10.DSA|Agency}."
        {"operator-konto" : operator-konto
        ,"fee-per-mille"  : fee-per-mille
        ,"nodes"          : nodes
        ,"uptime"         : uptime
        ,"closed"         : false
        ,"display-name"   : BAR
        ,"fvt-id"         : fvt-id
        ,"score-entity-id": score-entity-id}
    )
    (defun UDC_DSA|OperatorAgency:object{AcquisitionSchemasV10.DSA|OperatorAgency}
        (score-entity-id:string pool-id:string fvt-id:string operator-konto:string)
        @doc "Core constructor for object{AcquisitionSchemasV10.DSA|OperatorAgency} — the reuse \
            \ index a reopen reads to find the triplet and pool it must pick back up."
        {"score-entity-id" : score-entity-id
        ,"pool-id"         : pool-id
        ,"fvt-id"          : fvt-id
        ,"operator-konto"  : operator-konto}
    )
    (defun UDC_DSA|OracleAuth:object{AcquisitionSchemasV10.DSA|OracleAuth}
        (oracle-guard:guard fvt-id:string)
        @doc "Core constructor for object{AcquisitionSchemasV10.DSA|OracleAuth}."
        {"oracle-guard" : oracle-guard
        ,"fvt-id"       : fvt-id}
    )
    (defun UCk_Agency:string (fvt-id:string score-entity-id:string)
        @doc "Composite key for DSA|T|Agency: fvt-id | score-entity-id."
        (concat [fvt-id BAR score-entity-id])
    )
    (defun UCk_OperatorAgency:string (fvt-id:string operator-konto:string)
        @doc "Composite key for DSA|T|OperatorAgency: fvt-id | operator-konto. One row per \
            \ (vault, operator) is the whole anti-respawn rule, expressed as a key."
        (concat [fvt-id BAR operator-konto])
    )
    (defun UC_EliteIndex:integer (major:integer minor:integer)
        @doc "The ELITE BRACKET INDEX, 0..49, from a tier's major and minor. \
            \ \
            \     index = 0                      when major = 0  (tiers 0.0 and 0.1) \
            \     index = (major - 1) * 7 + minor  otherwise      (1.1 -> 1 ... 7.7 -> 49) \
            \ \
            \ IT MIRRORS `U|ATS::UDC_Elite`'s OWN LAYOUT rather than re-deriving one. That \
            \ function walks CT_ET as eight class-1 entries (tiers 0.0, 0.1, 1.1..1.7) then \
            \ seven groups of seven, so bracket i>=1 is major 1+(i-1)/7, minor ((i-1)%7)+1 -- \
            \ this is that mapping read backwards, and the two must agree or a fee floor and \
            \ the DEB it is supposed to track would drift apart. \
            \ \
            \ CLAMPED AT BOTH ENDS. A major above 7 or a minor above 7 is not representable \
            \ and must not be allowed to produce an index past 49, because 50 - 50 = 0 would \
            \ be a fee of zero -- which DSA_FEE_MIN exists to forbid and which the module \
            \ treats as `never set`."
        (let
            (
                (ma:integer (if (< major 0) 0 (if (> major 7) 7 major)))
                (mi:integer (if (< minor 1) 1 (if (> minor 7) 7 minor)))
            )
            (if (= ma 0) 0 (+ (* (- ma 1) 7) mi))
        )
    )
    (defun UC_AgencyFeeFloor:integer (elite-index:integer)
        @doc "The lowest fee-per-mille an operator at <elite-index> may charge: \
            \ DSA_FEE_FLOOR_BASE - index, i.e. 50pm (5.0%) at index 0 down to 1pm (0.1%) at \
            \ index 49. \
            \ \
            \ THE FLOOR IS A FLOOR AND NOT A FEE. It bounds what may be SET; it does not move \
            \ an existing fee, and nothing re-applies it when a tier later falls (see \
            \ A-FEE-7). Continuous enforcement would need a cron and a reason; the UI shows \
            \ the violation instead. \
            \ \
            \ CLAMPED TO DSA_FEE_MIN so that an out-of-range index can never authorise a fee \
            \ the module otherwise forbids -- the clamp in UC_EliteIndex already prevents it, \
            \ and this is the second lock on the same door because the cost of the two \
            \ disagreeing is a free agency."
        (let
            (
                (f:integer (- DSA_FEE_FLOOR_BASE elite-index))
            )
            (if (< f DSA_FEE_MIN) DSA_FEE_MIN f)
        )
    )
    (defun UC_CaptureWeight:decimal (capture-units:decimal uptime:integer)
        @doc "The capture-weight (inject numerator) = capture-units × uptime / DSA_UPTIME_FULL. Uptime is a \
            \ per-mille [0..1000]; /1000 is exact in decimal, so no rounding is needed."
        (* capture-units (/ (dec uptime) (dec DSA_UPTIME_FULL)))
    )
    (defun UR_DSA-TMP|Template:object{AcquisitionSchemasV10.DSA|Template} (fvt-id:string)
        @doc "Reads the full DSA template row for a vault."
        (read DSA|T|Template fvt-id)
    )
    (defun UR_DSA-TMP|ModelId:string (fvt-id:string)
        @doc "Reads the score-entity model-id bound to a DSA vault."
        (at "model-id" (read DSA|T|Template fvt-id ["model-id"]))
    )
    (defun UR_DSA-TMP|UnitScore:integer (fvt-id:string)
        @doc "Reads the unit-score (quintessence per capture unit; open gate = unit-score/2) for a DSA vault."
        (at "unit-score" (read DSA|T|Template fvt-id ["unit-score"]))
    )
    (defun UR_DSA-TMP|Active:bool (fvt-id:string)
        @doc "Reads whether a DSA vault template is active."
        (at "active" (read DSA|T|Template fvt-id ["active"]))
    )
    (defun UR_DSA-AGN|Agency:object{AcquisitionSchemasV10.DSA|Agency} (fvt-id:string score-entity-id:string)
        @doc "Reads the full agency row (absent ⇒ defaults: no operator, min fee, no nodes, full uptime)."
        (with-default-read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)
            {"operator-konto": "", "fee-per-mille": DSA_FEE_MIN, "nodes": 0, "uptime": DSA_UPTIME_FULL
            ,"fvt-id": fvt-id, "score-entity-id": score-entity-id}
            {"operator-konto":= op, "fee-per-mille":= fee, "nodes":= n, "uptime":= u, "fvt-id":= fid, "score-entity-id":= seid}
            (UDC_DSA|Agency op fee n u fid seid)
        )
    )
    (defun UR_DSA-AGN|Operator:string (fvt-id:string score-entity-id:string)
        @doc "Reads an agency's operator konto."
        (at "operator-konto" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun URC_DsaOperatorHasAgency:bool (fvt-id:string operator-konto:string)
        @doc "Has this account already opened an agency on this vault? One per (vault, operator), \
            \ ever -- see DSA|OperatorAgency for why the rule exists and what it does not stop."
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"score-entity-id" : BAR} {"score-entity-id" := sid} (!= sid BAR))
    )
    (defun UR_DSA-OPA|ScoreEntityId:string (fvt-id:string operator-konto:string)
        @doc "The triplet this operator opened on this vault — what a REOPEN picks back up. BAR if none."
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"score-entity-id" : BAR} {"score-entity-id" := v} v)
    )
    (defun UR_DSA-OPA|PoolId:string (fvt-id:string operator-konto:string)
        @doc "Their agency pool — reused on reopen rather than minted again. BAR if none."
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"pool-id" : BAR} {"pool-id" := v} v)
    )
    (defun UR_DSA-AGN|Closed:bool (fvt-id:string score-entity-id:string)
        @doc "Is this agency wound down? Default FALSE, which is what every agency admitted \
            \ before 2026-11-24 is -- the field did not exist and they are all open."
        (let ((row:object (try {} (read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)))))
            (if (contains "closed" row) (at "closed" row) false))
    )
    (defun UR_DSA-AGN|DisplayName:string (fvt-id:string score-entity-id:string)
        @doc "The agency's label, or BAR to fall back to the triplet's rung stem."
        (let ((row:object (try {} (read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)))))
            (if (contains "display-name" row) (at "display-name" row) BAR))
    )
    (defun UR_DSA-AGN|FeePerMille:integer (fvt-id:string score-entity-id:string)
        @doc "Reads an agency's flat operator fee (per-mille, on delegators only)."
        (at "fee-per-mille" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-AGN|Nodes:integer (fvt-id:string score-entity-id:string)
        @doc "Reads an agency's oracle node count (the capture-unit cap)."
        (at "nodes" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-AGN|Uptime:integer (fvt-id:string score-entity-id:string)
        @doc "Reads an agency's oracle uptime promile (1..1000)."
        (at "uptime" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-ORA|Guard:guard (fvt-id:string)
        @doc "Reads the delegated oracle-write guard for a DSA vault."
        (at "oracle-guard" (read DSA|T|OracleAuth fvt-id ["oracle-guard"]))
    )
    (defun URC_DsaTemplateExists:bool (fvt-id:string)
        @doc "True when a DSA vault template exists for this FVT."
        (with-default-read DSA|T|Template fvt-id {"fvt-id" : BAR} {"fvt-id" := f} (!= f BAR))
    )
    (defun URC_DsaTemplateActive:bool (fvt-id:string)
        @doc "True when a DSA vault template exists AND is active."
        (with-default-read DSA|T|Template fvt-id {"fvt-id" : BAR, "active" : false} {"fvt-id" := f, "active" := a} (and (!= f BAR) a))
    )
    (defun URC_AgencyQuintessence:decimal (score-entity-id:string)
        @doc "An agency's total quintessence = Σ total-base-score over EVERY member score of the \
            \ entity (staked collectable × the model's nonce values): three rungs for a triplet, \
            \ one for a single score. The open gate + the capture divisor read this. \
            \ \
            \ THE FIFTH HARDCODED TRIPLET SITE, and the one that proves the other four were \
            \ found by luck. It summed bronze+silver+golden unconditionally, and because the \
            \ OPEN GATE reads it, a single-score agency got all the way through -- pool issued, \
            \ score minted, member admitted, delegation flipped on, collateral STAKED -- and \
            \ then died in `UEV_OpenGate` on a bare read of SCR|T|Triplet for a row that was \
            \ never written. Everything reverted, so nothing was lost; what was lost was the \
            \ reason, which named a triplet table the operator had not asked for. \
            \ \
            \ Found by the END-TO-END single-score test (`dsa-two-agencies` <<2A-32>>..), not by \
            \ grepping: the four earlier sites were each reachable from a signature or a write \
            \ path, and this one is reachable only by actually opening. Four of RPS's apparent \
            \ twins turned out to be already correct -- they branch on score-entity-type and \
            \ have a single-score arm -- which is why a grep for the rung readers finds more \
            \ noise than signal."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (fold (+) 0.0
                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreTotalBaseScore sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun UR_DSA-ADM|Row:object{DSA|AgencyAdmin}
        (fvt-id:string score-entity-id:string)
        @doc "The administrative overlay for an agency, or the UNSET default when no row exists. \
            \ \
            \ `with-default-read` AND NOT `read`, and this is the entire reason the overlay is \
            \ its own TABLE rather than three columns on DSA|Agency: every agency that already \
            \ exists has no row here, and a missing row is a legitimate answer meaning `nothing \
            \ has been overridden`. A column added to the live agency table would have left \
            \ those same agencies with an absent FIELD, which `with-default-read` does NOT \
            \ cover -- it defaults an absent ROW -- so it would have needed a backfill over \
            \ every agency on chain. This needs none."
        (with-default-read DSA|T|AgencyAdmin (UCk_Agency fvt-id score-entity-id)
            { "admin-name"      : BAR
            , "slot-limit"      : DSA_SLOTS_UNSET
            , "topup-pct"       : 0
            , "fvt-id"          : fvt-id
            , "score-entity-id" : score-entity-id }
            { "admin-name"      := an
            , "slot-limit"      := sl
            , "topup-pct"       := tp
            , "fvt-id"          := f
            , "score-entity-id" := se }
            { "admin-name"      : an
            , "slot-limit"      : sl
            , "topup-pct"       : tp
            , "fvt-id"          : f
            , "score-entity-id" : se })
    )
    (defun URC_AgencyDisplayName:string (fvt-id:string score-entity-id:string)
        @doc "THE NAME A UI SHOULD SHOW, resolved outermost-first through three layers: \
            \ \
            \   1. the VAULT OWNER's administrative name   (DSA|AgencyAdmin.admin-name) \
            \   2. the OPERATOR's own label                (DSA|Agency.display-name) \
            \   3. the triplet's score-id stem             (derived, always exists) \
            \ \
            \ EACH LAYER IS A DIFFERENT PERSON'S OPINION, which is why they stack rather than \
            \ overwrite. The operator names their own agency; the vault owner may override \
            \ what their own vault displays WITHOUT editing the operator's choice, so the true \
            \ name stays readable (a UI shows it on hover) and the override is visibly an \
            \ override rather than a rewrite of history. \
            \ \
            \ BAR IS THE SENTINEL AT BOTH LEVELS, reusing DSA|Agency.display-name's own \
            \ convention rather than inventing a second spelling of `unset` for the same \
            \ question. \
            \ \
            \ LAYER 3 IS RETURNED AS BAR AND DERIVED BY THE CALLER, which is not a gap. The \
            \ stem lives in the score-entity-id itself (`T|<Name>Bronze-..|<Name>Silver-..|..`) \
            \ and the client already parses it -- `UR_DSA-AGN|DisplayName` has answered BAR \
            \ for exactly this since the field existed. Re-deriving it here would put a string \
            \ parser on chain, charge gas for it on every read, and create a SECOND definition \
            \ of the stem that could disagree with the one already rendering. So this function \
            \ answers the two layers the CHAIN owns and keeps BAR meaning what it already \
            \ means to every existing caller."
        (let
            (
                (admin:string (at "admin-name" (UR_DSA-ADM|Row fvt-id score-entity-id)))
            )
            (if (!= admin BAR) admin (UR_DSA-AGN|DisplayName fvt-id score-entity-id))
        )
    )
    (defun URC_OperatorBaseScore:decimal (fvt-id:string score-entity-id:string)
        @doc "The OPERATOR's OWN bare score inside their agency -- their stake, excluding every \
            \ delegator's. Summed over the entity's member scores on the agency's own pool, so \
            \ a triplet counts all three rungs and a single score counts one. \
            \ \
            \ BASE AND NOT DEB, like everything that decides capacity. Boosts raise what a \
            \ stake EARNS and never what it OCCUPIES -- see URC_AgencyQuintessence."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
            )
            (fold (+) 0.0
                (map (lambda (sid:string)
                        (ref-SCR::UR_U-SCR|UserScoreBaseScore operator
                            (ref-SCR::UR_SCR|ScoreAqpoolLink sid) sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun URC_AgencyAdmissionCap:decimal (fvt-id:string score-entity-id:string)
        @doc "THE MOST BARE SCORE THIS AGENCY WILL ADMIT. The slot economy, in one number. \
            \ CT_DSA_NO_CAP (-1.0) means UNCAPPED -- anyone may stake as much as they like. \
            \ \
            \ ORACLE ON -- the operator declares the slots: \
            \     cap = slot-limit x unit-score  +  topup-pct x unit-score / 100 \
            \ `slot-limit` UNSET (0) answers CT_DSA_NO_CAP, per the owner: *\"If he doesnt set \
            \ it, there is no upper limit. anyone can stake as much as they want, but he only \
            \ captures for that many units the oracle reports its running.\"* So an undeclared \
            \ agency still admits freely and simply earns on min(raw, nodes). The topup is a \
            \ percentage of ONE unit (1..99), never of the total, so it cannot manufacture a \
            \ slot the oracle was never asked to attest. \
            \ \
            \ ORACLE OFF -- the operator's Elite tier decides, and ONLY for strangers: \
            \     cap = operator-own-base  +  (1 + ET_index) x unit-score \
            \ Owner: *\"the cap is only that which is decided by his elite tier. What he stakes \
            \ isnt really included in the cap we verify towards.\"* The operator's own stake is \
            \ therefore ADDED to the cap rather than counted against it -- which is the same \
            \ sentence expressed as a number a single comparison can use. A tier-0 operator \
            \ admits one unit of strangers; tier 7.7 admits fifty. `topup-pct` is IGNORED here. \
            \ \
            \ MEASURED IN BARE SCORE, NOT UNITS, AND THAT IS THE DIFFERENCE BETWEEN A CAP AND A \
            \ LEAK. Units are floor(base / unit-score), so a cap compared in units would let a \
            \ delegator add unit-score - 1 of base on every stake without the count ever moving. \
            \ The comparison has to happen in the quantity that accumulates. \
            \ \
            \ IT CAN SIT BELOW THE CURRENT TOTAL and that is legal: lowering a slot-limit, \
            \ dropping a topup or losing Elite tier BLOCKS new stake and evicts nobody."
        (let
            (
                (unit:decimal (dec (UR_DSA-TMP|UnitScore fvt-id)))
            )
            (if (RPS.UR_ExternalOracle)
                (let
                    (
                        (adm:object{DSA|AgencyAdmin}
                            (UR_DSA-ADM|Row fvt-id score-entity-id))
                    )
                    (let
                        (
                            (slots:integer (at "slot-limit" adm))
                        )
                        (if (= slots DSA_SLOTS_UNSET)
                            CT_DSA_NO_CAP
                            (+ (* (dec slots) unit)
                               (/ (* (dec (at "topup-pct" adm)) unit) 100.0)))
                    )
                )
                (let
                    (
                        (ref-DALOS:module{OuronetDalosV3} DALOS)
                        (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
                    )
                    (+ (URC_OperatorBaseScore fvt-id score-entity-id)
                       (* (dec (+ 1 (UC_EliteIndex (ref-DALOS::UR_Elite-Tier-Major operator)
                                                   (ref-DALOS::UR_Elite-Tier-Minor operator))))
                          unit))
                )
            )
        )
    )
    (defun URC_CaptureUnits:decimal (fvt-id:string score-entity-id:string)
        @doc "How many whole capture units this agency currently commands. \
            \ \
            \   external-oracle ON   min(⌊Q / unit-score⌋, nodes) -- the stake supports \
            \                        ⌊Q/unit-score⌋ units, CAPPED by the attested node count. \
            \   external-oracle OFF  ⌊Q / unit-score⌋ -- the stake alone decides. \
            \ \
            \ THE `OFF` BRANCH WAS SPECIFIED AND NEVER IMPLEMENTED, fixed 2026-11-22. \
            \ `DSA-DELEGATED-STAKING-DESIGN.md` Sec3 is explicit: \"if OFF, the node/uptime \
            \ check is disabled: capture-units = ⌊Q/unit-score⌋, uptime = 1000, no expiry\". \
            \ This function capped by `nodes` UNCONDITIONALLY, and the per-FVT `oracle-on` flag \
            \ the spec names is WRITTEN (`XE_SetFvtOracleOn`) and never READ. \
            \ \
            \ HOW THE HALF WENT MISSING. The per-FVT flag was later globalised into \
            \ `FVT|DsaOracleConfig.external-oracle`, and that move carried the EXPIRY half \
            \ (`URC_MemberEffectiveCapture` zeroes a stale member) while leaving the NODE-CAP \
            \ half behind. The switch therefore turned off freshness and not oracling. \
            \ \
            \ WHY IT WAS INVISIBLE. Every test opens an agency and then WRITES AN ORACLE, so \
            \ `nodes` was never 0 at the moment capture was read. The defect only appears in \
            \ the configuration the switch exists to serve -- a vault running with no reporter \
            \ at all -- where every agency stakes correctly and captures ZERO. Found on \
            \ mainnet: `AncientHoldings` opened with Q=369,920 (18 units' worth) and \
            \ capture-units 0. \
            \ \
            \ RECOMPUTE IS NOT AUTOMATIC. `capture-units` is STORED, refreshed on a stake, an \
            \ unstake or an oracle write. An agency that opened before this fix keeps its \
            \ stale 0 until one of those happens -- or until anyone calls the permissionless \
            \ `C_RecomputeCapture`, which exists for exactly this."
        (let
            (
                (raw:integer (floor (/ (URC_AgencyQuintessence score-entity-id) (dec (UR_DSA-TMP|UnitScore fvt-id)))))
            )
            (if (RPS.UR_ExternalOracle)
                (let
                    (
                        (nodes:integer (UR_DSA-AGN|Nodes fvt-id score-entity-id))
                    )
                    (dec (if (< raw nodes) raw nodes))
                )
                (dec raw)
            )
        )
    )
    (defun URH_DSA|AllVaultIds:[string] ()
        @doc "Returns all row keys from DSA|T|Template -- every delegation vault."
        (keys DSA|T|Template)
    )
    (defun URH_DSA|AgenciesOfVault:[object] (fvt-id:string)
        @doc "UI: every agency admitted to <fvt-id>. Row: {score-entity-id, operator-konto, \
            \ fee-per-mille, nodes, uptime}. Drives the agency list inside one delegated \
            \ aggregator; `fvt-id` is not echoed because the caller already holds it."
        (map
            (lambda (row:object)
                {"score-entity-id" : (at "score-entity-id" row)
                ,"operator-konto"  : (at "operator-konto" row)
                ,"fee-per-mille"   : (at "fee-per-mille" row)
                ,"nodes"           : (at "nodes" row)
                ,"uptime"          : (at "uptime" row)}
            )
            (select DSA|T|Agency
                ["score-entity-id" "operator-konto" "fee-per-mille" "nodes" "uptime"]
                (where "fvt-id" (= fvt-id)))
        )
    )
    (defun URH_DSA|AgenciesOfOperator:[object] (operator-konto:string)
        @doc "UI: every agency <operator-konto> runs, across ALL vaults. Row: {fvt-id, \
            \ score-entity-id, fee-per-mille, nodes, uptime}. \
            \ \
            \ THE OPERATOR SIDE IS A DIFFERENT QUESTION, not a filter of the one above. The \
            \ 'Mine to run' tab is cross-vault, so deriving it from AgenciesOfVault would mean \
            \ enumerating every vault and every agency in it to keep the few that match -- the \
            \ reconstruct-from-the-other-side cost O-UI-FOURTEEN pays for user scores because \
            \ it has no choice. Here there is a choice: `operator-konto` is a stored column, so \
            \ one `where` answers it directly."
        (map
            (lambda (row:object)
                {"fvt-id"          : (at "fvt-id" row)
                ,"score-entity-id" : (at "score-entity-id" row)
                ,"fee-per-mille"   : (at "fee-per-mille" row)
                ,"nodes"           : (at "nodes" row)
                ,"uptime"          : (at "uptime" row)}
            )
            (select DSA|T|Agency
                ["fvt-id" "score-entity-id" "fee-per-mille" "nodes" "uptime"]
                (where "operator-konto" (= operator-konto)))
        )
    )
    (defun URCi_DefineDelegationVault:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_DefineDelegationVault" "issue-dsa-vault")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_OpenAgency:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "GAS leg for the core admit (C_AdmitAgency); the Talos open flow additionally stakes operator collateral."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|CC_OpenAgency" "issue-dsa-agency")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueAgency:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "GAS preview for the FUSED Talos flow TS02-C3::AQP-DSA|CC_IssueAgency. \
            \ \
            \ FIVE BILLED LEGS, CONCATENATED RATHER THAN SUMMED, and that distinction is the \
            \ whole design. Each leg contributes its OWN cumulator -- its own (interactor, \
            \ ignis) entries -- so this reproduces exactly what execution bills rather than \
            \ re-deriving a total that could drift from it. UDC_ConcatenateOutputCumulators \
            \ appends chains and validates no patron, and UDC_CompressOutputCumulator merges \
            \ same-interactor legs downstream, so mixing the patron-taking legs with \
            \ AQP-POOL::URCi_AddScore (which takes none) is sound. \
            \ \
            \   C_IssueScoreFromModel   500    once   -- 3 scores + SF defs + the triplet \
            \   C_AddScore              243    x3     -- employ bronze/silver/golden \
            \   CC_OpenAgency         2,011    once   -- admit + stake + the terminal gate \
            \   (the pool)                 0    once   -- XE_IssueDelegationPool collects none \
            \                         -----                                                  \
            \                         3,240 IGNIS at current prices \
            \ \
            \ WHY IT DID NOT EXIST UNTIL NOW. PureV38 shipped CC_IssueAgency ahead of its \
            \ preview and the gap was registered in _registry.py's PREVIEW_EXEMPT with a note \
            \ saying it needed its own round. A client then opened an agency with 200 IGNIS, \
            \ saw no cost figure, and the UI could not engage -- billed correctly all along, \
            \ but ~3,040 short with nothing on screen to say so. The fix makes the refusal \
            \ LEGIBLE; it does not make it passable. \
            \ \
            \ ON THE INTERFACE SINCE V60, AND THE REASON IT WAS NOT IS WORTH KEEPING. This \
            \ read: *\"MODULE-ONLY, and forced rather than chosen: DsaV8 is live and a \
            \ deployed interface cannot be changed, so declaring this would mean a V9 bump and \
            \ a cascade for a contract that did not otherwise move.\"* True when written, and \
            \ the exemption was priced honestly against a cascade nobody wanted to buy. \
            \ \
            \ V60 BUYS THAT CASCADE ANYWAY -- DsaV8 -> V9 for the Elite fee floor and the \
            \ admission caps -- so the only thing keeping this off the interface was a cost \
            \ already being paid. A deferral whose reason has expired is just an omission, and \
            \ the repo's rule is that every unprotected reader belongs in its module's \
            \ interface by default. The DOT call from AQP-INFO still works and stays \
            \ registered in _dotpin.py; a module may expose more than its interface declares, \
            \ and now it does not have to."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [ (ref-SCR::URCi_IssueScoreModel "AQP-SCR|C_IssueScoreFromModel" patron [])
                  (ref-AQP::URCi_AddScore [])
                  (ref-AQP::URCi_AddScore [])
                  (ref-AQP::URCi_AddScore [])
                  (URCi_OpenAgency patron []) ]
                output)
        ))
    (defun URCi_RecomputeCapture:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_RecomputeCapture" "recompute-capture")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_SetOracleAuth:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_SetOracleAuth" "set-oracle-auth")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_OracleWrite:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_OracleWrite" "oracle-write")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_WithdrawRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "GAS leg only; exec concats this with the custody-move IGNIS (FVT::XE_WithdrawRoyalty, state-dependent)."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_WithdrawRoyalty" "royalty-dispose")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "GAS leg only; exec concats this with the burn's IGNIS (FVT::XE_BurnRoyalty, state-dependent)."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_BurnRoyalty" "royalty-dispose")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "GAS leg only; exec concats this with the fuel's IGNIS (FVT::XE_FuelRoyalty, state-dependent)."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_FuelRoyalty" "royalty-fuel")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_WithdrawRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string)
        @doc "FULL reconstructed IGNIS ifp of C_WithdrawRoyalty: GAS|WITHDRAW-ROYALTY gas leg + the FVT custody-move \
            \ leg (FVT::URCi_WithdrawRoyaltyCustody mirroring XE_WithdrawRoyalty to the FVT owner). Read-only mirror \
            \ of the exec's UDC_ConcatenateOutputCumulators [gas custody]."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_WithdrawRoyalty patron [fvt-id]))
               (ref-RPSC::URCi_WithdrawRoyaltyCustody fvt-id reward-dptf-id (RPS.UR_FVT|OwnerKonto fvt-id)))
        ))
    (defun URCi_BurnRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string)
        @doc "FULL reconstructed IGNIS ifp of C_BurnRoyalty: GAS|BURN-ROYALTY gas leg + the FVT custody-burn leg \
            \ (FVT::URCi_BurnRoyaltyCustody mirroring XE_BurnRoyalty). Read-only mirror of the exec's concat."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_BurnRoyalty patron [fvt-id]))
               (ref-RPSC::URCi_BurnRoyaltyCustody fvt-id reward-dptf-id))
        ))
    (defun URCi_FuelRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string swpair:string)
        @doc "FULL reconstructed IGNIS ifp of C_FuelRoyalty: GAS|FUEL-ROYALTY gas leg + the FVT custody-fuel leg \
            \ (FVT::URCi_FuelRoyaltyCustody mirroring XE_FuelRoyalty into <swpair>). Read-only mirror of the exec's concat."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_FuelRoyalty patron [fvt-id]))
               (ref-RPSC::URCi_FuelRoyaltyCustody fvt-id reward-dptf-id swpair))
        ))
    (defun URCi_SetAgencyAdmin:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "Cost of writing an agency's administrative overlay -- the admin name OR the slot \
            \ limit. Shared by both setters because they are the same write."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_SetAgencyAdmin" "set-agency-admin")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_SetAgencyFee:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_SetAgencyFee" "set-agency-fee")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URC_DsaOpenGate:decimal (fvt-id:string)
        @doc "The vault's OPEN GATE — `unit-score / 2`, derived and stored nowhere. \
            \ \
            \ Named here because three things now need the same number and a copied expression \
            \ is how two of them end up disagreeing: UEV_OpenGate (the terminal check), the \
            \ floor stamped on an agency pool at open, and the floor re-stamped on reopen. It is \
            \ deliberately NOT configurable -- a settable gate could be raised above the earning \
            \ threshold, leaving agencies unopenable while the vault still looked valid."
        (/ (dec (UR_DSA-TMP|UnitScore fvt-id)) 2.0)
    )
    (defun UEV_DelegationPoolStamped:bool (pool-id:string fvt-id:string)
        @doc "RETIRES THE UNSTAMPED OPEN PATH. A pool admitted as an agency MUST already carry \
            \ its delegation columns, and must carry THIS vault's id. \
            \ \
            \ WHY THIS EXISTS. There were two ways to open an agency and only one stamped the \
            \ pool. `CC_IssueAgency` issues the pool itself (XE_IssueDelegationPool, which \
            \ writes delegation-fvt / -operator / -floor) and then calls `CC_OpenAgency` as its \
            \ fourth leg. `CC_OpenAgency` called DIRECTLY takes a PRE-EXISTING pool and stamps \
            \ nothing -- so an operator could admit an ORDINARY pool as an agency. \
            \ \
            \ THE ADMISSION CAP WAS THE SMALL HALF OF THAT. `UR_AQP|PoolDelegationFloor` reads \
            \ the same column and answers 0.0 for an unstamped pool, and 0.0 short-circuits the \
            \ floor check to true -- so THE OPERATOR'S COLLATERAL WAS NOT LOCKED AT ALL. The \
            \ vacate path (06_VCT) and an ownership branch (03_AQP) read it too. \
            \ \
            \ NOTHING WAS BROKEN ON MAINNET, probed 2026-12-03 rather than assumed: every live \
            \ CustodiansVault agency pool carries delegation-fvt, because all of them were \
            \ issued through CC_IssueAgency. The hole was reachable, not open. \
            \ \
            \ RETIRED BY REFUSAL, NOT BY DELETION, and that is forced rather than chosen: \
            \ CC_IssueAgency COMPOSES CC_OpenAgency instead of reimplementing it -- deliberately, \
            \ so the two cannot drift (the #C9 defect class 20_MTX-SWP's header records). \
            \ Deleting the entrypoint would delete the fourth leg of the path we are keeping. \
            \ Refusing an unstamped pool retires the DANGEROUS call while leaving the \
            \ composition intact, because by its step 4 the pool is already stamped. \
            \ \
            \ IT CHECKS THE VAULT ID AND NOT MERELY `NOT BAR`: a pool stamped for vault A must \
            \ not be admitted as an agency of vault B, which `!= BAR` alone would allow."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (enforce
                (= (ref-AQP::UR_AQP|PoolDelegationFvt pool-id) fvt-id)
                (format
                    "Pool {} is not a delegation pool of vault {} -- open an agency with CC_IssueAgency, which issues and stamps the pool in one call. Admitting an unstamped pool would leave the operator's collateral unlocked."
                    [pool-id fvt-id]))
            true
        )
    )
    (defun UEV_PoolAdmission:bool (pool-id:string)
        @doc "After a stake into <pool-id>, enforce the agency's admission cap. A NO-OP on an \
            \ ordinary pool, which is most of them. \
            \ \
            \ CHECKED AFTER THE STAKE, NOT BEFORE, and that is a simplification rather than a \
            \ compromise. A pre-check would have to predict what a stake ADDS -- which depends \
            \ on the asset, the nonces and the score model -- and reimplement the scoring it is \
            \ about to perform. A Pact transaction is atomic, so asserting the POST-STAKE total \
            \ and failing refuses the whole stake exactly as a pre-check would, using the \
            \ number the chain itself just computed instead of a second guess at it. \
            \ \
            \ IT LIVES HERE AND IS CALLED FROM TALOS, and the deploy order is why. The stake \
            \ runs through AQP-POOL (03) and AQP-FVT (05), both of which load BEFORE this \
            \ module (08) and therefore cannot call it. DSA loads after AQP-POOL and can read \
            \ it; Talos loads after everything and can call both. So the LOGIC sits in the one \
            \ module that can see every table it needs, and the CALL sits in the one module \
            \ that can reach the logic. \
            \ \
            \ THE CAP IS NOT STORED, deliberately. In oracle-OFF mode it is a function of the \
            \ operator's own live stake and their Elite tier, both of which move without any \
            \ DSA entrypoint being called -- a cached copy would be stale from the next stake \
            \ onward and there is no event to refresh it on. \
            \ \
            \ A CAP BELOW THE CURRENT TOTAL IS LEGAL and blocks rather than evicts: lowering a \
            \ slot-limit, dropping a topup or losing Elite tier simply means the next stake \
            \ fails. Nobody is unstaked, and a delegator already inside keeps their position."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (fvt-id:string (ref-AQP::UR_AQP|PoolDelegationFvt pool-id))
            )
            (if (= fvt-id BAR)
                true
                (let
                    (
                        (sid:string
                            (UR_DSA-OPA|ScoreEntityId fvt-id
                                (ref-AQP::UR_AQP|PoolDelegationOperator pool-id)))
                    )
                    (let
                        (
                            (cap:decimal (URC_AgencyAdmissionCap fvt-id sid))
                        )
                        (enforce
                            (or (= cap CT_DSA_NO_CAP)
                                (<= (URC_AgencyQuintessence sid) cap))
                            (format
                                "Agency is full: {} base score staked against an admission cap of {}. Seek an agency with room, or ask this operator to raise its limit."
                                [(URC_AgencyQuintessence sid) cap]))
                        true
                    )
                )
            )
        )
    )
    (defun URC_ScoreEntityDebTotal:decimal (score-entity-id:string)
        @doc "The agency's total DEB score -- the quantity its reward is actually SPLIT by. \
            \ \
            \ THE DEB TWIN OF URC_AgencyQuintessence, and the pair is the whole boost rule in \
            \ two functions: quintessence sums BASE and decides how many units an agency HAS; \
            \ this sums DEB and decides how the reward is SHARED. A boost raises this and not \
            \ that, which is exactly why it earns more without occupying another slot."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (fold (+) 0.0
                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreTotalDebScore sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun URC_OperatorDebScore:decimal (fvt-id:string score-entity-id:string)
        @doc "The OPERATOR's own DEB score inside their agency -- the deb twin of \
            \ URC_OperatorBaseScore, and summed the same way: per member score, each through \
            \ its OWN ScoreAqpoolLink, so a triplet's three rungs are read against the three \
            \ pools they are separately employed by rather than one shared id."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
            )
            (fold (+) 0.0
                (map (lambda (sid:string)
                        (ref-SCR::UR_U-SCR|UserScoreDebScore operator
                            (ref-SCR::UR_SCR|ScoreAqpoolLink sid) sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun URC_AgencyDilution:object (fvt-id:string score-entity-id:string)
        @doc "THE DILUTION LINE -- how much one unit of score earns here, against a reference \
            \ agency of exactly one unit, no boost and no delegators. 1.0 is that reference. \
            \ \
            \     D_potential = units          x unit-score / S      (uptime forced to full) \
            \     D_live      = capture-weight x unit-score / S      (last reported uptime) \
            \     D_delegator = D_live x (1 - fee) \
            \     D_operator  = D_live x (1 + fee x S_del / S_op) \
            \ \
            \ S IS THE DEB SCORE, not the base, and that is not a slip. Base decides how many \
            \ UNITS an agency has; deb decides how the reward is SPLIT once it arrives \
            \ (RPS::URC_ScoreEntityUserWeight). Dilution is a statement about the split, so it \
            \ divides by the quantity the split divides by -- which is why a boost LOWERS \
            \ dilution: it adds score to share among without adding a unit to share out. \
            \ \
            \ TWO NUMBERS FOR UPTIME, AND BOTH ARE NEEDED (owner ruling, 2026-12-03). D_live \
            \ alone punishes an agency for a transient outage and reads as a worse deal than \
            \ it is; D_potential alone hides a chronically absent operator behind a flattering \
            \ ratio. The GAP between them is the attendance record, which is a figure a \
            \ delegator should see rather than infer. With the oracle OFF they are equal by \
            \ construction -- there is no uptime to report. \
            \ \
            \ D_delegator AND D_operator DERIVE FROM D_live, never from D_potential: a \
            \ delegator earns on what is actually paid. \
            \ \
            \ THE OPERATOR EARNS MORE THAN THE LINE, which is the whole reason this is three \
            \ numbers and not one. They hold score like anyone (D_live on their own stake) AND \
            \ receive the fee on every delegator's share, so their effective rate rises with \
            \ the ratio of delegated score to their own. A high fee on a large delegated book \
            \ can put the operator well above 1.0 while every delegator sits below it. \
            \ \
            \ ZEROES ANSWER 0.0 RATHER THAN DIVIDING. An agency with no score has no dilution \
            \ to report, and an operator with no stake of their own has no rate to quote."
        (let*
            (
                (unit:decimal (dec (UR_DSA-TMP|UnitScore fvt-id)))
                (units:decimal (URC_CaptureUnits fvt-id score-entity-id))
                (uptime:integer
                    (if (RPS.UR_ExternalOracle)
                        (UR_DSA-AGN|Uptime fvt-id score-entity-id)
                        DSA_UPTIME_FULL))
                (weight:decimal (UC_CaptureWeight units uptime))
                (s-total:decimal (URC_ScoreEntityDebTotal score-entity-id))
                (s-op:decimal (URC_OperatorDebScore fvt-id score-entity-id))
                (s-del:decimal (- s-total s-op))
                (fee:decimal (/ (dec (UR_DSA-AGN|FeePerMille fvt-id score-entity-id)) 1000.0))
                (d-live:decimal (if (> s-total 0.0) (/ (* weight unit) s-total) 0.0))
                (d-pot:decimal  (if (> s-total 0.0) (/ (* units  unit) s-total) 0.0))
            )
            { "dilution-live"      : d-live
            , "dilution-potential" : d-pot
            , "dilution-delegator" : (* d-live (- 1.0 fee))
            , "dilution-operator"  : (if (> s-op 0.0)
                                        (* d-live (+ 1.0 (* fee (/ s-del s-op))))
                                        0.0)
            , "capture-units"      : units
            , "capture-weight"     : weight
            , "uptime"             : uptime
            , "deb-score"          : s-total
            , "operator-deb-score" : s-op
            , "fee-per-mille"      : (UR_DSA-AGN|FeePerMille fvt-id score-entity-id) }
        )
    )
    (defun UEV_AgencyFeeAllowed:bool (operator-konto:string fee-per-mille:integer)
        @doc "Enforces the fee bounds AND the Elite floor the OPERATOR's account unlocks. \
            \ \
            \ ONE FUNCTION FOR THREE CALL SITES, and that is the point rather than tidiness. \
            \ A fee can be set at OPEN, at REOPEN and by the vault owner through \
            \ SET-AGENCY-FEE, and the three used to carry three copies of the same bounds \
            \ `enforce`. A floor added to two of three would be a hole nobody could see from \
            \ any one site -- and the third is the one a DIFFERENT person calls. \
            \ \
            \ THE TIER READ IS THE OPERATOR'S, NEVER THE CALLER'S. On SET-AGENCY-FEE the \
            \ executor is the VAULT OWNER, so passing `executor` here would let a tier-7.7 \
            \ vault owner hand a 0.1% fee to a tier-0 operator -- exactly the unbacked cheap \
            \ fee the rule exists to stop. Every caller must pass the agency's \
            \ `operator-konto`. Owner, 2026-12-03: *\"the agency owner aka the agency operator \
            \ ouronet account is what gates the fee. so if bob opens agency and has no elite \
            \ tier, as low as he can set is 5%.\"* \
            \ \
            \ THE CEILING IS UNCONDITIONAL. DSA_FEE_MAX protects the DELEGATOR and no Elite \
            \ standing may raise it; the floor protects the market and Elite standing is \
            \ exactly what lowers it. They are different rules about different people, which \
            \ is why they read as two enforces rather than one range."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (floor-pm:integer
                    (UC_AgencyFeeFloor
                        (UC_EliteIndex (ref-DALOS::UR_Elite-Tier-Major operator-konto)
                                       (ref-DALOS::UR_Elite-Tier-Minor operator-konto))))
            )
            (enforce (<= fee-per-mille DSA_FEE_MAX)
                (format "Operator fee {} exceeds the maximum {} (50%)" [fee-per-mille DSA_FEE_MAX]))
            (enforce (>= fee-per-mille floor-pm)
                (format
                    "Operator fee {} is below the floor {} that this operator's Elite tier {}.{} allows. A lower fee needs a higher tier."
                    [ fee-per-mille floor-pm
                      (ref-DALOS::UR_Elite-Tier-Major operator-konto)
                      (ref-DALOS::UR_Elite-Tier-Minor operator-konto) ]))
            true
        )
    )
    (defun UEV_AgencyMatchesTemplate:bool (fvt-id:string score-entity-id:string)
        @doc "PureV39 — EVERY AGENCY ON A VAULT IS AN INSTANCE OF THE SAME TEMPLATE: same SHAPE \
            \ (single score or triplet) and same ASSET. Unprotected read+enforce; called from \
            \ DSA|C>OPEN-AGENCY, so both the self-service issue and the bare open pass through it. \
            \ \
            \ OWNER RULING, 2026-11-24: all agencies must have the same asset and the same \
            \ template employed -- and the decision belongs to the vault manager at definition, \
            \ not to whoever opens first. The first agency is not the decider of the score; that \
            \ is decided at the point of issuing the vault. \
            \ \
            \ WHY IT WAS NOT ALREADY TRUE, and why CC_IssueAgency looked like it was. \
            \ FVT|XE>ADMIT-DELEGATION requires only that silver carries SOME aqpool link -- any \
            \ pool, any asset, any model. CC_IssueAgency is nevertheless consistent because it \
            \ DERIVES everything from the template (model -> bronze rung -> collectable-id -> the \
            \ pool it creates), so nothing is passed in and nothing can mismatch. But that is one \
            \ entrypoint's arithmetic, not the vault's rule: CC_OpenAgency takes the pool, the \
            \ triplet and the collectable as ARGUMENTS and cross-checked none of them. A vault's \
            \ invariant has to hold for every door into it. \
            \ \
            \ MATCHED BY DERIVED PROPERTIES, NOT BY IDENTITY, because identity is not recorded: \
            \ neither SCR|Triplet nor SCR|Score carries a back-pointer to the model it was issued \
            \ from. What the model DETERMINES is checkable -- the shape it mints and the asset its \
            \ scores are defined over -- and those two are exactly what same-template-same-asset \
            \ means operationally. \
            \ \
            \ SINGLE SCORES ARE FIRST-CLASS HERE. A triplet was never the rule, only the \
            \ Custodians case; the shape is whatever the vault's model mints, and this refuses \
            \ the OTHER one. Doublets and quadruplets are NOT supported, and that is a contract \
            \ limit rather than an omission here: CT_SCORE_MODEL_SINGLE (1) and \
            \ CT_SCORE_MODEL_TRIPLET (3) are the only entity types that exist, and SCR|Triplet \
            \ has exactly three named slots."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (model-id:string (UR_DSA-TMP|ModelId fvt-id))
            )
            (let*
                (
                    (want-type:integer (ref-SCR::UR_SCR|ModelEntityType model-id))
                    (entity-exists:bool (ref-SCR::URC_ScoreEntityExists score-entity-id))
                    (got-type:integer (ref-SCR::URC_ScoreEntityType score-entity-id))
                    (pool-id:string
                        (if entity-exists
                            (ref-SCR::UR_SCR|ScoreAqpoolLink
                                (ref-SCR::URC_ScoreEntityAnchorId score-entity-id))
                            BAR))
                    (want-asset:string
                        (if (= want-type 3)
                            (at "collectable-id" (ref-SCR::UR_SCR|ScoreEntityModel
                                (at "bronze-model-id" (ref-SCR::UR_SCR|ScoreEntityModel model-id))))
                            (at "collectable-id" (ref-SCR::UR_SCR|ScoreEntityModel model-id))))
                )
                (if (not entity-exists)
                    true
                    (let ((ignore:bool true))
                (enforce (= got-type want-type)
                    "Agency shape must match the vault template: this vault issues one kind of score entity")
                (if (= pool-id BAR)
                    true
                    (enforce (= (ref-AQP::UR_AQP|PoolAssetId pool-id) want-asset)
                        "Agency must stand on the asset this vault template names: every agency here stakes the same thing"))
                    )
                )
            )
        )
    )
    (defun UEV_OpenGate:bool (fvt-id:string score-entity-id:string)
        @doc "Terminal open gate — after the operator's initial stake, the agency quintessence must clear \
            \ unit-score/2. The Talos AQP-DSA|CC_OpenAgency flow calls this at the END of the atomic open (admit → \
            \ stake → THIS); a short operator stake fails here and rolls the whole open back. Unprotected read+enforce. \
            \ \
            \ THE HALF IS FIXED BY DESIGN — owner ruling 2026-09-19, recorded because it LOOKS like a \
            \ missing knob. Opening an agency costs exactly half of one earning unit; the module implies \
            \ that ratio everywhere and it is deliberately not configurable. A second DSA|Template field \
            \ was considered and REJECTED: flexibility is not wanted at this variable, and a settable gate \
            \ could be raised above unit-score, which would make agencies unopenable while looking valid. \
            \ So `unit-score 20000` publishes BOTH thresholds — 20000 per earning unit, 10000 to open."
        (enforce (>= (URC_AgencyQuintessence score-entity-id) (URC_DsaOpenGate fvt-id))
            "Open gate: operator must stake quintessence >= unit-score/2 to open")
    )
    (defun WI_Template:string (fvt-id:string row:object{AcquisitionSchemasV10.DSA|Template})
        @doc "Insert a DSA vault template row. require SECURE."
        (require-capability (SECURE))
        (insert DSA|T|Template fvt-id row)
    )
    (defun WI_Agency:string (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV10.DSA|Agency})
        @doc "Insert a DSA agency row. require SECURE."
        (require-capability (SECURE))
        (insert DSA|T|Agency (UCk_Agency fvt-id score-entity-id) row)
    )
    (defun WI_OperatorAgency:string
        (fvt-id:string operator-konto:string row:object{AcquisitionSchemasV10.DSA|OperatorAgency})
        @doc "Insert the (vault, operator) reuse index. INSERT, not write -- a second insert on \
            \ the same key aborts, which is a second line of defence behind the explicit \
            \ URC_DsaOperatorHasAgency enforce in C_AdmitAgency. require SECURE."
        (require-capability (SECURE))
        (insert DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto) row)
    )
    (defun WU_Agency-Closed:string (fvt-id:string score-entity-id:string closed:bool)
        @doc "Mark an agency closed (or reopened). require SECURE."
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"closed": closed})
    )
    (defun WU_Agency-DisplayName:string (fvt-id:string score-entity-id:string display-name:string)
        @doc "Set an agency's label, independent of the score ids it was minted with. require SECURE."
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"display-name": display-name})
    )
    (defun WU_Agency-Oracle:string (fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        @doc "Update an agency's oracle inputs {nodes, uptime}. require SECURE."
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"nodes" : nodes, "uptime" : uptime})
    )
    (defun WU_Agency-Fee:string (fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Update an agency's operator fee-per-mille. require SECURE."
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"fee-per-mille" : fee-per-mille})
    )
    (defun WI_AgencyAdmin:string
        (fvt-id:string score-entity-id:string admin-name:string slot-limit:integer topup-pct:integer)
        @doc "Write the whole administrative overlay row. require SECURE. \
            \ \
            \ `write` AND NOT `update`, because the row legitimately may not exist: every \
            \ agency opened before V60 has none, and the first setter to touch one -- whichever \
            \ of the two writers gets there first -- has to create it. An `update` would abort \
            \ on `No value found in table`, which is the shape of defect that only appears on \
            \ agencies nobody tested against. \
            \ \
            \ IT TAKES ALL THREE FIELDS because it writes the row whole; the CALLERS are what \
            \ preserve the fields they are not allowed to change, each reading the current row \
            \ first. That is deliberate: a partial write helper would let a caller omit a field \
            \ it has no permission for and silently reset it to the default, which is exactly \
            \ the privilege boundary this table exists to draw."
        (require-capability (SECURE))
        (write DSA|T|AgencyAdmin (UCk_Agency fvt-id score-entity-id)
            { "admin-name"      : admin-name
            , "slot-limit"      : slot-limit
            , "topup-pct"       : topup-pct
            , "fvt-id"          : fvt-id
            , "score-entity-id" : score-entity-id })
    )
    (defun WI_OracleAuth:string (fvt-id:string row:object{AcquisitionSchemasV10.DSA|OracleAuth})
        @doc "Write (set / rotate) a DSA vault's oracle authority row. require SECURE."
        (require-capability (SECURE))
        (write DSA|T|OracleAuth fvt-id row)
    )
    (defun XI_ApplyCapture:string (fvt-id:string score-entity-id:string oracle-ts:time)
        @doc "Recompute an agency's capture from CURRENT Q / nodes / uptime and write it onto the FVT member \
            \ (XE_SetMemberCapture), stamping the given oracle-ts. Callers hold P|SECURE-CALLER (⇒ SECURE + the \
            \ DSA IMC guard the FVT XE_ requires); a stake recompute passes the PRESERVED oracle-ts, an oracle \
            \ write passes NOW."
        (require-capability (SECURE))
        (let
            (
                (units:decimal (URC_CaptureUnits fvt-id score-entity-id))
            )
            (RPS.XE_SetMemberCapture fvt-id score-entity-id
                units (UC_CaptureWeight units
                          (if (RPS.UR_ExternalOracle)
                              (UR_DSA-AGN|Uptime fvt-id score-entity-id)
                              DSA_UPTIME_FULL))
                oracle-ts)
        )
    )
    (defun C_DefineDelegationVault:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
        @doc "Bind a class-0 FVT as a DSA delegation vault: record the score-entity model + unit-score (active), \
            \ and PIN the multiplet family every reward lane on it must use (PureV39). \
            \ Only the FVT owner may define it. P|UEV_IMC + DSA|C>DEFINE-VAULT. Bills GAS|DEFINE-VAULT. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>DEFINE-VAULT resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>DEFINE-VAULT patron executor fvt-id model-id unit-score multiplet-family-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WI_Template fvt-id (UDC_DSA|Template model-id unit-score true fvt-id))
                (RPS.XE_SetDsaVaultPins fvt-id multiplet-family-id unit-score)
                (URCi_DefineDelegationVault patron [fvt-id])
            )
        )
    )
    (defun C_SetOracleAuth:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string oracle-guard:guard)
        @doc "Owner-only: authorize the delegated oracle key for this DSA vault (DSA|OracleAuth) and ARM the FVT \
            \ oracle-on expiry, so stale oracle data (>25h) captures nothing. P|UEV_IMC + DSA|C>SET-ORACLE-AUTH. \
            \ Bills GAS|SET-ORACLE-AUTH. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>SET-ORACLE-AUTH resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>SET-ORACLE-AUTH patron executor fvt-id)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV12} AQP-FVT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WI_OracleAuth fvt-id (UDC_DSA|OracleAuth oracle-guard fvt-id))
                (ref-FVT::XE_SetFvtOracleOn fvt-id true)
                (URCi_SetOracleAuth patron [fvt-id])
            )
        )
    )
    (defun C_OracleWrite:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        @doc "Delegated-oracle-only: write an agency's daily {nodes, uptime}, then recompute its capture stamped \
            \ \
            \ EXECUTORLESS BY DESIGN (canon 2.2, 2026-09-22). The authority here is \
            \ (enforce-guard (UR_DSA-ORA|Guard fvt-id)) -- a GUARD, not an account. There is no \
            \ Ouronet account to bind an executor to, and inventing one would be a name nothing \
            \ checks, which 4f rates worse than none. \
            \ \
            \ The attribution exists ONE LEVEL UP and is recorded there: C_SetOracleAuth is what \
            \ registers this guard, and it takes an <executor> proven against the vault owner. \
            \ So the ledger can answer WHO AUTHORISED this oracle, which is the question that \
            \ has an account-shaped answer. \
            \ with NOW (fresh oracle-ts resets the 25h expiry). Authorized by the registered oracle guard. \
            \ P|UEV_IMC + DSA|A>ORACLE-WRITE. Bills GAS|ORACLE-WRITE."
        (P|UEV_IMC)
        (with-capability (DSA|A>ORACLE-WRITE fvt-id score-entity-id nodes uptime)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WU_Agency-Oracle fvt-id score-entity-id nodes uptime)
                (XI_ApplyCapture fvt-id score-entity-id (at "block-time" (chain-data)))
                (URCi_OracleWrite patron [score-entity-id])
            )
        )
    )
    (defun A_ToggleExternalOracle:string (patron:string executor:string on:bool)
        @doc "DSA MODULE ADMIN (GOV): flip the SINGULAR GLOBAL external-oracle switch for ALL operators at once. \
            \ OFF ⇒ external oracling is bypassed protocol-wide — every agency captures its STORED weight (oracle \
            \ entries, fresh or stale, are ignored); ON ⇒ the oracle-validity freshness gate applies (an operator \
            \ with no/stale entry captures 0). Composes P|SECURE-CALLER for the FVT global-config write. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the admin \
            \ key: GOV|DSA_ADMIN decides whether the call proceeds. The EXECUTOR is the ACTOR \
            \ among the keyholders, proven by CAP_EnforceAccountOwnership -- authority and \
            \ attribution are orthogonal and neither substitutes for the other. This switch is \
            \ SINGULAR AND GLOBAL, so the audit trail for WHICH keyholder flipped it matters \
            \ more here than for a per-entity admin op, not less. Same treatment as DEMIPAD's \
            \ four admin ops and LIQUID::A_MigrateLiquidFunds."
        (let
            (
                (ref-DALOS-X:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS-X::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (GOV|DSA_ADMIN)
            (with-capability (P|SECURE-CALLER)
                (RPS.XE_SetExternalOracle on)
            )
        )
    )
    (defun A_SetOracleValidity:string (patron:string executor:string seconds:integer)
        @doc "DSA MODULE ADMIN (GOV): set the GLOBAL oracle-validity window (seconds; the freshness horizon an \
            \ oracle write is honored for while external-oracle is ON). Must be positive. Composes P|SECURE-CALLER \
            \ for the FVT global-config write. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the admin \
            \ key: GOV|DSA_ADMIN decides whether the call proceeds. The EXECUTOR is the ACTOR \
            \ among the keyholders, proven by CAP_EnforceAccountOwnership -- authority and \
            \ attribution are orthogonal and neither substitutes for the other. This switch is \
            \ SINGULAR AND GLOBAL, so the audit trail for WHICH keyholder flipped it matters \
            \ more here than for a per-entity admin op, not less. Same treatment as DEMIPAD's \
            \ four admin ops and LIQUID::A_MigrateLiquidFunds."
        (let
            (
                (ref-DALOS-X:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS-X::CAP_EnforceAccountOwnership executor)
        )
        (enforce (> seconds 0) "oracle-validity must be positive")
        (with-capability (GOV|DSA_ADMIN)
            (with-capability (P|SECURE-CALLER)
                (RPS.XE_SetOracleValidity seconds)
            )
        )
    )
    (defun C_WithdrawRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
        @doc "Owner-only: dispose the whole royalty pool (uptime-shortfall custody) of <reward-dptf-id> on a DSA \
            \ vault by WITHDRAWING it to the FVT owner (delegates the AQP-custody move + zero to the FVT primitive \
            \ FVT::XE_WithdrawRoyalty, which holds the custody-governor authority). P|UEV_IMC + DSA|C>WITHDRAW-ROYALTY. \
            \ Bills GAS|WITHDRAW-ROYALTY merged with the custody transfer's IGNIS. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>WITHDRAW-ROYALTY resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>WITHDRAW-ROYALTY patron executor fvt-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [ (URCi_WithdrawRoyalty patron [fvt-id])
                      (RPS.XE_WithdrawRoyalty patron fvt-id reward-dptf-id (RPS.UR_FVT|OwnerKonto fvt-id)) ]
                    [fvt-id])
            )
        )
    )
    (defun C_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
        @doc "Owner-only: dispose the whole royalty pool of <reward-dptf-id> on a DSA vault by BURNING it (delegates \
            \ the AQP-custody burn + zero to FVT::XE_BurnRoyalty; AQP|SC_NAME holds the autonomic burn role). \
            \ P|UEV_IMC + DSA|C>BURN-ROYALTY. Bills GAS|BURN-ROYALTY merged with the burn's IGNIS. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>BURN-ROYALTY resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>BURN-ROYALTY patron executor fvt-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [ (URCi_BurnRoyalty patron [fvt-id])
                      (RPS.XE_BurnRoyalty patron fvt-id reward-dptf-id) ]
                    [fvt-id])
            )
        )
    )
    (defun C_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string swpair:string)
        @doc "Owner-only: dispose the whole royalty pool of <reward-dptf-id> on a DSA vault by FUELING <swpair> \
            \ (add liquidity WITHOUT minting LP — delegates to FVT::XE_FuelRoyalty; the reward-dptf must be a token \
            \ of the swpair). P|UEV_IMC + DSA|C>FUEL-ROYALTY. Bills GAS|FUEL-ROYALTY merged with the fuel's IGNIS. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>FUEL-ROYALTY resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>FUEL-ROYALTY patron executor fvt-id swpair)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [ (URCi_FuelRoyalty patron [fvt-id])
                      (RPS.XE_FuelRoyalty patron fvt-id reward-dptf-id swpair) ]
                    [fvt-id])
            )
        )
    )
    (defun C_SetAgencyAdminName:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string admin-name:string)
        @doc "VAULT OWNER: set (or clear, with BAR) the administrative name this vault displays \
            \ for one of its agencies. Gated by DSA|C>SET-AGENCY-ADMIN-NAME. Bills \
            \ GAS|SET-AGENCY-ADMIN. \
            \ \
            \ READS THE ROW FIRST AND PRESERVES WHAT IT MAY NOT CHANGE. `slot-limit` and \
            \ `topup-pct` belong to the OPERATOR; this caller carries them through untouched. \
            \ WI_AgencyAdmin writes the row whole on purpose, so preserving them is the \
            \ caller's job and is visible here rather than hidden in a partial-write helper \
            \ that could silently default a field its caller had no right to."
        (P|UEV_IMC)
        (with-capability (DSA|C>SET-AGENCY-ADMIN-NAME patron executor fvt-id score-entity-id admin-name)
            (let
                (
                    (cur:object{DSA|AgencyAdmin}
                        (UR_DSA-ADM|Row fvt-id score-entity-id))
                )
                (WI_AgencyAdmin fvt-id score-entity-id admin-name
                    (at "slot-limit" cur) (at "topup-pct" cur))
                (URCi_SetAgencyAdmin patron [score-entity-id])
            )
        )
    )
    (defun C_SetAgencySlots:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string
         slot-limit:integer topup-pct:integer)
        @doc "AGENCY OPERATOR: declare this agency's admission limit -- whole capture units of \
            \ BARE score, plus optional topup headroom as a percent of ONE unit. Gated by \
            \ DSA|C>SET-AGENCY-SLOTS. Bills GAS|SET-AGENCY-ADMIN. \
            \ \
            \ PRESERVES THE ADMIN NAME, which is the VAULT OWNER's and not this caller's -- the \
            \ exact mirror of C_SetAgencyAdminName preserving the slots. The two setters write \
            \ the same row and neither may reach into the other's field."
        (P|UEV_IMC)
        (with-capability (DSA|C>SET-AGENCY-SLOTS patron executor fvt-id score-entity-id slot-limit topup-pct)
            (let
                (
                    (cur:object{DSA|AgencyAdmin}
                        (UR_DSA-ADM|Row fvt-id score-entity-id))
                )
                (WI_AgencyAdmin fvt-id score-entity-id (at "admin-name" cur) slot-limit topup-pct)
                (URCi_SetAgencyAdmin patron [score-entity-id])
            )
        )
    )
    (defun C_SetAgencyFee:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Owner-only: change a delegation agency's operator fee-per-mille. Updates DSA|Agency + mirrors it onto \
            \ the FVT member (FVT::XE_SetAgencyFee) so the next inject uses the new split. Safe + O(1) — the fee is \
            \ never in a stored weight, so this reprices only FUTURE injects, no per-delegator recompute. P|UEV_IMC + \
            \ DSA|C>SET-AGENCY-FEE. Bills GAS|SET-AGENCY-FEE. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>SET-AGENCY-FEE resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>SET-AGENCY-FEE patron executor fvt-id score-entity-id fee-per-mille)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WU_Agency-Fee fvt-id score-entity-id fee-per-mille)
                (RPS.XE_SetAgencyFee fvt-id score-entity-id (UR_DSA-AGN|Operator fvt-id score-entity-id) fee-per-mille)
                (URCi_SetAgencyFee patron [score-entity-id])
            )
        )
    )
    (defun C_CloseAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        @doc "OPERATOR-only: wind an agency down. Three writes, and each is one half of the \
            \ close: \
            \ \
            \   1. DISABLE THE MEMBER (RPS::XE_ToggleScoreEntityLink false). It earns nothing \
            \      from new injections. It is NOT removed -- an fvt-link is permanent, so \
            \      removal from an FVT is not a thing the chain offers; disabling is. \
            \      Already-accrued rewards are untouched and former delegators may still collect. \
            \   2. RECORD IT (closed = true), so the row says what happened rather than leaving \
            \      a disabled member indistinguishable from one an owner toggled off. \
            \   3. RELEASE THE FLOOR (AQP-POOL::XE_ClearDelegationFloor). This is the one that \
            \      matters to the operator: until now their collateral could not leave. \
            \      Zeroing the floor IS the closed mark as far as the pool is concerned, which \
            \      is why AQP-POOL needs no knowledge of agencies and never reads this module. \
            \ \
            \ WHAT IT DELIBERATELY DOES NOT DO is move assets. The operator unstakes normally \
            \ afterwards, through the same path as anyone else -- the lock is simply gone. \
            \ Folding a withdrawal in here would mean this function had to know about nonces, \
            \ custody and gas, all of which the stake flow already does properly. \
            \ \
            \ DELEGATORS ARE NOT TOUCHED EITHER. If any remain, they unstake (or are vacated) on \
            \ their own terms; their rewards are theirs. Only once everyone is out can the \
            \ scores be revoked from the pool -- UEV_AQP|ScoreDrainComplete refuses while any \
            \ holder carries weight, which is what makes retirement a separate, later step. \
            \ P|UEV_IMC + DSA|C>CLOSE-AGENCY. Bills GAS|OPEN-AGENCY (same shape of work). \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- the capability resolves it IN PLACE. It \
            \ binds `(= executor operator)` against `UR_DSA-AGN|Operator`, then separately runs \
            \ `CAP_EnforceAccountOwnership` on that same DERIVED account. Both halves are \
            \ present: the authority is proven and the actor is named against it. The matcher \
            \ looks for the enforce applied to `executor`; here it is applied to the name \
            \ `executor` was just proven equal to -- the identical shape C_SetAgencyFee uses. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>CLOSE-AGENCY patron executor fvt-id score-entity-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    (pool-id:string (UR_DSA-OPA|PoolId fvt-id executor))
                )
                (RPS.XE_ToggleScoreEntityLink fvt-id score-entity-id false)
                (WU_Agency-Closed fvt-id score-entity-id true)
                (ref-AQP::XE_ClearDelegationFloor pool-id)
                (URCi_OpenAgency patron [score-entity-id])
            )
        )
    )
    (defun C_ReopenAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer display-name:string)
        @doc "OPERATOR-only: bring a closed agency back, REUSING its triplet and its pool. \
            \ \
            \ Mints nothing. That is the whole point: a cycle of open/close/open would otherwise \
            \ add three permanent fvt-links and a ScoreEntityLink row to the vault each time, and \
            \ the vault's score-entity count is what the open flow's stake leg scans -- so \
            \ littering it makes every future open dearer for everyone, forever. \
            \ \
            \ IT CANNOT GO THROUGH ADMISSION even if we wanted it to: FVT|XE>ADMIT-DELEGATION \
            \ requires all three fvt-links BAR and they never clear. So this re-ENABLES the \
            \ member that was never removed, re-stamps the floor on the pool that was never \
            \ deleted, and lets the caller rename the agency -- the score ids are fixed at mint \
            \ and would otherwise force a reopened agency to wear its first name forever. \
            \ \
            \ THE CALLER MUST RE-STAKE. Like the open, the gate is the Talos flow's terminal \
            \ check, not this function's: reopening with nothing staked would leave a live \
            \ member with no collateral behind it. P|UEV_IMC + DSA|C>REOPEN-AGENCY. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- the capability resolves it IN PLACE. It \
            \ binds `(= executor operator)` against `UR_DSA-AGN|Operator`, then separately runs \
            \ `CAP_EnforceAccountOwnership` on that same DERIVED account. Both halves are \
            \ present: the authority is proven and the actor is named against it. The matcher \
            \ looks for the enforce applied to `executor`; here it is applied to the name \
            \ `executor` was just proven equal to -- the identical shape C_SetAgencyFee uses. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>REOPEN-AGENCY patron executor fvt-id score-entity-id fee-per-mille)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    (pool-id:string (UR_DSA-OPA|PoolId fvt-id executor))
                    (lock:decimal (URC_DsaOpenGate fvt-id))
                )
                (RPS.XE_ToggleScoreEntityLink fvt-id score-entity-id true)
                (WU_Agency-Closed fvt-id score-entity-id false)
                (WU_Agency-Fee fvt-id score-entity-id fee-per-mille)
                (RPS.XE_SetAgencyFee fvt-id score-entity-id executor fee-per-mille)
                (WU_Agency-DisplayName fvt-id score-entity-id display-name)
                (ref-AQP::XE_SetDelegationFloor pool-id lock)
                (URCi_OpenAgency patron [score-entity-id])
            )
        )
    )
    (defun C_AdmitAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Core admit of the ATOMIC open (the Talos AQP-DSA|CC_OpenAgency flow drives the full sequence): admit \
            \ the operator's BLANK triplet as a delegation member of the class-0 vault FVT (XE_AdmitDelegationMember \
            \ — requires the sub-scores' fvt-links BAR, i.e. unstaked) + flip delegation on + record DSA|Agency. \
            \ Does NOT stake or gate: the deep DPDC custody transfer of the operator's stake needs the caller's \
            \ guard registered in DPDC-T's IMP, which is P|TS (Talos) — so the Talos flow performs the stake under \
            \ P|TS after this admit, then calls UEV_OpenGate as the terminal atomic check (a short stake reverts the \
            \ whole open). P|UEV_IMC + DSA|C>OPEN-AGENCY. Bills GAS|OPEN-AGENCY. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. DSA|C>OPEN-AGENCY validates the vault \
            \ template and the fee range; the OPERATOR's account ownership is enforced \
            \ downstream in FVT|XE>ADMIT-DELEGATION, which its own @doc already said. Stated \
            \ here too, because the canon requires the route to be written in the FUNCTION. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>OPEN-AGENCY patron executor fvt-id score-entity-id fee-per-mille)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (RPS.XE_AdmitDelegationMember fvt-id score-entity-id executor)
                (enforce (not (URC_DsaOperatorHasAgency fvt-id executor))
                    "This account already has an agency on this vault. Reopen it instead of opening a second.")
                (RPS.XE_SetMemberDelegation fvt-id score-entity-id true)
                (WI_Agency fvt-id score-entity-id (UDC_DSA|Agency executor fee-per-mille 0 DSA_UPTIME_FULL fvt-id score-entity-id))
                (let ((ref-SCR:module{AcquisitionScoresV15} AQP-SCORE))
                    (WI_OperatorAgency fvt-id executor
                        (UDC_DSA|OperatorAgency score-entity-id
                            (ref-SCR::UR_SCR|ScoreAqpoolLink
                                (ref-SCR::URC_ScoreEntityAnchorId score-entity-id))
                            fvt-id executor)))
                (RPS.XE_SetAgencyFee fvt-id score-entity-id executor fee-per-mille)
                (URCi_OpenAgency patron [score-entity-id])
            )
        )
    )
    (defun C_RecomputeCapture:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string score-entity-id:string)
        @doc "EXECUTORLESS BY DESIGN (canon 2.2, 2026-09-22): DSA|C>RECOMPUTE-CAPTURE validates \
            \ that the template is active and the score entity is a delegation member, and \
            \ proves NO account. It recomputes a DERIVED aggregate from stored weight and the \
            \ oracle entry -- idempotent truth-restoration, paid for by the patron -- so it is \
            \ deliberately permissionless, the same disposition 03_AQP's anchor syncs and \
            \ DALOS|C_UpdateEliteAccount carry. Neither parameter is an account: <fvt-id> and \
            \ <score-entity-id> are entities, so there is no executee either. \
            \ \
            \ Permissionless: recompute an agency's capture from its CURRENT quintessence (after a delegator \
            \ stake/unstake changed Q), PRESERVING the stored oracle-ts (a stake must not refresh oracle freshness). \
            \ P|UEV_IMC + DSA|C>RECOMPUTE-CAPTURE. Bills GAS|RECOMPUTE-CAPTURE."
        (P|UEV_IMC)
        (with-capability (DSA|C>RECOMPUTE-CAPTURE patron fvt-id score-entity-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (XI_ApplyCapture fvt-id score-entity-id (RPS.UR_FVT-SEL|OracleTs fvt-id score-entity-id))
                (URCi_RecomputeCapture patron [score-entity-id])
            )
        )
    )
)

;; --- tables for 08_DSA.pact (7 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table DSA|T|Template)
;; (create-table DSA|T|Agency)
;; (create-table DSA|T|OracleAuth)
;; (create-table DSA|T|OperatorAgency)
;; (create-table DSA|T|AgencyAdmin)

