;; ===========================================================================================
;; SPENT, AND CONVERTED TO THE CANONICAL FORM -- 2026-12-01.
;;
;; TWO things changed about this file and neither changes what it does.
;;
;; [1] IT HAS ALREADY RUN. `_schemadrift.py --probe` confirmed it against the live chain on
;;     2026-12-01: 14 of 14 FVT rows carry `stream-eligible`. Re-sending it is a
;;     no-op that costs gas. It is kept because deleting a spent repair deletes the only record
;;     that the repair happened.
;;
;; [2] IT NO LONGER CALLS A MODULE FUNCTION. `AQP-FVT.AA_MigrateStreamEligible` was DELETED from the
;;     module source, per StoicSyntax-Prefixes.md Sec 7.24 (owner ruling 2026-11-10, re-ruled
;;     2026-12-01): a one-shot backfill written as a `defun` is surface Pact can never remove,
;;     so it squats in module space for ever. The logic was moved HERE verbatim, as a top-level
;;     block under `acquire-module-admin` -- which is the form the ruling prescribes and the
;;     form every backfill in `Deploy/PureV52/` now uses.
;;
;; AND IT IS NOW CONDITIONAL, which the version below it was not. The prose further down says
;; absence cannot be tested on a typed row. That is wrong: read the row UNTYPED and `contains`
;; answers -- measured both ways. So this pass now SKIPS a row that already carries the field
;; instead of overwriting it, which removes the one real hazard the old wording warned about
;; ("re-running after customisation is destructive"). It is now safe to re-send, for ever.
;; ===========================================================================================
;; ---------------------------------------------------------------------------
;; OURONET INIT -- MANUAL step, hand-authored.
;; Label : backfill stream-eligible onto every pre-existing FVT
;;
;; RUN THIS IMMEDIATELY AFTER the deploy transaction carrying 05_FVT.pact,
;; and BEFORE any other transaction touches an FVT.
;;
;; THIS FILE IS NOT GENERATED -- same reason as its sibling
;; 00_MANUAL_backfill-drift-locked.pact. _deploybundle.py knows it by name.
;;
;; ---------------------------------------------------------------------------
;; WHAT IT DOES
;;
;; The 2026-10-25 (V14) round added `stream-eligible:bool` to
;; FVT|Schema -- the one-way latch an FVT owner sets, after proving
;; every enabled member is drift-locked, to be allowed to open TIME-STREAMED
;; injects. An FVT issued from this round on is born carrying `false`. Every FVT
;; written BEFORE this round has no such field, and this gives them one.
;;
;; Same Pact detail as the sibling: `with-default-read` defaults an absent ROW,
;; not an absent FIELD, and the RewardAggregate readers bind the whole row -- so
;; an un-migrated FVT faults on ordinary inject/collect traffic.
;;
;; ---------------------------------------------------------------------------
;; FALSE IS BOTH THE SAFE DEFAULT AND THE CORRECT GRANDFATHERING
;;
;; An un-latched FVT cannot open a NEW stream. Streams ALREADY RUNNING when this
;; round lands keep dripping untouched, because the drip (XI_ReleaseStream) is
;; driven by the release path and is NOT gated by FVT|C>INJECT-STREAM. That is
;; deliberate: halting a live vesting schedule would strand tokens already in
;; AQP|SC_NAME custody, owed to stakers, with no path out. Owners of such FVTs
;; latch when convenient; until they do, they inject instantly instead, which
;; fixes staleness inline and needs no latch.
;;
;; ---------------------------------------------------------------------------
;; RE-RUNNING LATER IS DESTRUCTIVE -- it writes `false` unconditionally, so a
;; second run would silently UNLATCH an FVT whose owner had already latched it.
;; Run once, here, before the surface is open to owners.
;;
;; ---------------------------------------------------------------------------
;; SIGNING
;;
;; GOV|FVT_ADMIN -- the Demiurgoi keyset. Same shape as AA_MigrateMinInject (which is
;; RPS-side); this one is AQP-FVT's because FVT|Schema is AQP-FVT's table.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")


(acquire-module-admin ouronet-ns.AQP-FVT)

(let*
    (
        (all:[string] (keys ouronet-ns.AQP-FVT.FVT|T))
        (done:[integer]
            (map
                (lambda (k:string)
                    (if (contains "stream-eligible" (read ouronet-ns.AQP-FVT.FVT|T k))
                        0
                        (let
                            (
                                (_:string
                                    (update ouronet-ns.AQP-FVT.FVT|T k
                                        { "stream-eligible" : false }
                                    )
                                )
                            )
                            1
                        )
                    )
                )
                all
            )
        )
    )
    (format "stream-eligible backfill: {} of {} row(s) written."
        [(fold (+) 0 done) (length all)])
)
