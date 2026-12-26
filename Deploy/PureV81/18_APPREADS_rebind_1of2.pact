(namespace "ouronet-ns")


;; ===========================================================================================
;; O-UI-ONE -- the dashboard top strip. REFERENCE READ MODULE.
;; ===========================================================================================
;; Mirror this file when adding a read module. It is the worked example for the split described
;; in OuronetInformational/HANDOFFS/HANDOFF-read-layer-split.md.
;;
;; ------------------------------------------------------------------------------------------
;; THE DESIGN DEFECT THIS EXISTS TO FIX
;; ------------------------------------------------------------------------------------------
;; DPL-UR::URC_0001_HeaderV3 binds roughly forty values in ONE EAGER `let` and returns them as
;; one object. Pact's `let` is eager, so a single failing dependency -- one missing token row,
;; one unpopulated index -- aborts the whole call. The dashboard then renders NOTHING, and the
;; error names the innermost form rather than the zone that owns it.
;;
;; That is what made 2026-09-24 hard. The page was blank, which is the same symptom for "the
;; module cannot bind its modrefs", "an ATS pair id is wrong" and "SWP has no pools to price
;; against". Three very different faults, one indistinguishable blank screen, and no way to ask
;; the chain a narrower question without writing a new probe by hand.
;;
;; ------------------------------------------------------------------------------------------
;; THE SHAPE, AND WHY
;; ------------------------------------------------------------------------------------------
;; ONE FUNCTION PER ZONE, each self-contained, each independently callable:
;;     URC_Zone1_Elite      URC_Zone2_Indices      URC_Zone3_Network
;;     URC_Zone4_Prices     URC_ResidentIgnis
;; plus URC_01|Header, which composes them.
;;
;; Each zone RECOMPUTES the dependencies it needs rather than receiving them. That costs
;; duplicate reads when all four are called together, and it is worth it twice over: reads run
;; in /local where gas is simulated, and a shared prelude would restore exactly the
;; all-or-nothing coupling this split removes.
;;
;; URC_01|Header wraps every zone in `try`. A failing zone yields its zero-object; the other four
;; still render. A UI showing four zones and one placeholder is strictly better than a blank
;; page, AND it localises the fault without a single extra query -- the zone that came back
;; zero IS the diagnosis.
;;
;; ------------------------------------------------------------------------------------------
;; RULES FOR EVERY READ MODULE IN THIS FOLDER
;; ------------------------------------------------------------------------------------------
;;  1. NO TABLES. A read module is a projection over sovereign state. Owning nothing is what
;;     makes it freely redeployable -- there is no migration, because there is nothing to move.
;;  2. NO HARDCODED IDS. Import OuronetIdsV1. Gate-enforced by REPL/tools/_hardcodedids.py.
;;  3. NO CROSS-MODULE `keys`. `(keys OTHER.Table)` is admin-gated in transactional mode and
;;     works in /local only on a node started with --allowReadsInLocal. DPL-UR relies on that
;;     in five functions and it does work live -- but it is a node-configuration dependency,
;;     not a Pact guarantee. Zone 3 below therefore OMITS the account count rather than
;;     inheriting the dependency silently; see the note there.
;;  4. EVERY FUNCTION MUST BE CALLABLE IN THE FIXTURE. The two functions that broke had never
;;     once executed in a test, because their hardcoded mainnet ids do not exist in a sandbox.
;;     A read nothing can call is a read whose staleness is invisible until a user finds it.
;; ===========================================================================================


;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-ONE GOV

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    (implements OUiOneV1)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    (defconst GOV|MD_O-UI-ONE              (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G4}  capabilities
    (defcap GOV ()                          (compose-capability (GOV|O_UI_ONE_ADMIN)))
    (defcap GOV|O_UI_ONE_ADMIN ()      (enforce-guard GOV|MD_O-UI-ONE))
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    (defun UDC_ZeroZone:object ()
        @doc "The fallback a failing zone returns from URC_01|Header. Its `zone-ok` is false, \
            \ which is how a caller tells a dead zone from a zone whose values happen to be \
            \ zero -- a distinction the old all-or-nothing header could not express at all."
        {"zone-ok" : false}
    )

    ;;{5.2}  Compute [UC]
    (defun UC_Amount:string (amount:decimal)
        @doc "Four-decimal display form. A NON-ZERO amount too small to show at four decimals \
            \ reads as <0.0001; a genuine zero reads as 0.0000, because those are different \
            \ facts and a holder of dust should not be told they hold nothing. \
            \ \
            \ THE COMPARISON IS AGAINST \"0.0000\", NOT \"0.0\", AND THAT IS THE WHOLE FUNCTION. \
            \ `(floor x 4)` always formats to four decimal places, so the string is never \
            \ \"0.0\" and the sentinel branch was UNREACHABLE -- in every copy of this \
            \ function, and in DPL-UR::UC_FormatTokenAmount before them, which compared the \
            \ formatted STRING against the DECIMAL literal 0.0 and so could never match \
            \ either. Verified on chain: UC_Amount 0.00001 returned \"0.0000\"."
        (let ((v:string (format "{}" [(floor amount 4)])))
            (if (and (> amount 0.0) (= v "0.0000")) "<0.0001" v)
        )
    )
    (defun UC_Index:string (index:decimal)
        @doc "Index display form: whole part, then four 3-digit groups of the fraction."
        (let*
            ( (fis:string (format "{}" [(floor index 12)]))
              (l1:string (take -3 fis))
              (l2:string (take -3 (drop -3 fis)))
              (l3:string (take -3 (drop -6 fis)))
              (l4:string (take -3 (drop -9 fis)))
              (whole:string (drop -13 fis)) )
            (concat [whole ",[" l4 "." l3 "." l2 "." l1 "]"])
        )
    )
    (defun UC_Price:string (input-price:decimal)
        @doc "Dollar/cent display form, with a floor below which a price reads as <0.001¢."
        (if (< input-price 0.00001)
            "<0.001¢"
            (if (< input-price 1.00)
                (format "{}¢" [(floor (* input-price 100.0) 3)])
                (format "{}$" [(floor input-price 2)])
            )
        )
    )

    (defun UC_PickId:string (derived:[string] fallback:string)
        @doc "DERIVED FIRST, REGISTRY AS FALLBACK -- the resolution of a day-long argument \
            \ about which of the two is correct. Neither is, alone. \
            \ \
            \ A DERIVED id is right on every chain and is the only form a sandbox can test, \
            \ but it depends on DPTF's reverse index being populated -- and an unset index \
            \ returns [\"|\"] rather than [], so it does not fail loudly, it hands a BAR to \
            \ the next call and fails somewhere else. A REGISTRY id is known-good on mainnet \
            \ and provably wrong in a sandbox, which makes every function using one \
            \ untestable, which is exactly how fourteen stale literals shipped unnoticed. \
            \ \
            \ Taking the derivation when it yields a real id and the registry when it does \
            \ not gives a function that runs in the fixture AND on chain, with no branch the \
            \ caller has to know about. The BAR check is explicit because `try` cannot catch \
            \ a sentinel -- nothing was thrown."
        (let ((ref-U|CT:module{OuronetConstantsV2} U|CT))
            (if (= (length derived) 0)
                fallback
                (if (= (at 0 derived) (ref-U|CT::CT_BAR)) fallback (at 0 derived))
            )
        )
    )

    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]

    (defun URC_IndexIds:[string] ()
        @doc "The four primordial ATS pair ids, derived where the reverse index is populated \
            \ and taken from OuronetIdsV1 where it is not. Order: Auryndex, EliteAuryndex, \
            \ SilverStoaPillar, GoldenStoaPillar. Every zone that needs a pair id calls this, \
            \ so the policy lives in exactly one place."
        (let
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF) )
            [ (UC_PickId (ref-DPTF::UR_RewardBearingToken (ref-DALOS::UR_AurynID))
                         OuronetIdsV1.IDX_AURYNDEX)
              (UC_PickId (ref-DPTF::UR_RewardBearingToken (ref-DALOS::UR_EliteAurynID))
                         OuronetIdsV1.IDX_EAURYNDEX)
              (UC_PickId (ref-DPTF::UR_RewardBearingToken (ref-DALOS::UR_SilverStoaID))
                         OuronetIdsV1.IDX_SILVERPILLAR)
              (UC_PickId (ref-DPTF::UR_RewardToken (ref-DALOS::UR_SilverStoaID))
                         OuronetIdsV1.IDX_GOLDENPILLAR) ]
        )
    )

    (defun URC_Zone2_Indices:object ()
        @doc "The four primordial ATS indices, by name and value. \
            \ \
            \ IDS COME FROM OuronetIdsV1, NOT FROM A DERIVATION, and that is deliberate. \
            \ DPTF::UR_RewardBearingToken reads a reverse index whose UNSET value is [\"|\"] \
            \ rather than [] -- so an unpopulated index does not abort, it hands a BAR to \
            \ ATS::URC_Index and fails several frames later naming the wrong thing. These \
            \ literals were known-good on mainnet for months; the derivation is unproven there."
        (let*
            ( (ref-ATS:module{AutostakeV4} ATS)
              (ids:[string] (URC_IndexIds))
              (a:string (at 0 ids))
              (e:string (at 1 ids))
              (s:string (at 2 ids))
              (g:string (at 3 ids))
              (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (hid:string (ref-DPTF::UR_Hibernation
                            (ref-ATS::UR_ColdRewardBearingToken g))) )
            {"zone-ok"  : true
            ,"auryndex-name"        : (ref-ATS::UR_IndexName a)
            ,"auryndex"             : (UC_Index (ref-ATS::URC_Index a))
            ,"eauryndex-name"       : (ref-ATS::UR_IndexName e)
            ,"eauryndex"            : (UC_Index (ref-ATS::URC_Index e))
            ,"silverpillar-name"    : (ref-ATS::UR_IndexName s)
            ,"silverpillar"         : (UC_Index (ref-ATS::URC_Index s))
            ,"goldenpillar-name"    : (ref-ATS::UR_IndexName g)
            ,"goldenpillar"         : (UC_Index (ref-ATS::URC_Index g))
            ;;The hibernated-GoldenStoa id and its global nonce count. UR_NoncesUsed is a
            ;;bounded `read` of a counter column, NOT a scan -- verified at 06_DPOF.pact:1515 --
            ;;so it is safe inside the composer's `try`. A `select` here would not be.
            ,"hibernated-gstoa-id"      : hid
            ,"hibernated-gstoa-nonces"  : (ref-DPOF::UR_NoncesUsed hid)
            }
        )
    )

    (defun URC_Zone4_Prices:object ()
        @doc "Dollar prices for the primordials. Depends on live SWP pools for the OURO price \
            \ and on the STOA PID oracle -- the two things most likely to be absent on a fresh \
            \ chain, which is why this is its own zone rather than folded into zone 1."
        (let*
            ( (ref-ATS:module{AutostakeV4} ATS)
              (ref-SWPI:module{SwapperIssueV5} SWPI)
              (ref-DIA:module{DiaStoaPidV2} U|CT)
              (ids:[string] (URC_IndexIds))
              (ih-a:decimal (ref-ATS::URC_Index (at 0 ids)))
              (ih-e:decimal (ref-ATS::URC_Index (at 1 ids)))
              (ih-s:decimal (ref-ATS::URC_Index (at 2 ids)))
              (ih-g:decimal (ref-ATS::URC_Index (at 3 ids)))
              (p-ouro:decimal (ref-SWPI::URC_OuroPrimordialPrice))
              (p-auryn:decimal (floor (* p-ouro ih-a) 24))
              (p-eauryn:decimal (floor (* p-auryn ih-e) 24))
              (p-wstoa:decimal (ref-DIA::UR_STOA-PID|Price))
              (p-sstoa:decimal (floor (* p-wstoa ih-s) 24))
              (p-gstoa:decimal (floor (* p-sstoa ih-g) 24)) )
            {"zone-ok"      : true
            ,"ignis"        : (UC_Price 0.01)
            ,"ouro"         : (UC_Price p-ouro)
            ,"auryn"        : (UC_Price p-auryn)
            ,"eauryn"       : (UC_Price p-eauryn)
            ,"wstoa"        : (UC_Price p-wstoa)
            ,"sstoa"        : (UC_Price p-sstoa)
            ,"gstoa"        : (UC_Price p-gstoa)
            }
        )
    )

    (defun URC_Zone1_Elite:object (account:string)
        @doc "The account's Elite standing and what the next tier costs. Account-specific, so \
            \ it is the only zone that can fail for one user and work for another -- another \
            \ reason it is not folded in with the global zones."
        (let*
            ( (ref-U|CT:module{OuronetConstantsV2} U|CT)
              (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-ELITE:module{EliteV3} ELITE)
              (ref-ATS:module{AutostakeV4} ATS)
              (ref-SWPI:module{SwapperIssueV5} SWPI)
              (total:decimal (ref-ELITE::URC_EliteAurynzSupply account))
              (et:[decimal] (ref-U|CT::CT_ET))
              (et-last:decimal (at (- (length et) 1) et))
              (next:decimal
                (if (>= total et-last)
                    0.0
                    (- (fold (lambda (acc:decimal tier:decimal)
                                (if (and (> tier total) (< tier acc)) tier acc))
                             et-last et)
                       total)))
              (ids:[string] (URC_IndexIds))
              (ih-a:decimal (ref-ATS::URC_Index (at 0 ids)))
              (ih-e:decimal (ref-ATS::URC_Index (at 1 ids)))
              (ouro-next:decimal (floor (fold (*) 1.0 [next ih-a ih-e]) 24)) )
            {"zone-ok"          : true
            ,"elite-name"       : (ref-DALOS::UR_Elite-Name account)
            ,"elite-tier"       : (ref-DALOS::UR_Elite-Tier account)
            ,"total-aurynz"     : (UC_Amount total)
            ,"aurynz-next"      : (UC_Amount next)
            ,"ouro-next"        : (UC_Amount ouro-next)
            ,"price-next"       : (UC_Price
                                    (floor (* (ref-SWPI::URC_OuroPrimordialPrice) ouro-next) 24))
            }
        )
    )

    (defun URC_Zone3_Network:object ()
        @doc "Network-wide toggles and spend counters. \
            \ \
            \ THE ACCOUNT COUNT IS DELIBERATELY ABSENT. The old header carried \
            \ (length (keys DALOS.DALOS|AccountTable)) here -- a scan of ANOTHER module's \
            \ table, which Pact admin-gates in transactional mode and a node permits in /local \
            \ only when started with --allowReadsInLocal. It does work live today, so this is \
            \ not a bug being fixed; it is a dependency being made deliberate. If the count is \
            \ wanted, it belongs in its own function so that needing it cannot take the rest \
            \ of the zone down with it."
        (let
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-SWP:module{SwapperV5} SWP) )
            {"zone-ok"          : true
            ,"ignis-collection" : (if (ref-DALOS::UR_VirtualToggle) "ON" "OFF")
            ,"stoa-collection"  : (if (ref-DALOS::UR_NativeToggle) "ON" "OFF")
            ,"asymmetric"       : (if (ref-SWP::UR_Asymetric) "ON" "OFF")
            ,"liquid-boost"     : (if (ref-SWP::UR_LiquidBoost) "ON" "OFF")
            ,"ignis-spent"      : (ref-DALOS::UR_VirtualSpent)
            ,"stoa-spent"       : (ref-DALOS::UR_NativeSpent)
            }
        )
    )

    (defun URC_ResidentIgnis:string (account:string)
        @doc "The account's resident IGNIS. One read, no composition -- kept separate because \
            \ it is the single value the header needs that cannot fail for any global reason."
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS))
            (UC_Amount (ref-DALOS::UR_TF_AccountSupply account false))
        )
    )

    ;;=======================================================================================
    ;;  THE ACCOUNT COUNT IS NOT HERE, AND THAT IS THE GATE'S RULING, NOT A PREFERENCE.
    ;;
    ;;  DPL-UR::URC_0001_HeaderV3 reported it as `z3-v1` via
    ;;  `(length (keys DALOS.DALOS|AccountTable))` -- a scan of ANOTHER module's table. Pact
    ;;  admin-gates those on the OWNING module, so the call is LOCAL-ONLY: it aborts in
    ;;  transactional mode and works in `/local` only on a node started with
    ;;  `--allowReadsInLocal`.
    ;;
    ;;  `_conformance.py`'s `cross-module-scan` rule tolerates that ONLY while such a function
    ;;  has ZERO Pact callers -- "a premise nobody re-checks is a premise that quietly stops
    ;;  being true". Factoring the scan into a named `URH_AccountCount` and CALLING it from the
    ;;  composer broke exactly that premise and turned the observation into a violation. The
    ;;  rule's own prescribed fix is to move the scan into the owning module as a `URH_*` and
    ;;  reach it by modref -- and DALOS does have `URH_AccountCounter`, but it is NOT declared
    ;;  in DALOS's interface, so no modref can reach it, and it returns the sentence
    ;;  "Ouronet has N real Accounts!" rather than a number.
    ;;
    ;;  So the field is dropped, and the header is BETTER for it on every axis but one:
    ;;    - no cross-module scan, so no `--allowReadsInLocal` dependency at all;
    ;;    - no module-admin grant needed to call or to test it;
    ;;    - EVERY zone now degrades, where `z3-v1` was the one field that could take the whole
    ;;      page down because a scan cannot live inside a `try`.
    ;;
    ;;  A UI that wants the number calls `ouronet-ns.DALOS.URH_AccountCounter` directly. That
    ;;  is DALOS scanning its OWN table -- same-module, not admin-gated -- so it is cheaper
    ;;  there than it ever was here. It costs one extra round trip for one vanity statistic,
    ;;  which is the honest price of the header never blanking again.
    ;;=======================================================================================

    (defun URC_01|Header:object (account:string)
        @doc "THE HEADER, IN ONE CALL. Flat, with exactly the keys DPL-UR::URC_0001_HeaderV3 \
            \ returned, so a consumer swaps the module path and changes nothing else. \
            \ \
            \ ONE READ PER PAGE is the rule (owner, 2026-09-24): a page should cost one \
            \ round trip, not five. The per-zone functions above are internal structure that \
            \ happens to be callable -- they are for diagnosis, not for the page to assemble. \
            \ A UI calling four of them would pay four round trips for the same answer. \
            \ \
            \ EACH ZONE IS STILL WRAPPED IN `try`, so the split still buys what it was for: a \
            \ zone that cannot read leaves its fields at placeholder and sets its `zN-ok` \
            \ false, while the other three render. The old header was one eager `let` -- any \
            \ single failure returned nothing at all and named the innermost form rather than \
            \ the zone that owned it. \
            \ \
            \ EVERY FIELD DEGRADES. There is no exception, which there was until the account \
            \ count was dropped -- see the banner above URC_01|Header for why it went and \
            \ where a UI gets it instead. `z3-v1` is now a placeholder."
        (let*
            ( (z1:object (try (UDC_ZeroZone) (URC_Zone1_Elite account)))
              (z2:object (try (UDC_ZeroZone) (URC_Zone2_Indices)))
              (z3:object (try (UDC_ZeroZone) (URC_Zone3_Network)))
              (z4:object (try (UDC_ZeroZone) (URC_Zone4_Prices)))
              (k1:bool (at "zone-ok" z1)) (k2:bool (at "zone-ok" z2))
              (k3:bool (at "zone-ok" z3)) (k4:bool (at "zone-ok" z4))
              (dash:string "--") )
            {"z1-ok" : k1, "z2-ok" : k2, "z3-ok" : k3, "z4-ok" : k4
            ;;Zone 1 -- Elite standing
            ,"z1-t1" : (if k1 (at "elite-name" z1) dash)
            ,"z1-v1" : (if k1 (at "elite-tier" z1) dash)
            ,"z1-t2" : "Total Ξ₳"
            ,"z1-v2" : (if k1 (at "total-aurynz" z1) dash)
            ,"z1-t3" : "Ξ₳ for Next Tier"
            ,"z1-v3" : (if k1 (at "aurynz-next" z1) dash)
            ,"z1-t4" : "OURO for Next Tier"
            ,"z1-v4" : (if k1 (at "ouro-next" z1) dash)
            ,"z1-t5" : "$ for Next Tier"
            ,"z1-v5" : (if k1 (at "price-next" z1) dash)
            ;;Zone 2 -- the four indices
            ,"z2-t1" : (if k2 (at "auryndex-name" z2) dash)
            ,"z2-v1" : (if k2 (at "auryndex" z2) dash)
            ,"z2-t2" : (if k2 (at "eauryndex-name" z2) dash)
            ,"z2-v2" : (if k2 (at "eauryndex" z2) dash)
            ,"z2-t3" : (if k2 (at "silverpillar-name" z2) dash)
            ,"z2-v3" : (if k2 (at "silverpillar" z2) dash)
            ,"z2-t4" : (if k2 (at "goldenpillar-name" z2) dash)
            ,"z2-v4" : (if k2 (at "goldenpillar" z2) dash)
            ,"z2-t5" : (if k2 (format "{} Global Nonces:" [(at "hibernated-gstoa-id" z2)]) dash)
            ,"z2-v5" : (if k2 (at "hibernated-gstoa-nonces" z2) 0)
            ;;Zone 3 -- network. z3-v1 is a placeholder; see the banner above this function.
            ,"z3-t1" : "Ouronet Accounts:"
            ,"z3-v1" : dash
            ,"z3-t2" : "IGNIS / STOA Gas Collection:"
            ,"z3-v2" : (if k3 (format "{} / {}"
                                [(at "ignis-collection" z3) (at "stoa-collection" z3)]) dash)
            ,"z3-t3" : "Asym. Liq. Prov. / Liq. Boost:"
            ,"z3-v3" : (if k3 (format "{} / {}"
                                [(at "asymmetric" z3) (at "liquid-boost" z3)]) dash)
            ,"z3-t4" : "Ouronet IGNIS spent:"
            ,"z3-v4" : (if k3 (at "ignis-spent" z3) 0.0)
            ,"z3-t5" : "Ouronet STOA spent"
            ,"z3-v5" : (if k3 (at "stoa-spent" z3) 0.0)
            ;;Zone 4 -- prices
            ,"z4-t1" : "IGNIS"
            ,"z4-v1" : (if k4 (at "ignis" z4) dash)
            ,"z4-t2" : "OURO"
            ,"z4-v2" : (if k4 (at "ouro" z4) dash)
            ,"z4-t3" : "AURYN / ELITEAURYN"
            ,"z4-v3" : (if k4 (format "{} / {}" [(at "auryn" z4) (at "eauryn" z4)]) dash)
            ,"z4-t4" : "STOA"
            ,"z4-v4" : (if k4 (at "wstoa" z4) dash)
            ,"z4-t5" : "SSTOA / GSTOA"
            ,"z4-v5" : (if k4 (format "{} / {}" [(at "sstoa" z4) (at "gstoa" z4)]) dash)
            ;;
            ,"resident-ignis" : (try "<unavailable>" (URC_ResidentIgnis account))
            }
        )
    )
)


