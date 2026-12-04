;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 4 of 5
;; This is STEP 4 of 5 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-3 must have run first, including the init steps between deploys.
;; 2 source file(s), 111,848 gas measured in the REPL gas model, 327,738 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   2_CITIZEN/Stage_Z/03_DSP+.pact
;;   1_SOVEREIGN/STAGE_01/2_Core/02_IGNIS.pact
;;
;; TOTAL: 0 interface(s), 2 module(s), 13 table(s)
;; What it DEPLOYS, in load order:
;;   -- 2_CITIZEN/Stage_Z/03_DSP+.pact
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
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/02_IGNIS.pact
;;      module     IGNIS
;;      table      P|T
;;      table      P|MT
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
;;
;; BUMPED V8 -> V9, 2026-12-02: VestaMinter cronoton. Mints Primal VESTA onto DSP1 (the
;; STANDARD dispenser -- PureV52/13 already granted it the Primal mint role; the smart/
;; standard split that forced IgnisDistributor's DSP1 relay does not apply here, because
;; Primal is a plain DPTF issuance, not a core DALOS-ledger token) and injects it into five
;; Standard Score Aggregators -- UnityVault 6%, VestaMakerVault 13%, StoicismVault 20%,
;; OuroLpFarm 27%, SilverStoaLpFarm 34% of a 100-VESTA/day total -- ledgered exactly like
;; OuroEmission/IgnisDistribution. UnityVault's 6% is gated at its OWN, LATER genesis block
;; (1,000,000, vs 800,000 for the other four): before it, that leg is not merely skipped, it
;; is NEVER WRITTEN to the day's ledger row at all, so the daily mint is 94 VESTA until then
;; and the row's own `legs` list is 4 long, not 5 with one forever unexecuted.
;;
;; BUMPED V10 -> V11, 2026-12-02: the FORGE LEDGER, and the AQP-DOM V2 cascade. The forge
;; now counts what it consumes and what it mints, per end form -- which is the only place in
;; the system that can. The four doors each burn ONE token and mint ANOTHER, so no DPTF
;; supply figure anywhere distinguishes `VESTA that exists because Raw was spent plainly`
;; from `VESTA that exists because Raw was frozen at 2.25x`, and the Sleeping and Frozen
;; uplifts are exactly where native VESTA supply outruns the Primal that paid for it. Paired
;; with AQP-DOM's own DOM|T|Mint ledger (the elite expansion on the way IN), the two
;; together give the expansion coefficient the owner asked for: Primal funded -> Primal
;; consumed -> native VESTA minted, each leg measured rather than inferred.
;; DispenserV11: already deployed and unchanged -- see LIVE_INTERFACES

