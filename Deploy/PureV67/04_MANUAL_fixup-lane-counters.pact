;; ---------------------------------------------------------------------------
;; OURONET FIXUP -- MANUAL step, hand-authored.
;; Label : zero `unclaimed-count` on the 17 live lanes that are owed nothing
;;
;; RUN THIS AFTER ALL THREE deploy transactions (01/02/03_deploy.pact),
;; and BEFORE the injects that fold the strays back in. The order is not a
;; preference: the fold in `XI_FvtInjectCore` PHASE 2a fires only when
;; `unclaimed-count` is 0, so this transaction is the precondition that arms it.
;;
;; ---------------------------------------------------------------------------
;; THIS IS STEP 4 OF 7. The whole round is written out here because this is the
;; only HAND-AUTHORED file in the folder, and the rest of the sequence lives in
;; `_deploybundle.py`'s ROUNDS registry -- which an operator working from the
;; round folder never opens. Nothing below needs this file; this file needs to
;; be sent in the right place, and that cannot be stated without the rest.
;;
;;   1. SEND `01_deploy.pact`, `02_deploy.pact`, `03_deploy.pact`, IN THAT ORDER.
;;      Five modules plus the DispenserV12 interface, across three transactions.
;;      ITS SIZE AND GAS ARE STATED IN ITS OWN HEADER, and are deliberately NOT
;;      repeated here. That figure moved three times while this round was being
;;      prepared -- every edit to either module re-cuts the transaction -- and a
;;      stale number in an instruction is worse than no number, because it reads
;;      as a checksum somebody can compare against. Read line 5 of that file.
;;
;;   2. REPAIR THE TWO MISPAID AGENCIES, SIGNING AS THE VAULT OWNER. After step
;;      1 the repair exists, and it belongs to the VAULT OWNER alone -- owner
;;      ruling, 2026-12-06: *"i as FVT admin, would only be allowed to repair.
;;      he is allowed to set it within its allowed boundries."* So `executor`
;;      MUST be `(ouronet-ns.RPS.UR_FVT|OwnerKonto "CustodiansVault-ps_bB-76OYCJ")`.
;;      The value is not yours to choose either way -- the capability computes it
;;      and demands you pass exactly that.
;;
;;      WHY THIS STEP STILL EXISTS NOW THAT UNSTALING IS AUTOMATIC. PHASE 0b of
;;      every inject clamps a mirror back inside its legal range without anyone
;;      asking -- but it CANNOT see the DSA row, which is forward of RPS. So for
;;      these two it would write the FLOOR (46 and 11), not the ADVERTISED row
;;      (49 and 11). Legal, but MythicUnicorn would be paid 4.6% while showing
;;      4.9%. This step is what makes the two stores agree on the operator's
;;      actual terms; the automatic sweep is what stops them drifting again.
;;      Doing it BEFORE the injects therefore matters for MythicUnicorn and is
;;      merely tidy for MultiMarketTranzactions, whose row already equals its
;;      floor.
;;
;;      CHECKED, because the narrower rule could have made this step impossible:
;;      NEITHER stale agency's operator is the vault owner, so neither could have
;;      been healed by its own operator acting as executor, and the owner branch
;;      is the only route. It is reachable. (An earlier draft of this file said
;;      "anyone may do this", which was true of a permissionless version of the
;;      gate that was built and then withdrawn -- see the capability's @doc.)
;;
;;      On `CustodiansVault-ps_bB-76OYCJ`, measured 2026-12-06:
;;
;;        MythicUnicorn             row 49  mirror  1  floor 46  -> write 49
;;        MultiMarketTranzactions   row 11  mirror  1  floor 11  -> write 11
;;
;;      THE OTHER AGENCIES ARE HEALTHY AND MUST NOT BE TOUCHED -- read row ==
;;      mirror, each at or above its own floor. At the last check (2026-12-06,
;;      via `00_VERIFY_read-only.pact`) they were AncientHoldings 70, DhVision
;;      50, MikkiMouse 25 and LionStaking 80.
;;
;;      DO NOT TRUST THAT LIST EITHER -- RUN THE VERIFIER. `LionStaking` did not
;;      exist when this file was first written and appeared during preparation,
;;      and MythicUnicorn's floor moved 46 -> 45 in the same window because its
;;      operator's Elite tier changed. A floor is DERIVED from a live tier, so it
;;      is not a constant. The verifier returns `ok` per agency; repair exactly
;;      the ones that read false, to their own `row`. Note MythicUnicorn: 49
;;      against a floor of 46 is CORRECT and stays 49. The floor is a minimum,
;;      not a target (owner, 2026-12-06) -- what is broken there is the MIRROR
;;      reading 1, which is what the payout actually uses, so that agency has
;;      been advertising 4.9% and being paid 0.1%.
;;
;;   4. PREFLIGHT, THEN SEND THIS FILE. See the preflight block below.
;;
;;   5. INJECT on the seven lanes holding a substantial pot. This is the step
;;      that actually recovers the money -- PHASE 2a folds the stray into the
;;      distribution. The other eleven repaired lanes hold floor dust and need
;;      no inject unless you want them exactly zero.
;;
;;   6. EVICT.
;;
;;   7. SEND `05_MANUAL_fixup-pvesta-restitution.pact` -- the Primal Vesta
;;      repair. SEPARATE CONCERN, SAME ROUND: a bulked eviction of a
;;      DOMINANCE_SPLIT lane paid five wallets the RAW lane token instead of
;;      minting the two splitees. `02_deploy.pact` carries the fix
;;      (`URC_EvictLegMustNotBulk`); that file moves the 74.495309 PVESTA back
;;      into custody and restores the claims so an ordinary collect redoes the
;;      payout correctly. It MUST come after `02_deploy.pact`, or the restored
;;      claims leave again through the same broken path.
;;
;;      Then: `python3 REPL/tools/_liveinterfaces.py --seal PureV67` and
;;            `python3 REPL/tools/_registrylive.py --record`.
;;
;; THIS FILE IS NOT GENERATED. `_deploybundle.py` emits MODULE deploys; a
;; one-shot table repair is not a module deploy and cannot be derived from the
;; sources. The orphan scan covers `Deploy/1_Pure` and `Deploy/2_Init` only, so
;; a hand-authored file in a round folder is expected rather than tolerated.
;;
;; ---------------------------------------------------------------------------
;; WHY IT IS A TOP-LEVEL BLOCK AND NOT A FUNCTION
;;
;; StoicSyntax-Prefixes.md 7.24, owner ruling 2026-11-10 and RE-RULED 2026-12-01:
;;
;;     "migrating/backfilling must not be done by writing functions. because
;;      these function remain there forever filling the module space up, being
;;      useless afterwards. Instead migration always is done by aquiring module
;;      admin, and writing directly at the table level whatever there is that
;;      needs writing. this is cannon."
;;
;; AN EARLIER CUT OF THIS ROUND BROKE THAT. It carried `A_RepairLaneCounters`
;; plus `GOV|REPAIR-LANE-COUNTERS` on RPS -- 74 + 20 lines of permanent dead
;; surface on a module already past Kadena's load-gas limit -- and the gate
;; refused it by name. Both are deleted; this file is what replaced them.
;;
;; AND THE REFUSAL WAS RIGHT A SECOND TIME, FOR A REASON 7.24 DOES NOT MENTION:
;; THE RECOMPUTE DOES NOT FIT IN A BLOCK. The function derived its own figure by
;; walking every (user x member) leg through `URC_LiveClaimable`. Measured
;; against mainnet 2026-12-06, one lane per call:
;;
;;     SubsidiaryTreasury|AURYN    145 legs      265,609 gas
;;     OuroLpFarm|OURO              27 legs    1,317,533 gas
;;     CustodiansVault|OURO         85 legs    4,124,489 gas   <-- over the limit
;;
;; The StoaChain limit is 2,000,000. So the admin door, had it shipped, would
;; have been UNCALLABLE on the lane with the most legs -- and the cost is not
;; ordered by leg count, so no operator could have predicted which lanes worked.
;; A repair that cannot be called is worse than no repair, because it looks like
;; one. The figure is therefore derived OFF chain, which is the mode 7.24 assumes
;; and why it asks for the derivation in writing. It is written out below.
;;
;; ---------------------------------------------------------------------------
;; WHAT IS BEING REPAIRED
;;
;; `unclaimed-count` arms the last-claimant dust sweep, which fires at 1. It is
;; RESTORED at every accrual to `EarningLegCount + DormantClaimCount` and
;; DECREMENTED as each leg collects. Three paths change a holder's weight
;; without reaching that bookkeeping and cannot reach it -- AQP-POOL deploys at
;; 03 and RPS at 04, so that module holds zero references to this one:
;; `Cp_DrainScoreSlice`, `CCp_BackfillScoreSlice`, and the vacate nuke. Each
;; leaves the count permanently high by the legs it touched, the sweep never
;; reaches 1, and the floor dust strands in the pot.
;;
;; MEASURED ON MAINNET 2026-12-06 -- all 30 live lanes, which is the whole
;; population. `stored` is `unclaimed-count`; `owed` is the legs with a POSITIVE
;; `URC_LiveClaimable`; `pot` is `available-rewards`:
;;

;; THE LIST BELOW IS A SNAPSHOT, AND IT HAS MOVED THREE TIMES while this round
;; was being prepared -- 18 lanes, then 17, then 13. Every move had the same
;; cause: an inject landed, giving a lane real claimants, so it had to come out.
;; `OuroMinterStageTwo` alone accounts for most of it; it settles seven legs and
;; five of them inject into these very vaults.
;;
;; SO DO NOT TRUST THESE THIRTEEN. Re-derive immediately before sending, with the
;; preflight below, and delete any line that answers non-zero. The owner is
;; pausing the Vesta minter and firing it manually after this round precisely so
;; this window stays closed; the OURO minter settled at 16:0x on 2026-12-06 and
;; is daily, so the window is open now and was not an hour ago.
;;
;; MEASURED 2026-12-06 AFTER the OURO minter settled (first-unsettled day back to
;; 0): 13 lanes carry a positive `unclaimed-count` against ZERO legs with a
;; positive claimable, holding 6,848.617694 tokens between them -- 3,752.37 GAS on
;; SubsidiaryTreasury, 1,684.87 on CompanyShares, 1,406.03 on Snakes, and the rest
;; floor dust from 1e-23 to 3.8e-11.
;;
;; FIVE LANES WERE EXCLUDED FOR HAVING REAL CLAIMANTS, listed so their exclusion
;; is a decision rather than an omission -- none of them is healthy, they simply
;; cannot be counter-repaired while anyone is owed:
;;
;;   CustodiansVault|OURO        stored  34  owed 22  pot 765.528926982529
;;   OuroLpFarm|OURO             stored  28  owed 27  pot 148.628745446645
;;   SubsidiaryTreasury|AURYN    stored 115  owed 82  pot  93.466617962439
;;   CompanySharesTreasury|OURO  stored  15  owed 11  pot  91.346701585347
;;   SnakesTreasury|AURYN        stored  21  owed 11  pot  25.355325600793
;;
;; THEIR STRAY IS NOT LOST. A whole-FVT EVICT pays every leg, so the last
;; claimant's sweep takes the pot to zero without needing this file at all -- that
;; is step 5, and `[6.2.18]_AQP-EVICT.repl` <<TX-EVICT-01>> proves it at exactly
;; 0.0. If a drifted counter stops the sweep firing even then, re-run THIS FILE
;; with those lanes added back: it is idempotent, every line writing the same 0.
;;
;; EVERY REPAIRED LANE WRITES THE SAME VALUE, 0, and that is not a convenience --
;; it is the measurement. `owed` is 0 on all seventeen, so there is no per-lane
;; figure to get wrong and no arithmetic in this file to audit. The twelve clean
;; lanes already read 0 and are deliberately absent rather than written again.
;;
;; THE SUBSTANTIAL POTS ARE THE POINT. Seven of the seventeen hold real balances
;; summing to 6,960.448354 tokens -- 3,752.37 GAS on SubsidiaryTreasury alone --
;; against ZERO claimable legs. Those are not rounding dust; they are rewards
;; that were injected, attributed to a lane, and then stranded when the count
;; drifted past the sweep's trigger. This transaction plus one inject per lane
;; returns all of it to the distribution.
;;
;; ---------------------------------------------------------------------------
;; WHY A DIRECT WRITE IS SAFE HERE, AND WHERE IT IS NOT
;;
;; This bypasses `WU_RpsGlobal|UnclaimedCount`, which is gated behind SECURE, so
;; it inherits none of the invariants that writer sits behind. Stating them
;; rather than leaving it implied, as 7.24 requires:
;;
;;   - `unclaimed-count` has no cross-row invariant. It is a per-lane counter
;;     rebuilt from scratch at the next accrual by `XI_2|RestoreUnclaimedFromCounts`,
;;     so a wrong value here is corrected by the next inject rather than
;;     propagated. Contrast `available-rewards`, which IS book value and is why
;;     its repair kept a capability (`GOV|REPAIR-LANE-POT`) instead of becoming
;;     a file like this one.
;;   - Writing 0 is the one direction that cannot over-pay. The restore refuses
;;     to write 0 over a positive stored count precisely because that would let
;;     the next collect sweep a whole lane to one account; here the 0 is
;;     EVIDENCED by `owed = 0` on every line above, not assumed.
;;
;; THE ONE PRECONDITION THAT IS NOT CHECKED IN-TRANSACTION, because checking it
;; costs 4.1M gas: no INJECT may land on these lanes between the preflight below
;; and this transaction. An inject makes every enrolled leg claimable again, so
;; `owed` would stop being 0 and this file would zero a live claim. Nothing else
;; matters -- a collect only lowers `owed`, and a stake/unstake moves weight
;; without creating a claim. Run the preflight, then send this, then inject.
;;
;; ---------------------------------------------------------------------------
;; PREFLIGHT -- read-only, /local, no signature. RUN THIS FIRST.
;;
;; Per lane (substitute FVT and DPTF from the table above). It must answer 0 for
;; all seventeen. One lane per call: the walk costs up to 4.1M gas, which exceeds
;; a block but not a /local read.
;;
;;   (let*
;;     ((fvt "SubsidiaryTreasury-x_P-KU2bWWt9") (dptf "GAS-8Nh-JO8JO4F5")
;;      (members (ouronet-ns.RPS.URH_FvtEnabledScoreEntityIdsForFvt fvt))
;;      (users   (ouronet-ns.RPS.URH_FvtPresentUsers fvt)))
;;     (length (filter (lambda (x) (> x 0.0))
;;       (fold (+) [] (map (lambda (u) (map (lambda (m)
;;         (let ((st (ouronet-ns.RPS.UR_FVT-SEL|ScoreEntityType fvt m)))
;;           (ouronet-ns.RPS.URC_LiveClaimable u fvt
;;             (if (= st 3) (ouronet-ns.AQP-SCORE.UR_SCR|ScoreAqpoolLink
;;                            (ouronet-ns.AQP-SCORE.UR_SCR|TripletSilverScoreId m))
;;                          (ouronet-ns.AQP-SCORE.UR_SCR|ScoreAqpoolLink m))
;;             st m dptf))) members)) users)))))
;;
;; If ANY lane answers non-zero, DO NOT SEND. Drop that lane's line below and
;; re-derive it -- the list is 17 independent writes with no ordering between
;; them, so removing one costs nothing.
;;
;; ---------------------------------------------------------------------------
;; GAS. 17 `update`s on an existing row, no reads beyond the key. Trivial, and
;; nothing like the 4.1M the function form would have needed: this file does no
;; derivation at all, which is the whole reason it fits.
;;
;; Needs the RPS governance keyset (`GOV|MD_RPS`, the Demiurgoi ref-guard),
;; which `acquire-module-admin` enforces.
;;
;; ---------------------------------------------------------------------------
;; VERIFY AFTERWARDS -- ONE CHECK PER STEP, all read-only /local, no signature.
;; Run the matching check before moving to the next step. "It did not error" is
;; not a verification; each of these has an expected answer stated.
;;
;; AFTER STEP 2 (the two fee repairs) -- every agency's two stores must agree,
;; and each must sit at or above its own operator's floor:
;;
;;   (let ((v "CustodiansVault-ps_bB-76OYCJ"))
;;     (map (lambda (a:object)
;;            (let* ((sid (at "score-entity-id" a))
;;                   (op  (at "operator-konto" a))
;;                   (row (at "fee-per-mille" a))
;;                   (mir (ouronet-ns.RPS.UR_FVT-AF|FeePerMille v sid))
;;                   (flr (ouronet-ns.AQP-DSA.UC_AgencyFeeFloor
;;                          (ouronet-ns.AQP-DSA.UC_EliteIndex
;;                            (ouronet-ns.DALOS.UR_Elite-Tier-Major op)
;;                            (ouronet-ns.DALOS.UR_Elite-Tier-Minor op)))))
;;              [(ouronet-ns.AQP-DSA.URC_AgencyDisplayName v sid)
;;               row mir flr (and (= row mir) (>= row flr))]))
;;          (ouronet-ns.AQP-DSA.URH_DSA|AgenciesOfVault v)))
;;
;;   EXPECT all five rows ending in `true`, with MythicUnicorn 49/49/46 and
;;   MultiMarketTranzactions 11/11/11. A `false` means that agency is still
;;   stale -- repair it before injecting, or PHASE 0b will clamp its mirror to
;;   the FLOOR rather than to the advertised row, which is legal but not what
;;   the operator is charging.
;;
;; AFTER STEP 3 (this file) -- every lane's counter must read 0:
;;
;;   (map (lambda (k:string)
;;          [k (at "unclaimed-count" (read ouronet-ns.RPS.FVT|T|RPS|Global k))])
;;        (keys ouronet-ns.RPS.FVT|T|RPS|Global))
;;
;;   EXPECT 29 of 30 rows at 0 -- CustodiansVault|OURO is
;;   deliberately NOT repaired (see the list) and will still read a positive count. A non-zero one was not in the list above and needs
;;   its own line added; a MISSING-ROW error means a key was mistyped, in which
;;   case the whole transaction aborted and nothing was written.
;;
;; AFTER STEP 4 (each inject) -- the fold must have consumed the stray, so the
;; pot is the injected amount ALONE and not amount + stray:
;;
;;   (let ((v "SubsidiaryTreasury-x_P-KU2bWWt9") (t "GAS-8Nh-JO8JO4F5"))
;;     [ (ouronet-ns.RPS.UR_FVT-RG|AvailableRewards v t)
;;       (ouronet-ns.RPS.UR_FVT-RG|ZombieRewards v t)
;;       (ouronet-ns.RPS.UR_FVT-RG|UnclaimedCount v t) ])
;;
;;   EXPECT available-rewards == exactly what you injected (the 3,752.37 that was
;;   stranded is now INSIDE the distribution, not added on top of it), zombie 0,
;;   and unclaimed-count back to earning+dormant -- the restore re-arming it for
;;   this accrual is correct and is not a regression of step 3.
;;
;; AFTER STEP 5 (evict) -- the requirement, stated as the owner stated it:
;; *"after an evict all lanes must remain with exactly 0.0 token on the ledger."*
;;
;;   (map (lambda (k:string)
;;          (let ((r (read ouronet-ns.RPS.FVT|T|RPS|Global k)))
;;            [k (at "available-rewards" r) (at "zombie-rewards" r)
;;               (at "royalty-rewards" r)]))
;;        (keys ouronet-ns.RPS.FVT|T|RPS|Global))
;;
;;   EXPECT 0.0 in all three columns on every lane you evicted. Proven in the
;;   REPL and gate-enforced, so a non-zero here is a mainnet-only divergence and
;;   should be reported rather than re-run: `dsa-grand-tour.repl` <<GT-STRAY>>
;;   folds a stray and then evicts to exactly 0.0; `[6.2.18]_AQP-EVICT.repl`
;;   <<TX-EVICT-01>> evicts a whole FVT to exactly 0.0; `modules/S1-UNCLAIMED.repl`
;;   <<TX-S1-01>> drives the same sweep through a COLLECT instead.
;;
;; AND THE SOLVENCY INVARIANT, worth one read at the end -- per reward token, the
;; book must not exceed what custody holds:
;;
;;   (let ((sc (ouronet-ns.AQP-ANK.GOV|AQP|SC_NAME)) (t "GAS-8Nh-JO8JO4F5"))
;;     [ (ouronet-ns.DPTF.UR_AccountSupply t sc) ])
;;
;;   compared against the Σ of that token's `available + zombie + royalty` from
;;   the step-5 read. Measured 2026-12-06 BEFORE this round: six of seven tokens
;;   reconciled to the cent and GAS carried a +77,619.67 SURPLUS, which is the
;;   AQP contract's own IGNIS working balance (AQP|SC_NAME is the IGNIS
;;   interactor for several legs of this family) and not reward money. So expect
;;   held >= book on every token, with GAS well above.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; CHAIN GUARD FIRST (7.24). Every row above lives on chain 0; other chains hold
;; the TABLE and no rows, where `update` aborts with "row not found". The guard
;; makes this file safe to broadcast rather than safe only if aimed correctly.
(if (= "0" (at "chain-id" (chain-data)))
    (let
        (
            (lanes:[string]
[ "BloodshedTreasury-x_P-KU2bWWt9|AURYN-8Nh-JO8JO4F5"
                  "BloodshedTreasury-x_P-KU2bWWt9|WSTOA-8Nh-JO8JO4F5"
                  "CodingDivisionTreasury-x_P-KU2bWWt9|WSTOA-8Nh-JO8JO4F5"
                  "CompanySharesTreasury-x_P-KU2bWWt9|GAS-8Nh-JO8JO4F5"
                  "CustodiansVault-ps_bB-76OYCJ|GAS-8Nh-JO8JO4F5"
                  "NosferatuTreasury-VbI5pmK2CWEf|WSTOA-8Nh-JO8JO4F5"
                  "OuroLpFarm-x_P-KU2bWWt9|GAS-8Nh-JO8JO4F5"
                  "OuroLpFarm-x_P-KU2bWWt9|PVESTA-U5CAW3ZhwPuD"
                  "SnakesTreasury-x_P-KU2bWWt9|GAS-8Nh-JO8JO4F5"
                  "SnakesTreasury-x_P-KU2bWWt9|OURO-8Nh-JO8JO4F5"
                  "SubsidiaryTreasury-x_P-KU2bWWt9|GAS-8Nh-JO8JO4F5"
                  "SubsidiaryTreasury-x_P-KU2bWWt9|WSTOA-8Nh-JO8JO4F5"
                  "WonderCoachTreasury-VbI5pmK2CWEf|WSTOA-8Nh-JO8JO4F5" ])
        )
        (acquire-module-admin ouronet-ns.RPS)
        (map
            (lambda (k:string)
                (update ouronet-ns.RPS.FVT|T|RPS|Global k {"unclaimed-count": 0}))
            lanes)
    )
    "not chain 0 -- these lanes hold no rows here, nothing to repair")
