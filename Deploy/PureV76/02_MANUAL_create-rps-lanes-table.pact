;; ---------------------------------------------------------------------------
;; PureV76 · STEP 2 · CREATE THE SHORT LANE-INDEX TABLE
;;
;; One form, and it exists as its own transaction because it HAS to.
;;
;; WHY IT CANNOT RIDE IN THE MODULE TRANSACTION. `_deploybundle.py` suppresses
;; `create-table` per MODULE, not per table. RPS is live, so every one of its
;; `create-table` forms is emitted COMMENTED OUT -- correct for the twenty that
;; already exist, and fatal for the one that does not. Un-suppressing RPS would
;; re-emit all of them and abort the deploy on the first table that exists.
;;
;; Verified rather than assumed, against mainnet 2026-12-21:
;;     (describe-table ouronet-ns.RPS.FVT|T|RPS|Global)  -> "EXISTS"      102 gas
;;     (describe-table ouronet-ns.RPS.FVT|T|RPS|Lanes)   -> "has no such member"
;; and in the emitted round:
;;     Deploy/1_Pure/11_deploy.pact:5620   ;; (create-table FVT|T|RPS|Lanes)
;;
;; PRECEDENT, TWICE: `RPS.FVT|T|RPS|LegWeight` (V68) and
;; `AQP-FVT.FVT|T|FarmTemplateBoost` (V51) took this same separate file for this
;; same reason. This is a known shape, not a special case.
;;
;; ORDER MATTERS: AFTER the RPS upgrade, BEFORE any lane write. The table is
;; declared by the NEW RPS, so it cannot be created until that module is on
;; chain; and the backfill writes into it, so it cannot be skipped either.
;;
;; IS IT SAFE TO RUN TWICE? No -- `create-table` aborts if the table exists, and
;; that is the DESIRED behaviour: a second run should fail loudly rather than
;; appear to succeed. If it aborts with "table already exists", this step is
;; DONE; move on to the backfill.
;;
;; WHAT HAPPENS IF YOU SKIP IT, and this is the dangerous part -- NOTHING, AT
;; DEPLOY TIME. The round installs cleanly. The first failure is the first WRITE,
;; i.e. the first time anyone adds or toggles a reward lane, long after whoever
;; sent the round has moved on. This is the shape that took eight tables uncreated
;; in round V1 and, through SWPT|PathCache, took every token price off two pages.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

(create-table ouronet-ns.RPS.FVT|T|RPS|Lanes)
