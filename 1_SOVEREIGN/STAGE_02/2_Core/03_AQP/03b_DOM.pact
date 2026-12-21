;; net: v1   ·   dev: v2   ;; BUMPED V1 -> V2, 2026-12-02: the ELITE CAPACITY REWRITE.
;; The tier factor m_u = (10-major)/10 is GONE. It made a HIGHER Elite tier give a LOWER
;; Dominance Point, so an elite-AURYN holder could mint LESS Sleeping and Frozen VESTA than
;; a stranger at the same stake -- the inverse of what the elite account is for, and it paid
;; for account-splitting twice over (smaller shares AND a bigger point each). Replaced by
;; DEB on the Dominance Point plus a NATIVE-elite-AURYN capacity multiplier; and the lane
;; mint ledger arrives with them. V1 IS LIVE ON STOACHAIN, so this is a real bump: the
;; cascade is 04_RPS, 04b_RPSC and 2_CITIZEN/Stage_Z/03_DSP+ (no interface names this one).
;; Deploy: load THIS file — interface + module ship together.
;; ==============================================================================
;; AQP-DOM — THE DOMINANCE POINT: an AQP EARNING ALGORITHM, tied to the Elite Account.
;;
;; IT IS NOT A VESTA MECHANIC, and the first version of this header said it was ("the
;; Dominance Point mathematics for the Primal VESTA reward lane"). Owner ruling, 2026-12-02:
;;
;;   "this now settles the Dominance design as its own AQP algorithm for earning that ties
;;    into the Elite Account, and should be treated as such"
;;
;; NOTHING HERE KNOWS WHAT VESTA IS. A DOMINANCE_SPLIT lane names three tokens — a REWARD
;; token A, a BELOW token B and an ABOVE token C — and this module decides, per user and per
;; epoch, how much of an accrual in A is paid in B rather than C, and by how much the pair is
;; scaled. Arm a second lane with tokens (A', B', C') and it behaves identically; the only
;; Vesta-specific thing in the whole system is the FORGE that consumes B and C, which lives in
;; 2_CITIZEN/Stage_Z/03_DSP+.pact and is a separate design.
;;
;; WHY IT IS A SEPARATE MODULE, and the number that forced it. 04_RPS.pact's emitted
;; deploy transaction measures 359,622 bytes against _deploybundle.py's 368,000 cap —
;; 8,378 bytes of headroom. The dominance work plus its interface lines is ~7,000, which
;; is not a margin, it is a coin flip. RPS has already been split once for exactly this
;; reason (see 04b_RPSC.pact's header), and the size charge grows as the SEVENTH power
;; of transaction bytes, so there is no raising the cap.
;;
;; THE SEAM. AQP-DOM deploys BEFORE 04_RPS so RPS can call it; a backward call is
;; unbuildable, and that direction is the only fixed thing about this split.
;;
;; CORRECTED 2026-12-02, AND THE OLD TEXT IS WORTH READING FOR WHAT IT PREDICTED. It said
;; AQP-DOM "owns no table, holds no capability beyond governance, reads nothing, and names
;; no other Ouronet interface — so a Schemas or RPS bump does NOT cascade into it." Every
;; clause of that is now false: two tables (DOM|T|Epoch, DOM|T|Mint), two forward X_ caps,
;; and four named interfaces — OuronetDalosV3, DemiourgosPactTrueFungibleV4,
;; AcquisitionScoresV15 and OuronetConstantsV2. It stopped being true in stages, each one
;; locally justified: the epoch table came here because RPS had no bytes for it, the score
;; reads because AQP-SCORE deploys earlier still, and the elite reads because the capacity
;; terms are per-account BY DEFINITION and nothing per-account is pure compute.
;; WHAT REMAINS TRUE is the only part that was load-bearing: the ARITHMETIC is pure compute
;; on arguments — UC_BelowFromEpochs, UCv_DominanceBaseThreshold, UC_EliteMultiplier and
;; UC_DominanceDebFactor all take their inputs and read nothing — which is what makes it
;; unit-testable corner by corner. A "names nothing" claim in a header is not a property:
;; nothing checks it, and it was contradicted by the file underneath it for two days.
;;
;; THE MECHANIC. A reward lane of kind DOMINANCE_SPLIT is injected with ONE token but pays
;; out in TWO: the part of a user's stake BELOW their Dominance Point collects as the lane's
;; BELOW token, the part ABOVE as its ABOVE token. (On the VESTA lane those three are Primal,
;; Raw and Condensed — an instance, not the definition.) The split is per-user
;; and therefore cannot be resolved at inject — the injector cannot know who will collect
;; or what their share will be. It is resolved at SETTLE, from the user's own score and
;;
;; AND THE POOL-SIDE QUANTITY DIFFERS BY FVT CLASS, which is the one asymmetry a reader has to
;; hold. The lane scalar `g` is derived from the FVT's VALUE, and `RPS::XI_DomScalar` supplies
;; a different value per class: a VAULT or treasury passes its aggregated RAW BASE SCORE, with
;; no conversion; a FARM passes the WSTOA-equivalent worth of the LP staked across all its
;; aggregated scores, because a farm may hold several LP tokens and WSTOA is the only common
;; denominator between them. A user is then compared against `g x m_u` using their BASE SCORE
;; on both classes — which is sound on a vault, where both sides are scores, and is the open
;; unit mismatch on a farm recorded as DEFECT-LEDGER 8.60.
;; the lane's recorded history, which is why this module exists at all.
;;
;; WHY A HISTORY IS NEEDED. The split of each slice must use the Dominance Point in force
;; WHEN THAT SLICE WAS EMITTED, not at collect. A user holding 7,500 across two injects
;; whose thresholds were 5,000 then 12,000 is owed 5,000+7,500 = 12,500 Raw and 2,500
;; Condensed. Reading only the current threshold (12,000) sees 7,500 under it and pays
;; ALL 15,000 as Raw. So RPS writes one {drps, g} row per inject — keyed by lane and
;; epoch, NEVER by user, which is what keeps inject O(1) in stakers — and the settle
;; replays them. Pinned by <<TX-DOM-TRACE>> in REPL/Stage_02/[6.2.17]_AQP-DOMINANCE.repl.
;; ==============================================================================

(interface AcquisitionDominanceV4
    @doc "THE DOMINANCE POINT -- an AQP earning algorithm, tied to the Elite Account, for reward \
        \ lanes of kind DOMINANCE_SPLIT. TOKEN-AGNOSTIC: a lane names a REWARD token, a BELOW \
        \ token and an ABOVE token, and this module decides per user and per epoch how much of \
        \ an accrual is paid BELOW rather than ABOVE, and by how much the pair scales with the \
        \ collector's Elite standing. It is NOT a VESTA mechanic -- VESTA is its first consumer \
        \ (owner ruling, 2026-12-02; see the file header). \
        \ The caller (04_RPS.pact) supplies the lane history and the user's scores; the \
        \ ARITHMETIC here is pure compute on arguments, which is what makes it unit-testable \
        \ corner by corner."

    ;;{1}  CAP
    ;;{2}  FUN
    ;;{3.2}  schemas
    (defschema DOM|Epoch
        @doc "Key = <FVT-ID> | <DPTF-ID> | <Score-Entity-ID> | <epoch>. The lane's dominance \
            \ history. NO USER IN THE KEY, which is the whole point: the Raw/Condensed split \
            \ costs nothing per staker at inject and is paid for by each user, in their own \
            \ transaction, when they settle. \
            \ THE SCORE ENTITY IS IN THE KEY BECAUSE THE ACCRUAL INDEX IS. URC_FvtTier1IndexRps \
            \ is single-tier for a VAULT or treasury (the lane-global current-rps, shared by \
            \ every member) but PER MEMBER for a FARM (member-deb-rps on FVT|T|RPS|Member, since \
            \ the farm splits each inject across members by STOA weight first). Replaying a \
            \ farm user against a lane-level drps would pay them the whole farm's index. \
            \ So: a vault writes ONE row per inject under CT_DOM_LANE_SCOPE and stays O(1) in \
            \ members; a farm writes one per member, inside the member loop its split already \
            \ runs, so inject gains no asymptotic cost there either. \
            \ <drps> is the index delta THIS inject added and <rps-after> the running index once \
            \ it had. Both are stored, and the redundancy is load-bearing: <drps> is what the \
            \ per-epoch Raw split needs, while <rps-after> is what lets a CAPPED replay stop \
            \ part-way through and still leave last-rps and last-epoch agreeing with each other. \
            \ <g> is the lane-level, ACCOUNT-FREE dominance scalar in force for that inject; a \
            \ user's own threshold is g x m_u, where m_u is their DEB -- the per-account term \
            \ having factored out, which is the whole reason one stored number per inject can \
            \ serve every account. CORRECTED 2026-12-02: m_u USED to be (10-tier)/10 and the \
            \ word here was TIER-FREE. The stored rows did not change meaning when the factor \
            \ did, and that is not luck -- it is what factoring the per-account term out BUYS. \
            \ g = CT_DOM_NO_POINT (-1.0) means no dominance point existed for that inject and \
            \ the whole of that slice is Raw. It is NOT 0.0 -- zero would cap every user at \
            \ nothing and send the lot to Condensed instead. \
            \ <cap> IS THE CEILING ON THE DOMINANCE POINT for that inject, absolute and in the \
            \ same units as <g>: CT_DOM_MAX_SHARE x V, i.e. 800 permille of whatever the FVT \
            \ was worth. It is STORED rather than re-derived because both it and <g> are \
            \ functions of V through a LADDER that lives in code, and a ladder edit must not \
            \ re-price epochs that stakers have not yet settled. Carries CT_DOM_NO_POINT \
            \ whenever <g> does, so the two columns are always readable as a pair. \
            \ BOTH ARE DERIVED AT WRITE TIME, inside XE_WriteEpoch, from the ONE primitive \
            \ RPS passes in -- the FVT value V. See that function for why V and not g crosses \
            \ the module boundary."
        drps:decimal
        rps-after:decimal
        g:decimal
        cap:decimal
        ;;
        ;;Select Keys
        fvt-id:string
        dptf-id:string
        score-entity-id:string
        epoch:integer
    )
    (defschema DOM|Mint
        @doc "Key = <DPTF-ID>, the lane token. ONE ROW PER REWARD TOKEN, aggregated over every \
            \ lane that pays it -- so a reward token has exactly one row however many \
            \ aggregators carry a lane paying it. (Primal VESTA is the first such token; \
            \ nothing in this schema is specific to it.) \
            \ WHY THIS LEDGER EXISTS AT ALL. A DOMINANCE_SPLIT collect BURNS the nominal lane \
            \ amount and MINTS the elite-scaled pair, so the two sides of that transaction are \
            \ DELIBERATELY UNEQUAL and the difference IS the expansion the elite multiplier \
            \ bought. Nothing else in the system can see it: the burn and the two mints are \
            \ DPTF supply movements on three different tokens, and no supply figure anywhere \
            \ separates `minted because it was earned` from `minted because the collector \
            \ holds elite AURYN`. Without this row the expansion is unobservable in arrears. \
            \ <base-paid> is what the lane actually funded; <bonus-minted> is what the \
            \ multiplier added. bonus/base over a known number of epochs IS the expansion \
            \ coefficient. <below-minted> + <above-minted> = base-paid + bonus-minted by \
            \ construction, which is what makes the row self-checking."
        base-paid:decimal
        bonus-minted:decimal
        below-minted:decimal
        above-minted:decimal
        ;;
        ;;Select Keys
        dptf-id:string
    )
    ;;{P5}  functions
    (defun P|UEV_IMC ())
    ;;{5.1}  Compute [UC/UCv]
    (defun UCk_Epoch:string (fvt-id:string dptf-id:string score-entity-id:string epoch:integer))
    (defun UC_DominanceDebFactor:decimal (deb:decimal))
    (defun UC_EliteMultiplier:decimal (elite-auryn:decimal))
    (defun UCv_DominanceBaseThreshold:decimal (fvt-value:decimal))
    (defun UCv_SleepingMultiplier:decimal (years:integer))
    (defun UC_MaxSleepYears:integer (elite-major:integer elite-minor:integer))
    (defun UCv_FrozenMultiplier:decimal (elite-major:integer elite-minor:integer))
    (defun UC_DominanceScalar:decimal (fvt-value:decimal threshold-floor:decimal))
    (defun UC_DominanceCap:decimal (fvt-value:decimal threshold-floor:decimal))
    (defun UC_EpochRowCap:decimal (row:object))
    (defun UC_BelowFromEpochs:decimal
        (drps-list:[decimal] g-list:[decimal] cap-list:[decimal] figure:decimal
         deb-score:decimal dom-factor:decimal precision:integer))
    ;;{5.2}  Read [UR]
    (defun UR_Epoch:object{DOM|Epoch} (fvt-id:string dptf-id:string score-entity-id:string epoch:integer))
    (defun UR_EpochRpsAfter:decimal (fvt-id:string dptf-id:string score-entity-id:string epoch:integer))
    (defun URC_EpochWindow:[object{DOM|Epoch}] (fvt-id:string dptf-id:string score-entity-id:string from-epoch:integer to-epoch:integer))
    (defun UR_Mint:object{DOM|Mint} (dptf-id:string))
    (defun UR_MintBasePaid:decimal (dptf-id:string))
    (defun UR_MintBonusMinted:decimal (dptf-id:string))
    (defun UR_MintBelowMinted:decimal (dptf-id:string))
    (defun UR_MintAboveMinted:decimal (dptf-id:string))
    (defun URC_EliteBearer:string (user-id:string))
    (defun URC_UserDominanceFactor:decimal (user-id:string))
    (defun URC_UserEliteMultiplier:decimal (user-id:string))
    (defun URC_TripletUserBaseSum:decimal (user-id:string triplet-id:string))
    (defun URC_ScoreBoostedTotal:decimal (score-id:string))
    (defun URC_UserScoreBoostedTotal:decimal (user-id:string pool-id:string score-id:string))
    (defun URC_TripletUserBoostedSum:decimal (user-id:string triplet-id:string))
    (defun URC_SumMemberBaseScores:decimal (score-entity-ids:[string] score-entity-types:[integer]))
    (defun URC_SumMemberBoostedScores:decimal (score-entity-ids:[string] score-entity-types:[integer]))
    (defun URC_ScoreEntityUserBaseWeight:decimal (user-id:string pool-id:string score-entity-type:integer score-entity-id:string))
    (defun URC_ScoreEntityUserBoostedWeight:decimal (user-id:string pool-id:string score-entity-type:integer score-entity-id:string))
    ;;{5.3}  Read-Compute [URC/URCv]
    (defun URC_MintExpansion:decimal (dptf-id:string))
    (defun URC_BelowShare:decimal
        (fvt-id:string dptf-id:string score-entity-id:string from-epoch:integer to-epoch:integer
         figure:decimal deb-score:decimal dom-factor:decimal precision:integer))
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    (defun XE_WriteEpoch:string
        (fvt-id:string dptf-id:string score-entity-id:string epoch:integer drps:decimal
         rps-after:decimal fvt-value:decimal))
    (defun XE_BumpMint:string
        (dptf-id:string base-paid:decimal bonus-minted:decimal
         below-minted:decimal above-minted:decimal))
    ;;{5.7}  User [A/C]
)

;;==============================================================================
;;FOUR READERS WERE CORRECTED FROM THE HEAVY BAND, 2026-12-21, AND THE EVIDENCE IS A GREP.
;;`URC_EpochWindow`, `URC_BelowShare`, `URC_SumMemberBaseScores` and
;;`URC_SumMemberBoostedScores` carried `URH_`/`URHC_` -- the SCAN band. None of them
;;contains a `select`, a `keys` or a `fold-db`:
;;
;;  URC_EpochWindow            (map (lambda (e) (UR_Epoch ...)) (enumerate from+1 to))
;;  URC_SumMemberBaseScores    fold/zip over the CALLER-SUPPLIED score-entity-ids
;;  URC_SumMemberBoostedScores same shape
;;  URC_BelowShare             calls URC_EpochWindow and folds the result
;;
;;They are read+derive over a bounded, caller-supplied set -- `URC_` by definition.
;;
;;WHY THE PREFIX WAS WRONG, AND IT IS A GAP IN THE BAND RATHER THAN CARELESSNESS.
;;`StoicSyntax-Prefixes.md` defines `URH_` as *"Scan read (select / keys) --
;;expensive/unbounded"*, which is TWO PROPERTIES joined by a slash. A `select` is
;;bounded in count and costs ~40,000 gas FLAT; `URC_EpochWindow` is UNBOUNDED IN COUNT
;;and costs ~7 gas per epoch. A hundred epochs is ~700 gas against a scan's forty
;;thousand. Treating them as one cost class put four non-scanning functions in the heavy
;;band and inflated the declared heaviness of every entrypoint that reaches them --
;;which is why the AQP stake path read as 8 heavy readers when only ONE was a real scan.
;;
;;`URC_EpochWindow`'S UNBOUNDEDNESS IS REAL AND IS NOT ADDRESSED HERE. An epoch span is
;;not bounded by anything in this module. It is CHEAP-per-unit, not bounded, and the
;;prefix system currently has no marker for that. Proposed to the owner: split the band
;;-- `URH_` for scans, a separate marker for unbounded point-read loops. Until then this
;;note is the record, deliberately placed where the function lives.
;;==============================================================================
(module AQP-DOM GOV
    @doc "THE DOMINANCE POINT -- an AQP earning algorithm tied to the Elite Account, plus the \
        \ per-account capacity terms that scale it. Works on ANY DOMINANCE_SPLIT lane and knows \
        \ nothing about VESTA; the file header carries the owner ruling that says so. \
        \ Owns TWO tables -- the lane-epoch history and the lane-token mint ledger -- and reads \
        \ DALOS, DPTF and AQP-SCORE. \
        \ IT ALSO HOSTS THREE LADDERS THAT ARE NOT PART OF THIS ALGORITHM: \
        \ UCv_SleepingMultiplier, UC_MaxSleepYears and UCv_FrozenMultiplier are the VESTA \
        \ FORGE's uplift schedules, one caller each, hosted here for DEPLOY ORDER alone -- see \
        \ the banner above them."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    (implements OuronetPolicyV2)
    (implements AcquisitionDominanceV4)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    (defconst GOV|MD_DOM (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G4}  capabilities
    (defcap GOV () (compose-capability (GOV|DOM_ADMIN)))
    (defcap GOV|DOM_ADMIN () (enforce-guard GOV|MD_DOM))
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    (defconst P|I                                       (P|Info))
    ;;{P3}  tables
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    ;;{P4}  capabilities
    (defcap P|DOM|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DOM|CALLER))
        (compose-capability (SECURE))
    )
    ;;{P5}  functions
    (defun P|Info ()
        @doc "Returns policy metadata key from DALOS policy module."
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        @doc "Reads one policy guard by policy name."
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        @doc "Reads imported policy guards list. Defaults to this module's OWN SECURE guard, \
            \ for the reason recorded on 01_ANK.pact's copy: a bare read raises a raw table \
            \ error before any module has registered, and the gate must refuse cleanly instead."
        (with-default-read P|MT P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := mp}
            mp
        )
    )
    (defun P|UEV_IMC ()
        @doc "Enforces that caller matches an imported policy guard. RPS is the only module that \
            \ needs to be registered here -- it is the sole writer of the epoch history."
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
            )
            (ref-U|G::UEV_Any (P|UR_IMP))
        )
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        @doc "Writes or updates one local policy guard entry."
        (with-capability (GOV|DOM_ADMIN)
            (write P|T policy-name {"policy" : policy-guard})
        )
    )
    (defun P|A_RemoveIMP (policy-guard:guard)
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|DOM_ADMIN)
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
                        {"m-policies" : (ref-U|LST::UC_RemoveItem mp policy-guard)})
                )
            )
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces the module's own SECURE seed survives: without it the \
            \ module can no longer reach its own P|UEV_IMC-gated functions."
        (with-capability (GOV|DOM_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (contains dg policy-guards) "The module's own SECURE seed must be present")
                (write P|MT P|I {"m-policies" : (distinct policy-guards)})
            )
        )
    )
    (defun P|A_Define ()
        @doc "NOTHING TO REGISTER, and that is structural rather than an omission. This module \
            \ calls no other Ouronet module: it reads its own table and computes. Registration \
            \ runs the OTHER way -- RPS is the sole caller of XE_WriteEpoch, so RPS's own \
            \ P|A_Define adds RPS's SECURE guard to THIS module's IMP, which it can do because \
            \ AQP-DOM deploys first and is therefore nameable from RPS. \
            \ Registering anything here would also be a permanent tax: P|UEV_IMC maps over the \
            \ WHOLE guard list with no short-circuit, so every entry costs gas on every call."
        true
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended a \
            \ second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DOM_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" :
                            (if (contains policy-guard mp) mp (+ mp [policy-guard]))})
                )
            )
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;
    ;;THE "NO DOMINANCE POINT" SENTINEL, and it is NOT zero. A g of 0.0 would make
    ;;min(base, 0) = 0, so the raw portion would be 0 and EVERYTHING would collect as
    ;;Condensed -- the exact inverse of what "no dominance point" means. -1.0 matches
    ;;the sentinel 19_SWPU.pact already uses for "no usable path", and UC_BelowFromEpochs
    ;;branches on it explicitly.
    (defconst CT_DOM_NO_POINT:decimal                   -1.0)
    ;;
    ;;THE MATHEMATICAL FLOOR, which is not a policy floor. The published formula divides
    ;;by log_SL(V), which is 0 at V = 1.0 and negative below it. This constant is the
    ;;smallest V the formula may be evaluated at; a POLICY floor (the owner's 10,000
    ;;WSTOA rule for farms) is applied by the caller and is a different, larger number.
    ;;Between the two the formula is well defined and SELF-HANDLING: it returns a
    ;;threshold above 100% for V below ~7.0, so every user is under it and collects all
    ;;Raw without any rule needing to say so.
    (defconst CT_DOM_MIN_VALUE:decimal                  1.000001)
    ;;THE SCORE-ENTITY SLOT FOR A LANE-GLOBAL INDEX. A vault or treasury accrues every member
    ;;against ONE index (URC_FvtTier1IndexRps's class-1/2 branch), so its epoch rows are written
    ;;once per inject under this sentinel rather than once per member. A farm, whose index IS per
    ;;member, passes the real score-entity-id. Same literal the rest of the tree uses for "no
    ;;entity here", so the key can never collide with a real one.
    (defconst CT_DOM_LANE_SCOPE:string                  "|")
    ;;Mirrors RPS's and AQP-SCORE's own copies. The REPL suite pins that they agree -- a constant
    ;;duplicated three ways and checked nowhere is how a score-entity kind silently stops matching.
    (defconst CT_SCORE_ENTITY_TRIPLET:integer           3)
    ;;
    ;;THE REPLAY IS DELIBERATELY UNBOUNDED, and that is a MEASURED decision rather than an
    ;;omission. An earlier draft of this module carried a CT_DOM_MAX_REPLAY cap against a feared
    ;;liveness problem -- a long-idle staker whose next stake/unstake/collect could no longer be
    ;;gassed. Measured instead of assumed, UC_BelowFromEpochs costs ~1.5 gas per epoch (262 at
    ;;n=180, 530 at n=365, 1,448 at n=1000) plus one row read each, against an inject that
    ;;already costs 428,088. A staker idle for a DECADE of daily injects is a few hundred
    ;;thousand gas. The cap protected against nothing, so it was REMOVED rather than left in
    ;;place unused -- an unused bound is a claim nobody checks.
    ;;
    ;;WHAT WOULD CHANGE THIS IS INJECT FREQUENCY, NOT IDLENESS. The first lane's emission is
    ;;design (~365 epochs/year), but nothing stops a lane owner injecting hourly, which is 24x
    ;;the rows for the same wall-clock gap. If a lane is ever run at that rate the bound has to
    ;;come back, and `rps-after` is already stored for exactly that: a capped replay must leave
    ;;last-rps and last-epoch naming the SAME point in the lane's history, which is the one
    ;;thing a bound cannot be added without.
    ;;
    ;;Working precision for the threshold percentage and the scalar. Reward amounts are
    ;;floored to the reward token's own decimals by the caller, not here.
    (defconst CT_DOM_PREC:integer                       6)
    ;;
    ;;THE DEB CAP, AND WHY IT IS A CONSTANT RATHER THAN AN OPEN MULTIPLY. m_u is the account's
    ;;Demiourgos Elite Bonus, whose ladder is U|CT::CT_DEB -- fifty entries from 1.0 to 4.71.
    ;;This is the top of that ladder, and it is pinned against it by
    ;;[6.2.19]_AQP-DOMINANCE.repl <<DOM-DEB-CAP>>: extending CT_DEB without raising this would
    ;;SILENTLY truncate the new brackets, and an unpinned cap is how that goes unnoticed.
    ;;The FLOOR is 1.0 and is load-bearing for a different reason -- see UC_DominanceDebFactor.
    (defconst CT_DOM_DEB_MAX:decimal                    4.71)
    ;;
    ;;THE ELITE CAPACITY LADDER, as a closed form instead of a table. The owner's design is a
    ;;step ladder whose step WIDTHS double -- 10k, +20k, +40k, +80k ... -- each completed step
    ;;adding +0.5x. Doubling widths with a constant increment IS a logarithm, so the ladder is
    ;;   M(EA) = 1 + 0.5 x log2(1 + EA/10000)
    ;;which is EXACT at every band edge the owner specified (10k->1.5, 30k->2.0, 70k->2.5,
    ;;150k->3.0, 310k->3.5, 630k->4.0, 1270k->4.5) and never deviates more than +0.043x inside
    ;;a band. There is therefore NO `how many steps do we define` question to get wrong, and
    ;;no CT_ table to keep in step with a ladder nobody can see.
    ;;
    ;;AND IT IS WHAT BOUNDS A DOMINANCE LANE'S EMISSION. minted = E x SUM(share_i x M_i)
    ;;<= E x max(M), and
    ;;max(M) is pinned by the most elite AURYN that can EVER exist: OURO supply 2,567,525 plus
    ;;623,959 of user negative spend over an elite-auryndex of 3.036 is 1,051,213 elite AURYN,
    ;;giving M = 4.364785. So a dominance lane can never mint more than 4.364785x its nominal
    ;;allocation -- on the VESTA lane that IS the VESTA emission ceiling,
    ;;permanently, and there is no mechanism that raises that -- unlike Stoicism, where new
    ;;servers raise the RATE at which supply grows. The owner's original escalating ladder had
    ;;no such bound (measured at ~47x, and climbing with elite AURYN supply); the bound is the
    ;;reason the logarithmic form was chosen over it.
    (defconst CT_DOM_EA_UNIT:decimal                    10000.0)
    (defconst CT_DOM_EA_STEP:decimal                    0.5)
    ;;
    ;;THE DOMINANCE POINT CEILING -- 800 permille, owner ruling 2026-12-03. The point is
    ;;g x m_u, and BOTH factors grow: the ladder raises g with the pool's size while DEB and
    ;;the elite multiplier raise m_u with the account. Nothing in that product was bounded, so
    ;;a large DEB on a small pool produced points ABOVE the pool itself -- the Stoicism vault
    ;;was measured at 1,134.85 permille, which says `every holder is below their dominance
    ;;point` and collapses the lane to a single token. The ceiling restores the invariant the
    ;;split exists for: ABOVE is reachable, by someone, at every pool size.
    ;;
    ;;IT IS A SHARE OF V, NOT OF THE USER'S FIGURE, and that is the whole reason it bites. A
    ;;user's figure can never exceed V, so min(figure, point) already clamps at V; capping the
    ;;point at V would therefore change nothing. 0.8 x V is BELOW the figure of anyone holding
    ;;more than 80% of the pool, and those are exactly the holders the split is meant to push
    ;;into ABOVE.
    (defconst CT_DOM_MAX_SHARE:decimal                  0.8)
    ;;
    ;;The "nothing here" sentinel, derived from the one authority rather than written as a
    ;;literal. Needed because UR_EliteAurynID answers BAR on a chain where elite AURYN has not
    ;;been issued, and multiplying a capacity by a balance read off BAR would fault.
    (defconst BAR                                       (CT_Bar))

    ;;{3.3}  tables
    (deftable DOM|T|Epoch:{AcquisitionDominanceV4.DOM|Epoch})
    (deftable DOM|T|Mint:{AcquisitionDominanceV4.DOM|Mint})

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    (defcap SECURE ()
        true
    )
    (defcap DOM|XE>WRITE-EPOCH (fvt-id:string dptf-id:string epoch:integer)
        @doc "Forward (RPS inject): authorize the write of one lane-epoch history row. No fund \
            \ movement and no user state -- the row is lane-level by construction. \
            \ NOT EVENTED, by the owner ruling on the X_ band: this cannot be acquired except \
            \ through RPS's own entrypoint capability, whose event already carries the inject. \
            \ An event here would make one operation look like two to every indexer."
        (compose-capability (SECURE))
    )
    (defcap DOM|XE>BUMP-MINT (dptf-id:string base-paid:decimal bonus-minted:decimal)
        @doc "Forward (RPS collect): authorize the accumulation of one dominance collect into \
            \ the lane token's mint ledger. Announces the nominal amount and the elite bonus \
            \ because those two are the whole content of the write. \
            \ NOT EVENTED, same reason as DOM|XE>WRITE-EPOCH: it cannot be acquired outside \
            \ RPS's own entrypoint, whose event already carries the collect, and a second \
            \ event would make one operation look like two to every indexer."
        (compose-capability (SECURE))
    )

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.0}  Construct [CT]
    (defun CT_Bar ()
        @doc "U|CT::CT_BAR, reached through the utility rather than copied as a literal."
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    ;;{5.1}  Compute [UC/UCv]
    (defun UCk_Epoch:string (fvt-id:string dptf-id:string score-entity-id:string epoch:integer)
        @doc "Composite key for DOM|T|Epoch: fvt-id | dptf-id | score-entity-id | epoch. A VAULT \
            \ lane passes CT_DOM_LANE_SCOPE for the score entity -- its index is lane-global."
        (format "{}|{}|{}|{}" [fvt-id dptf-id score-entity-id epoch])
    )

    ;;<=====================================================================>
    ;;  THREE LADDERS THAT ARE **NOT** PART OF THE DOMINANCE ALGORITHM
    ;;<=====================================================================>
    ;;UCv_SleepingMultiplier, UC_MaxSleepYears and UCv_FrozenMultiplier are the VESTA FORGE's
    ;;uplift schedules. They decide what RAW VESTA forges INTO; the Dominance Point decides
    ;;how much of an accrual arrives as Raw in the first place. Those are two different designs
    ;;and the owner said so on 2026-12-02: the Dominance Point is "its own AQP algorithm for
    ;;earning that ties into the Elite Account", while the forge is "the actual mechanic unique
    ;;to the Vesta Tokens".
    ;;
    ;;MEASURED, NOT ASSUMED: each of the three has EXACTLY ONE CALLER, and it is the same one --
    ;;2_CITIZEN/Stage_Z/03_DSP+.pact. Nothing in this module calls any of them. Delete the
    ;;dominance half of this file and the three would still work; delete these three and every
    ;;dominance lane is untouched.
    ;;
    ;;THEY ARE HERE FOR DEPLOY ORDER AND NOTHING ELSE. The forge is citizen code in Stage_Z,
    ;;which loads LAST; a sovereign module cannot call into it, and the ladders are sovereign
    ;;economics (UCv_FrozenMultiplier is keyed on the Elite tier). AQP-DOM deploys before RPS
    ;;and is the earliest sovereign module in the dominance chain, so it is where they fit.
    ;;
    ;;WHAT MOVING THEM WOULD COST, recorded now because the window is open and will close.
    ;;All three are declared on AcquisitionDominanceV3, which is NOT YET ON CHAIN -- so this
    ;;round is the cheapest moment to relocate them, and after it ships the move needs a V3.
    ;;The destination is not obvious: 03_DSP+ is their only consumer and would co-locate them
    ;;with the forge, but it is a CITIZEN module, and putting the VESTA uplift schedule there
    ;;moves sovereign economics out of sovereign space. A sovereign home of their own is a new
    ;;module in a deploy chain that has no room for one. Left here, named, with the reasoning
    ;;visible -- which is the difference between a stated compromise and a silent conflation.
    ;;Pinned by [6.2.19]_AQP-DOMINANCE.repl TX-DOM-05, which tests them as what they are.
    ;;
    ;;THE SLEEPING LADDER IS A TABLE, NOT A FORMULA EVALUATED AT RUNTIME, and that is deliberate.
    ;;The published curve is VM(n) = 1.2^(n - n^2/100) in PERCENT, so the multiplier is 1 + VM/100.
    ;;Computing that on chain means `^` on decimals, and MEASURED against the published figures
    ;;Pact drifts in the last digits -- VM(10) is exactly 1.2^9 = 5.159780352 and evaluates to
    ;;...351999999985. These are economic multipliers: an uplift that disagrees with the
    ;;publication in the 12th decimal is a support problem for ever, and a transcendental in
    ;;consensus is a determinism question nobody should have to reopen. 25 literals settle both.
    ;;
    ;;1..20 ARE THE PUBLISHED VALUES, recomputed at 60-digit precision and agreeing with the
    ;;gitbook to ~1e-19 -- WITH ONE EXCEPTION. Published VM(6) reads 2.796290116776372277; the law
    ;;gives 2.796290116676372277, a transposed digit at the 11th decimal. Nineteen of twenty match
    ;;to machine precision, so the TABLE is wrong and the law is right; the law's value is used.
    ;;Flagged to the owner 2026-12-01 for correction in the gitbook.
    ;;21..25 are derived from the same law (owner asked for the extrapolation). f(n) peaks at
    ;;n=50, so 1..25 is strictly increasing -- no turnover inside the range.
    (defconst CT_SLEEP_LADDER:[decimal]
      [
        1.011978141345759135 1.014295364792125460 1.016998767191242713 1.020139838554226335 1.023774474086979700
        1.027962901166763723 1.032769507307145986 1.038262555355394414 1.044513772832331983 1.051597803520000000
        1.059591511176747839 1.068573127647901101 1.078621240660116510 1.089813620234168835 1.102225886894275830
        1.115930029634318566 1.130992786834976924 1.147473908893094111 1.165424327078090392 1.184884258895036416
        1.205881285811331695 1.228428444376559071 1.252522376304065382 1.278141586755764345 1.305244862652117320
      ]
      "Sleeping multiplier by whole years 1..25, index n-1.")

    (defun UCv_SleepingMultiplier:decimal (years:integer)
        @doc "Sleeping multiplier for <years> whole years, read from CT_SLEEP_LADDER. \
            \ ANSWERS 'WHAT IS THE UPLIFT', NOT 'MAY YOU HAVE IT' -- the caller must also check \
            \ <years> against UC_MaxSleepYears for the account's Elite tier."
        (enforce (and (>= years 1) (<= years 25))
            "Sleeping term must be a whole number of years in 1..25")
        (at (- years 1) CT_SLEEP_LADDER)
    )

    (defun UC_MaxSleepYears:integer (elite-major:integer elite-minor:integer)
        @doc "The most years an account may CHOOSE to sleep for, by Elite tier (owner table, \
            \ 2026-12-01): 5*(major-2) + max(0, minor-3), floored at 0 and capped at 25. \
            \ RETURNS 0 WHERE THE TABLE SAYS N/A -- all of tier 1, and tier 2 up to ST3 -- so \
            \ 'not permitted' needs no separate rule; it is a zero maximum and the range check \
            \ in UCv_SleepingMultiplier refuses it anyway."
        (let
            (
                (v:integer (+ (* 5 (- elite-major 2)) (if (> elite-minor 3) (- elite-minor 3) 0)))
            )
            (if (< v 0) 0 (if (> v 25) 25 v))
        )
    )

    (defun UCv_FrozenMultiplier:decimal (elite-major:integer elite-minor:integer)
        @doc "Frozen multiplier, decided BY TIER with no duration choice (owner, 2026-12-01): \
            \ 40 + 2.5*(minor-1) + 17.5*(major-3) PERCENT extra -- 1.40x at T3/ST1 rising to \
            \ 2.25x at T7/ST7. \
            \ TIER 3 IS A FLOOR AND AN ENFORCE, NOT A ZERO: below it there is no frozen option \
            \ at all, and 'cannot freeze' is a different answer from 'freeze at no uplift'."
        (enforce (>= elite-major 3) "Frozen VESTA requires Elite tier 3 or above")
        (+ 1.0
            (/ (+ 40.0 (+ (* 2.5 (dec (- elite-minor 1))) (* 17.5 (dec (- elite-major 3))))) 100.0))
    )

    (defun UC_DominanceDebFactor:decimal (deb:decimal)
        @doc "The Dominance Point factor m_u: the account's Demiourgos Elite Bonus, clamped \
            \ into [1.0, CT_DOM_DEB_MAX]. A user's own threshold is g x m_u, so DEB 2.5 turns \
            \ a lane Dominance Point of 10.46% of the pool into 26.15% of it. \
            \ THE SIGN IS THE WHOLE POINT, AND IT WAS INVERTED UNTIL 2026-12-02. m_u used to \
            \ be (10 - tier)/10: a HIGHER Elite tier gave a LOWER threshold, so an \
            \ elite-AURYN holder reached dominance sooner and could mint LESS Sleeping and \
            \ Frozen VESTA than a stranger at the same stake. That is the inverse of what the \
            \ elite account is for -- owner ruling, 2026-12-02: `holding elite auryn buys \
            \ more vesta mining capacity` -- and it also paid for account-splitting TWICE \
            \ over, since N accounts each got a smaller share AND a bigger point. \
            \ THE FLOOR IS 1.0 BECAUSE DALOS SAYS SO, and the reasoning here was WRONG the \
            \ first time it was written -- it claimed `an account never Elite-fixed reads 0.0`, \
            \ and that a factor of 0.0 would send every untouched account's whole accrual to \
            \ Condensed. MEASURED: it does not. DALOS::UR_Elite defaults an absent row to \
            \ DALOS|PLEB, whose `deb` is 1.0 (01_DALOS.pact:795), so an untouched account \
            \ already reads exactly the floor and the clamp never fires for it. \
            \ WHAT IS TRUE IS STRONGER AND MORE USEFUL. `deb < 1.0` is how DALOS ITSELF \
            \ encodes `this account does not exist`: the only 0.0 in the system is the \
            \ DALOS|VOID sentinel, and UEV_EnforceAccountExists IS the test `deb >= 1.0`. So \
            \ the real DALOS invariant is that every existing account has deb >= 1.0, this \
            \ clamp is DEFENCE IN DEPTH rather than a live rescue, and its VALUE is forced -- \
            \ 1.0 is DALOS's own figure for `exists and unremarkable`, which is exactly the \
            \ owner's base case: `someone holding no Deb and no elite auryn works with the \
            \ normal dominance point`. \
            \ KEEP IT ANYWAY, and the floor is the reason to: a factor below 1.0 would make \
            \ min(base, g x m) shrink rather than grow, which is the inverted sign this whole \
            \ function exists to remove. The clamp is what makes that unrepresentable instead \
            \ of merely unintended. Pinned by [6.2.19] <<DOM-5>>/<<DOM-6>>."
        (if (< deb 1.0)
            1.0
            (if (> deb CT_DOM_DEB_MAX) CT_DOM_DEB_MAX (floor deb CT_DOM_PREC))
        )
    )

    (defun UC_EliteMultiplier:decimal (elite-auryn:decimal)
        @doc "The MINING-CAPACITY MULTIPLIER M for an account holding <elite-auryn> \
            \ NATIVE elite AURYN: M = 1 + 0.5 x log2(1 + floor(EA)/10000). Read it as EVERY \
            \ DOUBLING OF (EA + 10,000) ADDS HALF A MULTIPLIER. \
            \ WHAT IT MULTIPLIES IS THE WHOLE COLLECTION, not the Raw leg. The Dominance \
            \ Point decides only HOW a collection splits into Raw and Condensed; M decides \
            \ HOW MUCH there is to split. Applying it to Raw alone inverts every Sybil \
            \ conclusion in the design -- see SPEC-vesta-elite-capacity.md Sec8.1, which \
            \ records that mistake and the four proposals it produced. \
            \ M(0) = 1.0 EXACTLY, and that is a requirement rather than a convenience: \
            \ `anyone must be able to collect raw with what they stake` (owner). It is also \
            \ why per-account splitting cannot be fully closed here -- M(0) = 1 is a \
            \ per-account grant, and N accounts collect N of them. That is a theorem, not an \
            \ unfinished search; the deterrent is deliberately spread across DEB, dispo, the \
            \ forging multipliers and the 10% elite-AURYN transfer fee. Sec3.3 of the spec. \
            \ FRACTIONAL ELITE AURYN DOES NOT COUNT (owner), hence the inner floor. The outer \
            \ floor is to CT_DOM_PREC for the same reason every other figure here is: a \
            \ multiplier that carries more digits than the threshold it scales makes two \
            \ callers disagree in the last place. \
            \ Pinned band-edge by band-edge, plus the 4.364785 ceiling, by \
            \ [6.2.19]_AQP-DOMINANCE.repl <<DOM-EM-*>>."
        (if (<= elite-auryn 0.0)
            1.0
            (floor
                (+ 1.0
                    (* CT_DOM_EA_STEP
                        (log 2.0 (+ 1.0 (/ (floor elite-auryn 0) CT_DOM_EA_UNIT)))))
                CT_DOM_PREC)
        )
    )

    (defun UCv_DominanceBaseThreshold:decimal (fvt-value:decimal)
        @doc "The published Dominance Point Base.Threshold, in PERCENT, for an FVT worth \
            \ <fvt-value>. Reproduces the specification exactly -- verified against both \
            \ published figures: 100,000 gives 15.206151 (published 15.21) at tier 0 and \
            \ 4.5618453 (published 4.56) at tier 7. \
            \ The enforce is intrinsic to the computation rather than a business rule -- log \
            \ is undefined at or below 1.0 -- which is what makes this UCv_ and not UC_. \
            \ Callers reach it through UC_DominanceScalar, which applies the policy floor \
            \ and never calls this below CT_DOM_MIN_VALUE."
        (enforce (>= fvt-value CT_DOM_MIN_VALUE)
            "AQP-DOM: Dominance threshold undefined at or below unit FVT value")
        (let*
            (
                ;; 1. Scaling.Factor -- <fvt-value> in thousands, over a thousand
                (sf:decimal (+ 1.0 (/ (/ fvt-value 1000.0) 1000.0)))
                ;; 2. the logarithm base and the numerator, both falling as the FVT grows
                (sl:decimal (+ 2.0 (/ 5.0 sf)))
                (sn:decimal (+ 25.0 (/ 75.0 sf)))
            )
            (floor (/ sn (log sl fvt-value)) CT_DOM_PREC)
        )
    )

    (defun UC_DominanceScalar:decimal (fvt-value:decimal threshold-floor:decimal)
        @doc "The lane-level, TIER-FREE half of the Dominance Point: g = Base.Threshold% / 100 \
            \ x <fvt-value>, in the same units as <fvt-value>. A user's own threshold is \
            \ g x m_u, so the tier term factors cleanly out of every sum -- which is what lets \
            \ one stored number per inject serve every account at every Elite tier. \
            \ Returns CT_DOM_NO_POINT (-1.0, NOT 0.0 -- see {3.1}) when the FVT is below \
            \ <threshold-floor> or below the mathematical floor, meaning no dominance point \
            \ exists and the whole accrual collects as Raw."
        (if (or (< fvt-value threshold-floor) (< fvt-value CT_DOM_MIN_VALUE))
            CT_DOM_NO_POINT
            (floor
                (* (/ (UCv_DominanceBaseThreshold fvt-value) 100.0) fvt-value)
                CT_DOM_PREC)
        )
    )

    (defun UC_DominanceCap:decimal (fvt-value:decimal threshold-floor:decimal)
        @doc "The CEILING on a user's dominance point for this inject: CT_DOM_MAX_SHARE x \
            \ <fvt-value>, in the same units as <fvt-value> and as UC_DominanceScalar's g. \
            \ 800 permille of the pool, owner ruling 2026-12-03. \
            \ Returns CT_DOM_NO_POINT on exactly the inputs UC_DominanceScalar does, and that \
            \ agreement is deliberate rather than incidental: the two are stored as a PAIR on \
            \ one epoch row, and a cap that existed where a point did not would read as `the \
            \ point is capped at 0.8V` on a slice whose whole accrual is Raw. The guard is \
            \ duplicated instead of shared so each function is total on its own arguments -- \
            \ UC_, so no reads, no enforce, nothing to couple them through."
        (if (or (< fvt-value threshold-floor) (< fvt-value CT_DOM_MIN_VALUE))
            CT_DOM_NO_POINT
            (floor (* CT_DOM_MAX_SHARE fvt-value) CT_DOM_PREC)
        )
    )

    (defun UC_EpochRowCap:decimal (row:object)
        @doc "The <cap> column of one epoch row, or CT_DOM_NO_POINT when the row does not carry \
            \ one -- which in the cap column means `no ceiling was recorded` and NOT `no point \
            \ existed`. See UC_BelowFromEpochs, which asks a different question with the same \
            \ sentinel value. \
            \ IT EXISTS SO THE `contains` TEST HAS ONE HOME. `cap` is NEWER THAN THE TABLE -- \
            \ DOM|T|Epoch went live with PureV52, the column arrives in V56 -- so an `at` on it \
            \ ABORTS on any row written in between, and neither `with-default-read` nor `try` \
            \ covers that (all three measured; see _newcolumnsafety.py). UR_Epoch already \
            \ normalises every row it returns, so the map in URC_BelowShare is reading a \
            \ RECONSTRUCTED object and is safe on its own. This function is still the right \
            \ place for the guard: a static checker cannot see that normalisation, and neither \
            \ can the next person to read the table directly."
        (if (contains "cap" row) (at "cap" row) CT_DOM_NO_POINT)
    )

    (defun UC_BelowFromEpochs:decimal
        (drps-list:[decimal] g-list:[decimal] cap-list:[decimal] figure:decimal
         deb-score:decimal dom-factor:decimal precision:integer)
        @doc "The RAW portion of a user's accrual across the lane epochs they have not yet \
            \ settled. <drps-list>, <g-list> and <cap-list> are three columns of those epoch \
            \ rows, in order and of equal length, read by the caller. \
            \ raw = SUM over epochs of  drps_e x deb x min(1, point_e / figure) ,  where \
            \ point_e = min(g_e x m, cap_e)  and  m = <dom-factor>. \
            \ TWO DIFFERENT WEIGHTS, deliberately: payment is measured on DEB score (what the \
            \ RPS index already pays on) while dominance is measured on <figure>, which is NOT \
            \ the DEB score and need not even be in the same units -- see below. \
            \ WRITTEN AS A SHARE, AND THAT IS THE POINT OF THE 2026-12-03 REWRITE. It used to \
            \ read  drps x (deb/base) x min(base, point) , which is algebraically the same \
            \ thing ONLY while the dominance figure and the payment basis are the same \
            \ quantity. They are not: a VAULT measures dominance on the pre-DEB boosted score \
            \ and a FARM on wrapped-STOA worth of staked LP, while both pay on DEB score. In \
            \ the share form the units cancel INSIDE the min, so the only thing this function \
            \ requires is that <figure>, <g-list> and <cap-list> agree with each other -- the \
            \ caller's job, and the whole of DEFECT-LEDGER 8.60. \
            \ THE CAP IS WHY min() TAKES THREE ARGUMENTS AND NOT TWO. A dominance point above \
            \ the pool itself makes every holder `below` and collapses the split to one token; \
            \ cap_e is CT_DOM_MAX_SHARE x V_e, so ABOVE stays reachable at every pool size. \
            \ A g of CT_DOM_NO_POINT means no dominance point existed for that epoch, so the \
            \ whole of that slice is Raw -- and cap_e carries the same sentinel, so the branch \
            \ is taken on g alone and never half-taken. \
            \ figure <= 0.0 answers 0.0 for that epoch, and the branch is UNREACHABLE rather \
            \ than merely defensive: deb-score is figure x DEB on a vault and figure x per-LP \
            \ STOA on a farm, so a zero figure forces a zero accrual and the term would be 0 \
            \ whichever share were chosen. It is written as 0.0 and not 1.0 because `all Raw \
            \ for an account holding nothing` is the shape a sybil split would want. \
            \ The result can never exceed the accrual it came from: the share is at most 1.0, \
            \ so each term is at most drps_e x deb. The caller still clamps, because flooring \
            \ the two figures independently is exactly how a one-unit overshoot would be born."
        (let
            (
                ;; 1. per epoch: the user's dominance POINT, capped at CT_DOM_MAX_SHARE x V.
                ;;    Carries CT_DOM_NO_POINT straight through, so the `no point existed`
                ;;    branch survives into step 2 as a single negative number and the two
                ;;    columns are never half-consulted. Pact's zip is binary; collapsing the
                ;;    g/cap pair here is what keeps the whole computation to two of them.
                (point-list:[decimal]
                    (zip
                        (lambda (g:decimal cap:decimal)
                            (if (< g 0.0)
                                CT_DOM_NO_POINT
                                (let ((u:decimal (* g dom-factor)))
                                    ;;A NEGATIVE CAP MEANS `NO CEILING WAS RECORDED`, not `no
                                    ;;point` -- the g test above already owns that question. It
                                    ;;is how a row written before V56 added the column reads
                                    ;;(UR_Epoch), and it must leave such a row behaving exactly
                                    ;;as it did when it was written: uncapped. Without the
                                    ;;>= 0.0 guard, min(u, -1.0) would be -1.0 and the epoch
                                    ;;would silently become a no-point one, paying ALL Raw.
                                    (if (and (>= cap 0.0) (> u cap)) cap u))))
                        g-list cap-list))
            )
            (floor
                (* deb-score
                    (fold (+) 0.0
                        (zip
                            ;; 2. the share of this user's position sitting BELOW that point
                            (lambda (d:decimal point:decimal)
                                (* d
                                    (if (< point 0.0)
                                        1.0
                                        (if (<= figure 0.0)
                                            0.0
                                            (if (>= point figure) 1.0 (/ point figure))))))
                            drps-list point-list)))
                precision)
        )
    )
    (defun UDC_DOM|Epoch:object{AcquisitionDominanceV4.DOM|Epoch}
        (
            drps:decimal
            rps-after:decimal
            g:decimal
            cap:decimal
            fvt-id:string
            dptf-id:string
            score-entity-id:string
            epoch:integer
        )
        @doc "Core constructor for object{AcquisitionDominanceV4.DOM|Epoch}."
        {"drps"             : drps
        ,"rps-after"        : rps-after
        ,"g"                : g
        ,"cap"              : cap
        ,"fvt-id"           : fvt-id
        ,"dptf-id"          : dptf-id
        ,"score-entity-id"  : score-entity-id
        ,"epoch"            : epoch}
    )
    (defun UDC_DOM|Mint:object{AcquisitionDominanceV4.DOM|Mint}
        (
            base-paid:decimal
            bonus-minted:decimal
            below-minted:decimal
            above-minted:decimal
            dptf-id:string
        )
        @doc "Core constructor for object{AcquisitionDominanceV4.DOM|Mint}."
        {"base-paid"        : base-paid
        ,"bonus-minted"     : bonus-minted
        ,"below-minted"     : below-minted
        ,"above-minted"     : above-minted
        ,"dptf-id"          : dptf-id}
    )

    ;;{5.2}  Read [UR]
    (defun UR_Epoch:object{AcquisitionDominanceV4.DOM|Epoch}
        (fvt-id:string dptf-id:string score-entity-id:string epoch:integer)
        @doc "Reads one lane-epoch history row. An absent row reads as a ZERO-delta epoch with \
            \ NO dominance point, which is the only safe default in both directions: it adds \
            \ nothing to the accrual (drps 0.0) and, were it ever reached, would classify that \
            \ nothing as Raw rather than silently condensing it."
        ;;READ AS AN OBJECT AND `contains`-TEST, NOT with-default-read, BECAUSE `cap` IS NEWER
        ;;THAN THIS TABLE. DOM|T|Epoch went live with PureV52; `cap` arrives in V56. A row
        ;;written in between carries no such field, and _newcolumnsafety.py records the three
        ;;idioms that DO NOT save you there: with-default-read defaults an absent ROW and the
        ;;BINDING is what raises; `(try 0 (at "f" row))` does not catch it; nor does
        ;;`(try 0 (with-default-read ...))`. Only object + `contains` survives, and `try {}`
        ;;covers the absent row as well, so this one form is safe against both.
        ;;IT IS BELIEVED UNREACHABLE AND SHIPS ANYWAY. Every Primal lane read epoch 0 on
        ;;2026-12-03, so no row exists -- but the window between that probe and the deploy is
        ;;open, and one inject by the emission cronoton closes it. The failure it would cause
        ;;is not partial: an unguarded binding aborts EVERY collect on EVERY dominance lane,
        ;;permanently, until another round lands. Eight lines against that is not a judgement
        ;;call.
        (let
            (
                ;;BARE `object`, NOT object{DOM|Epoch}, AND THE SUITE PROVED WHY. Annotating the
                ;;binding with the schema makes the `try`'s own fallback illegal: an absent row
                ;;yields {}, and Pact answers `Runtime typecheck failure, argument is object ,
                ;;but expected type object{ouronet-ns.AcquisitionDominanceV3.DOM|Epoch}`. Caught
                ;;by AQP-DOMINANCE-FARM-E2E <<DFARM-9>>, the one assertion in the tree that reads
                ;;an epoch row which does not exist. A pre-V56 row is the same shape problem from
                ;;the other side: it is missing a field the schema names.
                (row:object
                    (try {} (read DOM|T|Epoch (UCk_Epoch fvt-id dptf-id score-entity-id epoch))))
            )
            ;;THE FOUR KEY FIELDS ARE NOT READ BACK, and not because of the row's age: UCk_Epoch
            ;;BUILDS THE KEY out of these four parameters, so a row found under that key cannot
            ;;carry anything else in them. Reading them back asks the table to confirm the
            ;;question it was just asked.
            (if (not (contains "drps" row))
                (UDC_DOM|Epoch 0.0 0.0 CT_DOM_NO_POINT CT_DOM_NO_POINT
                    fvt-id dptf-id score-entity-id epoch)
                (UDC_DOM|Epoch (at "drps" row) (at "rps-after" row) (at "g" row)
                    ;;A PRE-V56 ROW READS AS UNCAPPED, which is what the negative sentinel means
                    ;;in the cap column specifically -- see UC_BelowFromEpochs, where a negative
                    ;;<g> means `no point existed` but a negative <cap> means `no ceiling was
                    ;;recorded`. The two columns carry the same sentinel VALUE and ask different
                    ;;questions with it, which is stated at both ends because it is the kind of
                    ;;overload that reads as a bug.
                    (UC_EpochRowCap row)
                    fvt-id dptf-id score-entity-id epoch)
            )
        )
    )

    (defun UR_EpochRpsAfter:decimal (fvt-id:string dptf-id:string score-entity-id:string epoch:integer)
        @doc "Reads rps-after -- the running index once <epoch>'s inject had been applied. This \
            \ is what a capped replay sets the user's last-rps to, so that last-rps and \
            \ last-epoch always name the same point in the lane's history."
        (at "rps-after" (UR_Epoch fvt-id dptf-id score-entity-id epoch))
    )

    (defun UR_Mint:object{AcquisitionDominanceV4.DOM|Mint} (dptf-id:string)
        @doc "The lane token's whole mint-ledger row, zeroed when no dominance collect has ever \
            \ happened on it. \
            \ WITH-DEFAULT-READ IS WHY THIS LEDGER NEEDS NO BACKFILL AND NO ARMING STEP. The \
            \ row is created by the first collect that touches the token, so the five live \
            \ Primal lanes need nothing done to them -- which is the one thing a new field on \
            \ an EXISTING schema could not have offered (with-default-read defaults an absent \
            \ ROW, never an absent FIELD)."
        (with-default-read DOM|T|Mint dptf-id
            {"base-paid"    : 0.0
            ,"bonus-minted" : 0.0
            ,"below-minted" : 0.0
            ,"above-minted" : 0.0
            ,"dptf-id"      : dptf-id}
            {"base-paid"    := base-paid
            ,"bonus-minted" := bonus-minted
            ,"below-minted" := below-minted
            ,"above-minted" := above-minted}
            (UDC_DOM|Mint base-paid bonus-minted below-minted above-minted dptf-id)
        )
    )

    (defun UR_MintBasePaid:decimal (dptf-id:string)
        @doc "Nominal lane amount burned at collect, cumulative -- what the emission actually \
            \ funded, with no elite expansion in it."
        (at "base-paid" (UR_Mint dptf-id))
    )

    (defun UR_MintBonusMinted:decimal (dptf-id:string)
        @doc "Cumulative elite expansion: minted beyond what was burned, because collectors \
            \ held native elite AURYN. THE EXPANSION ITSELF, and the only place it is visible."
        (at "bonus-minted" (UR_Mint dptf-id))
    )

    (defun UR_MintBelowMinted:decimal (dptf-id:string)
        @doc "Cumulative BELOW-dominance (Raw) half minted out of this lane token."
        (at "below-minted" (UR_Mint dptf-id))
    )

    (defun UR_MintAboveMinted:decimal (dptf-id:string)
        @doc "Cumulative ABOVE-dominance (Condensed) half minted out of this lane token."
        (at "above-minted" (UR_Mint dptf-id))
    )

    (defun URC_EpochWindow:[object{AcquisitionDominanceV4.DOM|Epoch}]
        (fvt-id:string dptf-id:string score-entity-id:string from-epoch:integer to-epoch:integer)
        @doc "The lane-epoch rows in (<from-epoch>, <to-epoch>] -- the window a user who last \
            \ settled at <from-epoch> has missed. Empty when the user is current, which is the \
            \ case for EVERY lane that is not DOMINANCE_SPLIT (their epoch is always 0) and so \
            \ costs them nothing. \
            \ HEAVY (`URH_`): one row read per epoch in the window, and DELIBERATELY \
            \ UNBOUNDED -- see {3.1} for the measurement that removed the cap."
        (if (>= from-epoch to-epoch)
            []
            (map
                (lambda (e:integer) (UR_Epoch fvt-id dptf-id score-entity-id e))
                (enumerate (+ from-epoch 1) to-epoch))
        )
    )

    (defun URC_EliteBearer:string (user-id:string)
        @doc "The account whose Elite standing applies to <user-id>: itself, or its controlling \
            \ sovereign when it is SMART. A smart account carries no Elite row of its own, so \
            \ reading one off it would answer the never-fixed defaults -- DEB 0.0 and a zero \
            \ balance -- for every vault, pool and launchpad escrow in the system. \
            \ FACTORED OUT because BOTH dominance terms need it and they must agree about \
            \ WHOSE standing is being read. The same resolution URC_MaxStreamLanes does."
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (if (ref-DALOS::UR_AccountType user-id)
                (ref-DALOS::UR_AccountSovereign user-id)
                user-id)
        )
    )

    (defun URC_UserDominanceFactor:decimal (user-id:string)
        @doc "The user's Dominance Point factor m_u -- their DEB, clamped by \
            \ UC_DominanceDebFactor. RENAMED from URC_UserTierFactor on 2026-12-02 because \
            \ the quantity changed, not just its value: it no longer reads a tier at all. \
            \ Keeping the old name over a different number is how a caller goes on believing \
            \ it is passing the thing it used to pass."
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (UC_DominanceDebFactor
                (ref-DALOS::UR_Elite-DEB (URC_EliteBearer user-id)))
        )
    )

    (defun URC_UserEliteMultiplier:decimal (user-id:string)
        @doc "The user's mining-capacity multiplier M, from the NATIVE elite AURYN the \
            \ account holds. \
            \ NATIVE ONLY, AND IT IS A DIFFERENT NUMBER FROM THE ONE DEB COMES FROM. \
            \ ELITE::URC_EliteAurynzSupply sums SIX buckets -- native, frozen, reservation, \
            \ vesting, sleeping and hibernation -- and that is the figure that sets the tier \
            \ and therefore DEB. This reads the plain DPTF balance and nothing else, per the \
            \ owner: `no freezing or sleeping elite auryn counts for the elite auryn number`. \
            \ SO THE TWO TERMS OF ONE FORMULA READ TWO DIFFERENT ELITE-AURYN FIGURES, on \
            \ purpose: frozen elite AURYN buys STATUS (a wider Dominance Point, through DEB) \
            \ and NO CAPACITY (no multiplier). A TITAN whose whole holding is frozen sits on \
            \ the same multiplier as a NOVICE with nothing. Reading the six-bucket figure here \
            \ would not error -- it would silently count frozen elite AURYN twice, which is \
            \ the kind of defect no assertion on this function alone can see. \
            \ Answers 1.0 when elite AURYN has not been issued on this chain: a balance read \
            \ against BAR is not a zero, it is a fault."
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
            )
            (if (= ea-id BAR)
                1.0
                (UC_EliteMultiplier
                    (ref-DPTF::UR_AccountSupply ea-id (URC_EliteBearer user-id)))
            )
        )
    )

    (defun URC_SumMemberBaseScores:decimal
        (score-entity-ids:[string] score-entity-types:[integer])
        @doc "The FVT's live RAW base score: the sum of each enabled member's own total base \
            \ score, read FRESH from AQP-SCORE. Parallel lists, same order, as the caller holds \
            \ them -- RPS owns the membership table and this module cannot see it. \
            \ FRESH, NOT MIRRORED, AND THAT IS THE WHOLE POINT. FVT|T|RewardAggregate carries a \
            \ `total-base-score` column, but NOTHING MAINTAINS IT: the table has per-field \
            \ updates for total-deb-score, total-ghost-tvl-weight and seven more, and none for \
            \ this one. It is written once at insert and never again. Reading it as the vault \
            \ dominance basis made XI_DomScalar return NO_POINT forever, so the mechanic could \
            \ never engage on a vault at all -- caught by the end-to-end suite printing V=0.0 \
            \ on a vault that demonstrably had stakers. Same reasoning as \
            \ URC_FarmInjectDenominatorFresh: the value is base-dependent, so it is read at \
            \ inject rather than cached into a mirror that can silently stop being written. \
            \ HEAVY (`URHC_`): one AQP-SCORE read per member, three for a triplet."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (fold (+) 0.0
                (zip
                    (lambda (sid:string stype:integer)
                        (if (= stype CT_SCORE_ENTITY_TRIPLET)
                            (+
                                (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletBronzeScoreId sid))
                                (+
                                    (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletSilverScoreId sid))
                                    (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletGoldenScoreId sid))
                                )
                            )
                            (ref-SCR::UR_SCR|ScoreTotalBaseScore sid)
                        )
                    )
                    score-entity-ids score-entity-types))
        )
    )

    (defun URC_ScoreBoostedTotal:decimal (score-id:string)
        @doc "One score's PRE-DEB BOOSTED total: total-base-score + total-boosted-score. The \
            \ addition is the whole function and it exists so the two-column reading of \
            \ `boosted` is written down ONCE -- see URC_SumMemberBoostedScores for why \
            \ reading total-boosted-score alone is wrong."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (+ (ref-SCR::UR_SCR|ScoreTotalBaseScore score-id)
               (ref-SCR::UR_SCR|ScoreTotalBoostedScore score-id))
        )
    )

    (defun URC_UserScoreBoostedTotal:decimal (user-id:string pool-id:string score-id:string)
        @doc "One user's PRE-DEB BOOSTED position on one score: base-score + boosted-score. \
            \ The per-user twin of URC_ScoreBoostedTotal, and the reason it is a function: an \
            \ ADDITIVE SATELLITE carries base-score 0.0 with a positive boosted-score, so the \
            \ base column alone values such a position at NOTHING. Under the old base-only \
            \ dominance figure that made a satellite holder's k factor 0.0 and sent their \
            \ whole accrual to the ABOVE token; the sum is what makes them visible."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (+ (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id pool-id score-id)
               (ref-SCR::UR_U-SCR|UserScoreBoostedScore user-id pool-id score-id))
        )
    )

    (defun URC_SumMemberBoostedScores:decimal
        (score-entity-ids:[string] score-entity-types:[integer])
        @doc "THE VAULT DOMINANCE DENOMINATOR V, owner ruling 2026-12-03: each enabled member's \
            \ PRE-DEB BOOSTED total, summed and read FRESH from AQP-SCORE. Same shape and same \
            \ freshness argument as URC_SumMemberBaseScores, which it replaces on the vault \
            \ inject path. \
            \ PRE-DEB BOOSTED IS base + boost, which is the sum of TWO stored columns and not \
            \ the one called `boosted`. SCR|T|Score.total-boosted-score holds the BOOST PART \
            \ ALONE (02_SCORE.pact, UDC_SCR|SingularUserScoreDelta comment 2: `the boost PART`), \
            \ so reading it by itself would value a member at its boost and nothing else -- and \
            \ would read 0.0 for every member that has no boost link at all, which is most of \
            \ them. The name of that column is the trap; the sum is the quantity. \
            \ WHY NOT THE DEB COLUMN. total-deb-score is (base + boost) x Elite-DEB, and the \
            \ user's own figure carries the SAME DEB factor, so a dominance ratio built from \
            \ the deb columns cancels it exactly -- point/figure = (g x DEB)/(figure x DEB) -- \
            \ and the mechanic would be identical to having no DEB term at all. That \
            \ cancellation is why `apply dominance to the final score` was rejected and \
            \ `pre-DEB boosted` chosen instead. \
            \ HEAVY (`URHC_`): two AQP-SCORE reads per member, six for a triplet."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (fold (+) 0.0
                (zip
                    (lambda (sid:string stype:integer)
                        (if (= stype CT_SCORE_ENTITY_TRIPLET)
                            (+
                                (URC_ScoreBoostedTotal (ref-SCR::UR_SCR|TripletBronzeScoreId sid))
                                (+
                                    (URC_ScoreBoostedTotal (ref-SCR::UR_SCR|TripletSilverScoreId sid))
                                    (URC_ScoreBoostedTotal (ref-SCR::UR_SCR|TripletGoldenScoreId sid))
                                )
                            )
                            (URC_ScoreBoostedTotal sid)
                        )
                    )
                    score-entity-ids score-entity-types))
        )
    )

    (defun URC_TripletUserBoostedSum:decimal (user-id:string triplet-id:string)
        @doc "PRE-DEB BOOSTED twin of URC_TripletUserBaseSum: the user's base + boost summed \
            \ across the 3 bundled scores, each at its own aqpool-link."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id))
                (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id))
                (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id))
            )
            (+
                (URC_UserScoreBoostedTotal user-id (ref-SCR::UR_SCR|ScoreAqpoolLink bronze-id) bronze-id)
                (+
                    (URC_UserScoreBoostedTotal user-id (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id) silver-id)
                    (URC_UserScoreBoostedTotal user-id (ref-SCR::UR_SCR|ScoreAqpoolLink golden-id) golden-id)
                )
            )
        )
    )

    (defun URC_TripletUserBaseSum:decimal (user-id:string triplet-id:string)
        @doc "BASE twin of RPS's URC_TripletUserDebSum: the user's RAW base-score summed across \
            \ the 3 bundled scores, each at its own aqpool-link. Dominance only -- it pays \
            \ nobody, so it carries no conservation duty against any divisor."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id))
                (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id))
                (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id))
            )
            (+
                (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink bronze-id) bronze-id)
                (+
                    (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id) silver-id)
                    (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink golden-id) golden-id)
                )
            )
        )
    )

    (defun URC_ScoreEntityUserBaseWeight:decimal
        (user-id:string pool-id:string score-entity-type:integer score-entity-id:string)
        @doc "The user's RAW stake on this score entity -- the dominance numerator, and the \
            \ structural twin of RPS's URC_ScoreEntityUserWeight with base-score in place of \
            \ deb-score. DELIBERATELY A DIFFERENT NUMBER (owner ruling, 2026-11-30): payment is \
            \ measured on DEB, dominance on RAW, so boosts buy yield but not dominance. \
            \ SCOPED 2026-12-03: that ruling, and this reader, are the FARM half only. PureV56 \
            \ reversed it for VAULTS -- a vault's dominance figure is the PRE-DEB BOOSTED score \
            \ (base + boost) and comes from URC_ScoreEntityUserBoostedWeight, because the mx- \
            \ weights the multipliers apply already sit in base, so base-vs-boosted was never \
            \ the line between stake and reward. RPS::URC_UserDominanceFigure is the one place \
            \ that chooses; this function is no longer `the dominance numerator` on its own. \
            \ Lives here rather than in RPS because it touches only AQP-SCORE, which deploys \
            \ earlier still -- and because RPS has no bytes left to spare."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (URC_TripletUserBaseSum user-id score-entity-id)
                (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id pool-id score-entity-id)
            )
        )
    )

    (defun URC_ScoreEntityUserBoostedWeight:decimal
        (user-id:string pool-id:string score-entity-type:integer score-entity-id:string)
        @doc "THE VAULT DOMINANCE NUMERATOR, owner ruling 2026-12-03: the user's PRE-DEB \
            \ BOOSTED position on this score entity -- base + boost, no Elite-DEB. Structural \
            \ twin of URC_ScoreEntityUserBaseWeight, which it replaces on vault lanes, and it \
            \ MUST be paired with URC_SumMemberBoostedScores on the lane side: a boosted \
            \ numerator against a base denominator inflates every holder's apparent share of \
            \ the pool and sends Condensed to people who have not earned it. \
            \ WHY BOOSTED AND NOT BASE. Base was chosen on 2026-11-30 as `boosts buy yield, \
            \ not dominance`; the owner reversed that on 2026-12-03 for vaults specifically, \
            \ because the sleeping and frozen weights that the mx- multipliers apply ALREADY \
            \ sit in base, so the base/boosted line was never the line between stake and \
            \ reward -- it was a line between two kinds of reward. FARMS KEEP A THIRD BASIS \
            \ ENTIRELY (wrapped-STOA worth); see RPS::URC_UserDominanceFigure, which is the \
            \ one place that chooses between them."
        (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
            (URC_TripletUserBoostedSum user-id score-entity-id)
            (URC_UserScoreBoostedTotal user-id pool-id score-entity-id)
        )
    )

    ;;{5.3}  Read-Compute [URC/URCv]
    (defun URC_MintExpansion:decimal (dptf-id:string)
        @doc "The EXPANSION COEFFICIENT for this lane token: total minted over nominal funded, \
            \ i.e. (base-paid + bonus-minted) / base-paid. 1.0 means no collector held elite \
            \ AURYN; 4.364785 is the permanent arithmetic ceiling (see CT_DOM_EA_UNIT). \
            \ Answers 1.0 before the first collect rather than faulting on a zero divisor -- \
            \ `nothing has expanded yet` is 1.0, not undefined and not 0.0. \
            \ WHAT IT IS NOT: a supply growth rate for whatever the lane's tokens are later \
            \ converted into. This measures the LANE TOKEN only -- how much more of it was \
            \ minted than the emission funded. Any downstream converter applies its OWN uplifts, \
            \ which this cannot see; on the VESTA lane that is the forge's Sleeping and Frozen \
            \ schedules, counted by DSP::URC_VestaForgeUplift. Growth is the two multiplied."
        (let
            (
                (row:object{AcquisitionDominanceV4.DOM|Mint} (UR_Mint dptf-id))
            )
            (let
                (
                    (base:decimal (at "base-paid" row))
                )
                (if (<= base 0.0)
                    1.0
                    (floor (/ (+ base (at "bonus-minted" row)) base) CT_DOM_PREC))
            )
        )
    )

    (defun URC_BelowShare:decimal
        (fvt-id:string dptf-id:string score-entity-id:string from-epoch:integer to-epoch:integer
         figure:decimal deb-score:decimal dom-factor:decimal precision:integer)
        @doc "The RAW share of everything this user accrued across (<from-epoch>, <to-epoch>]. \
            \ Reads the window and hands its three columns to UC_BelowFromEpochs, which carries \
            \ the arithmetic and is unit-tested on its own. \
            \ <figure> IS THE CALLER'S DOMINANCE FIGURE and must be in the same units as the \
            \ stored g/cap columns -- the pre-DEB boosted score on a vault, wrapped-STOA worth \
            \ of staked LP on a farm. This module cannot check that and does not try: it has no \
            \ sight of the FVT's class. RPS::URC_UserDominanceFigure is the one place that \
            \ decides, and both the collect path and the preview go through it. \
            \ HEAVY (`URHC_`): reaches URC_EpochWindow."
        (let
            (
                (window:[object{AcquisitionDominanceV4.DOM|Epoch}]
                    (URC_EpochWindow fvt-id dptf-id score-entity-id from-epoch to-epoch))
            )
            (UC_BelowFromEpochs
                (map (lambda (r:object{AcquisitionDominanceV4.DOM|Epoch}) (at "drps" r)) window)
                (map (lambda (r:object{AcquisitionDominanceV4.DOM|Epoch}) (at "g" r)) window)
                (map (lambda (r:object{AcquisitionDominanceV4.DOM|Epoch}) (UC_EpochRowCap r)) window)
                figure deb-score dom-factor precision)
        )
    )

    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    (defun WI_Epoch:string
        (fvt-id:string dptf-id:string score-entity-id:string epoch:integer drps:decimal
         rps-after:decimal g:decimal cap:decimal)
        @doc "Insert one lane-epoch history row. INSERT and not write: an epoch is written once, \
            \ by the inject that created it, and a second write to the same key would mean the \
            \ lane counter had been reused -- which must abort rather than overwrite history \
            \ every settled user has already been paid against."
        (require-capability (SECURE))
        (insert DOM|T|Epoch (UCk_Epoch fvt-id dptf-id score-entity-id epoch)
            (UDC_DOM|Epoch drps rps-after g cap fvt-id dptf-id score-entity-id epoch))
    )

    (defun WI_Mint:string
        (dptf-id:string base-paid:decimal bonus-minted:decimal
         below-minted:decimal above-minted:decimal)
        @doc "Accumulate one dominance collect into the lane token's mint ledger. \
            \ WRITE and not INSERT, and not UPDATE either: the first collect on a token has no \
            \ row to update and every later one has no row to insert. The read goes through \
            \ UR_Mint so the defaulting lives in exactly one place."
        (require-capability (SECURE))
        (let
            (
                (row:object{AcquisitionDominanceV4.DOM|Mint} (UR_Mint dptf-id))
            )
            (write DOM|T|Mint dptf-id
                (UDC_DOM|Mint
                    (+ (at "base-paid" row) base-paid)
                    (+ (at "bonus-minted" row) bonus-minted)
                    (+ (at "below-minted" row) below-minted)
                    (+ (at "above-minted" row) above-minted)
                    dptf-id))
        )
    )

    ;;{5.6}  Aux/X
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DOM|XE>WRITE-EPOCH
    (defun XE_WriteEpoch:string
        (fvt-id:string dptf-id:string score-entity-id:string epoch:integer drps:decimal
         rps-after:decimal fvt-value:decimal)
        @doc "Forward entrypoint: RPS records one inject in this lane's dominance history. \
            \ Called only from the inject path of a DOMINANCE_SPLIT lane, exactly once per \
            \ inject, and lane-level -- no user appears in the key, which is what keeps inject \
            \ O(1) in stakers. \
            \ RPS PASSES V, THE FVT VALUE, AND THIS FUNCTION DERIVES BOTH STORED COLUMNS FROM \
            \ IT -- the dominance point g and its CT_DOM_MAX_SHARE ceiling. Three reasons it \
            \ is the primitive that crosses the boundary rather than the two derivatives. \
            \ (1) BOTH derivatives are functions of V through ladders that live HERE, so \
            \ deriving them here is the only arrangement where RPS cannot disagree with this \
            \ module about what 800 permille of a pool is. \
            \ (2) The ladders are evaluated ONCE, at write time, so a later ladder edit cannot \
            \ re-price epochs that stakers have not yet settled -- the reason the columns are \
            \ stored at all rather than recomputed at collect. \
            \ (3) AcquisitionRewardPerShareV16 is LIVE and a deployed interface cannot be \
            \ edited, so RPS::XI_DomRecord's parameter list is frozen at seven. Sending V in \
            \ the slot that used to carry g is what let the ceiling ship without bumping that \
            \ interface and cascading through AQP-FVT, AQP-EVCT, TS02-C3 and two AppReads. \
            \ The FLOOR IS 0.0 HERE, not CT_DOM_FARM_FLOOR: RPS has already applied its \
            \ class-specific floor and sends CT_DOM_NO_POINT when the FVT is below it. A \
            \ negative <fvt-value> is below CT_DOM_MIN_VALUE, so both derivations return the \
            \ sentinel on their own and the two columns can never disagree about whether a \
            \ dominance point existed."
        (P|UEV_IMC)
        (with-capability (DOM|XE>WRITE-EPOCH fvt-id dptf-id epoch)
            (WI_Epoch fvt-id dptf-id score-entity-id epoch drps rps-after
                (UC_DominanceScalar fvt-value 0.0)
                (UC_DominanceCap fvt-value 0.0))
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DOM|XE>BUMP-MINT
    (defun XE_BumpMint:string
        (dptf-id:string base-paid:decimal bonus-minted:decimal
         below-minted:decimal above-minted:decimal)
        @doc "Forward entrypoint: RPS records one DOMINANCE_SPLIT collect against the lane \
            \ token. Called once per such collect, from XI_1|DominanceSplitPay, which is the \
            \ only place in the system where the burned and the minted amounts differ. \
            \ TOKEN-LEVEL AND NOT USER-LEVEL, deliberately: a per-user row would scale the \
            \ ledger with stakers, which is the one thing this whole mechanic is built not to \
            \ do. The question it answers -- how much of the lane token has been consumed, and how \
            \ much of it the elite multiplier created -- is a protocol question, not a per-user \
            \ one, and a user's own history is already their token balances."
        (P|UEV_IMC)
        (with-capability (DOM|XE>BUMP-MINT dptf-id base-paid bonus-minted)
            (WI_Mint dptf-id base-paid bonus-minted below-minted above-minted)
        )
    )
    ;;{5.7}  User [A/C]

)

(create-table P|T)
(create-table P|MT)
(create-table DOM|T|Epoch)
(create-table DOM|T|Mint)
