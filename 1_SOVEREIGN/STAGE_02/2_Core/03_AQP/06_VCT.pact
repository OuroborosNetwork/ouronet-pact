;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface AcquisitionVacateV14
    @doc "Interface for the AQP pool-vacate subsystem. Declares UC_ helpers for slice \
        \ sizing, URC_/URH_ readers for vacate progress, per-asset inventory and gas-bounded \
        \ owner-array checks, URHC_ slice-plan builders, per-fungibility XB_Vacate leg \
        \ writers, the CC_FullVacate drain flow, and C_AbortVacate/C_FinalizeVacate client \
        \ entrypoints returning IGNIS OutputCumulators."

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables  ⟨cannot exist in an interface⟩
    ;;{G4}  capabilities
    ;;{G5}  functions
    (defun GOV|Demiurgoi ())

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
    ;; [UC]  compute
    (defun UC_ComputeMinSliceCount:integer (unit-count:integer vacate-kind:integer))
    (defun UC_ZeroIntAmountsMatrix:[[integer]] (nonces-array:[[integer]]))
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;; [UR]  read
    (defun UR_VacateInProgress:bool (pool-id:string))
    (defun URC_PoolFullyVacated:bool (pool-id:string))
    (defun URC_TfOwnerArraysGasOk:bool (owner-ids:[string] beneficiary-ids:[string] amounts:[decimal]))
    (defun URC_BatchOwnerArraysGasOk:bool (owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] gas-max:integer))
    ;; [URH] heavy-read
    (defun URHC_BuildVacateSlicePlan:object
        (pool-id:string asset-id:string vacate-kind:integer slice-count:integer))
    (defun URHC_VacateUnitCountForKind:integer
        (pool-id:string asset-id:string vacate-kind:integer))
    (defun URH_VacateTfInventory:object (pool-id:string dptf-id:string))
    (defun URH_VacateOfInventory:object (pool-id:string dpof-id:string))
    (defun URH_VacateCollectableInventory:object (pool-id:string collectable-id:string son:bool))
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;; [XB]
    (defun XB_VacateTrueFungible:object{IgnisCollectorV4.OutputCumulator} (executor:string pool-id:string))
    (defun XB_VacateOrtoFungible:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string pool-id:string dpof-id:string))
    (defun XB_VacateSemiFungible:object{IgnisCollectorV4.OutputCumulator} (executor:string pool-id:string dpsf-id:string))
    (defun XB_VacateNonFungible:object{IgnisCollectorV4.OutputCumulator} (executor:string pool-id:string dpnf-id:string))
    ;;{5.7}  User [A/C]
    ;; [C]   client
    (defun CC_FullVacate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string pool-id:string))
    (defun CCp_BatchVacateTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal]))
    (defun CCp_BatchVacateOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]]))
    (defun CCp_BatchVacateCollectables:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun CCp_BatchDrainTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal]))
    (defun CCp_BatchDrainOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]]))
    (defun CCp_BatchDrainCollectable:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun C_AbortVacate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string pool-id:string))
    (defun C_FinalizeVacate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string pool-id:string))


    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun CAP_VctVacatePoolOwner (pool-id:string))
    (defun UC_BatchNonceTotal:integer (nonces-array:[[integer]]))
    (defun UC_CeilDiv:integer (numerator:integer denominator:integer))
    (defun UC_DecimalAmountsMatrixToInt:[[integer]] (rows:[[decimal]]))
    (defun UC_DecimalAmountsRowToInt:[integer] (amounts:[decimal]))
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ())
    (defun UC_GasMaxForKind:integer (vacate-kind:integer))
    (defun UC_OwnerRowNonceTotal:integer (owner-rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun UC_VacateCollectableLegsToVacateArrays:object (legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun UC_VacateDecimalAmountsToIntegers:[integer] (amounts:[decimal]))
    (defun UC_VacateKindSon:bool (vacate-kind:integer))
    (defun UC_VacateMergeDecimalNonceRowsForBeneficiary:object (beneficiary-id:string beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[decimal]]))
    (defun UC_VacateMergeIntNonceRowsForBeneficiary:object (beneficiary-id:string beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun UC_VacateOfLegsToVacateArrays:object (legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun UC_VacateOrtoDestinations:[string] (owner-ids:[string] beneficiary-ids:[string]))
    (defun UC_VacateSumAmountForBeneficiaryFromLegs:decimal (beneficiary-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]))
    (defun UC_VacateTfLegsToTftBulkArrays:object (legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]))
    (defun UC_VacateUniqueBeneficiaries:[string] (beneficiary-ids:[string]))
    (defun UC_VacateUniqueBeneficiariesFromLegs:[string] (legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]))
    (defun UC_ZeroIntAmountsRow:[integer] (nonces:[integer]))
    (defun UEV_ExecutorIzVacatePoolOwner (executor:string pool-id:string))
    (defun UEV_TrueFungibleStakeNotReserved (dptf-id:string))
    (defun URHC_VacateNonceTotalForKind:integer (pool-id:string asset-id:string vacate-kind:integer))
    (defun URHC_VacateOwnerCountForKind:integer (pool-id:string asset-id:string vacate-kind:integer))
    (defun UR_VacateSessionFields:object (pool-id:string))

    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun UC_VacateBulkDestinations:[string] (destinations:[string]))
    (defun UC_VacateMergeIntRowsByDestination:object (destinations:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun UC_VacateMergeNonceRowsByDestination:object (destinations:[string] nonces-array:[[integer]]))
    (defun URCi_BatchDrainCollectable:decimal (pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun URCi_BatchDrainOrtoFungible:decimal (pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun URCi_BatchDrainTrueFungible:decimal (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]))
    (defun URCi_BatchVacateCollectables:decimal (pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun URCi_BatchVacateOrtoFungible:decimal (pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun URCi_BatchVacateTrueFungible:decimal (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]))
    (defun URCi_FinalizeVacate:object{IgnisCollectorV4.OutputCumulator} ())
    (defun URCi_FullVacate:decimal (pool-id:string
         tf-lanes:[object{AcquisitionSchemasV11.VCT|VacateTfLane}]
         of-lanes:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}]
         coll-lanes:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}]
         coll-son:bool))
    (defun URCi_VacateNonFungible:decimal (pool-id:string dpnf-id:string))
    (defun URCi_VacateOrtoFungible:decimal (pool-id:string dpof-id:string))
    (defun URCi_VacateSemiFungible:decimal (pool-id:string dpsf-id:string))
    (defun URCi_VacateTrueFungible:decimal (pool-id:string))
)

;; =============================================================================
;; AQP-VCT — Acquisition Vacate (pool-owner forced unstake)
;; =============================================================================
;; Two UI variants — pick one per pool × asset stream:
;;
;;   FULL (one tx, Talos wired) — input is JUST the pool-id (+ asset-id for the XB_ per-stream forms)
;;     CC_FullVacate(pool-id) — AGNOSTIC: VCT reads aqp-class, scans the pool inventory ON-CHAIN
;;       (lanes derived from asset-id, no UI arrays) and vacates every asset type; auto-begin →
;;       vacate all → auto-finalize (re-enable stake). Fits a pool that empties inside one tx.
;;     XB_Vacate{TrueFungible,OrtoFungible,SemiFungible,NonFungible} — one asset stream of a pool,
;;       same on-chain scan, standalone or as the family branch CC_FullVacate composes.
;;
;;   STATELESS BATCHED LEGS (multi-tx, Talos wired) — for pools too large to empty in one tx
;;     Cp_BatchVacate{TrueFungible,OrtoFungible,Collectables}(… owner/beneficiary/nonce slice …) —
;;       UI splits inventory into gas-safe, disjoint (owner,beneficiary[,nonce]) slices and fires N
;;       parallel txs. There is NO finalize flag: the first batch auto-begins (freeze stake+unstake+
;;       the pool's FVTs), each batch drains its slice, and the batch that empties the pool
;;       (URC_PoolFullyVacated — all ≤7 scores nzs==0) auto-finalizes/unfreezes. Chainweb serial
;;       execution means the batches integrate one-at-a-time → no write conflicts, first/last safe.
;;     C_AbortVacate(pool-id) clears vacate-in-progress; stake stays disabled (ops re-enable).
;;
;; Vacate entity = OWNER (custody recipient). One owner may have multiple beneficiaries.
;; Bulk transfer list: parallel owner-ids, beneficiary-ids, amounts (or nonces per owner row).
;; Table unwind dedupes by unique beneficiary (shared beneficiaries across owners).
;;
;; TF vacate unit of work = one object{AcquisitionSchemasV11.VCT|VacateTfLeg} (owner × beneficiary × balance).
;;   URHC_VacateTfOwnerRows → legs; all TF vacate XI_* take legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}].
;;
;; Phases for FULL TF VACATE (unwind before transfer):
;;   2] Trackers — per leg: AQP|XE_ZeroDptfTrackerSlot (write-only)
;;   3] SCORE   — per unique beneficiary × employed scores: SCR|XE_ApplyTrueFungibleStakeDelta
;;   4] RPS     — XI_3|RpsVacatePreZero; FVT anchor refresh; book unclaimed; checkpoint
;;   0] Transfer — TFT bulk custody return LAST
;;
;; Vacate orchestration lives in AQP-VCT. Back modules expose only core XE table writers and stake/RPS primitives.
;;
;; Session / full C_*: each owns a master @event VCT|C>* cap; body calls XI_* on leg lists.
;; =============================================================================

