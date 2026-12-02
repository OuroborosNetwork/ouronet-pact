;; ===========================================================================================
;; OURONET -- BACKFILL THE FIVE DOMINANCE FIELDS ONTO EVERY PRE-EXISTING ROW.
;; *** RUN THIS FIFTEENTH, after 14. RE-SEND WITH ADVANCING OFFSETS UNTIL BOTH REPORT 0 WRITTEN. ***
;; ===========================================================================================
;; NO MODULE FUNCTION IS CALLED HERE, and that is the rule rather than a preference.
;; StoicSyntax-Prefixes.md Sec 7.24 (owner ruling 2026-11-10, re-ruled 2026-12-01):
;;
;;   "we dont have anything to do with it ... migrating/backfilling must not be done by writing
;;    functions. because these function remain there forever filling the module space up, being
;;    useless afterwards. Instead migration always is done by aquiring module admin, and writing
;;    directly at the table level whatever there is that needs writing. this is cannon."
;;
;; Pact cannot remove a definition from a deployed module -- only a redeploy WITHOUT it can. So a
;; one-shot backfill written as a `defun` is permanent dead surface, and RPS is the module in this
;; tree with the least room to spare for it. The first draft of this file called
;; `RPS.AA_MigrateDominanceLane` / `AA_MigrateDominanceUser`; both were DELETED from 04_RPS.pact
;; and the logic moved here verbatim. Freed 7,292 source bytes in the round's largest transaction.
;;
;; ------------------------------------------------------------------------------------------
;; WHAT IT WRITES
;; ------------------------------------------------------------------------------------------
;;   FVT|T|RPS|Global   epoch 0 - below-dptf-id BAR - above-dptf-id BAR     (25 rows live)
;;   FVT|T|RPS|User     last-epoch 0 - below-share 0.0                     (383 rows live)
;;
;; Exactly the values XI_AddRewardLink and the user-row constructor now supply on a new row, so a
;; backfilled row is indistinguishable from one created today. That is the canon:
;;
;;   "Everything that exists, has to exist under the new rules, as if they were creted now under
;;    the new rules. No Exception."                                        -- owner, 2026-12-01
;;
;; COUNTS ARE MEASURED, NOT ESTIMATED. `_schemadrift.py --probe` read the live chain on
;; 2026-12-01: 25 of 25 lane rows lack `epoch`, 383 of 383 user rows lack `last-epoch`. After
;; this transaction both must read 0 of N.
;;
;; ------------------------------------------------------------------------------------------
;; IT IS CONDITIONAL, AND THAT IS NOT HOW THE THREE SPENT BACKFILLS IN Deploy/2_Init/ WORK
;; ------------------------------------------------------------------------------------------
;; `00_MANUAL_backfill-min-inject.pact` states the received wisdom:
;;
;;   "It is NOT conditional on the field being absent, because testing for absence is the thing
;;    Pact will not let us do on a typed row."
;;
;; THAT IS NOT TRUE. Read the row as an UNTYPED object and `contains` answers -- which is exactly
;; what `UR_FVT-RG|RpsGlobal` does, on these same five fields, on every call. Both passes here
;; SKIP any row that already carries the field and write only what is missing.
;;
;; THE CONSEQUENCE IS THE WHOLE POINT. An unconditional pass would reset a live DOMINANCE_SPLIT
;; lane's `epoch` to 0 and its splitees to BAR, and a staker's accrued `below-share` to 0.0 --
;; silently, and only on the lanes that matter. This pass cannot: it is idempotent in the strong
;; sense, order-independent, and safe to re-send at any time, for ever.
;;
;; ------------------------------------------------------------------------------------------
;; WINDOWED -- DRIVE IT UNTIL IT REPORTS ZERO
;; ------------------------------------------------------------------------------------------
;; `keys` is paid in full on every call; what the window bounds is the WRITES, and writes are what
;; exhaust a block. MEASURED in the REPL under the `table` gas model, on 383 rows of a faithful
;; twin of FVT|RPS|User (long Ouronet account keys, 8 fields): 69,491 gas cold, 57,231 on a
;; re-run. Against StoaChain's ~2,000,000 per transaction that is 3.5%, so the window of 500 below
;; covers the whole table today with two orders of magnitude to spare.
;;
;; The USER table is the one that grows with adoption. If it ever outgrows a transaction:
;;   send (0 500), then (500 500), then (1000 500) ... stop when it reports "0 of 0 row(s)".
;; An offset past the end is a clean no-op, so over-running costs gas and nothing else. A window
;; too LARGE fails loudly on block gas rather than half-backfilling in silence.
;;
;; ORDER DOES NOT MATTER, which is a property of the conditional skip rather than luck. It may run
;; before or after 14; a lane added by 14 is already correctly shaped and will be skipped. The only
;; hard requirement is AFTER transaction 04, which deploys the schema these fields belong to --
;; before it, the `update` would be rejected for schema mismatch against the OLD row shape, which
;; is loud and harmless.
;;
;; AND THERE IS NO UNSAFE WINDOW BEFORE IT RUNS. Every reader of these five fields is
;; `contains`-guarded (enforced by `_newcolumnsafety.py --check`), so an un-backfilled row reads as
;; its default rather than faulting. That is what lets this be a repair rather than a race --
;; unlike `min-inject`, whose un-migrated lanes were simply unusable until its pass had run.
;;
;; ------------------------------------------------------------------------------------------
;; SIGNING
;; ------------------------------------------------------------------------------------------
;; `acquire-module-admin` evaluates RPS's own governance -- `GOV` -> `GOV|RPS_ADMIN` ->
;; `enforce-guard GOV|MD_RPS`, the Demiurgoi keyset. The same signer as every other RPS admin op,
;; and no new authority is introduced by moving the logic out of the module: a direct table write
;; needs module admin, which is strictly MORE than an `AA_` needed.
;;
;; DIRECT WRITES BYPASS THE SECURE-GATED WU_/XI_ WRITERS, so this block does not inherit whatever
;; invariants those encode. That is acceptable here because the values written are constants, not
;; derived state -- there is no invariant to violate. Said explicitly rather than left implied,
;; per Sec 7.24.
;;
;; AFTERWARDS, both must report zero and the drift ledger must come back clean:
;;     python3 REPL/tools/_schemadrift.py --probe --only RPS
;;     python3 REPL/tools/_newcolumnsafety.py --probe && --check
;; ===========================================================================================

