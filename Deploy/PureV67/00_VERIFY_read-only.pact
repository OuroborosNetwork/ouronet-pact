;; ---------------------------------------------------------------------------
;; OURONET VERIFIER -- READ ONLY. Safe to run at any time, before or after any
;; step of PureV67. Signs nothing, writes nothing, costs nothing: send it to
;; /local with no signature.
;;
;; WHAT IT IS FOR. Every step of this round has an expected end state, and "the
;; transaction did not error" is not one of them. This returns all of them at
;; once so a before/after pair can be diffed rather than eyeballed.
;;
;; THE ONE CHECK IT DOES NOT DO is the per-lane `owed` walk, because that costs
;; up to 4.1M gas on a single lane and cannot share a call with anything else.
;; It lives in `04_MANUAL_fixup-lane-counters.pact`'s own header and must be run
;; one lane at a time, immediately before sending that file.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

(let*
    (
        (pvesta:string "PVESTA-U5CAW3ZhwPuD")
        (vault:string "CustodiansVault-ps_bB-76OYCJ")
        (sc:string (ouronet-ns.AQP-ANK.GOV|AQP|SC_NAME))
        (lanes:[string]
            [
               "BloodshedTreasury-x_P-KU2bWWt9|AURYN-8Nh-JO8JO4F5"
               "BloodshedTreasury-x_P-KU2bWWt9|WSTOA-8Nh-JO8JO4F5"
               "CodingDivisionTreasury-x_P-KU2bWWt9|WSTOA-8Nh-JO8JO4F5"
               "CompanySharesTreasury-x_P-KU2bWWt9|GAS-8Nh-JO8JO4F5"
               "CustodiansVault-ps_bB-76OYCJ|GAS-8Nh-JO8JO4F5"
               "NosferatuTreasury-VbI5pmK2CWEf|WSTOA-8Nh-JO8JO4F5"
               "OuroLpFarm-x_P-KU2bWWt9|GAS-8Nh-JO8JO4F5"
               "OuroLpFarm-x_P-KU2bWWt9|PVESTA-U5CAW3ZhwPuD"
               "SnakesTreasury-x_P-KU2bWWt9|GAS-8Nh-JO8JO4F5"
               "SnakesTreasury-x_P-KU2bWWt9|OURO-8Nh-JO8JO4F5"
               "SubsidiaryTreasury-x_P-KU2bWWt9|GAS-8Nh-JO8JO4F5"
               "SubsidiaryTreasury-x_P-KU2bWWt9|WSTOA-8Nh-JO8JO4F5"
               "WonderCoachTreasury-VbI5pmK2CWEf|WSTOA-8Nh-JO8JO4F5"
            ])
        ;;1] THE DSP SETTLE CURSORS. A cursor pointing at a day with no row is the
        ;;   wedge: before this round IgnisDistribution reads first-unsettled 2 with
        ;;   rows [1,3]. After it, 3 -- and 0 once day 3's legs are settled.
        (dsp
            { "ignis-rows"      : (keys ouronet-ns.DSP.IgnisDistribution)
            ,  "ignis-recorded"  : (ouronet-ns.DSP.URC_IgnisDistributionLastRecorded)
            ,  "ignis-settled"   : (ouronet-ns.DSP.URC_IgnisDistributionLastSettled)
            ,  "ignis-cursor"    : (ouronet-ns.DSP.URC_IgnisDistributionFirstUnsettled)
            ,  "ouro-rows"       : (keys ouronet-ns.DSP.OuroEmission)
            ,  "ouro-cursor"     : (ouronet-ns.DSP.URC_OuroEmissionFirstUnsettled)
            ,  "vesta-rows"      : (keys ouronet-ns.DSP.VestaEmission)
            ,  "vesta-cursor"    : (ouronet-ns.DSP.URC_VestaEmissionFirstUnsettled) })
        ;;2] THE AGENCY FEES. `row` is what every screen shows, `mirror` is what the
        ;;   PAYOUT reads. They must be equal, and at or above the operator's floor.
        (fees:[object]
            (map (lambda (a:object)
                   (let*
                       (
                           (sid:string (at "score-entity-id" a))
                           (op:string  (at "operator-konto" a))
                           (row:integer (at "fee-per-mille" a))
                           (mir:integer (ouronet-ns.RPS.UR_FVT-AF|FeePerMille vault sid))
                           (flr:integer (ouronet-ns.AQP-DSA.UC_AgencyFeeFloor
                                          (ouronet-ns.AQP-DSA.UC_EliteIndex
                                            (ouronet-ns.DALOS.UR_Elite-Tier-Major op)
                                            (ouronet-ns.DALOS.UR_Elite-Tier-Minor op))))
                       )
                       { "agency" : (ouronet-ns.AQP-DSA.URC_AgencyDisplayName vault sid)
                       ,  "row" : row, "mirror" : mir, "floor" : flr
                       ,  "ok" : (and (= row mir) (>= row flr)) }))
                 (ouronet-ns.AQP-DSA.URH_DSA|AgenciesOfVault vault)))
        ;;3] THE LANE COUNTERS this round repairs. Each must read 0 AFTER
        ;;   `04_MANUAL_fixup-lane-counters.pact`. A lane absent from this list was
        ;;   excluded for having real claimants -- see that file.
        (counters:[object]
            (map (lambda (k:string)
                   { "lane" : k
                   ,  "unclaimed" : (at "unclaimed-count"
                                      (read ouronet-ns.RPS.FVT|T|RPS|Global k))
                   ,  "pot" : (at "available-rewards"
                                (read ouronet-ns.RPS.FVT|T|RPS|Global k)) })
                 lanes))
        ;;4] PRIMAL VESTA HOLDERS. On a DOMINANCE_SPLIT lane NO account may hold the
        ;;   lane token. After `05_MANUAL_fixup-pvesta-restitution.pact` only
        ;;   AQP|SC_NAME should carry a non-zero balance, and after the users then
        ;;   COLLECT, even that falls to the genuine escrow alone.
        (pv:[object]
            (map (lambda (k:string)
                   (let ((a:string (drop (+ 1 (length pvesta)) k)))
                     { "smart" : (ouronet-ns.DALOS.UR_AccountType a)
                     ,  "balance" : (at "balance" (read ouronet-ns.DPTF.DPTF|BalanceTable k)) }))
                 (filter (lambda (k:string) (= pvesta (take (length pvesta) k)))
                         (keys ouronet-ns.DPTF.DPTF|BalanceTable))))
    )
    { "1-dsp-cursors"      : dsp
    ,  "2-agency-fees"      : fees
    ,  "3-lane-counters"    : counters
    ,  "4-pvesta-holders"   : pv
    ,  "5-pvesta-supply"    : (ouronet-ns.DPTF.UR_Supply pvesta)
    ,  "6-pvesta-custody"   : (ouronet-ns.DPTF.UR_AccountSupply pvesta sc)
    ,  "7-dom-base-paid"    : (ouronet-ns.AQP-DOM.UR_MintBasePaid pvesta)
    })
