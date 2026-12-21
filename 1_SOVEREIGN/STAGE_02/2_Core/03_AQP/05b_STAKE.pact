;;==============================================================================================;;
;;  AQP-STAKE -- the SHORT (point-read) variants of the stake-beneficiary client surface.
;;
;;  WHY THIS MODULE EXISTS, AND WHY IT IS NOT IN `05_FVT.pact`.
;;  Two reasons, and the first is arithmetic. A Pact deploy transaction is charged
;;  `exec + size` where the size term grows as the SEVENTH POWER of transaction bytes, so a
;;  module's source size is capped by what one transaction can carry. Measured 2026-12-21:
;;
;;      AQP-FVT   380,777 B   exec 312,597   max 395,269 B   HEADROOM  14,492 B
;;      RPS       277,856 B   exec 407,263   max 392,022 B   HEADROOM 114,166 B
;;
;;  AQP-FVT is the tightest module in the cluster. Its next ~30 KB would cost it roughly
;;  900,000 gas and put the transaction over the block. The owner's instruction was explicit:
;;  *"we just make a new module and unburden FVT if we can."*
;;
;;  The second reason is that this is the AQP family's naming convention, and the family's one
;;  exception is a permanent scar: `RPS` should have been `AQP-RPS` and can never be renamed,
;;  because a module's name IS its identity and `deftable` binds storage to it. Owner, on this
;;  module: *"if we do make a new module which we do it has to be properly registered in IMC"*
;;  and *"make sure to rename it with AQP-newname."* Hence `AQP-STAKE`, fixed before first
;;  deploy because afterwards it cannot be.
;;
;;  WHAT IT IS: the `C_` half of a LONG/SHORT pair.
;;  `pact5/STORAGE-PATTERNS.md` (owner ruling 2026-12-21) names the two ways to store "the set
;;  of X for key K" and the DUAL doctrine for storing it both ways. The entrypoints here are the
;;  SHORT half of that pair for three operations whose LONG half stays in `AQP-FVT`:
;;
;;      AQP-FVT::CC_ReassignOrtoStakeBeneficiary          <-> AQP-STAKE::C_ReassignOrtoStakeBeneficiary
;;      AQP-FVT::CC_ReassignTrueFungibleStakeBeneficiary  <-> AQP-STAKE::C_ReassignTrueFungibleStakeBeneficiary
;;      AQP-FVT::CC_ReassignCollectableStakeBeneficiary   <-> AQP-STAKE::C_ReassignCollectableStakeBeneficiary
;;
;;  THE PREFIXES ARE NOT DECORATION. A doubled `CC_` is a STATIC claim that the execution tree
;;  reaches a heavy read somewhere, at any depth; a single `C_` claims it does not, and
;;  `_heavy.py --check` is fatal in the gate. The `CC_` side builds its settle bundle with
;;  `URHC_BuildStakeSettleBundle`, which `select`s every reward lane in the system; this side
;;  uses `URC_BuildStakeSettleBundleShort`, which point-reads the index. Measured on mainnet
;;  2026-12-21: the scan costs ~40,002 gas FLAT -- 40,028 even for a farm that DOES NOT EXIST,
;;  which is the proof the charge is opening the table rather than reading it -- against ~7 gas
;;  plus ~0.15/byte for a point read. A reassign pays it TWICE, so 80,062 of 296,834 gas, 27%.
;;
;;  WHICH ONE SHOULD A CLIENT CALL? The cheaper, and it should SIMULATE BOTH to find out. The
;;  crossover is near 200 DISTINCT FARMS IN ONE TRANSACTION: below that N point reads beat one
;;  flat scan, above it the scan wins. The live OURO-VST pool reaches 1. Owner: *"99.999 percent
;;  the ui will choose the `C_` variant, and we have the `CC_` variant just in case."*
;;
;;  THE MONEY CODE IS NOT DUPLICATED, and that is the design's load-bearing property. Both
;;  variants converge on the SAME `XE_Reassign*WithBundles` door in `AQP-FVT`, which holds the
;;  capability, the ownership check and both phase legs. The ONLY thing that differs between
;;  the two paths is which builder produced the two settle bundles handed in. A second copy of
;;  a reassign would be a second thing to keep correct; this is one thing with two front doors.
;;
;;  THE EQUIVALENCE IS PINNED, NOT ASSUMED. `modules/AQP.repl` <<AQP-BD-001..006>> asserts the
;;  two builders return the same scores, the same distinct FVTs, the same flags, the same member
;;  debs and the same plans (reward lists compared as SETS, since a scan and an index legitimately
;;  differ in order), and <<AQP-BD-006>> asserts the fixture is non-empty so none of it is vacuous.
;;
;;  IT OWNS NO TABLE and writes nothing of its own. It holds the two POLICY tables every
;;  IMC-participating module carries, and nothing else.
;;
;;  Deploy: load THIS file -- interface + module ship together -- AFTER `05_FVT.pact`, because
;;  every entrypoint here calls a door declared on `AcquisitionFarmsVaultsTreasuriesV16`.
;;==============================================================================================;;

