(module coin GOVERNANCE
    @doc "COIN-V1 -- the StoaChain Coin Contract. \
        \ \
        \ Forked from the latest original coin contract on Kadena Chain. \
        \ \
        \ WHY IT IS CALLED V1 HERE AND NOT V7. Owner ruling, 2026-12-12: this round is the \
        \ first SETTLED shape of the contract, and the name records that rather than a \
        \ deploy count. Everything before it was StoaChain finding out what the contract \
        \ had to be -- the UrStoa vault's last-claimant sweep retired, the zombie-rewards \
        \ field added, the coinbase Unity mint wired. Those are not revisions of a design; \
        \ they are the design arriving. \
        \ \
        \ NO `bless` IN THIS VERSION, DELIBERATELY. A module upgrade changes its hash, and a \
        \ cross-chain yield's provenance is bound to the hash that minted it -- so an \
        \ upgrade performed while a transfer is mid-flight makes that transfer permanently \
        \ unresumable, with no rollback. Safe to omit HERE only because nothing is in \
        \ flight: native STOA is mined by one operator and is not in public circulation. \
        \ \
        \ FROM V2 ONWARD IT IS NOT OPTIONAL. A `coin-v2` must `(bless)` v1's hash, v3 must \
        \ bless v2 AND v1, and so on CUMULATIVELY -- a defpact has no expiry, so a yield \
        \ sits unredeemed for as long as nobody continues it. Kadena's own `coin-v5` does \
        \ exactly this, blessing v2, v3 and v4 by name. See `Deploy/PureV69/DEPLOY.md`."
    ;;
    (implements stoa-ns.fungible-v1)                ;;former <fungible-v2>, starting on StoaChain as v1
    (implements stoa-ns.fungible-xchain-v1)         ;;former <fungible-xchain-v1>
    (implements stoa-ns.stoic-fungible-v1)          ;;Incorporates <fungible-v1> and <fungible-xchain-v1> with extra functionality
    (implements stoa-ns.stoic-bulk-fungible-v2)     ;;Bulk transfer extension (v2: hybrid bulk transmit)
    (implements stoa-ns.ur-stoic-fungible-v1)       ;;Incorporates UrStoa and UrStoaVault Functionality
    ;;ADDED 2026-12-09. One function, `UR_ValidChainIds`, so another module can read the chain
    ;;set at RUN TIME through a modref instead of inlining a copy of `VALID_CHAIN_IDS`.
    ;;`UNITY.URC_Emissions` referenced that `defconst` directly and therefore held a FROZEN copy
    ;;of the chain count -- measured, not assumed: a cross-module constant is resolved at the
    ;;CALLER's deploy and its value inlined. Stale, it makes the braid mint MORE than the block
    ;;emission. See `0_Stoa/unity/0_Interfaces/06_StoaChainIdsV1.pact`.
    ;;
    ;;THIS INTERFACE MUST BE DEPLOYED BEFORE THIS MODULE. An `implements` of a missing interface
    ;;is fatal at LOAD, so the sandbox loads it in phase 02 with `coin`'s other interfaces, and
    ;;the deploy round sends it ahead of `coin`.
    (implements stoa-ns.StoaChainIdsV1)             ;;The chain set, as a run-time readable type
    ;;
    ;;<========>
    ;;GOVERNANCE
    ;;{G1}
    (defconst STOA|MasterOne                        "stoa-ns.stoa_master_one")
    (defconst STOA|MasterTwo                        "stoa-ns.stoa_master_two")
    (defconst STOA|MasterThree                      "stoa-ns.stoa_master_three")
    (defconst STOA|MasterFour                       "stoa-ns.stoa_master_four")
    (defconst STOA|MasterFive                       "stoa-ns.stoa_master_five")
    (defconst STOA|MasterSix                        "stoa-ns.stoa_master_six")
    (defconst STOA|MasterSeven                      "stoa-ns.stoa_master_seven")
    ;;{G2}
    (defcap GOVERNANCE ()
        @doc "<ORIGINAL>"                           (compose-capability (GOV|STOA_MASTERS))
    )
    (defcap GOV|STOA_MASTERS ()
        @event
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
    ;;{G3}
    ;;
    ;;
    ;;<======================>
    ;;SCHEMAS-TABLES-CONSTANTS
    ;;{1}
    (defschema coin-schema
        @doc "<ORIGINAL> \
            \ The STOA contract token schema"
        balance:decimal
        guard:guard
    )
    (defschema crosschain-schema
        @doc "<ORIGINAL> \
            \ Schema for yielded value in cross-chain transfers"
        receiver:string
        receiver-guard:guard
        amount:decimal
        source-chain:string
    )
    ;;{2}
    (deftable coin-table:{coin-schema})             ;;<ORIGINAL>
    (deftable LocalSupply:{stoa-ns.stoic-fungible-v1.LocalSupplySchema})
    ;;{3}
    (defconst COIN_CHARSET                          CHARSET_LATIN1
        "<ORIGINAL> - The default coin contract character set"
    )
    (defconst MINIMUM_PRECISION                     12
        "<ORIGINAL> - Minimum allowed precision for coin transactions"
    )
    (defconst MINIMUM_ACCOUNT_LENGTH                3
        "<ORIGINAL> - Minimum account length admissible for coin accounts"
    )
    (defconst MAXIMUM_ACCOUNT_LENGTH                256
        "<ORIGINAL> - Maximum account name length admissible for coin accounts"    
    )
    (defconst VALID_CHAIN_IDS                       (map (int-to-str 10) (enumerate 0 9))
        "<ORIGINAL> - List of all valid Chainweb chain ids (10 Chains for STOA)"
    )
    (defconst CSK                                   (CoinSupplyKey))
    (defconst STOA_PREC                             MINIMUM_PRECISION)
    ;;
    (defconst GENESIS-SUPPLY                        16000000.0)
    (defconst GENESIS-TIME                          (time "2026-02-23T18:00:00Z"))
    (defconst BPD                                   2880)
    ;;
    (defconst GENESIS-MIN-GAS-PRICE                 10000)          ; 10,000 ANU
    (defconst MAX-GAS-PRICE                         1000000)        ; 1,000,000 ANU
    (defconst GAS-PRICE-INTERVAL                    10800.0)        ; 3 hours in seconds
    (defconst MAX_BULK_BATCH                        5000
        "Maximum recipients per bulk transfer call"
    )
    ;;
    (defun precision:integer ()
        @doc "<ORIGINAL> - Returns the Minimum Precision"
        MINIMUM_PRECISION
    )
    (defun CoinSupplyKey ()
        stoa-ns.stoic-fungible-v1.CSK
    )
    ;;
    ;;<==========>
    ;;CAPABILITIES
    ;;{C1}
    (defcap SECURE ()
        true
    )
    (defcap GAS ()
        @doc "<ORIGINAL> - [Magic] Protects GAS buy and redeem"
        true
    )
    (defcap COINBASE ()
        @doc "<ORIGINAL> - [Magic] Protects miner reward"
        true
    )
    (defcap GENESIS ()
        @doc "<ORIGINAL> - [Magic] Protects genesis transactions"
        true
    )
    (defcap REMEDIATE ()
        @doc "<ORIGINAL> - [Magic] Used for remediation transactions"
        true
    )
    (defcap UPDATE-LOCAL-SUPPLY:bool ()
        @doc "Required for Local Supply Update"
        true
    )
    (defcap ROTATE (account:string)
        @doc "<ORIGINAL> - Autonomously managed capability for guard rotation"
        @event
        true
    )
    (defcap TRANSFER_XCHAIN_RECD:bool
        (sender:string receiver:string amount:decimal source-chain:string)
        @event
        true
    )
    (defcap RELEASE_ALLOCATION  (account:string amount:decimal)
        @doc "<ORIGINAL><NOT-NEEDED> - Event for allocation release, can be used for sig scoping."
        @event true
    )
    ;;{C2}
    (defcap DEBIT (sender:string)
        @doc "<ORIGINAL> - Capability for managing debiting operations"
        (enforce-guard (UR_Guard sender))
        (enforce (!= sender "") "valid sender")
    )
    (defcap CREDIT (receiver:string)
        @doc "<ORIGINAL> - Capability for managing crediting operations"
        (enforce (!= receiver "") "valid receiver")
    )
    ;;{C3}
    ;;{C4}
    (defcap TRANSMIT:bool (sender:string receiver:string amount:decimal)
        @doc "Similar to TRANSFER, but unmanaged"
        @event
        (compose-capability (X_TRANSFER sender receiver amount))
    )
    (defcap TRANSFER:bool (sender:string receiver:string amount:decimal)
        @doc "<ORIGINAL> - TRANSFER Capability"
        @managed amount TRANSFER-mgr
        (compose-capability (X_TRANSFER sender receiver amount))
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
    (defcap X_TRANSFER:bool (sender:string receiver:string amount:decimal)
        (UEV_Account sender)
        (UEV_Account receiver)
        (UEV_SenderWithReceiver sender receiver)
        (UEV_Amount amount "Transfer requires a positive amount")
        (UEV_CoinPrecision amount)
        (compose-capability (DEBIT sender))
        (compose-capability (CREDIT receiver))
    )
    (defcap TRANSFER_XCHAIN:bool (sender:string receiver:string amount:decimal target-chain:string)
        @doc "<ORIGINAL> - TRANSFER_XCHAIN Capability"
        @managed amount TRANSFER_XCHAIN-mgr
        (UEV_Account sender)
        (UEV_Account receiver)
        (UEV_Amount amount "Transfer-Across requires a positive amount")
        (UEV_CoinPrecision amount)
        (UEV_AcrossChainID target-chain)
        (compose-capability (DEBIT sender))
        (compose-capability (UPDATE-LOCAL-SUPPLY))
    )
    (defun TRANSFER_XCHAIN-mgr:decimal (managed:decimal requested:decimal)
        (enforce 
            (>= managed requested)
            (format "STOA TRANSFER_XCHAIN exceeded for balance {}" [managed])
        )
        0.0
    )
    (defcap TRANSMIT_BULK:bool (sender:string total:decimal)
        @doc "Unmanaged bulk transfer capability"
        @event
        (UEV_Account sender)
        (UEV_Amount total "Bulk total must be positive")
        (compose-capability (DEBIT sender))
    )
    (defcap TRANSFER_BULK:bool (sender:string total:decimal)
        @doc "Managed capability authorizing aggregate bulk spend from <sender>"
        @managed total TRANSFER_BULK-mgr
        (UEV_Account sender)
        (UEV_Amount total "Bulk total must be positive")
        (compose-capability (DEBIT sender))
    )
    (defun TRANSFER_BULK-mgr:decimal (managed:decimal requested:decimal)
        (enforce
            (<= requested managed)
            (format "bulk total {} exceeds authorized {}" [requested managed])
        )
        (- managed requested)
    )
    (defcap BULK|X>SPEND:bool ()
        @doc "Write gate for bulk coin-table updates; composed only from BULK_TRANSFER_DETAIL"
        true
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
    ;;
    ;;<=======>
    ;;FUNCTIONS
    (defun UC_CheckReserved:string (account:string)
        (check-reserved account)
    )
    ;;
    (defun check-reserved:string (account:string)
        @doc "<ORIGINAL> - Checks <account> for reserved name and returns type if found or empty string. \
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
    ;;
    (defun UC_YearZeroBlocks ()
        @doc "Computes how many blocks Year 0 has on all chains"
        (let
            (
                (genesis-time:time GENESIS-TIME)
                (year (format-time "%Y" genesis-time))
                (year-end (parse-time "%Y-%m-%d %H:%M:%S" (format "{}-12-31 23:59:59" [year])))
                (seconds-remaining 
                    ;;Seconds remaining untill year end
                    (diff-time year-end genesis-time)
                )
                (blocks:integer (floor (/ seconds-remaining 30.0)))
                (chains:integer (length VALID_CHAIN_IDS))
            )
            (*
                chains
                (if (>= seconds-remaining 0.0)
                    blocks
                    0
                )
            )
        )
    )
    (defun UC_YearDays:integer (year:integer)
        @doc "Computes the number of days in a given year, using the Gregorian Formula"
        (let
            (
                (div4 (= (mod year 4) 0))
                (div100 (= (mod year 100) 0))
                (div400 (= (mod year 400) 0))
                (iz-leap-year:bool
                    (and 
                        div4
                        (or (not div100) div400)
                    )
                )
            )
            (if iz-leap-year 366 365)
        )
    )
    (defun UC_YearEmission:decimal (stoa-year:integer)
        ;;Yearly Emission follows the formula 
        ;;(Ceiling-Supply[at year start])/(Speed);;
        ;;
        ;;Starting Parameters:
        ;;GENESIS-SUPPLY    =  16 000 000,0 STOA
        ;;GENESIS-CEILING   = 500 000 000,0 STOA (+ mil each year)
        ;;SPEED             = 100 (+ 1 each year)
        ;;
        ;;Year 0 Supply = (500 000 000,0 - 16 000 000,000000000000)/100 = 4 840 000,0
        ;;Year 1 Supply = (501 000 000,0 - 20 840 000,000000000000)/101 = 4 754 059,405940594059
        ;;Year 2 Supply = (502 000 000,0 - 25 594 059,405940594059)/102 = 4 670 646.476412347117
        ;;...
        ;;...
        ;;The Linear Formula for this Recurrent formula is
        ;;
        ;;Year (t) Supply = (500.000 * t * t + 99.500.000 * t + 47.916.000.000) / ((t + 99) * (t + 100))
        @doc "Computes the yearly emission using a linear formula based on <stoa-year> \
        \ <stoa-year> is the year number of the Stoa Blockchain. \
        \ The starting year, which is an incomplete year, is considered Year 0"
        (let
            (
                (t:decimal (dec stoa-year))
            )
            (floor
                (/
                    (fold (+) 0.0
                        [
                            (fold (*) 1.0 [500000.0 t t])
                            (* 99500000.0 t)
                            47916000000.0
                        ]
                    )
                    (*
                        (+ t 99.0)
                        (+ t 100.0)
                    )
                )
                STOA_PREC
            )
        )
    )
    (defun UC_GetYear:integer (input:time)
        (str-to-int (format-time "%Y" input))
    )
    (defun UC_MinimumGasPriceANU:integer ()
        @doc "Returns the current minimum gas price in ANU (smallest STOA unit). \
            \ Starts at 10,000 ANU at genesis, increases by 1 ANU every 3 hours, \
            \ caps at 400,000 ANU."
        (let* 
            (
                (current-time:time (at "block-time" (chain-data)))
                (seconds-elapsed:decimal (diff-time current-time GENESIS-TIME))
                (intervals:integer (floor (/ seconds-elapsed GAS-PRICE-INTERVAL)))
                (raw-price:integer (+ GENESIS-MIN-GAS-PRICE intervals))
            )
            (if (> raw-price MAX-GAS-PRICE) 
                MAX-GAS-PRICE 
                raw-price
            )
        )
    )
    (defun UC_MinimumGasPriceSTOA:decimal ()
        @doc "Returns the current minimum gas price in STOA"
        (/ (dec (UC_MinimumGasPriceANU)) 1000000000000.0)
    )
    ;;{F0}  [UR]
    (defun UR_ValidChainIds:[string] ()
        @doc "Every chain id this network has. `VALID_CHAIN_IDS`, reachable through a MODREF. \
            \ \
            \ IT EXISTS SO A CALLER DOES NOT HAVE TO INLINE THE CONSTANT. A cross-module \
            \ reference to a `defconst` is resolved at the CALLER's deploy and the VALUE is \
            \ copied into its dependency closure -- measured with a two-module experiment, \
            \ where a callee's constant grown from 2 entries to 4 left the untouched caller \
            \ still returning 2. `UNITY.URC_Emissions` divides the block emission by this \
            \ list's length, so a frozen copy there means the braid mints MORE than the block \
            \ emission if the fleet ever grows: miners overpaid, the Vesta Vault underpaid, \
            \ silently, every block. \
            \ \
            \ A MODREF CALL DISPATCHES AT CALL TIME, which is what makes reading through this \
            \ genuinely live -- the caller gets whatever `coin` is current, with no redeploy. \
            \ \
            \ RETURNS THE LIST, NOT THE COUNT, because its two callers need different things \
            \ of it: `(length ...)` for the split and `(contains ...)` for the cross-chain \
            \ guard. Returning a count would push the second one back onto a direct reference."
        VALID_CHAIN_IDS
    )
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
    ;;
    (defun get-balance:decimal (account:string)
        @doc "<ORIGINAL> - Gets the balance of a Stoa Account"
        (with-read coin-table account
            { "balance" := balance }
            balance
        )
    )
    (defun details:object{stoa-ns.fungible-v1.account-details} (account:string)
        @doc "<ORIGINAL> - Gets full details of a Stoa Account"
        (with-read coin-table account
            {"balance"  := bal
            ,"guard"    := g}
            (UDC_AccountDetails account bal g)
        )
    )
    ;;{F1}  [URC]
    (defun URC_Emissions:[decimal] ()
        @doc "Computes the current Block Emission \
        \ Ouputs two values: \
        \ [<block-emission> <urv-emission>] \
        \ <block-emission> = how much each block on each chain gets = 90% split to all chains \
        \ <urv-emission> = how much the UrstoaVault gets = 10% from all chains"   
        (let
            (
                (chains:integer (length VALID_CHAIN_IDS))
                (stoa-year:integer (URC_GetStoaYear))
                (current-year:integer (UC_GetYear (at "block-time" (chain-data))))
                (yearly-stoa-supply:decimal (URC_YearEmission))
                (yearly-days:integer (UC_YearDays current-year))
                (yearly-blocks:integer (* yearly-days BPD))
                (yearly-blocks-total:integer 
                    (if (!= stoa-year 0)
                        (* chains yearly-blocks)    
                        (UC_YearZeroBlocks)
                    )
                )
                (total-block-emission:decimal
                    (floor (/ yearly-stoa-supply (dec yearly-blocks-total)) STOA_PREC)
                )
                (block-emission:decimal (floor (* 0.9 total-block-emission) STOA_PREC))
                (remaining-block-emission:decimal (- total-block-emission block-emission))
                (urv-emission:decimal (* (dec chains) remaining-block-emission))
            )
            [block-emission urv-emission]
        )
    )
    (defun URC_YearEmission:decimal ()
        (UC_YearEmission (URC_GetStoaYear))
    )
    (defun URC_GetStoaYear:integer ()
        (let
            (
                (genesis-year:integer (UC_GetYear GENESIS-TIME))
                (current-year:integer (UC_GetYear (at "block-time" (chain-data))))
                (stoa-year:integer (- current-year genesis-year))
            )
            stoa-year
        )
    )
    ;;{F2}  [UEV]
    (defun UEV_Account (account:string)
        (validate-account account)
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
                (format "The amount of {} is to great to debit from Account {}" [amount account])
            )
        )
    )
    (defun UEV_AcrossChainID (across-chain-id:string)
        (enforce (!= "" across-chain-id) "Empty target-chain!")
        (enforce (!= (at "chain-id" (chain-data)) across-chain-id) "Cannot run cross-chain transfers to the same chain")
        (enforce (contains across-chain-id VALID_CHAIN_IDS) "Target Chain is not a valid chainweb chain id")
    )
    (defun UEV_Reserved:bool (account:string guard:guard)
        (enforce-reserved account guard)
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
        (map (validate-account) receivers)
        true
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
    ;;
    (defun validate-account (account:string)
        @doc "<ORIGINAL> \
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
    (defun enforce-unit:bool (amount:decimal)
        @doc "<ORIGINAL> - Enforce minimum precision allowed for coin transactions"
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
    (defun enforce-reserved:bool (account:string guard:guard)
        @doc "<ORIGINAL> - Enforce reserved account name protocols"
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
    ;;{F3}  [UDC]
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
        (a:string b:guard c:decimal d:string)
        {"receiver"         : a
        ,"receiver-guard"   : b
        ,"amount"           : c
        ,"source-chain"     : d}
    )
    ;;{F4}  [CAP]
    (defun gas-only ()
        @doc "<ORIGINAL> - Predicate for gas-only user guards."
        (require-capability (GAS))
    )
    (defun gas-guard (guard:guard)
        @doc "<ORIGINAL> - Predicate for gas + single key user guards"
        (enforce-one
            "Enforces either the presence of a GAS-Capability or Guard Keyset"
            [
                (gas-only)
                (enforce-guard guard)
            ]
        )
    )
    (defun CAP_Account (account:string)
        (enforce-guard (UR_Guard account))
    )
    ;;
    ;;{F5}  [A]
    (defun A_InitialiseStoaChain (foundation:string foundation-guard:guard)
        @doc "Initialises StoaChain on Chain0"
        ;;1]Only on ChainId 0
        (UEV_ChainZero)
        (with-capability (GOVERNANCE)
            ;;2]Create Foundation Account for STOA and URSTOA
            (C_CreateAccount foundation foundation-guard)
            (C_UR|CreateAccount foundation foundation-guard)
            ;;3]Mint Genesis STOA and URSTOA
            (XM_InitialMint foundation foundation-guard)
            (XM_UR|InitialMint foundation foundation-guard)
            ;;4]Initialise URSTOA-Vault
            (XM_InitialiseUrStoaVault foundation)
        )
    )
    ;;{F6}  [C]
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
    (defun C_Transmit:string (sender:string receiver:string amount:decimal)
        (with-capability (TRANSMIT sender receiver amount)
            (debit sender amount)
            (credit receiver (UR_Guard receiver) amount)
        )
    )
    (defun C_TransmitAnew:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        (with-capability (TRANSMIT sender receiver amount)
            (debit sender amount)
            (credit receiver receiver-guard amount)
        )
    )
    (defun C_BulkTransfer:string (sender:string receivers:[string] amounts:[decimal])
        @doc "Bulk transfer to existing accounts on this chain"
        (with-capability (BULK_TRANSFER_DETAIL sender receivers amounts)
            (let
                (
                    (total:decimal (UR_BulkTotal amounts))
                    (count:integer (length receivers))
                )
                (with-capability (TRANSFER_BULK sender total)
                    (X_BulkSpend sender total receivers amounts [] false)
                )
                (format "BulkTransfer: {} recipients, total {}" [count total])
            )
        )
    )
    (defun C_BulkTransferAnew:string
        (sender:string receivers:[string] receiver-guards:[guard] amounts:[decimal])
        @doc "Bulk transfer with account creation when recipients are absent"
        (with-capability (BULK_TRANSFER_DETAIL_ANEW sender receivers receiver-guards amounts)
            (let
                (
                    (total:decimal (UR_BulkTotal amounts))
                    (count:integer (length receivers))
                )
                (with-capability (TRANSFER_BULK sender total)
                    (X_BulkSpend sender total receivers amounts receiver-guards true)
                )
                (format "BulkTransferAnew: {} recipients, total {}" [count total])
            )
        )
    )
    (defun C_BulkTransmit:string (sender:string receivers:[string] amounts:[decimal])
        @doc "Unmanaged bulk transfer to existing accounts"
        (with-capability (BULK_TRANSFER_DETAIL sender receivers amounts)
            (let
                (
                    (total:decimal (UR_BulkTotal amounts))
                    (count:integer (length receivers))
                )
                (with-capability (TRANSMIT_BULK sender total)
                    (X_BulkSpend sender total receivers amounts [] false)
                )
                (format "BulkTransmit: {} recipients, total {}" [count total])
            )
        )
    )
    (defun C_BulkTransmitAnew:string
        (sender:string receivers:[string] receiver-guards:[guard] amounts:[decimal])
        @doc "Unmanaged bulk transfer with account creation when recipients are absent"
        (with-capability (BULK_TRANSFER_DETAIL_ANEW sender receivers receiver-guards amounts)
            (let
                (
                    (total:decimal (UR_BulkTotal amounts))
                    (count:integer (length receivers))
                )
                (with-capability (TRANSMIT_BULK sender total)
                    (X_BulkSpend sender total receivers amounts receiver-guards true)
                )
                (format "BulkTransmitAnew: {} recipients, total {}" [count total])
            )
        )
    )
    (defun C_HybridBulkTransmit:string
        (sender:string receivers:[[string]] receiver-guards:[guard] amounts:[[decimal]])
        @doc "Unmanaged bulk transmit: [[existing]][[anew]] receivers, guards for anew partition only"
        (with-capability (BULK_TRANSFER_DETAIL_HYBRID sender receivers receiver-guards amounts)
            (let
                (
                    (existing-rcv:[string] (at 0 receivers))
                    (anew-rcv:[string] (at 1 receivers))
                    (total:decimal (UR_BulkHybridTotal amounts))
                    (count:integer (+ (length existing-rcv) (length anew-rcv)))
                )
                (with-capability (TRANSMIT_BULK sender total)
                    (X_BulkSpendHybrid sender total receivers amounts receiver-guards)
                )
                (format "HybridBulkTransmit: {} recipients, total {}" [count total])
            )
        )
    )
    ;;
    (defun create-account:string (account:string guard:guard)
        @doc "<ORIGINAL> - <C_CreateAccount>: Creates a new Stoa Account"
        (UEV_Account account)
        (UEV_Reserved account guard)
        (insert coin-table account
            (UDC_AccountData 0.0 guard)
        )
    )
    (defun rotate:string (account:string new-guard:guard)
        @doc "<ORIGINAL> - <C_RotateAccount>: Rotates the guard of an existing Stoa Account"
        (with-capability (ROTATE account)
            (UEV_Rotate account new-guard)
            (update coin-table account
                { "guard" : new-guard }
            )
        )
    )
    (defun transfer:string (sender:string receiver:string amount:decimal)
        @doc "<ORIGINAL> - <C_Transfer>: Transfers <amount> from <sender> to <receiver>"
        (with-capability (TRANSFER sender receiver amount)
            (debit sender amount)
            (credit receiver (UR_Guard receiver) amount)
        )
    )
    (defun transfer-create:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        @doc "<ORIGINAL> - <C_TransferAnew>: Transfers <amount> from <sender> to <receiver> \
            \ when <receiver> doesnt exist; It is being created with the <receiver-guard>"
        (with-capability (TRANSFER sender receiver amount)
            (debit sender amount)
            (credit receiver receiver-guard amount)
        )
    )
    (defpact transfer-crosschain:string 
        (sender:string receiver:string receiver-guard:guard target-chain:string amount:decimal)
        (step
            (with-capability (TRANSFER_XCHAIN sender receiver amount target-chain)
                (emit-event (TRANSFER sender "" amount))
                (debit sender amount)
                (X_UpdateLocalSupply amount false)
                (yield
                    (UDC_AcrossData receiver receiver-guard amount (at "chain-id" (chain-data)))
                    target-chain
                )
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
                    (credit receiver receiver-guard amount)
                )
                (with-capability (UPDATE-LOCAL-SUPPLY)
                    (X_UpdateLocalSupply amount true)
                )
            )
        )
    )
    ;;{F7}  [X]
    ;;
    (defun XM_InitialMint:string (account:string guard:guard)
        @doc "Genesis-only mint for GENESIS STOA supply - unlocked immediately to foundation account"
        (require-capability (GENESIS))
        (UEV_Account account)
        (let
            (
                (amount:decimal GENESIS-SUPPLY)
            )
            (UEV_CoinPrecision amount)
            (emit-event (TRANSFER "" account amount))
            (with-capability (CREDIT account)
                (credit account guard amount)
            )
            (with-capability (UPDATE-LOCAL-SUPPLY)
                (X_UpdateLocalSupply amount true)
            )
            (format "{} STOA succesfully minted to {} as Genesis Supply" [amount account])
        )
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
            (write LocalSupply CSK
                {"local-circulating" : updated-supply}
            )
        )
    )
    ;;
    (defun debit:string (account:string amount:decimal)
        @doc "<ORIGINAL> - Debits <amount> from <account> balance"
        (UEV_Account account)
        (UEV_Amount amount "Debit Amount must be positive")
        (UEV_CoinPrecision amount)
        (UEV_SufficientBalance account amount)
        (require-capability (DEBIT account))
        (with-read coin-table account
            {"balance" := balance}
            (update coin-table account
                {"balance" : (- balance amount)}
            )
        )
    )
    (defun credit:string (account:string guard:guard amount:decimal)
        @doc "<ORIGINAL> - Credits <amount> to <account> balance"
        (UEV_Account account)
        (UEV_Amount amount "Credit Amount must be positive")
        (UEV_CoinPrecision amount)
        (enforce-one
            "Valid credit guard was not found"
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
                (write coin-table account
                    (UDC_AccountData (if is-new amount (+ balance amount)) retg)
                )
            )
        )
    )
    (defun X_BulkCreditExisting (receivers:[string] amounts:[decimal])
        @doc "Bulk credit each existing receiver (BULK|X>SPEND gated)"
        (require-capability (BULK|X>SPEND))
        (zip
            (lambda (receiver:string amount:decimal)
                (credit receiver (UR_Guard receiver) amount)
            )
            receivers
            amounts
        )
    )
    (defun X_BulkCreditAnew
        (receivers:[string] receiver-guards:[guard] amounts:[decimal])
        @doc "Bulk credit each receiver with supplied guard (BULK|X>SPEND gated)"
        (require-capability (BULK|X>SPEND))
        (fold
            (lambda (_:bool idx:integer)
                (let
                    (
                        (receiver:string (at idx receivers))
                        (receiver-guard:guard (at idx receiver-guards))
                        (amount:decimal (at idx amounts))
                    )
                    (credit receiver receiver-guard amount)
                )
                true
            )
            true
            (enumerate 0 (- (length receivers) 1))
        )
    )
    (defun X_BulkSpendHybrid
        (
            sender:string
            total:decimal
            receivers:[[string]]
            amounts:[[decimal]]
            receiver-guards:[guard]
        )
        @doc "Bulk debit + partitioned hybrid line credits"
        (debit sender total)
        (X_BulkCreditExisting (at 0 receivers) (at 0 amounts))
        (X_BulkCreditAnew (at 1 receivers) receiver-guards (at 1 amounts))
    )
    (defun X_BulkSpend
        ( 
            sender:string
            total:decimal
            receivers:[string]
            amounts:[decimal]
            receiver-guards:[guard]
            iz-anew:bool
        )
        @doc "Bulk debit + line credits; writes gated by debit and X_BulkCredit* callees"
        (debit sender total)
        (if iz-anew
            (X_BulkCreditAnew receivers receiver-guards amounts)
            (X_BulkCreditExisting receivers amounts)
        )
    )
    ;;
    (defpact fund-tx (sender:string miner:string miner-guard:guard total:decimal)
        @doc "<ORIGINAL> - [MAGIC] Funds a transaction in two steps, \
            \ with the actual transaction transpiring in the middle \
            \ \ 
            \ 1] A buying phase, debiting the sender for total gas and fee, yielding TX_MAX_CHARGE \
            \ 2] A settlement phase, resuming TX_MAX_CHARGE, \
            \    and allocating to the coinbase account for used gas and fee \
            \    and sender account for balance (unused gas, if any)"
        (step (buy-gas sender total))
        (step (redeem-gas miner miner-guard sender total))
    )
    (defun buy-gas:string (sender:string total:decimal)
        @doc "<ORIGINAL> - [MAGIC] Describes the main [gas-buy] operation \
            \ At this point Miner has been chosen from the pool, and will be validated \
            \ <sender> of the transaction has specified a Gas limit (max gas) for the tx, \
            \ with the price being the spot price of gas at that time \
            \ The [gas-buy] will be executed prior to executing <sender> code"
        (require-capability (GAS))
        (UEV_Amount total "Gas Supply must be positive")
        (UEV_Account sender)
        (UEV_CoinPrecision total)
        (with-capability (DEBIT sender)
            (debit sender total)
        )
    )
    (defun redeem-gas:string (miner:string miner-guard:guard sender:string total:decimal)
        @doc "<ORIGINAL> - [MAGIC] Describes the main [gas-redeem] operation \
            \ At this point, the <sender> tx has been executed, \
            \ and the gas that was charged has been calculated. \
            \ <miner> will be credited the gas cost, \
            \ and <sender> will receive the remainder up to the limit"
        (require-capability (GAS))
        (UEV_Account sender)
        (UEV_Account miner)
        (UEV_CoinPrecision total)
        (let
            (
                (fee (read-decimal "fee"))
                (refund (- total fee))
            )
            (UEV_CoinPrecision fee)
            (UEV_MngAmount fee "Fee must be a non-negative quantity")
            (UEV_MngAmount refund "Refund must be a non-negative quantity")
            (emit-event (TRANSFER sender miner fee))
            (with-capability (CREDIT sender)
                ;; Update Directly instead of credit
                (if (> refund 0.0)
                    (update coin-table sender
                        {"balance" : (+ (UR_Balance sender) refund)}
                    )
                    "noop"
                )
            )
            (with-capability (CREDIT miner)
                (if (> fee 0.0)
                    (credit miner miner-guard fee)
                    "noop"
                )
            )
        )
    )
    (defun coinbase:string (account:string account-guard:guard amount:decimal)
        @doc "<ORIGINAL> - [MAGIC] Internal Function for the creation of coins \
            \ Cannot be used outside of <coin> contract \
            \ <amount> is discarded, and proper amount are computed within. \
            \ <amount is kept for csv read compatibility> \
            \ \
            \ Mints 90% of emissions split on every chain \
            \ Mints and injects 10% of emissions on Chain 0 in the UrStoa Vault \
            \ \ 
            \ The proper amounts are computed via <URC_Emissions>"
        (require-capability (COINBASE))
        (UEV_Account account)
        (let
            (
                (chain-id:string (at "chain-id" (chain-data)))
                (emissions:[decimal] (URC_Emissions))
                (block-emission:decimal (at 0 emissions))
                (urv-emission:decimal (at 1 emissions))
            )
            (if (= chain-id "0")
                ;;Chain 0, mint <block-emission> (90% of emission) and <urv-emission> to miner <account>
                ;;Inject <urv-emission> from Miner to UrstoaVault
                (let
                    (
                        (whole:decimal (+ block-emission urv-emission))
                    )
                    ;;1]Update Local Supply with the generated amount
                    (with-capability (UPDATE-LOCAL-SUPPLY)
                        (X_UpdateLocalSupply whole true)
                    )
                    ;;2]Mint the <whole> amount to miner <account>
                    (with-capability (CREDIT account)
                        (credit account account-guard whole)
                    )
                    ;;3]Miner <account> injects <urv-emission> to UrStoaVault
                    (C_URV|CoinbaseInject account urv-emission)
                    ;;4]Return the proper output string
                    (format
                        "Miner {} succesfully mined {} STOA, and injected an additional {} STOA to the UrStoa Vault"
                        [account block-emission urv-emission]
                    )
                )
                ;;Chain non-0, mint <block-emission> (90% of emission) to miner <account>
                (do
                    ;;1]Update Local Supply with the generated amount
                    (with-capability (UPDATE-LOCAL-SUPPLY)
                        (X_UpdateLocalSupply block-emission true)
                    )
                    ;;2]Miner <account> gets its <block-emission>
                    (with-capability (CREDIT account)
                        (credit account account-guard block-emission)
                    )
                    ;;4]Return the proper output string
                    (format
                        "Miner {} succesfully mined {} STOA on Chain {}"
                        [account block-emission chain-id]
                    )
                )
            )
        )
    )
    (defun remediate:string (account:string amount:decimal)
        @doc "<ORIGINAL> - [MAGIC] Allows for remediation transactions \
            \ Protected by the [REMEDIATE] capability \
            \ <remediate> decreases balance of <account> by <amount>"
        (require-capability (REMEDIATE))
        (let
            (
                (account-balance:decimal (UR_Balance account))
                (remediated-balance:decimal (- account-balance amount))
            )
            (UEV_Account account)
            (UEV_Amount amount "Remediation amount must be positive")
            (UEV_CoinPrecision amount)
            (UEV_SufficientBalance account amount)
            (emit-event (TRANSFER "" account amount))
            (update coin-table account
                {"balance" : remediated-balance}
            )
            (with-capability (UPDATE-LOCAL-SUPPLY)
                (X_UpdateLocalSupply amount false)
            )
            (format "Remediated {} STOA on Account {}" [amount account])
        )
    )
    ;;
    ;;Appendiges - Coin Allocations. Functions kept for backward Compatibility
    ;;STOA does not use allocation
    (defun create-allocation-account (account:string date:time keyset-ref:string amount:decimal)
        (format "{} does not use coin allocations" ["STOA"])
    )
    (defun release-allocation (account:string)
        (format "{} does not use coin allocations" ["STOA"])
    )
    ;;<======================>
    ;;
    ;;
    ;;  [UR-STOA SubModule]
    ;;<======================>
    (defun UR_UR|StoaDocumentation ()
        @doc "The UR-STOA Token is the means by which 10% of Yang Supply is distributed, \
        \ acting as a perpetual Virtual Miner for STOA Currency. \
        \ Total and Final Supply minted at Genesis, 1.000.000 UR-STOA \
        \ UR-STOA resides only on ChainID 0, can only be used here to earn STOA; \
        \ Since there is no point in using it on other ChainIDs, its usage is restricted on Chain 0 \
        \ \
        \ Distribution is executed by Staking URSTOA in the URSTOA-Vault, using a RPS Mechanic \
        \ Only on ChainID 0"
        true
    )
    ;;SCHEMAS-TABLES-CONSTANTS
    ;;{1}
    ;;{2}
    (deftable UR|StoaTable:{coin-schema})
    (deftable UR|LocalSupply:{stoa-ns.stoic-fungible-v1.LocalSupplySchema})
    ;;{3}
    (defconst URSTOA_PREC               3)
    (defconst URGENESIS-SUPPLY          1000000.0)
    ;;
    ;;<==========>
    ;;CAPABILITIES
    ;;{C1}
    (defcap UR|ROTATE:bool (account:string new-guard:guard)
        @doc "Manages Guard Rotation for UrStoa Accounts"
        @event
        (CAP_UR|Account account)
        (UEV_PureRotate account new-guard)
    )
    ;;{C2}
    (defcap UR|DEBIT (sender:string amount:decimal)
        @doc "Manages debit operations"
        (enforce-guard (UR_UR|Guard sender))
        (enforce (!= sender "") "Invalid Sender")
        (UEV_UR|SufficientBalance sender amount)
    )
    (defcap UR|CREDIT (receiver:string)
        @doc "Manages credit operations"
        (enforce (!= receiver "") "Invalid Receiver")
    )
    ;;{C3}
    ;;{C4}
    (defcap UR|TRANSMIT:bool (sender:string receiver:string amount:decimal)
        @doc "Similar to UR|TRANSFER, but unmanaged"
        @event
        (compose-capability (X_UR|TRANSFER sender receiver amount))
    )
    (defcap UR|TRANSFER:bool (sender:string receiver:string amount:decimal)
        @managed amount UR|TRANSFER-mgr
        (compose-capability (X_UR|TRANSFER sender receiver amount))
    )
    (defun UR|TRANSFER-mgr:decimal (managed:decimal requested:decimal)
        (let
            (
                (newbal:decimal (- managed requested))
            )
            (enforce 
                (>= newbal 0.0)
                (format "URSTOA TRANSFER exceeded for balance {}" [managed])
            )
            newbal
        )
    )
    (defcap X_UR|TRANSFER:bool (sender:string receiver:string amount:decimal)
        (let
            (
                (urv-konto:string URV|KONTO)
            )
            (enforce 
                (!= receiver urv-konto) 
                "UrStoa cannot be transferred to the UrStoaVault, it cannot only be staked into it!"
            )
            (UEV_Account sender)
            (UEV_Account receiver)
            (UEV_SenderWithReceiver sender receiver)
            (UEV_Amount amount "Transfer requires a positive amount")
            (UEV_UR|StoaPrecision amount)
            (compose-capability (UR|DEBIT sender amount))
            (compose-capability (UR|CREDIT receiver))
            (compose-capability (SECURE))
        )
    )
    ;;
    ;;<=======>
    ;;FUNCTIONS
    ;;{F0}  [UR]
    (defun UR_UR|Details:object{stoa-ns.fungible-v1.account-details} (account:string)
        (UEV_ChainZero)
        (with-read UR|StoaTable account
            {"balance"  := bal
            ,"guard"    := g}
            (UDC_AccountDetails account bal g)
        )
    )
    (defun UR_UR|Balance:decimal (account:string)
        (UEV_ChainZero)
        (at "balance" (read UR|StoaTable account ["balance"]))
    )
    (defun UR_UR|Guard:guard (account:string)
        (UEV_ChainZero)
        (at "guard" (read UR|StoaTable account ["guard"]))
    )
    (defun UR_UR|LocalStoaSupply:decimal ()
        (UEV_ChainZero)
        (with-default-read UR|LocalSupply CSK
            {"local-circulating": 0.0}
            {"local-circulating" := supply}
            supply
        )
    )
    ;;{F1}  [URC]
    ;;{F2}  [UEV]
    (defun UEV_UR|SufficientBalance (account:string amount:decimal)
        @doc "Enforces that UrStoa <amount> is sufficient for <account> for debiting operations"
        (let
            (
                (account-balance:decimal (UR_UR|Balance account))
            )
            (enforce 
                (<= amount account-balance)
                (format "The UrStoa amount of {} is to great to debit from Account {}" [amount account])
            )
        )
    )
    (defun UEV_ChainZero ()
        (let
            (
                (chain-id:string (at "chain-id" (chain-data)))
            )
            (enforce (= chain-id "0") "UR-STOA Operations are restricted to ChainId 0")
        )
    )
    (defun UEV_UR|StoaPrecision:bool (amount:decimal)
        @doc "Enforces UrStoa Coin Precision"
        (enforce
            (=
                (floor amount URSTOA_PREC)
                amount
            )
            (format "Amount {} violates UrStoa Precision of {}" [amount STOA_PREC])
        )
    )
    ;;{F3}  [UDC]
    ;;{F4}  [CAP]
    (defun CAP_UR|Account (account:string)
        (enforce-guard (UR_UR|Guard account))
    )
    ;;
    ;;{F5}  [A]
    ;;{F6}  [C]
    (defun C_UR|CreateAccount:string (account:string guard:guard)
        (UEV_ChainZero)
        (UEV_Account account)
        (UEV_Reserved account guard)
        (insert UR|StoaTable account
            (UDC_AccountData 0.0 guard)
        )
    )
    (defun C_UR|RotateAccount:string (account:string new-guard:guard)
        (with-capability (UR|ROTATE account new-guard)
            (update UR|StoaTable account
                {"guard" : new-guard}
            )
        )
    )
    (defun C_UR|Transfer:string (sender:string receiver:string amount:decimal)
        (with-capability (UR|TRANSFER sender receiver amount)
            (X_UR|Transfer sender receiver (UR_UR|Guard receiver) amount)
        )
    )
    (defun C_UR|TransferAnew:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        (with-capability (UR|TRANSFER sender receiver amount)
            (X_UR|Transfer sender receiver receiver-guard amount)
        )
    )
    (defun C_UR|Transmit:string (sender:string receiver:string amount:decimal)
        (with-capability (UR|TRANSMIT sender receiver amount)
            (X_UR|Transfer sender receiver (UR_UR|Guard receiver) amount)
        )
    )
    (defun C_UR|TransmitAnew:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        (with-capability (UR|TRANSMIT sender receiver amount)
            (X_UR|Transfer sender receiver receiver-guard amount)
        )
    )
    ;;{F7}  [X]  - Auxiliary Functions with protection
    ;;      [XM] - Protected by Magic Capabilities (Node Runtime)
    (defun X_UR|Transfer:string (sender:string receiver:string receiver-guard:guard amount:decimal)
        (require-capability (SECURE))
        (X_UR|Debit sender amount)
        (X_UR|Credit receiver receiver-guard amount)
    )
    (defun X_UR|Credit:string (account:string guard:guard amount:decimal)
        @doc "Credits UrStoa <amount> to <account> balance"
        (UEV_Account account)
        (UEV_Amount amount "Credit Amount must be positive")
        (UEV_UR|StoaPrecision amount)
        (require-capability (UR|CREDIT account))
        (with-default-read UR|StoaTable account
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
                (write UR|StoaTable account
                    (UDC_AccountData (if is-new amount (+ balance amount)) retg)
                )
            )
        )
    )
    (defun X_UR|Debit:string (account:string amount:decimal)
        @doc "Debits <amount> from <account> balance"
        (UEV_Account account)
        (UEV_Amount amount "Debit Amount must be positive")
        (UEV_UR|StoaPrecision amount)
        (require-capability (UR|DEBIT account amount))
        (with-read UR|StoaTable account
            {"balance" := balance}
            (update UR|StoaTable account
                {"balance" : (- balance amount)}
            )
        )
    )
    (defun X_UR|UpdateLocalSupply (amount:decimal direction:bool)
        (require-capability (UPDATE-LOCAL-SUPPLY))
        (UEV_UR|StoaPrecision amount)
        (let
            (
                (current-supply:decimal (UR_UR|LocalStoaSupply))
                (updated-supply:decimal
                    (if direction
                        (+ current-supply amount)
                        (- current-supply amount)
                    )
                )
            )
            (write UR|LocalSupply CSK
                {"local-circulating" : updated-supply}
            )
        )
    )
    ;;
    (defun XM_UR|InitialMint:string (account:string guard:guard)
        @doc "Genesis-only mint for initial 1M URSTOA supply - Chain 0 only. \
            \ On other chains, this is a no-op (required because genesis runs on all chains)."
        (require-capability (GENESIS))
        (let
            (
                (chain-id:string (at "chain-id" (chain-data)))
            )
            ;; Only mint on Chain 0, no-op on other chains
            ;; 1 URSTOA is generated directly inside the vault for the <foundation-account>
            (if (= chain-id "0")
                (let
                    (
                        (amount:decimal (- URGENESIS-SUPPLY 1.0))
                    )
                    (UEV_Account account)
                    (UEV_UR|StoaPrecision amount)
                    (emit-event (UR|TRANSFER "" account amount))
                    (with-capability (UR|CREDIT account)
                        (X_UR|Credit account guard amount)
                    )
                    (with-capability (UPDATE-LOCAL-SUPPLY)
                        (X_UR|UpdateLocalSupply amount true)
                    )
                    "Initial 1M URSTOA minted to foundation at Genesis"
                )
                "UrStoa mint skipped - not Chain 0"
            )
        )
    )
    ;;
    ;;  [UR-STOA-VAULT Submodule]
    ;;<======================>
    ;;<========>
    ;;GOVERNANCE
    ;;{G1}
    (defconst URV|KONTO                                         (GOV|URV|KONTO))
    ;;{G2}
    (defcap URV|NATIVE-AUTOMATIC ()
        @doc "Autonomic management of <stoa-account> of the URSTOA-Vault"
        true
    )
    ;;{G3}
    (defun GOV|URV|KONTO ()                                     (create-principal (GOV|URV|GUARD)))
    (defun GOV|URV|GUARD ()                                     (create-capability-guard (URV|NATIVE-AUTOMATIC)))
    ;;
    ;;<========>
    ;;UNITY MINT AUTHORITY -- ADDED 2026-12-09, AND IT IS DEAD CODE ON PURPOSE.
    ;;
    ;;NOTHING IN THIS MODULE CALLS IT YET, and that is the design rather than an oversight.
    ;;`stoa-ns.UNITY` gates its mint on `P|UEV_IMC-Critical`, which is satisfied by holding a
    ;;registered CAPABILITY GUARD in scope -- not by a signature, because a coinbase has no
    ;;signer to offer. The guard that gets registered is `(GOV|UNITY|GUARD)` below, and it
    ;;cannot be registered until it EXISTS. So the order is forced, in three separate steps:
    ;;
    ;;  1] this upgrade  -- `coin` gains the capability and the guard. Nothing calls them, so
    ;;                      nothing can break. REVERSIBLE: a later upgrade could drop them.
    ;;  2] registration  -- `UNITY.P|A_AddCriticalIMP (coin.GOV|UNITY|GUARD)`. Not on a live
    ;;                      path, so still nothing can break.
    ;;  3] a LATER coin upgrade -- `coinbase` starts calling `UNITY::XE_MintBlock`. This is the
    ;;                      irreversible one, and it is sent alone and watched.
    ;;
    ;;DOING 1 AND 3 IN ONE TRANSACTION IS THE FATAL WINDOW. The coinbase would call an IMP
    ;;chain with no entry for it, `P|UEV_IMC-Critical` would refuse, `coinbase` would abort, and
    ;;every chain would stop -- at which point step 2 can no longer be submitted, because a
    ;;transaction needs a block. That is the 2026-11-09 outage repeated on purpose.
    ;;
    ;;NEITHER DEFINITION MAY EVER BE REMOVED OR RENAMED. Unity has no kill switch; once the
    ;;coinbase mints, a `coin` upgrade that dropped `UNITY|MINT` would take the guard with it,
    ;;UNITY's sealed critical chain would stop being satisfiable, and block production would
    ;;stop permanently. `REPL/tools/_unitymintauthority.py` is fatal in the gate for exactly
    ;;this, because "never tinker with it" has to be mechanical rather than remembered.
    ;;{G4}
    (defcap UNITY|MINT ()
        @doc "Authority to mint native Unity, held by THIS module and registered as a \
            \ capability guard on UNITY's CRITICAL inter-module chain. \
            \ \
            \ A capability guard is satisfied when the capability is IN SCOPE ON THE CALL \
            \ STACK. `coinbase` will therefore wrap its mint in `(with-capability (UNITY|MINT) \
            \ ...)` and UNITY's gate passes with no signature anywhere -- which is the only \
            \ mechanism available to a coinbase."
        true
    )
    ;;{G5}
    (defun GOV|UNITY|GUARD ()                                   (create-capability-guard (UNITY|MINT)))
    ;;
    ;;SCHEMAS-TABLES-CONSTANTS
    ;;{1}
    (defschema UrStoaVaultSchema
        urstoa-supply:decimal                                   ;;Stores the total URSTOA held in Vault
                                                                ;;Functions as Global Score
        stoa-supply:decimal                                     ;;Stores the total STOA held in Vault as claimable Rewards
        nzs-count:integer                                       ;;Stores the number of users with <Non-Zero-Score>
        current-rps:decimal                                     ;;Stores current RPS decimal
        unclaimed-count:integer                                 ;;Stores the total number of Users with unclaimed Rewards
        ;;ADDED 2026-11-09. `unclaimed-count` is described above, and in C_URV|Collect's own @doc,
        ;;as the users WITH UNCLAIMED REWARDS -- and it was maintained as the users who CAN EVER
        ;;claim: step 3 of collect decrements only when the account's stake is gone. So a
        ;;still-staked account that collects to zero is never retired, the count never reaches 1,
        ;;and the branch that pays the last staker the whole vault supply "to avoid rounding dust"
        ;;is unreachable. MEASURED on mainnet chain 0, 2026-11-08: unclaimed-count 6 against
        ;;nzs-count 5, with a residue of 0.080595445021 STOA that no collect can reach.
        ;;
        ;;WHY A SECOND COUNTER AND NOT `ResetUnclaimedCount`. That function exists below and is
        ;;NEVER CALLED, and the comment at inject step 3 says why: resetting to `nzs-count` loses
        ;;accounts with 0 stake and pending rewards, so the count reads LOW, `= 1` fires while such
        ;;an account is still owed, and the sweeper takes its rewards. That reasoning is correct.
        ;;This field is the missing half: those accounts are counted HERE, so the restore can be
        ;;`nzs-count + dormant-claim-count` and lose nobody.
        ;;
        ;;SAME SHAPE AS THE AQP FIX (SPEC-unclaimed-count.md), deliberately -- the predicate is
        ;;COPIED rather than re-derived, because two independent derivations of one rule is how the
        ;;doc and the writer came to disagree in the first place.
        dormant-claim-count:integer                             ;;Users owed but no longer accruing
        ;;ADDED 2026-12-09, and it RETIRES the last-staker sweep rather than repairing it.
        ;;
        ;;THE SWEEP WAS THE PROBLEM, NOT ITS COUNTER. `URC_URV|ClaimableRewards` paid the WHOLE
        ;;vault supply to whichever claimant happened to be last, to flush rounding dust no
        ;;ordinary collect could reach. That makes `unclaimed-count` a PRICE INPUT rather than a
        ;;statistic: if it ever reads 1 while two accounts are genuinely owed, the first of them
        ;;takes everything. The two 2026-11-09 entries above are both repairs to that counter, and
        ;;both were necessary ONLY because a payout depended on it being exact.
        ;;
        ;;THE UNITY VESTA VAULT (`stoa-ns.UNITY`) HAS NO SUCH BRANCH, because it never lets dust
        ;;accumulate in the first place. Each remainder is computed WHERE IT ARISES and parked
        ;;here: at injection, `effective - gained*score`; at payout, `exact - floor(exact)`. So
        ;;`stoa-supply` stays EXACTLY the sum of outstanding claims, the vault can empty to zero,
        ;;and nothing is left to chase -- which means no payout needs to read a counter at all.
        ;;Parked dust is not written off: the next injection adds it back to the pot.
        ;;
        ;;`unclaimed-count` and `dormant-claim-count` are KEPT and still maintained, now as pure
        ;;observability. They are also the reason this field exists as a THIRD number rather than
        ;;a correction to `stoa-supply`: a deployed Pact module can never drop a definition, so the
        ;;counters stay regardless, and the honest move is to stop pricing off them.
        ;;
        ;;MEASURED on mainnet chain 0, 2026-12-09, before this change: stoa-supply
        ;;116818.652844718452 against claims 116818.552974961352 -- 0.099869757100 STOA promised by
        ;;the books that no collect could reach, held in the vault account and reachable only by
        ;;the sweep. The upgrade's repair block moves exactly that figure into this field.
        zombie-rewards:decimal                                  ;;Undistributable: rounding
                                                                ;;remainders, plus anything
                                                                ;;injected with no score to
                                                                ;;divide by. Paid out by the
                                                                ;;next injection.
    )
    (defschema UrStoaUserSchema
        user-supply:decimal                                     ;;Stores the URSTOA amount held in Vault by <account>
                                                                ;;Functions as the Users Score
        last-rps:decimal                                        ;;Value of the Users Last RPS
        pending-rewards:decimal                                 ;;Amount of Stoa <User> is eligible to Collect
    )
    ;;{2}
    (deftable URV|UrStoaVault:{UrStoaVaultSchema})              ;;Key = <USV> (single entry)
    (deftable URV|UrStoaVaultUser:{UrStoaUserSchema})           ;;Key = <account>
    ;;{3}
    (defconst USV   "UR-Stoa-Vault-Key")
    ;;
    ;;<==========>
    ;;CAPABILITIES
    ;;{C1}
    ;;{C2}
    ;;{C3}
    ;;{C4}
    (defcap URV|INJECT ()
        @event
        (let
            (
                (vault-score:decimal (UR_URV|VaultUrSupply))
            )
            (enforce (> vault-score 0.0) "URSTOA-Vault Score must be greater than 0.0 for injection")
            (compose-capability (SECURE))
        )
    )
    (defcap URV|STAKE (account:string amount:decimal)
        @managed
        (compose-capability (UR|DEBIT account amount))
        (compose-capability (UR|CREDIT URV|KONTO))
        (compose-capability (SECURE))
    )
    (defcap URV|UNSTAKE (account:string amount:decimal)
        @managed
        (let
            (
                (vault-score:decimal (UR_URV|VaultUrSupply))
                (user-score:decimal (UR_URV|UserSupply account))
                (remaining:decimal (- user-score amount))
                (vault-remaining:decimal (- vault-score amount))
            )
            (enforce (>= remaining 0.0) (format "Account {} Vault Balance exceded by {}" [account (abs remaining)]))
            (enforce (>= vault-remaining 1.0) "At least 1.0 URSTOA must remain in the URSTOA-Vault")
            (CAP_UR|Account account)
            (compose-capability (URV|NATIVE-AUTOMATIC))
            (compose-capability (UR|DEBIT URV|KONTO amount))
            (compose-capability (UR|CREDIT account))
            (compose-capability (SECURE))
        )
    )
    (defcap URV|COLLECT (account:string)
        @managed
        (CAP_Account account)
        (compose-capability (URV|NATIVE-AUTOMATIC))
        (compose-capability (SECURE))
    )
    ;;
    ;;<=======>
    ;;FUNCTIONS
    ;;{F0}  [UR]
    (defun UR_URV|VaultUrSupply:decimal ()
        (UEV_ChainZero)
        (at "urstoa-supply" (read URV|UrStoaVault USV ["urstoa-supply"]))
    )
    (defun UR_URV|VaultSupply:decimal ()
        (UEV_ChainZero)
        (at "stoa-supply" (read URV|UrStoaVault USV ["stoa-supply"]))
    )
    (defun UR_URV|VaultDormantCount:integer ()
        @doc "Reads <dormant-claim-count>: users owed but no longer accruing. \
            \ \
            \ `with-default-read` ON THE ROW IS NOT ENOUGH AND THE DEFAULT HERE IS NOT COSMETIC. \
            \ This field was added 2026-11-09 to a schema whose single row (USV) already exists on \
            \ chain, and a pre-existing row carries no such FIELD -- `with-default-read` defaults an \
            \ absent ROW, not an absent field, so a bare `read` of it ABORTS until the row is \
            \ repaired. The whole vault would be frozen between the deploy and the repair. \
            \ \
            \ So this reads the row and falls back to 0, which is also the correct VALUE: before the \
            \ migration runs nothing has been classified as dormant yet. The repair block that rides \
            \ the upgrade transaction (`Deploy/PureV26/00_deploy.pact`, emitted by \
            \ `REPL/tools/_coindeploy.py`) then writes the real figure. It is deliberately NOT a \
            \ function on this module: it runs ONCE, and a deployed Pact module can never have a \
            \ definition removed, so a one-shot migration kept here would be permanent dead \
            \ surface on all ten chains. The fallback is NOT a substitute for that migration -- \
            \ without it an account that unstaked-while-owed BEFORE the upgrade is invisible, the \
            \ restore reads low, and the sweeper takes its rewards."
        ;;`try`, NOT `with-default-read` -- CORRECTED 2026-11-09 AFTER THIS HALTED CHAIN 0.
        ;;
        ;;`with-default-read` defaults an absent ROW, NOT an absent FIELD. The USV row EXISTS and
        ;;predates this field, so the bound read RAISED. `coinbase` on chain 0 injects the UrStoa
        ;;emission through `XI_URV|Inject`, which now restores the claimant count and therefore
        ;;reads this -- so EVERY BLOCK's coinbase aborted and chain 0 stopped producing. Chains 1-9
        ;;do not touch the vault, but the braid cannot advance without chain 0, so the whole network
        ;;stalled within two blocks.
        ;;
        ;;CLAUDE.md states this rule outright, and the AQP readers in this same change set use
        ;;`try` for exactly this reason. This one did not. The lesson is not the rule -- it was
        ;;known and written down -- it is that a read on the COINBASE PATH has no tolerance
        ;;whatsoever, so it must be the most defensive read in the contract, not the least.
        ;;READ THE ROW, THEN TEST FOR THE KEY. Do not bind it, do not `at` it.
        ;;
        ;;BOTH OBVIOUS IDIOMS FAIL HERE, and the canary proves it rather than arguing it:
        ;;  - `with-default-read` defaults an absent ROW, not an absent COLUMN. The row exists;
        ;;    the binding `{"dormant-claim-count" := dc}` is what raises. This is what halted
        ;;    chain 0 on 2026-11-09.
        ;;  - `(try 0 ...)` does NOT catch it either. Measured: with the try in place,
        ;;    `REPL/CANARY-coin-upgrade.repl` still died with
        ;;    `Key "dormant-claim-count" not found in object` propagating through it.
        ;;
        ;;`contains` on an OBJECT tests key presence and raises nothing, so the missing column is
        ;;never touched. 0 is also the correct pre-repair value: before the shipped repair runs,
        ;;nothing has been classified as dormant.
        (let
            (
                (row:object (read URV|UrStoaVault USV))
            )
            (if (contains "dormant-claim-count" row)
                (at "dormant-claim-count" row)
                0)
        )
    )
    (defun UR_URV|VaultZombie:decimal ()
        @doc "Reads <zombie-rewards>: STOA the vault holds but has not distributed -- rounding \
            \ remainders, plus anything injected while there was no score to divide by. \
            \ \
            \ IT IS NOT PART OF <stoa-supply>. `stoa-supply` is the sum of outstanding CLAIMS, \
            \ exactly; this is the vault's balance over and above them. The two together are what \
            \ the vault account holds. \
            \ \
            \ THE `contains` IDIOM IS COPIED, NOT RE-DERIVED, from `UR_URV|VaultDormantCount` \
            \ immediately above -- same hazard, same answer, and the file's own note on the \
            \ 2026-11-09 fix says why a second derivation of one rule is the thing to avoid. This \
            \ field is added to a schema whose single row (USV) already exists on chain, so a \
            \ pre-existing row carries no such COLUMN. `with-default-read` defaults an absent ROW, \
            \ not an absent column, and `try` does NOT catch the resulting \
            \ `Key not found in object` either -- both were measured. `contains` tests key \
            \ presence and raises nothing. \
            \ \
            \ THIS READ IS ON THE COINBASE PATH. `XI_URV|Inject` reads it every block on chain 0, \
            \ and on 2026-11-09 an aborting read here stopped block production network-wide for \
            \ ~16h -- the braid cannot advance without chain 0, and a transaction needs a block, \
            \ so the repair could not even be sent. 0.0 is also the correct pre-repair value: \
            \ before the shipped repair runs, nothing has been classified as undistributed."
        (UEV_ChainZero)
        (let
            (
                (row:object (read URV|UrStoaVault USV))
            )
            (if (contains "zombie-rewards" row)
                (at "zombie-rewards" row)
                0.0)
        )
    )
    (defun UR_URV|VaultNZS:integer ()
        (UEV_ChainZero)
        (at "nzs-count" (read URV|UrStoaVault USV ["nzs-count"]))
    )
    (defun UR_URV|VaultRPS:decimal ()
        (UEV_ChainZero)
        (at "current-rps" (read URV|UrStoaVault USV ["current-rps"]))
    )
    (defun UR_URV|VaultUnclaimedCount:integer ()
        (UEV_ChainZero)
        (at "unclaimed-count" (read URV|UrStoaVault USV ["unclaimed-count"]))
    )
    ;;
    (defun UR_URV|UserSupply:decimal (account:string)
        (UEV_ChainZero)
        (with-default-read URV|UrStoaVaultUser account
            {"user-supply" : 0.0}
            {"user-supply" := us}
            us
        )
    )
    (defun UR_URV|UserLastRps:decimal (account:string)
        (UEV_ChainZero)
        (let
            (
                (current-rps:decimal (UR_URV|VaultRPS))
            )
            (with-default-read URV|UrStoaVaultUser account
                {"last-rps" : current-rps}
                {"last-rps" := l-rps}
                l-rps
            )
        )
    )
    (defun UR_URV|UserPendingRewards:decimal (account:string)
        (UEV_ChainZero)
        (with-default-read URV|UrStoaVaultUser account
            {"pending-rewards" : 0.0}
            {"pending-rewards" := pr}
            pr
        )
    )
    (defun UR_URV|IzAccount:bool (account:string)
        (let
            (
                (trial (try false (read URV|UrStoaVaultUser account)))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    ;;{F1}  [URC]
    (defun URC_URV|ClaimableRewards:decimal (account:string)
        @doc "What <account> can actually be PAID: its exact claim, floored to STOA's precision. \
            \ \
            \ THERE IS NO LAST-CLAIMANT BRANCH ANY MORE, and that is the point of the change. \
            \ This used to read: if `unclaimed-count` is 1, pay that account `UR_URV|VaultSupply` \
            \ -- the WHOLE vault -- to avoid rounding dust, as its own docstring put it. It \
            \ worked, and it made a delta-\
            \ maintained counter into a price input: a count that read 1 while two accounts were \
            \ genuinely owed handed the first of them everything. Both 2026-11-09 entries in the \
            \ vault schema are repairs to that counter, needed only because of this branch. \
            \ \
            \ Each remainder is now swept into `zombie-rewards` the moment it is created -- at \
            \ injection and again here, in `C_URV|Collect` -- so `stoa-supply` is exactly the sum \
            \ of outstanding claims, the vault empties to zero when everyone has collected, and \
            \ there is nothing left for a sweep to chase. `unclaimed-count` now prices nothing. \
            \ \
            \ Same design as `URC_UVV|Claimable` in `stoa-ns.UNITY`, deliberately and verbatim in \
            \ shape: one vault already runs it, and two derivations of one rule is how a doc and \
            \ its writer come to disagree."
        (floor (URC_AvailableRewards account) STOA_PREC)
    )
    (defun URC_AvailableRewards (account:string)
        (let
            (
                (current-pending-rewards:decimal (UR_URV|UserPendingRewards account))
                (current-score:decimal (UR_URV|UserSupply account))
                (last-rps:decimal (UR_URV|UserLastRps account))
                (current-rps:decimal (UR_URV|VaultRPS))
                ;;
                (diff-rps:decimal (- current-rps last-rps))
                ;;UNROUNDED, CHANGED 2026-12-09 -- this used to `floor (* current-score diff-rps)`
                ;;at STOA_PREC, which was the vault's SECOND dust source: every claim was shaved
                ;;before it was counted, so the sum of claims fell below the books by a sliver per
                ;;account per injection and only the last-staker sweep could recover it.
                ;;
                ;;THE BOOKS ARE KEPT IN THIS FIGURE, exactly as `URC_UVV|ClaimableExact` keeps the
                ;;Unity vault's. Rounding happens ONCE, where STOA actually moves
                ;;(`URC_URV|ClaimableRewards`), and the sliver between the two is parked rather
                ;;than dropped. Rounding here instead would shave every weight change quietly.
                (gained-pending-rewards:decimal (* current-score diff-rps))
            )
            (+ current-pending-rewards gained-pending-rewards)
        )
    )
    ;;{F2}  [UEV]
    ;;{F3}  [UDC]
    (defun UDC_URV|UserData:object{UrStoaUserSchema}
        (a:decimal b:decimal c:decimal)
        {"user-supply"      : a
        ,"last-rps"         : b
        ,"pending-rewards"  : c}
    )
    ;;{F4}  [CAP]
    ;;
    ;;{F5}  [A]
    ;;{F6}  [C]
    (defun C_URV|Inject:string (account:string stoa-amount:decimal)
        @doc "Injects Stoa into the UrStoa Vault. \
            \ Uses the <C_Transfer> function to inject, which requires the <TRANSFER> cap to be scoped \
            \ In this manner, the <account> itself can also pay for the tx Gas."
        (with-capability (URV|INJECT)
            (XI_URV|Inject account stoa-amount false)
        )
    )
    (defun C_URV|CoinbaseInject:string (account:string stoa-amount:decimal)
        @doc "Injects Stoa into the UrStoa Vault. \
            \ Uses the <C_Transmit> function to inject \
            \ In this manner, the <account> itself cannot pay for the Gas. \
            \ An external account different than the <account> must cover the gas fees \
            \ Used in <coinbase>, since there an external gas payer is not needed"
        (with-capability (URV|INJECT)
            (XI_URV|Inject account stoa-amount true)
        )
    )
    (defun XI_URV|Inject:string (account:string stoa-amount:decimal coinbase:bool)
        @doc "Injects STOA <amount> into the URSTOA-Vault"
        (require-capability (URV|INJECT))
        (let
            (
                (vault-score:decimal (UR_URV|VaultUrSupply))
                ;;WHAT IS ACTUALLY BEING DIVIDED: the arrival plus everything previously left
                ;;undistributed. This is what releases parked dust -- it is a deferral, never a
                ;;write-off.
                (effective:decimal (+ stoa-amount (UR_URV|VaultZombie)))
            )
            ;;0]Move Stoa from Account to the URSTOA-Vault using Unmanaged Transfer via Transmit
            (if coinbase
                (C_Transmit account URV|KONTO stoa-amount)
                (C_Transfer account URV|KONTO stoa-amount)
            )
            ;;1-2]DISTRIBUTE, OR PARK IF THERE IS NOBODY TO DIVIDE BY -- REWRITTEN 2026-12-09.
            ;;
            ;;It used to raise the rps by `floor(stoa-amount / vault-score)` and then add the FULL
            ;;`stoa-amount` to `stoa-supply`. Those are two different numbers: the rps is floored
            ;;at STOA_PREC, so `gained * vault-score` is a shade under what arrived, and the
            ;;difference was booked as owed while being unreachable by any claim. With
            ;;`vault-score` near 250,001 that is up to ~2.5e-7 STOA per block, which is where the
            ;;0.0998 STOA measured on 2026-12-09 came from.
            ;;
            ;;THE BOOKS NOW RISE BY WHAT WAS DISTRIBUTED. `gained * vault-score` is exactly the sum
            ;;of every holder's claim increase, so `stoa-supply` stays equal to the sum of claims.
            ;;
            ;;THE ZERO-SCORE BRANCH is not hypothetical bookkeeping: dividing by a zero score is a
            ;;division by zero, which would abort the COINBASE and halt chain 0. `urstoa-supply` is
            ;;seeded at 1.0 by genesis and nothing can burn the foundation stake today, so the
            ;;branch is unreachable -- but it is one arithmetic accident away from being the same
            ;;outage as 2026-11-09, and parking is the answer the Unity vault already gives.
            (if (> vault-score 0.0)
                (let*
                    (
                        (gained-rps:decimal (floor (/ effective vault-score) STOA_PREC))
                        (distributed:decimal (* gained-rps vault-score))
                    )
                    (XI_URV|UpdateVaultRPS (+ (UR_URV|VaultRPS) gained-rps))
                    (XI_URV|UpdateVaultSupply distributed true)
                    ;;...AND THE UNDISTRIBUTABLE REMAINDER STAYS IN LIMBO rather than being booked
                    ;;as owed. The next injection adds it back to `effective`.
                    (XI_URV|SetZombie (- effective distributed))
                )
                (XI_URV|SetZombie effective)
            )
            ;;3]RESTORE <unclaimed-count> -- IMPLEMENTED 2026-11-09.
            ;;
            ;;This slot read "Do not reset <unclaimed-count> on inject so accounts with 0 stake but
            ;;pending rewards remain counted", and that objection is CORRECT about a reset to
            ;;`nzs-count`: it would lose exactly those accounts, the count would read LOW, `= 1`
            ;;would fire while one of them was still owed, and the sweeper would take its rewards.
            ;;`XI_URV|ResetUnclaimedCount` below does precisely that and is why it is never called.
            ;;
            ;;WHAT WAS MISSING WAS NOT THE RESET, IT WAS THE SECOND TERM. Those accounts are now
            ;;counted in `dormant-claim-count`, so the restore adds them back and loses nobody --
            ;;while still raising the count at accrual, without which it can only ever fall at an
            ;;unstake and the last-staker dust branch stays unreachable.
            (XI_URV|RestoreUnclaimedCount)
            ;;4]Returns Output Text
            (format "Succesfully injected {} STOA to UrStoaVault" [stoa-amount])
        )
    )
    (defun C_URV|Stake:string (account:string urstoa-amount:decimal)
        @doc "Stakes URSTOA in the URSTOA-Vault in order to earn 10% of Yang Emissions"
        (with-capability (URV|STAKE account urstoa-amount)
            (let
                (
                    (user-score:decimal (UR_URV|UserSupply account))
                )
                ;;1]Move URSTOA from user to the Vault
                (X_UR|Transfer account URV|KONTO (GOV|URV|GUARD) urstoa-amount)
                ;;2.1]Update Pending Rewards
                (if (not (UR_URV|IzAccount account))
                    (insert URV|UrStoaVaultUser account
                        (UDC_URV|UserData 0.0 (UR_URV|VaultRPS) 0.0)
                    )
                    true
                )
                (XI_URV|UpdatePendingRewards account)
                ;;2.2]Update Vault and User Scores
                (XI_URV|UpdateVaultScore urstoa-amount true)
                (XI_URV|UpdateUserScore account urstoa-amount true)
                ;;2.3]If initial <user-score> was 0, increment <nzs-count> and increment <unclaimed-count> (new staker); do not reset unclaimed to nzs or we lose 0-score-with-pending accounts
                (if (= user-score 0.0)
                    (do
                        (XI_URV|UpdateNZS true)
                        (XI_URV|UpdateUnclaimedCount true)
                    )
                    true
                )
                ;;2.4]Update <last-rps> with the Vaults <current-rps>
                (XI_URV|UpdateUserRPS account (UR_URV|VaultRPS))
                ;;3]Returns Output Text
                (format "Succesfully staked {} UrStoa to UrStoaVault" [urstoa-amount])
            )
        )
    )
    (defun C_URV|Unstake:string (account:string urstoa-amount:decimal)
        @doc "Unstakes URSTOA from the URSTOA-Vault; \
            \ Unstaking revokes STOA earnings from the 10% of the YANG Emissions"
        (with-capability (URV|UNSTAKE account urstoa-amount)
            (let
                (
                    (user-score:decimal (UR_URV|UserSupply account))
                    (remaining:decimal (- user-score urstoa-amount))
                )
                ;;1]Move URSTOA from Vault to the user
                (X_UR|Transfer URV|KONTO account (UR_UR|Guard account) urstoa-amount)
                ;;2.1]Update Pending Rewards
                (XI_URV|UpdatePendingRewards account)
                ;;2.2]Update Vault and User Scores
                (XI_URV|UpdateVaultScore urstoa-amount false)
                (XI_URV|UpdateUserScore account urstoa-amount false)
                ;;2.3]If remaining <user-score> becomes 0: decrement <nzs-count>; also decrement <unclaimed-count> when account has no pending rewards (e.g. same-tx collect-then-unstake: they collected so nothing left to collect)
                (if (= remaining 0.0)
                    (do
                        (XI_URV|UpdateNZS false)
                        ;;AN EXIT THAT STILL HOLDS PENDING BECOMES DORMANT -- added 2026-11-09. It
                        ;;is owed and no longer accrues, so `nzs-count` can no longer see it and the
                        ;;restore at inject would lose it without this. That is the exact account
                        ;;the inject-step-3 comment was written to protect.
                        (if (> (UR_URV|UserPendingRewards account) 0.0)
                            (XI_URV|UpdateDormantCount true)
                            true
                        )
                        (if (= (UR_URV|UserPendingRewards account) 0.0)
                            (XI_URV|UpdateUnclaimedCount false)
                            true
                        )
                    )
                    true
                )
                ;;2.4]Update <last-rps> with the Vaults <current-rps>
                (XI_URV|UpdateUserRPS account (UR_URV|VaultRPS))
                ;;3]Returns Output Text
                (format "Succesfully unstaked {} UrStoa from UrStoaVault" [urstoa-amount])
            )
        )
    )
    (defun C_URV|Collect:string (account:string)
        @doc "Collects ALL earnings generated by URSTOA Staking in the URSTOA-Vault"
        (with-capability (URV|COLLECT account)
            (let
                (
                    ;;TWO FIGURES, AND THE DIFFERENCE IS THE POINT. `exact` is what the books
                    ;;carry; `available-rewards` is what STOA can actually represent. The claim is
                    ;;extinguished in full and the sliver between them is recycled, so the books
                    ;;never drift from the claims they stand for.
                    (exact:decimal (URC_AvailableRewards account))
                    (available-rewards:decimal (URC_URV|ClaimableRewards account))
                )
                ;;1]Collect STOA Rewards
                (C_Transmit URV|KONTO account available-rewards)
                ;;2]Resets <pending-rewards> to 0
                (XI_URV|ResetPendingRewards account)
                ;;3]Retire this account from the claimant set -- REWRITTEN 2026-11-09.
                ;;
                ;;IT USED TO DECREMENT ONLY WHEN THE STAKE WAS GONE ("if they still have stake we
                ;;do not decrement (they keep accruing)"). True of accrual, and it is why the count
                ;;only ever fell at an unstake -- so on a live vault it never reached 1 and the
                ;;dust-avoiding last-staker branch in URC_URV|ClaimableRewards was unreachable.
                ;;
                ;;THE CONDITION IS NOW WHAT WAS ACTUALLY PAID. `available-rewards` is the figure
                ;;step 1 transmitted; if it was positive this account HAD a claim and no longer
                ;;does, staked or not. It is restored at the next injection, which counts it through
                ;;`nzs-count` while it still has stake.
                ;;
                ;;AND IT CLOSES A LATENT THEFT VECTOR RATHER THAN RELYING ON ANOTHER MODULE TO.
                ;;The old decrement ran whether or not anything was collected, so repeated collects
                ;;on a drained account could drive the count BELOW 1 and the next claimant would be
                ;;paid `UR_URV|VaultSupply` -- the whole vault. It did not execute only because
                ;;`C_Transmit` -> `X_TRANSFER` -> `UEV_Amount` refuses a non-positive amount and
                ;;aborts at step 1. A transfer precondition in another function is not a guard on
                ;;this one, nothing recorded the dependency, and a `>= 0.0` variant of that
                ;;validator exists in this same contract. The condition below makes it explicit.
                (if (> available-rewards 0.0)
                    (do
                        (XI_URV|UpdateUnclaimedCount false)
                        ;;...and if the account is no longer accruing, it also leaves the DORMANT
                        ;;set, or the restore would count it forever and stall the sweep.
                        (if (= (UR_URV|UserSupply account) 0.0)
                            (XI_URV|UpdateDormantCount false)
                            true
                        )
                    )
                    true
                )
                ;;4]Update <last-rps> with the Vaults <current-rps>
                (XI_URV|UpdateUserRPS account (UR_URV|VaultRPS))
                ;;5]Update Vault Supply -- BY THE EXACT CLAIM, not the paid figure.
                ;;
                ;;CHANGED 2026-12-09. Decrementing by `available-rewards` left the un-payable
                ;;sliver booked as owed to an account whose claim had just been zeroed, so it
                ;;became unreachable the instant it was created -- the payout-side half of the
                ;;dust the last-staker sweep existed to flush.
                (XI_URV|UpdateVaultSupply exact false)
                ;;...AND THAT SLIVER IS RECYCLED rather than stranded. It never left the vault
                ;;account, so it is findable again and goes out with the next injection.
                (XI_URV|SetZombie (+ (UR_URV|VaultZombie) (- exact available-rewards)))
                ;;6]Returns Output Text
                (format "Account {} succesfully collected {} STOA from the UrStoaVault" [account available-rewards])
            )
        )
    )
    ;;{F7}  [X]
    ;;
    (defun URC_URV|VaultCounterAudit:object ()
        @doc "READ-ONLY. What the vault's three claimant counters SHOULD be, recomputed from the \
            \ user table, alongside what they currently ARE. Writes nothing. \
            \ \
            \ FOR VERIFYING A DEPLOY WITHOUT TRUSTING IT. The upgrade transaction's repair block writes these \
            \ figures; this returns them next to the stored ones, so an operator can confirm a \
            \ repair landed -- or detect drift later -- with a /local read that costs nothing and \
            \ changes nothing. `stored` and `true` must be equal on a healthy vault. \
            \ \
            \ THE CLAIMABLE IS `pending + (current-rps - last-rps) * supply`, not the stored pending \
            \ alone: a staker's claim lives in the RPS delta until a collect settles it, so the \
            \ stored field reads 0 for the ordinary case and counting on it under-counts every time."
        (UEV_ChainZero)
        (let*
            (
                (accts:[string] (keys URV|UrStoaVaultUser))
                (rps:decimal (UR_URV|VaultRPS))
                (staked:[string]
                    (filter (lambda (a:string) (> (UR_URV|UserSupply a) 0.0)) accts))
                (owed:[string]
                    (filter
                        (lambda (a:string)
                            (> (+ (UR_URV|UserPendingRewards a)
                                  (* (- rps (UR_URV|UserLastRps a)) (UR_URV|UserSupply a)))
                               0.0))
                        accts))
                (dormant:[string]
                    (filter (lambda (a:string) (= (UR_URV|UserSupply a) 0.0)) owed))
                ;;THE EXACT TOTAL, which is what the books are kept in -- the UNROUNDED claim,
                ;;matching `URC_AvailableRewards`. `stoa-supply` must EQUAL this, not merely cover
                ;;it: any excess is money booked as owed that no claim can reach, which is exactly
                ;;the residue the retired last-staker sweep existed to chase. Its absence is what
                ;;lets this vault do without claimant counters in its payout at all.
                (exact:decimal
                    (fold (+) 0.0 (map (lambda (a:string) (URC_AvailableRewards a)) accts)))
            )
            {"rows"                  : (length accts)
            ,"true-nzs"              : (length staked)
            ,"true-unclaimed"        : (length owed)
            ,"true-dormant"          : (length dormant)
            ,"stored-nzs"            : (UR_URV|VaultNZS)
            ,"stored-unclaimed"      : (UR_URV|VaultUnclaimedCount)
            ,"stored-dormant"        : (UR_URV|VaultDormantCount)
            ,"healthy"               : (and (= (length staked) (UR_URV|VaultNZS))
                                       (and (= (length owed) (UR_URV|VaultUnclaimedCount))
                                            (= (length dormant) (UR_URV|VaultDormantCount))))
            ;;ADDED 2026-12-09 WITH THE DUST RETIREMENT. The counters above are now observability
            ;;only -- nothing prices off them -- so the figure that actually matters moved here.
            ,"claims-exact"          : exact
            ,"stoa-supply"           : (UR_URV|VaultSupply)
            ,"zombie-rewards"        : (UR_URV|VaultZombie)
            ;;MUST BE ZERO. Non-zero means the books have drifted from the claims they represent.
            ;;Positive is STOA promised that nobody can collect; negative is the vault owing more
            ;;than it has booked, which would overdraw it.
            ,"books-drift"           : (- (UR_URV|VaultSupply) exact)}
        )
    )
    (defun XM_InitialiseUrStoaVault (foundation-account:string)
        (require-capability (GENESIS))
        (let
            (
                (vault-account:string (GOV|URV|KONTO))
                (vault-guard:guard (GOV|URV|GUARD))
            )
            (C_CreateAccount vault-account vault-guard)
            (C_UR|CreateAccount vault-account vault-guard)
            (insert URV|UrStoaVault USV
                {"urstoa-supply"      : 1.0
                ,"stoa-supply"        : 0.0
                ,"nzs-count"          : 1
                ,"current-rps"        : 0.0
                ,"unclaimed-count"    : 0
                ,"dormant-claim-count": 0
                ;;A FRESH CHAIN STARTS WITH NOTHING UNDISTRIBUTED. The genesis row must carry
                ;;every column the schema declares -- an `insert` is checked against the whole
                ;;schema, unlike the pre-existing mainnet row this field was added around, which
                ;;is reached through `UR_URV|VaultZombie`'s `contains` fallback instead.
                ,"zombie-rewards"     : 0.0}
            )
            (insert URV|UrStoaVaultUser foundation-account
                {"user-supply"      : 1.0
                ,"last-rps"         : 0.0
                ,"pending-rewards"  : 0.0}
            )
            (with-capability (UR|CREDIT vault-account)
                (X_UR|Credit vault-account vault-guard 1.0)
            )
            (with-capability (UPDATE-LOCAL-SUPPLY)
                (X_UR|UpdateLocalSupply 1.0 true)
            )
        )
    )
    ;;
    (defun XI_URV|UpdateVaultScore (amount:decimal direction:bool)
        (require-capability (SECURE))
        (let
            (
                (vault-score:decimal (UR_URV|VaultUrSupply))
                (new-vault-score:decimal
                    (if direction
                        (+ vault-score amount)
                        (- vault-score amount)
                    )
                )
            )
            (update URV|UrStoaVault USV
                {"urstoa-supply" : new-vault-score}
            )
        )
    )
    (defun XI_URV|SetZombie (amount:decimal)
        @doc "Set <zombie-rewards> ABSOLUTELY. \
            \ \
            \ ABSOLUTE RATHER THAN A DELTA, matching `XI_UVV|Inject`: both writers compute the new \
            \ remainder in full from the figures they already hold (`effective - distributed` at \
            \ injection, `zombie + sliver` at payout), so there is nothing a delta would express \
            \ that this does not. It also means a missed call cannot compound -- the next write \
            \ re-states the whole value, which is the property the 2026-11 counter repairs existed \
            \ to restore for `unclaimed-count`."
        (require-capability (SECURE))
        (update URV|UrStoaVault USV
            {"zombie-rewards" : amount}
        )
    )
    (defun XI_URV|UpdateVaultSupply (amount:decimal direction:bool)
        (require-capability (SECURE))
        (let
            (
                (vault-supply:decimal (UR_URV|VaultSupply))
                (new-vault-supply:decimal
                    (if direction
                        (+ vault-supply amount)
                        (- vault-supply amount)
                    )
                )
            )
            (update URV|UrStoaVault USV
                {"stoa-supply" : new-vault-supply}
            )
        )
    )
    (defun XI_URV|UpdateNZS (direction:bool)
        (require-capability (SECURE))
        (let
            (
                (nzs:integer (UR_URV|VaultNZS))
                (new-nzs:integer
                    (if direction
                        (+ nzs 1)
                        (- nzs 1)
                    )
                )
            )
            (update URV|UrStoaVault USV
                {"nzs-count" : new-nzs}
            )
        )
    )
    (defun XI_URV|UpdateVaultRPS (new-rps:decimal)
        (require-capability (SECURE))
        (update URV|UrStoaVault USV
            {"current-rps" : new-rps}
        )
    )
    (defun XI_URV|UpdateUnclaimedCount (direction:bool)
        (require-capability (SECURE))
        (let
            (
                (uc:integer (UR_URV|VaultUnclaimedCount))
                (new-uc:integer
                    (if direction
                        (+ uc 1)
                        ;;FLOORED AT 0 on 2026-11-09. An unfloored decrement could drive the count
                        ;;NEGATIVE, and `URC_URV|ClaimableRewards` tests `= 1` for the sweep -- a
                        ;;count below 1 is not merely wrong, it makes the branch unreachable while
                        ;;also being a figure no reader can interpret.
                        (if (> uc 0) (- uc 1) 0)
                    )
                )
            )
            (update URV|UrStoaVault USV
                {"unclaimed-count" : new-uc}
            )
        )
    )
    (defun XI_URV|UpdateDormantCount (direction:bool)
        @doc "+/-1 on <dormant-claim-count>: users who are OWED but no longer accruing (0 stake with \
            \ pending). Floored at 0. These are the accounts `nzs-count` cannot see, which is why a \
            \ reset to `nzs-count` alone is unsafe and this term exists."
        (require-capability (SECURE))
        (let
            (
                (dc:integer (UR_URV|VaultDormantCount))
            )
            (update URV|UrStoaVault USV
                {"dormant-claim-count" : (if direction (+ dc 1) (if (> dc 0) (- dc 1) 0))}
            )
        )
    )
    (defun XI_URV|RestoreUnclaimedCount ()
        @doc "ACCRUAL: set <unclaimed-count> to the users who now have a positive claim -- \
            \ `nzs-count + dormant-claim-count`. \
            \ \
            \ THIS IS WHAT `XI_URV|ResetUnclaimedCount` SHOULD HAVE BEEN. That function sets the \
            \ count to `nzs-count` alone, which loses every account with 0 stake and pending \
            \ rewards -- so the count reads LOW, the `= 1` sweep fires while such an account is \
            \ still owed, and the sweeper takes its rewards. It is left in place, still uncalled, \
            \ because a deployed module cannot have a function removed."
        (require-capability (SECURE))
        (update URV|UrStoaVault USV
            {"unclaimed-count" : (+ (UR_URV|VaultNZS) (UR_URV|VaultDormantCount))}
        )
    )
    (defun XI_URV|ResetUnclaimedCount ()
        (require-capability (SECURE))
        (update URV|UrStoaVault USV
            {"unclaimed-count" : (UR_URV|VaultNZS)}
        )
    )
    ;;
    (defun XI_URV|UpdateUserScore (account:string amount:decimal direction:bool)
        (require-capability (SECURE))
        (let
            (
                (user-score:decimal (UR_URV|UserSupply account))
                (new-user-score:decimal
                    (if direction
                        (+ user-score amount)
                        (- user-score amount)
                    )
                )
            )
            (update URV|UrStoaVaultUser account
                {"user-supply" : new-user-score}
            )
        )
    )
    (defun XI_URV|UpdateUserRPS (account:string new-rps:decimal)
        (require-capability (SECURE))
        (update URV|UrStoaVaultUser account
            {"last-rps" : new-rps}
        )
    )
    (defun XI_URV|UpdatePendingRewards (account:string)
        (require-capability (SECURE))
        (update URV|UrStoaVaultUser account
            {"pending-rewards" : (URC_AvailableRewards account)}
        )
    )
    (defun XI_URV|ResetPendingRewards (account:string)
        (require-capability (SECURE))
        (update URV|UrStoaVaultUser account
            {"pending-rewards" : 0.0}
        )
    )
    ;;
)