;; ===========================================================================================
;; O-UI-TWO -- the dashboard body: primordial asset cards and the net-worth total.
;; ===========================================================================================
;; Second module of the READS_UI split. Template: 01_O-UI-ONE.pact. Rules: ../RULES.md.
;;
;; REPLACES DPL-UR::URC_0002_Primordials / _PrimordialsSingle / _PrimordialsMulti, which are the
;; same defect as URC_0001_HeaderV3 at twice the size: ONE eager `let` with roughly SIXTY
;; bindings feeding one flat object of ~70 keys. Every asset card in the dashboard body depends
;; on every other one loading. A single missing token row blanks the whole wallet view.
;;
;; The split is BY ASSET CARD, because that is both how it renders and how it fails: OURO, IGNIS,
;; AURYN, ELITEAURYN, UrStoa, Stoa, SilverStoa, GoldenStoa, plus the aggregate and the Codex
;; balance. Ten functions, each independently callable, composed by URC_01|Dashboard with `try`.
;;
;; ------------------------------------------------------------------------------------------
;; WHY EACH CARD RECOMPUTES ITS OWN PRICE
;; ------------------------------------------------------------------------------------------
;; URC_Prices is public and every card calls it, rather than a composer computing it once and
;; passing it down. That is deliberate and it is the same reasoning as O-UI-ONE's zones: a
;; shared prelude restores exactly the all-or-nothing coupling the split removes. Prices depend
;; on live SWP pools and the STOA PID oracle -- the two most fragile dependencies in the module --
;; so a shared price prelude would mean any pricing failure blanks all eight cards again.
;;
;; MEASURED 2026-09-24, because the cost worry above deserved a number rather than a caveat:
;;     URC_Prices alone      8,280 gas
;;     one card             19,916 gas
;;     URC_01|Dashboard (all 10)  94,269 gas   -- under 1% of the 10,000,000 /local ceiling
;;     module deploy        45,143 gas   -- against DPL-UR's 211,588 for all 71 reads
;; So the duplication is free at this scale and the caveat was overcautious. Kept as a figure
;; rather than deleted: if a future card is expensive the composer is where it will show, and
;; the remedy is already available -- the UI calls only the cards it displays, which it can do
;; because every one of them is public.
;;
;; ------------------------------------------------------------------------------------------
;; TWO THINGS CARRIED OVER THAT ARE NOT MINE TO FIX IN A READ SPLIT
;; ------------------------------------------------------------------------------------------
;;  1. THE URSTOA VAULT ADDRESS IS A HARDCODED PRINCIPAL --
;;     "c:GjYbBFM0vxMs5FcmnFUW-LFoycd3Ef8wuP28vR6FG3k". It is a `coin` account, not an Ouronet
;;     entity id, so OuronetIdsV1 is the wrong home and _hardcodedids.py does not match its
;;     shape. Ported verbatim and named here so it is at least VISIBLE. It wants a decision:
;;     either a second registry for chain-level principals, or a reader on the module that owns
;;     the vault.
;;  2. `coin` IS REACHED TWO WAYS in the original -- a `ref-coin` modref AND a direct
;;     `coin.URC_URV|ClaimableRewards` call in the same `let`. Preserved as-is; changing which
;;     form is used is a behaviour question, not a split question.
;; ===========================================================================================


