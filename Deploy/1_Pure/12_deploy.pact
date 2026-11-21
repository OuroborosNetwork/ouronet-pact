;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 12 of 26
;; This is STEP 12 of 27 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-11 must have run first, including the init steps between deploys.
;; 5 source file(s), 276,106 gas measured in the REPL gas model, 258,291 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/03_DPDC-C.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/04_DPDC-I.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/05_DPDC-R.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/06_DPDC-MNG.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/07_DPDC-T.pact
;;
;; TOTAL: 3 interface(s), 5 module(s), 10 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/03_DPDC-C.pact
;;      module     DPDC-C
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/04_DPDC-I.pact
;;      interface  DpdcIssueV4
;;      module     DPDC-I
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/05_DPDC-R.pact
;;      interface  DpdcRolesV3
;;      module     DPDC-R
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/06_DPDC-MNG.pact
;;      module     DPDC-MNG
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/07_DPDC-T.pact
;;      interface  DpdcTransferV3
;;      module     DPDC-T
;;      table      P|T
;;      table      P|MT
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/03_DPDC-C.pact ==========
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_02/0_Interfaces/02_Core.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; DpdcCreateV3: already deployed and unchanged -- see LIVE_INTERFACES

;;
(module DPDC-C GOV
    @doc "DPDC-C is the collectables create/credit/debit engine, implementing DpdcCreateV2 \
        \ and OuronetPolicyV2. It registers new nonces on a collection \
        \ (C_CreateNewNonce/C_CreateNewNonces) and provides the XE_/XB_ credit and debit \
        \ primitives for native and fragment (negative, /1000) nonces across SFT and NFT, \
        \ single/multi/hybrid, with a capability-dispatch matrix that selects the right \
        \ guard per nonce/amount shape. Supply writes go through DPDC and NFT-holder \
        \ updates; it returns IGNIS OutputCumulators for billing."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements DpdcCreateV3)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DPDC-C                             (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-C_ADMIN)))
    (defcap GOV|DPDC-C_ADMIN ()                         (enforce-guard GOV|MD_DPDC-C))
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
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    ;;{P4}  capabilities
    (defcap P|DPDC-C|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-C|CALLER))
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
        (with-capability (GOV|DPDC-C_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPDC-C_ADMIN)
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
        (with-capability (GOV|DPDC-C_ADMIN)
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
        (with-capability (GOV|DPDC-C_ADMIN)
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
                (mg:guard (create-capability-guard (P|DPDC-C|CALLER)))
            )
            (ref-P|DPDC::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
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
    ;;{C3}  Composed
    ;;Register Nonces
    (defcap DPDC-C|C>REGISTER-SINGLE-NONCE
        (executor:string id:string son:bool amount:integer ind:object{DpdcUdcV2.DPDC|NonceData} sft-set-mode:bool)
        @event
        (compose-capability (DPDC-C|C>REGISTER-NONCES executor id son [amount] [ind] sft-set-mode))
    )
    (defcap DPDC-C|C>REGISTER-MULTIPLE-NONCES
        (executor:string id:string son:bool amounts:[integer] input-nonce-datas:[object{DpdcUdcV2.DPDC|NonceData}])
        @event
        (let
            (
                (l1:integer (length amounts))
            )
            (enforce (> l1 1) "Invalid Input variable length for a Multi Nonce Creation Capability")
            (compose-capability (DPDC-C|C>REGISTER-NONCES executor id son amounts input-nonce-datas false))
        )
    )
    (defun UEV_ExecutorIsCreateRole (executor:string id:string son:bool)
        @doc "BINDS <executor> to the collectable's CREATE-ROLE account, (UR_Verum5 id son). \
            \ \
            \ WHY THIS IS UNCONDITIONAL WHILE THE OWNERSHIP ENFORCE BESIDE IT IS NOT. \
            \ DPDC-C|C>REGISTER-NONCES runs CAP_EnforceAccountOwnership on that same derived \
            \ account only when NOT (son=false AND sft-set-mode) -- the bypass exists for \
            \ 08_DPDC-S's NFT-set path, where a nonce is spawned as an internal consequence of \
            \ an action DPDC-S has already authorised, and demanding the role holder's SIGNATURE \
            \ there would be wrong: the module is acting, not the role holder. \
            \ \
            \ A BINDER IS AN EQUALITY CHECK, NOT A SIGNATURE CHECK. Running it on both branches \
            \ therefore adds no authority requirement whatsoever -- it demands only that the \
            \ caller NAME the account the operation is really attributed to, which the internal \
            \ caller can compute as easily as this function can. So attribution becomes total \
            \ while the deliberate signature bypass is left exactly as it was. \
            \ \
            \ Mirroring the condition instead would have left the executor DECORATIVE on the \
            \ internal path -- a name nobody checks, which the canon rates worse than absent. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (enforce (= executor (ref-DPDC::UR_Verum5 id son))
                "Executor is not the Collectable Create-Role account")
        )
    )
    (defcap DPDC-C|C>REGISTER-NONCES
        (executor:string id:string son:bool amounts:[integer] input-nonce-datas:[object{DpdcUdcV2.DPDC|NonceData}] sft-set-mode:bool)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC:module{DpdcV3} DPDC)
                ;;
                (l1:integer (length amounts))
                (l2:integer (length input-nonce-datas))
                (msg:string
                    (if (= l1 1)
                        "a single Nonce"
                        "multiple Nonces"
                    )
                )
                (r-nft-create-account:string (ref-DPDC::UR_Verum5 id son))
            )
            (enforce (= l1 l2) (format "Incompatible Input Data for Registering {}" [msg]))
            ;;THE EQUITY NONCE SET IS SEALED AT ISSUANCE. 2026-11-07.
            ;;
            ;;An `E|` collection is a tokenised company: nonce 1 is the barebone share and nonces
            ;;2-8 are the seven PERCENTAGE tiers (0.1 promille .. 1%). The tier table `EQUITY.S`
            ;;has exactly seven entries, so a ninth nonce has no tier, no share-equivalent, and is
            ;;invisible to `UR_TierSupplies` and therefore to the 50% packaging cap -- while still
            ;;being a transferable unit inside a share register that a buyer cannot tell from a
            ;;real tier.
            ;;
            ;;MEASURED, NOT ASSUMED. `TS02-C1::DPSF|C_IssueCompany`'s @doc has always claimed
            ;;"Only 8 Elements can exist in this Collection, and no more can be added". Nothing
            ;;enforced it. `REPL/_probe_equity_nonce_lock.repl` drove the real call and got
            ;;`nonces-used` 8 -> 9 with a success string. The claim was prose.
            ;;
            ;;WHY `nonces-used = 0` IS THE DISCRIMINATOR rather than a role or a flag. EQUITY
            ;;populates all eight in ONE call, from `C_IssueShareholderCollection`, while the
            ;;collection still reports zero nonces used. So this admits the issuing transaction
            ;;and refuses every later one -- for EVERY caller, the DPDC smart account included.
            ;;A role can be moved and a flag can be argued about; a closed door cannot.
            (if (UC_IzEquityCollectionId id)
                (enforce
                    (= (ref-DPDC::UR_NoncesUsed id son) 0)
                    (format
                        "{} is an EQUITY collection: its eight elements are sealed at issuance and no further nonce can be created"
                        [id]))
                true
            )
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (amount:integer (at idx amounts))
                            (input-nonce-data:object{DpdcUdcV2.DPDC|NonceData} (at idx input-nonce-datas))
                        )
                        (UEV_NonceDataForCreation input-nonce-data)
                        ;;Amount enforcement
                        (if son
                            (if sft-set-mode
                                ;;UNREACHABLE -- needs son=TRUE *and* sft-set-mode=TRUE, a combination
                                ;;no caller passes: the only sft-set-mode=TRUE site is the NFT set path
                                ;;(08_DPDC-S.pact:1345), where son is FALSE. And the SFT set path does
                                ;;not come through here at all -- C_MakeSemiFungibleSet credits an
                                ;;already-existing set nonce via XB_CreditSFT-Nonce rather than creating
                                ;;one, so the case this guard names is handled by another function.
                                ;;Proof in REPL/modules/DPDC.repl, the note after <<DPDC-G15>>.
                                (enforce (= amount 0) (format "When Defining an SFT Set, {} must be equal to 0" [amount]))
                                (enforce (>= amount 0) (format "For an SFT Collectable the {} must be greater or equal to 0" [amount]))
                            )
                            ;;UNREACHABLE -- needs son=FALSE with amount != 1, and both son=FALSE
                            ;;callers pass the LITERAL 1 (TS02-C2.pact:397 and 08_DPDC-S.pact:1345).
                            ;;Proof in REPL/modules/DPDC.repl, the note after <<DPDC-G15>>.
                            (enforce (= amount 1) (format "For an NFT Collectable the {} must be equal to 1" [amount]))
                        )
                    )
                )
                (enumerate 0 (- l2 1))
            )
            ;;ATTRIBUTION runs on BOTH branches; the SIGNATURE check keeps its bypass. See
            ;;UEV_ExecutorIsCreateRole's @doc -- an equality check adds no authority requirement,
            ;;so making it total costs the internal NFT-set path nothing and stops the executor
            ;;being decorative on exactly the branch where nothing else looks at it.
            (UEV_ExecutorIsCreateRole executor id son)
            (if (not (and (not son) sft-set-mode))
                (ref-DALOS::CAP_EnforceAccountOwnership r-nft-create-account)                    
                true
            )
            (compose-capability (P|DPDC-C|CALLER))
        )
    )
    ;;Single-Credit
    (defcap DPSF|C>CREDIT-FRAGMENT-NONCE (id:string nonce:integer)
        (compose-capability (DPDC-C|C>SINGLE-CREDIT id true nonce true))
    )
    (defcap DPNF|C>CREDIT-FRAGMENT-NONCE (id:string nonce:integer amount:integer)
        (UEV_FragmentCreditAmount amount)
        (compose-capability (DPDC-C|C>SINGLE-CREDIT id false nonce true))
    )
    (defcap DPSF|C>CREDIT-NONCE (id:string nonce:integer)
        (compose-capability (DPDC-C|C>SINGLE-CREDIT id true nonce false))
    )
    (defcap DPNF|C>CREDIT-NONCE (id:string nonce:integer amount:integer)
        (enforce (= amount 1) "Credit amount is must be 1 for NFTs")
        (compose-capability (DPDC-C|C>SINGLE-CREDIT id false nonce false))
    )
    (defcap DPDC-C|C>SINGLE-CREDIT (id:string son:bool nonce:integer fragments-or-native:bool)
        (UEV_NonceType nonce fragments-or-native)
        (compose-capability (P|DPDC-C|CALLER))
    )
    ;;
    ;;Multi-Credit
    (defcap DPSF|C>CREDIT-FRAGMENT-NONCES (id:string nonces:[integer] amounts:[integer])
        (compose-capability (DPDC-C|C>MULTI-CREDIT id true nonces amounts true))
    )
    (defcap DPNF|C>CREDIT-FRAGMENT-NONCES (id:string nonces:[integer] amounts:[integer])
        (map (lambda (a:integer) (UEV_FragmentCreditAmount a)) amounts)
        (compose-capability (DPDC-C|C>MULTI-CREDIT id false nonces amounts true))
    )
    (defcap DPSF|C>CREDIT-NONCES (id:string nonces:[integer] amounts:[integer])
        (compose-capability (DPDC-C|C>MULTI-CREDIT id true nonces amounts false))
    )
    (defcap DPNF|C>CREDIT-NONCES (id:string nonces:[integer] amounts:[integer])
        (compose-capability (DPDC-C|C>MULTI-CREDIT id false nonces amounts false))
        (enforce (= amounts (make-list (length amounts) 1)) "Invalid Amounts for NFT Crediting")
    )
    (defcap DPDC-C|C>MULTI-CREDIT (id:string son:bool nonces:[integer] amounts:[integer] fragments-or-native:bool)
        (UEV_NonceTypeMapper nonces fragments-or-native)
        (compose-capability (DPDC-C|CX>MULTI-CREDIT id son nonces amounts))
    )
    ;;
    ;;Hybrid Multi Credit
    (defcap DPSF|C>CREDIT-HYBRID-NONCES (id:string nonces:[integer] amounts:[integer])
        (compose-capability (DPDC|C>HYBRID-MULTI-CREDIT id true nonces amounts))
    )
    (defcap DPNF|C>CREDIT-HYBRID-NONCES (id:string nonces:[integer] amounts:[integer])
        ;; DPDC Audit #24M: only the fragment (negative) legs carry a real, amount-driven credit —
        ;; the native (positive) legs are unaffected by <amounts> here (XI_MappedUpdateOwnerNFT hardcodes
        ;; native NFT supply to 1 regardless of the input value), so only the fragment legs need the
        ;; positive-multiple-of-1000 check.
        (map
            (lambda
                (idx:integer)
                (if (< (at idx nonces) 0)
                    (UEV_FragmentCreditAmount (at idx amounts))
                    true
                )
            )
            (enumerate 0 (- (length nonces) 1))
        )
        (compose-capability (DPDC|C>HYBRID-MULTI-CREDIT id false nonces amounts))
    )
    (defcap DPDC|C>HYBRID-MULTI-CREDIT (id:string son:bool nonces:[integer] amounts:[integer])
        (UEV_HybridNonces nonces)
        (compose-capability (DPDC-C|CX>MULTI-CREDIT id son nonces amounts))
    )
    (defcap DPDC-C|CX>MULTI-CREDIT (id:string son:bool nonces:[integer] amounts:[integer])
        (let
            (
                (l1:integer (length nonces))
                (l2:integer (length amounts))
            )
            (enforce (= l1 l2) (format "Nonces {} are incompatible with {} Amounts for Crediting" [nonces amounts]))
            (compose-capability (P|DPDC-C|CALLER))
        )
    )
    ;;
    ;;
    ;;Single Debit
    (defcap DPSF|C>DEBIT-FRAGMENT-NONCE (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (compose-capability (DPDC-C|C>SINGLE-DEBIT account id true nonce amount true wipe-mode))
    )
    (defcap DPNF|C>DEBIT-FRAGMENT-NONCE (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (compose-capability (DPDC-C|C>SINGLE-DEBIT account id false nonce amount true wipe-mode))
    )
    ;;
    (defcap DPSF|C>DEBIT-NONCE (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (compose-capability (DPDC-C|C>SINGLE-DEBIT account id true nonce amount false wipe-mode))
    )
    (defcap DPNF|C>DEBIT-NONCE (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (compose-capability (DPDC-C|C>SINGLE-DEBIT account id false nonce amount false wipe-mode))
    )
    (defcap DPDC-C|C>SINGLE-DEBIT 
        (account:string id:string son:bool nonce:integer amount:integer fragments-or-native:bool wipe-mode:bool)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (if wipe-mode
                (ref-DPDC::CAP_Owner id son)
                (ref-DALOS::CAP_EnforceAccountOwnership account)
            )
            (ref-DPDC::UEV_NonceQuantityInclusion account id son nonce amount)
            ;;
            (UEV_NonceType nonce fragments-or-native)
            ;;
            (compose-capability (P|DPDC-C|CALLER))
        )
    )
    ;;Multi-Debit
    (defcap DPSF|C>DEBIT-FRAGMENT-NONCES (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (compose-capability (DPDC|C>MULTI-DEBIT account id true nonces amounts true wipe-mode))
    )
    (defcap DPNF|C>DEBIT-FRAGMENT-NONCES (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (compose-capability (DPDC|C>MULTI-DEBIT account id false nonces amounts true wipe-mode))
    )
    (defcap DPSF|C>DEBIT-NONCES (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (compose-capability (DPDC|C>MULTI-DEBIT account id true nonces amounts false wipe-mode))
    )
    (defcap DPNF|C>DEBIT-NONCES (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (compose-capability (DPDC|C>MULTI-DEBIT account id false nonces amounts false wipe-mode))
    )
    (defcap DPDC|C>MULTI-DEBIT 
        (account:string id:string son:bool nonces:[integer] amounts:[integer] fragments-or-native:bool wipe-mode:bool)
        (UEV_NonceTypeMapper nonces fragments-or-native)
        (compose-capability (DPDC|CX>MULTI-DEBIT account id son nonces amounts wipe-mode))
        
    )
    ;;Hybrid Multi Debit
    (defcap DPSF|C>DEBIT-HYBRID-NONCES (account:string id:string nonces:[integer] amounts:[integer])
        (compose-capability (DPDC|CX>MULTI-DEBIT account id true nonces amounts false))
    )
    (defcap DPNF|C>DEBIT-HYBRID-NONCES (account:string id:string nonces:[integer] amounts:[integer])
        (compose-capability (DPDC|CX>MULTI-DEBIT account id false nonces amounts false))
    )
    (defcap DPDC|CX>MULTI-DEBIT 
        (account:string id:string son:bool nonces:[integer] amounts:[integer] wipe-mode:bool)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC:module{DpdcV3} DPDC)
                ;;
                (l1:integer (length nonces))
                (l2:integer (length amounts))
            )
            (enforce (= l1 l2) (format "Nonces {} and Amounts {} are invalid for Operation" [nonces amounts]))
            (if wipe-mode
                (ref-DPDC::CAP_Owner id son)
                (ref-DALOS::CAP_EnforceAccountOwnership account)
            )
            (ref-DPDC::UEV_NonceQuantityInclusionMapper account id son nonces amounts)
            (compose-capability (P|DPDC-C|CALLER))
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
    ;;{5.2}  Compute [UC]
    ;;
    (defun UC_AndTruths:bool (truths:[bool])
        (fold (and) true truths)
    )
    (defun UC_IzEquityCollectionId:bool (id:string)
        @doc "True when <id> names an EQUITY (shareholder) collection. \
            \ \
            \ A DELIBERATE SECOND HOME FOR THE `E|` RULE, and the duplication is forced rather \
            \ than careless. The canonical predicate is `EQUITY::URC_IzEquitySemiFungible`, and \
            \ its @doc rightly says a rule copied four times is a rule that will be changed in \
            \ three. But EQUITY is `11_EQUITY+.pact` and this is `03_DPDC-C.pact`: EQUITY deploys \
            \ LAST in the DPDC family precisely because it calls into this module, so a modref \
            \ the other way is a dependency cycle, not a style choice. \
            \ \
            \ The alternative was to host it in `02_DPDC` and publish it through `DpdcV3` -- a \
            \ bump that rebinds TWENTY-FOUR modules to centralise a two-token string compare. \
            \ This file already hand-writes the same test for pricing (URCi_RegisterCollectables \
            \ Price's Elite discount), so the copy count does not change by adding this. \
            \ \
            \ IF THE PREFIX EVER MOVES, the sites are: here, EQUITY's own two, and DPDC-T's \
            \ royalty branch."
        (= (take 2 id) "E|")
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    (defun URCi_RegisterCollectablesPrice:decimal
        (id:string son:bool amounts:[integer])
        @doc "Single-source issue price for collectable creation: \
            \ smallest * sum(amounts), with a /1000 discount for a first Elite (E|) \
            \ SFT nonce (son & NoncesUsed = 0). Used by both the XI_RegisterCollectables \
            \ exec write and the INFO preview."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (nu:integer (ref-DPDC::UR_NoncesUsed id son))
                (s-amounts:integer (fold (+) 0 amounts))
                (smallest:decimal (ref-IGNIS::UC_IgnisLeg "tier-smallest"))
                (ft:string (take 2 id))
                (raw-price:decimal (* smallest (dec s-amounts)))
            )
            (if (fold (and) true [(= ft "E|") son (= nu 0)])
                (/ raw-price 1000.0)
                raw-price
            )
        )
    )
    (defun URCi_CreateNewNonces:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool amounts:[integer])
        @doc "Cost preview for C_CreateNewNonce/C_CreateNewNonces: issue construct \
            \ priced via URCi_RegisterCollectablesPrice on the owner-konto payer, \
            \ empty output list (created collectable names are exec-only write products)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (URCi_RegisterCollectablesPrice id son amounts)
                (ref-DPDC::UR_OwnerKonto id son)
                (ref-IGNIS::URC_IsVirtualGasZero)
                []
            )
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    (defun UEV_NonceDataForCreation (ind:object{DpdcUdcV2.DPDC|NonceData})
        @doc "Validates the ind for creation of new nonce"
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (ref-DPDC:module{DpdcV3} DPDC)
                ;;
                (empty-data-dc:object{DpdcUdcV2.DPDC|NonceData}
                    (ref-DPDC-UDC::UDC_ZeroNonceData)
                )
                (royalty:decimal (at "royalty" ind))
                (ignis:decimal (at "ignis" ind))
            )
            (enforce (!= empty-data-dc ind) "Incorrect Fragmentation Data")
            (ref-DPDC::UEV_Royalty royalty)     ;; Royalty can be set at -1.0 enabling Volumetric Royalty Fee.
            (ref-DPDC::UEV_IgnisRoyalty ignis)
            ;; DPDC Audit #12Hb — bound the previously-unvalidated free-text/metadata fields.
            (ref-DPDC::UEV_Name (at "name" ind))
            (ref-DPDC::UEV_Description (at "description" ind))
            (ref-DPDC::UEV_MetaDataBag (at "meta-data" (at "meta-data" ind)))
            (ref-DPDC::UEV_AssetType (at "asset-type" ind))
            (ref-DPDC::UEV_UriData (at "uri-primary" ind))
            (ref-DPDC::UEV_UriData (at "uri-secondary" ind))
            (ref-DPDC::UEV_UriData (at "uri-tertiary" ind))
        )
    )
    ;;
    (defun UEV_NonceType (nonce:integer fragments-or-native:bool)
        (if fragments-or-native
            (enforce (< nonce 0) "Only Negative Nonces Allowed for Operation")
            (enforce (> nonce 0) "Only Positive Nonces Allowed for Operation")
        )
    )
    ;;
    (defun UEV_NonceTypeMapper (nonces:[integer] fragments-or-native:bool)
        (map
            (lambda
                (idx:integer)
                (UEV_NonceType (at idx nonces) fragments-or-native)
            )
            (enumerate 0 (- (length nonces) 1))
        )
    )
    (defun UEV_HybridNonces:object{OuronetIntegersV2.SplitIntegers} (nonces:[integer])
        (let
            (
                (ref-U|INT:module{OuronetIntegersV2} U|INT)
                ;;
                (split-nonces:object{OuronetIntegersV2.SplitIntegers} (ref-U|INT::UC_SplitIntegerList nonces))
                (negative-nonces:[integer] (at "negative" split-nonces))
                (positive-nonces:[integer] (at "positive" split-nonces))
                (l3:integer (length negative-nonces))
                (l4:integer (length positive-nonces))
            )
            (enforce (and (!= l3 0) (!= l4 0)) (format "Nonces {} are invalid Hybrid Nonces" [nonces]))
            split-nonces
        )
    )
    (defun UEV_Amount (amount:integer)
        @doc "Floor for every SFT/fragment credit or debit quantity. Zero is legal (nonce-creation \
            \ genesis supply, e.g. EQUITY's zero-initial-supply tier nonces) — negative is never legal, \
            \ it inverts the credit/debit direction in XIv_CreditOrDebitDPDC. See DPDC Audit #1C."
        (enforce (>= amount 0) "Amount cannot be negative")
    )
    (defun UEV_FragmentCreditAmount (amount:integer)
        @doc "An NFT itself is always quantity 1, but its fragments exist in units of 1000 per whole \
            \ NFT (see DPDC-F::C_MakeFragments' <f-amount = 1000 * amount>) — every NFT fragment \
            \ credit amount must be a positive multiple of 1000. Today's only caller (C_MakeFragments) \
            \ can only ever produce exactly 1000 (forced by the upstream native amount=1 rule), so this \
            \ is a defense-in-depth backstop, not a live-exploit fix. See DPDC Audit #24M."
        (enforce
            (and (> amount 0) (= (mod amount 1000) 0))
            (format "NFT fragment credit amount of {} must be a positive multiple of 1000" [amount])
        )
    )
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;T3x20
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPSF|C>CREDIT-FRAGMENT-NONCE
    (defun XE_CreditSFT-FragmentNonce (account:string id:string nonce:integer amount:integer)
        (P|UEV_IMC)
        (with-capability (DPSF|C>CREDIT-FRAGMENT-NONCE id nonce)
            (XI_CreditSFT account id [nonce] [amount])
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPNF|C>CREDIT-FRAGMENT-NONCE
    (defun XE_CreditNFT-FragmentNonce (account:string id:string nonce:integer amount:integer)
        (P|UEV_IMC)
        (with-capability (DPNF|C>CREDIT-FRAGMENT-NONCE id nonce amount)
            (XI_CreditNFT account id [nonce] [amount])
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPSF|C>DEBIT-FRAGMENT-NONCE
    (defun XE_DebitSFT-FragmentNonce (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPSF|C>DEBIT-FRAGMENT-NONCE account id nonce amount wipe-mode)
            (XI_DebitSFT account id [nonce] [amount] wipe-mode)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPNF|C>DEBIT-FRAGMENT-NONCE
    (defun XE_DebitNFT-FragmentNonce (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPNF|C>DEBIT-FRAGMENT-NONCE account id nonce amount wipe-mode)
            (XI_DebitNFT account id [nonce] [amount] wipe-mode)
        )
    )
    ;;
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPSF|C>CREDIT-NONCE
    (defun XB_CreditSFT-Nonce (account:string id:string nonce:integer amount:integer)
        (P|UEV_IMC)
        (with-capability (DPSF|C>CREDIT-NONCE id nonce)
            (XI_CreditSFT account id [nonce] [amount])
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPNF|C>CREDIT-NONCE
    (defun XB_CreditNFT-Nonce (account:string id:string nonce:integer amount:integer)
        (P|UEV_IMC)
        (with-capability (DPNF|C>CREDIT-NONCE id nonce amount)
            (XI_CreditNFT account id [nonce] [amount])
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPSF|C>DEBIT-NONCE
    (defun XE_DebitSFT-Nonce (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPSF|C>DEBIT-NONCE account id nonce amount wipe-mode)
            (XI_DebitSFT account id [nonce] [amount] wipe-mode)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPNF|C>DEBIT-NONCE
    (defun XE_DebitNFT-Nonce (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPNF|C>DEBIT-NONCE account id nonce amount wipe-mode)
            (XI_DebitNFT account id [nonce] [amount] wipe-mode)
        )
    )
    ;;
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPSF|C>CREDIT-FRAGMENT-NONCES
    (defun XE_CreditSFT-FragmentNonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPSF|C>CREDIT-FRAGMENT-NONCES id nonces amounts)
            (XI_CreditSFT account id nonces amounts)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPNF|C>CREDIT-FRAGMENT-NONCES
    (defun XE_CreditNFT-FragmentNonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPNF|C>CREDIT-FRAGMENT-NONCES id nonces amounts)
            (XI_CreditNFT account id nonces amounts)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPSF|C>DEBIT-FRAGMENT-NONCES
    (defun XE_DebitSFT-FragmentNonces (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPSF|C>DEBIT-FRAGMENT-NONCES account id nonces amounts wipe-mode)
            (XI_DebitSFT account id nonces amounts wipe-mode)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPNF|C>DEBIT-FRAGMENT-NONCES
    (defun XE_DebitNFT-FragmentNonces (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPNF|C>DEBIT-FRAGMENT-NONCES account id nonces amounts wipe-mode)
            (XI_DebitNFT account id nonces amounts wipe-mode)
        )
    )
    ;;
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPSF|C>CREDIT-NONCES
    (defun XB_CreditSFT-Nonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPSF|C>CREDIT-NONCES id nonces amounts)
            (XI_CreditSFT account id nonces amounts)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPNF|C>CREDIT-NONCES
    (defun XB_CreditNFT-Nonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPNF|C>CREDIT-NONCES id nonces amounts)
            (XI_CreditNFT account id nonces amounts)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPSF|C>DEBIT-NONCES
    (defun XE_DebitSFT-Nonces (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPSF|C>DEBIT-NONCES account id nonces amounts wipe-mode)
            (XI_DebitSFT account id nonces amounts wipe-mode)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPNF|C>DEBIT-NONCES
    (defun XE_DebitNFT-Nonces (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPNF|C>DEBIT-NONCES account id nonces amounts wipe-mode)
            (XI_DebitNFT account id nonces amounts wipe-mode)
        )
    )
    ;;
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPSF|C>CREDIT-HYBRID-NONCES
    (defun XE_CreditSFT-HybridNonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPSF|C>CREDIT-HYBRID-NONCES id nonces amounts)
            (XI_CreditSFT account id nonces amounts)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPNF|C>CREDIT-HYBRID-NONCES
    (defun XE_CreditNFT-HybridNonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPNF|C>CREDIT-HYBRID-NONCES id nonces amounts)
            (XI_CreditNFT account id nonces amounts)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPSF|C>DEBIT-HYBRID-NONCES
    (defun XE_DebitSFT-HybridNonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPSF|C>DEBIT-HYBRID-NONCES account id nonces amounts)
            (XI_DebitSFT account id nonces amounts false)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          DPNF|C>DEBIT-HYBRID-NONCES
    (defun XE_DebitNFT-HybridNonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPNF|C>DEBIT-HYBRID-NONCES account id nonces amounts)
            (XI_DebitNFT account id nonces amounts false)
        )
    )
    ;;
    ;;T2x4
    ;;Protection: Class 1 — Innate protection offered by XI_CreditCollectables
    (defun XI_CreditSFT (account:string id:string nonces:[integer] amounts:[integer])
        (XI_CreditCollectables account id true nonces amounts)
    )
    ;;Protection: Class 1 — Innate protection offered by XI_CreditCollectables
    (defun XI_CreditNFT (account:string id:string nonces:[integer] amounts:[integer])
        (XI_CreditCollectables account id false nonces amounts)
    )
    ;;
    ;;Protection: Class 1 — Innate protection offered by XI_DebitCollectables
    (defun XI_DebitSFT (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (XI_DebitCollectables account id true nonces amounts wipe-mode)
    )
    ;;Protection: Class 1 — Innate protection offered by XI_DebitCollectables
    (defun XI_DebitNFT (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (XI_DebitCollectables account id false nonces amounts wipe-mode)
    )
    ;;T1x2
    ;;Protection: Class 1 — Innate protection offered by XI_CreditOrDebitCollectables
    (defun XI_CreditCollectables (account:string id:string son:bool nonces:[integer] amounts:[integer])
        (XI_CreditOrDebitCollectables account id son nonces amounts true false)
    )
    ;;Protection: Class 1 — Innate protection offered by XI_CreditOrDebitCollectables
    (defun XI_DebitCollectables (account:string id:string son:bool nonces:[integer] amounts:[integer] wipe-mode:bool)
        (XI_CreditOrDebitCollectables account id son nonces amounts false wipe-mode)
    )
    ;;T0x1
    ;;Protection: Class 3 — Custom: DPNF|C>CREDIT-FRAGMENT-NONCE,
    ;;Protection:          DPNF|C>CREDIT-FRAGMENT-NONCES, DPNF|C>CREDIT-HYBRID-NONCES,
    ;;Protection:          DPNF|C>CREDIT-NONCE, DPNF|C>CREDIT-NONCES,
    ;;Protection:          DPNF|C>DEBIT-FRAGMENT-NONCE, DPNF|C>DEBIT-FRAGMENT-NONCES,
    ;;Protection:          DPNF|C>DEBIT-HYBRID-NONCES, DPNF|C>DEBIT-NONCE,
    ;;Protection:          DPNF|C>DEBIT-NONCES, DPSF|C>CREDIT-FRAGMENT-NONCE,
    ;;Protection:          DPSF|C>CREDIT-FRAGMENT-NONCES, DPSF|C>CREDIT-HYBRID-NONCES,
    ;;Protection:          DPSF|C>CREDIT-NONCE, DPSF|C>CREDIT-NONCES,
    ;;Protection:          DPSF|C>DEBIT-FRAGMENT-NONCE, DPSF|C>DEBIT-FRAGMENT-NONCES,
    ;;Protection:          DPSF|C>DEBIT-HYBRID-NONCES, DPSF|C>DEBIT-NONCE,
    ;;Protection:          DPSF|C>DEBIT-NONCES
    (defun XI_CreditOrDebitCollectables (account:string id:string son:bool nonces:[integer] amounts:[integer] cod:bool wipe-mode:bool)
        (let
            (
                (ref-U|INT:module{OuronetIntegersV2} U|INT)
                (ref-DPDC:module{DpdcV3} DPDC)
                ;;
                (split:object{OuronetIntegersV2.NonceSplitter} (ref-U|INT::UC_NonceSplitter nonces amounts))
                (negative-nonces:[integer] (at "negative-nonces" split))
                (positive-nonces:[integer] (at "positive-nonces" split))
                (negative-counterparts:[integer] (at "negative-counterparts" split))
                (positive-counterparts:[integer] (at "positive-counterparts" split))
                ;;
                (n0:integer (at 0 nonces))
                (a0:integer (at 0 amounts))
                (l1:integer (length nonces))
                (l2:integer (length amounts))
                (negatives:integer (length negative-nonces))
                (positives:integer (length positive-nonces))
                ;;
                (isg:bool (and (= l1 1) (= l2 1)))                  ;;iz-single
                (inn:bool (< n0 0))                                 ;;iz-nonce-negative
                (ong:bool (and (> negatives 0) (= positives 0)))    ;;only-negatives
                (onp:bool (and (> positives 0) (= negatives 0)))    ;;only-positives
            )
            (cond
                ;;SINGLE
                ;;Native Nonce
                ((UC_AndTruths [isg (not inn) cod son])                             (require-capability (DPSF|C>CREDIT-NONCE id n0)))
                ((UC_AndTruths [isg (not inn) cod (not son)])                       (require-capability (DPNF|C>CREDIT-NONCE id n0 a0)))
                ((UC_AndTruths [isg (not inn) (not cod) son])                       (require-capability (DPSF|C>DEBIT-NONCE account id n0 a0 wipe-mode)))
                ((UC_AndTruths [isg (not inn) (not cod) (not son)])                 (require-capability (DPNF|C>DEBIT-NONCE account id n0 a0 wipe-mode)))
                ;;Fragment Nonce
                ((UC_AndTruths [isg inn cod son])                                   (require-capability (DPSF|C>CREDIT-FRAGMENT-NONCE id n0)))
                ((UC_AndTruths [isg inn cod (not son)])                             (require-capability (DPNF|C>CREDIT-FRAGMENT-NONCE id n0 a0)))
                ((UC_AndTruths [isg inn (not cod) son])                             (require-capability (DPSF|C>DEBIT-FRAGMENT-NONCE account id n0 a0 wipe-mode)))
                ((UC_AndTruths [isg inn (not cod) (not son)])                       (require-capability (DPNF|C>DEBIT-FRAGMENT-NONCE account id n0 a0 wipe-mode)))
                ;;
                ;;MULTI
                ;;Native Nonces
                ((UC_AndTruths [(not isg) (not ong) onp cod son])                   (require-capability (DPSF|C>CREDIT-NONCES id nonces amounts)))
                ((UC_AndTruths [(not isg) (not ong) onp cod (not son)])             (require-capability (DPNF|C>CREDIT-NONCES id nonces amounts)))
                ((UC_AndTruths [(not isg) (not ong) onp (not cod) son])             (require-capability (DPSF|C>DEBIT-NONCES account id nonces amounts wipe-mode)))
                ((UC_AndTruths [(not isg) (not ong) onp (not cod) (not son)])       (require-capability (DPNF|C>DEBIT-NONCES account id nonces amounts wipe-mode)))
                ;;Fragment Nonces
                ((UC_AndTruths [(not isg) ong cod son])                             (require-capability (DPSF|C>CREDIT-FRAGMENT-NONCES id nonces amounts)))
                ((UC_AndTruths [(not isg) ong cod (not son)])                       (require-capability (DPNF|C>CREDIT-FRAGMENT-NONCES id nonces amounts)))
                ((UC_AndTruths [(not isg) ong (not cod) son])                       (require-capability (DPSF|C>DEBIT-FRAGMENT-NONCES account id nonces amounts wipe-mode)))
                ((UC_AndTruths [(not isg) ong (not cod) (not son)])                 (require-capability (DPNF|C>DEBIT-FRAGMENT-NONCES account id nonces amounts wipe-mode)))
                ;;Hybrid (Native and Fragment) Nonces
                ((UC_AndTruths [(not isg) (not ong) (not onp) cod son])             (require-capability (DPSF|C>CREDIT-HYBRID-NONCES id nonces amounts)))
                ((UC_AndTruths [(not isg) (not ong) (not onp) cod (not son)])       (require-capability (DPNF|C>CREDIT-HYBRID-NONCES id nonces amounts)))
                ((UC_AndTruths [(not isg) (not ong) (not onp) (not cod) son])       (require-capability (DPSF|C>DEBIT-HYBRID-NONCES account id nonces amounts)))
                ((UC_AndTruths [(not isg) (not ong) (not onp) (not cod) (not son)]) (require-capability (DPNF|C>DEBIT-HYBRID-NONCES account id nonces amounts)))
                ;; DPDC Audit #23M: fail closed, not open. The 16 branches above are exhaustive given
                ;; today's upstream invariants (UEV_NonceType/UEV_NonceTypeMapper) — this default only
                ;; fires if a future change weakens that guarantee, and it must hard-abort rather than
                ;; silently skip every require-capability check above and fall through to the write.
                ;;UNREACHABLE: an (enforce false) fail-closed DEFAULT. The 16 branches above are
                ;;exhaustive under UEV_NonceType / UEV_NonceTypeMapper, so no input reaches it --
                ;;which is the sanctioned failsafe shape (owner ruling, 2026-09-10: a default that
                ;;fires only if a branch is ever missed). Correct as written and not coverage.
                (enforce false (format "Unreachable nonce/amount shape for {} {}" [nonces amounts]))
            )
            (if cod
                (ref-DPDC::XE_DeployAccountWNE account id son)
                true
            )
            (if (and (> negatives 0) (= positives 0))
                ;; only negative nonces
                (XIv_MappedCreditOrDebitDPDC account id son negative-nonces negative-counterparts cod)
                (if (and (> positives 0) (= negatives 0))
                    ;;only positive nonces
                    (if son
                        ;;If SFT
                        (XIv_MappedCreditOrDebitDPDC account id son positive-nonces positive-counterparts cod)
                        ;;If NFT
                        (if cod
                            ;;If Credit
                            (XI_MappedUpdateOwnerNFT id positive-nonces account false)
                            ;;If Debit
                            (XI_MappedUpdateOwnerNFT id positive-nonces account true)
                        )
                    )
                    ;;positive and negative nonces
                    (do
                        (XIv_MappedCreditOrDebitDPDC account id son negative-nonces negative-counterparts cod)
                        (if son
                            (XIv_MappedCreditOrDebitDPDC account id son positive-nonces positive-counterparts cod)
                            (if cod
                                (XI_MappedUpdateOwnerNFT id positive-nonces account false)
                                (XI_MappedUpdateOwnerNFT id positive-nonces account true)
                            )
                        )
                    )
                )
            )
        )
    )
    ;;
    ;;Protection: Class 1 — Innate protection offered by XI_RegisterSingleNonce,
    ;;Protection:          XI_RegisterMultipleNonces, XB_CreditSFT-Nonce,
    ;;Protection:          XB_CreditNFT-Nonce, XB_CreditSFT-Nonces, XB_CreditNFT-Nonces
    (defun XI_RegisterCollectables:object{IgnisCollectorV4.OutputCumulator}
        (
            executor:string
            id:string son:bool nonce-classes:[integer] amounts:[integer]
            input-nonce-datas:[object{DpdcUdcV2.DPDC|NonceData}] sft-set-mode:bool
        )
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (owner:string (ref-DPDC::UR_OwnerKonto id son))
                ;;
                (l:integer (length amounts))
                (fnc:integer (at 0 nonce-classes))
                (isg:bool (= l 1))
                (output-account:string
                    (if (!= fnc 0)
                        (ref-DPDC::GOV|DPDC|SC_NAME)
                        (ref-DPDC::UR_Verum5 id son)
                    )
                )
                ;;
                ;;Compute Cumulator Parameters (price single-sourced via URCi)
                (price:decimal (URCi_RegisterCollectablesPrice id son amounts))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                ;;
                ;;Computing Nonces that will be generated
                (current-nonce:integer (ref-DPDC::UR_NoncesUsed id son))
                (nonces-to-be-created:[integer]
                    (take (- 0 l) (enumerate 0 (+ current-nonce l)))
                )
                (n0:integer (at 0 nonces-to-be-created))
                (a0:integer (at 0 amounts))
                ;;
                ;;Generating Collection Elements Names, by registering them
                (collectable-names:[string]
                    (if (= l 1)
                        [(XI_RegisterSingleNonce executor id son fnc (at 0 amounts) (at 0 input-nonce-datas) sft-set-mode)]
                        (XI_RegisterMultipleNonces executor id son nonce-classes amounts input-nonce-datas)
                    )
                )
            )
            ;;Credit Created Elements to <output-account>, which is either <creator-account> or <dpdc> account
            (cond
                ((UC_AndTruths [isg son ])              (XB_CreditSFT-Nonce output-account id n0 a0))
                ((UC_AndTruths [isg (not son)])         (XB_CreditNFT-Nonce output-account id n0 a0))
                ((UC_AndTruths [(not isg) son])         (XB_CreditSFT-Nonces output-account id nonces-to-be-created amounts))
                ((UC_AndTruths [(not isg) (not son)])   (XB_CreditNFT-Nonces output-account id nonces-to-be-created amounts))
                true
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator price owner trigger collectable-names)
        )
    )
    ;;Protection: Class 3 — Custom: DPDC-C|C>REGISTER-MULTIPLE-NONCES
    (defun XI_RegisterMultipleNonces:[string]
        (
            executor:string
            id:string son:bool nonce-classes:[integer] amounts:[integer]
            input-nonce-datas:[object{DpdcUdcV2.DPDC|NonceData}]
        )
        ;;<executor> IS THREADED ONLY TO SATISFY THE CAPABILITY, and that is the whole reason
        ;;it is here. DPDC-C|C>REGISTER-*-NONCES gained an <executor> parameter at 03_DPDC-C's
        ;;turn, and a `require-capability` must name the capability EXACTLY as it was granted --
        ;;so every internal hop between the entrypoint and the require has to carry it. Missing
        ;;one does not fail the arity checker (which reads function calls, not capability
        ;;acquisitions); it fails at LOAD with "Attempted to apply a closure to too many
        ;;arguments", which is how this was found.
        (require-capability (DPDC-C|C>REGISTER-MULTIPLE-NONCES executor id son amounts input-nonce-datas))
        (with-capability (SECURE)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                )
                (fold
                    (lambda
                        (acc:[string] idx:integer)
                        (let
                            (
                                (nonce-class:integer (at idx nonce-classes))
                                (amount:integer (at idx amounts))
                                (input-nonce-data:object{DpdcUdcV2.DPDC|NonceData} (at idx input-nonce-datas))
                            )
                            (ref-U|LST::UC_AppL acc
                                (XI_RegisterCollectionElement id son nonce-class amount input-nonce-data)
                            )
                        )
                    )
                    []
                    (enumerate 0 (- (length amounts) 1))
                )
            )
        )
    )
    ;;Protection: Class 3 — Custom: DPDC-C|C>REGISTER-SINGLE-NONCE
    (defun XI_RegisterSingleNonce:string
        (
            executor:string
            id:string son:bool nonce-class:integer amount:integer
            input-nonce-data:object{DpdcUdcV2.DPDC|NonceData} sft-set-mode:bool
        )
        (require-capability (DPDC-C|C>REGISTER-SINGLE-NONCE executor id son amount input-nonce-data sft-set-mode))
        (with-capability (SECURE)
            (XI_RegisterCollectionElement id son nonce-class amount input-nonce-data)
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_RegisterCollectionElement:string
        (
            id:string son:bool nonce-class:integer amount:integer
            input-nonce-data:object{DpdcUdcV2.DPDC|NonceData}
        )
        (require-capability (SECURE))
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (ref-DPDC:module{DpdcV3} DPDC)
                (new-element-nonce:integer (+ (ref-DPDC::UR_NoncesUsed id son) 1))
                (account-for-supply-registering:string (ref-DPDC::UR_Verum5 id son))
                (nonce-holder:string
                    (if son
                        BAR
                        (ref-I|OURONET::OI|UC_ShortAccount account-for-supply-registering)
                    )
                )
                (element:object{DpdcUdcV2.DPDC|NonceElement} 
                    (ref-DPDC-UDC::UDC_NonceElement
                        nonce-class
                        new-element-nonce
                        amount
                        nonce-holder
                        input-nonce-data
                        (ref-DPDC-UDC::UDC_ZeroNonceData)
                    )
                )
            )
            (ref-DPDC::XE_I|CollectionElement id son new-element-nonce element)
            (ref-DPDC::XE_U|NoncesUsed id son new-element-nonce)
            (format "{} <{}>" [amount (at "name" input-nonce-data)])
        )
    )
    ;;===========================================
    ;;
    ;;Protection: Class 1 — Innate protection offered by XE_U|NonceHolder, XE_W|Supply
    (defun XI_MappedUpdateOwnerNFT (id:string nonces:[integer] account:string iz-bar:bool)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (new-owner:string
                    (if iz-bar
                        BAR
                        account
                    )
                )
                (supply:integer
                    (if iz-bar 0 1)
                )
            )
            (map
                (lambda
                    (element:integer)
                    (do
                        (ref-DPDC::XE_U|NonceHolder id element new-owner)
                        (ref-DPDC::XE_W|Supply account id false element supply)
                        ;;
                    )
                    
                )
                nonces
                ;(enumerate 0 (- (length nonces) 1))
            )
        )
    )
    ;;Must account for exist/not-exist
    ;;Enforce: per-element-in-map -- XIv_MappedCreditOrDebitDPDC maps this over (at idx amounts), so
    ;;          UEV_Amount validates one element. Upstream, XI_CreditOrDebitCollectables dispatches to 16
    ;;          different require-capability branches; relocating would duplicate the check 16x.
    ;;Protection: Class 1 — Innate protection offered by XE_W|Supply
    (defun XIv_CreditOrDebitDPDC (account:string id:string son:bool nonce:integer amount:integer cod:bool)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (read-current-supply:integer (ref-DPDC::UR_AccountNonceSupply account id son nonce))
                (current-supply:integer 
                    (if (= read-current-supply -1)
                        0
                        read-current-supply
                    )
                )
                (new-supply:integer
                    (if cod
                        (+ current-supply amount)
                        (- current-supply amount)
                    )
                )
            )
            (UEV_Amount amount)
            (if (= current-supply 0)
                (enforce cod "Cannot Debit 0 Amounts!")
                true
            )
            (ref-DPDC::XE_W|Supply account id son nonce new-supply)
        )
    )
    ;;Enforce: 4 call sites inside XI_CreditOrDebitCollectables -- relocating the (= l1 l2) length check
    ;;          duplicates it 4x, which is strictly more code.
    ;;Protection: Class 1 — Innate protection offered by XIv_CreditOrDebitDPDC
    (defun XIv_MappedCreditOrDebitDPDC (account:string id:string son:bool nonces:[integer] amounts:[integer] cod:bool)
        (let
            (
                (l1:integer (length nonces))
                (l2:integer (length amounts))
            )
            (enforce (= l1 l2) "Invalid <nonces> and <amounts> lengths for CreditOrDebit Operation")
            (map
                (lambda
                    (idx:integer)
                    (XIv_CreditOrDebitDPDC account id son (at idx nonces) (at idx amounts) cod)
                )
                (enumerate 0 (- l1 1))
            )
        )
    )
    ;;{5.7}  User [A/C]
    (defun C_CreateNewNonce:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string
            id:string son:bool nonce-class:integer amount:integer
            input-nonce-data:object{DpdcUdcV2.DPDC|NonceData} sft-set-mode:bool
        )
        @doc "Registers a single nonce on <id>. \
            \ \
            \ HANDOFF 4g: the authority is CAP_EnforceAccountOwnership on the DERIVED \
            \ (UR_Verum5 id son) -- the collectable create-role account -- and it names no actor. \
            \ UEV_ExecutorIsCreateRole supplies the missing half, and runs on BOTH branches of the \
            \ conditional ownership enforce because an equality check adds no authority \
            \ requirement. See that function @doc for why the signature bypass is left intact. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-C|C>REGISTER-SINGLE-NONCE executor id son amount input-nonce-data sft-set-mode)
            (XI_RegisterCollectables executor id son [nonce-class] [amount] [input-nonce-data] sft-set-mode)
        )
    )
    (defun C_CreateNewNonces:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string
            id:string son:bool amounts:[integer]
            input-nonce-datas:[object{DpdcUdcV2.DPDC|NonceData}]
        )
        @doc "Registers multiple nonces on <id>. \
            \ \
            \ HANDOFF 4g: the authority is CAP_EnforceAccountOwnership on the DERIVED \
            \ (UR_Verum5 id son) -- the collectable create-role account -- and it names no actor. \
            \ UEV_ExecutorIsCreateRole supplies the missing half, and runs on BOTH branches of the \
            \ conditional ownership enforce because an equality check adds no authority \
            \ requirement. See that function @doc for why the signature bypass is left intact. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-C|C>REGISTER-MULTIPLE-NONCES executor id son amounts input-nonce-datas)
            (XI_RegisterCollectables executor id son 
                (make-list (length input-nonce-datas) 0) 
                amounts input-nonce-datas false
            )
        )
    )

)

