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
(interface TalosStageTwo_ClientFourV2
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
    (defun ELITE|C_UpdateEliteAccountSquared (patron:string sender:string receiver:string))
    ;;ELITE-AURYN ORTOFUNGIBLES -- the vesting, sleeping and hibernation counterparts.
    (defun ELITE|C_AddQuantityOrtoFungible (patron:string executor:string id:string nonce:integer amount:decimal))
    (defun ELITE|C_BurnOrtoFungible (patron:string executor:string id:string nonce:integer amount:decimal))
    (defun ELITE|C_MintOrtoFungible (patron:string executor:string id:string amount:decimal meta-data-chain:[object]))
    (defun ELITE|C_WipeSlimOrtoFungible (patron:string executor:string executee:string id:string nonce:integer amount:decimal))
    (defun ELITE|CC_WipeHeavyOrtoFungible (patron:string executor:string executee:string id:string))
    (defun ELITE|C_WipePureOrtoFungible (patron:string executor:string executee:string id:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces}))
    (defun ELITE|C_WipeCleanOrtoFungible (patron:string executor:string executee:string id:string nonces:[integer]))
    (defun ELITE|Cp_WipeSliceOrtoFungible (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces}))
    (defun ELITE|C_TransmitOrtoFungible (patron:string executor:string executee:string id:string nonces:[integer] amounts:[decimal] method:bool))
    (defun ELITE|C_TransferOrtoFungible (patron:string executor:string executee:string id:string nonces:[integer] method:bool))
    (defun ELITE|C_BulkTransferOrtoFungible (patron:string executor:string executee-lst:[string] id:string nonces-array:[[integer]] method:bool))
    ;;ELITE-AURYN VESTING FAMILY -- freeze/bless (DPTF) and vest/sleep/hibernate (DPOF).
    (defun ELITE|C_Freeze (patron:string executor:string freeze-output:string dptf:string amount:decimal))
    (defun ELITE|C_RepurposeFrozen (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string))
    (defun ELITE|C_RepurposeReserved (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string))
    (defun ELITE|C_Bless (patron:string executor:string bless-output:string dptf:string amount:decimal))
    (defun ELITE|C_RepurposeBlessed (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string))
    (defun ELITE|C_Vest (patron:string executor:string target-account:string dptf:string amount:decimal offset:integer seconds:integer milestones:integer))
    (defun ELITE|C_Unvest (patron:string executor:string dpof:string nonce:integer))
    (defun ELITE|C_RepurposeVested (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string))
    (defun ELITE|C_Sleep (patron:string executor:string target-account:string dptf:string amount:decimal seconds:integer))
    (defun ELITE|C_Merge (patron:string executor:string dpof:string nonces:[integer]))
    (defun ELITE|C_RepurposeMerge (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string))
    (defun ELITE|C_RepurposeSleeping (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string))
    (defun ELITE|C_Hibernate (patron:string executor:string target-account:string dptf:string amount:decimal dayz:integer))
    (defun ELITE|C_Awake (patron:string executor:string dpof:string nonce:integer))
    (defun ELITE|C_Slumber (patron:string executor:string dpof:string nonces:[integer]))
    (defun ELITE|C_RepurposeSlumber (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string))
    (defun ELITE|C_RepurposeHibernating (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string))
    ;;ELITE-AURYN AUTOSTAKE FAMILY -- pair-keyed, not id-keyed.
    (defun ELITE|C_KickStart (patron:string executor:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal))
    (defun ELITE|C_Reverse (patron:string executor:string id:string nonce:integer))
    (defun ELITE|C_VestedCoil (patron:string executor:string ats:string coil-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer))
    (defun ELITE|C_VestedCurl (patron:string executor:string ats1:string ats2:string curl-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer))
    (defun ELITE|C_Constrict (patron:string executor:string ats:string rt:string amount:decimal dayz:integer))
    (defun ELITE|C_Brumate (patron:string executor:string ats1:string ats2:string rt:string amount:decimal dayz:integer))
)
;;
(module TS02-C4 GOV
    @doc "TALOS Stage 2 Client Functiones Part 4 - the ELITE-AURYN orchestrator"

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements TalosStageTwo_ClientFourV2)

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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Mint patron executor id amount origin)
                )
                ;;TIER FIRST, THEN THE RESETTLE -- and the order is the whole correctness of it.
                ;;`DPTF::C_Mint` does NOT touch the elite row: `05_DPTF.pact` contains ONE
                ;;occurrence of the string "Elite" in the entire file, an unrelated dispo read.
                ;;So without this line `deb-pre-executor` is compared against itself and
                ;;`XI_ResettleIfDebMoved` is a TAUTOLOGY -- it answers "deb unchanged" on every
                ;;call, and the Elite TIER is left stale too. Minting Elite-Auryn then updated
                ;;neither tier nor scores on ANY path in the system, because the generic twin is
                ;;refused. Added 2026-12-25 under the owner's master rule.
                (ref-ELITE::XE_UpdateEliteSingle id executor)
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
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPTF::C_Burn patron executor id amount)
                )
                ;;TIER FIRST, THEN THE RESETTLE. See `ELITE|C_Mint` for why this line is not
                ;;optional: `DPTF::C_Burn` never writes the elite row either, so the resettle
                ;;below could not fire. THE BURN DIRECTION IS THE ONE THAT MATTERS MOST -- this
                ;;defun's own @doc says so -- because an un-resettled DROP leaves an account
                ;;earning ABOVE its entitlement. Added 2026-12-25.
                (ref-ELITE::XE_UpdateEliteSingle id executor)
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
                ;;TIER FIRST, THEN THE RESETTLE. THESE TWO LINES WERE THE OTHER WAY ROUND
                ;;until 2026-12-25, and both were individually correct -- the ORDER made the
                ;;resettle a tautology. `XI_ResettleIfDebMoved` compares the STORED `deb` row
                ;;before and after, so a resettle placed before the row is rewritten compares the
                ;;row against itself and can never fire. `ELITE|C_UpdateEliteAccount` below has
                ;;always had it this way round, which is the proof the inversion was accidental.
                ;;Checked mechanically against all resettle sites in this file: this and
                ;;`C_WipeSlim` were the only two.
                (ref-ELITE::XE_UpdateEliteSingle id executee)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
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
                ;;TIER FIRST, THEN THE RESETTLE -- see `ELITE|C_Wipe` above for why these two
                ;;lines were swapped on 2026-12-25 and why the old order could never fire.
                (ref-ELITE::XE_UpdateEliteSingle id executee)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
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
    (defun ELITE|C_UpdateEliteAccountSquared (patron:string sender:string receiver:string)
        @doc "The TWO-ACCOUNT repair door: recompute both konti's Elite tiers from their current \
            \ holdings, then resettle each. \
            \ \
            \ WHY IT HAD TO EXIST (added 2026-12-25). `DALOS|C_UpdateEliteAccountSquared` has \
            \ been live and PERMISSIONLESS since before V80 and rewrites BOTH accounts' `deb` \
            \ rows while resettling neither -- so the generic repair door for two accounts was \
            \ itself a way to make scores stale, which is precisely the harm the owner's master \
            \ rule exists to prevent. Its single-account sibling got a twin in V80 and this one \
            \ was missed; nothing in the tree could see the omission, because arity and names \
            \ were both fine. \
            \ \
            \ EXECUTORLESS, for the same reason the generic is (patron/executor canon 2.2): the \
            \ two accounts are SUBJECTS, not actors. Read the output as \"these accounts were \
            \ refreshed\", never as \"these accounts refreshed them\". \
            \ \
            \ TIER FIRST, THEN THE RESETTLES, and one `XE_UpdateElite` call covers both sides -- \
            \ it is the two-account form, so a second call would be a redundant rewrite rather \
            \ than a second update. The two `deb-pre` reads are taken BEFORE it, because after \
            \ it they would be the new values and every comparison below would be a tautology."
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last
                    ;;interaction, so no extra column is needed to remember it.
                    (deb-pre-sender:decimal (ref-DALOS::UR_Elite-DEB sender))
                    (deb-pre-receiver:decimal (ref-DALOS::UR_Elite-DEB receiver))
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                (ref-ELITE::XE_UpdateElite ea-id sender receiver)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::DALOS|URCi_UpdateEliteAccountSquared patron)
                )
                (XI_ResettleIfDebMoved sender deb-pre-sender)
                (XI_ResettleIfDebMoved receiver deb-pre-receiver)
                (format "Elite Account Data for {} and {} updated succesfully!" [(ref-I|OURONET::OI|UC_ShortAccount sender) (ref-I|OURONET::OI|UC_ShortAccount receiver)])
            )
        )
    )
    ;;<=========================================================================>
    ;;{5.7}  User [A/C] -- ELITE-AURYN ORTOFUNGIBLES -- the orchestrated half of the partition
    ;;
    ;;WHY THESE EXIST (owner, 2026-12-25): "take every and I mean every function from the true
    ;;and ortofungibles modules that has potential to move true and ortofungibles elite Auryin
    ;;variants and create its elite version in the TS02-C4 while disaalowing elite Auryin IDs in
    ;;its native variants (while enforcing elite Auryin IDs in the elite variants)."
    ;;
    ;;So `DPOF|C_TransferOrtoFungible` on TS01-C1 serves every NON-Elite ortofungible and refuses
    ;;an Elite one; these serve the Elite ones and refuse everything else. Exactly one door
    ;;accepts any given call, which makes choosing wrong a visible refusal rather than a silent
    ;;half-update.
    ;;
    ;;THE THREE ELITE-AURYN ORTOFUNGIBLE BUCKETS are vesting, sleeping and hibernation -- the
    ;;`V|`, `S|` and `H|` counterparts. `ELITE::URC_IzIdEA` covers all seven buckets, so one
    ;;`UEV_IzEliteAuryn` serves every door here regardless of which counterpart the id names.
    ;;
    ;;TIER FIRST, THEN THE RESETTLE, in every body below. `XI_ResettleIfDebMoved` compares the
    ;;STORED deb row before and after, so a resettle placed before the tier is rewritten compares
    ;;the row against itself and can never fire -- the defect that shipped twice in V80's own
    ;;wipes. Read any body here as the canonical order.
    ;;<=========================================================================>
    (defun ELITE|C_AddQuantityOrtoFungible (patron:string executor:string id:string nonce:integer amount:decimal)
        @doc "Elite-Auryn ortofungible quantity increase, then the holder resettled. ONE OF THE \
            \ THREE doors whose generic twin updates NO tier at all -- `DPOF|C_AddQuantity`, \
            \ `C_Burn` and `C_Mint` on TS01-C1 carry no `XE_UpdateElite` leg, so for these three \
            \ the tier line below is not a reordering but the only one that has ever existed."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_AddQuantity patron executor id nonce amount)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executor)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully increased Elite-Auryn DPOF {} nonce {} quantity on Account {} by {}" [id nonce sa amount])
            )
        )
    )
    (defun ELITE|C_BurnOrtoFungible (patron:string executor:string id:string nonce:integer amount:decimal)
        @doc "Elite-Auryn ortofungible burn, then the burner resettled. THE DIRECTION THAT MATTERS \
            \ MOST: a burn can only LOWER a tier, and an un-resettled drop leaves an account \
            \ earning ABOVE its entitlement."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Burn patron executor id nonce amount)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executor)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully burned {} Units of Elite-Auryn DPOF {} Nonce {} on Account {}" [amount id nonce sa])
            )
        )
    )
    (defun ELITE|C_MintOrtoFungible (patron:string executor:string id:string amount:decimal meta-data-chain:[object])
        @doc "Elite-Auryn ortofungible mint, then the minter resettled -- a mint raises their own \
            \ total."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Mint patron executor id amount meta-data-chain)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executor)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully minted {} Elite-Auryn {} on Account {}" [amount id sa])
            )
        )
    )
    (defun ELITE|C_WipeSlimOrtoFungible (patron:string executor:string executee:string id:string nonce:integer amount:decimal)
        @doc "Elite-Auryn ortofungible partial wipe, then the WIPED account resettled. The wiper's \
            \ own total is untouched."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_WipeSlim patron executor executee id nonce amount)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executee)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfully wiped {} of Elite-Auryn DPOF {} nonce {} from account {}" [amount id nonce se])
            )
        )
    )
    (defun ELITE|CC_WipeHeavyOrtoFungible (patron:string executor:string executee:string id:string)
        @doc "Elite-Auryn ortofungible heavy wipe, then the wiped account resettled. DOUBLED `CC_` \
            \ IS CARRIED ACROSS DELIBERATELY: the generic is heavy, the orchestration adds a \
            \ bounded leg and removes no scan, so the cost class is unchanged -- and the prefix IS \
            \ the contract."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::CC_WipeHeavy patron executor executee id)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executee)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfully heavy-wiped all Elite-Auryn DPOF {} from account {}" [id se])
            )
        )
    )
    (defun ELITE|C_WipePureOrtoFungible (patron:string executor:string executee:string id:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces})
        @doc "Elite-Auryn ortofungible pure wipe, then the wiped account resettled."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_WipePure patron executor executee id removable-nonces-obj)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executee)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfully pure-wiped Elite-Auryn DPOF {} from account {}" [id se])
            )
        )
    )
    (defun ELITE|C_WipeCleanOrtoFungible (patron:string executor:string executee:string id:string nonces:[integer])
        @doc "Elite-Auryn ortofungible clean wipe, then the wiped account resettled."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_WipeClean patron executor executee id nonces)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executee)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfully clean-wiped Elite-Auryn DPOF {} nonces {} from account {}" [id nonces se])
            )
        )
    )
    (defun ELITE|Cp_WipeSliceOrtoFungible (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces})
        @doc "Elite-Auryn ortofungible slice wipe, then the wiped account resettled. `Cp_` IS \
            \ CARRIED ACROSS: this is a FED-SLICE recipe -- it takes an explicit slice object, so \
            \ it is order-independent and parallel-safe, and the resettle below is idempotent per \
            \ account, which is what keeps firing N slices at once sound."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-account:decimal (ref-DALOS::UR_Elite-DEB account))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::Cp_WipeSlice id account removable-nonces-obj)
                )
                (ref-ELITE::XE_UpdateEliteSingle id account)
                (XI_ResettleIfDebMoved account deb-pre-account)
                (format "Succesfully slice-wiped Elite-Auryn DPOF {} from account {}" [id sa])
            )
        )
    )
    (defun ELITE|C_TransmitOrtoFungible (patron:string executor:string executee:string id:string nonces:[integer] amounts:[decimal] method:bool)
        @doc "Elite-Auryn ortofungible transmit (partial nonce amounts), then BOTH accounts \
            \ resettled if their tier moved."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sx:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Transmit patron executor executee id nonces amounts method)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executor)
                (ref-ELITE::XE_UpdateEliteSingle id executee)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfuly transmited Elite-Auryn DPOF {} nonces {} from {} to {}" [id nonces sx se])
            )
        )
    )
    (defun ELITE|C_TransferOrtoFungible (patron:string executor:string executee:string id:string nonces:[integer] method:bool)
        @doc "Elite-Auryn ortofungible whole-nonce transfer, then BOTH accounts resettled if their \
            \ tier moved. THE OWNER'S OWN EXAMPLE of the partition: the generic `DPOF|C_Transfer` \
            \ serves every non-Elite ortofungible and refuses an Elite one; this serves the \
            \ vesting, sleeping and hibernation counterparts of Elite-Auryn and refuses everything \
            \ else."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-executee:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sx:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (se:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_Transfer patron executor executee id nonces method)
                )
                (ref-ELITE::XE_UpdateEliteSingle id executor)
                (ref-ELITE::XE_UpdateEliteSingle id executee)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved executee deb-pre-executee)
                (format "Succesfuly transfered Elite-Auryn DPOF {} nonces {} from {} to {}" [id nonces sx se])
            )
        )
    )

    (defun ELITE|C_BulkTransferOrtoFungible (patron:string executor:string executee-lst:[string] id:string nonces-array:[[integer]] method:bool)
        @doc "Elite-Auryn ortofungible bulk transfer, then the sender and EVERY receiver \
            \ resettled. PER-ACCOUNT AND PAIRED: a bulk transfer can cross a tier for one \
            \ receiver and not another, so a single flag would resettle all of them or none. \
            \ `distinct` because a list naming one account twice must not pay for the leg twice."
        (UEV_IzEliteAuryn id)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (touched:[string] (distinct (+ executee-lst [executor])))
                    (debs-pre:[decimal]
                        (map (lambda (a:string) (ref-DALOS::UR_Elite-DEB a)) touched))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DPOF::C_BulkTransfer patron executor executee-lst id nonces-array method)
                )
                ;;TIER FOR EVERY TOUCHED ACCOUNT, THEN THE PAIRED RESETTLES. `XE_UpdateEliteSingle`
                ;;recomputes from the whole seven-bucket total and is idempotent, so mapping it
                ;;over `touched` is both simpler and stricter than the generic's indexed
                ;;`XE_UpdateElite id executor (at idx executee-lst)` -- that form refreshes the
                ;;sender once per receiver, this one refreshes each account exactly once.
                (map (lambda (a:string) (ref-ELITE::XE_UpdateEliteSingle id a)) touched)
                (zip (lambda (acct:string d:decimal) (XI_ResettleIfDebMoved acct d))
                    touched debs-pre)
                (format "Succesfully bulk-transfered Elite-Auryn DPOF {} from {} to {} Receivers" [id sa-s (length executee-lst)])
            )
        )
    )
    ;;<=========================================================================>
    ;;{5.7}  User [A/C] -- ELITE-AURYN VESTING FAMILY
    ;;
    ;;THESE FIX A WRONG TIER, NOT MERELY A STALE SCORE, and that is why they matter more than
    ;;their count suggests. `11_VST.pact` contains ZERO Elite references: the tier is only ever
    ;;recomputed as a SIDE EFFECT of a `TFT::C_*` leg inside the core op. So whenever a DPOF leg
    ;;lands AFTER the TFT leg, the stored tier is derived from an INTERMEDIATE balance and never
    ;;corrected. `VST::C_Vest` is the clearest case -- leg 2 moves the native out, writing the
    ;;tier at the instant the account has given up `ea` and not yet received `vea`; leg 3 hands
    ;;over the vested token with no tier leg at all. A SELF-VEST is net zero under the owner's
    ;;rule -- no update owed -- and the old code performed a WRONG one, understated by the full
    ;;amount. `C_Unvest` is the mirror and OVERSTATES, which is an account earning above its
    ;;entitlement: the direction the owner's ruling names first.
    ;;
    ;;THE WRAPPER FIXES IT WITHOUT TOUCHING VST, which is the point of the shape. Every tier call
    ;;below runs AFTER the whole core op has completed, so it recomputes from the FINAL state and
    ;;the mid-sequence error is corrected on the way out. Fixing it where it lives would mean VST
    ;;calling `ELITE::XE_UpdateElite*` -- which is `P|UEV_IMC`-gated, so it would need a NEW IMP
    ;;registration, and a registration deployed but never CALLED is exactly what left every
    ;;`ELITE|C_*` door aborting with "None of the guards passed" after V80. It would also put
    ;;Elite knowledge in a module that has none.
    ;;
    ;;TIER FIRST, THEN THE RESETTLE, in every body. `XI_ResettleIfDebMoved` compares the STORED
    ;;deb row before and after, so the reverse order is a tautology that can never fire.
    ;;
    ;;THREE VST DOORS ARE DELIBERATELY ABSENT: `C_Reserve` and `C_Unreserve` take no destination
    ;;parameter at all -- always the executor -- so they move value between two buckets of ONE
    ;;account and net to zero inside the seven-bucket sum; and `C_Unsleep` is self-only with its
    ;;DPOF debit already ahead of its TFT credit, so its single tier recompute already sees the
    ;;final state. Those are exemptions by ARITHMETIC, not by judgement.
    ;;<=========================================================================>
    (defun ELITE|C_Freeze (patron:string executor:string freeze-output:string dptf:string amount:decimal)
        @doc "Elite-Auryn freeze, then BOTH sides resettled if their tier moved. THE OWNER'S OWN \
            \ EXAMPLE of the distinction: freezing to YOURSELF moves `ea` to `fea` on one account \
            \ and nets to zero inside the seven-bucket total, so nothing is owed; freezing to a \
            \ DESTINATION changes two totals. This door covers both, and `XI_ResettleIfDebMoved` \
            \ collapses the self case to one decimal comparison and no write."
        (UEV_IzEliteAuryn dptf)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-output:decimal (ref-DALOS::UR_Elite-DEB freeze-output))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-output:string (ref-I|OURONET::OI|UC_ShortAccount freeze-output))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Freeze patron executor freeze-output dptf amount)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dptf executor)
                (ref-ELITE::XE_UpdateEliteSingle dptf freeze-output)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved freeze-output deb-pre-output)
                (format "Succesfully froze {} Elite-Auryn {} from {} to {}" [amount dptf s-executor s-output])
            )
        )
    )
    (defun ELITE|C_RepurposeFrozen (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string)
        @doc "Elite-Auryn frozen repurpose, then both accounts resettled. THE SOURCE WAS NEVER \
            \ EVEN RE-TIERED before this: `XI_RepurposeTrueFungible` wipes via `DPTF::C_Wipe`, \
            \ which carries no tier leg of its own, and only the DESTINATION got a \
            \ `TFT::C_Transfer`. So `executee` kept the tier of a balance it no longer held."
        (UEV_IzEliteAuryn dptf-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeFrozen patron executor executee dptf-to-repurpose repurpose-to)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dptf-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dptf-to-repurpose repurpose-to)
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed frozen Elite-Auryn {} from {} to {}" [dptf-to-repurpose s-from s-to])
            )
        )
    )
    (defun ELITE|C_RepurposeReserved (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string)
        @doc "Elite-Auryn reserved repurpose, then both accounts resettled. Same shape and same \
            \ prior defect as the frozen form above."
        (UEV_IzEliteAuryn dptf-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeReserved patron executor executee dptf-to-repurpose repurpose-to)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dptf-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dptf-to-repurpose repurpose-to)
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed reserved Elite-Auryn {} from {} to {}" [dptf-to-repurpose s-from s-to])
            )
        )
    )
    (defun ELITE|C_Bless (patron:string executor:string bless-output:string dptf:string amount:decimal)
        @doc "Elite-Auryn blessing, then both sides resettled. BLESSING IS NET-ZERO TO THE BLESSER \
            \ and that only became true on 2026-12-25, when the blessed bucket was added to \
            \ `URC_EliteAurynzSupply` as its seventh term. Before that the native left for \
            \ `VST|SC_NAME` -- a smart account with no deb -- and the `B|` sibling arriving back \
            \ was counted by nothing, so the stored total read 900 of 1000 and the DEB FELL WITH \
            \ IT. Blessing to a DESTINATION does change two totals, which is why this door exists \
            \ at all."
        (UEV_IzEliteAuryn dptf)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-output:decimal (ref-DALOS::UR_Elite-DEB bless-output))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-output:string (ref-I|OURONET::OI|UC_ShortAccount bless-output))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Bless patron executor bless-output dptf amount)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dptf executor)
                (ref-ELITE::XE_UpdateEliteSingle dptf bless-output)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved bless-output deb-pre-output)
                (format "Succesfully blessed {} Elite-Auryn {} from {} to {}" [amount dptf s-executor s-output])
            )
        )
    )
    (defun ELITE|C_RepurposeBlessed (patron:string executor:string executee:string dptf-to-repurpose:string repurpose-to:string)
        @doc "Elite-Auryn blessed repurpose, then both accounts resettled. THIS DOOR WAS \
            \ CLASSIFIED EXEMPT AND THE CLASSIFICATION WAS WRONG -- on the reasoning that blessed \
            \ was not part of the total, which was itself the bug. Once blessed counts, moving it \
            \ between two accounts changes two real totals. The incomplete sum had been read as \
            \ the specification."
        (UEV_IzEliteAuryn dptf-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeBlessed patron executor executee dptf-to-repurpose repurpose-to)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dptf-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dptf-to-repurpose repurpose-to)
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed blessed Elite-Auryn {} from {} to {}" [dptf-to-repurpose s-from s-to])
            )
        )
    )
    (defun ELITE|C_Vest (patron:string executor:string target-account:string dptf:string amount:decimal offset:integer seconds:integer milestones:integer)
        @doc "Elite-Auryn vesting, then the vester and the TARGET resettled. THE CANONICAL \
            \ WRONG-TIER CASE -- see the section header. The target was previously never re-tiered \
            \ at all, and the vester's own tier was written mid-sequence from a balance it held \
            \ for one leg."
        (UEV_IzEliteAuryn dptf)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-target:decimal (ref-DALOS::UR_Elite-DEB target-account))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-target:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Vest patron executor target-account dptf amount offset seconds milestones)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dptf executor)
                (ref-ELITE::XE_UpdateEliteSingle dptf target-account)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved target-account deb-pre-target)
                (format "Succesfully vested {} Elite-Auryn {} from {} to {}" [amount dptf s-executor s-target])
            )
        )
    )
    (defun ELITE|C_Unvest (patron:string executor:string dpof:string nonce:integer)
        @doc "Elite-Auryn unvesting, then the holder resettled. NET-ZERO AND STILL WRONG BEFORE \
            \ THIS: the TFT credit landed while the vested nonce was still held, so the stored \
            \ tier was OVERSTATED -- an account earning above its entitlement, which is the \
            \ direction the owner's ruling names first. The rule says no update is owed here; the \
            \ old code performed a wrong one."
        (UEV_IzEliteAuryn dpof)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Unvest patron executor dpof nonce)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dpof executor)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully unvested Elite-Auryn {} nonce {} on {}" [dpof nonce s-executor])
            )
        )
    )
    (defun ELITE|C_RepurposeVested (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string)
        @doc "Elite-Auryn vested repurpose, then both accounts resettled. \
            \ `XI_RepurposeOrtoFungible` wipes and re-mints with RAW DPOF calls and carries NO \
            \ tier leg on either side, so before this neither account was re-tiered."
        (UEV_IzEliteAuryn dpof-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeVested patron executor executee dpof-to-repurpose nonce repurpose-to)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose repurpose-to)
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed vested Elite-Auryn {} nonce {} from {} to {}" [dpof-to-repurpose nonce s-from s-to])
            )
        )
    )
    (defun ELITE|C_Sleep (patron:string executor:string target-account:string dptf:string amount:decimal seconds:integer)
        @doc "Elite-Auryn sleeping, then the sleeper and the TARGET resettled. Same mid-sequence \
            \ wrong tier as `C_Vest`."
        (UEV_IzEliteAuryn dptf)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-target:decimal (ref-DALOS::UR_Elite-DEB target-account))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-target:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Sleep patron executor target-account dptf amount seconds)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dptf executor)
                (ref-ELITE::XE_UpdateEliteSingle dptf target-account)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved target-account deb-pre-target)
                (format "Succesfully slept {} Elite-Auryn {} from {} to {}" [amount dptf s-executor s-target])
            )
        )
    )
    (defun ELITE|C_Merge (patron:string executor:string dpof:string nonces:[integer])
        @doc "Elite-Auryn nonce merge, then the holder resettled. Net-zero, and wrong before this \
            \ for the same reason as `C_Unvest`: `XIv_MergeNonces` wipes, credits via TFT, then \
            \ re-mints the locked remainder with no further recompute -- understated by the locked \
            \ amount."
        (UEV_IzEliteAuryn dpof)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Merge patron executor dpof nonces)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dpof executor)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully merged Elite-Auryn {} nonces {} on {}" [dpof nonces s-executor])
            )
        )
    )
    (defun ELITE|C_RepurposeMerge (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string)
        @doc "Elite-Auryn merge repurpose, then both accounts resettled."
        (UEV_IzEliteAuryn dpof-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeMerge patron executor executee dpof-to-repurpose nonces repurpose-to)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose repurpose-to)
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed merged Elite-Auryn {} nonces {} from {} to {}" [dpof-to-repurpose nonces s-from s-to])
            )
        )
    )
    (defun ELITE|C_RepurposeSleeping (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string)
        @doc "Elite-Auryn sleeping repurpose, then both accounts resettled. No tier leg existed on \
            \ either side before this."
        (UEV_IzEliteAuryn dpof-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeSleeping patron executor executee dpof-to-repurpose nonce repurpose-to)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose repurpose-to)
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed sleeping Elite-Auryn {} nonce {} from {} to {}" [dpof-to-repurpose nonce s-from s-to])
            )
        )
    )
    (defun ELITE|C_Hibernate (patron:string executor:string target-account:string dptf:string amount:decimal dayz:integer)
        @doc "Elite-Auryn hibernation, then the hibernator and the TARGET resettled. Same \
            \ mid-sequence wrong tier as `C_Vest`."
        (UEV_IzEliteAuryn dptf)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-target:decimal (ref-DALOS::UR_Elite-DEB target-account))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    (s-target:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Hibernate patron executor target-account dptf amount dayz)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dptf executor)
                (ref-ELITE::XE_UpdateEliteSingle dptf target-account)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved target-account deb-pre-target)
                (format "Succesfully hibernated {} Elite-Auryn {} from {} to {} for {} dayz" [amount dptf s-executor s-target dayz])
            )
        )
    )
    (defun ELITE|C_Awake (patron:string executor:string dpof:string nonce:integer)
        @doc "Elite-Auryn awakening, then the holder resettled. NOT NET-ZERO, unlike the other \
            \ reversals: the hibernating fee is BURNED at `VST|SC_NAME`, so the account's total \
            \ drops by the fee even though the operation reads as a round trip."
        (UEV_IzEliteAuryn dpof)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Awake patron executor dpof nonce)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dpof executor)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully awoke Elite-Auryn {} nonce {} on {}" [dpof nonce s-executor])
            )
        )
    )
    (defun ELITE|C_Slumber (patron:string executor:string dpof:string nonces:[integer])
        @doc "Elite-Auryn slumber merge, then the holder resettled. Same shape as `C_Merge`."
        (UEV_IzEliteAuryn dpof)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-executor:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Slumber patron executor dpof nonces)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dpof executor)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully slumbered Elite-Auryn {} nonces {} on {}" [dpof nonces s-executor])
            )
        )
    )
    (defun ELITE|C_RepurposeSlumber (patron:string executor:string executee:string dpof-to-repurpose:string nonces:[integer] repurpose-to:string)
        @doc "Elite-Auryn slumber repurpose, then both accounts resettled."
        (UEV_IzEliteAuryn dpof-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeSlumber patron executor executee dpof-to-repurpose nonces repurpose-to)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose repurpose-to)
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed slumbered Elite-Auryn {} nonces {} from {} to {}" [dpof-to-repurpose nonces s-from s-to])
            )
        )
    )
    (defun ELITE|C_RepurposeHibernating (patron:string executor:string executee:string dpof-to-repurpose:string nonce:integer repurpose-to:string)
        @doc "Elite-Auryn hibernating repurpose, then both accounts resettled. No tier leg existed \
            \ on either side before this."
        (UEV_IzEliteAuryn dpof-to-repurpose)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-from:decimal (ref-DALOS::UR_Elite-DEB executee))
                    (deb-pre-to:decimal (ref-DALOS::UR_Elite-DEB repurpose-to))
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-VST:module{VestingV5} VST)
                    (ref-ELITE:module{EliteV3} ELITE)
                    (s-from:string (ref-I|OURONET::OI|UC_ShortAccount executee))
                    (s-to:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_RepurposeHibernating patron executor executee dpof-to-repurpose nonce repurpose-to)
                )
                ;;AFTER the core op, so this reads the FINAL state -- see the header.
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose executee)
                (ref-ELITE::XE_UpdateEliteSingle dpof-to-repurpose repurpose-to)
                (XI_ResettleIfDebMoved executee deb-pre-from)
                (XI_ResettleIfDebMoved repurpose-to deb-pre-to)
                (format "Succesfully repurposed hibernating Elite-Auryn {} nonce {} from {} to {}" [dpof-to-repurpose nonce s-from s-to])
            )
        )
    )
    ;;<=========================================================================>
    ;;{5.7}  User [A/C] -- ELITE-AURYN AUTOSTAKE FAMILY (pair-keyed)
    ;;
    ;;THESE KEY ON THE PAIR, NOT ON AN ARGUMENT, and that is the whole reason they were missed.
    ;;An autostake call names a PAIR; the Elite exposure is the pair's COLD REWARD-BEARING TOKEN,
    ;;which on `EliteAuryndex-O136CBn22ncY` IS `ELITEAURYN` and which the user never types. So
    ;;`UEV_IzEliteAuryn` on any argument reads FALSE on every call here, and the dual guard is
    ;;`UEV_AnyEliteRbt` over the named pairs instead.
    ;;
    ;;TWO OF THE SIX WERE FOUND ONLY BY TRACING TO THE SUPPLY WRITE. `C_KickStart`
    ;;(`10_ATSU.pact:1486`) and `C_Reverse` (`:2301`) each credit the cold rbt out of
    ;;`ATS|SC_NAME` -- a smart account carrying no deb -- into a REAL account, with the
    ;;offsetting debit being either the pair's reward token or a hot DPOF that
    ;;`ATS|C>ADD-HOT-RBT` structurally bars from ever being Elite-class. So each leaves the
    ;;account holding a strictly LARGER Elite total. `C_Reverse` is the exact INVERSE of
    ;;`C_HotRecovery`, guarded since V80 under the identical precondition: the outflow was
    ;;guarded and the inflow was not.
    ;;
    ;;THE OTHER SIX ATS DOORS ARE EXEMPT BY INVARIANT, not by measurement. `C_Cull`, `C_Syphon`,
    ;;`C_Fuel`, `C_WithdrawRoyalties`, `CC_RemoveSecondary` and `C_Redeem` move only
    ;;REWARD-token-role ids, and `ATS|C>ADD-REWARD-TOKEN` / `UEV_IssueData` now REFUSE an
    ;;Elite-class reward token outright. Before that refusal, "Elite-Auryn is a reward token
    ;;nowhere" was a fact about today's chain, and one `ATS|C_AddSecondary` would have made all
    ;;six Elite-moving at once with no guard in the family to catch it.
    ;;
    ;;TIER FIRST, THEN THE RESETTLE, and both AFTER the core op so they read the final state.
    ;;<=========================================================================>
    (defun ELITE|C_KickStart (patron:string executor:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        @doc "Elite-Auryn autostake kickstart, then the kickstarter resettled. `10_ATSU.pact:1486` \
            \ credits the pair's cold reward-bearing token out of `ATS|SC_NAME` into the \
            \ kickstarter, while the offsetting debit at :1471 is the pair's REWARD token -- so \
            \ the Elite credit is unoffset and the account ends strictly larger. Reachable once \
            \ `URC_Index` returns -1.0 after a full unwind, or on any second pair issued with \
            \ Elite-Auryn as its reward-bearing token."
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_KickStart patron executor ats rt-amounts rbt-request-amount)
                )
                ;;AFTER the core op, so these read the FINAL state.
                (ref-ELITE::XE_UpdateEliteSingle ea-id executor)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully kickstarted Elite-Auryn ATS-Pair {} requesting {} RBT" [ats rbt-request-amount])
            )
        )
    )
    (defun ELITE|C_Reverse (patron:string executor:string id:string nonce:integer)
        @doc "Elite-Auryn hot-RBT reversal, then the holder resettled. THE EXACT INVERSE OF \
            \ `ELITE|C_HotRecovery`: `10_ATSU.pact:2301` credits the COLD rbt into the executor, \
            \ and the hot DPOF debited cannot itself be Elite-class because `ATS|C>ADD-HOT-RBT` \
            \ bars the `V|`/`Z|`/`H|` prefixes -- precisely the Elite ortofungible set. So the \
            \ Elite credit is unoffset. The pair is DERIVED from the id, because this door takes a \
            \ hot-RBT id and not an `ats`."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                ;;THE GUARD SITS INSIDE THE `let`, because this door takes a hot-RBT `id` and not
                ;;an `ats`, so the pair must be DERIVED before it can be tested -- `ref-DPOF` is
                ;;bound above. Placing it before `with-capability`, where every other door in this
                ;;family carries it, would reference an unbound modref and not compile. The
                ;;generic `ATS|C_Reverse` has it in the same position for the same reason.
                (UEV_AnyEliteRbt [(ref-DPOF::UR_RewardBearingToken id)])
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ATSU::C_Recover patron executor id nonce)
                )
                ;;AFTER the core op, so these read the FINAL state.
                (ref-ELITE::XE_UpdateEliteSingle ea-id executor)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully reversed Elite-Auryn hot-RBT {} nonce {}" [id nonce])
            )
        )
    )
    (defun ELITE|C_VestedCoil (patron:string executor:string ats:string coil-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer)
        @doc "Elite-Auryn vested coil, then the coiler and the TARGET resettled. TWO ELITE TOTALS \
            \ MOVE: the coil mints the cold rbt to the executor and the vest hands it to \
            \ `target-account` as the `V|` counterpart. This composition is replicated here rather \
            \ than delegated, because a Talos module calling another Talos module is not a shape \
            \ this design has."
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-target:decimal (ref-DALOS::UR_Elite-DEB target-account))
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-VST:module{VestingV5} VST)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                    (coil-data:object{AutostakeV4.CoilData}
                        (ref-ATS::URC_RewardBearingTokenAmounts ats coil-token amount)
                    )
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (s-target:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                    (c-rbt:string (at "rbt-id" coil-data))
                    (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (ref-ATSU::C_Coil patron executor ats coil-token amount)
                            (ref-VST::C_Vest patron executor target-account c-rbt c-rbt-amount offset duration milestones)
                        ]
                        []
                    )
                )
                ;;AFTER the core op, so these read the FINAL state.
                (ref-ELITE::XE_UpdateEliteSingle ea-id executor)
                (ref-ELITE::XE_UpdateEliteSingle ea-id target-account)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved target-account deb-pre-target)
                (format "Succesfully coiled {} {} on Elite ATS-Pair {} vesting {} to {}" [amount coil-token ats c-rbt-amount s-target])
            )
        )
    )
    (defun ELITE|C_VestedCurl (patron:string executor:string ats1:string ats2:string curl-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer)
        @doc "Elite-Auryn vested curl, then the curler and the TARGET resettled. ONE ELITE PAIR \
            \ ANYWHERE sends the whole call here -- `UEV_AnyEliteRbt` tests both `ats1` and \
            \ `ats2`, exactly as the generic refusal does."
        (UEV_AnyEliteRbt [ats1 ats2])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (deb-pre-target:decimal (ref-DALOS::UR_Elite-DEB target-account))
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-VST:module{VestingV5} VST)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                    (coil1-data:object{AutostakeV4.CoilData}
                        (ref-ATS::URC_RewardBearingTokenAmounts ats1 curl-token amount)
                    )
                    (coil2-data:object{AutostakeV4.CoilData}
                        (ref-ATS::URC_RewardBearingTokenAmounts ats2 (at "rbt-id" coil1-data) (at "rbt-amount" coil1-data))
                    )
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (s-target:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
                    (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (ref-ATSU::C_Curl patron executor ats1 ats2 curl-token amount)
                            (ref-VST::C_Vest patron executor target-account (at "rbt-id" coil2-data) c-rbt2-amount offset duration milestones)
                        ]
                        []
                    )
                )
                ;;AFTER the core op, so these read the FINAL state.
                (ref-ELITE::XE_UpdateEliteSingle ea-id executor)
                (ref-ELITE::XE_UpdateEliteSingle ea-id target-account)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (XI_ResettleIfDebMoved target-account deb-pre-target)
                (format "Succesfully curled {} {} on Elite ATS-Pairs {} and {} vesting {} to {}" [amount curl-token ats1 ats2 c-rbt2-amount s-target])
            )
        )
    )
    (defun ELITE|C_Constrict (patron:string executor:string ats:string rt:string amount:decimal dayz:integer)
        @doc "Elite-Auryn constriction, then the holder resettled. The nested `C_Hibernate` \
            \ credits the hibernation counterpart with no tier leg of its own -- the `TFT` leg in \
            \ that tree debits the pair's REWARD token, not the rbt, so nothing in the core \
            \ refreshes this account."
        (UEV_AnyEliteRbt [ats])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ref-VST:module{VestingV5} VST)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Constrict patron executor ats rt amount dayz)
                )
                ;;AFTER the core op, so these read the FINAL state.
                (ref-ELITE::XE_UpdateEliteSingle ea-id executor)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully constricted {} {} on Elite ATS-Pair {} for {} dayz" [amount rt ats dayz])
            )
        )
    )
    (defun ELITE|C_Brumate (patron:string executor:string ats1:string ats2:string rt:string amount:decimal dayz:integer)
        @doc "Elite-Auryn brumation, then the holder resettled. The two-pair form of \
            \ `C_Constrict`, with the same missing tier leg in its nested hibernate."
        (UEV_AnyEliteRbt [ats1 ats2])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    ;;READ BEFORE THE MOVE -- the stored `deb` IS the deb at last interaction.
                    (deb-pre-executor:decimal (ref-DALOS::UR_Elite-DEB executor))
                    (ref-ELITE:module{EliteV3} ELITE)
                    (ref-VST:module{VestingV5} VST)
                    (ea-id:string (ref-DALOS::UR_EliteAurynID))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VST::C_Brumate patron executor ats1 ats2 rt amount dayz)
                )
                ;;AFTER the core op, so these read the FINAL state.
                (ref-ELITE::XE_UpdateEliteSingle ea-id executor)
                (XI_ResettleIfDebMoved executor deb-pre-executor)
                (format "Succesfully brumated {} {} on Elite ATS-Pairs {} and {} for {} dayz" [amount rt ats1 ats2 dayz])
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
