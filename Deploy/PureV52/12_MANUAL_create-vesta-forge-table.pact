;; ===========================================================================================
;; OURONET -- CREATE THE VESTAFORGE CONFIG TABLE.  *** RUN THIS TWELFTH, after 11. ***
;; ===========================================================================================
;; NOT A MODULE DEPLOY. One `create-table` form and one admin acquisition. Hand-written for the
;; same reason `Deploy/PureV51/02_MANUAL_create-ignis-distribution-tables.pact` and
;; `Deploy/PureV48/02_MANUAL_create-ouro-emission-tables.pact` were: the planner CANNOT emit it.
;;
;; WHY THE PLANNER CANNOT. In upgrade mode it comments out every `create-table` in a module it
;; believes is already live. For DSP that is CORRECT for seven of its eight tables -- P|T, P|MT,
;; OuroEmission, OuroEmission|Cursor and the three IgnisDistribution tables are all on chain,
;; confirmed by `_livetables.py --probe` -- and WRONG for the one table DispenserV8 adds.
;; Putting DSP in the bundler's `NEW_MODULES` would un-suppress all eight and abort the whole
;; transaction on the first one that already exists, so the new table ships separately.
;;
;; (AQP-DOM is the OTHER half of this round's table problem and is handled the opposite way:
;; it is a module that has never been deployed at all, so all three of its tables are new and
;; it belongs in `NEW_MODULES`. One new module, one new table on a live module -- two different
;; repairs, and using either one for the other case breaks the round.)
;;
;; ORDER IS NOT OPTIONAL. This form names `ouronet-ns.DSP.VestaForge|Config`, which does not
;; resolve until DispenserV8 is on chain, and DSP ships in transaction 10 -- the last module
;; transaction of this round. Run this after 11.
;;
;; BEFORE ANY FORGE DOOR IS REACHABLE, which is weaker than the IgnisDistributor's constraint
;; and worth stating anyway. `UEV_VestaForgeConfigured` is a `with-default-read`, so a MISSING
;; table is not a catchable error but an ABSENT ROW is handled -- every door refuses with
;; "The VESTA forge is not configured -- A_SetVestaTokens must run first" until
;; `A_SetVestaTokens` has run. So the window between this file and the config transaction is
;; safe; the window before this file is not.
;;
;; SIGNING -- the namespace keyset AND the Demiurgoi keyset. `create-table` enforces the owning
;; module's admin, which `acquire-module-admin` grants for the form that follows.
;;
;; IF THE FORM ABORTS with "table already exists", it was created between this file being
;; written and being sent. Nothing else in this file needs changing; drop it and move on.
;;
;; AFTERWARDS, prove it rather than assume it:
;;     python3 REPL/tools/_livetables.py --probe     ;; records it as EXISTING
;;     python3 REPL/tools/_livetables.py --check     ;; must report 0 unverified, and will
;;                                                  ;; report the SHIPPING entry as STALE --
;;                                                  ;; delete it, that is the queue expiring
;;                                                  ;; as designed
;; ===========================================================================================

(namespace "ouronet-ns")

(acquire-module-admin DSP)

;; The forge's single config row, keyed by VESTA-FORGE|CONFIG-KEY = "vesta". Holds the four
;; VESTA token ids -- primal (the dominance-split lane's reward token), raw and condensed (what
;; a collect pays out and what the forge consumes) and native (the only token the forge mints).
;; A TABLE and not four defconsts because a DPTF id embeds 12 characters of a block hash and so
;; is not knowable until the token is issued; literals would mean redeploying DSP afterwards.
(create-table DSP.VestaForge|Config)
