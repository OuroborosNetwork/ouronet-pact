;; ===========================================================================================
;; OURONET -- CREATE THE TWO CAPACITY-LEDGER TABLES.  *** RUN THIS LAST, after 07. ***
;; ===========================================================================================
;; NOT A MODULE DEPLOY. Two `create-table` forms and two admin acquisitions. Hand-written for
;; the same reason `Deploy/PureV53/02_MANUAL_create-vesta-emission-tables.pact` and
;; `Deploy/PureV51/02_MANUAL_create-ignis-distribution-tables.pact` were: the planner CANNOT
;; emit this.
;;
;; WHY THE PLANNER CANNOT, AND WHY `NEW_MODULES` IS THE WRONG TOOL HERE. In upgrade mode the
;; bundler comments out EVERY `create-table` in a module it believes is already live -- which
;; is correct for AQP-DOM's P|T / P|MT / DOM|T|Epoch and for DSP's nine, and WRONG for the two
;; tables this round adds. `NEW_MODULES` is per-MODULE: listing AQP-DOM or DSP there would
;; un-suppress ALL of their create-tables and abort the transaction on the first one that
;; already exists. So the two new tables come out into their own file, which is the repair the
;; last three rounds that added a table to a live module all took.
;;
;; Confirmed in the emitted round rather than assumed: `Deploy/PureV55/01_deploy.pact` and
;; `06_deploy.pact` carry every create-table commented out, including these two, which have
;; never existed on chain. `REPL/tools/_livetables.py --check` reported both as
;; `UNVERIFIED -- its create-table is suppressed and no probe covers it`, which is exactly the
;; shape V52 caught on `DOM|T|Epoch` before it shipped a module that would have loaded, passed
;; every signature check, and died on the first read of the history it exists to own.
;;
;; ORDER. AFTER both module batches: these forms name `ouronet-ns.AQP-DOM.DOM|T|Mint` and
;; `ouronet-ns.DSP.VestaForge|Ledger`, neither of which resolves until AcquisitionDominanceV2
;; (transaction 01) and DispenserV11 (transaction 06) are on chain. Last is therefore the only
;; safe position, and there is no deadline on the other side: both readers go through
;; `with-default-read`, so until this runs every ledger figure reads 0.0 rather than faulting,
;; and `URC_MintExpansion` / `URC_VestaForgeUplift` answer 1.0. The WRITES are what need the
;; table -- `WI_Mint` fires on the first dominance collect and `WI_VestaForgeLedger` on the
;; first forge, so send this before either happens. Both are user-driven, not scheduled, so
;; the window is as long as it takes to send one more transaction.
;;
;; SIGNING -- the namespace keyset AND the Demiurgoi keyset. `create-table` enforces the
;; owning module's admin, which `acquire-module-admin` grants for the forms that follow.
;;
;; ON FAILURE: this transaction is ATOMIC and there is nothing in it to lose. If either form
;; aborts with "table already exists" -- which can only mean it was created between this file
;; being written and being sent -- BOTH creates roll back and neither table is harmed. Delete
;; the offending line and re-send. (Contrast `PureV52/13`, whose header gave the same advice
;; while carrying three token issuances above the line that could abort; see
;; HOW-DEPLOY-ROUNDS-WORK.md 5c. The advice is only safe because this file holds nothing else.)
;;
;; AFTERWARDS, prove it rather than assume it:
;;     python3 REPL/tools/_livetables.py --probe     ;; records both as EXISTING
;;     python3 REPL/tools/_livetables.py --check     ;; must report 0 unverified
;;                                                   ;; and the two SHIPPING entries as STALE
;; ===========================================================================================

(namespace "ouronet-ns")

;; ------------------------------------------------------------------------------------------
;; 1] AQP-DOM.DOM|T|Mint -- the way IN. One row per reward TOKEN, keyed by the lane token id,
;;    aggregated over every lane that pays it. Carries base-paid (what the emission funded),
;;    bonus-minted (what the elite capacity multiplier added), below-minted and above-minted.
;;
;;    IT EXISTS BECAUSE NOTHING ELSE CAN SEE THE EXPANSION. A dominance collect BURNS the
;;    nominal lane amount and MINTS the elite-scaled pair, so the two sides are deliberately
;;    unequal -- and the burn and the two mints are DPTF supply movements on THREE DIFFERENT
;;    TOKENS. No supply figure anywhere separates `minted because it was earned` from `minted
;;    because the collector holds elite AURYN`. `URC_MintExpansion` is (base+bonus)/base, and
;;    the row is self-checking: below + above must equal base + bonus.
;;
;;    TOKEN-LEVEL AND NOT USER-LEVEL, deliberately: a per-user row would scale the ledger with
;;    stakers, which is the one thing this whole mechanic is built not to do.
(acquire-module-admin ouronet-ns.AQP-DOM)
(create-table ouronet-ns.AQP-DOM.DOM|T|Mint)

;; ------------------------------------------------------------------------------------------
;; 2] DSP.VestaForge|Ledger -- the way OUT. Single row. What each of the four forge doors has
;;    consumed (raw-burned, condensed-burned) and minted, per END FORM (plain, sleeping,
;;    frozen, blessed).
;;
;;    ALSO NOT DERIVABLE FROM SUPPLIES, and for the same reason one level down: each door burns
;;    ONE token and mints ANOTHER, so DPTF records the movements and loses the pairing. Native
;;    VESTA supply says how much exists, never how much of it exists because Raw was FROZEN at
;;    2.25x rather than spent plainly at 1:1 -- and the Sleeping and Frozen uplifts are exactly
;;    where native VESTA outruns the Primal that paid for it.
;;
;;    FOUR MINT COUNTERS AND NO STORED TOTAL: `URC_VestaForgeNativeMinted` sums them, because a
;;    fifth counter is a number that can disagree with the four.
;;
;;    The expansion coefficient the owner asked for is the PRODUCT of this file's two ledgers:
;;    AQP-DOM.URC_MintExpansion x DSP.URC_VestaForgeUplift.
(acquire-module-admin ouronet-ns.DSP)
(create-table ouronet-ns.DSP.VestaForge|Ledger)
