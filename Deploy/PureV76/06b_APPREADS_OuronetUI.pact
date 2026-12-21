;; ---------------------------------------------------------------------------
;; PureV76 · STEP 06b · THE TWO APPREADS MODULES
;;
;; WHY THIS FILE IS HAND-WRITTEN AND NOT GENERATED. `_deploybundle.py` builds its
;; batches from the from-scratch deploy chain, and the OuronetUI AppReads modules
;; are not in it -- they load from `REPL/modules/APPREADS-OuronetUI.repl`, which is
;; a test harness rather than a deploy chain. So NO GENERATED BATCH CARRIES THEM,
;; and a cascade that reaches them has to carry them by hand. CLAUDE.md records
;; this as one of the two classes of step the manifest cannot emit.
;;
;; WHY THEY ARE IN THIS ROUND AT ALL. Neither module changed. Both BIND interfaces
;; that did:
;;     O-UI-FOURTEEN  ->  AcquisitionScoresV17, AcquisitionRewardPerShareV18,
;;                        AcquisitionFarmsVaultsTreasuriesV16
;;     O-UI-FIFTEEN   ->  AcquisitionScoresV17, AcquisitionRewardPerShareV18,
;;                        AcquisitionFarmsVaultsTreasuriesV16
;; A modref naming `AcquisitionScoresV16` cannot bind to a module that now
;; implements V17, so the DEPLOYED copies stop being able to call AQP-SCORE and RPS
;; the moment transaction 01 lands. The symptom is a dead EarningPools page, not an
;; error anyone sees in a deploy log -- which is exactly why `--diff` understates a
;; round: these two are byte-identical in shape and still MUST redeploy.
;;
;; THEIR OWN INTERFACES ARE STRIPPED, AND THAT IS NOT AN OPTIMISATION. `OUiFourteenV3`
;; and `OUiFifteenV2` are LIVE (Deploy/LIVE-INTERFACES.json, probed 2026-12-21) and
;; PACT CANNOT UPGRADE AN INTERFACE -- not to a changed body, not to a byte-identical
;; one. Re-emitting either aborts the WHOLE transaction before anything in it runs.
;; That is the PureV26 outage, which died at transaction 01 with
;; `Interface cannot be upgraded: ouronet-ns.AcquisitionAnchorsV3`.
;;
;; NEITHER MODULE OWNS A TABLE, so there is no `create-table` here and nothing to
;; order around. They are pure read surfaces.
;;
;; ORDER: LAST, or at least after transaction 06 (AQP-INFO / AQP-BOOT / DSP). They read
;; through modrefs into the whole AQP cluster, so every module they name must be on
;; chain first. Nothing reads THEM, so nothing waits on this step.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")


;; ===========================================================================================
;; O-UI-FOURTEEN -- the EarningPools page. SLICE 2: SCORE ENTITIES, client side.
;; ===========================================================================================
;; OuronetUI entity 14. Template: 01_O-UI-ONE.pact. Rules: ../RULES.md.
;; The anchors slice is 13_O-UI-THIRTEEN; this is deliberately a SEPARATE module rather than a
;; second slice of that one, because the two have no shared state and a read module owns no
;; tables -- so splitting costs nothing and lets either be redeployed without re-sending the
;; other. 13 has already been redeployed three times while its anchors surface settled.
;;
;; ------------------------------------------------------------------------------------------
;; NO CROSS-MODULE `keys`, for the same reason as 13
;; ------------------------------------------------------------------------------------------
;; Every scan below belongs to the module that owns the table: `URH_SCR|AllScoreIds` on
;; AQP-SCORE, and the four `URH_AQP|Dp*StakesByBeneficiary` on AQP-POOL. All are on their
;; interfaces and reached by `::`, so this module needs no `--allowReadsInLocal` and nothing
;; here has to be quarantined from `_conformance.py`.
;;
;; ------------------------------------------------------------------------------------------
;; HOW "MY SCORES" IS REACHED, AND WHY IT IS NOT A LOOKUP
;; ------------------------------------------------------------------------------------------
;; `SCR|T|UserScore` is keyed `<account> | <pool-id> | <score-id>` -- a TRIPLE. There is no
;; enumerator over it and there cannot be a cheap one, so the account's rows are reconstructed
;; from the other side:
;;
;;     account
;;       -> URH_AQP|Dp{tf,of,sf,nf}StakesByBeneficiary   rows carrying pool-id
;;       -> distinct pool-ids
;;       -> URC_PoolActiveScoreIds(pool)                 that pool's score slots
;;       -> UR_U-SCR|UserScore*(account, pool, score)    the numbers
;;
;; BENEFICIARY, NOT OWNER. The owner keeps custody; the BENEFICIARY earns the score. A page
;; built on `*StakesByOwner` would show a staker someone else's scores and hide their own.
;;
;; ------------------------------------------------------------------------------------------
;; TWO FACTS ABOUT THE NUMBERS THAT ARE EASY TO GET WRONG, AND BOTH WERE NEARLY GOT WRONG
;; ------------------------------------------------------------------------------------------
;; 1] `boosted-score` IS THE BOOST, NOT base+boost. `SCR|UserSchema` is explicit:
;;        base-deb-score    = base  x deb
;;        boosted-deb-score = boost x deb
;;        base-deb + boosted-deb = deb-score
;;    So the row's three figures are BASE, BOOST and the deb-multiplied TOTAL. Reading
;;    `boosted-score` as a running total would show the sum where the increment belongs, and it
;;    would look entirely plausible on screen.
;;
;; 2] A ROW CAN BE STALE AND MUST THEN READ AS ZERO. Vacate-v2 lazy invalidation: when a row's
;;    `stamped-generation` is behind the score's `vacate-generation` (a fast-vacate has nuked
;;    the score since the row was written), the VALUES are zero while the identity stands.
;;    `UR_U-SCR|UserScore` applies this, and the per-field readers delegate to it -- so the
;;    per-field readers used below are safe, and a direct table read would NOT have been.
;;
;; ------------------------------------------------------------------------------------------
;; WHAT THIS MODULE DELIBERATELY DOES NOT ANSWER: reward ladders
;; ------------------------------------------------------------------------------------------
;; `FVT|T|MultipletFamily` (04_RPS) has NO enumerator, and neither does FVT itself -- AQP has
;; exactly four global enumerators: anchors, boost classes, scores, pools. A ladder id is only
;; reachable as `UR_FVT-RG|MultipletFamilyId(fvt-id, dptf-id)`, i.e. per aggregator reward lane,
;; so listing them needs an FVT enumerator that does not exist.
;;
;; That is a SOVEREIGN addition and is left out rather than faked. The third client view
;; (Reward Ladders) stays unwired until it lands; the two this module serves do not depend on it.
;; ===========================================================================================

