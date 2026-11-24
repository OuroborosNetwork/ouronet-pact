;; ============================================================================================
;;  PureV38 / 12 — THE NEW TABLE, AND THE BACKFILL FOR THE NEW COLUMNS
;; ============================================================================================
;;
;; NOT A MODULE DEPLOY. One `create-table` and two row sweeps. Hand-written, because neither is
;; something `_deploybundle.py` can emit: the bundler runs in UPGRADE mode, where every
;; `create-table` is stripped (re-running one aborts the whole transaction), and a backfill is a
;; data repair that no module definition describes.
;;
;; RUN THIS AFTER TRANSACTIONS 01..11 AND BEFORE ANY AGENCY IS OPENED.
;;
;; ------------------------------------------------------------------------------------------
;;  1. DSA|T|OperatorAgency — A GENUINELY NEW TABLE
;; ------------------------------------------------------------------------------------------
;; `08_DSA.pact` declares it and `create-table` is stripped from transaction 07 like every
;; other, so without this line the table is DECLARED AND NEVER CREATED and the first
;; `CC_IssueAgency` dies on the write. `_livetables.py` flagged it as UNVERIFIED for exactly
;; this reason -- a suppressed create-table needs evidence the table exists, and for a table
;; invented three hours ago there cannot be any.
;;
;; ------------------------------------------------------------------------------------------
;;  2. THE BACKFILL — AND WHY IT IS NOT OPTIONAL EVEN THOUGH EVERY READER DEFAULTS
;; ------------------------------------------------------------------------------------------
;; `AQP|T|Pool` gained delegation-fvt / delegation-operator / delegation-floor and
;; `DSA|T|Agency` gained closed / display-name. Existing rows carry NO SUCH FIELD, and
;; `with-default-read` defaults an absent ROW, not an absent FIELD -- the trap CLAUDE.md records.
;;
;; Every reader added this round is written with `with-default-read` precisely so the system is
;; correct BEFORE this transaction runs. So why run it at all? Because a defaulting reader
;; protects READS and nothing else: the first `update` that touches one of these rows writes a
;; partial object into a row the schema says has more fields, and a later full-row `read` --
;; which `UR_DSA-AGN|*`'s siblings do -- then fails on a row that looked fine for weeks. The
;; backfill makes the stored shape match the declared shape, which is the only state in which
;; those two classes of reader agree.
;;
;; IT IS IDEMPOTENT. Writing the same defaults twice is a no-op in effect, so a partial run can
;; simply be repeated.
;;
;; ------------------------------------------------------------------------------------------
;;  SIGNING — the namespace keyset AND the Demiurgoi keyset.
;; ------------------------------------------------------------------------------------------
;; `create-table` enforces the owning module's governance, which is why the explicit
;; `acquire-module-admin` is here: signing the keyset is NOT enough, the admin must be ACQUIRED.
;; The first version of PureV2/15 omitted it and failed on exactly that, and its REPL check
;; missed it because `env-module-admin` GRANTS admin outright -- verifying a permission with the
;; thing that bypasses it proves nothing.
;; ============================================================================================

;; --- 1. the new reuse index -----------------------------------------------------------------
(acquire-module-admin ouronet-ns.AQP-DSA)
(create-table ouronet-ns.AQP-DSA.DSA|T|OperatorAgency)

;; --- 2a. every existing pool becomes an explicit ORDINARY pool ------------------------------
;; BAR / BAR / 0.0 is what "not a delegation pool" means, and is exactly what the readers
;; already default to -- so this writes the current truth down rather than changing anything.
(acquire-module-admin ouronet-ns.AQP-POOL)
(let ((bar:string (ouronet-ns.AQP-POOL.CT_Bar)))
  (map
    (lambda (k:string)
      (update ouronet-ns.AQP-POOL.AQP|T|Pool k
        { "delegation-fvt"      : bar
        , "delegation-operator" : bar
        , "delegation-floor"    : 0.0 }))
    (keys ouronet-ns.AQP-POOL.AQP|T|Pool)))

;; --- 2b. every existing agency becomes explicitly OPEN and unnamed --------------------------
;; `closed false` is the truth for every agency admitted before this round -- the field did not
;; exist and none of them has been wound down. `display-name` BAR means "derive the label from
;; the triplet's rung stem", which is what the UI already did on its own.
(acquire-module-admin ouronet-ns.AQP-DSA)
(let ((bar:string (ouronet-ns.AQP-DSA.CT_Bar)))
  (map
    (lambda (k:string)
      (update ouronet-ns.AQP-DSA.DSA|T|Agency k
        { "closed"       : false
        , "display-name" : bar }))
    (keys ouronet-ns.AQP-DSA.DSA|T|Agency)))
