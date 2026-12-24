;; ---------------------------------------------------------------------------
;; PureV80 · STEP 11 · CREATE THE TWO ALLOCATION TABLES
;;
;; ONE TRANSACTION, AND THE BACKFILL IS A SEPARATE STEP ON PURPOSE -- see below,
;; because this is the OPPOSITE choice from PureV76's `03b` and the reason matters.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHY A SEPARATE FILE AT ALL
;; ──────────────────────────────────────────────────────────────────────────────
;; `_deploybundle.py` suppresses `create-table` per MODULE, not per TABLE. AQP-SCORE
;; is live, so ALL of its `create-table` forms are emitted COMMENTED OUT -- including
;; the two new ones, which have never existed:
;;
;;     (create-table SCR|T|DebAllocation)      ;; new in V80
;;     (create-table SCR|T|BoostAllocation)    ;; new in V80
;;
;; Precedent, three times: `RPS.FVT|T|RPS|Lanes` + `FVT|T|ScoreEntities` (V76),
;; `RPS.FVT|T|RPS|LegWeight` (V68), `AQP-FVT.FVT|T|FarmTemplateBoost` (V51).
;;
;; `acquire-module-admin` IS REQUIRED. A top-level `create-table` on another
;; module's table in a LATER transaction aborts with
;;     Module admin necessary for operation but has not been acquired: AQP-SCORE
;; It is NOT required when the `create-table` rides in the same transaction as the
;; module definition, which is why the generated files never carry it.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHY THE BACKFILL IS **NOT** IN THIS TRANSACTION
;; ──────────────────────────────────────────────────────────────────────────────
;; V76 put its backfill in the same transaction as its `create-table`s, and that was
;; right THERE: those indexes could be derived ON CHAIN from tables the same module
;; owned, in one scan, and an empty index would have read as "this farm employs
;; nobody" -- a silent wrong answer.
;;
;; Here neither condition holds.
;;
;; 1. AN EMPTY ALLOCATION IS A CORRECT, SAFE STATE. It reads as "DEB applies to
;;    nothing", so an un-backfilled account is UNBOOSTED, never mis-boosted. The
;;    failure mode is a visibly smaller score, not a wrong divisor. Contrast V76,
;;    where an empty index made `URC_InjectDenominatorFresh` fold to 0.0 and an
;;    inject divide by zero with the money going to escrow.
;;
;; 2. `SCR|T|UserScore` IS KEYED <account>|<pool>|<score> AND HAS NO ENUMERATOR.
;;    It cannot be walked cheaply from inside a transaction -- which is the whole
;;    reason this design exists. The backfill is therefore built OFF CHAIN, from a
;;    `/local` sweep, and emitted as explicit writes.
;;
;; THE BACKFILL IS STEP 12b, generated at send time under administrative pause, so
;; the sweep that produces it sees a chain nobody is writing to. Scan, generate,
;; send; the window is the write, not the read.
;;
;; ORDER: AFTER the transaction that deploys AQP-SCORE, BEFORE anything that stakes.
;; Auto-population fills slots on every stake, so a stake landing before these tables
;; exist aborts with `Table not found` -- loudly, which is the safe direction.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

(acquire-module-admin ouronet-ns.AQP-SCORE)

;;1] THE DEB ALLOCATION — one row per account, 50 slots, capacity = 1 + small Elite tier.
(create-table ouronet-ns.AQP-SCORE.SCR|T|DebAllocation)

;;2] THE BOOSTER ALLOCATION — one row per (account, boost-class), 7 slots, flat.
(create-table ouronet-ns.AQP-SCORE.SCR|T|BoostAllocation)

;;3] EVIDENCE, IN THE SAME TRANSACTION THAT CREATES THEM. `describe-table` on a table
;;   that does not exist aborts, so these two lines are the proof the step did what it
;;   says -- and they fail the transaction rather than reporting a comforting nothing.
(describe-table ouronet-ns.AQP-SCORE.SCR|T|DebAllocation)
(describe-table ouronet-ns.AQP-SCORE.SCR|T|BoostAllocation)

;; ---------------------------------------------------------------------------
;; APPENDED 2026-12-23 — THE ELITE ORCHESTRATION SWITCH TABLE
;;
;; `ELITE|T|Orchestration` is new in V80 and ELITE is live, so its `create-table`
;; is emitted COMMENTED OUT for exactly the reason given at the top of this file.
;; It holds ONE row and ONE boolean: whether TS01-C1's generic true-fungible client
;; ops refuse an Elite-Auryn id and redirect to TS02-C4.
;;
;; IT MUST EXIST BEFORE THE SWITCH IS THROWN, and the switch is thrown in step 13 --
;; not here. `UR_OrchestrationLive` reads it with `with-default-read` and answers
;; FALSE on an absent row, so between this transaction and step 13 the behaviour is
;; unchanged: the generic doors stay open and nothing has been redirected yet.
;; That window is deliberate. TS02-C4 lands in step 01; arming the guard before the
;; module it names is reachable would make Elite-Auryn unmovable for the length of
;; the round, including by the round's own init.
;; ---------------------------------------------------------------------------
;; NOTE 2026-12-24 -- this block used to open `(begin-tx)` and close `(commit-tx)`, and
;; it used BARE module/table names. Both are REPL-only habits and both are fatal here.
;; `begin-tx` is a REPL native with no on-chain equivalent: with a namespace in scope the
;; evaluator reads it as a MODULE REFERENCE and the transaction dies with
;;     Cannot find module: ouronet-ns.begin-tx
;; which is what step 11 did on the first send attempt. A deploy FILE is already exactly
;; one transaction -- there is no second transaction to open, so the three statements
;; below simply continue this one.
(acquire-module-admin ouronet-ns.ELITE)
(create-table ouronet-ns.ELITE.ELITE|T|Orchestration)
(describe-table ouronet-ns.ELITE.ELITE|T|Orchestration)
