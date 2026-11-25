;; ============================================================================================
;;  PureV41 / 12 — THE BACKFILL FOR `dsa-unit-score`
;; ============================================================================================
;;
;; NOT A MODULE DEPLOY. One row sweep over `FVT|T|RewardAggregate`.
;;
;; RUN THIS AFTER TRANSACTIONS 01..11. It may be run at ANY time thereafter, and more than once.
;;
;; --------------------------------------------------------------------------------------------
;;  THIS ONE IS NOT COSMETIC, AND IT IS THE POINT OF THE WHOLE ROUND
;; --------------------------------------------------------------------------------------------
;; `URC_MemberEffectiveCapture` now derives the inject numerator as floor(Q / unit-score) when
;; the oracle is off. `unit-score` is read from the mirror this transaction writes. Unrepaired,
;; the mirror reads 0, the function returns 0.0 on its `(<= unit 0)` guard, and the vault goes on
;; dividing by nothing — exactly the state the round exists to end.
;;
;; So: transactions 01..11 do not finish the job. This one does.
;;
;; `UR_FVT|DsaUnitScore` is `contains`-guarded, so every READ is correct before this runs — it
;; answers 0, which is the right answer for the thirteen aggregators that are not delegation
;; vaults and the wrong-but-safe one for the fourteenth.
;;
;; --------------------------------------------------------------------------------------------
;;  IT ASKS BEFORE IT WRITES, AND IT DERIVES RATHER THAN HARDCODES
;; --------------------------------------------------------------------------------------------
;;     (= {} (read <table> <key> ["<field>"]))   is `true` for an EXISTING row that LACKS the
;;                                               field, and does not abort
;;
;; — proven on chain by `Deploy/PureV28/01_deploy_THEN_fixup_blessing-link.pact`.
;;
;; STEP 2 reads each delegation vault's unit score FROM ITS OWN TEMPLATE. No vault id and no
;; number is written into this file, so it cannot pin a vault to a unit score it was not defined
;; with, and it stays correct if another vault is defined between cutting this round and sending
;; it. That matters more here than it did for the family pin: a wrong family makes a lane
;; refusable, a wrong unit score silently mis-prices every injection for the life of the vault.
;;
;; --------------------------------------------------------------------------------------------
;;  WHAT IT WRITES
;; --------------------------------------------------------------------------------------------
;;   STEP 1   every FVT|T|RewardAggregate row with no `dsa-unit-score`  ->  0
;;            rows that already have one                                ->  UNTOUCHED
;;   STEP 2   every FVT carrying a DSA|T|Template -> that template's own `unit-score`
;;
;; SIGNING — the namespace keyset AND the Demiurgoi keyset, as the deploy transactions.
;; `update` under module governance needs the admin ACQUIRED, not merely signed for.
;; ============================================================================================

(namespace "ouronet-ns")

;; --- 1. every aggregator that predates the mirror becomes an explicit NON-delegation vault ---
(acquire-module-admin ouronet-ns.RPS)
(map
  (lambda (k:string)
    (if (= {} (read ouronet-ns.RPS.FVT|T|RewardAggregate k ["dsa-unit-score"]))
        (update ouronet-ns.RPS.FVT|T|RewardAggregate k { "dsa-unit-score" : 0 })
        (format "{} already carries dsa-unit-score -- left untouched" [k])))
  (keys ouronet-ns.RPS.FVT|T|RewardAggregate))

;; --- 2. ...and every ACTUAL delegation vault gets the unit score it was DEFINED with ---------
(acquire-module-admin ouronet-ns.AQP-DSA)
(map
  (lambda (fvt:string)
    (let ((unit:integer (ouronet-ns.AQP-DSA.UR_DSA-TMP|UnitScore fvt)))
      ;; A TEMPLATE WITH A NON-POSITIVE UNIT SCORE CANNOT EXIST -- `DSA|C>DEFINE-VAULT` enforces
      ;; `unit-score > 0`. Asserting it here rather than trusting it: this value becomes a
      ;; DIVISOR, and a 0 reaching the mirror would restore the exact bug this round removes.
      (enforce (> unit 0)
        (format "{} has a DSA template with unit-score {} -- refusing to mirror a non-positive divisor"
          [fvt unit]))
      (update ouronet-ns.RPS.FVT|T|RewardAggregate fvt { "dsa-unit-score" : unit })))
  (keys ouronet-ns.AQP-DSA.DSA|T|Template))
