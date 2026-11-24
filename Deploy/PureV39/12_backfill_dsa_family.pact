;; ============================================================================================
;;  PureV39 / 12 — THE BACKFILL FOR `dsa-family-id`
;; ============================================================================================
;;
;; NOT A MODULE DEPLOY. One row sweep over `FVT|T|RewardAggregate` -- a data repair that no
;; module definition describes and no generator can emit.
;;
;; RUN THIS AFTER TRANSACTIONS 01..11. It may be run at ANY time thereafter, and more than once.
;;
;; --------------------------------------------------------------------------------------------
;;  WHY IT IS NEEDED AT ALL, GIVEN THE READER DEFAULTS
;; --------------------------------------------------------------------------------------------
;; `FVT|RewardAggregate` gained ONE field this round: `dsa-family-id`, the DSA lane pin. Existing
;; rows carry no such field, and `with-default-read` defaults an absent ROW, not an absent FIELD
;; -- the trap CLAUDE.md records. `UR_FVT|DsaFamilyId` is defaulting, so every READ is correct
;; before this runs, and an un-backfilled aggregator simply answers BAR = "not a delegation
;; vault". For 13 of the 14 live aggregators that is the right answer and this sweep only writes
;; the current truth down.
;;
;; THE 14TH IS WHY IT IS NOT COSMETIC. `CustodiansVault` IS a delegation vault with a
;; MULTIPLET_BASE OURO ladder. Left at BAR it reads as "not a delegation vault", the pin is
;; silent, and `UEV_AddRewardLinkContext` would admit a SECOND reward lane on a DIFFERENT
;; multiplet family -- the precise mixing this round exists to prevent, on the one vault that
;; has agencies in it. The guard would be installed and inert, which is worse than absent
;; because everything would report that it is there.
;;
;; And the partial-write hazard applies as it did in V38: the first `update` touching one of
;; these rows writes a partial object into a row the schema says has one more field, and a later
;; full-row `read` -- which `UR_FVT|RewardAggregate` does -- then fails on a row that looked fine
;; for weeks.
;;
;; --------------------------------------------------------------------------------------------
;;  IT ASKS BEFORE IT WRITES
;; --------------------------------------------------------------------------------------------
;;     (= {} (read <table> <key> ["<field>"]))   is `true` for an EXISTING row that LACKS the
;;                                               field, and does not abort
;;
;; -- proven on chain by `Deploy/PureV28/01_deploy_THEN_fixup_blessing-link.pact`. So a re-run is
;; a no-op on step 1, and step 2 is idempotent by construction (it rewrites the same derived
;; value). The ordering constraint V38's first backfill needed is absent here for the same
;; reason: safety is in the code, not in the operator's memory.
;;
;; --------------------------------------------------------------------------------------------
;;  WHAT IT WRITES
;; --------------------------------------------------------------------------------------------
;;   STEP 1   every FVT|T|RewardAggregate row with no `dsa-family-id`  ->  BAR
;;            rows that already have one                               ->  UNTOUCHED
;;
;;   STEP 2   every FVT carrying a DSA|T|Template -- i.e. every actual delegation vault -- is
;;            then pinned to the family of its MULTIPLET_BASE lane, or to CT_DSA_FLAT if it has
;;            no ladder lane at all. THE VALUE IS DERIVED FROM THE CHAIN, not written here: no
;;            vault id and no family id is hardcoded in this file, so it cannot be pinned to a
;;            family it does not actually pay on, and it stays correct if another delegation
;;            vault is defined between cutting this round and sending it.
;;
;; IT REFUSES TO GUESS. Nothing before this round pinned anything, so a vault COULD already
;; carry two MULTIPLET_BASE lanes on two different families -- in which case there is no correct
;; single pin and picking the first would silently choose one, which is exactly the defect class
;; V38's first backfill shipped. The enforce below aborts and names the vault instead. Measured
;; against mainnet before cutting this round: the one delegation vault has exactly one ladder
;; lane, so the enforce is expected to be satisfied and is here for the state nobody checked.
;;
;; Note STEP 2 reads `URH_FVT-RG|EnabledRewardRows`, which is ENABLED lanes only. A disabled
;; ladder lane is not consulted -- deliberately: a disabled lane pays nothing, and re-enabling
;; one whose family disagrees with the pin is refused by `UEV_AddRewardLinkContext`'s sibling
;; path rather than silently honoured. Recorded because it is a real narrowing, not an oversight.
;;
;; SIGNING — the namespace keyset AND the Demiurgoi keyset, as the deploy transactions.
;; `update` under module governance needs the admin ACQUIRED, not merely signed for.
;; ============================================================================================

(namespace "ouronet-ns")

;; --- 1. every aggregator that predates the pin becomes an explicit NON-delegation vault ------
(acquire-module-admin ouronet-ns.RPS)
(let ((bar:string (ouronet-ns.RPS.CT_Bar)))
  (map
    (lambda (k:string)
      (if (= {} (read ouronet-ns.RPS.FVT|T|RewardAggregate k ["dsa-family-id"]))
          (update ouronet-ns.RPS.FVT|T|RewardAggregate k { "dsa-family-id" : bar })
          (format "{} already carries dsa-family-id -- left untouched" [k])))
    (keys ouronet-ns.RPS.FVT|T|RewardAggregate)))

;; --- 2. ...and every ACTUAL delegation vault is pinned to the ladder it really pays on -------
(acquire-module-admin ouronet-ns.AQP-DSA)
(map
  (lambda (fvt:string)
    (let*
      ( (lanes:[string] (ouronet-ns.RPS.URH_FVT-RG|EnabledRewardRows fvt))
        (ladders:[string]
          (filter
            (lambda (d:string)
              (= (ouronet-ns.RPS.UR_FVT-RG|RewardKind fvt d)
                 ouronet-ns.RPS.CT_REWARD_KIND_MULTIPLET_BASE))
            lanes))
        (fams:[string]
          (distinct
            (map (lambda (d:string) (ouronet-ns.RPS.UR_FVT-RG|MultipletFamilyId fvt d))
                 ladders)))
      )
      (enforce (<= (length fams) 1)
        (format
          "{} already carries MULTIPLET_BASE lanes on {} DIFFERENT families ({}). There is no correct single pin for it -- decide which ladder this vault pays on, disable the others, and re-run."
          [fvt (length fams) fams]))
      (update ouronet-ns.RPS.FVT|T|RewardAggregate fvt
        { "dsa-family-id"
          : (if (= (length fams) 0) ouronet-ns.RPS.CT_DSA_FLAT (at 0 fams)) })))
  (keys ouronet-ns.AQP-DSA.DSA|T|Template))