(namespace "ouronet-ns")

(acquire-module-admin RPS)

;;[1] FVT|T|RPS|Global -- epoch, below-dptf-id, above-dptf-id
(let*
    (
        (all:[string] (keys RPS.FVT|T|RPS|Global))
        (window:[string] (take 500 (drop 0 all)))
        (bar:string (U|CT.CT_BAR))
        (done:[integer]
            (map
                (lambda (k:string)
                    (if (contains "epoch" (read RPS.FVT|T|RPS|Global k))
                        0
                        (let
                            (
                                (_:string
                                    (update RPS.FVT|T|RPS|Global k
                                        { "epoch"          : 0
                                        , "below-dptf-id"  : bar
                                        , "above-dptf-id"  : bar
                                        }
                                    )
                                )
                            )
                            1
                        )
                    )
                )
                window
            )
        )
    )
    (format "Lane backfill: {} of {} row(s) in window [{}..{}) written; {} rows total."
        [(fold (+) 0 done) (length window) 0 500 (length all)])
)

;;[2] FVT|T|RPS|User -- last-epoch, below-share
(let*
    (
        (all:[string] (keys RPS.FVT|T|RPS|User))
        (window:[string] (take 500 (drop 0 all)))
        (done:[integer]
            (map
                (lambda (k:string)
                    (if (contains "last-epoch" (read RPS.FVT|T|RPS|User k))
                        0
                        (let
                            (
                                (_:string
                                    (update RPS.FVT|T|RPS|User k
                                        { "last-epoch"  : 0
                                        , "below-share" : 0.0
                                        }
                                    )
                                )
                            )
                            1
                        )
                    )
                )
                window
            )
        )
    )
    (format "User backfill: {} of {} row(s) in window [{}..{}) written; {} rows total."
        [(fold (+) 0 done) (length window) 0 500 (length all)])
)
