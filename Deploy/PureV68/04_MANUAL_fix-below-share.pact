;; ---------------------------------------------------------------------------
;; SYMBOL RENAMED AFTER THIS ARTEFACT SHIPPED, 2026-12-21.
;;
;; This file was SENT as part of PureV68 and called `AQP-DOM.URHC_BelowShare`. That
;; function was renamed to `URC_BelowShare` in PureV76: it contains no `select`,
;; `keys` or `fold-db`, so the `URHC_` prefix -- the SCAN band -- was false, and the
;; false cost signal propagated to every entrypoint that reaches it.
;;
;; THE REFERENCE IS UPDATED RATHER THAN LEFT STALE, and the reason is narrow: this
;; file is LOADED by `REPL/Stage_02/[6.2.18]_AQP-EVICT.repl` <<V68-ART1>>, whose
;; whole purpose is to prove every shipped repair artefact still PARSES AND RESOLVES
;; EVERY SYMBOL. Left alone it would fail that guard -- and it would fail on chain
;; too, since after PureV76 the old name does not exist there either.
;;
;; WHAT IS *NOT* CHANGED: the arguments, the derivation and the figures. Only the
;; name of a function that was renamed under it. The historical module SNAPSHOTS in
;; Deploy/PureV56, V59, V63, V67 and elsewhere still carry the old name and are
;; LEFT ALONE -- they are records of what was deployed, nothing loads them, and
;; editing a record to match a later tree is how a record stops being one.
;; ---------------------------------------------------------------------------
;; ---------------------------------------------------------------------------
;; PureV68 · STEP 4 · RESTORE THE RAW SHARE ON FOUR RESTITUTED CLAIMS
;;
;; UNRELATED TO THE COUNTERS. This repairs a defect in PureV67's OWN repair, and
;; it is mine: `05_MANUAL_fixup-pvesta-restitution.pact` relocated 70.426873150261
;; PVESTA back into StoicismVault's lane and wrote each holder's `pending-rewards`
;; -- and nothing else. It never wrote `below-share`.
;;
;; WHY THAT MISPAYS. On a DOMINANCE_SPLIT lane `XI_1|DominanceSplitPay` computes
;;     own-above = own - URHC_BelowShareOfPayout(..., own)
;;     raw-base  = payout - above-base
;; and `URHC_BelowShareOfPayout` is the BANKED `below-share` plus a replay of the
;; epochs since `last-epoch`. With `below-share` at 0 the entire restituted amount
;; falls through to the ABOVE leg -- Condensed -- for holders who are wholly or
;; largely BELOW their Dominance Point. Measured on chain: the four claims pay
;; 39.408132345679012345679003 Raw and 173.504127940991248790411761 Condensed,
;; where the correct split is 152.417107468940816342598075 Raw and
;; 60.495152817729444793492692 Condensed. Per the contract's own note, Raw reaches
;; `C_MintFrozenVesta` at up to 2.25x where Condensed reaches `C_MintBlessedVesta`
;; at 1:1, so this is real value in the wrong leg.
;;
;; NONE OF THE FOUR HAS COLLECTED, so a row write fixes it completely -- no token
;; surgery. (A fifth restituted claim, on OuroLpFarm, reads pending 0 / own 0: it
;; was already collected at below-share 0 and CANNOT be repaired this way. It is
;; deliberately not in this file and needs a separate token-level decision.)
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; ADDITIVE AND CLAMPED, NOT ABSOLUTE -- and that is not caution, it is measured
;; ──────────────────────────────────────────────────────────────────────────────
;; The live state MOVED during diagnosis: one holder unstaked mid-analysis, his
;; figure went 774 -> 614, a settle ran, and `below-share` went 0 -> 7.078189...
;; with `last-epoch` 2 -> 3. An absolute write computed before that would have
;; DESTROYED the 7.078 that had just been banked correctly. So this file adds the
;; missing historical share to whatever is there now and clamps to `pending`.
;;
;; EVERY FIGURE IS DERIVED ON CHAIN, for the reason the owner gave:
;;     restituted   = pending - below-share          (the part never credited)
;;     hist-weight  = restituted / rps-after(epoch 2) (the weight it accrued at)
;;     delta        = URHC_BelowShare(0 -> 2) at that weight -- the CONTRACT's own
;;                    arithmetic, not a reimplementation of it
;; The reconstruction self-validates: two of the four holders never moved and
;; their derived historical weight comes back at EXACTLY their current figure
;; (437.9999999999 and 456.0000000000), which is what makes the method credible
;; for the two who did move.
;; ---------------------------------------------------------------------------