;; --- tables for 03_DPDC-C.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/04_DPDC-I.pact ==========
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_02/0_Interfaces/02_Core.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface DpdcIssueV4
    @doc "Exposes Collectables Issue Functions"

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
    ;;  [URCi]
    ;;
    (defun URCi_IssueCollectionPrice:decimal (son:bool))
    (defun URCi_IssueCollectionStoa:decimal (son:bool))
    (defun URCi_IssueDigitalCollection:object{IgnisCollectorV4.OutputCumulator} (son:bool owner-account:string))
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;  [C]
    ;;
    ;; C_DeployAccountSFT/NFT removed — DPDC Audit #35M: standalone deployment, reachable via a public
    ;; Talos entrypoint with no ownership check, let any signer force any existing account to associate
    ;; with any collection. Real auto-association always calls DPDC::XBv_DeployAccountSFT/NFT directly,
    ;; module-to-module (see DPDC-C/DPDC-F/DPDC-R/DPDC-S and this module's own Issue flow below).
    (defun C_IssueDigitalCollection:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string executee:string son:bool
            collection-name:string collection-ticker:string
            can-upgrade:bool can-change-owner:bool can-change-creator:bool can-add-special-role:bool
            can-transfer-nft-create-role:bool can-freeze:bool can-wipe:bool can-pause:bool
            iz-special:bool
        )
    )

)
;;
(module DPDC-I GOV
    @doc "DPDC-I is the Collectables Issue module of the DPDC family, implementing \
        \ DpdcIssueV2 and OuronetPolicyV2. Its flagship entrypoint C_IssueDigitalCollection \
        \ creates a new digital collection (SFT if son=true, else NFT): it charges IGNIS and \
        \ STOA usage fees, writes the collection record and its initial Verum role-chain via \
        \ DPDC, and auto-deploys owner and creator collection accounts with distinct default \
        \ role sets. URCi_ functions provide cost previews; it manages only its own policy \
        \ tables and gates issuance on owner-account ownership."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements DpdcIssueV4)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DPDC-I                             (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-I_ADMIN)))
    (defcap GOV|DPDC-I_ADMIN ()                         (enforce-guard GOV|MD_DPDC-I))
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
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    ;;{P4}  capabilities
    (defcap P|DPDC-I|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-I|CALLER))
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
        (with-capability (GOV|DPDC-I_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPDC-I_ADMIN)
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
        (with-capability (GOV|DPDC-I_ADMIN)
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
        (with-capability (GOV|DPDC-I_ADMIN)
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
                (ref-P|BRD:module{OuronetPolicyV2} BRD)
                (ref-P|DPDC:module{OuronetPolicyV2} DPDC)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|DPDC-I|CALLER)))
            )
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|DPDC::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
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
    ;;{C3}  Composed
    (defcap DPDC-I|C>ISSUE (owner-account:string creator-account:string collection-name:string collection-ticker:string iz-special:bool)
        @doc "DPDC Audit #53L: <creator-account> is intentionally NOT ownership-checked, unlike \
            \ <owner-account> (real CAP_EnforceAccountOwnership below). The collection owner is meant \
            \ to be able to freely designate any account -- e.g. a trusted associate -- as the \
            \ collection's creator without that account's separate consent/signature, the same way an \
            \ owner has complete dominion over their own collection's admin structure elsewhere in this \
            \ module family (#4C/#17H/#20H/#25M). Only the type/prefix is validated \
            \ (UEV_EnforceAccountType) so <creator-account> is at least a real, well-formed account."
        @event
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-U|DALOS::UEV_NameOrTicker collection-name true iz-special)
            (ref-U|DALOS::UEV_NameOrTicker collection-ticker false iz-special)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-account)
            (ref-DALOS::UEV_EnforceAccountType creator-account false)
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
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;
    ;;
    (defun URCi_IssueCollectionPrice:decimal
        (son:bool)
        @doc "IGNIS issue price for a digital collection, from the CENTRAL IG|DETER map in the \
            \ IGNIS module (rehaul substage 5, 1 ignis = 1 cent): son=true (SFT) = $20 = 2000 \
            \ ignis, son=false (NFT) = $25 = 2500 ignis (owner 2026-09-05). \
            \ Single source for the exec construct and the INFO preview."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_Issue" "issue-sft")
                    (ref-IGNIS::UC_IgnisPrice "DPNF|C_Issue" "issue-nft"))
        )
    )
    (defun URCi_IssueCollectionStoa:decimal
        (son:bool)
        @doc "STOA side-cost for a digital-collection issue (dpsf for SFT, dpnf for NFT). \
            \ Single source for XE_CollectStoa and the INFO preview."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (if son (ref-IGNIS::UC_StoaPrice "issue-sft") (ref-IGNIS::UC_StoaPrice "issue-nft"))
        )
    )
    (defun URCi_IssueDigitalCollection:object{IgnisCollectorV4.OutputCumulator}
        (son:bool owner-account:string)
        @doc "Cost preview for C_IssueDigitalCollection: IGNIS construct priced via \
            \ URCi_IssueCollectionPrice on the owner payer, empty output (the created \
            \ collection id is an exec-only write product). The STOA side-cost previews \
            \ separately via URCi_IssueCollectionStoa."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (URCi_IssueCollectionPrice son)
                owner-account
                (ref-IGNIS::URC_IsVirtualGasZero)
                []
            )
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;Protection: Class 3 — Custom: DPDC-I|C>ISSUE
    (defun XI_IssueDigitalCollection:string
        (
            son:bool
            owner-account:string creator-account:string collection-name:string collection-ticker:string
            can-upgrade:bool can-change-owner:bool can-change-creator:bool can-add-special-role:bool
            can-transfer-nft-create-role:bool can-freeze:bool can-wipe:bool can-pause:bool
            iz-special:bool
        )
        (require-capability (DPDC-I|C>ISSUE owner-account creator-account collection-name collection-ticker iz-special))
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (ref-DPDC:module{DpdcV3} DPDC)
                (id:string (ref-U|DALOS::UDC_Makeid collection-ticker))
                (specifications:object{DpdcUdcV2.DPDC|Properties}
                    (ref-DPDC-UDC::UDC_DPDC|Properties
                        id owner-account creator-account collection-name collection-ticker
                        can-upgrade can-change-owner can-change-creator can-add-special-role
                        can-transfer-nft-create-role can-freeze can-wipe can-pause
                        false 0 0
                    )
                )
                (zne:[object{DpdcUdcV2.DPDC|NonceElement}]
                    [(ref-DPDC-UDC::UDC_ZeroNonceElement)]
                )
                (ca:string creator-account)
                (oa:string owner-account)
                (verum-chain:object{DpdcUdcV2.DPDC|VerumRoles}
                    (if son
                        (if (!= owner-account creator-account)
                            (ref-DPDC-UDC::UDC_DPDC|VerumRoles 
                                [BAR]   ;;a-frozen
                                [ca]    ;;r-exemption
                                [oa]    ;;r-nft-add-quantity
                                [oa]    ;;r-nft-burn
                                ca      ;;r-nft-create
                                ca      ;;r-nft-recreate
                                [ca oa] ;;r-nft-update
                                [ca]    ;;r-modify-creator
                                [ca]    ;;r-modify-royalties
                                ca      ;;r-set-new-uri
                                [BAR]   ;;r-transfer
                            )
                            (ref-DPDC-UDC::UDC_DPDC|VerumRoles 
                                [BAR]   ;;a-frozen
                                [oa]    ;;r-exemption
                                [oa]    ;;r-nft-add-quantity
                                [oa]    ;;r-nft-burn
                                oa      ;;r-nft-create
                                oa      ;;r-nft-recreate
                                [oa] ;;r-nft-update
                                [oa]    ;;r-modify-creator
                                [oa]    ;;r-modify-royalties
                                oa      ;;r-set-new-uri
                                [BAR]   ;;r-transfer
                            )
                        )
                        (if (!= owner-account creator-account)
                            (ref-DPDC-UDC::UDC_DPDC|VerumRoles 
                                [BAR]   ;;a-frozen
                                [ca]    ;;r-exemption
                                [BAR]   ;;r-nft-add-quantity
                                [oa]    ;;r-nft-burn
                                ca      ;;r-nft-create
                                ca      ;;r-nft-recreate
                                [ca oa] ;;r-nft-update
                                [ca]    ;;r-modify-creator
                                [ca]    ;;r-modify-royalties
                                ca      ;;r-set-new-uri
                                [BAR]   ;;r-transfer
                            )
                            (ref-DPDC-UDC::UDC_DPDC|VerumRoles 
                                [BAR]   ;;a-frozen
                                [oa]    ;;r-exemption
                                [BAR]   ;;r-nft-add-quantity
                                [oa]    ;;r-nft-burn
                                oa      ;;r-nft-create
                                oa      ;;r-nft-recreate
                                [oa]    ;;r-nft-update
                                [oa]    ;;r-modify-creator
                                [oa]    ;;r-modify-royalties
                                oa      ;;r-set-new-uri
                                [BAR]   ;;r-transfer
                            )
                        )
                        
                    )
                )
            )
            (ref-DPDC::XE_I|Collection id son specifications)
            (ref-DPDC::XE_I|VerumRoles id son verum-chain)
            id
        )
    )
    ;;{5.7}  User [A/C]
    ;; C_DeployAccountSFT/NFT removed — DPDC Audit #35M: see interface-side removal note above.
    (defun C_IssueDigitalCollection:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string executee:string son:bool
            collection-name:string collection-ticker:string
            can-upgrade:bool can-change-owner:bool can-change-creator:bool can-add-special-role:bool
            can-transfer-nft-create-role:bool can-freeze:bool can-wipe:bool can-pause:bool
            iz-special:bool
        )
        @doc "Issues a DPSF or DPNF digital collection. \
            \ \
            \ BOTH ROLES WERE ALREADY HERE UNDER OTHER NAMES (patron/executor canon 2.2, \
            \ 2026-09-22), and the module had already argued the distinction without naming it. \
            \ DPDC-I|C>ISSUE runs CAP_EnforceAccountOwnership on <owner-account> -- a PARAMETER, \
            \ proven directly -- so that is the EXECUTOR. \
            \ \
            \ <creator-account> is the EXECUTEE, and the capability @doc says why in its own words: \
            \ audit #53L ruled it deliberately NOT ownership-checked, so an owner may designate a \
            \ trusted associate as creator WITHOUT that account separate consent or signature. Acted \
            \ upon, needing no signature, only type-validated -- the executee test verbatim, decided \
            \ by an audit two rounds before this canon existed. \
            \ \
            \ A RENAME AND A REORDER, not an addition: nothing about who may call this has changed."
        (P|UEV_IMC)
        (with-capability (DPDC-I|C>ISSUE executor executee collection-name collection-ticker iz-special)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-BRD:module{BrandingV3} BRD)
                    (ref-DPDC:module{DpdcV3} DPDC)
                    ;;
                    (ignis-price:decimal (URCi_IssueCollectionPrice son))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    ;;
                    (stoa-cost:decimal (URCi_IssueCollectionStoa son))
                    (id:string
                        (XI_IssueDigitalCollection
                            son
                            executor executee collection-name collection-ticker
                            can-upgrade can-change-owner can-change-creator can-add-special-role 
                            can-transfer-nft-create-role can-freeze can-wipe can-pause
                            iz-special
                        )
                    )
                    (t:bool true)
                    (f:bool false)
                )
                (ref-BRD::XE_Issue id)
                ;;Deploy Collection Accounts for Owner and Creator
                (if son
                    ;;SFT New Account Roles
                    (if (!= executor executee)
                        (do
                            (ref-DPDC::XBv_DeployAccountSFT executor id
                                true    ;;role-nft-add-quantity
                                false   ;;frozen
                                false   ;;role-exemption
                                true    ;;role-nft-burn
                                false   ;;role-nft-create
                                false   ;;role-nft-recreate
                                true    ;;role-nft-update
                                false   ;;role-modify-creator
                                false   ;;role-modify-royalties
                                false   ;;role-set-new-uri
                                false   ;;role-transfer
                            )
                            (ref-DPDC::XBv_DeployAccountSFT executee id
                                false   ;;role-nft-add-quantity
                                false   ;;frozen
                                true    ;;role-exemption
                                false   ;;role-nft-burn
                                true    ;;role-nft-create
                                true    ;;role-nft-recreate
                                true    ;;role-nft-update
                                true    ;;role-modify-creator
                                true    ;;role-modify-royalties
                                true    ;;role-set-new-uri
                                false   ;;role-transfer
                            )
                        )
                        (ref-DPDC::XBv_DeployAccountSFT executor id
                            true    ;;role-nft-add-quantity
                            false   ;;frozen
                            true    ;;role-exemption
                            true    ;;role-nft-burn
                            true    ;;role-nft-create
                            true    ;;role-nft-recreate
                            true    ;;role-nft-update
                            true    ;;role-modify-creator
                            true    ;;role-modify-royalties
                            true    ;;role-set-new-uri
                            false   ;;role-transfer
                        )
                    )
                    (if (!= executor executee)
                        (do
                            (ref-DPDC::XBv_DeployAccountNFT executor id
                                false   ;;frozen
                                false   ;;role-exemption
                                true    ;;role-nft-burn
                                false   ;;role-nft-create
                                false   ;;role-nft-recreate
                                true    ;;role-nft-update
                                false   ;;role-modify-creator
                                false   ;;role-modify-royalties
                                false   ;;role-set-new-uri
                                false   ;;role-transfer
                            )
                            (ref-DPDC::XBv_DeployAccountNFT executee id
                                false   ;;frozen
                                true    ;;role-exemption
                                false   ;;role-nft-burn
                                true    ;;role-nft-create
                                true    ;;role-nft-recreate
                                true    ;;role-nft-update
                                true    ;;role-modify-creator
                                true    ;;role-modify-royalties
                                true    ;;role-set-new-uri
                                false   ;;role-transfer
                            )
                        )
                        (ref-DPDC::XBv_DeployAccountNFT executor id
                            false   ;;frozen
                            true    ;;role-exemption
                            true    ;;role-nft-burn
                            true    ;;role-nft-create
                            true    ;;role-nft-recreate
                            true    ;;role-nft-update
                            true    ;;role-modify-creator
                            true    ;;role-modify-royalties
                            true    ;;role-set-new-uri
                            false   ;;role-transfer
                        )
                    )
                )
                (ref-IGNIS::XE_CollectStoa patron stoa-cost)
                (ref-IGNIS::UDC_ConstructOutputCumulator ignis-price executor trigger [id])
            )
        )
    )

)

