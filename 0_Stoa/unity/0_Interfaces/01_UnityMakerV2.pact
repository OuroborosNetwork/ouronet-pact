;;<=========================================================================>
;;|| FILE  0_Stoa/unity/0_Interfaces/01_UnityMakerV2.pact
;;||
;;|| The contract between `coin` and UNITY: how a Stoa block height becomes a
;;|| Unity emission, and how that emission is minted.
;;||
;;|| V1 -> V2, 2026-12-09: adds `XE_MintBlock`. V1 is LIVE and a deployed
;;|| interface can never be changed, so this is a new file beside it -- the
;;|| same shape as `stoic-bulk-fungible-v1`/`-v2`. UNITY implements V2 ONLY.
;;||
;;|| WHY V1 WAS NOT ENOUGH, and it is worth stating because V1's own docstring
;;|| describes a two-call design that CANNOT WORK. It says `coin` "asks
;;|| `URC_Emissions` what this block owes, and calls `XE_Mint` to pay it.
;;|| Those two calls are the entire surface". They are not sufficient: the 90%
;;|| stake share has to land in the Vesta Vault, and the only functions that
;;|| put Unity there -- `XI_UVV|Receive` and `XI_UVV|Inject` -- are `XI_`,
;;|| internal, reachable only from inside UNITY. With V1 alone a coinbase can
;;|| mint the miner's 10% and has NOWHERE to send the other 90%: minting it to
;;|| the vault's ACCOUNT without calling `XI_UVV|Inject` leaves the money real
;;|| and the vault's books ignorant of it, so nobody can ever claim it. That is
;;|| exactly the "conjures money" failure `XI_UVV|Receive`'s own docstring
;;|| records, measured at 505.72 Unity unbacked.
;;||
;;|| So a third entrypoint was needed regardless, and `XE_MintBlock` is the
;;|| version of it that keeps the coinbase SMALL. The alternative -- exposing an
;;|| external inject and leaving `coin` to compute the split, branch on the home
;;|| chain and test three amounts for zero -- puts four decisions on the one
;;|| path in the system that cannot survive an abort.
;;||
;;|| WHY IT EXISTS AT ALL. Every cross-module call in this system goes through
;;|| a MODULE REFERENCE -- `(ref-coin:module{stoa-ns.fungible-v1} coin)` and
;;|| its fifteen siblings -- so that a caller couples to an interface rather
;;|| than to a module body. Before this file, `XE_Mint` and `URC_Emissions`
;;|| belonged to no interface, which meant `coin` could not reach them AT ALL
;;|| by the house pattern. The emission existed and nothing could mint it.
;;<=========================================================================>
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

    ;;<=========================================================================>
    ;;{1}  SCHEMAS
    ;;<=========================================================================>
    ;;DEFINED HERE, NOT IN THE MODULE, AND THAT IS FORCED. `URC_Emissions` returns
    ;;`object{UnityEmissionSchema}`. The repo's interface object-return rule says a function
    ;;returning a schema the IMPLEMENTING MODULE owns must stay out of the interface, because
    ;;the interface loads before the module's schemas exist. The rule's other horn is this one:
    ;;move the schema INTO the interface and the function may be declared. UNITY then writes
    ;;`object{stoa-ns.UnityMakerV2.UnityEmissionSchema}`, exactly as it already writes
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
