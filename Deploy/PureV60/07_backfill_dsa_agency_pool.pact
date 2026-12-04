;; ============================================================================================
;;  PureV60 / 07 — THE REPAIR FOR UNSTAMPED AGENCY POOLS AND THE MISSING REUSE INDEX
;; ============================================================================================
;;
;; NOT A MODULE DEPLOY. Two row sweeps over live data -- a repair that no module definition
;; describes and no generator can emit.
;;
;; RUN THIS AFTER TRANSACTIONS 01..06. It may be run at ANY time thereafter, and more than once.
;;
;; --------------------------------------------------------------------------------------------
;;  WHAT IS BROKEN, MEASURED ON CHAIN 0 ON 2026-12-03 AND NOT REASONED ABOUT
;; --------------------------------------------------------------------------------------------
;; `CustodiansVault` has FIVE agencies. Four were opened through `AQP-DSA|CC_IssueAgency`, which
;; issues the agency's pool itself via `AQP|XE_IssueDelegationPool` and stamps it as it creates
;; it. Those four are correct:
;;
;;   AProfitableStakeTheLowestFeeEverPool   delegation-fvt=CustodiansVault  floor=10000
;;   DhVisionPool                           delegation-fvt=CustodiansVault  floor=10000
;;   MikkiMousePool                         delegation-fvt=CustodiansVault  floor=10000
;;   MultiMarketTranzactionsPool            delegation-fvt=CustodiansVault  floor=10000
;;
;; The fifth -- `AncientHoldings`, the vault's FIRST agency -- was opened by AQP-BOOT's Step 14,
;; which hand-rolled the flow and handed `CC_OpenAgency` the pre-existing, ORDINARY
;; `CustodiansPool` that Step 13 had created with `AQP-POOL|C_Issue`. Its state:
;;
;;   CustodiansPool-ps_bB-76OYCJ            delegation-fvt=BAR  operator=BAR  floor=0.0
;;   DSA|T|OperatorAgency row                ABSENT (the table holds 4 keys, not 5)
;;
;; THREE CONSEQUENCES, in descending order of how much they matter:
;;
;;   1. THE OPERATOR'S COLLATERAL IS NOT LOCKED. `AQP-POOL::UEV_DelegationFloorOk` guards the
;;      UNSTAKE path (05_FVT.pact:1810) and opens with
;;          (if (or (= lock 0.0) (!= owner-id (UR_AQP|PoolDelegationOperator pool-id))) true ...)
;;      With `lock` 0.0 it returns true unconditionally -- and `delegation-operator` is BAR too,
;;      so the second clause would also short-circuit it. The 10,000 quintessence that the open
;;      gate required and that the other four operators cannot withdraw is, for this one,
;;      withdrawable in full. Its position is 422,139 quintessence.
;;
;;   2. THE ANTI-RESPAWN GATE DOES NOT HOLD FOR THAT OPERATOR. `URC_DsaOperatorHasAgency`
;;      answers from `DSA|T|OperatorAgency`, and with no row it answers FALSE -- so "one agency
;;      per operator per vault, EVER" is bypassable by exactly one account on exactly one vault.
;;      (`C_AdmitAgency`'s `WI_OperatorAgency` is an `insert`, so once the row exists a second
;;      open is refused by the TABLE even if the explicit enforce were removed.)
;;
;;   3. THE AGENCY'S POOL IS NOT DISCOVERABLE THROUGH THE INDEX. `UR_DSA-OPA|PoolId` returns
;;      BAR, so every consumer that resolves an agency's pool that way gets nothing. The pool is
;;      only findable the long way, through the anchor rung's `ScoreAqpoolLink` -- which is
;;      precisely how STEP 1 below finds it.
;;
;; THE CODE HALF OF THIS FIX IS ALREADY IN THIS ROUND and does not help the existing row:
;; `AQP-DSA::UEV_DelegationPoolStamped` refuses an unstamped pool on any FUTURE open, and
;; AQP-BOOT's Step 14 now composes `CC_IssueAgency` instead of hand-rolling. Code cannot reach
;; backwards. This transaction is the part that can.
;;
;; --------------------------------------------------------------------------------------------
;;  IT DERIVES EVERYTHING AND HARDCODES NOTHING
;; --------------------------------------------------------------------------------------------
;; No vault id, no pool id, no operator konto and no floor value appears in this file. The sweep
;; walks `DSA|T|Template` -> `URH_DSA|AgenciesOfVault` -> each agency's own anchor rung, and
;; takes the floor from `URC_DsaOpenGate` (= unit-score / 2), which is the same function
;; `CC_IssueAgency` passes to `XE_IssueDelegationPool`. So it cannot stamp a pool for a vault it
;; does not serve, it cannot invent a floor the vault would not have required, and it stays
;; correct if another agency or another delegation vault appears between cutting this round and
;; sending it.
;;
;; --------------------------------------------------------------------------------------------
;;  IT ASKS BEFORE IT WRITES, SO A RE-RUN IS A NO-OP
;; --------------------------------------------------------------------------------------------
;; STEP 1 writes only when `delegation-fvt` is BAR. STEP 2 writes only when
;; `URC_DsaOperatorHasAgency` is false. Running this file twice therefore performs every write
;; on the first pass and none on the second, which is the property `REPL/Kursan/`'s
;; "run it twice" section asserts rather than assumes.
;;
;; THE FIELDS EXIST ALREADY, so there is no partial-write hazard of the kind PureV38 and V39's
;; backfills had to work around. Probed before writing this file:
;;     (= {} (read AQP|T|Pool "CustodiansPool-ps_bB-76OYCJ" ["delegation-fvt"]))       => false
;; i.e. the row CARRIES the three delegation columns and simply holds BAR / BAR / 0.0 in them.
;; An `update` of all three therefore leaves a complete row, not a partial one.
;;
;; --------------------------------------------------------------------------------------------
;;  IT REFUSES TO GUESS
;; --------------------------------------------------------------------------------------------
;; Two states abort rather than being papered over, because in neither is there a single correct
;; answer:
;;
;;   * A pool already stamped for a DIFFERENT vault. Overwriting would silently move an agency
;;     between vaults. `!= BAR` alone would have skipped it and left the disagreement in place,
;;     so the check is `= fvt` and the mismatch is named.
;;   * An agency whose anchor rung carries NO pool link at all. There is then nothing to stamp,
;;     and a sweep that skipped it would report success while leaving an agency unrepaired.
;;
;; A CLOSED AGENCY IS STAMPED BUT NOT FLOORED, and that is deliberate rather than an oversight.
;; `UEV_DelegationFloorOk`'s own doc states the convention: "lock 0.0 -- an ORDINARY pool, or an
;; agency already CLOSED. The floor IS the open/closed mark." Writing a live floor onto a closed
;; agency's pool would re-lock collateral its operator is entitled to have back. All five live
;; agencies read `closed = false` today, so this branch is here for the state nobody checked --
;; the same reason PureV39's backfill carried its family-count enforce.
;;
;; SIGNING — the namespace keyset AND the Demiurgoi keyset, as the deploy transactions.
;; `update` / `write` under module governance needs the admin ACQUIRED, not merely signed for.
;; ============================================================================================

