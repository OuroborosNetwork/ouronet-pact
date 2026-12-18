;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 2 of 3
;; This is STEP 2 of 3 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-1 must have run first, including the init steps between deploys.
;; 3 source file(s), 532,972 gas measured in the REPL gas model, 276,649 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact
;;
;; TOTAL: 0 interface(s), 3 module(s), 14 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact
;;      module     AQP-FVT
;;      table      P|T
;;      table      P|MT
;;      table      FVT|T
;;      table      FVT|T|VacateFreeze
;;      table      FVT|T|SweepProgress
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact
;;      module     AQP-DSA
;;      table      P|T
;;      table      P|MT
;;      table      DSA|T|Template
;;      table      DSA|T|Agency
;;      table      DSA|T|OracleAuth
;;      table      DSA|T|OperatorAgency
;;      table      DSA|T|AgencyAdmin
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact
;;      module     AQP-EVCT
;;      table      P|T
;;      table      P|MT
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact ==============
;; AcquisitionFarmsVaultsTreasuriesV13: already deployed and unchanged -- see LIVE_INTERFACES

(module AQP-FVT GOV
    (implements OuronetPolicyV2)
    (implements AcquisitionFarmsVaultsTreasuriesV13)
    (defconst GOV|MD_FVT                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|FVT_ADMIN)))
    (defcap GOV|FVT_ADMIN ()                            (enforce-guard GOV|MD_FVT))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})                      
    (deftable P|MT:{OuronetPolicyV2.P|MS})                     
    (defcap P|FVT|CALLER ()
        true
    )
    (defcap P|FVT|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|FVT|CALLER))
        (compose-capability (SECURE))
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
        (with-capability (GOV|FVT_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|FVT_ADMIN)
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
        (with-capability (GOV|FVT_ADMIN)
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
        (with-capability (GOV|FVT_ADMIN)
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
                (ref-P|SCR:module{OuronetPolicyV2} AQP-SCORE)
                (ref-P|AQP:module{OuronetPolicyV2} AQP-POOL)
                (ref-P|RPS:module{OuronetPolicyV2} RPS)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (ref-P|DPDC-T:module{OuronetPolicyV2} DPDC-T)
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|SWPLC:module{OuronetPolicyV2} SWPLC)
                (ref-P|ORBR:module{OuronetPolicyV2} OUROBOROS)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (ref-P|VST:module{OuronetPolicyV2} VST)
                (dg:guard (create-capability-guard (SECURE)))
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|FVT|CALLER)))
                (rg:guard (create-capability-guard (P|FVT|REMOTE-GOV)))
            )
            (ref-P|RPS::P|A_AddIMP dg)
            (ref-P|SCR::P|A_AddIMP dg)
            (ref-P|AQP::P|A_AddIMP dg)
            (ref-P|AQP::P|A_Add "FVT|RemoteAqpGov" rg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|DPDC-T::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|SWPLC::P|A_AddIMP mg)
            (ref-P|ORBR::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            (ref-P|VST::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )
    (defconst CT_FVT_RPS_PREC 48)
    (defconst FVT|DSA-ORACLE-KEY:string "GLOBAL")
    (defconst STREAM_EPOCH:time (time "1970-01-01T00:00:00Z")
        "Default stream-last-release for a lane with no live stream (irrelevant while stream-count = 0).")
    (defconst STREAM_MIN_UPS 10000000
        "Anti-degeneracy floor: min smallest-token-units released per second for a streamed inject. \
       \ Precision-normalized — the effective min rate is STREAM_MIN_UPS * 10^(-reward-decimals), so it is \
       \ uniform across tokens (a 24-dp token clears it with a tiny amount; a 12-dp token needs ~0.864/24h).")
    (defconst STREAM_MAX_DURATION 31536000
        "Max stream duration in seconds (365 days).")
    (defconst STREAM_MIN_DURATION 3600
        "Min stream duration in seconds (1 hour). duration = 0 means an INSTANT inject (unchanged path).")
    (defconst STREAM_MAX_LANES 49
        "Hard ceiling on concurrent streams per lane (7x7 grid). The per-account cap (URC_MaxStreamLanes, by \
       \ Elite tier of the FVT owner konto) is always <= this.")
    (defconst DSA_ORACLE_TTL 90000
        "Oracle validity window in seconds (25h = a daily oracle write + 1h overlap, so there is never a gap \
       \ between last-write-expired and next-write). At inject, a delegation member whose last oracle write is \
       \ older than this (now − oracle-ts > DSA_ORACLE_TTL) captures NOTHING (effective weight 0 ⇒ its whole \
       \ share routes to the royalty pool). Only consulted when the FVT's oracle-on flag is set.")
    (defconst SWEEP-CHUNK-GAS-BUDGET 2000000
        "Nominal per-tx gas envelope the sweep CC-batch chunk cap is sized against (backstop, not the optimizer).")
    (defconst SWEEP-GAS-PER-HOLDER 2000
        "Per-holder backstop for the re-score recompute (settle across every reward stream + ANK aggregate \
       \ refold + deb refresh + mirror resync). MEASURED (REPL/Kursan/AQP-scale-sweep.repl, final hoisted \
       \ code): gas(n) = 81,040 + 1,684*n on a single-score/single-stream FVT → ~1,139 holders fit 2M. Set to \
       \ 2,000 (slope + ~19% margin) → SWEEP-CHUNK-MAX = 1,000 (1,000 holders = 1.77M, headroom). NOT the \
       \ optimizer: the UI sizes real chunks by simulating (/local) against the true model-dependent gas (richer \
       \ FVTs settle across more streams → higher per-holder → simulate lower), and the node gas meter is the \
       \ real enforcement (an oversized chunk aborts atomically — submitter's gas, offset unchanged, retry smaller).")
    (defconst SWEEP-CHUNK-MAX (/ SWEEP-CHUNK-GAS-BUDGET SWEEP-GAS-PER-HOLDER)
        "1,000 holders/chunk — the UI's optimistic seed + a coarse safety ceiling; refined by simulation.")
    (defconst INJECT-FIX-CHUNK-GAS-BUDGET 2000000
        "Nominal per-tx gas envelope the inject-fix chunk cap is sized against (backstop, not the optimizer).")
    (defconst INJECT-FIX-GAS-PER-USER 6500
        "Per-stale-user backstop for the enforced-fresh deb-fix (settle across every reward stream + deb refresh \
       \ + mirror resync). MEASURED (REPL/Kursan/AQP-scale-inject.repl, final hoisted code): gas(n) = 199,096 + \
       \ 5,189*n on a single-score/single-stream FVT → ~347 users fit 2M. Set to 6,500 (slope + ~25% margin) → \
       \ INJECT-FIX-CHUNK-MAX = 307 (307 users = 1.79M, headroom). NOT the optimizer — the UI sizes real chunks \
       \ by simulating (/local) and the node gas meter is the real ceiling; an oversized chunk aborts atomically \
       \ (retry smaller). Richer FVTs → higher fixed + per-user → simulate lower.")
    (defconst INJECT-FIX-CHUNK-MAX (/ INJECT-FIX-CHUNK-GAS-BUDGET INJECT-FIX-GAS-PER-USER)
        "307 stale users/chunk — the UI's optimistic seed + a coarse safety ceiling; refined by simulation.")
    (defconst CT_FORCED_FIX_RATE:decimal 10.0)
    (defconst BAR                                       (CT_Bar))
    (defconst AQP|SC_NAME                               (CT_AqpScName))
    (defconst GAS|ISSUE-FVT                         (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-fvt")))
    (defconst GAS|ADD-SCORE-ENTITY                  (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "add-score-entity")))
    (defconst GAS|ISSUE-MULTIPLET-FAMILY            (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-multiplet")))
    (defconst GAS|TOGGLE-SCORE-ENTITY-LINK          (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-link-toggle")))
    (defconst GAS|SET-MOSAIC                        (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|ADD-REWARD-LINK                   (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "add-reward-link")))
    (defconst GAS|TOGGLE-REWARD-LINK                (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-link-toggle")))
    (defconst GAS|SET-QUALITY-SPLIT                 (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|SET-COMMON-DENOMINATOR            (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|SET-SPLIT-MODE                    (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|INJECT                            (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "aqp-inject")))
    (defconst GAS|COLLECT                           (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "aqp-collect")))
    (defconst GAS|UNSTALE                           (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "unstale")))
    (defconst CT_REWARD_KIND_PLAIN                      "PLAIN")
    (defconst CT_REWARD_KIND_MULTIPLET_BASE             "MULTIPLET_BASE")
    (defconst CT_REWARD_KIND_DOMINANCE_SPLIT            "DOMINANCE_SPLIT")
    (defconst CT_DOM_FORBIDDEN_PREFIXES:[string]        ["F|" "R|" "B|" "S|" "W|" "P|"])
    (defconst CT_REWARD_MODE_HOMOGENEOUS                "HOMOGENEOUS")
    (defconst CT_REWARD_MODE_HETEROGENEOUS              "HETEROGENEOUS")
    (defconst CT_SCORE_ENTITY_SCORE                     1)
    (defconst CT_SCORE_ENTITY_TRIPLET                   3)
    (defconst CT_FVT_NO_HUB                             -1)
    (defconst CT_MEMBERSHIP_MODE_BAR                    "BAR")
    (defconst CT_MEMBERSHIP_MODE_SCORE                  "SCORE")
    (defconst CT_MEMBERSHIP_MODE_TRUE_TRIPLET           "TRUE-TRIPLET")
    (defconst CT_MEMBERSHIP_MODE_STANDARD_TRIPLET       "STANDARD-TRIPLET")
    (defconst CT_SPLIT_MODE_STAKED                      "SPLIT|STAKED") 
    (defconst CT_SPLIT_MODE_TVL                         "SPLIT|TVL")    
    (defconst CT_SPLIT_MODE_NA                          "|")            
    (deftable FVT|T:{AcquisitionSchemasV10.FVT|Schema})                               
    (deftable FVT|T|VacateFreeze:{AcquisitionSchemasV10.FVT|VacateFreeze})            
    (deftable FVT|T|SweepProgress:{AcquisitionSchemasV10.FVT|SweepProgress})          
    (defcap SECURE ()
        true
    )
    (defcap FVT|C>RELEASE-SPECIAL-CUSTODIAL
        (patron:string pool-id:string executee:string dpof-id:string nonce:integer staked:decimal)
        @event
        (enforce
            (> staked 0.0)
            "No custodial sleeping position for that (pool, dpof, nonce, beneficiary)"
        )
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-VST:module{VestingV5} VST)
            )
            (ref-DALOS::UEV_EnforceAccountExists executee)
            (let
                (
                    (supply:decimal (ref-DPOF::UR_NonceSupply dpof-id nonce))
                    (culled:decimal (at 0 (ref-VST::URC_CullMetaDataAmountWithObject dpof-id nonce)))
                )
                (enforce
                    (= supply culled)
                    (format "{} Nonce {} cannot be unsleeped yet" [dpof-id nonce])
                )
            )
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap FVT|C>REASSIGN-ORTO-BENEFICIARY
        (patron:string pool-id:string owner:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string staked:decimal)
        @event
        (enforce
            (> staked 0.0)
            "No position for that (pool, dpof, nonce, owner, current beneficiary)"
        )
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner)
            (ref-DALOS::UEV_EnforceAccountExists new-beneficiary)
            (ref-DALOS::UEV_EnforceAccountType new-beneficiary false)
            (enforce
                (!= current-beneficiary new-beneficiary)
                "Reassignment must name a different beneficiary"
            )
            (compose-capability (P|SECURE-CALLER))
        )
    )
    (defcap FVT|C>REASSIGN-COLLECTABLE-BENEFICIARY
        (patron:string pool-id:string owner:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string staked:integer)
        @event
        (enforce
            (> staked 0)
            "No position for that (pool, collectable, nonce, owner, current beneficiary)"
        )
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner)
            (ref-DALOS::UEV_EnforceAccountExists new-beneficiary)
            (ref-DALOS::UEV_EnforceAccountType new-beneficiary false)
            (enforce
                (!= current-beneficiary new-beneficiary)
                "Reassignment must name a different beneficiary"
            )
            (compose-capability (P|SECURE-CALLER))
        )
    )
    (defcap FVT|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY
        (patron:string pool-id:string owner:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string staked:decimal rollup:decimal)
        @event
        (enforce
            (fold (and) true [(> amount 0.0) (<= amount staked) (<= amount rollup)])
            "Invalid amount: must be positive and not exceed the current staked/rollup balance"
        )
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner)
            (ref-DALOS::UEV_EnforceAccountExists new-beneficiary)
            (ref-DALOS::UEV_EnforceAccountType new-beneficiary false)
            (enforce
                (!= current-beneficiary new-beneficiary)
                "Reassignment must name a different beneficiary"
            )
            (compose-capability (P|SECURE-CALLER))
        )
    )
    (defcap FVT|C>CLEAR-POOL-SWEEP
        (patron:string pool-id:string)
        @event
        (compose-capability (SECURE))
    )
    (defcap FVT|C>ISSUE-FVT
        (fvt-name:string owner-konto:string fvt-class:integer common-denominator:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (fvt-id:string (ref-U|DALOS::UDC_Makeid fvt-name))
            )
            (enforce
                (fold (and) true
                    [
                        (>= fvt-class 0)
                        (<= fvt-class 2)
                        (not (ref-RPS::URC_FvtExists fvt-id))
                    ]
                )
                "Invalid FVT issue: fvt-class must be 0..2 and fvt-name must be unused"
            )
            (if (= fvt-class 0)
                (enforce
                    (fold (and) true
                        [
                            (!= common-denominator BAR)
                            (!= common-denominator "|")
                        ]
                    )
                    "Farm FVT requires a full native DPTF common-denominator"
                )
                (enforce (= common-denominator "|") "Vault/Treasury FVT common-denominator must be |")
            )
            (if (= fvt-class 0)
                (ref-DPTF::UEV_id common-denominator)
                true
            )
            (ref-U|ATS::UEV_AutostakeIndex fvt-name)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (ref-DALOS::UEV_EnforceAccountType owner-konto false)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>ROTATE-OWNERSHIP-FVT (executor:string fvt-id:string new-owner-konto:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-now:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (can-change-owner:bool (UR_FVT|CanChangeOwner fvt-id))
            )
            (enforce
                (and can-change-owner (!= new-owner-konto owner-now))
                "FVT owner rotation requires can-change-owner true and a distinct new owner-konto"
            )
            (enforce (= executor owner-now)
                (format "Executor {} is not the current owner of FVT {} (owner is {})"
                    [executor fvt-id owner-now]))
            (ref-DALOS::CAP_EnforceAccountOwnership owner-now)
            (ref-DALOS::UEV_EnforceAccountType new-owner-konto false)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>CONTROL-FVT (executor:string fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (can-upgrade:bool (UR_FVT|CanUpgrade fvt-id))
            )
            (enforce can-upgrade "FVT control update requires can-upgrade true")
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>SET-COMMON-DENOMINATOR (executor:string fvt-id:string common-denominator:string)
        @event
        (UEV_ExecutorIzFvtOwner executor fvt-id)
        (UEV_SetCommonDenominatorContext fvt-id common-denominator)
        (compose-capability (SECURE))
    )
    (defcap FVT|C>SET-MOSAIC (executor:string fvt-id:string mosaic:bool)
        @event
        (UEV_ExecutorIzFvtOwner executor fvt-id)
        (UEV_SetMosaicContext fvt-id mosaic)
        (compose-capability (SECURE))
    )
    (defcap FVT|C>ADD-SCORE-ENTITY
        (executor:string fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (UEV_ExecutorIzFvtOwner executor fvt-id)
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
                (UEV_AddScoreEntityContextFor fvt-id score-entity-type score-entity-id
                    swpair ghost-weight fvt-owner)
                (UEV_StreamEligibleMemberOk fvt-id score-entity-type score-entity-id)
            )
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>RECOMPUTE-MEMBER-COUNTS (patron:string fvt-id:string)
        @event
        (compose-capability (SECURE))
    )
    (defcap FVT|C>ISSUE-FROM-LATCHED-TEMPLATE (executor:string fvt-id:string base-name:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (enforce (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                "Only a farm has a template to build from")
            (enforce (= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR)
                "A delegation vault carries its own template -- open an agency instead")
            (enforce (ref-RPS::URC_FvtIzLatched fvt-id)
                "This farm has no template yet -- nothing to build from")
            (enforce (URC_FarmTemplateBuildable fvt-id)
                "This farm's template names no exemplar to build from")
            (enforce (!= base-name "") "A score needs a name")
            (compose-capability (SECURE))
        )
    )
    (defcap FVT|C>LATCH-FARM-TEMPLATE (executor:string fvt-id:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (UEV_ExecutorIzFvtOwner executor fvt-id)
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
                (enforce (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                    "Only a farm takes a template -- vaults and treasuries are single-user")
                (enforce (= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR)
                    "A delegation vault has its own template -- this is for ordinary farms")
                (enforce (not (ref-RPS::URC_FvtIzLatched fvt-id))
                    "This farm is already latched -- clear the template first, which needs it empty")
                (enforce (ref-RPS::URC_FvtMemberCountsCoherent fvt-id)
                    "Farm member counters disagree with the membership: run AQP-FVT|CC_RecomputeMemberCounts first")
                (enforce (= (ref-RPS::URC_FvtEnabledMemberCount fvt-id) 1)
                    "Latching takes the template from the farm's ONE enabled member: add exactly one first")
            )
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>CLEAR-FARM-TEMPLATE (executor:string fvt-id:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (UEV_ExecutorIzFvtOwner executor fvt-id)
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
                (enforce (= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR)
                    "A delegation vault has its own template -- this is for ordinary farms")
                (enforce (ref-RPS::URC_FvtIzLatched fvt-id)
                    "This farm has no template to clear")
                (enforce (ref-RPS::URC_FvtMemberCountsCoherent fvt-id)
                    "Farm member counters disagree with the membership: run AQP-FVT|CC_RecomputeMemberCounts first")
                (enforce (= (ref-RPS::URC_FvtEnabledMemberCount fvt-id) 0)
                    "Disable every member before clearing the template")
            )
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>REGISTER-SCORE-ENTITY
        (executor:string fvt-id:string score-entity-type:integer score-entity-id:string
         swpair:string ghost-weight:decimal)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (enforce (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                "Only a farm admits other accounts' scores -- vaults and treasuries are single-user")
            (enforce (not (ref-RPS::URC_FvtPendingExists fvt-id score-entity-id))
                "This score is already registered with this farm and awaiting a decision")
            (UEV_AddScoreEntityContextFor fvt-id score-entity-type score-entity-id
                swpair ghost-weight executor)
            (UEV_StreamEligibleMemberOk fvt-id score-entity-type score-entity-id)
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>ADMIT-SCORE-ENTITY
        (executor:string fvt-id:string score-entity-type:integer score-entity-id:string
         swpair:string ghost-weight:decimal)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                    (registrant:string (ref-RPS::UR_FVT-PND|Registrant fvt-id score-entity-id))
                )
                (UEV_ExecutorIzFvtOwner executor fvt-id)
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
                (enforce (!= registrant BAR)
                    "No standing registration for this score on this farm")
                (UEV_AddScoreEntityContextFor fvt-id score-entity-type score-entity-id
                    swpair ghost-weight registrant)
                (UEV_StreamEligibleMemberOk fvt-id score-entity-type score-entity-id)
            )
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>REJECT-SCORE-ENTITY (executor:string fvt-id:string score-entity-id:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            (enforce (ref-RPS::URC_FvtPendingExists fvt-id score-entity-id)
                "No standing registration for this score on this farm")
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>WITHDRAW-SCORE-ENTITY (executor:string fvt-id:string score-entity-id:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (registrant:string (ref-RPS::UR_FVT-PND|Registrant fvt-id score-entity-id))
                )
                (enforce (!= registrant BAR)
                    "No standing registration for this score on this farm")
                (enforce (= executor registrant)
                    "Only the account that registered this score may withdraw it")
                (ref-DALOS::CAP_EnforceAccountOwnership registrant)
            )
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>LATCH-STREAM-ELIGIBLE (executor:string fvt-id:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (enforce (not (UR_FVT|StreamEligible fvt-id))
                "FVT is already stream-eligible — the latch is one-way")
            (map
                (lambda (m:string)
                    (UEV_DriftLockedScoreEntity (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id m) m)
                )
                (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id)
            )
            (compose-capability (SECURE))
        )
    )
    (defcap FVT|C>ISSUE-MULTIPLET-FAMILY
        (
            executor:string
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
        )
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (UEV_IssueMultipletFamilyContext token-0-id token-1-id token-2-id ats-0-1-id ats-1-2-id)
        (compose-capability (SECURE))
    )
    (defcap FVT|C>TOGGLE-SCORE-ENTITY-LINK
        (executor:string fvt-id:string score-entity-type:integer score-entity-id:string enabled:bool)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id score-entity-id) "ScoreEntityLink row must exist")
            (enforce (= score-entity-type (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)) "score-entity-type mismatch")
            (if enabled (UEV_StreamEligibleMemberOk fvt-id score-entity-type score-entity-id) true)
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>ADD-REWARD-LINK
        (executor:string fvt-id:string reward-dptf-ids:[string] segmentation:bool reward-kind:string multiplet-family-id:string dominance-split:bool)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-RPS::UEV_AddRewardLinkContext fvt-id (at 0 reward-dptf-ids) reward-kind multiplet-family-id)
        (compose-capability (SECURE))
    )
    )
    (defcap FVT|C>SET-QUALITY-SPLIT
        (executor:string fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-RPS::UEV_QualitySplitContext fvt-id reward-dptf-id mode bronze-split silver-split gold-split)
        (compose-capability (SECURE))
    )
    )
    (defcap FVT|C>SET-SPLIT-MODE (executor:string fvt-id:string split-mode:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (enforce
                (and (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                     (or (= split-mode CT_SPLIT_MODE_STAKED) (= split-mode CT_SPLIT_MODE_TVL)))
                "Split-mode: farm (class 0) only, value must be SPLIT|STAKED or SPLIT|TVL")
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>SET-MIN-INJECT-AMOUNT (executor:string fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (enforce (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) "Reward link row must exist")
            (enforce (> min-inject-amount 0.0) "Minimum inject amount must be positive")
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>TOGGLE-REWARD-LINK (executor:string fvt-id:string reward-dptf-id:string enabled:bool)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) "Reward link row must exist")
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>UNSTALED
        (op:string subject:string lane:string fixed-count:integer penalized:bool)
        @event
        true
    )
    (defcap FVT|C>INJECT
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        @event
        (UEV_InjectContext patron fvt-id reward-dptf-id amount)
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defcap FVT|C>INJECT-STREAM
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        @event
        (UEV_InjectContext patron fvt-id reward-dptf-id amount)
        (UEV_StreamParams reward-dptf-id amount duration)
        (enforce (UR_FVT|StreamEligible fvt-id)
            "FVT is not stream-eligible: the owner must latch it (AQP-FVT|CC_LatchStreamEligible) after making every member drift-locked — use an instant inject instead, which fixes staleness inline")
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defcap FVT|C>INJECT-FIX (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (enforce (not (UR_FVT|VacateFrozen fvt-id)) "FVT is frozen: a pool it serves is mid-vacate")
        (enforce (and (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) (ref-RPS::UR_FVT-RG|RewardEnabled fvt-id reward-dptf-id))
            "Reward link row must exist and be enabled for a fix pass")
        (enforce (and (> chunk 0) (<= chunk INJECT-FIX-CHUNK-MAX))
            "Inject-fix chunk out of range — the UI sizes it by simulation, the gas meter is the real ceiling")
        (compose-capability (P|SECURE-CALLER))
    )
    )
    (defcap FVT|C>UNSTALE-ALL (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        )
        (enforce (not (UR_FVT|VacateFrozen fvt-id)) "FVT is frozen: a pool it serves is mid-vacate")
        (enforce (and (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) (ref-RPS::UR_FVT-RG|RewardEnabled fvt-id reward-dptf-id))
            "Reward link row must exist and be enabled for an unstale pass")
        (enforce (and (> chunk 0) (<= chunk INJECT-FIX-CHUNK-MAX))
            "Unstale chunk out of range — the UI sizes it by simulation, the gas meter is the real ceiling")
        (compose-capability (P|SECURE-CALLER))
    )
    )
    (defcap FVT|C>SWEEP-REVOKE (patron:string executor:string anchor-id:string)
        @event
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::UEV_ExecutorIzAnchorAuthority executor anchor-id)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap FVT|C>COLLECT
        (patron:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @event
        (UEV_CollectContext patron fvt-id score-entity-type score-entity-id reward-dptf-id)
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defcap FVT|XE>SWEEP-BRACKET (anchor-id:string)
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap FVT|C>SWEEP-DRAIN (patron:string anchor-id:string chunk:integer)
        @event
        (enforce (UR_FVT|SweepActive anchor-id) "No active sweep for this anchor")
        (enforce (and (> chunk 0) (<= chunk SWEEP-CHUNK-MAX))
            "Sweep chunk out of range — the UI sizes it by simulation, the gas meter is the real ceiling")
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap FVT|C>UNSTALE-MY-SCORES (executor:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap FVT|C>TRUE-FUNGIBLE-STAKE-FLOW
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (pool-class-ok:bool (ref-AQP::URC_StakeTrueFungiblePoolClassOk pool-id))
                (stake-admission-ok:bool (if direction (ref-AQP::URC_PoolStakeAdmissionOk pool-id) (ref-AQP::URC_PoolUnstakeAdmissionOk pool-id)))
                (dptf-pool-ok:bool (ref-AQP::URC_StakeTrueFungibleDptfMatchesPool pool-id dptf-id))
                (fvt-ready:bool (if direction (ref-RPS::URC_PoolEmployedScoresFvtStakeReady pool-id) true))
            )
            (enforce pool-class-ok "Invalid pool-id: TF stake requires aqp-class 0 or 1")
            (enforce stake-admission-ok "Invalid pool-id: pool stake disabled or has no employed scores")
            (enforce dptf-pool-ok "Invalid dptf-id: leg does not match pool canonical asset")
            (if direction
                (enforce fvt-ready "Invalid FVT reward pipeline: employed score missing enabled FVT ScoreEntityLink or reward DPTF")
                true
            )
            (ref-RPS::UEV_TrueFungibleStakeOwnerAccount owner-id)
            (ref-RPS::UEV_TrueFungibleStakeBeneficiaryAccount beneficiary-id)
            (ref-RPS::UEV_TrueFungibleStakeNotReserved dptf-id)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>ORTO-FUNGIBLE-STAKE-FLOW
        (pool-id:string owner-id:string tracker-owner:string beneficiary-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (mx-earning:bool
                    (and (ref-SCR::URC_OrtoDpofIsSpecialLeg dpof-id)
                         (ref-SCR::URC_OrtoDpofUsesSleepingMultiplier dpof-id)))
                (custodial:bool (= tracker-owner AQP|SC_NAME))
                (all-matured:bool
                    (if (and (not direction) mx-earning)
                        (fold (and) true
                            (map (lambda (n:integer)
                                     (<= (ref-SCR::URC_SCR|LiveRemainingTerm dpof-id n) 0.0))
                                 nonces))
                        true))
                (stake-admission-ok:bool (if direction (ref-AQP::URC_PoolStakeAdmissionOk pool-id) (ref-AQP::URC_PoolUnstakeAdmissionOk pool-id)))
                (fvt-ready:bool (if direction (ref-RPS::URC_PoolEmployedScoresFvtStakeReady pool-id) true))
                (l-n:integer (length nonces))
                (l-a:integer (length nonce-amounts))
            )
            (enforce stake-admission-ok "Invalid pool-id: pool stake disabled or has no employed scores")
            (enforce
                (fold (and) true [(> l-n 0) (= l-n l-a)])
                "Invalid nonces / nonce-amounts: equal positive length required"
            )
            (if direction
                (enforce fvt-ready "Invalid FVT reward pipeline: employed score missing enabled FVT ScoreEntityLink or reward DPTF")
                true
            )
            (if direction
                (enforce (not custodial)
                    "Invalid stake path: pool custody is retired -- the staker owns the position and the maturity lock holds it to term")
                true
            )
            (enforce all-matured
                "A sleeping position that earns a duration multiplier cannot be unstaked before its release date")
            (ref-RPS::UEV_TrueFungibleStakeOwnerAccount owner-id)
            (ref-RPS::UEV_TrueFungibleStakeBeneficiaryAccount beneficiary-id)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>COLLECTABLE-STAKE-FLOW
        (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (stake-admission-ok:bool (if direction (ref-AQP::URC_PoolStakeAdmissionOk pool-id) (ref-AQP::URC_PoolUnstakeAdmissionOk pool-id)))
                (fvt-ready:bool (if direction (ref-RPS::URC_PoolEmployedScoresFvtStakeReady pool-id) true))
                (class-ok:bool (ref-AQP::URC_StakeCollectablePoolClassOk pool-id son))
                (collectable-ok:bool (ref-AQP::URC_StakeCollectableMatchesPool pool-id collectable-id))
                (l-n:integer (length nonces))
                (l-a:integer (length nonce-amounts))
            )
            (enforce stake-admission-ok "Invalid pool-id: pool stake disabled or has no employed scores")
            (enforce class-ok "Invalid pool-id: collectable son does not match pool aqp-class")
            (enforce collectable-ok "Invalid collectable-id: leg does not match pool canonical asset")
            (enforce
                (fold (and) true [(> l-n 0) (= l-n l-a)])
                "Invalid nonces / nonce-amounts: equal positive length required"
            )
            (if direction
                (enforce fvt-ready "Invalid FVT reward pipeline: employed score missing enabled FVT ScoreEntityLink or reward DPTF")
                (ref-AQP::UEV_DelegationFloorOk pool-id owner-id collectable-id nonces nonce-amounts)
            )
            (ref-RPS::UEV_TrueFungibleStakeOwnerAccount owner-id)
            (ref-RPS::UEV_TrueFungibleStakeBeneficiaryAccount beneficiary-id)
            (compose-capability (SECURE))
        )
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
    (defun CT_AqpScName:string
        ()
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::GOV|AQP|SC_NAME)
        )
    )
    (defun UDC_FVT|Schema:object{AcquisitionSchemasV10.FVT|Schema}
        (
            can-upgrade:bool
            can-change-owner:bool
            common-denominator:string
            oracle-on:bool
            stream-eligible:bool
            fvt-id:string
        )
        {"can-upgrade"              : can-upgrade
        ,"can-change-owner"         : can-change-owner
        ,"common-denominator"       : common-denominator
        ,"oracle-on"                : oracle-on
        ,"stream-eligible"          : stream-eligible
        ,"fvt-id"                   : fvt-id}
    )
    (defun UDC_FVT|RewardAggregate:object{AcquisitionSchemasV10.FVT|RewardAggregate}
        (
            fvt-class:integer
            owner-konto:string
            mosaic:bool
            membership-mode:string
            split-mode:string
            total-ghost-tvl-weight:decimal
            total-base-score:decimal
            total-boosted-score:decimal
            total-deb-score:decimal
            total-nzs-count:integer
            earning-leg-count:integer
            enabled-reward-count:integer
            member-link-count:integer
            dsa-family-id:string
            dsa-unit-score:integer
            fvt-id:string
        )
        {"fvt-class"                : fvt-class
        ,"owner-konto"              : owner-konto
        ,"mosaic"                   : mosaic
        ,"membership-mode"          : membership-mode
        ,"split-mode"               : split-mode
        ,"total-ghost-tvl-weight"   : total-ghost-tvl-weight
        ,"total-base-score"         : total-base-score
        ,"total-boosted-score"      : total-boosted-score
        ,"total-deb-score"          : total-deb-score
        ,"total-nzs-count"          : total-nzs-count
        ,"earning-leg-count"        : earning-leg-count
        ,"enabled-reward-count"     : enabled-reward-count
        ,"member-link-count"        : member-link-count
        ,"dsa-family-id"            : dsa-family-id
        ,"dsa-unit-score"           : dsa-unit-score
        ,"fvt-id"                   : fvt-id}
    )
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )
    (defun UR_FVT|Fvt:object{AcquisitionSchemasV10.FVT|Schema} (fvt-id:string)
        (read FVT|T fvt-id)
    )
    (defun UR_FVT|CanUpgrade:bool (fvt-id:string)
        (at "can-upgrade" (read FVT|T fvt-id ["can-upgrade"]))
    )
    (defun UR_FVT|CanChangeOwner:bool (fvt-id:string)
        (at "can-change-owner" (read FVT|T fvt-id ["can-change-owner"]))
    )
    (defun UR_FVT|VacateFrozen:bool (fvt-id:string)
        (with-default-read FVT|T|VacateFreeze fvt-id
            {"frozen": false}
            {"frozen":= frozen}
            frozen
        )
    )
    (defun UR_FVT|SweepProgress:object{AcquisitionSchemasV10.FVT|SweepProgress} (anchor-id:string)
        (with-default-read FVT|T|SweepProgress anchor-id
            {"total": 0, "offset": 0, "active": false}
            {"total" := t, "offset" := o, "active" := a}
            {"total": t, "offset": o, "active": a}
        )
    )
    (defun UR_FVT|SweepActive:bool (anchor-id:string)
        (at "active" (UR_FVT|SweepProgress anchor-id))
    )
    (defun UR_FVT|CommonDenominator:string (fvt-id:string)
        (at "common-denominator" (read FVT|T fvt-id ["common-denominator"]))
    )
    (defun UR_FVT|StreamEligible:bool (fvt-id:string)
        (at "stream-eligible" (read FVT|T fvt-id ["stream-eligible"]))
    )
    (defun UR_FVT|OracleOn:bool (fvt-id:string)
        (at "oracle-on" (read FVT|T fvt-id ["oracle-on"]))
    )
    (defun UR_FVT|FvtId:string (fvt-id:string)
        (at "fvt-id" (read FVT|T fvt-id ["fvt-id"]))
    )
    (defun URC_ScoreClassMatchesFvtClass:bool (fvt-class:integer score-class:integer)
        (if (= fvt-class 0)
            (= score-class 0)
            (if (= fvt-class 1)
                (or (= score-class 1) (= score-class 2))
                (if (= fvt-class 2)
                    (or (= score-class 3) (= score-class 4))
                    false
                )
            )
        )
    )
    (defun URC_ResolveScoreEntitySwpair:string
        (score-entity-type:integer score-entity-id:string fvt-class:integer)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-SWP:module{SwapperV5} SWP)
                (sentinel:string "|")
                (pool-score-id:string
                    (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                        (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id)
                        score-entity-id
                    )
                )
                (pool-id:string (ref-SCR::UR_SCR|ScoreAqpoolLink pool-score-id))
                (asset-id:string (ref-AQP::UR_AQP|PoolAssetId pool-id))
                (aqp-class:integer (ref-AQP::UR_AQP|PoolAqpClass pool-id))
            )
            (if (= fvt-class 0)
                (if (= aqp-class 0)
                    (ref-SWP::UR_GetLpSwpair asset-id)
                    sentinel
                )
                sentinel
            )
        )
    )
    (defun URC_ResolvePoolScoreId:string (score-entity-type:integer score-entity-id:string)
        (let 
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_SCORE)
                (ref-SCR::UR_SCR|ScoreAqpoolLink score-entity-id)
                (ref-SCR::UR_SCR|ScoreAqpoolLink
                    (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id)
                )
            )
        )
    )
    (defun URCi_Issue:object{IgnisCollectorV4.OutputCumulator} (owner-konto:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-FVT|C_Issue" "issue-fvt")
                owner-konto (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_LatchStreamEligible:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-FVT|CC_LatchStreamEligible" "setup")
                (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueStoa:decimal ()
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UC_StoaPrice "issue-fvt")
        ))
    (defun URCi_IssueMultipletFamily:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-FVT|C_IssueMultipletFamily" "issue-multiplet")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_UnstaleMyScores:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-FVT|CC_UnstaleMyScores" "unstale")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun UEV_ExecutorIzFvtOwner (executor:string fvt-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (enforce (= executor (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (format "Executor {} is not the owner of FVT {} (owner is {})"
                    [executor fvt-id (ref-RPS::UR_FVT|OwnerKonto fvt-id)]))
        )
    )
    (defun UEV_SetMosaicContext (fvt-id:string mosaic:bool)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (can-upgrade:bool (UR_FVT|CanUpgrade fvt-id))
            )
            (enforce can-upgrade "FVT mosaic update requires can-upgrade true")
            (enforce
                (= (ref-RPS::UR_FVT|MemberLinkCount fvt-id) 0)
                "Cannot change mosaic while ScoreEntityLink rows exist"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
        )
    )
    )
    (defun UEV_DriftLockedScoreEntity (score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (enforce
                    (fold (and) true
                        [
                            (ref-SCR::UR_SCR|ScoreDriftLocked (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id))
                            (ref-SCR::UR_SCR|ScoreDriftLocked (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                            (ref-SCR::UR_SCR|ScoreDriftLocked (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id))
                        ]
                    )
                    "Every leg of the triplet must be drift-locked (AQP-SCR|C_LockScoreDrift) — a streaming FVT admits no member whose weight can move between stakes"
                )
                (enforce
                    (ref-SCR::UR_SCR|ScoreDriftLocked score-entity-id)
                    "Score must be drift-locked (AQP-SCR|C_LockScoreDrift) — a streaming FVT admits no member whose weight can move between stakes"
                )
            )
        )
    )
    (defun UEV_StreamEligibleMemberOk (fvt-id:string score-entity-type:integer score-entity-id:string)
        (if (UR_FVT|StreamEligible fvt-id)
            (UEV_DriftLockedScoreEntity score-entity-type score-entity-id)
            true
        )
    )
    (defun UEV_FarmMembershipOk
        (fvt-id:string score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (if (or (!= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                    (!= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR))
                true
                (if (ref-RPS::URC_FvtIzLatched fvt-id)
                    (enforce
                        (= (ref-RPS::URC_FarmTemplateFields fvt-id)
                           (ref-RPS::URC_ScoreEntityTemplateFields score-entity-type score-entity-id))
                        "Farm template: this score's shape does not match the one this farm was latched to")
                    (let
                        (
                            (ignore:bool true)
                        )
                        (enforce (ref-RPS::URC_FvtMemberCountsCoherent fvt-id)
                            "Farm member counters disagree with the membership: call AQP-FVT|CC_RecomputeMemberCounts on this farm first")
                        (enforce
                            (= (ref-RPS::URC_FvtEnabledMemberCount fvt-id) 0)
                            "Farm has an enabled member and no template: latch the template before adding a second score")
                    )
                )
            )
        )
    )
    (defun UEV_AddScoreEntityContext
        (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (UEV_AddScoreEntityContextFor fvt-id score-entity-type score-entity-id swpair ghost-weight
                (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        ))
    (defun UEV_AddScoreEntityScoreContext
        (fvt-id:string score-id:string swpair:string ghost-weight:decimal)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (UEV_AddScoreEntityScoreContextFor fvt-id score-id swpair ghost-weight
                (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        ))
    (defun UEV_AddScoreEntityTripletContext
        (fvt-id:string triplet-id:string swpair:string ghost-weight:decimal)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (UEV_AddScoreEntityTripletContextFor fvt-id triplet-id swpair ghost-weight
                (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        ))
    (defun UEV_AddScoreEntityContextFor
        (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal claimant:string)
        (if (= score-entity-type CT_SCORE_ENTITY_SCORE)
            (UEV_AddScoreEntityScoreContextFor fvt-id score-entity-id swpair ghost-weight claimant)
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (UEV_AddScoreEntityTripletContextFor fvt-id score-entity-id swpair ghost-weight claimant)
                (enforce false "score-entity-type must be 1 (score) or 3 (triplet)")
            )
        )
    )
    (defun UEV_AddScoreEntityScoreContextFor
        (fvt-id:string score-id:string swpair:string ghost-weight:decimal claimant:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (fvt-class:integer (ref-RPS::UR_FVT|FvtClass fvt-id))
                (score-owner:string (ref-SCR::UR_SCR|ScoreOwnerKonto score-id))
                (score-class:integer (ref-SCR::UR_SCR|ScoreClass score-id))
                (fvt-link:string (ref-SCR::UR_SCR|ScoreFvtLink score-id))
                (aqpool-link:string (ref-SCR::UR_SCR|ScoreAqpoolLink score-id))
                (lp-denom:string (ref-SCR::UR_SCR|ScoreLpDenominator score-id))
                (common-denom:string (UR_FVT|CommonDenominator fvt-id))
                (expected-swpair:string (URC_ResolveScoreEntitySwpair CT_SCORE_ENTITY_SCORE score-id fvt-class))
            )
            (enforce (= score-owner claimant) "Score owner must match the account offering it")
            (enforce
                (or (ref-RPS::UR_FVT|Mosaic fvt-id)
                    (let
                        (
                            (mode:string (ref-RPS::UR_FVT|MembershipMode fvt-id))
                        )
                        (or (= mode CT_MEMBERSHIP_MODE_BAR) (= mode CT_MEMBERSHIP_MODE_SCORE))
                    ))
                "Non-mosaic FVT locked to score membership only")
            (enforce
                (fold (and) true
                    [(not (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id score-id))
                     (= fvt-link BAR) (!= aqpool-link BAR)
                     (URC_ScoreClassMatchesFvtClass fvt-class score-class)
                     (= swpair expected-swpair)])
                "Invalid AddScoreEntity score: row exists, links, class, or swpair mismatch")
            (if (= fvt-class 0)
                (enforce (fold (and) true [(= lp-denom common-denom) (> ghost-weight 0.0)])
                    "Farm score: lp-denominator and ghost weight required")
                (enforce (fold (and) true [(= swpair "|") (= ghost-weight 0.0)])
                    "Vault/Treasury score: swpair | and zero ghost weight"))
        )
    )
    )
    (defun UEV_AddScoreEntityTripletContextFor
        (fvt-id:string triplet-id:string swpair:string ghost-weight:decimal claimant:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (enforce (ref-SCR::URC_TripletExists triplet-id) "Triplet must be issued in AQP-SCORE"))
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (fvt-class:integer (ref-RPS::UR_FVT|FvtClass fvt-id))
                (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id))
                (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id))
                (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id))
                (triplet-cat:string (ref-SCR::UR_SCR|TripletCategory triplet-id))
                (is-true-triplet:bool (ref-SCR::UR_SCR|TripletTrueTriplet triplet-id))
                (silver-owner:string (ref-SCR::UR_SCR|ScoreOwnerKonto silver-id))
                (silver-aqpool:string (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id))
                (common-denom:string (UR_FVT|CommonDenominator fvt-id))
                (silver-lp-denom:string (ref-SCR::UR_SCR|ScoreLpDenominator silver-id))
                (expected-swpair:string (URC_ResolveScoreEntitySwpair CT_SCORE_ENTITY_TRIPLET triplet-id fvt-class))
            )
            (enforce (ref-SCR::URC_TripletCategoryMatchesFvtClass triplet-cat fvt-class) "Triplet category must match FVT class")
            (enforce
                (or (ref-RPS::UR_FVT|Mosaic fvt-id)
                    (let
                        (
                            (mode:string (ref-RPS::UR_FVT|MembershipMode fvt-id))
                        )
                        (fold (or) false
                            [(= mode CT_MEMBERSHIP_MODE_BAR)
                             (and (= mode CT_MEMBERSHIP_MODE_TRUE_TRIPLET) is-true-triplet)
                             (and (= mode CT_MEMBERSHIP_MODE_STANDARD_TRIPLET) (not is-true-triplet))])
                    ))
                "Non-mosaic FVT membership mode mismatch for triplet admission")
            (enforce
                (fold (and) true
                    [(= silver-owner claimant)
                     (not (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id triplet-id))
                     (!= silver-aqpool BAR) (= swpair expected-swpair)
                     (= (ref-SCR::UR_SCR|ScoreFvtLink bronze-id) BAR)
                     (= (ref-SCR::UR_SCR|ScoreFvtLink silver-id) BAR)
                     (= (ref-SCR::UR_SCR|ScoreFvtLink golden-id) BAR)])
                "Invalid AddScoreEntity triplet: row exists, links, or swpair mismatch")
            (if (= fvt-class 0)
                (enforce (fold (and) true [(= silver-lp-denom common-denom) (> ghost-weight 0.0)])
                    "Farm triplet: lp-denominator and ghost weight required")
                (enforce (fold (and) true [(= swpair "|") (= ghost-weight 0.0)])
                    "Vault/Treasury triplet: swpair | and zero ghost weight"))
        )
    )
    )
    (defun UEV_IssueMultipletFamilyContext
        (
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
        )
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (enforce
                (fold (and) true
                    [
                        (not (ref-ATS::UR_Hibernate ats-0-1-id))
                        (not (ref-ATS::UR_Hibernate ats-1-2-id))
                    ]
                )
                "MultipletFamily requires Hibernation OFF on both ATS pairs: the collect ladder can only Coil/Curl"
            )
            (enforce
                (ref-DPTF::URC_IzRBTg ats-0-1-id token-1-id)
                "MultipletFamily token-1 must be reward-bearing on first ATS pair (Coil output)"
            )
            (enforce
                (ref-DPTF::URC_IzRBTg ats-1-2-id token-2-id)
                "MultipletFamily token-2 must be reward-bearing on second ATS pair (Curl output)"
            )
            (enforce
                (fold (and) true
                    [
                        (!= token-0-id token-1-id)
                        (!= token-1-id token-2-id)
                        (!= token-0-id token-2-id)
                        (!= ats-0-1-id BAR)
                        (!= ats-1-2-id BAR)
                        (!= ats-0-1-id ats-1-2-id)
                    ]
                )
                "Invalid MultipletFamily issue: tokens and ATS pairs must be distinct"
            )
            (ref-DPTF::UEV_id token-0-id)
            (ref-DPTF::UEV_id token-1-id)
            (ref-DPTF::UEV_id token-2-id)
            (ref-ATS::UEV_id ats-0-1-id)
            (ref-ATS::UEV_id ats-1-2-id)
            (ref-ATS::UEV_RewardTokenExistance ats-0-1-id token-0-id true)
            (ref-ATS::UEV_RewardTokenExistance ats-1-2-id token-1-id true)
        )
    )
    (defun UEV_InjectContext
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (enforce (not (UR_FVT|VacateFrozen fvt-id)) "FVT is frozen: a pool it serves is mid-vacate")
            (enforce (> amount 0.0) "Inject amount must be positive")
            (enforce (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) "Reward link row must exist")
            (enforce (ref-RPS::UR_FVT-RG|RewardEnabled fvt-id reward-dptf-id) "Reward token is disabled for inject")
            (enforce
                (>= amount (ref-RPS::UR_FVT-RG|MinInjectAmount fvt-id reward-dptf-id))
                "Inject amount is below this lane's minimum"
            )
            (ref-DALOS::UEV_EnforceAccountExists patron)
            (ref-DPTF::UEV_id reward-dptf-id)
            (ref-DPTF::UEV_Amount reward-dptf-id amount)
        )
    )
    )
    (defun UEV_StreamParams:bool
        (reward-dptf-id:string amount:decimal duration:integer)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (reward-dec:integer (ref-DPTF::UR_Decimals reward-dptf-id))
                (min-rate:decimal (/ (dec STREAM_MIN_UPS) (dec (^ 10 reward-dec))))
                (rate:decimal (/ amount (dec duration)))
            )
            (enforce
                (fold (and) true
                    [ (>= duration STREAM_MIN_DURATION)
                      (<= duration STREAM_MAX_DURATION)
                      (>= rate min-rate) ])
                "FVT|Stream: duration must be 1h..365d and rate >= STREAM_MIN_UPS/sec (raise amount or shorten duration)")
        )
    )
    (defun UEV_CollectContext
        (patron:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (reward-kind:string (ref-RPS::UR_FVT-RG|RewardKind fvt-id reward-dptf-id))
                (pool-id:string
                    (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                        (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                        (ref-SCR::UR_SCR|ScoreAqpoolLink score-entity-id)))
            )
            (enforce (not (ref-AQP::UR_AQP|PoolSweepInProgress pool-id))
                "Collect is frozen while a re-score sweep is in progress on this pool")
            (enforce (not (UR_FVT|VacateFrozen fvt-id)) "FVT is frozen: a pool it serves is mid-vacate")
            (enforce (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) "Reward link row must exist")
            (enforce (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id score-entity-id) "ScoreEntityLink row must exist")
            (enforce (= score-entity-type (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)) "score-entity-type mismatch")
            (if (and (= reward-kind CT_REWARD_KIND_MULTIPLET_BASE) (= score-entity-type CT_SCORE_ENTITY_TRIPLET))
                (enforce
                    (fold (and) true
                        [
                            (!= (ref-RPS::UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id) BAR)
                            (ref-RPS::URC_MultipletFamilyExists (ref-RPS::UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id))
                            (ref-RPS::UR_FVT-MF|Active (ref-RPS::UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id))
                        ]
                    )
                    "MULTIPLET_BASE collect requires active MultipletFamily on global row"
                )
                true
            )
            (ref-DALOS::CAP_EnforceAccountOwnership patron)
            (ref-DPTF::UEV_id reward-dptf-id)
        )
    )
    )
    (defun UEV_SetCommonDenominatorContext (fvt-id:string common-denominator:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (can-upgrade:bool (UR_FVT|CanUpgrade fvt-id))
                (fvt-class:integer (ref-RPS::UR_FVT|FvtClass fvt-id))
            )
            (enforce can-upgrade "SetCommonDenominator requires can-upgrade true")
            (enforce (= fvt-class 0) "SetCommonDenominator applies to farm (class 0) FVT only")
            (enforce
                (not (ref-RPS::URC_FvtHasScoreEntityLinks fvt-id))
                "Cannot change common-denominator after ScoreEntityLink rows exist"
            )
            (enforce
                (fold (and) true
                    [
                        (!= common-denominator BAR)
                        (!= common-denominator "|")
                    ]
                )
                "common-denominator must be a full native DPTF id"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (ref-DPTF::UEV_id common-denominator)
        )
    )
    )
    (defun WI_Fvt:string
        (fvt-id:string row:object{AcquisitionSchemasV10.FVT|Schema})
        (require-capability (SECURE))
        (insert FVT|T fvt-id row)
    )
    (defun WU2_Fvt|Control:string
        (fvt-id:string can-upgrade:bool can-change-owner:bool)
        (require-capability (SECURE))
        (update FVT|T fvt-id
            {"can-upgrade": can-upgrade, "can-change-owner": can-change-owner}
        )
    )
    (defun WU_Fvt|CommonDenominator:string
        (fvt-id:string common-denominator:string)
        (require-capability (SECURE))
        (update FVT|T fvt-id {"common-denominator": common-denominator})
    )
    (defun WU_FvtVacateFreeze:string (fvt-id:string frozen:bool)
        (require-capability (SECURE))
        (write FVT|T|VacateFreeze fvt-id {"frozen": frozen})
    )
    (defun WU_FvtSweepProgress:string (anchor-id:string total:integer offset:integer active:bool)
        (require-capability (SECURE))
        (write FVT|T|SweepProgress anchor-id {"total": total, "offset": offset, "active": active})
    )
    (defun WU_Fvt|OracleOn:string
        (fvt-id:string oracle-on:bool)
        (require-capability (SECURE))
        (update FVT|T fvt-id {"oracle-on": oracle-on})
    )
    (defun WU_Fvt|StreamEligible:string
        (fvt-id:string)
        (require-capability (SECURE))
        (update FVT|T fvt-id {"stream-eligible": true})
    )
    (defun XI_IssueFvt:string
        (fvt-id:string fvt-class:integer owner-konto:string common-denominator:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (WI_Fvt fvt-id
            (UDC_FVT|Schema true true common-denominator false false fvt-id)
        )
        (ref-RPS::XE_FvtRewardAggregate fvt-id
            (UDC_FVT|RewardAggregate fvt-class owner-konto true CT_MEMBERSHIP_MODE_BAR
                (if (= fvt-class 0) CT_SPLIT_MODE_STAKED CT_SPLIT_MODE_NA)
                0.0 0.0 0.0 0.0 0 0 0 0 BAR 0 fvt-id)
        )
    )
    )
    (defun XI_LatchStreamEligible:string
        (fvt-id:string)
        (WU_Fvt|StreamEligible fvt-id)
    )
    (defun XI_Control:string
        (fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (WU2_Fvt|Control fvt-id new-can-upgrade new-can-change-owner)
        fvt-id
    )
    (defun XI_SetCommonDenominator:string
        (fvt-id:string common-denominator:string)
        (WU_Fvt|CommonDenominator fvt-id common-denominator)
    )
    (defun XI_RefreshTrueFungibleStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string dptf-id:string)
        (require-capability (SECURE))
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (total-dptf-amount:decimal (ref-AQP::UR_AQP|BenDptfTotalBalance beneficiary-id dptf-id))
                (ico-ank:object{IgnisCollectorV4.OutputCumulator}
                    (ref-ANK::XE_UpdateTrueFungibleUserAnchorValues beneficiary-id dptf-id total-dptf-amount)
                )
                (ico-aqp:object{IgnisCollectorV4.OutputCumulator}
                    (ref-AQP::XB_SetBenDptfAnkSyncCount beneficiary-id dptf-id)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico-ank ico-aqp] [])
        )
    )
    (defun XI_RefreshCollectableStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (require-capability (SECURE))
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (if son
                (ref-ANK::XE_UpdateSemiFungibleUserAnchorValues
                    beneficiary-id collectable-id nonces nonce-amounts direction
                )
                (ref-ANK::XE_UpdateNonFungibleUserAnchorValues
                    beneficiary-id collectable-id nonces direction
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-IGNIS::UDC_LegCumulator "stake-anchor-refresh" AQP|SC_NAME)
                    (ref-AQP::XB_SetBenCollectableAnkSyncCount beneficiary-id collectable-id son)
                ]
                []
            )
        )
    )
    (defun XE_SweepBegin:string (anchor-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>SWEEP-BRACKET anchor-id)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (score-ids:[string]
                        (ref-ANK::UR_BC|ScoreLinks (ref-ANK::UR_ANK|BoostClassId anchor-id)))
                )
                (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) true)) score-ids)
                (ref-ANK::XE_SweepRevokeAnchor anchor-id)
                (format "Sweep begun for anchor {}: froze {} affected pool(s), anchor swept-revoked." [anchor-id (length score-ids)])
            )
        )
    )
    (defun XE_SweepEnd:string (anchor-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>SWEEP-BRACKET anchor-id)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (score-ids:[string]
                        (ref-ANK::UR_BC|ScoreLinks (ref-ANK::UR_ANK|BoostClassId anchor-id)))
                )
                (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) false)) score-ids)
                (format "Sweep ended for anchor {}: unfroze {} affected pool(s)." [anchor-id (length score-ids)])
            )
        )
    )
    (defun XE_SetFvtVacateFrozen:string (fvt-id:string frozen:bool)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_FvtVacateFreeze fvt-id frozen)
        )
    )
    (defun XE_SetFvtOracleOn:string (fvt-id:string oracle-on:bool)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_Fvt|OracleOn fvt-id oracle-on)
        )
    )
    (defun XE_RefreshTrueFungibleStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string dptf-id:string)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_RefreshTrueFungibleStakeAnchors beneficiary-id dptf-id)
        )
    )
    (defun XE_RefreshCollectableStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_RefreshCollectableStakeAnchors
                beneficiary-id collectable-id son nonces nonce-amounts direction
            )
        )
    )
    (defun XB_FvtInject:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT patron fvt-id reward-dptf-id amount)
            (ref-RPS::XE_FvtInjectCore "MTX-AQP|2|CC_Inject" patron executor fvt-id reward-dptf-id amount)
        )
    )
    )
    (defun C_Issue:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-name:string fvt-class:integer common-denominator:string)
        (P|UEV_IMC)
        (with-capability (FVT|C>ISSUE-FVT fvt-name executor fvt-class common-denominator)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (fvt-id:string (ref-U|DALOS::UDC_Makeid fvt-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueStoa))
                (XI_IssueFvt fvt-id fvt-class executor common-denominator)
                (URCi_Issue executor [fvt-id])
            )
        )
    )
    (defun C_RotateOwnership:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string fvt-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ico:object{IgnisCollectorV4.OutputCumulator} (ref-RPSC::URCi_RotateOwnership fvt-id))
            )
            (with-capability (FVT|C>ROTATE-OWNERSHIP-FVT executor fvt-id executee)
                (ref-RPS::XE_RotateOwnership fvt-id executee)
            )
            ico
        )
    )
    )
    (defun C_Control:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (with-capability (FVT|C>CONTROL-FVT executor fvt-id new-can-upgrade new-can-change-owner)
                (XI_Control fvt-id new-can-upgrade new-can-change-owner)
            )
            (ref-RPSC::URCi_Control fvt-id)
        )
    )
    )
    (defun C_SetCommonDenominator:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string common-denominator:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>SET-COMMON-DENOMINATOR executor fvt-id common-denominator)
                (XI_SetCommonDenominator fvt-id common-denominator)
            )
            (ref-RPSC::URCi_SetCommonDenominator fvt-id [fvt-id])
        )
    )
    )
    (defun C_SetMosaic:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string mosaic:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>SET-MOSAIC executor fvt-id mosaic)
                (ref-RPS::XE_SetMosaic fvt-id mosaic)
            )
            (ref-RPSC::URCi_SetMosaic fvt-id [fvt-id])
        )
    )
    )
    (defun C_SetSplitMode:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string split-mode:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>SET-SPLIT-MODE executor fvt-id split-mode)
                (ref-RPS::XE_SetSplitMode fvt-id split-mode)
            )
            (ref-RPSC::URCi_SetSplitMode fvt-id [fvt-id split-mode])
        )
    )
    )
    (defun C_AddScoreEntity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                )
                (P|UEV_IMC)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (fvt-class:integer (ref-RPS::UR_FVT|FvtClass fvt-id))
                    (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                    (swpair:string (URC_ResolveScoreEntitySwpair score-entity-type score-entity-id fvt-class))
                    (ghost-weight:decimal (ref-RPS::URC_ResolveScoreEntityGhostWeight score-entity-type score-entity-id fvt-class swpair))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (UEV_FarmMembershipOk fvt-id score-entity-type score-entity-id)
                (with-capability (FVT|C>ADD-SCORE-ENTITY executor fvt-id score-entity-type score-entity-id swpair ghost-weight)
                    (XI_AdmitMember fvt-id score-entity-type score-entity-id swpair ghost-weight)
                )
                (ref-RPSC::URCi_AddScoreEntity fvt-id [fvt-id score-entity-id])
            )
        )
        ))
    (defun XI_AdmitMember:string
        (fvt-id:string score-entity-type:integer score-entity-id:string
         swpair:string ghost-weight:decimal)
        (require-capability (SECURE))
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (let
                    (
                        (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id))
                        (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                        (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id))
                    )
                    (ref-SCR::XE_CreateFvtLink bronze-id fvt-id)
                    (ref-SCR::XE_CreateFvtLink silver-id fvt-id)
                    (ref-SCR::XE_CreateFvtLink golden-id fvt-id)
                )
                (ref-SCR::XE_CreateFvtLink score-entity-id fvt-id)
            )
            (ref-RPS::XE_AddScoreEntity fvt-id score-entity-type score-entity-id swpair ghost-weight)
        )
    )
    (defun CC_RecomputeMemberCounts:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>RECOMPUTE-MEMBER-COUNTS patron fvt-id)
                (ref-RPS::XE_RecomputeMemberCounts fvt-id)
            )
            (ref-RPSC::URCi_RecomputeMemberCounts fvt-id [fvt-id])
        )
    )
    (defun URC_FarmTemplateBuildable:bool (fvt-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (and (ref-RPS::URC_FvtIzLatched fvt-id)
                 (!= (ref-RPS::UR_FVT-TPL|ExemplarId fvt-id) BAR))
        )
    )
    (defun URC_FarmTemplateBoostShape:object (fvt-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (let
                (
                    (exemplar:string (ref-RPS::UR_FVT-TPL|ExemplarId fvt-id))
                    (set-type:integer
                        (at "score-entity-type" (ref-RPS::URC_FarmTemplateFields fvt-id)))
                )
                (let
                    (
                        (ids:[string]
                            (if (= set-type CT_SCORE_ENTITY_TRIPLET)
                                (ref-SCR::URC_ScoreEntityMemberIds exemplar)
                                [exemplar]))
                    )
                    (let
                        (
                            (links:[string]
                                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreBoostLink sid)) ids))
                        )
                        { "rung-boost-classes" :
                            (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreBoostClassLink sid)) ids)
                        , "rung-deb-boosts"    :
                            (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreDebBoost sid)) ids)
                        , "rung-precisions"    :
                            (map (lambda (sid:string) (ref-SCR::UR_SCR|ScorePrecision sid)) ids)
                        , "rung-mx-frozens"    :
                            (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreMxFrozen sid)) ids)
                        , "rung-mx-sleepings"  :
                            (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreMxSleeping sid)) ids)
                        , "hub-slot"           :
                            (if (!= set-type CT_SCORE_ENTITY_TRIPLET)
                                CT_FVT_NO_HUB
                                (let ((hits:[integer]
                                        (filter (lambda (i:integer) (= (at i links) BAR))
                                            (enumerate 0 (- (length ids) 1)))))
                                    (if (= (length hits) 0) CT_FVT_NO_HUB (at 0 hits))))
                        , "fvt-id"             : fvt-id }
                    )
                )
            )
        )
    )
    (defun C_IssueScoreFromLatchedTemplate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string base-name:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>ISSUE-FROM-LATCHED-TEMPLATE executor fvt-id base-name)
                (let*
                    (
                        (cap:object (URC_FarmTemplateBoostShape fvt-id))
                        (triplet:bool
                            (= (at "score-entity-type" (ref-RPS::URC_FarmTemplateFields fvt-id))
                               CT_SCORE_ENTITY_TRIPLET))
                        (den:string (UR_FVT|CommonDenominator fvt-id))
                        (names:[string]
                            (if triplet
                                [ (+ base-name "Bronze")
                                  (+ base-name "Silver")
                                  (+ base-name "Golden") ]
                                [ base-name ]))
                        (ids:[string]
                            (map (lambda (n:string) (ref-U|DALOS::UDC_Makeid n)) names))
                        (slots:[integer] (enumerate 0 (- (length names) 1)))
                        (issued:[object{IgnisCollectorV4.OutputCumulator}]
                            (map (lambda (i:integer)
                                (ref-SCR::XE_IssueLiquidityScore patron executor (at i names)
                                    (at i (at "rung-precisions" cap)) den
                                    (at i (at "rung-mx-frozens" cap))
                                    (at i (at "rung-mx-sleepings" cap)))) slots))
                        (classed:[object{IgnisCollectorV4.OutputCumulator}]
                            (map (lambda (i:integer)
                                (if (!= (at i (at "rung-boost-classes" cap)) BAR)
                                    (ref-SCR::XE_CreateBoostClassLink (at i ids)
                                        (at i (at "rung-boost-classes" cap)))
                                    (ref-IGNIS::UDC_EmptyOutputCumulatorV2))) slots))
                        (linked:[object{IgnisCollectorV4.OutputCumulator}]
                            (map (lambda (i:integer)
                                (if (and triplet (!= i (at "hub-slot" cap)))
                                    (ref-SCR::XE_CreateBoostLink (at i ids)
                                        (at (at "hub-slot" cap) ids))
                                    (ref-IGNIS::UDC_EmptyOutputCumulatorV2))) slots))
                        (debbed:[object{IgnisCollectorV4.OutputCumulator}]
                            (map (lambda (i:integer)
                                (if (at i (at "rung-deb-boosts" cap))
                                    (ref-SCR::XE_EnableDebBoost executor (at i ids))
                                    (ref-IGNIS::UDC_EmptyOutputCumulatorV2))) slots))
                        (bundled:[object{IgnisCollectorV4.OutputCumulator}]
                            (if triplet
                                [ (ref-SCR::XE_IssueTriplet executor
                                      (at 0 ids) (at 1 ids) (at 2 ids)) ]
                                []))
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        (+ issued (+ classed (+ linked (+ debbed bundled))))
                        (if triplet
                            [ (ref-SCR::UC_ComputeTripletId (at 0 ids) (at 1 ids) (at 2 ids)) ]
                            ids))
                )
            )
        )
    )
    (defun CC_LatchFarmTemplate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>LATCH-FARM-TEMPLATE executor fvt-id)
                (let
                    (
                        (exemplar:string
                            (at 0 (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id)))
                    )
                    (ref-RPS::XE_LatchFarmTemplate fvt-id
                        (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id exemplar) exemplar)
                )
            )
            (ref-RPSC::URCi_LatchFarmTemplate fvt-id [fvt-id])
        )
    )
    (defun C_ClearFarmTemplate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>CLEAR-FARM-TEMPLATE executor fvt-id)
                (ref-RPS::XE_ClearFarmTemplate fvt-id)
            )
            (ref-RPSC::URCi_ClearFarmTemplate fvt-id [fvt-id])
        )
    )
    (defun C_RegisterScoreEntity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
            (let
                (
                    (fvt-class:integer (ref-RPS::UR_FVT|FvtClass fvt-id))
                    (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (let
                    (
                        (swpair:string
                            (URC_ResolveScoreEntitySwpair score-entity-type score-entity-id fvt-class))
                    )
                    (let
                        (
                            (ghost-weight:decimal
                                (ref-RPS::URC_ResolveScoreEntityGhostWeight
                                    score-entity-type score-entity-id fvt-class swpair))
                        )
                        (UEV_FarmMembershipOk fvt-id score-entity-type score-entity-id)
                        (if (= executor owner-konto)
                            (with-capability (FVT|C>ADD-SCORE-ENTITY executor fvt-id
                                    score-entity-type score-entity-id swpair ghost-weight)
                                (XI_AdmitMember fvt-id score-entity-type score-entity-id
                                    swpair ghost-weight))
                            (with-capability (FVT|C>REGISTER-SCORE-ENTITY executor fvt-id
                                    score-entity-type score-entity-id swpair ghost-weight)
                                (ref-RPS::XE_RegisterPending fvt-id score-entity-id executor
                                    score-entity-type swpair ghost-weight))
                        )
                    )
                )
            )
            (ref-RPSC::URCi_RegisterScoreEntity fvt-id executor [fvt-id score-entity-id])
        )
    )
    (defun C_AdmitScoreEntity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
            (let
                (
                    (pending:object{AcquisitionSchemasV10.FVT|PendingMember}
                        (ref-RPS::UR_FVT-PND|Pending fvt-id score-entity-id))
                )
                (let
                    (
                        (score-entity-type:integer (at "score-entity-type" pending))
                        (swpair:string (at "swpair" pending))
                        (ghost-weight:decimal (at "ghost-weight" pending))
                    )
                    (UEV_FarmMembershipOk fvt-id score-entity-type score-entity-id)
                    (with-capability (FVT|C>ADMIT-SCORE-ENTITY executor fvt-id
                            score-entity-type score-entity-id swpair ghost-weight)
                        (XI_AdmitMember fvt-id score-entity-type score-entity-id
                            swpair ghost-weight)
                        (ref-RPS::XE_DropPending fvt-id score-entity-id)
                    )
                )
            )
            (ref-RPSC::URCi_AdmitScoreEntity fvt-id [fvt-id score-entity-id])
        )
    )
    (defun C_RejectScoreEntity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>REJECT-SCORE-ENTITY executor fvt-id score-entity-id)
                (ref-RPS::XE_DropPending fvt-id score-entity-id)
            )
            (ref-RPSC::URCi_RejectScoreEntity fvt-id [fvt-id score-entity-id])
        )
    )
    (defun C_WithdrawScoreEntity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>WITHDRAW-SCORE-ENTITY executor fvt-id score-entity-id)
                (ref-RPS::XE_DropPending fvt-id score-entity-id)
            )
            (ref-RPSC::URCi_WithdrawScoreEntity fvt-id [fvt-id score-entity-id])
        )
    )
    (defun C_ToggleScoreEntityLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string enabled:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (if enabled (UEV_FarmMembershipOk fvt-id score-entity-type score-entity-id) true)
            (with-capability (FVT|C>TOGGLE-SCORE-ENTITY-LINK executor fvt-id score-entity-type score-entity-id enabled)
                (ref-RPS::XE_ToggleScoreEntityLink fvt-id score-entity-id enabled)
            )
            (ref-RPSC::URCi_ToggleScoreEntityLink fvt-id [fvt-id score-entity-id])
        )
    )
    )
    (defun C_IssueMultipletFamily:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string
            executor:string
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
        )
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (family-id:string (ref-RPS::UCk_MultipletFamily token-0-id token-1-id token-2-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>ISSUE-MULTIPLET-FAMILY executor token-0-id token-1-id token-2-id ats-0-1-id ats-1-2-id)
                (ref-RPS::XE_IssueMultipletFamily token-0-id token-1-id token-2-id ats-0-1-id ats-1-2-id)
            )
            (URCi_IssueMultipletFamily patron [family-id])
        )
    )
    )
    (defun UEV_RewardLinkShape
        (fvt-id:string reward-dptf-ids:[string] dominance-split:bool multiplet-family-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (n:integer (length reward-dptf-ids))
            )
            (if (not dominance-split)
                (enforce (= n 1)
                    "A reward link takes exactly ONE token unless it is dominance-split")
                (let
                    (
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    )
                    (enforce
                        (fold (and) true
                            [ (= n 3)
                              (= 3 (length (distinct reward-dptf-ids)))
                              (= multiplet-family-id BAR)
                              (!= (ref-RPS::UR_FVT|FvtClass fvt-id) 2)
                            ])
                        "A dominance-split link needs THREE DISTINCT tokens [lane below above], no multiplet family, on a farm or vault")
                    (ref-DPTF::UEV_id (at 1 reward-dptf-ids))
                    (ref-DPTF::UEV_id (at 2 reward-dptf-ids))
                    (map
                        (lambda (t:string)
                            (enforce
                                (not (contains (take 2 t) CT_DOM_FORBIDDEN_PREFIXES))
                                (format
                                    "A dominance-split lane cannot use {} -- LP and Special (F|/R|/B|) tokens have supply that already means something"
                                    [t])))
                        reward-dptf-ids)
                    (map
                        (lambda (t:string)
                            (enforce
                                (not (or (ref-DPTF::URC_IzRT t) (ref-DPTF::URC_IzRBT t)))
                                (format
                                    "A dominance-split lane cannot use {} -- it is already a reward or reward-bearing token of an Autostake pair"
                                    [t])))
                        reward-dptf-ids)
                )
            )
        )
    )
    (defun C_AddRewardLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-ids:[string] segmentation:bool multiplet-family-id:string dominance-split:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
            (UEV_RewardLinkShape fvt-id reward-dptf-ids dominance-split multiplet-family-id)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (lane:string (at 0 reward-dptf-ids))
                (below:string (if dominance-split (at 1 reward-dptf-ids) BAR))
                (above:string (if dominance-split (at 2 reward-dptf-ids) BAR))
                (reward-kind:string
                    (if dominance-split
                        CT_REWARD_KIND_DOMINANCE_SPLIT
                        (if (= multiplet-family-id BAR)
                            CT_REWARD_KIND_PLAIN
                            CT_REWARD_KIND_MULTIPLET_BASE
                        )
                    )
                )
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>ADD-REWARD-LINK executor fvt-id reward-dptf-ids segmentation reward-kind multiplet-family-id dominance-split)
                (ref-RPS::XE_AddRewardLink fvt-id lane segmentation reward-kind multiplet-family-id below above)
            )
            (ref-RPSC::URCi_AddRewardLink fvt-id [fvt-id lane multiplet-family-id])
        )
    )
    )
    (defun C_ToggleRewardLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string enabled:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>TOGGLE-REWARD-LINK executor fvt-id reward-dptf-id enabled)
                (ref-RPS::XE_ToggleRewardLink fvt-id reward-dptf-id enabled)
            )
            (ref-RPSC::URCi_ToggleRewardLink fvt-id [fvt-id reward-dptf-id])
        )
    )
    )
    (defun C_SetMinInjectAmount:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>SET-MIN-INJECT-AMOUNT executor fvt-id reward-dptf-id min-inject-amount)
                (ref-RPS::XE_SetMinInjectAmount fvt-id reward-dptf-id min-inject-amount)
            )
            (ref-RPSC::URCi_ToggleRewardLink fvt-id [fvt-id reward-dptf-id])
        )
    )
    )
    (defun C_SetQualitySplit:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>SET-QUALITY-SPLIT executor fvt-id reward-dptf-id mode bronze-split silver-split gold-split)
                (ref-RPS::XE_QualitySplit fvt-id reward-dptf-id mode bronze-split silver-split gold-split)
            )
            (ref-RPSC::URCi_SetQualitySplit fvt-id [fvt-id reward-dptf-id mode])
        )
    )
    )
    (defun CC_LatchStreamEligible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|C>LATCH-STREAM-ELIGIBLE executor fvt-id)
            (XI_LatchStreamEligible fvt-id)
        )
        (URCi_LatchStreamEligible fvt-id [fvt-id])
    )
    (defun CC_InjectStream:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT-STREAM patron fvt-id reward-dptf-id amount duration)
            (ref-RPS::XE_FvtAddStream "AQP-FVT|CC_InjectStream" patron executor fvt-id reward-dptf-id amount duration)
        )
    )
    )
    (defun CC_Inject:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT patron fvt-id reward-dptf-id amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (let
                            (
                                (members:[string] (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
                                (reward-rows:[string] (ref-RPS::URH_FVT-RG|EnabledRewardRows fvt-id))
                                (iz-owner:bool (= executor (ref-RPS::UR_FVT|OwnerKonto fvt-id)))
                            )
                            (map (lambda (d:string) (ref-RPS::XE_ReleaseStream fvt-id d)) reward-rows)
                            (let
                                (
                                    (stale:[string] (ref-RPS::URH_FvtStalePresentUsers fvt-id))
                                )
                                (if iz-owner
                                    (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id u members reward-rows)) stale)
                                    (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDeb u fvt-id)) stale)
                                )
                                (emit-event (FVT|C>UNSTALED "CC_Inject" fvt-id reward-dptf-id (length stale) iz-owner))
                            )
                            (UC_EmptyOc)
                        )
                        (ref-RPS::XE_FvtInjectCore "AQP-FVT|CC_Inject" patron executor fvt-id reward-dptf-id amount)
                    ]
                    []
                )
            )
        )
    )
    )
    (defun CCp_FvtFixSlice:string
        (patron:string fvt-id:string reward-dptf-id:string users:[string])
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT-FIX patron fvt-id reward-dptf-id (length users))
            (let
                (
                    (members:[string] (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
                    (reward-rows:[string] (ref-RPS::URH_FVT-RG|EnabledRewardRows fvt-id))
                )
                (let
                    (
                        (batch:[string]
                            (filter
                                (lambda (u:string)
                                    (ref-RPS::URC_FvtUserHasStaleMemberIn fvt-id u members))
                                users))
                    )
                    (do
                        (map (lambda (d:string) (ref-RPS::XE_ReleaseStream fvt-id d)) reward-rows)
                        (map
                            (lambda (u:string)
                                (ref-RPS::XE_FixUserFvtDebPenalizedIn
                                    fvt-id reward-dptf-id u members reward-rows))
                            batch)
                        (emit-event (FVT|C>UNSTALED "CCp_FvtFixSlice" fvt-id reward-dptf-id (length batch) true))
                        (format "Fix slice: refreshed {} of {} listed staker(s) ({} were already fresh). Complete when URH_FvtStalePresentUsers returns []."
                            [(length batch) (length users) (- (length users) (length batch))])
                    )
                )
            )
        )
        )
    )
    (defun CCp_InjectFixChunk:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT-FIX patron fvt-id reward-dptf-id chunk)
            (let
                (
                    (stale:[string] (ref-RPS::URH_FvtStalePresentUsers fvt-id))
                )
                (let
                    (
                        (batch:[string] (take chunk stale))
                        (members:[string] (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
                        (reward-rows:[string] (ref-RPS::URH_FVT-RG|EnabledRewardRows fvt-id))
                    )
                    (map (lambda (d:string) (ref-RPS::XE_ReleaseStream fvt-id d)) reward-rows)
                    (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id u members reward-rows)) batch)
                    (let
                        (
                            (remaining:integer (- (length stale) (length batch)))
                        )
                        (emit-event (FVT|C>UNSTALED "CCp_InjectFixChunk" fvt-id reward-dptf-id (length batch) true))
                        (format "Inject-fix: fixed {} of {} stale staker(s) — {} remain{}." [(length batch) (length stale) remaining (if (= remaining 0) " (ready to CC_InjectFinalize)" ", keep paging")])
                    )
                )
            )
        )
    )
    )
    (defun CC_InjectFinalize:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT patron fvt-id reward-dptf-id amount)
            (let
                (
                    (stale-remaining:integer (length (ref-RPS::URH_FvtStalePresentUsers fvt-id)))
                )
                (enforce (= 0 stale-remaining)
                    "Stale stakers remain — page CCp_InjectFixChunk until none remain before finalizing (or use single-tx CC_Inject)")
                (ref-RPS::XE_FvtInjectCore "AQP-FVT|CC_InjectFinalize" patron executor fvt-id reward-dptf-id amount)
            )
        )
    )
    )
    (defun CCp_UnstaleAll:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>UNSTALE-ALL patron fvt-id reward-dptf-id chunk)
            (let
                (
                    (stale:[string] (ref-RPS::URH_FvtStalePresentUsers fvt-id))
                )
                (let
                    (
                        (batch:[string] (take chunk stale))
                        (members:[string] (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
                        (reward-rows:[string] (ref-RPS::URH_FVT-RG|EnabledRewardRows fvt-id))
                    )
                    (map (lambda (d:string) (ref-RPS::XE_ReleaseStream fvt-id d)) reward-rows)
                    (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id u members reward-rows)) batch)
                    (let
                        (
                            (remaining:integer (- (length stale) (length batch)))
                        )
                        (emit-event (FVT|C>UNSTALED "CCp_UnstaleAll" fvt-id reward-dptf-id (length batch) true))
                        (if (= (length stale) 0)
                            (format "Unstale-all: FVT {} lane {} — all present stakers up to date (injection-ready)." [fvt-id reward-dptf-id])
                            (format "Unstale-all: unstaled {} of {} stale staker(s) — {} remain{}." [(length batch) (length stale) remaining (if (= remaining 0) " (injection-ready)" ", keep paging")]))
                    )
                )
            )
        )
    )
    )
    (defun CC_SweepRevokeAnchor
        (patron:string executor:string anchor-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>SWEEP-REVOKE patron executor anchor-id)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                    (score-ids:[string] (ref-ANK::UR_BC|ScoreLinks boost-class-id))
                )
                (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) true)) score-ids)
                (ref-ANK::XE_SweepRevokeAnchor anchor-id)
                (map
                    (lambda (sid:string)
                        (ref-RPS::XE_FvtSweepRecomputeChunk
                            (ref-SCR::UR_SCR|ScoreFvtLink sid)
                            (if (ref-SCR::UR_SCR|ScoreTriplet sid) (ref-SCR::UR_SCR|ScoreTripletId sid) sid)
                            boost-class-id
                            (ref-RPS::URH_FvtPresentUsers (ref-SCR::UR_SCR|ScoreFvtLink sid))))
                    score-ids)
                (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) false)) score-ids)
                (emit-event (FVT|C>UNSTALED "CC_SweepRevokeAnchor" anchor-id boost-class-id (length score-ids) false))
            )
        )
    )
    )
    (defun CC_SweepBegin:integer
        (patron:string executor:string anchor-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>SWEEP-REVOKE patron executor anchor-id)
            (enforce (not (UR_FVT|SweepActive anchor-id)) "A sweep is already in progress for this anchor")
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                )
                (let
                    (
                        (score-ids:[string] (ref-ANK::UR_BC|ScoreLinks boost-class-id))
                    )
                    (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) true)) score-ids)
                    (ref-ANK::XE_SweepRevokeAnchor anchor-id)
                    (let
                        (
                            (total:integer (ref-RPS::URC_FvtSweepTotalPresent score-ids))
                        )
                        (WU_FvtSweepProgress anchor-id total 0 true)
                        total
                    )
                )
            )
        )
    )
    )
    (defun URCi_ClearPoolSweep:object{IgnisCollectorV4.OutputCumulator} (output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-FVT|CC_ClearPoolSweep" "backfill")
                AQP|SC_NAME (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_ReleaseSpecialCustodial:decimal
        (pool-id:string beneficiary-id:string dpof-id:string nonce:integer)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
            )
            (+ (ref-RPSC::URCi_OrtoFungibleStakeFlow
                   pool-id AQP|SC_NAME beneficiary-id dpof-id [nonce] false)
               (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                   (ref-VST::URCi_Unsleep AQP|SC_NAME dpof-id nonce)))
        ))
    (defun CCp_StakeSpecialCustodial:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal])
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability
            (FVT|C>ORTO-FUNGIBLE-STAKE-FLOW pool-id executor AQP|SC_NAME executee dpof-id nonces nonce-amounts true)
            (XI_OrtoStakePhases
                patron pool-id AQP|SC_NAME executor executee dpof-id nonces nonce-amounts
                true true executee
                (ref-RPS::URHC_BuildStakeSettleBundle pool-id executee))
        )
        )
    )
    (defun CCp_ReleaseSpecialCustodial:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string executee:string dpof-id:string nonce:integer)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (P|UEV_IMC)
        (let
            (
                (staked:decimal
                    (ref-AQP::UR_AQP|DPOFTrackerBalance pool-id dpof-id AQP|SC_NAME executee nonce))
            )
            (with-capability
                (FVT|C>RELEASE-SPECIAL-CUSTODIAL patron pool-id executee dpof-id nonce staked)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-VST:module{VestingV5} VST)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (XI_OrtoStakePhases
                                patron pool-id AQP|SC_NAME AQP|SC_NAME executee dpof-id
                                [nonce] [staked] false false executee
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id executee))
                            (ref-VST::XE_Unsleep patron AQP|SC_NAME dpof-id nonce executee)
                        ]
                        []
                    )
                )
            )
        )
        )
    )
    (defun URCi_ReassignOrtoStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dpof-id:string nonce:integer)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
            )
            (+ (ref-RPSC::URCi_OrtoFungibleStakeFlow
                   pool-id owner current-beneficiary dpof-id [nonce] false)
               (ref-RPSC::URCi_OrtoFungibleStakeFlow
                   pool-id owner new-beneficiary dpof-id [nonce] true))
        ))
    (defun CC_ReassignOrtoStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (P|UEV_IMC)
        (let
            (
                (staked:decimal
                    (ref-AQP::UR_AQP|DPOFTrackerBalance pool-id dpof-id owner current-beneficiary nonce))
            )
            (with-capability
                (FVT|C>REASSIGN-ORTO-BENEFICIARY
                    patron pool-id owner dpof-id nonce current-beneficiary new-beneficiary staked)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (XI_OrtoStakePhases
                                patron pool-id owner owner current-beneficiary dpof-id
                                [nonce] [staked] false false current-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id current-beneficiary))
                            (XI_OrtoStakePhases
                                patron pool-id owner owner new-beneficiary dpof-id
                                [nonce] [staked] true false new-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id new-beneficiary))
                        ]
                        []
                    )
                )
            )
        )
        )
    )
    (defun URCi_ReassignCollectableStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         collectable-id:string son:bool nonce:integer nonce-amount:integer)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
            )
            (+ (ref-RPSC::URCi_CollectableStakeFlow
                   pool-id owner current-beneficiary collectable-id son [nonce] [nonce-amount] false)
               (ref-RPSC::URCi_CollectableStakeFlow
                   pool-id owner new-beneficiary collectable-id son [nonce] [nonce-amount] true))
        ))
    (defun CC_ReassignCollectableStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (P|UEV_IMC)
        (let
            (
                (staked:integer
                    (round
                        (if son
                            (ref-AQP::UR_AQP|DPSFTrackerBalance pool-id collectable-id owner current-beneficiary nonce)
                            (ref-AQP::UR_AQP|DPNFTrackerBalance pool-id collectable-id owner current-beneficiary nonce))))
            )
            (with-capability
                (FVT|C>REASSIGN-COLLECTABLE-BENEFICIARY
                    patron pool-id owner collectable-id son nonce current-beneficiary new-beneficiary staked)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (XI_CollectableStakePhases
                                patron pool-id owner owner current-beneficiary collectable-id son
                                [nonce] [staked] false false current-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id current-beneficiary))
                            (XI_CollectableStakePhases
                                patron pool-id owner owner new-beneficiary collectable-id son
                                [nonce] [staked] true false new-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id new-beneficiary))
                        ]
                        []
                    )
                )
            )
        )
        )
    )
    (defun URCi_ReassignTrueFungibleStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
            )
            (+ (ref-RPSC::URCi_TrueFungibleStakeFlow
                   pool-id owner current-beneficiary dptf-id amount false)
               (ref-RPSC::URCi_TrueFungibleStakeFlow
                   pool-id owner new-beneficiary dptf-id amount true))
        ))
    (defun CC_ReassignTrueFungibleStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (P|UEV_IMC)
        (let
            (
                (staked:decimal
                    (ref-AQP::UR_AQP|DPTFTrackerBalance pool-id dptf-id owner current-beneficiary))
                (rollup:decimal
                    (ref-AQP::UR_AQP|BenDptfTotalBalance current-beneficiary dptf-id))
            )
            (with-capability
                (FVT|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY
                    patron pool-id owner dptf-id amount current-beneficiary new-beneficiary staked rollup)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (XI_TrueFungibleStakePhases
                                patron pool-id owner current-beneficiary dptf-id amount
                                false false current-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id current-beneficiary))
                            (XI_TrueFungibleStakePhases
                                patron pool-id owner new-beneficiary dptf-id amount
                                true false new-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id new-beneficiary))
                        ]
                        []
                    )
                )
            )
        )
        )
    )
    (defun CC_ClearPoolSweep:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string)
        (P|UEV_IMC)
        (UEV_FVT|PoolReleasable pool-id)
        (with-capability (FVT|C>CLEAR-POOL-SWEEP patron pool-id)
            (let
                (
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                )
                (ref-AQP::XE_SetSweepInProgress pool-id false)
            )
        )
        (URCi_ClearPoolSweep
            [(format "Pool {} released: no re-rate, drain or anchor-sweep work remains." [pool-id])])
    )
    (defun CCp_SweepRecomputeChunk:string
        (patron:string anchor-id:string chunk:integer)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>SWEEP-DRAIN patron anchor-id chunk)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (cursor:object{AcquisitionSchemasV10.FVT|SweepProgress} (UR_FVT|SweepProgress anchor-id))
                    (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                )
                (let
                    (
                        (total:integer (at "total" cursor))
                        (offset:integer (at "offset" cursor))
                        (score-ids:[string] (ref-ANK::UR_BC|ScoreLinks boost-class-id))
                    )
                    (let
                        (
                            (win-hi:integer (if (< (+ offset chunk) total) (+ offset chunk) total))
                        )
                        (let
                            (
                                (n:integer (ref-RPS::XE_FvtSweepRecomputeWindow score-ids boost-class-id offset win-hi))
                            )
                            (emit-event (FVT|C>UNSTALED "CCp_SweepRecomputeChunk" anchor-id boost-class-id n false))
                            (if (>= win-hi total)
                                (do
                                    (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) false)) score-ids)
                                    (WU_FvtSweepProgress anchor-id total total false)
                                    (format "Sweep chunk [{}→{}): recomputed {} holder(s) — set exhausted, anchor {} retired, {} pool(s) unfrozen." [offset win-hi n anchor-id (length score-ids)]))
                                (do
                                    (WU_FvtSweepProgress anchor-id total win-hi true)
                                    (format "Sweep chunk [{}→{}): recomputed {} holder(s) of {} — {} remain, continue paging." [offset win-hi n total (- total win-hi)]))
                            )
                        )
                    )
                )
            )
        )
    )
    )
    (defun CC_UnstaleMyScores:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-ids:[string])
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>UNSTALE-MY-SCORES executor)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (let
                            (
                                (stale-in:[string]
                                    (filter (lambda (f:string) (ref-RPS::URC_FvtUserHasStaleMember f patron)) fvt-ids))
                            )
                            (map (lambda (fvt-id:string) (ref-RPS::XE_FixUserFvtDeb patron fvt-id)) fvt-ids)
                            (emit-event (FVT|C>UNSTALED "CC_UnstaleMyScores" executor BAR (length stale-in) false))
                            (UC_EmptyOc))
                        (URCi_UnstaleMyScores patron [(format "{}" [(length fvt-ids)])])
                    ]
                    []
                )
            )
        )
    )
    )
    (defun URC_CollectPoolId:string (score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                (ref-SCR::UR_SCR|ScoreAqpoolLink score-entity-id)
            )
        )
    )
    (defun XI_CollectDrip:string
        (fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (require-capability (SECURE))
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (ref-RPS::XE_ReleaseStream fvt-id reward-dptf-id)
            (if (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                (ref-RPS::XE_2|SettleMemberTier2 fvt-id score-entity-type score-entity-id reward-dptf-id)
                true
            )
            ""
        )
    )
    (defun XI_1|CollectPayCore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string move:bool)
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (deferred:decimal
                    (ref-RPS::URC_CollectShortfall collector pool-id fvt-id score-entity-type
                        score-entity-id reward-dptf-id))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                        (if move
                            (ref-RPS::XE_TransferRewardDptfFromVault patron collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
                            (UC_EmptyOc))
                        (let
                            (
                                (payout:decimal
                                    (ref-RPS::URC_CollectClaimableRewards collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
                                )
                                (ar:decimal (ref-RPS::UR_FVT-RG|AvailableRewards fvt-id reward-dptf-id))
                                (new-ar:decimal (- ar payout))
                                (ma:decimal (ref-RPS::UR_FVT-MV|AvailableRewards fvt-id score-entity-id reward-dptf-id))
                                (new-ma:decimal
                                    (let
                                        (
                                            (m:decimal (- ma payout))
                                        )
                                        (if (< m 0.0) 0.0 m)
                                    )
                                )
                            )
                            (ref-RPS::XE_RpsGlobal|AvailableRewards fvt-id reward-dptf-id new-ar)
                            (ref-RPS::XE_MemberVault|AvailableRewards fvt-id score-entity-id reward-dptf-id new-ma)
                            (ref-RPS::XE_BookCollectUnclaimed collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id payout)
                        )
                        (do
                            (ref-RPS::XE_RpsUser|PendingRewards collector fvt-id score-entity-id reward-dptf-id
                                deferred)
                            (ref-RPS::XE_RpsUser|BelowSettle collector fvt-id score-entity-id reward-dptf-id
                                0.0 (ref-RPS::UR_FVT-RG|Epoch fvt-id reward-dptf-id))
                            (UC_EmptyOc)
                        )
                        (do
                            (ref-RPS::XE_RpsUser|LastRps collector fvt-id score-entity-id reward-dptf-id
                                (ref-RPS::URC_FvtTier1IndexRps fvt-id score-entity-id reward-dptf-id)
                            )
                            (UC_EmptyOc)
                        )
                        (ref-RPS::XE_FixUserMemberDeb collector fvt-id score-entity-type score-entity-id)
                    (ref-RPSC::URCi_Collect fvt-id [fvt-id score-entity-id reward-dptf-id])
                ]
                []
            )
        )
    )
    (defun XI_CollectPay:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (require-capability (SECURE))
        (XI_1|CollectPayCore patron collector pool-id fvt-id score-entity-type score-entity-id
            reward-dptf-id true)
    )
    (defun XI_CollectPayNoMove:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (require-capability (SECURE))
        (XI_1|CollectPayCore patron collector pool-id fvt-id score-entity-type score-entity-id
            reward-dptf-id false)
    )
    (defcap FVT|XE>EVICT-REWARD
        (evictor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (UEV_ExecutorIzFvtOwner evictor fvt-id)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        )
        (UEV_CollectContext evictor fvt-id score-entity-type score-entity-id reward-dptf-id)
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defun XE_EvictDrip:string
        (evictor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>EVICT-REWARD evictor fvt-id score-entity-type score-entity-id reward-dptf-id)
            (XI_CollectDrip fvt-id score-entity-type score-entity-id reward-dptf-id)
        )
    )
    (defun XE_EvictPay:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string beneficiary:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>EVICT-REWARD evictor fvt-id score-entity-type score-entity-id reward-dptf-id)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                    (oc:object{IgnisCollectorV4.OutputCumulator}
                        (XI_CollectPay patron beneficiary
                            (URC_CollectPoolId score-entity-type score-entity-id)
                            fvt-id score-entity-type score-entity-id reward-dptf-id)
                    )
                )
                (ref-RPS::XE_FvtForcedFixCount|Zero fvt-id reward-dptf-id beneficiary)
                oc
            )
        )
    )
    (defcap FVT|XE>EVICT-BULK-PAY (evictor:string fvt-id:string)
        (UEV_ExecutorIzFvtOwner evictor fvt-id)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        )
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defun XE_EvictBulkPay:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string executee-array:[[string]] id-lst:[string]
         transfer-amount-array:[[decimal]])
        (P|UEV_IMC)
        (with-capability (FVT|XE>EVICT-BULK-PAY evictor fvt-id)
            (let
                (
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                )
                (ref-TFT::C_MultiBulkTransfer patron AQP|SC_NAME executee-array id-lst
                    transfer-amount-array)
            )
        )
    )
    (defun URC_EvictLegMustNotBulk:bool
        (fvt-id:string score-entity-type:integer reward-dptf-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (kind:string (ref-RPS::UR_FVT-RG|RewardKind fvt-id reward-dptf-id))
            )
            (or
                (and (= kind CT_REWARD_KIND_MULTIPLET_BASE)
                     (= score-entity-type CT_SCORE_ENTITY_TRIPLET))
                (= kind CT_REWARD_KIND_DOMINANCE_SPLIT)
            )
        )
    )
    (defun XE_EvictPayNoMove:decimal
        (patron:string evictor:string beneficiary:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>EVICT-REWARD evictor fvt-id score-entity-type score-entity-id reward-dptf-id)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                    (pool-id:string (URC_CollectPoolId score-entity-type score-entity-id))
                )
                (let
                    (
                        (owed:decimal
                            (ref-RPS::URC_CollectClaimableRewards beneficiary pool-id fvt-id
                                score-entity-type score-entity-id reward-dptf-id))
                    )
                    (XI_CollectPayNoMove patron beneficiary pool-id fvt-id score-entity-type
                        score-entity-id reward-dptf-id)
                    (ref-RPS::XE_FvtForcedFixCount|Zero fvt-id reward-dptf-id beneficiary)
                    owed
                )
            )
        )
    )
    (defun XI_CollectForcedFixPenalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string fvt-id:string reward-dptf-id:string)
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (let
                (
                    (ffc:integer (ref-RPS::UR_FVT-FFC|Count fvt-id reward-dptf-id collector))
                )
                (if (<= ffc 0)
                    (UC_EmptyOc)
                    (let
                        (
                            (ref-DALOS:module{OuronetDalosV4} DALOS)
                            (penalty:decimal (* (dec ffc) CT_FORCED_FIX_RATE))
                        )
                        (ref-RPS::XE_FvtForcedFixCount|Zero fvt-id reward-dptf-id collector)
                        (ref-IGNIS::UDC_ConstructOutputCumulator
                            (/ penalty (ref-DALOS::URC_IgnisGasDiscount patron)) patron trigger []
                        )
                    )
                )
            )
        )
    )
    (defun CC_Collect:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-DALOS-X:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS-X::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (FVT|C>COLLECT patron fvt-id score-entity-type score-entity-id reward-dptf-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (pool-id:string (URC_CollectPoolId score-entity-type score-entity-id))
                )
                (XI_CollectDrip fvt-id score-entity-type score-entity-id reward-dptf-id)
                (enforce
                    (> (ref-RPS::URC_CollectClaimableRewards
                            executor pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
                        0.0)
                    "Nothing to collect: no rewards have accrued on this reward token for this \
                    \ score-entity"
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (XI_CollectPay patron executor pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
                        (XI_CollectForcedFixPenalty patron executor fvt-id reward-dptf-id)
                    ]
                    []
                )
            )
        )
    )
    )
    (defun CC_TrueFungibleStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal direction:bool)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>TRUE-FUNGIBLE-STAKE-FLOW pool-id executor executee dptf-id amount direction)
            (let
                (
                    (settle-beneficiary:string executee)
                    (settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}
                        (ref-RPS::URHC_BuildStakeSettleBundle pool-id settle-beneficiary)
                    )
                )
                (XI_TrueFungibleStakePhases
                    patron pool-id executor executee dptf-id amount
                    direction true settle-beneficiary settle-bundle)
            )
        )
    )
    )
    (defun XI_TrueFungibleStakePhases:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string
            pool-id:string
            owner-id:string
            beneficiary-id:string
            dptf-id:string
            amount:decimal
            direction:bool
            move-asset:bool
            settle-beneficiary:string
            settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}
        )
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (if move-asset
                            (ref-AQP::XE_TrueFungibleTransfer
                                patron pool-id owner-id beneficiary-id dptf-id amount direction)
                            (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 AQP|SC_NAME false []))
                        (ref-AQP::XE_TrueFungiblePoolTracker
                            pool-id owner-id beneficiary-id dptf-id amount direction)
                        (ref-AQP::XE_TrueFungibleBeneficiaryRollup
                            pool-id owner-id beneficiary-id dptf-id amount direction)
                        (ref-RPS::XE_RpsPreScore settle-beneficiary pool-id settle-bundle)
                        (XI_RefreshTrueFungibleStakeAnchors settle-beneficiary dptf-id)
                        (ref-SCR::XE_ApplyTrueFungibleStakeDelta
                            pool-id settle-beneficiary dptf-id amount direction
                            (ref-AQP::URC_PoolActiveScoreIds pool-id)
                            (ref-AQP::URC_DptfStakeIsNativeLeg dptf-id)
                        )
                        (ref-RPS::XE_SyncFvtTotalDebMirrors (at "pre-member-debs" settle-bundle))
                        (ref-RPS::XE_SyncTripletLaneWeights settle-beneficiary (at "settle-plans" settle-bundle))
                        (ref-RPS::XE_SyncFvtPresence settle-beneficiary (at "distinct-fvts" settle-bundle) direction)
                        (ref-RPS::XE_BookStakeUnclaimedCounts settle-beneficiary pool-id settle-bundle)
                        (ref-RPS::XE_CheckpointStakeRps settle-beneficiary pool-id settle-bundle)
                    ]
                    []
                )
        )
    )
    (defun CC_OrtoFungibleStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>ORTO-FUNGIBLE-STAKE-FLOW pool-id executor executor executee dpof-id nonces nonce-amounts direction)
            (let
                (
                    (settle-beneficiary:string executee)
                    (settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}
                        (ref-RPS::URHC_BuildStakeSettleBundle pool-id settle-beneficiary)
                    )
                )
                (XI_OrtoStakePhases
                    patron pool-id executor executor executee dpof-id nonces nonce-amounts
                    direction true settle-beneficiary settle-bundle)
            )
        )
    )
    )
    (defun XI_OrtoStakePhases:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string
            pool-id:string
            tracker-owner:string
            transfer-sender:string
            executee:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
            move-asset:bool
            settle-beneficiary:string
            settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}
        )
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (if move-asset
                            (ref-AQP::XE_OrtoFungibleTransfer
                                patron pool-id transfer-sender executee dpof-id nonces nonce-amounts direction)
                            (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 AQP|SC_NAME false []))
                        (ref-AQP::XE_OrtoFungiblePoolTracker
                            pool-id tracker-owner executee dpof-id nonces nonce-amounts direction)
                        (ref-RPS::XE_RpsPreScore settle-beneficiary pool-id settle-bundle)
                        (ref-SCR::XE_ApplyOrtoFungibleStakeDelta
                            pool-id settle-beneficiary dpof-id nonces nonce-amounts direction
                            (ref-AQP::URC_PoolActiveScoreIds pool-id)
                        )
                        (ref-RPS::XE_SyncFvtTotalDebMirrors (at "pre-member-debs" settle-bundle))
                        (ref-RPS::XE_SyncTripletLaneWeights settle-beneficiary (at "settle-plans" settle-bundle))
                        (ref-RPS::XE_SyncFvtPresence settle-beneficiary (at "distinct-fvts" settle-bundle) direction)
                        (ref-RPS::XE_BookStakeUnclaimedCounts settle-beneficiary pool-id settle-bundle)
                        (ref-RPS::XE_CheckpointStakeRps settle-beneficiary pool-id settle-bundle)
                    ]
                    []
                )
        )
    )
    (defun CC_CollectableStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (P|UEV_IMC)
        (with-capability
            (FVT|C>COLLECTABLE-STAKE-FLOW
                pool-id executor executee collectable-id son nonces nonce-amounts direction
            )
            (let
                (
                    (settle-beneficiary:string executee)
                    (settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}
                        (ref-RPS::URHC_BuildStakeSettleBundle pool-id settle-beneficiary)
                    )
                )
                (XI_CollectableStakePhases
                    patron pool-id executor executor executee collectable-id son nonces
                    nonce-amounts direction true settle-beneficiary settle-bundle)
            )
        )
    )
    )
    (defun XI_CollectableStakePhases:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string
            pool-id:string
            tracker-owner:string
            transfer-sender:string
            executee:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
            move-asset:bool
            settle-beneficiary:string
            settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}
        )
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (if move-asset
                        (ref-AQP::XE_CollectableTransfer
                            patron pool-id transfer-sender executee collectable-id son nonces nonce-amounts direction)
                        (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 AQP|SC_NAME false []))
                    (ref-AQP::XE_CollectablePoolTracker
                        pool-id tracker-owner executee collectable-id son nonces nonce-amounts direction)
                    (ref-AQP::XE_CollectableBeneficiaryRollup
                        pool-id tracker-owner executee collectable-id son nonces nonce-amounts direction)
                    (ref-RPS::XE_RpsPreScore settle-beneficiary pool-id settle-bundle)
                    (XI_RefreshCollectableStakeAnchors
                        settle-beneficiary collectable-id son nonces nonce-amounts direction)
                    (ref-SCR::XE_ApplyCollectableStakeDelta
                        pool-id settle-beneficiary collectable-id son nonces nonce-amounts direction
                        (ref-AQP::URC_PoolActiveScoreIds pool-id)
                    )
                    (ref-RPS::XE_SyncFvtTotalDebMirrors (at "pre-member-debs" settle-bundle))
                    (ref-RPS::XE_SyncTripletLaneWeights settle-beneficiary (at "settle-plans" settle-bundle))
                    (ref-RPS::XE_SyncFvtPresence settle-beneficiary (at "distinct-fvts" settle-bundle) direction)
                    (ref-RPS::XE_BookStakeUnclaimedCounts settle-beneficiary pool-id settle-bundle)
                    (ref-RPS::XE_CheckpointStakeRps settle-beneficiary pool-id settle-bundle)
                ]
                []
            )
        )
    )
    (defun URC_CollectClaimableRewards:decimal (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::URC_CollectClaimableRewards patron pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
        ))
    (defun URC_PoolEmployedScoresFvtStakeReady:bool (pool-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::URC_PoolEmployedScoresFvtStakeReady pool-id)
        ))
    (defun URH_FVT|ActiveSweepCoversPool:bool (pool-id:string)
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
            )
            (> (length
                   (filter
                       (lambda (anchor-id:string)
                           (and
                               (UR_FVT|SweepActive anchor-id)
                               (contains pool-id
                                   (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreAqpoolLink sid))
                                        (ref-ANK::UR_BC|ScoreLinks
                                            (ref-ANK::UR_ANK|BoostClassId anchor-id))))))
                       (keys FVT|T|SweepProgress)))
               0)
        )
    )
    (defun UEV_FVT|PoolReleasable (pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (let
                (
                    (rerate-clear:bool (ref-AQP::URHC_AQP|PoolSweepClear pool-id))
                    (anchor-busy:bool (URH_FVT|ActiveSweepCoversPool pool-id))
                )
                (enforce
                    (and rerate-clear (not anchor-busy))
                    "Pool is not releasable: re-rate/drain work or an open anchor sweep remains"
                )
            )
        )
    )
    (defun URH_FvtEnabledScoreEntityIdsForFvt:[string] (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id)
        ))
    (defun URH_FvtPresentUsers:[string] (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::URH_FvtPresentUsers fvt-id)
        ))
    (defun URH_FvtStalePresentUsers:[string] (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::URH_FvtStalePresentUsers fvt-id)
        ))
    (defun UR_FVT-FFC|Count:integer (fvt-id:string dptf-id:string user-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::UR_FVT-FFC|Count fvt-id dptf-id user-id)
        ))
    (defun UR_FVT-MV|AvailableRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::UR_FVT-MV|AvailableRewards fvt-id score-entity-id dptf-id)
        ))
    (defun UR_FVT-RG|AvailableRewards:decimal (fvt-id:string dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::UR_FVT-RG|AvailableRewards fvt-id dptf-id)
        ))
    (defun UR_FVT-RG|RewardEnabled:bool (fvt-id:string dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::UR_FVT-RG|RewardEnabled fvt-id dptf-id)
        ))
    (defun UR_FVT-RG|MinInjectAmount:decimal (fvt-id:string dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::UR_FVT-RG|MinInjectAmount fvt-id dptf-id)
        ))
    (defun UR_FVT-RG|RewardKind:string (fvt-id:string dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::UR_FVT-RG|RewardKind fvt-id dptf-id)
        ))
    (defun UR_FVT-SEL|ScoreEntityType:integer (fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)
        ))
    (defun UR_FVT|FvtClass:integer (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::UR_FVT|FvtClass fvt-id)
        ))
    (defun UR_FVT|MembershipMode:string (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::UR_FVT|MembershipMode fvt-id)
        ))
    (defun UR_FVT|Mosaic:bool (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::UR_FVT|Mosaic fvt-id)
        ))
    (defun UR_FVT|OwnerKonto:string (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (ref-RPS::UR_FVT|OwnerKonto fvt-id)
        ))
)


