;; ===========================================================================
;;  *** MAINNET TRANSACTION -- StoaChain, networkId `stoa` ***
;;
;;  This is the REAL round. Target: StoaChain, networkId `stoa`.
;;  The mocknet counterpart is mirrored into `../homunculus/` by
;;  `_coindeploy.py --mock` and is NOT this file.
;;
;;  OURONET DEPLOY -- PureV69, file 07 of 09  ·  CHAIN 0 ONLY
;;  ouronet-ns.U|DPTF RE-DEPLOY -- THE VOLUMETRIC TAX CHARGES FROM 1.0
;; ===========================================================================
;;
;;  CHAIN 0 ONLY. `U|DPTF` is deployed on chain 0 and nowhere else.
;;
;;  MODULE ONLY -- THE INTERFACE IS DELIBERATELY OMITTED. `UtilityDptfV2` is
;;  unchanged by this round (a function body and two new `defconst`s; no
;;  signature moved), and a deployed interface CANNOT be upgraded in Pact.
;;  Shipping it would abort the transaction and take the module upgrade with it.
;;
;;  NO TABLES. `U|DPTF` is a pure utility library and declares none, so there is
;;  no upgrade-mode `create-table` question to get wrong here.
;;
;;  NOTHING ELSE HAS TO SHIP WITH IT. Every caller reaches `U|DPTF` through a
;;  `module{UtilityDptfV2}` modref resolved at RUNTIME, so no caller pins its
;;  hash and none needs redeploying. `_dotpin.py --check` reports ZERO dot calls
;;  in module source -- which is the check that was never run before PureV64 took
;;  staking down on 2026-12-05 by shipping `04_RPS.pact` alone while seven
;;  modules held an inlined, hash-pinned copy of it.
;;
;;  LIVE BLAST RADIUS, MEASURED ON MAINNET 2026-12-10. Of 25 true fungibles, 6
;;  charge a fee and exactly 3 are in VOLUMETRIC mode (`fee-promile = -1.0`):
;;  GAS-8Nh-JO8JO4F5, SSTOA-8Nh-JO8JO4F5 and UNITY-d5CWPVr4dRk0. Zero tokens have
;;  `fee-unlocks > 0`. All three are Ouronet's own, and the third is WRAPPED UNITY
;;  -- the one that must agree with native Unity digit for digit, which is the
;;  reason both formulas move together or neither does.
;;
;;  WHAT IT CHANGES -- ONE FUNCTION BODY, ONE BRANCH
;;    The tax reads the amount's integer part digit by digit and weights each
;;    digit by its position. Position 0 weighs EXACTLY ZERO, because its weight
;;    is `log_7(1)` and the log of 1 is zero in every base. So the tax was blind
;;    below 10 units, and ANY sum could be split into sub-10 pieces to pay
;;    nothing at all. That is the hole this closes.
;;
;;    Inside [1, 10) -- and NOWHERE ELSE -- the amount is multiplied by ten,
;;    taxed, and the result divided by ten, borrowing the tens digit the band
;;    does not have. At and above 10 the scale factor is 1.0 and the computation
;;    is the original one, digit for digit.
;;
;;  SO NOBODY WHO ALREADY PAID PAYS DIFFERENTLY. An earlier draft of this rescale
;;  applied it UNCONDITIONALLY and undercharged everything from 10 up, because
;;  the curve is slowly REGRESSIVE: taxing at ten times the amount always borrows
;;  a lower rate. Measured, not reasoned -- 1,000 units paid 1.028063010566
;;  instead of 1.037911079557, and the 10-50 band was discounted 10.4%. The
;;  branch is what makes this change safe; it is not a tidiness.
;;
;;  BELOW 1.0 IT IS STILL ZERO, DELIBERATELY. That is a dust floor, not a blind
;;  spot: rescaling further would tax amounts smaller than the fee itself.
;;
;;  PARITY IS HELD BY AN ORACLE, NOT BY SHARED CODE. UNITY carries a PORT of this
;;  function rather than calling it, because Pact resolves module names at COMPILE
;;  time -- naming an `ouronet-ns` module inside UNITY would load on chain 0 and
;;  leave the other nine stuck. `<<U-VTT>>` in `REPL/unity-harness.repl` asks BOTH
;;  implementations at 25 points and compares them to EACH OTHER, so a divergence
;;  is a red test rather than a silent difference in revenue.
;;
;;  ORDER: independent of files 02-06. Send it whenever chain 0 is convenient.
;; ===========================================================================

