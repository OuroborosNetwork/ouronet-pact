;; ===========================================================================================
;; OURONET -- CREATE THE TWO VESTAMINTER TABLES.  *** RUN THIS SECOND, after 01. ***
;; ===========================================================================================
;; NOT A MODULE DEPLOY. Two `create-table` forms and one admin acquisition. Hand-written for
;; the exact reason `Deploy/PureV48/02_MANUAL_create-ouro-emission-tables.pact` and
;; `Deploy/PureV51/02_MANUAL_create-ignis-distribution-tables.pact` both were: the planner
;; CANNOT emit this.
;;
;; WHY THE PLANNER CANNOT. In upgrade mode it comments out every `create-table` in a module it
;; believes is already live -- which is correct for P|T, P|MT, OuroEmission,
;; OuroEmission|Cursor, IgnisDistribution/Cursor/Config and VestaForge|Config, and WRONG for
;; the two tables DispenserV9 adds. Confirmed in `Deploy/PureV53/01_deploy.pact` itself: all
;; TEN create-table forms are commented out, including VestaEmission/VestaEmission|Cursor,
;; which have never existed on chain.
;;
;; ORDER IS NOT OPTIONAL, AND THE SECOND HALF IS STRICTER THAN IT LOOKS.
;;   AFTER the module: these forms name `ouronet-ns.DSP.VestaEmission`, which does not
;;   resolve until DispenserV9 is on chain.
;;   BEFORE THE CRONOTON IS REGISTERED -- not merely before block 800,000. The record
;;   short-circuits out above the cursor read while below genesis, so a pre-genesis firing
;;   touches no table; but the moment block 800,000 passes, EVERY firing reads the cursor. A
;;   missing table is not a catchable error, so the first firing after genesis would abort
;;   outright. Run it right after 01 and the question never arises.
;;
;; SIGNING -- the namespace keyset AND the Demiurgoi keyset. `create-table` enforces the
;; owning module's admin, which `acquire-module-admin` grants for the forms that follow.
;;
;; IF EITHER FORM ABORTS with "table already exists", that table was created between this
;; file being written and being sent. Delete that line and re-send the rest; nothing else
;; changes.
;;
;; AFTERWARDS, prove it rather than assume it:
;;     python3 REPL/tools/_livetables.py --probe     ;; records both as EXISTING
;;     python3 REPL/tools/_livetables.py --check     ;; must report 0 unverified
;; ===========================================================================================

(namespace "ouronet-ns")

(acquire-module-admin ouronet-ns.DSP)

;; The append-only daily VESTA emission ledger -- one row per day-bracket, keyed by day
;; number. Carries the amount minted and the day's legs as a `legs` list of
;; VestaEmissionLeg|Schema -- kind, token, final amount, target, executed. FOUR legs before
;; UnityVault's own genesis (block 1,000,000), FIVE from it onward -- the only ledger in this
;; module whose row shape changes day to day.
(create-table ouronet-ns.DSP.VestaEmission)

;; The two-field cursor: the highest day already RECORDED, and the highest day fully
;; SETTLED. Without it every record would have to scan the ledger to learn what is due, and
;; that scan grows by one row a day forever. `DSP.URC_VestaEmissionFirstUnsettled` is how the
;; cronoton reads the gap between the two.
(create-table ouronet-ns.DSP.VestaEmission|Cursor)
