;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_01/0_Interfaces/02_Core.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface OuronetPolicyV2
    @doc "Interface exposing OuronetPolicyV2 Functions, which are needed for intermodule communication \
        \ Each Module must have these Functions for these Purposes"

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
    ;;
    ;;TWO TABLES, AND THEY ARE NOT TWO SHAPES OF THE SAME THING.
    ;;
    ;;`P|S` backs a KEYED table: one named guard per row, answering "give me THE guard called X".
    ;;Every entry in the tree is a `<MODULE>|Remote<Target>Gov`, read by name at SETUP time to
    ;;COMPOSE account governors -- `(UEV_GuardOfAny [(create-capability-guard (DPDC.DPDC|GOV))
    ;;(P|UR "DPDC-S|RemoteDpdcGov") ...])`. Two read sites in the whole codebase, both cold.
    ;;
    ;;`P|MS` backs a SINGLE row holding a LIST, answering "is ANY of my registered peers in scope
    ;;right now?". Hot path: every `P|UEV_IMC` on every protected call.
    ;;
    ;;THE LIST SHAPE IS FORCED, NOT CHOSEN. `P|UEV_IMC` takes NO ARGUMENTS, and Pact has no
    ;;`msg.sender` -- a callee cannot learn who called it. So it cannot do a keyed lookup; the only
    ;;question it can ask is set-membership-by-proof, which is inherently O(N). The O(1)
    ;;alternative would be making every caller name itself, i.e. a new parameter on several hundred
    ;;protected signatures. And one row holding a list is ONE read, where a row-per-guard table
    ;;would need `keys`/`select` -- a full scan plus N reads. The list is the cheap variant.
    ;;
    ;;THE COST, MEASURED 2026-09-20 rather than guessed. `P|UEV_IMC` = `8 + 8.1*N` gas:
    ;;    N= 16 -> 138      N= 64 ->  527      N=256 -> 2082
    ;;Dead linear, no short-circuit (`UEV_Any` maps `UC_Try` over the whole chain). Against a
    ;;2,000,000 block limit the real chains are nothing: 46 tables, mean 7.1 guards, max 29
    ;;(DALOS -- every module calls it; IGNIS is second at 25 because every module bills). The
    ;;chain length IS the dependency graph, so legitimate growth was never the threat.
    ;;
    ;;THE THREAT WAS UNBOUNDED DUPLICATE GROWTH. `P|A_AddIMP` used to be a blind append: replaying
    ;;one module's `P|A_Define` took IGNIS from 16 entries to 17, and every duplicate taxes every
    ;;IMC-gated call on the chain forever while nothing reports it. `P|A_AddIMP` is now idempotent,
    ;;which makes `P|A_Define` safe to replay and retires the hazard instead of routing around it.
    ;;`P|A_RemoveIMP` and `P|A_SetIMP` close the other half: until 2026-09-20 there was NO WAY to
    ;;revoke a retired or compromised peer short of upgrading the module.
    ;;
    ;;THE SEED. Every chain begins with the module's OWN `(create-capability-guard (SECURE))`,
    ;;written in by `P|A_AddIMP`'s `with-default-read` default. That is how a module reaches its
    ;;own `P|UEV_IMC`-gated functions, so `P|A_RemoveIMP` refuses to drop it and `P|A_SetIMP`
    ;;refuses a list without it. Losing it walls a module off from itself.
    ;;
    ;;Composition is auditable at any time: `REPL/tools/_impdiff.py` derives the intended chain
    ;;from every module's `P|A_Define` and diffs it against a live snapshot.
    (defschema P|S
        policy:guard
    )
    (defschema P|MS
        m-policies:[guard]
    )
    ;;{P3}  tables  ⟨cannot exist in an interface⟩
    ;;{P4}  capabilities
    ;;{P5}  functions
    (defun P|UR:guard (policy-name:string)
        @doc "Reads a Policy from the local module Policy Table"
    )
    (defun P|UR_IMP:[guard] ()
        @doc "Reads the whole Intermodule Policy Guard Chain"
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        @doc "Adds a Policy in the local module Policy Table"
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Add a Policy in the local Policy Guard Chain. IDEMPOTENT: adding a guard that is \
            \ already present is a no-op, so `P|A_Define` is safe to replay."
    )
    (defun P|A_RemoveIMP (policy-guard:guard)
        @doc "Revoke a Policy from the local Policy Guard Chain. Removes every occurrence, and \
            \ refuses to drop the module's own SECURE seed."
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        @doc "Replace the whole local Policy Guard Chain. Deduplicates; enforces that the \
            \ module's own SECURE seed is present."
    )
    (defun P|A_Define ()
        @doc "Defines in each module the policies that are needed for intermodule communication"
    )
    (defun P|UEV_IMC ()
        @doc "Defines the Intermodule Guards"
    )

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
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]

)

