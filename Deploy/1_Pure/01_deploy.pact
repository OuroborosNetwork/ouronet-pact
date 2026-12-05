;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 1 of 23
;; This is STEP 1 of 24 in the full sequence (see Deploy/MANIFEST.md).
;; NOTHING precedes it.
;; 19 source file(s), 288,979 gas measured in the REPL gas model, 340,178 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   0_Stoa/unity/0_Interfaces/04_StoaPolicyV1.pact
;;   0_Stoa/unity/0_Interfaces/05_StoaAccountReaderV1.pact
;;   0_Stoa/unity/0_Interfaces/01_UnityMakerV1.pact
;;   0_Stoa/unity/0_Interfaces/02_UnityVestaVaultV1.pact
;;   0_Stoa/unity/0_Interfaces/03_UnityWrapV1.pact
;;   0_Stoa/unity/01_UNITY.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/01_U_CT.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/02_U_G.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/03_U_ST.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/04_U_RS.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/05_U_LST.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/06_U_INT.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/07_U_DEC.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/08_U_DALOS.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/09_U_ATS.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/10_U_DPTF.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/11_U_VST.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/12_U_SWP.pact
;;   1_SOVEREIGN/STAGE_01/1_Utilities/13_U_BFS.pact
;;
;; TOTAL: 18 interface(s), 14 module(s), 11 table(s)
;; What it DEPLOYS, in load order:
;;   -- 0_Stoa/unity/0_Interfaces/04_StoaPolicyV1.pact
;;      interface  StoaPolicyV1
;;   -- 0_Stoa/unity/0_Interfaces/05_StoaAccountReaderV1.pact
;;      interface  StoaAccountReaderV1
;;   -- 0_Stoa/unity/0_Interfaces/01_UnityMakerV1.pact
;;      interface  UnityMakerV1
;;   -- 0_Stoa/unity/0_Interfaces/02_UnityVestaVaultV1.pact
;;      interface  UnityVestaVaultV1
;;   -- 0_Stoa/unity/0_Interfaces/03_UnityWrapV1.pact
;;      interface  UnityWrapV1
;;   -- 0_Stoa/unity/01_UNITY.pact
;;      module     UNITY
;;      table      coin-table
;;      table      LocalSupply
;;      table      P|T
;;      table      P|MT
;;      table      UNITY|SealTable
;;      table      UNITY|CriticalIMP
;;      table      UNITY|FeeTally
;;      table      UVV|Vault
;;      table      UVV|VaultUser
;;      table      UVV|Epoch
;;      table      UVV|Dalos
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/01_U_CT.pact
;;      interface  DiaStoaPidV2
;;      interface  OuronetConstantsV2
;;      module     U|CT
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/02_U_G.pact
;;      interface  OuronetGuardsV2
;;      module     U|G
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/03_U_ST.pact
;;      interface  OuronetGasStationV2
;;      module     U|ST
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/04_U_RS.pact
;;      interface  ReservedAccountsV2
;;      module     U|RS
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/05_U_LST.pact
;;      interface  StringProcessorV2
;;      module     U|LST
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/06_U_INT.pact
;;      interface  OuronetIntegersV2
;;      module     U|INT
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/07_U_DEC.pact
;;      interface  OuronetDecimalsV2
;;      module     U|DEC
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/08_U_DALOS.pact
;;      module     U|DALOS
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/09_U_ATS.pact
;;      interface  UtilityAtsV3
;;      module     U|ATS
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/10_U_DPTF.pact
;;      interface  UtilityDptfV2
;;      module     U|DPTF
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/11_U_VST.pact
;;      interface  UtilityVstV3
;;      module     U|VST
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/12_U_SWP.pact
;;      interface  UtilitySwpV3
;;      module     U|SWP
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/13_U_BFS.pact
;;      interface  BreadthFirstSearchV2
;;      module     U|BFS
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 0_Stoa/unity/0_Interfaces/04_StoaPolicyV1.pact ==============
(namespace "stoa-ns")
(interface StoaPolicyV1
    @doc "The policy / inter-module-communication contract, mirrored into `stoa-ns` from \
        \ `ouronet-ns.OuronetPolicyV2`. Same two schemas, same eight functions, same \
        \ semantics -- only the namespace differs. \
        \ \
        \ WHY A MIRROR EXISTS AT ALL, rather than UNITY implementing the Ouronet original. \
        \ `UNITY` is deployed on ALL TEN StoaChain chains, because native Unity is a coin: \
        \ balances, escrow and the volumetric fee exist everywhere. `OuronetPolicyV2` is \
        \ declared INSIDE `1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact`, so it exists on chain \
        \ 0 and nowhere else -- verified against mainnet 2026-11-22, `describe-module` \
        \ succeeds on chain 0 and reports `absent` on chains 1, 2 and 5. An `implements` of a \
        \ missing interface is fatal at LOAD, so UNITY could not be deployed off chain 0. \
        \ \
        \ COMMENTING THE `implements` OUT DOES NOT WORK, and the failure is worse than a \
        \ refused deploy. UNITY would load, and so would its consumers -- but a consumer's \
        \ `(ref:module{ouronet-ns.OuronetPolicyV2} stoa-ns.UNITY)` bind then dies at CALL \
        \ time with `Runtime typecheck failure, argument is modref, but expected type \
        \ module{...}`. Measured on a four-line probe, 2026-11-22. The only thing four \
        \ sovereign modules call on that modref is `P|A_AddIMP`, which means every \
        \ `P|A_DefineUnity` transaction would abort AFTER a green deploy round. A module must \
        \ really implement an interface to be passed as one; conformance is checked on the \
        \ VALUE, not on the function names. \
        \ \
        \ SO THE CONSUMERS NAME THIS ONE. `09_TFT`, `12_LIQUID`, `04_TS02-C3` and `02_SCORE` \
        \ bind `module{stoa-ns.StoaPolicyV1} stoa-ns.UNITY`. `stoa-ns` is registered and \
        \ carries its interfaces on every chain, so the type resolves wherever UNITY lands. \
        \ \
        \ THIS INTERFACE IS NOT FOR OURONET MODULES. They keep `OuronetPolicyV2`, which is \
        \ the canonical policy contract inside `ouronet-ns`; nothing about it changes. This \
        \ mirror exists for modules that must exist OUTSIDE chain 0, and today that is UNITY \
        \ alone."
    (defschema P|S
        policy:guard
    )
    (defschema P|MS
        m-policies:[guard]
    )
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
)

;; ===== 0_Stoa/unity/0_Interfaces/05_StoaAccountReaderV1.pact =======
(namespace "stoa-ns")
(interface StoaAccountReaderV1
    @doc "The Ouronet account questions the Unity Vesta Vault has to ask, declared as a \
        \ `stoa-ns` type. Implemented by `ouronet-ns.DALOS` and by nothing else. \
        \ \
        \ THE PROBLEM IT SOLVES. The UVV is keyed by OURONET account, so paying a claimant \
        \ means resolving three things only DALOS can answer: does the account exist, who \
        \ owns it, and which Stoa address does it get paid at. UNITY therefore named \
        \ `ouronet-ns.DALOS` directly -- and that is fatal, because UNITY is deployed on all \
        \ ten chains while DALOS exists on chain 0 alone. \
        \ \
        \ GATING THE CALL DOES NOT HELP, which is the whole reason this file exists. Pact \
        \ resolves a module name when it COMPILES the module, so a reference reached only \
        \ inside `(if (= chain-id \"0\") ...)` still aborts the deploy: \
        \ `Module ouronet-ns has no such member: DALOS`. Measured 2026-11-22 on a module \
        \ whose only use of DALOS was inside exactly that branch. There is no runtime check \
        \ that can rescue a load-time name. \
        \ \
        \ THE SHAPE OF THE FIX, and it has two halves that are easy to confuse: \
        \   1. THIS INTERFACE makes the TYPE available everywhere. `stoa-ns` is registered \
        \      and carries its interfaces on every chain. \
        \   2. A STORED MODREF makes the MODULE a runtime value. UNITY keeps a field typed \
        \      `module{StoaAccountReaderV1}` and reads it when it needs DALOS, instead of \
        \      naming it. Verified: such a module LOADS with the implementing module absent. \
        \ Neither half is sufficient alone -- (1) without (2) still names DALOS, and (2) \
        \ without (1) has no type to annotate. \
        \ \
        \ ON CHAINS 1-9 THE MODREF IS NEVER REGISTERED AND NEVER READ, because every UVV \
        \ entrypoint that would reach it is refused by `UEV_UVV|ChainZero` first. An \
        \ unregistered modref is not a latent hazard there; it is unreachable. \
        \ \
        \ WHY A STORED MODREF AND NOT A PARAMETER. Passing the module in would be simpler and \
        \ would also remove the load-time name -- but `UR_AccountGuard` decides WHO OWNS a \
        \ claim and `UR_AccountStoa` decides WHERE IT IS PAID. A caller-supplied module could \
        \ answer both dishonestly and redirect somebody else's rewards. Registration is an \
        \ admin act under `GOV|STOA_MASTERS`; a parameter is whatever the last caller felt \
        \ like passing. \
        \ \
        \ WHY NOT JUST DEPLOY `OuronetDalosV3` ON EVERY CHAIN. It would work -- an interface \
        \ is a declaration and costs nothing to run. It was declined (owner, 2026-11-22) \
        \ because shipping Ouronet declarations to nine chains that hold no Ouronet state is \
        \ a boundary blurred for one module's convenience. This interface declares the three \
        \ functions actually used, which is 3 lines against 262. \
        \ \
        \ THE SIGNATURES ARE DALOS'S, COPIED NOT DESIGNED. They match \
        \ `OuronetDalosV3` exactly, including `UEV_EnforceAccountExists` having no declared \
        \ return type -- a tidier signature here would simply fail to be implemented."
    (defun UR_AccountGuard:guard (account:string)
        @doc "The Ouronet account's governor guard -- what proves ownership of a claim."
    )
    (defun UR_AccountStoa:string (account:string)
        @doc "The Stoa address the Ouronet account is paid at. \
            \ \
            \ READ AT PAYOUT, NEVER CACHED. An account can rotate its payment address, and a \
            \ stored copy would keep paying the old one. This is the reason the vault needs a \
            \ live DALOS at collect time rather than a value written down once."
    )
    (defun UEV_EnforceAccountExists (dalos-account:string)
        @doc "Aborts unless the Ouronet account is real and activated. \
            \ \
            \ The vault needs this before giving anything WEIGHT: an account DALOS has never \
            \ heard of would accrue a share of every injection for ever and could never \
            \ collect it, because collecting resolves the claimant through DALOS. The books \
            \ stay exact either way -- but that share is stranded, and no surface in the \
            \ module can release it."
    )
)

;; ===== 0_Stoa/unity/0_Interfaces/01_UnityMakerV1.pact ==============
(namespace "stoa-ns")
(interface UnityMakerV1
    @doc "The MAKER half of UNITY -- emission and mint, and nothing else. \
        \ \
        \ `coin.coinbase` is the only intended consumer. It asks `URC_Emissions` what this \
        \ block owes, and calls `XE_Mint` to pay it. Those two calls are the entire surface \
        \ between the two modules, which is why they are the entire surface of this interface. \
        \ \
        \ WHAT IS DELIBERATELY ABSENT, AND WHY. The emission CURVE -- `UC_UnityEmission`, \
        \ `UC_UnityPremine`, `UC_UnityBlockTotal`, the wedge arithmetic under them -- is public \
        \ on the module and is not declared here. Two reasons, and the second is the binding \
        \ one. It is UNITY's own derivation, used by UNITY to answer `URC_Emissions`, and a \
        \ caller that wanted it would be recomputing the answer it was just given. And the \
        \ constants those functions read are GENERATED, between `{GEN-EMISSION-BEGIN}` and \
        \ `{GEN-EMISSION-END}` in the module, by `REPL/tools/_unityera.py`. Binding a generated \
        \ region into a deployed interface means a regeneration can leave the interface \
        \ describing a curve the module no longer has -- and a deployed interface cannot be \
        \ edited, only superseded. The frozen thing should be the ANSWER, not the arithmetic. \
        \ \
        \ THE VAULT IS NOT HERE EITHER. It is a separate consumer -- Ouronet's Stage 2 Talos \
        \ and the AQP pools, not `coin` -- so it is a separate interface, `UnityVestaVaultV1`. \
        \ Splitting them means `coin` binds the mint without binding a vault it has no business \
        \ knowing about, and a vault-side revision does not force a `coin` redeploy."
    (defschema UnityEmissionSchema
        @doc "Everything a coinbase needs for one Unity block, and nothing it has to re-derive."
        unity-block-height:integer      
        block-emission:decimal          
        stake-emission:decimal          
        chains:integer                  
        chain-emission:decimal          
        foundation-emission:decimal     
    )
    (defun URC_Emissions:object{UnityEmissionSchema} (stoa-height:integer)
        @doc "The emission record for the Stoa block <stoa-height>. \
            \ \
            \ TAKES THE STOA HEIGHT, NOT A UNITY INDEX, because that is what a coinbase has in \
            \ hand. The conversion is UNITY's to make, so that `coin` carries no second copy of \
            \ the genesis offset -- a constant that two modules both believe in is a constant \
            \ that can be updated in one of them. \
            \ \
            \ PURE. It reads the chain count and the curve constants, writes nothing, and may \
            \ be called by anyone to preview any height, past or future."
    )
    (defun XE_Mint:string (account:string guard:guard amount:decimal)
        @doc "Create <amount> Unity and credit it to <account>. The ONLY function in the module \
            \ that increases supply. \
            \ \
            \ GATED ON THE CRITICAL INTER-MODULE CHAIN, which is satisfied from the CALL STACK \
            \ rather than from a signature -- a coinbase has no signer to offer. The caller's \
            \ module must hold a capability guard registered via `P|A_AddCriticalIMP`, and that \
            \ chain is LATCHED ONE-WAY by `A_SealImp` once the wiring is confirmed. \
            \ \
            \ A WRONG OR MISSING GUARD HERE STOPS BLOCK PRODUCTION. `P|UEV_IMC-Critical` is an \
            \ `enforce`, so a failure aborts the mint, aborts the coinbase, and halts the \
            \ chain. That is the whole reason this one call sits behind its own sealed chain \
            \ instead of the ordinary mutable one."
    )
)

;; ===== 0_Stoa/unity/0_Interfaces/02_UnityVestaVaultV1.pact =========
(namespace "stoa-ns")
(interface UnityVestaVaultV1
    @doc "The VAULT half of UNITY -- a reward-per-share pot fed by the 90% stake emission and \
        \ by every transfer fee, paid out in proportion to a Score's staking weights. \
        \ \
        \ WHO CALLS WHAT, AND WHY IT SPLITS THE WAY IT DOES. Three distinct callers reach this \
        \ surface, and they do not all deserve the same trust: \
        \ \
        \   XE_UVV|LinkScore   the Stage 2 Talos orchestrator. It is the only thing that can \
        \                      check what UNITY cannot see -- that a Score exists, that a pool \
        \                      employs it, that nothing is staked in it yet. \
        \   XB_UVV|Sync        whichever module pushes staking weight. Today the AQP pools, on \
        \                      every stake and unstake of a critical Score. \
        \   C_/A_              ordinary signed clients and the UNITY admin. \
        \ \
        \ The first two ride the ORDINARY inter-module chain, which stays mutable for ever, \
        \ because both callers may legitimately be replaced as the Ouronet side evolves. The \
        \ mint rides a separate SEALED chain. That separation exists because one latched chain \
        \ forced sealing to protect the mint to also freeze these two -- and sealing before the \
        \ Stage 2 guard was registered would have left the vault unlinkable to any Score, \
        \ permanently, by anyone, with no recovery. \
        \ \
        \ WHAT IS DELIBERATELY ABSENT. Every reader that returns `object{UVV|VaultSchema}` or \
        \ `object{UVV|UserSchema}` -- `UR_UVV|Vault`, `UR_UVV|User`, and the two `UDC_` \
        \ constructors. Those row shapes belong to the MODULE, and an interface loads before \
        \ the module's schemas exist, so declaring them is not possible; the repo's \
        \ interface object-return rule (AQP-ANK and AQP-SCORE set the precedent) says they stay \
        \ module-only. Every field they carry is reachable here as a plainly-typed reader, \
        \ which is what an outside caller actually wants. \
        \ \
        \ The `XI_` internals and the `WW_` writers are absent for the ordinary reason: they \
        \ are this module's private hands on its own tables."
    (defcap UVV|INJECT:bool (amount:decimal)
        @doc "Gate for putting Unity into the vault."
        @event
    )
    (defcap UVV|COLLECT:bool (ouronet-account:string)
        @doc "Gate for taking accrued rewards out. Ownership is proven against the OURONET \
            \ account through DALOS's governor guard -- NOT against the Stoa account the money \
            \ lands in. The claimant is the identity that earned the score; where it chooses to \
            \ be paid is a property of that identity, so proving the payout address would be \
            \ proving the wrong thing."
        @event
    )
    (defcap UVV|SYNC:bool (ouronet-account:string new-score:decimal)
        @doc "Gate for setting a participant's staking weight. IMC-reachable, because the \
            \ pusher is a module and not a signer."
        @event
    )
    (defun UR_UVV|ScoreId:string ()
        @doc "The Score this vault currently pays out against, or \"\" when none is linked."
    )
    (defun UR_UVV|IzScoreCritical:bool (score-id:string)
        @doc "Is <score-id> THE Score linked to this vault? \
            \ \
            \ THE QUESTION THE SCORE MODULE ASKS BEFORE IT CHANGES ANYTHING. A critical Score \
            \ is one whose weights drive a live Unity payout, so it is immutable while \
            \ critical -- to manage it, eject it from the vault first. Asking UNITY is the only \
            \ correct way to find out, because UNITY is where the link lives."
    )
    (defun UR_UVV|VaultScore:decimal ()
        @doc "Total staking weight across every participant -- the rps denominator."
    )
    (defun UR_UVV|VaultSupply:decimal ()
        @doc "Unity held by the vault and owed to participants."
    )
    (defun UR_UVV|VaultRps:decimal ()
        @doc "The running reward-per-share accumulator."
    )
    (defun UR_UVV|ZombieRewards:decimal ()
        @doc "Unity that accrued while total weight was zero, plus every grain of recycled \
            \ dust, waiting for the next participant to arrive."
    )
    (defun UR_UVV|EpochCloseRps:decimal (epoch:integer)
        @doc "The rps at which <epoch> was closed -- the ceiling for anyone who stopped \
            \ accruing in it."
    )
    (defun URC_UVV|CeilingRps:decimal (ouronet-account:string)
        @doc "The rps <ouronet-account> accrues UP TO: the live vault rps while its epoch is \
            \ current, the closed rps of its epoch once a Score ejection has moved on."
    )
    (defun UR_UVV|UserScore:decimal (ouronet-account:string)
        @doc "The participant's staking weight, as last pushed by `XB_UVV|Sync`."
    )
    (defun UR_UVV|UserLastRps:decimal (ouronet-account:string)
        @doc "The rps at which this participant was last settled."
    )
    (defun UR_UVV|UserPending:decimal (ouronet-account:string)
        @doc "Unity already settled to this participant and not yet collected."
    )
    (defun URC_UVV|ClaimableExact:decimal (ouronet-account:string)
        @doc "What the BOOKS owe, unrounded -- pending plus the accrual since last settlement. \
            \ \
            \ THE BOOKS ARE KEPT IN THIS, not in the payable figure, which is what makes the \
            \ vault exactly conserving: `unity-supply` equals the sum of this over every \
            \ participant, always."
    )
    (defun URC_UVV|Claimable:decimal (ouronet-account:string)
        @doc "What is actually PAYABLE -- the exact claim floored to Unity's 12 decimals. \
            \ \
            \ THE DIFFERENCE IS DUST, and it is not lost: on collection the books fall by the \
            \ exact figure while only the floored figure moves, and the grain between them is \
            \ swept to `zombie-rewards`, where the next injection redistributes it to everyone."
    )
    (defun UR_UnityFeeInjected:decimal ()
        @doc "Total transfer fee that has reached the vault, ever. The VOLUME PROXY. \
            \ \
            \ OBSERVABILITY, NOT ACCOUNTING -- nothing prices off it and nothing is paid from \
            \ it. The money is accounted by the vault's own supply and audited separately. \
            \ \
            \ ZERO ON EVERY CHAIN BUT THE HOME ONE, and that is correct rather than missing \
            \ data: a fee raised elsewhere is escrowed where it was raised and counted only \
            \ when it ARRIVES, carried across by a departing transfer. So the figure is \
            \ network-wide volume that has SETTLED. \
            \ \
            \ VOLUNTARY INJECTIONS ARE EXCLUDED. A donation is not volume, and counting it \
            \ would let anyone inflate the figure by injecting to themselves."
    )
    (defun URH_UVV|ScoreAudit:object ()
        @doc "A read-only reconciliation of the vault against its own invariants: weight drift \
            \ between the participants and the vault total, and books-drift between \
            \ `unity-supply` and the summed exact claims. \
            \ \
            \ HEAVY, AND NEVER ON A WRITE PATH. It iterates every participant. It exists to be \
            \ asserted against in tests and read by an operator, not to be called by code."
    )
    (defun XB_UVV|Sync:string (ouronet-account:string new-score:decimal)
        @doc "Set <ouronet-account>'s staking weight to <new-score> -- an ABSOLUTE value, not a \
            \ delta. Settles what the old weight earned first, then switches. \
            \ \
            \ ABSOLUTE BECAUSE DELTAS DRIFT. The caller already knows the account's total \
            \ weight after the stake or unstake it just performed; sending that total means a \
            \ missed call is self-correcting on the next one, while a missed delta is wrong \
            \ for ever. \
            \ \
            \ IT DOES NOT VALIDATE THE NAME AS A UNITY ACCOUNT, and must not: this ledger is \
            \ keyed by OURONET account. It DOES require the account to be an activated Ouronet \
            \ account, which only DALOS can attest."
    )
    (defun XE_UVV|LinkScore:string (score-id:string)
        @doc "Bind the vault to <score-id>. Refused unless no Score is currently linked -- \
            \ eject first, then link, so that a swap reads as the two acts it is. \
            \ \
            \ IT DOES NOT VALIDATE THE SCORE, and must not. Whether <score-id> is a real \
            \ Score, whether a staking pool employs it, and whether anything is staked in it \
            \ yet are the CALLER's conditions: UNITY cannot see AQP's tables and has no \
            \ business guessing. That is what the IMC gate is for -- the orchestrator that can \
            \ check them lives in Stage 2, where both this vault and the Score module are \
            \ visible."
    )
    (defun A_UVV|EjectScore:string ()
        @doc "Unlink the current Score and retire every participant's claim to it. \
            \ \
            \ ZEROING WITHOUT WALKING THE LIST. It closes the epoch at the current rps and \
            \ bumps the vault's epoch, which makes every outstanding participant stop accruing \
            \ at that ceiling -- the same outcome as setting a hundred weights to zero, at O(1) \
            \ instead of O(n), with no batch to run out of gas halfway through. Banked rewards \
            \ survive, and so do zombie rewards: both are owed independently of which Score was \
            \ linked when they were earned. \
            \ \
            \ UNITY ADMIN ONLY. Removing a Score is destructive and local, so it sits here; \
            \ ADDING one is an Ouronet-admin act on the Talos side, because only Stage 2 can \
            \ check the conditions that make a Score safe to link."
    )
    (defun C_UVV|Inject:string (unity-account:string amount:decimal)
        @doc "Move <amount> of Unity from <unity-account> into the vault, to be shared out \
            \ across the current participants in proportion to their weights. \
            \ \
            \ TAKES A UNITY (CHAINWEB) ACCOUNT, because the money comes from a balance. \
            \ Contrast `C_UVV|Collect`, which takes an OURONET account, because a claim belongs \
            \ to an identity. The two sides of this vault are keyed differently on purpose and \
            \ `REPL/tools/_unityaccounts.py` is fatal on a confusion between them."
    )
    (defun C_UVV|Collect:string (ouronet-account:string payment-guard:guard)
        @doc "Pay <ouronet-account> everything it is owed, to the Unity account named by its \
            \ DALOS payment key. \
            \ \
            \ <payment-guard> IS FOR CREATION, NOT FOR AUTHORISATION. A claimant whose payment \
            \ account does not exist yet must be payable -- an Ouronet identity can earn a \
            \ Unity reward long before it has ever held Unity -- so the guard is what the \
            \ account is opened with if it is absent. Authorisation is the Ouronet account's \
            \ own DALOS guard, which `UVV|COLLECT` enforces."
    )
)

;; ===== 0_Stoa/unity/0_Interfaces/03_UnityWrapV1.pact ===============
(namespace "stoa-ns")
(interface UnityWrapV1
    @doc "The peg between native Unity and its Ouronet DPTF wrapper. \
        \ \
        \ THE INVARIANT: `Unity DPTF supply == UNITY|WRAP-KONTO balance`. Every wrapped unit \
        \ is one native unit held in custody, and both of this interface's functions exist to \
        \ keep that true across an operation that changes one side. \
        \ \
        \ BOTH DIRECTIONS ARE ENTRYPOINTS, AND BOTH ARE UNTAXED. An earlier draft had only \
        \ the withdraw, reasoning that a deposit is just a transfer the user authorises. That \
        \ was wrong for this token: `transfer` applies the volumetric fee, so a deposit made \
        \ that way arrives short by exactly the fee and the peg breaks on the first wrap. \
        \ \
        \ WHY CUSTODY IS UNITY'S AND NOT THE WRAPPER'S, given that LIQUID already owns a `c:` \
        \ account backing WSTOA and UrStoa and the wrap logic is otherwise the same shape. \
        \ Because of the FEE, not the wrap. A wrapped-Unity transfer burns its volumetric fee \
        \ on the Ouronet side, and the matching native Unity must reach the Vesta Vault IN THE \
        \ SAME TRANSACTION or the peg is briefly wrong. That settlement happens in the fee \
        \ router, `TFT` -- module 09 -- while LIQUID is module 12. TFT cannot acquire \
        \ `LIQUID|NATIVE-AUTOMATIC`, cannot call LIQUID, and cannot be reordered past LIQUID's \
        \ own dependencies. The backing has to be held by something reachable from 09, and \
        \ UNITY is, because it deploys before Core. \
        \ \
        \ TWO CONSUMERS, ONE INTERFACE. `LIQUID` for the unwrap, `TFT` for the fee. They are \
        \ split across modules but not across concerns -- both are the peg -- so they share an \
        \ interface rather than getting one each."
    (defun XE_WrapDeposit:string (depositor:string amount:decimal)
        @doc "Take <amount> of native Unity from <depositor> into the backing, UNTAXED. \
            \ \
            \ IT EXISTS BECAUSE AN ORDINARY TRANSFER WOULD BREAK THE PEG. This interface's \
            \ first draft said there was no deposit function, on the reasoning that crediting \
            \ an account needs no capability so the wrapper could just transfer in. True of \
            \ crediting, false of this token: `transfer` applies the VOLUMETRIC FEE, so the \
            \ backing would receive `amount - fee` while the wrapper minted `amount`, and \
            \ every wrap would break the peg by exactly the fee it charged. \
            \ \
            \ WRAPPING IS NOT A TRANSFER BETWEEN PARTIES -- it is one holder swapping a \
            \ representation of their own Unity for another, which is why both halves of the \
            \ peg are untaxed. The wrapped token pays the fee on its OWN transfers instead. \
            \ \
            \ AUTHORISED BY THE DEPOSITOR, not the caller: the depositor's own guard is \
            \ enforced, so a wrapper cannot deposit somebody else's Unity."
    )
    (defun XE_UnwrapWithdraw:string (receiver:string receiver-guard:guard amount:decimal)
        @doc "Release <amount> of native Unity from the backing to <receiver>. \
            \ \
            \ IT DOES NOT TOUCH THE DPTF SIDE. Burning the wrapped token is the caller's job \
            \ and must happen in the SAME TRANSACTION: between the burn and this call the peg \
            \ reads over-collateralised, and an audit in that window reports a real-looking \
            \ discrepancy against a system that is fine. \
            \ \
            \ UNTAXED. A redemption is not a transfer between parties, so the volumetric fee \
            \ does not apply -- the implementation debits the konto directly rather than going \
            \ through the taxed spend path. \
            \ \
            \ <receiver-guard> IS FOR CREATION, NOT AUTHORISATION, the same shape as `XE_Mint`: \
            \ a holder who wrapped from an account since swept to zero must still redeem."
    )
    (defun XE_SettleWrappedFee:string (amount:decimal)
        @doc "Move <amount> of native Unity from the backing into the fee destination. \
            \ \
            \ THE SHAPE, AND WHY IT NEEDS NO UNWRAP. A wrapped-Unity transfer takes its fee in \
            \ the wrapped token and BURNS it, so the Ouronet-side supply falls by <amount>. The \
            \ backing is then over-collateralised by exactly that much, and this moves the \
            \ excess to where a native Unity fee already goes. Supply falls, backing falls, the \
            \ peg holds, and nothing was ever unwrapped. \
            \ \
            \ IT ROUTES THROUGH THE SAME FEE RULE AS A NATIVE TRANSFER -- the vault on the home \
            \ chain, the escrow anywhere else. One rule for where fees go, not two. \
            \ \
            \ SAME TRANSACTION AS THE BURN, ALWAYS. Apart, they are two half-correct states."
    )
)