;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-FOURTEEN GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiFourteenV3)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-FOURTEEN          (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_FOURTEEN_ADMIN)))
    (defcap GOV|O_UI_FOURTEEN_ADMIN ()      (enforce-guard GOV|MD_O-UI-FOURTEEN))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{2}  CONSTANTS
    ;;The five score classes, in the order `C_Issue*Score` assigns them. Named here because the
    ;;chain stores an integer and a client showing "class 3" tells a user nothing.
    (defconst CT_14_SCORE_KINDS:[string] ["lp" "dptf" "dpof" "dpsf" "dpnf"])

    ;;{5.3}  Read

    (defun URC_14|ScoreKind:string (score-class:integer)
        @doc "The score's asset kind, named. 0 LP, 1 DPTF, 2 DPOF, 3 DPSF, 4 DPNF -- the order \
            \ `C_IssueLpScore` .. `C_IssueNonFungibleScore` assign. An out-of-range class answers \
            \ \"unknown\" rather than aborting: this is a display label, and a reader that kills \
            \ the whole page over one odd row is worse than one that says so."
        (if (and (>= score-class 0) (< score-class (length CT_14_SCORE_KINDS)))
            (at score-class CT_14_SCORE_KINDS)
            "unknown")
    )

    (defun URC_14|PoolLabel:string (pool-id:string)
        @doc "A pool's human label. THE CHAIN STORES NONE -- `AQP|Schema` has no name field, and \
            \ the id's stem is what the operator typed at issuance, so it is the only human \
            \ string there is. Same rule the anchors slice uses for an anchor's label."
        (let ((ref-U|LST:module{StringProcessorV2} U|LST))
            ;;`UC_SplitString` takes the SPLITTER first and the subject second -- the opposite
            ;;order to the obvious guess, and an argument order a type checker cannot catch
            ;;because both are strings.
            (at 0 (ref-U|LST::UC_SplitString "-" pool-id))
        )
    )

    (defun URC_14|ScoreDefinition:object (score-id:string)
        @doc "A score's DEFINITION -- what it is, independent of any account. Shared by the \
            \ catalogue and by every per-user row, so the two can never disagree about what a \
            \ score is while disagreeing only about whose numbers are shown."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (let
                (
                    (triplet-id:string (ref-SCR::UR_SCR|ScoreTripletId score-id))
                    (aqpool:string (ref-SCR::UR_SCR|ScoreAqpoolLink score-id))
                )
                {"score-id"        : score-id
                ;;The id IS the name. `SCR|Schema` has no name field and the issuing entrypoints
                ;;take a human string as the id's stem.
                ,"label"           : (URC_14|PoolLabel score-id)
                ,"owner"           : (ref-SCR::UR_SCR|ScoreOwnerKonto score-id)
                ,"score-class"     : (ref-SCR::UR_SCR|ScoreClass score-id)
                ,"kind"            : (URC_14|ScoreKind (ref-SCR::UR_SCR|ScoreClass score-id))
                ,"precision"       : (ref-SCR::UR_SCR|ScorePrecision score-id)
                ;;SINGULAR AND PERMANENT. A BAR fvt-link means this score is admitted NOWHERE and
                ;;therefore earns nobody anything -- a state the catalogue must be able to show,
                ;;because a perfectly well-defined score can be economically inert.
                ,"fvt-link"        : (ref-SCR::UR_SCR|ScoreFvtLink score-id)
                ,"boost-class-link": (ref-SCR::UR_SCR|ScoreBoostClassLink score-id)
                ;;THE FOREIGN BOOST LINK -- the score whose BASE this score's boost is computed
                ;;from, or BAR when it is its own primary. This is NOT the boost-class link above:
                ;;that names a group of boosters, this names another SCORE.
                ;;
                ;;IT IS THE ONLY RELATIONSHIP THREE SIBLING SCORES HAVE BEFORE A TRIPLET EXISTS.
                ;;`AQP-BOOT` Step 6 issues Bronze/Silver/Golden as three class-0 scores pointing
                ;;their boost-links at Silver; `C_IssueTriplet` is Step 11, so between the two the
                ;;chain holds a boost CHAIN and no triplet row at all -- measured on mainnet
                ;;2026-10-05: `SCR|T|Triplet` has zero keys while the three links are live. A
                ;;client with only `triplet-id` to go on can show those three only as unrelated
                ;;singles, which is exactly what they are not.
                ,"boost-link"      : (ref-SCR::UR_SCR|ScoreBoostLink score-id)
                ;;The LP leg these class-0 scores are denominated in. BAR for classes 1-4 by
                ;;construction (`UEV` on issuance enforces it), so it doubles as the second half
                ;;of a chain's identity: siblings share a denominator.
                ,"lp-denominator"  : (ref-SCR::UR_SCR|ScoreLpDenominator score-id)
                ,"deb-boost"       : (ref-SCR::UR_SCR|ScoreDebBoost score-id)
                ,"in-triplet"      : (ref-SCR::UR_SCR|ScoreTriplet score-id)
                ,"triplet-id"      : triplet-id
                ;;A DIRECT READER, NOT A DERIVATION. A TRUE triplet is one whose rungs form a
                ;;closed boost ring: ONE HUB carrying the staked base and two ADDITIVE SATELLITES
                ;;whose base is 0 and which earn only what their own boosters make against the
                ;;hub's base. That is what a client needs it for -- a zero on a satellite is
                ;;EXPECTED, not a missing position.
                ;;CORRECTED 2026-10-09. This said a true triplet's weight "comes from maintained
                ;;LANE WEIGHTS rather than a deb product, so it is deb-independent, cannot go
                ;;stale, and `CC_UnstaleMyScores` no-ops on it". All three clauses are now false:
                ;;`URC_ComputeTripletLanes` reads the legs' deb-scores, `URC_ScoreEntityUserWeight`
                ;;reads that sum LIVE, and the true-triplet short-circuit was removed from
                ;;`URC_FvtMemberDebNeedsFix` -- so a true triplet CAN go stale and IS repaired.
                ;;The first draft of this field inferred the property from the three rungs'
                ;;boost-links; `UR_SCR|TripletTrueTriplet` answers it outright.
                ,"true-triplet"    : (if (ref-SCR::URC_TripletExists triplet-id)
                                         (ref-SCR::UR_SCR|TripletTrueTriplet triplet-id)
                                         false)
                ;;THE STAKING ASSET IS NOT ON THE SCORE. `SCR|Schema` says so in as many words:
                ;;"No separate scr-asset on the score. Staking asset is defined on the AQP pool.
                ;;Resolve Score -> aqpool-link -> Pool -> asset-id." So this is a two-hop
                ;;resolution, and it is done HERE so that four clients cannot each get it wrong.
                ;;
                ;;A BAR aqpool-link means the score is employed by no pool, which is a real and
                ;;showable state -- not an error -- so the asset answers BAR rather than aborting.
                ,"aqpool-link"     : aqpool
                ,"asset-id"        : (if (= aqpool (ref-U|CT::CT_BAR))
                                         (ref-U|CT::CT_BAR)
                                         (ref-AQP::UR_AQP|PoolAssetId aqpool))
                ;;THE AGGREGATOR'S CLASS -- farm(0) / vault(1) / treasury(2). Read from RPS,
                ;;which owns the FVT row. Guarded on the link for the same reason as the asset:
                ;;a score admitted nowhere has no aggregator to have a class.
                ;;
                ;;THERE IS NO FVT NAME ON CHAIN, anywhere -- no field and no reader. The client
                ;;derives a label from the id's stem, exactly as it does for pools and scores.
                ,"fvt-class"       : (if (= (ref-SCR::UR_SCR|ScoreFvtLink score-id)
                                            (ref-U|CT::CT_BAR))
                                         -1
                                         (ref-RPS::UR_FVT|FvtClass
                                             (ref-SCR::UR_SCR|ScoreFvtLink score-id)))
                ;;TOTALS ACROSS EVERYBODY, not this account's. Shown so a holder can see what
                ;;share of a score they hold, which a bare personal figure cannot convey.
                ,"total-base"      : (ref-SCR::UR_SCR|ScoreTotalBaseScore score-id)
                ,"total-deb"       : (ref-SCR::UR_SCR|ScoreTotalDebScore score-id)
                ,"holders"         : (ref-SCR::UR_SCR|ScoreNzsCount score-id)}
            )
        )
    )

    (defun URC_14|TripletRungs:[string] (triplet-id:string)
        @doc "A triplet's three score ids in SLOT order. The slots are ids only, NOT boost roles \
            \ -- the schema says so in as many words -- so bronze/silver/golden here name \
            \ positions and imply no ranking. Answers an empty list for a non-triplet rather \
            \ than aborting, so a caller can ask unconditionally."
        (let ((ref-SCR:module{AcquisitionScoresV17} AQP-SCORE))
            (if (ref-SCR::URC_TripletExists triplet-id)
                [(ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id)
                 (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id)
                 (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id)]
                [])
        )
    )

    (defun URH_14|AllScoreEntities:[object] ()
        @doc "B view -- every score entity on chain, with its definition and its triplet \
            \ membership. \
            \ \
            \ TRIPLETS ARE DERIVED, NOT ENUMERATED. `SCR|T|Triplet` has no enumerator, but every \
            \ score carries `triplet-id`, so walking the scores finds every triplet that has a \
            \ member -- which is every triplet that can matter to anyone. A triplet with no \
            \ member scores would be invisible here and is also inert."
        (let ((ref-SCR:module{AcquisitionScoresV17} AQP-SCORE))
            (map (lambda (s:string)
                     (let ((def:object (URC_14|ScoreDefinition s)))
                         (+ def {"rungs": (URC_14|TripletRungs (at "triplet-id" def))})))
                 (ref-SCR::URH_SCR|AllScoreIds))
        )
    )

    (defun URC_14|MyScoreInPool:object (account:string pool-id:string score-id:string)
        @doc "One account's standing in ONE score of ONE pool, with the definition alongside. \
            \ \
            \ The three figures are BASE, BOOST and the deb-multiplied TOTAL -- see the module \
            \ header: `boosted-score` is the BOOST, not a running total. `deb-multiplier` is \
            \ derived rather than read because the chain stores no such field; it is what the \
            \ tier did to (base + boost), and 1.0 when there is nothing to divide."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (let
                (
                    (base:decimal (ref-SCR::UR_U-SCR|UserScoreBaseScore account pool-id score-id))
                    (boost:decimal (ref-SCR::UR_U-SCR|UserScoreBoostedScore account pool-id score-id))
                    (deb:decimal (ref-SCR::UR_U-SCR|UserScoreDebScore account pool-id score-id))
                )
                (+ (URC_14|ScoreDefinition score-id)
                   {"pool-id"        : pool-id
                   ,"pool-label"     : (URC_14|PoolLabel pool-id)
                   ,"base"           : base
                   ,"boost"          : boost
                   ,"final"          : deb
                   ,"deb-multiplier" : (if (> (+ base boost) 0.0)
                                           (/ deb (+ base boost))
                                           1.0)
                   ;;THE RUNGS, so a per-user row is as identifiable as a catalogue row. The
                   ;;slots are IDS ONLY and imply no ranking -- the schema is explicit that
                   ;;bronze/silver/golden are positions, not boost roles. Empty for a single
                   ;;score, which is what `URC_14|TripletRungs` answers for a BAR triplet-id.
                   ,"rungs"          : (URC_14|TripletRungs
                                           (ref-SCR::UR_SCR|ScoreTripletId score-id))
                   ;;THE REPAIR FLAG, read rather than inferred. A client that guessed staleness
                   ;;from the numbers would be wrong both ways: a legitimately zero score looks
                   ;;stale, and a stale one that happens to match looks fresh.
                   ,"needs-sync"     : (ref-SCR::URC_U-SCR|UserScoreDebStale account pool-id score-id)})
            )
        )
    )

    (defun URC_14|ScoreEntityFull:object (account:string pool-id:string score-id:string)
        @doc "ONE score entity, in full -- the screen behind a row click. \
            \ \
            \ It is `URC_14|MyScoreInPool` plus the fields that only a detail view needs, and \
            \ it is a SEPARATE function for a cost reason rather than a tidiness one: these \
            \ extra reads are per-entity, and folding them into the shared definition would \
            \ multiply them across every row of the catalogue and of the A view. \
            \ \
            \ WHAT IT CANNOT ANSWER, and the client must not pretend otherwise: \
            \ \
            \ - `my-stamped-generation`. `AcquisitionScoresV2` declares \
            \   `UR_SCR|ScoreVacateGeneration` for the SCORE but no stamped-generation reader \
            \   for the USER row, so the pair cannot be shown side by side. This is not a loss: \
            \   `URC_U-SCR|UserScoreDebStale` already answers the only decidable question -- is \
            \   my row invalidated -- and the raw counters were informational either way. \
            \ \
            \ - the BOOST SOURCES and the account's aggregate promille. Those live in AQP-ANK \
            \   and are the anchors slice's subject; `O-UI-THIRTEEN` answers them. A client \
            \   wanting both asks for both in ONE request, which costs one round trip, rather \
            \   than this module reaching across a boundary it has no reason to own."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (+ (URC_14|MyScoreInPool account pool-id score-id)
               {;;THE [Mu] MANAGEMENT FLAGS. `can-upgrade` false means the score's settings are
                ;;frozen for good -- a manager pressing an edit button would be refused by the
                ;;chain, so the client disables it instead of charging for the refusal.
                "can-upgrade"       : (ref-SCR::UR_SCR|ScoreCanUpgrade score-id)
               ,"can-change-owner"  : (ref-SCR::UR_SCR|ScoreCanChangeOwner score-id)
               ,"i-am-owner"        : (= account (ref-SCR::UR_SCR|ScoreOwnerKonto score-id))
                ;;A FOREIGN BOOST-LINK CHANGES WHAT EVERY NUMBER MEANS. When non-BAR this score
                ;;is an ADDITIVE SATELLITE: its own base is stored as 0 and the promille applies
                ;;to the HUB's user base, so the row holds boost ONLY. A client showing
                ;;base+boost without saying so is showing a figure that does not mean what the
                ;;label claims -- and specifically must not imply a staked unit is worth anything
                ;;here, because without a booster in this score's own class it is worth zero.
                ;;BAR = own base, the normal case, and never this score itself
                ;;(`SCR|C>CREATE-BOOST-LINK-SCORE` forbids it).
               ,"boost-link"        : (ref-SCR::UR_SCR|ScoreBoostLink score-id)
                ;;THE THIRD TOTAL. The definition carries total-base and total-deb; the boosted
                ;;total completes the decomposition the module header spells out:
                ;;   base-deb + boosted-deb = deb-score.
               ,"total-boosted"     : (ref-SCR::UR_SCR|ScoreTotalBoostedScore score-id)
                ;;VACATE-v2, SHOWN BECAUSE A USER WHOSE WEIGHT VANISHED HAS NO OTHER EXPLANATION.
                ;;A fast-vacate bumps this counter and every user row stamped below it reads as
                ;;zero until re-staked. Without the counter on screen the page just shows zero.
               ,"vacate-generation" : (ref-SCR::UR_SCR|ScoreVacateGeneration score-id)
                ;;MY SHARE OF THE WHOLE SCORE, in promille, derived here so four clients cannot
                ;;each divide differently. -1.0 when the score's total is zero: there is no
                ;;share of nothing, and 0.0 would read as "you hold none of a populated score".
               ,"my-share-promille" : (let
                                          (
                                              (mine:decimal (ref-SCR::UR_U-SCR|UserScoreDebScore
                                                                account pool-id score-id))
                                              (whole:decimal (ref-SCR::UR_SCR|ScoreTotalDebScore
                                                                score-id))
                                          )
                                          (if (> whole 0.0)
                                              (* 1000.0 (/ mine whole))
                                              -1.0))
                ;;ECHOED so a detail response is self-describing: a client that cached it knows
                ;;which account it belongs to without keeping the request alongside.
               ,"account"           : account
               ,"bar"               : (ref-U|CT::CT_BAR)}
            )
        )
    )

    (defun URH_14|PoolForAsset:string (asset-id:string)
        @doc "Which AQP pool, if any, carries <asset-id> as its canonical asset -- the REVERSE \
            \ of `UR_AQP|PoolAssetId`, which AQP-POOL has no index for: a pool row stores its \
            \ own asset-id keyed BY pool-id, so there is no table that goes the other way. \
            \ \
            \ Added 2026-10-11 for the LP console (`RemoveLiquidityTab`), which already resolves \
            \ the SWPAIR behind an LP token (`SWP::UR_GetLpSwpair`) and needs this to resolve the \
            \ AQP pool-id too, for `CC_StakeTrueFungible`/`CC_StakeOrtoFungible`'s own `pool-id` \
            \ parameter. Passing a swpair there instead -- the bug this closes -- aborts with \
            \ \"No value found in table ... AQP|T|Pool for key: W|...\", because that table is \
            \ keyed on the AQP pool-id and a swpair string is never one. \
            \ \
            \ BAR means no AQP pool wraps this asset -- a real answer, not a missing one: most \
            \ swapped assets have no AQP pool at all. Scans every pool once; there is no cheaper \
            \ answer without an index this module does not own. \
            \ \
            \ !! IT RETURNS THE FIRST MATCH AND SAYS NOTHING ABOUT THE REST. Two pools may \
            \ carry one asset -- that is how a holder chooses between farms -- and this picks \
            \ whichever `URH_AQP|AllPoolIds` lists first. USE `URH_14|PoolsForAsset` unless \
            \ you already know which pool you mean; filling a stake form from this one sent a \
            \ real staker's LP to the wrong farm on 2026-11-22."
        (let*
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (hit:[string]
                    (filter (lambda (p:string) (= (ref-AQP::UR_AQP|PoolAssetId p) asset-id))
                            (ref-AQP::URH_AQP|AllPoolIds)))
            )
            (if (= (length hit) 0) (ref-U|CT::CT_BAR) (at 0 hit))
        )
    )
    (defun URH_14|PoolsForAsset:[string] (asset-id:string)
        @doc "EVERY AQP pool carrying <asset-id> as its canonical asset. The plural of \
            \ `URH_14|PoolForAsset`, and the one a caller with no pool context should use. \
            \ \
            \ WHY THE SINGULAR WAS NOT ENOUGH. It ends on `(at 0 hit)` -- the FIRST match, with \
            \ the rest discarded and nothing said about it. That was right while one asset \
            \ meant one pool, and wrong from the day a second pool was issued over the same \
            \ LP: `AQP-POOL` has no uniqueness check on the asset, deliberately, because two \
            \ pools over one token is how a holder CHOOSES which farm to stake into. \
            \ \
            \ WHAT IT COST BEFORE THIS EXISTED, 2026-11-22. `SStoaLpPool` and `DHOuroLp` both \
            \ carry `W|SSTOA-OURO-WSTOA|LP`. OuronetUI's stake form filled its `pool-id` from \
            \ the singular, so a staker standing on the SStoaLpPool page staked 1,000,000 \
            \ frozen LP into `DHOuroLp` instead. NOTHING FAILED: the transaction succeeded, \
            \ the pre-filled id was displayed as a SYSTEM value, and the pool's own positions \
            \ tab correctly showed nothing -- because there genuinely was nothing in THAT \
            \ pool. Every surface told the truth about the wrong pool. \
            \ \
            \ AN EMPTY LIST IS A REAL ANSWER, not a missing one -- most swapped assets have no \
            \ AQP pool at all. Note the difference from the singular, which answers BAR: a \
            \ caller must not test this for equality with BAR. \
            \ \
            \ Scans every pool once, same cost as the singular. There is no cheaper answer \
            \ without an asset index, which `AQP-POOL` does not own."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (filter (lambda (p:string) (= (ref-AQP::UR_AQP|PoolAssetId p) asset-id))
                    (ref-AQP::URH_AQP|AllPoolIds))
        )
    )

    (defun URC_14|LpFarmJoinProgress:object
        (account:string fvt-id:string lp-id:string)
        @doc "HOW FAR THIS ACCOUNT HAS GOT towards joining <fvt-id> with <lp-id> -- the resume\
            \ probe for the four-step registration, answered from CHAIN STATE and nothing else.\
            \ \
            \ NO CURSOR IS STORED ANYWHERE, and that is the design. Owner, 2026-12-04: the system has\
            \ to *`detect if the user has started this and resume from any step`*. A progress counter\
            \ in the browser is lost with the tab, wrong on a second device, and silently stale if a\
            \ step was taken by hand -- so completion is DERIVED, by asking the four questions the\
            \ steps answer. Re-asking always yields truth.\
            \ \
            \ THE FOUR STEPS, AND WHAT MAKES EACH ONE DONE:\
            \   1 a score entity you own whose shape EQUALS the farm template\
            \   2 an AQP pool over this LP  (ownership follows the ASSET -- see below)\
            \   3 that pool employs that score\
            \   4 that score is registered to the farm (pending) or already admitted\
            \ \
            \ STEP 2 IS DELIBERATELY NOT `a pool that employs the score` -- that is step 3. A freshly\
            \ issued pool employs nothing, so folding the two would read an interrupt between them as\
            \ `step 2 not done` and issue a SECOND POOL over the same LP. The chain permits that\
            \ (AQP-POOL has no uniqueness check on the asset, on purpose), so nothing downstream would\
            \ object.\
            \ \
            \ POOL OWNERSHIP IS NOT STORED. `URC_AqpOwnerKonto` resolves it FROM THE ASSET, so `a pool\
            \ I own` reduces to `a pool over an LP I own` -- and the caller already knows it owns the\
            \ LP, because that is why it is here. The probe therefore does not re-ask.\
            \ \
            \ PAIRS, NOT TWO INDEPENDENT SEARCHES. `URH_14|PoolsForAsset`s own @doc records what the\
            \ independent form cost: two pools over one LP is a legitimate shape, the stake form picked\
            \ the first, and 1,000,000 frozen LP went into the wrong pool with NOTHING FAILING. So the\
            \ winner here is the (score, pool) PAIR that is furthest along TOGETHER, and `rivals`\
            \ reports how many other scores also fit -- an ambiguity the caller must show rather than\
            \ resolve for the user."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (let*
                (
                    (bar:string (ref-U|CT::CT_BAR))
                    (latched:bool (ref-RPS::URC_FvtIzLatched fvt-id))
                    ;;CAN A SCORE EVEN BE BUILT? Latched, and the template still names the
                    ;;exemplar the boost wiring is derived from. A farm can be latched and
                    ;;unbuildable, which is a THIRD state the caller has to show -- not
                    ;;"step 1 pending" and not "all done".
                    (buildable:bool (ref-FVT::URC_FarmTemplateBuildable fvt-id))
                    (tpl:object (if latched (ref-RPS::URC_FarmTemplateFields fvt-id) {}))
                    ;;STEP 1 CANDIDATES — scores this account OWNS whose shape equals the
                    ;;template, by the farm's OWN comparison rather than a second opinion.
                    ;;
                    ;;OWNED, NOT HELD, and the first version got this exactly backwards. It
                    ;;used `URH_14|MyScoreEntities`, whose own @doc says *"every score this
                    ;;account HOLDS A POSITION IN"* -- and a score issued one transaction ago
                    ;;has no position in anything, so step 1 could never be detected as done.
                    ;;Measured in the fixture: Emma OWNED a freshly built score and that reader
                    ;;answered zero rows. The resume would have rebuilt her score for ever.
                    ;;
                    ;;A TRIPLET IS ONE CANDIDATE, NOT THREE. Its rungs are three rows sharing a
                    ;;`triplet-id`, and the ENTITY the farm admits is the triplet -- so rows in
                    ;;a triplet collapse to that id at type 3, and a loose score stands alone
                    ;;at type 1. `distinct` because the three rungs would otherwise each offer
                    ;;the same triplet.
                    (owned:[object]
                        (filter (lambda (r:object) (= (at "owner" r) account))
                            (URH_14|AllScoreEntities)))
                    (ents:[object]
                        (distinct
                            (map (lambda (r:object)
                                (if (at "in-triplet" r)
                                    { "t": 3, "i": (at "triplet-id" r) }
                                    { "t": 1, "i": (at "score-id" r) }))
                                owned)))
                    (fits:[string]
                        (if (not latched) []
                            (map (lambda (r:object) (at "i" r))
                                (filter (lambda (r:object)
                                    (= tpl (ref-RPS::URC_ScoreEntityTemplateFields
                                                (at "t" r) (at "i" r))))
                                    ents))))
                    ;;STEP 2 CANDIDATES — pools over this LP, BUT ONLY IF THEY ARE THIS
                    ;;ACCOUNT'S. Ownership of a class-0 pool resolves to the LP's swap-pair
                    ;;owner (`URC_AqpOwnerKontoFromClassAndAsset`), so the question is whether
                    ;;<account> owns the pair -- it is never stored on the pool row.
                    ;;
                    ;;THE FIRST VERSION SKIPPED THIS and asked only whether a pool EXISTS over
                    ;;the LP. Equivalent for the caller the flow is built for, who owns the LP
                    ;;by definition -- and wrong for everyone else: <<2P-R1c>> had a stranger
                    ;;reading STEP 2 on three pools none of which were theirs, which would have
                    ;;sent them to resume at step 3 against somebody else's pool.
                    (mine-lp:bool
                        (= (ref-SWP::UR_OwnerKonto (ref-SWP::UR_GetLpSwpair lp-id)) account))
                    (pools:[string] (if mine-lp (URH_14|PoolsForAsset lp-id) []))
                    ;;STEP 3 — the PAIRS that are actually joined, searched together.
                    (joined:[object]
                        (fold (+) []
                            (map (lambda (pid:string)
                                (map (lambda (sid:string) { "s": sid, "p": pid })
                                    (filter (lambda (sid:string)
                                        (contains sid (ref-AQP::URC_PoolActiveScoreIds pid)))
                                        fits)))
                                pools)))
                    ;;STEP 4 — of those, the one the farm already knows about.
                    (registered:[object]
                        (filter (lambda (r:object)
                            (or (ref-RPS::URC_FvtPendingExists fvt-id (at "s" r))
                                (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id (at "s" r))))
                            joined))
                    ;;THE WINNER: furthest along TOGETHER. A registered pair beats a merely
                    ;;joined one; a joined pair beats a loose score; a loose score beats
                    ;;nothing. Never "the first score" and "the first pool" resolved apart.
                    (won:object
                        (if (> (length registered) 0) (at 0 registered)
                        (if (> (length joined) 0) (at 0 joined)
                            { "s": (if (> (length fits) 0) (at 0 fits) bar)
                            , "p": (if (> (length pools) 0) (at 0 pools) bar) })))
                    (sid:string (at "s" won))
                    (pid:string (at "p" won))
                    ;;REGISTRATION ONLY COUNTS WHEN IT IS *THIS LP'S*. Both flags are gated on
                    ;;the winner having come from `joined` -- a pair whose pool carries this LP.
                    ;;
                    ;;WITHOUT THAT GATE A SPARE SCORE ANSWERS FOR A LP IT HAS NOTHING TO DO
                    ;;WITH. Step 1 is deliberately not LP-scoped (a fitting score you already
                    ;;own IS usable here, and a freshly built one has no pool and therefore no
                    ;;LP association at all), so `won` can fall back to a loose score -- and if
                    ;;that loose score happens to be admitted via ANOTHER pool, the unscoped
                    ;;form reports STEP 4 for an LP on which nothing has been done. Measured:
                    ;;ANHD owns `SStoaLpPower`, admitted to this farm through its own pool, and
                    ;;<<LFJ-3>> read `admitted: true` against a brand-new OURO/VST pair.
                    (lp-scoped:bool (> (length joined) 0))
                    (admitted:bool
                        (and lp-scoped (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id sid)))
                    (pending:bool
                        (and lp-scoped (ref-RPS::URC_FvtPendingExists fvt-id sid)))
                )
                { "latched"   : latched
                , "buildable" : buildable
                ;;THE STEP ALREADY COMPLETED, 0..4. The caller resumes at `step + 1`.
                , "step"      : (if (or admitted pending) 4
                                (if (> (length joined) 0) 3
                                (if (> (length pools) 0) 2
                                (if (> (length fits) 0) 1 0))))
                , "score-id"  : sid
                , "pool-id"   : pid
                , "pending"   : pending
                , "admitted"  : admitted
                ;;AMBIGUITY, SURFACED NOT RESOLVED. More than one fitting score, or more than
                ;;one pool over this LP, means the probe PICKED one -- and the user should be
                ;;told rather than have a choice made quietly on their behalf.
                , "rival-scores" : (length fits)
                , "rival-pools"  : (length pools)
                ;;WHETHER THE LP IS EVEN THEIRS. A false here explains a step of 0 or 1 that
                ;;would otherwise look like "nothing done yet" on a farm full of pools.
                , "owns-lp"      : mine-lp
                }
            )
        )
    )

    (defun URH_14|MyPoolIds:[string] (account:string)
        @doc "Every pool this account is a BENEFICIARY in, across all four asset kinds, deduped. \
            \ Four scans, one per tracker table -- there is no single staking table and a pool \
            \ can hold legs of more than one kind, so a stake in any of them puts the account in \
            \ that pool exactly once."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (distinct
                (map (lambda (r:object) (at "pool-id" r))
                     (+ (+ (ref-AQP::URH_AQP|DptfStakesByBeneficiary account)
                           (ref-AQP::URH_AQP|DpofStakesByBeneficiary account))
                        (+ (ref-AQP::URH_AQP|DpsfStakesByBeneficiary account)
                           (ref-AQP::URH_AQP|DpnfStakesByBeneficiary account)))))
        )
    )

    (defun URH_14|MyScoreEntities:[object] (account:string)
        @doc "A view -- every score this account holds a position in, one row per \
            \ (pool, score) pair. \
            \ \
            \ ONE ROW PER PAIR, NOT PER SCORE, because the chain keys the standing that way: the \
            \ same score in two pools is two independent positions with two independent numbers, \
            \ and summing them here would hide which pool to act on. \
            \ \
            \ VERY HEAVY -- four cross-pool scans, then a point read per (pool x score slot). \
            \ `/local` only, and it needs a generous gas limit; the anchors slice's \
            \ `URH_13|MyAnchorableAssets` measured above 150,000 and this reaches further."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            ;;ZERO ROWS ARE DROPPED. An account that has unstaked keeps a row at 0 until it is
            ;;swept, and a list of scores you do not hold is noise on the one screen whose whole
            ;;job is "what am I earning".
            (filter (lambda (r:object) (> (at "final" r) 0.0))
                (fold (+) []
                    (map (lambda (p:string)
                             (map (lambda (s:string) (URC_14|MyScoreInPool account p s))
                                  (ref-AQP::URC_PoolActiveScoreIds p)))
                         (URH_14|MyPoolIds account))))
        )
    )
)



