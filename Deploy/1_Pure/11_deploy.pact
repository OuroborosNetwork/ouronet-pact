;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 11 of 17
;; This is STEP 11 of 18 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-10 must have run first, including the init steps between deploys.
;; 3 source file(s), 576,089 gas measured in the REPL gas model, 336,664 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03b_DOM.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04_RPS.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04b_RPSC.pact
;;
;; TOTAL: 2 interface(s), 3 module(s), 26 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03b_DOM.pact
;;      interface  AcquisitionDominanceV4
;;      module     AQP-DOM
;;      table      P|T
;;      table      P|MT
;;      table      DOM|T|Epoch
;;      table      DOM|T|Mint
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04_RPS.pact
;;      interface  AcquisitionRewardPerShareV18
;;      module     RPS
;;      table      P|T
;;      table      P|MT
;;      table      FVT|T|RPS|Global
;;      table      FVT|T|RPS|Lanes
;;      table      FVT|T|ScoreEntities
;;      table      FVT|T|RPS|Member
;;      table      FVT|T|RPS|User
;;      table      FVT|T|RPS|LegWeight
;;      table      FVT|T|RPS|Stream
;;      table      FVT|T|MemberUserWeight
;;      table      FVT|T|MemberVault
;;      table      FVT|T|ForcedFixCount
;;      table      FVT|T|RewardAggregate
;;      table      FVT|T|ScoreEntityLink
;;      table      FVT|T|MultipletFamily
;;      table      FVT|T|UserPresence
;;      table      FVT|T|AgencyFee
;;      table      FVT|T|QualitySplit
;;      table      FVT|T|DsaOracleConfig
;;      table      FVT|T|MemberCounts
;;      table      FVT|T|FarmTemplate
;;      table      FVT|T|PendingMember
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04b_RPSC.pact
;;      module     AQP-RPSC
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03b_DOM.pact =============
(interface AcquisitionDominanceV4
    @doc "THE DOMINANCE POINT -- an AQP earning algorithm, tied to the Elite Account, for reward \
        \ lanes of kind DOMINANCE_SPLIT. TOKEN-AGNOSTIC: a lane names a REWARD token, a BELOW \
        \ token and an ABOVE token, and this module decides per user and per epoch how much of \
        \ an accrual is paid BELOW rather than ABOVE, and by how much the pair scales with the \
        \ collector's Elite standing. It is NOT a VESTA mechanic -- VESTA is its first consumer \
        \ (owner ruling, 2026-12-02; see the file header). \
        \ The caller (04_RPS.pact) supplies the lane history and the user's scores; the \
        \ ARITHMETIC here is pure compute on arguments, which is what makes it unit-testable \
        \ corner by corner."
    (defschema DOM|Epoch
        @doc "Key = <FVT-ID> | <DPTF-ID> | <Score-Entity-ID> | <epoch>. The lane's dominance \
            \ history. NO USER IN THE KEY, which is the whole point: the Raw/Condensed split \
            \ costs nothing per staker at inject and is paid for by each user, in their own \
            \ transaction, when they settle. \
            \ THE SCORE ENTITY IS IN THE KEY BECAUSE THE ACCRUAL INDEX IS. URC_FvtTier1IndexRps \
            \ is single-tier for a VAULT or treasury (the lane-global current-rps, shared by \
            \ every member) but PER MEMBER for a FARM (member-deb-rps on FVT|T|RPS|Member, since \
            \ the farm splits each inject across members by STOA weight first). Replaying a \
            \ farm user against a lane-level drps would pay them the whole farm's index. \
            \ So: a vault writes ONE row per inject under CT_DOM_LANE_SCOPE and stays O(1) in \
            \ members; a farm writes one per member, inside the member loop its split already \
            \ runs, so inject gains no asymptotic cost there either. \
            \ <drps> is the index delta THIS inject added and <rps-after> the running index once \
            \ it had. Both are stored, and the redundancy is load-bearing: <drps> is what the \
            \ per-epoch Raw split needs, while <rps-after> is what lets a CAPPED replay stop \
            \ part-way through and still leave last-rps and last-epoch agreeing with each other. \
            \ <g> is the lane-level, ACCOUNT-FREE dominance scalar in force for that inject; a \
            \ user's own threshold is g x m_u, where m_u is their DEB -- the per-account term \
            \ having factored out, which is the whole reason one stored number per inject can \
            \ serve every account. CORRECTED 2026-12-02: m_u USED to be (10-tier)/10 and the \
            \ word here was TIER-FREE. The stored rows did not change meaning when the factor \
            \ did, and that is not luck -- it is what factoring the per-account term out BUYS. \
            \ g = CT_DOM_NO_POINT (-1.0) means no dominance point existed for that inject and \
            \ the whole of that slice is Raw. It is NOT 0.0 -- zero would cap every user at \
            \ nothing and send the lot to Condensed instead. \
            \ <cap> IS THE CEILING ON THE DOMINANCE POINT for that inject, absolute and in the \
            \ same units as <g>: CT_DOM_MAX_SHARE x V, i.e. 800 permille of whatever the FVT \
            \ was worth. It is STORED rather than re-derived because both it and <g> are \
            \ functions of V through a LADDER that lives in code, and a ladder edit must not \
            \ re-price epochs that stakers have not yet settled. Carries CT_DOM_NO_POINT \
            \ whenever <g> does, so the two columns are always readable as a pair. \
            \ BOTH ARE DERIVED AT WRITE TIME, inside XE_WriteEpoch, from the ONE primitive \
            \ RPS passes in -- the FVT value V. See that function for why V and not g crosses \
            \ the module boundary."
        drps:decimal
        rps-after:decimal
        g:decimal
        cap:decimal
        fvt-id:string
        dptf-id:string
        score-entity-id:string
        epoch:integer
    )
    (defschema DOM|Mint
        @doc "Key = <DPTF-ID>, the lane token. ONE ROW PER REWARD TOKEN, aggregated over every \
            \ lane that pays it -- so a reward token has exactly one row however many \
            \ aggregators carry a lane paying it. (Primal VESTA is the first such token; \
            \ nothing in this schema is specific to it.) \
            \ WHY THIS LEDGER EXISTS AT ALL. A DOMINANCE_SPLIT collect BURNS the nominal lane \
            \ amount and MINTS the elite-scaled pair, so the two sides of that transaction are \
            \ DELIBERATELY UNEQUAL and the difference IS the expansion the elite multiplier \
            \ bought. Nothing else in the system can see it: the burn and the two mints are \
            \ DPTF supply movements on three different tokens, and no supply figure anywhere \
            \ separates `minted because it was earned` from `minted because the collector \
            \ holds elite AURYN`. Without this row the expansion is unobservable in arrears. \
            \ <base-paid> is what the lane actually funded; <bonus-minted> is what the \
            \ multiplier added. bonus/base over a known number of epochs IS the expansion \
            \ coefficient. <below-minted> + <above-minted> = base-paid + bonus-minted by \
            \ construction, which is what makes the row self-checking."
        base-paid:decimal
        bonus-minted:decimal
        below-minted:decimal
        above-minted:decimal
        dptf-id:string
    )
    (defun P|UEV_IMC ())
    (defun UCk_Epoch:string (fvt-id:string dptf-id:string score-entity-id:string epoch:integer))
    (defun UC_DominanceDebFactor:decimal (deb:decimal))
    (defun UC_EliteMultiplier:decimal (elite-auryn:decimal))
    (defun UCv_DominanceBaseThreshold:decimal (fvt-value:decimal))
    (defun UCv_SleepingMultiplier:decimal (years:integer))
    (defun UC_MaxSleepYears:integer (elite-major:integer elite-minor:integer))
    (defun UCv_FrozenMultiplier:decimal (elite-major:integer elite-minor:integer))
    (defun UC_DominanceScalar:decimal (fvt-value:decimal threshold-floor:decimal))
    (defun UC_DominanceCap:decimal (fvt-value:decimal threshold-floor:decimal))
    (defun UC_EpochRowCap:decimal (row:object))
    (defun UC_BelowFromEpochs:decimal
        (drps-list:[decimal] g-list:[decimal] cap-list:[decimal] figure:decimal
         deb-score:decimal dom-factor:decimal precision:integer))
    (defun UR_Epoch:object{DOM|Epoch} (fvt-id:string dptf-id:string score-entity-id:string epoch:integer))
    (defun UR_EpochRpsAfter:decimal (fvt-id:string dptf-id:string score-entity-id:string epoch:integer))
    (defun URC_EpochWindow:[object{DOM|Epoch}] (fvt-id:string dptf-id:string score-entity-id:string from-epoch:integer to-epoch:integer))
    (defun UR_Mint:object{DOM|Mint} (dptf-id:string))
    (defun UR_MintBasePaid:decimal (dptf-id:string))
    (defun UR_MintBonusMinted:decimal (dptf-id:string))
    (defun UR_MintBelowMinted:decimal (dptf-id:string))
    (defun UR_MintAboveMinted:decimal (dptf-id:string))
    (defun URC_EliteBearer:string (user-id:string))
    (defun URC_UserDominanceFactor:decimal (user-id:string))
    (defun URC_UserEliteMultiplier:decimal (user-id:string))
    (defun URC_TripletUserBaseSum:decimal (user-id:string triplet-id:string))
    (defun URC_ScoreBoostedTotal:decimal (score-id:string))
    (defun URC_UserScoreBoostedTotal:decimal (user-id:string pool-id:string score-id:string))
    (defun URC_TripletUserBoostedSum:decimal (user-id:string triplet-id:string))
    (defun URC_SumMemberBaseScores:decimal (score-entity-ids:[string] score-entity-types:[integer]))
    (defun URC_SumMemberBoostedScores:decimal (score-entity-ids:[string] score-entity-types:[integer]))
    (defun URC_ScoreEntityUserBaseWeight:decimal (user-id:string pool-id:string score-entity-type:integer score-entity-id:string))
    (defun URC_ScoreEntityUserBoostedWeight:decimal (user-id:string pool-id:string score-entity-type:integer score-entity-id:string))
    (defun URC_MintExpansion:decimal (dptf-id:string))
    (defun URC_BelowShare:decimal
        (fvt-id:string dptf-id:string score-entity-id:string from-epoch:integer to-epoch:integer
         figure:decimal deb-score:decimal dom-factor:decimal precision:integer))
    (defun XE_WriteEpoch:string
        (fvt-id:string dptf-id:string score-entity-id:string epoch:integer drps:decimal
         rps-after:decimal fvt-value:decimal))
    (defun XE_BumpMint:string
        (dptf-id:string base-paid:decimal bonus-minted:decimal
         below-minted:decimal above-minted:decimal))
)
(module AQP-DOM GOV
    (implements OuronetPolicyV2)
    (implements AcquisitionDominanceV4)
    (defconst GOV|MD_DOM (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV () (compose-capability (GOV|DOM_ADMIN)))
    (defcap GOV|DOM_ADMIN () (enforce-guard GOV|MD_DOM))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DOM|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DOM|CALLER))
        (compose-capability (SECURE))
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        (with-default-read P|MT P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := mp}
            mp
        )
    )
    (defun P|UEV_IMC ()
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
            )
            (ref-U|G::UEV_Any (P|UR_IMP))
        )
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        (with-capability (GOV|DOM_ADMIN)
            (write P|T policy-name {"policy" : policy-guard})
        )
    )
    (defun P|A_RemoveIMP (policy-guard:guard)
        (with-capability (GOV|DOM_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (!= policy-guard dg) "The module's own SECURE seed cannot be revoked")
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" : (ref-U|LST::UC_RemoveItem mp policy-guard)})
                )
            )
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        (with-capability (GOV|DOM_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (contains dg policy-guards) "The module's own SECURE seed must be present")
                (write P|MT P|I {"m-policies" : (distinct policy-guards)})
            )
        )
    )
    (defun P|A_Define ()
        true
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|DOM_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" :
                            (if (contains policy-guard mp) mp (+ mp [policy-guard]))})
                )
            )
        )
    )
    (defconst CT_DOM_NO_POINT:decimal                   -1.0)
    (defconst CT_DOM_MIN_VALUE:decimal                  1.000001)
    (defconst CT_DOM_LANE_SCOPE:string                  "|")
    (defconst CT_SCORE_ENTITY_TRIPLET:integer           3)
    (defconst CT_DOM_PREC:integer                       6)
    (defconst CT_DOM_DEB_MAX:decimal                    4.71)
    (defconst CT_DOM_EA_UNIT:decimal                    10000.0)
    (defconst CT_DOM_EA_STEP:decimal                    0.5)
    (defconst CT_DOM_MAX_SHARE:decimal                  0.8)
    (defconst BAR                                       (CT_Bar))
    (deftable DOM|T|Epoch:{AcquisitionDominanceV4.DOM|Epoch})
    (deftable DOM|T|Mint:{AcquisitionDominanceV4.DOM|Mint})
    (defcap SECURE ()
        true
    )
    (defcap DOM|XE>WRITE-EPOCH (fvt-id:string dptf-id:string epoch:integer)
        (compose-capability (SECURE))
    )
    (defcap DOM|XE>BUMP-MINT (dptf-id:string base-paid:decimal bonus-minted:decimal)
        (compose-capability (SECURE))
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UCk_Epoch:string (fvt-id:string dptf-id:string score-entity-id:string epoch:integer)
        (format "{}|{}|{}|{}" [fvt-id dptf-id score-entity-id epoch])
    )
    (defconst CT_SLEEP_LADDER:[decimal]
      [
        1.011978141345759135 1.014295364792125460 1.016998767191242713 1.020139838554226335 1.023774474086979700
        1.027962901166763723 1.032769507307145986 1.038262555355394414 1.044513772832331983 1.051597803520000000
        1.059591511176747839 1.068573127647901101 1.078621240660116510 1.089813620234168835 1.102225886894275830
        1.115930029634318566 1.130992786834976924 1.147473908893094111 1.165424327078090392 1.184884258895036416
        1.205881285811331695 1.228428444376559071 1.252522376304065382 1.278141586755764345 1.305244862652117320
      ]
      "Sleeping multiplier by whole years 1..25, index n-1.")
    (defun UCv_SleepingMultiplier:decimal (years:integer)
        (enforce (and (>= years 1) (<= years 25))
            "Sleeping term must be a whole number of years in 1..25")
        (at (- years 1) CT_SLEEP_LADDER)
    )
    (defun UC_MaxSleepYears:integer (elite-major:integer elite-minor:integer)
        (let
            (
                (v:integer (+ (* 5 (- elite-major 2)) (if (> elite-minor 3) (- elite-minor 3) 0)))
            )
            (if (< v 0) 0 (if (> v 25) 25 v))
        )
    )
    (defun UCv_FrozenMultiplier:decimal (elite-major:integer elite-minor:integer)
        (enforce (>= elite-major 3) "Frozen VESTA requires Elite tier 3 or above")
        (+ 1.0
            (/ (+ 40.0 (+ (* 2.5 (dec (- elite-minor 1))) (* 17.5 (dec (- elite-major 3))))) 100.0))
    )
    (defun UC_DominanceDebFactor:decimal (deb:decimal)
        (if (< deb 1.0)
            1.0
            (if (> deb CT_DOM_DEB_MAX) CT_DOM_DEB_MAX (floor deb CT_DOM_PREC))
        )
    )
    (defun UC_EliteMultiplier:decimal (elite-auryn:decimal)
        (if (<= elite-auryn 0.0)
            1.0
            (floor
                (+ 1.0
                    (* CT_DOM_EA_STEP
                        (log 2.0 (+ 1.0 (/ (floor elite-auryn 0) CT_DOM_EA_UNIT)))))
                CT_DOM_PREC)
        )
    )
    (defun UCv_DominanceBaseThreshold:decimal (fvt-value:decimal)
        (enforce (>= fvt-value CT_DOM_MIN_VALUE)
            "AQP-DOM: Dominance threshold undefined at or below unit FVT value")
        (let*
            (
                (sf:decimal (+ 1.0 (/ (/ fvt-value 1000.0) 1000.0)))
                (sl:decimal (+ 2.0 (/ 5.0 sf)))
                (sn:decimal (+ 25.0 (/ 75.0 sf)))
            )
            (floor (/ sn (log sl fvt-value)) CT_DOM_PREC)
        )
    )
    (defun UC_DominanceScalar:decimal (fvt-value:decimal threshold-floor:decimal)
        (if (or (< fvt-value threshold-floor) (< fvt-value CT_DOM_MIN_VALUE))
            CT_DOM_NO_POINT
            (floor
                (* (/ (UCv_DominanceBaseThreshold fvt-value) 100.0) fvt-value)
                CT_DOM_PREC)
        )
    )
    (defun UC_DominanceCap:decimal (fvt-value:decimal threshold-floor:decimal)
        (if (or (< fvt-value threshold-floor) (< fvt-value CT_DOM_MIN_VALUE))
            CT_DOM_NO_POINT
            (floor (* CT_DOM_MAX_SHARE fvt-value) CT_DOM_PREC)
        )
    )
    (defun UC_EpochRowCap:decimal (row:object)
        (if (contains "cap" row) (at "cap" row) CT_DOM_NO_POINT)
    )
    (defun UC_BelowFromEpochs:decimal
        (drps-list:[decimal] g-list:[decimal] cap-list:[decimal] figure:decimal
         deb-score:decimal dom-factor:decimal precision:integer)
        (let
            (
                (point-list:[decimal]
                    (zip
                        (lambda (g:decimal cap:decimal)
                            (if (< g 0.0)
                                CT_DOM_NO_POINT
                                (let ((u:decimal (* g dom-factor)))
                                    (if (and (>= cap 0.0) (> u cap)) cap u))))
                        g-list cap-list))
            )
            (floor
                (* deb-score
                    (fold (+) 0.0
                        (zip
                            (lambda (d:decimal point:decimal)
                                (* d
                                    (if (< point 0.0)
                                        1.0
                                        (if (<= figure 0.0)
                                            0.0
                                            (if (>= point figure) 1.0 (/ point figure))))))
                            drps-list point-list)))
                precision)
        )
    )
    (defun UDC_DOM|Epoch:object{AcquisitionDominanceV4.DOM|Epoch}
        (
            drps:decimal
            rps-after:decimal
            g:decimal
            cap:decimal
            fvt-id:string
            dptf-id:string
            score-entity-id:string
            epoch:integer
        )
        {"drps"             : drps
        ,"rps-after"        : rps-after
        ,"g"                : g
        ,"cap"              : cap
        ,"fvt-id"           : fvt-id
        ,"dptf-id"          : dptf-id
        ,"score-entity-id"  : score-entity-id
        ,"epoch"            : epoch}
    )
    (defun UDC_DOM|Mint:object{AcquisitionDominanceV4.DOM|Mint}
        (
            base-paid:decimal
            bonus-minted:decimal
            below-minted:decimal
            above-minted:decimal
            dptf-id:string
        )
        {"base-paid"        : base-paid
        ,"bonus-minted"     : bonus-minted
        ,"below-minted"     : below-minted
        ,"above-minted"     : above-minted
        ,"dptf-id"          : dptf-id}
    )
    (defun UR_Epoch:object{AcquisitionDominanceV4.DOM|Epoch}
        (fvt-id:string dptf-id:string score-entity-id:string epoch:integer)
        (let
            (
                (row:object
                    (try {} (read DOM|T|Epoch (UCk_Epoch fvt-id dptf-id score-entity-id epoch))))
            )
            (if (not (contains "drps" row))
                (UDC_DOM|Epoch 0.0 0.0 CT_DOM_NO_POINT CT_DOM_NO_POINT
                    fvt-id dptf-id score-entity-id epoch)
                (UDC_DOM|Epoch (at "drps" row) (at "rps-after" row) (at "g" row)
                    (UC_EpochRowCap row)
                    fvt-id dptf-id score-entity-id epoch)
            )
        )
    )
    (defun UR_EpochRpsAfter:decimal (fvt-id:string dptf-id:string score-entity-id:string epoch:integer)
        (at "rps-after" (UR_Epoch fvt-id dptf-id score-entity-id epoch))
    )
    (defun UR_Mint:object{AcquisitionDominanceV4.DOM|Mint} (dptf-id:string)
        (with-default-read DOM|T|Mint dptf-id
            {"base-paid"    : 0.0
            ,"bonus-minted" : 0.0
            ,"below-minted" : 0.0
            ,"above-minted" : 0.0
            ,"dptf-id"      : dptf-id}
            {"base-paid"    := base-paid
            ,"bonus-minted" := bonus-minted
            ,"below-minted" := below-minted
            ,"above-minted" := above-minted}
            (UDC_DOM|Mint base-paid bonus-minted below-minted above-minted dptf-id)
        )
    )
    (defun UR_MintBasePaid:decimal (dptf-id:string)
        (at "base-paid" (UR_Mint dptf-id))
    )
    (defun UR_MintBonusMinted:decimal (dptf-id:string)
        (at "bonus-minted" (UR_Mint dptf-id))
    )
    (defun UR_MintBelowMinted:decimal (dptf-id:string)
        (at "below-minted" (UR_Mint dptf-id))
    )
    (defun UR_MintAboveMinted:decimal (dptf-id:string)
        (at "above-minted" (UR_Mint dptf-id))
    )
    (defun URC_EpochWindow:[object{AcquisitionDominanceV4.DOM|Epoch}]
        (fvt-id:string dptf-id:string score-entity-id:string from-epoch:integer to-epoch:integer)
        (if (>= from-epoch to-epoch)
            []
            (map
                (lambda (e:integer) (UR_Epoch fvt-id dptf-id score-entity-id e))
                (enumerate (+ from-epoch 1) to-epoch))
        )
    )
    (defun URC_EliteBearer:string (user-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (if (ref-DALOS::UR_AccountType user-id)
                (ref-DALOS::UR_AccountSovereign user-id)
                user-id)
        )
    )
    (defun URC_UserDominanceFactor:decimal (user-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (UC_DominanceDebFactor
                (ref-DALOS::UR_Elite-DEB (URC_EliteBearer user-id)))
        )
    )
    (defun URC_UserEliteMultiplier:decimal (user-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
            )
            (if (= ea-id BAR)
                1.0
                (UC_EliteMultiplier
                    (ref-DPTF::UR_AccountSupply ea-id (URC_EliteBearer user-id)))
            )
        )
    )
    (defun URC_SumMemberBaseScores:decimal
        (score-entity-ids:[string] score-entity-types:[integer])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (fold (+) 0.0
                (zip
                    (lambda (sid:string stype:integer)
                        (if (= stype CT_SCORE_ENTITY_TRIPLET)
                            (+
                                (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletBronzeScoreId sid))
                                (+
                                    (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletSilverScoreId sid))
                                    (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletGoldenScoreId sid))
                                )
                            )
                            (ref-SCR::UR_SCR|ScoreTotalBaseScore sid)
                        )
                    )
                    score-entity-ids score-entity-types))
        )
    )
    (defun URC_ScoreBoostedTotal:decimal (score-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (+ (ref-SCR::UR_SCR|ScoreTotalBaseScore score-id)
               (ref-SCR::UR_SCR|ScoreTotalBoostedScore score-id))
        )
    )
    (defun URC_UserScoreBoostedTotal:decimal (user-id:string pool-id:string score-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (+ (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id pool-id score-id)
               (ref-SCR::UR_U-SCR|UserScoreBoostedScore user-id pool-id score-id))
        )
    )
    (defun URC_SumMemberBoostedScores:decimal
        (score-entity-ids:[string] score-entity-types:[integer])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (fold (+) 0.0
                (zip
                    (lambda (sid:string stype:integer)
                        (if (= stype CT_SCORE_ENTITY_TRIPLET)
                            (+
                                (URC_ScoreBoostedTotal (ref-SCR::UR_SCR|TripletBronzeScoreId sid))
                                (+
                                    (URC_ScoreBoostedTotal (ref-SCR::UR_SCR|TripletSilverScoreId sid))
                                    (URC_ScoreBoostedTotal (ref-SCR::UR_SCR|TripletGoldenScoreId sid))
                                )
                            )
                            (URC_ScoreBoostedTotal sid)
                        )
                    )
                    score-entity-ids score-entity-types))
        )
    )
    (defun URC_TripletUserBoostedSum:decimal (user-id:string triplet-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id))
                (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id))
                (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id))
            )
            (+
                (URC_UserScoreBoostedTotal user-id (ref-SCR::UR_SCR|ScoreAqpoolLink bronze-id) bronze-id)
                (+
                    (URC_UserScoreBoostedTotal user-id (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id) silver-id)
                    (URC_UserScoreBoostedTotal user-id (ref-SCR::UR_SCR|ScoreAqpoolLink golden-id) golden-id)
                )
            )
        )
    )
    (defun URC_TripletUserBaseSum:decimal (user-id:string triplet-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id))
                (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id))
                (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id))
            )
            (+
                (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink bronze-id) bronze-id)
                (+
                    (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id) silver-id)
                    (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink golden-id) golden-id)
                )
            )
        )
    )
    (defun URC_ScoreEntityUserBaseWeight:decimal
        (user-id:string pool-id:string score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (URC_TripletUserBaseSum user-id score-entity-id)
                (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id pool-id score-entity-id)
            )
        )
    )
    (defun URC_ScoreEntityUserBoostedWeight:decimal
        (user-id:string pool-id:string score-entity-type:integer score-entity-id:string)
        (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
            (URC_TripletUserBoostedSum user-id score-entity-id)
            (URC_UserScoreBoostedTotal user-id pool-id score-entity-id)
        )
    )
    (defun URC_MintExpansion:decimal (dptf-id:string)
        (let
            (
                (row:object{AcquisitionDominanceV4.DOM|Mint} (UR_Mint dptf-id))
            )
            (let
                (
                    (base:decimal (at "base-paid" row))
                )
                (if (<= base 0.0)
                    1.0
                    (floor (/ (+ base (at "bonus-minted" row)) base) CT_DOM_PREC))
            )
        )
    )
    (defun URC_BelowShare:decimal
        (fvt-id:string dptf-id:string score-entity-id:string from-epoch:integer to-epoch:integer
         figure:decimal deb-score:decimal dom-factor:decimal precision:integer)
        (let
            (
                (window:[object{AcquisitionDominanceV4.DOM|Epoch}]
                    (URC_EpochWindow fvt-id dptf-id score-entity-id from-epoch to-epoch))
            )
            (UC_BelowFromEpochs
                (map (lambda (r:object{AcquisitionDominanceV4.DOM|Epoch}) (at "drps" r)) window)
                (map (lambda (r:object{AcquisitionDominanceV4.DOM|Epoch}) (at "g" r)) window)
                (map (lambda (r:object{AcquisitionDominanceV4.DOM|Epoch}) (UC_EpochRowCap r)) window)
                figure deb-score dom-factor precision)
        )
    )
    (defun WI_Epoch:string
        (fvt-id:string dptf-id:string score-entity-id:string epoch:integer drps:decimal
         rps-after:decimal g:decimal cap:decimal)
        (require-capability (SECURE))
        (insert DOM|T|Epoch (UCk_Epoch fvt-id dptf-id score-entity-id epoch)
            (UDC_DOM|Epoch drps rps-after g cap fvt-id dptf-id score-entity-id epoch))
    )
    (defun WI_Mint:string
        (dptf-id:string base-paid:decimal bonus-minted:decimal
         below-minted:decimal above-minted:decimal)
        (require-capability (SECURE))
        (let
            (
                (row:object{AcquisitionDominanceV4.DOM|Mint} (UR_Mint dptf-id))
            )
            (write DOM|T|Mint dptf-id
                (UDC_DOM|Mint
                    (+ (at "base-paid" row) base-paid)
                    (+ (at "bonus-minted" row) bonus-minted)
                    (+ (at "below-minted" row) below-minted)
                    (+ (at "above-minted" row) above-minted)
                    dptf-id))
        )
    )
    (defun XE_WriteEpoch:string
        (fvt-id:string dptf-id:string score-entity-id:string epoch:integer drps:decimal
         rps-after:decimal fvt-value:decimal)
        (P|UEV_IMC)
        (with-capability (DOM|XE>WRITE-EPOCH fvt-id dptf-id epoch)
            (WI_Epoch fvt-id dptf-id score-entity-id epoch drps rps-after
                (UC_DominanceScalar fvt-value 0.0)
                (UC_DominanceCap fvt-value 0.0))
        )
    )
    (defun XE_BumpMint:string
        (dptf-id:string base-paid:decimal bonus-minted:decimal
         below-minted:decimal above-minted:decimal)
        (P|UEV_IMC)
        (with-capability (DOM|XE>BUMP-MINT dptf-id base-paid bonus-minted)
            (WI_Mint dptf-id base-paid bonus-minted below-minted above-minted)
        )
    )
)


