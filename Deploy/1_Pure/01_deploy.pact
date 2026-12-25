;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 1 of 19
;; This is STEP 1 of 20 in the full sequence (see Deploy/MANIFEST.md).
;; NOTHING precedes it.
;; 20 source file(s), 398,646 gas measured in the REPL gas model, 328,187 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   0_Stoa/unity/0_Interfaces/04_StoaPolicyV1.pact
;;   0_Stoa/unity/0_Interfaces/05_StoaAccountReaderV1.pact
;;   0_Stoa/unity/0_Interfaces/01_UnityMakerV2.pact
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
;;   1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact
;;
;; TOTAL: 6 interface(s), 15 module(s), 19 table(s)
;; What it DEPLOYS, in load order:
;;   -- 0_Stoa/unity/0_Interfaces/04_StoaPolicyV1.pact
;;      interface  StoaPolicyV1
;;   -- 0_Stoa/unity/0_Interfaces/05_StoaAccountReaderV1.pact
;;      interface  StoaAccountReaderV1
;;   -- 0_Stoa/unity/0_Interfaces/01_UnityMakerV2.pact
;;      interface  UnityMakerV2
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
;;      table      UNITY|FreeMove
;;      table      UNITY|CriticalIMP
;;      table      UNITY|FeeTally
;;      table      UVV|Vault
;;      table      UVV|VaultUser
;;      table      UVV|Epoch
;;      table      UVV|Dalos
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/01_U_CT.pact
;;      module     U|CT
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/02_U_G.pact
;;      module     U|G
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/03_U_ST.pact
;;      module     U|ST
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/04_U_RS.pact
;;      module     U|RS
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/05_U_LST.pact
;;      module     U|LST
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/06_U_INT.pact
;;      module     U|INT
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/07_U_DEC.pact
;;      module     U|DEC
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/08_U_DALOS.pact
;;      module     U|DALOS
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/09_U_ATS.pact
;;      module     U|ATS
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/10_U_DPTF.pact
;;      module     U|DPTF
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/11_U_VST.pact
;;      module     U|VST
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/12_U_SWP.pact
;;      module     U|SWP
;;   -- 1_SOVEREIGN/STAGE_01/1_Utilities/13_U_BFS.pact
;;      module     U|BFS
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact
;;      interface  OuronetDalosV5
;;      module     DALOS
;;      table      P|T
;;      table      P|MT
;;      table      DALOS|PropertiesTable
;;      table      DALOS|GasManagementTable
;;      table      DALOS|PricesTable
;;      table      DALOS|AccountTable
;;      table      DALOS|KadenaLedger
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

