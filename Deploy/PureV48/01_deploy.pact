;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 1 of 1   ·   ouronet-ns   ·   CHAIN 0 ONLY
;; This is STEP 1 of 1 in the full sequence (see Deploy/MANIFEST.md).
;; NOTHING precedes it.
;; 2 source file(s), 65,017 gas measured in the REPL gas model, 119,910 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   2_CITIZEN/Stage_Z/03_DSP+.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/08_U_DALOS.pact
;;
;; TOTAL: 1 interface(s), 2 module(s), 4 table(s)
;; What it DEPLOYS, in load order:
;;   -- 2_CITIZEN/Stage_Z/03_DSP+.pact
;;      interface  DispenserV4
;;      module     DSP
;;      table      P|T
;;      table      P|MT
;;      table      OuroEmission
;;      table      OuroEmission|Cursor
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/08_U_DALOS.pact
;;      module     U|DALOS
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
(interface DispenserV4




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
    (defun UC_DailyOuroEmission:decimal (supply-ceiling:decimal current-ouro-supply:decimal ip:integer))
    (defun UC_StageTwoEmission:[decimal] (current-ouro-supply:decimal ip:integer))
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
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;  [URC]
    ;;
    (defun URC_DailyOURO ())
    (defun URC_DailyKOSON (iz-game-live:bool))
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;  [A]
    ;;
    (defun A_OuroMinterStageOne:[decimal] ())
    (defun A_OuroMinterStageTwo_Mint:[decimal] ())
    (defun A_KosonMinterStageOne ())
    (defun A_KosonMinterStageOne_1of3 ())
    (defun A_KosonMinterStageOne_2of3 ())
    (defun A_KosonMinterStageOne_3of3 ())
    (defun AA_OuroMinterStageTwoLeg:string (day:integer leg:integer))
    (defun AA_OuroMinterStageTwoFullFlow:string ())
    (defun A_StoicismRewardFlowStepOne:decimal ())
    (defun AA_StoicismFullRewardFlow:string (fvt-id:string))

)
(module DSP GOV






    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements DispenserV4)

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
    ;; THE SEVEN LEGS, BY POSITION IN THE ROW'S `legs` LIST. These indices are the
    ;; cronoton's contract with the module: each step names the leg it settles.
    ;; Settlement ORDER is the cronoton's, not this list's -- the injects run first,
    ;; then the transfer, and the FUEL LAST (see the fuel ruling below).
    (defconst EMISSION-LEG|CUSTODIANS:integer 0)
    (defconst EMISSION-LEG|TREASURY:integer 1)
    (defconst EMISSION-LEG|SNAKES:integer 2)
    (defconst EMISSION-LEG|COMPANYSHARES:integer 3)
    (defconst EMISSION-LEG|FARM:integer 4)
    (defconst EMISSION-LEG|SUBSIDIARY:integer 5)
    (defconst EMISSION-LEG|AUTOSTAKE:integer 6)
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
            \ ORDER IS THE EMISSION-LEG|* CONSTANTS and the cronoton addresses legs by that \
            \ position. Settlement order is the CRONOTON's and differs: injects, then the \
            \ transfer, then the fuel LAST. \
            \ \
            \ FVT IDS AND THE TREASURY ACCOUNT ARE PARAMETERS OF THE ROW, NOT CONSTANTS HERE \
            \ -- they are read from DALOS/U|DALOS by the mint, so no mainnet id is baked in."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            [ (UDC_EmissionLeg "inject"   ouro  (at 1 emission)
                  (ref-U|DALOS::UDC_Makeid "CustodiansVault"))
              (UDC_EmissionLeg "transfer" ouro  (at 2 emission)
                  (ref-DALOS::GOV|DHV1|SC_NAME))
              (UDC_EmissionLeg "inject"   auryn snakes-auryn
                  (ref-U|DALOS::UDC_Makeid "SnakesTreasury"))
              (UDC_EmissionLeg "inject"   ouro  (at 4 emission)
                  (ref-U|DALOS::UDC_Makeid "CompanySharesTreasury"))
              (UDC_EmissionLeg "inject"   ouro  (at 5 emission)
                  (ref-U|DALOS::UDC_Makeid "OuroLpFarm"))
              (UDC_EmissionLeg "inject"   auryn subs-auryn
                  (ref-U|DALOS::UDC_Makeid "SubsidiaryTreasury"))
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
        @doc "ONE leg of one day, by its EMISSION-LEG|* position."
        (at leg (UR_OuroEmissionLegs day))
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
                    (enumerate 0 (- EMISSION-LEG|COUNT 1))) })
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
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV15} TS02-C3)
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
                (format
                    "OuroMinterStageTwo no-op -- day {} is already recorded (last minted \
                    \ day {}); nothing minted, nothing distributed"
                    [(UC_EmissionDay (at "block-height" (chain-data)))
                     (URC_OuroEmissionLastMinted)])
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
                    ;;1]Drain the source account's entire native balance onto the dispenser.
                    (ref-coin::C_Transmit STOICISM|DRAIN-SOURCE receiver amount)
                    ;;2]Wrap exactly that amount to WStoa, held by the dispenser.
                    (ref-TS01-C2::LQD|C_WrapStoa GASLESS-PATRON dispenser amount)
                    amount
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
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV10} AQP-FVT)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV15} TS02-C3)
                    ;;
                    (dispenser:string DSP1|SC_NAME)
                    ;;1+2]Drain and wrap -- the SAME function the chained step one runs.
                    (amount:decimal (A_StoicismRewardFlowStepOne))
                )
                ;;3]Inject the wrapped amount into the vault.
                (ref-TS02-C3::AQP-FVT|CC_InjectFinalize GASLESS-PATRON dispenser
                    fvt-id (ref-DALOS::UR_WrappedStoaID) amount)
                ;;4]Evict -- the FVT OWNER is the executor here, not the dispenser.
                (ref-TS02-C3::AQP-EVCT|CC_FullEvictRewards GASLESS-PATRON
                    (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id)
                (format "StoicismRewardFlow complete -- drained, wrapped, injected and evicted {} WStoa" [amount])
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

)

