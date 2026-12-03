;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 6 of 7
;; This is STEP 6 of 7 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-5 must have run first, including the init steps between deploys.
;; 2 source file(s), 55,672 gas measured in the REPL gas model, 208,651 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact
;;
;; TOTAL: 0 interface(s), 2 module(s), 2 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact
;;      module     AQP-EVCT
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact
;;      module     AQP-INFO
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact ============
;; net: v1   ·   dev: v1   ;; NEW MODULE 2026-10-29. Never deployed, so its interface stays V1.
;; Deploy: load THIS file — interface + module ship together.
;; ==============================================================================
;; AQP-EVCT — REWARD EVICTION. The FVT owner collects FOR their stakers.
;;
;; A collect is triggered by the beneficiary: `CC_Collect` opens with
;; `CAP_EnforceAccountOwnership executor`, because only the claimant may trigger
;; its own claim. An EVICTION is the same operation triggered by the FVT OWNER on
;; the beneficiary's behalf — a benevolence, paid for by the owner.
;;
;; IT RUNS THE SAME CODE, NOT A COPY. `AQP-FVT::XE_EvictDrip` and
;; `XE_EvictPay` call `XI_CollectDrip` / `XI_CollectPay` — the phase functions
;; extracted out of `CC_Collect` on the same day — so a beneficiary receives
;; exactly what a self-collect would have paid them. That is a property of the
;; call graph, not of a test.
;;
;; WHAT MADE IT POSSIBLE AT ALL. The triplet reward ladder used to coil as the
;; <collector>, and a coil's first leg transfers OUT of the coiler, so
;; `C_Transfer` enforces its ownership. An eviction has no beneficiary signature,
;; so the ladder was reachable by the beneficiary alone. It now coils as
;; `AQP|SC_NAME` through `ATSU::XB_Coil`, whose ownership the AQP
;; remote-governor guard satisfies. Owner's framing: "we could, with the creation
;; of the reward eviction mechanic and module, to also change how CC_Collect
;; itself handles the triplet rewards ... This way we would have a common core."
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHAT IT DOES *NOT* DO, each a ruling rather than an omission
;; ──────────────────────────────────────────────────────────────────────────────
;;   · NO FREEZE. Owner, 2026-10-29: "evict rewards doesn't need freeze, because
;;     it is simply a collect rewards triggered by the pool owner instead of the
;;     beneficiary. there is no reason to freeze the pool." Contrast AQP-VCT,
;;     which freezes for a whole-pool unwind.
;;   · NO SCORE CHANGE. "Eviction has nothing to do with score, its just sending
;;     the rewards." It DOES refresh a stale deb, because a collect does — that
;;     is PHASE 6 inside the shared core, not a score delta.
;;   · NO FORCED-FIX PENALTY. `XE_EvictPay` ZEROES the count instead of billing
;;     it: with an automaton evicting daily a user might never self-collect, so an
;;     accumulating penalty would grow unpayable and a deterrent would become a
;;     trap. The charge still bites the user who is unstaled by an inject and
;;     then collects for themselves.
;;   · NO ZERO LEGS. "0 reward simply means there is nothing to collect" — the
;;     plan reader emits only positive legs and the entrypoint re-checks, so a
;;     slice that has gone stale REFUSES rather than paying to move nothing.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; THREE SHAPES, AND WHICH ONE THE CLIENT USES — owner, 2026-10-30
;; ──────────────────────────────────────────────────────────────────────────────
;; One leg is (beneficiary × score-entity × reward-lane) with `fvt-id` constant.
;; `URHC_BuildEvictPlans` emits exactly one object per leg, and the three
;; entrypoints differ only in how many of those legs one transaction carries:
;;
;;   CC_FullEvictRewards     ALL legs, ONE transaction. Scans on chain, so it
;;   AA_FullEvictRewards     takes no plan. THE DEFAULT THE UI TRIES FIRST —
;;                           "if it fits it is what would be executed." Bounded
;;                           by the node gas meter, which is why the other two
;;                           exist.
;;
;;   CC_EvictSingleReward    ONE leg, ONE transaction. WHAT THE UI FALLS BACK TO
;;   AA_EvictSingleReward    when Full does not fit, and the owner's preferred
;;                           shape: "you can see instantly if there are 120 tx
;;                           constructed there are 120 legs." The transaction
;;                           count IS the leg count, no packing loop, and no
;;                           single transaction can approach the ceiling — safe
;;                           BY CONSTRUCTION rather than by measurement.
;;
;;   CCp_EvictMultiRewards   N legs per transaction, packed toward the 2,000,000
;;   AAp_EvictMultiRewards   limit. FEWER transactions, at the cost of a
;;                           construct-measure-resize loop. Owner: "I would keep
;;                           that only for demonstration purposes" — reachable by
;;                           a UI toggle, not the default.
;;
;; So the client's decision tree is: try Full; if the gas model refuses it, fan
;; out Single, one per plan entry; and offer Multi behind a switch for anyone who
;; wants the smaller transaction count.
;;
;; WHAT IS ORDER-DEPENDENT IN A FAN-OUT, and it is only one thing: THE DUST. The
;; last claimant on a lane sweeps the remainder, so whichever transaction lands
;; last on a lane receives it. The lane still ends at zero and the total is
;; unaffected — and this IS the ruling (2026-10-29): dust to the royalty sink if
;; the pair has one, "if not, to the last beneficiary".
;;
;; A REFUSED LEG IS NOT A LOST LEG either. Every entrypoint re-checks the
;; claimable, so a leg collected between the read and the send refuses and moves
;; nothing; a re-read returns only what is left. Firing N at once must expect
;; some to bounce.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHY THE MULTI SLICE IS PARALLEL ARRAYS RATHER THAN OBJECTS
;; ──────────────────────────────────────────────────────────────────────────────
;; A slice is four parallel arrays. They are PRIMITIVE arrays deliberately: an
;; `object{Schema}` argument would have to live in `AcquisitionSchemasV8`, whose
;; bump cascades through nine modules. Parallel arrays need no shared schema, and
;; the objects are built inside this module where the schema is local. It is also
;; the shape `AQP-VCT::CCp_BatchVacateTrueFungible` already uses.
;;
;; The UI dirty-reads `URHC_BuildEvictPlans` (or `URHC_BuildEvictSlicePlan` for
;; ready-made arrays), splits into gas-bounded slices, and fires them in PARALLEL
;; — legs are order-independent, and block execution is serial, which is the same
;; reasoning AQP-VCT records for its batches. Being a LIVE read, a re-read after a
;; partial run returns only what is left.
;; ==============================================================================

