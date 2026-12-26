;; ---------------------------------------------------------------------------
;; PureV81 · STEP 17 · BACKFILL `elite-total`
;;
;; SELF-COMPUTING. There are NO LITERALS in this file: it reads the Elite-Auryn class from
;; DPTF's own counterpart registry, enumerates the accounts from DALOS's own table, and sums
;; the buckets on chain. Nothing here can go stale, so it does not matter how long it sits
;; between being written and being sent.
;;
;; THE FIRST CUT WAS 223 HARD-CODED TOTALS and it was wrong for one reason: two readings of the
;; native supply hours apart on 2026-12-26 gave 474464.82 and 474543.030070345605544020503451 --
;; 78.21 Elite-Auryn moved while the generator was being written. A snapshot of a live chain is
;; correct only at the instant it is taken, and "regenerate immediately before sending" is an
;; instruction, which is the weakest kind of safeguard there is.
;;
;; WHY IT CAN READ DPTF AND DPOF AT ALL, which a MODULE at DALOS's position cannot.
;; This is a TOP-LEVEL BLOCK -- a transaction, not module code -- so deploy order does not apply
;; to it. It names `ouronet-ns.DPTF` and `ouronet-ns.DPOF` by fully-qualified name, which the
;; Stoic canon permits precisely because nothing is compiled against it and nothing is pinned.
;; (Owner, 2026-12-05: a transaction "that simply calls a function ... is not sitting in a module".)
;; That is also why it is a block and not a module function: StoicSyntax 7.24 -- Pact can never
;; remove a definition from a deployed module, and DALOS is the worst place in the system to
;; spend permanent dead surface.
;;
;; WHAT IS OWED. V81 adds `elite-total` to `DALOS|AccountSchemaV2`. From the deploy onward it is
;; maintained by the two per-account balance choke points, but a row that predates the column
;; reads 0.0 -- right for an account that never held Elite-Auryn, WRONG for one that does, and
;; the first movement on a wrong row would store `0 + delta` as the whole truth.
;;
;; MEASURED AGAINST MAINNET, 2026-12-26, not estimated: the read half of this block --
;; the `keys` scan over 239 accounts plus three supply reads each -- costs 295,591 gas and
;; returns 475143.030070345605544020503451, which equals the sum of the three live supplies
;; EXACTLY. With the writes it lands near 0.5M of the 2.00M block limit. One transaction.
;;
;; IT WRITES THE TABLE DIRECTLY, bypassing `XE_UpdateElite`, and StoicSyntax 7.24 asks that this
;; be said rather than implied: a top-level block cannot satisfy `P|UEV_IMC`, which gates that
;; writer. The write performed here is byte-for-byte what `XE_UpdateElite` performs --
;; `(U|ATS.UDC_Elite total)` into the `elite` column -- including its rule that a SMART account's
;; tier is never written. The result is checked by a read-only audit that is not part of this
;; file: `python3 REPL/tools/_elitedrift.py --verify`.
;;
;; IDEMPOTENT, AND A SECOND RUN PERFORMS ZERO WRITES. It writes an absolute derived from current
;; state, and only where the stored value DISAGREES with it. That is what makes it usable as a
;; REPAIR as well as a seed -- if `_elitedrift.py` ever reports drift, this same block is the fix,
;; and it converges on a row holding a wrong NON-ZERO value, which the first cut did not.
;;
;; ORDER: AFTER the transaction that deploys DALOS. Running it before any Elite-Auryn moves is
;; ideal but not required -- a movement in the gap computes `0 + delta` and this overwrites it
;; with an absolute, so placing it last also repairs anything that moved during the round.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

(acquire-module-admin ouronet-ns.DALOS)

(let*
    (
        (bar:string (ouronet-ns.DALOS.CT_Bar))
        (ea:string  (ouronet-ns.DALOS.UR_EliteAurynID))
        ;;THE CLASS, FROM THE REGISTRY -- never from a list written here. Two of the four
        ;;hand-written copies of this list omitted BLESSING on 2026-12-25, which made a
        ;;permissionless op LOWER an account's deb with nothing having left the account.
        ;;BAR is dropped: an unconfigured counterpart answers BAR, and BAR is not a token.
        (dptf:[string]
            (filter (lambda (i:string) (!= i bar))
                [ea
                 (ouronet-ns.DPTF.UR_Frozen ea)
                 (ouronet-ns.DPTF.UR_Reservation ea)
                 (ouronet-ns.DPTF.UR_Blessing ea)]))
        (dpof:[string]
            (filter (lambda (i:string) (!= i bar))
                [(ouronet-ns.DPTF.UR_Vesting ea)
                 (ouronet-ns.DPTF.UR_Sleeping ea)
                 (ouronet-ns.DPTF.UR_Hibernation ea)]))
        (accts:[string] (keys ouronet-ns.DALOS.DALOS|AccountTable))
    )
    (map
        (lambda (a:string)
            (let
                (
                    (t:decimal
                        (+ (fold (+) 0.0
                               (map (lambda (i:string) (ouronet-ns.DPTF.UR_AccountSupply i a)) dptf))
                           (fold (+) 0.0
                               (map (lambda (i:string) (ouronet-ns.DPOF.UR_AccountSupply i a)) dpof))))
                )
                ;;THE CONDITION IS DISAGREEMENT, NOT NON-ZERO, and the first cut had it wrong.
                ;;It skipped any account whose computed total was 0.0, on the reasoning that an
                ;;absent column already answers 0.0 -- true of a SEED, false of a REPAIR, and this
                ;;block is advertised as both. `REPL/CANARY-v81-backfill.repl` corrupted three
                ;;rows to -1.0 and caught it: the two that hold nothing stayed at -1.0 and the
                ;;reconciliation reported them as drifted. A row can hold a wrong NON-ZERO value
                ;;while the truth is zero -- from this block's own earlier run, from a disarmed
                ;;choke point, from anything -- and converging on that case is the whole point of
                ;;a repair.
                ;;
                ;;WRITING ONLY ON DISAGREEMENT, rather than unconditionally, keeps the write count
                ;;at the number of rows that are actually wrong. The extra read is of the same row
                ;;the write would touch, so it is nearly free, and it makes the block genuinely
                ;;idempotent: a second run performs ZERO writes.
                (if (= (ouronet-ns.DALOS.UR_EliteTotal a) t)
                    "already correct -- nothing to write"
                    ;;SMART ACCOUNTS GET THE TOTAL BUT NOT THE TIER, mirroring `XE_UpdateElite`
                    ;;exactly. They hold 1,125.22 of the live supply, so omitting their total
                    ;;would make `_elitedrift.py` report drift this step had itself caused -- but
                    ;;they carry no deb and no scores, so writing them a tier would invent state.
                    (if (ouronet-ns.DALOS.UR_AccountType a)
                        (update ouronet-ns.DALOS.DALOS|AccountTable a
                            {"elite-total" : t})
                        (update ouronet-ns.DALOS.DALOS|AccountTable a
                            {"elite-total" : t
                            ,"elite"       : (ouronet-ns.U|ATS.UDC_Elite t)})
                    )
                )
            )
        )
        accts
    )
)
