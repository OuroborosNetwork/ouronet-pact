;; ===========================================================================================
;;  PureV62 — POST-DEPLOY VERIFICATION. Paste as a READ. Every value must match.
;;  Proven to FAIL before the round: `URHC_EvictPage` does not exist on chain yet.
;; ===========================================================================================
(let* ( (f "OuroLpFarm-x_P-KU2bWWt9")
        ;; THE WALK, one slot at a time with a 10-user window. Four slots on this farm, so the
        ;; first page cannot be done and the cursor must advance.
        (p0 (ouronet-ns.AQP-EVCT.URHC_EvictPage f 0 "" 10))
        (p1 (ouronet-ns.AQP-EVCT.URHC_EvictPage f (at "next-slot" p0) (at "next-after-user" p0) 10)) )
  { ;;---- the cheap denominator: |users| x |slots|, ~120,000 gas on ANY size FVT
    "candidate_count"   : (ouronet-ns.AQP-EVCT.URHC_EvictCandidateCount f)   ;; MUST BE 108
  , "slots"             : (length (ouronet-ns.AQP-EVCT.UC_EvictSlots
                                    (ouronet-ns.RPS.URHC_BuildInjectScorePlans f)))  ;; MUST BE 4
  , "users"             : (length (ouronet-ns.RPS.URH_FvtPresentUsers f))            ;; MUST BE 27
    ;;---- the window: bounded, resumable, and NOT done on the first page
  , "p0_scanned"        : (at "scanned" p0)          ;; MUST BE 10 -- the limit, not the FVT
  , "p0_done"           : (at "done" p0)             ;; MUST BE false
  , "p0_next_slot"      : (at "next-slot" p0)        ;; MUST BE 0 -- slot not yet exhausted
  , "p0_cursor_moved"   : (!= (at "next-after-user" p0) "")   ;; MUST BE true
  , "p1_scanned"        : (at "scanned" p1)          ;; MUST BE 10
  , "p1_resumed_above"  : (> (at "next-after-user" p1) (at "next-after-user" p0))  ;; MUST BE true
    ;;---- fail-closed past the end: no wrap, no second walk of the FVT
  , "past_end_done"     : (let ((e (ouronet-ns.AQP-EVCT.URHC_EvictPage f 99 "" 10)))
                            [(at "done" e) (at "scanned" e) (length (at "legs" e))]) ;; [true 0 0]
  }
)