;; ===== 0_Stoa/unity/0_Interfaces/01_UnityMakerV2.pact ==============
(namespace "stoa-ns")
(interface UnityMakerV2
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
    (defun XE_MintBlock:string (miner:string miner-guard:guard stoa-height:integer)
        @doc "Pay out ONE Stoa block's entire Unity emission. The single call `coin.coinbase` \
            \ makes, and the only one it should ever make. \
            \ \
            \ ONE CALL, NOT THREE, AND THE REASON IS TOTALITY. The coinbase has no error \
            \ tolerance whatsoever: if it aborts, the chain stops producing blocks, and because \
            \ a transaction needs a block the repair cannot then be submitted AT ALL. StoaChain \
            \ has already lost ~16h to exactly that. Every decision this payout needs -- which \
            \ height, which chain, which of the three shares are non-zero, whether the vault has \
            \ a denominator -- therefore lives in UNITY, where it can be fixed by upgrading ONE \
            \ module in ONE namespace without `coin` being touched and without a block being \
            \ missed. Put those decisions in `coin` and a mistake in any of them is unfixable at \
            \ the moment it matters. \
            \ \
            \ IT MUST BE TOTAL AND IT MUST RETURN. Before Stoa height 1,000,001 every share is \
            \ zero and this returns a string saying so -- it does NOT `enforce`, because a no-op \
            \ that aborts is not a no-op. `coin` may therefore start calling it on EVERY block \
            \ from the day it ships, which is the point: the cross-module path, the IMC guard and \
            \ the modref binding all go live at a moment somebody CHOSE and run a quarter of a \
            \ million times before a single Unity is minted. Gate it in `coin` instead and the \
            \ path is first exercised at block 1,000,000, unattended. \
            \ \
            \ WHO GETS WHAT. `URC_Emissions` is the authority and is asked once: \
            \ \
            \   every chain     <chain-emission>       -> <miner> \
            \   HOME CHAIN only <stake-emission>       -> the Vesta Vault, minted AND injected \
            \   HOME CHAIN only <foundation-emission>  -> the foundation \
            \ \
            \ The stake and foundation shares are whole-block figures, not per-chain ones, so \
            \ minting them on every chain would multiply them by the chain count. They are \
            \ confined to the home chain -- which is also where the vault is, so no escrow hop \
            \ is involved. \
            \ \
            \ MINTED AND INJECTED AS ONE ACT, never minted alone. Crediting the vault's account \
            \ without telling the vault's books makes the Unity real and unclaimable; telling \
            \ the books without crediting the account makes the claims real and unbacked. \
            \ `URH_UnitySupplyAudit` is the check and it has caught the second one before. \
            \ \
            \ GATED ON THE CRITICAL INTER-MODULE CHAIN, satisfied from the CALL STACK rather \
            \ than a signature, because a coinbase has no signer. The caller's module must hold \
            \ a capability guard registered with `P|A_AddCriticalIMP` BEFORE it starts calling \
            \ -- register it after and the first block to run the new coinbase halts the chain."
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
    (implements stoa-ns.StoaPolicyV1)
    (implements stoa-ns.fungible-v1)
    (implements stoa-ns.fungible-xchain-v1)
    (implements stoa-ns.stoic-fungible-v1)
    (implements stoa-ns.stoic-bulk-fungible-v2)
    (implements stoa-ns.UnityMakerV2)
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
        (with-default-read P|MT P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := mp}
            mp
        )
    )
    (defun P|UEV_IMC-Critical ()
        (UEV_Any (P|UR_CriticalIMP))
    )
    (defun P|UR_CriticalIMP:[guard] ()
        (with-default-read UNITY|CriticalIMP P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := g}
            g
        )
    )
    (defun P|A_AddCriticalIMP:string (policy-guard:guard)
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
        (UEV_Any (P|UR_IMP))
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        (with-capability (GOV|STOA_MASTERS)
            (write P|T policy-name {"policy" : policy-guard})
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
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
        (with-capability (GOV|STOA_MASTERS)
            (with-capability (SECURE)
                (WW_ImpChain (filter (!= policy-guard) (P|UR_IMP)))
            )
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        (with-capability (GOV|STOA_MASTERS)
            (with-capability (SECURE)
                (WW_ImpChain policy-guards)
            )
        )
    )
    (defun P|A_Define ()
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
        fee-injected:decimal        
        fee-events:integer          
    )
    (deftable UNITY|FeeTally:{UnityFeeTallySchema})
    (defschema UnitySealSchema
        sealed:bool
    )
    (deftable UNITY|SealTable:{UnitySealSchema})
    (defschema UnityFreeMoveSchema
        last-free-move:time
    )
    (deftable UNITY|FreeMove:{UnityFreeMoveSchema})
    (defschema UnitySubsidySchema
        levied:decimal
        note:string
    )
    (defschema UnityDepartureSchema
        carried:decimal
        levied:decimal
        note:string
    )
    (defconst UNITY|GAS-STATION:string           "stoa-xchain-gas")
    (defconst UNITY|SUBSIDY-COOLDOWN:integer     82800)
    (defconst UNITY|SUBSIDY-MIN:decimal          1.0)
    (defconst UNITY|SUBSIDY-ANEW-FLOOR:decimal   100.0)
    (defconst UNITY|VTT-RESCALE-FLOOR:decimal        1.0)
    (defconst UNITY|VTT-RESCALE-SCALE:decimal       10.0)
    (defconst UNITY|GENESIS-STOA-HEIGHT:integer     1000000)
    (defconst UNITY|FOUNDATION:string               "stoa-foundation")
    (defschema coin-schema
        balance:decimal
        guard:guard
    )
    (defschema crosschain-schema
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
    (defcap UNITY|FEE:bool (amount:decimal injected:bool)
        @event
        true
    )
    (defcap UNITY|ESCROW_SWEPT:bool (amount:decimal)
        @event
        true
    )
    (defcap BULK|X>SPEND:bool ()
        true
    )
    (defcap UNITY|WRAP:bool ()
        true
    )
    (defcap UNITY|ESCROW:bool ()
        true
    )
    (defcap CREDIT (receiver:string)
        (compose-capability (SECURE))
        (enforce (!= receiver "") "valid receiver")
    )
    (defcap UPDATE-LOCAL-SUPPLY:bool ()
        (compose-capability (SECURE))
        true
    )
    (defcap ROTATE (account:string)
        @event
        (compose-capability (SECURE))
        true
    )
    (defcap UNITY|XE>MINT:bool (account:string amount:decimal)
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
        @event
        (enforce
            (= (length receivers) (length receiver-guards))
            "Receivers and receiver-guards length mismatch"
        )
        (compose-capability (BULK_TRANSFER_DETAIL sender receivers amounts))
    )
    (defcap BULK_TRANSFER_DETAIL_HYBRID:bool
        (sender:string receivers:[[string]] receiver-guards:[guard] amounts:[[decimal]])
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
        @event
        (compose-capability (X_TRANSFER sender receiver amount))
    )
    (defcap TRANSFER:bool (sender:string receiver:string amount:decimal)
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
        @event
        (compose-capability (SECURE))
        (UEV_Account sender)
        (UEV_Amount total "Bulk total must be positive")
        (compose-capability (DEBIT sender))
    )
    (defcap TRANSFER_BULK:bool (sender:string total:decimal)
        @managed total TRANSFER_BULK-mgr
        (compose-capability (SECURE))
        (UEV_Account sender)
        (UEV_Amount total "Bulk total must be positive")
        (compose-capability (DEBIT sender))
    )
    (defcap DEBIT (sender:string)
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
        (with-read coin-table account
            { "balance" := balance }
            balance
        )
    )
    (defun details:object{stoa-ns.fungible-v1.account-details} (account:string)
        (with-read coin-table account
            {"balance"  := bal
            ,"guard"    := g}
            (UDC_AccountDetails account bal g)
        )
    )
    (defun enforce-unit:bool (amount:decimal)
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
        (UEV_Account account)
        (UEV_Reserved account guard)
        (with-capability (SECURE)
            (WI_CoinTable account (UDC_AccountData 0.0 guard))
        )
    )
    (defun rotate:string (account:string new-guard:guard)
        (with-capability (ROTATE account)
            (UEV_Rotate account new-guard)
            (WU_CoinTable|Guard account new-guard)
        )
    )
    (defun transfer:string (sender:string receiver:string amount:decimal)
        (with-capability (TRANSFER sender receiver amount)
            (XI_UnitySpend sender receiver (UR_Guard receiver) amount)
        )
    )
    (defun UEV_UnitySubsidyAnew:bool (amount:decimal)
        (if (URC_UnityIzStationPaying)
            (enforce (>= amount UNITY|SUBSIDY-ANEW-FLOOR)
                (format "Subsidised account creation needs at least {} Unity -- or pay your own gas"
                        [UNITY|SUBSIDY-ANEW-FLOOR]))
            true)
    )
    (defun transfer-create:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        (UEV_UnitySubsidyAnew amount)
        (with-capability (TRANSFER sender receiver amount)
            (XI_UnitySpend sender receiver receiver-guard amount)
        )
    )
    (defpact transfer-crosschain:string 
        (sender:string receiver:string receiver-guard:guard target-chain:string amount:decimal)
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
                    (let*
                        (
                            (departure:object{UnityDepartureSchema}
                                (XI_UnityDepart sender receiver amount))
                            (carried:decimal (at "carried" departure))
                            (note:string     (at "note" departure))
                            (assessed:decimal (+ fee (at "levied" departure)))
                        )
                        (X_UpdateLocalSupply (+ (- amount fee) carried) false)
                        (yield
                            (UDC_AcrossData receiver receiver-guard (- amount fee) here carried)
                            target-chain
                        )
                        (UC_UnityDepartureSays
                            (if (= assessed 0.0)
                                (format "{} Unity departed chain {} for chain {}. No volumetric fee. {}"
                                        [(- amount fee) here target-chain
                                         (if (> carried 0.0)
                                             (format "Carried {} to the vault on chain 0." [carried])
                                             "Nothing carried.")])
                                (format "{} Unity departed chain {} for chain {}. Volumetric fee {} {}. {}"
                                        [(- amount fee) here target-chain assessed
                                         (if (UC_UnityIzHomeChain here)
                                             "injected to the vault"
                                             "escrowed on this chain")
                                         (if (> carried 0.0)
                                             (format "Carried {} to the vault on chain 0." [carried])
                                             "Nothing carried.")]))
                            note)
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
                (if (> carried 0.0)
                    (format "{} Unity received on chain {} from chain {}. Carried {} injected to the vault."
                            [amount (at "chain-id" (chain-data)) source-chain carried])
                    (format "{} Unity received on chain {} from chain {}. Nothing carried."
                            [amount (at "chain-id" (chain-data)) source-chain]))
            )
        )
    )
    (defpact transfer-crosschain-routed:string
        (sender:string receiver:string receiver-guard:guard target-chain:string amount:decimal)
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
                    (let*
                        (
                            (departure:object{UnityDepartureSchema}
                                (XI_UnityDepart sender receiver amount))
                            (carried:decimal (at "carried" departure))
                            (note:string     (at "note" departure))
                            (assessed:decimal (+ fee (at "levied" departure)))
                        )
                        (X_UpdateLocalSupply (+ (- amount fee) carried) false)
                        (yield
                            (UDC_AcrossData receiver receiver-guard (- amount fee) here carried)
                            UNITY|HOME-CHAIN
                        )
                        (UC_UnityDepartureSays
                            (if (= assessed 0.0)
                                (format "{} Unity departed chain {} for chain 0. No volumetric fee. {}"
                                        [(- amount fee) here
                                         (if (> carried 0.0)
                                             (format "Carried {} to the vault on chain 0." [carried])
                                             "Nothing carried.")])
                                (format "{} Unity departed chain {} for chain 0. Volumetric fee {} escrowed on this chain. {}"
                                        [(- amount fee) here assessed
                                         (if (> carried 0.0)
                                             (format "Carried {} to the vault on chain 0." [carried])
                                             "Nothing carried.")]))
                            note)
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
                (if (> carried 0.0)
                    (format "{} Unity forwarded from chain 0 to chain {}. Carried {} injected to the vault."
                            [amount target-chain carried])
                    (format "{} Unity forwarded from chain 0 to chain {}. Nothing carried."
                            [amount target-chain]))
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
                (format "{} Unity received on chain {} from chain {} via chain 0. Nothing carried."
                        [amount (at "chain-id" (chain-data)) source-chain])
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
    (defun UDC_UnityDeparture:object{UnityDepartureSchema}
        (carried:decimal subsidy:object{UnitySubsidySchema})
        {"carried" : carried
        ,"levied"  : (at "levied" subsidy)
        ,"note"    : (at "note" subsidy)}
    )
    (defun UDC_UnitySubsidy:object{UnitySubsidySchema} (levied:decimal note:string)
        {"levied" : levied
        ,"note"   : note}
    )
    (defun UC_UnityDepartureSays:string (said:string note:string)
        (if (= note "") said (format "{} {}" [said note]))
    )
    (defun UC_Try:bool (g:guard)
        (try false (enforce-guard g))
    )
    (defun UCx_UnityRunStep:object (acc:object run:[integer])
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
        (fold UCx_UnityLevel
            { "seg": segment, "height": 0.0, "node": 29, "found": false }
            [0 1 2 3 4 5 6 7 8]
        )
    )
    (defun UC_UnityWedgeValue:decimal (wedge:integer pos:integer)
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
        (if (< block 1)
            block
            (+ 1 (mod (- block 1) UNITY|ERA))
        )
    )
    (defun UC_UnityIzEraEnd:bool (block:integer)
        (and (> block 0) (= 0 (mod block UNITY|ERA)))
    )
    (defun UC_UnityEmission:decimal (block:integer)
        (if (< block 1)
            0.0
            (floor (+ UNITY|START-BR
                      (* UNITY|AREA-RATIO (UC_UnityGeometricHeight (UC_UnityEraIndex block))))
                   UNITY|DECIMALS)
        )
    )
    (defun UC_UnityEraDust:decimal (block:integer)
        (if (and (> block 0) (= UNITY|DUST-BLOCK (UC_UnityEraIndex block)))
            UNITY|ERA-DUST
            0.0
        )
    )
    (defun UC_UnityIzEraSeed:bool (block:integer)
        (or (= block 0)
            (and (> block UNITY|ERA) (= 1 (UC_UnityEraIndex block)))
        )
    )
    (defun UC_UnityPremine:decimal (block:integer)
        (if (UC_UnityIzEraSeed block) UNITY|PREMINE 0.0)
    )
    (defun UC_UnityBlockTotal:decimal (block:integer)
        (fold (+) 0.0
            [ (UC_UnityEmission block)
              (UC_UnityEraDust block)
              (UC_UnityPremine block) ]
        )
    )
    (defun UC_UnityIzHomeChain:bool (chain:string)
        (= chain UNITY|HOME-CHAIN)
    )
    (defun UC_UnityTransferFee:decimal (sender:string receiver:string amount:decimal)
        (if (= sender receiver)
            0.0
            (UC_UnityVolumetricTax amount)
        )
    )
    (defun UCx_UnityVolumetricPermile:decimal (unit:integer)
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
        (let*
            (
                (scale:decimal
                    (if (and (>= amount UNITY|VTT-RESCALE-FLOOR)
                             (< amount UNITY|VTT-RESCALE-SCALE))
                        UNITY|VTT-RESCALE-SCALE
                        1.0
                    )
                )
                (digits:[decimal]
                    (map (lambda (x:string) (dec (str-to-int 10 x)))
                         (reverse (str-to-list (int-to-str 10 (floor (* amount scale)))))))
                (weights:[decimal]
                    (map (lambda (u:integer) (UCx_UnityVolumetricPermile u))
                         (enumerate 0 (- (length digits) 1))))
            )
            (floor (/ (fold (+) 0.0 (zip (*) digits weights)) scale) UNITY|DECIMALS)
        )
    )
    (defun UC_UnityIndex:integer (stoa-height:integer)
        (- stoa-height UNITY|GENESIS-STOA-HEIGHT)
    )
    (defun UC_CheckReserved:string (account:string)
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
        (map (lambda (a:decimal) (UC_UnityVolumetricTax a)) amounts)
    )
    (defun UC_UnityNetAmounts:[decimal] (amounts:[decimal])
        (zip (-) amounts (UC_UnityBulkFees amounts))
    )
    (defun UR_CriticalImpSealed:bool ()
        (with-default-read UNITY|SealTable P|I
            {"sealed" : false} {"sealed" := s} s)
    )
    (defun URC_Emissions:object{stoa-ns.UnityMakerV2.UnityEmissionSchema} (stoa-height:integer)
        (let
            (
                (uh:integer     (UC_UnityIndex stoa-height))
                (chains:integer (length (UR_ChainIds)))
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
        (precision)
    )
    (defun UR_ChainIds:[string] ()
        (let ((ref-coin:module{stoa-ns.StoaChainIdsV1} coin))
            (ref-coin::UR_ValidChainIds)
        )
    )
    (defun UR_GuardOrSupplied:guard (account:string supplied:guard)
        (with-default-read coin-table account
            {"guard" : supplied}
            {"guard" := g}
            g
        )
    )
    (defun UR_Details:object{stoa-ns.fungible-v1.account-details} (account:string)
        (details account)
    )
    (defun UR_Balance:decimal (account:string)
        (get-balance account)
    )
    (defun URH_UnitySupplyAudit:object ()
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
        (with-default-read UNITY|FeeTally P|I
            {"fee-injected" : 0.0, "fee-events" : 0}
            {"fee-injected" := v, "fee-events" := n}
            {"fee-injected" : v, "fee-events" : n})
    )
    (defun UR_UnityFeeInjected:decimal ()
        (at "fee-injected" (UR_UnityFeeTally))
    )
    (defun UR_UnityFreeMoveAt:time (account:string)
        (with-default-read UNITY|FreeMove account
            { "last-free-move" : (time "1970-01-01T00:00:00Z") }
            { "last-free-move" := t }
            t
        )
    )
    (defun URC_UnityFreeMoveReady:bool (account:string)
        (>= (diff-time (at "block-time" (chain-data)) (UR_UnityFreeMoveAt account))
            (* 1.0 UNITY|SUBSIDY-COOLDOWN))
    )
    (defun URC_UnityIzStationPaying:bool ()
        (= (at "sender" (chain-data)) UNITY|GAS-STATION)
    )
    (defun UR_UnityEscrowBalance:decimal ()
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
        (fold (+) 0.0 amounts)
    )
    (defun UR_BulkHybridTotal:decimal (amounts:[[decimal]])
        (+
            (UR_BulkTotal (at 0 amounts))
            (UR_BulkTotal (at 1 amounts))
        )
    )
    (defun UEV_Any:bool (guards:[guard])
        (enforce
            (< 0 (length (filter (= true) (map (UC_Try) guards))))
            "None of the guards passed"
        )
    )
    (defun UEV_IzAccount:bool (account:string)
        (with-default-read coin-table account
            {"balance" : -1.0} {"balance" := b} (!= b -1.0))
    )
    (defun UEV_SenderWithReceiver (sender:string receiver:string)
        (enforce (!= sender receiver) "Sender and Receiver must be different for execution!")
    )
    (defun UEV_Amount (amount:decimal message:string)
        (enforce (> amount 0.0) message)
    )
    (defun UEV_MngAmount (amount:decimal message:string)
        (enforce (>= amount 0.0) message)
    )
    (defun UEV_CoinPrecision:bool (amount:decimal)
        (enforce-unit amount)
    )
    (defun UEV_SufficientBalance (account:string amount:decimal)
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
        (enforce (contains across-chain-id (UR_ChainIds)) "Target Chain is not a valid chainweb chain id")
    )
    (defun UEV_Rotate:bool (account:string new-guard:guard)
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
        (enforce
            (= receivers (distinct receivers))
            "Duplicate receiver in bulk transfer"
        )
    )
    (defun UEV_BulkReceiversNotSender (sender:string receivers:[string])
        (enforce
            (not (contains sender receivers))
            "Sender cannot appear in bulk receiver list"
        )
    )
    (defun UEV_BulkValidateReceivers (receivers:[string])
        (map (UEV_Account) receivers)
        true
    )
    (defun UEV_Account (account:string)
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
        (require-capability (SECURE))
        (insert coin-table account row)
    )
    (defun WW_CoinTable:string (account:string row:object{coin-schema})
        (require-capability (SECURE))
        (write coin-table account row)
    )
    (defun WU_CoinTable|Balance:string (account:string balance:decimal)
        (require-capability (SECURE))
        (update coin-table account {"balance" : balance})
    )
    (defun WU_CoinTable|Guard:string (account:string guard:guard)
        (require-capability (SECURE))
        (update coin-table account {"guard" : guard})
    )
    (defun WW_LocalSupply:string (supply:decimal)
        (require-capability (SECURE))
        (write LocalSupply CSK {"local-circulating" : supply})
    )
    (defun WW_ImpChain:string (guards:[guard])
        (require-capability (SECURE))
        (write P|MT P|I {"m-policies" : guards})
    )
    (defun WW_CriticalIMP:string (guards:[guard])
        (require-capability (SECURE))
        (write UNITY|CriticalIMP P|I {"m-policies" : guards})
    )
    (defun WW_FeeTally:string (injected:decimal events:integer)
        (require-capability (SECURE))
        (write UNITY|FeeTally P|I
            {"fee-injected" : injected, "fee-events" : events})
    )
    (defun WW_SealTable:string (sealed:bool)
        (require-capability (SECURE))
        (write UNITY|SealTable P|I {"sealed" : sealed})
    )
    (defun XE_WrapDeposit:string (depositor:string amount:decimal)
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
        (P|UEV_IMC-Critical)
        (with-capability (UNITY|XE>MINT account amount)
            (XI_Credit account guard amount)
            (X_UpdateLocalSupply amount true)
        )
    )
    (defun XI_MintTo:string (account:string supplied-guard:guard amount:decimal)
        (require-capability (SECURE))
        (with-capability (UNITY|XE>MINT account amount)
            (XI_Credit account (UR_GuardOrSupplied account supplied-guard) amount)
            (X_UpdateLocalSupply amount true)
            (format "{} Unity minted to {} on chain {}." [amount account (at "chain-id" (chain-data))])
        )
    )
    (defun XE_MintBlock:string (miner:string miner-guard:guard stoa-height:integer)
        (P|UEV_IMC-Critical)
        (let
            (
                (e:object{stoa-ns.UnityMakerV2.UnityEmissionSchema} (URC_Emissions stoa-height))
                (home:bool (UC_UnityIzHomeChain (at "chain-id" (chain-data))))
            )
            (let
                (
                    (chain-share:decimal (at "chain-emission" e))
                    (stake-share:decimal (at "stake-emission" e))
                    (found-share:decimal (at "foundation-emission" e))
                )
                (if (<= (at "block-emission" e) 0.0)
                    (format "Unity emission has not begun -- Stoa height {} is below {}"
                            [stoa-height UNITY|GENESIS-STOA-HEIGHT])
                    (with-capability (SECURE)
                        (let
                            (
                                (paid-miner:string
                                    (if (> chain-share 0.0)
                                        (XI_MintTo miner miner-guard chain-share)
                                        "no chain share at this height"))
                                (paid-vault:string
                                    (if (and home (> stake-share 0.0))
                                        (let ((x:string (XI_MintTo UVV|KONTO UVV|GUARD stake-share)))
                                            (XI_UVV|Inject stake-share))
                                        "no stake share here"))
                                (paid-found:string
                                    (if (and home (> found-share 0.0))
                                        (XI_MintTo UNITY|FOUNDATION
                                                   (keyset-ref-guard "stoa-foundation-keyset")
                                                   found-share)
                                        "no foundation share here"))
                            )
                            (format "Unity block {}: miner {} +{}, vault +{}, foundation +{} [{} | {} | {}]"
                                    [(at "unity-block-height" e) miner chain-share
                                     (if home stake-share 0.0) (if home found-share 0.0)
                                     paid-miner paid-vault paid-found])
                        )
                    )
                )
            )
        )
    )
    (defun XI_UnityDepart:object{UnityDepartureSchema}
        (sender:string receiver:string amount:decimal)
        (require-capability (SECURE))
        (let
            (
                (subsidy:object{UnitySubsidySchema}
                    (if (URC_UnityIzStationPaying)
                        (XI_UnitySubsidy sender receiver amount)
                        (UDC_UnitySubsidy 0.0 "")))
                (fee:decimal (UC_UnityTransferFee sender receiver amount))
            )
            (XI_Debit sender amount)
            (let
                (
                    (settled:string (XI_UnitySettleFee fee))
                    (carried:decimal
                        (if (UC_UnityIzHomeChain (at "chain-id" (chain-data)))
                            0.0
                            (XI_UnityEscrowDrain)))
                )
                (UDC_UnityDeparture carried subsidy)
            )
        )
    )
    (defun XI_UnitySubsidy:object{UnitySubsidySchema}
        (sender:string receiver:string amount:decimal)
        (require-capability (SECURE))
        (enforce (>= amount UNITY|SUBSIDY-MIN)
            (format "Subsidy needs at least {} Unity -- send more, or pay your own gas"
                    [UNITY|SUBSIDY-MIN]))
        (if (> (UC_UnityTransferFee sender receiver amount) 0.0)
            (UDC_UnitySubsidy 0.0
                "Gas subsidised by the station; the volumetric fee covers it.")
            (if (URC_UnityFreeMoveReady sender)
                (let ((ignore:string (WW_UnityFreeMove sender)))
                    (UDC_UnitySubsidy 0.0
                        "Gas subsidised by the station; your daily free self-move was used."))
                (let ((fee:decimal (UC_UnityVolumetricTax amount)))
                    (let ((taken:string  (XI_Debit sender fee))
                          (settled:string (XI_UnitySettleFee fee)))
                        (UDC_UnitySubsidy fee
                            "Gas subsidised by the station; the daily free self-move was already used today, so the fee was levied despite the self-move exemption.")))))
    )
    (defun XI_UnityBulkSubsidy:string
        (sender:string receivers:[string] amounts:[decimal] iz-anew:bool)
        (require-capability (SECURE))
        (if iz-anew
            (enforce
                (fold (and) true
                      (map (lambda (a:decimal) (>= a UNITY|SUBSIDY-ANEW-FLOOR)) amounts))
                (format "Subsidised account creation needs at least {} Unity per new account -- the floor is CAPITAL, because the amount is not spent, it lands in the account created"
                        [UNITY|SUBSIDY-ANEW-FLOOR]))
            true)
        (enforce
            (>= (fold (+) 0.0 (UC_UnityBulkFees amounts))
                (* (dec (length receivers)) (UC_UnityVolumetricTax UNITY|SUBSIDY-MIN)))
            "Bulk subsidy needs total fee >= recipients x the 1-Unity fee -- send more, or pay your own gas")
        "bulk subsidised"
    )
    (defun WW_UnityFreeMove:string (account:string)
        (require-capability (SECURE))
        (write UNITY|FreeMove account
            { "last-free-move" : (at "block-time" (chain-data)) })
    )
    (defun XI_UnitySettleFee:string (amount:decimal)
        (require-capability (SECURE))
        (if (= amount 0.0)
            "no fee"
            (let
                (
                    (home:bool (UC_UnityIzHomeChain (at "chain-id" (chain-data))))
                )
                (let
                    (
                        (landed:string
                            (if home (XI_UVV|Receive amount true) (XI_UnityEscrowAccrue amount)))
                    )
                    (emit-event (UNITY|FEE amount home))
                    landed
                )
            )
        )
    )
    (defun XI_UnitySpend:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        (let
            (
                (fee:decimal (UC_UnityTransferFee sender receiver amount))
            )
            (if (URC_UnityIzStationPaying)
                (XI_UnitySubsidy sender receiver amount)
                "self-funded")
            (XI_Debit sender amount)
            (XI_Credit receiver receiver-guard (- amount fee))
            (XI_UnitySettleFee fee)
            (if (= fee 0.0)
                (format "{} Unity moved on chain {}. No volumetric fee." [amount (at "chain-id" (chain-data))])
                (format "{} Unity moved on chain {}. Volumetric fee {} {}."
                        [amount (at "chain-id" (chain-data)) fee
                         (if (UC_UnityIzHomeChain (at "chain-id" (chain-data)))
                             "injected to the vault"
                             "escrowed on this chain")]))
        )
    )
    (defun XI_UnityEscrowAccrue:string (amount:decimal)
        (require-capability (SECURE))
        (with-capability (CREDIT UNITY|ESCROW-POOL)
            (XI_Credit UNITY|ESCROW-POOL UNITY|ESCROW-GUARD amount)
        )
    )
    (defun XI_UnityEscrowDrain:decimal ()
        (require-capability (SECURE))
        (let
            (
                (escrow:string UNITY|ESCROW-POOL)
                (held:decimal (UR_UnityEscrowBalance))
            )
            (if (> held 0.0)
                (with-capability (UNITY|ESCROW)
                    (with-capability (DEBIT escrow)
                        (emit-event (UNITY|ESCROW_SWEPT held))
                        (XI_Debit escrow held)
                    )
                )
                ""
            )
            held
        )
    )
    (defun XI_Debit:string (account:string amount:decimal)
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
        (if (URC_UnityIzStationPaying)
            (let ((a:string (XI_UnityBulkSubsidy sender (at 0 receivers) (at 0 amounts) false))
                  (b:string (XI_UnityBulkSubsidy sender (at 1 receivers) (at 1 amounts) true)))
                "hybrid subsidised")
            "self-funded")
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
        (if (URC_UnityIzStationPaying)
            (XI_UnityBulkSubsidy sender receivers amounts iz-anew)
            "self-funded")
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
        (with-capability (GOV|STOA_MASTERS)
            (with-capability (SECURE)
                (WW_SealTable true)
            )
            "UNITY critical inter-module guard chain SEALED -- permanently"
        )
    )
    (defun C_CreateAccount:string (account:string guard:guard)
        (create-account account guard)
    )
    (defun C_RotateAccount:string (account:string new-guard:guard)
        (rotate account new-guard)
    )
    (defun C_Transfer:string (sender:string receiver:string amount:decimal)
        (transfer sender receiver amount)
    )
    (defun C_TransferAnew:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        (transfer-create sender receiver receiver-guard amount)
    )
    (defun C_TransferAcross:string 
        (sender:string receiver:string receiver-guard:guard target-chain:string amount:decimal)
        (transfer-crosschain sender receiver receiver-guard target-chain amount)
    )
    (defun C_TransferAcrossRouted:string
        (sender:string receiver:string receiver-guard:guard target-chain:string amount:decimal)
        (transfer-crosschain-routed sender receiver receiver-guard target-chain amount)
    )
    (defun C_Transmit:string (sender:string receiver:string amount:decimal)
        (with-capability (TRANSMIT sender receiver amount)
            (XI_UnitySpend sender receiver (UR_Guard receiver) amount)
        )
    )
    (defun C_TransmitAnew:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        (with-capability (TRANSMIT sender receiver amount)
            (XI_UnitySpend sender receiver receiver-guard amount)
        )
    )
    (defun C_BulkTransfer:string (sender:string receivers:[string] amounts:[decimal])
        (with-capability (BULK_TRANSFER_DETAIL sender receivers amounts)
            (let
                (
                    (total:decimal (UR_BulkTotal amounts))
                    (count:integer (length receivers))
                )
                (with-capability (TRANSFER_BULK sender total)
                    (XI_BulkSpend sender total receivers amounts [] false)
                )
                (format "{} Unity moved on chain {} to {} recipients." [total (at "chain-id" (chain-data)) count])
            )
        )
    )
    (defun C_BulkTransferAnew:string
        (sender:string receivers:[string] receiver-guards:[guard] amounts:[decimal])
        (with-capability (BULK_TRANSFER_DETAIL_ANEW sender receivers receiver-guards amounts)
            (let
                (
                    (total:decimal (UR_BulkTotal amounts))
                    (count:integer (length receivers))
                )
                (with-capability (TRANSFER_BULK sender total)
                    (XI_BulkSpend sender total receivers amounts receiver-guards true)
                )
                (format "{} Unity moved on chain {} to {} recipients." [total (at "chain-id" (chain-data)) count])
            )
        )
    )
    (defun C_BulkTransmit:string (sender:string receivers:[string] amounts:[decimal])
        (with-capability (BULK_TRANSFER_DETAIL sender receivers amounts)
            (let
                (
                    (total:decimal (UR_BulkTotal amounts))
                    (count:integer (length receivers))
                )
                (with-capability (TRANSMIT_BULK sender total)
                    (XI_BulkSpend sender total receivers amounts [] false)
                )
                (format "{} Unity moved on chain {} to {} recipients." [total (at "chain-id" (chain-data)) count])
            )
        )
    )
    (defun C_BulkTransmitAnew:string
        (sender:string receivers:[string] receiver-guards:[guard] amounts:[decimal])
        (with-capability (BULK_TRANSFER_DETAIL_ANEW sender receivers receiver-guards amounts)
            (let
                (
                    (total:decimal (UR_BulkTotal amounts))
                    (count:integer (length receivers))
                )
                (with-capability (TRANSMIT_BULK sender total)
                    (XI_BulkSpend sender total receivers amounts receiver-guards true)
                )
                (format "{} Unity moved on chain {} to {} recipients." [total (at "chain-id" (chain-data)) count])
            )
        )
    )
    (defun C_HybridBulkTransmit:string
        (sender:string receivers:[[string]] receiver-guards:[guard] amounts:[[decimal]])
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
                (format "{} Unity moved on chain {} to {} recipients." [total (at "chain-id" (chain-data)) count])
            )
        )
    )
    (defconst UVV|VAULT-KEY:string               "UVV")
    (defconst UVV|DALOS-KEY:string               "UVV|DALOS")
    (defconst UVV|GUARD:guard                    (create-capability-guard (UVV|NATIVE-AUTOMATIC)))
    (defconst UVV|KONTO:string                   (create-principal UVV|GUARD))
    (defconst UVV|RPS-PRECISION:integer          48)
    (defschema UVV|VaultSchema
        vault-score:decimal
        unity-supply:decimal
        current-rps:decimal
        zombie-rewards:decimal
        nzs-count:integer
        score-id:string
        score-epoch:integer
    )
    (defschema UVV|UserSchema
        user-score:decimal
        last-rps:decimal
        pending-rewards:decimal
        epoch:integer
    )
    (defschema UVV|EpochSchema
        close-rps:decimal
    )
    (deftable UVV|Epoch:{UVV|EpochSchema})              
    (deftable UVV|Vault:{UVV|VaultSchema})             
    (deftable UVV|VaultUser:{UVV|UserSchema})     
    (defschema UVV|DalosSchema
        dalos:module{stoa-ns.StoaAccountReaderV1}
    )
    (deftable UVV|Dalos:{UVV|DalosSchema})        
    (defcap UVV|NATIVE-AUTOMATIC:bool ()
        true
    )
    (defcap UVV|INJECT:bool (amount:decimal)
        @event
        (compose-capability (SECURE))
        (UEV_Amount amount "Injected amount must be positive")
        (UEV_CoinPrecision amount)
    )
    (defcap UVV|COLLECT:bool (ouronet-account:string)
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
        { "user-score"      : a
        , "last-rps"        : b
        , "pending-rewards" : c
        , "epoch"           : d }
    )
    (defun UR_UVV|Dalos:module{stoa-ns.StoaAccountReaderV1} ()
        (at "dalos" (read UVV|Dalos UVV|DALOS-KEY ["dalos"]))
    )
    (defun URH_UVV|ScoreAudit:object ()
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
        (at "vault-score" (UR_UVV|Vault))
    )
    (defun UR_UVV|VaultSupply:decimal ()
        (at "unity-supply" (UR_UVV|Vault))
    )
    (defun UR_UVV|EpochCloseRps:decimal (epoch:integer)
        (with-default-read UVV|Epoch (int-to-str 10 epoch)
            {"close-rps" : 0.0} {"close-rps" := r} r)
    )
    (defun URC_UVV|CeilingRps:decimal (ouronet-account:string)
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
        (at "current-rps" (UR_UVV|Vault))
    )
    (defun UR_UVV|ZombieRewards:decimal ()
        (at "zombie-rewards" (UR_UVV|Vault))
    )
    (defun UR_UVV|IzScoreCritical:bool (score-id:string)
        (and (!= score-id "") (= score-id (UR_UVV|ScoreId)))
    )
    (defun UR_UVV|ScoreId:string ()
        (at "score-id" (UR_UVV|Vault))
    )
    (defun UR_UVV|User:object{UVV|UserSchema} (ouronet-account:string)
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
        (floor (URC_UVV|ClaimableExact ouronet-account) UNITY|DECIMALS)
    )
    (defun UEV_UVV|ChainZero ()
        (enforce
            (UC_UnityIzHomeChain (at "chain-id" (chain-data)))
            "Unity Vesta Vault operations are restricted to ChainId 0"
        )
    )
    (defun WW_UVV|Vault:string (row:object{UVV|VaultSchema})
        (require-capability (SECURE))
        (write UVV|Vault UVV|VAULT-KEY row)
    )
    (defun WW_UVV|Epoch:string (epoch:integer close-rps:decimal)
        (require-capability (SECURE))
        (write UVV|Epoch (int-to-str 10 epoch) {"close-rps" : close-rps})
    )
    (defun WW_UVV|User:string (ouronet-account:string row:object{UVV|UserSchema})
        (require-capability (SECURE))
        (write UVV|VaultUser ouronet-account row)
    )
    (defun XB_UVV|Sync:string (ouronet-account:string new-score:decimal)
        (UEV_UVV|ChainZero)
        (P|UEV_IMC)
        (with-capability (UVV|SYNC ouronet-account new-score)
            (XI_UVV|SetScore ouronet-account (if (< new-score 0.0) 0.0 new-score))
        )
    )
    (defun XE_UVV|LinkScore:string (score-id:string)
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
        (UEV_UVV|ChainZero)
        (with-capability (GOV|STOA_MASTERS)
            (write UVV|Dalos UVV|DALOS-KEY {"dalos" : dalos})
        )
        (format "Unity Vesta Vault will resolve claimants through {}" [dalos])
    )
    (defun A_UVV|EjectScore:string ()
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
        (UEV_UVV|ChainZero)
        (with-capability (UVV|INJECT amount)
            (with-capability (DEBIT unity-account)
                (XI_Debit unity-account amount)
            )
            (XI_UVV|Receive amount false)
        )
    )
    (defun C_UVV|Collect:string (ouronet-account:string payment-guard:guard)
        (UEV_UVV|ChainZero)
        (if (URC_UnityIzStationPaying)
            (let ((ready:bool (URC_UnityFreeMoveReady ouronet-account)))
                (enforce ready
                    "Free collect already used on this chain today -- wait, or pay your own gas")
                (with-capability (SECURE) (WW_UnityFreeMove ouronet-account)))
            "self-funded")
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
                        (format "{} Unity collected to {} on chain {}." [owed payment-account (at "chain-id" (chain-data))])
                    )
                    "nothing to collect"
                )
            )
        )
    )
)


