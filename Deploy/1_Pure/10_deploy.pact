;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 10 of 23
;; This is STEP 10 of 24 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-9 must have run first, including the init steps between deploys.
;; 8 source file(s), 500,943 gas measured in the REPL gas model, 343,675 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/03_DPDC-C.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/04_DPDC-I.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/05_DPDC-R.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/06_DPDC-MNG.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/07_DPDC-T.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/08_DPDC-S.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/09_DPDC-F.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/10_DPDC-N.pact
;;
;; TOTAL: 5 interface(s), 8 module(s), 18 table(s)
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
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/08_DPDC-S.pact
;;      interface  DpdcSetsV3
;;      module     DPDC-S
;;      table      P|T
;;      table      P|MT
;;      table      DPSF|SetsTable
;;      table      DPNF|SetsTable
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/09_DPDC-F.pact
;;      interface  DpdcFragmentsV4
;;      module     DPDC-F
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/10_DPDC-N.pact
;;      module     DPDC-N
;;      table      P|T
;;      table      P|MT
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/03_DPDC-C.pact ==========
;; DpdcCreateV3: already deployed and unchanged -- see LIVE_INTERFACES

(module DPDC-C GOV
    @doc "DPDC-C is the collectables create/credit/debit engine, implementing DpdcCreateV2 \
        \ and OuronetPolicyV2. It registers new nonces on a collection \
        \ (C_CreateNewNonce/C_CreateNewNonces) and provides the XE_/XB_ credit and debit \
        \ primitives for native and fragment (negative, /1000) nonces across SFT and NFT, \
        \ single/multi/hybrid, with a capability-dispatch matrix that selects the right \
        \ guard per nonce/amount shape. Supply writes go through DPDC and NFT-holder \
        \ updates; it returns IGNIS OutputCumulators for billing."
    (implements OuronetPolicyV2)
    (implements DpdcCreateV3)
    (defconst GOV|MD_DPDC-C                             (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-C_ADMIN)))
    (defcap GOV|DPDC-C_ADMIN ()                         (enforce-guard GOV|MD_DPDC-C))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DPDC-C|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-C|CALLER))
        (compose-capability (SECURE))
    )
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
    (defconst BAR                                       (CT_Bar))
    (defcap SECURE ()
        true
    )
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
                        (if son
                            (if sft-set-mode
                                (enforce (= amount 0) (format "When Defining an SFT Set, {} must be equal to 0" [amount]))
                                (enforce (>= amount 0) (format "For an SFT Collectable the {} must be greater or equal to 0" [amount]))
                            )
                            (enforce (= amount 1) (format "For an NFT Collectable the {} must be equal to 1" [amount]))
                        )
                    )
                )
                (enumerate 0 (- l2 1))
            )
            (UEV_ExecutorIsCreateRole executor id son)
            (if (not (and (not son) sft-set-mode))
                (ref-DALOS::CAP_EnforceAccountOwnership r-nft-create-account)                    
                true
            )
            (compose-capability (P|DPDC-C|CALLER))
        )
    )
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
    (defcap DPSF|C>CREDIT-HYBRID-NONCES (id:string nonces:[integer] amounts:[integer])
        (compose-capability (DPDC|C>HYBRID-MULTI-CREDIT id true nonces amounts))
    )
    (defcap DPNF|C>CREDIT-HYBRID-NONCES (id:string nonces:[integer] amounts:[integer])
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
    (defcap DPSF|C>DEBIT-FRAGMENT-NONCE (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (compose-capability (DPDC-C|C>SINGLE-DEBIT account id true nonce amount true wipe-mode))
    )
    (defcap DPNF|C>DEBIT-FRAGMENT-NONCE (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (compose-capability (DPDC-C|C>SINGLE-DEBIT account id false nonce amount true wipe-mode))
    )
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
            (UEV_NonceType nonce fragments-or-native)
            (compose-capability (P|DPDC-C|CALLER))
        )
    )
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
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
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
    (defun UEV_NonceDataForCreation (ind:object{DpdcUdcV2.DPDC|NonceData})
        @doc "Validates the ind for creation of new nonce"
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (ref-DPDC:module{DpdcV3} DPDC)
                (empty-data-dc:object{DpdcUdcV2.DPDC|NonceData}
                    (ref-DPDC-UDC::UDC_ZeroNonceData)
                )
                (royalty:decimal (at "royalty" ind))
                (ignis:decimal (at "ignis" ind))
            )
            (enforce (!= empty-data-dc ind) "Incorrect Fragmentation Data")
            (ref-DPDC::UEV_Royalty royalty)     
            (ref-DPDC::UEV_IgnisRoyalty ignis)
            (ref-DPDC::UEV_Name (at "name" ind))
            (ref-DPDC::UEV_Description (at "description" ind))
            (ref-DPDC::UEV_MetaDataBag (at "meta-data" (at "meta-data" ind)))
            (ref-DPDC::UEV_AssetType (at "asset-type" ind))
            (ref-DPDC::UEV_UriData (at "uri-primary" ind))
            (ref-DPDC::UEV_UriData (at "uri-secondary" ind))
            (ref-DPDC::UEV_UriData (at "uri-tertiary" ind))
        )
    )
    (defun UEV_NonceType (nonce:integer fragments-or-native:bool)
        (if fragments-or-native
            (enforce (< nonce 0) "Only Negative Nonces Allowed for Operation")
            (enforce (> nonce 0) "Only Positive Nonces Allowed for Operation")
        )
    )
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
    (defun XE_CreditSFT-FragmentNonce (account:string id:string nonce:integer amount:integer)
        (P|UEV_IMC)
        (with-capability (DPSF|C>CREDIT-FRAGMENT-NONCE id nonce)
            (XI_CreditSFT account id [nonce] [amount])
        )
    )
    (defun XE_CreditNFT-FragmentNonce (account:string id:string nonce:integer amount:integer)
        (P|UEV_IMC)
        (with-capability (DPNF|C>CREDIT-FRAGMENT-NONCE id nonce amount)
            (XI_CreditNFT account id [nonce] [amount])
        )
    )
    (defun XE_DebitSFT-FragmentNonce (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPSF|C>DEBIT-FRAGMENT-NONCE account id nonce amount wipe-mode)
            (XI_DebitSFT account id [nonce] [amount] wipe-mode)
        )
    )
    (defun XE_DebitNFT-FragmentNonce (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPNF|C>DEBIT-FRAGMENT-NONCE account id nonce amount wipe-mode)
            (XI_DebitNFT account id [nonce] [amount] wipe-mode)
        )
    )
    (defun XB_CreditSFT-Nonce (account:string id:string nonce:integer amount:integer)
        (P|UEV_IMC)
        (with-capability (DPSF|C>CREDIT-NONCE id nonce)
            (XI_CreditSFT account id [nonce] [amount])
        )
    )
    (defun XB_CreditNFT-Nonce (account:string id:string nonce:integer amount:integer)
        (P|UEV_IMC)
        (with-capability (DPNF|C>CREDIT-NONCE id nonce amount)
            (XI_CreditNFT account id [nonce] [amount])
        )
    )
    (defun XE_DebitSFT-Nonce (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPSF|C>DEBIT-NONCE account id nonce amount wipe-mode)
            (XI_DebitSFT account id [nonce] [amount] wipe-mode)
        )
    )
    (defun XE_DebitNFT-Nonce (account:string id:string nonce:integer amount:integer wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPNF|C>DEBIT-NONCE account id nonce amount wipe-mode)
            (XI_DebitNFT account id [nonce] [amount] wipe-mode)
        )
    )
    (defun XE_CreditSFT-FragmentNonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPSF|C>CREDIT-FRAGMENT-NONCES id nonces amounts)
            (XI_CreditSFT account id nonces amounts)
        )
    )
    (defun XE_CreditNFT-FragmentNonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPNF|C>CREDIT-FRAGMENT-NONCES id nonces amounts)
            (XI_CreditNFT account id nonces amounts)
        )
    )
    (defun XE_DebitSFT-FragmentNonces (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPSF|C>DEBIT-FRAGMENT-NONCES account id nonces amounts wipe-mode)
            (XI_DebitSFT account id nonces amounts wipe-mode)
        )
    )
    (defun XE_DebitNFT-FragmentNonces (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPNF|C>DEBIT-FRAGMENT-NONCES account id nonces amounts wipe-mode)
            (XI_DebitNFT account id nonces amounts wipe-mode)
        )
    )
    (defun XB_CreditSFT-Nonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPSF|C>CREDIT-NONCES id nonces amounts)
            (XI_CreditSFT account id nonces amounts)
        )
    )
    (defun XB_CreditNFT-Nonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPNF|C>CREDIT-NONCES id nonces amounts)
            (XI_CreditNFT account id nonces amounts)
        )
    )
    (defun XE_DebitSFT-Nonces (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPSF|C>DEBIT-NONCES account id nonces amounts wipe-mode)
            (XI_DebitSFT account id nonces amounts wipe-mode)
        )
    )
    (defun XE_DebitNFT-Nonces (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (P|UEV_IMC)
        (with-capability (DPNF|C>DEBIT-NONCES account id nonces amounts wipe-mode)
            (XI_DebitNFT account id nonces amounts wipe-mode)
        )
    )
    (defun XE_CreditSFT-HybridNonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPSF|C>CREDIT-HYBRID-NONCES id nonces amounts)
            (XI_CreditSFT account id nonces amounts)
        )
    )
    (defun XE_CreditNFT-HybridNonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPNF|C>CREDIT-HYBRID-NONCES id nonces amounts)
            (XI_CreditNFT account id nonces amounts)
        )
    )
    (defun XE_DebitSFT-HybridNonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPSF|C>DEBIT-HYBRID-NONCES account id nonces amounts)
            (XI_DebitSFT account id nonces amounts false)
        )
    )
    (defun XE_DebitNFT-HybridNonces (account:string id:string nonces:[integer] amounts:[integer])
        (P|UEV_IMC)
        (with-capability (DPNF|C>DEBIT-HYBRID-NONCES account id nonces amounts)
            (XI_DebitNFT account id nonces amounts false)
        )
    )
    (defun XI_CreditSFT (account:string id:string nonces:[integer] amounts:[integer])
        (XI_CreditCollectables account id true nonces amounts)
    )
    (defun XI_CreditNFT (account:string id:string nonces:[integer] amounts:[integer])
        (XI_CreditCollectables account id false nonces amounts)
    )
    (defun XI_DebitSFT (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (XI_DebitCollectables account id true nonces amounts wipe-mode)
    )
    (defun XI_DebitNFT (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        (XI_DebitCollectables account id false nonces amounts wipe-mode)
    )
    (defun XI_CreditCollectables (account:string id:string son:bool nonces:[integer] amounts:[integer])
        (XI_CreditOrDebitCollectables account id son nonces amounts true false)
    )
    (defun XI_DebitCollectables (account:string id:string son:bool nonces:[integer] amounts:[integer] wipe-mode:bool)
        (XI_CreditOrDebitCollectables account id son nonces amounts false wipe-mode)
    )
    (defun XI_CreditOrDebitCollectables (account:string id:string son:bool nonces:[integer] amounts:[integer] cod:bool wipe-mode:bool)
        (let
            (
                (ref-U|INT:module{OuronetIntegersV2} U|INT)
                (ref-DPDC:module{DpdcV3} DPDC)
                (split:object{OuronetIntegersV2.NonceSplitter} (ref-U|INT::UC_NonceSplitter nonces amounts))
                (negative-nonces:[integer] (at "negative-nonces" split))
                (positive-nonces:[integer] (at "positive-nonces" split))
                (negative-counterparts:[integer] (at "negative-counterparts" split))
                (positive-counterparts:[integer] (at "positive-counterparts" split))
                (n0:integer (at 0 nonces))
                (a0:integer (at 0 amounts))
                (l1:integer (length nonces))
                (l2:integer (length amounts))
                (negatives:integer (length negative-nonces))
                (positives:integer (length positive-nonces))
                (isg:bool (and (= l1 1) (= l2 1)))                  
                (inn:bool (< n0 0))                                 
                (ong:bool (and (> negatives 0) (= positives 0)))    
                (onp:bool (and (> positives 0) (= negatives 0)))    
            )
            (cond
                ((UC_AndTruths [isg (not inn) cod son])                             (require-capability (DPSF|C>CREDIT-NONCE id n0)))
                ((UC_AndTruths [isg (not inn) cod (not son)])                       (require-capability (DPNF|C>CREDIT-NONCE id n0 a0)))
                ((UC_AndTruths [isg (not inn) (not cod) son])                       (require-capability (DPSF|C>DEBIT-NONCE account id n0 a0 wipe-mode)))
                ((UC_AndTruths [isg (not inn) (not cod) (not son)])                 (require-capability (DPNF|C>DEBIT-NONCE account id n0 a0 wipe-mode)))
                ((UC_AndTruths [isg inn cod son])                                   (require-capability (DPSF|C>CREDIT-FRAGMENT-NONCE id n0)))
                ((UC_AndTruths [isg inn cod (not son)])                             (require-capability (DPNF|C>CREDIT-FRAGMENT-NONCE id n0 a0)))
                ((UC_AndTruths [isg inn (not cod) son])                             (require-capability (DPSF|C>DEBIT-FRAGMENT-NONCE account id n0 a0 wipe-mode)))
                ((UC_AndTruths [isg inn (not cod) (not son)])                       (require-capability (DPNF|C>DEBIT-FRAGMENT-NONCE account id n0 a0 wipe-mode)))
                ((UC_AndTruths [(not isg) (not ong) onp cod son])                   (require-capability (DPSF|C>CREDIT-NONCES id nonces amounts)))
                ((UC_AndTruths [(not isg) (not ong) onp cod (not son)])             (require-capability (DPNF|C>CREDIT-NONCES id nonces amounts)))
                ((UC_AndTruths [(not isg) (not ong) onp (not cod) son])             (require-capability (DPSF|C>DEBIT-NONCES account id nonces amounts wipe-mode)))
                ((UC_AndTruths [(not isg) (not ong) onp (not cod) (not son)])       (require-capability (DPNF|C>DEBIT-NONCES account id nonces amounts wipe-mode)))
                ((UC_AndTruths [(not isg) ong cod son])                             (require-capability (DPSF|C>CREDIT-FRAGMENT-NONCES id nonces amounts)))
                ((UC_AndTruths [(not isg) ong cod (not son)])                       (require-capability (DPNF|C>CREDIT-FRAGMENT-NONCES id nonces amounts)))
                ((UC_AndTruths [(not isg) ong (not cod) son])                       (require-capability (DPSF|C>DEBIT-FRAGMENT-NONCES account id nonces amounts wipe-mode)))
                ((UC_AndTruths [(not isg) ong (not cod) (not son)])                 (require-capability (DPNF|C>DEBIT-FRAGMENT-NONCES account id nonces amounts wipe-mode)))
                ((UC_AndTruths [(not isg) (not ong) (not onp) cod son])             (require-capability (DPSF|C>CREDIT-HYBRID-NONCES id nonces amounts)))
                ((UC_AndTruths [(not isg) (not ong) (not onp) cod (not son)])       (require-capability (DPNF|C>CREDIT-HYBRID-NONCES id nonces amounts)))
                ((UC_AndTruths [(not isg) (not ong) (not onp) (not cod) son])       (require-capability (DPSF|C>DEBIT-HYBRID-NONCES account id nonces amounts)))
                ((UC_AndTruths [(not isg) (not ong) (not onp) (not cod) (not son)]) (require-capability (DPNF|C>DEBIT-HYBRID-NONCES account id nonces amounts)))
                (enforce false (format "Unreachable nonce/amount shape for {} {}" [nonces amounts]))
            )
            (if cod
                (ref-DPDC::XE_DeployAccountWNE account id son)
                true
            )
            (if (and (> negatives 0) (= positives 0))
                (XIv_MappedCreditOrDebitDPDC account id son negative-nonces negative-counterparts cod)
                (if (and (> positives 0) (= negatives 0))
                    (if son
                        (XIv_MappedCreditOrDebitDPDC account id son positive-nonces positive-counterparts cod)
                        (if cod
                            (XI_MappedUpdateOwnerNFT id positive-nonces account false)
                            (XI_MappedUpdateOwnerNFT id positive-nonces account true)
                        )
                    )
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
                (l:integer (length amounts))
                (fnc:integer (at 0 nonce-classes))
                (isg:bool (= l 1))
                (output-account:string
                    (if (!= fnc 0)
                        (ref-DPDC::GOV|DPDC|SC_NAME)
                        (ref-DPDC::UR_Verum5 id son)
                    )
                )
                (price:decimal (URCi_RegisterCollectablesPrice id son amounts))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (current-nonce:integer (ref-DPDC::UR_NoncesUsed id son))
                (nonces-to-be-created:[integer]
                    (take (- 0 l) (enumerate 0 (+ current-nonce l)))
                )
                (n0:integer (at 0 nonces-to-be-created))
                (a0:integer (at 0 amounts))
                (collectable-names:[string]
                    (if (= l 1)
                        [(XI_RegisterSingleNonce executor id son fnc (at 0 amounts) (at 0 input-nonce-datas) sft-set-mode)]
                        (XI_RegisterMultipleNonces executor id son nonce-classes amounts input-nonce-datas)
                    )
                )
            )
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
    (defun XI_RegisterMultipleNonces:[string]
        (
            executor:string
            id:string son:bool nonce-classes:[integer] amounts:[integer]
            input-nonce-datas:[object{DpdcUdcV2.DPDC|NonceData}]
        )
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
                    )
                )
                nonces
            )
        )
    )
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
(interface DpdcIssueV4
    @doc "Exposes Collectables Issue Functions"
    (defun URCi_IssueCollectionPrice:decimal (son:bool))
    (defun URCi_IssueCollectionStoa:decimal (son:bool))
    (defun URCi_IssueDigitalCollection:object{IgnisCollectorV4.OutputCumulator} (son:bool owner-account:string))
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
(module DPDC-I GOV
    @doc "DPDC-I is the Collectables Issue module of the DPDC family, implementing \
        \ DpdcIssueV2 and OuronetPolicyV2. Its flagship entrypoint C_IssueDigitalCollection \
        \ creates a new digital collection (SFT if son=true, else NFT): it charges IGNIS and \
        \ STOA usage fees, writes the collection record and its initial Verum role-chain via \
        \ DPDC, and auto-deploys owner and creator collection accounts with distinct default \
        \ role sets. URCi_ functions provide cost previews; it manages only its own policy \
        \ tables and gates issuance on owner-account ownership."
    (implements OuronetPolicyV2)
    (implements DpdcIssueV4)
    (defconst GOV|MD_DPDC-I                             (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-I_ADMIN)))
    (defcap GOV|DPDC-I_ADMIN ()                         (enforce-guard GOV|MD_DPDC-I))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DPDC-I|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-I|CALLER))
        (compose-capability (SECURE))
    )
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
    (defconst BAR                                       (CT_Bar))
    (defcap SECURE ()
        true
    )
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
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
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
                                [BAR]   
                                [ca]    
                                [oa]    
                                [oa]    
                                ca      
                                ca      
                                [ca oa] 
                                [ca]    
                                [ca]    
                                ca      
                                [BAR]   
                            )
                            (ref-DPDC-UDC::UDC_DPDC|VerumRoles 
                                [BAR]   
                                [oa]    
                                [oa]    
                                [oa]    
                                oa      
                                oa      
                                [oa] 
                                [oa]    
                                [oa]    
                                oa      
                                [BAR]   
                            )
                        )
                        (if (!= owner-account creator-account)
                            (ref-DPDC-UDC::UDC_DPDC|VerumRoles 
                                [BAR]   
                                [ca]    
                                [BAR]   
                                [oa]    
                                ca      
                                ca      
                                [ca oa] 
                                [ca]    
                                [ca]    
                                ca      
                                [BAR]   
                            )
                            (ref-DPDC-UDC::UDC_DPDC|VerumRoles 
                                [BAR]   
                                [oa]    
                                [BAR]   
                                [oa]    
                                oa      
                                oa      
                                [oa]    
                                [oa]    
                                [oa]    
                                oa      
                                [BAR]   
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
                    (ignis-price:decimal (URCi_IssueCollectionPrice son))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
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
                (if son
                    (if (!= executor executee)
                        (do
                            (ref-DPDC::XBv_DeployAccountSFT executor id
                                true    
                                false   
                                false   
                                true    
                                false   
                                false   
                                true    
                                false   
                                false   
                                false   
                                false   
                            )
                            (ref-DPDC::XBv_DeployAccountSFT executee id
                                false   
                                false   
                                true    
                                false   
                                true    
                                true    
                                true    
                                true    
                                true    
                                true    
                                false   
                            )
                        )
                        (ref-DPDC::XBv_DeployAccountSFT executor id
                            true    
                            false   
                            true    
                            true    
                            true    
                            true    
                            true    
                            true    
                            true    
                            true    
                            false   
                        )
                    )
                    (if (!= executor executee)
                        (do
                            (ref-DPDC::XBv_DeployAccountNFT executor id
                                false   
                                false   
                                true    
                                false   
                                false   
                                true    
                                false   
                                false   
                                false   
                                false   
                            )
                            (ref-DPDC::XBv_DeployAccountNFT executee id
                                false   
                                true    
                                false   
                                true    
                                true    
                                true    
                                true    
                                true    
                                true    
                                false   
                            )
                        )
                        (ref-DPDC::XBv_DeployAccountNFT executor id
                            false   
                            true    
                            true    
                            true    
                            true    
                            true    
                            true    
                            true    
                            true    
                            false   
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
(interface DpdcRolesV3
    @doc "Exposes Collectables Role Functions"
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
    (defun UEV_ExecutorIsCollectionOwner (executor:string id:string son:bool))
)
(module DPDC-R GOV
    @doc "DPDC-R is the Collectables Roles module of the DPDC family, implementing \
        \ DpdcRolesV2 and OuronetPolicyV2, managing the special roles on a collection's \
        \ accounts. Its C_ entrypoints toggle per-account roles (add-quantity, freeze, \
        \ exemption, burn, update, modify-creator, modify-royalties, transfer) and move \
        \ singleton roles (create, recreate, set-URI) between accounts. Each op is \
        \ owner-gated via DPDC::CAP_Owner plus role/state validators, ensures the target \
        \ account is deployed, then writes state and updates the Verum role-chain through \
        \ DPDC; URCi_ give IGNIS cost previews."
    (implements OuronetPolicyV2)
    (implements DpdcRolesV3)
    (defconst GOV|MD_DPDC-R                             (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-R_ADMIN)))
    (defcap GOV|DPDC-R_ADMIN ()                         (enforce-guard GOV|MD_DPDC-R))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DPDC-R|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-R|CALLER))
        (compose-capability (SECURE))
    )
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
    (defconst BAR                                       (CT_Bar))
    (defcap SECURE ()
        true
    )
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
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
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
    (defun XI_ToggleFreezeAccount (id:string son:bool account:string toggle:bool)
        (require-capability (DPDC|C>FRZ-ACC id son account toggle))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::XE_U|Frozen id son account toggle)
            (ref-DPDC::XE_U|VerumRoles id son 1 toggle account)
        )
    )
    (defun XI_ToggleExemptionRole (id:string son:bool account:string toggle:bool)
        (require-capability (DPDC|C>TG_EXEMPTION-R id son account toggle))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::XE_U|Exemption id son account toggle)
            (ref-DPDC::XE_U|VerumRoles id son 2 toggle account)
        )
    )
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
;; DpdcManagementV3: already deployed and unchanged -- see LIVE_INTERFACES

