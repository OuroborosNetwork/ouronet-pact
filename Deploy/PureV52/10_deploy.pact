;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 10 of 10
;; This is STEP 10 of 10 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-9 must have run first, including the init steps between deploys.
;; 4 source file(s), 111,848 gas measured in the REPL gas model, 276,581 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   2_CITIZEN/Stage_Z/03_DSP+.pact
;;   2_CITIZEN/7_Launchpad/5_StoicIco/05_STOAICO.pact
;;   2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact
;;   2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact
;;
;; TOTAL: 1 interface(s), 4 module(s), 12 table(s)
;; What it DEPLOYS, in load order:
;;   -- 2_CITIZEN/Stage_Z/03_DSP+.pact
;;      interface  DispenserV8
;;      module     DSP
;;      table      P|T
;;      table      P|MT
;;      table      OuroEmission
;;      table      OuroEmission|Cursor
;;      table      IgnisDistribution
;;      table      IgnisDistribution|Cursor
;;      table      IgnisDistribution|Config
;;      table      VestaForge|Config
;;   -- 2_CITIZEN/7_Launchpad/5_StoicIco/05_STOAICO.pact
;;      module     STOAICO
;;      table      P|T
;;      table      P|MT
;;      table      STOAICO|T|User
;;      table      STOAICO|T|General
;;   -- 2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact
;;      module     O-UI-FOURTEEN
;;   -- 2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact
;;      module     O-UI-FIFTEEN
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 2_CITIZEN/Stage_Z/03_DSP+.pact ==============================
;; net: v3   ·   dev: v4   ;; bumped 2026-11-27 -- OuroMinterStageTwo chained cronoton (see
;; OuronetInformational/memories/2026-11-27-ouro-minter-stage-two-cronoton.md). The cronoton now
;; drives Stage Two distribution directly against TS02-C3.AQP-FVT / TS01-C2.ATS, so DSP's own
;; admin-gated inject wrappers (AA_OuroMinterStageTwo, AA_OuroMinterStageTwo_InjectLeg,
;; AA_OuroMinterStageTwo_InjectLegFinalize) are retired from the public surface -- deploy v4 then
;; set net: v4.
;;
;; REVISED same day, same v4 (not yet deployed, so edited in place rather than bumped again):
;; owner ruling -- the DSP side must do ONLY mint + compute the split; EVERY distribution leg
;; (treasury transfer, Auryndex fuel, the subsidiary coil, all five FVT injects) moves to the
;; cronoton. A_OuroMinterStageTwo_Flat -> A_OuroMinterStageTwo_Mint; it no longer transfers,
;; fuels or coils anything -- it mints the daily emission onto the dispenser and returns the
;; split, full stop. The whole daily emission sits on the dispenser, undistributed, the instant
;; this function returns; the cronoton takes it from there.
;;
;; BUMPED V5 -> V6, 2026-11-29: CustodiansDrain cronoton. `AA_CustodiansDrainStep` drains the
;; Stage-One CUSTODIANS stockpile (GOV|CST1|SC_NAME -- the standard account, NOT the Stage-Two
;; AQP-FVT delegation vault of a similar name) 1000 OURO/day into a named FVT vault, so the
;; move is visible on explorer instead of a bare pact-code executor. Same two-step shape as
;; OuroMinterStageTwo's injects (cronoton unstalls first, this settles with CC_Inject); unlike
;; that flow, there is no ledger table here -- CST1's own OURO balance IS the remaining state,
;; so there is nothing to record and nothing that can drift from it.
;;
;; BUMPED V6 -> V7, 2026-11-29: IgnisDistributor cronoton. All IGNIS protocol fees pile up,
;; uncollected, on GOV|DALOS|SC_NAME (the SMART Ouronet account that doubles as the gasless
;; patron). `A_IgnisDistributorStepZero`/`AA_IgnisDistributorLeg` daily-distribute it: 70% to
;; the CustodiansVault FVT, 30% split six ways following UC_StageTwoEmissionSplit's own ratios
;; (minus custodians and the Demiourgos Treasury transfer, Treasury's share folded evenly into
;; the other five) -- ledgered exactly like OuroMinterStageTwo, because the DALOS pile keeps
;; growing from ongoing fees while legs settle, so each leg's amount must be FIXED at step zero
;; rather than re-derived from a moving balance. Below a settable floor (seeded 10,000) nothing
;; moves; above a settable ceiling (seeded 100,000) only the ceiling moves, both held in a
;; table -- not constants -- so the owner can nudge them without a redeploy. The Autostake leg
;; compresses its IGNIS share to OURO first (TS01-C2.ORBR|C_Compress, NOT C_Sublimate --
;; Sublimate is OURO->IGNIS, the opposite direction) and fuels Auryndex directly with the OURO
;; output, the same call shape A_OuroMinterStageOne already uses for its own 30% Auryndex leg.
(interface DispenserV8




    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables  ⟨cannot exist in an interface⟩
    ;;{G4}  capabilities
    ;;{G5}  functions

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    ;;{P2}  schemas
    ;;{P3}  tables  ⟨cannot exist in an interface⟩
    ;;{P4}  capabilities
    ;;{P5}  functions

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;{3.2}  schemas
    ;;{3.3}  tables  ⟨cannot exist in an interface⟩

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;{C2}  Simple
    ;;{C3}  Composed
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;{5.2}  Compute [UC]
    ;;
    ;;  [UC]
    ;;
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
    ;;
    ;;  [UC]  -- the VESTA forge
    ;;
    (defun UC_VestaForgeOutput:decimal (amount:decimal multiplier:decimal precision:integer))
    ;;
    ;;  [UR/URC]  -- the emission ledger
    ;;
    ;;UR_OuroEmissionDay and URCv_OuroEmissionRange are MODULE-ONLY, not declared here: both
    ;;return object{OuroEmission|Schema}, and that schema is defined in the MODULE. An
    ;;interface loads before the module's schemas exist, so naming it here cannot resolve
    ;;(CLAUDE.md, "Interface object-return rule" -- the same reason AQP-ANK and AQP-SCORE keep
    ;;their row-returning readers out of their interfaces).
    (defun URC_OuroEmissionLastMinted:integer ())
    (defun URC_OuroEmissionDue:integer ())
    (defun URC_OuroEmissionLegExecuted:bool (day:integer leg:integer))
    (defun URC_OuroEmissionSettled:bool (day:integer))
    (defun URC_OuroEmissionLastSettled:integer ())
    (defun URC_OuroEmissionFirstUnsettled:integer ())
    ;;
    ;;  [UR/URC]  -- the Ignis distribution ledger. UR_IgnisDistributionDay/Leg are
    ;;  MODULE-ONLY for the same reason the emission ledger's row readers are above.
    ;;
    (defun UR_IgnisDistributionMinThreshold:decimal ())
    (defun UR_IgnisDistributionMaxDaily:decimal ())
    (defun URC_IgnisDistributionLastRecorded:integer ())
    (defun URC_IgnisDistributionLegExecuted:bool (day:integer leg:integer))
    (defun URC_IgnisDistributionSettled:bool (day:integer))
    (defun URC_IgnisDistributionLastSettled:integer ())
    (defun URC_IgnisDistributionFirstUnsettled:integer ())
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;  [URC]
    ;;
    (defun URC_DailyOURO ())
    (defun URC_DailyKOSON (iz-game-live:bool))
    ;;
    ;;  [UR/URC]  -- the VESTA forge. UR_VestaForgeConfig returns a MODULE schema and so
    ;;  cannot appear here (interface object-return rule); the four per-field readers can.
    ;;
    (defun UR_VestaPrimalId:string ())
    (defun UR_VestaRawId:string ())
    (defun UR_VestaCondensedId:string ())
    (defun UR_VestaNativeId:string ())
    (defun URC_VestaMaxSleepYears:integer (account:string))
    (defun URCv_VestaSleepingOutput:decimal (account:string amount:decimal years:integer))
    (defun URCv_VestaFrozenOutput:decimal (account:string amount:decimal))
    ;;{5.4}  Validate [UEV/CAP]
    (defun UEV_VestaForgeConfigured ())
    (defun UEV_VestaSleepYears (account:string years:integer))
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;  [A]
    ;;
    (defun A_OuroMinterStageOne:[decimal] ())
    (defun A_OuroMinterStageTwo_Mint:[decimal] ())
    (defun A_OuroMinterStageTwoStepZero:string ())
    (defun A_KosonMinterStageOne ())
    (defun A_KosonMinterStageOne_1of3 ())
    (defun A_KosonMinterStageOne_2of3 ())
    (defun A_KosonMinterStageOne_3of3 ())
    (defun AA_OuroMinterStageTwoLeg:string (day:integer leg:integer))
    (defun AA_OuroMinterStageTwoFullFlow:string ())
    (defun A_StoicismRewardFlowStepOne:decimal ())
    (defun AA_StoicismFullRewardFlow:string (fvt-id:string))
    (defun AA_CustodiansDrainStep:string (fvt-id:string))
    (defun A_IgnisDistributorRecord:[decimal] ())
    (defun A_IgnisDistributorStepZero:string ())
    (defun AA_IgnisDistributorLeg:string (day:integer leg:integer))
    (defun AA_IgnisDistributorFullFlow:string ())
    (defun A_SetIgnisDistributionLimits:string (min-threshold:decimal max-daily:decimal))
    (defun A_SetVestaTokens:string
        (primal-id:string raw-id:string condensed-id:string native-id:string))
    ;;
    ;;  [C]  -- the VESTA forge's four doors
    ;;
    (defun C_MintVesta:string (patron:string executor:string amount:decimal))
    (defun C_MintSleepingVesta:string
        (patron:string executor:string amount:decimal years:integer))
    (defun C_MintFrozenVesta:string (patron:string executor:string amount:decimal))
    (defun C_MintBlessedVesta:string (patron:string executor:string amount:decimal))

)
(module DSP GOV






    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements DispenserV8)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DSP                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defconst GOV|SC_DSP                                (keyset-ref-guard DSP|SC_KEY))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    ;;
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
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    ;;
    ;;  [Keys]
    (defun GOV|DSPKey ()                                (+ (CT_Namespace) ".dh_sc_dispenser-keyset"))
    (defun GOV|CSTKey ()                                (+ (CT_Namespace) ".dh_sc_custodians-keyset"))
    ;;
    ;;  [SC-Names]
    (defun GOV|DSP1|SC_NAME ()                          (at 0 ["Ѻ.hÜ5ĞÊÜεŞΓõè1Ă₳äàÄìãÓЦφLÕзЯŮμĞ₿мK6àŘуVćχδдзηφыβэÎχUHRêγBğΛ∇VŒižďЬШ£îOÜøE4ÖFSõЩЩAłκè1ččΨΦŻЖэч6Iчη₱ØćнúŒψУćÀyпãЗцÚäδÏÍtςřïçγț6γÎęôigFzÝûηы₿ÏЬüБэΞčмŃт₳ŘчjζsŠȚHъĘïЦ0"]))
    (defun GOV|CST1|SC_NAME ()                          (at 0 ["Ѻ.Щę7ãŽÓλ4ěПîЭđЮЫAďбQOχnиИДχѺNŽł6ПžιéИąĞuπЙůÞ1ęrПΔżæÍžăζàïαŮŘDzΘ€ЦBGÝŁЭЭςșúÜđŻõËŻκΩÎzŁÇÉΠмłÔÝÖθσ7₱в£μŻzéΘÚĂИüyćťξюWc2И7кςαTnÿЩE3MVTÀεPβafÖôoъBσÂбýжõÞ7ßzŁŞε0âłXâÃЛ"]))
    (defun GOV|DSP2|SC_NAME ()                          (+ "Σ" (drop 1 (GOV|DSP1|SC_NAME))))
    ;; STAGE TWO DISPENSING BUCKET -- OuroStageTwoDispensingBucket.
    ;; LIVE. Confirmed against mainnet 2026-11-27: the account exists, is a smart account, and
    ;; its properties read [sc=true, payable-as-sc=false, payable-by-sc=false, payable-by-method
    ;; =true] -- the false/false/true this line used to ask for. Guarded by a plain keys-all
    ;; keyset (60bb2846...), NOT a keyset-ref like DSP1, so a real key can sign for it; that is
    ;; the key every OuroMinterStageTwo leg needs as a signer. OURO balance 0, as expected
    ;; before the first fire.
    ;; This block previously read "PLACEHOLDER ... issue the account with
    ;; Deploy/2_Init/00_MANUAL_issue-s2-bucket.pact" -- that file does not exist in this repo,
    ;; and the account had already been issued, so the instruction described work that was both
    ;; impossible to follow and already done.
    (defun GOV|CST2|SC_NAME ()                          (+ "Σ" (drop 1 (GOV|CST1|SC_NAME))))
    ;;
    ;;  [PBLs]
    ;; LIVE -- the Stage Two bucket's public key, pasted at issuance and confirmed 2026-11-27.
    (defun GOV|DSP|PBL ()                               (at 0 ["9G.o0n0iHmGhkch5aEqr0wcpEKpuqgGt5uvFapDLb94GwCbJvBga5H4xrFAx41CbMMH0M7AHmqFnrafceFmaHBfjsH51ggCxJmu5DMpK4jGg0rpogpD26r4yiykAIkaqDz61sHGewpxl1tly780ahKxbEB7uD8FlvA1nGppsttz3AhIhbxlhJ3BpI3Hehf5tCM6bfqF9o6ryb3bErqJwEDJmMGFC9HEeDiLKAtMgqaajzK2b0yg2sE0lJMp2K8I6sjfwnyhyL5vnycpMpeCgagdlnbMMMaA9trHLx4FxLym6KqCFAxCFwFHohfbcolG3u5wGo06M1fMBKpC64Mgm4584tH93Hpmop4tLpD7157GLo7mejJk8ryrA229K07D2hbhtanzCgdtjziBs9yqvHLq78EFEsD1fpEeD0pMhJeLEMEsqu8zf816cLErk4aDC22GnsC9774C59iaLFKkzKzh11xnAEalcpGcLf7aecGBHu5IABIGq8sEFa9Ahi5inermzrys3HcLpz2degMmAEy8hKsI83zvaCta8Ksimgn3qmv4r4jocMsIAwDeEfzE"]))
    (defun GOV|CST|PBL ()                               (at 0 ["9H.abeq3vvcwJp9gl2Kdt5xb7djJwdB35bCgkIaF3r0k38kBF6La1M6ci0ma2e5exMehsmwe1x3d6EpsIjxv95hAvc3uJweirnitcAAryxn9HaHJ1f0ya36BDfsrfaIBL4moIF3B8glb5pDBhta7pyxigEdt13ccEIKtCdyC6krMhB5iyqfEyB70zf5tjqn2xpDDzg9nA7auzzjxxtwLH80Lmdp4wAEcnqprGishhMLLefMnzDv9dFyM0n31fAcziHogCIM4kktFgydhHah7hmJurs3xCrGrs5qAEtjid0zioLHM58l8wogL2j0L9LIH21wI4lD1BlKq4445nos849CEzcm3DC9t67IH1r63pkgc9xFEGr8K6H3CCfg9aqDcApxaDuEomaKjEj6ft71gtEwbEJJmrAzfDolHrFfubcertjF2rE2wMywhv7HqIoHMCKEznMFCy2C6eyGyh1mIMeKJDDhwqIDIA5a2wvtt0HedKxmgDldafrrGdn5yDGHMexLFCrGv9aG50G82zIlE5z7cksfplf5taeiz8vlydDKmLaCcMgA7ne77hsbGHuu"]))

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    (defconst P|I                                       (P|Info))
    ;;{P2}  schemas
    ;;{P3}  tables
    ;;
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    ;;
    ;; --- The daily OURO emission ledger. See {3.1} for the mechanism. -------------------
    ;; APPEND-ONLY AND NEVER UPDATED: one row per day, written once, keyed by the day number
    ;; as a string. That is why it costs nothing -- the usual driver of Pact table growth is a
    ;; hot row rewritten thousands of times, and this is the opposite. ~199 bytes per row,
    ;; 365 rows a year, about 8 MB after a century.
    ;;
    ;; EVERY ROW IS INDEPENDENTLY RE-DERIVABLE, which is the reason <supply-before> and
    ;; <ceiling> are stored rather than just the amount:
    ;;     amount == (floor (/ (- ceiling supply-before) OURO|EMISSION-SPEED) ip)
    ;; A record nobody can recompute is a claim, not a record.
    (defcap P|DSP|CALLER ()
        true
    )
    (defcap P|DRG ()
        @doc "Dispenser Remote Governor Capability"
        true
    )
    ;;{P5}  functions
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        ;;DEFAULT ADDED 2026-09-14 (owner ruling). This was a bare `read`, which RAISES
        ;;`No value found in table <M>_P|MT for key: InterModulePolicies` when the row does not
        ;;exist -- i.e. before ANY module has registered. P|UEV_IMC is built on this, so in that
        ;;window the inter-module gate answered with a raw table error naming a row key instead of
        ;;refusing cleanly. Surfaced by the X-01 repair, which removed the harness registration
        ;;that had been creating the row as a side effect.
        ;;
        ;;The default is the module's OWN SECURE capability guard, which is exactly what
        ;;P|A_AddIMP already seeds the row with. So reader and writer now agree on what an
        ;;unregistered policy list contains, and the gate's answer is the same before and after
        ;;the first registration: satisfiable only from inside this module.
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
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DSP_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    ;;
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|DSP_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    ;;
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
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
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

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;
    ;; STOA Accounts
    (defconst DSP|SC_STOA-NAME                          "k:78567097b68c98bf0c86a1938e60111a3bfc0ccadb858cc7f3630bc9da9dad99")
    (defconst CST|SC_STOA-NAME                          "k:309a1052856018a954d9692560934a3b8bb6fd0f283ab6eee5fc192b61c119a7")
    ;;
    ;;  Dispenser
    (defconst DSP|SC_KEY                                (GOV|DSPKey))
    (defconst DSP1|SC_NAME                              (GOV|DSP1|SC_NAME))
    (defconst DSP2|SC_NAME                              (GOV|DSP2|SC_NAME))
    (defconst DSP|PBL                                   (GOV|DSP|PBL))
    ;;
    ;;  Custodians
    (defconst CST|SC_KEY                                (GOV|CSTKey))
    (defconst CST1|SC_NAME                              (GOV|CST1|SC_NAME))
    (defconst CST2|SC_NAME                              (GOV|CST2|SC_NAME))
    (defconst CST|PBL                                   (GOV|CST|PBL))
    (defconst GASLESS-PATRON                            (URC_Gassless))
    ;;
    ;; --- StoicismRewardFlow: the two values that CANNOT be derived on chain ---
    ;; Everything else the flow needs is read, not stored: the dispenser is DSP1|SC_NAME, its
    ;; stoa address comes from UR_AccountStoa, the wrapped id from UR_WrappedStoaID, and the
    ;; vault owner from UR_FVT|OwnerKonto. This one has no reader behind it: the drain source
    ;; is an ordinary Kadena account with no Ouronet record.
    ;;
    ;; THE VAULT ID IS NOT HERE, DELIBERATELY. It is a MakeId output -- never derivable, only
    ;; measured -- so as a literal it would be correct for one issuance and stale for every one
    ;; after, and it would make AA_StoicismFullRewardFlow UNTESTABLE, because a mainnet id does
    ;; not exist in any fixture. It is a PARAMETER instead; the caller supplies it.
    ;; --- The Stage Two emission curve, as CONSTANTS rather than literals in a function body ---
    ;; These two numbers ARE the monetary policy: daily = (MAX - current) / SPEED. They were
    ;; inline in URC_DailyOURO's `let`, where nothing could read them and no test could name
    ;; them. Surfaced here so the curve is inspectable without reading the function that applies
    ;; it -- UC_StageTwoEmission is the one place that applies it.
    ;; --- DAILY OURO EMISSION, block-driven from block 800,000 ---------------------------
    ;;   ceiling(b) = BASE                             b <  GENESIS
    ;;              = BASE + PER-BLOCK * (b - GENESIS) b >= GENESIS      (continuous at GENESIS)
    ;;   daily      = floor((ceiling - supply) / SPEED, ip)
    ;;   day N      = blocks [GENESIS + (N-1)*2880 , GENESIS + N*2880 - 1]
    ;;
    ;; Ceiling growth is 288/day, so emission settles at 288/day on a 2,880,000 gap -- but with
    ;; a 19-YEAR half-life: 743.8 today, ~604 at 10y, ~300 at 100y. Not a floor you reach soon.
    ;; OURO supply also moves via IGNIS burns/mints; the rising ceiling is what stops those
    ;; dragging emission down.
    ;;
    ;; A recorded day is a silent no-op. A missed day is caught up at the current block with
    ;; on-time:false, and catch-up stops at the current day -- recover a stalled cronoton, never
    ;; run ahead. Below GENESIS nothing mints at all. Drift between wall-clock firing and block
    ;; brackets only ever DELAYS a day; the schedule is here, the cronoton is a dumb 6-hourly
    ;; trigger and its miss path must stay cheap.
    (defcap DSP|GOV ()
        @doc "Governor Capability for the Dispenser Smart DALOS Account"
        true
    )
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    (defun CT_Namespace ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_NS_USE)
        )
    )
    ;;{5.2}  Compute [UC]
    ;;
    (defun URC_Gassless ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|DALOS|SC_NAME)
        )
    )

    ;;<=========================================================================>
    ;;
    ;;  [OuroMinter SubModule]
    ;;<=========================================================================>
    ;;SCHEMAS-TABLES-CONSTANTS
    ;;{1}
    (defschema EmissionLeg|Schema
        @doc "ONE distribution obligation of one day's emission, in its FINAL form. \
            \ \
            \ `amount` IS NEVER RE-DERIVED DOWNSTREAM. The mint computes it once, after any \
            \ coil, and the settling leg pays exactly this. That is what makes a leg settled \
            \ hours or days late deliver what was actually owed rather than what the index \
            \ happens to say at settlement time. \
            \ \
            \ `target` is read ACCORDING TO `kind`: inject -> an FVT id, transfer -> an \
            \ Ouronet account, fuel -> an autostake pool id. One schema for all three because \
            \ the healing scan has to iterate them as a single list."
        kind:string                 ;;"inject" | "transfer" | "fuel"
        rt-id:string                ;;the token ACTUALLY delivered (OURO, or AURYN post-coil)
        amount:decimal              ;;FINAL amount, denominated in rt-id
        target:string               ;;fvt-id / account / ats-id, by kind
        executed:bool)              ;;settled, written in the SAME tx as the move
    (defschema OuroEmission|Schema
        @doc "One day's OURO Stage Two emission, as executed."
        day:integer                 ;;the day number -- also the row key
        block-height:integer        ;;the block the mint actually executed at
        ceiling:decimal             ;;the ceiling in force at that block
        supply-before:decimal       ;;OURO supply read immediately before minting
        amount:decimal              ;;what was minted, in OURO, before any coil
        on-time:bool                ;;minted inside its own bracket, or caught up late
        legs:[object{EmissionLeg|Schema}])  ;;the qualitative split -- see EMISSION-LEG-* consts
    (defschema OuroEmission|CursorSchema
        @doc "Two gapless high-water marks: the highest day MINTED, and the highest day \
            \ fully DISTRIBUTED. They are not the same number, and the gap between them is \
            \ the outstanding debt -- see the DISTRIBUTION LEDGER note below."
        last-minted-day:integer
        last-settled-day:integer)
    ;;{2}
    (deftable OuroEmission:{OuroEmission|Schema})
    ;;
    ;; THE CURSOR, and why it is a separate one-row table rather than a scan. Days are minted
    ;; in STRICT ASCENDING ORDER with no gaps -- the catch-up always takes the LOWEST unminted
    ;; day -- so "what is due" is exactly "last minted + 1". Deriving that from
    ;; `(keys OuroEmission)` would be a full-table scan whose cost grows every day, and would
    ;; make the no-op path (three firings in four) the most expensive read in the module by
    ;; year three. A point read on one row is O(1) forever.
    (deftable OuroEmission|Cursor:{OuroEmission|CursorSchema})
    ;;{P4}  capabilities
    ;;{3}
    (defconst DSP-S2|SC_NAME                            (GOV|DSP-S2|SC_NAME))
    ;;
    ;; ===================== THE STAGE TWO EMISSION ACCOUNT =====================
    ;; ONE LINE SWITCHES THE WHOLE EMISSION. A_OuroMinterStageTwo_Mint reads
    ;; S2-BUCKET|SC_NAME and nothing else, so the account moves in a single edit --
    ;; on the DSP side. It no longer switches the WHOLE emission by itself (see next).
    ;;
    ;; RETIRED 2026-11-27 (DispenserV4), REVISED same day: the one-shot
    ;; AA_OuroMinterStageTwo and the four AA_OuroMinterStageTwo_InjectLeg(Finalize)
    ;; wrappers are gone, and so is A_OuroMinterStageTwo_Flat's internal treasury
    ;; transfer / Auryndex fuel / subsidiary coil -- the OuroMinterStageTwo chained
    ;; cronoton now calls TS01-C1.DPTF, TS01-C2.ATS and TS02-C3.AQP-FVT DIRECTLY for
    ;; every bucket, so its hand-written pactCode carries this SAME literal glyph
    ;; string (GOV|DSP-S2|SC_NAME) as its own `dispenser` binding, not just for the
    ;; injects. If the bucket ever moves again, the cronoton's JSON must be
    ;; re-authored too -- now in SEVEN places (mint caller aside), not four.
    ;;
    ;; FLIPPED 2026-09-23 to DSP-S2|SC_NAME, the dedicated Stage Two bucket. It was
    ;; DSP1|SC_NAME -- the shared standard dispenser -- until the bucket was issued.
    ;;
    ;; WHY THE SWITCH IS WORTH MAKING. DSP1 is a STANDARD account, and the
    ;; transferability matrix makes Normal -> Normal unconditional -- so anyone
    ;; holding OURO can send it to the dispenser today, and nothing refuses. That
    ;; does not corrupt the emission, because every leg is FED its amount rather
    ;; than deriving it.
    ;; the split from the balance -- and on a dedicated, unpollutable bucket that
    ;; reader becomes exactly correct, which is what lets the cronoton's legs be
    ;; built from a dirty read with no stored state and no enforce.
    ;; ==========================================================================
    (defconst S2-BUCKET|SC_NAME                         DSP-S2|SC_NAME)
    (defconst OURO|EMISSION-GENESIS-BLOCK:integer 800000)
    (defconst OURO|EMISSION-BLOCKS-PER-DAY:integer 2880)
    (defconst OURO|EMISSION-CEILING-PER-BLOCK:decimal 0.1)
    (defconst OURO|MAX-SUPPLY:decimal 10000000.0)
    (defconst OURO|EMISSION-SPEED:decimal 10000.0)
    ;;Kept under its old name as well: URC_DailyKOSON and the Stage One path still read it.
    (defconst OURO|STAGE-TWO-SPEED:decimal 10000.0)
    ;;
    ;; ======================= THE DISTRIBUTION LEDGER ==========================
    ;; THE MINT AND THE DISTRIBUTION ARE SEPARATE FACTS, AND THE ROW RECORDS BOTH.
    ;; Written 2026-11-28 after the owner asked what happens when the chained
    ;; cronoton mints in step zero and then DIES at an inject. The answer, before
    ;; this ledger existed, was: the OURO stayed on the dispenser, the cursor said
    ;; the day was minted, `due` became day+1, and the chain NEVER CAME BACK. The
    ;; loss was silent and permanent, and nothing in the module could even report
    ;; that it had happened.
    ;;
    ;; ALL SEVEN LEGS ARE SEPARATE TRANSACTIONS. An earlier design fused the treasury
    ;; transfer and the Auryndex fuel into the mint tx so they could not be left
    ;; outstanding; owner ruling 2026-11-28 made every leg its own cronoton step, so
    ;; all seven are ledgered and all seven can be healed. The mint now performs only
    ;; the mint and the two coils.
    ;;
    ;; THE SEVEN LEGS, NUMBERED 1..7 IN SETTLEMENT ORDER. These numbers are the
    ;; cronoton's contract with the module: each step names the leg it settles, and
    ;; the explorer prints that number, so leg N must be the Nth thing that happens.
    ;;
    ;; RENUMBERED 2026-11-28 (owner ruling), and the reason is observability, not
    ;; taste. They used to be 0..6 in ROW order, with the treasury transfer at 1 while
    ;; being settled sixth -- so a healthy run printed `leg 0, 2, 3, 4, 5, 1, 6` and
    ;; nobody could read the sequence. Row order is now settlement order and the two
    ;; can no longer disagree: five injects, then the transfer, then the FUEL LAST
    ;; (see the fuel ruling below).
    ;;
    ;; 1-BASED, so a leg number is never confused with a list index. Pact lists are
    ;; 0-indexed, and UCv_EmissionLegIndex is the ONE place that converts -- it also
    ;; bounds-checks, which `(at leg ...)` never did: an out-of-range leg used to die
    ;; on a raw index error instead of saying what was wrong.
    (defconst EMISSION-LEG|CUSTODIANS:integer 1)
    (defconst EMISSION-LEG|SNAKES:integer 2)
    (defconst EMISSION-LEG|COMPANYSHARES:integer 3)
    (defconst EMISSION-LEG|FARM:integer 4)
    (defconst EMISSION-LEG|SUBSIDIARY:integer 5)
    (defconst EMISSION-LEG|TREASURY:integer 6)
    (defconst EMISSION-LEG|AUTOSTAKE:integer 7)
    (defconst EMISSION-LEG|COUNT:integer 7)
    ;;
    ;; ===================== COIL AT MINT, FUEL LAST =====================
    ;; OWNER RULING 2026-11-28. Two decisions that look like ordering trivia and are not.
    ;;
    ;; COIL AT MINT: two legs are paid in AURYN -- Snakes (no, it has both lanes, this is a
    ;; policy choice) and Subsidiary (which has NO OURO lane at all, so it could never be
    ;; anything else). Both are coiled in the MINT transaction, so the AURYN amount is fixed
    ;; at one defined moment. Coiling at settlement time instead would mean a leg paid late
    ;; converts at a drifted index and silently under-delivers.
    ;;
    ;; FUEL LAST: coiling BEFORE the fuel converts at the lower pre-fuel index, so the AURYN
    ;; legs receive MORE AURYN, and the fuel then raises the index for everyone holding it --
    ;; including the two vaults just paid. THAT IS THE INTENDED OUTCOME: the fuel is a
    ;; distribution to EVERY AURYN holder and a vault paid in AURYN is one of them. An earlier
    ;; draft argued the reverse, that this is a windfall to be avoided by fuelling first; that
    ;; assumed the right answer is "the vault receives exactly its OURO-value", which is an
    ;; assumption and not a derivation. Overruled, deliberately.
    ;; ==========================================================================
    ;;
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;<==========>
    ;;CAPABILITIES
    (defcap DSP|S2-GOV ()
        @doc "Governor Capability for the Stage Two Dispensing Bucket Smart DALOS Account. \
            \ Composed only from this module -- a governor guard is an ownership proof."
        true
    )
    ;;
    (defcap DSP|OURO-EMISSION
        (day:integer block-height:integer supply-ceiling:decimal
         supply-before:decimal amount:decimal on-time:bool)
        @doc "One day's emission, announced. StoaExplorer indexes transaction events \
            \ already, so this needs no polling. Carries supply-before and the ceiling as \
            \ well as the amount, so an indexer can re-derive every row rather than trust \
            \ it. The TABLE stays authoritative; this is the read path."
        @event
        true
    )
    (defcap DSP|STAGE-TWO-SETTLE (day:integer leg:integer)
        @doc "Gates ONE distribution leg of ONE day's emission. Carries the day and the leg \
            \ so the event names exactly which debt was paid -- the explorer record of a \
            \ settlement is this event, and a settlement with no event is indistinguishable \
            \ from one that never ran. No new signer: the same DSP admin the mint needs."
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (compose-capability (DSP|S2-GOV))
    )
    (defcap DSP|STAGE-TWO-FLOW ()
        @doc "Gates the OuroMinterStageTwo legs DSP performs. Its own capability so the \
            \ mint stays callable alone. No new signer: the mint always needed DSP admin."
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (compose-capability (DSP|S2-GOV))
    )
    (defcap DSP|STAGE-TWO-MINT ()
        @doc "Mints the daily Stage Two emission and returns the soft split -- THE SOLE Stage \
            \ Two capability left in DSP. Nothing else moves: no transfer, no fuel, no coil, no \
            \ inject. Every bucket (treasury transfer, Auryndex fuel, the subsidiary coil, all \
            \ five FVT injects) is distributed by the OuroMinterStageTwo cronoton, not by DSP."
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (compose-capability (DSP|S2-GOV))
    )
    ;;<=======>
    ;;FUNCTIONS
    (defun GOV|DSP-S2|SC_NAME ()                        (at 0 ["Σ.i₿čУÕнЩťÛБoÛțmbюØДбgΣÞvhÉDτĞШU€ΛρÉycÇŒιЫWвфÓìÙõЙȚcąÅγXμSЛdăœρΣЫœąЛз4ěìvŹ₱OßeЛåγЬÿ5цůăÑœдżÛöÃŁτTĆĚŤйO9лцìŒUμvŤxBãĘΠÒÁõЪЖÌțȚeв¢jþψHtΣŹõÒqúΠğďßżpш2t3Şëχμι3DciüÏγλM"]))
    (defun GOV|DSP-S2|PBL ()                            (at 0 ["9G.Gj8lvMrcDLeieLBirwoqbGtgMlfxrC2840e62L93EfEyDuu8EsqxbMor9ofbK3B8Myv5Kgu3x4HhnukLFdHz8t4B604CEGayHseybKkvixzgvmk3LMpx5gM1yjxliprnnKfk7eyrzn5lrcHBwLvtcd7iM9sj2L85f6va68gns6hd3F5qzeABiKFiJ6vtpDxhGAeLwAov11BgMlbE9uHLv5eife0cathf0zhM25lmlbt6HpGL1wLgCIw035n9Bv7cocz5yF0Ent5os2v8fkJf7hsil7Lnon7FBvq6C9xu0fF641xDBMMC227AgdhLhDHB35t6dibw5tgmHdEiqhweiIlGj3eqMG3vrDBkin2oxDBLrcLjaiGdpLoLB7g5gHt0D2CJDIjzxn93hbF31sbux5B6Iin2K6CJgeo4cyu4a96xEpbE3yGG9mva7r48q4xtu652gm7EunHx58D2pI49b4KiEatxm0cdq1f5xpmqJt1IayBoiBAgwJcIrJC02yCzF1LxguMxcuwuo7i3gd3iHEuslC0gyGvxKCdm5L6pF9F04vhd05AJb3glLzk"]))
    (defun UC_OuroCeiling:decimal (block-height:integer)
        @doc "The OURO supply ceiling in force at <block-height>. FIXED below the emission \
            \ genesis block, RISING by OURO|EMISSION-CEILING-PER-BLOCK every block from there. \
            \ \
            \ CONTINUOUS AT THE BOUNDARY by construction: at exactly GENESIS the rising branch \
            \ adds zero, so the ceiling on the switchover block equals the one the day before. \
            \ The scheme changes without the number jumping. \
            \ \
            \ PURE, so the whole curve can be checked against any block height -- past, future \
            \ or hypothetical -- with no transaction and no table."
        (if (< block-height OURO|EMISSION-GENESIS-BLOCK)
            OURO|MAX-SUPPLY
            (+ OURO|MAX-SUPPLY
               (* OURO|EMISSION-CEILING-PER-BLOCK
                  (dec (- block-height OURO|EMISSION-GENESIS-BLOCK))))
        )
    )
    (defun UC_EmissionDay:integer (block-height:integer)
        @doc "Which emission day <block-height> falls in. 1 on the genesis block, and 0 for \
            \ anything before it -- 0 is the sentinel for 'the block-driven scheme has not \
            \ started', not a day number, and every caller tests for it."
        (if (< block-height OURO|EMISSION-GENESIS-BLOCK)
            0
            (+ 1 (/ (- block-height OURO|EMISSION-GENESIS-BLOCK) OURO|EMISSION-BLOCKS-PER-DAY))
        )
    )
    (defun UC_EmissionDayFirstBlock:integer (day:integer)
        @doc "The first block of <day>'s bracket. The inverse of UC_EmissionDay, so a reader \
            \ can show the window a day covers without re-deriving the arithmetic."
        (+ OURO|EMISSION-GENESIS-BLOCK (* (- day 1) OURO|EMISSION-BLOCKS-PER-DAY))
    )
    (defun UCv_EmissionLegIndex:integer (leg:integer)
        @doc "The 0-based list position of leg <leg>. The ONE place a 1..7 leg NUMBER \
            \ becomes a `legs` list INDEX, so the two can never drift apart. \
            \ \
            \ `v` BECAUSE THE GUARD IS THE COMPUTATION'S OWN DOMAIN, not a business rule: \
            \ there is no 0th leg and no 8th, and subtracting one from either would \
            \ silently address the wrong obligation. Before this existed `(at leg ...)` \
            \ took the number raw and an out-of-range leg died on Pact's index error, \
            \ which names neither the leg nor the day."
        (enforce (and (>= leg 1) (<= leg EMISSION-LEG|COUNT))
            (format "Emission leg must be 1..{}, got {}" [EMISSION-LEG|COUNT leg]))
        (- leg 1)
    )
    (defun UC_DailyOuroEmission:decimal (supply-ceiling:decimal current-ouro-supply:decimal ip:integer)
        @doc "TODAY'S EMISSION, and nothing else: (ceiling - supply) / SPEED, floored to the \
            \ token's precision. \
            \ \
            \ SEPARATED FROM THE SPLIT ON PURPOSE. The curve and the distribution change for \
            \ different reasons and on different timescales -- this one is being replaced \
            \ right now while the split is untouched -- so they are two functions and the \
            \ split lives in ONE place, U|DALOS::UC_StageTwoEmissionSplit, which already \
            \ returns all seven final shares. Nothing splits anything twice. \
            \ \
            \ `supply-ceiling`, not `ceiling`: `ceiling` is a Pact NATIVE and shadowing it is a \
            \ load error. TAKES THE CEILING RATHER THAN READING A BLOCK, so the formula is checkable \
            \ against any (ceiling, supply) pair. Compose it with UC_OuroCeiling to ask what \
            \ a given block height would mint."
        (floor (/ (- supply-ceiling current-ouro-supply) OURO|EMISSION-SPEED) ip)
    )
    (defun UC_StageTwoEmission:[decimal] (current-ouro-supply:decimal ip:integer)
        @doc "The whole Stage Two computation at the CURRENT block: the daily and its seven \
            \ shares, [daily custodians treasury snakes companyshares farm autostake \
            \ subsidiary]. A convenience over UC_OuroCeiling + UC_DailyOuroEmission + the \
            \ U|DALOS split, kept because callers want one call and the mint wants the pieces. \
            \ \
            \ NOT PURE IN THE BLOCK -- it reads chain-data for the height. The arithmetic \
            \ underneath is pure and separately callable; this only saves the caller a step."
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
        @doc "One unsettled distribution obligation. Always executed:false -- a leg is only \
            \ ever constructed by the mint, and the mint settles none of them."
        { "kind"     : kind
        , "rt-id"    : rt-id
        , "amount"   : amount
        , "target"   : target
        , "executed" : false }
    )
    (defun UDC_EmissionLegs:[object{EmissionLeg|Schema}]
        (ouro:string auryn:string auryndex:string emission:[decimal]
         snakes-auryn:decimal subs-auryn:decimal)
        @doc "THE QUALITATIVE SPLIT -- the seven legs in their FINAL tokens and amounts, built \
            \ once by the mint. `emission` is the quantitative split, all in OURO, as \
            \ [daily custodians treasury snakes companyshares farm autostake subsidiary]; the \
            \ two AURYN figures are what the mint's coils actually produced from indices 3 \
            \ and 7. \
            \ \
            \ ORDER IS THE EMISSION-LEG|* CONSTANTS, 1..7, AND IT IS THE SETTLEMENT ORDER: \
            \ the five injects, then the transfer, then the FUEL LAST. Row order and \
            \ settlement order were different until 2026-11-28 and the explorer printed the \
            \ row numbers, so a correct run looked scrambled. They are the same list now. \
            \ \
            \ FVT IDS AND THE TREASURY ACCOUNT ARE PARAMETERS OF THE ROW, NOT CONSTANTS HERE \
            \ -- they are read from DALOS/U|DALOS by the mint, so no mainnet id is baked in."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            ;;1..7 -- the SAME order the cronoton settles them in. `emission` keeps its own
            ;;canonical shape, so the indices into it are deliberately NOT 1..7.
            [ (UDC_EmissionLeg "inject"   ouro  (at 1 emission)
                  (ref-U|DALOS::UDC_Makeid "CustodiansVault"))
              (UDC_EmissionLeg "inject"   auryn snakes-auryn
                  (ref-U|DALOS::UDC_Makeid "SnakesTreasury"))
              (UDC_EmissionLeg "inject"   ouro  (at 4 emission)
                  (ref-U|DALOS::UDC_Makeid "CompanySharesTreasury"))
              (UDC_EmissionLeg "inject"   ouro  (at 5 emission)
                  (ref-U|DALOS::UDC_Makeid "OuroLpFarm"))
              (UDC_EmissionLeg "inject"   auryn subs-auryn
                  (ref-U|DALOS::UDC_Makeid "SubsidiaryTreasury"))
              (UDC_EmissionLeg "transfer" ouro  (at 2 emission)
                  (ref-DALOS::GOV|DHV1|SC_NAME))
              (UDC_EmissionLeg "fuel"     ouro  (at 6 emission) auryndex)
            ]
        )
    )
    (defun UR_OuroEmissionDay:object{OuroEmission|Schema} (day:integer)
        @doc "One day's emission record. POINT READ -- O(1), and the only shape of read this \
            \ ledger offers by default. Fails if the day was never minted; use \
            \ URC_OuroEmissionLastMinted to know how far the record goes."
        (read OuroEmission (int-to-str 10 day))
    )
    (defun URC_OuroEmissionLastMinted:integer ()
        @doc "The highest day already minted, 0 before the first emission. ONE ROW, so the \
            \ no-op path stays cheap no matter how long the ledger grows."
        (with-default-read OuroEmission|Cursor "cursor"
            { "last-minted-day" : 0 }
            { "last-minted-day" := d }
            d
        )
    )
    (defun URC_OuroEmissionDue:integer ()
        @doc "The day a mint would settle right now, or 0 if nothing is due. \
            \ \
            \ CALL THIS BEFORE FIRING. The cronoton triggers every 6 hours and three of four \
            \ firings have nothing to do; a hub that checks this first skips them. It is an \
            \ OPTIMISATION ONLY -- the mint re-derives the same answer and no-ops on its own, \
            \ so a bug out here cannot mint twice or skip a day. That is the point of putting \
            \ the schedule on chain: the off-chain side is never required to be correct."
        (let
            (
                (today:integer (UC_EmissionDay (at "block-height" (chain-data))))
                (next:integer (+ 1 (URC_OuroEmissionLastMinted)))
            )
            (if (and (> today 0) (<= next today)) next 0)
        )
    )
    (defun UR_OuroEmissionLegs:[object{EmissionLeg|Schema}] (day:integer)
        @doc "The seven distribution obligations of one day, in row order."
        (at "legs" (UR_OuroEmissionDay day))
    )
    (defun UR_OuroEmissionLeg:object{EmissionLeg|Schema} (day:integer leg:integer)
        @doc "ONE leg of one day, by its EMISSION-LEG|* NUMBER (1..7, settlement order). \
            \ Goes through UCv_EmissionLegIndex rather than indexing on the number, which \
            \ is what keeps the 1-based contract in exactly one place."
        (at (UCv_EmissionLegIndex leg) (UR_OuroEmissionLegs day))
    )
    (defun URC_OuroEmissionLegExecuted:bool (day:integer leg:integer)
        @doc "Has this leg already been settled? The question every leg step asks first."
        (at "executed" (UR_OuroEmissionLeg day leg))
    )
    (defun URC_OuroEmissionOutstanding:[object{EmissionLeg|Schema}] (day:integer)
        @doc "The legs of this day that are STILL OWED. \
            \ THE ANSWER TO 'what did this emission fail to deliver'. Empty means the day is \
            \ fully distributed. One expression over a LIST, which is the whole reason the \
            \ legs are a list and not seven named fields -- VestaMinter will add legs and \
            \ this reader will not change."
        (filter
            (lambda (l:object{EmissionLeg|Schema}) (not (at "executed" l)))
            (UR_OuroEmissionLegs day))
    )
    (defun URC_OuroEmissionSettled:bool (day:integer)
        @doc "True when every leg of this day has been settled."
        (= 0 (length (URC_OuroEmissionOutstanding day)))
    )
    (defun URC_OuroEmissionLastSettled:integer ()
        @doc "The highest day whose distribution is COMPLETE. 0 before the first one. \
            \ Gapless by construction -- XI_MarkOuroEmissionLeg only advances it to \
            \ last-settled + 1 -- so it is a high-water mark and not merely the newest."
        (with-default-read OuroEmission|Cursor "cursor"
            { "last-settled-day" : 0 }
            { "last-settled-day" := d }
            d
        )
    )
    (defun URC_OuroEmissionFirstUnsettled:integer ()
        @doc "The OLDEST day that is minted but not fully distributed, or 0 when there is \
            \ no outstanding debt at all. \
            \ \
            \ THIS IS WHAT THE CRONOTON'S DISTRIBUTION STEPS CALL. Oldest-first is \
            \ deliberate: it drains a backlog in order rather than stranding the earliest \
            \ failure forever, and because every leg re-derives its share from the day's \
            \ recorded `amount`, a leg settled hours or days late still pays exactly what \
            \ that day's split said it should."
        (let
            (
                (next:integer (+ 1 (URC_OuroEmissionLastSettled)))
            )
            (if (> next (URC_OuroEmissionLastMinted)) 0 next)
        )
    )
    (defun URCv_OuroEmissionRange:[object{OuroEmission|Schema}] (from-day:integer to-day:integer)
        @doc "The records for an INCLUSIVE, BOUNDED span of days. \
            \ \
            \ `URCv_`, not `URC_`: it enforces, and the two guards below are intrinsic to its \
            \ own computation -- a span is not a span if its end precedes its start, and the \
            \ cap is what makes 'bounded' true rather than merely intended. That is the `v` \
            \ role; a business rule would belong in a UEV_ or a defcap instead. \
            \ \
            \ BOUNDED BY CONSTRUCTION, AND DELIBERATELY SO: it walks the day numbers it was \
            \ given and point-reads each, so its cost is the span the caller asked for and \
            \ never the size of the table. There is NO keys/select reader here on purpose -- \
            \ one convenience scan would quietly become the most expensive call in the module \
            \ around year three, and nothing would flag it until a page timed out. A full \
            \ history belongs in the explorer's index, fed by DSP|OURO-EMISSION, not in a scan. \
            \ \
            \ Capped at 366 days a call, so a careless caller cannot turn it into one anyway. \
            \ Days past the ledger's end are skipped rather than failing the whole read."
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
    ;;Protection: Class 3 — Custom: DSP|STAGE-TWO-MINT
    (defun XI_RecordOuroEmission
        (day:integer block-height:integer supply-ceiling:decimal
         supply-before:decimal amount:decimal on-time:bool
         legs:[object{EmissionLeg|Schema}])
        @doc "Write one day's emission record and advance the cursor. INSERT, never update: a \
            \ day is settled once and the row is the proof it happened -- an update would mean \
            \ a day could be rewritten, which is exactly what the idempotence rests on."
        (require-capability (DSP|STAGE-TWO-MINT))
        (insert OuroEmission (int-to-str 10 day)
            { "day"           : day
            , "block-height"  : block-height
            , "ceiling"       : supply-ceiling
            , "supply-before" : supply-before
            , "amount"        : amount
            , "on-time"       : on-time
            ;;THE QUALITATIVE SPLIT, already coiled. Nothing is distributed yet -- every leg
            ;;carries executed:false and is settled by its own later transaction.
            , "legs"          : legs })
        (write OuroEmission|Cursor "cursor"
            { "last-minted-day"  : day
            ;;PRESERVED, never reset: the settled mark is the distribution's business and
            ;;a mint must not disturb it. Writing 0 here would forget an outstanding debt.
            , "last-settled-day" : (URC_OuroEmissionLastSettled) })
    )

    ;;Protection: Class 3 — Custom: DSP|STAGE-TWO-SETTLE
    (defun XI_MarkOuroEmissionLeg (day:integer leg:integer)
        @doc "Record that one leg of one day's emission has been PAID, and advance the \
            \ settled high-water mark if that completed the day. \
            \ \
            \ CALLED IN THE SAME TRANSACTION AS THE PAYMENT, by AA_OuroMinterStageTwoLeg \
            \ and only by it. That co-location is the whole safety property: a mark \
            \ without a payment is impossible because the payment is the form before it, \
            \ and a payment without a mark is impossible because they commit together. \
            \ \
            \ THE CURSOR ADVANCES ONLY TO last-settled + 1, so the mark stays GAPLESS. \
            \ Settling day 9 while day 7 is still owed must not make day 7 unreachable, \
            \ and URC_OuroEmissionFirstUnsettled depends on there being no holes."
        (require-capability (DSP|STAGE-TWO-SETTLE day leg))
        ;;Rewrite the list with THIS leg flipped. `update` replaces a list field wholesale,
        ;;so this maps over seven in-memory objects -- it is not a table scan.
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
                    ;;1..COUNT, not 0..COUNT-1: `i` is a leg NUMBER here, the same thing
                    ;;`leg` is, and UR_OuroEmissionLeg converts. `enumerate` ascends, so
                    ;;the rebuilt list keeps its order.
                    (enumerate 1 EMISSION-LEG|COUNT)) })
        (write OuroEmission|Cursor "cursor"
            { "last-minted-day"  : (URC_OuroEmissionLastMinted)
            ;;Reads the row written one form above, so `settled` already counts this leg.
            , "last-settled-day" :
                (if (and (URC_OuroEmissionSettled day)
                         (= day (+ 1 (URC_OuroEmissionLastSettled))))
                    day
                    (URC_OuroEmissionLastSettled)) })
    )
    (defun URC_DailyOURO ()
        @doc "Today's Stage Two emission, read from live supply. The CURVE itself is not here: \
            \ this reads the two facts and hands them to UC_StageTwoEmission, which is the one \
            \ place the formula lives and the only one that can be called without a table. \
            \ Returns the daily alone; UC_StageTwoEmission returns the daily AND its split."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ouro:string (ref-DALOS::UR_OuroborosID))
            )
            (at 0 (UC_StageTwoEmission (ref-DPTF::UR_Supply ouro) (ref-DPTF::UR_Decimals ouro)))
        )
    )
    ;;
    ;;URHC_StageTwoPlan REMOVED 2026-11-28 (DispenserV4). It was the pre-flight that sized the
    ;;one-shot before chained cronotons existed -- five heavy URH scans to answer "single-tx or
    ;;chained today?". Measured before deleting: NOTHING called it. Not a REPL, not the UI, not
    ;;either cronoton; only its own definition and doc mentions. An uncalled heavy reader is a
    ;;standing invitation to call it, so it goes rather than waits. The gas constants it fed
    ;;URC_StageTwoResidual REMOVED 2026-11-28: the OuroEmission row now records the amount,
    ;;which is a better recovery source than a balance valid only pre-distribution.
    (defun A_OuroMinterStageOne:[decimal] ()
        @doc "Mints the Stage One Daily OURO Emission"
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (ouro:string (ref-DALOS::UR_OuroborosID))
                    (op:integer (ref-DPTF::UR_Decimals ouro))
                    (daily:decimal (URC_DailyOURO))
                    ;;
                    (split:[decimal] (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit daily op))
                    (s1-10p:decimal (at 0 split))
                    (s1-20p:decimal (at 1 split))
                    (s1-30p:decimal (at 2 split))
                    (s1-40p:decimal (at 3 split))
                    ;;
                    (treasury:string (ref-DALOS::GOV|DHV1|SC_NAME))
                    (validators:string CST1|SC_NAME)
                    (dispenser:string DSP1|SC_NAME)
                    ;;
                    (auryn:string (ref-DALOS::UR_AurynID))
                    (elite-auryn:string (ref-DALOS::UR_EliteAurynID))
                    (auryndex:string (at 0 (ref-DPTF::UR_RewardBearingToken auryn)))
                    (elite-auryndex:string (at 0 (ref-DPTF::UR_RewardBearingToken elite-auryn)))
                )
                ;;Mints whole daily on Dispencer
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser ouro daily false)
                ;;Moves 10% To Treasury and 20% to Validators
                (ref-TS01-C1::DPTF|C_BulkTransfer GASLESS-PATRON dispenser [treasury validators] ouro [s1-10p s1-20p])
                ;;Uses 30% to Fuel the Auryndex
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser auryndex ouro s1-30p)
                ;;Uses 40% to Coil to Auryn and then use Auryn to Fuel Elite-Auryndex
                (let
                    (
                        (c-rbt-amount:decimal (ref-ATS::URC_RBT auryndex ouro s1-40p))
                    )
                    (ref-TS01-C2::ATS|C_Coil GASLESS-PATRON dispenser auryndex ouro s1-40p)
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser elite-auryndex auryn c-rbt-amount)
                    ;; Interface contract is A_OuroMinterStageOne:[decimal] — return the split amounts
                    ;; [daily 10% 20% 30% 40%] (module defuns cannot print, so no in-body log strings).
                    [daily s1-10p s1-20p s1-30p s1-40p]
                )
            )
        )
    )
    ;;
    (defun A_OuroMinterStageTwo_Mint:[decimal] ()
        @doc "THE ENTIRE transparent core of the Stage Two daily emission -- the ONLY function \
            \ that mints OURO for Stage Two, and the ONLY thing DSP still does for it. Reads \
            \ Max/Current OURO supply, computes the daily amount, mints it onto the dispenser, \
            \ computes the soft split A..F (seven shares, C split into snakes+companyshares), and \
            \ RETURNS [daily custodians treasury snakes companyshares farm autostake subsidiary] \
            \ -- the daily for the record, then the split in CANONICAL DESTINATION ORDER, exactly \
            \ as UC_StageTwoEmissionSplit defines it, all in OURO. \
            \ \
            \ DOES NOTHING ELSE. RENAMED from A_OuroMinterStageTwo_Flat 2026-11-27, same day as \
            \ the rename FROM AA_OuroMinterStageTwo -- owner ruling: DSP must do ONLY the mint + \
            \ the split math; EVERY distribution leg (the treasury transfer, the Auryndex fuel, \
            \ the subsidiary coil, and all five FVT injects) is the OuroMinterStageTwo cronoton's \
            \ job, called DIRECTLY against TS01-C1.DPTF / TS01-C2.ATS / TS02-C3.AQP-FVT under the \
            \ gas station's gasless-ownership header -- see OuronetInformational/memories/ \
            \ 2026-11-27-ouro-minter-stage-two-cronoton.md. DSP shrinks to the transparent math \
            \ and the mint; the cronoton does ALL of the plumbing, not just the injects. \
            \ \
            \ THE INSTANT THIS RETURNS, THE WHOLE DAILY EMISSION SITS ON THE DISPENSER, \
            \ UNDISTRIBUTED. Nothing has been transferred, fuelled, coiled or injected yet -- that \
            \ is the cronoton's next seven calls (one per bucket, F needing a coil first). If this \
            \ return value is lost, the OuroEmission row for the day carries the same numbers. \
            \ from the dispenser's balance, PROVIDED no distribution leg has run yet (see its own \
            \ doc for why that window matters). \
            \ \
            \ TAKES NO ARGUMENTS, deliberately: nothing here touches an FVT, so no vault id is \
            \ needed until the cronoton's own calls. \
            \ \
            \ FLAT `A_`, not `AA_`: no heavy read is reachable from here at all now. \
            \ \
            \ WHY THE SPLIT CANNOT RECOMPUTE ITSELF LATER: URC_DailyOURO reads the OURO SUPPLY, \
            \ and the mint below changes that supply. A second transaction that recomputes the \
            \ daily gets a smaller number and its shares no longer sum to what was minted. So the \
            \ emission is computed ONCE, here, and the dispenser's balance carries it -- the same \
            \ idiom A_KosonMinterStageOne_2of3 uses, for the same reason."
        (with-capability (DSP|STAGE-TWO-MINT)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (ouro:string (ref-DALOS::UR_OuroborosID))
                    (dispenser:string S2-BUCKET|SC_NAME)
                    ;;Cheap first: the miss path is 3 firings in 4, so it must not read supply.
                    (bh:integer (at "block-height" (chain-data)))
                )
                (let
                    (
                        (today:integer (UC_EmissionDay bh))
                    )
                    ;;BEFORE GENESIS: out before touching a table. Two reasons. An unguarded
                    ;;mint here would fire on EVERY trigger (4 a day, no day to record, no row
                    ;;to stop it); and reading the cursor first would make the ledger a
                    ;;DEPENDENCY of every pre-genesis firing -- a missing table is not a
                    ;;catchable error, so the whole tx would abort. Nothing is read until the
                    ;;scheme is live.
                    (if (< today 1)
                        []
                        (let
                            (
                                (due:integer (+ 1 (URC_OuroEmissionLastMinted)))
                            )
                            (if (> due today)
                                ;;Silent, not a refusal: a refusal paints the cronoton red for working.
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
                                            ;;1]The whole daily emission, minted onto the dispenser.
                                            (ref-TS01-C1::DPTF|C_Mint
                                                GASLESS-PATRON dispenser ouro daily false)
                                            ;;2]COIL the two AURYN-destined shares, HERE, so the
                                            ;;AURYN amount is fixed at one defined moment. A leg
                                            ;;settled days later then delivers exactly what was
                                            ;;owed instead of whatever the index has drifted to.
                                            ;;The fuel is NOT performed here -- it is the last
                                            ;;leg, so these coils convert at the PRE-fuel index
                                            ;;and the two vaults ride the fuel like any other
                                            ;;AURYN holder. Both deliberate: see the COIL AT
                                            ;;MINT / FUEL LAST note in the constants block.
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
                                                        ;;3]Row + the SEVEN legs, in their final
                                                        ;;tokens and final amounts. Reached only
                                                        ;;when today >= 1, so the day always applies.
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
        @doc "STEP 0 OF THE CRONOTON: run the mint, and SAY WHAT HAPPENED. \
            \ \
            \ A THIN REPORTER OVER A_OuroMinterStageTwo_Mint, which it calls and does not \
            \ copy. The mint returns [daily + the split] because that list IS the \
            \ transparent math and the REPL asserts on it; an explorer reader needs a \
            \ sentence. Rather than make one function serve both badly, the math core keeps \
            \ its machine return and this one formats it. \
            \ \
            \ WHY IT EXISTS AT ALL. Three firings in four are no-ops, and until now all \
            \ three printed `[]`. That is indistinguishable from a broken step, and it hides \
            \ the one distinction that matters when something IS wrong: a no-op because the \
            \ scheme has not started yet is a different fact from a no-op because today is \
            \ already minted. The first says WAIT; the second says WORKING. It also reports \
            \ what is still OWED, so a day that minted but failed to distribute shows up on \
            \ the explorer at the next firing instead of only in a reader nobody runs. \
            \ \
            \ THE MISS PATH STAYS CHEAP: the pre-genesis branch touches no table, exactly \
            \ as the mint itself does, and returns before calling it."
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
    (defun AA_OuroMinterStageTwoLeg:string (day:integer leg:integer)
        @doc "Settle ONE leg of ONE day's emission, and mark it settled, in ONE transaction. \
            \ The unit of distribution, the unit of recovery, and one chained cronoton step. \
            \ \
            \ DISPATCHES ON THE LEG'S OWN `kind`: inject / transfer / fuel. The cronoton names \
            \ a POSITION (EMISSION-LEG|*) and nothing else -- the token, the amount and the \
            \ destination all come from the row the mint wrote, so the JSON carries no amount, \
            \ no token id and no vault id that could drift from what was actually minted. \
            \ \
            \ THE AMOUNT IS NEVER RE-DERIVED. It was fixed at mint, AFTER any coil, which is \
            \ what lets a leg settled hours or days late deliver exactly what was owed. \
            \ \
            \ IDEMPOTENT AND SILENT. An already-settled leg, or a `day` of 0, returns a \
            \ sentence and writes nothing. There is NO skip in the cronoton engine, so every \
            \ step fires on every run; a settled leg no-ops rather than refusing, because a \
            \ refusal paints a working cronoton red. \
            \ \
            \ INJECTS USE CC_Inject, NEVER CC_InjectFinalize. Finalize refuses on ANY \
            \ staleness, so a user going stale between the preceding unstall step and this one \
            \ would abort the leg. CC_Inject repairs inline and is immune. The unstall step is \
            \ a gas optimisation; this is the correctness backstop. \
            \ \
            \ AA_: CC_Inject is a heavy scan."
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
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV16} TS02-C3)
                        ;;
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
                        ;;1]MOVE IT, by kind.
                        (cond
                            ((= kind "inject")
                                (ref-TS02-C3::AQP-FVT|CC_Inject
                                    GASLESS-PATRON dispenser target rt amount))
                            ((= kind "transfer")
                                (ref-TS01-C1::DPTF|C_BulkTransfer
                                    GASLESS-PATRON dispenser [target] rt [amount]))
                            ((= kind "fuel")
                                (ref-TS01-C2::ATS|C_Fuel
                                    GASLESS-PATRON dispenser target rt amount))
                            (format "Unknown emission leg kind {}" [kind]))
                        ;;2]MARK IT. Same transaction as the move -- they commit or revert
                        ;;together, so the ledger cannot drift from the money.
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
        @doc "The whole Stage Two emission in ONE transaction: mint (with its coils), then \
            \ every leg, in the cronoton's settlement order -- injects, then the transfer, \
            \ then the FUEL LAST. Calls A_OuroMinterStageTwo_Mint and \
            \ AA_OuroMinterStageTwoLeg and copies neither, so the single-tx and chained \
            \ variants run the SAME code and cannot drift. \
            \ \
            \ TAKES NO ARGUMENTS NOW. Every vault id lives in the row the mint wrote. \
            \ \
            \ EXPECTED TO BE REFUSED FOR GAS ON A MINT DAY, and that is fine: khronoton's \
            \ try-single-tx-first treats a gas refusal as 'does not fit' and falls through to \
            \ the chain with no fire recorded. On a NO-OP day it is tiny, fits, fires, and the \
            \ thirteen-step chain never runs -- which is three firings in four. \
            \ \
            \ AA_: CC_Inject is a heavy scan, reached five times."
        (let
            (
                (m:[decimal] (A_OuroMinterStageTwo_Mint))
            )
            (if (= 0 (length m))
                ;;THE SAME TWO CASES STEP 0 REPORTS, worded identically -- the single-tx and
                ;;chained variants must never describe one state in two ways.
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
                        (day:integer (URC_OuroEmissionLastMinted))
                    )
                    ;;SETTLEMENT ORDER, not row order: the four OURO injects, the AURYN
                    ;;inject, the treasury transfer, and the fuel LAST.
                    (map
                        (lambda (leg:integer) (AA_OuroMinterStageTwoLeg day leg))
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
                        [day (at 0 m) (length (URC_OuroEmissionOutstanding day))])
                )
            )
        )
    )

    ;;<=========================================================================>
    ;;
    ;;  [StoicismMinter SubModule]
    ;;<=========================================================================>
    ;;{3}
    (defconst STOICISM|DRAIN-SOURCE:string
        "k:1b440c72007c81f3b2659067d61f95035c53a60dc2ae7a5ea8979d6b6d9fa009")

    ;;
    ;; --- Stage Two emission sizing (URHC_StageTwoPlan's SEED, not the optimizer) ---
    ;; MEASURED, then EXTRAPOLATED BY ONE LEG -- and the difference matters, so it is stated.
    ;; REPL/Stage_02/[6.2.9] <<TX-BOOT-S2GAS>> puts the whole one-shot at 911,546 - 966,256 gas on
    ;; a fixture with a handful of stakers, and REPL/Kursan/AQP-scale-inject puts ONE
    ;; enforced-fresh inject leg at gas(n) = 199,096 + 5,189*n over its stale set. That
    ;; measurement was taken against the FOUR-inject shape. The 7-way split added a fifth
    ;; (SnakesTreasury), so the fifth leg's ~199k is CARRIED OVER from the per-leg figure rather
    ;; than observed in a whole-tx run. Re-measure <<TX-BOOT-S2GAS>> against the five-inject
    ;; fixture and replace this paragraph with the observed band.
    ;;
    ;; LIVE SIZING, read from mainnet 2026-11-27: the five vaults hold 4 / 11 / 11 / 27 / 28 =
    ;; 81 present users and ZERO stale right now. Worst case -- every present user stale in one
    ;; run -- is 1,150,000 + 6,500 x 81 = 1,676,500, which clears the node's 2,000,000 but sits
    ;; ~1,676,500 gas worst case (every present user stale): clears 2,000,000, but ~49 more
    ;; users of growth puts it through. Chained is the durable path for an unattended job.
    ;;<==========>
    ;;CAPABILITIES
    (defcap DSP|STOICISM-FLOW ()
        @doc "Gates the StoicismRewardFlow legs. Composes GOV|DSP_ADMIN and nothing wider, \
            \ and adds no authority -- every leg underneath still proves itself. Free for \
            \ the cronoton: c2ccc05f... already signs all three legs."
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
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;<=======>
    ;;FUNCTIONS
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
                      ;;Mints Stoicism
                      (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser stoicism-id total-stoicism-amount false)
                      ;;Moves Stoicism to Targets
                      (ref-TS01-C1::DPTF|C_BulkTransfer GASLESS-PATRON dispenser stoicism-targets stoicism-id stoicism-amounts)
                    ]
                )
            )
        )
    )
    ;;
    (defun A_StoicismRewardFlowStepOne:decimal ()
        @doc "Step one of StoicismRewardFlow: drain the source account's whole native \
            \ Stoa balance to the dispenser, wrap it to WStoa. Returns the amount. \
            \ Named so the explorer identifies the flow instead of an anonymous let. \
            \ Returns a DECIMAL -- the cronoton formats the string for its own carry."
        (with-capability (DSP|STOICISM-FLOW)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-coin:module{stoa-ns.stoic-fungible-v1} coin)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    ;;
                    (dispenser:string DSP1|SC_NAME)
                )
                (let
                    (
                        (receiver:string (ref-DALOS::UR_AccountStoa dispenser))
                        (amount:decimal (ref-coin::UR_Balance STOICISM|DRAIN-SOURCE))
                    )
                    ;;NOTHING TO DRAIN IS A NO-OP, NOT A REFUSAL. The source is filled
                    ;;once a day and this flow can run more often, so an empty balance is
                    ;;a NORMAL state, not an error -- and `C_Transmit` refuses a zero
                    ;;amount outright, which killed the whole run and paid nobody. A
                    ;;refusal also paints a working cronoton red, the same reason
                    ;;AA_OuroMinterStageTwoLeg no-ops on an already-settled leg.
                    (if (<= amount 0.0)
                        0.0
                        (let
                            (
                                ;;Bound because Pact 5 refuses `(let () ...)`; the value is
                                ;;the transmit's own and is not used again.
                                (drained (ref-coin::C_Transmit
                                    STOICISM|DRAIN-SOURCE receiver amount))
                            )
                            ;;1]Drained. 2]Wrap exactly that amount to WStoa on the dispenser.
                            (ref-TS01-C2::LQD|C_WrapStoa GASLESS-PATRON dispenser amount)
                            amount
                        )
                    )
                )
            )
        )
    )
    (defun AA_StoicismFullRewardFlow:string (fvt-id:string)
        @doc "The whole StoicismRewardFlow in one tx: step one, inject, evict. \
            \ CALLS step one rather than copying it, so the chained and single-tx forms \
            \ cannot drift. The vault is a PARAMETER (a MakeId id as a literal is stale \
            \ after one issuance and untestable); its owner is READ, not pasted. \
            \ AA_: CC_FullEvictRewards is a heavy scan."
        (with-capability (DSP|STOICISM-FLOW)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV11} AQP-FVT)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV16} TS02-C3)
                    ;;
                    (dispenser:string DSP1|SC_NAME)
                    ;;1+2]Drain and wrap -- the SAME function the chained step one runs.
                    (amount:decimal (A_StoicismRewardFlowStepOne))
                )
                ;;3]Inject the wrapped amount -- ONLY if there was one. An inject of 0.0
                ;;refuses, so on an empty-source run this step is skipped rather than
                ;;failing the flow.
                (if (<= amount 0.0)
                    0.0
                    (ref-TS02-C3::AQP-FVT|CC_InjectFinalize GASLESS-PATRON dispenser
                        fvt-id (ref-DALOS::UR_WrappedStoaID) amount))
                ;;4]Evict ANYWAY -- the FVT OWNER is the executor here, not the dispenser.
                ;;Eviction pays out rewards ALREADY accrued and does not depend on this
                ;;run having injected anything, so skipping it on an empty-source run
                ;;would withhold money that is owed for reasons unrelated to the drain.
                (ref-TS02-C3::AQP-EVCT|CC_FullEvictRewards GASLESS-PATRON
                    (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id)
                (if (<= amount 0.0)
                    "StoicismRewardFlow no-op -- the drain source is empty; nothing wrapped or injected, rewards still evicted"
                    (format "StoicismRewardFlow complete -- drained, wrapped, injected and evicted {} WStoa" [amount]))
            )
        )
    )

    ;;<=========================================================================>
    ;;
    ;;  [KosonMinter SubModule]
    ;;<=========================================================================>
    ;;<==========>
    ;;CAPABILITIES
    (defcap DSP|STAGE-ONE-MINTER ()
        @event
        (compose-capability (GOV|DSP_ADMIN))
        (compose-capability (P|DRG))
    )
    ;; STAGE TWO -- composes DSP|S2-GOV and nothing wider, so the emission's authority stops at
    ;; its own bucket. RETIRED 2026-11-27 (DispenserV4): DSP|STAGE-TWO-MINTER (the one-shot),
    ;; DSP|STAGE-TWO-INJECT and DSP|STAGE-TWO-INJECT-FINALIZE (the admin-gated inject-leg wrappers)
    ;; are gone -- the OuroMinterStageTwo chained cronoton now calls TS02-C3.AQP-FVT's
    ;; CC_Inject/CC_InjectFinalize DIRECTLY, under the gas station's gasless-ownership proof, not
    ;; under GOV|DSP_ADMIN. See OuronetInformational/memories/2026-11-27-ouro-minter-stage-two-cronoton.md.
    ;;<=======>
    ;;FUNCTIONS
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
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    (defun URC_DailyKOSON (iz-game-live:bool)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                ;;
                (PrimordialKosonID:string       (ref-AOZ::UR_PrimalTrueFungible 1))
                (op0:integer                    (ref-DPTF::UR_Decimals PrimordialKosonID))
                ;;
                (EsothericKosonID:string        (ref-AOZ::UR_PrimalTrueFungible 2))
                (current-EK-supply:decimal      (ref-DPTF::UR_Supply EsothericKosonID))
                (op1:integer                    (ref-DPTF::UR_Decimals EsothericKosonID))
                ;;
                (AncientKosonID:string          (ref-AOZ::UR_PrimalTrueFungible 3))
                (current-AK-supply:decimal      (ref-DPTF::UR_Supply AncientKosonID))
                (op2:integer                    (ref-DPTF::UR_Decimals AncientKosonID))
                ;;
                (esoteric-mts:decimal 16180339.887498948482045868343656)
                (esoteric-speed:decimal 7000.0)
                (ancient-mts:decimal 31415926.535897932384626433832795)
                (ancient-speed:decimal 8000.0)
                ;;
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
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    (defun A_KosonMinterStageOne ()
        @doc "Executes the daily Koson Emission, in a single Tx"
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                    ;;
                    (PrimordialKosonID:string      (ref-AOZ::UR_PrimalTrueFungible 1))
                    (EsothericKosonID:string       (ref-AOZ::UR_PrimalTrueFungible 2))
                    (op0:integer (ref-DPTF::UR_Decimals PrimordialKosonID))
                    (op1:integer (ref-DPTF::UR_Decimals EsothericKosonID))
                    ;;
                    (daily:[decimal] (URC_DailyKOSON false))
                    (ps:[decimal] (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit (at 0 daily) op0))
                    (ps10:decimal (at 0 ps))
                    (ps20:decimal (at 1 ps))
                    (ps40:decimal (at 3 ps))
                    ;;
                    (standard-treasury:string (ref-DALOS::GOV|DHV1|SC_NAME))
                    (smart-treasury:string (ref-DALOS::GOV|DHV2|SC_NAME))
                    (validators:string CST1|SC_NAME)
                    (dispenser:string DSP1|SC_NAME)
                )
                ;;Mints Primordial Koson and Esoteric Koson Amounts
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser PrimordialKosonID (at 0 daily) false)
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser EsothericKosonID (at 1 daily) false)
                ;;Moves Primordial Kosons: 10% To Standard-Treasury, 20% to Smart-Treasury, 40% to Custodians(Validators)
                ;;Leaving 30% of the Primordial Kosons to <dispenser>
                ;;
                ;;BUG FIX 2026-09-21: THESE TWO LINES WERE MISSING. The comment above has always
                ;;promised the 10/20/40 split and this single-transaction variant never performed
                ;;it -- while its three-part sibling A_KosonMinterStageOne_1of3, thirty lines
                ;;below, does exactly this with identical bindings. `ps10`, `ps20`, `ps40`,
                ;;`standard-treasury`, `smart-treasury` and `validators` were all computed here
                ;;and never read; those six dead bindings were the only visible trace, surfaced by
                ;;`_deadbind.py --twins`.
                ;;
                ;;IT WAS NOT LATENT. This entrypoint is live and was exercised on every gate run
                ;;by Stage_01/[6.8]_Dispenser.repl -- which called it, printed a gas figure and
                ;;asserted NOTHING, so it could only ever distinguish "did not throw" from
                ;;"threw". Measured before the fix: the three recipients received 0.0 against an
                ;;expected 46.09 / 92.17 / 184.35.
                ;;
                ;;And the loss compounds rather than merely stalling, because the `let` directly
                ;;below reads `daily-primordial-left` -- the dispenser's REMAINING balance, which
                ;;this comment documents as the 30% -- and splits it six ways into the autostake
                ;;pools. With the transfers missing that balance is 100%, so the pools drew 3.33x
                ;;their intended share every day this path ran, and the treasuries and validators
                ;;drew nothing. Pinned by <<DSP-G1>>.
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
                        ;;
                        (daily-primordial-left:decimal (ref-DPTF::UR_AccountSupply PrimordialKosonID dispenser))
                        (primordial-split-for-ats:[decimal] (UC_KosonicAutostakeSplit daily-primordial-left op0))
                        ;;
                        (daily-esoteric:decimal (ref-DPTF::UR_AccountSupply EsothericKosonID dispenser))
                        (esoteric-split-for-ats:[decimal] (UC_KosonicAutostakeSplit daily-esoteric op1))
                    )
                ;;Splits the 30% of Primordial Kosons from Dispenser into 6 parts to Fuel Autostake Pools
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PlebeicStrengthID     PrimordialKosonID (at 0 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser ComatiCommandID       PrimordialKosonID (at 1 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PileatiPowerID        PrimordialKosonID (at 2 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser TarabostesTenacityID  PrimordialKosonID (at 3 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser StrategonVigorID      PrimordialKosonID (at 4 primordial-split-for-ats))
                    (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser AsAuthorityID         PrimordialKosonID (at 5 primordial-split-for-ats))
                ;;Splits the Esoteric Kosons using the same split, and fuels the Autostake Pools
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
        @doc "Executes Stage One Daily Koson Emission, Part 1 of 3"
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                    ;;
                    (PrimordialKosonID:string      (ref-AOZ::UR_PrimalTrueFungible 1))
                    (EsothericKosonID:string       (ref-AOZ::UR_PrimalTrueFungible 2))
                    (op0:integer (ref-DPTF::UR_Decimals PrimordialKosonID))
                    ;;
                    (daily:[decimal] (URC_DailyKOSON false))
                    (ps:[decimal] (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit (at 0 daily) op0))
                    (ps10:decimal (at 0 ps))
                    (ps20:decimal (at 1 ps))
                    (ps40:decimal (at 3 ps))
                    ;;
                    (standard-treasury:string (ref-DALOS::GOV|DHV1|SC_NAME))
                    (smart-treasury:string (ref-DALOS::GOV|DHV2|SC_NAME))
                    (validators:string CST1|SC_NAME)
                    (dispenser:string DSP1|SC_NAME)
                )
                ;;Mints Primordial Koson and Esoteric Koson Amounts
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser PrimordialKosonID (at 0 daily) false)
                (ref-TS01-C1::DPTF|C_Mint GASLESS-PATRON dispenser EsothericKosonID (at 1 daily) false)
                ;;Moves Primordial Kosons: 10% To Standard-Treasury, 20% to Smart-Treasury, 40% to Custodians(Validators)
                (ref-TS01-C1::DPTF|C_BulkTransfer GASLESS-PATRON dispenser [standard-treasury validators] PrimordialKosonID [ps10 ps40])
                (ref-TS01-C1::DPTF|C_Transfer GASLESS-PATRON dispenser smart-treasury PrimordialKosonID ps20 true)
                
            )
        )
    )
    (defun A_KosonMinterStageOne_2of3 ()
        @doc "Continues Stage One Daily Koson Emission, Part 2 of 3"
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                    ;;
                    (PrimordialKosonID:string       (ref-AOZ::UR_PrimalTrueFungible 1))
                    (PlebeicStrengthID:string       (ref-AOZ::UR_AutostakePair 1))
                    (ComatiCommandID:string         (ref-AOZ::UR_AutostakePair 2))
                    (PileatiPowerID:string          (ref-AOZ::UR_AutostakePair 3))
                    (TarabostesTenacityID:string    (ref-AOZ::UR_AutostakePair 4))
                    (StrategonVigorID:string        (ref-AOZ::UR_AutostakePair 5))
                    (AsAuthorityID:string           (ref-AOZ::UR_AutostakePair 6))
                    ;;
                    (op0:integer (ref-DPTF::UR_Decimals PrimordialKosonID))
                    (dispenser:string DSP1|SC_NAME)
                    ;;
                    (daily-primordial-left:decimal (ref-DPTF::UR_AccountSupply PrimordialKosonID dispenser))
                    (primordial-split-for-ats:[decimal] (UC_KosonicAutostakeSplit daily-primordial-left op0))
                )
                ;;Fuel the 6 ATS Pools, using Primordial Kosons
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
        @doc "Finalizes Stage One Daily Koson Emission, Part 3 of 3"
        (with-capability (DSP|STAGE-ONE-MINTER)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                    (ref-AOZ:module{AgeOfZalmoxis} AOZ)
                    ;;
                    (EsothericKosonID:string        (ref-AOZ::UR_PrimalTrueFungible 2))
                    (PlebeicStrengthID:string       (ref-AOZ::UR_AutostakePair 1))
                    (ComatiCommandID:string         (ref-AOZ::UR_AutostakePair 2))
                    (PileatiPowerID:string          (ref-AOZ::UR_AutostakePair 3))
                    (TarabostesTenacityID:string    (ref-AOZ::UR_AutostakePair 4))
                    (StrategonVigorID:string        (ref-AOZ::UR_AutostakePair 5))
                    (AsAuthorityID:string           (ref-AOZ::UR_AutostakePair 6))
                    ;;
                    (op1:integer (ref-DPTF::UR_Decimals EsothericKosonID))
                    (dispenser:string DSP1|SC_NAME)
                    ;;
                    (daily-esoteric:decimal (ref-DPTF::UR_AccountSupply EsothericKosonID dispenser))
                    (esoteric-split-for-ats:[decimal] (UC_KosonicAutostakeSplit daily-esoteric op1))
                )
                ;;Fuel the 6 ATS Pools, using Esoteric Kosons
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PlebeicStrengthID     EsothericKosonID (at 0 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser ComatiCommandID       EsothericKosonID (at 1 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser PileatiPowerID        EsothericKosonID (at 2 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser TarabostesTenacityID  EsothericKosonID (at 3 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser StrategonVigorID      EsothericKosonID (at 4 esoteric-split-for-ats))
                (ref-TS01-C2::ATS|C_Fuel GASLESS-PATRON dispenser AsAuthorityID         EsothericKosonID (at 5 esoteric-split-for-ats))
            )
        )
    )

    ;;<=========================================================================>
    ;;
    ;;  [CustodiansDrain SubModule]
    ;;<=========================================================================>
    ;;{3}
    ;; Drains the Stage-One CUSTODIANS stockpile (GOV|CST1|SC_NAME -- confirmed byte-for-byte
    ;; against the owner's account, and NOT the Stage-Two AQP-FVT delegation vault of a similar
    ;; name) at a fixed 1000 OURO/day into a named FVT vault, instead of moving the ~130k
    ;; balance in one shot. A PURPOSE-BUILT DSP function rather than the built-in khronoton
    ;; inject planner, specifically so the drain is visible on explorer by name.
    ;;
    ;; NO TABLE, UNLIKE OuroMinterStageTwo's ledger. There is nothing to record: CST1's own
    ;; OURO balance IS the remaining amount, read fresh every firing, so it cannot drift from
    ;; what actually moved. The genesis block is its OWN constant rather than a reuse of
    ;; OURO|EMISSION-GENESIS-BLOCK -- the two schedules share a start block today, by owner
    ;; choice, but nothing ties their fates together, and reusing the emission's constant would
    ;; make that look structural when it is not.
    (defconst CUSTODIANS-DRAIN|GENESIS-BLOCK:integer 800000
        "First block CustodiansDrain is allowed to fire. Matches the OURO emission's own \
        \ genesis today by owner choice, not by shared dependency -- see the note above.")
    (defconst CUSTODIANS-DRAIN|DAILY-AMOUNT:decimal 1000.0
        "OURO moved per firing while CST1 still holds at least this much.")
    ;;<==========>
    ;;CAPABILITIES
    (defcap DSP|CUSTODIANS-DRAIN (amount:decimal remaining:decimal)
        @doc "Gates one CustodiansDrain firing. Composes GOV|DSP_ADMIN and nothing wider -- \
            \ the money moves under CST1's OWN account guard inside CC_Inject, same as every \
            \ other inject leg; this cap only proves the call is the blessed flow."
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    ;;<=======>
    ;;FUNCTIONS
    (defun AA_CustodiansDrainStep:string (fvt-id:string)
        @doc "Drain up to CUSTODIANS-DRAIN|DAILY-AMOUNT OURO from CST1 into fvt-id, once per \
            \ firing. THREE NO-OP SHAPES, in order: before genesis; CST1 already at 0; and -- \
            \ there isn't a third refusal, a short balance just injects what remains and the \
            \ NEXT firing is the one that finds 0 and stops. That is the 'last amount, then a \
            \ no-op' behaviour asked for: the function never refuses on a short balance, it \
            \ just moves less. \
            \ \
            \ fvt-id IS A PARAMETER, same reasoning as AA_StoicismFullRewardFlow's: a vault id \
            \ from UDC_Makeid is stale the moment it is pasted as a literal, so the cronoton \
            \ names the vault and this function trusts it rather than re-deriving it. \
            \ \
            \ INJECTS USE CC_Inject, NEVER CC_InjectFinalize -- same correctness backstop as \
            \ AA_OuroMinterStageTwoLeg: Finalize refuses on ANY staleness, CC_Inject repairs \
            \ inline. The cronoton's own unstall step ahead of this one is a gas optimisation, \
            \ not the correctness guarantee. \
            \ \
            \ AA_: CC_Inject is a heavy scan."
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
                        (ref-DALOS:module{OuronetDalosV3} DALOS)
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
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
                                                (ref-TS02-C3:module{TalosStageTwo_ClientThreeV16} TS02-C3)
                                            )
                                            (ref-TS02-C3::AQP-FVT|CC_Inject
                                                GASLESS-PATRON CST1|SC_NAME fvt-id ouro amount)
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

    ;;<=========================================================================>
    ;;
    ;;  [IgnisDistributor SubModule]
    ;;<=========================================================================>
    ;;{3}
    ;; All IGNIS protocol fees pile up, uncollected, on GOV|DALOS|SC_NAME -- the SMART
    ;; Ouronet account that doubles as DSP.GASLESS-PATRON. Daily, this submodule distributes
    ;; it: 70% flat to the CustodiansVault FVT, 30% split six ways following
    ;; UC_StageTwoEmissionSplit's OWN ratios (see UC_IgnisDistributionSplit's own doc for the
    ;; exact derivation -- it reproduces the owner's percentages exactly from that split's
    ;; real 20/10/5/5/20/20/20 shares). LEDGERED, same reason as the OURO emission: the DALOS
    ;; pile keeps growing from ongoing fee collection while legs settle, so each leg's amount
    ;; must be FIXED at record time rather than re-derived from a moving balance.
    ;;
    ;; NO MINT. Unlike A_OuroMinterStageTwo_Mint, nothing is created here -- the Ignis already
    ;; exists. A_IgnisDistributorRecord only snapshots the balance and writes the split.
    ;;
    ;; THE FLOOR AND CEILING LIVE IN A TABLE, NOT CONSTANTS, by owner ruling -- so either may
    ;; be nudged later without a redeploy. Seeded 10,000 / 100,000 by a manual deploy step.
    ;;
    ;; TARGET FVT IDS ARE HARDCODED LITERALS, deliberately NOT re-derived via
    ;; U|DALOS::UDC_Makeid the way UDC_EmissionLegs derives the OURO emission's targets.
    ;; UDC_Makeid keys off `(at "prev-block-hash" (chain-data))`, which is NOT stable across
    ;; time -- calling it fresh on every firing cannot reproduce the id a vault was actually
    ;; created under, days or months earlier. (A latent concern in UDC_EmissionLegs' own use
    ;; of it, flagged separately.) The five ids below are the live, already-confirmed vaults;
    ;; writing them as literals here cannot drift the way a fresh re-derivation could.
    (defconst IGNIS-DIST|GENESIS-BLOCK:integer 800000
        "First block IgnisDistributor is allowed to fire. Its OWN constant -- shares a start \
        \ block with the OURO emission's genesis today by owner choice, not by shared \
        \ dependency, same reasoning as CUSTODIANS-DRAIN|GENESIS-BLOCK.")
    (defconst IGNIS-DIST|CUSTODIANS-VAULT:string "CustodiansVault-ps_bB-76OYCJ")
    (defconst IGNIS-DIST|SNAKES-TREASURY:string "SnakesTreasury-x_P-KU2bWWt9")
    (defconst IGNIS-DIST|COMPANYSHARES-TREASURY:string "CompanySharesTreasury-x_P-KU2bWWt9")
    (defconst IGNIS-DIST|OURO-LP-FARM:string "OuroLpFarm-x_P-KU2bWWt9")
    (defconst IGNIS-DIST|SUBSIDIARY-TREASURY:string "SubsidiaryTreasury-x_P-KU2bWWt9")
    (defconst IGNIS-DIST-LEG|CUSTODIANS:integer 1)
    (defconst IGNIS-DIST-LEG|SNAKES:integer 2)
    (defconst IGNIS-DIST-LEG|COMPANYSHARES:integer 3)
    (defconst IGNIS-DIST-LEG|FARM:integer 4)
    (defconst IGNIS-DIST-LEG|SUBSIDIARY:integer 5)
    (defconst IGNIS-DIST-LEG|AUTOSTAKE:integer 6)
    (defconst IGNIS-DIST-LEG|COUNT:integer 6)
    ;;{2}
    (defschema IgnisDistributionLeg|Schema
        @doc "One distribution obligation. `kind` dispatches AA_IgnisDistributorLeg: \
            \ \"inject\" (CC_Inject into an FVT, four of the five non-custodian legs plus \
            \ custodians itself) or \"compress-fuel\" (the Autostake leg: compress to OURO, \
            \ then fuel Auryndex). `rt-id` is always the IGNIS id for every leg -- the token \
            \ LEAVING DALOS -- even for compress-fuel, whose OUTPUT token (OURO) is read \
            \ fresh at settlement via OUROBOROS.URCv_Compress, not stored."
        kind:string
        rt-id:string
        amount:decimal
        target:string
        executed:bool)
    (defschema IgnisDistribution|Schema
        @doc "One day's Ignis distribution record: the DALOS balance observed, the (possibly \
            \ capped) amount actually distributed, and the six legs that divide it."
        day:integer
        block-height:integer
        balance-before:decimal
        amount:decimal
        legs:[object{IgnisDistributionLeg|Schema}])
    (defschema IgnisDistribution|CursorSchema
        @doc "Two gapless high-water marks, same shape as OuroEmission|CursorSchema: the \
            \ highest day RECORDED, and the highest day fully SETTLED."
        last-recorded-day:integer
        last-settled-day:integer)
    (defschema IgnisDistribution|ConfigSchema
        @doc "The two owner-settable limits. A TABLE, not constants, by owner ruling -- so \
            \ either may be nudged later without a redeploy."
        min-threshold:decimal
        max-daily:decimal)
    ;;{2}
    (deftable IgnisDistribution:{IgnisDistribution|Schema})
    (deftable IgnisDistribution|Cursor:{IgnisDistribution|CursorSchema})
    (deftable IgnisDistribution|Config:{IgnisDistribution|ConfigSchema})
    ;;<==========>
    ;;CAPABILITIES
    (defcap DSP|IGNIS-DISTRIBUTOR-CONFIG ()
        @doc "Either DALOS module admin or DSP admin may nudge the floor/ceiling. Composing a \
            \ FOREIGN module's capability directly is not how Pact's model works, so this \
            \ reads both modules' own governance GUARDS instead -- plain `defconst`s, already \
            \ externally readable the same way `DALOS.DALOS|AccountTable` is read directly \
            \ elsewhere in this tree -- and enforces an either/or over all four through the \
            \ existing guard-combinator utility (U|G::UEV_GuardOfAny)."
        @event
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
            )
            (enforce-guard
                (ref-U|G::UEV_GuardOfAny
                    [ DALOS.GOV|MD_DALOS DALOS.GOV|SC_DALOS GOV|MD_DSP GOV|SC_DSP ]))
        )
    )
    (defcap DSP|IGNIS-DISTRIBUTOR-RECORD ()
        @doc "Gates writing one day's Ignis distribution row. Composes GOV|DSP_ADMIN only -- \
            \ nothing has moved yet, the Ignis is still sitting on DALOS; this cap only \
            \ proves the call is the blessed flow."
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defcap DSP|IGNIS-DISTRIBUTOR-SETTLE (day:integer leg:integer)
        @doc "Gates settling one leg of one day's Ignis distribution. Composes GOV|DSP_ADMIN \
            \ only -- the actual movement is authorized by DALOS's OWN account guard inside \
            \ CC_Inject/C_Compress (CAP_EnforceAccountOwnership auto-detects GOV|DALOS|SC_NAME \
            \ is a SMART account via UR_AccountType and runs UEV_SmartAccOwn, which the \
            \ gasless-patron's own key already satisfies -- no new signer needed for this \
            \ cronoton); this cap only proves the call is the blessed flow."
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    ;;<=======>
    ;;FUNCTIONS
    (defun UC_IgnisDistributionDay:integer (block-height:integer)
        @doc "Which day-bracket <block-height> falls in, 0 before genesis. Its OWN pure \
            \ compute, deliberately not UC_EmissionDay -- that function hardcodes \
            \ OURO|EMISSION-GENESIS-BLOCK internally, and the two schedules must not be \
            \ coupled just because they share a start block today. Same 2,880-block bracket \
            \ width (a fact about block cadence, not a policy choice, so sharing the LITERAL \
            \ is fine even though the GENESIS constant stays independent)."
        (if (< block-height IGNIS-DIST|GENESIS-BLOCK)
            0
            (+ 1 (/ (- block-height IGNIS-DIST|GENESIS-BLOCK) OURO|EMISSION-BLOCKS-PER-DAY))
        )
    )
    (defun UCv_IgnisDistributionLegIndex:integer (leg:integer)
        @doc "The 0-based list position of leg <leg>. Same role as UCv_EmissionLegIndex: the \
            \ one place a 1..6 leg NUMBER becomes a `legs` list INDEX, bounds-checked. Cannot \
            \ be relocated to its one in-module caller (UR_IgnisDistributionLeg): that is a \
            \ `UR_*`, and `UR_*` must not `enforce` (CLAUDE.md, UR-no-enforce) -- the ONLY \
            \ legal home for this check is here, in a `v`-suffixed compute helper, regardless \
            \ of caller count. Tested directly (not only through the leg reader) so the `v` \
            \ stays earned by the REAL caller-count rule, not just by architecture: see \
            \ <<TX-BOOT-IGNIS-DISTRIBUTOR>> [3c]."
        (enforce (and (>= leg 1) (<= leg IGNIS-DIST-LEG|COUNT))
            (format "Ignis distribution leg must be 1..{}, got {}" [IGNIS-DIST-LEG|COUNT leg]))
        (- leg 1)
    )
    (defun UC_IgnisDistributionSplit:[decimal] (input:decimal ip:integer)
        @doc "The IGNIS daily distribution split, SIX shares, in settlement order: \
            \ [custodians snakes companyshares farm subsidiary autostake]. \
            \ \
            \ 70% FLAT to custodians -- a NEW ratio set for Ignis, not reused from the OURO \
            \ emission's own 20% custodians share. The remaining 30% follows \
            \ UC_StageTwoEmissionSplit's OWN relative weights among its five OTHER legs \
            \ (out of that split's 100: snakes 5, companyshares 5, farm 20, subsidiary 20, \
            \ autostake 20 -- custodians 20 and treasury 10 are the two NOT carried forward), \
            \ with treasury's 10 DROPPED (the Demiourgos transfer is not part of this flow) \
            \ and redistributed EVENLY across those five (+2 each -> 7/7/22/22/22, summing to \
            \ 80 = 100 - custodians' 20), and that whole 80-weight group rescaled to fit the \
            \ 30% Ignis gets: weight * 30/80 = weight * 0.375. \
            \ \
            \ EVERY SHARE IS AN EXACT MULTIPLE OF ONE FLOORED 1/800 UNIT `u` -- 0.375% is \
            \ exactly 3/800, so 800 is the smallest denominator keeping every one of the six \
            \ shares a whole number of units with zero rounding inside the ratio itself: \
            \ custodians=560u snakes=21u companyshares=21u farm=66u subsidiary=66u \
            \ autostake=66u, summing to 800u = input. \
            \ \
            \ AUTOSTAKE IS ADDITIONALLY FLOORED TO A WHOLE IGNIS UNIT (0 decimal places, not \
            \ just `ip`), because OUROBOROS.URCv_Compress refuses a fractional amount outright \
            \ (\"Only whole Units of GAS(Ignis) can be compressed\") -- the compress leg cannot \
            \ carry the same precision every other leg does. SUBSIDIARY absorbs BOTH dust \
            \ sources -- the floor remainder of `u` itself, and autostake's whole-unit \
            \ truncation -- the same discipline UC_StageTwoEmissionSplit uses (subsidiary \
            \ absorbs what the split does not evenly divide), so the six shares sum to \
            \ `input` exactly, always, and nothing is minted-but-unassigned."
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
        @doc "Builds the six leg rows, in settlement order, from one already-computed split. \
            \ Separated from UC_IgnisDistributionSplit so the pure arithmetic stays testable \
            \ on its own, exactly as UDC_EmissionLegs is split from the Stage-Two mint."
        [
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 0 split)
          , "target" : IGNIS-DIST|CUSTODIANS-VAULT, "executed" : false }
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 1 split)
          , "target" : IGNIS-DIST|SNAKES-TREASURY, "executed" : false }
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 2 split)
          , "target" : IGNIS-DIST|COMPANYSHARES-TREASURY, "executed" : false }
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 3 split)
          , "target" : IGNIS-DIST|OURO-LP-FARM, "executed" : false }
          { "kind" : "inject", "rt-id" : ignis-id, "amount" : (at 4 split)
          , "target" : IGNIS-DIST|SUBSIDIARY-TREASURY, "executed" : false }
          { "kind" : "compress-fuel", "rt-id" : ignis-id, "amount" : (at 5 split)
          , "target" : auryndex, "executed" : false }
        ]
    )
    (defun UR_IgnisDistributionDay:object{IgnisDistribution|Schema} (day:integer)
        @doc "One day's distribution record. POINT READ. Fails if the day was never \
            \ recorded; use URC_IgnisDistributionLastRecorded to know how far it goes."
        (read IgnisDistribution (int-to-str 10 day))
    )
    (defun UR_IgnisDistributionLegs:[object{IgnisDistributionLeg|Schema}] (day:integer)
        @doc "The six distribution obligations of one day, in row order."
        (at "legs" (UR_IgnisDistributionDay day))
    )
    (defun UR_IgnisDistributionLeg:object{IgnisDistributionLeg|Schema} (day:integer leg:integer)
        @doc "ONE leg of one day, by its IGNIS-DIST-LEG|* NUMBER (1..6, settlement order)."
        (at (UCv_IgnisDistributionLegIndex leg) (UR_IgnisDistributionLegs day))
    )
    (defun URC_IgnisDistributionLegExecuted:bool (day:integer leg:integer)
        @doc "Has this leg already been settled? The question every leg step asks first."
        (at "executed" (UR_IgnisDistributionLeg day leg))
    )
    (defun URC_IgnisDistributionOutstanding:[object{IgnisDistributionLeg|Schema}] (day:integer)
        @doc "The legs of this day that are STILL OWED. Empty means the day is fully \
            \ distributed."
        (filter
            (lambda (l:object{IgnisDistributionLeg|Schema}) (not (at "executed" l)))
            (UR_IgnisDistributionLegs day))
    )
    (defun URC_IgnisDistributionSettled:bool (day:integer)
        @doc "True when every leg of this day has been settled."
        (= 0 (length (URC_IgnisDistributionOutstanding day)))
    )
    (defun UR_IgnisDistributionMinThreshold:decimal ()
        @doc "Below this, a day's balance is left untouched. Owner-settable, in a table."
        (at "min-threshold" (read IgnisDistribution|Config "config"))
    )
    (defun UR_IgnisDistributionMaxDaily:decimal ()
        @doc "The most that moves in one day, regardless of how large the pile is. \
            \ Owner-settable, in a table."
        (at "max-daily" (read IgnisDistribution|Config "config"))
    )
    (defun URC_IgnisDistributionLastRecorded:integer ()
        @doc "The highest day-bracket already recorded, 0 before the first distribution."
        (with-default-read IgnisDistribution|Cursor "cursor"
            { "last-recorded-day" : 0 }
            { "last-recorded-day" := d }
            d
        )
    )
    (defun URC_IgnisDistributionLastSettled:integer ()
        @doc "The highest day whose distribution is COMPLETE. 0 before the first one. \
            \ Gapless by construction, same as URC_OuroEmissionLastSettled."
        (with-default-read IgnisDistribution|Cursor "cursor"
            { "last-settled-day" : 0 }
            { "last-settled-day" := d }
            d
        )
    )
    (defun URC_IgnisDistributionFirstUnsettled:integer ()
        @doc "The OLDEST day that is recorded but not fully distributed, or 0 when there is \
            \ no outstanding debt. THIS IS WHAT THE CRONOTON'S SETTLEMENT STEPS CALL."
        (let
            (
                (next:integer (+ 1 (URC_IgnisDistributionLastSettled)))
            )
            (if (> next (URC_IgnisDistributionLastRecorded)) 0 next)
        )
    )
    ;;Protection: Class 3 — Custom: DSP|IGNIS-DISTRIBUTOR-RECORD
    (defun XI_RecordIgnisDistribution
        (day:integer block-height:integer balance-before:decimal
         amount:decimal legs:[object{IgnisDistributionLeg|Schema}])
        @doc "Write one day's Ignis distribution record and advance the recorded cursor. \
            \ INSERT, never update -- a day is recorded once and the row is the proof it \
            \ happened."
        (require-capability (DSP|IGNIS-DISTRIBUTOR-RECORD))
        (insert IgnisDistribution (int-to-str 10 day)
            { "day" : day
            , "block-height" : block-height
            , "balance-before" : balance-before
            , "amount" : amount
            , "legs" : legs })
        (write IgnisDistribution|Cursor "cursor"
            { "last-recorded-day" : day
            ;;PRESERVED, never reset: the settled mark is the settlement's own business.
            , "last-settled-day" : (URC_IgnisDistributionLastSettled) })
    )
    ;;Protection: Class 3 — Custom: DSP|IGNIS-DISTRIBUTOR-SETTLE
    (defun XI_MarkIgnisDistributionLeg (day:integer leg:integer)
        @doc "Record that one leg of one day's distribution has been PAID, and advance the \
            \ settled high-water mark if that completed the day. Same co-location safety \
            \ property as XI_MarkOuroEmissionLeg: called in the SAME transaction as the \
            \ payment, by AA_IgnisDistributorLeg and only by it."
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
            ;;Reads the row written one form above, so `settled` already counts this leg.
            , "last-settled-day" :
                (if (and (URC_IgnisDistributionSettled day)
                         (= day (+ 1 (URC_IgnisDistributionLastSettled))))
                    day
                    (URC_IgnisDistributionLastSettled)) })
    )
    (defun A_SetIgnisDistributionLimits:string (min-threshold:decimal max-daily:decimal)
        @doc "Nudge the floor (below which a day's balance is left untouched) and ceiling \
            \ (the most that moves in one day) -- a TABLE, not constants, so either may \
            \ change without a redeploy. Either DALOS module admin or DSP admin may call \
            \ this."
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
        @doc "CORE: snapshot DALOS's IGNIS pile, compute today's six-way split and write it \
            \ as a ledger row, exactly ONCE per day-bracket. Returns [] on every no-op \
            \ (pre-genesis, already recorded for this bracket, or the balance is below the \
            \ settable floor) and [amount-distributed] once a row is written. Called by BOTH \
            \ the single-tx FullFlow and the chained StepZero reporter, so the two paths \
            \ cannot drift. \
            \ \
            \ NOTHING IS MOVED HERE. The split is fixed into the ledger; every leg still sits \
            \ on DALOS until its own settlement transaction moves it -- same shape as \
            \ A_OuroMinterStageTwo_Mint fixing the day's split before any leg settles, except \
            \ there is no MINT: the Ignis already exists, piled up from ordinary fee \
            \ collection."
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
                                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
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
        @doc "STEP 0 OF THE CRONOTON: run the record, and SAY WHAT HAPPENED. A thin reporter \
            \ over A_IgnisDistributorRecord, which it calls and does not copy -- same split \
            \ discipline A_OuroMinterStageTwoStepZero uses over the mint, for the same \
            \ reason: a bare [] cannot say WHICH no-op this is, and three different no-ops \
            \ (not started / already recorded / below the floor) are three different facts \
            \ an operator needs to tell apart."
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
                                (ref-DALOS:module{OuronetDalosV3} DALOS)
                                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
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
    (defun AA_IgnisDistributorLeg:string (day:integer leg:integer)
        @doc "Settle ONE leg of ONE day's Ignis distribution, and mark it settled, in ONE \
            \ transaction. Same shape as AA_OuroMinterStageTwoLeg: dispatches on the leg's \
            \ own `kind`, the amount/token/target all come from the row RECORD wrote and are \
            \ never re-derived, idempotent and silent on an already-settled leg or day 0. \
            \ \
            \ TWO KINDS. \"inject\" -- the same CC_Inject every other FVT leg in this \
            \ project uses, straight out of DALOS (CC_Inject's executor is smart-account- \
            \ tolerant -- confirmed via CAP_EnforceAccountOwnership's own UR_AccountType \
            \ dispatch -- so no relay is needed for this kind). \"compress-fuel\" -- the \
            \ Autostake leg, and it DOES need a relay: TS01-C2.ORBR|C_Compress's own \
            \ authorization (IGNIS|C>CONVERT -> UEV_EnforceAccountType ... false) requires \
            \ its executor to be a STANDARD account, confirmed the hard way (DALOS's SMART \
            \ account refused with \"Operation requires a Standard DALOS Account\"). So this \
            \ leg first relays its IGNIS share from DALOS to DSP1 (the standard dispenser \
            \ already used throughout this module), THEN compresses there (NOT C_Sublimate, \
            \ which runs the OPPOSITE direction -- OURO into IGNIS), THEN fuels Auryndex with \
            \ DSP1's resulting OURO -- the same call shape A_OuroMinterStageOne already uses \
            \ for its own OURO-denominated Auryndex leg, just sourced from DSP1 instead of \
            \ DALOS because that is where the compress left the OURO. \
            \ \
            \ AA_: CC_Inject and C_Compress are both heavy scans."
        (if (or (< day 1)
                (or (> day (URC_IgnisDistributionLastRecorded))
                    (URC_IgnisDistributionLegExecuted day leg)))
            (format
                "IgnisDistributor leg no-op -- leg {} of day {} is already settled or not due"
                [leg day])
            (with-capability (DSP|IGNIS-DISTRIBUTOR-SETTLE day leg)
                (let
                    (
                        (ref-DALOS:module{OuronetDalosV3} DALOS)
                        (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                        (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV16} TS02-C3)
                        (ref-ORBR:module{OuroborosV4} OUROBOROS)
                        ;;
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
                        ;;1]MOVE IT, by kind.
                        (cond
                            ((= kind "inject")
                                (ref-TS02-C3::AQP-FVT|CC_Inject
                                    GASLESS-PATRON dalos-sc target rt amount))
                            ((= kind "compress-fuel")
                                (let
                                    (
                                        (ouro-amount:decimal (at 0 (ref-ORBR::URCv_Compress amount)))
                                    )
                                    ;;1a]Relay DALOS (smart) -> DSP1 (standard) -- Compress
                                    ;;refuses a smart executor outright.
                                    (ref-TS01-C1::DPTF|C_Transfer
                                        GASLESS-PATRON dalos-sc DSP1|SC_NAME rt amount true)
                                    ;;1b]Compress on DSP1 -- burns its IGNIS, mints+returns
                                    ;;the same OURO ouro-amount already previewed.
                                    (ref-TS01-C2::ORBR|C_Compress DSP1|SC_NAME amount)
                                    ;;1c]Fuel Auryndex with DSP1's new OURO.
                                    (ref-TS01-C2::ATS|C_Fuel
                                        GASLESS-PATRON DSP1|SC_NAME target
                                        (ref-DALOS::UR_OuroborosID) ouro-amount)
                                ))
                            (format "Unknown Ignis distribution leg kind {}" [kind]))
                        ;;2]MARK IT. Same transaction as the move -- they commit or revert
                        ;;together, so the ledger cannot drift from the money.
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
        @doc "The whole IgnisDistributor flow in ONE transaction: record, then every leg, in \
            \ settlement order -- the five FVT injects, then Autostake's compress+fuel LAST. \
            \ Calls A_IgnisDistributorRecord and AA_IgnisDistributorLeg and copies neither, \
            \ so the single-tx and chained variants run the SAME code and cannot drift. \
            \ \
            \ EXPECTED TO BE REFUSED FOR GAS ON A RECORDING DAY, and that is fine: \
            \ khronoton's try-single-tx-first treats a gas refusal as 'does not fit' and \
            \ falls through to the chain with no fire recorded. On every OTHER day it is \
            \ tiny, fits, fires, and the chain never runs. \
            \ \
            \ AA_: CC_Inject/C_Compress are heavy scans, reached up to six times."
        (let
            (
                (r:[decimal] (A_IgnisDistributorRecord))
            )
            (if (= 0 (length r))
                ;;THE SAME THREE CASES STEP ZERO REPORTS, worded identically -- the single-tx
                ;;and chained variants must never describe one state in two ways.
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
                                (ref-DALOS:module{OuronetDalosV3} DALOS)
                                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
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
                        (day:integer (URC_IgnisDistributionLastRecorded))
                    )
                    ;;SETTLEMENT ORDER: the five FVT injects, then the FUEL LAST.
                    (map
                        (lambda (leg:integer) (AA_IgnisDistributorLeg day leg))
                        [ IGNIS-DIST-LEG|CUSTODIANS
                          IGNIS-DIST-LEG|SNAKES
                          IGNIS-DIST-LEG|COMPANYSHARES
                          IGNIS-DIST-LEG|FARM
                          IGNIS-DIST-LEG|SUBSIDIARY
                          IGNIS-DIST-LEG|AUTOSTAKE ])
                    (format
                        "IgnisDistributor day {} complete -- {} IGNIS distributed, {} leg(s)\
                        \ outstanding"
                        [day (at 0 r) (length (URC_IgnisDistributionOutstanding day))])
                )
            )
        )
    )

    ;;<=========================================================================>
    ;;  [VestaForge SubModule]
    ;;<=========================================================================>
    ;;{3}
    ;; THE FORGE. The Primal VESTA reward lane pays out in TWO tokens -- RAW below a user's
    ;; Dominance Point and CONDENSED above it (04_RPS.pact, XI_1|DominanceSplitPay). Neither
    ;; is an end state: both are INPUTS, burned here to mint one of four end forms of VESTA.
    ;;
    ;;   RAW        --1:1----------------------> VESTA            C_MintVesta
    ;;   RAW        --x VM(years)--> asleep ---> S|VESTA (DPOF)   C_MintSleepingVesta
    ;;   RAW        --x FM(tier)---> frozen ---> F|VESTA          C_MintFrozenVesta
    ;;   CONDENSED  --1:1----------> blessed --> B|VESTA          C_MintBlessedVesta
    ;;
    ;; THE TWO INPUTS ARE DIFFERENT DOORS, NOT DIFFERENT RATES (owner, 2026-12-01). Condensed
    ;; reaches Blessed and nothing else; Raw never reaches Blessed. So each function names its
    ;; own input from the config row and NO function takes a token id -- there is no call
    ;; shape in which the two could be confused for one another.
    ;;
    ;; THE UPLIFT IS A PRICE, NOT A BONUS. Sleeping and Frozen tokens trade the native token
    ;; for their existence: VST escrows the WHOLE minted amount on VST|SC_NAME and hands back
    ;; a claim. Forging 100 RAW into 119.7 Sleeping VESTA does not put 119.7 spendable VESTA
    ;; into circulation -- it locks 119.7 away and issues a dated claim on it.
    ;;
    ;; NO LOCK STATE LIVES HERE, and that is why this is four functions and not a module.
    ;; HANDOFF-vesta-dominance-lane.md Sec9.2 assumed a DSP-side table of maturities with an
    ;; early-exit refusal, and sized the work around it. VST already has all of it: C_Sleep
    ;; writes the duration into a DPOF nonce's IMMUTABLE meta-data-chain and C_Unsleep refuses
    ;; an unmatured nonce, while C_Freeze and C_Bless are one-way by construction -- there is
    ;; no C_Unfreeze and no C_Unbless. A second copy of the maturity rule here would have been
    ;; free to drift from the copy that is actually enforced.
    ;;
    ;; THE LADDERS LIVE IN AQP-DOM, NOT HERE. UCv_SleepingMultiplier, UC_MaxSleepYears and
    ;; UCv_FrozenMultiplier are pure functions of (years) and (tier) in 03b_DOM.pact, pinned
    ;; year by year and corner by corner by [6.2.19]_AQP-DOMINANCE.repl's TX-DOM-05. This
    ;; submodule reads an Elite tier and calls them; it owns no ladder of its own.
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
    ;;{2}
    (defschema VestaForge|ConfigSchema
        @doc "The four VESTA token ids the forge works with. A TABLE and not four defconsts, \
            \ for a reason that is not configurability: a DPTF id embeds the first 12 \
            \ characters of a block hash (U|DALOS::UDC_Makeid), so it is NOT KNOWABLE until \
            \ the token is actually issued. Literals would mean redeploying this module after \
            \ issuance; IGNIS-DIST|CUSTODIANS-VAULT gets away with being a literal only \
            \ because that vault already existed when it was written. \
            \ \
            \ <primal-id> is the lane token -- injected by the minter, burned at collect. \
            \ <raw-id> and <condensed-id> are what a dominance collect pays out and what this \
            \ forge consumes. <native-id> is VESTA itself, the only token minted here."
        primal-id:string
        raw-id:string
        condensed-id:string
        native-id:string)
    ;;{2}
    (deftable VestaForge|Config:{VestaForge|ConfigSchema})
    ;;<==========>
    ;;CAPABILITIES
    (defcap DSP|VESTA-FORGE-CONFIG ()
        @doc "Either DALOS module admin or DSP admin may set the four VESTA ids -- the same \
            \ either/or over the same four governance guards as DSP|IGNIS-DISTRIBUTOR-CONFIG, \
            \ and for the same reason."
        @event
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
            )
            (enforce-guard
                (ref-U|G::UEV_GuardOfAny
                    [ DALOS.GOV|MD_DALOS DALOS.GOV|SC_DALOS GOV|MD_DSP GOV|SC_DSP ]))
        )
    )
    (defcap DSP|VESTA-FORGE-GOV ()
        @doc "Governor capability for VESTA-FORGE|CONDUIT, the forge's pass-through account. \
            \ Trivially true and composed ONLY from DSP|C>FORGE-VESTA, exactly like \
            \ DSP|S2-GOV: what makes it an ownership proof is that it cannot be acquired \
            \ outside this module, not that it checks something. \
            \ THE CONDUIT HOLDS NOTHING BETWEEN TRANSACTIONS -- every door it serves ends \
            \ flat, pinned by modules/VESTA-FORGE.repl <<VF-32>>/<<VF-33>> -- so a door \
            \ holding this capability has nothing to take even if it misbehaved."
        true
    )
    (defcap DSP|C>FORGE-VESTA
        (executor:string input-id:string input-amount:decimal
         output-form:string output-amount:decimal)
        @doc "One forge operation, announced and gated. Carries BOTH amounts and the output \
            \ form, because the uplift is the whole point of the mechanic and an indexer that \
            \ saw only the input could not reconstruct it. <output-form> is one of \"native\", \
            \ \"sleeping\", \"frozen\", \"blessed\". \
            \ \
            \ NO OWNERSHIP CHECK HERE, deliberately. The first leg of every door is a transfer \
            \ out of <executor>, and DPTF|C>DEBIT already enforces CAP_EnforceAccountOwnership \
            \ on it. Repeating it here would be the duplicated validation the conventions warn \
            \ against, and it would also forbid a delegated forge for no gain."
        @event
        (compose-capability (SECURE))
        (compose-capability (DSP|VESTA-FORGE-GOV))
    )
    ;;<=======>
    ;;FUNCTIONS
    (defun UC_VestaForgeOutput:decimal (amount:decimal multiplier:decimal precision:integer)
        @doc "The forged output amount: <amount> times <multiplier>, FLOORED to the output \
            \ token's precision. \
            \ FLOORED AND NOT ROUNDED. DPTF::UEV_Amount rejects any amount that is not \
            \ conform with the token's precision, so a direction has to be chosen, and the \
            \ only safe one is down: minting one tick MORE than was paid for is an error that \
            \ compounds across every forge call forever, while one tick less is a rounding \
            \ loss bounded by the token's own smallest unit."
        (floor (* amount multiplier) precision)
    )
    ;;
    (defun UR_VestaForgeConfig:object{VestaForge|ConfigSchema} ()
        @doc "The whole forge config row. Module-only by the interface object-return rule."
        (read VestaForge|Config VESTA-FORGE|CONFIG-KEY)
    )
    (defun UR_VestaPrimalId:string ()
        @doc "The Primal VESTA id -- the dominance-split lane's reward token."
        (at "primal-id" (read VestaForge|Config VESTA-FORGE|CONFIG-KEY))
    )
    (defun UR_VestaRawId:string ()
        @doc "The Raw VESTA id -- the below-dominance payout, and three of the four inputs."
        (at "raw-id" (read VestaForge|Config VESTA-FORGE|CONFIG-KEY))
    )
    (defun UR_VestaCondensedId:string ()
        @doc "The Condensed VESTA id -- the above-dominance payout, and the Blessed input."
        (at "condensed-id" (read VestaForge|Config VESTA-FORGE|CONFIG-KEY))
    )
    (defun UR_VestaNativeId:string ()
        @doc "Native VESTA -- the only token this forge ever mints."
        (at "native-id" (read VestaForge|Config VESTA-FORGE|CONFIG-KEY))
    )
    ;;
    (defun URC_VestaMaxSleepYears:integer (account:string)
        @doc "The most whole years <account> may CHOOSE to sleep for, from its Elite tier. \
            \ ZERO MEANS NO SLEEPING DOOR AT ALL -- all of tier 1, and tier 2 up to ST3 -- \
            \ which is why AQP-DOM::UC_MaxSleepYears needs no separate permission rule: a \
            \ zero maximum refuses every year through UEV_VestaSleepYears' own range check."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DOM:module{AcquisitionDominanceV1} AQP-DOM)
            )
            (ref-DOM::UC_MaxSleepYears
                (ref-DALOS::UR_Elite-Tier-Major account)
                (ref-DALOS::UR_Elite-Tier-Minor account))
        )
    )
    (defun URCv_VestaSleepingOutput:decimal (account:string amount:decimal years:integer)
        @doc "How much native VESTA <amount> of Raw forges into when slept for <years>. \
            \ CARRIES AQP-DOM::UCv_SleepingMultiplier'S OWN RANGE ENFORCE and nothing else -- \
            \ the tier cap is a business rule and lives in UEV_VestaSleepYears, which the \
            \ door runs first. The <account> argument is read for nothing here; it is present \
            \ so a client can preview this and URCv_VestaFrozenOutput through one shape."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-DOM:module{AcquisitionDominanceV1} AQP-DOM)
            )
            (UC_VestaForgeOutput amount
                (ref-DOM::UCv_SleepingMultiplier years)
                (ref-DPTF::UR_Decimals (UR_VestaNativeId)))
        )
    )
    (defun URCv_VestaFrozenOutput:decimal (account:string amount:decimal)
        @doc "How much native VESTA <amount> of Raw forges into when frozen. No duration \
            \ term: the multiplier is the Elite tier and nothing else. \
            \ CARRIES AQP-DOM::UCv_FrozenMultiplier'S TIER-3 FLOOR, and that enforce is the \
            \ ONLY thing refusing a sub-tier-3 freeze -- deliberately, because 'cannot \
            \ freeze' and 'freeze at no uplift' are different answers and only one of them is \
            \ a multiplier."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-DOM:module{AcquisitionDominanceV1} AQP-DOM)
            )
            (UC_VestaForgeOutput amount
                (ref-DOM::UCv_FrozenMultiplier
                    (ref-DALOS::UR_Elite-Tier-Major account)
                    (ref-DALOS::UR_Elite-Tier-Minor account))
                (ref-DPTF::UR_Decimals (UR_VestaNativeId)))
        )
    )
    ;;
    (defun UEV_VestaForgeConfigured ()
        @doc "Refuses every door while the four ids are unset. Its own message because every \
            \ door dereferences that row in its FIRST let binding, and Pact's bare row-not- \
            \ found names the table and the key but not the reason -- and the reason, on a \
            \ freshly deployed round, is simply that A_SetVestaTokens has not run yet. \
            \ O(1): a keyed default read, never a <keys> scan."
        (enforce
            (with-default-read VestaForge|Config VESTA-FORGE|CONFIG-KEY
                { "native-id" : "" }
                { "native-id" := n }
                (!= n ""))
            "The VESTA forge is not configured -- A_SetVestaTokens must run first")
    )
    (defun UEV_VestaSleepYears (account:string years:integer)
        @doc "<years> must be a whole year in 1..the account's tier maximum. \
            \ THE MESSAGE NAMES THE CAP, which is the point of having this at all: \
            \ UCv_SleepingMultiplier would refuse an out-of-range year anyway, but with \
            \ 'must be a whole number of years in 1..25' -- true, unhelpful, and the wrong \
            \ reason when the real answer is that this account's tier allows ten."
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
    ;;
    ;;Protection: Class 2 — SECURE
    (defun XI_VestaForgeBurnAndMint:decimal
        (patron:string executor:string input-id:string input-amount:decimal
         native-id:string output-amount:decimal)
        @doc "The three legs every door shares: take the input, burn it, mint the native \
            \ VESTA it bought. Returns <output-amount> so a door can thread it onward. \
            \ \
            \ THE INPUT IS MOVED BEFORE IT IS BURNED, and it has to be. DPTF|C>BURN enforces \
            \ UEV_AccountBurnState on the account being DEBITED, so burning straight out of \
            \ <executor> would need every Raw holder to carry a burn role on Raw. One \
            \ transfer to the Dispenser, which does carry it, replaces that entirely -- the \
            \ same shape VST::C_Sleep uses to get a token onto VST|SC_NAME before escrowing. \
            \ \
            \ ROLES ARE EXPLICIT HERE, UNLIKE THE COLLECT SIDE. AQP|SC_NAME mints and burns \
            \ any token innately because DALOS::UR_AutonomicRoles lists it; no dispenser \
            \ account is on that list, so VESTA-FORGE|CONDUIT needs a real burn role on Raw \
            \ and on Condensed and a real mint role on VESTA. Granted once post-deploy. \
            \ \
            \ <native-id> IS PASSED IN RATHER THAN READ. Every door has already resolved it \
            \ to price the output, so reading the config row again here would be a fourth \
            \ keyed read of one row in a single call and -- the part that actually matters -- \
            \ a second independent answer to 'which token is VESTA' living inside the \
            \ function that does the minting."
        (require-capability (SECURE))
        (let
            (
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
            )
            ;;1]The forger hands the input token to the Dispenser
            (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT input-id
                input-amount true)
            ;;2]Which burns it -- a forge input is consumed, never held
            (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT input-id input-amount)
            ;;3]And mints the native VESTA the forger paid for
            (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native-id
                output-amount false)
            output-amount
        )
    )
    ;;
    (defun A_SetVestaTokens:string
        (primal-id:string raw-id:string condensed-id:string native-id:string)
        @doc "Records the four VESTA token ids. WRITE and not INSERT, so a typo is \
            \ correctable before the lane goes live. \
            \ \
            \ AUTHORISATION FIRST, VALIDATION INSIDE THE CAPABILITY (owner ruling, \
            \ 2026-09-14). A_SetIgnisDistributionLimits one submodule up does the opposite -- \
            \ its argument enforces run before with-capability -- and that is the shadowed- \
            \ gate shape: a stranger passing a bad id would be turned away by the validation \
            \ and never reach the admin guard, so a red-team test could report a refusal and \
            \ prove nothing. \
            \ \
            \ ALL FOUR IDS MUST EXIST AND BE DISTINCT. The forge dereferences them without \
            \ re-checking, and the cheap place to fail is here: a typo'd <raw-id> would \
            \ otherwise surface inside a user's forge transaction, and a <native-id> equal to \
            \ <raw-id> would make C_MintVesta burn and mint the same token -- which balances \
            \ to a no-op fee and looks like it worked."
        (with-capability (DSP|VESTA-FORGE-CONFIG)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ids:[string] [primal-id raw-id condensed-id native-id])
                )
                (map (lambda (i:string) (ref-DPTF::UEV_id i)) ids)
                (enforce (= 4 (length (distinct ids)))
                    "The four VESTA token ids must be distinct")
                ;;ALL FOUR MUST CARRY THE SAME PRECISION, and this is not tidiness. The whole
                ;;chain Primal -> Raw/Condensed -> VESTA moves one unit of value through four
                ;;tokens, and UC_VestaForgeOutput floors to the OUTPUT token's decimals. Give
                ;;Raw more decimals than VESTA and every forge call silently truncates the
                ;;forger's input -- conservatively, so nothing ever breaks, nothing fails an
                ;;assertion, and value quietly evaporates on every call forever. The cheap
                ;;place to refuse that is the one transaction that chooses the four.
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
    ;;
    (defun C_MintVesta:string (patron:string executor:string amount:decimal)
        @doc "RAW VESTA -> VESTA, one for one. The plain door: no uplift, no lock, no tier \
            \ Executor: ENFORCED INDIRECTLY, by the transfer that is every door's first leg -- \
            \ XI_VestaForgeBurnAndMint -> TS01-C1::DPTF|C_Transfer -> TFT::C_Transfer -> \
            \ DPTF|C>X-TRANSFER -> CAP_EnforceAccountOwnership. No executee. (patron/executor \
            \ canon 2.2, indirect route named.) \
            \ \
            \ requirement, open to every holder of Raw at any Elite tier. \
            \ The multiplier is a literal 1.0 rather than an absent term, so this door prices \
            \ through UC_VestaForgeOutput like the other three and the floor-to-precision \
            \ behaviour cannot differ between them."
        (UEV_VestaForgeConfigured)
        (let
            (
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (raw:string (UR_VestaRawId))
                (native:string (UR_VestaNativeId))
            )
            (let
                (
                    (out:decimal
                        (UC_VestaForgeOutput amount 1.0 (ref-DPTF::UR_Decimals native)))
                )
                (with-capability (DSP|C>FORGE-VESTA executor raw amount "native" out)
                    (XI_VestaForgeBurnAndMint patron executor raw amount native out)
                    ;;The Dispenser hands the freshly minted VESTA straight to the forger
                    (ref-TS01-C1::DPTF|C_Transfer patron VESTA-FORGE|CONDUIT executor
                        native out true)
                    (format "Forged {} RAW VESTA into {} VESTA" [amount out])
                )
            )
        )
    )
    (defun C_MintSleepingVesta:string
        (patron:string executor:string amount:decimal years:integer)
        @doc "RAW VESTA -> SLEEPING VESTA. Burns <amount> Raw, mints amount x VM(<years>) \
            \ Executor: ENFORCED INDIRECTLY, by the transfer that is every door's first leg -- \
            \ XI_VestaForgeBurnAndMint -> TS01-C1::DPTF|C_Transfer -> TFT::C_Transfer -> \
            \ DPTF|C>X-TRANSFER -> CAP_EnforceAccountOwnership. No executee. (patron/executor \
            \ canon 2.2, indirect route named.) \
            \ \
            \ native VESTA, and puts ALL of it to sleep for <years> whole years with \
            \ <executor> as the beneficiary. VST escrows the VESTA on VST|SC_NAME and issues \
            \ a DPOF nonce whose immutable meta-data carries the release date. \
            \ \
            \ UEV_VestaSleepYears RUNS BEFORE THE CAPABILITY, NOT INSIDE IT, and the ordering \
            \ is load-bearing: <years> derives <out>, which is an ARGUMENT to the capability, \
            \ and Pact evaluates let bindings before the body they are bound for -- so a \
            \ check acquired later cannot guard a value the binding already used. The same \
            \ trap cost a round earlier in this work, when UEV_RewardLinkShape sat in \
            \ AQP-FVT's defcap and indexed a list the defcap's own arguments had already \
            \ destructured."
        (UEV_VestaForgeConfigured)
        (UEV_VestaSleepYears executor years)
        (let
            (
                (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                (raw:string (UR_VestaRawId))
                (native:string (UR_VestaNativeId))
                (out:decimal (URCv_VestaSleepingOutput executor amount years))
            )
            (with-capability (DSP|C>FORGE-VESTA executor raw amount "sleeping" out)
                (XI_VestaForgeBurnAndMint patron executor raw amount native out)
                ;;VST escrows the whole minted amount and mints the dated claim to the forger
                (ref-TS01-C2::VST|C_Sleep patron VESTA-FORGE|CONDUIT executor native out
                    (* years VESTA-FORGE|SECONDS-PER-YEAR))
                (format "Forged {} RAW VESTA into {} VESTA, asleep for {} year(s)"
                    [amount out years])
            )
        )
    )
    (defun C_MintFrozenVesta:string (patron:string executor:string amount:decimal)
        @doc "RAW VESTA -> FROZEN VESTA. Burns <amount> Raw, mints amount x FM(tier) native \
            \ Executor: ENFORCED INDIRECTLY, by the transfer that is every door's first leg -- \
            \ XI_VestaForgeBurnAndMint -> TS01-C1::DPTF|C_Transfer -> TFT::C_Transfer -> \
            \ DPTF|C>X-TRANSFER -> CAP_EnforceAccountOwnership. No executee. (patron/executor \
            \ canon 2.2, indirect route named.) \
            \ \
            \ VESTA, and freezes all of it to <executor>. \
            \ NO DURATION AND NO CHOICE: the multiplier is the account's Elite tier and \
            \ nothing else, and below tier 3 there is no frozen door at all. \
            \ FREEZING IS ONE-WAY -- VST has no C_Unfreeze -- so the escrowed VESTA never \
            \ comes back, which is exactly what the 1.40x-to-2.25x uplift is paying for."
        (UEV_VestaForgeConfigured)
        (let
            (
                (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                (raw:string (UR_VestaRawId))
                (native:string (UR_VestaNativeId))
                (out:decimal (URCv_VestaFrozenOutput executor amount))
            )
            (with-capability (DSP|C>FORGE-VESTA executor raw amount "frozen" out)
                (XI_VestaForgeBurnAndMint patron executor raw amount native out)
                (ref-TS01-C2::VST|C_Freeze patron VESTA-FORGE|CONDUIT executor native out)
                (format "Forged {} RAW VESTA into {} FROZEN VESTA" [amount out])
            )
        )
    )
    (defun C_MintBlessedVesta:string (patron:string executor:string amount:decimal)
        @doc "CONDENSED VESTA -> BLESSED VESTA, one for one. \
            \ Executor: ENFORCED INDIRECTLY, by the transfer that is every door's first leg -- \
            \ XI_VestaForgeBurnAndMint -> TS01-C1::DPTF|C_Transfer -> TFT::C_Transfer -> \
            \ DPTF|C>X-TRANSFER -> CAP_EnforceAccountOwnership. No executee. (patron/executor \
            \ canon 2.2, indirect route named.) \
            \ \
            \ THE ONLY DOOR CONDENSED HAS, and the only door that does not take Raw. No \
            \ uplift and no tier requirement: Condensed is already the above-dominance half \
            \ of a payout, so it has already been earned at a premium. \
            \ Blessing is one-way like freezing -- there is no C_Unbless."
        (UEV_VestaForgeConfigured)
        (let
            (
                (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (condensed:string (UR_VestaCondensedId))
                (native:string (UR_VestaNativeId))
            )
            (let
                (
                    (out:decimal
                        (UC_VestaForgeOutput amount 1.0 (ref-DPTF::UR_Decimals native)))
                )
                (with-capability (DSP|C>FORGE-VESTA executor condensed amount "blessed" out)
                    (XI_VestaForgeBurnAndMint patron executor condensed amount native out)
                    (ref-TS01-C2::VST|C_Bless patron VESTA-FORGE|CONDUIT executor native out)
                    (format "Forged {} CONDENSED VESTA into {} BLESSED VESTA" [amount out])
                )
            )
        )
    )

)

;; --- tables for 03_DSP+.pact (8 defined) ---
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

;; ===== 2_CITIZEN/7_Launchpad/5_StoicIco/05_STOAICO.pact ============
(module STOAICO GOV






    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_STOAICO                            (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|STOAICO_ADMIN)))
    (defcap GOV|STOAICO_ADMIN ()                        (enforce-guard GOV|MD_STOAICO))
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|LaunchpadKey ()                          (+ (CT_Namespace) ".dh_sc_mb-keyset"))
    ;;
    ;; [SC-Names]
    (defun GOV|DEMIPAD|SC_NAME ()                       (at 0 ["Σ.Îäć$ЬчýφVεÎÿůпΨÖůηüηŞйnюŽXΣşpЩß5ςĂκ£RäbE₳èËłŹŘYшÆgлoюýRαѺÑÏρζt∇ŹÏýжIŒațэVÞÛщŹЭδźvëȘĂтPЖÃÇЭiërđÈÝДÖšжzČđзUĚĂsкιnãñOÔIKпŞΛI₳zÄû$ρśθ6ΨЬпYпĞHöÝйÏюşí2ćщÞΔΔŻTж€₿ŞhTțŽ"]))
    ;;
    ;; [PBLs]
    (defun GOV|DEMIPAD|PBL ()                           (at 0 ["9F.gGCkuc2wMAnFAjuFphikftLdl6qFqBD4yfeMEe9u65yMqf4r340Jd6dphh1d7E1cE20btMwl4HJ2cBEMvp209GA1eD4syB96hu4nmpFbB7dKnJEMz4p8fGLcmhvrBCfDmM0axnGin8qedl5vDtwbgL3l1aK5BsmjkEEJartqCH8qG8ialtjxwCcIMf50t2lkeww6Dct5LlmmLG25FmfpcgnwMMnkJl4Gfn9gwoA6vm0jKebjhodeJLjxnh9L11ss8f26866dqv1tEphxFFqutGetH4Itj3rHkrcrGsnlqpf4gfJp94b0gBwIBe4vCj6ha8jm6kd3f8B6pEaJtkJ3fbs6rCcGibltz1BAMn0vvKME5ddFyGBnzssk1s2s0vFzwxs6vjC61Ma2l1xDxqdg1thAk2u01hDiGndLhzK73HAfgtk7bxscn0qKhymG6JAqnEFt282pyHAq5nIthK9bA8nH76x7FEpLz4eK9tLIBsyjb8M5DxaeEei6pEnLxFCAg7ulacgtjjpjMiAaqhpmM1jEHqjt4G85q4L33zrME7whgIkIpIgwnF2qKd4"]))

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    (defconst P|I                                       (P|Info))
    ;;{P2}  schemas
    ;;{P3}  tables
    ;;
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    ;;{P4}  capabilities
    (defcap P|STOAICO|CALLER ()
        true
    )
    (defcap P|PAD-STOAICO|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|STOAICO|CALLER))
        (compose-capability (SECURE))
    )
    ;;{P5}  functions
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        ;;DEFAULT ADDED 2026-09-14 (owner ruling). This was a bare `read`, which RAISES
        ;;`No value found in table <M>_P|MT for key: InterModulePolicies` when the row does not
        ;;exist -- i.e. before ANY module has registered. P|UEV_IMC is built on this, so in that
        ;;window the inter-module gate answered with a raw table error naming a row key instead of
        ;;refusing cleanly. Surfaced by the X-01 repair, which removed the harness registration
        ;;that had been creating the row as a side effect.
        ;;
        ;;The default is the module's OWN SECURE capability guard, which is exactly what
        ;;P|A_AddIMP already seeds the row with. So reader and writer now agree on what an
        ;;unregistered policy list contains, and the gate's answer is the same before and after
        ;;the first registration: satisfiable only from inside this module.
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
        (with-capability (GOV|STOAICO_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|STOAICO_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    ;;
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|STOAICO_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    ;;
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
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
        (with-capability (GOV|STOAICO_ADMIN)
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
                (ref-P|DPAD:module{OuronetPolicyV2} DEMIPAD)
                (mg:guard (create-capability-guard (P|STOAICO|CALLER)))
            )
            (ref-P|DPAD::P|A_Add
                "STOAICO|RemoteGov"
                (create-capability-guard (P|PAD-STOAICO|REMOTE-GOV))
            )
            (ref-P|DPAD::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst DEMIPAD|SC_NAME                           (GOV|DEMIPAD|SC_NAME))
    (defconst BAR                                       (CT_Bar))
    (defconst STOAICO|INFO                              (CT_Info))
    (defconst STOA_PREC                                 12)
    ;;{3.2}  schemas
    ;;
    (defschema UserContributionSchema
        dollarz:decimal             ;;Adds dollars contributed
        urstoa-earned:integer       ;;Adds Urstoa earned (WURSTOA bought with 5$ Contributions)
        ;;
        ;;Distribution-Vault-Data
        ;;v-dollarz                 ;;Stores the amount of Dollarz Contributed by Account; same as <dollarz>
        last-rps:decimal            ;;Value of the Users last RPS
        pending-rewards:decimal     ;;Amount of pending rewards the user can claim (amount of WSTOA user can still claim)
        last-collected-round:integer ;;#1C: the distribution-round this account last collected. Collect allowed only when < the vault distribution-round (one collect per round; a new A_Inject opens the next round).
        ;;
        ;;Select Keyz
        owner-id:string             ;;Ouronet Account
    )
    (defschema GeneralContributionSchema
        dollarz:decimal             ;;Adds dollars contributed
        urstoa-left:integer         ;;Subtracts, storing UrStoa left
        users:integer               ;;Stores number of participants
        ;;
        ;;Distribution-Vault-Data
        ;;v-dollarz-supply          ;;Stores the total amount of Virtual Dollars in the Vault; same as <dollarz>; Functions as global score
        wstoa-supply:decimal        ;;Stores the total WSTOA held by the distribution Vault (10 mil wSTOA of ICO sale)
        nzs-count:integer           ;;Stores the number of users with non zero score.
        current-rps:decimal         ;;Stores current RPS decimal
        unclaimed-count:integer     ;;Stores the total number of user with unclaimed Rewards.
        distribution-round:integer  ;;#1C: monotonic distribution-round counter, ++ on every A_Inject. Gates collect eligibility (per-round idempotency) and the inject barrier (a new round opens only when unclaimed-count == 0).
        zombie-rewards:decimal      ;;#5M: escrow-on-empty (mirrors AQP). wSTOA injected while vault-score==0 (no stakers) is parked here (not divided) and flushed by the next non-zero-score inject (eff = amount + zombie).
        ;;
        ;;IDs
        wstoa:string
        wurstoa:string
        vusd:string
    )
    ;;{3.3}  tables
    (deftable STOAICO|T|User:{UserContributionSchema})          ;;Key = <Ouronet-Account>
    (deftable STOAICO|T|General:{GeneralContributionSchema})    ;;Key = <STOAICO|INFO>

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    (defcap INIT-ICO-DISTRIBUTION ()
        @event
        (compose-capability (SECURE))
        (compose-capability (GOV))
    )
    (defcap STOAICO|INJECT (account:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership account)
            (compose-capability (STOAICO|ADMIN))
        )
    )
    (defcap STOAICO|ADD-CONTRIBUTION (account:string v-usd-amount:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (v-usd-id:string (UR_Global10))
            )
            (ref-DALOS::UEV_EnforceAccountExists account)
            (ref-DPTF::UEV_Amount v-usd-id v-usd-amount)
            (compose-capability (STOAICO|ADMIN))
        )
    )
    (defcap STOAICO|REMOVE-CONTRIBUTION (account:string v-usd-amount:decimal)
        @event
        (compose-capability (STOAICO|ADMIN))
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (v-usd-id:string (UR_Global10))
                (user-score:decimal (UR_User1 account))
            )
            (ref-DPTF::UEV_Amount v-usd-id v-usd-amount)
            (enforce 
                (<= v-usd-amount user-score) 
                (format "Removing {} from Account {} exceeds its existing balance" [v-usd-amount account])
            )
        )
    )
    (defcap STOAICO|REDEEM-CONTRIBUTION (account:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (iz-account:bool (UR_IzAccount account))
            )
            (ref-DALOS::CAP_EnforceAccountOwnership account)
            (enforce iz-account (format "Account {} cannot be redeemed" [account]))
            ;;#1C: per-round idempotency — an account may collect at most once per distribution-round.
            ;;     This is the guard that kills the drain (the unclaimed-count can no longer be walked
            ;;     down to the whole-supply dust-sweep by repeated zero-value re-collects).
            (enforce
                (< (UR_User5 account) (UR_Global11))
                (format "Account {} has already collected this distribution round" [account]))
            (compose-capability (SECURE))
            (compose-capability (P|PAD-STOAICO|REMOTE-GOV))
        )
    )
    (defcap STOAICO|ADMIN ()
        (compose-capability (GOV))
        (compose-capability (SECURE))
        (compose-capability (P|PAD-STOAICO|REMOTE-GOV))
    )
    (defcap STOAICO|FLUSH ()
        @doc "#1C admin flush authorization — push-collect uncollected stragglers on their behalf (delivered \
            \ to them). Composes STOAICO|ADMIN, so XI_CollectFor runs in the same SECURE + REMOTE-GOV context \
            \ as a self-collect, plus admin. Evented."
        @event
        (compose-capability (STOAICO|ADMIN))
    )
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;
    ;; [Keys]
    (defun CT_Namespace ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_NS_USE)
        )
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_Info ()                                   (at 0 ["StoaIcoInformation"]))
    ;;
    (defun UDC_UserData:object{UserContributionSchema}
        (a:decimal b:integer c:decimal d:decimal f:integer e:string)
        {"dollarz"              : a
        ,"urstoa-earned"        : b
        ,"last-rps"             : c
        ,"pending-rewards"      : d
        ,"last-collected-round" : f
        ,"owner-id"             : e}
    )
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    (defun UR_User0:object{UserContributionSchema} (account:string)
        (let
            (
                (current-rps:decimal (UR_Global6))
            )
            (with-default-read STOAICO|T|User account
                (UDC_UserData 0.0 0 current-rps 0.0 0 account)
                {"dollarz":= d, "urstoa-earned" := ue, "last-rps" := lrps, "pending-rewards" := pr, "last-collected-round" := lcr, "owner-id" := id}
                (UDC_UserData d ue lrps pr lcr id)
            )
        )   
    )
    (defun UR_User1:decimal (account:string)
        (with-default-read STOAICO|T|User account
            {"dollarz" : 0.0}
            {"dollarz" := d}
            d
        )
    )
    (defun UR_User2:integer (account:string)
        (with-default-read STOAICO|T|User account
            {"urstoa-earned" : 0}
            {"urstoa-earned" := ue}
            ue
        )
    )
    (defun UR_User3:decimal (account:string)
        (let
            (
                (current-rps:decimal (UR_Global6))
            )
            (with-default-read STOAICO|T|User account
                {"last-rps" : current-rps}
                {"last-rps" := l-rps}
                l-rps
            )
        )
    )
    (defun UR_User4:decimal (account:string)
        (with-default-read STOAICO|T|User account
            {"pending-rewards" : 0.0}
            {"pending-rewards" := pr}
            pr
        )
    )
    (defun UR_User5:integer (account:string)
        @doc "#1C: the distribution-round this account last collected (0 default)."
        (with-default-read STOAICO|T|User account
            {"last-collected-round" : 0}
            {"last-collected-round" := lcr}
            lcr
        )
    )
    ;;
    (defun UR_Global0:object{GeneralContributionSchema} ()
        (read STOAICO|T|General STOAICO|INFO)
    )
    (defun UR_Global1:decimal ()
        (at "dollarz" (read STOAICO|T|General STOAICO|INFO ["dollarz"]))
    )
    (defun UR_Global2:integer ()
        (at "urstoa-left" (read STOAICO|T|General STOAICO|INFO ["urstoa-left"]))
    )
    (defun UR_Global3:integer ()
        (at "users" (read STOAICO|T|General STOAICO|INFO ["users"]))
    )
    (defun UR_Global4:decimal ()
        (at "wstoa-supply" (read STOAICO|T|General STOAICO|INFO ["wstoa-supply"]))
    )
    (defun UR_Global5:integer ()
        (at "nzs-count" (read STOAICO|T|General STOAICO|INFO ["nzs-count"]))
    )
    (defun UR_Global6:decimal ()
        (at "current-rps" (read STOAICO|T|General STOAICO|INFO ["current-rps"]))
    )
    (defun UR_Global7:integer ()
        (at "unclaimed-count" (read STOAICO|T|General STOAICO|INFO ["unclaimed-count"]))
    )
    (defun UR_Global8:string ()
        (at "wstoa" (read STOAICO|T|General STOAICO|INFO ["wstoa"]))
    )
    (defun UR_Global9:string ()
        (at "wurstoa" (read STOAICO|T|General STOAICO|INFO ["wurstoa"]))
    )
    (defun UR_Global10:string ()
        (at "vusd" (read STOAICO|T|General STOAICO|INFO ["vusd"]))
    )
    (defun UR_Global11:integer ()
        @doc "#1C: the vault distribution-round (monotonic, ++ on every A_Inject)."
        (at "distribution-round" (read STOAICO|T|General STOAICO|INFO ["distribution-round"]))
    )
    (defun UR_Global12:decimal ()
        @doc "#5M: escrowed zombie-rewards — wSTOA injected while the vault had no stakers, awaiting the next non-zero-score inject."
        (at "zombie-rewards" (read STOAICO|T|General STOAICO|INFO ["zombie-rewards"]))
    )
    ;;
    (defun UR_IzAccount:bool (account:string)
        @doc "Checks if an account exists"
        (let
            (
                (trial (try false (read STOAICO|T|User account)))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun URC_IzDustSweepClaimant:bool (account:string)
        @doc "Is ACCOUNT the one remaining unclaimed claimant, and therefore the one the dust \
            \ sweep should pay the whole vault to? Three conditions, all O(1): exactly one \
            \ unclaimed position remains; this account is a real staker; and this account has \
            \ not already collected in the current distribution-round. \
            \ ADDED 2026-09-14. URC_ClaimableRewards used to test only the FIRST of the three, \
            \ so it answered a question about the VAULT and used it as an answer about the \
            \ ACCOUNT -- see the comment there."
        (fold (and) true
            [
                (= (UR_Global7) 1)
                (> (UR_User1 account) 0.0)
                (< (UR_User5 account) (UR_Global11))
            ]
        )
    )
    (defun URC_ClaimableRewards (account:string)
        @doc "Computes Claimable Reward of Account. When exactly one unclaimed position remains, \
            \ that claimant is paid the WHOLE remaining vault -- a dust sweep, so rounding \
            \ residue is never stranded."
        ;;DEFECT FIXED 2026-09-14 (red team RT-E-001). This read:
        ;;
        ;;    (if (= (UR_Global7) 1) (UR_Global4) (URC_AvailableRewards account))
        ;;
        ;;<UR_Global7> is unclaimed-count -- a property of the VAULT. The branch asked "is exactly
        ;;one claimant left?" and never "is THIS account that claimant?", so it offered the entire
        ;;vault to ANY caller whenever the count happened to be 1. The guard tested a global and
        ;;returned a per-account figure.
        ;;
        ;;It was reachable by a LEGITIMATE admin action, not an attack: unclaimed-count is set to
        ;;nzs-count only at inject, so recording a late contribution moves nzs-count and leaves
        ;;unclaimed-count behind. Measured at RedTeam/[RT-E]_Sequencing.repl <<RT-E-001>> --
        ;;counters diverged to 1 vs 3, and an account owed 0.000000000000 was offered
        ;;690.525983513596.
        ;;
        ;;NO THEFT WAS POSSIBLE, and the reason is worth keeping: A_Stake stamps a new contributor's
        ;;<last-collected-round> to the CURRENT round, and the collect capability enforces
        ;;(< last-collected-round distribution-round) -- a newcomer is born already-collected for
        ;;the round they joined. So the money never moved. But this reader also feeds URCi_Collect
        ;;and INFO_Collect, which told such an account it would receive the whole vault; and the
        ;;theft was prevented by a stamp written in a DIFFERENT function, with nothing connecting
        ;;the two. A number that is wrong everywhere except where one unrelated guard happens to
        ;;stop it is a defect, not a defence.
        (if (URC_IzDustSweepClaimant account)
            (UR_Global4)
            (URC_AvailableRewards account)
        )
    )
    (defun URC_AvailableRewards (account:string)
        (let
            (
                (current-pending-rewards:decimal (UR_User4 account))
                (current-score:decimal (UR_User1 account))
                (last-rps:decimal (UR_User3 account))
                (current-rps:decimal (UR_Global6))
                ;;
                (diff-rps:decimal (- current-rps last-rps))
                (gained-pending-rewards:decimal (floor (* current-score diff-rps) STOA_PREC))
            )
            (+ current-pending-rewards gained-pending-rewards)
        )
    )
    (defun URH_UncollectedAccounts:[string] ()
        @doc "#1C Hydra preflight — the ONE heavy read: every account that still holds an UNCOLLECTED \
            \ position this distribution-round, i.e. an actual staker (dollarz > 0) whose \
            \ last-collected-round is behind the vault distribution-round. The UI slices this list into \
            \ capacity-bounded Ap_FlushUncollectedSlice legs; AA_FlushUncollected consumes it whole."
        (let
            (
                (cur-round:integer (UR_Global11))
            )
            (map
                (lambda (row:object{UserContributionSchema}) (at "owner-id" row))
                (select STOAICO|T|User
                    (and?
                        (where "last-collected-round" (> cur-round))
                        (where "dollarz" (< 0.0))
                    )
                )
            )
        )
    )
    (defun URCi_Collect:decimal (account:string)
        @doc "Pure-citizen IGNIS cost preview for C_Collect = Sigma of the sovereign Talos ops XI_CollectFor \
            \ fires: DPTF remint of urSTOA + the reward payout — a MultiTransfer (wSTOA+urSTOA) when urSTOA \
            \ is non-zero, else a single wSTOA Transfer. Data-dependent, dirty-read-fed from the live vault."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (wSTOA-supply:decimal (URC_ClaimableRewards account))
                (urSTOA-supply:decimal (dec (UR_User2 account)))
                (wSTOA-id:string (UR_Global8))
                (urSTOA-id:string (UR_Global9))
            )
            ;;PREVIEW/EXEC PARITY FIX (2026-09-17). The mint leg used to sit OUTSIDE this `if`,
            ;;added unconditionally — exactly where `XI_CollectFor`'s mint used to sit before the
            ;;2026-09-14 vault-deadlock fix moved it INSIDE the `(!= urSTOA-supply 0.0)` guard.
            ;;That fix repaired the EXECUTOR and left this READER alone, so the two disagreed on
            ;;every collect after an account's first — and the first collect is what zeroes urSTOA,
            ;;which makes the disagreeing case the NORMAL one, not an edge.
            ;;
            ;;Measured before the fix: preview 88.0 (mint 87.0 + transfer 1.0) for an operation
            ;;that charged 1.0. An 88x overstatement in the number a client is shown BEFORE
            ;;committing. Pinned by REPL/RedTeam/[RT-K]_PreviewParity.repl <<RT-K-008>>.
            (if (!= urSTOA-supply 0.0)
                (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Mint urSTOA-id DEMIPAD|SC_NAME false))
                   (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                       (ref-TFT::URCi_MultiTransferCumulator [wSTOA-id urSTOA-id] DEMIPAD|SC_NAME account [wSTOA-supply urSTOA-supply])))
                (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                    (ref-TFT::URCi_Transfer wSTOA-id DEMIPAD|SC_NAME account wSTOA-supply)))
        )
    )
    (defun INFO_Collect:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        @doc "Cost preview for the STOAICO|C_Collect pure-citizen reward collect (sole gas-funded path = \
            \ the TS02-CPAD Talos wrapper). IGNIS = URCi_Collect. No protocol STOA fee; the collect DELIVERS \
            \ wSTOA + urSTOA rewards to the account (a payout, not a cost)."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (wSTOA-supply:decimal (URC_ClaimableRewards account))
                (urSTOA-supply:decimal (dec (UR_User2 account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [ (format "Operation: Collect distribution rewards for {} (pure-citizen, Sigma-billed)." [sa])
                  (format "Delivers {} wSTOA + {} urSTOA to the account (a payout, not a cost)." [wSTOA-supply urSTOA-supply]) ]
                [ (format "Collected {} wSTOA + {} urSTOA." [wSTOA-supply urSTOA-supply]) ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (URCi_Collect account))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;Protection: Class 2 — SECURE
    (defun XI_CollectFor:string (patron:string account:string)
        @doc "#1C shared settle+deliver core: pays <account> its OWN wSTOA (its RPS delta, or the whole \
            \ remaining wstoa-supply when it is the round's last unclaimed staker — the dust sweep) plus its \
            \ urSTOA, then stamps it collected for the current distribution-round and decrements \
            \ unclaimed-count. Used by C_Collect (self-collect, gated by STOAICO|REDEEM-CONTRIBUTION) and by \
            \ the admin flush (push-collect on behalf of a straggler, gated by STOAICO|FLUSH). SECURE."
        (require-capability (SECURE))
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                (wSTOA-supply:decimal (URC_ClaimableRewards account))
                (urSTOA-supply:decimal (dec (UR_User2 account)))
                (wSTOA-id:string (UR_Global8))
                (urSTOA-id:string (UR_Global9))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            ;;1]Collect wSTOA and URSTOA Rewards — delivered to <account>, the rightful owner
            ;;
            ;;VAULT-DEADLOCK FIX (2026-09-14). The urSTOA mint used to sit ABOVE this `if`,
            ;;UNCONDITIONAL, while only the DELIVERY was guarded on (!= urSTOA-supply 0.0). But a
            ;;zero-amount mint is refused: C_Mint -> DPTF|C>MINT -> DPTF|C>CREDIT -> UEV_Amount ->
            ;;(enforce (> amount 0.0)). And step 6 below (XI_ResetUrstoaEarned) zeroes the account's
            ;;urSTOA entitlement as part of its FIRST collect. So on the account's SECOND
            ;;distribution-round -- when a fresh A_Inject has advanced <current-rps> and real wSTOA
            ;;IS owed -- the whole transaction aborted on the mint.
            ;;
            ;;It was a DEADLOCK, not a nuisance, because all three exits share this core and shut
            ;;together: C_Collect aborts; AA_FlushUncollected maps XI_CollectFor over the stragglers
            ;;and fails identically; and A_Inject refuses to open a new round while
            ;;(!= unclaimed-count 0). The vault stops paying and cannot be restarted from ANY
            ;;entrypoint. IGNIS::XB_MoveDalosFuel documents this exact lesson in its own @doc --
            ;;it simply was not applied here.
            ;;
            ;;The fix is the guard the delivery already had, moved to cover the mint as well. The
            ;;wSTOA leg is guarded on the same principle: a staker whose RPS delta is zero has
            ;;nothing to transfer either, and a zero transfer is refused by the same UEV_Amount.
            ;;Steps 2-6 still run in every branch, which is what actually clears the straggler out
            ;;of <unclaimed-count> and lets the next round open.
            (if (!= urSTOA-supply 0.0)
                (do
                    (ref-TS01-C1::DPTF|C_Mint patron DEMIPAD|SC_NAME urSTOA-id urSTOA-supply false)
                    (if (!= wSTOA-supply 0.0)
                        (ref-TS01-C1::DPTF|C_MultiTransfer patron DEMIPAD|SC_NAME account [wSTOA-id urSTOA-id] [wSTOA-supply urSTOA-supply] true)
                        (ref-TS01-C1::DPTF|C_Transfer patron DEMIPAD|SC_NAME account urSTOA-id urSTOA-supply true)
                    )
                )
                (if (!= wSTOA-supply 0.0)
                    (ref-TS01-C1::DPTF|C_Transfer patron DEMIPAD|SC_NAME account wSTOA-id wSTOA-supply true)
                    "STOAICO: nothing owed this round -- settle-only, no delivery"
                )
            )
            ;;2]Reset <pending-rewards> to 0
            (XI_ResetPendingRewards account)
            ;;3]Decrement <unclaimed-count>
            (XI_UpdateUnclaimedCount false)
            ;;4]Update <last-rps> with the D-Vault <current-rps>
            (XI_UpdateUserRPS account (UR_Global6))
            ;;5]Update Vault Supply
            (XI_UpdateVaultSupply wSTOA-supply false)
            (XI_ResetUrstoaEarned account)
            ;;6]#1C: stamp this account as collected for the current distribution-round
            (XI_MarkCollected account)
            ;;7]Return claimed amounts
            (if (!= urSTOA-supply 0.0)
                (format
                    "Account {} succesfully claimed {} {} and {} {}"
                    [sa wSTOA-supply wSTOA-id urSTOA-supply urSTOA-id]
                )
                (format
                    "Account {} succesfully claimed {} {} and no {}"
                    [sa wSTOA-supply wSTOA-id urSTOA-id]
                )
            )
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_ResetPendingRewards (account:string)
        (require-capability (SECURE))
        (update STOAICO|T|User account
            {"pending-rewards" : 0.0}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateUnclaimedCount (direction:bool)
        (require-capability (SECURE))
        (let
            (
                (uc:integer (UR_Global7))
                (new-uc:integer
                    (if direction
                        (+ uc 1)
                        (- uc 1)
                    )
                )
            )
            (update STOAICO|T|General STOAICO|INFO
                {"unclaimed-count" : new-uc}
            )
        )
    )
    ;;Admin
    ;;Protection: Class 2 — SECURE
    (defun XI_InitialiseDistributionVault (dptf-ids:[string])
        (require-capability (SECURE))
        (insert STOAICO|T|General STOAICO|INFO
            {"dollarz"          : 0.0
            ,"urstoa-left"      : 250000
            ,"users"            : 0
            ,"wstoa-supply"     : 0.0
            ,"nzs-count"        : 0
            ,"current-rps"      : 0.0
            ,"unclaimed-count"  : 0
            ,"distribution-round" : 0
            ,"zombie-rewards"   : 0.0
            ,"wstoa"            : (at 0 dptf-ids)
            ,"wurstoa"          : (at 1 dptf-ids)
            ,"vusd"             : (at 2 dptf-ids)
            }
        )
    )
    ;;User
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateUserScore (account:string amount:decimal direction:bool)
        (require-capability (SECURE))
        (let
            (
                (user-score:decimal (UR_User1 account))
                (new-user-score:decimal
                    (if direction
                        (+ user-score amount)
                        (- user-score amount)
                    )
                )
            )
            (update STOAICO|T|User account
                {"dollarz" : new-user-score}
            )
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateUserRPS (account:string new-rps:decimal)
        (require-capability (SECURE))
        (update STOAICO|T|User account
            {"last-rps" : new-rps}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_MarkCollected (account:string)
        @doc "#1C: stamp the account as having collected the CURRENT distribution-round."
        (require-capability (SECURE))
        (update STOAICO|T|User account
            {"last-collected-round" : (UR_Global11)}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdatePendingRewards (account:string)
        (require-capability (SECURE))
        (update STOAICO|T|User account
            {"pending-rewards" : (URC_AvailableRewards account)}
        )
    )
    ;;D-Vault
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateVaultScore (amount:decimal direction:bool)
        (require-capability (SECURE))
        (let
            (
                (vault-score:decimal (UR_Global1))
                (new-vault-score:decimal
                    (if direction
                        (+ vault-score amount)
                        (- vault-score amount)
                    )
                )
            )
            (update STOAICO|T|General STOAICO|INFO
                {"dollarz" : new-vault-score}
            )
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateVaultSupply (amount:decimal direction:bool)
        (require-capability (SECURE))
        (let
            (
                (vault-supply:decimal (UR_Global4))
                (new-vault-supply:decimal
                    (if direction
                        (+ vault-supply amount)
                        (- vault-supply amount)
                    )
                )
            )
            (update STOAICO|T|General STOAICO|INFO
                {"wstoa-supply" : new-vault-supply}
            )
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateNZS (direction:bool)
        (require-capability (SECURE))
        (let
            (
                (nzs:integer (UR_Global5))
                (new-nzs:integer
                    (if direction
                        (+ nzs 1)
                        (- nzs 1)
                    )
                )
            )
            (update STOAICO|T|General STOAICO|INFO
                {"nzs-count" : new-nzs}
            )
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateVaultRPS (new-rps:decimal)
        (require-capability (SECURE))
        (update STOAICO|T|General STOAICO|INFO
            {"current-rps" : new-rps}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_ResetUnclaimedCount ()
        (require-capability (SECURE))
        (update STOAICO|T|General STOAICO|INFO
            {"unclaimed-count" : (UR_Global5)}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_IncrementDistributionRound ()
        @doc "#1C: advance the vault to the next distribution-round (called by A_Inject)."
        (require-capability (SECURE))
        (update STOAICO|T|General STOAICO|INFO
            {"distribution-round" : (+ 1 (UR_Global11))}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_SetZombieRewards (amount:decimal)
        @doc "#5M: set the escrowed zombie-rewards (escrow adds to it; a flush zeroes it)."
        (require-capability (SECURE))
        (update STOAICO|T|General STOAICO|INFO
            {"zombie-rewards" : amount}
        )
    )
    ;;
    ;;Protection: Class 2 — SECURE
    (defun XI_ResetUrstoaEarned (account:string)
        (require-capability (SECURE))
        (update STOAICO|T|User account
            {"urstoa-earned"    : 0}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateUrstoaEarned (account:string v-usd-amount:decimal direction:bool)
        (require-capability (SECURE))
        (let
            (
                (user-score:decimal (UR_User1 account))
                (new-user-score:decimal
                    (if direction
                        (+ user-score v-usd-amount)
                        (- user-score v-usd-amount)
                    )
                )
                (vault-score:decimal (UR_Global1))
                (new-vault-score:decimal
                    (if direction
                        (+ vault-score v-usd-amount)
                        (- vault-score v-usd-amount)
                    )
                )
                (urstoa-left:integer (UR_Global2))
                (present-urstoa-earned:integer (UR_User2 account))
                (new-urstoa-earned:integer (floor (/ new-user-score 5.0)))
                (diff-urstoa:integer (- new-urstoa-earned present-urstoa-earned))
            )
            (if (= diff-urstoa 0)
                ;;do nothing
                true
                (let
                    (
                        (final-urstoa-earned:integer
                            (if (< urstoa-left diff-urstoa)
                                (+ present-urstoa-earned urstoa-left)
                                new-urstoa-earned
                            )


                        )
                        (final-urstoa-left:integer
                            (if (< urstoa-left diff-urstoa)
                                0
                                (- urstoa-left diff-urstoa)
                            )
                        )
                    )
                    (update STOAICO|T|User account
                        {"urstoa-earned"    : final-urstoa-earned}
                    )
                    (update STOAICO|T|General STOAICO|INFO
                        {"urstoa-left"      : final-urstoa-left}
                    )
                )
            )
        )
    )
    ;;{5.7}  User [A/C]
    ;;
    (defun A_InitialiseDistributionVault (account:string)
        @doc "Initialises the Distribuition Vault by creating and filling all necesary prerequisites"
        (with-capability (INIT-ICO-DISTRIBUTION)
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (dptf-ids:list 
                        (ref-TS01-C1::DPTF|C_Issue account account
                            ["WrappedUrStoa" "VirtualIcoDollars"]
                            ["WURSTOA" "VUSDC"]
                            [3 2]
                            [true true]
                            [true true]
                            [true true]
                            [false false]
                            [false false]
                            [false false]
                        )
                    )
                    (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                    (wurstoa-id:string (at 0 dptf-ids))
                    (vusd-id:string (at 1 dptf-ids))
                )
                ;;1]Issue wURSTOA as DPTF
                ;;2]Issue vUSD as mockup virtual Dollarz
                ;;3]Toggle mint and burn roles
                (ref-TS01-C1::DPTF|C_ToggleMintRole account (DPTF.UR_Konto vusd-id) DEMIPAD|SC_NAME vusd-id true)
                (ref-TS01-C1::DPTF|C_ToggleBurnRole account (DPTF.UR_Konto vusd-id) DEMIPAD|SC_NAME vusd-id true)
                (ref-TS01-C1::DPTF|C_ToggleMintRole account (DPTF.UR_Konto wstoa-id) account wstoa-id true)
                (ref-TS01-C1::DPTF|C_ToggleMintRole account (DPTF.UR_Konto wurstoa-id) DEMIPAD|SC_NAME wurstoa-id true)
                ;;4]Mint 10 mil wSTOA (injection will follow after ICO concludes)    
                (ref-TS01-C1::DPTF|C_Mint account account wstoa-id 10000000.0 true)
                ;;5]Initialises the distribution Vault
                (XI_InitialiseDistributionVault [wstoa-id wurstoa-id vusd-id])
                ;;6]Output Message
                [wurstoa-id vusd-id]
            )
        )
    )
    (defun A_Inject (patron:string account:string wstoa-amount:decimal)
        @doc "Injects the ICO wSTOA amount into the Distribution-Vault (D-Vault); \
            \ the 10 mil from the ICO sale, from <account> \
            \ Can only be done by the ADMIN"
        (with-capability (STOAICO|INJECT account)
            (let
                (
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (wSTOA-ID:string (UR_Global8))
                    ;;
                    (vault-score:decimal (UR_Global1))
                    (zombie:decimal (UR_Global12))
                )
                (if (> vault-score 0.0)
                    ;;=== FLUSH — stakers present: distribute (new amount + any escrowed zombie), open next round.
                    (let
                        (
                            (eff:decimal (+ wstoa-amount zombie))
                        )
                        ;;#1C] Inject barrier — a new distribution-round may open ONLY when the previous one is
                        ;;     fully collected (unclaimed-count == 0). Stragglers are cleared by the admin flush.
                        (enforce
                            (= (UR_Global7) 0)
                            "STOAICO: previous distribution-round not fully collected — flush the stragglers (or wait for collections) before injecting again")
                        ;;0]Move wSTOA from <account> to the D-Vault
                        (ref-TS01-C1::DPTF|C_Transfer patron account DEMIPAD|SC_NAME wSTOA-ID wstoa-amount true)
                        ;;1]Count it in <wstoa-supply> (total held by the vault)
                        (XI_UpdateVaultSupply wstoa-amount true)
                        ;;2]Advance <current-rps> by the EFFECTIVE amount (new + escrowed zombie) / vault-score.
                        ;;  vault-score > 0 here, so the reward-per-share division can never divide by zero.
                        (XI_UpdateVaultRPS (+ (UR_Global6) (floor (/ eff vault-score) STOA_PREC)))
                        ;;3]#5M: the escrowed zombie is fully consumed by this flush
                        (if (> zombie 0.0) (XI_SetZombieRewards 0.0) true)
                        ;;4]Reset <unclaimed-count> (set it to <nzs-count>)
                        (XI_ResetUnclaimedCount)
                        ;;5]#1C: advance the vault to the next distribution-round (opens collection for this round)
                        (XI_IncrementDistributionRound)
                    )
                    ;;=== ESCROW — #5M no stakers (vault-score 0): park the amount as zombie for the NEXT non-zero
                    ;;    inject (eff = amount + zombie). Nothing is distributed (no rps/round/unclaimed change),
                    ;;    so the division is never reached with a zero denominator.
                    (do
                        ;;0]Move wSTOA from <account> to the D-Vault (held, not yet distributed)
                        (ref-TS01-C1::DPTF|C_Transfer patron account DEMIPAD|SC_NAME wSTOA-ID wstoa-amount true)
                        ;;1]Count it in <wstoa-supply> (held by the vault)
                        (XI_UpdateVaultSupply wstoa-amount true)
                        ;;2]Escrow: postpone distribution to the next injection when vault-score is non-zero
                        (XI_SetZombieRewards (+ zombie wstoa-amount))
                    )
                )
            )
        )
    )
    (defun A_Stake (patron:string account:string v-usd-amount:decimal)
        @doc "Adds a contribution in virtual $ to the Distribution Vault \
            \ Contributing with v-dollars allows for a piece of the 10 mil wSTOA \
            \ placed for distribution in this Vault.\
            \ Also earns urSTOA (up to 300k) \
            \ Can only be done by the Admin"
        (with-capability (STOAICO|ADD-CONTRIBUTION account v-usd-amount)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (v-usd-id:string (UR_Global10))
                    (user-score:decimal (UR_User1 account))
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                )
                ;;0]Mint the v-USD amount to the <DEMIPAD|SC_NAME>
                (ref-TS01-C1::DPTF|C_Mint patron DEMIPAD|SC_NAME v-usd-id v-usd-amount false)
                ;;0.1]If New Account
                (if (not (UR_IzAccount account))
                    (do
                        (insert STOAICO|T|User account
                            ;;#1C: new contributor starts at the CURRENT distribution-round, so a (mis-ordered)
                            ;;     post-inject stake is not eligible for the already-injected round.
                            (UDC_UserData 0.0 0 (UR_Global6) 0.0 (UR_Global11) account)
                        )
                        ;;Increment Users by one
                        (update STOAICO|T|General STOAICO|INFO
                            {"users" : (+ 1 (UR_Global3))}
                        )
                    )                
                    true
                )
                ;;1.1]Update Pending Rewards
                (XI_UpdatePendingRewards account)
                ;;1.2]If initial <user-score> was 0, increment <nzs-count>
                (if (= user-score 0.0)
                    (XI_UpdateNZS true)
                    true
                )
                ;;1.3]Update <last-rps> with D-Vault <current-rps>
                (XI_UpdateUserRPS account (UR_Global6))
                ;;1.4]#6M: Earn urSTOA ONLY during the ICO phase (distribution-round 0). After the ICO
                ;;    concludes (first inject → round >= 1) contributions no longer earn urSTOA; the unsold
                ;;    remainder of the 250k budget stays unminted (returns to the foundation).
                (if (= (UR_Global11) 0)
                    (XI_UpdateUrstoaEarned account v-usd-amount true)
                    true)
                ;;1.5]Update Vault Score and User Score
                (XI_UpdateVaultScore v-usd-amount true)
                (XI_UpdateUserScore account v-usd-amount true)
                (format "Succesfully contributed {} $ for Ouronet Account {}"
                    [v-usd-amount sa]
                )
            )
        )
    )
    (defun A_Unstake (patron:string account:string v-usd-amount:decimal)
        @doc "Removes a contribution of virtual $ from the Distribution Vault for an <account> \
            \ Can only be done by the ADMIN"
        (with-capability (STOAICO|REMOVE-CONTRIBUTION account v-usd-amount)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                    (v-usd-id:string (UR_Global10))
                    (user-score:decimal (UR_User1 account))
                    (remaining:decimal (- user-score v-usd-amount))
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                )
                ;;0]Burn the v-USD amount from the <DEMIPAD|SC_NAME> that is to be removed
                (ref-TS01-C1::DPTF|C_Burn patron DEMIPAD|SC_NAME v-usd-id v-usd-amount)
                ;;1.1]Update Pending Rewards
                (XI_UpdatePendingRewards account)
                ;;1.2]If remaining <user-score> becomes 0, decrement <nzs-count>
                (if (= remaining 0.0)
                    (XI_UpdateNZS false)
                    true
                )
                ;;1.3]Update <last-rps> with D-Vault <current-rps>
                (XI_UpdateUserRPS account (UR_Global6))
                ;;1.4]#6M: adjust urSTOA earning ONLY during the ICO phase (distribution-round 0); after the
                ;;    ICO concludes, contributions/withdrawals no longer touch urSTOA earning.
                (if (= (UR_Global11) 0)
                    (XI_UpdateUrstoaEarned account v-usd-amount false)
                    true)
                ;;1.5]Update Vault Score and User Score
                (XI_UpdateVaultScore v-usd-amount false)
                (XI_UpdateUserScore account v-usd-amount false)
                (format "Succesfully uncontributed {} $ for Ouronet Account {}"
                    [v-usd-amount sa]
                )
            )
        )
    )
    (defun Ap_FlushUncollectedSlice:string (patron:string accounts:[string])
        @doc "#1C Hydra parallel slice: the admin push-collects ONE slice of uncollected accounts, delivering \
            \ each its OWN wSTOA + urSTOA (identical to a self-collect — not to the admin, not burned). \
            \ Order-independent and retryable — an account already collected this round is skipped, so re-runs \
            \ are idempotent. Drives unclaimed-count toward 0 so the next A_Inject can open the following round."
        (with-capability (STOAICO|FLUSH)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (cur-round:integer (UR_Global11))
                )
                (map
                    (lambda (account:string)
                        (if (< (UR_User5 account) cur-round)
                            (XI_CollectFor patron account)
                            (format "Account {} already collected — skipped" [(ref-I|OURONET::OI|UC_ShortAccount account)])
                        )
                    )
                    accounts
                )
                (format "Flush slice processed {} account(s)" [(length accounts)])
            )
        )
    )
    (defun AA_FlushUncollected:string (patron:string)
        @doc "#1C solo/heavy admin flush: push-collect ALL uncollected stragglers in one transaction (reaches \
            \ the URH_UncollectedAccounts heavy scan — hence AA_). For large contributor sets prefer the \
            \ parallel URH_UncollectedAccounts preflight + Ap_FlushUncollectedSlice legs. Delivers each \
            \ straggler its own rewards and clears unclaimed-count so the next inject can proceed."
        (with-capability (STOAICO|FLUSH)
            (let
                (
                    (accounts:[string] (URH_UncollectedAccounts))
                )
                (map (lambda (account:string) (XI_CollectFor patron account)) accounts)
                (format "Flushed {} uncollected account(s)" [(length accounts)])
            )
        )
    )
    (defun C_Collect (patron:string account:string)
        @doc "Self-collect from the distribution Vault — once per distribution-round, by the <account> owner. \
            \ A new A_Inject opens the next round and re-enables collection (the RPS delta since last collect)."
        (with-capability (STOAICO|REDEEM-CONTRIBUTION account)
            (XI_CollectFor patron account)
        )
    )

)