;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface OuronetDalosV5
    @doc "Interface exposing the DALOS public API — the sovereign identity, account and \
        \ ledger core. Declares the account and ledger readers, account-ownership \
        \ enforcement, virtual-gas and action-price readers, and the governance hooks \
        \ that other Ouronet modules reference for account authority."

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables  ⟨cannot exist in an interface⟩
    ;;{G4}  capabilities
    ;;{G5}  functions
    ;;
    ;;  [GOV]
    ;;
    (defun GOV|DALOS|SC_STOA-NAME ())
    (defun GOV|DALOS|GUARD ())
    ;;
    (defun GOV|Demiurgoi ())
    (defun GOV|DalosKey ())
    (defun GOV|AutostakeKey ())
    (defun GOV|VestingKey ())
    (defun GOV|LiquidKey ())
    (defun GOV|OuroborosKey ())
    (defun GOV|SwapKey ())
    (defun GOV|DHVKey ())
    ;;
    (defun GOV|DALOS|SC_NAME ())
    (defun GOV|ATS|SC_NAME ())
    (defun GOV|VST|SC_NAME ())
    (defun GOV|LIQUID|SC_NAME ())
    (defun GOV|OUROBOROS|SC_NAME ())
    (defun GOV|SWP|SC_NAME ())
    (defun GOV|DHV1|SC_NAME ())
    (defun GOV|DHV2|SC_NAME ())
    ;;
    (defun GOV|DALOS|PBL ())
    (defun GOV|ATS|PBL ())
    (defun GOV|VST|PBL ())
    (defun GOV|LIQUID|PBL ())
    (defun GOV|OUROBOROS|PBL ())
    (defun GOV|SWP|PBL ())
    (defun GOV|DHV|PBL ())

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
    ;;  SCHEMAS
    ;;
    (defschema DPTF|BalanceSchema
        @doc "Schema that Stores Account Balances for DPTF Tokens (True Fungibles)\
            \ Key for the Table is a string composed of: <DPTF id> + BAR + <account> \
            \ This ensure a single entry per DPTF id per account. \
            \ As an Exception OUROBOROS and IGNIS Account Data is Stored at the DALOS Account Level"
        balance:decimal
        frozen:bool
        role-burn:bool
        role-mint:bool
        role-fee-exemption:bool
        role-transfer:bool
        ;;
        ;;ForSelect, store Key Make-up
        id:string
        account:string
    )
    (defschema CanonicalStoaIds
        @doc "#65fL Phase 8b: OURO/WSTOA/SSTOA's canonical token ids, all 3 read together \
            \ in ONE table read (all 3 live on the same DALOS|PropertiesTable row) — \
            \ for a caller (SWPI::URC_WorthWSTOA and its FromRaw/FromGraph siblings) that \
            \ previously needed all 3 identities via 3 separate UR_OuroborosID/ \
            \ UR_WrappedStoaID/UR_SilverStoaID calls, each independently re-reading the \
            \ same row. Field names match DALOS|PropertiesSchema's own field names \
            \ exactly, so the read is a pure passthrough — no renaming/reconstruction."
        gas-source-id:string      ;;OUROBOROS
        wrapped-stoa-id:string    ;;OWS - Ouronet Wrapped Stoa
        silver-stoa-id:string     ;;OSS - Ouronet Silver (Liquid) Stoa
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
    ;;
    (defun CT_Info ())
    (defun CT_VirtualGasData ())
    ;;
    ;;  [UDC]
    ;;
    (defun UDC_TrueFungibleAccount:object{DPTF|BalanceSchema}
        (a:decimal b:bool c:bool d:bool e:bool f:bool g:string h:string)
    )
    (defun UDC_BlankTrueFungible:object{DPTF|BalanceSchema} (account:string))
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;
    ;;  [UR]
    ;;
    ;;  [0]     DALOS|KadenaLedger:{DALOS|StoaSchema}
    (defun UR_StoaLedger:[string] (stoa:string))
    ;;  [1]     DALOS|PropertiesTable:{DALOS|PropertiesSchema}
    (defun UR_GAP:bool ())
    (defun UR_DemiurgoiID:[string] ())
    (defun UR_UnityID:string ())
    (defun UR_OuroborosID:string ())
    (defun UR_OuroborosPrice:decimal ())
    (defun UR_IgnisID:string ())
    (defun UR_AurynID:string ())
    (defun UR_EliteAurynID:string ())
    (defun UR_WrappedStoaID:string ())
    (defun UR_SilverStoaID:string ())
    ;;#65fL Phase 8b: OURO/WSTOA/SSTOA together, one read instead of 3 — see the
    ;;CanonicalStoaIds schema's own doc.
    (defun UR_CanonicalStoaIds:object{CanonicalStoaIds} ())
    (defun UR_GoldenStoaID:string ())
    (defun UR_UrStoaID:string ())
    (defun UR_DispoType:integer ())
    (defun UR_DispoTDP:decimal ())
    (defun UR_DispoTDS:decimal ())
    (defun UR_OuroAutoPriceUpdate:bool ())
    ;;  [2]     DALOS|GasManagementTable:{DALOS|GasManagementSchema}
    (defun UR_Tanker:string ())
    (defun UR_VirtualToggle:bool ())
    (defun UR_VirtualSpent:decimal ())
    (defun UR_NativeToggle:bool ())
    (defun UR_AccountCreationStoa:bool ())
    (defun UR_NativeSpent:decimal ())
    (defun UR_AutoFuel:bool ())
    ;; [3]      DALOS|PricesTable:{DALOS|PricesSchema}
    (defun UR_UsagePrice:decimal (action:string))
    ;; [4]      DALOS|AccountTable:{DALOS|AccountSchema}
    (defun UR_AccountPublicKey:string (account:string))
    (defun UR_AccountGuard:guard (account:string))
    (defun UR_AccountStoa:string (account:string))
    (defun UR_AccountSovereign:string (account:string))
    (defun UR_AccountGovernor:guard (account:string))
    (defun UR_AccountProperties:[bool] (account:string))
    (defun UR_AccountType:bool (account:string))
    (defun UR_AccountPayableAs:bool (account:string))
    (defun UR_AccountPayableBy:bool (account:string))
    (defun UR_AccountPayableByMethod:bool (account:string))
    (defun UR_AccountNonce:integer (account:string))
    (defun UR_Elite (account:string))
    ;;  [4.1]   ELITE Info
    (defun UR_Elite-Class (account:string))
    (defun UR_Elite-Name (account:string))
    (defun UR_Elite-Tier (account:string))
    (defun UR_Elite-Tier-Major:integer (account:string))
    (defun UR_Elite-Tier-Minor:integer (account:string))
    (defun UR_Elite-DEB (account:string))
    (defun UR_EliteIdSet:[string] ())
    (defun URC_IzEliteAurynClass:bool (id:string))
    (defun UR_EliteTotal:decimal (account:string))
    (defun UR_EliteChokePointLive:bool ())
    ;;  [4.2]   TrueFungible INFO
    (defun UR_TrueFungible:object{DPTF|BalanceSchema} (account:string snake-or-gas:bool))
    (defun UR_TF_AccountSupply:decimal (account:string snake-or-gas:bool))
    (defun UR_TF_AccountRoleBurn:bool (account:string snake-or-gas:bool))
    (defun UR_TF_AccountRoleMint:bool (account:string snake-or-gas:bool))
    (defun UR_TF_AccountRoleTransfer:bool (account:string snake-or-gas:bool))
    (defun UR_TF_AccountRoleFeeExemption:bool (account:string snake-or-gas:bool))
    (defun UR_TF_AccountFreezeState:bool (account:string snake-or-gas:bool))
    (defun UR_AutonomicRoles:bool (account:string))
    ;;
    ;;  [URC]
    ;;
    (defun URC_IgnisGasDiscount:decimal (account:string))
    (defun URC_StoaGasDiscount:decimal (account:string))
    (defun URC_GasDiscount:decimal (account:string native:bool))
    (defun URC_SplitSTOAPrices:[decimal] (account:string stoa-price:decimal))
    (defun URC_SplitSTOAPricesFull:[decimal] (stoa-price:decimal))
    (defun URC_Transferability:bool (sender:string receiver:string method:bool))
    ;;{5.4}  Validate [UEV/CAP]
    ;;
    ;;  [UEV]
    ;;
    (defun UEV_NotSmartOuronetAccount (account:string))
    (defun UEV_StandardAccOwn (account:string))
    (defun UEV_SmartAccOwn (account:string))
    (defun UEV_EnforceAccountExists (dalos-account:string))
    (defun UEV_EnforceAccountType (account:string smart:bool))
    (defun UEV_EnforceTransferability (sender:string receiver:string method:bool))
    (defun UEV_SenderWithReceiver (sender:string receiver:string))
        ;;
    (defun UEV_StoaCollectionState (state:bool))
    (defun UEV_IgnisCollectionState (state:bool))
    (defun UEV_IgnisCollectionRequirements ())
        ;;
    (defun UEV_Glyph (account:string))
    ;;
    ;;  [CAP]
    ;;
    (defun CAP_EnforceAccountOwnership (account:string))
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;
    ;;  [X]
    ;;
    (defun XB_UpdateOuroPrice (price:decimal))
    (defun XE_UpdateTreasury (type:integer tdp:decimal tds:decimal))
    (defun XE_IgnisIncrement (native:bool increment:decimal))
    (defun XE_IncrementOuronetAccountNonce (account:string))
    (defun XE_UpdateElite (account:string amount:decimal))
    (defun XE_SetEliteIdSet (ids:[string]))
    (defun XE_AdjustEliteTotal (account:string delta:decimal))
    (defun XB_UpdateBalance (account:string snake-or-gas:bool new-balance:decimal))
    (defun XE_UpdateFreeze (account:string snake-or-gas:bool new-freeze:bool))
    (defun XE_UpdateBurnRole (account:string snake-or-gas:bool new-burn:bool))
    (defun XE_UpdateMintRole (account:string snake-or-gas:bool new-mint:bool))
    (defun XE_UpdateFeeExemptionRole (account:string snake-or-gas:bool new-fee-exemption:bool))
    (defun XE_UpdateTransferRole (account:string snake-or-gas:bool new-transfer:bool))
    ;;{5.7}  User [A/C]
    ;;
    ;;  [A]
    ;;
    (defun A_MigrateLiquidFunds:decimal (patron:string executor:string migration-target-stoa-account:string))
    (defun A_SetEliteChokePointLive (patron:string executor:string live:bool))
    (defun A_ToggleOAPU (patron:string executor:string oapu:bool))
    (defun A_ToggleGAP (patron:string executor:string gap:bool))
    (defun A_DeploySmartAccount (executor:string guard:guard stoa:string sovereign:string public:string))
    (defun A_DeployStandardAccount (executor:string guard:guard stoa:string public:string))
    (defun A_ToggleGasCollection (patron:string executor:string native:bool toggle:bool))
    (defun A_ToggleAccountCreationStoa (patron:string executor:string toggle:bool))
    (defun A_SetIgnisSourcePrice (patron:string executor:string price:decimal))
    (defun A_SetAutoFueling (patron:string executor:string toggle:bool))
    (defun A_UpdatePublicKey (patron:string executor:string new-public:string))
    (defun A_UpdateUsagePrice (patron:string executor:string action:string new-price:decimal))
    ;;
    ;;  [C]
    ;;
    (defun C_ControlSmartAccount
        (patron:string executor:string payable-as-smart-contract:bool payable-by-smart-contract:bool payable-by-method:bool)
    )
    (defun C_DeploySmartAccount (executor:string guard:guard stoa:string sovereign:string public:string))
    (defun C_DeployStandardAccount (executor:string guard:guard stoa:string public:string))
    (defun C_RotateGovernor (patron:string executor:string governor:guard))
    (defun C_RotateGuard (patron:string executor:string new-guard:guard safe:bool))
    (defun C_RotateStoa (patron:string executor:string stoa:string))
    (defun C_RotateSovereign (patron:string executor:string new-sovereign:string))


    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun UC_GuardProtocol:string (g:guard))
    (defun UEV_EnforceGuardProtocol (g:guard is-keyset-based:bool))
    (defun UEV_enforce-notional-at-floor:bool ())
    (defun URH_AccountCounter ())
    (defun URH_AccountCount:integer ())
    (defun URH_AccountKeys:[string] ())

    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    ;; NOT `(defconst GOV|MD_DALOS ...)`: an interface constant is evaluated at INTERFACE
    ;; load time, which is BEFORE the module exists, and both values call module code --
    ;; `(GOV|Demiurgoi)` is a defun and `DALOS|SC_KEY` is a module defconst. Declaring them
    ;; aborts the load with "Cannot find module". Exposed as GUARD-RETURNING FUNCTIONS instead,
    ;; the shape DALOS already uses for `GOV|DALOS|GUARD`.
    (defun GOV|MD_DALOS|GUARD:guard ())
    (defun GOV|SC_DALOS|GUARD:guard ())
)
;;
(module DALOS GOV
    @doc "DALOS — the sovereign identity, executor and ledger core of Ouronet. Owns the \
        \ Stoa ledger (native-coin balances), the Ouronet executor registry (smart and \
        \ standard accounts with their governance guards), global properties, virtual-gas \
        \ management, action prices and ELITE accounts, plus the namespace and keyset \
        \ governance. Every other module references DALOS to resolve executor ownership \
        \ and authority."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements stoa-ns.gas-payer-v1)
    ;;THE THREE ACCOUNT READERS THE UNITY VESTA VAULT NEEDS, declared on the Stoa side so their
    ;;TYPE resolves on a chain that has no DALOS. `UR_AccountGuard`, `UR_AccountStoa` and
    ;;`UEV_EnforceAccountExists` are already declared by `OuronetDalosV3` and already defined
    ;;below; this adds no function and changes no signature.
    ;;
    ;;WHY IT IS HERE AND NOT SOLVED ON THE UNITY SIDE. `UNITY` is deployed on all ten
    ;;StoaChain chains, because native Unity is a coin. Its vault is keyed by OURONET account,
    ;;so paying a claimant means asking DALOS who owns the claim and where it is paid -- and
    ;;naming `ouronet-ns.DALOS` made UNITY undeployable off chain 0, since Pact resolves a
    ;;module name when it COMPILES and no chain-guard can defer that. UNITY therefore holds a
    ;;STORED MODREF typed `module{stoa-ns.StoaAccountReaderV1}`, and a modref is only
    ;;assignable from a module that really implements the interface -- conformance is checked
    ;;on the VALUE. So this line is what makes DALOS registrable there.
    ;;
    ;;IT CASCADES NOTHING. `OuronetDalosV3` is untouched, so no consumer of DALOS changes; the
    ;;only consequence is that DALOS itself redeploys.
    (implements stoa-ns.StoaAccountReaderV1)
    (implements OuronetPolicyV2)
    (implements OuronetDalosV5)

    ;;<=========================================================================>
    ;;{#}  GASSTATION
    ;;
    ;;Ouronet DALOS Gas-Station
    (defconst DALOS|GAS-BUDGET                          2000000)
    (defconst DALOS|GAS-PRICE-HEADROOM-ANU              100)
    ;;
    (defcap GAS_PAYER:bool (user:string limit:integer price:decimal)
        (let
            (
                (iz-single:bool (contains "exec-code" (read-msg)))
                (exec-lines:[string] (at "exec-code" (read-msg)))
                (n:integer (length exec-lines))
            )
            ;;GENERAL CHECKS
            ;;2]Enforce either GOV|MD_DALOS guard or maximum gas notional 0.02
            (enforce-one
                "Add multiple conditions needed to use Ouronet DALOS Gas-Station"
                [
                    (enforce-guard GOV|MD_DALOS)
                    (UEV_enforce-notional-at-floor)
                    ;;(enforce-guard (ref-U|ST::UEV_max-gas-notional 0.02))
                ]
            )
            ;;UNREACHABLE: <iz-single> and <exec-lines> are bound in the SAME let above, and Pact
            ;;evaluates both eagerly -- so (at "exec-code" …) raises on a message without the key
            ;;before this enforce is ever consulted. A caller who omits exec-code sees
            ;;`Key "exec-code" not found in object: {}` instead of this message. Pinned AS IT
            ;;BEHAVES in REPL/modules/DALOS-ADMIN.repl <<DALOS-G1e>>. To make it live, bind
            ;;<exec-lines> lazily (inside the branch) or hoist this check above the let.
            (enforce iz-single "Only for transactions with code")
            ;; Exec-code: 1 = single allowed form; 2 = only both coin.C_; 3 = namespace+IGNIS+(let
            (enforce (>= n 1) "Empty exec code")
            ;;UNREACHABLE: the line above already enforces n >= 1, and `n=1 or n=2 or n>=3` then
            ;;covers every remaining integer -- a tautology. It reads like a whitelist of accepted
            ;;shapes and is a no-op; the real shape enforcement is the enforce-one below. No input
            ;;can trip it. Demonstrated in REPL/modules/DALOS-ADMIN.repl <<DALOS-G1e>>.
            (enforce (fold (or) false [(= n 1) (= n 2) (>= n 3)]) "Exec code must be 1 form, 2 coin forms, or namespace+IGNIS+let (3+ lines)")
            (enforce-one
                "Payable Modules / form count not satisfied"
                [
                    ;; Case 1: single top-level form — coin.C_, ouronet-ns.TS, or ouronet-ns.DSP only
                    ;;NOTE ON THE MESSAGES BELOW THIS POINT: every enforce / enforce-one nested
                    ;;inside this enforce-one is MUTE. Pact tries each branch, and when all fail
                    ;;it raises the OUTER enforce-one's own message -- so a caller always sees
                    ;;"Payable Modules / form count not satisfied" and never the specific reason.
                    ;;That includes the nested enforce-one "First form must be coin.C_, …", whose
                    ;;message is swallowed exactly like a nested enforce's. Demonstrated by
                    ;;REPL/modules/DALOS-ADMIN.repl <<DALOS-G2c>>, which drives (bogus.thing) and
                    ;;receives the outer message. These strings document intent; they are not
                    ;;diagnostics. If per-case feedback is wanted, the cases have to be dispatched
                    ;;with `if` on the form count instead of raced by enforce-one.
                    (enforce 
                        (fold (and) true
                            [
                                (enforce (= n 1) "Single form required for coin/TS/DSP")
                                (enforce-one "First form must be coin.C_, ouronet-ns.TS, or ouronet-ns.DSP"
                                    [
                                        (enforce (= "(coin.C_" (take 8 (at 0 exec-lines))) "Only STOA coin Client Functions allowed")
                                        (enforce (= "(ouronet-ns.TS" (take 14 (at 0 exec-lines))) "Only TALOS or DSP Modules allowed")
                                        (enforce (= "(ouronet-ns.DSP" (take 15 (at 0 exec-lines))) "Only TALOS or DSP Modules allowed")
                                        (enforce (= "(ouronet-ns.STOAICO." (take 20 (at 0 exec-lines))) "Only STOAICO Modules allowed")
                                    ]
                                )
                            ]
                        )
                        "Ouronet GasStation Case 1 Enforcement Fail!"
                    )
                    ;; Case 2: two top-level forms — both must be coin.C_ (e.g. CreateAccount + Collect)
                    (enforce
                        (fold (and) true
                            [
                                (enforce (= n 2) "Two forms only allowed when both are coin.C_")
                                (enforce (= "(coin.C_" (take 8 (at 0 exec-lines))) "First form must be coin.C_")
                                (enforce (= "(coin.C_" (take 8 (at 1 exec-lines))) "Second form must be coin.C_")
                            ]
                        )
                        "Ouronet GasStation Case 2 Enforcement Fail!"
                    )
                    ;; Case 3: three+ top-level forms — namespace + IGNIS DONATION + (let ...)
                    ;;
                    ;;THE SPONSORED-LET PRODUCT, and it is a PRODUCT, not a leak. The caller pays
                    ;;IGNIS through form 1 and the station funds form 2 -- an arbitrary `let` block
                    ;;of any size -- plus anything appended after it. Forms beyond index 2 are
                    ;;deliberately NOT inspected: they are what the payment BUYS. Rationed
                    ;;execution, with the ration priced at the door.
                    ;;
                    ;;THE DOOR MOVED, 2026-09-20. It used to be a direct
                    ;;`IGNIS.XE_CollectIgnis(... UDC_CustomCodeCumulator)`. That call no longer
                    ;;exists as a client entrypoint: the collectors became IMC-gated X_ functions,
                    ;;so exec-code -- which has no calling module -- cannot reach them. The door is
                    ;;now a TRANSMUTE of the IGNIS DPTF through Talos, which is the IGNIS donation
                    ;;(see TFT::C_Transmute's @doc). It carries a 25-IGNIS floor for exactly this
                    ;;reason: the transmute itself is ignis-free and the station pays the STOA, so
                    ;;without a floor a 0.001 transmute would be a free sponsored transaction,
                    ;;repeatable until the station drained.
                    ;;
                    (enforce
                        (fold (and) true
                            [
                                (enforce (>= n 3) "Three+ lines only for namespace+donation+let pattern")
                                (enforce (= "(namespace \"ouronet-ns\")" (at 0 exec-lines)) "Namespace entry must be (namespace \"ouronet-ns\")")
                                ;;TWO DOORS: pay, or prove who you are (signature, not text).
                                ;;`enforce-one` NOT `fold (or)`: enforce raises, so a fold-or over
                                ;;enforces is an AND that refuses BOTH doors. Inner `fold (and)`
                                ;;keeps the guard from being shadowed. The guard sits HERE because
                                ;;buy-gas failures cost the station nothing; body failures do not.
                                ;;modules/dalos/gas-station-notes.md 1-4 · G2g G2h G2k
                                (enforce-one "Second form must be the IGNIS donation, or the whitelisted account's ownership enforcement"
                                    [
                                        (enforce (= "(TS01-C1.DPTF|C_Transmute" (take 25 (at 1 exec-lines))) "Second form must be the Talos IGNIS donation TS01-C1.DPTF|C_Transmute")
                                        (fold (and) true
                                            [
                                                (UEV_SmartAccOwn (GOV|DALOS|SC_NAME))
                                                (enforce (= (format "(DALOS.CAP_EnforceAccountOwnership \"{}\")" [(GOV|DALOS|SC_NAME)]) (at 1 exec-lines)) "Second form can be a DALOS Account ownership enforcement")
                                            ]
                                        )
                                    ]
                                )
                                (enforce (= "(let" (take 4 (at 2 exec-lines))) "Third form must start with (let")
                            ]
                        )
                        "Ouronet GasStation Case 3 Enforcement Fail!"
                    )
                ]
            )
            ;;
            (compose-capability (DALOS|NATIVE-AUTOMATIC))
        )
    )
    (defun create-gas-payer-guard:guard ()
        GOV|DALOS|GUARD
    )
    (defun CT_VirtualGasData ()                         (at 0 ["VirtualGasData"]))
    (defun UEV_enforce-notional-at-floor:bool ()
        @doc "Enforces that gas-price * gas-limit stays within DALOS|GAS-BUDGET gas units \
            \ priced at the CURRENT protocol minimum. Takes NO argument on purpose: the floor \
            \ is read live from <coin> on every enforcement, so the allowance no longer decays \
            \ as the minimum gas price rises. Comparison is scaled UP into ANU by multiplying, \
            \ never dividing, so no precision is lost."
        (let
            (
                (gas-price:decimal      (at "gas-price" (chain-data)))
                (gas-limit:integer      (at "gas-limit" (chain-data)))
                (floor-anu:integer      (coin.UC_MinimumGasPriceANU))
                (ceiling-anu:integer    (+ floor-anu DALOS|GAS-PRICE-HEADROOM-ANU))
            )
            (enforce
                (<= (* (* gas-price (dec gas-limit)) 1000000000000.0)
                    (* (dec DALOS|GAS-BUDGET) (dec ceiling-anu)))
                (format
                    "Gas notional exceeds the Gas-Station allowance of {} gas at the current protocol minimum of {} ANU"
                    [DALOS|GAS-BUDGET floor-anu]
                )
            )
        )
    )

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DALOS                              (keyset-ref-guard (GOV|Demiurgoi)))
    (defconst GOV|SC_DALOS                              (keyset-ref-guard DALOS|SC_KEY))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|DALOS_ADMIN)))
    (defcap GOV|DALOS_ADMIN ()
        @event
        (enforce-one
            "DALOS Admin not satisfed"
            [
                (enforce-guard GOV|MD_DALOS)
                (enforce-guard GOV|SC_DALOS)
            ]
        )
    )
    (defcap GOV|GAP (gap:bool)
        @event
        (let
            (
                (current-gap:bool (UR_GAP))
            )
            ;;AUTHORISATION FIRST (2026-09-16). The admin gate used to sit BELOW this enforce,
            ;;so a caller asking for the value GAP already holds was refused by the business
            ;;rule with the admin gate never consulted -- the shadowed-gate shape of the
            ;;2026-09-14 ruling. The correctly-ordered twin is ten lines down in this same
            ;;file (DALOS|C>TOGGLE-ACCOUNT-CREATION-STOA), which is why only a scan found this.
            (compose-capability (GOV|DALOS_ADMIN))
            (enforce (!= gap current-gap) (format "GAP is already toggled to {}" [gap]))
        )
    )
    (defcap GOV|MIGRATE (migration-target-stoa-account:string)
        @event
        (let
            (
                (ref-coin:module{stoa-ns.fungible-v1} coin)
                (target-balance:decimal (ref-coin::get-balance migration-target-stoa-account))
                (gap:bool (UR_GAP))
            )
            ;;WORDING FIXED 2026-09-14 (the LOGIC was always right). This read "...is offline" while
            ;;`(enforce gap ...)` requires gap TRUE -- i.e. the pause ONLINE. An operator reading the
            ;;refusal would disarm the pause and retry forever, doing the exact opposite of what the
            ;;guard wants. The behaviour is deliberate: P|TS, behind nearly every Talos client op,
            ;;enforces (not gap), so demanding GAP ON means the chain is frozen for the whole window
            ;;in which the gas station is empty. Only the message was wrong.
            ;;AUTHORISATION FIRST (2026-09-16), and this one is the 2026-09-14 ruling's own
            ;;motivating shape. GAP OFFLINE IS THE NORMAL STATE, so with the admin gate below
            ;;these enforces every caller -- admin or stranger -- was turned away by the
            ;;business rule and GOV|DALOS_ADMIN was never reached. Deleting it would not have
            ;;changed a single refusal, exactly as with GOV|WIPE_ALL-TREASURY-DEBT.
            ;;DALOS|NATIVE-AUTOMATIC is a C1 `true` with no precondition, so it moves safely.
            (compose-capability (GOV|DALOS_ADMIN))
            (compose-capability (DALOS|NATIVE-AUTOMATIC))
            (enforce gap "Migration can only be executed when Global Administrative Pause is online")
            (enforce (= target-balance 0.0) "Migration can only be executed to an empty stoa account")
        )
    )
    ;;{G5}  functions
    (defun GOV|DALOS|SC_STOA-NAME ()                    (create-principal (GOV|DALOS|GUARD)))
    (defun GOV|DALOS|GUARD ()                           (create-capability-guard (DALOS|NATIVE-AUTOMATIC)))
    (defun GOV|MD_DALOS|GUARD:guard ()                  GOV|MD_DALOS)
    (defun GOV|SC_DALOS|GUARD:guard ()                  GOV|SC_DALOS)
    (defun GOV|Demiurgoi ()                             (+ (CT_Namespace) ".dh_master-keyset"))
    (defun GOV|DalosKey ()                              (+ (CT_Namespace) ".dh_sc_dalos-keyset"))
    (defun GOV|AutostakeKey ()                          (+ (CT_Namespace) ".dh_sc_autostake-keyset"))
    (defun GOV|VestingKey ()                            (+ (CT_Namespace) ".dh_sc_vesting-keyset"))
    (defun GOV|LiquidKey ()                             (+ (CT_Namespace) ".dh_sc_stoaliquidstaking-keyset"))
    (defun GOV|OuroborosKey ()                          (+ (CT_Namespace) ".dh_sc_ouroboros-keyset"))
    (defun GOV|SwapKey ()                               (+ (CT_Namespace) ".dh_sc_swapper-keyset"))
    (defun GOV|DHVKey ()                                (+ (CT_Namespace) ".dh_sc_dhvault-keyset"))
    ;;
    ;; [SC-Names]
    (defun GOV|DALOS|SC_NAME ()                         (at 0 ["Σ.W∇ЦwÏξБØnζΦψÕłěîбηжÛśTã∇țâĆã4ЬĚIŽȘØíÕlÛřбΩцμCšιÄиMkλ€УщшàфGřÞыÎäY8È₳BDÏÚmßOozBτòÊŸŹjПкцğ¥щóиś4h4ÑþююqςA9ÆúÛȚβжéÑψéУoЭπÄЩψďşõшżíZtZuψ4ѺËxЖψУÌбЧλüșěđΔjÈt0ΛŽZSÿΞЩŠ"]))
    (defun GOV|ATS|SC_NAME ()                           (at 0 ["Σ.ëŤΦșźUÉM89ŹïuÆÒÕ£żíëцΘЯнŹÿxжöwΨ¥Пууhďíπ₱nιrŹÅöыыidõd7ì₿ипΛДĎĎйĄшΛŁPMȘïõμîμŻIцЖljÃαbäЗŸÖéÂЫèpAДuÿPσ8ÎoŃЮнsŤΞìтČ₿Ñ8üĞÕPșчÌșÄG∇MZĂÒЖь₿ØDCПãńΛЬõŞŤЙšÒŸПĘЛΠws9€ΦуêÈŽŻ"]))
    (defun GOV|VST|SC_NAME ()                           (at 0 ["Σ.şZïζhЛßdяźπПЧDΞZülΦпφßΣитœŸ4ó¥ĘкÌЦ₱₱AÚюłćβρèЬÍŠęgĎwтäъνFf9źdûъtJCλúp₿ÌнË₿₱éåÔŽvCOŠŃpÚKюρЙΣΩìsΞτWpÙŠŹЩпÅθÝØpтŮыØșþшу6GтÃêŮĞбžŠΠŞWĆLτЙđнòZЫÏJÿыжU6ŽкЫVσ€ьqθtÙѺSô€χ"]))
    (defun GOV|LIQUID|SC_NAME ()                        (at 0 ["Σ.śκν9₿ŻşYЙΣJΘÊO9jпF₿wŻ¥уPэõΣÑïoγΠθßÙzěŃ∇éÖиțșφΦτşэßιBιśiĘîéòюÚY$êFЬŤØ$868дyβT0ςъëÁwRγПŠτËMĚRПMaäЗэiЪiςΨoÞDŮěŠβLé4čØHπĂŃŻЫΣÀmăĐЗżłÄăiĞ₿йÎEσțłGΛЖΔŞx¥ÁiÙNğÅÌlγ¢ĎwдŃ"]))
    (defun GOV|OUROBOROS|SC_NAME ()                     (at 0 ["Σ.4M0èÞbøXśαiΠ€NùÇèφqλËãØÓNCнÌπпЬ4γTмыżěуàđЫъмéLUœa₿ĞЬŒѺrËQęíùÅЬ¥τ9£φď6pÙ8ìжôYиșîŻøbğůÞχEшäΞúзêŻöŃЮüŞöućЗßřьяÉżăŹCŸNÅìŸпĐżwüăŞãiÜą1ÃγänğhWg9ĚωG₳R0EùçGΨфχЗLπшhsMτξ"]))
    (defun GOV|SWP|SC_NAME ()                           (at 0 ["Σ.fĘĐżØиmΞüȚÓ0âGœȘйцań₿ѺĐЦãúα0šwř4QąйZЛgãŽ₿ßÇöđ2zFtмÄäþťûκpíČX₳ĂBÞãÅhλÚțqýвáêйâ₳ЫDżfÙŃλыêąйíâβPЫůjыáaπÕpnýOĄåęümÚJηğȘôρ8şnνEβęůйΛÑćλòxЧUdÑĎÈčVΞÌFAx£Ы2τżŻzДŽYуRČñÜ"]))
    (defun GOV|DHV1|SC_NAME ()                          (at 0 ["Ѻ.ъΦĞρλξäFφVПÉЫÍЬÙGěЭыц¥ĄïsKзŤ8£ΞδĚãlÍŃÝþáΩĘΞȘĎĄЛδůÖîĎĄΠДÈrЪqyςkѺδKłĄρțØänÀŚxчtÍςÃΩ₳9ť7ÇяŠΛδÓdťЗΞŻÛπΩ∇цжuлiØłÛáYπOкæáYoùχmŒуŞËЛΞьPĘáÛÝaBÑБžя₳țςhrĚë₱dÑLÞЛεñeîÓУłëΦ"]))
    (defun GOV|DHV2|SC_NAME ()                          (+ "Σ" (drop 1 (GOV|DHV1|SC_NAME))))
    (defun GOV|AQP|SC_NAME ()                           (at 0 ["Σ.ЖřÎzэóΣQз3ÌĄăådìÜλÅË9γğ7χûПæ0₳ПûÖŞrĄθXtFìмkщsGвÅgλąÇπЩAĚЭDíéαэБùđáżñИïПÆΣтцξsηåäялÃБц¢r6ÁíäзуμþĄĐЫîÉAćýìЧыQPнŁзßξĂйjay£üѺçRЫfУQșÏΠÜqîÔĄťß6ЗSρŠeΦñëdmûΦøШâΞýκъиřк"]))
    ;;
    ;; [PBLs]
    (defun GOV|DALOS|PBL ()                             (at 0 ["9G.DwF3imJMCp4ht88DD1vx6pdjEkLM4j7Fvzso8zJF7Ixe1p2oKfGb53a5svtEF0Lz1q4MjvHaMrgqCfjlA1cBj2bzvs86EeLIMg2fmutzwbA5vI4woKoqq0acDHllAonxC4qLBulsLclMGwcw9iGxiw919t4tfD8FpcIc4MJ059ki7giFIAyCghgMwwr199v3qiDfIon426rbz1jMLmCe4jhHwD3sEarwMlmzLJ5li43J70CEDzouh7x8pu4u1GxJHa6Cabrsc147gIlzIdDmCC2j87LFpEdvqLge9o0w4av8mLr0lDAfalpnEabfkl0E6zE9KMG7LH2w7uvBIup3Hxxxu2Giwu29Cqye3fJ5ihcjacop4vtcLsi33ip742uAhGzjHaDLwAh933ntp8tEC1zkt9yi6n89JtsDLk477p80rscbGtsi14nxsMf7y0d7GxzE8FFmljElu5yE3vx25cEvc9574Hw4iIi23FFKfdhGF77LMqaBkDB9hJKmpc1B2rM1a8mfilyvLAdzpj57Ae5FG5vvm1n1nzgau373dBF7CuBAu2zbts09du55"]))
    (defun GOV|ATS|PBL ()                               (at 0 ["9H.9I8veD6Lqmcd5nKlb1vlHkg976FhdtooE3iH73h8i2Gq9tLKdclnpo07sC29i2yvMeuB0ikkKghiIgdAfkfDiM57o2phj2quCD8gutjIgDs6AlecMtw2lG6kMMBxBH4B5d1xqhpzA7AHkgEqF7Hgqwpx6E5aIMAtqxIpMhjyqziDiwLA69dKlhlwpjoze34Bwz6swBjlA880ItKfwxtulKEJG9oI3Gjmwgn6bbAgL7xy4brdbgK5DukMBHc0K1jIs1DjcDzhJz2liKultB67rKaBf3nMHMkbzhwl1hdu2wBCeHMLLphug2kE3tDtpxw6kLcj80qfBxvwmuxbeHjk349Md2B7eB4brt8fldi2CxGltfj41KA7GkgmtMa6szivDl5aCk9ozab9ohrsfBHikGL7GJ5Az4A2a8ufnIAJIz2mAgwGDmsAl7yyavbx12e5KhFFupclbKadmiFx8dvqkqwziu4vtt3AcKDhl96EzhuiKAF49vGoaAMo5vxM4h0t94nscG8IGl33De5MJGCpdf3g23D13eJ9BDi034wECutafzao4zzCe9IyvD3E"]))
    (defun GOV|VST|PBL ()                               (at 0 ["9G.5s5hoiGo96tMqyh3JBklmsvo8Lc3ol9m6zavJcCuqg4mBvkbDfcv5gEorMit8v8Mj9Jc18EI36Gq7cJ1IyA4e4wvl199KuCx3chsDKGDdfsvzk8mo317ulGk00pbxu7MLc2zw7joouaxt3Ax1KnlJz153ko0JtIxz7pqylfis45pDo2vvm1MH2kA2wmE2crxiEo6oEckuGqzz8oEaa9ez8ADLyqnj48lq4jGp4slkKo6a06ElezH619fsihIdmiMdfB036CJAr0rlzA2b5DgvEJcoyIFioru7vynBjLMLv3pvLFnbFeswrlyLjF8ry7kB52cD7bD7xaamCEjgIC2DsKMv5Mrd69BIKn2yKHC86f0hme9zs5dwMekAd6mc4wM4bDAk6Jrsl6s74ykKLF71pk45rIE1xxzFC4EjykBf6G0neBdaExI32HufaE5mEloDtvnC6vJ7HA9akkI3616MnLErA8eMIn7Kr2wI4l9CvGpKcF9HilzJmdqMa4kzJwqzuFc9LhDnrKcu0LvBHqsx2CrCM9EwHqpkkGe7w8eK8x0xK6K8drLaoBKmaB1"]))
    (defun GOV|LIQUID|PBL ()                            (at 0 ["9H.b49lfzLzvC25g87fst6MqCkfbuqq39iGu50gDqi9jBEk6Cn86w54b91zDxeGgLdCxIjJDfyi6gBBwA93lyGLcdfggf0LzwKu405piavx0nEnqpzyHK125h2BhECnobmDBAps61c7mGmw5GrczBjvBMLxHwl2avt5jwhKeGxh7Ibm1ui6wI6lpAKBMay4tvEwHK0EibhbeaA2lLqjIwqMKnldp22txeje3DFLautFC798ExbLxG7q3om8l1f9qpMJkw9f5nmHsHGJcrcIF2mou9lmpr3hbz64La6nF9w26h7osABLMLlK9Glp48yrj4h1MkI7xjftytKDnJFyqvoMFqKvA43cJ81bJCvmn63eJ9jx5n3GxFbc9H4v400iFwtyIilmhKymsa1iCnwL29g21DvkaE6JJyxl5eLCiGH3Ml1nb0jkg16zJbf9cfg41KHA0IGFIvLj9LBhj7okL6wspCEBfkc5Aui6DAM7dvAqH54LApEaAzIgyMloEmqvBgt5wF0lyd05xHxz4Mtb3ItGb5fLpzbMGqGKBffi4dElI7Hbs6Id0hCKGaeIg9JL"]))
    (defun GOV|OUROBOROS|PBL ()                         (at 0 ["9H.28jB2BBny4op601Cfqz9brFJKAEo67jbEDJi91i00pGjcD1Mpn0y0A1CxcAwGgBu35Ix3bG4e4p56Mu6x7Mmd50nKfmpDGtLy1ywyCjoDD5xiHBb0y5dAjB0fuokrqyx3ula9rtxyEHK1A4gkG4g3GEyysMtgF40IBgKjm7t8ffGshICIypFeF3gA5x0MixA0soiCx9tBnMDzI6G5xC8yIJJ3Bt2sCvJHAp7HAEA3rKK6Bgnx8hK94oDbgrpCkxw3zpo7tbeHhcakzbg0ELG3EJvk19hyd9LC73t2gizl0B6puq3Ljji5EDAhzno7K32x8vCagc5D2GLiMfdzEzsj5KEe1c2p7hxj76lMvp40r9F56vzlK8Kb7mrKt90ILEMqCghLrok7D4uH8h28EGqbK75wiyguimc1jDGxthyBJFfApClymKA57ehqbv2Lyv323w44b0kIItu35fjmhe2DCBMwjn67ffDII97b6AdyG010wvAHf55xFt25Mbm2pflsggL4D5jHtokl7qn6g4ltM5ilvHvsxn7jHe23Cfgoxn1JssdFMBpcDvB2xki7"]))
    (defun GOV|SWP|PBL ()                               (at 0 ["9G.4Bl3bJ5o1eIoBkhynF39lFdvkA3E0n8m5fBr9iG4D6Ahj3xfop72b98rr33vFFLjqaiozE1btl7lgzKcjHwjzu5GuFqvMb43v9CHHe8je3buLbHMkcAyKdEMD85yIHsb9ty58Kzyado3ho1n1mf9GzpeegMrpK9wDFteeKexdL7HHq8GF7ptD2w45IkMf2A8j4pm7E6vJ1ytCckhclD9nd3JzL2j5cyLxawnE76leKmEmFaxqnF76yyJe5Mu6yLkg2yonJa6vx6jd1kr0hdEf81o42Asr8EcCDeeqD4nAehC3w3pFDMwbln4Mbl6t55GHGephx99LJKH1ojhlMlnyC4bbJFAiyD1h6vs0o7mKAaazFG9y0vfbvM9imcs1vCMmpk2cGDAAAqH6iJe32ugHA3AECEgCvxCskw4Mfx6Cc4rx2BkmKMlxeHqyDceI6wa2qjzuyI80vKg6H6tMwEg48H0ywIMDyxteDfHav08eEJE2lljEIAc1jxLlLcosbiknAyxJvu8g7kA4oAlcio2jI8lMxp76vosd5FxpatowuFktILfyCFyHvKfcozy"]))
    (defun GOV|DHV|PBL ()                               (at 0 ["9G.7G3mkhkk34Bg37uslsu3M7psBc40xsKFibE9DL0jb43JcJ7fzDh9cz3Edn8uvlkh0bCeFafFntCKt0HvJsmczx3Lek9d3mqr38BbIwmBrDkd8sordjr4L7tJ5Fnqj39F6s55hD3rEFvMGors4sws3lDcKiEHkMEE7kHuuB31gGe3F5HsI0yHbwsm2IcspsB1ICiD1g73vup127pjLauIc6gxl3sJy0lAml1uA9g18Btcl6prinGmo3uFomeoyvx9oLGlf6ctFsfavKa5vFrvaw2FB1KsAiejqqjaeMu1I1cEey3m55allFm5pg9LaFK307qnmjxfmqv38vvr2wBerI4BnvFKLgpB7e7pCCmarDJq1l6nHEIv6wl3d96iwAqEHxKEwpH7ljzqnsnBpcEFlpKu6xjc5o78DiwzrltiDxa5c9ug7wML3MGqDEH9tzIj2IreF5yEnw4M15yy38z7gqKbd7l3Fb3qc7kvrgHKG8cpq9M54kg6v5a1k7Laqea07ynccK6r2bjwl7L8IkE7EsAep77M1kb4455klFFH2qx2uEuGBlfsu1rztiMa"]))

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
    ;;{P5}  functions
    (defun P|Info ()                                    (at 0 ["InterModulePolicies"]))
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
        (with-capability (GOV|DALOS_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DALOS_ADMIN)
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
        (with-capability (GOV|DALOS_ADMIN)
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
        (with-capability (GOV|DALOS_ADMIN)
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
        true
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;
    (defconst DALOS|SC_KEY                              (GOV|DalosKey))
    (defconst DALOS|SC_NAME                             (GOV|DALOS|SC_NAME))
    (defconst DALOS|SC_STOA-NAME                        (GOV|DALOS|SC_STOA-NAME))
    (defconst BAR                                       (CT_Bar))
    (defconst DALOS|INFO                                (CT_Info))
    (defconst DALOS|VGD                                 (CT_VirtualGasData))
    (defconst DALOS|PLEB
        {"class"    : "NOVICE"
        ,"name"     : "Infidel"
        ,"tier"     : "0.0"
        ,"deb"      : 1.0 }
    )
    (defconst DALOS|VOID
        {"class"    : "VOID"
        ,"name"     : "Undead"
        ,"tier"     : "0.0"
        ,"deb"      : 0.0 }
    )
    ;;{3.2}  schemas
    ;;
    (defschema DALOS|StoaSchema
        dalos:[string]
    )
    (defschema DALOS|PropertiesSchema
        global-administrative-pause:bool    ;;Stores the GAP Boolean
        demiurgoi:[string]                  ;;Stores Demiurgoi DALOS Accounts
        unity-id:string                     ;;Unity
        gas-source-id:string                ;;OUROBOROS
        gas-source-id-price:decimal         ;;OUROBOROS Price
        gas-id:string                       ;;IGNIS
        ats-gas-source-id:string            ;;AURYN
        elite-ats-gas-source-id:string      ;;ELITE-AURYN
        wrapped-stoa-id:string              ;;OWS - Ouronet Wrapped Stoa
        silver-stoa-id:string               ;;OSS - Ouronet Silver (Liquid) Stoa
        golden-stoa-id:string               ;;OGS - Ouronet Golden (Pension) Stoa
        ur-stoa-id:string                   ;;OUS - Ouronet UrStoa
        ;;
        treasury-dispo-type:integer
        treasury-dynamic-promille:decimal
        treasury-static-tds:decimal
        ;;
        ouro-auto-price-via-swaps:bool      ;;Determines if Ouro Price Auto Update Via Swaps is on
        ;;THE ELITE-AURYN CLASS CACHE -- the native id plus whichever of its six counterparts
        ;;exist, BAR filtered out. Derived by `DPTF::URC_RecomputeEliteIdSet` from the counterpart
        ;;registry DPTF owns, and written here by `XE_SetEliteIdSet` from all six link writers,
        ;;which is the COMPLETE set of paths that can change the class: links are create-only and
        ;;creation is admin-gated.
        ;;
        ;;CACHED BECAUSE THE QUESTION IS ASKED FROM THE HOTTEST PATH. "Is this id Elite-class" is
        ;;evaluated on every per-account balance write of every token in the system. Computed from
        ;;the registry it is SEVEN table reads; read from here it is part of a row this module
        ;;already holds. Seven reads there would be a chain-wide tax levied to protect one token.
        ;;
        ;;IT LIVES IN DALOS, NOT IN DPTF WHICH OWNS THE REGISTRY, because DPTF, DPOF, ELITE, TFT
        ;;and every Talos guard all ask it and DALOS is the only module all of them sit above.
        ;;Writes go as deep as the data; reads go as low as the readers.
        elite-id-set:[string]
        ;;THE CHOKE-POINT KILL SWITCH. Defaults TRUE -- the opposite polarity to
        ;;`ELITE::UR_OrchestrationLive`, deliberately. That one is a DEPLOY-ORDER switch whose
        ;;guard names a Stage-2 module that must already exist, so it must start closed. This is a
        ;;brake on the hottest path in the system, and a brake that defaults off is one nobody
        ;;remembers to release. See `UR_EliteChokePointLive`.
        elite-choke-point:bool
    )
    (defschema DALOS|GasManagementSchema
        virtual-gas-tank:string             ;;IGNIS|SC_NAME = "GasTanker"
        virtual-gas-toggle:bool             ;;IGNIS collection toggle
        virtual-gas-spent:decimal           ;;IGNIS spent
        native-gas-toggle:bool              ;;STOA collection toggle
        native-gas-spent:decimal            ;;STOA spent
        native-gas-pump:bool                ;;controls automatic LiquidStaking fueling
        account-creation-stoa:bool          ;;STOA collection on Ouronet ACCOUNT CREATION only.
                                            ;;Deliberately INDEPENDENT of native-gas-toggle so the
                                            ;;global STOA collection can be ON while onboarding
                                            ;;stays free. Default FALSE (onboarding is free).
    )
    (defschema DALOS|PricesSchema
        price:decimal                       ;;Stores price for action
    )
    (defschema DALOS|AccountSchemaV2
        @doc "Schema that stores Ouronet (DALOS) Account Information"
        public:string
        guard:guard
        ;;STORED COLUMN NAME -- DO NOT RENAME. Reverted 2026-09-24 after an outage.
        ;;
        ;;The 2026-08-31 KDA->STOA sweep (0b0ad318) renamed this field `kadena-konto` ->
        ;;`stoa-konto` along with the function that reads it. Renaming the FUNCTION was correct.
        ;;Renaming the COLUMN was not: a Pact module upgrade REWRITES CODE AND LEAVES ROWS
        ;;UNTOUCHED, so every account already on chain kept a `kadena-konto` field while the new
        ;;code asked for `stoa-konto`. UR_AccountStoa then threw "Key stoa-konto not found in
        ;;object" for EVERY account -- verified live on the owner's account, the Stage Two
        ;;bucket, and DALOS's own smart account -- taking out 33 call sites across 9 modules and
        ;;blanking the dashboard.
        ;;
        ;;A COLUMN NAME IS A WIRE FORMAT. It is the one identifier in a module that is shared
        ;;with data that outlives the code. Rename freely above this line; never here.
        ;;
        ;;The other fields that sweep renamed -- ClientStoaCosts' stoa-discount/full/need/split/
        ;;targets/text -- were safe precisely because that schema backs no table: it is built,
        ;;returned and discarded. That is the distinction, and it is worth checking before the
        ;;next sweep rather than after.
        kadena-konto:string
        sovereign:string
        governor:guard
        ;;
        smart-contract:bool
        payable-as-smart-contract:bool
        payable-by-smart-contract:bool
        payable-by-method:bool
        ;;
        nonce:integer
        elite:object{DALOS|EliteSchema}
        ;;THE ACCOUNT'S TOTAL ELITE-AURYN, across all seven buckets -- native, frozen,
        ;;reservation, vesting, sleeping, hibernation and blessed.
        ;;
        ;;OWNER, 2026-12-25: *"store at the ouronet account level, in a similar manner that we
        ;;store Ouroboros and Ignis, the Total Elite-Auryn amount as well? we'd poll it before,
        ;;and after, and if it changes, boom, we trigger the update elite amount."* It sits here,
        ;;beside `ouroboros` and `ignis`, for exactly that reason.
        ;;
        ;;THIS IS WHAT MAKES A SINGLE CHOKE POINT POSSIBLE. The tier is a step function of this
        ;;number, and `DPTF::XI_UpdateBalance` / `DPOF::XI_UpdateAccountSupply` are provably the
        ;;only per-account balance writers in the system. But neither can COMPUTE the total --
        ;;DPTF cannot read DPOF's buckets and nothing below them can read either -- so a computing
        ;;hook is architecturally impossible. An ADJUSTING hook needs only the delta. Storing the
        ;;running total turns an impossible read into a possible write.
        ;;
        ;;A FIELD AND NOT A NEW TABLE, and the reason is a deploy window rather than tidiness.
        ;;`with-default-read` defaults an absent ROW; on an absent TABLE it ABORTS. The hook reads
        ;;this on every Elite balance write, so a new table would mean that between DALOS's
        ;;upgrade and its `create-table` transaction EVERY such write fails -- a chain-wide outage
        ;;whose length is however long the gap is. A field on a live table has no such window: an
        ;;absent field reads as `{}` and `UR_EliteTotal` defaults it. Verified in a REPL before it
        ;;was written this way -- `(read T k ["f"])` on a pre-existing row returns `{}`, an
        ;;`update` creates the column, and the read-back is correct.
        ;;
        ;;IT STILL NEEDS A BACKFILL, because 0.0 is right for an account that never held
        ;;Elite-Auryn and WRONG for one that does. V81 carries it as a top-level fixup block.
        elite-total:decimal
        ouroboros:object{OuronetDalosV5.DPTF|BalanceSchema}
        ignis:object{OuronetDalosV5.DPTF|BalanceSchema}
    )
    (defschema DALOS|EliteSchema
        class:string
        name:string
        tier:string
        deb:decimal
    )
    ;;ELITE-AURYN, TWO ROWS' WORTH OF STATE AND BOTH OF THEM LIVE HERE FOR THE SAME REASON.
    ;;
    ;;THE RULE THEY SERVE (owner, 2026-12-25): *"If an operation modifies the amount of total
    ;;elite auryn on an account or on multiple accounts, it must trigger elite account update and
    ;;with it the update of scores."*
    ;;
    ;;WHY DALOS. Both are read from DPTF, DPOF, ELITE, TFT and every Talos guard, and DALOS is the
    ;;only module all of them sit above. The alternative -- putting them in DPTF, which OWNS the
    ;;counterpart registry -- was built first and failed on deploy order: ELITE would have had to
    ;;move below DPTF, which costs `XE_UpdateEliteSingle` its `id` parameter and rewrites ~76 call
    ;;sites. Writes go as deep as the data; reads go as low as the readers. And `elite` is already
    ;;an account column here, beside `ouroboros` and `ignis`, which is where account state lives.
    ;;{3.3}  tables
    ;;THE SAME MISTAKE AS `kadena-konto`, AND FROM THE SAME COMMIT. 0b0ad318 renamed the column
    ;;AND this table -- KadenaLedger -> StoaLedger. The column was reverted on 2026-09-24 when the
    ;;dashboard went down; the TABLE was missed, because a renamed table does not throw the way a
    ;;renamed column does. It just is not there, and Pact reports it as though it were merely
    ;;uncreated: "Table access failed because table ... was not found".
    ;;
    ;;That reading is what nearly cost the data. The repair looked like a missing `create-table`,
    ;;and creating it would have made an EMPTY DALOS|StoaLedger beside a populated
    ;;DALOS|KadenaLedger that nothing could reach any more -- every account's Stoa-key ledger
    ;;orphaned, silently, with the page looking fixed.
    ;;
    ;;A TABLE NAME IS A WIRE FORMAT, exactly as a column name is. The FUNCTIONS stay renamed --
    ;;UR_StoaLedger, XI_UpdateStoaLedger -- because a function name is not shared with anything
    ;;that outlives the code. Only the two identifiers the database holds are pinned:
    ;;
    ;;    the table  DALOS|KadenaLedger      (here)
    ;;    the column kadena-konto            (in DALOS|AccountSchemaV2, ~line 825)
    ;;
    ;;Rename freely around them; never these.
    (deftable DALOS|KadenaLedger:{DALOS|StoaSchema})            ;;Key = <k:account>
    (deftable DALOS|PropertiesTable:{DALOS|PropertiesSchema})       ;;Key = DALOS|INFO
    (deftable DALOS|GasManagementTable:{DALOS|GasManagementSchema}) ;;Key = DALOS|VGD
    (deftable DALOS|PricesTable:{DALOS|PricesSchema})               ;;Key = <action>
    (deftable DALOS|AccountTable:{DALOS|AccountSchemaV2})           ;;Key = <account>

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    (defcap DALOS|NATIVE-AUTOMATIC  ()
        @doc "Autonomic management of <kadena-konto> of the DALOS Smart Ouronet Account"
        true
    )
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    (defcap DALOS|S>SET-OURO-PRICE (price:decimal)
        @event
        (let
            (
                (dalos-guard:guard (UR_AccountGuard DALOS|SC_NAME))
                (dalos-sov-guard:guard (UR_AccountGuard (UR_AccountSovereign DALOS|SC_NAME)))
                (dalos-gov-guard:guard (UR_AccountGovernor DALOS|SC_NAME))
            )
            (enforce-one
                "Permission not granted to Update OURO Price !"
                [
                    (enforce-guard dalos-guard)
                    (enforce-guard dalos-sov-guard)
                    (enforce-guard dalos-gov-guard)
                    (enforce-guard GOV|MD_DALOS)
                    (enforce-guard GOV|SC_DALOS)
                ]
            )
        )
    )
    (defcap DALOS|S>ROTATE-OA-SOVEREIGN (account:string new-sovereign:string)
        @event
        (CAP_EnforceAccountOwnership account)
        (UEV_EnforceAccountType account true)
        (UEV_EnforceAccountType new-sovereign false)
        (UEV_SenderWithReceiver (UR_AccountSovereign account) new-sovereign)
    )
    ;;{C3}  Composed
    ;;
    ;;
    (defcap AHU ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ah:string "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
            )
            (ref-DALOS::CAP_EnforceAccountOwnership ah)
            (compose-capability (SECURE))
        )
    )
    (defcap SECURE-ADMIN ()
        (compose-capability (SECURE))
        (compose-capability (GOV|DALOS_ADMIN))
    )
    (defcap DALOS|C>TOGGLE-GAS-COLLECTION (native:bool toggle:bool)
        (compose-capability (GOV|DALOS_ADMIN))
        (if native
            (UEV_StoaCollectionState (not toggle))
            (UEV_IgnisCollectionState (not toggle))
        )
    )
    (defcap DALOS|C>TOGGLE-ACCOUNT-CREATION-STOA (toggle:bool)
        @doc "Admin gate for the account-creation STOA switch. Deliberately does NOT reuse \
            \ DALOS|C>TOGGLE-GAS-COLLECTION: that one validates the GLOBAL STOA state, which \
            \ would couple this switch to the very flag it must stay independent of. Guards \
            \ only against a redundant flip of its own field."
        (compose-capability (GOV|DALOS_ADMIN))
        (enforce (!= toggle (UR_AccountCreationStoa))
            "Account-creation STOA collection is already in that state")
    )
    (defcap DALOS|C>CONTROL-SMART-OURONET-ACCOUNT (account:string pasc:bool pbsc:bool pbm:bool)
        @event
        (compose-capability (DALOS|F>GOV account))
        (enforce (= (or (or pasc pbsc) pbm) true) "At least one Smart DALOS Account parameter must be true")
    )
    (defcap DALOS|C>DEPLOY-STANDARD-OURONET-ACCOUNT (account:string guard:guard stoa:string)
        @event
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
                (first:string (take 1 account))
                (ouroboros:string "Ѻ")
            )
            (ref-U|G::UEV_Any
                [
                    guard
                    (create-capability-guard (GOV))
                ]
            )
            (enforce (= first ouroboros) (format "Account {} doesn|t have the corrrect Format for a Standard DALOS Account" [account]))
            (UEV_Glyph account)
            (UEV_EnforceGuardProtocol guard true)
            (compose-capability (SECURE))
        )
    )
    (defcap DALOS|C>DEPLOY-SMART-OURONET-ACCOUNT (account:string guard:guard stoa:string sovereign:string)
        @event
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
                (first:string (take 1 account))
                (sigma:string "Σ")
            )
            (ref-U|G::UEV_Any
                [
                    guard
                    (create-capability-guard (GOV))
                ]
            )
            (enforce (= first sigma) (format "Account {} doesn|t have the corrrect Format for a Smart DALOS Account" [account]))
            (UEV_Glyph account)
            (UEV_EnforceAccountType sovereign false)
            (UEV_EnforceGuardProtocol guard true)
            (compose-capability (SECURE))
        )
    )
    ;;#26M fix: dedicated client cap for the admin (fee-free) deploy path, composing the shared
    ;;validation above rather than duplicating it - keeps A_DeploySmartAccount's own admin gate
    ;;(GOV|DALOS_ADMIN) distinct from C_DeploySmartAccount's, while both funnel into the same
    ;;single definition of the account-format/guard validation.
    (defcap DALOS|A>DEPLOY-SMART-OURONET-ACCOUNT (account:string guard:guard stoa:string sovereign:string)
        @event
        (compose-capability (GOV|DALOS_ADMIN))
        (compose-capability (DALOS|C>DEPLOY-SMART-OURONET-ACCOUNT account guard stoa sovereign))
    )
    (defcap DALOS|C>ROTATE-OA_GOVERNOR (account:string governor:guard)
        @event
        (UEV_EnforceGuardProtocol governor false)
        (compose-capability (DALOS|F>GOV account))
    )
    (defcap DALOS|C>ROTATE-OA-GUARD (account:string new-guard:guard safe:bool)
        @event
        (UEV_EnforceGuardProtocol new-guard true)
        (if safe
            (enforce-guard new-guard)
            true
        )
        (compose-capability (SECURE))
        (compose-capability (DALOS|F>OWNER account))
    )
    (defcap DALOS|C>ROTATE-OA-STOA (account:string)
        @event
        (compose-capability (SECURE))
        (compose-capability (DALOS|F>OWNER account))
    )
    ;;{C4}  Ownership [gold]
    (defcap DALOS|F>OWNER (account:string)
        (CAP_EnforceAccountOwnership account)
    )
    (defcap DALOS|F>GOV (account:string)
        (CAP_EnforceAccountOwnership account)
        (UEV_EnforceAccountType account true)
    )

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
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_Info ()                                   (at 0 ["DalosInformation"]))
    ;;
    (defun UDC_TrueFungibleAccount:object{OuronetDalosV5.DPTF|BalanceSchema}
        (a:decimal b:bool c:bool d:bool e:bool f:bool g:string h:string)
        {"balance"              : a
        ,"frozen"               : b
        ,"role-burn"            : c
        ,"role-mint"            : d
        ,"role-fee-exemption"   : e
        ,"role-transfer"        : f
        ,"id"                   : g
        ,"account"              : h}
    )
    (defun UDC_BlankTrueFungible:object{OuronetDalosV5.DPTF|BalanceSchema} (account:string)
        (UDC_TrueFungibleAccount 0.0 false false false false false BAR account)
    )
    ;;{5.2}  Compute [UC]
    (defun UC_GuardProtocol:string (g:guard)
        @doc "Principal protocol prefix for a guard (k:/w:/r:/u:/c:/m:/p:)."
        (typeof-principal (create-principal g))
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    (defun URH_AccountCounter ()
        (format "Ouronet has {} real Accounts!"
            [(length (keys DALOS|AccountTable))]
        )
    )
    (defun URH_AccountCount:integer ()
        @doc "Row count. A FULL KEY SCAN, hence `URH_`. It exists so a reader in ANOTHER \
            \ module does not reach into this table directly: `(length (keys DALOS|AccountTable))` \
            \ written from outside is a cross-module TABLE touch, and NO interface can \
            \ declare a table, so `::` cannot express it at all -- the AppReads dashboard \
            \ counters were doing exactly that. `URH_AccountCounter` already scans this table \
            \ but returns a FORMATTED STRING (\"Ouronet has N real Accounts!\"), which a caller \
            \ needing the number cannot use. Counts every Ouronet account that exists."
        (length (keys DALOS|AccountTable)))
    (defun URH_AccountKeys:[string] ()
        @doc "Every account key. A FULL KEY SCAN, hence `URH_`. Companion to \
            \ URH_AccountCount for the caller that needs the LIST rather than its length: \
            \ `03_O-UI-THREE.pact` filters these by account type. It exists for the same \
            \ reason -- no interface can declare a table, so `(keys DALOS|AccountTable)` \
            \ written from another module can never be expressed with `::`."
        (keys DALOS|AccountTable))
    ;;[0]   DALOS|KadenaLedger:{DALOS|StoaSchema}
    (defun UR_StoaLedger:[string] (stoa:string)
        (with-default-read DALOS|KadenaLedger stoa
            { "dalos"    : [BAR] }
            { "dalos"    := d }
            d
        )
    )
    ;;[1]   DALOS|PropertiesTable:{DALOS|PropertiesSchema}
    (defun UR_GAP:bool ()
        (at "global-administrative-pause" (read DALOS|PropertiesTable DALOS|INFO ["global-administrative-pause"]))
    )
    (defun UR_DemiurgoiID:[string] ()
        (at "demiurgoi" (read DALOS|PropertiesTable DALOS|INFO ["demiurgoi"]))
    )
    (defun UR_UnityID:string ()
        (at "unity-id" (read DALOS|PropertiesTable DALOS|INFO ["unity-id"]))
    )
    (defun UR_OuroborosID:string ()
        (at "gas-source-id" (read DALOS|PropertiesTable DALOS|INFO ["gas-source-id"]))
    )
    (defun UR_OuroborosPrice:decimal ()
        (at "gas-source-id-price" (read DALOS|PropertiesTable DALOS|INFO ["gas-source-id-price"]))
    )
    (defun UR_IgnisID:string ()
        (with-default-read DALOS|PropertiesTable DALOS|INFO
            { "gas-id" :  BAR }
            { "gas-id" := gas-id}
            gas-id
        )
    )
    (defun UR_AurynID:string ()
        (at "ats-gas-source-id" (read DALOS|PropertiesTable DALOS|INFO ["ats-gas-source-id"]))
    )
    (defun UR_EliteAurynID:string ()
        (at "elite-ats-gas-source-id" (read DALOS|PropertiesTable DALOS|INFO ["elite-ats-gas-source-id"]))
    )
    (defun UR_WrappedStoaID:string ()
        (at "wrapped-stoa-id" (read DALOS|PropertiesTable DALOS|INFO ["wrapped-stoa-id"]))
    )
    (defun UR_SilverStoaID:string ()
        (at "silver-stoa-id" (read DALOS|PropertiesTable DALOS|INFO ["silver-stoa-id"]))
    )
    (defun UR_CanonicalStoaIds:object{OuronetDalosV5.CanonicalStoaIds} ()
        @doc "#65fL Phase 8b: OURO/WSTOA/SSTOA together in ONE read, for a caller that \
            \ needs all 3 identities to check against a single <id> (e.g. \
            \ SWPI::URC_WorthWSTOA's 3-way WSTOA/SSTOA/OURO shortcut dispatch) — replaces \
            \ 3 independent single-field reads of the same row with 1 multi-field \
            \ read of it."
        (read DALOS|PropertiesTable DALOS|INFO ["gas-source-id" "wrapped-stoa-id" "silver-stoa-id"])
    )
    (defun UR_GoldenStoaID:string ()
        (at "golden-stoa-id" (read DALOS|PropertiesTable DALOS|INFO ["golden-stoa-id"]))
    )
    (defun UR_UrStoaID:string ()
        (at "ur-stoa-id" (read DALOS|PropertiesTable DALOS|INFO ["ur-stoa-id"]))
    )
    (defun UR_DispoType:integer ()
        (at "treasury-dispo-type" (read DALOS|PropertiesTable DALOS|INFO ["treasury-dispo-type"]))
    )
    (defun UR_DispoTDP:decimal ()
        (at "treasury-dynamic-promille" (read DALOS|PropertiesTable DALOS|INFO ["treasury-dynamic-promille"]))
    )
    (defun UR_DispoTDS:decimal ()
        (at "treasury-static-tds" (read DALOS|PropertiesTable DALOS|INFO ["treasury-static-tds"]))
    )
    (defun UR_OuroAutoPriceUpdate:bool ()
        (at "ouro-auto-price-via-swaps" (read DALOS|PropertiesTable DALOS|INFO ["ouro-auto-price-via-swaps"]))
    )
    ;;[2]   DALOS|GasManagementTable:{DALOS|GasManagementSchema}
    (defun UR_Tanker:string ()
        (at "virtual-gas-tank" (read DALOS|GasManagementTable DALOS|VGD ["virtual-gas-tank"]))
    )
    (defun UR_VirtualToggle:bool ()
        (with-default-read DALOS|GasManagementTable DALOS|VGD
            {"virtual-gas-toggle" : false}
            {"virtual-gas-toggle" := tg}
            tg
        )
    )
    (defun UR_VirtualSpent:decimal ()
        (at "virtual-gas-spent" (read DALOS|GasManagementTable DALOS|VGD ["virtual-gas-spent"]))
    )
    (defun UR_NativeToggle:bool ()
        (with-default-read DALOS|GasManagementTable DALOS|VGD
            {"native-gas-toggle" : false}
            {"native-gas-toggle" := tg}
            tg
        )
    )
    (defun UR_AccountCreationStoa:bool ()
        @doc "Is STOA collected on Ouronet account creation? Independent of the global STOA \
            \ toggle (UR_NativeToggle) so onboarding can stay free while global STOA is ON. \
            \ Defaults FALSE when the FIELD is absent from an existing row. \
            \ \
            \ CORRECTED 2026-10-15. This used `with-default-read` and claimed it `Defaults \
            \ FALSE for rows written before this flag existed`. It does not. That default \
            \ applies only when the ROW IS MISSING; when the row exists but lacks the field, \
            \ the binding form throws `Key account-creation-stoa not found in object`. \
            \ DALOS|VGD is written at genesis and this flag was added later, so EVERY call \
            \ threw -- verified on mainnet against an arbitrary account, which failed \
            \ identically. That broke INFO_DALOS|DeployStandardAccount (the activate-account \
            \ cost preview never resolved) and would have broken the exec path too the moment \
            \ native STOA collection was switched on, since TS01-C1 reads the same price \
            \ behind (not URC_IsNativeGasZero). \
            \ \
            \ It was also UNFIXABLE BY TRANSACTION: the only writer of the field is \
            \ XI_ToggleAccountCreationStoa, whose defcap enforces against this very read, so \
            \ the toggle that would populate the row could not itself run. \
            \ \
            \ CORRECTED AGAIN 2026-11-06, because the 2026-10-15 fix GUARDED THE WRONG STEP \
            \ and the function stayed dead on mainnet for three weeks. `contains` protects the \
            \ `at`; the failure is in the BINDING, which Pact type-checks before the body runs. \
            \ A row lacking a declared field does not satisfy `object{DALOS|GasManagementSchema}`, \
            \ so the let threw `Runtime typecheck failure, argument is object, but expected type \
            \ object{...}` and the guard below was never reached. On chain the message prints \
            \ WITHOUT the schema names -- `The argument is object but the expected type is \
            \ object` -- which is why it read as nonsense rather than as a schema mismatch. \
            \ \
            \ MEASURED, not reasoned: the row is only constructible by upgrading a module over \
            \ its own table, which a REPL can do. All four candidate forms, against a row \
            \ written before the field existed: typed binding -> typecheck failure; PROJECTED \
            \ read (`read T k [\"f\"]`) -> `Key not found in object: {}`; `with-default-read` \
            \ -> `Key not found in object` (its default covers an absent ROW, never an absent \
            \ FIELD -- the doc above said so and the projection was tried anyway); UNTYPED \
            \ binding -> `false`. So the annotation is dropped, and only the annotation. \
            \ \
            \ WHY NOT A BACKFILL INSTEAD: the deadlock above is real and was re-verified -- \
            \ `DALOS|C>TOGGLE-ACCOUNT-CREATION-STOA` composes GOV|DALOS_ADMIN and then enforces \
            \ `(!= toggle (UR_AccountCreationStoa))`, so the only public path to the writer runs \
            \ through the broken read. Fixing the read is what UNBLOCKS the toggle; a migration \
            \ would have had to come first and could not."
        (let
            (
                ;;UNTYPED, DELIBERATELY. See the @doc: annotating this binding is the defect.
                (row (read DALOS|GasManagementTable DALOS|VGD))
            )
            (if (contains "account-creation-stoa" row)
                (at "account-creation-stoa" row)
                false
            )
        )
    )
    (defun UR_NativeSpent:decimal ()
        (at "native-gas-spent" (read DALOS|GasManagementTable DALOS|VGD ["native-gas-spent"]))
    )
    (defun UR_AutoFuel:bool ()
        (at "native-gas-pump" (read DALOS|GasManagementTable DALOS|VGD ["native-gas-pump"]))
    )
    ;;[3]   DALOS|PricesTable:{DALOS|PricesSchema}
    (defun UR_UsagePrice:decimal (action:string)
        (at "price" (read DALOS|PricesTable action ["price"]))
    )
    ;;[4]   DALOS|AccountTable:{DALOS|AccountSchemaV2}
    (defun UR_AccountPublicKey:string (account:string)
        (at "public" (read DALOS|AccountTable account ["public"]))
    )
    (defun UR_AccountGuard:guard (account:string)
        (at "guard" (read DALOS|AccountTable account ["guard"]))
    )
    (defun UR_AccountStoa:string (account:string)
        (at "kadena-konto" (read DALOS|AccountTable account ["kadena-konto"]))
    )
    (defun UR_AccountSovereign:string (account:string)
        (at "sovereign" (read DALOS|AccountTable account ["sovereign"]))
    )
    (defun UR_AccountGovernor:guard (account:string)
        (at "governor" (read DALOS|AccountTable account ["governor"]))
    )
    (defun UR_AccountProperties:[bool] (account:string)
        (with-default-read DALOS|AccountTable account
            { "smart-contract" : false, "payable-as-smart-contract" : false, "payable-by-smart-contract" : false, "payable-by-method" : false}
            { "smart-contract" := sc, "payable-as-smart-contract" := pasc, "payable-by-smart-contract" := pbsc, "payable-by-method" := pbm }
            [sc pasc pbsc pbm]
        )
    )
    (defun UR_AccountType:bool (account:string)
        (at 0 (UR_AccountProperties account))
    )
    (defun UR_AccountPayableAs:bool (account:string)
        (at 1 (UR_AccountProperties account))
    )
    (defun UR_AccountPayableBy:bool (account:string)
        (at 2 (UR_AccountProperties account))
    )
    (defun UR_AccountPayableByMethod:bool (account:string)
        (at 3 (UR_AccountProperties account))
    )
    (defun UR_AccountNonce:integer (account:string)
        @doc "Patron transaction counter on DALOS|AccountTable (incremented by IGNIS XE_CollectIgnis when virtual gas is charged)."
        (with-default-read DALOS|AccountTable account
            { "nonce" : 0 }
            { "nonce" := n }
            n
        )
    )
    (defun UR_Elite (account:string)
        (with-default-read DALOS|AccountTable account
            { "elite" : DALOS|PLEB }
            { "elite" := e}
            e
        )
    )
    ;;[4.1] ELITE Info
    (defun UR_Elite-Class (account:string)
        (at "class" (UR_Elite account))
    )
    (defun UR_Elite-Name (account:string)
        (at "name" (UR_Elite account))
    )
    (defun UR_Elite-Tier (account:string)
        (at "tier" (UR_Elite account))
    )
    (defun UR_Elite-Tier-Major:integer (account:string)
        (str-to-int (take 1 (UR_Elite-Tier account)))
    )
    (defun UR_Elite-Tier-Minor:integer (account:string)
        (str-to-int (take -1 (UR_Elite-Tier account)))
    )
    (defun UR_Elite-DEB (account:string)
        (at "deb" (UR_Elite account))
    )
    (defun UR_EliteIdSet:[string] ()
        @doc "The cached Elite-Auryn-class id set. See `DALOS|EliteIdSetSchema`. \
            \ \
            \ `with-default-read` AND NOT `read`, and this is the deploy-window property the whole \
            \ round depends on: the row does not exist until `DPTF::A_RefreshEliteIdSet` is first \
            \ called, and an absent row must answer EMPTY rather than abort -- otherwise every \
            \ balance write in the system dies on a missing row the moment this ships. \
            \ \
            \ THE COROLLARY IS THE DANGEROUS HALF, and it is why the create and the seed must be \
            \ ONE TRANSACTION: an empty set does not DEGRADE, it LIES. `[]` is indistinguishable \
            \ from \"no token is Elite-class\", so every guard and the choke point itself wave \
            \ every Elite movement through, silently. Same shape as `FVT|T|ScoreEntities` in V76."
        ;;THE EMPTY-OBJECT DEFAULT, NOT `with-default-read`, and the difference is the whole
        ;;reason this is a field rather than a table. `with-default-read` defaults an absent ROW;
        ;;`DALOS|INFO` has existed since genesis, so the row is never absent -- what is absent is
        ;;the COLUMN, on a schema that was already deployed. Pact answers `{}` for a field a row
        ;;does not carry, and that is the only signal there is. Precedent in this tree:
        ;;`DPTF::UR_Blessing` and `UR_Hibernation`, for exactly this reason.
        (let
            (
                (temp (read DALOS|PropertiesTable DALOS|INFO ["elite-id-set"]))
            )
            (if (= temp {}) [] (at "elite-id-set" temp))
        )
    )
    (defun URC_IzEliteAurynClass:bool (id:string)
        @doc "Is <id> an Elite-Auryn CLASS token -- the native id or any of its frozen, \
            \ reservation, vesting, sleeping, hibernation or BLESSED counterparts? \
            \ \
            \ THE SINGLE COPY. This predicate existed FOUR times on 2026-12-25 -- \
            \ `ELITE::URC_IzIdEA`, `TFT::URC_AreTrueFungiblesEliteAurynz`, and a fifth-of-seven \
            \ version in archived DPMF -- each with its own hand-written counterpart list. TWO OF \
            \ THEM OMITTED BLESSING, so blessing 100 of 1000 read as a total of 900 and the DEB \
            \ FELL WITH IT: a WRONG deb, on a permissionless op, with nothing having left the \
            \ account. Three copies of one list IS the defect; a missing entry is the symptom. \
            \ \
            \ BAR IS EXCLUDED, and that is a fix rather than a formality: the counterpart readers \
            \ answer BAR when no counterpart of that kind is configured -- the live state for four \
            \ of the six -- so a raw `contains` answers TRUE for every \"this slot is unset\" \
            \ sentinel in the system. `URC_RecomputeEliteIdSet` filters BAR out of the cache, so \
            \ this is belt-and-braces against a hand-written row."
        (and (!= id BAR) (contains id (UR_EliteIdSet)))
    )
    (defun UR_EliteTotal:decimal (account:string)
        @doc "The account's stored TOTAL Elite-Auryn across all seven buckets. See \
            \ `DALOS|EliteTotalSchema`. Zero for an unbackfilled row, which is correct for every \
            \ account that has never held any -- and WRONG for one that has, which is why the \
            \ backfill ships in the same transaction as the table."
        (let
            (
                (temp (read DALOS|AccountTable account ["elite-total"]))
            )
            (if (= temp {}) 0.0 (at "elite-total" temp))
        )
    )
    (defun UR_EliteChokePointLive:bool ()
        @doc "Is the Elite-total choke point armed? \
            \ \
            \ DEFAULTS **TRUE**, which is the opposite polarity to `ELITE::UR_OrchestrationLive` \
            \ and deliberately so. That one is a DEPLOY-ORDER switch -- its guard points callers \
            \ at a Stage-2 module that must already exist, so it must start closed. This is a \
            \ KILL SWITCH on the hottest path in the system: the hook runs inside every \
            \ Elite-Auryn balance write, and if it ever aborts, every Elite-Auryn movement stops. \
            \ A brake that defaults to OFF is a brake nobody remembers to release. \
            \ \
            \ TURNING IT OFF IS AN ACCEPTANCE OF DRIFT, not a pause. While it is false the stored \
            \ total stops tracking reality, and re-arming it does NOT repair what moved meanwhile \
            \ -- a TOP-LEVEL FIXUP BLOCK must re-seed the totals first -- not a module function, per StoicSyntax 7.24: a fixup added to a module is permanent dead surface on every chain it lives on, and DALOS is the worst place to spend headroom. `_elitedrift.py` names the accounts and computes the values; `Deploy/PureV81/02_MANUAL_create-elite-tables.pact` is the template."
        (let
            (
                (temp (read DALOS|PropertiesTable DALOS|INFO ["elite-choke-point"]))
            )
            (if (= temp {}) true (at "elite-choke-point" temp))
        )
    )
    ;;[4.2] TrueFungible INFO
    (defun UR_TrueFungible:object{OuronetDalosV5.DPTF|BalanceSchema}
        (account:string snake-or-gas:bool)
        (if snake-or-gas
            (with-default-read DALOS|AccountTable account
                { "ouroboros" : (UDC_BlankTrueFungible account) }
                { "ouroboros" := o}
                o
            )
            (with-default-read DALOS|AccountTable account
                { "ignis" : (UDC_BlankTrueFungible account) }
                { "ignis" := i}
                i
            )
        )
    )
    (defun UR_TF_AccountSupply:decimal (account:string snake-or-gas:bool)
        (at "balance" (UR_TrueFungible account snake-or-gas))
    )
    (defun UR_TF_AccountRoleBurn:bool (account:string snake-or-gas:bool)
        (at "role-burn" (UR_TrueFungible account snake-or-gas))
    )
    (defun UR_TF_AccountRoleMint:bool (account:string snake-or-gas:bool)
        (at "role-mint" (UR_TrueFungible account snake-or-gas))
    )
    (defun UR_TF_AccountRoleTransfer:bool (account:string snake-or-gas:bool)
        (at "role-transfer" (UR_TrueFungible account snake-or-gas))
    )
    (defun UR_TF_AccountRoleFeeExemption:bool (account:string snake-or-gas:bool)
        (at "role-fee-exemption" (UR_TrueFungible account snake-or-gas))
    )
    (defun UR_TF_AccountFreezeState:bool (account:string snake-or-gas:bool)
        (at "frozen" (UR_TrueFungible account snake-or-gas))
    )
    ;;
    (defun UR_AutonomicRoles:bool (account:string)
        (fold (or) false 
            [
                (= account DALOS|SC_NAME)
                (= account (GOV|ATS|SC_NAME))
                (= account (GOV|VST|SC_NAME))
                (= account (GOV|LIQUID|SC_NAME))
                (= account (GOV|OUROBOROS|SC_NAME))
                (= account (GOV|SWP|SC_NAME))
                (= account (GOV|DHV2|SC_NAME))
                (= account (GOV|AQP|SC_NAME))
            ]
        )
    )
    ;;
    (defun URC_IgnisGasDiscount:decimal (account:string)
        @doc "Computes the Discount for Ignis Gas Costs. A value of 1.00 means no discount"
        (URC_GasDiscount account false)
    )
    (defun URC_StoaGasDiscount:decimal (account:string)
        @doc "Computes the Discount for Stoa Gas Costs. A value of 1.00 means no discount"
        (URC_GasDiscount account true)
    )
    (defun URC_GasDiscount:decimal (account:string native:bool)
        @doc "Computes Gas Discount Values, a value of 1.00 means no discount"
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (major:integer (UR_Elite-Tier-Major account))
                (minor:integer (UR_Elite-Tier-Minor account))
            )
            (ref-U|DALOS::UC_GasCost 1.00 major minor native)
        )
    )
    (defun URC_SplitSTOAPrices:[decimal] (account:string stoa-price:decimal)
        @doc "Computes the STOA Split required for Native Gas Collection \
          \ This is 10% 20% 30% and 40% split, outputed as 4 element list \
          \ Takes in consideration the Discounted STOA for <account>"
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
                (stoa-discount:decimal (URC_StoaGasDiscount account))
                (discounted-stoa:decimal (* stoa-discount stoa-price))
            )
            (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit discounted-stoa stoa-prec)
        )
    )
    (defun URC_SplitSTOAPricesFull:[decimal] (stoa-price:decimal)
        @doc "Same 10/20/30/40 STOA split as URC_SplitSTOAPrices but WITHOUT the Elite \
            \ discount — for the rare costs the pricing spec says are taxed in FULL (PYTHIA's \
            \ fees, and some asymmetric-liquidity legs). Takes no account precisely BECAUSE no \
            \ account-dependent discount applies."
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit stoa-price (ref-U|CT::CT_STOA_PRECISION))
        )
    )
    (defun URC_Transferability:bool (sender:string receiver:string method:bool)
        @doc "Computes Transferability of Assets between a <sender> and a <receiver> with the given <method>"
        (UEV_SenderWithReceiver sender receiver)
        (let
            (
                (s-sc:bool (UR_AccountType sender))
                (r-sc:bool (UR_AccountType receiver))
                (r-pasc:bool (UR_AccountPayableAs receiver))
                (r-pbsc:bool (UR_AccountPayableBy receiver))
                (r-mt:bool (UR_AccountPayableByMethod receiver))
            )
            (if (= s-sc false)
                (if (= r-sc false)              ;;sender is normal
                    true                        ;;receiver is normal (Normal => Normal | Case 1)
                    (if (= method true)         ;;receiver is smart  (Normal => Smart | Case 3)
                        r-mt
                        r-pasc
                    )
                )
                (if (= r-sc false)              ;;sender is smart
                    true                        ;;receiver is normal (Smart => Normal | Case 4)
                    (if (= method true)         ;;receiver is false (Smart => Smart | Case 2)
                        r-mt
                        r-pbsc
                    )
                )
            )
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    (defun UEV_NotSmartOuronetAccount (account:string)
        (enforce (not (UR_AutonomicRoles account)) "Non Smart Ouronet Accounts required for exec")
    )
    (defun UEV_StandardAccOwn (account:string)
        @doc "Validates Ownership for a Standard Ouronet Account"
        (let
            (
                (account-guard:guard (UR_AccountGuard account))
                (sovereign:string (UR_AccountSovereign account))
                (governor:guard (UR_AccountGovernor account))
            )
            (enforce (= sovereign account) "Incompatible Sovereign detected for a Standard DALOS Account")
            (enforce (= account-guard governor) "Incompatible Governer Guard detected for Standard DALOS Account")
            (enforce-guard account-guard)
        )
    )
    (defun UEV_SmartAccOwn (account:string)
        @doc "Validates Ownership for a Smart Ouronet Account"
        (let
            (
                (account-guard:guard (UR_AccountGuard account))
                (sovereign:string (UR_AccountSovereign account))
                (sovereign-guard:guard (UR_AccountGuard sovereign))
                (governor:guard (UR_AccountGovernor account))
            )
            (enforce (!= sovereign account) "Incompatible Sovereign detected for Smart DALOS Account")
            (enforce-one
                (format "Smart DALOS Account {} Ownership could not be verified!" [account])
                [
                    (enforce-guard account-guard)
                    (enforce-guard sovereign-guard)
                    (enforce-guard governor)
                ]
            )
        )
    )
    (defun UEV_EnforceAccountExists (dalos-account:string)
        @doc "Enforces a given <dalos-account> exists by reading its DEB"
        (with-default-read DALOS|AccountTable dalos-account
            { "elite" : DALOS|VOID }
            { "elite" := e }
            (let
                (
                    (deb:decimal (at "deb" e))
                )
                (enforce
                    (>= deb 1.0)
                    (format "The {} DALOS Account doesnt exist" [dalos-account])
                )
            )
        )
    )
    (defun UEV_EnforceAccountType (account:string smart:bool)
        @doc "Enforces that <account> is of type <smart> (either Standard or Smart Ouronet Account)"
        (let
            (
                (x:bool (UR_AccountType account))
                (first:string (take 1 account))
                (ouroboros:string "Ѻ")
                (sigma:string "Σ")
            )
            (if smart
                (enforce (and (= first sigma) (= x true)) (format "Operation requires a Smart DALOS Account; Account {} isnt" [account]))
                (enforce (and (= first ouroboros) (= x false)) (format "Operation requires a Standard DALOS Account; Account {} isnt" [account]))
            )
        )
    )
    (defun UEV_EnforceTransferability (sender:string receiver:string method:bool)
        @doc "Enforces transferability between <sender> and <receiver> with <method>"
        (let
            (
                (x:bool (URC_Transferability sender receiver method))
            )
            (enforce (= x true) (format "Transferability between {} and {} with {} Method is not ensured" [sender receiver method]))
        )
    )
    (defun UEV_SenderWithReceiver (sender:string receiver:string)
        @doc "Enforces <sender> and <receiver> are valid for a transfer event"
        (UEV_EnforceAccountExists sender)
        (UEV_EnforceAccountExists receiver)
        (enforce (!= sender receiver) "Sender and Receiver must be different")
    )
    (defun UEV_StoaCollectionState (state:bool)
        (let
            (
                (t:bool (UR_NativeToggle))
            )
            (enforce (= t state) "Invalid native gas collection state!")
        )
    )
    (defun UEV_IgnisCollectionState (state:bool)
        (let
            (
                (t:bool (UR_VirtualToggle))
            )
            (enforce (= t state) "Invalid virtual gas collection state!")
            (if (not state)
                (UEV_IgnisCollectionRequirements)
                true
            )
        )
    )
    (defun UEV_IgnisCollectionRequirements ()
        (let
            (
                (ouro-id:string (UR_OuroborosID))
                (gas-id:string (UR_IgnisID))
            )
            (enforce (!= ouro-id BAR) "OURO Id must be set for IGNIS Collection to turn ON!")
            (enforce (!= gas-id BAR) "IGNIS Id must be set for IGNIS Collection to turn ON!")
            (enforce (!= gas-id ouro-id) "OURO and IGNIS id must be different for the IGNIS Collection to turn ON!")
        )
    )
    (defun UEV_Glyph (account:string)
        (let
            (
                (ref-U|GLYPHS:module{UtilityDalosGlyphsV3} U|DALOS)
            )
            (ref-U|GLYPHS::GLYPH|UEV_DalosAccount account)
        )
    )
    (defun UEV_EnforceGuardProtocol (g:guard is-keyset-based:bool)
        @doc "When is-keyset-based is true, guard must be k:/w:/r:/u:. When false, u:/c:/m:/p:. \
            \ THE `u:` IN THE KEY-BASED SET IS DELIBERATE (owner ruling, 2026-12-18) and it is \
            \ what makes Master Admin CUSTODY expressible: an account guard of \
            \ `(U|G::UEV_GuardOfAny [admin-guard original-guard])` is a composite user-guard, \
            \ so it derives `u:` and was refused here until that ruling. Measured: such a \
            \ composite passes for the admin signer ALONE and for the owner signer ALONE, and \
            \ refuses a stranger -- admitting it ADDS a door without removing the owner|s. \
            \ `c:`/`m:`/`p:` STAY REFUSED here, and that is the remaining anti-footgun: a \
            \ capability guard in this slot makes the account owned by whoever can ACQUIRE a \
            \ capability, which no key holder can be shown to be, so the sovereign could never \
            \ recover it. A user-guard differs in kind -- it closes over guards that CAN be held. \
            \ Pinned by [2.1]_Dalos.repl <<TX-04>> and [6.12]_DALOS-ADMIN.repl <<TX-DA-004>>."
        (let
            (
                (proto (UC_GuardProtocol g))
            )
            (if is-keyset-based
                (enforce (contains proto ["k:" "w:" "r:" "u:"])
                    (format "Guard must be key-based or a composite user-guard\
                        \ (k:/w:/r:/u:); got '{}'" [proto]))
                (enforce (contains proto ["u:" "c:" "m:" "p:"])
                    (format "Governor must be non-key-based (user/capability/module/pact); got '{}'" [proto])))
        ))
    ;;
    (defun CAP_EnforceAccountOwnership (account:string)
        @doc "Enforces OuroNet Account Ownership"
        (if (UR_AccountType account)
            (UEV_SmartAccOwn account)
            (UEV_StandardAccOwn account)
        )
    )
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;
    ;;
    ;;      [X-A]
    ;;Protection: Class 3 — Custom: DALOS|C>DEPLOY-SMART-OURONET-ACCOUNT
    (defun XI_DeploySmartAccount (account:string guard:guard stoa:string sovereign:string public:string)
        ;;#26M fix: validation now happens in the caller's own client cap
        ;;(A_DeploySmartAccount composes DALOS|A>DEPLOY-SMART-OURONET-ACCOUNT,
        ;;C_DeploySmartAccount composes DALOS|C>DEPLOY-SMART-OURONET-ACCOUNT directly) - this
        ;;writer only requires the shared validating cap is already active, it doesn't compose
        ;;or enforce anything itself.
        (require-capability (DALOS|C>DEPLOY-SMART-OURONET-ACCOUNT account guard stoa sovereign))
        (insert DALOS|AccountTable account
            { "public"                      : public
            , "guard"                       : guard
            , "kadena-konto"                : stoa
            , "sovereign"                   : sovereign
            , "governor"                    : guard
            ;;
            , "smart-contract"              : true
            , "payable-as-smart-contract"   : false
            , "payable-by-smart-contract"   : false
            , "payable-by-method"           : true
            ;;
            , "nonce"                       : 0
            , "elite"                       : DALOS|PLEB
            , "elite-total"                 : 0.0
            , "ouroboros"                   : (UDC_BlankTrueFungible account)
            , "ignis"                       : (UDC_BlankTrueFungible account)
            }
        )
        (XI_UpdateStoaLedger stoa account true)
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_DeployStandardAccount (account:string guard:guard stoa:string public:string)
        (require-capability (SECURE))
        (with-capability (DALOS|C>DEPLOY-STANDARD-OURONET-ACCOUNT account guard stoa)
            (insert DALOS|AccountTable account
                { "public"                      : public
                , "guard"                       : guard
                , "kadena-konto"                : stoa
                , "sovereign"                   : account
                , "governor"                    : guard
                ;;
                , "smart-contract"              : false
                , "payable-as-smart-contract"   : false
                , "payable-by-smart-contract"   : false
                , "payable-by-method"           : false
                ;;
                , "nonce"                       : 0
                , "elite"                       : DALOS|PLEB
                , "elite-total"                 : 0.0
                , "ouroboros"                   : (UDC_BlankTrueFungible account)
                , "ignis"                       : (UDC_BlankTrueFungible account)
                }
            )
            (XI_UpdateStoaLedger stoa account true)
        )
    )
    ;;Protection: Class 3 — Custom: GOV|DALOS_ADMIN
    (defun XI_GasToggle (native:bool toggle:bool)
        (require-capability (GOV|DALOS_ADMIN))
        (if (= native true)
            (update DALOS|GasManagementTable DALOS|VGD
                {"native-gas-toggle" : toggle}
            )
            (update DALOS|GasManagementTable DALOS|VGD
                {"virtual-gas-toggle" : toggle}
            )
        )
    )
    ;;Protection: Class 3 — Custom: GOV|DALOS_ADMIN
    (defun XI_ToggleAccountCreationStoa (toggle:bool)
        (require-capability (GOV|DALOS_ADMIN))
        (update DALOS|GasManagementTable DALOS|VGD
            {"account-creation-stoa" : toggle}
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XB_UpdateOuroPrice (price:decimal)
        (P|UEV_IMC)
        (update DALOS|PropertiesTable DALOS|INFO
            {"gas-source-id-price" : price}
        )
    )
    ;;      [X-C]
    ;;Protection: Class 3 — Custom: DALOS|C>CONTROL-SMART-OURONET-ACCOUNT
    (defun XI_UpdateSmartAccountParameters (account:string pasc:bool pbsc:bool pbm:bool)
        (require-capability (DALOS|C>CONTROL-SMART-OURONET-ACCOUNT account pasc pbsc pbm))
        (update DALOS|AccountTable account
            {"payable-as-smart-contract"    : pasc
            ,"payable-by-smart-contract"    : pbsc
            ,"payable-by-method"            : pbm}
        )
    )
    ;;Protection: Class 3 — Custom: DALOS|C>ROTATE-OA_GOVERNOR
    (defun XI_RotateGovernor (account:string governor:guard)
        @doc "Under DALOS|C>ROTATE-OA_GOVERNOR: update governor only. Write only."
        (require-capability (DALOS|C>ROTATE-OA_GOVERNOR account governor))
        (update DALOS|AccountTable account
            {"governor" : governor}
        )
    )
    ;;Protection: Class 3 — Custom: DALOS|C>ROTATE-OA-GUARD
    (defun XI_RotateGuard (account:string new-guard:guard safe:bool)
        @doc "Under DALOS|C>ROTATE-OA-GUARD: update guard (and governor on standard accounts). Write only."
        (require-capability (DALOS|C>ROTATE-OA-GUARD account new-guard safe))
        (if (UR_AccountType account)
            (update DALOS|AccountTable account
                {"guard"    : new-guard}
            )
            (update DALOS|AccountTable account
                {"guard"    : new-guard
                ,"governor" : new-guard}
            )
        )
    )
    ;;Protection: Class 3 — Custom: DALOS|C>ROTATE-OA-STOA
    (defun XI_RotateStoa (account:string stoa:string)
        @doc "Under DALOS|C>ROTATE-OA-STOA: update kadena-konto only. Write only."
        (require-capability (DALOS|C>ROTATE-OA-STOA account))
        (update DALOS|AccountTable account
            {"kadena-konto"                  : stoa}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateStoaLedger (stoa:string dalos:string direction:bool)
        (require-capability (SECURE))
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (with-default-read DALOS|KadenaLedger stoa
                { "dalos"    : [BAR] }
                { "dalos"    := d }
                (let
                    (
                        (add-lst:[string]
                            (if (= d [BAR])
                                [dalos]
                                (if (contains dalos d)
                                    d
                                    (ref-U|LST::UC_AppL d dalos)
                                )
                            )
                        )
                        (data-len:integer (length d))
                        (first:string (at 0 d))
                        (rmv-lst:[string]
                            (if (and (= data-len 1)(!= first BAR))
                                [BAR]
                                (ref-U|LST::UC_RemoveItem d dalos)
                            )
                        )
                    )
                    (if direction
                        (write DALOS|KadenaLedger stoa
                            { "dalos" : add-lst}
                        )
                        (write DALOS|KadenaLedger stoa
                            { "dalos" : rmv-lst}
                        )
                    )

                )
            )
        )
    )
    ;;Protection: Class 3 — Custom: DALOS|S>ROTATE-OA-SOVEREIGN
    (defun XI_RotateSovereign (account:string new-sovereign:string)
        (require-capability (DALOS|S>ROTATE-OA-SOVEREIGN account new-sovereign))
        (update DALOS|AccountTable account
            {"sovereign"                        : new-sovereign}
        )
    )
    ;;      [X-DALOS|PropertiesTable]
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateTreasury (type:integer tdp:decimal tds:decimal)
        (P|UEV_IMC)
        (update DALOS|PropertiesTable DALOS|INFO
            {"treasury-dispo-type"          : type
            ,"treasury-dynamic-promille"    : tdp
            ,"treasury-static-tds"          : tds}

        )
    );;     [X-DALOS|GasManagementTable]
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_IgnisIncrement (native:bool increment:decimal)
        (P|UEV_IMC)
        (if (= native true)
            (update DALOS|GasManagementTable DALOS|VGD
                {"native-gas-spent" : (+ (UR_NativeSpent) increment)}
            )
            (update DALOS|GasManagementTable DALOS|VGD
                {"virtual-gas-spent" : (+ (UR_VirtualSpent) increment)}
            )
        )
    )
    ;;      [X-DALOS|AccountTable]
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_IncrementOuronetAccountNonce (account:string)
        (P|UEV_IMC)
        (with-read DALOS|AccountTable account
            { "nonce" := n }
            (update DALOS|AccountTable account { "nonce" : (+ n 1)})
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateElite (account:string amount:decimal)
        (P|UEV_IMC)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
            )
            (if (= (UR_AccountType account) false)
                (update DALOS|AccountTable account
                    { "elite" : (ref-U|ATS::UDC_Elite amount)}
                )
                true
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_SetEliteIdSet (ids:[string])
        @doc "Replace the cached Elite-Auryn-class id set. Called ONLY by \
            \ `DPTF::XI_SyncEliteIdSet` and `DPTF::A_RefreshEliteIdSet` -- DPTF owns the \
            \ counterpart registry this is derived from, so the DERIVATION belongs there and only \
            \ the STORAGE belongs here. \
            \ \
            \ IT TAKES THE SET RATHER THAN COMPUTING IT, which is the whole point: DALOS deploys \
            \ at 01 and the registry is in DPTF at 05, so DALOS cannot read it. An adjusting \
            \ writer needs no read."
        (P|UEV_IMC)
        (update DALOS|PropertiesTable DALOS|INFO
            {"elite-id-set" : ids}
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_AdjustEliteTotal (account:string delta:decimal)
        @doc "THE CHOKE POINT. Move <account>'s stored Elite-Auryn total by <delta> and recompute \
            \ the tier it derives. \
            \ \
            \ THE RULE (owner, 2026-12-25): *\"If an operation modifies the amount of total elite \
            \ auryn on an account or on multiple accounts, it must trigger elite account update \
            \ and with it the update of scores.\"* \
            \ \
            \ WHY A HOOK AND NOT GUARDS. There are exactly TWO per-account balance writers in the \
            \ system -- `DPTF::XI_UpdateBalance` (2 callers) and `DPOF::XI_UpdateAccountSupply` \
            \ (4 callers), all internal to their own modules -- so a movement that skips this \
            \ would have to skip the balance write, which means it is not a movement. The 34 \
            \ guards enumerate; this ENCLOSES. That is why it covers the paths the guards \
            \ deliberately do not: `DEMIPAD|C_Deposit`, which bypasses the guarded TS01-C1 door \
            \ entirely, and `ATS|A_KickStart` and the frozen-liquidity doors, which the owner \
            \ ruled exempt by discipline. Discipline becomes correctness. \
            \ \
            \ WHAT IT CANNOT DO, and this is why the 34 twins survive: the SCORE resettle lives on \
            \ TS02-C4 in Stage 2, and a Stage-1 module calling Stage 2 is the forbidden direction. \
            \ This owns the tier. The twins own the scores. Neither replaces the other. \
            \ \
            \ A SMART ACCOUNT IS NOT SKIPPED HERE. `XE_UpdateElite` already skips it, and the \
            \ stored total is kept for smart accounts too -- they hold 1,125.22 of the live \
            \ supply, and a reconciliation that silently ignores them would report drift it had \
            \ caused itself."
        (P|UEV_IMC)
        (if (UR_EliteChokePointLive)
            (let
                (
                    (new-total:decimal (+ (UR_EliteTotal account) delta))
                )
                ;;`update` AND NOT `write`: a balance write implies the account row exists, and an
                ;;`update` on a row that predates this column CREATES the column -- verified in a
                ;;REPL rather than assumed. A `write` would silently create a bare row for a
                ;;misspelled account instead of failing.
                (update DALOS|AccountTable account
                    {"elite-total" : new-total}
                )
                ;;NOT A MODREF: `XE_UpdateElite` is this module's own function, so the tier
                ;;recompute costs a local call. That is the second reason this state lives in
                ;;DALOS rather than in DPTF or ELITE -- the writer and the deriver are neighbours.
                (XE_UpdateElite account new-total)
            )
            "Elite choke point disarmed -- the stored total is NOT tracking reality"
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateTF (account:string snake-or-gas:bool new-obj:object{OuronetDalosV5.DPTF|BalanceSchema})
        (require-capability (SECURE))
        (if snake-or-gas
            (update DALOS|AccountTable account
                {"ouroboros" : new-obj}
            )
            (update DALOS|AccountTable account
                {"ignis" : new-obj}
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XB_UpdateBalance (account:string snake-or-gas:bool new-balance:decimal)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (let
                (
                    (data-obj:object (UR_TrueFungible account snake-or-gas))
                    (has-removable:bool (contains "exist" data-obj))
                    (new-balance-obj:object
                        (+
                            {"balance" : new-balance}
                            (remove "balance" data-obj)
                        )
                    )
                )
                (XI_UpdateTF account snake-or-gas
                    (if has-removable
                        (remove "exist" new-balance-obj)
                        new-balance-obj
                    )
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateFreeze (account:string snake-or-gas:bool new-freeze:bool)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_UpdateTF account snake-or-gas
                (+
                    {"frozen" : new-freeze}
                    (remove "frozen" (UR_TrueFungible account snake-or-gas))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateBurnRole (account:string snake-or-gas:bool new-burn:bool)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_UpdateTF account snake-or-gas 
                (+
                    {"role-burn" : new-burn}
                    (remove "role-burn" (UR_TrueFungible account snake-or-gas))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateMintRole (account:string snake-or-gas:bool new-mint:bool)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_UpdateTF account snake-or-gas
                (+
                    {"role-mint" : new-mint}
                    (remove "role-mint" (UR_TrueFungible account snake-or-gas))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateFeeExemptionRole (account:string snake-or-gas:bool new-fee-exemption:bool)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_UpdateTF account snake-or-gas
                (+
                    {"role-fee-exemption" : new-fee-exemption}
                    (remove "role-fee-exemption" (UR_TrueFungible account snake-or-gas))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdateTransferRole (account:string snake-or-gas:bool new-transfer:bool)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_UpdateTF account snake-or-gas
                (+
                    {"role-transfer" : new-transfer}
                    (remove "role-transfer" (UR_TrueFungible account snake-or-gas))
                )
            )
        )
    )
    ;;{5.7}  User [A/C]
    ;;
    (defun A_MigrateLiquidFunds:decimal (patron:string executor:string migration-target-stoa-account:string)
        (P|UEV_IMC)
        (CAP_EnforceAccountOwnership executor)
        (with-capability (GOV|MIGRATE migration-target-stoa-account)
            (let
                (
                    (ref-coin:module{stoa-ns.stoic-fungible-v1} coin)
                    (dalos-stoa:string DALOS|SC_STOA-NAME)
                    (present-stoa-balance:decimal (ref-coin::get-balance dalos-stoa))
                )
                ;;TRANSMIT, so no install-capability: the amount is a BALANCE, which is the case
                ;;a managed capability cannot express. Same X_TRANSFER, same DEBIT guard.
                ;;modules/stoa/native-movers.md
                (ref-coin::C_Transmit dalos-stoa migration-target-stoa-account present-stoa-balance)
                present-stoa-balance
            )
        )
    )
    (defun A_SetEliteChokePointLive (patron:string executor:string live:bool)
        @doc "ADMIN op. Arm or disarm the Elite-total choke point. \
            \ \
            \ READ `UR_EliteChokePointLive` BEFORE USING THIS. Disarming is an ACCEPTANCE OF \
            \ DRIFT, not a pause: while it is false the stored total stops tracking reality, and \
            \ re-arming does not repair what moved meanwhile. The sequence back is \
            \ a TOP-LEVEL FIXUP BLOCK must re-seed the totals first -- not a module function, per StoicSyntax 7.24: a fixup added to a module is permanent dead surface on every chain it lives on, and DALOS is the worst place to spend headroom. `_elitedrift.py` names the accounts and computes the values; `Deploy/PureV81/02_MANUAL_create-elite-tables.pact` is the template. Re-seed, THEN re-arm, in that order. \
            \ \
            \ IT EXISTS BECAUSE THE HOOK SITS ON THE HOTTEST PATH IN THE SYSTEM. If \
            \ `XE_AdjustEliteTotal` ever aborts, every Elite-Auryn movement stops -- and a \
            \ subsystem with no brake is one whose only recourse is a deploy round. \
            \ \
            \ Executor: ENFORCED DIRECTLY below, for ATTRIBUTION. (patron/executor canon 2.2.)"
        (P|UEV_IMC)
        (CAP_EnforceAccountOwnership executor)
        (with-capability (GOV|DALOS_ADMIN)
            (update DALOS|PropertiesTable DALOS|INFO
                {"elite-choke-point" : live}
            )
        )
    )
    (defun A_ToggleOAPU (patron:string executor:string oapu:bool)
        (P|UEV_IMC)
        (CAP_EnforceAccountOwnership executor)
        (with-capability (GOV|DALOS_ADMIN)
            (update DALOS|PropertiesTable DALOS|INFO
                {"ouro-auto-price-via-swaps"    : oapu}
            )
        )
    )
    (defun A_ToggleGAP (patron:string executor:string gap:bool)
        (P|UEV_IMC)
        (CAP_EnforceAccountOwnership executor)
        (with-capability (GOV|GAP gap)
            (update DALOS|PropertiesTable DALOS|INFO
                {"global-administrative-pause"  : gap}
            )
        )
    )
    (defun A_DeploySmartAccount (executor:string guard:guard stoa:string sovereign:string public:string)
        @doc "ADMIN deploy of a Smart Ouronet Account -- gasless, and PATRONLESS by design: \
            \ there is no patron at the moment an account comes into existence. \
            \ \
            \ Executor: SELF-PROVING. <executor> is the account being CREATED, so its ownership \
            \ cannot be read from a table -- there is no row yet. It does not need to be: the \
            \ GUARD the account will be governed by is enforced in this same transaction, by \
            \ UEV_Any inside the capability below, BEFORE any other check. That is the same \
            \ proof UEV_StandardAccOwn performs on an existing account (`enforce-guard \
            \ account-guard`) with the same key; the guard simply travels with the call, because \
            \ at creation there is nowhere else it could come from. \
            \ \
            \ UEV_Any is enforce-ONE over [guard, (create-capability-guard (GOV))], and the \
            \ second element is the governance door in-line -- module GOV may create an account \
            \ without its guard being signed, which is how genesis bootstraps the first one. \
            \ Pinned by REPL/modules/DALOS-ADMIN.repl <<DALOS-G4b>>. (patron/executor canon 2.2, \
            \ the base case.)"
        (with-capability (DALOS|A>DEPLOY-SMART-OURONET-ACCOUNT executor guard stoa sovereign)
            (XI_DeploySmartAccount executor guard stoa sovereign public)
        )
    )
    (defun A_DeployStandardAccount (executor:string guard:guard stoa:string public:string)
        @doc "ADMIN deploy of a Standard Ouronet Account -- gasless, and PATRONLESS by design: \
            \ there is no patron at the moment an account comes into existence. \
            \ \
            \ Executor: SELF-PROVING. <executor> is the account being CREATED, so its ownership \
            \ cannot be read from a table -- there is no row yet. It does not need to be: the \
            \ GUARD the account will be governed by is enforced in this same transaction, by \
            \ UEV_Any inside the capability below, BEFORE any other check. That is the same \
            \ proof UEV_StandardAccOwn performs on an existing account (`enforce-guard \
            \ account-guard`) with the same key; the guard simply travels with the call, because \
            \ at creation there is nowhere else it could come from. \
            \ \
            \ UEV_Any is enforce-ONE over [guard, (create-capability-guard (GOV))], and the \
            \ second element is the governance door in-line -- module GOV may create an account \
            \ without its guard being signed, which is how genesis bootstraps the first one. \
            \ Pinned by REPL/modules/DALOS-ADMIN.repl <<DALOS-G4b>>. (patron/executor canon 2.2, \
            \ the base case.)"
        (with-capability (SECURE-ADMIN)
            (XI_DeployStandardAccount executor guard stoa public)
        )
    )
    (defun A_ToggleGasCollection (patron:string executor:string native:bool toggle:bool)
        @doc "Enables or disable GAS Collection. \
            \ <native> true reffers to STOA Collection \
            \ <native> false reffers to IGNIS Collection"
        (P|UEV_IMC)
        (CAP_EnforceAccountOwnership executor)
        (with-capability (DALOS|C>TOGGLE-GAS-COLLECTION native toggle)
            (XI_GasToggle native toggle)
        )
    )
    (defun A_ToggleAccountCreationStoa (patron:string executor:string toggle:bool)
        @doc "ADMIN: switch STOA collection for Ouronet account creation on/off, independently \
            \ of the global STOA switch. OFF = onboarding is free (the default). Admin op, so \
            \ it is itself IGNIS+STOA exempt."
        (P|UEV_IMC)
        (CAP_EnforceAccountOwnership executor)
        (with-capability (DALOS|C>TOGGLE-ACCOUNT-CREATION-STOA toggle)
            (XI_ToggleAccountCreationStoa toggle)
        )
    )
    (defun A_SetIgnisSourcePrice (patron:string executor:string price:decimal)
        (P|UEV_IMC)
        (CAP_EnforceAccountOwnership executor)
        (with-capability (DALOS|S>SET-OURO-PRICE price)
            (XB_UpdateOuroPrice price)
        )
    )
    (defun A_SetAutoFueling (patron:string executor:string toggle:bool)
        (P|UEV_IMC)
        (CAP_EnforceAccountOwnership executor)
        (with-capability (GOV|DALOS_ADMIN)
            (update DALOS|GasManagementTable DALOS|VGD
                {"native-gas-pump" : toggle}
            )
        )
    )
    (defun A_UpdatePublicKey (patron:string executor:string new-public:string)
        @doc "ADMIN key recovery: set <executor>'s public key. The EXECUTOR's ownership is \
            \ enforced INDIRECTLY, by GOV|DALOS_ADMIN alone -- deliberately, because this is the \
            \ path used when an account holder has LOST the key that would prove that ownership. \
            \ Demanding it here would leave the function unable to do the only job it has. \
            \ (patron/executor canon 2026-09-20: an indirect executor route is permitted and MUST \
            \ be named -- this paragraph is that naming.)"
        (P|UEV_IMC)
        (with-capability (GOV|DALOS_ADMIN)
            (update DALOS|AccountTable executor
                {"public"     : new-public}
            )
        )
    )
    ;;#53L fix: added a non-negative bound check on <new-price> - defense-in-depth for an
    ;;admin-only fat-finger, not a security gate (GOV|DALOS_ADMIN already fully trusted). A
    ;;stray 0/negative price here was flagged as a contributing cause of #8H (IGNIS XE_CollectIgnis's
    ;;since-fixed zero-leg abort) - purely additive, no change to the existing valid-price path.
    (defun A_UpdateUsagePrice (patron:string executor:string action:string new-price:decimal)
        (P|UEV_IMC)
        (CAP_EnforceAccountOwnership executor)
        (with-capability (GOV|DALOS_ADMIN)
            (enforce (> new-price 0.0) "New price must be a positive amount")
            (let
                (
                    (ref-U|CT:module{OuronetConstantsV2} U|CT)
                    (stoa-prec:integer (ref-U|CT::CT_STOA_PRECISION))
                )
                (write DALOS|PricesTable action
                    {"price"     : (floor new-price stoa-prec)}
                )
            )
        )
    )
    (defun AU_OuronetAccounts (accounts:[string])
        @doc "Get Accounts with <(keys DALOS|AccountTable)>"
        (with-capability (AHU)
            (map (AU_OuronetAccount) accounts)
        )
    )
    (defun AU_OuronetAccount (account:string)
        (require-capability (SECURE))
        (update DALOS|AccountTable account
            {"ouroboros"    : (AUx_UpdateTrueFungibleObject (UR_TrueFungible account true) account)
            ,"ignis"        : (AUx_UpdateTrueFungibleObject (UR_TrueFungible account false) account)}
        )
    )
    (defun AUx_UpdateTrueFungibleObject:object{OuronetDalosV5.DPTF|BalanceSchema}
        (input-obj:object account:string)
        (let
            (
                (has-exist:bool (contains "exist" input-obj))
                (v1:object
                    (+
                        {"id" : BAR}
                        (remove "id" input-obj)
                    )
                )
                (v2:object
                    (+
                        {"account" : account}
                        (remove "account" v1)
                    )
                )
            )
            (if has-exist
                (remove "exist" v2)
                v2
            )
        )
    )
    (defun C_ControlSmartAccount
        (patron:string executor:string payable-as-smart-contract:bool payable-by-smart-contract:bool payable-by-method:bool)
        (P|UEV_IMC)
        (with-capability (DALOS|C>CONTROL-SMART-OURONET-ACCOUNT executor payable-as-smart-contract payable-by-smart-contract payable-by-method)
            (XI_UpdateSmartAccountParameters executor payable-as-smart-contract payable-by-smart-contract payable-by-method)
        )
    )
    (defun C_DeploySmartAccount (executor:string guard:guard stoa:string sovereign:string public:string)
        @doc "PERMISSIONLESS self-deploy of a Smart Ouronet Account, paid in STOA. The admin twin \
            \ A_DeploySmartAccount is the gasless route. \
            \ \
            \ Executor: SELF-PROVING. <executor> is the account being CREATED, so its ownership \
            \ cannot be read from a table -- there is no row yet. It does not need to be: the \
            \ GUARD the account will be governed by is enforced in this same transaction, by \
            \ UEV_Any inside the capability below, BEFORE any other check. That is the same \
            \ proof UEV_StandardAccOwn performs on an existing account (`enforce-guard \
            \ account-guard`) with the same key; the guard simply travels with the call, because \
            \ at creation there is nowhere else it could come from. \
            \ \
            \ UEV_Any is enforce-ONE over [guard, (create-capability-guard (GOV))], and the \
            \ second element is the governance door in-line -- module GOV may create an account \
            \ without its guard being signed, which is how genesis bootstraps the first one. \
            \ Pinned by REPL/modules/DALOS-ADMIN.repl <<DALOS-G4b>>. (patron/executor canon 2.2, \
            \ the base case.)"
        (P|UEV_IMC)
        (with-capability (DALOS|C>DEPLOY-SMART-OURONET-ACCOUNT executor guard stoa sovereign)
            (XI_DeploySmartAccount executor guard stoa sovereign public)
        )
    )
    (defun C_DeployStandardAccount (executor:string guard:guard stoa:string public:string)
        @doc "PERMISSIONLESS self-deploy of a Standard Ouronet Account, paid in STOA. The admin \
            \ twin A_DeployStandardAccount is the gasless route; both exist for flexibility, \
            \ and in normal operation neither is needed -- an account is created automatically \
            \ as required. \
            \ \
            \ Executor: SELF-PROVING. <executor> is the account being CREATED, so its ownership \
            \ cannot be read from a table -- there is no row yet. It does not need to be: the \
            \ GUARD the account will be governed by is enforced in this same transaction, by \
            \ UEV_Any inside the capability below, BEFORE any other check. That is the same \
            \ proof UEV_StandardAccOwn performs on an existing account (`enforce-guard \
            \ account-guard`) with the same key; the guard simply travels with the call, because \
            \ at creation there is nowhere else it could come from. \
            \ \
            \ UEV_Any is enforce-ONE over [guard, (create-capability-guard (GOV))], and the \
            \ second element is the governance door in-line -- module GOV may create an account \
            \ without its guard being signed, which is how genesis bootstraps the first one. \
            \ Pinned by REPL/modules/DALOS-ADMIN.repl <<DALOS-G4b>>. (patron/executor canon 2.2, \
            \ the base case.)"
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_DeployStandardAccount executor guard stoa public)
        )
    )
    (defun C_RotateGovernor
        (patron:string executor:string governor:guard)
        (P|UEV_IMC)
        (with-capability (DALOS|C>ROTATE-OA_GOVERNOR executor governor)
            (XI_RotateGovernor executor governor)
        )
    )
    (defun C_RotateGuard
        (patron:string executor:string new-guard:guard safe:bool)
        (P|UEV_IMC)
        (with-capability (DALOS|C>ROTATE-OA-GUARD executor new-guard safe)
            (XI_RotateGuard executor new-guard safe)
        )
    )
    (defun C_RotateStoa
        (patron:string executor:string stoa:string)
        (P|UEV_IMC)
        (with-capability (DALOS|C>ROTATE-OA-STOA executor)
            ;;#25M fix: read the OLD stoa address before XI_RotateStoa overwrites it -
            ;;otherwise UR_AccountStoa returns the already-rotated NEW address, the ledger
            ;;cleanup targets the wrong key, and the old address's ledger row is orphaned forever.
            (let
                (
                    (old-stoa:string (UR_AccountStoa executor))
                )
                (XI_RotateStoa executor stoa)
                (XI_UpdateStoaLedger old-stoa executor false)
                (XI_UpdateStoaLedger stoa executor true)
            )
        )
    )
    (defun C_RotateSovereign
        (patron:string executor:string new-sovereign:string)
        (P|UEV_IMC)
        (with-capability (DALOS|S>ROTATE-OA-SOVEREIGN executor new-sovereign)
            (XI_RotateSovereign executor new-sovereign)
        )
    )

)

;;Tables exist from initial DALOS
(create-table P|T)
(create-table P|MT)
(create-table DALOS|PropertiesTable)
(create-table DALOS|GasManagementTable)
(create-table DALOS|PricesTable)
(create-table DALOS|AccountTable)
(create-table DALOS|KadenaLedger)