(module DPDC-MNG GOV
    @doc "Management module for the DPDC collectables (NFT/SFT) family, implementing \
        \ DpdcManagementV2 and OuronetPolicyV2. Its client entrypoints let a collectable \
        \ owner control specs and roles (C_Control, C_TogglePause), credit supply \
        \ (C_AddQuantity for SFTs, C_RespawnNFT), and debit/burn/wipe holdings (C_BurnSFT, \
        \ C_BurnNFT, C_WipeSlim, C_WipeNonce, plus multi-nonce wipes). It only operates on \
        \ Class-0 nonces, updates nonce supplies via DPDC-C, guards the DPDC system account \
        \ against wiping collateral backing outstanding fragments, and returns IGNIS gas \
        \ cumulators."
    (implements OuronetPolicyV2)
    (implements DpdcManagementV3)
    (defconst GOV|MD_DPDC-MNG                           (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-MNG_ADMIN)))
    (defcap GOV|DPDC-MNG_ADMIN ()                       (enforce-guard GOV|MD_DPDC-MNG))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DPDC-MNG|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-MNG|CALLER))
        (compose-capability (SECURE))
    )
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
    (defconst BAR                                       (CT_Bar))
    (defconst WIPE-SLICE-MAX-NONCES                     500
        "Hydra wipe: max nonces per <Cp_WipeSlice> tx. UI SEED + generous backstop, NOT the \
        \ optimizer — the UI /local-simulates each slice and adds slices when one does not fit; \
        \ the node gas meter is the real enforcement (an oversized slice aborts atomically). \
        \ CALIBRATED REPL/Kursan/DPDC-scale-wipe.repl: measured 952.4 gas per nonce wiped => ~2091 nonces fit a \
        \ 2,000,000-gas tx. Set well under that because the probe used the LIGHTEST possible \
        \ nonces (zero URI data, no metadata); real nonces carry more payload per row.")
    (defcap SECURE ()
        true
    )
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
    (defcap DPDC-MNG|C>ADD-QUANTITY (account:string id:string nonce:integer amount:integer)
        @event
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
            (enforce
                (not (and (UC_IzEquityCollectionId id) (= nonce 1)))
                (format "{} is an EQUITY collection: its share count changes only through EQUITY::C_IssueShares / C_RetireShares"
                    [id])
            )
            (ref-DALOS::CAP_EnforceAccountOwnership account)
            (ref-DPDC::UEV_AccountAddQuantityState id account true)
            (compose-capability (P|DPDC-MNG|CALLER))
        )
    )
    (defcap DPDC-MNG|C>BURN-SFT (account:string id:string nonce:integer amount:integer)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (enforce
                (not (and (UC_IzEquityCollectionId id) (= nonce 1)))
                (format "{} is an EQUITY collection: its share count changes only through EQUITY::C_IssueShares / C_RetireShares"
                    [id])
            )
            (ref-DPDC::UEV_AccountBurnState id true account true)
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
            (ref-DPDC::UEV_AccountFreezeState id true account true)
            (ref-DPDC::UEV_CanWipeON id true)
            (compose-capability (DPDC-MNG|C>REMOVE-CLASS-ZERO-NONCES account id true nonces amounts))
        )
    )
    (defcap DPDC-MNG|C>RESPAWN-NFT (account:string id:string nonce:integer)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership account)
            (ref-DPDC::UEV_AccountCreateState id false account true)
            (ref-DPDC::UEV_NftNonceExistance id nonce false)
            (compose-capability (P|DPDC-MNG|CALLER))
        )
    )
    (defcap DPDC-MNG|C>BURN-NFT (account:string id:string nonce:integer)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_id id false)
            (ref-DPDC::UEV_AccountBurnState id false account true)
            (ref-DPDC::UEV_NftNonceExistance id nonce true)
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
            (ref-DPDC::UEV_AccountFreezeState id false account true)
            (ref-DPDC::UEV_CanWipeON id false)
            (compose-capability (DPDC-MNG|C>REMOVE-CLASS-ZERO-NONCES account id false nonces amounts))
        )
    )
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
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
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
    (defun URCi_WipeCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool removable-nonces-obj:object{DpdcManagementV3.RemovableNonces})
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (no-of-nonces:integer (length (at "r-nonces" removable-nonces-obj)))
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (*  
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
    (defun URCi_Control:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_Control (Big if son else Biggest, on owner-konto)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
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
                (owner:string (ref-DPDC::UR_OwnerKonto id son))
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_WipeNonce" "setup")
                        (ref-IGNIS::UC_IgnisPrice "DPNF|C_WipeNonce" "setup"))
                owner (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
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
    (defun XI_TogglePause (id:string son:bool toggle:bool)
        (require-capability (DPDC-MNG|S>TG_PAUSE id son toggle))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::XE_U|IsPaused id son toggle)
        )
    )
    (defun XI_IncreaseClassZeroSemiFungible (account:string id:string nonce:integer amount:integer)
        (require-capability (DPDC-MNG|C>ADD-QUANTITY account id nonce amount))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (nonce-supply:integer (ref-DPDC::UR_NonceSupply id true nonce))
            )
            (ref-DPDC-C::XB_CreditSFT-Nonce account id nonce amount)
            (ref-DPDC::XE_U|NonceSupply id nonce (+ amount nonce-supply))
        )
    )
    (defun XI_DecreaseClassZeroSemiFungibles
        (account:string id:string nonces:[integer] amounts:[integer] wipe-mode:bool)
        @doc "Only Positive, Class 0 Nonces can be burned directly with this function \
            \ Negative (Fragment Nonces) and Class Non-0 Nonces (Set Nonces) are protected by direct burning."
        (require-capability (DPDC-MNG|C>IZ-CLASS-ZERO id true nonces))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (l1:integer (length nonces))
            )
            (if (= l1 1)
                (ref-DPDC-C::XE_DebitSFT-Nonce account id (at 0 nonces) (at 0 amounts) wipe-mode)
                (ref-DPDC-C::XE_DebitSFT-Nonces account id nonces amounts wipe-mode)
            )
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (nonce:integer (at idx nonces))
                            (amount:integer (at idx amounts))
                            (nonce-supply:integer (ref-DPDC::UR_NonceSupply id true nonce))
                        )
                        (ref-DPDC::XE_U|NonceSupply id nonce (- nonce-supply amount))
                    )
                )
                (enumerate 0 (- l1 1))
            )
        )
    )
    (defun XI_DecreaseClassZeroNonFungibles
        (account:string id:string nonces:[integer] wipe-mode:bool)
        (require-capability (DPDC-MNG|C>IZ-CLASS-ZERO id false nonces))
        (let
            (
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (l1:integer (length nonces))
            )
            (if (= l1 1)
                (ref-DPDC-C::XE_DebitNFT-Nonce account id (at 0 nonces) 1 wipe-mode)
                (ref-DPDC-C::XE_DebitNFT-Nonces account id nonces (make-list l1 1) wipe-mode)
            )
        )
    )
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
            (XI_DecreaseClassZeroSemiFungibles executor id [nonce] [amount] false)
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
            (XI_DecreaseClassZeroSemiFungibles executee id [nonce] [amount] true)
            (URCi_WipeSlim id)
        )
    )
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
            (XI_DecreaseClassZeroNonFungibles executor id [nonce] false)
            (URCi_BurnNFT id)
        )
    )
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
                    (XI_DecreaseClassZeroSemiFungibles executee id viable-nonces viable-amounts true)
                )
                (with-capability (DPDC-MNG|C>WIPE-NFT-NONCES executee id viable-nonces)
                    (XI_DecreaseClassZeroNonFungibles executee id viable-nonces true)
                )
            )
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
                    (XI_DecreaseClassZeroSemiFungibles account id viable-nonces viable-amounts true)
                )
                (with-capability (DPDC-MNG|C>WIPE-NFT-NONCES account id viable-nonces)
                    (XI_DecreaseClassZeroNonFungibles account id viable-nonces true)
                )
            )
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
(interface DpdcTransferV3
    @doc "Exposes Collectables Transfer Functions"
    (defschema AggregatedRoyalties
        creators:[string]
        ignis-royalties:[decimal]
    )
    (defun UC_AndTruths:bool (truths:[bool]))
    (defun URC_TransferRoleChecker:bool (id:string son:bool sender:string))
    (defun URC_SummedIgnisRoyalty:decimal (sender:string id:string son:bool nonces:[integer] amounts:[integer]))
    (defun URC_TotalTransferPrice:decimal (id:string son:bool nonces:[integer] amounts:[integer]))
    (defun URCi_MultiTransferCumulator:object{IgnisCollectorV4.OutputCumulator} (ids:[string] sons:[bool] sender:string receiver:string nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun URCi_RepurposeCollectable:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool amounts:[integer]))
    (defun URCi_BulkTransferCumulator:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool sender:string receiver-lst:[string] nonces-array:[[integer]] amounts-array:[[integer]])
    )
    (defun UEV_TransferRoles (id:string son:bool sender:string receiver:string))
    (defun UEV_TransferRoleChecker (trc:bool s:bool r:bool))
    (defun UEV_AmountsForTransfer (id:string son:bool nonces:[integer] amounts:[integer]))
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
    (defun UC_AggregateRoyalties:object{AggregatedRoyalties} (creators:[string] id-ignis-royalties:[decimal]))
    (defun UC_CleanseAggregatedRoyalties:object{AggregatedRoyalties} (agg:object{AggregatedRoyalties}))
)
(module DPDC-T GOV
    @doc "Transfer module for the DPDC collectables (NFT/SFT) family, implementing \
        \ DpdcTransferV2 and OuronetPolicyV2. Client entrypoints move native and fragment \
        \ nonces between accounts: C_Transfer (multi id/son, single receiver), \
        \ C_BulkTransfer (one id/son, many receivers), and C_RepurposeCollectable. It \
        \ enforces transfer roles, pause/freeze states, transferability and account \
        \ ownership, computes and collects IGNIS creator royalties \
        \ (C_IgnisRoyaltyCollector), and returns IGNIS gas cumulators."
    (implements OuronetPolicyV2)
    (implements DpdcTransferV3)
    (defconst GOV|MD_DPDC-T                             (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-T_ADMIN)))
    (defcap GOV|DPDC-T_ADMIN ()                         (enforce-guard GOV|MD_DPDC-T))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DPDC-T|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-T|CALLER))
        (compose-capability (SECURE))
    )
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
    (defconst BAR                                       (CT_Bar))
    (defcap SECURE ()
        true
    )
    (defcap IGNIS|C>NO-ROYALTY ()
        true
    )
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
            (ref-U|INT::UEV_UniformList [l1 l2 l3 l4])
            (if (and method (ref-DALOS::UR_AccountType receiver))
                (ref-DALOS::CAP_EnforceAccountOwnership receiver)
                true
            )
            (ref-DALOS::CAP_EnforceAccountOwnership sender)
            (ref-DALOS::UEV_EnforceTransferability sender receiver method)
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
                    (map
                        (lambda (idx:integer) (at idx agg-creators))
                        non-zero-indices
                    )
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
                (l:integer (length receiver-lst))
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
    (defun UEV_TransferRoles (id:string son:bool sender:string receiver:string)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (trc:bool (URC_TransferRoleChecker id son sender))
                (s:bool (ref-DPDC::UR_CA|R-Transfer id son sender))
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
    (defun XI_TransferNonces (id:string son:bool sender:string receiver:string nonces:[integer] amounts:[integer])
        (let
            (
                (ref-U|INT:module{OuronetIntegersV2} U|INT)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (split:object{OuronetIntegersV2.NonceSplitter} (ref-U|INT::UC_NonceSplitter nonces amounts))
                (negative-nonces:[integer] (at "negative-nonces" split))
                (positive-nonces:[integer] (at "positive-nonces" split))
                (negative-counterparts:[integer] (at "negative-counterparts" split))
                (positive-counterparts:[integer] (at "positive-counterparts" split))
                (n0:integer (at 0 nonces))
                (a0:integer (at 0 amounts))
                (l1:integer (length nonces))
                (l2:integer (length amounts))
                (negatives:integer (length negative-nonces))
                (positives:integer (length positive-nonces))
                (isg:bool (and (= l1 1) (= l2 1)))                  
                (inn:bool (< n0 0))                                 
                (ong:bool (and (> negatives 0) (= positives 0)))    
                (onp:bool (and (> positives 0) (= negatives 0)))    
            )
            (cond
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
    (defun XI_IgnisTransfer (sender:string receiver:string ta:decimal)
        (require-capability (IGNIS|C>ROYALTY sender receiver ta))
        (XI_IgnisDebit sender ta)
        (XI_IgnisCredit receiver ta)
    )
    (defun XI_IgnisCredit (receiver:string ta:decimal)
        (require-capability (IGNIS|C>CREDIT receiver))
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::XB_UpdateBalance receiver false (+ (ref-DALOS::UR_TF_AccountSupply receiver false) ta))
        )
    )
    (defun XI_IgnisDebit (sender:string ta:decimal)
        (require-capability (IGNIS|C>DEBIT sender ta))
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::XB_UpdateBalance sender false (- (ref-DALOS::UR_TF_AccountSupply sender false) ta))
        )
    )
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
            (let
                (
                    (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                    (l:integer (length nonces))
                )
                (if (= l 1)
                    (let
                        (
                            (nonce:integer (at 0 nonces))
                            (amount:integer (at 0 amounts))
                        )
                        (if son
                            (ref-DPDC-C::XE_DebitSFT-Nonce executee id nonce amount true)
                            (ref-DPDC-C::XE_DebitNFT-Nonce executee id nonce amount true)
                        )
                        (if son
                            (ref-DPDC-C::XB_CreditSFT-Nonce repurpose-to id nonce amount)
                            (ref-DPDC-C::XB_CreditNFT-Nonce repurpose-to id nonce amount)
                        )
                    )
                    (do
                        (if son
                            (ref-DPDC-C::XE_DebitSFT-Nonces executee id nonces amounts true)
                            (ref-DPDC-C::XE_DebitNFT-Nonces executee id nonces amounts true)
                        )
                        (if son
                            (ref-DPDC-C::XB_CreditSFT-Nonces repurpose-to id nonces amounts)
                            (ref-DPDC-C::XB_CreditNFT-Nonces repurpose-to id nonces amounts)
                        )
                    )
                )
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
                (ivgz:bool (ref-IGNIS::URC_IsVirtualGasZero))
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

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/08_DPDC-S.pact ==========
(interface DpdcSetsV3
    @doc "Exposes Collectables Set related Functions"
    (defun UR_Set:object{DpdcUdcV2.DPDC|Set} (id:string son:bool set-class:integer))
    (defun URC_SetExists:bool (id:string son:bool set-class:integer))
    (defun UR_SetClass:integer (id:string son:bool set-class:integer))
    (defun UR_SetName:string (id:string son:bool set-class:integer))
    (defun UR_SetMultiplier:decimal (id:string son:bool set-class:integer))
    (defun UR_NonceOfSet:integer (id:string set-class:integer))
    (defun UR_IzSetActive:bool (id:string son:bool set-class:integer))
    (defun UR_IzSetPrimordial:bool (id:string son:bool set-class:integer))
    (defun UR_IzSetComposite:bool (id:string son:bool set-class:integer))
    (defun UR_PSD:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}] (id:string son:bool set-class:integer))
    (defun UR_CSD:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}] (id:string son:bool set-class:integer))
    (defun UR_SetNonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool set-class:integer))
    (defun UR_SetSplitData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool set-class:integer))
    (defun URC_N|Score:decimal (id:string son:bool nonce:integer))
    (defun URC_PrimordialOrComposite:[bool] (id:string son:bool set-class:integer))
    (defun URC_NoncesSummedScore:decimal (id:string son:bool nonces:[integer]))
    (defun URC_SemiFungibleConstituents:[integer] (id:string set-class:integer))
    (defun URCv_NonFungibleConstituents:[integer] (id:string nonce:integer))
    (defun URCi_MakeSemiFungibleSet:object{IgnisCollectorV4.OutputCumulator} (account:string id:string nonces:[integer] how-many-sets:integer))
    (defun URCi_BreakSemiFungibleSet:object{IgnisCollectorV4.OutputCumulator} (account:string id:string nonce:integer how-many-sets:integer))
    (defun URCi_MakeNonFungibleSet:object{IgnisCollectorV4.OutputCumulator} (account:string id:string nonces:[integer]))
    (defun URCi_BreakNonFungibleSet:object{IgnisCollectorV4.OutputCumulator} (account:string id:string nonce:integer))
    (defun URCi_DefinePrimordialSet:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_DefineCompositeSet:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_DefineHybridSet:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_EnableSetClassFragmentation:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_ToggleSet:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_RenameSet:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun UEV_PrimordialSetDefinition (id:string son:bool set-definition:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]))
    (defun UEV_PrimordialSetElement (son:bool element:object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}))
    (defun UEV_CompositeSetDefinition (id:string son:bool set-definition:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}]))
    (defun UEV_SetClass (id:string son:bool set-class:integer))
    (defun UEV_IzSetClassFragmented:bool (id:string son:bool set-class:integer))
    (defun UEV_Fragmentation (id:string son:bool set-class:integer))
    (defun UEV_SetActiveState (id:string son:bool set-class:integer state:bool))
    (defun UEV_NoncesForSetClass (id:string son:bool nonces:[integer] set-class:integer))
    (defun UEV_Primordial (nonces:[integer] psd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]))
    (defun UEV_Composite (id:string son:bool nonces:[integer] csd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}]))
    (defun XB_U|NonceOrSplitData (id:string son:bool set-class:integer nos:bool nd:object{DpdcUdcV2.DPDC|NonceData}))
    (defun C_MakeSemiFungibleSet:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string nonces:[integer] set-class:integer how-many-sets:integer))
    (defun CC_BreakSemiFungibleSet:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string nonce:integer how-many-sets:integer))
    (defun C_MakeNonFungibleSet:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string nonces:[integer] set-class:integer))
    (defun C_BreakNonFungibleSet:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string nonce:integer))
    (defun C_DefinePrimordialSet:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string id:string son:bool set-name:string score-multiplier:decimal
            set-definition:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]
            ind:object{DpdcUdcV2.DPDC|NonceData}
        )
    )
    (defun C_DefineCompositeSet:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string id:string son:bool set-name:string score-multiplier:decimal
            set-definition:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}]
            ind:object{DpdcUdcV2.DPDC|NonceData}
        )
    )
    (defun C_DefineHybridSet:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string id:string son:bool set-name:string score-multiplier:decimal
            primordial-sd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]
            composite-sd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}]
            ind:object{DpdcUdcV2.DPDC|NonceData}
        )
    )
    (defun C_EnableSetClassFragmentation:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string id:string son:bool set-class:integer
            fragmentation-ind:object{DpdcUdcV2.DPDC|NonceData}
        )
    )
    (defun C_ToggleSet:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string son:bool set-class:integer toggle:bool))
    (defun C_RenameSet:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string son:bool set-class:integer new-name:string))
    (defun UC_FirstNoncesFromPSD:[integer] (psd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]))
    (defun UEV_ExecutorIsCollectionOwner (executor:string id:string son:bool))
    (defun UEV_ScoreMultiplier (new-multiplier:decimal))
    (defun URH_NonceListFromCSD:[integer] (id:string csd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}]))
)
(module DPDC-S GOV
    @doc "DPDC-S is the Sets module of the DPDC collectables family, managing groups of \
        \ nonces composed into higher-order set-classes. It stores set definitions in \
        \ DPSF/DPNF SetsTables (Primordial, Composite, or Hybrid, each with a \
        \ score-multiplier). Owners define set-classes via \
        \ C_DefinePrimordialSet/C_DefineCompositeSet/C_DefineHybridSet and can enable \
        \ fragmentation, toggle and rename them. Users compose and decompose via \
        \ C_MakeSemiFungibleSet/CC_BreakSemiFungibleSet (SFT, quantity) and \
        \ C_MakeNonFungibleSet/C_BreakNonFungibleSet (NFT, minting/burning a set nonce whose \
        \ score sums its constituents)."
    (implements OuronetPolicyV2)
    (implements DpdcSetsV3)
    (defconst GOV|MD_DPDC-S                             (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-S_ADMIN)))
    (defcap GOV|DPDC-S_ADMIN ()                         (enforce-guard GOV|MD_DPDC-S))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DPDC-S|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-S|CALLER))
        (compose-capability (SECURE))
    )
    (defcap P|DPDC-S|REMOTE-GOV ()
        @doc "DPDC Remote Governor Capability"
        true
    )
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
        (with-capability (GOV|DPDC-S_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPDC-S_ADMIN)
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|DPDC-S_ADMIN)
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
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
        (with-capability (GOV|DPDC-S_ADMIN)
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
                (ref-P|DPDC-T:module{OuronetPolicyV2} DPDC-T)
                (mg:guard (create-capability-guard (P|DPDC-S|CALLER)))
            )
            (ref-P|DPDC::P|A_Add
                "DPDC-S|RemoteDpdcGov"
                (create-capability-guard (P|DPDC-S|REMOTE-GOV))
            )
            (ref-P|DPDC::P|A_AddIMP mg)
            (ref-P|DPDC-C::P|A_AddIMP mg)
            (ref-P|DPDC-T::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst MAX_SET_DEFINITION_SIZE 20)
    (deftable DPSF|SetsTable:{DpdcUdcV2.DPDC|Set})                
    (deftable DPNF|SetsTable:{DpdcUdcV2.DPDC|Set})                
    (defcap SECURE ()
        true
    )
    (defcap DPDC-S|C>MAKE (id:string son:bool nonces:[integer] set-class:integer how-many-sets:integer)
        @event
        (enforce (URC_SetExists id son set-class)
            (format "Set-Class {} does not exist for this DPDC" [set-class]))
        (let
            (
                (iz-active:bool (UR_IzSetActive id son set-class))
            )
            (enforce iz-active (format "Set-Class {} is not active for Set Composition" [set-class]))
            (enforce (> how-many-sets 0) "How-Many-Sets must be a positive, non-zero integer")
            (UEV_NoncesForSetClass id son nonces set-class)
            (compose-capability (P|DPDC-S|CALLER))
            (compose-capability (P|DPDC-S|REMOTE-GOV))
        )
    )
    (defcap DPDC-S|C>BREAK (id:string son:bool nonce:integer how-many-sets:integer)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (nonce-class:integer (ref-DPDC::UR_NonceClass id son nonce))
            )
            (enforce (!= nonce-class 0) "Only Class Non-0 Nonces can be broken Down")
            (enforce (> how-many-sets 0) "How-Many-Sets must be a positive, non-zero integer")
            (compose-capability (P|DPDC-S|CALLER))
            (compose-capability (P|DPDC-S|REMOTE-GOV))
        )
    )
    (defcap DPDC-S|C>DEFINE-PRIMORDIAL
        (
            id:string son:bool score-multiplier:decimal
            set-definition:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]
            ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        @event
        (UEV_PrimordialSetDefinition id son set-definition)
        (UEV_ScoreMultiplier score-multiplier)     
        (compose-capability (DPDC-S|CX>DEFINE id son ind))
    )
    (defcap DPDC-S|C>DEFINE-COMPOSITE
        (
            id:string son:bool score-multiplier:decimal
            set-definition:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}]
            ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        @event
        (UEV_CompositeSetDefinition id son set-definition)
        (UEV_ScoreMultiplier score-multiplier)     
        (compose-capability (DPDC-S|CX>DEFINE id son ind))
    )
    (defcap DPDC-S|C>DEFINE-HYBRID
        (
            id:string son:bool score-multiplier:decimal
            primordial-sd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]
            composite-sd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}]
            ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        @event
        (UEV_PrimordialSetDefinition id son primordial-sd)
        (UEV_CompositeSetDefinition id son composite-sd)
        (UEV_ScoreMultiplier score-multiplier)     
        (compose-capability (DPDC-S|CX>DEFINE id son ind))
    )
    (defcap DPDC-S|CX>DEFINE (id:string son:bool ind:object{DpdcUdcV2.DPDC|NonceData})
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
            )
            (ref-DPDC::CAP_Owner id son)
            (ref-DPDC-C::UEV_NonceDataForCreation ind)
            (compose-capability (P|SECURE-CALLER))
        )
    )
    (defcap DPDC-S|C>ENABLE-FRAGMENTATION
        (
            id:string son:bool set-class:integer
            fragmentation-ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (iz-fragmented:bool (UEV_IzSetClassFragmented id son set-class))
            )
            (enforce (not iz-fragmented) "Set Class must not be fragmented in order to enable fragmentation for it !")
            (UEV_SetClass id son set-class)
            (UEV_SetActiveState id son set-class true)
            (ref-DPDC::CAP_Owner id son)
            (ref-DPDC-C::UEV_NonceDataForCreation fragmentation-ind)
            (compose-capability (SECURE))
        )
    )
    (defcap DPDC-S|C>TOGGLE (id:string son:bool set-class:integer toggle:bool)
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (UEV_SetActiveState id son set-class (not toggle))
            (ref-DPDC::CAP_Owner id son)
            (compose-capability (SECURE))
        )
    )
    (defcap DPDC-S|C>RENAME (id:string son:bool set-class:integer new-name:string)
        @event
        (enforce (URC_SetExists id son set-class)
            (format "Set-Class {} does not exist for this DPDC" [set-class]))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (current-name:string (UR_SetName id son set-class))
            )
            (enforce (!= new-name current-name) (format "The Set Name of <{}> must be different from the current name of <{}> for operation" [new-name current-name]))
            (UEV_SetActiveState id son set-class true)
            (ref-DPDC::CAP_Owner id son)
            (compose-capability (SECURE))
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
    (defun CT_EmptyCumulator ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )
    (defun UC_FirstNoncesFromPSD:[integer] (psd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}])
        @doc "Returns a list of Nonces that composed the PSD, only works for SFTs, \
            \ since the 1st Nonce of the <allowed-nonces> is used"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (fold
                (lambda
                    (acc:[integer] idx:integer)
                    (let
                        (
                            (element:object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition} (at idx psd))
                            (allowed-nonces:[integer] (at "allowed-nonces" element))
                            (first-allowed-nonce:integer (at 0 allowed-nonces))
                        )
                        (ref-U|LST::UC_AppL acc first-allowed-nonce)
                    )
                )
                []
                (enumerate 0 (- (length psd) 1))
            )
        )
    )
    (defun UR_Set:object{DpdcUdcV2.DPDC|Set} (id:string son:bool set-class:integer)
        (if son
            (read DPSF|SetsTable (concat [id BAR (format "{}" [set-class])]))
            (read DPNF|SetsTable (concat [id BAR (format "{}" [set-class])]))
        )
    )
    (defun URC_SetExists:bool (id:string son:bool set-class:integer)
        @doc "True when the <set-class> row exists for <id>. TOTAL: answers FALSE for a missing \
            \ row instead of aborting. UR_Set cannot do this -- it is a bare <read>, and every \
            \ set reader funnels through it, so a set-class that does not exist dies in the \
            \ reader before any guard written for it can speak. Set classes are 1-BASED, which \
            \ makes 0 the likeliest caller error and puts it squarely in that mute case. \
            \ Added 2026-09-17 for DEFECT-LEDGER G-44/G-45; URC_TripletExists is the precedent."
        (let
            (
                (k:string (concat [id BAR (format "{}" [set-class])]))
            )
            (if son
                (with-default-read DPSF|SetsTable k
                    { "set-name" : BAR } { "set-name" := sn } (!= sn BAR))
                (with-default-read DPNF|SetsTable k
                    { "set-name" : BAR } { "set-name" := sn } (!= sn BAR))
            )
        )
    )
    (defun UR_SetClass:integer (id:string son:bool set-class:integer)
        (at "set-class" (UR_Set id son set-class))
    )
    (defun UR_SetName:string (id:string son:bool set-class:integer)
        (at "set-name" (UR_Set id son set-class))
    )
    (defun UR_SetMultiplier:decimal (id:string son:bool set-class:integer)
        (at "set-score-multiplier" (UR_Set id son set-class))
    )
    (defun UR_NonceOfSet:integer (id:string set-class:integer)
        (at "nonce-of-set" (UR_Set id true set-class))
    )
    (defun UR_IzSetActive:bool (id:string son:bool set-class:integer)
        (at "iz-active" (UR_Set id son set-class))
    )
    (defun UR_IzSetPrimordial:bool (id:string son:bool set-class:integer)
        (at "iz-primordial" (UR_Set id son set-class))
    )
    (defun UR_IzSetComposite:bool (id:string son:bool set-class:integer)
        (at "iz-composite" (UR_Set id son set-class))
    )
    (defun UR_PSD:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]
        (id:string son:bool set-class:integer)
        (at "primordial-set-definition" (UR_Set id son set-class))
    )
    (defun UR_CSD:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}] 
        (id:string son:bool set-class:integer)
        (at "composite-set-definition" (UR_Set id son set-class))
    )
    (defun UR_SetNonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool set-class:integer)
        (at "nonce-data" (UR_Set id son set-class))
    )
    (defun UR_SetSplitData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool set-class:integer)
        (at "split-data" (UR_Set id son set-class))
    )
    (defun URC_N|Score:decimal (id:string son:bool nonce:integer)
        @doc "Cooked score reader: applies the Set-Class multiplier (for Set-member nonces) and the \
            \ 1/1000 fragment split (for negative/fragment nonces) to a nonce's raw stored score. \
            \ DPDC Audit #19H: the -1.0 <unscored> sentinel is now checked once, on the untouched raw \
            \ value, before any multiply/divide — the previous per-branch checks either omitted the \
            \ check entirely (fragment arms) or compared against the wrong constant (-1000.0 instead \
            \ of -1.0, a copy-paste leftover), letting the sentinel leak through as a real negative \
            \ score in 3 of the 4 branches."
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (nonce-class:integer (ref-DPDC::UR_NonceClass id son nonce))
                (raw-nonce-score:decimal (ref-DPDC::UR_N|RawScore (ref-DPDC::UR_NativeNonceData id son (abs nonce))))
            )
            (if (= raw-nonce-score -1.0)
                0.0
                (if (= nonce-class 0)
                    (if (< nonce 0)
                        (/ raw-nonce-score 1000.0)
                        raw-nonce-score
                    )
                    (let
                        (
                            (multiplier:decimal (UR_SetMultiplier id son nonce-class))
                            (multiplied-score:decimal (* raw-nonce-score multiplier))
                        )
                        (if (< nonce 0)
                            (/ multiplied-score 1000.0)
                            multiplied-score
                        )
                    )
                )
            )
        )
    )
    (defun URC_PrimordialOrComposite:[bool] (id:string son:bool set-class:integer)
        (UEV_SetClass id son set-class)
        [
            (UR_IzSetPrimordial id son set-class)
            (UR_IzSetComposite id son set-class)
        ]
    )
    (defun URC_NoncesSummedScore:decimal (id:string son:bool nonces:[integer])
        @doc "Bakes a new NFT set instance's own raw score from the RAW (unmultiplied) scores of its \
            \ constituent nonces -- deliberately via UR_N|RawScore, not the multiplier-applying \
            \ URC_N|Score. DPDC Audit #52L: confirmed intentional design, owner-verified against real \
            \ mainnet Bloodshed set-NFT scores. A set-class's own score-multiplier is meant to apply \
            \ exactly once, at that set's own level, when ITS score is later read (via URC_N|Score) -- \
            \ not per-constituent here at Make-time. For a Composite/Hybrid set whose constituent is \
            \ itself a previously-Made, already-multiplied set instance from another set-class, this \
            \ correctly sums that constituent's pre-multiplier raw value, so multipliers don't compound \
            \ across nested sets."
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (summed-score:decimal
                    (fold
                        (lambda
                            (acc:decimal idx:integer)
                            (+ acc (ref-DPDC::UR_N|RawScore (ref-DPDC::UR_NativeNonceData id son (at idx nonces))))
                        )
                        0.0
                        (enumerate 0 (- (length nonces) 1))
                    )
                )
            )
            (if (< summed-score 0.0)
                0.0
                summed-score
            )
        )
    )
    (defun URC_SemiFungibleConstituents:[integer] (id:string set-class:integer)
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (psd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}] (UR_PSD id true set-class))
                (csd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}] (UR_CSD id true set-class))
                (npsd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}] (ref-DPDC-UDC::UDC_NoPrimordialSet))
                (ncsd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}] (ref-DPDC-UDC::UDC_NoCompositeSet))
                (l-psd:integer
                    (if (= psd npsd)
                        0
                        (length psd)
                    )
                )
                (l-csd:integer
                    (if (= csd ncsd)
                        0
                        (length csd)
                    )
                )
            )
            (if (= l-psd 0)
                (URH_NonceListFromCSD id csd)
                (if (= l-csd 0)
                    (UC_FirstNoncesFromPSD psd)
                    (+ (UC_FirstNoncesFromPSD psd) (URH_NonceListFromCSD id csd))
                )
            )
        )
    )
    (defun URH_NonceListFromCSD:[integer] (id:string csd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}])
        @doc "Returns a list of Nonces that composed the CSD, only works for SFTs \
            \ since SFTs save the Nonce of the Set Class"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (fold
                (lambda
                    (acc:[integer] idx:integer)
                    (let
                        (
                            (element:object{DpdcUdcV2.DPDC|AllowedClassForSetPosition} (at idx csd))
                            (allowed-sclass:integer (at "allowed-sclass" element))
                            (nonce-of-set:integer (UR_NonceOfSet id allowed-sclass))
                        )
                        (ref-U|LST::UC_AppL acc nonce-of-set)
                    )
                )
                []
                (enumerate 0 (- (length csd) 1))
            )
        )
    )
    (defun URCv_NonFungibleConstituents:[integer] (id:string nonce:integer)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (nonce-class:integer (ref-DPDC::UR_NonceClass id false nonce))
            )
            (enforce (!= nonce-class 0) "Invalid NFT Nonce to Read Constituents")
            (ref-DPDC::UR_N|Composition (ref-DPDC::UR_NativeNonceData id false nonce))
        )
    )
    (defun URCi_MakeSemiFungibleSet:object{IgnisCollectorV4.OutputCumulator}
        (account:string id:string nonces:[integer] how-many-sets:integer)
        @doc "Cost preview for C_MakeSemiFungibleSet: only the account->DPDC set-element transfer \
            \ is billed (the XB_CreditSFT-Nonce write's cumulator is discarded). Purely derived."
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
            )
            (ref-DPDC-T::URCi_MultiTransferCumulator
                [id] [true] account dpdc [nonces] [(make-list (length nonces) how-many-sets)])
        )
    )
    (defun URCi_BreakSemiFungibleSet:object{IgnisCollectorV4.OutputCumulator}
        (account:string id:string nonce:integer how-many-sets:integer)
        @doc "Cost preview for CC_BreakSemiFungibleSet: account->DPDC set transfer + DPDC->account \
            \ constituents release (the XE_DebitSFT-Nonce burn is discarded). Purely derived."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
                (constituents:[integer]
                    (URC_SemiFungibleConstituents id (ref-DPDC::UR_NonceClass id true nonce)))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPDC-T::URCi_MultiTransferCumulator [id] [true] account dpdc [[nonce]] [[how-many-sets]])
                    (ref-DPDC-T::URCi_MultiTransferCumulator [id] [true] dpdc account [constituents] [(make-list (length constituents) how-many-sets)])
                ]
                []
            )
        )
    )
    (defun URCi_MakeNonFungibleSet:object{IgnisCollectorV4.OutputCumulator}
        (account:string id:string nonces:[integer])
        @doc "Cost preview for C_MakeNonFungibleSet: account->DPDC transfer + creation of the new \
            \ set nonce + DPDC->account transfer of that new nonce. Purely derived."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPDC-T::URCi_MultiTransferCumulator [id] [false] account dpdc [nonces] [(make-list (length nonces) 1)])
                    (ref-DPDC-C::URCi_CreateNewNonces id false [1])
                    (ref-DPDC-T::URCi_MultiTransferCumulator [id] [false] dpdc account [[(+ 1 (ref-DPDC::UR_NoncesUsed id false))]] [[1]])
                ]
                []
            )
        )
    )
    (defun URCi_BreakNonFungibleSet:object{IgnisCollectorV4.OutputCumulator}
        (account:string id:string nonce:integer)
        @doc "Cost preview for C_BreakNonFungibleSet: account->DPDC transfer + DPDC->account \
            \ constituents release (the XE_DebitNFT-Nonce burn is discarded). Purely derived."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
                (constituents:[integer] (URCv_NonFungibleConstituents id nonce))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPDC-T::URCi_MultiTransferCumulator [id] [false] account dpdc [[nonce]] [[1]])
                    (ref-DPDC-T::URCi_MultiTransferCumulator [id] [false] dpdc account [constituents] [(make-list (length constituents) 1)])
                ]
                []
            )
        )
    )
    (defun URCi_DefinePrimordialSet:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_DefinePrimordialSet (same shape for Composite/Hybrid): the base \
            \ token-issue IGNIS price on the creator + (for SFT sets) the zero-supply set-nonce \
            \ creation; NFT sets add no nonce cost (EOC). Purely derived."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (creator:string (ref-DPDC::UR_CreatorKonto id son))
                (price:decimal (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_DefinePrimordialSet" "define-set")
                                (ref-IGNIS::UC_IgnisPrice "DPNF|C_DefinePrimordialSet" "define-set")))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-IGNIS::UDC_ConstructOutputCumulator price creator false [])
                    (if son
                        (ref-DPDC-C::URCi_CreateNewNonces id son [0])
                        EOC
                    )
                ]
                []
            )
        )
    )
    (defun URCi_DefineCompositeSet:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_DefineCompositeSet: identical cost shape to \
            \ URCi_DefinePrimordialSet."
        (URCi_DefinePrimordialSet id son)
    )
    (defun URCi_DefineHybridSet:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_DefineHybridSet: the same SHAPE as URCi_DefinePrimordialSet -- base \
            \ token-issue price on the creator + (SFT only) the zero-supply set-nonce creation, the NFT \
            \ XE_DeployAccountWNE leg being a free write -- but NOT the same PRICE. \
            \ PRICE-KEY FIX (2026-09-14): this delegated to URCi_DefinePrimordialSet, which reads the \
            \ <DP*|C_DefinePrimordialSet> key at 43.0, while C_DefineHybridSet bills its own \
            \ <DP*|C_DefineHybridSet> key at 45.0 (02_IGNIS.pact:682/764). The preview therefore \
            \ under-quoted a hybrid set-class definition by 2.0 raw IGNIS on BOTH fungibility sides. \
            \ Composite really is 43.0, so that sibling's delegation stays correct -- which is exactly \
            \ why only this one drifted and why the old @doc's claim of an identical cost read as true. \
            \ Measured against a real charge by modules/DPDC-S.repl <<DPDC-S-I27>> and <<DPDC-S-I33>>."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (creator:string (ref-DPDC::UR_CreatorKonto id son))
                (price:decimal (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_DefineHybridSet" "define-set")
                                (ref-IGNIS::UC_IgnisPrice "DPNF|C_DefineHybridSet" "define-set")))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-IGNIS::UDC_ConstructOutputCumulator price creator false [])
                    (if son
                        (ref-DPDC-C::URCi_CreateNewNonces id son [0])
                        EOC
                    )
                ]
                []
            )
        )
    )
    (defun URCi_EnableSetClassFragmentation:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_EnableSetClassFragmentation: the biggest IGNIS cumulator on the \
            \ set creator."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_EnableSetClassFragmentation" "setup")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_EnableSetClassFragmentation" "setup"))
                (ref-DPDC::UR_CreatorKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_ToggleSet:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_ToggleSet: the biggest IGNIS cumulator on the set creator."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_ToggleSet" "setup")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_ToggleSet" "setup"))
                (ref-DPDC::UR_CreatorKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_RenameSet:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_RenameSet: the small IGNIS cumulator on the set creator."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_RenameSet" "setup")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_RenameSet" "setup"))
                (ref-DPDC::UR_CreatorKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun UEV_PrimordialSetDefinition (id:string son:bool set-definition:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}])
        (enforce
            (and (> (length set-definition) 0) (<= (length set-definition) MAX_SET_DEFINITION_SIZE))
            (format "Set-Definition length must be between 1 and {} positions" [MAX_SET_DEFINITION_SIZE])
        )
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (nonces-used-in-set-definition:[integer]
                    (fold
                        (lambda
                            (acc:[integer] idx:integer)
                            (+ acc (at "allowed-nonces" (at idx set-definition)))
                        )
                        []
                        (enumerate 0 (- (length set-definition) 1))
                    )
                )
                (nu:integer (ref-DPDC::UR_NoncesUsed id son))
            )
            (enforce
                (fold (and) true
                    (map
                        (lambda (n:integer) (and (> (abs n) 0) (<= (abs n) nu)))
                        nonces-used-in-set-definition
                    )
                )
                (format "Invalid Set-Definition for a Primordial Set: every allowed-nonce must reference \
                    \ an existing native nonce (magnitude 1-{}) or its fragment encoding" [nu])
            )
            (map
                (lambda
                    (idx:integer)
                    (UEV_PrimordialSetElement son (at idx set-definition))
                )
                (enumerate 0 (- (length set-definition) 1))
            )
        )
    )
    (defun UEV_PrimordialSetElement (son:bool element:object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition})
        (let
            (
                (allowed-nonces:[integer] (at "allowed-nonces" element))
                (size:integer (length allowed-nonces))
            )
            (if son
                (enforce (= size 1) "SFT Set Elements must have only 1 allowed element")
                (enforce (> size 1) "NFT Set Elements must have more than 1 allowed element")
            )
        )
    )
    (defun UEV_CompositeSetDefinition (id:string son:bool set-definition:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}])
        (enforce
            (and (> (length set-definition) 0) (<= (length set-definition) MAX_SET_DEFINITION_SIZE))
            (format "Set-Definition length must be between 1 and {} positions" [MAX_SET_DEFINITION_SIZE])
        )
        (let
            (
                (ref-U|INT:module{OuronetIntegersV2} U|INT)
                (ref-DPDC:module{DpdcV3} DPDC)
                (set-classes-used-in-set-definition:[integer]
                    (fold
                        (lambda
                            (acc:[integer] idx:integer)
                            (+ acc [(at "allowed-sclass" (at idx set-definition))])
                        )
                        []
                        (enumerate 0 (- (length set-definition) 1))
                    )
                )
                (max:integer (ref-U|INT::UEV_MaxInteger (distinct set-classes-used-in-set-definition)))
                (scu:integer (ref-DPDC::UR_SetClassesUsed id son))
            )
            (enforce
                (fold (and) true (map (lambda (sc:integer) (> sc 0)) set-classes-used-in-set-definition))
                "Invalid Set-Definition: allowed-sclass must be greater than 0 for every position (0 is reserved)"
            )
            (enforce (<= max scu) "Invalid Set-Definition for a Composite Set with non existent Set-Classes")
        )
    )
    (defun UEV_SetClass (id:string son:bool set-class:integer)
        @doc "Validates <set-class> for the given DPDC id. \
            \ SHADOWED-GUARD FIX: the domain guard used to sit INSIDE the let, below the \
            \ <UR_SetClass> binding. Pact evaluates let bindings before the body, and \
            \ UR_Set does a HARD read keyed by <set-class> - so any out-of-domain value \
            \ aborted on 'row not found' and this enforce was unreachable for every input. \
            \ Hoisted above the let, matching UEV_IzSetClassFragmented directly below."
        (enforce (> set-class 0) "Invalid Set-Class Value")
        (let
            (
                (sc:integer (UR_SetClass id son set-class))
            )
            (enforce (= set-class sc) "Invalid DPDC Set Data")
        )
    )
    (defun UEV_IzSetClassFragmented:bool (id:string son:bool set-class:integer)
        (enforce (> set-class 0) "Only greater than 0 set-classes can be checked for fragmentation")
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (sd:object{DpdcUdcV2.DPDC|NonceData} (UR_SetSplitData id son set-class))
                (zd:object{DpdcUdcV2.DPDC|NonceData} (ref-DPDC-UDC::UDC_ZeroNonceData))
            )
            (if (!= sd zd) true false)
        )
    )
    (defun UEV_Fragmentation (id:string son:bool set-class:integer)
        (let
            (
                (iz-fragmented:bool (UEV_IzSetClassFragmented id son set-class))
            )
            (enforce iz-fragmented "Set-Class must be fragmented for operation")
        )
    )
    (defun UEV_SetActiveState (id:string son:bool set-class:integer state:bool)
        (let
            (
                (x:bool (UR_IzSetActive id son set-class))
            )
            (enforce (= x state) (format "Set Class {} of {} ID {} must be set to {} for operation" [set-class (if son "SFT" "NFT") id state]))
        )
    )
    (defun UEV_ScoreMultiplier (new-multiplier:decimal)
        @doc "Bounds a Set-Class score-multiplier: max 3 decimals precision (unchanged from the \
            \ original Update-time check), and a [1.0, 100.0] magnitude range — a multiplier can \
            \ boost a score (up to 100x) or leave it unchanged (1.0, the neutral no-op value), but \
            \ never reduce it below the raw score — to prevent an unbounded, instantly-retroactive \
            \ re-pricing of every outstanding member of the Set-Class. Enforced only at Define \
            \ (Primordial/Composite/Hybrid) — score-multiplier is immutable thereafter, see #15H \
            \ follow-up (Fix #14). See DPDC Audit #15H."
        (enforce
            (= (floor new-multiplier 3) new-multiplier)
            (format "Input Set-Multiplier of {} is not conform with its designed precision of only 3 decimals" [new-multiplier])
        )
        (enforce
            (and (>= new-multiplier 1.0) (<= new-multiplier 100.0))
            (format "Set-Multiplier of {} must be between 1.0 and 100.0 inclusive" [new-multiplier])
        )
    )
    (defun UEV_NoncesForSetClass (id:string son:bool nonces:[integer] set-class:integer)
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (psd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}] (UR_PSD id son set-class))
                (csd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}] (UR_CSD id son set-class))
                (npsd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}] (ref-DPDC-UDC::UDC_NoPrimordialSet))
                (ncsd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}] (ref-DPDC-UDC::UDC_NoCompositeSet))
                (l-psd:integer
                    (if (= psd npsd)
                        0
                        (length psd)
                    )
                )
                (l-csd:integer
                    (if (= csd ncsd)
                        0
                        (length csd)
                    )
                )
                (tl:integer (+ l-psd l-csd))
                (nl:integer (length nonces))
            )
            (enforce (= tl nl) (format "Nonces list {} are invalid for making a Set of Class {}" [nonces set-class]))
            (if (= l-psd 0)
                (UEV_Composite id son nonces csd)
                (if (= l-csd 0)
                    (UEV_Primordial nonces psd)
                    (do
                        (UEV_Primordial (take l-psd nonces) psd)
                        (UEV_Composite id son (drop l-psd nonces) csd)
                    )
                )
            )
        )
    )
    (defun UEV_Primordial (nonces:[integer] psd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}])
        (let
            (
                (l1:integer (length nonces))
                (l2:integer (length psd))
            )
            (enforce (= l1 l2) "Incompatible Input for <UEV_Composite> Validation")
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (set-element:object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition} (at idx psd))
                            (allowed-nonces:[integer] (at "allowed-nonces" set-element))
                            (nonce:integer (at idx nonces))
                            (iz-nonce-allowed:bool (contains nonce allowed-nonces))
                        )
                        (enforce iz-nonce-allowed (format "Nonce {} not compatible with Set-Element {} for Set Definition" [nonce set-element]))
                    )
                )
                (enumerate 0 (- (length psd) 1))
            )
        )
    )
    (defun UEV_Composite (id:string son:bool nonces:[integer] csd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}])
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (l1:integer (length nonces))
                (l2:integer (length csd))
            )
            (enforce (= l1 l2) "Incompatible Input for <UEV_Composite> Validation")
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (set-element:object{DpdcUdcV2.DPDC|AllowedClassForSetPosition} (at idx csd))
                            (allowed-sclass:integer (at "allowed-sclass" set-element))
                            (nonce:integer (at idx nonces))
                            (nonce-class:integer (ref-DPDC::UR_NonceClass id son nonce))
                            (iz-nonce-allowed:bool (= nonce-class allowed-sclass))
                        )
                        (enforce iz-nonce-allowed (format "Nonce {} not compatible with Set-Element {} for Set Definition" [nonce set-element]))
                    )
                )
                (enumerate 0 (- (length csd) 1))
            )
        )
    )
    (defun XI_PrimordialSet:integer
        (
            id:string son:bool set-name:string score-multiplier:decimal
            set-definition:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]
            ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        (require-capability (DPDC-S|C>DEFINE-PRIMORDIAL id son score-multiplier set-definition ind))
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (ref-DPDC:module{DpdcV3} DPDC)
                (set-classes-used:integer (ref-DPDC::UR_SetClassesUsed id son))
                (set-class:integer (+ set-classes-used 1))
                (nonces-used:integer (ref-DPDC::UR_NoncesUsed id son))
                (nonce-of-set:integer
                    (if son
                        (+ nonces-used 1)
                        0
                    )
                )
            )
            (XI_I|CollectionSet id son set-class
                (ref-DPDC-UDC::UDC_DPDC|Set
                    set-class
                    set-name
                    score-multiplier
                    nonce-of-set
                    true
                    true
                    false
                    set-definition
                    (ref-DPDC-UDC::UDC_NoCompositeSet)
                    ind
                    (ref-DPDC-UDC::UDC_ZeroNonceData)
                )
            )
            (ref-DPDC::XE_U|SetClassesUsed id son set-class)
            set-class
        )
    )
    (defun XI_CompositeSet:integer
        (
            id:string son:bool set-name:string score-multiplier:decimal
            set-definition:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}]
            ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        (require-capability (DPDC-S|C>DEFINE-COMPOSITE id son score-multiplier set-definition ind))
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (ref-DPDC:module{DpdcV3} DPDC)
                (set-classes-used:integer (ref-DPDC::UR_SetClassesUsed id son))
                (set-class:integer (+ set-classes-used 1))
                (nonces-used:integer (ref-DPDC::UR_NoncesUsed id son))
                (nonce-of-set:integer
                    (if son
                        (+ nonces-used 1)
                        0
                    )
                )
            )
            (XI_I|CollectionSet id son set-class
                (ref-DPDC-UDC::UDC_DPDC|Set
                    set-class
                    set-name
                    score-multiplier
                    nonce-of-set
                    true
                    false
                    true
                    (ref-DPDC-UDC::UDC_NoPrimordialSet)
                    set-definition
                    ind
                    (ref-DPDC-UDC::UDC_ZeroNonceData)
                )
            )
            (ref-DPDC::XE_U|SetClassesUsed id son set-class)
            set-class
        )
    )
    (defun XI_HybridSet:integer
        (
            id:string son:bool set-name:string score-multiplier:decimal
            primordial-sd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]
            composite-sd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}]
            ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        (require-capability (DPDC-S|C>DEFINE-HYBRID id son score-multiplier primordial-sd composite-sd ind))
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (ref-DPDC:module{DpdcV3} DPDC)
                (set-classes-used:integer (ref-DPDC::UR_SetClassesUsed id son))
                (set-class:integer (+ set-classes-used 1))
                (nonces-used:integer (ref-DPDC::UR_NoncesUsed id son))
                (nonce-of-set:integer
                    (if son
                        (+ nonces-used 1)
                        0
                    )
                )
            )
            (XI_I|CollectionSet id son set-class
                (ref-DPDC-UDC::UDC_DPDC|Set
                    set-class
                    set-name
                    score-multiplier
                    nonce-of-set
                    true
                    true
                    true
                    primordial-sd
                    composite-sd
                    ind
                    (ref-DPDC-UDC::UDC_ZeroNonceData)
                )
            )
            (ref-DPDC::XE_U|SetClassesUsed id son set-class)
            set-class
        )
    )
    (defun XI_FragmentSetClass
        (id:string son:bool set-class:integer fragmentation-ind:object{DpdcUdcV2.DPDC|NonceData})
        (require-capability (DPDC-S|C>ENABLE-FRAGMENTATION id son set-class fragmentation-ind))
        (XB_U|NonceOrSplitData id son set-class false fragmentation-ind)
    )
    (defun XI_ToggleSetClass (id:string son:bool set-class:integer toggle:bool)
        (require-capability (DPDC-S|C>TOGGLE id son set-class toggle))
        (XI_U|IzActive id son set-class toggle)
    )
    (defun XI_RenameSet (id:string son:bool set-class:integer new-name:string)
        (require-capability (DPDC-S|C>RENAME id son set-class new-name))
        (XI_U|SetName id son set-class new-name)
    )
    (defun XI_I|CollectionSet (id:string son:bool set-class:integer set:object{DpdcUdcV2.DPDC|Set})
        (require-capability (SECURE))
        (if son
            (insert DPSF|SetsTable (concat [id BAR (format "{}" [set-class])]) set)
            (insert DPNF|SetsTable (concat [id BAR (format "{}" [set-class])]) set)
        )
    )
    (defun XB_U|NonceOrSplitData (id:string son:bool set-class:integer nos:bool nd:object{DpdcUdcV2.DPDC|NonceData})
        (P|UEV_IMC)
        (if nos
            (if son
                (update DPSF|SetsTable (concat [id BAR (format "{}" [set-class])]) {"nonce-data" : nd})
                (update DPNF|SetsTable (concat [id BAR (format "{}" [set-class])]) {"nonce-data" : nd})
            )
            (if son
                (update DPSF|SetsTable (concat [id BAR (format "{}" [set-class])]) {"split-data" : nd})
                (update DPNF|SetsTable (concat [id BAR (format "{}" [set-class])]) {"split-data" : nd})
            )
        )  
    )
    (defun XI_U|IzActive (id:string son:bool set-class:integer toggle:bool)
        (require-capability (SECURE))
        (if son
            (update DPSF|SetsTable (concat [id BAR (format "{}" [set-class])]) {"iz-active" : toggle})
            (update DPNF|SetsTable (concat [id BAR (format "{}" [set-class])]) {"iz-active" : toggle})
        )
    )
    (defun XI_U|SetName (id:string son:bool set-class:integer new-name:string)
        (require-capability (SECURE))
        (if son
            (update DPSF|SetsTable (concat [id BAR (format "{}" [set-class])]) {"set-name" : new-name})
            (update DPNF|SetsTable (concat [id BAR (format "{}" [set-class])]) {"set-name" : new-name})
        )
    )
    (defun C_MakeSemiFungibleSet:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string nonces:[integer] set-class:integer how-many-sets:integer)
        @doc "Assembles <how-many-sets> Class-<set-class> SFT sets for <executor> out of its own <nonces>. \
            \ \
            \ Executor: PROVEN FORWARDED. Nothing in DPDC-S proves an account -- DPDC-S|C>MAKE \
            \ runs shape and state checks only -- but the first leg below hands <executor> to \
            \ DPDC-T::C_Transfer in the executor slot, and DPDC-T|C>TRANSFER opens on \
            \ (CAP_EnforceAccountOwnership sender) unconditionally. The custodial <dpdc> \
            \ smart account on the other side of that transfer is DERIVED, not a parameter, \
            \ so it is not an executee: it is where the pieces are parked while the set is \
            \ assembled, and it is the same account in every call. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
                (son:bool true)
            )
            (with-capability (DPDC-S|C>MAKE id son nonces set-class how-many-sets)
                (ref-DPDC-C::XB_CreditSFT-Nonce executor id (UR_NonceOfSet id set-class) how-many-sets)
                (ref-DPDC-T::C_Transfer patron executor dpdc [id] [son] [nonces] [(make-list (length nonces) how-many-sets)] true)
            )
        )
    )
    (defun CC_BreakSemiFungibleSet:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string nonce:integer how-many-sets:integer)
        @doc "Dissolves <how-many-sets> of <executor>'s Class-non-0 SFT set nonces back into their constituents. \
            \ \
            \ Executor: PROVEN FORWARDED. Nothing in DPDC-S proves an account -- DPDC-S|C>BREAK \
            \ runs shape and state checks only -- but the first leg below hands <executor> to \
            \ DPDC-T::C_Transfer in the executor slot, and DPDC-T|C>TRANSFER opens on \
            \ (CAP_EnforceAccountOwnership sender) unconditionally. The custodial <dpdc> \
            \ smart account on the other side of that transfer is DERIVED, not a parameter, \
            \ so it is not an executee: it is where the pieces are parked while the set is \
            \ assembled, and it is the same account in every call. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
                (son:bool true)
            )
            (with-capability (DPDC-S|C>BREAK id son nonce how-many-sets)
                (let
                    (
                        (ico1:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPDC-T::C_Transfer patron executor dpdc [id] [son] [[nonce]] [[how-many-sets]] true)
                        )
                        (constituents:[integer]
                            (URC_SemiFungibleConstituents id (ref-DPDC::UR_NonceClass id son nonce))
                        )
                        (ico2:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPDC-T::C_Transfer patron dpdc executor [id] [son] [constituents] [(make-list (length constituents) how-many-sets)] true)
                        )
                    )
                    (ref-DPDC-C::XE_DebitSFT-Nonce dpdc id nonce how-many-sets false)
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2] [])
                )
            )
        )
    )
    (defun C_MakeNonFungibleSet:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string nonces:[integer] set-class:integer)
        @doc "Assembles one Class-<set-class> NFT set for <executor> out of its own <nonces>, minting the set nonce. \
            \ \
            \ Executor: PROVEN FORWARDED. Nothing in DPDC-S proves an account -- DPDC-S|C>MAKE \
            \ runs shape and state checks only -- but the first leg below hands <executor> to \
            \ DPDC-T::C_Transfer in the executor slot, and DPDC-T|C>TRANSFER opens on \
            \ (CAP_EnforceAccountOwnership sender) unconditionally. The custodial <dpdc> \
            \ smart account on the other side of that transfer is DERIVED, not a parameter, \
            \ so it is not an executee: it is where the pieces are parked while the set is \
            \ assembled, and it is the same account in every call. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
                (son:bool false)
            )
            (with-capability (DPDC-S|C>MAKE id son nonces set-class 1)
                (let
                    (
                        (ico1:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPDC-T::C_Transfer patron executor dpdc [id] [son] [nonces] [(make-list (length nonces) 1)] true)
                        )
                        (set-nd:object{DpdcUdcV2.DPDC|NonceData} (UR_SetNonceData id son set-class))
                        (summed-score:decimal (URC_NoncesSummedScore id son nonces))
                        (spawned-nonce-md:object{DpdcUdcV2.NonceMetaData}
                            (ref-DPDC-UDC::UDC_NonceMetaData
                                summed-score
                                nonces
                                {}
                                )
                        )
                        (spawned-nd:object{DpdcUdcV2.DPDC|NonceData}
                            (+
                                {"meta-data" : spawned-nonce-md}
                                (remove "meta-data" set-nd)
                            )
                        )
                        (ico2:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPDC-C::C_CreateNewNonce patron (ref-DPDC::UR_Verum5 id son) id son set-class 1 spawned-nd true)
                        )
                        (ico3:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPDC-T::C_Transfer patron dpdc executor [id] [son] [[(ref-DPDC::UR_NoncesUsed id son)]] [[1]] true)
                        )
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2 ico3] [])
                )
            )
        )
    )
    (defun C_BreakNonFungibleSet:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string nonce:integer)
        @doc "Dissolves one of <executor>'s Class-non-0 NFT set nonces back into its constituents. \
            \ \
            \ Executor: PROVEN FORWARDED. Nothing in DPDC-S proves an account -- DPDC-S|C>BREAK \
            \ runs shape and state checks only -- but the first leg below hands <executor> to \
            \ DPDC-T::C_Transfer in the executor slot, and DPDC-T|C>TRANSFER opens on \
            \ (CAP_EnforceAccountOwnership sender) unconditionally. The custodial <dpdc> \
            \ smart account on the other side of that transfer is DERIVED, not a parameter, \
            \ so it is not an executee: it is where the pieces are parked while the set is \
            \ assembled, and it is the same account in every call. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
                (son:bool false)
            )
            (with-capability (DPDC-S|C>BREAK id son nonce 1)
                (let
                    (
                        (ico1:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPDC-T::C_Transfer patron executor dpdc [id] [son] [[nonce]] [[1]] true)
                        )
                        (constituents:[integer]
                            (URCv_NonFungibleConstituents id nonce)
                        )
                        (ico2:object{IgnisCollectorV4.OutputCumulator}
                            (ref-DPDC-T::C_Transfer patron dpdc executor [id] [son] [constituents] [(make-list (length constituents) 1)] true)
                        )
                    )
                    (ref-DPDC-C::XE_DebitNFT-Nonce dpdc id nonce 1 false)
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico1 ico2] [])
                )
            )
        )
    )
    (defun UEV_ExecutorIsCollectionOwner (executor:string id:string son:bool)
        @doc "BINDS <executor> to the collection owner, (UR_OwnerKonto id son), via DPDC. \
            \ \
            \ Used by the SIX owner-gated entrypoints of this module -- the three C_Define*Set \
            \ variants, C_EnableSetClassFragmentation, C_ToggleSet and C_RenameSet -- and by \
            \ nothing else here. All six reach (ref-DPDC::CAP_Owner id son), which enforces on \
            \ the DERIVED (UR_OwnerKonto id son) and names no actor: HANDOFF 4g. This supplies \
            \ the other half, that the account the caller NAMED is that owner. \
            \ \
            \ The FOUR set make/break entrypoints deliberately do NOT call it. Their authority \
            \ is the acting account's own signature, proven downstream by DPDC-T|C>TRANSFER, \
            \ and the collection owner has no say in whether a holder assembles a set. Same \
            \ module, two different authorities, and which one applies is decided by whether \
            \ the op touches the set DEFINITION or a holding of it. \
            \ \
            \ Named to match 06_DPDC-MNG's identical helper. 05_DPDC-R's was called \
            \ UEV_ExecutorIsOwnerKontoLocal and has been renamed to this, so one grep finds \
            \ every site in the DPDC family that makes this binding. \
            \ (patron/executor canon 2.2, indirect route named, 2026-09-22.)"
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_ExecutorIsOwnerKonto executor id son)
        )
    )
    (defun C_DefinePrimordialSet:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string id:string son:bool set-name:string score-multiplier:decimal
            set-definition:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]
            ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        @doc "Defines a new PRIMORDIAL set-class on <id> -- one composed of Class-0 nonces. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. DPDC-S|CX>DEFINE reaches \
            \ (ref-DPDC::CAP_Owner id son), ownership of the DERIVED collection owner and not \
            \ of any parameter -- HANDOFF 4g -- so UEV_ExecutorIsCollectionOwner binds the \
            \ declared executor to that same (UR_OwnerKonto id son). \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (with-capability (DPDC-S|C>DEFINE-PRIMORDIAL id son score-multiplier set-definition ind)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPDC:module{DpdcV3} DPDC)
                    (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                    (creator:string (ref-DPDC::UR_CreatorKonto id son))
                    (price:decimal (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_DefinePrimordialSet" "define-set")
                                (ref-IGNIS::UC_IgnisPrice "DPNF|C_DefinePrimordialSet" "define-set")))
                    (set-class:integer (XI_PrimordialSet id son set-name score-multiplier set-definition ind))
                    (ico0:object{IgnisCollectorV4.OutputCumulator}
                        (ref-IGNIS::UDC_ConstructOutputCumulator price creator false [])
                    )
                    (ico1:object{IgnisCollectorV4.OutputCumulator}
                        (if son
                            (ref-DPDC-C::C_CreateNewNonce patron (ref-DPDC::UR_Verum5 id son) id son set-class 0 ind true)
                            EOC
                        )
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico0 ico1] [set-class])
            )
        )
    )
    (defun C_DefineCompositeSet:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string id:string son:bool set-name:string score-multiplier:decimal
            set-definition:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}]
            ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        @doc "Defines a new COMPOSITE set-class on <id> -- one composed of other set-classes. \
            \ Executor: PROVEN INDIRECTLY via DPDC-S|CX>DEFINE's (CAP_Owner id son), a derived \
            \ account (HANDOFF 4g), bound by UEV_ExecutorIsCollectionOwner. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (with-capability (DPDC-S|C>DEFINE-COMPOSITE id son score-multiplier set-definition ind)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPDC:module{DpdcV3} DPDC)
                    (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                    (creator:string (ref-DPDC::UR_CreatorKonto id son))
                    (price:decimal (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_DefineCompositeSet" "define-set")
                                (ref-IGNIS::UC_IgnisPrice "DPNF|C_DefineCompositeSet" "define-set")))
                    (set-class:integer (XI_CompositeSet id son set-name score-multiplier set-definition ind))
                    (ico0:object{IgnisCollectorV4.OutputCumulator}
                        (ref-IGNIS::UDC_ConstructOutputCumulator price creator false [])
                    )
                    (ico1:object{IgnisCollectorV4.OutputCumulator}
                        (if son
                            (ref-DPDC-C::C_CreateNewNonce patron (ref-DPDC::UR_Verum5 id son) id son set-class 0 ind true)
                            EOC
                        )
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico0 ico1] [set-class])
            )
        )
    )
    (defun C_DefineHybridSet:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string id:string son:bool set-name:string score-multiplier:decimal
            primordial-sd:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]
            composite-sd:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}]
            ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        @doc "Defines a new HYBRID set-class on <id> -- Class-0 nonces AND other set-classes. \
            \ Executor: PROVEN INDIRECTLY via DPDC-S|CX>DEFINE's (CAP_Owner id son), a derived \
            \ account (HANDOFF 4g), bound by UEV_ExecutorIsCollectionOwner. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (with-capability (DPDC-S|C>DEFINE-HYBRID id son score-multiplier primordial-sd composite-sd ind)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DPDC:module{DpdcV3} DPDC)
                    (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                    (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
                    (creator:string (ref-DPDC::UR_CreatorKonto id son))
                    (price:decimal (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_DefineHybridSet" "define-set")
                                (ref-IGNIS::UC_IgnisPrice "DPNF|C_DefineHybridSet" "define-set")))
                    (set-class:integer (XI_HybridSet id son set-name score-multiplier primordial-sd composite-sd ind))
                    (ico0:object{IgnisCollectorV4.OutputCumulator}
                        (ref-IGNIS::UDC_ConstructOutputCumulator price creator false [])
                    )
                    (ico1:object{IgnisCollectorV4.OutputCumulator}
                        (if son
                            (ref-DPDC-C::C_CreateNewNonce patron (ref-DPDC::UR_Verum5 id son) id son set-class 0 ind true)
                            (do
                                (ref-DPDC::XE_DeployAccountWNE dpdc id false)
                                EOC
                            )
                        )
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico0 ico1] [set-class])
            )
        )
    )
    (defun C_EnableSetClassFragmentation:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string id:string son:bool set-class:integer
            fragmentation-ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        @doc "Turns fragmentation ON for one set-class -- a ONE-WAY switch. \
            \ Executor: PROVEN INDIRECTLY via the capability's (CAP_Owner id son), a derived \
            \ account (HANDOFF 4g), bound by UEV_ExecutorIsCollectionOwner. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (with-capability (DPDC-S|C>ENABLE-FRAGMENTATION id son set-class fragmentation-ind)
            (XI_FragmentSetClass id son set-class fragmentation-ind)
            (URCi_EnableSetClassFragmentation id son)
        )
    )
    (defun C_ToggleSet:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string son:bool set-class:integer toggle:bool)
        @doc "Activates or deactivates a set-class for further composition. \
            \ Executor: PROVEN INDIRECTLY via the capability's (CAP_Owner id son), a derived \
            \ account (HANDOFF 4g), bound by UEV_ExecutorIsCollectionOwner. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (with-capability (DPDC-S|C>TOGGLE id son set-class toggle)
            (XI_ToggleSetClass id son set-class toggle)
            (URCi_ToggleSet id son)
        )
    )
    (defun C_RenameSet:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string son:bool set-class:integer new-name:string)
        @doc "Renames a set-class. \
            \ Executor: PROVEN INDIRECTLY via the capability's (CAP_Owner id son), a derived \
            \ account (HANDOFF 4g), bound by UEV_ExecutorIsCollectionOwner. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsCollectionOwner executor id son)
        (with-capability (DPDC-S|C>RENAME id son set-class new-name)
            (XI_RenameSet id son set-class new-name)
            (URCi_RenameSet id son)
        )
    )
)

