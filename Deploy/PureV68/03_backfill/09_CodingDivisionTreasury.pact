;; ===========================================================================
;; PureV68 · STEP 3 · SEND 09 of 14   --   CodingDivisionTreasury-x_P-KU2bWWt9
;;   1 lane  ·  19 legs · MIRROR ONLY -- counters already correct
;;
;; Generated from 03_MANUAL_backfill-and-true-up.pact -- the ONLY difference
;; between the fourteen is the TARGET on the line marked below. Send them in
;; this numbered order; order does not actually matter (each FVT is self-
;; contained) but a fixed order is how you know which ones you have done.
;;
;; MIRROR ONLY does NOT mean skippable. Those FVTs have correct counters today,
;; but without the weight mirror the classifier books nothing for their legs and
;; they silently stop maintaining themselves from the next stake onward.
;; ===========================================================================

;; ---------------------------------------------------------------------------
;; PureV68 · STEP 3 · BACKFILL THE WEIGHT MIRROR AND TRUE UP THE COUNTERS
;;
;; RUN ONCE PER FVT. Edit `TARGET` below, send, repeat. Fourteen FVTs carry lanes:
;;
;;   BloodshedTreasury-x_P-KU2bWWt9        OuroLpFarm-x_P-KU2bWWt9
;;   CodingDivisionTreasury-x_P-KU2bWWt9   SilverStoaLpFarm-TauC554dYjI9
;;   CompanySharesTreasury-x_P-KU2bWWt9    SnakesTreasury-x_P-KU2bWWt9
;;   CustodiansVault-ps_bB-76OYCJ          StoicismVault-VbI5pmK2CWEf
;;   NosferatuTreasury-VbI5pmK2CWEf        SubsidiaryTreasury-x_P-KU2bWWt9
;;   UnityVault-g7T0BfIwYqWN               VestaMakerVault-u-w5Z6mfnao2
;;   VestaMinerVault-u-w5Z6mfnao2          WonderCoachTreasury-VbI5pmK2CWEf
;;
;; ONE FVT PER TRANSACTION, DELIBERATELY. The walk is O(users x members) and the
;; per-lane cost is NOT ordered by leg count -- PureV67 measured the same shape of
;; scan at 265,609 gas on a 145-leg lane and 4,124,489 on an 85-leg one, against a
;; 2,000,000 limit. A single all-FVT transaction would therefore be unpredictable
;; and could be UNCALLABLE on exactly the aggregator that needs it most. Fourteen
;; bounded sends cost more clicks and cannot surprise anyone.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; EVERY FIGURE IS DERIVED ON CHAIN, AT EXECUTION TIME
;; ──────────────────────────────────────────────────────────────────────────────
;; There is not one precomputed constant in this file, and that is the point.
;; PureV67's `05_MANUAL` hard-coded amounts read hours earlier; between the read
;; and the send the chain moved, and the artefact was repairing a state that no
;; longer existed. Owner's instruction, verbatim: *"this has to be made with an on
;; demand read, otherwise you read the chain, prepare the fix, before i deploy
;; someone does something and your data is stale."*
;;
;; So the transaction reads the live weight, the live claim state and the live leg
;; set as it runs. Whatever happens before it lands is simply what it sees.
;;
;; IT IS IDEMPOTENT. Re-running it writes the same mirrors and recomputes the same
;; counters from the same legs. Running it twice is harmless; running it after an
;; inject is also harmless, because it DERIVES rather than adjusts.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHAT IT WRITES, AND WHY DIRECTLY
;; ──────────────────────────────────────────────────────────────────────────────
;; StoicSyntax §7.24, owner re-ruled 2026-12-01: *"migrating/backfilling must not
;; be done by writing functions ... migration always is done by aquiring module
;; admin, and writing directly at the table level."* So there is no `A_Backfill`
;; on RPS to delete later.
;;
;;   FVT|T|RPS|LegWeight    one row per (user, member) -- the live DEB weight
;;   FVT|T|RewardAggregate  earning-leg-count          -- legs with weight > 0
;;   FVT|T|RPS|Global       unclaimed-count            -- legs with a live claim
;;                          dormant-claim-count        -- owed but not earning
;;
;; IT ENUMERATES PRESENT USERS, AND A DORMANT LEG IS NOT ONE. Presence flips FALSE
;; when a user's weight reaches zero, so a leg that is owed but no longer earning is
;; invisible to this walk and its lane's `dormant-claim-count` would be written LOW.
;; LOW is the dangerous direction -- the `== 1` sweep fires while somebody is owed.
;;
;; CHECKED BEFORE SHIPPING, whole chain, 2026-12-07: 729 leg rows, 6 carry a positive
;; pending, and all six are STILL EARNING. There is not one dormant leg in existence,
;; so this walk is exact today. If that stops being true before you send, the figure
;; to distrust is `dormant-claim-count`; `00_VERIFY` prints stored and derived side by
;; side so the disagreement would be visible rather than silent.
;;
;; THE CLASSIFIER IS NOT AFFECTED EITHER WAY -- it books per LEG, on the write, never
;; by enumeration. This is a limit on the one-shot backfill, not on maintenance.
;;
;; THE MEMBER MINI-VAULT TIER IS NOT TOUCHED HERE. Its counters are per (member,
;; lane) and only the FARM sweep reads them; deriving them needs the same walk
;; again per member and would double an already heavy transaction. They self-heal
;; through the classifier on the next collect or stake of each member, and
;; `00_VERIFY` reports the global tier, which is what the lane sweep gates on.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; ORDER: AFTER 02, BEFORE ANY INJECT YOU CAN AVOID
;; ──────────────────────────────────────────────────────────────────────────────
;; Not fatal if an inject lands first -- unlike PureV67's counter fixup, this one
;; cannot be overwritten by the restore, because the restore reads
;; `earning-leg-count`, which this file has just made correct. That is the whole
;; difference between a repair and a fix.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

