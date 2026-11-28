;; ===========================================================================================
;; OURONET -- CREATE THE TWO OURO EMISSION TABLES.  *** RUN THIS SECOND, after 01. ***
;; ===========================================================================================
;; NOT A MODULE DEPLOY. Two `create-table` forms and one admin acquisition. Hand-written for
;; the reason `Deploy/PureV2/15_deploy.pact` was: the planner CANNOT emit this.
;;
;; WHY THE PLANNER CANNOT. In upgrade mode it comments out every `create-table` in a module it
;; believes is already live -- which is correct for P|T and P|MT and WRONG for the two tables
;; DispenserV4 adds. Its only lever is a per-FILE "new" flag, and flipping that for DSP would
;; re-emit all four, aborting the transaction on the two that already exist. So the new tables
;; ship separately. `REPL/tools/_livetables.py --check` is what forces this to be noticed: it
;; reported both as UNVERIFIED -- "its create-table is suppressed and no probe covers it" --
;; which is the same guard that exists because round V1 shipped eight suppressed create-tables
;; for tables that did not exist and took every token price on the UI down with them.
;;
;; ORDER IS NOT OPTIONAL, AND THE SECOND HALF IS STRICTER THAN IT LOOKS.
;;   AFTER the module: these forms name `ouronet-ns.DSP.OuroEmission`, which does not resolve
;;   until DispenserV4 is on chain.
;;   BEFORE THE CRONOTON IS REGISTERED -- not merely before block 800,000. The mint short-
;;   circuits out above the cursor read while below genesis, so a pre-genesis firing touches no
;;   table; but the moment block 800,000 passes, EVERY firing reads the cursor. A missing table
;;   is not a catchable error, so the first firing after genesis would abort outright.
;; Run it right after 01 and the question never arises.
;;
;; SIGNING -- the namespace keyset AND the Demiurgoi keyset. `create-table` enforces the owning
;; module's admin, which `acquire-module-admin` grants for the forms that follow.
;;
;; IF EITHER FORM ABORTS with "table already exists", that table was created between this file
;; being written and being sent. Delete that line and re-send the rest; nothing else changes.
;;
;; AFTERWARDS, prove it rather than assume it:
;;     python3 REPL/tools/_livetables.py --probe     ;; records both as EXISTING
;;     python3 REPL/tools/_livetables.py --check     ;; must report 0 unverified
;; ===========================================================================================

(namespace "ouronet-ns")

(acquire-module-admin ouronet-ns.DSP)

;; The append-only daily emission ledger -- one row per day, keyed by day number. Carries the
;; mint (block, ceiling, supply-before, amount, on-time) AND the day's SEVEN distribution
;; legs as a `legs` list of EmissionLeg|Schema -- kind, token, final amount, target, executed.
;; The amounts are final: the two AURYN legs are already coiled when the row is written, so
;; nothing downstream converts anything. Both tables are NEW in this round, so there is no row
;; migration to do -- the first row written already has the current shape.
(create-table ouronet-ns.DSP.OuroEmission)

;; The two-field cursor: the highest day already MINTED, and the highest day fully
;; DISTRIBUTED. Without it every mint would have to scan the ledger to learn what is due, and
;; that scan grows by one row a day forever. The gap between the two fields is the outstanding
;; distribution debt, and `DSP.URC_OuroEmissionFirstUnsettled` is how the cronoton reads it.
(create-table ouronet-ns.DSP.OuroEmission|Cursor)
