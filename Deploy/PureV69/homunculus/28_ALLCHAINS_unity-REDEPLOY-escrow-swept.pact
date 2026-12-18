;; ===========================================================================
;;  *** ALREADY SENT -- DO NOT SEND THIS AGAIN. *** It went to all ten Homunculus
;;  chains on 2026-12-12 and NOTHING SUPERSEDES IT: this is the Unity module the
;;  mocknet is running right now. The two files before it carry a `SUPERSEDED by`
;;  line; the absence of one here is the claim that this is the head.
;;
;;  TO CONFIRM THAT FROM THE CHAIN RATHER THAN FROM THIS COMMENT:
;;      (stoa-ns.UNITY.UNITY|ESCROW_SWEPT 1.0)   answers -> 28 is live
;;  A comment cannot know what landed. File 25 was re-cut within the hour of being
;;  sent because that question was answered from memory; these bytes are the record.
;;
;;  FOLDED INTO MAINNET -- `Deploy/PureV69/mainnet/03_ALLCHAINS_unity.pact` carries this
;;  same module body. VERIFIED 2026-12-12 by diffing the two bodies: they differ in
;;  exactly two places, both deliberate and both per-network --
;;    `UNITY|GENESIS-STOA-HEIGHT`  1000000 on mainnet, 817100 here; and
;;    `(create-table UNITY|FreeMove)` live on mainnet, commented here because file 21
;;    already created it and `create-table` ABORTS on an existing table.
;;  Any OTHER divergence between those two files is a defect, not a configuration.
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  V70 FOLLOW-UP -- file 28  ·  ALL TEN CHAINS
;;  stoa-ns.UNITY RE-DEPLOY -- THE ESCROW DRAIN ANNOUNCES ITSELF
;;    (carries everything in 14, 16, 21, 25, 26 and 27 -- it is the whole module)
;;
;;  WHAT IT ADDS -- `UNITY|ESCROW_SWEPT (amount)`, THE OTHER HALF OF `UNITY|FEE`.
;;
;;    File 27 made every fee ASSESSMENT visible. The escrow's other side stayed dark: a
;;    chain's escrow is emptied by `XI_UnityEscrowDrain` on every outbound cross-chain
;;    transfer, and that drain announced nothing. So an indexer could see money entering an
;;    escrow and never see it leave, which makes the balance readable only at the HEAD --
;;    `UR_UnityEscrowBalance` answers for NOW and cannot answer for a past block.
;;
;;    The alternatives were worse. Sampling that read every block on every chain is 28,800
;;    reads a day to observe something that changes rarely. Parsing the departure's result
;;    sentence for the words "Carried N" recovers a number from PROSE -- and that sentence
;;    was reworded twice on 2026-12-11 alone.
;;
;;    With both events the series is exact and derivable:
;;        escrow(chain, block) = SUM(UNITY|FEE where injected = false)
;;                             - SUM(UNITY|ESCROW_SWEPT)
;;
;;    EMITTED ONLY WHEN SOMETHING MOVED. Draining an empty escrow is a no-op returning 0.0;
;;    announcing it would put a row in every indexer for every cross-chain departure from a
;;    chain that owed nothing -- which is most of them.
;;
;;  *** 21, 25, 26 AND 27 ARE ALREADY ON HOMUNCULUS. *** Confirm which module is live by
;;  asking the chain, never the folder:
;;      (stoa-ns.UNITY.UNITY|ESCROW_SWEPT 1.0)   -- present only from THIS file
;; ===========================================================================
;;
;;  *** 21, 25 AND 26 ARE ALREADY ON HOMUNCULUS. *** All sent 2026-12-11 and all kept on
;;  disk; this is a NEW file rather than a re-cut of any of them, because re-cutting a
;;  sent transaction rewrites the record of what landed. Confirm which module is live by
;;  asking the chain, never the folder:
;;      (stoa-ns.UNITY.UDC_UnitySubsidy 0.0 "n")   -- present from 26
;;  and for THIS file, emit a fee and look for a `stoa-ns.UNITY.UNITY|FEE` event.
;;
;;  PART 1 -- A DEFECT: THE FEE ROUTING EXISTED TWICE.
;;    `XI_UnityDepart` open-coded the same home-or-escrow branch `XI_UnitySettleFee`
;;    already performs, including its own `(> fee 0.0)` guard where that function already
;;    returns early on zero. Two copies of "where does a fee go" is a change that must be
;;    made twice, and the second is the one that gets forgotten. The departure now calls
;;    the funnel; only the escrow DRAIN stays inline, because draining is not fee routing
;;    -- a chain may be carrying earlier fees home when this transfer contributed none.
;;
;;    IT WAS NOT A COSMETIC DUPLICATION. With two funnels, an event in one of them misses
;;    every cross-chain departure's fee; an event in the two LEAVES instead counts a
;;    carried escrow a SECOND time when it reaches the vault -- the same money moving, not
;;    new activity. One funnel is what makes one emit both complete and non-duplicating.
;;
;;  PART 2 -- `UNITY|FEE (amount, injected)`, A NEW EVENT.
;;    Emitted once per volumetric fee, on the chain and at the block where it was CHARGED.
;;    `injected` is true when it went straight to the vault (home chain), false when it was
;;    parked in this chain's escrow.
;;
;;    NEITHER EXISTING SIGNAL COULD ANSWER THE QUESTION, which is why this is additive
;;    rather than a read:
;;      `UNITY|FeeTally.fee-injected` is CUMULATIVE and chain-0 only. A total read at the
;;        head says nothing about WHEN.
;;      `UVV|INJECT` fires on ARRIVAL and conflates three sources -- fees, voluntary
;;        `C_UVV|Inject` donations, and the coinbase emission share -- carrying only
;;        `amount`, never `XI_UVV|Receive`'s `fee` flag. An indexer cannot separate activity
;;        from the emission SCHEDULE, which is not activity at all.
;;      And both are late and misattributed off chain 0: a fee charged on chain 5 reaches
;;        the vault only when a later departure drains that escrow, recorded under CHAIN 0
;;        at the block of the drain.
;;
;;    NO TABLE, AND DELIBERATELY NOT THE COINBASE. A row per block is 28,800 a day across
;;    ten chains, 10.5 million a year, most of them recording that nothing happened -- and
;;    written on the one path where an abort halts the chain rather than failing a
;;    transaction. An event costs no storage, is paid by the transaction that generated the
;;    fee, and Chainweb indexes it per block per chain for ever.
;;
;;    Pinned by `<<U-FEV1>>`..`<<U-FEV5>>` in `REPL/unity-harness.repl`, including the
;;    regression test that a cross-chain departure emits at most ONE event.
;;
;;  ON MAINNET this folds into file 03, still unsent.
;;
;;  IT ALSO CARRIES, from the superseded files:
;;
;;  IT ALSO CARRIES 25's CHANGE -- A RESULT THAT COULD NOT DISTINGUISH TWO
;;  OUTCOMES AT ALL.
;;  A subsidised cross-chain SELF-move has two possible endings: the daily free
;;  allowance pays for it, or the allowance is gone and the fee is LEVIED. Until
;;  this file both printed the IDENTICAL sentence --
;;      "50.0 Unity departed chain 0 for chain 1. No volumetric fee. Nothing carried."
;;  -- because the published fee is built from `UC_UnityTransferFee`, which
;;  exempts a self-move BY DESIGN, while the levy falls PAST that number inside
;;  `XI_UnitySubsidy`. The note was computed one frame below the caller's
;;  `format` and DROPPED ON THE FLOOR.
;;
;;  FOUND BY AN OPERATOR, NOT BY A TEST, on 2026-12-11 running V71 files 03 and
;;  04 against this mocknet: *"im at tx 4, what is this testing, seems similar to
;;  tx 3 !? it outputed same simulation result"*. The only way to tell them apart
;;  was a balance delta, and the advice given at the time was to read one. That
;;  is a reporting defect, not an operator error -- every other route in the
;;  module names what it did.
;;
;;  WHAT CHANGED. `XI_UnityDepart` now returns `object{UnityDepartureSchema}` --
;;  the carried sum AND the subsidy note -- so a caller cannot report one without
;;  the other, and `UC_UnityDepartureSays` joins them the same way on both routes.
;;  The note is APPENDED, not substituted: a levied self-move still departed with
;;  no PUBLISHED fee, and collapsing the two would make the fee line lie the other
;;  way. Self-funded moves get an empty note and read exactly as before.
;;
;;      allowance  "... Gas subsidised by the station; your daily free self-move was used."
;;      levy       "... Gas subsidised by the station; the daily free self-move was
;;                  already used today, so 0.059164733120 was LEVIED on top."
;;
;;  Pinned by `<<SUB-9>>` and the new `<<SUB-14>>` in `REPL/unity-harness.repl`,
;;  which assert the two strings DIFFER -- the assertion the old wording could
;;  not make.
;;
;;  ON MAINNET this folds into file 03, still unsent.
;;
;;  IT ALSO CARRIES, from the superseded files:
;;
;;  IT WAS RE-CUT 2026-12-10 rather than followed by a second full-module file.
;;  The old 21 (gas subsidy) had not been sent yet, and a UNITY transaction is
;;  ~235 KB: shipping 21 then 22 would be twenty 235 KB transactions across ten
;;  chains instead of ten, for no behaviour that one file cannot carry. The size
;;  charge is SEVENTH-POWER in transaction size, so two files of the same size
;;  cost twice one -- there is no packing gain to offset the duplication.
;;
;;  *** THIS ONE CREATES A TABLE. *** `UNITY|FreeMove` does not exist on chain, so
;;  its `create-table` is emitted LIVE while the other eleven stay commented for
;;  upgrade mode. The generated header names it explicitly under "TABLES CREATED
;;  LIVE BY THIS ROUND" -- read that, not the commented list.
;;
;;  WHY THAT GUARD HAD TO BE ADDED FIRST. The generator used to comment out EVERY
;;  `create-table` unconditionally -- correct for a module whose tables all exist,
;;  and catastrophic the first time one gains a new one: silently omitted, deploy
;;  SUCCEEDS, and every read against it aborts later on a path nobody is watching.
;;  Found before it shipped, by the harness: "Table UNITY|FreeMove not found".
;;  And the HEADER still contradicted the body until 2026-12-10, announcing the
;;  new table as commented while the transaction created it.
;;
;;  PART 1 -- THE GAS SUBSIDY.  spec: OuronetInformational/SPEC-unity-gas-subsidy.md
;;    A Unity holder never needs STOA to move Unity. The policy runs ONLY when the
;;    gas station is paying, which the module reads from `chain-data`'s `sender`;
;;    a caller spending their own STOA is untouched, fee and exemption intact.
;;      fee > 0           -> ride free, the move is already paying
;;      fee = 0, ready    -> burn the account's free allowance on THIS chain
;;      fee = 0, spent    -> levy the fee the self-exemption would have waived
;;    Bulk: subsidised iff total fee >= recipients x fee(1.0), so one large leg may
;;    carry dust legs -- owner's rule, stated as FEE because an AMOUNT test is
;;    gameable. Account creation: 100 Unity floor, because the floor is CAPITAL --
;;    the amount is not spent, it lands in the account created.
;;
;;  PART 2 -- THE TAX CHARGES FROM 1.0, which CHANGES WHAT PART 1 MEANS.
;;    With the tax blind below 10, a 5.0 move generated no fee and took the
;;    free-allowance branch. It generates one now, so it takes the FEE branch and
;;    the allowance is never touched. The allowance therefore serves exactly the
;;    case it was specified for -- the CROSS-CHAIN SELF-MOVE, which is exempt by
;;    design and is now the only way a subsidised move can owe nothing. The
;;    branch did not break; it stopped being reachable the other way, which is
;;    the point of closing the hole.
;;
;;    `UC_UnitySubsidyFee` and `UC_UnityBulkSubsidyFees` are DELETED by this file.
;;    They existed only to rescale the 1-10 band for the subsidised path; the base
;;    tax does it for everyone now, so they became pass-throughs -- a second name
;;    for one formula, which is the thing that drifts.
;;
;;  WHAT IT CHANGES -- ONE FUNCTION BODY, ONE BRANCH
;;    The tax reads the amount's integer part digit by digit and weights each
;;    digit by its position. Position 0 weighs EXACTLY ZERO, because its weight
;;    is `log_7(1)` and the log of 1 is zero in every base. So the tax was blind
;;    below 10 units, and ANY sum could be split into sub-10 pieces to pay
;;    nothing at all. That is the hole this closes.
;;
;;    Inside [1, 10) -- and NOWHERE ELSE -- the amount is multiplied by ten,
;;    taxed, and the result divided by ten, borrowing the tens digit the band
;;    does not have. At and above 10 the scale factor is 1.0 and the computation
;;    is the original one, digit for digit.
;;
;;  SO NOBODY WHO ALREADY PAID PAYS DIFFERENTLY. An earlier draft of this rescale
;;  applied it UNCONDITIONALLY and undercharged everything from 10 up, because
;;  the curve is slowly REGRESSIVE: taxing at ten times the amount always borrows
;;  a lower rate. Measured, not reasoned -- 1,000 units paid 1.028063010566
;;  instead of 1.037911079557, and the 10-50 band was discounted 10.4%. The
;;  branch is what makes this change safe; it is not a tidiness.
;;
;;  BELOW 1.0 IT IS STILL ZERO, DELIBERATELY. That is a dust floor, not a blind
;;  spot: rescaling further would tax amounts smaller than the fee itself.
;;
;;  PARITY IS HELD BY AN ORACLE, NOT BY SHARED CODE. UNITY carries a PORT of this
;;  function rather than calling it, because Pact resolves module names at COMPILE
;;  time -- naming an `ouronet-ns` module inside UNITY would load on chain 0 and
;;  leave the other nine stuck. `<<U-VTT>>` in `REPL/unity-harness.repl` asks BOTH
;;  implementations at 25 points and compares them to EACH OTHER, so a divergence
;;  is a red test rather than a silent difference in revenue.
;;
;;  SEND TO ALL TEN CHAINS, AND SEND FILE 22 TO CHAIN 0 -- 22 carries the same
;;  rescale in `ouronet-ns.U|DPTF`. One without the other makes native Unity and
;;  wrapped Unity charge different fees on 1-10 units.
;;
;;  Then run the V71 test round against it.
;; ===========================================================================

