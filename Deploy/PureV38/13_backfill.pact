;; ============================================================================================
;;  PureV38 / 13 — THE BACKFILL FOR THE NEW COLUMNS
;; ============================================================================================
;;
;; NOT A MODULE DEPLOY. Two row sweeps -- a data repair that no module definition describes and
;; no generator can emit.
;;
;; RUN THIS AFTER TRANSACTIONS 01..12. It may be run at ANY time thereafter, and more than once.
;;
;; --------------------------------------------------------------------------------------------
;;  WHAT IT REPAIRS, AND WHY A DEFAULTING READER IS NOT ENOUGH
;; --------------------------------------------------------------------------------------------
;; `AQP|T|Pool` gained delegation-fvt / delegation-operator / delegation-floor and
;; `DSA|T|Agency` gained closed / display-name. Existing rows carry NO SUCH FIELD, and
;; `with-default-read` defaults an absent ROW, not an absent FIELD -- the trap CLAUDE.md records.
;;
;; Every reader added this round is written with `with-default-read` precisely so the system is
;; correct BEFORE this transaction runs. So why run it at all? Because a defaulting reader
;; protects READS and nothing else: the first `update` that touches one of these rows writes a
;; partial object into a row the schema says has more fields, and a later full-row `read` --
;; which several `UR_` readers do -- then fails on a row that looked fine for weeks. The backfill
;; makes the stored shape match the declared shape, which is the only state in which those two
;; classes of reader agree.
;;
;; --------------------------------------------------------------------------------------------
;;  IT ASKS BEFORE IT WRITES, AND THAT IS NOT A TIDINESS POINT
;; --------------------------------------------------------------------------------------------
;; The first version wrote BAR / BAR / 0.0 over EVERY pool row unconditionally, and carried the
;; header line "RUN THIS BEFORE ANY AGENCY IS OPENED" to make that safe. Read what that line was
;; actually admitting: run a second time after one agency exists and the sweep ERASES its
;; operator, its delegation-fvt and its floor -- leaving a pool whose governor silently reverts
;; to the ASSET OWNER while the agency still holds staked collateral, and an operator whose
;; locked half-unit is no longer guarded by any floor. The same shape zeroes `closed` on every
;; wound-down agency, re-opening it without reopening it. A deploy step whose safety depends on
;; the operator remembering an ordering is a deploy step with a loaded gun in it.
;;
;;     (= {} (read <table> <key> ["<field>"]))   is `true` for an EXISTING row that LACKS the
;;                                               field, and does not abort
;;
;; -- proven on chain by `Deploy/PureV28/01_deploy_THEN_fixup_blessing-link.pact`, which records
;; the read it used to establish it. So presence is ASKED, the ordering constraint is gone, and
;; idempotence is a property of the code rather than of the operator's memory.
;;
;; ONE FIELD IS TESTED PER TABLE because all three pool columns (and both agency columns) were
;; added by the SAME schema change: a row either predates that change and has none of them, or
;; postdates it and has all. Testing each separately would imply a state that cannot exist.
;;
;; --------------------------------------------------------------------------------------------
;;  WHAT IT WRITES
;; --------------------------------------------------------------------------------------------
;;   AQP|T|Pool,  no `delegation-operator`  ->  BAR / BAR / 0.0  ("not a delegation pool")
;;   AQP|T|Pool,  already has one           ->  UNTOUCHED
;;   DSA|T|Agency, no `closed`              ->  false / BAR      (open, label from the triplet)
;;   DSA|T|Agency, already has one          ->  UNTOUCHED
;;
;; BAR / BAR / 0.0 is exactly what the new readers already default to, so for a pre-existing
;; pool this writes the CURRENT TRUTH down rather than changing anything. `closed false` is the
;; truth for every agency admitted before this round -- the field did not exist and none of them
;; has been wound down. `display-name` BAR means "derive the label from the triplet's rung stem",
;; which is what the UI already did on its own.
;;
;; SIGNING — the namespace keyset AND the Demiurgoi keyset, as transaction 12. `update` under
;; module governance needs the admin ACQUIRED, not merely signed for.
;;
;; EXECUTED, NOT JUST REVIEWED: `Kursan/dsa-two-agencies.repl` <<2A-28>>..<<2A-31>> loads THIS
;; FILE twice against a chain holding a real delegation pool, a reopened agency and ordinary
;; pools, and asserts that the delegation state survives both passes.
;; ============================================================================================

(namespace "ouronet-ns")

;; --- 1. every pool that predates the delegation columns becomes an explicit ORDINARY pool ----
(acquire-module-admin ouronet-ns.AQP-POOL)
(let ((bar:string (ouronet-ns.AQP-POOL.CT_Bar)))
  (map
    (lambda (k:string)
      (if (= {} (read ouronet-ns.AQP-POOL.AQP|T|Pool k ["delegation-operator"]))
          (update ouronet-ns.AQP-POOL.AQP|T|Pool k
            { "delegation-fvt"      : bar
            , "delegation-operator" : bar
            , "delegation-floor"    : 0.0 })
          (format "{} already carries the delegation columns -- left untouched" [k])))
    (keys ouronet-ns.AQP-POOL.AQP|T|Pool)))

;; --- 2. every agency that predates `closed` becomes explicitly OPEN and unnamed --------------
(acquire-module-admin ouronet-ns.AQP-DSA)
(let ((bar:string (ouronet-ns.AQP-DSA.CT_Bar)))
  (map
    (lambda (k:string)
      (if (= {} (read ouronet-ns.AQP-DSA.DSA|T|Agency k ["closed"]))
          (update ouronet-ns.AQP-DSA.DSA|T|Agency k
            { "closed"       : false
            , "display-name" : bar })
          (format "{} already carries closed/display-name -- left untouched" [k])))
    (keys ouronet-ns.AQP-DSA.DSA|T|Agency)))
