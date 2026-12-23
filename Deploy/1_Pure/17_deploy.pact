;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 17 of 18
;; This is STEP 17 of 19 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-16 must have run first, including the init steps between deploys.
;; 1 source file(s), 0 gas measured in the REPL gas model, 72,932 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact
;;
;; TOTAL: 0 interface(s), 1 module(s), 0 table(s)
;; What it DEPLOYS, in load order:
;;   -- 2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact
;;      module     AQP-BOOT
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact ===================
;; AcquisitionPoolBootV4: already deployed and unchanged -- see LIVE_INTERFACES

(module AQP-BOOT GOV
    (implements AcquisitionPoolBootV4)
    (defconst GOV|MD_AQP-BOOT                           (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|AQP_BOOT_ADMIN)))
    (defcap GOV|AQP_BOOT_ADMIN ()                       (enforce-guard GOV|MD_AQP-BOOT))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst BOOT|SCORE_SILVER:string                  "SilverSnakePower")
    (defconst BOOT|SCORE_BRONZE:string                  "BronzeSnakePower")
    (defconst BOOT|SCORE_GOLDEN:string                  "GoldenSnakePower")
    (defconst BOOT|PRECISION:integer                    6)
    (defconst BOOT|MX_FROZEN:decimal                    2.998)
    (defconst BOOT|MX_SLEEPING:decimal                  1.999)
    (defconst BOOT|FVT_OURO_LP_FARM:string              "OuroLpFarm")
    (defconst BOOT|FVT_SUBSIDIARY_TREASURY:string       "SubsidiaryTreasury")
    (defconst BOOT|FVT_CODING_TREASURY:string           "CodingDivisionTreasury")
    (defconst BOOT|FVT_SNAKES_TREASURY:string           "SnakesTreasury")
    (defconst BOOT|FVT_SHARES_TREASURY:string           "CompanySharesTreasury")
    (defconst BOOT|FVT_BLOODSHED_TREASURY:string "BloodshedTreasury")
    (defconst BOOT|FVT_NOSFERATU_TREASURY:string        "NosferatuTreasury")
    (defconst BOOT|FVT_WONDERCOACH_TREASURY:string      "WonderCoachTreasury")
    (defconst BOOT|FVT_STOICISM_VAULT:string            "StoicismVault")
    (defconst BOOT|POOL_STOICISM:string                 "StoicismPool")
    (defconst BOOT|POOL_VESTA:string                    "VestaPool")
    (defconst BOOT|SCORE_UNIFIED_MINING:string          "UnifiedMiningIndex")
    (defconst BOOT|SCORE_VESTA_POWER:string             "VestaPower")
    (defconst BOOT|FVT_VESTA_MINER:string               "VestaMinerVault")
    (defconst BOOT|FVT_VESTA_MAKER:string               "VestaMakerVault")
    (defconst BOOT|POOL_UNITY:string                    "UnityPool")
    (defconst BOOT|SCORE_UNITY_POWER:string             "UnityPower")
    (defconst BOOT|FVT_UNITY_VAULT:string               "UnityVault")
    (defconst BOOT|POOL_SSTOA_LP:string                 "SStoaLpPool")
    (defconst BOOT|SCORE_SSTOA_LP:string                "SStoaLpPower")
    (defconst BOOT|FVT_SILVER_STOA_LP_FARM:string       "SilverStoaLpFarm")
    (defconst BOOT|FVT_CLASS_FARM:integer               0)
    (defconst BOOT|VESTA_SPLIT_UNITY_VAULT:decimal      0.06)
    (defconst BOOT|VESTA_SPLIT_VESTA_MAKER:decimal      0.13)
    (defconst BOOT|VESTA_SPLIT_STOICISM:decimal         0.20)
    (defconst BOOT|VESTA_SPLIT_OURO_LP:decimal          0.27)
    (defconst BOOT|FVT_CLASS_VAULT:integer              1)
    (defconst BOOT|FVT_CLASS_TREASURY:integer           2)
    (defconst BOOT|POOL_CLASS_TF:integer                1)
    (defconst BOOT|FVT_CUSTODIANS_VAULT:string          "CustodiansVault")
    (defconst BOOT|MODEL_CUSTODIANS_BRONZE:string       "CustodiansBronzeQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_SILVER:string       "CustodiansSilverQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_GOLDEN:string       "CustodiansGoldenQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_TRIPLET:string      "CustodiansQuintessenceTriplet")
    (defconst BOOT|CUSTODIANS_UNIT_SCORE:integer        20000)
    (defconst BOOT|CUSTODIANS_SPLIT_BRONZE:[integer]    [200 400 400])
    (defconst BOOT|CUSTODIANS_SPLIT_SILVER:[integer]    [400 300 300])
    (defconst BOOT|CUSTODIANS_SPLIT_GOLDEN:[integer]    [600 200 200])
    (defconst BOOT|CUSTODIANS_NONCES_BRONZE:[integer]   [1 -1])
    (defconst BOOT|CUSTODIANS_NONCES_SILVER:[integer]   [2 -2])
    (defconst BOOT|CUSTODIANS_NONCES_GOLDEN:[integer]   [3 -3 4])
    (defconst BOOT|CUSTODIANS_VALUE_BRONZE:[decimal]    [1000.0 1000.0])
    (defconst BOOT|CUSTODIANS_VALUE_SILVER:[decimal]    [10000.0 10000.0])
    (defconst BOOT|CUSTODIANS_VALUE_GOLDEN:[decimal]    [100000.0 100000.0 1000.0])
    (defconst BOOT|CUSTODIANS_OG_ANCHOR:string          "CustodiansOgFounder")
    (defconst BOOT|CUSTODIANS_OG_BOOST_CLASS:string     "CustodiansOgBoost")
    (defconst BOOT|CUSTODIANS_OG_PROMILE:decimal        50.0)
    (defconst BOOT|CUSTODIANS_OG_NONCE:integer          4)
    (defconst BOOT|CUSTODIANS_ANK_PRECISION:integer     3)
    (defconst BOOT|CUSTODIANS_PRECISION:integer         24)
    (defconst BOOT|REWARD_MODE_HETEROGENEOUS:string     "HETEROGENEOUS")
    (defconst BOOT|TREASURY_COMMON:string               "|")
    (defconst BOOT|SCORE_ENTITY_SCORE:integer           1)
    (defconst BOOT|SCORE_ENTITY_TRIPLET:integer         3)
    (defun UEV_BootStepState (step-name:string what:string actual:integer expected:integer)
        (enforce (= actual expected)
            (format
                "AQP-BOOT {} refused: {} is {}, expected {}. Either this step already ran -- \
                \ it is NOT re-runnable, a second run creates DUPLICATE entities rather than \
                \ failing -- or its predecessor step has not."
                [step-name what actual expected]
            )
        )
    )
    (defun C_Step0_WireImcAndGovernor:string
        (patron:string)
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-P|AQP:module{OuronetPolicyV2} AQP-POOL)
                        (ref-P|RPS:module{OuronetPolicyV2} RPS)
                        (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                        (ref-P|VCT:module{OuronetPolicyV2} AQP-VCT)
                        (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                        (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                        (aqp-sc:string (ref-ANK::GOV|AQP|SC_NAME))
                    )
                    (ref-P|AQP::P|A_Define)
                    (ref-P|RPS::P|A_Define)   
                    (ref-P|FVT::P|A_Define)
                    (ref-P|VCT::P|A_Define)
                    (ref-TS01-C1::DALOS|C_RotateGovernor patron aqp-sc
                        (let
                            (
                                (ref-U|G:module{OuronetGuardsV2} U|G)
                            )
                            (ref-U|G::UEV_GuardOfAny
                                [
                                    (ref-AQP::GOV|AQP|GUARD)
                                    (ref-P|AQP::P|UR "FVT|RemoteAqpGov")
                                    (ref-P|AQP::P|UR "VCT|RemoteAqpGov")
                                ]
                            )
                        )
                    )
                    (format "AQP-BOOT Step 0 done. aqp-sc={}. TFT+DPOF IMC + gov wired. NEXT=Step1 or client txs." [aqp-sc])
                )
            )
        ))
    (defun C_Step1_CreateBunnySet:string
        (patron:string kbn-id:string)
        (let ((ref-KBN:module{KBunniesV1} KBN))
            (let ((ref-DPDC:module{DpdcV4} DPDC))
                (with-capability (GOV|AQP_BOOT_ADMIN)
                    (UEV_BootStepState "Step1" "set-classes-used on the collection"
                        (ref-DPDC::UR_SetClassesUsed kbn-id false) 0)
                    (ref-KBN::A_BunnyRGBSet patron kbn-id)
                    (format "AQP-BOOT Step 1 done. kbn-id={}. NEXT=Step2,Step3:kbn-id={}." [kbn-id kbn-id])
                )
            )
        ))
    (defun C_Step2_CreateSnakePowerAnchorClasses:string
        (patron:string kbn-id:string)
        (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (UEV_BootStepState "Step2" "anchors-active on the collection"
                    (ref-ANK::UR_AA|AnchorsActive kbn-id) 0)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                        (bronze-boost-class-id:string (ref-U|DALOS::UDC_Makeid "BronzeSnakePower"))
                        (silver-boost-class-id:string (ref-U|DALOS::UDC_Makeid "SilverSnakePower"))
                        (golden-boost-class-id:string (ref-U|DALOS::UDC_Makeid "GoldenSnakePower"))
                        (anchor-ouroboros-rain-id:string (ref-U|DALOS::UDC_Makeid "OuroborosRain"))
                        (anchor-auryn-rain-id:string (ref-U|DALOS::UDC_Makeid "AurynRain"))
                        (anchor-elite-auryn-rain-id:string (ref-U|DALOS::UDC_Makeid "EliteAurynRain"))
                        (anchor-legendary-snake-token-rain-id:string (ref-U|DALOS::UDC_Makeid "LegendarySnakeTokenRain"))
                        (kbn-owner:string (ref-ANK::URC_AnchorableAssetOwner kbn-id [false false]))
                    )
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "OuroborosRain" kbn-id true "BronzeSnakePower" 3 50.0 "Background" "Ouroboros Rain")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "AurynRain" kbn-id true "SilverSnakePower" 3 100.0 "Background" "Auryn Rain")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "EliteAurynRain" kbn-id true "GoldenSnakePower" 3 200.0 "Background" "Elite-Auryn Rain")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendarySnakeTokenRain" kbn-id false golden-boost-class-id 3 400.0 "Rarity" "Legendary")
                    (format "AQP-BOOT Step 2 done. kbn-id={}. anchors issued=[{} {} {} {}]. \
                            \ PASTE INTO Step6 boost-class-ids (silver bronze golden, already ordered): \
                            \ [\"{}\" \"{}\" \"{}\"]"
                        [
                            kbn-id
                            anchor-ouroboros-rain-id anchor-auryn-rain-id
                            anchor-elite-auryn-rain-id anchor-legendary-snake-token-rain-id
                            silver-boost-class-id bronze-boost-class-id golden-boost-class-id
                        ]
                    )
                )
            )
        ))
    (defun C_Step3_CreateBoosterAnchorClasses:string
        (patron:string kbn-id:string)
        (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (UEV_BootStepState "Step3" "anchors-active on the collection"
                    (ref-ANK::UR_AA|AnchorsActive kbn-id) 4)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                        (unity-boost-class-id:string (ref-U|DALOS::UDC_Makeid "UnityBooster"))
                        (stoa-boost-class-id:string (ref-U|DALOS::UDC_Makeid "StoaBooster"))
                        (vesta-boost-class-id:string (ref-U|DALOS::UDC_Makeid "VestaBooster"))
                        (anchor-elk0nite-id:string (ref-U|DALOS::UDC_Makeid "Elk0nite"))
                        (anchor-osmiridium-id:string (ref-U|DALOS::UDC_Makeid "Osmiridium"))
                        (anchor-titanium-id:string (ref-U|DALOS::UDC_Makeid "Titanium"))
                        (anchor-legendary-unity-booster-id:string (ref-U|DALOS::UDC_Makeid "LegendaryUnityBooster"))
                        (anchor-vegold-eyes-id:string (ref-U|DALOS::UDC_Makeid "VegoldEyes"))
                        (anchor-legendary-stoa-booster-id:string (ref-U|DALOS::UDC_Makeid "LegendaryStoaBooster"))
                        (anchor-red-eyes-id:string (ref-U|DALOS::UDC_Makeid "RedEyes"))
                        (anchor-green-eyes-id:string (ref-U|DALOS::UDC_Makeid "GreenEyes"))
                        (anchor-blue-eyes-id:string (ref-U|DALOS::UDC_Makeid "BlueEyes"))
                        (anchor-legendary-vesta-booster-id:string (ref-U|DALOS::UDC_Makeid "LegendaryVestaBooster"))
                        (anchor-rgb-eyes-id:string (ref-U|DALOS::UDC_Makeid "RGBEyes"))
                        (kbn-owner:string (ref-ANK::URC_AnchorableAssetOwner kbn-id [false false]))
                    )
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Elk0nite" kbn-id true "UnityBooster" 3 100.0 "Eyes" "Elk0nite Unity Glasses")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Osmiridium" kbn-id false unity-boost-class-id 3 300.0 "Eyes" "Osmiridium Unity Glasses")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Titanium" kbn-id false unity-boost-class-id 3 900.0 "Eyes" "Titaniumgold Unity Glasses")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendaryUnityBooster" kbn-id false unity-boost-class-id 3 1000.0 "Rarity" "Legendary")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "VegoldEyes" kbn-id true "StoaBooster" 3 1000.0 "Eyes" "vEGLD Focus")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendaryStoaBooster" kbn-id false stoa-boost-class-id 3 3500.0 "Rarity" "Legendary")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "RedEyes" kbn-id true "VestaBooster" 3 250.0 "Eyes" "Red")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "GreenEyes" kbn-id false vesta-boost-class-id 3 250.0 "Eyes" "Green")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "BlueEyes" kbn-id false vesta-boost-class-id 3 250.0 "Eyes" "Blue")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendaryVestaBooster" kbn-id false vesta-boost-class-id 3 3500.0 "Rarity" "Legendary")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleSetAnchor patron kbn-owner "RGBEyes" kbn-id false vesta-boost-class-id 3 1000.0 1)
                    (format "AQP-BOOT Step 3 done. kbn-id={}. anchor-ids=[{} {} {} {} {} {} {} {} {} {} {}]. boost-class-ids=[unity={} stoa={} vesta={}]. NEXT=none-for-Steps4-7."
                        [
                            kbn-id
                            anchor-elk0nite-id anchor-osmiridium-id anchor-titanium-id anchor-legendary-unity-booster-id
                            anchor-vegold-eyes-id anchor-legendary-stoa-booster-id
                            anchor-red-eyes-id anchor-green-eyes-id anchor-blue-eyes-id anchor-legendary-vesta-booster-id anchor-rgb-eyes-id
                            unity-boost-class-id stoa-boost-class-id vesta-boost-class-id
                        ]
                    )
                )
            )
        ))
    (defun C_Step4_CreateCoreScores:string
        (patron:string owner-konto:string)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                    (score-coding:string (ref-U|DALOS::UDC_Makeid "TheCodingDivision"))
                    (score-bloodshed:string (ref-U|DALOS::UDC_Makeid "Bloodshed"))
                    (score-company-share:string (ref-U|DALOS::UDC_Makeid "DemiourgosShareholder"))
                    (score-company-snakes:string (ref-U|DALOS::UDC_Makeid "DemiourgosSnakes"))
                )
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "TheCodingDivision" 3 false)
                (ref-TS02-C3::AQP-SCR|C_IssueNonFungibleScore patron owner-konto "Bloodshed" 6 0)
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "DemiourgosShareholder" 6 true)
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "DemiourgosSnakes" 6 false)
                (format "AQP-BOOT Step 4 done. score-ids=[coding={} bloodshed={} company-share={} company-snakes={}]. NEXT=Step7:dh-score-ids[0,2,4,5]=[{} {} {} {}]."
                    [
                        score-coding score-bloodshed score-company-share score-company-snakes
                        score-coding score-bloodshed score-company-share score-company-snakes
                    ]
                )
            )
        )
    )
    (defun C_Step5_CreateSubsidiaryScores:string
        (patron:string owner-konto:string)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                    (score-sub-coding:string (ref-U|DALOS::UDC_Makeid "SubsidiaryCodingDivision"))
                    (score-sub-wondercoach:string (ref-U|DALOS::UDC_Makeid "SubsidiaryWonderCoach"))
                    (score-sub-bloodshed:string (ref-U|DALOS::UDC_Makeid "SubsidiaryBloodshed"))
                    (score-sub-nosferatu:string (ref-U|DALOS::UDC_Makeid "SubsidiaryNosferatu"))
                    (score-sub-bunnies:string (ref-U|DALOS::UDC_Makeid "SubsidiaryBunnies"))
                )
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "SubsidiaryCodingDivision" 6 true)
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "SubsidiaryWonderCoach" 6 false)
                (ref-TS02-C3::AQP-SCR|C_IssueNonFungibleScore patron owner-konto "SubsidiaryBloodshed" 6 -1)
                (ref-TS02-C3::AQP-SCR|C_IssueNonFungibleScore patron owner-konto "SubsidiaryNosferatu" 6 -1)
                (ref-TS02-C3::AQP-SCR|C_IssueNonFungibleScore patron owner-konto "SubsidiaryBunnies" 6 -1)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-coding)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-wondercoach)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-bloodshed)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-nosferatu)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-bunnies)
                (format "AQP-BOOT Step 5 done. score-ids=[sub-coding={} sub-wondercoach={} sub-bloodshed={} sub-nosferatu={} sub-bunnies={}] deb-boost=enabled×5. \
                        \ PASTE INTO Step7 dh-score-ids slots [1,3,6,7,8] IN THIS ORDER: \
                        \ [\"{}\" \"{}\" \"{}\" \"{}\" \"{}\"]"
                    [
                        score-sub-coding score-sub-wondercoach score-sub-bloodshed score-sub-nosferatu score-sub-bunnies
                        score-sub-coding score-sub-bloodshed score-sub-wondercoach score-sub-nosferatu score-sub-bunnies
                    ]
                )
            )
        )
    )
    (defun C_Step6_CreateOuroLpTriplet:string
        (patron:string owner-konto:string lp-denominator:string boost-class-ids:[string])
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (enforce (= (length boost-class-ids) 3) "Step 6 expects boost-class-ids=[silver bronze golden].")
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                    (silver-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_SILVER))
                    (bronze-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_BRONZE))
                    (golden-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_GOLDEN))
                    (silver-boost-class-id:string (at 0 boost-class-ids))
                    (bronze-boost-class-id:string (at 1 boost-class-ids))
                    (golden-boost-class-id:string (at 2 boost-class-ids))
                )
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_SILVER BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto silver-id silver-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_BRONZE BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto bronze-id bronze-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostLink patron owner-konto bronze-id silver-id)
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_GOLDEN BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto golden-id golden-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostLink patron owner-konto golden-id silver-id)
                (format "AQP-BOOT Step 6 done. lp-denominator={}. score-ids=[silver={} bronze={} golden={}]. \
                        \ boost-class-ids-IN=[{} {} {}]. boost-links=[{}->{} {}->{}]. \
                        \ PASTE INTO Step7 ouro-triplet-score-ids (these are the SCORES made here, \
                        \ NOT the Step 2 boost classes of the same name): [\"{}\" \"{}\" \"{}\"]."
                    [
                        lp-denominator
                        silver-id bronze-id golden-id
                        silver-boost-class-id bronze-boost-class-id golden-boost-class-id
                        bronze-id silver-id golden-id silver-id
                        silver-id bronze-id golden-id
                    ]
                )
            )
        )
    )
    (defun C_Step7_CreatePoolsAndScores:string
        (patron:string dh-asset-ids:[string] ouro-lp-asset-id:string dh-score-ids:[string] ouro-triplet-score-ids:[string])
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                    (enforce (= (length dh-asset-ids) 6) "Step 7 expects dh-asset-ids=[coding bloodshed company wondercoach nosferatu bunnies].")
                    (enforce (= (length dh-score-ids) 11) "Step 7 expects dh-score-ids=[coding sub-coding bloodshed sub-bloodshed company-share company-snakes sub-wondercoach sub-nosferatu sub-bunnies core-wondercoach core-nosferatu].")
                    (enforce (= (length ouro-triplet-score-ids) 3) "Step 7 expects ouro-triplet-score-ids=[silver bronze golden].")
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (asset-coding:string (at 0 dh-asset-ids))
                        (asset-coding-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 3 asset-coding))
                        (asset-bloodshed:string (at 1 dh-asset-ids))
                        (asset-bloodshed-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 4 asset-bloodshed))
                        (asset-company:string (at 2 dh-asset-ids))
                        (asset-company-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 3 asset-company))
                        (asset-wondercoach:string (at 3 dh-asset-ids))
                        (asset-wondercoach-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 3 asset-wondercoach))
                        (asset-nosferatu:string (at 4 dh-asset-ids))
                        (asset-nosferatu-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 4 asset-nosferatu))
                        (asset-bunnies:string (at 5 dh-asset-ids))
                        (asset-bunnies-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 4 asset-bunnies))
                        (pool-coding:string (ref-U|DALOS::UDC_Makeid "DHCodingDivision"))
                        (pool-coding-owner:string asset-coding-owner)
                        (pool-bloodshed:string (ref-U|DALOS::UDC_Makeid "DHBloodshed"))
                        (pool-bloodshed-owner:string asset-bloodshed-owner)
                        (pool-company:string (ref-U|DALOS::UDC_Makeid "DHCompany"))
                        (pool-company-owner:string asset-company-owner)
                        (pool-wondercoach:string (ref-U|DALOS::UDC_Makeid "DHWonderCoach"))
                        (pool-wondercoach-owner:string asset-wondercoach-owner)
                        (pool-nosferatu:string (ref-U|DALOS::UDC_Makeid "DHNosferatu"))
                        (pool-nosferatu-owner:string asset-nosferatu-owner)
                        (pool-bunnies:string (ref-U|DALOS::UDC_Makeid "DHBunnies"))
                        (pool-bunnies-owner:string asset-bunnies-owner)
                        (pool-ouro-lp:string (ref-U|DALOS::UDC_Makeid "DHOuroLp"))
                        (score-coding:string (at 0 dh-score-ids))
                        (score-sub-coding:string (at 1 dh-score-ids))
                        (score-bloodshed:string (at 2 dh-score-ids))
                        (score-sub-bloodshed:string (at 3 dh-score-ids))
                        (score-company-share:string (at 4 dh-score-ids))
                        (score-company-snakes:string (at 5 dh-score-ids))
                        (score-sub-wondercoach:string (at 6 dh-score-ids))
                        (score-sub-nosferatu:string (at 7 dh-score-ids))
                        (score-core-wondercoach:string (at 9 dh-score-ids))
                        (score-core-nosferatu:string (at 10 dh-score-ids))
                        (score-sub-bunnies:string (at 8 dh-score-ids))
                        (score-silver:string (at 0 ouro-triplet-score-ids))
                        (score-bronze:string (at 1 ouro-triplet-score-ids))
                        (score-golden:string (at 2 ouro-triplet-score-ids))
                        (ouro-lp-asset-owner:string
                            (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 0 ouro-lp-asset-id))
                    )
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-coding-owner "DHCodingDivision" asset-coding 3)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-coding-owner pool-coding score-coding)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-coding-owner pool-coding score-sub-coding)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-bloodshed-owner "DHBloodshed" asset-bloodshed 4)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bloodshed-owner pool-bloodshed score-bloodshed)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bloodshed-owner pool-bloodshed score-sub-bloodshed)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-company-owner "DHCompany" asset-company 3)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-company-owner pool-company score-company-share)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-company-owner pool-company score-company-snakes)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-wondercoach-owner "DHWonderCoach" asset-wondercoach 3)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-wondercoach-owner pool-wondercoach score-sub-wondercoach)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-wondercoach-owner pool-wondercoach score-core-wondercoach)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-nosferatu-owner "DHNosferatu" asset-nosferatu 4)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-nosferatu-owner pool-nosferatu score-sub-nosferatu)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-nosferatu-owner pool-nosferatu score-core-nosferatu)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-bunnies-owner "DHBunnies" asset-bunnies 4)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bunnies-owner pool-bunnies score-sub-bunnies)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron ouro-lp-asset-owner "DHOuroLp" ouro-lp-asset-id 0)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-silver)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-bronze)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-golden)
                    (format "AQP-BOOT Step 7 done. pool-ids=[coding={} bloodshed={} company={} wondercoach={} nosferatu={} bunnies={} ouro-lp={}]. ouro-lp-asset-id={}. score-slots-wired=14. NEXT=Step8:C_Step8_IssueFvtEntities."
                        [
                            pool-coding pool-bloodshed pool-company pool-wondercoach pool-nosferatu pool-bunnies pool-ouro-lp
                            ouro-lp-asset-id
                        ]
                    )
                )
            )
        ))
    (defun C_Step7b_CreateStoicismPool:string
        (patron:string stoicism-dptf-id:string stoic-power-score-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                        (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_STOICISM))
                        (stake-asset-owner:string
                            (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset
                                BOOT|POOL_CLASS_TF stoicism-dptf-id))
                    )
                    (ref-TS02-C3::AQP-POOL|C_Issue
                        patron stake-asset-owner BOOT|POOL_STOICISM stoicism-dptf-id BOOT|POOL_CLASS_TF)
                    (ref-TS02-C3::AQP-POOL|C_AddScore
                        patron stake-asset-owner pool-id stoic-power-score-id)
                    (format "AQP-BOOT Step 7b done. pool={} asset={} score={}. NEXT=Step8b:C_IssueLateFvtEntities."
                        [pool-id stoicism-dptf-id stoic-power-score-id]
                    )
                )
            )
        ))
    (defun C_Step8_IssueFvtEntities:string
        (patron:string owner-konto:string lp-denominator:string)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                    (farm-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_OURO_LP_FARM))
                    (sub-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_SUBSIDIARY_TREASURY))
                    (coding-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_CODING_TREASURY))
                    (snakes-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_SNAKES_TREASURY))
                    (shares-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_SHARES_TREASURY))
                    (bloodshed-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_BLOODSHED_TREASURY))
                )
                (if (!= lp-denominator "")
                    (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_OURO_LP_FARM 0 lp-denominator)
                    true
                )
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_SUBSIDIARY_TREASURY 2 BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_CODING_TREASURY 2 BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_SNAKES_TREASURY 2 BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_SHARES_TREASURY 2 BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_BLOODSHED_TREASURY 2 BOOT|TREASURY_COMMON)
                (format "AQP-BOOT Step 8 done. fvt-ids=[farm={} sub-treasury={} coding-treasury={} snakes-treasury={} shares-treasury={} bloodshed-treasury={}]. NEXT=Step9:C_AddScoreEntity."
                    [
                        (if (!= lp-denominator "") farm-id "skipped")
                        sub-treasury-id coding-treasury-id snakes-treasury-id shares-treasury-id
                        bloodshed-treasury-id
                    ]
                )
            )
        )
    )
    (defun C_Step8b_IssueLateFvtEntities:string
        (patron:string owner-konto:string)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                    (nosferatu-treasury-id:string
                        (ref-U|DALOS::UDC_Makeid BOOT|FVT_NOSFERATU_TREASURY))
                    (wondercoach-treasury-id:string
                        (ref-U|DALOS::UDC_Makeid BOOT|FVT_WONDERCOACH_TREASURY))
                    (stoicism-vault-id:string
                        (ref-U|DALOS::UDC_Makeid BOOT|FVT_STOICISM_VAULT))
                )
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                    BOOT|FVT_NOSFERATU_TREASURY BOOT|FVT_CLASS_TREASURY BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                    BOOT|FVT_WONDERCOACH_TREASURY BOOT|FVT_CLASS_TREASURY BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                    BOOT|FVT_STOICISM_VAULT BOOT|FVT_CLASS_VAULT BOOT|TREASURY_COMMON)
                (format "AQP-BOOT Step 8b done. fvt-ids=[nosferatu-treasury={} wondercoach-treasury={} stoicism-vault={}]. NEXT=Step9b:C_AddLateFvtScoreEntities."
                    [nosferatu-treasury-id wondercoach-treasury-id stoicism-vault-id]
                )
            )
        )
    )
    (defun C_Step9_AddFvtScoreEntities:string
        (patron:string sub-treasury-id:string coding-treasury-id:string snakes-treasury-id:string shares-treasury-id:string bloodshed-treasury-id:string subsidiary-score-ids:[string] coding-score-id:string snakes-score-id:string shares-score-id:string bloodshed-score-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                    )
                    (enforce (= (length subsidiary-score-ids) 5) "Step 9 expects subsidiary-score-ids×5.")
                    (map
                        (lambda (score-id:string)
                            (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto sub-treasury-id) sub-treasury-id BOOT|SCORE_ENTITY_SCORE score-id)
                        )
                        subsidiary-score-ids
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto coding-treasury-id) coding-treasury-id BOOT|SCORE_ENTITY_SCORE coding-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto snakes-treasury-id) snakes-treasury-id BOOT|SCORE_ENTITY_SCORE snakes-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto shares-treasury-id) shares-treasury-id BOOT|SCORE_ENTITY_SCORE shares-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id BOOT|SCORE_ENTITY_SCORE bloodshed-score-id)
                    (format "AQP-BOOT Step 9 done. score-entities=[sub=5 coding=1 snakes=1 shares=1]. fvt-ids=[sub-treasury={} coding-treasury={} snakes-treasury={} shares-treasury={}]. NEXT=Step10:C_IssueMultipletFamily."
                        [
                            sub-treasury-id coding-treasury-id snakes-treasury-id shares-treasury-id
                        ]
                    )
                )
            )
        ))
    (defun C_Step9b_AddLateFvtScoreEntities:string
        (patron:string nosferatu-treasury-id:string wondercoach-treasury-id:string stoicism-vault-id:string core-nosferatu-score-id:string core-wondercoach-score-id:string stoic-power-score-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                        (ref-FVT::UR_FVT|OwnerKonto nosferatu-treasury-id)
                        nosferatu-treasury-id BOOT|SCORE_ENTITY_SCORE core-nosferatu-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                        (ref-FVT::UR_FVT|OwnerKonto wondercoach-treasury-id)
                        wondercoach-treasury-id BOOT|SCORE_ENTITY_SCORE core-wondercoach-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                        (ref-FVT::UR_FVT|OwnerKonto stoicism-vault-id)
                        stoicism-vault-id BOOT|SCORE_ENTITY_SCORE stoic-power-score-id)
                    (format "AQP-BOOT Step 9b done. admitted=[{}->{} {}->{} {}->{}]. NEXT=Step12b:C_AddLateFvtRewardLinks."
                        [
                            core-nosferatu-score-id nosferatu-treasury-id
                            core-wondercoach-score-id wondercoach-treasury-id
                            stoic-power-score-id stoicism-vault-id
                        ]
                    )
                )
            )
        ))
    (defun C_Step10_IssueMultipletFamily:string
        (patron:string ouro-id:string auryn-id:string elite-auryn-id:string ats-0-1-id:string ats-1-2-id:string)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                    (family-id:string (concat ["F" "|" ouro-id "|" auryn-id "|" elite-auryn-id]))
                )
                (ref-TS02-C3::AQP-FVT|C_IssueMultipletFamily
                    patron patron ouro-id auryn-id elite-auryn-id ats-0-1-id ats-1-2-id
                )
                (format "AQP-BOOT Step 10 done. multiplet-family-id={}. tokens=[ouro={} auryn={} elite={}] ats=[{} {}]. NEXT=Step11:C_IssueTriplet+AddScoreEntity."
                    [family-id ouro-id auryn-id elite-auryn-id ats-0-1-id ats-1-2-id]
                )
            )
        )
    )
    (defun C_Step11_WireFarmTriplet:string
        (patron:string farm-id:string bronze-score-id:string silver-score-id:string golden-score-id:string ouro-id:string multiplet-family-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                        (wire-farm:bool
                            (and
                                (!= farm-id "")
                                (!= farm-id "skipped")
                            )
                        )
                        (triplet-id:string (concat ["T" "|" bronze-score-id "|" silver-score-id "|" golden-score-id]))
                    )
                    (if wire-farm
                        (do
                            (ref-TS02-C3::AQP-SCR|C_IssueTriplet patron patron bronze-score-id silver-score-id golden-score-id)
                            (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto farm-id) farm-id BOOT|SCORE_ENTITY_TRIPLET triplet-id)
                            (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto farm-id) farm-id [ouro-id] false multiplet-family-id false)
                        )
                        true
                    )
                    (format "AQP-BOOT Step 11 done. farm={} triplet-id={} multiplet-family-id={} ouro-reward={}. NEXT=Step12:C_AddRewardLink."
                        [
                            (if wire-farm farm-id "skipped")
                            (if wire-farm triplet-id "skipped")
                            (if wire-farm multiplet-family-id "skipped")
                            (if wire-farm ouro-id "skipped")
                        ]
                    )
                )
            )
        ))
    (defun C_Step12_AddFvtRewardLinks:string
        (patron:string sub-treasury-id:string coding-treasury-id:string snakes-treasury-id:string shares-treasury-id:string bloodshed-treasury-id:string reward-auryn-id:string reward-ouroboros-id:string reward-wstoa-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                        (ref-U|CT:module{OuronetConstantsV2} U|CT)
                        (bar:string (ref-U|CT::CT_BAR))
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto sub-treasury-id) sub-treasury-id [reward-auryn-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto coding-treasury-id) coding-treasury-id [reward-wstoa-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto snakes-treasury-id) snakes-treasury-id [reward-auryn-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto shares-treasury-id) shares-treasury-id [reward-ouroboros-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id [reward-auryn-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id [reward-wstoa-id] false bar false)
                    (format "AQP-BOOT Step 12 done. reward-links=[{}<-auryn {}<-wstoa {}<-auryn {}<-ouroboros {}<-auryn+wstoa]. rewards=[auryn={} wstoa={} ouroboros={}]. Bootstrap complete — ready for inject/stake/collect."
                        [
                            sub-treasury-id coding-treasury-id snakes-treasury-id shares-treasury-id
                            bloodshed-treasury-id
                            reward-auryn-id reward-wstoa-id reward-ouroboros-id
                        ]
                    )
                )
            )
        ))
    (defun C_Step12b_AddLateFvtRewardLinks:string
        (patron:string nosferatu-treasury-id:string wondercoach-treasury-id:string stoicism-vault-id:string nosferatu-reward-id:string wondercoach-reward-id:string stoicism-reward-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                        (ref-U|CT:module{OuronetConstantsV2} U|CT)
                        (bar:string (ref-U|CT::CT_BAR))
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto nosferatu-treasury-id)
                        nosferatu-treasury-id [nosferatu-reward-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto wondercoach-treasury-id)
                        wondercoach-treasury-id [wondercoach-reward-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto stoicism-vault-id)
                        stoicism-vault-id [stoicism-reward-id] false bar false)
                    (format "AQP-BOOT Step 12b done. reward-links=[{}<-{} {}<-{} {}<-{}]. The three late entities are now stakeable. NEXT=Step13:C_Step13_CreateCustodiansVault."
                        [
                            nosferatu-treasury-id nosferatu-reward-id
                            wondercoach-treasury-id wondercoach-reward-id
                            stoicism-vault-id stoicism-reward-id
                        ]
                    )
                )
            )
        ))
    (defun C_Step13_CreateCustodiansVault:string
        (patron:string owner-konto:string custodians-dpsf-id:string ouro-id:string multiplet-family-id:string)
        (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK) (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                        (fvt-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_CUSTODIANS_VAULT))
                        (bronze-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_BRONZE))
                        (silver-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_SILVER))
                        (golden-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_GOLDEN))
                        (triplet-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_TRIPLET))
                        (og-boost-class-id:string (ref-U|DALOS::UDC_Makeid BOOT|CUSTODIANS_OG_BOOST_CLASS))
                        (custodians-dpsf-owner:string
                            (ref-ANK::URC_AnchorableAssetOwner custodians-dpsf-id [false true]))
                    )
                    (ref-TS02-C3::AQP-ANK|C_IssueSemiFungibleAnchor patron custodians-dpsf-owner BOOT|CUSTODIANS_OG_ANCHOR
                        custodians-dpsf-id true BOOT|CUSTODIANS_OG_BOOST_CLASS
                        BOOT|CUSTODIANS_ANK_PRECISION BOOT|CUSTODIANS_OG_PROMILE BOOT|CUSTODIANS_OG_NONCE)
                    (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_BRONZE
                        3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                        BOOT|CUSTODIANS_NONCES_BRONZE BOOT|CUSTODIANS_VALUE_BRONZE og-boost-class-id)
                    (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_SILVER
                        3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                        BOOT|CUSTODIANS_NONCES_SILVER BOOT|CUSTODIANS_VALUE_SILVER og-boost-class-id)
                    (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_GOLDEN
                        3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                        BOOT|CUSTODIANS_NONCES_GOLDEN BOOT|CUSTODIANS_VALUE_GOLDEN og-boost-class-id)
                    (ref-TS02-C3::AQP-SCR|C_CombineTripletScoreModel patron patron BOOT|MODEL_CUSTODIANS_TRIPLET
                        bronze-model-id silver-model-id golden-model-id)
                    (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_CUSTODIANS_VAULT 0 ouro-id)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id [ouro-id] false multiplet-family-id false)
                    (ref-TS02-C3::AQP-FVT|C_SetQualitySplit patron (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id ouro-id
                        BOOT|REWARD_MODE_HETEROGENEOUS
                        BOOT|CUSTODIANS_SPLIT_BRONZE BOOT|CUSTODIANS_SPLIT_SILVER BOOT|CUSTODIANS_SPLIT_GOLDEN)
                    (ref-TS02-C3::AQP-DSA|C_DefineDelegationVault patron patron fvt-id triplet-model-id
                        BOOT|CUSTODIANS_UNIT_SCORE multiplet-family-id)
                    (format "AQP-BOOT Step 13 done. fvt={} triplet-model={} models=[bronze={} silver={} golden={}] og-boost-class={} (+5%% on nonce 4) unit-score={} (agency gate {}). Each agency now brings its OWN stamped pool -- Step 14 issues it. NEXT=Step13a:C_Step13a_ConfigureDsaOracleGlobals -- RUN IT WITH external-oracle-on=false BEFORE any agency opens, or every agency captures ZERO: the switch DEFAULTS TO TRUE and TRUE with no oracle write means an effective capture of 0."
                        [
                            fvt-id triplet-model-id
                            bronze-model-id silver-model-id golden-model-id
                            (ref-U|DALOS::UDC_Makeid BOOT|CUSTODIANS_OG_BOOST_CLASS)
                            BOOT|CUSTODIANS_UNIT_SCORE (/ (dec BOOT|CUSTODIANS_UNIT_SCORE) 2.0)
                        ]
                    )
                )
            )
        ))
    (defun C_Step13a_ConfigureDsaOracleGlobals:string
        (patron:string executor:string external-oracle-on:bool oracle-validity-seconds:integer)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                )
                (ref-TS02-C3::AQP-DSA|A_ToggleExternalOracle patron executor external-oracle-on)
                (ref-TS02-C3::AQP-DSA|A_SetOracleValidity patron executor oracle-validity-seconds)
                (format "AQP-BOOT Step 13a done. external-oracle={} oracle-validity={}s ({}h). {} NEXT=Step14:CC_Step14_OpenCustodiansAgency while oracling is OFF. Step13b is for LATER: it registers the reporter guard AND arms the staleness clock in one inseparable operation, so running it before a reporter exists zeroes every agency."
                    [
                        external-oracle-on oracle-validity-seconds
                        (round (/ (dec oracle-validity-seconds) 3600.0) 2)
                        (if external-oracle-on
                            "Agencies now capture ONLY on a fresh oracle write -- capture is 0 until one lands."
                            "Oracling BYPASSED -- every agency captures its stored weight, no oracle needed.")
                    ]
                )
            )
        )
    )
    (defun C_Step13b_SetCustodiansOracleAuth:string
        (patron:string executor:string fvt-id:string oracle-guard:guard)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                )
                (ref-TS02-C3::AQP-DSA|C_SetOracleAuth patron executor fvt-id oracle-guard)
                (format "AQP-BOOT Step 13b done. Oracle authority registered on vault {} and the oracle-on expiry is ARMED. Capture now requires a write fresher than the global validity window. NEXT=Step14:CC_Step14_OpenCustodiansAgency (per operator), then Step14b per agency."
                    [fvt-id]
                )
            )
        )
    )
    (defun CC_Step14_OpenCustodiansAgency:string
        (patron:string agency-name:string fvt-id:string stake-nonces:[integer]
         fee-per-mille:integer)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let*
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ref-DPDC:module{DpdcV4} DPDC)
                    (collectable-id:string
                        (ref-SCR::URC_ModelCollectableId (ref-DSA::UR_DSA-TMP|ModelId fvt-id)))
                )
                (format "AQP-BOOT Step 14 done (V60: via CC_IssueAgency, one stamped pool per agency). {} NEXT=Step15:C_Step15_CreateVestaPoolAndScores while oracling is OFF -- Step14b (the oracle write) only matters once Step13b has armed it. Repeat THIS step per operator first."
                    [ (ref-TS02-C3::AQP-DSA|CC_IssueAgency patron patron fvt-id agency-name
                          fee-per-mille stake-nonces
                          (ref-DPDC::UR_AccountNoncesSupplies patron collectable-id true stake-nonces)) ]
                )
            )
        )
    )
    (defun C_Step14b_WriteCustodiansOracle:string
        (patron:string fvt-id:string triplet-id:string nodes:integer uptime:integer)
        (let
            (
                (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
            )
            (ref-TS02-C3::AQP-DSA|C_OracleWrite patron fvt-id triplet-id nodes uptime)
            (format "AQP-BOOT Step 14b done. Agency {} reported nodes={} uptime={}/1000 on vault {}; capture recomputed with a fresh timestamp. {} NEXT=Step15:C_Step15_CreateVestaPoolAndScores."
                [
                    triplet-id nodes uptime fvt-id
                    (if (= uptime 1000)
                        "Full uptime -- nothing routed to royalty."
                        (format "Shortfall of {}/1000 routed to the vault royalty pool." [(- 1000 uptime)]))
                ]
            )
        )
    )
    (defun C_Step15_CreateVestaPoolAndScores:string
        (patron:string owner-konto:string vesta-id:string vesta-boost-class-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                        (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_VESTA))
                        (umi-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_UNIFIED_MINING))
                        (vp-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_VESTA_POWER))
                        (stake-asset-owner:string
                            (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset
                                BOOT|POOL_CLASS_TF vesta-id))
                    )
                    (ref-TS02-C3::AQP-POOL|C_Issue
                        patron stake-asset-owner BOOT|POOL_VESTA vesta-id BOOT|POOL_CLASS_TF)
                    (ref-TS02-C3::AQP-SCR|C_IssueTrueFungibleScore
                        patron owner-konto BOOT|SCORE_UNIFIED_MINING BOOT|PRECISION BOOT|MX_FROZEN)
                    (ref-TS02-C3::AQP-SCR|C_IssueTrueFungibleScore
                        patron owner-konto BOOT|SCORE_VESTA_POWER BOOT|PRECISION BOOT|MX_FROZEN)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron stake-asset-owner pool-id umi-id)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron stake-asset-owner pool-id vp-id)
                    (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink
                        patron owner-konto vp-id vesta-boost-class-id)
                    (format "AQP-BOOT Step 15 done. pool={} asset={} scores=[unified-mining-index={} (UNBOOSTED, for the UVV) vesta-power={} (VestaBooster {})]. The four Vesta legs all stake here. NEXT=Step16:C_CreateVestaVaults; A_MakeScoreCritical on the Unified Mining Index AFTER this step, never before."
                        [pool-id vesta-id umi-id vp-id vesta-boost-class-id]
                    )
                )
            )
        ))
    (defun C_Step16_CreateVestaVaults:string
        (patron:string owner-konto:string unified-mining-score-id:string vesta-power-score-id:string vesta-id:string wstoa-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                        (ref-U|CT:module{OuronetConstantsV2} U|CT)
                        (miner-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_VESTA_MINER))
                        (maker-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_VESTA_MAKER))
                    )
                    (let
                        (
                            (bar:string (ref-U|CT::CT_BAR))
                        )
                        (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                            BOOT|FVT_VESTA_MINER BOOT|FVT_CLASS_VAULT BOOT|TREASURY_COMMON)
                        (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                            BOOT|FVT_VESTA_MAKER BOOT|FVT_CLASS_VAULT BOOT|TREASURY_COMMON)
                        (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                            (ref-FVT::UR_FVT|OwnerKonto miner-id)
                            miner-id BOOT|SCORE_ENTITY_SCORE unified-mining-score-id)
                        (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                            (ref-FVT::UR_FVT|OwnerKonto maker-id)
                            maker-id BOOT|SCORE_ENTITY_SCORE vesta-power-score-id)
                        (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                            (ref-FVT::UR_FVT|OwnerKonto miner-id) miner-id [wstoa-id] false bar false)
                        (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                            (ref-FVT::UR_FVT|OwnerKonto maker-id) maker-id [vesta-id] false bar false)
                        (format "AQP-BOOT Step 16 done. vesta-miner={} (score {}, lane wstoa={}, plus the VIRTUAL native-Unity lane via the UVV) vesta-maker={} (score {}, lane vesta={} -- the 13%% share). NEXT=Step17:C_CreateUnityVault."
                            [miner-id unified-mining-score-id wstoa-id
                             maker-id vesta-power-score-id vesta-id]
                        )
                    )
                )
            )
        ))
    (defun C_Step17_CreateUnityVault:string
        (patron:string owner-konto:string unity-dptf-id:string unity-boost-class-id:string vesta-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
            (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
                (with-capability (GOV|AQP_BOOT_ADMIN)
                    (let
                        (
                            (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                            (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                            (ref-U|CT:module{OuronetConstantsV2} U|CT)
                            (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_UNITY))
                            (score-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_UNITY_POWER))
                            (fvt-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_UNITY_VAULT))
                            (stake-asset-owner:string
                                (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset
                                    BOOT|POOL_CLASS_TF unity-dptf-id))
                        )
                        (let
                            (
                                (bar:string (ref-U|CT::CT_BAR))
                            )
                            (ref-TS02-C3::AQP-POOL|C_Issue
                                patron stake-asset-owner BOOT|POOL_UNITY unity-dptf-id BOOT|POOL_CLASS_TF)
                            (ref-TS02-C3::AQP-SCR|C_IssueTrueFungibleScore
                                patron owner-konto BOOT|SCORE_UNITY_POWER BOOT|PRECISION BOOT|MX_FROZEN)
                            (ref-TS02-C3::AQP-POOL|C_AddScore patron stake-asset-owner pool-id score-id)
                            (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink
                                patron owner-konto score-id unity-boost-class-id)
                            (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                                BOOT|FVT_UNITY_VAULT BOOT|FVT_CLASS_VAULT BOOT|TREASURY_COMMON)
                            (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                                (ref-FVT::UR_FVT|OwnerKonto fvt-id)
                                fvt-id BOOT|SCORE_ENTITY_SCORE score-id)
                            (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                                (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id [vesta-id] false bar false)
                            (format "AQP-BOOT Step 17 done. vault={} pool={} asset={} score={} (UnityBooster {}) lane vesta={} -- the 6%% share. NEXT=Step18:C_CreateSilverStoaLpFarm."
                                [fvt-id pool-id unity-dptf-id score-id unity-boost-class-id vesta-id]
                            )
                        )
                    )
                )
            )
        ))
    (defun C_Step18_CreateSilverStoaLpFarm:string
        (patron:string owner-konto:string sstoa-lp-id:string lp-denominator-id:string stoa-boost-class-id:string vesta-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV7} AQP-POOL))
            (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
                (with-capability (GOV|AQP_BOOT_ADMIN)
                    (let
                        (
                            (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                            (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                            (ref-U|CT:module{OuronetConstantsV2} U|CT)
                            (fvt-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_SILVER_STOA_LP_FARM))
                            (pool:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_SSTOA_LP))
                            (score:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_SSTOA_LP))
                        )
                        (let
                            (
                                (bar:string (ref-U|CT::CT_BAR))
                                (pool-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset
                                                        BOOT|FVT_CLASS_FARM sstoa-lp-id))
                            )
                            (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                                patron owner-konto BOOT|SCORE_SSTOA_LP BOOT|PRECISION
                                lp-denominator-id BOOT|MX_FROZEN BOOT|MX_SLEEPING)
                            (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink
                                patron owner-konto score stoa-boost-class-id)
                            (ref-TS02-C3::AQP-POOL|C_Issue
                                patron pool-owner BOOT|POOL_SSTOA_LP sstoa-lp-id BOOT|FVT_CLASS_FARM)
                            (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-owner pool score)
                            (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                                BOOT|FVT_SILVER_STOA_LP_FARM BOOT|FVT_CLASS_FARM lp-denominator-id)
                            (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                                (ref-FVT::UR_FVT|OwnerKonto fvt-id)
                                fvt-id BOOT|SCORE_ENTITY_SCORE score)
                            (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                                (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id [vesta-id] false bar false)
                            (format "AQP-BOOT Step 18 done. farm={} (lane vesta={} -- the 34%% share) pool={} score={} lp={} denominated in {}, boosted by StoaBooster {}. The LP is the SSTOA-OURO-WSTOA triple pair LP -- the SAME token the OuroLpFarm takes, in a SEPARATE pool, so staking it is a CHOICE of farm. NEXT=Step19:C_AddLegacyVestaLanes."
                                [fvt-id vesta-id pool score sstoa-lp-id lp-denominator-id
                                 stoa-boost-class-id]
                            )
                        )
                    )
                )
            )
        ))
    (defun C_Step19_AddLegacyVestaLanes:string
        (patron:string ouro-lp-farm-id:string stoicism-vault-id:string vesta-id:string unity-dptf-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                        (ref-U|CT:module{OuronetConstantsV2} U|CT)
                        (bar:string (ref-U|CT::CT_BAR))
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto ouro-lp-farm-id)
                        ouro-lp-farm-id [vesta-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto stoicism-vault-id)
                        stoicism-vault-id [vesta-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto stoicism-vault-id)
                        stoicism-vault-id [unity-dptf-id] false bar false)
                    (format "AQP-BOOT Step 19 done. vesta={} lanes on [ouro-lp-farm={} (27%%) stoicism-vault={} (20%%)], plus a unity={} lane on the stoicism vault. NEXT=Step20:CC_SplitVestaEmission."
                        [vesta-id ouro-lp-farm-id stoicism-vault-id unity-dptf-id]
                    )
                )
            )
        ))
    (defun CC_Step20_SplitVestaEmission:string
        (patron:string executor:string unity-vault-id:string vesta-maker-id:string stoicism-vault-id:string ouro-lp-farm-id:string silver-lp-farm-id:string vesta-id:string amount:decimal)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                )
                (let
                    (
                        (p:integer (ref-DPTF::UR_Decimals vesta-id))
                    )
                    (let
                        (
                            (unity:decimal  (floor (* amount BOOT|VESTA_SPLIT_UNITY_VAULT) p))
                            (maker:decimal  (floor (* amount BOOT|VESTA_SPLIT_VESTA_MAKER) p))
                            (stoic:decimal  (floor (* amount BOOT|VESTA_SPLIT_STOICISM) p))
                            (ouro:decimal   (floor (* amount BOOT|VESTA_SPLIT_OURO_LP) p))
                        )
                        (let
                            (
                                (silver:decimal
                                    (- amount (fold (+) 0.0 [unity maker stoic ouro])))
                            )
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor unity-vault-id vesta-id unity)
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor vesta-maker-id vesta-id maker)
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor stoicism-vault-id vesta-id stoic)
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor ouro-lp-farm-id vesta-id ouro)
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor silver-lp-farm-id vesta-id silver)
                            (format "AQP-BOOT Step 20 done. vesta={} total={} split=[unity-vault={} vesta-maker={} stoicism={} ouro-lp={} silver-lp={}] (the last is the REMAINDER, so the five sum to the input exactly)."
                                [vesta-id amount unity maker stoic ouro silver]
                            )
                        )
                    )
                )
            )
        )
    )
    (defun C_IssueGenericEarningVault:string
        (patron:string owner-konto:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
        (let ((ref-TS02-C3:module{TalosStageTwo_ClientThreeV22} TS02-C3))
            (ref-TS02-C3::AQP-FVT|C_IssueGenericEarningVault
                patron owner-konto vault-name stake-dptf-id reward-dptf-id)
        ))
)


