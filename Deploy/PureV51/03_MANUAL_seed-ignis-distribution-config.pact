;; ===========================================================================================
;; OURONET -- SEED THE IGNISDISTRIBUTOR FLOOR/CEILING.  *** RUN THIS THIRD, after 02. ***
;; ===========================================================================================
;; NOT A MODULE DEPLOY. One call into the already-deployed DSP module.
;;
;; WHY THIS IS MANUAL AND NOT BAKED INTO THE MODULE SOURCE. The two limits live in a table
;; (DSP.IgnisDistribution|Config), not constants, specifically so the owner can nudge either
;; one later without a redeploy -- see 03_DSP+.pact's own [IgnisDistributor SubModule] doc.
;; A table has no default row until one is written, and `UR_IgnisDistributionMinThreshold` /
;; `UR_IgnisDistributionMaxDaily` do a plain `read` (not `with-default-read`), so the FIRST
;; firing after genesis would abort with "row not found" if this step is skipped.
;;
;; MUST RUN AFTER 02 (the table must exist) and BEFORE THE CRONOTON IS REGISTERED -- same
;; reasoning as 02's own note: the moment block 800,000 passes, every firing reads this row.
;;
;; THE VALUES -- 10,000 IGNIS floor, 100,000 IGNIS ceiling -- are the owner's stated starting
;; point for "for now"; `A_SetIgnisDistributionLimits` is how either changes afterward.
;;
;; SIGNING -- either the DALOS module admin keyset OR the DSP module admin keyset satisfies
;; DSP|IGNIS-DISTRIBUTOR-CONFIG (an either/or over both modules' GOV|MD_*/GOV|SC_* guards).
;; The Demiurgoi keyset, which both GOV|MD_DALOS and GOV|MD_DSP resolve to, is sufficient on
;; its own and is what every other manual step in this round already signs with.
;;
;; AFTERWARDS, confirm the row landed:
;;     (ouronet-ns.DSP.UR_IgnisDistributionMinThreshold)   ;; => 10000.0
;;     (ouronet-ns.DSP.UR_IgnisDistributionMaxDaily)       ;; => 100000.0
;; ===========================================================================================

(namespace "ouronet-ns")

(ouronet-ns.DSP.A_SetIgnisDistributionLimits 10000.0 100000.0)