;; ===========================================================================================
;; O-UI-FIFTEEN -- the EarningPools page. SLICE 3: DELEGATED SCORE AGGREGATORS.
;; ===========================================================================================
;; OuronetUI entity 15. Template: 01_O-UI-ONE.pact. Rules: ../RULES.md.
;;
;; REPLACES NOTHING. Slot 15 had no DPL-UR reads behind it. What it replaces is a STRING: the
;; `Delegated Score Aggregators` area renders "No reader answers this yet", which is
;; `NOT_YET_READABLE` in `src/lib/aqp/source.ts` -- honest, and empty. The components, the four
;; levels of navigation and the `AgencyRow`/`DelegationView` types were all written first, to BE
;; this module's return contract.
;;
;; ------------------------------------------------------------------------------------------
;; WHAT WAS ACTUALLY MISSING, MEASURED RATHER THAN ASSUMED
;; ------------------------------------------------------------------------------------------
;; Every FIELD the screens want was already readable. `UR_DSA-TMP|UnitScore` / `Active`,
;; `UR_DSA-AGN|*`, `UR_FVT-SEL|CaptureUnits` / `CaptureWeight` / `OracleTs`, `UR_ExternalOracle`,
;; `UR_OracleValidity`, `UR_FVT|OracleOn` -- all live. `open-gate` is not stored anywhere: it is
;; `unit-score / 2`, and the type's own comment says showing both makes the relationship visible.
;;
;; What was missing was ENUMERATION. All three DSA tables are keyed -- Template by <FVT-ID>,
;; Agency by <FVT-ID>|<Score-Entity-ID> -- so nothing outside AQP-DSA could discover a vault or
;; an agency, and every working reader was unreachable for want of an id. PureV35 added the three
;; `URH_DSA|*` enumerators to the module that owns those tables, which is why this file can exist
;; without a single cross-module `keys` (RULES rule 3). Every scan below is somebody else's,
;; reached by `::`.
;;
;; ------------------------------------------------------------------------------------------
;; EFFECTIVE CAPTURE IS MIRRORED HERE, AND PINNED EQUAL TO THE ORIGINAL
;; ------------------------------------------------------------------------------------------
;; `RPS::URC_MemberEffectiveCapture` is the authority and is MODULE-ONLY -- not on
;; `AcquisitionRewardPerShareV9` -- so no modref can reach it. The alternatives were to bump that
;; interface (a cascade measured at 14 modules, for one reader) or to recompute from the four
;; inputs, all of which ARE declared:
;;
;;     effective = 0.0  when  external-oracle is ON and (now - oracle-ts) > oracle-validity
;;                 capture-weight  otherwise
;;
;; Recomputing is chosen, and RULES rule 10 says what that obliges: a hand-copied rule drifts,
;; so the test does not assert that `URC_15|EffectiveCapture` returns something plausible -- it
;; asserts it EQUALS `URC_MemberEffectiveCapture` on a live member, on a stale one, and with the
;; global oracle both ON and OFF. The moment the authority changes, the mirror fails.
;;
;; THE GLOBAL ORACLE IS CURRENTLY **OFF** ON MAINNET (`UR_ExternalOracle` -> false) while the
;; Custodians vault has `oracle-on` TRUE. That is the V33 path -- an agency earns from its stake
;; when the oracle is off -- and it is the branch the UI fixture never showed, because
;; `devDelegation` sets `oracleEnabledGlobally: true`. The live screen exercises the other one.
;;
;; ------------------------------------------------------------------------------------------
;; "MY STAKE" IS RECONSTRUCTED FROM THE OTHER SIDE, exactly as O-UI-FOURTEEN does
;; ------------------------------------------------------------------------------------------
;; `DSA|Agency` stores no pool-id, and a triplet has no `ScoreAqpoolLink` -- the link is per RUNG.
;; Storing one was costed first: adding `pool-id` to `DSA|Agency` means bumping
;; `AcquisitionSchemasV8`, which three interfaces name at interface level, giving 4 interface
;; bumps over 2 waves and 14 modules redeploying. For one field, on a live chain.
;;
;; FOURTEEN already answers the same shape of question without any of that, and says so in its
;; own header: `SCR|T|UserScore` is keyed by a TRIPLE with no enumerator, so it goes
;; account -> stakes-by-beneficiary -> distinct pools -> that pool's score slots. A delegation IS
;; a stake into the pool whose score entity is the agency triplet, so the same walk answers it.
;; `URH_15|MyDelegatedPools` is that walk, and the UI intersects its `score-ids` with the agency
;; triplets it already holds.
;;
;; ------------------------------------------------------------------------------------------
;; ONE COMPOSER, AND IT IS NOT `try`-WRAPPED (RULES rules 4 and 5)
;; ------------------------------------------------------------------------------------------
;; Rule 5 is absolute: a `try` body runs in read-only mode where `keys` and `select` are
;; disallowed, so anything reaching a scan cannot sit in a try-composer. `URH_15|Delegation`
;; reaches three of them and is therefore a plain `URH_`, with the cost legible in the prefix.
;;
;; Rule 4 says per-panel, not per-page -- and it is obeyed rather than waived. Each panel below
;; is its own function and each is independently callable (rule 7). The composer exists because
;; all three consumers -- `DelegatedAggregatorsTab` and `DelegationMgmt` twice -- read
;; `d.vaults`, `d.agenciesByVault` and `d.oracleEnabledGlobally` from ONE object, and because the
;; delegation view is a single failure domain: no vault list means no agencies means no page.
;; That is not the dashboard's forty unrelated bindings, which is the case rule 4 was written for.
;;
;; `agencies-by-vault` is a LIST OF PAIRS, not a map: Pact objects take literal keys, so a
;; `Record<fvtId, AgencyRow[]>` has to be assembled client-side. `source.ts` does that in the
;; adapter, which is the only place in the UI that knows this module's wire shape.
;; ===========================================================================================