;; --- tables for 04_DPDC-I.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/05_DPDC-R.pact ==========
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_02/0_Interfaces/02_Core.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface DpdcRolesV3
    @doc "Exposes Collectables Role Functions"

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
    ;;  [URCi]
    ;;
    (defun URCi_ToggleAddQuantityRole:object{IgnisCollectorV4.OutputCumulator} (id:string))
    (defun URCi_ToggleFreezeAccount:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_ToggleExemptionRole:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_ToggleBurnRole:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_ToggleUpdateRole:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_ToggleModifyCreatorRole:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_ToggleModifyRoyaltiesRole:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_ToggleTransferRole:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_MoveCreateRole:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_MoveRecreateRole:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_MoveSetUriRole:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;  [C]
    ;;

    (defun C_ToggleAddQuantityRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string toggle:bool))
    (defun C_ToggleFreezeAccount:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool toggle:bool))
    (defun C_ToggleExemptionRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool toggle:bool))
    (defun C_ToggleBurnRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool toggle:bool))
    (defun C_ToggleUpdateRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool toggle:bool))
    (defun C_ToggleModifyCreatorRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool toggle:bool))
    (defun C_ToggleModifyRoyaltiesRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool toggle:bool))
    (defun C_ToggleTransferRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool toggle:bool))
    (defun C_MoveCreateRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool))
    (defun C_MoveRecreateRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool))
    (defun C_MoveSetUriRole:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string id:string son:bool))


    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun UEV_ExecutorIsCollectionOwner (executor:string id:string son:bool))
)
;;
(module DPDC-R GOV
    @doc "DPDC-R is the Collectables Roles module of the DPDC family, implementing \
        \ DpdcRolesV2 and OuronetPolicyV2, managing the special roles on a collection's \
        \ accounts. Its C_ entrypoints toggle per-account roles (add-quantity, freeze, \
        \ exemption, burn, update, modify-creator, modify-royalties, transfer) and move \
        \ singleton roles (create, recreate, set-URI) between accounts. Each op is \
        \ owner-gated via DPDC::CAP_Owner plus role/state validators, ensures the target \
        \ account is deployed, then writes state and updates the Verum role-chain through \
        \ DPDC; URCi_ give IGNIS cost previews."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements DpdcRolesV3)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DPDC-R                             (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-R_ADMIN)))
    (defcap GOV|DPDC-R_ADMIN ()                         (enforce-guard GOV|MD_DPDC-R))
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
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    ;;{P4}  capabilities
    (defcap P|DPDC-R|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-R|CALLER))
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
        (with-capability (GOV|DPDC-R_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPDC-R_ADMIN)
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
        (with-capability (GOV|DPDC-R_ADMIN)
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
        (with-capability (GOV|DPDC-R_ADMIN)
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
                (mg:guard (create-capability-guard (P|DPDC-R|CALLER)))
            )
            (ref-P|DPDC::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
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
    ;;{C3}  Composed
    (defcap DPDC|C>TG_ADD-QTY-R (id:string account:string toggle:bool)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_ToggleSpecialRole id true toggle)
            (ref-DPDC::UEV_AccountAddQuantityState id account (not toggle))
            (ref-DPDC::CAP_Owner id true)
            (compose-capability (P|DPDC-R|CALLER))
        )
    )
    (defcap DPDC|C>FRZ-ACC (id:string son:bool account:string frozen:bool)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            ;; DPDC Audit #13H: <can-freeze> gates new freezes only — unfreeze is a release valve and
            ;; must stay available even after <can-freeze> has been renounced, or an already-frozen
            ;; account (combined with <can-upgrade=false>) would be bricked with no recovery path.
            (if frozen
                (ref-DPDC::UEV_CanFreezeON id son)
                true
            )
            (ref-DPDC::UEV_AccountFreezeState id son account (not frozen))
            (ref-DPDC::CAP_Owner id son)
            (compose-capability (P|DPDC-R|CALLER))
        )
    )
    (defcap DPDC|C>TG_EXEMPTION-R (id:string son:bool account:string toggle:bool)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (type:bool (ref-DALOS::UR_AccountType account))
            )
            (enforce type "Only Smart Ouronet Accounts can get this role")
            (ref-DPDC::UEV_AccountExemptionState id son account (not toggle))
            (ref-DPDC::CAP_Owner id son)
            (compose-capability (P|DPDC-R|CALLER))
        )
    )
    (defcap DPDC|C>TG_BURN-R (id:string son:bool account:string toggle:bool)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_ToggleSpecialRole id son toggle)
            (ref-DPDC::UEV_AccountBurnState id son account (not toggle))
            (ref-DPDC::CAP_Owner id son)
            (compose-capability (P|DPDC-R|CALLER))
        )
    )
    (defcap DPDC|C>TG_UPDATE-R (id:string son:bool account:string toggle:bool)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_ToggleSpecialRole id son toggle)
            (ref-DPDC::UEV_AccountUpdateState id son account (not toggle))
            (ref-DPDC::CAP_Owner id son)
            (compose-capability (P|DPDC-R|CALLER))
        )
    )
    (defcap DPDC|C>TG_MODIFY-CREATOR-R (id:string son:bool account:string toggle:bool)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_ToggleSpecialRole id son toggle)
            (ref-DPDC::UEV_AccountModifyCreatorState id son account (not toggle))
            (ref-DPDC::CAP_Owner id son)
            (compose-capability (P|DPDC-R|CALLER))
        )
    )
    (defcap DPDC|C>TG_MODIFY-ROYALTIES-R (id:string son:bool account:string toggle:bool)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_ToggleSpecialRole id son toggle)
            (ref-DPDC::UEV_AccountModifyRoyaltiesState id son account (not toggle))
            (ref-DPDC::CAP_Owner id son)
            (compose-capability (P|DPDC-R|CALLER))
        )
    )
    (defcap DPDC|C>TG_TRANSFER-R (id:string son:bool account:string toggle:bool)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_ToggleSpecialRole id son toggle)
            (ref-DPDC::UEV_AccountTransferState id son account (not toggle))
            (ref-DPDC::CAP_Owner id son)
            (compose-capability (P|DPDC-R|CALLER))
        )
    )
    ;;
    (defcap DPDC|C>MV_CREATE-R (id:string son:bool old-account:string new-account:string)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_CanAddSpecialRoleON id son)
            (ref-DPDC::UEV_AccountCreateState id son old-account true)
            (ref-DPDC::UEV_AccountCreateState id son new-account false)
            (ref-DPDC::CAP_Owner id son)
            (compose-capability (P|DPDC-R|CALLER))
        )
    )
    (defcap DPDC|C>MV_RECREATE-R (id:string son:bool old-account:string new-account:string)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_CanAddSpecialRoleON id son)
            (ref-DPDC::UEV_AccountRecreateState id son old-account true)
            (ref-DPDC::UEV_AccountRecreateState id son new-account false)
            (ref-DPDC::CAP_Owner id son)
            (compose-capability (P|DPDC-R|CALLER))
        ) 
    )
    (defcap DPDC|C>MV_SET-URI-R (id:string son:bool old-account:string new-account:string)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_CanAddSpecialRoleON id son)
            (ref-DPDC::UEV_AccountSetUriState id son old-account true)
            (ref-DPDC::UEV_AccountSetUriState id son new-account false)
            (ref-DPDC::CAP_Owner id son)
            (compose-capability (P|DPDC-R|CALLER))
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
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;
    (defun URCi_ToggleAddQuantityRole:object{IgnisCollectorV4.OutputCumulator}
        (id:string)
        @doc "Cost preview for C_ToggleAddQuantityRole (Big tier on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPSF|C_ToggleAddQuantityRole" "auth")
                (ref-DPDC::UR_OwnerKonto id true) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleFreezeAccount:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_ToggleFreezeAccount (Biggest tier on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_ToggleFreezeAccount" "setup")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_ToggleFreezeAccount" "setup"))
                (ref-DPDC::UR_OwnerKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleExemptionRole:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_ToggleExemptionRole (Biggest tier on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_ToggleExemptionRole" "auth")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_ToggleExemptionRole" "auth"))
                (ref-DPDC::UR_OwnerKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleBurnRole:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_ToggleBurnRole (Big tier on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_ToggleBurnRole" "auth")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_ToggleBurnRole" "auth"))
                (ref-DPDC::UR_OwnerKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleUpdateRole:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_ToggleUpdateRole (Big tier on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_ToggleUpdateRole" "auth")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_ToggleUpdateRole" "auth"))
                (ref-DPDC::UR_OwnerKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleModifyCreatorRole:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_ToggleModifyCreatorRole (Big tier on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_ToggleModifyCreatorRole" "auth")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_ToggleModifyCreatorRole" "auth"))
                (ref-DPDC::UR_OwnerKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleModifyRoyaltiesRole:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_ToggleModifyRoyaltiesRole (Big tier on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_ToggleModifyRoyaltiesRole" "fee")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_ToggleModifyRoyaltiesRole" "fee"))
                (ref-DPDC::UR_OwnerKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleTransferRole:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_ToggleTransferRole (Big tier on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_ToggleTransferRole" "usage")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_ToggleTransferRole" "usage"))
                (ref-DPDC::UR_OwnerKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_MoveCreateRole:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_MoveCreateRole (Biggest tier on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_MoveCreateRole" "auth")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_MoveCreateRole" "auth"))
                (ref-DPDC::UR_OwnerKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_MoveRecreateRole:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_MoveRecreateRole (Biggest tier on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_MoveRecreateRole" "auth")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_MoveRecreateRole" "auth"))
                (ref-DPDC::UR_OwnerKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_MoveSetUriRole:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_MoveSetUriRole (Biggest tier on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_MoveSetUriRole" "auth")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_MoveSetUriRole" "auth"))
                (ref-DPDC::UR_OwnerKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;Protection: Class 3 — Custom: DPDC|C>TG_ADD-QTY-R
    (defun XI_ToggleAddQuantityRole (id:string account:string toggle:bool)
        (require-capability (DPDC|C>TG_ADD-QTY-R id account toggle))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::XE_U|Rnaq id account toggle)
            (ref-DPDC::XE_U|VerumRoles id true 3 toggle account)
        )
    )
    ;;Protection: Class 3 — Custom: DPDC|C>FRZ-ACC
    (defun XI_ToggleFreezeAccount (id:string son:bool account:string toggle:bool)
        (require-capability (DPDC|C>FRZ-ACC id son account toggle))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                ;;
            )
            (ref-DPDC::XE_U|Frozen id son account toggle)
            (ref-DPDC::XE_U|VerumRoles id son 1 toggle account)
        )
    )
    ;;Protection: Class 3 — Custom: DPDC|C>TG_EXEMPTION-R
    (defun XI_ToggleExemptionRole (id:string son:bool account:string toggle:bool)
        (require-capability (DPDC|C>TG_EXEMPTION-R id son account toggle))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                ;;
            )
            (ref-DPDC::XE_U|Exemption id son account toggle)
            (ref-DPDC::XE_U|VerumRoles id son 2 toggle account)
        )
    )
    ;;Protection: Class 3 — Custom: DPDC|C>TG_BURN-R
    (defun XI_ToggleBurnRole (id:string son:bool account:string toggle:bool)
        (require-capability (DPDC|C>TG_BURN-R id son account toggle))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::XE_U|Burn id son account toggle)
            (ref-DPDC::XE_U|VerumRoles id son 4 toggle account)
        )
    )
    ;;Protection: Class 3 — Custom: DPDC|C>TG_UPDATE-R
    (defun XI_ToggleUpdateRole (id:string son:bool account:string toggle:bool)
        (require-capability (DPDC|C>TG_UPDATE-R id son account toggle))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::XE_U|Update id son account toggle)
            (ref-DPDC::XE_U|VerumRoles id son 7 toggle account)
        )
    )
    ;;Protection: Class 3 — Custom: DPDC|C>TG_MODIFY-CREATOR-R
    (defun XI_ToggleModifyCreatorRole (id:string son:bool account:string toggle:bool)
        (require-capability (DPDC|C>TG_MODIFY-CREATOR-R id son account toggle))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::XE_U|ModifyCreator id son account toggle)
            (ref-DPDC::XE_U|VerumRoles id son 8 toggle account)
        )
    )
    ;;Protection: Class 3 — Custom: DPDC|C>TG_MODIFY-ROYALTIES-R
    (defun XI_ToggleModifyRoyaltiesRole (id:string son:bool account:string toggle:bool)
        (require-capability (DPDC|C>TG_MODIFY-ROYALTIES-R id son account toggle))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::XE_U|ModifyRoyalties id son account toggle)
            (ref-DPDC::XE_U|VerumRoles id son 9 toggle account)
        )
    )
    ;;Protection: Class 3 — Custom: DPDC|C>TG_TRANSFER-R
    (defun XI_ToggleTransferRole (id:string son:bool account:string toggle:bool)
        (require-capability (DPDC|C>TG_TRANSFER-R id son account toggle))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::XE_U|Transfer id son account toggle)
            (ref-DPDC::XE_U|VerumRoles id son 11 toggle account)
        )
    )
    ;;
    ;;Protection: Class 3 — Custom: DPDC|C>MV_CREATE-R
    (defun XI_MoveCreateRole (id:string son:bool old-account:string new-account:string)
        (require-capability (DPDC|C>MV_CREATE-R id son old-account new-account))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::XE_U|Create id son old-account false)
            (ref-DPDC::XE_U|VerumRoles id son 5 false old-account)
            (ref-DPDC::XE_U|Create id son new-account true)
            (ref-DPDC::XE_U|VerumRoles id son 5 true new-account)
        )
    )
    ;;Protection: Class 3 — Custom: DPDC|C>MV_RECREATE-R
    (defun XI_MoveRecreateRole (id:string son:bool old-account:string new-account:string)
        (require-capability (DPDC|C>MV_RECREATE-R id son old-account new-account))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::XE_U|Recreate id son old-account false)
            (ref-DPDC::XE_U|VerumRoles id son 6 false old-account)
            (ref-DPDC::XE_U|Recreate id son new-account true)
            (ref-DPDC::XE_U|VerumRoles id son 6 true new-account)
        )
    )
    ;;Protection: Class 3 — Custom: DPDC|C>MV_SET-URI-R
    (defun XI_MoveSetUriRole (id:string son:bool old-account:string new-account:string)
        (require-capability (DPDC|C>MV_SET-URI-R id son old-account new-account))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::XE_U|SetNewUri id son old-account false)
            (ref-DPDC::XE_U|VerumRoles id son 10 false old-account)
            (ref-DPDC::XE_U|SetNewUri id son new-account true)
            (ref-DPDC::XE_U|VerumRoles id son 10 true new-account)
        )
    )
    ;;{5.7}  User [A/C]
    ;;Role Toggling
    (defun UEV_ExecutorIsCollectionOwner (executor:string id:string son:bool)
        @doc "Thin local wrapper over DPDC::UEV_ExecutorIsOwnerKonto. \
            \ \
            \ RENAMED 2026-09-22 from UEV_ExecutorIsOwnerKontoLocal. 06_DPDC-MNG and 08_DPDC-S \
            \ define the identical helper under the name used here, and three names for one \
            \ check in one module family is three greps. \
            \ \
            \ Exists so the DPDC modref is bound in ONE place rather than at eleven call sites. \
            \ Every entrypoint in this module is gated by DPDC::CAP_Owner, which enforces on the \
            \ DERIVED (UR_OwnerKonto id son) -- HANDOFF 4g, across the whole module -- so all \
            \ eleven need the same binder against the same pair. \
            \ \
            \ <son> travels with <id> because DPSF and DPNF are separate tables and the same id \
            \ can live in both; an owner lookup without it is a lookup of a different token. \
            \ C_ToggleAddQuantityRole passes the literal TRUE, matching its own capability, \
            \ which already hardcodes (CAP_Owner id true) because add-quantity is semi-fungible \
            \ only. (patron/executor canon 2.2, indirect route named.)"
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_ExecutorIsOwnerKonto executor id son)
        )
    )
    (defun C_ToggleAddQuantityRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string toggle:bool)
        @doc "HANDOFF 4g (patron/executor canon 2.2, 2026-09-22). DPDC::CAP_Owner enforces on \
            \ the DERIVED (UR_OwnerKonto id son) and names no actor; UEV_ExecutorIsOwnerKonto \
            \ supplies it and the ownership enforce is KEPT. The role recipient became <executee>: \
            \ the capability validates its STATE but never its ownership, so it is acted upon and \
            \ needs no signature -- the executee test. A rename and a reorder, plus the two new \
            \ leading parameters."
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id true)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (with-capability (DPDC|C>TG_ADD-QTY-R id executee toggle)
                (ref-DPDC::XE_DeployAccountWNE executee id true)
                (XI_ToggleAddQuantityRole id executee toggle)
                (URCi_ToggleAddQuantityRole id)
            )
        )
    )
    (defun C_ToggleFreezeAccount:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool toggle:bool)
        @doc "HANDOFF 4g (patron/executor canon 2.2, 2026-09-22). DPDC::CAP_Owner enforces on \
            \ the DERIVED (UR_OwnerKonto id son) and names no actor; UEV_ExecutorIsOwnerKonto \
            \ supplies it and the ownership enforce is KEPT. The role recipient became <executee>: \
            \ the capability validates its STATE but never its ownership, so it is acted upon and \
            \ needs no signature -- the executee test. A rename and a reorder, plus the two new \
            \ leading parameters."
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (with-capability (DPDC|C>FRZ-ACC id son executee toggle)
                (ref-DPDC::XE_DeployAccountWNE executee id son)
                (XI_ToggleFreezeAccount id son executee toggle)
                (URCi_ToggleFreezeAccount id son)
            )
        )
    )
    (defun C_ToggleExemptionRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool toggle:bool)
        @doc "HANDOFF 4g (patron/executor canon 2.2, 2026-09-22). DPDC::CAP_Owner enforces on \
            \ the DERIVED (UR_OwnerKonto id son) and names no actor; UEV_ExecutorIsOwnerKonto \
            \ supplies it and the ownership enforce is KEPT. The role recipient became <executee>: \
            \ the capability validates its STATE but never its ownership, so it is acted upon and \
            \ needs no signature -- the executee test. A rename and a reorder, plus the two new \
            \ leading parameters."
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (with-capability (DPDC|C>TG_EXEMPTION-R id son executee toggle)
                (ref-DPDC::XE_DeployAccountWNE executee id son)
                (XI_ToggleExemptionRole id son executee toggle)
                (URCi_ToggleExemptionRole id son)
            )
        )
    )
    (defun C_ToggleBurnRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool toggle:bool)
        @doc "HANDOFF 4g (patron/executor canon 2.2, 2026-09-22). DPDC::CAP_Owner enforces on \
            \ the DERIVED (UR_OwnerKonto id son) and names no actor; UEV_ExecutorIsOwnerKonto \
            \ supplies it and the ownership enforce is KEPT. The role recipient became <executee>: \
            \ the capability validates its STATE but never its ownership, so it is acted upon and \
            \ needs no signature -- the executee test. A rename and a reorder, plus the two new \
            \ leading parameters."
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (with-capability (DPDC|C>TG_BURN-R id son executee toggle)
                (ref-DPDC::XE_DeployAccountWNE executee id son)
                (XI_ToggleBurnRole id son executee toggle)
                (URCi_ToggleBurnRole id son)
            )
        )
    )
    (defun C_ToggleUpdateRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool toggle:bool)
        @doc "HANDOFF 4g (patron/executor canon 2.2, 2026-09-22). DPDC::CAP_Owner enforces on \
            \ the DERIVED (UR_OwnerKonto id son) and names no actor; UEV_ExecutorIsOwnerKonto \
            \ supplies it and the ownership enforce is KEPT. The role recipient became <executee>: \
            \ the capability validates its STATE but never its ownership, so it is acted upon and \
            \ needs no signature -- the executee test. A rename and a reorder, plus the two new \
            \ leading parameters."
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (with-capability (DPDC|C>TG_UPDATE-R id son executee toggle)
                (ref-DPDC::XE_DeployAccountWNE executee id son)
                (XI_ToggleUpdateRole id son executee toggle)
                (URCi_ToggleUpdateRole id son)
            )
        )
    )
    (defun C_ToggleModifyCreatorRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool toggle:bool)
        @doc "HANDOFF 4g (patron/executor canon 2.2, 2026-09-22). DPDC::CAP_Owner enforces on \
            \ the DERIVED (UR_OwnerKonto id son) and names no actor; UEV_ExecutorIsOwnerKonto \
            \ supplies it and the ownership enforce is KEPT. The role recipient became <executee>: \
            \ the capability validates its STATE but never its ownership, so it is acted upon and \
            \ needs no signature -- the executee test. A rename and a reorder, plus the two new \
            \ leading parameters."
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (with-capability (DPDC|C>TG_MODIFY-CREATOR-R id son executee toggle)
                (ref-DPDC::XE_DeployAccountWNE executee id son)
                (XI_ToggleModifyCreatorRole id son executee toggle)
                (URCi_ToggleModifyCreatorRole id son)
            )
        )
    )
    (defun C_ToggleModifyRoyaltiesRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool toggle:bool)
        @doc "HANDOFF 4g (patron/executor canon 2.2, 2026-09-22). DPDC::CAP_Owner enforces on \
            \ the DERIVED (UR_OwnerKonto id son) and names no actor; UEV_ExecutorIsOwnerKonto \
            \ supplies it and the ownership enforce is KEPT. The role recipient became <executee>: \
            \ the capability validates its STATE but never its ownership, so it is acted upon and \
            \ needs no signature -- the executee test. A rename and a reorder, plus the two new \
            \ leading parameters."
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (with-capability (DPDC|C>TG_MODIFY-ROYALTIES-R id son executee toggle)
                (ref-DPDC::XE_DeployAccountWNE executee id son)
                (XI_ToggleModifyRoyaltiesRole id son executee toggle)
                (URCi_ToggleModifyRoyaltiesRole id son)
            )
        )
    )
    (defun C_ToggleTransferRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool toggle:bool)
        @doc "HANDOFF 4g (patron/executor canon 2.2, 2026-09-22). DPDC::CAP_Owner enforces on \
            \ the DERIVED (UR_OwnerKonto id son) and names no actor; UEV_ExecutorIsOwnerKonto \
            \ supplies it and the ownership enforce is KEPT. The role recipient became <executee>: \
            \ the capability validates its STATE but never its ownership, so it is acted upon and \
            \ needs no signature -- the executee test. A rename and a reorder, plus the two new \
            \ leading parameters."
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (with-capability (DPDC|C>TG_TRANSFER-R id son executee toggle)
                (ref-DPDC::XE_DeployAccountWNE executee id son)
                (XI_ToggleTransferRole id son executee toggle)
                (URCi_ToggleTransferRole id son)
            )
        )
    )
    ;;
    (defun C_MoveCreateRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool)
        @doc "HANDOFF 4g (patron/executor canon 2.2, 2026-09-22). DPDC::CAP_Owner enforces on \
            \ the DERIVED (UR_OwnerKonto id son) and names no actor; UEV_ExecutorIsOwnerKonto \
            \ supplies it and the ownership enforce is KEPT. The role recipient became <executee>: \
            \ the capability validates its STATE but never its ownership, so it is acted upon and \
            \ needs no signature -- the executee test. A rename and a reorder, plus the two new \
            \ leading parameters."
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (old-account:string (ref-DPDC::UR_Verum5 id son))
            )
            (with-capability (DPDC|C>MV_CREATE-R id son old-account executee)
                (ref-DPDC::XE_DeployAccountWNE executee id son)
                (XI_MoveCreateRole id son old-account executee)
                (URCi_MoveCreateRole id son)
            )
        )
    )
    (defun C_MoveRecreateRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool)
        @doc "HANDOFF 4g (patron/executor canon 2.2, 2026-09-22). DPDC::CAP_Owner enforces on \
            \ the DERIVED (UR_OwnerKonto id son) and names no actor; UEV_ExecutorIsOwnerKonto \
            \ supplies it and the ownership enforce is KEPT. The role recipient became <executee>: \
            \ the capability validates its STATE but never its ownership, so it is acted upon and \
            \ needs no signature -- the executee test. A rename and a reorder, plus the two new \
            \ leading parameters."
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (old-account:string (ref-DPDC::UR_Verum6 id son))
            )
            (with-capability (DPDC|C>MV_RECREATE-R id son old-account executee)
                (ref-DPDC::XE_DeployAccountWNE executee id son)
                (XI_MoveRecreateRole id son old-account executee)
                (URCi_MoveRecreateRole id son)
            )
        )
    )
    (defun C_MoveSetUriRole:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool)
        @doc "HANDOFF 4g (patron/executor canon 2.2, 2026-09-22). DPDC::CAP_Owner enforces on \
            \ the DERIVED (UR_OwnerKonto id son) and names no actor; UEV_ExecutorIsOwnerKonto \
            \ supplies it and the ownership enforce is KEPT. The role recipient became <executee>: \
            \ the capability validates its STATE but never its ownership, so it is acted upon and \
            \ needs no signature -- the executee test. A rename and a reorder, plus the two new \
            \ leading parameters."
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (old-account:string (ref-DPDC::UR_Verum10 id son))
            )
            (with-capability (DPDC|C>MV_SET-URI-R id son old-account executee)
                (ref-DPDC::XE_DeployAccountWNE executee id son)
                (XI_MoveSetUriRole id son old-account executee)
                (URCi_MoveSetUriRole id son)
            )
        )
    )

)