;; --- tables for 08_DPDC-S.pact (4 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table DPSF|SetsTable)
;; (create-table DPNF|SetsTable)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/09_DPDC-F.pact ==========
(interface DpdcFragmentsV4
    @doc "Exposes Collectables Fragmentation related Functions"
    (defun URCi_RepurposeCollectableFragments:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool fragment-amounts:[integer]))
    (defun URCi_MakeFragments:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_MergeFragments:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun URCi_EnableNonceFragmentation:object{IgnisCollectorV4.OutputCumulator} (id:string son:bool))
    (defun UEV_IzNonceFragmented:bool (id:string son:bool nonce:integer))
    (defun UEV_Fragmentation (id:string son:bool nonce:integer))
    (defun C_RepurposeCollectableFragments:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string executee:string id:string son:bool repurpose-to:string
            fragment-nonces:[integer] fragment-amounts:[integer]
        )
    )
    (defun C_MakeFragments:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string son:bool nonce:integer amount:integer))
    (defun C_MergeFragments:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string id:string son:bool nonce:integer amount:integer))
    (defun C_EnableNonceFragmentation:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string id:string son:bool nonce:integer
            fragmentation-ind:object{DpdcUdcV2.DPDC|NonceData}
        )
    )
)
(module DPDC-F GOV
    @doc "DPDC-F is the Fragments module of the DPDC collectables family, handling \
        \ fractionalization of class-0 collectable nonces into fragment pieces in units of \
        \ 1000. Owners first enable per-nonce fragmentation via C_EnableNonceFragmentation. \
        \ Users then fractionalize and defractionalize with C_MakeFragments (locks a native \
        \ nonce, credits 1000x negative fragment nonces) and C_MergeFragments (burns \
        \ multiples of 1000 to reclaim whole nonces), plus C_RepurposeCollectableFragments \
        \ to move fragment balances. It carries no persistent set state, delegating \
        \ reads/writes to the core DPDC modules."
    (implements OuronetPolicyV2)
    (implements DpdcFragmentsV4)
    (defconst GOV|MD_DPDC-F                             (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-F_ADMIN)))
    (defcap GOV|DPDC-F_ADMIN ()                         (enforce-guard GOV|MD_DPDC-F))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DPDC-F|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-F|CALLER))
        (compose-capability (SECURE))
    )
    (defcap P|DPDC-F|REMOTE-GOV ()
        @doc "DPDC Remote Governor Capability"
        true
    )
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
        (with-capability (GOV|DPDC-F_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPDC-F_ADMIN)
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|DPDC-F_ADMIN)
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
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
        (with-capability (GOV|DPDC-F_ADMIN)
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
                (ref-P|DPDC-T:module{OuronetPolicyV2} DPDC-T)
                (mg:guard (create-capability-guard (P|DPDC-F|CALLER)))
            )
            (ref-P|DPDC::P|A_Add
                "DPDC-F|RemoteDpdcGov"
                (create-capability-guard (P|DPDC-F|REMOTE-GOV))
            )
            (ref-P|DPDC::P|A_AddIMP mg)
            (ref-P|DPDC-C::P|A_AddIMP mg)
            (ref-P|DPDC-T::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defcap SECURE ()
        true
    )
    (defcap DPDC-F|C>REPURPOSE
        (
            executor:string id:string son:bool repurpose-from:string repurpose-to:string
            fragment-nonces:[integer] fragment-amounts:[integer]
        )
        @doc "Forced move of <id> FRAGMENT nonces from <repurpose-from> to <repurpose-to>. \
            \ \
            \ HANDOFF 4g, and the exact twin of DPDC-T|C>REPURPOSE. This capability proves no \
            \ account: the authority is the COLLECTION OWNER, enforced three hops down in \
            \ DPDC-C's DPDC|CX>MULTI-DEBIT by (if wipe-mode (CAP_Owner id son) ...), which \
            \ C_RepurposeCollectableFragments reaches with wipe-mode TRUE at every debit leg. \
            \ CAP_Owner enforces on the DERIVED (UR_OwnerKonto id son) and names no actor; the \
            \ binder below supplies the other half. <repurpose-from> is the EXECUTEE -- it is \
            \ debited without being consulted. \
            \ \
            \ [6.1.2]_DPDC-FRAGMENTS.repl TX-FRAG-003 documented this gap in prose two weeks \
            \ before the binder existed: \"DPDC-F|C>REPURPOSE's own defcap only checks \
            \ list-length; the real gate is CAP_Owner, downstream in the wipe-mode debit leg\". \
            \ It is still downstream; what is new is that the actor is now named and checked \
            \ against it. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (l1:integer (length fragment-nonces))
                (l2:integer (length fragment-amounts))
            )
            (ref-DPDC::UEV_ExecutorIsOwnerKonto executor id son)
            (enforce (and (= l1 l2) (> l1 0)) "Invalid Repurpose data")
        )
    )
    (defcap DPDC-F|C>ENABLE-FRAGMENTATION
        (
            id:string son:bool nonce:integer
            fragmentation-ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (nonce-class:integer (ref-DPDC::UR_NonceClass id son nonce))
                (iz-fragmented:bool (UEV_IzNonceFragmented id son nonce))
            )
            (enforce (= nonce-class 0) "Only Class 0 Nonces can be fragmented")
            (enforce (not iz-fragmented) "Nonce must not be fragmented in order to enable fragmentation for it !")
            (ref-DPDC::UEV_Nonce id son nonce)
            (ref-DPDC::CAP_Owner id son)
            (ref-DPDC-C::UEV_NonceDataForCreation fragmentation-ind)
            (compose-capability (P|DPDC-F|CALLER))
        )
    )
    (defcap DPDC-F|C>NONCE
        (id:string son:bool nonce:integer)
        @event
        (UEV_Fragmentation id son nonce)
        (compose-capability (P|DPDC-F|CALLER))
        (compose-capability (P|DPDC-F|REMOTE-GOV))
    )
    (defcap DPDC-F|C>MERGE
        (id:string son:bool nonce:integer amount:integer)
        @event
        (let
            (
                (divided:integer (mod amount 1000))
            )
            (enforce (< nonce 0) "Only negative nonces can be used for merging")
            (enforce (= divided 0) "Only multiple of 1000 can be used for Merging")
            (compose-capability (P|DPDC-F|CALLER))
            (compose-capability (P|DPDC-F|REMOTE-GOV))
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
    (defun URCi_RepurposeCollectableFragments:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool fragment-amounts:[integer])
        @doc "Cost preview for C_RepurposeCollectableFragments: per-fragment construct \
            \ priced ((if son small else medium)/1000) * (1 + sum fragment-amounts), \
            \ empty output list."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
                (owner:string (ref-DPDC::UR_OwnerKonto id son))
                (s:decimal (ref-IGNIS::UC_IgnisLeg "tier-small"))
                (m:decimal (ref-IGNIS::UC_IgnisLeg "tier-medium"))
                (p:decimal (/ (if son s m) 1000.0))
                (sum-amounts:decimal (dec (fold (+) 1 fragment-amounts)))
                (price:decimal (* p sum-amounts))
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator price owner (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_MakeFragments:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_MakeFragments (Biggest on creator-konto; the internal \
            \ transfers are not separately billed)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_MakeFragments" "usage")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_MakeFragments" "usage"))
                (ref-DPDC::UR_CreatorKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_MergeFragments:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_MergeFragments (Biggest on creator-konto; the internal \
            \ transfers are not separately billed)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_MergeFragments" "usage")
                       (ref-IGNIS::UC_IgnisPrice "DPNF|C_MergeFragments" "usage"))
                (ref-DPDC::UR_CreatorKonto id son) (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_EnableNonceFragmentation:object{IgnisCollectorV4.OutputCumulator}
        (id:string son:bool)
        @doc "Cost preview for C_EnableNonceFragmentation — the ISSUE gate of the fragmentation \
            \ family (owner 2026-09-05: MakeFragments/MergeFragments are USAGE; THIS is the issue \
            \ op). 100x deterrence = $1 in IGNIS per nonce defined as fragmented; this entrypoint \
            \ enables exactly ONE nonce per call, so the charge is one unit of the central \
            \ IG|DETER frag-enable tier. Shared by exec and the INFO_* preview."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (if son (ref-IGNIS::UC_IgnisPrice "DPSF|C_EnableNonceFragmentation" "frag-enable")
                        (ref-IGNIS::UC_IgnisPrice "DPNF|C_EnableNonceFragmentation" "frag-enable"))
                (ref-DPDC::UR_CreatorKonto id son)
                (ref-IGNIS::URC_IsVirtualGasZero)
                []
            )
        )
    )
    (defun UEV_IzNonceFragmented:bool (id:string son:bool nonce:integer)
        @doc "Checks if a nonce is fragmented. For non 0 nonce-classes, the set class is checked instead for fragmentation"
        (enforce (> nonce 0) "Only greater than 0 nonces can be checked for fragmentation")
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (ref-DPDC:module{DpdcV3} DPDC)
                (sd:object{DpdcUdcV2.DPDC|NonceData} (ref-DPDC::UR_SplitNonceData id son nonce))
                (zd:object{DpdcUdcV2.DPDC|NonceData} (ref-DPDC-UDC::UDC_ZeroNonceData))
                (nonce-class:integer (ref-DPDC::UR_NonceClass id son nonce))
            )
            (if (!= sd zd) 
                true
                (if (!= nonce-class 0)
                    (let
                        (
                            (ref-DPDC-S:module{DpdcSetsV3} DPDC-S)
                        )
                        (ref-DPDC-S::UEV_IzSetClassFragmented id son nonce-class)
                    )
                    false
                )
            )
        )
    )
    (defun UEV_Fragmentation (id:string son:bool nonce:integer)
        (let
            (
                (iz-fragmented:bool (UEV_IzNonceFragmented id son nonce))
            )
            (enforce iz-fragmented "Nonce must be fragmented for operation")
        )
    )
    (defun XI_EnableNonceFragmentation 
        (
            id:string son:bool nonce:integer
            fragmentation-ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        (require-capability (DPDC-F|C>ENABLE-FRAGMENTATION id son nonce fragmentation-ind))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::XE_U|NonceOrSplitData id son nonce false fragmentation-ind)
        )
    )
    (defun C_RepurposeCollectableFragments:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string executee:string id:string son:bool repurpose-to:string
            fragment-nonces:[integer] fragment-amounts:[integer]
        )
        @doc "Forcibly moves <id> FRAGMENT nonces from <executee> to <repurpose-to>, on the \
            \ collection owner's authority. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. Every debit leg passes wipe-mode TRUE to \
            \ DPDC-C::XE_Debit*-FragmentNonce(s), selecting (CAP_Owner id son) -- ownership of \
            \ the DERIVED collection owner, HANDOFF 4g -- and DPDC-F|C>REPURPOSE binds \
            \ <executor> to that same (UR_OwnerKonto id son). \
            \ Executee: NOT consulted, by design. That is what makes it a repurpose. \
            \ Same shape, same rationale, as DPDC-T::C_RepurposeCollectable. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-F|C>REPURPOSE executor id son executee repurpose-to fragment-nonces fragment-amounts)
            (let
                (
                    (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                    (l:integer (length fragment-nonces))
                )
                (if (= l 1)
                    (let
                        (
                            (fragment-nonce:integer (at 0 fragment-nonces))
                            (fragment-amount:integer (at 0 fragment-amounts))
                        )
                        (if son
                            (ref-DPDC-C::XE_DebitSFT-FragmentNonce executee id fragment-nonce fragment-amount true)
                            (ref-DPDC-C::XE_DebitNFT-FragmentNonce executee id fragment-nonce fragment-amount true)
                        )
                        (if son
                            (ref-DPDC-C::XE_CreditSFT-FragmentNonce repurpose-to id fragment-nonce fragment-amount)
                            (ref-DPDC-C::XE_CreditNFT-FragmentNonce repurpose-to id fragment-nonce fragment-amount)
                        )
                    )
                    (do
                        (if son
                            (ref-DPDC-C::XE_DebitSFT-FragmentNonces executee id fragment-nonces fragment-amounts true)
                            (ref-DPDC-C::XE_DebitNFT-FragmentNonces executee id fragment-nonces fragment-amounts true)
                        )
                        (if son
                            (ref-DPDC-C::XE_CreditSFT-FragmentNonces repurpose-to id fragment-nonces fragment-amounts)
                            (ref-DPDC-C::XE_CreditNFT-FragmentNonces repurpose-to id fragment-nonces fragment-amounts)
                        )
                    )
                )
                (URCi_RepurposeCollectableFragments id son fragment-amounts)
            )
        )
    )
    (defun C_MakeFragments:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string son:bool nonce:integer amount:integer)
        @doc "Splits <amount> of <executor>'s whole nonce <nonce> into 1000 fragments each. \
            \ \
            \ Executor: PROVEN FORWARDED. DPDC-F|C>NONCE proves no account -- it checks the \
            \ nonce shape only -- but each leg below hands <executor> to DPDC-T::C_Transfer \
            \ in the executor slot, and DPDC-T|C>TRANSFER opens on \
            \ (CAP_EnforceAccountOwnership sender) unconditionally. The <dpdc> smart account \
            \ on the other side is DERIVED, not a parameter, and is a workbench rather than \
            \ an executee: the nonce goes there so it can be split or rejoined and comes \
            \ straight back in the same transaction. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-F|C>NONCE id son nonce)
            (let
                (
                    (ref-DPDC:module{DpdcV3} DPDC)
                    (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                    (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                    (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
                    (neg-nonce:integer (- 0 nonce))
                    (f-amount:integer (* 1000 amount))
                )
                (ref-DPDC-T::C_Transfer patron executor dpdc [id] [son] [[nonce]] [[amount]] true)
                (if son
                    (ref-DPDC-C::XE_CreditSFT-FragmentNonce dpdc id neg-nonce f-amount)
                    (ref-DPDC-C::XE_CreditNFT-FragmentNonce dpdc id neg-nonce f-amount)
                )
                (ref-DPDC-T::C_Transfer patron dpdc executor [id] [son] [[neg-nonce]] [[f-amount]] true)
                (URCi_MakeFragments id son)
            )
        )
    )
    (defun C_MergeFragments:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string id:string son:bool nonce:integer amount:integer)
        @doc "Rejoins <amount> of <executor>'s fragment nonces (a multiple of 1000) back into whole nonces. \
            \ \
            \ Executor: PROVEN FORWARDED. DPDC-F|C>MERGE proves no account -- it checks the \
            \ nonce shape only -- but each leg below hands <executor> to DPDC-T::C_Transfer \
            \ in the executor slot, and DPDC-T|C>TRANSFER opens on \
            \ (CAP_EnforceAccountOwnership sender) unconditionally. The <dpdc> smart account \
            \ on the other side is DERIVED, not a parameter, and is a workbench rather than \
            \ an executee: the nonce goes there so it can be split or rejoined and comes \
            \ straight back in the same transaction. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-F|C>MERGE id son nonce amount)
            (let
                (
                    (ref-DPDC:module{DpdcV3} DPDC)
                    (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                    (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                    (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
                    (pos-nonce:integer (abs nonce))
                    (merged-amount:integer (/ amount 1000))
                )
                (ref-DPDC-T::C_Transfer patron executor dpdc [id] [son] [[nonce]] [[amount]] true)
                (if son
                    (ref-DPDC-C::XE_DebitSFT-FragmentNonce dpdc id nonce amount false)
                    (ref-DPDC-C::XE_DebitNFT-FragmentNonce dpdc id nonce amount false)
                )
                (ref-DPDC-T::C_Transfer patron dpdc executor [id] [son] [[pos-nonce]] [[merged-amount]] true)
                (URCi_MergeFragments id son)
            )
        )
    )
    (defun C_EnableNonceFragmentation:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string executor:string id:string son:bool nonce:integer
            fragmentation-ind:object{DpdcUdcV2.DPDC|NonceData}
        )
        @doc "Turns fragmentation ON for one Class-0 nonce -- a ONE-WAY switch. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. DPDC-F|C>ENABLE-FRAGMENTATION reaches \
            \ (ref-DPDC::CAP_Owner id son), ownership of the DERIVED collection owner and not \
            \ of any parameter -- HANDOFF 4g -- so the binder below ties the declared executor \
            \ to that same (UR_OwnerKonto id son). Sibling of 08_DPDC-S's \
            \ C_EnableSetClassFragmentation, which does the same thing one level up, for a \
            \ whole set-class. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-F|C>ENABLE-FRAGMENTATION id son nonce fragmentation-ind)
            (let
                (
                    (ref-DPDC:module{DpdcV3} DPDC)
                    (dpdc:string (ref-DPDC::GOV|DPDC|SC_NAME))
                )
                (ref-DPDC::UEV_ExecutorIsOwnerKonto executor id son)
                (XI_EnableNonceFragmentation id son nonce fragmentation-ind)
                (ref-DPDC::XE_DeployAccountWNE dpdc id son)
                (URCi_EnableNonceFragmentation id son)
            )
        )
    )
)

