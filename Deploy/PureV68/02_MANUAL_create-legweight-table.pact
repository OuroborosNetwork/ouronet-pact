;; ---------------------------------------------------------------------------
;; PureV68 · STEP 2 · CREATE THE LEG-WEIGHT MIRROR TABLE
;;
;; One form. It exists as its own transaction because it HAS to, not for tidiness.
;;
;; WHY IT CANNOT RIDE IN 01_deploy.pact. `_deploybundle.py` suppresses `create-table`
;; per MODULE, not per table: RPS is a live module, so every one of its eighteen
;; `create-table` forms is commented out of an upgrade transaction -- correct for the
;; seventeen that already exist, and fatal for the one that does not. Un-suppressing
;; RPS would re-emit all eighteen and abort the deploy on the first table that exists.
;; Precedent: `AQP-FVT.FVT|T|FarmTemplateBoost`, V51, which took the same separate file
;; for the same reason and says so in its round entry.
;;
;; ORDER MATTERS: AFTER 01_deploy.pact, BEFORE 03_MANUAL. The table is declared by the
;; new RPS, so it cannot be created before that module is on chain; and 03_MANUAL writes
;; 729 rows into it, so it cannot be skipped either.
;;
;; IS IT SAFE TO RUN TWICE? No -- `create-table` aborts if the table exists. That is the
;; desired behaviour: a second run should fail loudly rather than appear to succeed. If
;; it aborts with "table already exists", the step is DONE; move on to 03.
;;
;; WHAT HAPPENS IF YOU SKIP IT. Nothing visible, for a while. Every reader of the mirror
;; is `with-default-read` and answers CT_WEIGHT_UNMIRRORED for a missing row, so the
;; classifier simply books nothing and the counters stay frozen at today's wrong values.
;; The system does not break; it silently stops healing. `00_VERIFY` reports it as every
;; leg unmirrored.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

(create-table ouronet-ns.RPS.FVT|T|RPS|LegWeight)
