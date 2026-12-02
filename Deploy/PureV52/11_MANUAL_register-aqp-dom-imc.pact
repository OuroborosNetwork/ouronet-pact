;; ===========================================================================================
;; OURONET -- REGISTER RPS AS A TRUSTED CALLER OF AQP-DOM.
;; *** RUN THIS ELEVENTH, after 10. WITHOUT IT EVERY DOMINANCE INJECT ABORTS. ***
;; ===========================================================================================
;; ONE FORM. It is the smallest transaction in this round and the one whose absence is hardest
;; to see: the round would deploy clean, the lanes would be added clean, and the FIRST Primal
;; VESTA inject would abort at `P|UEV_IMC` with a policy error naming a module nobody edited.
;;
;; WHY IT IS NEEDED, and why no generator could emit it.
;; `AQP-DOM::XE_WriteEpoch` -- the sole writer of the dominance epoch history -- opens with
;; `P|UEV_IMC`, which maps the caller's guard over AQP-DOM's imported-policy list. That list
;; DEFAULTS to AQP-DOM's own SECURE guard alone (`P|UR_IMP`'s `with-default-read`), and RPS
;; holds RPS's SECURE, not AQP-DOM's. So on a fresh AQP-DOM the call is refused.
;;
;; RPS's own `P|A_Define` contains the registration -- `(ref-P|DOM::P|A_AddIMP dg)`, visible in
;; `Deploy/PureV52/04_deploy.pact` -- but a `defun` is not a call. The thing that CALLS it is
;; `AQP-BOOT::C_Step0_WireImcAndGovernor`, a one-shot bootstrap that ran on mainnet long before
;; AQP-DOM existed, when RPS's `P|A_Define` had no DOM line in it. Nothing re-runs Step 0.
;;
;; MEASURED, not inferred:
;;   (ouronet-ns.AQP-DOM.P|UR_IMP)                    -> absent  (module not on chain)
;;   python3 REPL/tools/_impdiff.py                   -> "AQP-DOM (1): ouronet-ns.RPS.SECURE"
;;   REPL after deploy-stage02                        -> 2 entries, DOM.SECURE + RPS.SECURE
;; The REPL is green BECAUSE it replays Step 0 from scratch every run. A from-scratch chain
;; registers this correctly and an UPGRADED chain does not -- which is the one difference the
;; gate structurally cannot see, the same shape `_livetables.py`'s own docstring records.
;;
;; THE DELTA, NOT `P|A_Define`. `Deploy/2_Init/02_init.pact`'s header states the rule: replaying
;; a whole define block is SAFE since 2026-09-21 (all 58 `P|A_AddIMP` implementations branch on
;; `(contains policy-guard mp)`) but the DELTA is still preferred -- it is the minimum change,
;; it is derived by `_impdiff.py` rather than written, and it does not re-acquire admin
;; capabilities you would otherwise not need to sign. One registration is owed; one is sent.
;;
;; IT IS IDEMPOTENT. `AQP-DOM::P|A_AddIMP` leaves an existing guard alone, so re-sending this
;; costs gas once and changes nothing. If you are unsure whether it landed, re-send it.
;;
;; ORDER: after 10 is sufficient but after 04 would do -- it needs AQP-DOM (tx 03) and RPS
;; (tx 04) on chain to name them. Nothing between 05 and 10 depends on it, and neither do 12,
;; 13 or 14: only an INJECT reaches `XE_WriteEpoch`, and no transaction in this round injects.
;; Placed here so the sequence reads modules -> wiring -> tables -> data.
;;
;; SIGNING -- AQP-DOM's module admin. `P|A_AddIMP` opens with `(with-capability (GOV|DOM_ADMIN))`,
;; which is the Demiurgoi keyset that signs every other manual step in this round.
;;
;; AFTERWARDS, prove it -- the list must contain BOTH guards:
;;     (ouronet-ns.AQP-DOM.P|UR_IMP)
;;     ;; -> [CapabilityGuard {name: ouronet-ns.AQP-DOM.SECURE ...}
;;     ;;     CapabilityGuard {name: ouronet-ns.RPS.SECURE ...}]
;; and then `python3 REPL/tools/_impdiff.py --live <snapshot>` must report nothing MISSING.
;; ===========================================================================================

(namespace "ouronet-ns")

(AQP-DOM.P|A_AddIMP (create-capability-guard (RPS.SECURE)))