;; --- tables for 05_DPDC-R.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/06_DPDC-MNG.pact ========
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_02/0_Interfaces/02_Core.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; DpdcManagementV3: already deployed and unchanged -- see LIVE_INTERFACES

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
    (implements DpdcManagementV3)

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
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::CAP_Owner id son)
            (ref-DPDC::UEV_CanUpgradeON id son)
        )
    )
    (defcap DPDC-MNG|S>TG_PAUSE (id:string son:bool toggle:bool)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
                (amounts:[integer] (ref-DPDC::UR_AccountNoncesSupplies account id true nonces))
            )
            (compose-capability (DPDC-MNG|C>WIPE-SFT account id nonces amounts))
        )
    )
    (defcap DPDC-MNG|C>WIPE-SFT (account:string id:string nonces:[integer] amounts:[integer])
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
    (defun UDC_RemovableNonces:object{DpdcManagementV3.RemovableNonces}
        (a:[integer] b:[integer])
        {"r-nonces"     : a
        ,"r-amounts"    : b}
    )
    (defun UDC_WipeSlicePlan:object{DpdcManagementV3.DPDC-MNG|WipeSlicePlan}
        (a:string b:string c:bool d:integer e:[object{DpdcManagementV3.RemovableNonces}])
        {"account"      : a
        ,"id"           : b
        ,"son"          : c
        ,"slice-count"  : d
        ,"slices"       : e}
    )
    ;;{5.2}  Compute [UC]
    (defun UCv_TakePureWipe:object{DpdcManagementV3.RemovableNonces} (input:object{DpdcManagementV3.RemovableNonces} size:integer)
        @doc "Takes <size> and returns a smaller |object{DpdcManagementV3.RemovableNonces}|"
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
    (defun UC_BuildWipeSlicePlan:object{DpdcManagementV3.DPDC-MNG|WipeSlicePlan}
        (account:string id:string son:bool removable-nonces-obj:object{DpdcManagementV3.RemovableNonces} slice-count:integer)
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
        (id:string son:bool removable-nonces-obj:object{DpdcManagementV3.RemovableNonces})
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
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
    (defun URHC_WipePure:object{DpdcManagementV3.RemovableNonces} (account:string id:string son:bool)
        @doc "Uses Expensive Read Functions to obtain a |object{DpdcManagementV3.RemovableNonces}| that can be used \
        \ to execute a <C_WipePure>, bypassing the expensive gas costs of using (keys...) or (select...) functions"
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (URC_FilterAccountViableNonces account id son (ref-DPDC::URH_AccountNonces account id son))
        )
    )
    (defun URHC_BuildWipeSlicePlan:object{DpdcManagementV3.DPDC-MNG|WipeSlicePlan}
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
    (defun URC_FilterAccountViableNonces:object{DpdcManagementV3.RemovableNonces}
        (account:string id:string son:bool nonces:[integer])
        ;;Empty input short-circuit: (enumerate 0 -1) DESCENDS ([0 -1]), so the fold below
        ;;would (at 0) an empty list. A finished Hydra campaign re-reads to an empty object.
        (if (= (length nonces) 0)
        (UDC_RemovableNonces [] [])
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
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
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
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
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
        (patron:string executor:string executee:string id:string son:bool removable-nonces-obj:object{DpdcManagementV3.RemovableNonces})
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
                (ref-DPDC:module{DpdcV3} DPDC)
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
        (account:string id:string son:bool removable-nonces-obj:object{DpdcManagementV3.RemovableNonces})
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

;; --- tables for 06_DPDC-MNG.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/07_DPDC-T.pact ==========
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_02/0_Interfaces/02_Core.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface DpdcTransferV3
    @doc "Exposes Collectables Transfer Functions"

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
    ;;  [Schemas]
    ;;
    (defschema AggregatedRoyalties
        creators:[string]
        ignis-royalties:[decimal]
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
    ;;{5.2}  Compute [UC]
    ;;
    (defun UC_AndTruths:bool (truths:[bool]))
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;  [URC]
    ;;
    (defun URC_TransferRoleChecker:bool (id:string son:bool sender:string))
    (defun URC_SummedIgnisRoyalty:decimal (sender:string id:string son:bool nonces:[integer] amounts:[integer]))
    (defun URC_TotalTransferPrice:decimal (id:string son:bool nonces:[integer] amounts:[integer]))
    ;;
    ;;  [UDC]
    ;;
    (defun URCi_MultiTransferCumulator:object{IgnisCollectorV4.OutputCumulator} (ids:[string] sons:[bool] sender:string receiver:string nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun URCi_RepurposeCollectable:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool amounts:[integer]))
    (defun URCi_BulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool sender:string receiver-lst:[string] nonces-array:[[integer]] amounts-array:[[integer]])
    )
    ;;{5.4}  Validate [UEV/CAP]
    ;;
    ;;  [UEV]
    ;;
    (defun UEV_TransferRoles (id:string son:bool sender:string receiver:string))
    (defun UEV_TransferRoleChecker (trc:bool s:bool r:bool))
    (defun UEV_AmountsForTransfer (id:string son:bool nonces:[integer] amounts:[integer]))
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;  [C]
    ;;
    (defun C_RepurposeCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool repurpose-to:string nonces:[integer] amounts:[integer])
    )
    (defun C_Transfer:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string ids:[string] sons:[bool] nonces-array:[[integer]] amounts-array:[[integer]] method:bool)
    )
    (defun C_IgnisRoyaltyCollector:object{AggregatedRoyalties}
        (patron:string executor:string ids:[string] sons:[bool] nonces-array:[[integer]] amounts-array:[[integer]])
    )
    (defun C_BulkTransfer:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee-lst:[string] id:string son:bool nonces-array:[[integer]] amounts-array:[[integer]] method:bool)
    )


    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun UC_AggregateRoyalties:object{AggregatedRoyalties} (creators:[string] id-ignis-royalties:[decimal]))
    (defun UC_CleanseAggregatedRoyalties:object{AggregatedRoyalties} (agg:object{AggregatedRoyalties}))
)
;;
(module DPDC-T GOV
    @doc "Transfer module for the DPDC collectables (NFT/SFT) family, implementing \
        \ DpdcTransferV2 and OuronetPolicyV2. Client entrypoints move native and fragment \
        \ nonces between accounts: C_Transfer (multi id/son, single receiver), \
        \ C_BulkTransfer (one id/son, many receivers), and C_RepurposeCollectable. It \
        \ enforces transfer roles, pause/freeze states, transferability and account \
        \ ownership, computes and collects IGNIS creator royalties \
        \ (C_IgnisRoyaltyCollector), and returns IGNIS gas cumulators."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements DpdcTransferV3)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DPDC-T                             (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-T_ADMIN)))
    (defcap GOV|DPDC-T_ADMIN ()                         (enforce-guard GOV|MD_DPDC-T))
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
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    ;;{P4}  capabilities
    (defcap P|DPDC-T|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-T|CALLER))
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
        (with-capability (GOV|DPDC-T_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPDC-T_ADMIN)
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
        (with-capability (GOV|DPDC-T_ADMIN)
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
        (with-capability (GOV|DPDC-T_ADMIN)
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
                (ref-P|DPDC-C:module{OuronetPolicyV2} DPDC-C)
                (mg:guard (create-capability-guard (P|DPDC-T|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|DPDC-C::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    (defcap IGNIS|C>NO-ROYALTY ()
        true
    )
    ;;{C2}  Simple
    (defcap DPDC-T|C>REPURPOSE
        (executor:string id:string son:bool repurpose-from:string repurpose-to:string nonces:[integer] amounts:[integer])
        @doc "Forced move of <id> nonces from <repurpose-from> to <repurpose-to>. \
            \ \
            \ HANDOFF 4g. This capability proves no account and never did: the authority is the \
            \ COLLECTION OWNER, enforced three hops downstream in DPDC-C's DPDC|CX>MULTI-DEBIT, \
            \ (if wipe-mode (CAP_Owner id son) (CAP_EnforceAccountOwnership account)) -- and \
            \ C_RepurposeCollectable reaches it with wipe-mode TRUE. CAP_Owner enforces on the \
            \ DERIVED (UR_OwnerKonto id son) and so names no actor; the binder below supplies \
            \ the other half, that the executor the caller DECLARED is that owner. \
            \ \
            \ <repurpose-from> is the EXECUTEE: it is debited without being consulted. That is \
            \ the whole point of a repurpose and the reason it cannot be the executor. Mirrors \
            \ VST|C>REPURPOSE-TRUE-FUNGIBLE, which resolved the identical shape. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                ;;
                (l1:integer (length nonces))
                (l2:integer (length amounts))
            )
            (ref-DPDC::UEV_ExecutorIsOwnerKonto executor id son)
            (enforce (= l1 l2) "Invalid Repurpose data")
        )
    )
    (defcap DPDC-T|S>BULK-TRANSFER
        (id:string son:bool sender:string receiver-lst:[string] method:bool)
        @doc "Bulk transfer guards — same family as DPDC-T|C>TRANSFER over receiver-lst. \
            \ Standard Ouronet accounts only (no smart accounts in receiver-lst)."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-U|LST:module{StringProcessorV2} U|LST)
                ;;
                (l:integer (length receiver-lst))
            )
            (ref-U|LST::UEV_IzUnique receiver-lst)
            (ref-DPDC::UEV_PauseState id son false)
            (ref-DPDC::UEV_AccountFreezeState id son sender false)
            (map
                (lambda (idx:integer)
                    (let
                        (
                            (receiver:string (at idx receiver-lst))
                        )
                        (ref-DALOS::UEV_EnforceAccountType receiver false)
                        (ref-DALOS::UEV_EnforceTransferability sender receiver method)
                        (ref-DPDC::UEV_AccountFreezeState id son receiver false)
                        (UEV_TransferRoles id son sender receiver)
                    )
                )
                (enumerate 0 (- l 1))
            )
        )
    )
    ;;{C3}  Composed
    (defcap DPDC-T|C>TRANSFER (ids:[string] sons:[bool] sender:string receiver:string nonces-array:[[integer]] amounts-array:[[integer]] method:bool)
        @event
        (let
            (
                (ref-U|INT:module{OuronetIntegersV2} U|INT)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (l1:integer (length ids))
                (l2:integer (length sons))
                (l3:integer (length nonces-array))
                (l4:integer (length amounts-array))
            )
            ;;Single
            (ref-U|INT::UEV_UniformList [l1 l2 l3 l4])
            (if (and method (ref-DALOS::UR_AccountType receiver))
                (ref-DALOS::CAP_EnforceAccountOwnership receiver)
                true
            )
            (ref-DALOS::CAP_EnforceAccountOwnership sender)
            (ref-DALOS::UEV_EnforceTransferability sender receiver method)
            ;;Multi
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (id:string (at idx ids))
                            (son:bool (at idx sons))
                            (nonces:[integer] (at idx nonces-array))
                            (amounts:[integer] (at idx amounts-array))
                        )
                        (ref-DPDC::UEV_PauseState id son false)
                        (ref-DPDC::UEV_AccountFreezeState id son sender false)
                        (ref-DPDC::UEV_AccountFreezeState id son receiver false)
                        (UEV_TransferRoles id son sender receiver)
                        (UEV_AmountsForTransfer id son nonces amounts)
                    )
                )
                (enumerate 0 (- l1 1))
            )
            ;;Capabilities
            (compose-capability (P|SECURE-CALLER))
        )
    )
    (defcap DPDC-T|C>BULK-TRANSFER
        (id:string son:bool nonces-array:[[integer]] amounts-array:[[integer]] sender:string receiver-lst:[string] method:bool)
        @doc "Bulk collectable transfer (one id/son, many receivers). Composes DPDC-T|S>BULK-TRANSFER like C>TRANSFER."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                ;;
                (l:integer (length receiver-lst))
            )
            (ref-DALOS::CAP_EnforceAccountOwnership sender)
            (enforce
                (fold (and) true
                    [
                        (> l 0)
                        (= l (length nonces-array))
                        (= l (length amounts-array))
                    ]
                )
                "Invalid DPDC bulk transfer: receiver/nonces/amounts legs"
            )
            (map
                (lambda (idx:integer)
                    (UEV_AmountsForTransfer
                        id
                        son
                        (at idx nonces-array)
                        (at idx amounts-array)
                    )
                )
                (enumerate 0 (- l 1))
            )
            (compose-capability (DPDC-T|S>BULK-TRANSFER id son sender receiver-lst method))
            (compose-capability (P|SECURE-CALLER))
        )
    )
    (defcap IGNIS|C>ROYALTY (sender:string receiver:string ta:decimal)
        @event
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (enforce (!= sender receiver) "Sender and Receiver must be different")
            ;;`ta` is not a client argument. The ONLY acquirer is C_IgnisRoyaltyCollector, which
            ;;reaches this cap through two filters that together make a non-positive `ta` impossible:
            ;;  1. `(if (or ivgz (= sum 0.0)) <NO-ROYALTY branch> ...)` -- a zero TOTAL never gets here;
            ;;  2. `UC_CleanseAggregatedRoyalties` drops every entry whose royalty is 0.0, so the
            ;;     per-creator amounts this cap is handed are all non-zero by construction.
            ;;Royalties are summed from unsigned per-nonce prices, so non-zero means positive.
            ;;Kept as defence-in-depth for a future acquirer that does not cleanse first.
            ;;Pinned by REPL/modules/DPDC.repl <<DPDC-G16>>, which drives the cleanse directly -- pure
            ;;compute, no fixture -- so this annotation cannot rot if the filter is ever weakened.
            ;;UNREACHABLE via its only caller.
            (enforce (> ta 0.0) "Cannot debit|credit 0.0 or negative IGNIS amounts")
            (ref-IGNIS::UEV_TwentyFourPrecision ta)
            (compose-capability (IGNIS|C>DEBIT sender ta))
            (compose-capability (IGNIS|C>CREDIT receiver))
        )
    )
    (defcap IGNIS|C>CREDIT (receiver:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::UEV_EnforceAccountExists receiver)
            (compose-capability (P|DPDC-T|CALLER))
        )
    )
    (defcap IGNIS|C>DEBIT (sender:string ta:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (read-gas:decimal (ref-DALOS::UR_TF_AccountSupply sender false))
            )
            (enforce (<= ta read-gas) "Insufficient IGNIS for Debiting")
            (ref-DALOS::UEV_EnforceAccountExists sender)
            (ref-DALOS::UEV_EnforceAccountType sender false)
            (ref-DALOS::CAP_EnforceAccountOwnership sender)
            (compose-capability (P|DPDC-T|CALLER))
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
    (defun UDCx_AggregatedRoyalties:object{DpdcTransferV3.AggregatedRoyalties}
        (a:[string] b:[decimal])
        {"creators"         : a
        ,"ignis-royalties"  : b}
    )
    ;;{5.2}  Compute [UC]
    ;;
    (defun UC_AndTruths:bool (truths:[bool])
        (fold (and) true truths)
    )
    (defun UC_CleanseAggregatedRoyalties:object{DpdcTransferV3.AggregatedRoyalties} (agg:object{DpdcTransferV3.AggregatedRoyalties})
        (let
            (
                (agg-creators:[string] (at "creators" agg))
                (agg-royalties:[decimal] (at "ignis-royalties" agg))
                (non-zero-indices:[integer]
                    (filter
                        (lambda 
                            (idx:integer) 
                            (!= (at idx agg-royalties) 0.0)
                        )
                        (enumerate 0 (- (length agg-royalties) 1))
                    )
                )
                (how-many-non-zeroes:integer (length non-zero-indices))
                (how-many-zeroes:integer (- (length agg-royalties) how-many-non-zeroes))
            )
            (if (= how-many-zeroes 0)
                agg
                (UDCx_AggregatedRoyalties
                    ;;Creators
                    (map
                        (lambda (idx:integer) (at idx agg-creators))
                        non-zero-indices
                    )
                    ;;Royalties
                    (map
                        (lambda (idx:integer) (at idx agg-royalties))
                        non-zero-indices
                    )
                )
            )
        )
    )
    (defun UC_AggregateRoyalties:object{DpdcTransferV3.AggregatedRoyalties}
        (creators:[string] id-ignis-royalties:[decimal])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (d-creators:[string] (distinct creators))
            )
            (UDCx_AggregatedRoyalties
                d-creators
                (fold
                    (lambda
                        (acc:[decimal] idx:integer)
                        (let
                            (
                                (creator:string (at idx d-creators))
                                (c-idxes:[integer] (ref-U|LST::UC_Search creators creator))
                            )
                            (ref-U|LST::UC_AppL acc
                                (fold
                                    (lambda
                                        (accc:decimal idx:integer)
                                        (+ accc (at (at idx c-idxes) id-ignis-royalties))
                                    )
                                    0.0
                                    (enumerate 0 (- (length c-idxes) 1))
                                )
                            )
                        )
                    )
                    []
                    (enumerate 0 (- (length d-creators) 1))
                )
            )
        )
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    (defun URC_TransferRoleChecker:bool (id:string son:bool sender:string)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
                (verum:[string] (ref-DPDC::UR_Verum11 id son))
                (lv:integer (length verum))
                (tra:integer
                    (if (and (= lv 1) (= verum [BAR]))
                        0
                        lv
                    )
                )
            )
            (and
                (> tra 0)
                (not (= sender dpdc))
            )
        )
    )
    (defun URC_SummedIgnisRoyalty:decimal (sender:string id:string son:bool nonces:[integer] amounts:[integer])
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (creator:string (ref-DPDC::UR_CreatorKonto id son))
            )
            (if (= sender creator)
                0.0
                (fold
                    (lambda
                        (acc:decimal idx:integer)
                        (+ 
                            acc 
                            (* 
                                (dec (at idx amounts)) 
                                (ref-DPDC::UR_N|IgnisRoyalty (ref-DPDC::UR_NonceData id son (at idx nonces)))
                            )
                        )
                    )
                    0.0
                    (enumerate 0 (- (length nonces) 1))
                )
            )
        )
    )
    (defun URC_TotalTransferPrice:decimal
        (id:string son:bool nonces:[integer] amounts:[integer])
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ft:string (take 2 id))
                (sh:string "E|")
                (sl:decimal (ref-IGNIS::UC_IgnisLeg "tier-smallest"))
                (s:decimal (ref-IGNIS::UC_IgnisLeg "tier-small"))
                (m:decimal (ref-IGNIS::UC_IgnisLeg "tier-medium"))
                (th:decimal (/ sl 1000.0))
            )
            (fold
                (lambda
                    (acc:decimal idx:integer)
                    (let
                        (
                            (nonce:integer (at idx nonces))
                            (amount:integer (at idx amounts))
                            (price-per-nonce:decimal
                                (if (or (< nonce 0) (fold (and) true [(= ft sh) son (= nonce 1)]))
                                    th
                                    (if son s m)
                                )
                            )
                            (total-price-per-nonce:decimal (* price-per-nonce (dec amount)))
                            (flat-price-per-nonce:decimal
                                (if (> nonce 0)
                                    0.0
                                    (if (= (mod amount 1000) 0)
                                        (dec (/ amount 1000))
                                        (dec (+ (/ amount 1000) 1))
                                    )
                                )
                            )
                        )
                        (fold (+) 0.0 [acc total-price-per-nonce flat-price-per-nonce])
                    )
                )
                0.0
                (enumerate 0 (- (length nonces) 1))
            )
        )
    )
    (defun URCi_MultiTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (ids:[string] sons:[bool] sender:string receiver:string nonces-array:[[integer]] amounts-array:[[integer]])
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (fold
                    (lambda
                        (acc:decimal idx:integer)
                        (+ acc (URC_TotalTransferPrice (at idx ids) (at idx sons) (at idx nonces-array) (at idx amounts-array)))
                    )
                    0.0
                    (enumerate 0 (- (length ids) 1))
                )
                sender
                (ref-IGNIS::URC_ZeroEliteGAZ sender receiver) []
            )
        )
    )
    (defun URCi_BulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool sender:string receiver-lst:[string] nonces-array:[[integer]] amounts-array:[[integer]])
        @doc "Single IGNIS output for bulk transfer — sum URC_TotalTransferPrice per receiver leg once."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
                (l:integer (length receiver-lst))
                ;;FIXED 2026-09-12: the fold is guarded on l=0.
                ;;`(enumerate 0 (- l 1))` for l=0 is `[0, -1]` -- a DESCENDING PAIR, not an empty
                ;;list -- so an empty receiver list indexed `(at 0 nonces-array)` on empty arrays and
                ;;raised `Array index out of bounds. Length (0), Index (0)` out of a COST PREVIEW.
                ;;This is a `URCi_` reader, so it must stay a pure derivation and cannot `enforce`
                ;;(StoicSyntax: validation belongs in the defcap). Making it TOTAL is the correct
                ;;shape: an empty bulk transfer has no legs, so it has no cost. The CLIENT still
                ;;refuses the input -- DPDC-T|C>BULK-TRANSFER's shape guard now answers, since
                ;;TS02-C1 calls the core before deriving anything (both fixed in the same pass).
                (total:decimal
                    (if (= l 0)
                        0.0
                        (fold
                            (lambda (acc:decimal idx:integer)
                                (+ acc
                                    (URC_TotalTransferPrice
                                        id
                                        son
                                        (at idx nonces-array)
                                        (at idx amounts-array)
                                    )
                                )
                            )
                            0.0
                            (enumerate 0 (- l 1))
                        )
                    )
                )
                ;;FIXED 2026-09-12, same cause as `total` above: this mapped over
                ;;`(enumerate 0 (- l 1))` purely to index back into `receiver-lst`, so an empty list
                ;;became `[0, -1]` and `(at 0 receiver-lst)` faulted. There is nothing to zip here --
                ;;only one list is read -- so mapping over `receiver-lst` ITSELF is both simpler and
                ;;total. `(fold (or) false [])` is correctly `false`: no receivers, no zero-elite leg.
                (zero-elite:bool
                    (fold
                        (or)
                        false
                        (map
                            (lambda (rcv:string)
                                (ref-IGNIS::URC_ZeroEliteGAZ sender rcv)
                            )
                            receiver-lst
                        )
                    )
                )
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator total sender zero-elite [])
        )
    )
    ;;
    ;;  (URCi_MultiTransferCumulator / URCi_BulkTransferCumulator, below, cover the transfers.)
    (defun URCi_RepurposeCollectable:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool amounts:[integer])
        @doc "Cost preview for C_RepurposeCollectable: per-nonce construct priced \
            \ (if son small else medium) * (1 + sum amounts) on owner-konto, empty output."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (owner:string (ref-DPDC::UR_OwnerKonto id son))
                (p:decimal (if son (ref-IGNIS::UC_IgnisLeg "tier-small") (ref-IGNIS::UC_IgnisLeg "tier-medium")))
                (sum-amounts:decimal (dec (fold (+) 1 amounts)))
                (price:decimal (* p sum-amounts))
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator price owner (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    (defun UEV_TransferRoles (id:string son:bool sender:string receiver:string)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (trc:bool (URC_TransferRoleChecker id son sender))
                (s:bool (ref-DPDC::UR_CA|R-Transfer id son sender))
                ;; DPDC Audit #16H: was reading <sender> twice (copy-paste) — the receiver-side check
                ;; needs the receiver's own role, matching DPOF's correct sibling pattern
                ;; (UEV_MoveRoleCheck, 06_DPOF.pact:1618-1619).
                (r:bool (ref-DPDC::UR_CA|R-Transfer id son receiver))
            )
            (UEV_TransferRoleChecker trc s r)
        )
    )
    (defun UEV_TransferRoleChecker (trc:bool s:bool r:bool)
        (if
            trc
            (enforce-one
                "Invalid TR"
                [
                    (enforce s "Invalid TR Sender")
                    (enforce r "Invalid TR Receiver")
                ]
            )
            true
        )
    )
    (defun UEV_AmountsForTransfer (id:string son:bool nonces:[integer] amounts:[integer])
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (l1:integer (length nonces))
                (l2:integer (length amounts))
            )
            (enforce (= l1 l2) "Invalid Nonces|Amounts Pair for Collectable Transfer")
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (nonce:integer (at idx nonces))
                            (amount:integer (at idx amounts))
                            (nonce-supply:integer (ref-DPDC::UR_NonceSupply id son nonce))
                        )
                        (if (and (not son) (> nonce 0))
                            (enforce (= amount 1) "When transfering Native NFT Nonces, their amount must be 1")
                            true
                        )
                    )
                )
                (enumerate 0 (- (length nonces) 1))
            )
        )
    )
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;Protection: Class 1 — Innate protection offered by XE_DebitSFT-Nonce,
    ;;Protection:          XB_CreditSFT-Nonce, XE_DebitNFT-Nonce, XB_CreditNFT-Nonce,
    ;;Protection:          XE_DebitSFT-FragmentNonce, XE_CreditSFT-FragmentNonce,
    ;;Protection:          XE_DebitNFT-FragmentNonce, XE_CreditNFT-FragmentNonce,
    ;;Protection:          XE_DebitSFT-Nonces, XB_CreditSFT-Nonces, XE_DebitNFT-Nonces,
    ;;Protection:          XB_CreditNFT-Nonces, XE_DebitSFT-FragmentNonces,
    ;;Protection:          XE_CreditSFT-FragmentNonces, XE_DebitNFT-FragmentNonces,
    ;;Protection:          XE_CreditNFT-FragmentNonces, XE_DebitSFT-HybridNonces,
    ;;Protection:          XE_CreditSFT-HybridNonces, XE_DebitNFT-HybridNonces,
    ;;Protection:          XE_CreditNFT-HybridNonces
    (defun XI_TransferNonces (id:string son:bool sender:string receiver:string nonces:[integer] amounts:[integer])
        (let
            (
                (ref-U|INT:module{OuronetIntegersV2} U|INT)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                ;;
                (split:object{OuronetIntegersV2.NonceSplitter} (ref-U|INT::UC_NonceSplitter nonces amounts))
                (negative-nonces:[integer] (at "negative-nonces" split))
                (positive-nonces:[integer] (at "positive-nonces" split))
                (negative-counterparts:[integer] (at "negative-counterparts" split))
                (positive-counterparts:[integer] (at "positive-counterparts" split))
                ;;
                (n0:integer (at 0 nonces))
                (a0:integer (at 0 amounts))
                (l1:integer (length nonces))
                (l2:integer (length amounts))
                (negatives:integer (length negative-nonces))
                (positives:integer (length positive-nonces))
                ;;
                (isg:bool (and (= l1 1) (= l2 1)))                  ;;iz-single
                (inn:bool (< n0 0))                                 ;;iz-nonce-negative
                (ong:bool (and (> negatives 0) (= positives 0)))    ;;only-negatives
                (onp:bool (and (> positives 0) (= negatives 0)))    ;;only-positives
            )
            (cond
                ;;SINGLE
                ;;Transfer Native Nonce
                ((UC_AndTruths [isg (not inn) son])
                    (do
                        (ref-DPDC-C::XE_DebitSFT-Nonce sender id n0 a0 false)
                        (ref-DPDC-C::XB_CreditSFT-Nonce receiver id n0 a0)
                    )
                )
                ((UC_AndTruths [isg (not inn) (not son)])
                    (do
                        (ref-DPDC-C::XE_DebitNFT-Nonce sender id n0 a0 false)
                        (ref-DPDC-C::XB_CreditNFT-Nonce receiver id n0 a0)
                    )
                )
                ;;Trasnfer Fragment Nonce
                ((UC_AndTruths [isg inn son])
                    (do
                        (ref-DPDC-C::XE_DebitSFT-FragmentNonce sender id n0 a0 false)
                        (ref-DPDC-C::XE_CreditSFT-FragmentNonce receiver id n0 a0)
                    )
                )
                ((UC_AndTruths [isg inn (not son)])
                    (do
                        (ref-DPDC-C::XE_DebitNFT-FragmentNonce sender id n0 a0 false)
                        (ref-DPDC-C::XE_CreditNFT-FragmentNonce receiver id n0 a0)
                    )
                )
                ;;
                ;;MULTI
                ;;Transfer Native Nonces
                ((UC_AndTruths [(not isg) (not ong) onp son])
                    (do
                        (ref-DPDC-C::XE_DebitSFT-Nonces sender id nonces amounts false)
                        (ref-DPDC-C::XB_CreditSFT-Nonces receiver id nonces amounts)
                    )
                )
                ((UC_AndTruths [(not isg) (not ong) onp (not son)])
                    (do
                        (ref-DPDC-C::XE_DebitNFT-Nonces sender id nonces amounts false)
                        (ref-DPDC-C::XB_CreditNFT-Nonces receiver id nonces amounts)
                    )
                )
                ;;Transfer Fragment Nonces
                ((UC_AndTruths [(not isg) ong son])
                    (do
                        (ref-DPDC-C::XE_DebitSFT-FragmentNonces sender id nonces amounts false)
                        (ref-DPDC-C::XE_CreditSFT-FragmentNonces receiver id nonces amounts)
                    )
                )
                ((UC_AndTruths [(not isg) ong (not son)])
                    (do
                        (ref-DPDC-C::XE_DebitNFT-FragmentNonces sender id nonces amounts false)
                        (ref-DPDC-C::XE_CreditNFT-FragmentNonces receiver id nonces amounts)
                    )
                )
                ;;Transfer Hybrid (Native and Fragment) Nonces
                ((UC_AndTruths [(not isg) (not ong) (not onp) son])
                    (do
                        (ref-DPDC-C::XE_DebitSFT-HybridNonces sender id nonces amounts)
                        (ref-DPDC-C::XE_CreditSFT-HybridNonces receiver id nonces amounts)
                    )
                )
                ((UC_AndTruths [(not isg) (not ong) (not onp) (not son)])
                    (do
                        (ref-DPDC-C::XE_DebitNFT-HybridNonces sender id nonces amounts)
                        (ref-DPDC-C::XE_CreditNFT-HybridNonces receiver id nonces amounts)
                    )
                )
            )
        )
    )
    ;;
    ;;Protection: Class 3 — Custom: IGNIS|C>ROYALTY
    (defun XI_IgnisTransfer (sender:string receiver:string ta:decimal)
        (require-capability (IGNIS|C>ROYALTY sender receiver ta))
        (XI_IgnisDebit sender ta)
        (XI_IgnisCredit receiver ta)
    )
    ;;Protection: Class 3 — Custom: IGNIS|C>CREDIT
    (defun XI_IgnisCredit (receiver:string ta:decimal)
        (require-capability (IGNIS|C>CREDIT receiver))
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::XB_UpdateBalance receiver false (+ (ref-DALOS::UR_TF_AccountSupply receiver false) ta))
        )
    )
    ;;Protection: Class 3 — Custom: IGNIS|C>DEBIT
    (defun XI_IgnisDebit (sender:string ta:decimal)
        (require-capability (IGNIS|C>DEBIT sender ta))
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::XB_UpdateBalance sender false (- (ref-DALOS::UR_TF_AccountSupply sender false) ta))
        )
    )
    ;;{5.7}  User [A/C]
    (defun C_RepurposeCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string id:string son:bool repurpose-to:string nonces:[integer] amounts:[integer])
        @doc "Forcibly moves <id> nonces from <executee> to <repurpose-to>, on the collection \
            \ owner's authority. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. The debit legs below pass wipe-mode TRUE \
            \ to DPDC-C::XE_Debit*-Nonce(s), which selects (CAP_Owner id son) in \
            \ DPDC|CX>MULTI-DEBIT -- ownership of the DERIVED collection owner, HANDOFF 4g. \
            \ DPDC-T|C>REPURPOSE binds <executor> to that same (UR_OwnerKonto id son). \
            \ Executee: NOT consulted, by design -- <executee> is debited whether or not it \
            \ agrees, which is what makes this a repurpose rather than a transfer. Its \
            \ consent gate is the collection's, not its own. \
            \ \
            \ The three-argument shape it replaces read (id son repurpose-from repurpose-to ...) \
            \ and recorded no actor at all; the account that LOOKED like one was the target. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-T|C>REPURPOSE executor id son executee repurpose-to nonces amounts)
            ;;DEAD PRE-COMPUTATION REMOVED (2026-09-22). This `let` also bound
            ;;<owner>/<s>/<m>/<p>/<sum-amounts>/<price>/<trigger> and read NONE of them --
            ;;_deadbind reported <price> and <trigger>, and <owner> fell out with them once the
            ;;4g binder replaced it. Every one is recomputed, identically, inside the
            ;;URCi_RepurposeCollectable call that ends this function: it derives the same owner
            ;;konto, the same tier leg, the same (1 + Sum amounts) and the same virtual-gas
            ;;trigger. So this was the cost model left behind when the cumulator was factored
            ;;out, not a second one -- deleting it drops two table reads and changes no price.
            (let
                (
                    (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                    ;;
                    (l:integer (length nonces))
                )
                (if (= l 1)
                    ;;Single Mode
                    (let
                        (
                            (nonce:integer (at 0 nonces))
                            (amount:integer (at 0 amounts))
                        )
                        ;;1]Debit from <repurpose-from>
                        (if son
                            (ref-DPDC-C::XE_DebitSFT-Nonce executee id nonce amount true)
                            (ref-DPDC-C::XE_DebitNFT-Nonce executee id nonce amount true)
                        )
                        ;;2]Credit to <repurpose-to>
                        (if son
                            (ref-DPDC-C::XB_CreditSFT-Nonce repurpose-to id nonce amount)
                            (ref-DPDC-C::XB_CreditNFT-Nonce repurpose-to id nonce amount)
                        )
                    )
                    ;;Multi Mode
                    (do
                        (if son
                            ;;1]Debit from <repurpose-from>
                            (ref-DPDC-C::XE_DebitSFT-Nonces executee id nonces amounts true)
                            (ref-DPDC-C::XE_DebitNFT-Nonces executee id nonces amounts true)
                        )
                        (if son
                            ;;2]Credit to <repurpose-to>
                            (ref-DPDC-C::XB_CreditSFT-Nonces repurpose-to id nonces amounts)
                            (ref-DPDC-C::XB_CreditNFT-Nonces repurpose-to id nonces amounts)
                        )
                    )
                )
                ;;3]Output Cumulator
                (URCi_RepurposeCollectable id son amounts)
            )
        )
    )
    (defun C_Transfer:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string ids:[string] sons:[bool] nonces-array:[[integer]] amounts-array:[[integer]] method:bool)
        @doc "Moves nonce slices of several collectables from <executor> to <executee> in one \
            \ call. \
            \ \
            \ Executor: ENFORCED DIRECTLY -- DPDC-T|C>TRANSFER opens on \
            \ (CAP_EnforceAccountOwnership sender) unconditionally, on the parameter itself. \
            \ Executee: ENFORCED CONDITIONALLY, in the same capability -- only when <method> is \
            \ true AND the executee is a SMART account, because crediting a contract-owned \
            \ account is an act upon that contract. A standard executee is merely credited. \
            \ Same rule, same shape, as TFT::C_Transfer on the true-fungible side. \
            \ (patron/executor canon 2.2, conditional executee named, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-T|C>TRANSFER ids sons executor executee nonces-array amounts-array method)
            (map
                (lambda
                    (idx:integer)
                    (XI_TransferNonces (at idx ids) (at idx sons) executor executee (at idx nonces-array) (at idx amounts-array))
                )
                (enumerate 0 (- (length ids) 1))
            )
            (URCi_MultiTransferCumulator ids sons executor executee nonces-array amounts-array)
        )
    )
    (defun C_BulkTransfer:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee-lst:[string] id:string son:bool nonces-array:[[integer]] amounts-array:[[integer]] method:bool)
        @doc "Bulk collectable transfer: one id/son, one executor, many standard-account \
            \ executees (DpdcTransferV2). \
            \ \
            \ Executor: ENFORCED DIRECTLY -- DPDC-T|C>BULK-TRANSFER opens on \
            \ (CAP_EnforceAccountOwnership sender), on the parameter itself. \
            \ Executees: NOT enforced, and unlike C_Transfer they cannot be: \
            \ DPDC-T|S>BULK-TRANSFER runs (UEV_EnforceAccountType receiver false) over the \
            \ whole list, so every executee here is by construction a STANDARD account, which \
            \ is the exact case C_Transfer's conditional arm also declines to check. A plural \
            \ executee slot takes the plural name, as DPTF|C_BulkTransfer does. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability
            (DPDC-T|C>BULK-TRANSFER id son nonces-array amounts-array executor executee-lst method)
            (do
                (map
                    (lambda (idx:integer)
                        (XI_TransferNonces
                            id
                            son
                            executor
                            (at idx executee-lst)
                            (at idx nonces-array)
                            (at idx amounts-array)
                        )
                    )
                    (enumerate 0 (- (length executee-lst) 1))
                )
                (URCi_BulkTransferCumulator id son executor executee-lst nonces-array amounts-array)
            )
        )
    )
    (defun C_IgnisRoyaltyCollector:object{DpdcTransferV3.AggregatedRoyalties}
        (patron:string executor:string ids:[string] sons:[bool] nonces-array:[[integer]] amounts-array:[[integer]])
        @doc "Pays each collectable creator their IGNIS royalty for a move <executor> is making, \
            \ OUT OF THE PATRON, and returns the aggregate for the caller's result string. \
            \ \
            \ Executor: ENFORCED DIRECTLY, and the enforce is NEW (2026-09-22). The old <sender> \
            \ was read and never proven, and it is not decoration: URC_SummedIgnisRoyalty \
            \ short-circuits to 0.0 when the sender IS the creator, so a caller free to name \
            \ any sender is a caller free to name the creator and pay no royalty at all. \
            \ Unreachable from a client today -- P|UEV_IMC admits only registered modules, and \
            \ all five call sites pass an account a sibling call in the same transaction \
            \ proves -- but 'proven by my caller's other call' is not a property this function \
            \ holds, and §4f is explicit that an unenforced executor is worse than none. \
            \ The check is a no-op at every existing site by construction. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
                ;;
                (ivgz:bool (ref-IGNIS::URC_IsVirtualGasZero))
                ;;
                (creators:[string]
                    (map
                        (lambda
                            (idx:integer)
                            (ref-DPDC::UR_CreatorKonto (at idx ids) (at idx sons))
                        )
                        (enumerate 0 (- (length ids) 1))
                    )
                )
                (ids-ignis-royalties:[decimal]
                    (map
                        (lambda
                            (idx:integer)
                            (URC_SummedIgnisRoyalty executor (at idx ids) (at idx sons) (at idx nonces-array) (at idx amounts-array))
                        )
                        (enumerate 0 (- (length ids) 1))
                    )
                )
                (sum:decimal (fold (+) 0.0 ids-ignis-royalties))
            )
            ;;ATTRIBUTION (canon 2.2): the royalty is computed FROM the executor, so the
            ;;executor has to be real. See the @doc.
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (if (or ivgz (= sum 0.0))
                (with-capability (IGNIS|C>NO-ROYALTY )
                    (UDCx_AggregatedRoyalties [""] [0.0])
                )
                (let
                    (
                        (agg:object{DpdcTransferV3.AggregatedRoyalties} (UC_AggregateRoyalties creators ids-ignis-royalties))
                        (cleansed-agg:object{DpdcTransferV3.AggregatedRoyalties} (UC_CleanseAggregatedRoyalties agg))
                        (agg-creators:[string] (at "creators" cleansed-agg))
                        (agg-royalties:[decimal] (at "ignis-royalties" cleansed-agg))
                    )
                    (map
                        (lambda
                            (idx:integer)
                            (with-capability (IGNIS|C>ROYALTY patron (at idx agg-creators) (at idx agg-royalties))
                                (XI_IgnisTransfer patron (at idx agg-creators) (at idx agg-royalties))
                            )
                        )
                        (enumerate 0 (- (length agg-creators) 1))
                    )
                    (UDCx_AggregatedRoyalties agg-creators agg-royalties)
                )
            )
        )
    )

)

;; --- tables for 07_DPDC-T.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

