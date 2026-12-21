;; ---------------------------------------------------------------------------
;; PureV76 · STEP 03b · CREATE AND BACKFILL THE TWO SHORT INDEXES
;;
;; ONE TRANSACTION. Two `create-table`s and two backfills, deliberately together,
;; because the thing that must never exist is a block in which the table is there
;; and EMPTY.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHY IT IS ITS OWN TRANSACTION AT ALL
;; ──────────────────────────────────────────────────────────────────────────────
;; `_deploybundle.py` suppresses `create-table` per MODULE, not per TABLE. RPS is
;; live, so all twenty of its `create-table` forms are emitted COMMENTED OUT --
;; right for the eighteen that exist, fatal for the two that do not. Un-suppressing
;; RPS would re-emit all twenty and abort the whole deploy on the first one that
;; already exists. Verified in the emitted round:
;;
;;     03_deploy.pact   ;; (create-table FVT|T|RPS|Lanes)
;;     03_deploy.pact   ;; (create-table FVT|T|ScoreEntities)
;;
;; and against mainnet on 2026-12-21, which is the authority and not the source:
;;
;;     (describe-table ouronet-ns.RPS.FVT|T|RPS|Global)   -> "EXISTS"   102 gas
;;     (describe-table ouronet-ns.RPS.FVT|T|RPS|Lanes)    -> "has no such member"
;;     (describe-table ouronet-ns.RPS.FVT|T|ScoreEntities)-> "has no such member"
;;
;; PRECEDENT, TWICE: `RPS.FVT|T|RPS|LegWeight` (V68) and
;; `AQP-FVT.FVT|T|FarmTemplateBoost` (V51) took this same separate file for this
;; same reason. A live module gaining a new table is a known shape here.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; `acquire-module-admin` IS REQUIRED, AND V68'S FILE OMITS IT
;; ──────────────────────────────────────────────────────────────────────────────
;; A top-level `create-table` on ANOTHER module's table in a LATER transaction
;; aborts with
;;
;;     Module admin necessary for operation but has not been acquired: RPS
;;
;; unless `acquire-module-admin` has been called first. Demonstrated rather than
;; assumed -- the four-line REPL that proves it is in the round README. It is
;; NOT required when the `create-table` rides in the same transaction as the
;; module definition, which is why the generated files never carry it.
;;
;; `Deploy/PureV68/02_MANUAL_create-legweight-table.pact` has the bare form with
;; no acquisition, and `FVT|T|RPS|LegWeight` is live with 864 rows -- so either
;; the operator added the line at send time or the node accepted it. Neither is
;; something to rely on. The line costs nothing and removes the question.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHY THE BACKFILL CANNOT WAIT FOR A SEPARATE TRANSACTION
;; ──────────────────────────────────────────────────────────────────────────────
;; `UR_FVT|EnabledScoreEntities` is NOT an opt-in twin. This round switches the
;; module's INTERNAL consumers onto it -- `URC_InjectDenominatorFresh`,
;; `URC_FarmInjectDenominatorFresh`, `URC_FvtUserStillPresent`,
;; `URHC_BuildInjectScorePlans` and five more -- because that scan is the only
;; real one on the stake path and it has NO crossover (SHORT wins until ~10,000
;; entities on one farm).
;;
;; So an empty index does not degrade; it LIES. `URC_InjectDenominatorFresh` over
;; `[]` folds to `0.0`, and an inject divided by a zero denominator either aborts
;; or sends the whole injection to escrow with nobody earning -- which is the
;; EXACT failure mainnet already paid for on 2026-11-25 with `dsa-capture-units`
;; (an agency at 384,562 quintessence standing at 19 live units, inject dividing
;; by zero, the money silently in escrow). A `with-default-read` returning `[]` is
;; indistinguishable from "this farm employs nobody".
;;
;; Putting the writes in the same transaction as the `create-table` means there is
;; never a block in which the table exists and is empty. The alternative -- a
;; separate backfill transaction -- leaves a window of one or more blocks in which
;; every FVT reads as employing nobody.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; ORDER: AFTER 03 (RPS declares the tables), BEFORE 04 (FVT reads them)
;; ──────────────────────────────────────────────────────────────────────────────
;; 03 upgrades RPS, which is what DECLARES the two `deftable`s -- so this cannot
;; run earlier. 04 upgrades AQP-FVT, whose own paths read the index through RPS --
;; so this must not run later.
;;
;; The 03 -> 04 gap is already a window in which no AQP client path can complete,
;; and that is structural rather than lucky: the deployed AQP-FVT, VCT, DSA, EVCT
;; and TS02-C3 all name `AcquisitionRewardPerShareV17`, and a modref naming V17
;; cannot bind to a module that now implements V18. The cascade makes the cluster
;; atomic in effect. This file is the one step inside that window that WRITES.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; EVERY FIGURE IS DERIVED ON CHAIN, AT EXECUTION TIME
;; ──────────────────────────────────────────────────────────────────────────────
;; Not one precomputed constant. Owner's instruction, verbatim: *"this has to be
;; made with an on demand read, otherwise you read the chain, prepare the fix,
;; before i deploy someone does something and your data is stale."* The FVT set and
;; each FVT's lists are read as this runs, so a lane or a member added between
;; authoring and sending is picked up and one revoked in that window is omitted.
;;
;; ONE SCAN PER TABLE, NOT ONE PER FVT. The obvious shape -- map
;; `URH_FVT-RG|EnabledRewardRows` over the FVT list -- costs ~40,000 gas PER FVT,
;; because that reader is the very scan this change exists to remove. Reading each
;; table once and grouping in memory gives the identical answer. Measured on
;; mainnet 2026-12-21: `FVT|T|RPS|Global` holds 30 rows and
;; `FVT|T|ScoreEntityLink` holds 27, so this is two ~40,000-gas `keys` plus 57
;; point reads plus ~30 writes -- call it 130,000 against a 2,000,000 limit.
;;
;; IT IS IDEMPOTENT ON THE WRITES AND NOT ON THE CREATES. Re-running aborts at the
;; first `create-table` with "table already exists", which is the desired loud
;; failure: if it aborts there, this step is DONE.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHY DIRECTLY, AND WHY THERE IS NO `A_Backfill` ON RPS
;; ──────────────────────────────────────────────────────────────────────────────
;; StoicSyntax §7.24, owner re-ruled 2026-12-01: *"migrating/backfilling must not
;; be done by writing functions ... migration always is done by aquiring module
;; admin, and writing directly at the table level."* A one-shot admin entrypoint
;; would be permanent dead surface on a module already past Kadena's load-gas
;; limit, and PureV67 recorded the worse reason: a recompute written as a function
;; can be UNCALLABLE on the very row that needs it most.
;;
;; A REVOKED ROW IS NOT A DELETED ROW. Pact cannot delete, so a revoked lane keeps
;; its `FVT|T|RPS|Global` row with `reward-enabled: false` forever and a disabled
;; member keeps its `FVT|T|ScoreEntityLink` row with `enabled: false`. Both filters
;; below are on those flags, which is what makes the index mean "pays this token
;; now" rather than "has ever paid it".
;;
;; VERIFY AFTERWARDS. `00_VERIFY_short-indexes.pact` compares both halves as SETS
;; and must report zero disagreements. Run it before this file too -- it should
;; report every FVT as a disagreement, which is the evidence that it can fail.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