;; AcquisitionRewardEvictionV3: already deployed and unchanged -- see LIVE_INTERFACES


(module AQP-EVCT GOV
    @doc "Reward eviction for an AQP FVT: the owner collects on behalf of every staker carrying a \
        \ positive claimable. Owns no table, holds no custody and performs no write of its own -- \
        \ every leg is a forward call into AQP-FVT's eviction surface, which runs the SAME phase \
        \ functions a self-collect runs. See the file header for the rulings it implements."

    ;;{0}  IMPLEMENTERS
    (implements OuronetPolicyV2)
    (implements AcquisitionRewardEvictionV3)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    (defconst GOV|MD_EVCT (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV () (compose-capability (GOV|EVCT_ADMIN)))
    (defcap GOV|EVCT_ADMIN () (enforce-guard GOV|MD_EVCT))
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
    (defconst P|I (P|Info))
    ;;{P2}  schemas
    ;;{P3}  tables
    (deftable P|T:{OuronetPolicyV2.P|S})                          ;;Key = <Policy-Name>
    (deftable P|MT:{OuronetPolicyV2.P|MS})                        ;;Key = module P|I singleton
    ;;{P4}  capabilities
    (defcap P|EVCT|CALLER ()
        true
    )
    ;;NO REMOTE-GOV CAPABILITY HERE, deliberately. AQP-VCT needs one because it sends assets
    ;;OUT of AQP|SC_NAME itself. This module never touches custody: every payout leg runs inside
    ;;AQP-FVT::XE_EvictPay, under AQP-FVT's own P|FVT|REMOTE-GOV grant. So there is nothing to
    ;;register on AQP-POOL's policy table and NO governor rotation on AQP|SC_NAME is required --
    ;;which is the single most expensive step a new AQP module can otherwise incur, since that
    ;;rotation REPLACES the guard set and a botched one would strip collect and vacate of their
    ;;vault authority too.
    (defcap P|EVCT|RECIPE ()
        @doc "Eviction recipe: the forward calls into AQP-FVT's eviction surface (P|EVCT|CALLER) and \
            \ this module's own SECURE. No custody leg, so no remote governor -- see above."
        (compose-capability (P|EVCT|CALLER))
        (compose-capability (SECURE))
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
        (with-capability (GOV|EVCT_ADMIN)
            (write P|T policy-name {"policy" : policy-guard})
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|EVCT_ADMIN)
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
        (with-capability (GOV|EVCT_ADMIN)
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
        (with-capability (GOV|EVCT_ADMIN)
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
        @doc "Post-deploy: EVCT SECURE on AQP-FVT's IMP, so the XE_EvictDrip / XE_EvictPay forward \
            \ calls pass P|UEV_IMC. \
            \ \
            \ THAT IS THE WHOLE REGISTRATION, and the shortness is the point. This module reads RPS \
            \ through unprotected readers (no IMP needed), never touches TFT/DPOF/DPDC-T, and never \
            \ sends from AQP|SC_NAME -- so unlike AQP-VCT it needs no entry on AQP-POOL's policy \
            \ table and no governor rotation. IGNIS is collected by the Talos wrapper, as AQP-VCT's \
            \ is, so no IGNIS IMP either."
        (let
            (
                (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                ;;
                (dg:guard (create-capability-guard (SECURE)))
            )
            (ref-P|FVT::P|A_AddIMP dg)
        )
    )

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    (defcap SECURE ()
        true
    )
    ;;{C3}  Ownership
    (defcap EVCT|C>EVICT-MULTI
        (evictor:string fvt-id:string beneficiaries:[string] score-entity-types:[integer]
         score-entity-id-lst:[string] reward-dptf-ids:[string])
        @doc "One eviction SLICE. Validates the slice shape and the FVT owner, then composes the \
            \ recipe. \
            \ \
            \ IT DOES NOT VALIDATE THE CLAIMABLES, and that is not an oversight -- the entrypoint \
            \ does, because the figure it must check is a PROJECTION including stream time vested to \
            \ now (RPS::URC_LiveClaimable), and a capability body is the wrong place for a per-leg \
            \ fold over a list whose length the UI chose. The refusal belongs where the slice is, \
            \ and a CC_ may enforce."
        @event
        (CAP_EvctFvtOwner fvt-id)
        (UEV_EvictSliceShape beneficiaries score-entity-types score-entity-id-lst reward-dptf-ids)
        (compose-capability (P|EVCT|RECIPE))
    )
    (defcap EVCT|C>EVICT-SINGLE (evictor:string fvt-id:string)
        @doc "ONE LEG, ONE TRANSACTION -- the default path for an FVT too large to evict whole. \
            \ Owner-gated identically to its siblings; no slice shape to validate, because there is \
            \ no array to be ragged. \
            \ \
            \ WHY A SEPARATE CAPABILITY RATHER THAN EVICT-MULTI WITH ONE ELEMENT. The @event is the \
            \ reason: a campaign of 120 single-leg transactions emits 120 EVICT-SINGLE events, and an \
            \ auditor reading the chain can count legs without reconstructing array lengths out of a \
            \ MULTI event. The owner's point about legibility holds on chain as well as in the UI."
        @event
        (CAP_EvctFvtOwner fvt-id)
        (compose-capability (P|EVCT|RECIPE))
    )
    (defcap EVCT|C>FULL-EVICT (evictor:string fvt-id:string)
        @doc "Whole-FVT eviction in ONE transaction -- the convenience path for a small FVT, scanning \
            \ its own legs rather than taking a fed slice. Owner-gated identically; the gas meter is \
            \ the real ceiling, which is why the sliced entrypoint exists at all."
        @event
        (CAP_EvctFvtOwner fvt-id)
        (compose-capability (P|EVCT|RECIPE))
    )

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Compute [UC/UCv]
    (defun UC_CeilDiv:integer (numerator:integer denominator:integer)
        @doc "Ceiling division, for sizing N slices over a leg count."
        (if (<= denominator 0)
            0
            (if (= 0 (mod numerator denominator))
                (/ numerator denominator)
                (+ 1 (/ numerator denominator))
            )
        )
    )
    (defun UC_EvictBulkArrays:object (paid:[object])
        @doc "Collected `{beneficiary, lane, amount}` rows -> the three parallel arrays \
            \ `TFT::C_MultiBulkTransfer` takes: {id-lst, executee-array, transfer-amount-array}. \
            \ One OUTER element per reward lane; the inner lists are that lane's receivers and \
            \ their amounts. \
            \ \
            \ IT MERGES BY DESTINATION, AND THAT IS NOT AN OPTIMISATION. `DPTF|C>X-BULK-TRANSFER` \
            \ runs `UEV_IzUnique` over its receiver list and REFUSES a repeat. One beneficiary \
            \ holding two score entities on the same lane is two legs and ONE receiver -- the \
            \ normal case, not a corner: measured on SubsidiaryTreasury, 27 positions pay 7 \
            \ accounts. Feeding the raw per-leg list would fail every eviction on every \
            \ aggregator where anyone holds two scores. \
            \ \
            \ THE SAME SHAPE MISMATCH THE VACATE PATH HIT, and it is worth naming because the \
            \ symptom was identical: a leg is keyed on (beneficiary, score-entity, lane) because \
            \ the booking is per score entity, while a transfer is addressed by ACCOUNT. \
            \ `UC_VacateMergeIntRowsByDestination` exists for the same reason. \
            \ \
            \ AMOUNTS ARE SUMMED, NEVER LAST-WINS. A merge that overwrote would pay one of the \
            \ two legs and silently drop the other, after BOTH had been booked as paid -- a \
            \ claimable consumed and the tokens never sent. \
            \ \
            \ ORDER IS FIRST-SEEN, for lanes and for receivers within a lane, so the arrays are a \
            \ deterministic function of the plan and a test can assert them."
        (let
            (
                (lanes:[string]
                    (fold
                        (lambda (acc:[string] row:object)
                            (let ((l:string (at "lane" row)))
                                (if (contains l acc) acc (+ acc [l]))))
                        []
                        paid))
            )
            {"id-lst"                : lanes
            ,"executee-array"        : (map (lambda (l:string) (UC_EvictLaneReceivers l paid)) lanes)
            ,"transfer-amount-array" : (map (lambda (l:string) (UC_EvictLaneAmounts l paid)) lanes)}
        )
    )
    (defun UC_EvictLaneReceivers:[string] (lane:string paid:[object])
        @doc "First-seen-order distinct beneficiaries owed something on one lane."
        (fold
            (lambda (acc:[string] row:object)
                (let ((b:string (at "beneficiary" row)))
                    (if (or (!= (at "lane" row) lane) (contains b acc)) acc (+ acc [b]))))
            []
            paid)
    )
    (defun UC_EvictLaneAmounts:[decimal] (lane:string paid:[object])
        @doc "Per-receiver TOTALS on one lane, in the order `UC_EvictLaneReceivers` returns them. \
            \ Summed across every leg crediting the same account -- see `UC_EvictBulkArrays`."
        (map
            (lambda (b:string)
                (fold (+) 0.0
                    (map (lambda (row:object) (at "amount" row))
                        (filter
                            (lambda (row:object)
                                (and (= (at "lane" row) lane) (= (at "beneficiary" row) b)))
                            paid))))
            (UC_EvictLaneReceivers lane paid))
    )
    (defun UC_EvictLegsFromParallelArrays:[object]
        (beneficiaries:[string] score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        @doc "Zip four parallel arrays into leg objects. PURE -- the shape check is UEV_EvictSliceShape's \
            \ job and the caller has already run it, so this does no validation and reads nothing. \
            \ Mirrors AQP-VCT::UC_TfLegsFromParallelArrays: the arrays cross the module boundary \
            \ because a shared OBJECT argument would have to live in AcquisitionSchemasV8, whose bump \
            \ cascades through nine modules. Objects are built HERE, where the shape is local."
        (map
            (lambda (i:integer)
                {"beneficiary"        : (at i beneficiaries)
                ,"score-entity-type"  : (at i score-entity-types)
                ,"score-entity-id"    : (at i score-entity-ids)
                ,"reward-dptf-id"     : (at i reward-dptf-ids)}
            )
            (enumerate 0 (- (length beneficiaries) 1))
        )
    )
    ;;{5.3}  Read-Compute [URC/URCv]
    (defun URHC_BuildEvictPlans:[object] (fvt-id:string)
        @doc "HEAVY. Every eviction leg this FVT currently owes: one row per \
            \ (beneficiary x score-entity x reward-lane) with a POSITIVE claimable, as \
            \ {beneficiary, score-entity-type, score-entity-id, reward-dptf-id, pool-id, claimable}. \
            \ \
            \ THE TRIPLE DOES NOT EXIST AS A TABLE, so it is composed from the two readers that do: \
            \ RPS::URHC_BuildInjectScorePlans gives score-entities x enabled reward lanes (with the \
            \ score-entity-TYPE already resolved, which is why it is used instead of the id-only \
            \ reader), and RPS::URH_FvtPresentUsers gives the beneficiary set. \
            \ \
            \ THE PRESENT-USER SET IS A SUPERSET and its own doc says so: 'Stale true rows are \
            \ harmless (consumer no-ops on zero-weight)'. The claimable filter is what makes it \
            \ exact here, so no caller has to know that. \
            \ \
            \ FILTERED ON URC_LiveClaimable, NOT on the stored claimable, and the difference matters: \
            \ LiveClaimable is a PROJECTION that includes stream time vested up to now, so a lane \
            \ carrying a live stream is included at the value the drip is about to realise. Filtering \
            \ on the pre-drip figure would silently skip exactly the streamed lanes an eviction \
            \ exists to clear. \
            \ \
            \ `/local` ONLY in practice: three nested scans plus a point read per leg. The UI reads \
            \ this, slices it and fires the slices in parallel. Being a LIVE read, a re-read after a \
            \ partial run returns only what is left -- the same property AQP-VCT's inventory readers \
            \ rely on."
        (let
            (
                (users:[string] (RPS.URH_FvtPresentUsers fvt-id))
                (plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}]
                    (RPS.URHC_BuildInjectScorePlans fvt-id))
            )
            (filter
                (lambda (leg:object) (> (at "claimable" leg) 0.0))
                (fold
                    (lambda (acc:[object] plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                        (+ acc
                           (let
                               (
                                   (set-type:integer (at "score-entity-type" plan))
                                   (set-id:string    (at "score-entity-id" plan))
                                   (lanes:[string]   (at "reward-dptf-ids" plan))
                               )
                               (let
                                   (
                                       (pool-id:string (AQP-FVT.URC_CollectPoolId set-type set-id))
                                   )
                                   (fold
                                       (lambda (inner:[object] lane:string)
                                           (+ inner
                                              (map
                                                  (lambda (u:string)
                                                      {"beneficiary"       : u
                                                      ,"score-entity-type" : set-type
                                                      ,"score-entity-id"   : set-id
                                                      ,"reward-dptf-id"    : lane
                                                      ,"pool-id"           : pool-id
                                                      ,"claimable"         :
                                                          (RPS.URC_LiveClaimable u fvt-id pool-id set-type set-id lane)}
                                                  )
                                                  users
                                              )
                                           )
                                       )
                                       []
                                       lanes
                                   )
                               )
                           )
                        )
                    )
                    []
                    plans
                )
            )
        )
    )
    (defun URHC_EvictLegCount:integer (fvt-id:string)
        @doc "HEAVY. How many legs an eviction of this FVT would run -- the UI's preflight for sizing \
            \ slices. Same scan as URHC_BuildEvictPlans; call that one if the rows are wanted too."
        (length (URHC_BuildEvictPlans fvt-id))
    )
    (defun URH_EvictInventory:object (fvt-id:string)
        @doc "HEAVY. The eviction inventory as {legs, leg-count} -- the single dirty read a client \
            \ needs. Bare object by design: a module-defined schema could not be declared on this \
            \ module's interface, and AQP-VCT's URH_Vacate*Inventory readers answer the same shape."
        {"legs"      : (URHC_BuildEvictPlans fvt-id)
        ,"leg-count" : (URHC_EvictLegCount fvt-id)}
    )
    (defun URHC_BuildEvictSlicePlan:object (fvt-id:string slice-count:integer)
        @doc "HEAVY. The inventory already PARTITIONED into <slice-count> disjoint slices, each as the \
            \ four parallel arrays CCp_EvictMultiRewards takes -- so a client loops rather than reshaping. \
            \ Mirrors AQP-VCT::URHC_BuildVacateSlicePlan, whose UI contract is written out in \
            \ README_VACATE_UI.md. \
            \ \
            \ SLICE SIZE IS THE CALLER'S, and it should come from SIMULATION rather than from a \
            \ constant: a triplet lane costs roughly 180,000 gas of ATS hops per leg while a plain \
            \ DPTF lane costs a fraction of that, so one number cannot serve both. FVT|C>SWEEP-DRAIN \
            \ records the same rule -- 'the UI sizes the real chunk by simulation, the node gas meter \
            \ is the real enforcement'."
        (let
            (
                (legs:[object] (URHC_BuildEvictPlans fvt-id))
            )
            (let
                (
                    (per:integer (UC_CeilDiv (length legs) (if (<= slice-count 0) 1 slice-count)))
                )
                {"leg-count" : (length legs)
                ,"per-slice" : per
                ,"slices"    :
                    (map
                        (lambda (s:integer)
                            (let
                                (
                                    (chunk:[object] (take per (drop (* s per) legs)))
                                )
                                {"beneficiaries"      : (map (lambda (l:object) (at "beneficiary" l)) chunk)
                                ,"score-entity-types" : (map (lambda (l:object) (at "score-entity-type" l)) chunk)
                                ,"score-entity-ids"   : (map (lambda (l:object) (at "score-entity-id" l)) chunk)
                                ,"reward-dptf-ids"    : (map (lambda (l:object) (at "reward-dptf-id" l)) chunk)}
                            )
                        )
                        (enumerate 0 (- (if (<= slice-count 0) 1 slice-count) 1))
                    )
                }
            )
        )
    )
    (defun URCi_EvictMultiRewards:decimal
        (patron:string fvt-id:string beneficiaries:[string] score-entity-types:[integer]
         score-entity-ids:[string] reward-dptf-ids:[string])
        @doc "IGNIS ifp of one eviction slice: the sum of what each leg's collect costs. \
            \ \
            \ IT REUSES AQP-RPSC::URCi_CollectFull, PER LEG, with the BENEFICIARY as collector -- \
            \ which is only correct because that reader gained a <collector> parameter on 2026-10-29. \
            \ Before that it read <patron> for both roles, so an eviction preview would have quoted \
            \ the OWNER's claimable, the owner's triplet lane split and the owner's forced-fix count \
            \ for every leg. Eviction is the first operation where the two accounts are never the \
            \ same, which is how that defect was found. \
            \ \
            \ RESIDUAL, stated because the collect preview states its own: URCi_CollectFull is exact \
            \ for un-streamed or already-settled lanes and can shift a transfer tier on a lane with a \
            \ live stream, since the payout is read pre-drip. An eviction slice inherits that per leg."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
            )
            (fold (+) 0.0
                (map
                    (lambda (i:integer)
                        (ref-RPSC::URCi_CollectFull patron (at i beneficiaries) fvt-id
                            (at i score-entity-types) (at i score-entity-ids) (at i reward-dptf-ids))
                    )
                    (enumerate 0 (- (length beneficiaries) 1))
                )
            )
        )
    )
    (defun URCi_EvictSingleReward:decimal
        (patron:string fvt-id:string beneficiary:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        @doc "IGNIS ifp of ONE eviction leg -- the whole of what a single-leg transaction costs. \
            \ \
            \ IT IS AQP-RPSC::URCi_CollectFull WITH THE BENEFICIARY AS COLLECTOR -- the SAME reader \
            \ URCi_EvictMultiRewards folds over its legs, so N single-leg quotes sum to the MULTI \
            \ quote for the same N legs. The UI's choice between the two paths is therefore not a \
            \ choice between two numbers for one operation. \
            \ \
            \ NOT WRITTEN AS A DELEGATION, deliberately: having MULTI fold THIS function instead of \
            \ calling RPSC directly would read as the tidier version and would degrade the generated \
            \ price sheet, which walks `ref-MOD::` edges and loses a leg behind an intra-module hop. \
            \ That is measured, not feared -- C_Coil delegating to XB_Coil took the sheet from 93 \
            \ claimed-exact prices to 87 and was reverted for it. Duplication of ONE call, pinned by \
            \ the equality above, is the cheaper trade. \
            \ \
            \ RESIDUAL, inherited and stated: exact for un-streamed or already-settled lanes, and \
            \ able to shift a transfer tier on a lane with a live stream, because the payout is read \
            \ pre-drip."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
            )
            (ref-RPSC::URCi_CollectFull patron beneficiary fvt-id
                score-entity-type score-entity-id reward-dptf-id)
        )
    )
    (defun URCi_FullEvictRewards:decimal (patron:string fvt-id:string)
        @doc "HEAVY. IGNIS ifp of a WHOLE-FVT eviction -- the scan, then URCi_EvictMultiRewards over every \
            \ leg it finds. The figure a client shows before pressing the one-transaction variant."
        (let
            (
                (legs:[object] (URHC_BuildEvictPlans fvt-id))
            )
            (URCi_EvictMultiRewards patron fvt-id
                (map (lambda (l:object) (at "beneficiary" l)) legs)
                (map (lambda (l:object) (at "score-entity-type" l)) legs)
                (map (lambda (l:object) (at "score-entity-id" l)) legs)
                (map (lambda (l:object) (at "reward-dptf-id" l)) legs))
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    (defun UEV_EvictSliceShape
        (beneficiaries:[string] score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        @doc "The four arrays are PARALLEL, so they must be the same length, and a slice must not be \
            \ empty. An unequal set would silently truncate at the shortest -- paying some legs and \
            \ dropping others with no error -- which is the failure a parallel-array interface has to \
            \ be defended against. An empty slice would bill a transaction that moves nothing, the \
            \ same defect the collect refusal closed."
        (let
            (
                (n:integer (length beneficiaries))
            )
            (enforce (> n 0) "Eviction slice is empty: there is nothing to evict")
            (enforce
                (fold (and) true
                    [(= n (length score-entity-types))
                     (= n (length score-entity-ids))
                     (= n (length reward-dptf-ids))])
                "Eviction slice arrays must be of equal length"
            )
        )
    )
    (defun CAP_EvctFvtOwner (fvt-id:string)
        @doc "Eviction requires tx-sender ownership of the FVT's canonical owner konto. The eviction IS \
            \ the owner's benevolence toward their stakers, and they pay the IGNIS for it, so the \
            \ owner is the only account that may trigger one. \
            \ \
            \ Mirrors AQP-VCT::CAP_VctVacatePoolOwner, which gates a pool unwind on the pool's owner \
            \ konto the same way."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-RPS:module{AcquisitionRewardPerShareV15} RPS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        )
    )
    ;;{5.6}  Aux/X
    ;; [XI]
    ;;Protection: Class 3 — Custom: P|EVCT|RECIPE
    (defun XI_EvictLegs:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string legs:[object])
        @doc "The eviction CONSUMER: drip then pay, per leg, through AQP-FVT's eviction surface. \
            \ Empty legs -> empty cumulator, so a caller cannot bill for nothing. \
            \ \
            \ NO ENFORCE HERE -- an XI_ must not, and the claimable refusal already ran in the \
            \ entrypoint. NO CUSTODY either: every transfer and every coil happens inside \
            \ XE_EvictPay, under AQP-FVT's own remote-governor grant, which is why this module needs \
            \ no governor of its own. \
            \ \
            \ PER-LEG RE-READ IS LOAD-BEARING. XE_EvictPay recomputes the payout from live state for \
            \ every leg, so two legs on the SAME reward lane each see the available-rewards figure the \
            \ previous one left. Hoisting that read and subtracting a batch total would be wrong \
            \ exactly when a slice carries two beneficiaries of one lane -- which is the normal case."
        (require-capability (P|EVCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV11} AQP-FVT)
                    ;;LADDER LEGS CANNOT BE BULKED -- they MINT through ATS hops rather than
                    ;;transferring, with per-beneficiary split amounts, so no receiver list
                    ;;expresses them. The predicate lives in AQP-FVT beside the branch it
                    ;;mirrors; see URC_EvictLegIsLadder.
                    (ladder:[object]
                        (filter (lambda (leg:object)
                                    (ref-FVT::URC_EvictLegIsLadder fvt-id
                                        (at "score-entity-type" leg) (at "reward-dptf-id" leg)))
                                legs))
                    (plain:[object]
                        (filter (lambda (leg:object)
                                    (not (ref-FVT::URC_EvictLegIsLadder fvt-id
                                        (at "score-entity-type" leg) (at "reward-dptf-id" leg))))
                                legs))
                )
                ;;ONE PLAIN LEG IS NOT WORTH A BULK. A multi-bulk of a single receiver carries
                ;;list overhead for nothing, and CC_EvictSingleReward is exactly that case -- it
                ;;reaches here with a one-element list. So the single-leg shape keeps the path it
                ;;has always had, byte for byte: it joins the ladder legs on the per-leg route.
                ;;
                ;;THE TWO ROUTES ARE SELECTED BY PARTITIONING THE LEGS, NOT BY TWO CALL SITES, and
                ;;that is deliberate rather than tidy. Both the ladder legs and the lone plain leg
                ;;take the IDENTICAL per-leg path, so expressing it once keeps the
                ;;`ref-FVT::XE_EvictPay` edge in THIS function's body -- which the generated price
                ;;sheet depends on. `_ignis_price_sheet.py` resolves an op's billing legs at DEPTH
                ;;3 and escalates only when depth 3 finds NOTHING; a delegating helper here pushed
                ;;`UC_IgnisPrice "AQP-FVT|CC_Collect"` to depth 4, so the row still "resolved" --
                ;;partially -- and the published floor for CC_EvictSingleReward and
                ;;CCp_EvictMultiRewards fell from 57 to 6. Measured, and caught by the gate. See
                ;;FINDINGS-2026-11-08.md F7: the same shape as `C_Coil` delegating to `XB_Coil`,
                ;;which took the sheet from 93 exact prices to 87 and was REVERTED for it.
                (let
                    (
                        (unbulked:[object] (if (> (length plain) 1) ladder (+ ladder plain)))
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (if (= (length unbulked) 0)
                              (UC_EmptyOc)
                              (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                  (map
                                      (lambda (leg:object)
                                          (let
                                              (
                                                  (set-type:integer (at "score-entity-type" leg))
                                                  (set-id:string    (at "score-entity-id" leg))
                                                  (lane:string      (at "reward-dptf-id" leg))
                                                  (who:string       (at "beneficiary" leg))
                                              )
                                              (ref-FVT::XE_EvictDrip evictor fvt-id set-type set-id lane)
                                              (ref-FVT::XE_EvictPay patron evictor who fvt-id set-type set-id lane)
                                          )
                                      )
                                      unbulked
                                  )
                                  []
                              ))
                          (if (> (length plain) 1)
                              (XI_EvictPlainLegsBulked patron evictor fvt-id plain)
                              (UC_EmptyOc))
                        ]
                        []
                    )
                )
            )
        )
    )
    ;;Protection: Class 3 — Custom: P|EVCT|RECIPE
    (defun XI_EvictPlainLegsBulked:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string legs:[object])
        @doc "Book every leg IN ORDER, then pay all of them in ONE multi-bulk transfer. \
            \ \
            \ WHY A `fold` AND NOT A `map` OVER HOISTED READS. The obvious bulking -- read every \
            \ payout, transfer once, then book -- is WRONG, and wrong in the direction that pays \
            \ people less without failing. `URC_CollectClaimableRewards` carries a LAST-CLAIMANT \
            \ SWEEP: when a lane's unclaimed count reaches 1, the final claimant receives the \
            \ entire remaining available-rewards, dust included. PHASE 3 decrements that count as \
            \ each leg books. Reading all the payouts first shows every leg a count that never \
            \ reaches 1, so nobody sweeps and the lane's remainder is stranded in the vault \
            \ permanently. The panel states the consequence from the other side: *\"whichever \
            \ payment lands last on a lane also sweeps its dust\"*. \
            \ \
            \ So the legs are still processed ONE AT A TIME AND IN ORDER -- drip, read, book -- \
            \ exactly as the unbulked path does. The fold threads the amounts out; only the \
            \ MOVEMENT is deferred. This module's own doc warned of the same hazard for the \
            \ unbulked path: *\"Hoisting that read and subtracting a batch total would be wrong \
            \ exactly when a slice carries two beneficiaries of one lane -- which is the normal \
            \ case.\"* \
            \ \
            \ THE TOTAL IS THEREFORE IDENTICAL to the per-leg path, leg for leg, sweep included. \
            \ That is the property the equivalence test asserts, and it is the only thing that \
            \ makes this change safe to ship."
        (require-capability (P|EVCT|RECIPE))
        (let
            (
                ;;NO `ref-IGNIS` HERE. It was bound and never used once the cumulator
                ;;concatenation moved up into `XI_EvictLegs` -- a resolved modref read by nothing,
                ;;which `_conformance.py`'s dead-modref-binding rule is there to catch.
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV11} AQP-FVT)
                (paid:[object]
                    (fold
                        (lambda (acc:[object] leg:object)
                            (let
                                (
                                    (set-type:integer (at "score-entity-type" leg))
                                    (set-id:string    (at "score-entity-id" leg))
                                    (lane:string      (at "reward-dptf-id" leg))
                                    (who:string       (at "beneficiary" leg))
                                )
                                ;;DRIP FIRST, as the unbulked path does: a streamed lane reads
                                ;;zero before its drip, so the amount must be taken after it.
                                (ref-FVT::XE_EvictDrip evictor fvt-id set-type set-id lane)
                                (+ acc
                                    [ { "beneficiary" : who
                                      , "lane"        : lane
                                      , "amount"      : (ref-FVT::XE_EvictPayNoMove patron evictor
                                                            who fvt-id set-type set-id lane) } ])
                            )
                        )
                        []
                        legs))
            )
            (let
                (
                    ;;THE DUST GOES OUT WITH THE PAYMENT, on a whole-aggregator run only.
                    ;;
                    ;;After a full evict every positive leg has been paid, so whatever remains in
                    ;;a lane's `available-rewards` is unassigned -- flooring remainder that the
                     ;;NO DUST BRANCH HERE ANY MORE -- REMOVED 2026-11-09 WHEN S1 LANDED.
                    ;;
                    ;;B2 shipped an eviction-only dust sweep (`XE_EvictSweepLaneDust`) because the
                    ;;core's own last-claimant sweep was UNREACHABLE: a staked holder was never
                    ;;retired from the claimant set, so the count never fell to 1. Measured over
                    ;;three injection rounds on a two-claimant lane: 1e-24, carried, then 2e-24.
                    ;;
                    ;;S1 FIXED THE COUNT, SO THE CORE SWEEP NOW FIRES -- including during an
                    ;;eviction, where the last leg paid on a lane is by construction the last leg
                    ;;owed. Keeping both would leave TWO mechanisms zeroing one row by different
                    ;;routes, which is exactly the pair that drifts. SPEC-UNIFIED-2026-11.md said so
                    ;;in advance: "Delete `XE_EvictSweepLaneDust` only when S1 lands".
                    ;;
                    ;;AND IT WAS REMOVED ON EVIDENCE, NOT ON THE PLAN. A mutation round with all the
                    ;;new code in place replaced the sweep's return with 0.0 and `modules/
                    ;;EVICT-BULK.repl` STAYED GREEN -- the lane still closed at exactly 0.0, which
                    ;;is the core sweep doing the work. A branch whose removal changes no assertion
                    ;;is either untested or redundant; here it is redundant, and the suite that
                    ;;proves the lane closes is the proof.
                    (arr:object (UC_EvictBulkArrays paid))
                )
                ;;ONE CALL FOR EVERY LANE, AND IT RUNS INSIDE AQP-FVT. `C_MultiBulkTransfer`
                ;;takes a list of tokens with a receiver list each, so an aggregator paying two
                ;;lanes sends ONE transfer leg rather than two.
                ;;
                ;;THE CUSTODY STAYS WHERE IT ALREADY IS. This module holds no remote-governor
                ;;capability on purpose -- see `P|EVCT|RECIPE` -- because every payout leg runs
                ;;inside AQP-FVT under its own `P|FVT|REMOTE-GOV`. Calling TFT directly from here
                ;;would have meant registering a governor for AQP-EVCT and ROTATING the guard set
                ;;on AQP|SC_NAME, which that note calls the single most expensive step a new AQP
                ;;module can incur, and whose botched form strips collect and vacate of their
                ;;vault authority. A gas saving is not worth buying with that.
                (ref-FVT::XE_EvictBulkPay patron evictor fvt-id
                    (at "executee-array" arr) (at "id-lst" arr) (at "transfer-amount-array" arr))
            )
        )
    )
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ()
        @doc "The empty cumulator -- an operation that moved nothing and must bill nothing."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 "" false [])
        )
    )
    ;;{5.7}  User [A/C]
    ;; [C]   client
    (defun CCp_EvictMultiRewards:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        @doc "ONE EVICTION SLICE -- a fed slice of a UI-sliced campaign. The client dirty-reads \
            \ URHC_BuildEvictPlans (or URHC_BuildEvictSlicePlan for ready-made arrays), splits into \
            \ disjoint gas-bounded slices and fires them in PARALLEL: legs are order-independent, and \
            \ block execution is serial, which is the same reasoning AQP-VCT records for its batches. \
            \ \
            \ THE CLAIMABLE REFUSAL IS HERE, not in the capability, and not in the XI_. It must run \
            \ on URC_LiveClaimable -- a projection INCLUDING stream time vested to now -- because a \
            \ streamed lane reads zero before its drip, and refusing on the pre-drip figure would \
            \ reject exactly the streamed evictions that are legitimate. An XI_ must not enforce and \
            \ a capability body is the wrong place for a fold over a caller-sized list, so it lands \
            \ in the CC_, which may. \
            \ \
            \ A STALE SLICE REFUSES RATHER THAN SKIPS. Owner, 2026-10-29: '0 reward simply means \
            \ there is nothing to collect'. If a leg has been collected between the read and the send, \
            \ the whole slice aborts and the client re-reads -- which is recoverable and auditable, \
            \ where a silent skip is neither."
        (P|UEV_IMC)
        (with-capability
            (EVCT|C>EVICT-MULTI evictor fvt-id beneficiaries score-entity-types score-entity-ids reward-dptf-ids)
            (let
                (
                    (legs:[object]
                        (UC_EvictLegsFromParallelArrays beneficiaries score-entity-types score-entity-ids reward-dptf-ids))
                )
                (enforce
                    (fold (and) true
                        (map
                            (lambda (leg:object)
                                (> (RPS.URC_LiveClaimable (at "beneficiary" leg) fvt-id
                                        (AQP-FVT.URC_CollectPoolId (at "score-entity-type" leg) (at "score-entity-id" leg))
                                        (at "score-entity-type" leg) (at "score-entity-id" leg) (at "reward-dptf-id" leg))
                                    0.0)
                            )
                            legs
                        )
                    )
                    "Nothing to evict on at least one leg of this slice: re-read the plan and re-slice"
                )
                ;;A SLICE, so NO dust sweep: this run cannot know whether a leg it does
                ;;not carry is still owed, and zeroing a lane there would delete a share.
                (XI_EvictLegs patron evictor fvt-id legs)
            )
        )
    )
    (defun CC_EvictSingleReward:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "ONE LEG, ONE TRANSACTION. The third and smallest of the three eviction shapes, and the \
            \ one a large FVT is actually evicted with. \
            \ \
            \ THE UI FIRES AS MANY OF THESE AS THERE ARE LEGS, which is the whole point (owner, \
            \ 2026-10-30): 'you can see instantly if there are 120 tx constructed there are 120 \
            \ legs.' URHC_BuildEvictPlans returns exactly one object per leg, so the transaction \
            \ count IS the leg count -- no packing loop, no probe-and-resize, and no arithmetic \
            \ between what was read and what was sent. \
            \ \
            \ AND NO SINGLE TRANSACTION CAN APPROACH THE GAS CEILING, which is the structural \
            \ argument for preferring it: one leg is one drip plus one pay, so the campaign is safe \
            \ BY CONSTRUCTION rather than by measurement. The MULTI path has to be measured against \
            \ 2,000,000 and re-measured whenever the data moves. \
            \ \
            \ WHAT IS ORDER-DEPENDENT, stated because the UI cannot see it from the plan: the DUST. \
            \ The last claimant on a lane sweeps whatever remains, so whichever of the N transactions \
            \ lands last on a given lane receives it. The total is unaffected and the lane still ends \
            \ at zero -- and this is the owner's own ruling, 2026-10-29: dust goes to the royalty \
            \ sink if the pair has one, 'if not, to the last beneficiary'. \
            \ \
            \ A REFUSED LEG IS NOT A LOST LEG. The claimable enforce below means a leg collected \
            \ between the read and the send refuses; nothing moves, and a re-read returns only what \
            \ is left. Firing N at once must expect some to bounce -- that is the safety property, \
            \ not a failure of the campaign."
        (P|UEV_IMC)
        (with-capability (EVCT|C>EVICT-SINGLE evictor fvt-id)
            (let
                (
                    ;;THE SAME PROJECTION THE MULTI PATH REFUSES ON, and it must be: a streamed lane
                    ;;reads zero before its drip, so refusing on the pre-drip figure would reject
                    ;;exactly the streamed evictions that are legitimate.
                    (claimable:decimal
                        (RPS.URC_LiveClaimable beneficiary fvt-id
                            (AQP-FVT.URC_CollectPoolId score-entity-type score-entity-id)
                            score-entity-type score-entity-id reward-dptf-id))
                )
                (enforce (> claimable 0.0)
                    "Nothing to evict on this leg: it has already been collected, or never accrued")
                ;;ONE LEG THROUGH THE SAME CONSUMER the other two use. XI_EvictLegs already handles
                ;;a one-element list, and its per-leg re-read is what makes a single-leg fan-out
                ;;correct -- every leg recomputes its payout from live state, so N transactions on
                ;;one lane each see what the previous one left.
                (XI_EvictLegs patron evictor fvt-id
                    [ { "beneficiary"       : beneficiary
                      , "score-entity-type" : score-entity-type
                      , "score-entity-id"   : score-entity-id
                      , "reward-dptf-id"    : reward-dptf-id } ])
            )
        )
    )
    (defun CC_FullEvictRewards:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string)
        @doc "WHOLE-FVT eviction in ONE transaction, scanning its own legs. The convenience path for a \
            \ small FVT; a large one must use CCp_EvictMultiRewards, because the node gas meter is the real \
            \ ceiling and this scans before it pays. Mirrors AQP-VCT::CC_FullVacate, which stands in \
            \ the same relation to its CCp_Batch* siblings. \
            \ \
            \ NO CLAIMABLE ENFORCE, and the asymmetry with CCp_EvictMultiRewards is deliberate: the legs \
            \ here come from URHC_BuildEvictPlans in the SAME transaction, which filters on a positive \
            \ claimable, so there is no window for a leg to go stale. The sliced path cannot say that \
            \ -- its arrays were read in an earlier transaction."
        (P|UEV_IMC)
        (with-capability (EVCT|C>FULL-EVICT evictor fvt-id)
            ;;THE WHOLE AGGREGATOR, so the lanes it clears end on exactly zero --
            ;;every positive leg is paid here, which makes the remainder unassigned by
            ;;construction. See XI_EvictPlainLegsBulked.
            (XI_EvictLegs patron evictor fvt-id (URHC_BuildEvictPlans fvt-id))
        )
    )
)

;; --- tables for 08b_EVCT.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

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
                (ref-EVCT:module{AcquisitionRewardEvictionV3} AQP-EVCT)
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
                (ref-EVCT:module{AcquisitionRewardEvictionV3} AQP-EVCT)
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
                (ref-EVCT:module{AcquisitionRewardEvictionV3} AQP-EVCT)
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

