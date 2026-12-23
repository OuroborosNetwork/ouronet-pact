;; Deploy: load THIS file — interface + module ship together (model: 07_MTX-AQP.pact).
;; DSA — Delegated Staking Agencies. A delegated node-staking layer on the FVT two-tier farm settle:
;;   an agency = one FVT member (a triplet for Custodians); delegators stake into it; the operator runs
;;   nodes to CAPTURE reward units and takes a fee. Depends on AQP-FVT (deploys first; DSA writes the
;;   member's delegation/capture fields via FVT XE_ and reads its own at inject). First client: Custodians.
;; Spec: Audit/DSA-DELEGATED-STAKING-DESIGN.md (v1 LOCKED). Built in phases: data model + vault define +
;;   agency open (Phase 2); capture recompute + delegated oracle (Phase 3); royalty disposal + collect (later).
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface DsaV10
    @doc "Delegated Staking Agencies — client/reader surface (v1; grows as the module is built)."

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
    (defun UR_DSA-TMP|UnitScore:integer (fvt-id:string))
    (defun UR_DSA-TMP|Active:bool (fvt-id:string))
    (defun UR_DSA-AGN|Operator:string (fvt-id:string score-entity-id:string))
    (defun UR_DSA-AGN|Nodes:integer (fvt-id:string score-entity-id:string))
    (defun UR_DSA-AGN|Uptime:integer (fvt-id:string score-entity-id:string))
    ;;
    ;;DECLARED IN V6, AND THEY ALREADY EXISTED. Both are the LIVE derivations the delegated
    ;;screens must show, and both were module-only -- so no modref reached them and the read
    ;;module fell back to the STORED `UR_FVT-SEL|Capture*` fields instead. Those are written by
    ;;the oracle and are 0 until it first runs, so a real agency holding 369,920 quintessence
    ;;against a 20,000 unit score rendered "capture 0.0 / 0 units" while `URC_CaptureUnits`
    ;;answered 18. The stored field was not wrong; it was the wrong field.
    ;;
    ;;`URC_CaptureUnits` is ORACLE-AWARE, which is the whole reason it cannot be replaced by
    ;;reading a column: with external-oracle OFF it falls back to floor(Q / unit-score) rather
    ;;than capping at the oracle's node count, and that fallback IS how an agency earns from its
    ;;stake while no oracle runs.
    (defun URC_AgencyQuintessence:decimal (score-entity-id:string))
    (defun URC_CaptureUnits:decimal (fvt-id:string score-entity-id:string))
    (defun URC_OperatorBaseScore:decimal (fvt-id:string score-entity-id:string))
    (defun URC_AgencyAdmissionCap:decimal (fvt-id:string score-entity-id:string))
    (defun URC_ScoreEntityDebTotal:decimal (score-entity-id:string))
    (defun URC_OperatorDebScore:decimal (fvt-id:string score-entity-id:string))
    (defun URC_AgencyDilution:object (fvt-id:string score-entity-id:string))
    (defun URC_AgencyDisplayName:string (fvt-id:string score-entity-id:string))
    ;; [URH] heavy-read
    ;;
    (defun URH_DSA|AllVaultIds:[string] ())
    (defun URH_DSA|AgenciesOfVault:[object] (fvt-id:string))
    (defun URH_DSA|AgenciesOfOperator:[object] (operator-konto:string))
    ;;
    ;; [URCi]   cost readers — single source for exec billing + INFO preview
    (defun URCi_DefineDelegationVault:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_OpenAgency:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_RecomputeCapture:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_SetOracleAuth:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_OracleWrite:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_WithdrawRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_SetAgencyFee:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_SetAgencyAdmin:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_IssueAgency:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    ;;{5.4}  Validate [UEV/CAP]
    (defun URC_DsaOpenGate:decimal (fvt-id:string))
    (defun UEV_AgencyFeeAllowed:bool (operator-konto:string fee-per-mille:integer))
    (defun UEV_DelegationPoolStamped:bool (pool-id:string fvt-id:string))
    (defun UEV_PoolAdmission:bool (pool-id:string))
    (defun UEV_AgencyMatchesTemplate:bool (fvt-id:string score-entity-id:string))
    (defun UEV_OpenGate:bool (fvt-id:string score-entity-id:string))
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    (defun C_DefineDelegationVault:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string))
    (defun C_AdmitAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer))
    (defun C_RecomputeCapture:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string score-entity-id:string))
    (defun C_SetOracleAuth:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string oracle-guard:guard))
    (defun C_OracleWrite:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string score-entity-id:string nodes:integer uptime:integer))
    (defun C_WithdrawRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string))
    (defun C_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string))
    (defun C_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string swpair:string))
    (defun C_SetAgencyFee:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer))
    (defun C_SetAgencyAdminName:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string admin-name:string))
    (defun C_SetAgencySlots:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string slot-limit:integer topup-pct:integer))
    (defun C_CloseAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string))
    (defun C_ReopenAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer display-name:string))
    (defun A_ToggleExternalOracle:string (patron:string executor:string on:bool))
    (defun A_SetOracleValidity:string (patron:string executor:string seconds:integer))


    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun UC_EliteIndex:integer (major:integer minor:integer))
    (defun UC_AgencyFeeFloor:integer (elite-index:integer))
    (defun UC_CaptureWeight:decimal (capture-units:decimal uptime:integer))
    (defun UCk_Agency:string (fvt-id:string score-entity-id:string))
    (defun UR_DSA-AGN|FeePerMille:integer (fvt-id:string score-entity-id:string))
    (defun URC_DsaOperatorHasAgency:bool (fvt-id:string operator-konto:string))
    (defun UR_DSA-OPA|ScoreEntityId:string (fvt-id:string operator-konto:string))
    (defun UR_DSA-OPA|PoolId:string (fvt-id:string operator-konto:string))
    (defun UR_DSA-AGN|Closed:bool (fvt-id:string score-entity-id:string))
    (defun UR_DSA-AGN|DisplayName:string (fvt-id:string score-entity-id:string))
    (defun UCk_OperatorAgency:string (fvt-id:string operator-konto:string))
    (defun UR_DSA-ORA|Guard:guard (fvt-id:string))
    (defun UR_DSA-TMP|ModelId:string (fvt-id:string))

    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun URCi_BurnRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string))
    (defun URCi_FuelRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string swpair:string))
    (defun URCi_WithdrawRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string))
)
;;
(module AQP-DSA GOV
    @doc "Delegated Staking Agencies — a delegation layer over AQP-FVT's two-tier farm \
        \ settle. An agency is one FVT member (a triplet for Custodians): delegators stake \
        \ into it, an operator runs nodes to capture reward units and takes a per-mille fee. \
        \ Provides C_DefineDelegationVault, C_AdmitAgency, C_RecomputeCapture, oracle \
        \ auth/write, and royalty withdraw/burn/fuel/fee ops; it writes the member's \
        \ delegation/capture fields through FVT XE_ and reads them at inject. First client: \
        \ Custodians."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements DsaV10)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DSA                                (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|DSA_ADMIN)))
    (defcap GOV|DSA_ADMIN ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (master:string "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
                (g1:guard GOV|MD_DSA)
                (g2:guard (ref-DALOS::UR_AccountGuard master))
            )
            (enforce-one
                "DSA Ownership not verified"
                [
                    (enforce-guard g1)
                    (enforce-guard g2)
                ]
            )
        )
    )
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
    (defcap P|DSA|CALLER ()
        true
    )
    (defcap P|DSA|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DSA|CALLER))
        (compose-capability (SECURE))
    )
    (defcap P|DT ()
        (compose-capability (P|DSA|REMOTE-GOV))
        (compose-capability (P|DSA|CALLER))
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
        (with-capability (GOV|DSA_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DSA_ADMIN)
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
        (with-capability (GOV|DSA_ADMIN)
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
        (with-capability (GOV|DSA_ADMIN)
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
                (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                (ref-P|RPS:module{OuronetPolicyV2} RPS)
                (mg:guard (create-capability-guard (P|DSA|CALLER)))
            )
            ;; DSA calls AQP-FVT's XE_ building blocks (SetMemberCapture / SetMemberDelegation / SetFvtOracleOn,
            ;; all P|UEV_IMC-gated) — register DSA as an allowed IMC caller of AQP-FVT. (SCORE/POOL calls for
            ;; agency-open are added here when that path is built.)
            (ref-P|FVT::P|A_AddIMP mg)
            ;; #75 B': DSA's capture/oracle/royalty XE_ building blocks moved to the RPS reward engine — register on RPS IMP.
            (ref-P|RPS::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    ;; Operator fee bounds (flat, per-mille): 0.1%..50%.
    ;;
    ;; THE FLOOR WAS 10 (1%) UNTIL 2026-11-22 AND IS NOW 1 (0.1%), owner ruling. The ceiling is
    ;; a protection -- a delegator cannot be charged more than half -- but the floor protected
    ;; nobody. An operator willing to run nodes for a tenth of a percent is competing on price,
    ;; which is the behaviour a delegated-staking market wants, and 10 simply forbade the most
    ;; competitive offers. ZERO is still refused: a free agency is indistinguishable from a
    ;; misconfigured one, and the row default below is DSA_FEE_MIN, so zero as a floor would
    ;; make "never set" and "set to free" the same value.
    (defconst DSA_FEE_MIN:integer 1)
    (defconst DSA_FEE_MAX:integer 500)
    ;; Full-uptime promile (the oracle scale; capture-weight = capture-units × uptime / DSA_UPTIME_FULL).
    (defconst DSA_UPTIME_FULL:integer 1000)
    (defconst GAS|DEFINE-VAULT:decimal                      (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-dsa-vault")))
    (defconst GAS|OPEN-AGENCY:decimal                       (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-dsa-agency")))
    (defconst GAS|RECOMPUTE-CAPTURE:decimal                 (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "recompute-capture")))
    (defconst GAS|SET-ORACLE-AUTH:decimal                   (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "set-oracle-auth")))
    (defconst GAS|ORACLE-WRITE:decimal                      (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "oracle-write")))
    (defconst GAS|WITHDRAW-ROYALTY:decimal                  (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "royalty-dispose")))
    (defconst GAS|BURN-ROYALTY:decimal                      (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "royalty-dispose")))
    (defconst GAS|FUEL-ROYALTY:decimal                      (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "royalty-fuel")))
    (defconst GAS|SET-AGENCY-FEE:decimal                    (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "set-agency-fee")))
    ;; ONE PRICE FOR BOTH ADMIN SETTERS. They write the SAME ROW with the same cost -- one
    ;; `write` of five small fields -- and differ only in WHO may call them. Two deter keys
    ;; would be two prices to keep in step for one operation, and `_pricesync.py` would have
    ;; to carry both.
    (defconst GAS|SET-AGENCY-ADMIN:decimal                  (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "set-agency-admin")))
    (defconst DSA_UPTIME_MIN:integer 0)
    ;; THE ELITE FEE FLOOR. The lowest fee an agency may charge is decided by its OPERATOR's
    ;; Elite tier -- owner, 2026-12-03: "the agency owner aka the agency operator ouronet
    ;; account is what gates the fee. so if bob opens agency and has no elite tier, as low as
    ;; he can set is 5%."
    ;;
    ;;     floor_pm = DSA_FEE_FLOOR_BASE - ET_index          ET_index in 0..49
    ;;
    ;; 50pm (5.0%) at tier 0 down to 1pm (0.1%) at tier 7.7. The arithmetic is exact and needs
    ;; no table: there are exactly 49 elite brackets above tier 0, and 50 - 49 = 1 lands
    ;; precisely on DSA_FEE_MIN, so the top tier unlocks the existing floor rather than
    ;; introducing a new one. THAT COINCIDENCE IS LOAD-BEARING and is why the constant is
    ;; named for the base rather than written as a magic 50: change either end and the two
    ;; stop meeting.
    (defconst DSA_FEE_FLOOR_BASE:integer 50)
    ;; Admission topup, as a percentage of ONE unit. 1..99 -- NOT 100, deliberately: a topup
    ;; that reached a whole unit would be a slot the operator never declared, and the slot
    ;; count is the thing the oracle is supposed to attest.
    (defconst DSA_TOPUP_MIN:integer 1)
    (defconst DSA_TOPUP_MAX:integer 99)
    ;; UNSET, NOT ZERO. `slot-limit` 0 means "no admission cap", because that is the state an
    ;; agency that never set one is in -- and a cap of literally zero (admit nobody) is
    ;; expressible as closing the agency, which says what it means.
    (defconst DSA_SLOTS_UNSET:integer 0)
    ;; NO ADMISSION CAP. Negative rather than a huge number, and NOT 0.0 -- zero is a real
    ;; and different answer (admit nothing), so a sentinel that could be mistaken for it would
    ;; make "uncapped" and "closed" indistinguishable at every call site. The same reasoning
    ;; AQP-DOM states for CT_DOM_NO_POINT, and the same spelling, so a reader who has met one
    ;; already knows this one.
    (defconst CT_DSA_NO_CAP:decimal -1.0)
    ;;{3.2}  schemas
    ;;
    ;;ONE SCHEMA LIVES HERE AND NOT IN `AcquisitionSchemasV10` WITH ITS FOUR SIBLINGS, and the
    ;;reason is the interface cascade rather than taste. `AcquisitionSchemasV10` is LIVE, and a
    ;;deployed interface cannot be changed -- so adding a fifth DSA schema to it meant bumping it
    ;;to V11, which meant bumping every LIVE interface whose body names it
    ;;(`AcquisitionScoresV15`, `AcquisitionRewardPerShareV16`, `AcquisitionVacateV12`), which
    ;;meant redeploying all 16 modules in the AQP family. Measured with the transitive closure,
    ;;not guessed.
    ;;
    ;;AND IT WOULD NOT HAVE FIT. `04_RPS.pact` is 376,551 bytes of source against a 376,000-byte
    ;;transaction cap, and it only ships today because `AcquisitionRewardPerShareV16` is live and
    ;;therefore STRIPPED from the emitted transaction. Bumping it to V16 puts the whole interface
    ;;body back into the file -- emitted at 378,633 bytes, over the cap -- and `_deploybundle.py`
    ;;carries a standing instruction that its cap must not be raised again, because RPS is within
    ;;~16,000 bytes of the point where NO cap helps and the module itself must be split.
    ;;
    ;;NOTHING WAS GIVEN UP TO AVOID THAT. The test is whether any INTERFACE needs to name this
    ;;schema, and none does: `UR_DSA-ADM|Row` is the only function returning the row shape and it
    ;;is MODULE-ONLY, which is what StoicSyntax's interface object-return rule already requires
    ;;("if a function would return `object{Schema}` where `Schema` is defined in the implementing
    ;;module, remove it from the interface"). A schema no interface mentions has no business in
    ;;one. The four siblings stay where they are because live interfaces DO name them.
    (defschema DSA|AgencyAdmin
        @doc "Key = <FVT-ID> | <Score-Entity-ID>, the same key DSA|Agency uses. THE ADMINISTRATIVE \
            \ OVERLAY: three fields that are NOT the operator's to decide alone, carried apart \
            \ from the agency row because their WRITE PERMISSIONS differ from each other. \
            \ \
            \ A SEPARATE TABLE AND NOT THREE MORE COLUMNS ON DSA|Agency, and the reason is \
            \ mechanical rather than stylistic: a new field on a LIVE table leaves every \
            \ existing row without it, and `with-default-read` defaults an absent ROW, not an \
            \ absent FIELD. A field would need a backfill transaction over every agency that \
            \ already exists; a new table needs none, because every read of a missing row \
            \ legitimately falls through to the default. That is the whole argument. \
            \ \
            \ TWO WRITERS, NEVER THE SAME ONE: \
            \   <admin-name>  the VAULT OWNER only -- an override for an agency whose operator \
            \                 chose a name the vault would rather not display. It does NOT \
            \                 replace DSA|Agency.display-name, which stays readable so a UI can \
            \                 show the true name on hover. Three name layers resolve \
            \                 outermost-first: admin-name -> display-name -> score-id stem. \
            \   <slot-limit>  the AGENCY OPERATOR only -- how many whole capture units of BARE \
            \                 score this agency will admit. 0 = UNSET = no admission cap, which \
            \                 is not the same as a cap of zero. Oracle-ON only. \
            \   <topup-pct>   the AGENCY OPERATOR only -- extra admission headroom as a \
            \                 percentage of ONE unit, 1..99, so it can never manufacture a whole \
            \                 slot. 0 = none. Oracle-ON only; ignored when the oracle is off. \
            \ \
            \ BAR IS THE UNSET SENTINEL FOR <admin-name>, matching DSA|Agency.display-name's own \
            \ convention rather than inventing a second one for the same question."
        admin-name:string                                       ;;[M]   BAR = fall through to the operator's display-name
        slot-limit:integer                                      ;;[M]   whole units; 0 = unset = uncapped
        topup-pct:integer                                       ;;[M]   1..99 as % of ONE unit; 0 = none
        ;;Select Keys
        fvt-id:string
        score-entity-id:string
    )
    ;;
    ;;{3.3}  tables
    (deftable DSA|T|Template:{AcquisitionSchemasV12.DSA|Template})                    ;; Key = <FVT-ID>
    (deftable DSA|T|Agency:{AcquisitionSchemasV12.DSA|Agency})                        ;; Key = <FVT-ID> | <Score-Entity-ID>
    (deftable DSA|T|OracleAuth:{AcquisitionSchemasV12.DSA|OracleAuth})                ;; Key = <FVT-ID>
    (deftable DSA|T|OperatorAgency:{AcquisitionSchemasV12.DSA|OperatorAgency})        ;; Key = <FVT-ID> | <operator-konto>
    (deftable DSA|T|AgencyAdmin:{DSA|AgencyAdmin})              ;; Key = <FVT-ID> | <Score-Entity-ID>

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    (defcap DSA|C>DEFINE-VAULT
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
        @doc "Bind a class-0 FVT as a DSA delegation vault. Enforces: the FVT exists + is class-0, patron IS the \
            \ FVT owner (+ signs), unit-score positive, no template yet, THE VAULT IS EMPTY, and the multiplet \
            \ family exists + is active. Composes SECURE for the template write. \
            \ \
            \ PureV39 — THE VAULT MANAGER DEFINES WHAT ITS AGENCIES WILL BE, and that is the whole shape of this \
            \ capability now. Owner ruling, 2026-11-24: \"he defines what asset what pool what score family \
            \ (singlett, dobulet, multiplet), that pool, aka the agencies, will have\" -- and explicitly NOT the \
            \ first agency to open: \"The First agency is not the decider of the score, that is decided at the \
            \ point of issuing the Vault.\" \
            \ \
            \ THE MODEL IS NOW VALIDATED HERE rather than left to the SCORE factory at first open. The old doc \
            \ said the model-id's validity is enforced \"when CC_OpenAgency calls the SCORE factory\", which is \
            \ true and far too late: a vault defined against a model that does not exist looks defined, lists as \
            \ a delegation vault, and fails for the first operator who tries to use it -- who did nothing wrong. \
            \ \
            \ EMPTY, BECAUSE A VAULT IS BORN DELEGATED OR NOT AT ALL. Owner: \"i want there to be a clean \
            \ separation between the two models, and one should not be able to convert into another.\" A farm \
            \ already carrying LP members cannot acquire the property that makes a delegation vault coherent -- \
            \ every member standing on one asset and one template -- because its existing members would violate \
            \ it the instant the template bound. `member-link-count` is the exact question and it is already \
            \ maintained for `C_SetMosaic`, so this costs one point read rather than a membership scan."
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0) "DSA vault must be a class-0 FVT")
                (enforce (= executor fvt-owner) "Only the FVT owner may define the delegation vault")
                (enforce (> unit-score 0) "unit-score must be positive")
                (enforce (not (URC_DsaTemplateExists fvt-id)) "This FVT is already a DSA vault")
                ;;===> BORN, NOT CONVERTED.
                (enforce (= (ref-RPS::UR_FVT|MemberLinkCount fvt-id) 0)
                    "A vault with members cannot become a delegation vault — it is defined as one or not at all")
                ;;===> THE TEMPLATE MUST EXIST, checked here rather than at the first operator's open.
                (enforce (ref-SCR::URC_ScoreEntityModelExists model-id)
                    "The score-entity model every agency instantiates must exist")
                ;;===> AND THE LADDER PIN -- WHICH IS OPTIONAL. BAR MEANS "THIS VAULT PAYS FLAT".
                ;;
                ;;     OWNER REQUIREMENT, 2026-11-24: "we need to make sure a single reward lane can
                ;;     also be added, for example i want to inject vesta to the custodians, it would
                ;;     be split across the whole total of the score, regardless of its quality."
                ;;
                ;;     A LADDER IS NOT WHAT MAKES A VAULT DELEGATED, and the first spelling of this
                ;;     enforce demanded one. That refused a shape THREE OF THE FIVE DSA HARNESSES
                ;;     ALREADY USE: dsa-capture-tests, dsa-fee-tests and dsa-agency-tests each define
                ;;     a vault whose only reward lane is PLAIN (`"|"`). Measurement decided this, not
                ;;     an argument about it -- the requirement arrived and the fixtures agreed with it.
                ;;
                ;;     IT MATTERS DOUBLY FOR A SINGLE-SCORE DSA. The ladder route is gated on
                ;;     `(MULTIPLET_BASE lane AND TRIPLET entity)` -- ONE condition, deliberately kept
                ;;     in one copy (`URC_IzLadderLeg`, 05_FVT) -- so a SINGLE-score vault's lanes pay
                ;;     plain NO MATTER WHAT KIND THEY CARRY. Demanding a family there would have made
                ;;     every single-score manager issue three tokens and two ATS pairs to satisfy a
                ;;     field that can never route a payment.
                ;;
                ;;     `and` SHORT-CIRCUITS in Pact -- unlike `fold`, per UEV_AddRewardLinkContext's
                ;;     2026-09-12 note -- so the BAR arm never reaches `UR_FVT-MF|Active`'s bare read
                ;;     and the message below is the one a BAR-plus-garbage caller actually sees.
                (enforce
                    (or (= multiplet-family-id BAR)
                        (and (ref-RPS::URC_MultipletFamilyExists multiplet-family-id)
                             (ref-RPS::UR_FVT-MF|Active multiplet-family-id)))
                    "The ladder family every agency's rewards route through must exist and be active, or BAR to pay flat"
                )
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
            )
            ;;===> P|SECURE-CALLER, NOT PLAIN SECURE (PureV39). This was the ONE capability in DSA
            ;;     composing bare `SECURE`, and it was correct until this round: the define wrote only
            ;;     DSA's OWN template, so it never needed to be an IMC caller of anything. Pinning the
            ;;     ladder family puts a cross-module write on the path -- `RPS.XE_SetDsaVaultPins`, behind
            ;;     `P|UEV_IMC` -- and the guard RPS has registered for DSA is
            ;;     `(create-capability-guard (P|DSA|CALLER))`, which bare SECURE does not grant.
            ;;     P|SECURE-CALLER composes BOTH, so the template write is unaffected.
            ;;
            ;;     IT FAILED LOUDLY, which is the only reason this is a footnote. `P|UEV_IMC` refused
            ;;     with "None of the guards passed" at the first Custodians boot. A capability that
            ;;     granted too LITTLE aborts; the mirror-image mistake -- composing P|SECURE-CALLER
            ;;     where SECURE is enough -- grants a module guard to a path that has no cross-module
            ;;     leg, and nothing anywhere reports that.
            (compose-capability (P|SECURE-CALLER))
        
        ))
    (defcap DSA|C>OPEN-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Authorize opening a delegation agency on an active DSA vault. Enforces the vault template exists + \
            \ active and the fee is in [DSA_FEE_MIN, DSA_FEE_MAX]. Composes P|SECURE-CALLER so DSA's registered IMC \
            \ guard + SECURE are active for the FVT admit/delegation/stake calls + the DSA|Agency write. The \
            \ one-time quintessence ≥ unit-score/2 OPEN GATE is NOT here — it is a TERMINAL enforce at the END of \
            \ CC_OpenAgency's body, AFTER the operator's initial stake (the cap runs before the body, when Q is still \
            \ 0; a score can only be staked once admission has linked it, so the stake must live inside open). \
            \ Operator account-ownership is enforced downstream in FVT|XE>ADMIT-DELEGATION."
        @event
        (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
        (UEV_AgencyFeeAllowed executor fee-per-mille)
        ;;===> SAME ASSET, SAME TEMPLATE (PureV39). Placed here rather than in C_AdmitAgency's
        ;;     body so EVERY door inherits it -- the self-service CC_IssueAgency, the bare
        ;;     CC_OpenAgency, and anything added later that acquires this capability.
        (UEV_AgencyMatchesTemplate fvt-id score-entity-id)
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>RECOMPUTE-CAPTURE (patron:string fvt-id:string score-entity-id:string)
        @doc "Recompute an agency's capture from its CURRENT quintessence / nodes / uptime (permissionless — any \
            \ patron may keep an agency's capture fresh after a delegator stake/unstake changed Q). Enforces the \
            \ FVT is a DSA vault + the score entity is a delegation member. Composes P|SECURE-CALLER for the FVT \
            \ XE_SetMemberCapture write."
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (ref-RPS::UR_FVT-SEL|Delegation fvt-id score-entity-id) "Score entity is not a delegation member")
            (compose-capability (P|SECURE-CALLER))
        
        ))
    (defcap DSA|C>SET-ORACLE-AUTH (patron:string executor:string fvt-id:string)
        @doc "Authorize the delegated oracle key for a DSA vault + arm the FVT oracle-on expiry. Owner-gated \
            \ (patron IS the FVT owner + signs). Composes P|SECURE-CALLER for the FVT XE_SetFvtOracleOn write."
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
                (enforce (= executor fvt-owner) "Only the FVT owner may set the oracle authority")
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
            )
            (compose-capability (P|SECURE-CALLER))
        
        ))
    (defcap DSA|C>WITHDRAW-ROYALTY (patron:string executor:string fvt-id:string)
        @doc "Owner-only: withdraw the whole royalty pool of a DSA vault to the FVT owner. Enforces the vault is a \
            \ live DSA vault + patron IS the FVT owner (+ signs). Composes P|SECURE-CALLER so DSA's registered IMC \
            \ guard is active for the FVT XE_WithdrawRoyalty custody call."
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
                (enforce (= executor fvt-owner) "Only the FVT owner may withdraw royalty")
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
            )
            (compose-capability (P|SECURE-CALLER))
        
        ))
    (defcap DSA|C>BURN-ROYALTY (patron:string executor:string fvt-id:string)
        @doc "Owner-only: BURN the whole royalty pool of a DSA vault. Enforces the vault is a live DSA vault + \
            \ patron IS the FVT owner (+ signs). Composes P|SECURE-CALLER so DSA's registered IMC guard is active \
            \ for the FVT XE_BurnRoyalty custody-burn call."
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
                (enforce (= executor fvt-owner) "Only the FVT owner may burn royalty")
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
            )
            (compose-capability (P|SECURE-CALLER))
        
        ))
    (defcap DSA|C>FUEL-ROYALTY (patron:string executor:string fvt-id:string swpair:string)
        @doc "Owner-only: FUEL a swpair with the whole royalty pool of a DSA vault (add liquidity, no LP mint). \
            \ Enforces the vault is a live DSA vault + patron IS the FVT owner (+ signs). Composes P|SECURE-CALLER \
            \ so DSA's registered IMC guard is active for the FVT XE_FuelRoyalty custody-fuel call."
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
                (enforce (= executor fvt-owner) "Only the FVT owner may fuel with royalty")
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
            )
            (compose-capability (P|SECURE-CALLER))
        
        ))
    (defcap DSA|C>SET-AGENCY-ADMIN-NAME
        (patron:string executor:string fvt-id:string score-entity-id:string admin-name:string)
        @doc "VAULT OWNER ONLY: override the name this vault displays for one of its agencies. \
            \ \
            \ THE OPERATOR'S OWN NAME IS NOT TOUCHED. `DSA|Agency.display-name` stays exactly \
            \ as they set it, and `URC_AgencyDisplayName` prefers this override only when it is \
            \ not BAR -- so the true name remains readable (a UI shows it on hover) and the \
            \ override is visibly an override rather than a rewrite of what someone else chose. \
            \ \
            \ WHY THE VAULT OWNER AND NOT THE OPERATOR, which is the whole reason the field \
            \ exists: an agency name is chosen freely by its operator, and a vault owner cannot \
            \ edit it. The owner's recourse for a name they will not display was otherwise to \
            \ close the agency. This gives them the smaller tool. \
            \ \
            \ BAR CLEARS THE OVERRIDE rather than setting the literal string -- the same \
            \ sentinel DSA|Agency.display-name already uses for `unset`, so there is one \
            \ spelling of that idea in this module and not two."
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
                (enforce (= executor fvt-owner) "Only the FVT owner may set an administrative name")
                (enforce (!= (UR_DSA-AGN|Operator fvt-id score-entity-id) BAR)
                    "No such agency on this vault")
                ;;OWNERSHIP IS PROVEN ON `executor`, NOT ON `fvt-owner`, and the two are the same
                ;;account by the enforce three lines up. Proving the DERIVED name instead left
                ;;`executor` unproven by the canon's reckoning (StoicSyntax 2.2) and
                ;;`_executorenforced.py` reported it as such -- correctly, because "the caller picks
                ;;the name, so the event can implicate an account that was never involved", and this
                ;;defcap is `@event`. The equality enforce makes the two spellings identical in
                ;;effect; only this one is identical in EVIDENCE.
                (ref-DALOS::CAP_EnforceAccountOwnership executor)
            )
            (compose-capability (P|SECURE-CALLER))
        
        ))

    (defcap DSA|C>SET-AGENCY-SLOTS
        (patron:string executor:string fvt-id:string score-entity-id:string
         slot-limit:integer topup-pct:integer)
        @doc "AGENCY OPERATOR ONLY: declare how much this agency will admit. \
            \ \
            \ <slot-limit> whole capture units of BARE score. DSA_SLOTS_UNSET (0) means NO \
            \ admission cap, which is not the same as a cap of zero -- an operator who wants to \
            \ admit nobody closes the agency, which says what it means. \
            \ <topup-pct> extra headroom as a percentage of ONE unit, DSA_TOPUP_MIN..MAX \
            \ (1..99), or 0 for none. NEVER 100: a topup that reached a whole unit would be a \
            \ slot the oracle was never asked to attest. \
            \ \
            \ THE OPERATOR AND NOT THE VAULT OWNER, the mirror of the admin name above. How \
            \ many delegators an agency carries is the operator's commercial decision -- they \
            \ are the one running the nodes it has to be in line with -- and the vault owner \
            \ setting it would be the vault deciding someone else's capacity. \
            \ \
            \ BOTH FIELDS ARE ORACLE-ON CONCEPTS. With the external oracle OFF the admission \
            \ cap comes from the operator's Elite tier and these are ignored entirely \
            \ (URC_AgencyAdmissionCap). Setting them while the oracle is off is allowed and \
            \ simply inert -- refusing would strand an operator who is configuring ahead of a \
            \ switch they do not control. \
            \ \
            \ LOWERING IS LEGAL AND BLOCKS RATHER THAN EVICTS. A limit set below what is \
            \ already staked means the next stake fails; nobody is unstaked, and a delegator \
            \ already inside keeps their position."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (!= operator BAR) "No such agency on this vault")
            (enforce (= executor operator) "Only the agency's own operator may set its slots")
            (enforce (>= slot-limit DSA_SLOTS_UNSET)
                (format "slot-limit must be {} (unset) or a positive number of units" [DSA_SLOTS_UNSET]))
            (enforce
                (or (= topup-pct 0)
                    (and (>= topup-pct DSA_TOPUP_MIN) (<= topup-pct DSA_TOPUP_MAX)))
                (format "topup-pct must be 0 (none) or {}..{} percent of one unit"
                        [DSA_TOPUP_MIN DSA_TOPUP_MAX]))
            ;;ON `executor`, for the reason the admin-name defcap above records: `operator` is
            ;;the same account by the enforce above, but proving the derived name leaves the
            ;;parameter that appears in the EVENT unproven.
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (compose-capability (P|SECURE-CALLER))
    )

    (defcap DSA|C>SET-AGENCY-FEE (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "OPERATOR sets, ANYONE repairs. Enforces the vault is live, and then either that \
            \ <executor> IS the agency's operator (+ signs) choosing freely within bounds, or \
            \ that the fee is STALE and <fee-per-mille> is the one value that heals it. The \
            \ operator's choice clears BOTH bounds \
            \ -- the unconditional ceiling and the floor their own Elite tier unlocks. A fee \
            \ change is O(1); it reprices only FUTURE injects, because the fee is never baked \
            \ into a stored weight. Composes P|SECURE-CALLER for the FVT mirror. \
            \ \
            \ FLIPPED FROM OWNER-ONLY TO OPERATOR-ONLY, 2026-12-06, and this is a reversal of \
            \ intent rather than the repair of a typo -- which is why the old reasoning is \
            \ recorded instead of deleted. It read `(= executor fvt-owner)`, on the argument \
            \ that \"the fee is a term of the farm\" (still quoted in DSA|C>CLOSE-AGENCY's own \
            \ docstring, now corrected there too). \
            \ \
            \ OWNER RULING, 2026-12-06: *\"the operator is the one who has dominion over his \
            \ fee ... he simply of course cannot set it lower than what his elite account \
            \ allows\"* -- and *\"i assumed the operator is able to change his own fee, that was \
            \ the design intent.\" \
            \ \
            \ IT ALSO SETTLES A DEADLOCK THE UI HAD BEEN LIVING WITH. A 2026-12-04 ruling said \
            \ the vault owner may NOT set fees for other operators; this gate said only the \
            \ vault owner may set them at all. So the control belonged to nobody and the app \
            \ showed it on neither side. One account now satisfies both statements. \
            \ \
            \ AND IT REMOVES A HAZARD RATHER THAN ADDING ONE. `UEV_AgencyFeeAllowed`'s own doc \
            \ warns that passing the EXECUTOR's tier would let a tier-7.7 vault owner hand a \
            \ 0.1% fee to a tier-0 operator -- the unbacked cheap fee the floor exists to stop. \
            \ Under the old gate executor and operator were different accounts and the \
            \ distinction was load-bearing; under this one they are the same, so the trap is \
            \ gone. The call still passes the OPERATOR explicitly, because the right argument \
            \ should not depend on a coincidence of the gate above it. \
            \ \
            \ THE ASYMMETRY WITH THE ADMIN NAME IS DELIBERATE AND UNCHANGED: `admin-name` stays \
            \ the vault owner's, because it is what THEIR vault displays. The fee is what the \
            \ operator charges for their own service. \
            \ \
            \ A STALE FEE IS REPAIRABLE BY THE VAULT OWNER, AND BY NOBODY ELSE. Owner ruling, \
            \ 2026-12-06: *\"i as FVT admin, would only be allowed to repair. he is allowed to \
            \ set it within its allowed boundries.\"* Two actions, two parties: the OPERATOR \
            \ SETS, anywhere inside their legal range; the VAULT OWNER REPAIRS, and only to \
            \ the one value computed below. The owner cannot choose a number and the operator \
            \ cannot leave an illegal one standing. \
            \ \
            \ A WIDER VERSION WAS BUILT AND THEN WITHDRAWN, recorded so it is not re-argued \
            \ from scratch. The gate briefly allowed ANYONE to repair, reasoning from the \
            \ owner's other remark the same day -- *\"i might forget or never realise there is \
            \ a fee that is stale\"* -- that handing the repair to one party only relocates \
            \ the missing incentive, and that a repair with exactly ONE legal outcome carries \
            \ no discretion to abuse, so it needs no permission. That argument still looks \
            \ sound and it was NOT RULED ON. It was withdrawn on asymmetry: an over-tight \
            \ gate can be loosened by a later round, whereas a permissionless door, once \
            \ live, has already let anyone write -- and widening past an explicit ruling that \
            \ nobody confirmed is not a call this code gets to make. If the owner wants it, \
            \ delete the `(= executor fvt-owner)` conjunct; nothing else changes. \
            \ \
            \ TWO WAYS A FEE GOES STALE, and the second is why the mirror is read here: \
            \   ROW BELOW ITS FLOOR -- the floor derives from the operator's ELITE TIER, and a \
            \     tier can FALL, so a fee legal when set becomes illegal with nobody acting. \
            \   MIRROR DISAGREES WITH ROW -- the payout reads FVT|AgencyFee, not this module's \
            \     row (RPS deploys at 04 and cannot reference DSA at 08, so the fee is carried \
            \     forward). Measured on mainnet 2026-12-06: of five live agencies, TWO \
            \     displayed 49 and 11 while being PAID 1. \
            \ \
            \ THE FLOOR IS A MINIMUM, NOT A TARGET (owner, 2026-12-06): *\"nobody needs to have \
            \ the floor ... if its above the minimum, its okay.\"* 49 against a floor of 46 is \
            \ correct and stays 49. Only a fee BELOW its floor is raised, and only to it."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-RPS:module{AcquisitionRewardPerShareV19} RPS)
                (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
                ;;THE VAULT OWNER, because the REPAIR is his and only his -- owner ruling,
                ;;2026-12-06: *"i as FVT admin, would only be allowed to repair. he is allowed
                ;;to set it within its allowed boundries."* Read the same way every other
                ;;owner gate in this module reads it, through RPS, which owns the row.
                (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (!= operator BAR) "No such agency on this vault")
            (let*
                (
                    ;;THE FEE IS STORED TWICE AND BOTH COPIES ARE CHECKED HERE. <row> is
                    ;;DSA|Agency's, which this module owns and every screen displays; <mirror>
                    ;;is FVT|AgencyFee's, which is what the PAYOUT actually reads
                    ;;(04_RPS.pact, the member-slice split). The mirror exists because RPS
                    ;;deploys at 04 and DSA at 08 -- RPS cannot reference forward, so the fee
                    ;;must be carried to where it is consumed. That is forced by layering and
                    ;;is not going away; what it costs is a second thing that can drift.
                    (row:integer (UR_DSA-AGN|FeePerMille fvt-id score-entity-id))
                    (mirror:integer (ref-RPS::UR_FVT-AF|FeePerMille fvt-id score-entity-id))
                    (floor-pm:integer
                        (UC_AgencyFeeFloor
                            (UC_EliteIndex (ref-DALOS::UR_Elite-Tier-Major operator)
                                           (ref-DALOS::UR_Elite-Tier-Minor operator))))
                    ;;THE ONE LEGAL VALUE, COMPUTED AND NOT CHOSEN: the operator's own stored
                    ;;fee clamped into its own legal range. THE FLOOR IS A MINIMUM, NOT A
                    ;;TARGET (owner, 2026-12-06) -- a 49 against a floor of 46 is correct and
                    ;;stays 49; only a fee BELOW its floor is raised, and only to the floor.
                    (target:integer
                        (if (< row floor-pm)
                            floor-pm
                            (if (> row DSA_FEE_MAX) DSA_FEE_MAX row)))
                    ;;STALE IN EITHER OF THE TWO WAYS A FEE CAN GO WRONG, and both are real:
                    ;;  <row> drifted out of range -- the floor comes from the operator's
                    ;;    ELITE TIER and a tier can FALL, so a fee legal when set becomes
                    ;;    illegal with nobody having acted;
                    ;;  <mirror> disagrees with <row> -- measured on mainnet 2026-12-06,
                    ;;    MythicUnicorn displayed 49 and was PAID 1, MultiMarketTranzactions
                    ;;    displayed 11 and was paid 1. Two of the five live agencies.
                    (stale:bool (or (!= row target) (!= mirror target)))
                )
                ;;TWO ACTIONS, AND ONLY ONE OF THEM IS A CHOICE. Owner ruling, 2026-12-06:
                ;;*"i as FVT admin, would only be allowed to repair. he is allowed to set it
                ;;within its allowed boundries."*
                ;;
                ;;THE REPAIR IS THE VAULT OWNER'S, exactly as ruled. `(= executor fvt-owner)`
                ;;is that clause and nothing more.
                ;;
                ;;A PERMISSIONLESS VERSION WAS BUILT AND WITHDRAWN -- kept here because the
                ;;argument is worth preserving and because it was never ruled on either way.
                ;;It reasoned from the owner's other remark the same day, *"i might forget or
                ;;never realise there is a fee that is stale"*: giving the repair to one party
                ;;only relocates the missing incentive, and a repair with exactly ONE legal
                ;;outcome -- computed here, not supplied -- carries no discretion to abuse,
                ;;since whoever sends it the same number is written. That is the same argument
                ;;that makes `C_RecomputeCapture` permissionless, and it still looks sound.
                ;;
                ;;IT WAS WITHDRAWN ON ASYMMETRY, NOT ON MERIT. An over-tight gate is loosened
                ;;by a later round at the cost of one conjunct; a permissionless door, once
                ;;live, has ALREADY let anyone write, and Pact cannot un-grant that. Widening
                ;;past an explicit ruling nobody confirmed is not a call to make on the
                ;;deploying side of that asymmetry. To adopt it, delete the
                ;;`(= executor fvt-owner)` conjunct below -- nothing else in this capability
                ;;changes, and `<<V60-04>>` pins which variant is live.
                ;;
                ;;WHY A REPAIR PATH IS NEEDED AT ALL, and it is not a weakening of the
                ;;operator-only rule: a stored fee can become ILLEGAL without anybody acting.
                ;;The floor is derived from the operator's ELITE TIER, and a tier can fall --
                ;;so a fee that was conforming when set drops below its own floor the moment
                ;;the operator loses standing. The same happened to the whole farm when this
                ;;rule itself changed. Without a repair the agency is stuck charging an amount
                ;;the protocol forbids and only the operator could fix it, which is precisely
                ;;the party with no incentive to.
                ;;
                ;;THE OWNER CANNOT SET A NUMBER, ONLY RESTORE ONE. <target> is computed above
                ;;from the stored row and the operator's floor; the repair branch demands
                ;;`fee-per-mille` EQUAL it. So an owner facing a 0.3% fee under a 0.5% floor
                ;;may write 0.5% and nothing else -- not 5%, not 0.4%, not a number they
                ;;prefer. Terms stay the operator's; conformance is the farm's. That single
                ;;legal outcome is why the branch is safe to hand to a party with an interest
                ;;in the fee being HIGH: there is no discretion in it to capture.
                (enforce
                    (or (= executor operator)
                        (and stale
                             (and (= executor fvt-owner) (= fee-per-mille target))))
                    (format
                        "Only the agency's own operator may SET its fee. Only the vault OWNER may REPAIR a stale one, and only to {} per mille (row {}, mirror {}, floor {})"
                        [target row mirror floor-pm]))
            )
            ;;THE OPERATOR'S TIER, PASSED EXPLICITLY, on BOTH paths -- the floor belongs to
            ;;whoever RUNS the agency, never to whoever happens to sign. On the repair path
            ;;<executor> is the vault owner and the distinction is load-bearing again, which is
            ;;why this is not simplified to <executor> now that the common case has them equal.
            (UEV_AgencyFeeAllowed operator fee-per-mille)
            ;;<executor>, because either actor may legitimately be the signer here and the
            ;;canon proves the one that acted (StoicSyntax 2.2).
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>CLOSE-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string)
        @doc "OPERATOR-only: wind an agency down. Enforces the vault is live, the agency exists and \
            \ is OPEN, and that <executor> is its operator (+ signs). \
            \ \
            \ NOT the FVT owner, and that asymmetry is deliberate. CORRECTED 2026-12-06: this \
            \ used to say \"the vault owner sets the FEE (DSA|C>SET-AGENCY-FEE), because the fee \
            \ is a term of the farm\" -- that gate is now OPERATOR-only too, so the sentence \
            \ cited a contrast that no longer exists. The COLLATERAL is \
            \ the operator's own property, locked by their own choice when they opened, so only \
            \ they may decide to take it back. A vault owner who could close agencies could \
            \ confiscate the use of other people's assets at will."
        @event
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS)
              (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id)))
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (not (UR_DSA-AGN|Closed fvt-id score-entity-id)) "Agency is already closed")
            (enforce (= executor operator) "Only the agency's own operator may close it")
            (ref-DALOS::CAP_EnforceAccountOwnership operator)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>REOPEN-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "OPERATOR-only: bring a closed agency back. Enforces the vault is live, the agency is \
            \ CLOSED, <executor> is its operator (+ signs), and the fee is in range. \
            \ \
            \ WHY THIS EXISTS AT ALL, rather than just opening again: admission \
            \ (FVT|XE>ADMIT-DELEGATION) requires all three fvt-links BAR, and an fvt-link is \
            \ written ONCE and never cleared. A closed agency's scores can therefore NEVER be \
            \ re-admitted. Reopening is not admission -- it is re-ENABLING the member that was \
            \ never removed, and re-stamping the floor on the pool that was never deleted. \
            \ \
            \ That constraint is what makes reuse mandatory rather than merely economical: if a \
            \ reopen minted a fresh triplet it would add three more permanent fvt-links to the \
            \ vault every cycle, and the vault's score-entity count is exactly what the open \
            \ flow's stake leg scans."
        @event
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS)
              (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id)))
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (UR_DSA-AGN|Closed fvt-id score-entity-id) "Agency is not closed")
            (enforce (= executor operator) "Only the agency's own operator may reopen it")
            (UEV_AgencyFeeAllowed executor fee-per-mille)
            (ref-DALOS::CAP_EnforceAccountOwnership operator)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|A>ORACLE-WRITE (fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        @doc "The delegated oracle writes an agency's daily {nodes, uptime}. Enforces the registered oracle guard \
            \ (DSA|OracleAuth), the score entity is a delegation member, nodes non-negative, uptime in \
            \ [DSA_UPTIME_MIN, DSA_UPTIME_FULL]. Composes P|SECURE-CALLER for the recompute + FVT capture write."
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (enforce-guard (UR_DSA-ORA|Guard fvt-id))
            (enforce (ref-RPS::UR_FVT-SEL|Delegation fvt-id score-entity-id) "Score entity is not a delegation member")
            (enforce (fold (and) true
                [ (>= nodes 0)
                  (>= uptime DSA_UPTIME_MIN)
                  (<= uptime DSA_UPTIME_FULL) ]) "Oracle values out of range (nodes >= 0, uptime 0..1000)")
            (compose-capability (P|SECURE-CALLER))
        
        ))
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_EmptyCumulator ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )
    ;;
    ;; [UDC] construct
    (defun UDC_DSA|Template:object{AcquisitionSchemasV12.DSA|Template}
        (model-id:string unit-score:integer active:bool fvt-id:string)
        @doc "Core constructor for object{AcquisitionSchemasV12.DSA|Template}."
        {"model-id"            : model-id
        ,"unit-score"          : unit-score
        ,"active"              : active
        ,"fvt-id"              : fvt-id}
    )
    (defun UDC_DSA|Agency:object{AcquisitionSchemasV12.DSA|Agency}
        (operator-konto:string fee-per-mille:integer nodes:integer uptime:integer fvt-id:string score-entity-id:string)
        @doc "Core constructor for object{AcquisitionSchemasV12.DSA|Agency}."
        {"operator-konto" : operator-konto
        ,"fee-per-mille"  : fee-per-mille
        ,"nodes"          : nodes
        ,"uptime"         : uptime
        ;;A NEWLY ADMITTED AGENCY IS OPEN, and unnamed beyond its score ids. `display-name` BAR
        ;;means "derive the label from the triplet's rung stem", which is what every agency issued
        ;;before 2026-11-24 does and what the UI already did on its own.
        ,"closed"         : false
        ,"display-name"   : BAR
        ,"fvt-id"         : fvt-id
        ,"score-entity-id": score-entity-id}
    )
    (defun UDC_DSA|OperatorAgency:object{AcquisitionSchemasV12.DSA|OperatorAgency}
        (score-entity-id:string pool-id:string fvt-id:string operator-konto:string)
        @doc "Core constructor for object{AcquisitionSchemasV12.DSA|OperatorAgency} — the reuse \
            \ index a reopen reads to find the triplet and pool it must pick back up."
        {"score-entity-id" : score-entity-id
        ,"pool-id"         : pool-id
        ,"fvt-id"          : fvt-id
        ,"operator-konto"  : operator-konto}
    )
    (defun UDC_DSA|OracleAuth:object{AcquisitionSchemasV12.DSA|OracleAuth}
        (oracle-guard:guard fvt-id:string)
        @doc "Core constructor for object{AcquisitionSchemasV12.DSA|OracleAuth}."
        {"oracle-guard" : oracle-guard
        ,"fvt-id"       : fvt-id}
    )
    ;;{5.2}  Compute [UC]
    ;; [UC]  compute
    (defun UCk_Agency:string (fvt-id:string score-entity-id:string)
        @doc "Composite key for DSA|T|Agency: fvt-id | score-entity-id."
        (concat [fvt-id BAR score-entity-id])
    )
    (defun UCk_OperatorAgency:string (fvt-id:string operator-konto:string)
        @doc "Composite key for DSA|T|OperatorAgency: fvt-id | operator-konto. One row per \
            \ (vault, operator) is the whole anti-respawn rule, expressed as a key."
        (concat [fvt-id BAR operator-konto])
    )
    (defun UC_EliteIndex:integer (major:integer minor:integer)
        @doc "The ELITE BRACKET INDEX, 0..49, from a tier's major and minor. \
            \ \
            \     index = 0                      when major = 0  (tiers 0.0 and 0.1) \
            \     index = (major - 1) * 7 + minor  otherwise      (1.1 -> 1 ... 7.7 -> 49) \
            \ \
            \ IT MIRRORS `U|ATS::UDC_Elite`'s OWN LAYOUT rather than re-deriving one. That \
            \ function walks CT_ET as eight class-1 entries (tiers 0.0, 0.1, 1.1..1.7) then \
            \ seven groups of seven, so bracket i>=1 is major 1+(i-1)/7, minor ((i-1)%7)+1 -- \
            \ this is that mapping read backwards, and the two must agree or a fee floor and \
            \ the DEB it is supposed to track would drift apart. \
            \ \
            \ CLAMPED AT BOTH ENDS. A major above 7 or a minor above 7 is not representable \
            \ and must not be allowed to produce an index past 49, because 50 - 50 = 0 would \
            \ be a fee of zero -- which DSA_FEE_MIN exists to forbid and which the module \
            \ treats as `never set`."
        (let
            (
                (ma:integer (if (< major 0) 0 (if (> major 7) 7 major)))
                (mi:integer (if (< minor 1) 1 (if (> minor 7) 7 minor)))
            )
            (if (= ma 0) 0 (+ (* (- ma 1) 7) mi))
        )
    )

    (defun UC_AgencyFeeFloor:integer (elite-index:integer)
        @doc "The lowest fee-per-mille an operator at <elite-index> may charge: \
            \ DSA_FEE_FLOOR_BASE - index, i.e. 50pm (5.0%) at index 0 down to 1pm (0.1%) at \
            \ index 49. \
            \ \
            \ THE FLOOR IS A FLOOR AND NOT A FEE. It bounds what may be SET; it does not move \
            \ an existing fee, and nothing re-applies it when a tier later falls (see \
            \ A-FEE-7). Continuous enforcement would need a cron and a reason; the UI shows \
            \ the violation instead. \
            \ \
            \ CLAMPED TO DSA_FEE_MIN so that an out-of-range index can never authorise a fee \
            \ the module otherwise forbids -- the clamp in UC_EliteIndex already prevents it, \
            \ and this is the second lock on the same door because the cost of the two \
            \ disagreeing is a free agency."
        (let
            (
                (f:integer (- DSA_FEE_FLOOR_BASE elite-index))
            )
            (if (< f DSA_FEE_MIN) DSA_FEE_MIN f)
        )
    )

    (defun UC_CaptureWeight:decimal (capture-units:decimal uptime:integer)
        @doc "The capture-weight (inject numerator) = capture-units × uptime / DSA_UPTIME_FULL. Uptime is a \
            \ per-mille [0..1000]; /1000 is exact in decimal, so no rounding is needed."
        (* capture-units (/ (dec uptime) (dec DSA_UPTIME_FULL)))
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;; [UR]  read
    (defun UR_DSA-TMP|Template:object{AcquisitionSchemasV12.DSA|Template} (fvt-id:string)
        @doc "Reads the full DSA template row for a vault."
        (read DSA|T|Template fvt-id)
    )
    (defun UR_DSA-TMP|ModelId:string (fvt-id:string)
        @doc "Reads the score-entity model-id bound to a DSA vault."
        (at "model-id" (read DSA|T|Template fvt-id ["model-id"]))
    )
    (defun UR_DSA-TMP|UnitScore:integer (fvt-id:string)
        @doc "Reads the unit-score (quintessence per capture unit; open gate = unit-score/2) for a DSA vault."
        (at "unit-score" (read DSA|T|Template fvt-id ["unit-score"]))
    )
    (defun UR_DSA-TMP|Active:bool (fvt-id:string)
        @doc "Reads whether a DSA vault template is active."
        (at "active" (read DSA|T|Template fvt-id ["active"]))
    )
    (defun UR_DSA-AGN|Agency:object{AcquisitionSchemasV12.DSA|Agency} (fvt-id:string score-entity-id:string)
        @doc "Reads the full agency row (absent ⇒ defaults: no operator, min fee, no nodes, full uptime)."
        (with-default-read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)
            {"operator-konto": "", "fee-per-mille": DSA_FEE_MIN, "nodes": 0, "uptime": DSA_UPTIME_FULL
            ,"fvt-id": fvt-id, "score-entity-id": score-entity-id}
            {"operator-konto":= op, "fee-per-mille":= fee, "nodes":= n, "uptime":= u, "fvt-id":= fid, "score-entity-id":= seid}
            (UDC_DSA|Agency op fee n u fid seid)
        )
    )
    (defun UR_DSA-AGN|Operator:string (fvt-id:string score-entity-id:string)
        @doc "Reads an agency's operator konto."
        (at "operator-konto" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    ;;THE REUSE INDEX — read with `with-default-read` so "no row" is an ANSWER (this operator has
    ;;never opened here) rather than an abort. That is the normal case for every account on earth.
    (defun URC_DsaOperatorHasAgency:bool (fvt-id:string operator-konto:string)
        @doc "Has this account already opened an agency on this vault? One per (vault, operator), \
            \ ever -- see DSA|OperatorAgency for why the rule exists and what it does not stop."
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"score-entity-id" : BAR} {"score-entity-id" := sid} (!= sid BAR))
    )
    (defun UR_DSA-OPA|ScoreEntityId:string (fvt-id:string operator-konto:string)
        @doc "The triplet this operator opened on this vault — what a REOPEN picks back up. BAR if none."
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"score-entity-id" : BAR} {"score-entity-id" := v} v)
    )
    (defun UR_DSA-OPA|PoolId:string (fvt-id:string operator-konto:string)
        @doc "Their agency pool — reused on reopen rather than minted again. BAR if none."
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"pool-id" : BAR} {"pool-id" := v} v)
    )
    (defun UR_DSA-AGN|Closed:bool (fvt-id:string score-entity-id:string)
        @doc "Is this agency wound down? Default FALSE, which is what every agency admitted \
            \ before 2026-11-24 is -- the field did not exist and they are all open."
        ;;`contains`, not `with-default-read` -- see 03_AQP.pact's note on the same correction.
        ;;The row exists for every pre-2026-11-24 agency and lacks this column; the BINDING is
        ;;what raises, so the default never applies.
        (let ((row:object (try {} (read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)))))
            (if (contains "closed" row) (at "closed" row) false))
    )
    (defun UR_DSA-AGN|DisplayName:string (fvt-id:string score-entity-id:string)
        @doc "The agency's label, or BAR to fall back to the triplet's rung stem."
        (let ((row:object (try {} (read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)))))
            (if (contains "display-name" row) (at "display-name" row) BAR))
    )
    (defun UR_DSA-AGN|FeePerMille:integer (fvt-id:string score-entity-id:string)
        @doc "Reads an agency's flat operator fee (per-mille, on delegators only)."
        (at "fee-per-mille" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-AGN|Nodes:integer (fvt-id:string score-entity-id:string)
        @doc "Reads an agency's oracle node count (the capture-unit cap)."
        (at "nodes" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-AGN|Uptime:integer (fvt-id:string score-entity-id:string)
        @doc "Reads an agency's oracle uptime promile (1..1000)."
        (at "uptime" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-ORA|Guard:guard (fvt-id:string)
        @doc "Reads the delegated oracle-write guard for a DSA vault."
        (at "oracle-guard" (read DSA|T|OracleAuth fvt-id ["oracle-guard"]))
    )
    (defun URC_DsaTemplateExists:bool (fvt-id:string)
        @doc "True when a DSA vault template exists for this FVT."
        (with-default-read DSA|T|Template fvt-id {"fvt-id" : BAR} {"fvt-id" := f} (!= f BAR))
    )
    (defun URC_DsaTemplateActive:bool (fvt-id:string)
        @doc "True when a DSA vault template exists AND is active."
        (with-default-read DSA|T|Template fvt-id {"fvt-id" : BAR, "active" : false} {"fvt-id" := f, "active" := a} (and (!= f BAR) a))
    )
    (defun URC_AgencyQuintessence:decimal (score-entity-id:string)
        @doc "An agency's total quintessence = Σ total-base-score over EVERY member score of the \
            \ entity (staked collectable × the model's nonce values): three rungs for a triplet, \
            \ one for a single score. The open gate + the capture divisor read this. \
            \ \
            \ THE FIFTH HARDCODED TRIPLET SITE, and the one that proves the other four were \
            \ found by luck. It summed bronze+silver+golden unconditionally, and because the \
            \ OPEN GATE reads it, a single-score agency got all the way through -- pool issued, \
            \ score minted, member admitted, delegation flipped on, collateral STAKED -- and \
            \ then died in `UEV_OpenGate` on a bare read of SCR|T|Triplet for a row that was \
            \ never written. Everything reverted, so nothing was lost; what was lost was the \
            \ reason, which named a triplet table the operator had not asked for. \
            \ \
            \ Found by the END-TO-END single-score test (`dsa-two-agencies` <<2A-32>>..), not by \
            \ grepping: the four earlier sites were each reachable from a signature or a write \
            \ path, and this one is reachable only by actually opening. Four of RPS's apparent \
            \ twins turned out to be already correct -- they branch on score-entity-type and \
            \ have a single-score arm -- which is why a grep for the rung readers finds more \
            \ noise than signal."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (fold (+) 0.0
                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreTotalBaseScore sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun UR_DSA-ADM|Row:object{DSA|AgencyAdmin}
        (fvt-id:string score-entity-id:string)
        @doc "The administrative overlay for an agency, or the UNSET default when no row exists. \
            \ \
            \ `with-default-read` AND NOT `read`, and this is the entire reason the overlay is \
            \ its own TABLE rather than three columns on DSA|Agency: every agency that already \
            \ exists has no row here, and a missing row is a legitimate answer meaning `nothing \
            \ has been overridden`. A column added to the live agency table would have left \
            \ those same agencies with an absent FIELD, which `with-default-read` does NOT \
            \ cover -- it defaults an absent ROW -- so it would have needed a backfill over \
            \ every agency on chain. This needs none."
        (with-default-read DSA|T|AgencyAdmin (UCk_Agency fvt-id score-entity-id)
            { "admin-name"      : BAR
            , "slot-limit"      : DSA_SLOTS_UNSET
            , "topup-pct"       : 0
            , "fvt-id"          : fvt-id
            , "score-entity-id" : score-entity-id }
            { "admin-name"      := an
            , "slot-limit"      := sl
            , "topup-pct"       := tp
            , "fvt-id"          := f
            , "score-entity-id" := se }
            { "admin-name"      : an
            , "slot-limit"      : sl
            , "topup-pct"       : tp
            , "fvt-id"          : f
            , "score-entity-id" : se })
    )

    (defun URC_AgencyDisplayName:string (fvt-id:string score-entity-id:string)
        @doc "THE NAME A UI SHOULD SHOW, resolved outermost-first through three layers: \
            \ \
            \   1. the VAULT OWNER's administrative name   (DSA|AgencyAdmin.admin-name) \
            \   2. the OPERATOR's own label                (DSA|Agency.display-name) \
            \   3. the triplet's score-id stem             (derived, always exists) \
            \ \
            \ EACH LAYER IS A DIFFERENT PERSON'S OPINION, which is why they stack rather than \
            \ overwrite. The operator names their own agency; the vault owner may override \
            \ what their own vault displays WITHOUT editing the operator's choice, so the true \
            \ name stays readable (a UI shows it on hover) and the override is visibly an \
            \ override rather than a rewrite of history. \
            \ \
            \ BAR IS THE SENTINEL AT BOTH LEVELS, reusing DSA|Agency.display-name's own \
            \ convention rather than inventing a second spelling of `unset` for the same \
            \ question. \
            \ \
            \ LAYER 3 IS DERIVED HERE, AND THE ARGUMENT FOR NOT DOING SO WAS WRONG. This \
            \ docstring used to read \"LAYER 3 IS RETURNED AS BAR AND DERIVED BY THE CALLER, \
            \ which is not a gap\" -- on the grounds that re-deriving the stem on chain would \
            \ charge gas for a string parser and create a SECOND definition of the stem that \
            \ could disagree with the client's. \
            \ \
            \ BOTH HALVES FAILED IN PRACTICE. The function returned BAR for every agency \
            \ whose owner had set no override -- which is nearly all of them -- so a caller \
            \ could not tell \"no name is set\" from \"this reader does not answer that\", and \
            \ every client fell back to its own stem derivation unconditionally. The result \
            \ was the failure the three layers exist to prevent: a vault owner set \
            \ `admin-name` and NOTHING displayed it, because no screen was asking a reader \
            \ that answered BAR 4 times in 5. Measured on mainnet 2026-12-05 -- \
            \ CustodiansVault's `AProfitableStakeTheLowestFeeEver` carried \
            \ `admin-name: \"MythicUnicorn\"` and every surface showed the stem. \
            \ \
            \ AND THE TWO-DEFINITIONS RISK WAS BACKWARDS: leaving layer 3 to the caller is \
            \ what guarantees one definition PER CLIENT. Owner ruling, 2026-12-05: \
            \ *\"the pact code had to be made to return the original name if no admin name is \
            \ set.\"* This now ALWAYS answers a name, so a client needs no fallback and cannot \
            \ have a divergent one. \
            \ \
            \ THE STEM, MECHANICALLY: split the entity id on `|`, drop the `T` marker, take \
            \ each rung's segment before its first `-`, and return the LONGEST COMMON PREFIX \
            \ of those. `T|<Name>Bronze-sfx|<Name>Silver-sfx|<Name>Golden-sfx` therefore gives \
            \ <Name>, and a SINGLE score gives its own name -- the one-element fold is the \
            \ identity, so single-score entities need no branch. \
            \ \
            \ LONGEST COMMON PREFIX AND NOT \"TRIM THE WORD BRONZE\", because the rung words \
            \ are a convention of how these were minted and not a guarantee. A triplet \
            \ assembled from three unrelated scores has no stem, the prefix collapses to the \
            \ empty string, and the ENTITY ID is returned instead -- ugly, and honest, which \
            \ is the right way round. A guessed name would put a label on screen that matches \
            \ nothing a user can search for. \
            \ \
            \ VERIFIED against mainnet before it was written, all five shapes: triplet -> \
            \ stem, single score -> stem, three unrelated rungs -> the id, one-rung triplet \
            \ -> stem, empty -> empty."
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (admin:string (at "admin-name" (UR_DSA-ADM|Row fvt-id score-entity-id)))
                (own:string (UR_DSA-AGN|DisplayName fvt-id score-entity-id))
            )
            (if (!= admin BAR)
                admin
                (if (!= own BAR)
                    own
                    ;;1 -- Layer 3. Split the entity id and keep the rungs, discarding the
                    ;;     `T` marker a triplet carries and a single score does not.
                    (let*
                        (
                            (rungs:[string]
                                (filter (lambda (x:string) (!= x "T"))
                                        (ref-U|LST::UC_SplitString "|" score-entity-id)))
                            ;;2 -- Each rung's name part: everything before its FIRST `-`.
                            ;;     Taking segment 0 rather than dropping the last is what makes
                            ;;     a suffix containing `-` (`..-PV-YYaQGt-UF`) harmless.
                            (stems:[string]
                                (map (lambda (r:string)
                                        (at 0 (ref-U|LST::UC_SplitString "-" r)))
                                     rungs))
                            ;;3 -- Longest common prefix of those names. The inner fold counts
                            ;;     the leading matching characters and stops at the first
                            ;;     mismatch; `stop` is carried because Pact has no take-while.
                            (stem:string
                                (if (= 0 (length stems))
                                    ""
                                    (fold
                                        (lambda (acc:string nxt:string)
                                            (take
                                                (at "n"
                                                    (fold
                                                        (lambda (c:object same:bool)
                                                            (if (at "stop" c)
                                                                c
                                                                (if same
                                                                    {"n"    : (+ 1 (at "n" c))
                                                                    ,"stop" : false}
                                                                    {"n"    : (at "n" c)
                                                                    ,"stop" : true})))
                                                        {"n" : 0, "stop" : false}
                                                        (zip (lambda (x:string y:string)
                                                                (= x y))
                                                             (str-to-list acc)
                                                             (str-to-list nxt))))
                                                acc))
                                        (at 0 stems)
                                        stems)))
                        )
                        ;;4 -- No shared stem means no name to derive; the id is the honest answer.
                        (if (= 0 (length stem)) score-entity-id stem)
                    )
                )
            )
        )
    )

    (defun URC_OperatorBaseScore:decimal (fvt-id:string score-entity-id:string)
        @doc "The OPERATOR's OWN bare score inside their agency -- their stake, excluding every \
            \ delegator's. Summed over the entity's member scores on the agency's own pool, so \
            \ a triplet counts all three rungs and a single score counts one. \
            \ \
            \ BASE AND NOT DEB, like everything that decides capacity. Boosts raise what a \
            \ stake EARNS and never what it OCCUPIES -- see URC_AgencyQuintessence."
        ;;THE SAME SHAPE AS URC_AgencyQuintessence, one level down: that function sums
        ;;ScoreTotalBaseScore over the entity's members, this sums ONE USER's base over the same
        ;;members. Mapping the per-score reader is EXACTLY what AQP-DOM's own
        ;;URC_TripletUserBaseSum does internally (bronze + silver + golden, each through its own
        ;;ScoreAqpoolLink), so this needs no score-entity-TYPE and no AQP-DOM modref -- it works
        ;;for a triplet and a single score by construction rather than by a branch that could be
        ;;given the wrong type.
        ;;
        ;;EACH MEMBER'S OWN POOL LINK, not one pool for all three. The rungs of a triplet are
        ;;separately employed, and reading them against a single pool id is the defect that
        ;;would show as a silent zero for two of three rungs.
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
            )
            (fold (+) 0.0
                (map (lambda (sid:string)
                        (ref-SCR::UR_U-SCR|UserScoreBaseScore operator
                            (ref-SCR::UR_SCR|ScoreAqpoolLink sid) sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )

    (defun URC_AgencyAdmissionCap:decimal (fvt-id:string score-entity-id:string)
        @doc "THE MOST BARE SCORE THIS AGENCY WILL ADMIT. The slot economy, in one number. \
            \ CT_DSA_NO_CAP (-1.0) means UNCAPPED -- anyone may stake as much as they like. \
            \ \
            \ ORACLE ON -- the operator declares the slots: \
            \     cap = slot-limit x unit-score  +  topup-pct x unit-score / 100 \
            \ `slot-limit` UNSET (0) answers CT_DSA_NO_CAP, per the owner: *\"If he doesnt set \
            \ it, there is no upper limit. anyone can stake as much as they want, but he only \
            \ captures for that many units the oracle reports its running.\"* So an undeclared \
            \ agency still admits freely and simply earns on min(raw, nodes). The topup is a \
            \ percentage of ONE unit (1..99), never of the total, so it cannot manufacture a \
            \ slot the oracle was never asked to attest. \
            \ \
            \ ORACLE OFF -- the operator's Elite tier decides, and ONLY for strangers: \
            \     cap = operator-own-base  +  (1 + ET_index) x unit-score \
            \ Owner: *\"the cap is only that which is decided by his elite tier. What he stakes \
            \ isnt really included in the cap we verify towards.\"* The operator's own stake is \
            \ therefore ADDED to the cap rather than counted against it -- which is the same \
            \ sentence expressed as a number a single comparison can use. A tier-0 operator \
            \ admits one unit of strangers; tier 7.7 admits fifty. `topup-pct` is IGNORED here. \
            \ \
            \ MEASURED IN BARE SCORE, NOT UNITS, AND THAT IS THE DIFFERENCE BETWEEN A CAP AND A \
            \ LEAK. Units are floor(base / unit-score), so a cap compared in units would let a \
            \ delegator add unit-score - 1 of base on every stake without the count ever moving. \
            \ The comparison has to happen in the quantity that accumulates. \
            \ \
            \ IT CAN SIT BELOW THE CURRENT TOTAL and that is legal: lowering a slot-limit, \
            \ dropping a topup or losing Elite tier BLOCKS new stake and evicts nobody."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (let
                (
                    (unit:decimal (dec (UR_DSA-TMP|UnitScore fvt-id)))
                )
                (if (ref-RPS::UR_ExternalOracle)
                    (let
                        (
                            (adm:object{DSA|AgencyAdmin}
                                (UR_DSA-ADM|Row fvt-id score-entity-id))
                        )
                        (let
                            (
                                (slots:integer (at "slot-limit" adm))
                            )
                            (if (= slots DSA_SLOTS_UNSET)
                                CT_DSA_NO_CAP
                                (+ (* (dec slots) unit)
                                   (/ (* (dec (at "topup-pct" adm)) unit) 100.0)))
                        )
                    )
                    (let
                        (
                            (ref-DALOS:module{OuronetDalosV4} DALOS)
                            (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
                        )
                        (+ (URC_OperatorBaseScore fvt-id score-entity-id)
                           (* (dec (+ 1 (UC_EliteIndex (ref-DALOS::UR_Elite-Tier-Major operator)
                                                       (ref-DALOS::UR_Elite-Tier-Minor operator))))
                              unit))
                    )
                )
            )
        
        ))

    (defun URC_CaptureUnits:decimal (fvt-id:string score-entity-id:string)
        @doc "How many whole capture units this agency currently commands. \
            \ \
            \   external-oracle ON   min(⌊Q / unit-score⌋, nodes) -- the stake supports \
            \                        ⌊Q/unit-score⌋ units, CAPPED by the attested node count. \
            \   external-oracle OFF  ⌊Q / unit-score⌋ -- the stake alone decides. \
            \ \
            \ THE `OFF` BRANCH WAS SPECIFIED AND NEVER IMPLEMENTED, fixed 2026-11-22. \
            \ `DSA-DELEGATED-STAKING-DESIGN.md` Sec3 is explicit: \"if OFF, the node/uptime \
            \ check is disabled: capture-units = ⌊Q/unit-score⌋, uptime = 1000, no expiry\". \
            \ This function capped by `nodes` UNCONDITIONALLY, and the per-FVT `oracle-on` flag \
            \ the spec names is WRITTEN (`XE_SetFvtOracleOn`) and never READ. \
            \ \
            \ HOW THE HALF WENT MISSING. The per-FVT flag was later globalised into \
            \ `FVT|DsaOracleConfig.external-oracle`, and that move carried the EXPIRY half \
            \ (`URC_MemberEffectiveCapture` zeroes a stale member) while leaving the NODE-CAP \
            \ half behind. The switch therefore turned off freshness and not oracling. \
            \ \
            \ WHY IT WAS INVISIBLE. Every test opens an agency and then WRITES AN ORACLE, so \
            \ `nodes` was never 0 at the moment capture was read. The defect only appears in \
            \ the configuration the switch exists to serve -- a vault running with no reporter \
            \ at all -- where every agency stakes correctly and captures ZERO. Found on \
            \ mainnet: `AncientHoldings` opened with Q=369,920 (18 units' worth) and \
            \ capture-units 0. \
            \ \
            \ RECOMPUTE IS NOT AUTOMATIC. `capture-units` is STORED, refreshed on a stake, an \
            \ unstake or an oracle write. An agency that opened before this fix keeps its \
            \ stale 0 until one of those happens -- or until anyone calls the permissionless \
            \ `C_RecomputeCapture`, which exists for exactly this."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (let
                (
                    (raw:integer (floor (/ (URC_AgencyQuintessence score-entity-id) (dec (UR_DSA-TMP|UnitScore fvt-id)))))
                )
                (if (ref-RPS::UR_ExternalOracle)
                    (let
                        (
                            (nodes:integer (UR_DSA-AGN|Nodes fvt-id score-entity-id))
                        )
                        (dec (if (< raw nodes) raw nodes))
                    )
                    (dec raw)
                )
            )
        
        ))
    ;; [URH] heavy-read
    ;;
    ;;THE ENUMERATORS THE THREE DSA TABLES NEVER HAD, and their absence is why the delegated
    ;;screens render "No reader answers this yet". All three tables are KEYED -- Template and
    ;;OracleAuth by <FVT-ID>, Agency by <FVT-ID>|<Score-Entity-ID> -- so nothing outside this
    ;;module could ask what exists. Every per-field reader below them already works; there was
    ;;simply no way to obtain the ids to call them WITH.
    ;;
    ;;THEY LIVE HERE RATHER THAN IN THE READ MODULE, and that is the whole design decision.
    ;;`O-UI-THIRTEEN` states the rule it follows: a CROSS-MODULE `keys` has to be quarantined in
    ;;a `URH_` nothing calls -- it needs `--allowReadsInLocal`, it cannot sit inside a `try`
    ;;(which runs read-only, where `keys` is disallowed), and `_conformance.py` tolerates one
    ;;only while the containing function has ZERO Pact callers. A module's OWN scan carries none
    ;;of that: it is this module's to admin-gate and is freely composable through a modref,
    ;;exactly as `URH_ANK|AllAnchorIds` and `URH_SCR|AllScoreIds` already are.
    ;;
    ;;TWO SHAPES, BOTH COPIED RATHER THAN INVENTED. A flat-keyed table enumerates with bare
    ;;`(keys …)` (`URH_ANK|AllAnchorIds`); a COMPOSITE-keyed one cannot, because filtering by one
    ;;component would mean parsing the key string. For those the house form is
    ;;`(select T [cols] (where "field" (= v)))` over the duplicated Select Keys --
    ;;`URH_AQP|DptfStakesByBeneficiary` is the same problem solved the same way.
    (defun URH_DSA|AllVaultIds:[string] ()
        @doc "Returns all row keys from DSA|T|Template -- every delegation vault."
        (keys DSA|T|Template)
    )
    (defun URH_DSA|AgenciesOfVault:[object] (fvt-id:string)
        @doc "UI: every agency admitted to <fvt-id>. Row: {score-entity-id, operator-konto, \
            \ fee-per-mille, nodes, uptime}. Drives the agency list inside one delegated \
            \ aggregator; `fvt-id` is not echoed because the caller already holds it."
        (map
            (lambda (row:object)
                {"score-entity-id" : (at "score-entity-id" row)
                ,"operator-konto"  : (at "operator-konto" row)
                ,"fee-per-mille"   : (at "fee-per-mille" row)
                ,"nodes"           : (at "nodes" row)
                ,"uptime"          : (at "uptime" row)}
            )
            (select DSA|T|Agency
                ["score-entity-id" "operator-konto" "fee-per-mille" "nodes" "uptime"]
                (where "fvt-id" (= fvt-id)))
        )
    )
    (defun URH_DSA|AgenciesOfOperator:[object] (operator-konto:string)
        @doc "UI: every agency <operator-konto> runs, across ALL vaults. Row: {fvt-id, \
            \ score-entity-id, fee-per-mille, nodes, uptime}. \
            \ \
            \ THE OPERATOR SIDE IS A DIFFERENT QUESTION, not a filter of the one above. The \
            \ 'Mine to run' tab is cross-vault, so deriving it from AgenciesOfVault would mean \
            \ enumerating every vault and every agency in it to keep the few that match -- the \
            \ reconstruct-from-the-other-side cost O-UI-FOURTEEN pays for user scores because \
            \ it has no choice. Here there is a choice: `operator-konto` is a stored column, so \
            \ one `where` answers it directly."
        (map
            (lambda (row:object)
                {"fvt-id"          : (at "fvt-id" row)
                ,"score-entity-id" : (at "score-entity-id" row)
                ,"fee-per-mille"   : (at "fee-per-mille" row)
                ,"nodes"           : (at "nodes" row)
                ,"uptime"          : (at "uptime" row)}
            )
            (select DSA|T|Agency
                ["fvt-id" "score-entity-id" "fee-per-mille" "nodes" "uptime"]
                (where "operator-konto" (= operator-konto)))
        )
    )
    ;; [URCi]   cost readers — single source for exec billing + INFO preview
    ;;   (flat GAS legs; the 3 royalty readers return the GAS leg the exec concats with the custody-move XE_)
    (defun URCi_DefineDelegationVault:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_DefineDelegationVault" "issue-dsa-vault")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_OpenAgency:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "GAS leg for the core admit (C_AdmitAgency); the Talos open flow additionally stakes operator collateral."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|CC_OpenAgency" "issue-dsa-agency")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueAgency:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "GAS preview for the FUSED Talos flow TS02-C3::AQP-DSA|CC_IssueAgency. \
            \ \
            \ FIVE BILLED LEGS, CONCATENATED RATHER THAN SUMMED, and that distinction is the \
            \ whole design. Each leg contributes its OWN cumulator -- its own (interactor, \
            \ ignis) entries -- so this reproduces exactly what execution bills rather than \
            \ re-deriving a total that could drift from it. UDC_ConcatenateOutputCumulators \
            \ appends chains and validates no patron, and UDC_CompressOutputCumulator merges \
            \ same-interactor legs downstream, so mixing the patron-taking legs with \
            \ AQP-POOL::URCi_AddScore (which takes none) is sound. \
            \ \
            \   C_IssueScoreFromModel   500    once   -- 3 scores + SF defs + the triplet \
            \   C_AddScore              243    x3     -- employ bronze/silver/golden \
            \   CC_OpenAgency         2,011    once   -- admit + stake + the terminal gate \
            \   (the pool)                 0    once   -- XE_IssueDelegationPool collects none \
            \                         -----                                                  \
            \                         3,240 IGNIS at current prices \
            \ \
            \ WHY IT DID NOT EXIST UNTIL NOW. PureV38 shipped CC_IssueAgency ahead of its \
            \ preview and the gap was registered in _registry.py's PREVIEW_EXEMPT with a note \
            \ saying it needed its own round. A client then opened an agency with 200 IGNIS, \
            \ saw no cost figure, and the UI could not engage -- billed correctly all along, \
            \ but ~3,040 short with nothing on screen to say so. The fix makes the refusal \
            \ LEGIBLE; it does not make it passable. \
            \ \
            \ ON THE INTERFACE SINCE V60, AND THE REASON IT WAS NOT IS WORTH KEEPING. This \
            \ read: *\"MODULE-ONLY, and forced rather than chosen: DsaV8 is live and a \
            \ deployed interface cannot be changed, so declaring this would mean a V9 bump and \
            \ a cascade for a contract that did not otherwise move.\"* True when written, and \
            \ the exemption was priced honestly against a cascade nobody wanted to buy. \
            \ \
            \ V60 BUYS THAT CASCADE ANYWAY -- DsaV8 -> V9 for the Elite fee floor and the \
            \ admission caps -- so the only thing keeping this off the interface was a cost \
            \ already being paid. A deferral whose reason has expired is just an omission, and \
            \ the repo's rule is that every unprotected reader belongs in its module's \
            \ interface by default. The DOT call from AQP-INFO still works and stays \
            \ registered in _dotpin.py; a module may expose more than its interface declares, \
            \ and now it does not have to."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [ (ref-SCR::URCi_IssueScoreModel "AQP-SCR|C_IssueScoreFromModel" patron [])
                  (ref-AQP::URCi_AddScore [])
                  (ref-AQP::URCi_AddScore [])
                  (ref-AQP::URCi_AddScore [])
                  (URCi_OpenAgency patron []) ]
                output)
        ))
    (defun URCi_RecomputeCapture:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_RecomputeCapture" "recompute-capture")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_SetOracleAuth:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_SetOracleAuth" "set-oracle-auth")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_OracleWrite:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_OracleWrite" "oracle-write")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_WithdrawRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "GAS leg only; exec concats this with the custody-move IGNIS (FVT::XE_WithdrawRoyalty, state-dependent)."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_WithdrawRoyalty" "royalty-dispose")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "GAS leg only; exec concats this with the burn's IGNIS (FVT::XE_BurnRoyalty, state-dependent)."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_BurnRoyalty" "royalty-dispose")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "GAS leg only; exec concats this with the fuel's IGNIS (FVT::XE_FuelRoyalty, state-dependent)."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_FuelRoyalty" "royalty-fuel")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_WithdrawRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string)
        @doc "FULL reconstructed IGNIS ifp of C_WithdrawRoyalty: GAS|WITHDRAW-ROYALTY gas leg + the FVT custody-move \
            \ leg (FVT::URCi_WithdrawRoyaltyCustody mirroring XE_WithdrawRoyalty to the FVT owner). Read-only mirror \
            \ of the exec's UDC_ConcatenateOutputCumulators [gas custody]."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV6} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_WithdrawRoyalty patron [fvt-id]))
                   (ref-RPSC::URCi_WithdrawRoyaltyCustody fvt-id reward-dptf-id (ref-RPS::UR_FVT|OwnerKonto fvt-id)))
            )
        ))
    (defun URCi_BurnRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string)
        @doc "FULL reconstructed IGNIS ifp of C_BurnRoyalty: GAS|BURN-ROYALTY gas leg + the FVT custody-burn leg \
            \ (FVT::URCi_BurnRoyaltyCustody mirroring XE_BurnRoyalty). Read-only mirror of the exec's concat."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV6} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_BurnRoyalty patron [fvt-id]))
               (ref-RPSC::URCi_BurnRoyaltyCustody fvt-id reward-dptf-id))
        ))
    (defun URCi_FuelRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string swpair:string)
        @doc "FULL reconstructed IGNIS ifp of C_FuelRoyalty: GAS|FUEL-ROYALTY gas leg + the FVT custody-fuel leg \
            \ (FVT::URCi_FuelRoyaltyCustody mirroring XE_FuelRoyalty into <swpair>). Read-only mirror of the exec's concat."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV6} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_FuelRoyalty patron [fvt-id]))
               (ref-RPSC::URCi_FuelRoyaltyCustody fvt-id reward-dptf-id swpair))
        ))
    (defun URCi_SetAgencyAdmin:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "Cost of writing an agency's administrative overlay -- the admin name OR the slot \
            \ limit. Shared by both setters because they are the same write."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_SetAgencyAdmin" "set-agency-admin")
                patron (r::URC_IsVirtualGasZero) output)
        ))

    (defun URCi_SetAgencyFee:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_SetAgencyFee" "set-agency-fee")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    ;;{5.4}  Validate [UEV/CAP]
    ;; [UEV] enforce
    (defun URC_DsaOpenGate:decimal (fvt-id:string)
        @doc "The vault's OPEN GATE — `unit-score / 2`, derived and stored nowhere. \
            \ \
            \ Named here because three things now need the same number and a copied expression \
            \ is how two of them end up disagreeing: UEV_OpenGate (the terminal check), the \
            \ floor stamped on an agency pool at open, and the floor re-stamped on reopen. It is \
            \ deliberately NOT configurable -- a settable gate could be raised above the earning \
            \ threshold, leaving agencies unopenable while the vault still looked valid."
        (/ (dec (UR_DSA-TMP|UnitScore fvt-id)) 2.0)
    )
    (defun UEV_DelegationPoolStamped:bool (pool-id:string fvt-id:string)
        @doc "RETIRES THE UNSTAMPED OPEN PATH. A pool admitted as an agency MUST already carry \
            \ its delegation columns, and must carry THIS vault's id. \
            \ \
            \ WHY THIS EXISTS. There were two ways to open an agency and only one stamped the \
            \ pool. `CC_IssueAgency` issues the pool itself (XE_IssueDelegationPool, which \
            \ writes delegation-fvt / -operator / -floor) and then calls `CC_OpenAgency` as its \
            \ fourth leg. `CC_OpenAgency` called DIRECTLY takes a PRE-EXISTING pool and stamps \
            \ nothing -- so an operator could admit an ORDINARY pool as an agency. \
            \ \
            \ THE ADMISSION CAP WAS THE SMALL HALF OF THAT. `UR_AQP|PoolDelegationFloor` reads \
            \ the same column and answers 0.0 for an unstamped pool, and 0.0 short-circuits the \
            \ floor check to true -- so THE OPERATOR'S COLLATERAL WAS NOT LOCKED AT ALL. The \
            \ vacate path (06_VCT) and an ownership branch (03_AQP) read it too. \
            \ \
            \ NOTHING WAS BROKEN ON MAINNET, probed 2026-12-03 rather than assumed: every live \
            \ CustodiansVault agency pool carries delegation-fvt, because all of them were \
            \ issued through CC_IssueAgency. The hole was reachable, not open. \
            \ \
            \ RETIRED BY REFUSAL, NOT BY DELETION, and that is forced rather than chosen: \
            \ CC_IssueAgency COMPOSES CC_OpenAgency instead of reimplementing it -- deliberately, \
            \ so the two cannot drift (the #C9 defect class 20_MTX-SWP's header records). \
            \ Deleting the entrypoint would delete the fourth leg of the path we are keeping. \
            \ Refusing an unstamped pool retires the DANGEROUS call while leaving the \
            \ composition intact, because by its step 4 the pool is already stamped. \
            \ \
            \ IT CHECKS THE VAULT ID AND NOT MERELY `NOT BAR`: a pool stamped for vault A must \
            \ not be admitted as an agency of vault B, which `!= BAR` alone would allow."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
            )
            (enforce
                (= (ref-AQP::UR_AQP|PoolDelegationFvt pool-id) fvt-id)
                (format
                    "Pool {} is not a delegation pool of vault {} -- open an agency with CC_IssueAgency, which issues and stamps the pool in one call. Admitting an unstamped pool would leave the operator's collateral unlocked."
                    [pool-id fvt-id]))
            true
        )
    )

    (defun UEV_PoolAdmission:bool (pool-id:string)
        @doc "After a stake into <pool-id>, enforce the agency's admission cap. A NO-OP on an \
            \ ordinary pool, which is most of them. \
            \ \
            \ CHECKED AFTER THE STAKE, NOT BEFORE, and that is a simplification rather than a \
            \ compromise. A pre-check would have to predict what a stake ADDS -- which depends \
            \ on the asset, the nonces and the score model -- and reimplement the scoring it is \
            \ about to perform. A Pact transaction is atomic, so asserting the POST-STAKE total \
            \ and failing refuses the whole stake exactly as a pre-check would, using the \
            \ number the chain itself just computed instead of a second guess at it. \
            \ \
            \ IT LIVES HERE AND IS CALLED FROM TALOS, and the deploy order is why. The stake \
            \ runs through AQP-POOL (03) and AQP-FVT (05), both of which load BEFORE this \
            \ module (08) and therefore cannot call it. DSA loads after AQP-POOL and can read \
            \ it; Talos loads after everything and can call both. So the LOGIC sits in the one \
            \ module that can see every table it needs, and the CALL sits in the one module \
            \ that can reach the logic. \
            \ \
            \ THE CAP IS NOT STORED, deliberately. In oracle-OFF mode it is a function of the \
            \ operator's own live stake and their Elite tier, both of which move without any \
            \ DSA entrypoint being called -- a cached copy would be stale from the next stake \
            \ onward and there is no event to refresh it on. \
            \ \
            \ A CAP BELOW THE CURRENT TOTAL IS LEGAL and blocks rather than evicts: lowering a \
            \ slot-limit, dropping a topup or losing Elite tier simply means the next stake \
            \ fails. Nobody is unstaked, and a delegator already inside keeps their position."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                (fvt-id:string (ref-AQP::UR_AQP|PoolDelegationFvt pool-id))
            )
            (if (= fvt-id BAR)
                true
                (let
                    (
                        (sid:string
                            (UR_DSA-OPA|ScoreEntityId fvt-id
                                (ref-AQP::UR_AQP|PoolDelegationOperator pool-id)))
                    )
                    (let
                        (
                            (cap:decimal (URC_AgencyAdmissionCap fvt-id sid))
                        )
                        (enforce
                            (or (= cap CT_DSA_NO_CAP)
                                (<= (URC_AgencyQuintessence sid) cap))
                            (format
                                "Agency is full: {} base score staked against an admission cap of {}. Seek an agency with room, or ask this operator to raise its limit."
                                [(URC_AgencyQuintessence sid) cap]))
                        true
                    )
                )
            )
        )
    )

    (defun URC_ScoreEntityDebTotal:decimal (score-entity-id:string)
        @doc "The agency's total DEB score -- the quantity its reward is actually SPLIT by. \
            \ \
            \ THE DEB TWIN OF URC_AgencyQuintessence, and the pair is the whole boost rule in \
            \ two functions: quintessence sums BASE and decides how many units an agency HAS; \
            \ this sums DEB and decides how the reward is SHARED. A boost raises this and not \
            \ that, which is exactly why it earns more without occupying another slot."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (fold (+) 0.0
                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreTotalDebScore sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )

    (defun URC_OperatorDebScore:decimal (fvt-id:string score-entity-id:string)
        @doc "The OPERATOR's own DEB score inside their agency -- the deb twin of \
            \ URC_OperatorBaseScore, and summed the same way: per member score, each through \
            \ its OWN ScoreAqpoolLink, so a triplet's three rungs are read against the three \
            \ pools they are separately employed by rather than one shared id."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
            )
            (fold (+) 0.0
                (map (lambda (sid:string)
                        (ref-SCR::UR_U-SCR|UserScoreDebScore operator
                            (ref-SCR::UR_SCR|ScoreAqpoolLink sid) sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )

    (defun URC_AgencyDilution:object (fvt-id:string score-entity-id:string)
        @doc "THE DILUTION LINE -- how much one unit of score earns here, against a reference \
            \ agency of exactly one unit, no boost and no delegators. 1.0 is that reference. \
            \ \
            \     D_potential = units          x unit-score / S      (uptime forced to full) \
            \     D_live      = capture-weight x unit-score / S      (last reported uptime) \
            \     D_delegator = D_live x (1 - fee) \
            \     D_operator  = D_live x (1 + fee x S_del / S_op) \
            \ \
            \ S IS THE DEB SCORE, not the base, and that is not a slip. Base decides how many \
            \ UNITS an agency has; deb decides how the reward is SPLIT once it arrives \
            \ (RPS::URC_ScoreEntityUserWeight). Dilution is a statement about the split, so it \
            \ divides by the quantity the split divides by -- which is why a boost LOWERS \
            \ dilution: it adds score to share among without adding a unit to share out. \
            \ \
            \ TWO NUMBERS FOR UPTIME, AND BOTH ARE NEEDED (owner ruling, 2026-12-03). D_live \
            \ alone punishes an agency for a transient outage and reads as a worse deal than \
            \ it is; D_potential alone hides a chronically absent operator behind a flattering \
            \ ratio. The GAP between them is the attendance record, which is a figure a \
            \ delegator should see rather than infer. With the oracle OFF they are equal by \
            \ construction -- there is no uptime to report. \
            \ \
            \ D_delegator AND D_operator DERIVE FROM D_live, never from D_potential: a \
            \ delegator earns on what is actually paid. \
            \ \
            \ THE OPERATOR EARNS MORE THAN THE LINE, which is the whole reason this is three \
            \ numbers and not one. They hold score like anyone (D_live on their own stake) AND \
            \ receive the fee on every delegator's share, so their effective rate rises with \
            \ the ratio of delegated score to their own. A high fee on a large delegated book \
            \ can put the operator well above 1.0 while every delegator sits below it. \
            \ \
            \ ZEROES ANSWER 0.0 RATHER THAN DIVIDING. An agency with no score has no dilution \
            \ to report, and an operator with no stake of their own has no rate to quote."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (let*
                (
                    (unit:decimal (dec (UR_DSA-TMP|UnitScore fvt-id)))
                    (units:decimal (URC_CaptureUnits fvt-id score-entity-id))
                    (uptime:integer
                        (if (ref-RPS::UR_ExternalOracle)
                            (UR_DSA-AGN|Uptime fvt-id score-entity-id)
                            DSA_UPTIME_FULL))
                    (weight:decimal (UC_CaptureWeight units uptime))
                    (s-total:decimal (URC_ScoreEntityDebTotal score-entity-id))
                    (s-op:decimal (URC_OperatorDebScore fvt-id score-entity-id))
                    (s-del:decimal (- s-total s-op))
                    (fee:decimal (/ (dec (UR_DSA-AGN|FeePerMille fvt-id score-entity-id)) 1000.0))
                    (d-live:decimal (if (> s-total 0.0) (/ (* weight unit) s-total) 0.0))
                    (d-pot:decimal  (if (> s-total 0.0) (/ (* units  unit) s-total) 0.0))
                )
                { "dilution-live"      : d-live
                , "dilution-potential" : d-pot
                , "dilution-delegator" : (* d-live (- 1.0 fee))
                , "dilution-operator"  : (if (> s-op 0.0)
                                            (* d-live (+ 1.0 (* fee (/ s-del s-op))))
                                            0.0)
                , "capture-units"      : units
                , "capture-weight"     : weight
                , "uptime"             : uptime
                , "deb-score"          : s-total
                , "operator-deb-score" : s-op
                , "fee-per-mille"      : (UR_DSA-AGN|FeePerMille fvt-id score-entity-id) }
            )
        
        ))

    (defun UEV_AgencyFeeAllowed:bool (operator-konto:string fee-per-mille:integer)
        @doc "Enforces the fee bounds AND the Elite floor the OPERATOR's account unlocks. \
            \ \
            \ ONE FUNCTION FOR THREE CALL SITES, and that is the point rather than tidiness. \
            \ A fee can be set at OPEN, at REOPEN and by the vault owner through \
            \ SET-AGENCY-FEE, and the three used to carry three copies of the same bounds \
            \ `enforce`. A floor added to two of three would be a hole nobody could see from \
            \ any one site -- and the third is the one a DIFFERENT person calls. \
            \ \
            \ THE TIER READ IS THE OPERATOR'S, NEVER THE CALLER'S. On SET-AGENCY-FEE the \
            \ executor is the VAULT OWNER, so passing `executor` here would let a tier-7.7 \
            \ vault owner hand a 0.1% fee to a tier-0 operator -- exactly the unbacked cheap \
            \ fee the rule exists to stop. Every caller must pass the agency's \
            \ `operator-konto`. Owner, 2026-12-03: *\"the agency owner aka the agency operator \
            \ ouronet account is what gates the fee. so if bob opens agency and has no elite \
            \ tier, as low as he can set is 5%.\"* \
            \ \
            \ THE CEILING IS UNCONDITIONAL. DSA_FEE_MAX protects the DELEGATOR and no Elite \
            \ standing may raise it; the floor protects the market and Elite standing is \
            \ exactly what lowers it. They are different rules about different people, which \
            \ is why they read as two enforces rather than one range."
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (floor-pm:integer
                    (UC_AgencyFeeFloor
                        (UC_EliteIndex (ref-DALOS::UR_Elite-Tier-Major operator-konto)
                                       (ref-DALOS::UR_Elite-Tier-Minor operator-konto))))
            )
            (enforce (<= fee-per-mille DSA_FEE_MAX)
                (format "Operator fee {} exceeds the maximum {} (50%)" [fee-per-mille DSA_FEE_MAX]))
            (enforce (>= fee-per-mille floor-pm)
                (format
                    "Operator fee {} is below the floor {} that this operator's Elite tier {}.{} allows. A lower fee needs a higher tier."
                    [ fee-per-mille floor-pm
                      (ref-DALOS::UR_Elite-Tier-Major operator-konto)
                      (ref-DALOS::UR_Elite-Tier-Minor operator-konto) ]))
            true
        )
    )

    (defun UEV_AgencyMatchesTemplate:bool (fvt-id:string score-entity-id:string)
        @doc "PureV39 — EVERY AGENCY ON A VAULT IS AN INSTANCE OF THE SAME TEMPLATE: same SHAPE \
            \ (single score or triplet) and same ASSET. Unprotected read+enforce; called from \
            \ DSA|C>OPEN-AGENCY, so both the self-service issue and the bare open pass through it. \
            \ \
            \ OWNER RULING, 2026-11-24: all agencies must have the same asset and the same \
            \ template employed -- and the decision belongs to the vault manager at definition, \
            \ not to whoever opens first. The first agency is not the decider of the score; that \
            \ is decided at the point of issuing the vault. \
            \ \
            \ WHY IT WAS NOT ALREADY TRUE, and why CC_IssueAgency looked like it was. \
            \ FVT|XE>ADMIT-DELEGATION requires only that silver carries SOME aqpool link -- any \
            \ pool, any asset, any model. CC_IssueAgency is nevertheless consistent because it \
            \ DERIVES everything from the template (model -> bronze rung -> collectable-id -> the \
            \ pool it creates), so nothing is passed in and nothing can mismatch. But that is one \
            \ entrypoint's arithmetic, not the vault's rule: CC_OpenAgency takes the pool, the \
            \ triplet and the collectable as ARGUMENTS and cross-checked none of them. A vault's \
            \ invariant has to hold for every door into it. \
            \ \
            \ MATCHED BY DERIVED PROPERTIES, NOT BY IDENTITY, because identity is not recorded: \
            \ neither SCR|Triplet nor SCR|Score carries a back-pointer to the model it was issued \
            \ from. What the model DETERMINES is checkable -- the shape it mints and the asset its \
            \ scores are defined over -- and those two are exactly what same-template-same-asset \
            \ means operationally. \
            \ \
            \ SINGLE SCORES ARE FIRST-CLASS HERE. A triplet was never the rule, only the \
            \ Custodians case; the shape is whatever the vault's model mints, and this refuses \
            \ the OTHER one. Doublets and quadruplets are NOT supported, and that is a contract \
            \ limit rather than an omission here: CT_SCORE_MODEL_SINGLE (1) and \
            \ CT_SCORE_MODEL_TRIPLET (3) are the only entity types that exist, and SCR|Triplet \
            \ has exactly three named slots."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                (model-id:string (UR_DSA-TMP|ModelId fvt-id))
            )
            (let*
                (
                    (want-type:integer (ref-SCR::UR_SCR|ModelEntityType model-id))
                    ;;SHAPE AND ANCHOR ARE ASKED FOR, NOT DERIVED HERE. These three bindings were
                    ;;an inline `(if (URC_TripletExists …) silver score-entity-id)` and an inline
                    ;;`(if is-triplet 3 1)` -- the fourth hand-written copy of the same branch in
                    ;;the delegation path. They now come from AQP-SCORE, which owns both tables,
                    ;;so this validator and the admission capability cannot disagree about which
                    ;;rung carries the authority.
                    (entity-exists:bool (ref-SCR::URC_ScoreEntityExists score-entity-id))
                    (got-type:integer (ref-SCR::URC_ScoreEntityType score-entity-id))
                    ;;AND IT MUST EXIST BEFORE IT CAN BE READ. `UR_SCR|ScoreAqpoolLink` is a bare
                    ;;read, so asking it about `NOSUCHTRIPLET-…` answered with a table key instead
                    ;;of admission's "Triplet must be issued in AQP-SCORE", which `dsa-grand-tour`
                    ;;<<GT-03>> pins BY MESSAGE. BAR here routes to the same deferral as an
                    ;;unemployed score, one binding below.
                    (pool-id:string
                        (if entity-exists
                            (ref-SCR::UR_SCR|ScoreAqpoolLink
                                (ref-SCR::URC_ScoreEntityAnchorId score-entity-id))
                            BAR))
                    ;;AND THE ASSET THE TEMPLATE NAMES. A SINGLE model names its collectable
                    ;;directly; a TRIPLET model stores BAR and names it on the bronze sub-model
                    ;;(00_AQP-SCHEMAS: "single: the DPSF id the definition scores. triplet: BAR").
                    (want-asset:string
                        (if (= want-type 3)
                            (at "collectable-id" (ref-SCR::UR_SCR|ScoreEntityModel
                                (at "bronze-model-id" (ref-SCR::UR_SCR|ScoreEntityModel model-id))))
                            (at "collectable-id" (ref-SCR::UR_SCR|ScoreEntityModel model-id))))
                )
                ;;===> AN ENTITY THAT DOES NOT EXIST HAS NO SHAPE AND NO ASSET, so this guard has
                ;;     nothing to say about it. `URC_TripletExists` is false both for a real single
                ;;     score and for an id naming nothing, so without this the second case was
                ;;     read as "a single score offered to a triplet vault" and refused with MY
                ;;     message -- shadowing admission's "Triplet must be issued in AQP-SCORE",
                ;;     which <<GT-03>> pins. One deferral covers every not-there case; the open
                ;;     still aborts, in the module whose rule it is.
                (if (not entity-exists)
                    true
                    (let ((ignore:bool true))
                ;;SHAPE FIRST, and separately, so the two refusals are told apart. A triplet
                ;;offered to a single-score vault and a triplet on the wrong asset are different
                ;;mistakes with different remedies, and one message for both would name neither.
                (enforce (= got-type want-type)
                    "Agency shape must match the vault template: this vault issues one kind of score entity")
                ;;AN UNEMPLOYED SCORE IS NOT THIS GUARD'S REFUSAL TO MAKE, and saying so costs
                ;;one comparison. `pool-id` here is the score's OWN aqpool link, not an argument,
                ;;and it is BAR for a score no pool employs yet. `UR_AQP|PoolAssetId` is a bare
                ;;read, so asking it about BAR aborted with
                ;;    "No value found in table ouronet-ns.AQP-POOL_AQP|T|Pool for key: |"
                ;;-- the RPS 2026-09-12 trap exactly: a read reached before the enforce written
                ;;for that input, so the sentence never arrives.
                ;;
                ;;DEFERRING, NOT DEFENDING, AND THAT IS THE POINT. The check belongs to
                ;;FVT|XE>ADMIT-DELEGATION, whose `silver-aqpool != BAR` clause already refuses it
                ;;-- and `dsa-agency-tests` <<DSA-VAULT-02>> / <<DSA-VAULT-02b>> pin that refusal
                ;;BY ITS MESSAGE. Giving the same input a second, earlier message of my own would
                ;;have made both tests fail while the admission clause went unexercised: a
                ;;shadowed gate is indistinguishable from an absent one, and this one would have
                ;;been shadowed by a guard added to strengthen it.
                ;;
                ;;It is not a hole: the open still aborts, one layer later, on the module whose
                ;;rule it is. The two tests ARE the pin on that -- delete admission's clause and
                ;;they go red, which is what makes this `true` safe to read past.
                (if (= pool-id BAR)
                    true
                    (enforce (= (ref-AQP::UR_AQP|PoolAssetId pool-id) want-asset)
                        "Agency must stand on the asset this vault template names: every agency here stakes the same thing"))
                    )
                )
            )
        )
    )

    (defun UEV_OpenGate:bool (fvt-id:string score-entity-id:string)
        @doc "Terminal open gate — after the operator's initial stake, the agency quintessence must clear \
            \ unit-score/2. The Talos AQP-DSA|CC_OpenAgency flow calls this at the END of the atomic open (admit → \
            \ stake → THIS); a short operator stake fails here and rolls the whole open back. Unprotected read+enforce. \
            \ \
            \ THE HALF IS FIXED BY DESIGN — owner ruling 2026-09-19, recorded because it LOOKS like a \
            \ missing knob. Opening an agency costs exactly half of one earning unit; the module implies \
            \ that ratio everywhere and it is deliberately not configurable. A second DSA|Template field \
            \ was considered and REJECTED: flexibility is not wanted at this variable, and a settable gate \
            \ could be raised above unit-score, which would make agencies unopenable while looking valid. \
            \ So `unit-score 20000` publishes BOTH thresholds — 20000 per earning unit, 10000 to open."
        (enforce (>= (URC_AgencyQuintessence score-entity-id) (URC_DsaOpenGate fvt-id))
            "Open gate: operator must stake quintessence >= unit-score/2 to open")
    )
    ;;{5.5}  Write [W]
    ;; [W]   write
    (defun WI_Template:string (fvt-id:string row:object{AcquisitionSchemasV12.DSA|Template})
        @doc "Insert a DSA vault template row. require SECURE."
        (require-capability (SECURE))
        (insert DSA|T|Template fvt-id row)
    )
    (defun WI_Agency:string (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV12.DSA|Agency})
        @doc "Insert a DSA agency row. require SECURE."
        (require-capability (SECURE))
        (insert DSA|T|Agency (UCk_Agency fvt-id score-entity-id) row)
    )
    (defun WI_OperatorAgency:string
        (fvt-id:string operator-konto:string row:object{AcquisitionSchemasV12.DSA|OperatorAgency})
        @doc "Insert the (vault, operator) reuse index. INSERT, not write -- a second insert on \
            \ the same key aborts, which is a second line of defence behind the explicit \
            \ URC_DsaOperatorHasAgency enforce in C_AdmitAgency. require SECURE."
        (require-capability (SECURE))
        (insert DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto) row)
    )
    (defun WU_Agency-Closed:string (fvt-id:string score-entity-id:string closed:bool)
        @doc "Mark an agency closed (or reopened). require SECURE."
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"closed": closed})
    )
    (defun WU_Agency-DisplayName:string (fvt-id:string score-entity-id:string display-name:string)
        @doc "Set an agency's label, independent of the score ids it was minted with. require SECURE."
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"display-name": display-name})
    )
    (defun WU_Agency-Oracle:string (fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        @doc "Update an agency's oracle inputs {nodes, uptime}. require SECURE."
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"nodes" : nodes, "uptime" : uptime})
    )
    (defun WU_Agency-Fee:string (fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Update an agency's operator fee-per-mille. require SECURE."
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"fee-per-mille" : fee-per-mille})
    )
    (defun WI_AgencyAdmin:string
        (fvt-id:string score-entity-id:string admin-name:string slot-limit:integer topup-pct:integer)
        @doc "Write the whole administrative overlay row. require SECURE. \
            \ \
            \ `write` AND NOT `update`, because the row legitimately may not exist: every \
            \ agency opened before V60 has none, and the first setter to touch one -- whichever \
            \ of the two writers gets there first -- has to create it. An `update` would abort \
            \ on `No value found in table`, which is the shape of defect that only appears on \
            \ agencies nobody tested against. \
            \ \
            \ IT TAKES ALL THREE FIELDS because it writes the row whole; the CALLERS are what \
            \ preserve the fields they are not allowed to change, each reading the current row \
            \ first. That is deliberate: a partial write helper would let a caller omit a field \
            \ it has no permission for and silently reset it to the default, which is exactly \
            \ the privilege boundary this table exists to draw."
        (require-capability (SECURE))
        (write DSA|T|AgencyAdmin (UCk_Agency fvt-id score-entity-id)
            { "admin-name"      : admin-name
            , "slot-limit"      : slot-limit
            , "topup-pct"       : topup-pct
            , "fvt-id"          : fvt-id
            , "score-entity-id" : score-entity-id })
    )

    (defun WI_OracleAuth:string (fvt-id:string row:object{AcquisitionSchemasV12.DSA|OracleAuth})
        @doc "Write (set / rotate) a DSA vault's oracle authority row. require SECURE."
        (require-capability (SECURE))
        (write DSA|T|OracleAuth fvt-id row)
    )
    ;;{5.6}  Aux/X
    ;; [XI]
    ;;Protection: Class 2 — SECURE
    (defun XI_ApplyCapture:string (fvt-id:string score-entity-id:string oracle-ts:time)
        @doc "Recompute an agency's capture from CURRENT Q / nodes / uptime and write it onto the FVT member \
            \ (XE_SetMemberCapture), stamping the given oracle-ts. Callers hold P|SECURE-CALLER (⇒ SECURE + the \
            \ DSA IMC guard the FVT XE_ requires); a stake recompute passes the PRESERVED oracle-ts, an oracle \
            \ write passes NOW."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (require-capability (SECURE))
            (let
                (
                    (units:decimal (URC_CaptureUnits fvt-id score-entity-id))
                )
                ;;UPTIME IS 1000 WHEN THE ORACLE IS OFF, per the same spec clause. Reading the
                ;;STORED uptime there would let a figure written while the oracle was on go on
                ;;derating an agency after oracling was switched off -- the stored value having
                ;;become an unmaintained number nobody can refresh, since no reporter is running.
                (ref-RPS::XE_SetMemberCapture fvt-id score-entity-id
                    units (UC_CaptureWeight units
                              (if (ref-RPS::UR_ExternalOracle)
                                  (UR_DSA-AGN|Uptime fvt-id score-entity-id)
                                  DSA_UPTIME_FULL))
                    oracle-ts)
            )
        
        ))
    ;;{5.7}  User [A/C]
    ;;
    ;; [A]   admin
    (defun C_DefineDelegationVault:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
        @doc "Bind a class-0 FVT as a DSA delegation vault: record the score-entity model + unit-score (active), \
            \ and PIN the multiplet family every reward lane on it must use (PureV39). \
            \ Only the FVT owner may define it. P|UEV_IMC + DSA|C>DEFINE-VAULT. Bills GAS|DEFINE-VAULT. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>DEFINE-VAULT resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>DEFINE-VAULT patron executor fvt-id model-id unit-score multiplet-family-id)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    )
                    (WI_Template fvt-id (UDC_DSA|Template model-id unit-score true fvt-id))
                    ;;===> THE PIN, WRITTEN INTO RPS'S OWN ROW rather than onto the template beside it.
                    ;;     The check that reads it (`UEV_AddRewardLinkContext`) is in RPS, four modules
                    ;;     earlier than this one, so a pin stored here would be unreadable there. See
                    ;;     the field's note in 00_AQP-SCHEMAS for why that decided its home.
                    ;;BOTH VAULT-LEVEL CONSTANTS, in one write. `unit-score` joins the family pin in
                    ;;RPS's own row (PureV41) so the inject numerator can derive capture LIVE instead
                    ;;of reading a stored mirror nothing refreshed on a stake. It is safe to mirror
                    ;;only because it is fixed at define -- see the field's note in 00_AQP-SCHEMAS.
                    (ref-RPS::XE_SetDsaVaultPins fvt-id multiplet-family-id unit-score)
                    (URCi_DefineDelegationVault patron [fvt-id])
                )
            )
        
        ))
    (defun C_SetOracleAuth:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string oracle-guard:guard)
        @doc "Owner-only: authorize the delegated oracle key for this DSA vault (DSA|OracleAuth) and ARM the FVT \
            \ oracle-on expiry, so stale oracle data (>25h) captures nothing. P|UEV_IMC + DSA|C>SET-ORACLE-AUTH. \
            \ Bills GAS|SET-ORACLE-AUTH. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>SET-ORACLE-AUTH resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DSA|C>SET-ORACLE-AUTH patron executor fvt-id)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV17} AQP-FVT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WI_OracleAuth fvt-id (UDC_DSA|OracleAuth oracle-guard fvt-id))
                (ref-FVT::XE_SetFvtOracleOn fvt-id true)
                (URCi_SetOracleAuth patron [fvt-id])
            )
        )
    )
    (defun C_OracleWrite:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        @doc "Delegated-oracle-only: write an agency's daily {nodes, uptime}, then recompute its capture stamped \
            \ \
            \ EXECUTORLESS BY DESIGN (canon 2.2, 2026-09-22). The authority here is \
            \ (enforce-guard (UR_DSA-ORA|Guard fvt-id)) -- a GUARD, not an account. There is no \
            \ Ouronet account to bind an executor to, and inventing one would be a name nothing \
            \ checks, which 4f rates worse than none. \
            \ \
            \ The attribution exists ONE LEVEL UP and is recorded there: C_SetOracleAuth is what \
            \ registers this guard, and it takes an <executor> proven against the vault owner. \
            \ So the ledger can answer WHO AUTHORISED this oracle, which is the question that \
            \ has an account-shaped answer. \
            \ with NOW (fresh oracle-ts resets the 25h expiry). Authorized by the registered oracle guard. \
            \ P|UEV_IMC + DSA|A>ORACLE-WRITE. Bills GAS|ORACLE-WRITE."
        (P|UEV_IMC)
        (with-capability (DSA|A>ORACLE-WRITE fvt-id score-entity-id nodes uptime)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WU_Agency-Oracle fvt-id score-entity-id nodes uptime)
                (XI_ApplyCapture fvt-id score-entity-id (at "block-time" (chain-data)))
                (URCi_OracleWrite patron [score-entity-id])
            )
        )
    )
    (defun A_ToggleExternalOracle:string (patron:string executor:string on:bool)
        @doc "DSA MODULE ADMIN (GOV): flip the SINGULAR GLOBAL external-oracle switch for ALL operators at once. \
            \ OFF ⇒ external oracling is bypassed protocol-wide — every agency captures its STORED weight (oracle \
            \ entries, fresh or stale, are ignored); ON ⇒ the oracle-validity freshness gate applies (an operator \
            \ with no/stale entry captures 0). Composes P|SECURE-CALLER for the FVT global-config write. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the admin \
            \ key: GOV|DSA_ADMIN decides whether the call proceeds. The EXECUTOR is the ACTOR \
            \ among the keyholders, proven by CAP_EnforceAccountOwnership -- authority and \
            \ attribution are orthogonal and neither substitutes for the other. This switch is \
            \ SINGULAR AND GLOBAL, so the audit trail for WHICH keyholder flipped it matters \
            \ more here than for a per-entity admin op, not less. Same treatment as DEMIPAD's \
            \ four admin ops and LIQUID::A_MigrateLiquidFunds."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (let
                (
                    (ref-DALOS-X:module{OuronetDalosV4} DALOS)
                )
                (ref-DALOS-X::CAP_EnforceAccountOwnership executor)
            )
            (with-capability (GOV|DSA_ADMIN)
                (with-capability (P|SECURE-CALLER)
                    (ref-RPS::XE_SetExternalOracle on)
                )
            )
        
        ))
    (defun A_SetOracleValidity:string (patron:string executor:string seconds:integer)
        @doc "DSA MODULE ADMIN (GOV): set the GLOBAL oracle-validity window (seconds; the freshness horizon an \
            \ oracle write is honored for while external-oracle is ON). Must be positive. Composes P|SECURE-CALLER \
            \ for the FVT global-config write. \
            \ \
            \ ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is the admin \
            \ key: GOV|DSA_ADMIN decides whether the call proceeds. The EXECUTOR is the ACTOR \
            \ among the keyholders, proven by CAP_EnforceAccountOwnership -- authority and \
            \ attribution are orthogonal and neither substitutes for the other. This switch is \
            \ SINGULAR AND GLOBAL, so the audit trail for WHICH keyholder flipped it matters \
            \ more here than for a per-entity admin op, not less. Same treatment as DEMIPAD's \
            \ four admin ops and LIQUID::A_MigrateLiquidFunds."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (let
                (
                    (ref-DALOS-X:module{OuronetDalosV4} DALOS)
                )
                (ref-DALOS-X::CAP_EnforceAccountOwnership executor)
            )
            (enforce (> seconds 0) "oracle-validity must be positive")
            (with-capability (GOV|DSA_ADMIN)
                (with-capability (P|SECURE-CALLER)
                    (ref-RPS::XE_SetOracleValidity seconds)
                )
            )
        
        ))
    (defun C_WithdrawRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
        @doc "Owner-only: dispose the whole royalty pool (uptime-shortfall custody) of <reward-dptf-id> on a DSA \
            \ vault by WITHDRAWING it to the FVT owner (delegates the AQP-custody move + zero to the FVT primitive \
            \ FVT::XE_WithdrawRoyalty, which holds the custody-governor authority). P|UEV_IMC + DSA|C>WITHDRAW-ROYALTY. \
            \ Bills GAS|WITHDRAW-ROYALTY merged with the custody transfer's IGNIS. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>WITHDRAW-ROYALTY resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>WITHDRAW-ROYALTY patron executor fvt-id)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (URCi_WithdrawRoyalty patron [fvt-id])
                          (ref-RPS::XE_WithdrawRoyalty patron fvt-id reward-dptf-id (ref-RPS::UR_FVT|OwnerKonto fvt-id)) ]
                        [fvt-id])
                )
            )
        
        ))
    (defun C_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
        @doc "Owner-only: dispose the whole royalty pool of <reward-dptf-id> on a DSA vault by BURNING it (delegates \
            \ the AQP-custody burn + zero to FVT::XE_BurnRoyalty; AQP|SC_NAME holds the autonomic burn role). \
            \ P|UEV_IMC + DSA|C>BURN-ROYALTY. Bills GAS|BURN-ROYALTY merged with the burn's IGNIS. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>BURN-ROYALTY resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>BURN-ROYALTY patron executor fvt-id)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (URCi_BurnRoyalty patron [fvt-id])
                          (ref-RPS::XE_BurnRoyalty patron fvt-id reward-dptf-id) ]
                        [fvt-id])
                )
            )
        
        ))
    (defun C_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string swpair:string)
        @doc "Owner-only: dispose the whole royalty pool of <reward-dptf-id> on a DSA vault by FUELING <swpair> \
            \ (add liquidity WITHOUT minting LP — delegates to FVT::XE_FuelRoyalty; the reward-dptf must be a token \
            \ of the swpair). P|UEV_IMC + DSA|C>FUEL-ROYALTY. Bills GAS|FUEL-ROYALTY merged with the fuel's IGNIS. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>FUEL-ROYALTY resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>FUEL-ROYALTY patron executor fvt-id swpair)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (URCi_FuelRoyalty patron [fvt-id])
                          (ref-RPS::XE_FuelRoyalty patron fvt-id reward-dptf-id swpair) ]
                        [fvt-id])
                )
            )
        
        ))
    (defun C_SetAgencyAdminName:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string admin-name:string)
        @doc "VAULT OWNER: set (or clear, with BAR) the administrative name this vault displays \
            \ for one of its agencies. Gated by DSA|C>SET-AGENCY-ADMIN-NAME. Bills \
            \ GAS|SET-AGENCY-ADMIN. \
            \ \
            \ READS THE ROW FIRST AND PRESERVES WHAT IT MAY NOT CHANGE. `slot-limit` and \
            \ `topup-pct` belong to the OPERATOR; this caller carries them through untouched. \
            \ WI_AgencyAdmin writes the row whole on purpose, so preserving them is the \
            \ caller's job and is visible here rather than hidden in a partial-write helper \
            \ that could silently default a field its caller had no right to."
        (P|UEV_IMC)
        (with-capability (DSA|C>SET-AGENCY-ADMIN-NAME patron executor fvt-id score-entity-id admin-name)
            (let
                (
                    (cur:object{DSA|AgencyAdmin}
                        (UR_DSA-ADM|Row fvt-id score-entity-id))
                )
                (WI_AgencyAdmin fvt-id score-entity-id admin-name
                    (at "slot-limit" cur) (at "topup-pct" cur))
                (URCi_SetAgencyAdmin patron [score-entity-id])
            )
        )
    )

    (defun C_SetAgencySlots:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string
         slot-limit:integer topup-pct:integer)
        @doc "AGENCY OPERATOR: declare this agency's admission limit -- whole capture units of \
            \ BARE score, plus optional topup headroom as a percent of ONE unit. Gated by \
            \ DSA|C>SET-AGENCY-SLOTS. Bills GAS|SET-AGENCY-ADMIN. \
            \ \
            \ PRESERVES THE ADMIN NAME, which is the VAULT OWNER's and not this caller's -- the \
            \ exact mirror of C_SetAgencyAdminName preserving the slots. The two setters write \
            \ the same row and neither may reach into the other's field."
        (P|UEV_IMC)
        (with-capability (DSA|C>SET-AGENCY-SLOTS patron executor fvt-id score-entity-id slot-limit topup-pct)
            (let
                (
                    (cur:object{DSA|AgencyAdmin}
                        (UR_DSA-ADM|Row fvt-id score-entity-id))
                )
                (WI_AgencyAdmin fvt-id score-entity-id (at "admin-name" cur) slot-limit topup-pct)
                (URCi_SetAgencyAdmin patron [score-entity-id])
            )
        )
    )

    (defun C_SetAgencyFee:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Owner-only: change a delegation agency's operator fee-per-mille. Updates DSA|Agency + mirrors it onto \
            \ the FVT member (FVT::XE_SetAgencyFee) so the next inject uses the new split. Safe + O(1) — the fee is \
            \ never in a stored weight, so this reprices only FUTURE injects, no per-delegator recompute. P|UEV_IMC + \
            \ DSA|C>SET-AGENCY-FEE. Bills GAS|SET-AGENCY-FEE. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- DSA|C>SET-AGENCY-FEE resolves it IN \
            \ PLACE. The capability binds (= executor fvt-owner) and separately runs \
            \ (CAP_EnforceAccountOwnership fvt-owner) on that same DERIVED account, so both \
            \ halves of HANDOFF 4g are present: the authority is proven and the actor is named \
            \ against it. The matcher looks for the enforce applied to `executor`; here it is \
            \ applied to the name `executor` was just proven equal to. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>SET-AGENCY-FEE patron executor fvt-id score-entity-id fee-per-mille)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    )
                    (WU_Agency-Fee fvt-id score-entity-id fee-per-mille)
                    (ref-RPS::XE_SetAgencyFee fvt-id score-entity-id (UR_DSA-AGN|Operator fvt-id score-entity-id) fee-per-mille)
                    (URCi_SetAgencyFee patron [score-entity-id])
                )
            )
        
        ))
    ;; [C]   client
    (defun C_CloseAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        @doc "OPERATOR-only: wind an agency down. Three writes, and each is one half of the \
            \ close: \
            \ \
            \   1. DISABLE THE MEMBER (RPS::XE_ToggleScoreEntityLink false). It earns nothing \
            \      from new injections. It is NOT removed -- an fvt-link is permanent, so \
            \      removal from an FVT is not a thing the chain offers; disabling is. \
            \      Already-accrued rewards are untouched and former delegators may still collect. \
            \   2. RECORD IT (closed = true), so the row says what happened rather than leaving \
            \      a disabled member indistinguishable from one an owner toggled off. \
            \   3. RELEASE THE FLOOR (AQP-POOL::XE_ClearDelegationFloor). This is the one that \
            \      matters to the operator: until now their collateral could not leave. \
            \      Zeroing the floor IS the closed mark as far as the pool is concerned, which \
            \      is why AQP-POOL needs no knowledge of agencies and never reads this module. \
            \ \
            \ WHAT IT DELIBERATELY DOES NOT DO is move assets. The operator unstakes normally \
            \ afterwards, through the same path as anyone else -- the lock is simply gone. \
            \ Folding a withdrawal in here would mean this function had to know about nonces, \
            \ custody and gas, all of which the stake flow already does properly. \
            \ \
            \ DELEGATORS ARE NOT TOUCHED EITHER. If any remain, they unstake (or are vacated) on \
            \ their own terms; their rewards are theirs. Only once everyone is out can the \
            \ scores be revoked from the pool -- UEV_AQP|ScoreDrainComplete refuses while any \
            \ holder carries weight, which is what makes retirement a separate, later step. \
            \ P|UEV_IMC + DSA|C>CLOSE-AGENCY. Bills GAS|OPEN-AGENCY (same shape of work). \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- the capability resolves it IN PLACE. It \
            \ binds `(= executor operator)` against `UR_DSA-AGN|Operator`, then separately runs \
            \ `CAP_EnforceAccountOwnership` on that same DERIVED account. Both halves are \
            \ present: the authority is proven and the actor is named against it. The matcher \
            \ looks for the enforce applied to `executor`; here it is applied to the name \
            \ `executor` was just proven equal to -- the identical shape C_SetAgencyFee uses. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>CLOSE-AGENCY patron executor fvt-id score-entity-id)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                        (pool-id:string (UR_DSA-OPA|PoolId fvt-id executor))
                    )
                    (ref-RPS::XE_ToggleScoreEntityLink fvt-id score-entity-id false)
                    (WU_Agency-Closed fvt-id score-entity-id true)
                    (ref-AQP::XE_ClearDelegationFloor pool-id)
                    (URCi_OpenAgency patron [score-entity-id])
                )
            )
        
        ))
    (defun C_ReopenAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer display-name:string)
        @doc "OPERATOR-only: bring a closed agency back, REUSING its triplet and its pool. \
            \ \
            \ Mints nothing. That is the whole point: a cycle of open/close/open would otherwise \
            \ add three permanent fvt-links and a ScoreEntityLink row to the vault each time, and \
            \ the vault's score-entity count is what the open flow's stake leg scans -- so \
            \ littering it makes every future open dearer for everyone, forever. \
            \ \
            \ IT CANNOT GO THROUGH ADMISSION even if we wanted it to: FVT|XE>ADMIT-DELEGATION \
            \ requires all three fvt-links BAR and they never clear. So this re-ENABLES the \
            \ member that was never removed, re-stamps the floor on the pool that was never \
            \ deleted, and lets the caller rename the agency -- the score ids are fixed at mint \
            \ and would otherwise force a reopened agency to wear its first name forever. \
            \ \
            \ THE CALLER MUST RE-STAKE. Like the open, the gate is the Talos flow's terminal \
            \ check, not this function's: reopening with nothing staked would leave a live \
            \ member with no collateral behind it. P|UEV_IMC + DSA|C>REOPEN-AGENCY. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- the capability resolves it IN PLACE. It \
            \ binds `(= executor operator)` against `UR_DSA-AGN|Operator`, then separately runs \
            \ `CAP_EnforceAccountOwnership` on that same DERIVED account. Both halves are \
            \ present: the authority is proven and the actor is named against it. The matcher \
            \ looks for the enforce applied to `executor`; here it is applied to the name \
            \ `executor` was just proven equal to -- the identical shape C_SetAgencyFee uses. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>REOPEN-AGENCY patron executor fvt-id score-entity-id fee-per-mille)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                        (pool-id:string (UR_DSA-OPA|PoolId fvt-id executor))
                        (lock:decimal (URC_DsaOpenGate fvt-id))
                    )
                    (ref-RPS::XE_ToggleScoreEntityLink fvt-id score-entity-id true)
                    (WU_Agency-Closed fvt-id score-entity-id false)
                    (WU_Agency-Fee fvt-id score-entity-id fee-per-mille)
                    (ref-RPS::XE_SetAgencyFee fvt-id score-entity-id executor fee-per-mille)
                    (WU_Agency-DisplayName fvt-id score-entity-id display-name)
                    (ref-AQP::XE_SetDelegationFloor pool-id lock)
                    (URCi_OpenAgency patron [score-entity-id])
                )
            )
        
        ))
    (defun C_AdmitAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "Core admit of the ATOMIC open (the Talos AQP-DSA|CC_OpenAgency flow drives the full sequence): admit \
            \ the operator's BLANK triplet as a delegation member of the class-0 vault FVT (XE_AdmitDelegationMember \
            \ — requires the sub-scores' fvt-links BAR, i.e. unstaked) + flip delegation on + record DSA|Agency. \
            \ Does NOT stake or gate: the deep DPDC custody transfer of the operator's stake needs the caller's \
            \ guard registered in DPDC-T's IMP, which is P|TS (Talos) — so the Talos flow performs the stake under \
            \ P|TS after this admit, then calls UEV_OpenGate as the terminal atomic check (a short stake reverts the \
            \ whole open). P|UEV_IMC + DSA|C>OPEN-AGENCY. Bills GAS|OPEN-AGENCY. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. DSA|C>OPEN-AGENCY validates the vault \
            \ template and the fee range; the OPERATOR's account ownership is enforced \
            \ downstream in FVT|XE>ADMIT-DELEGATION, which its own @doc already said. Stated \
            \ here too, because the canon requires the route to be written in the FUNCTION. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>OPEN-AGENCY patron executor fvt-id score-entity-id fee-per-mille)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    )
                    (ref-RPS::XE_AdmitDelegationMember fvt-id score-entity-id executor)
                    ;;ONE AGENCY PER OPERATOR PER VAULT, EVER — the anti-respawn gate. Reopening a
                    ;;closed agency cannot reach here (admission requires all three fvt-links BAR and
                    ;;they never clear), so this is an absolute refusal rather than a "unless closed"
                    ;;exception.
                    ;;
                    ;;WHY IT MATTERS MORE THAN TIDINESS: every admit mints three PERMANENT fvt-links
                    ;;and a ScoreEntityLink row, and the vault's score-entity count is exactly what
                    ;;CC_OpenAgency's own stake leg scans (RPS::URH_FvtEnabledScoreEntityIdsForFvt).
                    ;;Unchecked, one account could make every future open dearer for everybody,
                    ;;permanently and for free. It does not make spam impossible -- N accounts buy N
                    ;;agencies -- it removes the ZERO-COST path where one account recycles forever.
                    ;;
                    ;;DELIBERATELY *AFTER* THE ADMIT, and the order is load-bearing. Placed before it,
                    ;;this check SHADOWED `FVT|XE>ADMIT-DELEGATION`'s structural ones for any operator
                    ;;who already had an agency -- `dsa-grand-tour.repl` <<GT-03>> caught it, and that
                    ;;test exists to pin a REPAIR (the triplet-existence enforce was once unreachable
                    ;;for every input). A shadowed gate is indistinguishable from an absent one, so a
                    ;;check that hides an older one is not free even when both abort the same
                    ;;transaction. Running second costs nothing: the whole transaction reverts either
                    ;;way, and `WI_OperatorAgency` below is an `insert`, so a duplicate key is refused
                    ;;by the table even if this enforce were ever removed.
                    (enforce (not (URC_DsaOperatorHasAgency fvt-id executor))
                        "This account already has an agency on this vault. Reopen it instead of opening a second.")
                    (ref-RPS::XE_SetMemberDelegation fvt-id score-entity-id true)
                    (WI_Agency fvt-id score-entity-id (UDC_DSA|Agency executor fee-per-mille 0 DSA_UPTIME_FULL fvt-id score-entity-id))
                    ;;THE REUSE INDEX. The pool is read from the entity's ANCHOR rung rather than
                    ;;passed: admission has just proven the anchor carries one
                    ;;(FVT|XE>ADMIT-DELEGATION enforces `anchor-aqpool != BAR`), so it is the
                    ;;authoritative answer and cannot disagree with what was actually admitted.
                    ;;
                    ;;`URC_ScoreEntityAnchorId` SINCE PureV39, where this read SILVER directly. For a
                    ;;triplet it still resolves silver -- same row, same value. For a SINGLE-score
                    ;;agency the old spelling bare-read SCR|T|Triplet for a row that does not exist,
                    ;;so the index write aborted AFTER the member had been admitted and delegation
                    ;;flipped on: the whole open reverted, which is safe, but the reason named a
                    ;;triplet table the operator never asked for.
                    ;;MODREF, NOT A DOT CALL. A dot call pins the callee's code at THIS module's
                    ;;deploy time -- `_dotpin.py` caught exactly that here. The modref binds through
                    ;;the interface instead, so AQP-SCORE can be redeployed without stranding DSA.
                    (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
                        (WI_OperatorAgency fvt-id executor
                            (UDC_DSA|OperatorAgency score-entity-id
                                (ref-SCR::UR_SCR|ScoreAqpoolLink
                                    (ref-SCR::URC_ScoreEntityAnchorId score-entity-id))
                                fvt-id executor)))
                    ;; mirror the operator + fee onto the FVT member so the inject settle can apply the fee split locally
                    (ref-RPS::XE_SetAgencyFee fvt-id score-entity-id executor fee-per-mille)
                    (URCi_OpenAgency patron [score-entity-id])
                )
            )
        
        ))
    (defun C_RecomputeCapture:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string score-entity-id:string)
        @doc "EXECUTORLESS BY DESIGN (canon 2.2, 2026-09-22): DSA|C>RECOMPUTE-CAPTURE validates \
            \ that the template is active and the score entity is a delegation member, and \
            \ proves NO account. It recomputes a DERIVED aggregate from stored weight and the \
            \ oracle entry -- idempotent truth-restoration, paid for by the patron -- so it is \
            \ deliberately permissionless, the same disposition 03_AQP's anchor syncs and \
            \ DALOS|C_UpdateEliteAccount carry. Neither parameter is an account: <fvt-id> and \
            \ <score-entity-id> are entities, so there is no executee either. \
            \ \
            \ Permissionless: recompute an agency's capture from its CURRENT quintessence (after a delegator \
            \ stake/unstake changed Q), PRESERVING the stored oracle-ts (a stake must not refresh oracle freshness). \
            \ P|UEV_IMC + DSA|C>RECOMPUTE-CAPTURE. Bills GAS|RECOMPUTE-CAPTURE."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV19} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>RECOMPUTE-CAPTURE patron fvt-id score-entity-id)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    )
                    (XI_ApplyCapture fvt-id score-entity-id (ref-RPS::UR_FVT-SEL|OracleTs fvt-id score-entity-id))
                    (URCi_RecomputeCapture patron [score-entity-id])
                )
            )
        
        ))

)
(create-table P|T)
(create-table P|MT)
(create-table DSA|T|Template)
(create-table DSA|T|Agency)
(create-table DSA|T|OracleAuth)
(create-table DSA|T|OperatorAgency)
(create-table DSA|T|AgencyAdmin)