;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-TWO GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiTwoV1)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-TWO              (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_TWO_ADMIN)))
    (defcap GOV|O_UI_TWO_ADMIN ()          (enforce-guard GOV|MD_O-UI-TWO))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{3}  CST
    (defconst URSTOA-VAULT "c:GjYbBFM0vxMs5FcmnFUW-LFoycd3Ef8wuP28vR6FG3k")

    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    (defun UDC_ZeroCard:object ()
        @doc "What a failing card yields from URC_01|Dashboard. `card-ok` false distinguishes a DEAD \
            \ card from one whose balances are legitimately zero -- a distinction the original \
            \ flat object could not express, because a failure produced no object at all."
        {"card-ok" : false}
    )

    ;;{5.2}  Compute [UC]
    (defun UC_Amount:string (amount:decimal)
        @doc "Four-decimal display form; sub-threshold reads as <0.0001 rather than 0.0."
        (let ((v:string (format "{}" [(floor amount 4)])))
            ;;AGAINST "0.0000", NOT "0.0". `(floor x 4)` always formats to four decimals, so
            ;;the string is never "0.0" and this branch was UNREACHABLE -- in every copy here,
            ;;and in DPL-UR::UC_FormatTokenAmount before them, which compared the formatted
            ;;STRING against the DECIMAL 0.0 and so could never match either. The `> 0.0` guard
            ;;keeps a genuine zero showing 0.0000: dust and nothing are different facts.
            (if (and (> amount 0.0) (= v "0.0000")) "<0.0001" v)
        )
    )
    (defun UC_Price:string (input-price:decimal)
        @doc "Dollar/cent display form with a floor below which a price reads as <0.001¢."
        (if (< input-price 0.00001)
            "<0.001¢"
            (if (< input-price 1.00)
                (format "{}¢" [(floor (* input-price 100.0) 3)])
                (format "{}$" [(floor input-price 2)])
            )
        )
    )
    (defun UC_PickId:string (derived:[string] fallback:string)
        @doc "Derived first, registry as fallback. See O-UI-ONE's copy for the full reasoning: \
            \ a derived id is the only form a sandbox can test, a registry id is the only form \
            \ proven on mainnet, and an unset reverse index returns [\"|\"] rather than [] -- a \
            \ sentinel, which is why this is an explicit check and not a `try`."
        (let ((ref-U|CT:module{OuronetConstantsV2} U|CT))
            (if (= (length derived) 0)
                fallback
                (if (= (at 0 derived) (ref-U|CT::CT_BAR)) fallback (at 0 derived))
            )
        )
    )

    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    (defun URC_Value:decimal (id:string amount:decimal price:decimal)
        @doc "Amount times price, floored to the token's own precision."
        (let ((ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF))
            (floor (* amount price) (ref-DPTF::UR_Decimals id))
        )
    )

    (defun URC_Prices:[decimal] ()
        @doc "Dollar prices for the seven priced primordials, in order: \
            \ OURO, IGNIS, AURYN, ELITEAURYN, WSTOA, SSTOA, GSTOA. \
            \ \
            \ Public and called per card rather than computed once and passed down -- see the \
            \ file header. IGNIS is a fixed 0.01 by definition, not a market price."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-ATS:module{AutostakeV4} ATS)
              (ref-SWPI:module{SwapperIssueV5} SWPI)
              (ref-DIA:module{DiaStoaPidV2} U|CT)
              (idx-a:string (UC_PickId (ref-DPTF::UR_RewardBearingToken (ref-DALOS::UR_AurynID))
                                       OuronetIdsV1.IDX_AURYNDEX))
              (idx-e:string (UC_PickId (ref-DPTF::UR_RewardBearingToken (ref-DALOS::UR_EliteAurynID))
                                       OuronetIdsV1.IDX_EAURYNDEX))
              (idx-s:string (UC_PickId (ref-DPTF::UR_RewardBearingToken (ref-DALOS::UR_SilverStoaID))
                                       OuronetIdsV1.IDX_SILVERPILLAR))
              (idx-g:string (UC_PickId (ref-DPTF::UR_RewardToken (ref-DALOS::UR_SilverStoaID))
                                       OuronetIdsV1.IDX_GOLDENPILLAR))
              (p-ouro:decimal (ref-SWPI::URC_OuroPrimordialPrice))
              (p-auryn:decimal (floor (* p-ouro (ref-ATS::URC_Index idx-a)) 24))
              (p-eauryn:decimal (floor (* p-auryn (ref-ATS::URC_Index idx-e)) 24))
              (p-wstoa:decimal (ref-DIA::UR_STOA-PID|Price))
              (p-sstoa:decimal (floor (* p-wstoa (ref-ATS::URC_Index idx-s)) 24))
              (p-gstoa:decimal (floor (* p-sstoa (ref-ATS::URC_Index idx-g)) 24)) )
            [p-ouro 0.01 p-auryn p-eauryn p-wstoa p-sstoa p-gstoa]
        )
    )

    (defun URC_Ouro:object (account:string)
        @doc "The OURO card: held, virtual, dispo capacity, and global supply. \
            \ `dispo-capacity` is the ABSOLUTE value of URC_MinimumOuro -- a negative minimum \
            \ is a credit, and the card shows it as a positive capacity."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-TFT:module{TrueFungibleTransferV5} TFT)
              (id:string (ref-DALOS::UR_OuroborosID))
              (p:decimal (at 0 (URC_Prices)))
              (held:decimal (ref-DPTF::UR_AccountSupply id account))
              (virtual:decimal (ref-TFT::URC_VirtualOuro account))
              (dispo:decimal (abs (ref-TFT::URC_MinimumOuro account)))
              (supply:decimal (ref-DPTF::UR_Supply id)) )
            {"card-ok" : true, "id" : id, "name" : (ref-DPTF::UR_Name id), "price" : (UC_Price p)
            ,"balance" : (UC_Amount held)      , "balance-hover" : held
            ,"balance-vid" : (UC_Price (URC_Value id held p))
            ,"v-balance" : (UC_Amount virtual) , "v-balance-hover" : virtual
            ,"v-balance-vid" : (UC_Price (URC_Value id virtual p))
            ,"dispo-capacity" : (UC_Amount dispo), "dispo-capacity-hover" : dispo
            ,"dispo-capacity-vid" : (UC_Price (URC_Value id dispo p))
            ,"supply" : (UC_Amount supply)     , "supply-hover" : supply
            ,"supply-vid" : (UC_Price (URC_Value id supply p))}
        )
    )

    (defun URC_Ignis:object (account:string)
        @doc "The IGNIS card, plus both gas-discount strings. IGNIS is priced at a flat 0.01 by \
            \ definition rather than by a pool, so this card cannot fail on pricing."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (id:string (ref-DALOS::UR_IgnisID))
              (p:decimal 0.01)
              (held:decimal (ref-DPTF::UR_AccountSupply id account))
              (supply:decimal (ref-DPTF::UR_Supply id))
              (i-d:decimal (ref-DALOS::URC_IgnisGasDiscount account))
              (s-d:decimal (ref-DALOS::URC_StoaGasDiscount account)) )
            {"card-ok" : true, "id" : id, "name" : (ref-DPTF::UR_Name id), "price" : (UC_Price p)
            ,"balance" : (UC_Amount held)  , "balance-hover" : held
            ,"balance-vid" : (UC_Price (URC_Value id held p))
            ,"supply" : (UC_Amount supply) , "supply-hover" : supply
            ,"supply-vid" : (UC_Price (URC_Value id supply p))
            ,"ignis-discount-text" :
                (format "IGNIS Discount {}% (You pay only {}% of IGNIS costs)"
                        [(* (- 1.0 i-d) 100.0) (* i-d 100.0)])
            ,"stoa-discount-text" :
                (format "STOA Discount {}% (You pay only {}% of STOA costs)"
                        [(* (- 1.0 s-d) 100.0) (* s-d 100.0)])}
        )
    )

    (defun URC_Auryn:object (account:string)
        @doc "The AURYN card: held and global supply."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (id:string (ref-DALOS::UR_AurynID))
              (p:decimal (at 2 (URC_Prices)))
              (held:decimal (ref-DPTF::UR_AccountSupply id account))
              (supply:decimal (ref-DPTF::UR_Supply id)) )
            {"card-ok" : true, "id" : id, "name" : (ref-DPTF::UR_Name id), "price" : (UC_Price p)
            ,"balance" : (UC_Amount held)  , "balance-hover" : held
            ,"balance-vid" : (UC_Price (URC_Value id held p))
            ,"supply" : (UC_Amount supply) , "supply-hover" : supply
            ,"supply-vid" : (UC_Price (URC_Value id supply p))}
        )
    )

    (defun URC_EliteAuryn:object (account:string)
        @doc "The ELITEAURYN card, including how much more is needed for the next Elite tier. \
            \ `next` counts across ALL Elite-Auryn variants (ELITE::URC_EliteAurynzSupply), not \
            \ just the native balance on this card -- which is why the two numbers differ."
        (let*
            ( (ref-U|CT:module{OuronetConstantsV2} U|CT)
              (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-ELITE:module{EliteV3} ELITE)
              (id:string (ref-DALOS::UR_EliteAurynID))
              (p:decimal (at 3 (URC_Prices)))
              (held:decimal (ref-DPTF::UR_AccountSupply id account))
              (supply:decimal (ref-DPTF::UR_Supply id))
              (total:decimal (ref-ELITE::URC_EliteAurynzSupply account))
              (et:[decimal] (ref-U|CT::CT_ET))
              (et-last:decimal (at (- (length et) 1) et))
              (next:decimal
                (if (>= total et-last)
                    0.0
                    (- (fold (lambda (acc:decimal tier:decimal)
                                (if (and (> tier total) (< tier acc)) tier acc))
                             et-last et)
                       total))) )
            {"card-ok" : true, "id" : id, "name" : (ref-DPTF::UR_Name id), "price" : (UC_Price p)
            ,"balance" : (UC_Amount held)  , "balance-hover" : held
            ,"balance-vid" : (UC_Price (URC_Value id held p))
            ,"next" : (UC_Amount next)     , "next-hover" : next
            ,"next-vid" : (UC_Price (URC_Value id next p))
            ,"supply" : (UC_Amount supply) , "supply-hover" : supply
            ,"supply-vid" : (UC_Price (URC_Value id supply p))}
        )
    )

    (defun URC_UrStoa:object (account:string)
        @doc "The UrStoa card: the vault's claimable rewards and total STOA, plus this \
            \ account's wrapped UrStoa. \
            \ \
            \ THE VAULT ADDRESS IS A HARDCODED PRINCIPAL (URSTOA-VAULT). It is a `coin` account, \
            \ not an Ouronet entity id, so OuronetIdsV1 is the wrong home for it and \
            \ _hardcodedids.py does not match its shape. Carried over from \
            \ DPL-UR::URC_0002_PrimordialsSingle verbatim and named so it is visible."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-coin:module{stoa-ns.stoic-fungible-v1} coin)
              (ref-urcoin:module{stoa-ns.ur-stoic-fungible-v1} coin)
              (id:string (ref-DALOS::UR_UrStoaID))
              (payment-key:string (ref-DALOS::UR_AccountStoa account))
              (earnings:decimal (coin.URC_URV|ClaimableRewards payment-key))
              (vault-supply:decimal (ref-coin::UR_Balance URSTOA-VAULT)) )
            {"card-ok" : true, "id" : id
            ,"payment-key-balance" : (try 0.0 (ref-urcoin::UR_UR|Balance payment-key))
            ,"vault-balance" : (coin.UR_URV|UserSupply payment-key)
            ,"vault-earnings" : (UC_Amount earnings), "vault-earnings-hover" : earnings
            ,"vault-stoa-supply" : (UC_Amount vault-supply)
            ,"vault-stoa-supply-hover" : vault-supply
            ,"wrapped-balance" : (ref-DPTF::UR_AccountSupply id account)}
        )
    )

    (defun URC_Stoa:object (account:string)
        @doc "The STOA card: the NATIVE coin balance on the account's payment key and the \
            \ WRAPPED WSTOA balance inside Ouronet. Two different ledgers, one card -- which is \
            \ why the native read is wrapped in `try`: an account with no coin row is normal, \
            \ not an error."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-coin:module{stoa-ns.stoic-fungible-v1} coin)
              (id:string (ref-DALOS::UR_WrappedStoaID))
              (p:decimal (at 4 (URC_Prices)))
              (payment-key:string (ref-DALOS::UR_AccountStoa account))
              (native:decimal (try 0.0 (ref-coin::UR_Balance payment-key)))
              (wrapped:decimal (ref-DPTF::UR_AccountSupply id account))
              (supply:decimal (ref-DPTF::UR_Supply id)) )
            {"card-ok" : true, "id" : id, "name" : (ref-DPTF::UR_Name id), "price" : (UC_Price p)
            ,"native-balance" : (UC_Amount native), "native-balance-hover" : native
            ,"native-balance-vid" : (UC_Price (URC_Value id native p))
            ,"wrapped-balance" : (UC_Amount wrapped), "wrapped-balance-hover" : wrapped
            ,"wrapped-balance-vid" : (UC_Price (URC_Value id wrapped p))
            ,"wrapped-total-supply" : (UC_Amount supply)
            ,"wrapped-total-supply-hover" : supply
            ,"wrapped-total-supply-vid" : (UC_Price (URC_Value id supply p))}
        )
    )

    (defun URC_SilverStoa:object (account:string)
        @doc "The SSTOA card: held and global supply."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (id:string (ref-DALOS::UR_SilverStoaID))
              (p:decimal (at 5 (URC_Prices)))
              (held:decimal (ref-DPTF::UR_AccountSupply id account))
              (supply:decimal (ref-DPTF::UR_Supply id)) )
            {"card-ok" : true, "id" : id, "name" : (ref-DPTF::UR_Name id), "price" : (UC_Price p)
            ,"balance" : (UC_Amount held)  , "balance-hover" : held
            ,"balance-vid" : (UC_Price (URC_Value id held p))
            ,"supply" : (UC_Amount supply) , "supply-hover" : supply
            ,"supply-vid" : (UC_Price (URC_Value id supply p))}
        )
    )

    (defun URC_GoldenStoa:object (account:string)
        @doc "The GSTOA card: liquid held, HIBERNATED held (a DPOF, counted across nonces), and \
            \ the two summed. \
            \ \
            \ GSTOA IS DERIVED THROUGH THE POOL, not DALOS::UR_GoldenStoaID, and that is \
            \ deliberate -- UR_GoldenStoaID reads BAR in the REPL fixture, so the DALOS route \
            \ leaves this card unrunnable in test. Measured 2026-09-24: \
            \ SSTOA -> KORIndex -> PSTOA -> H|PSTOA resolves in the fixture and on chain alike. \
            \ \
            \ THE NONCE COUNT IS NOT HERE. It needs DPOF::URH_AccountNonces, which is a `select`, \
            \ and a `select` cannot run inside a `try` -- see URH_GoldenStoaNonces below. Keeping \
            \ it here would make this card untriable and take the whole composer down with it."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
              (ref-ATS:module{AutostakeV4} ATS)
              (idx-g:string (UC_PickId (ref-DPTF::UR_RewardToken (ref-DALOS::UR_SilverStoaID))
                                       OuronetIdsV1.IDX_GOLDENPILLAR))
              (id:string (ref-ATS::UR_ColdRewardBearingToken idx-g))
              (hid:string (ref-DPTF::UR_Hibernation id))
              (p:decimal (at 6 (URC_Prices)))
              (liquid:decimal (ref-DPTF::UR_AccountSupply id account))
              (hib:decimal (ref-DPOF::UR_AccountSupply hid account))
              (total:decimal (+ liquid hib))
              (supply:decimal (ref-DPTF::UR_Supply id)) )
            {"card-ok" : true, "id" : id, "hibernated-id" : hid
            ,"name" : (ref-DPTF::UR_Name id), "price" : (UC_Price p)
            ,"balance" : (UC_Amount liquid), "balance-hover" : liquid
            ,"balance-vid" : (UC_Price (URC_Value id liquid p))
            ,"hibernated-balance" : (UC_Amount hib), "hibernated-balance-hover" : hib
            ,"hibernated-balance-vid" : (UC_Price (URC_Value id hib p))
            ,"total-balance" : (UC_Amount total), "total-balance-hover" : total
            ,"total-balance-vid" : (UC_Price (URC_Value id total p))
            ,"supply" : (UC_Amount supply), "supply-hover" : supply
            ,"supply-vid" : (UC_Price (URC_Value id supply p))}
        )
    )

    (defun URH_GoldenStoaNonces:object (account:string)
        @doc "How many distinct nonces the account's hibernated GoldenStoa is spread across. \
            \ \
            \ SEPARATE, AND `URH_` PREFIXED, FOR A HARD REASON. This calls \
            \ DPOF::URH_AccountNonces, which is a `select` -- a full table scan. Pact evaluates \
            \ a `try` body in READ-ONLY mode, and `select` and `keys` are disallowed there. So \
            \ any card containing this could not be wrapped in `try`, and an untriable card in \
            \ the composer aborts the WHOLE object -- which is exactly the all-or-nothing \
            \ behaviour this module exists to remove. \
            \ \
            \ Measured 2026-09-24: with the scan inline, URC_01|Dashboard died on \
            \ \"Operation disallowed in read-only or sys-only mode\" at 06_DPOF.pact:1857, while \
            \ every card still passed when called individually. \
            \ \
            \ Deliberately NOT in URC_01|Dashboard. A caller that wants the count asks for it, and \
            \ pays a scan to get it."
        (let*
            ( (ref-U|CT:module{OuronetConstantsV2} U|CT)
              (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
              (ref-ATS:module{AutostakeV4} ATS)
              ;;THE DERIVATION IS GUARDED, THE SELECT IS NOT, AND THAT SPLIT IS THE WHOLE POINT.
              ;;Everything needed to reach the hibernated id is plain reads, so it fits inside a
              ;;`try`; the nonce `select` that follows cannot, because `try` runs its body in
              ;;read-only mode. Guarding the half that CAN be guarded is what lets the composer
              ;;call this function outside a try without risking the whole dashboard.
              (hid:string
                (try (ref-U|CT::CT_BAR)
                     (ref-DPTF::UR_Hibernation
                       (ref-ATS::UR_ColdRewardBearingToken
                         (UC_PickId (ref-DPTF::UR_RewardToken (ref-DALOS::UR_SilverStoaID))
                                    OuronetIdsV1.IDX_GOLDENPILLAR))))) )
            (if (= hid (ref-U|CT::CT_BAR))
                {"card-ok" : false
                ,"hibernated-id" : (ref-U|CT::CT_BAR)
                ,"nonces" : 0
                ,"balance-nonces" : "--"
                ,"balance-nonces-hover" : "--"}
                (let
                    ( (hib:decimal (ref-DPOF::UR_AccountSupply hid account))
                      (n:integer (length (ref-DPOF::URH_AccountNonces account hid))) )
                    {"card-ok" : true
                    ,"hibernated-id" : hid
                    ,"nonces" : n
                    ,"balance-nonces" : (format "{} ({})" [(UC_Amount hib) n])
                    ,"balance-nonces-hover" :
                        (format "Exactly {} Hibernated GoldenStoa over {} {}"
                                [hib n (if (= 1 n) "single Nonce" "Nonces")])}
                )
            )
        )
    )

    (defun URC_Totals:object (account:string)
        @doc "Net worth, in the two forms the original produced: with OURO, and with OURO plus \
            \ the dispo credit. \
            \ \
            \ This recomputes every balance rather than summing the cards, and that is the one \
            \ place in this module where duplication is load-bearing: a total assembled from \
            \ cards would silently UNDERCOUNT whenever a card failed, reporting a smaller net \
            \ worth as though it were a real one. Recomputing means the total either is correct \
            \ or fails outright -- and a failed total is visible, where a quiet undercount is not."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
              (ref-TFT:module{TrueFungibleTransferV5} TFT)
              (ref-ATS:module{AutostakeV4} ATS)
              (ref-coin:module{stoa-ns.stoic-fungible-v1} coin)
              (pp:[decimal] (URC_Prices))
              (ouro:string (ref-DALOS::UR_OuroborosID))
              (ignis:string (ref-DALOS::UR_IgnisID))
              (auryn:string (ref-DALOS::UR_AurynID))
              (eauryn:string (ref-DALOS::UR_EliteAurynID))
              (wstoa:string (ref-DALOS::UR_WrappedStoaID))
              (sstoa:string (ref-DALOS::UR_SilverStoaID))
              (gstoa:string (ref-ATS::UR_ColdRewardBearingToken
                              (UC_PickId (ref-DPTF::UR_RewardToken sstoa)
                                         OuronetIdsV1.IDX_GOLDENPILLAR)))
              (gstoa-total:decimal (+ (ref-DPTF::UR_AccountSupply gstoa account)
                                      (ref-DPOF::UR_AccountSupply
                                        (ref-DPTF::UR_Hibernation gstoa) account)))
              (core:decimal
                (fold (+) 0.0
                    [ (URC_Value ignis  (ref-DPTF::UR_AccountSupply ignis account)  (at 1 pp))
                      (URC_Value auryn  (ref-DPTF::UR_AccountSupply auryn account)  (at 2 pp))
                      (URC_Value eauryn (ref-DPTF::UR_AccountSupply eauryn account) (at 3 pp))
                      (URC_Value wstoa  (try 0.0 (ref-coin::UR_Balance
                                          (ref-DALOS::UR_AccountStoa account)))     (at 4 pp))
                      (URC_Value wstoa  (ref-DPTF::UR_AccountSupply wstoa account)  (at 4 pp))
                      (URC_Value sstoa  (ref-DPTF::UR_AccountSupply sstoa account)  (at 5 pp))
                      (URC_Value gstoa  gstoa-total                                 (at 6 pp)) ]))
              (with-ouro:decimal
                (+ core (URC_Value ouro (ref-DPTF::UR_AccountSupply ouro account) (at 0 pp))))
              (with-vouro:decimal
                (+ with-ouro
                   (URC_Value ouro (abs (ref-TFT::URC_MinimumOuro account)) (at 0 pp)))) )
            {"card-ok" : true
            ,"total-value" : (UC_Price with-ouro)
            ,"total-value-with-vouro" : (UC_Price with-vouro)}
        )
    )

    (defun URC_Codex:object (codex-accounts:[string])
        @doc "Aggregate resident IGNIS across a Codex's accounts. Takes the account LIST from \
            \ the caller -- the Codex membership lives client-side, and a read module has no \
            \ business scanning for it."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (id:string (ref-DALOS::UR_IgnisID))
              (total:decimal
                (fold (+) 0.0
                    (map (lambda (a:string) (ref-DALOS::UR_TF_AccountSupply a false))
                         codex-accounts))) )
            {"card-ok" : true
            ,"codex-balance" : (UC_Amount total)
            ,"codex-balance-hover" : total
            ,"codex-balance-vid" : (UC_Price (URC_Value id total 0.01))}
        )
    )

    ;;=======================================================================================
    ;;  CLIENT READS -- the numbered `URC_NN|Name` functions below are the ONLY ones a UI
    ;;  calls. Everything above this line is an internal component they compose.
    ;;
    ;;  ONE READ PER PAGE. A page costs one round trip, not five. The components are public
    ;;  because they are the diagnosis tool -- when a client read comes back with a zone or
    ;;  card flagged dead, you call that component directly to find out why -- but a UI that
    ;;  assembles a page from components is paying N round trips for one answer.
    ;;
    ;;  The numbering is a watchlist. These are the functions with external consumers, so
    ;;  these are the ones whose SHAPE is a contract: renaming a field here breaks an app,
    ;;  renaming one above breaks nothing. Keeping them in a numbered block at the bottom of
    ;;  the URC section means that surface is countable at a glance rather than inferred.
    ;;=======================================================================================
    (defun URC_01|Dashboard:[object] (account:string codex-accounts:[string])
        @doc "THE DASHBOARD BODY, IN ONE CALL. Returns a TWO-ELEMENT LIST -- [single, codex] -- \
            \ with exactly the keys DPL-UR::URC_0002_Primordials returned, so a consumer swaps \
            \ the module path and changes nothing else. \
            \ \
            \ THE LIST SHAPE IS THE CONTRACT, not a style choice: ouronet-core's parseResponse \
            \ reads `data[0]` for the account object and `data[1]` for the Codex balance. An \
            \ object with two members would be cleaner and would break every caller. \
            \ \
            \ ONE READ PER PAGE. The ten card functions above are internal components that \
            \ happen to be callable -- they are the diagnosis tool, not the page's assembly \
            \ kit. A UI calling ten of them pays ten round trips for one answer. \
            \ \
            \ EVERY CARD IS WRAPPED IN `try`, so a card that cannot read leaves its fields at \
            \ placeholder and flags itself in `<name>-ok`, while the rest render. The original \
            \ was a single eager `let` of ~60 bindings: one missing token row returned NOTHING \
            \ and blanked the whole wallet view. \
            \ \
            \ `hgstoa-balance-nonces` READS \"<amount> (<nonce-count>)\", and getting that right \
            \ took two attempts. The count needs DPOF::URH_AccountNonces, a `select`, and a \
            \ `select` cannot run inside a `try` -- so the first cut moved it out to \
            \ URH_GoldenStoaNonces and left this key carrying the amount ALONE, calling the loss \
            \ deliberate. It was not defensible: the key is a WIRE FORMAT the dashboard renders \
            \ verbatim, so dropping half its content is a visible regression, and no caller was \
            \ ever wired to the replacement. \"12847.2547\" where \"12847.2547 (3)\" belongs. \
            \ \
            \ The constraint was real and the conclusion was wrong. `try` forbids a select in \
            \ its BODY; it does not forbid a select in the same `let` as other try-wrapped \
            \ bindings. So URH_GoldenStoaNonces is bound here OUTSIDE any try, and it guards \
            \ its own id derivation internally -- answering card-ok false instead of throwing \
            \ -- which is what makes calling it from a composer safe. Same shape as \
            \ O-UI-NINE::URC_02|TokenEntry, which had already solved this."
        (let*
            ( (o:object (try (UDC_ZeroCard) (URC_Ouro account)))
              (i:object (try (UDC_ZeroCard) (URC_Ignis account)))
              (a:object (try (UDC_ZeroCard) (URC_Auryn account)))
              (e:object (try (UDC_ZeroCard) (URC_EliteAuryn account)))
              (u:object (try (UDC_ZeroCard) (URC_UrStoa account)))
              (w:object (try (UDC_ZeroCard) (URC_Stoa account)))
              (sv:object (try (UDC_ZeroCard) (URC_SilverStoa account)))
              (g:object (try (UDC_ZeroCard) (URC_GoldenStoa account)))
              ;;NOT in a `try` -- it holds a select, and it guards its own
              ;;derivation so it answers card-ok false rather than throwing.
              (gn:object (URH_GoldenStoaNonces account))
              (t:object (try (UDC_ZeroCard) (URC_Totals account)))
              (cx:object (try (UDC_ZeroCard) (URC_Codex codex-accounts)))
              (ko:bool (at "card-ok" o)) (ki:bool (at "card-ok" i))
              (ka:bool (at "card-ok" a)) (ke:bool (at "card-ok" e))
              (ku:bool (at "card-ok" u)) (kw:bool (at "card-ok" w))
              (ks:bool (at "card-ok" sv)) (kg:bool (at "card-ok" g))
              (kt:bool (at "card-ok" t)) (kc:bool (at "card-ok" cx))
              (d:string "--") (z:decimal 0.0) )
            [
            {"ouro-ok" : ko, "gas-ok" : ki, "auryn-ok" : ka, "eauryn-ok" : ke
            ,"urstoa-ok" : ku, "wstoa-ok" : kw, "sstoa-ok" : ks, "gstoa-ok" : kg
            ,"totals-ok" : kt
            ;;OURO
            ,"ouro-id" : (if ko (at "id" o) d), "ouro-name" : (if ko (at "name" o) d)
            ,"ouro-price" : (if ko (at "price" o) d)
            ,"ouro-balance" : (if ko (at "balance" o) d)
            ,"ouro-balance-hover" : (if ko (at "balance-hover" o) z)
            ,"ouro-balance-vid" : (if ko (at "balance-vid" o) d)
            ,"ouro-v-balance" : (if ko (at "v-balance" o) d)
            ,"ouro-v-balance-hover" : (if ko (at "v-balance-hover" o) z)
            ,"ouro-v-balance-vid" : (if ko (at "v-balance-vid" o) d)
            ,"ouro-dispo-capacity" : (if ko (at "dispo-capacity" o) d)
            ,"ouro-dispo-capacity-hover" : (if ko (at "dispo-capacity-hover" o) z)
            ,"ouro-dispo-capacity-vid" : (if ko (at "dispo-capacity-vid" o) d)
            ,"ouro-supply" : (if ko (at "supply" o) d)
            ,"ouro-supply-hover" : (if ko (at "supply-hover" o) z)
            ,"ouro-supply-vid" : (if ko (at "supply-vid" o) d)
            ;;IGNIS
            ,"gas-id" : (if ki (at "id" i) d), "gas-name" : (if ki (at "name" i) d)
            ,"gas-price" : (if ki (at "price" i) d)
            ,"gas-balance" : (if ki (at "balance" i) d)
            ,"gas-balance-hover" : (if ki (at "balance-hover" i) z)
            ,"gas-balance-vid" : (if ki (at "balance-vid" i) d)
            ,"gas-supply" : (if ki (at "supply" i) d)
            ,"gas-supply-hover" : (if ki (at "supply-hover" i) z)
            ,"gas-supply-vid" : (if ki (at "supply-vid" i) d)
            ,"gas-discount-text" : (if ki (at "ignis-discount-text" i) d)
            ,"stoa-discount-text" : (if ki (at "stoa-discount-text" i) d)
            ;;AURYN
            ,"auryn-id" : (if ka (at "id" a) d), "auryn-name" : (if ka (at "name" a) d)
            ,"auryn-price" : (if ka (at "price" a) d)
            ,"auryn-balance" : (if ka (at "balance" a) d)
            ,"auryn-balance-hover" : (if ka (at "balance-hover" a) z)
            ,"auryn-balance-vid" : (if ka (at "balance-vid" a) d)
            ,"auryn-supply" : (if ka (at "supply" a) d)
            ,"auryn-supply-hover" : (if ka (at "supply-hover" a) z)
            ,"auryn-supply-vid" : (if ka (at "supply-vid" a) d)
            ;;ELITEAURYN
            ,"eauryn-id" : (if ke (at "id" e) d), "eauryn-name" : (if ke (at "name" e) d)
            ,"eauryn-price" : (if ke (at "price" e) d)
            ,"eauryn-balance" : (if ke (at "balance" e) d)
            ,"eauryn-balance-hover" : (if ke (at "balance-hover" e) z)
            ,"eauryn-balance-vid" : (if ke (at "balance-vid" e) d)
            ,"eauryn-next" : (if ke (at "next" e) d)
            ,"eauryn-next-hover" : (if ke (at "next-hover" e) z)
            ,"eauryn-next-vid" : (if ke (at "next-vid" e) d)
            ,"eauryn-supply" : (if ke (at "supply" e) d)
            ,"eauryn-supply-hover" : (if ke (at "supply-hover" e) z)
            ,"eauryn-supply-vid" : (if ke (at "supply-vid" e) d)
            ;;UrStoa -- note `urstoa-vault-earning-hover` is singular in the original contract
            ,"urstoa-wrapped-id" : (if ku (at "id" u) d)
            ,"urstoa-payment-key-balance" : (if ku (at "payment-key-balance" u) z)
            ,"urstoa-vault-balance" : (if ku (at "vault-balance" u) z)
            ,"urstoa-vault-earnings" : (if ku (at "vault-earnings" u) d)
            ,"urstoa-vault-earning-hover" : (if ku (at "vault-earnings-hover" u) z)
            ,"urstoa-vault-stoa-supply" : (if ku (at "vault-stoa-supply" u) d)
            ,"urstoa-vault-stoa-supply-hover" : (if ku (at "vault-stoa-supply-hover" u) z)
            ,"urstoa-wrapped-balance" : (if ku (at "wrapped-balance" u) z)
            ;;STOA / WSTOA
            ,"wstoa-id" : (if kw (at "id" w) d), "wstoa-name" : (if kw (at "name" w) d)
            ,"wstoa-price" : (if kw (at "price" w) d)
            ,"wstoa-native-balance" : (if kw (at "native-balance" w) d)
            ,"wstoa-native-balance-hover" : (if kw (at "native-balance-hover" w) z)
            ,"wstoa-native-balance-vid" : (if kw (at "native-balance-vid" w) d)
            ,"wstoa-wrapped-balance" : (if kw (at "wrapped-balance" w) d)
            ,"wstoa-wrapped-balance-hover" : (if kw (at "wrapped-balance-hover" w) z)
            ,"wstoa-wrapped-balance-vid" : (if kw (at "wrapped-balance-vid" w) d)
            ,"wstoa-wrapped-total-supply" : (if kw (at "wrapped-total-supply" w) d)
            ,"wstoa-wrapped-total-supply-hover" : (if kw (at "wrapped-total-supply-hover" w) z)
            ,"wstoa-wrapped-total-supply-vid" : (if kw (at "wrapped-total-supply-vid" w) d)
            ;;SSTOA
            ,"sstoa-id" : (if ks (at "id" sv) d), "sstoa-name" : (if ks (at "name" sv) d)
            ,"sstoa-price" : (if ks (at "price" sv) d)
            ,"sstoa-balance" : (if ks (at "balance" sv) d)
            ,"sstoa-balance-hover" : (if ks (at "balance-hover" sv) z)
            ,"sstoa-balance-vid" : (if ks (at "balance-vid" sv) d)
            ,"sstoa-supply" : (if ks (at "supply" sv) d)
            ,"sstoa-supply-hover" : (if ks (at "supply-hover" sv) z)
            ,"sstoa-supply-vid" : (if ks (at "supply-vid" sv) d)
            ;;GSTOA -- hgstoa-balance-nonces carries the AMOUNT ONLY; see the @doc
            ,"gstoa-id" : (if kg (at "id" g) d), "gstoa-name" : (if kg (at "name" g) d)
            ,"hgstoa-id" : (if kg (at "hibernated-id" g) d)
            ,"gstoa-price" : (if kg (at "price" g) d)
            ,"gstoa-balance" : (if kg (at "balance" g) d)
            ,"gstoa-balance-hover" : (if kg (at "balance-hover" g) z)
            ,"gstoa-balance-vid" : (if kg (at "balance-vid" g) d)
            ,"hgstoa-balance-nonces" :
                (if (at "card-ok" gn) (at "balance-nonces" gn) (if kg (at "hibernated-balance" g) d))
            ,"hgstoa-balance-nonces-hover" :
                (if (at "card-ok" gn) (at "balance-nonces-hover" gn)
                                      (if kg (at "hibernated-balance-hover" g) z))
            ,"hgstoa-balance-nonces-vid" : (if kg (at "hibernated-balance-vid" g) d)
            ,"gstoa-total-balance" : (if kg (at "total-balance" g) d)
            ,"gstoa-total-balance-hover" : (if kg (at "total-balance-hover" g) z)
            ,"gstoa-total-balance-vid" : (if kg (at "total-balance-vid" g) d)
            ,"gstoa-supply" : (if kg (at "supply" g) d)
            ,"gstoa-supply-hover" : (if kg (at "supply-hover" g) z)
            ,"gstoa-supply-vid" : (if kg (at "supply-vid" g) d)
            ;;Totals
            ,"total-value" : (if kt (at "total-value" t) d)
            ,"total-value-with-vouro" : (if kt (at "total-value-with-vouro" t) d)
            }
            {"codex-ok" : kc
            ,"codex-balance" : (if kc (at "codex-balance" cx) d)
            ,"codex-balance-hover" : (if kc (at "codex-balance-hover" cx) z)
            ,"codex-balance-vid" : (if kc (at "codex-balance-vid" cx) d)}
            ]
        )
    )

)


