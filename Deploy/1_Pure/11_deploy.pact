;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 11 of 26
;; This is STEP 11 of 27 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-10 must have run first, including the init steps between deploys.
;; 3 source file(s), 200,711 gas measured in the REPL gas model, 287,153 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   0_Stoa/unity/01_UNITY.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/01_DPDC-UDC.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/02_DPDC.pact
;;
;; TOTAL: 1 interface(s), 3 module(s), 14 table(s)
;; What it DEPLOYS, in load order:
;;   -- 0_Stoa/unity/01_UNITY.pact
;;      module     UNITY
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/01_DPDC-UDC.pact
;;      module     DPDC-UDC
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/02_DPDC.pact
;;      interface  BrandingUsageTertiaryV4
;;      module     DPDC
;;      table      P|T
;;      table      P|MT
;;      table      DPSF|T|Properties
;;      table      DPSF|T|Nonces
;;      table      DPSF|T|VerumRoles
;;      table      DPSF|T|Account
;;      table      DPSF|T|AccountSupplies
;;      table      DPNF|T|Properties
;;      table      DPNF|T|Nonces
;;      table      DPNF|T|VerumRoles
;;      table      DPNF|T|Account
;;      table      DPNF|T|AccountSupplies
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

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

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/01_DPDC-UDC.pact ========
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; DpdcUdcV2: already deployed and unchanged -- see LIVE_INTERFACES


(module DPDC-UDC GOV
    @doc "DPDC-UDC is the data-construction module for the DPDC collectables family, \
        \ implementing DpdcUdcV2 and OuronetPolicyV2. It defines the core collectables \
        \ schemas (Properties, NonceElement/NonceData, VerumRoles, per-account roles, \
        \ AccountSupply, Set definitions, URI type/data, metadata) and exposes named UDC_ \
        \ constructors for each — including zero/default builders. It holds no domain tables \
        \ (only its policy tables), serving purely as the shared object-builder layer other \
        \ DPDC modules call."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements DpdcUdcV2)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DPDC-UDC                           (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-UDC_ADMIN)))
    (defcap GOV|DPDC-UDC_ADMIN ()                       (enforce-guard GOV|MD_DPDC-UDC))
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
    (defcap P|DPDC-UDC|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-UDC|CALLER))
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
        (with-capability (GOV|DPDC-UDC_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPDC-UDC_ADMIN)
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
        (with-capability (GOV|DPDC-UDC_ADMIN)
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
        (with-capability (GOV|DPDC-UDC_ADMIN)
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
                (mg:guard (create-capability-guard (P|DPDC-UDC|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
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
    ;;
    ;;Properties UDCs
    ;;
    ;;  [1]
    ;;
    (defun UDC_DPDC|Properties:object{DpdcUdcV2.DPDC|Properties}
        (
            a:string b:string c:string d:string e:string
            f:bool g:bool h:bool i:bool
            j:bool k:bool l:bool m:bool
            n:bool o:integer p:integer
        )
        {"id"                           : a
        ,"owner-konto"                  : b
        ,"creator-konto"                : c
        ,"name"                         : d
        ,"ticker"                       : e
        ,"can-upgrade"                  : f
        ,"can-change-owner"             : g
        ,"can-change-creator"           : h
        ,"can-add-special-role"         : i
        ,"can-transfer-nft-create-role" : j
        ,"can-freeze"                   : k
        ,"can-wipe"                     : l
        ,"can-pause"                    : m
        ,"is-paused"                    : n
        ,"nonces-used"                  : o
        ,"set-classes-used"             : p}
    )
    ;;
    ;;  [2]
    ;;
    (defun UDC_NonceElement:object{DpdcUdcV2.DPDC|NonceElement} 
        (   
            a:integer b:integer c:integer d:string
            e:object{DpdcUdcV2.DPDC|NonceData}
            f:object{DpdcUdcV2.DPDC|NonceData}
        )
        {"nonce-class"      : a
        ,"nonce-value"      : b
        ,"nonce-supply"     : c
        ,"nonce-holder"     : d
        ,"nonce-data"       : e
        ,"split-data"       : f}
    )
    (defun UDC_NonceData:object{DpdcUdcV2.DPDC|NonceData} 
        (
            a:decimal b:decimal c:string d:string 
            e:object{DpdcUdcV2.NonceMetaData}
            f:object{DpdcUdcV2.URI|Type}
            g:object{DpdcUdcV2.URI|Data}
            h:object{DpdcUdcV2.URI|Data}
            i:object{DpdcUdcV2.URI|Data}
        )
        {"royalty"          : a
        ,"ignis"            : b
        ,"name"             : c
        ,"description"      : d
        ,"meta-data"        : e
        ,"asset-type"       : f
        ,"uri-primary"      : g
        ,"uri-secondary"    : h
        ,"uri-tertiary"     : i}
    )
    (defun UDC_NonceMetaData:object{DpdcUdcV2.NonceMetaData}
        (a:decimal b:[integer] c:object)
        {"score"            : a
        ,"composition"      : b
        ,"meta-data"        : c}
    )
    (defun UDC_URI|Type:object{DpdcUdcV2.URI|Type}
        (a:bool b:bool c:bool d:bool e:bool f:bool g:bool)
        {"image"            : a
        ,"audio"            : b
        ,"video"            : c
        ,"document"         : d
        ,"archive"          : e
        ,"model"            : f
        ,"exotic"           : g}
    )
    (defun UDC_URI|Data:object{DpdcUdcV2.URI|Data}
        (a:string b:string c:string d:string e:string f:string g:string)
        {"image"            : a
        ,"audio"            : b
        ,"video"            : c
        ,"document"         : d
        ,"archive"          : e
        ,"model"            : f
        ,"exotic"           : g}
    )
    ;;
    ;;  [3]
    ;;
    (defun UDC_DPDC|VerumRoles:object{DpdcUdcV2.DPDC|VerumRoles}
        (a:[string] b:[string] c:[string] d:[string] e:string f:string g:[string] h:[string] i:[string] j:string k:[string])
        {"a-frozen"                 : a
        ,"r-exemption"              : b
        ,"r-nft-add-quantity"       : c
        ,"r-nft-burn"               : d
        ,"r-nft-create"             : e
        ,"r-nft-recreate"           : f
        ,"r-nft-update"             : g
        ,"r-modify-creator"         : h
        ,"r-modify-royalties"       : i
        ,"r-set-new-uri"            : j
        ,"r-transfer"               : k}
    )
    ;;
    ;;  [4]
    ;;
    (defun UDC_DPSF|AccountRoles:object{DpdcUdcV2.DPSF|AccountRoles}
        (a:object{DpdcUdcV2.AccountRoles} b:bool c:string d:string)
        {"roles"                : a
        ,"role-nft-add-quantity": b
        ,"id"                   : c
        ,"account"              : d}
    )
    (defun UDC_DPNF|AccountRoles:object{DpdcUdcV2.DPNF|AccountRoles}
        (a:object{DpdcUdcV2.AccountRoles} b:string c:string)
        {"roles"                : a
        ,"id"                   : b
        ,"account"              : c}
    )
    (defun UDC_AccountRoles:object{DpdcUdcV2.AccountRoles}
        (a:bool b:bool c:bool d:bool e:bool f:bool g:bool h:bool i:bool j:bool)
        {"frozen"               : a
        ,"role-exemption"       : b
        ,"role-nft-burn"        : c
        ,"role-nft-create"      : d
        ,"role-nft-recreate"    : e
        ,"role-nft-update"      : f
        ,"role-modify-creator"  : g
        ,"role-modify-royalties": h
        ,"role-set-new-uri"     : i
        ,"role-transfer"        : j}
    )
    ;;
    ;;  [5]
    ;;
    (defun UDC_DPDC|AccountSupply:object{DpdcUdcV2.DPDC|AccountSupply} 
        (a:string b:string c:integer d:integer)
        {"account"  : a
        ,"id"       : b
        ,"nonce"    : c
        ,"supply"   : d}
    )
    ;;
    ;;  [6]
    ;;
    (defun UDC_DPDC|AllowedClassForSetPosition:object{DpdcUdcV2.DPDC|AllowedClassForSetPosition} 
        (a:integer)
        @doc "<C> = AllowedClassForSetPosition"
        {"allowed-sclass"   : a}
    )
    (defun UDC_DPDC|AllowedNonceForSetPosition:object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition} 
        (a:[integer])
        @doc "<N> = AllowedNonceForSetPosition"
        {"allowed-nonces"   : a}
    )
    (defun UDC_DPDC|Set:object{DpdcUdcV2.DPDC|Set}
        (
            a:integer b:string c:decimal d:integer e:bool f:bool g:bool
            h:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]
            i:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}]
            j:object{DpdcUdcV2.DPDC|NonceData}
            k:object{DpdcUdcV2.DPDC|NonceData}
        )
        @doc "<S> = Set"
        {"set-class"                    : a
        ,"set-name"                     : b
        ,"set-score-multiplier"         : c
        ,"nonce-of-set"                 : d
        ,"iz-active"                    : e
        ,"primordial"                   : f
        ,"composite"                    : g
        ,"primordial-set-definition"    : h
        ,"composite-set-definition"     : i
        ,"nonce-data"                   : j
        ,"split-data"                   : k}
    )
    ;;
    ;;  [CUSTOM]
    ;;
    ;;  [2]
    ;;
    (defun UDC_ZeroNonceElement:object{DpdcUdcV2.DPDC|NonceElement} ()
        (UDC_NonceElement
            0 0 0 BAR
            (UDC_ZeroNonceData)
            (UDC_ZeroNonceData)
        )
    )
    (defun UDC_ZeroNonceData:object{DpdcUdcV2.DPDC|NonceData} ()
        (UDC_NonceData
            0.0 0.0 BAR BAR (UDC_NoMetaData)
            (UDC_ZeroURI|Type) (UDC_ZeroURI|Data)
            (UDC_ZeroURI|Data) (UDC_ZeroURI|Data)
        )
    )
    (defun UDC_NoMetaData:object{DpdcUdcV2.NonceMetaData} ()
        (UDC_MetaData {})
    )
    (defun UDC_MetaData:object{DpdcUdcV2.NonceMetaData}
        (meta-data:object)
        (UDC_NonceMetaData -1.0 [0] meta-data)
    )
    ;; UDC_ScoreMetaData removed — DPDC Audit #45L: see interface-side removal note above.
    (defun UDC_ZeroURI|Type:object{DpdcUdcV2.URI|Type} ()
        (UDC_URI|Type false false false false false false false)
    )
    (defun UDC_ZeroURI|Data:object{DpdcUdcV2.URI|Data} ()
        (UDC_URI|Data BAR BAR BAR BAR BAR BAR BAR)
    )
    ;;
    ;;  [6]
    ;;
    (defun UDC_NoPrimordialSet:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}] ()
        [(UDC_DPDC|AllowedNonceForSetPosition [0])]
    )
    (defun UDC_NoCompositeSet:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}] ()
        [(UDC_DPDC|AllowedClassForSetPosition -1)]
    )
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]

)