(let
    (
        ;;>>>>>>>>>>>>>>>>>>>> EDIT THIS, ONE FVT PER SEND <<<<<<<<<<<<<<<<<<<<
        (TARGET:string "CodingDivisionTreasury-x_P-KU2bWWt9")
    )
    (if (= (at "chain-id" (chain-data)) "0")
        (let*
            (
                (users:[string] (ouronet-ns.RPS.URH_FvtPresentUsers TARGET))
                (plans:[object] (ouronet-ns.RPS.URHC_BuildInjectScorePlans TARGET))
                ;;THE LANES OF THIS FVT, read from the plans rather than from a list written
                ;;here: a lane added since this file was authored must still be trued up.
                (lanes:[string] (if (= 0 (length plans)) [] (at "reward-dptf-ids" (at 0 plans))))
                ;;ONE ROW PER (user, member) -- the mirror's key shape. `pool` is resolved the
                ;;way RPS itself resolves it, through AQP-SCORE's link on the silver leg for a
                ;;triplet and on the entity itself otherwise, so the weight written here is the
                ;;same number the classifier will read back.
                (pairs:[object]
                    (fold (+) []
                        (map
                            (lambda (p:object)
                                (let*
                                    (
                                        (st:integer (at "score-entity-type" p))
                                        (sid:string (at "score-entity-id" p))
                                        (silver:string
                                            (if (= st 3)
                                                (ouronet-ns.AQP-SCORE.UR_SCR|TripletSilverScoreId sid)
                                                sid))
                                        (pool:string
                                            (ouronet-ns.AQP-SCORE.UR_SCR|ScoreAqpoolLink silver))
                                    )
                                    (map
                                        (lambda (u:string)
                                            {"u": u, "sid": sid
                                            ,"w": (ouronet-ns.RPS.URC_ScoreEntityUserWeight
                                                     u TARGET pool st sid)})
                                        users)))
                            plans)))
            )
            (acquire-module-admin ouronet-ns.RPS)
            ;;1] THE MIRROR. One write per (user, member), the live weight, no booking.
            (map
                (lambda (r:object)
                    (write ouronet-ns.RPS.FVT|T|RPS|LegWeight
                        (concat [(at "u" r) "|" TARGET "|" (at "sid" r)])
                        {"weight": (at "w" r)}))
                pairs)
            ;;2] earning-leg-count -- legs with a live weight, ONE per (user, member).
            ;;   IT REFUSES TO WRITE A ZERO OVER A POSITIVE COUNT, the same guard
            ;;   XI_2|RestoreUnclaimedFromCounts carries and for the same reason: if this FVT
            ;;   yielded no plans the walk saw no members, which is indistinguishable here from
            ;;   "the members are all empty" -- and zeroing a live count is the ONE irreversible
            ;;   direction, because the next collect would then sweep the whole lane to one
            ;;   account. Every live FVT has at least one plan today (checked, 14 of 14), so this
            ;;   is a guard against a future shape rather than a present one. If it ever skips,
            ;;   00_VERIFY reports the lane as incoherent and nothing has been destroyed.
            (let
                ((derived:integer
                    (length (filter (lambda (r:object) (> (at "w" r) 0.0)) pairs)))
                 (stored:integer (ouronet-ns.RPS.UR_FVT|EarningLegCount TARGET)))
                (if (and (= derived 0) (> stored 0))
                    (format "earning-leg-count LEFT AT {} on {} -- no plans walked, refusing to zero a live count"
                        [stored TARGET])
                    (update ouronet-ns.RPS.FVT|T|RewardAggregate TARGET
                        {"earning-leg-count": derived})))
            ;;3] THE PER-LANE COUNTERS, derived from the legs that actually have a claim.
            ;;   `URHC_LaneCountersCoherent` is the same reader `00_VERIFY` prints and the REPL
            ;;   asserts, so the figure written here is the figure the tests prove correct --
            ;;   there is no second derivation to drift from it.
            (map
                (lambda (t:string)
                    (let ((co:object (ouronet-ns.RPS.URHC_LaneCountersCoherent TARGET t)))
                        (update ouronet-ns.RPS.FVT|T|RPS|Global (concat [TARGET "|" t])
                            {"unclaimed-count"     : (at "derived-unclaimed" co)
                            ,"dormant-claim-count" : (at "derived-dormant" co)})))
                lanes)
            (format "BACKFILLED {} -- {} (user,member) pair(s) mirrored, {} lane(s) trued up"
                [TARGET (length pairs) (length lanes)])
        )
        "not chain 0 -- the AQP tables live only here, nothing to backfill"
    )
)