;; --- tables for 05_FVT.pact (5 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table FVT|T)
;; (create-table FVT|T|VacateFreeze)
;; (create-table FVT|T|SweepProgress)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact ==============
;; DsaV10: already deployed and unchanged -- see LIVE_INTERFACES

(module AQP-DSA GOV
    (implements OuronetPolicyV2)
    (implements DsaV10)
    (defconst GOV|MD_DSA                                (keyset-ref-guard (GOV|Demiurgoi)))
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
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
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
        (with-capability (GOV|DSA_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|DSA_ADMIN)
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
        (with-capability (GOV|DSA_ADMIN)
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
            (ref-P|FVT::P|A_AddIMP mg)
            (ref-P|RPS::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst DSA_FEE_MIN:integer 1)
    (defconst DSA_FEE_MAX:integer 500)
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
    (defconst GAS|SET-AGENCY-ADMIN:decimal                  (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "set-agency-admin")))
    (defconst DSA_UPTIME_MIN:integer 0)
    (defconst DSA_FEE_FLOOR_BASE:integer 50)
    (defconst DSA_TOPUP_MIN:integer 1)
    (defconst DSA_TOPUP_MAX:integer 99)
    (defconst DSA_SLOTS_UNSET:integer 0)
    (defconst CT_DSA_NO_CAP:decimal -1.0)
    (defschema DSA|AgencyAdmin
        admin-name:string                                       
        slot-limit:integer                                      
        topup-pct:integer                                       
        fvt-id:string
        score-entity-id:string
    )
    (deftable DSA|T|Template:{AcquisitionSchemasV10.DSA|Template})                    
    (deftable DSA|T|Agency:{AcquisitionSchemasV10.DSA|Agency})                        
    (deftable DSA|T|OracleAuth:{AcquisitionSchemasV10.DSA|OracleAuth})                
    (deftable DSA|T|OperatorAgency:{AcquisitionSchemasV10.DSA|OperatorAgency})        
    (deftable DSA|T|AgencyAdmin:{DSA|AgencyAdmin})              
    (defcap SECURE ()
        true
    )
    (defcap DSA|C>DEFINE-VAULT
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0) "DSA vault must be a class-0 FVT")
                (enforce (= executor fvt-owner) "Only the FVT owner may define the delegation vault")
                (enforce (> unit-score 0) "unit-score must be positive")
                (enforce (not (URC_DsaTemplateExists fvt-id)) "This FVT is already a DSA vault")
                (enforce (= (ref-RPS::UR_FVT|MemberLinkCount fvt-id) 0)
                    "A vault with members cannot become a delegation vault — it is defined as one or not at all")
                (enforce (ref-SCR::URC_ScoreEntityModelExists model-id)
                    "The score-entity model every agency instantiates must exist")
                (enforce
                    (or (= multiplet-family-id BAR)
                        (and (ref-RPS::URC_MultipletFamilyExists multiplet-family-id)
                             (ref-RPS::UR_FVT-MF|Active multiplet-family-id)))
                    "The ladder family every agency's rewards route through must exist and be active, or BAR to pay flat"
                )
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
            )
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>OPEN-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @event
        (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
        (UEV_AgencyFeeAllowed executor fee-per-mille)
        (UEV_AgencyMatchesTemplate fvt-id score-entity-id)
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>RECOMPUTE-CAPTURE (patron:string fvt-id:string score-entity-id:string)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (ref-RPS::UR_FVT-SEL|Delegation fvt-id score-entity-id) "Score entity is not a delegation member")
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>SET-ORACLE-AUTH (patron:string executor:string fvt-id:string)
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
                (enforce (= executor fvt-owner) "Only the FVT owner may set an administrative name")
                (enforce (!= (UR_DSA-AGN|Operator fvt-id score-entity-id) BAR)
                    "No such agency on this vault")
                (ref-DALOS::CAP_EnforceAccountOwnership executor)
            )
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>SET-AGENCY-SLOTS
        (patron:string executor:string fvt-id:string score-entity-id:string
         slot-limit:integer topup-pct:integer)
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
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap DSA|C>SET-AGENCY-FEE (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
                (operator:string (UR_DSA-AGN|Operator fvt-id score-entity-id))
                (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (URC_DsaTemplateActive fvt-id) "DSA vault not defined or inactive")
            (enforce (!= operator BAR) "No such agency on this vault")
            (let*
                (
                    (row:integer (UR_DSA-AGN|FeePerMille fvt-id score-entity-id))
                    (mirror:integer (ref-RPS::UR_FVT-AF|FeePerMille fvt-id score-entity-id))
                    (floor-pm:integer
                        (UC_AgencyFeeFloor
                            (UC_EliteIndex (ref-DALOS::UR_Elite-Tier-Major operator)
                                           (ref-DALOS::UR_Elite-Tier-Minor operator))))
                    (target:integer
                        (if (< row floor-pm)
                            floor-pm
                            (if (> row DSA_FEE_MAX) DSA_FEE_MAX row)))
                    (stale:bool (or (!= row target) (!= mirror target)))
                )
                (enforce
                    (or (= executor operator)
                        (and stale
                             (and (= executor fvt-owner) (= fee-per-mille target))))
                    (format
                        "Only the agency's own operator may SET its fee. Only the vault OWNER may REPAIR a stale one, and only to {} per mille (row {}, mirror {}, floor {})"
                        [target row mirror floor-pm]))
            )
            (UEV_AgencyFeeAllowed operator fee-per-mille)
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (compose-capability (P|SECURE-CALLER))
        ))
    (defcap DSA|C>CLOSE-AGENCY (patron:string executor:string fvt-id:string score-entity-id:string)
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
        @event
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (enforce-guard (UR_DSA-ORA|Guard fvt-id))
            (enforce (ref-RPS::UR_FVT-SEL|Delegation fvt-id score-entity-id) "Score entity is not a delegation member")
            (enforce (fold (and) true
                [ (>= nodes 0)
                  (>= uptime DSA_UPTIME_MIN)
                  (<= uptime DSA_UPTIME_FULL) ]) "Oracle values out of range (nodes >= 0, uptime 0..1000)")
            (compose-capability (P|SECURE-CALLER))
        ))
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
    (defun UDC_DSA|Template:object{AcquisitionSchemasV10.DSA|Template}
        (model-id:string unit-score:integer active:bool fvt-id:string)
        {"model-id"            : model-id
        ,"unit-score"          : unit-score
        ,"active"              : active
        ,"fvt-id"              : fvt-id}
    )
    (defun UDC_DSA|Agency:object{AcquisitionSchemasV10.DSA|Agency}
        (operator-konto:string fee-per-mille:integer nodes:integer uptime:integer fvt-id:string score-entity-id:string)
        {"operator-konto" : operator-konto
        ,"fee-per-mille"  : fee-per-mille
        ,"nodes"          : nodes
        ,"uptime"         : uptime
        ,"closed"         : false
        ,"display-name"   : BAR
        ,"fvt-id"         : fvt-id
        ,"score-entity-id": score-entity-id}
    )
    (defun UDC_DSA|OperatorAgency:object{AcquisitionSchemasV10.DSA|OperatorAgency}
        (score-entity-id:string pool-id:string fvt-id:string operator-konto:string)
        {"score-entity-id" : score-entity-id
        ,"pool-id"         : pool-id
        ,"fvt-id"          : fvt-id
        ,"operator-konto"  : operator-konto}
    )
    (defun UDC_DSA|OracleAuth:object{AcquisitionSchemasV10.DSA|OracleAuth}
        (oracle-guard:guard fvt-id:string)
        {"oracle-guard" : oracle-guard
        ,"fvt-id"       : fvt-id}
    )
    (defun UCk_Agency:string (fvt-id:string score-entity-id:string)
        (concat [fvt-id BAR score-entity-id])
    )
    (defun UCk_OperatorAgency:string (fvt-id:string operator-konto:string)
        (concat [fvt-id BAR operator-konto])
    )
    (defun UC_EliteIndex:integer (major:integer minor:integer)
        (let
            (
                (ma:integer (if (< major 0) 0 (if (> major 7) 7 major)))
                (mi:integer (if (< minor 1) 1 (if (> minor 7) 7 minor)))
            )
            (if (= ma 0) 0 (+ (* (- ma 1) 7) mi))
        )
    )
    (defun UC_AgencyFeeFloor:integer (elite-index:integer)
        (let
            (
                (f:integer (- DSA_FEE_FLOOR_BASE elite-index))
            )
            (if (< f DSA_FEE_MIN) DSA_FEE_MIN f)
        )
    )
    (defun UC_CaptureWeight:decimal (capture-units:decimal uptime:integer)
        (* capture-units (/ (dec uptime) (dec DSA_UPTIME_FULL)))
    )
    (defun UR_DSA-TMP|Template:object{AcquisitionSchemasV10.DSA|Template} (fvt-id:string)
        (read DSA|T|Template fvt-id)
    )
    (defun UR_DSA-TMP|ModelId:string (fvt-id:string)
        (at "model-id" (read DSA|T|Template fvt-id ["model-id"]))
    )
    (defun UR_DSA-TMP|UnitScore:integer (fvt-id:string)
        (at "unit-score" (read DSA|T|Template fvt-id ["unit-score"]))
    )
    (defun UR_DSA-TMP|Active:bool (fvt-id:string)
        (at "active" (read DSA|T|Template fvt-id ["active"]))
    )
    (defun UR_DSA-AGN|Agency:object{AcquisitionSchemasV10.DSA|Agency} (fvt-id:string score-entity-id:string)
        (with-default-read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)
            {"operator-konto": "", "fee-per-mille": DSA_FEE_MIN, "nodes": 0, "uptime": DSA_UPTIME_FULL
            ,"fvt-id": fvt-id, "score-entity-id": score-entity-id}
            {"operator-konto":= op, "fee-per-mille":= fee, "nodes":= n, "uptime":= u, "fvt-id":= fid, "score-entity-id":= seid}
            (UDC_DSA|Agency op fee n u fid seid)
        )
    )
    (defun UR_DSA-AGN|Operator:string (fvt-id:string score-entity-id:string)
        (at "operator-konto" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun URC_DsaOperatorHasAgency:bool (fvt-id:string operator-konto:string)
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"score-entity-id" : BAR} {"score-entity-id" := sid} (!= sid BAR))
    )
    (defun UR_DSA-OPA|ScoreEntityId:string (fvt-id:string operator-konto:string)
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"score-entity-id" : BAR} {"score-entity-id" := v} v)
    )
    (defun UR_DSA-OPA|PoolId:string (fvt-id:string operator-konto:string)
        (with-default-read DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto)
            {"pool-id" : BAR} {"pool-id" := v} v)
    )
    (defun UR_DSA-AGN|Closed:bool (fvt-id:string score-entity-id:string)
        (let ((row:object (try {} (read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)))))
            (if (contains "closed" row) (at "closed" row) false))
    )
    (defun UR_DSA-AGN|DisplayName:string (fvt-id:string score-entity-id:string)
        (let ((row:object (try {} (read DSA|T|Agency (UCk_Agency fvt-id score-entity-id)))))
            (if (contains "display-name" row) (at "display-name" row) BAR))
    )
    (defun UR_DSA-AGN|FeePerMille:integer (fvt-id:string score-entity-id:string)
        (at "fee-per-mille" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-AGN|Nodes:integer (fvt-id:string score-entity-id:string)
        (at "nodes" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-AGN|Uptime:integer (fvt-id:string score-entity-id:string)
        (at "uptime" (UR_DSA-AGN|Agency fvt-id score-entity-id))
    )
    (defun UR_DSA-ORA|Guard:guard (fvt-id:string)
        (at "oracle-guard" (read DSA|T|OracleAuth fvt-id ["oracle-guard"]))
    )
    (defun URC_DsaTemplateExists:bool (fvt-id:string)
        (with-default-read DSA|T|Template fvt-id {"fvt-id" : BAR} {"fvt-id" := f} (!= f BAR))
    )
    (defun URC_DsaTemplateActive:bool (fvt-id:string)
        (with-default-read DSA|T|Template fvt-id {"fvt-id" : BAR, "active" : false} {"fvt-id" := f, "active" := a} (and (!= f BAR) a))
    )
    (defun URC_AgencyQuintessence:decimal (score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
            )
            (fold (+) 0.0
                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreTotalBaseScore sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun UR_DSA-ADM|Row:object{DSA|AgencyAdmin}
        (fvt-id:string score-entity-id:string)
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
                    (let*
                        (
                            (rungs:[string]
                                (filter (lambda (x:string) (!= x "T"))
                                        (ref-U|LST::UC_SplitString "|" score-entity-id)))
                            (stems:[string]
                                (map (lambda (r:string)
                                        (at 0 (ref-U|LST::UC_SplitString "-" r)))
                                     rungs))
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
                        (if (= 0 (length stem)) score-entity-id stem)
                    )
                )
            )
        )
    )
    (defun URC_OperatorBaseScore:decimal (fvt-id:string score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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
    (defun URH_DSA|AllVaultIds:[string] ()
        (keys DSA|T|Template)
    )
    (defun URH_DSA|AgenciesOfVault:[object] (fvt-id:string)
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
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|CC_OpenAgency" "issue-dsa-agency")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueAgency:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_WithdrawRoyalty" "royalty-dispose")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_BurnRoyalty" "royalty-dispose")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-DSA|C_FuelRoyalty" "royalty-fuel")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_WithdrawRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_WithdrawRoyalty patron [fvt-id]))
                   (ref-RPSC::URCi_WithdrawRoyaltyCustody fvt-id reward-dptf-id (ref-RPS::UR_FVT|OwnerKonto fvt-id)))
            )
        ))
    (defun URCi_BurnRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_BurnRoyalty patron [fvt-id]))
               (ref-RPSC::URCi_BurnRoyaltyCustody fvt-id reward-dptf-id))
        ))
    (defun URCi_FuelRoyaltyFull:decimal (patron:string fvt-id:string reward-dptf-id:string swpair:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (+ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_FuelRoyalty patron [fvt-id]))
               (ref-RPSC::URCi_FuelRoyaltyCustody fvt-id reward-dptf-id swpair))
        ))
    (defun URCi_SetAgencyAdmin:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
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
    (defun URC_DsaOpenGate:decimal (fvt-id:string)
        (/ (dec (UR_DSA-TMP|UnitScore fvt-id)) 2.0)
    )
    (defun UEV_DelegationPoolStamped:bool (pool-id:string fvt-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
            )
            (fold (+) 0.0
                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreTotalDebScore sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun URC_OperatorDebScore:decimal (fvt-id:string score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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
        (let
            (
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (model-id:string (UR_DSA-TMP|ModelId fvt-id))
            )
            (let*
                (
                    (want-type:integer (ref-SCR::UR_SCR|ModelEntityType model-id))
                    (entity-exists:bool (ref-SCR::URC_ScoreEntityExists score-entity-id))
                    (got-type:integer (ref-SCR::URC_ScoreEntityType score-entity-id))
                    (pool-id:string
                        (if entity-exists
                            (ref-SCR::UR_SCR|ScoreAqpoolLink
                                (ref-SCR::URC_ScoreEntityAnchorId score-entity-id))
                            BAR))
                    (want-asset:string
                        (if (= want-type 3)
                            (at "collectable-id" (ref-SCR::UR_SCR|ScoreEntityModel
                                (at "bronze-model-id" (ref-SCR::UR_SCR|ScoreEntityModel model-id))))
                            (at "collectable-id" (ref-SCR::UR_SCR|ScoreEntityModel model-id))))
                )
                (if (not entity-exists)
                    true
                    (let ((ignore:bool true))
                (enforce (= got-type want-type)
                    "Agency shape must match the vault template: this vault issues one kind of score entity")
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
        (enforce (>= (URC_AgencyQuintessence score-entity-id) (URC_DsaOpenGate fvt-id))
            "Open gate: operator must stake quintessence >= unit-score/2 to open")
    )
    (defun WI_Template:string (fvt-id:string row:object{AcquisitionSchemasV10.DSA|Template})
        (require-capability (SECURE))
        (insert DSA|T|Template fvt-id row)
    )
    (defun WI_Agency:string (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV10.DSA|Agency})
        (require-capability (SECURE))
        (insert DSA|T|Agency (UCk_Agency fvt-id score-entity-id) row)
    )
    (defun WI_OperatorAgency:string
        (fvt-id:string operator-konto:string row:object{AcquisitionSchemasV10.DSA|OperatorAgency})
        (require-capability (SECURE))
        (insert DSA|T|OperatorAgency (UCk_OperatorAgency fvt-id operator-konto) row)
    )
    (defun WU_Agency-Closed:string (fvt-id:string score-entity-id:string closed:bool)
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"closed": closed})
    )
    (defun WU_Agency-DisplayName:string (fvt-id:string score-entity-id:string display-name:string)
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"display-name": display-name})
    )
    (defun WU_Agency-Oracle:string (fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"nodes" : nodes, "uptime" : uptime})
    )
    (defun WU_Agency-Fee:string (fvt-id:string score-entity-id:string fee-per-mille:integer)
        (require-capability (SECURE))
        (update DSA|T|Agency (UCk_Agency fvt-id score-entity-id) {"fee-per-mille" : fee-per-mille})
    )
    (defun WI_AgencyAdmin:string
        (fvt-id:string score-entity-id:string admin-name:string slot-limit:integer topup-pct:integer)
        (require-capability (SECURE))
        (write DSA|T|AgencyAdmin (UCk_Agency fvt-id score-entity-id)
            { "admin-name"      : admin-name
            , "slot-limit"      : slot-limit
            , "topup-pct"       : topup-pct
            , "fvt-id"          : fvt-id
            , "score-entity-id" : score-entity-id })
    )
    (defun WI_OracleAuth:string (fvt-id:string row:object{AcquisitionSchemasV10.DSA|OracleAuth})
        (require-capability (SECURE))
        (write DSA|T|OracleAuth fvt-id row)
    )
    (defun XI_ApplyCapture:string (fvt-id:string score-entity-id:string oracle-ts:time)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (require-capability (SECURE))
            (let
                (
                    (units:decimal (URC_CaptureUnits fvt-id score-entity-id))
                )
                (ref-RPS::XE_SetMemberCapture fvt-id score-entity-id
                    units (UC_CaptureWeight units
                              (if (ref-RPS::UR_ExternalOracle)
                                  (UR_DSA-AGN|Uptime fvt-id score-entity-id)
                                  DSA_UPTIME_FULL))
                    oracle-ts)
            )
        ))
    (defun C_DefineDelegationVault:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>DEFINE-VAULT patron executor fvt-id model-id unit-score multiplet-family-id)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    )
                    (WI_Template fvt-id (UDC_DSA|Template model-id unit-score true fvt-id))
                    (ref-RPS::XE_SetDsaVaultPins fvt-id multiplet-family-id unit-score)
                    (URCi_DefineDelegationVault patron [fvt-id])
                )
            )
        ))
    (defun C_SetOracleAuth:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string oracle-guard:guard)
        (P|UEV_IMC)
        (with-capability (DSA|C>SET-ORACLE-AUTH patron executor fvt-id)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT)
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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
    (defun C_CloseAgency:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>CLOSE-AGENCY patron executor fvt-id score-entity-id)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>REOPEN-AGENCY patron executor fvt-id score-entity-id fee-per-mille)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (DSA|C>OPEN-AGENCY patron executor fvt-id score-entity-id fee-per-mille)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    )
                    (ref-RPS::XE_AdmitDelegationMember fvt-id score-entity-id executor)
                    (enforce (not (URC_DsaOperatorHasAgency fvt-id executor))
                        "This account already has an agency on this vault. Reopen it instead of opening a second.")
                    (ref-RPS::XE_SetMemberDelegation fvt-id score-entity-id true)
                    (WI_Agency fvt-id score-entity-id (UDC_DSA|Agency executor fee-per-mille 0 DSA_UPTIME_FULL fvt-id score-entity-id))
                    (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
                        (WI_OperatorAgency fvt-id executor
                            (UDC_DSA|OperatorAgency score-entity-id
                                (ref-SCR::UR_SCR|ScoreAqpoolLink
                                    (ref-SCR::URC_ScoreEntityAnchorId score-entity-id))
                                fvt-id executor)))
                    (ref-RPS::XE_SetAgencyFee fvt-id score-entity-id executor fee-per-mille)
                    (URCi_OpenAgency patron [score-entity-id])
                )
            )
        ))
    (defun C_RecomputeCapture:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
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


;; --- tables for 08_DSA.pact (7 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table DSA|T|Template)
;; (create-table DSA|T|Agency)
;; (create-table DSA|T|OracleAuth)
;; (create-table DSA|T|OperatorAgency)
;; (create-table DSA|T|AgencyAdmin)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact ============
;; AcquisitionRewardEvictionV5: already deployed and unchanged -- see LIVE_INTERFACES

(module AQP-EVCT GOV
    (implements OuronetPolicyV2)
    (implements AcquisitionRewardEvictionV5)
    (defconst GOV|MD_EVCT (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV () (compose-capability (GOV|EVCT_ADMIN)))
    (defcap GOV|EVCT_ADMIN () (enforce-guard GOV|MD_EVCT))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})                          
    (deftable P|MT:{OuronetPolicyV2.P|MS})                        
    (defcap P|EVCT|CALLER ()
        true
    )
    (defcap P|EVCT|RECIPE ()
        (compose-capability (P|EVCT|CALLER))
        (compose-capability (SECURE))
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
        (with-capability (GOV|EVCT_ADMIN)
            (write P|T policy-name {"policy" : policy-guard})
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|EVCT_ADMIN)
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
        (with-capability (GOV|EVCT_ADMIN)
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
        (with-capability (GOV|EVCT_ADMIN)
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
                (dg:guard (create-capability-guard (SECURE)))
            )
            (ref-P|FVT::P|A_AddIMP dg)
        )
    )
    (defcap SECURE ()
        true
    )
    (defcap EVCT|C>EVICT-MULTI
        (evictor:string fvt-id:string beneficiaries:[string] score-entity-types:[integer]
         score-entity-id-lst:[string] reward-dptf-ids:[string])
        @event
        (CAP_EvctFvtOwner fvt-id)
        (UEV_EvictSliceShape beneficiaries score-entity-types score-entity-id-lst reward-dptf-ids)
        (compose-capability (P|EVCT|RECIPE))
    )
    (defcap EVCT|C>EVICT-SINGLE (evictor:string fvt-id:string)
        @event
        (CAP_EvctFvtOwner fvt-id)
        (compose-capability (P|EVCT|RECIPE))
    )
    (defcap EVCT|C>FULL-EVICT (evictor:string fvt-id:string)
        @event
        (CAP_EvctFvtOwner fvt-id)
        (compose-capability (P|EVCT|RECIPE))
    )
    (defun UC_CeilDiv:integer (numerator:integer denominator:integer)
        (if (<= denominator 0)
            0
            (if (= 0 (mod numerator denominator))
                (/ numerator denominator)
                (+ 1 (/ numerator denominator))
            )
        )
    )
    (defun UC_EvictBulkArrays:object (paid:[object])
        (let
            (
                (lanes:[string]
                    (fold
                        (lambda (acc:[string] row:object)
                            (let ((l:string (at "lane" row)))
                                (if (contains l acc) acc (+ acc [l]))))
                        []
                        paid))
            )
            {"id-lst"                : lanes
            ,"executee-array"        : (map (lambda (l:string) (UC_EvictLaneReceivers l paid)) lanes)
            ,"transfer-amount-array" : (map (lambda (l:string) (UC_EvictLaneAmounts l paid)) lanes)}
        )
    )
    (defun UC_EvictLaneReceivers:[string] (lane:string paid:[object])
        (fold
            (lambda (acc:[string] row:object)
                (let ((b:string (at "beneficiary" row)))
                    (if (or (!= (at "lane" row) lane) (contains b acc)) acc (+ acc [b]))))
            []
            paid)
    )
    (defun UC_EvictLaneAmounts:[decimal] (lane:string paid:[object])
        (map
            (lambda (b:string)
                (fold (+) 0.0
                    (map (lambda (row:object) (at "amount" row))
                        (filter
                            (lambda (row:object)
                                (and (= (at "lane" row) lane) (= (at "beneficiary" row) b)))
                            paid))))
            (UC_EvictLaneReceivers lane paid))
    )
    (defun UC_EvictLegsFromParallelArrays:[object]
        (beneficiaries:[string] score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        (map
            (lambda (i:integer)
                {"beneficiary"        : (at i beneficiaries)
                ,"score-entity-type"  : (at i score-entity-types)
                ,"score-entity-id"    : (at i score-entity-ids)
                ,"reward-dptf-id"     : (at i reward-dptf-ids)}
            )
            (enumerate 0 (- (length beneficiaries) 1))
        )
    )
    (defun URHC_BuildEvictPlans:[object] (fvt-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT) (ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
                (let
                    (
                        (users:[string] (ref-RPS::URH_FvtPresentUsers fvt-id))
                        (plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}]
                            (ref-RPS::URHC_BuildInjectScorePlans fvt-id))
                    )
                    (filter
                        (lambda (leg:object) (> (at "claimable" leg) 0.0))
                        (fold
                            (lambda (acc:[object] plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                                (+ acc
                                   (let
                                       (
                                           (set-type:integer (at "score-entity-type" plan))
                                           (set-id:string    (at "score-entity-id" plan))
                                           (lanes:[string]   (at "reward-dptf-ids" plan))
                                       )
                                       (let
                                           (
                                               (pool-id:string (ref-FVT::URC_CollectPoolId set-type set-id))
                                           )
                                           (fold
                                               (lambda (inner:[object] lane:string)
                                                   (+ inner
                                                      (map
                                                          (lambda (u:string)
                                                              {"beneficiary"       : u
                                                              ,"score-entity-type" : set-type
                                                              ,"score-entity-id"   : set-id
                                                              ,"reward-dptf-id"    : lane
                                                              ,"pool-id"           : pool-id
                                                              ,"claimable"         :
                                                                  (ref-RPS::URC_LiveClaimable u fvt-id pool-id set-type set-id lane)}
                                                          )
                                                          users
                                                      )
                                                   )
                                               )
                                               []
                                               lanes
                                           )
                                       )
                                   )
                                )
                            )
                            []
                            plans
                        )
                    )
                )
            )
        ))
    (defun UC_EvictSlots:[object] (plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}])
        (fold
            (lambda (acc:[object] plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                (+ acc
                   (map (lambda (lane:string)
                          {"score-entity-type" : (at "score-entity-type" plan)
                          ,"score-entity-id"   : (at "score-entity-id" plan)
                          ,"reward-dptf-id"    : lane})
                        (at "reward-dptf-ids" plan))))
            []
            plans)
    )
    (defun URHC_EvictCandidateCount:integer (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
                (* (length (ref-RPS::URH_FvtPresentUsers fvt-id))
                   (length (UC_EvictSlots (ref-RPS::URHC_BuildInjectScorePlans fvt-id))))
            )
        ))
    (defun URHC_EvictPage:object (fvt-id:string slot:integer after-user:string limit:integer)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT) (ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
                (let*
                    (
                        (users:[string] (sort (ref-RPS::URH_FvtPresentUsers fvt-id)))
                        (slots:[object] (UC_EvictSlots (ref-RPS::URHC_BuildInjectScorePlans fvt-id)))
                        (slot-count:integer (length slots))
                        (past-end:bool (or (<= slot-count 0) (>= slot slot-count)))
                        (pending:[string]
                            (if (= after-user "") users (filter (lambda (u:string) (> u after-user)) users)))
                        (batch:[string] (if past-end [] (take limit pending)))
                        (exhausted:bool (<= (length pending) (length batch)))
                        (last-slot:bool (>= (+ slot 1) slot-count))
                    )
                    (if past-end
                        {"legs": [], "next-slot": slot, "next-after-user": "", "done": true, "scanned": 0}
                        (let*
                            (
                                (s:object (at slot slots))
                                (set-type:integer (at "score-entity-type" s))
                                (set-id:string (at "score-entity-id" s))
                                (lane:string (at "reward-dptf-id" s))
                                (pool-id:string (ref-FVT::URC_CollectPoolId set-type set-id))
                            )
                            {"legs":
                                (filter (lambda (leg:object) (> (at "claimable" leg) 0.0))
                                    (map (lambda (u:string)
                                           {"beneficiary"       : u
                                           ,"score-entity-type" : set-type
                                           ,"score-entity-id"   : set-id
                                           ,"reward-dptf-id"    : lane
                                           ,"pool-id"           : pool-id
                                           ,"claimable"         :
                                               (ref-RPS::URC_LiveClaimable u fvt-id pool-id set-type set-id lane)})
                                         batch))
                            ,"next-slot"       : (if exhausted (+ slot 1) slot)
                            ,"next-after-user" : (if exhausted "" (at (- (length batch) 1) batch))
                            ,"done"            : (and exhausted last-slot)
                            ,"scanned"         : (length batch)}
                        )
                    )
                )
            )
        ))
    (defun URHC_EvictLegCount:integer (fvt-id:string)
        (length (URHC_BuildEvictPlans fvt-id))
    )
    (defun URH_EvictInventory:object (fvt-id:string)
        {"legs"      : (URHC_BuildEvictPlans fvt-id)
        ,"leg-count" : (URHC_EvictLegCount fvt-id)}
    )
    (defun URHC_BuildEvictSlicePlan:object (fvt-id:string slice-count:integer)
        (let
            (
                (legs:[object] (URHC_BuildEvictPlans fvt-id))
            )
            (let
                (
                    (per:integer (UC_CeilDiv (length legs) (if (<= slice-count 0) 1 slice-count)))
                )
                {"leg-count" : (length legs)
                ,"per-slice" : per
                ,"slices"    :
                    (map
                        (lambda (s:integer)
                            (let
                                (
                                    (chunk:[object] (take per (drop (* s per) legs)))
                                )
                                {"beneficiaries"      : (map (lambda (l:object) (at "beneficiary" l)) chunk)
                                ,"score-entity-types" : (map (lambda (l:object) (at "score-entity-type" l)) chunk)
                                ,"score-entity-ids"   : (map (lambda (l:object) (at "score-entity-id" l)) chunk)
                                ,"reward-dptf-ids"    : (map (lambda (l:object) (at "reward-dptf-id" l)) chunk)}
                            )
                        )
                        (enumerate 0 (- (if (<= slice-count 0) 1 slice-count) 1))
                    )
                }
            )
        )
    )
    (defun URCi_EvictMultiRewards:decimal
        (patron:string fvt-id:string beneficiaries:[string] score-entity-types:[integer]
         score-entity-ids:[string] reward-dptf-ids:[string])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
            )
            (fold (+) 0.0
                (map
                    (lambda (i:integer)
                        (ref-RPSC::URCi_CollectFull patron (at i beneficiaries) fvt-id
                            (at i score-entity-types) (at i score-entity-ids) (at i reward-dptf-ids))
                    )
                    (enumerate 0 (- (length beneficiaries) 1))
                )
            )
        )
    )
    (defun URCi_EvictSingleReward:decimal
        (patron:string fvt-id:string beneficiary:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
            )
            (ref-RPSC::URCi_CollectFull patron beneficiary fvt-id
                score-entity-type score-entity-id reward-dptf-id)
        )
    )
    (defun URCi_FullEvictRewards:decimal (patron:string fvt-id:string)
        (let
            (
                (legs:[object] (URHC_BuildEvictPlans fvt-id))
            )
            (URCi_EvictMultiRewards patron fvt-id
                (map (lambda (l:object) (at "beneficiary" l)) legs)
                (map (lambda (l:object) (at "score-entity-type" l)) legs)
                (map (lambda (l:object) (at "score-entity-id" l)) legs)
                (map (lambda (l:object) (at "reward-dptf-id" l)) legs))
        )
    )
    (defun UEV_EvictSliceShape
        (beneficiaries:[string] score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        (let
            (
                (n:integer (length beneficiaries))
            )
            (enforce (> n 0) "Eviction slice is empty: there is nothing to evict")
            (enforce
                (fold (and) true
                    [(= n (length score-entity-types))
                     (= n (length score-entity-ids))
                     (= n (length reward-dptf-ids))])
                "Eviction slice arrays must be of equal length"
            )
        )
    )
    (defun CAP_EvctFvtOwner (fvt-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        )
    )
    (defun XI_EvictLegs:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string legs:[object])
        (require-capability (P|EVCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT)
                    (ladder:[object]
                        (filter (lambda (leg:object)
                                    (ref-FVT::URC_EvictLegMustNotBulk fvt-id
                                        (at "score-entity-type" leg) (at "reward-dptf-id" leg)))
                                legs))
                    (plain:[object]
                        (filter (lambda (leg:object)
                                    (not (ref-FVT::URC_EvictLegMustNotBulk fvt-id
                                        (at "score-entity-type" leg) (at "reward-dptf-id" leg))))
                                legs))
                )
                (let
                    (
                        (unbulked:[object] (if (> (length plain) 1) ladder (+ ladder plain)))
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (if (= (length unbulked) 0)
                              (UC_EmptyOc)
                              (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                  (map
                                      (lambda (leg:object)
                                          (let
                                              (
                                                  (set-type:integer (at "score-entity-type" leg))
                                                  (set-id:string    (at "score-entity-id" leg))
                                                  (lane:string      (at "reward-dptf-id" leg))
                                                  (who:string       (at "beneficiary" leg))
                                              )
                                              (ref-FVT::XE_EvictDrip evictor fvt-id set-type set-id lane)
                                              (ref-FVT::XE_EvictPay patron evictor who fvt-id set-type set-id lane)
                                          )
                                      )
                                      unbulked
                                  )
                                  []
                              ))
                          (if (> (length plain) 1)
                              (XI_EvictPlainLegsBulked patron evictor fvt-id plain)
                              (UC_EmptyOc))
                        ]
                        []
                    )
                )
            )
        )
    )
    (defun XI_EvictPlainLegsBulked:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string legs:[object])
        (require-capability (P|EVCT|RECIPE))
        (let
            (
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT)
                (paid:[object]
                    (fold
                        (lambda (acc:[object] leg:object)
                            (let
                                (
                                    (set-type:integer (at "score-entity-type" leg))
                                    (set-id:string    (at "score-entity-id" leg))
                                    (lane:string      (at "reward-dptf-id" leg))
                                    (who:string       (at "beneficiary" leg))
                                )
                                (ref-FVT::XE_EvictDrip evictor fvt-id set-type set-id lane)
                                (+ acc
                                    [ { "beneficiary" : who
                                      , "lane"        : lane
                                      , "amount"      : (ref-FVT::XE_EvictPayNoMove patron evictor
                                                            who fvt-id set-type set-id lane) } ])
                            )
                        )
                        []
                        legs))
            )
            (let
                (
                    (arr:object (UC_EvictBulkArrays paid))
                )
                (ref-FVT::XE_EvictBulkPay patron evictor fvt-id
                    (at "executee-array" arr) (at "id-lst" arr) (at "transfer-amount-array" arr))
            )
        )
    )
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 "" false [])
        )
    )
    (defun CCp_EvictMultiRewards:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT) (ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability
                (EVCT|C>EVICT-MULTI evictor fvt-id beneficiaries score-entity-types score-entity-ids reward-dptf-ids)
                (let
                    (
                        (legs:[object]
                            (UC_EvictLegsFromParallelArrays beneficiaries score-entity-types score-entity-ids reward-dptf-ids))
                    )
                    (enforce
                        (fold (and) true
                            (map
                                (lambda (leg:object)
                                    (> (ref-RPS::URC_LiveClaimable (at "beneficiary" leg) fvt-id
                                            (ref-FVT::URC_CollectPoolId (at "score-entity-type" leg) (at "score-entity-id" leg))
                                            (at "score-entity-type" leg) (at "score-entity-id" leg) (at "reward-dptf-id" leg))
                                        0.0)
                                )
                                legs
                            )
                        )
                        "Nothing to evict on at least one leg of this slice: re-read the plan and re-slice"
                    )
                    (XI_EvictLegs patron evictor fvt-id legs)
                )
            )
        ))
    (defun CC_EvictSingleReward:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV13} AQP-FVT) (ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (P|UEV_IMC)
            (with-capability (EVCT|C>EVICT-SINGLE evictor fvt-id)
                (let
                    (
                        (claimable:decimal
                            (ref-RPS::URC_LiveClaimable beneficiary fvt-id
                                (ref-FVT::URC_CollectPoolId score-entity-type score-entity-id)
                                score-entity-type score-entity-id reward-dptf-id))
                    )
                    (enforce (> claimable 0.0)
                        "Nothing to evict on this leg: it has already been collected, or never accrued")
                    (XI_EvictLegs patron evictor fvt-id
                        [ { "beneficiary"       : beneficiary
                          , "score-entity-type" : score-entity-type
                          , "score-entity-id"   : score-entity-id
                          , "reward-dptf-id"    : reward-dptf-id } ])
                )
            )
        ))
    (defun CC_FullEvictRewards:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string)
        (P|UEV_IMC)
        (with-capability (EVCT|C>FULL-EVICT evictor fvt-id)
            (XI_EvictLegs patron evictor fvt-id (URHC_BuildEvictPlans fvt-id))
        )
    )
)


;; --- tables for 08b_EVCT.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