;; ===========================================================================================
;; O-UI-THREE -- OuronetUI entity 3: ELITE ACCOUNT.
;; ===========================================================================================
;; Template: 01_O-UI-ONE.pact. Rules: ../RULES.md. Entity map: ../README.md.
;;
;; REPLACES DPL-UR::URC_0032_EliteAccount and URC_0035_EliteAccountRichList -- the only two
;; reads the Elite Account page makes (verified against src/hooks/useEliteAccount.ts and
;; useEliteRichList.ts).
;;
;; ------------------------------------------------------------------------------------------
;; INTERFACE BUMPED V1 -> V2 ON 2026-09-24. OUiThreeV1 is already on mainnet, and a deployed
;; Pact interface CANNOT be changed -- not even to add a function, not even byte-identically.
;; The two recovery reads appended below therefore arrive as OUiThreeV2, which carries the full
;; surface; the module implements only the latest, per the cascade rule. OUiThreeV1 stays
;; deployed and unimplemented, which costs nothing and is the only option Pact offers.
;;
;; TWO CLIENT READS, AND THEY ARE DELIBERATELY NOT COMPOSED TOGETHER
;; ------------------------------------------------------------------------------------------
;;   URC_01|EliteAccount  -- one account's panel. Six cards under `try`, flat 63-key output.
;;   URH_02|RichList      -- every Standard account, ranked. A SCAN. Standalone by necessity.
;;
;; The rich list cannot join the composer and the reason is structural, not stylistic: it runs
;; `(keys DALOS.DALOS|AccountTable)`, and Pact evaluates a `try` body in READ-ONLY mode where
;; `keys` is disallowed. Folding it in would make the panel abort wholesale instead of degrade.
;; It is also the one function here a page can render without -- a leaderboard is not the panel.
;;
;; `URH_` not `URC_`, so the cost is legible from the name. It is the heaviest read in the app.
;;
;; ------------------------------------------------------------------------------------------
;; THE TIER RULE IS DUPLICATED FROM O-UI-TWELVE ON PURPOSE -- read this before "fixing" it
;; ------------------------------------------------------------------------------------------
;; `UC_MaxSpecialFeeTargets` also exists in O-UI-TWELVE. Two copies of a rule is exactly how the
;; original defect happened: DPL-UR carried this logic twice and the copies disagreed, one
;; seeding its `or`-fold with `true` (whose identity is FALSE), so every owner below tier 2 was
;; told 7 targets instead of 1.
;;
;; So why copy it again? Because the alternative is worse. Calling O-UI-TWELVE from here would
;; make one read module a deploy dependency of another, and a read module being independently
;; redeployable is the single property this whole split buys. RULES.md rule 8 says the same of
;; formatters.
;;
;; WHAT MAKES THE DUPLICATION SAFE IS A TEST, NOT DISCIPLINE. RDUI-09 asserts that this copy and
;; O-UI-TWELVE's agree on every tier 0..7. Divergence fails the gate. That assertion is the
;; thing that was missing when the first two copies drifted -- not vigilance.
;; ===========================================================================================


