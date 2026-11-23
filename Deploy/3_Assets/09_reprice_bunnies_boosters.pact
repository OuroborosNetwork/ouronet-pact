;; ===========================================================================================
;; BUNNIES BOOSTER REPRICE -- every Bunnies anchor 10x down
;; ===========================================================================================
;; All 15 anchors carried by the SIX Bunnies boost classes, divided by ten.
;; The one anchor NOT touched is CustodiansOgFounder-ps_bB-76OYCJ: it is anchored on
;; DHOC-SUVEHxb9UQ6_ (a DPSF), not on the Bunnies DPNF, so it is not a Bunnies booster.
;;
;; THERE IS NO SANCTIONED WAY TO DO THIS, BY DESIGN.
;;   The only writes to ANK|T|Anchor are the issue-time `insert` and an `update` of
;;   `ank-active`. `ank-promile` is marked [.] = fixed. Audit/module-audits/AQP/
;;   ANCHOR-STALENESS-INVENTORY.md, owner design strategy 1, is explicit:
;;     "Lock anchor definitions while employed. An anchor boosting any score employed
;;      in an FVT cannot have its promile changed / be revoked."
;;   The sanctioned mutation is RETIRE + REPLACE (CC_SweepRevokeAnchor, then reissue).
;;   Rejected here: it mints 15 NEW UDC_Makeid ids, and it does not even fit --
;;   UnityBooster has 3 free slots and needs 4, VestaBooster has 2 and needs 5.
;;   So this file writes the table directly under module admin instead.
;;
;; WHY IT IS THREE PARTS AND NOT ONE -- the state lives in THREE layers:
;;   L1  ANK|T|Anchor.ank-promile                 the DEFINITION         <- PART A
;;   L2  ANK|T|Anchors.promile                    per holder, per anchor <- PART B
;;       ANK|T|UserBoost.aggregate-promile        per holder, per class  <- PART B
;;   L3  SCR|UserSchema.deb-score + triplet lanes the PAYING weight      <- PART C
;;
;;   Inject / collect / unstale maintain L3 from L2 and NEVER recompute L2 -- there is
;;   not one ref-ANK call in the whole inject path. Normally that is fine, because every
;;   real entrypoint maintains L2 itself (a Bunny stake calls XE_Update*UserAnchorValues;
;;   a sweep-revoke calls XE_RecomputeUserBoostAggregates). Writing L1 by hand is the one
;;   mutation with nothing maintaining L2 -- so PART B is NOT optional, and an inject
;;   without it reports success while changing nothing.
;;
;; PROVEN IN REPL/deb-staleness-reprice.repl (gated), RP-1 .. RP-13:
;;   RP-3   PART A alone leaves the holder aggregate untouched
;;   RP-8   ...and the member does not even READ stale, so an inject finds nothing
;;   RP-12  a Bunny MOVED between A and B strands 90 promile permanently
;;          (URC_NonFungibleAnchorPromile is a DELTA against a balance built at the old rate)
;;   RP-4   PART B drops the aggregate exactly 10x
;;   RP-6/7 PART C refolds the true-triplet lanes (220 -> 202) and clears the stale flag
;;
;; >>> PARTS A AND B ARE ONE TRANSACTION ON PURPOSE. <<<
;; That is what closes the RP-12 window. Do not split them unless the gas forces it; if it
;; does, split by HOLDER (A + as many of B as fit, then the rest) -- never A alone.
;;
;; SIGNING -- TX 1 NEEDS TWO SIGNATURES, AND THAT IS EASY TO GET WRONG
;;   TX 1
;;     (a) a DEMIURGOI key, for `acquire-module-admin` --
;;         AQP-ANK GOV -> GOV|ANK_ADMIN -> keyset-ref-guard ouronet-ns.dh_master-keyset
;;         pred `keys-any` over 10b9980498... / 1a4e15d3c5...  => EITHER ONE suffices.
;;         Module admin is TRANSACTION-SCOPED: the acquire and the updates must travel
;;         in the same transaction.
;;     (b) the PATRON key, for PART B -- ouronet-ns.dh_ah-keyset, pred `keys-all`,
;;         0ddd486482...  The patron pays the IGNIS for the seven resyncs and
;;         DALOS.UEV_StandardAccOwn enforces its ownership. A first dry run with only
;;         the Demiurgoi key got all the way through PART A and then failed here.
;;   TX 2
;;     the FVT owner konto only -- CCp_UnstaleAll enforces CAP_EnforceAccountOwnership
;;     on UR_FVT|OwnerKonto, which is the same dh_ah-keyset / 0ddd486482... account.
;;
;; MEASURED ON MAINNET STATE via /local (preflight off, signature verification off,
;; both signers declared), 2026-11-22:
;;   TX 1   success   693,300 gas   (35% of the 2,000,000 limit) -- all 7 resyncs returned
;;   TX 2   success   452,120 gas   -- reported `all present stakers up to date`, which is
;;          correct in a /local sandbox: TX 1's writes are not persisted there, so nothing
;;          reads stale yet. Against real post-TX-1 state it also fixes 26 + 1 stakers at
;;          INJECT-FIX-GAS-PER-USER = 6,500 each, so budget roughly 630,000. SIMULATE IT
;;          AGAIN ONCE TX 1 HAS LANDED. If it is tight, lower `chunk` and run it twice --
;;          the stale set shrinks as it is fixed and a run against a fresh FVT is a cheap
;;          no-op, so repeating is safe by design.
;; ===========================================================================================

