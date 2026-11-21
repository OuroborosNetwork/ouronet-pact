;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 2 of 26
;; This is STEP 2 of 27 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-1 must have run first, including the init steps between deploys.
;; 5 source file(s), 113,575 gas measured in the REPL gas model, 328,312 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   0_Stoa/unity/0_Interfaces/01_UnityMakerV1.pact
;;   0_Stoa/unity/0_Interfaces/02_UnityVestaVaultV1.pact
;;   0_Stoa/unity/01_UNITY.pact
;;   1_SOVEREIGN/STAGE_01/2_Core/02_IGNIS.pact
;;   1_SOVEREIGN/STAGE_01/2_Core/04_BRD.pact
;;
;; TOTAL: 4 interface(s), 3 module(s), 5 table(s)
;; What it DEPLOYS, in load order:
;;   -- 0_Stoa/unity/0_Interfaces/01_UnityMakerV1.pact
;;      interface  UnityMakerV1
;;   -- 0_Stoa/unity/0_Interfaces/02_UnityVestaVaultV1.pact
;;      interface  UnityVestaVaultV1
;;   -- 0_Stoa/unity/01_UNITY.pact
;;      module     UNITY
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/02_IGNIS.pact
;;      interface  OuronetInfoV4
;;      module     IGNIS
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_01/2_Core/04_BRD.pact
;;      interface  BrandingV3
;;      module     BRD
;;      table      P|T
;;      table      P|MT
;;      table      BRD|BrandingTable
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 0_Stoa/unity/0_Interfaces/01_UnityMakerV1.pact ==============
;;<=========================================================================>
;;|| FILE  0_Stoa/unity/0_Interfaces/01_UnityMakerV1.pact
;;||
;;|| The contract between `coin` and UNITY: how a Stoa block height becomes a
;;|| Unity emission, and how that emission is minted.
;;||
;;|| WHY IT EXISTS AT ALL. Every cross-module call in this system goes through
;;|| a MODULE REFERENCE -- `(ref-coin:module{stoa-ns.fungible-v1} coin)` and
;;|| its fifteen siblings -- so that a caller couples to an interface rather
;;|| than to a module body. Before this file, `XE_Mint` and `URC_Emissions`
;;|| belonged to no interface, which meant `coin` could not reach them AT ALL
;;|| by the house pattern. The emission existed and nothing could mint it.
;;<=========================================================================>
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

    ;;<=========================================================================>
    ;;{1}  SCHEMAS
    ;;<=========================================================================>
    ;;DEFINED HERE, NOT IN THE MODULE, AND THAT IS FORCED. `URC_Emissions` returns
    ;;`object{UnityEmissionSchema}`. The repo's interface object-return rule says a function
    ;;returning a schema the IMPLEMENTING MODULE owns must stay out of the interface, because
    ;;the interface loads before the module's schemas exist. The rule's other horn is this one:
    ;;move the schema INTO the interface and the function may be declared. UNITY then writes
    ;;`object{stoa-ns.UnityMakerV1.UnityEmissionSchema}`, exactly as it already writes
    ;;`object{stoa-ns.fungible-v1.account-details}` for `details`.
    (defschema UnityEmissionSchema
        @doc "Everything a coinbase needs for one Unity block, and nothing it has to re-derive."
        unity-block-height:integer      ;;stoa height - 1,000,000
        block-emission:decimal          ;;EVERYTHING minted at this height
        stake-emission:decimal          ;;the 90% part -- lands in the Vesta Vault, CHAIN 0 ONLY
        chains:integer                  ;;chain count AT THE TIME OF COMPUTATION
        chain-emission:decimal          ;;what ONE chain credits its producer
        foundation-emission:decimal     ;;an Era's 500,000,000 premine, UNSPLIT, to the foundation
    )

    ;;<=========================================================================>
    ;;{2}  FUNCTIONS
    ;;<=========================================================================>
    ;;  [URC]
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

    ;;  [XE]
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
;;<=========================================================================>
;;|| FILE  0_Stoa/unity/0_Interfaces/02_UnityVestaVaultV1.pact
;;||
;;|| The contract between OURONET and the Unity Vesta Vault: how a Score is
;;|| bound to the vault, how staking weight is pushed into it, and how the
;;|| accrued Unity comes back out.
;;||
;;|| THE DIRECTION OF THE DEPENDENCY IS THE POINT. UNITY must not know AQP --
;;|| it deploys BETWEEN Stage 1 and Stage 2 precisely so that it cannot. AQP
;;|| and the Stage 2 Talos know UNITY, through this interface and nothing else.
;;<=========================================================================>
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

    ;;<=========================================================================>
    ;;{1}  CAPABILITIES
    ;;<=========================================================================>
    ;;DECLARED SO THAT CONFORMANCE IS MACHINE-CHECKED. A client composing a signature names
    ;;these caps directly -- `(stoa-ns.UNITY.UVV|COLLECT "my-account")` -- so their SHAPE is
    ;;part of the public contract even though a capability cannot be acquired through a modref.
    ;;Declaring them here means a parameter list that drifts breaks the load rather than
    ;;breaking a wallet.
    ;;
    ;;`UVV|NATIVE-AUTOMATIC` IS NOT HERE, ON PURPOSE. It owns the vault's Unity pot and its
    ;;only protection is that nothing outside the module can acquire it. Exporting it would be
    ;;exporting the key to the rewards.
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

    ;;<=========================================================================>
    ;;{2}  FUNCTIONS
    ;;<=========================================================================>
    ;;  [UR] -- the vault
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

    ;;  [UR] -- the participant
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

    ;;  [URH] -- the heavy audit
    (defun URH_UVV|ScoreAudit:object ()
        @doc "A read-only reconciliation of the vault against its own invariants: weight drift \
            \ between the participants and the vault total, and books-drift between \
            \ `unity-supply` and the summed exact claims. \
            \ \
            \ HEAVY, AND NEVER ON A WRITE PATH. It iterates every participant. It exists to be \
            \ asserted against in tests and read by an operator, not to be called by code."
    )

    ;;  [XB]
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

    ;;  [XE]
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

    ;;  [A]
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

    ;;  [C]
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

    ;;THE INTER-MODULE CONTRACT. `coin` must be able to call UNITY's mint from `coinbase`, and
    ;;`coinbase` HAS NO SIGNER -- so the gate cannot be a signature. OuronetPolicyV2's guard
    ;;chain is satisfied by a CAPABILITY GUARD being in scope on the call stack, which is exactly
    ;;what `(with-capability (UNITY|MINT) (UNITY::XE_Mint ...))` provides. IMC is direction-
    ;;agnostic; nothing in it cares which module is "forward".
    (implements ouronet-ns.OuronetPolicyV2)
    (implements stoa-ns.fungible-v1)
    (implements stoa-ns.fungible-xchain-v1)
    (implements stoa-ns.stoic-fungible-v1)
    (implements stoa-ns.stoic-bulk-fungible-v2)
    ;;UNITY'S OWN TWO. The four above are the carried fungible surface; these are what makes
    ;;this module UNITY rather than another fungible. They are SEPARATE because their consumers
    ;;are separate -- `coin` binds the Maker and must not be made to know about a vault, while
    ;;Ouronet's Stage 2 binds the Vault and has no business minting.
    (implements stoa-ns.UnityMakerV1)
    (implements stoa-ns.UnityVestaVaultV1)


    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;<=========================================================================>
    ;;
    ;;THE SAME KEYSETS AS `coin`, deliberately. Two modules sit on the
    ;;coinbase path; ONE key governs them. That removes the only genuine advantage the
    ;;in-module variant had -- a single governance surface -- at no cost.
    (defconst STOA|MasterOne                        "stoa-ns.stoa_master_one")
    (defconst STOA|MasterTwo                        "stoa-ns.stoa_master_two")
    (defconst STOA|MasterThree                      "stoa-ns.stoa_master_three")
    (defconst STOA|MasterFour                       "stoa-ns.stoa_master_four")
    (defconst STOA|MasterFive                       "stoa-ns.stoa_master_five")
    (defconst STOA|MasterSix                        "stoa-ns.stoa_master_six")
    (defconst STOA|MasterSeven                      "stoa-ns.stoa_master_seven")

    ;;{G4}  capabilities
    ;;<=========================================================================>
    (defcap GOVERNANCE ()
        (compose-capability (GOV|STOA_MASTERS))
    )
    (defcap GOV|STOA_MASTERS ()
        @event
        ;;SECURE IS COMPOSED SO THE `W_` WRITERS BELOW THIS PATH ARE REACHABLE. Every writer
        ;;is SECURE-gated without exception (StoicSyntax Sec7.18), so a capability that leads
        ;;to a write must carry SECURE or the write is unreachable rather than merely
        ;;unauthorised.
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

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;<=========================================================================>
    ;;
    ;;WHY UNITY CARRIES THIS AT ALL. `coin.coinbase` calls into UNITY to mint, and a coinbase has
    ;;no signer, so the gate has to be satisfiable from the CALL STACK rather than from a
    ;;signature. A `create-capability-guard` is exactly that: `coin` registers a guard built from
    ;;its own capability, and `(with-capability (coin.UNITY|MINT) (UNITY::...))` satisfies it.
    ;;
    (defun P|Info ()                                    (at 0 ["InterModulePolicies"]))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{ouronet-ns.OuronetPolicyV2.P|S})
    (deftable P|MT:{ouronet-ns.OuronetPolicyV2.P|MS})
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
    ;;<=========================================================================>
    ;;THE CRITICAL MIRROR -- a SECOND inter-module chain, for the one guard that must never
    ;;change.
    ;;
    ;;WHY TWO CHAINS AND NOT ONE. Three functions here are reachable from other modules, and
    ;;they do not deserve the same treatment:
    ;;
    ;;  XE_Mint              `coin.coinbase` calls it. A wrong or missing guard means NO BLOCK
    ;;                       PRODUCTION, and a spurious one means uncontrolled minting. It must
    ;;                       be fixed before the chain runs and never movable afterwards.
    ;;  XB_UVV|Sync          whichever module pushes Score weights -- which may legitimately be
    ;;                       replaced as the scoring side evolves.
    ;;  XE_UVV|LinkScore     the Stage 2 Talos orchestrator, likewise.
    ;;
    ;;ONE SEALED CHAIN FORCED THE WORST CASE ON ALL THREE. Sealing to protect the mint also
    ;;froze the other two for ever -- and because `A_SealImp` is irreversible in both directions,
    ;;sealing before the Talos guard was registered would have left the vault unlinkable to any
    ;;Score, permanently, by anyone. That is a deploy-ordering trap with no recovery.
    ;;
    ;;SO THE LATCH IS SCOPED TO WHAT NEEDS IT. This chain holds the mint's guard and seals
    ;;one-way; the ordinary `P|` chain below keeps its standard, mutable behaviour for
    ;;everything else. The interface surface is untouched -- `OuronetPolicyV2` sees exactly the
    ;;`P|` functions it declares, and this mirror is additional.
    ;;<=========================================================================>
    (defun P|UEV_IMC-Critical ()
        @doc "The gate on UNITY's CRITICAL surface -- today, the mint and nothing else. \
            \ \
            \ Succeeds if ANY guard in the critical chain is satisfied. Same mechanics as \
            \ `P|UEV_IMC`: satisfied from the CALL STACK rather than from a signature, because \
            \ a coinbase has no signer to offer."
        (let
            (
                ;;FULLY QUALIFIED. UNITY lives in `stoa-ns`, so a bare `U|G` would resolve to
                ;;`stoa-ns.U|G`, which does not exist. The guard helpers are Ouronet's.
                (ref-U|G:module{ouronet-ns.OuronetGuardsV2} ouronet-ns.U|G)
            )
            (ref-U|G::UEV_Any (P|UR_CriticalIMP))
        )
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
        (let
            (
                ;;FULLY QUALIFIED. UNITY lives in `stoa-ns`, so a bare `U|G` resolves to
                ;;`stoa-ns.U|G`, which does not exist. The guard helpers are Ouronet's.
                (ref-U|G:module{ouronet-ns.OuronetGuardsV2} ouronet-ns.U|G)
            )
            (ref-U|G::UEV_Any (P|UR_IMP))
        )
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

    ;;<=========================================================================>
    ;;{3}  CST
    ;;<=========================================================================>
    ;;THE CRITICAL CHAIN'S OWN TABLE. Deliberately a PLAIN table of this module's own, not a
    ;;second use of `P|MT`: the interface owns `P|T`/`P|MT` and their semantics, and overloading
    ;;them would make a standard reader of `OuronetPolicyV2` report a chain that is not the one
    ;;actually gating the mint.
    (deftable UNITY|CriticalIMP:{ouronet-ns.OuronetPolicyV2.P|MS})
    ;;<=========================================================================>
    ;;{GEN-EMISSION-BEGIN}
    ;;<=========================================================================>
    ;;{U}  UNITY EMISSION -- the seven-fold camel, in closed form
    ;;
    ;;  GENERATED by REPL/tools/_unityemission.py. DO NOT EDIT BY HAND: every
    ;;  constant below is a 40-decimal seed or an apex residual, this code mints
    ;;  for ever and has no kill switch, and a single transposed digit in an apex
    ;;  changes one block in every 637 for the life of the chain.
    ;;
    ;;  A block's reward is  100 + AREA_RATIO * height(block).  `height` is a camel
    ;;  fractal: 15 wedges (A..O) composed seven-at-a-time into 15 camel grades
    ;;  (PU..W). Locating a block is a DESCENT of at most 9 levels through a fixed
    ;;  table -- constant time, no recursion, no iteration over data. That shape is
    ;;  the only reason this curve can live in Pact.
    ;;
    ;;  NODE INDEX SPACE: wedges A..O are 0..14, camels PU..W are 15..29, so
    ;;  "is this a wedge?" is the single test (< node 15).
    ;;<=========================================================================>

    ;;ERA -- 7^7 * 637 blocks. One White camel; the curve repeats identically after it.
    (defconst UNITY|ERA:integer                  524596891)
    ;;PURPLE -- blocks in the smallest interval, and the unit the descent locates. A
    ;;block's position splits into (which interval, where inside it) by dividing by this.
    (defconst UNITY|PURPLE:integer               637)
    (defconst UNITY|PREMINE:decimal              500000000.0)
    (defconst UNITY|ERA-EMISSION:decimal         99999500000000.0)
    ;;THE ROUNDING RESIDUE OF A WHOLE ERA, so the total is EXACT rather than nearly
    ;;right.
    ;;
    ;;Every block floors to 12 decimals, and A SUM OF FLOORS IS NOT THE FLOOR OF A SUM:
    ;;524,596,891 blocks each shed up to 1e-12, so the curve lands 0.000262297788 short
    ;;of 99,999,500,000,000. The figure is measured exhaustively -- every block of a
    ;;full Era summed -- by `_unityera.py --verify`, which re-derives it in minutes.
    ;;
    ;;Two properties make it usable rather than merely known: it is exactly
    ;;representable at 12 decimals, so paying it introduces no new rounding; and the
    ;;curve repeats identically every Era, so one constant closes every Era for ever.
    (defconst UNITY|ERA-DUST:decimal             0.000262297788)
    ;;THE PEAK, by exhaustive argmax over a full Era: one block, no ties. Declared
    ;;because it is a published figure, and a reader should be able to check it against
    ;;the contract rather than against a document.
    (defconst UNITY|PEAK-BLOCK:integer           101230320)
    (defconst UNITY|PEAK-REWARD:decimal          363280.028626142501)
    ;;WHERE THE RESIDUE IS PAID: AT THE TIP -- the single highest-paying block of an
    ;;Era.
    ;;
    ;;The Era total is identical wherever one constant is added, so the only question is
    ;;where the correction can be SEEN. THE CAMEL IS SYMMETRIC AT ITS TAILS: block 1 and
    ;;block 524,596,891 both pay 100.004552323460, and block 2 and block 524,596,890
    ;;both pay 100.013656970381. A residue parked on an Era's last block is therefore
    ;;INDISTINGUISHABLE from the ordinary curve -- nothing in the value would reveal it.
    ;;The peak is the one block in 524,596,891 whose value is unique, so a correction
    ;;placed there is self-evident to anyone reading the chain.
    ;;
    ;;`UC_UnityEmission` is the CURVE and returns the published peak figure either way.
    ;;Only `UC_UnityBlockTotal` -- what is actually MINTED -- carries the residue.
    ;;
    ;;KEYED ON THE INDEX, NEVER ON A REWARD VALUE. The original Go implementation fires
    ;;its closing dust correction by testing `BR == HighestComputedBR`, a constant that
    ;;is NOT the maximum, so it fires at the wrong block. Locating a position by
    ;;comparing decimals is the bug -- and here it would be a tempting one, because the
    ;;tip genuinely IS identifiable by value. Use the index.
    ;;DERIVED, not a second literal. `UNITY|PEAK-BLOCK` is a FACT about the curve;
    ;;`UNITY|DUST-BLOCK` is the DECISION to pay the residue there. Writing the decision
    ;;in terms of the fact says exactly that, and means the two can never drift apart
    ;;by someone editing one of two identical literals.
    (defconst UNITY|DUST-BLOCK:integer           UNITY|PEAK-BLOCK)
    ;;START-BR -- the curve's floor. A block pays this PLUS the scaled height, so the
    ;;very first and very last blocks of an Era pay almost exactly this.
    (defconst UNITY|START-BR:decimal             100.0)
    (defconst UNITY|DECIMALS:integer             12)
    ;;The three 40-decimal seeds (Cryptoplasm-Core BlockChainParameters.go).
    (defconst UNITY|BASE-AREA:decimal            0.7412804842563701273935785745772150152399)
    (defconst UNITY|BASE-HEIGHT:decimal          1.4825609685127402547871571491544300304798)
    (defconst UNITY|AREA-RATIO:decimal           0.0061411618911384368190200232738753822284)

    ;;SPAN -- how many 637-block intervals each node covers. A WEDGE is one interval by
    ;;definition, so the first fifteen entries are 1; a camel grade covers seven times
    ;;its child, so the rest climb 1,7,49,...,823543. The descent uses this to decide
    ;;whether a block falls inside a run or past it: `span = SPAN[child] * count`.
    (defconst UNITY|SPAN:[integer]
        [1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 7 7 49 49 343 343 2401 2401 16807 16807 117649 117649 823543]
    )
    ;;RISE -- how far the curve has climbed (or fallen) by the END of each node, relative
    ;;to where it started. THIS IS WHAT MAKES THE DESCENT CONSTANT TIME: stepping over a
    ;;run of entire sub-camels adds `count * RISE[child]` in one multiplication instead
    ;;of summing their millions of blocks. Negative for the DOWN grades (PD, ID, BD, ...),
    ;;which is why the camel returns to its floor at an Era's end.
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
    ;;PEAK-INDEX -- where each wedge's apex sits inside its 637 blocks, 1-based. It is
    ;;the branch point of `UC_UnityWedgeValue`: below it the wedge rises, at it the value
    ;;is the stored apex, above it the wedge falls.
    (defconst UNITY|PEAK-INDEX:[integer]
        [626 72 474 448 157 339 357 465 417 410 380 414 381 508 191]
    )
    ;;APEX -- the value AT each wedge's peak index. Not computed from the rise/fall lines:
    ;;it is the RESIDUAL that makes the wedge's total area come out exactly right, which
    ;;is why it is a stored constant rather than a formula.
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
    ;;WEDGE-RISE -- each wedge's net height change end to end. Positive wedges climb,
    ;;negative ones fall; the falling branch of `UC_UnityWedgeValue` adds it so the wedge
    ;;lands at the right height for whatever follows.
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
    ;;RUNS -- the camel tree itself. One row per grade PU..W, in the order PU,PD,IU,ID,
    ;;BU,BD,GU,GD,YU,YD,OU,OD,RU,RD,W, each an ordered list of `[child count]` pairs
    ;;meaning "then `count` copies of node `child`". Every grade is exactly seven camels
    ;;of the grade below, spread across these runs. Row 15 (W) is a whole Era.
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
    ;;{GEN-EMISSION-END}
    ;;<=========================================================================>
    ;;THE FEE ACCOUNTS. Written BELOW the generated region on purpose: these five constants were
    ;;first placed next to UNITY|DECIMALS, which sits INSIDE `{GEN-EMISSION-BEGIN}`/`{END}`, and
    ;;the next `_unityemission.py --write` would have deleted them without a word -- taking the
    ;;escrow and vault account identities with it. The generator's staleness check is what caught
    ;;that. Nothing hand-written belongs between those markers.
    ;;
    ;;THE HOME CHAIN. The Vesta Vault lives on chain 0, so a fee taken anywhere else cannot be
    ;;injected where it is taken -- the entire escrow mechanism exists to answer that.
    (defconst UNITY|HOME-CHAIN:string            "0")
    ;;
    ;;THE ESCROW POT, capability-guarded so no key can ever reach it. EVERY Unity fee lands
    ;;here, on every chain. Chain 0's is drained by the vault's `inject`; the others are carried
    ;;to chain 0 by cross-chain traffic first.
    ;;
    ;;EACH IS THE SAME STRING ON EVERY CHAIN, AND THAT IS THE POINT. A capability guard hashes
    ;;the module, the capability name and its arguments; the chain is NOT an input, so all twenty
    ;;chains derive the identical account. The BALANCES are per-chain, because each chain has its
    ;;own `coin-table` and the same key names a different row on each. One name, twenty
    ;;independent pots, nothing to initialise per chain, and no way for two chains to disagree
    ;;about where the fees went.
    (defconst UNITY|ESCROW-GUARD:guard           (create-capability-guard (UNITY|ESCROW)))
    (defconst UNITY|ESCROW-POOL:string           (create-principal UNITY|ESCROW-GUARD))
    (defschema UnitySealSchema
        @doc "A one-way latch over the inter-module guard chain."
        sealed:bool
    )
    (deftable UNITY|SealTable:{UnitySealSchema})
    ;;<=========================================================================>
    (defconst UNITY|GENESIS-STOA-HEIGHT:integer     1000000)
    (defconst UNITY|FOUNDATION:string               "stoa-foundation")
    ;;`UnityEmissionSchema` USED TO BE DEFINED HERE and now lives in `stoa-ns.UnityMakerV1`.
    ;;That is forced, not stylistic: `URC_Emissions` returns it, and a function returning a
    ;;schema the IMPLEMENTING MODULE owns cannot be declared in an interface at all -- the
    ;;interface loads before the module's schemas exist. Moving the schema into the interface
    ;;is the other horn of that rule, and it is the same shape as `details` already returning
    ;;`object{stoa-ns.fungible-v1.account-details}`.
    ;;<=========================================================================>
    ;;  THE FUNGIBLE SURFACE -- carried from `coin` (00_StoaSandbox/coin.pact).
    ;;  90 of coin's 207 definitions, closed under reference. The rest are absent
    ;;  deliberately:
    ;;    UrStoa VAULT   -- the MODEL for Unity's own vault, adapted, never inherited
    ;;    UrStoa TOKEN   -- Unity has NO UR-companion token at all
    ;;    GAS            -- Unity is not the gas token; STOA is
    ;;    chain-level    -- coinbase/genesis/remediate/allocations belong to `coin`
    ;;    STOA emission  -- wall-clock, chain-count immune; Unity's is BLOCK-indexed
    ;;<=========================================================================>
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
    (deftable coin-table:{coin-schema})             ;;<ORIGINAL>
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
    ;;
    (defconst MAX_BULK_BATCH                        5000
        "Maximum recipients per bulk transfer call"
    )

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  true / composes only true
    ;;<=========================================================================>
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

    ;;{C3}  custom, composing
    (defcap CREDIT (receiver:string)
        @doc "Capability for managing crediting operations"
        ;;SECURE IS COMPOSED HERE, not only in X_TRANSFER. DEBIT and CREDIT are the two
        ;;capabilities that gate the balance writers, and they are acquired DIRECTLY on
        ;;paths that never touch X_TRANSFER -- the cross-chain steps are exactly that.
        ;;Relying on the composing parent to supply SECURE made the writers reachable on
        ;;the local path and unreachable on the cross-chain one.
        (compose-capability (SECURE))
        (enforce (!= receiver "") "valid receiver")
    )
    ;;
    ;;<=========================================================================>
    ;;CAPABILITIES
    (defcap UPDATE-LOCAL-SUPPLY:bool ()
        @doc "Required for Local Supply Update"
        ;;SECURE IS COMPOSED SO THE `W_` WRITERS BELOW THIS PATH ARE REACHABLE. Every writer
        ;;is SECURE-gated without exception (StoicSyntax Sec7.18), so a capability that leads
        ;;to a write must carry SECURE or the write is unreachable rather than merely
        ;;unauthorised.
        (compose-capability (SECURE))
        true
    )
    (defcap ROTATE (account:string)
        @doc "Autonomously managed capability for guard rotation"
        @event
        ;;SECURE IS COMPOSED SO THE `W_` WRITERS BELOW THIS PATH ARE REACHABLE. Every writer
        ;;is SECURE-gated without exception (StoicSyntax Sec7.18), so a capability that leads
        ;;to a write must carry SECURE or the write is unreachable rather than merely
        ;;unauthorised.
        (compose-capability (SECURE))
        true
    )
    (defcap UNITY|XE>MINT:bool (account:string amount:decimal)
        @doc "Gate for the inter-module MINT. Holds every check `XE_Mint` needs, so the \
            \ defun body is writes only."
        @event
        ;;SECURE IS COMPOSED SO THE `W_` WRITERS BELOW THIS PATH ARE REACHABLE. Every writer
        ;;is SECURE-gated without exception (StoicSyntax Sec7.18), so a capability that leads
        ;;to a write must carry SECURE or the write is unreachable rather than merely
        ;;unauthorised.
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
        ;;RESTORED FROM THE LIVE CHAIN 2026-11-09. This `@event` is present in the DEPLOYED coin and
        ;;was absent from this repo copy -- the single divergence between the two, found by fetching
        ;;`(at "code" (describe-module "coin"))` and diffing. Deploying the repo version as-is would
        ;;have SILENTLY REMOVED an event from a live capability, which is not a no-op: anything
        ;;watching the event stream for bulk-transfer detail would simply stop seeing it, with no
        ;;error anywhere.
        ;;
        ;;NOTHING IN THE GATE CAN SEE THIS. `_livemodules.py --diff` and the parity rule in
        ;;CLAUDE.md cover `1_SOVEREIGN/`; `00_StoaSandbox/coin.pact` is treated as a sandbox fixture
        ;;and has no parity check at all, so it drifted from the chain unnoticed. See
        ;;FINDINGS-2026-11-08.md F9.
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
                    ;;
                    (all-rcv:[string] (+ existing-rcv anew-rcv))
                    (all-amt:[decimal] (+ existing-amt anew-amt))
                    (total-rcv:integer (+ l3 l5))
                    ;;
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
                ;;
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
        ;;SECURE IS COMPOSED HERE SO THE FEE CAN BE SETTLED. `XI_UnitySettleFee` is Class 2,
        ;;and every taxed movement reaches it through this capability; without this line the
        ;;settle would be unreachable from the one place that must always perform it.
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
        ;;SECURE IS COMPOSED SO THE `W_` WRITERS BELOW THIS PATH ARE REACHABLE. Every writer
        ;;is SECURE-gated without exception (StoicSyntax Sec7.18), so a capability that leads
        ;;to a write must carry SECURE or the write is unreachable rather than merely
        ;;unauthorised.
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

    ;;{C4}  ownership / governance
    (defcap DEBIT (sender:string)
        @doc "Capability for managing debiting operations"
        ;;SECURE IS COMPOSED HERE, not only in X_TRANSFER. DEBIT and CREDIT are the two
        ;;capabilities that gate the balance writers, and they are acquired DIRECTLY on
        ;;paths that never touch X_TRANSFER -- the cross-chain steps are exactly that.
        ;;Relying on the composing parent to supply SECURE made the writers reachable on
        ;;the local path and unreachable on the cross-chain one.
        (compose-capability (SECURE))
        (enforce-guard (UR_Guard sender))
        (enforce (!= sender "") "valid sender")
    )

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.0}  non-canon names [interface-mandated]
    ;;<=========================================================================>
    ;;
    ;;Protection: Class 3 — Custom: UPDATE-LOCAL-SUPPLY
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
    ;;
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
    ;;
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
    ;;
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
                        ;;WHAT LEAVES is the receiver's net plus whatever is being carried to the
                        ;;vault. A fee injected at home never leaves and is not counted here.
                        (X_UpdateLocalSupply (+ (- amount fee) carried) false)
                        (yield
                            (UDC_AcrossData receiver receiver-guard (- amount fee) here carried)
                            target-chain
                        )
                        ;;A STEP RETURNS ITS LAST FORM, and `yield` returns the yielded OBJECT --
                        ;;which fails the `:string` the interface declares the moment anything
                        ;;calls this in a typed position.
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
                    ;;Anything carried is vault money and this is chain 0, so inject it. On the
                    ;;0 -> n direction nothing is ever carried and this is a no-op.
                    (if (> carried 0.0) (XI_UVV|Receive carried) "nothing carried")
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
                    ;;Everything arrives here; the carried part STAYS as vault money and the
                    ;;receiver's net moves on, so chain 0 nets the carried sum.
                    (X_UpdateLocalSupply carried true)
                    (if (> carried 0.0) (XI_UVV|Receive carried) "nothing carried")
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

    ;;{5.1}  Construct [UDC]
    ;;<=========================================================================>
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

    ;;{5.2}  Compute [UC]
    ;;<=========================================================================>
    ;;{U}  UNITY EMISSION -- the closed form (the FUNCTIONS; the constants above are
    ;;     GENERATED by REPL/tools/_unityemission.py).
    ;;
    ;;  A block's reward is  100 + AREA-RATIO * height(block).  `height` is a camel
    ;;  fractal: fifteen 637-block wedges (A..O) composed seven-at-a-time into fifteen
    ;;  camel grades (PU..W), one White camel spanning an Era of 7^7 * 637 blocks.
    ;;
    ;;  LOCATING A BLOCK IS A DESCENT, not a walk. At most nine levels, each a scan of
    ;;  a fixed table of at most fifteen runs, and every step adds the PRECOMPUTED total
    ;;  rise of an entire sub-camel rather than summing its blocks. Constant time, no
    ;;  recursion, no iteration over data -- which is the only reason this curve fits in
    ;;  Pact at all, and why one block costs ~216 gas.
    ;;
    ;;  TOTAL BY CONSTRUCTION: every branch RETURNS, none enforces. That is the invariant
    ;;  the coinbase path needs -- with no kill switch, an abort in the mint stops block
    ;;  production.
    ;;<=========================================================================>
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
        ;;`UEV_BulkReceiversNotSender` already refuses a leg back to the sender, so no leg can
        ;;be a self-move and every one is taxed. The sender is passed to BOTH slots rather than
        ;;threading the receiver list purely so this reads as the same rule as everywhere else;
        ;;see `UC_UnityTransferFee` for why self-moves are untaxed.
        (map (lambda (a:decimal) (UC_UnityVolumetricTax a)) amounts)
    )
    (defun UC_UnityNetAmounts:[decimal] (amounts:[decimal])
        @doc "Each bulk leg's amount less its own fee -- what the receivers actually get."
        (zip (-) amounts (UC_UnityBulkFees amounts))
    )

    ;;{5.3}  Read [UR/URC/URCi]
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
                ;;THE CHAIN COUNT IS READ FROM `coin`, NOT COPIED. It is the chain's own
                ;;definition of how many chains exist, and a second copy here would be a second
                ;;thing to update when the fleet grows -- with no error when somebody updates
                ;;only one of them. Reading it also means a chain-count change needs no UNITY
                ;;redeploy at all.
                (chains:integer (length coin.VALID_CHAIN_IDS))
            )
            (let
                (
                    (total:decimal      (UC_UnityBlockTotal uh))
                    (foundation:decimal (UC_UnityPremine uh))
                )
                (let
                    (
                        ;;THE FOUNDATION SHARE IS TAKEN OFF THE TOP, BEFORE THE SPLIT. An Era's
                        ;;500,000,000 premine is not mined and is not staked -- it goes whole to
                        ;;UNITY|FOUNDATION. Splitting it would hand one lucky miner 50,000,000
                        ;;for a block nobody worked harder on than any other.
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
    ;;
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
                ;;WHAT THE VAULT IS ON THE HOOK FOR IS NOT JUST `unity-supply`. Money injected
                ;;while nobody had a score is held in `zombie-rewards` -- the account holds it,
                ;;but it is not claimable yet, so it is absent from `unity-supply`. Comparing
                ;;the balance against claimable alone reports a phantom SURPLUS the size of the
                ;;limbo, which is how this metric first read -519.72 on a perfectly solvent vault.
                (owed:decimal (+ (UR_UVV|VaultSupply) (UR_UVV|ZombieRewards)))
                (held:decimal
                    (at "balance"
                        (with-default-read coin-table UVV|KONTO
                            {"balance" : 0.0} {"balance" := b} {"balance" : b})))
            )
            { "ledger"          : ledger
            , "balances"        : summed
            , "unbacked"        : (- ledger summed)
            , "vault-owed"      : owed
            , "vault-held"      : held
            , "vault-shortfall" : (- owed held) }
        )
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
    ;;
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

    ;;{5.4}  Validate [UEV/CAP]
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
        ;;1]Enforces existing account guard
        (CAP_Account account)
        (UEV_PureRotate account new-guard)
    )
    (defun UEV_PureRotate:bool (account:string new-guard:guard)
        ;;1]Allow rotation only for vanity accounts, or
        ;;  re-rotating a principal account back to its proper guard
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
    ;;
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
    ;;
    (defun UEV_ChainZero ()
        (let
            (
                (chain-id:string (at "chain-id" (chain-data)))
            )
            (enforce (= chain-id "0") "UR-STOA Operations are restricted to ChainId 0")
        )
    )

    ;;{5.5}  Write [W]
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
    (defun WW_SealTable:string (sealed:bool)
        @doc "UPSERT the one-way latch over the inter-module guard chain. Only ever written \
            \ `true`; there is no unseal, which is the whole point of the latch."
        (require-capability (SECURE))
        (write UNITY|SealTable P|I {"sealed" : sealed})
    )

    ;;{5.6}  Aux/X [XI/XE/XB]
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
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
    ;;Protection: Class 2 — SECURE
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
            ;;A ZERO FEE MUST NOT TOUCH AN ACCOUNT, and this is not a tidiness point: `XI_Credit`
            ;;REFUSES a non-positive amount, so passing a zero fee to either settlement path
            ;;aborts the whole departure. Two ordinary cases produce one -- a sub-10 transfer,
            ;;which the VTT taxes at nothing, and a same-address relocation, which is not a
            ;;transfer at all. Without these guards both were impossible to send across chains.
            (if (UC_UnityIzHomeChain (at "chain-id" (chain-data)))
                (let
                    (
                        (ignore:string (if (> fee 0.0) (XI_UVV|Receive fee) "no fee"))
                    )
                    0.0
                )
                (let
                    (
                        (ignore:string
                            (if (> fee 0.0) (XI_UnityEscrowAccrue fee) "no fee"))
                    )
                    ;;the escrow is still drained: this chain may be carrying earlier fees home
                    ;;even when THIS transfer contributed none.
                    (XI_UnityEscrowDrain)
                )
            )
        )
    )
    ;;Protection: Class 2 — SECURE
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
                (XI_UVV|Receive amount)
                (XI_UnityEscrowAccrue amount)
            )
        )
    )
    ;;Protection: Class 1 — Innate protection offered by XI_Debit, XI_Credit,
    ;;Protection:          XI_UnitySettleFee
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
            ;;RETURNS A STRING, NOT THE FEE. Every caller is a `:string` entrypoint -- `transfer`
            ;;and `transfer-create` are declared that way by `fungible-v1` -- so returning the
            ;;decimal fee here made the whole transfer surface fail its own typecheck at the
            ;;first real call. The fee is recoverable from `UC_UnityTransferFee` by anyone who
            ;;wants it, and is stated here so a client does not have to.
            (format "{} Unity moved, {} fee" [amount fee])
        )
    )
    ;;Protection: Class 2 — SECURE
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
    ;;Protection: Class 2 — SECURE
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
    ;;Protection: Class 3 — Custom: DEBIT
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
    ;;Protection: Class 3 — Custom: BULK|X>SPEND, CREDIT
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
            ;We don't want to overwrite an existing guard with the user-supplied one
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
    ;;Protection: Class 3 — Custom: BULK|X>SPEND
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
    ;;Protection: Class 3 — Custom: BULK|X>SPEND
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
    ;;Protection: Class 1 — Innate protection offered by XI_Debit, XI_BulkCreditExisting,
    ;;Protection:          XI_BulkCreditAnew, XI_UnitySettleFee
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
        ;;ONE settle across BOTH partitions, for the same reason as XI_BulkSpend.
        (XI_UnitySettleFee
            (+ (fold (+) 0.0 (UC_UnityBulkFees (at 0 amounts)))
               (fold (+) 0.0 (UC_UnityBulkFees (at 1 amounts)))))
    )
    ;;Protection: Class 1 — Innate protection offered by XI_Debit, XI_BulkCreditAnew,
    ;;Protection:          XI_BulkCreditExisting, XI_UnitySettleFee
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
            ;;ONE SETTLE FOR THE WHOLE BATCH -- this is the entire reason the bulk variant
            ;;exists. N legs produce N fees, but a single escrow credit or a single vault
            ;;injection, not N of them.
            (XI_UnitySettleFee (fold (+) 0.0 (UC_UnityBulkFees amounts)))
        )
    )

    ;;{5.7}  User [A/C]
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

    ;;<=========================================================================>
    ;;{6}  [UNITY-VESTA-VAULT Submodule]
    ;;{UVV.3}  CST
    ;;<=========================================================================>
    ;;THE VAULT'S OWN POT AND LEDGER KEY.
    (defconst UVV|VAULT-KEY:string               "UVV")
    (defconst UVV|GUARD:guard                    (create-capability-guard (UVV|NATIVE-AUTOMATIC)))
    (defconst UVV|KONTO:string                   (create-principal UVV|GUARD))
    ;;48 DECIMALS, NOT 12. Unity injects a fee from every transfer into a potentially enormous
    ;;score total. At 12 decimals `floor(small / large)` is zero, and the injection vanishes
    ;;without an error. RPS already established 48 as the precision that survives that
    ;;(CT_FVT_RPS_PREC); `coin`'s UrStoa vault uses 12 and has the bug.
    (defconst UVV|RPS-PRECISION:integer          48)
    ;;<=========================================================================>
    ;;WHAT THE UNITY VESTA VAULT IS.
    ;;
    ;;WHAT IT IS. The place Unity's transfer fees go, and the ledger that decides who is owed
    ;;what out of them. It is a reward-per-share vault: every injection raises a global
    ;;`current-rps`, and an account's claim is its score multiplied by the rps GROWTH since it
    ;;last touched the vault. That makes a payout O(1) no matter how many participants there
    ;;are -- nothing ever iterates the holders.
    ;;
    ;;IT IS MODELLED ON `coin`'s UrStoa vault AND DIFFERS IN FOUR WAYS, each deliberate:
    ;;
    ;;  1. IT ACCEPTS AN INJECTION WHEN NOBODY IS STAKED. `coin` computes
    ;;     `(/ stoa-amount vault-score)` with no zero guard, so an injection into an empty vault
    ;;     ABORTS on division by zero. Unity cannot afford that: fees arrive from ordinary
    ;;     transfers, which do not wait for the vault to have participants, and an aborting
    ;;     inject would abort the transfer that triggered it. Empty-vault injections are parked
    ;;     in `zombie-rewards` and flushed into the next injection that has somebody to pay.
    ;;     The pattern is RPS's (04_RPS.pact XI_DistributeInjectAmount), copied rather than
    ;;     re-derived.
    ;;  2. NO STAKE / UNSTAKE. Unity is not staked into this vault; weight comes from an
    ;;     external score pushed in by `XB_UVV|Sync`, so there is one score-setting path
    ;;     instead of two balance-moving ones.
    ;;  3. SCORES ARE SET ABSOLUTELY, NEVER ADJUSTED BY A DELTA. Each call re-anchors to the
    ;;     account's true current score, so a missed or doubled call cannot compound into
    ;;     permanent drift the way an accumulating delta would.
    ;;  4. 48-DECIMAL RPS, not `coin`'s 12. Unity injects a fee on every transfer into a
    ;;     potentially huge score total; at 12 decimals a small injection into a large total
    ;;     floors to zero and is silently lost. 48 is what RPS already proved necessary
    ;;     (CT_FVT_RPS_PREC).
    ;;<=========================================================================>
    (defschema UVV|VaultSchema
        @doc "The vault's single global row -- everything true of the vault as a whole."
        ;;THE DENOMINATOR. The sum of every participant's LIVE weight, and the number each
        ;;injection is divided by. Maintained incrementally: every sync moves it by a delta, and
        ;;an eject sets it to zero in one write. ZERO IS LEGAL and is exactly the case
        ;;`XI_UVV|Inject` branches on -- `coin`'s vault divides by it regardless and aborts.
        vault-score:decimal
        ;;WHAT THE VAULT OWES ITS CLAIMANTS, and what the dust sweep hands to the last of them.
        ;;Raised by every injection that has weight to divide by; lowered by exactly what each
        ;;collect pays out. The vault's ACCOUNT must hold at least this (`vault-shortfall`).
        unity-supply:decimal
        ;;REWARD PER SHARE, at 48 decimals. The running total of `injection / weight` over the
        ;;vault's life. A participant's claim is `weight x (this - the rps it last settled at)`,
        ;;which is what makes a payout O(1): nothing ever iterates the participants. 48 rather
        ;;than 12 because a small injection into a large weight floors to zero at 12 and
        ;;vanishes silently.
        current-rps:decimal
        ;;THE UNDISTRIBUTED POOL. Two quite different things land here, and both are paid out
        ;;by the next injection that has weight to divide by:
        ;;
        ;;  1. money injected while NOBODY held weight -- there was no denominator, so it waits
        ;;     here rather than aborting the transfer that produced it
        ;;  2. ROUNDING REMAINDERS. `floor(effective / weight)` cannot distribute every unit,
        ;;     and a payout floored to 12 decimals leaves a sliver behind. Both are computed
        ;;     exactly where they arise and swept in here.
        ;;
        ;;THE SECOND IS WHY THIS VAULT NEEDS NO CLAIMANT COUNTERS. `coin`'s vault leaves its
        ;;remainders inside `unity-supply`, which makes them unreachable by any ordinary collect
        ;;-- so it needs an `unclaimed-count` to spot the last claimant and hand it the lot.
        ;;Recycling the remainder at the moment it is created keeps `unity-supply` exactly equal
        ;;to the sum of outstanding claims, so there is never a residue to chase and nothing to
        ;;count. It is normal for this to sit permanently non-zero and small.
        zombie-rewards:decimal
        ;;PARTICIPANTS WITH LIVE WEIGHT -- those currently earning. Observability only: nothing
        ;;prices off it. It is exact by construction, moved one at a time by `XI_UVV|SetScore`
        ;;and zeroed outright by an eject.
        nzs-count:integer
        ;;THE AQP SCORE THIS VAULT DRAWS ITS WEIGHTS FROM, or "" when none is linked. Held as
        ;;data because the Score is issued by another module on its own schedule, so the vault
        ;;must be deployable before the thing it reads exists. `UR_UVV|IzScoreCritical` answers
        ;;from this and nothing else, so no second copy of the fact can disagree with it.
        score-id:string
        ;;THE GENERATION OF THAT LINK -- see the note below the user schema. Bumped by every
        ;;eject. A participant row carries the generation its weight belongs to, and a row from
        ;;an older generation is no longer earning.
        score-epoch:integer
    )
    (defschema UVV|UserSchema
        @doc "One participant's standing in the vault."
        ;;THIS ACCOUNT'S WEIGHT, set absolutely by `XB_UVV|Sync` -- never adjusted by a delta,
        ;;so a missed or doubled sync self-corrects instead of compounding into drift.
        ;;
        ;;READ IT THROUGH `UR_UVV|UserScore`, NOT DIRECTLY. That reader returns ZERO when the
        ;;row belongs to a retired generation (see `epoch`), which is what "this account's
        ;;weight is live" means. The raw number stays here because it is still needed to
        ;;compute what the account earned BEFORE it was retired.
        user-score:decimal
        ;;THE RPS THIS ACCOUNT WAS LAST SETTLED AT. Its unbanked claim is
        ;;`user-score x (ceiling - this)`, so moving this forward is what "banking" means.
        last-rps:decimal
        ;;ALREADY ACCRUED AND BANKED, NOT YET COLLECTED. Survives everything: a weight change, a
        ;;retirement, a re-link. Money earned under a weight genuinely held is not unearned by
        ;;anything that happens later.
        pending-rewards:decimal
        ;;THE SCORE GENERATION THIS WEIGHT BELONGS TO. Equal to the vault's `score-epoch` while
        ;;the account is live; behind it once an eject has retired the weight.
        epoch:integer
    )
    ;;<=========================================================================>
    ;;WHAT AN EPOCH IS, AND WHY ONE EXISTS AT ALL
    ;;
    ;;THE PROBLEM. Ejecting a Score must do to every participant exactly what an unstake does:
    ;;bank what it has earned, and set its weight to zero. Done directly that is a write per
    ;;participant -- unbounded, so it cannot fit in one transaction, and a half-finished eject
    ;;would leave the vault's denominator disagreeing with its rows while injections continue
    ;;to arrive against it.
    ;;
    ;;THE MECHANISM. An eject instead does two O(1) things:
    ;;
    ;;   1. it writes down the rps the generation CLOSED at, into UVV|Epoch
    ;;   2. it increments `score-epoch` and sets `vault-score` to zero
    ;;
    ;;A participant row still carries its old weight and its old `epoch`. Two readers do the
    ;;rest:
    ;;
    ;;   `UR_UVV|UserScore`    returns 0 when the row's epoch is behind the vault's, so the
    ;;                         account holds no LIVE weight and earns nothing further
    ;;   `URC_UVV|CeilingRps`  returns that generation's CLOSING rps rather than the current
    ;;                         one, so the account's claim stops growing at the moment of the
    ;;                         eject -- frozen at exactly what banking would have computed
    ;;
    ;;WHY THIS IS NOT A FICTION. `pending + weight x (ceiling - last-rps)` is the SAME NUMBER
    ;;an eager bank-and-zero would have written into the row. Future injections raise
    ;;`current-rps` but never a closed generation's ceiling, so a retired account earns nothing
    ;;more -- identical to holding a weight of zero. The row is brought into line lazily, when
    ;;the account is next touched: `XI_UVV|Settle` banks that exact figure, drops the weight to
    ;;zero and stamps the current epoch. The work is not skipped, it is deferred to the one
    ;;account it concerns, at a moment that already has to write that row anyway.
    ;;
    ;;MULTIPLE EJECTS ARE HANDLED, which is why UVV|Epoch is a TABLE and not one field. A row
    ;;left at generation 3 while the vault has reached 7 is measured against generation 3's
    ;;close, not the most recent one.
    ;;
    ;;WHAT IT COSTS. One counter cannot be kept exact this way. An eject adds `nzs` to
    ;;`dormant-claim-count`, which over-counts any live participant that happened to be owed
    ;;nothing -- a figure only a walk could know. Over-counting is the safe direction (it
    ;;SUPPRESSES the dust sweep; under-counting hands a claimant the whole vault), and
    ;;`AA_UVV|RecountClaimants` restores exactness. That function exists solely because of this
    ;;choice; an eager eject would not need it.
    ;;<=========================================================================>
    (defschema UVV|EpochSchema
        @doc "The reward-per-share at which one score generation CLOSED."
        ;;WHY A ROW PER GENERATION RATHER THAN ONE FIELD. A participant may sit untouched across
        ;;several ejects -- at generation 3 while the vault has reached 7 -- and its final
        ;;accrual must be measured against the close of ITS generation, not the most recent
        ;;one. A single "previous close" field would pay such an account for a period it did
        ;;not hold weight, or rob it of one it did.
        close-rps:decimal
    )
    (deftable UVV|Epoch:{UVV|EpochSchema})              ;;Key = the epoch number, as a string
    (deftable UVV|Vault:{UVV|VaultSchema})             ;;Key = UVV|VAULT-KEY (single row)
    ;;KEYED BY OURONET ACCOUNT, NOT BY UNITY ACCOUNT. The weight comes from an AQP Score,
    ;;which is keyed that way, so anything else would need a mapping that could drift.
    ;;
    ;;THIS DISTINCTION IS NOT COSMETIC AND HAS ALREADY COST A BUG. `UVV|SYNC` validated its
    ;;argument with `UEV_Account` -- the coin contract's ASCII charset check, meant for CHAINWEB
    ;;accounts -- while every real key here is a 162-character Unicode glyph address. The result
    ;;was that no genuine participant could ever be given a score. Every parameter on this path
    ;;is therefore named `ouronet-account`, so the next reader cannot attach the wrong validator
    ;;without the name contradicting them.
    (deftable UVV|VaultUser:{UVV|UserSchema})     ;;Key = <ouronet-account>

    ;;{UVV.4}  CAPABILITIES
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
                (ref-DALOS:module{ouronet-ns.OuronetDalosV3} ouronet-ns.DALOS)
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
        ;;THE PARTICIPANT MUST BE AN ACTIVATED OURONET ACCOUNT, and DALOS is the only thing that
        ;;can say so -- `UEV_EnforceAccountExists` reads the account's DEB and refuses anything
        ;;below 1.0. UNITY must not re-derive that test; it cannot see DALOS's table and a second
        ;;implementation of "is this account real" is a second thing to drift.
        ;;
        ;;WITHOUT THIS, ANY STRING COULD BE GIVEN WEIGHT -- and the damage is not that it earns,
        ;;it is that it can never be PAID. `C_UVV|Collect` resolves a claimant through DALOS, so
        ;;an account DALOS has never heard of accrues a share of every injection for ever and
        ;;can never collect it. The vault stays solvent -- the books are exact either way -- but
        ;;that share is stranded, and nothing in the module can ever release it: there is no
        ;;surface that writes off a claim. Measured in the harness before this existed.
        ;;
        ;;IT IS AN ENFORCE, AND THE SEC4.5 RULE AGAINST THOSE STILL HOLDS. That rule is about
        ;;enforces on GLOBAL state -- one of those fails identically for every account for ever
        ;;and cannot be repaired, because any repair write goes through the same broken check.
        ;;This one reads the state of the ONE account being scored, so a bad argument refuses
        ;;that call and nothing else.
        (let
            (
                (ref-DALOS:module{ouronet-ns.OuronetDalosV3} ouronet-ns.DALOS)
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
        )
        (compose-capability (SECURE))
    )

    ;;{UVV.5.1}  Construct [UDC]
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

    ;;{UVV.5.3}  Read [UR/URC]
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
                    ;;THE EXACT TOTAL, which is what the books are kept in. `unity-supply` must
                    ;;EQUAL this -- not merely cover it. Any excess would be stranded residue of
                    ;;the kind the old last-claimant sweep existed to chase, and its absence is
                    ;;what lets this vault do without claimant counters at all.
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
                ;;MUST BE ZERO. Non-zero means the books have drifted from the claims they
                ;;represent -- money booked as owed that no participant can claim.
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

    ;;{UVV.5.5}  Write [W]
    ;;<=========================================================================>
    ;;THE WRITERS. Raw persistence, one write site each, every one gated on SECURE
    ;;(StoicSyntax-Prefixes Sec7.18: "`W_` writers are SECURE-protected direct data writers -- all
    ;;of them, without exception" -- and they are only ever called from inside this module).
    ;;
    ;;WHY SEPARATE THEM AT ALL. Before this pass the module wrote to `coin-table` from five
    ;;different functions. Each was correct, but "where can a balance change?" had five answers
    ;;and the only way to be sure was to read all five. Now it has one answer per operation, and
    ;;an audit of the money is an audit of the four functions below.
    ;;
    ;;`P|A_Add` IS DELIBERATELY NOT HERE. It writes raw to `P|T`, exactly as the same
    ;;boilerplate does in every Ouronet module (02_IGNIS.pact `P|A_Add` is the reference). That
    ;;is standardised structural code, identical across 59 modules, and giving UNITY alone a
    ;;private variant of it would be the drift, not the fix.
    ;;
    ;;THE TWO IMC CHAINS *ARE* HERE -- `WW_ImpChain` and `WW_CriticalIMP` -- because they are
    ;;not boilerplate in this module. One of them gates block production, and "where can the
    ;;mint's gate change?" must have exactly one answer.
    ;;<=========================================================================>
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

    ;;{UVV.5.6}  Aux/X [XI/XE/XB]
    ;;
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          UVV|SYNC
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
        (P|UEV_IMC)
        (with-capability (UVV|SYNC ouronet-account new-score)
            (XI_UVV|SetScore ouronet-account (if (< new-score 0.0) 0.0 new-score))
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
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
        (P|UEV_IMC)
        (with-capability (SECURE)
            (enforce (= "" (UR_UVV|ScoreId))
                (format "UVV is already linked to Score {} -- eject it before linking another"
                        [(UR_UVV|ScoreId)]))
            (WW_UVV|Vault (+ { "score-id" : score-id } (UR_UVV|Vault)))
            (format "UVV linked to Score {}" [score-id])
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UVV|Receive:string (amount:decimal)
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
    )
    ;;Protection: Class 2 — SECURE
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
                                ;;WHAT THE RPS CAN ACTUALLY CARRY. `gained` is floored at 48
                                ;;decimals, so `gained x weight` is a shade under `effective` --
                                ;;and that shade is the first of the vault's two dust sources.
                                (gained:decimal (floor (/ effective score) UVV|RPS-PRECISION))
                            )
                            (WW_UVV|Vault
                            (+ { "current-rps"    : (+ (at "current-rps" v) gained)
                               ;;THE BOOKS RISE BY WHAT WAS DISTRIBUTED, not by what arrived.
                               ;;`gained x weight` is exactly the sum of every holder's claim
                               ;;increase, so `unity-supply` stays equal to the sum of claims.
                               , "unity-supply"   : (+ (at "unity-supply" v) (* gained score))
                               ;;...AND THE UNDISTRIBUTABLE REMAINDER STAYS IN LIMBO rather than
                               ;;being booked as owed. It is paid out by the next injection.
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
    ;;Protection: Class 2 — SECURE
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
            ;;BANK, THEN RE-ANCHOR. A stale row is retired HERE, lazily and losslessly: its
            ;;accrual is banked up to its generation's close, its weight drops to zero, and it
            ;;is stamped with the current epoch. That is why a re-link needs no loop -- the
            ;;retirement happens one account at a time, when that account is next touched.
            (let
                (
                    (stale:bool (!= (at "epoch" u) (at "score-epoch" (UR_UVV|Vault))))
                )
                (WW_UVV|User ouronet-account
                    (UDC_UVV|UserData
                        (if stale 0.0 (at "user-score" u))
                        rps
                        ;;BANKED UNROUNDED. Rounding here would quietly shave a sliver off
                        ;;every weight change; the vault rounds once, when Unity moves.
                        (URC_UVV|ClaimableExact ouronet-account)
                        (at "score-epoch" (UR_UVV|Vault))))
            )
        )
    )
    ;;Protection: Class 2 — SECURE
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
                ;;STATE BEFORE, captured before the settle moves anything. Dormancy is about
                ;;being OWED while not EARNING, so it is asked of the claim and not of the
                ;;banked balance -- an account can be owed a great deal with `pending-rewards`
                ;;still at zero, because the accrual has not been banked yet.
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
                ;;RE-STAMPED WITH THE CURRENT EPOCH. Setting a weight is exactly the act that
                ;;brings an account into the live generation, so one retired by an eject rejoins
                ;;the moment the new Score reports a value for it.
                (WW_UVV|User ouronet-account
                    (UDC_UVV|UserData new-score (at "last-rps" u) (at "pending-rewards" u)
                                      (at "score-epoch" v)))
                (WW_UVV|Vault
                    (+ { "vault-score" : (+ (at "vault-score" v) (- new-score old))
                       ;;`nzs-count` IS EXACT and stays that way: it moves by one account's
                       ;;transition at a time and an eject zeroes it outright. Nothing prices
                       ;;off it -- it exists so an operator can see how many are earning.
                       , "nzs-count"   :
                           (+ (at "nzs-count" v)
                              (- (if (> new-score 0.0) 1 0) (if (> old 0.0) 1 0))) }
                       v))
            )
        )
    )

    ;;{UVV.5.7}  User [A/C]
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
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
        (with-capability (GOV|STOA_MASTERS)
        (with-capability (SECURE)
            (let
                (
                    (v:object{UVV|VaultSchema} (UR_UVV|Vault))
                )
                ;;RECORD THE CEILING BEFORE MOVING THE EPOCH -- everything retired here measures
                ;;its final accrual against this number.
                (WW_UVV|Epoch (at "score-epoch" v) (at "current-rps" v))
                (WW_UVV|Vault
                    (UDC_UVV|VaultData
                        0.0                                 ;;no live weight remains
                        (at "unity-supply" v)               ;;...but what is owed is still owed
                        (at "current-rps" v)
                        (at "zombie-rewards" v)
                        0                                   ;;and no live scorers
                        ""                                  ;;linked to nothing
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
        (with-capability (UVV|INJECT amount)
            ;;UNTAXED, AND DELIBERATELY SO. A fee on a gift to the vault would be injected into
            ;;that same vault a moment later -- circular, and it would be counted twice.
            (with-capability (DEBIT unity-account)
                (XI_Debit unity-account amount)
            )
            (XI_UVV|Receive amount)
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
        (with-capability (UVV|COLLECT ouronet-account)
            (let
                (
                    (exact:decimal (URC_UVV|ClaimableExact ouronet-account))
                    (owed:decimal (URC_UVV|Claimable ouronet-account))
                    (ref-DALOS:module{ouronet-ns.OuronetDalosV3} ouronet-ns.DALOS)
                )
                (if (> owed 0.0)
                    (let
                        (
                            (payment-account:string (ref-DALOS::UR_AccountStoa ouronet-account))
                        )
                        ;;VALIDATE BEFORE ANY WRITE. On chain a failed enforce aborts the whole
                        ;;transaction, so the order is invisible there -- but the canon puts
                        ;;checks ahead of writes precisely so no reading of the code has to rely
                        ;;on rollback for its safety.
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
                            (+ { ;;THE CLAIM IS EXTINGUISHED IN FULL, including the sliver too
                                 ;;small to pay, so the books never drift from the claims.
                                 "unity-supply"   : (- (UR_UVV|VaultSupply) exact)
                                 ;;...AND THAT SLIVER IS RECYCLED rather than stranded. It never
                                 ;;left the vault's account, so it is findable again.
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

;; ===== 1_SOVEREIGN/STAGE_01/2_Core/02_IGNIS.pact ===================

;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; IgnisCollectorV4: already deployed and unchanged -- see LIVE_INTERFACES


;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface OuronetInfoV4
    @doc "Holds Information Schemas"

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
    ;;  SCHEMAS
    ;;
    (defschema ClientInfo
        pre-text:[string]
        post-text:[string]
        ignis:object{ClientIgnisCosts}
        stoa:object{ClientStoaCosts}
        output:list
    )
    (defschema ClientIgnisCosts
        ignis-discount:decimal
        ignis-full:decimal
        ignis-need:decimal
        ignis-text:string
    )
    (defschema ClientStoaCosts
        stoa-discount:decimal
        stoa-full:decimal
        stoa-need:decimal
        stoa-split:[decimal]
        stoa-targets:[string]
        stoa-text:string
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
    ;;
    ;;  [UDC] Functions
    ;;
    (defun OI|UDC_ClientInfo:object{ClientInfo} (a:[string] b:[string] c:object{ClientIgnisCosts} d:object{ClientStoaCosts} e:list))
    (defun OI|UDC_ClientIgnisCosts:object{ClientIgnisCosts} (a:decimal b:decimal c:decimal d:string))
    (defun OI|UDC_ClientStoaCosts:object{ClientStoaCosts} (a:decimal b:decimal c:decimal d:[decimal] e:[string] f:string))
        ;;
    (defun OI|UDC_FullStoaCosts:object{ClientStoaCosts} (kfp:decimal))
    (defun OI|UDC_StoaCosts:object{ClientStoaCosts} (patron:string kfp:decimal))
    (defun OI|UDC_NoStoaCosts:object{ClientStoaCosts} ())
    (defun OI|UDC_DynamicStoaCost:object{ClientStoaCosts} (patron:string kfp:decimal))
        ;;
    (defun OI|UDC_IgnisCosts:object{ClientIgnisCosts} (patron:string ifp:decimal))
    (defun OI|UDC_NoIgnisCosts:object{ClientIgnisCosts} ())
    (defun OI|UDC_DynamicIgnisCost:object{ClientIgnisCosts} (patron:string ifp:decimal))
    ;;{5.2}  Compute [UC]
    ;;
    ;;
    ;;  [UC] Functions
    ;;
    (defun OI|UC_IfpFromOutputCumulator:decimal (input:object{IgnisCollectorV4.OutputCumulator}))
    (defun OI|UC_ShortAccount:string (account:string))
    (defun OI|UC_ConvertPrice:string (input-price:decimal))
    (defun OI|UC_FormatIndex:string (index:decimal))
    (defun OI|UC_FormatTokenAmount:string (amount:decimal))
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    ;;
    ;;  [UR] Functions
    ;;
    (defun OI|UR_StoaTargets:[string] ())
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]

)

(module IGNIS GOV
    @doc "IGNIS — the virtual-chain gas collector, implementing IgnisCollectorV3 and \
        \ OuronetInfoV2. It compresses and primes OutputCumulators into per-interactor \
        \ charges, splitting a GAS_QUARTER cut between smart-account interactors and the \
        \ principal; XE_CollectIgnis debits the patron and credits collectors via DALOS balance \
        \ updates, while STOA collection splits native STOA 10/20/30/40 across \
        \ Demiourgos/Dalos/maintenance/Ouroboros. Also hosts shared cost/format helpers and \
        \ the DALOS per-op tier cost readers."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements IgnisCollectorV4)
    (implements OuronetInfoV4)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_IGNIS                              (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|IGNIS_ADMIN)))
    (defcap GOV|IGNIS_ADMIN ()                          (enforce-guard GOV|MD_IGNIS))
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
    ;;
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    ;;{P4}  capabilities
    (defcap P|IGNIS|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|IGNIS|CALLER))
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
        (with-capability (GOV|IGNIS_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|IGNIS_ADMIN)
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
        (with-capability (GOV|IGNIS_ADMIN)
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
        (with-capability (GOV|IGNIS_ADMIN)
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
                (mg:guard (create-capability-guard (P|IGNIS|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    (defconst STOAPREC                                  (CT_StoaPrec))
    ;;
    (defconst DALOS|SC_NAME
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|DALOS|SC_NAME)
        )
    )
    (defconst OUROBOROS|SC_NAME
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|OUROBOROS|SC_NAME)
        )
    )
    (defconst GAS_QUARTER 0.25)
    ;;
    ;;  IGNIS COST REHAUL (owner batch 2026-09-05) — THE single home of every pricing constant.
    ;;  1 ignis = 1 USD/EUR cent (hard peg). Everyone reads these via UC_IgnisWeight /
    ;;  UC_IgnisDeter; no module keeps local GAS|/deter constants. Adding a new op later
    ;;  means adding its key here (IGNIS module upgrade) — accepted trade-off for one
    ;;  manageable location. Source of values: OWNER_DECISIONS in
    ;;  REPL/_ignis_deter_worksheet.py == OuronetInformational/IGNIS-PRICING/IGNIS-DETER-WORKSHEET.md.
    ;;
    (defconst IG|WEIGHTS
        {"tx"         : 1.0
        ,"ins"        : 3.0
        ;;update granularity CALIBRATED (substage 6, REPL/Kursan/IGNIS-bucket-calibration.repl):
        ;;measured 5-field vs 1-field update = 2.08x, but the original ceil(fields/2) model
        ;;predicted 3.0x — updates have a HIGH fixed base and a small marginal per field, so the
        ;;divisor moved 2 -> 4 (ceil(fields/4) => 1 field=1, 5 fields=2, ratio 2.0 ~= measured).
        ,"upd-per-4f" : 1.0
        ,"xcall"      : 2.0
        ,"w-s"        : 1.0
        ,"w-m"        : 2.0
        ,"w-l"        : 3.0
        ,"w-xl"       : 5.0
        ;;read multipliers CALIBRATED against measured Pact gas (substage 6,
        ;;REPL/Kursan/IGNIS-bucket-calibration.repl): measured M/L/XL vs S = 2.4 / 5.4 / 9.4.
        ;;The original 1/1/2/3 guess was far too flat — a big row costs nearly as much to read
        ;;as to write. Write multipliers measured 1.72/3.28/5.36 vs model 2/3/5 => kept as-is.
        ,"r-s"        : 1.0
        ,"r-m"        : 2.0
        ,"r-l"        : 5.0
        ,"r-xl"       : 9.0
        ,"wipe-nonce" : 5.0
        ,"frag-nonce" : 100.0}
    )
    ;;
    ;;  IG|LEGS — named INTERNAL write legs charged inside XI_/XB_ writers. These are NOT client
    ;;  ops: one user operation adds several of them (stake a token -> write a tracker slot AND
    ;;  bump a total), so a composed op's price is its own price plus whichever legs it touches.
    ;;  Kept separate from the other two maps ON PURPOSE — IG|DETER is deterrence, IG|COMPONENTS
    ;;  is per-CLIENT-OP work, IG|LEGS is per-WRITE work. Values below are exactly what these
    ;;  sites charged as hardcoded tiers before centralisation (medium 3 / biggest 5), so lifting
    ;;  them here moved no price; from now on a leg is retuned HERE, not hunted for in AQP.
    ;;
    (defconst IG|LEGS
        {"tracker-write-tf"          : 3.0
        ,"tracker-write-of"          : 3.0
        ,"tracker-write-collectable" : 3.0
        ,"tracker-zero-tf"           : 3.0
        ,"ben-total-tf"              : 5.0
        ,"ben-nonce-total-sf"        : 3.0
        ,"ben-nonce-total-nf"        : 3.0
        ,"ank-sync-count-tf"         : 5.0
        ,"ank-sync-count-collectable": 5.0
        ,"stake-anchor-refresh"      : 3.0
        ;;legs lifted out of Stage-1 writers/composers (2026-09-06, same parity rule: each value
        ;;is exactly what its site charged as a hardcoded tier, so lifting moved no price)
        ,"special-tf-link"           : 5.0
        ,"special-of-link"           : 5.0
        ,"vst-link-role-toggle-tf"   : 4.0
        ,"vst-link-role-toggle-of"   : 5.0
        ,"lp-mint"                   : 2.0
        ;;GENERIC UNIT TIERS. Owner 2026-09-07: "we run no more table values, but constants for
        ;;determining prices now." These six are the pre-rehaul DALOS usage-price tiers
        ;;(ignis|smallest .. ignis|biggest, ignis|branding) lifted here VERBATIM, so the move
        ;;changed no price -- only where the number lives. They are per-ITEM units fed to scaling
        ;;formulas (per nonce, per amount, per fragment, per transfer-size band), NOT per-op
        ;;prices; those are IG|DETER + IG|COMPONENTS. Retune a unit here and every site follows.
        ,"tier-smallest"             : 1.0
        ,"tier-small"                : 2.0
        ,"tier-medium"               : 3.0
        ,"tier-big"                  : 4.0
        ,"tier-biggest"              : 5.0
        ,"tier-branding"             : 100.0
        ;;The old ignis|token-issue (500), kept as a LEG because its one surviving live site is
        ;;MTX-SWP::C_AddSleepingLiquidity, where it is a leg INSIDE a defpact that already
        ;;carries deter:issue-swp-pair 5000 -- it was never that op's own price.
        ,"tier-token-issue"          : 500.0}
    )
    (defconst IG|DETER
        {"usage"             : 1.0
        ,"setup"             : 5.0
        ,"auth"              : 10.0
        ,"fee"               : 25.0
        ,"small"             : 50.0
        ,"token-account"     : 50.0
        ,"issue-tf"          : 1000.0
        ,"issue-of"          : 1000.0
        ,"issue-sft"         : 2000.0
        ,"issue-nft"         : 2500.0
        ,"issue-ats-pair"    : 4000.0
        ,"issue-swp-pair"    : 5000.0
        ,"issue-shareholder" : 10000.0
        ,"issue-dsa-vault"   : 5000.0
        ,"issue-dsa-agency"  : 2000.0
        ;;a VST link's OWN deterrence ($2.50); the DPTF/DPOF it issues is charged separately
        ,"vst-link"          : 250.0
        ,"lp-churn"          : 1000.0
        ;;Anchors are a FLAT 500 regardless of what they anchor (owner 2026-09-06). This
        ;;SUPERSEDES the 2026-09-05 rule of "half the issuance price of the anchored asset"
        ;;(anchor-tf 500 / anchor-sf 1000 / anchor-nf 1250), which is why there is now a single
        ;;key. The op's component cost is charged ON TOP, like every other priced op.
        ,"anchor"            : 500.0
        ,"revoke-anchor"     : 100.0
        ,"revoke-boost"      : 500.0
        ,"combine-triplet"   : 100.0
        ,"add-score"         : 200.0
        ,"revoke-score"      : 250.0
        ,"pool-stake-toggle" : 50.0
        ,"fvt-split-setup"   : 100.0
        ,"fvt-link-toggle"   : 50.0
        ;;100 -> 50 (owner, 2026-10-26). Unstaling is permissionless maintenance that makes
        ;;someone ELSE's inject cheaper, so it belongs with `sync-anchors` (50) rather than at
        ;;twice its price.
        ,"unstale"           : 50.0
        ,"frag-enable"       : 100.0
        ;; legacy-honored flat values (owner batch did NOT reprice these — values preserved,
        ;; now sourced from here instead of module-local GAS| defconsts; substage 5 rewire):
        ,"issue-score"       : 1000.0
        ,"issue-triplet"     : 500.0
        ,"issue-score-model" : 500.0
        ,"issue-pool"        : 1000.0
        ,"issue-fvt"         : 1000.0
        ,"issue-multiplet"   : 500.0
        ,"add-score-entity"  : 500.0
        ,"add-reward-link"   : 500.0
        ;;COLLECT AND INJECT CARRY NO DETERRENCE (owner ruling, 2026-10-26). Both were 500 and
        ;;both were sitting in the "legacy-honored" block below, never actually repriced -- so
        ;;they inherited an ISSUANCE tier. Deterrence exists to make SPAM CREATION expensive;
        ;;these two are the opposite of creation. Collecting is a holder claiming earnings he
        ;;has already accrued, done daily across several aggregators; injecting is an owner
        ;;funding his own lane, which is the entire point of having created it. Charging either
        ;;a creation-tier flat fee taxes the system's most routine actions hardest: four daily
        ;;collects cost ~2,230 IGNIS just to be paid.
        ;;
        ;;ZERO IS THE DETERRENCE, NOT THE PRICE. `UC_IgnisPrice` is (deter + components), so
        ;;both ops still pay their REAL computed work -- 57 for CC_Collect, and the inject's own
        ;;component cost. What is removed is the arbitrary flat charge on top of it.
        ,"aqp-inject"        : 0.0
        ,"aqp-collect"       : 0.0
        ,"sync-anchors"      : 50.0
        ;;Re-rating is permissionless maintenance, like the anchor syncs it sits beside, so it
        ;;carries their deterrence rather than a settings-change tier. The charge is FLAT per
        ;;transaction while the component charge is PER HOLDER, which is the combination that
        ;;makes a one-account slice uneconomic and a forty-account slice cheap -- the sweep is
        ;;designed to be fanned out in batches, not fired one holder at a time.
        ,"backfill"          : 50.0
        ,"recompute-capture" : 300.0
        ,"set-oracle-auth"   : 300.0
        ,"oracle-write"      : 200.0
        ,"royalty-dispose"   : 400.0
        ,"royalty-fuel"      : 500.0
        ,"set-agency-fee"    : 300.0
        ;;Ouronet ACCOUNT CREATION carries NO IGNIS charge — these two entries are the DOLLAR
        ;;BASIS for its STOA leg only ($5 standard / $10 smart), consumed via UC_StoaPrice and
        ;;gated by DALOS's account-creation-stoa switch.
        ,"acct-standard"     : 500.0
        ,"acct-smart"        : 1000.0
        ;;Unlocking fee parameters costs a FLAT $50 in IGNIS and $50 in STOA, every time
        ;;(owner 2026-09-06). This REPLACES the old escalating ladder (base x (unlocks+1),
        ;;unbounded), whose intent was cheap-first/punitive-later; flat makes unlocking
        ;;uniformly expensive and not worth doing casually.
        ;;Blue-flag BRANDING carries no IGNIS charge either — this is the DOLLAR BASIS for its
        ;;STOA leg only: $25 per month (owner 2026-09-07), consumed via UC_StoaPrice, so
        ;;BRD::URCi_UpgradeBranding = months x 250 STOA at the $0.10 peg.
        ,"branding-blue"     : 2500.0
        ;;PYTHIA tolls carry NO IGNIS charge — dollar basis for their STOA leg only, and they
        ;;are NON-DISCOUNTABLE (collected with XB_CollectStoaFull). $50 deploy / $10 rename
        ;;(owner 2026-09-07) = 500 / 100 STOA at the $0.10 peg, i.e. exactly today's amounts.
        ;;Defining a collectable SET is NOT an issuance (no STOA leg) -- it only carries its
        ;;own IGNIS deterrence of $5 (owner 2026-09-07). The collectable itself is taxed on
        ;;its own issue.
        ,"define-set"        : 500.0
        ;;Adding/removing an ATS secondary is a LINK, not an issuance: small deterrent only,
        ;;the same deal as a VST link (owner 2026-09-07). The ortofungible being linked is
        ;;taxed on its own issue.
        ,"ats-secondary"     : 250.0
        ;;Withdrawing accrued fees is a FLAT 100x deterrence and nothing else -- the one
        ;;op that deliberately charges deter with NO component cost (owner 2026-09-07).
        ,"fee-withdraw"      : 100.0
        ,"pythia-deploy"     : 5000.0
        ,"pythia-rename"     : 1000.0
        ,"fee-unlock"        : 5000.0}
    )
    ;;
    ;;  IG|COMPONENTS — the PROPER IGNIS COMPUTATION per client op: the cost of the work it
    ;;  actually does (writes/updates/reads/scans/cross-module hops), priced with IG|WEIGHTS
    ;;  and calibrated against measured gas. This is the half that is NOT deterrence: an op's
    ;;  total is UC_IgnisPrice = deter + components. Keyed by the TALOS client name
    ;;  <ENTITY>|<FN>, so this map, the price sheet and the deter worksheet are one list.
    ;;  GENERATED — regenerate with REPL/_ignis_price_sheet.py's analyser after code changes.
    ;;
    (defconst IG|COMPONENTS
        {"AQP-ANK|C_IssueNonFungibleAnchor"             : 74.0
        ,"AQP-ANK|C_IssueNonFungibleSetAnchor"          : 74.0
        ,"AQP-ANK|C_IssueSemiFungibleAnchor"            : 74.0
        ,"AQP-ANK|C_IssueTrueFungibleAnchor"            : 74.0
        ,"AQP-ANK|C_RevokeAnchor"                       : 67.0
        ,"AQP-ANK|C_RevokeBoostClass"                   : 10.0
        ,"AQP-DSA|C_BurnRoyalty"                        : 5.0
        ,"AQP-DSA|C_DefineDelegationVault"              : 11.0
        ,"AQP-DSA|C_FuelRoyalty"                        : 5.0
        ,"AQP-DSA|CC_OpenAgency"                         : 11.0
        ,"AQP-DSA|C_OracleWrite"                        : 22.0
        ,"AQP-DSA|C_RecomputeCapture"                   : 21.0
        ,"AQP-DSA|C_SetAgencyFee"                       : 8.0
        ,"AQP-DSA|C_SetOracleAuth"                      : 10.0
        ,"AQP-DSA|C_WithdrawRoyalty"                    : 5.0
        ,"AQP-FVT|CC_Collect"                           : 57.0
        ,"AQP-FVT|CC_Inject"                            : 21.0
        ,"AQP-FVT|CC_InjectFinalize"                    : 7.0
        ,"AQP-FVT|CC_InjectStream"                      : 5.0
        ,"AQP-FVT|CC_LatchStreamEligible"               : 23.0
        ,"AQP-FVT|CC_SweepBegin"                        : 19.0
        ,"AQP-FVT|CC_SweepRevokeAnchor"                 : 29.0
        ,"AQP-FVT|CC_UnstaleMyScores"                   : 11.0
        ,"AQP-FVT|CCp_InjectFixChunk"                   : 13.0
        ,"AQP-FVT|CCp_SweepRecomputeChunk"              : 17.0
        ,"AQP-FVT|CCp_UnstaleAll"                       : 23.0
        ,"AQP-FVT|C_AddRewardLink"                      : 11.0
        ,"AQP-FVT|C_AddScoreEntity"                     : 39.0
        ,"AQP-FVT|C_Control"                            : 8.0
        ,"AQP-FVT|C_Issue"                              : 19.0
        ,"AQP-FVT|C_IssueMultipletFamily"               : 9.0
        ,"AQP-FVT|C_RotateOwnership"                    : 7.0
        ,"AQP-FVT|C_SetCommonDenominator"               : 10.0
        ,"AQP-FVT|C_SetMosaic"                          : 11.0
        ,"AQP-FVT|C_SetQualitySplit"                    : 11.0
        ,"AQP-FVT|C_SetSplitMode"                       : 11.0
        ,"AQP-FVT|C_ToggleRewardLink"                   : 11.0
        ,"AQP-FVT|C_ToggleScoreEntityLink"              : 11.0
        ,"AQP-POOL|CC_FullVacate"                       : 97.0
        ,"AQP-POOL|CC_StakeNonFungibleCollectable"      : 39.0
        ,"AQP-POOL|CC_StakeOrtoFungible"                : 27.0
        ,"AQP-POOL|CC_StakeSemiFungibleCollectable"     : 39.0
        ,"AQP-POOL|CC_StakeTrueFungible"                : 39.0
        ,"AQP-POOL|CC_UnstakeNonFungibleCollectable"    : 39.0
        ,"AQP-POOL|CC_UnstakeOrtoFungible"              : 27.0
        ,"AQP-POOL|CC_UnstakeSemiFungibleCollectable"   : 39.0
        ,"AQP-POOL|CC_UnstakeTrueFungible"              : 39.0
        ,"AQP-POOL|CCp_BatchDrainCollectable"           : 41.0
        ,"AQP-POOL|CCp_BatchDrainOrtoFungible"          : 37.0
        ,"AQP-POOL|CCp_BatchDrainTrueFungible"          : 43.0
        ,"AQP-POOL|CCp_BatchVacateCollectables"         : 63.0
        ,"AQP-POOL|CCp_BatchVacateOrtoFungible"         : 59.0
        ,"AQP-POOL|CCp_BatchVacateTrueFungible"         : 65.0
        ,"AQP-POOL|C_AbortVacate"                       : 13.0
        ,"AQP-POOL|C_AddScore"                          : 43.0
        ,"AQP-POOL|C_DisablePoolStake"                  : 6.0
        ,"AQP-POOL|C_EnablePoolStake"                   : 6.0
        ,"AQP-POOL|C_FinalizeVacate"                    : 17.0
        ,"AQP-POOL|C_Issue"                             : 20.0
        ,"AQP-POOL|C_RevokeScore"                       : 48.0
        ,"AQP-POOL|C_SyncNonFungibleAnchors"            : 36.0
        ,"AQP-POOL|C_SyncSemiFungibleAnchors"           : 36.0
        ,"AQP-POOL|C_SyncTrueFungibleAnchors"           : 16.0
        ,"AQP-POOL|CC_UpdateScoreMultipliers"            : 13.0
        ,"AQP-POOL|CCp_BackfillScoreSlice"              : 9.0
        ;;THE THREE-PHASE SCORE REVOKE, plus the freeze release. The two config writes are
        ;;priced with the other pool settings; the DRAIN is priced like the re-rate it mirrors,
        ;;per holder, because that is what the transaction does one of per account.
        ,"AQP-POOL|C_BeginScoreRevoke"                 : 13.0
        ,"AQP-POOL|Cp_DrainScoreSlice"                : 9.0
        ,"AQP-POOL|CC_FinalizeScoreRevoke"              : 13.0
        ,"AQP-FVT|CC_ClearPoolSweep"                   : 5.0
        ,"AQP-SCR|C_CombineTripletScoreModel"           : 16.0
        ,"AQP-SCR|C_ControlScore"                       : 13.0
        ,"AQP-SCR|C_CreateScoreBoostClassLink"          : 26.0
        ,"AQP-SCR|C_CreateScoreBoostLink"               : 13.0
        ,"AQP-SCR|C_EnableDebBoost"                     : 13.0
        ;;Same shape and same cost as EnableDebBoost: one owner-gated flag on the score row, one
        ;;point write, refused unless the score is empty. Nothing scans.
        ,"AQP-SCR|C_SetSingleShareWeight"                : 13.0
        ,"AQP-SCR|C_IssueLiquidityScore"                : 28.0
        ,"AQP-SCR|C_IssueNonFungibleScore"              : 28.0
        ,"AQP-SCR|C_IssueNonFungibleScoreDefinition"    : 48.0
        ,"AQP-SCR|C_IssueNonFungibleSetScoreDefinition" : 48.0
        ,"AQP-SCR|C_IssueOrtoFungibleScore"             : 28.0
        ,"AQP-SCR|C_IssueScoreFromModel"                : 69.0
        ,"AQP-SCR|C_IssueSemiFungibleScore"             : 28.0
        ,"AQP-SCR|C_IssueSemiFungibleScoreDefinition"   : 26.0
        ,"AQP-SCR|C_IssueSingleScoreModel"              : 16.0
        ,"AQP-SCR|C_IssueTriplet"                       : 39.0
        ,"AQP-SCR|C_IssueTrueFungibleScore"             : 28.0
        ,"AQP-SCR|C_LockScoreDrift"                     : 13.0
        ,"AQP-SCR|C_RotateScoreOwnership"               : 13.0
        ,"ATS|AA_RemoveSecondary"                        : 41.0
        ,"ATS|C_AddHotRBT"                              : 26.0
        ,"ATS|C_AddSecondary"                           : 29.0
        ,"ATS|C_Brumate"                                : 37.0
        ,"ATS|C_Coil"                                   : 17.0
        ,"ATS|C_ColdRecovery"                           : 123.0
        ,"ATS|C_Constrict"                              : 29.0
        ,"ATS|C_Control"                                : 19.0
        ,"ATS|C_ControlColdRecoveryFees"                : 19.0
        ,"ATS|C_ControlHotRecoveryFee"                  : 19.0
        ,"ATS|C_Cull"                                   : 125.0
        ,"ATS|C_Curl"                                   : 25.0
        ,"ATS|C_DirectRecovery"                         : 27.0
        ,"ATS|C_Fuel"                                   : 7.0
        ,"ATS|C_HotRecovery"                            : 25.0
        ,"ATS|C_Issue"                                  : 52.0
        ,"ATS|C_KickStart"                              : 3.0
        ,"ATS|C_Redeem"                                 : 41.0
        ,"ATS|CC_RemoveSecondary"                        : 41.0
        ,"ATS|C_Reverse"                                : 19.0
        ,"ATS|C_RotateOwnership"                        : 19.0
        ,"ATS|C_SetColdRecoveryDuration"                : 24.0
        ,"ATS|C_SetColdRecoveryFees"                    : 14.0
        ,"ATS|C_SetDirectRecoveryFee"                   : 19.0
        ,"ATS|C_SetHibernationFees"                     : 19.0
        ,"ATS|C_SetHotRecoveryFee"                      : 15.0
        ,"ATS|C_SwitchColdRecovery"                     : 19.0
        ,"ATS|C_SwitchDirectRecovery"                   : 19.0
        ,"ATS|C_SwitchHotRecovery"                      : 19.0
        ,"ATS|C_Syphon"                                 : 13.0
        ,"ATS|C_ToggleElite"                            : 19.0
        ,"ATS|C_ToggleParameterLock"                    : 26.0
        ,"ATS|C_ToggleUpgrade"                          : 19.0
        ,"ATS|C_UpdatePendingBranding"                  : 16.0
        ,"ATS|C_UpdateRoyalty"                          : 19.0
        ,"ATS|C_UpdateSyphon"                           : 19.0
        ,"ATS|C_UpgradeBranding"                        : 18.0
        ,"ATS|C_VestedCoil"                             : 17.0
        ,"ATS|C_VestedCurl"                             : 25.0
        ,"ATS|C_WithdrawRoyalties"                      : 11.0
        ,"CODEX|C_RecordArweaveUpload"                  : 9.0
        ,"CODEX|C_RegisterStoicTag"                     : 17.0
        ,"CODEX|C_ReleaseStoicTag"                      : 7.0
        ,"CODEX|C_RotateCodexGuard"                     : 4.0
        ,"CUSTODIANS|C_Acquire"                         : 29.0
        ,"DALOS|C_ControlSmartAccount"                  : 4.0
        ;;UpdateEliteAccount / …Squared were MISSING from the generated map (same class of
        ;;omission as SWP|C_IssueStandard). Valued from the ControlSmartAccount shape they share:
        ;;a single elite-tier recompute per account touched, so the Squared variant is 2x.
        ,"DALOS|C_UpdateEliteAccount"                   : 4.0
        ,"DALOS|C_UpdateEliteAccountSquared"            : 8.0
        ,"DALOS|C_RotateGovernor"                       : 4.0
        ,"DALOS|C_RotateGuard"                          : 14.0
        ,"DALOS|C_RotateSovereign"                      : 4.0
        ,"DALOS|C_RotateStoa"                           : 24.0
        ,"DEMIPAD|C_Deposit"                            : 117.0
        ,"DEMIPAD|C_FuelNonFungible"                    : 13.0
        ,"DEMIPAD|C_FuelOrtoFungible"                   : 9.0
        ,"DEMIPAD|C_FuelSemiFungible"                   : 13.0
        ,"DEMIPAD|C_FuelTrueFungible"                   : 9.0
        ,"DEMIPAD|C_RetrieveNonFungible"                : 13.0
        ,"DEMIPAD|C_RetrieveOrtoFungible"               : 9.0
        ,"DEMIPAD|C_RetrieveSemiFungible"               : 13.0
        ,"DEMIPAD|C_RetrieveTrueFungible"               : 9.0
        ,"DEMIPAD|C_Withdraw"                           : 29.0
        ,"DPDC|C_BulkTransfer"                          : 25.0
        ,"DPDC|C_MultiTransfer"                         : 25.0
        ,"DPNF|C_Break"                                 : 19.0
        ,"DPNF|C_Burn"                                  : 13.0
        ,"DPNF|C_Control"                               : 15.0
        ,"DPNF|C_Create"                                : 47.0
        ,"DPNF|C_DefineCompositeSet"                    : 43.0
        ,"DPNF|C_DefineHybridSet"                       : 45.0
        ,"DPNF|C_DefinePrimordialSet"                   : 43.0
        ,"DPNF|C_EnableNonceFragmentation"              : 17.0
        ,"DPNF|C_EnableSetClassFragmentation"           : 11.0
        ,"DPNF|C_Issue"                                 : 49.0
        ,"DPNF|C_Make"                                  : 31.0
        ,"DPNF|C_MakeFragments"                         : 17.0
        ,"DPNF|C_MergeFragments"                        : 17.0
        ,"DPNF|C_MoveCreateRole"                        : 19.0
        ,"DPNF|C_MoveRecreateRole"                      : 19.0
        ,"DPNF|C_MoveSetUriRole"                        : 19.0
        ,"DPNF|C_RenameSet"                             : 9.0
        ,"DPNF|C_Repurpose"                             : 37.0
        ,"DPNF|C_RepurposeFragments"                    : 37.0
        ,"DPNF|C_Respawn"                               : 9.0
        ,"DPNF|C_ToggleBurnRole"                        : 13.0
        ,"DPNF|C_ToggleExemptionRole"                   : 13.0
        ,"DPNF|C_ToggleFreezeAccount"                   : 13.0
        ,"DPNF|C_ToggleModifyCreatorRole"               : 13.0
        ,"DPNF|C_ToggleModifyRoyaltiesRole"             : 13.0
        ,"DPNF|C_TogglePause"                           : 9.0
        ,"DPNF|C_ToggleSet"                             : 9.0
        ,"DPNF|C_ToggleTransferRole"                    : 13.0
        ,"DPNF|C_ToggleUpdateRole"                      : 13.0
        ,"DPNF|C_TransferNonce"                         : 25.0
        ,"DPNF|C_TransferNonces"                        : 25.0
        ,"DPNF|C_UpdateNonce"                           : 17.0
        ,"DPNF|C_UpdateNonceDescription"                : 17.0
        ,"DPNF|C_UpdateNonceIgnisRoyalty"               : 17.0
        ,"DPNF|C_UpdateNonceMetaData"                   : 17.0
        ,"DPNF|C_UpdateNonceName"                       : 17.0
        ,"DPNF|C_UpdateNonceRoyalty"                    : 17.0
        ,"DPNF|C_UpdateNonceScore"                      : 17.0
        ,"DPNF|C_UpdateNonceURI"                        : 17.0
        ,"DPNF|C_UpdateNonces"                          : 17.0
        ,"DPNF|C_UpdatePendingBranding"                 : 7.0
        ,"DPNF|C_UpdateSetNonce"                        : 17.0
        ,"DPNF|C_UpdateSetNonceDescription"             : 17.0
        ,"DPNF|C_UpdateSetNonceIgnisRoyalty"            : 17.0
        ,"DPNF|C_UpdateSetNonceMetaData"                : 17.0
        ,"DPNF|C_UpdateSetNonceName"                    : 17.0
        ,"DPNF|C_UpdateSetNonceRoyalty"                 : 17.0
        ,"DPNF|C_UpdateSetNonceScore"                   : 17.0
        ,"DPNF|C_UpdateSetNonceURI"                     : 17.0
        ,"DPNF|C_UpdateSetNonces"                       : 17.0
        ,"DPNF|C_UpgradeBranding"                       : 7.0
        ,"DPNF|C_WipeClean"                             : 35.0
        ,"DPNF|C_WipeDirty"                             : 33.0
        ,"DPNF|CC_WipeHeavy"                             : 33.0
        ,"DPNF|C_WipeNonce"                             : 25.0
        ,"DPNF|C_WipePure"                              : 33.0
        ,"DPNF|Cp_WipeSlice"                            : 23.0
        ,"DPOF|A_DeployAccount"                         : 27.0
        ,"DPOF|C_AddQuantity"                           : 78.0
        ,"DPOF|C_BulkTransfer"                          : 54.0
        ,"DPOF|C_Burn"                                  : 45.0
        ,"DPOF|C_Control"                               : 20.0
        ,"DPOF|C_DeployAccount"                         : 27.0
        ,"DPOF|C_Issue"                                 : 73.0
        ,"DPOF|C_Mint"                                  : 80.0
        ,"DPOF|C_MoveCreateRole"                        : 47.0
        ,"DPOF|C_RotateOwnership"                       : 19.0
        ,"DPOF|C_ToggleAddQuantityRole"                 : 53.0
        ,"DPOF|C_ToggleBurnRole"                        : 53.0
        ,"DPOF|C_ToggleFreezeAccount"                   : 53.0
        ,"DPOF|C_TogglePause"                           : 19.0
        ,"DPOF|C_ToggleTransferRole"                    : 53.0
        ,"DPOF|C_Transfer"                              : 54.0
        ,"DPOF|C_Transmit"                              : 85.0
        ,"DPOF|C_UpdatePendingBranding"                 : 16.0
        ,"DPOF|C_UpgradeBranding"                       : 47.0
        ,"DPOF|C_WipeClean"                             : 7.0
        ,"DPOF|CC_WipeHeavy"                             : 49.0
        ,"DPOF|C_WipePure"                              : 49.0
        ,"DPOF|C_WipeSlim"                              : 45.0
        ,"DPOF|Cp_WipeSlice"                            : 48.0
        ,"DPSF|C_AddQuantity"                           : 13.0
        ,"DPSF|CC_Break"                                 : 33.0
        ,"DPSF|C_Burn"                                  : 15.0
        ,"DPSF|C_Control"                               : 15.0
        ,"DPSF|C_Create"                                : 47.0
        ,"DPSF|C_DefineCompositeSet"                    : 43.0
        ,"DPSF|C_DefineHybridSet"                       : 45.0
        ,"DPSF|C_DefinePrimordialSet"                   : 43.0
        ,"DPSF|C_EnableNonceFragmentation"              : 17.0
        ,"DPSF|C_EnableSetClassFragmentation"           : 11.0
        ,"DPSF|C_Issue"                                 : 49.0
        ,"DPSF|C_IssueCompany"                          : 93.0
        ,"DPSF|C_Make"                                  : 19.0
        ,"DPSF|C_MakeFragments"                         : 17.0
        ,"DPSF|C_MergeFragments"                        : 17.0
        ,"DPSF|C_MorphEquity"                           : 37.0
        ,"DPSF|C_MoveCreateRole"                        : 19.0
        ,"DPSF|C_MoveRecreateRole"                      : 19.0
        ,"DPSF|C_MoveSetUriRole"                        : 19.0
        ,"DPSF|C_RenameSet"                             : 9.0
        ,"DPSF|C_Repurpose"                             : 37.0
        ,"DPSF|C_RepurposeFragments"                    : 37.0
        ,"DPSF|C_ToggleAddQuantityRole"                 : 13.0
        ,"DPSF|C_ToggleBurnRole"                        : 13.0
        ,"DPSF|C_ToggleExemptionRole"                   : 13.0
        ,"DPSF|C_ToggleFreezeAccount"                   : 13.0
        ,"DPSF|C_ToggleModifyCreatorRole"               : 13.0
        ,"DPSF|C_ToggleModifyRoyaltiesRole"             : 13.0
        ,"DPSF|C_TogglePause"                           : 9.0
        ,"DPSF|C_ToggleSet"                             : 9.0
        ,"DPSF|C_ToggleTransferRole"                    : 13.0
        ,"DPSF|C_ToggleUpdateRole"                      : 13.0
        ,"DPSF|C_TransferNonce"                         : 25.0
        ,"DPSF|C_TransferNonces"                        : 25.0
        ,"DPSF|C_UpdateNonce"                           : 17.0
        ,"DPSF|C_UpdateNonceDescription"                : 17.0
        ,"DPSF|C_UpdateNonceIgnisRoyalty"               : 17.0
        ,"DPSF|C_UpdateNonceMetaData"                   : 17.0
        ,"DPSF|C_UpdateNonceName"                       : 17.0
        ,"DPSF|C_UpdateNonceRoyalty"                    : 17.0
        ,"DPSF|C_UpdateNonceScore"                      : 17.0
        ,"DPSF|C_UpdateNonceURI"                        : 17.0
        ,"DPSF|C_UpdateNonces"                          : 17.0
        ,"DPSF|C_UpdatePendingBranding"                 : 7.0
        ,"DPSF|C_UpdateSetNonce"                        : 17.0
        ,"DPSF|C_UpdateSetNonceDescription"             : 17.0
        ,"DPSF|C_UpdateSetNonceIgnisRoyalty"            : 17.0
        ,"DPSF|C_UpdateSetNonceMetaData"                : 17.0
        ,"DPSF|C_UpdateSetNonceName"                    : 17.0
        ,"DPSF|C_UpdateSetNonceRoyalty"                 : 17.0
        ,"DPSF|C_UpdateSetNonceScore"                   : 17.0
        ,"DPSF|C_UpdateSetNonceURI"                     : 17.0
        ,"DPSF|C_UpdateSetNonces"                       : 17.0
        ,"DPSF|C_UpgradeBranding"                       : 7.0
        ,"DPSF|C_WipeClean"                             : 35.0
        ,"DPSF|C_WipeDirty"                             : 33.0
        ,"DPSF|CC_WipeHeavy"                             : 33.0
        ,"DPSF|C_WipeNonce"                             : 25.0
        ,"DPSF|C_WipeNoncePartialy"                     : 15.0
        ,"DPSF|C_WipePure"                              : 33.0
        ,"DPSF|Cp_WipeSlice"                            : 23.0
        ,"DPTF|A_DeployAccount"                         : 24.0
        ,"DPTF|C_BulkTransfer"                          : 143.0
        ,"DPTF|C_Burn"                                  : 71.0
        ,"DPTF|C_ClearDispo"                            : 51.0
        ,"DPTF|C_ClearDispoForeign"                     : 51.0
        ,"DPTF|C_Control"                               : 20.0
        ,"DPTF|C_DeployAccount"                         : 24.0
        ,"DPTF|C_DonateFees"                            : 19.0
        ,"DPTF|C_Issue"                                 : 70.0
        ,"DPTF|C_Mint"                                  : 86.0
        ,"DPTF|C_MultiBulkTransfer"                     : 143.0
        ,"DPTF|C_MultiTransfer"                         : 139.0
        ,"DPTF|C_ResetFeeTarget"                        : 19.0
        ,"DPTF|C_RotateOwnership"                       : 19.0
        ,"DPTF|C_SetFee"                                : 19.0
        ,"DPTF|C_SetFeeTarget"                          : 19.0
        ,"DPTF|C_SetMinMove"                            : 19.0
        ,"DPTF|C_ToggleBurnRole"                        : 58.0
        ,"DPTF|C_ToggleFee"                             : 19.0
        ,"DPTF|C_ToggleFeeExemptionRole"                : 58.0
        ,"DPTF|C_ToggleFeeLock"                         : 35.0
        ,"DPTF|C_ToggleFreezeAccount"                   : 58.0
        ,"DPTF|C_ToggleMintRole"                        : 58.0
        ,"DPTF|C_TogglePause"                           : 19.0
        ,"DPTF|C_ToggleReservation"                     : 19.0
        ,"DPTF|C_ToggleTransferRole"                    : 58.0
        ,"DPTF|C_Transfer"                              : 137.0
        ,"DPTF|C_Transmute"                             : 101.0
        ,"DPTF|C_UpdatePendingBranding"                 : 16.0
        ,"DPTF|C_UpgradeBranding"                       : 36.0
        ,"DPTF|C_Wipe"                                  : 80.0
        ,"DPTF|C_WipeSlim"                              : 80.0
        ,"KPAY|C_BuyStoicPay"                           : 17.0
        ,"LQD|C_UnwrapStoa"                             : 17.0
        ,"LQD|C_UnwrapUrStoa"                           : 17.0
        ,"LQD|C_WrapStoa"                               : 15.0
        ,"LQD|C_WrapUrStoa"                             : 15.0
        ,"MTX-AQP|2|CC_Inject"                           : 11.0
        ,"MTX-AQP|2|CC_SweepRevokeAnchor"                : 21.0
        ,"ORBR|C_WithdrawFees"                          : 15.0
        ,"PYTHIA|C_DeployApiKey"                        : 9.0
        ,"PYTHIA|C_Link"                                : 10.0
        ,"PYTHIA|C_RevokeLink"                          : 7.0
        ,"PYTHIA|C_UpdateDualConsumerLane"              : 4.0
        ,"SNAKES|C_Acquire"                             : 31.0
        ,"SPARK|C_BuySparks"                            : 15.0
        ,"SPARK|C_RedemAllSparks"                       : 27.0
        ,"SPARK|C_RedemFewSparks"                       : 25.0
        ,"SWP|CC_SmartSwapNoSlippage"                   : 117.0
        ,"SWP|CC_SmartSwapWithSlippage"                 : 117.0
        ,"SWP|C_AddFrozenLiquidity"                     : 57.0
        ,"SWP|C_AddGlacialLiquidity"                    : 51.0
        ,"SWP|C_AddIcedLiquidity"                       : 51.0
        ,"SWP|C_AddSleepingLiquidity"                   : 65.0
        ,"SWP|C_AddStandardLiquidity"                   : 51.0
        ,"SWP|C_ChangeOwnership"                        : 19.0
        ,"SWP|C_EnableFrozenLP"                         : 32.0
        ,"SWP|C_EnableSleepingLP"                       : 32.0
        ,"SWP|C_Firestarter"                            : 15.0
        ,"SWP|C_Fuel"                                   : 21.0
        ,"SWP|C_IssueStable"                            : 35.0
        ;;C_IssueStandard was MISSING from the generated map while its two siblings were
        ;;present; same five-leg shape as Stable/Weighted, so it carries their value.
        ,"SWP|C_IssueStandard"                          : 35.0
        ,"SWP|C_IssueStablePool"                        : 43.0
        ,"SWP|C_IssueStandardPool"                      : 43.0
        ,"SWP|C_IssueWeighted"                          : 35.0
        ,"SWP|C_IssueWeightedPool"                      : 43.0
        ,"SWP|C_ModifyCanChangeOwner"                   : 19.0
        ,"SWP|C_ModifyWeights"                          : 19.0
        ,"SWP|C_MultiSwapNoSlippage"                    : 105.0
        ,"SWP|C_MultiSwapWithSlippage"                  : 105.0
        ,"SWP|C_RemoveLiquidity"                        : 29.0
        ,"SWP|C_SingleSwapNoSlippage"                   : 105.0
        ,"SWP|C_SingleSwapWithSlippage"                 : 105.0
        ,"SWP|C_SmartSwapNoSlippage"                    : 165.0
        ,"SWP|C_SmartSwapWithSlippage"                  : 165.0
        ,"SWP|C_ToggleAddLiquidity"                     : 5.0
        ,"SWP|C_ToggleFeeLock"                          : 35.0
        ,"SWP|C_ToggleSwapCapability"                   : 5.0
        ,"SWP|C_UpdateAmplifier"                        : 19.0
        ,"SWP|C_UpdateFee"                              : 20.0
        ,"SWP|C_UpdatePendingBranding"                  : 16.0
        ,"SWP|C_UpdatePendingBrandingLPs"               : 19.0
        ,"SWP|C_UpdateSpecialFeeTargets"                : 19.0
        ,"SWP|C_UpgradeBranding"                        : 18.0
        ,"SWP|C_UpgradeBrandingLPs"                     : 17.0
        ,"VST|C_Awake"                                  : 23.0
        ,"VST|C_CreateFrozenLink"                       : 29.0
        ,"VST|C_CreateHibernatingLink"                  : 29.0
        ,"VST|C_CreateReservationLink"                  : 29.0
        ,"VST|C_CreateSleepingLink"                     : 29.0
        ,"VST|C_CreateVestingLink"                      : 29.0
        ,"VST|C_Freeze"                                 : 13.0
        ,"VST|C_Hibernate"                              : 17.0
        ,"VST|C_Merge"                                  : 39.0
        ,"VST|C_RepurposeFrozen"                        : 17.0
        ,"VST|C_RepurposeHibernating"                   : 21.0
        ,"VST|C_RepurposeMerge"                         : 39.0
        ,"VST|C_RepurposeReserved"                      : 17.0
        ,"VST|C_RepurposeSleeping"                      : 21.0
        ,"VST|C_RepurposeSlumber"                       : 39.0
        ,"VST|C_RepurposeVested"                        : 21.0
        ,"VST|C_Reserve"                                : 13.0
        ,"VST|C_Sleep"                                  : 23.0
        ,"VST|C_Slumber"                                : 39.0
        ,"VST|C_ToggleTransferRoleFrozenDPTF"           : 5.0
        ,"VST|C_ToggleTransferRoleHibernatingDPOF"      : 5.0
        ,"VST|C_ToggleTransferRoleReservedDPTF"         : 5.0
        ,"VST|C_ToggleTransferRoleSleepingDPOF"         : 5.0
        ,"VST|C_Unreserve"                              : 13.0
        ,"VST|C_Unsleep"                                : 19.0
        ,"VST|C_Unvest"                                 : 37.0
        ,"VST|C_Vest"                                   : 23.0}
    )
    (defconst GAS_EXCEPTION
        [
            DALOS|SC_NAME
            OUROBOROS|SC_NAME
        ]
    )
    (defconst EMPTY_CC
        [
            {
                "ignis-prices" : [],
                "interactors" : []
            }
        ]
    )
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    (defcap IGNIS|S>DISCOUNT (patron:string idp:string)
        @event
        true
    )
    (defcap IGNIS|S>FREE ()
        @event
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    (defcap IGNIS|C>DEBIT (sender:string ta:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (read-gas:decimal (ref-DALOS::UR_TF_AccountSupply sender false))
            )
            (enforce (<= ta read-gas) "Insufficient GAS for GAS-Debiting")
            (ref-DALOS::UEV_EnforceAccountExists sender)
            (ref-DALOS::UEV_EnforceAccountType sender false)
            (compose-capability (SECURE))
        )
    )
    (defcap IGNIS|C>CREDIT (receiver:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::UEV_EnforceAccountExists receiver)
            (compose-capability (SECURE))
        )
    )
    (defcap IGNIS|C>DC (patron:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (compose-capability (IGNIS|S>DISCOUNT patron (UDC_MakeIDP (ref-DALOS::URC_IgnisGasDiscount patron))))
            (compose-capability (P|IGNIS|CALLER))
        )
    )
    (defcap IGNIS|C>COLLECT (patron:string interactor:string amount:decimal)
        @event
        (UEV_Patron patron)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (first:string (take 1 interactor))
                (sigma:string "Σ")
                (tanker:string (ref-DALOS::UR_Tanker))
            )
            ;;UNREACHABLE -- `interactor` is not a client argument, and the only thing that builds
            ;;one normalises it first. `UDC_MakeModularCumulator` sets
            ;;    (interactor (if (DALOS::UR_AccountType active-account) active-account BAR))
            ;;so a SMART account passes through as itself and everything else becomes BAR -- exactly
            ;;the two branches this enforce-one accepts. A triggered (free) leg is BAR regardless.
            ;;Measured: handing XE_CollectIgnis a hand-built cumulator naming a STANDARD account succeeds,
            ;;because the constructor sanitised it on the way in.
            ;;Kept as a fail-closed backstop for a future builder that does not normalise.
            ;;Pinned by REPL/modules/CUMULATOR.repl <<CUM-G1>>, which drives the normalisation itself
            ;;-- pure compute, no fixture -- so this annotation cannot rot if it is ever weakened.
            (enforce-one
                "Invalid Interactor"
                [
                    (enforce (= interactor BAR) "Interactor is invalid")
                    (enforce (= first sigma) "Invalid Smart Account as interactor")
                ]
            )
            (if (= interactor BAR)
                (compose-capability (IGNIS|C>TRANSFER patron tanker amount))
                (compose-capability (IGNIS|C>TRANSFER patron interactor amount))
            )
            (compose-capability (P|IGNIS|CALLER))
        )
    )
    (defcap IGNIS|C>TRANSFER (sender:string receiver:string ta:decimal)
        (enforce (!= sender receiver) "Sender and Receiver must be different")
        (UEV_TwentyFourPrecision ta)
        (enforce (> ta 0.0) "Cannot debit|credit 0.0 or negative GAS amounts")
        (compose-capability (IGNIS|C>DEBIT sender ta))
        (compose-capability (IGNIS|C>CREDIT receiver))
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
    (defun CT_StoaPrec ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_STOA_PRECISION)
        )
    )
    (defun UDC_EmptyOutputCumulatorV2:object{IgnisCollectorV4.OutputCumulator} ()
        {"cumulator-chain"      :
            [
                {"ignis"        : 0.0
                ,"interactor"   : BAR}
            ]
        ,"output"               : []}
    )
    ;;
    (defun UDC_MakeIDP:string (ignis-discount:decimal)
        (format "{}{}" [(* (- 1.0 ignis-discount) 100.0) "%"])
    )
    (defun UDC_ConstructOutputCumulator:object{IgnisCollectorV4.OutputCumulator}
        (price:decimal active-account:string trigger:bool output-lst:list)
        (UDC_MakeOutputCumulator
            [
                (UDC_MakeModularCumulator
                    price
                    active-account
                    trigger
                )
            ]
            output-lst
        )
    )
    (defun UDC_BrandingCumulator:object{IgnisCollectorV4.OutputCumulator}
        (active-account:string multiplier:decimal)
        (UDC_ConstructOutputCumulator
            (* multiplier (UC_IgnisLeg "tier-branding"))
            active-account
            (URC_IsVirtualGasZero)
            []
        )
    )
    (defun UDC_LegCumulator:object{IgnisCollectorV4.OutputCumulator}
        (leg-key:string active-account:string)
        @doc "Cumulator for ONE named internal write leg (IG|LEGS). Replaces the hardcoded \
            \ UDC_<tier>Cumulator calls inside XI_/XB_ writers so every internal charge has a \
            \ name and a single place to be retuned."
        (UDC_ConstructOutputCumulator
            (UC_IgnisLeg leg-key)
            active-account
            (URC_IsVirtualGasZero)
            []
        )
    )
    (defun UDC_CustomCodeCumulator:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (UDC_ConstructOutputCumulator
                (* 5.0 (UC_IgnisLeg "tier-biggest"))
                (at 1 (ref-DALOS::UR_DemiurgoiID))
                (URC_IsVirtualGasZero)
                []
            )
        )
    )
    ;;
    (defun UDC_MakeModularCumulator:object{IgnisCollectorV4.ModularCumulator}
        (price:decimal active-account:string trigger:bool)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (interactor:string
                    (if (ref-DALOS::UR_AccountType active-account)
                        active-account
                        BAR
                    )
                )
            )
            (if trigger
                {"ignis"        : 0.0
                ,"interactor"   : BAR}
                {"ignis"        : price
                ,"interactor"   : interactor}
            )
        )
    )
    (defun UDC_MakeOutputCumulator:object{IgnisCollectorV4.OutputCumulator}
        (input-modular-cumulator-chain:[object{IgnisCollectorV4.ModularCumulator}] output-lst:list)
        {"cumulator-chain"  : input-modular-cumulator-chain
        ,"output"           : output-lst}
    )
    (defun UDC_ConcatenateOutputCumulators:object{IgnisCollectorV4.OutputCumulator}
        (input-output-cumulator-chain:[object{IgnisCollectorV4.OutputCumulator}] new-output-lst:list)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (folded-obj:[[object{IgnisCollectorV4.ModularCumulator}]]
                    (fold
                        (lambda
                            (acc:[[object{IgnisCollectorV4.ModularCumulator}]] idx:integer)
                            (ref-U|LST::UC_AppL
                                acc
                                (at "cumulator-chain" (at idx input-output-cumulator-chain))
                            )
                        )
                        []
                        (enumerate 0 (- (length input-output-cumulator-chain) 1))
                    )
                )
            )
            {"cumulator-chain"  : (fold (+) [] folded-obj)
            ,"output"           : new-output-lst}
        )
    )
    (defun UDC_CompressOutputCumulator:object{IgnisCollectorV4.CompressedCumulator}
        (input-output-cumulator:object{IgnisCollectorV4.OutputCumulator})
        @doc "Merges same-interactor legs of a cumulator-chain into one (interactor, summed-ignis) \
            \ entry each. Optimized (DALOS audit, post-#8H): uses the local single-pass \
            \ UC_FindKeyIndex instead of U|LST::UC_Search (which does ~4x the traversals for a \
            \ question this caller only ever needs one index for), and folds the accumulator as a \
            \ bare object instead of a throwaway 1-element list, dropping a UC_ReplaceAt/UC_Chain \
            \ call every iteration. Output is provably identical to the prior implementation — see \
            \ REPL/_scratch_ignis_compress_prime_optimization.repl."
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (cumulator-chain-input:[object{IgnisCollectorV4.ModularCumulator}]
                    (at "cumulator-chain" input-output-cumulator)
                )
                (folded-obj:object{IgnisCollectorV4.CompressedCumulator}
                    (fold
                        (lambda
                            (acc:object{IgnisCollectorV4.CompressedCumulator} idx:integer)
                            (let
                                (
                                    (read-ignis-price:decimal (at "ignis" (at idx cumulator-chain-input)))
                                    (read-interactor:string (at "interactor" (at idx cumulator-chain-input)))
                                    (interactor-position:integer (UC_FindKeyIndex (at "interactors" acc) read-interactor))
                                )
                                (if (= interactor-position -1)
                                    {
                                        "ignis-prices"  : (ref-U|LST::UC_AppL (at "ignis-prices" acc) read-ignis-price),
                                        "interactors"   : (ref-U|LST::UC_AppL (at "interactors" acc) read-interactor)
                                    }
                                    (let
                                        (
                                            (ignis-amount-in-acc:decimal (at interactor-position (at "ignis-prices" acc)))
                                            (updated-ignis-amount:decimal (+ read-ignis-price ignis-amount-in-acc))
                                        )
                                        {
                                            "ignis-prices"  : (ref-U|LST::UC_ReplaceAt (at "ignis-prices" acc) interactor-position updated-ignis-amount),
                                            "interactors"   : (at "interactors" acc)
                                        }
                                    )
                                )
                            )
                        )
                        (at 0 EMPTY_CC)
                        (enumerate 0 (- (length cumulator-chain-input) 1))
                    )
                )
            )
            folded-obj
        )
    )
    (defun UDC_PrimeIgnisCumulator:object{IgnisCollectorV4.PrimedCumulator}
        (patron:string input:object{IgnisCollectorV4.CompressedCumulator})
        @doc "Splits each compressed leg into a smart-account cut and a principal/BAR cut per the \
            \ GAS_QUARTER fee-share. Optimized (DALOS audit, post-#8H) the same way as \
            \ UDC_CompressOutputCumulator above — see that function's @doc."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (fll:integer (length (at "ignis-prices" input)))
                (ignis-discount:decimal (ref-DALOS::URC_IgnisGasDiscount patron))
                (folded-obj:object{IgnisCollectorV4.CompressedCumulator}
                    (fold
                        (lambda
                            (acc:object{IgnisCollectorV4.CompressedCumulator} idx:integer)
                            (let
                                (
                                    (input-ignis-price:decimal (at idx (at "ignis-prices" input)))
                                    (input-ignis-price-discounted:decimal (* input-ignis-price ignis-discount))
                                    (input-interactor:string (at idx (at "interactors" input)))
                                    (iz-interactor-principal:bool
                                        (if (= input-interactor BAR)
                                            true
                                            false
                                        )
                                    )
                                    (smart-ignis-amount:decimal
                                        (if iz-interactor-principal
                                            0.0
                                            (* GAS_QUARTER input-ignis-price-discounted)
                                        )
                                    )
                                    (prime-ignis-amount:decimal (- input-ignis-price-discounted smart-ignis-amount))
                                    ;;
                                    (principal-interactor-position:integer (UC_FindKeyIndex (at "interactors" acc) BAR))
                                    (principal-interactor-exists:bool (!= principal-interactor-position -1))
                                )
                                (if principal-interactor-exists
                                    ;;Wen principal interactor already exists
                                    (let
                                        (
                                            (principal-interactor-current-ignis-amount:decimal (at principal-interactor-position (at "ignis-prices" acc)))
                                            (updated-interactor-ignis-amount:decimal (+ principal-interactor-current-ignis-amount prime-ignis-amount))
                                        )
                                        (if iz-interactor-principal
                                            ;;Wen interactor is principal
                                            {
                                                "ignis-prices"  : (ref-U|LST::UC_ReplaceAt (at "ignis-prices" acc) principal-interactor-position updated-interactor-ignis-amount),
                                                "interactors"   : (ref-U|LST::UC_AppL (at "interactors" acc) input-interactor)
                                            }
                                            ;;Wen interactor is not principal
                                            {
                                                "ignis-prices"  : (ref-U|LST::UC_AppL (ref-U|LST::UC_ReplaceAt (at "ignis-prices" acc) principal-interactor-position updated-interactor-ignis-amount) smart-ignis-amount),
                                                "interactors"   : (ref-U|LST::UC_AppL (at "interactors" acc) input-interactor)
                                            }
                                        )
                                    )
                                    ;;Wen principal interactor doesnt exit yet
                                    (if iz-interactor-principal
                                        ;;Wen interactor is principal
                                        {
                                            "ignis-prices"  : (ref-U|LST::UC_AppL (at "ignis-prices" acc) prime-ignis-amount),
                                            "interactors"   : (ref-U|LST::UC_AppL (at "interactors" acc) input-interactor)
                                        }
                                        ;;Wen interactor is not principal
                                        {
                                            "ignis-prices"  : (ref-U|LST::UC_AppL (ref-U|LST::UC_AppL (at "ignis-prices" acc) prime-ignis-amount) smart-ignis-amount),
                                            "interactors"   : (ref-U|LST::UC_AppL (ref-U|LST::UC_AppL (at "interactors" acc) BAR) input-interactor)
                                        }
                                    )
                                )
                            )
                        )
                        (at 0 EMPTY_CC)
                        (enumerate 0 (- fll 1))
                    )
                )
            )
            {"primed-cumulator" : folded-obj}
        )
    )
    (defun OI|UDC_ClientInfo:object{OuronetInfoV4.ClientInfo}
        (a:[string] b:[string] c:object{OuronetInfoV4.ClientIgnisCosts} d:object{OuronetInfoV4.ClientStoaCosts} e:list)
        {"pre-text"         : a
        ,"post-text"        : b
        ,"ignis"            : c
        ,"stoa"           : d
        ,"output"           : e}
    )
    (defun OI|UDC_ClientIgnisCosts:object{OuronetInfoV4.ClientIgnisCosts}
        (a:decimal b:decimal c:decimal d:string)
        {"ignis-discount"   : a
        ,"ignis-full"       : b
        ,"ignis-need"       : c
        ,"ignis-text"       : d}
    )
    (defun OI|UDC_ClientStoaCosts:object{OuronetInfoV4.ClientStoaCosts}
        (a:decimal b:decimal c:decimal d:[decimal] e:[string] f:string)
        {"stoa-discount"  : a
        ,"stoa-full"      : b
        ,"stoa-need"      : c
        ,"stoa-split"     : d
        ,"stoa-targets"   : e
        ,"stoa-text"      : f}
    )
    (defun OI|UDC_FullStoaCosts:object{OuronetInfoV4.ClientStoaCosts} (kfp:decimal)
        (let
            (
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                ;;
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (stoa-split:[decimal] (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit kfp STOAPREC))
                (stoa-targets:[string] (OI|UR_StoaTargets))
                (stoa-price:string (OI|UC_ConvertPrice (* kfp stoa-pid)))
                (stoa-text:string
                    (format "Operation costs {} STOA valued at {} with no further discounts applied." [kfp stoa-price])
                )
            )
            (OI|UDC_ClientStoaCosts
                1.0
                kfp
                kfp
                stoa-split
                stoa-targets
                stoa-text
            )
        )
    )
    (defun OI|UDC_StoaCosts:object{OuronetInfoV4.ClientStoaCosts} (patron:string kfp:decimal)
        (let
            (
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                ;;
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (stoa-discount:decimal (ref-DALOS::URC_StoaGasDiscount patron))
                (discount-percent:string (format "{}%" [(* 100.0 (- 1.0 stoa-discount))]))
                (stoa-need:decimal (floor (* stoa-discount kfp) STOAPREC))
                (stoa-split:[decimal] (ref-U|DALOS::UC_TenTwentyThirtyFourtySplit stoa-need STOAPREC))
                (stoa-targets:[string] (OI|UR_StoaTargets))
                (stoa-need-price:string (OI|UC_ConvertPrice (* stoa-need stoa-pid)))
                (stoa-text:string
                    (if (= stoa-discount 1.0)
                        (format "Operation costs {} STOA valued at {} with no further discounts applied." [stoa-need stoa-need-price])
                        (format "Operation costs {} STOA discounted by {} to {} STOA valued at {}"
                            [kfp discount-percent stoa-need stoa-need-price]
                        )
                    )
                )
            )
            (OI|UDC_ClientStoaCosts
                stoa-discount
                kfp
                stoa-need
                stoa-split
                stoa-targets
                stoa-text
            )
        )
    )
    (defun OI|UDC_NoStoaCosts:object{OuronetInfoV4.ClientStoaCosts} ()
        (OI|UDC_ClientStoaCosts
            1.0
            0.0
            0.0
            [0.0]
            [BAR]
            "Operation is free of native Stoa (STOA)"
        )
    )
    (defun OI|UDC_DynamicStoaCost:object{OuronetInfoV4.ClientStoaCosts} (patron:string kfp:decimal)
        (if (= kfp 0.0)
            (OI|UDC_NoStoaCosts)
            (OI|UDC_StoaCosts patron kfp)
        )
    )
    ;;
    (defun OI|UDC_IgnisCosts:object{OuronetInfoV4.ClientIgnisCosts} (patron:string ifp:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                ;;
                (ignis-discount:decimal (ref-DALOS::URC_IgnisGasDiscount patron))
                (discount-percent:string (format "{}%" [(* 100.0 (- 1.0 ignis-discount))]))
                (ignis-need:decimal (* ignis-discount ifp))
                (ignis-need-price (OI|UC_ConvertPrice (/ ignis-need 100.0)))
                (ignis-text:string
                    (if (= ignis-discount 1.0)
                        (format "Operation costs {} IGNIS valued at {} with no further discounts applied." [ignis-need ignis-need-price])
                        (format "Operation costs {} IGNIS discounted by {} to {} IGNIS valued at {}"
                            [(floor ifp) discount-percent ignis-need ignis-need-price]
                        )
                    )
                )
            )
            (OI|UDC_ClientIgnisCosts
                ignis-discount
                ifp
                ignis-need
                ignis-text
            )
        )
    )
    (defun OI|UDC_NoIgnisCosts:object{OuronetInfoV4.ClientIgnisCosts} ()
        (OI|UDC_ClientIgnisCosts
            1.0
            0.0
            0.0
            "Operation is free of Ouronet GAS (IGNIS)"
        )
    )
    (defun OI|UDC_DynamicIgnisCost:object{OuronetInfoV4.ClientIgnisCosts} (patron:string ifp:decimal)
        (if (= ifp 0.0)
            (OI|UDC_NoIgnisCosts)
            (OI|UDC_IgnisCosts patron ifp)
        )
    )
    ;;{5.2}  Compute [UC]
    (defun UC_IgnisWeight:decimal (key:string)
        @doc "Reads one mechanical pricing weight from the central IG|WEIGHTS map (tx, ins, \
            \ upd-per-4f, xcall, w-s..w-xl, r-s..r-xl, wipe-nonce, frag-nonce). The SINGLE \
            \ source of truth for component pricing — an unknown key fails fast via <at>."
        (at key IG|WEIGHTS)
    )
    (defun UC_IgnisDeter:decimal (key:string)
        @doc "Reads one deterrence multiplier (on the IG|TX base unit) from the central \
            \ IG|DETER map — usage/setup/auth/fee tiers + the owner-priced issuance and \
            \ AQP-family tiers (2026-09-05 batch). 1 ignis = 1 USD/EUR cent. An unknown \
            \ key fails fast via <at>."
        (at key IG|DETER)
    )
    (defun UC_IgnisLeg:decimal (leg-key:string)
        @doc "Price of ONE named internal write leg, from IG|LEGS. Charged by XI_/XB_ writers \
            \ for the persistence work a single write does — not a client-op price. Fails fast \
            \ on an unknown key."
        (at leg-key IG|LEGS)
    )
    (defun UC_IgnisComponents:decimal (op-key:string)
        @doc "The op's own computed IGNIS consumption (its real work), from IG|COMPONENTS. \
            \ Keyed by the Talos client name <ENTITY>|<FN>. Fails fast on an unknown op."
        (at op-key IG|COMPONENTS)
    )
    (defun UC_IgnisPrice:decimal (op-key:string deter-key:string)
        @doc "THE price of a client op: deterrence + its proper ignis computation. Every \
            \ URCi_* reader should bill through this, so a price lives in exactly one place. \
            \ 1 IGNIS = 1 US/EUR cent."
        (+ (UC_IgnisDeter deter-key) (UC_IgnisComponents op-key))
    )
    (defun UC_IgnisPriceScaled:decimal (op-key:string deter-key:string weight-key:string n:integer)
        @doc "Per-item variant: deter + components + n x the per-item surcharge (wipe-nonce, \
            \ frag-nonce, ...). For ops whose work scales with a nonce/receiver/hop count."
        (+ (UC_IgnisPrice op-key deter-key) (* (dec n) (UC_IgnisWeight weight-key)))
    )
    (defun UC_StoaPrice:decimal (deter-key:string)
        @doc "STOA leg for ISSUE functions: the SAME DOLLAR VALUE as the deter, converted at \
            \ the live STOA price. 1 IGNIS = 1 cent, so deter/100 = dollars; dividing by the \
            \ STOA price gives the STOA amount. STOA is hard-pegged at $0.10 today, so $40 of \
            \ deter = 400 STOA; when a real price lands the AMOUNT moves but the VALUE holds. \
            \ \
            \ CORRECTED 2026-10-02 (owner). This read a USAGE-PRICES table key for the STOA \
            \ peg, and that table is for prices of USAGE -- not for the price of STOA \
            \ itself. The canonical STOA/USD reader is U|CT::UR_STOA-PID|Price, the \
            \ DIA oracle stub, used in ~40 places across the tree INCLUDING TWICE IN THIS \
            \ MODULE a hundred lines above (OI|UDC_FullStoaCosts). This function was the \
            \ only reader of that table key anywhere, and the lone outlier in its own file. \
            \ \
            \ Both answer 0.1 today, so nothing moves. The cost was twofold and elsewhere: \
            \ the key was NEVER WRITTEN on mainnet, so every STOA-charging op died on an \
            \ uncatchable read, while [4.0] seeds it in the REPL so the divergence could \
            \ not surface in test. And writing the row would have papered over it until the \
            \ day a real oracle landed -- wiring it changes UR_STOA-PID|Price and leaves \
            \ the table untouched, so the two would then silently disagree."
        (let
            (
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
            )
            (/ (/ (UC_IgnisDeter deter-key) 100.0) (ref-U|CT|DIA::UR_STOA-PID|Price))
        )
    )
    (defun UC_FeeUnlockPrice:[decimal] ()
        @doc "Cost of unlocking fee parameters: [IGNIS STOA] = a FLAT $50 + $50, every unlock \
            \ (owner 2026-09-06). Returns the same 2-element shape the retired escalating \
            \ ladder returned, so call sites kept their structure; the <unlocks> count no longer \
            \ changes the price. That ladder (U|DEC/U|ATS/U|DPTF UC_UnlockPrice) had been dead \
            \ code since the flattening and was DELETED 2026-09-10. Used by DPTF|C_ToggleFeeLock, \
            \ ATS|C_ToggleParameterLock and SWP|C_ToggleFeeLock."
        [(UC_IgnisDeter "fee-unlock") (UC_StoaPrice "fee-unlock")]
    )
    (defun UC_FindKeyIndex:integer (key-lst:[string] key:string)
        @doc "First index of key in key-lst, or -1 if absent. Single linear scan, local to the \
            \ compress/prime pipeline below (UDC_CompressOutputCumulator/UDC_PrimeIgnisCumulator) \
            \ only — NOT a general-purpose replacement for U|LST::UC_Search, whose documented \
            \ contract (return every matching index) is different and untouched by this helper."
        (if (= (length key-lst) 0)
            -1
            (fold
                (lambda
                    (found:integer idx:integer)
                    (if (and (= found -1) (= (at idx key-lst) key)) idx found)
                )
                -1
                (enumerate 0 (- (length key-lst) 1))
            )
        )
    )
    ;;
    ;;[OURONET-INFO] Functions — shared cost/format vocabulary (relocated from INFO-ZERO;
    ;;  must live pre-Talos so Talos + all cost modules + Z_Reads presentation can reach it)
    (defun OI|UC_IfpFromOutputCumulator:decimal (input:object{IgnisCollectorV4.OutputCumulator})
        (let
            (
                (cc:[object{IgnisCollectorV4.ModularCumulator}] (at "cumulator-chain" input))
            )
            (fold
                (lambda
                    (acc:decimal idx:integer)
                    (+ acc (at "ignis" (at idx cc)))
                )
                0.0
                (enumerate 0 (- (length cc) 1))
            )
        )
    )
    (defun OI|UC_ShortAccount:string (account:string)
        (concat
            [
                (take 5 account)
                "..."
                (take -3 account)
            ]
        )
    )
    (defun OI|UC_ConvertPrice:string (input-price:decimal)
        (let
            (
                (number-of-decimals:integer (if (<= input-price 1.00) 3 2))
                (converted:decimal
                    (if (< input-price 1.00)
                        (floor (* input-price 100.0) 3)
                        (floor input-price 2)
                    )
                )
                (s:string
                    (if (< input-price 1.00)
                        "¢"
                        "$"
                    )
                )
                (ss:string "<0.001¢")
            )
            (if (< input-price 0.00001)
                (format "{}" [ss])
                (format "{}{}" [converted s])
            )
        )
    )
    (defun OI|UC_FormatIndex:string (index:decimal)
        (let
            (
                (fi:decimal (floor index 12))
                (fis:string (format "{}" [fi]))
                (l1:string (take -3 fis))
                (l2:string (take -3 (drop -3 fis)))
                (l3:string (take -3 (drop -6 fis)))
                (l4:string (take -3 (drop -9 fis)))
                (whole:string (drop -13 fis))
            )
            (concat
                [whole ",[" l4 "." l3 "." l2 "." l1 "]"]
            )
        )
    )
    (defun OI|UC_FormatTokenAmount:string (amount:decimal)
        (format "{}" [(floor amount 4)])
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    (defun URC_Exception (account:string)
        (contains account GAS_EXCEPTION)
    )
    (defun URC_ZeroEliteGAZ (sender:string receiver:string)
        (let
            (
                (t1:bool (URC_Exception sender))
                (t2:bool (URC_Exception receiver))
            )
            (or t1 t2)
        )
    )
    (defun URC_ZeroGAZ:bool (id:string sender:string receiver:string)
        (let
            (
                (t1:bool (URC_ZeroGAS id sender))
                (t2:bool (URC_Exception receiver))
            )
            (or t1 t2)
        )
    )
    (defun URC_ZeroGAS:bool (id:string sender:string)
        (let
            (
                (t1:bool (URC_IsVirtualGasZeroAbsolutely id))
                (t2:bool (URC_Exception sender))
            )
            (or t1 t2)
        )
    )
    (defun URC_IsVirtualGasZeroAbsolutely:bool (id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (t1:bool (URC_IsVirtualGasZero))
                (gas-id:string (ref-DALOS::UR_IgnisID))
                (t2:bool (if (or (= gas-id BAR)(= id gas-id)) true false))
            )
            (or t1 t2)
        )
    )
    (defun URC_IsVirtualGasZero:bool ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (if (ref-DALOS::UR_VirtualToggle)
                false
                true
            )
        ) 
    )
    (defun URC_IsNativeGasZero:bool ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (if (ref-DALOS::UR_NativeToggle)
                false
                true
            )
        )
    )
    ;;
    ;;[DALOS-URCi] cost readers — the single source for each DALOS client op's tier choice.
    ;;  DALOS deploys below IGNIS (cannot host these); Talos bills through them and the Z_Reads
    ;;  presentation derives its preview from the same call, so billing and preview never drift.
    (defun DALOS|URCi_ControlSmartAccount:object{IgnisCollectorV4.OutputCumulator} (account:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_ControlSmartAccount" "setup")
            account (URC_IsVirtualGasZero) [])
    )
    (defun DALOS|URCi_RotateGovernor:object{IgnisCollectorV4.OutputCumulator} (account:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_RotateGovernor" "auth")
            account (URC_IsVirtualGasZero) [])
    )
    (defun DALOS|URCi_RotateGuard:object{IgnisCollectorV4.OutputCumulator} (account:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_RotateGuard" "auth")
            account (URC_IsVirtualGasZero) [])
    )
    (defun DALOS|URCi_RotateStoa:object{IgnisCollectorV4.OutputCumulator} (account:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_RotateStoa" "auth")
            account (URC_IsVirtualGasZero) [])
    )
    (defun DALOS|URCi_RotateSovereign:object{IgnisCollectorV4.OutputCumulator} (account:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_RotateSovereign" "auth")
            account (URC_IsVirtualGasZero) [])
    )
    (defun DALOS|URCi_UpdateEliteAccount:object{IgnisCollectorV4.OutputCumulator} (patron:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_UpdateEliteAccount" "usage")
            patron (URC_IsVirtualGasZero) [])
    )
    (defun DALOS|URCi_UpdateEliteAccountSquared:object{IgnisCollectorV4.OutputCumulator} (patron:string)
        (UDC_ConstructOutputCumulator
            (UC_IgnisPrice "DALOS|C_UpdateEliteAccountSquared" "usage")
            patron (URC_IsVirtualGasZero) [])
    )
    ;;  STOA-billed DALOS ops: the URCi returns the native fair price (the tier "key" single-sourced)
    (defun DALOS|URCi_DeploySmartAccount:decimal ()
        @doc "STOA price of deploying a smart Ouronet account: $10 of value, converted at the live \
            \ STOA price (UC_StoaPrice). Returns 0.0 while DALOS's account-creation-stoa switch \
            \ is OFF, so onboarding is free even when global STOA collection is ON — that switch \
            \ is the single gate, and both the exec path and the INFO preview read it here."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (if (ref-DALOS::UR_AccountCreationStoa) (UC_StoaPrice "acct-smart") 0.0)
        )
    )
    (defun DALOS|URCi_DeployStandardAccount:decimal ()
        @doc "STOA price of deploying a standard Ouronet account: $5 of value, converted at the live \
            \ STOA price (UC_StoaPrice). Returns 0.0 while DALOS's account-creation-stoa switch \
            \ is OFF, so onboarding is free even when global STOA collection is ON — that switch \
            \ is the single gate, and both the exec path and the INFO preview read it here."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (if (ref-DALOS::UR_AccountCreationStoa) (UC_StoaPrice "acct-standard") 0.0)
        )
    )
    (defun OI|UR_StoaTargets:[string] ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            [
                (at 2 (ref-DALOS::UR_DemiurgoiID))
                DALOS|SC_NAME
                (at 1 (ref-DALOS::UR_DemiurgoiID))
                OUROBOROS|SC_NAME
            ]
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    (defun UEV_TwentyFourPrecision (amount:decimal)
        @doc "Enforces a 24 Precision, for use with IGNIS Token."
        (enforce
            (= (floor amount 24) amount)
            (format "The GAS Amount of {} is not a valid GAS Amount decimal wise" [amount])
        )
    )
    (defun UEV_Patron (patron:string)
        @doc "Capability that ensures a DALOS account can act as gas payer, enforcing all necesarry restrictions"
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (if (ref-DALOS::UR_AccountType patron)
                (do
                    (enforce (= patron DALOS|SC_NAME) "Only the DALOS Account can be a Smart Patron")
                    (ref-DALOS::CAP_EnforceAccountOwnership DALOS|SC_NAME)
                )
                (ref-DALOS::CAP_EnforceAccountOwnership patron)
            )
        )
    )
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;Protection: Class 3 — Custom: IGNIS|C>COLLECT
    (defun XI_IgnisCollector (patron:string interactor:string amount:decimal)
        (require-capability (IGNIS|C>COLLECT patron interactor amount))
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (collector:string
                    (if (= interactor BAR)
                        (ref-DALOS::UR_Tanker)
                        interactor
                    )
                )
            )
            (ref-DALOS::XE_IgnisIncrement false amount)
            (XI_IgnisTransfer patron collector amount)
        )
    )
    ;;Protection: Class 3 — Custom: IGNIS|C>TRANSFER
    (defun XI_IgnisTransfer (sender:string receiver:string ta:decimal)
        (require-capability (IGNIS|C>TRANSFER sender receiver ta))
        (XI_IgnisDebit sender ta)
        (XI_IgnisCredit receiver ta)
    )
    ;;Protection: Class 3 — Custom: IGNIS|C>DEBIT
    (defun XI_IgnisDebit (sender:string ta:decimal)
        (require-capability (IGNIS|C>DEBIT sender ta))
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::XB_UpdateBalance sender false 
                (- (ref-DALOS::UR_TF_AccountSupply sender false) ta)
            )
        )
    )
    ;;Protection: Class 3 — Custom: IGNIS|C>CREDIT
    (defun XI_IgnisCredit (receiver:string ta:decimal)
        (require-capability (IGNIS|C>CREDIT receiver))
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::XB_UpdateBalance receiver false 
                (+ (ref-DALOS::UR_TF_AccountSupply receiver false) ta)
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XB_MoveDalosFuel (executor:string executee:string amount:decimal)
        @doc "Move native STOA fuel in a SINGLE PASS, from one account to another. A ZERO amount is a NO-OP, not a transfer: Stoa's coin \
            \ enforces (> amount 0.0), so passing 0.0 aborts the whole transaction. Zero legs are \
            \ NORMAL -- the account-creation STOA switch prices onboarding at 0.0 while it is OFF, \
            \ and a small dollar-pegged amount can round one of the four legs to zero. This guard \
            \ is why neither the fee path nor LIQUID can call coin.transfer directly. \
            \ \
            \ MOVE vs COLLECT: this moves fuel BETWEEN two accounts (LIQUID's migrate / wrap / \
            \ unwrap). XB_CollectDalosFuel takes a SPLIT and fans one payment out to the four \
            \ protocol accounts. Same zero-guard underneath, two different jobs, two names. \
            \ \
            \ THIS IS THE PROTECTION POINT FOR THE WHOLE STOA PATH. Every collector -- full, \
            \ discounted, triggered -- funnels its four legs through here, so gating HERE gates \
            \ all of them. P|UEV_IMC checks the transaction's signatures against the registered \
            \ inter-module guards, which is depth-invariant: it gives the same answer at any \
            \ call depth, so repeating it at every level above would be identical work for an \
            \ identical answer."
        (P|UEV_IMC)
        (if (> amount 0.0)
            (let
                (
                    (ref-coin:module{stoa-ns.fungible-v1} coin)
                )
                (ref-coin::transfer executor executee amount)
            )
            "Zero STOA leg -- nothing transferred"
        )
    )
    ;;Protection: Class 1 — Innate protection offered by XB_MoveDalosFuel
    (defun XB_CollectDalosFuel (patron:string amount:decimal)
        @doc "COLLECT native STOA fuel from <patron>'s Stoa account and fan it out over the \
            \ protocol's INNATE 10/20/30/40 split -- 10% Demiourgos.Holdings, 30% Ouronet \
            \ Maintenance, 40% STOA-Ouroboros, 20% STOA-Dalos (the gas station). \
            \ \
            \ THE SPLIT IS NOT A PARAMETER, deliberately. It used to be, and that let a caller \
            \ hand this function any four numbers -- including four that do not sum to the \
            \ amount, or that pay the wrong accounts. There is no legitimate second split, so \
            \ taking one as input could only ever be a way to get it wrong. \
            \ \
            \ MOVE vs COLLECT: XB_MoveDalosFuel moves fuel BETWEEN two accounts (LIQUID's \
            \ migrate / wrap / unwrap). This one collects it TO the protocol."
            (let
                (
                    (ref-DALOS:module{OuronetDalosV3} DALOS)
                    (demiurgoi:[string] (ref-DALOS::UR_DemiurgoiID))
                    (stoa-sender:string (ref-DALOS::UR_AccountStoa patron))
                    (split:[decimal] (ref-DALOS::URC_SplitSTOAPricesFull amount))
                )
                (do
                    (XB_MoveDalosFuel stoa-sender (ref-DALOS::UR_AccountStoa (at 2 demiurgoi)) (at 0 split))
                    (XB_MoveDalosFuel stoa-sender (ref-DALOS::UR_AccountStoa (at 1 demiurgoi)) (at 2 split))
                    (XB_MoveDalosFuel stoa-sender (ref-DALOS::UR_AccountStoa OUROBOROS|SC_NAME) (at 3 split))
                    (XB_MoveDalosFuel stoa-sender (ref-DALOS::UR_AccountStoa DALOS|SC_NAME) (at 1 split))
                )
            )
    )
    ;;Protection: Class 1 — Innate protection offered by XB_CollectStoaFull
    (defun XB_CollectStoaDiscountedFrom (patron:string discount-account:string amount:decimal trigger:bool)
        @doc "Discounted STOA collection: the FULL collector applied to an amount that has first \
            \ been clamped by <discount-account>'s Elite discount. \
            \ \
            \ That is the whole difference, and it is worth stating because it used to be a \
            \ SECOND 25-line copy of the collector that differed from the full one in a single \
            \ expression. The discount applies to the TOTAL before the split -- \
            \ URC_SplitSTOAPrices is literally UC_TenTwentyThirtyFourtySplit of (discount x \
            \ price) -- so discounting the amount and collecting in full is not an approximation \
            \ of the old behaviour, it IS the old behaviour. \
            \ \
            \ <discount-account> is usually the patron; it differs only where the spec says the \
            \ discount follows the asset rather than the payer."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (XB_CollectStoaFull patron
                (* (ref-DALOS::URC_StoaGasDiscount discount-account) amount) trigger)
        )
    )
    ;;Protection: Class 1 — Innate protection offered by XB_CollectDalosFuel
    (defun XB_CollectStoaFull (patron:string amount:decimal trigger:bool)
        @doc "THE STOA COLLECTOR -- charges <amount> in full, no Elite discount. Every other STOA \
            \ entrypoint in this module is a wrapper on it. <trigger> true means collection is \
            \ switched OFF and the call is a documented no-op."
        (if (not trigger)
            (XB_CollectDalosFuel patron amount)
            (format "While Stoa Collection is {}, the {} STOA could not be collected" [trigger amount])
        )
    )
    ;;Protection: Class 1 — Innate protection offered by XB_CollectStoaDiscountedFrom
    (defun XB_CollectStoaWithTrigger (patron:string amount:decimal trigger:bool)
        @doc "Discounted STOA collection with an EXPLICIT trigger. Discount is read from the \
            \ patron's own account."
        (XB_CollectStoaDiscountedFrom patron patron amount trigger)
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_CollectStoa (patron:string amount:decimal)
        @doc "Discounted STOA collection, trigger read from the live native-gas switch. The \
            \ ordinary entrypoint: 28 call sites across 17 modules use this one."
        (P|UEV_IMC)
        (XB_CollectStoaWithTrigger patron amount (URC_IsNativeGasZero))
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_CollectIgnis
        (patron:string input-output-cumulator:object{IgnisCollectorV4.OutputCumulator})
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (compressed-cumulator:object{IgnisCollectorV4.CompressedCumulator}
                    (UDC_CompressOutputCumulator input-output-cumulator)
                )
                (primed-cumulator:object{IgnisCollectorV4.PrimedCumulator}
                    (UDC_PrimeIgnisCumulator patron compressed-cumulator)
                )
                (ignis-prices:[decimal] (at "ignis-prices" (at "primed-cumulator" primed-cumulator)))
                (ignis-sum:decimal (fold (+) 0.0 ignis-prices))
                ;;RT-I-001 FIX (2026-09-15, owner design confirmed). This read
                ;;`(ref-DALOS::UR_AccountType patron)` -- the `smart-contract` flag, which
                ;;XI_DeploySmartAccount sets to `true` UNCONDITIONALLY for EVERY smart account,
                ;;including the seven system ones and every user account created through the
                ;;PERMISSIONLESS client wrapper DALOS|C_DeploySmartAccount (TS01-C1:311).
                ;;
                ;;OWNER: "an IGNIS gas payer account can only be a STANDARD account. A smart account
                ;;can never be a gassless payer, EXCEPT one single account hardcoded into the code,
                ;;to allow admin-based gassless IGNIS transactions -- the Ouroboros daily minter uses
                ;;such a gassless patron. No other smart account should have this property."
                ;;
                ;;That account is `GOV|DALOS|SC_NAME`: 03_DSP+.pact binds
                ;;`(defconst GASLESS-PATRON (URC_Gassless))` and `URC_Gassless` returns it. But that
                ;;was a CALLER-SIDE CONVENTION, not an enforcement -- DSP chose to pass one account
                ;;while this line exempted any smart one. RT-C-001's lesson in a new place: a
                ;;convention that is honoured is indistinguishable from a rule that is enforced,
                ;;until someone does not honour it. The GAS_PAYER Case 3 custom-code door let an
                ;;attacker write the patron into their OWN transaction text, where DSP's discipline
                ;;has no reach at all -- see RedTeam/[RT-I]_GasStation.repl.
                ;;
                ;;SAFE TO NARROW, MEASURED: resolving every call site that passes a smart-account
                ;;constant as a FIRST argument, against the callee's actual first PARAMETER NAME,
                ;;gives 37 genuine `patron` slots and ALL 37 are in 03_DSP+.pact. The sovereign hits
                ;;that looked like patrons are not -- VST::C_Freeze takes `freezer`, C_Sleep takes
                ;;`sleeper`, C_Hibernate takes `hibernator`, SWPLC::C_Fuel takes `account`. Nothing
                ;;outside DSP relies on this exemption.
                (iz-gassles-patron:bool (= patron (ref-DALOS::GOV|DALOS|SC_NAME)))
                (virtual-gas-toggle:bool (ref-DALOS::UR_VirtualToggle))
            )
            (if (and (!= ignis-sum 0.0) (not iz-gassles-patron))
                (if virtual-gas-toggle
                    (with-capability (IGNIS|C>DC patron)
                        (let
                            (
                                (icl:integer (length ignis-prices))
                                (primed-collector:object{IgnisCollectorV4.CompressedCumulator} 
                                    (at "primed-cumulator" primed-cumulator)
                                )
                            )
                            (map
                                (lambda
                                    (idx:integer)
                                    (let
                                        (
                                            (interactor:string (at idx (at "interactors" primed-collector)))
                                            (amount:decimal (at idx (at "ignis-prices" primed-collector)))
                                        )
                                        ;;A leg priced at 0.0 (or, if ever misconfigured, negative) is a
                                        ;;legitimately free leg for THIS interactor within an otherwise-
                                        ;;billable bundle — skip collecting it instead of hitting
                                        ;;IGNIS|C>TRANSFER's unconditional (> ta 0.0) enforce, which would
                                        ;;otherwise abort the whole batch over one free leg (DALOS audit
                                        ;;#8H). Ties into the same IGNIS|S>FREE event already used for the
                                        ;;all-free case, so a free leg is still observable on-chain.
                                        (if (> amount 0.0)
                                            (with-capability (IGNIS|C>COLLECT patron interactor amount)
                                                (XI_IgnisCollector patron interactor amount)
                                            )
                                            (with-capability (IGNIS|S>FREE) true)
                                        )
                                    )
                                )
                                (enumerate 0 (- icl 1))
                            )
                            (ref-DALOS::XE_IncrementOuronetAccountNonce patron)
                        )
                    )
                    (with-capability (IGNIS|S>FREE)
                        true
                    )
                )
                (with-capability (IGNIS|S>FREE)
                    true
                )
            )
        )
    )
    ;;{5.7}  User [A/C]
    (defun C_DonateStoa (executor:string amount:decimal)
        @doc "DONATE native STOA to the protocol -- the ONE legitimate standalone use of the \
            \ collection machinery, and the reason that machinery is otherwise protected. \
            \ \
            \ Every other collector here runs as part of an operation that is CHARGING a fee; none \
            \ may be called on its own, which is why they are X_ and IMC-gated. A donation is the \
            \ inverse: nobody is being charged, someone is giving. That makes it a true client \
            \ function. \
            \ \
            \ PATRONLESS by design: you cannot ask an account donating STOA to also pay IGNIS for \
            \ the privilege of donating. The donor is the EXECUTOR -- their own STOA, their own \
            \ initiative. \
            \ \
            \ Collected in FULL, no Elite discount: a discount on a voluntary gift is meaningless. \
            \ The same four-way split (10/30/40/20) applies as to any fee."
        (XB_CollectStoaFull executor amount false)
    )
    ;;
    ;;

)

