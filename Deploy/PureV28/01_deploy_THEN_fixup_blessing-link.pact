;; ═══════════════════════════════════════════════════════════════════════════
;;  PureV28 · REPAIR  —  blessing-link onto every existing DPTF.  CHAIN 0.
;;
;;  RUN THIS AFTER 01_deploy.pact — it writes a column that does not exist in
;;  the deployed schema until DPTF upgrades, and DPTF is in transaction 01.
;;  Nothing LATER in the round depends on it, so the window between 01 and this
;;  block is safe: see "WHY THE WINDOW IS SAFE" below.
;;
;;  NOT A MODULE FUNCTION, BY CANON (StoicSyntax-Prefixes.md §7.24, owner ruling
;;  2026-11-10): a one-shot migration added to a module is permanent dead
;;  surface on every chain it lives on, and Pact can never remove a definition
;;  from a deployed module. `coin`'s vault repair rides its upgrade the same
;;  way. RPS got a function instead and that cost a 725,729-gas cleanup
;;  transaction to undo. So this is a top-level block.
;;
;;  IT WORKS BECAUSE `acquire-module-admin` REACHES THE TABLE. The governance
;;  signature this transaction carries grants module admin for its remainder,
;;  so `keys`, `read` and `update` on DPTF's own table resolve from out here.
;;  Same mechanism PureV27's repair used on AQP-SCORE.
;;
;; ───────────────────────────────────────────────────────────────────────────
;;  WHY A BACKFILL AT ALL — because strictly, correctness does not need one.
;;
;;  `blessing-link` is a new field on `DPTF|PropertiesSchema`, and a field added
;;  to a DEPLOYED schema does not retroactively appear on existing rows. Nothing
;;  defaults an absent COLUMN — not `with-default-read`, which defaults an
;;  absent ROW, and not `try`, which does not catch it at all. Both measured;
;;  the 16h chain halt of 2026-11-09 is what taught it.
;;
;;  So `UR_Blessing` does not read it bare. It uses the field-list form that
;;  returns `{}` for an absent column and defaults to BAR in memory — the exact
;;  pattern `UR_Hibernation` has carried since 2026-08-28. THAT is what makes
;;  the deploy safe. This transaction is what makes the state EXPLICIT: every
;;  row carries the field, so "this token has no Blessed sibling" is a value on
;;  the row rather than the absence of one.
;;
;; ───────────────────────────────────────────────────────────────────────────
;;  MEASURED AGAINST MAINNET 2026-11-18, not inferred — three dirty reads:
;;
;;    (length (keys ouronet-ns.DPTF.DPTF|PropertiesTable))              -> 20
;;    (map (lambda (k:string)
;;           (contains "blessing-link"
;;             (read ouronet-ns.DPTF.DPTF|PropertiesTable k)))
;;         (keys ouronet-ns.DPTF.DPTF|PropertiesTable))                 -> 20x false
;;    (= {} (read ouronet-ns.DPTF.DPTF|PropertiesTable
;;                "OURO-8Nh-JO8JO4F5" ["blessing-link"]))               -> true
;;
;;  TWENTY ROWS. The whole sweep fits in one transaction with room to spare, so
;;  there is no pager and no cursor here — and if that table ever grows to where
;;  one transaction cannot hold it, this file must become a `Cp_`-shaped fed
;;  slice, not a bigger `map`.
;;
;;  The third read is the one worth keeping: it proves ON CHAIN, on a row that
;;  predates the field, that `(= {} (read ... ["blessing-link"]))` is `true`
;;  rather than an abort. That predicate is what `UR_Blessing` and the guard
;;  below both stand on, and until this read it was inherited from a 2026-08-28
;;  note about a different column.
;;
;; ───────────────────────────────────────────────────────────────────────────
;;  WHAT IT WRITES
;;
;;    every row whose `blessing-link` is ABSENT   ->  BAR  ("|")
;;    every row that already has one              ->  untouched
;;
;;  IDEMPOTENT, AND NOT MERELY "SET, NEVER TOGGLED". PureV27's repair was
;;  idempotent by writing a constant; this one is idempotent by ASKING FIRST,
;;  and the difference matters. By the time anyone re-runs it, a token may have
;;  been blessed — `VST|C_CreateBlessedLink` writes a real id into exactly this
;;  column — and a blanket `BAR` sweep would ERASE that link while leaving the
;;  Blessed token minted, supplied and orphaned from its parent. That is the
;;  V14 `AA_MigrateStreamEligible` failure (a re-run silently UN-latching an
;;  owner) in a worse form, because a latch can be re-set and a severed link
;;  cannot be told from a token that never had one.
;;
;;  The `if` is cheap and it is the only thing standing between "run twice" and
;;  a corrupted link table. It is correct to ask rather than to assume BECAUSE
;;  the absence is detectable — which the third dirty read above establishes.
;;
;;  Signing: the DPTF governance keyset (GOV|Demiurgoi).
;; ═══════════════════════════════════════════════════════════════════════════