;; ===========================================================================
;;  *** MOCK ROUND -- DO NOT SEND TO MAINNET ***
;;
;;  Identical to `Deploy/PureV69/` except for ONE literal: UNITY's
;;      (defconst UNITY|GENESIS-STOA-HEIGHT:integer 1000000)
;;  is 817100 here, so Unity genesis falls at Stoa block 817100 instead of
;;  1000000. Nothing else differs -- `_coindeploy.py --mock` diffs its own
;;  output against the real round and refuses to write unless that is the only
;;  change. The proof is in MOCK.md beside this file.
;; ===========================================================================

;; ---------------------------------------------------------------------------
;;  OURONET DEPLOY -- PureV69, file 03 of 06  ·  ALL TEN CHAINS
;;  stoa-ns.UNITY -- MODULE UPGRADE (its interfaces ship in file 01)
;;  SEND TO ALL TEN CHAINS (0-9), one transaction each.
;;
;;  GENERATED by `python3 REPL/tools/_coindeploy.py --write`. Do not hand-edit;
;;  `--check` is fatal in the gate.
;;
;;  *** AFTER FILES 01 AND 02, AND BEFORE FILE 05. ***
;;  After 01 because UNITY implements `UnityMakerV2`, which ships there.
;;  After 02 because UNITY binds `coin` in a modref typed `StoaChainIdsV1`,
;;  and a modref needs its MODULE present at LOAD -- measured, not assumed:
;;  binding an undeployed module gives `Cannot find module`.
;;
;;  WHAT IS IN IT
;;    UNITY          UPGRADE. Adds `XE_MintBlock` (the one call the coinbase
;;                   will make), `XI_MintTo` and `UR_GuardOrSupplied`; and
;;                   replaces `(length coin.VALID_CHAIN_IDS)` -- an INLINED
;;                   COPY of the chain count, measured -- with a live modref
;;                   read through `StoaChainIdsV1`.
;;
;;  NOTHING CALLS `XE_MintBlock` YET. That is the point of sending it now: the
;;  mint exists, is reachable, and can be exercised by hand on chain, weeks
;;  before `coin.coinbase` is changed to call it. This transaction cannot halt a
;;  chain -- no live path reaches any of it.
;;
;;  EVERY `create-table` IS COMMENTED OUT. UNITY's eleven tables already exist
;;  on all ten chains, and `create-table` ABORTS when the table is there:
;;    "Creation of user table ... failed because the table already exists."
;;  They are left visible rather than deleted so an operator can see what the
;;  module owns. If you are deploying UNITY to a NEW chain, uncomment them.
;;
;;  WHY UNITY IS IN A COIN ROUND AT ALL, beyond `XE_MintBlock`: it used to hold
;;  an INLINED copy of `coin.VALID_CHAIN_IDS` -- a frozen chain count that
;;  nothing would have reported stale. This upgrade is what ends that: from here
;;  the count is a modref call, resolved against whatever `coin` is current, so
;;  a future chain-count change needs no UNITY redeploy at all. Which is what
;;  the old comment claimed and the old code did not do.
;; ---------------------------------------------------------------------------
;;  TABLES COMMENTED FOR UPGRADE (11): coin-table, LocalSupply, P|T, P|MT, UNITY|SealTable, UNITY|CriticalIMP, UNITY|FeeTally, UVV|Vault, UVV|VaultUser, UVV|Epoch, UVV|Dalos
;;  *** TABLES CREATED LIVE BY THIS ROUND (1): UNITY|FreeMove ***
;;  They do not exist on chain. Their `create-table` is EMITTED, not commented.
;; ---------------------------------------------------------------------------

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
    ;;`coinbase` HAS NO SIGNER -- so the gate cannot be a signature. The policy guard chain is
    ;;satisfied by a CAPABILITY GUARD being in scope on the call stack, which is exactly what
    ;;`(with-capability (UNITY|MINT) (UNITY::XE_Mint ...))` provides. IMC is direction-agnostic;
    ;;nothing in it cares which module is "forward".
    ;;
    ;;IT IS `stoa-ns.StoaPolicyV1`, NOT `ouronet-ns.OuronetPolicyV2`, AND THAT IS LOAD-TIME
    ;;NECESSITY RATHER THAN PREFERENCE. This module is deployed on all ten StoaChain chains;
    ;;`OuronetPolicyV2` is declared inside `01_DALOS.pact` and so exists on chain 0 alone
    ;;(mainnet, 2026-11-22: `describe-module` succeeds on chain 0, absent on 1, 2 and 5). An
    ;;`implements` of a missing interface is fatal at LOAD, so naming the Ouronet original made
    ;;UNITY undeployable off chain 0. `StoaPolicyV1` is a faithful mirror -- same two schemas,
    ;;same eight functions, same field names -- in a namespace that is on every chain.
    ;;
    ;;COMMENTING THE `implements` OUT WAS TRIED AND IS WORSE THAN USELESS. UNITY loads without
    ;;it, and so do its consumers -- then a consumer's `module{...OuronetPolicyV2}` bind of this
    ;;module dies at CALL time with `Runtime typecheck failure, argument is modref`. Conformance
    ;;is checked on the VALUE, not on whether the function names line up. The only thing the
    ;;four sovereign consumers call on that modref is `P|A_AddIMP`, so every `P|A_DefineUnity`
    ;;would abort AFTER a green round.
    (implements stoa-ns.StoaPolicyV1)
    (implements stoa-ns.fungible-v1)
    (implements stoa-ns.fungible-xchain-v1)
    (implements stoa-ns.stoic-fungible-v1)
    (implements stoa-ns.stoic-bulk-fungible-v2)
    ;;UNITY'S OWN TWO. The four above are the carried fungible surface; these are what makes
    ;;this module UNITY rather than another fungible. They are SEPARATE because their consumers
    ;;are separate -- `coin` binds the Maker and must not be made to know about a vault, while
    ;;Ouronet's Stage 2 binds the Vault and has no business minting.
    (implements stoa-ns.UnityMakerV2)
    (implements stoa-ns.UnityVestaVaultV1)
    (implements stoa-ns.UnityWrapV1)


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

    ;;<=========================================================================>
    ;;{3}  CST
    ;;<=========================================================================>
    ;;THE CRITICAL CHAIN'S OWN TABLE. Deliberately a PLAIN table of this module's own, not a
    ;;second use of `P|MT`: the interface owns `P|T`/`P|MT` and their semantics, and overloading
    ;;them would make a standard reader of `StoaPolicyV1` report a chain that is not the one
    ;;actually gating the mint.
    (deftable UNITY|CriticalIMP:{stoa-ns.StoaPolicyV1.P|MS})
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
    ;;<=========================================================================>
    ;;THE WRAP BACKING. Every unit of WRAPPED Unity on the Ouronet side is one unit of native
    ;;Unity held here. `Unity DPTF supply == this account's balance` is the peg, and
    ;;`URH_UnitySupplyAudit` checks it.
    ;;
    ;;WHY CUSTODY IS UNITY'S AND NOT LIQUID'S, when LIQUID already owns a `c:` account backing
    ;;WSTOA and UrStoa and the wrap logic is otherwise the same shape. Because of the FEE, not
    ;;the wrap. A wrapped-Unity transfer burns its volumetric fee on the Ouronet side, and the
    ;;matching native Unity has to reach the Vesta Vault IN THE SAME TRANSACTION or the peg is
    ;;briefly wrong. That settlement happens in `TFT::XI_CreditPrimaryFee` -- module 09 --
    ;;while LIQUID is module 12. TFT cannot acquire `LIQUID|NATIVE-AUTOMATIC`, cannot call
    ;;LIQUID, and cannot be reordered past LIQUID's own dependencies. Whoever holds the
    ;;backing must be reachable from 09, and UNITY is, because it now deploys before Core.
    ;;
    ;;LIQUID STILL DOES THE WRAPPING. Depositing needs no capability at all -- the wrapper
    ;;transfers the user's native Unity in, authorised by the user's own guard -- so only the
    ;;withdraw and the fee settle are entrypoints here.
    (defconst UNITY|WRAP-GUARD:guard             (create-capability-guard (UNITY|WRAP)))
    (defconst UNITY|WRAP-KONTO:string            (create-principal UNITY|WRAP-GUARD))
    ;;<=========================================================================>
    ;;THE FEE TALLY -- how much transfer fee has actually reached the Vesta Vault, and in how
    ;;many events. OBSERVABILITY, NOT ACCOUNTING: nothing prices off it, nothing is paid from
    ;;it, and a reader that under-counts misreports a statistic rather than losing money. The
    ;;money itself is accounted by `unity-supply` and audited by `URH_UnitySupplyAudit`.
    ;;
    ;;IT LIVES ON CHAIN 0 AND NOWHERE ELSE, because that is where the vault is. A fee raised on
    ;;chain 5 is escrowed there and tallied only when it finally ARRIVES -- carried across by a
    ;;departing transfer -- so the figure is network-wide volume that has settled, not chain-0
    ;;volume. Read it on any other chain and it is zero: correct, and not an error.
    ;;
    ;;A SEPARATE TABLE RATHER THAN A FIELD ON THE VAULT ROW, and that is the load-bearing
    ;;choice. `A_UVV|EjectScore` rewrites the vault row wholesale through `UDC_UVV|VaultData`
    ;;to retire a Score -- weights to zero, epoch bumped. A volume statistic must SURVIVE that:
    ;;swapping which Score earns says nothing about how much has moved. On the vault row it
    ;;would have been reset by an unrelated admin act, and the reset would have looked like a
    ;;quiet period rather than a bug.
    (defschema UnityFeeTallySchema
        @doc "Cumulative fee value that has reached the vault, and the number of arrivals."
        fee-injected:decimal        ;;total Unity of FEE that landed in the vault, ever
        fee-events:integer          ;;how many arrivals -- `injected / events` is the mean
    )
    (deftable UNITY|FeeTally:{UnityFeeTallySchema})
    ;;<=========================================================================>
    (defschema UnitySealSchema
        @doc "A one-way latch over the inter-module guard chain."
        sealed:bool
    )
    (deftable UNITY|SealTable:{UnitySealSchema})
    ;;<=========================================================================>
    ;;{GS}  THE GAS SUBSIDY -- a Unity holder never needs STOA to move Unity
    ;;
    ;;  Spec: OuronetInformational/SPEC-unity-gas-subsidy.md
    ;;
    ;;  The policy applies ONLY when the gas station is paying. `chain-data`'s
    ;;  `sender` IS the gas payer, set in the transaction meta and validated by
    ;;  `buy-gas` -- naming the station there means the station's guard PASSED,
    ;;  so it cannot be spoofed. A caller paying their own STOA is untouched:
    ;;  same function, same fee, same self-transfer exemption.
    ;;
    ;;  THAT IS WHY THERE IS NO PARALLEL `C_Subsidised*` SURFACE. An earlier
    ;;  design added one wrapper per movement because a gas-station GUARD cannot
    ;;  see typed arguments. It cannot -- but the MODULE can, and the module can
    ;;  also see who is paying. Six wrappers shadowing six originals for ever was
    ;;  a worse answer than one conditional.
    ;;<=========================================================================>
    (defschema UnityFreeMoveSchema
        @doc "When this account last took its FREE subsidised self-move, on THIS chain."
        last-free-move:time
    )
    (deftable UNITY|FreeMove:{UnityFreeMoveSchema})

    ;;WHAT A DEPARTURE HAS TO TELL ITS CALLER, and it is TWO facts, not one.
    ;;
    ;;`XI_UnityDepart` used to return `carried` alone, and the subsidy note it computed one frame
    ;;below the caller's `format` was DISCARDED. The consequence was not cosmetic: a self-move
    ;;that burned the daily allowance and a self-move that was LEVIED for it printed the SAME
    ;;sentence -- "No volumetric fee" -- because the published string is built from
    ;;`UC_UnityTransferFee`, which exempts a self-move by design, while the levy falls PAST that
    ;;number inside `XI_UnitySubsidy`. On 2026-12-11 an operator running the V71 round could not
    ;;tell the two apart from the result and had to be told to read a balance delta instead.
    ;;
    ;;A RESULT THAT CANNOT DISTINGUISH TWO OUTCOMES IS NOT A RESULT. The note travels with the
    ;;carried sum now, so the caller cannot report one without the other.
    (defschema UnitySubsidySchema
        @doc "What the subsidy policy did, as the caller must report it. \
            \   levied -- the fee assessed on a move the ordinary rate exempts, 0.0 otherwise. \
            \   note   -- how the gas was paid, EMPTY when the sender paid their own."
        levied:decimal
        note:string
    )
    (defschema UnityDepartureSchema
        @doc "The source-chain half of a cross-chain move, as the caller needs to report it. \
            \   carried -- what must travel to chain 0 for injection, 0.0 when leaving chain 0. \
            \   levied  -- a fee the ORDINARY rate did not charge but the subsidy did. \
            \   note    -- how the gas was paid, EMPTY when the sender paid their own. \
            \ \
            \ `levied` IS SEPARATE FROM THE ORDINARY FEE BECAUSE IT IS CHARGED SEPARATELY -- \
            \ `UC_UnityTransferFee` returns 0.0 for a self-move by design, and the levy is the \
            \ subsidy overriding that exemption. The caller must ADD them to report what the \
            \ sender actually paid; reporting the ordinary fee alone printed \
            \ \"No volumetric fee\" on a move that had just been charged one."
        carried:decimal
        levied:decimal
        note:string
    )

    ;;THE STATION. One account per chain pays for everything (owner, 2026-12-10).
    (defconst UNITY|GAS-STATION:string           "stoa-xchain-gas")
    ;;THE FREE ALLOWANCE. 23h rather than 24h so a user who collects at the same
    ;;hour each day is never refused by clock drift.
    (defconst UNITY|SUBSIDY-COOLDOWN:integer     82800)
    ;;THE TAXABLE FLOOR UNDER SUBSIDY, and it is now the SAME floor the tax itself
    ;;charges from -- `UC_UnityVolumetricTax` assesses from 1.0 (see VTT|RESCALE-FLOOR
    ;;there). There is no separate subsidised rate any more, and so no second formula
    ;;that could drift from the first.
    (defconst UNITY|SUBSIDY-MIN:decimal          1.0)
    ;;ACCOUNT CREATION. The floor is CAPITAL, not cost: a 1.0 minimum would not
    ;;deter, because the 1.0 is not spent -- it lands in the new account, which the
    ;;attacker controls. Their only real outlay is the fee, ~0.00118 per account:
    ;;a MILLION permanent rows for ~1,180 Unity. State bloat is the one damage that
    ;;cannot be refilled. At 100 a million accounts needs 100M Unity LOCKED, 20% of
    ;;the premine, and funding a newcomer with a real balance is still gasless.
    (defconst UNITY|SUBSIDY-ANEW-FLOOR:decimal   100.0)
    ;;<=========================================================================>
    ;;THE VTT's BLIND BAND -- the exact twin of `U|DPTF.VTT|RESCALE-*`, and the oracle
    ;;`<<U-VTT>>` in `unity-harness.repl` is what holds the two equal at 25 points.
    (defconst UNITY|VTT-RESCALE-FLOOR:decimal        1.0)
    (defconst UNITY|VTT-RESCALE-SCALE:decimal       10.0)
    (defconst UNITY|GENESIS-STOA-HEIGHT:integer     817100)
    (defconst UNITY|FOUNDATION:string               "stoa-foundation")
    ;;`UnityEmissionSchema` USED TO BE DEFINED HERE and now lives in `stoa-ns.UnityMakerV2`
    ;;(V1 until 2026-12-09; the bump added `XE_MintBlock` and a deployed interface cannot change).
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
    (defcap UNITY|FEE:bool (amount:decimal injected:bool)
        @doc "A volumetric fee was ASSESSED -- announced where and when it was charged. \
            \ \
            \ PURE EVENT, NO AUTHORISATION. It gates nothing; `XI_UnitySettleFee` emits it \
            \ after the fee has already been routed, so an indexer sees only fees that \
            \ actually landed somewhere. \
            \ \
            \ WHY THE EXISTING SIGNALS COULD NOT BE USED, since both already exist and the \
            \ obvious move is to read one of them. \
            \ \
            \   `UNITY|FeeTally.fee-injected` is CUMULATIVE and chain-0 only. A running total \
            \   read at the head says nothing about WHEN, and a time series cannot be \
            \   recovered from it without having sampled it at every height -- which is the \
            \   thing one would need this event to do. \
            \ \
            \   `UVV|INJECT` fires on ARRIVAL AT THE VAULT and conflates three sources: fees, \
            \   voluntary `C_UVV|Inject` donations, and the coinbase emission share. It \
            \   carries only `amount` -- `XI_UVV|Receive`'s `fee` flag never reaches it -- so \
            \   an indexer cannot separate activity from the emission SCHEDULE, which is not \
            \   activity at all. \
            \ \
            \ AND BOTH ARE LATE AND MISATTRIBUTED OFF CHAIN 0. A fee charged on chain 5 goes \
            \ to that chain's escrow silently and reaches the vault only when a later \
            \ departure drains it -- recorded under CHAIN 0's height, at the block of the \
            \ drain rather than of the transfer. Plotted from arrivals, chain 5's activity \
            \ appears on chain 0, hours or days late, in bursts that are escrow sweeps rather \
            \ than economic events. \
            \ \
            \ IT CARRIES NO CHAIN AND NO HEIGHT ON PURPOSE. Chainweb tags every event with \
            \ the block and chain it fired on, so putting them in the arguments would \
            \ duplicate the index and create a second thing that can be wrong. \
            \ \
            \ `injected` DISTINGUISHES THE TWO DESTINATIONS: true when the fee went straight \
            \ into the vault (home chain), false when it was parked in this chain's escrow. \
            \ Summing the false ones that have not yet been carried is the only way to see \
            \ what is sitting in escrows fleet-wide -- nothing else reports it."
        @event
        true
    )
    (defcap UNITY|ESCROW_SWEPT:bool (amount:decimal)
        @doc "A chain's fee escrow was emptied and sent home to the vault. \
            \ \
            \ THE OTHER HALF OF `UNITY|FEE`. That event made every fee ASSESSMENT visible; \
            \ this makes every escrow DEPARTURE visible, and an indexer needs both to say \
            \ what a chain is holding at a given block: \
            \ \
            \   escrow(chain, block) = SUM(UNITY|FEE where injected = false) \
            \                        - SUM(UNITY|ESCROW_SWEPT) \
            \ \
            \ WITHOUT IT THE BALANCE IS ONLY READABLE AT THE HEAD. `UR_UnityEscrowBalance` \
            \ answers for NOW; reconstructing the series for a past block meant either \
            \ sampling that read every block on every chain, or parsing the departure's \
            \ result sentence for the words \"Carried N\" -- a number recovered from prose, \
            \ which stops working the first time the sentence is reworded. It was reworded \
            \ twice on 2026-12-11. \
            \ \
            \ EMITTED ONLY WHEN SOMETHING MOVED. A drain of an empty escrow is a no-op that \
            \ returns 0.0, and announcing it would put a row in every indexer for every \
            \ cross-chain departure from a chain that owed nothing."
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
    (defun UEV_UnitySubsidyAnew:bool (amount:decimal)
        @doc "The account-creation floor, enforced only when the station is paying. \
            \ \
            \ THE FLOOR IS CAPITAL, NOT COST. A 1.0 minimum would not deter: the 1.0 is not \
            \ spent, it lands in the new account, which the creator controls. Their only real \
            \ outlay is the fee -- about 0.00118 per account, i.e. a MILLION permanent rows for \
            \ ~1,180 Unity. State bloat is the one damage that cannot be refilled. At 100 a \
            \ million accounts needs 100M Unity LOCKED, 20% of the premine."
        (if (URC_UnityIzStationPaying)
            (enforce (>= amount UNITY|SUBSIDY-ANEW-FLOOR)
                (format "Subsidised account creation needs at least {} Unity -- or pay your own gas"
                        [UNITY|SUBSIDY-ANEW-FLOOR]))
            true)
    )
    (defun transfer-create:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        @doc "<C_TransferAnew>: Transfers <amount> from <sender> to <receiver> \
            \ when <receiver> doesnt exist; It is being created with the <receiver-guard>"
        (UEV_UnitySubsidyAnew amount)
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
                    (let*
                        (
                            (departure:object{UnityDepartureSchema}
                                (XI_UnityDepart sender receiver amount))
                            (carried:decimal (at "carried" departure))
                            (note:string     (at "note" departure))
                            ;;WHAT THE SENDER ACTUALLY PAID, which is the only fee figure a
                            ;;result may publish. `fee` alone is the ORDINARY rate, and it is
                            ;;0.0 on a self-move by design -- so a levied self-move reported
                            ;;"No volumetric fee" on a move it had just been charged for. The
                            ;;two are summed rather than reported side by side because the
                            ;;sender was debited once, not twice.
                            (assessed:decimal (+ fee (at "levied" departure)))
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
                        ;;THE FEE IS NAMED AND ITS DESTINATION IS STATED, because the old
                        ;;wording -- "{} carried to the vault" -- reads as "the vault got
                        ;;nothing" on the 0 -> n route, where `carried` is CORRECTLY 0. It is 0
                        ;;because nothing needs to TRAVEL: leaving chain 0 the vault is right
                        ;;here and the fee went straight in. An operator reading "0.0 carried to
                        ;;the vault" reasonably concludes the fee was lost or stranded, and on
                        ;;2026-12-10 one did.
                        ;;THE NOTE IS APPENDED, NOT SUBSTITUTED. A levied self-move still
                        ;;departed with no PUBLISHED fee -- that sentence stays true -- and the
                        ;;levy is a separate fact about how the gas was paid. Collapsing them
                        ;;would make the fee line lie in the other direction.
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
                    ;;Anything carried is vault money and this is chain 0, so inject it. On the
                    ;;0 -> n direction nothing is ever carried and this is a no-op.
                    (if (> carried 0.0) (XI_UVV|Receive carried true) "nothing carried")
                )
                ;;SAME CORRECTION AT THE ARRIVING END. "0.0 injected" is true and sounds
                ;;like a failure; it means the fee was already injected at the SOURCE, which is
                ;;the 0 -> n case.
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
                    (let*
                        (
                            (departure:object{UnityDepartureSchema}
                                (XI_UnityDepart sender receiver amount))
                            (carried:decimal (at "carried" departure))
                            (note:string     (at "note" departure))
                            ;;WHAT THE SENDER ACTUALLY PAID, which is the only fee figure a
                            ;;result may publish. `fee` alone is the ORDINARY rate, and it is
                            ;;0.0 on a self-move by design -- so a levied self-move reported
                            ;;"No volumetric fee" on a move it had just been charged for. The
                            ;;two are summed rather than reported side by side because the
                            ;;sender was debited once, not twice.
                            (assessed:decimal (+ fee (at "levied" departure)))
                        )
                        (X_UpdateLocalSupply (+ (- amount fee) carried) false)
                        (yield
                            (UDC_AcrossData receiver receiver-guard (- amount fee) here carried)
                            UNITY|HOME-CHAIN
                        )
                        ;;The routed route ALWAYS leaves a non-home chain, so the fee is
                        ;;always escrowed and the whole escrow always travels. Say so.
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
                    ;;Everything arrives here; the carried part STAYS as vault money and the
                    ;;receiver's net moves on, so chain 0 nets the carried sum.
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
    (defun UDC_UnityDeparture:object{UnityDepartureSchema}
        (carried:decimal subsidy:object{UnitySubsidySchema})
        @doc "The facts a departure owes its caller. Named rather than written as a literal at \
            \ both defpact sites, so the two routes cannot report different shapes."
        {"carried" : carried
        ,"levied"  : (at "levied" subsidy)
        ,"note"    : (at "note" subsidy)}
    )
    (defun UDC_UnitySubsidy:object{UnitySubsidySchema} (levied:decimal note:string)
        @doc "What the subsidy policy did. One constructor for all four outcomes, so a branch \
            \ cannot return a note without declaring what it took."
        {"levied" : levied
        ,"note"   : note}
    )

    ;;{5.2}  Compute [UC]
    (defun UC_UnityDepartureSays:string (said:string note:string)
        @doc "Join a departure's published result to its gas note, dropping the join when there \
            \ is no note -- which is every self-funded move, i.e. almost all of them. \
            \ \
            \ IT EXISTS SO THE TWO ROUTES CANNOT DIVERGE. `transfer-crosschain` and \
            \ `transfer-crosschain-routed` build different sentences and must append the note \
            \ the same way; done inline at both sites, one of them eventually would not."
        (if (= note "") said (format "{} {}" [said note]))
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
            \ DPTF charges, so native Unity and wrapped Unity are taxed identically. BELOW 1.0 \
            \ UNITS IT IS ZERO -- the dust floor, see `UC_UnityVolumetricTax` -- so callers \
            \ must treat a zero fee as ordinary rather than exceptional."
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
            \ Position 0 weighs ZERO -- `log_7(1)` is zero in every base -- which is the blind \
            \ band the function below rescales around. The weight itself is left alone: it is \
            \ mathematically forced, not an oversight."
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
            \ IT CHARGES FROM 1.0, AND THE 1--10 BAND IS RESCALED TO GET THERE. The units \
            \ digit carries weight zero -- its weight is `log_7(1)`, and the log of 1 is zero in \
            \ every base -- so the raw construction taxes every amount under 10 at EXACTLY \
            \ NOTHING, and any sum could be decomposed into sub-10 pieces to pay nothing at \
            \ all. Inside [1, 10) the amount is therefore multiplied by ten, taxed, and the \
            \ result divided by ten, which borrows the tens digit the band does not have. \
            \ \
            \ AT AND ABOVE 10 NOTHING CHANGED. `scale` is 1.0 there and the computation is the \
            \ original one, digit for digit -- so no amount that already paid pays differently, \
            \ and the hole is filled without repricing anything above it. An earlier draft \
            \ rescaled UNCONDITIONALLY and undercharged everything from 10 up (1,000 Unity paid \
            \ 1.028063010566 instead of 1.037911079557) because the curve is slowly REGRESSIVE: \
            \ taxing at ten times the amount always borrows a lower rate. Measured, not \
            \ reasoned -- -10.4% across the 10-50 band. \
            \ \
            \ BELOW 1.0 IT IS STILL ZERO, deliberately. That is the dust floor, not a blind \
            \ spot: rescaling further would tax amounts smaller than the fee itself. \
            \ \
            \ The rescale is applied IDENTICALLY in `U|DPTF.UC_VolumetricTax`, so native Unity \
            \ and wrapped Unity still agree digit for digit, and `<<U-VTT>>` in \
            \ `unity-harness.repl` is the oracle that holds them equal."
        (let*
            (
                ;;1] The rescale -- 10.0 only inside the blind band, 1.0 everywhere else, so
                ;;   at scale 1.0 every line below is the untouched original.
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
            \ because the VTT is zero below 1.0 units, a bulk of legs that are each under one \
            \ Unity is taxed nothing at all even when the legs sum to a large amount. That \
            \ hole used to open at 10; `XI_UnityBulkSubsidy` is what keeps it out of the \
            \ subsidised path."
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
    (defun URC_Emissions:object{stoa-ns.UnityMakerV2.UnityEmissionSchema} (stoa-height:integer)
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
                ;;THE CHAIN COUNT IS NOW GENUINELY READ FROM `coin`, through a MODREF, which
                ;;dispatches at CALL time -- so it is whatever `coin` currently says and needs no
                ;;UNITY redeploy when the fleet changes. See `UR_ChainIds`.
                ;;
                ;;IT USED TO BE `(length coin.VALID_CHAIN_IDS)`, a direct reference to another
                ;;module's `defconst`, under a comment claiming exactly the property it did not
                ;;have: that the count was "READ FROM `coin`, NOT COPIED" and that "a chain-count
                ;;change needs no UNITY redeploy at all". MEASURED and false -- a cross-module
                ;;constant is resolved at the CALLER's deploy and its value INLINED, so UNITY
                ;;held a frozen copy and nothing would have said so. Stale, it makes the braid
                ;;mint MORE than `block-emission`. Fixed 2026-12-09 by exposing the list as
                ;;`stoa-ns.StoaChainIdsV1.UR_ValidChainIds` and reading it through the interface.
                ;;
                ;;`chains` is still recorded in the output below, and still worth recording: it
                ;;says which count a given block's arithmetic was computed against, which is the
                ;;question an auditor has years later. Pinned by <<U-CHAINS>>.
                (chains:integer (length (UR_ChainIds)))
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
    (defun UR_ChainIds:[string] ()
        @doc "Every chain id this network has, asked of `coin` AT CALL TIME. \
            \ \
            \ THIS REPLACED A DIRECT REFERENCE TO `coin.VALID_CHAIN_IDS`, and the replacement is \
            \ a bug fix rather than a tidy-up. The old form's comment claimed the count was \
            \ *\"READ FROM `coin`, NOT COPIED\"* and that *\"a chain-count change needs no UNITY \
            \ redeploy at all\"*. Both false: a cross-module CONSTANT is resolved at the \
            \ CALLER's deploy and its VALUE inlined into the caller's dependency closure -- \
            \ measured with a two-module experiment where a callee's `defconst` grown from 2 \
            \ entries to 4 left the untouched caller still returning 2. UNITY therefore held a \
            \ FROZEN copy of the chain count, and nothing anywhere would have reported it stale. \
            \ \
            \ WHAT STALE WOULD HAVE COST, since it is the vault's money: `URC_Emissions` divides \
            \ by this length. Too small a count makes `chain-emission` too large, every chain \
            \ pays that share to its producer, and `stake-emission` is differenced against the \
            \ same wrong count -- so the braid mints MORE than `block-emission`, miners are \
            \ overpaid, the Vesta Vault is underpaid, and there is no kill switch to stop it. \
            \ \
            \ A MODREF IS THE ONLY CONSTRUCT THAT MAKES IT LIVE. `::` dispatches at CALL time, \
            \ so this returns whatever `coin` is current with no UNITY redeploy -- which is what \
            \ the old comment wanted to be true. A plain dot call to a `defun` would be no \
            \ better than the constant was (it inlines the closure and pins the hash) and is \
            \ forbidden in module source anyway. \
            \ \
            \ IT NEEDS `coin` AT UNITY'S LOAD, and that is satisfied rather than assumed: the \
            \ sandbox deploys `coin` at phase 04 and UNITY at the end of Stage 1, and on chain \
            \ both have existed since genesis. Only the INTERFACE has to be new, and it ships \
            \ ahead of `coin` in the round."
        (let ((ref-coin:module{stoa-ns.StoaChainIdsV1} coin))
            (ref-coin::UR_ValidChainIds)
        )
    )
    (defun UR_GuardOrSupplied:guard (account:string supplied:guard)
        @doc "<account>'s STORED guard if it has a Unity account, else <supplied>. \
            \ \
            \ IT EXISTS TO MAKE MINTING TOTAL, and that is the whole justification. `XI_Credit` \
            \ ends on `(enforce (= retg guard) \"Account guards do not match !\")` -- a deliberate \
            \ check that stops a caller OVERWRITING an existing guard. On every ordinary path \
            \ that enforce is right. On the COINBASE path it is a chain-halt waiting for one \
            \ mismatched guard: `coin.coinbase` offers the miner's COIN guard, the miner's UNITY \
            \ account may have been created by a transfer or rotated independently, and the two \
            \ need not be equal. A single such miner winning a block would abort every attempt \
            \ to build on that block. \
            \ \
            \ Reading the stored guard and handing it straight back makes the comparison \
            \ TRIVIALLY TRUE, so the check can no longer fire -- WITHOUT weakening it, because \
            \ nothing is overwritten: the value written is the value already there. <supplied> is \
            \ used only when there is no row at all, which is the account-creation case the \
            \ check was never about. \
            \ \
            \ `with-default-read` is correct here and the usual caveat does not apply: the hazard \
            \ it cannot handle is an absent COLUMN in a present ROW, and `guard` is an original \
            \ column of `coin-table` rather than one added by an upgrade."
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
                ;;HALF OF THE WRAP PEG, AND ONLY HALF -- deliberately. The invariant is
                ;;`Unity DPTF supply == this balance`, and the DPTF side lives in Ouronet
                ;;where this module cannot read it and should not try. Reporting the half it
                ;;CAN see lets an Ouronet-side check, or a test where both are visible, do the
                ;;subtraction. A number this module invented for the other side would be a
                ;;second opinion about a fact it has no access to.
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
    (defun UR_UnityFreeMoveAt:time (account:string)
        @doc "When <account> last took its free subsidised self-move ON THIS CHAIN. \
            \ \
            \ `UNITY|FreeMove` IS A TABLE OF ITS OWN, never a column on `coin-table`, and that \
            \ is load-bearing. A field added to an existing schema leaves every pre-existing \
            \ row without it, and `with-default-read` defaults an absent ROW, not an absent \
            \ FIELD -- so a column here would force a backfill across every Unity account that \
            \ has ever existed. A new table has no rows, the absent-ROW default applies, and \
            \ every account starts at the epoch, i.e. never used."
        (with-default-read UNITY|FreeMove account
            { "last-free-move" : (time "1970-01-01T00:00:00Z") }
            { "last-free-move" := t }
            t
        )
    )
    (defun URC_UnityFreeMoveReady:bool (account:string)
        @doc "Has <account>'s free self-move recharged on this chain?"
        (>= (diff-time (at "block-time" (chain-data)) (UR_UnityFreeMoveAt account))
            (* 1.0 UNITY|SUBSIDY-COOLDOWN))
    )
    (defun URC_UnityIzStationPaying:bool ()
        @doc "Is the Unity gas station paying for THIS transaction? \
            \ \
            \ `sender` in `chain-data` is the GAS PAYER, set in the transaction meta and \
            \ validated by `buy-gas`. Naming the station there means the station's guard \
            \ PASSED, so this cannot be spoofed -- a liar never reaches the module body. \
            \ \
            \ This single predicate is why no parallel subsidised entrypoint surface exists."
        (= (at "sender" (chain-data)) UNITY|GAS-STATION)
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
        (enforce (contains across-chain-id (UR_ChainIds)) "Target Chain is not a valid chainweb chain id")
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

    ;;{5.6}  Aux/X [XI/XE/XB]
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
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
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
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
            ;;THE ESCROW DRAIN'S EXACT SHAPE: acquire the account's own capability FIRST so
            ;;that `DEBIT` finds its guard satisfied, then debit. `XI_UnitySpend` is wrong
            ;;here -- it applies the TRANSFER FEE, and a redemption is not a transfer between
            ;;parties. Unwrapping your own Unity must not be taxed.
            (with-capability (UNITY|WRAP)
                (with-capability (DEBIT UNITY|WRAP-KONTO)
                    (XI_Debit UNITY|WRAP-KONTO amount)
                )
            )
            ;;<receiver-guard> IS FOR CREATION, not authorisation -- the same shape as
            ;;`XE_Mint`. A holder may have wrapped from an account that has since been swept
            ;;to zero and pruned; they must still be able to redeem.
            (with-capability (CREDIT receiver)
                (XI_Credit receiver receiver-guard amount)
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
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
    (defun XI_MintTo:string (account:string supplied-guard:guard amount:decimal)
        @doc "Mint <amount> to <account>, using <account>'s OWN guard when it has one. \
            \ \
            \ `XE_Mint` with one difference, and the difference is the point: the guard handed to \
            \ `XI_Credit` is `UR_GuardOrSupplied`, so the guard-equality `enforce` inside it \
            \ cannot fail. See that reader for why a coinbase cannot afford it to. <supplied-guard> \
            \ reaches the ledger only when the account does not exist yet. \
            \ \
            \ NOT A REPLACEMENT FOR `XE_Mint`. That one is the inter-module entrypoint and keeps \
            \ its critical inter-module gate; this is internal, `SECURE`-gated, and reached only \
            \ from `XE_MintBlock`, which has already passed that gate. \
            \ \
            \ THE GATE IS NAMED IN WORDS HERE RATHER THAN SPELLED, deliberately, and the same \
            \ care is taken in `_ifacecascade.py`'s own header for the same reason: \
            \ `_xprotect.py` -- which GENERATES the `;;Protection:` line above -- searches the \
            \ whole function text for the gate token and cannot tell prose from code. With the \
            \ literal spelled out, this `SECURE`-gated writer was annotated `Class 4 -- IMC`, a \
            \ security annotation that was false and read as verified. Measured at the same \
            \ time: 88 functions mention the token only in prose, of which 5 `X_` functions are \
            \ misclassified by it -- two of them pre-existing. Supply still rises through \
            \ the same `UNITY|XE>MINT` capability, so the amount is still validated as positive \
            \ and precision-checked there -- which is exactly why every caller below tests for \
            \ zero BEFORE calling."
        (require-capability (SECURE))
        (with-capability (UNITY|XE>MINT account amount)
            (XI_Credit account (UR_GuardOrSupplied account supplied-guard) amount)
            (X_UpdateLocalSupply amount true)
            ;;NAMED RATHER THAN "Write succeeded" -- this string is carried into the coinbase's
            ;;own return value, which for a block explorer is the only record of what the mint
            ;;did. `X_UpdateLocalSupply`'s write message is true and says nothing.
            (format "{} Unity minted to {} on chain {}." [amount account (at "chain-id" (chain-data))])
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_MintBlock:string (miner:string miner-guard:guard stoa-height:integer)
        @doc "Pay out ONE Stoa block's entire Unity emission. The single call `coin.coinbase` \
            \ makes. See `stoa-ns.UnityMakerV2` for why it is one call and not three. \
            \ \
            \ TOTAL BY CONSTRUCTION. There is no reachable `enforce` below this line, and each \
            \ guard against one is named where it sits: \
            \ \
            \   pre-genesis   every share is 0, so this RETURNS a sentence. It does not abort, \
            \                 because a no-op that aborts is not a no-op, and `coin` calls this \
            \                 on every block from the day it ships -- roughly 185,000 times \
            \                 before the first Unity exists. \
            \   zero share    `UNITY|XE>MINT` validates `amount` as POSITIVE, so minting a zero \
            \                 share aborts. Every branch therefore tests `> 0.0` first. This is \
            \                 not hypothetical: at Unity height 0 the chain and stake shares are \
            \                 both zero while the foundation share is 500,000,000, and from \
            \                 height 1 onward it is the other way round. \
            \   guard clash   `XI_MintTo` reads the account's own stored guard. \
            \   empty vault   `XI_UVV|Inject` PARKS when `vault-score` is 0 instead of dividing \
            \                 by it. The vault has no score until the first Ouronet account is \
            \                 synced, which may well be after genesis. \
            \   precision     every figure `URC_Emissions` returns is floored to UNITY|DECIMALS \
            \                 by the curve, so `UEV_CoinPrecision` cannot fire. \
            \ \
            \ THE HOME-CHAIN CONFINEMENT IS AN ARITHMETIC NECESSITY, not a convenience. \
            \ <chain-emission> is what ONE chain owes its producer and is paid on all ten; \
            \ <stake-emission> and <foundation-emission> are WHOLE-BLOCK figures. Paying those \
            \ two on every chain would multiply them by the chain count -- 90 Unity per block \
            \ becoming 900. `URC_Emissions` guarantees \
            \ `chain x chains + stake + foundation = block-emission`, and that identity only \
            \ holds if the braid pays the stake and foundation shares exactly once. \
            \ \
            \ MINTED AND INJECTED AS ONE ACT for the vault share. Crediting the vault's account \
            \ without `XI_UVV|Inject` makes the Unity real and unclaimable; injecting without \
            \ crediting makes the claims real and unbacked -- the second has happened on this \
            \ module before, 505.72 Unity, and `URH_UnitySupplyAudit` is what found it."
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
                    ;;THE PRE-GENESIS NO-OP. Returns; never enforces.
                    (format "Unity emission has not begun -- Stoa height {} is below {}"
                            [stoa-height UNITY|GENESIS-STOA-HEIGHT])
                    (with-capability (SECURE)
                        (let
                            (
                                ;;1]EVERY CHAIN pays its own producer.
                                (paid-miner:string
                                    (if (> chain-share 0.0)
                                        (XI_MintTo miner miner-guard chain-share)
                                        "no chain share at this height"))
                                ;;2]HOME CHAIN ONLY: the stake share, minted into the vault's
                                ;;account and injected into its books in the same breath.
                                (paid-vault:string
                                    (if (and home (> stake-share 0.0))
                                        (let ((x:string (XI_MintTo UVV|KONTO UVV|GUARD stake-share)))
                                            (XI_UVV|Inject stake-share))
                                        "no stake share here"))
                                ;;3]HOME CHAIN ONLY: an Era's premine, unsplit.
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
    ;;Protection: Class 2 — SECURE
    (defun XI_UnityDepart:object{UnityDepartureSchema}
        (sender:string receiver:string amount:decimal)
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
            \ Returns the carried sum AND the subsidy note; the caller yields the first onward \
            \ and reports the second. See `UnityDepartureSchema` for why the note travels with \
            \ the sum rather than being computed here and thrown away."
        (require-capability (SECURE))
        ;;SUBSIDY HOOK -- the source-chain half of every cross-chain route, direct and routed
        ;;alike. POLICED HERE AND ONLY HERE: a continuation carries no inspectable code, so
        ;;steps 1..n cannot be judged at all. The money leaves from here, so this is where the
        ;;allowance burns and the levy falls.
        ;;ITS ANSWER IS KEPT. Before 2026-12-11 this `if` stood alone and its result was
        ;;dropped on the floor, which is how a LEVIED move came to print the same sentence as a
        ;;free one.
        (let
            (
                (subsidy:object{UnitySubsidySchema}
                    (if (URC_UnityIzStationPaying)
                        (XI_UnitySubsidy sender receiver amount)
                        (UDC_UnitySubsidy 0.0 "")))
                (fee:decimal (UC_UnityTransferFee sender receiver amount))
            )
            (XI_Debit sender amount)
            ;;A ZERO FEE MUST NOT TOUCH AN ACCOUNT, and this is not a tidiness point: `XI_Credit`
            ;;REFUSES a non-positive amount, so passing a zero fee to either settlement path
            ;;aborts the whole departure. Two ordinary cases produce one -- a SUB-1.0 transfer,
            ;;which is under the tax's dust floor, and a same-address relocation, which is not a
            ;;transfer at all. Without these guards both were impossible to send across chains.
            ;;(The first case was every transfer under TEN until 2026-12-10, when the tax began
            ;;charging from 1.0. It got rarer; it did not go away, so the guards stay.)
            ;;THE FEE IS ROUTED BY `XI_UnitySettleFee`, NOT BY A SECOND COPY OF IT.
            ;;
            ;;Until 2026-12-11 this function open-coded the same home-or-escrow branch that
            ;;`XI_UnitySettleFee` already performs, including its own `(> fee 0.0)` guard
            ;;where that function already returns early on zero. Two copies of "where does a
            ;;fee go" is a change that has to be made twice, and the second is the one that
            ;;gets forgotten -- which is exactly what happened when the `UNITY|FEE` event was
            ;;added: emitted in the funnel, every cross-chain departure's fee would have been
            ;;invisible; emitted in the leaves instead, a carried escrow would have been
            ;;counted a SECOND time on arrival, since `XI_UVV|Receive(carried, true)` is the
            ;;same money moving, not new activity.
            ;;
            ;;THE DRAIN STAYS HERE because it is not fee routing. This chain may be carrying
            ;;earlier fees home even when THIS transfer contributed none.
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
    ;;Protection: Class 2 — SECURE
    (defun XI_UnitySubsidy:object{UnitySubsidySchema}
        (sender:string receiver:string amount:decimal)
        @doc "THE SUBSIDY POLICY. Called ONLY when the gas station is paying, and only from a \
            \ movement path. Either the move pays a fee, or it burns the account's free \
            \ allowance on THIS chain -- there is no third outcome, and no way through for \
            \ nothing. \
            \ \
            \ THE THREE CASES: \
            \   fee > 0        the move is already paying. Nothing to do; the ordinary spend \
            \                  path settles it. \
            \   fee = 0, ready a self-move with the allowance recharged. BURN the allowance. \
            \   fee = 0, spent a self-move with the allowance already used today. LEVY the fee \
            \                  deliberately -- `UC_UnityTransferFee` exempts self-moves BY \
            \                  DESIGN, and that exemption is the one hole an attacker can \
            \                  drive through, so the subsidised path assesses it anyway. \
            \ \
            \ THE ALLOWANCE BURNS ON THE SOURCE CHAIN ONLY. A draft burned the destination \
            \ too. It halves an attacker's rate and BREAKS CONSOLIDATION: a miner accruing on \
            \ ten chains and sweeping to one burns the destination nine times, so the chain \
            \ everything piles up on is never free again. The destination has no agency in a \
            \ transfer; charging it was charging the recipient for someone else's send."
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
                ;;DEBIT BEFORE SETTLE, AND THE ORDER IS THE WHOLE POINT.
                ;;`XI_UnitySettleFee` only CREDITS -- the vault on the home chain, the escrow
                ;;elsewhere. On the ordinary path `XI_UnitySpend` has already debited the
                ;;sender the gross amount, so settling moves money that was taken. HERE
                ;;nobody has been debited: a self-move takes nothing. Settling alone would
                ;;MINT the fee out of nothing and `unbacked` would stop being 0 -- the one
                ;;invariant the vault audit exists to hold.
                (let ((fee:decimal (UC_UnityVolumetricTax amount)))
                    (let ((taken:string  (XI_Debit sender fee))
                          (settled:string (XI_UnitySettleFee fee)))
                        (UDC_UnitySubsidy fee
                            "Gas subsidised by the station; the daily free self-move was already used today, so the fee was levied despite the self-move exemption.")))))
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_UnityBulkSubsidy:string
        (sender:string receivers:[string] amounts:[decimal] iz-anew:bool)
        @doc "THE SUBSIDY POLICY FOR A BULK LINE. Called only when the station is paying. \
            \ \
            \ ONE LARGE LEG MAY CARRY THE REST, and that is deliberate (owner, 2026-12-10): \
            \ *\"if we have 99 legs generate no fee but one leg generates at least the amount \
            \ of fee that would be generated if each were to be 1 unity, that is okay, because \
            \ that leg carries the fee of the legs.\"* \
            \ \
            \ SO THE TEST IS ON FEE, NOT AMOUNT. `total >= N` was considered and REFUSED: 100 \
            \ receivers where one gets 99.1 and ninety-nine get 0.009 passes that test while 99 \
            \ legs pay nothing. Gas scales with leg COUNT; fee does not. Comparing collected fee \
            \ against `N x fee(1.0)` ties the two together and cannot be gamed by hiding dust \
            \ legs behind one large one. \
            \ \
            \ NO COOLDOWN BRANCH EXISTS HERE. `UEV_BulkReceiversNotSender` already refuses a leg \
            \ back to the sender, so every leg is taxed and the self-move case cannot arise. \
            \ \
            \ BOTH SIDES USE THE RESCALED FLOOR. Comparing actual fees (floor 10) against \
            \ `N x fee(1.0)` (floor 1) is like against unlike -- a hundred legs of 1.0 collected \
            \ 0.000000000 and would have been refused, which is the case it exists to allow."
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
        @doc "Burn <account>'s free self-move on THIS chain. Writer, SECURE-gated."
        (require-capability (SECURE))
        (write UNITY|FreeMove account
            { "last-free-move" : (at "block-time" (chain-data)) })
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
            \ A ZERO FEE IS ORDINARY, not an error: a transfer under 1.0 unit is below the \
            \ tax's dust floor, and a same-address relocation is exempt by design. Returning \
            \ early on it keeps those from touching a table at all. It was the COMMON case \
            \ while the tax was blind below ten; since 2026-12-10 it is merely a normal one."
        (require-capability (SECURE))
        (if (= amount 0.0)
            "no fee"
            (let
                (
                    (home:bool (UC_UnityIzHomeChain (at "chain-id" (chain-data))))
                )
                ;;ANNOUNCED WHERE IT WAS CHARGED. This is the only place a volumetric fee is
                ;;assessed, which is what makes one `emit-event` complete -- see `UNITY|FEE`
                ;;for why neither `UNITY|FeeTally` nor `UVV|INJECT` can answer the same
                ;;question. EMITTED AFTER THE ROUTING, not before: an event for a fee that
                ;;then failed to land would be a reading an indexer cannot retract.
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
    ;;Protection: Class 1 — Innate protection offered by XI_UnitySubsidy, XI_Debit, XI_Credit,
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
            ;;THE SUBSIDY HOOK -- the single choke point for `C_Transfer`, `C_Transmit`,
            ;;`transfer` and `transfer-create`. Runs ONLY when the Unity gas station is paying;
            ;;a caller spending their own STOA passes through unchanged, fee and all.
            ;;
            ;;BEFORE THE DEBIT, DELIBERATELY. The levy branch debits the sender itself, and a
            ;;sender who cannot cover the levy must fail BEFORE any value has moved rather
            ;;than half-way through a transfer.
            (if (URC_UnityIzStationPaying)
                (XI_UnitySubsidy sender receiver amount)
                "self-funded")
            (XI_Debit sender amount)
            (XI_Credit receiver receiver-guard (- amount fee))
            (XI_UnitySettleFee fee)
            ;;RETURNS A STRING, NOT THE FEE. Every caller is a `:string` entrypoint -- `transfer`
            ;;and `transfer-create` are declared that way by `fungible-v1` -- so returning the
            ;;decimal fee here made the whole transfer surface fail its own typecheck at the
            ;;first real call. The fee is recoverable from `UC_UnityTransferFee` by anyone who
            ;;wants it, and is stated here so a client does not have to.
            (if (= fee 0.0)
                (format "{} Unity moved on chain {}. No volumetric fee." [amount (at "chain-id" (chain-data))])
                (format "{} Unity moved on chain {}. Volumetric fee {} {}."
                        [amount (at "chain-id" (chain-data)) fee
                         (if (UC_UnityIzHomeChain (at "chain-id" (chain-data)))
                             "injected to the vault"
                             "escrowed on this chain")]))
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
                        (emit-event (UNITY|ESCROW_SWEPT held))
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
    ;;Protection: Class 1 — Innate protection offered by XI_UnityBulkSubsidy, XI_Debit,
    ;;Protection:          XI_BulkCreditExisting, XI_BulkCreditAnew, XI_UnitySettleFee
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
        ;;SUBSIDY HOOK. The hybrid line is two partitions: [existing] and [new]. Each is
        ;;checked under its own rule -- the second carries the account-creation floor.
        (if (URC_UnityIzStationPaying)
            (let ((a:string (XI_UnityBulkSubsidy sender (at 0 receivers) (at 0 amounts) false))
                  (b:string (XI_UnityBulkSubsidy sender (at 1 receivers) (at 1 amounts) true)))
                "hybrid subsidised")
            "self-funded")
        (XI_Debit sender total)
        (XI_BulkCreditExisting (at 0 receivers) (UC_UnityNetAmounts (at 0 amounts)))
        (XI_BulkCreditAnew (at 1 receivers) receiver-guards (UC_UnityNetAmounts (at 1 amounts)))
        ;;ONE settle across BOTH partitions, for the same reason as XI_BulkSpend.
        (XI_UnitySettleFee
            (+ (fold (+) 0.0 (UC_UnityBulkFees (at 0 amounts)))
               (fold (+) 0.0 (UC_UnityBulkFees (at 1 amounts)))))
    )
    ;;Protection: Class 1 — Innate protection offered by XI_UnityBulkSubsidy, XI_Debit,
    ;;Protection:          XI_BulkCreditAnew, XI_BulkCreditExisting, XI_UnitySettleFee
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
        ;;SUBSIDY HOOK -- before the debit, so a line that cannot qualify fails with nothing moved.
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
                (format "{} Unity moved on chain {} to {} recipients." [total (at "chain-id" (chain-data)) count])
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
                (format "{} Unity moved on chain {} to {} recipients." [total (at "chain-id" (chain-data)) count])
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
                (format "{} Unity moved on chain {} to {} recipients." [total (at "chain-id" (chain-data)) count])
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
                (format "{} Unity moved on chain {} to {} recipients." [total (at "chain-id" (chain-data)) count])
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
                (format "{} Unity moved on chain {} to {} recipients." [total (at "chain-id" (chain-data)) count])
            )
        )
    )

    ;;<=========================================================================>
    ;;{6}  [UNITY-VESTA-VAULT Submodule]
    ;;{UVV.3}  CST
    ;;<=========================================================================>
    ;;THE VAULT'S OWN POT AND LEDGER KEY.
    (defconst UVV|VAULT-KEY:string               "UVV")
    (defconst UVV|DALOS-KEY:string               "UVV|DALOS")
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

    ;;THE DALOS HANDLE, AS A STORED VALUE RATHER THAN A NAME.
    ;;
    ;;The vault is keyed by OURONET account, so paying a claimant means asking DALOS three
    ;;things: does the account exist, who owns it, and which Stoa address does it get paid at.
    ;;UNITY used to name `ouronet-ns.DALOS` directly, and that made the module UNDEPLOYABLE on
    ;;chains 1-9: Pact resolves a module name when it COMPILES, and DALOS exists on chain 0
    ;;alone.
    ;;
    ;;GATING THE CALL CANNOT FIX THAT, which is the single most useful fact in this block. A
    ;;reference reached only inside `(if (= chain-id "0") ...)` STILL aborts the deploy --
    ;;`Module ouronet-ns has no such member: DALOS` -- measured 2026-11-22 on a module whose
    ;;only use of DALOS sat inside exactly that branch. There is no runtime check that can
    ;;rescue a load-time name.
    ;;
    ;;So the module is a RUNTIME VALUE, typed on `stoa-ns.StoaAccountReaderV1` (which is on
    ;;every chain) and registered by `A_UVV|RegisterDalos` on chain 0 only. On chains 1-9 this
    ;;row is never written and never read, because every entrypoint that would reach it is
    ;;refused by `UEV_UVV|ChainZero` first.
    ;;
    ;;IT IS STORED RATHER THAN PASSED IN because `UR_AccountGuard` decides who OWNS a claim
    ;;and `UR_AccountStoa` decides where it is PAID. A caller-supplied module could answer both
    ;;dishonestly and redirect somebody else's rewards; registration is an admin act under
    ;;`GOV|STOA_MASTERS`.
    (defschema UVV|DalosSchema
        @doc "The single stored handle on the Ouronet account registry."
        dalos:module{stoa-ns.StoaAccountReaderV1}
    )
    (deftable UVV|Dalos:{UVV|DalosSchema})        ;;Key = UVV|DALOS-KEY (single row)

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
                (ref-DALOS:module{stoa-ns.StoaAccountReaderV1} (UR_UVV|Dalos))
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

    ;;{UVV.5.4}  Validate [UEV/CAP]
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
        (UEV_UVV|ChainZero)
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
    ;;Protection: Class 2 — SECURE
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
            ;;THE TALLY, AND <fee> IS WHY IT IS A PARAMETER RATHER THAN A GUESS. Four callers
            ;;bring FEE here -- the chain-0 settle, the two cross-chain carries, and the bulk
            ;;path -- and one brings a VOLUNTARY injection, `C_UVV|Inject`, which is somebody
            ;;donating and not volume that moved. The two are indistinguishable from inside
            ;;this function, so the caller states which it is. A new call site cannot silently
            ;;be counted as the wrong kind; it has to answer the question.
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
        (UEV_UVV|ChainZero)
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
        (UEV_UVV|ChainZero)
        (with-capability (UVV|INJECT amount)
            ;;UNTAXED, AND DELIBERATELY SO. A fee on a gift to the vault would be injected into
            ;;that same vault a moment later -- circular, and it would be counted twice.
            (with-capability (DEBIT unity-account)
                (XI_Debit unity-account amount)
            )
            ;;`false` -- A VOLUNTARY INJECTION IS NOT VOLUME. Somebody is donating Unity to
            ;;the vault; nothing moved between two parties and no fee was raised. Counting it
            ;;would let anyone inflate the volume figure at will by injecting to themselves.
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
        ;;SUBSIDY HOOK -- COOLDOWN ONLY. A collect is a PAYOUT, not a transfer: it debits the
        ;;vault and credits the claimant, and levies nothing. So there is no fee to charge and
        ;;no economic lever at all -- the allowance is the only control. One free collect per
        ;;chain per 23h; beyond that the claimant pays their own gas.
        ;;
        ;;KEYED ON THE OURONET ACCOUNT, which is what the vault pays by. The claimant may have
        ;;no Unity account yet -- a first collect opens one -- so keying on a Stoa address would
        ;;fail for exactly the people this subsidy exists to serve.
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
                        (format "{} Unity collected to {} on chain {}." [owed payment-account (at "chain-id" (chain-data))])
                    )
                    "nothing to collect"
                )
            )
        )
    )

)

;;<=========================================================================>
;;  TABLES
;;
;;  HERE, not in the REPL loader, as of 2026-11-22. They were in
;;  `REPL/deploy-unity.repl` only -- which made UNITY the ONE module in the
;;  tree with `deftable` forms and no `create-table` beside them (61 of 62
;;  ouronet modules carry their own; DPMF is the other exception and is in
;;  archive mode, where the tables already exist).
;;
;;  IT IS NOT A STYLE POINT. `_deploybundle.py` emits a deploy transaction by
;;  concatenating `.pact` SOURCES, so a `create-table` living in a `.repl`
;;  loader is invisible to it: the generated `Deploy/` file declared UNITY's
;;  ten tables and created NONE of them. Pasting that on chain gives a module
;;  that loads, passes every signature check, and then fails on the first read
;;  of any table it owns.
;;
;;  ORDER: carried fungible surface, then the policy chain and its latch, then
;;  the vault. No dependency between them -- `create-table` only needs its
;;  `deftable` -- so this is the reading order, not a required one.
;;<=========================================================================>
;;UPGRADE MODE -- the table already exists on chain:  (create-table coin-table)
;;UPGRADE MODE -- the table already exists on chain:  (create-table LocalSupply)
;;UPGRADE MODE -- the table already exists on chain:  (create-table P|T)
;;UPGRADE MODE -- the table already exists on chain:  (create-table P|MT)
;;UPGRADE MODE -- the table already exists on chain:  (create-table UNITY|SealTable)
;;ALREADY CREATED ON HOMUNCULUS BY FILE 21 -- `create-table` ABORTS on an existing
;;table, so re-emitting this would fail the transaction on all ten chains:
;;  (create-table UNITY|FreeMove)
;;UPGRADE MODE -- the table already exists on chain:  (create-table UNITY|CriticalIMP)
;;UPGRADE MODE -- the table already exists on chain:  (create-table UNITY|FeeTally)
;;UPGRADE MODE -- the table already exists on chain:  (create-table UVV|Vault)
;;UPGRADE MODE -- the table already exists on chain:  (create-table UVV|VaultUser)
;;UPGRADE MODE -- the table already exists on chain:  (create-table UVV|Epoch)
;;UPGRADE MODE -- the table already exists on chain:  (create-table UVV|Dalos)
