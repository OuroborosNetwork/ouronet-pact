;; ---------------------------------------------------------------------------
;; PureV68 LIVE TEST · INJECT 03 of 24
;;   lane        CodingDivisionTreasury-x_P-KU2bWWt9|WSTOA-8Nh-JO8JO4F5
;;   min-inject  1    (this sends 1.0)
;;
;; WHY: the counters are provably correct AT REST. An inject is the one event that
;; flips every earning leg claimable at once -- and it is exactly where the OLD
;; design re-broke itself, because the restore read `earning-leg-count` and that
;; number was wrong. So this is the event that tests the fix, not the eviction.
;;
;; AFTER ALL 24:  python3 REPL/tools/_countersweep.py
;;   expect  coherent TRUE / unmirrored 0 / drift 0  on all 14 FVTs,
;;   and `unclaimed-count` now POSITIVE on every lane injected.
;;   If ANY lane reads coherent FALSE here, stop and report it before evicting.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

(ouronet-ns.TS02-C3.AQP-FVT|CC_Inject
    "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî"
    "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî"
    "CodingDivisionTreasury-x_P-KU2bWWt9"
    "WSTOA-8Nh-JO8JO4F5"
    1.0)
