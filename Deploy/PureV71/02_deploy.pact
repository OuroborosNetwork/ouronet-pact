;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 2 of 2
;; This is STEP 2 of 2 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-1 must have run first, including the init steps between deploys.
;; 1 source file(s), 156,577 gas measured in the REPL gas model, 117,831 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   2_CITIZEN/Stage_Z/03_DSP+.pact
;;
;; TOTAL: 1 interface(s), 1 module(s), 11 table(s)
;; What it DEPLOYS, in load order:
;;   -- 2_CITIZEN/Stage_Z/03_DSP+.pact
;;      interface  DispenserV13
;;      module     DSP
;;      table      P|T
;;      table      P|MT
;;      table      OuroEmission
;;      table      OuroEmission|Cursor
;;      table      IgnisDistribution
;;      table      IgnisDistribution|Cursor
;;      table      IgnisDistribution|Config
;;      table      VestaForge|Config
;;      table      VestaForge|Ledger
;;      table      VestaEmission
;;      table      VestaEmission|Cursor
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 2_CITIZEN/Stage_Z/03_DSP+.pact ==============================
(interface DispenserV13
    (defun UC_KosonicAutostakeSplit:[decimal] (input:decimal ip:integer))
    (defun UC_OuroCeiling:decimal (block-height:integer))
    (defun UC_EmissionDay:integer (block-height:integer))
    (defun UC_EmissionDayFirstBlock:integer (day:integer))
    (defun UCv_EmissionLegIndex:integer (leg:integer))
    (defun UC_DailyOuroEmission:decimal (supply-ceiling:decimal current-ouro-supply:decimal ip:integer))
    (defun UC_StageTwoEmission:[decimal] (current-ouro-supply:decimal ip:integer))
    (defun UC_IgnisDistributionDay:integer (block-height:integer))
    (defun UC_IgnisDistributionSplit:[decimal] (input:decimal ip:integer))
    (defun UCv_IgnisDistributionLegIndex:integer (leg:integer))
    (defun UC_VestaEmissionDay:integer (block-height:integer))
    (defun UC_VestaForgeOutput:decimal (amount:decimal multiplier:decimal precision:integer))
    (defun URC_OuroEmissionLastMinted:integer ())
    (defun URC_OuroEmissionDue:integer ())
    (defun URC_OuroEmissionLegExecuted:bool (day:integer leg:integer))
    (defun URC_OuroEmissionSettled:bool (day:integer))
    (defun URC_OuroEmissionLastSettled:integer ())
    (defun URC_OuroEmissionRecorded:bool (day:integer))
    (defun URC_OuroEmissionFirstUnsettled:integer ())
    (defun UR_IgnisDistributionMinThreshold:decimal ())
    (defun UR_IgnisDistributionMaxDaily:decimal ())
    (defun URC_IgnisDistributionLastRecorded:integer ())
    (defun URC_IgnisDistributionLegExecuted:bool (day:integer leg:integer))
    (defun URC_IgnisDistributionSettled:bool (day:integer))
    (defun URC_IgnisDistributionLastSettled:integer ())
    (defun URC_IgnisDistributionRecorded:bool (day:integer))
    (defun URC_IgnisDistributionFirstUnsettled:integer ())
    (defun URC_VestaEmissionLastRecorded:integer ())
    (defun URC_VestaEmissionLegExecuted:bool (day:integer leg:integer))
    (defun URC_VestaEmissionSettled:bool (day:integer))
    (defun URC_VestaEmissionLastSettled:integer ())
    (defun URC_VestaEmissionRecorded:bool (day:integer))
    (defun URC_VestaEmissionFirstUnsettled:integer ())
    (defun URC_DailyOURO ())
    (defun URC_DailyKOSON (iz-game-live:bool))
    (defun UR_VestaPrimalId:string ())
    (defun UR_VestaRawId:string ())
    (defun UR_VestaCondensedId:string ())
    (defun UR_VestaNativeId:string ())
    (defun UR_VestaRawBurned:decimal ())
    (defun UR_VestaCondensedBurned:decimal ())
    (defun UR_VestaPlainMinted:decimal ())
    (defun UR_VestaSleepingMinted:decimal ())
    (defun UR_VestaFrozenMinted:decimal ())
    (defun UR_VestaBlessedMinted:decimal ())
    (defun URC_VestaForgeInputBurned:decimal ())
    (defun URC_VestaForgeNativeMinted:decimal ())
    (defun URC_VestaForgeUplift:decimal ())
    (defun URC_VestaMaxSleepYears:integer (account:string))
    (defun URCv_VestaSleepingOutput:decimal (account:string amount:decimal years:integer))
    (defun URCv_VestaFrozenOutput:decimal (account:string amount:decimal))
    (defun URC_VestaForgeIds:[string] ())
    (defun URC_VestaNativePrecision:integer ())
    (defun URC_VestaSleepingOutputSafe:decimal (amount:decimal years:integer))
    (defun URC_VestaFrozenOutputSafe:decimal (account:string amount:decimal))
    (defun UEV_VestaFrozenTier (account:string))
    (defun UEV_VestaForgeConfigured ())
    (defun UEV_VestaSleepYears (account:string years:integer))
    (defun A_OuroMinterStageOne:[decimal] ())
    (defun A_OuroMinterStageTwo_Mint:[decimal] ())
    (defun A_OuroMinterStageTwoStepZero:string ())
    (defun A_KosonMinterStageOne ())
    (defun A_KosonMinterStageOne_1of3 ())
    (defun A_KosonMinterStageOne_2of3 ())
    (defun A_KosonMinterStageOne_3of3 ())
    (defun AA_OuroMinterStageTwoLeg:string (day:integer leg:integer fresh:bool))
    (defun AA_OuroMinterStageTwoFullFlow:string ())
    (defun A_StoicismRewardFlowStepOne:decimal ())
    (defun AA_StoicismFullRewardFlow:string (fvt-id:string))
    (defun AA_CustodiansDrainStep:string (fvt-id:string fresh:bool))
    (defun A_IgnisDistributorRecord:[decimal] ())
    (defun A_IgnisDistributorStepZero:string ())
    (defun AA_IgnisDistributorLeg:string (day:integer leg:integer fresh:bool))
    (defun AA_IgnisDistributorFullFlow:string ())
    (defun A_SetIgnisDistributionLimits:string (min-threshold:decimal max-daily:decimal))
    (defun A_SetVestaTokens:string
        (primal-id:string raw-id:string condensed-id:string native-id:string))
    (defun A_VestaMinterRecord:[decimal] ())
    (defun A_VestaMinterStepZero:string ())
    (defun AA_VestaMinterLeg:string (day:integer leg:integer fresh:bool))
    (defun AA_VestaMinterFullFlow:string ())
    (defun C_MintVesta:string (patron:string executor:string amount:decimal))
    (defun C_MintSleepingVesta:string
        (patron:string executor:string amount:decimal years:integer))
    (defun C_MintFrozenVesta:string (patron:string executor:string amount:decimal))
    (defun C_MintBlessedVesta:string (patron:string executor:string amount:decimal))
)
(module DSP GOV
    (implements OuronetPolicyV2)
    (implements DispenserV13)
    (defconst GOV|MD_DSP                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defconst GOV|SC_DSP                                (keyset-ref-guard DSP|SC_KEY))
    (defcap GOV ()                                      (compose-capability (GOV|DSP_ADMIN)))
    (defcap GOV|DSP_ADMIN ()
        (enforce-one
            "DSP Dispencer Admin not satisfed"
            [
                (enforce-guard GOV|MD_DSP)
                (enforce-guard GOV|SC_DSP)
            ]
        )
    )
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|DSPKey ()                                (+ (CT_Namespace) ".dh_sc_dispenser-keyset"))
    (defun GOV|CSTKey ()                                (+ (CT_Namespace) ".dh_sc_custodians-keyset"))
    (defun GOV|DSP1|SC_NAME ()                          (at 0 ["Ѻ.hÜ5ĞÊÜεŞΓõè1Ă₳äàÄìãÓЦφLÕзЯŮμĞ₿мK6àŘуVćχδдзηφыβэÎχUHRêγBğΛ∇VŒižďЬШ£îOÜøE4ÖFSõЩЩAłκè1ččΨΦŻЖэч6Iчη₱ØćнúŒψУćÀyпãЗцÚäδÏÍtςřïçγț6γÎęôigFzÝûηы₿ÏЬüБэΞčмŃт₳ŘчjζsŠȚHъĘïЦ0"]))
    (defun GOV|CST1|SC_NAME ()                          (at 0 ["Ѻ.Щę7ãŽÓλ4ěПîЭđЮЫAďбQOχnиИДχѺNŽł6ПžιéИąĞuπЙůÞ1ęrПΔżæÍžăζàïαŮŘDzΘ€ЦBGÝŁЭЭςșúÜđŻõËŻκΩÎzŁÇÉΠмłÔÝÖθσ7₱в£μŻzéΘÚĂИüyćťξюWc2И7кςαTnÿЩE3MVTÀεPβafÖôoъBσÂбýжõÞ7ßzŁŞε0âłXâÃЛ"]))
    (defun GOV|DSP2|SC_NAME ()                          (+ "Σ" (drop 1 (GOV|DSP1|SC_NAME))))
    (defun GOV|CST2|SC_NAME ()                          (+ "Σ" (drop 1 (GOV|CST1|SC_NAME))))
    (defun GOV|DSP|PBL ()                               (at 0 ["9G.o0n0iHmGhkch5aEqr0wcpEKpuqgGt5uvFapDLb94GwCbJvBga5H4xrFAx41CbMMH0M7AHmqFnrafceFmaHBfjsH51ggCxJmu5DMpK4jGg0rpogpD26r4yiykAIkaqDz61sHGewpxl1tly780ahKxbEB7uD8FlvA1nGppsttz3AhIhbxlhJ3BpI3Hehf5tCM6bfqF9o6ryb3bErqJwEDJmMGFC9HEeDiLKAtMgqaajzK2b0yg2sE0lJMp2K8I6sjfwnyhyL5vnycpMpeCgagdlnbMMMaA9trHLx4FxLym6KqCFAxCFwFHohfbcolG3u5wGo06M1fMBKpC64Mgm4584tH93Hpmop4tLpD7157GLo7mejJk8ryrA229K07D2hbhtanzCgdtjziBs9yqvHLq78EFEsD1fpEeD0pMhJeLEMEsqu8zf816cLErk4aDC22GnsC9774C59iaLFKkzKzh11xnAEalcpGcLf7aecGBHu5IABIGq8sEFa9Ahi5inermzrys3HcLpz2degMmAEy8hKsI83zvaCta8Ksimgn3qmv4r4jocMsIAwDeEfzE"]))
    (defun GOV|CST|PBL ()                               (at 0 ["9H.abeq3vvcwJp9gl2Kdt5xb7djJwdB35bCgkIaF3r0k38kBF6La1M6ci0ma2e5exMehsmwe1x3d6EpsIjxv95hAvc3uJweirnitcAAryxn9HaHJ1f0ya36BDfsrfaIBL4moIF3B8glb5pDBhta7pyxigEdt13ccEIKtCdyC6krMhB5iyqfEyB70zf5tjqn2xpDDzg9nA7auzzjxxtwLH80Lmdp4wAEcnqprGishhMLLefMnzDv9dFyM0n31fAcziHogCIM4kktFgydhHah7hmJurs3xCrGrs5qAEtjid0zioLHM58l8wogL2j0L9LIH21wI4lD1BlKq4445nos849CEzcm3DC9t67IH1r63pkgc9xFEGr8K6H3CCfg9aqDcApxaDuEomaKjEj6ft71gtEwbEJJmrAzfDolHrFfubcertjF2rE2wMywhv7HqIoHMCKEznMFCy2C6eyGyh1mIMeKJDDhwqIDIA5a2wvtt0HedKxmgDldafrrGdn5yDGHMexLFCrGv9aG50G82zIlE5z7cksfplf5taeiz8vlydDKmLaCcMgA7ne77hsbGHuu"]))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DSP|CALLER ()
        true
    )
    (defcap P|DRG ()
        true
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        (with-default-read P|MT P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := mp}
            mp
        )
    )
    (defun P|UEV_IMC ()
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
            )
            (ref-U|G::UEV_Any (P|UR_IMP))
        )
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        (with-capability (GOV|DSP_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|DSP_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" :
                            (if (contains policy-guard mp)
                                mp
                                (ref-U|LST::UC_AppL mp policy-guard)
                            )
                        }
                    )
                )
            )
        )
    )
    (defun P|A_RemoveIMP (policy-guard:guard)
        (with-capability (GOV|DSP_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (!= policy-guard dg) "The module's own SECURE seed cannot be revoked")
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" : (ref-U|LST::UC_RemoveItem mp policy-guard)}
                    )
                )
            )
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        (with-capability (GOV|DSP_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (contains dg policy-guards) "The module's own SECURE seed must be present")
                (write P|MT P|I
                    {"m-policies" : (distinct policy-guards)}
                )
            )
        )
    )
    (defun P|A_Define ()
        (let
            (
                (ref-P|DALOS:module{OuronetPolicyV2} DALOS)
                (mg:guard (create-capability-guard (P|DSP|CALLER)))
            )
            (ref-P|DALOS::P|A_Add
                "DSP|RemoteDalosGov"
                (create-capability-guard (P|DRG))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
        )
    )
    (defconst DSP|SC_STOA-NAME                          "k:78567097b68c98bf0c86a1938e60111a3bfc0ccadb858cc7f3630bc9da9dad99")
    (defconst CST|SC_STOA-NAME                          "k:309a1052856018a954d9692560934a3b8bb6fd0f283ab6eee5fc192b61c119a7")
    (defconst DSP|SC_KEY                                (GOV|DSPKey))
    (defconst DSP1|SC_NAME                              (GOV|DSP1|SC_NAME))
    (defconst DSP2|SC_NAME                              (GOV|DSP2|SC_NAME))
    (defconst DSP|PBL                                   (GOV|DSP|PBL))
    (defconst CST|SC_KEY                                (GOV|CSTKey))
    (defconst CST1|SC_NAME                              (GOV|CST1|SC_NAME))
    (defconst CST2|SC_NAME                              (GOV|CST2|SC_NAME))
    (defconst CST|PBL                                   (GOV|CST|PBL))
    (defconst GASLESS-PATRON                            (URC_Gassless))
    (defcap DSP|GOV ()
        true
    )
    (defcap SECURE ()
        true
    )
    (defun CT_Namespace ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_NS_USE)
        )
    )
    (defun URC_Gassless ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|DALOS|SC_NAME)
        )
    )
    (defschema EmissionLeg|Schema
        kind:string                 
        rt-id:string                
        amount:decimal              
        target:string               
        executed:bool)              
    (defschema OuroEmission|Schema
        day:integer                 
        block-height:integer        
        ceiling:decimal             
        supply-before:decimal       
        amount:decimal              
        on-time:bool                
        legs:[object{EmissionLeg|Schema}])  
    (defschema OuroEmission|CursorSchema
        last-minted-day:integer
        last-settled-day:integer)
    (deftable OuroEmission:{OuroEmission|Schema})
    (deftable OuroEmission|Cursor:{OuroEmission|CursorSchema})
    (defconst DSP-S2|SC_NAME                            (GOV|DSP-S2|SC_NAME))
    (defconst S2-BUCKET|SC_NAME                         DSP-S2|SC_NAME)
    (defconst OURO|EMISSION-GENESIS-BLOCK:integer 800000)
    (defconst OURO|EMISSION-BLOCKS-PER-DAY:integer 2880)
    (defconst OURO|EMISSION-CEILING-PER-BLOCK:decimal 0.1)
    (defconst OURO|MAX-SUPPLY:decimal 10000000.0)
    (defconst OURO|EMISSION-SPEED:decimal 10000.0)
    (defconst OURO|STAGE-TWO-SPEED:decimal 10000.0)
    (defconst DH|FVT-CUSTODIANS-VAULT:string      "CustodiansVault-ps_bB-76OYCJ")
    (defconst DH|FVT-SNAKES-TREASURY:string       "SnakesTreasury-x_P-KU2bWWt9")
    (defconst DH|FVT-COMPANYSHARES-TREASURY:string "CompanySharesTreasury-x_P-KU2bWWt9")
    (defconst DH|FVT-OURO-LP-FARM:string          "OuroLpFarm-x_P-KU2bWWt9")
    (defconst DH|FVT-SUBSIDIARY-TREASURY:string   "SubsidiaryTreasury-x_P-KU2bWWt9")
    (defconst EMISSION-LEG|CUSTODIANS:integer 1)
    (defconst EMISSION-LEG|SNAKES:integer 2)
    (defconst EMISSION-LEG|COMPANYSHARES:integer 3)
    (defconst EMISSION-LEG|FARM:integer 4)
    (defconst EMISSION-LEG|SUBSIDIARY:integer 5)
    (defconst EMISSION-LEG|TREASURY:integer 6)
    (defconst EMISSION-LEG|AUTOSTAKE:integer 7)
    (defconst EMISSION-LEG|COUNT:integer 7)
    (defcap DSP|S2-GOV ()
        true
    )
    (defcap DSP|OURO-EMISSION
        (day:integer block-height:integer supply-ceiling:decimal
         supply-before:decimal amount:decimal on-time:bool)
        @event
        true
    )
    (defcap DSP|STAGE-TWO-SETTLE (day:integer leg:integer)
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (compose-capability (DSP|S2-GOV))
    )
    (defcap DSP|STAGE-TWO-FLOW ()
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (compose-capability (DSP|S2-GOV))
    )
    (defcap DSP|STAGE-TWO-MINT ()
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (compose-capability (DSP|S2-GOV))
    )
    (defun GOV|DSP-S2|SC_NAME ()                        (at 0 ["Σ.i₿čУÕнЩťÛБoÛțmbюØДбgΣÞvhÉDτĞШU€ΛρÉycÇŒιЫWвфÓìÙõЙȚcąÅγXμSЛdăœρΣЫœąЛз4ěìvŹ₱OßeЛåγЬÿ5цůăÑœдżÛöÃŁτTĆĚŤйO9лцìŒUμvŤxBãĘΠÒÁõЪЖÌțȚeв¢jþψHtΣŹõÒqúΠğďßżpш2t3Şëχμι3DciüÏγλM"]))
    (defun GOV|DSP-S2|PBL ()                            (at 0 ["9G.Gj8lvMrcDLeieLBirwoqbGtgMlfxrC2840e62L93EfEyDuu8EsqxbMor9ofbK3B8Myv5Kgu3x4HhnukLFdHz8t4B604CEGayHseybKkvixzgvmk3LMpx5gM1yjxliprnnKfk7eyrzn5lrcHBwLvtcd7iM9sj2L85f6va68gns6hd3F5qzeABiKFiJ6vtpDxhGAeLwAov11BgMlbE9uHLv5eife0cathf0zhM25lmlbt6HpGL1wLgCIw035n9Bv7cocz5yF0Ent5os2v8fkJf7hsil7Lnon7FBvq6C9xu0fF641xDBMMC227AgdhLhDHB35t6dibw5tgmHdEiqhweiIlGj3eqMG3vrDBkin2oxDBLrcLjaiGdpLoLB7g5gHt0D2CJDIjzxn93hbF31sbux5B6Iin2K6CJgeo4cyu4a96xEpbE3yGG9mva7r48q4xtu652gm7EunHx58D2pI49b4KiEatxm0cdq1f5xpmqJt1IayBoiBAgwJcIrJC02yCzF1LxguMxcuwuo7i3gd3iHEuslC0gyGvxKCdm5L6pF9F04vhd05AJb3glLzk"]))
    (defun UC_OuroCeiling:decimal (block-height:integer)
        (if (< block-height OURO|EMISSION-GENESIS-BLOCK)
            OURO|MAX-SUPPLY
            (+ OURO|MAX-SUPPLY
               (* OURO|EMISSION-CEILING-PER-BLOCK
                  (dec (- block-height OURO|EMISSION-GENESIS-BLOCK))))
        )
    )
    (defun UC_EmissionDay:integer (block-height:integer)
        (if (< block-height OURO|EMISSION-GENESIS-BLOCK)
            0
            (+ 1 (/ (- block-height OURO|EMISSION-GENESIS-BLOCK) OURO|EMISSION-BLOCKS-PER-DAY))
        )
    )
    (defun UC_EmissionDayFirstBlock:integer (day:integer)
        (+ OURO|EMISSION-GENESIS-BLOCK (* (- day 1) OURO|EMISSION-BLOCKS-PER-DAY))
    )
    (defun UCv_EmissionLegIndex:integer (leg:integer)
        (enforce (and (>= leg 1) (<= leg EMISSION-LEG|COUNT))
            (format "Emission leg must be 1..{}, got {}" [EMISSION-LEG|COUNT leg]))
        (- leg 1)
    )
    (defun UC_DailyOuroEmission:decimal (supply-ceiling:decimal current-ouro-supply:decimal ip:integer)
        (floor (/ (- supply-ceiling current-ouro-supply) OURO|EMISSION-SPEED) ip)
    )
    (defun UC_StageTwoEmission:[decimal] (current-ouro-supply:decimal ip:integer)
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (daily:decimal
                    (UC_DailyOuroEmission
                        (UC_OuroCeiling (at "block-height" (chain-data)))
                        current-ouro-supply ip))
            )
            (+ [daily] (ref-U|DALOS::UC_StageTwoEmissionSplit daily ip))
        )
    )
    (defun UDC_EmissionLeg:object{EmissionLeg|Schema}
        (kind:string rt-id:string amount:decimal target:string)
        { "kind"     : kind
        , "rt-id"    : rt-id
        , "amount"   : amount
        , "target"   : target
        , "executed" : false }
    )
    (defun UDC_EmissionLegs:[object{EmissionLeg|Schema}]
        (ouro:string auryn:string auryndex:string emission:[decimal]
         snakes-auryn:decimal subs-auryn:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            [ (UDC_EmissionLeg "inject"   ouro  (at 1 emission) DH|FVT-CUSTODIANS-VAULT)
              (UDC_EmissionLeg "inject"   auryn snakes-auryn   DH|FVT-SNAKES-TREASURY)
              (UDC_EmissionLeg "inject"   ouro  (at 4 emission) DH|FVT-COMPANYSHARES-TREASURY)
              (UDC_EmissionLeg "inject"   ouro  (at 5 emission) DH|FVT-OURO-LP-FARM)
              (UDC_EmissionLeg "inject"   auryn subs-auryn     DH|FVT-SUBSIDIARY-TREASURY)
              (UDC_EmissionLeg "transfer" ouro  (at 2 emission)
                  (ref-DALOS::GOV|DHV1|SC_NAME))
              (UDC_EmissionLeg "fuel"     ouro  (at 6 emission) auryndex)
            ]
        )
    )
    (defun UR_OuroEmissionDay:object{OuroEmission|Schema} (day:integer)
        (read OuroEmission (int-to-str 10 day))
    )
    (defun URC_OuroEmissionLastMinted:integer ()
        (with-default-read OuroEmission|Cursor "cursor"
            { "last-minted-day" : 0 }
            { "last-minted-day" := d }
            d
        )
    )
    (defun URC_OuroEmissionDue:integer ()
        (let
            (
                (today:integer (UC_EmissionDay (at "block-height" (chain-data))))
                (next:integer (+ 1 (URC_OuroEmissionLastMinted)))
            )
            (if (and (> today 0) (<= next today)) next 0)
        )
    )
    (defun UR_OuroEmissionLegs:[object{EmissionLeg|Schema}] (day:integer)
        (at "legs" (UR_OuroEmissionDay day))
    )
    (defun UR_OuroEmissionLeg:object{EmissionLeg|Schema} (day:integer leg:integer)
        (at (UCv_EmissionLegIndex leg) (UR_OuroEmissionLegs day))
    )
    (defun URC_OuroEmissionLegExecuted:bool (day:integer leg:integer)
        (at "executed" (UR_OuroEmissionLeg day leg))
    )
    (defun URC_OuroEmissionOutstanding:[object{EmissionLeg|Schema}] (day:integer)
        (filter
            (lambda (l:object{EmissionLeg|Schema}) (not (at "executed" l)))
            (UR_OuroEmissionLegs day))
    )
    (defun URC_OuroEmissionSettled:bool (day:integer)
        (= 0 (length (URC_OuroEmissionOutstanding day)))
    )
    (defun URC_OuroEmissionLastSettled:integer ()
        (with-default-read OuroEmission|Cursor "cursor"
            { "last-settled-day" : 0 }
            { "last-settled-day" := d }
            d
        )
    )
    (defun URC_OuroEmissionRecorded:bool (day:integer)
        (with-default-read OuroEmission (int-to-str 10 day)
            { "day" : 0 } { "day" := d } (!= d 0))
    )
    (defun URC_OuroEmissionFirstUnsettled:integer ()
        (let*
            (
                (ls:integer (URC_OuroEmissionLastSettled))
                (hi:integer (URC_OuroEmissionLastMinted))
            )
            (if (> (+ 1 ls) hi)
                0
                (fold
                    (lambda (acc:integer d:integer)
                        (if (!= acc 0)
                            acc
                            (if (and (URC_OuroEmissionRecorded d) (not (URC_OuroEmissionSettled d)))
                                d
                                acc)))
                    0
                    (enumerate (+ 1 ls) hi)))
        )
    )
    (defun URCv_OuroEmissionRange:[object{OuroEmission|Schema}] (from-day:integer to-day:integer)
        (enforce (>= to-day from-day) "Range end must not precede its start")
        (enforce (<= (- to-day from-day) 365) "Emission range is capped at 366 days per call")
        (let
            (
                (last:integer (URC_OuroEmissionLastMinted))
            )
            (map (lambda (d:integer) (UR_OuroEmissionDay d))
                (filter (lambda (d:integer) (and (>= d 1) (<= d last)))
                    (enumerate from-day to-day)))
        )
    )
    (defun XI_RecordOuroEmission
        (day:integer block-height:integer supply-ceiling:decimal
         supply-before:decimal amount:decimal on-time:bool
         legs:[object{EmissionLeg|Schema}])
        (require-capability (DSP|STAGE-TWO-MINT))
        (insert OuroEmission (int-to-str 10 day)
            { "day"           : day
            , "block-height"  : block-height
            , "ceiling"       : supply-ceiling
            , "supply-before" : supply-before
            , "amount"        : amount
            , "on-time"       : on-time
            , "legs"          : legs })
        (write OuroEmission|Cursor "cursor"
            { "last-minted-day"  : day
            , "last-settled-day" : (URC_OuroEmissionLastSettled) })
    )
    (defun XI_MarkOuroEmissionLeg (day:integer leg:integer)
        (require-capability (DSP|STAGE-TWO-SETTLE day leg))
        (update OuroEmission (int-to-str 10 day)
            { "legs" :
                (map
                    (lambda (i:integer)
                        (let
                            (
                                (l:object{EmissionLeg|Schema} (UR_OuroEmissionLeg day i))
                            )
                            (if (= i leg) (+ { "executed" : true } l) l)
                        ))
                    (enumerate 1 EMISSION-LEG|COUNT)) })
        (write OuroEmission|Cursor "cursor"
            { "last-minted-day"  : (URC_OuroEmissionLastMinted)
            , "last-settled-day" :
                (let*
                    (
                        (ls:integer (URC_OuroEmissionLastSettled))
                        (hi:integer (URC_OuroEmissionLastMinted))
                    )
                    (if (> (+ 1 ls) hi)
                        ls
                        (fold
                            (lambda (acc:integer d:integer)
                                (if (!= acc (- d 1))
                                    acc
                                    (if (or (not (URC_OuroEmissionRecorded d))
                                            (URC_OuroEmissionSettled d))
                                        d
                                        acc)))
                            ls
                            (enumerate (+ 1 ls) hi)))) })
    )
    (defun URC_DailyOURO ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ouro:string (ref-DALOS::UR_OuroborosID))
            )
            (at 0 (UC_StageTwoEmission (ref-DPTF::UR_Supply ouro) (ref-DPTF::UR_Decimals ouro)))
        )
    )
    (defun A_OuroMinterStageOne:[decimal] ()
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (ouro:string (ref-DALOS::UR_OuroborosID))
                    (op:integer (ref-DPTF::UR_Decimals ouro))
                    (daily:decimal (URC_DailyOURO))
                    (split:[decimal] (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit daily op))
                    (s1-10p:decimal (at 0 split))
                    (s1-20p:decimal (at 1 split))
                    (s1-30p:decimal (at 2 split))
                    (s1-40p:decimal (at 3 split))
                    (treasury:string (ref-DALOS::GOV|DHV1|SC_NAME))
                    (validators:string CST1|SC_NAME)
                    (dispenser:string DSP1|SC_NAME)
                    (auryn:string (ref-DALOS::UR_AurynID))
                    (elite-auryn:string (ref-DALOS::UR_EliteAurynID))
                    (auryndex:string (at 0 (ref-DPTF::UR_RewardBearingToken auryn)))
                    (elite-auryndex:string (at 0 (ref-DPTF::UR_RewardBearingToken elite-auryn)))
                )
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser ouro daily false)
                (ref-TS01-C1::DPTF|C_BulkTransfer GASLESS-PATRON dispenser [treasury validators] ouro [s1-10p s1-20p])
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser auryndex ouro s1-30p)
                (let
                    (
                        (c-rbt-amount:decimal (ref-ATS::URC_RBT auryndex ouro s1-40p))
                    )
                    (ref-TS01-C2::ATS|C_Coil GASLESS-PATRON dispenser auryndex ouro s1-40p)
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser elite-auryndex auryn c-rbt-amount)
                    [daily s1-10p s1-20p s1-30p s1-40p]
                )
            )
        )
    )
    (defun A_OuroMinterStageTwo_Mint:[decimal] ()
        (with-capability (DSP|STAGE-TWO-MINT)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (ouro:string (ref-DALOS::UR_OuroborosID))
                    (dispenser:string S2-BUCKET|SC_NAME)
                    (bh:integer (at "block-height" (chain-data)))
                )
                (let
                    (
                        (today:integer (UC_EmissionDay bh))
                    )
                    (if (< today 1)
                        []
                        (let
                            (
                                (due:integer (+ 1 (URC_OuroEmissionLastMinted)))
                            )
                            (if (> due today)
                                []
                                (let
                                    (
                                        (supply-ceiling:decimal (UC_OuroCeiling bh))
                                        (supply-before:decimal (ref-DPTF::UR_Supply ouro))
                                        (ip:integer (ref-DPTF::UR_Decimals ouro))
                                    )
                                    (let
                                        (
                                            (daily:decimal
                                                (UC_DailyOuroEmission supply-ceiling supply-before ip))
                                        )
                                        (let
                                            (
                                                (emission:[decimal]
                                                    (+ [daily]
                                                       (ref-U|DALOS::UC_StageTwoEmissionSplit daily ip)))
                                            )
                                            (ref-TS01-C1::DPTF|C_Mint
                                                GASLESS-PATRON dispenser ouro daily false)
                                            (let
                                                (
                                                    (auryn:string (ref-DALOS::UR_AurynID))
                                                    (snakes-ouro:decimal (at 3 emission))
                                                    (subs-ouro:decimal (at 7 emission))
                                                )
                                                (let
                                                    (
                                                        (auryndex:string
                                                            (at 0 (ref-DPTF::UR_RewardBearingToken auryn)))
                                                    )
                                                    (let
                                                        (
                                                            (snakes-auryn:decimal
                                                                (ref-ATS::URC_RBT auryndex ouro snakes-ouro))
                                                            (subs-auryn:decimal
                                                                (ref-ATS::URC_RBT auryndex ouro subs-ouro))
                                                        )
                                                        (ref-TS01-C2::ATS|C_Coil GASLESS-PATRON
                                                            dispenser auryndex ouro snakes-ouro)
                                                        (ref-TS01-C2::ATS|C_Coil GASLESS-PATRON
                                                            dispenser auryndex ouro subs-ouro)
                                                        (XI_RecordOuroEmission
                                                            due bh supply-ceiling supply-before daily
                                                            (= due today)
                                                            (UDC_EmissionLegs
                                                                ouro auryn auryndex emission
                                                                snakes-auryn subs-auryn))
                                                        (emit-event (DSP|OURO-EMISSION
                                                            due bh supply-ceiling supply-before daily
                                                            (= due today)))
                                                        emission
                                                    )
                                                )
                                            )
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        )
    )
    (defun A_OuroMinterStageTwoStepZero:string ()
        (let
            (
                (bh:integer (at "block-height" (chain-data)))
            )
            (let
                (
                    (today:integer (UC_EmissionDay bh))
                )
                (if (< today 1)
                    (format
                        "OuroMinterStageTwo no-op -- the daily emission has not started:\
                        \ block {} of {}, {} block(s) to genesis. Nothing is minted or\
                        \ distributed before then."
                        [bh OURO|EMISSION-GENESIS-BLOCK (- OURO|EMISSION-GENESIS-BLOCK bh)])
                    (let
                        (
                            (minted:[decimal] (A_OuroMinterStageTwo_Mint))
                        )
                        (let
                            (
                                (day:integer (URC_OuroEmissionLastMinted))
                            )
                            (let
                                (
                                    (owed:integer
                                        (length (URC_OuroEmissionOutstanding day)))
                                )
                                (if (= 0 (length minted))
                                    (format
                                        "OuroMinterStageTwo no-op -- day {} is already minted;\
                                        \ {} of {} leg(s) still owed."
                                        [day owed EMISSION-LEG|COUNT])
                                    (format
                                        "OuroMinterStageTwo day {} MINTED {} OURO --\
                                        \ {} leg(s) written, none settled yet."
                                        [day (at 0 minted) owed])
                                )
                            )
                        )
                    )
                )
            )
        )
    )
    (defun AA_OuroMinterStageTwoLeg:string (day:integer leg:integer fresh:bool)
        (if (or (< day 1)
                (or (> day (URC_OuroEmissionLastMinted))
                    (URC_OuroEmissionLegExecuted day leg)))
            (format
                "OuroMinterStageTwo leg no-op -- leg {} of day {} is already settled or not due"
                [leg day])
            (with-capability (DSP|STAGE-TWO-SETTLE day leg)
                (let
                    (
                        (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                        (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (dispenser:string S2-BUCKET|SC_NAME)
                        (l:object{EmissionLeg|Schema} (UR_OuroEmissionLeg day leg))
                    )
                    (let
                        (
                            (kind:string (at "kind" l))
                            (rt:string (at "rt-id" l))
                            (amount:decimal (at "amount" l))
                            (target:string (at "target" l))
                        )
                        (cond
                            ((= kind "inject")
                                (if fresh
                                    (ref-TS02-C3::AQP-FVT|CC_InjectCurrent
                                        GASLESS-PATRON dispenser target rt amount)
                                    (ref-TS02-C3::AQP-FVT|CC_Inject
                                        GASLESS-PATRON dispenser target rt amount)))
                            ((= kind "transfer")
                                (ref-TS01-C1::DPTF|C_BulkTransfer
                                    GASLESS-PATRON dispenser [target] rt [amount]))
                            ((= kind "fuel")
                                (ref-TS01-C2::ATS|C_Fuel
                                    GASLESS-PATRON dispenser target rt amount))
                            (format "Unknown emission leg kind {}" [kind]))
                        (XI_MarkOuroEmissionLeg day leg)
                        (format
                            "OuroMinterStageTwo day {} leg {} ({}) settled -- {} {} to {}{}"
                            [day leg kind amount rt target
                             (if (URC_OuroEmissionSettled day)
                                 " (day now FULLY distributed)"
                                 (format " ({} leg(s) still owed)"
                                     [(length (URC_OuroEmissionOutstanding day))]))])
                    )
                )
            )
        )
    )
    (defun AA_OuroMinterStageTwoFullFlow:string ()
        (let
            (
                (m:[decimal] (A_OuroMinterStageTwo_Mint))
            )
            (if (and (= 0 (length m)) (= 0 (URC_OuroEmissionFirstUnsettled)))
                (if (< (UC_EmissionDay (at "block-height" (chain-data))) 1)
                    (format
                        "OuroMinterStageTwo no-op -- the daily emission has not started:\
                        \ block {} of {}, {} block(s) to genesis. Nothing is minted or\
                        \ distributed before then."
                        [(at "block-height" (chain-data))
                         OURO|EMISSION-GENESIS-BLOCK
                         (- OURO|EMISSION-GENESIS-BLOCK (at "block-height" (chain-data)))])
                    (format
                        "OuroMinterStageTwo no-op -- day {} is already minted;\
                        \ {} of {} leg(s) still owed."
                        [(URC_OuroEmissionLastMinted)
                         (length (URC_OuroEmissionOutstanding (URC_OuroEmissionLastMinted)))
                         EMISSION-LEG|COUNT]))
                (let
                    (
                        (day:integer (URC_OuroEmissionFirstUnsettled))
                    )
                    (map
                        (lambda (leg:integer) (AA_OuroMinterStageTwoLeg day leg false))
                        [ EMISSION-LEG|CUSTODIANS
                          EMISSION-LEG|SNAKES
                          EMISSION-LEG|COMPANYSHARES
                          EMISSION-LEG|FARM
                          EMISSION-LEG|SUBSIDIARY
                          EMISSION-LEG|TREASURY
                          EMISSION-LEG|AUTOSTAKE ])
                    (format
                        "OuroMinterStageTwo day {} complete -- {} OURO minted, {} leg(s) \
                        \ outstanding"
                        [day (at "amount" (UR_OuroEmissionDay day))
                         (length (URC_OuroEmissionOutstanding day))])
                )
            )
        )
    )
    (defconst STOICISM|DRAIN-SOURCE:string
        "k:1b440c72007c81f3b2659067d61f95035c53a60dc2ae7a5ea8979d6b6d9fa009")
    (defcap DSP|STOICISM-FLOW ()
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defcap DSP|STOICISM-MINTER (stoicism-amounts:[decimal] stoicism-targets:[string])
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (let
            (
                (l1:integer (length stoicism-amounts))
                (l2:integer (length stoicism-targets))
            )
            (enforce (= l1 l2) "Length of stoicism-amounts and stoicism-targets must be the same")
        )
        (compose-capability (P|DRG))
    )
    (defun A_StoicismMinter (stoicism-amounts:[decimal] stoicism-targets:[string])
        (with-capability (DSP|STOICISM-MINTER stoicism-amounts stoicism-targets)
            (let
                (
                    (stoicism-id:string "STOICISM-hCNmIIxczuBs")
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (dispenser:string DSP1|SC_NAME)
                    (total-stoicism-amount:decimal (fold (+) 0.0 stoicism-amounts))
                    (l1:integer (length stoicism-amounts))
                    (l2:integer (length stoicism-targets))
                    (iz-empty:bool (and (= l1 0) (= l2 0)))
                )
                (if iz-empty
                    "No stoicism to mint or distribute"
                    [
                      (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser stoicism-id total-stoicism-amount false)
                      (ref-TS01-C1::DPTF|C_BulkTransfer GASLESS-PATRON dispenser stoicism-targets stoicism-id stoicism-amounts)
                    ]
                )
            )
        )
    )
    (defun A_StoicismRewardFlowStepOne:decimal ()
        (with-capability (DSP|STOICISM-FLOW)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-coin:module{stoa-ns.stoic-fungible-v1} coin)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (dispenser:string DSP1|SC_NAME)
                )
                (let
                    (
                        (receiver:string (ref-DALOS::UR_AccountStoa dispenser))
                        (amount:decimal (ref-coin::UR_Balance STOICISM|DRAIN-SOURCE))
                    )
                    (if (<= amount 0.0)
                        0.0
                        (let
                            (
                                (drained (ref-coin::C_Transmit
                                    STOICISM|DRAIN-SOURCE receiver amount))
                            )
                            (ref-TS01-C2::LQD|C_WrapStoa GASLESS-PATRON dispenser amount)
                            amount
                        )
                    )
                )
            )
        )
    )
    (defun AA_StoicismFullRewardFlow:string (fvt-id:string)
        (with-capability (DSP|STOICISM-FLOW)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                    (dispenser:string DSP1|SC_NAME)
                    (amount:decimal (A_StoicismRewardFlowStepOne))
                )
                (if (<= amount 0.0)
                    0.0
                    (ref-TS02-C3::AQP-FVT|CC_InjectFinalize GASLESS-PATRON dispenser
                        fvt-id (ref-DALOS::UR_WrappedStoaID) amount))
                (ref-TS02-C3::AQP-EVCT|CC_FullEvictRewards GASLESS-PATRON
                    (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id)
                (if (<= amount 0.0)
                    "StoicismRewardFlow no-op -- the drain source is empty; nothing wrapped or injected, rewards still evicted"
                    (format "StoicismRewardFlow complete -- drained, wrapped, injected and evicted {} WStoa" [amount]))
            )
        )
    )
    (defcap DSP|STAGE-ONE-MINTER ()
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (compose-capability (P|DRG))
    )
    (defun UC_KosonicAutostakeSplit:[decimal] (input:decimal ip:integer)
        (let
            (
                (one:decimal 0.0625)
                (ps:decimal (floor (* one input) ip))
                (cc:decimal (* ps 2.0))
                (pp:decimal (floor (* ps 2.5) ip))
                (tt:decimal (* ps 3.0))
                (sv:decimal (floor (* ps 3.5) ip))
                (aa:decimal (- input (fold (+) 0.0 [ps cc pp tt sv])))
            )
            [ps cc pp tt sv aa]
        )
    )
    (defun URC_DailyKOSON (iz-game-live:bool)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                (PrimordialKosonID:string       (ref-AOZ::UR_PrimalTrueFungible 1))
                (op0:integer                    (ref-DPTF::UR_Decimals PrimordialKosonID))
                (EsothericKosonID:string        (ref-AOZ::UR_PrimalTrueFungible 2))
                (current-EK-supply:decimal      (ref-DPTF::UR_Supply EsothericKosonID))
                (op1:integer                    (ref-DPTF::UR_Decimals EsothericKosonID))
                (AncientKosonID:string          (ref-AOZ::UR_PrimalTrueFungible 3))
                (current-AK-supply:decimal      (ref-DPTF::UR_Supply AncientKosonID))
                (op2:integer                    (ref-DPTF::UR_Decimals AncientKosonID))
                (esoteric-mts:decimal 16180339.887498948482045868343656)
                (esoteric-speed:decimal 7000.0)
                (ancient-mts:decimal 31415926.535897932384626433832795)
                (ancient-speed:decimal 8000.0)
                (esoteric:decimal (floor (/ (- esoteric-mts current-EK-supply) esoteric-speed) op1))
                (ancient:decimal (floor (/ (- ancient-mts current-AK-supply) ancient-speed) op2))
                (primordial:decimal
                    (if iz-game-live
                        (floor (/ (+ esoteric ancient) 5.0) op0)
                        (floor (/ esoteric 5.0) op0)
                    )
                )
            )
            (if iz-game-live
                [primordial esoteric ancient]
                [primordial esoteric]
            )
        )
    )
    (defun A_KosonMinterStageOne ()
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                    (PrimordialKosonID:string      (ref-AOZ::UR_PrimalTrueFungible 1))
                    (EsothericKosonID:string       (ref-AOZ::UR_PrimalTrueFungible 2))
                    (op0:integer (ref-DPTF::UR_Decimals PrimordialKosonID))
                    (op1:integer (ref-DPTF::UR_Decimals EsothericKosonID))
                    (daily:[decimal] (URC_DailyKOSON false))
                    (ps:[decimal] (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit (at 0 daily) op0))
                    (ps10:decimal (at 0 ps))
                    (ps20:decimal (at 1 ps))
                    (ps40:decimal (at 3 ps))
                    (standard-treasury:string (ref-DALOS::GOV|DHV1|SC_NAME))
                    (smart-treasury:string (ref-DALOS::GOV|DHV2|SC_NAME))
                    (validators:string CST1|SC_NAME)
                    (dispenser:string DSP1|SC_NAME)
                )
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser PrimordialKosonID (at 0 daily) false)
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser EsothericKosonID (at 1 daily) false)
                (ref-TS01-C1::DPTF|C_BulkTransfer GASLESS-PATRON dispenser [standard-treasury validators] PrimordialKosonID [ps10 ps40])
                (ref-TS01-C1::DPTF|C_Transfer GASLESS-PATRON dispenser smart-treasury PrimordialKosonID ps20 true)
                (let
                    (
                        (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                        (PlebeicStrengthID:string       (ref-AOZ::UR_AutostakePair 1))
                        (ComatiCommandID:string         (ref-AOZ::UR_AutostakePair 2))
                        (PileatiPowerID:string          (ref-AOZ::UR_AutostakePair 3))
                        (TarabostesTenacityID:string    (ref-AOZ::UR_AutostakePair 4))
                        (StrategonVigorID:string        (ref-AOZ::UR_AutostakePair 5))
                        (AsAuthorityID:string           (ref-AOZ::UR_AutostakePair 6))
                        (daily-primordial-left:decimal (ref-DPTF::UR_AccountSupply PrimordialKosonID dispenser))
                        (primordial-split-for-ats:[decimal] (UC_KosonicAutostakeSplit daily-primordial-left op0))
                        (daily-esoteric:decimal (ref-DPTF::UR_AccountSupply EsothericKosonID dispenser))
                        (esoteric-split-for-ats:[decimal] (UC_KosonicAutostakeSplit daily-esoteric op1))
                    )
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PlebeicStrengthID     PrimordialKosonID (at 0 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser ComatiCommandID       PrimordialKosonID (at 1 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PileatiPowerID        PrimordialKosonID (at 2 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser TarabostesTenacityID  PrimordialKosonID (at 3 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser StrategonVigorID      PrimordialKosonID (at 4 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser AsAuthorityID         PrimordialKosonID (at 5 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PlebeicStrengthID     EsothericKosonID (at 0 esoteric-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser ComatiCommandID       EsothericKosonID (at 1 esoteric-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PileatiPowerID        EsothericKosonID (at 2 esoteric-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser TarabostesTenacityID  EsothericKosonID (at 3 esoteric-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser StrategonVigorID      EsothericKosonID (at 4 esoteric-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser AsAuthorityID         EsothericKosonID (at 5 esoteric-split-for-ats))
                )
            )
        )
    )
    (defun A_KosonMinterStageOne_1of3 ()
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                    (PrimordialKosonID:string      (ref-AOZ::UR_PrimalTrueFungible 1))
                    (EsothericKosonID:string       (ref-AOZ::UR_PrimalTrueFungible 2))
                    (op0:integer (ref-DPTF::UR_Decimals PrimordialKosonID))
                    (daily:[decimal] (URC_DailyKOSON false))
                    (ps:[decimal] (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit (at 0 daily) op0))
                    (ps10:decimal (at 0 ps))
                    (ps20:decimal (at 1 ps))
                    (ps40:decimal (at 3 ps))
                    (standard-treasury:string (ref-DALOS::GOV|DHV1|SC_NAME))
                    (smart-treasury:string (ref-DALOS::GOV|DHV2|SC_NAME))
                    (validators:string CST1|SC_NAME)
                    (dispenser:string DSP1|SC_NAME)
                )
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser PrimordialKosonID (at 0 daily) false)
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser EsothericKosonID (at 1 daily) false)
                (ref-TS01-C1::DPTF|C_BulkTransfer GASLESS-PATRON dispenser [standard-treasury validators] PrimordialKosonID [ps10 ps40])
                (ref-TS01-C1::DPTF|C_Transfer GASLESS-PATRON dispenser smart-treasury PrimordialKosonID ps20 true)
            )
        )
    )
    (defun A_KosonMinterStageOne_2of3 ()
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                    (PrimordialKosonID:string       (ref-AOZ::UR_PrimalTrueFungible 1))
                    (PlebeicStrengthID:string       (ref-AOZ::UR_AutostakePair 1))
                    (ComatiCommandID:string         (ref-AOZ::UR_AutostakePair 2))
                    (PileatiPowerID:string          (ref-AOZ::UR_AutostakePair 3))
                    (TarabostesTenacityID:string    (ref-AOZ::UR_AutostakePair 4))
                    (StrategonVigorID:string        (ref-AOZ::UR_AutostakePair 5))
                    (AsAuthorityID:string           (ref-AOZ::UR_AutostakePair 6))
                    (op0:integer (ref-DPTF::UR_Decimals PrimordialKosonID))
                    (dispenser:string DSP1|SC_NAME)
                    (daily-primordial-left:decimal (ref-DPTF::UR_AccountSupply PrimordialKosonID dispenser))
                    (primordial-split-for-ats:[decimal] (UC_KosonicAutostakeSplit daily-primordial-left op0))
                )
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PlebeicStrengthID     PrimordialKosonID (at 0 primordial-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser ComatiCommandID       PrimordialKosonID (at 1 primordial-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PileatiPowerID        PrimordialKosonID (at 2 primordial-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser TarabostesTenacityID  PrimordialKosonID (at 3 primordial-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser StrategonVigorID      PrimordialKosonID (at 4 primordial-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser AsAuthorityID         PrimordialKosonID (at 5 primordial-split-for-ats))
            )
        )
    )
    (defun A_KosonMinterStageOne_3of3 ()
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                    (EsothericKosonID:string        (ref-AOZ::UR_PrimalTrueFungible 2))
                    (PlebeicStrengthID:string       (ref-AOZ::UR_AutostakePair 1))
                    (ComatiCommandID:string         (ref-AOZ::UR_AutostakePair 2))
                    (PileatiPowerID:string          (ref-AOZ::UR_AutostakePair 3))
                    (TarabostesTenacityID:string    (ref-AOZ::UR_AutostakePair 4))
                    (StrategonVigorID:string        (ref-AOZ::UR_AutostakePair 5))
                    (AsAuthorityID:string           (ref-AOZ::UR_AutostakePair 6))
                    (op1:integer (ref-DPTF::UR_Decimals EsothericKosonID))
                    (dispenser:string DSP1|SC_NAME)
                    (daily-esoteric:decimal (ref-DPTF::UR_AccountSupply EsothericKosonID dispenser))
                    (esoteric-split-for-ats:[decimal] (UC_KosonicAutostakeSplit daily-esoteric op1))
                )
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PlebeicStrengthID     EsothericKosonID (at 0 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser ComatiCommandID       EsothericKosonID (at 1 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PileatiPowerID        EsothericKosonID (at 2 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser TarabostesTenacityID  EsothericKosonID (at 3 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser StrategonVigorID      EsothericKosonID (at 4 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser AsAuthorityID         EsothericKosonID (at 5 esoteric-split-for-ats))
            )
        )
    )
    (defconst CUSTODIANS-DRAIN|GENESIS-BLOCK:integer 800000
        "First block CustodiansDrain is allowed to fire. Matches the OURO emission's own \
        \ genesis today by owner choice, not by shared dependency -- see the note above.")
    (defconst CUSTODIANS-DRAIN|DAILY-AMOUNT:decimal 1000.0
        "OURO moved per firing while CST1 still holds at least this much.")
    (defcap DSP|CUSTODIANS-DRAIN (amount:decimal remaining:decimal)
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defun AA_CustodiansDrainStep:string (fvt-id:string fresh:bool)
        (let
            (
                (bh:integer (at "block-height" (chain-data)))
            )
            (if (< bh CUSTODIANS-DRAIN|GENESIS-BLOCK)
                (format
                    "CustodiansDrain no-op -- not yet started: block {} of {}, {} block(s) to\
                    \ genesis. CST1 keeps its balance untouched until then."
                    [bh CUSTODIANS-DRAIN|GENESIS-BLOCK (- CUSTODIANS-DRAIN|GENESIS-BLOCK bh)])
                (let
                    (
                        (ref-DALOS:module{OuronetDalosV4} DALOS)
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    )
                    (let
                        (
                            (ouro:string (ref-DALOS::UR_OuroborosID))
                        )
                        (let
                            (
                                (balance:decimal (ref-DPTF::UR_AccountSupply ouro CST1|SC_NAME))
                            )
                            (if (<= balance 0.0)
                                "CustodiansDrain no-op -- CST1 is fully drained; nothing left to inject"
                                (let
                                    (
                                        (amount:decimal
                                            (if (< balance CUSTODIANS-DRAIN|DAILY-AMOUNT)
                                                balance
                                                CUSTODIANS-DRAIN|DAILY-AMOUNT))
                                    )
                                    (with-capability (DSP|CUSTODIANS-DRAIN amount (- balance amount))
                                        (let
                                            (
                                                (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                                            )
                                            (if fresh
                                                (ref-TS02-C3::AQP-FVT|CC_InjectCurrent
                                                    GASLESS-PATRON CST1|SC_NAME fvt-id ouro amount)
                                                (ref-TS02-C3::AQP-FVT|CC_Inject
                                                    GASLESS-PATRON CST1|SC_NAME fvt-id ouro amount))
                                            (format
                                                "CustodiansDrain injected {} OURO into {} --\
                                                \ {} OURO remaining in CST1"
                                                [amount fvt-id (- balance amount)])
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        )
    )
    (defconst IGNIS-DIST|GENESIS-BLOCK:integer 800000
        "First block IgnisDistributor is allowed to fire. Its OWN constant -- shares a start \
        \ block with the OURO emission's genesis today by owner choice, not by shared \
        \ dependency, same reasoning as CUSTODIANS-DRAIN|GENESIS-BLOCK.")
    (defconst IGNIS-DIST-LEG|CUSTODIANS:integer 1)
    (defconst IGNIS-DIST-LEG|SNAKES:integer 2)
    (defconst IGNIS-DIST-LEG|COMPANYSHARES:integer 3)
    (defconst IGNIS-DIST-LEG|FARM:integer 4)
    (defconst IGNIS-DIST-LEG|SUBSIDIARY:integer 5)
    (defconst IGNIS-DIST-LEG|AUTOSTAKE:integer 6)
    (defconst IGNIS-DIST-LEG|COUNT:integer 6)
    (defschema IgnisDistributionLeg|Schema
        kind:string
        rt-id:string
        amount:decimal
        target:string
        executed:bool)
    (defschema IgnisDistribution|Schema
        day:integer
        block-height:integer
        balance-before:decimal
        amount:decimal
        legs:[object{IgnisDistributionLeg|Schema}])
    (defschema IgnisDistribution|CursorSchema
        last-recorded-day:integer
        last-settled-day:integer)
    (defschema IgnisDistribution|ConfigSchema
        min-threshold:decimal
        max-daily:decimal)
    (deftable IgnisDistribution:{IgnisDistribution|Schema})
    (deftable IgnisDistribution|Cursor:{IgnisDistribution|CursorSchema})
    (deftable IgnisDistribution|Config:{IgnisDistribution|ConfigSchema})
    (defcap DSP|IGNIS-DISTRIBUTOR-CONFIG ()
        @event
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS))
            (let
                (
                    (ref-U|G:module{OuronetGuardsV2} U|G)
                )
                (enforce-guard
                    (ref-U|G::UEV_GuardOfAny
                        [ (ref-DALOS::GOV|MD_DALOS|GUARD) (ref-DALOS::GOV|SC_DALOS|GUARD) GOV|MD_DSP GOV|SC_DSP ]))
            )
        ))
    (defcap DSP|IGNIS-DISTRIBUTOR-RECORD ()
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defcap DSP|IGNIS-DISTRIBUTOR-SETTLE (day:integer leg:integer)
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defun UC_IgnisDistributionDay:integer (block-height:integer)
        (if (< block-height IGNIS-DIST|GENESIS-BLOCK)
            0
            (+ 1 (/ (- block-height IGNIS-DIST|GENESIS-BLOCK) OURO|EMISSION-BLOCKS-PER-DAY))
        )
    )
    (defun UCv_IgnisDistributionLegIndex:integer (leg:integer)
        (enforce (and (>= leg 1) (<= leg IGNIS-DIST-LEG|COUNT))
            (format "Ignis distribution leg must be 1..{}, got {}" [IGNIS-DIST-LEG|COUNT leg]))
        (- leg 1)
    )
    (defun UC_IgnisDistributionSplit:[decimal] (input:decimal ip:integer)
        (let*
            (
                (u:decimal (floor (/ input 800.0) ip))
                (custodians:decimal (* u 560.0))
                (snakes:decimal (* u 21.0))
                (companyshares:decimal (* u 21.0))
                (farm:decimal (* u 66.0))
                (autostake:decimal (floor (* u 66.0) 0))
                (subsidiary:decimal
                    (- input (fold (+) 0.0 [custodians snakes companyshares farm autostake])))
            )
            [custodians snakes companyshares farm subsidiary autostake]
        )
    )
    (defun UDC_IgnisDistributionLegs:[object{IgnisDistributionLeg|Schema}]
        (ignis-id:string auryndex:string split:[decimal])
        [
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 0 split)
          , "target" : DH|FVT-CUSTODIANS-VAULT, "executed" : false }
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 1 split)
          , "target" : DH|FVT-SNAKES-TREASURY, "executed" : false }
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 2 split)
          , "target" : DH|FVT-COMPANYSHARES-TREASURY, "executed" : false }
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 3 split)
          , "target" : DH|FVT-OURO-LP-FARM, "executed" : false }
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 4 split)
          , "target" : DH|FVT-SUBSIDIARY-TREASURY, "executed" : false }
          { "kind" : "compress-fuel", "rt-id" : ignis-id, "amount" : (at 5 split)
          , "target" : auryndex, "executed" : false }
        ]
    )
    (defun UR_IgnisDistributionDay:object{IgnisDistribution|Schema} (day:integer)
        (read IgnisDistribution (int-to-str 10 day))
    )
    (defun UR_IgnisDistributionLegs:[object{IgnisDistributionLeg|Schema}] (day:integer)
        (at "legs" (UR_IgnisDistributionDay day))
    )
    (defun UR_IgnisDistributionLeg:object{IgnisDistributionLeg|Schema} (day:integer leg:integer)
        (at (UCv_IgnisDistributionLegIndex leg) (UR_IgnisDistributionLegs day))
    )
    (defun URC_IgnisDistributionLegExecuted:bool (day:integer leg:integer)
        (at "executed" (UR_IgnisDistributionLeg day leg))
    )
    (defun URC_IgnisDistributionOutstanding:[object{IgnisDistributionLeg|Schema}] (day:integer)
        (filter
            (lambda (l:object{IgnisDistributionLeg|Schema}) (not (at "executed" l)))
            (UR_IgnisDistributionLegs day))
    )
    (defun URC_IgnisDistributionSettled:bool (day:integer)
        (= 0 (length (URC_IgnisDistributionOutstanding day)))
    )
    (defun UR_IgnisDistributionMinThreshold:decimal ()
        (at "min-threshold" (read IgnisDistribution|Config "config"))
    )
    (defun UR_IgnisDistributionMaxDaily:decimal ()
        (at "max-daily" (read IgnisDistribution|Config "config"))
    )
    (defun URC_IgnisDistributionLastRecorded:integer ()
        (with-default-read IgnisDistribution|Cursor "cursor"
            { "last-recorded-day" : 0 }
            { "last-recorded-day" := d }
            d
        )
    )
    (defun URC_IgnisDistributionLastSettled:integer ()
        (with-default-read IgnisDistribution|Cursor "cursor"
            { "last-settled-day" : 0 }
            { "last-settled-day" := d }
            d
        )
    )
    (defun URC_IgnisDistributionRecorded:bool (day:integer)
        (with-default-read IgnisDistribution (int-to-str 10 day)
            { "day" : 0 } { "day" := d } (!= d 0))
    )
    (defun URC_IgnisDistributionFirstUnsettled:integer ()
        (let*
            (
                (ls:integer (URC_IgnisDistributionLastSettled))
                (hi:integer (URC_IgnisDistributionLastRecorded))
            )
            (if (> (+ 1 ls) hi)
                0
                (fold
                    (lambda (acc:integer d:integer)
                        (if (!= acc 0)
                            acc
                            (if (and (URC_IgnisDistributionRecorded d) (not (URC_IgnisDistributionSettled d)))
                                d
                                acc)))
                    0
                    (enumerate (+ 1 ls) hi)))
        )
    )
    (defun XI_RecordIgnisDistribution
        (day:integer block-height:integer balance-before:decimal
         amount:decimal legs:[object{IgnisDistributionLeg|Schema}])
        (require-capability (DSP|IGNIS-DISTRIBUTOR-RECORD))
        (insert IgnisDistribution (int-to-str 10 day)
            { "day" : day
            , "block-height" : block-height
            , "balance-before" : balance-before
            , "amount" : amount
            , "legs" : legs })
        (write IgnisDistribution|Cursor "cursor"
            { "last-recorded-day" : day
            , "last-settled-day" : (URC_IgnisDistributionLastSettled) })
    )
    (defun XI_MarkIgnisDistributionLeg (day:integer leg:integer)
        (require-capability (DSP|IGNIS-DISTRIBUTOR-SETTLE day leg))
        (update IgnisDistribution (int-to-str 10 day)
            { "legs" :
                (map
                    (lambda (i:integer)
                        (let
                            (
                                (l:object{IgnisDistributionLeg|Schema} (UR_IgnisDistributionLeg day i))
                            )
                            (if (= i leg) (+ { "executed" : true } l) l)
                        ))
                    (enumerate 1 IGNIS-DIST-LEG|COUNT)) })
        (write IgnisDistribution|Cursor "cursor"
            { "last-recorded-day" : (URC_IgnisDistributionLastRecorded)
            , "last-settled-day" :
                (let*
                    (
                        (ls:integer (URC_IgnisDistributionLastSettled))
                        (hi:integer (URC_IgnisDistributionLastRecorded))
                    )
                    (if (> (+ 1 ls) hi)
                        ls
                        (fold
                            (lambda (acc:integer d:integer)
                                (if (!= acc (- d 1))
                                    acc
                                    (if (or (not (URC_IgnisDistributionRecorded d))
                                            (URC_IgnisDistributionSettled d))
                                        d
                                        acc)))
                            ls
                            (enumerate (+ 1 ls) hi)))) })
    )
    (defun A_SetIgnisDistributionLimits:string (min-threshold:decimal max-daily:decimal)
        (enforce (>= min-threshold 0.0) "min-threshold cannot be negative")
        (enforce (>= max-daily 0.0) "max-daily cannot be negative")
        (with-capability (DSP|IGNIS-DISTRIBUTOR-CONFIG)
            (write IgnisDistribution|Config "config"
                { "min-threshold" : min-threshold, "max-daily" : max-daily })
            (format "IgnisDistributor limits set -- floor {} IGNIS, ceiling {} IGNIS per day"
                [min-threshold max-daily])
        )
    )
    (defun A_IgnisDistributorRecord:[decimal] ()
        (with-capability (DSP|IGNIS-DISTRIBUTOR-RECORD)
            (let
                (
                    (bh:integer (at "block-height" (chain-data)))
                )
                (if (< bh IGNIS-DIST|GENESIS-BLOCK)
                    []
                    (let
                        (
                            (today:integer (UC_IgnisDistributionDay bh))
                        )
                        (if (<= today (URC_IgnisDistributionLastRecorded))
                            []
                            (let
                                (
                                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                                )
                                (let
                                    (
                                        (ignis-id:string (ref-DALOS::UR_IgnisID))
                                        (dalos-sc:string (ref-DALOS::GOV|DALOS|SC_NAME))
                                        (auryn:string (ref-DALOS::UR_AurynID))
                                    )
                                    (let
                                        (
                                            (balance:decimal (ref-DPTF::UR_AccountSupply ignis-id dalos-sc))
                                            (ip:integer (ref-DPTF::UR_Decimals ignis-id))
                                            (auryndex:string (at 0 (ref-DPTF::UR_RewardBearingToken auryn)))
                                        )
                                        (if (< balance (UR_IgnisDistributionMinThreshold))
                                            []
                                            (let
                                                (
                                                    (daily-cap:decimal (UR_IgnisDistributionMaxDaily))
                                                )
                                                (let
                                                    (
                                                        (distributable:decimal
                                                            (if (> balance daily-cap) daily-cap balance))
                                                    )
                                                    (let
                                                        (
                                                            (split:[decimal]
                                                                (UC_IgnisDistributionSplit distributable ip))
                                                        )
                                                        (XI_RecordIgnisDistribution today bh balance distributable
                                                            (UDC_IgnisDistributionLegs ignis-id auryndex split))
                                                        [distributable]
                                                    )
                                                )
                                            )
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        )
    )
    (defun A_IgnisDistributorStepZero:string ()
        (let
            (
                (bh:integer (at "block-height" (chain-data)))
            )
            (if (< bh IGNIS-DIST|GENESIS-BLOCK)
                (format
                    "IgnisDistributor no-op -- not yet started: block {} of {}, {} block(s)\
                    \ to genesis."
                    [bh IGNIS-DIST|GENESIS-BLOCK (- IGNIS-DIST|GENESIS-BLOCK bh)])
                (let
                    (
                        (today:integer (UC_IgnisDistributionDay bh))
                    )
                    (if (<= today (URC_IgnisDistributionLastRecorded))
                        (format
                            "IgnisDistributor no-op -- today's distribution is already\
                            \ recorded; {} of {} leg(s) still owed."
                            [(length (URC_IgnisDistributionOutstanding today)) IGNIS-DIST-LEG|COUNT])
                        (let
                            (
                                (ref-DALOS:module{OuronetDalosV4} DALOS)
                                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                            )
                            (let
                                (
                                    (floor-amount:decimal (UR_IgnisDistributionMinThreshold))
                                    (balance:decimal
                                        (ref-DPTF::UR_AccountSupply
                                            (ref-DALOS::UR_IgnisID) (ref-DALOS::GOV|DALOS|SC_NAME)))
                                )
                                (if (< balance floor-amount)
                                    (format
                                        "IgnisDistributor no-op -- {} IGNIS is below the {}\
                                        \ IGNIS floor; nothing distributed."
                                        [balance floor-amount])
                                    (let
                                        (
                                            (recorded:[decimal] (A_IgnisDistributorRecord))
                                        )
                                        (format
                                            "IgnisDistributor recorded {} IGNIS for day {} --\
                                            \ {} leg(s) written, none settled yet."
                                            [(at 0 recorded) (URC_IgnisDistributionLastRecorded)
                                             IGNIS-DIST-LEG|COUNT])
                                    )
                                )
                            )
                        )
                    )
                )
            )
        )
    )
    (defun AA_IgnisDistributorLeg:string (day:integer leg:integer fresh:bool)
        (if (or (< day 1)
                (or (> day (URC_IgnisDistributionLastRecorded))
                    (URC_IgnisDistributionLegExecuted day leg)))
            (format
                "IgnisDistributor leg no-op -- leg {} of day {} is already settled or not due"
                [leg day])
            (with-capability (DSP|IGNIS-DISTRIBUTOR-SETTLE day leg)
                (let
                    (
                        (ref-DALOS:module{OuronetDalosV4} DALOS)
                        (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                        (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (ref-ORBR:module{OuroborosV4} OUROBOROS)
                        (dalos-sc:string (ref-DALOS::GOV|DALOS|SC_NAME))
                        (l:object{IgnisDistributionLeg|Schema} (UR_IgnisDistributionLeg day leg))
                    )
                    (let
                        (
                            (kind:string (at "kind" l))
                            (rt:string (at "rt-id" l))
                            (amount:decimal (at "amount" l))
                            (target:string (at "target" l))
                        )
                        (cond
                            ((= kind "inject")
                                (if fresh
                                    (ref-TS02-C3::AQP-FVT|CC_InjectCurrent
                                        GASLESS-PATRON dalos-sc target rt amount)
                                    (ref-TS02-C3::AQP-FVT|CC_Inject
                                        GASLESS-PATRON dalos-sc target rt amount)))
                            ((= kind "compress-fuel")
                                (let
                                    (
                                        (ouro-amount:decimal (at 0 (ref-ORBR::URCv_Compress amount)))
                                    )
                                    (ref-TS01-C1::DPTF|C_Transfer
                                        GASLESS-PATRON dalos-sc DSP1|SC_NAME rt amount true)
                                    (ref-TS01-C2::ORBR|C_Compress DSP1|SC_NAME amount)
                                    (ref-TS01-C2::ATS|C_Fuel
                                        GASLESS-PATRON DSP1|SC_NAME target
                                        (ref-DALOS::UR_OuroborosID) ouro-amount)
                                ))
                            (format "Unknown Ignis distribution leg kind {}" [kind]))
                        (XI_MarkIgnisDistributionLeg day leg)
                        (format
                            "IgnisDistributor day {} leg {} ({}) settled -- {} {} to {}{}"
                            [day leg kind amount rt target
                             (if (URC_IgnisDistributionSettled day)
                                 " (day now FULLY distributed)"
                                 (format " ({} leg(s) still owed)"
                                     [(length (URC_IgnisDistributionOutstanding day))]))])
                    )
                )
            )
        )
    )
    (defun AA_IgnisDistributorFullFlow:string ()
        (let
            (
                (r:[decimal] (A_IgnisDistributorRecord))
            )
            (if (and (= 0 (length r)) (= 0 (URC_IgnisDistributionFirstUnsettled)))
                (if (< (UC_IgnisDistributionDay (at "block-height" (chain-data))) 1)
                    (format
                        "IgnisDistributor no-op -- not yet started: block {} of {}, {}\
                        \ block(s) to genesis."
                        [(at "block-height" (chain-data)) IGNIS-DIST|GENESIS-BLOCK
                         (- IGNIS-DIST|GENESIS-BLOCK (at "block-height" (chain-data)))])
                    (if (<= (UC_IgnisDistributionDay (at "block-height" (chain-data)))
                            (URC_IgnisDistributionLastRecorded))
                        (format
                            "IgnisDistributor no-op -- today's distribution is already\
                            \ recorded; {} of {} leg(s) still owed."
                            [(length
                                (URC_IgnisDistributionOutstanding (URC_IgnisDistributionLastRecorded)))
                             IGNIS-DIST-LEG|COUNT])
                        (let
                            (
                                (ref-DALOS:module{OuronetDalosV4} DALOS)
                                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                            )
                            (format
                                "IgnisDistributor no-op -- {} IGNIS is below the {} IGNIS\
                                \ floor; nothing distributed."
                                [(ref-DPTF::UR_AccountSupply
                                     (ref-DALOS::UR_IgnisID) (ref-DALOS::GOV|DALOS|SC_NAME))
                                 (UR_IgnisDistributionMinThreshold)])
                        )
                    )
                )
                (let
                    (
                        (day:integer (URC_IgnisDistributionFirstUnsettled))
                    )
                    (map
                        (lambda (leg:integer) (AA_IgnisDistributorLeg day leg false))
                        [ IGNIS-DIST-LEG|CUSTODIANS
                          IGNIS-DIST-LEG|SNAKES
                          IGNIS-DIST-LEG|COMPANYSHARES
                          IGNIS-DIST-LEG|FARM
                          IGNIS-DIST-LEG|SUBSIDIARY
                          IGNIS-DIST-LEG|AUTOSTAKE ])
                    (format
                        "IgnisDistributor day {} complete -- {} IGNIS distributed, {} leg(s)\
                        \ outstanding"
                        [day (at "amount" (UR_IgnisDistributionDay day))
                         (length (URC_IgnisDistributionOutstanding day))])
                )
            )
        )
    )
    (defconst VESTA-FORGE|CONFIG-KEY:string "vesta"
        "Single-row key for VestaForge|Config.")
    (defconst VESTA-FORGE|CONDUIT:string DSP2|SC_NAME
        "The account every forge door passes value through: receive the input, burn it, mint \
        \ the VESTA, hand it on. Flat at the end of every call -- a conduit, not a vault. \
        \ \
        \ IT IS A DISPENSER ACCOUNT, AND NO NEW ACCOUNT EXISTS FOR THE FORGE. DSP2|SC_NAME is \
        \ the Dispenser's own SMART twin -- the Sigma-prefixed sibling of DSP1, declared in this \
        \ module long before the forge and already deployed. The Dispenser mints and burns for \
        \ the forge, exactly as intended; what follows is only WHICH of its two accounts can. \
        \ \
        \ AND IT IS NOT A PERMISSIONS PROBLEM, which is the natural first reading. Roles are \
        \ grantable to DSP1 and PureV52/12 does grant it the Primal mint role. Measured by \
        \ repointing this constant at DSP1 WITH every role granted: the forge still dies at \
        \ `DALOS.pact:1481 Keyset failure (keys-all): [PK_DSP...]`, inside \
        \ UEV_StandardAccOwn. Permission to mint and proof of ownership are separate gates -- \
        \ DPTF|C>MINT runs CAP_EnforceAccountOwnership on the CREDITED account unconditionally, \
        \ before it ever consults UEV_AccountMintState, and DPTF|C>DEBIT does the same on the \
        \ debited one. \
        \ \
        \ SO THE SPLIT IS BY TRUST BOUNDARY, NOT BY CONVENIENCE: \
        \   DSP1 (standard, KEYSET)      minter of Primal + the vault injector. \
        \                                OPERATOR-driven, so the operator signs -- correct, \
        \                                and the same shape A_OuroMinterStageOne already uses. \
        \   DSP2 (smart, CAP GUARD)      the forge conduit. USER-driven, so it must be \
        \                                MODULE-authorised; a user cannot hold the operator key. \
        \ \
        \ NOT DSP1|SC_NAME, AND THIS IS THE ONE STRUCTURAL CONSTRAINT THE FORGE HAS. DSP1 is \
        \ a STANDARD account guarded by the dispenser KEYSET (DALOS::UEV_StandardAccOwn ends \
        \ on a bare enforce-guard), which is right for the minter and the injector -- they \
        \ are cronoton-driven and the operator holds that key. A forge door is driven by a \
        \ USER, who does not, so routing through DSP1 would make every door need the \
        \ operator's co-signature and no user could forge anything at all. Found by \
        \ modules/VESTA-FORGE.repl, which died on exactly that keyset the first time it \
        \ reached C_MintVesta. \
        \ DSP2 is the SMART twin, and DALOS::UEV_SmartAccOwn accepts its GOVERNOR guard as \
        \ one of three ways to own it -- so a capability guard over DSP|VESTA-FORGE-GOV lets \
        \ this module authorise the account itself, with no signature from anybody. Same \
        \ device as S2-BUCKET|SC_NAME one submodule up, and it needs the same post-deploy \
        \ DALOS|C_RotateGovernor to arm it. \
        \ \
        \ AND DSP1 CANNOT BE MADE TO WORK BY ROTATING ITS GOVERNOR. UEV_StandardAccOwn \
        \ enforces `(= account-guard governor)` and then `enforce-guard account-guard`, so for \
        \ a STANDARD account the governor IS the account guard: module-authorising DSP1 would \
        \ mean replacing the keyset on the account that mints the daily OURO and KOSON \
        \ emission and holds its balances. The only other route is the operator co-signing \
        \ every user's forge, which is not a user-facing door.")
    (defconst VESTA-FORGE|SECONDS-PER-YEAR:integer 31536000
        "365 days. NOT a free choice: VST|C>SLEEP caps a sleep at 788,400,000 seconds via \
        \ U|VST::UEV_MilestoneWithTime, and 788400000 / 31536000 is exactly 25 -- the same 25 \
        \ that caps CT_SLEEP_LADDER in AQP-DOM. The two ceilings agree BY ARITHMETIC rather \
        \ than by coincidence, so year 25 is reachable and year 26 is refused twice over.")
    (defschema VestaForge|ConfigSchema
        primal-id:string
        raw-id:string
        condensed-id:string
        native-id:string)
    (defschema VestaForge|LedgerSchema
        raw-burned:decimal
        condensed-burned:decimal
        plain-minted:decimal
        sleeping-minted:decimal
        frozen-minted:decimal
        blessed-minted:decimal)
    (deftable VestaForge|Config:{VestaForge|ConfigSchema})
    (deftable VestaForge|Ledger:{VestaForge|LedgerSchema})
    (defcap DSP|VESTA-FORGE-CONFIG ()
        @event
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS))
            (let
                (
                    (ref-U|G:module{OuronetGuardsV2} U|G)
                )
                (enforce-guard
                    (ref-U|G::UEV_GuardOfAny
                        [ (ref-DALOS::GOV|MD_DALOS|GUARD) (ref-DALOS::GOV|SC_DALOS|GUARD) GOV|MD_DSP GOV|SC_DSP ]))
            )
        ))
    (defcap DSP|VESTA-FORGE-GOV ()
        true
    )
    (defcap DSP|C>MINT-VESTA
        (executor:string input-id:string input-amount:decimal
         output-id:string output-amount:decimal)
        @event
        (compose-capability (SECURE))
        (compose-capability (DSP|VESTA-FORGE-GOV))
        (UEV_VestaForgeConfigured)
    )
    (defcap DSP|C>MINT-SLEEPING-VESTA
        (executor:string input-id:string input-amount:decimal
         output-id:string output-amount:decimal years:integer)
        @event
        (compose-capability (SECURE))
        (compose-capability (DSP|VESTA-FORGE-GOV))
        (UEV_VestaForgeConfigured)
        (UEV_VestaSleepYears executor years)
    )
    (defcap DSP|C>MINT-FROZEN-VESTA
        (executor:string input-id:string input-amount:decimal
         output-id:string output-amount:decimal)
        @event
        (compose-capability (SECURE))
        (compose-capability (DSP|VESTA-FORGE-GOV))
        (UEV_VestaForgeConfigured)
        (UEV_VestaFrozenTier executor)
    )
    (defcap DSP|C>MINT-BLESSED-VESTA
        (executor:string input-id:string input-amount:decimal
         output-id:string output-amount:decimal)
        @event
        (compose-capability (SECURE))
        (compose-capability (DSP|VESTA-FORGE-GOV))
        (UEV_VestaForgeConfigured)
    )
    (defun UC_VestaForgeOutput:decimal (amount:decimal multiplier:decimal precision:integer)
        (floor (* amount multiplier) precision)
    )
    (defun UDC_VestaForgeLedger:object{VestaForge|LedgerSchema}
        (
            raw-burned:decimal
            condensed-burned:decimal
            plain-minted:decimal
            sleeping-minted:decimal
            frozen-minted:decimal
            blessed-minted:decimal
        )
        {"raw-burned"       : raw-burned
        ,"condensed-burned" : condensed-burned
        ,"plain-minted"     : plain-minted
        ,"sleeping-minted"  : sleeping-minted
        ,"frozen-minted"    : frozen-minted
        ,"blessed-minted"   : blessed-minted}
    )
    (defun UR_VestaForgeConfig:object{VestaForge|ConfigSchema} ()
        (read VestaForge|Config VESTA-FORGE|CONFIG-KEY)
    )
    (defun UR_VestaPrimalId:string ()
        (at "primal-id" (read VestaForge|Config VESTA-FORGE|CONFIG-KEY))
    )
    (defun UR_VestaRawId:string ()
        (at "raw-id" (read VestaForge|Config VESTA-FORGE|CONFIG-KEY))
    )
    (defun UR_VestaCondensedId:string ()
        (at "condensed-id" (read VestaForge|Config VESTA-FORGE|CONFIG-KEY))
    )
    (defun UR_VestaNativeId:string ()
        (at "native-id" (read VestaForge|Config VESTA-FORGE|CONFIG-KEY))
    )
    (defun UR_VestaForgeLedger:object{VestaForge|LedgerSchema} ()
        (with-default-read VestaForge|Ledger VESTA-FORGE|CONFIG-KEY
            {"raw-burned"       : 0.0
            ,"condensed-burned" : 0.0
            ,"plain-minted"     : 0.0
            ,"sleeping-minted"  : 0.0
            ,"frozen-minted"    : 0.0
            ,"blessed-minted"   : 0.0}
            {"raw-burned"       := raw-burned
            ,"condensed-burned" := condensed-burned
            ,"plain-minted"     := plain-minted
            ,"sleeping-minted"  := sleeping-minted
            ,"frozen-minted"    := frozen-minted
            ,"blessed-minted"   := blessed-minted}
            (UDC_VestaForgeLedger raw-burned condensed-burned plain-minted
                sleeping-minted frozen-minted blessed-minted)
        )
    )
    (defun UR_VestaRawBurned:decimal ()
        (at "raw-burned" (UR_VestaForgeLedger))
    )
    (defun UR_VestaCondensedBurned:decimal ()
        (at "condensed-burned" (UR_VestaForgeLedger))
    )
    (defun UR_VestaPlainMinted:decimal ()
        (at "plain-minted" (UR_VestaForgeLedger))
    )
    (defun UR_VestaSleepingMinted:decimal ()
        (at "sleeping-minted" (UR_VestaForgeLedger))
    )
    (defun UR_VestaFrozenMinted:decimal ()
        (at "frozen-minted" (UR_VestaForgeLedger))
    )
    (defun UR_VestaBlessedMinted:decimal ()
        (at "blessed-minted" (UR_VestaForgeLedger))
    )
    (defun URC_VestaMaxSleepYears:integer (account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
            )
            (ref-DOM::UC_MaxSleepYears
                (ref-DALOS::UR_Elite-Tier-Major account)
                (ref-DALOS::UR_Elite-Tier-Minor account))
        )
    )
    (defun URCv_VestaSleepingOutput:decimal (account:string amount:decimal years:integer)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
            )
            (UC_VestaForgeOutput amount
                (ref-DOM::UCv_SleepingMultiplier years)
                (ref-DPTF::UR_Decimals (UR_VestaNativeId)))
        )
    )
    (defun URCv_VestaFrozenOutput:decimal (account:string amount:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
            )
            (UC_VestaForgeOutput amount
                (ref-DOM::UCv_FrozenMultiplier
                    (ref-DALOS::UR_Elite-Tier-Major account)
                    (ref-DALOS::UR_Elite-Tier-Minor account))
                (ref-DPTF::UR_Decimals (UR_VestaNativeId)))
        )
    )
    (defun URC_VestaForgeIds:[string] ()
        (with-default-read VestaForge|Config VESTA-FORGE|CONFIG-KEY
            { "primal-id" : "", "raw-id" : "", "condensed-id" : "", "native-id" : "" }
            { "primal-id" := p, "raw-id" := r, "condensed-id" := c, "native-id" := n }
            [p r c n])
    )
    (defun URC_VestaNativePrecision:integer ()
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (native:string (at 3 (URC_VestaForgeIds)))
            )
            (if (= native "") 0 (ref-DPTF::UR_Decimals native))
        )
    )
    (defun URC_VestaSleepingOutputSafe:decimal (amount:decimal years:integer)
        (let
            (
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
            )
            (if (or (< years 1) (> years 25))
                0.0
                (UC_VestaForgeOutput amount
                    (ref-DOM::UCv_SleepingMultiplier years) (URC_VestaNativePrecision)))
        )
    )
    (defun URC_VestaFrozenOutputSafe:decimal (account:string amount:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
                (major:integer (ref-DALOS::UR_Elite-Tier-Major account))
            )
            (if (< major 3)
                0.0
                (UC_VestaForgeOutput amount
                    (ref-DOM::UCv_FrozenMultiplier major
                        (ref-DALOS::UR_Elite-Tier-Minor account))
                    (URC_VestaNativePrecision)))
        )
    )
    (defun URC_VestaForgeInputBurned:decimal ()
        (let
            (
                (row:object{VestaForge|LedgerSchema} (UR_VestaForgeLedger))
            )
            (+ (at "raw-burned" row) (at "condensed-burned" row))
        )
    )
    (defun URC_VestaForgeNativeMinted:decimal ()
        (let
            (
                (row:object{VestaForge|LedgerSchema} (UR_VestaForgeLedger))
            )
            (+ (at "plain-minted" row)
                (+ (at "sleeping-minted" row)
                    (+ (at "frozen-minted" row) (at "blessed-minted" row))))
        )
    )
    (defun URC_VestaForgeUplift:decimal ()
        (let
            (
                (input:decimal (URC_VestaForgeInputBurned))
            )
            (if (<= input 0.0)
                1.0
                (floor (/ (URC_VestaForgeNativeMinted) input) 6))
        )
    )
    (defun UEV_VestaFrozenTier (account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (major:integer (ref-DALOS::UR_Elite-Tier-Major account))
            )
            (enforce (>= major 3)
                (format
                    "Frozen VESTA requires Elite tier 3 or above; this account is tier {}"
                    [major]))
        )
    )
    (defun UEV_VestaForgeConfigured ()
        (enforce
            (with-default-read VestaForge|Config VESTA-FORGE|CONFIG-KEY
                { "native-id" : "" }
                { "native-id" := n }
                (!= n ""))
            "The VESTA forge is not configured -- A_SetVestaTokens must run first")
    )
    (defun UEV_VestaSleepYears (account:string years:integer)
        (let
            (
                (cap-years:integer (URC_VestaMaxSleepYears account))
            )
            (enforce (and (>= years 1) (<= years cap-years))
                (format
                    "Sleeping VESTA takes 1..{} whole years at this account's Elite tier, not {}"
                    [cap-years years]))
        )
    )
    (defun WI_VestaForgeLedger:string
        (raw-burned:decimal condensed-burned:decimal plain-minted:decimal
         sleeping-minted:decimal frozen-minted:decimal blessed-minted:decimal)
        (require-capability (SECURE))
        (let
            (
                (row:object{VestaForge|LedgerSchema} (UR_VestaForgeLedger))
            )
            (write VestaForge|Ledger VESTA-FORGE|CONFIG-KEY
                (UDC_VestaForgeLedger
                    (+ (at "raw-burned" row) raw-burned)
                    (+ (at "condensed-burned" row) condensed-burned)
                    (+ (at "plain-minted" row) plain-minted)
                    (+ (at "sleeping-minted" row) sleeping-minted)
                    (+ (at "frozen-minted" row) frozen-minted)
                    (+ (at "blessed-minted" row) blessed-minted)))
        )
    )
    (defun A_SetVestaTokens:string
        (primal-id:string raw-id:string condensed-id:string native-id:string)
        (with-capability (DSP|VESTA-FORGE-CONFIG)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ids:[string] [primal-id raw-id condensed-id native-id])
                )
                (map (lambda (i:string) (ref-DPTF::UEV_id i)) ids)
                (enforce (= 4 (length (distinct ids)))
                    "The four VESTA token ids must be distinct")
                (enforce
                    (= 1 (length (distinct
                            (map (lambda (i:string) (ref-DPTF::UR_Decimals i)) ids))))
                    "All four VESTA tokens must carry the same number of decimals")
                (write VestaForge|Config VESTA-FORGE|CONFIG-KEY
                    { "primal-id"    : primal-id
                    , "raw-id"       : raw-id
                    , "condensed-id" : condensed-id
                    , "native-id"    : native-id })
                (format
                    "VESTA forge configured -- primal {}, raw {}, condensed {}, native {}"
                    [primal-id raw-id condensed-id native-id])
            )
        )
    )
    (defun C_MintVesta:string (patron:string executor:string amount:decimal)
        (let*
            (
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                (ids:[string] (URC_VestaForgeIds))
                (raw:string (at 1 ids))
                (native:string (at 3 ids))
                (out:decimal (UC_VestaForgeOutput amount 1.0 (URC_VestaNativePrecision)))
            )
            (with-capability (DSP|C>MINT-VESTA executor raw amount native out)
                (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT raw amount true)
                (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT raw amount)
                (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native out false)
                (ref-TS01-C1::DPTF|C_Transfer patron VESTA-FORGE|CONDUIT executor native out true)
                (WI_VestaForgeLedger amount 0.0 out 0.0 0.0 0.0)
                (format "Forged {} RAW VESTA into {} VESTA" [amount out])
            )
        )
    )
    (defun C_MintSleepingVesta:string
        (patron:string executor:string amount:decimal years:integer)
        (let*
            (
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                (ids:[string] (URC_VestaForgeIds))
                (raw:string (at 1 ids))
                (native:string (at 3 ids))
                (out:decimal (URC_VestaSleepingOutputSafe amount years))
            )
            (with-capability (DSP|C>MINT-SLEEPING-VESTA executor raw amount native out years)
                (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT raw amount true)
                (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT raw amount)
                (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native out false)
                (ref-TS01-C2::VST|C_Sleep patron VESTA-FORGE|CONDUIT executor native out
                    (* years VESTA-FORGE|SECONDS-PER-YEAR))
                (WI_VestaForgeLedger amount 0.0 0.0 out 0.0 0.0)
                (format "Forged {} RAW VESTA into {} VESTA, asleep for {} year(s)"
                    [amount out years])
            )
        )
    )
    (defun C_MintFrozenVesta:string (patron:string executor:string amount:decimal)
        (let*
            (
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                (ids:[string] (URC_VestaForgeIds))
                (raw:string (at 1 ids))
                (native:string (at 3 ids))
                (out:decimal (URC_VestaFrozenOutputSafe executor amount))
            )
            (with-capability (DSP|C>MINT-FROZEN-VESTA executor raw amount native out)
                (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT raw amount true)
                (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT raw amount)
                (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native out false)
                (ref-TS01-C2::VST|C_Freeze patron VESTA-FORGE|CONDUIT executor native out)
                (WI_VestaForgeLedger amount 0.0 0.0 0.0 out 0.0)
                (format "Forged {} RAW VESTA into {} FROZEN VESTA" [amount out])
            )
        )
    )
    (defun C_MintBlessedVesta:string (patron:string executor:string amount:decimal)
        (let*
            (
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                (ids:[string] (URC_VestaForgeIds))
                (condensed:string (at 2 ids))
                (native:string (at 3 ids))
                (out:decimal (UC_VestaForgeOutput amount 1.0 (URC_VestaNativePrecision)))
            )
            (with-capability (DSP|C>MINT-BLESSED-VESTA executor condensed amount native out)
                (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT
                    condensed amount true)
                (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT condensed amount)
                (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native out false)
                (ref-TS01-C2::VST|C_Bless patron VESTA-FORGE|CONDUIT executor native out)
                (WI_VestaForgeLedger 0.0 amount 0.0 0.0 0.0 out)
                (format "Forged {} CONDENSED VESTA into {} BLESSED VESTA" [amount out])
            )
        )
    )
    (defconst VESTA-MINT|GENESIS-BLOCK:integer 800000
        "First block VestaMinter is allowed to fire at all. Its OWN constant, independent of \
        \ OURO|EMISSION-GENESIS-BLOCK / IGNIS-DIST|GENESIS-BLOCK / CUSTODIANS-DRAIN|GENESIS- \
        \ BLOCK even though all four share the same value today -- same discipline as every \
        \ other submodule's own genesis constant in this module.")
    (defconst VESTA-MINT|UNITY-GENESIS-BLOCK:integer 1000000
        "UnityVault's OWN, LATER genesis. Below it, UnityVault's leg is not generated: the \
        \ day's row carries four legs, not five, and the daily mint is 94 PVESTA, not 100.")
    (defconst VESTA-MINT|UNITY-VAULT:string "UnityVault-g7T0BfIwYqWN")
    (defconst VESTA-MINT|VESTAMAKER-VAULT:string "VestaMakerVault-u-w5Z6mfnao2")
    (defconst VESTA-MINT|STOICISM-VAULT:string "StoicismVault-VbI5pmK2CWEf")
    (defconst VESTA-MINT|SILVER-STOA-LP-FARM:string "SilverStoaLpFarm-TauC554dYjI9")
    (defconst VESTA-MINT-LEG|VESTAMAKER:integer 1)
    (defconst VESTA-MINT-LEG|STOICISM:integer 2)
    (defconst VESTA-MINT-LEG|OUROLPFARM:integer 3)
    (defconst VESTA-MINT-LEG|SILVERSTOALPFARM:integer 4)
    (defconst VESTA-MINT-LEG|UNITY:integer 5)
    (defschema VestaEmissionLeg|Schema
        kind:string
        rt-id:string
        amount:decimal
        target:string
        executed:bool)
    (defschema VestaEmission|Schema
        day:integer
        block-height:integer
        amount:decimal
        legs:[object{VestaEmissionLeg|Schema}])
    (defschema VestaEmission|CursorSchema
        last-recorded-day:integer
        last-settled-day:integer)
    (deftable VestaEmission:{VestaEmission|Schema})
    (deftable VestaEmission|Cursor:{VestaEmission|CursorSchema})
    (defcap DSP|VESTA-MINTER-RECORD ()
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defcap DSP|VESTA-MINTER-SETTLE (day:integer leg:integer)
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defun UC_VestaEmissionDay:integer (block-height:integer)
        (if (< block-height VESTA-MINT|GENESIS-BLOCK)
            0
            (+ 1 (/ (- block-height VESTA-MINT|GENESIS-BLOCK) OURO|EMISSION-BLOCKS-PER-DAY))
        )
    )
    (defun UDC_VestaEmissionLegs:[object{VestaEmissionLeg|Schema}]
        (primal-id:string unity-active:bool)
        (let
            (
                (four:[object{VestaEmissionLeg|Schema}]
                    [
                      { "kind" : "inject", "rt-id" : primal-id, "amount" : 13.0
                      , "target" : VESTA-MINT|VESTAMAKER-VAULT, "executed" : false }
                      { "kind" : "inject", "rt-id" : primal-id, "amount" : 20.0
                      , "target" : VESTA-MINT|STOICISM-VAULT, "executed" : false }
                      { "kind" : "inject", "rt-id" : primal-id, "amount" : 27.0
                      , "target" : DH|FVT-OURO-LP-FARM, "executed" : false }
                      { "kind" : "inject", "rt-id" : primal-id, "amount" : 34.0
                      , "target" : VESTA-MINT|SILVER-STOA-LP-FARM, "executed" : false }
                    ]
                )
            )
            (if unity-active
                (+ four
                    [ { "kind" : "inject", "rt-id" : primal-id, "amount" : 6.0
                      , "target" : VESTA-MINT|UNITY-VAULT, "executed" : false } ])
                four
            )
        )
    )
    (defun UR_VestaEmissionDay:object{VestaEmission|Schema} (day:integer)
        (read VestaEmission (int-to-str 10 day))
    )
    (defun UR_VestaEmissionLegs:[object{VestaEmissionLeg|Schema}] (day:integer)
        (at "legs" (UR_VestaEmissionDay day))
    )
    (defun UR_VestaEmissionLeg:object{VestaEmissionLeg|Schema} (day:integer leg:integer)
        (at (- leg 1) (UR_VestaEmissionLegs day))
    )
    (defun URC_VestaEmissionLegExists:bool (day:integer leg:integer)
        (<= leg (length (UR_VestaEmissionLegs day)))
    )
    (defun URC_VestaEmissionLegExecuted:bool (day:integer leg:integer)
        (and (URC_VestaEmissionLegExists day leg) (at "executed" (UR_VestaEmissionLeg day leg)))
    )
    (defun URC_VestaEmissionOutstanding:[object{VestaEmissionLeg|Schema}] (day:integer)
        (filter
            (lambda (l:object{VestaEmissionLeg|Schema}) (not (at "executed" l)))
            (UR_VestaEmissionLegs day))
    )
    (defun URC_VestaEmissionSettled:bool (day:integer)
        (= 0 (length (URC_VestaEmissionOutstanding day)))
    )
    (defun URC_VestaEmissionLastRecorded:integer ()
        (with-default-read VestaEmission|Cursor "cursor"
            { "last-recorded-day" : 0 }
            { "last-recorded-day" := d }
            d
        )
    )
    (defun URC_VestaEmissionLastSettled:integer ()
        (with-default-read VestaEmission|Cursor "cursor"
            { "last-settled-day" : 0 }
            { "last-settled-day" := d }
            d
        )
    )
    (defun URC_VestaEmissionRecorded:bool (day:integer)
        (with-default-read VestaEmission (int-to-str 10 day)
            { "day" : 0 } { "day" := d } (!= d 0))
    )
    (defun URC_VestaEmissionFirstUnsettled:integer ()
        (let*
            (
                (ls:integer (URC_VestaEmissionLastSettled))
                (hi:integer (URC_VestaEmissionLastRecorded))
            )
            (if (> (+ 1 ls) hi)
                0
                (fold
                    (lambda (acc:integer d:integer)
                        (if (!= acc 0)
                            acc
                            (if (and (URC_VestaEmissionRecorded d) (not (URC_VestaEmissionSettled d)))
                                d
                                acc)))
                    0
                    (enumerate (+ 1 ls) hi)))
        )
    )
    (defun XI_RecordVestaEmission
        (day:integer block-height:integer amount:decimal legs:[object{VestaEmissionLeg|Schema}])
        (require-capability (DSP|VESTA-MINTER-RECORD))
        (insert VestaEmission (int-to-str 10 day)
            { "day" : day
            , "block-height" : block-height
            , "amount" : amount
            , "legs" : legs })
        (write VestaEmission|Cursor "cursor"
            { "last-recorded-day" : day
            , "last-settled-day" : (URC_VestaEmissionLastSettled) })
    )
    (defun XI_MarkVestaEmissionLeg (day:integer leg:integer)
        (require-capability (DSP|VESTA-MINTER-SETTLE day leg))
        (let
            (
                (n:integer (length (UR_VestaEmissionLegs day)))
            )
            (update VestaEmission (int-to-str 10 day)
                { "legs" :
                    (map
                        (lambda (i:integer)
                            (let
                                (
                                    (l:object{VestaEmissionLeg|Schema} (UR_VestaEmissionLeg day i))
                                )
                                (if (= i leg) (+ { "executed" : true } l) l)
                            ))
                        (enumerate 1 n)) })
        )
        (write VestaEmission|Cursor "cursor"
            { "last-recorded-day" : (URC_VestaEmissionLastRecorded)
            , "last-settled-day" :
                (let*
                    (
                        (ls:integer (URC_VestaEmissionLastSettled))
                        (hi:integer (URC_VestaEmissionLastRecorded))
                    )
                    (if (> (+ 1 ls) hi)
                        ls
                        (fold
                            (lambda (acc:integer d:integer)
                                (if (!= acc (- d 1))
                                    acc
                                    (if (or (not (URC_VestaEmissionRecorded d))
                                            (URC_VestaEmissionSettled d))
                                        d
                                        acc)))
                            ls
                            (enumerate (+ 1 ls) hi)))) })
    )
    (defun A_VestaMinterRecord:[decimal] ()
        (with-capability (DSP|VESTA-MINTER-RECORD)
            (let
                (
                    (bh:integer (at "block-height" (chain-data)))
                )
                (if (< bh VESTA-MINT|GENESIS-BLOCK)
                    []
                    (let
                        (
                            (today:integer (UC_VestaEmissionDay bh))
                        )
                        (if (<= today (URC_VestaEmissionLastRecorded))
                            []
                            (let
                                (
                                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                                    (primal-id:string (UR_VestaPrimalId))
                                    (dsp1:string DSP1|SC_NAME)
                                    (unity-active:bool (>= bh VESTA-MINT|UNITY-GENESIS-BLOCK))
                                )
                                (let
                                    (
                                        (legs:[object{VestaEmissionLeg|Schema}]
                                            (UDC_VestaEmissionLegs primal-id unity-active))
                                    )
                                    (let
                                        (
                                            (amount:decimal
                                                (fold (+) 0.0
                                                    (map
                                                        (lambda (l:object{VestaEmissionLeg|Schema}) (at "amount" l))
                                                        legs)))
                                        )
                                        (ref-TS01-C1::DPTF|C_Mint
                                            GASLESS-PATRON dsp1 primal-id amount false)
                                        (XI_RecordVestaEmission today bh amount legs)
                                        [amount]
                                    )
                                )
                            )
                        )
                    )
                )
            )
        )
    )
    (defun A_VestaMinterStepZero:string ()
        (let
            (
                (bh:integer (at "block-height" (chain-data)))
            )
            (if (< bh VESTA-MINT|GENESIS-BLOCK)
                (format
                    "VestaMinter no-op -- not yet started: block {} of {}, {} block(s) to\
                    \ genesis."
                    [bh VESTA-MINT|GENESIS-BLOCK (- VESTA-MINT|GENESIS-BLOCK bh)])
                (let
                    (
                        (today:integer (UC_VestaEmissionDay bh))
                    )
                    (if (<= today (URC_VestaEmissionLastRecorded))
                        (format
                            "VestaMinter no-op -- today's emission is already recorded; {}\
                            \ leg(s) still owed."
                            [(length (URC_VestaEmissionOutstanding today))])
                        (let
                            (
                                (recorded:[decimal] (A_VestaMinterRecord))
                                (day:integer (URC_VestaEmissionLastRecorded))
                            )
                            (format
                                "VestaMinter minted {} PVESTA for day {} -- {} leg(s) written,\
                                \ none settled yet."
                                [(at 0 recorded) day (length (URC_VestaEmissionOutstanding day))])
                        )
                    )
                )
            )
        )
    )
    (defun AA_VestaMinterLeg:string (day:integer leg:integer fresh:bool)
        (if (or (< day 1)
                (or (> day (URC_VestaEmissionLastRecorded))
                    (or (not (URC_VestaEmissionLegExists day leg))
                        (URC_VestaEmissionLegExecuted day leg))))
            (format
                "VestaMinter leg no-op -- leg {} of day {} is already settled, not due, or\
                \ does not exist yet"
                [leg day])
            (with-capability (DSP|VESTA-MINTER-SETTLE day leg)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (l:object{VestaEmissionLeg|Schema} (UR_VestaEmissionLeg day leg))
                    )
                    (let
                        (
                            (rt:string (at "rt-id" l))
                            (amount:decimal (at "amount" l))
                            (target:string (at "target" l))
                        )
                        (if fresh
                            (ref-TS02-C3::AQP-FVT|CC_InjectCurrent
                                GASLESS-PATRON DSP1|SC_NAME target rt amount)
                            (ref-TS02-C3::AQP-FVT|CC_Inject
                                GASLESS-PATRON DSP1|SC_NAME target rt amount))
                        (XI_MarkVestaEmissionLeg day leg)
                        (format
                            "VestaMinter day {} leg {} settled -- {} {} to {}{}"
                            [day leg amount rt target
                             (if (URC_VestaEmissionSettled day)
                                 " (day now FULLY distributed)"
                                 (format " ({} leg(s) still owed)"
                                     [(length (URC_VestaEmissionOutstanding day))]))])
                    )
                )
            )
        )
    )
    (defun AA_VestaMinterFullFlow:string ()
        (let
            (
                (r:[decimal] (A_VestaMinterRecord))
            )
            (if (and (= 0 (length r)) (= 0 (URC_VestaEmissionFirstUnsettled)))
                (if (< (at "block-height" (chain-data)) VESTA-MINT|GENESIS-BLOCK)
                    (format
                        "VestaMinter no-op -- not yet started: block {} of {}, {} block(s)\
                        \ to genesis."
                        [(at "block-height" (chain-data)) VESTA-MINT|GENESIS-BLOCK
                         (- VESTA-MINT|GENESIS-BLOCK (at "block-height" (chain-data)))])
                    (format
                        "VestaMinter no-op -- today's emission is already recorded; {} leg(s)\
                        \ still owed."
                        [(length
                            (URC_VestaEmissionOutstanding (URC_VestaEmissionLastRecorded)))])
                )
                (let
                    (
                        (day:integer (URC_VestaEmissionFirstUnsettled))
                        (n:integer (length (UR_VestaEmissionLegs (URC_VestaEmissionLastRecorded))))
                    )
                    (map
                        (lambda (leg:integer) (AA_VestaMinterLeg day leg false))
                        (enumerate 1 n))
                    (format
                        "VestaMinter day {} complete -- {} PVESTA minted, {} leg(s) outstanding"
                        [day (at "amount" (UR_VestaEmissionDay day))
                         (length (URC_VestaEmissionOutstanding day))])
                )
            )
        )
    )
)


;; --- tables for 03_DSP+.pact (11 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table OuroEmission)
;; (create-table OuroEmission|Cursor)
;; (create-table IgnisDistribution)
;; (create-table IgnisDistribution|Cursor)
;; (create-table IgnisDistribution|Config)
;; (create-table VestaForge|Config)
;; (create-table VestaForge|Ledger)
;; (create-table VestaEmission)
;; (create-table VestaEmission|Cursor)