;; --- tables for 09_DPDC-F.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/10_DPDC-N.pact ==========
;; DpdcNonceV3: already deployed and unchanged -- see LIVE_INTERFACES

(module DPDC-N GOV
    @doc "DPDC-N is the DPDC-family module for updating the mutable metadata of existing \
        \ NFT/SFT nonces (and set-classes). It exposes C_ entrypoints to update full nonce \
        \ data in bulk plus single fields — native/ignis royalty, name, description, score, \
        \ meta-data and URIs — each gated by role checks \
        \ (Recreate/Update/ModifyRoyalties/SetUri), account-ownership enforcement, and a \
        \ guard blocking edits to already-minted NFT Set instances. It implements \
        \ OuronetPolicyV2 and DpdcNonceV2, owns policy tables, routes writes through SECURE \
        \ XI_ helpers into DPDC/DPDC-S/DPDC-F, and computes IGNIS cost previews via URCi_."
    (implements OuronetPolicyV2)
    (implements DpdcNonceV3)
    (defconst GOV|MD_DPDC-N                             (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-N_ADMIN)))
    (defcap GOV|DPDC-N_ADMIN ()                         (enforce-guard GOV|MD_DPDC-N))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DPDC-N|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-N|CALLER))
        (compose-capability (SECURE))
    )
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
        (with-capability (GOV|DPDC-N_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPDC-N_ADMIN)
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|DPDC-N_ADMIN)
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
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
        (with-capability (GOV|DPDC-N_ADMIN)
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
                (ref-P|DPDC-S:module{OuronetPolicyV2} DPDC-S)
                (mg:guard (create-capability-guard (P|DPDC-N|CALLER)))
            )
            (ref-P|DPDC::P|A_AddIMP mg)
            (ref-P|DPDC-S::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defcap SECURE ()
        true
    )
    (defcap DPDC-N|C>SET-DATA
        (id:string son:bool account:string nosc:[integer] nos:bool nost:bool new-nonces-data:[object{DpdcUdcV2.DPDC|NonceData}])
        @doc "[0] Controls Full Noce Updating, for multiple Nonces at a time"
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC-C:module{DpdcCreateV3} DPDC-C)
                (l1:integer (length nosc))
                (l2:integer (length new-nonces-data))
            )
            (enforce (= l1 l2) "Invalid Inputs for Updating Nonces")
            (UEV_RoleNftRecreateON id son account)
            (ref-DALOS::CAP_EnforceAccountOwnership account)
            (map
                (lambda
                    (idx:integer)
                    (do
                        (ref-DPDC-C::UEV_NonceDataForCreation (at idx new-nonces-data))
                        (UEV_NonceDataUpdater id son account (at idx nosc) nos nost)
                        (UEV_NotSetInstance id son (at idx nosc) nost)     
                    )
                )
                (enumerate 0 (- l1 1))
            )
            (compose-capability (P|SECURE-CALLER))
        )
    )
    (defcap DPDC-N|C>SET-ROYALTY
        (id:string son:bool account:string nosc:integer nos:bool nost:bool royalty-value:decimal)
        @doc "[1] Controls Nonce Native Royalty Updating"
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (UEV_RoleModifyRoyaltiesON id son account)
            (ref-DPDC::UEV_Royalty royalty-value)
            (compose-capability (DPDC-N|C>DATA id son account nosc nos nost))
        )
    )
    (defcap DPDC-N|C>SET-IGNIS-ROYALTY
        (id:string son:bool account:string nosc:integer nos:bool nost:bool royalty-value:decimal)
        @doc "[2] Controls Nonce Native Ignis Royalty Updating"
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (UEV_RoleModifyRoyaltiesON id son account)
            (ref-DPDC::UEV_IgnisRoyalty royalty-value)
            (compose-capability (DPDC-N|C>DATA id son account nosc nos nost))
        )
    )
    (defcap DPDC-N|C>SET-NAME
        (id:string son:bool account:string nosc:integer nos:bool nost:bool name:string)
        @doc "[3] Controls Nonce Name Updating"
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_Name name)     
            (compose-capability (DPDC-N|C>UPDATE id son account nosc nos nost))
        )
    )
    (defcap DPDC-N|C>SET-DESCRIPTION
        (id:string son:bool account:string nosc:integer nos:bool nost:bool description:string)
        @doc "[4] Controls Nonce Description Updating"
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_Description description)     
            (compose-capability (DPDC-N|C>UPDATE id son account nosc nos nost))
        )
    )
    (defcap DPDC-N|C>SET-SCORE
        (id:string son:bool account:string nosc:integer nos:bool nost:bool score:decimal)
        @doc "[5] Controls Nonce Score Updating"
        @event
        (UEV_Score score)
        (compose-capability (DPDC-N|C>UPDATE id son account nosc nos nost))
    )
    (defcap DPDC-N|C>SET-META-DATA
        (id:string son:bool account:string nosc:integer nos:bool nost:bool meta-data:object)
        @doc "[6] Controls Nonce Meta-Data Updating"
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (ref-DPDC::UEV_MetaDataBag meta-data)     
            (compose-capability (DPDC-N|C>UPDATE id son account nosc nos nost))
        )
    )
    (defcap DPDC-N|C>SET-URI
        (
            id:string son:bool account:string nosc:integer nos:bool nost:bool
            ay:object{DpdcUdcV2.URI|Type} u1:object{DpdcUdcV2.URI|Data}
            u2:object{DpdcUdcV2.URI|Data} u3:object{DpdcUdcV2.URI|Data}
        )
        @doc "[7] Controls Nonce Uri Updating"
        @event
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
            )
            (UEV_RoleSetNewUriON id son account)
            (ref-DPDC::UEV_AssetType ay)
            (ref-DPDC::UEV_UriData u1)
            (ref-DPDC::UEV_UriData u2)
            (ref-DPDC::UEV_UriData u3)
            (compose-capability (DPDC-N|C>DATA id son account nosc nos nost))
        )
    )
    (defcap DPDC-N|C>UPDATE 
        (id:string son:bool account:string nosc:integer nos:bool nost:bool)
        (UEV_RoleNftUpdateON id son account)
        (compose-capability (DPDC-N|C>DATA id son account nosc nos nost))
    )
    (defcap DPDC-N|C>DATA
        (id:string son:bool account:string nosc:integer nos:bool nost:bool)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (UEV_NonceDataUpdater id son account nosc nos nost)
            (UEV_NotSetInstance id son nosc nost)     
            (ref-DALOS::CAP_EnforceAccountOwnership account)
            (compose-capability (P|SECURE-CALLER))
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
    (defun UR_Nonce:object{DpdcUdcV2.DPDC|NonceData}
        (id:string son:bool nosc:integer nos:bool nost:bool)
        @doc "nosc = <Nonce-Or-Set-Class> ; value of either a Nonce or Set-Class \
            \ nos  = <Native-Or-Split>    ; designates either native or split for Nonce-Data \
            \ nost = <NoNCe-Or-SET>       ; designates if <nosc> is either a <nonce> or <set-class> value"
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-S:module{DpdcSetsV3} DPDC-S)
            )
            (if nost
                (if nos
                    (ref-DPDC::UR_NativeNonceData id son nosc)
                    (ref-DPDC::UR_SplitNonceData id son nosc)
                )
                (if nos
                    (ref-DPDC-S::UR_SetNonceData id son nosc)
                    (ref-DPDC-S::UR_SetSplitData id son nosc)
                )
            )
        )
    )
    (defun URCi_UpdateNonces:object{IgnisCollectorV4.OutputCumulator}
        (account:string count:integer)
        @doc "Cost preview for C_UpdateNonces (count * UsagePrice ignis|smallest; \
            \ construct with empty output list)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (price:decimal (* (dec count) (ref-IGNIS::UC_IgnisLeg "tier-smallest")))
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator price account (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun URCi_UpdateNonceField:object{IgnisCollectorV4.OutputCumulator}
        (account:string)
        @doc "Cost preview for the single-field nonce updates (Royalty, IgnisRoyalty, Name, \
            \ Description, Score, MetaData, URI) — ONE uniform price for all ~20 C_UpdateNonce* \
            \ wrappers (owner 2026-09-06). A single component key is EXACT here because every \
            \ DPSF|/DPNF| UpdateNonce* entry in IG|COMPONENTS is 17.0; if those ever diverge \
            \ this reader must take <son> and branch. Tier is setup, not usage: a nonce field \
            \ update is a config/property change per the IG|DETER rubric."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (ref-IGNIS::UC_IgnisPrice "DPNF|C_UpdateNonce" "setup")
                account (ref-IGNIS::URC_IsVirtualGasZero) [])
        )
    )
    (defun UEV_NonceDataUpdater
        (id:string son:bool account:string nosc:integer nos:bool nost:bool)
        (enforce (> nosc 0) "Operation requires greater than zero <nonce-or-set-class>")
        (if nost
            (let
                (
                    (ref-DPDC:module{DpdcV3} DPDC)
                    (ref-DPDC-F:module{DpdcFragmentsV4} DPDC-F)
                )
                (ref-DPDC::UEV_Nonce id son nosc)
                (if (not nos)
                    (ref-DPDC-F::UEV_Fragmentation id son nosc)
                    true
                )
            )
            (let
                (
                    (ref-DPDC-S:module{DpdcSetsV3} DPDC-S)
                )
                (ref-DPDC-S::UEV_SetClass id son nosc)
                (if (not nos)
                    (ref-DPDC-S::UEV_Fragmentation id son nosc)
                    true
                )
            )
        )
    )
    (defun UEV_NotSetInstance (id:string son:bool nosc:integer nost:bool)
        @doc "Blocks direct edits to an already-minted NFT Set instance's own NonceData. NFT Set \
            \ instances are individually unique combinations — each Make can combine different \
            \ constituent nonces, so each instance carries its own composition record that must \
            \ stay fixed once minted; only the Set-Class definition/template (the <nost=false> \
            \ Sets path) may be touched afterward. SFT Sets are unaffected: an SFT set-class has \
            \ exactly one shared nonce, never re-derived per Make, so its data legitimately stays \
            \ editable. See DPDC Audit #12Hc."
        (if (and nost (not son))
            (let
                (
                    (ref-DPDC:module{DpdcV3} DPDC)
                )
                (enforce
                    (= (ref-DPDC::UR_NonceClass id son nosc) 0)
                    "NFT Set instance nonces cannot have their data directly modified — edit the \
                        \ Set-Class definition instead"
                )
            )
            true
        )
    )
    (defun UEV_RoleNftRecreateON (id:string son:bool account:string)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (x:bool (ref-DPDC::UR_CA|R-Recreate id son account))
            )
            (enforce x (format "{} Collection {} Element Data cannot be Updated while using the {} Ouronet Account" [(if son "SFT" "NFT") id account]))
        )
    )
    (defun UEV_RoleNftUpdateON (id:string son:bool account:string)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (x:bool (ref-DPDC::UR_CA|R-Update id son account))
            )
            (enforce x (format "{} Collection {} Element Data cannot be Updated while using the {} Ouronet Account" [(if son "SFT" "NFT") id account]))
        )
    )
    (defun UEV_RoleModifyRoyaltiesON (id:string son:bool account:string)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (x:bool (ref-DPDC::UR_CA|R-ModifyRoyalties id son account))
            )
            (enforce x (format "{} Collection {} Element Data Royalties cannot be Updated while using the {} Ouronet Account" [(if son "SFT" "NFT") id account]))
        )
    )
    (defun UEV_RoleSetNewUriON (id:string son:bool account:string)
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (x:bool (ref-DPDC::UR_CA|R-SetUri id son account))
            )
            (enforce x (format "{} Collection {} Element Data URIs cannot be Updated while using the {} Ouronet Account" [(if son "SFT" "NFT") id account]))
        )
    )
    (defun UEV_Score (score:decimal)
        (enforce
            (= (floor score 24) score)
            (format "The score {} can have up to 24 decimals precision" [score])
        )
        (enforce
            (and
                (or (= score -1.0) (>= score 0.0))
                (<= score 100000000000.0)
            )
            "Score must be the -1.0 unscored sentinel or a non-negative value below 100 billion"
        )
    )
    (defun XI_U|NoncesData
        (id:string son:bool account:string nosc:[integer] nos:bool nost:bool new-nonce-data:[object{DpdcUdcV2.DPDC|NonceData}])
        (require-capability (SECURE))
        (let
            (
                (ref-DPDC:module{DpdcV3} DPDC)
                (ref-DPDC-S:module{DpdcSetsV3} DPDC-S)
            )
            (map
                (lambda
                    (idx:integer)
                    (if nost
                        (ref-DPDC::XE_U|NonceOrSplitData id son (at idx nosc) nos (at idx new-nonce-data))
                        (ref-DPDC-S::XB_U|NonceOrSplitData id son (at idx nosc) nos (at idx new-nonce-data))
                    )
                )
                (enumerate 0 (- (length nosc) 1))
            )
        )
    )
    (defun XI_U|NonceRoyalty
        (id:string son:bool account:string nosc:integer nos:bool nost:bool r-or-ir:bool royalty-value:decimal)
        (require-capability (SECURE))
        (let
            (
                (read-nonce-data:object{DpdcUdcV2.DPDC|NonceData} (UR_Nonce id son nosc nos nost))
                (new-nonce-data:object{DpdcUdcV2.DPDC|NonceData}
                    (if r-or-ir
                        (+
                            {"royalty" : royalty-value}
                            (remove "royalty" read-nonce-data)
                        )
                        (+
                            {"ignis" : royalty-value}
                            (remove "ignis" read-nonce-data)
                        )
                    ) 
                )
            )
            (XI_U|NoncesData id son account [nosc] nos nost [new-nonce-data])
        )
    )
    (defun XI_U|NonceNoD 
        (id:string son:bool account:string nosc:integer nos:bool nost:bool name-or-description:bool name-description:string)
        (require-capability (SECURE))
        (let
            (
                (read-nonce-data:object{DpdcUdcV2.DPDC|NonceData} (UR_Nonce id son nosc nos nost))
                (new-nonce-data:object{DpdcUdcV2.DPDC|NonceData}
                    (if name-or-description
                        (+
                            {"name" : name-description}
                            (remove "name" read-nonce-data)
                        )
                        (+
                            {"description" : name-description}
                            (remove "description" read-nonce-data)
                        )
                    ) 
                )
            )
            (XI_U|NoncesData id son account [nosc] nos nost [new-nonce-data])
        )
    )
    (defun XI_U|NonceScore
        (id:string son:bool account:string nosc:integer nos:bool nost:bool score:decimal)
        (require-capability (SECURE))
        (let
            (
                (read-nonce-data:object{DpdcUdcV2.DPDC|NonceData} (UR_Nonce id son nosc nos nost))
                (read-md:object{DpdcUdcV2.NonceMetaData} (at "meta-data" read-nonce-data))
                (updated-md:object{DpdcUdcV2.NonceMetaData}
                    (+
                        {"score" : score}
                        (remove "score" read-md)
                    )
                )
                (new-nonce-data:object{DpdcUdcV2.DPDC|NonceData}
                    (+
                        {"meta-data" : updated-md}
                        (remove "meta-data" read-nonce-data)
                    )
                )
            )
            (XI_U|NoncesData id son account [nosc] nos nost [new-nonce-data])
        )
    )
    (defun XI_NonceMetaData 
        (id:string son:bool account:string nosc:integer nos:bool nost:bool meta-data:object)
        (require-capability (SECURE))
        (let
            (
                (read-nonce-data:object{DpdcUdcV2.DPDC|NonceData} (UR_Nonce id son nosc nos nost))
                (read-md:object{DpdcUdcV2.NonceMetaData} (at "meta-data" read-nonce-data))
                (updated-md:object{DpdcUdcV2.NonceMetaData}
                    (+
                        {"meta-data" : meta-data}
                        (remove "meta-data" read-md)
                    )
                )
                (new-nonce-data:object{DpdcUdcV2.DPDC|NonceData}
                    (+
                        {"meta-data" : updated-md}
                        (remove "meta-data" read-nonce-data)
                    )
                )
            )
            (XI_U|NoncesData id son account [nosc] nos nost [new-nonce-data])
        )
    )
    (defun XI_U|NonceUri
        (
            id:string son:bool account:string nosc:integer nos:bool nost:bool
            ay:object{DpdcUdcV2.URI|Type} u1:object{DpdcUdcV2.URI|Data} u2:object{DpdcUdcV2.URI|Data} u3:object{DpdcUdcV2.URI|Data}
        )
        (require-capability (SECURE))
        (let
            (
                (read-nonce-data:object{DpdcUdcV2.DPDC|NonceData} (UR_Nonce id son nosc nos nost))
                (new-nonce-data:object{DpdcUdcV2.DPDC|NonceData}
                    (+
                        {"uri-tertiary" : u3}
                        (+
                            {"uri-secondary" : u2}
                            (+
                                {"uri-primary" : u1}
                                (+
                                    {"asset-type" : ay}
                                    (remove "asset-type" read-nonce-data)
                                )
                            )
                        )
                    ) 
                )
            )
            (XI_U|NoncesData id son account [nosc] nos nost [new-nonce-data])
        )
    )
    (defun C_UpdateNonces
        (patron:string executor:string id:string son:bool nosc:[integer] nos:bool nost:bool new-nonces-data:[object{DpdcUdcV2.DPDC|NonceData}])
        @doc "Replaces the full NonceData of several nonces (or set-classes) at once. \
            \ \
            \ Executor: ENFORCED DIRECTLY. Every one of this module's eight entrypoints \
            \ funnels into DPDC-N|C>DATA, which runs CAP_EnforceAccountOwnership on the \
            \ parameter itself, and the surrounding capability first checks that the SAME \
            \ account holds the relevant role (UEV_RoleNftUpdateON / \
            \ UEV_RoleModifyRoyaltiesON / UEV_RoleSetNewUriON). Role AND signature, both on \
            \ the named account: a rename, not an addition. \
            \ \
            \ Note the contrast with its DPDC siblings, which is the whole reason this \
            \ module was quick. 05_DPDC-R, 06_DPDC-MNG (wipes), 08_DPDC-S (definitions) and \
            \ 09_DPDC-F (fragmentation) all bottom out in DPDC::CAP_Owner, an enforce on a \
            \ DERIVED account that names no actor -- HANDOFF 4g -- and every one needed a \
            \ binder. Nonce METADATA is delegated by ROLE instead, so the actor is a \
            \ parameter and was there all along under the wrong name. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (smallest:decimal (ref-IGNIS::UC_IgnisLeg "tier-smallest"))
                (how-many:decimal (dec (length nosc)))
                (price:decimal (* how-many smallest))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (DPDC-N|C>SET-DATA id son executor nosc nos nost new-nonces-data)
                (XI_U|NoncesData id son executor nosc nos nost new-nonces-data)
                (URCi_UpdateNonces executor (length nosc))
            )
        )
    )
    (defun C_UpdateNonceRoyalty
        (patron:string executor:string id:string son:bool nosc:integer nos:bool nost:bool royalty-value:decimal)
        @doc "Sets one nonce's native royalty value. \
            \ \
            \ Executor: ENFORCED DIRECTLY. Every one of this module's eight entrypoints \
            \ funnels into DPDC-N|C>DATA, which runs CAP_EnforceAccountOwnership on the \
            \ parameter itself, and the surrounding capability first checks that the SAME \
            \ account holds the relevant role (UEV_RoleNftUpdateON / \
            \ UEV_RoleModifyRoyaltiesON / UEV_RoleSetNewUriON). Role AND signature, both on \
            \ the named account: a rename, not an addition. \
            \ \
            \ Note the contrast with its DPDC siblings, which is the whole reason this \
            \ module was quick. 05_DPDC-R, 06_DPDC-MNG (wipes), 08_DPDC-S (definitions) and \
            \ 09_DPDC-F (fragmentation) all bottom out in DPDC::CAP_Owner, an enforce on a \
            \ DERIVED account that names no actor -- HANDOFF 4g -- and every one needed a \
            \ binder. Nonce METADATA is delegated by ROLE instead, so the actor is a \
            \ parameter and was there all along under the wrong name. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-N|C>SET-ROYALTY id son executor nosc nos nost royalty-value)
            (XI_U|NonceRoyalty id son executor nosc nos nost true royalty-value)
            (URCi_UpdateNonceField executor)
        )
    )
    (defun C_UpdateNonceIgnisRoyalty
        (patron:string executor:string id:string son:bool nosc:integer nos:bool nost:bool royalty-value:decimal)
        @doc "Sets one nonce's IGNIS royalty value. \
            \ \
            \ Executor: ENFORCED DIRECTLY. Every one of this module's eight entrypoints \
            \ funnels into DPDC-N|C>DATA, which runs CAP_EnforceAccountOwnership on the \
            \ parameter itself, and the surrounding capability first checks that the SAME \
            \ account holds the relevant role (UEV_RoleNftUpdateON / \
            \ UEV_RoleModifyRoyaltiesON / UEV_RoleSetNewUriON). Role AND signature, both on \
            \ the named account: a rename, not an addition. \
            \ \
            \ Note the contrast with its DPDC siblings, which is the whole reason this \
            \ module was quick. 05_DPDC-R, 06_DPDC-MNG (wipes), 08_DPDC-S (definitions) and \
            \ 09_DPDC-F (fragmentation) all bottom out in DPDC::CAP_Owner, an enforce on a \
            \ DERIVED account that names no actor -- HANDOFF 4g -- and every one needed a \
            \ binder. Nonce METADATA is delegated by ROLE instead, so the actor is a \
            \ parameter and was there all along under the wrong name. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-N|C>SET-IGNIS-ROYALTY id son executor nosc nos nost royalty-value)
            (XI_U|NonceRoyalty id son executor nosc nos nost false royalty-value)
            (URCi_UpdateNonceField executor)
        )
    )
    (defun C_UpdateNonceName
        (patron:string executor:string id:string son:bool nosc:integer nos:bool nost:bool name:string)
        @doc "Sets one nonce's name. \
            \ \
            \ Executor: ENFORCED DIRECTLY. Every one of this module's eight entrypoints \
            \ funnels into DPDC-N|C>DATA, which runs CAP_EnforceAccountOwnership on the \
            \ parameter itself, and the surrounding capability first checks that the SAME \
            \ account holds the relevant role (UEV_RoleNftUpdateON / \
            \ UEV_RoleModifyRoyaltiesON / UEV_RoleSetNewUriON). Role AND signature, both on \
            \ the named account: a rename, not an addition. \
            \ \
            \ Note the contrast with its DPDC siblings, which is the whole reason this \
            \ module was quick. 05_DPDC-R, 06_DPDC-MNG (wipes), 08_DPDC-S (definitions) and \
            \ 09_DPDC-F (fragmentation) all bottom out in DPDC::CAP_Owner, an enforce on a \
            \ DERIVED account that names no actor -- HANDOFF 4g -- and every one needed a \
            \ binder. Nonce METADATA is delegated by ROLE instead, so the actor is a \
            \ parameter and was there all along under the wrong name. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-N|C>SET-NAME id son executor nosc nos nost name)
            (XI_U|NonceNoD id son executor nosc nos nost true name)
            (URCi_UpdateNonceField executor)
        )
    )
    (defun C_UpdateNonceDescription
        (patron:string executor:string id:string son:bool nosc:integer nos:bool nost:bool description:string)
        @doc "Sets one nonce's description. \
            \ \
            \ Executor: ENFORCED DIRECTLY. Every one of this module's eight entrypoints \
            \ funnels into DPDC-N|C>DATA, which runs CAP_EnforceAccountOwnership on the \
            \ parameter itself, and the surrounding capability first checks that the SAME \
            \ account holds the relevant role (UEV_RoleNftUpdateON / \
            \ UEV_RoleModifyRoyaltiesON / UEV_RoleSetNewUriON). Role AND signature, both on \
            \ the named account: a rename, not an addition. \
            \ \
            \ Note the contrast with its DPDC siblings, which is the whole reason this \
            \ module was quick. 05_DPDC-R, 06_DPDC-MNG (wipes), 08_DPDC-S (definitions) and \
            \ 09_DPDC-F (fragmentation) all bottom out in DPDC::CAP_Owner, an enforce on a \
            \ DERIVED account that names no actor -- HANDOFF 4g -- and every one needed a \
            \ binder. Nonce METADATA is delegated by ROLE instead, so the actor is a \
            \ parameter and was there all along under the wrong name. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-N|C>SET-DESCRIPTION id son executor nosc nos nost description)
            (XI_U|NonceNoD id son executor nosc nos nost false description)
            (URCi_UpdateNonceField executor)
        )
    )
    (defun C_UpdateNonceScore
        (patron:string executor:string id:string son:bool nosc:integer nos:bool nost:bool score:decimal)
        @doc "Sets one nonce's score. \
            \ \
            \ Executor: ENFORCED DIRECTLY. Every one of this module's eight entrypoints \
            \ funnels into DPDC-N|C>DATA, which runs CAP_EnforceAccountOwnership on the \
            \ parameter itself, and the surrounding capability first checks that the SAME \
            \ account holds the relevant role (UEV_RoleNftUpdateON / \
            \ UEV_RoleModifyRoyaltiesON / UEV_RoleSetNewUriON). Role AND signature, both on \
            \ the named account: a rename, not an addition. \
            \ \
            \ Note the contrast with its DPDC siblings, which is the whole reason this \
            \ module was quick. 05_DPDC-R, 06_DPDC-MNG (wipes), 08_DPDC-S (definitions) and \
            \ 09_DPDC-F (fragmentation) all bottom out in DPDC::CAP_Owner, an enforce on a \
            \ DERIVED account that names no actor -- HANDOFF 4g -- and every one needed a \
            \ binder. Nonce METADATA is delegated by ROLE instead, so the actor is a \
            \ parameter and was there all along under the wrong name. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-N|C>SET-SCORE id son executor nosc nos nost score)
            (XI_U|NonceScore id son executor nosc nos nost score)
            (URCi_UpdateNonceField executor)
        )
    )
    (defun C_UpdateNonceMetaData
        (patron:string executor:string id:string son:bool nosc:integer nos:bool nost:bool meta-data:object)
        @doc "Sets one nonce's metadata bag. \
            \ \
            \ Executor: ENFORCED DIRECTLY. Every one of this module's eight entrypoints \
            \ funnels into DPDC-N|C>DATA, which runs CAP_EnforceAccountOwnership on the \
            \ parameter itself, and the surrounding capability first checks that the SAME \
            \ account holds the relevant role (UEV_RoleNftUpdateON / \
            \ UEV_RoleModifyRoyaltiesON / UEV_RoleSetNewUriON). Role AND signature, both on \
            \ the named account: a rename, not an addition. \
            \ \
            \ Note the contrast with its DPDC siblings, which is the whole reason this \
            \ module was quick. 05_DPDC-R, 06_DPDC-MNG (wipes), 08_DPDC-S (definitions) and \
            \ 09_DPDC-F (fragmentation) all bottom out in DPDC::CAP_Owner, an enforce on a \
            \ DERIVED account that names no actor -- HANDOFF 4g -- and every one needed a \
            \ binder. Nonce METADATA is delegated by ROLE instead, so the actor is a \
            \ parameter and was there all along under the wrong name. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-N|C>SET-META-DATA id son executor nosc nos nost meta-data)
            (XI_NonceMetaData id son executor nosc nos nost meta-data)
            (URCi_UpdateNonceField executor)
        )
    )
    (defun C_UpdateNonceURI
        (
            patron:string executor:string id:string son:bool nosc:integer nos:bool nost:bool
            ay:object{DpdcUdcV2.URI|Type} u1:object{DpdcUdcV2.URI|Data} u2:object{DpdcUdcV2.URI|Data} u3:object{DpdcUdcV2.URI|Data}
        )
        @doc "Sets one nonce's asset type and up to three URI records. \
            \ \
            \ Executor: ENFORCED DIRECTLY. Every one of this module's eight entrypoints \
            \ funnels into DPDC-N|C>DATA, which runs CAP_EnforceAccountOwnership on the \
            \ parameter itself, and the surrounding capability first checks that the SAME \
            \ account holds the relevant role (UEV_RoleNftUpdateON / \
            \ UEV_RoleModifyRoyaltiesON / UEV_RoleSetNewUriON). Role AND signature, both on \
            \ the named account: a rename, not an addition. \
            \ \
            \ Note the contrast with its DPDC siblings, which is the whole reason this \
            \ module was quick. 05_DPDC-R, 06_DPDC-MNG (wipes), 08_DPDC-S (definitions) and \
            \ 09_DPDC-F (fragmentation) all bottom out in DPDC::CAP_Owner, an enforce on a \
            \ DERIVED account that names no actor -- HANDOFF 4g -- and every one needed a \
            \ binder. Nonce METADATA is delegated by ROLE instead, so the actor is a \
            \ parameter and was there all along under the wrong name. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (with-capability (DPDC-N|C>SET-URI id son executor nosc nos nost ay u1 u2 u3)
            (XI_U|NonceUri id son executor nosc nos nost ay u1 u2 u3)
            (URCi_UpdateNonceField executor)
        )
    )
)

;; --- tables for 10_DPDC-N.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

