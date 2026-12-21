;; ---------------------------------------------------------------------------
;; PureV76 · STEP 05b · THE TWO IMC REGISTRATIONS AQP-STAKE NEEDS
;;
;; TWO CALLS, AND WITHOUT THEM THE NEW MODULE IS DEAD SURFACE. Both directions of
;; the seat are required, and each fails differently:
;;
;;   AQP-FVT  <- AQP-STAKE    the SHORT `C_Reassign*` twins reach AQP-FVT through
;;                            `XE_Reassign*WithBundles`, which opens with `P|UEV_IMC`.
;;                            Without this seat the CHEAP variant aborts while the
;;                            expensive one works -- which reads as "the new module
;;                            is broken" rather than "unregistered".
;;
;;   AQP-STAKE <- TS02-C3     AQP-STAKE's own `C_` entrypoints open with `P|UEV_IMC`,
;;                            exactly as their LONG siblings on AQP-FVT do. Talos is
;;                            the ONLY client surface there is, so without this seat
;;                            the SHORT path is unreachable from anywhere.
;;
;; SIGNERS: each call needs the TARGET module's admin key -- `P|A_AddIMP` opens with
;; `(with-capability (GOV|<TARGET>_ADMIN) ...)`. So line 1 needs AQP-FVT's admin and
;; line 2 needs AQP-STAKE's.
;;
;; IDEMPOTENT, BY THE FUNCTION'S OWN CONTRACT: *"a guard already in the chain is left
;; alone rather than appended a second time."* A replay is safe. This is NOT true of
;; the older `P|A_Define` blocks, which were a blind append -- `Deploy/2_Init/02_init.pact`
;; records that a replayed `P|A_Define` was a permanent gas cost on every subsequent
;; `P|UEV_IMC`, which is why that file is DERIVED (by `REPL/tools/_impdiff.py`) rather
;; than written, and why this round registers only the DELTA.
;;
;; WHY THE DELTA IS EXACTLY TWO, WITH CERTAINTY AND WITHOUT A SNAPSHOT. `_impdiff.py`
;; normally diffs every module's `P|A_Define` against a snapshot of what is on chain.
;; Here no snapshot is needed: AQP-STAKE has NEVER been deployed, so neither
;; registration can possibly be present, and no other module gained or lost a seat in
;; this round. Confirmed by running the tool -- it reports these two and nothing else.
;;
;; ORDER: AFTER transaction 05. Line 1 names `ouronet-ns.AQP-STAKE.P|AQP-STAKE|CALLER`,
;; so AQP-STAKE must be on chain (transaction 04); line 2 names
;; `ouronet-ns.TS02-C3.P|TALOS-SUMMONER`, so the new TS02-C3 must be on chain
;; (transaction 05). Both references are resolved at EXECUTION time, so sending this
;; early fails loudly rather than registering the wrong thing.
;;
;; WHAT HAPPENS IF YOU SKIP IT: the three `AQP-STAKE|C_Reassign*` wrappers on TS02-C3
;; abort on `P|UEV_IMC`. Nothing else in the system notices -- the LONG twins on
;; AQP-FVT are untouched and every existing client keeps using them. So the symptom is
;; "the new cheap path does not work", never a loss or a wrong payment.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; AQP-STAKE -> AQP-FVT
(ouronet-ns.AQP-FVT.P|A_AddIMP (create-capability-guard (ouronet-ns.AQP-STAKE.P|AQP-STAKE|CALLER)))
;; TS02-C3 -> AQP-STAKE
(ouronet-ns.AQP-STAKE.P|A_AddIMP (create-capability-guard (ouronet-ns.TS02-C3.P|TALOS-SUMMONER)))