;; ===== 0_Stoa/unity/01_UNITY.pact ==================================
(namespace "stoa-ns")
(module UNITY GOVERNANCE
    @doc "UNITY -- the staking money of StoaChain, and the Vesta Vault it funds. \
        \ \
        \ WHAT IT IS. A full STOA-shaped coin rather than a vault-internal accounting unit: \
        \ Unity has its own tables and its own transfer surface, and there is NO UR-companion \
        \ token, because its vault weight comes entirely from an external score push and never \
        \ from users staking Unity into the vault. \
        \ \
        \ WHY IT IS ITS OWN MODULE AND NOT PART OF `coin`. The root namespace is closed -- the \
        \ chain refuses to install modules there -- so the only way to sit beside `coin` was to \
        \ sit INSIDE it. That would not have removed the risk it appears to: a broken `coin` \
        \ deploy halts block production whether the vault logic is in-module or not. What it \
        \ WOULD have guaranteed is that every Unity fix becomes a `coin` redeploy across every \
        \ chain. Separate, Unity is fixable in place, atomically, without a block missed -- and \
        \ it can implement INTERFACES, so consumers bind `module{...}` and reach it by `::` \
        \ instead of hardcoding an unversioned root module for ever. \
        \ \
        \ DEPLOY POSITION: above Ouronet Stage 1, below Stage 2. It NEEDS DALOS, because \
        \ collecting resolves an Ouronet account's payment key; it must NOT know the \
        \ acquisition layer; and the acquisition layer must know IT, because a score flagged \
        \ for Unity pushes weight into the vault. \
        \ \
        \ THE COINBASE PATH IS TOTAL, AND THAT IS NOT A STYLE NOTE. There is no kill switch, by \
        \ design: a single paused block would break `unity-height = stoa-height - 1,000,000` for \
        \ ever and nothing could repair it. So every branch reachable from the mint RETURNS; \
        \ none enforces. An abort there stops the chain."
    (implements stoa-ns.StoaPolicyV1)
    (implements stoa-ns.fungible-v1)
    (implements stoa-ns.fungible-xchain-v1)
    (implements stoa-ns.stoic-fungible-v1)
    (implements stoa-ns.stoic-bulk-fungible-v2)
    (implements stoa-ns.UnityMakerV1)
    (implements stoa-ns.UnityVestaVaultV1)
    (implements stoa-ns.UnityWrapV1)
    (defconst STOA|MasterOne                        "stoa-ns.stoa_master_one")
    (defconst STOA|MasterTwo                        "stoa-ns.stoa_master_two")
    (defconst STOA|MasterThree                      "stoa-ns.stoa_master_three")
    (defconst STOA|MasterFour                       "stoa-ns.stoa_master_four")
    (defconst STOA|MasterFive                       "stoa-ns.stoa_master_five")
    (defconst STOA|MasterSix                        "stoa-ns.stoa_master_six")
    (defconst STOA|MasterSeven                      "stoa-ns.stoa_master_seven")
    (defcap GOVERNANCE ()
        (compose-capability (GOV|STOA_MASTERS))
    )
    (defcap GOV|STOA_MASTERS ()
        @event
        (compose-capability (SECURE))
        (enforce-one
            "Stoa Masters Permission not satisfied"
            [
                (enforce-guard (keyset-ref-guard STOA|MasterOne))
                (enforce-guard (keyset-ref-guard STOA|MasterTwo))
                (enforce-guard (keyset-ref-guard STOA|MasterThree))
                (enforce-guard (keyset-ref-guard STOA|MasterFour))
                (enforce-guard (keyset-ref-guard STOA|MasterFive))
                (enforce-guard (keyset-ref-guard STOA|MasterSix))
                (enforce-guard (keyset-ref-guard STOA|MasterSeven))
            ]
        )
    )
    (defun P|Info ()                                    (at 0 ["InterModulePolicies"]))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{stoa-ns.StoaPolicyV1.P|S})
    (deftable P|MT:{stoa-ns.StoaPolicyV1.P|MS})
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        @doc "The inter-module guard chain. DEFAULTS to this module's own SECURE guard, so the \
            \ reader and `P|A_AddIMP`'s seed agree about what an unregistered chain contains and \
            \ the gate answers the same before and after the first registration: satisfiable \
            \ only from inside this module. A bare `read` here would RAISE on the missing row."
        (with-default-read P|MT P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := mp}
            mp
        )
    )
    (defun P|UEV_IMC-Critical ()
        @doc "The gate on UNITY's CRITICAL surface -- today, the mint and nothing else. \
            \ \
            \ Succeeds if ANY guard in the critical chain is satisfied. Same mechanics as \
            \ `P|UEV_IMC`: satisfied from the CALL STACK rather than from a signature, because \
            \ a coinbase has no signer to offer."
        (UEV_Any (P|UR_CriticalIMP))
    )
    (defun P|UR_CriticalIMP:[guard] ()
        @doc "The critical chain. Defaults to this module's own SECURE guard so the surface is \
            \ never ungated, even before anything is registered."
        (with-default-read UNITY|CriticalIMP P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := g}
            g
        )
    )
    (defun P|A_AddCriticalIMP:string (policy-guard:guard)
        @doc "Register a guard on the CRITICAL chain. Governance only, and REFUSED once \
            \ sealed. \
            \ \
            \ Idempotent: registering a guard already present is a no-op rather than an error, \
            \ so a repeated deploy step cannot grow the chain."
        (with-capability (GOV|STOA_MASTERS)
            (if (UR_CriticalImpSealed)
                "Critical IMP chain is SEALED -- registration refused"
                (let
                    (
                        (current:[guard] (P|UR_CriticalIMP))
                    )
                    (if (contains policy-guard current)
                        "already registered"
                        (with-capability (SECURE)
                            (WW_CriticalIMP (+ current [policy-guard]))
                        )
                    )
                )
            )
        )
    )
    (defun P|UEV_IMC ()
        @doc "The gate every protected UNITY entrypoint opens with. Succeeds if ANY registered \
            \ guard is satisfied."
        (UEV_Any (P|UR_IMP))
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        @doc "Writes a NAMED policy. This touches `P|T`, not the inter-module chain, so it cannot \
            \ affect the mint -- and is therefore left live rather than latched."
        (with-capability (GOV|STOA_MASTERS)
            (write P|T policy-name {"policy" : policy-guard})
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller on the ORDINARY chain. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended twice. \
            \ \
            \ ORDINARY, MUTABLE BEHAVIOUR -- the plain OuronetPolicyV2 semantics, nothing \
            \ special. This chain gates `XB_UVV|Sync` and `XE_UVV|LinkScore`: the score pusher \
            \ and the link orchestrator, both of which may legitimately be replaced as the \
            \ Ouronet side evolves. The one guard that must never move -- `coin`'s, gating the \
            \ mint -- lives on the CRITICAL chain, which is where the one-way latch is. \
            \ Freezing this chain too would buy nothing and cost the ability to repoint either \
            \ caller, which is a live requirement rather than a hypothetical one."
        (with-capability (GOV|STOA_MASTERS)
            (with-capability (SECURE)
                (let
                    (
                        (dg:guard (create-capability-guard (SECURE)))
                    )
                    (with-default-read P|MT P|I
                        {"m-policies" : [dg]}
                        {"m-policies" := mp}
                        (WW_ImpChain
                            (if (contains policy-guard mp) mp (+ mp [policy-guard])))
                    )
                )
            )
        )
    )
    (defun P|A_RemoveIMP (policy-guard:guard)
        @doc "Removes <policy-guard> from the ORDINARY chain. Absent guard: no change, no error. \
            \ \
            \ THIS USED TO BE A NO-OP, and the reason it no longer has to be is the whole point \
            \ of the critical split. `P|UEV_IMC` is an `enforce`, so when the mint hung off \
            \ this chain, revoking `coin`'s guard aborted the mint, aborted the coinbase, and \
            \ STOPPED BLOCK PRODUCTION -- a live halt-the-chain button sitting in the admin \
            \ surface of a module whose owner ruled it has no kill switch. Neutering the \
            \ function was a poor answer twice over: it broke the interface's contract for \
            \ every ordinary caller, and `P|A_SetIMP` reopened the same door anyway. \
            \ \
            \ With the mint moved to the latched critical chain, nothing reachable from here \
            \ can stop a block, so the ordinary removal semantics are restored in full."
        (with-capability (GOV|STOA_MASTERS)
            (with-capability (SECURE)
                (WW_ImpChain (filter (!= policy-guard) (P|UR_IMP)))
            )
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        @doc "Replaces the whole ORDINARY chain with <policy-guards>. \
            \ \
            \ Mutable by design, and safe to be mutable only because the mint no longer hangs \
            \ off this chain. Before the split, a `SetIMP` with a list that merely OMITTED \
            \ `coin`'s guard halted block production -- same outcome as a revoke, one function \
            \ along -- which is why the latch could not live here. It lives on the critical \
            \ chain now, and this surface is free to behave normally."
        (with-capability (GOV|STOA_MASTERS)
            (with-capability (SECURE)
                (WW_ImpChain policy-guards)
            )
        )
    )
    (defun P|A_Define ()
        @doc "UNITY registers no outbound policies: it calls DOWN into nothing. The inbound \
            \ direction -- `coin` calling IN -- is registered by `P|A_AddCriticalIMP`, from \
            \ `coin`'s side, at deploy step 3."
        (with-capability (GOV|STOA_MASTERS)
            "UNITY defines no outbound inter-module policies"
        )
    )
    (deftable UNITY|CriticalIMP:{stoa-ns.StoaPolicyV1.P|MS})
    (defconst UNITY|ERA:integer                  524596891)
    (defconst UNITY|PURPLE:integer               637)
    (defconst UNITY|PREMINE:decimal              500000000.0)
    (defconst UNITY|ERA-EMISSION:decimal         99999500000000.0)
    (defconst UNITY|ERA-DUST:decimal             0.000262297788)
    (defconst UNITY|PEAK-BLOCK:integer           101230320)
    (defconst UNITY|PEAK-REWARD:decimal          363280.028626142501)
    (defconst UNITY|DUST-BLOCK:integer           UNITY|PEAK-BLOCK)
    (defconst UNITY|START-BR:decimal             100.0)
    (defconst UNITY|DECIMALS:integer             12)
    (defconst UNITY|BASE-AREA:decimal            0.7412804842563701273935785745772150152399)
    (defconst UNITY|BASE-HEIGHT:decimal          1.4825609685127402547871571491544300304798)
    (defconst UNITY|AREA-RATIO:decimal           0.0061411618911384368190200232738753822284)
    (defconst UNITY|SPAN:[integer]
        [1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 7 7 49 49 343 343 2401 2401 16807 16807 117649 117649 823543]
    )
    (defconst UNITY|RISE:[decimal]
        [
            909.7302802947269378763139749440449711467316
            -732.7846753997830870932228632878163206032142
            458.9111778370467284362043581893618334806483
            381.8064188746302072671293276020255040603225
            -478.9040423687162704145585733430684419287750
            60.4801406253969681955672975171257116900208
            111.8438950170378749137571471887605954622164
            432.0518773260566120066094740814362455715120
            289.7729212414708818791070741090082183417430
            269.3351469003894115627079132197617241905450
            179.7509619098377040536257598287503155662095
            280.4243040081237796219338046539550049529617
            185.2707213895297693451326061147780910517883
            561.2112652145994814286298512397167158889632
            -380.1281559433085894190653590677886632087970
            909.7302802947269378763139749440449711467316
            -732.7846753997830870932228632878163206032142
            5917.2928596054083556940882078536316603610379
            -4014.9016335240683152922078521248724195589627
            37198.2048856430754410687808469792687636179504
            -21855.5778901396713462388696420315615622832574
            226254.0537904153221449422829547556142677068050
            -116173.7254331481531458549347542063266659211998
            1329519.3004254362575553276733724410793251322750
            -587095.8581524612287431841389442411439591445350
            7496463.2163179072717599322872168256158631572487
            -2669320.3087912602321877773924951848550011661549
            39847587.8235698165290282426206927700464109712611
            -9201771.2732091287683776882355325936206595553930
            -0.0000000000000000000000000000000000009493
        ]
    )
    (defconst UNITY|PEAK-INDEX:[integer]
        [626 72 474 448 157 339 357 465 417 410 380 414 381 508 191]
    )
    (defconst UNITY|APEX:[decimal]
        [
            926.6368792463187524595525240796216190462843
            105.4057699231086897300579874010784610230189
            701.2020183770690100360160465410921409954130
            662.6469479628568631672974405231121236379504
            232.0205625953989160179068230804183311887415
            501.8312157945367224913559670069674471027087
            527.6306016695393170246836818284027860697439
            687.7274292363716880224905921225692802549456
            616.6011177979774085009296616330087159827068
            606.4519572660969937911078327593390218230244
            561.4884253300197137573712250630698284035948
            611.7684980583240922488447014510937931822604
            564.1140370136185103444657289796035928447173
            752.3218691976750999554389296178679224792362
            281.7017430571879573158485318744846501128118
        ]
    )
    (defconst UNITY|WEDGE-RISE:[decimal]
        [
            909.7302802947269378763139749440449711467316
            -732.7846753997830870932228632878163206032142
            458.9111778370467284362043581893618334806483
            381.8064188746302072671293276020255040603225
            -478.9040423687162704145585733430684419287750
            60.4801406253969681955672975171257116900208
            111.8438950170378749137571471887605954622164
            432.0518773260566120066094740814362455715120
            289.7729212414708818791070741090082183417430
            269.3351469003894115627079132197617241905450
            179.7509619098377040536257598287503155662095
            280.4243040081237796219338046539550049529617
            185.2707213895297693451326061147780910517883
            561.2112652145994814286298512397167158889632
            -380.1281559433085894190653590677886632087970
        ]
    )
    (defconst UNITY|RUNS:[[[integer]]]
        [
            [[0 1]]
            [[1 1]]
            [[15 6] [2 1]]
            [[3 1] [16 6]]
            [[17 6] [15 4] [4 1] [16 2]]
            [[15 4] [5 1] [16 2] [18 6]]
            [[19 6] [17 3] [15 1] [6 1] [16 5] [18 3]]
            [[17 4] [15 2] [7 1] [16 4] [18 2] [20 6]]
            [[21 6] [19 2] [17 1] [15 2] [8 1] [16 4] [18 5] [20 4]]
            [[19 4] [17 3] [15 2] [9 1] [16 4] [18 3] [20 2] [22 6]]
            [[23 6] [19 6] [17 2] [15 1] [10 1] [16 5] [18 4] [22 6]]
            [[21 4] [19 5] [17 4] [15 3] [11 1] [16 3] [18 2] [20 1] [22 2] [24 6]]
            [[25 5] [23 4] [21 4] [19 6] [17 2] [15 2] [12 1] [16 4] [18 4] [22 2] [24 2] [26 1]]
            [[23 5] [21 4] [19 3] [17 6] [15 2] [13 1] [16 4] [20 3] [22 2] [24 1] [26 6]]
            [[27 1] [25 2] [23 3] [21 1] [19 2] [17 1] [15 3] [14 1] [16 3] [18 5] [20 4] [22 5] [24 3] [26 4] [28 5]]
        ]
    )
    (defconst UNITY|HOME-CHAIN:string            "0")
    (defconst UNITY|ESCROW-GUARD:guard           (create-capability-guard (UNITY|ESCROW)))
    (defconst UNITY|ESCROW-POOL:string           (create-principal UNITY|ESCROW-GUARD))
    (defconst UNITY|WRAP-GUARD:guard             (create-capability-guard (UNITY|WRAP)))
    (defconst UNITY|WRAP-KONTO:string            (create-principal UNITY|WRAP-GUARD))
    (defschema UnityFeeTallySchema
        @doc "Cumulative fee value that has reached the vault, and the number of arrivals."
        fee-injected:decimal        
        fee-events:integer          
    )
    (deftable UNITY|FeeTally:{UnityFeeTallySchema})
    (defschema UnitySealSchema
        @doc "A one-way latch over the inter-module guard chain."
        sealed:bool
    )
    (deftable UNITY|SealTable:{UnitySealSchema})
    (defconst UNITY|GENESIS-STOA-HEIGHT:integer     1000000)
    (defconst UNITY|FOUNDATION:string               "stoa-foundation")
    (defschema coin-schema
        @doc "\
            \ The STOA contract token schema"
        balance:decimal
        guard:guard
    )
    (defschema crosschain-schema
        @doc "What one chain hands the next in a Unity cross-chain transfer. \
            \ \
            \ `amount` is the NET the receiver is owed -- the fee has already been subtracted \
            \ at the source, so the destination credits exactly this and computes nothing. \
            \ \
            \ `carried` is Unity destined for the VAULT, riding along to chain 0 -- this \
            \ transfer's own fee and the source chain's whole accumulated escrow, as a single \
            \ sum, because the fee is paid INTO the escrow before the escrow is drained. It is \
            \ 0.0 whenever the source is chain 0, which injects on the spot and never escrows. \
            \ \
            \ It has to ride along because a capability-guarded escrow can never send itself \
            \ anywhere: TRANSFER_XCHAIN is @managed and wants a signature no such account can \
            \ produce."
        receiver:string
        receiver-guard:guard
        amount:decimal
        source-chain:string
        carried:decimal
    )
    (deftable coin-table:{coin-schema})             
    (deftable LocalSupply:{stoa-ns.stoic-fungible-v1.LocalSupplySchema})
    (defconst COIN_CHARSET                          CHARSET_LATIN1
        "The default coin contract character set"
    )
    (defconst MINIMUM_PRECISION                     12
        "Minimum allowed precision for coin transactions"
    )
    (defconst MINIMUM_ACCOUNT_LENGTH                3
        "Minimum account length admissible for coin accounts"
    )
    (defconst MAXIMUM_ACCOUNT_LENGTH                256
        "Maximum account name length admissible for coin accounts"    
    )
    (defconst CSK                                   (CoinSupplyKey))
    (defconst STOA_PREC                             MINIMUM_PRECISION)
    (defconst MAX_BULK_BATCH                        5000
        "Maximum recipients per bulk transfer call"
    )
    (defcap SECURE ()
        true
    )
    (defcap TRANSFER_XCHAIN_RECD:bool
        (sender:string receiver:string amount:decimal source-chain:string)
        @event
        true
    )
    (defcap BULK|X>SPEND:bool ()
        @doc "Write gate for bulk coin-table updates; composed only from BULK_TRANSFER_DETAIL"
        true
    )
    (defcap UNITY|WRAP:bool ()
        @doc "Owns the wrapped-Unity backing. Same reasoning as UNITY|ESCROW: `true`-bodied, \
            \ and the protection is that only THIS module can acquire it, so no signature \
            \ reaches the backing. Do NOT export it."
        true
    )
    (defcap UNITY|ESCROW:bool ()
        @doc "Owns the per-chain fee escrow, and is the ONLY thing that can spend it. \
            \ \
            \ `true`-bodied on purpose: the protection is not in this body, it is in WHO CAN \
            \ ACQUIRE IT. A capability can only be brought into scope by code inside its own \
            \ module, so no signature, no keyset and no external module can ever satisfy the \
            \ escrow's guard -- the escrow is spendable by UNITY's own sweep path and by \
            \ nothing else in the system. Do NOT add this to the interface; exporting it would \
            \ hand every caller the drain."
        true
    )
    (defcap CREDIT (receiver:string)
        @doc "Capability for managing crediting operations"
        (compose-capability (SECURE))
        (enforce (!= receiver "") "valid receiver")
    )
    (defcap UPDATE-LOCAL-SUPPLY:bool ()
        @doc "Required for Local Supply Update"
        (compose-capability (SECURE))
        true
    )
    (defcap ROTATE (account:string)
        @doc "Autonomously managed capability for guard rotation"
        @event
        (compose-capability (SECURE))
        true
    )
    (defcap UNITY|XE>MINT:bool (account:string amount:decimal)
        @doc "Gate for the inter-module MINT. Holds every check `XE_Mint` needs, so the \
            \ defun body is writes only."
        @event
        (compose-capability (SECURE))
        (UEV_Account account)
        (UEV_Amount amount "Mint amount must be positive")
        (UEV_CoinPrecision amount)
        (compose-capability (CREDIT account))
        (compose-capability (UPDATE-LOCAL-SUPPLY))
    )
    (defcap BULK_TRANSFER_DETAIL:bool
        (sender:string receivers:[string] amounts:[decimal])
        @doc "Explorer detail + receiver/amount validations for bulk line items"
        @event
        (UEV_Account sender)
        (UEV_BulkListShape receivers amounts)
        (UEV_BulkUniqueReceivers receivers)
        (UEV_BulkReceiversNotSender sender receivers)
        (UEV_BulkValidateReceivers receivers)
        (UEV_SufficientBalance sender (UEV_BulkFoldAmounts amounts))
        (compose-capability (BULK|X>SPEND))
    )
    (defcap BULK_TRANSFER_DETAIL_ANEW:bool
        (sender:string receivers:[string] receiver-guards:[guard] amounts:[decimal])
        @doc "Bulk anew detail gate: guard list shape then compose line-item detail"
        @event
        (enforce
            (= (length receivers) (length receiver-guards))
            "Receivers and receiver-guards length mismatch"
        )
        (compose-capability (BULK_TRANSFER_DETAIL sender receivers amounts))
    )
    (defcap BULK_TRANSFER_DETAIL_HYBRID:bool
        (sender:string receivers:[[string]] receiver-guards:[guard] amounts:[[decimal]])
        @doc "Hybrid bulk detail: [[existing][anew]] receivers and amounts; guards for anew partition only"
        @event
        (let
            (
                (l1:integer (length receivers))
                (l2:integer (length amounts))
            )
            (enforce (= l1 2) "Hybrid bulk receivers must be [[existing][anew]]")
            (enforce (= l2 2) "Hybrid bulk amounts must be [[existing][anew]]")
            (let
                (
                    (existing-rcv:[string] (at 0 receivers))
                    (anew-rcv:[string] (at 1 receivers))
                    (existing-amt:[decimal] (at 0 amounts))
                    (anew-amt:[decimal] (at 1 amounts))
                    (l3:integer (length existing-rcv))
                    (l4:integer (length existing-amt))
                    (l5:integer (length anew-rcv))
                    (l6:integer (length anew-amt))
                    (l7:integer (length receiver-guards))
                    (all-rcv:[string] (+ existing-rcv anew-rcv))
                    (all-amt:[decimal] (+ existing-amt anew-amt))
                    (total-rcv:integer (+ l3 l5))
                    (are-equal-l3l4:bool (= l3 l4))
                    (are-equal-l5l6:bool (= l5 l6))
                    (iz-l3:bool (>= l3 1))
                    (iz-l5:bool (>= l5 1))
                    (iz-l5l7:bool (= l5 l7))
                    (iz-batch:bool (<= total-rcv MAX_BULK_BATCH))
                    (iz-hybrid:bool
                        (fold (and) true
                            [
                                are-equal-l3l4
                                are-equal-l5l6
                                iz-l5l7
                                iz-l3
                                iz-l5
                                iz-batch
                            ]
                        )
                    )
                )
                (enforce iz-hybrid "Hybrid bulk receivers and amounts shape violation")
                (UEV_Account sender)
                (UEV_BulkListShape all-rcv all-amt)
                (UEV_BulkUniqueReceivers all-rcv)
                (UEV_BulkReceiversNotSender sender all-rcv)
                (UEV_BulkValidateReceivers all-rcv)
                (UEV_SufficientBalance sender (UEV_BulkFoldAmounts all-amt))
                (compose-capability (BULK|X>SPEND))
            )
        )
    )
    (defcap TRANSMIT:bool (sender:string receiver:string amount:decimal)
        @doc "Similar to TRANSFER, but unmanaged"
        @event
        (compose-capability (X_TRANSFER sender receiver amount))
    )
    (defcap TRANSFER:bool (sender:string receiver:string amount:decimal)
        @doc "TRANSFER Capability"
        @managed amount TRANSFER-mgr
        (compose-capability (X_TRANSFER sender receiver amount))
    )
    (defcap X_TRANSFER:bool (sender:string receiver:string amount:decimal)
        (compose-capability (SECURE))
        (UEV_Account sender)
        (UEV_Account receiver)
        (UEV_SenderWithReceiver sender receiver)
        (UEV_Amount amount "Transfer requires a positive amount")
        (UEV_CoinPrecision amount)
        (compose-capability (DEBIT sender))
        (compose-capability (CREDIT receiver))
    )
    (defcap TRANSFER_XCHAIN:bool (sender:string receiver:string amount:decimal target-chain:string)
        @doc "TRANSFER_XCHAIN Capability"
        @managed amount TRANSFER_XCHAIN-mgr
        (compose-capability (SECURE))
        (UEV_Account sender)
        (UEV_Account receiver)
        (UEV_Amount amount "Transfer-Across requires a positive amount")
        (UEV_CoinPrecision amount)
        (UEV_AcrossChainID target-chain)
        (compose-capability (DEBIT sender))
        (compose-capability (UPDATE-LOCAL-SUPPLY))
    )
    (defcap TRANSMIT_BULK:bool (sender:string total:decimal)
        @doc "Unmanaged bulk transfer capability"
        @event
        (compose-capability (SECURE))
        (UEV_Account sender)
        (UEV_Amount total "Bulk total must be positive")
        (compose-capability (DEBIT sender))
    )
    (defcap TRANSFER_BULK:bool (sender:string total:decimal)
        @doc "Managed capability authorizing aggregate bulk spend from <sender>"
        @managed total TRANSFER_BULK-mgr
        (compose-capability (SECURE))
        (UEV_Account sender)
        (UEV_Amount total "Bulk total must be positive")
        (compose-capability (DEBIT sender))
    )
    (defcap DEBIT (sender:string)
        @doc "Capability for managing debiting operations"
        (compose-capability (SECURE))
        (enforce-guard (UR_Guard sender))
        (enforce (!= sender "") "valid sender")
    )
    (defun X_UpdateLocalSupply (amount:decimal direction:bool)
        (require-capability (UPDATE-LOCAL-SUPPLY))
        (UEV_CoinPrecision amount)
        (let
            (
                (current-supply:decimal (UR_LocalCoinSupply))
                (updated-supply:decimal
                    (if direction
                        (+ current-supply amount)
                        (- current-supply amount)
                    )
                )
            )
            (WW_LocalSupply updated-supply)
        )
    )
    (defun precision:integer ()
        @doc "Returns the Minimum Precision"
        MINIMUM_PRECISION
    )
    (defun CoinSupplyKey ()
        stoa-ns.stoic-fungible-v1.CSK
    )
    (defun TRANSFER-mgr:decimal (managed:decimal requested:decimal)
        (let
            (
                (newbal:decimal (- managed requested))
            )
            (enforce 
                (>= newbal 0.0)
                (format "STOA TRANSFER exceeded for balance {}" [managed])
            )
            newbal
        )
    )
    (defun TRANSFER_XCHAIN-mgr:decimal (managed:decimal requested:decimal)
        (enforce 
            (>= managed requested)
            (format "STOA TRANSFER_XCHAIN exceeded for balance {}" [managed])
        )
        0.0
    )
    (defun TRANSFER_BULK-mgr:decimal (managed:decimal requested:decimal)
        (enforce
            (<= requested managed)
            (format "bulk total {} exceeds authorized {}" [requested managed])
        )
        (- managed requested)
    )
    (defun get-balance:decimal (account:string)
        @doc "Gets the balance of a Stoa Account"
        (with-read coin-table account
            { "balance" := balance }
            balance
        )
    )
    (defun details:object{stoa-ns.fungible-v1.account-details} (account:string)
        @doc "Gets full details of a Stoa Account"
        (with-read coin-table account
            {"balance"  := bal
            ,"guard"    := g}
            (UDC_AccountDetails account bal g)
        )
    )
    (defun enforce-unit:bool (amount:decimal)
        @doc "Enforce minimum precision allowed for coin transactions"
        (enforce
            (= 
                (floor amount STOA_PREC)
                amount
            )
            (format 
                "Amount {} violates Stoa Precision of {}" 
                [amount STOA_PREC]
            )
        )
    )
    (defun create-account:string (account:string guard:guard)
        @doc "<C_CreateAccount>: Creates a new Stoa Account"
        (UEV_Account account)
        (UEV_Reserved account guard)
        (with-capability (SECURE)
            (WI_CoinTable account (UDC_AccountData 0.0 guard))
        )
    )
    (defun rotate:string (account:string new-guard:guard)
        @doc "<C_RotateAccount>: Rotates the guard of an existing Stoa Account"
        (with-capability (ROTATE account)
            (UEV_Rotate account new-guard)
            (WU_CoinTable|Guard account new-guard)
        )
    )
    (defun transfer:string (sender:string receiver:string amount:decimal)
        @doc "<C_Transfer>: Transfers <amount> from <sender> to <receiver>"
        (with-capability (TRANSFER sender receiver amount)
            (XI_UnitySpend sender receiver (UR_Guard receiver) amount)
        )
    )
    (defun transfer-create:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        @doc "<C_TransferAnew>: Transfers <amount> from <sender> to <receiver> \
            \ when <receiver> doesnt exist; It is being created with the <receiver-guard>"
        (with-capability (TRANSFER sender receiver amount)
            (XI_UnitySpend sender receiver receiver-guard amount)
        )
    )
    (defpact transfer-crosschain:string 
        (sender:string receiver:string receiver-guard:guard target-chain:string amount:decimal)
        @doc "Move Unity to another chain, taxed -- the DIRECT route, for a transfer with chain \
            \ 0 at one end. \
            \ \
            \   0 -> n   the vault is on the source chain: the fee is injected on the spot and \
            \            nothing travels. \
            \   n -> 0   the fee is paid into the source chain's escrow, the WHOLE escrow is \
            \            drained, and it rides to chain 0 to be injected on arrival. \
            \ \
            \ m -> n IS REFUSED HERE and belongs to `C_TransferAcrossRouted`, which goes via \
            \ chain 0 in THREE steps. The reason is the escrow, not the fee: a fee taken on m \
            \ could perfectly well sit in m's escrow, but then m's escrow would only ever be \
            \ emptied by traffic that happened to be aimed at chain 0, and a chain whose \
            \ transfers all went to other non-zero chains would accumulate for ever with \
            \ nothing in the protocol coming for it. Routing through 0 makes clearing the \
            \ escrow a property of LEAVING a chain rather than of arriving at one. \
            \ \
            \ A defpact's step count is LEXICAL, so the two routes cannot share one defpact; \
            \ they share `XI_UnityDepart` instead, which is where the rule actually lives."
        (step
            (with-capability (TRANSFER_XCHAIN sender receiver amount target-chain)
                (enforce
                    (or (UC_UnityIzHomeChain (at "chain-id" (chain-data)))
                        (UC_UnityIzHomeChain target-chain))
                    "Neither end is chain 0 -- use C_TransferAcrossRouted (3-step, via chain 0)"
                )
                (let
                    (
                        (fee:decimal (UC_UnityTransferFee sender receiver amount))
                        (here:string (at "chain-id" (chain-data)))
                    )
                    (emit-event (TRANSFER sender "" amount))
                    (let
                        (
                            (carried:decimal (XI_UnityDepart sender receiver amount))
                        )
                        (X_UpdateLocalSupply (+ (- amount fee) carried) false)
                        (yield
                            (UDC_AcrossData receiver receiver-guard (- amount fee) here carried)
                            target-chain
                        )
                        (format "{} Unity departed chain {}, {} carried to the vault"
                                [(- amount fee) here carried])
                    )
                )
            )
        )
        (step
            (resume
                {"receiver"         := receiver
                ,"receiver-guard"   := receiver-guard
                ,"amount"           := amount
                ,"source-chain"     := source-chain
                ,"carried"          := carried}
                (emit-event (TRANSFER "" receiver amount))
                (emit-event (TRANSFER_XCHAIN_RECD "" receiver amount source-chain))
                (with-capability (CREDIT receiver)
                    (XI_Credit receiver receiver-guard amount)
                )
                (with-capability (UPDATE-LOCAL-SUPPLY)
                    (X_UpdateLocalSupply (+ amount carried) true)
                    (if (> carried 0.0) (XI_UVV|Receive carried true) "nothing carried")
                )
                (format "{} Unity received, {} injected" [amount carried])
            )
        )
    )
    (defpact transfer-crosschain-routed:string
        (sender:string receiver:string receiver-guard:guard target-chain:string amount:decimal)
        @doc "Move Unity from one non-zero chain to another, VIA CHAIN 0, in three steps. \
            \ \
            \   step 0 @ m   debit, pay the fee into m's escrow, drain the WHOLE escrow, and \
            \                send it with the transfer. \
            \   step 1 @ 0   inject everything carried into the vault, and pass the receiver's \
            \                net onward. \
            \   step 2 @ n   credit the receiver. \
            \ \
            \ WHY THE MIDDLE HOP EXISTS. Not to make the fee collectable -- m's escrow could \
            \ hold it -- but to make it COLLECTED. Chain 0 is the only place an injection can \
            \ happen, and an escrow cannot travel on its own, so a route that never touches \
            \ chain 0 leaves m's balance to grow without bound. Sending m -> n through 0 makes \
            \ emptying the origin a property of every departure. \
            \ \
            \ THE FEE IS TAKEN ONCE, at the only hop that can inject it. Splitting this into \
            \ two ordinary transfers would make the second leg indistinguishable from a plain \
            \ 0 -> n, so either everyone dodges the fee by claiming to be a second leg or \
            \ routed transfers pay twice. Inside one defpact there is no second transfer to \
            \ exempt. \
            \ \
            \ Two cross-chain yields, each provenance-bound: a step cannot be landed on a \
            \ chain its predecessor did not name."
        (step
            (with-capability (TRANSFER_XCHAIN sender receiver amount UNITY|HOME-CHAIN)
                (enforce
                    (not (UC_UnityIzHomeChain (at "chain-id" (chain-data))))
                    "Leaving chain 0 -- use transfer-crosschain, the direct 2-step route"
                )
                (enforce
                    (not (UC_UnityIzHomeChain target-chain))
                    "Arriving at chain 0 -- use transfer-crosschain, the direct 2-step route"
                )
                (UEV_AcrossChainID target-chain)
                (let
                    (
                        (fee:decimal (UC_UnityTransferFee sender receiver amount))
                        (here:string (at "chain-id" (chain-data)))
                    )
                    (emit-event (TRANSFER sender "" amount))
                    (let
                        (
                            (carried:decimal (XI_UnityDepart sender receiver amount))
                        )
                        (X_UpdateLocalSupply (+ (- amount fee) carried) false)
                        (yield
                            (UDC_AcrossData receiver receiver-guard (- amount fee) here carried)
                            UNITY|HOME-CHAIN
                        )
                        (format "{} Unity departed chain {} for chain 0, {} carried"
                                [(- amount fee) here carried])
                    )
                )
            )
        )
        (step
            (resume
                {"receiver"         := receiver
                ,"receiver-guard"   := receiver-guard
                ,"amount"           := amount
                ,"source-chain"     := source-chain
                ,"carried"          := carried}
                (with-capability (UPDATE-LOCAL-SUPPLY)
                    (X_UpdateLocalSupply carried true)
                    (if (> carried 0.0) (XI_UVV|Receive carried true) "nothing carried")
                )
                (yield
                    (UDC_AcrossData receiver receiver-guard amount source-chain 0.0)
                    target-chain
                )
                (format "{} injected at chain 0, {} forwarded to chain {}"
                        [carried amount target-chain])
            )
        )
        (step
            (resume
                {"receiver"         := receiver
                ,"receiver-guard"   := receiver-guard
                ,"amount"           := amount
                ,"source-chain"     := source-chain}
                (emit-event (TRANSFER "" receiver amount))
                (emit-event (TRANSFER_XCHAIN_RECD "" receiver amount source-chain))
                (with-capability (CREDIT receiver)
                    (XI_Credit receiver receiver-guard amount)
                )
                (with-capability (UPDATE-LOCAL-SUPPLY)
                    (X_UpdateLocalSupply amount true)
                )
                (format "{} Unity received via chain 0 from chain {}" [amount source-chain])
            )
        )
    )
    (defun UDC_AccountDetails:object{stoa-ns.fungible-v1.account-details}
        (a:string b:decimal c:guard)
        {"account"          : a
        ,"balance"          : b
        ,"guard"            : c}
    )
    (defun UDC_AccountData:object{coin-schema} 
        (a:decimal b:guard)
        {"balance"          : a
        ,"guard"            : b}
    )
    (defun UDC_AcrossData:object{crosschain-schema}
        (a:string b:guard c:decimal d:string e:decimal)
        {"receiver"         : a
        ,"receiver-guard"   : b
        ,"amount"           : c
        ,"source-chain"     : d
        ,"carried"          : e}
    )
    (defun UC_Try:bool (g:guard)
        @doc "Was <g> satisfiable? A try-wrapper, so a failing guard yields `false` instead of \
            \ aborting the transaction. Helper for `UEV_Any`. \
            \ \
            \ LOCALISED FROM `ouronet-ns.U|G`, 2026-11-22, and the reason is deployment reach \
            \ rather than taste. UNITY is deployed on all ten StoaChain chains; `U|G` is an \
            \ Ouronet utility that exists on chain 0 alone, and Pact resolves a module name at \
            \ COMPILE time -- so naming it made UNITY undeployable off chain 0, with no \
            \ chain-guard able to help. These eight lines are the entire dependency, which is \
            \ why copying beat shipping `OuronetGuardsV2` to nine chains."
        (try false (enforce-guard g))
    )
    (defun UCx_UnityRunStep:object (acc:object run:[integer])
        @doc "ONE [child count] run of one camel grade. Either the segment falls inside this run \
            \ -- in which case we descend into <child> and stop -- or it does not, and we step \
            \ over the whole run, carrying its height."
        (if (at "found" acc)
            acc
            (let
                (
                    (child:integer  (at 0 run))
                    (count:integer  (at 1 run))
                    (cspan:integer  (at child UNITY|SPAN))
                    (span:integer   (* cspan count))
                    (seg:integer    (at "seg" acc))
                    (h:decimal      (at "height" acc))
                )
                (if (< seg span)
                    { "seg"    : (mod seg cspan)
                    , "height" : (+ h (* (/ seg cspan) (at child UNITY|RISE)))
                    , "node"   : child
                    , "found"  : true }
                    { "seg"    : (- seg span)
                    , "height" : (+ h (* count (at child UNITY|RISE)))
                    , "node"   : (at "node" acc)
                    , "found"  : false }
                )
            )
        )
    )
    (defun UCx_UnityLevel:object (acc:object ignored:integer)
        @doc "ONE level of the descent. A wedge (node < 15) is terminal and passes through."
        (let
            (
                (node:integer (at "node" acc))
            )
            (if (< node 15)
                acc
                (fold UCx_UnityRunStep
                    { "seg": (at "seg" acc), "height": (at "height" acc)
                    , "node": node, "found": false }
                    (at (- node 15) UNITY|RUNS)
                )
            )
        )
    )
    (defun UC_UnityLocate:object (segment:integer)
        @doc "Which wedge covers this Purple interval, and how high the curve already stands when \
            \ it begins. At most NINE levels, each a scan of a fixed table of at most fifteen \
            \ runs -- constant time, no recursion, no iteration over data."
        (fold UCx_UnityLevel
            { "seg": segment, "height": 0.0, "node": 29, "found": false }
            [0 1 2 3 4 5 6 7 8]
        )
    )
    (defun UC_UnityWedgeValue:decimal (wedge:integer pos:integer)
        @doc "Value of <wedge> at <pos> in 0..636. Three branches: the rising side, the apex, and \
            \ the falling side."
        (let
            (
                (c:integer (at wedge UNITY|PEAK-INDEX))
                (d:decimal (at wedge UNITY|WEDGE-RISE))
            )
            (cond
                ((< pos (- c 1)) (+ UNITY|BASE-AREA (* pos UNITY|BASE-HEIGHT)))
                ((= pos (- c 1)) (at wedge UNITY|APEX))
                (+ UNITY|BASE-AREA (+ d (* (- 636 pos) UNITY|BASE-HEIGHT)))
            )
        )
    )
    (defun UC_UnityGeometricHeight:decimal (block:integer)
        @doc "The curve's height at <block> (1-based). ZERO outside the Era -- a RETURN, never an \
            \ enforce: this runs on the coinbase path and an abort there stops block production."
        (if (or (< block 1) (> block UNITY|ERA))
            0.0
            (let
                (
                    (b:integer (- block 1))
                )
                (let
                    (
                        (loc:object (UC_UnityLocate (/ b UNITY|PURPLE)))
                    )
                    (+ (at "height" loc)
                       (UC_UnityWedgeValue (at "node" loc) (mod b UNITY|PURPLE)))
                )
            )
        )
    )
    (defun UC_UnityEraIndex:integer (block:integer)
        @doc "The block's position INSIDE its Era, in 1..ERA. \
            \ \
            \ THE CURVE REPEATS. A direct transcription of the reference returns a flat \
            \ height of zero past the Era, because the reference never had to model a second \
            \ one, and would therefore pay a bare 100 for ever after the first Era closes. \
            \ This does not: \
            \ every Era runs the same camel again, so cumulative supply is N x 10^14 after Era N \
            \ (Era 2 tops at 200 trillion). \
            \ \
            \ Below Unity block 1 this returns a non-positive number and the caller pays zero; \
            \ it does NOT enforce, because this is on the coinbase path."
        (if (< block 1)
            block
            (+ 1 (mod (- block 1) UNITY|ERA))
        )
    )
    (defun UC_UnityIzEraEnd:bool (block:integer)
        @doc "Is <block> the LAST block of an Era? That block mints the next Era's 500,000,000 \
            \ seed ON TOP of its ordinary emission, following the ordinary split -- each Era \
            \ hands the next one its premine. Era 1's seed is the genesis \
            \ mint instead, which is a one-shot to the foundation account and not this."
        (and (> block 0) (= 0 (mod block UNITY|ERA)))
    )
    (defun UC_UnityEmission:decimal (block:integer)
        @doc "Unity issued by the network in the round at <block>, floored to UNITY|DECIMALS. \
            \ Repeats every Era. EXCLUDES the Era-boundary seed -- that is UC_UnityEraBonus. \
            \ \
            \ TOTAL by construction: every branch RETURNS, none enforces. With no kill switch, \
            \ an abort here stops block production."
        (if (< block 1)
            0.0
            (floor (+ UNITY|START-BR
                      (* UNITY|AREA-RATIO (UC_UnityGeometricHeight (UC_UnityEraIndex block))))
                   UNITY|DECIMALS)
        )
    )
    (defun UC_UnityEraDust:decimal (block:integer)
        @doc "The Era's accumulated rounding residue, paid by its LAST block, or zero. \
            \ \
            \ WHY IT EXISTS. Every block floors to 12 decimals and a sum of floors is not the \
            \ floor of a sum, so the curve lands 0.000262297788 SHORT of ERA-EMISSION across \
            \ 524,596,891 blocks. Measured EXHAUSTIVELY -- every block of a full Era summed, not \
            \ sampled. Paying it makes each Era total EXACTLY 99,999,500,000,000, and with the \
            \ seed exactly 10^14, for ever. \
            \ \
            \ PAID AT THE TIP, because the tip is the only block whose VALUE is unique. The \
            \ camel is symmetric at its tails -- block 1 and block 524,596,891 both pay \
            \ 100.004552323460 -- so a residue on the Era's last block would be \
            \ indistinguishable from the curve itself. At the peak it is self-evident."
        (if (and (> block 0) (= UNITY|DUST-BLOCK (UC_UnityEraIndex block)))
            UNITY|ERA-DUST
            0.0
        )
    )
    (defun UC_UnityIzEraSeed:bool (block:integer)
        @doc "Is <block> the one that mints an Era's 500,000,000 premine? \
            \ \
            \ TRUE at Unity block 0 -- Era 1's premine, the genesis supply -- and at the FIRST \
            \ block of every later Era. One rule, two readings of the same event: each Era is \
            \ seeded at its own start, and Era 1's start is block 0."
        (or (= block 0)
            (and (> block UNITY|ERA) (= 1 (UC_UnityEraIndex block)))
        )
    )
    (defun UC_UnityPremine:decimal (block:integer)
        @doc "The 500,000,000 that seeds an Era, or zero. \
            \ \
            \ IT GOES WHOLE TO THE FOUNDATION AND NEVER INTO THE SPLIT. Paying it as ordinary \
            \ emission would hand one lucky miner a tenth of it and whoever happened to be \
            \ staked the rest -- a lottery, not an emission. It funds the Era; it is not mined. \
            \ \
            \ This was two functions while genesis went to the foundation and later seeds were \
            \ split. With both now routed the same way they are the same event, and one reader \
            \ says so."
        (if (UC_UnityIzEraSeed block) UNITY|PREMINE 0.0)
    )
    (defun UC_UnityBlockTotal:decimal (block:integer)
        @doc "Everything minted at <block>: the curve, plus the Era's rounding residue at the \
            \ TIP, plus an Era's 500,000,000 seed at its START, plus the genesis 500,000,000 at \
            \ block 0. Four separate readers so none can hide inside another's total."
        (fold (+) 0.0
            [ (UC_UnityEmission block)
              (UC_UnityEraDust block)
              (UC_UnityPremine block) ]
        )
    )
    (defun UC_UnityIzHomeChain:bool (chain:string)
        @doc "Is <chain> the chain the Vesta Vault lives on? Decides whether a fee can be \
            \ injected where it was taken or has to wait in escrow."
        (= chain UNITY|HOME-CHAIN)
    )
    (defun UC_UnityTransferFee:decimal (sender:string receiver:string amount:decimal)
        @doc "THE FEE ON ONE MOVEMENT. This is the ONLY place the rate is decided; every route \
            \ -- local, cross-chain, and every bulk leg -- asks this and nothing else, so the \
            \ policy cannot disagree with itself across six call sites. \
            \ \
            \ MOVING YOUR OWN MONEY IS NOT A TRANSFER AND IS NOT TAXED. When sender and \
            \ receiver are the same account the fee is zero. This matters on exactly one path: \
            \ a cross-chain hop to the same address, which is how a holder relocates their own \
            \ balance between chains. There is no counterparty, nothing changes hands, and \
            \ charging for it would tax a holder for where they keep their coins. \
            \ \
            \ IT CANNOT ARISE ANYWHERE ELSE, which is why the test lives here rather than in \
            \ each route. A local transfer to self is already refused by \
            \ `UEV_SenderWithReceiver` inside `X_TRANSFER`, and a bulk leg to self by \
            \ `UEV_BulkReceiversNotSender`. Only `TRANSFER_XCHAIN` permits it -- deliberately, \
            \ because same-address relocation is the normal reason to move across chains. \
            \ \
            \ Otherwise the rate is the Volumetric Transaction Tax, the same logic Ouronet's \
            \ DPTF charges, so native Unity and wrapped Unity are taxed identically. BELOW 10 \
            \ UNITS IT IS ZERO by the VTT's construction -- see `UC_UnityVolumetricTax` -- so \
            \ callers must treat a zero fee as ordinary rather than exceptional."
        (if (= sender receiver)
            0.0
            (UC_UnityVolumetricTax amount)
        )
    )
    (defun UCx_UnityVolumetricPermile:decimal (unit:integer)
        @doc "The per-mille weight of ONE decimal position of the amount. Auxiliary to \
            \ `UC_UnityVolumetricTax`; see there for what the weights mean. \
            \ \
            \ `unit` is the digit's position, 0 = units. The weight is built from the repunit of \
            \ sevens of that length -- 7, 77, 777 -- as `10^unit * log_(7..7)(10^unit) / 1000`. \
            \ Position 0 weighs ZERO, which is the whole of the warning on the function below."
        (let
            (
                (base:decimal
                    (if (= unit 0) 0.0 (dec (str-to-int 10 (concat (make-list unit "7"))))))
                (number:decimal (dec (^ 10 unit)))
                (logarithm:decimal (floor (log base number) UNITY|DECIMALS))
            )
            (floor (* number (/ logarithm 1000.0)) UNITY|DECIMALS)
        )
    )
    (defun UC_UnityVolumetricTax:decimal (amount:decimal)
        @doc "The Volumetric Transaction Tax on <amount> -- PORTED from Ouronet's \
            \ `U|DPTF.UC_VolumetricTax`, not re-derived, and pinned against it as an oracle in \
            \ `unity-harness.repl`. \
            \ \
            \ HOW IT WORKS. The amount's INTEGER part is read digit by digit, each digit \
            \ weighted by its position, and the weighted digits summed. The result is a little \
            \ over 1 per mille and very slowly regressive -- 0.1183% at 10, 0.1060% at 100, \
            \ 0.1019% at 1,000,000. \
            \ \
            \ WARNING -- IT IS ZERO BELOW 10, AND THAT IS NOT A ROUNDING ARTEFACT. The units \
            \ digit carries weight zero, so every amount under 10 is taxed EXACTLY NOTHING, and \
            \ any sum can be decomposed into sub-10 pieces. Ported as-is so that UNITY and \
            \ Ouronet agree digit for digit; whether a native coin SHOULD charge this is a \
            \ policy question answered in `URC_UnityTransferFee`, not here."
        (let
            (
                (digits:[decimal]
                    (map (lambda (x:string) (dec (str-to-int 10 x)))
                         (reverse (str-to-list (int-to-str 10 (floor amount))))))
                (weights:[decimal]
                    (map (lambda (u:integer) (UCx_UnityVolumetricPermile u))
                         (enumerate 0 (- (length digits) 1))))
            )
            (floor (fold (+) 0.0 (zip (*) digits weights)) UNITY|DECIMALS)
        )
    )
    (defun UC_UnityIndex:integer (stoa-height:integer)
        @doc "Unity block 1 IS Stoa block 1,000,001. The identity this preserves \
            \ -- `unity-height = stoa-height - 1,000,000` -- is the whole reason there is no kill \
            \ switch: it must be DERIVABLE, never recorded, so a Unity-mode explorer can compute \
            \ it rather than trust a ledger."
        (- stoa-height UNITY|GENESIS-STOA-HEIGHT)
    )
    (defun UC_CheckReserved:string (account:string)
        @doc "Checks <account> for reserved name and returns type if found or empty string. \
            \ Reserved names start with a single char and colon, e.g. 'c:foo', which would return 'c' as type."
        (let
            (
                (pfx:string (take 2 account))
            )
            (if (= ":" (take -1 pfx))
                (take 1 pfx)
                ""
            )
        )
    )
    (defun UC_UnityBulkFees:[decimal] (amounts:[decimal])
        @doc "The fee on each leg of a bulk transfer, in order. \
            \ \
            \ PER LEG, NOT ON THE TOTAL, matching how Ouronet's `UC_BulkFees` folds DPTF's \
            \ per-transfer fee across a bulk. The consequence is worth stating plainly: \
            \ because the VTT is zero below 10 units, a bulk of many small legs is taxed \
            \ nothing at all even when the legs sum to a large amount."
        (map (lambda (a:decimal) (UC_UnityVolumetricTax a)) amounts)
    )
    (defun UC_UnityNetAmounts:[decimal] (amounts:[decimal])
        @doc "Each bulk leg's amount less its own fee -- what the receivers actually get."
        (zip (-) amounts (UC_UnityBulkFees amounts))
    )
    (defun UR_CriticalImpSealed:bool ()
        @doc "Is the CRITICAL inter-module chain latched shut? Once true, for ever. \
            \ \
            \ THE LATCH EXISTS BECAUSE THERE IS NO KILL SWITCH. `P|UEV_IMC-Critical` is an \
            \ `enforce` on the coinbase path: if `coin`'s guard ever left the critical chain, \
            \ the mint aborts, `coinbase` aborts, and block production stops. So once the \
            \ wiring is confirmed the chain is frozen and `P|A_AddCriticalIMP` refuses -- and \
            \ there is deliberately no set-whole-chain or remove on this surface at all, \
            \ because an omitting `set` revokes just as effectively as a `remove`. \
            \ \
            \ IT COVERS THIS CHAIN ONLY. The ordinary `P|` chain stays mutable, so the score \
            \ pusher and the link orchestrator can still be repointed after sealing. A single \
            \ latched chain would have forced a choice between protecting the mint and ever \
            \ linking a Score -- and sealing before Stage 2 existed would have made the vault \
            \ permanently unlinkable with no recovery of any kind. \
            \ \
            \ DEFAULTS TO FALSE, which is what makes the staged deploy possible: the early \
            \ steps run with the latch OPEN, so `coin`'s guard can be registered at all. \
            \ \
            \ A READ, NEVER A WRITE, ON THE COINBASE PATH. Sealing is an explicit admin act \
            \ (`A_SealImp`), not a side effect of the first mint -- a latch that wrote on first \
            \ use would put a table write on the one path that must never fail."
        (with-default-read UNITY|SealTable P|I
            {"sealed" : false} {"sealed" := s} s)
    )
    (defun URC_Emissions:object{stoa-ns.UnityMakerV1.UnityEmissionSchema} (stoa-height:integer)
        @doc "The emission record for the Stoa block <stoa-height>. Takes the STOA height, not a \
            \ Unity index, because that is what a coinbase has in hand. \
            \ \
            \ THE SPLIT IS MEASURED ONCE AND DIFFERENCED, never multiplied twice. 10% is taken, \
            \ divided by the chain count, and floored to 12 decimals to give what one chain \
            \ pays its producer. The stake share is then the REMAINDER: \
            \ \
            \     chain-emission = floor(block-emission x 0.10 / chains, 12) \
            \     stake-emission = block-emission - (chain-emission x chains) \
            \ \
            \ so `chain x chains + stake + foundation = block-emission` EXACTLY, by \
            \ construction rather than by luck. Round both sides independently and they miss by \
            \ dust on every block for ever, with no kill switch to stop it -- Unity carries 12 \
            \ decimals while the curve runs deeper, and the 0.10/0.90 split adds places again. \
            \ Any residue lands on the STAKE side, which is the side nobody can game. \
            \ \
            \ <chains> is recorded in the output rather than assumed, because it is read at \
            \ computation time and a reader three years later should not have to guess what it \
            \ was then. \
            \ \
            \ TOTAL: every branch returns. Division is by `(length coin.VALID_CHAIN_IDS)`, a non-empty \
            \ constant, so it cannot divide by zero."
        (let
            (
                (uh:integer     (UC_UnityIndex stoa-height))
                (chains:integer (length coin.VALID_CHAIN_IDS))
            )
            (let
                (
                    (total:decimal      (UC_UnityBlockTotal uh))
                    (foundation:decimal (UC_UnityPremine uh))
                )
                (let
                    (
                        (splittable:decimal (- total foundation))
                    )
                    (let
                        (
                            (per-chain:decimal
                                (floor (/ (* splittable 0.10) chains) UNITY|DECIMALS))
                        )
                        { "unity-block-height"  : uh
                        , "block-emission"      : total
                        , "stake-emission"      : (- splittable (* per-chain chains))
                        , "chains"              : chains
                        , "chain-emission"      : per-chain
                        , "foundation-emission" : foundation }
                    )
                )
            )
        )
    )
    (defun UR_Precision:integer ()
        @doc "Returns the precision of the Stoa Coin"
        (precision)
    )
    (defun UR_Details:object{stoa-ns.fungible-v1.account-details} (account:string)
        (details account)
    )
    (defun UR_Balance:decimal (account:string)
        (get-balance account)
    )
    (defun URH_UnitySupplyAudit:object ()
        @doc "THE CONSERVATION CHECK: does the ledger's own supply figure match the money that \
            \ actually exists in accounts on this chain? \
            \ \
            \ `local-circulating` is maintained by hand at every mint, burn and cross-chain \
            \ hop, while the balances are maintained by the writers. Those are two independent \
            \ records of the same quantity, and the ONLY way to know they still agree is to \
            \ add the balances up and look. Nothing else in the module compares them. \
            \ \
            \ `unbacked` is the number that matters. It is ledger minus balances, and it must \
            \ be ZERO. Anything else means Unity was conjured or destroyed without the supply \
            \ figure following -- for example a fee debited from a sender and injected into \
            \ the vault's ACCOUNTING without ever being credited to the vault's ACCOUNT. \
            \ \
            \ `vault-shortfall` is the same question for the vault: it says what it owes its \
            \ claimants in `unity-supply`, and its account must actually hold at least that. \
            \ \
            \ HEAVY -- it walks every account on the chain, so it is a `URH_`. Read it from a \
            \ local call or a test, never from a transaction path."
        (let
            (
                (ledger:decimal (UR_LocalCoinSupply))
                (summed:decimal
                    (fold (+) 0.0
                          (map (lambda (k:string) (at "balance" (read coin-table k ["balance"])))
                               (keys coin-table))))
                (owed:decimal (+ (UR_UVV|VaultSupply) (UR_UVV|ZombieRewards)))
                (held:decimal
                    (at "balance"
                        (with-default-read coin-table UVV|KONTO
                            {"balance" : 0.0} {"balance" := b} {"balance" : b})))
                (backing:decimal
                    (at "balance"
                        (with-default-read coin-table UNITY|WRAP-KONTO
                            {"balance" : 0.0} {"balance" := b} {"balance" : b})))
            )
            { "ledger"          : ledger
            , "balances"        : summed
            , "unbacked"        : (- ledger summed)
            , "vault-owed"      : owed
            , "vault-held"      : held
            , "vault-shortfall" : (- owed held)
            , "wrap-backing"    : backing }
        )
    )
    (defun UR_UnityFeeTally:object{UnityFeeTallySchema} ()
        @doc "The fee tally. Defaults to zeroes rather than failing, so a reader on a chain \
            \ that has never settled a fee -- every chain but 0 -- answers instead of raising."
        (with-default-read UNITY|FeeTally P|I
            {"fee-injected" : 0.0, "fee-events" : 0}
            {"fee-injected" := v, "fee-events" := n}
            {"fee-injected" : v, "fee-events" : n})
    )
    (defun UR_UnityFeeInjected:decimal ()
        @doc "Total fee value that has reached the vault. The volume proxy."
        (at "fee-injected" (UR_UnityFeeTally))
    )
    (defun UR_UnityEscrowBalance:decimal ()
        @doc "What this chain's fee escrow is holding, 0.0 if it has never been credited."
        (with-default-read coin-table UNITY|ESCROW-POOL
            {"balance" : 0.0}
            {"balance" := b}
            b
        )
    )
    (defun UR_Guard:guard (account:string)
        (at "guard" (read coin-table account ["guard"]))
    )
    (defun UR_LocalCoinSupply:decimal ()
        (with-default-read LocalSupply CSK
            {"local-circulating": 0.0}
            {"local-circulating" := supply}
            supply
        )
    )
    (defun UR_BulkTotal:decimal (amounts:[decimal])
        @doc "Sum bulk line amounts; no validation — use only after BULK_TRANSFER_DETAIL"
        (fold (+) 0.0 amounts)
    )
    (defun UR_BulkHybridTotal:decimal (amounts:[[decimal]])
        @doc "Sum hybrid bulk partitions; no validation — use only after BULK_TRANSFER_DETAIL_HYBRID"
        (+
            (UR_BulkTotal (at 0 amounts))
            (UR_BulkTotal (at 1 amounts))
        )
    )
    (defun UEV_Any:bool (guards:[guard])
        @doc "Succeeds if AT LEAST ONE guard in <guards> is satisfied; aborts if none are. \
            \ \
            \ THE ENGINE BEHIND `P|UEV_IMC` AND `P|UEV_IMC-Critical`, which is why the message \
            \ matters: \"None of the guards passed\" is what a caller with no registered IMP \
            \ row sees, and it is asserted by name in the harness. \
            \ \
            \ LOCALISED FROM `ouronet-ns.U|G` -- see `UC_Try` for why. Behaviour is identical, \
            \ including that it does NOT short-circuit: `UC_Try` is mapped over the whole \
            \ chain, so the cost is linear in its length and independent of position."
        (enforce
            (< 0 (length (filter (= true) (map (UC_Try) guards))))
            "None of the guards passed"
        )
    )
    (defun UEV_IzAccount:bool (account:string)
        @doc "Does <account> hold a Unity row? A predicate, not an enforce -- the caller \
            \ decides what absence means."
        (with-default-read coin-table account
            {"balance" : -1.0} {"balance" := b} (!= b -1.0))
    )
    (defun UEV_SenderWithReceiver (sender:string receiver:string)
        @doc "Enforces <sender> is different from <receiver>"
        (enforce (!= sender receiver) "Sender and Receiver must be different for execution!")
    )
    (defun UEV_Amount (amount:decimal message:string)
        @doc "Enforces the <amount> is greater than 0.0 \
            \ Displaying <message> if it isn't"
        (enforce (> amount 0.0) message)
    )
    (defun UEV_MngAmount (amount:decimal message:string)
        @doc "Enforces the <amount> is greater than or equal to 0.0 \
            \ Displaying <message> if it isn't"
        (enforce (>= amount 0.0) message)
    )
    (defun UEV_CoinPrecision:bool (amount:decimal)
        @doc "Enforces Stoa Coin Precision"
        (enforce-unit amount)
    )
    (defun UEV_SufficientBalance (account:string amount:decimal)
        @doc "Enforces that <amount> is sufficient for <account> for debiting operations"
        (let
            (
                (account-balance:decimal (UR_Balance account))
            )
            (enforce 
                (<= amount account-balance)
                (format "The amount of {} is to great to XI_Debit from Account {}" [amount account])
            )
        )
    )
    (defun UEV_AcrossChainID (across-chain-id:string)
        (enforce (!= "" across-chain-id) "Empty target-chain!")
        (enforce (!= (at "chain-id" (chain-data)) across-chain-id) "Cannot run cross-chain transfers to the same chain")
        (enforce (contains across-chain-id coin.VALID_CHAIN_IDS) "Target Chain is not a valid chainweb chain id")
    )
    (defun UEV_Rotate:bool (account:string new-guard:guard)
        @doc "Validation for Rotation"
        (CAP_Account account)
        (UEV_PureRotate account new-guard)
    )
    (defun UEV_PureRotate:bool (account:string new-guard:guard)
        (enforce 
            (or 
                (not (is-principal account))
                (validate-principal new-guard account)
            )
            "It is unsafe for principal accounts to rotate their guard"
        )
    )
    (defun UEV_BulkListShape (receivers:[string] amounts:[decimal])
        @doc "Once: non-empty batch, matching list lengths, within MAX_BULK_BATCH"
        (let
            (
                (n1:integer (length receivers))
                (n2:integer (length amounts))
            )
            (enforce
                (fold (and) true
                    [
                        (> n1 0)
                        (= n1 n2)
                        (<= n1 MAX_BULK_BATCH)
                    ]
                )
                "Bulk transfer list shape violation"
            )
        )
    )
    (defun UEV_BulkFoldAmounts:decimal (amounts:[decimal])
        @doc "Per-item amount validation folded into a single total"
        (fold
            (lambda (acc:decimal amt:decimal)
                (UEV_Amount amt "Bulk transfer requires positive amounts")
                (UEV_CoinPrecision amt)
                (+ acc amt)
            )
            0.0
            amounts
        )
    )
    (defun UEV_BulkUniqueReceivers (receivers:[string])
        @doc "Rejects duplicate receiver names"
        (enforce
            (= receivers (distinct receivers))
            "Duplicate receiver in bulk transfer"
        )
    )
    (defun UEV_BulkReceiversNotSender (sender:string receivers:[string])
        @doc "Sender must not appear in receiver list"
        (enforce
            (not (contains sender receivers))
            "Sender cannot appear in bulk receiver list"
        )
    )
    (defun UEV_BulkValidateReceivers (receivers:[string])
        @doc "Per-item account-name validation only"
        (map (UEV_Account) receivers)
        true
    )
    (defun UEV_Account (account:string)
        @doc "\
            \ Enforce that an account name conforms to the coin contract \
            \ minimum and maximum length requirements, as well as the    \
            \ latin-1 character set."
        (let
            (
                (account-length:integer (length account))
                (check:bool
                    (and
                        (>= account-length MINIMUM_ACCOUNT_LENGTH)
                        (<= account-length MAXIMUM_ACCOUNT_LENGTH)
                    )
                )
            )
            (enforce check (format "Account {} has invalid length" [account]))
            (enforce
                (is-charset COIN_CHARSET account)
                (format
                    "Account does not conform to the coin contract charset: {}"
                    [account]
                )
            )
        )
    )
    (defun UEV_Reserved:bool (account:string guard:guard)
        @doc "Enforce reserved account name protocols"
        (if (validate-principal guard account)
            true
            (let
                (
                    (r:string (UC_CheckReserved account))
                )
                (if (= r "")
                    true
                    (if (= r "k")
                        (enforce false "Single-key account protocol violation")
                        (enforce false (format "Reserved protocol guard violation: {}" [r]))
                    )
                )
            )
        )
    )
    (defun CAP_Account (account:string)
        (enforce-guard (UR_Guard account))
    )
    (defun UEV_ChainZero ()
        (let
            (
                (chain-id:string (at "chain-id" (chain-data)))
            )
            (enforce (= chain-id "0") "UR-STOA Operations are restricted to ChainId 0")
        )
    )
    (defun WI_CoinTable:string (account:string row:object{coin-schema})
        @doc "INSERT a brand-new Unity account. Fails if the account already exists, which is \
            \ the point: `create-account` must never silently overwrite a funded row."
        (require-capability (SECURE))
        (insert coin-table account row)
    )
    (defun WW_CoinTable:string (account:string row:object{coin-schema})
        @doc "UPSERT a Unity account row -- the credit path, which must work whether or not the \
            \ account already exists."
        (require-capability (SECURE))
        (write coin-table account row)
    )
    (defun WU_CoinTable|Balance:string (account:string balance:decimal)
        @doc "UPDATE one account's balance. The debit path: the row must already exist, and a \
            \ debit that created one would be minting."
        (require-capability (SECURE))
        (update coin-table account {"balance" : balance})
    )
    (defun WU_CoinTable|Guard:string (account:string guard:guard)
        @doc "UPDATE one account's guard -- the key-rotation path, balance untouched."
        (require-capability (SECURE))
        (update coin-table account {"guard" : guard})
    )
    (defun WW_LocalSupply:string (supply:decimal)
        @doc "UPSERT this chain's circulating Unity. Upsert rather than update because the \
            \ first mint on a chain writes the row that every later one updates."
        (require-capability (SECURE))
        (write LocalSupply CSK {"local-circulating" : supply})
    )
    (defun WW_ImpChain:string (guards:[guard])
        @doc "UPSERT the ORDINARY inter-module chain."
        (require-capability (SECURE))
        (write P|MT P|I {"m-policies" : guards})
    )
    (defun WW_CriticalIMP:string (guards:[guard])
        @doc "UPSERT the critical inter-module chain."
        (require-capability (SECURE))
        (write UNITY|CriticalIMP P|I {"m-policies" : guards})
    )
    (defun WW_FeeTally:string (injected:decimal events:integer)
        @doc "UPSERT the fee tally. Upsert because the first settled fee writes the row every \
            \ later one updates."
        (require-capability (SECURE))
        (write UNITY|FeeTally P|I
            {"fee-injected" : injected, "fee-events" : events})
    )
    (defun WW_SealTable:string (sealed:bool)
        @doc "UPSERT the one-way latch over the inter-module guard chain. Only ever written \
            \ `true`; there is no unseal, which is the whole point of the latch."
        (require-capability (SECURE))
        (write UNITY|SealTable P|I {"sealed" : sealed})
    )
    (defun XE_WrapDeposit:string (depositor:string amount:decimal)
        @doc "Take <amount> of native Unity from <depositor> into the wrap backing, UNTAXED. \
            \ The deposit half of the wrapped-Unity peg. \
            \ \
            \ IT EXISTS BECAUSE AN ORDINARY TRANSFER WOULD BREAK THE PEG, and that correction \
            \ cost a test. The first design had the wrapper simply `transfer` the user's Unity \
            \ to a known address and claimed no entrypoint was needed, since crediting an \
            \ account requires no capability. True of crediting -- false of THIS token: \
            \ `transfer` routes through `XI_UnitySpend`, which applies the VOLUMETRIC FEE. The \
            \ backing would have received `amount - fee` while the wrapper minted `amount`, so \
            \ every wrap would have broken the peg by exactly the fee it charged. \
            \ \
            \ WRAPPING IS NOT A TRANSFER BETWEEN PARTIES. It is one holder swapping a \
            \ representation of their own Unity for another, which is the same reason \
            \ `XE_UnwrapWithdraw` is untaxed. The fee belongs to value CHANGING HANDS, and the \
            \ wrapped token pays it on its own transfers instead. \
            \ \
            \ AUTHORISED BY THE DEPOSITOR, NOT BY THE CALLER. `DEBIT` enforces the depositor's \
            \ own guard, so a wrapper cannot deposit somebody else's Unity even though it is \
            \ the one calling. \
            \ \
            \ IT OPENS THE KONTO ON FIRST USE. `XI_Credit` with `UNITY|WRAP-GUARD` creates the \
            \ row if absent, so no deploy step has to pre-create it."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (with-capability (DEBIT depositor)
                (XI_Debit depositor amount)
            )
            (with-capability (CREDIT UNITY|WRAP-KONTO)
                (XI_Credit UNITY|WRAP-KONTO UNITY|WRAP-GUARD amount)
            )
        )
    )
    (defun XE_UnwrapWithdraw:string (receiver:string receiver-guard:guard amount:decimal)
        @doc "Release <amount> of native Unity from the wrap backing to <receiver>. The UNWRAP \
            \ half of the wrapped-Unity peg. \
            \ \
            \ THE DEPOSIT HALF HAS NO ENTRYPOINT, and that asymmetry is the whole reason this \
            \ one exists. Crediting the backing needs no capability -- the wrapper moves the \
            \ USER's native Unity in, authorised by the user's own guard, with an ordinary \
            \ transfer. Taking it back out is guarded by `UNITY|WRAP`, which only this module \
            \ can acquire, so the wrapper has to ask. \
            \ \
            \ IT DOES NOT TOUCH THE DPTF SIDE. Burning the wrapped token is the caller's job \
            \ and must happen in the SAME TRANSACTION: between the burn and this call the peg \
            \ reads over-collateralised, and an audit run in that window reports a real-looking \
            \ discrepancy against a system that is fine."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (with-capability (UNITY|WRAP)
                (with-capability (DEBIT UNITY|WRAP-KONTO)
                    (XI_Debit UNITY|WRAP-KONTO amount)
                )
            )
            (with-capability (CREDIT receiver)
                (XI_Credit receiver receiver-guard amount)
            )
        )
    )
    (defun XE_SettleWrappedFee:string (amount:decimal)
        @doc "Move <amount> of native Unity from the wrap backing into the Vesta Vault. The \
            \ settlement half of a WRAPPED Unity transfer's volumetric fee. \
            \ \
            \ THE SHAPE, AND WHY IT NEEDS NO UNWRAP. A wrapped-Unity transfer takes its fee in \
            \ the wrapped token and BURNS it, so the Ouronet-side supply falls by <amount>. The \
            \ backing is then over-collateralised by exactly that much, and this moves the \
            \ excess to where a native Unity fee already goes -- the UVV. Supply falls, backing \
            \ falls, the peg holds, and nothing was ever unwrapped. \
            \ \
            \ WHICH IS THE POINT: unwrapping would have needed the wrapper, and the wrapper \
            \ (LIQUID, module 12) sits AFTER the fee router (TFT, module 09). Burn-and-settle \
            \ needs only this module, which is reachable from both. \
            \ \
            \ SAME TRANSACTION AS THE BURN, ALWAYS. Apart they are two half-correct states. \
            \ \
            \ IT ROUTES THROUGH `XI_UnitySettleFee`, not straight to the vault, so a wrapped \
            \ fee lands wherever a native fee of the same size would -- the vault on chain 0, \
            \ the escrow anywhere else. One rule for where fees go, not two."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (with-capability (UNITY|WRAP)
                (with-capability (DEBIT UNITY|WRAP-KONTO)
                    (XI_Debit UNITY|WRAP-KONTO amount)
                )
            )
            (XI_UnitySettleFee amount)
        )
    )
    (defun XE_Mint:string (account:string guard:guard amount:decimal)
        @doc "MINT <amount> of Unity to <account>. The one way Unity comes into existence. \
            \ \
            \ WHO CALLS IT. `coin.coinbase`, once per block, under \
            \ `(with-capability (coin.UNITY|MINT) (UNITY::XE_Mint ...))`. A coinbase has no \
            \ signer, which is the whole reason the gate below is `P|UEV_IMC` and not a \
            \ keyset: a capability guard registered by `coin` is satisfiable from the CALL \
            \ STACK, and a signature is not available to satisfy anything. \
            \ \
            \ IT RAISES LOCAL SUPPLY, because minted Unity is new money on this chain -- unlike \
            \ the cross-chain path, where the two chains' local supplies move in opposite \
            \ directions and the global total does not change. \
            \ \
            \ THERE IS NO BURN COUNTERPART AND THERE WILL NOT BE ONE. Unity has no kill \
            \ switch; a function that can destroy supply is one, and `coin` already holds the \
            \ only key that reaches this. \
            \ \
            \ GATED BY THE CRITICAL CHAIN, not the ordinary one. A wrong or missing guard here \
            \ stops block production outright, so this is the surface whose wiring is latched \
            \ shut once and never reopened."
        (P|UEV_IMC-Critical)
        (with-capability (UNITY|XE>MINT account amount)
            (XI_Credit account guard amount)
            (X_UpdateLocalSupply amount true)
        )
    )
    (defun XI_UnityDepart:decimal (sender:string receiver:string amount:decimal)
        @doc "The source-chain half of EVERY cross-chain route: debit the sender, settle the \
            \ fee, and return what must travel to chain 0 for injection. \
            \ \
            \ TWO CASES, AND THE RULE IS ABOUT THE SOURCE CHAIN, not the destination: \
            \ \
            \   leaving chain 0  -- the vault is right here, so the fee is INJECTED on the \
            \                       spot and nothing travels. Chain 0 never escrows. \
            \   leaving chain n  -- the fee is paid INTO this chain's escrow, and then the \
            \                       WHOLE escrow is drained and carried. So every outbound \
            \                       cross-chain transfer empties the chain it leaves. \
            \ \
            \ THAT SECOND RULE IS WHAT BOUNDS THE ESCROW. If only transfers ENDING on chain 0 \
            \ swept, a chain whose traffic all went to other non-zero chains would accumulate \
            \ for ever and nothing in the protocol would ever come for it -- the escrow cannot \
            \ send itself home. Making the sweep a property of LEAVING rather than of arriving \
            \ means a chain's escrow can only hold what its purely local transfers have \
            \ produced since its last cross-chain departure. \
            \ \
            \ Returns the carried sum; the caller yields it onward."
        (require-capability (SECURE))
        (let
            (
                (fee:decimal (UC_UnityTransferFee sender receiver amount))
            )
            (XI_Debit sender amount)
            (if (UC_UnityIzHomeChain (at "chain-id" (chain-data)))
                (let
                    (
                        (ignore:string (if (> fee 0.0) (XI_UVV|Receive fee true) "no fee"))
                    )
                    0.0
                )
                (let
                    (
                        (ignore:string
                            (if (> fee 0.0) (XI_UnityEscrowAccrue fee) "no fee"))
                    )
                    (XI_UnityEscrowDrain)
                )
            )
        )
    )
    (defun XI_UnitySettleFee:string (amount:decimal)
        @doc "Put a collected fee where it belongs, which depends on the chain. \
            \ \
            \   chain 0  -- the Vesta Vault is local, so INJECT the fee straight into it, \
            \               inline, in the same transaction as the transfer that produced it. \
            \               No escrow is involved: escrowing on the home chain would park \
            \               money one call away from its destination. \
            \   chain n  -- there is no vault here to inject into, so ACCRUE to this chain's \
            \               escrow and let cross-chain traffic carry it home. \
            \ \
            \ INJECTING IS NOT CREDITING, which is why this calls `XI_UVV|Inject` rather than \
            \ moving a balance. Money entering the vault has to update the reward-per-share \
            \ accounting that decides who is owed what; a plain credit would move the balance \
            \ and tell the vault nothing, leaving the fee in the pot undistributable and \
            \ invisible to every claimant. \
            \ \
            \ THE HOME BRANCH CANNOT ABORT ON AN EMPTY VAULT. `XI_UVV|Inject` parks into \
            \ limbo when there is no score to divide by, which matters here more than \
            \ anywhere: this runs inside an ordinary transfer, so an aborting inject would \
            \ abort the transfer. \
            \ \
            \ A ZERO FEE IS THE COMMON CASE, not an error: every transfer under 10 units pays \
            \ nothing. Returning early on it keeps dust transfers from touching a table at all."
        (require-capability (SECURE))
        (if (= amount 0.0)
            "no fee"
            (if (UC_UnityIzHomeChain (at "chain-id" (chain-data)))
                (XI_UVV|Receive amount true)
                (XI_UnityEscrowAccrue amount)
            )
        )
    )
    (defun XI_UnitySpend:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        @doc "ONE taxed movement of Unity: debit the sender the FULL <amount>, credit the \
            \ receiver the NET, and settle the fee. Returns the fee taken. \
            \ \
            \ WHY EVERY ROUTE GOES THROUGH HERE. The fee must be charged exactly once per \
            \ movement, and the surest way to guarantee that is to leave exactly one function \
            \ that moves Unity between two accounts. The sender is always debited the amount \
            \ they asked to send; the shortfall is the receiver's, which is what \
            \ fee-on-transfer means and what DPTF already does."
        (let
            (
                (fee:decimal (UC_UnityTransferFee sender receiver amount))
            )
            (XI_Debit sender amount)
            (XI_Credit receiver receiver-guard (- amount fee))
            (XI_UnitySettleFee fee)
            (format "{} Unity moved, {} fee" [amount fee])
        )
    )
    (defun XI_UnityEscrowAccrue:string (amount:decimal)
        @doc "Park <amount> of fee in this chain's escrow, because it cannot be injected here. \
            \ \
            \ Used by every fee-bearing path on a NON-ZERO chain. The vault lives on chain 0, \
            \ so a fee taken on chain 5 has nowhere to go at the moment it is taken; it waits \
            \ here until cross-chain traffic involving chain 5 sweeps it. Creates the escrow \
            \ row on first use -- there is no bootstrap step that can be forgotten on one chain."
        (require-capability (SECURE))
        (with-capability (CREDIT UNITY|ESCROW-POOL)
            (XI_Credit UNITY|ESCROW-POOL UNITY|ESCROW-GUARD amount)
        )
    )
    (defun XI_UnityEscrowDrain:decimal ()
        @doc "Empty this chain's fee escrow and RETURN what was in it; 0.0 if it was empty. \
            \ \
            \ The caller decides where the money goes -- injected directly when this is chain \
            \ 0, or carried in a cross-chain yield when it is not. Returning the amount rather \
            \ than moving it keeps this function ignorant of the routes, so a new route does \
            \ not need a new drain. \
            \ \
            \ Acquiring UNITY|ESCROW here is what satisfies the escrow's own guard inside \
            \ DEBIT: `enforce-guard` on a capability guard succeeds exactly when that \
            \ capability is in scope. Draining an empty escrow is a NO-OP, not an error, \
            \ because the sweep rides along with ordinary traffic and most transfers will find \
            \ nothing to sweep."
        (require-capability (SECURE))
        (let
            (
                (escrow:string UNITY|ESCROW-POOL)
                (held:decimal (UR_UnityEscrowBalance))
            )
            (if (> held 0.0)
                (with-capability (UNITY|ESCROW)
                    (with-capability (DEBIT escrow)
                        (XI_Debit escrow held)
                    )
                )
                ""
            )
            held
        )
    )
    (defun XI_Debit:string (account:string amount:decimal)
        @doc "Debits <amount> from <account> balance"
        (UEV_Account account)
        (UEV_Amount amount "Debit Amount must be positive")
        (UEV_CoinPrecision amount)
        (UEV_SufficientBalance account amount)
        (require-capability (DEBIT account))
        (with-read coin-table account
            {"balance" := balance}
            (WU_CoinTable|Balance account (- balance amount))
        )
    )
    (defun XI_Credit:string (account:string guard:guard amount:decimal)
        @doc "Credits <amount> to <account> balance"
        (UEV_Account account)
        (UEV_Amount amount "Credit Amount must be positive")
        (UEV_CoinPrecision amount)
        (enforce-one
            "Valid XI_Credit guard was not found"
            [
                (require-capability (CREDIT account))
                (require-capability (BULK|X>SPEND))
            ]
        )
        (with-default-read coin-table account
            (UDC_AccountData -1.0 guard)
            {"balance"  := balance
            ,"guard"    := retg}
            (enforce (= retg guard) "Account guards do not match !")
            (let
                (
                    (is-new:bool 
                        (if (= balance -1.0)
                            (UEV_Reserved account guard)
                            false
                        )
                    )
                )
                (WW_CoinTable account
                    (UDC_AccountData (if is-new amount (+ balance amount)) retg)
                )
            )
        )
    )
    (defun XI_BulkCreditExisting (receivers:[string] amounts:[decimal])
        @doc "Credits each EXISTING receiver in a bulk leg. Gated by BULK|X>SPEND."
        (require-capability (BULK|X>SPEND))
        (zip
            (lambda (receiver:string amount:decimal)
                (XI_Credit receiver (UR_Guard receiver) amount)
            )
            receivers
            amounts
        )
    )
    (defun XI_BulkCreditAnew
        (receivers:[string] receiver-guards:[guard] amounts:[decimal])
        @doc "Credits each receiver in a bulk leg, creating the account from the supplied guard. \
            \ Gated by BULK|X>SPEND."
        (require-capability (BULK|X>SPEND))
        (fold
            (lambda (_:bool idx:integer)
                (let
                    (
                        (receiver:string (at idx receivers))
                        (receiver-guard:guard (at idx receiver-guards))
                        (amount:decimal (at idx amounts))
                    )
                    (XI_Credit receiver receiver-guard amount)
                )
                true
            )
            true
            (enumerate 0 (- (length receivers) 1))
        )
    )
    (defun XI_BulkSpendHybrid
        (
            sender:string
            total:decimal
            receivers:[[string]]
            amounts:[[decimal]]
            receiver-guards:[guard]
        )
        @doc "Debits the sender once, then credits a HYBRID bulk line -- existing receivers and \
            \ brand-new ones in one pass, guards supplied for the new partition only."
        (XI_Debit sender total)
        (XI_BulkCreditExisting (at 0 receivers) (UC_UnityNetAmounts (at 0 amounts)))
        (XI_BulkCreditAnew (at 1 receivers) receiver-guards (UC_UnityNetAmounts (at 1 amounts)))
        (XI_UnitySettleFee
            (+ (fold (+) 0.0 (UC_UnityBulkFees (at 0 amounts)))
               (fold (+) 0.0 (UC_UnityBulkFees (at 1 amounts)))))
    )
    (defun XI_BulkSpend
        ( 
            sender:string
            total:decimal
            receivers:[string]
            amounts:[decimal]
            receiver-guards:[guard]
            iz-anew:bool
        )
        @doc "Debits the sender once, then credits every receiver on the line. The writes are \
            \ gated by XI_Debit and the XI_BulkCredit* callees rather than here."
        (XI_Debit sender total)
        (let
            (
                (nets:[decimal] (UC_UnityNetAmounts amounts))
            )
            (if iz-anew
                (XI_BulkCreditAnew receivers receiver-guards nets)
                (XI_BulkCreditExisting receivers nets)
            )
            (XI_UnitySettleFee (fold (+) 0.0 (UC_UnityBulkFees amounts)))
        )
    )
    (defun A_SealImp:string ()
        @doc "Latch the CRITICAL inter-module chain shut, FOR EVER. \
            \ \
            \ WHAT IT FREEZES, AND WHAT IT DOES NOT. Only the critical chain -- the one gating \
            \ `XE_Mint`. The ordinary `P|` chain is untouched and stays mutable, so the score \
            \ pusher and the link orchestrator can still be registered or repointed afterwards. \
            \ \
            \ THAT SEPARATION IS THE POINT. A single sealed chain meant that protecting the \
            \ mint also froze every other inter-module caller -- and sealing before the Stage 2 \
            \ Talos guard was registered would have left the vault unlinkable to any Score, \
            \ permanently, with no recovery of any kind. The irreversible commitment now covers \
            \ only what genuinely cannot be allowed to change. \
            \ \
            \ Run it as the last act of wiring, once `coin`'s guard is registered and a block \
            \ has demonstrably minted. There is no unseal: that is the point. Idempotent, so a \
            \ second call is harmless rather than an error."
        (with-capability (GOV|STOA_MASTERS)
            (with-capability (SECURE)
                (WW_SealTable true)
            )
            "UNITY critical inter-module guard chain SEALED -- permanently"
        )
    )
    (defun C_CreateAccount:string (account:string guard:guard)
        @doc "Open a Unity account under `guard`, with a zero balance. \
            \ \
            \ The Ouronet-named face of the interface-mandated `create-account`. Both exist \
            \ because the lower-case name is a CONTRACT with `stoa-ns.fungible-v1` and cannot \
            \ be renamed, while every Ouronet caller reaches a module through its `C_` surface. \
            \ Use this one; `create-account` is there for wallets and generic fungible tooling."
        (create-account account guard)
    )
    (defun C_RotateAccount:string (account:string new-guard:guard)
        @doc "Replace an account's guard with `new-guard` -- the key-rotation path. \
            \ \
            \ Requires the CURRENT guard, so a rotation is authorised by the key being \
            \ retired. An account whose guard is lost cannot be rotated and its Unity is \
            \ unreachable; there is no administrative recovery, by design."
        (rotate account new-guard)
    )
    (defun C_Transfer:string (sender:string receiver:string amount:decimal)
        @doc "Move `amount` Unity between two accounts that BOTH ALREADY EXIST. \
            \ \
            \ Signature-scoped: `TRANSFER` is `@managed`, so the sender signs for a specific \
            \ sender/receiver/amount and the managed balance decrements as it is spent. This \
            \ is the transfer a wallet sends. Compare `C_Transmit`, which is the same movement \
            \ with the UNMANAGED capability, for callers authorised by the call stack instead. \
            \ Fails if the receiver has no account -- use `C_TransferAnew` to create one."
        (transfer sender receiver amount)
    )
    (defun C_TransferAnew:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        @doc "Move `amount` Unity, CREATING the receiver under `receiver-guard` if absent. \
            \ \
            \ Signature-scoped, exactly as `C_Transfer`. `Anew` throughout this module means \
            \ 'and open the destination if it is not there yet'. If the receiver DOES exist, \
            \ its stored guard wins and `receiver-guard` is required to match it -- so this \
            \ cannot be used to re-guard somebody else's account."
        (transfer-create sender receiver receiver-guard amount)
    )
    (defun C_TransferAcross:string 
        (sender:string receiver:string receiver-guard:guard target-chain:string amount:decimal)
        @doc "Move `amount` Unity to `receiver` on ANOTHER Chainweb chain. \
            \ \
            \ A two-step defpact: step 1 burns on this chain and yields; step 2 is submitted on \
            \ `target-chain` with an SPV proof of step 1 and mints there. The two chains' local \
            \ supplies move in opposite directions, so the global supply is unchanged. The \
            \ receiving account is created from `receiver-guard` if it does not exist, because \
            \ step 2 runs on a chain that may never have seen the account."
        (transfer-crosschain sender receiver receiver-guard target-chain amount)
    )
    (defun C_TransferAcrossRouted:string
        (sender:string receiver:string receiver-guard:guard target-chain:string amount:decimal)
        @doc "Move Unity between two NON-ZERO chains, routed through chain 0 so the origin's \
            \ fee escrow is emptied on the way. Three steps, two SPV proofs. \
            \ \
            \ Use `C_TransferAcross` when either end is chain 0; it is cheaper and this one \
            \ refuses those routes."
        (transfer-crosschain-routed sender receiver receiver-guard target-chain amount)
    )
    (defun C_Transmit:string (sender:string receiver:string amount:decimal)
        @doc "Move `amount` Unity between existing accounts WITHOUT a managed signature. \
            \ \
            \ Identical movement to `C_Transfer`; the difference is the capability. `TRANSMIT` \
            \ is unmanaged and `@event`, so authority comes from whatever already holds the \
            \ sender's `DEBIT` in scope -- a vault paying out, a Talos flow acting for a user \
            \ who signed once for the whole sequence. A wallet should NOT call this; it is the \
            \ in-protocol movement path and it has no per-transfer spending limit."
        (with-capability (TRANSMIT sender receiver amount)
            (XI_UnitySpend sender receiver (UR_Guard receiver) amount)
        )
    )
    (defun C_TransmitAnew:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        @doc "Unmanaged move that CREATES the receiver under `receiver-guard` if absent. \
            \ \
            \ `C_Transmit` plus the `Anew` destination-opening of `C_TransferAnew`. This is the \
            \ shape a distribution uses: it must not fail merely because one recipient has \
            \ never held Unity before."
        (with-capability (TRANSMIT sender receiver amount)
            (XI_UnitySpend sender receiver receiver-guard amount)
        )
    )
    (defun C_BulkTransfer:string (sender:string receivers:[string] amounts:[decimal])
        @doc "Pay a LIST of existing accounts from one sender, in one transaction. \
            \ \
            \ `receivers` and `amounts` are parallel lists. Signature-scoped: the sender signs \
            \ `TRANSFER_BULK` for the AGGREGATE, so one signature authorises the whole payout \
            \ and the managed total caps it. One debit of the sum and N credits -- which is why \
            \ it is far cheaper than N separate `C_Transfer` calls. Fails whole if ANY receiver \
            \ is missing; use `C_BulkTransferAnew` when some may be new."
        (with-capability (BULK_TRANSFER_DETAIL sender receivers amounts)
            (let
                (
                    (total:decimal (UR_BulkTotal amounts))
                    (count:integer (length receivers))
                )
                (with-capability (TRANSFER_BULK sender total)
                    (XI_BulkSpend sender total receivers amounts [] false)
                )
                (format "BulkTransfer: {} recipients, total {}" [count total])
            )
        )
    )
    (defun C_BulkTransferAnew:string
        (sender:string receivers:[string] receiver-guards:[guard] amounts:[decimal])
        @doc "Pay a list of accounts from one sender, OPENING any that do not exist. \
            \ \
            \ `C_BulkTransfer` with a parallel `receiver-guards` list used only for recipients \
            \ that must be created; an existing recipient keeps its stored guard. Still one \
            \ aggregate `TRANSFER_BULK` signature. This is the airdrop / reward-distribution \
            \ entrypoint, where the sender cannot know in advance who already holds Unity."
        (with-capability (BULK_TRANSFER_DETAIL_ANEW sender receivers receiver-guards amounts)
            (let
                (
                    (total:decimal (UR_BulkTotal amounts))
                    (count:integer (length receivers))
                )
                (with-capability (TRANSFER_BULK sender total)
                    (XI_BulkSpend sender total receivers amounts receiver-guards true)
                )
                (format "BulkTransferAnew: {} recipients, total {}" [count total])
            )
        )
    )
    (defun C_BulkTransmit:string (sender:string receivers:[string] amounts:[decimal])
        @doc "`C_BulkTransfer` under the UNMANAGED capability -- the in-protocol payout. \
            \ \
            \ Same parallel-list payout, but gated by `TRANSMIT_BULK` rather than the managed \
            \ `TRANSFER_BULK`, so authority comes from the call stack rather than a signature \
            \ carrying a spend limit. This is what a vault or a reward eviction calls when it \
            \ pays many accounts at once."
        (with-capability (BULK_TRANSFER_DETAIL sender receivers amounts)
            (let
                (
                    (total:decimal (UR_BulkTotal amounts))
                    (count:integer (length receivers))
                )
                (with-capability (TRANSMIT_BULK sender total)
                    (XI_BulkSpend sender total receivers amounts [] false)
                )
                (format "BulkTransmit: {} recipients, total {}" [count total])
            )
        )
    )
    (defun C_BulkTransmitAnew:string
        (sender:string receivers:[string] receiver-guards:[guard] amounts:[decimal])
        @doc "`C_BulkTransferAnew` under the UNMANAGED capability. \
            \ \
            \ The in-protocol mass payout that must not fail on a first-time recipient: it \
            \ opens absent accounts from `receiver-guards` and is authorised by the sender's \
            \ `DEBIT` already being in scope. The eviction path for staking rewards."
        (with-capability (BULK_TRANSFER_DETAIL_ANEW sender receivers receiver-guards amounts)
            (let
                (
                    (total:decimal (UR_BulkTotal amounts))
                    (count:integer (length receivers))
                )
                (with-capability (TRANSMIT_BULK sender total)
                    (XI_BulkSpend sender total receivers amounts receiver-guards true)
                )
                (format "BulkTransmitAnew: {} recipients, total {}" [count total])
            )
        )
    )
    (defun C_HybridBulkTransmit:string
        (sender:string receivers:[[string]] receiver-guards:[guard] amounts:[[decimal]])
        @doc "One payout to BOTH kinds of recipient at once, partitioned by the caller. \
            \ \
            \ WHY IT EXISTS. `C_BulkTransmit` refuses an absent recipient and \
            \ `C_BulkTransmitAnew` demands a guard for every recipient including the ones that \
            \ already exist -- which a distributor does not have and must not need. So the \
            \ caller splits the payout itself: `receivers` is `[[existing] [new]]`, `amounts` \
            \ matches that shape, and `receiver-guards` covers the SECOND partition only. \
            \ \
            \ The partitioning is the caller's claim, not a fact this module trusts: an \
            \ `existing` entry that does not exist still fails, and a `new` entry that does \
            \ exist keeps its stored guard. Sorting them correctly buys cheapness, not \
            \ authority. One debit of the combined total, one `TRANSMIT_BULK`."
        (with-capability (BULK_TRANSFER_DETAIL_HYBRID sender receivers receiver-guards amounts)
            (let
                (
                    (existing-rcv:[string] (at 0 receivers))
                    (anew-rcv:[string] (at 1 receivers))
                    (total:decimal (UR_BulkHybridTotal amounts))
                    (count:integer (+ (length existing-rcv) (length anew-rcv)))
                )
                (with-capability (TRANSMIT_BULK sender total)
                    (XI_BulkSpendHybrid sender total receivers amounts receiver-guards)
                )
                (format "HybridBulkTransmit: {} recipients, total {}" [count total])
            )
        )
    )
    (defconst UVV|VAULT-KEY:string               "UVV")
    (defconst UVV|DALOS-KEY:string               "UVV|DALOS")
    (defconst UVV|GUARD:guard                    (create-capability-guard (UVV|NATIVE-AUTOMATIC)))
    (defconst UVV|KONTO:string                   (create-principal UVV|GUARD))
    (defconst UVV|RPS-PRECISION:integer          48)
    (defschema UVV|VaultSchema
        @doc "The vault's single global row -- everything true of the vault as a whole."
        vault-score:decimal
        unity-supply:decimal
        current-rps:decimal
        zombie-rewards:decimal
        nzs-count:integer
        score-id:string
        score-epoch:integer
    )
    (defschema UVV|UserSchema
        @doc "One participant's standing in the vault."
        user-score:decimal
        last-rps:decimal
        pending-rewards:decimal
        epoch:integer
    )
    (defschema UVV|EpochSchema
        @doc "The reward-per-share at which one score generation CLOSED."
        close-rps:decimal
    )
    (deftable UVV|Epoch:{UVV|EpochSchema})              
    (deftable UVV|Vault:{UVV|VaultSchema})             
    (deftable UVV|VaultUser:{UVV|UserSchema})     
    (defschema UVV|DalosSchema
        @doc "The single stored handle on the Ouronet account registry."
        dalos:module{stoa-ns.StoaAccountReaderV1}
    )
    (deftable UVV|Dalos:{UVV|DalosSchema})        
    (defcap UVV|NATIVE-AUTOMATIC:bool ()
        @doc "Owns the vault's Unity pot. Same reasoning as UNITY|ESCROW: `true`-bodied, and \
            \ the protection is that only this module can acquire it, so no signature reaches \
            \ the rewards. Do NOT export it."
        true
    )
    (defcap UVV|INJECT:bool (amount:decimal)
        @doc "Gate for putting Unity into the vault."
        @event
        (compose-capability (SECURE))
        (UEV_Amount amount "Injected amount must be positive")
        (UEV_CoinPrecision amount)
    )
    (defcap UVV|COLLECT:bool (ouronet-account:string)
        @doc "Gate for taking accrued rewards out. \
            \ \
            \ OWNERSHIP IS PROVEN AGAINST THE OURONET ACCOUNT, through DALOS's own governor \
            \ guard -- not against the Stoa account the money lands in. The claimant is the \
            \ Ouronet identity that earned the score; where it chooses to be paid is a \
            \ property of that identity, so proving the payout address would be proving the \
            \ wrong thing."
        @event
        (compose-capability (SECURE))
        (let
            (
                (ref-DALOS:module{stoa-ns.StoaAccountReaderV1} (UR_UVV|Dalos))
            )
            (enforce-guard (ref-DALOS::UR_AccountGuard ouronet-account))
        )
        (compose-capability (UVV|NATIVE-AUTOMATIC))
    )
    (defcap UVV|SYNC:bool (ouronet-account:string new-score:decimal)
        @doc "Gate for setting a participant's score. IMC-reachable, because the pusher is the \
            \ scoring module and not a signer. \
            \ \
            \ IT DOES NOT VALIDATE THE NAME AS A UNITY ACCOUNT, and must not. This ledger is \
            \ keyed by OURONET account -- 162-character glyph addresses full of Unicode -- \
            \ while `UEV_Account` enforces the coin contract's ASCII charset. Calling it here \
            \ rejected every real claimant with \"Account does not conform to the coin contract \
            \ charset\", which made the vault unusable by exactly the accounts it exists for. \
            \ Ouronet names are DALOS's to validate, and the caller is DALOS-side."
        @event
        (let
            (
                (ref-DALOS:module{stoa-ns.StoaAccountReaderV1} (UR_UVV|Dalos))
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
        )
        (compose-capability (SECURE))
    )
    (defun UDC_UVV|VaultData:object{UVV|VaultSchema}
        (a:decimal b:decimal c:decimal d:decimal e:integer h:string i:integer)
        @doc "The vault's global row, named. Used by the reader's default and by every writer, \
            \ so the field set exists in ONE place -- a reader spelling the row out inline and \
            \ a writer spelling it out again is two chances to disagree about it. \
            \ \
            \ a  vault-score     total LIVE weight; the number an injection is divided by \
            \ b  unity-supply    the sum of outstanding claims, EXACTLY -- no residue hides here \
            \ c  current-rps     reward-per-share, 48dp; claims are weight x its growth \
            \ d  zombie-rewards  undistributed: injected with no weight, plus rounding remainders \
            \ e  nzs-count       participants currently earning; observability only \
            \ h  score-id        the AQP Score linked, or \"\" when none \
            \ i  score-epoch     the generation counter; every eject increments it"
        { "vault-score"         : a
        , "unity-supply"        : b
        , "current-rps"         : c
        , "zombie-rewards"      : d
        , "nzs-count"           : e
        , "score-id"            : h
        , "score-epoch"         : i }
    )
    (defun UDC_UVV|UserData:object{UVV|UserSchema}
        (a:decimal b:decimal c:decimal d:integer)
        @doc "One participant's row, named. \
            \ \
            \ a  user-score       its weight. READ IT THROUGH `UR_UVV|UserScore`, which returns \
            \                     zero when `epoch` is behind the vault's -- the raw number \
            \                     survives only to price what it earned before retirement \
            \ b  last-rps         the rps it was last settled at; its unbanked claim is \
            \                     `user-score x (ceiling - this)` \
            \ c  pending-rewards  already accrued and banked, not yet collected; survives a \
            \                     weight change, a retirement and a re-link alike \
            \ d  epoch            the score generation this weight belongs to"
        { "user-score"      : a
        , "last-rps"        : b
        , "pending-rewards" : c
        , "epoch"           : d }
    )
    (defun UR_UVV|Dalos:module{stoa-ns.StoaAccountReaderV1} ()
        @doc "The registered Ouronet account registry. \
            \ \
            \ ABORTS IF NOTHING IS REGISTERED, and that is the correct behaviour rather than a \
            \ missing default: there is no safe stand-in for \"who owns this claim\". A plain \
            \ `read` gives `row not found`, which on chain 0 means the post-deploy \
            \ `A_UVV|RegisterDalos` step was skipped. On chains 1-9 it is unreachable, because \
            \ every caller passes `UEV_UVV|ChainZero` first."
        (at "dalos" (read UVV|Dalos UVV|DALOS-KEY ["dalos"]))
    )
    (defun URH_UVV|ScoreAudit:object ()
        @doc "Does the vault's aggregate weight match the weight its participants actually \
            \ hold? \
            \ \
            \ `vault-score` is maintained incrementally -- every sync moves it by a delta, and \
            \ a re-link zeroes it in a single write WITHOUT touching the participant rows. \
            \ That is only sound if a retired row reads as zero LIVE weight, which is a \
            \ property of `UR_UVV|UserScore` rather than of the data. This walks the rows and \
            \ checks the two agree. \
            \ \
            \ `drift` must be ZERO. Anything else means the denominator every payout divides \
            \ by disagrees with the weights it is meant to represent -- which silently \
            \ mis-prices every claim in the vault rather than failing. \
            \ \
            \ `stale-rows` is not a fault. It counts participants retired by a re-link whose \
            \ rows have not been touched since: they hold a stored weight that is no longer \
            \ live and an unbanked claim frozen at their generation's close, and they are \
            \ cleaned up lazily when next settled. \
            \ \
            \ HEAVY -- it walks every participant. Read it from a local call or a test."
        (let
            (
                (ks:[string] (keys UVV|VaultUser))
                (epoch:integer (at "score-epoch" (UR_UVV|Vault)))
            )
            (let
                (
                    (live:decimal
                        (fold (+) 0.0 (map (lambda (k:string) (UR_UVV|UserScore k)) ks)))
                    (stale:integer
                        (length (filter (lambda (k:string)
                                    (!= epoch (at "epoch" (UR_UVV|User k)))) ks)))
                    (owed:decimal
                        (fold (+) 0.0 (map (lambda (k:string) (URC_UVV|Claimable k)) ks)))
                    (exact:decimal
                        (fold (+) 0.0 (map (lambda (k:string) (URC_UVV|ClaimableExact k)) ks)))
                )
                { "participants" : (length ks)
                , "live-weight"  : live
                , "vault-score"  : (UR_UVV|VaultScore)
                , "drift"        : (- (UR_UVV|VaultScore) live)
                , "stale-rows"   : stale
                , "claims-total" : owed
                , "claims-exact" : exact
                , "claimable"    : (UR_UVV|VaultSupply)
                , "books-drift"  : (- (UR_UVV|VaultSupply) exact) }
            )
        )
    )
    (defun UR_UVV|Vault:object{UVV|VaultSchema} ()
        @doc "The vault's whole global row, defaulting to a fresh vault so every reader works \
            \ before anything has ever been written."
        (with-default-read UVV|Vault UVV|VAULT-KEY
            (UDC_UVV|VaultData 0.0 0.0 0.0 0.0 0 "" 0)
            { "vault-score"         := a
            , "unity-supply"        := b
            , "current-rps"         := c
            , "zombie-rewards"      := d
            , "nzs-count"           := e
            , "score-id"            := h
            , "score-epoch"         := i }
            (UDC_UVV|VaultData a b c d e h i)
        )
    )
    (defun UR_UVV|VaultScore:decimal ()
        @doc "Total weight across all participants -- the rps denominator. ZERO IS A LEGAL \
            \ VALUE and is exactly the case `XI_UVV|Inject` branches on."
        (at "vault-score" (UR_UVV|Vault))
    )
    (defun UR_UVV|VaultSupply:decimal ()
        @doc "Unity sitting in the vault as claimable rewards."
        (at "unity-supply" (UR_UVV|Vault))
    )
    (defun UR_UVV|EpochCloseRps:decimal (epoch:integer)
        @doc "The rps at which <epoch> closed. Defaults to 0.0 for an epoch that has not \
            \ closed, which is only ever the current one."
        (with-default-read UVV|Epoch (int-to-str 10 epoch)
            {"close-rps" : 0.0} {"close-rps" := r} r)
    )
    (defun URC_UVV|CeilingRps:decimal (ouronet-account:string)
        @doc "The rps a participant's accrual is measured UP TO. \
            \ \
            \ For a live participant that is simply the vault's current rps. For one whose \
            \ weight was retired by a re-link it is the rps its own generation closed at -- so \
            \ it keeps everything it earned while it held weight, and earns nothing from \
            \ injections made after it stopped."
        (let
            (
                (e:integer (at "epoch" (UR_UVV|User ouronet-account)))
            )
            (if (= e (at "score-epoch" (UR_UVV|Vault)))
                (UR_UVV|VaultRps)
                (UR_UVV|EpochCloseRps e)
            )
        )
    )
    (defun UR_UVV|VaultRps:decimal ()
        @doc "The vault's reward-per-share, at 48 decimals."
        (at "current-rps" (UR_UVV|Vault))
    )
    (defun UR_UVV|ZombieRewards:decimal ()
        @doc "Unity injected while the vault had no weight to divide it by. Held in limbo, \
            \ flushed into the next injection that has somebody to pay."
        (at "zombie-rewards" (UR_UVV|Vault))
    )
    (defun UR_UVV|IzScoreCritical:bool (score-id:string)
        @doc "Is <score-id> the Score this vault depends on? \
            \ \
            \ FOR AQP TO ASK BEFORE IT TOUCHES A SCORE. A Score the vault is linked to cannot \
            \ be retired, re-pointed or wound down without stranding every Unity claimant, so \
            \ the scoring side needs a way to find out. \
            \ \
            \ THERE IS NO `iz-unity` FLAG ON THE SCORE, deliberately. A boolean stored beside \
            \ the Score would be a second copy of this fact, and the two could disagree the \
            \ moment a re-link happened without it. The vault's own `score-id` is the single \
            \ record of what the vault uses; asking it cannot be stale. \
            \ \
            \ A READ, SO `UR_`. It returns a verdict rather than enforcing one -- the caller \
            \ decides what a critical Score means for the operation it is attempting."
        (and (!= score-id "") (= score-id (UR_UVV|ScoreId)))
    )
    (defun UR_UVV|ScoreId:string ()
        @doc "The AQP Score this vault captures its weights from, \"\" until linked."
        (at "score-id" (UR_UVV|Vault))
    )
    (defun UR_UVV|User:object{UVV|UserSchema} (ouronet-account:string)
        @doc "One participant's row, VERBATIM, defaulting to a clean slate. \
            \ \
            \ IT NO LONGER ZEROES A STALE SCORE, and that correction is the whole fix. Reading \
            \ a retired weight as 0 made the account's unbanked accrual compute to nothing, so \
            \ a re-link silently destroyed everything earned since each participant was last \
            \ settled. Staleness is now expressed as a CEILING on the rps \
            \ (`URC_UVV|CeilingRps`) rather than as a lie about the weight: the weight is real, \
            \ it simply stops earning at the moment its generation closed."
        (with-default-read UVV|VaultUser ouronet-account
            (UDC_UVV|UserData 0.0 0.0 0.0 0)
            { "user-score"      := a
            , "last-rps"        := b
            , "pending-rewards" := c
            , "epoch"           := d }
            (UDC_UVV|UserData a b c d)
        )
    )
    (defun UR_UVV|UserScore:decimal (ouronet-account:string)
        @doc "The participant's LIVE weight: its stored score if it belongs to the current \
            \ generation, otherwise zero. This is the figure the vault's totals are about -- \
            \ what is still earning. Use the row itself when you need the historical weight an \
            \ unbanked claim is measured against."
        (let
            (
                (u:object{UVV|UserSchema} (UR_UVV|User ouronet-account))
            )
            (if (= (at "epoch" u) (at "score-epoch" (UR_UVV|Vault)))
                (at "user-score" u)
                0.0
            )
        )
    )
    (defun UR_UVV|UserLastRps:decimal (ouronet-account:string)
        (at "last-rps" (UR_UVV|User ouronet-account))
    )
    (defun UR_UVV|UserPending:decimal (ouronet-account:string)
        (at "pending-rewards" (UR_UVV|User ouronet-account))
    )
    (defun URC_UVV|ClaimableExact:decimal (ouronet-account:string)
        @doc "What <ouronet-account> has earned, UNROUNDED -- `pending + weight x rps growth`. \
            \ \
            \ THE VAULT'S BOOKS ARE KEPT IN THIS FIGURE, not the rounded one. `unity-supply` is \
            \ the sum of these across every participant, exactly, which is what lets the vault \
            \ reach zero when everyone has collected instead of retaining a residue nobody can \
            \ reach. Rounding happens once, at the moment Unity actually moves. \
            \ \
            \ Measured to the CEILING, not the current rps: for a live participant they are the \
            \ same, but one retired by an eject stops at the rps its generation closed at."
        (let
            (
                (u:object{UVV|UserSchema} (UR_UVV|User ouronet-account))
            )
            (+ (at "pending-rewards" u)
               (* (at "user-score" u)
                  (- (URC_UVV|CeilingRps ouronet-account) (at "last-rps" u))))
        )
    )
    (defun URC_UVV|Claimable:decimal (ouronet-account:string)
        @doc "What <ouronet-account> can actually be PAID: its exact claim, floored to Unity's \
            \ 12 decimals. \
            \ \
            \ THERE IS NO LAST-CLAIMANT BRANCH, and that is the point of the design. `coin`'s \
            \ vault quotes its final claimant the WHOLE claimable supply, because its rounding \
            \ remainders accumulate inside that figure and no ordinary collect can reach them \
            \ -- which forces it to track how many claimants remain, and that count going wrong \
            \ hands somebody the entire vault. Here each remainder is swept into \
            \ `zombie-rewards` the moment it is created and paid out at the next injection, so \
            \ nothing is ever stranded and there is nothing to count. \
            \ \
            \ O(1): nothing here walks the participants."
        (floor (URC_UVV|ClaimableExact ouronet-account) UNITY|DECIMALS)
    )
    (defun UEV_UVV|ChainZero ()
        @doc "Aborts unless this is the home chain. THE VAULT IS A CHAIN-0 OBJECT. \
            \ \
            \ UNITY is deployed on all ten chains because native Unity is a coin -- balances, \
            \ escrow and the volumetric fee exist everywhere. The Vesta Vault does not: there \
            \ is one vault, on chain 0, and the ten copies of this module each carry their own \
            \ empty copy of its tables. \
            \ \
            \ WITHOUT THIS GATE THOSE COPIES ARE WRITABLE, and that is the hazard -- not that \
            \ an operation fails off chain 0, but that it SUCCEEDS against a parallel vault \
            \ nobody is watching. A score linked on chain 5 looks linked; rewards injected \
            \ there are real Unity that no claimant on chain 0 can ever see. \
            \ \
            \ SAME SHAPE AS `coin`'s `UEV_ChainZero` (`coin-live.pact:1034`), which guards the \
            \ UrStoa surface for exactly this reason, and it is deliberately the FIRST form in \
            \ each body so the refusal names the real problem. \
            \ \
            \ IT RUNS BEFORE THE AUTHORISATION GATE, WHICH LOOKS LIKE A RULE BREAK AND IS NOT. \
            \ The 2026-09-14 ruling puts `compose-capability` of an admin gate ahead of \
            \ business `enforce`s, because a state-dependent business rule can REFUSE EVERY \
            \ CALLER and leave the authorisation gate unreached -- at which point deleting the \
            \ gate would not change a single test result. That argument needs the first check \
            \ to be able to fail on the chain the code runs on. This one cannot: it is \
            \ constant per deployment, so on chain 0 it always passes and `P|UEV_IMC` / \
            \ `GOV|STOA_MASTERS` below it is always exercised. On the other nine chains \
            \ nothing is meant to be reachable at all. `coin` orders it the same way \
            \ (`A_InitialiseStoaChain`: `UEV_ChainZero` then `with-capability (GOVERNANCE)`). \
            \ \
            \ READERS ARE NOT GATED, and that is a considered deviation from `coin`, which \
            \ gates its UrStoa readers too. `UR_UVV|Vault` is a `with-default-read` onto a \
            \ fresh-vault default, so every UVV reader already answers zero off chain 0 -- \
            \ which is the truth there. And `URH_UnitySupplyAudit` reads two of them; gating \
            \ them would make the audit ABORT on nine chains instead of correctly reporting \
            \ `owed: 0.0`."
        (enforce
            (UC_UnityIzHomeChain (at "chain-id" (chain-data)))
            "Unity Vesta Vault operations are restricted to ChainId 0"
        )
    )
    (defun WW_UVV|Vault:string (row:object{UVV|VaultSchema})
        @doc "UPSERT the vault's global row. Upsert because the first injection writes the row \
            \ every later one updates. \
            \ \
            \ CALLERS BUILD <row> AS `(+ {overrides} current)` -- OVERRIDES ON THE LEFT. Pact's \
            \ object `+` is LEFT-BIASED: `(+ {a:1} {a:2})` is `{a:1}`. Written the natural way \
            \ round, `(+ current {overrides})`, every override is silently discarded and this \
            \ function writes the row back unchanged -- no error, no diagnostic, and an inject \
            \ that reports success while moving nothing. All eight call sites had it backwards \
            \ once; pinned by <<U-OBJ>> in the harness."
        (require-capability (SECURE))
        (write UVV|Vault UVV|VAULT-KEY row)
    )
    (defun WW_UVV|Epoch:string (epoch:integer close-rps:decimal)
        @doc "UPSERT the rps a score generation closed at. Written once per re-link."
        (require-capability (SECURE))
        (write UVV|Epoch (int-to-str 10 epoch) {"close-rps" : close-rps})
    )
    (defun WW_UVV|User:string (ouronet-account:string row:object{UVV|UserSchema})
        @doc "UPSERT one participant's row."
        (require-capability (SECURE))
        (write UVV|VaultUser ouronet-account row)
    )
    (defun XB_UVV|Sync:string (ouronet-account:string new-score:decimal)
        @doc "Set <ouronet-account>'s vault weight to <new-score>. The ONE way a score ever changes. \
            \ \
            \ IMC-GATED, because the caller is the scoring module and not a signer -- the same \
            \ reason `XE_Mint` is. `XB_` rather than `XE_` so the vault's own REPL fixtures and \
            \ any future internal rebalance can reach it. \
            \ \
            \ AUTHORISATION ONLY, NO BUSINESS ENFORCE, and that is a deliberate refusal to add \
            \ safety checks. Pact has no exception handling: an `enforce` here that fails on \
            \ GLOBAL state would fail identically for every ouronet-account, for ever, and no \
            \ fix-forward transaction could repair it because any repair write would go \
            \ through the same broken invariant. A wrong number that is visible beats a \
            \ correct check that can brick every payout on the chain. Clamp and flag, never \
            \ enforce and abort."
        (UEV_UVV|ChainZero)
        (P|UEV_IMC)
        (with-capability (UVV|SYNC ouronet-account new-score)
            (XI_UVV|SetScore ouronet-account (if (< new-score 0.0) 0.0 new-score))
        )
    )
    (defun XE_UVV|LinkScore:string (score-id:string)
        @doc "Point the vault at the AQP Score it draws its weights from. \
            \ \
            \ IT ONLY WRITES THE ID. It retires nothing, settles nothing and touches no \
            \ participant -- because it can only run on a vault that has no Score, and such a \
            \ vault has no live weight to retire. That is the whole reason for the \
            \ precondition below. \
            \ \
            \ REFUSING A SECOND LINK IS A SAFETY PROPERTY, not a limitation. Linking used to \
            \ retire the existing population as a side effect, so a wrong id silently wiped \
            \ every live weight in the vault. Now a vault that is already linked simply says \
            \ no: to change Score you must EJECT first, which is a separate call that names \
            \ what it does. A swap is a retire followed by an add, and it should read that way. \
            \ \
            \ IT DOES NOT VALIDATE THE SCORE. Whether <score-id> is a real Score, whether a \
            \ staking pool employs it, and whether anything is staked in it yet are the \
            \ CALLER's conditions -- UNITY cannot see AQP's tables and has no business \
            \ guessing. That is why this sits behind the IMC gate: the orchestrator that checks \
            \ them lives in Stage 2, where both this vault and the Score module are visible. \
            \ \
            \ IT RIDES THE ORDINARY CHAIN, AND THAT IS NOT AN ACCIDENT. This gate is satisfied \
            \ from the CALL STACK, so the orchestrator's module must hold a capability guard \
            \ registered in the inter-module chain -- and orchestrators get replaced. When \
            \ there was a single chain, `A_SealImp` froze this one too, so sealing before the \
            \ Stage 2 Talos guard was registered left the vault unlinkable to any Score, by \
            \ anyone, for ever, with no recovery: a deploy-order trap whose only mitigation \
            \ was a sentence in a runbook. The critical chain now carries the mint alone, this \
            \ one stays mutable, and the trap is gone rather than documented. See <<U-SEAL>>."
        (UEV_UVV|ChainZero)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (enforce (= "" (UR_UVV|ScoreId))
                (format "UVV is already linked to Score {} -- eject it before linking another"
                        [(UR_UVV|ScoreId)]))
            (WW_UVV|Vault (+ { "score-id" : score-id } (UR_UVV|Vault)))
            (format "UVV linked to Score {}" [score-id])
        )
    )
    (defun XI_UVV|Receive:string (amount:decimal fee:bool)
        @doc "Take CUSTODY of <amount> and then account for it -- the pair, in that order. \
            \ \
            \ `XI_UVV|Inject` only moves NUMBERS: it raises the rps and the claimable supply. \
            \ It does not move Unity, because one of its callers has already moved it. Every \
            \ OTHER caller must put the money somewhere first, and that somewhere is the \
            \ vault's own account. \
            \ \
            \ MISSING THIS CONJURES MONEY. A fee debited from a sender and passed straight to \
            \ `XI_UVV|Inject` leaves no account holding it while the vault's books say it is \
            \ owed -- the supply ledger and the sum of balances drift apart silently, and the \
            \ first claimant to collect discovers the pot is short. Measured on this module \
            \ before the fix: 505.72 Unity unbacked. `URH_UnitySupplyAudit` is the check."
        (require-capability (SECURE))
        (with-capability (CREDIT UVV|KONTO)
            (XI_Credit UVV|KONTO UVV|GUARD amount)
        )
        (XI_UVV|Inject amount)
            (if fee
                (let
                    (
                        (tally:object{UnityFeeTallySchema} (UR_UnityFeeTally))
                    )
                    (WW_FeeTally (+ (at "fee-injected" tally) amount)
                                 (+ (at "fee-events" tally) 1))
                )
                "not a fee -- not tallied"
            )
    )
    (defun XI_UVV|Inject:string (amount:decimal)
        @doc "Put <amount> of Unity into the vault and make it claimable. \
            \ \
            \ TWO BRANCHES, AND THE SECOND IS THE WHOLE REASON THIS IS NOT `coin`'s INJECT. \
            \ \
            \   score > 0  FLUSH. The effective amount is <amount> PLUS anything previously \
            \              parked as zombie, and the rps rises by effective/score. The zombie \
            \              pot is consumed, so money parked in an empty vault is paid to the \
            \              first participants rather than stranded. \
            \   score = 0  PARK. Nobody is owed anything, so there is no denominator to divide \
            \              by. The amount is added to `zombie-rewards` and NOTHING ELSE moves \
            \              -- not the rps, not the claimable supply. \
            \ \
            \ `coin`'s vault has no second branch: it computes `(/ amount vault-score)` flat, \
            \ so an injection into an empty vault aborts on division by zero. Unity cannot \
            \ live with that, because injections are produced by ORDINARY TRANSFERS -- an \
            \ aborting inject would abort the transfer that caused it, and the chain's money \
            \ would stop moving the moment the vault happened to be empty. \
            \ \
            \ CALLED AN ARBITRARY NUMBER OF TIMES PER BLOCK, by design: once from the coinbase \
            \ and once per fee-bearing transfer. Every branch is O(1), so that costs nothing."
        (require-capability (SECURE))
        (let
            (
                (v:object{UVV|VaultSchema} (UR_UVV|Vault))
            )
            (let
                (
                    (score:decimal (at "vault-score" v))
                    (zombie:decimal (at "zombie-rewards" v))
                )
                (if (> score 0.0)
                    (let
                        (
                            (effective:decimal (+ amount zombie))
                        )
                        (let
                            (
                                (gained:decimal (floor (/ effective score) UVV|RPS-PRECISION))
                            )
                            (WW_UVV|Vault
                            (+ { "current-rps"    : (+ (at "current-rps" v) gained)
                               , "unity-supply"   : (+ (at "unity-supply" v) (* gained score))
                               , "zombie-rewards" : (- effective (* gained score))
                               }
                               v))
                        (format "injected {} (incl. {} released from limbo)"
                                [effective zombie])
                    ))
                    (do
                        (WW_UVV|Vault (+ { "zombie-rewards" : (+ zombie amount) } v))
                        (format "parked {} -- the vault has no score to divide by" [amount])
                    )
                )
            )
        )
    )
    (defun XI_UVV|Settle:string (ouronet-account:string)
        @doc "Bank whatever <ouronet-account> has earned since it was last settled, and re-anchor it to \
            \ the current rps. \
            \ \
            \ Called before ANY change to a score. Without it a score change would silently \
            \ re-price history: the claim is score x rps-growth, so raising the score first \
            \ would pay the new weight for a period the ouronet-account did not hold it, and lowering \
            \ it first would confiscate earnings already accrued."
        (require-capability (SECURE))
        (let
            (
                (u:object{UVV|UserSchema} (UR_UVV|User ouronet-account))
                (rps:decimal (UR_UVV|VaultRps))
            )
            (let
                (
                    (stale:bool (!= (at "epoch" u) (at "score-epoch" (UR_UVV|Vault))))
                )
                (WW_UVV|User ouronet-account
                    (UDC_UVV|UserData
                        (if stale 0.0 (at "user-score" u))
                        rps
                        (URC_UVV|ClaimableExact ouronet-account)
                        (at "score-epoch" (UR_UVV|Vault))))
            )
        )
    )
    (defun XI_UVV|SetScore:string (ouronet-account:string new-score:decimal)
        @doc "Set <ouronet-account>'s weight to <new-score> ABSOLUTELY, banking what it has \
            \ earned first, and move the vault's totals by the difference. \
            \ \
            \ IT IS A CHECKPOINT, exactly as a stake or an unstake is. `coin`'s `C_URV|Stake` \
            \ banks pending rewards, then moves the weights, then re-anchors the account's rps; \
            \ this does the same through `XI_UVV|Settle`. Changing a weight without banking \
            \ first would re-price history -- a claim is weight x rps-growth, so a raise would \
            \ pay the new weight for a period the account did not hold it, and a cut would \
            \ confiscate what was already earned. \
            \ \
            \ ABSOLUTE, NOT A DELTA: every call re-anchors to the account's true current \
            \ weight, so a missed or doubled call self-corrects at the next sync instead of \
            \ compounding into permanent drift in the denominator every payout divides by."
        (require-capability (SECURE))
        (let
            (
                (was-live:bool (> (UR_UVV|UserScore ouronet-account) 0.0))
                (was-owed:bool (> (URC_UVV|Claimable ouronet-account) 0.0))
            )
            (XI_UVV|Settle ouronet-account)
            (let
                (
                    (v:object{UVV|VaultSchema} (UR_UVV|Vault))
                    (u:object{UVV|UserSchema} (UR_UVV|User ouronet-account))
                    (old:decimal (UR_UVV|UserScore ouronet-account))
                )
                (WW_UVV|User ouronet-account
                    (UDC_UVV|UserData new-score (at "last-rps" u) (at "pending-rewards" u)
                                      (at "score-epoch" v)))
                (WW_UVV|Vault
                    (+ { "vault-score" : (+ (at "vault-score" v) (- new-score old))
                       , "nzs-count"   :
                           (+ (at "nzs-count" v)
                              (- (if (> new-score 0.0) 1 0) (if (> old 0.0) 1 0))) }
                       v))
            )
        )
    )
    (defun A_UVV|RegisterDalos:string (dalos:module{stoa-ns.StoaAccountReaderV1})
        @doc "REGISTER the Ouronet account registry the vault resolves claimants through. \
            \ \
            \ CHAIN 0 ONLY, AND A POST-DEPLOY STEP. UNITY ships to all ten chains before DALOS \
            \ exists in any deploy round, so this cannot be folded into the module. \
            \ \
            \ EXACTLY TWO PATHS DEPEND ON IT, and they are the two that resolve an OURONET \
            \ ACCOUNT -- `XB_UVV|Sync` (through `UVV|SYNC`, which asks DALOS whether the \
            \ account is real) and `C_UVV|Collect` (through `UVV|COLLECT` for ownership and \
            \ `UR_AccountStoa` for the payout address). Until this runs, both abort on \
            \ `row not found`. \
            \ \
            \ `XE_UVV|LinkScore` IS NOT ONE OF THEM, and an earlier draft of this note said it \
            \ was. Linking names a Score id and touches no account, so a vault can be linked \
            \ before the handle exists. Everything else in UNITY is likewise unaffected: \
            \ balances, transfers, bulk transfers, cross-chain, escrow, the volumetric fee -- \
            \ including its settlement into the vault -- and the mint never resolve an Ouronet \
            \ name, so none of them touch this row. \
            \ \
            \ ADMIN, BECAUSE THE ARGUMENT IS AN AUTHORITY AND NOT A SETTING. Whatever is \
            \ registered here answers \"who owns this claim\" and \"where is it paid\". A wrong \
            \ or hostile module could redirect every payout, which is why this is \
            \ `GOV|STOA_MASTERS` and why the handle is stored rather than accepted per-call. \
            \ \
            \ RE-REGISTERABLE ON PURPOSE. DALOS can be redeployed, and a module reference \
            \ binds to a module NAME rather than to a hash, so an upgrade does not invalidate \
            \ the row -- but a migration to a differently-named registry would, and locking \
            \ this would mean a dead vault. The admin key is the control, not immutability."
        (UEV_UVV|ChainZero)
        (with-capability (GOV|STOA_MASTERS)
            (write UVV|Dalos UVV|DALOS-KEY {"dalos" : dalos})
        )
        (format "Unity Vesta Vault will resolve claimants through {}" [dalos])
    )
    (defun A_UVV|EjectScore:string ()
        @doc "EJECT the vault's Score: retire every weight it set, bank nothing, lose nothing, \
            \ and leave the vault linked to no Score at all. \
            \ \
            \ THIS IS THE DESTRUCTIVE HALF, AND IT HAS ITS OWN NAME FOR THAT REASON. It used \
            \ to be fused into linking, so pointing the vault at a new Score ALSO wiped the \
            \ live population's weights -- and a mislinked id would have done that silently. \
            \ Split, the wipe is something a caller has to ask for. \
            \ \
            \ IT IS ALSO THE ONLY WAY TO MAKE A SCORE UNCRITICAL. A Score the vault is linked \
            \ to cannot be managed, because any change to it re-prices claims the vault has \
            \ already accrued; `UR_UVV|IzScoreCritical` is how the Score side asks. Ejecting is \
            \ what releases it. \
            \ \
            \ ONE WRITE, NOT A WALK OVER THE HOLDERS. The epoch is bumped and the rps that \
            \ generation CLOSED at is recorded, so every participant is retired lazily when \
            \ next touched -- `XI_UVV|Settle` banks its accrual up to that ceiling and drops \
            \ its weight. Logically this IS a mass unstake: every weight to zero, every reward \
            \ banked. What it avoids is STORING that result per row, which is what would make \
            \ it unbounded and force it into a paged recipe. \
            \ \
            \ NOTHING ALREADY EARNED IS LOST. An earlier version bumped the epoch without the \
            \ ceiling, and every participant silently forfeited whatever it had accrued since \
            \ its last settle. \
            \ \
            \ UNITY'S OWN ADMIN, NOT THE INTER-MODULE GATE. Ejecting is the vault's business \
            \ and needs nothing from AQP: it retires weights this module already holds, and \
            \ its only precondition is internal. So it answers to the Stoa masters directly \
            \ rather than to whichever modules happen to sit in the IMP chain -- an operation \
            \ that wipes every weight in the vault should not be reachable by anything that \
            \ merely holds a registered guard."
        (UEV_UVV|ChainZero)
        (with-capability (GOV|STOA_MASTERS)
        (with-capability (SECURE)
            (let
                (
                    (v:object{UVV|VaultSchema} (UR_UVV|Vault))
                )
                (WW_UVV|Epoch (at "score-epoch" v) (at "current-rps" v))
                (WW_UVV|Vault
                    (UDC_UVV|VaultData
                        0.0                                 
                        (at "unity-supply" v)               
                        (at "current-rps" v)
                        (at "zombie-rewards" v)
                        0                                   
                        ""                                  
                        (+ 1 (at "score-epoch" v))))
                (format "UVV ejected Score {} -- epoch {} closed at rps {}, weights retired"
                        [(at "score-id" v) (at "score-epoch" v) (at "current-rps" v)])
            )
        ))
    )
    (defun C_UVV|Inject:string (unity-account:string amount:decimal)
        @doc "Donate <amount> of your own Unity into the Vesta Vault, for anybody to earn. \
            \ \
            \ PERMISSIONLESS BY DESIGN. There is nothing to protect: the money moves OUT of \
            \ the caller's unity-account and into a pot the caller has no special claim on. It is \
            \ also what makes the escrow sweep work without a privileged operator. \
            \ \
            \ Taxed like any other movement, because it IS one -- the fee lands in the same \
            \ vault a moment later."
        (UEV_UVV|ChainZero)
        (with-capability (UVV|INJECT amount)
            (with-capability (DEBIT unity-account)
                (XI_Debit unity-account amount)
            )
            (XI_UVV|Receive amount false)
        )
    )
    (defun C_UVV|Collect:string (ouronet-account:string payment-guard:guard)
        @doc "Pay out everything <ouronet-account> has earned, TO ITS PAYMENT ACCOUNT. \
            \ \
            \ PARTICIPANTS ARE OURONET ACCOUNTS, NOT UNITY ACCOUNTS. The weight comes from an \
            \ AQP Score, keyed by Ouronet account, so the vault's ledger is keyed that way too. \
            \ Unity is a Stoa fungible and cannot be credited to an Ouronet name, so the \
            \ destination is resolved through DALOS AT PAYOUT -- not cached, because an account \
            \ can rotate its payment address and a stored copy would keep paying the old one. \
            \ \
            \ <payment-guard> IS ONLY USED IF THE ADDRESS HAS NO UNITY ACCOUNT YET -- a first \
            \ collect opens it, so holding Unity is not a precondition of earning it. It is \
            \ validated against the address by `UEV_Reserved`, so it cannot open somebody \
            \ else's. An existing address keeps its own guard. \
            \ \
            \ THE ROUNDING REMAINDER IS RECYCLED, NOT STRANDED. The claim is held unrounded in \
            \ the vault's books and floored only here, where Unity actually moves; the sliver \
            \ between the two goes to `zombie-rewards` and is paid out at the next injection. \
            \ That is why this vault needs no last-claimant sweep and no claimant counters. \
            \ \
            \ IT NEVER MINTS -- a transfer out of a pot already filled by injections."
        (UEV_UVV|ChainZero)
        (with-capability (UVV|COLLECT ouronet-account)
            (let
                (
                    (exact:decimal (URC_UVV|ClaimableExact ouronet-account))
                    (owed:decimal (URC_UVV|Claimable ouronet-account))
                    (ref-DALOS:module{stoa-ns.StoaAccountReaderV1} (UR_UVV|Dalos))
                )
                (if (> owed 0.0)
                    (let
                        (
                            (payment-account:string (ref-DALOS::UR_AccountStoa ouronet-account))
                        )
                        (if (UEV_IzAccount payment-account)
                            true
                            (UEV_Reserved payment-account payment-guard))
                        (XI_UVV|Settle ouronet-account)
                        (WW_UVV|User ouronet-account
                            (UDC_UVV|UserData
                                (at "user-score" (UR_UVV|User ouronet-account))
                                (at "last-rps" (UR_UVV|User ouronet-account))
                                0.0
                                (at "epoch" (UR_UVV|User ouronet-account))))
                        (WW_UVV|Vault
                            (+ { 
                                 "unity-supply"   : (- (UR_UVV|VaultSupply) exact)
                               , "zombie-rewards" : (+ (UR_UVV|ZombieRewards) (- exact owed)) }
                               (UR_UVV|Vault)))
                        (with-capability (DEBIT UVV|KONTO)
                            (XI_Debit UVV|KONTO owed)
                        )
                        (with-capability (CREDIT payment-account)
                            (XI_Credit payment-account
                                (if (UEV_IzAccount payment-account)
                                    (UR_Guard payment-account)
                                    payment-guard)
                                owed)
                        )
                        (format "collected {} Unity to {}" [owed payment-account])
                    )
                    "nothing to collect"
                )
            )
        )
    )
)

