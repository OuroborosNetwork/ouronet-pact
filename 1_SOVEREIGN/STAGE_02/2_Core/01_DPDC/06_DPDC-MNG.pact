;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_02/0_Interfaces/02_Core.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface DpdcManagementV4
    @doc "Exposes Collectables Management Functions"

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
    ;;
    (defschema RemovableNonces
        @doc "Removable Nonces are Class 0 Nonces held by a given Account with greater than 0 supply \
        \ Given an <account>, a dpdc <id>, and a list of <nonces>, they can be filtered to Removable Nonces"
        r-nonces:[integer]
        r-amounts:[integer]
    )
    (defschema DPDC-MNG|WipeSlicePlan
        @doc "Hydra wipe slice plan: the URHC_WipePure output partitioned into <slice-count> \
        \ disjoint contiguous |RemovableNonces| slices, each fed to one <Cp_WipeSlice> tx. \
        \ Offline plan only (UI dirty-read) — never persisted on-chain."
        account:string
        id:string
        son:bool
        slice-count:integer
        slices:[object{RemovableNonces}]
    )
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
    (defun UDC_RemovableNonces:object{RemovableNonces} (a:[integer] b:[integer]))
    (defun UDC_WipeSlicePlan:object{DPDC-MNG|WipeSlicePlan}
        (a:string b:string c:bool d:integer e:[object{RemovableNonces}]))
    ;;{5.2}  Compute [UC]
    (defun UC_ComputeMinWipeSliceCount:integer (nonce-count:integer))
    (defun UC_BuildWipeSlicePlan:object{DPDC-MNG|WipeSlicePlan}
        (account:string id:string son:bool removable-nonces-obj:object{RemovableNonces} slice-count:integer))
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;  [URCi]
    ;;
    (defun URCi_Control:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_TogglePause:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_AddQuantity:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_RespawnNFT:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_BurnSFT:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_WipeSlim:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_BurnNFT:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_WipeNonce:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_WipeCumulator:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool removable-nonces-obj:object{RemovableNonces}))
    ;;
    ;;  [URDC/URC/UDC]  RemovableNonces builders (dirty-read helpers, also used by INFO preview)
    (defun URHC_WipePure:object{RemovableNonces} (account:string id:string son:bool))
    (defun URHC_BuildWipeSlicePlan:object{DPDC-MNG|WipeSlicePlan} (account:string id:string son:bool slice-count:integer))
    (defun URC_FilterAccountViableNonces:object{RemovableNonces} (account:string id:string son:bool nonces:[integer]))
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;; [C]
    ;;
    (defun C_Control:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string son:bool cu:bool cco:bool ccc:bool casr:bool ctncr:bool cf:bool cw:bool cp:bool))
    (defun C_TogglePause:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string son:bool toggle:bool))
    ;;
    ;;  [CREDIT-SINGLE]
    ;;  [SFT]
    (defun C_AddQuantity:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string nonce:integer amount:integer))
    ;;  [NFT]
    (defun C_RespawnNFT:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string nonce:integer))
    ;;
    ;;  [DEBIT-SINGLE]
    ;;  [SFT]
    (defun C_BurnSFT:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string nonce:integer amount:integer))
    (defun C_WipeSlim:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string nonce:integer amount:integer))
    ;;  [NFT]
    (defun C_BurnNFT:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string nonce:integer))
    ;;  [SFT+NFT]
    (defun C_WipeNonce:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool nonce:integer))
    ;;
    ;;  [DEBIT-MULTIPLE]
    ;;  [SFT+NFT]
    (defun CC_WipeHeavy:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool))
    (defun C_WipePure:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool removable-nonces-obj:object{RemovableNonces}))
    (defun C_WipeClean:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool nonces:[integer]))
    (defun C_WipeDirty:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool nonces:[integer]))
    (defun Cp_WipeSlice:object{IgnisCollectorV4.OutputCumulator} (account:string id:string son:bool removable-nonces-obj:object{RemovableNonces}))


    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun UC_CeilDiv:integer (numerator:integer denominator:integer))
    (defun UEV_ExecutorIsCollectionOwner (executor:string id:string son:bool))

    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun UC_IzEquityCollectionId:bool (id:string))
)
;;
(module DPDC-MNG GOV
    @doc "Management module for the DPDC collectables (NFT/SFT) family, implementing \
        \ DpdcManagementV2 and OuronetPolicyV2. Its client entrypoints let a collectable \
        \ owner control specs and roles (C_Control, C_TogglePause), credit supply \
        \ (C_AddQuantity for SFTs, C_RespawnNFT), and debit/burn/wipe holdings (C_BurnSFT, \
        \ C_BurnNFT, C_WipeSlim, C_WipeNonce, plus multi-nonce wipes). It only operates on \
        \ Class-0 nonces, updates nonce supplies via DPDC-C, guards the DPDC system account \
        \ against wiping collateral backing outstanding fragments, and returns IGNIS gas \
        \ cumulators."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements DpdcManagementV4)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DPDC-MNG                           (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-MNG_ADMIN)))
    (defcap GOV|DPDC-MNG_ADMIN ()                       (enforce-guard GOV|MD_DPDC-MNG))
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
    (defcap P|DPDC-MNG|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-MNG|CALLER))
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
        (with-capability (GOV|DPDC-MNG_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPDC-MNG_ADMIN)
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
        (with-capability (GOV|DPDC-MNG_ADMIN)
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
        (with-capability (GOV|DPDC-MNG_ADMIN)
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
                (ref-P|DPDC:module{OuronetPolicyV2} DPDC)
                (ref-P|DPDC-C:module{OuronetPolicyV2} DPDC-C)
                (mg:guard (create-capability-guard (P|DPDC-MNG|CALLER)))
            )
            (ref-P|DPDC::P|A_AddIMP mg)
            (ref-P|DPDC-C::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    (defconst WIPE-SLICE-MAX-NONCES                     500
        "Hydra wipe: max nonces per <Cp_WipeSlice> tx. UI SEED + generous backstop, NOT the \
        \ optimizer — the UI /local-simulates each slice and adds slices when one does not fit; \
        \ the node gas meter is the real enforcement (an oversized slice aborts atomically). \
        \ CALIBRATED REPL/Kursan/DPDC-scale-wipe.repl: measured 952.4 gas per nonce wiped => ~2091 nonces fit a \
        \ 2,000,000-gas tx. Set well under that because the probe used the LIGHTEST possible \
        \ nonces (zero URI data, no metadata); real nonces carry more payload per row.")
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    (defcap DPDC-MNG|S>CTRL (id:string son:bool)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-DPDC::CAP_Owner id son)
            (ref-DPDC::UEV_CanUpgradeON id son)
        )
    )
    (defcap DPDC-MNG|S>TG_PAUSE (id:string son:bool toggle:bool)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (if toggle
                (ref-DPDC::UEV_CanPauseON id son)
                true
            )
            (ref-DPDC::CAP_Owner id son)
            (ref-DPDC::UEV_PauseState id son (not toggle))
        )
    )
    (defcap DPDC-MNG|C>IZ-CLASS-ZERO (id:string son:bool nonces:[integer])
        (let
            (
                (class-zero-nonces:[integer] (URC_FilterClassZeroNonces id son nonces))
            )
            (enforce (= nonces class-zero-nonces) "Invalid Class Zero Nonces")
        )
    )
    ;;{C3}  Composed
    (defcap DPDC-MNG|C>ADD-QUANTITY (account:string id:string nonce:integer amount:integer)
        @event
        ;;PARTIALLY-SHADOWED GUARD FIX: <nonce> used to be validated INSIDE the let, below the
        ;;UR_NonceClass binding. That reader hard-reads keyed by the nonce, so nonce 0 aborted on
        ;;'row not found' and never reached the guard. (A NEGATIVE nonce did reach it, because
        ;;UR_NonceClass keys on (abs nonce) and so reads a row that exists - which is why only the
        ;;zero case was shadowed, not the whole predicate.) Hoisted; message unchanged on every
        ;;path, so only its reachability at nonce=0 changed.
        (enforce (> nonce 0) "Invalid Data for Adding Quantity for an SFT Nonce")
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPDC:module{DpdcV4} DPDC)
                (nonce-class:integer (ref-DPDC::UR_NonceClass id true nonce))
            )
            (enforce
                (and
                    (> amount 0)
                    (= nonce-class 0)
                )
                "Invalid Data for Adding Quantity for an SFT Nonce"
            )
            ;;EQUITY SHARES HAVE EXACTLY TWO DOORS, AND THIS IS NOT ONE OF THEM. 2026-11-07.
            ;;
            ;;Nonce 1 of an `E|` collection is the company's share count. It may only change
            ;;through `EQUITY::C_IssueShares` and `EQUITY::C_RetireShares`, because a share
            ;;movement is not a mint -- it has to settle the ESCROW at the same time, pro-rata,
            ;;or the packages outlive their collateral (see EQUITY's `escrow = m x K` note).
            ;;A raw add or burn here would move one side of that equation and not the other.
            ;;
            ;;NONCE 1 ONLY. Tiers 2-8 keep using this path: Make, Break and Convert mint and burn
            ;;package units through <dpdc>, and those operations maintain the invariant by
            ;;construction.
            ;;
            ;;UNCONDITIONAL -- NO ACCOUNT IS EXEMPT, <dpdc> INCLUDED.
            ;;
            ;;The first cut admitted <dpdc>, because EQUITY reached this entrypoint to do its own
            ;;minting and burning. That left the rule true of everyone except the one signature
            ;;that could act as <dpdc> directly, which is a strange shape for an invariant.
            ;;
            ;;`XI_IssueShares` / `XI_RetireShares` now perform the two underlying writes
            ;;themselves -- `XB_CreditSFT-Nonce` / `XE_DebitSFT-Nonce` plus `XE_U|NonceSupply`,
            ;;exactly what this module's own XI_ helpers do -- so nothing needs to come through
            ;;here and the refusal can be total. That was worth the rewiring: it removes an
            ;;exemption rather than documenting one, and it needs no `DpdcManagementV3` bump,
            ;;which would have cascaded into three interfaces that name it.
            (enforce
                (not (and (UC_IzEquityCollectionId id) (= nonce 1)))
                (format "{} is an EQUITY collection: its share count changes only through EQUITY::C_IssueShares / C_RetireShares"
                    [id])
            )
            ;;Account Ownership
            (ref-DALOS::CAP_EnforceAccountOwnership account)
            ;;Correct add quantity role
            (ref-DPDC::UEV_AccountAddQuantityState id account true)
            ;;Req cap
            (compose-capability (P|DPDC-MNG|CALLER))
        )
    )
    (defcap DPDC-MNG|C>BURN-SFT (account:string id:string nonce:integer amount:integer)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            ;;EQUITY SHARES HAVE EXACTLY TWO DOORS, AND THIS IS NOT ONE OF THEM. 2026-11-07.
            ;;
            ;;Nonce 1 of an `E|` collection is the company's share count. It may only change
            ;;through `EQUITY::C_IssueShares` and `EQUITY::C_RetireShares`, because a share
            ;;movement is not a mint -- it has to settle the ESCROW at the same time, pro-rata,
            ;;or the packages outlive their collateral (see EQUITY's `escrow = m x K` note).
            ;;A raw add or burn here would move one side of that equation and not the other.
            ;;
            ;;NONCE 1 ONLY. Tiers 2-8 keep using this path: Make, Break and Convert mint and burn
            ;;package units through <dpdc>, and those operations maintain the invariant by
            ;;construction.
            ;;
            ;;UNCONDITIONAL -- NO ACCOUNT IS EXEMPT, <dpdc> INCLUDED.
            ;;
            ;;The first cut admitted <dpdc>, because EQUITY reached this entrypoint to do its own
            ;;minting and burning. That left the rule true of everyone except the one signature
            ;;that could act as <dpdc> directly, which is a strange shape for an invariant.
            ;;
            ;;`XI_IssueShares` / `XI_RetireShares` now perform the two underlying writes
            ;;themselves -- `XB_CreditSFT-Nonce` / `XE_DebitSFT-Nonce` plus `XE_U|NonceSupply`,
            ;;exactly what this module's own XI_ helpers do -- so nothing needs to come through
            ;;here and the refusal can be total. That was worth the rewiring: it removes an
            ;;exemption rather than documenting one, and it needs no `DpdcManagementV3` bump,
            ;;which would have cascaded into three interfaces that name it.
            (enforce
                (not (and (UC_IzEquityCollectionId id) (= nonce 1)))
                (format "{} is an EQUITY collection: its share count changes only through EQUITY::C_IssueShares / C_RetireShares"
                    [id])
            )
            ;;Account Ownership - via Debit Function
            ;;Correct burn role
            (ref-DPDC::UEV_AccountBurnState id true account true)
            ;;Remove Nonces Capability (also enforces nonces are held by account)
            (compose-capability (DPDC-MNG|C>REMOVE-CLASS-ZERO-NONCES account id true [nonce] [amount]))
        )
    )
    (defcap DPDC-MNG|C>WIPE-SFT-NONCE-PARTIALLY (account:string id:string nonce:integer amount:integer)
        @event
        (compose-capability (DPDC-MNG|C>WIPE-SFT account id [nonce] [amount]))
    )
    (defcap DPDC-MNG|C>WIPE-SFT-NONCE-TOTALLY (account:string id:string nonce:integer amount:integer)
        @event
        (compose-capability (DPDC-MNG|C>WIPE-SFT account id [nonce] [amount]))
    )
    (defcap DPDC-MNG|C>WIPE-SFT-NONCES (account:string id:string nonces:[integer])
        @event
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (amounts:[integer] (ref-DPDC::UR_AccountNoncesSupplies account id true nonces))
            )
            (compose-capability (DPDC-MNG|C>WIPE-SFT account id nonces amounts))
        )
    )
    (defcap DPDC-MNG|C>WIPE-SFT (account:string id:string nonces:[integer] amounts:[integer])
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            ;;Semi-Fungible <id> is frozen on <account>
            (ref-DPDC::UEV_AccountFreezeState id true account true)
            ;;Semi-Fungible has <can-wipe> set to ON
            (ref-DPDC::UEV_CanWipeON id true)
            ;;Wiping requires <id> ownership via debit function
            ;;Remove Nonces Capability (also enforces nonces are held by account)
            (compose-capability (DPDC-MNG|C>REMOVE-CLASS-ZERO-NONCES account id true nonces amounts))
        )
    )
    ;;
    ;;
    (defcap DPDC-MNG|C>RESPAWN-NFT (account:string id:string nonce:integer)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            ;;Account Ownership
            (ref-DALOS::CAP_EnforceAccountOwnership account)
            ;;Correct Role
            (ref-DPDC::UEV_AccountCreateState id false account true)
            ;;NFT Nonce must not exist, to respawn it
            (ref-DPDC::UEV_NftNonceExistance id nonce false)
            ;;Req Cap
            (compose-capability (P|DPDC-MNG|CALLER))
        )
    )
    (defcap DPDC-MNG|C>BURN-NFT (account:string id:string nonce:integer)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            ;;Collection Must Exist. Placed FIRST because the role check below reports on a
            ;;collection it has not established: for an id that does not exist it answered
            ;;"NFT Burn Role for <id> on Account <acct> must be set to true for exec", which is
            ;;true and useless -- there is no collection to hold a role on. It also disagreed with
            ;;INFO_DPNF|Burn, which died on a raw DPNF|T|Properties read at the same input.
            ;;Pinned by RedTeam/[RT-K]_PreviewParity.repl <<RT-K-004a/b>>.
            (ref-DPDC::UEV_id id false)
            ;;Account Ownership - via Debit Function
            ;;Correct Role
            (ref-DPDC::UEV_AccountBurnState id false account true)
            ;;Nonce Must Exist to Burn it
            (ref-DPDC::UEV_NftNonceExistance id nonce true)
            ;;Remove Nonces Capability (also enforces nonces are held by account)
            (compose-capability (DPDC-MNG|C>REMOVE-CLASS-ZERO-NONCES account id false [nonce] [1]))
        )
    )
    (defcap DPDC-MNG|C>WIPE-NFT-NONCE (account:string id:string nonce:integer)
        @event
        (compose-capability (DPDC-MNG|C>WIPE-NFT account id [nonce] [1]))
    )
    (defcap DPDC-MNG|C>WIPE-NFT-NONCES (account:string id:string nonces:[integer])
        @event
        (compose-capability (DPDC-MNG|C>WIPE-NFT account id nonces (make-list (length nonces) 1)))
    )
    (defcap DPDC-MNG|C>WIPE-NFT (account:string id:string nonces:[integer] amounts:[integer])
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            ;;Semi-Fungible <id> is frozen on <account>
            (ref-DPDC::UEV_AccountFreezeState id false account true)
            ;;Semi-Fungible has <can-wipe> set to ON
            (ref-DPDC::UEV_CanWipeON id false)
            ;;Wiping requires <id> ownership - via Debit Function
            ;;Remove Nonces Capability (also enforces nonces are held by account)
            (compose-capability (DPDC-MNG|C>REMOVE-CLASS-ZERO-NONCES account id false nonces amounts))
        )
    )
    ;;
    ;;
    (defcap DPDC-MNG|C>REMOVE-CLASS-ZERO-NONCES
        (account:string id:string son:bool nonces:[integer] amounts:[integer])
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (l1:integer (length nonces))
                (l2:integer (length amounts))
                (zd:object{DpdcUdcV2.DPDC|NonceData} (ref-DPDC-UDC::UDC_ZeroNonceData))
            )
            (enforce (= l1 l2) "Invalid Nonces and Amount for Class Zero Nonce Removal")
            ;; DPDC Audit #5C follow-up: the DPDC system account is only protected from burn/wipe when
            ;; the nonce being removed is currently backing an outstanding fragment claim -- that's the
            ;; actual invariant #5C protects (burning collateral out from under fragment holders). EQUITY
            ;; legitimately uses <dpdc> as a same-transaction escrow for its Convert/Break package-share
            ;; flows (transfer in, burn old tier, credit new tier, transfer out) -- never fragmentation --
            ;; and must not be blocked by this check. This capability only ever handles Class-0 nonces
            ;; (enforced below, via the composed DPDC-MNG|C>IZ-CLASS-ZERO), so "is it fragmented" reduces
            ;; to "does it have non-zero split-data" — checked directly here, without needing a forward
            ;; reference to DPDC-F (which deploys after this module and cannot be referenced by interface
            ;; type this early — confirmed live: referencing module{DpdcFragmentsV4} here throws "Cannot
            ;; find module" at DPDC-MNG's own deploy step).
            (if (= account (ref-DPDC::GOV|DPDC|SC_NAME))
                (enforce
                    (not
                        (fold (or) false
                            (map
                                (lambda (n:integer) (!= (ref-DPDC::UR_SplitNonceData id son n) zd))
                                nonces
                            )
                        )
                    )
                    "Not allowed for the DPDC system account when backing outstanding fragments"
                )
                true
            )
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (nonce:integer (at idx nonces))
                            (amount:integer (at idx amounts))
                            (account-nonce-supply:integer (ref-DPDC::UR_AccountNonceSupply account id son nonce))
                        )
                        (enforce
                            (and
                                (> amount 0)
                                (<= amount account-nonce-supply)
                            )
                            (format "Amount {} is invalid for Debiting Nonce {} of {} on Account" [amount nonce id account])
                        )
                    )
                )
                (enumerate 0 (- l1 1))
            )
            (compose-capability (DPDC-MNG|C>IZ-CLASS-ZERO id son nonces))
            (compose-capability (P|SECURE-CALLER))
        )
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
    ;;
    (defun UDC_RemovableNonces:object{DpdcManagementV4.RemovableNonces}
        (a:[integer] b:[integer])
        {"r-nonces"     : a
        ,"r-amounts"    : b}
    )
    (defun UDC_WipeSlicePlan:object{DpdcManagementV4.DPDC-MNG|WipeSlicePlan}
        (a:string b:string c:bool d:integer e:[object{DpdcManagementV4.RemovableNonces}])
        {"account"      : a
        ,"id"           : b
        ,"son"          : c
        ,"slice-count"  : d
        ,"slices"       : e}
    )
    ;;{5.2}  Compute [UC]
    (defun UCv_TakePureWipe:object{DpdcManagementV4.RemovableNonces} (input:object{DpdcManagementV4.RemovableNonces} size:integer)
        @doc "Takes <size> and returns a smaller |object{DpdcManagementV4.RemovableNonces}|"
        (let
            (
                (nonces:[integer] (at "r-nonces" input))
                (amounts:[integer] (at "r-amounts" input))
                (l:integer (length nonces))
            )
            (enforce (< size l) (format "Size of {} is larger than the Data set of the Removable Nonces Object" [size]))
            (UDC_RemovableNonces
                (take size nonces)
                (take size amounts)
            )
        )
    )
    (defun UC_CeilDiv:integer (numerator:integer denominator:integer)
        @doc "Integer ceiling division: smallest integer >= numerator/denominator."
        (if (= (mod numerator denominator) 0)
            (/ numerator denominator)
            (+ 1 (/ numerator denominator))
        )
    )
    (defun UC_IzEquityCollectionId:bool (id:string)
        @doc "True when <id> names an EQUITY (shareholder) collection. \
            \ \
            \ A FORCED SECOND HOME for the `E|` rule, the same way `DPDC-C` carries one. The \
            \ canonical predicate is `EQUITY::URC_IzEquitySemiFungible`, but EQUITY is \
            \ `11_EQUITY+.pact` and calls INTO this module, so it necessarily deploys after it \
            \ and a modref back would be a cycle. Hosting it in `02_DPDC` instead means \
            \ publishing it through `DpdcV3` -- twenty-four modules rebound for a two-token \
            \ string compare. \
            \ \
            \ THE SITES, so this is findable: here, `DPDC-C::UC_IzEquityCollectionId`, EQUITY's \
            \ own `URC_IzEquitySemiFungible` and `UEV_EquitySemiFungibleID`, DPDC-C's pricing \
            \ branch and DPDC-T's royalty branch."
        (= (take 2 id) "E|")
    )
    (defun UC_ComputeMinWipeSliceCount:integer (nonce-count:integer)
        @doc "Hydra wipe UI SEED: the minimum <Cp_WipeSlice> count for <nonce-count> nonces \
            \ under the <WIPE-SLICE-MAX-NONCES> per-tx backstop; minimum 1. NOT the optimizer — \
            \ the UI /local-simulates each candidate slice and adds slices when one does not fit."
        (let
            (
                (raw:integer (UC_CeilDiv nonce-count WIPE-SLICE-MAX-NONCES))
            )
            (if (> raw 1) raw 1)
        )
    )
    (defun UC_BuildWipeSlicePlan:object{DpdcManagementV4.DPDC-MNG|WipeSlicePlan}
        (account:string id:string son:bool removable-nonces-obj:object{DpdcManagementV4.RemovableNonces} slice-count:integer)
        @doc "Hydra wipe partitioner (pure compute, no table reads): splits a |RemovableNonces| \
            \ object into disjoint CONTIGUOUS slices via take/drop index ranges. The requested \
            \ <slice-count> is clamped to [1, nonce-count] and then recomputed from the per-slice \
            \ width, so the returned plan NEVER contains an empty slice (an empty nonce list \
            \ aborts the executor); the plan's own <slice-count> field is the authoritative count."
        (let*
            (
                (nonces:[integer] (at "r-nonces" removable-nonces-obj))
                (amounts:[integer] (at "r-amounts" removable-nonces-obj))
                (l:integer (length nonces))
                (n-clamped:integer (if (< slice-count 1) 1 (if (> slice-count l) (if (> l 0) l 1) slice-count)))
                (per-slice:integer (UC_CeilDiv (if (> l 0) l 1) n-clamped))
                (n-final:integer (UC_CeilDiv (if (> l 0) l 1) per-slice))
            )
            (UDC_WipeSlicePlan account id son n-final
                (map
                    (lambda
                        (slice-idx:integer)
                        (let*
                            (
                                (start:integer (* slice-idx per-slice))
                                (rest:integer (- l start))
                                (count:integer (if (< per-slice rest) per-slice rest))
                            )
                            (UDC_RemovableNonces
                                (take count (drop start nonces))
                                (take count (drop start amounts))
                            )
                        )
                    )
                    (enumerate 0 (- n-final 1))
                )
            )
        )
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    (defun URCi_WipeCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool removable-nonces-obj:object{DpdcManagementV4.RemovableNonces})
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV4} DPDC)
                (no-of-nonces:integer (length (at "r-nonces" removable-nonces-obj)))
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (*  ;;5 IGNIS per nonce wiped (owner 2026-09-05; central IG|WEIGHTS wipe-nonce).
                    ;;Collectible wipe MIRRORS the DPOF ortofungible rule, per owner confirmation.
                    (ref-IGNIS::UC_IgnisWeight "wipe-nonce")
                    (dec no-of-nonces)
                )
                (ref-DPDC::UR_OwnerKonto id son)
                (ref-IGNIS::URC_IsVirtualGasZero)
                [removable-nonces-obj]
            )
        )
    )
    (defun URHC_WipePure:object{DpdcManagementV4.RemovableNonces} (account:string id:string son:bool)
        @doc "Uses Expensive Read Functions to obtain a |object{DpdcManagementV4.RemovableNonces}| that can be used \
        \ to execute a <C_WipePure>, bypassing the expensive gas costs of using (keys...) or (select...) functions"
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (URC_FilterAccountViableNonces account id son (ref-DPDC::URH_AccountNonces account id son))
        )
    )
    (defun URHC_BuildWipeSlicePlan:object{DpdcManagementV4.DPDC-MNG|WipeSlicePlan}
        (account:string id:string son:bool slice-count:integer)
        @doc "Hydra wipe PREFLIGHT (UI /local ONLY — the one heavy read of the flow): dirty-reads \
            \ the full viable wipeable set via <URHC_WipePure> and partitions it into the slice \
            \ plan. The UI fires one <Cp_WipeSlice> tx per slice, all in parallel; a re-read after \
            \ a partial campaign naturally returns the outstanding remains (re-plan is implicit). \
            \ Seed <slice-count> with <UC_ComputeMinWipeSliceCount>."
        (UC_BuildWipeSlicePlan account id son (URHC_WipePure account id son) slice-count)
    )
    (defun URC_FilterClassZeroNonces:[integer] (id:string son:bool nonces:[integer])
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (filter 
                (lambda 
                    (element:integer)
                    (= (ref-DPDC::UR_NonceClass id son element) 0)
                ) 
                nonces
            )
        )
    )
    (defun URC_FilterAccountViableNonces:object{DpdcManagementV4.RemovableNonces}
        (account:string id:string son:bool nonces:[integer])
        ;;Empty input short-circuit: (enumerate 0 -1) DESCENDS ([0 -1]), so the fold below
        ;;would (at 0) an empty list. A finished Hydra campaign re-reads to an empty object.
        (if (= (length nonces) 0)
        (UDC_RemovableNonces [] [])
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (matrix:[[integer]]
                    (fold
                        (lambda
                            (acc:[[integer]] idx:integer)
                            (let
                                (
                                    (acc-nonces:[integer] (at 0 acc))
                                    (acc-amounts:[integer] (at 1 acc))
                                    (nonce:integer (at idx nonces))
                                    (nonce-class:integer (ref-DPDC::UR_NonceClass id son nonce))
                                    (account-nonce-supply:integer (ref-DPDC::UR_AccountNonceSupply account id son nonce))
                                )
                                (if
                                    (and
                                        (= nonce-class 0)
                                        (> account-nonce-supply 0)
                                    )
                                    [
                                        (ref-U|LST::UC_AppL acc-nonces nonce)
                                        (ref-U|LST::UC_AppL acc-amounts account-nonce-supply)
                                    ]
                                    [
                                        acc-nonces
                                        acc-amounts
                                    ]
                                )
                            )
                        )
                        [[][]]
                        (enumerate 0 (- (length nonces) 1))
                    )
                )
            )
            (UDC_RemovableNonces
                (at 0 matrix)
                (at 1 matrix)
            )
        )
        )
    )
    ;;
    ;;  (URCi_WipeCumulator, above, covers the multiple-debit wipe family.)
    (defun URCi_Control:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_Control (Big if son else Biggest, on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV4} DPDC)
                ;;RESTORED 2026-09-22. This binding IS read, two lines down, as the cumulator's
                ;;active account. A blanket removal of `(owner:string (UR_OwnerKonto id son))`
                ;;-- aimed at the two genuinely DEAD copies in C_Control and C_WipeNonce -- took
                ;;this one and its twin as well. Dead-binding cleanup has to be per SITE, never
                ;;per TEXT: the same expression is waste in one function and load-bearing in
                ;;another, and the only difference is whether the body reads it.
                (owner:string (ref-DPDC::UR_OwnerKonto id son))
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_Control" "setup")
                        (ref-IGNIS::UC_IgnisPrice "DPNF|C_Control" "setup"))
                owner (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_TogglePause:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_TogglePause (Medium on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_TogglePause" "setup")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_TogglePause" "setup"))
                (ref-DPDC::UR_OwnerKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_AddQuantity:object{IgnisCollectorV4.OutputCumulator}
        (id:string)
        @doc "Cost preview for C_AddQuantity (Small on SFT owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                ;;minting-type op: NO special issuance price (owner 2026-09-06) — generic tier
                (ref-IGNIS::UC_IgnisPrice "DPSF|C_AddQuantity" "setup")
                (ref-DPDC::UR_OwnerKonto id true) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_RespawnNFT:object{IgnisCollectorV4.OutputCumulator}
        (id:string)
        @doc "Cost preview for C_RespawnNFT (Medium on NFT owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                ;;minting-type op: NO special issuance price (owner 2026-09-06) — generic tier
                (ref-IGNIS::UC_IgnisPrice "DPNF|C_Respawn" "setup")
                (ref-DPDC::UR_OwnerKonto id false) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_BurnSFT:object{IgnisCollectorV4.OutputCumulator}
        (id:string)
        @doc "Cost preview for C_BurnSFT (Small on SFT owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                ;;NOTE: core reader name != Talos op name — billed as DPSF|C_Burn
                (ref-IGNIS::UC_IgnisPrice "DPSF|C_Burn" "setup")
                (ref-DPDC::UR_OwnerKonto id true) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_WipeSlim:object{IgnisCollectorV4.OutputCumulator}
        (id:string)
        @doc "Cost preview for C_WipeSlim (Smallest on SFT owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                ;;NOTE: core reader name != Talos op name — billed as DPSF|C_WipeNoncePartialy
                (ref-IGNIS::UC_IgnisPrice "DPSF|C_WipeNoncePartialy" "setup")
                (ref-DPDC::UR_OwnerKonto id true) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_BurnNFT:object{IgnisCollectorV4.OutputCumulator}
        (id:string)
        @doc "Cost preview for C_BurnNFT (Medium on NFT owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                ;;NOTE: core reader name != Talos op name — billed as DPNF|C_Burn
                (ref-IGNIS::UC_IgnisPrice "DPNF|C_Burn" "setup")
                (ref-DPDC::UR_OwnerKonto id false) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_WipeNonce:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_WipeNonce (Small if son else Big, on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV4} DPDC)
                ;;RESTORED 2026-09-22. This binding IS read, two lines down, as the cumulator's
                ;;active account. A blanket removal of `(owner:string (UR_OwnerKonto id son))`
                ;;-- aimed at the two genuinely DEAD copies in C_Control and C_WipeNonce -- took
                ;;this one and its twin as well. Dead-binding cleanup has to be per SITE, never
                ;;per TEXT: the same expression is waste in one function and load-bearing in
                ;;another, and the only difference is whether the body reads it.
                (owner:string (ref-DPDC::UR_OwnerKonto id son))
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_WipeNonce" "setup")
                        (ref-IGNIS::UC_IgnisPrice "DPNF|C_WipeNonce" "setup"))
                owner (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;Protection: Class 3 — Custom: DPDC-MNG|S>CTRL
    (defun XI_Control (id:string son:bool cu:bool cco:bool ccc:bool casr:bool ctncr:bool cf:bool cw:bool cp:bool)
        (require-capability (DPDC-MNG|S>CTRL id son))
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-DPDC::XE_U|Specs id son 
                (ref-DPDC::UDC_Control id son cu cco ccc casr ctncr cf cw cp)
            )
        )
    )
    ;;Protection: Class 3 — Custom: DPDC-MNG|S>TG_PAUSE
    (defun XI_TogglePause (id:string son:bool toggle:bool)
        (require-capability (DPDC-MNG|S>TG_PAUSE id son toggle))
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-DPDC::XE_U|IsPaused id son toggle)
        )
    )
    ;;
    ;;Protection: Class 3 — Custom: DPDC-MNG|C>ADD-QUANTITY
    (defun XI_IncreaseClassZeroSemiFungible (account:string id:string nonce:integer amount:integer)
        (require-capability (DPDC-MNG|C>ADD-QUANTITY account id nonce amount))
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-DPDC-C:module{DpdcCreateV4} DPDC-C)
                (nonce-supply:integer (ref-DPDC::UR_NonceSupply id true nonce))
            )
            ;;Credit SFT Nonce
            (ref-DPDC-C::XB_CreditSFT-Nonce account id nonce amount)
            ;;Update Nonce Supplies
            (ref-DPDC::XE_U|NonceSupply id nonce (+ amount nonce-supply))
        )
    )
    ;;Protection: Class 3 — Custom: DPDC-MNG|C>IZ-CLASS-ZERO
    (defun XI_DecreaseClassZeroSemiFungibles
        (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        @doc "Only Positive, Class 0 Nonces can be burned directly with this function \
            \ Negative (Fragment Nonces) and Class Non-0 Nonces (Set Nonces) are protected by direct burning."
        (require-capability (DPDC-MNG|C>IZ-CLASS-ZERO id true nonces))
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-DPDC-C:module{DpdcCreateV4} DPDC-C)
                ;;
                (l1:integer (length nonces))
            )
            ;;Debit SFT Nonce(s)
            (if (= l1 1)
                (ref-DPDC-C::XE_DebitSFT-Nonce account id (at 0 nonces) (at 0 amounts) wipe-mode)
                (ref-DPDC-C::XE_DebitSFT-Nonces account id nonces amounts wipe-mode)
            )
            ;;Update Nonce Supplies
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (nonce:integer (at idx nonces))
                            (amount:integer (at idx amounts))
                            (nonce-supply:integer (ref-DPDC::UR_NonceSupply id true nonce))
                        )
                        ;;Update Nonce Supply
                        (ref-DPDC::XE_U|NonceSupply id nonce (- nonce-supply amount))
                    )
                )
                (enumerate 0 (- l1 1))
            )
        )
    )
    ;;
    ;;Protection: Class 3 — Custom: DPDC-MNG|C>IZ-CLASS-ZERO
    (defun XI_DecreaseClassZeroNonFungibles
        (account:string id:string nonces:[integer] wipe-mode:bool)
        (require-capability (DPDC-MNG|C>IZ-CLASS-ZERO id false nonces))
        (let
            (
                (ref-DPDC-C:module{DpdcCreateV4} DPDC-C)
                ;;
                (l1:integer (length nonces))
            )
            ;;Debit NFT Nonce(s)
            (if (= l1 1)
                (ref-DPDC-C::XE_DebitNFT-Nonce account id (at 0 nonces) 1 wipe-mode)
                (ref-DPDC-C::XE_DebitNFT-Nonces account id nonces (make-list l1 1) wipe-mode)
            )
        )
    )
    ;;{5.7}  User [A/C]
    (defun UEV_ExecutorIsCollectionOwner (executor:string id:string son:bool)
        @doc "BINDS <executor> to the collection owner, (UR_OwnerKonto id son), via DPDC. \
            \ \
            \ Used by the two spec entrypoints and by all six WIPE entrypoints, and by nothing \
            \ else in this module -- which is the distinction that matters here. The BURN \
            \ entrypoints have the same shapes and do NOT call it, because their authority is \
            \ the account's own signature: DPDC-C's DPDC|CX>MULTI-DEBIT runs \
            \ (if wipe-mode (CAP_Owner id son) (CAP_EnforceAccountOwnership account)), and the \
            \ burns pass wipe-mode FALSE. \
            \ \
            \ So whether a given account in this module is the ACTOR or the TARGET is decided \
            \ by a boolean handed to a capability two modules away. Reading these twelve \
            \ signatures cannot tell you; only following wipe-mode can. \
            \ (patron/executor canon 2.2, indirect route named, 2026-09-22.)"
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-DPDC::UEV_ExecutorIsOwnerKonto executor id son)
        )
    )
    (defun C_Control:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string son:bool cu:bool cco:bool ccc:bool casr:bool ctncr:bool cf:bool cw:bool cp:bool)
        @doc "Updates a collection's mutable specification flags. \
            \ \
            \ HANDOFF 4g: DPDC::CAP_Owner enforces on the DERIVED (UR_OwnerKonto id son) and names \
            \ no actor. UEV_ExecutorIsCollectionOwner supplies it; the ownership enforce is KEPT. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        ;;THE `let` THAT WAS HERE IS GONE, AND SO IS ITS ref-DPDC. It existed only to bind
        ;;(owner (UR_OwnerKonto id son)), which the body never read -- a table read on a live
        ;;path for nothing. Removing the dead binding left the modref with no consumer, and
        ;;_conformance's [dead-modref-binding] rule said so immediately. Two dead things, one
        ;;of which only became visible once the other went.
        (with-capability (DPDC-MNG|S>CTRL id son)
            (XI_Control id son cu cco ccc casr ctncr cf cw cp)
            (URCi_Control id son)
        )
    )
    (defun C_TogglePause:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string son:bool toggle:bool)
        @doc "Pauses or unpauses a collection. \
            \ \
            \ HANDOFF 4g: DPDC::CAP_Owner enforces on the DERIVED (UR_OwnerKonto id son) and names \
            \ no actor. UEV_ExecutorIsCollectionOwner supplies it; the ownership enforce is KEPT. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (with-capability (DPDC-MNG|S>TG_PAUSE id son toggle)
            (XI_TogglePause id son toggle)
            (URCi_TogglePause id son)
        )
    )
    ;;
    ;;  [CREDIT-SINGLE]
    ;;  [SFT]
    (defun C_AddQuantity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string nonce:integer amount:integer)
        @doc "Adds quantity to an existing SFT nonce. \
            \ \
            \ Executor: PROVEN DIRECTLY, and in THIS module rather than down the debit chain. The \
            \ old <account> WAS the actor: the entrypoint capability runs \
            \ CAP_EnforceAccountOwnership on it outright, so this is a pure RENAME. \
            \ \
            \ A CREDIT, NOT A DEBIT -- which is why it does not share its siblings' route. The burn \
            \ and wipe entrypoints defer authority to DPDC-C's DPDC|CX>MULTI-DEBIT and are told apart \
            \ by <wipe-mode>; nothing here goes through that. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-MNG|C>ADD-QUANTITY executor id nonce amount)
            (XI_IncreaseClassZeroSemiFungible executor id nonce amount)
            (URCi_AddQuantity id)
        )
    )
    ;;  [NFT]
    (defun C_RespawnNFT:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string nonce:integer)
        @doc "Respawns a previously burned NFT. \
            \ \
            \ Executor: PROVEN DIRECTLY, and in THIS module rather than down the debit chain. The \
            \ old <account> WAS the actor: the entrypoint capability runs \
            \ CAP_EnforceAccountOwnership on it outright, so this is a pure RENAME. \
            \ \
            \ A CREDIT, NOT A DEBIT -- which is why it does not share its siblings' route. The burn \
            \ and wipe entrypoints defer authority to DPDC-C's DPDC|CX>MULTI-DEBIT and are told apart \
            \ by <wipe-mode>; nothing here goes through that. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (let
            (
                (ref-DPDC-C:module{DpdcCreateV4} DPDC-C)
            )
            (with-capability (DPDC-MNG|C>RESPAWN-NFT executor id nonce)
                (ref-DPDC-C::XB_CreditNFT-Nonce executor id nonce 1)
                (URCi_RespawnNFT id)
            )
        )
    )
    ;;
    ;;  [DEBIT-SINGLE]
    ;;  [SFT]
    (defun C_BurnSFT:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string nonce:integer amount:integer)
        @doc "Burns SFT quantity from the executor's own account. \
            \ \
            \ Executor: PROVEN DIRECTLY. The old <account> WAS the actor -- the debit chain bottoms \
            \ out in DPDC-C's DPDC|CX>MULTI-DEBIT, whose authority is \
            \ (if wipe-mode (CAP_Owner id son) (CAP_EnforceAccountOwnership account)), and this \
            \ entrypoint passes wipe-mode FALSE. So the account signs for itself. A RENAME. \
            \ \
            \ ITS WIPE TWIN HAS THE SAME SIGNATURE AND THE OPPOSITE ACTOR. C_WipeSlim takes exactly \
            \ these parameters and passes wipe-mode TRUE, which selects CAP_Owner -- so there the \
            \ account is the EXECUTEE and the collection owner is the executor. The discriminator \
            \ is a boolean two modules away. (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-MNG|C>BURN-SFT executor id nonce amount)
            ;;Burn Semifungible and Update Supplies
            (XI_DecreaseClassZeroSemiFungibles executor id [nonce] [amount] false)
            ;;Costs 2 IGNIS per Burn Event
            (URCi_BurnSFT id)
        )
    )
    (defun C_WipeSlim:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string nonce:integer amount:integer)
        @doc "Partially wipes an SFT nonce from the executee. \
            \ \
            \ HANDOFF 4g. Nothing in THIS module proves any account: the capability chain runs only \
            \ STATE checks (UEV_AccountFreezeState, UEV_CanWipeON, supply bounds). Authority lives \
            \ in DPDC-C's DPDC|CX>MULTI-DEBIT -- (if wipe-mode (CAP_Owner id son) ...) -- and this \
            \ entrypoint passes wipe-mode TRUE, so the authority is the COLLECTION OWNER, derived as \
            \ (UR_OwnerKonto id son) and naming no actor. \
            \ \
            \ <account> became <executee>: it is wiped, not consulted. Its twin C_BurnSFT/C_BurnNFT \
            \ has the SAME signature and passes wipe-mode FALSE, which makes that same parameter the \
            \ EXECUTOR. Identical shapes, opposite roles, decided by a boolean two modules away. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id true)
        (with-capability (DPDC-MNG|C>WIPE-SFT-NONCE-PARTIALLY executee id nonce amount)
            ;;Burn Semifungible and Update Supplies
            (XI_DecreaseClassZeroSemiFungibles executee id [nonce] [amount] true)
            ;;Costs 1 IGNIS for Partial Nonce Wipe Event
            (URCi_WipeSlim id)
        )
    )
    ;;  [NFT]
    (defun C_BurnNFT:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string nonce:integer)
        @doc "Burns an NFT from the executor's own account. \
            \ \
            \ Executor: PROVEN DIRECTLY. The old <account> WAS the actor -- the debit chain bottoms \
            \ out in DPDC-C's DPDC|CX>MULTI-DEBIT, whose authority is \
            \ (if wipe-mode (CAP_Owner id son) (CAP_EnforceAccountOwnership account)), and this \
            \ entrypoint passes wipe-mode FALSE. So the account signs for itself. A RENAME. \
            \ \
            \ ITS WIPE TWIN HAS THE SAME SIGNATURE AND THE OPPOSITE ACTOR. C_WipeSlim takes exactly \
            \ these parameters and passes wipe-mode TRUE, which selects CAP_Owner -- so there the \
            \ account is the EXECUTEE and the collection owner is the executor. The discriminator \
            \ is a boolean two modules away. (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-MNG|C>BURN-NFT executor id nonce)
            ;; #79: TWO latent bugs here, never triggered because DPNF|C_Burn had no test coverage:
            ;;  (1) called via ref-DPDC-C:: but XI_DecreaseClassZeroNonFungibles is a LOCAL XI_ of
            ;;      DPDC-MNG (defined above) — must be a local call;
            ;;  (2) args were (id executor …) but the signature is (executor id nonces wipe-mode), so
            ;;      executor/id were swapped → the composed IZ-CLASS-ZERO cap check used the executor
            ;;      as the collection id and failed. Correct order is executor first, then id.
            (XI_DecreaseClassZeroNonFungibles executor id [nonce] false)
            (URCi_BurnNFT id)
        )
    )
    ;;  [SFT+NFT]
    (defun C_WipeNonce:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool nonce:integer)
        @doc "Totally wipes one nonce from the executee. \
            \ \
            \ HANDOFF 4g. Nothing in THIS module proves any account: the capability chain runs only \
            \ STATE checks (UEV_AccountFreezeState, UEV_CanWipeON, supply bounds). Authority lives \
            \ in DPDC-C's DPDC|CX>MULTI-DEBIT -- (if wipe-mode (CAP_Owner id son) ...) -- and this \
            \ entrypoint passes wipe-mode TRUE, so the authority is the COLLECTION OWNER, derived as \
            \ (UR_OwnerKonto id son) and naming no actor. \
            \ \
            \ <account> became <executee>: it is wiped, not consulted. Its twin C_BurnSFT/C_BurnNFT \
            \ has the SAME signature and passes wipe-mode FALSE, which makes that same parameter the \
            \ EXECUTOR. Identical shapes, opposite roles, decided by a boolean two modules away. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (if son
                (let
                    (
                        (amount:integer (ref-DPDC::UR_AccountNonceSupply executee id true nonce))
                    )
                    (with-capability (DPDC-MNG|C>WIPE-SFT-NONCE-TOTALLY executee id nonce amount)
                        (XI_DecreaseClassZeroSemiFungibles executee id [nonce] [amount] true)
                        (URCi_WipeNonce id son)
                    )
                )
                (with-capability (DPDC-MNG|C>WIPE-NFT-NONCE executee id nonce)
                    (XI_DecreaseClassZeroNonFungibles executee id [nonce] true)
                    (URCi_WipeNonce id son)
                )
            )
        )
    )
    ;;
    ;;  [DEBIT-MULTIPLE]
    ;;  [SFT+NFT]
    (defun CC_WipeHeavy:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool)
        @doc "Wipes every viable nonce from the executee (heavy scan). \
            \ \
            \ HANDOFF 4g. Nothing in THIS module proves any account: the capability chain runs only \
            \ STATE checks (UEV_AccountFreezeState, UEV_CanWipeON, supply bounds). Authority lives \
            \ in DPDC-C's DPDC|CX>MULTI-DEBIT -- (if wipe-mode (CAP_Owner id son) ...) -- and this \
            \ entrypoint passes wipe-mode TRUE, so the authority is the COLLECTION OWNER, derived as \
            \ (UR_OwnerKonto id son) and naming no actor. \
            \ \
            \ <account> became <executee>: it is wiped, not consulted. Its twin C_BurnSFT/C_BurnNFT \
            \ has the SAME signature and passes wipe-mode FALSE, which makes that same parameter the \
            \ EXECUTOR. Identical shapes, opposite roles, decided by a boolean two modules away. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (C_WipePure patron executor executee id son (URHC_WipePure executee id son))
    )
    (defun C_WipePure:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool removable-nonces-obj:object{DpdcManagementV4.RemovableNonces})
        @doc "Wipes a pre-computed removable-nonce set from the executee. \
            \ \
            \ HANDOFF 4g. Nothing in THIS module proves any account: the capability chain runs only \
            \ STATE checks (UEV_AccountFreezeState, UEV_CanWipeON, supply bounds). Authority lives \
            \ in DPDC-C's DPDC|CX>MULTI-DEBIT -- (if wipe-mode (CAP_Owner id son) ...) -- and this \
            \ entrypoint passes wipe-mode TRUE, so the authority is the COLLECTION OWNER, derived as \
            \ (UR_OwnerKonto id son) and naming no actor. \
            \ \
            \ <account> became <executee>: it is wiped, not consulted. Its twin C_BurnSFT/C_BurnNFT \
            \ has the SAME signature and passes wipe-mode FALSE, which makes that same parameter the \
            \ EXECUTOR. Identical shapes, opposite roles, decided by a boolean two modules away. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (let
            (
                (viable-nonces:[integer] (at "r-nonces" removable-nonces-obj))
                (viable-amounts:[integer] (at "r-amounts" removable-nonces-obj))
            )
            (if son
                (with-capability (DPDC-MNG|C>WIPE-SFT-NONCES executee id viable-nonces)
                    ;;Burn SemiFungible and Update Nonce Supplies
                    (XI_DecreaseClassZeroSemiFungibles executee id viable-nonces viable-amounts true)
                )
                (with-capability (DPDC-MNG|C>WIPE-NFT-NONCES executee id viable-nonces)
                    ;;Burn NonFungible
                    (XI_DecreaseClassZeroNonFungibles executee id viable-nonces true)
                )
            )
            ;;Costs 2 IGNIS per Nonce Wiped
            (URCi_WipeCumulator id son removable-nonces-obj)
        )
    )
    (defun C_WipeClean:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool nonces:[integer])
        @doc "Wipes the named nonces from the executee. \
            \ \
            \ HANDOFF 4g. Nothing in THIS module proves any account: the capability chain runs only \
            \ STATE checks (UEV_AccountFreezeState, UEV_CanWipeON, supply bounds). Authority lives \
            \ in DPDC-C's DPDC|CX>MULTI-DEBIT -- (if wipe-mode (CAP_Owner id son) ...) -- and this \
            \ entrypoint passes wipe-mode TRUE, so the authority is the COLLECTION OWNER, derived as \
            \ (UR_OwnerKonto id son) and naming no actor. \
            \ \
            \ <account> became <executee>: it is wiped, not consulted. Its twin C_BurnSFT/C_BurnNFT \
            \ has the SAME signature and passes wipe-mode FALSE, which makes that same parameter the \
            \ EXECUTOR. Identical shapes, opposite roles, decided by a boolean two modules away. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (C_WipePure patron executor executee id son
                (UDC_RemovableNonces
                    nonces
                    (ref-DPDC::UR_AccountNoncesSupplies executee id son nonces)
                )
            )
        )
    )
    (defun C_WipeDirty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool nonces:[integer])
        @doc "Wipes the viable subset of the named nonces from the executee. \
            \ \
            \ HANDOFF 4g. Nothing in THIS module proves any account: the capability chain runs only \
            \ STATE checks (UEV_AccountFreezeState, UEV_CanWipeON, supply bounds). Authority lives \
            \ in DPDC-C's DPDC|CX>MULTI-DEBIT -- (if wipe-mode (CAP_Owner id son) ...) -- and this \
            \ entrypoint passes wipe-mode TRUE, so the authority is the COLLECTION OWNER, derived as \
            \ (UR_OwnerKonto id son) and naming no actor. \
            \ \
            \ <account> became <executee>: it is wiped, not consulted. Its twin C_BurnSFT/C_BurnNFT \
            \ has the SAME signature and passes wipe-mode FALSE, which makes that same parameter the \
            \ EXECUTOR. Identical shapes, opposite roles, decided by a boolean two modules away. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (C_WipePure patron executor executee id son (URC_FilterAccountViableNonces executee id son nonces))
    )
    (defun Cp_WipeSlice:object{IgnisCollectorV4.OutputCumulator}
        (account:string id:string son:bool removable-nonces-obj:object{DpdcManagementV4.RemovableNonces})
        @doc "Hydra parallel wipe slice: wipes exactly ONE <URHC_BuildWipeSlicePlan> slice of \
            \ <account>'s <id> nonces (SFT if <son>, else NFT). Order-independent and retryable: \
            \ slices are disjoint by construction, the frozen target account cannot move nonces \
            \ mid-campaign, and a replayed/duplicate slice REVERTS (a wiped nonce's account \
            \ supply is 0, failing the 0 < amount enforce in REMOVE-CLASS-ZERO-NONCES) — no job \
            \ state, the live table is the completion ledger. Same authority chain as \
            \ <C_WipePure>: collection owner via wipe-mode debit, can-wipe ON, target frozen, \
            \ escrow split-data guard intact. True Cp_ — no heavy read anywhere in its tree \
            \ (SFT amounts are re-read LIVE inside the cap; a stale plan cannot over-wipe)."
        (P|UEV_IMC)
        (let
            (
                (viable-nonces:[integer] (at "r-nonces" removable-nonces-obj))
                (viable-amounts:[integer] (at "r-amounts" removable-nonces-obj))
            )
            (if son
                (with-capability (DPDC-MNG|C>WIPE-SFT-NONCES account id viable-nonces)
                    ;;Burn SemiFungible and Update Nonce Supplies
                    (XI_DecreaseClassZeroSemiFungibles account id viable-nonces viable-amounts true)
                )
                (with-capability (DPDC-MNG|C>WIPE-NFT-NONCES account id viable-nonces)
                    ;;Burn NonFungible
                    (XI_DecreaseClassZeroNonFungibles account id viable-nonces true)
                )
            )
            ;;Costs 2 IGNIS per Nonce Wiped
            (URCi_WipeCumulator id son removable-nonces-obj)
        )
    )

)

(create-table P|T)
(create-table P|MT)