;; --- tables for 01_DPDC-UDC.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/02_DPDC.pact ============
;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_02/0_Interfaces/02_Core.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface BrandingUsageTertiaryV4
    @doc "Exposes Branding Functions for Semi-Fungibles (S) and Non-Fungibles (N)"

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
    ;;
    (defun C_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string entity-id:string son:bool logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun C_UpgradeBranding (patron:string executor:string entity-id:string son:bool months:integer))

)

;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
;; DpdcV3: already deployed and unchanged -- see LIVE_INTERFACES

;;
(module DPDC GOV
    @doc "DPDC is the central collectables (NFT/SFT) state module, implementing DpdcV2, \
        \ BrandingUsageTertiaryV2 and OuronetPolicyV2. It owns all the domain tables — \
        \ separate DPSF (SFT) and DPNF (NFT) tables for Properties, Nonces, VerumRoles, \
        \ per-account Roles and AccountSupplies — and is the sole home of the UR_/URH_ \
        \ readers, UEV_ validators, CAP_Owner/Creator gates, and the XE_/XI_/XB_ write \
        \ primitives every other DPDC module routes persistence through. It also handles \
        \ collection branding and exposes the DPDC smart-account governor."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements BrandingUsageTertiaryV4)
    (implements DpdcV3)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_DPDC                               (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|DPDC_ADMIN)))
    (defcap GOV|DPDC_ADMIN ()                           (enforce-guard GOV|MD_DPDC))
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|CollectiblesKey ()                       (+ (CT_Namespace) ".dh_sc_dpdc-keyset"))
    ;;
    ;; [SC-Names]
    (defun GOV|DPDC|SC_NAME ()                          (at 0 ["Σ.μЖâAáпδÃàźфнMAŸôIÌjȘЛδεЬÍБЮoзξ4κΩøΠÒçѺłœщÌĘчoãueUøVlßHšδLτε£σž£ЙLÛòCÎcďьčfğÅηвČïnÊвÞIwÇÝмÉŠвRмWć5íЮzGWYвьżΨπûEÃdйdGЫŁŤČçПχĘŚślьЙŤğLУ0SýЭψȘÔÜнìÆkČѺȘÍÍΛ4шεнÄtИςȘ4"]))
    ;;
    ;;
    ;; [PBLs]
    (defun GOV|DPDC|PBL ()                              (at 0 ["9G.2j95rkomKqd207CDg5yycyKcAy1AqFhjy6D0rCr0Kbwe9E6libtveIHsAIw9F2c43v6IHILIBf62r2LD58xHE09kypyoevL62E81wHL4zj9tIyspf5df82upuBGGKmIsHGuvH86fHMMi99n0htsypL9h3dMHFCIx8ogeynkmCIghxK871rlkas8iDfce7AwAbiajr7H1LHi17mLD7aJu6m7xmcAABkhxtwb4Kqbk8xLpehakyu3AvajgJvtfeysoH67irvplA0as86Jls1r3d3oHms9Maaja9856wzybpthMGs6qDAzacE24skcA30wvm77BLhrdh0ymkl3vbJ9lG641J7ofg5K9gEbHD4ioFHLEajL28qsD4cFEhdDthDzwF8EnBBc74Dikqn9xixFap5Jxhl7D0owz5d9MDJzfjgx3jbdpD3zglsq83iC4fhcpbz3KeAi11Ig2pgIqnmwwqA0Exr5073w7lgzlrw3Ff7Co9uuxbnLuJvlFzgfGeIwM2Dmev1JskqEGK0Ck0B87iagsHFI76HC6sKnwrHnkl0sl8pAf0pbBaw9MbqLs"]))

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
    (defcap P|DPDC|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC|CALLER))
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
        (with-capability (GOV|DPDC_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPDC_ADMIN)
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
        (with-capability (GOV|DPDC_ADMIN)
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
        (with-capability (GOV|DPDC_ADMIN)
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
                (ref-P|BRD:module{OuronetPolicyV2} BRD)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|DPDC|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;
    (defconst DPDC|SC_KEY                               (GOV|CollectiblesKey))
    (defconst DPDC|SC_NAME                              (GOV|DPDC|SC_NAME))
    (defconst DPDC|SC_STOA-NAME                         "k:xxx")
    (defconst BAR                                       (CT_Bar))
    (defconst FRG                                       1000)
    ;;{3.2}  schemas
    ;;{3.3}  tables
    ;;
    (deftable DPSF|T|Properties:{DpdcUdcV2.DPDC|Properties})            ;;Key = <DPSF-id>      
    (deftable DPSF|T|Nonces:{DpdcUdcV2.DPDC|NonceElement})              ;;Key = <DPSF-id> + BAR + <nonce>
    (deftable DPSF|T|VerumRoles:{DpdcUdcV2.DPDC|VerumRoles})            ;;Key = <DPSF-id>
    (deftable DPSF|T|Account:{DpdcUdcV2.DPSF|AccountRoles})             ;;Key = <DPSF-id> + BAR + <account>
    (deftable DPSF|T|AccountSupplies:{DpdcUdcV2.DPDC|AccountSupply})    ;;Key = <account> + BAR + <DPSF-id> + BAR + <nonce>
    ;;
    (deftable DPNF|T|Properties:{DpdcUdcV2.DPDC|Properties})            ;;Key = <DPNF-id>      
    (deftable DPNF|T|Nonces:{DpdcUdcV2.DPDC|NonceElement})              ;;Key = <DSNF-id> + BAR + <nonce>
    (deftable DPNF|T|VerumRoles:{DpdcUdcV2.DPDC|VerumRoles})            ;;Key = <DPNF-id>
    (deftable DPNF|T|Account:{DpdcUdcV2.DPNF|AccountRoles})             ;;Key = <DPNF-id> + BAR + <account> 
    (deftable DPNF|T|AccountSupplies:{DpdcUdcV2.DPDC|AccountSupply})    ;;Key = <account> + BAR + <DPNF-id> + BAR + <nonce>

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    (defcap DPDC|GOV ()
        @doc "Governor Capability for the DPDC Smart DALOS Account"
        true
    )
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    ;;
    ;;
    (defcap AHU ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ah:string "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
            )
            (ref-DALOS::CAP_EnforceAccountOwnership ah)
            (compose-capability (SECURE))
        )
    )
    (defcap DPDC|C>UPDATE-BRD (entity-id:string son:bool)
        @event
        (CAP_Owner entity-id son)
        (compose-capability (P|DPDC|CALLER))
    )
    (defcap DPDC|C>UPGRADE-BRD (entity-id:string son:bool)
        @event
        (CAP_Owner entity-id son)
        (compose-capability (P|DPDC|CALLER))
    )
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;
    ;; [Keys]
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
    ;;
    (defun UDC_Control:object{DpdcUdcV2.DPDC|Properties}
        (id:string son:bool cu:bool cco:bool ccc:bool casr:bool ctncr:bool cf:bool cw:bool cp:bool)
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
            )
            (ref-DPDC-UDC::UDC_DPDC|Properties
                id
                (UR_OwnerKonto id son)
                (UR_CreatorKonto id son)
                (UR_Name id son)
                (UR_Ticker id son)
                cu cco ccc casr ctncr cf cw cp
                (UR_IsPaused id son)
                (UR_NoncesUsed id son)
                (UR_SetClassesUsed id son)
            )
        )
    )
    ;;{5.2}  Compute [UC]
    (defun UC_ParseSignedInteger:integer (value:string)
        @doc "Converts an integer written as string, to integer, working for negative values aswell."
        (let
            (
                (is-negative:bool (= (take 1 value) "-"))
                (abs-str:string (if is-negative (drop 1 value) value))
                (parsed-int:integer (str-to-int abs-str))
            )
            (if is-negative
                (- parsed-int)
                parsed-int
            )
        )
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;prefix (dirty/scan-tier reads), not UR_ (point reads); matches this file's other URH_* scans.
    (defun URH_AS-Keys:[string] (son:bool)
        (keys (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies))
    )
    ;;
    ;; [1] - [Properties]
    (defun UR_Properties:object{DpdcUdcV2.DPDC|Properties} (id:string son:bool)
        (read (if son DPSF|T|Properties DPNF|T|Properties) id)
    )
    (defun UR_OwnerKonto:string (id:string son:bool)
        (at "owner-konto" (UR_Properties id son))
    )
    (defun UR_CreatorKonto:string (id:string son:bool)
        (at "creator-konto" (UR_Properties id son))
    )
    (defun UR_Name:string (id:string son:bool)
        (at "name" (UR_Properties id son))
    )
    (defun UR_Ticker:string (id:string son:bool)
        (at "ticker" (UR_Properties id son))
    )
    (defun UR_CanUpgrade:bool (id:string son:bool)
        (at "can-upgrade" (UR_Properties id son))
    )
    (defun UR_CanChangeOwner:bool (id:string son:bool)
        (at "can-change-owner" (UR_Properties id son))
    )
    (defun UR_CanChangeCreator:bool (id:string son:bool)
        (at "can-change-creator" (UR_Properties id son))
    )
    (defun UR_CanAddSpecialRole:bool (id:string son:bool)
        (at "can-add-special-role" (UR_Properties id son))
    )
    (defun UR_CanTransferNftCreateRole:bool (id:string son:bool)
        (at "can-transfer-nft-create-role" (UR_Properties id son))
    )
    (defun UR_CanFreeze:bool (id:string son:bool)
        (at "can-freeze" (UR_Properties id son))
    )
    (defun UR_CanWipe:bool (id:string son:bool)
        (at "can-wipe" (UR_Properties id son))
    )
    (defun UR_CanPause:bool (id:string son:bool)
        (at "can-pause" (UR_Properties id son))
    )
    (defun UR_IsPaused:bool (id:string son:bool)
        (at "is-paused" (UR_Properties id son))
    )
    (defun UR_NoncesUsed:integer (id:string son:bool)
        (at "nonces-used" (UR_Properties id son))
    )
    (defun UR_SetClassesUsed:integer (id:string son:bool)
        (at "set-classes-used" (UR_Properties id son))
    )
    ;; [2] - [Nonce Element] - Only positive nonces can be read this way; Negative Nonces will error out except for <UR_NonceSupply>
    (defun UR_NonceElement:object{DpdcUdcV2.DPDC|NonceElement} (id:string son:bool nonce:integer)
        (read (if son DPSF|T|Nonces DPNF|T|Nonces) (concat [id BAR (format "{}" [nonce])]))
    )
    (defun UR_NonceClass:integer (id:string son:bool nonce:integer)
        (at "nonce-class" (UR_NonceElement id son (abs nonce)))
    )
    (defun UR_NonceValue:integer (id:string son:bool nonce:integer)
        (at "nonce-value" (UR_NonceElement id son nonce))
    )
    (defun UR_NonceSupply:integer (id:string son:bool nonce:integer)
        @doc "Can be used with negative Nonce Value"
        (if son
            (if (< nonce 0)
                (* FRG (UR_AccountNonceSupply DPDC|SC_NAME id son (abs nonce)))
                (at "nonce-supply" (UR_NonceElement id son (abs nonce)))
            )
            (if (< nonce 0)
                FRG
                (at "nonce-supply" (UR_NonceElement id son (abs nonce)))
            )
        )
    )
    (defun UR_NonceHolder:string (id:string son:bool nonce:integer)
        (at "nonce-holder" (UR_NonceElement id son nonce))
    )
    (defun UR_NativeNonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool nonce:integer)
        (at "nonce-data" (UR_NonceElement id son nonce))
    )
    (defun UR_SplitNonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool nonce:integer)
        (at "split-data" (UR_NonceElement id son nonce))
    )
    (defun UR_NonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool nonce:integer)
        (if (< nonce 0)
            (UR_SplitNonceData id son (abs nonce))
            (UR_NativeNonceData id son nonce)
        )
    )
    ;;
    ;; [2.1] - [Generic Nonce-Data Read]
    (defun UR_N|Royalty:decimal (n:object{DpdcUdcV2.DPDC|NonceData})
        @doc "Forward-looking hook for the upcoming Escrow/NFT marketplace (not yet built) — no on-chain \
            \ consumer reads this today, unlike UR_N|IgnisRoyalty below, which DPDC-T's transfer pricing \
            \ actively consumes. Confirmed intentional, not dead/unfinished code. DPDC Audit #26M."
        (at "royalty" n)
    )
    (defun UR_N|IgnisRoyalty:decimal (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "ignis" n)
    )
    (defun UR_N|Name:string (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "name" n)
    )
    (defun UR_N|Description:string (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "description" n)
    )
    (defun UR_N|MetaData:object{DpdcUdcV2.NonceMetaData} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "meta-data" n)
    )
    (defun UR_N|AssetType:object{DpdcUdcV2.URI|Type} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "asset-type" n)
    )
    (defun UR_N|Primary:object{DpdcUdcV2.URI|Data} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "uri-primary" n)
    )
    (defun UR_N|Secondary:object{DpdcUdcV2.URI|Data} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "uri-secondary" n)
    )
    (defun UR_N|Tertiary:object{DpdcUdcV2.URI|Data} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "uri-tertiary" n)
    )
    ;;  [2.1.1] - [Generic Nonce-MetaData Read]
    (defun UR_N|RawScore:decimal (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "score" (UR_N|MetaData n))
    )
    (defun UR_N|Composition:[integer] (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "composition" (UR_N|MetaData n))
    )
    (defun UR_N|RawMetaData:object (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "meta-data" (UR_N|MetaData n))
    )
    ;;  [2.2] - [Existing Nonce-Data Read]
    ;;  [Uses Above Functions, instead of <n> would use <(UR_NativeNonceData id son nonce)> or <(UR_SplitNonceData id son nonce)>]
    ;;
    ;;  [3] - [VerumRoles]
    (defun UR_VerumRoles:object{DpdcUdcV2.DPDC|VerumRoles} (id:string son:bool)
        (if son
            (read DPSF|T|VerumRoles id)
            (read DPNF|T|VerumRoles id)
        )
    )
    (defun UR_Verum1:[string] (id:string son:bool)
        (at "a-frozen" (UR_VerumRoles id son))
    )
    (defun UR_Verum2:[string] (id:string son:bool)
        (at "r-exemption" (UR_VerumRoles id son))
    )
    (defun UR_Verum3:[string] (id:string son:bool)
        (at "r-nft-add-quantity" (UR_VerumRoles id son))
    )
    (defun UR_Verum4:[string] (id:string son:bool)
        (at "r-nft-burn" (UR_VerumRoles id son))
    )
    (defun UR_Verum5:string (id:string son:bool)
        (at "r-nft-create" (UR_VerumRoles id son))
    )
    (defun UR_Verum6:string (id:string son:bool)
        (at "r-nft-recreate" (UR_VerumRoles id son))
    )
    (defun UR_Verum7:[string] (id:string son:bool)
        (at "r-nft-update" (UR_VerumRoles id son))
    )
    (defun UR_Verum8:[string] (id:string son:bool)
        (at "r-modify-creator" (UR_VerumRoles id son))
    )
    (defun UR_Verum9:[string] (id:string son:bool)
        (at "r-modify-royalties" (UR_VerumRoles id son))
    )
    (defun UR_Verum10:string (id:string son:bool)
        (at "r-set-new-uri" (UR_VerumRoles id son))
    )
    (defun UR_Verum11:[string] (id:string son:bool)
        (at "r-transfer" (UR_VerumRoles id son))
    )
    (defun URv_GetVerumChain:[string] (id:string son:bool rp:integer)
        (enforce (contains rp [1 2 3 4 7 8 9 11]) "Invalid Position for Multi Verum")
        (cond
            ((= rp 1) (UR_Verum1 id son))
            ((= rp 2) (UR_Verum2 id son))
            ((= rp 3) (UR_Verum3 id son))
            ((= rp 4) (UR_Verum4 id son))
            ((= rp 7) (UR_Verum7 id son))
            ((= rp 8) (UR_Verum8 id son))
            ((= rp 9) (UR_Verum9 id son))
            ((= rp 11) (UR_Verum11 id son))
            [BAR]
        )
    )
    ;; [4] - [Account]
    (defun UR_IzAccount:bool (account:string id:string son:bool)
        (let
            (
                (trial 
                    (if son
                        (try false (read DPSF|T|Account (concat [id BAR account])))
                        (try false (read DPNF|T|Account (concat [id BAR account])))
                    )
                ) 
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun UR_CA|R:object{DpdcUdcV2.AccountRoles} (id:string son:bool account:string)
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (f:bool false)
            )
            (if son
                (with-default-read DPSF|T|Account (concat [id BAR account])
                    { "roles" : (ref-DPDC-UDC::UDC_AccountRoles f f f f f f f f f f)}
                    { "roles" := rolez}
                    rolez
                )
                (with-default-read DPNF|T|Account (concat [id BAR account])
                    { "roles" : (ref-DPDC-UDC::UDC_AccountRoles f f f f f f f f f f)}
                    { "roles" := rolez}
                    rolez
                )
            )
        )
    )
    (defun UR_CA|R-AddQuantity:bool (id:string account:string)
        (with-default-read DPSF|T|Account (concat [id BAR account])
            { "role-nft-add-quantity" : false}
            { "role-nft-add-quantity" := rnaq }
            rnaq
        )
    )
    (defun UR_CA|R-Frozen:bool (id:string son:bool account:string)
        (at "frozen" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Exemption:bool (id:string son:bool account:string)
        (at "role-exemption" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Burn:bool (id:string son:bool account:string)
        (at "role-nft-burn" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Create:bool (id:string son:bool account:string)
        (at "role-nft-create" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Recreate:bool (id:string son:bool account:string)
        (at "role-nft-recreate" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Update:bool (id:string son:bool account:string)
        (at "role-nft-update" (UR_CA|R id son account))
    )
    (defun UR_CA|R-ModifyCreator:bool (id:string son:bool account:string)
        (at "role-modify-creator" (UR_CA|R id son account))
    )
    (defun UR_CA|R-ModifyRoyalties:bool (id:string son:bool account:string)
        (at "role-modify-royalties" (UR_CA|R id son account))
    )
    (defun UR_CA|R-SetUri:bool (id:string son:bool account:string)
        (at "role-set-new-uri" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Transfer:bool (id:string son:bool account:string)
        (at "role-transfer" (UR_CA|R id son account))
    )
    ;; [5] - [AccountSupplies]
    (defun UR_AccountSupply:object{DpdcUdcV2.DPDC|AccountSupply} (account:string id:string son:bool nonce:integer)
        (read
            (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies)
            (concat [account BAR id BAR (format "{}" [nonce])])
        )
    )
    (defun UR_AccountNonceSupply:integer (account:string id:string son:bool nonce:integer)
        @doc "Returns the Supply of a Nonce on an account, returning -1 if no supply is detected \
        \ If the Account exists and has no supply, it would return as 0."
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (zs:object{DpdcUdcV2.DPDC|AccountSupply} (ref-DPDC-UDC::UDC_DPDC|AccountSupply BAR BAR -1 -1))
            )
            (at "supply" (try zs (UR_AccountSupply account id son nonce)))
        )
    )
    (defun UR_AccountNoncesSupplies:[integer] (account:string id:string son:bool nonces:[integer])
        @doc "Returns the Supplies of the <nonces> used in the input"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (fold
                (lambda
                    (acc:[integer] element:integer)
                    (ref-U|LST::UC_AppL acc (UR_AccountNonceSupply account id son element))
                )
                []
                nonces
            )
        ) 
    )
    ;;
    ;;  [URD]
    ;;
    ;;1] Returns Collectables held by Account
    (defun URH_HeldCollectables:[string] (account:string son:bool)
        @doc "Returns all Collectables that are registered for a given <account>"
        (map (at "id")
            (select (if son DPSF|T|Account DPNF|T|Account) ["id"]
                (where "account" (= account))
            )
        )
    )
    ;;2]Returns Accounts that are registered for a given Collectable
    (defun URH_ExistingCollectables:[string] (dpdc:string son:bool)
        @doc "Returns all Ouronet Accounts that are registered for a given <dpdc>"
        (map (at "account")
            (select (if son DPSF|T|Account DPNF|T|Account) ["account"]
                (where "id" (= dpdc))
            )
        )
    )
    ;;3]Returns a List of DPTFs that are owned by a given Account for Management Purposes
    (defun URH_OwnedCollectables:[string] (account:string son:bool)
        @doc "Returns all Collectables that can be managed by the given <account>"
        (map (at "id")
            (select (if son DPSF|T|Properties DPNF|T|Properties) ["id"]
                (where "owner-konto" (= account))
            )
        )
    )
    ;;
    (defun URH_AccountNonces:[integer] (account:string id:string son:bool)
        (let 
            (
                (tbl (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies))
                (results 
                    (map (at "nonce")
                        (filter
                            (lambda (x) (> (at "supply" x) 0))
                            (select tbl ["nonce" "supply"]
                                (and?
                                    (where "id" (= id))
                                    (where "account" (= account))
                                )
                            )
                        )
                        
                    )
                )
            )
            (if (= (length results) 0) 
                [] 
                results
            )
        )
    )
    (defun URH_AccountNoncesWithSupplies:[object] (account:string id:string son:bool)
        @doc "Returns an object with keys <nonce> and <supply> with the required data"
        (let 
            (
                (tbl (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies))
                (results 
                    (select tbl ["nonce" "supply"]
                        (and?
                            (where "id" (= id))
                            (where "account" (= account))
                        )
                    )
                )
            )
            ;;DPDC Audit #34M: was [{}] (a 1-element list of an empty object with no "nonce"/"supply"
            ;;keys) -- a phantom result that inflates any caller's (length ...) count by 1 for an
            ;;account holding zero nonces. Mirror URH_AccountNonces's correct [] for the empty case.
            (if (= (length results) 0)
                []
                (filter (lambda (x) (> (at "supply" x) 0)) results)
            )
        )
    )
    ;;
    (defun URCi_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator}
        (entity-id:string son:bool)
        @doc "Cost preview for C_UpdatePendingBranding (Branding tier; son->4.0 else 5.0)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner:string (UR_OwnerKonto entity-id son))
                (multiplier:decimal (if son 4.0 5.0))
            )
            (ref-IGNIS::UDC_BrandingCumulator owner multiplier)
        )
    )
    (defun URCi_UpgradeBranding:decimal (months:integer)
        @doc "Cost preview for C_UpgradeBranding (delegates to BRD single source; \
            \ the exec path bills the same value via ref-BRD::XE_UpgradeBranding)."
        (let
            (
                (ref-BRD:module{BrandingV3} BRD)
            )
            (ref-BRD::URCi_UpgradeBranding months)
        )
    )
    ;;{5.4}  Validate [UEV/CAP]
    (defun UEV_id (id:string son:bool)
        (if son
            (with-default-read DPSF|T|Properties id
                { "nonces-used"   : -1 }
                { "nonces-used"   := ne }
                (enforce (>= ne 0) (format "DPSF ID {} does not exist" [id]))
            )
            (with-default-read DPNF|T|Properties id
                { "nonces-used"   : -1 }
                { "nonces-used"   := ne }
                (enforce (>= ne 0) (format "DPNF ID {} does not exist" [id]))
            )
        )
    )
    (defun UEV_NonceMapper (id:string son:bool nonces:[integer])
        (map
            (lambda
                (idx:integer)
                (UEV_Nonce id son (at idx nonces))
            )
            (enumerate 0 (- (length nonces) 1))
        )
    )
    (defun UEV_Nonce (id:string son:bool nonce:integer)
        @doc "Validates a nonce for the given DPDC id. \
            \ SHADOWED-GUARD FIX: all three predicates used to sit in ONE enforce BELOW a \
            \ <UR_NonceValue> binding. That reader hard-reads DPSF|T|Nonces / DPNF|T|Nonces \
            \ keyed by the nonce itself, and Pact evaluates let bindings before the body - so \
            \ nonce 0 or any nonce above <nonces-used> aborted on 'row not found' and NONE of \
            \ the three predicates was reachable for any input. \
            \ The two INPUT guards now run before the keyed read; the third is kept after it as \
            \ a data-integrity assertion. Message is unchanged on every path."
        (let
            (
                (an:integer (abs nonce))
                (nu:integer (UR_NoncesUsed id son))
            )
            ;;Split rather than folded into one enforce on purpose: the second predicate needs a
            ;;read keyed BY <an>, so it can only be evaluated once <an> is known to be in range.
            (enforce (and (!= an 0) (<= an nu)) "Invalid Nonce Value")
            (enforce (= an (UR_NonceValue id son an)) "Invalid Nonce Value")
        )
    )
    (defun UEV_CanUpgradeON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanUpgrade id son))
            )
            (enforce x (format "{} properties cannot be upgraded" [id]))
        )
    )
    (defun UEV_CanPauseON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanPause id son))
            )
            (enforce x (format "{} cannot be paused" [id]))
        )
    )
    (defun UEV_CanAddSpecialRoleON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanAddSpecialRole id son))
            )
            (enforce x (format "For {} no special roles can be added" [id]))
        )
    )
    (defun UEV_ToggleSpecialRole (id:string son:bool toggle:bool)
        (if toggle
            (UEV_CanAddSpecialRoleON id son)
            true
        )
    )
    (defun UEV_CanFreezeON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanFreeze id son))
            )
            (enforce x (format "{} cannot be freezed" [id]))
        )
    )
    (defun UEV_CanWipeON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanWipe id son))
            )
            (enforce x (format "{} cannot be wiped" [id]))
        )
    )
    (defun UEV_PauseState (id:string son:bool state:bool)
        (let
            (
                (x:bool (UR_IsPaused id son)) ;;false
            )
            (if state
                (enforce x (format "{} is already unpaused" [id]))
                (enforce (not x) (format "{} is already paused" [id]))
            )
        )
    )
    (defun UEV_AccountAddQuantityState (id:string account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-AddQuantity id account))
            )
            (enforce (= x state) (format "Add Quantity Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountFreezeState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Frozen id son account))
            )
            (enforce (= x state) (format "Frozen for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountExemptionState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Exemption id son account))
            )
            (enforce (= x state) (format "Exemption Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountBurnState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Burn id son account))
            )
            (enforce (= x state) (format "NFT Burn Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountUpdateState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Update id son account))
            )
            (enforce (= x state) (format "NFT Update Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountModifyCreatorState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-ModifyCreator id son account))
            )
            (enforce (= x state) (format "Modify Creator Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountModifyRoyaltiesState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-ModifyRoyalties id son account))
            )
            (enforce (= x state) (format "Modify Royalties Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountTransferState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Transfer id son account))
            )
            (enforce (= x state) (format "Transfer Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountCreateState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Create id son account))
            )
            (enforce (= x state) (format "Create Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountRecreateState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Recreate id son account))
            )
            (enforce (= x state) (format "Recreate Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountSetUriState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-SetUri id son account))
            )
            (enforce (= x state) (format "Set Uri Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_Royalty (royalty:decimal)
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-U|DALOS::UEV_Fee royalty)
        )
    )
    (defun UEV_IgnisRoyalty (royalty:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (ignis-pr:integer (ref-DPTF::UR_Decimals ignis-id))
            )
            (enforce
                (= (floor royalty ignis-pr) royalty)
                (format "The Ignis input amount of {} is not conform with its precision" [royalty])
            )
        )
    )
    (defun UEV_Name (name:string)
        @doc "Bounds a nonce's free-text name. See DPDC Audit #12Hb."
        (enforce
            (<= (length name) 256)
            (format "Nonce name cannot exceed 256 characters (got {})" [(length name)])
        )
    )
    (defun UEV_Description (description:string)
        @doc "Bounds a nonce's free-text description: max 1024 words, max 256 characters per \
            \ word. See DPDC Audit #12Hb."
        (let*
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (words:[string]
                    (if (= (length description) 0)
                        []
                        (ref-U|LST::UC_SplitString " " description)
                    )
                )
                (word-count:integer (length words))
            )
            (enforce
                (<= word-count 1024)
                (format "Nonce description cannot exceed 1024 words (got {})" [word-count])
            )
            (enforce
                (fold (and) true (map (lambda (w:string) (<= (length w) 256)) words))
                "Every word in a nonce description must be 256 characters or fewer"
            )
        )
    )
    (defun UEV_MetaDataBag (meta-data:object)
        @doc "Coarse anti-bloat ceiling on the free-form NFT trait bag consumed by AQP-ANK/AQP-SCORE \
            \ for trait scoring — total serialized size, since Pact cannot enumerate an untyped \
            \ object's keys for a precise per-key/per-value check. See DPDC Audit #12Hb."
        (enforce
            (<= (length (format "{}" [meta-data])) 8192)
            "Nonce meta-data is too large (8192 character serialized ceiling)"
        )
    )
    (defun UEV_AssetType (asset-type:object{DpdcUdcV2.URI|Type})
        @doc "At least one of the 7 asset-type flags must be set; any combination up to all 7 \
            \ simultaneously is valid. See DPDC Audit #12Hb."
        (enforce
            (fold (or) false
                [
                    (at "image" asset-type)    (at "audio" asset-type)
                    (at "video" asset-type)    (at "document" asset-type)
                    (at "archive" asset-type)  (at "model" asset-type)
                    (at "exotic" asset-type)
                ]
            )
            "At least one asset-type flag must be set"
        )
    )
    (defun UEV_UriData (u:object{DpdcUdcV2.URI|Data})
        @doc "Bounds every link string in a URI|Data bundle (uri-primary/secondary/tertiary each \
            \ carry one — primary/high-res/thumbnail tiers of the same element) to 2048 characters — \
            \ generous for any real link/CID, blocks raw payloads hiding in a link field. \
            \ See DPDC Audit #12Hb."
        (enforce
            (fold (and) true
                (map (lambda (l:string) (<= (length l) 2048))
                    [
                        (at "image" u)    (at "audio" u)
                        (at "video" u)    (at "document" u)
                        (at "archive" u)  (at "model" u)
                        (at "exotic" u)
                    ]
                )
            )
            "A URI link string exceeds the 2048 character limit"
        )
    )
    (defun UEV_NftNonceExistance (id:string nonce:integer existance:bool)
        (let
            (
                (x:string (UR_NonceHolder id false nonce))
                (ft:string (format "NFT {} Nonce {} must have Existance set to {} for Operation" [id nonce existance]))
            )
            (if (> nonce 0)
                (if existance
                    (enforce (!= x BAR) ft)
                    (enforce (= x BAR) ft)
                )
                (let
                    (
                        (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                        (split-data:object{DpdcUdcV2.DPDC|NonceData} (UR_SplitNonceData id false nonce))
                        (znd:object{DpdcUdcV2.DPDC|NonceData} (ref-DPDC-UDC::UDC_ZeroNonceData))
                    )
                    (if existance
                        (enforce (!= split-data znd) ft)
                        (enforce (= split-data znd) ft)
                    )
                )
            )
        )
    )
    (defun UEV_NonceQuantityInclusion (account:string id:string son:bool nonce:integer amount:integer)
        (let
            (
                (nonce-supply:integer (UR_AccountNonceSupply account id son nonce))
            )
            (if (or son (< nonce 0))
                (enforce 
                    (<= amount nonce-supply) 
                    (format 
                        "Account {} doesnt hold {} {} Nonce {} in sufficient quantity for Operation!" 
                        [account (if son "SFT" "NFT") id nonce]
                    )
                )
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (nft-holder:string (UR_NonceHolder id false nonce))
                        (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                    )
                    ;;1] ACTIVE-NONCE check, and the ORIGINAL check on this branch. Kept FIRST and
                    ;;with its ORIGINAL MESSAGE, so every refusal that fired here before still fires
                    ;;here, with the same wording: [6.4]_AQP-EXHAUSTIVE-DPNF <<TX-AQP-NF01>> pins it
                    ;;by message, and reordering these two broke that pin the first time round. It
                    ;;is also the only check that distinguishes an INACTIVATED nonce, which stores
                    ;;BAR here. But it must never be the ONLY gate, because it compares an
                    ;;ABBREVIATION, not an identity. <nonce-holder> stores
                    ;;OI|UC_ShortAccount = (take 5) + "..." + (take -3) = 11 characters, two of
                    ;;which are the fixed `Ѻ.` prefix. Any two glyph-valid accounts sharing three
                    ;;leading and three trailing body characters are IDENTICAL to it, and the
                    ;;account string is chosen freely by whoever deploys it -- GLYPH|UEV_DalosAccount
                    ;;checks length, prefix, separator and charset, and does not bind the string to
                    ;;the guard.
                    ;;2] FULL-ACCOUNT possession, and the fix. <nonce-supply> is read from the
                    ;;AccountSupplies table, whose key carries the COMPLETE 162-character account
                    ;;string, so it is the only value in scope that can tell two accounts apart. It
                    ;;was already bound at the top of this function and, on this branch alone, was
                    ;;never spent. Added AFTER line 1 and with a DISTINCT message, so the two
                    ;;refusals stay tellable apart -- the RT-C-001 lesson.
                    ;;Pinned by RedTeam/[RT-D2]_Ownership-Collectables.repl <<RT-D-002d>>.
                    (enforce (= sa nft-holder)
                        (format "Account {} doesnt hold NFT {} Nonce {}" [account id nonce]))
                    (enforce (<= amount nonce-supply)
                        (format "Account {} is not the full-account holder of NFT {} Nonce {}"
                            [account id nonce]))
                )
            )
        )
    )
    (defun UEV_NonceQuantityInclusionMapper (account:string id:string son:bool nonces:[integer] amounts:[integer])
        (map
            (lambda
                (idx:integer)
                (UEV_NonceQuantityInclusion account id son (at idx nonces) (at idx amounts))
            )
            (enumerate 0 (- (length nonces) 1))
        )
    )
    ;;
    (defun UEV_ExecutorIsOwnerKonto (executor:string entity-id:string son:bool)
        @doc "BINDS <executor> to <entity-id>'s owner, across BOTH collectable kinds. \
            \ \
            \ Ownership is proven INDIRECTLY: DPDC|C>UPDATE-BRD / C>UPGRADE-BRD call CAP_Owner, \
            \ which enforces ownership of the DERIVED (UR_OwnerKonto entity-id son) -- HANDOFF \
            \ 4g. This supplies the other half, that the account the caller NAMED is that owner. \
            \ \
            \ <son> IS PART OF THE KEY, not decoration. DPSF and DPNF are separate tables and a \
            \ given id can exist in both, so an owner lookup without <son> is a lookup of a \
            \ different token. Reading through UR_OwnerKonto with the same pair the capability \
            \ uses is what stops the binder and the enforce disagreeing about which token they \
            \ are talking about. \
            \ (patron/executor canon 2.2, indirect route named.)"
        (enforce (= executor (UR_OwnerKonto entity-id son))
            "Executor is not the Entity Owner")
    )
    (defun CAP_Owner (id:string son:bool)
        @doc "Enforces DPSF or DPNF Token ID Ownership"
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (UR_OwnerKonto id son))
        )
    )
    (defun CAP_Creator (id:string son:bool)
        @doc "Enforces DPSF or DPNF Token ID Creator Ownership"
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (UR_CreatorKonto id son))
        )
    )
    (defun CAP_OwnerOrCreator (id:string son:bool)
        @doc "Enforces DPSF or DPNF Token ID Owner or Creator Ownership"
        (enforce-one
            (format "Owner or Creator for {} {} not verified" [(if son "DPSF" "DPNF") id])
            [
                (enforce-guard (create-user-guard (CAP_Owner id son)))
                (enforce-guard (create-user-guard (CAP_Creator id son)))
            ]
        )
    )
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;
    ;; [<AccountsTable> Writings] [0]
    ;;Enforce: 5 call sites (C_IssueDigitalCollection, A_RegisterAssetToLaunchpad, XE_DeployAccountWNE,
    ;;          DPDC-I, TS02-DPAD) -- relocating UEV_EnforceAccountExists duplicates it 5x.
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XBv_DeployAccountSFT
        (
            account:string id:string
            input-rnaq:bool f:bool re:bool rnb:bool rnc:bool rnr:bool
            rnu:bool rmc:bool rmr:bool rsnu:bool rt:bool
        )
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
            )
            (ref-DALOS::UEV_EnforceAccountExists account)
            (UEV_id id true)
            (with-default-read DPSF|T|Account (concat [id BAR account])
                (ref-DPDC-UDC::UDC_DPSF|AccountRoles
                    (ref-DPDC-UDC::UDC_AccountRoles f re rnb rnc rnr rnu rmc rmr rsnu rt)
                    input-rnaq
                    id account
                )
                {"roles"                    := r
                ,"role-nft-add-quantity"    := rnaq
                ,"id"                       := i
                ,"account"                  := a}
                (write DPSF|T|Account (concat [id BAR account])
                    (ref-DPDC-UDC::UDC_DPSF|AccountRoles r rnaq i a)
                )
            )
        )
    )
    ;;Enforce: 5 call sites (C_IssueDigitalCollection, A_RegisterAssetToLaunchpad, XE_DeployAccountWNE,
    ;;          DPDC-I, TS02-DPAD) -- relocating UEV_EnforceAccountExists duplicates it 5x.
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XBv_DeployAccountNFT 
        (
            account:string id:string
            f:bool re:bool rnb:bool rnc:bool rnr:bool
            rnu:bool rmc:bool rmr:bool rsnu:bool rt:bool
        )
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
            )
            (ref-DALOS::UEV_EnforceAccountExists account)
            (UEV_id id false)
            (with-default-read DPNF|T|Account (concat [id BAR account])
                (ref-DPDC-UDC::UDC_DPNF|AccountRoles
                    (ref-DPDC-UDC::UDC_AccountRoles f re rnb rnc rnr rnu rmc rmr rsnu rt)
                    id account
                )
                {"roles"                    := r
                ,"id"                       := i
                ,"account"                  := a}
                (write DPNF|T|Account (concat [id BAR account])
                    (ref-DPDC-UDC::UDC_DPNF|AccountRoles r i a)
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_DeployAccountWNE (account:string id:string son:bool)
        (P|UEV_IMC)
        (let
            (
                (collection-account-exists:bool (UR_IzAccount account id son))
                (f:bool false)
            )
            (if (not collection-account-exists)
                (if son
                    (XBv_DeployAccountSFT account id f f f f f f f f f f f)
                    (XBv_DeployAccountNFT account id f f f f f f f f f f)
                )
                true
            )
        )
    )
    ;;
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Rnaq (id:string account:string toggle)
        (P|UEV_IMC)
        (update DPSF|T|Account (concat [id BAR account])
            {"role-nft-add-quantity" : toggle}
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|AccountRoles (id:string son:bool account:string new-roles:object{DpdcUdcV2.AccountRoles})
        (require-capability (SECURE))
        (if son
            (update DPSF|T|Account (concat [id BAR account])
                {"roles" : new-roles}
            )
            (update DPNF|T|Account (concat [id BAR account])
                {"roles" : new-roles}
            )
        )
    )
    ;; [<PropertiesTable> Writings] [1]
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_I|Collection
        (id:string son:bool idp:object{DpdcUdcV2.DPDC|Properties})
        (P|UEV_IMC)
        (if son
            (insert DPSF|T|Properties id idp)
            (insert DPNF|T|Properties id idp)
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Specs (id:string son:bool specs:object{DpdcUdcV2.DPDC|Properties})
        (P|UEV_IMC)
        (if son
            (update DPSF|T|Properties id specs)
            (update DPNF|T|Properties id specs)
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|IsPaused (id:string son:bool toggle:bool)
        (P|UEV_IMC)
        (if son
            (update DPSF|T|Properties id {"is-paused" : toggle})
            (update DPNF|T|Properties id {"is-paused" : toggle})
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|NoncesUsed (id:string son:bool new-nv:integer)
        (P|UEV_IMC)
        (if son
            (update DPSF|T|Properties id {"nonces-used" : new-nv})
            (update DPNF|T|Properties id {"nonces-used" : new-nv})
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|SetClassesUsed (id:string son:bool new-nsc:integer)
        (P|UEV_IMC)
        (if son
            (update DPSF|T|Properties id {"set-classes-used" : new-nsc})
            (update DPNF|T|Properties id {"set-classes-used" : new-nsc})
        )
    )
    ;; [<NoncesTable> Writings] [2]
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_I|CollectionElement (id:string son:bool nonce-value:integer ned:object{DpdcUdcV2.DPDC|NonceElement})
        (P|UEV_IMC)
        (if son
            (insert DPSF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) ned)
            (insert DPNF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) ned)
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|NonceSupply (id:string nonce-value:integer new-supply:integer)
        (P|UEV_IMC)
        (update DPSF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"nonce-supply" : new-supply})
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|NonceHolder (id:string nonce-value:integer new-holder-account:string)
        (P|UEV_IMC)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (iz-bar:bool (if (= new-holder-account BAR) true false))
                (sh:string
                    (if iz-bar
                        BAR
                        (ref-I|OURONET::OI|UC_ShortAccount new-holder-account)
                    )
                )
            )
            (update DPNF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"nonce-holder" : sh})
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|NonceOrSplitData (id:string son:bool nonce-value:integer nos:bool nd:object{DpdcUdcV2.DPDC|NonceData} )
        (P|UEV_IMC)
        (if nos
            (if son
                (update DPSF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"nonce-data" : nd})
                (update DPNF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"nonce-data" : nd})
            )
            (if son
                (update DPSF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"split-data" : nd})
                (update DPNF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"split-data" : nd})
            )
        )
    )
    ;; [<VerumRolesTable> Writings] [3]
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_I|VerumRoles (id:string son:bool verum-chain:object{DpdcUdcV2.DPDC|VerumRoles})
        (P|UEV_IMC)
        (if son
            (insert DPSF|T|VerumRoles id verum-chain)
            (insert DPNF|T|VerumRoles id verum-chain)
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole1 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"a-frozen" : ul})
            (update DPNF|T|VerumRoles id {"a-frozen" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole2 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-exemption" : ul})
            (update DPNF|T|VerumRoles id {"r-exemption" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole3 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-add-quantity" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-add-quantity" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole4 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-burn" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-burn" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole5 (id:string son:bool ul:string)
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-create" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-create" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole6 (id:string son:bool ul:string)
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-recreate" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-recreate" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole7 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-update" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-update" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole8 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-modify-creator" : ul})
            (update DPNF|T|VerumRoles id {"r-modify-creator" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole9 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-modify-royalties" : ul})
            (update DPNF|T|VerumRoles id {"r-modify-royalties" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole10 (id:string son:bool ul:string)
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-set-new-uri" : ul})
            (update DPNF|T|VerumRoles id {"r-set-new-uri" : ul})
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_U|VerumRole11 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-transfer" : ul})
            (update DPNF|T|VerumRoles id {"r-transfer" : ul})
        )
    )
    ;;
    ;;  [Indirect Writings]
    ;;
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Frozen (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"frozen" : toggle}
                    (remove "frozen" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Exemption (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-exemption" : toggle}
                    (remove "role-exemption" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Burn (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-nft-burn" : toggle}
                    (remove "role-nft-burn" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Create (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-nft-create" : toggle}
                    (remove "role-nft-create" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Recreate (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-nft-recreate" : toggle}
                    (remove "role-nft-recreate" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Update (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-nft-update" : toggle}
                    (remove "role-nft-update" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|ModifyCreator (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-modify-creator" : toggle}
                    (remove "role-modify-creator" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|ModifyRoyalties (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-modify-royalties" : toggle}
                    (remove "role-modify-royalties" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|SetNewUri (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-set-new-uri" : toggle}
                    (remove "role-set-new-uri" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|Transfer (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-transfer" : toggle}
                    (remove "role-transfer" (UR_CA|R id son account))
                )
            )
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_U|VerumRoles (id:string son:bool rp:integer aor:bool account:string)
        (P|UEV_IMC)
        (if (contains rp [5 6 10])
            (if aor
                (with-capability (SECURE)
                    (cond
                        ((= rp 5) (XI_U|VerumRole5 id son account))
                        ((= rp 6) (XI_U|VerumRole6 id son account))
                        ((= rp 10) (XI_U|VerumRole10 id son account))
                        true
                    )
                )
                true
            )
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (current-verum-chain:[string] (URv_GetVerumChain id son rp))
                    (ul:[string] (ref-U|DALOS::UCv_NewRoleList current-verum-chain account aor))
                )
                (with-capability (SECURE)
                    (cond
                        ((= rp 1) (XI_U|VerumRole1 id son ul))
                        ((= rp 2) (XI_U|VerumRole2 id son ul))
                        ((= rp 3) (XI_U|VerumRole3 id son ul))
                        ((= rp 4) (XI_U|VerumRole4 id son ul))
                        ((= rp 7) (XI_U|VerumRole7 id son ul))
                        ((= rp 8) (XI_U|VerumRole8 id son ul))
                        ((= rp 9) (XI_U|VerumRole9 id son ul))
                        ((= rp 11) (XI_U|VerumRole11 id son ul))
                        true
                    )
                )
            )
        )
    )
    ;;
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_W|Supply (account:string id:string son:bool nonce-value:integer amount:integer)
        (P|UEV_IMC)
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (tbl (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies))
                (ki:string (concat [account BAR id BAR (format "{}" [nonce-value])]) )
            )
            (with-default-read tbl ki
                (ref-DPDC-UDC::UDC_DPDC|AccountSupply account id nonce-value -1)
                {"account"  := a
                ,"id"       := b
                ,"nonce"    := c
                ,"supply"   := d}
                (write tbl ki
                    (ref-DPDC-UDC::UDC_DPDC|AccountSupply a b c amount)
                )
            )
            
        )
    )
    ;;{5.7}  User [A/C]
    ;;get keys with (URH_AS-Keys son)
    (defun AU_SFTs (kis:[string])
        (with-capability (AHU)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                )
                (map
                    (lambda
                        (ki:string)
                        (let
                            (
                                (str-lst:[string] (ref-U|LST::UC_SplitString BAR ki))
                                (l:integer (length str-lst))
                                (account:string 
                                    (at 0 str-lst))
                                
                                (id:string 
                                    (if (= l 3)
                                        (at 1 str-lst)
                                        (concat [(at 1 str-lst) BAR (at 2 str-lst)])
                                    )
                                )
                                (read-nonce:string
                                    (if (= l 3)
                                        (at 2 str-lst)
                                        (at 3 str-lst)
                                    )
                                )   
                                (nonce:integer (UC_ParseSignedInteger read-nonce))
                            )
                            (update DPSF|T|AccountSupplies ki
                                {"account"  : account
                                ,"id"       : id
                                ,"nonce"    : nonce}
                            )
                        )
                    )
                    kis
                )
            )
        )
    )
    (defun AU_NFTs (kis:[string])
        (with-capability (AHU)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                )
                (map
                    (lambda
                        (ki:string)
                        (let
                            (
                                (str-lst:[string] (ref-U|LST::UC_SplitString BAR ki))
                                (account:string (at 0 str-lst))
                                (id:string  (at 1 str-lst)) 
                                (nonce:integer (UC_ParseSignedInteger (at 2 str-lst)))
                            )
                            (update DPNF|T|AccountSupplies ki
                                {"account"  : account
                                ,"id"       : id
                                ,"nonce"    : nonce}
                            )
                        )
                    )
                    kis
                )
            )
        )
    )
    (defun AU_Accounts (keyz:[string] son:bool)
        @doc "Get <keyz> with <(keys (if son DPSF|T|Account DPNF|T|Account))>, or update one a time"
        (with-capability (AHU)
            (map
                (lambda
                    (idx:integer)
                    (AU_Account (at idx keyz) son)
                )
                (enumerate 0 (- (length keyz) 1))
            )
        )
    )
    (defun AU_Account (ky:string son:bool)
        (require-capability (SECURE))
        (update (if son DPSF|T|Account DPNF|T|Account) ky
            {"id"       : (drop -163 ky)
            ,"account"  : (take -162 ky)}
        )
    )
    (defun AU_Properties (ids:[string] son:bool)
        @doc "Get <ids> with <(keys (if son DPSF|T|Properties DPNF|T|Properties))>, or update one a time"
        (with-capability (AHU)
            (map
                (lambda
                    (idx:integer)
                    (AU_Property (at idx ids) son)
                )
                (enumerate 0 (- (length ids) 1))
            )
        )
    )
    (defun AU_Property (id:string son:bool)
        (require-capability (SECURE))
        (update (if son DPSF|T|Properties DPNF|T|Properties) id
            {"id"       : id}
        )
    )
    (defun C_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string entity-id:string son:bool logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        @doc "ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is collectable \
            \ ownership -- DPDC|C>UPDATE-BRD calls CAP_Owner, which enforces on the DERIVED \
            \ (UR_OwnerKonto entity-id son) and names no actor: HANDOFF 4g. \
            \ UEV_ExecutorIsOwnerKonto supplies the missing half and the ownership enforce is \
            \ KEPT, not replaced."
        (P|UEV_IMC)
        (UEV_ExecutorIsOwnerKonto executor entity-id son)
        (let
            (
                (ref-BRD:module{BrandingV3} BRD)
                (owner:string (UR_OwnerKonto entity-id son))
                (multiplier:decimal (if son 4.0 5.0))
            )
            (with-capability (DPDC|C>UPDATE-BRD entity-id son)
                (ref-BRD::XE_UpdatePendingBranding entity-id logo description website social)
                (URCi_UpdatePendingBranding entity-id son)
            )
        )
    )
    (defun C_UpgradeBranding (patron:string executor:string entity-id:string son:bool months:integer)
        @doc "ATTRIBUTION: as C_UpdatePendingBranding -- CAP_Owner enforces on the DERIVED \
            \ (UR_OwnerKonto entity-id son), so the actor is supplied by \
            \ UEV_ExecutorIsOwnerKonto. (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsOwnerKonto executor entity-id son)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-BRD:module{BrandingV3} BRD)
                (owner:string (UR_OwnerKonto entity-id son))
                (stoa-payment:decimal
                    (with-capability (DPDC|C>UPGRADE-BRD entity-id son)
                        (ref-BRD::XE_UpgradeBranding entity-id owner months)
                    )
                )
            )
            (ref-IGNIS::XB_CollectStoaWithTrigger patron stoa-payment false)
        )
    )

)



;;DPSF





;;DPNF

;; --- tables for 02_DPDC.pact (12 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table DPSF|T|Properties)
;; (create-table DPSF|T|Nonces)
;; (create-table DPSF|T|VerumRoles)
;; (create-table DPSF|T|Account)
;; (create-table DPSF|T|AccountSupplies)
;; (create-table DPNF|T|Properties)
;; (create-table DPNF|T|Nonces)
;; (create-table DPNF|T|VerumRoles)
;; (create-table DPNF|T|Account)
;; (create-table DPNF|T|AccountSupplies)

