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

    ;;  [UR] -- the fee tally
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
