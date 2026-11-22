;;<=========================================================================>
;;|| FILE  0_Stoa/unity/0_Interfaces/04_StoaPolicyV1.pact
;;||
;;|| The INTER-MODULE POLICY contract, declared on the STOA side so a module
;;|| that lives on every chain can implement it.
;;<=========================================================================>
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
    ;;TWO TABLES, AND THEY ARE NOT TWO SHAPES OF THE SAME THING -- the reasoning is
    ;;`OuronetPolicyV2`'s and is not repeated here, because a copy of an argument is a copy
    ;;that drifts. Read it there. In short: `P|S` backs a KEYED table answering "give me THE
    ;;guard called X", and `P|MS` backs a SINGLE row holding a LIST, answering "is ANY of my
    ;;registered peers in scope right now?" -- the hot path behind every `P|UEV_IMC`.
    ;;
    ;;THE FIELD NAMES ARE `policy` AND `m-policies`, matching the original exactly. They are
    ;;the on-chain row shapes of tables UNITY already carries, so a rename here would be a
    ;;silent schema change to live data rather than a cosmetic choice.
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
