;; ===========================================================================================
;; OURONET DEPLOY -- ROUND V44, file 99a
;; CREATE THE THREE NEW TABLES.  *** RUN AFTER TRANSACTION 11, BEFORE 99b. ***
;; ===========================================================================================
;; NOT A MODULE DEPLOY, and NOT A PAYLOAD TRANSACTION. Three `create-table` forms, nothing
;; else. No `(read-msg ...)`, no `data` key, no namespace form -- every name below is fully
;; qualified, so there is nothing for a manifest to supply.
;;
;; SIGNING: the Ouronet ADMIN keyset. `create-table` is module-admin gated in Pact, so this is
;; the governance signature, and it is the ONLY thing in this round that needs it.
;;
;; AND THE SIGNATURE ALONE IS NOT ENOUGH -- `(acquire-module-admin ouronet-ns.RPS)` must be
;; CALLED, as the first form. ADDED 2026-11-25 by the owner at send time, because this file
;; shipped without it. In Pact 5 module admin is no longer granted implicitly by holding the
;; governance keyset: it is acquired explicitly, once, and then holds for the rest of the
;; transaction. Signing correctly and omitting the call fails exactly like not signing at all,
;; which is what makes the omission expensive to diagnose.
;;
;; WHY IT IS SEPARATE FROM THE BACKFILL -- two reasons, and the second is the one that matters.
;;
;;   1] PAYLOAD. 99b takes `(read-string "patron")`. Bundled, every transaction in a chained
;;      manifest would carry a data key that only the last form reads.
;;
;;   2] A WRONG FVT ID WOULD BLOCK THE TABLES. A Pact transaction is atomic, so a single stale
;;      or mistyped aggregator id in the backfill list aborts the WHOLE form -- and with the
;;      two bundled, the three tables would not be created either. The feature would then be
;;      blocked on a typo in a list that is only a convenience. Tables first, independently.
;;
;;   And a third that is structural rather than operational: `create-table` needs module admin
;;   while `CC_RecomputeMemberCounts` is PERMISSIONLESS BY DESIGN. Bundling them would make the
;;   permissionless repair reachable only by the admin key, which is the opposite of the point.
;;
;; WHY IT IS NEEDED AT ALL. `_deploybundle.py` strips `create-table` for a module that already
;; exists on chain -- correct, because re-running one aborts with "table already exists" and
;; would take the whole transaction down. RPS already exists, so transaction 04 upgrades it
;; WITHOUT creating the three tables the farm-template work added. The first call that touches
;; one would then abort with "Table ouronet-ns.RPS_FVT|T|FarmTemplate not found".
;;
;; `_livetables.py --check` refuses the round until these are shipped. That check exists
;; because round V1 suppressed EIGHT create-tables for tables that did not exist, three of them
;; SWPT's path cache -- which `SWPI::URC_TokenDollarPrice` reads, so every token price on the
;; True Fungibles and Orto Fungibles pages went blank. A missing-table error is not catchable,
;; so the read failed outright rather than degrading.
;;
;; RUN IT AFTER THE MODULE DEPLOYS, not before: the tables belong to RPS as transaction 04
;; redeploys it. Creating them earlier attaches them to the old module.
;; ===========================================================================================

;;ONE acquire for all three: module admin is acquired per MODULE, not per table, and it stays
;;granted for the remainder of the transaction.
(acquire-module-admin ouronet-ns.RPS)

(create-table ouronet-ns.RPS.FVT|T|FarmTemplate)
(create-table ouronet-ns.RPS.FVT|T|PendingMember)
(create-table ouronet-ns.RPS.FVT|T|MemberCounts)
