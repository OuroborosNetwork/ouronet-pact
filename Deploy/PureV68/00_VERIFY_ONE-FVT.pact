;; ---------------------------------------------------------------------------
;; PureV68 VERIFIER -- ONE FVT AT A TIME. Read-only; send to /local, unsigned.
;;
;; USE THIS ONE. `00_VERIFY_read-only.pact` asks every lane on the chain in a
;; single call and EXCEEDS THE 2,000,000 GAS LIMIT -- my error, found the first
;; time it was pointed at mainnet. The coherence walk is O(users x members) per
;; lane, so thirty lanes in one transaction was never affordable. This asks one
;; FVT, which is the same granularity `03_backfill/` sends at.
;;
;; Edit TARGET, send to /local, read the rows. Costs nothing and signs nothing.
;;
;; WHAT TO LOOK FOR
;;   after 01 and 02   coherent:false on the drifted lanes, `unmirrored` equal to
;;                     `legs` everywhere (the mirror table exists but is empty),
;;                     `mirror-drift` 0.
;;   after this FVT's  coherent:true, `unmirrored` 0, `mirror-drift` 0.
;;   backfill send     If `coherent` is still false, that FVT's send did not land.
;;
;; `mirror-drift` IS THE ONE TO KEEP READING LONG AFTER THE ROUND. It counts legs
;; whose stored weight disagrees with their live weight -- a weight that moved
;; WITHOUT passing WU_RpsUser|Weight. Zero is the invariant; non-zero names a
;; write path that bypasses the choke point and says how many legs it touched.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

(let
    (
        ;;>>>>>>>>>>>>>>>>>>>> EDIT THIS, ONE FVT PER READ <<<<<<<<<<<<<<<<<<<<
        (TARGET:string "StoicismVault-VbI5pmK2CWEf")
    )
    { "fvt"          : TARGET
    , "evict-legs"   : (ouronet-ns.AQP-EVCT.URHC_EvictLegCount TARGET)
      ;;ONE ROW PER LANE OF THIS FVT. `co` carries stored-vs-derived for all three
      ;;counters plus the mirror coverage and the bypass detector.
    , "lanes"        :
        (map (lambda (t:string)
               { "lane" : t
               , "pot"  : (ouronet-ns.RPS.UR_FVT-RG|AvailableRewards TARGET t)
               , "co"   : (ouronet-ns.RPS.URHC_LaneCountersCoherent TARGET t) })
             (let ((ps (ouronet-ns.RPS.URHC_BuildInjectScorePlans TARGET)))
               (if (= 0 (length ps)) [] (at "reward-dptf-ids" (at 0 ps)))))
    })