(module AQP-VCT GOV
    @doc "Sovereign vacate module that unwinds an AQP pool by returning every staked \
        \ position to owners. Works over slice-payload/plan and per-leg inventory/lane \
        \ schemas to batch-drain TF/OF/SF/NF stakes in gas-bounded slices. Provides \
        \ XB_Vacate per-fungibility leg writers, the CC_FullVacate paginated drain, and \
        \ owner-gated C_AbortVacate / C_FinalizeVacate; finalize requires the pool empty and \
        \ nukes the employed scores' totals via AQP-SCORE."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    (implements OuronetPolicyV2)
    (implements AcquisitionVacateV14)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    (defconst GOV|MD_VCT (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV () (compose-capability (GOV|VCT_ADMIN)))
    (defcap GOV|VCT_ADMIN () (enforce-guard GOV|MD_VCT))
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
    (defconst P|I (P|Info))
    ;;{P2}  schemas
    ;;{P3}  tables
    (deftable P|T:{OuronetPolicyV2.P|S})                          ;;Key = <Policy-Name>
    (deftable P|MT:{OuronetPolicyV2.P|MS})                        ;;Key = module P|I singleton
    ;;{P4}  capabilities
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
    ;;{P5}  functions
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
        (with-capability (GOV|VCT_ADMIN)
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
                ;;
                (dg:guard (create-capability-guard (SECURE)))
                (mg:guard (create-capability-guard (P|VCT|CALLER)))
                (rg:guard (create-capability-guard (P|VCT|REMOTE-GOV)))
            )
            (ref-P|SCR::P|A_AddIMP dg)
            (ref-P|AQP::P|A_AddIMP dg)
            (ref-P|FVT::P|A_AddIMP dg)
            ;; #75 B': VCT's RPS-vacate pre-zero drives RPS::XE_BankScorePendingRewards — register on RPS IMP.
            (ref-P|RPS::P|A_AddIMP dg)
            (ref-P|AQP::P|A_Add "VCT|RemoteAqpGov" rg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|DPDC-T::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR (CT_Bar))
    (defconst AQP|SC_NAME (CT_AqpScName))
    (defconst VACATE-KIND-TF 1)
    (defconst VACATE-KIND-OF 2)
    (defconst VACATE-KIND-DPSF 3)
    (defconst VACATE-KIND-DPNF 4)
    ;; REPL gas sweep (REPL/VCT-gas-sweep.repl) tunes these; keep above probe ladder max during profiling.
    ;; VACATE-MAX-NONCES IS GONE, 2026-11-02. It capped a batch at 64 total nonces, which bound
    ;; FAR BEFORE the beneficiary-aware gas model it sat beside: that model admits ~159 nonces in a
    ;; concentrated batch (see URC_BatchOwnerArraysGasOk's own @doc), so the flat 64 silently made
    ;; the upgrade unreachable and forced ~3x the transactions a pool actually needs.
    ;; The batch size is the CALLER's to choose now, bounded by the one thing that is really
    ;; scarce -- gas -- which URC_BatchOwnerArraysGasOk already enforces per batch.
    (defconst VACATE-FULL-MAX-LEGS 128)
    (defconst VACATE-FULL-MAX-NONCES 512)
    (defconst VACATE-GAS-MAX-TF 24)                     ;; legacy flat caps — superseded by the beneficiary-aware model below,
    (defconst VACATE-GAS-MAX-OF 33)                     ;; kept for UC_ComputeMinSliceCount / slice-plan references.
    (defconst VACATE-GAS-MAX-DPSF 29)
    (defconst VACATE-GAS-MAX-DPNF 30)
    ;; Vacate-v2 Phase 2 — beneficiary-aware gas model (measured; applies to BOTH v1 vacate and v2 drain).
    ;; est = unique-bens × PER-BEN + positions × PER-POS ≤ BUDGET. Cost is dominated by the per-beneficiary
    ;; settle (~67-85k); the per-position marginal is small (~4k bare / ~10k trait-rich).
    ;; ROLE (Phase 2 Step 3): this on-chain check is a GENEROUS BACKSTOP + the UI's seed — NOT the optimizer.
    ;; The UI sizes real batches by simulating (/local dry-run) against the true, model-dependent gas and the
    ;; node's gas meter is the real enforcement; an aborted oversized batch is atomic (rolls back — submitter's
    ;; gas, no protocol harm). So the coefficients are the CHEAPEST realistic case (bare NFT, low settle), making
    ;; the cap loose enough to never throttle a well-simulated batch: ~481 concentrated / ~25 spread. It only
    ;; rejects egregiously-oversized / non-simulated batches early with a clean error. UC_ComputeMinSliceCount
    ;; seeds the UI's optimization loop from the same model (concentrated slice size).
    (defconst VACATE-GAS-BUDGET 2000000)
    (defconst VACATE-GAS-PER-BEN 75000)
    (defconst VACATE-GAS-PER-POS 4000)
    ;;{3.2}  schemas
    ;; Offline plan schemas (SlicePayload / VacateSlicePlan). No Job/Slice session tables.
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    (defcap SECURE () true)
    ;;{C2}  Simple
    ;;{C3}  Composed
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                ;;
                (class-ok:bool (ref-AQP::URC_StakeTrueFungiblePoolClassOk pool-id))
                (asset-ok:bool (ref-AQP::URC_StakeTrueFungibleDptfMatchesPool pool-id dptf-id))
                (gas-ok:bool (URC_TfOwnerArraysGasOk owner-ids beneficiary-ids amounts))
                (legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                ;;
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                ;;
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (enforce (contains (ref-AQP::UR_AQP|PoolAqpClass pool-id) [0 1 2 3 4])
                "VCT|C>VACATE: unknown aqp-class")
        )
        (compose-capability (SECURE))
        (compose-capability (P|VCT|RECIPE))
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
    (defun CT_AqpScName:string ()
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::GOV|AQP|SC_NAME)
        )
    )
    ;; [UDC] construct
    (defun UDC_TfSlicePayload:object{AcquisitionSchemasV11.VCT|SlicePayload}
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
    (defun UDC_NonceSlicePayload:object{AcquisitionSchemasV11.VCT|SlicePayload}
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
    (defun UDC_VacateSlicePlan:object{AcquisitionSchemasV11.VCT|VacateSlicePlan}
        (
            vacate-job-id:string
            pool-id:string
            asset-id:string
            vacate-asset-kind:integer
            slice-count:integer
            slices:[object{AcquisitionSchemasV11.VCT|SlicePayload}]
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
    ;;
    (defun UDC_VacateTfLeg:object{AcquisitionSchemasV11.VCT|VacateTfLeg}
        (owner-id:string beneficiary-id:string balance:decimal)
        @doc "Construct a TF vacate leg object (owner, beneficiary, staked balance)."
        {"owner-id" : owner-id, "beneficiary-id" : beneficiary-id, "balance" : balance}
    )
    (defun UDC_VacateNonceRow:object{AcquisitionSchemasV11.VCT|VacateNonceRow}
        (owner-id:string beneficiary-id:string nonce:integer balance:decimal)
        @doc "Construct a single-nonce vacate row object (owner, beneficiary, nonce, balance)."
        {"owner-id" : owner-id, "beneficiary-id" : beneficiary-id, "nonce" : nonce, "balance" : balance}
    )
    (defun UDC_VacateNonceLeg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}
        (owner-id:string beneficiary-id:string nonces:[integer] amounts:[decimal])
        @doc "Construct a per-owner nonce vacate leg object (owner, beneficiary, nonces, amounts)."
        {"owner-id" : owner-id, "beneficiary-id" : beneficiary-id, "nonces" : nonces, "amounts" : amounts}
    )
    (defun UDC_VacateTfLane:object{AcquisitionSchemasV11.VCT|VacateTfLane}
        (asset-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        @doc "Construct a TF vacate lane object (asset-id + its TF legs)."
        {"asset-id" : asset-id, "legs" : legs}
    )
    (defun UDC_VacateNonceLane:object{AcquisitionSchemasV11.VCT|VacateNonceLane}
        (asset-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        @doc "Construct a nonce vacate lane object (asset-id + its nonce legs)."
        {"asset-id" : asset-id, "legs" : legs}
    )
    (defun UDC_VacateTfInventory:object{AcquisitionSchemasV11.VCT|VacateTfInventory}
        (legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        @doc "Construct a TF vacate inventory object (legs + derived leg-count)."
        {"legs" : legs, "leg-count" : (length legs)}
    )
    (defun UDC_VacateNonceLegInventory:object{AcquisitionSchemasV11.VCT|VacateNonceLegInventory}
        (legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        @doc "Construct a nonce vacate inventory object (legs + derived leg-count)."
        {"legs" : legs, "leg-count" : (length legs)}
    )
    ;;{5.2}  Compute [UC]
    ;; [UC]  compute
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
    (defun UC_OwnerRowNonceTotal:integer (owner-rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        @doc "Total nonce count across per-owner vacate nonce rows (sum of each row's nonce count)."
        (fold
            (+)
            0
            (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (length (at "nonces" row))) owner-rows)
        )
    )
    (defun UC_SplitNonceOwnerRowToMax:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
        (owner-row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg} max-nonces:integer)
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
    (defun UC_ExpandNonceOwnerRowsForGasMax:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
        (owner-rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}] max-nonces:integer)
        @doc "Expand per-owner nonce rows into gas-bounded rows by splitting any row whose nonce count exceeds \
            \ <max-nonces> (via UC_SplitNonceOwnerRowToMax)."
        (fold
            (lambda
                (acc:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
                    owner-row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}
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
    (defun UC_TfSlicePayloadFromOwnerRows:object{AcquisitionSchemasV11.VCT|SlicePayload}
        (pool-id:string asset-id:string owner-rows:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        @doc "Build a TF vacate SlicePayload from per-owner TF legs (projects the owner / beneficiary / balance \
            \ parallel arrays and stamps VACATE-KIND-TF)."
        (UDC_TfSlicePayload
            pool-id
            asset-id
            VACATE-KIND-TF
            (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateTfLeg}) (at "owner-id" row)) owner-rows)
            (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateTfLeg}) (at "beneficiary-id" row)) owner-rows)
            (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateTfLeg}) (at "balance" row)) owner-rows)
        )
    )
    (defun UC_NonceSlicePayloadFromOwnerRows:object{AcquisitionSchemasV11.VCT|SlicePayload}
        (pool-id:string asset-id:string vacate-kind:integer owner-rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        @doc "Build a nonce (OF/SF/NF) vacate SlicePayload from per-owner nonce rows: OF carries zeroed amounts, \
            \ SF/NF floor the decimal amounts to integers."
        (let
            (
                (nonces-array:[[integer]]
                    (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" row)) owner-rows)
                )
                (amounts-array:[[integer]]
                    (if (= vacate-kind VACATE-KIND-OF)
                        (UC_ZeroIntAmountsMatrix nonces-array)
                        (UC_DecimalAmountsMatrixToInt
                            (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "amounts" row)) owner-rows)
                        )
                    )
                )
            )
            (UDC_NonceSlicePayload
                pool-id
                asset-id
                vacate-kind
                (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" row)) owner-rows)
                (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" row)) owner-rows)
                nonces-array
                amounts-array
            )
        )
    )
    (defun UC_BuildTfVacateSlicePlanFromOwnerRows:object{AcquisitionSchemasV11.VCT|VacateSlicePlan}
        (
            pool-id:string
            asset-id:string
            slice-count:integer
            owner-rows:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]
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
                                (slice-owner-rows:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]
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
    (defun UC_BuildNonceVacateSlicePlanFromOwnerRows:object{AcquisitionSchemasV11.VCT|VacateSlicePlan}
        (
            pool-id:string
            asset-id:string
            vacate-kind:integer
            slice-count:integer
            owner-rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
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
                                (slice-owner-rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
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
    (defun UC_MergeVacateNonceRowIntoLegs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
        (acc:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}] owner-id:string beneficiary-id:string nonce:integer amount:decimal)
        @doc "Fold step: append one active nonce row into grouped vacate legs (owner × beneficiary)."
        (if (= (length acc) 0)
            [
                (UDC_VacateNonceLeg owner-id beneficiary-id [nonce] [amount])
            ]
            (let
                (
                    (last-idx:integer (- (length acc) 1))
                    (last:object{AcquisitionSchemasV11.VCT|VacateNonceLeg} (at last-idx acc))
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
    (defun UC_MergeVacateCollectableRowIntoLegs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
        (acc:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}] owner-id:string beneficiary-id:string nonce:integer amount:decimal)
        @doc "Fold step for collectable vacate legs — same grouping as UC_MergeVacateNonceRowIntoLegs."
        (if (= (length acc) 0)
            [
                (UDC_VacateNonceLeg owner-id beneficiary-id [nonce] [amount])
            ]
            (let
                (
                    (last-idx:integer (- (length acc) 1))
                    (last:object{AcquisitionSchemasV11.VCT|VacateNonceLeg} (at last-idx acc))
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
        ;;MADE TOTAL 2026-09-13. This used to index its own argument through
        ;;`(enumerate 0 (- (length amounts) 1))`, which is the descending-pair trap: on an EMPTY list
        ;;that is `(enumerate 0 -1)`, and Pact evaluates that to `[0, -1]` -- NOT the empty list -- so
        ;;the map then ran `(at 0 [])` and died on a native "Array index out of bounds" fault.
        ;;Its twin `UC_DecimalAmountsRowToInt` (above) does the identical job with a plain `map` and
        ;;is total; the two were verified to return identical results on every non-empty input.
        ;;
        ;;NOT A LIVE BUG, which is why this is a delegation rather than a behaviour change: every
        ;;leg reaching here is built by `UC_MergeVacateNonceRowIntoLegs`, which always constructs
        ;;with at least one element (`[nonce]` / `[amount]`) and only ever APPENDS -- so an empty
        ;;amounts row is unreachable today. It was a footgun armed for whoever next changes the leg
        ;;builder, and collapsing the duplicate removes it. Pinned by REPL/modules/AQP.repl <<AQP-F3>>.
        (UC_DecimalAmountsRowToInt amounts)
    )
    (defun UC_VacateOfLegsToVacateArrays:object (legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        @doc "Build parallel OF vacate batch arrays from VacateOfInventory legs (object{AcquisitionSchemasV11.VCT|VacateNonceLeg}). Module: AQP-VCT."
        {
            "owner-ids"             : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" leg)) legs)
            ,"beneficiary-ids"      : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" leg)) legs)
            ,"nonces-array"         : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" leg)) legs)
            ,"nonce-amounts-array"  : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "amounts" leg)) legs)
        }
    )
    (defun UC_VacateCollectableLegsToVacateArrays:object (legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        @doc "Build parallel collectable vacate batch arrays from VacateCollectableInventory legs. \
            \ Integer amounts via UC_VacateDecimalAmountsToIntegers. Module: AQP-VCT."
        {
            "owner-ids"         : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" leg)) legs)
            ,"beneficiary-ids"  : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" leg)) legs)
            ,"nonces-array"     : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" leg)) legs)
            ,"amounts-array"    : (map
                (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg})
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
    ;; ─────────────────────────────────────────────────────────────────────────────────────────
    ;; A BULK-TRANSFER RECEIVER LIST MUST BE UNIQUE, AND A VACATE LEG LIST IS NOT.
    ;;
    ;; Added 2026-11-06, after a live pool could not be vacated AT ALL -- not by the split path,
    ;; not by CC_FullVacate: "Unique Items Required, duplicate list item found: <account>".
    ;;
    ;; THE SHAPE MISMATCH. A vacate leg is keyed on the PAIR (owner, beneficiary) -- that is what
    ;; UC_MergeVacateCollectableRowIntoLegs builds and what the unwind needs, because the score
    ;; and rollup phases are per beneficiary. The TRANSFER needs something else entirely: one row
    ;; per DESTINATION ACCOUNT, because it is handing custody back. One owner who staked to two
    ;; beneficiaries is two legs and ONE destination, so the owner column carried that account
    ;; twice and `UEV_IzUnique` -- correctly -- refused the batch.
    ;;
    ;; SO THE LEGS ARE NOT CHANGED; the transfer is given the projection it actually wants. The
    ;; unwind keeps the per-(owner,beneficiary) arrays verbatim. Nothing about the uniqueness gate
    ;; is relaxed: it guards every token surface in the system against a double credit, and the
    ;; duplicate was wrong HERE, at the call site, not there.
    ;;
    ;; WHOLE-NONCE STAKING IS WHY THE MERGE IS A PLAIN CONCATENATION. Every stake entrypoint takes
    ;; `nonces:[integer]` with no amounts (TS02-C3 AQP-POOL|CC_Stake{SemiFungible,NonFungible}
    ;; Collectable / CC_StakeOrtoFungible), so a nonce belongs to exactly one (owner,beneficiary)
    ;; leg and a merged row can never repeat one. If partial-nonce staking is ever added, THIS
    ;; COMMENT IS THE THING THAT STOPS BEING TRUE and the merge must start summing per nonce.
    ;;
    ;; COST, MEASURED -- NOT ESTIMATED. O(rows x destinations) string comparisons.
    ;; `Kursan/AQP-scale-vacate.repl`, round 2, 15 TF legs: 837,374 gas before, 837,624 after.
    ;; +250 GAS, +0.03%. That fixture is the WORST CASE and was chosen for it: 50 distinct owners,
    ;; each its own beneficiary, so the dedupe does every comparison and merges nothing.
    ;;
    ;; It is quadratic, so scale it rather than trusting the headline: ~1.1 gas per comparison, so
    ;; a 300-leg all-distinct batch pays ~100,000 gas, about 5% of the 2M ceiling. Acceptable, and
    ;; the UI prices batches by simulating them, so its plan absorbs this without retuning.
    ;;
    ;; DELIBERATELY NOT OPTIMISED by assuming the rows arrive owner-adjacent. They do on the
    ;; chain-scan path; the stateless batch path takes its arrays from the UI, which is free to
    ;; interleave them. Correctness that depends on a caller's ordering is the same class of
    ;; implicit assumption that produced this defect.
    ;; ─────────────────────────────────────────────────────────────────────────────────────────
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
        ;;EMPTY-INPUT GUARD. `(enumerate 0 (- (length xs) 1))` on an EMPTY list is `(enumerate 0 -1)`,
        ;;which Pact evaluates to the DESCENDING PAIR `[0, -1]` -- not the empty list -- so the body
        ;;would index `(at 0 [])` and die on a native "Array index out of bounds". Same guard, same
        ;;reason, as UC_VacateMergeIntNonceRowsForBeneficiary below.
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
        ;;EMPTY-INPUT GUARD (2026-09-13). `(enumerate 0 (- (length xs) 1))` on an EMPTY list is
        ;;`(enumerate 0 -1)`, which Pact evaluates to the DESCENDING PAIR `[0, -1]` -- NOT the empty
        ;;list -- so the body then indexes `(at 0 [])` and dies on a native "Array index out of
        ;;bounds". The index is genuinely needed here (it zips parallel arrays), so the repair is a
        ;;guard rather than a `map` over one list.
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
        ;;EMPTY-INPUT GUARD (2026-09-13). `(enumerate 0 (- (length xs) 1))` on an EMPTY list is
        ;;`(enumerate 0 -1)`, which Pact evaluates to the DESCENDING PAIR `[0, -1]` -- NOT the empty
        ;;list -- so the body then indexes `(at 0 [])` and dies on a native "Array index out of
        ;;bounds". The index is genuinely needed here (it zips parallel arrays), so the repair is a
        ;;guard rather than a `map` over one list.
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
        (legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        @doc "Preserve first-seen order; dedupe beneficiaries for score/RPS phases."
        (fold
            (lambda (acc:[string] leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg})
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
        (beneficiary-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        @doc "Sum leg balances for one beneficiary (rollup/score amount for deduped unwind)."
        (fold
            (+)
            0.0
            (map
                (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg})
                    (if (= beneficiary-id (at "beneficiary-id" leg))
                        (at "balance" leg)
                        0.0
                    )
                )
                legs
            )
        )
    )
    (defun UC_TfLegsFromParallelArrays:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]
        (owner-ids:[string] beneficiary-ids:[string] amounts:[decimal])
        @doc "Build leg objects from parallel Legs batch arrays. Empty in, empty out."
        ;;SHADOWED-GUARD FIX (2026-09-13). `VCT|C>TRUE-FUNGIBLE-VACATE-BATCH` binds
        ;;`gas-ok := (URC_TfOwnerArraysGasOk …)`, which DOES test `(> l 0)` -- and then binds `legs`
        ;;to THIS function in the same `let`. Pact evaluates let bindings eagerly, so on an empty
        ;;batch this faulted BEFORE the enforce could read `gas-ok`, and the caller saw a native
        ;;"Array index out of bounds" instead of "Invalid TF vacate cap input". Verified live: the
        ;;guard computed `false` correctly while this function faulted first.
        ;;Making it total restores the guard's voice -- `legs` becomes `[]`, `gas-ok` stays false,
        ;;and the enforce fires with its own message. Pinned by REPL/modules/AQP.repl <<AQP-F6>>.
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
        (legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        @doc "One DPTF row: parallel receiver/amount inner lists for TFT::C_MultiBulkTransfer, \
            \ ONE ROW PER OWNER -- an owner who staked to several beneficiaries receives the SUM \
            \ of his legs, in a single entry."
        ;; MERGED BY OWNER SINCE 2026-11-06. This used to emit one entry per LEG, and a leg is
        ;; keyed on (owner, beneficiary) -- so an owner with two beneficiaries appeared twice in
        ;; `receiver-array`, which is the receiver list `DPTF|C>X-BULK-TRANSFER` runs
        ;; `UEV_IzUnique` over. Same defect as the collectable and OF lanes, reached by a third
        ;; route; see UC_VacateMergeIntRowsByDestination for the full account.
        ;;
        ;; SUMMED, NOT CONCATENATED, because a TF leg carries a scalar `balance` where a nonce leg
        ;; carries a list. The unwind is untouched and still walks the per-leg list: it has to,
        ;; because the score and rollup phases are per BENEFICIARY and that column does not
        ;; survive this projection.
        (let
            (
                (owners:[string]
                    (UC_VacateBulkDestinations
                        (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg}) (at "owner-id" leg)) legs)))
            )
            {
                "receiver-array" : [owners]
                ,"transfer-amount-array"
                    : [
                        (map
                            (lambda (o:string)
                                (fold (+) 0.0
                                    (map
                                        (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg})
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
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;; [URCi]   vacate / drain / full-vacate flow ifp readers — relocated from AQP-INFO (byte-identical
    ;;   ifp sums). Fed the SAME dirty-read legs/lanes the exec receives. Tier gates + the two score-delta
    ;;   sums are reached cross-module on AQP-FVT (AQP-FVT.URC_Tier* / AQP-FVT.URC_StakeScoreDeltaSum*),
    ;;   the single source they share with the stake readers. INFO repoints here; execs are unchanged.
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
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        @doc "Variant-A shared cost estimator for CCp_BatchVacateTrueFungible. Mirrors \
            \ XI_VacateTrueFungibleFromLegs byte-for-byte: per-leg tracker-zero (medium) + per-unique- \
            \ beneficiary unwind (rollup biggest + free RPS-prezero + anchor-refresh [ANK per-live + XB \
            \ biggest] + score-delta + book + checkpoint) + the one bulk DPTF multi-transfer."
        (let ((ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS) (ref-TFT:module{TrueFungibleTransferV4} TFT))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (unique-benefs:[string] (UC_VacateUniqueBeneficiariesFromLegs legs))
                        (n-live:integer (length (ref-ANK::UR_ANK|AnchorsForAsset dptf-id)))
                        (bulk-arr:object (UC_VacateTfLegsToTftBulkArrays legs))
                        (score-delta:decimal (ref-RPS::URC_StakeScoreDeltaSum pool-id))
                    )
                    (fold (+) 0.0
                        [ (* (ref-RPSC::URC_TierMedium) (dec (length legs)))                                 ;; per-leg tracker-zero
                          (fold (+) 0.0
                              (map
                                  (lambda (benef:string)
                                      (fold (+) 0.0
                                          [ (ref-RPSC::URC_TierBiggest)                                      ;; rollup
                                            (ref-RPSC::URC_TierFixed (ref-ANK::URC_TrueFungibleStakeAnchorRefreshIgnis n-live)) ;; anchor refresh
                                            (ref-RPSC::URC_TierBiggest)                                      ;; XB sync-count flat
                                            (ref-RPSC::URC_TierFixed score-delta)                            ;; apply stake delta
                                            (ref-RPSC::URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis
                                                (at "distinct-fvts" (ref-RPS::URHC_BuildStakeSettleBundle pool-id benef)))) ;; book
                                            (ref-RPSC::URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis))  ;; checkpoint
                                          ]))
                                  unique-benefs))
                          (ref-RPSC::URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               ;; bulk DPTF multi-transfer
                              (ref-TFT::URCi_MultiBulkTransferCumulator [dptf-id] AQP|SC_NAME
                                  (at "receiver-array" bulk-arr) (at "transfer-amount-array" bulk-arr))))
                        ])
                )
            
            )
        ))
    (defun URCi_BatchVacateOrtoFungible:decimal
        (pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        @doc "Variant-A shared cost estimator for CCp_BatchVacateOrtoFungible. Mirrors \
            \ XI_VacateOrtoFungibleBatch: the one bulk DPOF whole-nonce transfer (URCi_MoveCumulator over \
            \ all nonces) + per-owner-row tracker (medium × total-nonce-count) + per-unique-beneficiary \
            \ score unwind = free RPS-prezero + ApplyOFDelta (class-matched {0,2}) + book + checkpoint. \
            \ NO rollup, NO anchor (OF phase-3 N/A)."
        (let ((ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (nonces-array:[[integer]] (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" l)) legs))
                        (unique-benefs:[string]
                            (UC_VacateUniqueBeneficiaries
                                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)))
                        (all-nonces:[integer] (fold (+) [] nonces-array))
                        (score-delta:decimal (ref-RPSC::URC_StakeScoreDeltaSumForClasses pool-id [0 2]))
                    )
                    (fold (+) 0.0
                        [ (ref-RPSC::URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               ;; bulk DPOF transfer
                              (ref-DPOF::URCi_MoveCumulator dpof-id all-nonces false)))
                          (* (ref-RPSC::URC_TierMedium) (dec (length all-nonces)))                            ;; per-row tracker (medium × Σ|nonces|)
                          (fold (+) 0.0
                              (map
                                  (lambda (benef:string)
                                      (fold (+) 0.0
                                          [ (ref-RPSC::URC_TierFixed score-delta)                             ;; apply OF stake delta {0,2}
                                            (ref-RPSC::URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis
                                                (at "distinct-fvts" (ref-RPS::URHC_BuildStakeSettleBundle pool-id benef)))) ;; book
                                            (ref-RPSC::URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis))   ;; checkpoint
                                          ]))
                                  unique-benefs))
                        ])
                )
            
            )
        ))
    (defun URCi_BatchVacateCollectables:decimal
        (pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        @doc "Variant-A shared cost estimator for CCp_BatchVacateCollectables (son=DPSF/DPNF). Mirrors \
            \ XI_VacateCollectableBatch: the one bulk DPDC-T transfer + per-owner-row (tracker medium× \
            \ |nonces| + rollup medium×|nonces|) + per-unique-beneficiary score unwind = free RPS-prezero \
            \ + FLAT anchor refresh (medium+biggest) + ApplyCollectableDelta (SF [3] / NF [4]) + book + \
            \ checkpoint. Collectable units are whole (amounts floored, matching exec)."
        (let ((ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-DPDC-T:module{DpdcTransferV3} DPDC-T) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (nonces-array:[[integer]] (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" l)) legs))
                        (amounts-array:[[integer]]
                            (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg})
                                    (map (lambda (q:decimal) (floor q)) (at "amounts" l))) legs))
                        (unique-benefs:[string]
                            (UC_VacateUniqueBeneficiaries
                                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)))
                        (score-delta:decimal (ref-RPSC::URC_StakeScoreDeltaSumForClasses pool-id (if son [3] [4])))
                        (anchor-flat:decimal (+ (ref-RPSC::URC_TierMedium) (ref-RPSC::URC_TierBiggest)))
                    )
                    (fold (+) 0.0
                        [ (ref-RPSC::URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               ;; bulk DPDC-T transfer
                              (ref-DPDC-T::URCi_BulkTransferCumulator collectable-id son AQP|SC_NAME
                                  (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" l)) legs)
                                  nonces-array amounts-array)))
                          (* (* 2.0 (ref-RPSC::URC_TierMedium)) (dec (length (fold (+) [] nonces-array))))    ;; per-row tracker + rollup (each medium×|nonces|)
                          (fold (+) 0.0
                              (map
                                  (lambda (benef:string)
                                      (fold (+) 0.0
                                          [ (ref-RPSC::URC_TierFixed anchor-flat)                             ;; flat anchor refresh
                                            (ref-RPSC::URC_TierFixed score-delta)                             ;; apply collectable delta [son?3:4]
                                            (ref-RPSC::URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis
                                                (at "distinct-fvts" (ref-RPS::URHC_BuildStakeSettleBundle pool-id benef)))) ;; book
                                            (ref-RPSC::URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis))   ;; checkpoint
                                          ]))
                                  unique-benefs))
                        ])
                )
            
            )
        ))
    (defun URCi_BatchDrainTrueFungible:decimal
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        @doc "Variant-A shared cost estimator for CCp_BatchDrainTrueFungible. Mirrors \
            \ XI_DrainTrueFungibleFromLegs (score-FREE): Phase A per-leg = tracker-zero (medium) + rollup \
            \ (biggest). Phase B settle-triple (book + checkpoint + anchor-refresh [ANK per-live + XB \
            \ biggest]) fires ONLY for beneficiaries whose UserUnn hits 0 this round — simulate the drain \
            \ read-only as pre-unn minus this batch's leg-count for that beneficiary == 0. Then the one \
            \ bulk DPTF multi-transfer. NO score-delta (drain leaves the score live for finalize)."
        (let ((ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK) (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS) (ref-TFT:module{TrueFungibleTransferV4} TFT))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (unique-benefs:[string] (UC_VacateUniqueBeneficiariesFromLegs legs))
                        (n-live:integer (length (ref-ANK::UR_ANK|AnchorsForAsset dptf-id)))
                        (bulk-arr:object (UC_VacateTfLegsToTftBulkArrays legs))
                        (anchor-ifp:decimal (+ (ref-RPSC::URC_TierFixed (ref-ANK::URC_TrueFungibleStakeAnchorRefreshIgnis n-live)) (ref-RPSC::URC_TierBiggest)))
                        (checkpoint:decimal (ref-RPSC::URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis)))
                    )
                    (fold (+) 0.0
                        [ (* (dec (length legs)) (+ (ref-RPSC::URC_TierMedium) (ref-RPSC::URC_TierBiggest)))    ;; Phase A per-leg tracker-zero + rollup
                          (fold (+) 0.0
                              (map
                                  (lambda (benef:string)
                                      (if (= (- (ref-AQP::UR_AQP|UserUnn pool-id benef)
                                                (length (filter (lambda (l:object{AcquisitionSchemasV11.VCT|VacateTfLeg}) (= (at "beneficiary-id" l) benef)) legs)))
                                             0)
                                          (+ (ref-RPSC::URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis
                                                (at "distinct-fvts" (ref-RPS::URHC_BuildStakeSettleBundle pool-id benef))))
                                             (+ checkpoint anchor-ifp))
                                          0.0))
                                  unique-benefs))
                          (ref-RPSC::URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               ;; bulk DPTF multi-transfer
                              (ref-TFT::URCi_MultiBulkTransferCumulator [dptf-id] AQP|SC_NAME
                                  (at "receiver-array" bulk-arr) (at "transfer-amount-array" bulk-arr))))
                        ])
                )
            
            )
        ))
    (defun URCi_BatchDrainOrtoFungible:decimal
        (pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        @doc "Variant-A shared cost estimator for CCp_BatchDrainOrtoFungible. Mirrors \
            \ XI_DrainOrtoFungibleBatch (score-free): bulk DPOF transfer + per-owner-row tracker (medium × \
            \ total-nonces) + settle-on-last-drain (book + checkpoint, NO anchor for OF) only for \
            \ beneficiaries whose UserUnn hits 0 — OF decrements unn PER WHOLE NONCE, so simulate pre-unn \
            \ minus this benef's total nonce-count == 0. NO rollup, NO anchor, NO score-delta."
        (let ((ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL) (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (unique-benefs:[string]
                            (UC_VacateUniqueBeneficiaries
                                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)))
                        (all-nonces:[integer] (fold (+) [] (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" l)) legs)))
                        (checkpoint:decimal (ref-RPSC::URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis)))
                    )
                    (fold (+) 0.0
                        [ (ref-RPSC::URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               ;; bulk DPOF transfer
                              (ref-DPOF::URCi_MoveCumulator dpof-id all-nonces false)))
                          (* (ref-RPSC::URC_TierMedium) (dec (length all-nonces)))                            ;; per-row tracker (medium × total-nonces)
                          (fold (+) 0.0
                              (map
                                  (lambda (benef:string)
                                      (if (= (- (ref-AQP::UR_AQP|UserUnn pool-id benef)
                                                (fold (+) 0 (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (length (at "nonces" l)))
                                                                 (filter (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (= (at "beneficiary-id" l) benef)) legs))))
                                             0)
                                          (+ (ref-RPSC::URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis
                                                (at "distinct-fvts" (ref-RPS::URHC_BuildStakeSettleBundle pool-id benef))))
                                             checkpoint)
                                          0.0))
                                  unique-benefs))
                        ])
                )
            
            )
        ))
    (defun URCi_BatchDrainCollectable:decimal
        (pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        @doc "Variant-A shared cost estimator for CCp_BatchDrainCollectable. Mirrors \
            \ XI_DrainCollectableBatch (score-free): bulk DPDC-T transfer + per-owner-row Phase A = tracker \
            \ (medium×|nonces|) + rollup (medium×|nonces|) + FLAT anchor-refresh (medium+biggest, per LEG \
            \ here — delta-based) + settle-on-last-drain (book + checkpoint, anchor already done in Phase A) \
            \ only for beneficiaries whose UserUnn hits 0 (per-whole-nonce decrement). NO score-delta."
        (let ((ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL) (ref-DPDC-T:module{DpdcTransferV3} DPDC-T) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (nonces-array:[[integer]] (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" l)) legs))
                        (amounts-array:[[integer]]
                            (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg})
                                    (map (lambda (q:decimal) (floor q)) (at "amounts" l))) legs))
                        (unique-benefs:[string]
                            (UC_VacateUniqueBeneficiaries
                                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)))
                        (checkpoint:decimal (ref-RPSC::URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis)))
                    )
                    (fold (+) 0.0
                        [ (ref-RPSC::URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               ;; bulk DPDC-T transfer
                              (ref-DPDC-T::URCi_BulkTransferCumulator collectable-id son AQP|SC_NAME
                                  (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" l)) legs)
                                  nonces-array amounts-array)))
                          (* (* 2.0 (ref-RPSC::URC_TierMedium)) (dec (length (fold (+) [] nonces-array))))    ;; per-leg tracker + rollup
                          (* (+ (ref-RPSC::URC_TierMedium) (ref-RPSC::URC_TierBiggest)) (dec (length legs)))    ;; per-leg flat anchor refresh
                          (fold (+) 0.0
                              (map
                                  (lambda (benef:string)
                                      (if (= (- (ref-AQP::UR_AQP|UserUnn pool-id benef)
                                                (fold (+) 0 (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (length (at "nonces" l)))
                                                                 (filter (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (= (at "beneficiary-id" l) benef)) legs))))
                                             0)
                                          (+ (ref-RPSC::URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis
                                                (at "distinct-fvts" (ref-RPS::URHC_BuildStakeSettleBundle pool-id benef))))
                                             checkpoint)
                                          0.0))
                                  unique-benefs))
                        ])
                )
            
            )
        ))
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
            (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateTfLane})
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
         tf-lanes:[object{AcquisitionSchemasV11.VCT|VacateTfLane}]
         of-lanes:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}]
         coll-lanes:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}]
         coll-son:bool)
        @doc "Variant-A shared cost estimator for CC_FullVacate, fed the same dirty-read lane plan the \
            \ exec's PHASE-1 scan produces. CC_FullVacate = Σ over lanes of the per-asset vacate recipe. \
            \ The auto MaybeFinalizeVacate write's cumulator is discarded by the exec, so it is NOT part \
            \ of this total. Reuses the three per-batch vacate readers."
        (fold (+) 0.0
            [ (fold (+) 0.0
                  (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateTfLane})
                          (URCi_BatchVacateTrueFungible pool-id (at "asset-id" l) (at "legs" l))) tf-lanes))
              (fold (+) 0.0
                  (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLane})
                          (URCi_BatchVacateOrtoFungible pool-id (at "asset-id" l) (at "legs" l))) of-lanes))
              (fold (+) 0.0
                  (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLane})
                          (URCi_BatchVacateCollectables pool-id (at "asset-id" l) coll-son (at "legs" l))) coll-lanes))
            ])
    )
    ;; [UR]  read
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
    ;; ═══════════════════════════════════════════════════════════════════════════
    ;; VACATE — PHASE 1: SCAN. One URH_ per asset family builds the pool's legs, grouped by asset-lane
    ;; ({asset-id, legs}). ALL on-chain scanning lives here; the XI_*PoolLegs consumers do the writes with
    ;; ZERO reads. This clean scan/consume split is what the parallel batch functions reuse (UI dirty-reads
    ;; these same scanners off-chain to build slices, then feeds one XI_*FromLegs consumer per tx).
    ;; ═══════════════════════════════════════════════════════════════════════════
    ;; PHASE-1 lane-id DERIVATION (URC_): each returns the pool's vacate-lane ids DERIVED from the single pool
    ;; asset-id (a table field) — no table scans. Variant tokens (F| frozen / B| blessed / Z| sleeping /
    ;; H| hibernating) are added ONLY when they exist (their DPTF link is non-BAR); a variant that exists but
    ;; was never staked into this pool is still safe — its lane's legs read empty and the consumer no-ops it.
    (defun URC_VacatePoolTfIds:[string] (pool-id:string)
        @doc "The pool's DPTF vacate-lane ids: the native asset-id (always) + its F| frozen and B| blessed \
            \ counterparts WHEN they exist (DPTF::UR_Frozen / UR_Blessing → BAR if never created → dropped). \
            \ Same existence-filter idea as the OF variant. \
            \ CORRECTED 2026-12-05: Blessed was admitted into URC_StakeTrueFungibleDptfMatchesPool on 2026-11-18 \
            \ (AQP.pact) — staking a B| position has been chain-legal since then — but this scan was last \
            \ touched 2026-08-17, three months earlier, and never gained a matching branch. A pool holding a \
            \ Blessed stake that was force-vacated via CC_FullVacate/XB_VacateTrueFungible would have had that \
            \ leg silently skipped by PHASE-1's auto-discovery, left unwound. Fixed here."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (asset-id:string (ref-AQP::UR_AQP|PoolAssetId pool-id))
            )
            (+
                [asset-id]
                (filter
                    (lambda (fid:string) (!= fid BAR))
                    [(ref-DPTF::UR_Frozen asset-id) (ref-DPTF::UR_Blessing asset-id)]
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        ;;EMPTY-INPUT GUARD (2026-09-13). Same descending-pair trap as its three siblings above:
        ;;`(enumerate 0 -1)` is `[0, -1]`, not the empty list, so an empty owner batch faulted on
        ;;`(at 0 [])` instead of returning no rows. The index zips three parallel arrays here, so a
        ;;guard is the repair rather than mapping over one of them.
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (ref-AQP::UR_AQP|PoolVacateSession pool-id)
        )
    )
    (defun URC_VacateOrtoLegBeneficiaryOk:bool
        (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonces:[integer])
        @doc "Vacate: each DPOF nonce tracker row beneficiary-id must equal the supplied beneficiary-id. \
            \ TAUTOLOGY -- the ortofungible twin of URC_VacateCollectableLegBeneficiaryOk; see its note."
        ;;TAUTOLOGY, for exactly the reason given on `URC_VacateCollectableLegBeneficiaryOk` below:
        ;;<beneficiary-id> is a COMPONENT OF THE LOOKUP KEY passed to
        ;;`UR_AQP|DPOFTrackerBeneficiaryId`, so the value compared against it is always itself -- the
        ;;stored column on a live row, the echoed key on an absent one (`with-default-read` whose
        ;;default object is built from the key). `(= row-ben beneficiary-id)` cannot be false.
        ;;
        ;;The binding it describes is enforced one conjunct over, by
        ;;`URC_VacateOrtoNoncesSufficient` / `URC_VacateOrtoRollupSufficient`: a wrong beneficiary
        ;;addresses a different, absent tracker row whose balance is zero, so the amount check rejects
        ;;it. Pinned in REPL/modules/AQP.repl <<AQP-F15>>.
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        ;;TAUTOLOGY, NOT A LIVE CHECK (established by execution 2026-09-13). <beneficiary-id> is a
        ;;COMPONENT OF THE LOOKUP KEY: `UR_AQP|DPSFTrackerBeneficiaryId pool collectable owner
        ;;BENEFICIARY nonce`. So the value compared against it can only ever be itself --
        ;;  * row present -> the stored column IS the key component it was looked up by;
        ;;  * row ABSENT  -> the reader is a `with-default-read` whose default object is built FROM
        ;;                   the key, so it echoes <beneficiary-id> straight back.
        ;;Either way `(= row-ben beneficiary-id)` holds, and this function cannot return false.
        ;;Confirmed live: passing a beneficiary the row was never written under still returns true.
        ;;
        ;;THE BINDING IT DESCRIBES IS STILL ENFORCED, just not here. A leg naming the wrong
        ;;beneficiary addresses a DIFFERENT (and absent) tracker row, whose balance defaults to zero
        ;;-- so `URC_VacateCollectableNoncesSufficient` and `URC_VacateCollectableRollupSufficient`
        ;;reject it on amount. Those two are the real protection and are pinned alongside this one in
        ;;REPL/modules/AQP.repl <<AQP-F15>>.
        ;;
        ;;Left in place rather than deleted: it is a harmless conjunct in a `fold (and)` and it
        ;;documents the intended invariant. It is recorded here so no future reader mistakes it for
        ;;the thing standing between a caller and someone else's rollup.
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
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
                        (lambda (ok:bool leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg})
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                ;;
                (nns:integer (ref-AQP::UR_AQP|PoolNns pool-id))
            )
            (if (!= nns -1)
                ;; nonce-based pool: occupancy oracle (ghost-safe)
                (= nns 0)
                ;; amount-based pool: nzs across the ≤7 employed scores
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
    ;; [URH] heavy-read
    (defun URHC_VacateTfOwnerRows:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]
        (pool-id:string dptf-id:string)
        @doc "TF vacate owner rows from URH_VacateTfInventory."
        (at "legs" (URH_VacateTfInventory pool-id dptf-id))
    )
    (defun URHC_VacateNonceOwnerRowsRaw:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (operator:string (ref-AQP::UR_AQP|PoolDelegationOperator pool-id))
                (rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
                    (if (= vacate-kind VACATE-KIND-OF)
                        (at "legs" (URH_VacateOfInventory pool-id asset-id))
                        (at "legs" (URH_VacateCollectableInventory pool-id asset-id son))))
            )
            (filter (lambda (r:object{AcquisitionSchemasV11.VCT|VacateNonceLeg})
                        (!= (at "owner-id" r) operator))
                    rows)
        )
    )
    (defun URHC_VacateNonceOwnerRows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
        (pool-id:string asset-id:string vacate-kind:integer)
        @doc "Nonce vacate owner rows gas-expanded for slice/full vacate chunk limits."
        (UC_ExpandNonceOwnerRowsForGasMax
            (URHC_VacateNonceOwnerRowsRaw pool-id asset-id vacate-kind)
            (UC_GasMaxForKind vacate-kind)
        )
    )
    ;; PHASE-1 SCAN (URH_): identical shape — one `let` binding the NAMED id-list (from the URC_ above), then
    ;; `map` the per-kind lane-builder over it. No inline id construction, no scan.
    (defun URH_VacateTrueFungiblePoolLegs:[object{AcquisitionSchemasV11.VCT|VacateTfLane}] (pool-id:string)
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
    (defun URH_VacateOrtoFungiblePoolLegs:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}] (pool-id:string)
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
    (defun URH_VacateCollectablesPoolLegs:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}] (pool-id:string son:bool)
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
                ;;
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
    (defun URH_VacateOfNonceRows:[object{AcquisitionSchemasV11.VCT|VacateNonceRow}] (pool-id:string dpof-id:string)
        @doc "Live per-nonce OF vacate rows for <pool-id>/<dpof-id> from the active DPOF tracker."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
                (lambda (acc:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}] row:object{AcquisitionSchemasV11.VCT|VacateNonceRow})
                    (UC_MergeVacateNonceRowIntoLegs acc (at "owner-id" row) (at "beneficiary-id" row) (at "nonce" row) (at "balance" row))
                )
                []
                (URH_VacateOfNonceRows pool-id dpof-id)
            )
        )
    )
    (defun URH_VacateCollectableNonceRows:[object{AcquisitionSchemasV11.VCT|VacateNonceRow}]
        (pool-id:string collectable-id:string son:bool)
        @doc "Live per-nonce collectable vacate rows for <pool-id>/<collectable-id> (<son> selects the DPSF vs \
            \ DPNF active tracker)."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
                (lambda (acc:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}] row:object{AcquisitionSchemasV11.VCT|VacateNonceRow})
                    (UC_MergeVacateCollectableRowIntoLegs acc (at "owner-id" row) (at "beneficiary-id" row) (at "nonce" row) (at "balance" row))
                )
                []
                (URH_VacateCollectableNonceRows pool-id collectable-id son)
            )
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    ;; MEASURED (REPL/Kursan/AQP-scale-vacate.repl, TF drain, 50 distinct-beneficiary legs — the SPREAD case):
    ;; gas(n) = 24,620 + 54,290*n → ~36 legs fit 2M. Per-distinct-ben leg = 54,290 < the model's 79,000
    ;; (PER-BEN 75k + PER-POS 4k), so the 2-D model OVER-estimates → a safe, conservative backstop (it rejects
    ;; at ~25 spread vs the true ~36; PER-BEN 75k also covers the ~85k trait-rich settle a bare TF leg doesn't hit).
    ;; [CAP] pool-owner enforce predicate. MUST be a defun (not a defcap): every VCT|C>* vacate/abort
    ;; cap calls it BARE — `(CAP_VctVacatePoolOwner pool-id)` — as an inline enforce. A defcap bare-called
    ;; that way does NOT run its body, which silently no-opped the owner gate on the WHOLE vacate surface
    ;; (CC_FullVacate / XB_Vacate* / Cp_BatchVacate* / C_AbortVacate) — any non-owner could vacate or abort.
    ;; A defun runs the enforce, exactly like AQP-POOL::CAP_PoolOwner. Only the pool owner may vacate/abort.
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-AQP::URC_AqpOwnerKonto pool-id))
        )
    )
    ;; [UEV] enforce
    (defun UEV_TrueFungibleStakeNotReserved (dptf-id:string)
        @doc "Enforce <dptf-id> is not a reserved (R|) token — reserved DPTFs cannot be vacated."
        (enforce (not (= (take 2 dptf-id) "R|")) "Reserved DPTF (R|) cannot be vacated")
    )
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;; [XI]
    ;; Depth: C_* → XI_* (depth 0) → XI_1|* (depth 1) → XI_2|* (depth 2) → XI_3|* (depth 3).
    ;; Begin/finalize: XI_EnsureVacateBegun / XI_MaybeFinalizeVacate / XI_ClearVacateInProgress.
    ;; AQP pool writes: ref-AQP::XB_* / XE_SetVacateJobState directly (SECURE from master cap).
    ;; Table persistence: W_ layer only. XI_* call W_ directly with ;; SECURE: comments; no raw insert/update/write on VCT|T|*.
    ;; SECURE composed by master VCT|C>* cap or P|VCT|RECIPE (atomic vacate batch). No UEV_* in XI bodies.
    ;;
    ;;Protection: Class 1 — Innate protection offered by XE_SetFvtVacateFrozen
    (defun XI_SetPoolFvtsVacateFrozen:string (pool-id:string frozen:bool)
        @doc "Freeze (frozen=true at begin) / unfreeze (false at finalize) collect + inject on every FVT the \
            \ vacating pool's employed scores link to: walk URC_PoolActiveScoreIds → UR_SCR|ScoreFvtLink (BAR \
            \ dropped) → distinct FVTs → FVT::XE_SetFvtVacateFrozen. Bounded (≤7 scores). The FVTs are the pool's \
            \ own, so this never freezes another pool. Stake/unstake are frozen pool-side (PoolVacateInProgress)."
        ;; SECURE: granted by master vacate caps.
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT)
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
    ;;Protection: Class 1 — Innate protection offered by XE_SetVacateJobState,
    ;;Protection:          XB_SetPoolStakeEnabled
    (defun XI_EnsureVacateBegun:string (pool-id:string)
        @doc "If vacate not in progress: set vacate-in-progress, disable pool stake (stake+unstake are then blocked \
            \ pool-side), AND freeze collect + inject on the pool's employed-score FVTs (XI_SetPoolFvtsVacateFrozen)."
        ;; SECURE: granted by master vacate caps.
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
    ;;Protection: Class 1 — Innate protection offered by XE_SetVacateJobState
    (defun XI_ClearVacateInProgress:string (pool-id:string)
        @doc "Abort/clear: clear vacate-in-progress AND unfreeze the pool's FVTs (collect+inject). Stake stays \
            \ disabled (ops re-enable via C_EnablePoolStake) — matches C_AbortVacate semantics."
        ;; SECURE: granted by VCT|C>ABORT-VACATE-POOL / finalize path.
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (ref-AQP::XE_SetVacateJobState pool-id false)
            (XI_SetPoolFvtsVacateFrozen pool-id false)
        )
    )
    ;;Protection: Class 1 — Innate protection offered by XE_SetVacateJobState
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
        ;; SECURE: granted by master vacate caps.
        (if (and finalize (URC_PoolFullyVacated pool-id))
            (let
                (
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                )
                (ref-AQP::XE_SetVacateJobState pool-id false)
                (XI_SetPoolFvtsVacateFrozen pool-id false)
                "finalized"
            )
            (if finalize "finalize-deferred-inventory-remains" "continued")
        )
    )
    ;; Legs orchestration: XI_EnsureVacateBegun / XI_MaybeFinalizeVacate / XI_ClearVacateInProgress.
    ;;Protection: Class 1 — Innate protection offered by XE_BankScorePendingRewards
    (defun XI_3|RpsVacatePreZero:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string settle-bundle:object)
        @doc "TF vacate RPS prelude: bank pending at OLD deb per score plan. Skips ghost-TVL sync and row ensure."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    ;;
                    (settle-plans:[object] (at "settle-plans" settle-bundle))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (map
                    (lambda (plan:object)
                        (ref-RPS::XE_BankScorePendingRewards beneficiary-id pool-id plan)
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
        
        ))
    ;;Protection: Class 1 — Innate protection offered by XE_BookStakeUnclaimedCounts,
    ;;Protection:          XE_CheckpointStakeRps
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    ;;
                    (settle-bundle:object (ref-RPS::URHC_BuildStakeSettleBundle pool-id beneficiary-id))
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (XI_3|RpsVacatePreZero beneficiary-id pool-id settle-bundle)
                        (ref-RPS::XE_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
                        (ref-RPS::XE_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
                    ]
                    []
                )
            )
        
        ))
    ;;Protection: Class 1 — Innate protection offered by XE_TrueFungibleBeneficiaryRollup,
    ;;Protection:          XE_RefreshTrueFungibleStakeAnchors,
    ;;Protection:          XE_ApplyTrueFungibleStakeDelta, XE_BookStakeUnclaimedCounts,
    ;;Protection:          XE_CheckpointStakeRps
    (defun XI_2|VacateTrueFungibleBeneficiaryUnwind:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @doc "TF vacate per beneficiary: rollup → RPS bank → ANK → SCORE unstake → RPS book+checkpoint."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    ;;
                    (settle-bundle:object
                        (ref-RPS::URHC_BuildStakeSettleBundle pool-id beneficiary-id)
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
                        (ref-RPS::XE_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
                        (ref-RPS::XE_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
                    ]
                    []
                )
            )
        
        ))
    ;;Protection: Class 1 — Innate protection offered by XE_ZeroDptfTrackerSlot
    (defun XI_1|VacateTrueFungibleUnwindFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        @doc "TF vacate phases 2–4: write-only tracker zero per leg; beneficiary unwind deduped by unique beneficiary."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                ;;
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiariesFromLegs legs))
                (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg})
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
    ;;Protection: Class 3 — Custom: P|VCT|RECIPE
    (defun XI_VacateTrueFungibleFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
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
                    ;;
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
    ;;Protection: Class 1 — Innate protection offered by XE_ZeroDptfTrackerSlot,
    ;;Protection:          XE_TrueFungibleBeneficiaryRollup,
    ;;Protection:          XE_RefreshTrueFungibleStakeAnchors
    (defun XI_1|DrainTrueFungibleFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT)
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiariesFromLegs legs))
            )
            ;; Phase A — per-leg tracker-zero (nns--/unn--) + cross-pool rollup decrement (side effects first)
            (let
                (
                    (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                        (map
                            (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg})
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
                ;; Phase B — unn now reflects the drain: settle ONLY beneficiaries fully drained this round
                (let
                    (
                        (settle-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                            (map
                                (lambda (beneficiary-id:string)
                                    (if (= (ref-AQP::UR_AQP|UserUnn pool-id beneficiary-id) 0)
                                        ;; Bank must read PRE-anchor-refresh deb (v1 order: Bank(2) before ANK(3)),
                                        ;; so settle FIRST, then refresh anchors from the decremented rollup.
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
    ;;Protection: Class 3 — Custom: P|VCT|RECIPE
    (defun XI_DrainTrueFungibleFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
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
                    ;;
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
    ;;Protection: Class 3 — Custom: P|VCT|RECIPE
    (defun XI_VacateOrtoFungibleFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        @doc "OF vacate CONSUMER (per DPOF asset) — no scan. Unpack the pre-built nonce legs (owner/beneficiary/ \
            \ nonces + the real per-nonce decimal amounts the PHASE-1 URD scan already read off the tracker) into \
            \ the batch arrays and run bulk custody-return + unwind (XI_VacateOrtoFungibleBatch). Empty legs → \
            \ no-op (the batch core is not empty-safe: empty owner-ids → enumerate 0 -1 → out-of-bounds). \
            \ require P|VCT|RECIPE."
        (require-capability (P|VCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (XI_VacateOrtoFungibleBatch patron pool-id dpof-id
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "amounts" l)) legs)
            )
        )
    )
    ;;Protection: Class 3 — Custom: P|VCT|RECIPE
    (defun XI_VacateCollectablesFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        @doc "DPSF/DPNF vacate CONSUMER (per collection, son=DPSF/DPNF) — no scan. Unpack the pre-built nonce legs \
            \ into the batch arrays (collectable units are whole → floor the decimal amounts) and run bulk \
            \ custody-return + unwind (XI_VacateCollectableBatch). Empty legs → no-op. require P|VCT|RECIPE."
        (require-capability (P|VCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (XI_VacateCollectableBatch pool-id collectable-id son
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (map (lambda (q:decimal) (floor q)) (at "amounts" l))) legs)
            )
        )
    )
    ;; ── PHASE-2 POOL consumers: walk the PHASE-1 lanes → per-asset FromLegs consumer. No reads, no scans. ──
    ;;Protection: Class 3 — Custom: P|VCT|RECIPE
    (defun XI_VacateTrueFungiblePoolLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string lanes:[object{AcquisitionSchemasV11.VCT|VacateTfLane}])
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
                        (lambda (lane:object{AcquisitionSchemasV11.VCT|VacateTfLane})
                            (XI_VacateTrueFungibleFromLegs pool-id (at "asset-id" lane) (at "legs" lane)))
                        lanes)
                    [])
            )
        )
    )
    ;;Protection: Class 3 — Custom: P|VCT|RECIPE
    (defun XI_VacateOrtoFungiblePoolLegs:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string lanes:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}])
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
                        (lambda (lane:object{AcquisitionSchemasV11.VCT|VacateNonceLane})
                            (XI_VacateOrtoFungibleFromLegs patron pool-id (at "asset-id" lane) (at "legs" lane)))
                        lanes)
                    [])
            )
        )
    )
    ;;Protection: Class 3 — Custom: P|VCT|RECIPE
    (defun XI_VacateCollectablesPoolLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string son:bool lanes:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}])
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
                        (lambda (lane:object{AcquisitionSchemasV11.VCT|VacateNonceLane})
                            (XI_VacateCollectablesFromLegs pool-id (at "asset-id" lane) son (at "legs" lane)))
                        lanes)
                    [])
            )
        )
    )
    ;;Protection: Class 1 — Innate protection offered by XE_ApplyOrtoFungibleStakeDelta,
    ;;Protection:          XE_BookStakeUnclaimedCounts, XE_CheckpointStakeRps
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    ;;
                    (settle-bundle:object
                        (ref-RPS::URHC_BuildStakeSettleBundle pool-id beneficiary-id)
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (XI_3|RpsVacatePreZero beneficiary-id pool-id settle-bundle)
                        (ref-SCR::XE_ApplyOrtoFungibleStakeDelta
                            pool-id beneficiary-id dpof-id nonces nonce-amounts false
                            (ref-AQP::URC_PoolActiveScoreIds pool-id)
                        )
                        (ref-RPS::XE_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
                        (ref-RPS::XE_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
                    ]
                    []
                )
            )
        
        ))
    ;;Protection: Class 1 — Innate protection offered by XE_RefreshCollectableStakeAnchors,
    ;;Protection:          XE_ApplyCollectableStakeDelta, XE_BookStakeUnclaimedCounts,
    ;;Protection:          XE_CheckpointStakeRps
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    ;;
                    (settle-bundle:object
                        (ref-RPS::URHC_BuildStakeSettleBundle pool-id beneficiary-id)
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
                        (ref-RPS::XE_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
                        (ref-RPS::XE_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
                    ]
                    []
                )
            )
        
        ))
    ;;Protection: Class 1 — Innate protection offered by XE_OrtoFungiblePoolTracker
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                ;;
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
    ;;Protection: Class 1 — Innate protection offered by XE_CollectablePoolTracker,
    ;;Protection:          XE_CollectableBeneficiaryRollup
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                ;;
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
    ;;Protection: Class 3 — Custom: P|VCT|RECIPE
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
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                ;;
                ;; SAME DEFECT, OF LANE. UC_VacateOrtoDestinations is a per-element substitution,
                ;; not a dedupe -- it answers WHERE each row goes, and two rows can answer the
                ;; same account. DPOF|S>BULK-MOVE enforces UEV_IzUnique on exactly that list.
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
    ;;Protection: Class 3 — Custom: P|VCT|RECIPE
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
                ;;
                ;; THE TRANSFER IS ADDRESSED BY DESTINATION, THE UNWIND BY LEG. Two legs for one
                ;; owner (he staked to two beneficiaries) are ONE receiver, and a receiver list
                ;; with a repeat is refused by DPDC-T|S>BULK-TRANSFER's UEV_IzUnique. See
                ;; UC_VacateMergeIntRowsByDestination for why the legs themselves stay as they are.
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
    ;; ══ Vacate-v2 FAST-DRAIN batch internals (OF + collectable) — score-free mirrors of the vacate batches ══
    ;;Protection: Class 1 — Innate protection offered by XE_OrtoFungiblePoolTracker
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
    ;;Protection: Class 3 — Custom: P|VCT|RECIPE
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
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                ;;
                ;; SAME DEFECT, OF LANE. UC_VacateOrtoDestinations is a per-element substitution,
                ;; not a dedupe -- it answers WHERE each row goes, and two rows can answer the
                ;; same account. DPOF|S>BULK-MOVE enforces UEV_IzUnique on exactly that list.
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
    ;;Protection: Class 1 — Innate protection offered by XE_CollectablePoolTracker,
    ;;Protection:          XE_CollectableBeneficiaryRollup,
    ;;Protection:          XE_RefreshCollectableStakeAnchors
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT)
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
    ;;Protection: Class 3 — Custom: P|VCT|RECIPE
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
                ;;
                ;; THE TRANSFER IS ADDRESSED BY DESTINATION, THE UNWIND BY LEG. Two legs for one
                ;; owner (he staked to two beneficiaries) are ONE receiver, and a receiver list
                ;; with a repeat is refused by DPDC-T|S>BULK-TRANSFER's UEV_IzUnique. See
                ;; UC_VacateMergeIntRowsByDestination for why the legs themselves stay as they are.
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
    ;; [XB]
    ;;
    ;; =============================================================================
    ;; FULL VACATE — one tx: UI-supplied full Legs payload + auto-begin + finalize
    ;; =============================================================================
    ;; ═══════════════════════════════════════════════════════════════════════════
    ;; VACATE REHAUL (phase 4) — agnostic pool-id-only vacate. Legs read ON-CHAIN.
    ;;   CC_FullVacate(pool-id)  — one-tx, dispatches by aqp-class to per-kind XI_Vacate*Pool.
    ;;   XB_Vacate{TF,OF,SF,NF}  — external per-kind wrappers over the same XI cores.
    ;;   (multistep defpact + OF/SF/NF dispatch land in later steps of this phase.)
    ;; ═══════════════════════════════════════════════════════════════════════════
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          VCT|C>VACATE
    (defun XB_VacateTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (executor:string pool-id:string)
        @doc "Vacate rehaul — external per-kind TF vacate for a whole pool (both internal + external, hence XB). \
            \ 2-phase: SCAN every live DPTF lane (URH_VacateTrueFungiblePoolLegs: native + F| frozen + B| blessed) \
            \ → CONSUME (XI_VacateTrueFungiblePoolLegs). The pool's DPOF satellites (Z|/H|) are vacated by \
            \ XB_VacateOrtoFungible; use CC_FullVacate to empty a whole pool of any class in one call."
        (P|UEV_IMC)
        (with-capability (VCT|C>VACATE executor pool-id)
            (XI_VacateTrueFungiblePoolLegs pool-id (URH_VacateTrueFungiblePoolLegs pool-id))
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          VCT|C>VACATE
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
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          VCT|C>VACATE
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
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          VCT|C>VACATE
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
    ;;{5.7}  User [A/C]
    ;; [C]   client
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (c:integer (ref-AQP::UR_AQP|PoolAqpClass pool-id))
                (son:bool (= c 3))
            )
            ;; aqp-class validity is enforced inside VCT|C>VACATE (all validation lives in the cap).
            (with-capability (VCT|C>VACATE executor pool-id)
                ;;SHUT THE POOL FIRST, not last. The legs below settle rewards and refresh anchors for every
                ;;beneficiary, and those read pool state; closing the door before any of it runs means the
                ;;post-condition does not depend on which branch the class takes. Guarded, because
                ;;XB_SetPoolStakeEnabled on an already-disabled pool is a wasted write on the common case of
                ;;vacating a pool that was stopped first.
                (if (ref-AQP::UR_AQP|PoolStakeEnabled pool-id)
                    (ref-AQP::XB_SetPoolStakeEnabled pool-id false)
                    true
                )
                (if (or (= c 0) (= c 1))
                    ;; TF-family: scan+consume the DPTF lanes AND the DPOF satellite lanes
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
    ;; ═══════════════════════════════════════════════════════════════════════════
    ;; PHASE 2 — Cp_BatchVacate<Kind>: one tx of a UI-sliced multi-tx campaign. The UI dirty-reads the
    ;; URH_Vacate*PoolLegs scanners, splits into disjoint gas-bounded slices (across legs; within a leg by nonces
    ;; for nonce kinds), and fires one Cp_BatchVacate<Kind> per slice. Each: validate the slice vs the LIVE tracker
    ;; + owner-gate (VCT|C>LEGS-*-VACATE), EnsureVacateBegun (first tx freezes stake/unstake pool-side + collect/
    ;; inject on the pool's FVTs), consume the slice, then MaybeFinalizeVacate with finalize=true (auto — honoured
    ;; only when URC_PoolFullyVacated, i.e. the genuinely-last batch, which then unfreezes). Serial block execution
    ;; makes this conflict-free; split beneficiaries drain incrementally.
    ;; ═══════════════════════════════════════════════════════════════════════════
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
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                )
                ;; 1] nuke each employed score: bulk-zero aggregates + bump vacate-generation (≤7 point writes)
                (map
                    (lambda (score-id:string) (ref-SCR::XE_NukeScoreForVacate score-id))
                    (ref-AQP::URC_PoolActiveScoreIds pool-id)
                )
                ;; 2] finalize the pool: clear vacate-in-progress and unfreeze the pool's FVTs. STAKE STAYS
                ;;    DISABLED — the owner reopens with C_EnablePoolStake once the score work is done.
                (ref-AQP::XE_SetVacateJobState pool-id false)
                (XI_SetPoolFvtsVacateFrozen pool-id false)
                (URCi_FinalizeVacate)
            )
        )
    )

)

(create-table P|T)
(create-table P|MT)