(interface AcquisitionStakeV1
    @doc "The SHORT (point-read) client variants of the AQP stake-beneficiary surface. Every \
        \ function here has a LONG twin on `AcquisitionFarmsVaultsTreasuriesV16`; see the file \
        \ header for the pair table and the measured crossover."
    (defun C_ReassignOrtoStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string))
    (defun C_ReassignTrueFungibleStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string))
    (defun C_ReassignCollectableStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string))
    ;;THE EIGHT STAKE / UNSTAKE TWINS. Spelled out rather than collapsed into three
    ;;`direction`-carrying functions, because the CLIENT surface is what a wallet reads and a
    ;;caller should not have to know that `direction: false` means unstake. Internally they are
    ;;three recipes -- see the {F3} banner in the module.
    (defun C_StakeTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string
         amount:decimal))
    (defun C_UnstakeTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string
         amount:decimal))
    (defun C_StakeOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal]))
    (defun C_UnstakeOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal]))
    (defun C_StakeSemiFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    (defun C_UnstakeSemiFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    (defun C_StakeNonFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    (defun C_UnstakeNonFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    (defun URCi_ReassignOrtoStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dpof-id:string nonce:integer))
    (defun URCi_ReassignTrueFungibleStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dptf-id:string amount:decimal))
    (defun URCi_ReassignCollectableStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         collectable-id:string son:bool nonce:integer nonce-amount:integer))
)

