;; ===========================================================================================
;; SPENT, AND CONVERTED TO THE CANONICAL FORM -- 2026-12-01.
;;
;; TWO things changed about this file and neither changes what it does.
;;
;; [1] IT HAS ALREADY RUN. `_schemadrift.py --probe` confirmed it against the live chain on
;;     2026-12-01: 31 of 31 score rows carry `drift-locked`. Re-sending it is a
;;     no-op that costs gas. It is kept because deleting a spent repair deletes the only record
;;     that the repair happened.
;;
;; [2] IT NO LONGER CALLS A MODULE FUNCTION. `AQP-SCORE.AA_MigrateDriftLocked` was DELETED from the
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
;; Label : backfill drift-locked onto every pre-existing score
;;
;; RUN THIS IMMEDIATELY AFTER the deploy transaction carrying 02_SCORE.pact,
;; and BEFORE any other transaction touches a score.
;;
;; THIS FILE IS NOT GENERATED. _deploybundle.py emits MODULE deploys; it has no
;; way to know that a schema gained a field and that live rows therefore need a
;; pass. It knows this file by name (KEEP) and will not report it as an orphan.
;;
;; ---------------------------------------------------------------------------
;; WHAT IT DOES
;;
;; The 2026-10-25 (V14) round added `drift-locked:bool` to SCR|Schema -- the
;; permanent "this score cannot drift" latch that a streaming FVT requires of
;; every member. A score issued from this round on is born carrying `false`,
;; because UDC_SCR|Schema now supplies it. Every score written BEFORE this round
;; has no such field, and this transaction is what gives them one.
;;
;; ---------------------------------------------------------------------------
;; WHY A PASS, AND NOT A DEFAULTING READ
;;
;; `with-default-read` supplies its default when the ROW is absent. It does NOT
;; supply per-field defaults for a row that exists but predates a field. A
;; pre-round score row exists; it is simply missing a key. Worse than the new
;; reader faulting: UR_SCR|Score... readers that bind the whole row fault on
;; ORDINARY traffic -- a stake, an unstake, a collect -- not merely on anything
;; asking about the new field. There is no window in which the system is merely
;; degraded: it is either migrated or those scores are unusable.
;;
;; ---------------------------------------------------------------------------
;; FALSE IS THE SAFE DEFAULT, AND THE DIRECTION MATTERS
;;
;; `false` means "not yet proven drift-proof", which costs an owner exactly one
;; deliberate AQP-SCR|C_LockScoreDrift call. Defaulting `true` would assert a
;; property nothing has checked, on scores that may well carry deb-boost or a
;; boost-class link -- and because the latch is ONE-WAY, a wrong `true` is
;; permanent and unfixable.
;;
;; ---------------------------------------------------------------------------
;; THE ORDER IS LOAD-BEARING -- AND RE-RUNNING LATER IS DESTRUCTIVE
;;
;; This pass writes `false` UNCONDITIONALLY. It cannot test whether a typed field
;; is absent on a row, because Pact will not let it ask. So re-running it AFTER
;; an owner has locked a score would silently UNLOCK that score -- which is
;; precisely the one-way contract the latch exists to provide, broken by its own
;; migration. Run it ONCE, here, before the surface is open to owners.
;;
;; ---------------------------------------------------------------------------
;; SCALE
;;
;; AA_ (doubled) because it walks every score via `keys` -- a heavy scan. At
;; current score counts one transaction covers it. If the table ever outgrows a
;; single transaction this needs a paginated twin; the symptom would be this
;; transaction exceeding the block gas limit, which is a loud failure rather
;; than a silent partial, so it cannot half-migrate without telling you.
;;
;; ---------------------------------------------------------------------------
;; SIGNING
;;
;; GOV|AQP-SCORE_ADMIN -- the Demiurgoi keyset. Same signer as any other
;; AQP-SCORE admin op.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")


(acquire-module-admin ouronet-ns.AQP-SCORE)

(let*
    (
        (all:[string] (keys ouronet-ns.AQP-SCORE.SCR|T|Score))
        (done:[integer]
            (map
                (lambda (k:string)
                    (if (contains "drift-locked" (read ouronet-ns.AQP-SCORE.SCR|T|Score k))
                        0
                        (let
                            (
                                (_:string
                                    (update ouronet-ns.AQP-SCORE.SCR|T|Score k
                                        { "drift-locked" : false }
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
    (format "drift-locked backfill: {} of {} row(s) written."
        [(fold (+) 0 done) (length all)])
)
