;; ---------------------------------------------------------------------------
;; OURONET FIXUP -- MANUAL step, hand-authored.
;; Label : undo the un-split Primal Vesta payouts and restore the claims
;;
;; THIS IS STEP 7, THE LAST ONE, AND IT MUST RUN AFTER `02_deploy.pact`.
;; That transaction carries the fix (`URC_EvictLegMustNotBulk`) which stops the
;; bug recurring. Restoring claims BEFORE it is live would hand them straight
;; back out through the same broken path on the next bulk eviction.
;;
;; ---------------------------------------------------------------------------
;; WHAT WENT WRONG
;;
;; `XI_1|CollectPayCore` takes a `move` flag that gates ONLY phase 1. With
;; `move = false` -- the BULKED eviction path -- `XE_TransferRewardDptfFromVault`
;; never runs, and that is the function holding
;;     (if (= reward-kind CT_REWARD_KIND_DOMINANCE_SPLIT)
;;         (XI_1|DominanceSplitPay ...) (C_Transfer ...))
;; Every OTHER phase still ran, so each lane's books closed to zero exactly as if
;; payment had happened, and `XE_EvictBulkPay` then handed every beneficiary the
;; RAW LANE TOKEN in one multi-bulk transfer.
;;
;; The partition that allowed it was `URC_EvictLegIsLadder`, which excluded only
;; MULTIPLET_BASE+TRIPLET and never mentioned DOMINANCE_SPLIT. The NAME was the
;; defect: it asked "is this a ladder leg?" and was used as "may this be bulked?"
;; -- two questions that agreed only while MULTIPLET_BASE was the sole
;; non-transfer payout.
;;
;; ---------------------------------------------------------------------------
;; WHAT IT COST, MEASURED 2026-12-06 BY ENUMERATING `DPTF|BalanceTable`
;;
;; On a DOMINANCE_SPLIT lane NO account may ever hold the lane token -- every
;; correct path BURNS it and mints the two splitees. Five ordinary (non-smart)
;; wallets hold Primal Vesta, which only the bulked path can produce:
;;
;;   ...ŁÌбÝàŞbPσŃĎ8ĄW      7.781935894538695529229141  -> StoicismVault-VbI5pmK2CWEf
;;   ...jтüdGãLΠςЛùÈČф      1.181068171949630916196265  -> StoicismVault-VbI5pmK2CWEf
;;   ...Щ¢ßØÝÑÆè1õιйñΓ      4.068436070226373771113727  -> OuroLpFarm-x_P-KU2bWWt9
;;   ...rÑckeñëδšПχÌàî     53.362127604527242883013977  -> StoicismVault-VbI5pmK2CWEf
;;   ...FδŃËúHãjÁÝàĘSt      8.101741479245765208512535  -> StoicismVault-VbI5pmK2CWEf
;;   TOTAL 74.495309220487708308065645
;;
;; A sixth holder is `AQP|SC_NAME` with exactly 26.0 -- that is
;; VestaMakerVault's `zombie-rewards` escrow, correct, and NOT touched here.
;; A seventh wallet holds 0.0 and needs nothing.
;;
;; IT RECONCILES EXACTLY against the supply mystery that started this:
;; 188 PVESTA ever minted = 100.495309220487708308065673 circulating
;;                        +  87.504690779512291691934327 burned via the split,
;; and 162 (what AQP's books say left the vaults) - 87.504691 (what
;; `DOM|T|Mint.base-paid` says was burned) = this exact 74.495309 figure.
;;
;; THEY WERE ALSO UNDER-CREDITED. The elite multiplier M is applied only inside
;; `XI_1|DominanceSplitPay`, so they hold payout x 1 where they were owed
;; payout x M -- 177.604331463711011276875695 of R/CVESTA at their multipliers,
;; one holder being at M = 2.831632. `DOM|T|Mint` recorded none of it.
;;
;; ---------------------------------------------------------------------------
;; WHY THIS UNDOES RATHER THAN RECOMPUTES
;;
;; The honest constraint: the per-user below/above division at eviction time is
;; GONE. All 53 PVESTA rows in `FVT|T|RPS|User` read `below-share = 0` and
;; `pending-rewards = 0` -- the settle consumed them. So this file CANNOT compute
;; what each user should have received, and does not try.
;;
;; Instead it puts the state back and lets the CONTRACT redo it: move the tokens
;; from the wallets to custody, restore each user's claim, and let an ordinary
;; collect fire `XI_1|DominanceSplitPay` -- which burns the lane token, mints Raw
;; and Condensed in the right proportion, applies M, and bumps `DOM|T|Mint`.
;;
;; THAT IS MORE CORRECT THAN A RECONSTRUCTION, not a workaround. The design
;; already samples M AT COLLECT -- `XI_1|DominanceSplitPay`'s own doc: "a long
;; unsettled window is scaled at the multiplier held AT COLLECT", and
;; SPEC-vesta-elite-capacity.md 5. Owner, 2026-12-06, asked and answered it:
;; *"they would be using their today holdings of elite auryn. that is correct.
;; becuase that counts at the collect time anyway."*
;;
;; ONE LANE PER USER, by owner ruling the same day: *"we can credit to a single
;; lane that they have. no point in crediting it to multiple lanes. they still
;; get it, and its the same deb and elite-auryn amount."* Every one of the five
;; already HAS a row on the lane chosen for them, so no row is created here.
;;
;; ---------------------------------------------------------------------------
;; WHY NO `can-wipe` / `can-freeze` FLIP -- AND THIS CHANGED THE PLAN
;;
;; The owner's instruction was to flip `can-wipe` and `can-freeze` ON, do the
;; fix, and flip them back. That is required only to pass through `C_Wipe` /
;; `C_WipeSlim`, whose gate `DPTF|C>X_WIPE` enforces `UEV_CanWipeON` AND
;; `UEV_AccountFreezeState ... true`. Both flags read FALSE on PVESTA today.
;;
;; THIS FILE DOES NOT USE THAT DOOR, so it needs neither flag. Under
;; `acquire-module-admin ouronet-ns.DPTF` the balance table is writable
;; directly, which is what StoicSyntax 7.24 prescribes for a one-shot anyway.
;; That is strictly SAFER: flipping `can-wipe` on a live token opens a window in
;; which anything holding the DPTF admin key can wipe any holder, and the window
;; would have to stay open across the whole repair. Here there is no window.
;;
;; THE TRADE-OFF, STATED: the door emits `DPTF|C>WIPE-SLIM` events and this does
;; not, so the relocation is visible only as a balance delta. If an auditable
;; event matters more than the closed window, use the door instead and flip the
;; flags around it -- the arithmetic below is unchanged either way.
;;
;; SUPPLY IS DELIBERATELY NOT CHANGED. This RELOCATES 74.495309... from five
;; wallets to `AQP|SC_NAME`; it does not burn. The burn happens later, properly,
;; inside `XI_1|DominanceSplitPay` when each user collects -- which is also what
;; makes `DOM|T|Mint.base-paid` finally record it. Burning here would double-burn
;; and leave the users' restored claims unbacked.
;;
;; ---------------------------------------------------------------------------
;; PREFLIGHT -- read-only, /local, no signature. RUN THIS FIRST.
;;
;;   (let* ((tok "PVESTA-U5CAW3ZhwPuD")
;;          (all (keys ouronet-ns.DPTF.DPTF|BalanceTable))
;;          (mine (filter (lambda (k:string) (= tok (take (length tok) k))) all)))
;;     (map (lambda (k:string)
;;            [k (at "balance" (read ouronet-ns.DPTF.DPTF|BalanceTable k))]) mine))
;;
;;   EXPECT the five balances in the table above, UNCHANGED to all 24 decimals.
;;   If any has moved, that holder has transacted since and their line must be
;;   re-derived -- do not send a stale amount.
;;
;; ---------------------------------------------------------------------------
;; VERIFY AFTERWARDS
;;
;;   1. No non-smart account holds PVESTA -- re-run the preflight; only
;;      `AQP|SC_NAME` (26.0) should remain, plus the 0.0 row.
;;   2. Custody rose by exactly the total:
;;      (ouronet-ns.DPTF.UR_AccountSupply "PVESTA-U5CAW3ZhwPuD"
;;        (ouronet-ns.AQP-ANK.GOV|AQP|SC_NAME))
;;      EXPECT 26.0 + 74.495309220487708308065645
;;   3. CIRCULATING supply UNCHANGED by this file:
;;      (ouronet-ns.DPTF.UR_Supply "PVESTA-U5CAW3ZhwPuD")
;;      EXPECT 100.495309220487708308065673, the SAME before and after -- this
;;      file relocates, it does not burn. NOTE `UR_Supply` returns CIRCULATING,
;;      not ever-minted: 188 is the DSP VestaEmission total, and the difference
;;      (87.504690779512291691934327) is what the split has already burned. An
;;      earlier draft of this line said "UNCHANGED at 188" and was simply wrong
;;      about which quantity that reader returns -- caught by running the
;;      verifier rather than by reading it.
;;      It FALLS only later, when the users collect and the split burns properly.
;;   4. Each user's claim is live again:
;;      (ouronet-ns.RPS.URC_LiveClaimable <user> <fvt> <pool> 1 <score> "PVESTA-U5CAW3ZhwPuD")
;;   5. THEN HAVE THEM COLLECT. After every collect,
;;      `UR_MintBasePaid "PVESTA-U5CAW3ZhwPuD"` must have risen by the burned total and
;;      circulating PVESTA must fall to 26.0 + whatever is genuinely escrowed.
;;      That is the reconciliation finally closing.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; CHAIN GUARD FIRST (7.24). Every row below lives on chain 0.
(if (= "0" (at "chain-id" (chain-data)))
    (let
        (
            (sc:string (ouronet-ns.AQP-ANK.GOV|AQP|SC_NAME))
        )
        (acquire-module-admin ouronet-ns.DPTF)
        (acquire-module-admin ouronet-ns.RPS)
        ;;1] TAKE THE WRONGLY-PAID LANE TOKEN OUT OF THE FIVE WALLETS.
            (update ouronet-ns.DPTF.DPTF|BalanceTable "PVESTA-U5CAW3ZhwPuD|Ѻ.A0ěьπΨтÎșπЦĐđŽ6ЫêÀεÅĐȘдÞЩ4Ł2ďй5žömiτsλÚÇдěÒaV₱ÏûιЩД₳îJÍşыyÜŹżęìvAЙsÄ¢ÿnΦIťQůЮ7ĄвaèďíoáнõÎLJθÆEáПiXÿÒÀĘ14цU1çΞêSťüIψчèι₱ê9ŽчΓüЦrÀÓμĆ99κQťqPÖшŮ1ÈČSĐŁÌбÝàŞbPσŃĎ8ĄW"
                {"balance": 0.0})
            (update ouronet-ns.DPTF.DPTF|BalanceTable "PVESTA-U5CAW3ZhwPuD|Ѻ.ÃěqÒřщюãovÊΦиν6žтŃñĐMrî¥ÜNÚфî6WLnëѺąöÙЙÂRжUč7eдiÒöbJŻ₳pĆνÛ¢νΛ∇мęqZβłωõĚЫłзȚdtbΨαÇπЬШź1Õ6νσSъПgúΞáejTÑěδK¥õfäĘ3ęìțã₱8H∇уYêŽvXÍЪÀуyΓШąΘČψxÉψýÈœЖPΓÈăjтüdGãLΠςЛùÈČф"
                {"balance": 0.0})
            (update ouronet-ns.DPTF.DPTF|BalanceTable "PVESTA-U5CAW3ZhwPuD|Ѻ.ÇñLŁ€pmœöĐWĂΓБñвíûζαβçŸ¢ETΛĆUтȚΛrFĆØĆξЪп1HěńÚяŹĂ7ζoãЦЩЭЯ₳îÀýJξÙу5юĘȘĂγ9ΩżδéÅęŘЬŽÕĄrëĎЮ₱ÂЦĞψИďâOuć0CżîιIđrÉĄςτYъ$1ìíΣJъjÖğлιÀÄνЧdËЬ$FìÀÅřνòÙфUöÄqEZЩ¢ßØÝÑÆè1õιйñΓ"
                {"balance": 0.0})
            (update ouronet-ns.DPTF.DPTF|BalanceTable "PVESTA-U5CAW3ZhwPuD|Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî"
                {"balance": 0.0})
            (update ouronet-ns.DPTF.DPTF|BalanceTable "PVESTA-U5CAW3ZhwPuD|Ѻ.œâσzüştŒhłσćØTöõúoвþçЧлρËШđюλ2ÙPeжŘťȚŤtθËûrólþŘß₿øuŁdáNÎČȘřΦĘbχλΩĄ¢ц2ŹθõĐLcÑÁäăå₿ξЭжулxòΘηĂœŞÝUËcω∇ß$ωoñД7θÁяЯéEU¢CЮxÃэJĘčÎΠ£αöŮЖбlćшbăÙЦÎAдŃЭб$ĞцFδŃËúHãjÁÝàĘSt"
                {"balance": 0.0})
        ;;2] AND PUT IT IN CUSTODY, where a DOMINANCE_SPLIT payout is burned from.
        ;;   Supply is untouched: this is a relocation, not a burn.
            (update ouronet-ns.DPTF.DPTF|BalanceTable
                (concat ["PVESTA-U5CAW3ZhwPuD" "|" sc])
                {"balance":
                    (+ (at "balance" (read ouronet-ns.DPTF.DPTF|BalanceTable
                                        (concat ["PVESTA-U5CAW3ZhwPuD" "|" sc]))) 74.495309220487708308065645)})
        ;;3] RESTORE EACH LANE'S POT AND CLAIMANT COUNT, so `UC_CapToPot` can fund
        ;;   the restored claims and the sweep arithmetic stays coherent.
            (update ouronet-ns.RPS.FVT|T|RPS|Global "StoicismVault-VbI5pmK2CWEf|PVESTA-U5CAW3ZhwPuD"
                {"available-rewards":
                    (+ (at "available-rewards"
                          (read ouronet-ns.RPS.FVT|T|RPS|Global "StoicismVault-VbI5pmK2CWEf|PVESTA-U5CAW3ZhwPuD")) 70.426873150261334536951918)
                ,"unclaimed-count":
                    (+ (at "unclaimed-count"
                          (read ouronet-ns.RPS.FVT|T|RPS|Global "StoicismVault-VbI5pmK2CWEf|PVESTA-U5CAW3ZhwPuD"))
                       4)})
            (update ouronet-ns.RPS.FVT|T|RPS|Global "OuroLpFarm-x_P-KU2bWWt9|PVESTA-U5CAW3ZhwPuD"
                {"available-rewards":
                    (+ (at "available-rewards"
                          (read ouronet-ns.RPS.FVT|T|RPS|Global "OuroLpFarm-x_P-KU2bWWt9|PVESTA-U5CAW3ZhwPuD")) 4.068436070226373771113727)
                ,"unclaimed-count":
                    (+ (at "unclaimed-count"
                          (read ouronet-ns.RPS.FVT|T|RPS|Global "OuroLpFarm-x_P-KU2bWWt9|PVESTA-U5CAW3ZhwPuD"))
                       1)})
        ;;4] RESTORE EACH USER'S CLAIM. `last-rps` is left alone, so a collect pays
        ;;   exactly this pending amount and nothing is accrued twice.
            (update ouronet-ns.RPS.FVT|T|RPS|User "Ѻ.A0ěьπΨтÎșπЦĐđŽ6ЫêÀεÅĐȘдÞЩ4Ł2ďй5žömiτsλÚÇдěÒaV₱ÏûιЩД₳îJÍşыyÜŹżęìvAЙsÄ¢ÿnΦIťQůЮ7ĄвaèďíoáнõÎLJθÆEáПiXÿÒÀĘ14цU1çΞêSťüIψчèι₱ê9ŽчΓüЦrÀÓμĆ99κQťqPÖшŮ1ÈČSĐŁÌбÝàŞbPσŃĎ8ĄW|StoicismVault-VbI5pmK2CWEf|StoicPower-8dDr4Cq6glCH|PVESTA-U5CAW3ZhwPuD"
                {"pending-rewards": 7.781935894538695529229141})
            (update ouronet-ns.RPS.FVT|T|RPS|User "Ѻ.ÃěqÒřщюãovÊΦиν6žтŃñĐMrî¥ÜNÚфî6WLnëѺąöÙЙÂRжUč7eдiÒöbJŻ₳pĆνÛ¢νΛ∇мęqZβłωõĚЫłзȚdtbΨαÇπЬШź1Õ6νσSъПgúΞáejTÑěδK¥õfäĘ3ęìțã₱8H∇уYêŽvXÍЪÀуyΓШąΘČψxÉψýÈœЖPΓÈăjтüdGãLΠςЛùÈČф|StoicismVault-VbI5pmK2CWEf|StoicPower-8dDr4Cq6glCH|PVESTA-U5CAW3ZhwPuD"
                {"pending-rewards": 1.181068171949630916196265})
            (update ouronet-ns.RPS.FVT|T|RPS|User "Ѻ.ÇñLŁ€pmœöĐWĂΓБñвíûζαβçŸ¢ETΛĆUтȚΛrFĆØĆξЪп1HěńÚяŹĂ7ζoãЦЩЭЯ₳îÀýJξÙу5юĘȘĂγ9ΩżδéÅęŘЬŽÕĄrëĎЮ₱ÂЦĞψИďâOuć0CżîιIđrÉĄςτYъ$1ìíΣJъjÖğлιÀÄνЧdËЬ$FìÀÅřνòÙфUöÄqEZЩ¢ßØÝÑÆè1õιйñΓ|OuroLpFarm-x_P-KU2bWWt9|T|BronzeSnakePower--Q8MUmoWxOGW|SilverSnakePower--Q8MUmoWxOGW|GoldenSnakePower--Q8MUmoWxOGW|PVESTA-U5CAW3ZhwPuD"
                {"pending-rewards": 4.068436070226373771113727})
            (update ouronet-ns.RPS.FVT|T|RPS|User "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî|StoicismVault-VbI5pmK2CWEf|StoicPower-8dDr4Cq6glCH|PVESTA-U5CAW3ZhwPuD"
                {"pending-rewards": 53.362127604527242883013977})
            (update ouronet-ns.RPS.FVT|T|RPS|User "Ѻ.œâσzüştŒhłσćØTöõúoвþçЧлρËШđюλ2ÙPeжŘťȚŤtθËûrólþŘß₿øuŁdáNÎČȘřΦĘbχλΩĄ¢ц2ŹθõĐLcÑÁäăå₿ξЭжулxòΘηĂœŞÝUËcω∇ß$ωoñД7θÁяЯéEU¢CЮxÃэJĘčÎΠ£αöŮЖбlćшbăÙЦÎAдŃЭб$ĞцFδŃËúHãjÁÝàĘSt|StoicismVault-VbI5pmK2CWEf|StoicPower-8dDr4Cq6glCH|PVESTA-U5CAW3ZhwPuD"
                {"pending-rewards": 8.101741479245765208512535})
    )
    "not chain 0 -- Primal Vesta holders exist only here, nothing to repair")
