;; ============================================================================================
;;  PureV38 / 12 — THE NEW TABLE
;; ============================================================================================
;;
;; NOT A MODULE DEPLOY. One `create-table`, which `_deploybundle.py` cannot emit: the bundler
;; runs in UPGRADE mode, where every `create-table` is STRIPPED, because re-running one on an
;; existing table aborts the whole transaction.
;;
;; RUN THIS AFTER TRANSACTION 07 AND BEFORE THE FIRST `CC_IssueAgency`.
;;
;; `08_DSA.pact` declares `DSA|T|OperatorAgency` and transaction 07 carries the module with its
;; `create-table` stripped like every other, so without this line the table is DECLARED AND
;; NEVER CREATED and the first `CC_IssueAgency` dies on the write. `_livetables.py` flags it as
;; UNVERIFIED for exactly this reason -- a suppressed `create-table` needs evidence the table
;; already exists, and for a table invented this round there cannot be any.
;;
;; SEPARATE FROM THE BACKFILL (transaction 13) ON PURPOSE. The two were one file until
;; 2026-11-24, and merging them made the backfill UNTESTABLE: the REPL builds its tables from
;; the current schema, so this `create-table` aborts there, and a file that cannot be loaded in
;; the REPL cannot be executed by an assertion. Split, transaction 13 is run twice by
;; `Kursan/dsa-two-agencies.repl` <<2A-28>>..<<2A-31>> against POPULATED tables -- including a
;; live delegation pool, which is the row it could do damage to.
;;
;; SIGNING — the namespace keyset AND the Demiurgoi keyset. `create-table` enforces the owning
;; module's governance, which is why the explicit `acquire-module-admin` is here: signing the
;; keyset is NOT enough, the admin must be ACQUIRED. The first version of PureV2/15 omitted it
;; and failed on exactly that, and its REPL check missed it because `env-module-admin` GRANTS
;; admin outright -- verifying a permission with the thing that bypasses it proves nothing.
;; ============================================================================================

(namespace "ouronet-ns")

(acquire-module-admin ouronet-ns.AQP-DSA)
(create-table ouronet-ns.AQP-DSA.DSA|T|OperatorAgency)
