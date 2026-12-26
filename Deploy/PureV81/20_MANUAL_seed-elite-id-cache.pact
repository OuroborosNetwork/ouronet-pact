;; ---------------------------------------------------------------------------
;; PureV81 · STEP 20 · SEED THE ELITE-AURYN CLASS CACHE
;;
;; *** SEND THIS IMMEDIATELY. UNTIL IT LANDS, EVERY V81 GUARD IS INERT. ***
;;
;; WHAT IS WRONG RIGHT NOW. `DALOS|PropertiesSchema.elite-id-set` is the cached set of every
;; Elite-Auryn-class token id. It defaults to `[]` on a row that predates the column -- which is
;; every row -- and `URC_IzEliteAurynClass` reads `[]` as "no token is Elite-class". Measured on
;; mainnet after the round landed:
;;
;;     (ouronet-ns.DALOS.UR_EliteIdSet)                                  -> []
;;     (ouronet-ns.DALOS.URC_IzEliteAurynClass "ELITEAURYN-8Nh-JO8JO4F5") -> false
;;     (ouronet-ns.DPTF.URC_RecomputeEliteIdSet)                          -> the real three
;;
;; THE CONSEQUENCE IS TOTAL, NOT PARTIAL. Every one of the 34 generic-door guards asks that
;; predicate, so every one of them currently waves Elite-Auryn through; and the balance choke
;; point asks it too, so `elite-total` stops tracking from the next Elite movement. The round
;; backfilled the totals correctly -- step 17 reads DPTF's registry DIRECTLY rather than the
;; cache -- which is exactly why `_elitedrift.py` came back clean and this stayed hidden.
;;
;; HOW IT WAS MISSED, recorded because the warning already existed and was still not enough.
;; `DALOS|EliteIdSetSchema`'s own doc says "an empty set does not DEGRADE, it LIES", and
;; `REPL/Stage_01/[4.0]_Sovereign-Executor.repl` seeds it with this very call, commented
;; "load-bearing rather than tidy ... the deploy round carries the identical call". The fixture
;; carried it; THE ROUND DID NOT. A seed performed only in the test harness is a seed that is
;; never performed, and no check compared the two -- the gate proves the fixture seeds it, and
;; proves nothing about the round.
;;
;; A TOP-LEVEL BLOCK, NOT THE ADMIN TALOS CALL, and not literals either.
;;
;;   * NOT LITERALS: the three ids are DERIVED by `DPTF::URC_RecomputeEliteIdSet`, which reads
;;     DPTF's counterpart registry. Writing them out here would create a FOURTH hand-kept copy
;;     of the very list whose missing seventh counterpart is the defect this round exists to
;;     fix. The derivation is an unprotected reader, so a transaction can call it directly.
;;   * NOT `TS01-A::DPTF|A_RefreshEliteIdSet`: that is the right door for an operator with the
;;     admin account to hand, but it takes an `executor` whose ownership it enforces, which
;;     makes this file need a mainnet account name baked into it. `acquire-module-admin` needs
;;     only the governance signature the send already carries. Same shape as step 17, same
;;     reason (StoicSyntax 7.24).
;;
;; THE DIRECT WRITE BYPASSES `XE_SetEliteIdSet`, which StoicSyntax 7.24 asks be stated rather
;; than implied. What it writes is byte-for-byte what that writer writes, and the `enforce`
;; below checks the result rather than trusting it.
;;
;; IDEMPOTENT. It recomputes from the registry and overwrites; running it twice is
;; indistinguishable from running it once, and it is the same call to make after any future
;; `VST|C_Create*Link` on Elite-Auryn (though `DPTF::XI_SyncEliteIdSet` now fires from all six
;; link writers, so that should never be needed).
;;
;; VERIFY IMMEDIATELY AFTER SENDING:
;;     (ouronet-ns.DALOS.UR_EliteIdSet)                       -> the three ids
;;     (ouronet-ns.ELITE.URC_IzIdEA "ELITEAURYN-8Nh-JO8JO4F5")  -> true
;;     (ouronet-ns.TS01-C2.UEV_NoEliteRbt ["EliteAuryndex-O136CBn22ncY"])  -> REFUSES
;; The third is the one that matters: it is the guard the UI depends on.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

(acquire-module-admin ouronet-ns.DALOS)

(update ouronet-ns.DALOS.DALOS|PropertiesTable (ouronet-ns.DALOS.CT_Info)
    {"elite-id-set" : (ouronet-ns.DPTF.URC_RecomputeEliteIdSet)})

;;EVIDENCE IN THE SAME TRANSACTION, so a silent no-op cannot pass for a seed. The first checks
;;the cache now agrees with the registry it was derived from; the second checks the one answer
;;every guard in the system actually asks for. A seed that wrote an empty list would satisfy
;;neither.
(enforce (= (ouronet-ns.DALOS.UR_EliteIdSet) (ouronet-ns.DPTF.URC_RecomputeEliteIdSet))
    "V81 step 20: the Elite-class cache does not match DPTF's registry")
(enforce (ouronet-ns.DALOS.URC_IzEliteAurynClass (ouronet-ns.DALOS.UR_EliteAurynID))
    "V81 step 20: Elite-Auryn is STILL not recognised as Elite-class -- every guard stays inert")
