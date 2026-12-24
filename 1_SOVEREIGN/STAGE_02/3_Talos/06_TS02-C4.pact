;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_02/0_Interfaces/03_Talos.pact
;;
;; net: NEW   ·   dev: v1   ;; NEW MODULE, V80 (2026-12-23). The Elite-Auryn orchestrator.
;;
;; WHY THIS MODULE EXISTS, in one sentence: an account's Elite-DEB tier is read LIVE by the score
;; formula but BAKED into every stored deb-score, so a transaction that moves Elite-Auryn leaves
;; the weights behind -- and V80 deleted the machinery that used to find them later.
;;
;; THE LAYER PROBLEM IT SOLVES. The tier comes from DALOS/ELITE, Stage 1. The scores are AQP,
;; Stage 2. Stage 1 is deployed first and MUST NOT depend on Stage 2, so "when the tier changes,
;; refresh the scores" cannot be a hook inside DPTF or DALOS -- that is a call in the forbidden
;; direction. Talos sits above both layers and is the ONLY supported client path, which makes an
;; ORCHESTRATED LEG the one legal shape: run the ordinary Stage-1 operation, then resettle.
;;
;; WHY NOT JUST READ EVERYTHING LIVE. Because the inject divides by a STORED mirror
;; (FVT|RewardAggregate.total-deb-score) and pays each member their STORED deb. Numerator and
;; denominator must come from the same instant. Owner ruling, 2026-12-22: "each earner must earn,
;; when the inject occurs, at its current score as it is with its current deb, not at the score
;; that was (higher or lower)."
;;
;; WHAT IS ORCHESTRATED. Exactly the operations that change an account's Elite-Auryn TOTAL.
;; Movement BETWEEN an account's own buckets -- freeze, unfreeze, reserve, vest, sleep, hibernate
;; -- does NOT qualify, because URC_EliteAurynzSupply SUMS the Elite-Auryn token together with its
;; frozen, reserved, vesting, sleeping and hibernation counterparts: the tier is a function of the
;; TOTAL, so a bucket move leaves it untouched. That is not a simplification, it is the reason the
;; surface is nine operations instead of thirty.
;;
;; AND THE OLD DOORS ARE CLOSED. TS01-C1's generic DPTF wrappers now REFUSE an Elite-Auryn id and
;; name this module in the refusal. Gating at Talos rather than inside DPTF is deliberate and
;; sufficient: Talos is the only client path and the only gas-funded one, so a guard here needs no
;; Stage-1 interface change and cannot be bypassed by any supported route.
;;
;; WHY THESE WRAPPERS CALL THE CORES AND NOT TS01-C1. The first cut DELEGATED -- each entrypoint
;; here called its TS01-C1 twin and appended the leg, which is the right instinct (one money path,
;; no duplicated fee classes) and does not work: the twin now refuses the very id this module
;; exists for, so the delegation is circular by construction. Caught by execution, not by reading.
;; What is duplicated is therefore the SHELL -- the modref bindings, the IGNIS collection, the
;; format string -- transplanted verbatim from TS01-C1 so the two cannot diverge by accident. The
;; money itself still has exactly one implementation, in TFT / DPTF / DALOS.
(interface TalosStageTwo_ClientFourV1
    @doc "Exposes Stage Two Fourth Batch of Client Functions: every client path that can change an \
        \ account's ELITE-AURYN TOTAL, each followed by the eager resettle of that account's \
        \ DEB-allocated score entities. See the file header for why it cannot live in Stage 1."

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables  ⟨cannot exist in an interface⟩
    ;;{G4}  capabilities
    ;;{G5}  functions
    (defun GOV|Demiurgoi ())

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
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    (defun UEV_IzEliteAuryn (id:string))
    (defun UEV_AnyEliteAuryn (ids:[string]))
    (defun UEV_AnyEliteRbt (ats-pairs:[string]))
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    (defun ELITE|C_ResettleScores:string (ouronet-account:string))
    (defun XI_ResettleIfDebMoved:string (ouronet-account:string deb-before:decimal))
    (defun ELITE|C_Transfer (patron:string executor:string executee:string id:string transfer-amount:decimal method:bool))
    (defun ELITE|C_BulkTransfer (patron:string executor:string executee-lst:[string] id:string transfer-amount-lst:[decimal]))
    (defun ELITE|C_Mint (patron:string executor:string id:string amount:decimal origin:bool))
    (defun ELITE|C_Burn (patron:string executor:string id:string amount:decimal))
    (defun ELITE|C_Wipe (patron:string executor:string executee:string id:string))
    (defun ELITE|C_WipeSlim (patron:string executor:string executee:string id:string amtbw:decimal))
    (defun ELITE|C_Transmute (patron:string executor:string id:string transmute-amount:decimal))
    (defun ELITE|C_MultiTransfer (patron:string executor:string executee:string id-lst:[string] transfer-amount-lst:[decimal] method:bool))
    (defun ELITE|C_MultiBulkTransfer (patron:string executor:string executee-array:[[string]] id-lst:[string] transfer-amount-array:[[decimal]]))
    (defun ELITE|C_ClearDispo (patron:string executor:string))
    (defun ELITE|C_Coil (patron:string executor:string ats:string rt:string amount:decimal))
    (defun ELITE|C_Curl (patron:string executor:string ats1:string ats2:string rt:string amount:decimal))
    (defun ELITE|C_ColdRecovery (patron:string executor:string ats:string ra:decimal))
    (defun ELITE|C_HotRecovery (patron:string executor:string ats:string ra:decimal))
    (defun ELITE|C_DirectRecovery (patron:string executor:string ats:string ra:decimal))
    (defun ELITE|C_UpdateEliteAccount (patron:string account:string))
)
;;
(module TS02-C4 GOV
    @doc "TALOS Stage 2 Client Functiones Part 4 - the ELITE-AURYN orchestrator"

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements TalosStageTwo_ClientFourV1)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_TS02-C4                            (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|TS02-C4_ADMIN)))
    (defcap GOV|TS02-C4_ADMIN ()                        (enforce-guard GOV|MD_TS02-C4))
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
    ;;{P2}  schemas
    ;;{P3}  tables
    ;;
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    ;;{P4}  capabilities
    (defcap P|TS ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (gap:bool (ref-DALOS::UR_GAP))
            )
            (enforce (not gap) "While Global Administrative Pause is online, no client Functions can be executed")
            (compose-capability (P|TALOS-SUMMONER))
        )
    )
    (defcap P|TALOS-SUMMONER ()
        @doc "Talos Summoner Capability"
        true
    )
    (defcap P|ADMINISTRATIVE-SUMMONER ()
        @doc "ADMIN-GATED Talos summoner — P|TS plus this module's deploy keyset. Added 2026-10-29 for \
            \ the gasless reward-eviction pair (AQP-EVCT|Ap_EvictMultiRewards, AQP-EVCT|AA_FullEvictRewards), \
            \ copying TS01-A's capability of the same name. \
            \ \
            \ WHY A SEPARATE GATE EXISTS AT ALL: every other admin path in Talos reaches an `A_` core \
            \ that enforces its own GOV keyset, so P|TS is sufficient there. Reward eviction does not \
            \ -- AQP-EVCT gates on FVT OWNERSHIP -- so without this, a wrapper that supplies the \
            \ gasless patron would be an unmetered IGNIS path open to every FVT owner. \
            \ \
            \ It names no account: <executor> is the actor and AQP-EVCT still checks that it owns the \
            \ FVT. Composition order is authorisation-then-validation by way of P|TS, which carries \
            \ the GAP check."
        (compose-capability (P|TS))
        (compose-capability (GOV|TS02-C4_ADMIN))
    )
    ;;{P5}  functions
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
        (with-capability (GOV|TS02-C4_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|TS02-C4_ADMIN)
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
        (with-capability (GOV|TS02-C4_ADMIN)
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
        (with-capability (GOV|TS02-C4_ADMIN)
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
        @doc "Registers this Talos as a trusted inter-module caller of every module its wrappers \
            \ reach. It is TS01-C1's registration set for the operations it transplants -- DALOS, \
            \ IGNIS, DPTF, TFT, ELITE -- PLUS one that no Stage-1 Talos needs: RPS, for \
            \ XE_ResettleUserDebAllocation, which is the whole reason this module exists. \
            \ \
            \ A MISSING SEAT HERE IS WORSE THAN A MISSING MODULE, because the failure lands \
            \ MID-OPERATION: the transfer commits and the resettle aborts, which is precisely the \
            \ tier-moved-weights-behind state the module prevents. The abort rolls the whole \
            \ transaction back, so nothing is corrupted -- but the operation becomes impossible \
            \ rather than incorrect, and a reader seeing \"None of the guards passed\" from a \
            \ transfer will look at the transfer."
        (let
            (
                (ref-P|DALOS:module{OuronetPolicyV2} DALOS)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|ELITE:module{OuronetPolicyV2} ELITE)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|RPS:module{OuronetPolicyV2} RPS)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|ELITE::P|A_AddIMP mg)
            (ref-P|TFT::P|A_AddIMP mg)
            ;;THE TWO THAT ARE NOT IN TS01-C1'S SET. RPS carries the resettle; ATSU carries the
            ;;five autostake doors, whose `C_Coil` / `C_*Recovery` cores all open with `P|UEV_IMC`.
            (ref-P|RPS::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    ;;
    ;;  NO `@event` ON ANY WRAPPER HERE -- owner ruling 2026-10-14, and it applies with particular
    ;;  force to this module: every entrypoint forwards to a TS01-C1 wrapper which forwards to a
    ;;  core whose capability already emits. A third event for the same operation would make one
    ;;  Elite-Auryn transfer look like three to every indexer reading the chain.
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;{5.4}  Validate [UEV/CAP]
    (defun UEV_IzEliteAuryn (id:string)
        @doc "The DUAL of the guard TS01-C1 now carries: these entrypoints exist FOR Elite-Auryn \
            \ and must refuse anything else, or they would be a second, unmetered copy of the \
            \ generic DPTF surface with a resettle leg nobody needs. \
            \ \
            \ Both halves read the SAME predicate (`ELITE::URC_IzIdEA`), which is what makes the \
            \ partition total: every Elite id has exactly one door and every other id has exactly \
            \ one door, and neither set can grow a gap without the other noticing."
        (let
            (
                (ref-ELITE:module{EliteV3} ELITE)
            )
            (enforce (ref-ELITE::URC_IzIdEA id)
                (format "{} is not an Elite-Auryn class token -- use the TS01-C1 DPTF entrypoints" [id]))
        )
    )
    (defun UEV_AnyEliteAuryn (ids:[string])
        @doc "THE LIST FORM OF THE PARTITION, for the multi-token transfers. At least ONE id in \
            \ the list must be an Elite-Auryn class token. \
            \ \
            \ WHY `ANY` AND NOT `ALL` -- owner ruling, 2026-12-23: *\"if at least one dptf id is EA, \
            \ then the Elite counterparts would have to be used.\"* A multi-transfer carrying nine \
            \ ordinary tokens and one Elite-Auryn moves an Elite total exactly as surely as one \
            \ carrying only Elite-Auryn, so the ONE decides for the whole list. The generic twin \
            \ carries the exact complement (`UEV_NoEliteAuryn`), which is what keeps the partition \
            \ total: every list has exactly one legal door. \
            \ \
            \ IT DOES NOT REQUIRE EVERY id TO BE ELITE, and that is deliberate rather than lax. \
            \ Forcing the caller to split a mixed list into two transactions would double the gas \
            \ and lose the atomicity the multi-transfer exists to provide -- and the resettle leg \
            \ does not care which of the ids moved the tier, only whether it moved."
        (let
            (
                (ref-ELITE:module{EliteV3} ELITE)
            )
            (enforce
                (< 0 (length (filter (lambda (i:string) (ref-ELITE::URC_IzIdEA i)) ids)))
                (format "No id in {} is an Elite-Auryn class token -- use the TS01-C1 DPTF entrypoints" [ids]))
        )
    )
    (defun UEV_AnyEliteRbt (ats-pairs:[string])
        @doc "At least ONE of the named ATS pairs must bear an Elite variant as a reward-bearing \
            \ token. The autostake half of the partition. \
            \ \
            \ IT KEYS ON THE PAIR, NOT ON THE TOKEN, and that distinction is the whole reason this \
            \ surface was missed on the first pass. The caller of a coil names a REWARD token, and \
            \ `08_ATS.pact`'s own mainnet note records that Elite-Auryn is *\"a reward token \
            \ nowhere\"* -- so a token-level test reads FALSE on every coil and the guard never \
            \ fires. What moves is the REWARD-BEARING token the pair mints or burns, which is a \
            \ property of the pair. Measured on chain 2026-12-23: of four ATS pairs, exactly one -- \
            \ `EliteAuryndex` -- carries ELITEAURYN, as its COLD rbt. \
            \ \
            \ BOTH RBTs ARE TESTED, cold and hot, deliberately. Only the cold one is an Elite \
            \ variant today; writing the guard against that measurement would make it silently \
            \ wrong the first time a pair is issued with an Elite HOT rbt, and nothing would say \
            \ so. A guard keyed on a fact that can change has to test the fact, not the date."
        (let
            (
                (ref-ELITE:module{EliteV3} ELITE)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (enforce
                (< 0 (length
                    (filter (lambda (p:string)
                                (or (ref-ELITE::URC_IzIdEA (ref-ATS::UR_ColdRewardBearingToken p))
                                    (ref-ELITE::URC_IzIdEA (ref-ATS::UR_HotRewardBearingToken p))))
                            ats-pairs)))
                (format "No pair in {} bears an Elite-Auryn reward-bearing token -- use the TS01-C2 ATS entrypoints" [ats-pairs]))
        )
    )
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;; [XE]
    ;;Protection: Class 1 — Innate protection offered by ELITE|C_ResettleScores
    (defun XI_ResettleIfDebMoved:string (ouronet-account:string deb-before:decimal)
        @doc "THE OPTIMISATION THAT MAKES ORCHESTRATING EVERY ELITE MOVEMENT NEARLY FREE. \
            \ Re-settle <ouronet-account>'s allocated scores ONLY IF its Elite-DEB actually \
            \ moved; otherwise write nothing and say so. \
            \ \
            \ WHY IT COSTS NO NEW STORAGE, which is the part worth knowing. `deb` is ALREADY \
            \ stored, on the account's own Elite row, and `DALOS::XE_UpdateElite` rewrites it \
            \ from the live Elite-Aurynz supply on every movement that touches it. So the stored \
            \ value read BEFORE the operation IS the deb at last interaction, and the value read \
            \ after is the new one. A `deb-at-last-interaction` column would have been a second \
            \ copy of a number the system already keeps -- and a second copy is a thing that \
            \ drifts (owner, 2026-12-23: store deb at last interaction so scores update only when \
            \ deb moves; measured here as already true). \
            \ \
            \ WHY MOST MOVEMENTS CHANGE NOTHING. `deb` is a STEP function of the Elite-Aurynz \
            \ total -- about fifty tiers over the whole range -- so an ordinary transfer, coil or \
            \ recovery usually leaves the tier where it was. On that path this is ONE decimal \
            \ comparison and no write at all, which is what makes it affordable to put a leg on \
            \ EVERY Elite-moving entrypoint rather than only on the ones that look dangerous. \
            \ \
            \ WHAT IT DOES **NOT** COVER, deliberately: an allocation CHANGE. Adding or removing \
            \ a score id from a slot moves no Elite-Auryn and therefore no deb, so this would \
            \ correctly do nothing -- and the affected entity would still need re-settling, \
            \ because WHICH entities the multiplier applies to has changed. That case is handled \
            \ unconditionally by the slot writers on TS02-C3 (owner ruling: add/remove triggers \
            \ an in-place update of said score). The two conditions are different questions and \
            \ neither implies the other."
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (if (= deb-before (ref-DALOS::UR_Elite-DEB ouronet-account))
                "deb unchanged -- no score update needed"
                (ELITE|C_ResettleScores ouronet-account)
            )
        )
    )
    (defun ELITE|C_ResettleScores:string (ouronet-account:string)
        @doc "THE LEG. Re-settle and recompute every score entity <ouronet-account> has ALLOCATED \
            \ its DEB to, at the account's CURRENT Elite tier. \
            \ \
            \ CHEAP WHEN NOTHING MOVED, which is almost always. `deb` is a STEP function of the \
            \ Elite balance, so most transfers do not cross a tier boundary; and the leaf is \
            \ guarded by `URC_FvtMemberDebNeedsFix`, so a member whose stored weight already \
            \ equals what the live inputs produce is skipped without a write. \
            \ \
            \ BOUNDED BY THE ACCOUNT, NOT THE SYSTEM: at most 50 entities, and only the ones \
            \ inside the capacity the account's CURRENT tier grants. An account with no \
            \ allocation pays one row read. \
            \ \
            \ EXPOSED AS A CLIENT ENTRYPOINT RATHER THAN INLINED so a citizen automaton that moves Elite-Auryn \
            \ through its own path can run the leg explicitly, and so the REPL can drive it \
            \ without reconstructing a whole transfer. It takes no `patron`: the account named is \
            \ the SUBJECT of a refresh, not a signatory (canon 2.2). \
            \ \
            \ IT COLLECTS NO IGNIS, which makes it the second deliberately free client op in the \
            \ tree after `PYTHIA|C_Link`, and the justification is the same SHAPE: it is BOUNDED \
            \ rather than cheap. At most 50 allocated entities, skipped individually when already \
            \ fresh, and every call it can make is a recompute from live inputs -- so repeating it \
            \ buys an attacker nothing but their own gas. Charging for a repair that makes the \
            \ protocol's own invariant true would also be charging the wrong party: the usual \
            \ caller is the account itself, fixing state some other path left behind. \
            \ \
            \ GATED BY `P|TS`, NOT BY THIS MODULE'S OWN `P|UEV_IMC`, and the distinction is not \
            \ cosmetic -- it is what makes the function reachable at all. `P|UEV_IMC` tests THIS \
            \ module's IMP chain, whose default member is its own `SECURE` capability guard; the \
            \ client wrappers above acquire `P|TS`, never `SECURE`, so an IMC gate here refuses \
            \ its own module and every ELITE|C_* door dies on the leg AFTER the money has moved. \
            \ That is the worst available failure and it is what the first cut did. `P|TS` carries \
            \ the GAP check and composes `P|TALOS-SUMMONER`, which is the guard RPS's own \
            \ `P|UEV_IMC` is registered to accept -- so the authority is RPS's, asserted one hop \
            \ down where the write actually happens. A direct caller with no `P|TS` in scope is \
            \ refused there, which is why a public `XE_` is safe."
        (with-capability (P|TS)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV19} RPS)
                )
                (ref-RPS::XE_ResettleUserDebAllocation ouronet-account)
                ouronet-account
            )
        )
    )
    ;;
    ;; THE NINE DOORS. Each one is the ORDINARY Stage-1 Talos operation followed by the resettle,
    ;; and it calls that operation rather than reimplementing it -- the money path, its IGNIS
    ;; collection, its fee classes and its STOA fuel are byte-identical to the generic one. A
    ;; second implementation of a transfer is the defect class this tree records as #C9.
    ;;
    ;; BOTH SIDES OF A MOVE ARE RESETTLED, and that is not symmetry for its own sake: a transfer
    ;; lowers the sender's Elite total and raises the receiver's, so BOTH tiers can cross in the
    ;; same transaction, in opposite directions. Resettling only the signer would leave the
    ;; receiver earning at a tier they no longer hold -- the same defect in the other account.
    (defun ELITE|C_Transfer (patron:string executor:string executee:string id:string transfer-amount:decimal method:bool)
        @doc "Elite-Auryn transfer, then BOTH accounts resettled -- a transfer lowers the \
            \ sender's Elite total and raises the receiver's, so two tiers can cross in opposite \
            \ directions in one transaction."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (receiver-amount:decimal (ref-TFT::URC_ReceiverAmount id executor executee transfer-amount))
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_Transfer patron executor executee id transfer-amount method)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (if (= receiver-amount transfer-amount)
                    (format "Succesfully transfered {} {} from {} to {}, moving the Full Amount to the Receiver" [transfer-amount id sa-s sa-r])
                    (format "Succesfully transfered {} {} from {} to {}, moving only {} to the Receiver due to DPTF Fee Settings" [transfer-amount id sa-s sa-r receiver-amount])
                )
            )
        )
    )
    (defun ELITE|C_BulkTransfer (patron:string executor:string executee-lst:[string] id:string transfer-amount-lst:[decimal])
        @doc "Elite-Auryn bulk transfer, then the sender and EVERY receiver resettled. \
            \ `distinct` because a list naming one account twice must not pay for the leg twice."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;PER-ACCOUNT, PAIRED, AND READ BEFORE THE MOVE. A bulk transfer can cross a
                    ;;tier for one receiver and not another, so a single flag would resettle all
                    ;;of them or none. `distinct` because a list naming one account twice must
                    ;;not pay for the leg twice.
                    (touched:[string] (distinct (+ executee-lst [executor])))
                    (debs-pre:[decimal]
                        (map (lambda (a:string) (ref-DALOS::UR_Elite-DEB a)) touched))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_MultiBulkTransfer patron executor [executee-lst] [id] [transfer-amount-lst])
                )
                (zip (lambda (acct:string d:decimal) (XI_ResettleIfDebMoved acct d))
                    touched debs-pre)
                (format "Succesfully bulk-transfered {} DPTF from {} to {} Receivers" [id sa-s (length executee-lst)])
            )
        )
    )
    (defun ELITE|C_Mint (patron:string executor:string id:string amount:decimal origin:bool)
        @doc "Elite-Auryn mint, then the minter resettled -- a mint raises their own total."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Mint patron executor id amount origin)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (if origin
                    (format "Succesfully premined {} {} on Account {}" [amount id sa])
                    (format "Succesfully minted {} {} on Account {}" [amount id sa])
                )
            )
        )
    )
    (defun ELITE|C_Burn (patron:string executor:string id:string amount:decimal)
        @doc "Elite-Auryn burn, then the burner resettled. THE DIRECTION THAT MATTERS MOST: a \
            \ burn can only LOWER a tier, and an un-resettled drop is an account earning ABOVE \
            \ its entitlement -- the error the owner's ruling names first."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Burn patron executor id amount)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully burned {} {} on Account {}" [amount id sa])
            )
        )
    )
    (defun ELITE|C_Wipe (patron:string executor:string executee:string id:string)
        @doc "Elite-Auryn full wipe, then the WIPED account resettled -- its total goes to zero, \
            \ so its tier goes to the floor. The wiper's own total is untouched."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Wipe patron executor executee id)
                )
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                ;;Update Elite Account
                (ref-ELITE::XE_UpdateEliteSingle id executee)
                (format "Succesfully wiped all {} from account {}" [id sa])
            )
        )
    )
    (defun ELITE|C_WipeSlim (patron:string executor:string executee:string id:string amtbw:decimal)
        @doc "Elite-Auryn partial wipe, then the wiped account resettled."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_WipeSlim patron executor executee id amtbw)
                )
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                ;;Update Elite Account
                (ref-ELITE::XE_UpdateEliteSingle id executee)
                (format "Succesfully wiped {} {} from account {}" [amtbw id sa])
            )
        )
    )
    (defun ELITE|C_Transmute (patron:string executor:string id:string transmute-amount:decimal)
        @doc "Elite-Auryn transmute, then the transmuter resettled."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                )
                ;;THE COLLECT'S RESULT IS BOUND AND RETURNED, not the leg's. The generic twin's
                ;;last form IS the collect, so it answers whatever that answers -- and an
                ;;orchestrated twin that is "the same operation plus a leg" must answer the same
                ;;thing. Appending the leg made it the last form instead, so this returned
                ;;"deb unchanged -- no score update needed" to a caller expecting a transmute
                ;;result. Caught by EXECUTING the door; it compiles and type-checks either way,
                ;;and twelve of these seventeen had never been executed by anything.
                (let
                    (
                        (r (ref-IGNIS::XE_CollectIgnis patron
                               (ref-TFT::C_Transmute patron executor id transmute-amount)))
                    )
                    (XI_ResettleIfDebMoved executor deb-pre-executor)
                    r
                )
            )
        )
    )
    (defun ELITE|C_UpdateEliteAccount (patron:string account:string)
        @doc "RECOMPUTE a konto's Elite tier from its current holdings, then resettle. THE REPAIR \
            \ DOOR: the generic TS01-C1 wrapper recomputes the TIER and stops, which is exactly \
            \ the half-update this module exists to finish. Permissionless, because recomputing \
            \ from live holdings cannot make a tier wrong and the resettle is idempotent."
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-account:decimal (ref-DALOS::UR_Elite-DEB account))
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                (ref-ELITE::XE_UpdateEliteSingle ea-id account)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::DALOS|URCi_UpdateEliteAccount patron)
                )
                (XI_ResettleIfDebMoved account deb-pre-account)
                (format "Elite Account Data for {} updated succesfully!" [(ref-I|OURONET::OI|UC_ShortAccount account)])
            )
        )
    )
    (defun ELITE|C_MultiTransfer (patron:string executor:string executee:string id-lst:[string] transfer-amount-lst:[decimal] method:bool)
        @doc "Multi-token transfer where at least ONE id is Elite-Auryn, then BOTH accounts \
            \ resettled if their tier moved. The ordinary tokens in the list ride along \
            \ unchanged -- the Elite one is what makes the orchestrated door mandatory."
        (UEV_AnyEliteAuryn id-lst)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_MultiTransfer patron executor executee id-lst transfer-amount-lst method)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfully multi-transfered {} DPTFs from {} to {}" [(length id-lst) sa-s sa-r])
            )
        )
    )
    (defun ELITE|C_MultiBulkTransfer (patron:string executor:string executee-array:[[string]] id-lst:[string] transfer-amount-array:[[decimal]])
        @doc "Multi-bulk transfer where at least ONE id is Elite-Auryn. \
            \ \
            \ THE SENDER AND EVERY RECEIVER ARE RESETTLED. An earlier cut did the sender only, on \
            \ the reasoning that `executee-array` is caller-sized and resettling all of it is the \
            \ unbounded fan-out this design exists to avoid. That was wrong, and the owner said so: \
            \ the transfer moves THEIR Elite accounts too, so leaving them behind is the same \
            \ defect in somebody else's rows. \
            \ \
            \ WHAT MAKES IT AFFORDABLE IS THE DEB GATE, not a smaller set. Each account costs one \
            \ decimal comparison unless its tier actually crossed, and `deb` is a step function -- \
            \ so a hundred receivers who all stay in tier cost a hundred comparisons and no \
            \ writes. The caller sizes their own list and pays for what it moves."
        (UEV_AnyEliteAuryn id-lst)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    ;;THE SENDER **AND** EVERY RECEIVER. Owner ruling, 2026-12-24: a multi-bulk
                    ;;carrying Elite-Auryn moves the Elite accounts of the sender and of all its
                    ;;receivers, so all of them are resettled -- an earlier cut did the sender only
                    ;;and that was wrong.
                    ;;
                    ;;`executee-array` IS A LIST OF LISTS, one per token, so the receiver set is the
                    ;;concatenation. `fold (+) []` is the flatten; `distinct` is what stops an
                    ;;account named under two different tokens paying for the leg twice.
                    (touched:[string]
                        (distinct (+ (fold (+) [] executee-array) [executor])))
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction, so no
                    ;;extra column is needed to remember it. Paired per account, because a bulk can
                    ;;cross a tier for one party and leave another untouched.
                    (debs-pre:[decimal]
                        (map (lambda (a:string) (ref-DALOS::UR_Elite-DEB a)) touched))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-TFT::C_MultiBulkTransfer patron executor executee-array id-lst transfer-amount-array)
                )
                (zip (lambda (acct:string d:decimal) (XI_ResettleIfDebMoved acct d))
                    touched debs-pre)
                (format "Succesfully multi-bulk-transfered {} DPTFs from Sender {} to {} Individual Receiver Lists" [(length id-lst) sa-s (length executee-array)])
            )
        )
    )
    (defun ELITE|C_ClearDispo (patron:string executor:string)
        @doc "SELF dispo clear. It FORCE-SPENDS the account's own Elite-Auryn at 2.5x the OURO \
            \ debt, so it always moves an Elite total -- there is no id to test and no generic \
            \ twin to fall back to, which is why `TS01-C1::DPTF|C_ClearDispo` refuses \
            \ unconditionally once the switch is armed rather than testing a token."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                )
                ;;THE COLLECT'S RESULT IS BOUND AND RETURNED, not the leg's. The generic twin's
                ;;last form IS the collect, so it answers whatever that answers -- and an
                ;;orchestrated twin that is "the same operation plus a leg" must answer the same
                ;;thing. Appending the leg made it the last form instead, so the function returned
                ;;"deb unchanged -- no score update needed" to a caller expecting the clear's
                ;;result. Caught by EXECUTING the door; it compiles and type-checks either way.
                (let
                    (
                        ;;`executor` TWICE, and the core now ENFORCES the two are equal
                        ;;(09_TFT.pact, DPTF|C>CLEAR-DISPO): a dispo clear is run by the account on
                        ;;itself and by nobody else (owner ruling 2026-12-24). The core keeps its
                        ;;three-argument shape -- changing it would bump a live interface to express
                        ;;a rule an enforce already states -- so the duplication is deliberate and
                        ;;the enforce is what makes it unfakeable.
                        (r (ref-IGNIS::XE_CollectIgnis patron
                               (ref-TFT::C_ClearDispo patron executor executor)))
                    )
                    (XI_ResettleIfDebMoved executor deb-pre-executor)
                    r
                )
            )
        )
    )
    (defun ELITE|C_Coil (patron:string executor:string ats:string rt:string amount:decimal)
        @doc "Coil on a pair whose reward-bearing token is an Elite variant. COILING RAISES THE \
            \ TOTAL: the pair mints its cold RBT to the executor, and on `EliteAuryndex` that \
            \ cold RBT IS Elite-Auryn -- so coiling AURYN pays Elite-Auryn and lifts the tier."
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ATSU::C_Coil patron executor ats rt amount)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully coiled {} {} on ATS-Pair {} generating {} RBT Tokens" [amount rt ats (at 0 (at "output" ico))])
            )
        )
    )
    (defun ELITE|C_Curl (patron:string executor:string ats1:string ats2:string rt:string amount:decimal)
        @doc "Curl between two pairs where either one bears an Elite variant. BOTH PAIRS ARE \
            \ TESTED, because a curl reads one and writes the other -- guarding only `ats1` \
            \ would let an Elite-bearing destination through."
        (UEV_AnyEliteRbt [ats1 ats2])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ATSU::C_Curl patron executor ats1 ats2 rt amount)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully curled {} {} on ATS-Pairs {} and {} generating {} RBT Tokens of the second ATS-Pair" 
                    [amount rt ats1 ats2 (at 0 (at "output" ico))]
                )
            )
        )
    )
    (defun ELITE|C_ColdRecovery (patron:string executor:string ats:string ra:decimal)
        @doc "Cold recovery on a pair whose RBT is an Elite variant. THE DANGEROUS DIRECTION: it \
            \ does `TFT::C_Transfer executor ATS|SC_NAME c-rbt ra` and burns it, so the \
            \ executor LOSES Elite-Auryn and the tier can FALL. An un-resettled fall leaves \
            \ every allocated score carrying the higher multiplier -- a holder earning above \
            \ their entitlement, which is the one failure the owner ruled out by name."
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_ColdRecovery patron executor ats ra)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully placed {} {} ATS-Pair RBT into Cold Recovery" [ra ats])
            )
        )
    )
    (defun ELITE|C_HotRecovery (patron:string executor:string ats:string ra:decimal)
        @doc "Hot recovery on a pair whose RBT is an Elite variant. It touches BOTH the hot and the \
            \ cold token, which is why the guard tests both rather than only the cold one."
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_HotRecovery patron executor ats ra)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully converted {} RBT to Hot-RBT on ATS-Pair {}" [ra ats])
            )
        )
    )
    (defun ELITE|C_DirectRecovery (patron:string executor:string ats:string ra:decimal)
        @doc "Direct recovery on a pair whose RBT is an Elite variant -- same cold-token debit as \
            \ `C_ColdRecovery`, without the position walk."
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_DirectRecovery patron executor ats ra)
                )
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully recovered directly {} RBT Token on ATS-Pair {}" [ra ats])
            )
        )
    ))

(create-table P|T)
(create-table P|MT)