(namespace "ouronet-ns")

;; --- 1. every agency pool that was never stamped gets its vault, operator and floor ---------
(acquire-module-admin ouronet-ns.AQP-POOL)
(map
  (lambda (fvt:string)
    (map
      (lambda (agency:object)
        (let*
          ( (entity:string (at "score-entity-id" agency))
            (operator:string (at "operator-konto" agency))
            ;;THE POOL IS READ FROM THE AGENCY'S ANCHOR RUNG, not from the reuse index -- the
            ;;index is the thing STEP 2 repairs, so trusting it here would make this sweep
            ;;depend on the very row that is missing. The anchor's link is also what admission
            ;;itself proved (FVT|XE>ADMIT-DELEGATION enforces `anchor-aqpool != BAR`), so it is
            ;;the authoritative answer.
            (pool:string
              (ouronet-ns.AQP-SCORE.UR_SCR|ScoreAqpoolLink
                (ouronet-ns.AQP-SCORE.URC_ScoreEntityAnchorId entity)))
            (current:string (ouronet-ns.AQP-POOL.UR_AQP|PoolDelegationFvt pool))
          )
          (enforce (!= pool (ouronet-ns.AQP-POOL.CT_Bar))
            (format
              "Agency {} on vault {} has NO pool link on its anchor rung, so there is nothing to stamp. Investigate before re-running -- skipping it would report this sweep as complete."
              [entity fvt]))
          (if (= current (ouronet-ns.AQP-POOL.CT_Bar))
              (update ouronet-ns.AQP-POOL.AQP|T|Pool pool
                { "delegation-fvt"      : fvt
                , "delegation-operator" : operator
                ;;THE FLOOR THE VAULT ITSELF REQUIRES -- unit-score/2, the same value the open
                ;;gate made this operator clear and the same one CC_IssueAgency stamps. 0.0 for
                ;;a closed agency, which is how "closed" is recorded.
                , "delegation-floor"
                  : (if (ouronet-ns.AQP-DSA.UR_DSA-AGN|Closed fvt entity)
                        0.0
                        (ouronet-ns.AQP-DSA.URC_DsaOpenGate fvt)) })
              (let ((x:integer 0))
                (enforce (= current fvt)
                  (format
                    "Pool {} is stamped for vault {} but agency {} belongs to vault {}. Overwriting would move an agency between vaults. Resolve by hand and re-run."
                    [pool current entity fvt]))
                (format "{} already stamped for {} -- left untouched" [pool fvt])))))
      (ouronet-ns.AQP-DSA.URH_DSA|AgenciesOfVault fvt)))
  (keys ouronet-ns.AQP-DSA.DSA|T|Template))

;; --- 2. ...and every agency missing its (vault, operator) reuse-index row gets one -----------
(acquire-module-admin ouronet-ns.AQP-DSA)
(map
  (lambda (fvt:string)
    (map
      (lambda (agency:object)
        (let*
          ( (entity:string (at "score-entity-id" agency))
            (operator:string (at "operator-konto" agency))
            (pool:string
              (ouronet-ns.AQP-SCORE.UR_SCR|ScoreAqpoolLink
                (ouronet-ns.AQP-SCORE.URC_ScoreEntityAnchorId entity)))
          )
          ;;`write`, NOT `insert`. The guarded branch means an existing row is never reached, so
          ;;the two are equivalent on correct data -- but `insert` would abort the whole repair
          ;;if the predicate and the table ever disagreed, and a repair that cannot be re-run is
          ;;worth less than one that can.
          (if (ouronet-ns.AQP-DSA.URC_DsaOperatorHasAgency fvt operator)
              (format "{} on {} already has its reuse-index row -- left untouched" [operator fvt])
              (write ouronet-ns.AQP-DSA.DSA|T|OperatorAgency
                (ouronet-ns.AQP-DSA.UCk_OperatorAgency fvt operator)
                (ouronet-ns.AQP-DSA.UDC_DSA|OperatorAgency entity pool fvt operator)))))
      (ouronet-ns.AQP-DSA.URH_DSA|AgenciesOfVault fvt)))
  (keys ouronet-ns.AQP-DSA.DSA|T|Template))
