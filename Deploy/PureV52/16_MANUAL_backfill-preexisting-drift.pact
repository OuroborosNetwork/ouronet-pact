;; ===========================================================================================
;; OURONET -- BACKFILL THE FOUR PRE-EXISTING SCHEMA DRIFTS.
;; *** RUN THIS SIXTEENTH. It depends on nothing in this round -- any position is correct. ***
;; ===========================================================================================
;; This transaction has NOTHING to do with the dominance lane. It repairs four drifts that have
;; been live for weeks or months, found by `REPL/tools/_schemadrift.py --probe` on 2026-12-01 --
;; the first time anything in this repository asked the question the owner's canon demands:
;;
;;   "im sure there might be something forgotten still existing that we have forgotten to
;;    backfill, since we never handled under this absolute assumption i just told you about."
;;                                                                        -- owner, 2026-12-01
;;
;; There was. 247 tables probed across 63 modules; six drifted. Two are this round's own and are
;; repaired by transaction 15. The other four are these, and THREE OF THEM ARE LIVE BREAKAGE,
;; not latent risk -- a typed full-row read of a row missing a field does not degrade, it aborts.
;;
;; ------------------------------------------------------------------------------------------
;; WHAT IS BROKEN, MEASURED AGAINST THE CHAIN
;; ------------------------------------------------------------------------------------------
;; [1] DALOS|GasManagementTable  1 row  `account-creation-stoa` missing
;;     Added 2026-11-xx with the account-creation STOA toggle. NOT live breakage: the one reader
;;     (`UR_AccountCreationStoa`) already binds the row UNTYPED and `contains`-guards the field --
;;     it is the function whose own @doc records that four other idioms were tried and all four
;;     faulted. It also records WHY no backfill was written: `DALOS|C>TOGGLE-ACCOUNT-CREATION-
;;     STOA` enforces `(!= toggle (UR_AccountCreationStoa))`, so the only public writer runs
;;     THROUGH the broken read and a migration "could not come first". Under the canon that is
;;     not an argument for leaving the row mis-shaped; it is an argument for writing it from
;;     OUTSIDE the module, which is what this does.
;;
;; [2] DEMIPAD|T|Properties      1 row  `resident-wstoa`, `resident-sstoa` missing
;;     LIVE BREAKAGE. `UR_LaunchpadState` is declared
;;     `:object{DemiourgosLaunchpadV3.DEMIPAD|Properties}` and returns a bare full `read`. A
;;     typed return over a row short two fields fails the typecheck, so `UR_LaunchpadState` and
;;     the four readers built on it (`UR_DirectInjection`, `UR_WSTOA`, `UR_SSTOA`, `UR_OURO`)
;;     abort on the live row. Key = "Launchpad-Properties".
;;
;; [3] DEMIPAD|T|Ledger          2 rows `total-wstoa-raised`, `total-sstoa-raised`,
;;                                      `funds-wstoa`, `funds-sstoa`, `iz-sstoa` missing
;;     LIVE BREAKAGE, same shape: `UR_AssetState` is typed `:object{DEMIPAD|Holdings}`, and the
;;     five per-field readers `at` an explicit projection, which throws on an absent column.
;;     Keys = "SPARK-6B42e2_oW8j0", "STOICPAY-64EvuR4kgZHd" -- two live launchpad sales.
;;
;; [4] STOAICO|T|User           33 of 34 rows  `last-collected-round` missing
;;     LIVE BREAKAGE. The #1C per-round collect gate added the field; the one row that HAS it was
;;     inserted after that upgrade. `UR_User0` binds the whole row with `with-read` and the
;;     straggler scan runs `(where "last-collected-round" ...)` over a `select` -- both abort on
;;     the other 33. This is the SECOND half of a repair whose first half shipped: the General row
;;     got `distribution-round` / `zombie-rewards` on 2026-10-12 and the USER rows were missed.
;;
;; ------------------------------------------------------------------------------------------
;; THE VALUES, AND WHY EACH IS THE ONE A FRESH ROW WOULD CARRY
;; ------------------------------------------------------------------------------------------
;;   account-creation-stoa  false   The field's own @doc: "Default FALSE (onboarding is free)."
;;   resident-wstoa/sstoa     0.0   No deposit path could ever have credited them -- every write
;;                                  to them is a partial `update` that would have CREATED the
;;                                  field, and the probe says it does not exist. So 0.0 is not a
;;                                  default standing in for an unknown; it is the measured value.
;;   total-*-raised, funds-*  0.0   `XI_RegisterAsset` inserts all seven money fields at 0.0.
;;   iz-sstoa               false   Same insert: `false false` for the two currency flags.
;;   last-collected-round       0   `UR_User5`'s own documented default, and the live vault
;;                                  `distribution-round` reads 0 (probed) -- so 0 makes all 34
;;                                  rows uniform and leaves the collect gate `(< 0 0)` shut for
;;                                  everyone until the first A_Inject opens round 1, which is
;;                                  exactly the state the one post-upgrade row is already in.
;;                                  It does NOT hand anyone a free collect: the payout is
;;                                  RPS-derived, and the round counter only rate-limits it.
;;
;; ------------------------------------------------------------------------------------------
;; NO MODULE FUNCTION, NO REDEPLOY OF DALOS / DEMIPAD
;; ------------------------------------------------------------------------------------------
;; StoicSyntax-Prefixes.md Sec 7.24, owner ruling 2026-11-10 and re-ruled 2026-12-01:
;;
;;   "migration always is done by aquiring module admin, and writing directly at the table level
;;    whatever there is that needs writing. this is cannon ... because thats a one time fix, and
;;    we dont need to waste module space for this."
;;
;; That ruling is what makes this transaction possible AT ALL. Written as module functions these
;; four repairs would have dragged DALOS into the round -- and DALOS declares OuronetPolicyV2,
;; OuronetDalosV3 and OuronetConstantsV2, so the interface cascade would have reached most of the
;; tree. A top-level block needs no new code on chain, so the blast radius is four tables and
;; thirty-seven rows.
;;
;; ALL THREE MODULES SHARE ONE GOVERNANCE KEYSET -- `(GOV|Demiurgoi)`, via `GOV|MD_DALOS`,
;; `GOV|MD_DEMIPAD` and `GOV|MD_STOAICO` -- so one signature covers all three
;; `acquire-module-admin` calls and they belong in one transaction. Verified in the REPL that
;; several module admins coexist in a single transaction.
;;
;; CONDITIONAL, so re-sending is free and cannot clobber a real value. Every pass reads the row
;; UNTYPED and skips it when `contains` says the field is already there.
;;
;; DIRECT WRITES BYPASS THE SECURE-GATED WRITERS, so no invariant those encode is applied here.
;; Acceptable because every value written is a constant birth-default, not derived state.
;;
;; AFTERWARDS -- the probe must come back with ZERO drifted tables outside RPS:
;;     python3 REPL/tools/_schemadrift.py --probe
;;     python3 REPL/tools/_schemadrift.py --check
;; ===========================================================================================

