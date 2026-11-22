;;<=========================================================================>
;;|| FILE  0_Stoa/unity/0_Interfaces/05_StoaAccountReaderV1.pact
;;||
;;|| The THREE Ouronet account readers the Vesta Vault needs, declared on the
;;|| STOA side so their TYPE resolves on a chain that has no DALOS.
;;<=========================================================================>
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

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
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
    ;;{5.4}  Validate [UEV/CAP]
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