;; --- tables for 03b_DOM.pact (4 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table DOM|T|Epoch)
;; (create-table DOM|T|Mint)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04_RPS.pact ==============
(interface AcquisitionRewardPerShareV18
    @doc "RPS reward-per-share ledger interface (extracted from AQP-FVT, #75). Per-field \
        \ global/member/user/stream + member-vault + forced-fix readers, the SECURE-composed \
        \ IMC-gated XE_ writer entrypoints FVT drives, and the royalty-custody XE_/URCi that \
        \ DSA consumes. Object-returning full-row readers/constructors stay in the RPS module."
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ())
    (defun UCk_MultipletFamily:string (token-0-id:string token-1-id:string token-2-id:string))
    (defun URC_CollectClaimableRewards:decimal (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))
    (defun URC_CollectShortfall:decimal (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))
    (defun UC_CapToPot:decimal (amount:decimal pot:decimal))
    (defun URC_FvtHasScoreEntityLinks:bool (fvt-id:string))
    (defun URC_FvtRpsGlobalRowExists:bool (fvt-id:string dptf-id:string))
    (defun URC_FvtScoreEntityLinkRowExists:bool (fvt-id:string score-entity-id:string))
    (defun URC_FvtSweepTotalPresent:integer (score-ids:[string]))
    (defun URC_FvtTier1IndexRps:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun URC_MultipletFamilyExists:bool (multiplet-family-id:string))
    (defun URC_ResolveScoreEntityGhostWeight:decimal (score-entity-type:integer score-entity-id:string fvt-class:integer swpair:string))
    (defun URC_BuildStakeSettleBundleShort:object (pool-id:string beneficiary-id:string))
    (defun URHC_BuildStakeSettleBundle:object (pool-id:string beneficiary-id:string))
    (defun URH_FVT-RG|EnabledRewardRows:[string] (fvt-id:string))
    (defun URH_FvtEnabledScoreEntityIdsForFvt:[string] (fvt-id:string))
    (defun URH_FvtPresentUsers:[string] (fvt-id:string))
    (defun URH_FvtStalePresentUsers:[string] (fvt-id:string))
    (defun UR_FVT-FFC|Count:integer (fvt-id:string dptf-id:string user-id:string))
    (defun UR_FVT-MF|Active:bool (multiplet-family-id:string))
    (defun UR_FVT-MV|AvailableRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RG|AvailableRewards:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|MultipletFamilyId:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|RewardEnabled:bool (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|Epoch:integer (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|BelowDptfId:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|AboveDptfId:string (fvt-id:string dptf-id:string))
    (defun WU_RpsGlobal|Epoch:string (fvt-id:string dptf-id:string epoch:integer))
    (defun XI_DomOpenEpoch:integer (fvt-id:string reward-dptf-id:string))
    (defun XI_DomScalar:decimal (fvt-id:string))
    (defun WU_RpsUser|BelowSettle:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string below-share:decimal last-epoch:integer))
    (defun XI_DomBankBelow:string (user-id:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string new-pending:decimal))
    (defun URC_BelowShareOfPayout:decimal (user-id:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string payout:decimal))
    (defun XI_DomRecord:string (fvt-id:string reward-dptf-id:string score-entity-id:string epoch:integer g:decimal drps:decimal rps-after:decimal))
    (defun UR_FVT-RG|MinInjectAmount:decimal (fvt-id:string dptf-id:string))
    (defun XE_SetMinInjectAmount:string (fvt-id:string reward-dptf-id:string min-inject-amount:decimal))
    (defun XE_FixUserFvtDebIn:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string user-id:string members:[string] reward-rows:[string]))
    (defun UR_FVT-RG|RewardKind:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-SEL|Enabled:bool (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|ScoreEntityType:integer (fvt-id:string score-entity-id:string))
    (defun UR_FVT|FvtClass:integer (fvt-id:string))
    (defun UR_FVT|MemberLinkCount:integer (fvt-id:string))
    (defun UR_FVT|MembershipMode:string (fvt-id:string))
    (defun UR_FVT|Mosaic:bool (fvt-id:string))
    (defun UR_FVT|DsaFamilyId:string (fvt-id:string))
    (defun UR_FVT|DsaUnitScore:integer (fvt-id:string))
    (defun URC_DelegationQuintessence:decimal (score-entity-id:string))
    (defun URC_MemberEffectiveCaptureUnits:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT|OwnerKonto:string (fvt-id:string))
    (defun XE_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string fvt-id:string reward-dptf-id:string))
    (defun XE_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string fvt-id:string reward-dptf-id:string swpair:string))
    (defun XE_FvtSweepRecomputeChunk:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string score-entity-id:string swept-boost-class-id:string users:[string]))
    (defun XE_SetAgencyFee:string (fvt-id:string score-entity-id:string operator-konto:string fee-per-mille:integer))
    (defun XE_WithdrawRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string fvt-id:string reward-dptf-id:string destination:string))
    (defun XE_QualitySplit:string (fvt-id:string dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer]))
    (defun XE_FvtForcedFixCount|Zero:string (fvt-id:string dptf-id:string user-id:string))
    (defun XE_MemberVault|AvailableRewards:string (fvt-id:string score-entity-id:string dptf-id:string available-rewards:decimal))
    (defun XE_RpsGlobal|AvailableRewards:string (fvt-id:string dptf-id:string available-rewards:decimal))
    (defun A_RepairLanePot:string (patron:string executor:string fvt-id:string reward-dptf-id:string available-rewards:decimal))
    (defun XE_RpsUser|LastRps:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string last-rps:decimal))
    (defun XE_RpsUser|PendingRewards:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string pending-rewards:decimal))
    (defun XE_RpsUser|BelowSettle:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string below-share:decimal last-epoch:integer))
    (defun XE_2|SettleMemberTier2:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))
    (defun XE_AddRewardLink:string (fvt-id:string reward-dptf-id:string segmentation:bool reward-kind:string multiplet-family-id:string below-dptf-id:string above-dptf-id:string))
    (defun XE_AddScoreEntity:string (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal))
    (defun XE_BookCollectUnclaimed:object{IgnisCollectorV4.OutputCumulator} (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string payout:decimal))
    (defun XE_FixUserFvtDeb:object{IgnisCollectorV4.OutputCumulator} (user-id:string fvt-id:string))
    (defun XE_FixUserFvtDebPenalizedIn:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string reward-dptf-id:string user-id:string members:[string] reward-rows:[string]))
    (defun XE_FixUserMemberDeb:object{IgnisCollectorV4.OutputCumulator} (user-id:string fvt-id:string score-entity-type:integer score-entity-id:string))
    (defun XE_FvtAddStream:object{IgnisCollectorV4.OutputCumulator} (op-key:string patron:string injector:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer))
    (defun XE_FvtInjectCore:object{IgnisCollectorV4.OutputCumulator} (op-key:string patron:string injector:string fvt-id:string reward-dptf-id:string amount:decimal))
    (defun XE_FvtSweepRecomputeWindow:integer (score-ids:[string] boost-class-id:string win-lo:integer win-hi:integer))
    (defun XE_IssueMultipletFamily:string (token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string))
    (defun XE_ReleaseStream:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string reward-dptf-id:string))
    (defun XE_RotateOwnership:string (fvt-id:string new-owner-konto:string))
    (defun XE_SetMosaic:string (fvt-id:string mosaic:bool))
    (defun XE_SetSplitMode:string (fvt-id:string split-mode:string))
    (defun XE_SyncFvtPresence:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string distinct-fvts:[string] direction:bool))
    (defun XE_ToggleRewardLink:string (fvt-id:string reward-dptf-id:string enabled:bool))
    (defun XE_ToggleScoreEntityLink:string (fvt-id:string score-entity-id:string enabled:bool))
    (defun XE_RecomputeMemberCounts:string (fvt-id:string))
    (defun UR_FVT-MC|Counts:object{AcquisitionSchemasV11.FVT|MemberCounts} (fvt-id:string))
    (defun URC_FvtEnabledMemberCount:integer (fvt-id:string))
    (defun URC_FvtMemberCountsCoherent:bool (fvt-id:string))
    (defun XE_LatchFarmTemplate:string (fvt-id:string score-entity-type:integer score-entity-id:string))
    (defun XE_ClearFarmTemplate:string (fvt-id:string))
    (defun XE_RegisterPending:string (fvt-id:string score-entity-id:string registrant:string score-entity-type:integer swpair:string ghost-weight:decimal))
    (defun XE_DropPending:string (fvt-id:string score-entity-id:string))
    (defun UCk_FarmPending:string (fvt-id:string score-entity-id:string))
    (defun UR_FVT-TPL|Template:object{AcquisitionSchemasV11.FVT|FarmTemplate} (fvt-id:string))
    (defun UR_FVT-TPL|ExemplarId:string (fvt-id:string))
    (defun URC_FvtIzLatched:bool (fvt-id:string))
    (defun UR_FVT-PND|Pending:object{AcquisitionSchemasV11.FVT|PendingMember} (fvt-id:string score-entity-id:string))
    (defun UR_FVT-PND|Registrant:string (fvt-id:string score-entity-id:string))
    (defun URC_FvtPendingExists:bool (fvt-id:string score-entity-id:string))
    (defun URH_FvtPendingIdsForFvt:[string] (fvt-id:string))
    (defun URC_ScoreEntityTemplateFields:object (score-entity-type:integer score-entity-id:string))
    (defun URC_FarmTemplateFields:object (fvt-id:string))
    (defun XE_TransferRewardDptfFromVault:object{IgnisCollectorV4.OutputCumulator} (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))
    (defun XE_AdmitDelegationMember:string (fvt-id:string triplet-id:string operator:string))
    (defun XE_BankScorePendingRewards:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string pool-id:string plan:object))
    (defun XE_BookStakeUnclaimedCounts:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}))
    (defun XE_CheckpointStakeRps:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}))
    (defun XE_FvtFixUserChunk:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string reward-dptf-id:string users:[string]))
    (defun XE_SetExternalOracle:string (on:bool))
    (defun XE_SetMemberCapture:string (fvt-id:string score-entity-id:string capture-units:decimal capture-weight:decimal oracle-ts:time))
    (defun XE_SetMemberDelegation:string (fvt-id:string score-entity-id:string delegation:bool))
    (defun XE_SetDsaVaultPins:string (fvt-id:string dsa-family-id:string dsa-unit-score:integer))
    (defun XE_SetOracleValidity:string (seconds:integer))
    (defun XE_SweepSyncTripletLaneWeights:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string fvt-id:string score-entity-id:string))
    (defun XE_FvtRewardAggregate:string (fvt-id:string row:object{AcquisitionSchemasV11.FVT|RewardAggregate}))
    (defun XE_RpsGlobal:string (fvt-id:string dptf-id:string row:object{AcquisitionSchemasV11.FVT|RPS|Global}))
    (defun XE_ScoreEntityLink:string (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV11.FVT|ScoreEntityLink}))
    (defun XE_RpsPreScore:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}))
    (defun XE_SyncFvtTotalDebMirrors:object{IgnisCollectorV4.OutputCumulator} (pre-member-debs:[object{AcquisitionSchemasV11.FVT|MemberPreDeb}]))
    (defun XE_SyncTripletLaneWeights:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string settle-plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}]))
    (defun UC_ComputeInjectGainedRps:decimal (reward-amount:decimal denominator:decimal))
    (defun UC_GasPrice:decimal (full-price:decimal trigger:bool))
    (defun UC_PerMilleRow:bool (row:[integer]))
    (defun UCk_ForcedFixCount:string (fvt-id:string dptf-id:string user-id:string))
    (defun UCk_MemberUserWeight:string (user-id:string fvt-id:string score-entity-id:string))
    (defun UCk_RpsGlobal:string (fvt-id:string dptf-id:string))
    (defun UCk_RpsMember:string (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UCk_RpsStream:string (fvt-id:string dptf-id:string position:integer))
    (defun UCk_RpsUser:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UCk_ScoreEntityLink:string (fvt-id:string score-entity-id:string))
    (defun UCk_UserPresence:string (fvt-id:string ouronet-account:string))
    (defun UEV_AddRewardLinkContext (fvt-id:string reward-dptf-id:string reward-kind:string multiplet-family-id:string))
    (defun UEV_QualitySplitContext (fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer]))
    (defun UEV_TrueFungibleStakeBeneficiaryAccount (beneficiary-id:string))
    (defun UEV_TrueFungibleStakeNotReserved (dptf-id:string))
    (defun UEV_TrueFungibleStakeOwnerAccount (owner-id:string))
    (defun UR_ExternalOracle:bool ())
    (defun UR_FVT-AF|FeePerMille:integer (fvt-id:string score-entity-id:string))
    (defun UR_FVT-AF|Operator:string (fvt-id:string score-entity-id:string))
    (defun UR_FVT-MF|Ats01Id:string (multiplet-family-id:string))
    (defun UR_FVT-MF|Ats12Id:string (multiplet-family-id:string))
    (defun UR_FVT-MF|MultipletFamilyId:string (multiplet-family-id:string))
    (defun UR_FVT-MF|Rank:integer (multiplet-family-id:string))
    (defun UR_FVT-MF|Token0Id:string (multiplet-family-id:string))
    (defun UR_FVT-MF|Token1Id:string (multiplet-family-id:string))
    (defun UR_FVT-MF|Token2Id:string (multiplet-family-id:string))
    (defun UR_FVT-MUW|ContribWeight:decimal (user-id:string fvt-id:string score-entity-id:string))
    (defun UR_FVT-MV|UnclaimedCount:integer (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-QS|BronzeSplit:[integer] (fvt-id:string dptf-id:string))
    (defun UR_FVT-QS|GoldSplit:[integer] (fvt-id:string dptf-id:string))
    (defun UR_FVT-QS|Mode:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-QS|SilverSplit:[integer] (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|CurrentRps:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|DptfId:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|FvtId:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|RoyaltyRewards:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|Segmentation:bool (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|StreamCount:integer (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|StreamLastRelease:time (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|StreamUnreleased:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|UnclaimedCount:integer (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|ZombieRewards:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RM|DptfId:string (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RM|FvtId:string (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RM|LastFarmRpsG:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RM|MemberDebRps:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RM|PendingMemberRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RM|ScoreEntityId:string (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|DptfId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|FvtId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|LastRps:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|PendingRewards:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|BelowLastEpochOf:integer (row:object))
    (defun UR_FVT-RU|BelowShareOf:decimal (row:object))
    (defun UR_FVT-RU|LastEpoch:integer (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|BelowShare:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|ScoreEntityId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|UserId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-SEL|CaptureUnits:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|CaptureWeight:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|Delegation:bool (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|FvtId:string (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|GhostTvlWeight:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|OracleTs:time (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|ScoreEntityId:string (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|Swpair:string (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|TotalLaneWeight:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT-UP|IsPresent:bool (fvt-id:string ouronet-account:string))
    (defun UR_FVT|EnabledRewardCount:integer (fvt-id:string))
    (defun UR_FVT|SplitMode:string (fvt-id:string))
    (defun UR_FVT|TotalBaseScore:decimal (fvt-id:string))
    (defun UR_FVT|TotalBoostedScore:decimal (fvt-id:string))
    (defun UR_FVT|TotalDebScore:decimal (fvt-id:string))
    (defun UR_FVT|TotalGhostTvlWeight:decimal (fvt-id:string))
    (defun UR_FVT|TotalNzsCount:integer (fvt-id:string))
    (defun UR_OracleValidity:integer ())
    (defconst CT_DEFAULT_MIN_INJECT:decimal 1.0
        "Per-lane injection floor used when the lane's owner has never set one. Read through \
        \ `with-default-read`, so it applies to every pre-existing lane with no migration.")
    (defconst STREAM_EPOCH:time (time "1970-01-01T00:00:00Z")
        "Default stream-last-release for a lane with no live stream (irrelevant while stream-count = 0).")
    (defun UDC_FVT|RPS|Global:object{AcquisitionSchemasV11.FVT|RPS|Global} (
            reward-enabled:bool
            current-rps:decimal
            available-rewards:decimal
            unclaimed-count:integer
            dormant-claim-count:integer
            zombie-rewards:decimal
            segmentation:bool
            reward-kind:string
            multiplet-family-id:string
            stream-count:integer
            stream-last-release:time
            stream-unreleased:decimal
            royalty-rewards:decimal
            min-inject-amount:decimal
            epoch:integer
            below-dptf-id:string
            above-dptf-id:string
            fvt-id:string
            dptf-id:string
        ))
    (defun UDC_FVT|ScoreEntityLink:object{AcquisitionSchemasV11.FVT|ScoreEntityLink} (
            score-entity-type:integer
            earning-user-count:integer
            enabled:bool
            swpair:string
            ghost-tvl-weight:decimal
            total-lane-weight:decimal
            delegation:bool
            capture-units:decimal
            capture-weight:decimal
            oracle-ts:time
            fvt-id:string
            score-entity-id:string
        ))
    (defun URC_BookStakeUnclaimedIgnis:decimal (distinct-fvts:[string]))
    (defun URC_CheckpointStakeRpsIgnis:decimal ())
    (defun URC_ComputeTripletLanes:object (user-id:string pool-id:string triplet-id:string))
    (defun URC_FvtUserStaleMemberCountIn:integer (fvt-id:string user-id:string members:[string]))
    (defun URC_LiveClaimable:decimal (user-id:string fvt-id:string pool-id:string score-entity-type:integer score-entity-id:string dptf-id:string))
    (defun URC_PoolEmployedScoresFvtStakeReady:bool (pool-id:string))
    (defun URC_ScoreEntityUserWeight:decimal (user-id:string fvt-id:string pool-id:string score-entity-type:integer score-entity-id:string))
    (defun URC_SettleStakePendingIgnis:decimal (settle-scores:[string] distinct-fvts:[string]))
    (defun URC_StakeScoreDeltaSum:decimal (pool-id:string))
    (defun URC_UserDominanceFigure:decimal (user-id:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string))
    (defun URCi_Inject:object{IgnisCollectorV4.OutputCumulator} (op-key:string fvt-id:string output:[string]))
    (defun URHC_BuildInjectScorePlans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}] (fvt-id:string))
    (defun UR_FVT-MV|DormantClaimCount:integer (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RG|DormantClaimCount:integer (fvt-id:string dptf-id:string))
    (defun UR_FVT|EnabledScoreEntities:[string] (fvt-id:string))
    (defun UR_FVT-RG|EnabledRewardLanes:[string] (fvt-id:string))
    (defun UR_FVT-RS|Stream:object{AcquisitionSchemasV11.FVT|RPS|Stream} (fvt-id:string dptf-id:string position:integer))
    (defun UR_FVT-SEL|EarningUserCount:integer (fvt-id:string score-entity-id:string))
    (defun UR_FVT|EarningLegCount:integer (fvt-id:string))
)
(module RPS GOV
    (implements OuronetPolicyV2)
    (implements AcquisitionRewardPerShareV18)
    (defconst GOV|MD_RPS                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|RPS_ADMIN)))
    (defcap GOV|RPS_ADMIN ()                            (enforce-guard GOV|MD_RPS))
    (defcap RPS|FEE>UNSTALED (fvt-id:string repaired:integer agencies:[string])
        @event
        true
    )
    (defcap GOV|REPAIR-LANE-POT (executor:string fvt-id:string reward-dptf-id:string available-rewards:decimal)
        @event
        (compose-capability (GOV|RPS_ADMIN))
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS))
            (ref-DALOS::CAP_EnforceAccountOwnership executor))
        (enforce (>= available-rewards 0.0)
            "A repaired pot cannot be negative -- that is the condition being repaired")
        (enforce (URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id)
            "No such reward lane")
        (compose-capability (SECURE))
    )
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|RPS|CALLER ()
        true
    )
    (defcap P|RPS|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|RPS|CALLER))
        (compose-capability (SECURE))
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        (with-default-read P|MT P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := mp}
            mp
        )
    )
    (defun P|UEV_IMC ()
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
            )
            (ref-U|G::UEV_Any (P|UR_IMP))
        )
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        (with-capability (GOV|RPS_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|RPS_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" :
                            (if (contains policy-guard mp)
                                mp
                                (ref-U|LST::UC_AppL mp policy-guard)
                            )
                        }
                    )
                )
            )
        )
    )
    (defun P|A_RemoveIMP (policy-guard:guard)
        (with-capability (GOV|RPS_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (!= policy-guard dg) "The module's own SECURE seed cannot be revoked")
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" : (ref-U|LST::UC_RemoveItem mp policy-guard)}
                    )
                )
            )
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        (with-capability (GOV|RPS_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (contains dg policy-guards) "The module's own SECURE seed must be present")
                (write P|MT P|I
                    {"m-policies" : (distinct policy-guards)}
                )
            )
        )
    )
    (defun P|A_Define ()
        (let
            (
                (ref-P|SCR:module{OuronetPolicyV2} AQP-SCORE)
                (ref-P|AQP:module{OuronetPolicyV2} AQP-POOL)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (ref-P|DPDC-T:module{OuronetPolicyV2} DPDC-T)
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|SWPLC:module{OuronetPolicyV2} SWPLC)
                (ref-P|ORBR:module{OuronetPolicyV2} OUROBOROS)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (ref-P|DOM:module{OuronetPolicyV2} AQP-DOM)
                (dg:guard (create-capability-guard (SECURE)))
                (mg:guard (create-capability-guard (P|RPS|CALLER)))
                (rg:guard (create-capability-guard (P|RPS|REMOTE-GOV)))
            )
            (ref-P|SCR::P|A_AddIMP dg)
            (ref-P|AQP::P|A_AddIMP dg)
            (ref-P|AQP::P|A_Add "FVT|RemoteAqpGov" rg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|DPDC-T::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|SWPLC::P|A_AddIMP mg)
            (ref-P|ORBR::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            (ref-P|DOM::P|A_AddIMP dg)
        )
    )
    (defconst CT_WEIGHT_UNMIRRORED:decimal -1.0
        "`FVT|T|RPS|LegWeight` has no row for this leg. NEGATIVE on purpose: a DEB weight is \
        \ non-negative by construction, so no real weight can ever collide with the sentinel, \
        \ and 0.0 could not have been used -- `stopped earning` and `never mirrored` are \
        \ different states and the classifier must not confuse them.")
    (defconst CT_FVT_RPS_PREC 48)
    (defconst STREAM_EPOCH:time (time "1970-01-01T00:00:00Z")
        "Default stream-last-release for a lane with no live stream (irrelevant while stream-count = 0).")
    (defconst CT_FORCED_FIX_RATE:decimal 10.0)
    (defconst CT_DEFAULT_MIN_INJECT:decimal 1.0
        "Per-lane injection floor used when the lane's owner has never set one. Read through \
        \ `with-default-read`, so it applies to every pre-existing lane with no migration.")
    (defconst CT_MAX_REWARD_LANES:integer 49
        "The ceiling on ENABLED reward lanes per FVT -- owner ruling 2026-12-21, 7 by 7. \
        \ IT COUNTS ENABLED LANES, NOT ROWS: Pact cannot delete a row, so a revoked lane \
        \ stays in FVT|T|RPS|Global as reward-enabled false forever, and an FVT may legally \
        \ hold more than 49 rows across its life while never exceeding 49 enabled. \
        \ IT EXISTS TO KEEP THE SHORT HALF CHEAP -- FVT|T|RPS|Lanes holds the enabled set \
        \ as ONE list on ONE row, and a row read cost grows with its bytes (~0.15/byte, \
        \ measured). At 49 ids that row is ~1,300 bytes, about 200 gas, against ~40,000 for \
        \ the scan it replaces; the crossover where a list stops winning is near TEN \
        \ THOUSAND elements, so 49 sits three orders of magnitude inside it. \
        \ A BOUND IN A COMMENT IS NOT A BOUND: NFT nonces were once held as an unbounded \
        \ list and at ~15,000 a single mint became impossible -- not from read cost but \
        \ from WRITE amplification, every mint re-serialising the whole list. That list \
        \ had no ceiling.")
    (defconst BAR                                       (CT_Bar))
    (defconst AQP|SC_NAME                               (CT_AqpScName))
    (defconst CT_REWARD_KIND_PLAIN                      "PLAIN")
    (defconst CT_REWARD_KIND_DOMINANCE_SPLIT            "DOMINANCE_SPLIT")
    (defconst CT_DOM_FARM_FLOOR:decimal                 10000.0)
    (defconst CT_DOM_NO_POINT:decimal                   -1.0)
    (defconst CT_SCORE_ENTITY_TRIPLET                   3)
    (defconst CT_MEMBERSHIP_MODE_BAR                    "BAR")
    (defconst CT_MEMBERSHIP_MODE_SCORE                  "SCORE")
    (defconst CT_MEMBERSHIP_MODE_STANDARD_TRIPLET       "STANDARD-TRIPLET")
    (defconst CT_MEMBERSHIP_MODE_TRUE_TRIPLET           "TRUE-TRIPLET")
    (defconst CT_REWARD_KIND_MULTIPLET_BASE             "MULTIPLET_BASE")
    (defconst CT_REWARD_MODE_HETEROGENEOUS              "HETEROGENEOUS")
    (defconst CT_REWARD_MODE_HOMOGENEOUS                "HOMOGENEOUS")
    (defconst CT_DSA_FLAT                               "F|FLAT")
    (defconst CT_SCORE_ENTITY_SCORE                     1)
    (defconst CT_SPLIT_MODE_STAKED                      "SPLIT|STAKED")
    (defconst CT_SPLIT_MODE_TVL                         "SPLIT|TVL")
    (defconst DSA_ORACLE_TTL 90000
        "Oracle validity window in seconds (25h = a daily oracle write + 1h overlap, so there is never a gap \
       \ between last-write-expired and next-write). At inject, a delegation member whose last oracle write is \
       \ older than this (now − oracle-ts > DSA_ORACLE_TTL) captures NOTHING (effective weight 0 ⇒ its whole \
       \ share routes to the royalty pool). Only consulted when the FVT's oracle-on flag is set.")
    (defconst FVT|DSA-ORACLE-KEY:string "GLOBAL")
    (defconst GAS|ADD-REWARD-LINK                   (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "add-reward-link")))
    (defconst GAS|ADD-SCORE-ENTITY                  (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "add-score-entity")))
    (defconst GAS|COLLECT                           (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "aqp-collect")))
    (defconst GAS|INJECT                            (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "aqp-inject")))
    (defconst GAS|ISSUE-MULTIPLET-FAMILY            (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-multiplet")))
    (defconst GAS|SET-COMMON-DENOMINATOR            (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|SET-MOSAIC                        (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|SET-QUALITY-SPLIT                 (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|SET-SPLIT-MODE                    (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|TOGGLE-REWARD-LINK                (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-link-toggle")))
    (defconst GAS|TOGGLE-SCORE-ENTITY-LINK          (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-link-toggle")))
    (defconst GAS|UNSTALE                           (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "unstale")))
    (defconst STREAM_MAX_LANES 49
        "Hard ceiling on concurrent streams per lane (7x7 grid). The per-account cap (URC_MaxStreamLanes, by \
       \ Elite tier of the FVT owner konto) is always <= this.")
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_AqpScName:string
        ()
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::GOV|AQP|SC_NAME)
        )
    )
    (defcap SECURE ()
        true
    )
    (defcap RPS|XE>WRITE ()
        (compose-capability (SECURE))
    )
    (defschema FVT|RPS|LegWeight
        weight:decimal)
    (deftable FVT|T|RPS|LegWeight:{FVT|RPS|LegWeight})
    (deftable FVT|T|RPS|Global:{AcquisitionSchemasV11.FVT|RPS|Global})
    (deftable FVT|T|RPS|Lanes:{AcquisitionSchemasV11.FVT|RPS|Lanes})
    (deftable FVT|T|ScoreEntities:{AcquisitionSchemasV11.FVT|ScoreEntities})
    (deftable FVT|T|RPS|Member:{AcquisitionSchemasV11.FVT|RPS|Member})
    (deftable FVT|T|RPS|User:{AcquisitionSchemasV11.FVT|RPS|User})
    (deftable FVT|T|RPS|Stream:{AcquisitionSchemasV11.FVT|RPS|Stream})
    (deftable FVT|T|MemberVault:{AcquisitionSchemasV11.FVT|MemberVault})
    (deftable FVT|T|MemberUserWeight:{AcquisitionSchemasV11.FVT|MemberUserWeight})
    (deftable FVT|T|ForcedFixCount:{AcquisitionSchemasV11.FVT|ForcedFixCount})
    (deftable FVT|T|RewardAggregate:{AcquisitionSchemasV11.FVT|RewardAggregate})
    (deftable FVT|T|ScoreEntityLink:{AcquisitionSchemasV11.FVT|ScoreEntityLink})
    (deftable FVT|T|MultipletFamily:{AcquisitionSchemasV11.FVT|MultipletFamily})
    (deftable FVT|T|UserPresence:{AcquisitionSchemasV11.FVT|UserPresence})
    (deftable FVT|T|AgencyFee:{AcquisitionSchemasV11.FVT|AgencyFee})
    (deftable FVT|T|QualitySplit:{AcquisitionSchemasV11.FVT|QualitySplit})
    (deftable FVT|T|DsaOracleConfig:{AcquisitionSchemasV11.FVT|DsaOracleConfig})
    (deftable FVT|T|MemberCounts:{AcquisitionSchemasV11.FVT|MemberCounts})
    (deftable FVT|T|FarmTemplate:{AcquisitionSchemasV11.FVT|FarmTemplate})
    (deftable FVT|T|PendingMember:{AcquisitionSchemasV11.FVT|PendingMember})
    (defcap FVT|XE>SWEEP-FIX (fvt-id:string)
        (compose-capability (SECURE))
    )
    (defcap FVT|XE>ADMIT-DELEGATION (fvt-id:string triplet-id:string operator:string)
        (let ((ref-SCR:module{AcquisitionScoresV17} AQP-SCORE))
            (enforce (ref-SCR::URC_ScoreEntityExists triplet-id) "Triplet must be issued in AQP-SCORE"))
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (anchor-id:string (ref-SCR::URC_ScoreEntityAnchorId triplet-id))
            )
            (enforce
                (fold (and) true
                    [(= (ref-SCR::UR_SCR|ScoreOwnerKonto anchor-id) operator)
                     (not (URC_FvtScoreEntityLinkRowExists fvt-id triplet-id))
                     (!= (ref-SCR::UR_SCR|ScoreAqpoolLink anchor-id) BAR)
                     (ref-SCR::URC_ScoreEntityFvtLinksAllBar triplet-id)])
                "Invalid delegation admission: operator ownership, existing link, silver aqpool, or fvt-links")
            (ref-DALOS::CAP_EnforceAccountOwnership operator)
            (compose-capability (SECURE))
        )
    )
    (defcap FVT|XE>DISPOSE-ROYALTY (fvt-id:string reward-dptf-id:string)
        (enforce (> (UR_FVT-RG|RoyaltyRewards fvt-id reward-dptf-id) 0.0) "No royalty to dispose")
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|RPS|REMOTE-GOV))
    )
    (defun UDC_FVT|ScoreEntityLink:object{AcquisitionSchemasV11.FVT|ScoreEntityLink}
        (
            score-entity-type:integer
            earning-user-count:integer
            enabled:bool
            swpair:string
            ghost-tvl-weight:decimal
            total-lane-weight:decimal
            delegation:bool
            capture-units:decimal
            capture-weight:decimal
            oracle-ts:time
            fvt-id:string
            score-entity-id:string
        )
        {"score-entity-type"        : score-entity-type
        ,"earning-user-count"       : earning-user-count
        ,"enabled"                  : enabled
        ,"swpair"                   : swpair
        ,"ghost-tvl-weight"         : ghost-tvl-weight
        ,"total-lane-weight"        : total-lane-weight
        ,"delegation"               : delegation
        ,"capture-units"            : capture-units
        ,"capture-weight"           : capture-weight
        ,"oracle-ts"                : oracle-ts
        ,"fvt-id"                   : fvt-id
        ,"score-entity-id"          : score-entity-id}
    )
    (defun UDC_FVT|RPS|Global:object{AcquisitionSchemasV11.FVT|RPS|Global}
        (
            reward-enabled:bool
            current-rps:decimal
            available-rewards:decimal
            unclaimed-count:integer
            dormant-claim-count:integer
            zombie-rewards:decimal
            segmentation:bool
            reward-kind:string
            multiplet-family-id:string
            stream-count:integer
            stream-last-release:time
            stream-unreleased:decimal
            royalty-rewards:decimal
            min-inject-amount:decimal
            epoch:integer
            below-dptf-id:string
            above-dptf-id:string
            fvt-id:string
            dptf-id:string
        )
        {"reward-enabled"       : reward-enabled
        ,"current-rps"          : current-rps
        ,"available-rewards"    : available-rewards
        ,"unclaimed-count"      : unclaimed-count
        ,"dormant-claim-count"  : dormant-claim-count
        ,"zombie-rewards"       : zombie-rewards
        ,"segmentation"         : segmentation
        ,"reward-kind"          : reward-kind
        ,"multiplet-family-id"    : multiplet-family-id
        ,"stream-count"         : stream-count
        ,"stream-last-release"  : stream-last-release
        ,"stream-unreleased"    : stream-unreleased
        ,"royalty-rewards"      : royalty-rewards
        ,"min-inject-amount"    : min-inject-amount
        ,"epoch"                : epoch
        ,"below-dptf-id"        : below-dptf-id
        ,"above-dptf-id"        : above-dptf-id
        ,"fvt-id"               : fvt-id
        ,"dptf-id"              : dptf-id}
    )
    (defun UDC_FVT|RPS|Stream:object{AcquisitionSchemasV11.FVT|RPS|Stream}
        (
            rate:decimal
            finish:time
            amount:decimal
            released:decimal
            fvt-id:string
            dptf-id:string
            position:integer
        )
        {"rate"             : rate
        ,"finish"           : finish
        ,"amount"           : amount
        ,"released"         : released
        ,"fvt-id"           : fvt-id
        ,"dptf-id"          : dptf-id
        ,"position"         : position}
    )
    (defun UDC_FVT|MultipletFamily:object{AcquisitionSchemasV11.FVT|MultipletFamily}
        (
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
            rank:integer
            active:bool
            multiplet-family-id:string
        )
        {"token-0-id"           : token-0-id
        ,"token-1-id"           : token-1-id
        ,"token-2-id"           : token-2-id
        ,"ats-0-1-id"           : ats-0-1-id
        ,"ats-1-2-id"           : ats-1-2-id
        ,"rank"                 : rank
        ,"active"               : active
        ,"multiplet-family-id"  : multiplet-family-id}
    )
    (defun UDC_FVT|RPS|Member:object{AcquisitionSchemasV11.FVT|RPS|Member}
        (
            last-farm-rps-g:decimal
            member-deb-rps:decimal
            pending-member-rewards:decimal
            fvt-id:string
            score-entity-id:string
            dptf-id:string
        )
        {"last-farm-rps-g"          : last-farm-rps-g
        ,"member-deb-rps"           : member-deb-rps
        ,"pending-member-rewards"   : pending-member-rewards
        ,"fvt-id"                   : fvt-id
        ,"score-entity-id"          : score-entity-id
        ,"dptf-id"                  : dptf-id}
    )
    (defun UDC_FVT|RPS|User:object{AcquisitionSchemasV11.FVT|RPS|User}
        (
            last-rps:decimal
            pending-rewards:decimal
            last-epoch:integer
            below-share:decimal
            user-id:string
            fvt-id:string
            score-entity-id:string
            dptf-id:string
        )
        {"last-rps"         : last-rps
        ,"pending-rewards"  : pending-rewards
        ,"last-epoch"       : last-epoch
        ,"below-share"      : below-share
        ,"user-id"          : user-id
        ,"fvt-id"           : fvt-id
        ,"score-entity-id"  : score-entity-id
        ,"dptf-id"          : dptf-id}
    )
    (defun UDC_FVT|SettleFvtRewards:object{AcquisitionSchemasV11.FVT|SettleFvtRewards}
        (fvt-id:string reward-dptf-ids:[string])
        {"fvt-id"           : fvt-id
        ,"reward-dptf-ids"  : reward-dptf-ids}
    )
    (defun UDC_FVT|SettleScorePlan:object{AcquisitionSchemasV11.FVT|SettleScorePlan}
        (score-entity-type:integer score-entity-id:string fvt-id:string reward-dptf-ids:[string])
        {"score-entity-type" : score-entity-type
        ,"score-entity-id"   : score-entity-id
        ,"fvt-id"            : fvt-id
        ,"reward-dptf-ids"   : reward-dptf-ids}
    )
    (defun UDC_FVT|ScorePreNzFlag:object{AcquisitionSchemasV11.FVT|ScorePreNzFlag}
        (score-id:string was-nz:bool)
        {"score-id" : score-id
        ,"was-nz"   : was-nz}
    )
    (defun UDC_FVT|StakeSettleBundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}
        (
            settle-scores:[string]
            distinct-fvts:[string]
            settle-plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}]
            pre-nz-flags:[object{AcquisitionSchemasV11.FVT|ScorePreNzFlag}]
            pre-member-debs:[object{AcquisitionSchemasV11.FVT|MemberPreDeb}]
        )
        {"settle-scores"    : settle-scores
        ,"distinct-fvts"    : distinct-fvts
        ,"settle-plans"     : settle-plans
        ,"pre-nz-flags"     : pre-nz-flags
        ,"pre-member-debs"  : pre-member-debs}
    )
    (defun UCk_ScoreEntityLink:string (fvt-id:string score-entity-id:string)
        (concat [fvt-id BAR score-entity-id])
    )
    (defun UCk_FarmPending:string (fvt-id:string score-entity-id:string)
        (concat [fvt-id BAR score-entity-id])
    )
    (defconst CT_DSA_FEE_MIN:integer                    1)
    (defconst CT_DSA_FEE_MAX:integer                    500)
    (defconst CT_DSA_FEE_FLOOR_BASE:integer             50)
    (defun UC_AgencyEliteIndex:integer (major:integer minor:integer)
        (let
            (
                (ma:integer (if (< major 0) 0 (if (> major 7) 7 major)))
                (mi:integer (if (< minor 1) 1 (if (> minor 7) 7 minor)))
            )
            (if (= ma 0) 0 (+ (* (- ma 1) 7) mi))
        )
    )
    (defun UC_AgencyFeeLegalValue:integer (major:integer minor:integer fee-per-mille:integer)
        (let
            (
                (f:integer
                    (let ((b:integer (- CT_DSA_FEE_FLOOR_BASE (UC_AgencyEliteIndex major minor))))
                        (if (< b CT_DSA_FEE_MIN) CT_DSA_FEE_MIN b)))
            )
            (if (< fee-per-mille f) f
                (if (> fee-per-mille CT_DSA_FEE_MAX) CT_DSA_FEE_MAX fee-per-mille))
        )
    )
    (defun UCk_RpsGlobal:string (fvt-id:string dptf-id:string)
        (concat [fvt-id BAR dptf-id])
    )
    (defun UCk_RpsMember:string (fvt-id:string score-entity-id:string dptf-id:string)
        (concat [fvt-id BAR score-entity-id BAR dptf-id])
    )
    (defun UCk_RpsUser:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        (concat [user-id BAR fvt-id BAR score-entity-id BAR dptf-id])
    )
    (defun UCk_MemberUserWeight:string (user-id:string fvt-id:string score-entity-id:string)
        (concat [user-id BAR fvt-id BAR score-entity-id])
    )
    (defun UCk_UserPresence:string (fvt-id:string ouronet-account:string)
        (concat [fvt-id BAR ouronet-account])
    )
    (defun UCk_ForcedFixCount:string (fvt-id:string dptf-id:string user-id:string)
        (concat [fvt-id BAR dptf-id BAR user-id])
    )
    (defun UCk_MultipletFamily:string (token-0-id:string token-1-id:string token-2-id:string)
        (concat ["F" BAR token-0-id BAR token-1-id BAR token-2-id])
    )
    (defun UCk_RpsStream:string (fvt-id:string dptf-id:string position:integer)
        (concat [fvt-id BAR dptf-id BAR (int-to-str 10 position)])
    )
    (defun UC_CapToPot:decimal (amount:decimal pot:decimal)
        (if (<= pot 0.0)
            0.0
            (if (> amount pot) pot amount)
        )
    )
    (defun UC_ComputeInjectGainedRps:decimal (reward-amount:decimal denominator:decimal)
        (if (<= denominator 0.0)
            0.0
            (floor (/ reward-amount denominator) CT_FVT_RPS_PREC)
        )
    )
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )
    (defun UC_PerMilleRow:bool (row:[integer])
        (and
            (= (length row) 3)
            (and
                (fold (and) true (map (lambda (x:integer) (>= x 0)) row))
                (= (fold (+) 0 row) 1000)
            )
        )
    )
    (defun UC_GasPrice:decimal (full-price:decimal trigger:bool)
        (if trigger 0.0 full-price)
    )
    (defun UR_FVT-MV|AvailableRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        (with-default-read FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id)
            {"available-rewards": 0.0} {"available-rewards" := ar} ar)
    )
    (defun UR_FVT-MV|UnclaimedCount:integer (fvt-id:string score-entity-id:string dptf-id:string)
        (with-default-read FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id)
            {"unclaimed-count": 0} {"unclaimed-count" := uc} uc)
    )
    (defun UR_FVT-MV|DormantClaimCount:integer (fvt-id:string score-entity-id:string dptf-id:string)
        (let
            (
                (row:object (try {} (read FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id))))
            )
            (if (contains "dormant-claim-count" row)
                (at "dormant-claim-count" row)
                0)
        )
    )
    (defun UR_FVT-UP|IsPresent:bool (fvt-id:string ouronet-account:string)
        (with-default-read FVT|T|UserPresence (UCk_UserPresence fvt-id ouronet-account)
            {"is-present": false} {"is-present" := p} p)
    )
    (defun UR_FVT-FFC|Count:integer (fvt-id:string dptf-id:string user-id:string)
        (with-default-read FVT|T|ForcedFixCount (UCk_ForcedFixCount fvt-id dptf-id user-id)
            {"count": 0} {"count" := c} c)
    )
    (defun UR_FVT|FvtClass:integer (fvt-id:string)
        (at "fvt-class" (read FVT|T|RewardAggregate fvt-id ["fvt-class"]))
    )
    (defun UR_FVT|OwnerKonto:string (fvt-id:string)
        (at "owner-konto" (read FVT|T|RewardAggregate fvt-id ["owner-konto"]))
    )
    (defun UR_FVT|TotalGhostTvlWeight:decimal (fvt-id:string)
        (at "total-ghost-tvl-weight" (read FVT|T|RewardAggregate fvt-id ["total-ghost-tvl-weight"]))
    )
    (defun UR_FVT|TotalBaseScore:decimal (fvt-id:string)
        (at "total-base-score" (read FVT|T|RewardAggregate fvt-id ["total-base-score"]))
    )
    (defun UR_FVT|TotalBoostedScore:decimal (fvt-id:string)
        (at "total-boosted-score" (read FVT|T|RewardAggregate fvt-id ["total-boosted-score"]))
    )
    (defun UR_FVT|TotalDebScore:decimal (fvt-id:string)
        (at "total-deb-score" (read FVT|T|RewardAggregate fvt-id ["total-deb-score"]))
    )
    (defun UR_FVT|TotalNzsCount:integer (fvt-id:string)
        (at "total-nzs-count" (read FVT|T|RewardAggregate fvt-id ["total-nzs-count"]))
    )
    (defun UR_FVT|EarningLegCount:integer (fvt-id:string)
        (let
            (
                (row:object (try {} (read FVT|T|RewardAggregate fvt-id)))
            )
            (if (contains "earning-leg-count" row)
                (at "earning-leg-count" row)
                0)
        )
    )
    (defun UR_FVT|EnabledRewardCount:integer (fvt-id:string)
        (at "enabled-reward-count" (read FVT|T|RewardAggregate fvt-id ["enabled-reward-count"]))
    )
    (defun UR_FVT|MemberLinkCount:integer (fvt-id:string)
        (at "member-link-count" (read FVT|T|RewardAggregate fvt-id ["member-link-count"]))
    )
    (defun UR_FVT|Mosaic:bool (fvt-id:string)
        (at "mosaic" (read FVT|T|RewardAggregate fvt-id ["mosaic"]))
    )
    (defun UR_FVT|DsaFamilyId:string (fvt-id:string)
        (let
            (
                (row:object (try {} (read FVT|T|RewardAggregate fvt-id)))
            )
            (if (contains "dsa-family-id" row)
                (at "dsa-family-id" row)
                BAR)
        )
    )
    (defun UR_FVT|DsaUnitScore:integer (fvt-id:string)
        (let
            (
                (row:object (try {} (read FVT|T|RewardAggregate fvt-id)))
            )
            (if (contains "dsa-unit-score" row)
                (at "dsa-unit-score" row)
                0)
        )
    )
    (defun URC_DelegationQuintessence:decimal (score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (fold (+) 0.0
                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreTotalBaseScore sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )
    (defun UR_FVT|MembershipMode:string (fvt-id:string)
        (at "membership-mode" (read FVT|T|RewardAggregate fvt-id ["membership-mode"]))
    )
    (defun UR_FVT|SplitMode:string (fvt-id:string)
        (at "split-mode" (read FVT|T|RewardAggregate fvt-id ["split-mode"]))
    )
    (defun UR_FVT-SEL|ScoreEntityLink:object{AcquisitionSchemasV11.FVT|ScoreEntityLink} (fvt-id:string score-entity-id:string)
        (let
            (
                (row:object (try {} (read FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id))))
            )
            (if (contains "score-entity-id" row)
                (UDC_FVT|ScoreEntityLink
                    (at "score-entity-type" row)
                    (if (contains "earning-user-count" row) (at "earning-user-count" row) 0)
                    (at "enabled" row)
                    (at "swpair" row)
                    (at "ghost-tvl-weight" row)
                    (at "total-lane-weight" row)
                    (at "delegation" row)
                    (at "capture-units" row)
                    (at "capture-weight" row)
                    (at "oracle-ts" row)
                    (at "fvt-id" row)
                    (at "score-entity-id" row))
                (UDC_FVT|ScoreEntityLink CT_SCORE_ENTITY_SCORE 0 false BAR 0.0 0.0 false 0.0 0.0 STREAM_EPOCH fvt-id score-entity-id))
        )
    )
    (defun UR_FVT-SEL|Enabled:bool (fvt-id:string score-entity-id:string)
        (at "enabled" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )
    (defun UR_FVT-SEL|ScoreEntityType:integer (fvt-id:string score-entity-id:string)
        (at "score-entity-type" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )
    (defun UR_FVT-SEL|EarningUserCount:integer (fvt-id:string score-entity-id:string)
        (let
            (
                (row:object (try {} (read FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id))))
            )
            (if (contains "earning-user-count" row)
                (at "earning-user-count" row)
                0)
        )
    )
    (defun UR_FVT-SEL|Swpair:string (fvt-id:string score-entity-id:string)
        (at "swpair" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )
    (defun UR_FVT-SEL|GhostTvlWeight:decimal (fvt-id:string score-entity-id:string)
        (at "ghost-tvl-weight" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )
    (defun UR_FVT-SEL|TotalLaneWeight:decimal (fvt-id:string score-entity-id:string)
        (at "total-lane-weight" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )
    (defun UR_FVT-SEL|Delegation:bool (fvt-id:string score-entity-id:string)
        (at "delegation" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )
    (defun UR_FVT-SEL|CaptureUnits:decimal (fvt-id:string score-entity-id:string)
        (at "capture-units" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )
    (defun UR_FVT-SEL|CaptureWeight:decimal (fvt-id:string score-entity-id:string)
        (at "capture-weight" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )
    (defun UR_FVT-SEL|OracleTs:time (fvt-id:string score-entity-id:string)
        (at "oracle-ts" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )
    (defun UR_FVT-MUW|ContribWeight:decimal (user-id:string fvt-id:string score-entity-id:string)
        (with-default-read FVT|T|MemberUserWeight (UCk_MemberUserWeight user-id fvt-id score-entity-id)
            {"contrib-weight"          : 0.0}
            {"contrib-weight"          := cw}
            cw
        )
    )
    (defun UR_FVT-SEL|FvtId:string (fvt-id:string score-entity-id:string)
        (at "fvt-id" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )
    (defun UR_FVT-SEL|ScoreEntityId:string (fvt-id:string score-entity-id:string)
        (at "score-entity-id" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )
    (defun UR_FVT-RG|RpsGlobal:object{AcquisitionSchemasV11.FVT|RPS|Global} (fvt-id:string dptf-id:string)
        (let
            (
                (row:object (try {} (read FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id))))
            )
            (if (contains "dptf-id" row)
                (UDC_FVT|RPS|Global
                    (at "reward-enabled" row)
                    (at "current-rps" row)
                    (at "available-rewards" row)
                    (at "unclaimed-count" row)
                    (if (contains "dormant-claim-count" row) (at "dormant-claim-count" row) 0)
                    (at "zombie-rewards" row)
                    (at "segmentation" row)
                    (at "reward-kind" row)
                    (at "multiplet-family-id" row)
                    (at "stream-count" row)
                    (at "stream-last-release" row)
                    (at "stream-unreleased" row)
                    (at "royalty-rewards" row)
                    (at "min-inject-amount" row)
                    (if (contains "epoch" row) (at "epoch" row) 0)
                    (if (contains "below-dptf-id" row) (at "below-dptf-id" row) BAR)
                    (if (contains "above-dptf-id" row) (at "above-dptf-id" row) BAR)
                    (at "fvt-id" row)
                    (at "dptf-id" row))
                (UDC_FVT|RPS|Global false 0.0 0.0 0 0 0.0 false CT_REWARD_KIND_PLAIN BAR 0 STREAM_EPOCH 0.0 0.0 CT_DEFAULT_MIN_INJECT 0 BAR BAR fvt-id dptf-id))
        )
    )
    (defun UR_FVT-RG|BelowDptfId:string (fvt-id:string dptf-id:string)
        (let ((row:object (UR_FVT-RG|RpsGlobal fvt-id dptf-id)))
            (if (contains "below-dptf-id" row) (at "below-dptf-id" row) BAR))
    )
    (defun UR_FVT-RG|AboveDptfId:string (fvt-id:string dptf-id:string)
        (let ((row:object (UR_FVT-RG|RpsGlobal fvt-id dptf-id)))
            (if (contains "above-dptf-id" row) (at "above-dptf-id" row) BAR))
    )
    (defun UR_FVT-RG|Epoch:integer (fvt-id:string dptf-id:string)
        (let ((row:object (UR_FVT-RG|RpsGlobal fvt-id dptf-id)))
            (if (contains "epoch" row) (at "epoch" row) 0))
    )
    (defun UR_FVT-RG|RewardEnabled:bool (fvt-id:string dptf-id:string)
        (at "reward-enabled" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|CurrentRps:decimal (fvt-id:string dptf-id:string)
        (at "current-rps" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|MinInjectAmount:decimal (fvt-id:string dptf-id:string)
        (at "min-inject-amount" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|AvailableRewards:decimal (fvt-id:string dptf-id:string)
        (at "available-rewards" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|UnclaimedCount:integer (fvt-id:string dptf-id:string)
        (at "unclaimed-count" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|DormantClaimCount:integer (fvt-id:string dptf-id:string)
        (let
            (
                (row:object (try {} (read FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id))))
            )
            (if (contains "dormant-claim-count" row)
                (at "dormant-claim-count" row)
                0)
        )
    )
    (defun UR_FVT-RG|ZombieRewards:decimal (fvt-id:string dptf-id:string)
        (at "zombie-rewards" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|Segmentation:bool (fvt-id:string dptf-id:string)
        (at "segmentation" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|FvtId:string (fvt-id:string dptf-id:string)
        (at "fvt-id" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|DptfId:string (fvt-id:string dptf-id:string)
        (at "dptf-id" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|RewardKind:string (fvt-id:string dptf-id:string)
        (at "reward-kind" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|MultipletFamilyId:string (fvt-id:string dptf-id:string)
        (at "multiplet-family-id" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|StreamCount:integer (fvt-id:string dptf-id:string)
        (at "stream-count" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|StreamLastRelease:time (fvt-id:string dptf-id:string)
        (at "stream-last-release" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|StreamUnreleased:decimal (fvt-id:string dptf-id:string)
        (at "stream-unreleased" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT-RG|RoyaltyRewards:decimal (fvt-id:string dptf-id:string)
        (at "royalty-rewards" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )
    (defun UR_FVT|EnabledScoreEntities:[string] (fvt-id:string)
        (with-default-read FVT|T|ScoreEntities fvt-id
            {"entities" : []}
            {"entities" := es}
            es
        )
    )
    (defun UR_FVT-RG|EnabledRewardLanes:[string] (fvt-id:string)
        (with-default-read FVT|T|RPS|Lanes fvt-id
            {"lanes" : []}
            {"lanes" := lanes}
            lanes
        )
    )
    (defun UR_FVT-RS|Stream:object{AcquisitionSchemasV11.FVT|RPS|Stream} (fvt-id:string dptf-id:string position:integer)
        (read FVT|T|RPS|Stream (UCk_RpsStream fvt-id dptf-id position))
    )
    (defun UR_FVT-MF|MultipletFamily:object{AcquisitionSchemasV11.FVT|MultipletFamily} (multiplet-family-id:string)
        (read FVT|T|MultipletFamily multiplet-family-id)
    )
    (defun UR_FVT-MF|Token0Id:string (multiplet-family-id:string)
        (at "token-0-id" (read FVT|T|MultipletFamily multiplet-family-id ["token-0-id"]))
    )
    (defun UR_FVT-MF|Token1Id:string (multiplet-family-id:string)
        (at "token-1-id" (read FVT|T|MultipletFamily multiplet-family-id ["token-1-id"]))
    )
    (defun UR_FVT-MF|Token2Id:string (multiplet-family-id:string)
        (at "token-2-id" (read FVT|T|MultipletFamily multiplet-family-id ["token-2-id"]))
    )
    (defun UR_FVT-MF|Ats01Id:string (multiplet-family-id:string)
        (at "ats-0-1-id" (read FVT|T|MultipletFamily multiplet-family-id ["ats-0-1-id"]))
    )
    (defun UR_FVT-MF|Ats12Id:string (multiplet-family-id:string)
        (at "ats-1-2-id" (read FVT|T|MultipletFamily multiplet-family-id ["ats-1-2-id"]))
    )
    (defun UR_FVT-MF|Rank:integer (multiplet-family-id:string)
        (at "rank" (read FVT|T|MultipletFamily multiplet-family-id ["rank"]))
    )
    (defun UR_FVT-MF|Active:bool (multiplet-family-id:string)
        (at "active" (read FVT|T|MultipletFamily multiplet-family-id ["active"]))
    )
    (defun UR_FVT-MF|MultipletFamilyId:string (multiplet-family-id:string)
        (at "multiplet-family-id" (read FVT|T|MultipletFamily multiplet-family-id ["multiplet-family-id"]))
    )
    (defun UR_FVT-RM|RpsMember:object{AcquisitionSchemasV11.FVT|RPS|Member} (fvt-id:string score-entity-id:string dptf-id:string)
        (with-default-read FVT|T|RPS|Member (UCk_RpsMember fvt-id score-entity-id dptf-id)
            (UDC_FVT|RPS|Member 0.0 0.0 0.0 fvt-id score-entity-id dptf-id)
            {"last-farm-rps-g"          := g
            ,"member-deb-rps"          := l
            ,"pending-member-rewards"  := ptr
            ,"fvt-id"                   := fid
            ,"score-entity-id"                 := sid
            ,"dptf-id"                  := did}
            (UDC_FVT|RPS|Member g l ptr fid sid did)
        )
    )
    (defun UR_FVT-RM|LastFarmRpsG:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        (at "last-farm-rps-g" (UR_FVT-RM|RpsMember fvt-id score-entity-id dptf-id))
    )
    (defun UR_FVT-RM|MemberDebRps:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        (at "member-deb-rps" (UR_FVT-RM|RpsMember fvt-id score-entity-id dptf-id))
    )
    (defun UR_FVT-RM|PendingMemberRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        (at "pending-member-rewards" (UR_FVT-RM|RpsMember fvt-id score-entity-id dptf-id))
    )
    (defun UR_FVT-RM|FvtId:string (fvt-id:string score-entity-id:string dptf-id:string)
        (at "fvt-id" (UR_FVT-RM|RpsMember fvt-id score-entity-id dptf-id))
    )
    (defun UR_FVT-RM|ScoreEntityId:string (fvt-id:string score-entity-id:string dptf-id:string)
        (at "score-entity-id" (UR_FVT-RM|RpsMember fvt-id score-entity-id dptf-id))
    )
    (defun UR_FVT-RM|DptfId:string (fvt-id:string score-entity-id:string dptf-id:string)
        (at "dptf-id" (UR_FVT-RM|RpsMember fvt-id score-entity-id dptf-id))
    )
    (defun UR_FVT-RU|RpsUser:object{AcquisitionSchemasV11.FVT|RPS|User}
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        (with-default-read FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id)
            (UDC_FVT|RPS|User 0.0 0.0 0 0.0 user-id fvt-id score-entity-id dptf-id)
            {"last-rps"         := lr
            ,"pending-rewards"  := pr
            ,"user-id"          := uid
            ,"fvt-id"           := fid
            ,"score-entity-id"         := sid
            ,"dptf-id"          := did}
            (let
                (
                    (raw-row:object
                        (try {} (read FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id))))
                )
                (UDC_FVT|RPS|User lr pr
                    (UR_FVT-RU|BelowLastEpochOf raw-row) (UR_FVT-RU|BelowShareOf raw-row)
                    uid fid sid did))
        )
    )
    (defun UR_FVT-RU|BelowLastEpochOf:integer (row:object)
        (if (contains "last-epoch" row) (at "last-epoch" row) 0)
    )
    (defun UR_FVT-RU|BelowShareOf:decimal (row:object)
        (if (contains "below-share" row) (at "below-share" row) 0.0)
    )
    (defun UR_FVT-RU|LastEpoch:integer (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        (UR_FVT-RU|BelowLastEpochOf (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )
    (defun UR_FVT-RU|BelowShare:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        (UR_FVT-RU|BelowShareOf (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )
    (defun UR_FVT-RU|LastRps:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        (at "last-rps" (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )
    (defun UR_FVT-RU|PendingRewards:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        (at "pending-rewards" (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )
    (defun UR_FVT-RU|UserId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        (at "user-id" (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )
    (defun UR_FVT-RU|FvtId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        (at "fvt-id" (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )
    (defun UR_FVT-RU|ScoreEntityId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        (at "score-entity-id" (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )
    (defun UR_FVT-RU|DptfId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        (at "dptf-id" (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )
    (defun URC_FvtHasScoreEntityLinks:bool (fvt-id:string)
        (> (UR_FVT|MemberLinkCount fvt-id) 0)
    )
    (defun URC_FvtScoreEntityLinkRowExists:bool (fvt-id:string score-entity-id:string)
        (let
            (
                (trial (try false (read FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id))))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun URC_FvtRpsGlobalRowExists:bool (fvt-id:string dptf-id:string)
        (let
            (
                (trial (try false (read FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id))))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun URC_InjectDenominator:decimal (fvt-id:string)
        (if (= (UR_FVT|FvtClass fvt-id) 0)
            (UR_FVT|TotalGhostTvlWeight fvt-id)
            (UR_FVT|TotalDebScore fvt-id)
        )
    )
    (defun URC_InjectDenominatorFresh:decimal (fvt-id:string)
        (if (= (UR_FVT|FvtClass fvt-id) 0)
            (URC_FarmInjectDenominatorFresh fvt-id)
            (fold (+) 0.0
                (map
                    (lambda (m:string)
                        (URC_ScoreEntityMemberDebWeight (UR_FVT-SEL|ScoreEntityType fvt-id m) m))
                    (UR_FVT|EnabledScoreEntities fvt-id)))
        )
    )
    (defun URC_FarmInjectDenominatorFresh:decimal (fvt-id:string)
        (let
            (
                (member-ids:[string] (UR_FVT|EnabledScoreEntities fvt-id))
            )
            (fold (+) 0.0
                (map
                    (lambda (score-entity-id:string)
                        (URC_MemberFarmWeight fvt-id
                            (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)
                            score-entity-id))
                    member-ids
                )
            )
        )
    )
    (defun URC_MaxStreamLanes:integer (account:string)
        (let*
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (tier-acct:string
                    (if (ref-DALOS::UR_AccountType account)
                        (ref-DALOS::UR_AccountSovereign account)
                        account))
                (major:integer (ref-DALOS::UR_Elite-Tier-Major tier-acct))
                (minor:integer (ref-DALOS::UR_Elite-Tier-Minor tier-acct))
                (slots:integer (+ (* (- major 1) 7) minor))
            )
            (if (< slots 1) 1 slots)
        )
    )
    (defun URC_MemberStakedStoaValue:decimal
        (score-entity-type:integer score-entity-id:string swpair:string)
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (staked-amount:decimal
                    (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                        (+
                            (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id))
                            (+
                                (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                                (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id))
                            )
                        )
                        (ref-SCR::UR_SCR|ScoreTotalBaseScore score-entity-id)
                    )
                )
                (lp-supply:decimal (ref-SWP::URC_LpCapacity swpair))
                (per-lp:decimal
                    (if (<= lp-supply 0.0)
                        0.0
                        (/ (ref-SWP::UR_StoaValue swpair) lp-supply)
                    )
                )
            )
            (floor (* staked-amount per-lp) CT_FVT_RPS_PREC)
        )
    )
    (defun URC_UserDominanceFigure:decimal
        (user-id:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string)
        (let
            (
                (ref-DOM:module{AcquisitionDominanceV4} AQP-DOM)
            )
            (if (!= (UR_FVT|FvtClass fvt-id) 0)
                (ref-DOM::URC_ScoreEntityUserBoostedWeight user-id pool-id
                    score-entity-type score-entity-id)
                (let
                    (
                        (m-base:decimal
                            (ref-DOM::URC_SumMemberBaseScores
                                [score-entity-id] [score-entity-type]))
                    )
                    (if (<= m-base 0.0)
                        0.0
                        (floor
                            (* (ref-DOM::URC_ScoreEntityUserBaseWeight user-id pool-id
                                   score-entity-type score-entity-id)
                               (/ (URC_MemberFarmWeight fvt-id score-entity-type score-entity-id)
                                  m-base))
                            CT_FVT_RPS_PREC))
                )
            )
        )
    )
    (defun UR_ExternalOracle:bool ()
        (with-default-read FVT|T|DsaOracleConfig FVT|DSA-ORACLE-KEY
            {"external-oracle" : true} {"external-oracle" := x} x)
    )
    (defun UR_OracleValidity:integer ()
        (with-default-read FVT|T|DsaOracleConfig FVT|DSA-ORACLE-KEY
            {"oracle-validity" : DSA_ORACLE_TTL} {"oracle-validity" := v} v)
    )
    (defun UR_FVT-MC|Counts:object{AcquisitionSchemasV11.FVT|MemberCounts} (fvt-id:string)
        (with-default-read FVT|T|MemberCounts fvt-id
            { "enabled-count" : 0, "disabled-count" : 0, "fvt-id" : fvt-id }
            { "enabled-count" := e, "disabled-count" := d, "fvt-id" := f }
            { "enabled-count" : e, "disabled-count" : d, "fvt-id" : f })
    )
    (defun URC_FvtEnabledMemberCount:integer (fvt-id:string)
        (at "enabled-count" (UR_FVT-MC|Counts fvt-id))
    )
    (defun URC_FvtMemberCountsCoherent:bool (fvt-id:string)
        (let
            (
                (c:object{AcquisitionSchemasV11.FVT|MemberCounts} (UR_FVT-MC|Counts fvt-id))
            )
            (= (+ (at "enabled-count" c) (at "disabled-count" c))
               (UR_FVT|MemberLinkCount fvt-id))
        )
    )
    (defun UR_FVT-TPL|Template:object{AcquisitionSchemasV11.FVT|FarmTemplate} (fvt-id:string)
        (with-default-read FVT|T|FarmTemplate fvt-id
            { "exemplar-id"       : BAR, "score-entity-type" : 0
            , "precision"         : 0,   "mx-frozen"         : 0.0
            , "mx-sleeping"       : 0.0, "mx-hibernated"     : 0.0
            , "boosted"           : false, "deb-boost"       : false
            , "fvt-id"            : fvt-id }
            { "exemplar-id"       := a, "score-entity-type" := b
            , "precision"         := c, "mx-frozen"         := d
            , "mx-sleeping"       := e, "mx-hibernated"     := f
            , "boosted"           := g, "deb-boost"         := h
            , "fvt-id"            := i }
            { "exemplar-id"       : a, "score-entity-type"  : b
            , "precision"         : c, "mx-frozen"          : d
            , "mx-sleeping"       : e, "mx-hibernated"      : f
            , "boosted"           : g, "deb-boost"          : h
            , "fvt-id"            : i })
    )
    (defun UR_FVT-TPL|ExemplarId:string (fvt-id:string)
        (at "exemplar-id" (UR_FVT-TPL|Template fvt-id))
    )
    (defun URC_FvtIzLatched:bool (fvt-id:string)
        (!= (UR_FVT-TPL|ExemplarId fvt-id) BAR)
    )
    (defun UR_FVT-PND|Pending:object{AcquisitionSchemasV11.FVT|PendingMember}
        (fvt-id:string score-entity-id:string)
        (with-default-read FVT|T|PendingMember (UCk_FarmPending fvt-id score-entity-id)
            { "registrant"        : BAR, "score-entity-type" : 0
            , "swpair"            : BAR, "ghost-weight"      : 0.0
            , "fvt-id"            : fvt-id, "score-entity-id" : score-entity-id }
            { "registrant"        := a, "score-entity-type" := b
            , "swpair"            := c, "ghost-weight"      := d
            , "fvt-id"            := e, "score-entity-id"   := f }
            { "registrant"        : a, "score-entity-type"  : b
            , "swpair"            : c, "ghost-weight"       : d
            , "fvt-id"            : e, "score-entity-id"    : f })
    )
    (defun UR_FVT-PND|Registrant:string (fvt-id:string score-entity-id:string)
        (at "registrant" (UR_FVT-PND|Pending fvt-id score-entity-id))
    )
    (defun URC_FvtPendingExists:bool (fvt-id:string score-entity-id:string)
        (!= (UR_FVT-PND|Registrant fvt-id score-entity-id) BAR)
    )
    (defun URC_ScoreEntityTemplateFields:object
        (score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (let
                (
                    (anchor:string
                        (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                            (ref-SCR::URC_ScoreEntityAnchorId score-entity-id)
                            score-entity-id))
                )
                { "score-entity-type" : score-entity-type
                , "precision"         : (ref-SCR::UR_SCR|ScorePrecision anchor)
                , "mx-frozen"         : (ref-SCR::UR_SCR|ScoreMxFrozen anchor)
                , "mx-sleeping"       : (ref-SCR::UR_SCR|ScoreMxSleeping anchor)
                , "mx-hibernated"     : (ref-SCR::UR_SCR|ScoreMxHibernated anchor)
                , "boosted"           : (!= (ref-SCR::UR_SCR|ScoreBoostClassLink anchor) BAR)
                , "deb-boost"         : (ref-SCR::UR_SCR|ScoreDebBoost anchor)
                }
            )
        )
    )
    (defun URC_FarmTemplateFields:object (fvt-id:string)
        (let
            (
                (t:object{AcquisitionSchemasV11.FVT|FarmTemplate} (UR_FVT-TPL|Template fvt-id))
            )
            { "score-entity-type" : (at "score-entity-type" t)
            , "precision"         : (at "precision" t)
            , "mx-frozen"         : (at "mx-frozen" t)
            , "mx-sleeping"       : (at "mx-sleeping" t)
            , "mx-hibernated"     : (at "mx-hibernated" t)
            , "boosted"           : (at "boosted" t)
            , "deb-boost"         : (at "deb-boost" t)
            }
        )
    )
    (defun URH_FvtPendingIdsForFvt:[string] (fvt-id:string)
        (map (lambda (r:object{AcquisitionSchemasV11.FVT|PendingMember}) (at "score-entity-id" r))
            (select FVT|T|PendingMember (where "fvt-id" (= fvt-id))))
    )
    (defun URC_MemberEffectiveCapture:decimal (fvt-id:string score-entity-id:string)
        (let
            (
                (unit:integer (UR_FVT|DsaUnitScore fvt-id))
            )
            (if (UR_ExternalOracle)
                (if (> (diff-time (at "block-time" (chain-data)) (UR_FVT-SEL|OracleTs fvt-id score-entity-id)) (dec (UR_OracleValidity)))
                    0.0
                    (UR_FVT-SEL|CaptureWeight fvt-id score-entity-id))
                (if (<= unit 0)
                    0.0
                    (floor (/ (URC_DelegationQuintessence score-entity-id) (dec unit)) 0))
            )
        )
    )
    (defun URC_MemberEffectiveCaptureUnits:decimal (fvt-id:string score-entity-id:string)
        (let
            (
                (unit:integer (UR_FVT|DsaUnitScore fvt-id))
            )
            (if (UR_ExternalOracle)
                (UR_FVT-SEL|CaptureUnits fvt-id score-entity-id)
                (if (<= unit 0)
                    0.0
                    (floor (/ (URC_DelegationQuintessence score-entity-id) (dec unit)) 0))
            )
        )
    )
    (defun URC_ResolveScoreEntityGhostWeight:decimal
        (score-entity-type:integer score-entity-id:string fvt-class:integer swpair:string)
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            (if (= fvt-class 0)
                (ref-SWP::UR_StoaValue swpair)
                0.0
            )
        )
    )
    (defun URC_MemberLevel2Weight:decimal
        (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string)
        (if (= (UR_FVT|SplitMode fvt-id) CT_SPLIT_MODE_TVL)
            (URC_ResolveScoreEntityGhostWeight score-entity-type score-entity-id 0 swpair)
            (URC_MemberStakedStoaValue score-entity-type score-entity-id swpair)
        )
    )
    (defun URC_MemberFarmWeight:decimal
        (fvt-id:string score-entity-type:integer score-entity-id:string)
        (if (UR_FVT-SEL|Delegation fvt-id score-entity-id)
            (URC_MemberEffectiveCaptureUnits fvt-id score-entity-id)
            (URC_MemberLevel2Weight fvt-id score-entity-type score-entity-id
                (UR_FVT-SEL|Swpair fvt-id score-entity-id))
        )
    )
    (defun URC_ScoreEntityMemberDebWeight:decimal
        (score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (let
                    (
                        (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id))
                        (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                        (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id))
                    )
                    (+
                        (ref-SCR::UR_SCR|ScoreTotalDebScore bronze-id)
                        (+
                            (ref-SCR::UR_SCR|ScoreTotalDebScore silver-id)
                            (ref-SCR::UR_SCR|ScoreTotalDebScore golden-id)
                        )
                    )
                )
                (ref-SCR::UR_SCR|ScoreTotalDebScore score-entity-id)
            )
        )
    )
    (defun URC_ScoreEntityMemberWeight:decimal
        (fvt-id:string score-entity-type:integer score-entity-id:string)
        (if (= (UR_FVT|FvtClass fvt-id) 0)
            (UR_FVT-SEL|GhostTvlWeight fvt-id score-entity-id)
            (URC_ScoreEntityMemberDebWeight score-entity-type score-entity-id)
        )
    )
    (defun URC_ScoreEntityMemberTier2Divisor:decimal
        (fvt-id:string score-entity-type:integer score-entity-id:string)
        (URC_ScoreEntityMemberDebWeight score-entity-type score-entity-id)
    )
    (defun URC_ComputeTripletLanes:object
        (user-id:string pool-id:string triplet-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id))
                (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id))
                (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id))
                (lane-b:decimal (ref-SCR::UR_U-SCR|UserScoreDebScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink bronze-id) bronze-id))
                (lane-s:decimal (ref-SCR::UR_U-SCR|UserScoreDebScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id) silver-id))
                (lane-g:decimal (ref-SCR::UR_U-SCR|UserScoreDebScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink golden-id) golden-id))
            )
            {"lane-b" : lane-b, "lane-s" : lane-s, "lane-g" : lane-g
            ,"w-user" : (+ lane-b (+ lane-s lane-g))}
        )
    )
    (defun URC_TripletUserLaneWeightLive:decimal
        (user-id:string pool-id:string triplet-id:string)
        (at "w-user" (URC_ComputeTripletLanes user-id pool-id triplet-id))
    )
    (defun URC_TripletUserDebSum:decimal
        (user-id:string triplet-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id))
                (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id))
                (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id))
            )
            (+
                (ref-SCR::UR_U-SCR|UserScoreDebScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink bronze-id) bronze-id)
                (+
                    (ref-SCR::UR_U-SCR|UserScoreDebScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id) silver-id)
                    (ref-SCR::UR_U-SCR|UserScoreDebScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink golden-id) golden-id)
                )
            )
        )
    )
    (defun URC_ScoreEntityUserWeight:decimal
        (user-id:string fvt-id:string pool-id:string score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (URC_TripletUserDebSum user-id score-entity-id)
                (ref-SCR::UR_U-SCR|UserScoreDebScore user-id pool-id score-entity-id)
            )
        )
    )
    (defun URC_FvtUserStillPresent:bool (fvt-id:string user-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (fold (or) false
                (map
                    (lambda (se-id:string)
                        (let
                            (
                                (se-type:integer (UR_FVT-SEL|ScoreEntityType fvt-id se-id))
                            )
                            (> (URC_ScoreEntityUserWeight user-id fvt-id
                                   (if (= se-type CT_SCORE_ENTITY_TRIPLET) BAR (ref-SCR::UR_SCR|ScoreAqpoolLink se-id))
                                   se-type se-id)
                               0.0)
                        )
                    )
                    (UR_FVT|EnabledScoreEntities fvt-id)
                )
            )
        )
    )
    (defun URC_ResolveEmployedScoreEntity:object
        (score-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (if (ref-SCR::UR_SCR|ScoreTriplet score-id)
                {"score-entity-type" : CT_SCORE_ENTITY_TRIPLET
                ,"score-entity-id"   : (ref-SCR::UR_SCR|ScoreTripletId score-id)}
                {"score-entity-type" : CT_SCORE_ENTITY_SCORE
                ,"score-entity-id"   : score-id}
            )
        )
    )
    (defun URC_MultipletFamilyExists:bool (multiplet-family-id:string)
        (let
            (
                (trial (try false (read FVT|T|MultipletFamily multiplet-family-id)))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun URC_FvtResolveClass:integer (fvt-id:string)
        (try -1 (UR_FVT|FvtClass fvt-id))
    )
    (defun URC_FvtExists:bool (fvt-id:string)
        (!= (URC_FvtResolveClass fvt-id) -1)
    )
    (defun URC_FvtHasEnabledRewardToken:bool (fvt-id:string)
        (> (try 0 (UR_FVT|EnabledRewardCount fvt-id)) 0)
    )
    (defun URC_ScoreFvtStakeReady:bool (score-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (entity:object (URC_ResolveEmployedScoreEntity score-id))
                (fvt-id:string (ref-SCR::UR_SCR|ScoreFvtLink score-id))
                (score-entity-id:string (at "score-entity-id" entity))
            )
            (fold (and) true
                [
                    (!= fvt-id BAR)
                    (URC_FvtExists fvt-id)
                    (UR_FVT-SEL|Enabled fvt-id score-entity-id)
                    (URC_FvtHasEnabledRewardToken fvt-id)
                ]
            )
        )
    )
    (defun URC_PoolEmployedScoresFvtStakeReady:bool (pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (employed-ids:[string] (ref-AQP::URC_PoolActiveScoreIds pool-id))
            )
            (if (= (length employed-ids) 0)
                false
                (fold (and) true
                    (map (lambda (score-id:string) (URC_ScoreFvtStakeReady score-id)) employed-ids)
                )
            )
        )
    )
    (defun URC_SettleEligibleEmployedScores:[string] (employed-ids:[string])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (filter
                (lambda (score-id:string)
                    (let
                        (
                            (fvt-link:string (ref-SCR::UR_SCR|ScoreFvtLink score-id))
                            (entity:object (URC_ResolveEmployedScoreEntity score-id))
                            (score-entity-id:string (at "score-entity-id" entity))
                        )
                        (fold (and) true
                            [
                                (!= score-entity-id BAR)
                                (!= fvt-link BAR)
                                (UR_FVT-SEL|Enabled fvt-link score-entity-id)
                            ]
                        )
                    )
                )
                employed-ids
            )
        )
    )
    (defun URC_SettleDistinctFvtLinks:[string] (settle-scores:[string])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (distinct
                (map
                    (lambda (score-id:string)
                        (ref-SCR::UR_SCR|ScoreFvtLink score-id)
                    )
                    settle-scores
                )
            )
        )
    )
    (defun URC_FvtRewardDptfIdsFromBundle:[string]
        (fvt-id:string fvt-reward-bundle:[object{AcquisitionSchemasV11.FVT|SettleFvtRewards}])
        (at "reward-dptf-ids"
            (at 0
                (filter
                    (lambda (row:object{AcquisitionSchemasV11.FVT|SettleFvtRewards})
                        (= (at "fvt-id" row) fvt-id)
                    )
                    fvt-reward-bundle
                )
            )
        )
    )
    (defun URC_FvtRpsUserRowExists:bool
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        (let
            (
                (trial (try false (read FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id))))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun URC_FvtRpsMemberRowExists:bool
        (fvt-id:string score-entity-id:string dptf-id:string)
        (let
            (
                (trial (try false (read FVT|T|RPS|Member (UCk_RpsMember fvt-id score-entity-id dptf-id))))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun URC_FvtTier1IndexRps:decimal
        (fvt-id:string score-entity-id:string dptf-id:string)
        (if (= (UR_FVT|FvtClass fvt-id) 0)
            (UR_FVT-RM|MemberDebRps fvt-id score-entity-id dptf-id)
            (UR_FVT-RG|CurrentRps fvt-id dptf-id)
        )
    )
    (defun URC_UserTier1AvailableRewards:decimal
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string deb-user:decimal)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (current-pending:decimal (UR_FVT-RU|PendingRewards user-id fvt-id score-entity-id dptf-id))
                (last-rps:decimal (UR_FVT-RU|LastRps user-id fvt-id score-entity-id dptf-id))
                (index-rps:decimal (URC_FvtTier1IndexRps fvt-id score-entity-id dptf-id))
                (reward-prec:integer (ref-DPTF::UR_Decimals dptf-id))
                (diff-rps:decimal (- index-rps last-rps))
                (gained:decimal (floor (* deb-user diff-rps) reward-prec))
            )
            (+ current-pending gained)
        )
    )
    (defun URC_UserOwnClaimable:decimal
        (user-id:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (URC_UserTier1AvailableRewards user-id fvt-id score-entity-id reward-dptf-id
            (URC_ScoreEntityUserWeight user-id fvt-id pool-id score-entity-type score-entity-id))
    )
    (defun URC_CollectClaimableRewards:decimal
        (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (let
            (
                (mc:integer (UR_FVT-MV|UnclaimedCount fvt-id score-entity-id reward-dptf-id))
                (gc:integer (UR_FVT-RG|UnclaimedCount fvt-id reward-dptf-id))
            )
            (let
                (
                    (own:decimal
                        (URC_UserOwnClaimable patron pool-id fvt-id score-entity-type
                            score-entity-id reward-dptf-id))
                )
                (UC_CapToPot
                    (if (and (= gc 1) (> own 0.0))
                        (UR_FVT-RG|AvailableRewards fvt-id reward-dptf-id)
                        (if (fold (and) true
                                [(= (UR_FVT|FvtClass fvt-id) 0) (= mc 1) (> own 0.0)])
                            (UR_FVT-MV|AvailableRewards fvt-id score-entity-id reward-dptf-id)
                            own
                        )
                    )
                    (UR_FVT-RG|AvailableRewards fvt-id reward-dptf-id))
            )
        )
    )
    (defun URC_CollectShortfall:decimal
        (patron:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (let
            (
                (own:decimal
                    (URC_UserOwnClaimable patron pool-id fvt-id score-entity-type
                        score-entity-id reward-dptf-id))
                (paid:decimal
                    (URC_CollectClaimableRewards patron pool-id fvt-id score-entity-type
                        score-entity-id reward-dptf-id))
            )
            (if (> own paid) (- own paid) 0.0)
        )
    )
    (defun URC_ReleasableToNow:decimal (fvt-id:string dptf-id:string)
        (let
            (
                (count:integer (UR_FVT-RG|StreamCount fvt-id dptf-id))
            )
            (if (= count 0)
                0.0
                (let*
                    (
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                        (now:time (at "block-time" (chain-data)))
                        (last:time (UR_FVT-RG|StreamLastRelease fvt-id dptf-id))
                        (reward-dec:integer (ref-DPTF::UR_Decimals dptf-id))
                    )
                    (fold
                        (lambda (acc:decimal idx:integer)
                            (let*
                                (
                                    (s:object{AcquisitionSchemasV11.FVT|RPS|Stream} (UR_FVT-RS|Stream fvt-id dptf-id idx))
                                    (remaining:decimal (- (at "amount" s) (at "released" s)))
                                    (rel:decimal
                                        (if (>= now (at "finish" s))
                                            remaining
                                            (let
                                                (
                                                    (by-rate:decimal (floor (* (at "rate" s) (diff-time now last)) reward-dec))
                                                )
                                                (if (> by-rate remaining) remaining by-rate)
                                            )))
                                )
                                (+ acc rel)
                            ))
                        0.0
                        (enumerate 1 count))
                ))
        ))
    (defun URC_ProjectedIndexAdvance:decimal
        (fvt-id:string score-entity-type:integer score-entity-id:string dptf-id:string releasable:decimal)
        (if (= (UR_FVT|FvtClass fvt-id) 0)
            (let*
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (reward-dec:integer (ref-DPTF::UR_Decimals dptf-id))
                    (s-farm:decimal (URC_FarmInjectDenominatorFresh fvt-id))
                    (w-i:decimal (URC_MemberFarmWeight fvt-id score-entity-type score-entity-id))
                    (member-slice:decimal (if (> s-farm 0.0) (floor (/ (* releasable w-i) s-farm) reward-dec) 0.0))
                    (total-deb:decimal (URC_ScoreEntityMemberTier2Divisor fvt-id score-entity-type score-entity-id))
                )
                (if (> total-deb 0.0) (floor (/ member-slice total-deb) CT_FVT_RPS_PREC) 0.0)
            )
            (UC_ComputeInjectGainedRps releasable (URC_InjectDenominator fvt-id))))
    (defun URC_LiveClaimable:decimal
        (user-id:string fvt-id:string pool-id:string score-entity-type:integer score-entity-id:string dptf-id:string)
        (let*
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (reward-dec:integer (ref-DPTF::UR_Decimals dptf-id))
                (deb-user:decimal (URC_ScoreEntityUserWeight user-id fvt-id pool-id score-entity-type score-entity-id))
                (releasable:decimal (URC_ReleasableToNow fvt-id dptf-id))
                (proj-index:decimal
                    (+ (URC_FvtTier1IndexRps fvt-id score-entity-id dptf-id)
                       (URC_ProjectedIndexAdvance fvt-id score-entity-type score-entity-id dptf-id releasable)))
                (pending:decimal (UR_FVT-RU|PendingRewards user-id fvt-id score-entity-id dptf-id))
                (last-rps:decimal (UR_FVT-RU|LastRps user-id fvt-id score-entity-id dptf-id))
            )
            (+ pending (floor (* deb-user (- proj-index last-rps)) reward-dec))
        ))
    (defun URC_SettleScorePlanRows:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}]
        (settle-scores:[string] fvt-reward-bundle:[object{AcquisitionSchemasV11.FVT|SettleFvtRewards}])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (entity-ids:[string]
                    (distinct
                        (map
                            (lambda (score-id:string)
                                (at "score-entity-id" (URC_ResolveEmployedScoreEntity score-id))
                            )
                            settle-scores
                        )
                    )
                )
            )
            (map
                (lambda (score-entity-id:string)
                    (let
                        (
                            (probe-score:string
                                (if (= (take 2 score-entity-id) "T|")
                                    (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id)
                                    score-entity-id
                                )
                            )
                            (fvt-id:string (ref-SCR::UR_SCR|ScoreFvtLink probe-score))
                        )
                        (UDC_FVT|SettleScorePlan
                            (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)
                            score-entity-id
                            fvt-id
                            (URC_FvtRewardDptfIdsFromBundle fvt-id fvt-reward-bundle)
                        )
                    )
                )
                entity-ids
            )
        )
    )
    (defun URC_UserScoreTripleIsNonZero:bool (beneficiary-id:string pool-id:string score-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (fold (or) false
                [
                    (> (ref-SCR::UR_U-SCR|UserScoreBaseScore beneficiary-id pool-id score-id) 0.0)
                    (> (ref-SCR::UR_U-SCR|UserScoreBoostedScore beneficiary-id pool-id score-id) 0.0)
                    (> (ref-SCR::UR_U-SCR|UserScoreDebScore beneficiary-id pool-id score-id) 0.0)
                ]
            )
        )
    )
    (defun URC_PreScoreWasNonZeroForScore:bool
        (pre-nz-flags:[object{AcquisitionSchemasV11.FVT|ScorePreNzFlag}] score-id:string)
        (fold (or) false
            (map
                (lambda (flag:object{AcquisitionSchemasV11.FVT|ScorePreNzFlag})
                    (if (= (at "score-id" flag) score-id)
                        (at "was-nz" flag)
                        false
                    )
                )
                pre-nz-flags
            )
        )
    )
    (defun URC_SettlePlanEmployedScoreIds:[string] (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (entity-type:integer (at "score-entity-type" plan))
                (entity-id:string (at "score-entity-id" plan))
            )
            (if (= entity-type CT_SCORE_ENTITY_TRIPLET)
                [
                    (ref-SCR::UR_SCR|TripletBronzeScoreId entity-id)
                    (ref-SCR::UR_SCR|TripletSilverScoreId entity-id)
                    (ref-SCR::UR_SCR|TripletGoldenScoreId entity-id)
                ]
                [entity-id]
            )
        )
    )
    (defun URC_BuildPreScoreNzFlags:[object{AcquisitionSchemasV11.FVT|ScorePreNzFlag}]
        (beneficiary-id:string pool-id:string settle-scores:[string])
        (map
            (lambda (score-id:string)
                (UDC_FVT|ScorePreNzFlag score-id (URC_UserScoreTripleIsNonZero beneficiary-id pool-id score-id))
            )
            settle-scores
        )
    )
    (defun URC_StakeAnyPendingOnFvtRewardLine:bool
        (
            beneficiary-id:string
            fvt-id:string
            reward-dptf-id:string
            plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}]
        )
        (fold (or) false
            (map
                (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                    (> (UR_FVT-RU|PendingRewards beneficiary-id fvt-id (at "score-entity-id" plan) reward-dptf-id) 0.0)
                )
                plans
            )
        )
    )
    (defun URC_SettleStakePendingIgnis:decimal (settle-scores:[string] distinct-fvts:[string])
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (biggest:decimal (ref-IGNIS::UC_IgnisLeg "tier-biggest"))
                (medium:decimal (ref-IGNIS::UC_IgnisLeg "tier-medium"))
                (reward-tokens:integer
                    (fold (+) 0
                        (map
                            (lambda (fvt-id:string)
                                (try 0 (UR_FVT|EnabledRewardCount fvt-id))
                            )
                            distinct-fvts
                        )
                    )
                )
            )
            (+
                (* (dec (length settle-scores)) biggest)
                (* medium (dec reward-tokens))
            )
        )
    )
    (defun URC_BookStakeUnclaimedIgnis:decimal (distinct-fvts:[string])
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (* (ref-IGNIS::UC_IgnisLeg "tier-medium") (dec (length distinct-fvts)))
        )
    )
    (defun URC_CheckpointStakeRpsIgnis:decimal ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (* 2.0 (ref-IGNIS::UC_IgnisLeg "tier-biggest"))
        )
    )
    (defun URC_FvtMemberDebNeedsFix:bool
        (fvt-id:string user-id:string score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (triplet:bool (= score-entity-type CT_SCORE_ENTITY_TRIPLET))
            )
            (if triplet
                (fold (or) false
                    [ (ref-SCR::URC_U-SCR|UserScoreDebStale user-id (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id)) (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id))
                      (ref-SCR::URC_U-SCR|UserScoreDebStale user-id (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id)) (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                      (ref-SCR::URC_U-SCR|UserScoreDebStale user-id (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id)) (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id)) ])
                (ref-SCR::URC_U-SCR|UserScoreDebStale user-id (ref-SCR::UR_SCR|ScoreAqpoolLink score-entity-id) score-entity-id))
        )
    )
    (defun URC_FvtUserHasStaleMemberIn:bool (fvt-id:string user-id:string members:[string])
        (fold (or) false
            (map
                (lambda (m:string) (URC_FvtMemberDebNeedsFix fvt-id user-id (UR_FVT-SEL|ScoreEntityType fvt-id m) m))
                members))
    )
    (defun URC_FvtUserHasStaleMember:bool (fvt-id:string user-id:string)
        (URC_FvtUserHasStaleMemberIn fvt-id user-id (UR_FVT|EnabledScoreEntities fvt-id))
    )
    (defun URC_FvtUserStaleMemberCountIn:integer (fvt-id:string user-id:string members:[string])
        (fold (+) 0
            (map
                (lambda (m:string) (if (URC_FvtMemberDebNeedsFix fvt-id user-id (UR_FVT-SEL|ScoreEntityType fvt-id m) m) 1 0))
                members))
    )
    (defun URC_FvtSweepTotalPresent:integer (score-ids:[string])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (fold (+) 0
                (map
                    (lambda (sid:string) (length (URH_FvtPresentUsers (ref-SCR::UR_SCR|ScoreFvtLink sid))))
                    score-ids))
        )
    )
    (defun UR_FVT-AF|FeePerMille:integer (fvt-id:string score-entity-id:string)
        (with-default-read FVT|T|AgencyFee (UCk_ScoreEntityLink fvt-id score-entity-id)
            {"fee-per-mille" : 0} {"fee-per-mille" := f} f)
    )
    (defun UR_FVT-AF|Operator:string (fvt-id:string score-entity-id:string)
        (with-default-read FVT|T|AgencyFee (UCk_ScoreEntityLink fvt-id score-entity-id)
            {"operator-konto" : BAR} {"operator-konto" := o} o)
    )
    (defun UR_FVT-QS|Mode:string (fvt-id:string dptf-id:string)
        (with-default-read FVT|T|QualitySplit (UCk_RpsGlobal fvt-id dptf-id)
            {"mode" : CT_REWARD_MODE_HOMOGENEOUS} {"mode" := m} m)
    )
    (defun UR_FVT-QS|BronzeSplit:[integer] (fvt-id:string dptf-id:string)
        (at "bronze-split" (read FVT|T|QualitySplit (UCk_RpsGlobal fvt-id dptf-id) ["bronze-split"]))
    )
    (defun UR_FVT-QS|SilverSplit:[integer] (fvt-id:string dptf-id:string)
        (at "silver-split" (read FVT|T|QualitySplit (UCk_RpsGlobal fvt-id dptf-id) ["silver-split"]))
    )
    (defun UR_FVT-QS|GoldSplit:[integer] (fvt-id:string dptf-id:string)
        (at "gold-split" (read FVT|T|QualitySplit (UCk_RpsGlobal fvt-id dptf-id) ["gold-split"]))
    )
    (defun URH_FvtPresentUsers:[string] (fvt-id:string)
        (map (at "ouronet-id")
            (select FVT|T|UserPresence ["ouronet-id"]
                (and? (where "fvt-id" (= fvt-id)) (where "is-present" (= true)))
            )
        )
    )
    (defun URH_FVT-RG|EnabledRewardRows:[string] (fvt-id:string)
        (map
            (lambda (row:object)
                (at "dptf-id" row)
            )
            (select FVT|T|RPS|Global ["dptf-id"]
                (and?
                    (where "fvt-id" (= fvt-id))
                    (where "reward-enabled" (= true))
                )
            )
        )
    )
    (defun URC_FVT|SettleFvtRewardBundleShort:[object{AcquisitionSchemasV11.FVT|SettleFvtRewards}]
        (distinct-fvts:[string])
        (map
            (lambda (fvt-id:string)
                (UDC_FVT|SettleFvtRewards fvt-id (UR_FVT-RG|EnabledRewardLanes fvt-id))
            )
            distinct-fvts
        )
    )
    (defun URH_FVT|SettleFvtRewardBundle:[object{AcquisitionSchemasV11.FVT|SettleFvtRewards}] (distinct-fvts:[string])
        (let
            (
                (flat-rows:[object]
                    (if (= (length distinct-fvts) 0)
                        []
                        (select FVT|T|RPS|Global ["fvt-id" "dptf-id"]
                            (and?
                                (where "reward-enabled" (= true))
                                (where "fvt-id" (lambda (fid:string) (contains fid distinct-fvts)))
                            )
                        )
                    )
                )
            )
            (map
                (lambda (fvt-id:string)
                    (UDC_FVT|SettleFvtRewards fvt-id
                        (map
                            (lambda (row:object)
                                (at "dptf-id" row)
                            )
                            (filter
                                (lambda (row:object)
                                    (= (at "fvt-id" row) fvt-id)
                                )
                                flat-rows
                            )
                        )
                    )
                )
                distinct-fvts
            )
        )
    )
    (defun URH_FvtEnabledScoreEntityIdsForFvt:[string] (fvt-id:string)
        (map
            (lambda (row:object)
                (at "score-entity-id" row)
            )
            (select FVT|T|ScoreEntityLink ["score-entity-id"]
                (and?
                    (where "fvt-id" (= fvt-id))
                    (where "enabled" (= true))
                )
            )
        )
    )
    (defun URHC_BuildInjectScorePlans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}] (fvt-id:string)
        (let
            (
                (reward-dptf-ids:[string] (URH_FVT-RG|EnabledRewardRows fvt-id))
                (score-entity-ids:[string] (UR_FVT|EnabledScoreEntities fvt-id))
            )
            (map
                (lambda (score-entity-id:string)
                    (UDC_FVT|SettleScorePlan
                        (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)
                        score-entity-id
                        fvt-id
                        reward-dptf-ids
                    )
                )
                score-entity-ids
            )
        )
    )
    (defun URC_BuildStakeSettleBundleShort:object
        (pool-id:string beneficiary-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (employed-ids:[string] (ref-AQP::URC_PoolActiveScoreIds pool-id))
                (settle-scores:[string] (URC_SettleEligibleEmployedScores employed-ids))
                (distinct-fvts:[string] (URC_SettleDistinctFvtLinks settle-scores))
                (fvt-reward-bundle:[object{AcquisitionSchemasV11.FVT|SettleFvtRewards}]
                    (URC_FVT|SettleFvtRewardBundleShort distinct-fvts))
                (settle-plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}]
                    (URC_SettleScorePlanRows settle-scores fvt-reward-bundle))
                (pre-nz-flags:[object{AcquisitionSchemasV11.FVT|ScorePreNzFlag}]
                    (URC_BuildPreScoreNzFlags beneficiary-id pool-id settle-scores)
                )
                (pre-member-debs:[object{AcquisitionSchemasV11.FVT|MemberPreDeb}]
                    (map
                        (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                            {"fvt-id"            : (at "fvt-id" plan)
                            ,"score-entity-type" : (at "score-entity-type" plan)
                            ,"score-entity-id"   : (at "score-entity-id" plan)
                            ,"pre-deb"           : (URC_ScoreEntityMemberDebWeight
                                                       (at "score-entity-type" plan) (at "score-entity-id" plan))}
                        )
                        settle-plans
                    )
                )
            )
            (UDC_FVT|StakeSettleBundle settle-scores distinct-fvts settle-plans pre-nz-flags pre-member-debs)
        )
    )
    (defun URHC_BuildStakeSettleBundle:object
        (pool-id:string beneficiary-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (employed-ids:[string] (ref-AQP::URC_PoolActiveScoreIds pool-id))
                (settle-scores:[string] (URC_SettleEligibleEmployedScores employed-ids))
                (distinct-fvts:[string] (URC_SettleDistinctFvtLinks settle-scores))
                (fvt-reward-bundle:[object{AcquisitionSchemasV11.FVT|SettleFvtRewards}] (URH_FVT|SettleFvtRewardBundle distinct-fvts))
                (settle-plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}] (URC_SettleScorePlanRows settle-scores fvt-reward-bundle))
                (pre-nz-flags:[object{AcquisitionSchemasV11.FVT|ScorePreNzFlag}]
                    (URC_BuildPreScoreNzFlags beneficiary-id pool-id settle-scores)
                )
                (pre-member-debs:[object{AcquisitionSchemasV11.FVT|MemberPreDeb}]
                    (map
                        (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                            {"fvt-id"            : (at "fvt-id" plan)
                            ,"score-entity-type" : (at "score-entity-type" plan)
                            ,"score-entity-id"   : (at "score-entity-id" plan)
                            ,"pre-deb"           : (URC_ScoreEntityMemberDebWeight
                                                       (at "score-entity-type" plan) (at "score-entity-id" plan))}
                        )
                        settle-plans
                    )
                )
            )
            (UDC_FVT|StakeSettleBundle settle-scores distinct-fvts settle-plans pre-nz-flags pre-member-debs)
        )
    )
    (defun URH_FvtStalePresentUsers:[string] (fvt-id:string)
        (let
            (
                (members:[string] (UR_FVT|EnabledScoreEntities fvt-id))
            )
            (filter (lambda (u:string) (URC_FvtUserHasStaleMemberIn fvt-id u members)) (URH_FvtPresentUsers fvt-id))
        )
    )
    (defun URCi_Inject:object{IgnisCollectorV4.OutputCumulator} (op-key:string fvt-id:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice op-key "aqp-inject")
                (UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
        ))
    (defun URC_StakeScoreDeltaSum:decimal (pool-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV17} AQP-SCORE))
            (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
                (fold (+) 0.0
                    (map (lambda (sid:string) (ref-SCR::URC_StakeScoreDeltaIgnisUnit sid))
                         (ref-AQP::URC_PoolActiveScoreIds pool-id)))
            )
        ))
    (defun UEV_TrueFungibleStakeOwnerAccount (owner-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::UEV_EnforceAccountExists owner-id)
        )
    )
    (defun UEV_TrueFungibleStakeBeneficiaryAccount (beneficiary-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::UEV_EnforceAccountExists beneficiary-id)
            (ref-DALOS::UEV_EnforceAccountType beneficiary-id false)
        )
    )
    (defun UEV_TrueFungibleStakeNotReserved (dptf-id:string)
        (enforce (not (= (take 2 dptf-id) "R|")) "Reserved DPTF (R|) cannot be staked")
    )
    (defun UEV_AddRewardLinkContext
        (fvt-id:string reward-dptf-id:string reward-kind:string multiplet-family-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (owner-konto:string (UR_FVT|OwnerKonto fvt-id))
            )
            (enforce
                (not (URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id))
                "Reward link row already exists for this FVT and DPTF"
            )
            (enforce
                (< (UR_FVT|EnabledRewardCount fvt-id) CT_MAX_REWARD_LANES)
                (format "FVT already carries the maximum of {} enabled reward lanes"
                    [CT_MAX_REWARD_LANES])
            )
                        (if (= reward-kind CT_REWARD_KIND_MULTIPLET_BASE)
                (let ((ignore:bool true))
                (enforce
                    (!= multiplet-family-id BAR)
                    "MULTIPLET_BASE reward requires a MultipletFamily id, not BAR"
                )
                (enforce
                    (fold (and) true
                        [
                            (URC_MultipletFamilyExists multiplet-family-id)
                            (UR_FVT-MF|Active multiplet-family-id)
                            (= reward-dptf-id (UR_FVT-MF|Token0Id multiplet-family-id))
                        ]
                    )
                    "MULTIPLET_BASE reward requires active MultipletFamily with reward-dptf-id = token-0-id"
                ))
                (enforce
                    (and
                        (or (= reward-kind CT_REWARD_KIND_PLAIN)
                            (= reward-kind CT_REWARD_KIND_DOMINANCE_SPLIT))
                        (= multiplet-family-id BAR))
                    "A non-ladder lane must be PLAIN or DOMINANCE_SPLIT with multiplet-family-id BAR"
                )
            )
            (let ((pin:string (UR_FVT|DsaFamilyId fvt-id)))
                (enforce
                    (fold (or) false
                        [
                            (= pin BAR)
                            (= reward-kind CT_REWARD_KIND_PLAIN)
                            (= multiplet-family-id pin)
                        ]
                    )
                    "Delegation vault: every MULTIPLET_BASE lane must use the family the vault was defined with"
                )
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (ref-DPTF::UEV_id reward-dptf-id)
        )
    )
    (defun UEV_QualitySplitContext
        (fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_FVT|OwnerKonto fvt-id))
                (heterogeneous:bool (= mode CT_REWARD_MODE_HETEROGENEOUS))
            )
            (enforce (URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) "Reward link row must exist")
            (enforce
                (= (UR_FVT-RG|RewardKind fvt-id reward-dptf-id) CT_REWARD_KIND_MULTIPLET_BASE)
                "Quality split requires a MULTIPLET_BASE reward"
            )
            (enforce
                (fold (and) true
                    [
                        (URC_MultipletFamilyExists (UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id))
                        (UR_FVT-MF|Active (UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id))
                    ]
                )
                "Quality split requires a MULTIPLET_BASE reward with an active MultipletFamily"
            )
            (enforce
                (or (= mode CT_REWARD_MODE_HOMOGENEOUS) heterogeneous)
                "mode must be HOMOGENEOUS or HETEROGENEOUS"
            )
            (if heterogeneous
                (enforce
                    (fold (and) true
                        [
                            (UC_PerMilleRow bronze-split)
                            (UC_PerMilleRow silver-split)
                            (UC_PerMilleRow gold-split)
                        ]
                    )
                    "Each lane split must be [to-t0 to-t1 to-t2] non-negative per-mille summing to 1000"
                )
                true
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
        )
    )
    (defun WI_FvtRewardAggregate:string
        (fvt-id:string row:object{AcquisitionSchemasV11.FVT|RewardAggregate})
        (require-capability (SECURE))
        (insert FVT|T|RewardAggregate fvt-id row)
    )
    (defun WU_Fvt|DsaUnitScore:string (fvt-id:string dsa-unit-score:integer)
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"dsa-unit-score": dsa-unit-score})
    )
    (defun WU_Fvt|DsaFamilyId:string (fvt-id:string dsa-family-id:string)
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"dsa-family-id": dsa-family-id})
    )
    (defun WU_Fvt|OwnerKonto:string
        (fvt-id:string owner-konto:string)
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"owner-konto": owner-konto})
    )
    (defun WU_Fvt|TotalGhostTvlWeight:string
        (fvt-id:string total-ghost-tvl-weight:decimal)
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"total-ghost-tvl-weight": total-ghost-tvl-weight})
    )
    (defun WU_Fvt|TotalDebScore:string
        (fvt-id:string total-deb-score:decimal)
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"total-deb-score": total-deb-score})
    )
    (defun WU_Fvt|EarningLegCount:string
        (fvt-id:string earning-leg-count:integer)
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"earning-leg-count": earning-leg-count})
    )
    (defun WU_Fvt|EnabledRewardCount:string
        (fvt-id:string enabled-reward-count:integer)
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"enabled-reward-count": enabled-reward-count})
    )
    (defun WU_Fvt|MemberLinkCount:string
        (fvt-id:string member-link-count:integer)
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"member-link-count": member-link-count})
    )
    (defun WU_Fvt|Mosaic:string
        (fvt-id:string mosaic:bool)
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"mosaic": mosaic})
    )
    (defun WU2_Fvt|MosaicPolicy:string
        (fvt-id:string mosaic:bool membership-mode:string)
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"mosaic": mosaic, "membership-mode": membership-mode})
    )
    (defun WU_Fvt|MembershipMode:string
        (fvt-id:string membership-mode:string)
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"membership-mode": membership-mode})
    )
    (defun WU_Fvt|SplitMode:string
        (fvt-id:string split-mode:string)
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"split-mode": split-mode})
    )
    (defun WI_ScoreEntityLink:string
        (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV11.FVT|ScoreEntityLink})
        (require-capability (SECURE))
        (insert FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id) row)
    )
    (defun WU_ScoreEntityLink|Enabled:string
        (fvt-id:string score-entity-id:string enabled:bool)
        (require-capability (SECURE))
        (update FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id) {"enabled": enabled})
    )
    (defun WU_MemberCounts:string (fvt-id:string enabled-count:integer disabled-count:integer)
        (require-capability (SECURE))
        (write FVT|T|MemberCounts fvt-id
            { "enabled-count" : enabled-count
            , "disabled-count" : disabled-count
            , "fvt-id" : fvt-id })
    )
    (defun XI_BumpMemberCounts:string (fvt-id:string d-enabled:integer d-disabled:integer)
        (require-capability (SECURE))
        (let
            (
                (c:object{AcquisitionSchemasV11.FVT|MemberCounts} (UR_FVT-MC|Counts fvt-id))
            )
            (WU_MemberCounts fvt-id
                (+ (at "enabled-count" c) d-enabled)
                (+ (at "disabled-count" c) d-disabled))
        )
    )
    (defun WU_FarmTemplate:string
        (fvt-id:string row:object{AcquisitionSchemasV11.FVT|FarmTemplate})
        (require-capability (SECURE))
        (write FVT|T|FarmTemplate fvt-id row)
    )
    (defun WU_FarmTemplate|Clear:string (fvt-id:string)
        (require-capability (SECURE))
        (with-read FVT|T|FarmTemplate fvt-id { "fvt-id" := f }
            (write FVT|T|FarmTemplate fvt-id
                { "exemplar-id"       : BAR, "score-entity-type" : 0
                , "precision"         : 0,   "mx-frozen"         : 0.0
                , "mx-sleeping"       : 0.0, "mx-hibernated"     : 0.0
                , "boosted"           : false, "deb-boost"       : false
                , "fvt-id"            : f }))
    )
    (defun WU_PendingMember:string
        (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV11.FVT|PendingMember})
        (require-capability (SECURE))
        (write FVT|T|PendingMember (UCk_FarmPending fvt-id score-entity-id) row)
    )
    (defun WU_PendingMember|Clear:string (fvt-id:string score-entity-id:string)
        (require-capability (SECURE))
        (write FVT|T|PendingMember (UCk_FarmPending fvt-id score-entity-id)
            { "registrant"        : BAR, "score-entity-type" : 0
            , "swpair"            : BAR, "ghost-weight"      : 0.0
            , "fvt-id"            : fvt-id, "score-entity-id" : score-entity-id })
    )
    (defun WU_ScoreEntityLink|GhostTvlWeight:string
        (fvt-id:string score-entity-id:string ghost-tvl-weight:decimal)
        (require-capability (SECURE))
        (update FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id) {"ghost-tvl-weight": ghost-tvl-weight})
    )
    (defun WU_ScoreEntityLink|TotalLaneWeight:string
        (fvt-id:string score-entity-id:string total-lane-weight:decimal)
        (require-capability (SECURE))
        (update FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id) {"total-lane-weight": total-lane-weight})
    )
    (defun WU_ScoreEntityLink|Capture:string
        (fvt-id:string score-entity-id:string capture-units:decimal capture-weight:decimal oracle-ts:time)
        (require-capability (SECURE))
        (update FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id)
            {"capture-units": capture-units, "capture-weight": capture-weight, "oracle-ts": oracle-ts})
    )
    (defun WU_ScoreEntityLink|Delegation:string
        (fvt-id:string score-entity-id:string delegation:bool)
        (require-capability (SECURE))
        (update FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id) {"delegation": delegation})
    )
    (defun WW_MemberUserWeight:string
        (user-id:string fvt-id:string score-entity-id:string contrib-weight:decimal)
        (require-capability (SECURE))
        (write FVT|T|MemberUserWeight (UCk_MemberUserWeight user-id fvt-id score-entity-id)
            {"contrib-weight"          : contrib-weight
            ,"user-id"                 : user-id
            ,"fvt-id"                  : fvt-id
            ,"score-entity-id"         : score-entity-id})
    )
    (defun WU_MemberVault|AvailableRewards:string
        (fvt-id:string score-entity-id:string dptf-id:string available-rewards:decimal)
        (require-capability (SECURE))
        (write FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id)
            {"available-rewards"       : available-rewards
            ,"unclaimed-count"         : (UR_FVT-MV|UnclaimedCount fvt-id score-entity-id dptf-id)
            ,"dormant-claim-count"     : (UR_FVT-MV|DormantClaimCount fvt-id score-entity-id dptf-id)
            ,"fvt-id"                  : fvt-id
            ,"score-entity-id"         : score-entity-id
            ,"dptf-id"                 : dptf-id})
    )
    (defun WU_MemberVault|UnclaimedCount:string
        (fvt-id:string score-entity-id:string dptf-id:string direction:bool)
        (require-capability (SECURE))
        (let
            (
                (old-uc:integer (UR_FVT-MV|UnclaimedCount fvt-id score-entity-id dptf-id))
            )
            (write FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id)
                {"unclaimed-count"     : (if direction (+ old-uc 1) (if (> old-uc 0) (- old-uc 1) 0))
                ,"dormant-claim-count" : (UR_FVT-MV|DormantClaimCount fvt-id score-entity-id dptf-id)
                ,"available-rewards"   : (UR_FVT-MV|AvailableRewards fvt-id score-entity-id dptf-id)
                ,"fvt-id"              : fvt-id
                ,"score-entity-id"     : score-entity-id
                ,"dptf-id"             : dptf-id})
        )
    )
    (defun WW_UserPresence:string (fvt-id:string ouronet-account:string is-present:bool)
        (require-capability (SECURE))
        (write FVT|T|UserPresence (UCk_UserPresence fvt-id ouronet-account)
            {"is-present"  : is-present
            ,"fvt-id"      : fvt-id
            ,"ouronet-id"  : ouronet-account})
    )
    (defun WU_FvtForcedFixCount|Add:string (fvt-id:string dptf-id:string user-id:string n:integer)
        (require-capability (SECURE))
        (if (<= n 0)
            "no forced fixes to record"
            (write FVT|T|ForcedFixCount (UCk_ForcedFixCount fvt-id dptf-id user-id)
                {"count"    : (+ (UR_FVT-FFC|Count fvt-id dptf-id user-id) n)
                ,"fvt-id"   : fvt-id
                ,"dptf-id"  : dptf-id
                ,"user-id"  : user-id})
        )
    )
    (defun WU_FvtForcedFixCount|Zero:string (fvt-id:string dptf-id:string user-id:string)
        (require-capability (SECURE))
        (write FVT|T|ForcedFixCount (UCk_ForcedFixCount fvt-id dptf-id user-id)
            {"count"    : 0
            ,"fvt-id"   : fvt-id
            ,"dptf-id"  : dptf-id
            ,"user-id"  : user-id})
    )
    (defun WI_MultipletFamily:string
        (multiplet-family-id:string row:object{AcquisitionSchemasV11.FVT|MultipletFamily})
        (require-capability (SECURE))
        (insert FVT|T|MultipletFamily multiplet-family-id row)
    )
    (defun WW_FvtScoreEntities:string (fvt-id:string entities:[string])
        (require-capability (SECURE))
        (write FVT|T|ScoreEntities fvt-id
            {"fvt-id"   : fvt-id
            ,"entities" : entities})
    )
    (defun WW_RpsLanes:string (fvt-id:string lanes:[string])
        (require-capability (SECURE))
        (write FVT|T|RPS|Lanes fvt-id
            {"fvt-id" : fvt-id
            ,"lanes"  : lanes})
    )
    (defun WI_RpsGlobal:string
        (fvt-id:string dptf-id:string row:object{AcquisitionSchemasV11.FVT|RPS|Global})
        (require-capability (SECURE))
        (insert FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) row)
    )
    (defun WU_RpsGlobal|RewardEnabled:string
        (fvt-id:string dptf-id:string reward-enabled:bool)
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"reward-enabled": reward-enabled})
    )
    (defun WU_RpsGlobal|MinInjectAmount:string
        (fvt-id:string dptf-id:string min-inject-amount:decimal)
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"min-inject-amount": min-inject-amount})
    )
    (defun WU_RpsGlobal|CurrentRps:string
        (fvt-id:string dptf-id:string current-rps:decimal)
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"current-rps": current-rps})
    )
    (defun XI_DomOpenEpoch:integer (fvt-id:string reward-dptf-id:string)
        (require-capability (SECURE))
        (if (!= (UR_FVT-RG|RewardKind fvt-id reward-dptf-id) CT_REWARD_KIND_DOMINANCE_SPLIT)
            0
            (let
                (
                    (e:integer (+ 1 (UR_FVT-RG|Epoch fvt-id reward-dptf-id)))
                )
                (WU_RpsGlobal|Epoch fvt-id reward-dptf-id e)
                e
            )
        )
    )
    (defun XI_DomScalar:decimal (fvt-id:string)
        (let*
            (
                (ref-DOM:module{AcquisitionDominanceV4} AQP-DOM)
                (farm:bool (= (UR_FVT|FvtClass fvt-id) 0))
                (ids:[string] (if farm [] (UR_FVT|EnabledScoreEntities fvt-id)))
                (v:decimal
                    (if farm
                        (URC_FarmInjectDenominatorFresh fvt-id)
                        (ref-DOM::URC_SumMemberBoostedScores ids
                            (map (lambda (s:string) (UR_FVT-SEL|ScoreEntityType fvt-id s)) ids))))
                (floor-v:decimal (if farm CT_DOM_FARM_FLOOR 0.0))
            )
            (if (< v floor-v) CT_DOM_NO_POINT v)
        )
    )
    (defun XI_DomRecord:string
        (fvt-id:string reward-dptf-id:string score-entity-id:string epoch:integer
         g:decimal drps:decimal rps-after:decimal)
        (require-capability (SECURE))
        (if (= epoch 0)
            "not a dominance lane"
            (let
                (
                    (ref-DOM:module{AcquisitionDominanceV4} AQP-DOM)
                )
                (ref-DOM::XE_WriteEpoch fvt-id reward-dptf-id score-entity-id epoch drps
                    rps-after g)
            )
        )
    )
    (defun WU_RpsUser|BelowSettle:string
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string
         below-share:decimal last-epoch:integer)
        (require-capability (SECURE))
        (write FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id)
            (UDC_FVT|RPS|User
                (UR_FVT-RU|LastRps user-id fvt-id score-entity-id dptf-id)
                (UR_FVT-RU|PendingRewards user-id fvt-id score-entity-id dptf-id)
                last-epoch below-share
                user-id fvt-id score-entity-id dptf-id))
    )
    (defun WU_RpsGlobal|Epoch:string
        (fvt-id:string dptf-id:string epoch:integer)
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"epoch": epoch})
    )
    (defun WU_RpsGlobal|AvailableRewards:string
        (fvt-id:string dptf-id:string available-rewards:decimal)
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"available-rewards": available-rewards})
    )
    (defun WU_RpsGlobal|DormantClaimCount:string
        (fvt-id:string dptf-id:string dormant-claim-count:integer)
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id)
            {"dormant-claim-count": dormant-claim-count})
    )
    (defun WU_MemberVault|UnclaimedCountSet:string
        (fvt-id:string score-entity-id:string dptf-id:string unclaimed-count:integer)
        (require-capability (SECURE))
        (write FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id)
            {"available-rewards"   : (UR_FVT-MV|AvailableRewards fvt-id score-entity-id dptf-id)
            ,"unclaimed-count"     : unclaimed-count
            ,"dormant-claim-count" : (UR_FVT-MV|DormantClaimCount fvt-id score-entity-id dptf-id)
            ,"fvt-id"              : fvt-id
            ,"score-entity-id"     : score-entity-id
            ,"dptf-id"             : dptf-id})
    )
    (defun WU_MemberVault|DormantClaimCount:string
        (fvt-id:string score-entity-id:string dptf-id:string dormant-claim-count:integer)
        (require-capability (SECURE))
        (write FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id)
            {"available-rewards"   : (UR_FVT-MV|AvailableRewards fvt-id score-entity-id dptf-id)
            ,"unclaimed-count"     : (UR_FVT-MV|UnclaimedCount fvt-id score-entity-id dptf-id)
            ,"dormant-claim-count" : dormant-claim-count
            ,"fvt-id"              : fvt-id
            ,"score-entity-id"     : score-entity-id
            ,"dptf-id"             : dptf-id})
    )
    (defun WU_SEL|EarningUserCount:string
        (fvt-id:string score-entity-id:string earning-user-count:integer)
        (require-capability (SECURE))
        (update FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id)
            {"earning-user-count": earning-user-count})
    )
    (defun WU_RpsGlobal|UnclaimedCount:string
        (fvt-id:string dptf-id:string unclaimed-count:integer)
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"unclaimed-count": unclaimed-count})
    )
    (defun WU_RpsGlobal|ZombieRewards:string
        (fvt-id:string dptf-id:string zombie-rewards:decimal)
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"zombie-rewards": zombie-rewards})
    )
    (defun WU_RpsGlobal|RoyaltyRewards:string
        (fvt-id:string dptf-id:string royalty-rewards:decimal)
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"royalty-rewards": royalty-rewards})
    )
    (defun WU_RpsGlobal|StreamCount:string
        (fvt-id:string dptf-id:string stream-count:integer)
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"stream-count": stream-count})
    )
    (defun WU_RpsGlobal|StreamLastRelease:string
        (fvt-id:string dptf-id:string stream-last-release:time)
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"stream-last-release": stream-last-release})
    )
    (defun WU_RpsGlobal|StreamUnreleased:string
        (fvt-id:string dptf-id:string stream-unreleased:decimal)
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"stream-unreleased": stream-unreleased})
    )
    (defun WW_RpsStream:string
        (fvt-id:string dptf-id:string position:integer row:object{AcquisitionSchemasV11.FVT|RPS|Stream})
        (require-capability (SECURE))
        (write FVT|T|RPS|Stream (UCk_RpsStream fvt-id dptf-id position) row)
    )
    (defun WI_RpsMember:string
        (fvt-id:string score-entity-id:string dptf-id:string row:object{AcquisitionSchemasV11.FVT|RPS|Member})
        (require-capability (SECURE))
        (insert FVT|T|RPS|Member (UCk_RpsMember fvt-id score-entity-id dptf-id) row)
    )
    (defun WW_RpsMember:string
        (fvt-id:string score-entity-id:string dptf-id:string row:object{AcquisitionSchemasV11.FVT|RPS|Member})
        (require-capability (SECURE))
        (write FVT|T|RPS|Member (UCk_RpsMember fvt-id score-entity-id dptf-id) row)
    )
    (defun WI_RpsUser:string
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string row:object{AcquisitionSchemasV11.FVT|RPS|User})
        (require-capability (SECURE))
        (XI_2|AdoptLegWeight user-id fvt-id score-entity-id 0.0)
        (insert FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id) row)
    )
    (defun WU_RpsUser|LastRps:string
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string last-rps:decimal)
        (require-capability (SECURE))
        (let
            (
                (w:decimal (UR_FVT-RU|MirroredWeight user-id fvt-id score-entity-id))
                (virgin:bool (= w CT_WEIGHT_UNMIRRORED))
                (before:[bool]
                    (if virgin
                        [false false false]
                        (UC_LegClaimBits
                            (UR_FVT-RU|PendingRewards user-id fvt-id score-entity-id dptf-id)
                            w
                            (UR_FVT-RU|LastRps user-id fvt-id score-entity-id dptf-id)
                            (URC_FvtTier1IndexRps fvt-id score-entity-id dptf-id))))
            )
            (write FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id)
                (UDC_FVT|RPS|User last-rps (UR_FVT-RU|PendingRewards user-id fvt-id score-entity-id dptf-id)
                    (UR_FVT-RU|LastEpoch user-id fvt-id score-entity-id dptf-id)
                    (UR_FVT-RU|BelowShare user-id fvt-id score-entity-id dptf-id)
                    user-id fvt-id score-entity-id dptf-id))
            (if virgin
                "leg not mirrored yet -- no counter may move on a guessed weight"
                (XI_2|ReclassifyLeg fvt-id score-entity-id dptf-id before
                    (UC_LegClaimBits
                        (UR_FVT-RU|PendingRewards user-id fvt-id score-entity-id dptf-id)
                        w
                        last-rps
                        (URC_FvtTier1IndexRps fvt-id score-entity-id dptf-id))))
        )
    )
    (defun WU_RpsUser|Weight:string
        (user-id:string fvt-id:string score-entity-id:string weight:decimal
         reward-dptf-ids:[string])
        (require-capability (SECURE))
        (let
            (
                (w-old:decimal (UR_FVT-RU|MirroredWeight user-id fvt-id score-entity-id))
            )
            (write FVT|T|RPS|LegWeight (UCk_MemberUserWeight user-id fvt-id score-entity-id)
                {"weight": weight})
            (let
                ((w-before:decimal (if (= w-old CT_WEIGHT_UNMIRRORED) 0.0 w-old)))
                (if (= (> w-before 0.0) (> weight 0.0))
                    "earning unchanged"
                    (XIv_2|BumpFvtEarningLegs fvt-id (> weight 0.0)))
                (map
                    (lambda (rdptf:string)
                        (let
                            ((idx:decimal (URC_FvtTier1IndexRps fvt-id score-entity-id rdptf))
                             (pend:decimal
                                (UR_FVT-RU|PendingRewards user-id fvt-id score-entity-id rdptf))
                             (lrps:decimal
                                (UR_FVT-RU|LastRps user-id fvt-id score-entity-id rdptf)))
                            (XI_2|ReclassifyLeg fvt-id score-entity-id rdptf
                                (UC_LegClaimBits pend w-before lrps idx)
                                (UC_LegClaimBits pend weight lrps idx))))
                    reward-dptf-ids)
                "weight mirrored and reclassified")
        )
    )
    (defun WU_RpsUser|PendingRewards:string
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string pending-rewards:decimal)
        (require-capability (SECURE))
        (let
            (
                (w:decimal (UR_FVT-RU|MirroredWeight user-id fvt-id score-entity-id))
                (idx:decimal (URC_FvtTier1IndexRps fvt-id score-entity-id dptf-id))
                (before:[bool]
                    (UC_LegClaimBits
                        (UR_FVT-RU|PendingRewards user-id fvt-id score-entity-id dptf-id)
                        (if (= w CT_WEIGHT_UNMIRRORED) 0.0 w)
                        (UR_FVT-RU|LastRps user-id fvt-id score-entity-id dptf-id)
                        idx))
            )
            (write FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id)
                (UDC_FVT|RPS|User (UR_FVT-RU|LastRps user-id fvt-id score-entity-id dptf-id) pending-rewards
                    (UR_FVT-RU|LastEpoch user-id fvt-id score-entity-id dptf-id)
                    (UR_FVT-RU|BelowShare user-id fvt-id score-entity-id dptf-id)
                    user-id fvt-id score-entity-id dptf-id))
            (XI_2|ReclassifyLeg fvt-id score-entity-id dptf-id before
                (UC_LegClaimBits
                    pending-rewards
                    (if (= w CT_WEIGHT_UNMIRRORED) 0.0 w)
                    (UR_FVT-RU|LastRps user-id fvt-id score-entity-id dptf-id)
                    idx)))
    )
    (defun WU_AgencyFee:string (fvt-id:string score-entity-id:string operator-konto:string fee-per-mille:integer)
        (require-capability (SECURE))
        (write FVT|T|AgencyFee (UCk_ScoreEntityLink fvt-id score-entity-id)
            {"operator-konto" : operator-konto, "fee-per-mille" : fee-per-mille})
    )
    (defun WI_QualitySplit:string
        (fvt-id:string dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        (require-capability (SECURE))
        (write FVT|T|QualitySplit (UCk_RpsGlobal fvt-id dptf-id)
            {"mode"         : mode
            ,"bronze-split" : bronze-split
            ,"silver-split" : silver-split
            ,"gold-split"   : gold-split
            ,"fvt-id"       : fvt-id
            ,"dptf-id"      : dptf-id})
    )
    (defun XI_SetMosaic:string
        (fvt-id:string mosaic:bool)
        (WU2_Fvt|MosaicPolicy fvt-id mosaic CT_MEMBERSHIP_MODE_BAR)
    )
    (defun XI_SetSplitMode:string
        (fvt-id:string split-mode:string)
        (WU_Fvt|SplitMode fvt-id split-mode)
    )
    (defun XI_RotateOwnership:string
        (fvt-id:string new-owner-konto:string)
        (WU_Fvt|OwnerKonto fvt-id new-owner-konto)
    )
    (defun XI_AddScoreEntity:string
        (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (WI_ScoreEntityLink fvt-id score-entity-id
                (UDC_FVT|ScoreEntityLink score-entity-type 0 true swpair ghost-weight 0.0 false 0.0 0.0 STREAM_EPOCH fvt-id score-entity-id)
            )
            (WU_Fvt|MemberLinkCount fvt-id (+ (UR_FVT|MemberLinkCount fvt-id) 1))
            (XI_BumpMemberCounts fvt-id 1 0)
            (WW_FvtScoreEntities fvt-id
                (distinct (+ (UR_FVT|EnabledScoreEntities fvt-id) [score-entity-id])))
            (if (and (not (UR_FVT|Mosaic fvt-id)) (= (UR_FVT|MembershipMode fvt-id) CT_MEMBERSHIP_MODE_BAR))
                (WU_Fvt|MembershipMode fvt-id
                    (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                        (if (ref-SCR::UR_SCR|TripletTrueTriplet score-entity-id)
                            CT_MEMBERSHIP_MODE_TRUE_TRIPLET
                            CT_MEMBERSHIP_MODE_STANDARD_TRIPLET)
                        CT_MEMBERSHIP_MODE_SCORE))
                fvt-id)
            (if (= (UR_FVT|FvtClass fvt-id) 0)
                (WU_Fvt|TotalGhostTvlWeight fvt-id (+ (UR_FVT|TotalGhostTvlWeight fvt-id) ghost-weight))
                (WU_Fvt|TotalDebScore fvt-id
                    (+ (UR_FVT|TotalDebScore fvt-id)
                       (URC_ScoreEntityMemberDebWeight score-entity-type score-entity-id))))
        )
    )
    (defun XI_LatchFarmTemplate:string
        (fvt-id:string score-entity-type:integer score-entity-id:string)
        (require-capability (SECURE))
        (let
            (
                (f:object (URC_ScoreEntityTemplateFields score-entity-type score-entity-id))
            )
            (WU_FarmTemplate fvt-id
                { "exemplar-id"       : score-entity-id
                , "score-entity-type" : (at "score-entity-type" f)
                , "precision"         : (at "precision" f)
                , "mx-frozen"         : (at "mx-frozen" f)
                , "mx-sleeping"       : (at "mx-sleeping" f)
                , "mx-hibernated"     : (at "mx-hibernated" f)
                , "boosted"           : (at "boosted" f)
                , "deb-boost"         : (at "deb-boost" f)
                , "fvt-id"            : fvt-id })
        )
    )
    (defun XI_ClearFarmTemplate:string (fvt-id:string)
        (require-capability (SECURE))
        (WU_FarmTemplate|Clear fvt-id)
    )
    (defun XI_RegisterPending:string
        (fvt-id:string score-entity-id:string registrant:string
         score-entity-type:integer swpair:string ghost-weight:decimal)
        (require-capability (SECURE))
        (WU_PendingMember fvt-id score-entity-id
            { "registrant"        : registrant
            , "score-entity-type" : score-entity-type
            , "swpair"            : swpair
            , "ghost-weight"      : ghost-weight
            , "fvt-id"            : fvt-id
            , "score-entity-id"   : score-entity-id })
    )
    (defun XI_DropPending:string (fvt-id:string score-entity-id:string)
        (require-capability (SECURE))
        (WU_PendingMember|Clear fvt-id score-entity-id)
    )
    (defun XI_ToggleScoreEntityLink:string
        (fvt-id:string score-entity-id:string enabled:bool)
        (let
            (
                (prev-enabled:bool (UR_FVT-SEL|Enabled fvt-id score-entity-id))
                (w:decimal (UR_FVT-SEL|GhostTvlWeight fvt-id score-entity-id))
                (fvt-class:integer (UR_FVT|FvtClass fvt-id))
                (changed:bool (!= enabled prev-enabled))
                (delta:decimal
                    (if (and (= fvt-class 0) changed)
                        (if enabled w (- 0.0 w))
                        0.0
                    )
                )
                (deb-delta:decimal
                    (if (and (!= fvt-class 0) changed)
                        (let
                            (
                                (d:decimal
                                    (URC_ScoreEntityMemberDebWeight
                                        (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id) score-entity-id))
                            )
                            (if enabled d (- 0.0 d))
                        )
                        0.0
                    )
                )
            )
            (WU_ScoreEntityLink|Enabled fvt-id score-entity-id enabled)
            (if changed
                (if enabled
                    (XI_BumpMemberCounts fvt-id 1 -1)
                    (XI_BumpMemberCounts fvt-id -1 1))
                "unchanged")
            (if (!= delta 0.0)
                (WU_Fvt|TotalGhostTvlWeight fvt-id (+ (UR_FVT|TotalGhostTvlWeight fvt-id) delta))
                fvt-id
            )
            (if (!= deb-delta 0.0)
                (WU_Fvt|TotalDebScore fvt-id (+ (UR_FVT|TotalDebScore fvt-id) deb-delta))
                fvt-id
            )
            (if changed
                (WW_FvtScoreEntities fvt-id
                    (if enabled
                        (distinct (+ (UR_FVT|EnabledScoreEntities fvt-id) [score-entity-id]))
                        (filter (lambda (e:string) (!= e score-entity-id))
                            (UR_FVT|EnabledScoreEntities fvt-id))))
                "link state unchanged -- index untouched")
            (if changed
                (let
                    (
                        (n:integer (UR_FVT-SEL|EarningUserCount fvt-id score-entity-id))
                    )
                    (if (= n 0)
                        "no earning legs on this member -- nothing to reclassify"
                        (let
                            (
                                (lanes:[string] (URH_FVT-RG|EnabledRewardRows fvt-id))
                            )
                            (map
                                (lambda (lane:string)
                                    (let
                                        (
                                            (d:integer (UR_FVT-RG|DormantClaimCount fvt-id lane))
                                        )
                                        (WU_RpsGlobal|DormantClaimCount fvt-id lane
                                            (if enabled
                                                (if (> d n) (- d n) 0)
                                                (+ d n)))
                                    )
                                )
                                lanes
                            )
                            (WU_Fvt|EarningLegCount fvt-id
                                (let ((e:integer (UR_FVT|EarningLegCount fvt-id)))
                                    (if enabled (+ e n) (if (> e n) (- e n) 0))))
                        )
                    )
                )
                "link state unchanged -- counters untouched"
            )
        )
    )
    (defun XI_IssueMultipletFamily:string
        (
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
        )
        (let
            (
                (family-id:string (UCk_MultipletFamily token-0-id token-1-id token-2-id))
            )
            (WI_MultipletFamily family-id
                (UDC_FVT|MultipletFamily token-0-id token-1-id token-2-id ats-0-1-id ats-1-2-id 3 true family-id)
            )
            family-id
        )
    )
    (defun XI_AddRewardLink:string
        (fvt-id:string reward-dptf-id:string segmentation:bool reward-kind:string
         multiplet-family-id:string below-dptf-id:string above-dptf-id:string)
        (WI_RpsGlobal fvt-id reward-dptf-id
            (UDC_FVT|RPS|Global true 0.0 0.0 0 0 0.0 segmentation reward-kind multiplet-family-id 0 STREAM_EPOCH 0.0 0.0 CT_DEFAULT_MIN_INJECT 0 below-dptf-id above-dptf-id fvt-id reward-dptf-id)
        )
        (WU_Fvt|EnabledRewardCount fvt-id (+ (UR_FVT|EnabledRewardCount fvt-id) 1))
        (WW_RpsLanes fvt-id
            (distinct (+ (UR_FVT-RG|EnabledRewardLanes fvt-id) [reward-dptf-id])))
        fvt-id
    )
    (defun XI_SetMinInjectAmount:string
        (fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
        (WU_RpsGlobal|MinInjectAmount fvt-id reward-dptf-id min-inject-amount)
        fvt-id
    )
    (defun XI_ToggleRewardLink:string
        (fvt-id:string reward-dptf-id:string enabled:bool)
        (let
            (
                (prev-enabled:bool (UR_FVT-RG|RewardEnabled fvt-id reward-dptf-id))
                (count-delta:integer (if (= enabled prev-enabled) 0 (if enabled 1 -1)))
            )
            (WU_RpsGlobal|RewardEnabled fvt-id reward-dptf-id enabled)
            (WW_RpsLanes fvt-id
                (if enabled
                    (distinct (+ (UR_FVT-RG|EnabledRewardLanes fvt-id) [reward-dptf-id]))
                    (filter (lambda (l:string) (!= l reward-dptf-id))
                        (UR_FVT-RG|EnabledRewardLanes fvt-id))))
            (if (!= count-delta 0)
                (WU_Fvt|EnabledRewardCount fvt-id (+ (UR_FVT|EnabledRewardCount fvt-id) count-delta))
                fvt-id
            )
        )
    )
    (defun XI_SyncFarmGhostTvlForInject:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string)
        (if (= (UR_FVT|FvtClass fvt-id) 0)
            (XI_1|SyncFarmGhostTvlForEmployedScores (URHC_BuildInjectScorePlans fvt-id))
            (UC_EmptyOc)
        )
    )
    (defun XI_TransferRewardDptfFromVault:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (require-capability (SECURE))
        (let
            (
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (reward-kind:string (UR_FVT-RG|RewardKind fvt-id reward-dptf-id))
                (payout:decimal (URC_CollectClaimableRewards collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id))
            )
            (if (<= payout 0.0)
                (UC_EmptyOc)
                (if (and (= reward-kind CT_REWARD_KIND_MULTIPLET_BASE) (= score-entity-type CT_SCORE_ENTITY_TRIPLET))
                    (let
                        (
                            (mf-id:string (UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id))
                            (lanes:object (URC_ComputeTripletLanes collector pool-id score-entity-id))
                            (lane-b:decimal (at "lane-b" lanes))
                            (lane-s:decimal (at "lane-s" lanes))
                            (lane-g:decimal (at "lane-g" lanes))
                            (w-total:decimal (at "w-user" lanes))
                            (token-0:string (UR_FVT-MF|Token0Id mf-id))
                            (ats-01:string (UR_FVT-MF|Ats01Id mf-id))
                            (ats-12:string (UR_FVT-MF|Ats12Id mf-id))
                            (prec:integer (ref-DPTF::UR_Decimals token-0))
                            (mode:string (UR_FVT-QS|Mode fvt-id reward-dptf-id))
                            (amt-b:decimal (if (> w-total 0.0) (floor (* payout (/ lane-b w-total)) prec) 0.0))
                            (amt-s:decimal (if (> w-total 0.0) (floor (* payout (/ lane-s w-total)) prec) 0.0))
                            (amt-g:decimal (- payout (+ amt-b amt-s)))
                            (fund-sg:decimal (+ amt-s amt-g))
                        )
                        (if (= mode CT_REWARD_MODE_HETEROGENEOUS)
                            (XI_1|HeterogeneousLaneRoute patron collector fvt-id reward-dptf-id mf-id amt-b amt-s amt-g prec)
                            (if (<= fund-sg 0.0)
                                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                    [
                                        (if (> payout 0.0) (ref-TFT::C_Transfer patron AQP|SC_NAME collector token-0 payout true) (UC_EmptyOc))
                                    ]
                                    []
                                )
                                (let
                                    (
                                        (h-all:object{AutostakeV4.CoilData}
                                            (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 fund-sg))
                                        (rbt1-keep:decimal
                                            (if (> amt-s 0.0)
                                                (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 amt-s))
                                                0.0))
                                    )
                                    (let
                                        (
                                            (rbt1-id:string (at "rbt-id" h-all))
                                            (rbt1-ladder:decimal (- (at "rbt-amount" h-all) rbt1-keep))
                                            (hop1:bool (> (at "rbt-amount" h-all) 0.0))
                                            (hop2:bool
                                                (and (> rbt1-ladder 0.0)
                                                     (> (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-12 rbt1-id rbt1-ladder)) 0.0)))
                                        )
                                        (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                            [
                                                (let ((t0:decimal (if hop1 amt-b payout)))
                                                    (if (> t0 0.0) (ref-TFT::C_Transfer patron AQP|SC_NAME collector token-0 t0 true) (UC_EmptyOc)))
                                                (if hop1 (ref-ATSU::XB_Coil patron AQP|SC_NAME AQP|SC_NAME ats-01 token-0 fund-sg) (UC_EmptyOc))
                                                (let ((r1:decimal (if hop2 rbt1-keep (at "rbt-amount" h-all))))
                                                    (if (and hop1 (> r1 0.0)) (ref-TFT::C_Transfer patron AQP|SC_NAME collector rbt1-id r1 true) (UC_EmptyOc)))
                                                (if hop2 (ref-ATSU::XB_Coil patron AQP|SC_NAME collector ats-12 rbt1-id rbt1-ladder) (UC_EmptyOc))
                                            ]
                                            []
                                        )
                                    )
                                )
                            )
                        )
                    )
                    (if (= reward-kind CT_REWARD_KIND_DOMINANCE_SPLIT)
                        (XIv_1|DominanceSplitPay patron collector pool-id fvt-id score-entity-type
                            score-entity-id reward-dptf-id payout)
                        (ref-TFT::C_Transfer patron AQP|SC_NAME collector reward-dptf-id payout true)
                    )
                )
            )
        )
    )
    (defun XI_BookCollectUnclaimed:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string
         reward-dptf-id:string payout:decimal)
        (XI_1|BookCollectUnclaimed patron pool-id fvt-id score-entity-type score-entity-id reward-dptf-id payout)
    )
    (defun XI_1|BookCollectUnclaimed:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string
         reward-dptf-id:string payout:decimal)
        (let
            (
                (deb:decimal (URC_ScoreEntityUserWeight patron fvt-id pool-id score-entity-type score-entity-id))
            )
            (XI_2|AdoptLegWeight patron fvt-id score-entity-id deb)
        )
        (UC_EmptyOc)
    )
    (defun XI_SyncFvtTotalDebMirrors:object{IgnisCollectorV4.OutputCumulator}
        (pre-member-debs:[object{AcquisitionSchemasV11.FVT|MemberPreDeb}])
        (map
            (lambda (m:object{AcquisitionSchemasV11.FVT|MemberPreDeb})
                (let
                    (
                        (fvt-id:string (at "fvt-id" m))
                    )
                    (if (= (UR_FVT|FvtClass fvt-id) 0)
                        true
                        (let
                            (
                                (new-deb:decimal
                                    (URC_ScoreEntityMemberDebWeight (at "score-entity-type" m) (at "score-entity-id" m)))
                                (delta:decimal (- new-deb (at "pre-deb" m)))
                            )
                            (if (!= delta 0.0)
                                (WU_Fvt|TotalDebScore fvt-id (+ (UR_FVT|TotalDebScore fvt-id) delta))
                                true)
                        )
                    )
                )
            )
            pre-member-debs
        )
        (UC_EmptyOc)
    )
    (defun XI_SyncTripletLaneWeights:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string settle-plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (map
                (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                    (let
                        (
                            (fvt-id:string (at "fvt-id" plan))
                            (score-entity-type:integer (at "score-entity-type" plan))
                            (score-entity-id:string (at "score-entity-id" plan))
                        )
                        (if (and (= score-entity-type CT_SCORE_ENTITY_TRIPLET) (ref-SCR::UR_SCR|TripletTrueTriplet score-entity-id))
                            (let
                                (
                                    (silver-pool:string
                                        (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id)))
                                )
                                (let
                                    (
                                        (new-cw:decimal
                                            (floor (URC_TripletUserLaneWeightLive beneficiary-id silver-pool score-entity-id) CT_FVT_RPS_PREC))
                                        (old-cw:decimal (UR_FVT-MUW|ContribWeight beneficiary-id fvt-id score-entity-id))
                                    )
                                    (do
                                        (WU_ScoreEntityLink|TotalLaneWeight fvt-id score-entity-id
                                            (+ (UR_FVT-SEL|TotalLaneWeight fvt-id score-entity-id) (- new-cw old-cw)))
                                        (WW_MemberUserWeight beneficiary-id fvt-id score-entity-id new-cw)
                                    )
                                )
                            )
                            true
                        )
                    )
                )
                settle-plans
            )
        )
        (UC_EmptyOc)
    )
    (defun XI_MarkFvtPresence:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string distinct-fvts:[string])
        (map (lambda (fvt-id:string) (WW_UserPresence fvt-id beneficiary-id true)) distinct-fvts)
        (UC_EmptyOc)
    )
    (defun XI_RecomputeFvtPresence:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string distinct-fvts:[string])
        (map
            (lambda (fvt-id:string)
                (WW_UserPresence fvt-id beneficiary-id (URC_FvtUserStillPresent fvt-id beneficiary-id)))
            distinct-fvts
        )
        (UC_EmptyOc)
    )
    (defun XI_SyncFvtPresence:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string distinct-fvts:[string] direction:bool)
        (if direction
            (XI_MarkFvtPresence beneficiary-id distinct-fvts)
            (XI_RecomputeFvtPresence beneficiary-id distinct-fvts)
        )
    )
    (defun XI_RpsPreScore:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (settle-scores:[string] (at "settle-scores" settle-bundle))
                (distinct-fvts:[string] (at "distinct-fvts" settle-bundle))
                (settle-plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}] (at "settle-plans" settle-bundle))
            )
            (map
                (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                    (map (lambda (reward-dptf-id:string) (XI_ReleaseStream (at "fvt-id" plan) reward-dptf-id))
                         (at "reward-dptf-ids" plan)))
                settle-plans)
            (XI_1|SyncFarmGhostTvlForEmployedScores settle-plans)
            (map
                (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                    (do
                        (XI_1|EnsureScoreRewardRows beneficiary-id plan)
                        (XI_1|BankScorePendingRewards beneficiary-id pool-id plan)
                    )
                )
                settle-plans
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (URC_SettleStakePendingIgnis settle-scores distinct-fvts)
                AQP|SC_NAME
                trigger
                [pool-id "phase-2-rps-prelude"]
            )
        )
    )
    (defun XI_1|EnsureScoreRewardRows
        (beneficiary-id:string plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
        (let
            (
                (fvt-id:string (at "fvt-id" plan))
                (score-entity-type:integer (at "score-entity-type" plan))
                (score-entity-id:string (at "score-entity-id" plan))
                (reward-dptf-ids:[string] (at "reward-dptf-ids" plan))
            )
            (map
                (lambda (reward-dptf-id:string)
                    (if (UR_FVT-RG|RewardEnabled fvt-id reward-dptf-id)
                        (XI_2|EnsureRpsMemberRow fvt-id score-entity-id reward-dptf-id)
                        true
                    )
                )
                reward-dptf-ids
            )
        )
    )
    (defun XI_1|BankScorePendingRewards
        (beneficiary-id:string pool-id:string plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
        (let
            (
                (score-entity-type:integer (at "score-entity-type" plan))
                (score-entity-id:string (at "score-entity-id" plan))
                (fvt-id:string (at "fvt-id" plan))
                (reward-dptf-ids:[string] (at "reward-dptf-ids" plan))
            )
            (map
                (lambda (reward-dptf-id:string)
                    (if (UR_FVT-RG|RewardEnabled fvt-id reward-dptf-id)
                        (do
                            (XI_2|SettleMemberTier2 fvt-id score-entity-type score-entity-id reward-dptf-id)
                            (XI_2|BankUserTier1Pending beneficiary-id pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
                        )
                        true
                    )
                )
                reward-dptf-ids
            )
        )
    )
    (defun XI_1|SyncFarmGhostTvlForEmployedScores:object{IgnisCollectorV4.OutputCumulator}
        (score-plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}])
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            (map
                (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                    (let
                        (
                            (score-entity-type:integer (at "score-entity-type" plan))
                (score-entity-id:string (at "score-entity-id" plan))
                            (fvt-id:string (at "fvt-id" plan))
                            (reward-dptf-ids:[string] (at "reward-dptf-ids" plan))
                        )
                        (if
                            (fold (and) true
                                [
                                    (!= score-entity-id BAR)
                                    (!= fvt-id BAR)
                                    (= (UR_FVT|FvtClass fvt-id) 0)
                                    (UR_FVT-SEL|Enabled fvt-id score-entity-id)
                                    (not (UR_FVT-SEL|Delegation fvt-id score-entity-id))
                                ]
                            )
                            (let
                                (
                                    (swpair:string (UR_FVT-SEL|Swpair fvt-id score-entity-id))
                                    (W-live:decimal (ref-SWP::UR_StoaValue swpair))
                                    (W-cached:decimal (UR_FVT-SEL|GhostTvlWeight fvt-id score-entity-id))
                                )
                                (if (= W-live W-cached)
                                    true
                                    (let
                                        (
                                            (delta-W:decimal (- W-live W-cached))
                                            (S:decimal (UR_FVT|TotalGhostTvlWeight fvt-id))
                                        )
                                        (map
                                            (lambda (reward-dptf-id:string)
                                                (XI_2|SettleMemberTier2 fvt-id score-entity-type score-entity-id reward-dptf-id)
                                            )
                                            reward-dptf-ids
                                        )
                                        (WU_ScoreEntityLink|GhostTvlWeight fvt-id score-entity-id W-live)
                                        (WU_Fvt|TotalGhostTvlWeight fvt-id (+ S delta-W))
                                        true
                                    )
                                )
                            )
                            true
                        )
                    )
                )
                score-plans
            )
        )
        (UC_EmptyOc)
    )
    (defun XI_2|EnsureRpsMemberRow
        (fvt-id:string score-entity-id:string reward-dptf-id:string)
        (if (not (URC_FvtRpsMemberRowExists fvt-id score-entity-id reward-dptf-id))
            (WI_RpsMember fvt-id score-entity-id reward-dptf-id
                (UDC_FVT|RPS|Member 0.0 0.0 0.0 fvt-id score-entity-id reward-dptf-id)
            )
            true
        )
    )
    (defun XI_1|FarmSplitInject:decimal
        (fvt-id:string reward-dptf-id:string amount:decimal S:decimal
         dom-epoch:integer dom-v:decimal)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (member-ids:[string] (UR_FVT|EnabledScoreEntities fvt-id))
                (reward-prec:integer (ref-DPTF::UR_Decimals reward-dptf-id))
            )
            (fold
                (lambda (royalty-acc:decimal score-entity-id:string)
                    (do
                        (if (not (URC_FvtRpsMemberRowExists fvt-id score-entity-id reward-dptf-id))
                            (WI_RpsMember fvt-id score-entity-id reward-dptf-id
                                (UDC_FVT|RPS|Member 0.0 0.0 0.0 fvt-id score-entity-id reward-dptf-id)
                            )
                            true
                        )
                        (let
                            (
                                (score-entity-type:integer (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id))
                                (swpair:string (UR_FVT-SEL|Swpair fvt-id score-entity-id))
                                (delegation:bool (UR_FVT-SEL|Delegation fvt-id score-entity-id))
                                (w-i:decimal
                                    (if delegation
                                        (URC_MemberEffectiveCapture fvt-id score-entity-id)
                                        (URC_MemberLevel2Weight fvt-id score-entity-type score-entity-id swpair)))
                                (ideal-i:decimal
                                    (if delegation (URC_MemberEffectiveCaptureUnits fvt-id score-entity-id) w-i))
                                (member-slice:decimal (floor (/ (* amount w-i) S) reward-prec))
                                (royalty-i:decimal (floor (/ (* amount (- ideal-i w-i)) S) reward-prec))
                                (total-deb:decimal (URC_ScoreEntityMemberTier2Divisor fvt-id score-entity-type score-entity-id))
                                (operator:string (if delegation (UR_FVT-AF|Operator fvt-id score-entity-id) BAR))
                                (fee-per-mille:integer
                                    (if (fold (and) true [delegation (!= operator BAR) (> total-deb 0.0)])
                                        (UR_FVT-AF|FeePerMille fvt-id score-entity-id)
                                        0))
                                (member-slice-fee:decimal
                                    (if (> fee-per-mille 0)
                                        (floor (/ (* member-slice (dec fee-per-mille)) 1000.0) reward-prec)
                                        0.0))
                                (member-slice-net:decimal (- member-slice member-slice-fee))
                                (g-i:decimal (UR_FVT-RM|LastFarmRpsG fvt-id score-entity-id reward-dptf-id))
                                (L-i:decimal (UR_FVT-RM|MemberDebRps fvt-id score-entity-id reward-dptf-id))
                                (ptr:decimal (UR_FVT-RM|PendingMemberRewards fvt-id score-entity-id reward-dptf-id))
                                (L-i-work:decimal
                                    (if (and (> total-deb 0.0) (> ptr 0.0))
                                        (+ L-i (floor (/ ptr total-deb) CT_FVT_RPS_PREC))
                                        L-i
                                    )
                                )
                                (ptr-work:decimal
                                    (if (and (> total-deb 0.0) (> ptr 0.0)) 0.0 ptr)
                                )
                                (new-li:decimal
                                    (if (> total-deb 0.0)
                                        (+ L-i-work (floor (/ member-slice-net total-deb) CT_FVT_RPS_PREC))
                                        L-i-work
                                    )
                                )
                                (new-ptr:decimal
                                    (if (and (= total-deb 0.0) (> member-slice-net 0.0))
                                        (floor (+ ptr-work member-slice-net) reward-prec)
                                        ptr-work
                                    )
                                )
                            )
                            (WW_RpsMember fvt-id score-entity-id reward-dptf-id
                                (UDC_FVT|RPS|Member g-i new-li new-ptr fvt-id score-entity-id reward-dptf-id)
                            )
                            (XI_DomRecord fvt-id reward-dptf-id score-entity-id dom-epoch dom-v
                                (- new-li L-i) new-li)
                            (WU_MemberVault|AvailableRewards fvt-id score-entity-id reward-dptf-id
                                (+ (UR_FVT-MV|AvailableRewards fvt-id score-entity-id reward-dptf-id) member-slice)
                            )
                            (if (> member-slice-fee 0.0)
                                (WU_RpsUser|PendingRewards operator fvt-id score-entity-id reward-dptf-id
                                    (+ (UR_FVT-RU|PendingRewards operator fvt-id score-entity-id reward-dptf-id) member-slice-fee))
                                true
                            )
                            (+ royalty-acc royalty-i)
                        )
                    )
                )
                0.0
                member-ids
            )
        )
    )
    (defun XI_2|SettleMemberTier2:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (do
            (if (not (URC_FvtRpsMemberRowExists fvt-id score-entity-id reward-dptf-id))
                (WI_RpsMember fvt-id score-entity-id reward-dptf-id
                    (UDC_FVT|RPS|Member 0.0 0.0 0.0 fvt-id score-entity-id reward-dptf-id)
                )
                true
            )
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (fvt-class:integer (UR_FVT|FvtClass fvt-id))
                    (G:decimal (UR_FVT-RG|CurrentRps fvt-id reward-dptf-id))
                    (g-i:decimal (UR_FVT-RM|LastFarmRpsG fvt-id score-entity-id reward-dptf-id))
                    (total-deb:decimal (URC_ScoreEntityMemberTier2Divisor fvt-id score-entity-type score-entity-id))
                    (L-i:decimal (UR_FVT-RM|MemberDebRps fvt-id score-entity-id reward-dptf-id))
                    (ptr:decimal (UR_FVT-RM|PendingMemberRewards fvt-id score-entity-id reward-dptf-id))
                    (reward-prec:integer (ref-DPTF::UR_Decimals reward-dptf-id))
                    (L-i-work:decimal
                        (if (and (> total-deb 0.0) (> ptr 0.0))
                            (+ L-i (floor (/ ptr total-deb) CT_FVT_RPS_PREC))
                            L-i
                        )
                    )
                    (ptr-work:decimal
                        (if (and (> total-deb 0.0) (> ptr 0.0)) 0.0 ptr)
                    )
                )
                (if (= G g-i)
                    (if (and (> total-deb 0.0) (> ptr 0.0))
                        (WW_RpsMember fvt-id score-entity-id reward-dptf-id
                            (UDC_FVT|RPS|Member g-i L-i-work ptr-work fvt-id score-entity-id reward-dptf-id)
                        )
                        true
                    )
                    (let
                        (
                            (weight:decimal (URC_ScoreEntityMemberWeight fvt-id score-entity-type score-entity-id))
                            (earned:decimal (floor (* weight (- G g-i)) CT_FVT_RPS_PREC))
                            (new-li:decimal
                                (if (> total-deb 0.0)
                                    (+ L-i-work (floor (/ earned total-deb) CT_FVT_RPS_PREC))
                                    L-i-work
                                )
                            )
                            (new-ptr:decimal
                                (if (and (= total-deb 0.0) (> earned 0.0))
                                    (floor (+ ptr-work earned) reward-prec)
                                    ptr-work
                                )
                            )
                        )
                        (WW_RpsMember fvt-id score-entity-id reward-dptf-id
                            (UDC_FVT|RPS|Member G new-li new-ptr fvt-id score-entity-id reward-dptf-id)
                        )
                        (WU_MemberVault|AvailableRewards fvt-id score-entity-id reward-dptf-id
                            (+ (UR_FVT-MV|AvailableRewards fvt-id score-entity-id reward-dptf-id) earned)
                        )
                    )
                )
            )
            (UC_EmptyOc)
        )
    )
    (defun URC_BelowShareOfPayout:decimal
        (user-id:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string payout:decimal)
        (let
            (
                (lane-epoch:integer (UR_FVT-RG|Epoch fvt-id reward-dptf-id))
            )
            (if (= lane-epoch 0)
                0.0
                (let*
                    (
                        (ref-DOM:module{AcquisitionDominanceV4} AQP-DOM)
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                        (scope:string (if (= (UR_FVT|FvtClass fvt-id) 0) score-entity-id BAR))
                        (raw:decimal
                            (+ (UR_FVT-RU|BelowShare user-id fvt-id score-entity-id reward-dptf-id)
                               (ref-DOM::URC_BelowShare fvt-id reward-dptf-id scope
                                   (UR_FVT-RU|LastEpoch user-id fvt-id score-entity-id reward-dptf-id)
                                   lane-epoch
                                   (URC_UserDominanceFigure user-id pool-id fvt-id score-entity-type score-entity-id)
                                   (URC_ScoreEntityUserWeight user-id fvt-id pool-id score-entity-type score-entity-id)
                                   (ref-DOM::URC_UserDominanceFactor user-id)
                                   (ref-DPTF::UR_Decimals reward-dptf-id))))
                    )
                    (if (> raw payout) payout raw)
                )
            )
        )
    )
    (defun XIv_1|DominanceSplitPay:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string payout:decimal)
        (require-capability (SECURE))
        (let*
            (
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DOM:module{AcquisitionDominanceV4} AQP-DOM)
                (below:string (UR_FVT-RG|BelowDptfId fvt-id reward-dptf-id))
                (above:string (UR_FVT-RG|AboveDptfId fvt-id reward-dptf-id))
                (prec:integer (ref-DPTF::UR_Decimals reward-dptf-id))
                (m:decimal (ref-DOM::URC_UserEliteMultiplier collector))
                (own:decimal
                    (URC_UserOwnClaimable collector pool-id fvt-id score-entity-type
                        score-entity-id reward-dptf-id))
                (own-above:decimal
                    (- own (URC_BelowShareOfPayout collector pool-id fvt-id score-entity-type
                               score-entity-id reward-dptf-id own)))
                (above-base:decimal (if (> own-above payout) payout own-above))
                (raw-base:decimal (- payout above-base))
                (raw:decimal (floor (* raw-base m) prec))
                (above-amt:decimal (floor (* above-base m) prec))
            )
            (enforce (or (<= payout 0.0) (> raw 0.0))
                "A DOMINANCE_SPLIT lane cannot pay the ABOVE token alone -- raw-base is zero on a \
                \ positive payout, which means this leg's below-share bookkeeping is broken, not \
                \ that the collector is wholly above their Dominance Point (arithmetically \
                \ impossible). Repair the leg's below-share; do not bypass this.")
            (ref-DOM::XE_BumpMint reward-dptf-id payout
                (- (+ raw above-amt) payout) raw above-amt)
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-DPTF::C_Burn patron AQP|SC_NAME reward-dptf-id payout)
                    (if (> raw 0.0) (ref-DPTF::C_Mint patron AQP|SC_NAME below raw false) (UC_EmptyOc))
                    (if (> raw 0.0) (ref-TFT::C_Transfer patron AQP|SC_NAME collector below raw true) (UC_EmptyOc))
                    (if (> above-amt 0.0) (ref-DPTF::C_Mint patron AQP|SC_NAME above above-amt false) (UC_EmptyOc))
                    (if (> above-amt 0.0) (ref-TFT::C_Transfer patron AQP|SC_NAME collector above above-amt true) (UC_EmptyOc))
                ]
                []
            )
        )
    )
    (defun XI_DomBankBelow:string
        (user-id:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string new-pending:decimal)
        (let
            (
                (lane-epoch:integer (UR_FVT-RG|Epoch fvt-id reward-dptf-id))
            )
            (if (= lane-epoch 0)
                "not a dominance lane"
                (WU_RpsUser|BelowSettle user-id fvt-id score-entity-id reward-dptf-id
                    (URC_BelowShareOfPayout user-id pool-id fvt-id score-entity-type
                        score-entity-id reward-dptf-id new-pending)
                    lane-epoch)
            )
        )
    )
    (defun XI_2|BankUserTier1Pending:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (do
            (let
                (
                    (deb-old:decimal (URC_ScoreEntityUserWeight beneficiary-id fvt-id pool-id score-entity-type score-entity-id))
                    (new-pending:decimal (URC_UserTier1AvailableRewards beneficiary-id fvt-id score-entity-id reward-dptf-id deb-old))
                )
                (WU_RpsUser|PendingRewards beneficiary-id fvt-id score-entity-id reward-dptf-id new-pending)
                (XI_DomBankBelow beneficiary-id pool-id fvt-id score-entity-type score-entity-id
                    reward-dptf-id new-pending)
            )
            (UC_EmptyOc)
        )
    )
    (defun XI_FixUserMemberDeb:object{IgnisCollectorV4.OutputCumulator}
        (user-id:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (require-capability (SECURE))
        (XI_FixUserMemberDebIn user-id fvt-id score-entity-type score-entity-id (URH_FVT-RG|EnabledRewardRows fvt-id))
    )
    (defun XI_FixUserMemberDebIn:object{IgnisCollectorV4.OutputCumulator}
        (user-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-rows:[string])
        (require-capability (SECURE))
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (triplet:bool (= score-entity-type CT_SCORE_ENTITY_TRIPLET))
                (bronze-id:string (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET) (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id) score-entity-id))
                (silver-id:string (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET) (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id) score-entity-id))
                (golden-id:string (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET) (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id) score-entity-id))
                (member-pool:string (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id))
            )
            (if (URC_FvtMemberDebNeedsFix fvt-id user-id score-entity-type score-entity-id)
                (let
                    (
                        (pre-member-debs:[object{AcquisitionSchemasV11.FVT|MemberPreDeb}]
                            [ {"fvt-id"            : fvt-id
                              ,"score-entity-type" : score-entity-type
                              ,"score-entity-id"   : score-entity-id
                              ,"pre-deb"           : (URC_ScoreEntityMemberDebWeight score-entity-type score-entity-id)} ])
                    )
                    (map
                        (lambda (rdptf:string)
                            (do
                                (XI_2|BankUserTier1Pending user-id member-pool fvt-id score-entity-type score-entity-id rdptf)
                                (WU_RpsUser|LastRps user-id fvt-id score-entity-id rdptf
                                    (URC_FvtTier1IndexRps fvt-id score-entity-id rdptf))))
                        reward-rows)
                    (if triplet
                        (map
                            (lambda (sid:string) (ref-SCR::XE_RefreshUserScoreDeb user-id (ref-SCR::UR_SCR|ScoreAqpoolLink sid) sid))
                            [ bronze-id silver-id golden-id ])
                        (ref-SCR::XE_RefreshUserScoreDeb user-id member-pool score-entity-id))
                    (WU_RpsUser|Weight user-id fvt-id score-entity-id
                        (URC_ScoreEntityUserWeight user-id fvt-id member-pool
                            score-entity-type score-entity-id)
                        reward-rows)
                    (XI_SyncFvtTotalDebMirrors pre-member-debs)
                    (if (and triplet (ref-SCR::UR_SCR|TripletTrueTriplet score-entity-id))
                        (XI_SyncTripletLaneWeights user-id
                            [(UDC_FVT|SettleScorePlan score-entity-type score-entity-id fvt-id [])])
                        (UC_EmptyOc))
                )
                (UC_EmptyOc)
            )
        )
    )
    (defun XI_SweepRecomputeUserMember:object{IgnisCollectorV4.OutputCumulator}
        (user-id:string fvt-id:string score-entity-type:integer score-entity-id:string swept-boost-class-id:string)
        (require-capability (SECURE))
        (XI_SweepRecomputeUserMemberIn user-id fvt-id score-entity-type score-entity-id swept-boost-class-id (URH_FVT-RG|EnabledRewardRows fvt-id))
    )
    (defun XI_SweepRecomputeUserMemberIn:object{IgnisCollectorV4.OutputCumulator}
        (user-id:string fvt-id:string score-entity-type:integer score-entity-id:string swept-boost-class-id:string reward-rows:[string])
        (require-capability (SECURE))
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (triplet:bool (= score-entity-type CT_SCORE_ENTITY_TRIPLET))
                (triplet-true:bool (and (= score-entity-type CT_SCORE_ENTITY_TRIPLET) (ref-SCR::UR_SCR|TripletTrueTriplet score-entity-id)))
                (silver-id:string (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET) (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id) score-entity-id))
                (member-pool:string (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id))
            )
            (map
                (lambda (rdptf:string)
                    (do
                        (XI_2|BankUserTier1Pending user-id member-pool fvt-id score-entity-type score-entity-id rdptf)
                        (WU_RpsUser|LastRps user-id fvt-id score-entity-id rdptf
                            (URC_FvtTier1IndexRps fvt-id score-entity-id rdptf))))
                reward-rows)
            (ref-ANK::XE_RecomputeUserBoostAggregates user-id [swept-boost-class-id])
            (let
                (
                    (pre-member-debs:[object{AcquisitionSchemasV11.FVT|MemberPreDeb}]
                        [ {"fvt-id"            : fvt-id
                          ,"score-entity-type" : score-entity-type
                          ,"score-entity-id"   : score-entity-id
                          ,"pre-deb"           : (URC_ScoreEntityMemberDebWeight score-entity-type score-entity-id)} ])
                )
                (if triplet
                    (map
                        (lambda (sid:string) (ref-SCR::XE_RefreshUserScoreDeb user-id (ref-SCR::UR_SCR|ScoreAqpoolLink sid) sid))
                        [ (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id) silver-id (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id) ])
                    (ref-SCR::XE_RefreshUserScoreDeb user-id member-pool score-entity-id))
                (WU_RpsUser|Weight user-id fvt-id score-entity-id
                    (URC_ScoreEntityUserWeight user-id fvt-id member-pool
                        score-entity-type score-entity-id)
                    reward-rows)
                (XI_SyncFvtTotalDebMirrors pre-member-debs)
                (if triplet-true
                    (XI_SyncTripletLaneWeights user-id
                        [(UDC_FVT|SettleScorePlan score-entity-type score-entity-id fvt-id [])])
                    true)
            )
            (UC_EmptyOc)
        )
    )
    (defun XI_FixUserFvtDebIn:object{IgnisCollectorV4.OutputCumulator}
        (user-id:string fvt-id:string members:[string] reward-rows:[string])
        (require-capability (SECURE))
        (map
            (lambda (member-id:string)
                (XI_FixUserMemberDebIn user-id fvt-id (UR_FVT-SEL|ScoreEntityType fvt-id member-id) member-id reward-rows))
            members)
        (UC_EmptyOc)
    )
    (defun XI_FixUserFvtDeb:object{IgnisCollectorV4.OutputCumulator}
        (user-id:string fvt-id:string)
        (require-capability (SECURE))
        (XI_FixUserFvtDebIn user-id fvt-id (UR_FVT|EnabledScoreEntities fvt-id) (URH_FVT-RG|EnabledRewardRows fvt-id))
    )
    (defun XI_FixUserFvtDebPenalized:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string reward-dptf-id:string user-id:string)
        (require-capability (SECURE))
        (XI_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id user-id (UR_FVT|EnabledScoreEntities fvt-id) (URH_FVT-RG|EnabledRewardRows fvt-id))
    )
    (defun XI_FixUserFvtDebPenalizedIn:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string reward-dptf-id:string user-id:string members:[string] reward-rows:[string])
        (require-capability (SECURE))
        (let
            (
                (n:integer (URC_FvtUserStaleMemberCountIn fvt-id user-id members))
            )
            (XI_FixUserFvtDebIn user-id fvt-id members reward-rows)
            (WU_FvtForcedFixCount|Add fvt-id reward-dptf-id user-id n)
            (UC_EmptyOc)
        )
    )
    (defun XI_DistributeInjectAmount:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string reward-dptf-id:string amount:decimal)
        (require-capability (SECURE))
        (let
            (
                (zombie:decimal (UR_FVT-RG|ZombieRewards fvt-id reward-dptf-id))
                (denominator:decimal (URC_InjectDenominatorFresh fvt-id))
            )
            (if (> denominator 0.0)
                (let*
                    (
                        (eff:decimal (+ amount zombie))
                        (dom-epoch:integer (XI_DomOpenEpoch fvt-id reward-dptf-id))
                        (dom-v:decimal (if (= dom-epoch 0) 0.0 (XI_DomScalar fvt-id)))
                    )
                    (let
                        (
                            (royalty:decimal
                                (if (= (UR_FVT|FvtClass fvt-id) 0)
                                    (XI_1|FarmSplitInject fvt-id reward-dptf-id eff denominator dom-epoch dom-v)
                                    (let
                                        (
                                            (gained:decimal (UC_ComputeInjectGainedRps eff denominator))
                                            (old-g:decimal (UR_FVT-RG|CurrentRps fvt-id reward-dptf-id))
                                        )
                                        (WU_RpsGlobal|CurrentRps fvt-id reward-dptf-id (+ old-g gained))
                                        (XI_DomRecord fvt-id reward-dptf-id BAR dom-epoch dom-v
                                            gained (+ old-g gained))
                                        0.0)
                                )
                            )
                        )
                        (WU_RpsGlobal|AvailableRewards fvt-id reward-dptf-id
                            (+ (UR_FVT-RG|AvailableRewards fvt-id reward-dptf-id) (- eff royalty)))
                        (if (> royalty 0.0)
                            (WU_RpsGlobal|RoyaltyRewards fvt-id reward-dptf-id
                                (+ (UR_FVT-RG|RoyaltyRewards fvt-id reward-dptf-id) royalty))
                            "no royalty")
                        (if (> zombie 0.0)
                            (WU_RpsGlobal|ZombieRewards fvt-id reward-dptf-id 0.0)
                            "no escrow to clear")
                    )
                )
                (WU_RpsGlobal|ZombieRewards fvt-id reward-dptf-id (+ zombie amount))
            )
            (UC_EmptyOc)
        )
    )
    (defun XI_ReleaseStream:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string reward-dptf-id:string)
        (require-capability (SECURE))
        (let
            (
                (count:integer (UR_FVT-RG|StreamCount fvt-id reward-dptf-id))
            )
            (if (= count 0)
                (UC_EmptyOc)                                        
                (let*
                    (
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                        (now:time (at "block-time" (chain-data)))
                        (last:time (UR_FVT-RG|StreamLastRelease fvt-id reward-dptf-id))
                        (reward-dec:integer (ref-DPTF::UR_Decimals reward-dptf-id))
                        (walk:object
                            (fold
                                (lambda (acc:object idx:integer)
                                    (let*
                                        (
                                            (s:object{AcquisitionSchemasV11.FVT|RPS|Stream} (UR_FVT-RS|Stream fvt-id reward-dptf-id idx))
                                            (remaining:decimal (- (at "amount" s) (at "released" s)))
                                            (finished:bool (>= now (at "finish" s)))
                                            (rel:decimal
                                                (if finished
                                                    remaining                             
                                                    (let
                                                        (
                                                            (by-rate:decimal (floor (* (at "rate" s) (diff-time now last)) reward-dec))
                                                        )
                                                        (if (> by-rate remaining) remaining by-rate)
                                                    )))
                                        )
                                        { "total" : (+ (at "total" acc) rel)
                                        , "keep"  :
                                            (if finished
                                                (at "keep" acc)                           
                                                (+ (at "keep" acc)
                                                   [ (UDC_FVT|RPS|Stream (at "rate" s) (at "finish" s) (at "amount" s)
                                                        (+ (at "released" s) rel) fvt-id reward-dptf-id idx) ]))
                                        }
                                    )
                                )
                                { "total" : 0.0, "keep" : [] }
                                (enumerate 1 count)
                            )
                        )
                        (total:decimal (at "total" walk))
                        (survivors:[object{AcquisitionSchemasV11.FVT|RPS|Stream}] (at "keep" walk))
                        (k:integer (length survivors))
                    )
                    (if (> total 0.0) (XI_DistributeInjectAmount fvt-id reward-dptf-id total) (UC_EmptyOc))
                    (if (> total 0.0) (XI_2|RestoreUnclaimedFromCounts fvt-id reward-dptf-id) (UC_EmptyOc))
                    (if (> k 0)
                        (map
                            (lambda (i:integer)
                                (let
                                    (
                                        (r:object{AcquisitionSchemasV11.FVT|RPS|Stream} (at i survivors))
                                    )
                                    (WW_RpsStream fvt-id reward-dptf-id (+ i 1)
                                        (UDC_FVT|RPS|Stream (at "rate" r) (at "finish" r) (at "amount" r)
                                            (at "released" r) fvt-id reward-dptf-id (+ i 1)))
                                ))
                            (enumerate 0 (- k 1)))
                        "no survivors")
                    (WU_RpsGlobal|StreamCount fvt-id reward-dptf-id k)
                    (WU_RpsGlobal|StreamUnreleased fvt-id reward-dptf-id
                        (- (UR_FVT-RG|StreamUnreleased fvt-id reward-dptf-id) total))
                    (WU_RpsGlobal|StreamLastRelease fvt-id reward-dptf-id now)
                    (UC_EmptyOc)
                )
            )
        )
    )
    (defun XI_FvtInjectCore:object{IgnisCollectorV4.OutputCumulator}
        (op-key:string patron:string injector:string fvt-id:string reward-dptf-id:string amount:decimal)
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (owner-konto:string (UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (XI_ReleaseStream fvt-id reward-dptf-id)
                    (XI_2|UnstaleAgencyFees fvt-id)
                    (ref-TFT::C_Transfer patron injector AQP|SC_NAME reward-dptf-id amount true)
                    (let*
                        (
                            (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                            (owed:integer (UR_FVT-RG|UnclaimedCount fvt-id reward-dptf-id))
                            (pot:decimal (UR_FVT-RG|AvailableRewards fvt-id reward-dptf-id))
                            (held:decimal (ref-DPTF::UR_AccountSupply reward-dptf-id AQP|SC_NAME))
                            (stray:decimal
                                (if (= owed 0)
                                    (if (> pot held) held pot)
                                    0.0))
                        )
                        (let
                            (
                                (oc:object{IgnisCollectorV4.OutputCumulator}
                                    (XI_DistributeInjectAmount fvt-id reward-dptf-id
                                        (+ amount stray)))
                            )
                            (if (> stray 0.0)
                                (WU_RpsGlobal|AvailableRewards fvt-id reward-dptf-id
                                    (- (UR_FVT-RG|AvailableRewards fvt-id reward-dptf-id) stray))
                                "no stray on this lane")
                            oc
                        )
                    )
                    (XI_2|RestoreUnclaimedFromCounts fvt-id reward-dptf-id)
                    (URCi_Inject op-key fvt-id [fvt-id reward-dptf-id (format "{}" [amount])])
                ]
                []
            )
        )
    )
    (defun XIv_FvtAddStream:object{IgnisCollectorV4.OutputCumulator}
        (op-key:string patron:string injector:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (owner-konto:string (UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (let
                (
                    (drip-oc:object{IgnisCollectorV4.OutputCumulator} (XI_ReleaseStream fvt-id reward-dptf-id))
                )
                (enforce (< (UR_FVT-RG|StreamCount fvt-id reward-dptf-id) (URC_MaxStreamLanes owner-konto))
                    "FVT|Stream: stream slots full for this owner's Elite tier — use a direct (instant) inject")
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        drip-oc
                        (ref-TFT::C_Transfer patron injector AQP|SC_NAME reward-dptf-id amount true)
                        (let*
                            (
                                (count:integer (UR_FVT-RG|StreamCount fvt-id reward-dptf-id))
                                (now:time (at "block-time" (chain-data)))
                                (new-pos:integer (+ count 1))
                            )
                            (WW_RpsStream fvt-id reward-dptf-id new-pos
                                (UDC_FVT|RPS|Stream (/ amount (dec duration)) (add-time now duration) amount 0.0
                                    fvt-id reward-dptf-id new-pos))
                            (WU_RpsGlobal|StreamCount fvt-id reward-dptf-id new-pos)
                            (WU_RpsGlobal|StreamUnreleased fvt-id reward-dptf-id
                                (+ (UR_FVT-RG|StreamUnreleased fvt-id reward-dptf-id) amount))
                            (WU_RpsGlobal|StreamLastRelease fvt-id reward-dptf-id now)
                            (UC_EmptyOc)
                        )
                        (URCi_Inject op-key fvt-id [fvt-id reward-dptf-id (format "{}" [amount])])
                    ]
                    []
                )
            )
        )
    )
    (defun XI_FvtSweepRecomputeChunk:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string score-entity-id:string swept-boost-class-id:string users:[string])
        (require-capability (SECURE))
        (let
            (
                (reward-rows:[string] (URH_FVT-RG|EnabledRewardRows fvt-id))
            )
            (map (lambda (d:string) (XI_ReleaseStream fvt-id d)) reward-rows)
            (map
                (lambda (u:string)
                    (XI_SweepRecomputeUserMemberIn u fvt-id (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id) score-entity-id swept-boost-class-id reward-rows))
                users)
        )
        (UC_EmptyOc)
    )
    (defun XI_FvtSweepRecomputeWindow:integer
        (score-ids:[string] boost-class-id:string win-lo:integer win-hi:integer)
        (require-capability (SECURE))
        (at "processed"
            (fold
                (lambda (acc:object sid:string)
                    (let
                        (
                            (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                            (seen-before:integer (at "seen" acc))
                            (fvt:string (ref-SCR::UR_SCR|ScoreFvtLink sid))
                            (member:string
                                (if (ref-SCR::UR_SCR|ScoreTriplet sid) (ref-SCR::UR_SCR|ScoreTripletId sid) sid))
                        )
                        (let
                            (
                                (users:[string] (URH_FvtPresentUsers fvt))
                            )
                            (let
                                (
                                    (seen-after:integer (+ seen-before (length users)))
                                    (lo:integer (if (> win-lo seen-before) win-lo seen-before))
                                )
                                (let
                                    (
                                        (hi:integer (if (< win-hi seen-after) win-hi seen-after))
                                    )
                                    (if (> hi lo)
                                        (let
                                            (
                                                (slice:[string] (take (- hi lo) (drop (- lo seen-before) users)))
                                            )
                                            (XI_FvtSweepRecomputeChunk fvt member boost-class-id slice)
                                            {
                                            "seen"
                                            :
                                            seen-after,
                                            "processed"
                                            :
                                            (+ (at "processed" acc) (length slice))
                                            }
                                        )
                                        {"seen": seen-after, "processed": (at "processed" acc)})
                                )
                            )
                        )
                    ))
                {"seen": 0, "processed": 0}
                score-ids))
    )
    (defun URHC_LaneCountersCoherent:object (fvt-id:string dptf-id:string)
        (let*
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (us:[string] (URH_FvtPresentUsers fvt-id))
                (rows:[object]
                    (fold (+) []
                        (map
                            (lambda (p:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                                (let*
                                    (
                                        (st:integer (at "score-entity-type" p))
                                        (sid:string (at "score-entity-id" p))
                                        (silver:string
                                            (if (= st CT_SCORE_ENTITY_TRIPLET)
                                                (ref-SCR::UR_SCR|TripletSilverScoreId sid) sid))
                                        (pool:string (ref-SCR::UR_SCR|ScoreAqpoolLink silver))
                                        (idx:decimal (URC_FvtTier1IndexRps fvt-id sid dptf-id))
                                    )
                                    (map
                                        (lambda (u:string)
                                            (let
                                                (
                                                    (live:decimal
                                                        (URC_ScoreEntityUserWeight u fvt-id pool st sid))
                                                    (mir:decimal
                                                        (UR_FVT-RU|MirroredWeight u fvt-id sid))
                                                )
                                                {"bits": (UC_LegClaimBits
                                                            (UR_FVT-RU|PendingRewards u fvt-id sid dptf-id)
                                                            live
                                                            (UR_FVT-RU|LastRps u fvt-id sid dptf-id)
                                                            idx)
                                                ,"unmirrored": (= mir CT_WEIGHT_UNMIRRORED)
                                                ,"drift": (and (!= mir CT_WEIGHT_UNMIRRORED) (!= mir live))}))
                                        us)))
                            (URHC_BuildInjectScorePlans fvt-id))))
                (d-unclaimed:integer (length (filter (lambda (r:object) (at 0 (at "bits" r))) rows)))
                (d-earning:integer   (length (filter (lambda (r:object) (at 1 (at "bits" r))) rows)))
                (d-dormant:integer   (length (filter (lambda (r:object) (at 2 (at "bits" r))) rows)))
                (s-unclaimed:integer (UR_FVT-RG|UnclaimedCount fvt-id dptf-id))
                (s-earning:integer   (UR_FVT|EarningLegCount fvt-id))
                (s-dormant:integer   (UR_FVT-RG|DormantClaimCount fvt-id dptf-id))
            )
            {"derived-unclaimed" : d-unclaimed
            ,"derived-earning"   : d-earning
            ,"derived-dormant"   : d-dormant
            ,"stored-unclaimed"  : s-unclaimed
            ,"stored-earning"    : s-earning
            ,"stored-dormant"    : s-dormant
            ,"unmirrored"        : (length (filter (lambda (r:object) (at "unmirrored" r)) rows))
            ,"mirror-drift"      : (length (filter (lambda (r:object) (at "drift" r)) rows))
            ,"legs"              : (length rows)
            ,"coherent"          : (fold (and) true
                                     [ (= d-unclaimed s-unclaimed)
                                       (= d-earning s-earning)
                                       (= d-dormant s-dormant) ])}
        )
    )
    (defun UR_FVT-RU|MirroredWeight:decimal
        (user-id:string fvt-id:string score-entity-id:string)
        (with-default-read FVT|T|RPS|LegWeight
            (UCk_MemberUserWeight user-id fvt-id score-entity-id)
            {"weight": CT_WEIGHT_UNMIRRORED}
            {"weight" := w}
            w)
    )
    (defun UC_LegClaimBits:[bool]
        (pending:decimal weight:decimal last-rps:decimal index-rps:decimal)
        [ (or (> pending 0.0) (and (> weight 0.0) (< last-rps index-rps)))
          (> weight 0.0)
          (and (> pending 0.0) (<= weight 0.0)) ]
    )
    (defun XI_2|AdoptLegWeight:string
        (user-id:string fvt-id:string score-entity-id:string weight:decimal)
        (require-capability (SECURE))
        (if (= (UR_FVT-RU|MirroredWeight user-id fvt-id score-entity-id)
               CT_WEIGHT_UNMIRRORED)
            (write FVT|T|RPS|LegWeight (UCk_MemberUserWeight user-id fvt-id score-entity-id)
                {"weight": weight})
            "already mirrored -- adoption is one-shot per leg")
    )
    (defun XI_2|ReclassifyLeg:string
        (fvt-id:string score-entity-id:string dptf-id:string before:[bool] after:[bool])
        (require-capability (SECURE))
        (let
            (
                (c0:bool (at 0 before)) (c1:bool (at 0 after))
                (e0:bool (at 1 before)) (e1:bool (at 1 after))
                (d0:bool (at 2 before)) (d1:bool (at 2 after))
            )
            (do
                (if (= c0 c1)
                    "claimable unchanged"
                    (do
                        (XIv_2|BumpRpsGlobalUnclaimed fvt-id dptf-id c1)
                        (WU_MemberVault|UnclaimedCount fvt-id score-entity-id dptf-id c1)))
                (if (= d0 d1)
                    "dormant unchanged"
                    (do
                        (XIv_2|BumpRpsGlobalDormant fvt-id dptf-id d1)
                        (XIv_2|BumpMemberVaultDormant fvt-id score-entity-id dptf-id d1)))
                "reclassified"
            )
        )
    )
    (defun XIv_2|BumpFvtEarningLegs (fvt-id:string direction:bool)
        (let
            (
                (old-c:integer (UR_FVT|EarningLegCount fvt-id))
            )
            (enforce (or direction (> old-c 0))
                "earning-leg-count underflow -- a leg was un-booked twice, or a write to \
                \ FVT|T|RPS|User bypassed XI_2|ReclassifyLeg")
            (WU_Fvt|EarningLegCount fvt-id
                (if direction (+ old-c 1) (- old-c 1)))
        )
    )
    (defun XI_2|BumpSelEarningUsers (fvt-id:string score-entity-id:string direction:bool)
        (let
            (
                (old-c:integer (UR_FVT-SEL|EarningUserCount fvt-id score-entity-id))
            )
            (WU_SEL|EarningUserCount fvt-id score-entity-id
                (if direction (+ old-c 1) (if (> old-c 0) (- old-c 1) 0)))
        )
    )
    (defun XIv_2|BumpRpsGlobalDormant (fvt-id:string reward-dptf-id:string direction:bool)
        (let
            (
                (old-c:integer (UR_FVT-RG|DormantClaimCount fvt-id reward-dptf-id))
            )
            (enforce (or direction (> old-c 0))
                "dormant-claim-count underflow -- see XIv_2|BumpFvtEarningLegs")
            (WU_RpsGlobal|DormantClaimCount fvt-id reward-dptf-id
                (if direction (+ old-c 1) (- old-c 1)))
        )
    )
    (defun XIv_2|BumpMemberVaultDormant
        (fvt-id:string score-entity-id:string reward-dptf-id:string direction:bool)
        (let
            (
                (old-c:integer (UR_FVT-MV|DormantClaimCount fvt-id score-entity-id reward-dptf-id))
            )
            (enforce (or direction (> old-c 0))
                "member dormant-claim-count underflow -- see XIv_2|BumpFvtEarningLegs")
            (WU_MemberVault|DormantClaimCount fvt-id score-entity-id reward-dptf-id
                (if direction (+ old-c 1) (- old-c 1)))
        )
    )
    (defun XI_2|RestoreUnclaimedFromCounts:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string reward-dptf-id:string)
        (let
            (
                (restored:integer
                    (+ (UR_FVT|EarningLegCount fvt-id)
                       (UR_FVT-RG|DormantClaimCount fvt-id reward-dptf-id)))
                (stored:integer (UR_FVT-RG|UnclaimedCount fvt-id reward-dptf-id))
            )
            (if (and (= restored 0) (> stored 0))
                (format "unclaimed-count left at {} -- S1 counters not yet repaired on {}|{}"
                    [stored fvt-id reward-dptf-id])
                (WU_RpsGlobal|UnclaimedCount fvt-id reward-dptf-id restored))
        )
        (UC_EmptyOc)
    )
    (defun XI_2|UnstaleAgencyFees:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string)
        (let*
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (members:[string] (UR_FVT|EnabledScoreEntities fvt-id))
                (repaired:[string]
                    (filter (lambda (x:string) (!= x BAR))
                        (map
                            (lambda (m:string)
                                (let
                                    (
                                        (op:string (UR_FVT-AF|Operator fvt-id m))
                                    )
                                    (if (= op BAR)
                                        BAR
                                        (let*
                                            (
                                                (stored:integer (UR_FVT-AF|FeePerMille fvt-id m))
                                                (legal:integer
                                                    (UC_AgencyFeeLegalValue
                                                        (ref-DALOS::UR_Elite-Tier-Major op)
                                                        (ref-DALOS::UR_Elite-Tier-Minor op)
                                                        stored))
                                            )
                                            (if (= stored legal)
                                                BAR
                                                (let ((_:string (WU_AgencyFee fvt-id m op legal)))
                                                    m))
                                        )
                                    )
                                )
                            )
                            members)))
            )
            (emit-event (RPS|FEE>UNSTALED fvt-id (length repaired) repaired))
            (UC_EmptyOc)
        )
    )
    (defun XI_2|RestoreMemberUnclaimedFromCounts
        (fvt-id:string score-entity-id:string reward-dptf-id:string)
        (let
            (
                (restored:integer
                    (+ (UR_FVT-SEL|EarningUserCount fvt-id score-entity-id)
                       (UR_FVT-MV|DormantClaimCount fvt-id score-entity-id reward-dptf-id)))
                (stored:integer (UR_FVT-MV|UnclaimedCount fvt-id score-entity-id reward-dptf-id))
            )
            (if (and (= restored 0) (> stored 0))
                (format "member unclaimed-count left at {} -- S1 counters not yet repaired on {}|{}|{}"
                    [stored fvt-id score-entity-id reward-dptf-id])
                (WU_MemberVault|UnclaimedCountSet fvt-id score-entity-id reward-dptf-id restored))
        )
    )
    (defun XIv_2|BumpRpsGlobalUnclaimed
        (fvt-id:string reward-dptf-id:string direction:bool)
        (let
            (
                (old-uc:integer (UR_FVT-RG|UnclaimedCount fvt-id reward-dptf-id))
                (new-uc:integer (if direction (+ old-uc 1) (- old-uc 1)))
            )
            (enforce (or direction (> old-uc 0))
                "unclaimed-count underflow -- see XIv_2|BumpFvtEarningLegs")
            (WU_RpsGlobal|UnclaimedCount fvt-id reward-dptf-id new-uc)
        )
    )
    (defun XI_1|BookUnclaimedForFvtRewardLine
        (
            beneficiary-id:string
            pool-id:string
            fvt-id:string
            reward-dptf-id:string
            plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}]
            pre-nz-flags:[object{AcquisitionSchemasV11.FVT|ScorePreNzFlag}]
        )
        (let
            (
                (was-claimant:bool
                    (fold (or) false
                        (map
                            (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                                (fold (or) false
                                    (map
                                        (lambda (score-id:string)
                                            (URC_PreScoreWasNonZeroForScore pre-nz-flags score-id)
                                        )
                                        (URC_SettlePlanEmployedScoreIds plan)
                                    )
                                )
                            )
                            plans
                        )
                    )
                )
                (is-claimant:bool
                    (fold (or) false
                        (map
                            (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                                (fold (or) false
                                    (map
                                        (lambda (score-id:string)
                                            (URC_UserScoreTripleIsNonZero beneficiary-id pool-id score-id)
                                        )
                                        (URC_SettlePlanEmployedScoreIds plan)
                                    )
                                )
                            )
                            plans
                        )
                    )
                )
                (any-pending:bool
                    (URC_StakeAnyPendingOnFvtRewardLine beneficiary-id fvt-id reward-dptf-id plans)
                )
            )
            true
            (map
                (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                    (let
                        (
                            (m-entity:string (at "score-entity-id" plan))
                            (m-sids:[string] (URC_SettlePlanEmployedScoreIds plan))
                            (m-was:bool
                                (fold (or) false
                                    (map (lambda (sid:string) (URC_PreScoreWasNonZeroForScore pre-nz-flags sid)) m-sids)))
                            (m-is:bool
                                (fold (or) false
                                    (map (lambda (sid:string) (URC_UserScoreTripleIsNonZero beneficiary-id pool-id sid)) m-sids)))
                            (m-pending:bool
                                (> (UR_FVT-RU|PendingRewards beneficiary-id fvt-id m-entity reward-dptf-id) 0.0))
                        )
                        (if (and (not m-was) m-is)
                            (XI_2|BumpSelEarningUsers fvt-id m-entity true)
                            (if (and m-was (not m-is))
                                (XI_2|BumpSelEarningUsers fvt-id m-entity false)
                                true))
                    )
                )
                plans
            )
        )
    )
    (defun XI_BookStakeUnclaimedCounts:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (distinct-fvts:[string] (at "distinct-fvts" settle-bundle))
                (settle-plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}] (at "settle-plans" settle-bundle))
                (pre-nz-flags:[object{AcquisitionSchemasV11.FVT|ScorePreNzFlag}] (at "pre-nz-flags" settle-bundle))
            )
            (map
                (lambda (fvt-id:string)
                    (let
                        (
                            (plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}]
                                (filter
                                    (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                                        (= (at "fvt-id" plan) fvt-id)
                                    )
                                    settle-plans
                                )
                            )
                            (reward-dptf-ids:[string] (at "reward-dptf-ids" (at 0 plans)))
                        )
                        (map
                            (lambda (reward-dptf-id:string)
                                (XI_1|BookUnclaimedForFvtRewardLine
                                    beneficiary-id pool-id fvt-id reward-dptf-id plans pre-nz-flags
                                )
                            )
                            reward-dptf-ids
                        )
                    )
                )
                distinct-fvts
            )
            (map
                (lambda (fvt-id:string)
                    (map
                        (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                            (WU_RpsUser|Weight beneficiary-id fvt-id
                                (at "score-entity-id" plan)
                                (URC_ScoreEntityUserWeight beneficiary-id fvt-id pool-id
                                    (at "score-entity-type" plan)
                                    (at "score-entity-id" plan))
                                (at "reward-dptf-ids" plan)))
                        (filter
                            (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                                (= (at "fvt-id" plan) fvt-id))
                            settle-plans)))
                distinct-fvts)
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (URC_BookStakeUnclaimedIgnis distinct-fvts)
                AQP|SC_NAME
                trigger
                [pool-id beneficiary-id "book-unclaimed"]
            )
        )
    )
    (defun XI_CheckpointStakeRps:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (checkpoint-plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}] (at "settle-plans" settle-bundle))
            )
            (map
                (lambda (plan:object{AcquisitionSchemasV11.FVT|SettleScorePlan})
                    (let
                        (
                            (fvt-id:string (at "fvt-id" plan))
                            (score-entity-type:integer (at "score-entity-type" plan))
                (score-entity-id:string (at "score-entity-id" plan))
                            (reward-dptf-ids:[string] (at "reward-dptf-ids" plan))
                        )
                        (map
                            (lambda (reward-dptf-id:string)
                                (if (URC_FvtRpsUserRowExists beneficiary-id fvt-id score-entity-id reward-dptf-id)
                                    (WU_RpsUser|LastRps beneficiary-id fvt-id score-entity-id reward-dptf-id
                                        (URC_FvtTier1IndexRps fvt-id score-entity-id reward-dptf-id)
                                    )
                                    true
                                )
                            )
                            reward-dptf-ids
                        )
                    )
                )
                checkpoint-plans
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (URC_CheckpointStakeRpsIgnis)
                AQP|SC_NAME
                trigger
                [pool-id beneficiary-id]
            )
        )
    )
    (defun XI_1|HeterogeneousLaneRoute:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string fvt-id:string reward-dptf-id:string mf-id:string amt-b:decimal amt-s:decimal amt-g:decimal prec:integer)
        (require-capability (SECURE))
        (let
            (
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (bs:[integer] (UR_FVT-QS|BronzeSplit fvt-id reward-dptf-id))
                (ss:[integer] (UR_FVT-QS|SilverSplit fvt-id reward-dptf-id))
                (gs:[integer] (UR_FVT-QS|GoldSplit fvt-id reward-dptf-id))
                (token-0:string (UR_FVT-MF|Token0Id mf-id))
                (ats-01:string (UR_FVT-MF|Ats01Id mf-id))
                (ats-12:string (UR_FVT-MF|Ats12Id mf-id))
                (b0:decimal (floor (/ (* amt-b (dec (at 0 bs))) 1000.0) prec))
                (b1:decimal (floor (/ (* amt-b (dec (at 1 bs))) 1000.0) prec))
                (s0:decimal (floor (/ (* amt-s (dec (at 0 ss))) 1000.0) prec))
                (s1:decimal (floor (/ (* amt-s (dec (at 1 ss))) 1000.0) prec))
                (g0:decimal (floor (/ (* amt-g (dec (at 0 gs))) 1000.0) prec))
                (g1:decimal (floor (/ (* amt-g (dec (at 1 gs))) 1000.0) prec))
                (total-t0:decimal (+ b0 (+ s0 g0)))
                (total-t1:decimal (+ b1 (+ s1 g1)))
                (total-t2:decimal (- (+ amt-b (+ amt-s amt-g)) (+ total-t0 total-t1)))
                (fund-12:decimal (+ total-t1 total-t2))
                (payout-all:decimal (+ total-t0 fund-12))
            )
            (if (<= fund-12 0.0)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (if (> payout-all 0.0) (ref-TFT::C_Transfer patron AQP|SC_NAME collector token-0 payout-all true) (UC_EmptyOc))
                    ]
                    []
                )
                (let
                    (
                        (h-all:object{AutostakeV4.CoilData}
                            (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 fund-12))
                        (rbt1-keep:decimal
                            (if (> total-t1 0.0)
                                (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 total-t1))
                                0.0))
                    )
                    (let
                        (
                            (rbt1-id:string (at "rbt-id" h-all))
                            (rbt1-ladder:decimal (- (at "rbt-amount" h-all) rbt1-keep))
                            (hop1:bool (> (at "rbt-amount" h-all) 0.0))
                            (hop2:bool
                                (and (> rbt1-ladder 0.0)
                                     (> (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-12 rbt1-id rbt1-ladder)) 0.0)))
                        )
                        (ref-IGNIS::UDC_ConcatenateOutputCumulators
                            [
                                (let ((t0:decimal (if hop1 total-t0 payout-all)))
                                    (if (> t0 0.0) (ref-TFT::C_Transfer patron AQP|SC_NAME collector token-0 t0 true) (UC_EmptyOc)))
                                (if hop1 (ref-ATSU::XB_Coil patron AQP|SC_NAME AQP|SC_NAME ats-01 token-0 fund-12) (UC_EmptyOc))
                                (let ((r1:decimal (if hop2 rbt1-keep (at "rbt-amount" h-all))))
                                    (if (and hop1 (> r1 0.0)) (ref-TFT::C_Transfer patron AQP|SC_NAME collector rbt1-id r1 true) (UC_EmptyOc)))
                                (if hop2 (ref-ATSU::XB_Coil patron AQP|SC_NAME collector ats-12 rbt1-id rbt1-ladder) (UC_EmptyOc))
                            ]
                            []
                        )
                    )
                )
            )
        )
    )
    (defun XI_NormalizeRoyalty:object (patron:string reward-dptf-id:string amount:decimal)
        (require-capability (SECURE))
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (if (= reward-dptf-id (ref-DALOS::UR_IgnisID))
                (let
                    (
                        (ref-ORBR:module{OuroborosV4} OUROBOROS)
                    )
                    {"token"  : (ref-DALOS::UR_OuroborosID)
                    ,"amount" : (at 0 (ref-ORBR::URCv_Compress amount))
                    ,"oc"     : (ref-ORBR::XB_Compress patron AQP|SC_NAME amount)}
                )
                {"token" : reward-dptf-id, "amount" : amount, "oc" : (UC_EmptyOc)}
            )
        )
    )
    (defun XE_FvtFixUserChunk:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string reward-dptf-id:string users:[string])
        (P|UEV_IMC)
        (with-capability (FVT|XE>SWEEP-FIX fvt-id)
            (let
                (
                    (members:[string] (UR_FVT|EnabledScoreEntities fvt-id))
                    (reward-rows:[string] (URH_FVT-RG|EnabledRewardRows fvt-id))
                )
                (map (lambda (d:string) (XI_ReleaseStream fvt-id d)) reward-rows)
                (map (lambda (u:string) (XI_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id u members reward-rows)) users)
            )
            (UC_EmptyOc)
        )
    )
    (defun XE_SweepSyncTripletLaneWeights:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string fvt-id:string score-entity-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>SWEEP-FIX fvt-id)
            (XI_SyncTripletLaneWeights beneficiary-id
                [(UDC_FVT|SettleScorePlan (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id) score-entity-id fvt-id [])])
            (UC_EmptyOc)
        )
    )
    (defun XE_FvtSweepRecomputeChunk:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string score-entity-id:string swept-boost-class-id:string users:[string])
        (P|UEV_IMC)
        (with-capability (FVT|XE>SWEEP-FIX fvt-id)
            (XI_FvtSweepRecomputeChunk fvt-id score-entity-id swept-boost-class-id users)
        )
    )
    (defun XE_SetExternalOracle:string (on:bool)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (with-default-read FVT|T|DsaOracleConfig FVT|DSA-ORACLE-KEY
                {"oracle-validity" : DSA_ORACLE_TTL} {"oracle-validity" := v}
                (write FVT|T|DsaOracleConfig FVT|DSA-ORACLE-KEY {"external-oracle" : on, "oracle-validity" : v})
            )
        )
    )
    (defun XE_SetOracleValidity:string (seconds:integer)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (with-default-read FVT|T|DsaOracleConfig FVT|DSA-ORACLE-KEY
                {"external-oracle" : true} {"external-oracle" := x}
                (write FVT|T|DsaOracleConfig FVT|DSA-ORACLE-KEY {"external-oracle" : x, "oracle-validity" : seconds})
            )
        )
    )
    (defun XE_SetAgencyFee:string (fvt-id:string score-entity-id:string operator-konto:string fee-per-mille:integer)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_AgencyFee fvt-id score-entity-id operator-konto fee-per-mille)
        )
    )
    (defun XE_SetMemberDelegation:string (fvt-id:string score-entity-id:string delegation:bool)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_ScoreEntityLink|Delegation fvt-id score-entity-id delegation)
        )
    )
    (defun XE_SetDsaVaultPins:string (fvt-id:string dsa-family-id:string dsa-unit-score:integer)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_Fvt|DsaFamilyId fvt-id
                (if (= dsa-family-id BAR) CT_DSA_FLAT dsa-family-id))
            (WU_Fvt|DsaUnitScore fvt-id dsa-unit-score)
        )
    )
    (defun XE_SetMemberCapture:string (fvt-id:string score-entity-id:string capture-units:decimal capture-weight:decimal oracle-ts:time)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_ScoreEntityLink|Capture fvt-id score-entity-id capture-units capture-weight oracle-ts)
        )
    )
    (defun XE_AdmitDelegationMember:string (fvt-id:string triplet-id:string operator:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>ADMIT-DELEGATION fvt-id triplet-id operator)
            (let
                (
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                )
                (ref-SCR::XE_CreateFvtLinksForEntity triplet-id fvt-id)
                (XI_AddScoreEntity fvt-id (ref-SCR::URC_ScoreEntityType triplet-id) triplet-id "|" 0.0)
            )
        )
    )
    (defun XE_WithdrawRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string reward-dptf-id:string destination:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>DISPOSE-ROYALTY fvt-id reward-dptf-id)
            (let
                (
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (royalty:decimal (UR_FVT-RG|RoyaltyRewards fvt-id reward-dptf-id))
                )
                (WU_RpsGlobal|RoyaltyRewards fvt-id reward-dptf-id 0.0)
                (let
                    (
                        (norm:object (XI_NormalizeRoyalty patron reward-dptf-id royalty))
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (at "oc" norm)
                          (ref-TFT::C_Transfer patron AQP|SC_NAME destination (at "token" norm) (at "amount" norm) true) ]
                        [destination])
                )
            )
        )
    )
    (defun XE_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string reward-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>DISPOSE-ROYALTY fvt-id reward-dptf-id)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (royalty:decimal (UR_FVT-RG|RoyaltyRewards fvt-id reward-dptf-id))
                )
                (WU_RpsGlobal|RoyaltyRewards fvt-id reward-dptf-id 0.0)
                (let
                    (
                        (norm:object (XI_NormalizeRoyalty patron reward-dptf-id royalty))
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (at "oc" norm)
                          (ref-DPTF::C_Burn patron AQP|SC_NAME (at "token" norm) (at "amount" norm)) ]
                        [reward-dptf-id])
                )
            )
        )
    )
    (defun XE_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string reward-dptf-id:string swpair:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>DISPOSE-ROYALTY fvt-id reward-dptf-id)
            (let
                (
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (royalty:decimal (UR_FVT-RG|RoyaltyRewards fvt-id reward-dptf-id))
                )
                (WU_RpsGlobal|RoyaltyRewards fvt-id reward-dptf-id 0.0)
                (let
                    (
                        (norm:object (XI_NormalizeRoyalty patron reward-dptf-id royalty))
                        (pool-tokens:[string] (ref-SWP::UR_PoolTokens swpair))
                    )
                    (enforce (contains (at "token" norm) pool-tokens) "Normalized royalty token is not a token of the swpair")
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (at "oc" norm)
                          (ref-SWPLC::C_Fuel patron AQP|SC_NAME swpair
                              (map (lambda (t:string) (if (= t (at "token" norm)) (at "amount" norm) 0.0)) pool-tokens)
                              true true) ]
                        [reward-dptf-id])
                )
            )
        )
    )
    (defun XE_BankScorePendingRewards:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string plan:object)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (do
                (XI_1|BankScorePendingRewards beneficiary-id pool-id plan)
                (UC_EmptyOc)
            )
        )
    )
    (defun XE_BookStakeUnclaimedCounts:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
        )
    )
    (defun XE_CheckpointStakeRps:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
        )
    )
    (defun XE_FvtRewardAggregate:string (fvt-id:string row:object{AcquisitionSchemasV11.FVT|RewardAggregate})
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WI_FvtRewardAggregate fvt-id row)
        )
    )
    (defun XE_QualitySplit:string (fvt-id:string dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WI_QualitySplit fvt-id dptf-id mode bronze-split silver-split gold-split)
        )
    )
    (defun XE_RpsGlobal:string (fvt-id:string dptf-id:string row:object{AcquisitionSchemasV11.FVT|RPS|Global})
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WI_RpsGlobal fvt-id dptf-id row)
            (if (at "reward-enabled" row)
                (WW_RpsLanes fvt-id
                    (distinct (+ (UR_FVT-RG|EnabledRewardLanes fvt-id) [dptf-id])))
                "lane written disabled -- SHORT half unchanged"
            )
        )
    )
    (defun XE_ScoreEntityLink:string (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV11.FVT|ScoreEntityLink})
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WI_ScoreEntityLink fvt-id score-entity-id row)
            (if (at "enabled" row)
                (WW_FvtScoreEntities fvt-id
                    (distinct (+ (UR_FVT|EnabledScoreEntities fvt-id) [score-entity-id])))
                "link written disabled -- SHORT half unchanged"
            )
        )
    )
    (defun XE_FvtForcedFixCount|Zero:string (fvt-id:string dptf-id:string user-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WU_FvtForcedFixCount|Zero fvt-id dptf-id user-id)
        )
    )
    (defun XE_MemberVault|AvailableRewards:string (fvt-id:string score-entity-id:string dptf-id:string available-rewards:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WU_MemberVault|AvailableRewards fvt-id score-entity-id dptf-id available-rewards)
        )
    )
    (defun A_RepairLanePot:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string available-rewards:decimal)
        (with-capability (GOV|REPAIR-LANE-POT executor fvt-id reward-dptf-id available-rewards)
            (WU_RpsGlobal|AvailableRewards fvt-id reward-dptf-id available-rewards)
        )
    )
    (defun XE_RpsGlobal|AvailableRewards:string (fvt-id:string dptf-id:string available-rewards:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WU_RpsGlobal|AvailableRewards fvt-id dptf-id available-rewards)
        )
    )
    (defun XE_RpsUser|LastRps:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string last-rps:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WU_RpsUser|LastRps user-id fvt-id score-entity-id dptf-id last-rps)
        )
    )
    (defun XE_RpsUser|BelowSettle:string
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string
         below-share:decimal last-epoch:integer)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WU_RpsUser|BelowSettle user-id fvt-id score-entity-id dptf-id below-share last-epoch)
        )
    )
    (defun XE_RpsUser|PendingRewards:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string pending-rewards:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WU_RpsUser|PendingRewards user-id fvt-id score-entity-id dptf-id pending-rewards)
        )
    )
    (defun XE_2|SettleMemberTier2:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_2|SettleMemberTier2 fvt-id score-entity-type score-entity-id reward-dptf-id)
        )
    )
    (defun XE_AddRewardLink:string (fvt-id:string reward-dptf-id:string segmentation:bool reward-kind:string multiplet-family-id:string below-dptf-id:string above-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_AddRewardLink fvt-id reward-dptf-id segmentation reward-kind multiplet-family-id below-dptf-id above-dptf-id)
        )
    )
    (defun XE_AddScoreEntity:string (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_AddScoreEntity fvt-id score-entity-type score-entity-id swpair ghost-weight)
        )
    )
    (defun XE_BookCollectUnclaimed:object{IgnisCollectorV4.OutputCumulator} (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string payout:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_BookCollectUnclaimed patron pool-id fvt-id score-entity-type score-entity-id reward-dptf-id payout)
        )
    )
    (defun XE_FixUserFvtDeb:object{IgnisCollectorV4.OutputCumulator} (user-id:string fvt-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_FixUserFvtDeb user-id fvt-id)
        )
    )
    (defun XE_FixUserFvtDebPenalizedIn:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string reward-dptf-id:string user-id:string members:[string] reward-rows:[string])
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id user-id members reward-rows)
        )
    )
    (defun XE_FixUserFvtDebIn:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string user-id:string members:[string] reward-rows:[string])
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_FixUserFvtDebIn user-id fvt-id members reward-rows)
        )
    )
    (defun XE_SetMinInjectAmount:string (fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_SetMinInjectAmount fvt-id reward-dptf-id min-inject-amount)
        )
    )
    (defun XE_FixUserMemberDeb:object{IgnisCollectorV4.OutputCumulator} (user-id:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_FixUserMemberDeb user-id fvt-id score-entity-type score-entity-id)
        )
    )
    (defun XE_FvtAddStream:object{IgnisCollectorV4.OutputCumulator} (op-key:string patron:string injector:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XIv_FvtAddStream op-key patron injector fvt-id reward-dptf-id amount duration)
        )
    )
    (defun XE_FvtInjectCore:object{IgnisCollectorV4.OutputCumulator} (op-key:string patron:string injector:string fvt-id:string reward-dptf-id:string amount:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_FvtInjectCore op-key patron injector fvt-id reward-dptf-id amount)
        )
    )
    (defun XE_FvtSweepRecomputeWindow:integer (score-ids:[string] boost-class-id:string win-lo:integer win-hi:integer)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_FvtSweepRecomputeWindow score-ids boost-class-id win-lo win-hi)
        )
    )
    (defun XE_IssueMultipletFamily:string (token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_IssueMultipletFamily token-0-id token-1-id token-2-id ats-0-1-id ats-1-2-id)
        )
    )
    (defun XE_ReleaseStream:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string reward-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_ReleaseStream fvt-id reward-dptf-id)
        )
    )
    (defun XE_RotateOwnership:string (fvt-id:string new-owner-konto:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_RotateOwnership fvt-id new-owner-konto)
        )
    )
    (defun XE_RpsPreScore:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_RpsPreScore beneficiary-id pool-id settle-bundle)
        )
    )
    (defun XE_SetMosaic:string (fvt-id:string mosaic:bool)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_SetMosaic fvt-id mosaic)
        )
    )
    (defun XE_SetSplitMode:string (fvt-id:string split-mode:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_SetSplitMode fvt-id split-mode)
        )
    )
    (defun XE_SyncFvtPresence:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string distinct-fvts:[string] direction:bool)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_SyncFvtPresence beneficiary-id distinct-fvts direction)
        )
    )
    (defun XE_SyncFvtTotalDebMirrors:object{IgnisCollectorV4.OutputCumulator} (pre-member-debs:[object{AcquisitionSchemasV11.FVT|MemberPreDeb}])
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_SyncFvtTotalDebMirrors pre-member-debs)
        )
    )
    (defun XE_SyncTripletLaneWeights:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string settle-plans:[object{AcquisitionSchemasV11.FVT|SettleScorePlan}])
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_SyncTripletLaneWeights beneficiary-id settle-plans)
        )
    )
    (defun XE_ToggleRewardLink:string (fvt-id:string reward-dptf-id:string enabled:bool)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_ToggleRewardLink fvt-id reward-dptf-id enabled)
        )
    )
    (defun XE_ToggleScoreEntityLink:string (fvt-id:string score-entity-id:string enabled:bool)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_ToggleScoreEntityLink fvt-id score-entity-id enabled)
        )
    )
    (defun XE_RecomputeMemberCounts:string (fvt-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (let
                (
                    (enabled:integer (length (UR_FVT|EnabledScoreEntities fvt-id)))
                )
                (WU_MemberCounts fvt-id enabled
                    (- (UR_FVT|MemberLinkCount fvt-id) enabled))
            )
        )
    )
    (defun XE_LatchFarmTemplate:string
        (fvt-id:string score-entity-type:integer score-entity-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_LatchFarmTemplate fvt-id score-entity-type score-entity-id)
        )
    )
    (defun XE_ClearFarmTemplate:string (fvt-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_ClearFarmTemplate fvt-id)
        )
    )
    (defun XE_RegisterPending:string
        (fvt-id:string score-entity-id:string registrant:string
         score-entity-type:integer swpair:string ghost-weight:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_RegisterPending fvt-id score-entity-id registrant
                score-entity-type swpair ghost-weight)
        )
    )
    (defun XE_DropPending:string (fvt-id:string score-entity-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_DropPending fvt-id score-entity-id)
        )
    )
    (defun XE_TransferRewardDptfFromVault:object{IgnisCollectorV4.OutputCumulator} (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_TransferRewardDptfFromVault patron collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
        )
    )
)