;; --- tables for 02_IGNIS.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_01/2_Core/04_BRD.pact =====================
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface BrandingV3
    @doc "Interface Exposing the Branding Functions needed to create the Branding Functionality \
        \ Entities are DPTF DPMF DPSF DPNF ATSPairs SWPairs \
        \ Should Future entities be added, they too can be branded via this module \
        \ UR(Utility-Read), URC(Utility-Read-Compute), UDC(Utility-Data-Composition) \
        \ are NOT sorted alphabetically"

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
    (defschema Schema
        logo:string
        description:string
        website:string
        social:[object{SocialSchema}]
        flag:integer
        genesis:time
        premium-until:time
    )
    (defschema SocialSchema
        social-media-name:string
        social-media-link:string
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
    (defun UDC_BrandingLogo:object{Schema} (input:object{Schema} logo:string))
    (defun UDC_BrandingDescription:object{Schema} (input:object{Schema} description:string))
    (defun UDC_BrandingWebsite:object{Schema} (input:object{Schema} website:string))
    (defun UDC_BrandingSocial:object{Schema} (input:object{Schema} social:[object{SocialSchema}]))
    (defun UDC_BrandingFlag:object{Schema} (input:object{Schema} flag:integer))
    (defun UDC_BrandingPremium:object{Schema} (input:object{Schema} premium:time))
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;
    (defun UR_Branding:object{Schema} (id:string pending:bool))
    (defun UR_Logo:string (id:string pending:bool))
    (defun UR_Description:string (id:string pending:bool))
    (defun UR_Website:string (id:string pending:bool))
    (defun UR_Social:[object{SocialSchema}] (id:string pending:bool))
    (defun UR_Flag:integer (id:string pending:bool))
    (defun UR_Genesis:time (id:string pending:bool))
    (defun UR_PremiumUntil:time (id:string pending:bool))
    ;;
    (defun URC_MaxBluePayment (account:string))
    (defun URCi_UpgradeBranding:decimal (months:integer))
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;
    (defun XE_Issue (entity-id:string))
    (defun XE_UpdatePendingBranding (entity-id:string logo:string description:string website:string social:[object{SocialSchema}]))
    (defun XE_UpgradeBranding:decimal (entity-id:string entity-owner-account:string months:integer))
    ;;{5.7}  User [A/C]
    ;;
    (defun A_Live (patron:string executor:string entity-id:string))
    (defun A_SetFlag (patron:string executor:string entity-id:string flag:integer))


    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun UDC_BrandingGenesis:object{Schema} (input:object{Schema} genesis:time))
)