(module AQP-STAKE GOV
    @doc "SHORT (point-read) variants of the AQP stake-beneficiary client surface. Owns no \
        \ table beyond the policy pair, writes nothing directly, and holds no authorisation \
        \ capability -- every entrypoint converges on AQP-FVT's `XE_Reassign*WithBundles` door, \
        \ which is where the ownership check and the capability live. See the file header."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    (implements OuronetPolicyV2)
    (implements AcquisitionStakeV1)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    (defconst GOV|MD_STAKE                              (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|STAKE_ADMIN)))
    (defcap GOV|STAKE_ADMIN ()                          (enforce-guard GOV|MD_STAKE))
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
    (defcap P|AQP-STAKE|CALLER ()
        @doc "Acquired for the duration of a client entrypoint. AQP-FVT registers a guard of \
            \ THIS capability through its own `P|A_AddIMP`, which is what lets the doors below \
            \ accept a call from this module and from nothing else."
        true
    )
    (defcap SECURE ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|AQP-STAKE|CALLER))
        (compose-capability (SECURE))
    )
    (defcap P|DT ()
        (compose-capability (P|AQP-STAKE|CALLER))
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
        (with-capability (GOV|STAKE_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended a \
            \ second time."
        (with-capability (GOV|STAKE_ADMIN)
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence."
        (with-capability (GOV|STAKE_ADMIN)
            (with-default-read P|MT P|I
                {"m-policies" : []}
                {"m-policies" := mp}
                (write P|MT P|I
                    {"m-policies" : (filter (lambda (g:guard) (!= g policy-guard)) mp)}
                )
            )
        )
    )
    (defun P|A_Define ()
        @doc "SELF-REGISTRATION: announces this module to every module it calls, so their \
            \ `P|UEV_IMC` accepts it. Run once at init; `P|A_AddIMP` is idempotent, so a \
            \ replay is safe. \
            \ \
            \ ONE REGISTRATION ONLY, and the narrowness is the point. AQP-STAKE calls exactly \
            \ one protected door -- AQP-FVT|s `XE_Reassign*WithBundles` trio -- and nothing \
            \ else. It writes no table of its own, bills no IGNIS of its own (the cumulator it \
            \ returns is built downstream by the same code the LONG twin uses) and touches \
            \ neither ANK, POOL, SCORE nor RPS through a protected entrypoint: its only RPS \
            \ call is `URC_BuildStakeSettleBundleShort`, which is an UNPROTECTED reader. \
            \ \
            \ So it needs an IMP seat on AQP-FVT and on no one else. A module registered \
            \ further than it calls is a standing grant nobody can see the reason for."
        (let
            (
                (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                (mg:guard (create-capability-guard (P|AQP-STAKE|CALLER)))
            )
            (ref-P|FVT::P|A_AddIMP mg)
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        @doc "Replaces this module's guard chain wholesale."
        (with-capability (GOV|STAKE_ADMIN)
            (write P|MT P|I {"m-policies" : policy-guards})
        )
    )

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.3}  Read-Compute [URC]
    ;;
    ;;THE COST PREVIEWS DELEGATE, AND THE PRICE IS DELIBERATELY IDENTICAL. IGNIS is a PROTOCOL
    ;;price for an operation, not a gas measurement, and reassigning a beneficiary is the same
    ;;operation whichever builder produced the bundle. So the user pays the same IGNIS on either
    ;;variant and the GAS STATION pays less on this one -- which is the entire economic point.
    ;;A second price table here would be a place for the two to drift apart with nothing
    ;;comparing them.
    (defun URCi_ReassignOrtoStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dpof-id:string nonce:integer)
        (let
            (
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
            )
            (ref-FVT::URCi_ReassignOrtoStakeBeneficiary
                pool-id owner current-beneficiary new-beneficiary dpof-id nonce)
        )
    )
    (defun URCi_ReassignTrueFungibleStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dptf-id:string amount:decimal)
        (let
            (
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
            )
            (ref-FVT::URCi_ReassignTrueFungibleStakeBeneficiary
                pool-id owner current-beneficiary new-beneficiary dptf-id amount)
        )
    )
    (defun URCi_ReassignCollectableStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         collectable-id:string son:bool nonce:integer nonce-amount:integer)
        (let
            (
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
            )
            (ref-FVT::URCi_ReassignCollectableStakeBeneficiary
                pool-id owner current-beneficiary new-beneficiary collectable-id son nonce nonce-amount)
        )
    )

    ;;{5.7}  User [C]
    ;;
    ;;EVERY ONE OF THESE IS A SINGLE-PREFIXED `C_`, AND THAT IS AN ASSERTION ABOUT THE WHOLE
    ;;REACHABLE CALL GRAPH rather than about this body. `_heavy.py --check` is fatal in the gate
    ;;and fails a `C_` that can reach ANY `URH_`/`URHC_`/`URD_` at any depth. These can, today,
    ;;reach none -- which took three separate pieces of work to become true and is worth naming
    ;;so it is not casually undone:
    ;;
    ;;  1] `FVT|T|RPS|Lanes`      replaced the lane `select` on the settle path
    ;;  2] `FVT|T|ScoreEntities`  replaced the score-entity `select` reached through
    ;;                            XE_SyncFvtPresence and XI_1|FarmSplitInject
    ;;  3] four DOM readers were corrected OUT of the heavy band -- they contained no `select`,
    ;;     `keys` or `fold-db` at all and had been inflating the declared cost of everything
    ;;     that reached them (see 03b_DOM.pact's header note)
    ;;
    ;;ADDING A HEAVY CALL ANYWHERE BELOW THESE BREAKS THE PREFIX, not just the performance.
    (defun C_ReassignOrtoStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string)
        @doc "SHORT variant of `AQP-FVT::CC_ReassignOrtoStakeBeneficiary`. Builds both settle \
            \ bundles from the lane INDEX and hands them to the same AQP-FVT door the LONG \
            \ variant uses, so the authorisation, the capability and both phase legs are the \
            \ SAME CODE. Cheaper by ~80,000 gas on a live pool; identical in effect. \
            \ \
            \ Prefer this below ~200 distinct farms in one transaction, which is every live \
            \ pool today. Above that the `CC_` twin is cheaper -- simulate both."
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-FVT::XE_ReassignOrtoBeneficiaryWithBundles
                    patron owner pool-id dpof-id nonce current-beneficiary new-beneficiary
                    (ref-RPS::URC_BuildStakeSettleBundleShort pool-id current-beneficiary)
                    (ref-RPS::URC_BuildStakeSettleBundleShort pool-id new-beneficiary))
            )
        )
    )
    (defun C_ReassignTrueFungibleStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string)
        @doc "SHORT variant of `AQP-FVT::CC_ReassignTrueFungibleStakeBeneficiary`. See the \
            \ orto sibling above for the pair rationale and the crossover."
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-FVT::XE_ReassignTrueFungibleBeneficiaryWithBundles
                    patron owner pool-id dptf-id amount current-beneficiary new-beneficiary
                    (ref-RPS::URC_BuildStakeSettleBundleShort pool-id current-beneficiary)
                    (ref-RPS::URC_BuildStakeSettleBundleShort pool-id new-beneficiary))
            )
        )
    )
    (defun C_ReassignCollectableStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string)
        @doc "SHORT variant of `AQP-FVT::CC_ReassignCollectableStakeBeneficiary`. See the \
            \ orto sibling above for the pair rationale and the crossover."
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-FVT::XE_ReassignCollectableBeneficiaryWithBundles
                    patron owner pool-id collectable-id son nonce current-beneficiary new-beneficiary
                    (ref-RPS::URC_BuildStakeSettleBundleShort pool-id current-beneficiary)
                    (ref-RPS::URC_BuildStakeSettleBundleShort pool-id new-beneficiary))
            )
        )
    )
    ;;==========================================================================================
    ;;{F3}  THE EIGHT STAKE / UNSTAKE TWINS, 2026-12-21
    ;;==========================================================================================
    ;;WHY THEY EXIST: Elite Dispersal. A single dispersal fans one amount out across EVERY
    ;;standard Ouronet account holding >= 1.0 total Elite Auryn -- measured on mainnet
    ;;2026-12-21, that is 220 accounts of 237 -- so it is 220 transactions, not one. At that
    ;;arity the per-leg price stops being a line item and becomes the WALL CLOCK: StoaChain mines
    ;;~1.84M gas per 30-second block, so what fits in a block decides how long a dispersal takes.
    ;;A reassign measured 133,224 LONG against 53,164 SHORT -- about 13 legs per block against
    ;;34, i.e. ~8.5 minutes against ~3.5 for 220 of them. Staking had no SHORT variant at all,
    ;;so the stake half of the feature could not be made cheap. These eight close that.
    ;;
    ;;WHY IT WAS `CC_` IN THE FIRST PLACE, AND IT IS ONE READER FOR ALL ELEVEN. Measured across
    ;;the whole static call graph, every stake-family entrypoint -- four stakes, four unstakes,
    ;;three reassigns -- reaches EXACTLY ONE heavy reader, and it is the same one:
    ;;
    ;;    TS02-C3.AQP-POOL|CC_StakeTrueFungible                   1   URHC_BuildStakeSettleBundle
    ;;    TS02-C3.AQP-POOL|CC_UnstakeTrueFungible                 1   URHC_BuildStakeSettleBundle
    ;;    TS02-C3.AQP-POOL|CC_StakeOrtoFungible                   1   URHC_BuildStakeSettleBundle
    ;;    TS02-C3.AQP-POOL|CC_UnstakeOrtoFungible                 1   URHC_BuildStakeSettleBundle
    ;;    TS02-C3.AQP-POOL|CC_StakeSemiFungibleCollectable        1   URHC_BuildStakeSettleBundle
    ;;    TS02-C3.AQP-POOL|CC_UnstakeSemiFungibleCollectable      1   URHC_BuildStakeSettleBundle
    ;;    TS02-C3.AQP-POOL|CC_StakeNonFungibleCollectable         1   URHC_BuildStakeSettleBundle
    ;;    TS02-C3.AQP-POOL|CC_UnstakeNonFungibleCollectable       1   URHC_BuildStakeSettleBundle
    ;;
    ;;Nothing else in any of those trees scans. That is why the doubled prefix was honest and why
    ;;removing it is cheap: `XI_*StakePhases` already reaches ZERO heavy readers after the
    ;;score-entity index landed, so the bundle is the LAST scan on the path. Lift that one call
    ;;to the caller and the whole family becomes single-prefixed.
    ;;
    ;;THE CANON THIS APPLIES IS `pact5/STORAGE-PATTERNS.md` -- the DUAL doctrine, unchanged:
    ;;  1] both halves maintained by the same writes          -- `WW_RpsLanes` / `WW_FvtScoreEntities`
    ;;  2] an equivalence oracle in the gate                  -- <<AQP-BD-001..006>>, builders compared field by field
    ;;  3] a ceiling that is a number, not a comment          -- CT_MAX_REWARD_LANES = 49
    ;;  4] the SHORT tree heavy-free TRANSITIVELY             -- `_heavy.py --check`, single-reaches-heavy 0
    ;;And the rider that matters most here: THE TWIN DOES NOT DUPLICATE THE OPERATION. Each of
    ;;the eight calls the same `XE_*StakeFlowWithBundle` door its `CC_` sibling's flow ends at, so
    ;;there is ONE authorisation path and ONE copy of the money code. Only the BUNDLE differs.
    ;;
    ;;EIGHT ENTRYPOINTS, THREE DOORS. Stake and unstake are the same recipe with `direction`
    ;;flipped; DPSF and DPNF are the same recipe with `son` flipped. The eight are spelled out
    ;;rather than collapsed because the CLIENT surface is what a wallet reads, and a caller
    ;;should not have to know that `direction: false` means unstake.
    ;;
    ;;WHICH TO CALL: simulate both and submit the cheaper. The crossover is near 200 DISTINCT
    ;;FARMS in one transaction -- below it these win, above it the `CC_` twins do. Every live
    ;;pool today reaches 1.
    ;;==========================================================================================
    (defun C_StakeTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string
         amount:decimal)
        @doc "SHORT variant of `AQP-POOL|CC_StakeTrueFungible`. Identical in effect, \
            \ authorisation and IGNIS price; it differs only in building its settle bundle from \
            \ the reward-lane INDEX instead of scanning every lane in the system. \
            \ See the {F3} banner above for the measurement and the crossover. \
            \ \
            \ EXECUTOR: proven INDIRECTLY, and the route is named here because the static \
            \ trace cannot follow it across the door. `executor` is forwarded to AQP-FVT|s \
            \ `XE_*StakeFlowWithBundle`, which passes it to `XI_*StakePhases` as its \
            \ `transfer-sender`; that hands it to AQP-POOL|s `XE_*Transfer`, whose \
            \ `AQP|XE>*-POOL-CUSTODY` reaches `CAP_StakeOwner` on it. It is the SAME route the \
            \ LONG sibling documents, because it is the same door. (canon 2.2.)"
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|TrueFungibleStakeFlow patron executor executee pool-id dptf-id amount true)
        )
    )
    (defun C_UnstakeTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string
         amount:decimal)
        @doc "SHORT variant of `AQP-POOL|CC_UnstakeTrueFungible`. Same recipe as the stake \
            \ twin above with `direction` false -- see the {F3} banner. \
            \ \
            \ EXECUTOR: proven INDIRECTLY, and the route is named here because the static \
            \ trace cannot follow it across the door. `executor` is forwarded to AQP-FVT|s \
            \ `XE_*StakeFlowWithBundle`, which passes it to `XI_*StakePhases` as its \
            \ `transfer-sender`; that hands it to AQP-POOL|s `XE_*Transfer`, whose \
            \ `AQP|XE>*-POOL-CUSTODY` reaches `CAP_StakeOwner` on it. It is the SAME route the \
            \ LONG sibling documents, because it is the same door. (canon 2.2.)"
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|TrueFungibleStakeFlow patron executor executee pool-id dptf-id amount false)
        )
    )
    (defun C_StakeOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal])
        @doc "SHORT variant of `AQP-POOL|CC_StakeOrtoFungible`. See the {F3} banner. \
            \ \
            \ EXECUTOR: proven INDIRECTLY, and the route is named here because the static \
            \ trace cannot follow it across the door. `executor` is forwarded to AQP-FVT|s \
            \ `XE_*StakeFlowWithBundle`, which passes it to `XI_*StakePhases` as its \
            \ `transfer-sender`; that hands it to AQP-POOL|s `XE_*Transfer`, whose \
            \ `AQP|XE>*-POOL-CUSTODY` reaches `CAP_StakeOwner` on it. It is the SAME route the \
            \ LONG sibling documents, because it is the same door. (canon 2.2.)"
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|OrtoFungibleStakeFlow
                patron executor executee pool-id dpof-id nonces nonce-amounts true)
        )
    )
    (defun C_UnstakeOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal])
        @doc "SHORT variant of `AQP-POOL|CC_UnstakeOrtoFungible`. See the {F3} banner. \
            \ \
            \ EXECUTOR: proven INDIRECTLY, and the route is named here because the static \
            \ trace cannot follow it across the door. `executor` is forwarded to AQP-FVT|s \
            \ `XE_*StakeFlowWithBundle`, which passes it to `XI_*StakePhases` as its \
            \ `transfer-sender`; that hands it to AQP-POOL|s `XE_*Transfer`, whose \
            \ `AQP|XE>*-POOL-CUSTODY` reaches `CAP_StakeOwner` on it. It is the SAME route the \
            \ LONG sibling documents, because it is the same door. (canon 2.2.)"
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|OrtoFungibleStakeFlow
                patron executor executee pool-id dpof-id nonces nonce-amounts false)
        )
    )
    (defun C_StakeSemiFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer])
        @doc "SHORT variant of `AQP-POOL|CC_StakeSemiFungibleCollectable`. `son` is TRUE here \
            \ -- DPSF. See the {F3} banner. \
            \ \
            \ EXECUTOR: proven INDIRECTLY, and the route is named here because the static \
            \ trace cannot follow it across the door. `executor` is forwarded to AQP-FVT|s \
            \ `XE_*StakeFlowWithBundle`, which passes it to `XI_*StakePhases` as its \
            \ `transfer-sender`; that hands it to AQP-POOL|s `XE_*Transfer`, whose \
            \ `AQP|XE>*-POOL-CUSTODY` reaches `CAP_StakeOwner` on it. It is the SAME route the \
            \ LONG sibling documents, because it is the same door. (canon 2.2.)"
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|CollectableStakeFlow
                patron executor executee pool-id collectable-id true nonces nonce-amounts true)
        )
    )
    (defun C_UnstakeSemiFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer])
        @doc "SHORT variant of `AQP-POOL|CC_UnstakeSemiFungibleCollectable`. See the {F3} banner. \
            \ \
            \ EXECUTOR: proven INDIRECTLY, and the route is named here because the static \
            \ trace cannot follow it across the door. `executor` is forwarded to AQP-FVT|s \
            \ `XE_*StakeFlowWithBundle`, which passes it to `XI_*StakePhases` as its \
            \ `transfer-sender`; that hands it to AQP-POOL|s `XE_*Transfer`, whose \
            \ `AQP|XE>*-POOL-CUSTODY` reaches `CAP_StakeOwner` on it. It is the SAME route the \
            \ LONG sibling documents, because it is the same door. (canon 2.2.)"
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|CollectableStakeFlow
                patron executor executee pool-id collectable-id true nonces nonce-amounts false)
        )
    )
    (defun C_StakeNonFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer])
        @doc "SHORT variant of `AQP-POOL|CC_StakeNonFungibleCollectable`. `son` is FALSE here \
            \ -- DPNF. See the {F3} banner. \
            \ \
            \ EXECUTOR: proven INDIRECTLY, and the route is named here because the static \
            \ trace cannot follow it across the door. `executor` is forwarded to AQP-FVT|s \
            \ `XE_*StakeFlowWithBundle`, which passes it to `XI_*StakePhases` as its \
            \ `transfer-sender`; that hands it to AQP-POOL|s `XE_*Transfer`, whose \
            \ `AQP|XE>*-POOL-CUSTODY` reaches `CAP_StakeOwner` on it. It is the SAME route the \
            \ LONG sibling documents, because it is the same door. (canon 2.2.)"
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|CollectableStakeFlow
                patron executor executee pool-id collectable-id false nonces nonce-amounts true)
        )
    )
    (defun C_UnstakeNonFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer])
        @doc "SHORT variant of `AQP-POOL|CC_UnstakeNonFungibleCollectable`. See the {F3} banner. \
            \ \
            \ EXECUTOR: proven INDIRECTLY, and the route is named here because the static \
            \ trace cannot follow it across the door. `executor` is forwarded to AQP-FVT|s \
            \ `XE_*StakeFlowWithBundle`, which passes it to `XI_*StakePhases` as its \
            \ `transfer-sender`; that hands it to AQP-POOL|s `XE_*Transfer`, whose \
            \ `AQP|XE>*-POOL-CUSTODY` reaches `CAP_StakeOwner` on it. It is the SAME route the \
            \ LONG sibling documents, because it is the same door. (canon 2.2.)"
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|CollectableStakeFlow
                patron executor executee pool-id collectable-id false nonces nonce-amounts false)
        )
    )
    ;;==========================================================================================
    ;;THE THREE RECIPES THE EIGHT ABOVE SHARE.
    ;;
    ;;`XI_` AND NOT `UC_`/`URC_`, because each ends on a WRITE through AQP-FVT's door -- they are
    ;;the persistence step of an operation, not a computation. They are internal-only: nothing
    ;;outside this module may reach them, which is what keeps the eight client entrypoints the
    ;;only surface and keeps the IGNIS cumulator flowing out through exactly one path per op.
    ;;
    ;;SINGLE-PREFIXED `XI_1|`, deliberately: `URC_BuildStakeSettleBundleShort` is a point-read
    ;;builder and the door's tree reaches no scan, so nothing here is heavy. If a future edit
    ;;puts a scan back under either, `_heavy.py --check` goes red on all eight at once -- which is
    ;;the point of routing them through three shared recipes rather than eight copies.
    ;;==========================================================================================
    ;;Protection: Class 2 — SECURE
    (defun XI_1|TrueFungibleStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string
         amount:decimal direction:bool)
        @doc "The TrueFungible stake/unstake recipe, SHORT: build the settle bundle from the \
            \ reward-lane index, then hand it to the one AQP-FVT door both variants end at."
        (require-capability (P|SECURE-CALLER))
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
            )
            (ref-FVT::XE_TrueFungibleStakeFlowWithBundle
                patron executor executee pool-id dptf-id amount direction
                (ref-RPS::URC_BuildStakeSettleBundleShort pool-id executee))
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_1|OrtoFungibleStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal] direction:bool)
        @doc "The OrtoFungible stake/unstake recipe, SHORT -- see the TrueFungible sibling."
        (require-capability (P|SECURE-CALLER))
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
            )
            (ref-FVT::XE_OrtoFungibleStakeFlowWithBundle
                patron executor executee pool-id dpof-id nonces nonce-amounts direction
                (ref-RPS::URC_BuildStakeSettleBundleShort pool-id executee))
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_1|CollectableStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         son:bool nonces:[integer] nonce-amounts:[integer] direction:bool)
        @doc "The DPDC collectable stake/unstake recipe, SHORT -- see the TrueFungible sibling. \
            \ `son` selects DPSF from DPNF; `direction` selects stake from unstake."
        (require-capability (P|SECURE-CALLER))
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
            )
            (ref-FVT::XE_CollectableStakeFlowWithBundle
                patron executor executee pool-id collectable-id son nonces nonce-amounts direction
                (ref-RPS::URC_BuildStakeSettleBundleShort pool-id executee))
        )
    )
)

(create-table P|T)
(create-table P|MT)
