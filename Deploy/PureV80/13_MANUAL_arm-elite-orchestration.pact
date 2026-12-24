;; ---------------------------------------------------------------------------
;; PureV80 · STEP 13 · ARM THE ELITE-AURYN REDIRECT
;;
;; THIS MUST BE THE LAST TRANSACTION OF THE ROUND. One line, and the ordering is
;; the entire content of this file.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHAT IT DOES
;; ──────────────────────────────────────────────────────────────────────────────
;; Sets `ELITE|T|Orchestration.live` true. From that instant TS01-C1's generic
;; true-fungible client ops -- DPTF|C_Transfer, C_BulkTransfer, C_Mint, C_Burn,
;; C_Wipe, C_WipeSlim, C_Transmute -- REFUSE an Elite-Auryn class token and name
;; `TS02-C4::ELITE|C_*` in the refusal.
;;
;; The redirect exists because the Elite-DEB tier multiplies every score an account
;; has allocated its DEB to, and that multiplier is read LIVE by the formula but
;; BAKED into each stored deb-score. A generic transfer moves the tier and leaves
;; the weights behind. Until V80 an inject found them by SCANNING, at 2,115,859 gas
;; on a 220-member farm; the scan is deleted, so the propagation has to be eager,
;; and TS02-C4 is where it lives.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHY IT IS A SWITCH AND NOT AN UNCONDITIONAL `enforce`
;; ──────────────────────────────────────────────────────────────────────────────
;; TS01-C1 is STAGE 1 and TS02-C4 is STAGE 2. The guard therefore necessarily lands
;; BEFORE the module it redirects to exists -- in this round, several transactions
;; before. An unconditional refusal would make every Elite-Auryn movement impossible
;; for the length of the round, INCLUDING the ones the round's own init performs,
;; and would brick every Stage-1-only REPL fixture (nineteen suites went BROKEN on
;; seeding transfers that run before any score exists to protect; that is how this
;; was found).
;;
;; `UR_OrchestrationLive` reads the row with `with-default-read` and answers FALSE
;; on an absent one, so the behaviour between step 01 and here is unchanged: the
;; generic doors stay open and nothing has been redirected yet.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; PRECONDITIONS -- CHECK THEM, DO NOT ASSUME THEM
;; ──────────────────────────────────────────────────────────────────────────────
;;   1. `ouronet-ns.TS02-C4` is on chain          (step 01)
;;   2. `ELITE|T|Orchestration` exists            (step 11)
;;   3. TS02-C4's `P|A_Define` has run, so RPS accepts it as an IMC caller --
;;      without that seat every ELITE|C_* door computes the transfer and then dies
;;      on the resettle, which aborts the whole transaction. Nothing is corrupted,
;;      but the operation becomes IMPOSSIBLE, and the error a reader sees names a
;;      guard rather than a missing registration.
;;
;; Verify 1 and 3 before sending:
;;     (describe-module "ouronet-ns.TS02-C4")
;;     (ouronet-ns.TS02-C4.ELITE|C_ResettleScores "<any account>")   ;; /local
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; THE REVERSE IS THE RECOVERY HATCH
;; ──────────────────────────────────────────────────────────────────────────────
;; `(ouronet-ns.ELITE.A_SetOrchestrationLive false)` restores the previous
;; behaviour in one transaction. That is a WORSE world -- Elite-Auryn moves again
;; through a surface that cannot resettle, and scores go back to needing a repair
;; pass that no longer exists -- which is exactly why it is reachable deliberately
;; and not by accident.
;; ---------------------------------------------------------------------------
;; NOTE 2026-12-24 -- this file used to be wrapped in `(begin-tx)` / `(commit-tx)` and
;; to assert with `(expect ...)`. ALL THREE ARE REPL NATIVES WITH NO ON-CHAIN EQUIVALENT.
;; A deploy file IS one transaction, so there is nothing to open or commit; and with a
;; namespace in scope the evaluator reads `begin-tx` as a module reference, so the
;; transaction dies with `Cannot find module: ouronet-ns.begin-tx` -- which is exactly
;; how step 11 failed on the first send attempt.
;;
;; `expect` has the subtler trap: it is the REPL's ASSERTION, and the on-chain way to
;; say the same thing is `enforce`. They are not interchangeable in kind -- `expect`
;; records a test result, `enforce` ABORTS THE TRANSACTION. Here abort is what is
;; wanted, which is the whole point of putting the check in the same transaction as
;; the write: a switch that silently failed to arm must not look like a success.
(namespace "ouronet-ns")

(ouronet-ns.ELITE.A_SetOrchestrationLive true)

;; EVIDENCE IN THE SAME TRANSACTION, so a silent no-op cannot look like a success.
;; If the write did not take, this rolls the whole transaction back.
(enforce (ouronet-ns.ELITE.UR_OrchestrationLive)
  "V80 step 13: ELITE orchestration did NOT arm -- the redirect is still open")