;; ===========================================================================================
;; TRANSACTION 1 of 2   --   PART A (definitions) + PART B (holder resync)
;; ===========================================================================================
(namespace "ouronet-ns")

;; ---------------------------------------------------------------------------------------
;; PART A -- rewrite the 15 definitions. Every old value is whole and ank-precision is 3,
;;           so /10 is exact; no rounding anywhere.
;; ---------------------------------------------------------------------------------------
(acquire-module-admin ouronet-ns.AQP-ANK)

;; BronzeSnakePower
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "OuroborosRain-k7qp4IxC984L"           {"ank-promile":    5.0})   ;; was 50.0

;; SilverSnakePower
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "AurynRain-k7qp4IxC984L"               {"ank-promile":   10.0})   ;; was 100.0

;; GoldenSnakePower
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "EliteAurynRain-k7qp4IxC984L"          {"ank-promile":   20.0})   ;; was 200.0
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "LegendarySnakeTokenRain-k7qp4IxC984L" {"ank-promile":   40.0})   ;; was 400.0

;; StoaBooster
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "VegoldEyes-yd67psaR1LFA"              {"ank-promile":  100.0})   ;; was 1000.0
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "LegendaryStoaBooster-yd67psaR1LFA"    {"ank-promile":  350.0})   ;; was 3500.0

;; UnityBooster
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "Elk0nite-yd67psaR1LFA"                {"ank-promile":   10.0})   ;; was 100.0
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "Osmiridium-yd67psaR1LFA"              {"ank-promile":   30.0})   ;; was 300.0
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "Titanium-yd67psaR1LFA"                {"ank-promile":   90.0})   ;; was 900.0
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "LegendaryUnityBooster-yd67psaR1LFA"   {"ank-promile":  100.0})   ;; was 1000.0

;; VestaBooster
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "RedEyes-yd67psaR1LFA"                 {"ank-promile":   25.0})   ;; was 250.0
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "GreenEyes-yd67psaR1LFA"               {"ank-promile":   25.0})   ;; was 250.0
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "BlueEyes-yd67psaR1LFA"                {"ank-promile":   25.0})   ;; was 250.0
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "RGBEyes-yd67psaR1LFA"                 {"ank-promile":  100.0})   ;; was 1000.0
(update ouronet-ns.AQP-ANK.ANK|T|Anchor "LegendaryVestaBooster-yd67psaR1LFA"   {"ank-promile":  350.0})   ;; was 3500.0