(namespace "ouronet-ns")

(module U|DPTF GOV
    @doc "DPTF fungible-token utility library (implements UtilityDptfV2). Provides \
        \ even-split helpers that divide an integer into 2/4/8 near-equal parts, the \
        \ DispoData schema plus helpers for computing an account's max negative-Ouro \
        \ overconsumption, and UC_VolumetricTax for \
        \ the logarithmic volumetric transaction tax."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements UtilityDptfV2)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    ;;
    (defcap GOV ()                                      (compose-capability (GOV|U|DPTF_ADMIN)))
    (defcap GOV|U|DPTF_ADMIN ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (g:guard (ref-U|CT::CT_GOV|UTILS))
            )
            (enforce-guard g)
        )
    )
    ;;{G5}  functions

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    ;;{P2}  schemas
    ;;{P3}  tables
    ;;{P4}  capabilities
    ;;{P5}  functions

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;THE VTT's BLIND BAND. The tax weights each digit of the amount's integer part by its
    ;;position, and position 0 weighs EXACTLY ZERO -- its weight is log_7(1), and the log of
    ;;1 is zero in every base. So the raw construction taxes everything under 10 at nothing.
    ;;Inside [FLOOR, SCALE) the amount is multiplied by SCALE, taxed, and divided back, which
    ;;borrows the tens digit the band does not have. Outside it, nothing changes.
    (defconst VTT|RESCALE-FLOOR:decimal   1.0)
    (defconst VTT|RESCALE-SCALE:decimal  10.0)
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;{C2}  Simple
    ;;{C3}  Composed
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;
    ;;
    (defun UDC_EmptyDispo:object{UtilityDptfV2.DispoData} ()
        {"elite-auryn-amount"           :0.0
        ,"auryndex-value"               :-1.0
        ,"elite-auryndex-value"         :-1.0
        ,"major-tier"                   :0
        ,"minor-tier"                   :0
        ,"ouroboros-precision"          :24}
    )
    ;;{5.2}  Compute [UC]
    ;;
    ;;
    (defun UC_TwoSplitter:[integer] (input:integer)
        (let
            (
                (dec-in:decimal (dec input))
                (div:decimal (/ dec-in 2.0))
                (rest:decimal (- div (dec (floor div))))
            )
            (cond
                ((= rest 0.0) (make-list 2 (floor div)))
                ((= rest 0.5) (+ (make-list 1 (+ 1 (floor div))) (make-list 1 (floor div))))
                [0 0 0 0]
            )
        )
    )
    (defun UC_FourSplitter:[integer] (input:integer)
        (let
            (
                (dec-in:decimal (dec input))
                (div:decimal (/ dec-in 4.0))
                (rest:decimal (- div (dec (floor div))))
            )
            (cond
                ((= rest 0.0) (make-list 4 (floor div)))
                ((= rest 0.25) (+ (make-list 1 (+ 1 (floor div))) (make-list 3 (floor div))))
                ((= rest 0.5) (+ (make-list 2 (+ 1 (floor div))) (make-list 2 (floor div))))
                ((= rest 0.75) (+ (make-list 3 (+ 1 (floor div))) (make-list 1 (floor div))))
                [0 0 0 0]
            )
        )
    )
    (defun UC_EightSplitter:[integer] (input:integer)
        (let
            (
                (dec-in:decimal (dec input))
                (div:decimal (/ dec-in 8.0))
                (rest:decimal (- div (dec (floor div))))
            )
            (cond
                ((= rest 0.0) (make-list 8 (floor div)))
                ((= rest 0.125) (+ (make-list 1 (+ 1 (floor div))) (make-list 7 (floor div))))
                ((= rest 0.25) (+ (make-list 2 (+ 1 (floor div))) (make-list 6 (floor div))))
                ((= rest 0.375) (+ (make-list 3 (+ 1 (floor div))) (make-list 5 (floor div))))
                ((= rest 0.5) (+ (make-list 4 (+ 1 (floor div))) (make-list 4 (floor div))))
                ((= rest 0.625) (+ (make-list 5 (+ 1 (floor div))) (make-list 3 (floor div))))
                ((= rest 0.75) (+ (make-list 6 (+ 1 (floor div))) (make-list 2 (floor div))))
                ((= rest 0.875) (+ (make-list 7 (+ 1 (floor div))) (make-list 1 (floor div))))
                [0 0 0 0]
            )
        )
    )
    (defun UC_OuroDispo:decimal (input:object{UtilityDptfV2.DispoData})
        (let
            (
                (ea-amount:decimal (at "elite-auryn-amount" input))
                (a-idx:decimal (at "auryndex-value" input))
                (ea-idx:decimal (at "elite-auryndex-value" input))
                (major:decimal (dec (at "major-tier" input)))
                (minor:decimal (dec (at "minor-tier" input)))
                (o-prec:integer (at "ouroboros-precision" input))

                (olp:decimal
                    (if (< major 3.0)
                        0.0
                        (floor (+ (/ (- (+ (* (- major 1) 7.0) minor) 15.0) 10.0) 11.5) 1)
                    )
                )
                (olpd:decimal (floor (/ olp 100.0) 3))
            )
            (if (or (= -1.0 a-idx) (= -1.0 ea-idx))
                0.0
                (floor (fold (*) 1.0 [a-idx ea-idx ea-amount olpd]) o-prec)
            )
        )
    )
    (defun UC_VolumetricTax (precision:integer amount:decimal)
        @doc "Computes Volumetric-Transaction-Tax (VTT) value, given an Input Decimal <amount> \
            \ \
            \ CHARGES FROM 1.0, BY RESCALING THE 1--10 BAND. The amount's INTEGER part is read \
            \ digit by digit and each digit weighted by its position -- and position 0 weighs \
            \ EXACTLY ZERO, because its weight is `log_7(1)` and the log of 1 is zero in any \
            \ base. Left raw, the tax is therefore nothing below 10 units, and ANY sum can be \
            \ split into sub-10 pieces to pay nothing at all. That hole is what this closes. \
            \ \
            \ THE RESCALE APPLIES INSIDE [1, 10) AND NOWHERE ELSE. There, the amount is \
            \ multiplied by ten, taxed, and the result divided by ten -- borrowing the tens \
            \ digit the band does not have. At and above 10, `scale` is 1.0 and every line \
            \ below is the original computation unchanged, so nothing that already paid pays \
            \ differently. Below 1.0 it is still zero, deliberately: that is the dust floor, \
            \ not a blind spot."
        (let*
            (
                ;;1] The rescale. `scale` is 10.0 only inside the blind band, 1.0 everywhere
                ;;   else -- so at scale 1.0 this function is byte-for-byte the old one.
                (scale:decimal
                    (if (and (>= amount VTT|RESCALE-FLOOR) (< amount VTT|RESCALE-SCALE))
                        VTT|RESCALE-SCALE
                        1.0
                    )
                )
                (amount-int:integer (floor (* amount scale)))
                (amount-str:string (int-to-str 10 amount-int))
                (amount-str-rev-lst:[string] (reverse (str-to-list amount-str)))
                (amount-dec-rev-lst:[decimal] (map (lambda (x:string) (dec (str-to-int 10 x))) amount-str-rev-lst))
                (integer-lst:[integer] (enumerate 0 (- (length amount-dec-rev-lst) 1)))
                (logarithm-lst:[decimal] (map (lambda (u:integer) (UCx_VolumetricPermile precision u)) integer-lst))
                (multiply-lst:[decimal] (zip (lambda (x:decimal y:decimal) (* x y)) amount-dec-rev-lst logarithm-lst))
                (volumetric-fee:decimal (floor (/ (fold (+) 0.0 multiply-lst) scale) precision))
            )
            volumetric-fee
        )
    )
    (defun UCx_VolumetricPermile:decimal (precision:integer unit:integer)
        @doc "Auxiliary computation function needed to compute the volumetric the VTT"
        (let*
            (
                (logarithm-base:decimal (if (= unit 0) 0.0 (dec (str-to-int 10 (concat (make-list unit "7"))))))
                (logarithm-number:decimal (dec (^ 10 unit)))
                (logarithm:decimal (floor (log logarithm-base logarithm-number) precision))
                (volumetric-permile:decimal (floor (* logarithm-number (/ logarithm 1000.0)) precision))
            )
            volumetric-permile
        )
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]

)
