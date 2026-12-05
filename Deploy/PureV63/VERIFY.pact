;; ===========================================================================================
;;  PureV63 — POST-DEPLOY VERIFICATION. Paste as a READ. Every value must match.
;;  Proven to FAIL before the round: `UC_CapToPot`, `URC_CollectShortfall`,
;;  `URC_FarmTemplateBuildable`, `URC_FarmTemplateBoostShape` and `URC_14|LpFarmJoinProgress`
;;  do not exist on chain yet.
;; ===========================================================================================
;;
;;  WHAT THIS CAN AND CANNOT REACH. The five new `XE_` primitives on AQP-SCORE and the new
;;  Talos door `AQP-FVT|C_IssueScoreFromLatchedTemplate` are PROTECTED -- a read cannot call
;;  them, and calling them for real spends IGNIS and writes rows. Their presence is confirmed
;;  by `_livemodules.py --probe` + `_liveinterfaces.py --seal PureV63`, which compare every
;;  name the round's files declare against `describe-module`. What is verified HERE is the part
;;  a read CAN settle: the new table exists, the new readers answer, and they answer the RIGHT
;;  thing about the two live farms.
;; ===========================================================================================
(let* ( (ouro  "OuroLpFarm-x_P-KU2bWWt9")
        (sstoa "SilverStoaLpFarm-TauC554dYjI9")
        ;; THE ONLY SWAP PAIR ON MAINNET, measured 2026-12-04: `(keys SWP|Pairs)` returns
        ;; exactly one key. It holds BOTH OURO and SSTOA, so it is eligible for BOTH farms --
        ;; which is a real case the UI has to handle, not a contrived one. Its LP is the
        ;; subject of the join probe below.
        (pair  "W|SSTOA-8Nh-JO8JO4F5|OURO-8Nh-JO8JO4F5|WSTOA-8Nh-JO8JO4F5")
        (lp    (ouronet-ns.SWP.UR_TokenLP pair)) )
  { ;;---- THE SOLVENCY INVARIANT, FIRST, because it is why this round exists.
    ;;     After transaction 10 the lane must be EXACTLY its outstanding claims and the cap
    ;;     must have nothing to refuse. Before 10 this reads -156.499164994671775788496640.
    "ourolpfarm_ouro_pot"  : (ouronet-ns.RPS.UR_FVT-RG|AvailableRewards
                               "OuroLpFarm-x_P-KU2bWWt9" "OURO-8Nh-JO8JO4F5")
    ;;     MUST BE 35.187742843094325223904884 after transaction 10.

    ;;---- THE CAP ITSELF, pinned at the three boundaries that matter. A negative pot must
    ;;     fund nothing -- that is the exact mainnet shape, and the line that would have
    ;;     stopped 23 overpaid legs.
  , "cap_passes_through"   : (ouronet-ns.RPS.UC_CapToPot 40.0 100.0)              ;; 40.0
  , "cap_clamps_to_pot"    : (ouronet-ns.RPS.UC_CapToPot 100.0 60.0)              ;; 60.0
  , "cap_refuses_negative" : (ouronet-ns.RPS.UC_CapToPot
                               23.864851749759404680343394
                               -156.499164994671775788496640)                     ;; 0.0

    ;;---- AND A HEALTHY LANE DEFERS NOTHING, so the cap is invisible in the ordinary case.
  , "custodians_defers"    : (ouronet-ns.RPS.URC_CollectShortfall
                               "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî"
                               (ouronet-ns.AQP-FVT.URC_CollectPoolId 3 sid) ouro 3 sid t)
    ;;     MUST BE 0.0  (sid/ouro/t are the OuroLpFarm triplet bindings above)

    ;;---- THE FARM TEMPLATE'S BOOST HALF IS DERIVED, NOT STORED. There is NO new table in
    ;;     this round -- `exemplar-id` already carried what a snapshot would have duplicated.
  , "ouro_farm_buildable"  : (ouronet-ns.AQP-FVT.URC_FarmTemplateBuildable ouro)   ;; MUST BE true
  , "sstoa_farm_buildable" : (ouronet-ns.AQP-FVT.URC_FarmTemplateBuildable sstoa)  ;; MUST BE true
    ;;     BOTH true WITHOUT A RE-LATCH. Under the table design both read FALSE until their
    ;;     owners re-latched, which is the wart that removing the table removed.
  , "ouro_boost_shape"     : (ouronet-ns.AQP-FVT.URC_FarmTemplateBoostShape ouro)
    ;;     rung-boost-classes MUST BE exactly, in slot order:
    ;;       ["BronzeSnakePower-k7qp4IxC984L" "SilverSnakePower-k7qp4IxC984L"
    ;;        "GoldenSnakePower-k7qp4IxC984L"]
    ;;     hub-slot MUST BE 1 -- silver, the rung whose boost-link is BAR.

  , "no_hub_sentinel"     : ouronet-ns.AQP-FVT.CT_FVT_NO_HUB                           ;; MUST BE -1

    ;;---- WHICH FARM IS WHICH, pinned because an earlier draft of the README had it backwards.
    ;;     OuroLpFarm is the TRIPLET (type 3, deb-boost true); SilverStoaLpFarm is the SINGLE
    ;;     score (type 1, deb-boost false).
  , "ouro_type"           : (at "score-entity-type" (ouronet-ns.RPS.URC_FarmTemplateFields ouro))   ;; MUST BE 3
  , "ouro_debboost"       : (at "deb-boost"         (ouronet-ns.RPS.URC_FarmTemplateFields ouro))   ;; MUST BE true
  , "sstoa_type"          : (at "score-entity-type" (ouronet-ns.RPS.URC_FarmTemplateFields sstoa))  ;; MUST BE 1
  , "sstoa_debboost"      : (at "deb-boost"         (ouronet-ns.RPS.URC_FarmTemplateFields sstoa))  ;; MUST BE false

    ;;---- THE BOOST-CLASS GATE IS `active`, NOT OWNERSHIP, and that is why this feature works
    ;;     for strangers at all. All four classes the two farms use must be active.
  , "classes_active"      : (map (lambda (b:string) (ouronet-ns.AQP-ANK.UR_BC|Active b))
                              [ "BronzeSnakePower-k7qp4IxC984L"
                              , "SilverSnakePower-k7qp4IxC984L"
                              , "GoldenSnakePower-k7qp4IxC984L"
                              , "StoaBooster-yd67psaR1LFA" ])        ;; MUST BE [true true true true]

    ;;---- THE SILVER RUNG IS THE HUB. Its boost-link is BAR while bronze's and golden's point
    ;;     AT it -- which is what `hub-slot = 1` means and what the capture must derive.
  , "hub_is_silver"       : [ (ouronet-ns.AQP-SCORE.UR_SCR|ScoreBoostLink "BronzeSnakePower--Q8MUmoWxOGW")
                            , (ouronet-ns.AQP-SCORE.UR_SCR|ScoreBoostLink "SilverSnakePower--Q8MUmoWxOGW")
                            , (ouronet-ns.AQP-SCORE.UR_SCR|ScoreBoostLink "GoldenSnakePower--Q8MUmoWxOGW") ]
    ;;     MUST BE exactly:
    ;;       ["SilverSnakePower--Q8MUmoWxOGW" "|" "SilverSnakePower--Q8MUmoWxOGW"]

    ;;---- THE RESUME PROBE ANSWERS. Against a latched-but-not-captured farm it must report
    ;;     `buildable: false` and NOT claim a step is done -- the third state the UI has to
    ;;     show. `step` is 0 or more; what must NOT happen is `pending`/`admitted` true for an
    ;;     LP that was never registered, which is the `LFJ-3` defect.
  , "probe"               : (let ((p (ouronet-ns.O-UI-FOURTEEN.URC_14|LpFarmJoinProgress
                                        "AncientHodler" sstoa lp)))
                              { "latched"   : (at "latched"   p)      ;; true
                              , "buildable" : (at "buildable" p)      ;; MUST BE false (pre re-latch)
                              , "step"      : (at "step"      p)
                              , "pending"   : (at "pending"   p)      ;; MUST BE false
                              , "admitted"  : (at "admitted"  p) })   ;; MUST BE false

    ;;---- THE FIFTH PRECONDITION, stated rather than fixed. A farm will not admit a score
    ;;     whose pair carries no STOA value, because `URC_ResolveScoreEntityGhostWeight` reads
    ;;     `SWP::UR_StoaValue`. The UI must say so BEFORE offering the button.
  , "pair_lp"             : lp                      ;; W|SSTOA-OURO-WSTOA|LP-6D_MJJXmhuz3
  , "pair_stoa_value"     : (ouronet-ns.SWP.UR_StoaValue pair)   ;; ~2,356,872 -- PROVISIONED
    ;;     If this were 0.0, steps 1-3 would land and step 4 would be refused. That is correct
    ;;     behaviour and is NOT something this round changes. It is non-zero on the one live
    ;;     pair, so the flow is reachable end to end on mainnet TODAY -- which the REPL fixture
    ;;     could not show, because `SWP|C_AddLiquidity` is refused by `SWPL::UEV_Liquidity`
    ;;     there.
  }
)
