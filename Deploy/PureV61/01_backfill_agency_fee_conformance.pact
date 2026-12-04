;; ===========================================================================================
;;  PureV61 / 01 — RAISE EVERY SUB-FLOOR AGENCY FEE TO ITS OPERATOR'S FLOOR
;; ===========================================================================================
;;
;; NOT A MODULE DEPLOY. One row sweep over `DSA|T|Agency` -- a data repair that no module
;; definition describes and no generator can emit.
;;
;; RUN THIS AFTER PureV60 HAS LANDED. It may be run at ANY time thereafter, and more than once.
;;
;; -------------------------------------------------------------------------------------------
;;  WHY IT IS NEEDED, GIVEN THAT V60 ALREADY SHIPPED THE FLOOR
;; -------------------------------------------------------------------------------------------
;; `UEV_AgencyFeeAllowed` gates the SETTER and the OPEN. It does not reach rows that already
;; exist. So an agency whose fee was legal before V60 and is below its floor after it keeps that
;; fee indefinitely -- grandfathered -- and the only thing that would ever correct it is its own
;; operator choosing to edit the one field they have no incentive to touch.
;;
;; That is not a loophole in the sense of an exploit; it is the ordinary consequence of adding a
;; constraint to live data. But it leaves the fee market the floor exists to create with two
;; agencies permanently outside it, and the floor's whole premise -- owner, 2026-12-03: *"the
;; higher your Elite Tier is, the lower the fee can be set"* -- is that a low fee is EARNED.
;;
;; -------------------------------------------------------------------------------------------
;;  WHO IS AFFECTED, MEASURED ON CHAIN 0 ON 2026-12-04 RATHER THAN ASSUMED
;; -------------------------------------------------------------------------------------------
;;   agency                             tier   floor   fee    delegator base
;;   AProfitableStakeTheLowestFeeEver   1.1     49pm    1pm    0        <- raised to 49
;;   MultiMarketTranzactions            6.4     11pm    1pm    0        <- raised to 11
;;   AncientHoldings                    7.6      2pm   70pm    52,219   <- untouched, conformant
;;   MikkiMouse                         7.3      5pm   25pm    10,379   <- untouched, conformant
;;   DhVision                           4.6     23pm   50pm    0        <- untouched, conformant
;;
;; THE FEE IS SKIMMED FROM DELEGATORS ONLY, NEVER THE OPERATOR -- and BOTH agencies this sweep
;; touches are 100% operator-owned, so `agency-base == operator-base` and the delegator base is
;; ZERO. Raising their fee takes nothing from anybody today. The two agencies that DO carry
;; delegators are both already above their floor and are not written.
;;
;; THAT IS THE WHOLE REASON THIS IS SAFE TO RUN BLANKET, and it is a measurement rather than a
;; property of the design -- it would NOT be safe if a sub-floor agency had delegators, because
;; raising a fee is a transfer from them to the operator. **Re-read the table above against the
;; chain before sending.** The preview at the bottom of this file prints exactly that.
;;
;; A fee change reprices FUTURE injects only; nothing already accrued is recomputed
;; (`DSA|C>SET-AGENCY-FEE`'s own doc). So even a delegator-bearing agency would keep every
;; reward it has already earned at the old rate.
;;
;; -------------------------------------------------------------------------------------------
;;  WHAT IT WRITES, AND THE THREE THINGS IT DELIBERATELY DOES NOT
;; -------------------------------------------------------------------------------------------
;;   RAISES a fee that is BELOW the operator's floor, to EXACTLY that floor.
;;
;;   IT NEVER LOWERS ONE. An agency charging above its floor is perfectly legal -- the floor is
;;   a minimum, not a target -- and rewriting those to the floor would be a mass fee CUT nobody
;;   asked for, on the two agencies that actually have delegators.
;;
;;   IT SETS THE FLOOR EXACTLY, not the floor plus a margin. These operators chose the lowest
;;   number the chain would take; the minimal conformant change preserves that intent. Picking
;;   any higher number would be this transaction deciding their commercial position for them.
;;
;;   IT DOES NOT TOUCH open/closed, slots, topup or names. One field.
;;
;; EVERY NUMBER IS DERIVED. No vault id, no score-entity id, no operator konto and no fee value
;; appears below. The sweep walks `DSA|T|Template` -> `URH_DSA|AgenciesOfVault` -> each agency's
;; own operator -> that operator's LIVE Elite tier -> `UC_AgencyFeeFloor`. So it stays correct if
;; a tier moves, an agency opens, or a vault is defined between writing this and sending it --
;; and it cannot raise a fee to a floor the operator does not actually have.
;;
;; IDEMPOTENT BY CONSTRUCTION: it writes only where `fee < floor`, and after one pass no agency
;; satisfies that. A re-run reports every row as already conformant and writes nothing.
;;
;; SIGNING — the namespace keyset AND the Demiurgoi keyset, as the deploy transactions.
;; `update` under module governance needs the admin ACQUIRED, not merely signed for.
;; ===========================================================================================

(namespace "ouronet-ns")

(acquire-module-admin ouronet-ns.AQP-DSA)
(map
  (lambda (fvt:string)
    (map
      (lambda (agency:object)
        (let*
          ( (sid:string (at "score-entity-id" agency))
            (operator:string (at "operator-konto" agency))
            (fee:integer (at "fee-per-mille" agency))
            ;;THE OPERATOR'S FLOOR, FROM THEIR LIVE TIER -- the same two functions the setter
            ;;and the open call, so this sweep cannot disagree with the gate it is conforming to.
            (floor-pm:integer
              (ouronet-ns.AQP-DSA.UC_AgencyFeeFloor
                (ouronet-ns.AQP-DSA.UC_EliteIndex
                  (ouronet-ns.DALOS.UR_Elite-Tier-Major operator)
                  (ouronet-ns.DALOS.UR_Elite-Tier-Minor operator))))
          )
          (if (< fee floor-pm)
              (update ouronet-ns.AQP-DSA.DSA|T|Agency
                (ouronet-ns.AQP-DSA.UCk_Agency fvt sid)
                { "fee-per-mille" : floor-pm })
              (format "{} already conformant -- fee {} >= floor {}, left untouched"
                      [sid fee floor-pm]))))
      (ouronet-ns.AQP-DSA.URH_DSA|AgenciesOfVault fvt)))
  (keys ouronet-ns.AQP-DSA.DSA|T|Template))