(if (= (at "chain-id" (chain-data)) "0")
    (let
        (
            (ref-RPS:module{AcquisitionRewardPerShareV18} ouronet-ns.RPS)
        )
        ;;1] Module admin FIRST -- `create-table` on another module's table needs it.
        (acquire-module-admin ouronet-ns.RPS)

        ;;2] The two tables. Both abort if they already exist, deliberately.
        (create-table ouronet-ns.RPS.FVT|T|RPS|Lanes)
        (create-table ouronet-ns.RPS.FVT|T|ScoreEntities)

        ;;3] BACKFILL THE LANE INDEX from `FVT|T|RPS|Global`, one scan.
        (let*
            (
                (lane-rows:[object]
                    (map
                        (lambda (k:string)
                            (read ouronet-ns.RPS.FVT|T|RPS|Global k
                                ["fvt-id" "dptf-id" "reward-enabled"]))
                        (keys ouronet-ns.RPS.FVT|T|RPS|Global)))
                (lanes-on:[object]
                    (filter (lambda (r:object) (at "reward-enabled" r)) lane-rows))
                (lane-fvts:[string]
                    (distinct (map (lambda (r:object) (at "fvt-id" r)) lanes-on)))
            )
            (map
                (lambda (f:string)
                    (write ouronet-ns.RPS.FVT|T|RPS|Lanes f
                        {"fvt-id" : f
                        ,"lanes"  : (map (lambda (r:object) (at "dptf-id" r))
                                        (filter (lambda (r:object) (= (at "fvt-id" r) f))
                                            lanes-on))}))
                lane-fvts)
        )

        ;;4] BACKFILL THE SCORE-ENTITY INDEX from `FVT|T|ScoreEntityLink`, one scan.
        ;;   Mirrors `URH_FvtEnabledScoreEntityIdsForFvt` exactly: the same table, the
        ;;   same `enabled = true` filter, the same projected field.
        (let*
            (
                (link-rows:[object]
                    (map
                        (lambda (k:string)
                            (read ouronet-ns.RPS.FVT|T|ScoreEntityLink k
                                ["fvt-id" "score-entity-id" "enabled"]))
                        (keys ouronet-ns.RPS.FVT|T|ScoreEntityLink)))
                (links-on:[object]
                    (filter (lambda (r:object) (at "enabled" r)) link-rows))
                (link-fvts:[string]
                    (distinct (map (lambda (r:object) (at "fvt-id" r)) links-on)))
            )
            (map
                (lambda (f:string)
                    (write ouronet-ns.RPS.FVT|T|ScoreEntities f
                        {"fvt-id"   : f
                        ,"entities" : (map (lambda (r:object) (at "score-entity-id" r))
                                          (filter (lambda (r:object) (= (at "fvt-id" r) f))
                                              links-on))}))
                link-fvts)
        )
    )
    "wrong chain -- this transaction belongs on chain 0"
)