;; --- tables for 01_UNITY.pact (12 defined) ---
;; NEW MODULE this round -- not live on chain, so its tables do
;; not exist yet and these create-table calls are ACTIVE.
(create-table coin-table)
(create-table LocalSupply)
(create-table P|T)
(create-table P|MT)
(create-table UNITY|SealTable)
(create-table UNITY|FreeMove)
(create-table UNITY|CriticalIMP)
(create-table UNITY|FeeTally)
(create-table UVV|Vault)
(create-table UVV|VaultUser)
(create-table UVV|Epoch)
(create-table UVV|Dalos)

;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/01_U_CT.pact ===============
;; DiaStoaPidV2: already deployed and unchanged -- see LIVE_INTERFACES

;; OuronetConstantsV2: already deployed and unchanged -- see LIVE_INTERFACES

(module U|CT GOV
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
        [0.0 1.0 2.0 5.0 10.0 20.0 50.0 100.0
        105.0 110.0 125.0 150.0 200.0 350.0 600.0
        610.0 620.0 650.0 700.0 800.0 1100.0 1600.0
        1650.0 1700.0 1850.0 2100.0 2600.0 4100.0 6600.0
        6700.0 6800.0 7100.0 7600.0 8600.0 11600.0 16600.0
        17100.0 17600.0 19100.0 21600.0 26600.0 41600.0 66600.0
        67600.0 68600.0 71600.0 76600.0 86600.0 116600.0 166600.0]
    )
    (defun CT_DEB ()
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
;; OuronetGuardsV2: already deployed and unchanged -- see LIVE_INTERFACES

(module U|G GOV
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
        (try false (enforce-guard g))
    )
    (defun UEV_All:bool (guards:[guard])
        (map (enforce-guard) guards)
        true
    )
    (defun UEV_Any:bool (guards:[guard])
        (enforce
            (< 0 (length (filter (= true) (map (UC_Try) guards))))
            "None of the guards passed"
        )
    )
    (defun UEV_GuardOfAll:guard (guards:[guard])
        (enforce (< 0 (length guards)) "Guard list cannot be empty")
        (create-user-guard (UEV_All guards))
    )
    (defun UEV_GuardOfAny:guard (guards:[guard])
        (enforce (< 0 (length guards)) "Guard list cannot be empty")
        (create-user-guard (UEV_Any guards))
    )
)


