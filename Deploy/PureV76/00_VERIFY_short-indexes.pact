;; ---------------------------------------------------------------------------
;; PureV76 · STEP 0 · VERIFY — READ ONLY, SEND AS /local
;;
;; RUN IT TWICE. Before 03b it must report EVERY FVT as a disagreement -- that is the
;; evidence this file CAN fail, which is the only thing that makes the second run
;; worth reading. After 03b it must report ZERO.
;;
;; (Before transaction 03 it does not run at all: `UR_FVT-RG|EnabledRewardLanes` and
;; `UR_FVT|EnabledScoreEntities` do not exist on the deployed RPS, so it aborts on an
;; unknown member. That is also informative -- it tells you 03 has not landed.)
;;
;; WHY IT IS WORTH HAVING AT ALL, and this is the whole reason the round carries a
;; verify step rather than trusting the backfill: THE FAILURE MODE IS SILENT. Both
;; SHORT readers are `with-default-read` returning `[]`, and `[]` is indistinguishable
;; from "this farm pays no rewards" / "this farm employs nobody". A missing index row
;; does not abort anything. It makes `URC_InjectDenominatorFresh` fold to 0.0 and sends
;; an injection to escrow with nobody earning -- the exact 2026-11-25 shape.
;;
;; IT COMPARES THE TWO HALVES AS SETS. The LONG readers return table order, the SHORT
;; ones return maintenance order, and nothing may depend on that difference. If a
;; consumer ever does, THAT is the defect, and this file stays silent about it on
;; purpose.
;;
;; A NON-EMPTY `lane-disagreements` OR `entity-disagreements` IS A STOP.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

(let
    (
        (ref-RPS:module{AcquisitionRewardPerShareV18} ouronet-ns.RPS)
    )
    ;;NO `acquire-module-admin` HERE, and that is a CORRECTION rather than an omission.
    ;;This file opened with one until 2026-12-22, when running it against mainnet returned
    ;;`Keyset failure ( keys-any )` -- an UNSIGNED /local cannot acquire module admin, and this
    ;;file is meant to be sent unsigned. It never needed it: a cross-module `keys` and a
    ;;cross-module `read` both succeed from an unsigned /local, which is the measured basis of
    ;;`REPL/tools/_livetables.py`. Pact scopes a `deftable` to its module for WRITES; a top-level
    ;;READ of a fully-qualified table is permitted, and the chain answers.
    (let*
        (
            ;;── the lane half ────────────────────────────────────────────────────────
            (lane-rows:[object]
                (map (lambda (k:string)
                         (read ouronet-ns.RPS.FVT|T|RPS|Global k
                             ["fvt-id" "dptf-id" "reward-enabled"]))
                     (keys ouronet-ns.RPS.FVT|T|RPS|Global)))
            (lanes-on:[object] (filter (lambda (r:object) (at "reward-enabled" r)) lane-rows))
            (lane-fvts:[string] (distinct (map (lambda (r:object) (at "fvt-id" r)) lanes-on)))
            (lane-disagreements:[object]
                (filter
                    (lambda (f:string)
                        (!= (sort (map (lambda (r:object) (at "dptf-id" r))
                                      (filter (lambda (r:object) (= (at "fvt-id" r) f)) lanes-on)))
                            (sort (ref-RPS::UR_FVT-RG|EnabledRewardLanes f))))
                    lane-fvts))
            ;;── the score-entity half ────────────────────────────────────────────────
            (link-rows:[object]
                (map (lambda (k:string)
                         (read ouronet-ns.RPS.FVT|T|ScoreEntityLink k
                             ["fvt-id" "score-entity-id" "enabled"]))
                     (keys ouronet-ns.RPS.FVT|T|ScoreEntityLink)))
            (links-on:[object] (filter (lambda (r:object) (at "enabled" r)) link-rows))
            (link-fvts:[string] (distinct (map (lambda (r:object) (at "fvt-id" r)) links-on)))
            (entity-disagreements:[object]
                (filter
                    (lambda (f:string)
                        (!= (sort (map (lambda (r:object) (at "score-entity-id" r))
                                      (filter (lambda (r:object) (= (at "fvt-id" r) f)) links-on)))
                            (sort (ref-RPS::UR_FVT|EnabledScoreEntities f))))
                    link-fvts))
        )
        {"lane-rows-total"        : (length lane-rows)
        ,"lane-rows-enabled"      : (length lanes-on)
        ,"fvts-with-lanes"        : (length lane-fvts)
        ,"lane-disagreements"     : lane-disagreements
        ,"link-rows-total"        : (length link-rows)
        ,"link-rows-enabled"      : (length links-on)
        ,"fvts-with-members"      : (length link-fvts)
        ,"entity-disagreements"   : entity-disagreements
        ,"verdict"               : (if (and (= 0 (length lane-disagreements))
                                            (= 0 (length entity-disagreements)))
                                       "OK -- both SHORT indexes match their LONG tables for every FVT"
                                       "STOP -- an index is incomplete; do not let this round settle")}
    )
)