(module DSP GOV

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements DispenserV11)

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
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV17} TS02-C3)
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
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV17} TS02-C3)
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
                                                (ref-TS02-C3:module{TalosStageTwo_ClientThreeV17} TS02-C3)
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
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV17} TS02-C3)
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
    (defschema VestaForge|LedgerSchema
        @doc "Single row, key VESTA-FORGE|CONFIG-KEY. What the forge has consumed and what it \
            \ has minted, per end form. \
            \ WHY IT CANNOT BE DERIVED FROM SUPPLIES. Each door burns ONE token and mints \
            \ ANOTHER, so DPTF's own supply figures record the movements and lose the pairing: \
            \ native VESTA supply says how much exists, never how much of it exists because \
            \ Raw was frozen at 2.25x rather than spent plainly at 1:1. And the Sleeping and \
            \ Frozen uplifts are EXACTLY where native VESTA outruns the Primal that paid for \
            \ it, so without this row the second half of the expansion is unmeasurable. \
            \ FOUR MINT COUNTERS AND NO TOTAL, deliberately: a stored total is a fifth number \
            \ that can disagree with the four, and URC_VestaForgeNativeMinted sums them for \
            \ the price of three additions. The same reasoning keeps <raw-burned> and \
            \ <condensed-burned> separate -- they are different doors, not one input."
        raw-burned:decimal
        condensed-burned:decimal
        plain-minted:decimal
        sleeping-minted:decimal
        frozen-minted:decimal
        blessed-minted:decimal)
    ;;{2}
    (deftable VestaForge|Config:{VestaForge|ConfigSchema})
    (deftable VestaForge|Ledger:{VestaForge|LedgerSchema})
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
    ;;
    ;;FOUR DOORS, FOUR CAPABILITIES, AND THAT IS A CORRECTION. Owner ruling, 2026-12-02:
    ;;
    ;;  "each of the 4 forge functions must have its own evented capability, it should expose
    ;;   how much input and how much output is coming out of this execution. all validation
    ;;   functions must sit in the capability. it is not stoic syntax to run UEV functions in
    ;;   the C_ functions."
    ;;
    ;;These replace a single shared `DSP|C>FORGE-VESTA` that took an <output-form> STRING to say
    ;;which door it was. One event for four operations means an indexer has to parse a string to
    ;;tell a sleep from a freeze, and a capability that serves four callers can hold only the
    ;;validations ALL FOUR share -- which is why the tier floor and the year cap had drifted out
    ;;into the function bodies in the first place. Four capabilities carry four validation sets.
    ;;
    ;;EVERY REFUSAL LIVES HERE NOW. The bodies below call no UEV_ and enforce nothing.
    (defcap DSP|C>MINT-VESTA
        (executor:string input-id:string input-amount:decimal
         output-id:string output-amount:decimal)
        @doc "RAW -> VESTA, 1:1. Announces both amounts even though they are equal: an indexer \
            \ reading only this event must not have to know the multiplier to reconstruct the \
            \ operation, and the day a plain forge stops being 1:1 the event already says so."
        @event
        (compose-capability (SECURE))
        (compose-capability (DSP|VESTA-FORGE-GOV))
        (UEV_VestaForgeConfigured)
    )
    (defcap DSP|C>MINT-SLEEPING-VESTA
        (executor:string input-id:string input-amount:decimal
         output-id:string output-amount:decimal years:integer)
        @doc "RAW -> VESTA asleep for <years>. Carries the TERM as well as the two amounts, \
            \ because the uplift is a function of it and the pair alone would leave an indexer \
            \ unable to say why 100 became 119.7."
        @event
        (compose-capability (SECURE))
        (compose-capability (DSP|VESTA-FORGE-GOV))
        (UEV_VestaForgeConfigured)
        (UEV_VestaSleepYears executor years)
    )
    (defcap DSP|C>MINT-FROZEN-VESTA
        (executor:string input-id:string input-amount:decimal
         output-id:string output-amount:decimal)
        @doc "RAW -> VESTA frozen. No term: the multiplier is the Elite tier and nothing else. \
            \ THE TIER-3 FLOOR IS ENFORCED HERE, not inside the multiplier. Below tier 3 there \
            \ is no frozen door at all, and 'cannot freeze' is a different answer from 'freeze \
            \ at no uplift' -- only one of those is a multiplier, so only one of them belongs \
            \ in a compute function."
        @event
        (compose-capability (SECURE))
        (compose-capability (DSP|VESTA-FORGE-GOV))
        (UEV_VestaForgeConfigured)
        (UEV_VestaFrozenTier executor)
    )
    (defcap DSP|C>MINT-BLESSED-VESTA
        (executor:string input-id:string input-amount:decimal
         output-id:string output-amount:decimal)
        @doc "CONDENSED -> BLESSED VESTA, 1:1. The only door Condensed has, and the only one \
            \ that does not take Raw -- which is why it has its own capability rather than a \
            \ shared one discriminated by a token id."
        @event
        (compose-capability (SECURE))
        (compose-capability (DSP|VESTA-FORGE-GOV))
        (UEV_VestaForgeConfigured)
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
    (defun UDC_VestaForgeLedger:object{VestaForge|LedgerSchema}
        (
            raw-burned:decimal
            condensed-burned:decimal
            plain-minted:decimal
            sleeping-minted:decimal
            frozen-minted:decimal
            blessed-minted:decimal
        )
        @doc "Core constructor for object{VestaForge|LedgerSchema}."
        {"raw-burned"       : raw-burned
        ,"condensed-burned" : condensed-burned
        ,"plain-minted"     : plain-minted
        ,"sleeping-minted"  : sleeping-minted
        ,"frozen-minted"    : frozen-minted
        ,"blessed-minted"   : blessed-minted}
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
    (defun UR_VestaForgeLedger:object{VestaForge|LedgerSchema} ()
        @doc "The whole forge ledger row, zeroed before the first forge. Module-only by the \
            \ interface object-return rule. \
            \ WITH-DEFAULT-READ IS WHY THIS NEEDS NO BACKFILL AND NO ARMING STEP: the row is \
            \ created by the first door that fires. A new FIELD on the existing config row \
            \ could not have offered that -- with-default-read defaults an absent ROW, never \
            \ an absent FIELD -- which is the whole reason this is a second table."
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
        @doc "Cumulative RAW VESTA consumed, across all three Raw doors."
        (at "raw-burned" (UR_VestaForgeLedger))
    )
    (defun UR_VestaCondensedBurned:decimal ()
        @doc "Cumulative CONDENSED VESTA consumed. One door only -- Blessed."
        (at "condensed-burned" (UR_VestaForgeLedger))
    )
    (defun UR_VestaPlainMinted:decimal ()
        @doc "Cumulative native VESTA minted through the plain 1:1 door -- the only end form \
            \ that is spendable on arrival."
        (at "plain-minted" (UR_VestaForgeLedger))
    )
    (defun UR_VestaSleepingMinted:decimal ()
        @doc "Cumulative native VESTA minted and put to sleep. ESCROWED ON VST, not circulating."
        (at "sleeping-minted" (UR_VestaForgeLedger))
    )
    (defun UR_VestaFrozenMinted:decimal ()
        @doc "Cumulative native VESTA minted and frozen. The largest uplift (1.40x-2.25x) and \
            \ one-way -- there is no C_Unfreeze, so none of it ever returns."
        (at "frozen-minted" (UR_VestaForgeLedger))
    )
    (defun UR_VestaBlessedMinted:decimal ()
        @doc "Cumulative native VESTA minted and blessed. 1:1 and one-way."
        (at "blessed-minted" (UR_VestaForgeLedger))
    )

    (defun URC_VestaMaxSleepYears:integer (account:string)
        @doc "The most whole years <account> may CHOOSE to sleep for, from its Elite tier. \
            \ ZERO MEANS NO SLEEPING DOOR AT ALL -- all of tier 1, and tier 2 up to ST3 -- \
            \ which is why AQP-DOM::UC_MaxSleepYears needs no separate permission rule: a \
            \ zero maximum refuses every year through UEV_VestaSleepYears' own range check."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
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
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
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
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
            )
            (UC_VestaForgeOutput amount
                (ref-DOM::UCv_FrozenMultiplier
                    (ref-DALOS::UR_Elite-Tier-Major account)
                    (ref-DALOS::UR_Elite-Tier-Minor account))
                (ref-DPTF::UR_Decimals (UR_VestaNativeId)))
        )
    )
    ;;
    ;;
    ;;THE SAFE DERIVATIONS -- why they exist, because the need is not obvious.
    ;;
    ;;The owner's ruling puts every validation in the capability, and the capability must also
    ;;ANNOUNCE the output amount. Those two pull against each other: the output has to be derived
    ;;BEFORE the capability is acquired (it is an argument to it), so the derivation runs while
    ;;nothing has been validated yet. If the derivation can throw, it becomes a validation in the
    ;;function body -- exactly what the ruling forbids -- and it throws with the WRONG message,
    ;;since the generic "1..25" refusal would beat the capability's tier-aware one.
    ;;
    ;;So every reader a door calls before `with-capability` is total: it returns zero or an empty
    ;;id rather than refusing, and the capability does all the refusing. Nothing is skipped; the
    ;;refusals simply all happen in one place, which is the point of the ruling.
    (defun URC_VestaForgeIds:[string] ()
        @doc "[primal raw condensed native], or four empty strings when the forge is unarmed. \
            \ TOTAL: a default read, so it cannot fault on an unconfigured forge the way the \
            \ per-field UR_ readers do."
        (with-default-read VestaForge|Config VESTA-FORGE|CONFIG-KEY
            { "primal-id" : "", "raw-id" : "", "condensed-id" : "", "native-id" : "" }
            { "primal-id" := p, "raw-id" := r, "condensed-id" := c, "native-id" := n }
            [p r c n])
    )
    (defun URC_VestaNativePrecision:integer ()
        @doc "Native VESTA's decimals, or 0 when the forge is unarmed. TOTAL, for the same \
            \ reason as URC_VestaForgeIds -- DPTF::UR_Decimals on an empty id would fault."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (native:string (at 3 (URC_VestaForgeIds)))
            )
            (if (= native "") 0 (ref-DPTF::UR_Decimals native))
        )
    )
    (defun URC_VestaSleepingOutputSafe:decimal (amount:decimal years:integer)
        @doc "What <amount> of Raw forges into when slept for <years>, or 0.0 when <years> is \
            \ outside 1..25 or the forge is unarmed. TOTAL, so UEV_VestaSleepYears in the \
            \ capability owns every refusal and gets to phrase it with the account's own cap."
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
        @doc "What <amount> of Raw forges into when frozen, or 0.0 below Elite tier 3. TOTAL, \
            \ so UEV_VestaFrozenTier in the capability owns the refusal -- see that function \
            \ for why 'cannot freeze' must not be spelled as a zero multiplier."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Total forge input consumed: Raw plus Condensed. The denominator of the forge's \
            \ own uplift, and the figure to set against AQP-DOM's base-paid + bonus-minted -- \
            \ the two should agree to whatever Primal has been collected but not yet forged."
        (let
            (
                (row:object{VestaForge|LedgerSchema} (UR_VestaForgeLedger))
            )
            (+ (at "raw-burned" row) (at "condensed-burned" row))
        )
    )
    (defun URC_VestaForgeNativeMinted:decimal ()
        @doc "Total native VESTA minted by the forge, summed over the four end forms. SUMMED \
            \ AND NOT STORED: a fifth counter is a number that can disagree with the four."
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
        @doc "The forge's own expansion: native VESTA minted over forge input consumed. 1.0 if \
            \ every forger took a plain or blessed door; up to 2.25 if every one of them \
            \ froze at the top tier. \
            \ THE SECOND HALF OF THE EXPANSION COEFFICIENT. The first half is \
            \ AQP-DOM::URC_MintExpansion, the elite multiplier applied on the way IN; this is \
            \ the Sleeping/Frozen uplift applied on the way OUT. Multiplied together they are \
            \ how much native VESTA exists per unit of nominal emission, which is the only \
            \ figure that answers 'how fast is VESTA supply growing'. \
            \ Answers 1.0 before the first forge rather than faulting on a zero divisor."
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
        @doc "Elite tier 3 or above, or there is no frozen door. \
            \ LIFTED OUT OF UCv_FrozenMultiplier'S OWN ENFORCE so the refusal happens in the \
            \ capability with every other one. The multiplier keeps its enforce -- it is \
            \ intrinsic to that computation and other callers rely on it -- but a door must \
            \ not reach it to find out whether it may open."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (major:integer (ref-DALOS::UR_Elite-Tier-Major account))
            )
            (enforce (>= major 3)
                (format
                    "Frozen VESTA requires Elite tier 3 or above; this account is tier {}"
                    [major]))
        )
    )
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
    (defun WI_VestaForgeLedger:string
        (raw-burned:decimal condensed-burned:decimal plain-minted:decimal
         sleeping-minted:decimal frozen-minted:decimal blessed-minted:decimal)
        @doc "Accumulate one forge into the ledger. Each door passes its own two figures and \
            \ zero everywhere else, so the counters stay per end form and no door can \
            \ accidentally credit another's column. \
            \ WRITE, not INSERT or UPDATE: the first forge has no row to update and every \
            \ later one has no row to insert. The read goes through UR_VestaForgeLedger so the \
            \ defaulting lives in exactly one place. \
            \ require SECURE -- granted by each of the four door capabilities, which is also \
            \ what makes this unreachable except from a door that actually moved the value."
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
    ;;THE FOUR DOORS. Owner ruling, 2026-12-02, and the shape below is the ruling:
    ;;
    ;;  "all the Talos function transfer mint transfer must be in the C_ function ... This whole
    ;;   flow of talos functions must be visible in the C_ function one after another step by
    ;;   step ... We do all computations in the C_ function, then we pass them to the capability
    ;;   to expose them, we run in the capability all the validation and composing of other
    ;;   capabilities needed. then in the body of the C_ function we simply take all the steps
    ;;   one by one, and numerotate them."
    ;;
    ;;WHAT THIS REPLACES, and why the old shape was worse. Three of the five legs lived inside a
    ;;shared `XI_VestaForgeBurnAndMint`, so a reader of `C_MintSleepingVesta` saw TWO calls -- a
    ;;helper and a sleep -- and had to open another function to learn that a transfer, a burn and
    ;;a mint happened in between. The helper saved nine lines across four doors and cost every
    ;;reader the flow. It is gone; each door now reads top to bottom as what it does.
    ;;
    ;;NOTHING MOVED BETWEEN ACCOUNTS THAT DID NOT MOVE BEFORE. The legs are the same calls in the
    ;;same order with the same arguments -- `REPL/modules/VESTA-FORGE.repl` asserts the same
    ;;balances, the same supplies and the same conduit-is-flat invariant it always did.
    (defun C_MintVesta:string (patron:string executor:string amount:decimal)
        @doc "RAW VESTA -> VESTA, one for one. The plain door: no uplift, no lock, no tier \
            \ requirement, open to every holder of Raw at any Elite tier. \
            \ \
            \ Executor: ENFORCED INDIRECTLY, by step 1 -- TS01-C1::DPTF|C_Transfer -> \
            \ TFT::C_Transfer -> DPTF|C>X-TRANSFER -> CAP_EnforceAccountOwnership. No executee. \
            \ (patron/executor canon 2.2, indirect route named.) \
            \ \
            \ The multiplier is a literal 1.0 rather than an absent term, so this door prices \
            \ through UC_VestaForgeOutput like the other three and the floor-to-precision \
            \ behaviour cannot differ between them."
        (let*
            (
                (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                (ids:[string] (URC_VestaForgeIds))
                (raw:string (at 1 ids))
                (native:string (at 3 ids))
                (out:decimal (UC_VestaForgeOutput amount 1.0 (URC_VestaNativePrecision)))
            )
            (with-capability (DSP|C>MINT-VESTA executor raw amount native out)
                ;;1]The forger hands the Raw VESTA to the Dispenser.
                ;;  MOVED BEFORE IT IS BURNED, and it has to be: DPTF|C>BURN enforces
                ;;  UEV_AccountBurnState on the account being DEBITED, so burning straight out
                ;;  of <executor> would need every Raw holder to carry a burn role on Raw.
                (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT raw amount true)
                ;;2]The Dispenser burns it -- a forge input is consumed, never held.
                (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT raw amount)
                ;;3]The Dispenser mints the native VESTA the forger paid for.
                (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native out false)
                ;;4]And hands it on. The conduit ends the call flat.
                (ref-TS01-C1::DPTF|C_Transfer patron VESTA-FORGE|CONDUIT executor native out true)
                ;;5]And the ledger records what this door consumed and what it created.
                (WI_VestaForgeLedger amount 0.0 out 0.0 0.0 0.0)
                (format "Forged {} RAW VESTA into {} VESTA" [amount out])
            )
        )
    )
    (defun C_MintSleepingVesta:string
        (patron:string executor:string amount:decimal years:integer)
        @doc "RAW VESTA -> SLEEPING VESTA. Burns <amount> Raw, mints amount x VM(<years>) \
            \ native VESTA, and puts ALL of it to sleep for <years> whole years with \
            \ <executor> as the beneficiary. VST escrows the VESTA on VST|SC_NAME and issues \
            \ a DPOF nonce whose immutable meta-data carries the release date. \
            \ \
            \ Executor: ENFORCED INDIRECTLY, by step 1 -- see C_MintVesta's own note. \
            \ \
            \ THE UPLIFT IS A PRICE, NOT A BONUS. Forging 100 Raw into 119.7 Sleeping VESTA \
            \ does not put 119.7 spendable VESTA into circulation; it locks 119.7 away and \
            \ issues a dated claim on it. \
            \ \
            \ THE YEAR CAP IS THE CAPABILITY'S, not this body's. <years> derives <out>, which \
            \ is an ARGUMENT to the capability -- so the derivation has to run first, and it is \
            \ TOTAL (URC_VestaSleepingOutputSafe returns 0.0 out of range) precisely so that it \
            \ cannot refuse before UEV_VestaSleepYears gets to refuse properly."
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
                ;;1]The forger hands the Raw VESTA to the Dispenser.
                (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT raw amount true)
                ;;2]The Dispenser burns it.
                (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT raw amount)
                ;;3]The Dispenser mints the uplifted native VESTA.
                (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native out false)
                ;;4]And puts ALL of it to sleep for <years>, with the forger as beneficiary.
                ;;  VST escrows the VESTA and hands back the DPOF claim; there is no separate
                ;;  step 5 handing a token on, because C_Sleep credits <executor> directly.
                (ref-TS01-C2::VST|C_Sleep patron VESTA-FORGE|CONDUIT executor native out
                    (* years VESTA-FORGE|SECONDS-PER-YEAR))
                ;;5]And the ledger records what this door consumed and what it created.
                (WI_VestaForgeLedger amount 0.0 0.0 out 0.0 0.0)
                (format "Forged {} RAW VESTA into {} VESTA, asleep for {} year(s)"
                    [amount out years])
            )
        )
    )
    (defun C_MintFrozenVesta:string (patron:string executor:string amount:decimal)
        @doc "RAW VESTA -> FROZEN VESTA. Burns <amount> Raw, mints amount x FM(tier) native \
            \ VESTA, and freezes all of it to <executor>. \
            \ \
            \ Executor: ENFORCED INDIRECTLY, by step 1 -- see C_MintVesta's own note. \
            \ \
            \ NO DURATION AND NO CHOICE: the multiplier is the account's Elite tier and \
            \ nothing else, and below tier 3 there is no frozen door at all -- refused by \
            \ UEV_VestaFrozenTier in the capability, which names the account's own tier. \
            \ FREEZING IS ONE-WAY -- VST has no C_Unfreeze -- so the escrowed VESTA never \
            \ comes back, which is exactly what the 1.40x-to-2.25x uplift is paying for."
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
                ;;1]The forger hands the Raw VESTA to the Dispenser.
                (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT raw amount true)
                ;;2]The Dispenser burns it.
                (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT raw amount)
                ;;3]The Dispenser mints the uplifted native VESTA.
                (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native out false)
                ;;4]And freezes all of it to the forger. One-way.
                (ref-TS01-C2::VST|C_Freeze patron VESTA-FORGE|CONDUIT executor native out)
                ;;5]And the ledger records what this door consumed and what it created.
                (WI_VestaForgeLedger amount 0.0 0.0 0.0 out 0.0)
                (format "Forged {} RAW VESTA into {} FROZEN VESTA" [amount out])
            )
        )
    )
    (defun C_MintBlessedVesta:string (patron:string executor:string amount:decimal)
        @doc "CONDENSED VESTA -> BLESSED VESTA, one for one. \
            \ \
            \ Executor: ENFORCED INDIRECTLY, by step 1 -- see C_MintVesta's own note. \
            \ \
            \ THE ONLY DOOR CONDENSED HAS, and the only door that does not take Raw. No \
            \ uplift and no tier requirement: Condensed is already the above-dominance half \
            \ of a payout, so it has already been earned at a premium. \
            \ Blessing is one-way like freezing -- there is no C_Unbless."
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
                ;;1]The forger hands the Condensed VESTA to the Dispenser.
                (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT
                    condensed amount true)
                ;;2]The Dispenser burns it.
                (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT condensed amount)
                ;;3]The Dispenser mints the native VESTA it bought.
                (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native out false)
                ;;4]And blesses all of it to the forger. One-way.
                (ref-TS01-C2::VST|C_Bless patron VESTA-FORGE|CONDUIT executor native out)
                ;;5]And the ledger records what this door consumed and what it created.
                (WI_VestaForgeLedger 0.0 amount 0.0 0.0 0.0 out)
                (format "Forged {} CONDENSED VESTA into {} BLESSED VESTA" [amount out])
            )
        )
    )

    ;;<=========================================================================>
    ;;
    ;;  [VestaMinter SubModule]
    ;;<=========================================================================>
    ;;{3}
    ;; Mints Primal VESTA onto DSP1 (the standard dispenser; PureV52/13 already granted it \
    ;; the Primal mint role) and injects it into five Standard Score Aggregators. 100
    ;; PVESTA/day once UnityVault is active (from block 1,000,000); 94/day before that, since
    ;; UnityVault's 6% leg is not merely skipped before its own genesis, it is NEVER WRITTEN
    ;; to the day's row at all -- `(length legs)` is 4 before block 1,000,000 and 5 from it
    ;; onward, which is the one way this ledger's row shape differs from the other two.
    ;;
    ;; LEDGERED, same shape as OuroEmission/IgnisDistribution: each leg's amount is FIXED at
    ;; record time, never re-derived, so a leg settled hours or days late still pays exactly
    ;; what that day's row said. SIMPLER than both of those in one respect -- every share is
    ;; a FLAT PERCENT OF A FIXED CONCEPTUAL 100, not a ratio rescaled from a moving total, so
    ;; no dust-absorption leg is needed: 13+20+27+34=94 and +6=100 EXACTLY, every one of the
    ;; five already a whole PVESTA unit (24 decimals of headroom either way).
    ;;
    ;; ONE KIND, "inject", straight out of DSP1 -- a STANDARD account, so (unlike
    ;; IgnisDistributor's Autostake leg, which needed a relay off a SMART one) nothing stands
    ;; between the mint and the five injects.
    ;;
    ;; TARGET IDS ARE HARDCODED LITERALS, confirmed live in Deploy/PureV52/README.md
    ;; (transaction 14's table) and Deploy/PureV52/18_MANUAL_add-vestamaker-primal-lane.pact
    ;; (VestaMakerVault's own probe) -- same reasoning as IGNIS-DIST|*: none of these five is
    ;; re-derivable after the block it was created in, and all five already exist.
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
    (defconst VESTA-MINT|OURO-LP-FARM:string "OuroLpFarm-x_P-KU2bWWt9")
    (defconst VESTA-MINT|SILVER-STOA-LP-FARM:string "SilverStoaLpFarm-TauC554dYjI9")
    (defconst VESTA-MINT-LEG|VESTAMAKER:integer 1)
    (defconst VESTA-MINT-LEG|STOICISM:integer 2)
    (defconst VESTA-MINT-LEG|OUROLPFARM:integer 3)
    (defconst VESTA-MINT-LEG|SILVERSTOALPFARM:integer 4)
    (defconst VESTA-MINT-LEG|UNITY:integer 5)
    ;;{2}
    (defschema VestaEmissionLeg|Schema
        @doc "One distribution obligation, same shape as EmissionLeg|Schema and \
            \ IgnisDistributionLeg|Schema. `kind` is always \"inject\" today -- carried as a \
            \ field rather than dropped, so a future kind (a fuel leg, say) costs no schema \
            \ migration."
        kind:string
        rt-id:string
        amount:decimal
        target:string
        executed:bool)
    (defschema VestaEmission|Schema
        @doc "One day's VESTA emission record. `legs` is FOUR long before UnityVault's \
            \ genesis and FIVE from it onward -- the only ledger in this module whose row \
            \ shape changes day to day."
        day:integer
        block-height:integer
        amount:decimal
        legs:[object{VestaEmissionLeg|Schema}])
    (defschema VestaEmission|CursorSchema
        @doc "Two gapless high-water marks, same shape as OuroEmission|CursorSchema."
        last-recorded-day:integer
        last-settled-day:integer)
    ;;{2}
    (deftable VestaEmission:{VestaEmission|Schema})
    (deftable VestaEmission|Cursor:{VestaEmission|CursorSchema})
    ;;<==========>
    ;;CAPABILITIES
    (defcap DSP|VESTA-MINTER-RECORD ()
        @doc "Gates minting + writing one day's VESTA emission row. Composes GOV|DSP_ADMIN \
            \ only -- the mint itself is authorized by DSP1's own account guard inside \
            \ DPTF|C_Mint; this cap only proves the call is the blessed flow."
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    (defcap DSP|VESTA-MINTER-SETTLE (day:integer leg:integer)
        @doc "Gates settling one leg of one day's VESTA emission. Composes GOV|DSP_ADMIN \
            \ only -- the actual movement is authorized by DSP1's own account guard inside \
            \ CC_Inject (a STANDARD account, same as every other DSP1-sourced inject in this \
            \ module); this cap only proves the call is the blessed flow."
        @event
        (compose-capability (GOV|DSP_ADMIN))
    )
    ;;<=======>
    ;;FUNCTIONS
    (defun UC_VestaEmissionDay:integer (block-height:integer)
        @doc "Which day-bracket <block-height> falls in, 0 before genesis. Its OWN pure \
            \ compute, deliberately not UC_EmissionDay/UC_IgnisDistributionDay -- same \
            \ 2,880-block bracket width (a chain-cadence fact, safe to share), independent \
            \ genesis constant (a policy choice, not safe to share even though it is 800000 \
            \ in all three today)."
        (if (< block-height VESTA-MINT|GENESIS-BLOCK)
            0
            (+ 1 (/ (- block-height VESTA-MINT|GENESIS-BLOCK) OURO|EMISSION-BLOCKS-PER-DAY))
        )
    )
    (defun UDC_VestaEmissionLegs:[object{VestaEmissionLeg|Schema}]
        (primal-id:string unity-active:bool)
        @doc "Builds the day's leg rows. FOUR when <unity-active> is false, FIVE when true -- \
            \ UnityVault's leg is APPENDED, never zeroed, so a pre-genesis day's row has no \
            \ fifth element to ever execute rather than one that starts executed:false and \
            \ stays that way forever."
        (let
            (
                (four:[object{VestaEmissionLeg|Schema}]
                    [
                      { "kind" : "inject", "rt-id" : primal-id, "amount" : 13.0
                      , "target" : VESTA-MINT|VESTAMAKER-VAULT, "executed" : false }
                      { "kind" : "inject", "rt-id" : primal-id, "amount" : 20.0
                      , "target" : VESTA-MINT|STOICISM-VAULT, "executed" : false }
                      { "kind" : "inject", "rt-id" : primal-id, "amount" : 27.0
                      , "target" : VESTA-MINT|OURO-LP-FARM, "executed" : false }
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
        @doc "One day's emission record. POINT READ. Fails if the day was never recorded; \
            \ use URC_VestaEmissionLastRecorded to know how far it goes."
        (read VestaEmission (int-to-str 10 day))
    )
    (defun UR_VestaEmissionLegs:[object{VestaEmissionLeg|Schema}] (day:integer)
        @doc "The day's distribution obligations, in row order -- FOUR or FIVE long, see \
            \ VestaEmission|Schema's own doc."
        (at "legs" (UR_VestaEmissionDay day))
    )
    (defun UR_VestaEmissionLeg:object{VestaEmissionLeg|Schema} (day:integer leg:integer)
        @doc "ONE leg of one day, by its VESTA-MINT-LEG|* NUMBER. Callers MUST check \
            \ URC_VestaEmissionLegExists first on a day that might predate UnityVault's \
            \ genesis -- leg 5 on a four-leg day is a raw out-of-bounds read, not a friendly \
            \ refusal, because the valid range is STATE-DEPENDENT (today's own row length) \
            \ and so cannot be a UCv_-style fixed argument-domain enforce the way \
            \ UCv_EmissionLegIndex/UCv_IgnisDistributionLegIndex's bounds are."
        (at (- leg 1) (UR_VestaEmissionLegs day))
    )
    (defun URC_VestaEmissionLegExists:bool (day:integer leg:integer)
        @doc "Does leg <leg> exist in day <day>'s row at all? False for leg 5 (UNITY) on any \
            \ day recorded before UnityVault's genesis -- the question AA_VestaMinterLeg asks \
            \ before it ever calls UR_VestaEmissionLeg."
        (<= leg (length (UR_VestaEmissionLegs day)))
    )
    (defun URC_VestaEmissionLegExecuted:bool (day:integer leg:integer)
        @doc "Has this leg already been settled? False (not an error) for a leg that does \
            \ not exist in this day's row at all -- URC_VestaEmissionLegExists is the \
            \ question that tells the two apart."
        (and (URC_VestaEmissionLegExists day leg) (at "executed" (UR_VestaEmissionLeg day leg)))
    )
    (defun URC_VestaEmissionOutstanding:[object{VestaEmissionLeg|Schema}] (day:integer)
        @doc "The legs of this day that are STILL OWED. Empty means the day is fully \
            \ distributed -- whether that day has four legs or five."
        (filter
            (lambda (l:object{VestaEmissionLeg|Schema}) (not (at "executed" l)))
            (UR_VestaEmissionLegs day))
    )
    (defun URC_VestaEmissionSettled:bool (day:integer)
        @doc "True when every leg of this day -- however many it has -- has been settled."
        (= 0 (length (URC_VestaEmissionOutstanding day)))
    )
    (defun URC_VestaEmissionLastRecorded:integer ()
        @doc "The highest day-bracket already recorded, 0 before the first mint."
        (with-default-read VestaEmission|Cursor "cursor"
            { "last-recorded-day" : 0 }
            { "last-recorded-day" := d }
            d
        )
    )
    (defun URC_VestaEmissionLastSettled:integer ()
        @doc "The highest day whose distribution is COMPLETE. 0 before the first one. \
            \ Gapless by construction, same as the other two ledgers' own cursors."
        (with-default-read VestaEmission|Cursor "cursor"
            { "last-settled-day" : 0 }
            { "last-settled-day" := d }
            d
        )
    )
    (defun URC_VestaEmissionFirstUnsettled:integer ()
        @doc "The OLDEST day that is recorded but not fully distributed, or 0 when there is \
            \ no outstanding debt. THIS IS WHAT THE CRONOTON'S SETTLEMENT STEPS CALL."
        (let
            (
                (next:integer (+ 1 (URC_VestaEmissionLastSettled)))
            )
            (if (> next (URC_VestaEmissionLastRecorded)) 0 next)
        )
    )
    ;;Protection: Class 3 — Custom: DSP|VESTA-MINTER-RECORD
    (defun XI_RecordVestaEmission
        (day:integer block-height:integer amount:decimal legs:[object{VestaEmissionLeg|Schema}])
        @doc "Write one day's VESTA emission record and advance the recorded cursor. INSERT, \
            \ never update -- a day is recorded once and the row is the proof it happened."
        (require-capability (DSP|VESTA-MINTER-RECORD))
        (insert VestaEmission (int-to-str 10 day)
            { "day" : day
            , "block-height" : block-height
            , "amount" : amount
            , "legs" : legs })
        (write VestaEmission|Cursor "cursor"
            { "last-recorded-day" : day
            ;;PRESERVED, never reset: the settled mark is the settlement's own business.
            , "last-settled-day" : (URC_VestaEmissionLastSettled) })
    )
    ;;Protection: Class 3 — Custom: DSP|VESTA-MINTER-SETTLE
    (defun XI_MarkVestaEmissionLeg (day:integer leg:integer)
        @doc "Record that one leg of one day's emission has been PAID, and advance the \
            \ settled high-water mark if that completed the day. Same co-location safety \
            \ property as XI_MarkOuroEmissionLeg/XI_MarkIgnisDistributionLeg: called in the \
            \ SAME transaction as the payment, by AA_VestaMinterLeg and only by it."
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
            ;;Reads the row written one form above, so `settled` already counts this leg.
            , "last-settled-day" :
                (if (and (URC_VestaEmissionSettled day)
                         (= day (+ 1 (URC_VestaEmissionLastSettled))))
                    day
                    (URC_VestaEmissionLastSettled)) })
    )
    (defun A_VestaMinterRecord:[decimal] ()
        @doc "CORE: mint today's PVESTA (94 or 100, by UnityVault's own genesis) and write \
            \ the day's split as a ledger row, exactly ONCE per day-bracket. Returns [] on \
            \ every no-op (pre-genesis, or already recorded for this bracket) and \
            \ [amount-minted] once a row is written. Called by BOTH the single-tx FullFlow \
            \ and the chained StepZero reporter, so the two paths cannot drift."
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
        @doc "STEP 0 OF THE CRONOTON: run the record, and SAY WHAT HAPPENED. A thin reporter \
            \ over A_VestaMinterRecord, which it calls and does not copy -- same split \
            \ discipline A_OuroMinterStageTwoStepZero/A_IgnisDistributorStepZero use."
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
    (defun AA_VestaMinterLeg:string (day:integer leg:integer)
        @doc "Settle ONE leg of ONE day's VESTA emission, and mark it settled, in ONE \
            \ transaction. Same shape as AA_OuroMinterStageTwoLeg/AA_IgnisDistributorLeg: the \
            \ amount/token/target come from the row RECORD wrote and are never re-derived, \
            \ idempotent and silent on an already-settled leg, a not-yet-due day, OR a leg \
            \ that does not exist in this day's row at all (UnityVault, on a pre-genesis \
            \ day). \
            \ \
            \ ONE KIND ONLY: \"inject\", straight out of DSP1 -- a STANDARD account, so \
            \ (unlike IgnisDistributor's Autostake leg) no relay is ever needed here. \
            \ \
            \ AA_: CC_Inject is a heavy scan."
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
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV17} TS02-C3)
                        (l:object{VestaEmissionLeg|Schema} (UR_VestaEmissionLeg day leg))
                    )
                    (let
                        (
                            (rt:string (at "rt-id" l))
                            (amount:decimal (at "amount" l))
                            (target:string (at "target" l))
                        )
                        (ref-TS02-C3::AQP-FVT|CC_Inject
                            GASLESS-PATRON DSP1|SC_NAME target rt amount)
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
        @doc "The whole VestaMinter flow in ONE transaction: record, then every leg that \
            \ exists this day (four before UnityVault's genesis, five from it onward). Calls \
            \ A_VestaMinterRecord and AA_VestaMinterLeg and copies neither, so the single-tx \
            \ and chained variants run the SAME code and cannot drift. \
            \ \
            \ EXPECTED TO BE REFUSED FOR GAS ON A MINT DAY, same reasoning as the other two \
            \ ledgered flows: khronoton's try-single-tx-first treats a gas refusal as 'does \
            \ not fit' and falls through to the chain with no fire recorded. \
            \ \
            \ AA_: CC_Inject is a heavy scan, reached up to five times."
        (let
            (
                (r:[decimal] (A_VestaMinterRecord))
            )
            (if (= 0 (length r))
                ;;THE SAME TWO CASES STEP ZERO REPORTS, worded identically.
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
                        (day:integer (URC_VestaEmissionLastRecorded))
                        (n:integer (length (UR_VestaEmissionLegs (URC_VestaEmissionLastRecorded))))
                    )
                    (map
                        (lambda (leg:integer) (AA_VestaMinterLeg day leg))
                        (enumerate 1 n))
                    (format
                        "VestaMinter day {} complete -- {} PVESTA minted, {} leg(s) outstanding"
                        [day (at 0 r) (length (URC_VestaEmissionOutstanding day))])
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

;; ===== 1_SOVEREIGN/STAGE_01/2_Core/02_IGNIS.pact ===================

;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; IgnisCollectorV4: already deployed and unchanged -- see LIVE_INTERFACES


;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; OuronetInfoV4: already deployed and unchanged -- see LIVE_INTERFACES


(module IGNIS GOV
    @doc "IGNIS — the virtual-chain gas collector, implementing IgnisCollectorV3 and \
        \ OuronetInfoV2. It compresses and primes OutputCumulators into per-interactor \
        \ charges, splitting a GAS_QUARTER cut between smart-account interactors and the \
        \ principal; XE_CollectIgnis debits the patron and credits collectors via DALOS balance \
        \ updates, while STOA collection splits native STOA 10/20/30/40 across \
        \ Demiourgos/Dalos/maintenance/Ouroboros. Also hosts shared cost/format helpers and \
        \ the DALOS per-op tier cost readers."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements IgnisCollectorV4)
    (implements OuronetInfoV4)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_IGNIS                              (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|IGNIS_ADMIN)))
    (defcap GOV|IGNIS_ADMIN ()                          (enforce-guard GOV|MD_IGNIS))
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    (defconst P|I                                       (P|Info))
    ;;{P2}  schemas
    ;;{P3}  tables
    ;;
    ;;
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    ;;{P4}  capabilities
    (defcap P|IGNIS|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|IGNIS|CALLER))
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
        (with-capability (GOV|IGNIS_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|IGNIS_ADMIN)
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
        (with-capability (GOV|IGNIS_ADMIN)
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
        (with-capability (GOV|IGNIS_ADMIN)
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
                (mg:guard (create-capability-guard (P|IGNIS|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    (defconst STOAPREC                                  (CT_StoaPrec))
    ;;
    (defconst DALOS|SC_NAME
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|DALOS|SC_NAME)
        )
    )
    (defconst OUROBOROS|SC_NAME
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|OUROBOROS|SC_NAME)
        )
    )
    (defconst GAS_QUARTER 0.25)
    ;;
    ;;  IGNIS COST REHAUL (owner batch 2026-09-05) — THE single home of every pricing constant.
    ;;  1 ignis = 1 USD/EUR cent (hard peg). Everyone reads these via UC_IgnisWeight /
    ;;  UC_IgnisDeter; no module keeps local GAS|/deter constants. Adding a new op later
    ;;  means adding its key here (IGNIS module upgrade) — accepted trade-off for one
    ;;  manageable location. Source of values: OWNER_DECISIONS in
    ;;  REPL/_ignis_deter_worksheet.py == OuronetInformational/IGNIS-PRICING/IGNIS-DETER-WORKSHEET.md.
    ;;
    (defconst IG|WEIGHTS
        {"tx"         : 1.0
        ,"ins"        : 3.0
        ;;update granularity CALIBRATED (substage 6, REPL/Kursan/IGNIS-bucket-calibration.repl):
        ;;measured 5-field vs 1-field update = 2.08x, but the original ceil(fields/2) model
        ;;predicted 3.0x — updates have a HIGH fixed base and a small marginal per field, so the
        ;;divisor moved 2 -> 4 (ceil(fields/4) => 1 field=1, 5 fields=2, ratio 2.0 ~= measured).
        ,"upd-per-4f" : 1.0
        ,"xcall"      : 2.0
        ,"w-s"        : 1.0
        ,"w-m"        : 2.0
        ,"w-l"        : 3.0
        ,"w-xl"       : 5.0
        ;;read multipliers CALIBRATED against measured Pact gas (substage 6,
        ;;REPL/Kursan/IGNIS-bucket-calibration.repl): measured M/L/XL vs S = 2.4 / 5.4 / 9.4.
        ;;The original 1/1/2/3 guess was far too flat — a big row costs nearly as much to read
        ;;as to write. Write multipliers measured 1.72/3.28/5.36 vs model 2/3/5 => kept as-is.
        ,"r-s"        : 1.0
        ,"r-m"        : 2.0
        ,"r-l"        : 5.0
        ,"r-xl"       : 9.0
        ,"wipe-nonce" : 5.0
        ,"frag-nonce" : 100.0}
    )
    ;;
    ;;  IG|LEGS — named INTERNAL write legs charged inside XI_/XB_ writers. These are NOT client
    ;;  ops: one user operation adds several of them (stake a token -> write a tracker slot AND
    ;;  bump a total), so a composed op's price is its own price plus whichever legs it touches.
    ;;  Kept separate from the other two maps ON PURPOSE — IG|DETER is deterrence, IG|COMPONENTS
    ;;  is per-CLIENT-OP work, IG|LEGS is per-WRITE work. Values below are exactly what these
    ;;  sites charged as hardcoded tiers before centralisation (medium 3 / biggest 5), so lifting
    ;;  them here moved no price; from now on a leg is retuned HERE, not hunted for in AQP.
    ;;
    (defconst IG|LEGS
        {"tracker-write-tf"          : 3.0
        ,"tracker-write-of"          : 3.0
        ,"tracker-write-collectable" : 3.0
        ,"tracker-zero-tf"           : 3.0
        ,"ben-total-tf"              : 5.0
        ,"ben-nonce-total-sf"        : 3.0
        ,"ben-nonce-total-nf"        : 3.0
        ,"ank-sync-count-tf"         : 5.0
        ,"ank-sync-count-collectable": 5.0
        ,"stake-anchor-refresh"      : 3.0
        ;;legs lifted out of Stage-1 writers/composers (2026-09-06, same parity rule: each value
        ;;is exactly what its site charged as a hardcoded tier, so lifting moved no price)
        ,"special-tf-link"           : 5.0
        ,"special-of-link"           : 5.0
        ,"vst-link-role-toggle-tf"   : 4.0
        ,"vst-link-role-toggle-of"   : 5.0
        ,"lp-mint"                   : 2.0
        ;;GENERIC UNIT TIERS. Owner 2026-09-07: "we run no more table values, but constants for
        ;;determining prices now." These six are the pre-rehaul DALOS usage-price tiers
        ;;(ignis|smallest .. ignis|biggest, ignis|branding) lifted here VERBATIM, so the move
        ;;changed no price -- only where the number lives. They are per-ITEM units fed to scaling
        ;;formulas (per nonce, per amount, per fragment, per transfer-size band), NOT per-op
        ;;prices; those are IG|DETER + IG|COMPONENTS. Retune a unit here and every site follows.
        ,"tier-smallest"             : 1.0
        ,"tier-small"                : 2.0
        ,"tier-medium"               : 3.0
        ,"tier-big"                  : 4.0
        ,"tier-biggest"              : 5.0
        ,"tier-branding"             : 100.0
        ;;The old ignis|token-issue (500), kept as a LEG because its one surviving live site is
        ;;MTX-SWP::C_AddSleepingLiquidity, where it is a leg INSIDE a defpact that already
        ;;carries deter:issue-swp-pair 5000 -- it was never that op's own price.
        ,"tier-token-issue"          : 500.0}
    )
    (defconst IG|DETER
        {"usage"             : 1.0
        ,"setup"             : 5.0
        ,"auth"              : 10.0
        ,"fee"               : 25.0
        ,"small"             : 50.0
        ,"token-account"     : 50.0
        ,"issue-tf"          : 1000.0
        ,"issue-of"          : 1000.0
        ,"issue-sft"         : 2000.0
        ,"issue-nft"         : 2500.0
        ,"issue-ats-pair"    : 4000.0
        ,"issue-swp-pair"    : 5000.0
        ,"issue-shareholder" : 10000.0
        ,"issue-dsa-vault"   : 5000.0
        ,"issue-dsa-agency"  : 2000.0
        ;;a VST link's OWN deterrence ($2.50); the DPTF/DPOF it issues is charged separately
        ,"vst-link"          : 250.0
        ,"lp-churn"          : 1000.0
        ;;Anchors are a FLAT 500 regardless of what they anchor (owner 2026-09-06). This
        ;;SUPERSEDES the 2026-09-05 rule of "half the issuance price of the anchored asset"
        ;;(anchor-tf 500 / anchor-sf 1000 / anchor-nf 1250), which is why there is now a single
        ;;key. The op's component cost is charged ON TOP, like every other priced op.
        ,"anchor"            : 500.0
        ,"revoke-anchor"     : 100.0
        ,"revoke-boost"      : 500.0
        ,"combine-triplet"   : 100.0
        ,"add-score"         : 200.0
        ,"revoke-score"      : 250.0
        ,"pool-stake-toggle" : 50.0
        ,"fvt-split-setup"   : 100.0
        ,"fvt-link-toggle"   : 50.0
        ;;100 -> 50 (owner, 2026-10-26). Unstaling is permissionless maintenance that makes
        ;;someone ELSE's inject cheaper, so it belongs with `sync-anchors` (50) rather than at
        ;;twice its price.
        ,"unstale"           : 50.0
        ,"frag-enable"       : 100.0
        ;; legacy-honored flat values (owner batch did NOT reprice these — values preserved,
        ;; now sourced from here instead of module-local GAS| defconsts; substage 5 rewire):
        ,"issue-score"       : 1000.0
        ,"issue-triplet"     : 500.0
        ,"issue-score-model" : 500.0
        ,"issue-pool"        : 1000.0
        ,"issue-fvt"         : 1000.0
        ,"issue-multiplet"   : 500.0
        ,"add-score-entity"  : 500.0
        ,"add-reward-link"   : 500.0
        ;;COLLECT AND INJECT CARRY NO DETERRENCE (owner ruling, 2026-10-26). Both were 500 and
        ;;both were sitting in the "legacy-honored" block below, never actually repriced -- so
        ;;they inherited an ISSUANCE tier. Deterrence exists to make SPAM CREATION expensive;
        ;;these two are the opposite of creation. Collecting is a holder claiming earnings he
        ;;has already accrued, done daily across several aggregators; injecting is an owner
        ;;funding his own lane, which is the entire point of having created it. Charging either
        ;;a creation-tier flat fee taxes the system's most routine actions hardest: four daily
        ;;collects cost ~2,230 IGNIS just to be paid.
        ;;
        ;;ZERO IS THE DETERRENCE, NOT THE PRICE. `UC_IgnisPrice` is (deter + components), so
        ;;both ops still pay their REAL computed work -- 57 for CC_Collect, and the inject's own
        ;;component cost. What is removed is the arbitrary flat charge on top of it.
        ,"aqp-inject"        : 0.0
        ,"aqp-collect"       : 0.0
        ,"sync-anchors"      : 50.0
        ;;Re-rating is permissionless maintenance, like the anchor syncs it sits beside, so it
        ;;carries their deterrence rather than a settings-change tier. The charge is FLAT per
        ;;transaction while the component charge is PER HOLDER, which is the combination that
        ;;makes a one-account slice uneconomic and a forty-account slice cheap -- the sweep is
        ;;designed to be fanned out in batches, not fired one holder at a time.
        ,"backfill"          : 50.0
        ,"recompute-capture" : 300.0
        ;;The farm-template twin of recompute-capture: permissionless, derives both member
        ;;counters from the membership. Cheaper because it is one scan and two integers,
        ;;where the capture recompute re-derives quintessence across a triplet.
        ,"recompute-counts"  : 150.0
        ,"set-oracle-auth"   : 300.0
        ,"oracle-write"      : 200.0
        ,"royalty-dispose"   : 400.0
        ,"royalty-fuel"      : 500.0
        ,"set-agency-fee"    : 300.0
        ;;THE ADMINISTRATIVE OVERLAY -- the agency's admin name OR its slot limit. CHEAPER
        ;;THAN set-agency-fee, and the gap is the point: a fee change mirrors onto the FVT
        ;;member through RPS::XE_SetAgencyFee so the next inject uses the new split, which is a
        ;;second module's write. This writes ONE row in DSA and reaches nothing. Pricing the
        ;;two the same would charge a name change for an inject-path update it never performs.
        ,"set-agency-admin"  : 150.0
        ;;Ouronet ACCOUNT CREATION carries NO IGNIS charge — these two entries are the DOLLAR
        ;;BASIS for its STOA leg only ($5 standard / $10 smart), consumed via UC_StoaPrice and
        ;;gated by DALOS's account-creation-stoa switch.
        ,"acct-standard"     : 500.0
        ,"acct-smart"        : 1000.0
        ;;Unlocking fee parameters costs a FLAT $50 in IGNIS and $50 in STOA, every time
        ;;(owner 2026-09-06). This REPLACES the old escalating ladder (base x (unlocks+1),
        ;;unbounded), whose intent was cheap-first/punitive-later; flat makes unlocking
        ;;uniformly expensive and not worth doing casually.
        ;;Blue-flag BRANDING carries no IGNIS charge either — this is the DOLLAR BASIS for its
        ;;STOA leg only: $25 per month (owner 2026-09-07), consumed via UC_StoaPrice, so
        ;;BRD::URCi_UpgradeBranding = months x 250 STOA at the $0.10 peg.
        ,"branding-blue"     : 2500.0
        ;;PYTHIA tolls carry NO IGNIS charge — dollar basis for their STOA leg only, and they
        ;;are NON-DISCOUNTABLE (collected with XB_CollectStoaFull). $50 deploy / $10 rename
        ;;(owner 2026-09-07) = 500 / 100 STOA at the $0.10 peg, i.e. exactly today's amounts.
        ;;Defining a collectable SET is NOT an issuance (no STOA leg) -- it only carries its
        ;;own IGNIS deterrence of $5 (owner 2026-09-07). The collectable itself is taxed on
        ;;its own issue.
        ,"define-set"        : 500.0
        ;;Adding/removing an ATS secondary is a LINK, not an issuance: small deterrent only,
        ;;the same deal as a VST link (owner 2026-09-07). The ortofungible being linked is
        ;;taxed on its own issue.
        ,"ats-secondary"     : 250.0
        ;;Withdrawing accrued fees is a FLAT 100x deterrence and nothing else -- the one
        ;;op that deliberately charges deter with NO component cost (owner 2026-09-07).
        ,"fee-withdraw"      : 100.0
        ,"pythia-deploy"     : 5000.0
        ,"pythia-rename"     : 1000.0
        ,"fee-unlock"        : 5000.0}
    )
    ;;
    ;;  IG|COMPONENTS — the PROPER IGNIS COMPUTATION per client op: the cost of the work it
    ;;  actually does (writes/updates/reads/scans/cross-module hops), priced with IG|WEIGHTS
    ;;  and calibrated against measured gas. This is the half that is NOT deterrence: an op's
    ;;  total is UC_IgnisPrice = deter + components. Keyed by the TALOS client name
    ;;  <ENTITY>|<FN>, so this map, the price sheet and the deter worksheet are one list.
    ;;  GENERATED — regenerate with REPL/_ignis_price_sheet.py's analyser after code changes.
    ;;
    (defconst IG|COMPONENTS
        {"AQP-ANK|C_IssueNonFungibleAnchor"             : 74.0
        ,"AQP-ANK|C_IssueNonFungibleSetAnchor"          : 74.0
        ,"AQP-ANK|C_IssueSemiFungibleAnchor"            : 74.0
        ,"AQP-ANK|C_IssueTrueFungibleAnchor"            : 74.0
        ,"AQP-ANK|C_RevokeAnchor"                       : 67.0
        ,"AQP-ANK|C_RevokeBoostClass"                   : 10.0
        ,"AQP-DSA|C_BurnRoyalty"                        : 5.0
        ,"AQP-DSA|C_DefineDelegationVault"              : 11.0
        ,"AQP-DSA|C_FuelRoyalty"                        : 5.0
        ,"AQP-DSA|CC_OpenAgency"                         : 11.0
        ,"AQP-DSA|C_OracleWrite"                        : 22.0
        ,"AQP-DSA|C_RecomputeCapture"                   : 21.0
        ,"AQP-DSA|C_SetAgencyFee"                       : 8.0
        ;;CHEAPER THAN THE FEE, and the gap is the write it does NOT do: C_SetAgencyFee
        ;;mirrors onto the FVT member through RPS::XE_SetAgencyFee so the next inject uses the
        ;;new split -- a second module's table. Both admin setters write ONE row in DSA and
        ;;reach nothing, so they share one key and a smaller count.
        ,"AQP-DSA|C_SetAgencyAdmin"                     : 5.0
        ,"AQP-DSA|C_SetOracleAuth"                      : 10.0
        ,"AQP-DSA|C_WithdrawRoyalty"                    : 5.0
        ,"AQP-FVT|CC_Collect"                           : 57.0
        ,"AQP-FVT|CC_Inject"                            : 21.0
        ,"AQP-FVT|CC_InjectFinalize"                    : 7.0
        ,"AQP-FVT|CC_InjectStream"                      : 5.0
        ,"AQP-FVT|CC_LatchStreamEligible"               : 23.0
        ,"AQP-FVT|CC_SweepBegin"                        : 19.0
        ,"AQP-FVT|CC_LatchFarmTemplate"                 : 23.0
        ,"AQP-FVT|CC_RecomputeMemberCounts"             : 17.0
        ,"AQP-FVT|CC_SweepRevokeAnchor"                 : 29.0
        ,"AQP-FVT|CC_UnstaleMyScores"                   : 11.0
        ,"AQP-FVT|CCp_InjectFixChunk"                   : 13.0
        ,"AQP-FVT|CCp_SweepRecomputeChunk"              : 17.0
        ,"AQP-FVT|CCp_UnstaleAll"                       : 23.0
        ,"AQP-FVT|C_AddRewardLink"                      : 11.0
        ,"AQP-FVT|C_AddScoreEntity"                     : 39.0
        ,"AQP-FVT|C_AdmitScoreEntity"                   : 39.0
        ,"AQP-FVT|C_ClearFarmTemplate"                  : 9.0
        ,"AQP-FVT|C_Control"                            : 8.0
        ,"AQP-FVT|C_Issue"                              : 19.0
        ,"AQP-FVT|C_IssueMultipletFamily"               : 9.0
        ,"AQP-FVT|C_RegisterScoreEntity"                : 39.0
        ;;THE TWO CHEAPEST OPS IN THE FARM FAMILY, and 7.0 is positioned rather than guessed.
        ;;Both are ONE XE_DropPending -- a single blanking write of a PendingMember row. No
        ;;membership write, no counter bump, no scan, no derivation. Measured against the two
        ;;neighbours that bracket them:
        ;;  C_RotateOwnership      7.0  two gate reads + one DALOS ownership xcall + one
        ;;                              single-row write.  STRUCTURALLY IDENTICAL -- so these
        ;;                              sit at the same number rather than near it.
        ;;  C_ClearFarmTemplate    9.0  the closest analogue, also one blanking write, but its
        ;;                              defcap adds URC_FvtMemberCountsCoherent and
        ;;                              URC_FvtEnabledMemberCount -- two DERIVED reads over the
        ;;                              membership that a rejection does not perform. 9.0 - 2.0.
        ;;EQUAL TO EACH OTHER ON PURPOSE: they are the only two exits from FVT|T|PendingMember
        ;;and they do the same work; only the entitled party differs. Deterrence is `usage`
        ;;(1.0) for both -- set at the URCi_ in 04b_RPSC.pact, where the reasoning is recorded.
        ,"AQP-FVT|C_RejectScoreEntity"                  : 7.0
        ,"AQP-FVT|C_RotateOwnership"                    : 7.0
        ,"AQP-FVT|C_SetCommonDenominator"               : 10.0
        ,"AQP-FVT|C_SetMosaic"                          : 11.0
        ,"AQP-FVT|C_SetQualitySplit"                    : 11.0
        ,"AQP-FVT|C_SetSplitMode"                       : 11.0
        ,"AQP-FVT|C_ToggleRewardLink"                   : 11.0
        ,"AQP-FVT|C_ToggleScoreEntityLink"              : 11.0
        ,"AQP-FVT|C_WithdrawScoreEntity"                : 7.0
        ,"AQP-POOL|CC_FullVacate"                       : 97.0
        ,"AQP-POOL|CC_StakeNonFungibleCollectable"      : 39.0
        ,"AQP-POOL|CC_StakeOrtoFungible"                : 27.0
        ,"AQP-POOL|CC_StakeSemiFungibleCollectable"     : 39.0
        ,"AQP-POOL|CC_StakeTrueFungible"                : 39.0
        ,"AQP-POOL|CC_UnstakeNonFungibleCollectable"    : 39.0
        ,"AQP-POOL|CC_UnstakeOrtoFungible"              : 27.0
        ,"AQP-POOL|CC_UnstakeSemiFungibleCollectable"   : 39.0
        ,"AQP-POOL|CC_UnstakeTrueFungible"              : 39.0
        ,"AQP-POOL|CCp_BatchDrainCollectable"           : 41.0
        ,"AQP-POOL|CCp_BatchDrainOrtoFungible"          : 37.0
        ,"AQP-POOL|CCp_BatchDrainTrueFungible"          : 43.0
        ,"AQP-POOL|CCp_BatchVacateCollectables"         : 63.0
        ,"AQP-POOL|CCp_BatchVacateOrtoFungible"         : 59.0
        ,"AQP-POOL|CCp_BatchVacateTrueFungible"         : 65.0
        ,"AQP-POOL|C_AbortVacate"                       : 13.0
        ,"AQP-POOL|C_AddScore"                          : 43.0
        ,"AQP-POOL|C_DisablePoolStake"                  : 6.0
        ,"AQP-POOL|C_EnablePoolStake"                   : 6.0
        ,"AQP-POOL|C_FinalizeVacate"                    : 17.0
        ,"AQP-POOL|C_Issue"                             : 20.0
        ,"AQP-POOL|C_RevokeScore"                       : 48.0
        ,"AQP-POOL|C_SyncNonFungibleAnchors"            : 36.0
        ,"AQP-POOL|C_SyncSemiFungibleAnchors"           : 36.0
        ,"AQP-POOL|C_SyncTrueFungibleAnchors"           : 16.0
        ,"AQP-POOL|CC_UpdateScoreMultipliers"            : 13.0
        ,"AQP-POOL|CCp_BackfillScoreSlice"              : 9.0
        ;;THE THREE-PHASE SCORE REVOKE, plus the freeze release. The two config writes are
        ;;priced with the other pool settings; the DRAIN is priced like the re-rate it mirrors,
        ;;per holder, because that is what the transaction does one of per account.
        ,"AQP-POOL|C_BeginScoreRevoke"                 : 13.0
        ,"AQP-POOL|Cp_DrainScoreSlice"                : 9.0
        ,"AQP-POOL|CC_FinalizeScoreRevoke"              : 13.0
        ,"AQP-FVT|CC_ClearPoolSweep"                   : 5.0
        ,"AQP-SCR|C_CombineTripletScoreModel"           : 16.0
        ,"AQP-SCR|C_ControlScore"                       : 13.0
        ,"AQP-SCR|C_CreateScoreBoostClassLink"          : 26.0
        ,"AQP-SCR|C_CreateScoreBoostLink"               : 13.0
        ,"AQP-SCR|C_EnableDebBoost"                     : 13.0
        ;;Same shape and same cost as EnableDebBoost: one owner-gated flag on the score row, one
        ;;point write, refused unless the score is empty. Nothing scans.
        ,"AQP-SCR|C_SetSingleShareWeight"                : 13.0
        ,"AQP-SCR|C_IssueLiquidityScore"                : 28.0
        ,"AQP-SCR|C_IssueNonFungibleScore"              : 28.0
        ,"AQP-SCR|C_IssueNonFungibleScoreDefinition"    : 48.0
        ,"AQP-SCR|C_IssueNonFungibleSetScoreDefinition" : 48.0
        ,"AQP-SCR|C_IssueOrtoFungibleScore"             : 28.0
        ,"AQP-SCR|C_IssueScoreFromModel"                : 69.0
        ,"AQP-SCR|C_IssueSemiFungibleScore"             : 28.0
        ,"AQP-SCR|C_IssueSemiFungibleScoreDefinition"   : 26.0
        ,"AQP-SCR|C_IssueSingleScoreModel"              : 16.0
        ,"AQP-SCR|C_IssueTriplet"                       : 39.0
        ,"AQP-SCR|C_IssueTrueFungibleScore"             : 28.0
        ,"AQP-SCR|C_LockScoreDrift"                     : 13.0
        ,"AQP-SCR|C_RotateScoreOwnership"               : 13.0
        ,"ATS|AA_RemoveSecondary"                        : 41.0
        ,"ATS|C_AddHotRBT"                              : 26.0
        ,"ATS|C_AddSecondary"                           : 29.0
        ,"ATS|C_Brumate"                                : 37.0
        ,"ATS|C_Coil"                                   : 17.0
        ,"ATS|C_ColdRecovery"                           : 123.0
        ,"ATS|C_Constrict"                              : 29.0
        ,"ATS|C_Control"                                : 19.0
        ,"ATS|C_ControlColdRecoveryFees"                : 19.0
        ,"ATS|C_ControlHotRecoveryFee"                  : 19.0
        ,"ATS|C_Cull"                                   : 125.0
        ,"ATS|C_Curl"                                   : 25.0
        ,"ATS|C_DirectRecovery"                         : 27.0
        ,"ATS|C_Fuel"                                   : 7.0
        ,"ATS|C_HotRecovery"                            : 25.0
        ,"ATS|C_Issue"                                  : 52.0
        ,"ATS|C_KickStart"                              : 3.0
        ,"ATS|C_Redeem"                                 : 41.0
        ,"ATS|CC_RemoveSecondary"                        : 41.0
        ,"ATS|C_Reverse"                                : 19.0
        ,"ATS|C_RotateOwnership"                        : 19.0
        ,"ATS|C_SetColdRecoveryDuration"                : 24.0
        ,"ATS|C_SetColdRecoveryFees"                    : 14.0
        ,"ATS|C_SetDirectRecoveryFee"                   : 19.0
        ,"ATS|C_SetHibernationFees"                     : 19.0
        ,"ATS|C_SetHotRecoveryFee"                      : 15.0
        ,"ATS|C_SwitchColdRecovery"                     : 19.0
        ,"ATS|C_SwitchDirectRecovery"                   : 19.0
        ,"ATS|C_SwitchHotRecovery"                      : 19.0
        ,"ATS|C_Syphon"                                 : 13.0
        ,"ATS|C_ToggleElite"                            : 19.0
        ,"ATS|C_ToggleParameterLock"                    : 26.0
        ,"ATS|C_ToggleUpgrade"                          : 19.0
        ,"ATS|C_UpdatePendingBranding"                  : 16.0
        ,"ATS|C_UpdateRoyalty"                          : 19.0
        ,"ATS|C_UpdateSyphon"                           : 19.0
        ,"ATS|C_UpgradeBranding"                        : 18.0
        ,"ATS|C_VestedCoil"                             : 17.0
        ,"ATS|C_VestedCurl"                             : 25.0
        ,"ATS|C_WithdrawRoyalties"                      : 11.0
        ,"CODEX|C_RecordArweaveUpload"                  : 9.0
        ,"CODEX|C_RegisterStoicTag"                     : 17.0
        ,"CODEX|C_ReleaseStoicTag"                      : 7.0
        ,"CODEX|C_RotateCodexGuard"                     : 4.0
        ,"CUSTODIANS|C_Acquire"                         : 29.0
        ,"DALOS|C_ControlSmartAccount"                  : 4.0
        ;;UpdateEliteAccount / …Squared were MISSING from the generated map (same class of
        ;;omission as SWP|C_IssueStandard). Valued from the ControlSmartAccount shape they share:
        ;;a single elite-tier recompute per account touched, so the Squared variant is 2x.
        ,"DALOS|C_UpdateEliteAccount"                   : 4.0
        ,"DALOS|C_UpdateEliteAccountSquared"            : 8.0
        ,"DALOS|C_RotateGovernor"                       : 4.0
        ,"DALOS|C_RotateGuard"                          : 14.0
        ,"DALOS|C_RotateSovereign"                      : 4.0
        ,"DALOS|C_RotateStoa"                           : 24.0
        ,"DEMIPAD|C_Deposit"                            : 117.0
        ,"DEMIPAD|C_FuelNonFungible"                    : 13.0
        ,"DEMIPAD|C_FuelOrtoFungible"                   : 9.0
        ,"DEMIPAD|C_FuelSemiFungible"                   : 13.0
        ,"DEMIPAD|C_FuelTrueFungible"                   : 9.0
        ,"DEMIPAD|C_RetrieveNonFungible"                : 13.0
        ,"DEMIPAD|C_RetrieveOrtoFungible"               : 9.0
        ,"DEMIPAD|C_RetrieveSemiFungible"               : 13.0
        ,"DEMIPAD|C_RetrieveTrueFungible"               : 9.0
        ,"DEMIPAD|C_Withdraw"                           : 29.0
        ,"DPDC|C_BulkTransfer"                          : 25.0
        ,"DPDC|C_MultiTransfer"                         : 25.0
        ,"DPNF|C_Break"                                 : 19.0
        ,"DPNF|C_Burn"                                  : 13.0
        ,"DPNF|C_Control"                               : 15.0
        ,"DPNF|C_Create"                                : 47.0
        ,"DPNF|C_DefineCompositeSet"                    : 43.0
        ,"DPNF|C_DefineHybridSet"                       : 45.0
        ,"DPNF|C_DefinePrimordialSet"                   : 43.0
        ,"DPNF|C_EnableNonceFragmentation"              : 17.0
        ,"DPNF|C_EnableSetClassFragmentation"           : 11.0
        ,"DPNF|C_Issue"                                 : 49.0
        ,"DPNF|C_Make"                                  : 31.0
        ,"DPNF|C_MakeFragments"                         : 17.0
        ,"DPNF|C_MergeFragments"                        : 17.0
        ,"DPNF|C_MoveCreateRole"                        : 19.0
        ,"DPNF|C_MoveRecreateRole"                      : 19.0
        ,"DPNF|C_MoveSetUriRole"                        : 19.0
        ,"DPNF|C_RenameSet"                             : 9.0
        ,"DPNF|C_Repurpose"                             : 37.0
        ,"DPNF|C_RepurposeFragments"                    : 37.0
        ,"DPNF|C_Respawn"                               : 9.0
        ,"DPNF|C_ToggleBurnRole"                        : 13.0
        ,"DPNF|C_ToggleExemptionRole"                   : 13.0
        ,"DPNF|C_ToggleFreezeAccount"                   : 13.0
        ,"DPNF|C_ToggleModifyCreatorRole"               : 13.0
        ,"DPNF|C_ToggleModifyRoyaltiesRole"             : 13.0
        ,"DPNF|C_TogglePause"                           : 9.0
        ,"DPNF|C_ToggleSet"                             : 9.0
        ,"DPNF|C_ToggleTransferRole"                    : 13.0
        ,"DPNF|C_ToggleUpdateRole"                      : 13.0
        ,"DPNF|C_TransferNonce"                         : 25.0
        ,"DPNF|C_TransferNonces"                        : 25.0
        ,"DPNF|C_UpdateNonce"                           : 17.0
        ,"DPNF|C_UpdateNonceDescription"                : 17.0
        ,"DPNF|C_UpdateNonceIgnisRoyalty"               : 17.0
        ,"DPNF|C_UpdateNonceMetaData"                   : 17.0
        ,"DPNF|C_UpdateNonceName"                       : 17.0
        ,"DPNF|C_UpdateNonceRoyalty"                    : 17.0
        ,"DPNF|C_UpdateNonceScore"                      : 17.0
        ,"DPNF|C_UpdateNonceURI"                        : 17.0
        ,"DPNF|C_UpdateNonces"                          : 17.0
        ,"DPNF|C_UpdatePendingBranding"                 : 7.0
        ,"DPNF|C_UpdateSetNonce"                        : 17.0
        ,"DPNF|C_UpdateSetNonceDescription"             : 17.0
        ,"DPNF|C_UpdateSetNonceIgnisRoyalty"            : 17.0
        ,"DPNF|C_UpdateSetNonceMetaData"                : 17.0
        ,"DPNF|C_UpdateSetNonceName"                    : 17.0
        ,"DPNF|C_UpdateSetNonceRoyalty"                 : 17.0
        ,"DPNF|C_UpdateSetNonceScore"                   : 17.0
        ,"DPNF|C_UpdateSetNonceURI"                     : 17.0
        ,"DPNF|C_UpdateSetNonces"                       : 17.0
        ,"DPNF|C_UpgradeBranding"                       : 7.0
        ,"DPNF|C_WipeClean"                             : 35.0
        ,"DPNF|C_WipeDirty"                             : 33.0
        ,"DPNF|CC_WipeHeavy"                             : 33.0
        ,"DPNF|C_WipeNonce"                             : 25.0
        ,"DPNF|C_WipePure"                              : 33.0
        ,"DPNF|Cp_WipeSlice"                            : 23.0
        ,"DPOF|A_DeployAccount"                         : 27.0
        ,"DPOF|C_AddQuantity"                           : 78.0
        ,"DPOF|C_BulkTransfer"                          : 54.0
        ,"DPOF|C_Burn"                                  : 45.0
        ,"DPOF|C_Control"                               : 20.0
        ,"DPOF|C_DeployAccount"                         : 27.0
        ,"DPOF|C_Issue"                                 : 73.0
        ,"DPOF|C_Mint"                                  : 80.0
        ,"DPOF|C_MoveCreateRole"                        : 47.0
        ,"DPOF|C_RotateOwnership"                       : 19.0
        ,"DPOF|C_ToggleAddQuantityRole"                 : 53.0
        ,"DPOF|C_ToggleBurnRole"                        : 53.0
        ,"DPOF|C_ToggleFreezeAccount"                   : 53.0
        ,"DPOF|C_TogglePause"                           : 19.0
        ,"DPOF|C_ToggleTransferRole"                    : 53.0
        ,"DPOF|C_Transfer"                              : 54.0
        ,"DPOF|C_Transmit"                              : 85.0
        ,"DPOF|C_UpdatePendingBranding"                 : 16.0
        ,"DPOF|C_UpgradeBranding"                       : 47.0
        ,"DPOF|C_WipeClean"                             : 7.0
        ,"DPOF|CC_WipeHeavy"                             : 49.0
        ,"DPOF|C_WipePure"                              : 49.0
        ,"DPOF|C_WipeSlim"                              : 45.0
        ,"DPOF|Cp_WipeSlice"                            : 48.0
        ,"DPSF|C_AddQuantity"                           : 13.0
        ,"DPSF|CC_Break"                                 : 33.0
        ,"DPSF|C_Burn"                                  : 15.0
        ,"DPSF|C_Control"                               : 15.0
        ,"DPSF|C_Create"                                : 47.0
        ,"DPSF|C_DefineCompositeSet"                    : 43.0
        ,"DPSF|C_DefineHybridSet"                       : 45.0
        ,"DPSF|C_DefinePrimordialSet"                   : 43.0
        ,"DPSF|C_EnableNonceFragmentation"              : 17.0
        ,"DPSF|C_EnableSetClassFragmentation"           : 11.0
        ,"DPSF|C_Issue"                                 : 49.0
        ,"DPSF|C_IssueCompany"                          : 93.0
        ,"DPSF|C_Make"                                  : 19.0
        ,"DPSF|C_MakeFragments"                         : 17.0
        ,"DPSF|C_MergeFragments"                        : 17.0
        ,"DPSF|C_MorphEquity"                           : 37.0
        ,"DPSF|C_MoveCreateRole"                        : 19.0
        ,"DPSF|C_MoveRecreateRole"                      : 19.0
        ,"DPSF|C_MoveSetUriRole"                        : 19.0
        ,"DPSF|C_RenameSet"                             : 9.0
        ,"DPSF|C_Repurpose"                             : 37.0
        ,"DPSF|C_RepurposeFragments"                    : 37.0
        ,"DPSF|C_ToggleAddQuantityRole"                 : 13.0
        ,"DPSF|C_ToggleBurnRole"                        : 13.0
        ,"DPSF|C_ToggleExemptionRole"                   : 13.0
        ,"DPSF|C_ToggleFreezeAccount"                   : 13.0
        ,"DPSF|C_ToggleModifyCreatorRole"               : 13.0
        ,"DPSF|C_ToggleModifyRoyaltiesRole"             : 13.0
        ,"DPSF|C_TogglePause"                           : 9.0
        ,"DPSF|C_ToggleSet"                             : 9.0
        ,"DPSF|C_ToggleTransferRole"                    : 13.0
        ,"DPSF|C_ToggleUpdateRole"                      : 13.0
        ,"DPSF|C_TransferNonce"                         : 25.0
        ,"DPSF|C_TransferNonces"                        : 25.0
        ,"DPSF|C_UpdateNonce"                           : 17.0
        ,"DPSF|C_UpdateNonceDescription"                : 17.0
        ,"DPSF|C_UpdateNonceIgnisRoyalty"               : 17.0
        ,"DPSF|C_UpdateNonceMetaData"                   : 17.0
        ,"DPSF|C_UpdateNonceName"                       : 17.0
        ,"DPSF|C_UpdateNonceRoyalty"                    : 17.0
        ,"DPSF|C_UpdateNonceScore"                      : 17.0
        ,"DPSF|C_UpdateNonceURI"                        : 17.0
        ,"DPSF|C_UpdateNonces"                          : 17.0
        ,"DPSF|C_UpdatePendingBranding"                 : 7.0
        ,"DPSF|C_UpdateSetNonce"                        : 17.0
        ,"DPSF|C_UpdateSetNonceDescription"             : 17.0
        ,"DPSF|C_UpdateSetNonceIgnisRoyalty"            : 17.0
        ,"DPSF|C_UpdateSetNonceMetaData"                : 17.0
        ,"DPSF|C_UpdateSetNonceName"                    : 17.0
        ,"DPSF|C_UpdateSetNonceRoyalty"                 : 17.0
        ,"DPSF|C_UpdateSetNonceScore"                   : 17.0
        ,"DPSF|C_UpdateSetNonceURI"                     : 17.0
        ,"DPSF|C_UpdateSetNonces"                       : 17.0
        ,"DPSF|C_UpgradeBranding"                       : 7.0
        ,"DPSF|C_WipeClean"                             : 35.0
        ,"DPSF|C_WipeDirty"                             : 33.0
        ,"DPSF|CC_WipeHeavy"                             : 33.0
        ,"DPSF|C_WipeNonce"                             : 25.0
        ,"DPSF|C_WipeNoncePartialy"                     : 15.0
        ,"DPSF|C_WipePure"                              : 33.0
        ,"DPSF|Cp_WipeSlice"                            : 23.0
        ,"DPTF|A_DeployAccount"                         : 24.0
        ,"DPTF|C_BulkTransfer"                          : 143.0
        ,"DPTF|C_Burn"                                  : 71.0
        ,"DPTF|C_ClearDispo"                            : 51.0
        ,"DPTF|C_ClearDispoForeign"                     : 51.0
        ,"DPTF|C_Control"                               : 20.0
        ,"DPTF|C_DeployAccount"                         : 24.0
        ,"DPTF|C_DonateFees"                            : 19.0
        ,"DPTF|C_Issue"                                 : 70.0
        ,"DPTF|C_Mint"                                  : 86.0
        ,"DPTF|C_MultiBulkTransfer"                     : 143.0
        ,"DPTF|C_MultiTransfer"                         : 139.0
        ,"DPTF|C_ResetFeeTarget"                        : 19.0
        ,"DPTF|C_RotateOwnership"                       : 19.0
        ,"DPTF|C_SetFee"                                : 19.0
        ,"DPTF|C_SetFeeTarget"                          : 19.0
        ,"DPTF|C_SetMinMove"                            : 19.0
        ,"DPTF|C_ToggleBurnRole"                        : 58.0
        ,"DPTF|C_ToggleFee"                             : 19.0
        ,"DPTF|C_ToggleFeeExemptionRole"                : 58.0
        ,"DPTF|C_ToggleFeeLock"                         : 35.0
        ,"DPTF|C_ToggleFreezeAccount"                   : 58.0
        ,"DPTF|C_ToggleMintRole"                        : 58.0
        ,"DPTF|C_TogglePause"                           : 19.0
        ,"DPTF|C_ToggleReservation"                     : 19.0
        ,"DPTF|C_ToggleTransferRole"                    : 58.0
        ,"DPTF|C_Transfer"                              : 137.0
        ,"DPTF|C_Transmute"                             : 101.0
        ,"DPTF|C_UpdatePendingBranding"                 : 16.0
        ,"DPTF|C_UpgradeBranding"                       : 36.0
        ,"DPTF|C_Wipe"                                  : 80.0
        ,"DPTF|C_WipeSlim"                              : 80.0
        ,"KPAY|C_BuyStoicPay"                           : 17.0
        ,"LQD|C_UnwrapStoa"                             : 17.0
        ,"LQD|C_UnwrapUrStoa"                           : 17.0
        ,"LQD|C_WrapStoa"                               : 15.0
        ,"LQD|C_WrapUrStoa"                             : 15.0
        ,"MTX-AQP|2|CC_Inject"                           : 11.0
        ,"MTX-AQP|2|CC_SweepRevokeAnchor"                : 21.0
        ,"ORBR|C_WithdrawFees"                          : 15.0
        ,"PYTHIA|C_DeployApiKey"                        : 9.0
        ,"PYTHIA|C_Link"                                : 10.0
        ,"PYTHIA|C_RevokeLink"                          : 7.0
        ,"PYTHIA|C_UpdateDualConsumerLane"              : 4.0
        ,"SNAKES|C_Acquire"                             : 31.0
        ,"SPARK|C_BuySparks"                            : 15.0
        ,"SPARK|C_RedemAllSparks"                       : 27.0
        ,"SPARK|C_RedemFewSparks"                       : 25.0
        ,"SWP|CC_SmartSwapNoSlippage"                   : 117.0
        ,"SWP|CC_SmartSwapWithSlippage"                 : 117.0
        ,"SWP|C_AddFrozenLiquidity"                     : 57.0
        ,"SWP|C_AddGlacialLiquidity"                    : 51.0
        ,"SWP|C_AddIcedLiquidity"                       : 51.0
        ,"SWP|C_AddSleepingLiquidity"                   : 65.0
        ,"SWP|C_AddStandardLiquidity"                   : 51.0
        ,"SWP|C_ChangeOwnership"                        : 19.0
        ,"SWP|C_EnableFrozenLP"                         : 32.0
        ,"SWP|C_EnableSleepingLP"                       : 32.0
        ,"SWP|C_Firestarter"                            : 15.0
        ,"SWP|C_Fuel"                                   : 21.0
        ,"SWP|C_IssueStable"                            : 35.0
        ;;C_IssueStandard was MISSING from the generated map while its two siblings were
        ;;present; same five-leg shape as Stable/Weighted, so it carries their value.
        ,"SWP|C_IssueStandard"                          : 35.0
        ,"SWP|C_IssueStablePool"                        : 43.0
        ,"SWP|C_IssueStandardPool"                      : 43.0
        ,"SWP|C_IssueWeighted"                          : 35.0
        ,"SWP|C_IssueWeightedPool"                      : 43.0
        ,"SWP|C_ModifyCanChangeOwner"                   : 19.0
        ,"SWP|C_ModifyWeights"                          : 19.0
        ,"SWP|C_MultiSwapNoSlippage"                    : 105.0
        ,"SWP|C_MultiSwapWithSlippage"                  : 105.0
        ,"SWP|C_RemoveLiquidity"                        : 29.0
        ,"SWP|C_SingleSwapNoSlippage"                   : 105.0
        ,"SWP|C_SingleSwapWithSlippage"                 : 105.0
        ,"SWP|C_SmartSwapNoSlippage"                    : 165.0
        ,"SWP|C_SmartSwapWithSlippage"                  : 165.0
        ,"SWP|C_ToggleAddLiquidity"                     : 5.0
        ,"SWP|C_ToggleFeeLock"                          : 35.0
        ,"SWP|C_ToggleSwapCapability"                   : 5.0
        ,"SWP|C_UpdateAmplifier"                        : 19.0
        ,"SWP|C_UpdateFee"                              : 20.0
        ,"SWP|C_UpdatePendingBranding"                  : 16.0
        ,"SWP|C_UpdatePendingBrandingLPs"               : 19.0
        ,"SWP|C_UpdateSpecialFeeTargets"                : 19.0
        ,"SWP|C_UpgradeBranding"                        : 18.0
        ,"SWP|C_UpgradeBrandingLPs"                     : 17.0
        ,"VST|C_Awake"                                  : 23.0
        ,"VST|C_CreateFrozenLink"                       : 29.0
        ,"VST|C_CreateHibernatingLink"                  : 29.0
        ,"VST|C_CreateReservationLink"                  : 29.0
        ,"VST|C_CreateSleepingLink"                     : 29.0
        ,"VST|C_CreateVestingLink"                      : 29.0
        ,"VST|C_Freeze"                                 : 13.0
        ,"VST|C_Hibernate"                              : 17.0
        ,"VST|C_Merge"                                  : 39.0
        ,"VST|C_RepurposeFrozen"                        : 17.0
        ,"VST|C_RepurposeHibernating"                   : 21.0
        ,"VST|C_RepurposeMerge"                         : 39.0
        ,"VST|C_RepurposeReserved"                      : 17.0
        ,"VST|C_RepurposeSleeping"                      : 21.0
        ,"VST|C_RepurposeSlumber"                       : 39.0
        ,"VST|C_RepurposeVested"                        : 21.0
        ,"VST|C_Reserve"                                : 13.0
        ,"VST|C_Sleep"                                  : 23.0
        ,"VST|C_Slumber"                                : 39.0
        ,"VST|C_ToggleTransferRoleFrozenDPTF"           : 5.0
        ,"VST|C_ToggleTransferRoleHibernatingDPOF"      : 5.0
        ,"VST|C_ToggleTransferRoleReservedDPTF"         : 5.0
        ,"VST|C_ToggleTransferRoleSleepingDPOF"         : 5.0
        ,"VST|C_Unreserve"                              : 13.0
        ,"VST|C_Unsleep"                                : 19.0
        ,"VST|C_Unvest"                                 : 37.0
        ,"VST|C_Vest"                                   : 23.0}
    )
    (defconst GAS_EXCEPTION
        [
            DALOS|SC_NAME
            OUROBOROS|SC_NAME
        ]
    )
    (defconst EMPTY_CC
        [
            {
                "ignis-prices" : [],
                "interactors" : []
            }
        ]
    )
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    (defcap IGNIS|S>DISCOUNT (patron:string idp:string)
        @event
        true
    )
    (defcap IGNIS|S>FREE ()
        @event
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    (defcap IGNIS|C>DEBIT (sender:string ta:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (read-gas:decimal (ref-DALOS::UR_TF_AccountSupply sender false))
            )
            (enforce (<= ta read-gas) "Insufficient GAS for GAS-Debiting")
            (ref-DALOS::UEV_EnforceAccountExists sender)
            (ref-DALOS::UEV_EnforceAccountType sender false)
            (compose-capability (SECURE))
        )
    )
    (defcap IGNIS|C>CREDIT (receiver:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::UEV_EnforceAccountExists receiver)
            (compose-capability (SECURE))
        )
    )
    (defcap IGNIS|C>DC (patron:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (compose-capability (IGNIS|S>DISCOUNT patron (UDC_MakeIDP (ref-DALOS::URC_IgnisGasDiscount patron))))
            (compose-capability (P|IGNIS|CALLER))
        )
    )
    (defcap IGNIS|C>COLLECT (patron:string interactor:string amount:decimal)
        @event
        (UEV_Patron patron)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (first:string (take 1 interactor))
                (sigma:string "Σ")
                (tanker:string (ref-DALOS::UR_Tanker))
            )
            ;;UNREACHABLE -- `interactor` is not a client argument, and the only thing that builds
            ;;one normalises it first. `UDC_MakeModularCumulator` sets
            ;;    (interactor (if (DALOS::UR_AccountType active-account) active-account BAR))
            ;;so a SMART account passes through as itself and everything else becomes BAR -- exactly
            ;;the two branches this enforce-one accepts. A triggered (free) leg is BAR regardless.
            ;;Measured: handing XE_CollectIgnis a hand-built cumulator naming a STANDARD account succeeds,
            ;;because the constructor sanitised it on the way in.
            ;;Kept as a fail-closed backstop for a future builder that does not normalise.
            ;;Pinned by REPL/modules/CUMULATOR.repl <<CUM-G1>>, which drives the normalisation itself
            ;;-- pure compute, no fixture -- so this annotation cannot rot if it is ever weakened.
            (enforce-one
                "Invalid Interactor"
                [
                    (enforce (= interactor BAR) "Interactor is invalid")
                    (enforce (= first sigma) "Invalid Smart Account as interactor")
                ]
            )
            (if (= interactor BAR)
                (compose-capability (IGNIS|C>TRANSFER patron tanker amount))
                (compose-capability (IGNIS|C>TRANSFER patron interactor amount))
            )
            (compose-capability (P|IGNIS|CALLER))
        )
    )
    (defcap IGNIS|C>TRANSFER (sender:string receiver:string ta:decimal)
        (enforce (!= sender receiver) "Sender and Receiver must be different")
        (UEV_TwentyFourPrecision ta)
        (enforce (> ta 0.0) "Cannot debit|credit 0.0 or negative GAS amounts")
        (compose-capability (IGNIS|C>DEBIT sender ta))
        (compose-capability (IGNIS|C>CREDIT receiver))
    )
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_StoaPrec ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_STOA_PRECISION)
        )
    )
    (defun UDC_EmptyOutputCumulatorV2:object{IgnisCollectorV4.OutputCumulator} ()
        {"cumulator-chain"      :
            [
                {"ignis"        : 0.0
                ,"interactor"   : BAR}
            ]
        ,"output"               : []}
    )
    ;;
    (defun UDC_MakeIDP:string (ignis-discount:decimal)
        (format "{}{}" [(* (- 1.0 ignis-discount) 100.0) "%"])
    )
    (defun UDC_ConstructOutputCumulator:object{IgnisCollectorV4.OutputCumulator}
        (price:decimal active-account:string trigger:bool output-lst:list)
        (UDC_MakeOutputCumulator
            [
                (UDC_MakeModularCumulator
                    price
                    active-account
                    trigger
                )
            ]
            output-lst
        )
    )
    (defun UDC_BrandingCumulator:object{IgnisCollectorV4.OutputCumulator}
        (active-account:string multiplier:decimal)
        (UDC_ConstructOutputCumulator
            (* multiplier (UC_IgnisLeg "tier-branding"))
            active-account
            (URC_IsVirtualGasZero)
            []
        )
    )
    (defun UDC_LegCumulator:object{IgnisCollectorV4.OutputCumulator}
        (leg-key:string active-account:string)
        @doc "Cumulator for ONE named internal write leg (IG|LEGS). Replaces the hardcoded \
            \ UDC_<tier>Cumulator calls inside XI_/XB_ writers so every internal charge has a \
            \ name and a single place to be retuned."
        (UDC_ConstructOutputCumulator
            (UC_IgnisLeg leg-key)
            active-account
            (URC_IsVirtualGasZero)
            []
        )
    )
    (defun UDC_CustomCodeCumulator:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (UDC_ConstructOutputCumulator
                (* 5.0 (UC_IgnisLeg "tier-biggest"))
                (at 1 (ref-DALOS::UR_DemiurgoiID))
                (URC_IsVirtualGasZero)
                []
            )
        )
    )
    ;;
    (defun UDC_MakeModularCumulator:object{IgnisCollectorV4.ModularCumulator}
        (price:decimal active-account:string trigger:bool)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (interactor:string
                    (if (ref-DALOS::UR_AccountType active-account)
                        active-account
                        BAR
                    )
                )
            )
            (if trigger
                {"ignis"        : 0.0
                ,"interactor"   : BAR}
                {"ignis"        : price
                ,"interactor"   : interactor}
            )
        )
    )
    (defun UDC_MakeOutputCumulator:object{IgnisCollectorV4.OutputCumulator}
        (input-modular-cumulator-chain:[object{IgnisCollectorV4.ModularCumulator}] output-lst:list)
        {"cumulator-chain"  : input-modular-cumulator-chain
        ,"output"           : output-lst}
    )
    (defun UDC_ConcatenateOutputCumulators:object{IgnisCollectorV4.OutputCumulator}
        (input-output-cumulator-chain:[object{IgnisCollectorV4.OutputCumulator}] new-output-lst:list)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (folded-obj:[[object{IgnisCollectorV4.ModularCumulator}]]
                    (fold
                        (lambda
                            (acc:[[object{IgnisCollectorV4.ModularCumulator}]] idx:integer)
                            (ref-U|LST::UC_AppL
                                acc
                                (at "cumulator-chain" (at idx input-output-cumulator-chain))
                            )
                        )
                        []
                        (enumerate 0 (- (length input-output-cumulator-chain) 1))
                    )
                )
            )
            {"cumulator-chain"  : (fold (+) [] folded-obj)
            ,"output"           : new-output-lst}
        )
    )
    (defun UDC_CompressOutputCumulator:object{IgnisCollectorV4.CompressedCumulator}
        (input-output-cumulator:object{IgnisCollectorV4.OutputCumulator})
        @doc "Merges same-interactor legs of a cumulator-chain into one (interactor, summed-ignis) \
            \ entry each. Optimized (DALOS audit, post-#8H): uses the local single-pass \
            \ UC_FindKeyIndex instead of U|LST::UC_Search (which does ~4x the traversals for a \
            \ question this caller only ever needs one index for), and folds the accumulator as a \
            \ bare object instead of a throwaway 1-element list, dropping a UC_ReplaceAt/UC_Chain \
            \ call every iteration. Output is provably identical to the prior implementation — see \
            \ REPL/_scratch_ignis_compress_prime_optimization.repl."
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (cumulator-chain-input:[object{IgnisCollectorV4.ModularCumulator}]
                    (at "cumulator-chain" input-output-cumulator)
                )
                (folded-obj:object{IgnisCollectorV4.CompressedCumulator}
                    (fold
                        (lambda
                            (acc:object{IgnisCollectorV4.CompressedCumulator} idx:integer)
                            (let
                                (
                                    (read-ignis-price:decimal (at "ignis" (at idx cumulator-chain-input)))
                                    (read-interactor:string (at "interactor" (at idx cumulator-chain-input)))
                                    (interactor-position:integer (UC_FindKeyIndex (at "interactors" acc) read-interactor))
                                )
                                (if (= interactor-position -1)
                                    {
                                        "ignis-prices"  : (ref-U|LST::UC_AppL (at "ignis-prices" acc) read-ignis-price),
                                        "interactors"   : (ref-U|LST::UC_AppL (at "interactors" acc) read-interactor)
                                    }
                                    (let
                                        (
                                            (ignis-amount-in-acc:decimal (at interactor-position (at "ignis-prices" acc)))
                                            (updated-ignis-amount:decimal (+ read-ignis-price ignis-amount-in-acc))
                                        )
                                        {
                                            "ignis-prices"  : (ref-U|LST::UC_ReplaceAt (at "ignis-prices" acc) interactor-position updated-ignis-amount),
                                            "interactors"   : (at "interactors" acc)
                                        }
                                    )
                                )
                            )
                        )
                        (at 0 EMPTY_CC)
                        (enumerate 0 (- (length cumulator-chain-input) 1))
                    )
                )
            )
            folded-obj
        )
    )
    (defun UDC_PrimeIgnisCumulator:object{IgnisCollectorV4.PrimedCumulator}
        (patron:string input:object{IgnisCollectorV4.CompressedCumulator})
        @doc "Splits each compressed leg into a smart-account cut and a principal/BAR cut per the \
            \ GAS_QUARTER fee-share. Optimized (DALOS audit, post-#8H) the same way as \
            \ UDC_CompressOutputCumulator above — see that function's @doc."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (fll:integer (length (at "ignis-prices" input)))
                (ignis-discount:decimal (ref-DALOS::URC_IgnisGasDiscount patron))
                (folded-obj:object{IgnisCollectorV4.CompressedCumulator}
                    (fold
                        (lambda
                            (acc:object{IgnisCollectorV4.CompressedCumulator} idx:integer)
                            (let
                                (
                                    (input-ignis-price:decimal (at idx (at "ignis-prices" input)))
                                    (input-ignis-price-discounted:decimal (* input-ignis-price ignis-discount))
                                    (input-interactor:string (at idx (at "interactors" input)))
                                    (iz-interactor-principal:bool
                                        (if (= input-interactor BAR)
                                            true
                                            false
                                        )
                                    )
                                    (smart-ignis-amount:decimal
                                        (if iz-interactor-principal
                                            0.0
                                            (* GAS_QUARTER input-ignis-price-discounted)
                                        )
                                    )
                                    (prime-ignis-amount:decimal (- input-ignis-price-discounted smart-ignis-amount))
                                    ;;
                                    (principal-interactor-position:integer (UC_FindKeyIndex (at "interactors" acc) BAR))
                                    (principal-interactor-exists:bool (!= principal-interactor-position -1))
                                )
                                (if principal-interactor-exists
                                    ;;Wen principal interactor already exists
                                    (let
                                        (
                                            (principal-interactor-current-ignis-amount:decimal (at principal-interactor-position (at "ignis-prices" acc)))
                                            (updated-interactor-ignis-amount:decimal (+ principal-interactor-current-ignis-amount prime-ignis-amount))
                                        )
                                        (if iz-interactor-principal
                                            ;;Wen interactor is principal
                                            {
                                                "ignis-prices"  : (ref-U|LST::UC_ReplaceAt (at "ignis-prices" acc) principal-interactor-position updated-interactor-ignis-amount),
                                                "interactors"   : (ref-U|LST::UC_AppL (at "interactors" acc) input-interactor)
                                            }
                                            ;;Wen interactor is not principal
                                            {
                                                "ignis-prices"  : (ref-U|LST::UC_AppL (ref-U|LST::UC_ReplaceAt (at "ignis-prices" acc) principal-interactor-position updated-interactor-ignis-amount) smart-ignis-amount),
                                                "interactors"   : (ref-U|LST::UC_AppL (at "interactors" acc) input-interactor)
                                            }
                                        )
                                    )
                                    ;;Wen principal interactor doesnt exit yet
                                    (if iz-interactor-principal
                                        ;;Wen interactor is principal
                                        {
                                            "ignis-prices"  : (ref-U|LST::UC_AppL (at "ignis-prices" acc) prime-ignis-amount),
                                            "interactors"   : (ref-U|LST::UC_AppL (at "interactors" acc) input-interactor)
                                        }
                                        ;;Wen interactor is not principal
                                        {
                                            "ignis-prices"  : (ref-U|LST::UC_AppL (ref-U|LST::UC_AppL (at "ignis-prices" acc) prime-ignis-amount) smart-ignis-amount),
                                            "interactors"   : (ref-U|LST::UC_AppL (ref-U|LST::UC_AppL (at "interactors" acc) BAR) input-interactor)
                                        }
                                    )
                                )
                            )
                        )
                        (at 0 EMPTY_CC)
                        (enumerate 0 (- fll 1))
                    )
                )
            )
            {"primed-cumulator" : folded-obj}
        )
    )
    (defun OI|UDC_ClientInfo:object{OuronetInfoV4.ClientInfo}
        (a:[string] b:[string] c:object{OuronetInfoV4.ClientIgnisCosts} d:object{OuronetInfoV4.ClientStoaCosts} e:list)
        {"pre-text"         : a
        ,"post-text"        : b
        ,"ignis"            : c
        ,"stoa"           : d
        ,"output"           : e}
    )
    (defun OI|UDC_ClientIgnisCosts:object{OuronetInfoV4.ClientIgnisCosts}
        (a:decimal b:decimal c:decimal d:string)
        {"ignis-discount"   : a
        ,"ignis-full"       : b
        ,"ignis-need"       : c
        ,"ignis-text"       : d}
    )
    (defun OI|UDC_ClientStoaCosts:object{OuronetInfoV4.ClientStoaCosts}
        (a:decimal b:decimal c:decimal d:[decimal] e:[string] f:string)
        {"stoa-discount"  : a
        ,"stoa-full"      : b
        ,"stoa-need"      : c
        ,"stoa-split"     : d
        ,"stoa-targets"   : e
        ,"stoa-text"      : f}
    )
    (defun OI|UDC_FullStoaCosts:object{OuronetInfoV4.ClientStoaCosts} (kfp:decimal)
        (let
            (
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                ;;
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (stoa-split:[decimal] (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit kfp STOAPREC))
                (stoa-targets:[string] (OI|UR_StoaTargets))
                (stoa-price:string (OI|UC_ConvertPrice (* kfp stoa-pid)))
                (stoa-text:string
                    (format "Operation costs {} STOA valued at {} with no further discounts applied." [kfp stoa-price])
                )
            )
            (OI|UDC_ClientStoaCosts
                1.0
                kfp
                kfp
                stoa-split
                stoa-targets
                stoa-text
            )
        )
    )
    (defun OI|UDC_StoaCosts:object{OuronetInfoV4.ClientStoaCosts} (patron:string kfp:decimal)
        (let
            (
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                ;;
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (stoa-discount:decimal (ref-DALOS::URC_StoaGasDiscount patron))
                (discount-percent:string (format "{}%" [(* 100.0 (- 1.0 stoa-discount))]))
                (stoa-need:decimal (floor (* stoa-discount kfp) STOAPREC))
                (stoa-split:[decimal] (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit stoa-need STOAPREC))
                (stoa-targets:[string] (OI|UR_StoaTargets))
                (stoa-need-price:string (OI|UC_ConvertPrice (* stoa-need stoa-pid)))
                (stoa-text:string
                    (if (= stoa-discount 1.0)
                        (format "Operation costs {} STOA valued at {} with no further discounts applied." [stoa-need stoa-need-price])
                        (format "Operation costs {} STOA discounted by {} to {} STOA valued at {}"
                            [kfp discount-percent stoa-need stoa-need-price]
                        )
                    )
                )
            )
            (OI|UDC_ClientStoaCosts
                stoa-discount
                kfp
                stoa-need
                stoa-split
                stoa-targets
                stoa-text
            )
        )
    )
    (defun OI|UDC_NoStoaCosts:object{OuronetInfoV4.ClientStoaCosts} ()
        (OI|UDC_ClientStoaCosts
            1.0
            0.0
            0.0
            [0.0]
            [BAR]
            "Operation is free of native Stoa (STOA)"
        )
    )
    (defun OI|UDC_DynamicStoaCost:object{OuronetInfoV4.ClientStoaCosts} (patron:string kfp:decimal)
        (if (= kfp 0.0)
            (OI|UDC_NoStoaCosts)
            (OI|UDC_StoaCosts patron kfp)
        )
    )
    ;;
    (defun OI|UDC_IgnisCosts:object{OuronetInfoV4.ClientIgnisCosts} (patron:string ifp:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                ;;
                (ignis-discount:decimal (ref-DALOS::URC_IgnisGasDiscount patron))
                (discount-percent:string (format "{}%" [(* 100.0 (- 1.0 ignis-discount))]))
                (ignis-need:decimal (* ignis-discount ifp))
                (ignis-need-price (OI|UC_ConvertPrice (/ ignis-need 100.0)))
                (ignis-text:string
                    (if (= ignis-discount 1.0)
                        (format "Operation costs {} IGNIS valued at {} with no further discounts applied." [ignis-need ignis-need-price])
                        (format "Operation costs {} IGNIS discounted by {} to {} IGNIS valued at {}"
                            [(floor ifp) discount-percent ignis-need ignis-need-price]
                        )
                    )
                )
            )
            (OI|UDC_ClientIgnisCosts
                ignis-discount
                ifp
                ignis-need
                ignis-text
            )
        )
    )
    (defun OI|UDC_NoIgnisCosts:object{OuronetInfoV4.ClientIgnisCosts} ()
        (OI|UDC_ClientIgnisCosts
            1.0
            0.0
            0.0
            "Operation is free of Ouronet GAS (IGNIS)"
        )
    )
    (defun OI|UDC_DynamicIgnisCost:object{OuronetInfoV4.ClientIgnisCosts} (patron:string ifp:decimal)
        (if (= ifp 0.0)
            (OI|UDC_NoIgnisCosts)
            (OI|UDC_IgnisCosts patron ifp)
        )
    )
    ;;{5.2}  Compute [UC]
    (defun UC_IgnisWeight:decimal (key:string)
        @doc "Reads one mechanical pricing weight from the central IG|WEIGHTS map (tx, ins, \
            \ upd-per-4f, xcall, w-s..w-xl, r-s..r-xl, wipe-nonce, frag-nonce). The SINGLE \
            \ source of truth for component pricing — an unknown key fails fast via <at>."
        (at key IG|WEIGHTS)
    )
    (defun UC_IgnisDeter:decimal (key:string)
        @doc "Reads one deterrence multiplier (on the IG|TX base unit) from the central \
            \ IG|DETER map — usage/setup/auth/fee tiers + the owner-priced issuance and \
            \ AQP-family tiers (2026-09-05 batch). 1 ignis = 1 USD/EUR cent. An unknown \
            \ key fails fast via <at>."
        (at key IG|DETER)
    )
    (defun UC_IgnisLeg:decimal (leg-key:string)
        @doc "Price of ONE named internal write leg, from IG|LEGS. Charged by XI_/XB_ writers \
            \ for the persistence work a single write does — not a client-op price. Fails fast \
            \ on an unknown key."
        (at leg-key IG|LEGS)
    )
    (defun UC_IgnisComponents:decimal (op-key:string)
        @doc "The op's own computed IGNIS consumption (its real work), from IG|COMPONENTS. \
            \ Keyed by the Talos client name <ENTITY>|<FN>. Fails fast on an unknown op."
        (at op-key IG|COMPONENTS)
    )
    (defun UC_IgnisPrice:decimal (op-key:string deter-key:string)
        @doc "THE price of a client op: deterrence + its proper ignis computation. Every \
            \ URCi_* reader should bill through this, so a price lives in exactly one place. \
            \ 1 IGNIS = 1 US/EUR cent."
        (+ (UC_IgnisDeter deter-key) (UC_IgnisComponents op-key))
    )
    (defun UC_IgnisPriceScaled:decimal (op-key:string deter-key:string weight-key:string n:integer)
        @doc "Per-item variant: deter + components + n x the per-item surcharge (wipe-nonce, \
            \ frag-nonce, ...). For ops whose work scales with a nonce/receiver/hop count."
        (+ (UC_IgnisPrice op-key deter-key) (* (dec n) (UC_IgnisWeight weight-key)))
    )
    (defun UC_StoaPrice:decimal (deter-key:string)
        @doc "STOA leg for ISSUE functions: the SAME DOLLAR VALUE as the deter, converted at \
            \ the live STOA price. 1 IGNIS = 1 cent, so deter/100 = dollars; dividing by the \
            \ STOA price gives the STOA amount. STOA is hard-pegged at $0.10 today, so $40 of \
            \ deter = 400 STOA; when a real price lands the AMOUNT moves but the VALUE holds. \
            \ \
            \ CORRECTED 2026-10-02 (owner). This read a USAGE-PRICES table key for the STOA \
            \ peg, and that table is for prices of USAGE -- not for the price of STOA \
            \ itself. The canonical STOA/USD reader is U|CT::UR_STOA-PID|Price, the \
            \ DIA oracle stub, used in ~40 places across the tree INCLUDING TWICE IN THIS \
            \ MODULE a hundred lines above (OI|UDC_FullStoaCosts). This function was the \
            \ only reader of that table key anywhere, and the lone outlier in its own file. \
            \ \
            \ Both answer 0.1 today, so nothing moves. The cost was twofold and elsewhere: \
            \ the key was NEVER WRITTEN on mainnet, so every STOA-charging op died on an \
            \ uncatchable read, while [4.0] seeds it in the REPL so the divergence could \
            \ not surface in test. And writing the row would have papered over it until the \
            \ day a real oracle landed -- wiring it changes UR_STOA-PID|Price and leaves \
            \ the table untouched, so the two would then silently disagree."
        (let
            (
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
            )
            (/ (/ (UC_IgnisDeter deter-key) 100.0) (ref-U|CT|DIA::UR_STOA-PID|Price))
        )
    )
    (defun UC_FeeUnlockPrice:[decimal] ()
        @doc "Cost of unlocking fee parameters: [IGNIS STOA] = a FLAT $50 + $50, every unlock \
            \ (owner 2026-09-06). Returns the same 2-element shape the retired escalating \
            \ ladder returned, so call sites kept their structure; the <unlocks> count no longer \
            \ changes the price. That ladder (U|DEC/U|ATS/U|DPTF UC_UnlockPrice) had been dead \
            \ code since the flattening and was DELETED 2026-09-10. Used by DPTF|C_ToggleFeeLock, \
            \ ATS|C_ToggleParameterLock and SWP|C_ToggleFeeLock."
        [(UC_IgnisDeter "fee-unlock") (UC_StoaPrice "fee-unlock")]
    )
    (defun UC_FindKeyIndex:integer (key-lst:[string] key:string)
        @doc "First index of key in key-lst, or -1 if absent. Single linear scan, local to the \
            \ compress/prime pipeline below (UDC_CompressOutputCumulator/UDC_PrimeIgnisCumulator) \
            \ only — NOT a general-purpose replacement for U|LST::UC_Search, whose documented \
            \ contract (return every matching index) is different and untouched by this helper."
        (if (= (length key-lst) 0)
            -1
            (fold
                (lambda
                    (found:integer idx:integer)
                    (if (and (= found -1) (= (at idx key-lst) key)) idx found)
                )
                -1
                (enumerate 0 (- (length key-lst) 1))
            )
        )
    )
    ;;
    ;;[OURONET-INFO] Functions — shared cost/format vocabulary (relocated from INFO-ZERO;
    ;;  must live pre-Talos so Talos + all cost modules + Z_Reads presentation can reach it)
    (defun OI|UC_IfpFromOutputCumulator:decimal (input:object{IgnisCollectorV4.OutputCumulator})
        (let
            (
                (cc:[object{IgnisCollectorV4.ModularCumulator}] (at "cumulator-chain" input))
            )
            (fold
                (lambda
                    (acc:decimal idx:integer)
                    (+ acc (at "ignis" (at idx cc)))
                )
                0.0
                (enumerate 0 (- (length cc) 1))
            )
        )
    )
    (defun OI|UC_ShortAccount:string (account:string)
        (concat
            [
                (take 5 account)
                "..."
                (take -3 account)
            ]
        )
    )
    (defun OI|UC_ConvertPrice:string (input-price:decimal)
        (let
            (
                (number-of-decimals:integer (if (<= input-price 1.00) 3 2))
                (converted:decimal
                    (if (< input-price 1.00)
                        (floor (* input-price 100.0) 3)
                        (floor input-price 2)
                    )
                )
                (s:string
                    (if (< input-price 1.00)
                        "¢"
                        "$"
                    )
                )
                (ss:string "<0.001¢")
            )
            (if (< input-price 0.00001)
                (format "{}" [ss])
                (format "{}{}" [converted s])
            )
        )
    )
    (defun OI|UC_FormatIndex:string (index:decimal)
        (let
            (
                (fi:decimal (floor index 12))
                (fis:string (format "{}" [fi]))
                (l1:string (take -3 fis))
                (l2:string (take -3 (drop -3 fis)))
                (l3:string (take -3 (drop -6 fis)))
                (l4:string (take -3 (drop -9 fis)))
                (whole:string (drop -13 fis))
            )
            (concat
                [whole ",[" l4 "." l3 "." l2 "." l1 "]"]
            )
        )
    )
    (defun OI|UC_FormatTokenAmount:string (amount:decimal)
        (format "{}" [(floor amount 4)])
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    (defun URC_Exception (account:string)
        (contains account GAS_EXCEPTION)
    )
    (defun URC_ZeroEliteGAZ (sender:string receiver:string)
        (let
            (
                (t1:bool (URC_Exception sender))
                (t2:bool (URC_Exception receiver))
            )
            (or t1 t2)
        )
    )
    (defun URC_ZeroGAZ:bool (id:string sender:string receiver:string)
        (let
            (
                (t1:bool (URC_ZeroGAS id sender))
                (t2:bool (URC_Exception receiver))
            )
            (or t1 t2)
        )
    )
    (defun URC_ZeroGAS:bool (id:string sender:string)
        (let
            (
                (t1:bool (URC_IsVirtualGasZeroAbsolutely id))
                (t2:bool (URC_Exception sender))
            )
            (or t1 t2)
        )
    )
    (defun URC_IsVirtualGasZeroAbsolutely:bool (id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (t1:bool (URC_IsVirtualGasZero))
                (gas-id:string (ref-DALOS::UR_IgnisID))
                (t2:bool (if (or (= gas-id BAR)(= id gas-id)) true false))
            )
            (or t1 t2)
        )
    )
    (defun URC_IsVirtualGasZero:bool ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (if (ref-DALOS::UR_VirtualToggle)
                false
                true
            )
        ) 
    )
    (defun URC_IsNativeGasZero:bool ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (if (ref-DALOS::UR_NativeToggle)
                false
                true
            )
        )
    )
    ;;
    ;;[DALOS-URCi] cost readers — the single source for each DALOS client op's tier choice.
    ;;  DALOS deploys below IGNIS (cannot host these); Talos bills through them and the Z_Reads
    ;;  presentation derives its preview from the same call, so billing and preview never drift.
    (defun DALOS|URCi_ControlSmartAccount:object{IgnisCollectorV4.OutputCumulator} (account:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_ControlSmartAccount" "setup")
            account (URC_IsVirtualGasZero) [])
    )
    (defun DALOS|URCi_RotateGovernor:object{IgnisCollectorV4.OutputCumulator} (account:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_RotateGovernor" "auth")
            account (URC_IsVirtualGasZero) [])
    )
    (defun DALOS|URCi_RotateGuard:object{IgnisCollectorV4.OutputCumulator} (account:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_RotateGuard" "auth")
            account (URC_IsVirtualGasZero) [])
    )
    (defun DALOS|URCi_RotateStoa:object{IgnisCollectorV4.OutputCumulator} (account:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_RotateStoa" "auth")
            account (URC_IsVirtualGasZero) [])
    )
    (defun DALOS|URCi_RotateSovereign:object{IgnisCollectorV4.OutputCumulator} (account:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_RotateSovereign" "auth")
            account (URC_IsVirtualGasZero) [])
    )
    (defun DALOS|URCi_UpdateEliteAccount:object{IgnisCollectorV4.OutputCumulator} (patron:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_UpdateEliteAccount" "usage")
            patron (URC_IsVirtualGasZero) [])
    )
    (defun DALOS|URCi_UpdateEliteAccountSquared:object{IgnisCollectorV4.OutputCumulator} (patron:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_UpdateEliteAccountSquared" "usage")
            patron (URC_IsVirtualGasZero) [])
    )
    ;;  STOA-billed DALOS ops: the URCi returns the native fair price (the tier "key" single-sourced)
    (defun DALOS|URCi_DeploySmartAccount:decimal ()
        @doc "STOA price of deploying a smart Ouronet account: $10 of value, converted at the live \
            \ STOA price (UC_StoaPrice). Returns 0.0 while DALOS's account-creation-stoa switch \
            \ is OFF, so onboarding is free even when global STOA collection is ON — that switch \
            \ is the single gate, and both the exec path and the INFO preview read it here."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (if (ref-DALOS::UR_AccountCreationStoa) (UC_StoaPrice "acct-smart") 0.0)
        )
    )
    (defun DALOS|URCi_DeployStandardAccount:decimal ()
        @doc "STOA price of deploying a standard Ouronet account: $5 of value, converted at the live \
            \ STOA price (UC_StoaPrice). Returns 0.0 while DALOS's account-creation-stoa switch \
            \ is OFF, so onboarding is free even when global STOA collection is ON — that switch \
            \ is the single gate, and both the exec path and the INFO preview read it here."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (if (ref-DALOS::UR_AccountCreationStoa) (UC_StoaPrice "acct-standard") 0.0)
        )
    )
    (defun OI|UR_StoaTargets:[string] ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            [
                (at 2 (ref-DALOS::UR_DemiurgoiID))
                DALOS|SC_NAME
                (at 1 (ref-DALOS::UR_DemiurgoiID))
                OUROBOROS|SC_NAME
            ]
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    (defun UEV_TwentyFourPrecision (amount:decimal)
        @doc "Enforces a 24 Precision, for use with IGNIS Token."
        (enforce
            (= (floor amount 24) amount)
            (format "The GAS Amount of {} is not a valid GAS Amount decimal wise" [amount])
        )
    )
    (defun UEV_Patron (patron:string)
        @doc "Capability that ensures a DALOS account can act as gas payer, enforcing all necesarry restrictions"
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (if (ref-DALOS::UR_AccountType patron)
                (do
                    (enforce (= patron DALOS|SC_NAME) "Only the DALOS Account can be a Smart Patron")
                    (ref-DALOS::CAP_EnforceAccountOwnership DALOS|SC_NAME)
                )
                (ref-DALOS::CAP_EnforceAccountOwnership patron)
            )
        )
    )
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;Protection: Class 3 — Custom: IGNIS|C>COLLECT
    (defun XI_IgnisCollector (patron:string interactor:string amount:decimal)
        (require-capability (IGNIS|C>COLLECT patron interactor amount))
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (collector:string
                    (if (= interactor BAR)
                        (ref-DALOS::UR_Tanker)
                        interactor
                    )
                )
            )
            (ref-DALOS::XE_IgnisIncrement false amount)
            (XI_IgnisTransfer patron collector amount)
        )
    )
    ;;Protection: Class 3 — Custom: IGNIS|C>TRANSFER
    (defun XI_IgnisTransfer (sender:string receiver:string ta:decimal)
        (require-capability (IGNIS|C>TRANSFER sender receiver ta))
        (XI_IgnisDebit sender ta)
        (XI_IgnisCredit receiver ta)
    )
    ;;Protection: Class 3 — Custom: IGNIS|C>DEBIT
    (defun XI_IgnisDebit (sender:string ta:decimal)
        (require-capability (IGNIS|C>DEBIT sender ta))
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::XB_UpdateBalance sender false 
                (- (ref-DALOS::UR_TF_AccountSupply sender false) ta)
            )
        )
    )
    ;;Protection: Class 3 — Custom: IGNIS|C>CREDIT
    (defun XI_IgnisCredit (receiver:string ta:decimal)
        (require-capability (IGNIS|C>CREDIT receiver))
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::XB_UpdateBalance receiver false 
                (+ (ref-DALOS::UR_TF_AccountSupply receiver false) ta)
            )
        )
    )
    ;;THE UNMANAGED MOVER, 2026-11-26. Was coin's `transfer`, whose TRANSFER cap is @managed:
    ;;it has to be INSTALLED with an exact amount, so a caller computing its amount from a
    ;;BALANCE has no number to sign. `coin.TRANSMIT` and `coin.TRANSFER` differ in exactly that
    ;;one word -- both compose `X_TRANSFER`, whose `DEBIT` enforces
    ;;`(enforce-guard (UR_Guard sender))`. THE SENDER IS STILL PROVEN; only the amount BOUND is
    ;;given up. See modules/stoa/native-movers.md.
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XB_MoveDalosFuel (executor:string executee:string amount:decimal)
        @doc "Move native STOA fuel in a SINGLE PASS, from one account to another. A ZERO amount is a NO-OP, not a transfer: Stoa's coin \
            \ enforces (> amount 0.0), so passing 0.0 aborts the whole transaction. Zero legs are \
            \ NORMAL -- the account-creation STOA switch prices onboarding at 0.0 while it is OFF, \
            \ and a small dollar-pegged amount can round one of the four legs to zero. This guard \
            \ is why neither the fee path nor LIQUID can call coin.transfer directly. \
            \ \
            \ MOVE vs COLLECT: this moves fuel BETWEEN two accounts (LIQUID's migrate / wrap / \
            \ unwrap). XB_CollectDalosFuel takes a SPLIT and fans one payment out to the four \
            \ protocol accounts. Same zero-guard underneath, two different jobs, two names. \
            \ \
            \ THIS IS THE PROTECTION POINT FOR THE WHOLE STOA PATH. Every collector -- full, \
            \ discounted, triggered -- funnels its four legs through here, so gating HERE gates \
            \ all of them. P|UEV_IMC checks the transaction's signatures against the registered \
            \ inter-module guards, which is depth-invariant: it gives the same answer at any \
            \ call depth, so repeating it at every level above would be identical work for an \
            \ identical answer."
        (P|UEV_IMC)
        (if (> amount 0.0)
            (let
                (
                    (ref-coin:module{stoa-ns.stoic-fungible-v1} coin)
                )
                (ref-coin::C_Transmit executor executee amount)
            )
            "Zero STOA leg -- nothing transferred"
        )
    )
    ;;Protection: Class 1 — Innate protection offered by XB_MoveDalosFuel
    (defun XB_CollectDalosFuel (patron:string amount:decimal)
        @doc "COLLECT native STOA fuel from <patron>'s Stoa account and fan it out over the \
            \ protocol's INNATE 10/20/30/40 split -- 10% Demiourgos.Holdings, 30% Ouronet \
            \ Maintenance, 40% STOA-Ouroboros, 20% STOA-Dalos (the gas station). \
            \ \
            \ THE SPLIT IS NOT A PARAMETER, deliberately. It used to be, and that let a caller \
            \ hand this function any four numbers -- including four that do not sum to the \
            \ amount, or that pay the wrong accounts. There is no legitimate second split, so \
            \ taking one as input could only ever be a way to get it wrong. \
            \ \
            \ MOVE vs COLLECT: XB_MoveDalosFuel moves fuel BETWEEN two accounts (LIQUID's \
            \ migrate / wrap / unwrap). This one collects it TO the protocol."
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (demiurgoi:[string] (ref-DALOS::UR_DemiurgoiID))
                    (stoa-sender:string (ref-DALOS::UR_AccountStoa patron))
                    (split:[decimal] (ref-DALOS::URC_SplitSTOAPricesFull amount))
                )
                (do
                    (XB_MoveDalosFuel stoa-sender (ref-DALOS::UR_AccountStoa (at 2 demiurgoi)) (at 0 split))
                    (XB_MoveDalosFuel stoa-sender (ref-DALOS::UR_AccountStoa (at 1 demiurgoi)) (at 2 split))
                    (XB_MoveDalosFuel stoa-sender (ref-DALOS::UR_AccountStoa OUROBOROS|SC_NAME) (at 3 split))
                    (XB_MoveDalosFuel stoa-sender (ref-DALOS::UR_AccountStoa DALOS|SC_NAME) (at 1 split))
                )
            )
    )
    ;;Protection: Class 1 — Innate protection offered by XB_CollectStoaFull
    (defun XB_CollectStoaDiscountedFrom (patron:string discount-account:string amount:decimal trigger:bool)
        @doc "Discounted STOA collection: the FULL collector applied to an amount that has first \
            \ been clamped by <discount-account>'s Elite discount. \
            \ \
            \ That is the whole difference, and it is worth stating because it used to be a \
            \ SECOND 25-line copy of the collector that differed from the full one in a single \
            \ expression. The discount applies to the TOTAL before the split -- \
            \ URC_SplitSTOAPrices is literally UC_TenTwentyThirtyFourtySplit of (discount x \
            \ price) -- so discounting the amount and collecting in full is not an approximation \
            \ of the old behaviour, it IS the old behaviour. \
            \ \
            \ <discount-account> is usually the patron; it differs only where the spec says the \
            \ discount follows the asset rather than the payer."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (XB_CollectStoaFull patron
                (* (ref-DALOS::URC_StoaGasDiscount discount-account) amount) trigger)
        )
    )
    ;;Protection: Class 1 — Innate protection offered by XB_CollectDalosFuel
    (defun XB_CollectStoaFull (patron:string amount:decimal trigger:bool)
        @doc "THE STOA COLLECTOR -- charges <amount> in full, no Elite discount. Every other STOA \
            \ entrypoint in this module is a wrapper on it. <trigger> true means collection is \
            \ switched OFF and the call is a documented no-op."
        (if (not trigger)
            (XB_CollectDalosFuel patron amount)
            (format "While Stoa Collection is {}, the {} STOA could not be collected" [trigger amount])
        )
    )
    ;;Protection: Class 1 — Innate protection offered by XB_CollectStoaDiscountedFrom
    (defun XB_CollectStoaWithTrigger (patron:string amount:decimal trigger:bool)
        @doc "Discounted STOA collection with an EXPLICIT trigger. Discount is read from the \
            \ patron's own account."
        (XB_CollectStoaDiscountedFrom patron patron amount trigger)
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_CollectStoa (patron:string amount:decimal)
        @doc "Discounted STOA collection, trigger read from the live native-gas switch. The \
            \ ordinary entrypoint: 28 call sites across 17 modules use this one."
        (P|UEV_IMC)
        (XB_CollectStoaWithTrigger patron amount (URC_IsNativeGasZero))
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_CollectIgnis
        (patron:string input-output-cumulator:object{IgnisCollectorV4.OutputCumulator})
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (compressed-cumulator:object{IgnisCollectorV4.CompressedCumulator}
                    (UDC_CompressOutputCumulator input-output-cumulator)
                )
                (primed-cumulator:object{IgnisCollectorV4.PrimedCumulator}
                    (UDC_PrimeIgnisCumulator patron compressed-cumulator)
                )
                (ignis-prices:[decimal] (at "ignis-prices" (at "primed-cumulator" primed-cumulator)))
                (ignis-sum:decimal (fold (+) 0.0 ignis-prices))
                ;;RT-I-001 FIX (2026-09-15, owner design confirmed). This read
                ;;`(ref-DALOS::UR_AccountType patron)` -- the `smart-contract` flag, which
                ;;XI_DeploySmartAccount sets to `true` UNCONDITIONALLY for EVERY smart account,
                ;;including the seven system ones and every user account created through the
                ;;PERMISSIONLESS client wrapper DALOS|C_DeploySmartAccount (TS01-C1:311).
                ;;
                ;;OWNER: "an IGNIS gas payer account can only be a STANDARD account. A smart account
                ;;can never be a gassless payer, EXCEPT one single account hardcoded into the code,
                ;;to allow admin-based gassless IGNIS transactions -- the Ouroboros daily minter uses
                ;;such a gassless patron. No other smart account should have this property."
                ;;
                ;;That account is `GOV|DALOS|SC_NAME`: 03_DSP+.pact binds
                ;;`(defconst GASLESS-PATRON (URC_Gassless))` and `URC_Gassless` returns it. But that
                ;;was a CALLER-SIDE CONVENTION, not an enforcement -- DSP chose to pass one account
                ;;while this line exempted any smart one. RT-C-001's lesson in a new place: a
                ;;convention that is honoured is indistinguishable from a rule that is enforced,
                ;;until someone does not honour it. The GAS_PAYER Case 3 custom-code door let an
                ;;attacker write the patron into their OWN transaction text, where DSP's discipline
                ;;has no reach at all -- see RedTeam/[RT-I]_GasStation.repl.
                ;;
                ;;SAFE TO NARROW, MEASURED: resolving every call site that passes a smart-account
                ;;constant as a FIRST argument, against the callee's actual first PARAMETER NAME,
                ;;gives 37 genuine `patron` slots and ALL 37 are in 03_DSP+.pact. The sovereign hits
                ;;that looked like patrons are not -- VST::C_Freeze takes `freezer`, C_Sleep takes
                ;;`sleeper`, C_Hibernate takes `hibernator`, SWPLC::C_Fuel takes `account`. Nothing
                ;;outside DSP relies on this exemption.
                (iz-gassles-patron:bool (= patron (ref-DALOS::GOV|DALOS|SC_NAME)))
                (virtual-gas-toggle:bool (ref-DALOS::UR_VirtualToggle))
            )
            (if (and (!= ignis-sum 0.0) (not iz-gassles-patron))
                (if virtual-gas-toggle
                    (with-capability (IGNIS|C>DC patron)
                        (let
                            (
                                (icl:integer (length ignis-prices))
                                (primed-collector:object{IgnisCollectorV4.CompressedCumulator} 
                                    (at "primed-cumulator" primed-cumulator)
                                )
                            )
                            (map
                                (lambda
                                    (idx:integer)
                                    (let
                                        (
                                            (interactor:string (at idx (at "interactors" primed-collector)))
                                            (amount:decimal (at idx (at "ignis-prices" primed-collector)))
                                        )
                                        ;;A leg priced at 0.0 (or, if ever misconfigured, negative) is a
                                        ;;legitimately free leg for THIS interactor within an otherwise-
                                        ;;billable bundle — skip collecting it instead of hitting
                                        ;;IGNIS|C>TRANSFER's unconditional (> ta 0.0) enforce, which would
                                        ;;otherwise abort the whole batch over one free leg (DALOS audit
                                        ;;#8H). Ties into the same IGNIS|S>FREE event already used for the
                                        ;;all-free case, so a free leg is still observable on-chain.
                                        (if (> amount 0.0)
                                            (with-capability (IGNIS|C>COLLECT patron interactor amount)
                                                (XI_IgnisCollector patron interactor amount)
                                            )
                                            (with-capability (IGNIS|S>FREE) true)
                                        )
                                    )
                                )
                                (enumerate 0 (- icl 1))
                            )
                            (ref-DALOS::XE_IncrementOuronetAccountNonce patron)
                        )
                    )
                    (with-capability (IGNIS|S>FREE)
                        true
                    )
                )
                (with-capability (IGNIS|S>FREE)
                    true
                )
            )
        )
    )
    ;;{5.7}  User [A/C]
    (defun C_DonateStoa (executor:string amount:decimal)
        @doc "DONATE native STOA to the protocol -- the ONE legitimate standalone use of the \
            \ collection machinery, and the reason that machinery is otherwise protected. \
            \ \
            \ Every other collector here runs as part of an operation that is CHARGING a fee; none \
            \ may be called on its own, which is why they are X_ and IMC-gated. A donation is the \
            \ inverse: nobody is being charged, someone is giving. That makes it a true client \
            \ function. \
            \ \
            \ PATRONLESS by design: you cannot ask an account donating STOA to also pay IGNIS for \
            \ the privilege of donating. The donor is the EXECUTOR -- their own STOA, their own \
            \ initiative. \
            \ \
            \ Collected in FULL, no Elite discount: a discount on a voluntary gift is meaningless. \
            \ The same four-way split (10/30/40/20) applies as to any fee."
        (XB_CollectStoaFull executor amount false)
    )
    ;;
    ;;

)

;; --- tables for 02_IGNIS.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