(namespace "ouronet-ns")

(acquire-module-admin DALOS)
(acquire-module-admin DEMIPAD)
(acquire-module-admin STOAICO)

;;[1] DALOS|GasManagementTable -- account-creation-stoa
(let*
    (
        (all:[string] (keys DALOS.DALOS|GasManagementTable))
        (done:[integer]
            (map
                (lambda (k:string)
                    (if (contains "account-creation-stoa"
                            (read DALOS.DALOS|GasManagementTable k))
                        0
                        (let
                            (
                                (_:string
                                    (update DALOS.DALOS|GasManagementTable k
                                        { "account-creation-stoa" : false }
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
    (format "DALOS|GasManagementTable: {} of {} row(s) written."
        [(fold (+) 0 done) (length all)])
)

;;[2] DEMIPAD|T|Properties -- resident-wstoa, resident-sstoa
(let*
    (
        (all:[string] (keys DEMIPAD.DEMIPAD|T|Properties))
        (done:[integer]
            (map
                (lambda (k:string)
                    (if (contains "resident-wstoa"
                            (read DEMIPAD.DEMIPAD|T|Properties k))
                        0
                        (let
                            (
                                (_:string
                                    (update DEMIPAD.DEMIPAD|T|Properties k
                                        { "resident-wstoa" : 0.0
                                        , "resident-sstoa" : 0.0
                                        }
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
    (format "DEMIPAD|T|Properties: {} of {} row(s) written."
        [(fold (+) 0 done) (length all)])
)

;;[3] DEMIPAD|T|Ledger -- total-wstoa-raised, total-sstoa-raised, funds-wstoa, funds-sstoa,
;;                        iz-sstoa
(let*
    (
        (all:[string] (keys DEMIPAD.DEMIPAD|T|Ledger))
        (done:[integer]
            (map
                (lambda (k:string)
                    (if (contains "total-wstoa-raised"
                            (read DEMIPAD.DEMIPAD|T|Ledger k))
                        0
                        (let
                            (
                                (_:string
                                    (update DEMIPAD.DEMIPAD|T|Ledger k
                                        { "total-wstoa-raised" : 0.0
                                        , "total-sstoa-raised" : 0.0
                                        , "funds-wstoa"        : 0.0
                                        , "funds-sstoa"        : 0.0
                                        , "iz-sstoa"           : false
                                        }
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
    (format "DEMIPAD|T|Ledger: {} of {} row(s) written."
        [(fold (+) 0 done) (length all)])
)

;;[4] STOAICO|T|User -- last-collected-round
(let*
    (
        (all:[string] (keys STOAICO.STOAICO|T|User))
        (done:[integer]
            (map
                (lambda (k:string)
                    (if (contains "last-collected-round"
                            (read STOAICO.STOAICO|T|User k))
                        0
                        (let
                            (
                                (_:string
                                    (update STOAICO.STOAICO|T|User k
                                        { "last-collected-round" : 0 }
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
    (format "STOAICO|T|User: {} of {} row(s) written."
        [(fold (+) 0 done) (length all)])
)