;; --- tables for 04_RPS.pact (22 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table FVT|T|RPS|Global)
;; (create-table FVT|T|RPS|Lanes)
;; (create-table FVT|T|ScoreEntities)
;; (create-table FVT|T|RPS|Member)
;; (create-table FVT|T|RPS|User)
;; (create-table FVT|T|RPS|LegWeight)
;; (create-table FVT|T|RPS|Stream)
;; (create-table FVT|T|MemberUserWeight)
;; (create-table FVT|T|MemberVault)
;; (create-table FVT|T|ForcedFixCount)
;; (create-table FVT|T|RewardAggregate)
;; (create-table FVT|T|ScoreEntityLink)
;; (create-table FVT|T|MultipletFamily)
;; (create-table FVT|T|UserPresence)
;; (create-table FVT|T|AgencyFee)
;; (create-table FVT|T|QualitySplit)
;; (create-table FVT|T|DsaOracleConfig)
;; (create-table FVT|T|MemberCounts)
;; (create-table FVT|T|FarmTemplate)
;; (create-table FVT|T|PendingMember)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04b_RPSC.pact ============
;; AcquisitionRewardCostsV5: already deployed and unchanged -- see LIVE_INTERFACES

(module AQP-RPSC GOV
    (implements AcquisitionRewardCostsV5)
    (defconst GOV|MD_RPSC (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV () (compose-capability (GOV|RPSC_ADMIN)))
    (defcap GOV|RPSC_ADMIN () (enforce-guard GOV|MD_RPSC))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst AQP|SC_NAME                               (CT_AqpScName))
    (defconst CT_FORCED_FIX_RATE:decimal                10.0)
    (defconst CT_SCORE_ENTITY_TRIPLET                   3)
    (defconst CT_REWARD_KIND_MULTIPLET_BASE             "MULTIPLET_BASE")
    (defconst CT_REWARD_MODE_HETEROGENEOUS              "HETEROGENEOUS")
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_AqpScName:string
        ()
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::GOV|AQP|SC_NAME)
        )
    )
    (defun UDC_LadderPreview:object
        (
            mode:string
            payout:decimal
            token-0-id:string token-0-amount:decimal
            token-1-id:string token-1-amount:decimal
            token-2-id:string token-2-amount:decimal
        )
        {"mode"             : mode
        ,"payout"           : payout
        ,"token-0-id"       : token-0-id
        ,"token-0-amount"   : token-0-amount
        ,"token-1-id"       : token-1-id
        ,"token-1-amount"   : token-1-amount
        ,"token-2-id"       : token-2-id
        ,"token-2-amount"   : token-2-amount}
    )
    (defun URCi_RotateOwnership:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_RotateOwnership" "auth")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) [])
            )
        ))
    (defun URCi_Control:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_Control" "setup")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) [])
            )
        ))
    (defun URCi_SetCommonDenominator:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_SetCommonDenominator" "fvt-split-setup")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_SetMosaic:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_SetMosaic" "fvt-split-setup")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_SetSplitMode:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_SetSplitMode" "fvt-split-setup")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_AddScoreEntity:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_AddScoreEntity" "add-score-entity")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_RecomputeMemberCounts:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|CC_RecomputeMemberCounts" "recompute-counts")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_LatchFarmTemplate:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|CC_LatchFarmTemplate" "fvt-split-setup")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_ClearFarmTemplate:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_ClearFarmTemplate" "fvt-split-setup")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_RegisterScoreEntity:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string registrant:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-FVT|C_RegisterScoreEntity" "add-score-entity")
                registrant (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_AdmitScoreEntity:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_AdmitScoreEntity" "add-score-entity")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_RejectScoreEntity:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_RejectScoreEntity" "usage")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_WithdrawScoreEntity:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_WithdrawScoreEntity" "usage")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_ToggleScoreEntityLink:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_ToggleScoreEntityLink" "fvt-link-toggle")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_AddRewardLink:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_AddRewardLink" "add-reward-link")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_ToggleRewardLink:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_ToggleRewardLink" "fvt-link-toggle")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_SetQualitySplit:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|C_SetQualitySplit" "fvt-split-setup")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_InjectFull:decimal
        (op-key:string patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-TFT:module{TrueFungibleTransferV4} TFT))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (xfer-type:integer
                            (at "type" (ref-TFT::URC_TransferClasses reward-dptf-id patron AQP|SC_NAME amount)))
                    )
                    (+  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                            (ref-TFT::URCi_TransferCumulator xfer-type reward-dptf-id patron AQP|SC_NAME))
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                            (ref-RPS::URCi_Inject op-key fvt-id []))
                    )
                )
            )
        ))
    (defun URCi_Collect:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (r:module{IgnisCollectorV4} IGNIS)
                )
                (r::UDC_ConstructOutputCumulator
                    (r::UC_IgnisPrice "AQP-FVT|CC_Collect" "aqp-collect")
                    (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
            )
        ))
    (defun URCi_WithdrawRoyaltyCustody:decimal (fvt-id:string reward-dptf-id:string destination:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let*
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (ref-ORBR:module{OuroborosV4} OUROBOROS)
                    (royalty:decimal   (ref-RPS::UR_FVT-RG|RoyaltyRewards fvt-id reward-dptf-id))
                    (is-ignis:bool     (= reward-dptf-id (ref-DALOS::UR_IgnisID)))
                    (token:string      (if is-ignis (ref-DALOS::UR_OuroborosID) reward-dptf-id))
                    (amount:decimal    (if is-ignis (at 0 (ref-ORBR::URCv_Compress royalty)) royalty))
                    (xfer-type:integer (at "type" (ref-TFT::URC_TransferClasses token AQP|SC_NAME destination amount)))
                )
                (+ (if is-ignis (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ORBR::URCi_Compress AQP|SC_NAME royalty)) 0.0)
                   (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                       (ref-TFT::URCi_TransferCumulator xfer-type token AQP|SC_NAME destination)))
            )
        ))
    (defun URCi_BurnRoyaltyCustody:decimal (fvt-id:string reward-dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let*
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (ref-ORBR:module{OuroborosV4} OUROBOROS)
                    (royalty:decimal (ref-RPS::UR_FVT-RG|RoyaltyRewards fvt-id reward-dptf-id))
                    (is-ignis:bool   (= reward-dptf-id (ref-DALOS::UR_IgnisID)))
                    (token:string    (if is-ignis (ref-DALOS::UR_OuroborosID) reward-dptf-id))
                )
                (+ (if is-ignis (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ORBR::URCi_Compress AQP|SC_NAME royalty)) 0.0)
                   (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Burn token AQP|SC_NAME)))
            )
        ))
    (defun URCi_FuelRoyaltyCustody:decimal (fvt-id:string reward-dptf-id:string swpair:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let*
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ref-ORBR:module{OuroborosV4} OUROBOROS)
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (royalty:decimal (ref-RPS::UR_FVT-RG|RoyaltyRewards fvt-id reward-dptf-id))
                    (is-ignis:bool   (= reward-dptf-id (ref-DALOS::UR_IgnisID)))
                    (token:string    (if is-ignis (ref-DALOS::UR_OuroborosID) reward-dptf-id))
                    (amount:decimal  (if is-ignis (at 0 (ref-ORBR::URCv_Compress royalty)) royalty))
                    (pool-tokens:[string] (ref-SWP::UR_PoolTokens swpair))
                    (input-amounts:[decimal] (map (lambda (t:string) (if (= t token) amount 0.0)) pool-tokens))
                )
                (+ (if is-ignis (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ORBR::URCi_Compress AQP|SC_NAME royalty)) 0.0)
                   (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_Fuel AQP|SC_NAME swpair input-amounts true)))
            )
        ))
    (defun URC_CollectXferIgnis:decimal (id:string collector:string amount:decimal)
        (if (<= amount 0.0)
            0.0
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                )
                (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                    (ref-TFT::URCi_TransferCumulator
                        (at "type" (ref-TFT::URC_TransferClasses id AQP|SC_NAME collector amount))
                        id AQP|SC_NAME collector))
            )))
    (defun URC_HeterogeneousLaneRouteIgnis:decimal
        (collector:string fvt-id:string reward-dptf-id:string mf-id:string amt-b:decimal amt-s:decimal amt-g:decimal prec:integer)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-ATSU:module{AutostakeUsageV5} ATSU)
                    (ref-ATS:module{AutostakeV4} ATS)
                    (bs:[integer] (ref-RPS::UR_FVT-QS|BronzeSplit fvt-id reward-dptf-id))
                    (ss:[integer] (ref-RPS::UR_FVT-QS|SilverSplit fvt-id reward-dptf-id))
                    (gs:[integer] (ref-RPS::UR_FVT-QS|GoldSplit fvt-id reward-dptf-id))
                    (token-0:string (ref-RPS::UR_FVT-MF|Token0Id mf-id))
                    (ats-01:string (ref-RPS::UR_FVT-MF|Ats01Id mf-id))
                    (ats-12:string (ref-RPS::UR_FVT-MF|Ats12Id mf-id))
                    (b0:decimal (floor (/ (* amt-b (dec (at 0 bs))) 1000.0) prec))
                    (b1:decimal (floor (/ (* amt-b (dec (at 1 bs))) 1000.0) prec))
                    (s0:decimal (floor (/ (* amt-s (dec (at 0 ss))) 1000.0) prec))
                    (s1:decimal (floor (/ (* amt-s (dec (at 1 ss))) 1000.0) prec))
                    (g0:decimal (floor (/ (* amt-g (dec (at 0 gs))) 1000.0) prec))
                    (g1:decimal (floor (/ (* amt-g (dec (at 1 gs))) 1000.0) prec))
                    (total-t0:decimal (+ b0 (+ s0 g0)))
                    (total-t1:decimal (+ b1 (+ s1 g1)))
                    (total-t2:decimal (- (+ amt-b (+ amt-s amt-g)) (+ total-t0 total-t1)))
                    (fund-12:decimal (+ total-t1 total-t2))
                    (payout-all:decimal (+ total-t0 fund-12))
                )
                (if (<= fund-12 0.0)
                    (URC_CollectXferIgnis token-0 collector payout-all)
                    (let
                        (
                            (h-all:object{AutostakeV4.CoilData}
                                (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 fund-12))
                            (rbt1-keep:decimal
                                (if (> total-t1 0.0)
                                    (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 total-t1))
                                    0.0))
                        )
                        (let
                            (
                                (rbt1-id:string (at "rbt-id" h-all))
                                (rbt1-ladder:decimal (- (at "rbt-amount" h-all) rbt1-keep))
                                (hop1:bool (> (at "rbt-amount" h-all) 0.0))
                                (hop2:bool
                                    (and (> rbt1-ladder 0.0)
                                         (> (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-12 rbt1-id rbt1-ladder)) 0.0)))
                            )
                            (fold (+) 0.0
                                [ (URC_CollectXferIgnis token-0 collector (if hop1 total-t0 payout-all))
                                  (if hop1
                                      (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_CoilTo AQP|SC_NAME AQP|SC_NAME ats-01 token-0 fund-12))
                                      0.0)
                                  (if hop1
                                      (URC_CollectXferIgnis rbt1-id collector (if hop2 rbt1-keep (at "rbt-amount" h-all)))
                                      0.0)
                                  (if hop2
                                      (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_CoilTo AQP|SC_NAME collector ats-12 rbt1-id rbt1-ladder))
                                      0.0)
                                ])
                        )
                    )
                )
            )
        ))
    (defun URC_StreamStatus:object (fvt-id:string dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let
                    (
                        (count:integer (ref-RPS::UR_FVT-RG|StreamCount fvt-id dptf-id))
                    )
                    (if (= count 0)
                        { "active-count" : 0, "total-rate" : 0.0, "earliest-finish" : ref-RPS::STREAM_EPOCH, "unreleased" : 0.0 }
                        (let
                            (
                                (now:time (at "block-time" (chain-data)))
                                (agg:object
                                    (fold
                                        (lambda (acc:object idx:integer)
                                            (let
                                                (
                                                    (s:object{AcquisitionSchemasV11.FVT|RPS|Stream} (ref-RPS::UR_FVT-RS|Stream fvt-id dptf-id idx))
                                                )
                                                {
                                                "rate"
                                                :
                                                (+ (at "rate" acc) (if (> (at "finish" s) now) (at "rate" s) 0.0))
                                                ,
                                                "earliest"
                                                :
                                                (if (< (at "finish" s) (at "earliest" acc)) (at "finish" s) (at "earliest" acc))
                                                }
                                            ))
                                        { "rate" : 0.0, "earliest" : (at "finish" (ref-RPS::UR_FVT-RS|Stream fvt-id dptf-id 1)) }
                                        (enumerate 1 count)))
                            )
                            {
                            "active-count"
                            :
                            count
                            ,
                            "total-rate"
                            :
                            (at "rate" agg)
                            ,
                            "earliest-finish"
                            :
                            (at "earliest" agg)
                            ,
                            "unreleased"
                            :
                            (ref-RPS::UR_FVT-RG|StreamUnreleased fvt-id dptf-id)
                            }
                        ))
                )
            )
        ))
    (defun URC_StakeScoreDeltaSumForClasses:decimal (pool-id:string classes:[integer])
        (let ((ref-SCR:module{AcquisitionScoresV17} AQP-SCORE))
            (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL) (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE))
                (fold (+) 0.0
                    (map (lambda (sid:string) (ref-SCR::URC_StakeScoreDeltaIgnisUnit sid))
                         (filter (lambda (sid:string) (contains (ref-SCR::UR_SCR|ScoreClass sid) classes))
                                 (ref-AQP::URC_PoolActiveScoreIds pool-id))))
            )
        ))
    (defun URC_TierBiggest:decimal ()
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (ref-RPS::UC_GasPrice (ref-IGNIS::UC_IgnisLeg "tier-biggest") (ref-IGNIS::URC_IsVirtualGasZero))
            )
        ))
    (defun URC_TierFixed:decimal (gas-cost:decimal)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (ref-RPS::UC_GasPrice gas-cost (ref-IGNIS::URC_IsVirtualGasZero))
            )
        ))
    (defun URC_TierMedium:decimal ()
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (ref-RPS::UC_GasPrice (ref-IGNIS::UC_IgnisLeg "tier-medium") (ref-IGNIS::URC_IsVirtualGasZero))
            )
        ))
    (defun URC_FvtHasAnyMemberLink:bool (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::URC_FvtHasScoreEntityLinks fvt-id)
        ))
    (defun URC_FvtUserStaleMemberCount:integer (fvt-id:string user-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (ref-RPS::URC_FvtUserStaleMemberCountIn fvt-id user-id
                    (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id))
            )
        ))
    (defun URC_LiveClaimableSplit:object
        (user-id:string fvt-id:string pool-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let*
                    (
                        (ref-DOM:module{AcquisitionDominanceV4} AQP-DOM)
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                        (total:decimal
                            (ref-RPS::URC_LiveClaimable user-id fvt-id pool-id score-entity-type
                                score-entity-id reward-dptf-id))
                        (lane-epoch:integer (ref-RPS::UR_FVT-RG|Epoch fvt-id reward-dptf-id))
                        (prec:integer (ref-DPTF::UR_Decimals reward-dptf-id))
                        (dominance:bool (!= lane-epoch 0))
                        (raw-base:decimal
                            (if (not dominance)
                                total
                                (let*
                                    (
                                        (scope:string
                                            (if (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0) score-entity-id BAR))
                                        (banked:decimal
                                            (ref-RPS::UR_FVT-RU|BelowShare user-id fvt-id score-entity-id reward-dptf-id))
                                        (pending:decimal
                                            (ref-DOM::URC_BelowShare fvt-id reward-dptf-id scope
                                                (ref-RPS::UR_FVT-RU|LastEpoch user-id fvt-id score-entity-id reward-dptf-id)
                                                lane-epoch
                                                (ref-RPS::URC_UserDominanceFigure user-id pool-id fvt-id
                                                    score-entity-type score-entity-id)
                                                (ref-RPS::URC_ScoreEntityUserWeight user-id fvt-id pool-id
                                                    score-entity-type score-entity-id)
                                                (ref-DOM::URC_UserDominanceFactor user-id)
                                                prec))
                                        (sum:decimal (+ banked pending))
                                    )
                                    (if (> sum total) total sum)
                                )
                            )
                        )
                        (m:decimal (if dominance (ref-DOM::URC_UserEliteMultiplier user-id) 1.0))
                    )
                    {"total"          : total
                    ,"multiplier"     : m
                    ,"raw-base"       : raw-base
                    ,"condensed-base" : (- total raw-base)
                    ,"raw"            : (floor (* raw-base m) prec)
                    ,"condensed"      : (floor (* (- total raw-base) m) prec)}
                )
            )
        ))
    (defun URC_CollectLadderPreview:object
        (collector:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let
                    (
                        (ref-ATS:module{AutostakeV4} ATS)
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                        (reward-kind:string (ref-RPS::UR_FVT-RG|RewardKind fvt-id reward-dptf-id))
                        (payout:decimal (ref-RPS::URC_CollectClaimableRewards collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id))
                    )
                    (if (not (and (= reward-kind CT_REWARD_KIND_MULTIPLET_BASE)
                                  (= score-entity-type CT_SCORE_ENTITY_TRIPLET)))
                        (UDC_LadderPreview BAR payout reward-dptf-id payout BAR 0.0 BAR 0.0)
                        (if (<= payout 0.0)
                            (let
                                (
                                    (mf-id:string (ref-RPS::UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id))
                                )
                                (UDC_LadderPreview (ref-RPS::UR_FVT-QS|Mode fvt-id reward-dptf-id) 0.0
                                    (ref-RPS::UR_FVT-MF|Token0Id mf-id) 0.0
                                    (ref-RPS::UR_FVT-MF|Token1Id mf-id) 0.0
                                    (ref-RPS::UR_FVT-MF|Token2Id mf-id) 0.0)
                            )
                        (let*
                            (
                                (mf-id:string (ref-RPS::UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id))
                                (lanes:object (ref-RPS::URC_ComputeTripletLanes collector pool-id score-entity-id))
                                (w-total:decimal (at "w-user" lanes))
                                (token-0:string (ref-RPS::UR_FVT-MF|Token0Id mf-id))
                                (ats-01:string (ref-RPS::UR_FVT-MF|Ats01Id mf-id))
                                (ats-12:string (ref-RPS::UR_FVT-MF|Ats12Id mf-id))
                                (prec:integer (ref-DPTF::UR_Decimals token-0))
                                (mode:string (ref-RPS::UR_FVT-QS|Mode fvt-id reward-dptf-id))
                                (amt-b:decimal (if (> w-total 0.0) (floor (* payout (/ (at "lane-b" lanes) w-total)) prec) 0.0))
                                (amt-s:decimal (if (> w-total 0.0) (floor (* payout (/ (at "lane-s" lanes) w-total)) prec) 0.0))
                                (amt-g:decimal (- payout (+ amt-b amt-s)))
                                (raw:decimal
                                    (if (= mode CT_REWARD_MODE_HETEROGENEOUS)
                                        (+ (floor (/ (* amt-b (dec (at 0 (ref-RPS::UR_FVT-QS|BronzeSplit fvt-id reward-dptf-id)))) 1000.0) prec)
                                           (+ (floor (/ (* amt-s (dec (at 0 (ref-RPS::UR_FVT-QS|SilverSplit fvt-id reward-dptf-id)))) 1000.0) prec)
                                              (floor (/ (* amt-g (dec (at 0 (ref-RPS::UR_FVT-QS|GoldSplit   fvt-id reward-dptf-id)))) 1000.0) prec)))
                                        amt-b))
                                (once:decimal
                                    (if (= mode CT_REWARD_MODE_HETEROGENEOUS)
                                        (+ (floor (/ (* amt-b (dec (at 1 (ref-RPS::UR_FVT-QS|BronzeSplit fvt-id reward-dptf-id)))) 1000.0) prec)
                                           (+ (floor (/ (* amt-s (dec (at 1 (ref-RPS::UR_FVT-QS|SilverSplit fvt-id reward-dptf-id)))) 1000.0) prec)
                                              (floor (/ (* amt-g (dec (at 1 (ref-RPS::UR_FVT-QS|GoldSplit   fvt-id reward-dptf-id)))) 1000.0) prec)))
                                        amt-s))
                            )
                            (let*
                                (
                                    (fund:decimal (- payout raw))
                                    (token-1:string (ref-RPS::UR_FVT-MF|Token1Id mf-id))
                                    (token-2:string (ref-RPS::UR_FVT-MF|Token2Id mf-id))
                                    (h-all:object{AutostakeV4.CoilData}
                                        (if (> fund 0.0)
                                            (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 fund)
                                            (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 0.0)))
                                    (rbt1-total:decimal (at "rbt-amount" h-all))
                                    (rbt1-id:string (at "rbt-id" h-all))
                                    (rbt1-keep:decimal
                                        (if (> once 0.0)
                                            (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 once))
                                            0.0))
                                    (rbt1-ladder:decimal (- rbt1-total rbt1-keep))
                                    (rbt2:decimal
                                        (if (> rbt1-ladder 0.0)
                                            (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-12 rbt1-id rbt1-ladder))
                                            0.0))
                                )
                                (if (<= rbt1-total 0.0)
                                    (UDC_LadderPreview mode payout token-0 payout token-1 0.0 token-2 0.0)
                                    (if (> rbt2 0.0)
                                        (UDC_LadderPreview mode payout token-0 raw token-1 rbt1-keep token-2 rbt2)
                                        (UDC_LadderPreview mode payout token-0 raw token-1 rbt1-total token-2 0.0)))
                            )
                        ))
                    )
                )
            )
        ))
    (defun URC_CollectTransferLegIgnis:decimal
        (collector:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (ref-ATSU:module{AutostakeUsageV5} ATSU)
                        (ref-ATS:module{AutostakeV4} ATS)
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                        (reward-kind:string (ref-RPS::UR_FVT-RG|RewardKind fvt-id reward-dptf-id))
                        (payout:decimal (ref-RPS::URC_CollectClaimableRewards collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id))
                    )
                    (if (<= payout 0.0)
                        0.0
                        (if (and (= reward-kind CT_REWARD_KIND_MULTIPLET_BASE) (= score-entity-type CT_SCORE_ENTITY_TRIPLET))
                            (let*
                                (
                                    (mf-id:string (ref-RPS::UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id))
                                    (lanes:object (ref-RPS::URC_ComputeTripletLanes collector pool-id score-entity-id))
                                    (lane-b:decimal (at "lane-b" lanes))
                                    (lane-s:decimal (at "lane-s" lanes))
                                    (lane-g:decimal (at "lane-g" lanes))
                                    (w-total:decimal (at "w-user" lanes))
                                    (token-0:string (ref-RPS::UR_FVT-MF|Token0Id mf-id))
                                    (ats-01:string (ref-RPS::UR_FVT-MF|Ats01Id mf-id))
                                    (ats-12:string (ref-RPS::UR_FVT-MF|Ats12Id mf-id))
                                    (prec:integer (ref-DPTF::UR_Decimals token-0))
                                    (mode:string (ref-RPS::UR_FVT-QS|Mode fvt-id reward-dptf-id))
                                    (amt-b:decimal (if (> w-total 0.0) (floor (* payout (/ lane-b w-total)) prec) 0.0))
                                    (amt-s:decimal (if (> w-total 0.0) (floor (* payout (/ lane-s w-total)) prec) 0.0))
                                    (amt-g:decimal (- payout (+ amt-b amt-s)))
                                    (fund-sg:decimal (+ amt-s amt-g))
                                )
                                (if (= mode CT_REWARD_MODE_HETEROGENEOUS)
                                    (URC_HeterogeneousLaneRouteIgnis collector fvt-id reward-dptf-id mf-id amt-b amt-s amt-g prec)
                                    (if (<= fund-sg 0.0)
                                        (URC_CollectXferIgnis token-0 collector payout)
                                        (let*
                                            (
                                                (h-all:object{AutostakeV4.CoilData}
                                                    (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 fund-sg))
                                                (rbt1-keep:decimal
                                                    (if (> amt-s 0.0)
                                                        (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 amt-s))
                                                        0.0))
                                                (rbt1-id:string (at "rbt-id" h-all))
                                                (rbt1-ladder:decimal (- (at "rbt-amount" h-all) rbt1-keep))
                                            )
                                            (let
                                                (
                                                    (hop1:bool (> (at "rbt-amount" h-all) 0.0))
                                                    (hop2:bool
                                                        (and (> rbt1-ladder 0.0)
                                                             (> (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-12 rbt1-id rbt1-ladder)) 0.0)))
                                                )
                                                (fold (+) 0.0
                                                    [ (URC_CollectXferIgnis token-0 collector (if hop1 amt-b payout))
                                                      (if hop1
                                                          (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_CoilTo AQP|SC_NAME AQP|SC_NAME ats-01 token-0 fund-sg))
                                                          0.0)
                                                      (if hop1
                                                          (URC_CollectXferIgnis rbt1-id collector (if hop2 rbt1-keep (at "rbt-amount" h-all)))
                                                          0.0)
                                                      (if hop2
                                                          (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_CoilTo AQP|SC_NAME collector ats-12 rbt1-id rbt1-ladder))
                                                          0.0)
                                                    ]))
                                        )))
                            )
                            (URC_CollectXferIgnis reward-dptf-id collector payout)))
                )
            )
        ))
    (defun URC_CollectForcedFixIgnis:decimal
        (patron:string collector:string fvt-id:string reward-dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS:module{OuronetDalosV4} DALOS)
                    (ffc:integer (ref-RPS::UR_FVT-FFC|Count fvt-id reward-dptf-id collector))
                )
                (if (<= ffc 0)
                    0.0
                    (ref-RPS::UC_GasPrice (/ (* (dec ffc) CT_FORCED_FIX_RATE) (ref-DALOS::URC_IgnisGasDiscount patron))
                                 (ref-IGNIS::URC_IsVirtualGasZero)))
            )
        ))
    (defun URCi_CollectFull:decimal
        (patron:string collector:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (pool-id:string
                    (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                        (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                        (ref-SCR::UR_SCR|ScoreAqpoolLink score-entity-id)))
            )
            (fold (+) 0.0
                [ (URC_CollectTransferLegIgnis collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
                  (URC_CollectForcedFixIgnis patron collector fvt-id reward-dptf-id)
                  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (URCi_Collect fvt-id [fvt-id score-entity-id reward-dptf-id]))
                ])
        ))
    (defun URCi_TrueFungibleStakeFlow:decimal
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS) (ref-TFT:module{TrueFungibleTransferV4} TFT))
                (let*
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (bundle           (ref-RPS::URHC_BuildStakeSettleBundle pool-id beneficiary-id))
                        (settle-scores:[string] (at "settle-scores" bundle))
                        (distinct-fvts:[string] (at "distinct-fvts" bundle))
                        (vault:string     AQP|SC_NAME)
                        (sender:string    (if direction owner-id vault))
                        (receiver:string  (if direction vault owner-id))
                        (xfer-type:integer (at "type" (ref-TFT::URC_TransferClasses dptf-id sender receiver amount)))
                        (n-live:integer   (length (ref-ANK::UR_ANK|AnchorsForAsset dptf-id)))
                    )
                    (fold (+) 0.0
                        [ (URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator                     
                              (ref-TFT::URCi_TransferCumulator xfer-type dptf-id sender receiver)))
                          (URC_TierMedium)                                                                 
                          (URC_TierBiggest)                                                                
                          (URC_TierFixed (ref-RPS::URC_SettleStakePendingIgnis settle-scores distinct-fvts))        
                          (URC_TierFixed (ref-ANK::URC_TrueFungibleStakeAnchorRefreshIgnis n-live))         
                          (URC_TierBiggest)                                                                
                          (URC_TierFixed (ref-RPS::URC_StakeScoreDeltaSum pool-id))                                 
                          (URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis distinct-fvts))                      
                          (URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis))                                    
                        ])
                )
            )
        ))
    (defun URCi_OrtoFungibleStakeFlow:decimal
        (pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer] direction:bool)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let*
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (bundle           (ref-RPS::URHC_BuildStakeSettleBundle pool-id beneficiary-id))
                        (settle-scores:[string] (at "settle-scores" bundle))
                        (distinct-fvts:[string] (at "distinct-fvts" bundle))
                        (nn:decimal       (dec (length nonces)))
                    )
                    (fold (+) 0.0
                        [ (URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator                     
                              (ref-DPOF::URCi_MoveCumulator dpof-id nonces false)))
                          (* (URC_TierMedium) nn)                                                          
                          (URC_TierFixed (ref-RPS::URC_SettleStakePendingIgnis settle-scores distinct-fvts))        
                          (URC_TierFixed (URC_StakeScoreDeltaSumForClasses pool-id [0 2]))                 
                          (URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis distinct-fvts))                      
                          (URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis))                                    
                        ])
                )
            )
        ))
    (defun URCi_CollectableStakeFlow:decimal
        (pool-id:string owner-id:string beneficiary-id:string collectable-id:string son:bool nonces:[integer] nonce-amounts:[integer] direction:bool)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-DPDC-T:module{DpdcTransferV3} DPDC-T) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let*
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (bundle           (ref-RPS::URHC_BuildStakeSettleBundle pool-id beneficiary-id))
                        (settle-scores:[string] (at "settle-scores" bundle))
                        (distinct-fvts:[string] (at "distinct-fvts" bundle))
                        (vault:string     AQP|SC_NAME)
                        (sender:string    (if direction owner-id vault))
                        (receiver:string  (if direction vault owner-id))
                        (nn:decimal       (dec (length nonces)))
                        (tgt-class:integer (if son 3 4))
                    )
                    (fold (+) 0.0
                        [ (URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator                     
                              (ref-DPDC-T::URCi_MultiTransferCumulator [collectable-id] [son] sender receiver [nonces] [nonce-amounts])))
                          (* (URC_TierMedium) nn)                                                          
                          (* (URC_TierMedium) nn)                                                          
                          (URC_TierFixed (ref-RPS::URC_SettleStakePendingIgnis settle-scores distinct-fvts))        
                          (URC_TierMedium)                                                                 
                          (URC_TierBiggest)                                                                
                          (URC_TierFixed (URC_StakeScoreDeltaSumForClasses pool-id [tgt-class]))           
                          (URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis distinct-fvts))                      
                          (URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis))                                    
                        ])
                )
            )
        ))
)


