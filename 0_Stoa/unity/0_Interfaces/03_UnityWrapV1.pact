;;<=========================================================================>
;;|| FILE  0_Stoa/unity/0_Interfaces/03_UnityWrapV1.pact
;;||
;;|| The contract for the WRAPPED-UNITY PEG: how native Unity is released back
;;|| to a redeemer, and how a wrapped transfer's burned fee reaches the vault.
;;<=========================================================================>
(namespace "stoa-ns")

(interface UnityWrapV1
    @doc "The peg between native Unity and its Ouronet DPTF wrapper. \
        \ \
        \ THE INVARIANT: `Unity DPTF supply == UNITY|WRAP-KONTO balance`. Every wrapped unit \
        \ is one native unit held in custody, and both of this interface's functions exist to \
        \ keep that true across an operation that changes one side. \
        \ \
        \ THERE IS NO DEPOSIT FUNCTION, and the asymmetry is the shape of the thing. Crediting \
        \ the backing needs no capability: the wrapper moves the USER's native Unity in, \
        \ authorised by the user's own guard, with an ordinary transfer to a known address. \
        \ Taking it back out is guarded by a capability only UNITY can acquire. So one \
        \ direction is a transfer anybody may make and the other is an entrypoint. \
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
