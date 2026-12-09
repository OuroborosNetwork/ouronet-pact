;;<=========================================================================>
;;|| FILE  0_Stoa/unity/0_Interfaces/06_StoaChainIdsV1.pact
;;||
;;|| `coin`'s own answer to "how many chains are there", as a `stoa-ns` TYPE,
;;|| so a caller can read it at RUN TIME instead of baking a copy in.
;;<=========================================================================>
(namespace "stoa-ns")

(interface StoaChainIdsV1
    @doc "The chain set, declared on the STOA side and implemented by `coin`. \
        \ \
        \ WHY IT EXISTS, AND IT IS A BUG FIX RATHER THAN AN ABSTRACTION. `UNITY.URC_Emissions` \
        \ divides the block emission by the chain count, and it used to get that count by \
        \ writing `(length coin.VALID_CHAIN_IDS)` -- a direct reference to another module's \
        \ `defconst`. Its comment claimed that was a live read: *\"THE CHAIN COUNT IS READ FROM \
        \ `coin`, NOT COPIED ... a chain-count change needs no UNITY redeploy at all.\"* \
        \ \
        \ ALL OF THAT WAS FALSE, AND IT WAS MEASURED, not argued. A two-module experiment grew a \
        \ callee's `defconst` from 2 entries to 4 and the untouched caller kept returning 2: a \
        \ cross-module CONSTANT is resolved at the CALLER's deploy and its VALUE is INLINED into \
        \ the caller's dependency closure. So UNITY held a frozen copy of the chain count, with \
        \ no error of any kind if it ever went stale -- which is precisely the hazard the comment \
        \ said the direct reference avoided. \
        \ \
        \ WHAT STALE WOULD COST. If the fleet grows and UNITY is not redeployed, it keeps \
        \ dividing by the OLD count: `chain-emission` comes out too large, every chain pays that \
        \ too-large share to its producer, and `stake-emission` is differenced against the old \
        \ count as well. The braid then mints MORE than `block-emission` -- miners overpaid, the \
        \ Vesta Vault underpaid -- silently, for every block, with no kill switch to stop it. \
        \ \
        \ WHY AN INTERFACE AND NOT JUST A FUNCTION. A MODULE REFERENCE dispatches at CALL time, \
        \ which is the only construct in Pact that gives a genuinely live cross-module read -- \
        \ and a modref needs an interface to be its type. A plain dot call to a `defun` would be \
        \ no better than the constant was: it inlines the callee's closure, pins its hash, and \
        \ the repo's canon forbids it in module source anyway (owner, 2026-12-05). \
        \ \
        \ ONE FUNCTION, DELIBERATELY. This is not `coin`'s public surface re-declared; it is the \
        \ single question another module has to ask `coin` at run time. A wider interface would \
        \ be a second place for `coin`'s shape to be described, and a deployed interface can \
        \ never be changed -- so every member added here is permanent."

    (defun UR_ValidChainIds:[string] ()
        @doc "Every chain id this network has, newest answer, from `coin` itself. \
            \ \
            \ RETURNS THE LIST AND NOT THE COUNT, on purpose. Two callers need two different \
            \ things from it: the emission split needs `(length ...)`, and the cross-chain \
            \ guard needs `(contains <id> ...)`. Returning a count would force the second one \
            \ back onto a direct reference, which is the defect this exists to remove. \
            \ \
            \ NEVER EMPTY. `coin`'s `VALID_CHAIN_IDS` is a non-empty `defconst`, which is what \
            \ makes the emission's division by its length safe without a guard."
    )
)