;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-THREE GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiThreeV2)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-THREE             (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_THREE_ADMIN)))
    (defcap GOV|O_UI_THREE_ADMIN ()         (enforce-guard GOV|MD_O-UI-THREE))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{3}  CST
    (defconst BAR (let ((ref-U|CT:module{OuronetConstantsV2} U|CT)) (ref-U|CT::CT_BAR)))

    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    (defun UDC_ZeroCard:object ()
        @doc "What a failing card yields from URC_01|EliteAccount; `card-ok` false."
        {"card-ok" : false}
    )

    ;;{5.2}  Compute [UC]
    (defun UC_Amount:string (amount:decimal)
        @doc "Four-decimal display form; sub-threshold reads as <0.0001."
        (let ((v:string (format "{}" [(floor amount 4)])))
            ;;AGAINST "0.0000", NOT "0.0". `(floor x 4)` always formats to four decimals, so
            ;;the string is never "0.0" and this branch was UNREACHABLE -- in every copy here,
            ;;and in DPL-UR::UC_FormatTokenAmount before them, which compared the formatted
            ;;STRING against the DECIMAL 0.0 and so could never match either. The `> 0.0` guard
            ;;keeps a genuine zero showing 0.0000: dust and nothing are different facts.
            (if (and (> amount 0.0) (= v "0.0000")) "<0.0001" v)
        )
    )
    (defun UC_Index:string (index:decimal)
        @doc "Index display form: whole part, then four 3-digit groups of the fraction."
        (let*
            ( (fis:string (format "{}" [(floor index 12)]))
              (l1:string (take -3 fis)) (l2:string (take -3 (drop -3 fis)))
              (l3:string (take -3 (drop -6 fis))) (l4:string (take -3 (drop -9 fis)))
              (whole:string (drop -13 fis)) )
            (concat [whole ",[" l4 "." l3 "." l2 "." l1 "]"])
        )
    )
    (defun UC_MaxSpecialFeeTargets:integer (major:integer)
        @doc "How many SWP special-fee targets an Elite major tier permits. \
            \ \
            \ A DELIBERATE COPY of O-UI-TWELVE's function -- see the module header. Written as \
            \ an explicit comparison rather than an `or`-fold so there is no seed to get wrong, \
            \ which is precisely how DPL-UR's two copies came to disagree. RDUI-09 pins this \
            \ against O-UI-TWELVE's for every tier, so a divergence fails the gate rather than \
            \ waiting to be noticed by a user who was shown 7 where the rule says 1."
        (cond
            ((= major 2) 2)
            ((= major 3) 3)
            ((= major 4) 4)
            ((>= major 5) 7)
            1
        )
    )

    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    (defun URC_Standing:object (account:string)
        @doc "Class, name, tier and DEB -- the account's Elite identity."
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS))
            {"card-ok" : true
            ,"elite-class" : (ref-DALOS::UR_Elite-Class account)
            ,"elite-name" : (ref-DALOS::UR_Elite-Name account)
            ,"elite-tier" : (ref-DALOS::UR_Elite-Tier account)
            ,"elite-tier-major" : (ref-DALOS::UR_Elite-Tier-Major account)
            ,"elite-tier-minor" : (ref-DALOS::UR_Elite-Tier-Minor account)
            ,"elite-deb" : (ref-DALOS::UR_Elite-DEB account)}
        )
    )

    (defun URC_Variants:object (account:string)
        @doc "Every Elite-Auryn variant the account holds, and what the next tier costs. \
            \ \
            \ Six variants: native, Frozen, Reservation, Vesting, Sleeping, Hibernation. The \
            \ first three are DPTF balances, the last three DPOF -- which is why they are read \
            \ through different modules. Each id is guarded against BAR: a variant that has \
            \ never been linked reads as absent rather than throwing, which is the difference \
            \ between a card that renders six rows and a card that renders none."
        (let*
            ( (ref-U|CT:module{OuronetConstantsV2} U|CT)
              (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
              (ref-ELITE:module{EliteV3} ELITE)
              (ea:string (ref-DALOS::UR_EliteAurynID))
              (fea:string (if (!= ea BAR) (ref-DPTF::UR_Frozen ea) BAR))
              (rea:string (if (!= ea BAR) (ref-DPTF::UR_Reservation ea) BAR))
              (vea:string (if (!= ea BAR) (ref-DPTF::UR_Vesting ea) BAR))
              (sea:string (if (!= ea BAR) (ref-DPTF::UR_Sleeping ea) BAR))
              (hea:string (if (!= ea BAR) (ref-DPTF::UR_Hibernation ea) BAR))
              (eas:decimal (if (!= ea BAR) (ref-DPTF::UR_AccountSupply ea account) 0.0))
              (feas:decimal (if (!= fea BAR) (ref-DPTF::UR_AccountSupply fea account) 0.0))
              (reas:decimal (if (!= rea BAR) (ref-DPTF::UR_AccountSupply rea account) 0.0))
              (veas:decimal (if (!= vea BAR) (ref-DPOF::UR_AccountSupply vea account) 0.0))
              (seas:decimal (if (!= sea BAR) (ref-DPOF::UR_AccountSupply sea account) 0.0))
              (heas:decimal (if (!= hea BAR) (ref-DPOF::UR_AccountSupply hea account) 0.0))
              (total:decimal (ref-ELITE::URC_EliteAurynzSupply account))
              (et:[decimal] (ref-U|CT::CT_ET))
              (et-last:decimal (at (- (length et) 1) et))
              (next:decimal
                (if (>= total et-last)
                    0.0
                    (- (fold (lambda (acc:decimal tier:decimal)
                                (if (and (> tier total) (< tier acc)) tier acc))
                             et-last et)
                       total))) )
            {"card-ok" : true
            ,"ea-id" : ea,   "ea-supply" : (UC_Amount eas),   "ea-supply-hover" : eas
            ,"fea-id" : fea, "fea-supply" : (UC_Amount feas), "fea-supply-hover" : feas
            ,"rea-id" : rea, "rea-supply" : (UC_Amount reas), "rea-supply-hover" : reas
            ,"vea-id" : vea, "vea-supply" : (UC_Amount veas), "vea-supply-hover" : veas
            ,"sea-id" : sea, "sea-supply" : (UC_Amount seas), "sea-supply-hover" : seas
            ,"hea-id" : hea, "hea-supply" : (UC_Amount heas), "hea-supply-hover" : heas
            ,"total-elite-aurynz" : (UC_Amount total)
            ,"total-elite-aurynz-hover" : total
            ,"elite-aurynz-for-next-tier" : (UC_Amount next)
            ,"elite-aurynz-for-next-tier-hover" : next}
        )
    )

    (defun URC_Indices:object ()
        @doc "Auryndex and EliteAuryndex, which feed the dispo arithmetic. \
            \ \
            \ Resolved through UR_RewardToken on OURO and AURYN -- the pool that REWARDS each \
            \ token. Account-independent, so this card is identical for every caller and is the \
            \ one here worth caching across users."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-ATS:module{AutostakeV4} ATS)
              (a:string (at 0 (ref-DPTF::UR_RewardToken (ref-DALOS::UR_OuroborosID))))
              (e:string (at 0 (ref-DPTF::UR_RewardToken (ref-DALOS::UR_AurynID))))
              (av:decimal (ref-ATS::URC_Index a))
              (ev:decimal (ref-ATS::URC_Index e)) )
            {"card-ok" : true
            ,"auryndex-id" : a, "auryndex-name" : (ref-ATS::UR_IndexName a)
            ,"auryndex-value" : (UC_Index av), "auryndex-value-hover" : av
            ,"elite-auryndex-id" : e, "elite-auryndex-name" : (ref-ATS::UR_IndexName e)
            ,"elite-auryndex-value" : (UC_Index ev), "elite-auryndex-value-hover" : ev}
        )
    )

    (defun URC_Dispo:object (account:string)
        @doc "The OURO dispo credit: how far the account may overspend against its native \
            \ Elite-Auryn, and whether that credit is currently locked. \
            \ \
            \ `elite-auryn-dispo-locked` is TRUE when the OURO balance is NEGATIVE -- the \
            \ account has already spent into its credit, and native Elite-Auryn cannot move \
            \ until it is back at zero. A negative OURO balance is normal here, not an error."
        (let*
            ( (ref-U|DPTF:module{UtilityDptfV2} U|DPTF)
              (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-TFT:module{TrueFungibleTransferV5} TFT)
              (major:integer (ref-DALOS::UR_Elite-Tier-Major account))
              (minor:integer (ref-DALOS::UR_Elite-Tier-Minor account))
              (ouro:string (ref-DALOS::UR_OuroborosID))
              (bal:decimal (ref-DPTF::UR_AccountSupply ouro account))
              (cap:decimal (ref-U|DPTF::UC_OuroDispo (ref-TFT::UDC_GetDispoData account)))
              (minimum:decimal (ref-TFT::URC_MinimumOuro account))
              (virtual:decimal (ref-TFT::URC_VirtualOuro account))
              (locked:bool (< bal 0.0))
              (pct:decimal
                (if (< (dec major) 3.0)
                    0.0
                    (floor (+ (/ (- (+ (* (- (dec major) 1.0) 7.0) (dec minor)) 15.0) 10.0) 11.5)
                           1))) )
            {"card-ok" : true
            ,"dispo-overspend-percent" : pct
            ,"dispo-overspend-text" :
                (format "{}% of native Elite-Auryn OURO-value may be overspent (requires Major Tier ≥ 3)"
                        [pct])
            ,"ouro-id" : ouro
            ,"ouro-balance" : (UC_Amount bal), "ouro-balance-hover" : bal
            ,"ouro-dispo-capacity" : (UC_Amount cap), "ouro-dispo-capacity-hover" : cap
            ,"ouro-minimum" : (UC_Amount minimum), "ouro-minimum-hover" : minimum
            ,"ouro-virtual" : (UC_Amount virtual), "ouro-virtual-hover" : virtual
            ,"elite-auryn-dispo-locked" : locked
            ,"elite-auryn-dispo-locked-text" :
                (if locked
                    "Native Elite-Auryn is dispo-locked until OURO balance returns to ≥ 0"
                    "Native Elite-Auryn is transferable (OURO not negative)")}
        )
    )

    (defun URC_Discounts:object (account:string)
        @doc "IGNIS, STOA and DEX fee discounts. \
            \ \
            \ Two numbers per discount and they are NOT the same thing: the MULTIPLIER is what \
            \ the account pays (1.0 = full price), the PERCENT is what it saves. Reporting only \
            \ one invites a UI showing 'discount 0.85' where it means 15%. \
            \ \
            \ DEX fees intentionally reuse the IGNIS curve -- SWPI::URC_EliteFeeReduction applies \
            \ the non-native gas discount to LP/special/boost fees -- so the two are equal by \
            \ construction rather than by coincidence."
        (let*
            ( (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
              (ref-DALOS:module{OuronetDalosV5} DALOS)
              (major:integer (ref-DALOS::UR_Elite-Tier-Major account))
              (minor:integer (ref-DALOS::UR_Elite-Tier-Minor account))
              (im:decimal (ref-DALOS::URC_IgnisGasDiscount account))
              (sm:decimal (ref-DALOS::URC_StoaGasDiscount account))
              (ip:decimal (ref-U|DALOS::UC_GasDiscount major minor false))
              (sp:decimal (ref-U|DALOS::UC_GasDiscount major minor true)) )
            {"card-ok" : true
            ,"ignis-cost-multiplier" : im, "ignis-discount-percent" : ip
            ,"ignis-discount-text" :
                (format "IGNIS Discount {}% (You pay only {}% of IGNIS costs)" [ip (* im 100.0)])
            ,"stoa-cost-multiplier" : sm, "stoa-discount-percent" : sp
            ,"stoa-discount-text" :
                (format "STOA Discount {}% (You pay only {}% of STOA costs)" [sp (* sm 100.0)])
            ,"dex-fee-cost-multiplier" : im, "dex-fee-discount-percent" : ip
            ,"dex-fee-discount-text" :
                (format "DEX Fee Discount {}% (LP/Special/Boost fees; same curve as IGNIS)" [ip])}
        )
    )

    (defun URC_Unlocks:object (account:string)
        @doc "What the account's tier unlocks elsewhere: SWP special-fee targets, branding \
            \ months, and Elite-ATS cold-recovery positions."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-BRD:module{BrandingV3} BRD)
              (major:integer (ref-DALOS::UR_Elite-Tier-Major account))
              (minor:integer (ref-DALOS::UR_Elite-Tier-Minor account))
              (deb:decimal (ref-DALOS::UR_Elite-DEB account)) )
            {"card-ok" : true
            ,"deb-bonus-text" :
                (format "DEB ×{} on AQP scores when deb-boost is enabled" [deb])
            ,"max-swp-special-fee-targets" : (UC_MaxSpecialFeeTargets major)
            ,"max-branding-blue-months" : (ref-BRD::URC_MaxBluePayment account)
            ,"elite-ats-cold-recovery-positions" : (if (= major 0) 1 major)
            ,"elite-ats-cold-recovery-duration-index" :
                (if (= major 0) 0 (+ (* (- major 1) 7) minor))}
        )
    )

    ;;=======================================================================================
    ;;  CLIENT READS -- the only two a UI calls. Everything above is an internal component.
    ;;=======================================================================================

    (defun URC_01|EliteAccount:object (account:string)
        @doc "THE ELITE PANEL, IN ONE CALL. Flat, with exactly the keys \
            \ DPL-UR::URC_0032_EliteAccount returned, so a consumer swaps the module path and \
            \ changes nothing else. \
            \ \
            \ Six cards under `try`: a card that cannot read flags itself in `<name>-ok` and \
            \ leaves its fields at placeholder, while the rest render. \
            \ \
            \ THE RICH LIST IS NOT IN HERE. It scans, a scan cannot live inside a `try`, and \
            \ folding it in would make this panel abort wholesale on the heaviest read in the \
            \ app. Call URH_02|RichList separately -- in parallel, it costs no extra latency."
        (let*
            ( (st:object (try (UDC_ZeroCard) (URC_Standing account)))
              (v:object (try (UDC_ZeroCard) (URC_Variants account)))
              (ix:object (try (UDC_ZeroCard) (URC_Indices)))
              (dp:object (try (UDC_ZeroCard) (URC_Dispo account)))
              (dc:object (try (UDC_ZeroCard) (URC_Discounts account)))
              (un:object (try (UDC_ZeroCard) (URC_Unlocks account))) )
            (+ {"account" : account
               ,"standing-ok" : (at "card-ok" st), "variants-ok" : (at "card-ok" v)
               ,"indices-ok" : (at "card-ok" ix),  "dispo-ok" : (at "card-ok" dp)
               ,"discounts-ok" : (at "card-ok" dc),"unlocks-ok" : (at "card-ok" un)}
               (+ (remove "card-ok" st)
                  (+ (remove "card-ok" v)
                     (+ (remove "card-ok" ix)
                        (+ (remove "card-ok" dp)
                           (+ (remove "card-ok" dc) (remove "card-ok" un)))))))
        )
    )

    (defun URH_02|RichList:[object] ()
        @doc "Every Standard Ouronet account ranked by total Elite-Auryn, highest first. \
            \ \
            \ `URH_` AND STANDALONE, both forced. It runs `(keys DALOS.DALOS|AccountTable)` -- a \
            \ CROSS-MODULE scan, which Pact admin-gates in transactional mode and a node permits \
            \ in `/local` only with `--allowReadsInLocal`. It therefore cannot sit inside a \
            \ `try`, and so cannot join URC_01|EliteAccount's composer. \
            \ \
            \ IT IS ALSO THE HEAVIEST READ IN THE APPLICATION and grows worse than linearly: it \
            \ walks every account, then INSERTION-SORTS the result, which is O(n^2) in accounts \
            \ under a 10,000,000 gas /local ceiling. At ~195 accounts that is comfortable. It \
            \ will not always be. When it stops fitting the answer is pagination in the caller, \
            \ not a bigger ceiling -- and the time to notice is before a page depends on it \
            \ loading synchronously."
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS))
            (let*
                ( (ref-DALOS:module{OuronetDalosV5} DALOS)
                  (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                  (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                  (ref-CODEX:module{CodexV5} CODEX)
                  (ouro:string (ref-DALOS::UR_OuroborosID))
                  (ea:string (ref-DALOS::UR_EliteAurynID))
                  (fea:string (if (!= ea BAR) (ref-DPTF::UR_Frozen ea) BAR))
                  (rea:string (if (!= ea BAR) (ref-DPTF::UR_Reservation ea) BAR))
                  (vea:string (if (!= ea BAR) (ref-DPTF::UR_Vesting ea) BAR))
                  (sea:string (if (!= ea BAR) (ref-DPTF::UR_Sleeping ea) BAR))
                  (hea:string (if (!= ea BAR) (ref-DPTF::UR_Hibernation ea) BAR))
                  (standard:[string]
                    (filter (lambda (a:string) (not (ref-DALOS::UR_AccountType a)))
                            (ref-DALOS::URH_AccountKeys)))
                  (rows:[object]
                    (map (lambda (a:string)
                        (let*
                            ( (ob:decimal (if (!= ouro BAR) (ref-DPTF::UR_AccountSupply ouro a) 0.0))
                              (s1:decimal (if (!= ea BAR) (ref-DPTF::UR_AccountSupply ea a) 0.0))
                              (s2:decimal (if (!= fea BAR) (ref-DPTF::UR_AccountSupply fea a) 0.0))
                              (s3:decimal (if (!= rea BAR) (ref-DPTF::UR_AccountSupply rea a) 0.0))
                              (s4:decimal (if (!= vea BAR) (ref-DPOF::UR_AccountSupply vea a) 0.0))
                              (s5:decimal (if (!= sea BAR) (ref-DPOF::UR_AccountSupply sea a) 0.0))
                              (s6:decimal (if (!= hea BAR) (ref-DPOF::UR_AccountSupply hea a) 0.0))
                              (tot:decimal (fold (+) 0.0 [s1 s2 s3 s4 s5 s6]))
                              (locked:bool (< ob 0.0))
                              (stba:object (ref-CODEX::UR_STBA|DataOrNull a)) )
                            {"account" : a
                            ,"stoic-tag" : (if (at "has-stoictag" stba) (at "tag-name" stba) BAR)
                            ,"elite-class" : (ref-DALOS::UR_Elite-Class a)
                            ,"elite-name" : (ref-DALOS::UR_Elite-Name a)
                            ,"elite-tier" : (ref-DALOS::UR_Elite-Tier a)
                            ,"ouro-balance" : ob
                            ,"elite-auryn-dispo-locked" : locked
                            ,"ea-id" : ea, "ea-supply" : s1
                            ,"ea-movable" : (if locked 0.0 s1)
                            ,"fea-id" : fea, "fea-supply" : s2
                            ,"rea-id" : rea, "rea-supply" : s3
                            ,"vea-id" : vea, "vea-supply" : s4
                            ,"sea-id" : sea, "sea-supply" : s5
                            ,"hea-id" : hea, "hea-supply" : s6
                            ,"total-elite-aurynz" : tot}))
                        standard)) )
                ;;Insertion sort, descending. O(n^2) and named as such in the @doc rather than
                ;;hidden -- a reader deciding whether to call this deserves to know.
                (fold (lambda (sorted:[object] row:object)
                        (let ( (t:decimal (at "total-elite-aurynz" row)) )
                            (+ (filter (lambda (x:object) (> (at "total-elite-aurynz" x) t)) sorted)
                               (+ [row]
                                  (filter (lambda (x:object) (<= (at "total-elite-aurynz" x) t))
                                          sorted)))))
                      [] rows)
            )
        
        ))
    (defun URC_PosObjSt:integer (atspair:string input-obj:object{UtilityAtsV3.Awo})
        @doc "Classifies one uncoil position: 1 = OPEN, 0 = OCCUPIED, -1 = CLOSED. \
            \ \
            \ The three states are told apart by comparing the stored object against two \
            \ sentinel objects the pool itself constructs, because an uncoil position has no \
            \ status field -- its state IS its shape. Anything matching neither sentinel holds \
            \ a real pending uncoil and is therefore occupied. \
            \ \
            \ Replaces DPL-UR::URC_0012b_PosObjSt."
        (let
            (
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (if (= input-obj (ref-ATS::UDC_MakeZeroUnstakeObject atspair))
                1
                (if (= input-obj (ref-ATS::UDC_MakeNegativeUnstakeObject atspair)) -1 0)
            )
        )
    )
    (defun URC_03|Recovery:object (ats:string account:string)
        @doc "THE RECOVERY PANEL: which recovery modes the pool allows, what is currently \
            \ cullable, and the state of all seven uncoil positions. \
            \ \
            \ EVERY POSITION READ IS `try`-GUARDED WITH A COMPUTED DEFAULT, and the defaults \
            \ are the interesting part. An account that has never used position N has no row \
            \ there, and `read` throws -- but the ABSENCE means different things in the two \
            \ pool modes. In a non-elite pool a position exists if the pool declares that many; \
            \ in an elite pool it exists if the account's own major tier reaches it. So the \
            \ default is ZERO (open) when the position should exist and NEGATIVE (closed) when \
            \ it should not, which is how an unused-but-available slot is told from one the \
            \ account has not earned. Collapsing these to a single default would offer users \
            \ positions they cannot use. \
            \ \
            \ Replaces DPL-UR::URC_0012_RecoveryPrimordial, key-for-key. \
            \ \
            \ CARRIED THROUGH UNCHANGED, AND SUSPECT: `iz-button` ends in \
            \ `(>= total-to-cull 0.0)`, and total-to-cull is a sum of cull amounts that are \
            \ never negative -- so that disjunct is ALWAYS TRUE and iz-button can never be \
            \ false. The likely intent is `>`. Not changed here: it governs whether a button \
            \ appears, and turning one off is the owner's call, not a porting decision."
        (let
            (
                (ref-U|DEC:module{OuronetDecimalsV2} U|DEC)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                ;;
                (toggle-cold:bool (ref-ATS::UR_ToggleColdRecovery ats))
                (toggle-hot:bool (ref-ATS::UR_ToggleHotRecovery ats))
                (toggle-direct:bool (ref-ATS::UR_ToggleDirectRecovery ats))
                ;;
                (rts:[string] (ref-ATS::UR_RewardTokenList ats))
                (cold-positions:integer (ref-ATS::UR_ColdRecoveryPositions ats))
                (iz-elite:bool (ref-ATS::UR_EliteMode ats))
                (major-tier:integer (ref-DALOS::UR_Elite-Tier-Major account))
                ;;
                (free-positions-data:[object{UtilityAtsV3.Awo}]
                    (try [] (ref-ATS::UR_P0 ats account)))
                ;;
                (zr:object{UtilityAtsV3.Awo} (ref-ATS::UDC_MakeZeroUnstakeObject ats))
                (ng:object{UtilityAtsV3.Awo} (ref-ATS::UDC_MakeNegativeUnstakeObject ats))
            )
            (let
                (
                    (iz-free-or-seven:bool (= cold-positions -1))
                    (zl:[decimal] (make-list (length rts) 0.0))
                    ;;The default for position N: open when the account should have it,
                    ;;closed when it should not. See the @doc.
                    (dflt:[object{UtilityAtsV3.Awo}]
                        (map
                            (lambda (n:integer)
                                (if iz-elite
                                    (if (> major-tier (- n 1)) zr ng)
                                    (if (<= n cold-positions) zr ng)
                                )
                            )
                            [1 2 3 4 5 6 7]
                        )
                    )
                )
                (let
                    (
                        (cull-values:[decimal]
                            (if iz-free-or-seven
                                (let
                                    (
                                        (mc (try (make-list
                                                     (length (ref-ATS::UR_RewardTokens ats))
                                                     0.0)
                                                 (ref-ATSU::URC_MultiCull ats account)))
                                    )
                                    (if (= (typeof mc) "list")
                                        mc
                                        (at "summed-culled-values" mc))
                                )
                                (ref-U|DEC::UC_AddHybridArray
                                    (map
                                        (lambda (i:integer)
                                            (try zl (ref-ATSU::URC_SingleCull ats account i)))
                                        (enumerate 1 cold-positions)
                                    )
                                )
                            )
                        )
                        ;;POSITION 1 IS ALWAYS OPEN BY DEFAULT -- every account has a first
                        ;;position regardless of tier, so it does not take the computed default.
                        (pobj:[object{UtilityAtsV3.Awo}]
                            (map
                                (lambda (n:integer)
                                    (try (if (= n 1) zr (at (- n 1) dflt))
                                         (ref-ATS::UR_P1-7 ats account n)))
                                [1 2 3 4 5 6 7]
                            )
                        )
                    )
                    {"iz-button"                : (or (fold (or) false
                                                        [toggle-cold toggle-hot toggle-direct])
                                                      (>= (fold (+) 0.0 cull-values) 0.0))
                    ,"toggle-cold"              : toggle-cold
                    ,"toggle-hot"               : toggle-hot
                    ,"toggle-direct"            : toggle-direct
                    ;;
                    ,"c-rbt"                    : (ref-ATS::UR_ColdRewardBearingToken ats)
                    ,"rts"                      : rts
                    ,"free-position-data"       : free-positions-data
                    ;;
                    ,"iz-free-or-seven"         : iz-free-or-seven
                    ,"cull-values"              : cull-values
                    ,"how-many-free-positions"  : (length free-positions-data)
                    ,"elite"                    : iz-elite
                    ;;
                    ,"p1-obj"                   : (at 0 pobj)
                    ,"p2-obj"                   : (at 1 pobj)
                    ,"p3-obj"                   : (at 2 pobj)
                    ,"p4-obj"                   : (at 3 pobj)
                    ,"p5-obj"                   : (at 4 pobj)
                    ,"p6-obj"                   : (at 5 pobj)
                    ,"p7-obj"                   : (at 6 pobj)
                    ;;
                    ,"pos1-type"                : (URC_PosObjSt ats (at 0 pobj))
                    ,"pos2-type"                : (URC_PosObjSt ats (at 1 pobj))
                    ,"pos3-type"                : (URC_PosObjSt ats (at 2 pobj))
                    ,"pos4-type"                : (URC_PosObjSt ats (at 3 pobj))
                    ,"pos5-type"                : (URC_PosObjSt ats (at 4 pobj))
                    ,"pos6-type"                : (URC_PosObjSt ats (at 5 pobj))
                    ,"pos7-type"                : (URC_PosObjSt ats (at 6 pobj))
                    }
                )
            )
        )
    )
    (defun URC_04|MaxRecovery:decimal (ats:string recoverer:string)
        @doc "Elite Auryn only: the largest amount that may be cold-recovered right now. \
            \ Zero for any pool that is not an elite Elite-Auryn pool. \
            \ \
            \ THE RULE: recovering opens a position, so if n of your positions are already \
            \ occupied you must hold tier n+1 to have one free. The tier threshold for n+1 is \
            \ the balance that must REMAIN, and the recoverable amount is whatever sits above \
            \ it. Above tier 7 there is no next tier, so the answer is zero. \
            \ \
            \ Replaces DPL-UR::URC_MaxRecoveryAmount."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                ;;
                (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
            )
            (if (and (ref-ATS::UR_EliteMode ats) (= c-rbt (ref-DALOS::UR_EliteAurynID)))
                (let
                    (
                        (met:integer (ref-DALOS::UR_Elite-Tier-Major recoverer))
                        (pstate:[integer] (ref-ATS::URCx_PSL ats recoverer))
                    )
                    (let
                        (
                            (required-tier:integer
                                (+ 1 (length (filter (lambda (st:integer) (= st 0))
                                                    (take met pstate)))))
                        )
                        (if (> required-tier 7)
                            0.0
                            (let
                                (
                                    (candidate:decimal
                                        (- (ref-DPTF::UR_AccountSupply c-rbt recoverer)
                                           (at (+ (* (- required-tier 1) 7) 1)
                                               (ref-U|CT::CT_ET))))
                                )
                                (if (< candidate 0.0) 0.0 candidate)
                            )
                        )
                    )
                )
                0.0
            )
        )
    )
)