;; --- tables for 05_STOAICO.pact (4 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table STOAICO|T|User)
;; (create-table STOAICO|T|General)

;; ===== 2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact ==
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

(namespace "ouronet-ns")

;; OUiFourteenV2: already deployed and unchanged -- see LIVE_INTERFACES


(module O-UI-FOURTEEN GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiFourteenV2)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-FOURTEEN          (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_FOURTEEN_ADMIN)))
    (defcap GOV|O_UI_FOURTEEN_ADMIN ()      (enforce-guard GOV|MD_O-UI-FOURTEEN))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV3} DALOS)) (ref-DALOS::GOV|Demiurgoi))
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
                (ref-SCR:module{AcquisitionScoresV14} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-RPS:module{AcquisitionRewardPerShareV15} RPS)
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
        (let ((ref-SCR:module{AcquisitionScoresV14} AQP-SCORE))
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
        (let ((ref-SCR:module{AcquisitionScoresV14} AQP-SCORE))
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
                (ref-SCR:module{AcquisitionScoresV14} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV14} AQP-SCORE)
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
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
            )
            (filter (lambda (p:string) (= (ref-AQP::UR_AQP|PoolAssetId p) asset-id))
                    (ref-AQP::URH_AQP|AllPoolIds))
        )
    )

    (defun URH_14|MyPoolIds:[string] (account:string)
        @doc "Every pool this account is a BENEFICIARY in, across all four asset kinds, deduped. \
            \ Four scans, one per tracker table -- there is no single staking table and a pool \
            \ can hold legs of more than one kind, so a stake in any of them puts the account in \
            \ that pool exactly once."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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

;; ===== 2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact ===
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

(namespace "ouronet-ns")

;; OUiFifteenV2: already deployed and unchanged -- see LIVE_INTERFACES


(module O-UI-FIFTEEN GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiFifteenV2)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-FIFTEEN           (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_FIFTEEN_ADMIN)))
    (defcap GOV|O_UI_FIFTEEN_ADMIN ()       (enforce-guard GOV|MD_O-UI-FIFTEEN))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV3} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{5.3}  Read

    (defun URC_15|OracleConfig:object ()
        @doc "The two PROTOCOL-WIDE oracle settings, which are not per-vault: whether external \
            \ oracle checking is on at all, and the freshness horizon in seconds. Cheap -- no \
            \ scan -- so unlike everything else here this one is safe inside a `try`."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV15} RPS)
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
                (ref-RPS:module{AcquisitionRewardPerShareV15} RPS)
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
                (ref-SCR:module{AcquisitionScoresV14} AQP-SCORE)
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
                (ref-RPS:module{AcquisitionRewardPerShareV15} RPS)
                (ref-DSA:module{DsaV8} AQP-DSA)
                (see:string (at "score-entity-id" agency))
            )
            {"score-entity-id"          : see
            ,"operator-konto"           : (at "operator-konto" agency)
            ,"fee-per-mille"            : (at "fee-per-mille" agency)
            ,"nodes"                    : (at "nodes" agency)
            ,"uptime"                   : (at "uptime" agency)
            ;;THE LIVE DERIVATION, NOT THE STORED COLUMN -- declared on DsaV8 for exactly this.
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
                (ref-DSA:module{DsaV8} AQP-DSA)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV11} AQP-FVT)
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
                (ref-DSA:module{DsaV8} AQP-DSA)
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
                (ref-DSA:module{DsaV8} AQP-DSA)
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
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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

