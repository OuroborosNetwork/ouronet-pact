;; ===========================================================================================
;;  PureV60 / 06 — CREATE THE ONE NEW TABLE: AQP-DSA.DSA|T|AgencyAdmin
;; ===========================================================================================
;;  RUN THIS AFTER TRANSACTION 01 (which deploys AQP-DSA) AND BEFORE 07 (the backfill).
;; ===========================================================================================
;;
;; NOT A MODULE DEPLOY. One `create-table` form and the admin grant it needs.
;;
;; -------------------------------------------------------------------------------------------
;;  WHY A STANDALONE create-table AND NOT JUST THE MODULE DEPLOY
;; -------------------------------------------------------------------------------------------
;; `_deploybundle.py` decides per module whether a round is a FIRST deploy or an UPGRADE. An
;; upgrade must not re-run `create-table` -- doing so aborts the whole transaction -- so in
;; upgrade mode it emits every one of them COMMENTED OUT. `AQP-DSA` is an upgrade in this round,
;; so transaction 01 carries
;;
;;     ;; (create-table DSA|T|AgencyAdmin)
;;
;; and seven other suppressed siblings. Seven of those are right: those tables exist. THIS ONE
;; IS NEW IN THIS ROUND, so leaving it suppressed would deploy a module that declares a table
;; the chain does not have.
;;
;; AND THAT FAILS LOUDLY BUT LATE. A missing-table error is NOT catchable in Pact -- `try` does
;; not stop it -- so the first read of `DSA|T|AgencyAdmin` would abort the whole transaction
;; rather than degrading. `URC_AgencyDisplayName` is on the agency-list render path, so the
;; symptom would be every delegated screen going blank, not one field being empty. This is the
;; exact defect class `REPL/tools/_livetables.py` was written for after eight tables shipped
;; suppressed-but-absent in round V1 and took every token price down with them.
;;
;; THE GATE CANNOT CATCH IT BY TESTING, which is why the tool asks the chain instead: every REPL
;; fixture loads modules in GENESIS mode, where every `create-table` runs, so the table always
;; exists in test and the read is always healthy there. `_livetables.py --check` is fatal in the
;; gate and required this table to be either probed-as-existing or named in its SHIPPING queue
;; against the file that creates it -- which is this file.
;;
;; WHY THE PROBE SAID "inconclusive" RATHER THAN "missing". `exists_on_chain` distinguishes
;; "table not found" from success, but the DEPLOYED `AQP-DSA` does not declare this table at all,
;; so the chain answers "has no such member" -- which is neither. That is structural, not a gap:
;; a table new in a pending round cannot be probed until the module that declares it is live.
;; The evidence is this file; the queue entry reports itself STALE the first time a later probe
;; finds the table, so it cannot rot into a permanent waiver.
;;
;; -------------------------------------------------------------------------------------------
;;  acquire-module-admin -- WHY THIS IS HERE
;; -------------------------------------------------------------------------------------------
;; `create-table` is a top-level form that needs the OWNING MODULE's admin capability, not a
;; place in that module's body. Inside a module deploy the admin is implicit; a bare top-level
;; call needs the grant made explicit. `acquire-module-admin` still ENFORCES `AQP-DSA`'s
;; governance -- it is not a bypass, it is the grant the enforcement expects.
;;
;; SIGNING — the namespace keyset AND the Demiurgoi keyset, as the deploy transactions.
;;
;; IF THIS ABORTS WITH "table already exists", the table was created between cutting this round
;; and sending it. That is harmless: drop this transaction and carry on to 07. Do NOT drop 07.
;; ===========================================================================================

(namespace "ouronet-ns")

(acquire-module-admin ouronet-ns.AQP-DSA)
(create-table ouronet-ns.AQP-DSA.DSA|T|AgencyAdmin)
