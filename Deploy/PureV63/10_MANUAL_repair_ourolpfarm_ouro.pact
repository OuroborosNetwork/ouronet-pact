;; ===========================================================================================
;;  PureV63 / 10 — THE BOOK REPAIR.  RUN THIS IMMEDIATELY AFTER TRANSACTION 09.
;; ===========================================================================================
;;  NOT A DEPLOY, AND NOT OPTIONAL.
;;
;;  `UC_CapToPot` (shipped in transaction 03) funds NOTHING from a negative pot -- correctly.
;;  `OuroLpFarm|OURO` is at -156.499164994671775788496640. Until this runs, that lane pays
;;  nobody, including the two legs that are legitimately owed 35.187742843094325223904884.
;;  The cap and the repair are one change in two transactions; this is the second half.
;; ===========================================================================================
;;
;;  WHAT HAPPENED, in one paragraph. Every AQP reward pool lives in ONE shared smart account,
;;  `AQP|SC_NAME`. `OuroLpFarm|OURO` paid out 191.686907837766101012401524 OURO more than was
;;  ever injected into it, and because the custody account is shared, that excess came out of
;;  CustodiansVault's and CompanySharesTreasury's OURO. Nothing refused it: `available-rewards`
;;  was decremented without a clamp and simply went negative, while the member mini-vault WAS
;;  clamped at 0 and so could not even record the breach. The first refusal was the DPTF debit
;;  on the shared account -- four days later, in an unrelated FVT.
;;
;;  THE TOKENS ARE ALREADY THERE. The owner transferred 191.686907837766101012401524 OURO into
;;  `AQP|SC_NAME` on 2026-12-05. Verified: custody read 1008.931922062936858257089360 before
;;  and 1200.618829900702959269490884 after -- exactly the transfer, to the last decimal.
;;
;;  SO THIS MOVES NO TOKENS. It closes the BOOK, which is the half no existing door could do:
;;  an inject raises the pot AND the claims by the same amount, so it can fund a lane and
;;  cannot repair one.
;;
;;  THE ARITHMETIC, so it can be checked rather than trusted:
;;
;;      available-rewards now          -156.499164994671775788496640
;;      outstanding claims (2 legs)      35.187742843094325223904884
;;      delta applied                  +191.686907837766101012401524   == the transfer
;;      available-rewards after          35.187742843094325223904884
;;
;;  At that point Sum(books) == custody EXACTLY:
;;
;;      CompanySharesTreasury    44.547259020341578888870647
;;      CustodiansVault        1120.883828037267055156715353
;;      SnakesTreasury                                      0
;;      OuroLpFarm               35.187742843094325223904884   <- after this transaction
;;      ---------------------------------------------------
;;      Sum                    1200.618829900702959269490884
;;      custody                1200.618829900702959269490884
;;
;;  CHECK BEFORE AND AFTER with `python3 REPL/tools/_lanesolvency.py`. Before: 1 insolvent lane,
;;  191.686907837766101012401524 short. After: 0.
;;
;;  IF CUSTODIANSVAULT HAS BEEN INJECTED AGAIN between the measurement and this transaction,
;;  the two sums above move together and this figure does NOT change -- it is derived from
;;  OuroLpFarm's own book and its own outstanding claims, not from the other lanes.
;;
;;  SIGNING -- the RPS admin key (GOV|MD_RPS), AND the executor account's own key. The executor
;;  is PROVEN, not decorative: this is the one op that can rewrite a reward book, so the event
;;  must name an account that actually signed. Use the FVT owner / evict executor,
;;  `Ѻ.éXødVțrřĄθ7Λ…`, which is also AQP|SC_NAME's sovereign.
;; ===========================================================================================

(namespace "ouronet-ns")

(ouronet-ns.RPS.A_RepairLanePot
  "Ѻ.W∇ЦwÏξБØnζΦψÕłěîбηжÛśTã∇țâĆã4ЬĚIŽȘØíÕlÛřбΩцμCšιÄиMkλ€УщшàфGřÞыÎäY8È₳BDÏÚmßOozBτòÊŸŹjПкцğ¥щóиś4h4ÑþююqςA9ÆúÛȚβжéÑψéУoЭπÄЩψďşõшżíZtZuψ4ѺËxЖψУÌбЧλüșěđΔjÈt0ΛŽZSÿΞЩŠ"
  "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî"
  "OuroLpFarm-x_P-KU2bWWt9"
  "OURO-8Nh-JO8JO4F5"
  35.187742843094325223904884)
