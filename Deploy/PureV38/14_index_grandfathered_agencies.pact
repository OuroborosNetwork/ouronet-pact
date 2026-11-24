;; ============================================================================================
;;  PureV38 / 14 — INDEX THE AGENCIES THAT PREDATE THE INDEX
;; ============================================================================================
;;
;; NOT A MODULE DEPLOY. One insert per pre-existing agency.
;;
;; RUN THIS AFTER TRANSACTION 12, ONCE. Idempotent, so a repeat is safe.
;;
;; --------------------------------------------------------------------------------------------
;;  WHY IT IS NEEDED, AND WHY TRANSACTION 13 DID NOT COVER IT
;; --------------------------------------------------------------------------------------------
;; Transaction 13 backfills COLUMNS onto rows that already exist. This is the other kind of
;; migration and the one easy to miss: a whole TABLE that is empty on day one and whose emptiness
;; is indistinguishable from "no agency has ever been opened".
;;
;; `DSA|T|OperatorAgency` is written only by `C_AdmitAgency`, so every agency admitted BEFORE
;; this round has no row in it. Measured on mainnet after PureV38 landed: 1 agency
;; (`AncientHoldings` on `CustodiansVault`), 0 index rows. Three consequences, and the middle
;; one is the reason this file exists rather than being a tidy-up:
;;
;;   1. THE ANTI-RESPAWN CAP DOES NOT BIND THEM. `URC_DsaOperatorHasAgency` reads this table, so
;;      the operator of a grandfathered agency may open a SECOND one on the same vault -- exactly
;;      the zero-cost path `DSA|OperatorAgency`'s own doc says it removes.
;;   2. THEY CANNOT BE CLOSED OR REOPENED FROM THE UI. The agency screen asks this table which
;;      agency is yours; with no row it answers "none", offers "open your own agency", and the
;;      operator of a live agency is left with no wind-down control at all. That is a working
;;      agency with a missing exit, which is worse than a missing feature.
;;   3. `CC_ReopenAgency` reads `UR_DSA-OPA|PoolId` for the pool to re-stamp. Absent, that is BAR
;;      and `UR_AQP|PoolAssetId` fails on it -- so reopen could not work even if offered.
;;
;; --------------------------------------------------------------------------------------------
;;  EVERYTHING IS DERIVED FROM THE CHAIN, NOT PASTED
;; --------------------------------------------------------------------------------------------
;; `DSA|Agency` carries `fvt-id`, `score-entity-id` and `operator-konto` as select-key columns,
;; so the sweep needs no key parsing -- which matters, because the row KEY is
;; `<fvt-id>|T|<bronze>|<silver>|<golden>` and splitting it on BAR would cut the triplet into
;; three pieces. The pool comes from `O-UI-FIFTEEN::URC_15|AgencyPool`, which resolves it off the
;; triplet's BRONZE rung's `UR_SCR|ScoreAqpoolLink` -- a triplet carries no pool link of its own.
;;
;; IT ASKS BEFORE IT WRITES, twice, and for two different reasons:
;;
;;   `URC_DsaOperatorHasAgency`  -> already indexed: skip. This is what makes a re-run a no-op,
;;                                 and also what stops it fighting with `C_AdmitAgency`, which
;;                                 writes the same row via `insert` and would abort.
;;   pool resolves to ""         -> SKIP AND SAY SO. An agency whose rungs are not employed by
;;                                 any pool has no pool to record, and writing BAR or "" would
;;                                 put a value in the reuse index that a later reopen would
;;                                 dereference. An un-indexed agency is a missing control; an
;;                                 index pointing at nothing is a failed transaction in front of
;;                                 an operator who did nothing wrong.
;;
;; --------------------------------------------------------------------------------------------
;;  ONE THING THIS DOES NOT FIX, STATED BECAUSE IT WILL LOOK LIKE A BUG LATER
;; --------------------------------------------------------------------------------------------
;; A grandfathered agency may share the VAULT OWNER'S OWN pool, because it predates the
;; one-pool-per-agency rule -- `AncientHoldings` sits in `CustodiansPool`, the vault's main
;; acquisition pool. Indexing it is correct and is what `CC_ReopenAgency` needs. But a reopen
;; would then stamp a delegation FLOOR on that shared pool, constraining the vault owner's own
;; position in it. That is a property of an agency opened before the rule existed, not of this
;; repair, and it cannot be repaired here: moving an agency to its own pool would mean
;; re-pointing an `fvt-link`, which is written once and never re-pointed.
;;
;; SIGNING -- the namespace keyset AND the Demiurgoi keyset. `insert` into a module table needs
;; that module's admin ACQUIRED, not merely signed for.
;; ============================================================================================

(namespace "ouronet-ns")

(acquire-module-admin ouronet-ns.AQP-DSA)
(map
  (lambda (k:string)
    (let* ((row:object (read ouronet-ns.AQP-DSA.DSA|T|Agency k
                          ["fvt-id" "score-entity-id" "operator-konto"]))
           (v:string    (at "fvt-id" row))
           (trip:string (at "score-entity-id" row))
           (op:string   (at "operator-konto" row))
           (pool:string (ouronet-ns.O-UI-FIFTEEN.URC_15|AgencyPool trip)))
      (if (ouronet-ns.AQP-DSA.URC_DsaOperatorHasAgency v op)
          (format "{} on {} is already indexed -- left untouched" [op v])
          (if (= pool "")
              (format "{} on {} has no pool employing its rungs -- NOT indexed" [trip v])
              (insert ouronet-ns.AQP-DSA.DSA|T|OperatorAgency
                (ouronet-ns.AQP-DSA.UCk_OperatorAgency v op)
                { "score-entity-id" : trip
                , "pool-id"         : pool
                , "fvt-id"          : v
                , "operator-konto"  : op })))))
  (keys ouronet-ns.AQP-DSA.DSA|T|Agency))
