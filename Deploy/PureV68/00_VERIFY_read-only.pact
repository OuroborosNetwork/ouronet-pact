;; ---------------------------------------------------------------------------
;; PureV68 VERIFIER -- READ ONLY. Send to /local, unsigned. Writes nothing.
;;
;; IT CANNOT RUN BEFORE 01, AND THAT WAS WRONG IN THE FIRST DRAFT OF THIS HEADER.
;; It said "run it twice, once before 01". Sent against the live chain that answers
;;     Module ouronet-ns.RPS has no such member: URHC_LaneCountersCoherent
;; because the verifier, the mirror table and the coherence reader all arrive WITH
;; 01. A step that cannot be performed is worse than a missing one, so: first run
;; is AFTER 01, and the pre-round picture is the one already recorded in the round
;; note (StoicismVault|PVESTA at unclaimed 28 / earning 28 against 23 legs with a
;; live weight and TEN with a positive claim).
;;
;; RUN IT AFTER 01, AFTER 03 AND AFTER 04, AND DIFF. "the transaction did not
;; error" is not an end state; these numbers are.
;;
;; WHAT TO LOOK FOR
;;   after  01   every lane `coherent: false` is expected -- that IS the defect,
;;               now visible for the first time. `unmirrored` equals `legs`
;;               everywhere, because 02 has not created the mirror table yet and
;;               `3-mirror-rows` reads -1.
;;   after  03   every lane `coherent: true`, `unmirrored` 0, `mirror-drift` 0.
;;               Any lane still false means its backfill send was missed -- 03 is
;;               per-FVT and there are fourteen.
;;   after  04   `below-raw` equals `below-correct` on all four holders.
;;
;; `mirror-drift` IS THE ONE TO WATCH LONG-TERM. It counts legs whose stored
;; weight disagrees with their live weight -- i.e. a weight that moved WITHOUT
;; passing WU_RpsUser|Weight. Zero is the invariant. A non-zero at any time after
;; 03 names a write path that bypasses the choke point, and the count is how many
;; legs it touched. Worth reading periodically, not just at deploy.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

(let
    (
        (FVT:string "StoicismVault-VbI5pmK2CWEf")
        (SID:string "StoicPower-8dDr4Cq6glCH")
        (LANE:string "PVESTA-U5CAW3ZhwPuD")
    )
    { ;;1] EVERY LANE, stored against derived. This is the whole point of the round.
      "1-lane-coherence"  :
        (map (lambda (k:string)
               (let ((row:object (read ouronet-ns.RPS.FVT|T|RPS|Global k)))
                 { "lane" : k
                 , "pot"  : (at "available-rewards" row)
                 , "co"   : (ouronet-ns.RPS.URHC_LaneCountersCoherent
                               (at "fvt-id" row) (at "dptf-id" row)) }))
             (keys ouronet-ns.RPS.FVT|T|RPS|Global))
      ;;2] THE FOUR RESTITUTED CLAIMS. `below-raw` is what the lane would pay as Raw
      ;;   today; `below-correct` adds the historical share 04_MANUAL restores. Equal
      ;;   after step 4, and the gap before it is the mispayment.
    , "2-below-share"     :
        (let ((rps2:decimal (ouronet-ns.AQP-DOM.UR_EpochRpsAfter FVT LANE "|" 2))
              (prec:integer (ouronet-ns.DPTF.UR_Decimals LANE)))
          (map (lambda (u:string)
                 (let* ((pend:decimal (ouronet-ns.RPS.UR_FVT-RU|PendingRewards u FVT SID LANE))
                        (bel:decimal  (ouronet-ns.RPS.UR_FVT-RU|BelowShare u FVT SID LANE))
                        (hist:decimal (if (> rps2 0.0) (/ (- pend bel) rps2) 0.0)))
                   { "holder"        : (take -14 u)
                   , "pending"       : pend
                   , "below-raw"     : bel
                   , "below-correct" :
                       (+ bel (ouronet-ns.AQP-DOM.URHC_BelowShare FVT LANE "|" 0 2 hist hist
                                 (ouronet-ns.AQP-DOM.URC_UserDominanceFactor u) prec)) }))
               (filter (lambda (u:string)
                         (> (ouronet-ns.RPS.UR_FVT-RU|PendingRewards u FVT SID LANE) 0.0))
                       (ouronet-ns.RPS.URH_FvtPresentUsers FVT))))
      ;;3] THE MIRROR TABLE ITSELF -- absent before step 2, populated after step 3.
    , "3-mirror-rows"     : (try -1 (length (keys ouronet-ns.RPS.FVT|T|RPS|LegWeight)))
      ;;4] THE SWEEP'S OWN GATE, on the lane this round was diagnosed from. The dust
      ;;   sweep fires at unclaimed-count == 1, so this must equal the number of legs
      ;;   genuinely owed something -- that equality IS the fix.
    , "4-stoicism-evict"  : (ouronet-ns.AQP-EVCT.URHC_EvictLegCount FVT)
    , "5-dom-base-paid"   : (ouronet-ns.AQP-DOM.UR_MintBasePaid LANE)
    })