;; --- tables for 03_DSP+.pact (4 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table OuroEmission)
;; (create-table OuroEmission|Cursor)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/08_U_DALOS.pact ============
;; net: v2   ·   dev: v3   ;; bumped by the StoicSyntax refactor — deploy v3 then set net: v3
;; UtilityDalosGlyphsV3: already deployed and unchanged -- see LIVE_INTERFACES


;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; UtilityDalosV2: already deployed and unchanged -- see LIVE_INTERFACES


(module U|DALOS GOV
    @doc "DALOS glyph/format utility (implements UtilityDalosV2 and UtilityDalosGlyphsV3). \
        \ Defines the DALOS charset constants and helpers to build token ids/nonces, concat \
        \ with the bar separator, compute elite gas costs/discounts, split amounts, and \
        \ manage role lists. Validators enforce 162-char DALOS/Apollo account formats, \
        \ StoicTag names, decimals, fees, and token name/ticker rules."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements UtilityDalosV2)
    (implements UtilityDalosGlyphsV3)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    ;;
    (defcap GOV ()                                      (compose-capability (GOV|U|DALOS_ADMIN)))
    (defcap GOV|U|DALOS_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    ;;{G5}  functions

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    ;;{P2}  schemas
    ;;{P3}  tables
    ;;{P4}  capabilities
    ;;{P5}  functions

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;
    ;;
    (defconst DALOS|CHR_AUX
        [ " " "!" "#" "%" "&" "'" "(" ")" "*" "+" "," "-" "." "/" ":" ";" "<" "=" ">" "?" "@" "[" "]" "^" "_" "`" "{" "|" "}" "~" "‰" ]
    )
    (defconst DALOS|CHR_DIGITS
        ["0" "1" "2" "3" "4" "5" "6" "7" "8" "9"]
    )
    (defconst DALOS|CHR_CURRENCIES
        [ "Ѻ" "₿" "$" "¢" "€" "£" "¥" "₱" "₳" "∇" ]
    )
    (defconst DALOS|CHR_LATIN-B
        [ "A" "B" "C" "D" "E" "F" "G" "H" "I" "J" "K" "L" "M" "N" "O" "P" "Q" "R" "S" "T" "U" "V" "W" "X" "Y" "Z" ]
    )
    (defconst DALOS|CHR_LATIN-S
        [ "a" "b" "c" "d" "e" "f" "g" "h" "i" "j" "k" "l" "m" "n" "o" "p" "q" "r" "s" "t" "u" "v" "w" "x" "y" "z" ]
    )
    (defconst DALOS|CHR_LATIN-EXT-B
        [ "Æ" "Œ" "Á" "Ă" "Â" "Ä" "À" "Ą" "Å" "Ã" "Ć" "Č" "Ç" "Ď" "Đ" "É" "Ě" "Ê" "Ë" "È" "Ę" "Ğ" "Í" "Î" "Ï" "Ì" "Ł" "Ń" "Ñ" "Ó" "Ô" "Ö" "Ò" "Ø" "Õ" "Ř" "Ś" "Š" "Ş" "Ș" "Þ" "Ť" "Ț" "Ú" "Û" "Ü" "Ù" "Ů" "Ý" "Ÿ" "Ź" "Ž" "Ż" ]
    )
    (defconst DALOS|CHR_LATIN-EXT-S
        [ "æ" "œ" "á" "ă" "â" "ä" "à" "ą" "å" "ã" "ć" "č" "ç" "ď" "đ" "é" "ě" "ê" "ë" "è" "ę" "ğ" "í" "î" "ï" "ì" "ł" "ń" "ñ" "ó" "ô" "ö" "ò" "ø" "õ" "ř" "ś" "š" "ş" "ș" "þ" "ť" "ț" "ú" "û" "ü" "ù" "ů" "ý" "ÿ" "ź" "ž" "ż" "ß" ]
    )
    (defconst DALOS|CHR_GREEK-B
        [ "Γ" "Δ" "Θ" "Λ" "Ξ" "Π" "Σ" "Φ" "Ψ" "Ω" ]
    )
    (defconst DALOS|CHR_GREEK-S
        [ "α" "β" "γ" "δ" "ε" "ζ" "η" "θ" "ι" "κ" "λ" "μ" "ν" "ξ" "π" "ρ" "σ" "ς" "τ" "φ" "χ" "ψ" "ω" ]
    )
    (defconst DALOS|CHR_CYRILLIC-B
        [ "Б" "Д" "Ж" "З" "И" "Й" "Л" "П" "У" "Ц" "Ч" "Ш" "Щ" "Ъ" "Ы" "Ь" "Э" "Ю" "Я" ]
    )
    (defconst DALOS|CHR_CYRILLIC-S
        [ "б" "в" "д" "ж" "з" "и" "й" "к" "л" "м" "н" "п" "т" "у" "ф" "ц" "ч" "ш" "щ" "ъ" "ы" "ь" "э" "ю" "я" ]
    )
    (defconst DALOS|CHARSET
        (fold (+) []
            [
                DALOS|CHR_DIGITS
                DALOS|CHR_CURRENCIES
                DALOS|CHR_LATIN-B
                DALOS|CHR_LATIN-S
                DALOS|CHR_LATIN-EXT-B
                DALOS|CHR_LATIN-EXT-S
                DALOS|CHR_GREEK-B
                DALOS|CHR_GREEK-S
                DALOS|CHR_CYRILLIC-B
                DALOS|CHR_CYRILLIC-S
            ]
        )
    )
    (defconst DALOS|EXTENDED                            (+ DALOS|CHR_AUX DALOS|CHARSET))
    (defconst GLYPH|STOICTAG-MIN-LEN:integer            3)
    (defconst GLYPH|STOICTAG-MAX-LEN:integer            256)
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;{C2}  Simple
    ;;{C3}  Composed
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;
    ;;
    (defun UDC_Makeid:string (ticker:string)
        @doc "Creates a Token Id from a string source as the Token Ticker \
            \ using the first 12 Characters of the prev-block-hash of (chain-data) as \
            \ randomness source. \
            \ NOTE (DPDC Audit #33M, accepted/by-design, 2026-08-23): <prev-block-hash> is \
            \ block-level, identical for every tx in the same block -- not a per-tx nonce. \
            \ Two issuances with the SAME <ticker> landing in the SAME block (regardless of \
            \ caller/module -- DPDC-I, DPTF, ATS, MTX-SWP, DPOF, DPMF, SWPI all key off this \
            \ id, and all share the single BRD|BrandingTable) produce byte-identical ids and \
            \ the second hard-aborts on a raw table-insert collision. This cannot be fixed \
            \ inside this function: doing so would require this Utility (deployed before \
            \ Core) to read a Core-module table (e.g. BRD|BrandingTable) to detect/retry a \
            \ collision, which is a deploy-order violation. Accepted as-is: the failure is \
            \ atomic, self-healing (the next block has a different <prev-block-hash>), and \
            \ not exploitable beyond a same-block retry -- callers hitting this should \
            \ simply resubmit in a later block."
        (let
            (
                (dash "-")
                (twelve (take 12 (at "prev-block-hash" (chain-data))))
            )
            (concat [ticker dash twelve])
        )
    )
    (defun UDC_MakeMVXNonce:string (nonce:integer)
        @doc "Creates a MultiversX specific NFT nonce from an integer"
        (let*
            (
                (hexa:string (int-to-str 16 nonce))
                (hexalength:integer (length hexa))
            )
            (if (= (mod hexalength 2) 1 )
                (concat ["0" hexa])
                hexa
            )
        )
    )
    ;;{5.2}  Compute [UC]
    (defun UC_TenTwentyThirtyFourtySplit:[decimal] (input:decimal ip:integer)
        (let
            (
                (v1:decimal (floor (* 0.1 input) ip))
                (v2:decimal (* 2.0 v1))
                (v3:decimal (* 3.0 v1))
                (v4:decimal (- input(fold (+) 0.0 [v1 v2 v3])))
            )
            [v1 v2 v3 v4]
        )
    )
    (defun UC_StageTwoEmissionSplit:[decimal] (input:decimal ip:integer)
        @doc "Stage Two daily OURO emission split, in DESTINATION ORDER: \
            \ [custodians-20 treasury-10 snakes-5 companyshares-5 liquidity-farm-20 autostake-20 \
            \ subsidiary-20]. SEVEN shares for SIX buckets: shareholders (bucket C, 10%) is split \
            \ into two EQUAL-5% FVT destinations rather than returned as one 10% share, because \
            \ its two targets (SnakesTreasury / CompanySharesTreasury) are separate accounts. \
            \ \
            \ Mirrors UC_TenTwentyThirtyFourtySplit's discipline exactly: every share is derived \
            \ from ONE floored 10% unit `u`. snakes is a second floor (half of `u`) and \
            \ companyshares is `u - snakes`, so those two sum to EXACTLY `u` with zero dust BETWEEN \
            \ them regardless of how `u` floors — the pair behaves as one 10% share for the overall \
            \ invariant. subsidiary absorbs whatever `input` does not evenly divide into 10% units, \
            \ so the parts always sum to `input` with nothing minted-but-unassigned. \
            \ Sums to 100%: 20+10+(5+5)+20+20+20."
        (let
            (
                (u:decimal (floor (* 0.1 input) ip))           ;;one 10% unit, floored once
                (v20a:decimal (* 2.0 u))                       ;;custodians
                (v10a:decimal u)                               ;;demiourgos treasury
                (snakes:decimal (floor (* 0.5 u) ip))          ;;snakes — half of the 10% unit
                (companyshares:decimal (- u snakes))           ;;companyshares — absorbs the half-unit dust
                (v20b:decimal (* 2.0 u))                       ;;ouroboros liquidity farming
                (v20c:decimal (* 2.0 u))                       ;;autostaking — auryndex fuel
                (v20d:decimal (- input (fold (+) 0.0 [(* 2.0 u) u u (* 2.0 u) (* 2.0 u)])))
            )
            [v20a v10a snakes companyshares v20b v20c v20d]
        )
    )
    (defun UC_DirectFilterId:[string] (listoflists:[[string]] account:string)
        @doc "Helper Function needed for returning DALOS ids for Account <account>"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (result
                    (fold
                        (lambda
                            (acc:[string] item:[string])
                            (if (= (ref-U|LST::UC_LE item) account)
                                (ref-U|LST::UC_AppL acc
                                    (if (= (length item) 2)
                                        (ref-U|LST::UC_FE item)
                                        (UC_ConcatWithBar (drop -1 item))
                                    )
                                )
                                acc
                            )
                        )
                        []
                        listoflists
                    )
                )
            )
            result
        )
    )
    (defun UC_InverseFilterId:[string] (listoflists:[[string]] account:string)
        @doc "Helper Function needed for returning DALOS ids for Account <account>"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (result
                    (fold
                        (lambda
                            (acc:[string] item:[string])
                            (if (= (UC_ConcatWithBar (drop -1 item)) account)
                                (ref-U|LST::UC_AppL acc
                                    (ref-U|LST::UC_LE item)
                                )
                                acc
                            )  
                        )
                        []
                        listoflists
                    )
                )
            )
            result
        )
    )
    (defun UC_ConcatWithBar:string (input:[string])
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (b:string (ref-U|CT::CT_BAR))
                (folded-lst:[string]
                    (fold
                        (lambda
                            (acc:[string] idx:integer)
                            (if (!= idx (- (length input) 1))
                                (ref-U|LST::UC_AppL acc (+ (at idx input) b))
                                (ref-U|LST::UC_AppL acc (at idx input))
                            )
                        )
                        []
                        (enumerate 0 (- (length input) 1))
                    )
                )
            )
            (fold (+) "" folded-lst)
            
        )
    )
    (defun UC_GasCost (base-cost:decimal major:integer minor:integer native:bool)
        @doc "Computes gas costs (ignis or stoa) based on input <base-cost> and <minor> and <major> Elite Tier"
        (* (/ (- 100.0 (UC_GasDiscount major minor native)) 100.0) base-cost)
    )
    (defun UC_GasDiscount (major:integer minor:integer native:bool)
        @doc "Computes the discount applied to base gas cost \
        \ Native <true> = 24.5% Reduction maximum at Tier 7.7 for STOA Costs \
        \ Not Native <false> = 49.5% Reduction maximum at Tier 7.7 for IGNIS Costs"
        (if (= major 0)
            0.0
            (let
                (
                    (ignis:decimal (+ (* 7.0 (- (dec major) 1.0)) (dec minor)))
                )
                (if native
                    (* 0.5 ignis)
                    ignis
                )
            )
        )
    )
    (defun UC_IzCharacterANC:bool (c:string capital:bool iz-special:bool)
        @doc "Checks if a character is alphanumeric with or without Uppercase Only"
        (let*
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)

                (cl:[string] (ref-U|CT::CT_CAPITAL_LETTERS))
                (n:[string] (ref-U|CT::CT_NUMBERS))
                (ncl:[string] (ref-U|CT::CT_NON_CAPITAL_LETTERS))
                (s:[string] (ref-U|CT::CT_SPECIAL))

                (c1:bool (or (contains c cl)(contains c n)))
                (c2:bool (or c1 (contains c ncl) ))
                (c3:bool (or c1 (contains c s)))
                (c4:bool (or c3 (contains c ncl)))
            )
            (if iz-special
                (if capital c3 c4)
                (if capital c1 c2)
            )
        )
    )
    (defun UC_IzStringANC:bool (s:string capital:bool iz-special:bool)
        @doc "Checks if a string is alphanumeric with or without Uppercase Only \
        \ Uppercase Only toggle is used by setting the capital boolean to true"
        (fold
            (lambda
                (acc:bool c:string)
                (and acc (UC_IzCharacterANC c capital iz-special))
            )
            true
            (str-to-list s)
        )
    )
    (defun UCv_NewRoleList (current-lst:[string] account:string direction:bool)
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (b:string (ref-U|CT::CT_BAR))
                (l:integer (length current-lst))
                (iz-within:bool (contains account current-lst))
            )
            (if direction
                (if
                    (and (= l 1) (= current-lst [b]))
                    [account]
                    (ref-U|LST::UC_AppL current-lst account)
                )
                (do
                    (enforce iz-within "When removing an Account, it must exist within!")
                    (if
                        (and (= l 1) (!= current-lst [b]))
                        [b]
                        (ref-U|LST::UC_RemoveItem current-lst account)
                    )
                )
            )
        )
    )
    (defun UC_IzStoicTagName:bool (name:string)
        @doc "True when <name> is 3–256 chars and every glyph is in DALOS|CHARSET."
        (let 
            (
                (nlen:integer (length name))
            )
            (fold (and) true
                [
                    (>= nlen GLYPH|STOICTAG-MIN-LEN)
                    (<= nlen GLYPH|STOICTAG-MAX-LEN)
                    (fold
                        (lambda (ok:bool c:string) (and ok (contains c DALOS|CHARSET)))
                        true
                        (str-to-list name)
                    )
                ]
            )
        )
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;{5.4}  Validate [UEV/CAP]
    (defun GLYPH|UEV_DalosAccountCheck (account:string)
        @doc "Checks if a string is a valid DALOS Account, using no enforcements "
        (let
            (
                (account-len:integer (length account))
                (ouroboros:string "Ѻ")
                (sigma:string "Σ")
                (first:string (take 1 account))
                (second:string (drop 1 (take 2 account)))
                (point:string ".")
                (iz-prefix:bool (or (= first ouroboros) (= first sigma)))
            )
            (fold (and) true
                [
                    (= account-len 162)
                    iz-prefix
                    (= second point)
                    (GLYPH|UEV_MsDc (drop 2 account))
                ]
            )
        )
    )
    (defun GLYPH|UEV_DalosAccount (account:string)
        @doc "Enforces that a Dalos Account (Address) has the proper format"
        (let
            (
                (account-len:integer (length account))
                (ouroboros:string "Ѻ")
                (sigma:string "Σ")
                (first:string (take 1 account))
                (second:string (drop 1 (take 2 account)))
                (point:string ".")
            )
            (enforce (= account-len 162) "Address|Account does not conform to the DALOS Standard for Addresses|Accounts")
            (enforce-one
                "Address|Account format is invalid"
                [
                    (enforce (= first ouroboros) "Account|Address Identifier is invalid, while checking for a Standard Account|Address")
                    (enforce (= first sigma) "Account|Address Identifier is invalid, while checking for a Smart Account|Address")
                ]
            )
            (enforce (= second point) "Account|Address Format is invalid, second Character must be a <.>")
            (let
                (
                    (checkup:bool (GLYPH|UEV_MsDc (drop 2 account)))
                )
                (enforce checkup "Characters do not conform to the DALOS|CHARSET")
            )
        )
    )
    (defun GLYPH|UEV_ApolloAccountCheck (account:string smart:bool)
        @doc "True when <account> is a 162-char Apollo string: Standard ₱. or Smart Π. plus DALOS|CHARSET body."
        (let
            (
                (account-len:integer (length account))
                (apollo-standard:string "₱")
                (apollo-smart:string "Π")
                (first:string (take 1 account))
                (second:string (drop 1 (take 2 account)))
                (point:string ".")
                (iz-prefix:bool
                    (if smart
                        (= first apollo-smart)
                        (= first apollo-standard)
                    )
                )
            )
            (fold (and) true
                [
                    (= account-len 162)
                    iz-prefix
                    (= second point)
                    (GLYPH|UEV_MsDc (drop 2 account))
                ]
            )
        )
    )
    (defun GLYPH|UEV_ApolloAccount (account:string smart:bool)
        @doc "Enforces Apollo Codex identity half (Standard ₱. or Smart Π.) — same length and charset as DALOS accounts."
        (let
            (
                (account-len:integer (length account))
                (apollo-standard:string "₱")
                (apollo-smart:string "Π")
                (first:string (take 1 account))
                (second:string (drop 1 (take 2 account)))
                (point:string ".")
            )
            (enforce (= account-len 162) "Apollo account string does not conform to length 162")
            (if smart
                (enforce (= first apollo-smart) "Apollo Smart account must begin with Π")
                (enforce (= first apollo-standard) "Apollo Standard account must begin with ₱")
            )
            (enforce (= second point) "Apollo account format is invalid, second character must be <.>")
            (let
                (
                    (checkup:bool (GLYPH|UEV_MsDc (drop 2 account)))
                )
                (enforce checkup "Apollo account characters do not conform to the DALOS|CHARSET")
            )
        )
    )
    (defun GLYPH|UEV_MsDc:bool (multi-s:string)
        @doc "Enforce a multistring is part of the DALOS|CHARSET"
        (let
            (
                (str-lst:[string] (str-to-list multi-s))
            )
            (fold
                (lambda
                    (acc:bool idx:integer)
                    (let
                        (
                            (checkup:bool (contains (at idx str-lst) DALOS|CHARSET))
                        )
                        (and acc checkup)
                    )
                )
                true
                (enumerate 0 (- (length str-lst) 1))
            )
        )
    )
    (defun UEV_StoicTagName (name:string)
        @doc "Enforces CODEX StoicTag name length and DALOS|CHARSET."
        (enforce
            (UC_IzStoicTagName name)
            (format "StoicTag name {} must be 3–256 glyphs from DALOS|CHARSET" [name])
        )
    )
    (defun UEV_Decimals:bool (decimals:integer)
        @doc "Enforces the decimal size is DALOS precision conform"
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (min:integer (ref-U|CT::CT_MIN_PRECISION))
                (max:integer (ref-U|CT::CT_MAX_PRECISION))
            )
            (enforce
                (and
                    (>= decimals min)
                    (<= decimals max)
                )
                "Decimal Size is not between 2 and 24 as per DALOS Standard!"
            )
        )
    )
    (defun UEV_Fee (fee:decimal)
        @doc "Validate input decimal as a fee value"
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (fp:integer (ref-U|CT::CT_FEE_PRECISION))
            )
            (enforce
                (= (floor fee fp) fee)
                (format "The fee amount of {} is not a valid fee amount decimal wise" [fee])
            )
            (enforce
                (or
                    (or (= fee -1.0) (= fee 0.0))
                    (and (>= fee 1.0) (<= fee 999.0))
                )
                (format "The fee amount of {} is not a valid fee amount value wise" [fee])
            )
        )
    )
    (defun UEV_NameOrTicker:bool (name-ticker:string name-or-ticker:bool iz-special:bool)
        @doc "Enforces correct DALOS Token Name and/or Ticker specifications"
        (let*
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (nl (length name-ticker))
                (min:integer (ref-U|CT::CT_MIN_DESIGNATION_LENGTH))
                (max-n-standard:integer (ref-U|CT::CT_MAX_TOKEN_NAME_LENGTH))
                (max-t-standard:integer (ref-U|CT::CT_MAX_TOKEN_TICKER_LENGTH))
                (max-n-lp:integer (+ (* max-n-standard 7) 8))
                (max-t-lp:integer (+ (* max-t-standard 7) 11))
                (max-n:integer (if iz-special max-n-lp max-n-standard))
                (max-t:integer (if iz-special max-t-lp max-t-standard))
                (max:integer (if name-or-ticker max-n max-t))
            )
            (enforce
                (and
                    (>= nl min)
                    (<= nl max)
                )
            "Designation does not conform to the DALOS Name Standard for Size!"
            )
            (enforce
                (UC_IzStringANC name-ticker (not name-or-ticker) iz-special)
                "Designation does not conform character-wise"
            )
        )
    )
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]

)