;; ---------------------------------------------------------------------------------------
;; PART B -- re-derive L2 for every holder of a Bunnies anchor.
;;
;;   AQP-POOL|C_SyncNonFungibleAnchors is PERMISSIONLESS (EXECUTORLESS BY DESIGN -- no
;;   holder signature, the patron pays). It reads the holder's Ben* nonce rollup and
;;   rewrites each anchor's promile ABSOLUTELY from the CURRENT ank-promile, then refolds
;;   every affected class aggregate.
;;
;;   ONE CALL PER HOLDER COVERS ALL 15 ANCHORS AND ALL 6 CLASSES, because
;;   UR_ANK|AnchorsForAsset "SBN-SUVEHxb9UQ6_" returns all fifteen and the resync maps
;;   over the whole list. That is why there are 7 calls here and not 105.
;;
;;   These are the 7 accounts currently holding non-zero promile on a Bunnies anchor,
;;   read from the chain. A holder with zero needs nothing.
;; ---------------------------------------------------------------------------------------
(let
    (
        (patron:string "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
        (bunnies:string "SBN-SUVEHxb9UQ6_")
    )
    (map
        (lambda (holder:string)
            (ouronet-ns.TS02-C3.AQP-POOL|C_SyncNonFungibleAnchors patron holder bunnies))
        [
            "Ѻ.iøуαđτ∇Цë8ЛзomλŠÅÎHšlŘ¥õцãΛБÄÝKχÌŁClρиłbaЪL₱ŸDîçüЯρЬцàgîîÕUÚąαůřΣYWČΦ₳ŹπζÚŮ£ЧțůjêÃXĄŠIh2Mς£цńψËøДæYûÍíéÔфKжÂπιyDQτrjĞâłЭťï₿êβŮжшaõÆbëвμùйÂп¥řiŤçùČŤцşñŁC¢ж¢ĂДlψz"   ;; holder 1
            "Ѻ.yaCДψζνкΠфXżoдĂærIœđóÓøRČsΩÖRșědșθQдÞ7ÅțŁαUÛfтЭůццòŸĆÊΔcЪkTBčaHЭ£LĄ∇FcбùσăünΠåö8JeÖaЛ¢ИŘÞćåœюûȚДζÁš5TĞξ6ρÔЮØã£â8úйthĂŚďşZѺэШвиTřŘvЮQûńУôцwЧSââ8ζчùπćèîRèřiъfлЪÈă"   ;; holder 2
            "Ѻ.¢ZçûИďÚшÇxЗSÆŻÔȘcBŹпÛÖσπńœþÌлфνЪÜŃЛÀRØèИÔшξëèbзnчFćâȘвуûĆ∇ηôΠΔÀμûoĐğЦ₿õÎ6zI₿0Ź∇ΘżĂbúśУ₿шûÿĐšÉĚdρ0óчŹséΓΩμŮëξØ€âĄДßΛáĂ9aaq£ΦjÄ6я₱ALŞπe₿IюďîΓĂσõȘAì2ĆăЗЧγДφ0MîîñЭы"   ;; holder 3
            "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî"   ;; holder 4
            "Ѻ.ăwđ¢εßΨЫNás2öíÌ€ŹŁ$ЩêšZвćÑöψÔLÆΔнçŒyЯZПνåžìNÏĄNшZÖŮú2ĞЧïŸηЯå9NíδzÈΩÙŻwδξζяøVoyIÕ7ôŁψä7tÁSηþČGŠЬ8ÃуρŚфřNVLΞVшψîзVşΣŮčΣÓSσÈÑïŤΘipFȘλöω₱йξχβöîä¥ÇBŮýi₱GÔlIěЛöÑC£юŃÀ"   ;; holder 5
            "Ѻ.ȚșyÅпiRkŽOγSχżiFΞÓÍÝŞьsÓюóη1πþΩÍŚúboÓśřnчцúDÞбõìÁõÍÿãDČýЮ₿ȘЧžd3WëŒцÄΘuþΣzЪžLŠ7ΨaδğĂaMЩk₿ńЖ£ЗåXUğÙÊ7ÉVŞżwțЙ$φØêΘŽŁȘDXżUKsкøťžșΘÒzÖÒvШeçδЯШДУŚΦîzñЛBÆßæeλrκΦůbbDÄξ"   ;; holder 6
            "Ѻ.ъбąRдqμζøþśĘĐÅДьöщн4ÚÔFòŞå2α£mhΦÁ6ZȘfČZρэЩΘιЗJ7ЖŁ₳69£ânğΩÊÏïñŚvÉtgБBÃșЩБìììфλëΩAïWmaFFVþ$źźSêρQQкѺæρĞюεGîGşđдПȘșψEźβΩT3ìтŚкř£жÖП8ăąźÎξů4ŸЮΩB₳šÝЙ∇řÇwíčăb4₱ďĚOςÉм"   ;; holder 7
        ]
    )
)


;; ===========================================================================================
;; TRANSACTION 2 of 2   --   PART C (refresh the paying weight for EVERYONE)
;; ===========================================================================================
;; AQP-FVT|CCp_UnstaleAll(patron, fvt-id, reward-dptf-id, chunk)
;;   The FVT OWNER force-refreshes every currently-stale present staker -- settle at the
;;   OLD weight, refresh the score deb to the new aggregate, resync the FVT mirror, and
;;   re-snapshot true-triplet lanes -- WITHOUT injecting anything. No reward tokens are
;;   moved and no holder has to sign or act.
;;
;;   It bills the 2e forced-fix count to each fixed staker (reimbursed in IGNIS at their
;;   next collect of that lane) -- identical to what a real inject would tag them with.
;;   If you would rather they paid nothing, inject into the lane yourself instead: an
;;   inject by a NON-owner records nothing, but you own these, so an owner inject WOULD
;;   penalise. CCp_UnstaleAll is the honest equivalent without spending reward tokens.
;;
;;   chunk <= INJECT-FIX-CHUNK-MAX = 307 (on-chain constant). 100 covers the 26 stakers.
;;   Re-running it is a cheap no-op once nothing is stale, so it is safe to repeat.
;;
;;   ONLY TWO FVTs NEED THIS. UnityVault-g7T0BfIwYqWN and VestaMakerVault-u-w5Z6mfnao2
;;   have ZERO present stakers (checked on chain), so there is no stored weight to
;;   refresh in either. They are listed commented-out for the record.
;; ===========================================================================================
(namespace "ouronet-ns")

(let
    (
        (patron:string "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
    )
    [
        ;; 26 present stakers, the SnakePower TRUE triplet (Bronze+Silver+Golden classes)
        (ouronet-ns.TS02-C3.AQP-FVT|CCp_UnstaleAll
            patron "OuroLpFarm-x_P-KU2bWWt9"       "OURO-8Nh-JO8JO4F5" 100)
        ;; 1 present staker (you), StoaBooster class
        (ouronet-ns.TS02-C3.AQP-FVT|CCp_UnstaleAll
            patron "SilverStoaLpFarm-TauC554dYjI9" "VST-8Nh-JO8JO4F5"  100)
        ;; (ouronet-ns.TS02-C3.AQP-FVT|CCp_UnstaleAll
        ;;     patron "UnityVault-g7T0BfIwYqWN"      "VST-8Nh-JO8JO4F5"  100)   ;; 0 stakers
        ;; (ouronet-ns.TS02-C3.AQP-FVT|CCp_UnstaleAll
        ;;     patron "VestaMakerVault-u-w5Z6mfnao2" "VST-8Nh-JO8JO4F5"  100)   ;; 0 stakers
    ]
)