(namespace "ouronet-ns")

(acquire-module-admin ouronet-ns.DPTF)

;;ONE PASS, DRIVEN BY THE TABLE'S OWN KEYS -- never by a hardcoded id list. A bare
;;`update` on a key that is not there aborts with a raw "No row found during update",
;;which is what a TYPO looks like and reads like a chain fault. Driving the write from
;;`keys` makes referencing a non-existent row impossible.
;;
;;THE ENFORCE IS LOUD ON PURPOSE. Having made the sweep typo-proof, the remaining way
;;for this to go wrong silently is to run against the wrong chain or before 01_deploy,
;;where it would find no rows, write nothing, and report success.
(let
    (
        (ids:[string] (keys ouronet-ns.DPTF.DPTF|PropertiesTable))
        (bar:string (ouronet-ns.U|CT.CT_BAR))
    )
    (enforce (> (length ids) 0)
        "No DPTF rows found -- this is the wrong chain, or DPTF did not deploy")
    (map
        (lambda (id:string)
            (if (= {} (read ouronet-ns.DPTF.DPTF|PropertiesTable id ["blessing-link"]))
                (update ouronet-ns.DPTF.DPTF|PropertiesTable id {"blessing-link": bar})
                (format "{} already carries a blessing-link -- left untouched" [id])))
        ids)
)

;; ═══════════════════════════════════════════════════════════════════════════
;;  WHY THE WINDOW IS SAFE — between 01_deploy.pact and this block.
;;
;;  In that window DPTF is live with the new field and every row lacks it. The
;;  ONLY reader of the column is `UR_Blessing`, which answers BAR for exactly
;;  that state; `URC_HasBlessing` and the `B|` arm of `URC_StakeTrueFungible-
;;  DptfMatchesPool` both go through it. No write path can run either, because
;;  the only writer is `XI_UpdateBlessing`, reached solely from
;;  `VST|C_CreateBlessedLink`, which does not exist on chain until 04_deploy
;;  carries VST and 08_deploy carries TS01-C2. So the window is not merely
;;  short, it is EMPTY of anything that could observe the difference.
;;
;;  VERIFY AFTERWARDS (read-only, /local, no signature):
;;
;;    (map (lambda (k:string)
;;           [k (contains "blessing-link"
;;                (read ouronet-ns.DPTF.DPTF|PropertiesTable k))])
;;         (keys ouronet-ns.DPTF.DPTF|PropertiesTable))
;;  -> every row `true`.  The column is PRESENT, not defaulted.
;;
;;    (map (lambda (k:string) [k (ouronet-ns.DPTF.UR_Blessing k)])
;;         (ouronet-ns.DPTF.UR_P-KEYS))
;;  -> every row "|" (BAR) -- unchanged from what the reader answered BEFORE
;;     this transaction, which is the point: the repair changes the STORAGE,
;;     never the ANSWER.
;; ═══════════════════════════════════════════════════════════════════════════