;; ===========================================================================================
;; O-UI-FOURTEEN -- the EarningPools page. SLICE 2: SCORE ENTITIES, client side.
;; ===========================================================================================
;; OuronetUI entity 14. Template: 01_O-UI-ONE.pact. Rules: ../RULES.md.
;; The anchors slice is 13_O-UI-THIRTEEN; this is deliberately a SEPARATE module rather than a
;; second slice of that one, because the two have no shared state and a read module owns no
;; tables -- so splitting costs nothing and lets either be redeployed without re-sending the
;; other. 13 has already been redeployed three times while its anchors surface settled.
;;
;; ------------------------------------------------------------------------------------------
;; NO CROSS-MODULE `keys`, for the same reason as 13
;; ------------------------------------------------------------------------------------------
;; Every scan below belongs to the module that owns the table: `URH_SCR|AllScoreIds` on
;; AQP-SCORE, and the four `URH_AQP|Dp*StakesByBeneficiary` on AQP-POOL. All are on their
;; interfaces and reached by `::`, so this module needs no `--allowReadsInLocal` and nothing
;; here has to be quarantined from `_conformance.py`.
;;
;; ------------------------------------------------------------------------------------------
;; HOW "MY SCORES" IS REACHED, AND WHY IT IS NOT A LOOKUP
;; ------------------------------------------------------------------------------------------
;; `SCR|T|UserScore` is keyed `<account> | <pool-id> | <score-id>` -- a TRIPLE. There is no
;; enumerator over it and there cannot be a cheap one, so the account's rows are reconstructed
;; from the other side:
;;
;;     account
;;       -> URH_AQP|Dp{tf,of,sf,nf}StakesByBeneficiary   rows carrying pool-id
;;       -> distinct pool-ids
;;       -> URC_PoolActiveScoreIds(pool)                 that pool's score slots
;;       -> UR_U-SCR|UserScore*(account, pool, score)    the numbers
;;
;; BENEFICIARY, NOT OWNER. The owner keeps custody; the BENEFICIARY earns the score. A page
;; built on `*StakesByOwner` would show a staker someone else's scores and hide their own.
;;
;; ------------------------------------------------------------------------------------------
;; TWO FACTS ABOUT THE NUMBERS THAT ARE EASY TO GET WRONG, AND BOTH WERE NEARLY GOT WRONG
;; ------------------------------------------------------------------------------------------
;; 1] `boosted-score` IS THE BOOST, NOT base+boost. `SCR|UserSchema` is explicit:
;;        base-deb-score    = base  x deb
;;        boosted-deb-score = boost x deb
;;        base-deb + boosted-deb = deb-score
;;    So the row's three figures are BASE, BOOST and the deb-multiplied TOTAL. Reading
;;    `boosted-score` as a running total would show the sum where the increment belongs, and it
;;    would look entirely plausible on screen.
;;
;; 2] A ROW CAN BE STALE AND MUST THEN READ AS ZERO. Vacate-v2 lazy invalidation: when a row's
;;    `stamped-generation` is behind the score's `vacate-generation` (a fast-vacate has nuked
;;    the score since the row was written), the VALUES are zero while the identity stands.
;;    `UR_U-SCR|UserScore` applies this, and the per-field readers delegate to it -- so the
;;    per-field readers used below are safe, and a direct table read would NOT have been.
;;
;; ------------------------------------------------------------------------------------------
;; WHAT THIS MODULE DELIBERATELY DOES NOT ANSWER: reward ladders
;; ------------------------------------------------------------------------------------------
;; `FVT|T|MultipletFamily` (04_RPS) has NO enumerator, and neither does FVT itself -- AQP has
;; exactly four global enumerators: anchors, boost classes, scores, pools. A ladder id is only
;; reachable as `UR_FVT-RG|MultipletFamilyId(fvt-id, dptf-id)`, i.e. per aggregator reward lane,
;; so listing them needs an FVT enumerator that does not exist.
;;
;; That is a SOVEREIGN addition and is left out rather than faked. The third client view
;; (Reward Ladders) stays unwired until it lands; the two this module serves do not depend on it.
;; ===========================================================================================