;; ##########################################################################
;; SEND THIS ONCE. IT IS NOT IDEMPOTENT.
;;
;; The derivation reconstructs each holder's historical weight from
;; `pending - below-share`, which BEFORE the repair is the un-credited
;; restitution and AFTER it is the legitimate ABOVE share. Re-running therefore
;; derives a fresh delta from already-corrected state and ADDS IT AGAIN, walking
;; the Raw share up toward 100% and overpaying the holder at the Forge.
;;
;; The clamp to `pending` stops it exceeding the claim, so a second send cannot
;; create value out of nothing -- but it would still mis-split a correct row.
;;
;; HOW TO TELL IF IT HAS RUN: read `below-share` for the four holders. If each
;; equals its full `pending` (and the one partly-above holder reads
;; 39.078189300411522633744854 against a pending of
;; 60.440316904938765516758832, i.e. 64.6% Raw) then it is DONE -- do not resend.
;; ##########################################################################

(namespace "ouronet-ns")

(let
    (
        (FVT:string "StoicismVault-VbI5pmK2CWEf")
        (SID:string "StoicPower-8dDr4Cq6glCH")
        (LANE:string "PVESTA-U5CAW3ZhwPuD")
        (HOLDERS:[string]
            [
                "Ѻ.A0ěьπΨтÎșπЦĐđŽ6ЫêÀεÅĐȘдÞЩ4Ł2ďй5žömiτsλÚÇдěÒaV₱ÏûιЩД₳îJÍşыyÜŹżęìvAЙsÄ¢ÿnΦIťQůЮ7ĄвaèďíoáнõÎLJθÆEáПiXÿÒÀĘ14цU1çΞêSťüIψчèι₱ê9ŽчΓüЦrÀÓμĆ99κQťqPÖшŮ1ÈČSĐŁÌбÝàŞbPσŃĎ8ĄW"
                "Ѻ.ÃěqÒřщюãovÊΦиν6žтŃñĐMrî¥ÜNÚфî6WLnëѺąöÙЙÂRжUč7eдiÒöbJŻ₳pĆνÛ¢νΛ∇мęqZβłωõĚЫłзȚdtbΨαÇπЬШź1Õ6νσSъПgúΞáejTÑěδK¥õfäĘ3ęìțã₱8H∇уYêŽvXÍЪÀуyΓШąΘČψxÉψýÈœЖPΓÈăjтüdGãLΠςЛùÈČф"
                "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî"
                "Ѻ.œâσzüştŒhłσćØTöõúoвþçЧлρËШđюλ2ÙPeжŘťȚŤtθËûrólþŘß₿øuŁdáNÎČȘřΦĘbχλΩĄ¢ц2ŹθõĐLcÑÁäăå₿ξЭжулxòΘηĂœŞÝUËcω∇ß$ωoñД7θÁяЯéEU¢CЮxÃэJĘčÎΠ£αöŮЖбlćшbăÙЦÎAдŃЭб$ĞцFδŃËúHãjÁÝàĘSt"
            ])
    )
    (if (= (at "chain-id" (chain-data)) "0")
        (let
            ((rps2:decimal (ouronet-ns.AQP-DOM.UR_EpochRpsAfter FVT LANE "|" 2))
             (prec:integer (ouronet-ns.DPTF.UR_Decimals LANE)))
            (acquire-module-admin ouronet-ns.RPS)
            (map
                (lambda (u:string)
                    (let*
                        (
                            (pend:decimal (ouronet-ns.RPS.UR_FVT-RU|PendingRewards u FVT SID LANE))
                            (bel:decimal  (ouronet-ns.RPS.UR_FVT-RU|BelowShare u FVT SID LANE))
                            (restituted:decimal (- pend bel))
                            (hist:decimal (if (> rps2 0.0) (/ restituted rps2) 0.0))
                            (delta:decimal
                                (ouronet-ns.AQP-DOM.URC_BelowShare FVT LANE "|" 0 2
                                    hist hist (ouronet-ns.AQP-DOM.URC_UserDominanceFactor u) prec))
                            ;;CLAMPED TO `pending`: the Raw share of a claim can never exceed the
                            ;;claim. `XI_1|DominanceSplitPay` clamps again on the way out, so this
                            ;;is belt and braces on the one number that must not be inflated.
                            (fixed:decimal (if (> (+ bel delta) pend) pend (+ bel delta)))
                        )
                        (if (> delta 0.0)
                            (update ouronet-ns.RPS.FVT|T|RPS|User
                                (concat [u "|" FVT "|" SID "|" LANE])
                                {"below-share": fixed})
                            "nothing historical to restore for this holder")))
                HOLDERS)
            (format "BELOW-SHARE RESTORED on {} holder(s) of {}|{}" [(length HOLDERS) FVT LANE])
        )
        "not chain 0 -- Primal Vesta lanes exist only here"
    )
)
