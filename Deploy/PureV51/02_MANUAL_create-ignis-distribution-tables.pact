;; ===========================================================================================
;; OURONET -- CREATE THE THREE IGNISDISTRIBUTOR TABLES.  *** RUN THIS SECOND, after 01. ***
;; ===========================================================================================
;; NOT A MODULE DEPLOY. Three `create-table` forms and one admin acquisition. Hand-written for
;; the exact reason `Deploy/PureV48/02_MANUAL_create-ouro-emission-tables.pact` was: the
;; planner CANNOT emit this.
;;
;; WHY THE PLANNER CANNOT. In upgrade mode it comments out every `create-table` in a module it
;; believes is already live -- which is correct for P|T, P|MT, OuroEmission and
;; OuroEmission|Cursor and WRONG for the three tables DispenserV7 adds. Confirmed in
;; `Deploy/PureV51/01_deploy.pact` itself: all SEVEN create-table forms are commented out,
;; including IgnisDistribution/IgnisDistribution|Cursor/IgnisDistribution|Config, which have
;; never existed on chain. So the three new tables ship separately, same as PureV48's two did.
;;
;; ORDER IS NOT OPTIONAL, AND THE SECOND HALF IS STRICTER THAN IT LOOKS.
;;   AFTER the module: these forms name `ouronet-ns.DSP.IgnisDistribution`, which does not
;;   resolve until DispenserV7 is on chain.
;;   BEFORE THE CRONOTON IS REGISTERED -- not merely before block 800,000. The record
;;   short-circuits out above the cursor read while below genesis, so a pre-genesis firing
;;   touches no table; but the moment block 800,000 passes, EVERY firing reads the cursor and
;;   the config row. A missing table or an absent config row is not a catchable error, so the
;;   first firing after genesis would abort outright. Run this AND 03 right after 01 and the
;;   question never arises.
;;
;; SIGNING -- the namespace keyset AND the Demiurgoi keyset. `create-table` enforces the
;; owning module's admin, which `acquire-module-admin` grants for the forms that follow.
;;
;; IF ANY FORM ABORTS with "table already exists", that table was created between this file
;; being written and being sent. Delete that line and re-send the rest; nothing else changes.
;;
;; AFTERWARDS, prove it rather than assume it:
;;     python3 REPL/tools/_livetables.py --probe     ;; records all three as EXISTING
;;     python3 REPL/tools/_livetables.py --check     ;; must report 0 unverified
;; ===========================================================================================

(namespace "ouronet-ns")

(acquire-module-admin ouronet-ns.DSP)

;; The append-only daily Ignis distribution ledger -- one row per day-bracket, keyed by day
;; number. Carries the balance observed, the (possibly capped) amount actually distributed,
;; and the day's SIX distribution legs as a `legs` list of IgnisDistributionLeg|Schema --
;; kind, token, final amount, target, executed. The amounts are final the instant the row is
;; written; nothing downstream re-derives them from a moving balance.
(create-table ouronet-ns.DSP.IgnisDistribution)

;; The two-field cursor: the highest day already RECORDED, and the highest day fully SETTLED.
;; Without it every record would have to scan the ledger to learn what is due, and that scan
;; grows by one row a day forever. `DSP.URC_IgnisDistributionFirstUnsettled` is how the
;; cronoton reads the gap between the two.
(create-table ouronet-ns.DSP.IgnisDistribution|Cursor)

;; The owner-settable floor/ceiling, ONE row, keyed "config" -- a table rather than constants
;; so either limit can be nudged later without a redeploy. Seeded by 03 in this same round.
(create-table ouronet-ns.DSP.IgnisDistribution|Config)