;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-FOURTEEN GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiFourteenV3)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-FOURTEEN          (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_FOURTEEN_ADMIN)))
    (defcap GOV|O_UI_FOURTEEN_ADMIN ()      (enforce-guard GOV|MD_O-UI-FOURTEEN))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{2}  CONSTANTS
    ;;The five score classes, in the order `C_Issue*Score` assigns them. Named here because the
    ;;chain stores an integer and a client showing "class 3" tells a user nothing.
    (defconst CT_14_SCORE_KINDS:[string] ["lp" "dptf" "dpof" "dpsf" "dpnf"])

    ;;{5.3}  Read

    (defun URC_14|ScoreKind:string (score-class:integer)
        @doc "The score's asset kind, named. 0 LP, 1 DPTF, 2 DPOF, 3 DPSF, 4 DPNF -- the order \
            \ `C_IssueLpScore` .. `C_IssueNonFungibleScore` assign. An out-of-range class answers \
            \ \"unknown\" rather than aborting: this is a display label, and a reader that kills \
            \ the whole page over one odd row is worse than one that says so."
        (if (and (>= score-class 0) (< score-class (length CT_14_SCORE_KINDS)))
            (at score-class CT_14_SCORE_KINDS)
            "unknown")
    )

    (defun URC_14|PoolLabel:string (pool-id:string)
        @doc "A pool's human label. THE CHAIN STORES NONE -- `AQP|Schema` has no name field, and \
            \ the id's stem is what the operator typed at issuance, so it is the only human \
            \ string there is. Same rule the anchors slice uses for an anchor's label."
        (let ((ref-U|LST:module{StringProcessorV2} U|LST))
            ;;`UC_SplitString` takes the SPLITTER first and the subject second -- the opposite
            ;;order to the obvious guess, and an argument order a type checker cannot catch
            ;;because both are strings.
            (at 0 (ref-U|LST::UC_SplitString "-" pool-id))
        )
    )

    (defun URC_14|ScoreDefinition:object (score-id:string)
        @doc "A score's DEFINITION -- what it is, independent of any account. Shared by the \
            \ catalogue and by every per-user row, so the two can never disagree about what a \
            \ score is while disagreeing only about whose numbers are shown."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                (ref-RPS:module{AcquisitionRewardPerShareV19} RPS)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (let
                (
                    (triplet-id:string (ref-SCR::UR_SCR|ScoreTripletId score-id))
                    (aqpool:string (ref-SCR::UR_SCR|ScoreAqpoolLink score-id))
                )
                {"score-id"        : score-id
                ;;The id IS the name. `SCR|Schema` has no name field and the issuing entrypoints
                ;;take a human string as the id's stem.
                ,"label"           : (URC_14|PoolLabel score-id)
                ,"owner"           : (ref-SCR::UR_SCR|ScoreOwnerKonto score-id)
                ,"score-class"     : (ref-SCR::UR_SCR|ScoreClass score-id)
                ,"kind"            : (URC_14|ScoreKind (ref-SCR::UR_SCR|ScoreClass score-id))
                ,"precision"       : (ref-SCR::UR_SCR|ScorePrecision score-id)
                ;;SINGULAR AND PERMANENT. A BAR fvt-link means this score is admitted NOWHERE and
                ;;therefore earns nobody anything -- a state the catalogue must be able to show,
                ;;because a perfectly well-defined score can be economically inert.
                ,"fvt-link"        : (ref-SCR::UR_SCR|ScoreFvtLink score-id)
                ,"boost-class-link": (ref-SCR::UR_SCR|ScoreBoostClassLink score-id)
                ;;THE FOREIGN BOOST LINK -- the score whose BASE this score's boost is computed
                ;;from, or BAR when it is its own primary. This is NOT the boost-class link above:
                ;;that names a group of boosters, this names another SCORE.
                ;;
                ;;IT IS THE ONLY RELATIONSHIP THREE SIBLING SCORES HAVE BEFORE A TRIPLET EXISTS.
                ;;`AQP-BOOT` Step 6 issues Bronze/Silver/Golden as three class-0 scores pointing
                ;;their boost-links at Silver; `C_IssueTriplet` is Step 11, so between the two the
                ;;chain holds a boost CHAIN and no triplet row at all -- measured on mainnet
                ;;2026-10-05: `SCR|T|Triplet` has zero keys while the three links are live. A
                ;;client with only `triplet-id` to go on can show those three only as unrelated
                ;;singles, which is exactly what they are not.
                ,"boost-link"      : (ref-SCR::UR_SCR|ScoreBoostLink score-id)
                ;;The LP leg these class-0 scores are denominated in. BAR for classes 1-4 by
                ;;construction (`UEV` on issuance enforces it), so it doubles as the second half
                ;;of a chain's identity: siblings share a denominator.
                ,"lp-denominator"  : (ref-SCR::UR_SCR|ScoreLpDenominator score-id)
                ,"deb-boost"       : (ref-SCR::UR_SCR|ScoreDebBoost score-id)
                ,"in-triplet"      : (ref-SCR::UR_SCR|ScoreTriplet score-id)
                ,"triplet-id"      : triplet-id
                ;;A DIRECT READER, NOT A DERIVATION. A TRUE triplet is one whose rungs form a
                ;;closed boost ring: ONE HUB carrying the staked base and two ADDITIVE SATELLITES
                ;;whose base is 0 and which earn only what their own boosters make against the
                ;;hub's base. That is what a client needs it for -- a zero on a satellite is
                ;;EXPECTED, not a missing position.
                ;;CORRECTED 2026-10-09, then OVERTAKEN 2026-12-23 (V80). The 2026-10-09 note
                ;;recorded that a true triplet CAN go deb-stale and IS repaired, correcting an
                ;;earlier claim that it could not. V80 makes the first half true again by a
                ;;different route: nothing can go stale, because deb and boost apply only to
                ;;ALLOCATED entities and capacity is read live rather than stored. The repair
                ;;entrypoint named in the original claim, `C_UnstaleMyScores`, no longer exists.
                ;;The first draft of this field inferred the property from the three rungs'
                ;;boost-links; `UR_SCR|TripletTrueTriplet` answers it outright.
                ,"true-triplet"    : (if (ref-SCR::URC_TripletExists triplet-id)
                                         (ref-SCR::UR_SCR|TripletTrueTriplet triplet-id)
                                         false)
                ;;THE STAKING ASSET IS NOT ON THE SCORE. `SCR|Schema` says so in as many words:
                ;;"No separate scr-asset on the score. Staking asset is defined on the AQP pool.
                ;;Resolve Score -> aqpool-link -> Pool -> asset-id." So this is a two-hop
                ;;resolution, and it is done HERE so that four clients cannot each get it wrong.
                ;;
                ;;A BAR aqpool-link means the score is employed by no pool, which is a real and
                ;;showable state -- not an error -- so the asset answers BAR rather than aborting.
                ,"aqpool-link"     : aqpool
                ,"asset-id"        : (if (= aqpool (ref-U|CT::CT_BAR))
                                         (ref-U|CT::CT_BAR)
                                         (ref-AQP::UR_AQP|PoolAssetId aqpool))
                ;;THE AGGREGATOR'S CLASS -- farm(0) / vault(1) / treasury(2). Read from RPS,
                ;;which owns the FVT row. Guarded on the link for the same reason as the asset:
                ;;a score admitted nowhere has no aggregator to have a class.
                ;;
                ;;THERE IS NO FVT NAME ON CHAIN, anywhere -- no field and no reader. The client
                ;;derives a label from the id's stem, exactly as it does for pools and scores.
                ,"fvt-class"       : (if (= (ref-SCR::UR_SCR|ScoreFvtLink score-id)
                                            (ref-U|CT::CT_BAR))
                                         -1
                                         (ref-RPS::UR_FVT|FvtClass
                                             (ref-SCR::UR_SCR|ScoreFvtLink score-id)))
                ;;TOTALS ACROSS EVERYBODY, not this account's. Shown so a holder can see what
                ;;share of a score they hold, which a bare personal figure cannot convey.
                ,"total-base"      : (ref-SCR::UR_SCR|ScoreTotalBaseScore score-id)
                ,"total-deb"       : (ref-SCR::UR_SCR|ScoreTotalDebScore score-id)
                ,"holders"         : (ref-SCR::UR_SCR|ScoreNzsCount score-id)}
            )
        )
    )

    (defun URC_14|TripletRungs:[string] (triplet-id:string)
        @doc "A triplet's three score ids in SLOT order. The slots are ids only, NOT boost roles \
            \ -- the schema says so in as many words -- so bronze/silver/golden here name \
            \ positions and imply no ranking. Answers an empty list for a non-triplet rather \
            \ than aborting, so a caller can ask unconditionally."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
            (if (ref-SCR::URC_TripletExists triplet-id)
                [(ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id)
                 (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id)
                 (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id)]
                [])
        )
    )

    (defun URH_14|AllScoreEntities:[object] ()
        @doc "B view -- every score entity on chain, with its definition and its triplet \
            \ membership. \
            \ \
            \ TRIPLETS ARE DERIVED, NOT ENUMERATED. `SCR|T|Triplet` has no enumerator, but every \
            \ score carries `triplet-id`, so walking the scores finds every triplet that has a \
            \ member -- which is every triplet that can matter to anyone. A triplet with no \
            \ member scores would be invisible here and is also inert."
        (let ((ref-SCR:module{AcquisitionScoresV18} AQP-SCORE))
            (map (lambda (s:string)
                     (let ((def:object (URC_14|ScoreDefinition s)))
                         (+ def {"rungs": (URC_14|TripletRungs (at "triplet-id" def))})))
                 (ref-SCR::URH_SCR|AllScoreIds))
        )
    )

    (defun URC_14|MyScoreInPool:object (account:string pool-id:string score-id:string)
        @doc "One account's standing in ONE score of ONE pool, with the definition alongside. \
            \ \
            \ The three figures are BASE, BOOST and the deb-multiplied TOTAL -- see the module \
            \ header: `boosted-score` is the BOOST, not a running total. `deb-multiplier` is \
            \ derived rather than read because the chain stores no such field; it is what the \
            \ tier did to (base + boost), and 1.0 when there is nothing to divide."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (let
                (
                    (base:decimal (ref-SCR::UR_U-SCR|UserScoreBaseScore account pool-id score-id))
                    (boost:decimal (ref-SCR::UR_U-SCR|UserScoreBoostedScore account pool-id score-id))
                    (deb:decimal (ref-SCR::UR_U-SCR|UserScoreDebScore account pool-id score-id))
                )
                (+ (URC_14|ScoreDefinition score-id)
                   {"pool-id"        : pool-id
                   ,"pool-label"     : (URC_14|PoolLabel pool-id)
                   ,"base"           : base
                   ,"boost"          : boost
                   ,"final"          : deb
                   ,"deb-multiplier" : (if (> (+ base boost) 0.0)
                                           (/ deb (+ base boost))
                                           1.0)
                   ;;THE RUNGS, so a per-user row is as identifiable as a catalogue row. The
                   ;;slots are IDS ONLY and imply no ranking -- the schema is explicit that
                   ;;bronze/silver/golden are positions, not boost roles. Empty for a single
                   ;;score, which is what `URC_14|TripletRungs` answers for a BAR triplet-id.
                   ,"rungs"          : (URC_14|TripletRungs
                                           (ref-SCR::UR_SCR|ScoreTripletId score-id))
                   ;;THE REPAIR FLAG, read rather than inferred. A client that guessed staleness
                   ;;from the numbers would be wrong both ways: a legitimately zero score looks
                   ;;stale, and a stale one that happens to match looks fresh.
                   ,"needs-sync"     : (ref-SCR::URC_U-SCR|UserScoreDebStale account pool-id score-id)})
            )
        )
    )

    (defun URC_14|ScoreEntityFull:object (account:string pool-id:string score-id:string)
        @doc "ONE score entity, in full -- the screen behind a row click. \
            \ \
            \ It is `URC_14|MyScoreInPool` plus the fields that only a detail view needs, and \
            \ it is a SEPARATE function for a cost reason rather than a tidiness one: these \
            \ extra reads are per-entity, and folding them into the shared definition would \
            \ multiply them across every row of the catalogue and of the A view. \
            \ \
            \ WHAT IT CANNOT ANSWER, and the client must not pretend otherwise: \
            \ \
            \ - `my-stamped-generation`. `AcquisitionScoresV2` declares \
            \   `UR_SCR|ScoreVacateGeneration` for the SCORE but no stamped-generation reader \
            \   for the USER row, so the pair cannot be shown side by side. This is not a loss: \
            \   `URC_U-SCR|UserScoreDebStale` already answers the only decidable question -- is \
            \   my row invalidated -- and the raw counters were informational either way. \
            \ \
            \ - the BOOST SOURCES and the account's aggregate promille. Those live in AQP-ANK \
            \   and are the anchors slice's subject; `O-UI-THIRTEEN` answers them. A client \
            \   wanting both asks for both in ONE request, which costs one round trip, rather \
            \   than this module reaching across a boundary it has no reason to own."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (+ (URC_14|MyScoreInPool account pool-id score-id)
               {;;THE [Mu] MANAGEMENT FLAGS. `can-upgrade` false means the score's settings are
                ;;frozen for good -- a manager pressing an edit button would be refused by the
                ;;chain, so the client disables it instead of charging for the refusal.
                "can-upgrade"       : (ref-SCR::UR_SCR|ScoreCanUpgrade score-id)
               ,"can-change-owner"  : (ref-SCR::UR_SCR|ScoreCanChangeOwner score-id)
               ,"i-am-owner"        : (= account (ref-SCR::UR_SCR|ScoreOwnerKonto score-id))
                ;;A FOREIGN BOOST-LINK CHANGES WHAT EVERY NUMBER MEANS. When non-BAR this score
                ;;is an ADDITIVE SATELLITE: its own base is stored as 0 and the promille applies
                ;;to the HUB's user base, so the row holds boost ONLY. A client showing
                ;;base+boost without saying so is showing a figure that does not mean what the
                ;;label claims -- and specifically must not imply a staked unit is worth anything
                ;;here, because without a booster in this score's own class it is worth zero.
                ;;BAR = own base, the normal case, and never this score itself
                ;;(`SCR|C>CREATE-BOOST-LINK-SCORE` forbids it).
               ,"boost-link"        : (ref-SCR::UR_SCR|ScoreBoostLink score-id)
                ;;THE THIRD TOTAL. The definition carries total-base and total-deb; the boosted
                ;;total completes the decomposition the module header spells out:
                ;;   base-deb + boosted-deb = deb-score.
               ,"total-boosted"     : (ref-SCR::UR_SCR|ScoreTotalBoostedScore score-id)
                ;;VACATE-v2, SHOWN BECAUSE A USER WHOSE WEIGHT VANISHED HAS NO OTHER EXPLANATION.
                ;;A fast-vacate bumps this counter and every user row stamped below it reads as
                ;;zero until re-staked. Without the counter on screen the page just shows zero.
               ,"vacate-generation" : (ref-SCR::UR_SCR|ScoreVacateGeneration score-id)
                ;;MY SHARE OF THE WHOLE SCORE, in promille, derived here so four clients cannot
                ;;each divide differently. -1.0 when the score's total is zero: there is no
                ;;share of nothing, and 0.0 would read as "you hold none of a populated score".
               ,"my-share-promille" : (let
                                          (
                                              (mine:decimal (ref-SCR::UR_U-SCR|UserScoreDebScore
                                                                account pool-id score-id))
                                              (whole:decimal (ref-SCR::UR_SCR|ScoreTotalDebScore
                                                                score-id))
                                          )
                                          (if (> whole 0.0)
                                              (* 1000.0 (/ mine whole))
                                              -1.0))
                ;;ECHOED so a detail response is self-describing: a client that cached it knows
                ;;which account it belongs to without keeping the request alongside.
               ,"account"           : account
               ,"bar"               : (ref-U|CT::CT_BAR)}
            )
        )
    )

    (defun URH_14|PoolForAsset:string (asset-id:string)
        @doc "Which AQP pool, if any, carries <asset-id> as its canonical asset -- the REVERSE \
            \ of `UR_AQP|PoolAssetId`, which AQP-POOL has no index for: a pool row stores its \
            \ own asset-id keyed BY pool-id, so there is no table that goes the other way. \
            \ \
            \ Added 2026-10-11 for the LP console (`RemoveLiquidityTab`), which already resolves \
            \ the SWPAIR behind an LP token (`SWP::UR_GetLpSwpair`) and needs this to resolve the \
            \ AQP pool-id too, for `CC_StakeTrueFungible`/`CC_StakeOrtoFungible`'s own `pool-id` \
            \ parameter. Passing a swpair there instead -- the bug this closes -- aborts with \
            \ \"No value found in table ... AQP|T|Pool for key: W|...\", because that table is \
            \ keyed on the AQP pool-id and a swpair string is never one. \
            \ \
            \ BAR means no AQP pool wraps this asset -- a real answer, not a missing one: most \
            \ swapped assets have no AQP pool at all. Scans every pool once; there is no cheaper \
            \ answer without an index this module does not own. \
            \ \
            \ !! IT RETURNS THE FIRST MATCH AND SAYS NOTHING ABOUT THE REST. Two pools may \
            \ carry one asset -- that is how a holder chooses between farms -- and this picks \
            \ whichever `URH_AQP|AllPoolIds` lists first. USE `URH_14|PoolsForAsset` unless \
            \ you already know which pool you mean; filling a stake form from this one sent a \
            \ real staker's LP to the wrong farm on 2026-11-22."
        (let*
            (
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (hit:[string]
                    (filter (lambda (p:string) (= (ref-AQP::UR_AQP|PoolAssetId p) asset-id))
                            (ref-AQP::URH_AQP|AllPoolIds)))
            )
            (if (= (length hit) 0) (ref-U|CT::CT_BAR) (at 0 hit))
        )
    )
    (defun URH_14|PoolsForAsset:[string] (asset-id:string)
        @doc "EVERY AQP pool carrying <asset-id> as its canonical asset. The plural of \
            \ `URH_14|PoolForAsset`, and the one a caller with no pool context should use. \
            \ \
            \ WHY THE SINGULAR WAS NOT ENOUGH. It ends on `(at 0 hit)` -- the FIRST match, with \
            \ the rest discarded and nothing said about it. That was right while one asset \
            \ meant one pool, and wrong from the day a second pool was issued over the same \
            \ LP: `AQP-POOL` has no uniqueness check on the asset, deliberately, because two \
            \ pools over one token is how a holder CHOOSES which farm to stake into. \
            \ \
            \ WHAT IT COST BEFORE THIS EXISTED, 2026-11-22. `SStoaLpPool` and `DHOuroLp` both \
            \ carry `W|SSTOA-OURO-WSTOA|LP`. OuronetUI's stake form filled its `pool-id` from \
            \ the singular, so a staker standing on the SStoaLpPool page staked 1,000,000 \
            \ frozen LP into `DHOuroLp` instead. NOTHING FAILED: the transaction succeeded, \
            \ the pre-filled id was displayed as a SYSTEM value, and the pool's own positions \
            \ tab correctly showed nothing -- because there genuinely was nothing in THAT \
            \ pool. Every surface told the truth about the wrong pool. \
            \ \
            \ AN EMPTY LIST IS A REAL ANSWER, not a missing one -- most swapped assets have no \
            \ AQP pool at all. Note the difference from the singular, which answers BAR: a \
            \ caller must not test this for equality with BAR. \
            \ \
            \ Scans every pool once, same cost as the singular. There is no cheaper answer \
            \ without an asset index, which `AQP-POOL` does not own."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
            )
            (filter (lambda (p:string) (= (ref-AQP::UR_AQP|PoolAssetId p) asset-id))
                    (ref-AQP::URH_AQP|AllPoolIds))
        )
    )

    (defun URC_14|LpFarmJoinProgress:object
        (account:string fvt-id:string lp-id:string)
        @doc "HOW FAR THIS ACCOUNT HAS GOT towards joining <fvt-id> with <lp-id> -- the resume\
            \ probe for the four-step registration, answered from CHAIN STATE and nothing else.\
            \ \
            \ NO CURSOR IS STORED ANYWHERE, and that is the design. Owner, 2026-12-04: the system has\
            \ to *`detect if the user has started this and resume from any step`*. A progress counter\
            \ in the browser is lost with the tab, wrong on a second device, and silently stale if a\
            \ step was taken by hand -- so completion is DERIVED, by asking the four questions the\
            \ steps answer. Re-asking always yields truth.\
            \ \
            \ THE FOUR STEPS, AND WHAT MAKES EACH ONE DONE:\
            \   1 a score entity you own whose shape EQUALS the farm template\
            \   2 an AQP pool over this LP  (ownership follows the ASSET -- see below)\
            \   3 that pool employs that score\
            \   4 that score is registered to the farm (pending) or already admitted\
            \ \
            \ STEP 2 IS DELIBERATELY NOT `a pool that employs the score` -- that is step 3. A freshly\
            \ issued pool employs nothing, so folding the two would read an interrupt between them as\
            \ `step 2 not done` and issue a SECOND POOL over the same LP. The chain permits that\
            \ (AQP-POOL has no uniqueness check on the asset, on purpose), so nothing downstream would\
            \ object.\
            \ \
            \ POOL OWNERSHIP IS NOT STORED. `URC_AqpOwnerKonto` resolves it FROM THE ASSET, so `a pool\
            \ I own` reduces to `a pool over an LP I own` -- and the caller already knows it owns the\
            \ LP, because that is why it is here. The probe therefore does not re-ask.\
            \ \
            \ PAIRS, NOT TWO INDEPENDENT SEARCHES. `URH_14|PoolsForAsset`s own @doc records what the\
            \ independent form cost: two pools over one LP is a legitimate shape, the stake form picked\
            \ the first, and 1,000,000 frozen LP went into the wrong pool with NOTHING FAILING. So the\
            \ winner here is the (score, pool) PAIR that is furthest along TOGETHER, and `rivals`\
            \ reports how many other scores also fit -- an ambiguity the caller must show rather than\
            \ resolve for the user."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                (ref-RPS:module{AcquisitionRewardPerShareV19} RPS)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV17} AQP-FVT)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (let*
                (
                    (bar:string (ref-U|CT::CT_BAR))
                    (latched:bool (ref-RPS::URC_FvtIzLatched fvt-id))
                    ;;CAN A SCORE EVEN BE BUILT? Latched, and the template still names the
                    ;;exemplar the boost wiring is derived from. A farm can be latched and
                    ;;unbuildable, which is a THIRD state the caller has to show -- not
                    ;;"step 1 pending" and not "all done".
                    (buildable:bool (ref-FVT::URC_FarmTemplateBuildable fvt-id))
                    (tpl:object (if latched (ref-RPS::URC_FarmTemplateFields fvt-id) {}))
                    ;;STEP 1 CANDIDATES — scores this account OWNS whose shape equals the
                    ;;template, by the farm's OWN comparison rather than a second opinion.
                    ;;
                    ;;OWNED, NOT HELD, and the first version got this exactly backwards. It
                    ;;used `URH_14|MyScoreEntities`, whose own @doc says *"every score this
                    ;;account HOLDS A POSITION IN"* -- and a score issued one transaction ago
                    ;;has no position in anything, so step 1 could never be detected as done.
                    ;;Measured in the fixture: Emma OWNED a freshly built score and that reader
                    ;;answered zero rows. The resume would have rebuilt her score for ever.
                    ;;
                    ;;A TRIPLET IS ONE CANDIDATE, NOT THREE. Its rungs are three rows sharing a
                    ;;`triplet-id`, and the ENTITY the farm admits is the triplet -- so rows in
                    ;;a triplet collapse to that id at type 3, and a loose score stands alone
                    ;;at type 1. `distinct` because the three rungs would otherwise each offer
                    ;;the same triplet.
                    (owned:[object]
                        (filter (lambda (r:object) (= (at "owner" r) account))
                            (URH_14|AllScoreEntities)))
                    (ents:[object]
                        (distinct
                            (map (lambda (r:object)
                                (if (at "in-triplet" r)
                                    { "t": 3, "i": (at "triplet-id" r) }
                                    { "t": 1, "i": (at "score-id" r) }))
                                owned)))
                    (fits:[string]
                        (if (not latched) []
                            (map (lambda (r:object) (at "i" r))
                                (filter (lambda (r:object)
                                    (= tpl (ref-RPS::URC_ScoreEntityTemplateFields
                                                (at "t" r) (at "i" r))))
                                    ents))))
                    ;;STEP 2 CANDIDATES — pools over this LP, BUT ONLY IF THEY ARE THIS
                    ;;ACCOUNT'S. Ownership of a class-0 pool resolves to the LP's swap-pair
                    ;;owner (`URC_AqpOwnerKontoFromClassAndAsset`), so the question is whether
                    ;;<account> owns the pair -- it is never stored on the pool row.
                    ;;
                    ;;THE FIRST VERSION SKIPPED THIS and asked only whether a pool EXISTS over
                    ;;the LP. Equivalent for the caller the flow is built for, who owns the LP
                    ;;by definition -- and wrong for everyone else: <<2P-R1c>> had a stranger
                    ;;reading STEP 2 on three pools none of which were theirs, which would have
                    ;;sent them to resume at step 3 against somebody else's pool.
                    (mine-lp:bool
                        (= (ref-SWP::UR_OwnerKonto (ref-SWP::UR_GetLpSwpair lp-id)) account))
                    (pools:[string] (if mine-lp (URH_14|PoolsForAsset lp-id) []))
                    ;;STEP 3 — the PAIRS that are actually joined, searched together.
                    (joined:[object]
                        (fold (+) []
                            (map (lambda (pid:string)
                                (map (lambda (sid:string) { "s": sid, "p": pid })
                                    (filter (lambda (sid:string)
                                        (contains sid (ref-AQP::URC_PoolActiveScoreIds pid)))
                                        fits)))
                                pools)))
                    ;;STEP 4 — of those, the one the farm already knows about.
                    (registered:[object]
                        (filter (lambda (r:object)
                            (or (ref-RPS::URC_FvtPendingExists fvt-id (at "s" r))
                                (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id (at "s" r))))
                            joined))
                    ;;THE WINNER: furthest along TOGETHER. A registered pair beats a merely
                    ;;joined one; a joined pair beats a loose score; a loose score beats
                    ;;nothing. Never "the first score" and "the first pool" resolved apart.
                    (won:object
                        (if (> (length registered) 0) (at 0 registered)
                        (if (> (length joined) 0) (at 0 joined)
                            { "s": (if (> (length fits) 0) (at 0 fits) bar)
                            , "p": (if (> (length pools) 0) (at 0 pools) bar) })))
                    (sid:string (at "s" won))
                    (pid:string (at "p" won))
                    ;;REGISTRATION ONLY COUNTS WHEN IT IS *THIS LP'S*. Both flags are gated on
                    ;;the winner having come from `joined` -- a pair whose pool carries this LP.
                    ;;
                    ;;WITHOUT THAT GATE A SPARE SCORE ANSWERS FOR A LP IT HAS NOTHING TO DO
                    ;;WITH. Step 1 is deliberately not LP-scoped (a fitting score you already
                    ;;own IS usable here, and a freshly built one has no pool and therefore no
                    ;;LP association at all), so `won` can fall back to a loose score -- and if
                    ;;that loose score happens to be admitted via ANOTHER pool, the unscoped
                    ;;form reports STEP 4 for an LP on which nothing has been done. Measured:
                    ;;ANHD owns `SStoaLpPower`, admitted to this farm through its own pool, and
                    ;;<<LFJ-3>> read `admitted: true` against a brand-new OURO/VST pair.
                    (lp-scoped:bool (> (length joined) 0))
                    (admitted:bool
                        (and lp-scoped (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id sid)))
                    (pending:bool
                        (and lp-scoped (ref-RPS::URC_FvtPendingExists fvt-id sid)))
                )
                { "latched"   : latched
                , "buildable" : buildable
                ;;THE STEP ALREADY COMPLETED, 0..4. The caller resumes at `step + 1`.
                , "step"      : (if (or admitted pending) 4
                                (if (> (length joined) 0) 3
                                (if (> (length pools) 0) 2
                                (if (> (length fits) 0) 1 0))))
                , "score-id"  : sid
                , "pool-id"   : pid
                , "pending"   : pending
                , "admitted"  : admitted
                ;;AMBIGUITY, SURFACED NOT RESOLVED. More than one fitting score, or more than
                ;;one pool over this LP, means the probe PICKED one -- and the user should be
                ;;told rather than have a choice made quietly on their behalf.
                , "rival-scores" : (length fits)
                , "rival-pools"  : (length pools)
                ;;WHETHER THE LP IS EVEN THEIRS. A false here explains a step of 0 or 1 that
                ;;would otherwise look like "nothing done yet" on a farm full of pools.
                , "owns-lp"      : mine-lp
                }
            )
        )
    )

    (defun URH_14|MyPoolIds:[string] (account:string)
        @doc "Every pool this account is a BENEFICIARY in, across all four asset kinds, deduped. \
            \ Four scans, one per tracker table -- there is no single staking table and a pool \
            \ can hold legs of more than one kind, so a stake in any of them puts the account in \
            \ that pool exactly once."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
            )
            (distinct
                (map (lambda (r:object) (at "pool-id" r))
                     (+ (+ (ref-AQP::URH_AQP|DptfStakesByBeneficiary account)
                           (ref-AQP::URH_AQP|DpofStakesByBeneficiary account))
                        (+ (ref-AQP::URH_AQP|DpsfStakesByBeneficiary account)
                           (ref-AQP::URH_AQP|DpnfStakesByBeneficiary account)))))
        )
    )

    (defun URH_14|MyScoreEntities:[object] (account:string)
        @doc "A view -- every score this account holds a position in, one row per \
            \ (pool, score) pair. \
            \ \
            \ ONE ROW PER PAIR, NOT PER SCORE, because the chain keys the standing that way: the \
            \ same score in two pools is two independent positions with two independent numbers, \
            \ and summing them here would hide which pool to act on. \
            \ \
            \ VERY HEAVY -- four cross-pool scans, then a point read per (pool x score slot). \
            \ `/local` only, and it needs a generous gas limit; the anchors slice's \
            \ `URH_13|MyAnchorableAssets` measured above 150,000 and this reaches further."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
            )
            ;;ZERO ROWS ARE DROPPED. An account that has unstaked keeps a row at 0 until it is
            ;;swept, and a list of scores you do not hold is noise on the one screen whose whole
            ;;job is "what am I earning".
            (filter (lambda (r:object) (> (at "final" r) 0.0))
                (fold (+) []
                    (map (lambda (p:string)
                             (map (lambda (s:string) (URC_14|MyScoreInPool account p s))
                                  (ref-AQP::URC_PoolActiveScoreIds p)))
                         (URH_14|MyPoolIds account))))
        )
    )
)
