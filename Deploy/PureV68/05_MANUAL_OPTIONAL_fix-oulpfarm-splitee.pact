;; ---------------------------------------------------------------------------
;; PureV68 · STEP 5 · OPTIONAL -- the ONE restituted claim that was already paid
;;
;; SEND THIS ONLY IF YOU CHOOSE TO. Everything else in PureV68 is required; this
;; is a remedy for a holder who has already been mispaid, and reasonable people
;; could decline it. Nothing else in the round depends on it.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHAT HAPPENED
;; ──────────────────────────────────────────────────────────────────────────────
;; PureV67's restitution wrote `pending-rewards` and left `below-share` at 0 (the
;; defect `04_MANUAL` repairs). FIVE claims were restituted. Four are still
;; uncollected and `04_MANUAL` fixes them by writing a row. The fifth -- this one,
;; on OuroLpFarm -- was COLLECTED before the defect was found, so there is no
;; pending left to correct. The mispayment is already in the holder's wallet.
;;
;; MEASURED ON CHAIN:
;;   restituted         4.068436070226373771113727
;;   elite multiplier M 1.011166
;;   paid as CVESTA     4.113864227386521460641982   = restituted x M, to 24dp
;;   holder's RVESTA    2.790180575244403170739851   (legitimate, earlier collects)
;;
;; ALL OF IT SHOULD HAVE BEEN RAW. The holder's farm dominance figure is 46,220.43
;; against a Dominance Point of 137,837.16 / 146,868.34 / 146,546.97 across the
;; three epochs -- entirely below it in every one, so `min(1, point/figure)` is 1.0
;; throughout and the correct split is ALL RVESTA and NO CVESTA.
;;
;; THE LOSS IS THE FORGE DIFFERENTIAL: Raw reaches `C_MintFrozenVesta` at up to
;; 2.25x where Condensed reaches `C_MintBlessedVesta` at 1:1. A few tokens of
;; eventual value, tier-dependent -- small in absolute terms, which is exactly why
;; this step is optional rather than urgent.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHY THE AMOUNT IS WRITTEN DOWN HERE AND NOT DERIVED -- the honest limitation
;; ──────────────────────────────────────────────────────────────────────────────
;; Every other repair in this round derives its figures ON CHAIN at execution time,
;; because a precomputed constant can go stale between reading and sending. This
;; one cannot: the restituted amount no longer exists anywhere on chain -- `pending`
;; is 0 because it was collected -- and the only record is
;; `Deploy/PureV67/05_MANUAL_fixup-pvesta-restitution.pact` in this repository.
;;
;; SO IT IS CLAMPED INSTEAD, twice, and both clamps matter:
;;   * to the holder's LIVE CVESTA balance, so it can never overdraw an account
;;     they have since spent from;
;;   * to the recorded figure, which cannot grow, so a later legitimate Condensed
;;     collect by this holder is never swept up by this correction.
;; If either clamp binds, the file moves LESS than the full amount and says so in
;; its return string rather than failing. Re-read `00_VERIFY` immediately before
;; sending.
;;
;; ──────────────────────────────────────────────────────────────────────────────
;; WHAT IT TOUCHES, AND THE ONE JUDGEMENT CALL IN IT
;; ──────────────────────────────────────────────────────────────────────────────
;;   DPTF|BalanceTable     CVESTA holder -X, RVESTA holder +X
;;   DPTF|PropertiesTable  CVESTA supply -X, RVESTA supply +X
;;   DOM|T|Mint (PVESTA)   above-minted -X, below-minted +X
;;
;; THE LEDGER LINE IS A JUDGEMENT AND COULD DEFENSIBLY GO THE OTHER WAY. Leaving
;; `DOM|T|Mint` untouched would be defensible too -- those columns record minting
;; EVENTS, and the CVESTA genuinely was minted. Adjusting makes them describe the
;; split as it should have occurred. Adjusted here because the point of the whole
;; correction is to leave the system looking as though the defect had not happened,
;; and the invariant `base-paid + bonus-minted == below-minted + above-minted` is
;; preserved either way -- X moves from one column to the other and the sum is
;; unchanged. Nothing in the Pact tree READS either column (checked: zero non-
;; interface references), so the risk of adjusting is confined to off-chain readers.
;; If you prefer the historical record, delete the final `update` and send the rest.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

(let
    (
        (HOLDER:string
            "Ѻ.ÇñLŁ€pmœöĐWĂΓБñвíûζαβçŸ¢ETΛĆUтȚΛrFĆØĆξЪп1HěńÚяŹĂ7ζoãЦЩЭЯ₳îÀýJξÙу5юĘȘĂγ9ΩżδéÅęŘЬŽÕĄrëĎЮ₱ÂЦĞψИďâOuć0CżîιIđrÉĄςτYъ$1ìíΣJъjÖğлιÀÄνЧdËЬ$FìÀÅřνòÙфUöÄqEZЩ¢ßØÝÑÆè1õιйñΓ")
        (BELOW:string "RVESTA-U5CAW3ZhwPuD")
        (ABOVE:string "CVESTA-U5CAW3ZhwPuD")
        (LANE:string  "PVESTA-U5CAW3ZhwPuD")
        ;;THE RECORDED MISPAYMENT. Derivation in the header; it cannot grow.
        (RECORDED:decimal 4.113864227386521460641982)
    )
    (if (= (at "chain-id" (chain-data)) "0")
        (let*
            (
                (bal-above:decimal
                    (at "balance" (read ouronet-ns.DPTF.DPTF|BalanceTable
                                    (concat [ABOVE "|" HOLDER]))))
                (bal-below:decimal
                    (at "balance" (read ouronet-ns.DPTF.DPTF|BalanceTable
                                    (concat [BELOW "|" HOLDER]))))
                ;;BOTH CLAMPS, in one expression. X is what actually moves.
                (x:decimal (if (< bal-above RECORDED) bal-above RECORDED))
            )
            (acquire-module-admin ouronet-ns.DPTF)
            (acquire-module-admin ouronet-ns.AQP-DOM)
            ;;1] THE HOLDER'S TWO BALANCES. Equal and opposite, so nothing is created
            ;;   or destroyed at the account level.
            (update ouronet-ns.DPTF.DPTF|BalanceTable (concat [ABOVE "|" HOLDER])
                {"balance": (- bal-above x)})
            (update ouronet-ns.DPTF.DPTF|BalanceTable (concat [BELOW "|" HOLDER])
                {"balance": (+ bal-below x)})
            ;;2] AND THE TWO CIRCULATING SUPPLIES, or the token totals stop matching the
            ;;   sum of their balances -- which is the reconciliation PureV67 broke on
            ;;   PVESTA and spent a round recovering.
            (update ouronet-ns.DPTF.DPTF|PropertiesTable ABOVE
                {"supply": (- (ouronet-ns.DPTF.UR_Supply ABOVE) x)})
            (update ouronet-ns.DPTF.DPTF|PropertiesTable BELOW
                {"supply": (+ (ouronet-ns.DPTF.UR_Supply BELOW) x)})
            ;;3] THE MINT LEDGER -- the judgement call; see the header.
            (update ouronet-ns.AQP-DOM.DOM|T|Mint LANE
                {"above-minted": (- (ouronet-ns.AQP-DOM.UR_MintAboveMinted LANE) x)
                ,"below-minted": (+ (ouronet-ns.AQP-DOM.UR_MintBelowMinted LANE) x)})
            (format "MOVED {} from {} to {} for the holder (recorded {}, live above-balance was {})"
                [x ABOVE BELOW RECORDED bal-above])
        )
        "not chain 0 -- the Vesta splitees exist only here"
    )
)