;; ===== 1_SOVEREIGN/STAGE_01/1_Utilities/03_U_ST.pact ===============
;; OuronetGasStationV2: already deployed and unchanged -- see LIVE_INTERFACES

(module U|ST GOV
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
        (at 'gas-price (chain-data))
    )
    (defun UR_chain-gas-limit ()
        (at 'gas-limit (chain-data))
    )
    (defun URC_chain-gas-notional ()
        (* (UR_chain-gas-price) (UR_chain-gas-limit))
    )
    (defun UEV_max-gas-notional:guard (gasNotional:decimal)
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
;; ReservedAccountsV2: already deployed and unchanged -- see LIVE_INTERFACES

(module U|RS GOV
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
;; StringProcessorV2: already deployed and unchanged -- see LIVE_INTERFACES

(module U|LST GOV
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
        (+ in [item])
    )
    (defun UC_Chain:list (in:list)
        (fold (+) [] in)
    )
    (defun UC_FE (in:list)
        (UEV_NotEmpty in)
        (at 0 in)
    )
    (defun UC_InsertFirst:list (in:list item)
        (+ [item] in)
    )
    (defun UC_IsNotEmpty:bool (x:list)
        (< 0 (length x))
    )
    (defun UC_LE (in:list)
        (UEV_NotEmpty in)
        (at (- (length in) 1) in)
    )
    (defun UC_RemoveItem:list (in:list item)
        (filter (!= item) in)
    )
    (defun UC_RemoveItemAt:list (in:list position:integer)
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
        (map (lambda (x) (if (= x old-item) new-item x)) in)
    )
    (defun UC_Search:[integer] (searchee:list item)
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
        (UEV_NotEmpty in)
        (at 1 in)
    )
    (defun UC_SplitString:[string] (splitter:string splitee:string)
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
;; OuronetIntegersV2: already deployed and unchanged -- see LIVE_INTERFACES

(module U|INT GOV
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
        (enforce (= (contains integer-to-validate (enumerate 1 positions)) true) message)
    )
    (defun UEV_UniformList (input:[integer])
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
;; OuronetDecimalsV2: already deployed and unchanged -- see LIVE_INTERFACES

(module U|DEC GOV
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
        (let
            (
                (dash "-")
                (twelve (take 12 (at "prev-block-hash" (chain-data))))
            )
            (concat [ticker dash twelve])
        )
    )
    (defun UDC_MakeMVXNonce:string (nonce:integer)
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
        (* (/ (- 100.0 (UC_GasDiscount major minor native)) 100.0) base-cost)
    )
    (defun UC_GasDiscount (major:integer minor:integer native:bool)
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
        (enforce
            (UC_IzStoicTagName name)
            (format "StoicTag name {} must be 3–256 glyphs from DALOS|CHARSET" [name])
        )
    )
    (defun UEV_Decimals:bool (decimals:integer)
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
;; UtilityAtsV3: already deployed and unchanged -- see LIVE_INTERFACES

(module U|ATS GOV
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
        (if
            (> rbt-request-amount 0.0)
            (/ (fold (+) 0.0 rt-amounts) rbt-request-amount)
            -1.0
        )
    )
    (defun UCv_MakeHardIntervals:[integer] (start:integer growth:integer)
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
        (enforce
            (UC_IzStoicTagIndex name)
            (format "StoicTag name {} does not conform to index standards (Autostake rules, lowercase only)" [name])
        )
    )
    (defun UEV_UniqueAtspair (ats:string)
        (UEV_AutostakeIndex (take (- (length ats) 13) ats))
    )
    (defun UEV_CRF|Positions (fee-positions:integer)
        (enforce (contains fee-positions (+ [-1] (enumerate 1 7))) (format "Fee Position {} is invalid" [fee-positions]))
    )
    (defun UEV_CRF|FeeThresholds (fee-thresholds:[decimal] c-rbt-prec:integer)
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
;; UtilityDptfV2: already deployed and unchanged -- see LIVE_INTERFACES

(module U|DPTF GOV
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
    (defconst VTT|RESCALE-FLOOR:decimal   1.0)
    (defconst VTT|RESCALE-SCALE:decimal  10.0)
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
        (let*
            (
                (scale:decimal
                    (if (and (>= amount VTT|RESCALE-FLOOR) (< amount VTT|RESCALE-SCALE))
                        VTT|RESCALE-SCALE
                        1.0
                    )
                )
                (amount-int:integer (floor (* amount scale)))
                (amount-str:string (int-to-str 10 amount-int))
                (amount-str-rev-lst:[string] (reverse (str-to-list amount-str)))
                (amount-dec-rev-lst:[decimal] (map (lambda (x:string) (dec (str-to-int 10 x))) amount-str-rev-lst))
                (integer-lst:[integer] (enumerate 0 (- (length amount-dec-rev-lst) 1)))
                (logarithm-lst:[decimal] (map (lambda (u:integer) (UCx_VolumetricPermile precision u)) integer-lst))
                (multiply-lst:[decimal] (zip (lambda (x:decimal y:decimal) (* x y)) amount-dec-rev-lst logarithm-lst))
                (volumetric-fee:decimal (floor (/ (fold (+) 0.0 multiply-lst) scale) precision))
            )
            volumetric-fee
        )
    )
    (defun UCx_VolumetricPermile:decimal (precision:integer unit:integer)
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
;; UtilityVstV3: already deployed and unchanged -- see LIVE_INTERFACES

(module U|VST GOV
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
        (enforce
            (and (>= milestones 1) (<= milestones 250))
            (format "Milestone splitting number {} is out of bounds"[milestones])
        )
    )
    (defun UEV_MilestoneWithTime (offset:integer duration:integer milestones:integer upper-limit-in-seconds:integer)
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
;; UtilitySwpV3: already deployed and unchanged -- see LIVE_INTERFACES

(module U|SWP GOV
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
        (UC_YNext Y A D n S-Prime P-Prime)
    )
    (defun UC_IntPow:decimal (base:decimal power:integer)
        (fold (*) 1.0 (make-list power base))
    )
    (defun UC_ComputeD:decimal (A:decimal X:[decimal])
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
;; BreadthFirstSearchV2: already deployed and unchanged -- see LIVE_INTERFACES

(module U|BFS GOV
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


;; ===== 1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact ===================
;; OuronetPolicyV2: already deployed and unchanged -- see LIVE_INTERFACES

(interface OuronetDalosV5
    @doc "Interface exposing the DALOS public API — the sovereign identity, account and \
        \ ledger core. Declares the account and ledger readers, account-ownership \
        \ enforcement, virtual-gas and action-price readers, and the governance hooks \
        \ that other Ouronet modules reference for account authority."
    (defun GOV|DALOS|SC_STOA-NAME ())
    (defun GOV|DALOS|GUARD ())
    (defun GOV|Demiurgoi ())
    (defun GOV|DalosKey ())
    (defun GOV|AutostakeKey ())
    (defun GOV|VestingKey ())
    (defun GOV|LiquidKey ())
    (defun GOV|OuroborosKey ())
    (defun GOV|SwapKey ())
    (defun GOV|DHVKey ())
    (defun GOV|DALOS|SC_NAME ())
    (defun GOV|ATS|SC_NAME ())
    (defun GOV|VST|SC_NAME ())
    (defun GOV|LIQUID|SC_NAME ())
    (defun GOV|OUROBOROS|SC_NAME ())
    (defun GOV|SWP|SC_NAME ())
    (defun GOV|DHV1|SC_NAME ())
    (defun GOV|DHV2|SC_NAME ())
    (defun GOV|DALOS|PBL ())
    (defun GOV|ATS|PBL ())
    (defun GOV|VST|PBL ())
    (defun GOV|LIQUID|PBL ())
    (defun GOV|OUROBOROS|PBL ())
    (defun GOV|SWP|PBL ())
    (defun GOV|DHV|PBL ())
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
        gas-source-id:string      
        wrapped-stoa-id:string    
        silver-stoa-id:string     
    )
    (defun CT_Info ())
    (defun CT_VirtualGasData ())
    (defun UDC_TrueFungibleAccount:object{DPTF|BalanceSchema}
        (a:decimal b:bool c:bool d:bool e:bool f:bool g:string h:string)
    )
    (defun UDC_BlankTrueFungible:object{DPTF|BalanceSchema} (account:string))
    (defun UR_StoaLedger:[string] (stoa:string))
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
    (defun UR_CanonicalStoaIds:object{CanonicalStoaIds} ())
    (defun UR_GoldenStoaID:string ())
    (defun UR_UrStoaID:string ())
    (defun UR_DispoType:integer ())
    (defun UR_DispoTDP:decimal ())
    (defun UR_DispoTDS:decimal ())
    (defun UR_OuroAutoPriceUpdate:bool ())
    (defun UR_Tanker:string ())
    (defun UR_VirtualToggle:bool ())
    (defun UR_VirtualSpent:decimal ())
    (defun UR_NativeToggle:bool ())
    (defun UR_AccountCreationStoa:bool ())
    (defun UR_NativeSpent:decimal ())
    (defun UR_AutoFuel:bool ())
    (defun UR_UsagePrice:decimal (action:string))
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
    (defun UR_TrueFungible:object{DPTF|BalanceSchema} (account:string snake-or-gas:bool))
    (defun UR_TF_AccountSupply:decimal (account:string snake-or-gas:bool))
    (defun UR_TF_AccountRoleBurn:bool (account:string snake-or-gas:bool))
    (defun UR_TF_AccountRoleMint:bool (account:string snake-or-gas:bool))
    (defun UR_TF_AccountRoleTransfer:bool (account:string snake-or-gas:bool))
    (defun UR_TF_AccountRoleFeeExemption:bool (account:string snake-or-gas:bool))
    (defun UR_TF_AccountFreezeState:bool (account:string snake-or-gas:bool))
    (defun UR_AutonomicRoles:bool (account:string))
    (defun URC_IgnisGasDiscount:decimal (account:string))
    (defun URC_StoaGasDiscount:decimal (account:string))
    (defun URC_GasDiscount:decimal (account:string native:bool))
    (defun URC_SplitSTOAPrices:[decimal] (account:string stoa-price:decimal))
    (defun URC_SplitSTOAPricesFull:[decimal] (stoa-price:decimal))
    (defun URC_Transferability:bool (sender:string receiver:string method:bool))
    (defun UEV_NotSmartOuronetAccount (account:string))
    (defun UEV_StandardAccOwn (account:string))
    (defun UEV_SmartAccOwn (account:string))
    (defun UEV_EnforceAccountExists (dalos-account:string))
    (defun UEV_EnforceAccountType (account:string smart:bool))
    (defun UEV_EnforceTransferability (sender:string receiver:string method:bool))
    (defun UEV_SenderWithReceiver (sender:string receiver:string))
    (defun UEV_StoaCollectionState (state:bool))
    (defun UEV_IgnisCollectionState (state:bool))
    (defun UEV_IgnisCollectionRequirements ())
    (defun UEV_Glyph (account:string))
    (defun CAP_EnforceAccountOwnership (account:string))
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
    (defun C_ControlSmartAccount
        (patron:string executor:string payable-as-smart-contract:bool payable-by-smart-contract:bool payable-by-method:bool)
    )
    (defun C_DeploySmartAccount (executor:string guard:guard stoa:string sovereign:string public:string))
    (defun C_DeployStandardAccount (executor:string guard:guard stoa:string public:string))
    (defun C_RotateGovernor (patron:string executor:string governor:guard))
    (defun C_RotateGuard (patron:string executor:string new-guard:guard safe:bool))
    (defun C_RotateStoa (patron:string executor:string stoa:string))
    (defun C_RotateSovereign (patron:string executor:string new-sovereign:string))
    (defun UC_GuardProtocol:string (g:guard))
    (defun UEV_EnforceGuardProtocol (g:guard is-keyset-based:bool))
    (defun UEV_enforce-notional-at-floor:bool ())
    (defun URH_AccountCounter ())
    (defun URH_AccountCount:integer ())
    (defun URH_AccountKeys:[string] ())
    (defun GOV|MD_DALOS|GUARD:guard ())
    (defun GOV|SC_DALOS|GUARD:guard ())
)
(module DALOS GOV
    (implements stoa-ns.gas-payer-v1)
    (implements stoa-ns.StoaAccountReaderV1)
    (implements OuronetPolicyV2)
    (implements OuronetDalosV5)
    (defconst DALOS|GAS-BUDGET                          2000000)
    (defconst DALOS|GAS-PRICE-HEADROOM-ANU              100)
    (defcap GAS_PAYER:bool (user:string limit:integer price:decimal)
        (let
            (
                (iz-single:bool (contains "exec-code" (read-msg)))
                (exec-lines:[string] (at "exec-code" (read-msg)))
                (n:integer (length exec-lines))
            )
            (enforce-one
                "Add multiple conditions needed to use Ouronet DALOS Gas-Station"
                [
                    (enforce-guard GOV|MD_DALOS)
                    (UEV_enforce-notional-at-floor)
                ]
            )
            (enforce iz-single "Only for transactions with code")
            (enforce (>= n 1) "Empty exec code")
            (enforce (fold (or) false [(= n 1) (= n 2) (>= n 3)]) "Exec code must be 1 form, 2 coin forms, or namespace+IGNIS+let (3+ lines)")
            (enforce-one
                "Payable Modules / form count not satisfied"
                [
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
                    (enforce
                        (fold (and) true
                            [
                                (enforce (>= n 3) "Three+ lines only for namespace+donation+let pattern")
                                (enforce (= "(namespace \"ouronet-ns\")" (at 0 exec-lines)) "Namespace entry must be (namespace \"ouronet-ns\")")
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
            (compose-capability (DALOS|NATIVE-AUTOMATIC))
        )
    )
    (defun create-gas-payer-guard:guard ()
        GOV|DALOS|GUARD
    )
    (defun CT_VirtualGasData ()                         (at 0 ["VirtualGasData"]))
    (defun UEV_enforce-notional-at-floor:bool ()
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
    (defconst GOV|MD_DALOS                              (keyset-ref-guard (GOV|Demiurgoi)))
    (defconst GOV|SC_DALOS                              (keyset-ref-guard DALOS|SC_KEY))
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
            (compose-capability (GOV|DALOS_ADMIN))
            (compose-capability (DALOS|NATIVE-AUTOMATIC))
            (enforce gap "Migration can only be executed when Global Administrative Pause is online")
            (enforce (= target-balance 0.0) "Migration can only be executed to an empty stoa account")
        )
    )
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
    (defun GOV|DALOS|SC_NAME ()                         (at 0 ["Σ.W∇ЦwÏξБØnζΦψÕłěîбηжÛśTã∇țâĆã4ЬĚIŽȘØíÕlÛřбΩцμCšιÄиMkλ€УщшàфGřÞыÎäY8È₳BDÏÚmßOozBτòÊŸŹjПкцğ¥щóиś4h4ÑþююqςA9ÆúÛȚβжéÑψéУoЭπÄЩψďşõшżíZtZuψ4ѺËxЖψУÌбЧλüșěđΔjÈt0ΛŽZSÿΞЩŠ"]))
    (defun GOV|ATS|SC_NAME ()                           (at 0 ["Σ.ëŤΦșźUÉM89ŹïuÆÒÕ£żíëцΘЯнŹÿxжöwΨ¥Пууhďíπ₱nιrŹÅöыыidõd7ì₿ипΛДĎĎйĄшΛŁPMȘïõμîμŻIцЖljÃαbäЗŸÖéÂЫèpAДuÿPσ8ÎoŃЮнsŤΞìтČ₿Ñ8üĞÕPșчÌșÄG∇MZĂÒЖь₿ØDCПãńΛЬõŞŤЙšÒŸПĘЛΠws9€ΦуêÈŽŻ"]))
    (defun GOV|VST|SC_NAME ()                           (at 0 ["Σ.şZïζhЛßdяźπПЧDΞZülΦпφßΣитœŸ4ó¥ĘкÌЦ₱₱AÚюłćβρèЬÍŠęgĎwтäъνFf9źdûъtJCλúp₿ÌнË₿₱éåÔŽvCOŠŃpÚKюρЙΣΩìsΞτWpÙŠŹЩпÅθÝØpтŮыØșþшу6GтÃêŮĞбžŠΠŞWĆLτЙđнòZЫÏJÿыжU6ŽкЫVσ€ьqθtÙѺSô€χ"]))
    (defun GOV|LIQUID|SC_NAME ()                        (at 0 ["Σ.śκν9₿ŻşYЙΣJΘÊO9jпF₿wŻ¥уPэõΣÑïoγΠθßÙzěŃ∇éÖиțșφΦτşэßιBιśiĘîéòюÚY$êFЬŤØ$868дyβT0ςъëÁwRγПŠτËMĚRПMaäЗэiЪiςΨoÞDŮěŠβLé4čØHπĂŃŻЫΣÀmăĐЗżłÄăiĞ₿йÎEσțłGΛЖΔŞx¥ÁiÙNğÅÌlγ¢ĎwдŃ"]))
    (defun GOV|OUROBOROS|SC_NAME ()                     (at 0 ["Σ.4M0èÞbøXśαiΠ€NùÇèφqλËãØÓNCнÌπпЬ4γTмыżěуàđЫъмéLUœa₿ĞЬŒѺrËQęíùÅЬ¥τ9£φď6pÙ8ìжôYиșîŻøbğůÞχEшäΞúзêŻöŃЮüŞöućЗßřьяÉżăŹCŸNÅìŸпĐżwüăŞãiÜą1ÃγänğhWg9ĚωG₳R0EùçGΨфχЗLπшhsMτξ"]))
    (defun GOV|SWP|SC_NAME ()                           (at 0 ["Σ.fĘĐżØиmΞüȚÓ0âGœȘйцań₿ѺĐЦãúα0šwř4QąйZЛgãŽ₿ßÇöđ2zFtмÄäþťûκpíČX₳ĂBÞãÅhλÚțqýвáêйâ₳ЫDżfÙŃλыêąйíâβPЫůjыáaπÕpnýOĄåęümÚJηğȘôρ8şnνEβęůйΛÑćλòxЧUdÑĎÈčVΞÌFAx£Ы2τżŻzДŽYуRČñÜ"]))
    (defun GOV|DHV1|SC_NAME ()                          (at 0 ["Ѻ.ъΦĞρλξäFφVПÉЫÍЬÙGěЭыц¥ĄïsKзŤ8£ΞδĚãlÍŃÝþáΩĘΞȘĎĄЛδůÖîĎĄΠДÈrЪqyςkѺδKłĄρțØänÀŚxчtÍςÃΩ₳9ť7ÇяŠΛδÓdťЗΞŻÛπΩ∇цжuлiØłÛáYπOкæáYoùχmŒуŞËЛΞьPĘáÛÝaBÑБžя₳țςhrĚë₱dÑLÞЛεñeîÓУłëΦ"]))
    (defun GOV|DHV2|SC_NAME ()                          (+ "Σ" (drop 1 (GOV|DHV1|SC_NAME))))
    (defun GOV|AQP|SC_NAME ()                           (at 0 ["Σ.ЖřÎzэóΣQз3ÌĄăådìÜλÅË9γğ7χûПæ0₳ПûÖŞrĄθXtFìмkщsGвÅgλąÇπЩAĚЭDíéαэБùđáżñИïПÆΣтцξsηåäялÃБц¢r6ÁíäзуμþĄĐЫîÉAćýìЧыQPнŁзßξĂйjay£üѺçRЫfУQșÏΠÜqîÔĄťß6ЗSρŠeΦñëdmûΦøШâΞýκъиřк"]))
    (defun GOV|DALOS|PBL ()                             (at 0 ["9G.DwF3imJMCp4ht88DD1vx6pdjEkLM4j7Fvzso8zJF7Ixe1p2oKfGb53a5svtEF0Lz1q4MjvHaMrgqCfjlA1cBj2bzvs86EeLIMg2fmutzwbA5vI4woKoqq0acDHllAonxC4qLBulsLclMGwcw9iGxiw919t4tfD8FpcIc4MJ059ki7giFIAyCghgMwwr199v3qiDfIon426rbz1jMLmCe4jhHwD3sEarwMlmzLJ5li43J70CEDzouh7x8pu4u1GxJHa6Cabrsc147gIlzIdDmCC2j87LFpEdvqLge9o0w4av8mLr0lDAfalpnEabfkl0E6zE9KMG7LH2w7uvBIup3Hxxxu2Giwu29Cqye3fJ5ihcjacop4vtcLsi33ip742uAhGzjHaDLwAh933ntp8tEC1zkt9yi6n89JtsDLk477p80rscbGtsi14nxsMf7y0d7GxzE8FFmljElu5yE3vx25cEvc9574Hw4iIi23FFKfdhGF77LMqaBkDB9hJKmpc1B2rM1a8mfilyvLAdzpj57Ae5FG5vvm1n1nzgau373dBF7CuBAu2zbts09du55"]))
    (defun GOV|ATS|PBL ()                               (at 0 ["9H.9I8veD6Lqmcd5nKlb1vlHkg976FhdtooE3iH73h8i2Gq9tLKdclnpo07sC29i2yvMeuB0ikkKghiIgdAfkfDiM57o2phj2quCD8gutjIgDs6AlecMtw2lG6kMMBxBH4B5d1xqhpzA7AHkgEqF7Hgqwpx6E5aIMAtqxIpMhjyqziDiwLA69dKlhlwpjoze34Bwz6swBjlA880ItKfwxtulKEJG9oI3Gjmwgn6bbAgL7xy4brdbgK5DukMBHc0K1jIs1DjcDzhJz2liKultB67rKaBf3nMHMkbzhwl1hdu2wBCeHMLLphug2kE3tDtpxw6kLcj80qfBxvwmuxbeHjk349Md2B7eB4brt8fldi2CxGltfj41KA7GkgmtMa6szivDl5aCk9ozab9ohrsfBHikGL7GJ5Az4A2a8ufnIAJIz2mAgwGDmsAl7yyavbx12e5KhFFupclbKadmiFx8dvqkqwziu4vtt3AcKDhl96EzhuiKAF49vGoaAMo5vxM4h0t94nscG8IGl33De5MJGCpdf3g23D13eJ9BDi034wECutafzao4zzCe9IyvD3E"]))
    (defun GOV|VST|PBL ()                               (at 0 ["9G.5s5hoiGo96tMqyh3JBklmsvo8Lc3ol9m6zavJcCuqg4mBvkbDfcv5gEorMit8v8Mj9Jc18EI36Gq7cJ1IyA4e4wvl199KuCx3chsDKGDdfsvzk8mo317ulGk00pbxu7MLc2zw7joouaxt3Ax1KnlJz153ko0JtIxz7pqylfis45pDo2vvm1MH2kA2wmE2crxiEo6oEckuGqzz8oEaa9ez8ADLyqnj48lq4jGp4slkKo6a06ElezH619fsihIdmiMdfB036CJAr0rlzA2b5DgvEJcoyIFioru7vynBjLMLv3pvLFnbFeswrlyLjF8ry7kB52cD7bD7xaamCEjgIC2DsKMv5Mrd69BIKn2yKHC86f0hme9zs5dwMekAd6mc4wM4bDAk6Jrsl6s74ykKLF71pk45rIE1xxzFC4EjykBf6G0neBdaExI32HufaE5mEloDtvnC6vJ7HA9akkI3616MnLErA8eMIn7Kr2wI4l9CvGpKcF9HilzJmdqMa4kzJwqzuFc9LhDnrKcu0LvBHqsx2CrCM9EwHqpkkGe7w8eK8x0xK6K8drLaoBKmaB1"]))
    (defun GOV|LIQUID|PBL ()                            (at 0 ["9H.b49lfzLzvC25g87fst6MqCkfbuqq39iGu50gDqi9jBEk6Cn86w54b91zDxeGgLdCxIjJDfyi6gBBwA93lyGLcdfggf0LzwKu405piavx0nEnqpzyHK125h2BhECnobmDBAps61c7mGmw5GrczBjvBMLxHwl2avt5jwhKeGxh7Ibm1ui6wI6lpAKBMay4tvEwHK0EibhbeaA2lLqjIwqMKnldp22txeje3DFLautFC798ExbLxG7q3om8l1f9qpMJkw9f5nmHsHGJcrcIF2mou9lmpr3hbz64La6nF9w26h7osABLMLlK9Glp48yrj4h1MkI7xjftytKDnJFyqvoMFqKvA43cJ81bJCvmn63eJ9jx5n3GxFbc9H4v400iFwtyIilmhKymsa1iCnwL29g21DvkaE6JJyxl5eLCiGH3Ml1nb0jkg16zJbf9cfg41KHA0IGFIvLj9LBhj7okL6wspCEBfkc5Aui6DAM7dvAqH54LApEaAzIgyMloEmqvBgt5wF0lyd05xHxz4Mtb3ItGb5fLpzbMGqGKBffi4dElI7Hbs6Id0hCKGaeIg9JL"]))
    (defun GOV|OUROBOROS|PBL ()                         (at 0 ["9H.28jB2BBny4op601Cfqz9brFJKAEo67jbEDJi91i00pGjcD1Mpn0y0A1CxcAwGgBu35Ix3bG4e4p56Mu6x7Mmd50nKfmpDGtLy1ywyCjoDD5xiHBb0y5dAjB0fuokrqyx3ula9rtxyEHK1A4gkG4g3GEyysMtgF40IBgKjm7t8ffGshICIypFeF3gA5x0MixA0soiCx9tBnMDzI6G5xC8yIJJ3Bt2sCvJHAp7HAEA3rKK6Bgnx8hK94oDbgrpCkxw3zpo7tbeHhcakzbg0ELG3EJvk19hyd9LC73t2gizl0B6puq3Ljji5EDAhzno7K32x8vCagc5D2GLiMfdzEzsj5KEe1c2p7hxj76lMvp40r9F56vzlK8Kb7mrKt90ILEMqCghLrok7D4uH8h28EGqbK75wiyguimc1jDGxthyBJFfApClymKA57ehqbv2Lyv323w44b0kIItu35fjmhe2DCBMwjn67ffDII97b6AdyG010wvAHf55xFt25Mbm2pflsggL4D5jHtokl7qn6g4ltM5ilvHvsxn7jHe23Cfgoxn1JssdFMBpcDvB2xki7"]))
    (defun GOV|SWP|PBL ()                               (at 0 ["9G.4Bl3bJ5o1eIoBkhynF39lFdvkA3E0n8m5fBr9iG4D6Ahj3xfop72b98rr33vFFLjqaiozE1btl7lgzKcjHwjzu5GuFqvMb43v9CHHe8je3buLbHMkcAyKdEMD85yIHsb9ty58Kzyado3ho1n1mf9GzpeegMrpK9wDFteeKexdL7HHq8GF7ptD2w45IkMf2A8j4pm7E6vJ1ytCckhclD9nd3JzL2j5cyLxawnE76leKmEmFaxqnF76yyJe5Mu6yLkg2yonJa6vx6jd1kr0hdEf81o42Asr8EcCDeeqD4nAehC3w3pFDMwbln4Mbl6t55GHGephx99LJKH1ojhlMlnyC4bbJFAiyD1h6vs0o7mKAaazFG9y0vfbvM9imcs1vCMmpk2cGDAAAqH6iJe32ugHA3AECEgCvxCskw4Mfx6Cc4rx2BkmKMlxeHqyDceI6wa2qjzuyI80vKg6H6tMwEg48H0ywIMDyxteDfHav08eEJE2lljEIAc1jxLlLcosbiknAyxJvu8g7kA4oAlcio2jI8lMxp76vosd5FxpatowuFktILfyCFyHvKfcozy"]))
    (defun GOV|DHV|PBL ()                               (at 0 ["9G.7G3mkhkk34Bg37uslsu3M7psBc40xsKFibE9DL0jb43JcJ7fzDh9cz3Edn8uvlkh0bCeFafFntCKt0HvJsmczx3Lek9d3mqr38BbIwmBrDkd8sordjr4L7tJ5Fnqj39F6s55hD3rEFvMGors4sws3lDcKiEHkMEE7kHuuB31gGe3F5HsI0yHbwsm2IcspsB1ICiD1g73vup127pjLauIc6gxl3sJy0lAml1uA9g18Btcl6prinGmo3uFomeoyvx9oLGlf6ctFsfavKa5vFrvaw2FB1KsAiejqqjaeMu1I1cEey3m55allFm5pg9LaFK307qnmjxfmqv38vvr2wBerI4BnvFKLgpB7e7pCCmarDJq1l6nHEIv6wl3d96iwAqEHxKEwpH7ljzqnsnBpcEFlpKu6xjc5o78DiwzrltiDxa5c9ug7wML3MGqDEH9tzIj2IreF5yEnw4M15yy38z7gqKbd7l3Fb3qc7kvrgHKG8cpq9M54kg6v5a1k7Laqea07ynccK6r2bjwl7L8IkE7EsAep77M1kb4455klFFH2qx2uEuGBlfsu1rztiMa"]))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defun P|Info ()                                    (at 0 ["InterModulePolicies"]))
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
        (with-capability (GOV|DALOS_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|DALOS_ADMIN)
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
        (with-capability (GOV|DALOS_ADMIN)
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
    (defschema DALOS|StoaSchema
        dalos:[string]
    )
    (defschema DALOS|PropertiesSchema
        global-administrative-pause:bool    
        demiurgoi:[string]                  
        unity-id:string                     
        gas-source-id:string                
        gas-source-id-price:decimal         
        gas-id:string                       
        ats-gas-source-id:string            
        elite-ats-gas-source-id:string      
        wrapped-stoa-id:string              
        silver-stoa-id:string               
        golden-stoa-id:string               
        ur-stoa-id:string                   
        treasury-dispo-type:integer
        treasury-dynamic-promille:decimal
        treasury-static-tds:decimal
        ouro-auto-price-via-swaps:bool      
        elite-id-set:[string]
        elite-choke-point:bool
    )
    (defschema DALOS|GasManagementSchema
        virtual-gas-tank:string             
        virtual-gas-toggle:bool             
        virtual-gas-spent:decimal           
        native-gas-toggle:bool              
        native-gas-spent:decimal            
        native-gas-pump:bool                
        account-creation-stoa:bool          
    )
    (defschema DALOS|PricesSchema
        price:decimal                       
    )
    (defschema DALOS|AccountSchemaV2
        public:string
        guard:guard
        kadena-konto:string
        sovereign:string
        governor:guard
        smart-contract:bool
        payable-as-smart-contract:bool
        payable-by-smart-contract:bool
        payable-by-method:bool
        nonce:integer
        elite:object{DALOS|EliteSchema}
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
    (deftable DALOS|KadenaLedger:{DALOS|StoaSchema})            
    (deftable DALOS|PropertiesTable:{DALOS|PropertiesSchema})       
    (deftable DALOS|GasManagementTable:{DALOS|GasManagementSchema}) 
    (deftable DALOS|PricesTable:{DALOS|PricesSchema})               
    (deftable DALOS|AccountTable:{DALOS|AccountSchemaV2})           
    (defcap DALOS|NATIVE-AUTOMATIC  ()
        true
    )
    (defcap SECURE ()
        true
    )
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
    (defcap DALOS|F>OWNER (account:string)
        (CAP_EnforceAccountOwnership account)
    )
    (defcap DALOS|F>GOV (account:string)
        (CAP_EnforceAccountOwnership account)
        (UEV_EnforceAccountType account true)
    )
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
    (defun UC_GuardProtocol:string (g:guard)
        (typeof-principal (create-principal g))
    )
    (defun URH_AccountCounter ()
        (format "Ouronet has {} real Accounts!"
            [(length (keys DALOS|AccountTable))]
        )
    )
    (defun URH_AccountCount:integer ()
        (length (keys DALOS|AccountTable)))
    (defun URH_AccountKeys:[string] ()
        (keys DALOS|AccountTable))
    (defun UR_StoaLedger:[string] (stoa:string)
        (with-default-read DALOS|KadenaLedger stoa
            { "dalos"    : [BAR] }
            { "dalos"    := d }
            d
        )
    )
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
        (let
            (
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
    (defun UR_UsagePrice:decimal (action:string)
        (at "price" (read DALOS|PricesTable action ["price"]))
    )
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
        (let
            (
                (temp (read DALOS|PropertiesTable DALOS|INFO ["elite-id-set"]))
            )
            (if (= temp {}) [] (at "elite-id-set" temp))
        )
    )
    (defun URC_IzEliteAurynClass:bool (id:string)
        (and (!= id BAR) (contains id (UR_EliteIdSet)))
    )
    (defun UR_EliteTotal:decimal (account:string)
        (let
            (
                (temp (read DALOS|AccountTable account ["elite-total"]))
            )
            (if (= temp {}) 0.0 (at "elite-total" temp))
        )
    )
    (defun UR_EliteChokePointLive:bool ()
        (let
            (
                (temp (read DALOS|PropertiesTable DALOS|INFO ["elite-choke-point"]))
            )
            (if (= temp {}) true (at "elite-choke-point" temp))
        )
    )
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
    (defun URC_IgnisGasDiscount:decimal (account:string)
        (URC_GasDiscount account false)
    )
    (defun URC_StoaGasDiscount:decimal (account:string)
        (URC_GasDiscount account true)
    )
    (defun URC_GasDiscount:decimal (account:string native:bool)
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
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit stoa-price (ref-U|CT::CT_STOA_PRECISION))
        )
    )
    (defun URC_Transferability:bool (sender:string receiver:string method:bool)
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
                (if (= r-sc false)              
                    true                        
                    (if (= method true)         
                        r-mt
                        r-pasc
                    )
                )
                (if (= r-sc false)              
                    true                        
                    (if (= method true)         
                        r-mt
                        r-pbsc
                    )
                )
            )
        )
    )
    (defun UEV_NotSmartOuronetAccount (account:string)
        (enforce (not (UR_AutonomicRoles account)) "Non Smart Ouronet Accounts required for exec")
    )
    (defun UEV_StandardAccOwn (account:string)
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
        (let
            (
                (x:bool (URC_Transferability sender receiver method))
            )
            (enforce (= x true) (format "Transferability between {} and {} with {} Method is not ensured" [sender receiver method]))
        )
    )
    (defun UEV_SenderWithReceiver (sender:string receiver:string)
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
    (defun CAP_EnforceAccountOwnership (account:string)
        (if (UR_AccountType account)
            (UEV_SmartAccOwn account)
            (UEV_StandardAccOwn account)
        )
    )
    (defun XI_DeploySmartAccount (account:string guard:guard stoa:string sovereign:string public:string)
        (require-capability (DALOS|C>DEPLOY-SMART-OURONET-ACCOUNT account guard stoa sovereign))
        (insert DALOS|AccountTable account
            { "public"                      : public
            , "guard"                       : guard
            , "kadena-konto"                : stoa
            , "sovereign"                   : sovereign
            , "governor"                    : guard
            , "smart-contract"              : true
            , "payable-as-smart-contract"   : false
            , "payable-by-smart-contract"   : false
            , "payable-by-method"           : true
            , "nonce"                       : 0
            , "elite"                       : DALOS|PLEB
            , "elite-total"                 : 0.0
            , "ouroboros"                   : (UDC_BlankTrueFungible account)
            , "ignis"                       : (UDC_BlankTrueFungible account)
            }
        )
        (XI_UpdateStoaLedger stoa account true)
    )
    (defun XI_DeployStandardAccount (account:string guard:guard stoa:string public:string)
        (require-capability (SECURE))
        (with-capability (DALOS|C>DEPLOY-STANDARD-OURONET-ACCOUNT account guard stoa)
            (insert DALOS|AccountTable account
                { "public"                      : public
                , "guard"                       : guard
                , "kadena-konto"                : stoa
                , "sovereign"                   : account
                , "governor"                    : guard
                , "smart-contract"              : false
                , "payable-as-smart-contract"   : false
                , "payable-by-smart-contract"   : false
                , "payable-by-method"           : false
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
    (defun XI_ToggleAccountCreationStoa (toggle:bool)
        (require-capability (GOV|DALOS_ADMIN))
        (update DALOS|GasManagementTable DALOS|VGD
            {"account-creation-stoa" : toggle}
        )
    )
    (defun XB_UpdateOuroPrice (price:decimal)
        (P|UEV_IMC)
        (update DALOS|PropertiesTable DALOS|INFO
            {"gas-source-id-price" : price}
        )
    )
    (defun XI_UpdateSmartAccountParameters (account:string pasc:bool pbsc:bool pbm:bool)
        (require-capability (DALOS|C>CONTROL-SMART-OURONET-ACCOUNT account pasc pbsc pbm))
        (update DALOS|AccountTable account
            {"payable-as-smart-contract"    : pasc
            ,"payable-by-smart-contract"    : pbsc
            ,"payable-by-method"            : pbm}
        )
    )
    (defun XI_RotateGovernor (account:string governor:guard)
        (require-capability (DALOS|C>ROTATE-OA_GOVERNOR account governor))
        (update DALOS|AccountTable account
            {"governor" : governor}
        )
    )
    (defun XI_RotateGuard (account:string new-guard:guard safe:bool)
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
    (defun XI_RotateStoa (account:string stoa:string)
        (require-capability (DALOS|C>ROTATE-OA-STOA account))
        (update DALOS|AccountTable account
            {"kadena-konto"                  : stoa}
        )
    )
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
    (defun XI_RotateSovereign (account:string new-sovereign:string)
        (require-capability (DALOS|S>ROTATE-OA-SOVEREIGN account new-sovereign))
        (update DALOS|AccountTable account
            {"sovereign"                        : new-sovereign}
        )
    )
    (defun XE_UpdateTreasury (type:integer tdp:decimal tds:decimal)
        (P|UEV_IMC)
        (update DALOS|PropertiesTable DALOS|INFO
            {"treasury-dispo-type"          : type
            ,"treasury-dynamic-promille"    : tdp
            ,"treasury-static-tds"          : tds}
        )
    )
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
    (defun XE_IncrementOuronetAccountNonce (account:string)
        (P|UEV_IMC)
        (with-read DALOS|AccountTable account
            { "nonce" := n }
            (update DALOS|AccountTable account { "nonce" : (+ n 1)})
        )
    )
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
    (defun XE_SetEliteIdSet (ids:[string])
        (P|UEV_IMC)
        (update DALOS|PropertiesTable DALOS|INFO
            {"elite-id-set" : ids}
        )
    )
    (defun XE_AdjustEliteTotal (account:string delta:decimal)
        (P|UEV_IMC)
        (if (UR_EliteChokePointLive)
            (let
                (
                    (new-total:decimal (+ (UR_EliteTotal account) delta))
                )
                (update DALOS|AccountTable account
                    {"elite-total" : new-total}
                )
                (XE_UpdateElite account new-total)
            )
            "Elite choke point disarmed -- the stored total is NOT tracking reality"
        )
    )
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
                (ref-coin::C_Transmit dalos-stoa migration-target-stoa-account present-stoa-balance)
                present-stoa-balance
            )
        )
    )
    (defun A_SetEliteChokePointLive (patron:string executor:string live:bool)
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
        (with-capability (DALOS|A>DEPLOY-SMART-OURONET-ACCOUNT executor guard stoa sovereign)
            (XI_DeploySmartAccount executor guard stoa sovereign public)
        )
    )
    (defun A_DeployStandardAccount (executor:string guard:guard stoa:string public:string)
        (with-capability (SECURE-ADMIN)
            (XI_DeployStandardAccount executor guard stoa public)
        )
    )
    (defun A_ToggleGasCollection (patron:string executor:string native:bool toggle:bool)
        (P|UEV_IMC)
        (CAP_EnforceAccountOwnership executor)
        (with-capability (DALOS|C>TOGGLE-GAS-COLLECTION native toggle)
            (XI_GasToggle native toggle)
        )
    )
    (defun A_ToggleAccountCreationStoa (patron:string executor:string toggle:bool)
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
        (P|UEV_IMC)
        (with-capability (GOV|DALOS_ADMIN)
            (update DALOS|AccountTable executor
                {"public"     : new-public}
            )
        )
    )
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
        (P|UEV_IMC)
        (with-capability (DALOS|C>DEPLOY-SMART-OURONET-ACCOUNT executor guard stoa sovereign)
            (XI_DeploySmartAccount executor guard stoa sovereign public)
        )
    )
    (defun C_DeployStandardAccount (executor:string guard:guard stoa:string public:string)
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


;; --- tables for 01_DALOS.pact (7 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table DALOS|PropertiesTable)
;; (create-table DALOS|GasManagementTable)
;; (create-table DALOS|PricesTable)
;; (create-table DALOS|AccountTable)
;; (create-table DALOS|KadenaLedger)