;; --- tables for 01_UNITY.pact (11 defined) ---
;; NEW MODULE this round -- not live on chain, so its tables do
;; not exist yet and these create-table calls are ACTIVE.
(create-table coin-table)
(create-table LocalSupply)
(create-table P|T)
(create-table P|MT)
(create-table UNITY|SealTable)
(create-table UNITY|CriticalIMP)
(create-table UNITY|FeeTally)
(create-table UVV|Vault)
(create-table UVV|VaultUser)
(create-table UVV|Epoch)
(create-table UVV|Dalos)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/01_U_CT.pact ===============
(interface DiaStoaPidV2
    @doc "Exposes the UR Function that Reads STOA Price in Dollars (STOA-PID) via Dia Oracle on Chain 2"
    (defun UR_STOA-PID|Price:decimal ())
)
(interface OuronetConstantsV2
    @doc "Exported Constants as Functions from this Module via interface"
    (defun CT_NS_USE ())
    (defun CT_GOV|UTILS ())
    (defun CT_DPTF-FeeLock ())
    (defun CT_ATS-FeeLock ())
    (defun CT_STOA_PRECISION ())
    (defun CT_MIN_PRECISION ())
    (defun CT_MAX_PRECISION ())
    (defun CT_FEE_PRECISION ())
    (defun CT_MIN_DESIGNATION_LENGTH ())
    (defun CT_MAX_TOKEN_NAME_LENGTH ())
    (defun CT_MAX_TOKEN_TICKER_LENGTH ())
    (defun CT_ACCOUNT_ID_PROH-CHAR ())
    (defun CT_ACCOUNT_ID_MAX_LENGTH ())
    (defun CT_BAR ())
    (defun CT_NUMBERS ())
    (defun CT_CAPITAL_LETTERS ())
    (defun CT_NON_CAPITAL_LETTERS ())
    (defun CT_SPECIAL ())
    (defun CT_ET ())
    (defun CT_DEB ())
    (defun CT_C1 ())
    (defun CT_C2 ())
    (defun CT_C3 ())
    (defun CT_C4 ())
    (defun CT_C5 ())
    (defun CT_C6 ())
    (defun CT_C7 ())
    (defun CT_N00 ())
    (defun CT_N01 ())
    (defun CT_N11 ())
    (defun CT_N12 ())
    (defun CT_N13 ())
    (defun CT_N14 ())
    (defun CT_N15 ())
    (defun CT_N16 ())
    (defun CT_N17 ())
    (defun CT_N21 ())
    (defun CT_N22 ())
    (defun CT_N23 ())
    (defun CT_N24 ())
    (defun CT_N25 ())
    (defun CT_N26 ())
    (defun CT_N27 ())
    (defun CT_N31 ())
    (defun CT_N32 ())
    (defun CT_N33 ())
    (defun CT_N34 ())
    (defun CT_N35 ())
    (defun CT_N36 ())
    (defun CT_N37 ())
    (defun CT_N41 ())
    (defun CT_N42 ())
    (defun CT_N43 ())
    (defun CT_N44 ())
    (defun CT_N45 ())
    (defun CT_N46 ())
    (defun CT_N47 ())
    (defun CT_N51 ())
    (defun CT_N52 ())
    (defun CT_N53 ())
    (defun CT_N54 ())
    (defun CT_N55 ())
    (defun CT_N56 ())
    (defun CT_N57 ())
    (defun CT_N61 ())
    (defun CT_N62 ())
    (defun CT_N63 ())
    (defun CT_N64 ())
    (defun CT_N65 ())
    (defun CT_N66 ())
    (defun CT_N67 ())
    (defun CT_N71 ())
    (defun CT_N72 ())
    (defun CT_N73 ())
    (defun CT_N74 ())
    (defun CT_N75 ())
    (defun CT_N76 ())
    (defun CT_N77 ())
)
(module U|CT GOV
    @doc "Constants library: exposes Ouronet's global constants as nullary functions \
        \ (implements OuronetConstantsV2 and DiaStoaPidV2). Provides namespace/keyset roots, \
        \ fee locks, precision/length limits, the alphabet and prohibited-char sets, the ET \
        \ (elite-auryn thresholds) and DEB (elite bonus multipliers) arrays, and elite \
        \ class/tier name strings. Also holds UR_STOA-PID|Price, a stubbed STOA/USD oracle \
        \ price."
    (implements OuronetConstantsV2)
    (implements DiaStoaPidV2)
    (defconst GOV|DEMIURGOI                             (+ (CT_NS_USE) ".dh_master-keyset"))
    (defcap GOV ()                                      (compose-capability (GOV|U|CT_ADMIN)))
    (defcap GOV|U|CT_ADMIN ()                           (enforce-guard (CT_GOV|UTILS)))
    (defun CT_NamespaceMain ()                          (at 0 ["ouronet-ns"]))
    (defun CT_NamespaceTest ()                          (at 0 ["free"]))
    (defun CT_NS_USE                                    ()            (CT_NamespaceMain))
    (defun CT_GOV|UTILS ()                              (keyset-ref-guard GOV|DEMIURGOI))
    (defun CT_DPTF-FeeLock ()
        (if
            (= (CT_NS_USE) (CT_NamespaceTest))
            1.0
            10000.0
        )
    )
    (defun CT_ATS-FeeLock ()
        (/ (CT_DPTF-FeeLock) 10.0)
    )
    (defun CT_STOA_PRECISION () 12)
    (defun CT_MIN_PRECISION () 2)
    (defun CT_MAX_PRECISION () 24)
    (defun CT_FEE_PRECISION () 4)
    (defun CT_MIN_DESIGNATION_LENGTH () 2)
    (defun CT_MAX_TOKEN_NAME_LENGTH () 50)
    (defun CT_MAX_TOKEN_TICKER_LENGTH () 30)
    (defun CT_ACCOUNT_ID_PROH-CHAR () ["$" "¢" "£"])
    (defun CT_ACCOUNT_ID_MAX_LENGTH () 256)
    (defun CT_BAR () (at 0 ["|"]))
    (defun CT_NUMBERS ()
        ["0" "1" "2" "3" "4" "5" "6" "7" "8" "9"]
    )
    (defun CT_CAPITAL_LETTERS ()
        ["A" "B" "C" "D" "E" "F" "G" "H" "I" "J" "K" "L" "M" "N" "O" "P" "Q" "R" "S" "T" "U" "V" "W" "X" "Y" "Z"]
    )
    (defun CT_NON_CAPITAL_LETTERS ()
        ["a" "b" "c" "d" "e" "f" "g" "h" "i" "j" "k" "l" "m" "n" "o" "p" "q" "r" "s" "t" "u" "v" "w" "x" "y" "z"]
    )
    (defun CT_SPECIAL () ["|" "-" "^"])
    (defun CT_ET ()
        @doc "Represents the Total-Elite-Auryn (vested and non-vested) to increase in Elite-Account Rank"
        [0.0 1.0 2.0 5.0 10.0 20.0 50.0 100.0
        105.0 110.0 125.0 150.0 200.0 350.0 600.0
        610.0 620.0 650.0 700.0 800.0 1100.0 1600.0
        1650.0 1700.0 1850.0 2100.0 2600.0 4100.0 6600.0
        6700.0 6800.0 7100.0 7600.0 8600.0 11600.0 16600.0
        17100.0 17600.0 19100.0 21600.0 26600.0 41600.0 66600.0
        67600.0 68600.0 71600.0 76600.0 86600.0 116600.0 166600.0]
    )
    (defun CT_DEB ()
        @doc "Represents the Demiourgos Elite Bonus as non-percentual, direct multipler"
        [1.0 1.01 1.02 1.03 1.04 1.05 1.06 1.07
        1.09 1.11 1.13 1.15 1.17 1.19 1.21
        1.24 1.27 1.30 1.33 1.36 1.39 1.42
        1.47 1.52 1.57 1.62 1.67 1.72 1.77
        1.85 1.93 2.01 2.09 2.17 2.25 2.33
        2.46 2.59 2.72 2.85 2.98 3.11 3.24
        3.45 3.66 3.87 4.08 4.29 4.50 4.71]
    )
    (defun CT_C1 () (at 0 ["NOVICE"]))
    (defun CT_C2 () (at 0 ["INVESTOR"]))
    (defun CT_C3 () (at 0 ["ENTREPRENEUR"]))
    (defun CT_C4 () (at 0 ["MOGUL"]))
    (defun CT_C5 () (at 0 ["MAGNATE"]))
    (defun CT_C6 () (at 0 ["TYCOON"]))
    (defun CT_C7 () (at 0 ["DEMIURG"]))
    (defun CT_N00 () (at 0 ["Infidel"]))
    (defun CT_N01 () (at 0 ["Indigent"]))
    (defun CT_N11 () (at 0 ["Fledgling"]))
    (defun CT_N12 () (at 0 ["Amateur"]))
    (defun CT_N13 () (at 0 ["Beginner"]))
    (defun CT_N14 () (at 0 ["Dabler"]))
    (defun CT_N15 () (at 0 ["Aspirant"]))
    (defun CT_N16 () (at 0 ["Enthusiast"]))
    (defun CT_N17 () (at 0 ["Partner"]))
    (defun CT_N21 () (at 0 ["Novice Investor"]))
    (defun CT_N22 () (at 0 ["Associate Investor"]))
    (defun CT_N23 () (at 0 ["Junior Investor"]))
    (defun CT_N24 () (at 0 ["Senior Investor"]))
    (defun CT_N25 () (at 0 ["Adept Investor"]))
    (defun CT_N26 () (at 0 ["Expert Investor"]))
    (defun CT_N27 () (at 0 ["Elite Investor"]))
    (defun CT_N31 () (at 0 ["Novice Entrepreneur"]))
    (defun CT_N32 () (at 0 ["Associate Entrepreneur"]))
    (defun CT_N33 () (at 0 ["Junior Entrepreneur"]))
    (defun CT_N34 () (at 0 ["Senior Entrepreneur"]))
    (defun CT_N35 () (at 0 ["Adept Entrepreneur"]))
    (defun CT_N36 () (at 0 ["Expert Entrepreneur"]))
    (defun CT_N37 () (at 0 ["Elite Entrepreneur"]))
    (defun CT_N41 () (at 0 ["Associate Mogul"]))
    (defun CT_N42 () (at 0 ["Junior Mogul"]))
    (defun CT_N43 () (at 0 ["Senior Mogul"]))
    (defun CT_N44 () (at 0 ["Adept Mogul"]))
    (defun CT_N45 () (at 0 ["Expert Mogul"]))
    (defun CT_N46 () (at 0 ["Elite Mogul"]))
    (defun CT_N47 () (at 0 ["Master Mogul"]))
    (defun CT_N51 () (at 0 ["Associate Magnate"]))
    (defun CT_N52 () (at 0 ["Junior Magnate"]))
    (defun CT_N53 () (at 0 ["Senior Magnate"]))
    (defun CT_N54 () (at 0 ["Adept Magnate"]))
    (defun CT_N55 () (at 0 ["Expert Magnate"]))
    (defun CT_N56 () (at 0 ["Elite Magnate"]))
    (defun CT_N57 () (at 0 ["Master Magnate"]))
    (defun CT_N61 () (at 0 ["Junior Tycoon"]))
    (defun CT_N62 () (at 0 ["Senior Tycoon"]))
    (defun CT_N63 () (at 0 ["Adept Tycoon"]))
    (defun CT_N64 () (at 0 ["Expert Tycoon"]))
    (defun CT_N65 () (at 0 ["Elite Tycoon"]))
    (defun CT_N66 () (at 0 ["Master Tycoon"]))
    (defun CT_N67 () (at 0 ["Grand-Master Tycoon"]))
    (defun CT_N71 () (at 0 ["Neophyte Demiurg"]))
    (defun CT_N72 () (at 0 ["Acolyte Demiurg"]))
    (defun CT_N73 () (at 0 ["Adept Demiurg"]))
    (defun CT_N74 () (at 0 ["Expert Demiurg"]))
    (defun CT_N75 () (at 0 ["Elite Demiurg"]))
    (defun CT_N76 () (at 0 ["Master Demiurg"]))
    (defun CT_N77 () (at 0 ["Grand-Master Demiurg"]))
    (defun UR_STOA-PID|Price:decimal ()
        0.1
    )
)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/02_U_G.pact ================
(interface OuronetGuardsV2
    @doc "Exported Functions from this Module via interface"
    (defun UC_Try (g:guard))
    (defun UEV_All:bool (guards:[guard]))
    (defun UEV_Any:bool (guards:[guard]))
    (defun UEV_GuardOfAll:guard (guards:[guard]))
    (defun UEV_GuardOfAny:guard (guards:[guard]))
)
(module U|G GOV
    @doc "Guard-combinator helpers (implements OuronetGuardsV2). Provides UEV_All (enforce \
        \ every guard in a list), UEV_Any (succeed if at least one passes, via the UC_Try \
        \ try-wrapper), and UEV_GuardOfAll / UEV_GuardOfAny which package those into \
        \ composite user-guards. Used wherever multiple guards must be enforced together or \
        \ as an either/or."
    (implements OuronetGuardsV2)
    (defcap GOV ()                                      (compose-capability (GOV|U|G_ADMIN)))
    (defcap GOV|U|G_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    (defun UC_Try (g:guard)
        @doc "Helper function used in <UEV_Any>"
        (try false (enforce-guard g))
    )
    (defun UEV_All:bool (guards:[guard])
        @doc "Enforces all guards in GUARDS"
        (map (enforce-guard) guards)
        true
    )
    (defun UEV_Any:bool (guards:[guard])
        @doc "Will succeed if at least one guard in GUARDS is successfully enforced."
        (enforce
            (< 0 (length (filter (= true) (map (UC_Try) guards))))
            "None of the guards passed"
        )
    )
    (defun UEV_GuardOfAll:guard (guards:[guard])
        @doc "Create a guard that only succeeds if every guard in GUARDS is successfully enforced."
        (enforce (< 0 (length guards)) "Guard list cannot be empty")
        (create-user-guard (UEV_All guards))
    )
    (defun UEV_GuardOfAny:guard (guards:[guard])
        @doc "Create a guard that succeeds if at least one guard in GUARDS is successfully enforced."
        (enforce (< 0 (length guards)) "Guard list cannot be empty")
        (create-user-guard (UEV_Any guards))
    )
)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/03_U_ST.pact ===============
(interface OuronetGasStationV2
    @doc "Exported Ouronet Gas Station Functions"
    (defun UR_chain-gas-price ())
    (defun UR_chain-gas-limit ())
    (defun URC_chain-gas-notional ())
    (defun UEV_max-gas-notional:guard (gasNotional:decimal))
    (defun UEV_enforce-below-gas-notional (gasNotional:decimal))
    (defun UEV_enforce-below-or-at-gas-notional (gasNotional:decimal))
    (defun UEV_max-gas-price:guard (gasPrice:decimal))
    (defun UEV_enforce-below-gas-price:bool (gasPrice:decimal))
    (defun UEV_enforce-below-or-at-gas-price:bool (gasPrice:decimal))
    (defun UEV_max-gas-limit:guard (gasLimit:integer))
    (defun UEV_enforce-below-gas-limit:bool (gasLimit:integer))
    (defun UEV_enforce-below-or-at-gas-limit:bool (gasLimit:integer))
)
(module U|ST GOV
    @doc "Gas-station helper library (implements OuronetGasStationV2). Reads gas price and \
        \ gas limit from chain-data, derives the gas notional (price * limit), and exposes a \
        \ family of UEV_ enforcers and user-guard builders that cap gas notional, gas price, \
        \ and gas limit (below vs below-or-at variants). Underpins Ouronet gas-station \
        \ spending limits."
    (implements OuronetGasStationV2)
    (defcap GOV ()                                      (compose-capability (GOV|U|ST_ADMIN)))
    (defcap GOV|U|ST_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    (defun UR_chain-gas-price ()
        @doc "Return gas price from chain-data"
        (at 'gas-price (chain-data))
    )
    (defun UR_chain-gas-limit ()
        @doc "Return gas limit from chain-data"
        (at 'gas-limit (chain-data))
    )
    (defun URC_chain-gas-notional ()
        @doc "Return gas limit * gas price from chain-data"
        (* (UR_chain-gas-price) (UR_chain-gas-limit))
    )
    (defun UEV_max-gas-notional:guard (gasNotional:decimal)
        @doc "Guard to enforce gas price * gas limit is smaller than or equal to GAS"
        (create-user-guard
            (UEV_enforce-below-or-at-gas-notional gasNotional)
        )
    )
    (defun UEV_enforce-below-gas-notional (gasNotional:decimal)
        (enforce (< (URC_chain-gas-notional) gasNotional)
            (format "Gas Limit * Gas Price must be smaller than {}" [gasNotional])
        )
    )
    (defun UEV_enforce-below-or-at-gas-notional (gasNotional:decimal)
        (enforce (<= (URC_chain-gas-notional) gasNotional)
            (format "Gas Limit * Gas Price must be smaller than or equal to {}" [gasNotional])
        )
    )
    (defun UEV_max-gas-price:guard (gasPrice:decimal)
        @doc "Guard to enforce gas price is smaller than or equal to GAS PRICE"
        (create-user-guard
            (UEV_enforce-below-or-at-gas-price gasPrice)
        )
    )
    (defun UEV_enforce-below-gas-price:bool (gasPrice:decimal)
        (enforce (< (UR_chain-gas-price) gasPrice)
            (format "Gas Price must be smaller than {}" [gasPrice])
        )
    )
    (defun UEV_enforce-below-or-at-gas-price:bool (gasPrice:decimal)
        (enforce (<= (UR_chain-gas-price) gasPrice)
            (format "Gas Price must be smaller than or equal to {}" [gasPrice])
        )
    )
    (defun UEV_max-gas-limit:guard (gasLimit:integer)
        @doc "Guard to enforce gas limit is smaller than or equal to GAS LIMIT"
        (create-user-guard
            (UEV_enforce-below-or-at-gas-limit gasLimit)
        )
    )
    (defun UEV_enforce-below-gas-limit:bool (gasLimit:integer)
        (enforce (< (UR_chain-gas-limit) gasLimit)
            (format "Gas Limit must be smaller than {}" [gasLimit])
        )
    )
    (defun UEV_enforce-below-or-at-gas-limit:bool (gasLimit:integer)
        (enforce (<= (UR_chain-gas-limit) gasLimit)
            (format "Gas Limit must be smaller than or equal to {}" [gasLimit])
        )
    )
)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/04_U_RS.pact ===============
(interface ReservedAccountsV2
    @doc "Exported Reserved Account Functions"
    (defun UEV_CheckReserved:string (account:string))
    (defun UEV_EnforceReserved:bool (account:string guard:guard))
)
(module U|RS GOV
    @doc "Reserved-account helpers (implements ReservedAccountsV2). UEV_CheckReserved \
        \ detects a single-char reserved prefix like 'c:foo' and returns its type; \
        \ UEV_EnforceReserved validates an account against principal/reserved-name \
        \ protocols, rejecting single-key and other reserved-guard violations. Guards \
        \ Ouronet account-name conventions."
    (implements ReservedAccountsV2)
    (defcap GOV ()                                      (compose-capability (GOV|U|RS_ADMIN)))
    (defcap GOV|U|RS_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    (defun UEV_CheckReserved:string (account:string)
        @doc "Checks account for reserved name and returns type if \
            \ found or empty string. Reserved names start with a \
            \ single char and colon, e.g. 'c:foo', which would return 'c' as type."
        (let
            (
                (pfx (take 2 account))
            )
            (if (= ":" (take -1 pfx))
                (take 1 pfx)
                ""
            )
        )
    )
    (defun UEV_EnforceReserved:bool (account:string guard:guard)
        @doc "Enforce reserved account name protocols"
        (if
            (validate-principal guard account)
            true
            (let
                (
                    (r (UEV_CheckReserved account))
                )
                (if
                    (= r "")
                    true
                    (if
                        (= r "k")
                        (enforce false "Single-key account protocol violation")
                        (enforce false (format "Reserved protocol guard violation: {}" [r]))
                    )
                )
            )
        )
    )
)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/05_U_LST.pact ==============
(interface StringProcessorV2
    @doc "Exported List and String Processor Functions"
    (defun UC_AppL:list (in:list item))
    (defun UC_Chain:list (in:list))
    (defun UC_FE (in:list))
    (defun UC_InsertFirst:list (in:list item))
    (defun UC_IsNotEmpty:bool (x:list))
    (defun UC_LE (in:list))
    (defun UC_RemoveItem:list (in:list item))
    (defun UC_RemoveItemAt:list (in:list position:integer))
    (defun UC_ReplaceAt:list (in:list idx:integer item))
    (defun UC_ReplaceItem:list (in:list old-item new-item))
    (defun UC_Search:[integer] (searchee:list item))
    (defun UC_SecondListElement (in:list))
    (defun UC_SplitString:[string] (splitter:string splitee:string))
    (defun UEV_NotEmpty:bool (x:list))
    (defun UEV_StringPresence (item:string item-lst:[string]))
    (defun UEV_IzUnique (lst:[string]))
)
(module U|LST GOV
    @doc "List and string processing library (implements StringProcessorV2). Provides pure \
        \ list ops (append, chain, insert, first/last, remove, replace, search) plus \
        \ UC_SplitString for tokenizing on a separator. Validators include UEV_NotEmpty, \
        \ UEV_StringPresence, and UEV_IzUnique (aborts on duplicates). Heavily reused across \
        \ the codebase for building and filtering lists."
    (implements StringProcessorV2)
    (defcap GOV ()                                      (compose-capability (GOV|U|LST_ADMIN)))
    (defcap GOV|U|LST_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    (defun UC_AppL:list (in:list item)
        @doc "Append an item at the end of the list"
        (+ in [item])
    )
    (defun UC_Chain:list (in:list)
        @doc "Chain list of lists"
        (fold (+) [] in)
    )
    (defun UC_FE (in:list)
        @doc "Returns the first item of a list"
        (UEV_NotEmpty in)
        (at 0 in)
    )
    (defun UC_InsertFirst:list (in:list item)
        @doc "Insert an item at the left of the list"
        (+ [item] in)
    )
    (defun UC_IsNotEmpty:bool (x:list)
        @doc "Return true if the list is not empty"
        (< 0 (length x))
    )
    (defun UC_LE (in:list)
        @doc "Returns the last item of the list"
        (UEV_NotEmpty in)
        (at (- (length in) 1) in)
    )
    (defun UC_RemoveItem:list (in:list item)
        @doc "Remove an item from a list"
        (filter (!= item) in)
    )
    (defun UC_RemoveItemAt:list (in:list position:integer)
        @doc "Removes and item from a list existing at a given position"
        (enforce (and (>= position 0) (< position (length in))) "Position must be non-negative and within the bounds of the list")
        (let
            (
                (before (take position in))
                (after (drop (+ position 1) in))
            )
            (+ before after)
        )
    )
    (defun UC_ReplaceAt:list (in:list idx:integer item)
        @doc "Replace the item at position idx"
        (enforce (and? (<= 0) (> (length in)) idx) "Index out of bounds")
        (UC_Chain
            [
                (take idx in),
                [item],
                (drop (+ 1 idx) in)
            ]
        )
    )
    (defun UC_ReplaceItem:list (in:list old-item new-item)
        @doc "Replace each occurrence of old-item by new-item"
        (map (lambda (x) (if (= x old-item) new-item x)) in)
    )
    (defun UC_Search:[integer] (searchee:list item)
        @doc "Search an item into the list and returns a list of index"
        (if (contains item searchee)
            (let
                (
                    (indexes (enumerate 0 (length searchee)))
                    (match (lambda (v i) (if (= item v) i -1)))
                )
                (UC_RemoveItem (zip (match) searchee indexes) -1)
            )
            []
        )
    )
    (defun UC_SecondListElement (in:list)
        @doc "Returns the second item of a list"
        (UEV_NotEmpty in)
        (at 1 in)
    )
    (defun UC_SplitString:[string] (splitter:string splitee:string)
        @doc "Splits a string using a single string as splitter"
        (if (= 0 (length splitee))
            [] 
            (let*
                (
                    (sep-pos (UC_Search (str-to-list splitee) splitter))
                    (substart (map (+ 1) (UC_InsertFirst sep-pos -1)))
                    (sublen  (zip (-) (UC_AppL sep-pos 10000000) substart))
                    (cut (lambda (start len) (take len (drop start splitee))))
                )
                (zip (cut) substart sublen)
            )
        )
    )
    (defun UEV_IzUnique (lst:[string])
        @doc "Enforces that <lst> is composed of unique elements. Aborts the transaction on the \
            \ first duplicate found - there is no false-returning case; always returns true."
        (let
            (
                (unique-set
                    (fold
                        (lambda
                            (acc:[string] item:string)
                            (enforce
                                (not (contains item acc))
                                (format "Unique Items Required, duplicate item found: {}" [item])
                            )
                            (UC_AppL acc item)
                        )
                        []
                        lst
                    )
                )
            )
            true
        )
    )
    (defun UEV_NotEmpty:bool (x:list)
        @doc "Verify and Enforces that a list is not empty"
        (enforce (UC_IsNotEmpty x) "List cannot be empty")
    )
    (defun UEV_StringPresence (item:string item-lst:[string])
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (bar:string (ref-U|CT::CT_BAR))
                (iz-present:bool (contains item item-lst))
            )
            (enforce (and (!= item-lst [bar]) (UC_IsNotEmpty item-lst)) "Empty List detected!")
            (enforce iz-present (format "String {} is not present in list {}." [item item-lst]))
        )
    )
)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/06_U_INT.pact ==============
(interface OuronetIntegersV2
    @doc "Exported Integer Functions"
    (defschema NonceSplitter
        negative-nonces:[integer]
        positive-nonces:[integer]
        negative-counterparts:[integer]
        positive-counterparts:[integer]
    )
    (defschema SplitIntegers
        negative:[integer]
        positive:[integer]
    )
    (defun UDC_SplitIntegers:object{SplitIntegers} (neg:[integer] pos:[integer]))
    (defun UDC_NonceSplitter:object{NonceSplitter} (a:[integer] b:[integer] c:[integer] d:[integer]))
    (defun UC_SplitAuxiliaryIntegerList:object{SplitIntegers} (primary:[integer] auxiliary:[integer]))
    (defun UC_SplitIntegerList:object{SplitIntegers} (input:[integer]))
    (defun UC_NonceSplitter:object{NonceSplitter} (nonces:[integer] amounts:[integer]))
    (defun UEV_ContainsAll:bool (l1:[integer] l2:[integer]))
    (defun UEV_PositionalVariable (integer-to-validate:integer positions:integer message:string))
    (defun UEV_UniformList (input:[integer]))
    (defun UEV_MaxInteger:integer (lst:[integer]))
)
(module U|INT GOV
    @doc "Integer-list utilities (implements OuronetIntegersV2). Splits integer lists into \
        \ negative/positive partitions and pairs nonces with amounts (UC_NonceSplitter), \
        \ returning SplitIntegers / NonceSplitter objects built by UDC constructors. \
        \ Validators cover UEV_ContainsAll, UEV_PositionalVariable, UEV_UniformList, and \
        \ UEV_MaxInteger (enforced max, rejecting empty lists)."
    (implements OuronetIntegersV2)
    (defcap GOV ()                                      (compose-capability (GOV|U|INT_ADMIN)))
    (defcap GOV|U|INT_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    (defun UDC_SplitIntegers:object{OuronetIntegersV2.SplitIntegers} (neg:[integer] pos:[integer])
        {"negative" : neg
        ,"positive" : pos}
    )
    (defun UDC_NonceSplitter:object{OuronetIntegersV2.NonceSplitter}
        (a:[integer] b:[integer] c:[integer] d:[integer])
        {"negative-nonces"          : a
        ,"positive-nonces"          : b
        ,"negative-counterparts"    : c
        ,"positive-counterparts"    : d}
    )
    (defun UC_SplitAuxiliaryIntegerList:object{OuronetIntegersV2.SplitIntegers} (primary:[integer] auxiliary:[integer])
        @doc "Splits an auxiliary integer list into 2 integers list, according to the negatives and positives of the primary"
        (let 
            (
                (indices (enumerate 0 (- (length primary) 1)))
                (neg-indices (filter (lambda (i:integer) (< (at i primary) 0)) indices))
                (pos-indices (filter (lambda (i:integer) (> (at i primary) 0)) indices))
                (neg-counterparts (map (lambda (i:integer) (at i auxiliary)) neg-indices))
                (pos-counterparts (map (lambda (i:integer) (at i auxiliary)) pos-indices))
            )
            (UDC_SplitIntegers neg-counterparts pos-counterparts)
        )
    )
    (defun UC_SplitIntegerList:object{OuronetIntegersV2.SplitIntegers} (input:[integer])
        @doc "Splits an integer list into a negative and postive integer list"
        (let 
            (
                (negatives (filter (lambda (x:integer) (< x 0)) input))
                (positives (filter (lambda (x:integer) (> x 0)) input))
            )
            (UDC_SplitIntegers negatives positives)
        )
    )
    (defun UC_NonceSplitter:object{OuronetIntegersV2.NonceSplitter} (nonces:[integer] amounts:[integer])
        (let
            (
                (ref-U|INT:module{OuronetIntegersV2} U|INT)
                (split-nonces:object{OuronetIntegersV2.SplitIntegers} (ref-U|INT::UC_SplitIntegerList nonces))
                (negative-nonces:[integer] (at "negative" split-nonces))
                (positive-nonces:[integer] (at "positive" split-nonces))
                (split-amounts:object{OuronetIntegersV2.SplitIntegers} (ref-U|INT::UC_SplitAuxiliaryIntegerList nonces amounts))
                (negative-counterparts:[integer] (at "negative" split-amounts))
                (positive-counterparts:[integer] (at "positive" split-amounts))
            )
            (UDC_NonceSplitter
                negative-nonces
                positive-nonces
                negative-counterparts
                positive-counterparts
            )
        )
    )
    (defun UEV_MaxInteger:integer (lst:[integer])
        (enforce (> (length lst) 0) "UEV_MaxInteger: list cannot be empty")
        (fold
            (lambda
                (acc:integer element:integer)
                (if (> element acc) element acc)
            )
            (at 0 lst)
            (drop 1 lst)
        )
    )
    (defun UEV_ContainsAll:bool (l1:[integer] l2:[integer])
        (let*
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (tl:[bool]
                    (fold
                        (lambda
                            (acc:[bool] item:integer)
                            (ref-U|LST::UC_AppL acc (contains item l2))
                        )
                        []
                        l1
                    )
                )
                (sl:[integer] (ref-U|LST::UC_Search tl true))
                (tl2:integer (length sl))
            )
            (if (= tl2 (length l1))
                true
                false
            )
        )
    )
    (defun UEV_PositionalVariable (integer-to-validate:integer positions:integer message:string)
        @doc "Validates a number (positions-number) as positional variable"
        (enforce (= (contains integer-to-validate (enumerate 1 positions)) true) message)
    )
    (defun UEV_UniformList (input:[integer])
        @doc "Enforces that all elements in the integer list are the same."
        (let
            (
                (fe:integer (at 0 input))
            )  
            (map
                (lambda
                    (index:integer)
                    (enforce (= fe (at index input)) "List elements are not the same")
                    true
                )
                (enumerate 0 (- (length input) 1))
            )
        )
    )
)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/07_U_DEC.pact ==============
(interface OuronetDecimalsV2
    @doc "Exported Decimal Functions"
    (defun UC_AddArray:[decimal] (array:[[decimal]]))
    (defun UC_AddHybridArray (lists)) 
    (defun UC_Max (x y))
    (defun UCv_Percent:decimal (x:decimal percent:decimal precision:integer)) 
    (defun UCv_Promille:decimal (x:decimal promille:decimal precision:integer)) 
    (defun UEV_DecimalArray (array:[[decimal]])) 
)
(module U|DEC GOV
    @doc "Decimal math helpers (implements OuronetDecimalsV2). Column-wise adds decimal \
        \ arrays (equal-length and ragged rows), plus UC_Max, UCv_Percent and UCv_Promille. \
        \ UEV_DecimalArray enforces that all inner fee-array lists share one length."
    (implements OuronetDecimalsV2)
    (defcap GOV ()
        (compose-capability (GOV|U|DEC_ADMIN))
    )
    (defcap GOV|U|DEC_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    (defun UC_AddArray:[decimal] (array:[[decimal]])
        @doc "Adds all column elements in an array of decimal elements, while ensuring all rows are of equal length"
        (UEV_DecimalArray array)
        (fold
            (lambda
                (acc:[decimal] item:[decimal])
                (zip (+) acc item)
            )
            (make-list (length (at 0 array)) 0.0)
            array
        )
    )
    (defun UC_AddHybridArray (lists)
        @doc "Adds all column elements in an array of numbers, even if the inner lists are of unequal lengths"
        (let
            (
                (maxl
                    (fold
                        (lambda
                            (acc lst)
                            (UC_Max acc (length lst))
                        )
                        0
                        lists
                    )
                )
            )
            (if (= maxl 0)
                []
                (map
                    (lambda
                        (i)
                        (fold
                            (+)
                            0.0
                            (map
                                (lambda
                                    (inner-lst)
                                    (if (< i (length inner-lst))
                                        (at i inner-lst)
                                        0.0
                                    )
                                )
                                lists
                            )
                        )
                    )
                    (enumerate 0 (- maxl 1))
                )
            )
        )
    )
    (defun UC_Max (x y)
        (if (> x y) x y)
    )
    (defun UCv_Percent:decimal (x:decimal percent:decimal precision:integer)
        (enforce (and (>= percent 0.0)(<= percent 100.0)) "Invalid percent amount")
        (floor (* (/ percent 100.0) x) precision)
    )
    (defun UCv_Promille:decimal (x:decimal promille:decimal precision:integer)
        (enforce (and (>= promille 0.0)(<= promille 1000.0)) "Invalid permille amount")
        (floor (* (/ promille 1000.0) x) precision)
    )
    (defun UEV_DecimalArray (array:[[decimal]])
        @doc "Enforces all inner list inside an array of decimal elements are of equal size"
        (enforce
            (=
                true
                (fold
                    (lambda
                        (acc:bool inner-lst:[decimal])
                        (and
                            acc
                            (if (=
                                    (length inner-lst)
                                    (length (at 0 array))
                                )
                                true
                                false
                            )
                        )
                    )
                    true
                    array
                )
            )
            "All Fee-Array Lists must be of equal length !"
        )
    )
)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/08_U_DALOS.pact ============
;; UtilityDalosGlyphsV3: already deployed and unchanged -- see LIVE_INTERFACES

;; UtilityDalosV2: already deployed and unchanged -- see LIVE_INTERFACES

(module U|DALOS GOV
    @doc "DALOS glyph/format utility (implements UtilityDalosV2 and UtilityDalosGlyphsV3). \
        \ Defines the DALOS charset constants and helpers to build token ids/nonces, concat \
        \ with the bar separator, compute elite gas costs/discounts, split amounts, and \
        \ manage role lists. Validators enforce 162-char DALOS/Apollo account formats, \
        \ StoicTag names, decimals, fees, and token name/ticker rules."
    (implements UtilityDalosV2)
    (implements UtilityDalosGlyphsV3)
    (defcap GOV ()                                      (compose-capability (GOV|U|DALOS_ADMIN)))
    (defcap GOV|U|DALOS_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    (defconst DALOS|CHR_AUX
        [ " " "!" "#" "%" "&" "'" "(" ")" "*" "+" "," "-" "." "/" ":" ";" "<" "=" ">" "?" "@" "[" "]" "^" "_" "`" "{" "|" "}" "~" "‰" ]
    )
    (defconst DALOS|CHR_DIGITS
        ["0" "1" "2" "3" "4" "5" "6" "7" "8" "9"]
    )
    (defconst DALOS|CHR_CURRENCIES
        [ "Ѻ" "₿" "$" "¢" "€" "£" "¥" "₱" "₳" "∇" ]
    )
    (defconst DALOS|CHR_LATIN-B
        [ "A" "B" "C" "D" "E" "F" "G" "H" "I" "J" "K" "L" "M" "N" "O" "P" "Q" "R" "S" "T" "U" "V" "W" "X" "Y" "Z" ]
    )
    (defconst DALOS|CHR_LATIN-S
        [ "a" "b" "c" "d" "e" "f" "g" "h" "i" "j" "k" "l" "m" "n" "o" "p" "q" "r" "s" "t" "u" "v" "w" "x" "y" "z" ]
    )
    (defconst DALOS|CHR_LATIN-EXT-B
        [ "Æ" "Œ" "Á" "Ă" "Â" "Ä" "À" "Ą" "Å" "Ã" "Ć" "Č" "Ç" "Ď" "Đ" "É" "Ě" "Ê" "Ë" "È" "Ę" "Ğ" "Í" "Î" "Ï" "Ì" "Ł" "Ń" "Ñ" "Ó" "Ô" "Ö" "Ò" "Ø" "Õ" "Ř" "Ś" "Š" "Ş" "Ș" "Þ" "Ť" "Ț" "Ú" "Û" "Ü" "Ù" "Ů" "Ý" "Ÿ" "Ź" "Ž" "Ż" ]
    )
    (defconst DALOS|CHR_LATIN-EXT-S
        [ "æ" "œ" "á" "ă" "â" "ä" "à" "ą" "å" "ã" "ć" "č" "ç" "ď" "đ" "é" "ě" "ê" "ë" "è" "ę" "ğ" "í" "î" "ï" "ì" "ł" "ń" "ñ" "ó" "ô" "ö" "ò" "ø" "õ" "ř" "ś" "š" "ş" "ș" "þ" "ť" "ț" "ú" "û" "ü" "ù" "ů" "ý" "ÿ" "ź" "ž" "ż" "ß" ]
    )
    (defconst DALOS|CHR_GREEK-B
        [ "Γ" "Δ" "Θ" "Λ" "Ξ" "Π" "Σ" "Φ" "Ψ" "Ω" ]
    )
    (defconst DALOS|CHR_GREEK-S
        [ "α" "β" "γ" "δ" "ε" "ζ" "η" "θ" "ι" "κ" "λ" "μ" "ν" "ξ" "π" "ρ" "σ" "ς" "τ" "φ" "χ" "ψ" "ω" ]
    )
    (defconst DALOS|CHR_CYRILLIC-B
        [ "Б" "Д" "Ж" "З" "И" "Й" "Л" "П" "У" "Ц" "Ч" "Ш" "Щ" "Ъ" "Ы" "Ь" "Э" "Ю" "Я" ]
    )
    (defconst DALOS|CHR_CYRILLIC-S
        [ "б" "в" "д" "ж" "з" "и" "й" "к" "л" "м" "н" "п" "т" "у" "ф" "ц" "ч" "ш" "щ" "ъ" "ы" "ь" "э" "ю" "я" ]
    )
    (defconst DALOS|CHARSET
        (fold (+) []
            [
                DALOS|CHR_DIGITS
                DALOS|CHR_CURRENCIES
                DALOS|CHR_LATIN-B
                DALOS|CHR_LATIN-S
                DALOS|CHR_LATIN-EXT-B
                DALOS|CHR_LATIN-EXT-S
                DALOS|CHR_GREEK-B
                DALOS|CHR_GREEK-S
                DALOS|CHR_CYRILLIC-B
                DALOS|CHR_CYRILLIC-S
            ]
        )
    )
    (defconst DALOS|EXTENDED                            (+ DALOS|CHR_AUX DALOS|CHARSET))
    (defconst GLYPH|STOICTAG-MIN-LEN:integer            3)
    (defconst GLYPH|STOICTAG-MAX-LEN:integer            256)
    (defun UDC_Makeid:string (ticker:string)
        @doc "Creates a Token Id from a string source as the Token Ticker \
            \ using the first 12 Characters of the prev-block-hash of (chain-data) as \
            \ randomness source. \
            \ NOTE (DPDC Audit #33M, accepted/by-design, 2026-08-23): <prev-block-hash> is \
            \ block-level, identical for every tx in the same block -- not a per-tx nonce. \
            \ Two issuances with the SAME <ticker> landing in the SAME block (regardless of \
            \ caller/module -- DPDC-I, DPTF, ATS, MTX-SWP, DPOF, DPMF, SWPI all key off this \
            \ id, and all share the single BRD|BrandingTable) produce byte-identical ids and \
            \ the second hard-aborts on a raw table-insert collision. This cannot be fixed \
            \ inside this function: doing so would require this Utility (deployed before \
            \ Core) to read a Core-module table (e.g. BRD|BrandingTable) to detect/retry a \
            \ collision, which is a deploy-order violation. Accepted as-is: the failure is \
            \ atomic, self-healing (the next block has a different <prev-block-hash>), and \
            \ not exploitable beyond a same-block retry -- callers hitting this should \
            \ simply resubmit in a later block."
        (let
            (
                (dash "-")
                (twelve (take 12 (at "prev-block-hash" (chain-data))))
            )
            (concat [ticker dash twelve])
        )
    )
    (defun UDC_MakeMVXNonce:string (nonce:integer)
        @doc "Creates a MultiversX specific NFT nonce from an integer"
        (let*
            (
                (hexa:string (int-to-str 16 nonce))
                (hexalength:integer (length hexa))
            )
            (if (= (mod hexalength 2) 1 )
                (concat ["0" hexa])
                hexa
            )
        )
    )
    (defun UC_TenTwentyThirtyFourtySplit:[decimal] (input:decimal ip:integer)
        (let
            (
                (v1:decimal (floor (* 0.1 input) ip))
                (v2:decimal (* 2.0 v1))
                (v3:decimal (* 3.0 v1))
                (v4:decimal (- input(fold (+) 0.0 [v1 v2 v3])))
            )
            [v1 v2 v3 v4]
        )
    )
    (defun UC_StageTwoEmissionSplit:[decimal] (input:decimal ip:integer)
        @doc "Stage Two daily OURO emission split, in DESTINATION ORDER: \
            \ [custodians-20 treasury-10 snakes-5 companyshares-5 liquidity-farm-20 autostake-20 \
            \ subsidiary-20]. SEVEN shares for SIX buckets: shareholders (bucket C, 10%) is split \
            \ into two EQUAL-5% FVT destinations rather than returned as one 10% share, because \
            \ its two targets (SnakesTreasury / CompanySharesTreasury) are separate accounts. \
            \ \
            \ Mirrors UC_TenTwentyThirtyFourtySplit's discipline exactly: every share is derived \
            \ from ONE floored 10% unit `u`. snakes is a second floor (half of `u`) and \
            \ companyshares is `u - snakes`, so those two sum to EXACTLY `u` with zero dust BETWEEN \
            \ them regardless of how `u` floors — the pair behaves as one 10% share for the overall \
            \ invariant. subsidiary absorbs whatever `input` does not evenly divide into 10% units, \
            \ so the parts always sum to `input` with nothing minted-but-unassigned. \
            \ Sums to 100%: 20+10+(5+5)+20+20+20."
        (let
            (
                (u:decimal (floor (* 0.1 input) ip))           
                (v20a:decimal (* 2.0 u))                       
                (v10a:decimal u)                               
                (snakes:decimal (floor (* 0.5 u) ip))          
                (companyshares:decimal (- u snakes))           
                (v20b:decimal (* 2.0 u))                       
                (v20c:decimal (* 2.0 u))                       
                (v20d:decimal (- input (fold (+) 0.0 [(* 2.0 u) u u (* 2.0 u) (* 2.0 u)])))
            )
            [v20a v10a snakes companyshares v20b v20c v20d]
        )
    )
    (defun UC_DirectFilterId:[string] (listoflists:[[string]] account:string)
        @doc "Helper Function needed for returning DALOS ids for Account <account>"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (result
                    (fold
                        (lambda
                            (acc:[string] item:[string])
                            (if (= (ref-U|LST::UC_LE item) account)
                                (ref-U|LST::UC_AppL acc
                                    (if (= (length item) 2)
                                        (ref-U|LST::UC_FE item)
                                        (UC_ConcatWithBar (drop -1 item))
                                    )
                                )
                                acc
                            )
                        )
                        []
                        listoflists
                    )
                )
            )
            result
        )
    )
    (defun UC_InverseFilterId:[string] (listoflists:[[string]] account:string)
        @doc "Helper Function needed for returning DALOS ids for Account <account>"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (result
                    (fold
                        (lambda
                            (acc:[string] item:[string])
                            (if (= (UC_ConcatWithBar (drop -1 item)) account)
                                (ref-U|LST::UC_AppL acc
                                    (ref-U|LST::UC_LE item)
                                )
                                acc
                            )  
                        )
                        []
                        listoflists
                    )
                )
            )
            result
        )
    )
    (defun UC_ConcatWithBar:string (input:[string])
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (b:string (ref-U|CT::CT_BAR))
                (folded-lst:[string]
                    (fold
                        (lambda
                            (acc:[string] idx:integer)
                            (if (!= idx (- (length input) 1))
                                (ref-U|LST::UC_AppL acc (+ (at idx input) b))
                                (ref-U|LST::UC_AppL acc (at idx input))
                            )
                        )
                        []
                        (enumerate 0 (- (length input) 1))
                    )
                )
            )
            (fold (+) "" folded-lst)
        )
    )
    (defun UC_GasCost (base-cost:decimal major:integer minor:integer native:bool)
        @doc "Computes gas costs (ignis or stoa) based on input <base-cost> and <minor> and <major> Elite Tier"
        (* (/ (- 100.0 (UC_GasDiscount major minor native)) 100.0) base-cost)
    )
    (defun UC_GasDiscount (major:integer minor:integer native:bool)
        @doc "Computes the discount applied to base gas cost \
        \ Native <true> = 24.5% Reduction maximum at Tier 7.7 for STOA Costs \
        \ Not Native <false> = 49.5% Reduction maximum at Tier 7.7 for IGNIS Costs"
        (if (= major 0)
            0.0
            (let
                (
                    (ignis:decimal (+ (* 7.0 (- (dec major) 1.0)) (dec minor)))
                )
                (if native
                    (* 0.5 ignis)
                    ignis
                )
            )
        )
    )
    (defun UC_IzCharacterANC:bool (c:string capital:bool iz-special:bool)
        @doc "Checks if a character is alphanumeric with or without Uppercase Only"
        (let*
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (cl:[string] (ref-U|CT::CT_CAPITAL_LETTERS))
                (n:[string] (ref-U|CT::CT_NUMBERS))
                (ncl:[string] (ref-U|CT::CT_NON_CAPITAL_LETTERS))
                (s:[string] (ref-U|CT::CT_SPECIAL))
                (c1:bool (or (contains c cl)(contains c n)))
                (c2:bool (or c1 (contains c ncl) ))
                (c3:bool (or c1 (contains c s)))
                (c4:bool (or c3 (contains c ncl)))
            )
            (if iz-special
                (if capital c3 c4)
                (if capital c1 c2)
            )
        )
    )
    (defun UC_IzStringANC:bool (s:string capital:bool iz-special:bool)
        @doc "Checks if a string is alphanumeric with or without Uppercase Only \
        \ Uppercase Only toggle is used by setting the capital boolean to true"
        (fold
            (lambda
                (acc:bool c:string)
                (and acc (UC_IzCharacterANC c capital iz-special))
            )
            true
            (str-to-list s)
        )
    )
    (defun UCv_NewRoleList (current-lst:[string] account:string direction:bool)
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (b:string (ref-U|CT::CT_BAR))
                (l:integer (length current-lst))
                (iz-within:bool (contains account current-lst))
            )
            (if direction
                (if
                    (and (= l 1) (= current-lst [b]))
                    [account]
                    (ref-U|LST::UC_AppL current-lst account)
                )
                (do
                    (enforce iz-within "When removing an Account, it must exist within!")
                    (if
                        (and (= l 1) (!= current-lst [b]))
                        [b]
                        (ref-U|LST::UC_RemoveItem current-lst account)
                    )
                )
            )
        )
    )
    (defun UC_IzStoicTagName:bool (name:string)
        @doc "True when <name> is 3–256 chars and every glyph is in DALOS|CHARSET."
        (let 
            (
                (nlen:integer (length name))
            )
            (fold (and) true
                [
                    (>= nlen GLYPH|STOICTAG-MIN-LEN)
                    (<= nlen GLYPH|STOICTAG-MAX-LEN)
                    (fold
                        (lambda (ok:bool c:string) (and ok (contains c DALOS|CHARSET)))
                        true
                        (str-to-list name)
                    )
                ]
            )
        )
    )
    (defun GLYPH|UEV_DalosAccountCheck (account:string)
        @doc "Checks if a string is a valid DALOS Account, using no enforcements "
        (let
            (
                (account-len:integer (length account))
                (ouroboros:string "Ѻ")
                (sigma:string "Σ")
                (first:string (take 1 account))
                (second:string (drop 1 (take 2 account)))
                (point:string ".")
                (iz-prefix:bool (or (= first ouroboros) (= first sigma)))
            )
            (fold (and) true
                [
                    (= account-len 162)
                    iz-prefix
                    (= second point)
                    (GLYPH|UEV_MsDc (drop 2 account))
                ]
            )
        )
    )
    (defun GLYPH|UEV_DalosAccount (account:string)
        @doc "Enforces that a Dalos Account (Address) has the proper format"
        (let
            (
                (account-len:integer (length account))
                (ouroboros:string "Ѻ")
                (sigma:string "Σ")
                (first:string (take 1 account))
                (second:string (drop 1 (take 2 account)))
                (point:string ".")
            )
            (enforce (= account-len 162) "Address|Account does not conform to the DALOS Standard for Addresses|Accounts")
            (enforce-one
                "Address|Account format is invalid"
                [
                    (enforce (= first ouroboros) "Account|Address Identifier is invalid, while checking for a Standard Account|Address")
                    (enforce (= first sigma) "Account|Address Identifier is invalid, while checking for a Smart Account|Address")
                ]
            )
            (enforce (= second point) "Account|Address Format is invalid, second Character must be a <.>")
            (let
                (
                    (checkup:bool (GLYPH|UEV_MsDc (drop 2 account)))
                )
                (enforce checkup "Characters do not conform to the DALOS|CHARSET")
            )
        )
    )
    (defun GLYPH|UEV_ApolloAccountCheck (account:string smart:bool)
        @doc "True when <account> is a 162-char Apollo string: Standard ₱. or Smart Π. plus DALOS|CHARSET body."
        (let
            (
                (account-len:integer (length account))
                (apollo-standard:string "₱")
                (apollo-smart:string "Π")
                (first:string (take 1 account))
                (second:string (drop 1 (take 2 account)))
                (point:string ".")
                (iz-prefix:bool
                    (if smart
                        (= first apollo-smart)
                        (= first apollo-standard)
                    )
                )
            )
            (fold (and) true
                [
                    (= account-len 162)
                    iz-prefix
                    (= second point)
                    (GLYPH|UEV_MsDc (drop 2 account))
                ]
            )
        )
    )
    (defun GLYPH|UEV_ApolloAccount (account:string smart:bool)
        @doc "Enforces Apollo Codex identity half (Standard ₱. or Smart Π.) — same length and charset as DALOS accounts."
        (let
            (
                (account-len:integer (length account))
                (apollo-standard:string "₱")
                (apollo-smart:string "Π")
                (first:string (take 1 account))
                (second:string (drop 1 (take 2 account)))
                (point:string ".")
            )
            (enforce (= account-len 162) "Apollo account string does not conform to length 162")
            (if smart
                (enforce (= first apollo-smart) "Apollo Smart account must begin with Π")
                (enforce (= first apollo-standard) "Apollo Standard account must begin with ₱")
            )
            (enforce (= second point) "Apollo account format is invalid, second character must be <.>")
            (let
                (
                    (checkup:bool (GLYPH|UEV_MsDc (drop 2 account)))
                )
                (enforce checkup "Apollo account characters do not conform to the DALOS|CHARSET")
            )
        )
    )
    (defun GLYPH|UEV_MsDc:bool (multi-s:string)
        @doc "Enforce a multistring is part of the DALOS|CHARSET"
        (let
            (
                (str-lst:[string] (str-to-list multi-s))
            )
            (fold
                (lambda
                    (acc:bool idx:integer)
                    (let
                        (
                            (checkup:bool (contains (at idx str-lst) DALOS|CHARSET))
                        )
                        (and acc checkup)
                    )
                )
                true
                (enumerate 0 (- (length str-lst) 1))
            )
        )
    )
    (defun UEV_StoicTagName (name:string)
        @doc "Enforces CODEX StoicTag name length and DALOS|CHARSET."
        (enforce
            (UC_IzStoicTagName name)
            (format "StoicTag name {} must be 3–256 glyphs from DALOS|CHARSET" [name])
        )
    )
    (defun UEV_Decimals:bool (decimals:integer)
        @doc "Enforces the decimal size is DALOS precision conform"
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (min:integer (ref-U|CT::CT_MIN_PRECISION))
                (max:integer (ref-U|CT::CT_MAX_PRECISION))
            )
            (enforce
                (and
                    (>= decimals min)
                    (<= decimals max)
                )
                "Decimal Size is not between 2 and 24 as per DALOS Standard!"
            )
        )
    )
    (defun UEV_Fee (fee:decimal)
        @doc "Validate input decimal as a fee value"
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (fp:integer (ref-U|CT::CT_FEE_PRECISION))
            )
            (enforce
                (= (floor fee fp) fee)
                (format "The fee amount of {} is not a valid fee amount decimal wise" [fee])
            )
            (enforce
                (or
                    (or (= fee -1.0) (= fee 0.0))
                    (and (>= fee 1.0) (<= fee 999.0))
                )
                (format "The fee amount of {} is not a valid fee amount value wise" [fee])
            )
        )
    )
    (defun UEV_NameOrTicker:bool (name-ticker:string name-or-ticker:bool iz-special:bool)
        @doc "Enforces correct DALOS Token Name and/or Ticker specifications"
        (let*
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (nl (length name-ticker))
                (min:integer (ref-U|CT::CT_MIN_DESIGNATION_LENGTH))
                (max-n-standard:integer (ref-U|CT::CT_MAX_TOKEN_NAME_LENGTH))
                (max-t-standard:integer (ref-U|CT::CT_MAX_TOKEN_TICKER_LENGTH))
                (max-n-lp:integer (+ (* max-n-standard 7) 8))
                (max-t-lp:integer (+ (* max-t-standard 7) 11))
                (max-n:integer (if iz-special max-n-lp max-n-standard))
                (max-t:integer (if iz-special max-t-lp max-t-standard))
                (max:integer (if name-or-ticker max-n max-t))
            )
            (enforce
                (and
                    (>= nl min)
                    (<= nl max)
                )
            "Designation does not conform to the DALOS Name Standard for Size!"
            )
            (enforce
                (UC_IzStringANC name-ticker (not name-or-ticker) iz-special)
                "Designation does not conform character-wise"
            )
        )
    )
)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/09_U_ATS.pact ==============
(interface UtilityAtsV3
    @doc "Exported Utility Functions for the ATS and ATSU Modules (V2: StoicTag index helpers)"
    (defschema Awo
        reward-tokens:[decimal]
        cull-time:time
    )
    (defun UDC_Elite (x:decimal))
    (defun UC_IzCullable:bool (input:object{Awo}))
    (defun UC_IzUnstakeObjectValid:bool (input:object{Awo}))
    (defun UC_KickStartIndex:decimal (rt-amounts:[decimal] rbt-request-amount:decimal))
    (defun UCv_MakeHardIntervals:[integer] (start:integer growth:integer))
    (defun UCv_MakeSoftIntervals:[integer] (start:integer growth:integer))
    (defun UC_MultiReshapeUnstakeObject:[object{Awo}] (input:[object{Awo}] remove-position:integer))
    (defun UC_PromilleSplit:[decimal] (promille:decimal input:decimal input-precision:integer))
    (defun UC_ReshapeUnstakeObject:object{Awo} (input:object{Awo} remove-position:integer))
    (defun UCv_SolidifyUnstakeObject:object{Awo} (input:object{Awo} remove-position:integer))
    (defun UCv_SplitBalanceWithBooleans:[decimal] (precision:integer amount:decimal milestones:integer boolean:[bool]))
    (defun UC_SplitByIndexedRBT:[decimal] (rbt-amount:decimal pair-rbt-supply:decimal index:decimal resident-amounts:[decimal] rt-precisions:[integer]))
    (defun UC_IzStoicTagIndexChar:bool (c:string))
    (defun UC_IzStoicTagIndex:bool (name:string))
    (defun UEV_AutostakeIndex (ats:string))
    (defun UEV_StoicTagIndex (name:string))
    (defun UEV_UniqueAtspair (ats:string))
    (defun UEV_CRF|Positions (fee-positions:integer))
    (defun UEV_CRF|FeeThresholds (fee-thresholds:[decimal] c-rbt-prec:integer))
    (defun UEV_CRF|FeeArray (fee-positions:integer fee-thresholds:[decimal] fee-array:[[decimal]]))
    (defun UEV_Fee (fee:decimal))
    (defun UEV_Decay (decay:integer))
    (defun UEV_HibernationFees (peak:decimal decay:decimal))
    (defun UEV_ColdDurationParameters (soft-or-hard:bool base:integer growth:integer))
)
(module U|ATS GOV
    @doc "Autostake (ATS/ATSU) utility library (implements UtilityAtsV3). Core piece is \
        \ UDC_Elite, mapping a decimal auryn amount to an elite class/name/tier/DEB object. \
        \ Provides unstake-object reshaping, reward-token splitting, cold-recovery interval \
        \ builders, unlock pricing, StoicTag index checks, and a large set of UEV validators \
        \ for atspair ids, cold-recovery fees/thresholds/arrays, decay, and hibernation \
        \ fees."
    (implements UtilityAtsV3)
    (defcap GOV ()                                      (compose-capability (GOV|U|ATS_ADMIN)))
    (defcap GOV|U|ATS_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    (defun UDC_Elite (x:decimal)
        @doc "Returns an Object following DALOS|EliteSchema given a decimal input amount"
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (et:[decimal] (ref-U|CT::CT_ET))
                (deb:[decimal] (ref-U|CT::CT_DEB))
                (c1:string (ref-U|CT::CT_C1))
                (c2:string (ref-U|CT::CT_C2))
                (c3:string (ref-U|CT::CT_C3))
                (c4:string (ref-U|CT::CT_C4))
                (c5:string (ref-U|CT::CT_C5))
                (c6:string (ref-U|CT::CT_C6))
                (c7:string (ref-U|CT::CT_C7))
                (n00:string (ref-U|CT::CT_N00))
                (n01:string (ref-U|CT::CT_N01))
                (n11:string (ref-U|CT::CT_N11))
                (n12:string (ref-U|CT::CT_N12))
                (n13:string (ref-U|CT::CT_N13))
                (n14:string (ref-U|CT::CT_N14))
                (n15:string (ref-U|CT::CT_N15))
                (n16:string (ref-U|CT::CT_N16))
                (n17:string (ref-U|CT::CT_N17))
                (n21:string (ref-U|CT::CT_N21))
                (n22:string (ref-U|CT::CT_N22))
                (n23:string (ref-U|CT::CT_N23))
                (n24:string (ref-U|CT::CT_N24))
                (n25:string (ref-U|CT::CT_N25))
                (n26:string (ref-U|CT::CT_N26))
                (n27:string (ref-U|CT::CT_N27))
                (n31:string (ref-U|CT::CT_N31))
                (n32:string (ref-U|CT::CT_N32))
                (n33:string (ref-U|CT::CT_N33))
                (n34:string (ref-U|CT::CT_N34))
                (n35:string (ref-U|CT::CT_N35))
                (n36:string (ref-U|CT::CT_N36))
                (n37:string (ref-U|CT::CT_N37))
                (n41:string (ref-U|CT::CT_N41))
                (n42:string (ref-U|CT::CT_N42))
                (n43:string (ref-U|CT::CT_N43))
                (n44:string (ref-U|CT::CT_N44))
                (n45:string (ref-U|CT::CT_N45))
                (n46:string (ref-U|CT::CT_N46))
                (n47:string (ref-U|CT::CT_N47))
                (n51:string (ref-U|CT::CT_N51))
                (n52:string (ref-U|CT::CT_N52))
                (n53:string (ref-U|CT::CT_N53))
                (n54:string (ref-U|CT::CT_N54))
                (n55:string (ref-U|CT::CT_N55))
                (n56:string (ref-U|CT::CT_N56))
                (n57:string (ref-U|CT::CT_N57))
                (n61:string (ref-U|CT::CT_N61))
                (n62:string (ref-U|CT::CT_N62))
                (n63:string (ref-U|CT::CT_N63))
                (n64:string (ref-U|CT::CT_N64))
                (n65:string (ref-U|CT::CT_N65))
                (n66:string (ref-U|CT::CT_N66))
                (n67:string (ref-U|CT::CT_N67))
                (n71:string (ref-U|CT::CT_N71))
                (n72:string (ref-U|CT::CT_N72))
                (n73:string (ref-U|CT::CT_N73))
                (n74:string (ref-U|CT::CT_N74))
                (n75:string (ref-U|CT::CT_N75))
                (n76:string (ref-U|CT::CT_N76))
                (n77:string (ref-U|CT::CT_N77))
            )
            (cond
                ((<= x (at 0 et)) { "class": c1, "name": n00, "tier": "0.0", "deb": (at 0 deb)})
                ((and (> x (at 0 et))(< x (at 1 et))) { "class": c1, "name": n01, "tier": "0.1", "deb": (at 0 deb)})
                ((and (>= x (at 1 et))(< x (at 2 et))) { "class": c1, "name": n11, "tier": "1.1", "deb": (at 1 deb)})
                ((and (>= x (at 2 et))(< x (at 3 et))) { "class": c1, "name": n12, "tier": "1.2", "deb": (at 2 deb)})
                ((and (>= x (at 3 et))(< x (at 4 et))) { "class": c1, "name": n13, "tier": "1.3", "deb": (at 3 deb)})
                ((and (>= x (at 4 et))(< x (at 5 et))) { "class": c1, "name": n14, "tier": "1.4", "deb": (at 4 deb)})
                ((and (>= x (at 5 et))(< x (at 6 et))) { "class": c1, "name": n15, "tier": "1.5", "deb": (at 5 deb)})
                ((and (>= x (at 6 et))(< x (at 7 et))) { "class": c1, "name": n16, "tier": "1.6", "deb": (at 6 deb)})
                ((and (>= x (at 7 et))(< x (at 8 et))) { "class": c1, "name": n17, "tier": "1.7", "deb": (at 7 deb)})
                ((and (>= x (at 8 et))(< x (at 9 et))) { "class": c2, "name": n21, "tier": "2.1", "deb": (at 8 deb)})
                ((and (>= x (at 9 et))(< x (at 10 et))) { "class": c2, "name": n22, "tier": "2.2", "deb": (at 9 deb)})
                ((and (>= x (at 10 et))(< x (at 11 et))) { "class": c2, "name": n23, "tier": "2.3", "deb": (at 10 deb)})
                ((and (>= x (at 11 et))(< x (at 12 et))) { "class": c2, "name": n24, "tier": "2.4", "deb": (at 11 deb)})
                ((and (>= x (at 12 et))(< x (at 13 et))) { "class": c2, "name": n25, "tier": "2.5", "deb": (at 12 deb)})
                ((and (>= x (at 13 et))(< x (at 14 et))) { "class": c2, "name": n26, "tier": "2.6", "deb": (at 13 deb)})
                ((and (>= x (at 14 et))(< x (at 15 et))) { "class": c2, "name": n27, "tier": "2.7", "deb": (at 14 deb)})
                ((and (>= x (at 15 et))(< x (at 16 et))) { "class": c3, "name": n31, "tier": "3.1", "deb": (at 15 deb)})
                ((and (>= x (at 16 et))(< x (at 17 et))) { "class": c3, "name": n32, "tier": "3.2", "deb": (at 16 deb)})
                ((and (>= x (at 17 et))(< x (at 18 et))) { "class": c3, "name": n33, "tier": "3.3", "deb": (at 17 deb)})
                ((and (>= x (at 18 et))(< x (at 19 et))) { "class": c3, "name": n34, "tier": "3.4", "deb": (at 18 deb)})
                ((and (>= x (at 19 et))(< x (at 20 et))) { "class": c3, "name": n35, "tier": "3.5", "deb": (at 19 deb)})
                ((and (>= x (at 20 et))(< x (at 21 et))) { "class": c3, "name": n36, "tier": "3.6", "deb": (at 20 deb)})
                ((and (>= x (at 21 et))(< x (at 22 et))) { "class": c3, "name": n37, "tier": "3.7", "deb": (at 21 deb)})
                ((and (>= x (at 22 et))(< x (at 23 et))) { "class": c4, "name": n41, "tier": "4.1", "deb": (at 22 deb)})
                ((and (>= x (at 23 et))(< x (at 24 et))) { "class": c4, "name": n42, "tier": "4.2", "deb": (at 23 deb)})
                ((and (>= x (at 24 et))(< x (at 25 et))) { "class": c4, "name": n43, "tier": "4.3", "deb": (at 24 deb)})
                ((and (>= x (at 25 et))(< x (at 26 et))) { "class": c4, "name": n44, "tier": "4.4", "deb": (at 25 deb)})
                ((and (>= x (at 26 et))(< x (at 27 et))) { "class": c4, "name": n45, "tier": "4.5", "deb": (at 26 deb)})
                ((and (>= x (at 27 et))(< x (at 28 et))) { "class": c4, "name": n46, "tier": "4.6", "deb": (at 27 deb)})
                ((and (>= x (at 28 et))(< x (at 29 et))) { "class": c4, "name": n47, "tier": "4.7", "deb": (at 28 deb)})
                ((and (>= x (at 29 et))(< x (at 30 et))) { "class": c5, "name": n51, "tier": "5.1", "deb": (at 29 deb)})
                ((and (>= x (at 30 et))(< x (at 31 et))) { "class": c5, "name": n52, "tier": "5.2", "deb": (at 30 deb)})
                ((and (>= x (at 31 et))(< x (at 32 et))) { "class": c5, "name": n53, "tier": "5.3", "deb": (at 31 deb)})
                ((and (>= x (at 32 et))(< x (at 33 et))) { "class": c5, "name": n54, "tier": "5.4", "deb": (at 32 deb)})
                ((and (>= x (at 33 et))(< x (at 34 et))) { "class": c5, "name": n55, "tier": "5.5", "deb": (at 33 deb)})
                ((and (>= x (at 34 et))(< x (at 35 et))) { "class": c5, "name": n56, "tier": "5.6", "deb": (at 34 deb)})
                ((and (>= x (at 35 et))(< x (at 36 et))) { "class": c5, "name": n57, "tier": "5.7", "deb": (at 35 deb)})
                ((and (>= x (at 36 et))(< x (at 37 et))) { "class": c6, "name": n61, "tier": "6.1", "deb": (at 36 deb)})
                ((and (>= x (at 37 et))(< x (at 38 et))) { "class": c6, "name": n62, "tier": "6.2", "deb": (at 37 deb)})
                ((and (>= x (at 38 et))(< x (at 39 et))) { "class": c6, "name": n63, "tier": "6.3", "deb": (at 38 deb)})
                ((and (>= x (at 39 et))(< x (at 40 et))) { "class": c6, "name": n64, "tier": "6.4", "deb": (at 39 deb)})
                ((and (>= x (at 40 et))(< x (at 41 et))) { "class": c6, "name": n65, "tier": "6.5", "deb": (at 40 deb)})
                ((and (>= x (at 41 et))(< x (at 42 et))) { "class": c6, "name": n66, "tier": "6.6", "deb": (at 41 deb)})
                ((and (>= x (at 42 et))(< x (at 43 et))) { "class": c6, "name": n67, "tier": "6.7", "deb": (at 42 deb)})
                ((and (>= x (at 43 et))(< x (at 44 et))) { "class": c7, "name": n71, "tier": "7.1", "deb": (at 43 deb)})
                ((and (>= x (at 44 et))(< x (at 45 et))) { "class": c7, "name": n72, "tier": "7.2", "deb": (at 44 deb)})
                ((and (>= x (at 45 et))(< x (at 46 et))) { "class": c7, "name": n73, "tier": "7.3", "deb": (at 45 deb)})
                ((and (>= x (at 46 et))(< x (at 47 et))) { "class": c7, "name": n74, "tier": "7.4", "deb": (at 46 deb)})
                ((and (>= x (at 47 et))(< x (at 48 et))) { "class": c7, "name": n75, "tier": "7.5", "deb": (at 47 deb)})
                ((and (>= x (at 48 et))(< x (at 49 et))) { "class": c7, "name": n76, "tier": "7.6", "deb": (at 48 deb)})
                { "class": c7, "name": n77, "tier": "7.7", "deb": (at 49 deb)}
            )
        )
    )
    (defun UC_IzCullable:bool (input:object{UtilityAtsV3.Awo})
        (let*
            (
                (present-time:time (at "block-time" (chain-data)))
                (stored-time:time (at "cull-time" input))
                (diff:decimal (diff-time present-time stored-time))
            )
            (if (>= diff 0.0)
                true
                false
            )
        )
    )
    (defun UC_IzUnstakeObjectValid:bool (input:object{UtilityAtsV3.Awo})
        (let*
            (
                (values:[decimal] (at "reward-tokens" input))
                (sum-values:decimal (fold (+) 0.0 values))
            )
            (if (> sum-values 0.0)
                true
                false
            )
        )
    )
    (defun UC_KickStartIndex:decimal (rt-amounts:[decimal] rbt-request-amount:decimal)
        @doc "Pure compute (audit finding #11M / M2): the index a KickStart with these \
            \ inputs would produce (sum(rt-amounts) / rbt-request-amount). Returns -1.0 \
            \ if rbt-request-amount is not strictly positive, so callers can bound-check \
            \ the result without a raw division-by-zero crash before their own \
            \ (> rbt-request-amount 0.0) enforce gets a chance to fire with a clearer \
            \ message - -1.0 trivially fails a >= floor and trivially passes a <= \
            \ ceiling, deferring to that later, better-worded rejection either way."
        (if
            (> rbt-request-amount 0.0)
            (/ (fold (+) 0.0 rt-amounts) rbt-request-amount)
            -1.0
        )
    )
    (defun UCv_MakeHardIntervals:[integer] (start:integer growth:integer)
        @doc "Creates a Soft Interval List"
        (enforce (= (mod start growth) 0) (format "{} must be divisible by {} and it is not" [start growth]))
        (let*
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (chain:[integer]
                    (fold
                        (lambda
                            (acc:[integer] item:integer)
                            (ref-U|LST::UC_AppL acc (+ (ref-U|LST::UC_LE acc) item))
                        )
                        [start]
                        (make-list 48 growth)
                    )
                )
                (big:integer (* 7 growth))
                (last:integer (ref-U|LST::UC_LE chain))
                (very-last:integer (+ last big))
                (final-lst:[integer] (ref-U|LST::UC_AppL chain very-last))
            )
            (reverse final-lst)
        )
    )
    (defun UCv_MakeSoftIntervals:[integer] (start:integer growth:integer)
        @doc "Creates a Soft Interval List of Integers \
            \ Used when creating|setting-up an Autostake Pair"
        (enforce (= (mod start growth) 0) (format "{} must be divisible by {} and it is not" [start growth]))
        (enforce (= (mod growth 3) 0) (format "{} must be divisible by 3 and it is not" [growth]))
        (let*
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (small:integer (/ growth 3))
                (medium:integer (* small 2))
                (chain1:[integer] (fold (lambda (acc:[integer] item:integer) (ref-U|LST::UC_AppL acc (+ (ref-U|LST::UC_LE acc) item))) [start] (make-list 6 growth)))
                (chain2:[integer] (fold (lambda (acc:[integer] item:integer) (ref-U|LST::UC_AppL acc (+ (ref-U|LST::UC_LE acc) item))) chain1 (+ (make-list 5 medium) (make-list 2 small))))
                (chain3:[integer] (fold (lambda (acc:[integer] item:integer) (ref-U|LST::UC_AppL acc (+ (ref-U|LST::UC_LE acc) item))) chain2 (+ (make-list 5 medium) (make-list 2 small))))
                (chain4:[integer] (fold (lambda (acc:[integer] item:integer) (ref-U|LST::UC_AppL acc (+ (ref-U|LST::UC_LE acc) item))) chain3 (+ (make-list 5 medium) (make-list 2 small))))
                (chain5:[integer] (fold (lambda (acc:[integer] item:integer) (ref-U|LST::UC_AppL acc (+ (ref-U|LST::UC_LE acc) item))) chain4 (+ (make-list 5 medium) (make-list 2 small))))
                (chain6:[integer] (fold (lambda (acc:[integer] item:integer) (ref-U|LST::UC_AppL acc (+ (ref-U|LST::UC_LE acc) item))) chain5 (+ (make-list 5 medium) (make-list 2 small))))
                (chain7:[integer] (fold (lambda (acc:[integer] item:integer) (ref-U|LST::UC_AppL acc (+ (ref-U|LST::UC_LE acc) item))) chain6 (+ (make-list 5 medium) (make-list 2 small))))
                (last:integer (ref-U|LST::UC_LE chain7))
                (very-last:integer (+ last 24))
                (final-lst:[integer] (ref-U|LST::UC_AppL chain7 very-last))
            )
            (reverse final-lst)
        )
    )
    (defun UC_MultiReshapeUnstakeObject:[object{UtilityAtsV3.Awo}] (input:[object{UtilityAtsV3.Awo}] remove-position:integer)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (fold
                (lambda
                    (acc:[object{UtilityAtsV3.Awo}] item:object{UtilityAtsV3.Awo})
                    (ref-U|LST::UC_AppL
                        acc
                        (UC_ReshapeUnstakeObject item remove-position)
                    )
                )
                []
                input
            )
        )
    )
    (defun UC_PromilleSplit:[decimal] (promille:decimal input:decimal input-precision:integer)
        @doc "Helper Function used in the <ATS|C_ColdRecovery> Function"
        (let*
            (
                (ref-U|DEC:module{OuronetDecimalsV2} U|DEC)
                (fee:decimal (ref-U|DEC::UCv_Promille input promille input-precision))
                (remainder:decimal (- input fee))
            )
            [remainder fee]
        )
    )
    (defun UC_ReshapeUnstakeObject:object{UtilityAtsV3.Awo} (input:object{UtilityAtsV3.Awo} remove-position:integer)
        @doc "Drops <remove-position> from <input>'s reward-tokens array and folds its value into slot 0 \
            \ (the primal RT), mirroring the pool-level primal-RT swap in ATSU.XI_RemoveSecondary. \
            \ Fix (audit finding #1C / C2c): this MUST run unconditionally — an all-zero (never-touched) \
            \ Awo still needs its array shrunk to match the post-removal reward-token list, or every later \
            \ read (URCx_PosObjSt, XIv_StoreUnstakeObject) that structurally compares it against a freshly \
            \ length-derived zero/negative sentinel will see a stale, longer array and misclassify an \
            \ empty slot as permanently occupied. UCv_SolidifyUnstakeObject is safe to run unconditionally: \
            \ merging a 0.0 removee into slot 0 is a no-op on the value, it only ever needs to shrink the array."
        (UCv_SolidifyUnstakeObject input remove-position)
    )
    (defun UCv_SolidifyUnstakeObject:object{UtilityAtsV3.Awo} (input:object{UtilityAtsV3.Awo} remove-position:integer)
        (let*
            (
                (values:[decimal] (at "reward-tokens" input))
                (cull-time:time (at "cull-time" input))
                (how-many-rts:integer (length values))
            )
            (enforce (and (> remove-position 0) (< remove-position how-many-rts)) "Invalid <remove-position>")
            (let*
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (primal:decimal (at 0 (at "reward-tokens" input)))
                    (removee:decimal (at remove-position (at "reward-tokens" input)))
                    (remove-lst:[decimal] (ref-U|LST::UC_RemoveItemAt values remove-position))
                    (new-values:[decimal] (ref-U|LST::UC_ReplaceAt remove-lst 0 (+ primal removee)))
                )
                { "reward-tokens"   : new-values
                , "cull-time"       : cull-time}
            )
        )
    )
    (defun UCv_SplitBalanceWithBooleans:[decimal] (precision:integer amount:decimal milestones:integer boolean:[bool])
        @doc "Splits an Amount according to specific ATS-Pair Parameters related to the list of Reward Tokens \
            \ Helper function used in the Autostake Module"
        (enforce (> milestones 0) "Cannot split with zero milestones")
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (split:decimal (floor (/ amount (dec milestones)) precision))
                (tr-nr:integer (length (ref-U|LST::UC_Search boolean true)))
                (multiply:integer (- milestones 1))
            )
            (enforce (> split 0.0) (format "Amount {} to small to split into {} milestones" [amount milestones]))
            (enforce (= milestones tr-nr) "Input Lists do not sync")
            (let*
                (
                    (big-chunk:decimal (floor (* split (dec multiply)) precision))
                    (last-split:decimal (floor (- amount big-chunk) precision))
                )
                (enforce (= (+ big-chunk last-split) amount) (format "Amount of {} could not be split into {} milestones succesfully" [amount milestones]))
                (let*
                    (
                        (output-without-last:[decimal]
                            (fold
                                (lambda
                                    (acc:[decimal] truth:bool)
                                    (if truth
                                        (ref-U|LST::UC_AppL acc split)
                                        (ref-U|LST::UC_AppL acc 0.0)
                                    )
                                )
                                []
                                boolean
                            )
                        )
                        (positions-lst:[integer] (ref-U|LST::UC_Search output-without-last split))
                        (last-element-value-position:integer (at (- (length positions-lst) 1) positions-lst) )
                        (output:[decimal] (ref-U|LST::UC_ReplaceAt output-without-last last-element-value-position last-split))
                    )
                    output
                )
            )
        )
    )
    (defun UC_SplitByIndexedRBT:[decimal]
        (
            rbt-amount:decimal
            pair-rbt-supply:decimal
            index:decimal
            resident-amounts:[decimal]
            rt-precisions:[integer]
        )
        @doc "Called from ATS.ATS|UC_RTSplitAmounts: Splits a RBT value, the <rbt-amount>, using following inputs: \
            \ Reward-Bearing-Token supply <rbt-supply> of an <atspair> (read below) \
            \ The <index> of the <atspair> (read below) \
            \ A list <resident-amounts> respresenting amounts of resident Reward-Tokens of the <atpsair> \
            \ A list <rt-precision-lst> representing the precision of these Reward-Tokens \
            \ \
            \ Resulting a decimal list of Reward-Token Values coresponding to the input <rbt-amount> \
            \ The Actual computation takes place in the UTILITY Module in the <UC_SplitByIndexedRBT> Function"
        (if (= rbt-amount pair-rbt-supply)
            resident-amounts
            (let*
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (ref-U|INT:module{OuronetIntegersV2} U|INT)
                    (max-precision:integer (ref-U|INT::UEV_MaxInteger rt-precisions))
                    (max-pp:integer (at 0 (ref-U|LST::UC_Search rt-precisions max-precision)))
                    (indexed-rbt:decimal (floor (* rbt-amount index) max-precision))
                    (resident-sum:decimal (fold (+) 0.0 resident-amounts))
                    (preliminary-output:[decimal]
                        (fold
                            (lambda
                                (acc:[decimal] index:integer)
                                (ref-U|LST::UC_AppL acc (floor (* (/ (at index resident-amounts) resident-sum) indexed-rbt) (at index rt-precisions)))
                            )
                            []
                            (enumerate 0 (- (length resident-amounts) 1))
                        )
                    )
                    (po-sum:decimal (fold (+) 0.0 preliminary-output))
                    (black-sheep:decimal (at max-pp preliminary-output))
                    (white-sheep:decimal (- indexed-rbt (- po-sum black-sheep)))
                    (output:[decimal] (ref-U|LST::UC_ReplaceAt preliminary-output max-pp white-sheep))
                )
                output
            )
        )
    )
    (defun UC_IzStoicTagIndexChar:bool (c:string)
        @doc "True when <c> is a lowercase letter or digit (StoicTag index charset)."
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ncl:[string] (ref-U|CT::CT_NON_CAPITAL_LETTERS))
                (n:[string] (ref-U|CT::CT_NUMBERS))
            )
            (or (contains c ncl) (contains c n))
        )
    )
    (defun UC_IzStoicTagIndex:bool (name:string)
        @doc "True when <name> meets Autostake index rules (charset 0, prohibited chars, length) but lowercase letters and digits only."
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (aipc:[string] (ref-U|CT::CT_ACCOUNT_ID_PROH-CHAR))
                (min:integer (ref-U|CT::CT_MIN_DESIGNATION_LENGTH))
                (max:integer (ref-U|CT::CT_ACCOUNT_ID_MAX_LENGTH))
                (al:integer (length name))
            )
            (fold (and) true
                [
                    (is-charset 0 name)
                    (not (contains name aipc))
                    (fold
                        (lambda (ok:bool c:string) (and ok (UC_IzStoicTagIndexChar c)))
                        true
                        (str-to-list name)
                    )
                    (>= al min)
                    (<= al max)
                ]
            )
        )
    )
    (defun UEV_AutostakeIndex (ats:string)
        @doc "Enforces that ATS Index Name <account> ID meets charset and length requirements"
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (aipc:[string] (ref-U|CT::CT_ACCOUNT_ID_PROH-CHAR))
                (min:integer (ref-U|CT::CT_MIN_DESIGNATION_LENGTH))
                (max:integer (ref-U|CT::CT_ACCOUNT_ID_MAX_LENGTH))
                (al:integer (length ats))
            )
            (enforce
                (is-charset 0 ats)
                (format "Account ID does not conform to the required charset: {}" [ats])
            )
            (enforce
                (not (contains ats aipc))
                (format "Account ID contained a prohibited character: {}" [ats])
            )
            (enforce
                (ref-U|DALOS::UC_IzStringANC ats false false)
                "Atspair does not conform character-wise (Alphanumeric)"
            )
            (enforce
                (and
                    (>= al min)
                    (<= al max)
                )
                "Atspair does not conform to the ATS-Pair Standards for Size!"
            )
        )
    )
    (defun UEV_StoicTagIndex (name:string)
        @doc "Enforces StoicTag name: same rules as UEV_AutostakeIndex, but no capital letters."
        (enforce
            (UC_IzStoicTagIndex name)
            (format "StoicTag name {} does not conform to index standards (Autostake rules, lowercase only)" [name])
        )
    )
    (defun UEV_UniqueAtspair (ats:string)
        @doc "Enforces that an Unique Account designating an <ats> ID meets charset and length requirements \
            \ Unique Accounts are ATS-IDs (composed of the Index Name - Unique Identifier)"
        (UEV_AutostakeIndex (take (- (length ats) 13) ats))
    )
    (defun UEV_CRF|Positions (fee-positions:integer)
        @doc "Enforces <fee-positions> are either -1 or betwee 1 and 7 inclusive"
        (enforce (contains fee-positions (+ [-1] (enumerate 1 7))) (format "Fee Position {} is invalid" [fee-positions]))
    )
    (defun UEV_CRF|FeeThresholds (fee-thresholds:[decimal] c-rbt-prec:integer)
        @doc "Enforces <fee-thresholds> has between 1 and 100 entries (a doc-wording \
            \ fix, audit finding #15M / M6 - this bounds the COUNT of thresholds, not \
            \ their values; thresholds are raw cold-RBT token amounts with no inherent \
            \ value ceiling), each entry conforms with the C-RBT precision, and entries \
            \ are strictly increasing one after another."
        (let
            (
                (size:integer (length fee-thresholds))
            )
            (enforce
                (and
                    (>= size 1)
                    (<= size 100)
                )
                "Between 1 and 100 Cold Recovery Fee Threhsolds allowed"
            )
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (fee-threshold:decimal (at idx fee-thresholds))
                        )
                        (if (<= idx (- size 2))
                            (let
                                (
                                    (next-fee-threshold:decimal (at (+ idx 1) fee-thresholds))
                                )
                                (enforce (< fee-threshold next-fee-threshold) "Invalid Fee Threhsolds Chain")
                            )
                            true
                        )
                        (enforce (= (floor fee-threshold c-rbt-prec) fee-threshold) "Invalid Fee Threshold Precision")
                    )
                )
                (enumerate 0 (- size 1))
            )
        )
    )
    (defun UEV_CRF|FeeArray (fee-positions:integer fee-thresholds:[decimal] fee-array:[[decimal]])
        (let
            (
                (ref-U|DEC:module{OuronetDecimalsV2} U|DEC)
                (l-ft:integer (length fee-thresholds))
                (l-fa:integer (length fee-array))
                (not-zero-fee-array:bool
                    (not
                        (fold (and) true
                            [
                                (= l-ft 1)
                                (= (at 0 fee-thresholds) 0.0)
                                (= l-fa 1)
                                (= (length (at 0 fee-array)) 1)
                                (= (at 0 (at 0 fee-array)) 0.0)
                            ]
                        )
                    )
                )
            )
            (ref-U|DEC::UEV_DecimalArray fee-array)
            (if not-zero-fee-array
                (do
                    (if (= fee-positions -1)
                        (enforce (= l-fa 1) "The input <fee-array> must be of length 1")
                        (enforce (= l-fa fee-positions) (format "The input <fee-array> must be of length {}" [fee-positions]))
                    )
                    (enforce
                        (= (length (at 0 fee-array)) (+ l-ft 1))
                        "Inner Lists of the <fee-array> are incompatible with the <fee-thresholds> length"
                    )
                )
                true
            )
            (map
                (lambda
                    (fee:decimal)
                    (UEV_Fee fee)
                )
                (fold (+) [] fee-array)
            )
        )
    )
    (defun UEV_Fee (fee:decimal)
        (enforce
            (fold (and) true [(>= fee 0.0)(<= fee 999.0)(= (floor fee 4) fee)])
            "Invalid Autostake Fee Value"
        )
    )
    (defun UEV_Decay (decay:integer)
        (enforce
            (and
                (>= decay 1)
                (<= decay 9125)
            )
            "No More than 25 years (9125 days) can be set for Decay Period"
        )
    )
    (defun UEV_HibernationFees (peak:decimal decay:decimal)
        @doc "Fix (audit finding #10M / M1): removed a stray, malformed 7th predicate \
            \ (`(= () 0.0)` - comparing Pact's unit value against 0.0, always false) that \
            \ made this enforce fail unconditionally for every input. Owner confirmed \
            \ (2026-08-17) there was no intended 7th bound - simple debris, deleted."
        (enforce
            (fold (and) true
                [
                    (= (floor peak 4) peak)
                    (> peak 0.0)
                    (<= peak 800.0)
                    (= (floor decay 4) decay)
                    (> decay 0.0)
                    (< decay 1.0)
                ]
            )
            "Invalid Hibernation Fees"
        )
        (let
            (
                (scale:decimal 10000.0)
                (scaled-a:integer (floor (* peak scale)))
                (scaled-b:integer (floor (* decay scale)))
            )
            (enforce
                (= (mod scaled-a scaled-b ) 0)
                "Invalid Hibernation Fees via Scaled Division"
            )
        )
    )
    (defun UEV_ColdDurationParameters (soft-or-hard:bool base:integer growth:integer)
        @doc "Fix (audit finding #9H / H4): the soft branch's enforce carried a stray \
            \ 3rd argument built from an incomplete `format` call (no {} placeholder, \
            \ no substitution list) - a hard arity error that made the soft-duration \
            \ path unconditionally uncallable. Collapsed to a single, correctly-formed \
            \ 2-arg enforce, matching the UCv_MakeSoftIntervals convention above. Fix \
            \ (audit finding #16M / M7): neither branch required growth > 0. The \
            \ duration table these parameters build (UCv_MakeSoftIntervals / \
            \ UCv_MakeHardIntervals) is designed to always decrease wait-time as elite \
            \ tier increases, never the reverse; a negative growth silently inverted \
            \ that curve, so added an explicit floor to both branches."
        (if soft-or-hard
            (enforce
                (fold (and) true
                    [
                        (> growth 0)
                        (= (mod base growth) 0)
                        (= (mod growth 3) 0)
                    ]
                )
                (format "Invalid Soft Cold Recovery Duration Parameters: Base {} Growth {}" [base growth])
            )
            (enforce
                (and
                    (> growth 0)
                    (= (mod base growth) 0)
                )
                "Invalid Hard Cold Recovery Duration Parameters"
            )
        )
    )
)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/10_U_DPTF.pact =============
(interface UtilityDptfV2
    @doc "Exported Utility Functions for the DPTF Module \
        \ Commented Functions are internal use only and have no use outside the module"
    (defschema DispoData
        @doc "Stores the information needed to compute the maximum Negative Ouro an Account is allowed to overconsume"
        elite-auryn-amount:decimal
        auryndex-value:decimal
        elite-auryndex-value:decimal
        major-tier:integer
        minor-tier:integer
        ouroboros-precision:integer
    )
    (defun UDC_EmptyDispo:object{DispoData} ())
    (defun UC_TwoSplitter:[integer] (input:integer))
    (defun UC_FourSplitter:[integer] (input:integer))
    (defun UC_EightSplitter:[integer] (input:integer))
    (defun UC_OuroDispo:decimal (input:object{DispoData}))
    (defun UC_VolumetricTax (precision:integer amount:decimal))
)
(module U|DPTF GOV
    @doc "DPTF fungible-token utility library (implements UtilityDptfV2). Provides \
        \ even-split helpers that divide an integer into 2/4/8 near-equal parts, the \
        \ DispoData schema plus helpers for computing an account's max negative-Ouro \
        \ overconsumption, and UC_VolumetricTax for \
        \ the logarithmic volumetric transaction tax."
    (implements UtilityDptfV2)
    (defcap GOV ()                                      (compose-capability (GOV|U|DPTF_ADMIN)))
    (defcap GOV|U|DPTF_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    (defun UDC_EmptyDispo:object{UtilityDptfV2.DispoData} ()
        {"elite-auryn-amount"           :0.0
        ,"auryndex-value"               :-1.0
        ,"elite-auryndex-value"         :-1.0
        ,"major-tier"                   :0
        ,"minor-tier"                   :0
        ,"ouroboros-precision"          :24}
    )
    (defun UC_TwoSplitter:[integer] (input:integer)
        (let
            (
                (dec-in:decimal (dec input))
                (div:decimal (/ dec-in 2.0))
                (rest:decimal (- div (dec (floor div))))
            )
            (cond
                ((= rest 0.0) (make-list 2 (floor div)))
                ((= rest 0.5) (+ (make-list 1 (+ 1 (floor div))) (make-list 1 (floor div))))
                [0 0 0 0]
            )
        )
    )
    (defun UC_FourSplitter:[integer] (input:integer)
        (let
            (
                (dec-in:decimal (dec input))
                (div:decimal (/ dec-in 4.0))
                (rest:decimal (- div (dec (floor div))))
            )
            (cond
                ((= rest 0.0) (make-list 4 (floor div)))
                ((= rest 0.25) (+ (make-list 1 (+ 1 (floor div))) (make-list 3 (floor div))))
                ((= rest 0.5) (+ (make-list 2 (+ 1 (floor div))) (make-list 2 (floor div))))
                ((= rest 0.75) (+ (make-list 3 (+ 1 (floor div))) (make-list 1 (floor div))))
                [0 0 0 0]
            )
        )
    )
    (defun UC_EightSplitter:[integer] (input:integer)
        (let
            (
                (dec-in:decimal (dec input))
                (div:decimal (/ dec-in 8.0))
                (rest:decimal (- div (dec (floor div))))
            )
            (cond
                ((= rest 0.0) (make-list 8 (floor div)))
                ((= rest 0.125) (+ (make-list 1 (+ 1 (floor div))) (make-list 7 (floor div))))
                ((= rest 0.25) (+ (make-list 2 (+ 1 (floor div))) (make-list 6 (floor div))))
                ((= rest 0.375) (+ (make-list 3 (+ 1 (floor div))) (make-list 5 (floor div))))
                ((= rest 0.5) (+ (make-list 4 (+ 1 (floor div))) (make-list 4 (floor div))))
                ((= rest 0.625) (+ (make-list 5 (+ 1 (floor div))) (make-list 3 (floor div))))
                ((= rest 0.75) (+ (make-list 6 (+ 1 (floor div))) (make-list 2 (floor div))))
                ((= rest 0.875) (+ (make-list 7 (+ 1 (floor div))) (make-list 1 (floor div))))
                [0 0 0 0]
            )
        )
    )
    (defun UC_OuroDispo:decimal (input:object{UtilityDptfV2.DispoData})
        (let
            (
                (ea-amount:decimal (at "elite-auryn-amount" input))
                (a-idx:decimal (at "auryndex-value" input))
                (ea-idx:decimal (at "elite-auryndex-value" input))
                (major:decimal (dec (at "major-tier" input)))
                (minor:decimal (dec (at "minor-tier" input)))
                (o-prec:integer (at "ouroboros-precision" input))
                (olp:decimal
                    (if (< major 3.0)
                        0.0
                        (floor (+ (/ (- (+ (* (- major 1) 7.0) minor) 15.0) 10.0) 11.5) 1)
                    )
                )
                (olpd:decimal (floor (/ olp 100.0) 3))
            )
            (if (or (= -1.0 a-idx) (= -1.0 ea-idx))
                0.0
                (floor (fold (*) 1.0 [a-idx ea-idx ea-amount olpd]) o-prec)
            )
        )
    )
    (defun UC_VolumetricTax (precision:integer amount:decimal)
        @doc "Computes Volumetric-Transaction-Tax (VTT) value, given an Input Decimal <amount>"
        (let*
            (
                (amount-int:integer (floor amount))
                (amount-str:string (int-to-str 10 amount-int))
                (amount-str-rev-lst:[string] (reverse (str-to-list amount-str)))
                (amount-dec-rev-lst:[decimal] (map (lambda (x:string) (dec (str-to-int 10 x))) amount-str-rev-lst))
                (integer-lst:[integer] (enumerate 0 (- (length amount-dec-rev-lst) 1)))
                (logarithm-lst:[decimal] (map (lambda (u:integer) (UCx_VolumetricPermile precision u)) integer-lst))
                (multiply-lst:[decimal] (zip (lambda (x:decimal y:decimal) (* x y)) amount-dec-rev-lst logarithm-lst))
                (volumetric-fee:decimal (floor (fold (+) 0.0 multiply-lst) precision))
            )
            volumetric-fee
        )
    )
    (defun UCx_VolumetricPermile:decimal (precision:integer unit:integer)
        @doc "Auxiliary computation function needed to compute the volumetric the VTT"
        (let*
            (
                (logarithm-base:decimal (if (= unit 0) 0.0 (dec (str-to-int 10 (concat (make-list unit "7"))))))
                (logarithm-number:decimal (dec (^ 10 unit)))
                (logarithm:decimal (floor (log logarithm-base logarithm-number) precision))
                (volumetric-permile:decimal (floor (* logarithm-number (/ logarithm 1000.0)) precision))
            )
            volumetric-permile
        )
    )
)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/11_U_VST.pact ==============
(interface UtilityVstV3
    @doc "Exported Utility Functions for the VST Module"
    (defun UC_MakeVestingDateList:[time] (offset:integer duration:integer milestones:integer))
    (defun UCv_SplitBalanceForVesting:[decimal] (precision:integer amount:decimal milestones:integer))
    (defun UC_VestingID:[string] (dptf-name:string dptf-ticker:string))
    (defun UC_SleepingID:[string] (dptf-name:string dptf-ticker:string))
    (defun UC_HibernationID:[string] (dptf-name:string dptf-ticker:string))
    (defun UC_FrozenID:[string] (dptf-name:string dptf-ticker:string))
    (defun UC_ReservedID:[string] (dptf-name:string dptf-ticker:string))
    (defun UC_EquityID:[string] (sft-name:string sft-ticker:string))
    (defun UEV_Milestone (milestones:integer))
    (defun UEV_MilestoneWithTime (offset:integer duration:integer milestones:integer upper-limit-in-seconds:integer))
    (defun UC_BlessedID:[string] (dptf-name:string dptf-ticker:string))
)
(module U|VST GOV
    @doc "Vesting (VST) utility library (implements UtilityVstV3). Builds milestone date \
        \ lists and splits balances across milestones, and generates special token \
        \ name/ticker id pairs for the various locked states — Vested, Sleeping, \
        \ Hibernating, Frozen, Reserved, and Equity — via a shared helper. Validators bound \
        \ milestone counts (1-250) and durations (max 25 years)."
    (implements UtilityVstV3)
    (defcap GOV ()                                      (compose-capability (GOV|U|VST_ADMIN)))
    (defcap GOV|U|VST_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UC_MakeVestingDateList:[time] (offset:integer duration:integer milestones:integer)
        @doc "Makes a Times list with unvesting milestones according to vesting parameters"
        (let*
            (
                (present-time:time (at "block-time" (chain-data)))
                (first-time:time (add-time present-time offset))
                (times:[time] [first-time])
            )
            (if (= milestones 1)
                [(add-time first-time duration)]
                (fold
                    (lambda
                        (acc:[time] idx:integer)
                        (let*
                            (
                                (to-add:integer (* idx duration))
                                (new-time:time (add-time first-time to-add))
                            )
                            (+ acc [new-time])
                        )
                    )
                    times
                    (enumerate 1 (- milestones 1))
                )
            )
        )
    )
    (defun UCv_SplitBalanceForVesting:[decimal] (precision:integer amount:decimal milestones:integer)
        @doc "Splits an Amount according to vesting parameters"
        (UEV_Milestone milestones)
        (enforce (!= milestones 0) "Cannot split with zero milestones")
        (let
            (
                (split:decimal (floor (/ amount (dec milestones)) precision))
                (multiply:integer (- milestones 1))
            )
            (enforce (> split 0.0) (format "Amount {} too small to split into {} milestones" [amount milestones]))
            (let*
                (
                    (big-chunk:decimal (floor (* split (dec multiply)) precision))
                    (last-split:decimal (floor (- amount big-chunk) precision))
                )
                (enforce (= (+ big-chunk last-split) amount) (format "Amount of {} could not be split into {} milestones succesfully" [amount milestones]))
                (+ (make-list multiply split) [last-split])
            )
        )
    )
    (defun UC_VestingID:[string] (dptf-name:string dptf-ticker:string)
        (UCx_SpecialID dptf-name dptf-ticker "Vested" "V")
    )
    (defun UC_SleepingID:[string] (dptf-name:string dptf-ticker:string)
        (UCx_SpecialID dptf-name dptf-ticker "Sleeping" "Z")
    )
    (defun UC_HibernationID:[string] (dptf-name:string dptf-ticker:string)
        (UCx_SpecialID dptf-name dptf-ticker "Hibernating" "H")
    )
    (defun UC_FrozenID:[string] (dptf-name:string dptf-ticker:string)
        (UCx_SpecialID dptf-name dptf-ticker "Frozen" "F")
    )
    (defun UC_ReservedID:[string] (dptf-name:string dptf-ticker:string)
        (UCx_SpecialID dptf-name dptf-ticker "Reserved" "R")
    )
    (defun UC_BlessedID:[string] (dptf-name:string dptf-ticker:string)
        @doc "Blessed <B|> special true-fungible id. Mirrors Frozen exactly in SHAPE; the two \
            \ differ in what the variant is FOR, not in how its id is built."
        (UCx_SpecialID dptf-name dptf-ticker "Blessed" "B")
    )
    (defun UC_EquityID:[string] (sft-name:string sft-ticker:string)
        (UCx_SpecialID sft-name sft-ticker "Equity" "E")  
    )
    (defun UCx_SpecialID:[string] (dptf-name:string dptf-ticker:string special-name:string special-prefix:string)
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (max-name:integer (ref-U|CT::CT_MAX_TOKEN_NAME_LENGTH))
                (max-ticker:integer (ref-U|CT::CT_MAX_TOKEN_TICKER_LENGTH))
                (caron:string "^")
                (s1:string (+ special-name caron))
                (s2:string (+ special-prefix BAR))
                (l1:integer (- max-name (length s1)))
                (l2:integer (- max-ticker (length s2)))
                (vested-name:string (concat [s1 (take l1 dptf-name)]))
                (vested-ticker:string (concat [s2 (take l2 dptf-ticker)]))
            )
            [vested-name vested-ticker]
        )
    )
    (defun UEV_Milestone (milestones:integer)
        @doc "Restrict Milestone integer between 1 and 250 Milestones"
        (enforce
            (and (>= milestones 1) (<= milestones 250))
            (format "Milestone splitting number {} is out of bounds"[milestones])
        )
    )
    (defun UEV_MilestoneWithTime (offset:integer duration:integer milestones:integer upper-limit-in-seconds:integer)
        @doc "Validates Milestone duration to be lower than 25 years"
        (UEV_Milestone milestones)
        (enforce
            (and (>= offset 0) (>= duration 0))
            "Offset and Duration cannot be negative"
        )
        (enforce
            (<= (+ (* milestones duration ) offset) upper-limit-in-seconds)
            "Upper Lock Time Exceeded"
        )
    )
)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/12_U_SWP.pact ==============
(interface UtilitySwpV3
    @doc "Exported Utility Functions for the SWP Module"
    (defschema DirectRawSwapInput
        A:decimal
        X:[decimal]
        input-amounts:[decimal]
        input-positions:[integer]
        output-position:integer
        output-precision:integer
        weights:[decimal]
    )
    (defschema InverseRawSwapInput
        A:decimal
        X:[decimal]
        output-amount:decimal
        output-position:integer
        input-position:integer
        input-precision:integer
        weights:[decimal]
    )
    (defschema DirectSwapInputData
        input-ids:[string]
        input-amounts:[decimal]
        output-id:string
    )
    (defschema ReverseSwapInputData
        output-id:string
        output-amount:decimal
        input-id:string
    )
    (defschema DirectTaxedSwapOutput
        lp-fuel:[decimal]           
        o-id:string                 
        o-id-special:decimal        
        o-id-liquid:decimal         
        o-id-netto:decimal          
    )
    (defschema InverseTaxedSwapOutput
        o-id-liquid:decimal         
        o-id-special:decimal        
        lp-fuel:[decimal]           
        i-id:string                 
        i-id-brutto:decimal         
    )
    (defschema SwapFeez
        lp:decimal
        special:decimal
        boost:decimal
    )
    (defschema VirtualSwapEngine
        v-tokens:[string]           
        v-prec:[integer]            
        account:string              
        account-supply:[decimal]    
        swpair:string               
        X:[decimal]                 
        A:decimal                   
        W:[decimal]                 
        F:object{SwapFeez}          
        fuel:[decimal]              
        special:[decimal]           
        boost:[decimal]             
        swaps:[object{DirectSwapInputData}] 
    )
    (defun UDC_DirectRawSwapInput:object{DirectRawSwapInput} (a:decimal b:[decimal] c:[decimal] d:[integer] e:integer f:integer g:[decimal]))
    (defun UDC_InverseRawSwapInput:object{InverseRawSwapInput} (a:decimal b:[decimal] c:decimal d:integer e:integer f:integer g:[decimal]))
    (defun UDC_DirectSwapInputData:object{DirectSwapInputData} (a:[string] b:[decimal] c:string))
    (defun UDC_ReverseSwapInputData:object{ReverseSwapInputData} (a:string b:decimal c:string))
    (defun UDC_DirectTaxedSwapOutput:object{DirectTaxedSwapOutput} (a:[decimal] b:string c:decimal d:decimal e:decimal))
    (defun UDC_InverseTaxedSwapOutput:object{InverseTaxedSwapOutput} (a:decimal b:decimal c:[decimal] d:string e:decimal))
    (defun UDC_SwapFeez:object{SwapFeez} (a:decimal b:decimal c:decimal))
    (defun UDC_VirtualSwapEngine:object{VirtualSwapEngine} (a:[string] b:[integer] c:string d:[decimal] e:string f:[decimal] g:decimal h:[decimal] i:object{SwapFeez} j:[decimal] k:[decimal] l:[decimal] m:[object{DirectSwapInputData}]))
    (defun UC_ComputeY (drsi:object{DirectRawSwapInput}))
    (defun UCv_ComputeInverseY (irsi:object{InverseRawSwapInput}))
    (defun UC_YNext (Y:decimal A:decimal D:decimal n:decimal S-Prime:decimal P-Prime:decimal))
    (defun UC_ZNext (Y:decimal A:decimal D:decimal n:decimal S-Prime:decimal P-Prime:decimal))
    (defun UC_ComputeD:decimal (A:decimal X:[decimal]))
    (defun UC_DNext (D:decimal A:decimal X:[decimal]))
    (defun UC_ComputeWP (drsi:object{DirectRawSwapInput}))
    (defun UC_ComputeInverseWP (irsi:object{InverseRawSwapInput}))
    (defun UC_ComputeEP:decimal (drsi:object{DirectRawSwapInput}))
    (defun UC_ComputeInverseEP:decimal (irsi:object{InverseRawSwapInput}))
    (defun UC_BalancedLiquidity:[decimal] (ia:decimal ip:integer i-prec X:[decimal] Xp:[integer]))
    (defun UC_LP:decimal (input-amounts:[decimal] pts:[decimal] lps:decimal lpp:integer))
    (defun UC_LpID:[string] (token-names:[string] token-tickers:[string] weights:[decimal] amp:decimal))
    (defun UC_AddSupply:[decimal] (X:[decimal] input-amounts:[decimal] ip:[integer]))
    (defun UC_RemoveSupply:[decimal] (X:[decimal] output-amount:decimal op:integer))
    (defun UC_PoolID:string (token-ids:[string] weights:[decimal] amp:decimal))
    (defun UC_Prefix:string (weights:[decimal] amp:decimal))
    (defun UC_AreOnPools:[bool] (id1:string id2:string swpairs:[string]))
    (defun UC_FilterOne:[string] (swpairs:[string] id:string))
    (defun UC_FilterTwo:[string] (swpairs:[string] id1:string id2:string))
    (defun UC_IzOnPool:bool (id:string swpair:string))
    (defun UC_IzOnPools:[bool] (id:string swpairs:[string]))
    (defun UC_MakeGraphNodes:[string] (input-id:string output-id:string swpairs:[string]))
    (defun UC_PoolTokensFromPairs:[[string]] (swpairs:[string]))
    (defun UC_SpecialFeeOutputs:[decimal] (sftp:[decimal] input-amount:decimal output-precision:integer))
    (defun UC_TokensFromSwpairString:[string] (swpair:string))
    (defun UC_UniqueTokens:[string] (swpairs:[string]))
    (defun UC_MakeLiquidityList (swpair:string ptp:integer amount:decimal))
    (defun UC_IntPow:decimal (base:decimal power:integer))
    (defun UC_PoolType:string (swpair:string))
)
(module U|SWP GOV
    @doc "Swap-pool math and helper library (implements UtilitySwpV3). Defines swap \
        \ input/output schemas with UDC constructors, and implements the pool invariant \
        \ solvers: Curve-style stable-pool math, weighted and equal-weight constant-product \
        \ swaps and inverses, plus LP and pool-id helpers and swpair/token routing \
        \ utilities."
    (implements UtilitySwpV3)
    (defcap GOV ()                                      (compose-capability (GOV|U|SWP_ADMIN)))
    (defcap GOV|U|SWP_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UDC_DirectRawSwapInput:object{UtilitySwpV3.DirectRawSwapInput}
        (a:decimal b:[decimal] c:[decimal] d:[integer] e:integer f:integer g:[decimal])
        {"A"                : a
        ,"X"                : b
        ,"input-amounts"    : c
        ,"input-positions"  : d
        ,"output-position"  : e
        ,"output-precision" : f
        ,"weights"          : g}
    )
    (defun UDC_InverseRawSwapInput:object{UtilitySwpV3.InverseRawSwapInput}
        (a:decimal b:[decimal] c:decimal d:integer e:integer f:integer g:[decimal])
        {"A"                : a
        ,"X"                : b
        ,"output-amount"    : c
        ,"output-position"  : d
        ,"input-position"   : e
        ,"input-precision"  : f
        ,"weights"          : g}
    )
    (defun UDC_DirectSwapInputData:object{UtilitySwpV3.DirectSwapInputData}
        (a:[string] b:[decimal] c:string)
        {"input-ids"        : a
        ,"input-amounts"    : b
        ,"output-id"        : c}
    )
    (defun UDC_ReverseSwapInputData:object{UtilitySwpV3.ReverseSwapInputData}
        (a:string b:decimal c:string)
        {"output-id"        : a
        ,"output-amount"    : b
        ,"input-id"         : c}
    )
    (defun UDC_DirectTaxedSwapOutput:object{UtilitySwpV3.DirectTaxedSwapOutput}
        (a:[decimal] b:string c:decimal d:decimal e:decimal)
        {"lp-fuel"          : a
        ,"o-id"             : b
        ,"o-id-special"     : c
        ,"o-id-liquid"      : d
        ,"o-id-netto"       : e}
    )
    (defun UDC_InverseTaxedSwapOutput:object{UtilitySwpV3.InverseTaxedSwapOutput}
        (a:decimal b:decimal c:[decimal] d:string e:decimal)
        {"o-id-liquid"      : a
        ,"o-id-special"     : b
        ,"lp-fuel"          : c
        ,"i-id"             : d
        ,"i-id-brutto"      : e}
    )
    (defun UDC_SwapFeez:object{UtilitySwpV3.SwapFeez}
        (a:decimal b:decimal c:decimal)
        {"lp"               : a
        ,"special"          : b
        ,"boost"            : c}
    )
    (defun UDC_VirtualSwapEngine:object{UtilitySwpV3.VirtualSwapEngine}
        (a:[string] b:[integer] c:string d:[decimal] e:string f:[decimal] g:decimal h:[decimal] i:object{UtilitySwpV3.SwapFeez} j:[decimal] k:[decimal] l:[decimal] m:[object{UtilitySwpV3.DirectSwapInputData}])
        {"v-tokens"         : a
        ,"v-prec"           : b
        ,"account"          : c
        ,"account-supply"   : d
        ,"swpair"           : e
        ,"X"                : f
        ,"A"                : g
        ,"W"                : h
        ,"F"                : i
        ,"fuel"             : j
        ,"special"          : k
        ,"boost"            : l
        ,"swaps"            : m}
    )
    (defun UC_ComputeY 
        (drsi:object{UtilitySwpV3.DirectRawSwapInput})
        @doc "Computes <output-amount> of the Swap given the <input-amount>"
        (let
            (
                (A:decimal (at "A" drsi))
                (X:[decimal] (at "X" drsi))
                (input-amount:decimal (at 0 (at "input-amounts" drsi)))
                (ip:integer (at 0 (at "input-positions" drsi)))
                (op:integer (at "output-position" drsi))
                (o-prec:integer (at "output-precision" drsi))
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (prec:integer 24)
                (D:decimal (UC_ComputeD A X))
                (n:decimal (dec (length X)))
                (xo:decimal (at op X))
                (xi:decimal (at ip X))
                (xi-plus:decimal (+ xi input-amount))
                (X1:[decimal] (ref-U|LST::UC_ReplaceAt X ip xi-plus))
                (X2:[decimal] (ref-U|LST::UC_ReplaceAt X1 op -1.0))
                (X3:[decimal] (ref-U|LST::UC_RemoveItem X2 -1.0))
                (S-Prime:decimal (floor (fold (+) 0.0 X3) prec))
                (P-Prime:decimal (floor (fold (*) 1.0 X3) prec))
                (y0:decimal D)
                (output-lst:[decimal]
                    (fold
                        (lambda
                            (y-values:[decimal] idx:integer)
                            (let
                                (
                                    (prev-y:decimal (at idx y-values))
                                    (y-value:decimal (UC_YNext prev-y A D n S-Prime P-Prime))
                                )
                                (ref-U|LST::UC_AppL y-values y-value)
                            )
                        )
                        [y0]
                        (enumerate 0 11)
                    )
                )
            )
            (floor (- xo (ref-U|LST::UC_LE output-lst)) o-prec)
        )
    )
    (defun UCv_ComputeInverseY
        (irsi:object{UtilitySwpV3.InverseRawSwapInput})
        @doc "Computes the <input-amount> for the Swap given the <output-amount>"
        (let        
            (
                (A:decimal (at "A" irsi))
                (X:[decimal] (at "X" irsi))
                (output-amount:decimal (at "output-amount" irsi))
                (op:integer (at "output-position" irsi))
                (ip:integer (at "input-position" irsi))
                (i-prec:integer (at "input-precision" irsi))
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (prec:integer 24)
                (D:decimal (UC_ComputeD A X))
                (n:decimal (dec (length X)))
                (xo:decimal (at op X))
                (xi:decimal (at ip X))
                (domain-guard:bool
                    (enforce (< output-amount xo)
                        "UCv_ComputeInverseY: output-amount must be strictly less than the pool's current output-token reserve"))
                (xo-minus:decimal (- xo output-amount))
                (X1:[decimal] (ref-U|LST::UC_ReplaceAt X op xo-minus))
                (X2:[decimal] (ref-U|LST::UC_ReplaceAt X1 ip -1.0))
                (X3:[decimal] (ref-U|LST::UC_RemoveItem X2 -1.0))
                (S-Prime:decimal (floor (fold (+) 0.0 X3) prec))
                (P-Prime:decimal (floor (fold (*) 1.0 X3) prec))
                (y0:decimal (+ xi output-amount))
                (output-lst:[decimal]
                    (fold
                        (lambda
                            (y-values:[decimal] idx:integer)
                            (let
                                (
                                    (prev-y:decimal (at idx y-values))
                                    (y-value:decimal (UC_ZNext prev-y A D n S-Prime P-Prime))
                                )
                                (ref-U|LST::UC_AppL y-values y-value)
                            )
                        )
                        [y0]
                        (enumerate 0 11)
                    )
                )
            )
            (ceiling (- (ref-U|LST::UC_LE output-lst) xi) i-prec)
        )
    )
    (defun UC_YNext (Y:decimal A:decimal D:decimal n:decimal S-Prime:decimal P-Prime:decimal)
        @doc "Swapping 100B for y amount of C >> Equation in a stable swap pool: \
            \ How much C do you get from swapping 100B ? \
            \ D-of-[A B C] = D-of-[A (B + 100) (C - y)] \
            \ Function solves for Y iteratively, where Y = (C - y) [y  = swap value] \
            \ \
            \ <input> = 100 ; <output> = ?? \
            \ \
            \ S-Prime = A + (B + 100) without (C - ??) \
            \ P-Prime = A * (B + 100) without (C - ??) \
            \ \
            \ c = (D^(n+1))/(n^n * Pp * A * n^n) \
            \ b = Sp + (D/(A * n^n)) \
            \ Numerator = Y^2 + c \
            \ Denominator = 2*Y + b - D \
            \ YNext = Numerator / Denominator"
        (let
            (
                (prec:integer 24)
                (n1:decimal (+ 1.0 n))
                (ni:integer (round n))
                (nn:decimal (UC_IntPow n ni))
                (c:decimal (floor (/ (UC_IntPow D (+ ni 1)) (fold (*) 1.0 [nn P-Prime A nn])) prec))
                (b:decimal (floor (+ S-Prime (/ D (* A nn))) prec))
                (Ysq:decimal (* Y Y))
                (numerator:decimal (floor (+ Ysq c) prec))
                (denominator:decimal (floor (- (+ (* Y 2.0) b) D) prec))
            )
            (floor (/ numerator denominator) prec)
        )
    )
    (defun UC_ZNext (Y:decimal A:decimal D:decimal n:decimal S-Prime:decimal P-Prime:decimal)
        @doc "Swapping ??B for 100C  >> Equation in a stable swap pool: \
            \ How much B do you need to swap to get 100C ? \
            \ D-of-[A B C] = D-of-[A (B + y) (C - 100)] \
            \ Function solves for Y iteratively, where Y = (B + y) [y  = swap value] \
            \ \
            \ <input> = ?? ; <output> = 100 \
            \ \
            \ S-Prime = A + (C - 100) without (B + ??) \
            \ P-Prime = A * (C - 100) without (B + ??) \
            \ \
            \ c = (D^(n+1))/(n^n * Pp * A * n^n) \
            \ b = Sp + (D/(A * n^n)) \
            \ Numerator = Y^2 + c \
            \ Denominator = 2*Y + b - D \
            \ YNext = Numerator / Denominator"
        (UC_YNext Y A D n S-Prime P-Prime)
    )
    (defun UC_IntPow:decimal (base:decimal power:integer)
        @doc "Computes <base>^<power> for a non-negative INTEGER <power> via exact repeated multiplication. \
            \ C3 fix: Pact's native <^> silently drops to IEEE-754 double precision for decimal \
            \ exponentiation (confirmed empirically — a ~2550.0 base raised to a whole-number power via \
            \ <^> differs from the exact repeated-multiplication result by ~1e-2 in absolute terms), which \
            \ was the true source of the stable-pool round-trip rounding bias, not the floor/ceiling \
            \ placement. Use this instead of <^> everywhere the exponent is a whole number (token-count- \
            \ derived powers); genuinely fractional exponents (weighted-pool <x^weight>) still route \
            \ through native <^> and are NOT fixed by this helper."
        (fold (*) 1.0 (make-list power base))
    )
    (defun UC_ComputeD:decimal (A:decimal X:[decimal])
        @doc "Computes D Parameter given an amplifier <A> and a value of Pool Tokens \
        \ Uses <UC_DNext> for aproximation over 12 fixed iterations. \
        \ #24H fix: was 6 (docstring claimed 5, itself a doc/code mismatch) — measured \
        \ directly against a 255-iteration reference at 1000x reserve skew \
        \ (X=[500000,500,500], A=85, a legally reachable pool state): 6 iterations left \
        \ D off by 0.0078 absolute, while the same computation is already fully \
        \ converged (bit-identical to 255 iterations) by iteration 10. Pact has no \
        \ dynamic-length loop / early-exit-on-convergence construct (Turing-incomplete — \
        \ the iteration count must be a fixed number decided in advance, not runtime- \
        \ dependent), so the fix is a plain static bump, not an adaptive break: 12 \
        \ gives 2 iterations of margin past the measured convergence point, for a small, \
        \ fixed, uniform gas cost on every call regardless of pool state."
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (output-lst:[decimal]
                    (fold
                        (lambda
                            (d-values:[decimal] idx:integer)
                            (let
                                (
                                    (prev-d:decimal (at idx d-values))
                                    (d-value:decimal (UC_DNext prev-d A X))
                                )
                                (ref-U|LST::UC_AppL d-values d-value)
                            )
                        )
                        [(fold (+) 0.0 X)]
                        (enumerate 0 11)
                    )
                )
            )
            (ref-U|LST::UC_LE output-lst)
        )
    )
    (defun UC_DNext (D:decimal A:decimal X:[decimal])
        @doc "Computes Dnext: \
        \ n = (length X) \
        \ S=x1+x2+x3+... \
        \ P=x1*x2*x3*... \
        \ Dp = (D^(n+1))/(P*n^n) \
        \ Numerator = (A*n^n*S + Dp*n)*D \
        \ Denominator = (A*n^n-1)*D + (n+1)*Dp \
        \ DNext = Numerator / Denominator"
        (let
            (
                (prec:integer 24)
                (n:decimal (dec (length X)))
                (S:decimal (fold (+) 0.0 X))
                (P:decimal (floor (fold (*) 1.0 X) prec))
                (n1:decimal (+ 1.0 n))
                (nn:decimal (UC_IntPow n (length X)))
                (Dp:decimal (floor (/ (UC_IntPow D (+ (length X) 1)) (* nn P)) prec))
                (v1:decimal (floor (fold (*) 1.0 [A nn S]) prec))
                (v2:decimal (* Dp n))
                (v3:decimal (+ v1 v2))
                (numerator:decimal (floor (* v3 D) prec))
                (v4:decimal (- (* A nn) 1.0))
                (v5:decimal (* v4 D))
                (v6:decimal (floor (* n1 Dp) prec))
                (denominator:decimal (+ v5 v6))
            )
            (floor (/ numerator denominator) prec)
        )
    )
    (defun UC_ComputeWP
        (drsi:object{UtilitySwpV3.DirectRawSwapInput})
        @doc "Swapping 100A for y amount of C >> Equation in a weighted constant product pool: \
            \ How much C do you get for swapping 100A ? \
            \ xA^wA * xB^wB * xC^wC * xD^wD = (xA + 100)^wA * xB^wB * (xC - y)^wC * xD^wD \
            \ This functions solves for y"
        (let
            (
                (X:[decimal] (at "X" drsi))
                (input-amounts:[decimal] (at "input-amounts" drsi))
                (ip:[integer] (at "input-positions" drsi))
                (op:integer (at "output-position" drsi))
                (o-prec:integer (at "output-precision" drsi))
                (w:[decimal] (at "weights" drsi))
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (raised:[decimal] (zip (lambda (x:decimal y:decimal) (floor (^ x y) 24)) X w))
                (pool-product:decimal (floor (fold (*) 1.0 raised) 24))
                (added-supplies:[decimal] (UC_AddSupply X input-amounts ip))
                (rm-output:[decimal] (ref-U|LST::UC_RemoveItemAt added-supplies op))
                (rw:[decimal] (ref-U|LST::UC_RemoveItemAt w op))
                (rm-output-raised:[decimal] (zip (lambda (x:decimal y:decimal) (^ x y)) rm-output rw))
                (rm-output-raised-multiplied:decimal (floor (fold (*) 1.0 rm-output-raised) 24))
                (ow:decimal (at op w))
                (inverse-ow:decimal (floor (/ 1.0 ow) 24))
                (output-missing-term-raised:decimal (floor (/ pool-product rm-output-raised-multiplied) 24))
                (output-missing-term:decimal (floor (^ output-missing-term-raised inverse-ow) 24))
            )
            (floor (- (at op X) output-missing-term) o-prec)
        )
    )
    (defun UC_ComputeInverseWP
        (irsi:object{UtilitySwpV3.InverseRawSwapInput})
        @doc "Swapping ??A for 100C >> Equation in a weighted constant product pool: \
            \ How much A do you need to swap to get 100C ?  \
            \ xA^wA * xB^wB * xC^wC * xD^wD = (xA + y)^wA * xB^wB * (xC - 100)^wC * xD^wD \
            \ This functions solves for y"
        (let
            (
                (X:[decimal] (at "X" irsi))
                (output-amount:decimal (at "output-amount" irsi))
                (op:integer (at "output-position" irsi))
                (ip:integer (at "input-position" irsi))
                (i-prec:integer (at "input-precision" irsi))
                (w:[decimal] (at "weights" irsi))
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (raised:[decimal] (zip (lambda (x:decimal y:decimal) (floor (^ x y) 24)) X w))
                (pool-product:decimal (floor (fold (*) 1.0 raised) 24))
                (removed-supplies:[decimal] (UC_RemoveSupply X output-amount op))
                (rm-input:[decimal] (ref-U|LST::UC_RemoveItemAt removed-supplies ip))
                (rw:[decimal] (ref-U|LST::UC_RemoveItemAt w ip))
                (rm-input-raised:[decimal] (zip (lambda (x:decimal y:decimal) (^ x y)) rm-input rw))
                (rm-input-raised-multiplied:decimal (floor (fold (*) 1.0 rm-input-raised) 24))
                (iw:decimal (at ip w))
                (inverse-iw:decimal (floor (/ 1.0 iw) 24))
                (input-missing-term-raised:decimal (floor (/ pool-product rm-input-raised-multiplied) 24))
                (input-missing-term:decimal (floor (^ input-missing-term-raised inverse-iw) 24))
            )
            (ceiling (- input-missing-term (at ip X)) i-prec)
        )
    )
    (defun UC_ComputeEP:decimal 
        (drsi:object{UtilitySwpV3.DirectRawSwapInput})
        @doc "Swapping 100A for y amount of C >> Equation in an equal weight constant product pool: \
            \ xA * xB * xC * xD = (xA + 100) * xB * (xC - y) * xD \
            \ This Functions solves for y"
        (let
            (
                (X:[decimal] (at "X" drsi))
                (input-amounts:[decimal] (at "input-amounts" drsi))
                (ip:[integer] (at "input-positions" drsi))
                (op:integer (at "output-position" drsi))
                (o-prec:integer (at "output-precision" drsi))
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (pool-product:decimal (floor (fold (*) 1.0 X) 24))
                (added-supplies:[decimal] (UC_AddSupply X input-amounts ip))
                (rm-output:[decimal] (ref-U|LST::UC_RemoveItemAt added-supplies op))
                (rm-output-multiplied:decimal (floor (fold (*) 1.0 rm-output) 24))
                (output-missing-term:decimal (floor (/ pool-product rm-output-multiplied) 24))
            )
            (floor (- (at op X) output-missing-term) o-prec)
        )
    )
    (defun UC_ComputeInverseEP:decimal
        (irsi:object{UtilitySwpV3.InverseRawSwapInput})
        @doc "How Much A is needed to get 100C >> Equation in an equal weight constant product pool: \
            \ xA * xB * xC * xD = (xA + y) * xB * (xC - 100) * xD \
            \ This function solves for Y"
        (let
            (
                (X:[decimal] (at "X" irsi))
                (output-amount:decimal (at "output-amount" irsi))
                (op:integer (at "output-position" irsi))
                (ip:integer (at "input-position" irsi))
                (i-prec:integer (at "input-precision" irsi))
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (pool-product:decimal (floor (fold (*) 1.0 X) 24))
                (removed-supplies:[decimal] (UC_RemoveSupply X output-amount op))
                (rm-input:[decimal] (ref-U|LST::UC_RemoveItemAt removed-supplies ip))
                (rm-input-multiplied:decimal (floor (fold (*) 1.0 rm-input) 24))
                (input-missing-term:decimal (floor (/ pool-product rm-input-multiplied) 24))
            )
            (ceiling (- input-missing-term (at ip X)) i-prec)
        )
    )
    (defun UC_BalancedLiquidity:[decimal] (ia:decimal ip:integer i-prec X:[decimal] Xp:[integer])
        @doc "Computes Balanced Liquidity Amounts from input sources"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (ratio:decimal (floor (/ ia (at ip X)) i-prec))
                (output:[decimal]
                    (fold
                        (lambda
                            (acc:[decimal] idx:integer)
                            (ref-U|LST::UC_AppL
                                acc
                                (if (= idx ip)
                                    ia
                                    (floor (* ratio (at idx X)) (at idx Xp))
                                )
                            )
                        )
                        []
                        (enumerate 0 (- (length X) 1))
                    )
                )
            )
            output
        )
    )
    (defun UC_LP:decimal (input-amounts:[decimal] pts:[decimal] lps:decimal lpp:integer)
        @doc "Computes the amount of LP that would result from <input-amounts> of tokens added to the pool, when \
            \ the pools has <pts> token supply, and the lp amounts is <lps> and the lp token has <lpp> precision \
            \ Must only be used when <input-amounts> are balanced, otherwise LP computation results in an inccorect value"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (nz:[decimal] (ref-U|LST::UC_RemoveItem input-amounts 0.0))
                (fnz:decimal (at 0 nz))
                (fnzp:integer (at 0 (ref-U|LST::UC_Search input-amounts fnz)))
            )
            (floor (* (/ (at fnzp input-amounts) (at fnzp pts)) lps) lpp)
        )
    )
    (defun UC_LpID:[string] (token-names:[string] token-tickers:[string] weights:[decimal] amp:decimal)
        @doc "Creates a LP Id from input sources. \
            \ #40L fix: dropped the cross-module UEV_UniformList length-parity enforce \
            \ that used to live here — a UC_* purity violation (UC_* may not enforce, \
            \ even transitively via another module's UEV_*). Confirmed dead defense, \
            \ not load-bearing: the only real caller (SWP::URC_LpComposer) builds both \
            \ <token-names> and <token-tickers> from the exact same source list via the \
            \ exact same enumerate range, so they can never actually differ in length. \
            \ Residual, not pursued: UC_LpID is declared on the public UtilitySwpV2 \
            \ interface, so a hypothetical future caller passing mismatched-length \
            \ lists would hit a plain out-of-bounds crash inside the folds below \
            \ instead of a clean enforce message — same class of residual risk as M1's \
            \ own write-up, not a live path today."
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (prefix:string (UC_Prefix weights amp))
                (l1:integer (length token-names))
                (minus:string "-")
                (caron:string "^")
            )
            (let
                (
                    (lp-name-elements:[string]
                        (fold
                            (lambda
                                (acc:[string] idx:integer)
                                (if (!= idx (- l1 1))
                                    (ref-U|LST::UC_AppL acc (+ (at idx token-names) caron))
                                    (ref-U|LST::UC_AppL acc (at idx token-names))
                                )
                            )
                            []
                            (enumerate 0 (- l1 1))
                        )
                    )
                    (lp-ticker-elements:[string]
                        (fold
                            (lambda
                                (acc:[string] idx:integer)
                                (if (!= idx (- l1 1))
                                    (ref-U|LST::UC_AppL acc (+ (at idx token-tickers) minus))
                                    (ref-U|LST::UC_AppL acc (at idx token-tickers))
                                )
                            )
                            []
                            (enumerate 0 (- l1 1))
                        )
                    )
                    (lp-name:string (concat [prefix BAR (concat lp-name-elements)]))
                    (lp-ticker:string (concat [prefix BAR (concat lp-ticker-elements) BAR "LP"]))
                )
                [lp-name lp-ticker]
            )
        )
    )
    (defun UC_AddSupply:[decimal] (X:[decimal] input-amounts:[decimal] ip:[integer])
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (fold
                (lambda
                    (acc:[decimal] idx:integer)
                    (ref-U|LST::UC_AppL
                        acc
                        (+
                            (if (contains idx ip)
                                (at (at 0 (ref-U|LST::UC_Search ip idx)) input-amounts)
                                0.0
                            )
                            (at idx X)
                        )
                    )
                )
                []
                (enumerate 0 (- (length X) 1))
            )
        )
    )
    (defun UC_RemoveSupply:[decimal] (X:[decimal] output-amount:decimal op:integer)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (fold
                (lambda
                    (acc:[decimal] idx:integer)
                    (ref-U|LST::UC_AppL
                        acc
                        (-
                            (at idx X)
                            (if (= idx op)
                                output-amount
                                0.0
                            )
                        )
                    )
                )
                []
                (enumerate 0 (- (length X) 1))
            )
        )
    )
    (defun UC_PoolID:string (token-ids:[string] weights:[decimal] amp:decimal)
        @doc "Creates a Swap Pool Id from input sources"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (prefix:string (UC_Prefix weights amp))
                (swpair-elements:[string]
                    (fold
                        (lambda
                            (acc:[string] idx:integer)
                            (if (!= idx (- (length token-ids) 1))
                                (ref-U|LST::UC_AppL acc (+ (at idx token-ids) BAR))
                                (ref-U|LST::UC_AppL acc (at idx token-ids))
                            )
                        )
                        []
                        (enumerate 0 (- (length token-ids) 1))
                    )
                )
            )
            (concat [prefix BAR (concat swpair-elements)])
        )
    )
    (defun UC_Prefix:string (weights:[decimal] amp:decimal)
        (let
            (
                (ws:decimal (fold (+) 0.0 weights))
            )
            (if (= amp -1.0)
                (if (= ws 1.0)
                    "W"
                    "P"
                )
                "S"
            )
        )
    )
    (defun UC_AreOnPools:[bool] (id1:string id2:string swpairs:[string])
        (if (= 0 (length swpairs))
            []
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                )
                (fold
                    (lambda
                        (acc:[bool] idx:integer)
                        (ref-U|LST::UC_AppL
                            acc
                            (let*
                                (
                                    (pool-tokens:[string] (UC_TokensFromSwpairString (at idx swpairs)))
                                    (iz-id1:bool (contains id1 pool-tokens))
                                    (iz-id2:bool (contains id2 pool-tokens))
                                )
                                (and iz-id1 iz-id2)
                            )
                        )
                    )
                    []
                    (enumerate 0 (- (length swpairs) 1))
                )
            )
        )
    )
    (defun UC_FilterOne:[string] (swpairs:[string] id:string)
        (let*
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (l1:[bool] (UC_IzOnPools id swpairs))
                (l2:[string] (zip (lambda (s:string b:bool) (if b s BAR)) swpairs l1))
                (l3:[string] (ref-U|LST::UC_RemoveItem l2 BAR))
            )
            l3
        )
    )
    (defun UC_FilterTwo:[string] (swpairs:[string] id1:string id2:string)
        (let*
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (l1:[bool] (UC_AreOnPools id1 id2 swpairs))
                (l2:[string] (zip (lambda (s:string b:bool) (if b s BAR)) swpairs l1))
                (l3:[string] (ref-U|LST::UC_RemoveItem l2 BAR))
            )
            l3
        )
    )
    (defun UC_IzOnPool:bool (id:string swpair:string)
        (contains id (UC_TokensFromSwpairString swpair))
    )
    (defun UC_IzOnPools:[bool] (id:string swpairs:[string])
        (if (= 0 (length swpairs))
            []
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                )
                (fold
                    (lambda
                        (acc:[bool] idx:integer)
                        (ref-U|LST::UC_AppL
                            acc
                            (UC_IzOnPool id (at idx swpairs))
                        )
                    )
                    []
                    (enumerate 0 (- (length swpairs) 1))
                )
            )
        )
    )
    (defun UC_MakeGraphNodes:[string] (input-id:string output-id:string swpairs:[string])
        @doc "Builds the BFS node set as every token appearing across the FULL \
            \ passed-down <swpairs> list (the caller is expected to already have \
            \ narrowed <swpairs> to whatever universe should be routable, e.g. \
            \ active-only via <SWP::URC_ActiveSwpairs> — see <SWPI::URC_Hopper>). \
            \ \
            \ #13C fix: previously this only kept swpairs directly touching \
            \ <input-id> or <output-id> (<=1 hop from either end), while \
            \ <SWPT::URC_TokenNeighbours> (post-#21H: reads SWPT|Graph directly) \
            \ read the FULL unrestricted set for each node's links — a node envelope \
            \ narrower than the live edge-set, so BFS could expand into a token \
            \ with no <GraphNode> entry and corrupt/lose the chain. Building nodes \
            \ from the full <swpairs> list makes the envelope equal to the \
            \ edge-set by construction, so that mismatch is now structurally \
            \ impossible. <input-id>/<output-id> stay in the signature (unused) so \
            \ this remains a zero-interface-change fix. \
            \ \
            \ Uses p2-p7 s2-s7 Swpair Information Data via passed down <swpairs>"
        (let*
            (
                (non-distinct-nodes-array:[[string]] (UC_PoolTokensFromPairs swpairs))
                (non-distinct-nodes:[string] (fold (+) [] non-distinct-nodes-array))
            )
            (distinct non-distinct-nodes)
        )
    )
    (defun UC_PoolTokensFromPairs:[[string]] (swpairs:[string])
        (if (= 0 (length swpairs))
            []
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                )
                (fold
                    (lambda
                        (acc:[[string]] idx:integer)
                        (ref-U|LST::UC_AppL
                            acc
                            (UC_TokensFromSwpairString (at idx swpairs))
                        )
                    )
                    []
                    (enumerate 0 (- (length swpairs) 1))
                )
            )
        )
    )
    (defun UC_SpecialFeeOutputs:[decimal] (sftp:[decimal] input-amount:decimal output-precision:integer)
        (if (= (length sftp) 1)
            [input-amount]
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (sftp-sum:decimal (fold (+) 0.0 sftp))
                    (sftp-wl:[decimal] (drop -1 sftp))
                    (ipl:[decimal]
                        (fold
                            (lambda
                                (acc:[decimal] idx:integer)
                                (ref-U|LST::UC_AppL
                                    acc
                                    (floor (* (/ (at idx sftp-wl) sftp-sum) input-amount) output-precision)
                                )
                            )
                            []
                            (enumerate 0 (- (length sftp-wl) 1))
                        )
                    )
                    (ipl-sum:decimal (fold (+) 0.0 ipl))
                    (last:decimal (- input-amount ipl-sum))
                )
                (ref-U|LST::UC_AppL ipl last)
            )
        )
    )
    (defun UC_TokensFromSwpairString:[string] (swpair:string)
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (bar:string (ref-U|CT::CT_BAR))
            )
            (drop 1 (ref-U|LST::UC_SplitString bar swpair))
        )
    )
    (defun UC_UniqueTokens:[string] (swpairs:[string])
        (distinct (fold (+) [] (UC_PoolTokensFromPairs swpairs)))
    )
    (defun UC_MakeLiquidityList (swpair:string ptp:integer amount:decimal)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (how-many-pts:integer (length (UC_TokensFromSwpairString swpair)))
                (zeroes:[decimal] (make-list how-many-pts 0.0))
            )
            (ref-U|LST::UC_ReplaceAt zeroes ptp amount)
        )
    )
    (defun UC_PoolType:string (swpair:string)
        (take 1 swpair)
    )
)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/13_U_BFS.pact ==============
(interface BreadthFirstSearchV2
    @doc "Interface exposing a Breadth-First-Search Implementation on Pact \
    \ Used in the SWP Modules to compute Paths between SWPair Tokens."
    (defschema GraphNode
        node:string
        links:[string]
    )
    (defschema BFS
        visited:[string]
        que:[object{QE}]
        chains:[[string]]
    )
    (defschema QE
        node:string
        chain:[string]
    )
    (defun UC_BFS:object{BFS} (graph:[object{GraphNode}] in:string))
    (defun UC_BFSTargeted:object{BFS} (graph:[object{GraphNode}] in:string target:string))
)
(module U|BFS GOV
    @doc "Breadth-first-search library over token graphs (implements BreadthFirstSearchV2), \
        \ used by the SWP modules to find swap paths between pool tokens. UC_BFS folds over \
        \ a graph-node list from a start node, building a BFS object (visited set, queue, \
        \ discovered chains); UC_BFSTargeted adds early-exit once a target node is reached. \
        \ Backed by internal queue/chain constructors and node-lookup/filter helpers."
    (implements BreadthFirstSearchV2)
    (defcap GOV ()                                      (compose-capability (GOV|U|BFS_ADMIN)))
    (defcap GOV|U|BFS_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    (defconst BAR (CT_Bar))
    (defconst EQE
        [
            {
                "node":     BAR,
                "chain":    [BAR]
            }
        ]
    )
    (defconst EBFS
        {
            "visited":  [BAR],
            "que":      EQE,
            "chains":   [[BAR]]
        }
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UDCx_ExtendChain:object{BreadthFirstSearchV2.QE} (input:object{BreadthFirstSearchV2.QE} element:string)
        @doc "Extends a Que Element with a new element"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            {
                "node": element,
                "chain": (ref-U|LST::UC_AppL (at "chain" input) element)
            }
        )
    )
    (defun UDCx_AddVisited:object{BreadthFirstSearchV2.BFS} (input:object{BreadthFirstSearchV2.BFS} visited:[string])
        {
            "visited":  (UCx_ExStrLst (at "visited" input) visited),
            "que":      (at "que" input),
            "chains":   (at "chains" input)
        }
    )
    (defun UDCx_AddToQue:object{BreadthFirstSearchV2.BFS} (input:object{BreadthFirstSearchV2.BFS} que:[object{BreadthFirstSearchV2.QE}])
        {
            "visited":  (at "visited" input),
            "que":      (UCx_ExQeLst (at "que" input) que),
            "chains":   (at "chains" input)
        }
    )
    (defun UDCx_RmFromQue:object{BreadthFirstSearchV2.BFS} (input:object{BreadthFirstSearchV2.BFS})
        {
            "visited":  (at "visited" input),
            "que":      (UCx_RmFirstQeList (at "que" input)),
            "chains":   (at "chains" input)
        }
    )
    (defun UDCx_AddChains:object{BreadthFirstSearchV2.BFS} (input:object{BreadthFirstSearchV2.BFS} chains-to-add:[[string]])
        {
            "visited":  (at "visited" input),
            "que":      (at "que" input),
            "chains":   (UCx_ExStrArrLst (at "chains" input) chains-to-add)
        }
    )
    (defun UC_BFS:object{BreadthFirstSearchV2.BFS} (graph:[object{BreadthFirstSearchV2.GraphNode}] in:string)
        @doc "Implementation of the Breadth First Search Method, outputing a BFS Object, \
        \ which ultimately contains all chains, starting from a specific <in> node"
        (fold
            (lambda
                (acc:object{BreadthFirstSearchV2.BFS} idx:integer)
                (if (= idx 0)
                    (let
                        (
                            (links:[string] (UCx_GraphNodeLinks graph in))
                        )
                        (if (!= links [BAR])
                            (let
                                (
                                    (primal-que:[object{BreadthFirstSearchV2.QE}] (UCx_PrimalQE links in))
                                    (chains-to-add:[[string]] (UCx_GetChains primal-que))
                                    (acc1-visited:object{BreadthFirstSearchV2.BFS} (UDCx_AddVisited acc (+ [in] links)))
                                    (acc2-que:object{BreadthFirstSearchV2.BFS} (UDCx_AddToQue acc1-visited primal-que))
                                    (acc3-chains:object{BreadthFirstSearchV2.BFS} (UDCx_AddChains acc2-que chains-to-add))
                                )
                                acc3-chains
                            )
                            EBFS
                        )
                    )
                    (if (!= acc EBFS)
                        (let
                            (
                                (first-qe:object{BreadthFirstSearchV2.QE} (at 0 (at "que" acc)))
                                (first-qe-node:string (at "node" first-qe))
                            )
                            (if (!= first-qe-node BAR)
                                (let
                                    (
                                        (ref-U|LST:module{StringProcessorV2} U|LST)
                                        (first-qe-node-links:[string] (UCx_GraphNodeLinks graph first-qe-node))
                                        (visited:[string] (at "visited" acc))
                                        (not-visited:[string] (UCx_FilterVisited visited first-qe-node-links))
                                        (lnv:integer (length not-visited))
                                        (acc0-rm:object{BreadthFirstSearchV2.BFS} (UDCx_RmFromQue acc))
                                        (new-que:[object{BreadthFirstSearchV2.QE}]
                                            (if (= lnv 0)
                                                EQE
                                                (fold
                                                    (lambda
                                                        (acc:[object{BreadthFirstSearchV2.QE}] idx2:integer)
                                                        (ref-U|LST::UC_AppL
                                                            acc
                                                            (UDCx_ExtendChain first-qe (at idx2 not-visited))
                                                        )
                                                    )
                                                    []
                                                    (enumerate 0 (- (length not-visited) 1))
                                                )
                                            )
                                        )
                                        (chains-to-add:[[string]] (UCx_GetChains new-que))
                                        (acc1-visited:object{BreadthFirstSearchV2.BFS} (UDCx_AddVisited acc0-rm not-visited))
                                        (acc2-que:object{BreadthFirstSearchV2.BFS}
                                            (if (!= chains-to-add [[BAR]])
                                                (UDCx_AddToQue acc1-visited new-que)
                                                acc1-visited
                                            )
                                        )
                                        (acc3-chains:object{BreadthFirstSearchV2.BFS}
                                            (if (!= chains-to-add [[BAR]])
                                                (UDCx_AddChains acc2-que chains-to-add)
                                                acc2-que
                                            )
                                        )
                                    )
                                    acc3-chains
                                )
                                acc
                            )
                        )
                        EBFS
                    )
                )
            )
            EBFS
            (enumerate 0 (- (length graph) 1))
        )
    )
    (defun UC_BFSTargeted:object{BreadthFirstSearchV2.BFS} (graph:[object{BreadthFirstSearchV2.GraphNode}] in:string target:string)
        @doc "#65hL: <UC_BFS>, with one addition — once <target> has been reached \
            \ (added to <visited>), every remaining fold iteration becomes a cheap \
            \ no-op instead of doing real BFS-expansion work, mirroring exactly how \
            \ this same fold ALREADY short-circuits once the queue naturally empties \
            \ (the <first-qe-node == BAR> branch below) — this just makes that same \
            \ short-circuit trigger EARLIER, the moment the caller's actual target is \
            \ found, instead of only once the full reachable set has been exhausted. \
            \ <UC_BFS> itself is unchanged — this is additive, for callers \
            \ (SWPT::URC_ComputeGraphPath and its FromRaw/FromGraph siblings) that \
            \ only ever want ONE specific target's shortest chain, not chains to \
            \ every reachable node — <UC_BFS>'s own callers (and any future one) keep \
            \ getting the full all-chains result, unaffected. \
            \ Correctness: BFS visits nodes in strictly non-decreasing distance order, \
            \ so a node's shortest chain is fixed the FIRST time it's visited — \
            \ skipping further work after <target> is already visited never changes \
            \ what its own chain entry says, only stops recording chains for nodes \
            \ that would have been discarded by the caller's own post-filter anyway. \
            \ Gas shape: the fold itself still always runs exactly <length graph> \
            \ times (Pact's fold has no native early-return) — the win is in how many \
            \ of those iterations do REAL (expensive, O(V) neighbor-lookup) work \
            \ before the cheap no-op path takes over, which is proportional to how \
            \ many BFS rounds it takes to reach <target> — the closer the target, \
            \ the fewer real iterations run, not a reduction in total iteration count."
        (fold
            (lambda
                (acc:object{BreadthFirstSearchV2.BFS} idx:integer)
                (if (= idx 0)
                    (let
                        (
                            (links:[string] (UCx_GraphNodeLinks graph in))
                        )
                        (if (!= links [BAR])
                            (let
                                (
                                    (primal-que:[object{BreadthFirstSearchV2.QE}] (UCx_PrimalQE links in))
                                    (chains-to-add:[[string]] (UCx_GetChains primal-que))
                                    (acc1-visited:object{BreadthFirstSearchV2.BFS} (UDCx_AddVisited acc (+ [in] links)))
                                    (acc2-que:object{BreadthFirstSearchV2.BFS} (UDCx_AddToQue acc1-visited primal-que))
                                    (acc3-chains:object{BreadthFirstSearchV2.BFS} (UDCx_AddChains acc2-que chains-to-add))
                                )
                                acc3-chains
                            )
                            EBFS
                        )
                    )
                    (if (contains target (at "visited" acc))
                        acc
                        (if (!= acc EBFS)
                            (let
                                (
                                    (first-qe:object{BreadthFirstSearchV2.QE} (at 0 (at "que" acc)))
                                    (first-qe-node:string (at "node" first-qe))
                                )
                                (if (!= first-qe-node BAR)
                                    (let
                                        (
                                            (ref-U|LST:module{StringProcessorV2} U|LST)
                                            (first-qe-node-links:[string] (UCx_GraphNodeLinks graph first-qe-node))
                                            (visited:[string] (at "visited" acc))
                                            (not-visited:[string] (UCx_FilterVisited visited first-qe-node-links))
                                            (lnv:integer (length not-visited))
                                            (acc0-rm:object{BreadthFirstSearchV2.BFS} (UDCx_RmFromQue acc))
                                            (new-que:[object{BreadthFirstSearchV2.QE}]
                                                (if (= lnv 0)
                                                    EQE
                                                    (fold
                                                        (lambda
                                                            (acc:[object{BreadthFirstSearchV2.QE}] idx2:integer)
                                                            (ref-U|LST::UC_AppL
                                                                acc
                                                                (UDCx_ExtendChain first-qe (at idx2 not-visited))
                                                            )
                                                        )
                                                        []
                                                        (enumerate 0 (- (length not-visited) 1))
                                                    )
                                                )
                                            )
                                            (chains-to-add:[[string]] (UCx_GetChains new-que))
                                            (acc1-visited:object{BreadthFirstSearchV2.BFS} (UDCx_AddVisited acc0-rm not-visited))
                                            (acc2-que:object{BreadthFirstSearchV2.BFS}
                                                (if (!= chains-to-add [[BAR]])
                                                    (UDCx_AddToQue acc1-visited new-que)
                                                    acc1-visited
                                                )
                                            )
                                            (acc3-chains:object{BreadthFirstSearchV2.BFS}
                                                (if (!= chains-to-add [[BAR]])
                                                    (UDCx_AddChains acc2-que chains-to-add)
                                                    acc2-que
                                                )
                                            )
                                        )
                                        acc3-chains
                                    )
                                    acc
                                )
                            )
                            EBFS
                        )
                    )
                )
            )
            EBFS
            (enumerate 0 (- (length graph) 1))
        )
    )
    (defun UCx_GraphNodeLinks:[string] (graph:[object{BreadthFirstSearchV2.GraphNode}] node:string)
        @doc "Scans a Graph for a Node, outputing its links. \
            \ #38M/M4 fix: single-pass <filter> directly over <graph>, matching by \
            \ the \"node\" field, replacing the old rebuild-the-whole-name-list \
            \ (UCx_GraphNodes) + linear search (UC_Search) + re-index-by-position \
            \ chain — that old path did two full O(V) passes plus a reindex per \
            \ call; this does one. Same O(V) cost per lookup either way (Pact has \
            \ no O(1) hash-index over a plain list argument, so a full BFS \
            \ traversal stays O(V^2) overall), but roughly halves the constant \
            \ factor, measured live (see ROUND-02-FIXES.md Fix #24). Tie-break \
            \ preserved exactly: first matching entry by original <graph> order, \
            \ same as the old UC_Search-based lookup. <filter> is empty-list-safe \
            \ by construction, so the #37M/M3-style length guard isn't needed \
            \ here. UCx_GraphNodes (its only caller) removed as dead code."
        (let
            (
                (matches:[object{BreadthFirstSearchV2.GraphNode}]
                    (filter
                        (lambda (gn:object{BreadthFirstSearchV2.GraphNode}) (= (at "node" gn) node))
                        graph
                    )
                )
            )
            (if (= 0 (length matches))
                [BAR]
                (at "links" (at 0 matches))
            )
        )
    )
    (defun UCx_PrimalQE:[object{BreadthFirstSearchV2.QE}] (links:[string] node:string)
        @doc "Computes the Primal Que Elements in a BFS Object, which is the first Que Element that is created"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (fold
                (lambda
                    (acc:[object{BreadthFirstSearchV2.QE}] idx:integer)
                    (ref-U|LST::UC_AppL
                        acc
                        {
                            "node":     (at idx links),
                            "chain":    [node, (at idx links)]
                        }
                    )
                )
                []
                (enumerate 0 (- (length links) 1))
            )
        )
    )
    (defun UCx_GetChains:[[string]] (input:[object{BreadthFirstSearchV2.QE}])
        @doc "Extracts a list of chains from a list of Que Objects"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (fold
                (lambda
                    (acc:[[string]] idx:integer)
                    (ref-U|LST::UC_AppL
                        acc
                        (at "chain" (at idx input))
                    )
                )
                []
                (enumerate 0 (- (length input) 1))
            )
        )
    )
    (defun UCx_FilterVisited:[string] (visited:[string] new-nodes:[string])
        @doc "Filters a list of new-nodes by a list of visited nodes"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (fold
                (lambda
                    (acc:[string] idx:integer)
                    (let
                        (
                            (elem:string (at idx new-nodes))
                            (iz-visited:bool (contains elem visited))
                        )
                        (if iz-visited
                            (ref-U|LST::UC_RemoveItem acc elem)
                            acc
                        )
                    )
                )
                new-nodes
                (enumerate 0 (- (length new-nodes) 1))
            )
        )
    )
    (defun UCx_ExStrLst:[string] (to-extend:[string] elements:[string])
        (if (= [BAR] to-extend)
            elements
            (+ to-extend elements)
        )
    )
    (defun UCx_ExQeLst:[object{BreadthFirstSearchV2.QE}] (input:[object{BreadthFirstSearchV2.QE}] que-element:[object{BreadthFirstSearchV2.QE}])
        (if (and (= (at 0 EQE) (at 0 input)) (= (length input) 1))
            que-element
            (+ input que-element)
        )
    )
    (defun UCx_RmFirstQeList:[object{BreadthFirstSearchV2.QE}] (input:[object{BreadthFirstSearchV2.QE}])
        (if (> (length input) 1)
            (drop 1 input)
            EQE
        )
    )
    (defun UCx_ExStrArrLst:[[string]] (to-extend:[[string]] elements:[[string]])
        (if (= [[BAR]] to-extend)
            elements
            (+ to-extend elements)
        )
    )
)

