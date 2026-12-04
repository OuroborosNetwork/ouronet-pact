;; ===========================================================================================
;;  PureV61 — PREVIEW. Paste as a READ. Shows EXACTLY what 01 would write, and changes nothing.
;; ===========================================================================================
;;  Same derivation, same two functions, same `fee < floor` predicate -- `update` swapped for a
;;  report. If `would-write` is empty, the sweep is a no-op and 01 need not be sent.
;;  RE-READ `delegator-base` BEFORE SENDING: a sub-floor agency with delegators is a fee rise
;;  PAID BY THEM, and this sweep is only safe to run blanket while that column is zero.
;; ===========================================================================================
(let ((vaults (keys ouronet-ns.AQP-DSA.DSA|T|Template)))
  (fold (+) []
    (map
      (lambda (fvt:string)
        (map
          (lambda (agency:object)
            (let*
              ( (sid:string (at "score-entity-id" agency))
                (operator:string (at "operator-konto" agency))
                (fee:integer (at "fee-per-mille" agency))
                (ma:integer (ouronet-ns.DALOS.UR_Elite-Tier-Major operator))
                (mi:integer (ouronet-ns.DALOS.UR_Elite-Tier-Minor operator))
                (floor-pm:integer
                  (ouronet-ns.AQP-DSA.UC_AgencyFeeFloor
                    (ouronet-ns.AQP-DSA.UC_EliteIndex ma mi)))
                (total:decimal (ouronet-ns.AQP-DSA.URC_AgencyQuintessence sid))
                (own:decimal (ouronet-ns.AQP-DSA.URC_OperatorBaseScore fvt sid)) )
              { "agency"          : (take 26 sid)
              , "tier"            : (format "{}.{}" [ma mi])
              , "fee-pm"          : fee
              , "floor-pm"        : floor-pm
              , "would-write"     : (if (< fee floor-pm) floor-pm 0)
              , "delegator-base"  : (- total own)
              , "closed"          : (ouronet-ns.AQP-DSA.UR_DSA-AGN|Closed fvt sid) }))
          (ouronet-ns.AQP-DSA.URH_DSA|AgenciesOfVault fvt)))
      vaults)))
