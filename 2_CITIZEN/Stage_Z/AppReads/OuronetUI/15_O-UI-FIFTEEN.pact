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

(interface OUiFifteenV2
    @doc "Read surface for the EarningPools DELEGATED views -- client and manager."

    ;;THE WHOLE SURFACE IS DECLARED, AND THIS IS THE ONE CHANCE. A deployed interface cannot be
    ;;changed. `OUiThirteenV1` shipped with four of its module's functions undeclared and
    ;;`URC_13|AnchorFull` is permanently module-only as a result; FOURTEEN's header records the
    ;;same lesson. Every function the client calls is declared here while that is still possible.
    (defun URC_15|OracleConfig:object ())
    (defun URC_15|EffectiveCapture:decimal (fvt-id:string score-entity-id:string))
    (defun URC_15|AgencyPool:string (score-entity-id:string))
    (defun URC_15|Agency:object (fvt-id:string agency:object))
    (defun URH_15|Vaults:[object] ())
    (defun URH_15|AgenciesOfVault:[object] (fvt-id:string))
    (defun URH_15|MineToRun:[object] (operator:string))
    (defun URH_15|MyDelegatedPools:[object] (account:string))
    (defun URH_15|Delegation:object (account:string))
)

(module O-UI-FIFTEEN GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiFifteenV2)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-FIFTEEN           (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_FIFTEEN_ADMIN)))
    (defcap GOV|O_UI_FIFTEEN_ADMIN ()       (enforce-guard GOV|MD_O-UI-FIFTEEN))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{5.3}  Read

    (defun URC_15|OracleConfig:object ()
        @doc "The two PROTOCOL-WIDE oracle settings, which are not per-vault: whether external \
            \ oracle checking is on at all, and the freshness horizon in seconds. Cheap -- no \
            \ scan -- so unlike everything else here this one is safe inside a `try`."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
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
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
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
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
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
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-DSA:module{DsaV10} AQP-DSA)
                (see:string (at "score-entity-id" agency))
            )
            {"score-entity-id"          : see
            ,"operator-konto"           : (at "operator-konto" agency)
            ,"fee-per-mille"            : (at "fee-per-mille" agency)
            ,"nodes"                    : (at "nodes" agency)
            ,"uptime"                   : (at "uptime" agency)
            ;;THE LIVE DERIVATION, NOT THE STORED COLUMN -- declared on DsaV9 for exactly this.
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
                (ref-DSA:module{DsaV10} AQP-DSA)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT)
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
                (ref-DSA:module{DsaV10} AQP-DSA)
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
                (ref-DSA:module{DsaV10} AQP-DSA)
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