(module BRD GOV
    @doc "BRD — the branding core for all Ouronet entities (DPTF, DPOF, ATS pairs, SWP pairs \
        \ and future ones), implementing BrandingV2. It stores per-entity live and pending \
        \ branding (logo, description, website, socials, flag, genesis, premium-until) in \
        \ BRD|BrandingTable; owners edit pending data then push it live, an admin sets \
        \ flags, and blue-flag premium upgrades are priced in STOA by Elite tier."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements BrandingV3)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DPTF                               (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|BRD_ADMIN)))
    (defcap GOV|BRD_ADMIN ()                            (enforce-guard GOV|MD_DPTF))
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
    (defcap P|BRD|CALLER ()
        true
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
        (with-capability (GOV|BRD_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|BRD_ADMIN)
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
        (with-capability (GOV|BRD_ADMIN)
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
        (with-capability (GOV|BRD_ADMIN)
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
                (mg:guard (create-capability-guard (P|BRD|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    ;;"this entity has never held premium", as a deliberate sentinel rather than an accident.
    ;;<premium-until> used to be `(at "block-time" (chain-data))` inside this `defconst`, which Pact
    ;;evaluates ONCE at module load -- so it was BRD's own deploy timestamp, shared by every entity
    ;;and drifting with each redeploy. A fresh entity has no premium at all, and the honest encoding
    ;;of that is a fixed point in the past that no clock can overtake.
    (defconst BRD|NO_PREMIUM:time (time "1970-01-01T00:00:00Z"))
    ;;<genesis> here is a PLACEHOLDER ONLY -- same defconst problem, and a birth date must be the
    ;;entity's own. <XE_Issue> overwrites it with the issuance time; see the note there.
    (defconst BRD|DEFAULT
        {"logo"                 : BAR
        ,"description"          : BAR
        ,"website"              : BAR
        ,"social"               : [SOCIAL|EMPTY]
        ,"flag"                 : 3
        ,"genesis"              : (at "block-time" (chain-data))
        ,"premium-until"        : BRD|NO_PREMIUM}
    )
    (defconst SOCIAL|EMPTY
        {"social-media-name"    : BAR
        ,"social-media-link"    : BAR}
    )
    ;;{3.2}  schemas
    ;;
    (defschema BRD|PropertiesSchema
        branding:object{BrandingV3.Schema}
        branding-pending:object{BrandingV3.Schema}
    )
    ;;{3.3}  tables
    (deftable BRD|BrandingTable:{BRD|PropertiesSchema})

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    (defcap BRD|C>ADMIN_SET (flag:integer)
        @event
        (compose-capability (GOV|BRD_ADMIN))
        (enforce (contains flag (enumerate 0 4)) "Invalid Integer Flag")
        (compose-capability (SECURE))
    )
    (defcap BRD|C>LIVE ()
        @event
        (compose-capability (GOV|BRD_ADMIN))
        (compose-capability (SECURE))
    )
    (defcap BRD|C>UPGRADE (entity-id:string entity-owner-account:string months:integer)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (mp:integer (URC_MaxBluePayment entity-owner-account))
                (flag:integer (UR_Flag entity-id false))
                (premium:time (UR_PremiumUntil entity-id false))
                (current:time (at "block-time" (chain-data)))
                (remaining:decimal (diff-time premium current))
            )
        ;;1] Enforces <entity-id> ownership
            (ref-DALOS::CAP_EnforceAccountOwnership entity-owner-account)
        ;;2] Flags 0 and 4 cannot be upgraded
            (enforce (!= flag 0) "Golden Flag cannot be upgraded")
            (enforce (!= flag 4) "Red Flag cannot be upgraded")
        ;;3] Max Payments in months depends on <entity-owner-account> Elite Account Level
            (enforce (<= months mp) "Invalid Months Integer")
        ;;4] Upgrading can only be done if premium time is less than 15 days. Also works when no premium time is available.
            (enforce (< remaining 1296000.0) "Blue Flag has more than 15 days remainig!")
        ;;5] Capability needed for accesing <XI_UpdateBrandingData>
            (compose-capability (SECURE))
        )
    )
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
    ;;
    (defun UDC_BrandingLogo:object{BrandingV3.Schema} (input:object{BrandingV3.Schema} logo:string)
        (+
            {"logo" : logo}
            (remove "logo" input)
        )
    )
    (defun UDC_BrandingDescription:object{BrandingV3.Schema} (input:object{BrandingV3.Schema} description:string)
        (+
            {"description" : description}
            (remove "description" input)
        )
    )
    (defun UDC_BrandingWebsite:object{BrandingV3.Schema} (input:object{BrandingV3.Schema} website:string)
        (+
            {"website" : website}
            (remove "website" input)
        )
    )
    (defun UDC_BrandingSocial:object{BrandingV3.Schema} (input:object{BrandingV3.Schema} social:[object{BrandingV3.SocialSchema}])
        (+
            {"social" : social}
            (remove "social" input)
        )
    )
    (defun UDC_BrandingFlag:object{BrandingV3.Schema} (input:object{BrandingV3.Schema} flag:integer)
        (enforce (contains flag (enumerate 0 4)) "Invalid Flag Integer")
        (+
            {"flag" : flag}
            (remove "flag" input)
        )
    )
    (defun UDC_BrandingPremium:object{BrandingV3.Schema} (input:object{BrandingV3.Schema} premium:time)
        (+
            {"premium-until" : premium}
            (remove "premium-until" input)
        )
    )
    ;;MODULE-ONLY, unlike its six siblings above, and deliberately so: declaring it in
    ;;the BrandingV2 interface would bump the interface and pull every consumer along
    ;;under the cascade rule, for a constructor only <XE_Issue> needs. The siblings are
    ;;interface-declared because external modules build branding objects with them;
    ;;nothing outside BRD sets a genesis.
    (defun UDC_BrandingGenesis:object{BrandingV3.Schema} (input:object{BrandingV3.Schema} genesis:time)
        (+
            {"genesis" : genesis}
            (remove "genesis" input)
        )
    )
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    (defun UR_Branding:object{BrandingV3.Schema} (id:string pending:bool)
        (if pending
            (with-read BRD|BrandingTable id
                { "branding-pending" := b }
                b
            )
            (with-read BRD|BrandingTable id
                { "branding" := b }
                b
            )
        )
    )
    (defun UR_Logo:string (id:string pending:bool)
        (at "logo" (UR_Branding id pending))
    )
    (defun UR_Description:string (id:string pending:bool)
        (at "description" (UR_Branding id pending))
    )
    (defun UR_Website:string (id:string pending:bool)
        (at "website" (UR_Branding id pending))
    )
    (defun UR_Social:[object{BrandingV3.SocialSchema}] (id:string pending:bool)
        (at "social" (UR_Branding id pending))
    )
    (defun UR_Flag:integer (id:string pending:bool)
        (at "flag" (UR_Branding id pending))
    )
    (defun UR_Genesis:time (id:string pending:bool)
        (at "genesis" (UR_Branding id pending))
    )
    (defun UR_PremiumUntil:time (id:string pending:bool)
        (at "premium-until" (UR_Branding id pending))
    )
    (defun URC_MaxBluePayment (account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (mt:integer (ref-DALOS::UR_Elite-Tier-Major account))
            )
            (if (<= mt 2)
                1
                (if (and (> mt 2)(< mt 5))
                    2
                    3
                )
            )
        )
    )
    (defun URCi_UpgradeBranding:decimal (months:integer)
        @doc "Blue-flag upgrade cost = months * UsagePrice(\"blue\"), a STOA price. \
            \ \"blue\" is DERIVED from IG|DETER \"branding-blue\" via UC_StoaPrice, so the month \
            \ carries a fixed DOLLAR value ($25 = 250 STOA at the $0.10 peg) and the amount \
            \ moves with the oracle while the value does not. Single source for both the \
            \ XE_UpgradeBranding write (exec billing) and every C_UpgradeBranding INFO preview."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (* (dec months) (ref-DALOS::UR_UsagePrice "blue"))
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_Issue (entity-id:string)
        @doc "Creates the branding row for <entity-id>, stamping <genesis> and \
            \ <premium-until> with the issuance time."
        (P|UEV_IMC)
        ;;<genesis> IS STAMPED HERE, PER ISSUANCE. It used to come straight from the
        ;;BRD|DEFAULT defconst, and Pact evaluates a defconst ONCE at module load -- so
        ;;every entity ever issued inherited BRD's OWN DEPLOY TIME as its birth date,
        ;;identical for all of them and different after every redeploy.
        ;;
        ;;<premium-until> is NOT stamped with the issuance time: a fresh entity has never
        ;;held premium, and BRD|NO_PREMIUM says exactly that at a fixed point no clock can
        ;;overtake. Stamping it with "now" would read as "premium expired this instant",
        ;;which is a different claim and one that depends on when the row was written.
        ;;Fixed 2026-09-12, owner-authorised.
        (let
            (
                (fresh:object{BrandingV3.Schema}
                    (UDC_BrandingGenesis BRD|DEFAULT (at "block-time" (chain-data))))
            )
            (insert BRD|BrandingTable entity-id
                {"branding"                 : fresh
                ,"branding-pending"         : fresh}
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_UpdatePendingBranding (entity-id:string logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        @doc "Updates <pending-branding> with new branding data. \
            \ This is done by <entity-id> owners to brand their <entity-id> \
            \ Branding Administrator must afterwards set this <pending-branding> data to live, \
            \ in order to activate the actual branding for the <entity-id>"
        (P|UEV_IMC)
        (let
            (
                (pending:object{BrandingV3.Schema} (UR_Branding entity-id true))
                (p1:object{BrandingV3.Schema} (UDC_BrandingLogo pending logo))
                (p2:object{BrandingV3.Schema} (UDC_BrandingDescription p1 description))
                (p3:object{BrandingV3.Schema} (UDC_BrandingWebsite p2 website))
                (p4:object{BrandingV3.Schema} (UDC_BrandingSocial p3 social))
            )
            (with-capability (SECURE)
                (XI_UpdateBrandingData entity-id true p4)
            )
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          BRD|C>UPGRADE
    (defun XE_UpgradeBranding:decimal (entity-id:string entity-owner-account:string months:integer)
        @doc "Upgrades Branding for <entity-id> to Blue Flag; Initial Cost set at 25 STOA per Month \
            \ STOA Cost may be adjusted in the future reflecting STOA Value \
            \ Number of months can be 1, 2 or 3, depending on <entity-owner-account> Major Elite Tier \
            \ Returns the value in STOA that is due to be collected \
            \ \
            \ \
            \ Upgrading a <4> Red Flag is not possible \
            \ \
            \ Upgrading a <3> Gray Flag, converts it to a <1> Blue Flag, and moves <pending-branding> to <live-branding> \
            \       essentialy setting the branding to live; Usefull when you dont need to wait for Branding Administrator \
            \       to manualy set the branding to live \
            \   When upgrading from a <3> Gray Flag, it is recommended to upgrade the <pending-branding> Data First \
            \       so as to benefit from the autonomic moving of the branding to live \
            \ \
            \ Upgrading a <2> Green Flag, converts it to a <1> Blue Flag \
            \       Keeps branding Data as is for both <branding> and <branding-pending> \
            \ \
            \ Upgrading a <1> Blue Flag is allowed if the <entity-id> remaining premium time is less than 15 days \
            \       This Extends the Premium Time \
            \       Keeps branding Data as is for both <branding> and <branding-pending> \
            \ \
            \ Upgrading a <0> Golden Flag is restricted, as Golden Flags are higher in hierachy than Blue Flags"
        (P|UEV_IMC)
        (with-capability (BRD|C>UPGRADE entity-id entity-owner-account months)
            (let
                (
                    (branding:object{BrandingV3.Schema} (UR_Branding entity-id false))
                    (branding-pending:object{BrandingV3.Schema} (UR_Branding entity-id true))
                    (flag:integer (UR_Flag entity-id false))
                    (premium:time (UR_PremiumUntil entity-id false))
                    (current:time (at "block-time" (chain-data)))
                    (seconds:decimal (fold (*) 1.0 [86400.0 30.0 (dec months)]))
                    (payment:decimal (URCi_UpgradeBranding months))
                    ;;THE EXTENSION BASE IS CLAMPED TO NOW WHEN THE PREMIUM HAS
                    ;;LAPSED. This used to be (add-time premium seconds) flat: correct
                    ;;for a LIVE subscription, where extending from the stored date
                    ;;loses no time between renewals, and wrong for a lapsed one -- the
                    ;;buyer paid for 30 days measured from a date already gone and got a
                    ;;BLUE flag with ZERO usable premium. Fixed 2026-09-12,
                    ;;owner-authorised; pinned by modules/SWP.repl <<SWP-G24>>.
                    (premium-until:time
                        (add-time
                            (if (> (diff-time premium current) 0.0) premium current)
                            seconds
                        )
                    )

                    (as-is1:object{BrandingV3.Schema} (UDC_BrandingFlag branding 1))
                    (as-is2:object{BrandingV3.Schema} (UDC_BrandingPremium as-is1 premium-until))

                    (from-pending1:object{BrandingV3.Schema} (UDC_BrandingFlag branding-pending 1))
                    (from-pending2:object{BrandingV3.Schema} (UDC_BrandingPremium from-pending1 premium-until))

                    (np1:object{BrandingV3.Schema} (UDC_BrandingLogo branding-pending BAR))
                    (np2:object{BrandingV3.Schema} (UDC_BrandingDescription np1 BAR))
                    (np3:object{BrandingV3.Schema} (UDC_BrandingWebsite np2 BAR))
                    (np4:object{BrandingV3.Schema} (UDC_BrandingSocial np3 [SOCIAL|EMPTY]))
                )
                (if (= flag 3)
                    (do
                        (XI_UpdateBrandingData entity-id false from-pending2)
                        (XI_UpdateBrandingData entity-id true np4)
                    )
                    (XI_UpdateBrandingData entity-id false as-is2)
                )
                payment
            )
        )
    )
    ;;
    ;;Protection: Class 2 — SECURE
    (defun XI_UpdateBrandingData (entity-id:string pending:bool branding:object{BrandingV3.Schema})
        (require-capability (SECURE))
        (if pending
            (update BRD|BrandingTable entity-id
                {"branding-pending" : branding}
            )
            (update BRD|BrandingTable entity-id
                {"branding" : branding}
            )
        )
    )
    ;;{5.7}  User [A/C]
    ;;
    (defun A_Live (patron:string executor:string entity-id:string)
        @doc "ADMIN: promotes <entity-id>'s pending Branding to live, resetting the pending slot. \
            \ <executor> is the Branding Administrator; ownership is enforced here directly, \
            \ because BRD|C>LIVE composes the SHARED GOV|BRD_ADMIN keyset and therefore proves \
            \ admin-ness without proving WHICH account acted."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (BRD|C>LIVE)
            (let
                (
                    (branding-pending:object{BrandingV3.Schema} (UR_Branding entity-id true))
                    (flag:integer (UR_Flag entity-id false))
                    (updated-flag:integer (if (<= flag 1) flag 2))
                    (updated-branding:object{BrandingV3.Schema} (UDC_BrandingFlag branding-pending updated-flag))
                    (np1:object{BrandingV3.Schema} (UDC_BrandingLogo branding-pending BAR))
                    (np2:object{BrandingV3.Schema} (UDC_BrandingDescription np1 BAR))
                    (np3:object{BrandingV3.Schema} (UDC_BrandingWebsite np2 BAR))
                    (np4:object{BrandingV3.Schema} (UDC_BrandingSocial np3 [SOCIAL|EMPTY]))
                )
                (XI_UpdateBrandingData entity-id false updated-branding)
                (XI_UpdateBrandingData entity-id true np4)
            )
        )
    )
    (defun A_SetFlag (patron:string executor:string entity-id:string flag:integer)
        @doc "ADMIN: forcibly sets the Branding Flag of <entity-id>. \
            \ <executor> is the Branding Administrator; ownership is enforced here directly, \
            \ because BRD|C>ADMIN_SET composes the SHARED GOV|BRD_ADMIN keyset and therefore \
            \ proves admin-ness without proving WHICH account acted."
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (BRD|C>ADMIN_SET flag)
            (let
                (
                    (existing-branding:object{BrandingV3.Schema} (UR_Branding entity-id false))
                    (modified-branding:object{BrandingV3.Schema} (UDC_BrandingFlag existing-branding flag))
                )
                (XI_UpdateBrandingData entity-id false modified-branding)
            )
        )
    )

)

;; --- tables for 04_BRD.pact (3 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table BRD|BrandingTable)

