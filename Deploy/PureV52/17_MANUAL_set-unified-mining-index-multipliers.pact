;; ===========================================================================================
;; OURONET -- FLATTEN THE UNIFIED MINING INDEX: every VESTA variant weighs the same.
;; *** RUN THIS SEVENTEENTH, after 08. AND BEFORE ANY FROZEN OR SLEEPING POSITION EXISTS. ***
;; ===========================================================================================
;; WHAT IT DOES
;;
;;   UnifiedMiningIndex-yyjX6W3vjtLJ      mx-frozen  2.998 -> 1.0
;;                                        mx-sleeping 1.999 -> 1.0
;;                                        mx-hibernated 1.0 -> 1.0   (unchanged, stated)
;;
;; Current values read from the live chain 2026-12-01, not copied from a design note.
;;
;; THE INDEX IS SUPPOSED TO BE A COUNT OF VESTA, NOT A VALUATION OF IT (owner, 2026-12-01).
;; A score's target weight for a holder is
;;
;;     floor(SUM native   x 1.0,        p)
;;   + floor(SUM frozen   x mx-frozen,  p)
;;   + SUM over sleeping slots of  1 + (months/300) x (mx-sleeping - 1)
;;
;; With 2.998 / 1.999 a unit of Frozen VESTA counted as three units of mining index and a
;; 25-year Sleeping unit as two. That is a second, independent reward for locking -- and the
;; forge ALREADY pays for the lock, in the mint itself: 100 Raw becomes 130.52 native VESTA at
;; 25 years asleep, or 225.0 at T7/ST7 frozen. Paying twice for one commitment is the kind of
;; compounding nobody notices until the index is unreadable. Flat 1.0/1.0/1.0 makes the index
;; answer one question -- HOW MUCH VESTA -- and leaves the uplift where it is earned.
;;
;; THE ORDERING CONSTRAINT IS THE WHOLE RISK, and it is one-way.
;;
;; `AQP-POOL::UEV_AQP|ScoreMxChangeSafe` REFUSES a multiplier change while any frozen, sleeping
;; or hibernating position exists on the score -- because changing a multiplier re-rates every
;; such position and the parallel re-rate sweep is NOT in this round. Today the score reads
;; `URC_AQP|ScoreMxChangeSafe = true` and `total-base-score = 0`: nothing is staked, so the
;; change is free. The moment the Vesta vertical opens and ONE account stakes Frozen or Sleeping
;; VESTA into this index, this transaction stops being possible -- not until the next round, but
;; until the re-rate sweep ships.
;;
;; So this is not "run it some time after the deploy". It is the last cheap moment.
;;
;; THE INVARIANT IT HAS TO SATISFY is `mx-frozen >= 2*mx-sleeping - 1`, enforced by
;; `AQP-SCORE::SCR|C>UPDATE-MULTIPLIERS`. 1.0 >= 2(1.0) - 1 = 1.0 holds, exactly, at the
;; boundary -- which is the only point where all three variants can weigh the same.
;;
;; COST AND SIGNER
;;   18 IGNIS, discounted 48% to 9.36. No STOA.
;;   Signed by EXOD, who owns the score. `AQP|C>UPDATE-SCORE-MULTIPLIERS` binds the executor to
;;   `UR_SCR|ScoreOwnerKonto` and the callee proves it with CAP_EnforceAccountOwnership, so the
;;   executor slot cannot be filled with a name that took no part.
;;
;; VERIFIED BEFORE SHIPPING, by /local against the live chain:
;;   INFO_AQP-POOL|UpdateScoreMultipliers -> success,
;;     "Score UnifiedMiningIndex-yyjX6W3vjtLJ multipliers set to frozen=1.0 sleeping=1.0
;;      hibernated=1.0."
;;   TS02-C3.AQP-POOL|CC_UpdateScoreMultipliers (unsigned) -> reaches
;;     `DALOS.UEV_StandardAccOwn` and fails ONLY on the missing signature, which is the furthest
;;     an unsigned probe can get and proves every gate before it passed.
;;
;; AFTERWARDS -- read it back, do not assume:
;;   (ouronet-ns.AQP-SCORE.UR_SCR|ScoreMxFrozen   "UnifiedMiningIndex-yyjX6W3vjtLJ")  ;; 1.0
;;   (ouronet-ns.AQP-SCORE.UR_SCR|ScoreMxSleeping "UnifiedMiningIndex-yyjX6W3vjtLJ")  ;; 1.0
;; ===========================================================================================

(namespace "ouronet-ns")

(TS02-C3.AQP-POOL|CC_UpdateScoreMultipliers
    ;;PATRON -- the gasless smart account, and here that IS correct, unlike in file 13.
    ;;The preview reads "Operation is free of native Stoa (STOA)": this op is IGNIS-only, so
    ;;nothing ever asks the patron's STOA account to pay and the `c:`-guarded account that broke
    ;;file 13 cannot break this one. Confirmed by a /local of this exact call, which ran PAST the
    ;;patron and stopped only at the executor's keyset.
    (DALOS.GOV|DALOS|SC_NAME)
    ;;EXECUTOR -- EXOD (AncientHodler), who OWNS the score. Read from the chain, not assumed:
    ;;`AQP-SCORE.UR_SCR|ScoreOwnerKonto "UnifiedMiningIndex-yyjX6W3vjtLJ"` returns exactly this
    ;;string, and it is byte-identical to the `exod` literal in file 13.
    "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî"
    "UnifiedMiningIndex-yyjX6W3vjtLJ"
    ;;mx-frozen · mx-sleeping · mx-hibernated
    1.0 1.0 1.0
)
