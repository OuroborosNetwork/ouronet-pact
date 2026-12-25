;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_01/0_Interfaces/02_Core.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface EliteV3
    @doc "Exposes Elite Account Related Functions"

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
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;  [URC]
    ;;
    (defun UR_OrchestrationLive:bool ())
    (defun URC_EliteAurynzSupply (account:string))
    (defun URC_DebWouldMove:bool (account:string delta:decimal))
    (defun URC_IzIdEA:bool (id:string))
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;
    ;;  [X]
    ;;
    (defun XE_UpdateEliteSingle (id:string account:string))
    (defun XE_UpdateElite (id:string sender:string receiver:string))
    ;;{5.7}  User [A/C]
    (defun A_SetOrchestrationLive:string (live:bool))
)
;;
(module ELITE GOV
    @doc "ELITE — the Elite-account helper core, implementing EliteV3. It holds no domain \
        \ tables of its own, instead providing Elite-Aurynz supply reads (summing the \
        \ Elite-Auryn token plus its frozen/reserved/vesting/sleeping counterparts) and \
        \ XE_UpdateElite entrypoints that recompute an account's Elite tier when Elite-Auryn \
        \ balances move. Other modules call it on transfers/mints to keep Elite tiers \
        \ current."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements EliteV3)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_ELITE                              (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|ELITE_ADMIN)))
    (defcap GOV|ELITE_ADMIN ()                          (enforce-guard GOV|MD_ELITE))
    ;;{G5}  functions
    ;;#56L fix: removed GOV|ELITE_ADMIN-CALLER (defcap) and GOV|CollectiblesKey (defun,
    ;;referencing an unrelated "dpdc-keyset") - two vestigial boilerplate items copied from the
    ;;module sample template, confirmed zero references anywhere in the repo (including from
    ;;other modules via ref-ELITE::). No functional change.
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
    (defcap P|ELITE|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|ELITE|CALLER))
        (compose-capability (SECURE))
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
        (with-capability (GOV|ELITE_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|ELITE_ADMIN)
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
        (with-capability (GOV|ELITE_ADMIN)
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
        (with-capability (GOV|ELITE_ADMIN)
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
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (mg:guard (create-capability-guard (P|ELITE|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    (defconst ELITE|ORCHESTRATION:string                "orchestration")
    ;;{3.2}  schemas
    (defschema ELITE|Orchestration
        @doc "Key = the single row `orchestration`. ONE BOOLEAN, and it is a DEPLOY-ORDER switch \
            \ rather than a feature flag. \
            \ \
            \ WHAT IT GATES. While it is true, TS01-C1's generic true-fungible client ops REFUSE \
            \ an Elite-Auryn id and name TS02-C4 instead -- the orchestrator that runs the same \
            \ operation and then recomputes the affected scores. While it is false they accept it, \
            \ exactly as they always did. \
            \ \
            \ WHY IT IS NOT AN UNCONDITIONAL GUARD. TS01-C1 is Stage 1 and TS02-C4 is Stage 2, so \
            \ in any deploy round the guard necessarily lands BEFORE its replacement exists. An \
            \ unconditional refusal would therefore make every Elite-Auryn movement impossible for \
            \ the length of the round -- including the ones the round's own init performs. It \
            \ would also brick every Stage-1-only REPL fixture, which is how this was found: the \
            \ first cut was unconditional and nineteen suites went BROKEN on seeding transfers \
            \ that happen before any score exists to protect. \
            \ \
            \ DEFAULTS FALSE, AND THAT IS THE SAFE DIRECTION HERE -- not because an open door is \
            \ safe, but because the closed door is only CORRECT once the replacement is reachable. \
            \ The V80 round sets it true in its final init step, after TS02-C4 has landed."
        live:bool)
    ;;{3.3}  tables
    (deftable ELITE|T|Orchestration:{ELITE|Orchestration})

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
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
    ;;
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;  [UR]
    ;;
    (defun UR_OrchestrationLive:bool ()
        @doc "True once TS02-C4 owns every client path that can change an account's Elite-Auryn \
            \ total. Read by TS01-C1's UEV_IzNotEliteAuryn, which refuses an Elite id only while \
            \ this is true -- see ELITE|Orchestration for why the guard is conditional at all. \
            \ \
            \ `with-default-read` and not `read`: the row does not exist until the switch is \
            \ first thrown, and an absent row must answer FALSE rather than abort. A bare `read` \
            \ here would make every true-fungible transfer in the system die on a missing row \
            \ the moment this module shipped."
        (with-default-read ELITE|T|Orchestration ELITE|ORCHESTRATION
            {"live" : false}
            {"live" := l}
            l
        )
    )
    ;;
    (defun URC_EliteAurynzSupply (account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
            )
            (if (!= ea-id BAR)
                (let
                    (
                        (ea-supply:decimal (ref-DPTF::UR_AccountSupply ea-id account))
                        (fea:string (ref-DPTF::UR_Frozen ea-id))
                        (rea:string (ref-DPTF::UR_Reservation ea-id))
                        (vea:string (ref-DPTF::UR_Vesting ea-id))
                        (sea:string (ref-DPTF::UR_Sleeping ea-id))
                        (hea:string (ref-DPTF::UR_Hibernation ea-id))
                        ;;BLESSED IS THE SEVENTH BUCKET, added 2026-12-25 on an owner ruling, and
                        ;;its absence was a WRONG TOTAL rather than a missing feature:
                        ;;  "Account holds 1000 elite auryn, blesses 100. Would have 900 native
                        ;;   and 100 blessed. Still 1000 total. What needs updated is that total
                        ;;   elite auryn also counts the blessed amount."
                        ;;`VST::C_Bless` sends the native to VST|SC_NAME -- a SMART account, which
                        ;;carries no deb -- and mints `B|` to the blesser. So without this term the
                        ;;stored total read 900 of 1000 and the DEB FELL WITH IT, on a
                        ;;permissionless op, with no transaction having left the account.
                        ;;It reads correct today only because `UR_Blessing(ELITEAURYN)` is BAR:
                        ;;no blessed Elite counterpart has ever been created. The first
                        ;;`VST|C_CreateBlessedLink` on Elite-Auryn would have made it live.
                        (bea:string (ref-DPTF::UR_Blessing ea-id))
                        (bea-supply:decimal
                            (if (!= bea BAR)
                                (ref-DPTF::UR_AccountSupply bea account)
                                0.0
                            )
                        )
                        (fea-supply:decimal
                            (if (!= fea BAR)
                                (ref-DPTF::UR_AccountSupply fea account)
                                0.0
                            )
                        )
                        (rea-supply:decimal
                            (if (!= rea BAR)
                                (ref-DPTF::UR_AccountSupply rea account)
                                0.0
                            )
                        )
                        (vea-supply:decimal
                            (if (!= vea BAR)
                                (ref-DPOF::UR_AccountSupply vea account)
                                0.0
                            )
                        )
                        (sea-supply:decimal
                            (if (!= sea BAR)
                                (ref-DPOF::UR_AccountSupply sea account)
                                0.0
                            )
                        )
                        (hea-supply:decimal
                            (if (!= hea BAR)
                                (ref-DPOF::UR_AccountSupply hea account)
                                0.0
                            )
                        )
                    )
                    (fold (+) 0.0 [ea-supply fea-supply rea-supply vea-supply sea-supply hea-supply bea-supply])
                )
                0.0
            )
        )
    )
    (defun URC_DebWouldMove:bool (account:string delta:decimal)
        @doc "Would changing <account>'s Elite-Aurynz total by <delta> move its DEB? \
            \ \
            \ WHAT IT IS FOR. Since V80 every Elite-Auryn movement carries a score-resettle leg, \
            \ and that leg does real work -- up to 150 rung refreshes -- but ONLY when the tier \
            \ actually crosses. `deb` is a STEP function of the total, so most movements cross \
            \ nothing and the leg collapses to one comparison. This answers, BEFORE the \
            \ transaction, which of the two a given movement will be, so a cost preview can say \
            \ so instead of leaving the user to find out. \
            \ \
            \ IT CHARGES NOTHING AND PREDICTS NOTHING ABOUT IGNIS, deliberately. The resettle \
            \ collects no IGNIS -- `ELITE|C_ResettleScores` is one of the two deliberately free \
            \ client ops in the tree -- so the quoted price of an Elite transfer is the same as \
            \ the generic one and no adjustment is owed. What a preview gains from this is the \
            \ ability to disclose the WORK, which is a different thing from the PRICE and was \
            \ being conflated when this was first scoped. \
            \ \
            \ A NEGATIVE <delta> IS THE SENDER'S SIDE and a positive one the receiver's, so one \
            \ reader serves both ends of a transfer. It derives the prospective deb the same way \
            \ `DALOS::XE_UpdateElite` derives the real one -- `U|ATS::UDC_Elite` over the summed \
            \ total -- so a change to the tier ladder moves the prediction with it rather than \
            \ leaving a second copy of the thresholds to drift."
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (now:decimal (URC_EliteAurynzSupply account))
            )
            (!= (ref-DALOS::UR_Elite-DEB account)
                (at "deb" (ref-U|ATS::UDC_Elite (+ now delta))))
        )
    )
    (defun URC_IzIdEA:bool (id:string)
        @doc "Is <id> an Elite-Auryn CLASS token -- the token itself or any of its frozen, \
            \ reserved, vesting, sleeping or hibernation counterparts? \
            \ \
            \ BAR IS EXCLUDED FIRST, AND THAT IS A FIX, NOT A FORMALITY (2026-12-23). The set \
            \ below is built from `UR_Frozen` / `UR_Reservation` / `UR_Vesting` / `UR_Sleeping` / \
            \ `UR_Hibernation`, each of which answers **BAR** when Elite-Auryn has no counterpart \
            \ of that kind configured -- which is the live state for most of them. So the raw \
            \ `contains` answered TRUE FOR BAR, and therefore true for every \"this slot is unset\" \
            \ sentinel anywhere in the system. \
            \ \
            \ MEASURED, which is how it was found: `UR_HotRewardBearingToken` is BAR on every ATS \
            \ pair that has no hot recovery, so the V80 autostake guard -- which asks whether a \
            \ pair bears an Elite reward-bearing token -- answered YES for `Auryndex`, whose cold \
            \ rbt is AURYN and whose hot rbt is unset. Ordinary coils would have been pushed onto \
            \ the Elite orchestrator to pay a score resettle they do not need. \
            \ \
            \ The predicate had ONE caller before V80 and it was in archived DPMF, so nothing \
            \ exercised it and nothing could have noticed."
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
                (fea:string (ref-DPTF::UR_Frozen ea-id))
                (rea:string (ref-DPTF::UR_Reservation ea-id))
                (vea:string (ref-DPTF::UR_Vesting ea-id))
                (sea:string (ref-DPTF::UR_Sleeping ea-id))
                (hea:string (ref-DPTF::UR_Hibernation ea-id))
                ;;BLESSED, added 2026-12-25 with the seventh term in URC_EliteAurynzSupply above.
                ;;The two MUST agree: this predicate decides whether a guard fires, that one
                ;;decides what the tier is computed from. A counterpart counted by the sum but
                ;;unrecognised here is one the guards wave through while it moves the total --
                ;;which is exactly what `VST|C_RepurposeBlessed` does, between two accounts.
                (bea:string (ref-DPTF::UR_Blessing ea-id))
            )
            (and
                (!= id BAR)
                (contains id [ea-id fea rea vea sea hea bea])
            )
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateEliteSingle (id:string account:string)
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (iz-elite-auryn:bool (URC_IzIdEA id))
                (a-type:bool (ref-DALOS::UR_AccountType account))
            )
            (if iz-elite-auryn
                (with-capability (P|ELITE|CALLER)
                    (if (not a-type)
                        (ref-DALOS::XE_UpdateElite account (URC_EliteAurynzSupply account))
                        true
                    )
                )
                true
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateElite (id:string sender:string receiver:string)
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (iz-elite-auryn:bool (URC_IzIdEA id))
                (s-type:bool (ref-DALOS::UR_AccountType sender))
                (r-type:bool (ref-DALOS::UR_AccountType receiver))
            )
            (if iz-elite-auryn
                (with-capability (P|ELITE|CALLER)
                    (if (not s-type)
                        (ref-DALOS::XE_UpdateElite sender (URC_EliteAurynzSupply sender))
                        true
                    )
                    (if (not r-type)
                        (ref-DALOS::XE_UpdateElite receiver (URC_EliteAurynzSupply receiver))
                        true
                    )
                )
                true
            )
        )
    )
    ;;{5.7}  User [A/C]
    ;;
    ;;  [A]
    ;;
    (defun A_SetOrchestrationLive:string (live:bool)
        @doc "Open or close the generic true-fungible doors to Elite-Auryn. Demiurgoi only. \
            \ \
            \ RUN IT WITH `true` AS THE LAST INIT STEP OF ANY ROUND THAT SHIPS TS02-C4, and never \
            \ before: the guard it arms points callers at a module that must already be on chain \
            \ for the instruction to be followable. \
            \ \
            \ IT IS ALSO THE RECOVERY HATCH. If TS02-C4 ever has to be withdrawn, setting this \
            \ false restores the previous behaviour in one transaction -- Elite-Auryn moves again \
            \ through the generic surface and scores go back to needing a repair pass. That is a \
            \ worse world, which is the point: it is reachable deliberately and not by accident."
        (with-capability (GOV|ELITE_ADMIN)
            (write ELITE|T|Orchestration ELITE|ORCHESTRATION {"live" : live})
        )
    )

)

(create-table P|T)
(create-table P|MT)
(create-table ELITE|T|Orchestration)