;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-FIFTEEN GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiFifteenV2)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-FIFTEEN           (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_FIFTEEN_ADMIN)))
    (defcap GOV|O_UI_FIFTEEN_ADMIN ()       (enforce-guard GOV|MD_O-UI-FIFTEEN))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{5.3}  Read

    (defun URC_15|OracleConfig:object ()
        @doc "The two PROTOCOL-WIDE oracle settings, which are not per-vault: whether external \
            \ oracle checking is on at all, and the freshness horizon in seconds. Cheap -- no \
            \ scan -- so unlike everything else here this one is safe inside a `try`."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            {"enabled-globally" : (ref-RPS::UR_ExternalOracle)
            ,"window-seconds"   : (ref-RPS::UR_OracleValidity)}
        )
    )

    (defun URC_15|EffectiveCapture:decimal (fvt-id:string score-entity-id:string)
        @doc "The capture weight that actually counts at inject: the stored weight, or 0.0 when \
            \ the global oracle is ON and the member's last write is older than the validity \
            \ window. MIRRORS `RPS::URC_MemberEffectiveCapture`, which is module-only and so \
            \ unreachable by modref -- see this file's header for why mirroring beat bumping \
            \ `AcquisitionRewardPerShareV9`, and note that the test asserts EQUALITY with the \
            \ original rather than plausibility."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            ;;ASK, DO NOT RE-IMPLEMENT (PureV42). This was a HAND COPY of
            ;;`URC_MemberEffectiveCapture` -- read the stored weight, zero it when the oracle is
            ;;on and the write has expired -- and it was the FOURTH reader of one quantity, each
            ;;with its own copy of the rule.
            ;;
            ;;WHAT THE COPY COST. PureV41 made the real function DERIVE from the score with the
            ;;oracle off; this copy went on reading the mirror, so the agency row kept showing
            ;;`capture 0.0 / 19 units` while the chain had already agreed the member was worth 19.
            ;;A read module that reimplements a rule is a claim that can go quietly wrong about
            ;;the module it is describing, which is the one thing a read module must not do.
            (ref-RPS::URC_MemberEffectiveCapture fvt-id score-entity-id)
        )
    )

    (defun URC_15|AgencyPool:string (score-entity-id:string)
        @doc "The acquisition pool behind an agency, or empty when its rungs are not employed. \
            \ \
            \ A TRIPLET HAS NO POOL LINK -- `UR_SCR|ScoreAqpoolLink` is keyed by SCORE id and a \
            \ triplet groups three of them. Measured against chain: the link resolves for \
            \ `AncientHoldingsBronze-...` and answers nothing for the triplet containing it. The \
            \ three rungs are admitted to one pool as a unit, so the first answers for all. \
            \ \
            \ RESOLVED HERE RATHER THAN FROM THE CALLER'S STAKES, which was the first cut: that \
            \ only reveals the pool to someone already holding a position in it, and the user who \
            \ needs the id is the one deciding whether to take one."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            ;;`UC_SplitString` takes the SPLITTER first and the subject second -- the opposite of
            ;;the obvious guess, and an argument order no type checker catches because both are
            ;;strings. `URC_14|PoolLabel` carries the same warning for the same reason.
            (let ((parts:[string] (ref-U|LST::UC_SplitString "|" score-entity-id)))
                (if (< (length parts) 2)
                    ""
                    (try "" (ref-SCR::UR_SCR|ScoreAqpoolLink (at 1 parts)))
                )
            )
        )
    )
    (defun URC_15|Agency:object (fvt-id:string agency:object)
        @doc "One agency row, enriched. Takes the raw row from `URH_DSA|AgenciesOfVault` rather \
            \ than re-reading it, so the per-vault and per-operator panels share one shape and \
            \ one definition of what an agency looks like on screen. \
            \ \
            \ `oracle-ts` is returned RAW. The age in seconds is the UI's to compute, because \
            \ only the caller knows what 'now' is for the frame it is rendering -- a reader that \
            \ baked in `block-time` would hand back a number that is already stale."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DSA:module{DsaV10} AQP-DSA)
                (see:string (at "score-entity-id" agency))
            )
            {"score-entity-id"          : see
            ,"operator-konto"           : (at "operator-konto" agency)
            ,"fee-per-mille"            : (at "fee-per-mille" agency)
            ,"nodes"                    : (at "nodes" agency)
            ,"uptime"                   : (at "uptime" agency)
            ;;THE LIVE DERIVATION, NOT THE STORED COLUMN -- declared on DsaV9 for exactly this.
            ;;`UR_FVT-SEL|CaptureUnits` is the ORACLE'S last word and reads 0 until it first
            ;;runs, so an agency holding 369,920 quintessence against a 20,000 unit score
            ;;rendered "0 units" while `URC_CaptureUnits` answered 18. The stored field was not
            ;;wrong; it was the wrong field.
            ;;
            ;;AND IT IS ORACLE-AWARE, which is why no column can stand in for it: capped at the
            ;;node count while checking is ON, floor(Q / unit-score) while it is OFF -- and that
            ;;fallback IS how an agency earns from its stake when no oracle runs.
            ,"capture-units-ideal"      : (ref-DSA::URC_CaptureUnits fvt-id see)
            ,"capture-weight-effective" : (URC_15|EffectiveCapture fvt-id see)
            ,"quintessence"             : (ref-DSA::URC_AgencyQuintessence see)
            ,"oracle-ts"                : (ref-RPS::UR_FVT-SEL|OracleTs fvt-id see)
            ,"pool-id"                  : (URC_15|AgencyPool see)}
        )
    )

    ;; [URH] heavy-read -- each reaches a scan and so may NOT be placed inside a `try`
    ;;
    (defun URH_15|Vaults:[object] ()
        @doc "Every delegation vault, one row per screen row. `open-gate` is DERIVED, not read: \
            \ it is `unit-score / 2` and is stored nowhere. `agency-count` costs one select per \
            \ vault, which is what makes the vault list a `URH_` rather than a point read."
        (let
            (
                (ref-DSA:module{DsaV10} AQP-DSA)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT)
            )
            (map
                (lambda (v:string)
                    (let ((u:integer (ref-DSA::UR_DSA-TMP|UnitScore v)))
                        {"fvt-id"       : v
                        ,"unit-score"   : u
                        ,"open-gate"    : (/ u 2)
                        ,"active"       : (ref-DSA::UR_DSA-TMP|Active v)
                        ,"oracle-on"    : (ref-FVT::UR_FVT|OracleOn v)
                        ,"agency-count" : (length (ref-DSA::URH_DSA|AgenciesOfVault v))}
                    )
                )
                (ref-DSA::URH_DSA|AllVaultIds)
            )
        )
    )

    (defun URH_15|AgenciesOfVault:[object] (fvt-id:string)
        @doc "Every agency inside one delegated aggregator, enriched for display."
        (let
            (
                (ref-DSA:module{DsaV10} AQP-DSA)
            )
            (map (lambda (a:object) (URC_15|Agency fvt-id a))
                 (ref-DSA::URH_DSA|AgenciesOfVault fvt-id))
        )
    )

    (defun URH_15|MineToRun:[object] (operator:string)
        @doc "Every agency <operator> runs, across ALL vaults -- the operator's own view. \
            \ Carries `fvt-id` and the vault's `active` flag, which the per-vault panel does not \
            \ need and this one cannot work without: the caller has no vault context here."
        (let
            (
                (ref-DSA:module{DsaV10} AQP-DSA)
            )
            (map
                (lambda (a:object)
                    (let ((f:string (at "fvt-id" a)))
                        (+ {"fvt-id"       : f
                           ,"vault-active" : (ref-DSA::UR_DSA-TMP|Active f)}
                           (URC_15|Agency f (+ a {"operator-konto": operator})))
                    )
                )
                (ref-DSA::URH_DSA|AgenciesOfOperator operator)
            )
        )
    )

    (defun URH_15|MyDelegatedPools:[object] (account:string)
        @doc "The account's SF stakes with each pool's active score slots attached -- the raw \
            \ material for 'my delegation in this agency'. \
            \ \
            \ RECONSTRUCTED FROM THE OTHER SIDE, because there is nothing to look up: an agency \
            \ stores no pool-id and a triplet has no pool link. This is the identical walk \
            \ O-UI-FOURTEEN uses for 'my scores' and for the identical reason. The caller \
            \ intersects `score-ids` with the agency triplets it already holds; doing that join \
            \ here would mean scanning every vault again to learn which triplets exist."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (map
                (lambda (r:object)
                    {"pool-id"   : (at "pool-id" r)
                    ,"dpsf-id"   : (at "dpsf-id" r)
                    ,"balance"   : (at "balance" r)
                    ,"score-ids" : (ref-AQP::URC_PoolActiveScoreIds (at "pool-id" r))}
                )
                (ref-AQP::URH_AQP|DpsfStakesByBeneficiary account)
            )
        )
    )

    (defun URH_15|Delegation:object (account:string)
        @doc "The whole delegated view in one call -- what `aqpSource.delegation()` binds to. \
            \ \
            \ NOT `try`-WRAPPED, and it cannot be: it reaches three scans, and a `try` body runs \
            \ in read-only mode where `keys` and `select` are disallowed (RULES rule 5). Every \
            \ part below is also exposed on its own, so a caller that wants one panel is not \
            \ obliged to pay for the page."
        (let
            (
                (vaults:[object] (URH_15|Vaults))
            )
            {"vaults"             : vaults
            ,"agencies-by-vault"  : (map (lambda (v:object)
                                            {"fvt-id"   : (at "fvt-id" v)
                                            ,"agencies" : (URH_15|AgenciesOfVault (at "fvt-id" v))})
                                         vaults)
            ,"my-delegated-pools" : (URH_15|MyDelegatedPools account)
            ,"oracle"             : (URC_15|OracleConfig)}
        )
    )
)


