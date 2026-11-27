# FVT — design notes, moved out of the module to keep it deployable

`1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact` is the second-largest file in the tree, and on
2026-11-26 it stopped fitting in one transaction: **377,362 bytes** of source emitted **374,146**
in upgrade mode against a **368,000-byte** cap — over by 6,146. PureV44 had left it with **59
bytes** of headroom and the V45 capabilities and clients spent them. The deploy size charge grows
as the **seventh power** of transaction size, so a comment costs real gas — and **52.7%** of this
module was prose (92 KB of `;;`, 107 KB of `@doc`).

**Nothing here was deleted.** Every note below is the verbatim text that used to sit in the
module, moved so the bytes stop riding on every deploy. Each one is cited from its site as
`;;Full note: fvt-design-notes.md N` (or, inside a docstring, `\ Full note: fvt-design-notes.md
N`), and the module keeps the *operative rule* — what the code does and what would break if you
changed it. What moved out is the **evidence**: the incident, the measurement, the alternatives
that were tried.

The split is deliberate and it is the one to maintain. A rule with no reason beside it gets
"simplified" by the next reader; a reason with no rule beside it is an essay. Keep the rule in the
module, keep the reason here, and keep the pointer between them. This is the same treatment
`04_RPS.pact` received one day earlier — see [`rps-design-notes.md`](rps-design-notes.md), which
is the pattern this file mirrors. Sections **1–22** were `;;` comment blocks; **23–30** were
`@doc` strings, which are the half that is easy to break — a Pact `@doc` uses `\` line
continuations and closes on a `"`, so a bulk regex over one drops the terminator and the module
stops parsing. Rewrite a docstring whole, including its closing quote, and re-run
`REPL/Kursan/farm-mixed-scores.repl` after **every** pass.

> If you are about to add a long comment to `05_FVT.pact`: **add it here instead.** The relocation
> took the source from 377,362 to **339,921** bytes — 37,441 out, 9.9% of the file — which leaves
> roughly **31,000 bytes** of headroom under the cap. Past that point no cap change or transaction
> split can recover it: a Pact module cannot be split across transactions, and a module's name is
> its storage identity, so its tables cannot move.

---

## 1. The maturity fail-fast in `FVT|C>RELEASE-SPECIAL-CUSTODIAL`

*Was `05_FVT.pact:716-731`.*

```
;;MATURITY, CHECKED HERE TOO -- AS A FAIL-FAST, NOT AS A SECOND RULE. `VST|XE>UNSLEEP`
;;remains the authoritative gate, and this asks the question using VST'S OWN culling
;;function, so there is one rule with two call sites rather than two rules that could
;;disagree.
;;
;;It is here because the alternative wastes the caller's gas and, worse, made the
;;failure hard to reason about: without it a premature release ran the ENTIRE unwind --
;;draining the tracker and reversing every score -- and only then aborted inside VST.
;;On chain the transaction rolls back so nothing is lost, but it burns the full cost of
;;work that was never going to commit, and in the REPL the caught abort left the
;;partial writes visible, which is how this was noticed.
;;SLEEPING ONLY, and the guard upstream is what makes that total: a custodial row
;;can exist only for a `Z|` leg on an aqp-class-0 pool
;;(`FVT|C>ORTO-FUNGIBLE-STAKE-FLOW` #8), so there is exactly one metadata shape to
;;read here. Asking VST'S OWN culling function keeps one rule with two call sites
;;rather than a local re-derivation free to disagree with the authoritative gate.
```

## 2. The TF stake validation ledger -- items 8 and 9, and the phase map

*Was `05_FVT.pact:1637-1652`.*

```
;;
;;8] transfer / custody (phase 1 — not re-validated here)
;;8a] owner signer proof — AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY (CAP_StakeOwner)
;;8b] TFT IMC + AQP|SC_NAME vault governor — AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY (P|AQP|CALLER, AQP|GOV)
;;
;;9] admission-time only (not re-checked at stake)
;;9a] score LP denominator vs pool pair — C_AddScore admission
;;9b] FVT common-denominator vs member scores — C_AddScoreEntity admission
;;9c] aqpool-link slot assignment — C_AddScore / C_RevokeScore
;;
;;--- UrStoa canonical phases (see map above CC_TrueFungibleStakeFlow) ---
;; PHASE 1   1.1–1.3 AQP-POOL custody
;; PHASE 2   FVT::XI_RpsPreScore
;; PHASE 3   3.1 TF anchors; 3.2/3.3 reserved
;; PHASE 4   SCR::XE_ApplyTrueFungibleStakeDelta
;; PHASE 5   5.1 unclaimed; 5.2 checkpoint
```

## 3. The two halves of the custody rule

*Was `05_FVT.pact:1671-1701`.*

```
;;
;;THE TWO HALVES OF THE CUSTODY RULE.
;;
;;CUSTODY FOLLOWS THE MULTIPLIER, NOT THE PREFIX, and getting that wrong in
;;either direction does real damage.
;;
;;CUSTODY FOLLOWS THE INSTRUMENT: `Z|` sleeping yes, everything else no.
;;
;;A SLEEPING batch is a COMMITMENT. Its multiplier is scaled by the term the lock
;;still has to run, so it prices time the holder has promised -- and nothing but
;;custody makes that promise real. On the ordinary path the tracker names the
;;staker as owner, so they could take a twenty-five-year rate and withdraw in the
;;next block.
;;
;;A HIBERNATING batch is not, and this is an owner ruling (2026-10-10) rather than
;;an inference: `mx-hibernated` is FLAT, the holder may unstake at any moment with
;;no penalty, and leaving hibernation itself already costs a decaying burn fee.
;;There is no promise to enforce and nothing to gamble, so requiring custody would
;;only take away a freedom the design grants on purpose.
;;
;;SCOPED ON THE PREFIX, AND IT WAS BRIEFLY SCOPED ON THE POOL CLASS TOO -- `Z|`
;;AND aqp-class 0 -- because a `Z|` satellite on a class-1 pool used to score
;;ZERO (the `"of-skip"` fallthrough), and locking an asset for a quarter century
;;in exchange for nothing is worse than the gamble this rule closes. That
;;conjunct is gone because the zero is: class-1 satellites now score like the
;;native token times their multiplier. The narrower rule was right for the code as
;;it was, and would have been wrong for the code as it is -- which is why it is
;;written here rather than remembered. See DEFECT-LEDGER 8.39.
;;
;;`custodial` is the tracker owner column naming the pool instead of the staker,
;;which is the whole custody mechanism.
```

## 4. Custody was mandatory, then was retired for a maturity lock

*Was `05_FVT.pact:1746-1793`.*

```
;;8] CUSTODY IS MANDATORY WHERE A DURATION MULTIPLIER IS EARNED, AND FORBIDDEN ELSEWHERE.
;;   A sleeping or hibernating batch earns a multiplier scaled by the time its lock
;;   still has to run -- up to the score's full ceiling. That rate prices a COMMITMENT,
;;   and on the ordinary path there is none: the tracker names the staker as owner, so
;;   they may unstake in the very next block and keep the batch. They would collect a
;;   25-year rate for one block of real lock-up, which is the exact gamble the duration
;;   curve was built to close -- closing it in the multiplier while leaving this path
;;   open would have MOVED the hole rather than filled it.
;;   Under custody the batch is held to term (`CAP_StakeOwner` refuses the staker,
;;   because the owner column is the pool), so the commitment the rate prices is real.
;;
;;   STAKE DIRECTION ONLY, deliberately. Gating the UNSTAKE too would trap any
;;   user-owned sleeping position that already exists -- the custodial release requires
;;   the pool in the owner column and would refuse it -- turning a pricing rule into an
;;   asset lock. Refusing the ENTRY is sufficient: no new user-owned sleeping position
;;   can be created, and anything prior keeps its ordinary exit.
;;
;;   AND IT IS ALSO WHY CUSTODY IS REFUSED ELSEWHERE rather than merely not required:
;;   the only exit from a custodial row is `CCp_ReleaseSpecialCustodial`, which
;;   dissolves through `VST::XE_Unsleep` and resolves the native counterpart via
;;   `DPOF::UR_Sleeping`. A native or hibernating batch has nothing there, so that
;;   exit would refuse forever while the ordinary unstake could no longer find a row
;;   keyed to the staker -- unreachable from both directions (DEFECT-LEDGER 8.38/8.39).
;;
;;   Two enforces rather than one combined, because a test can only tell two refusals
;;   apart by their MESSAGE -- a single "paths must match" would make the two failures
;;   indistinguishable from outside, which is how a shadowed gate hides.
;;REPLACED 2026-10-11 BY A MATURITY LOCK. Owner ruling: the staker stays in the
;;owner column and names a beneficiary; what holds the position to term is an
;;explicit refusal to unstake early, not a different name in one column.
;;
;;THE HOLE THIS CLOSES IS THE ONE THE OLD COMMENT DESCRIBED, filled where it
;;actually is. "The tracker names the staker as owner, so they may unstake in the
;;very next block and keep the batch -- a 25-year rate for one block of real
;;lock-up." Custody closed that by making the staker not the owner. The lock closes
;;it by making the early exit itself refuse, which is the same guarantee without
;;taking the asset's ownership away, and ownership is what had been welding the
;;BENEFICIARY to the claim on the principal.
;;
;;WHY THIS IS SAFE WITHOUT A TRANSFER LOCK: the batch already leaves the staker on
;;the ORDINARY path too (`transfer-sender` is the user in both flows), so a staker
;;cannot move what they no longer hold. Custody was never possession; it was one
;;column. Verified against `XI_OrtoStakePhases`' own docstring.
;;
;;NOW THE UNSTAKE DIRECTION, WHICH THE OLD RULE DELIBERATELY AVOIDED. It avoided it
;;because gating the unstake would have trapped a user-owned position whose only
;;exit was the custodial release. That reason is gone: the exit is the ORDINARY
;;unstake, the owner column names the staker, and this guard EXPIRES by itself.
```

## 5. PRODUCED-TRIAGED -- the seven AQP existence guards

*Was `05_FVT.pact:2463-2470`.*

```
;;PRODUCED-TRIAGED (_eagerlet --produced, 2026-09-16): this message claims EXISTENCE, and a
;;hard read of the same subject raises before it can say so. Not actionable in isolation --
;;it is one of SEVEN AQP guards sharing one root cause and one blocker: the readers are
;;shared with the INFO_ previews, and `Stage_02/[6.5]_AQP-INFO.repl` is DELIBERATELY
;;fixture-free (it passes "SCR-x"/"DPNF-x" to all 83 AQP readers because AQP prices are
;;argument-independent) and PINS those aborts. Defaulting a shared reader turns a pinned
;;expect-failure red. Full reasoning at 02_SCORE.pact's SCR|XI>X_ISSUE-NF-SCORE-DEFINITION
;;and DEFECT-LEDGER G-37..G-41 + 7.2b; 7.3 records the same blocker for RT-K-007's preview half.
```

*Was `05_FVT.pact:2551-2558`.*

```
;;PRODUCED-TRIAGED (_eagerlet --produced, 2026-09-16): this message claims EXISTENCE, and a
;;hard read of the same subject raises before it can say so. Not actionable in isolation --
;;it is one of SEVEN AQP guards sharing one root cause and one blocker: the readers are
;;shared with the INFO_ previews, and `Stage_02/[6.5]_AQP-INFO.repl` is DELIBERATELY
;;fixture-free (it passes "SCR-x"/"DPNF-x" to all 83 AQP readers because AQP prices are
;;argument-independent) and PINS those aborts. Defaulting a shared reader turns a pinned
;;expect-failure red. Full reasoning at 02_SCORE.pact's SCR|XI>X_ISSUE-NF-SCORE-DEFINITION
;;and DEFECT-LEDGER G-37..G-41 + 7.2b; 7.3 records the same blocker for RT-K-007's preview half.
```

*(Both sites carried this text verbatim; one note now serves both.)*

## 6. Signature enforcement moved to the capabilities

*Was `05_FVT.pact:2483-2486`.*

```
;; SIGNATURE ENFORCEMENT MOVED TO THE CAPABILITIES (2026-11-25). It was here, on
;; `fvt-owner`, which is correct for the one path that existed then and impossible for
;; admission: there the FARM OWNER signs while the SCORE belongs to the registrant.
;; FVT|C>ADD-SCORE-ENTITY / REGISTER / ADMIT each enforce the right party themselves.
```

*Was `05_FVT.pact:2573-2576`.*

```
;; SIGNATURE ENFORCEMENT MOVED TO THE CAPABILITIES (2026-11-25). It was here, on
;; `fvt-owner`, which is correct for the one path that existed then and impossible for
;; admission: there the FARM OWNER signs while the SCORE belongs to the registrant.
;; FVT|C>ADD-SCORE-ENTITY / REGISTER / ADMIT each enforce the right party themselves.
```

*(Both sites carried this text verbatim; one note now serves both.)*

## 7. The binary-`or` arity break

*Was `05_FVT.pact:2526-2538`.*

```
;;FIXED 2026-09-12, owner-ruled. This was a THREE-argument `or`, and Pact's `or` is
;;BINARY -- it raised `Attempted to apply a closure to too many arguments` instead of
;;evaluating. The outer `(or mosaic ...)` SHORT-CIRCUITS and every FVT built so far is
;;mosaic, so the broken branch had never been reached and the fault was invisible.
;;It was not a mute message: the ADMITTING modes failed identically to the refusing one,
;;so no NON-MOSAIC FVT could admit a triplet in ANY mode.
;;Owner ruling: "triple or or multiple or is not allowed. instead use fold construction
;;using or over false." -- which is also the `or` analogue of the 3+ boolean rule already
;;in CLAUDE.md for `and`. `fold` is not short-circuiting, but all three disjuncts here are
;;comparisons on already-bound locals, so evaluating all three is free.
;;The legal 2-argument twin is UEV_AddScoreEntityScoreContext above, which always worked.
;;Pinned by REPL/Kursan/dsa-grand-tour.repl <<GT-16>> section 03, which now drives all
;;three modes against a non-mosaic vault. 2026-09-12-binary-or-arity-break.md
```

## 8. Hibernation is checked first

*Was `05_FVT.pact:2611-2618`.*

```
;; FIRST, and deliberately so. Hibernation is a property of the PAIR alone, so it is
;; decidable before any token wiring is examined, it is the cheapest check here (two
;; reads), and it is a hard REACHABILITY gate: if a pair is hibernated, nothing else
;; about the family matters because no collect can ever run. Ordering it first also
;; makes it isolable by a test -- a hibernated pair reports hibernation rather than
;; whichever token guard happened to fire first. The token guards below stay reachable
;; for every non-hibernated input, which is the normal case (nothing is hibernated by
;; default), so this hides nothing. See this function's @doc for why it must exist.
```

## 9. The lane's own minimum inject, and why it binds streams too

*Was `05_FVT.pact:2678-2693`.*

```
;; THE LANE'S OWN FLOOR. Sits AFTER the row-exists check because it reads that row.
;; `> 0.0` above is not a floor in any meaningful sense: the stale-fix loop runs
;; regardless of `amount`, so one smallest unit buys a full force-fix of the entire
;; present membership. Defaults to CT_DEFAULT_MIN_INJECT; owners raise it per lane.
;;
;; THE RATIONALE ABOVE IS THE INSTANT PATH'S, AND THIS UEV IS SHARED -- corrected
;; 2026-10-25. `FVT|C>INJECT-STREAM` composes this same context, so the floor binds
;; streams too, but the stale-fix argument does NOT apply there: the stream path has no
;; fix loop at all (that is the whole reason the drift-lock / stream-eligible latches
;; exist). It is kept on the stream path for a DIFFERENT and genuine reason: a stream
;; occupies one of the lane's 49 FVT|RPS|Stream positions for its whole duration, so
;; without a floor a dust stream squats a scarce slot for up to 365 days. The
;; stream-shaped guard against degeneracy is UEV_StreamParams' minimum DRIP RATE
;; (STREAM_MIN_UPS); this floor is the slot-occupancy half. Both bind, for reasons that
;; are not interchangeable -- which is why neither comment should be read as covering
;; the other path.
```

## 10. The two `enabled` gates removed from the collect path

*Was `05_FVT.pact:2753-2778`.*

```
;;TWO `enabled` GATES WERE REMOVED HERE ON 2026-11-09, and they were one flag doing two
;;jobs. `reward-enabled` and `ScoreEntityLink.enabled` both mean "stops EARNING from new
;;injections" -- the UI says so of the member toggle in as many words: *"A disabled
;;member earns nothing from new injections; its already-accrued rewards are untouched."*
;;Enforced HERE they also meant "cannot COLLECT what it already earned", so that promise
;;was false and an owner could strand rewards people had already been credited.
;;
;;THERE WAS NO ESCAPE HATCH, which is what made it a strand rather than a delay: this
;;same validator guards `FVT|XE>EVICT-REWARD`, so the owner who flipped the flag could
;;not evict around it either. And membership is PERMANENT -- `SCR|Schema.fvt-link` is
;;write-once with exactly one writer in the tree and `BAR` can never be written back --
;;so the toggle cannot have meant "remove from the aggregator". Stopping accrual is the
;;only thing it can mean.
;;
;;ACCRUAL IS STILL GATED, AND BY ITS OWN GUARD ON ITS OWN PATH -- verified, not assumed:
;;  - `UEV_InjectContext` enforces `UR_FVT-RG|RewardEnabled`, so a disabled lane takes
;;    no injection;
;;  - the settle set is built by filtering on `UR_FVT-SEL|Enabled` (`04_RPS.pact`
;;    `settle-scores`), so a disabled member receives no share and is excluded from the
;;    `total-deb-score` mirror sync -- which is why a disable/unstake/re-enable cycle
;;    keeps that accounting correct.
;;Each flag is enforced on the ADMISSION path by a DIFFERENT enforce. Deleting these two
;;removes the payout block and changes nothing about who earns.
;;
;;WHAT IS DELIBERATELY NOT RELAXED: the row-existence checks above. A link that was never
;;created has nothing accrued, so refusing it is not a strand.
```

## 11. The two-tier RPS phase ledger, and the Block L lifecycle map

*Was `05_FVT.pact:2888-2940`.*

```
;; WU_Fvt|FvtId — select key; WU not needed.
;;
;; FVT|T|MemberUserWeight  Key = <User-ID> | <FVT-ID> | <Score-Entity-ID>
;;
;;
;;
;;
;;{5.6}  Aux/X
;; [XI]
;;
;;
;;1]INJECT Rewards (farm: require total-ghost-tvl-weight S > 0)
;;  1a] Tier-2: current-rps (G) += reward-amount / S
;;  1b] Update <available-rewards> = (+ <available-rewards> <reward-amount>)
;;  1c] Update <unclaimed-count> = <nzs-count> (aggregate across members; semantics TBD)
;;
;;2]STAKE / UNSTAKE (per beneficiary, per employed member score, per reward DPTF)
;;  UrStoa XI_URV|UpdatePendingRewards ≡ phase 2.1 only (bank pending at OLD indices).
;;  LP vs non-LP: phase 1 custody + phase 2.3 SCORE dispatch differ by score-class;
;;  phase 2.1 settle is the same Tier-1 deb×(L_i−last_rps) for every employed score with fvt-link≠BAR.
;;  Tier-2 (farm class-0 FVT only) splits injections across member scores by ghost TVL weight W_i.
;;  2.0] Ensure FVT|T|RPS|User row (UrStoa: insert user with last-rps=current index if absent)
;;  2a] Tier-2: farm class-0 earned = floor(W_i×(G−g_i), 48); vault/treasury earned = floor(D_i×(G−g_i), 48);
;;       if total-deb > 0: L_i += floor(earned/total-deb, 48); flush pending-member-rewards into L_i when deb appears;
;;       else pending-member-rewards += floor(earned, reward DPTF decimals); g_i := G
;;  2b] Tier-1: pending-rewards += deb_user×(L_i−last_rps_user) — read deb_user from SCORE (OLD, pre-2.3)
;;       do NOT advance last-rps here (UrStoa UpdateUserRPS ≡ phase 2.4 XI_CheckpointStakeRps)
;;  2c] SCORE stake path updates user deb / score totals — phase 2.3 XE_ApplyTrueFungibleStakeDelta
;;  2d] nz / unclaimed bookkeeping — phase 2.35 XI_BookStakeUnclaimedCounts (after SCORE; UrStoa UpdateNZS is in SCORE nzs-count)
;;  2e] last-rps_user := L_i — phase 2.4 only (after NEW deb is known if needed)
;;
;;3]UNSTAKE — same settle order as STAKE (2a then 2b before mutating deb)
;;
;;4]COLLECT
;;  4a] Repeat 2a (member Tier-2 settle) then 2b with current deb for reward line
;;  4b] Decrement available-rewards by payout
;;  4c] Dust / last-claimer rule on available-rewards vs pending
;;  4d-4f] pending and unclaimed-count updates; last-rps_user := L_i
;;
;;5]SWP / AQP — SWP|Pairs.stoa-value updated by TS01 swap/liquidity txs (no FVT call from SWP).
;;  FVT lazy-sync on reward entry (C_AddScoreEntity, C_Inject, XI_SettleStakePendingRewards phase-2 entry, CC_Collect):
;;  read SWP::UR_StoaValue via ScoreEntityLink.swpair; if W_live ≠ W_cached settle Tier-2 at old W_i; write W_i; fix S.
;;
;; --- Block L · Lifecycle XI (C_Issue / C_AddScoreEntity / …) ---
;;   C_Issue / C_RotateOwnership / C_Control / C_SetCommonDenominator
;;     └ XI_IssueFvt / XI_RotateOwnership / XI_Control / XI_SetCommonDenominator
;;   C_AddScoreEntity / C_ToggleScoreEntityLink
;;     └ XI_AddScoreEntity / XI_ToggleScoreEntityLink
;;   C_AddRewardLink / C_ToggleRewardLink
;;     └ XI_AddRewardLink / XI_ToggleRewardLink
;;   C_Inject — phased recipe (see canonical inject map above C_Inject)
;;   CC_Collect — phased recipe (see canonical collect map above CC_Collect)
;;
```

## 12. The lifecycle block map -- Blocks A, B, D and E

*Was `05_FVT.pact:2990-3022`.*

```
;;
;; --- Block D · Inject (UrStoa C_URV|Inject / XI_URV|Inject analogue) ---
;;   C_Inject — phased recipe in C_ body (no monolithic XI_Inject)
;;     ├ XI_SyncFarmGhostTvlForInject (farm-only wrapper)
;;     ├ TFT::C_Transfer
;;     ├ WU_RpsGlobal|CurrentRps
;;     └ WU_RpsGlobal|AvailableRewards
;;
;; --- Block E · Collect (UrStoa C_URV|Collect analogue) ---
;;   CC_Collect — phased recipe in C_ body (same structure as C_Inject / CC_TrueFungibleStakeFlow)
;;     ├ XI_TransferRewardDptfFromVault            (coin 1 · URC_CollectClaimableRewards inside)
;;     ├ WU_RpsGlobal|AvailableRewards decrement (coin 5 · pre-reset URC read)
;;     ├ WU_RpsUser|PendingRewards reset           (coin 2)
;;     ├ XI_BookCollectUnclaimed                    (coin 3)
;;     └ WU_RpsUser|LastRps checkpoint             (coin 4)
;;
;;
;; --- Block A · Phase 4.5 FVT total-deb mirror (post-SCORE) ---
;; --- Block A · Phase 4.7 FVT user-presence ADD (M3 #12 / H4 sweep enumeration) ---
;;
;; --- Block A · Phase 2.1 settle (CC_TrueFungibleStakeFlow) ---
;;   XI_RpsPreScore — orchestrator: ghost TVL → ensure rows → bank pending
;;     └ (map) → XI_1|EnsureScoreRewardRows, XI_1|BankScorePendingRewards
;;
;; --- Shared deb-staleness FIX (M3 #12 — used by CC_Inject AND collect PHASE 6 backstop) ---
;; --- Shared inject-CORE + cross-module XE_ building blocks (CC_Inject FVT-local; MTX|n|C_Inject via MTX-AQP) ---
;;
;; --- Block B · Phase 3 anchor refresh (CC_TrueFungibleStakeFlow · 3.1) ---
;;   XI_RefreshTrueFungibleStakeAnchors
;;     ├ AQP-ANK::XE_UpdateTrueFungibleUserAnchorValues
;;     └ AQP-POOL::XB_SetBenDptfAnkSyncCount
;;
;; --- Anchors (AQP-ANK · TF stake only) ---
```

## 13. UrStoa canonical inject / collect -- the phased model

*Was `05_FVT.pact:3826-3862`.*

```
;;
;; ═══════════════════════════════════════════════════════════════════════════
;; UrStoa canonical inject / collect — phased model (00_StoaSandbox/coin.pact)
;; ═══════════════════════════════════════════════════════════════════════════
;;
;; INJECT — C_URV|Inject / XI_URV|Inject
;; PHASE 0 — FVT farm pre-inject (architecture adaptation; UrStoa ≡ N/A):
;;   0.1 Ghost TVL lazy sync (all enabled ScoreEntityLinks)   XI_1|SyncFarmGhostTvlForEmployedScores
;; PHASE 1 — Custody (coin step 0):
;;   1.1 Transfer reward DPTF patron → AQP|SC_NAME      TFT::C_Transfer
;; PHASE 2 — RPS global index (coin step 1 · XI_URV|UpdateVaultRPS):
;;   2.1 current-rps G += floor(R / S, 48)              WU_RpsGlobal|CurrentRps
;; PHASE 3 — Reward vault balance (coin step 2 · XI_URV|UpdateVaultSupply):
;;   3.1 available-rewards += R                           WU_RpsGlobal|AvailableRewards
;; PHASE 4 — Unclaimed policy (coin step 3 · comment-only):
;;   4.1 Do NOT reset unclaimed-count on inject         N/A
;;
;; COLLECT — C_URV|Collect (00_StoaSandbox/coin.pact L1804–1827)
;; PRE — claimable amount (UrStoa let-binding · URC_URV|ClaimableRewards; includes dust rule):
;;   URC_CollectClaimableRewards — inside phase 1 / 5 XIs after FVT phase 0 accrual
;; PHASE 0 — FVT two-tier accrual prelude (README §4a; UrStoa ≡ N/A — not in C_URV|Collect):
;;   0.1 Ghost TVL lazy sync (farm, this score)         XI_1|SyncFarmGhostTvlForEmployedScores
;;   0.2 Tier-2 member settle (README 2a)               XI_2|SettleMemberTier2
;;   0.3 Tier-1 accrue pending at current deb (2b)    XI_2|BankUserTier1Pending
;; PHASE 1 — Payout custody (coin step 1 · C_Transmit URV|KONTO→account):
;;   1.1 Transfer reward DPTF AQP|SC_NAME → patron      XI_TransferRewardDptfFromVault
;; PHASE 2 — User row (coin step 2 · XI_URV|ResetPendingRewards):
;;   2.1 Zero pending-rewards on RPS|User               WU_RpsUser|PendingRewards
;; PHASE 3 — Unclaimed (coin step 3 · XI_URV|UpdateUnclaimedCount false when user-supply=0):
;;   3.1 FVT adapt: decrement when deb-score = 0        XI_BookCollectUnclaimed
;; PHASE 4 — Checkpoint (coin step 4 · XI_URV|UpdateUserRPS vault current-rps):
;;   4.1 FVT adapt: advance last-rps to L_i               WU_RpsUser|LastRps
;; PHASE 5 — Global vault (coin step 5 · XI_URV|UpdateVaultSupply available-rewards false):
;;   5.1 Decrement available-rewards by payout          WU_RpsGlobal|AvailableRewards
;;       (ICO slot after phase 1, before phase 2 — same URC read as UrStoa available-rewards let)
;; ═══════════════════════════════════════════════════════════════════════════
;;
```

## 14. The inject function matrix -- NAIVE vs FRESH

*Was `05_FVT.pact:3863-3892`.*

```
;; ───────────────────────────────────────────────────────────────────────────
;; INJECT FUNCTION MATRIX — all three route through the ONE core XI_FvtInjectCore
;; ───────────────────────────────────────────────────────────────────────────
;;   Entrypoint (Talos wrapper)        Farm(0,LP)  Vault(1,TF/OF)  Treasury(2,SF/NF)  Divisor  Tx
;;   CORRECTED 2026-09-29 -- this header still carried the PRE-RULING mapping
;;   `Vault(1,TF/SF/NF) Treasury(2,OF)`, which is exactly the pair the 2026-09-19 owner
;;   ruling REVERSED in URC_ScoreClassMatchesFvtClass ~1000 lines below. The function was
;;   fixed and documented; this comment was not, so the file stated both mappings and the
;;   wrong one came first. A comment cannot be gate-diffed, which is why it outlived the
;;   defect it described -- and why it got quoted into a UI design before anyone re-read
;;   the function. Live rule: farm<->LP(0), vault<->TF/OF(1/2), treasury<->SF/NF(3/4).
;;   C_Inject   (AQP-FVT|CC_Inject)        yes           yes               yes          naive    1
;;   CC_Inject  (AQP-FVT|CC_Inject)       yes           yes               yes          fresh    1
;;   MTX|2|C_Inject defpact (C_2|Inject)  yes           yes               yes          fresh    2*
;;   (* spike fallback for CC_Inject — up to 2×N_FIX stale stakers across 2 steps)
;;
;;   NAIVE  = distribute over the CURRENT divisor (may be deb-lagged; self-heals at each staker's collect).
;;   FRESH  = scan URH_FvtStalePresentUsers + FIX every stale member first (settle@old-deb → refresh SCORE deb
;;            → resync), so the distribution reflects LIVE debs and is fair across stakers. HEAVY (R3 `CC_`).
;;
;;   ALL FVT classes are deb-stale-exposed, so all three serve all classes:
;;    · Vault/Treasury: inject divisor = maintained SCR/FVT total-deb-score mirror (stale-able).
;;    · Farm: Tier-1 denominator S is fresh (ref-RPS::URC_FarmInjectDenominatorFresh), but the Tier-2 per-member
;;      L_i-advance divisor is SCR|ScoreTotalDebScore — stale-able for singular / non-true-triplet members
;;      (e.g. a mosaic farm carrying a singular score). True-triplet members are deb-based too since 2026-10-08
;;      and the fix no-ops on them.
;;   Inject cost scales with MEMBER count (employed score-entities; a triplet = ONE member): a 4-member farm
;;   costs one member-iteration more than a 3-member farm.
;; ───────────────────────────────────────────────────────────────────────────
;;
```

## 15. Who pays for the forced fix

*Was `05_FVT.pact:3979-4013`.*

```
;; WHO PAYS FOR THE FIX DEPENDS ON WHO CAUSED IT (owner ruling, 2026-10-23).
;; Injecting is PERMISSIONLESS -- any account may fund an enabled lane -- so the
;; forced-fix count, which the fixed user reimburses in IGNIS at HIS next collect,
;; is only recorded when the FVT's OWN OWNER is the one injecting:
;;
;;   owner injects      → XE_FixUserFvtDebPenalizedIn  (fix + record the 2e)
;;   anyone else injects → XE_FixUserFvtDeb            (fix, record NOTHING)
;;
;; The reason is whose cost it actually is. The owner funds his own aggregator as
;; routine upkeep -- probabilistically he is the one injecting most often, because
;; dispersing rewards is why he created it -- so the fix is part of running it, and
;; the users whose staleness forced the extra work carry it. A STRANGER funding
;; someone else's aggregator is doing something optional and unsolicited; letting
;; him bill third parties for it would mean one client can raise another client's
;; collect price at will. Bob injecting and un-staling Alice is between clients:
;; Alice is fixed, and pays nothing for it.
;;
;; This also closes the dust-grief: `CC_Inject` has NO minimum amount beyond > 0.0,
;; so before this branch a stranger could inject one smallest-unit and force-bill
;; every stale member in the FVT. Now that costs the victims nothing.
;;
;; NOT APPLIED to `CCp_FvtFixSlice` / `CCp_InjectFixChunk`, which are EXECUTORLESS
;; BY DESIGN -- they carry no caller identity to compare, and giving them one is an
;; interface change. They still always penalize; revisit when that fallback is wired.
;;
;; THE NON-OWNER BRANCH IS HEAVIER, and the reason is worth stating so nobody
;; "optimises" it by accident. `XE_FixUserFvtDebPenalizedIn` takes the HOISTED
;; `members` / `reward-rows` computed once above; `XE_FixUserFvtDeb` re-derives
;; both INSIDE itself (`URH_FvtEnabledScoreEntityIdsForFvt` +
;; `URH_FVT-RG|EnabledRewardRows`, two heavy selects), so a stranger's inject costs
;; 2N heavy reads against the owner's 2. It is used anyway because it is the only
;; NON-PENALIZED fixer already on `AcquisitionRewardPerShareV8` -- a hoisted-list
;; variant would be a new interface member, i.e. a V2→V3 bump and the whole AQP
;; cascade, for an efficiency gain on the cheaper of the two paths. Fold it in if
;; that cascade happens for another reason; do not open one for this alone.
```

## 16. Say what phase 0 did -- the `FVT|C>UNSTALED` event

Same incident as 26, told from the emit site rather than from the capability.

*Was `05_FVT.pact:4033-4047`.*

```
;;SAY WHAT PHASE 0 DID. Added 2026-10-27 after an owner compared two injects of
;;the SAME lane -- 486,732 gas then 388,534 -- and reasonably suspected a
;;regression, because the two transactions carried the IDENTICAL five events.
;;They were not identical: the first fixed the FVT's stale stakers and the
;;second had none left to fix ("fixing the whole scanned set ⟹ ZERO stale
;;afterward"), so ~98k of settle-at-old-deb + SCORE-deb refresh + resync
;;happened once and was invisible. Every write in that loop goes through
;;RPS|XE>WRITE, which composes SECURE and is NOT @event, so nothing announced
;;it. The forced-fix COUNT was persisted and readable via UR_FVT-FFC|Count --
;;the data existed, the SIGNAL did not, and a 98k gas swing with no event is
;;indistinguishable from a bug to anyone reading the chain.
;;
;;EMITTED EVEN WHEN ZERO, deliberately. "Phase 0 ran and found nothing" is the
;;answer that settles the question; an event that only fires on the expensive
;;path leaves the cheap path looking like the broken one all over again.
```

## 17. The collect core, extracted 2026-10-29

*Was `05_FVT.pact:4906-4929`.*

```
;; ═══════════════════════════════════════════════════════════════════════════
;; THE COLLECT CORE, EXTRACTED 2026-10-29 -- so EVICTION runs the same code
;; ═══════════════════════════════════════════════════════════════════════════
;; <CC_Collect> was the only way to run a collect, and it opens with
;; <CAP_EnforceAccountOwnership executor> -- the claimant signing for its own
;; claim. Reward EVICTION is the same operation triggered by the FVT OWNER for
;; somebody else, so it cannot pass that check and cannot reuse the function.
;;
;; Rather than write the phases a second time, they are split into three pieces
;; both paths share. BYTE-FOR-BYTE IDENTITY BECOMES STRUCTURAL: evict and
;; self-collect do not merely agree, they execute the same function.
;;
;; THE SPLIT POINT IS THE ENFORCE, and it is forced rather than chosen. The
;; claimable check must run AFTER the drip (a streamed lane reads zero before it)
;; and an <XI_> must not enforce -- so the drip and the payment cannot be one
;; function. Each caller drips, enforces, then pays, which is the order
;; <CC_Collect> already had.
;;
;; PHASE 7 IS A THIRD PIECE because only self-collect charges it. Owner ruling,
;; 2026-10-29: eviction ZEROES the accumulated forced-fix penalty instead of
;; billing it -- with an automaton evicting daily a user might never self-collect,
;; so the count would grow unpayable and the deterrent would become a trap.
;; Keeping it out of <XI_CollectPay> is what makes that a structural property of
;; the eviction path rather than a flag someone can get wrong.
```

## 18. PHASE 3 runs before PHASE 2 and after PHASE 5

*Was `05_FVT.pact:5047-5065`.*

```
;;STILL BEFORE PHASE 2 (2026-09-14) and STILL AFTER PHASE 5, and both
;;halves of that are load-bearing:
;;  - BEFORE PHASE 2, because after the pending reset `pending` is 0 for
;;    everyone and no test here could distinguish "retiring now" from
;;    "retired long ago" -- which is how an already-exited account could
;;    decrement the counter a second time.
;;  - AFTER PHASE 5, because PHASE 5's payout read consults the claimant
;;    count itself to decide whether this caller SWEEPS the lane.
;;    Decrementing first would show the last claimant a count of 0, the
;;    sweep branch would not be taken, and the remainder would be
;;    stranded -- the defect, reintroduced by the fix.
;;
;;MOVED INSIDE PHASE 5's `let` ON 2026-11-09 so it can be handed
;;`payout` -- the figure PHASE 5 ACTUALLY PAID. It must not re-derive
;;that itself: PHASE 5 has already decremented available-rewards, so a
;;re-read returns 0 for the caller that just swept the lane and the
;;retirement silently does not fire (measured: the sweep paid correctly
;;and the count stopped at 1 instead of 0). Threading it also means the
;;counter and the payment can never disagree.
```

## 19. Why the eviction capabilities are not `@event`

*Was `05_FVT.pact:5143-5148`.*

```
;;NOT @event (owner ruling, 2026-10-06, StoicSyntax-Prefixes.md Sec2): only the MAIN
;;capability of a C_/A_ entrypoint is evented. This carried one until 2026-11-18 and
;;the harm was OBSERVED HERE -- one eviction emitted EIGHT identical
;;FVT|XE>EVICT-REWARD events beside the one EVCT|C>FULL-EVICT, which is what the
;;ruling means by "poisons the well": one operation that emits two events is
;;indistinguishable, to anything reading the chain, from two operations.
```

*Was `05_FVT.pact:5223-5228`.*

```
;;NOT @event (owner ruling, 2026-10-06, StoicSyntax-Prefixes.md Sec2): only the MAIN
;;capability of a C_/A_ entrypoint is evented. This carried one until 2026-11-18 and
;;the harm was OBSERVED HERE -- one eviction emitted EIGHT identical
;;FVT|XE>EVICT-REWARD events beside the one EVCT|C>FULL-EVICT, which is what the
;;ruling means by "poisons the well": one operation that emits two events is
;;indistinguishable, to anything reading the chain, from two operations.
```

*(Both sites carried this text verbatim; one note now serves both.)*

## 20. Nothing to collect is a refusal, not a no-op

*Was `05_FVT.pact:5412-5434`.*

```
;;NOTHING TO COLLECT IS A REFUSAL, NOT A NO-OP. Owner ruling, 2026-10-28, after a
;;live collect of 0.000000000000 on mainnet
;;(_n8jEM6Pu5lZn7kVVnaqsPieo6IJwcEakC_TF5CiiTw): it emitted FVT|C>COLLECT, emitted
;;IGNIS|C>COLLECT for 57, emitted NO DPTF transfer, and reported success. The user
;;paid to move nothing.
;;
;;It was not a bug in the arithmetic. Chain state showed the holder's <last-rps>
;;exactly equal to the global <current-rps>, pending 0, no stream on the lane -- a
;;correct zero. The defect is that a correct zero was ALLOWED TO BILL:
;;XI_TransferRewardDptfFromVault short-circuits a non-positive payout to an empty
;;cumulator, so the transaction succeeded while doing nothing.
;;
;;WHY HERE AND NOT IN THE DEFCAP. <UEV_CollectContext> runs before
;;XE_ReleaseStream, and a lane carrying a live stream has a claimable that is
;;ZERO BEFORE THE DRIP and positive after it. Checking in the defcap would refuse
;;exactly the streamed collects that are legitimate -- a stricter gate that is
;;WRONG, which is worse than the one it replaces.
;;
;;WHY NOT IN THE XI_ THAT ALREADY HAS THE VALUE. It would be free there -- the
;;payout is already bound -- but an <XI_> must not enforce (StoicSyntax: every
;;check belongs above the write layer), and exactly ONE XI_ in the sovereign tree
;;breaks that today. Nine C_/CC_ carry an <enforce>, two of them in this module.
;;The cost is one extra URC read over rows this transaction has already touched.
```

## 21. UrStoa canonical stake/unstake -- the phased model

*Was `05_FVT.pact:5453-5484`.*

```
;;
;; ═══════════════════════════════════════════════════════════════════════════
;; UrStoa canonical stake/unstake — phased model (00_StoaSandbox/coin.pact)
;; ═══════════════════════════════════════════════════════════════════════════
;;
;; PHASE 1 — Custody (AQP-POOL): move assets + record trackers before RPS/SCORE.
;;   1.1 Transfer asset user↔vault           UrStoa ≡ X_UR|Transfer
;;   1.2 Per-pool tracker row                 UrStoa ≡ N/A (implicit single vault)
;;   1.3 Cross-pool beneficiary rollup        UrStoa ≡ N/A (TF / DPTF ANK only)
;;
;; PHASE 2 — FVT RPS prelude (at OLD deb/L_i, before SCORE mutation):
;;   2.1 Ghost TVL sync (farm Tier-2)         UrStoa ≡ N/A
;;   2.2 Ensure RPS Member + User rows        UrStoa ≡ insert UrStoaVaultUser if !IzAccount
;;   2.3 Bank pending at OLD deb × ΔL_i       UrStoa ≡ XI_URV|UpdatePendingRewards
;;
;; PHASE 3 — Anchors (AQP-ANK promile refresh after custody, before SCORE):
;;   3.1 DPTF anchor refresh                  UrStoa ≡ N/A · TF only (XI_RefreshTrueFungibleStakeAnchors)
;;   3.2 DPSF anchor refresh                  UrStoa ≡ N/A · DPDC son=true (incremental nonces + amounts)
;;   3.3 DPNF anchor refresh                  UrStoa ≡ N/A · DPDC son=false (incremental nonces)
;;
;; PHASE 4 — SCORE weight mutation:
;;   4.1 Vault aggregate totals               UrStoa ≡ XI_URV|UpdateVaultScore
;;   4.2 User base/boosted/deb triple         UrStoa ≡ XI_URV|UpdateUserScore
;;   4.3 NZS count delta                      UrStoa ≡ XI_URV|UpdateNZS
;;
;; PHASE 5 — FVT RPS post-SCORE (after nz state known):
;;   5.1 Global unclaimed-count               UrStoa ≡ XI_URV|UpdateUnclaimedCount
;;   5.2 Advance user last-rps to NEW L_i     UrStoa ≡ XI_URV|UpdateUserRPS
;;
;; Flow slots: TF=1.1–1.3,3.1 | OF=1.1–1.2 (1.3/3.x comment-only) | DPDC=1.1–1.2 + 3.2 or 3.3
;; ═══════════════════════════════════════════════════════════════════════════
;;
```

## 22. The REPL bootstrap post-condition self-check

*Was `05_FVT.pact:6207-6212`.*

```
;;UNREACHABLE BY A NEGATIVE TEST: this is a POST-CONDITION self-check, not an
;;input guard. It asserts that XE_CreateFvtLink on the line above actually wrote
;;the link, so the only way to trip it is to break XE_CreateFvtLink itself -- no
;;argument to this helper can do it. Worth keeping (a silent no-op write here
;;would produce a vault that looks bootstrapped and is not), but it is not
;;coverage, and this helper is REPL-only in any case.
```

*Was `05_FVT.pact:6247-6252`.*

```
;;UNREACHABLE BY A NEGATIVE TEST: this is a POST-CONDITION self-check, not an
;;input guard. It asserts that XE_CreateFvtLink on the line above actually wrote
;;the link, so the only way to trip it is to break XE_CreateFvtLink itself -- no
;;argument to this helper can do it. Worth keeping (a silent no-op write here
;;would produce a vault that looks bootstrapped and is not), but it is not
;;coverage, and this helper is REPL-only in any case.
```

*(Both sites carried this text verbatim; one note now serves both.)*

## 23. The farm template gate -- why it is called from the `C_` bodies

*Was `05_FVT.pact:2200-2245`.*

```
@doc "THE FARM TEMPLATE GATE -- one predicate, called from every CLIENT FUNCTION that \
    \ can put a member into a farm: C_AddScoreEntity, C_RegisterScoreEntity, \
    \ C_AdmitScoreEntity, and the enable branch of C_ToggleScoreEntityLink. \
    \ \
    \ CALLED FROM THE `C_` BODIES AND NOT FROM THE DEFCAPS, which is where every other \
    \ admission rule in this module lives, and the exception is forced rather than \
    \ chosen. The unlatched branch needs the ENABLED-MEMBER COUNT, which is a `select` \
    \ over FVT|T|ScoreEntityLink, and PACT REFUSES A TABLE SCAN INSIDE A DEFCAP that is \
    \ acquired in a nested capability context -- MEASURED, not assumed: putting it in \
    \ FVT|C>ADD-SCORE-ENTITY aborted AQP-BOOT Step 11 with \"Operation disallowed in \
    \ read-only or sys-only mode\" at URH_FvtEnabledScoreEntityIdsForFvt. \
    \ (FVT|C>LATCH-STREAM-ELIGIBLE does the same scan in a defcap and works, because it \
    \ is acquired at the top of its own C_ rather than underneath another module's \
    \ capability -- so the rule is about the nesting, not the defcap alone.) \
    \ \
    \ THE COST OF THAT: a door added later does NOT inherit this gate the way it would \
    \ inherit one composed into the capability. There are four doors today and they are \
    \ listed above; a fifth must call this explicitly. That is a worse property than \
    \ the capability placement and it is written down here rather than left to be \
    \ discovered by the first person who adds one. \
    \ \
    \ BOTH SITES OR NEITHER. Guarding admission alone is walked around in three steps: \
    \ add a conforming score, disable it, enable a non-conforming one. That is the same \
    \ reason `UEV_StreamEligibleMemberOk` is checked in both places, and this sits \
    \ beside it rather than anywhere else so the pair stays visible. \
    \ \
    \ CLASS 0 ONLY. A vault or treasury is single-user by construction -- admission \
    \ enforces `score-owner = fvt-owner` -- so there is nobody to protect it from and \
    \ the rule would only cost its owner flexibility. Owner ruling: \"the rest, vaults, \
    \ treasuries, are meant to be used by the same user. Only farms must function in \
    \ this manner, admitting other scores.\" \
    \ \
    \ TWO STATES, and the unlatched one is the subtle half: \
    \ \
    \   LATCHED    the candidate must match the pinned shape. \
    \   UNLATCHED  the farm must have NO enabled member yet. A farm at one enabled \
    \              member and no template REFUSES a second, which is what forces the \
    \              latch to happen while there is still exactly one member to take the \
    \              template FROM. Without this the template could be skipped forever by \
    \              never latching, and the feature would be advisory. \
    \ \
    \ Owner ruling: \"with one score added, latching must happen ... if the score is \
    \ wrong it can be disabled, meaning zero scores are added; adding now another score \
    \ should be seen as the first one again.\" Disabling the lone member therefore \
    \ returns the farm to the first branch, which is the escape hatch for a wrong first \
    \ pick -- available right up until the latch."
```

## 24. `CC_ReassignTrueFungibleStakeBeneficiary` -- partial by design, and why `CC_` not `CCp_`

*Was `05_FVT.pact:4387-4418`.*

```
@doc "Redirect PART OR ALL of a staked true-fungible position's EARNINGS from \
    \ <current-beneficiary> to <new-beneficiary>. <owner> stays the tracker owner \
    \ throughout; the asset does not move. Works on either leg of a pool's canonical \
    \ asset -- native or its `F|` frozen counterpart -- since <dptf-id> is a free \
    \ parameter, not a native-only assumption. \
    \ \
    \ PARTIAL BY DESIGN, unlike the OF/collectable reassigns: a TF position carries no \
    \ nonce, so <amount> may be any value up to the current (pool, dptf-id, owner, \
    \ current-beneficiary) balance -- the owner splits a position across two \
    \ beneficiaries by reassigning less than the full balance, or moves it whole by \
    \ reassigning all of it. \
    \ \
    \ NAMED `CC_`, NOT `CCp_` (StoicSyntax-Prefixes.md 2.2 'Recipe axes'), checked \
    \ deliberately rather than copied from its OF/collectable siblings' names: `p` means a \
    \ Hydra parallel SLICE of a preflight-partitioned sweep, which this is not -- one \
    \ (owner, beneficiary, amount) tuple, one atomic transaction, no preflight. `CC` IS \
    \ earned, by `URHC_BuildStakeSettleBundle` below. \
    \ \
    \ TWO PHASE-CHAIN RUNS WITH THE ASSET PINNED, same mechanism as \
    \ `CC_ReassignOrtoStakeBeneficiary` (whose own name has the identical `p` question, \
    \ unresolved -- it is deployed, this is not): `move-asset` false gates phase 1.1 and nothing \
    \ else, so an UNSTAKE-shaped run vacating <current-beneficiary> and a STAKE-shaped run \
    \ crediting <new-beneficiary> together migrate the tracker row, the cross-pool \
    \ beneficiary rollup, the ANK anchor promile, the score weight on every employed \
    \ score and both parties' RPS checkpoints -- with <owner> fixed in BOTH runs. \
    \ \
    \ THE OUTGOING BENEFICIARY IS SETTLED BEFORE THE WEIGHT LEAVES: the vacate run carries \
    \ its own settle bundle, so rewards accrued while <current-beneficiary> held the \
    \ (possibly partial) weight are credited to them first, at the weight they actually \
    \ held. \
    \ \
    \ Talos shell → AQP-FVT::CC_ReassignTrueFungibleStakeBeneficiary."
```

## 25. `CC_ReassignOrtoStakeBeneficiary` -- the new beneficiary is re-rated to the term remaining

*Was `05_FVT.pact:4230-4258`.*

```
@doc "Redirect a staked orto position's EARNINGS from <current-beneficiary> to \
    \ <new-beneficiary>. <owner> stays the tracker owner throughout; the asset does not \
    \ move; a sleeping leg still inside its maturity lock stays exactly as locked. \
    \ \
    \ TWO PHASE-CHAIN RUNS WITH THE ASSET PINNED, which is the whole implementation. \
    \ `move-asset` false gates phase 1.1 and nothing else, so an UNSTAKE run vacating \
    \ <current-beneficiary> and a STAKE run crediting <new-beneficiary> together migrate \
    \ the tracker row, the score weight on every employed score, the FVT presence flags, \
    \ the triplet lane weights and both parties' RPS checkpoints -- with `tracker-owner` \
    \ fixed to <owner> in BOTH runs, never `AQP|SC_NAME`. \
    \ \
    \ THE OUTGOING BENEFICIARY IS SETTLED BEFORE THE WEIGHT LEAVES, because the unstake \
    \ run carries its own settle bundle: rewards accrued while <current-beneficiary> held \
    \ it are credited to them at the weight they actually held. Running the legs the \
    \ other way round would hand those unclaimed rewards to the new beneficiary. \
    \ \
    \ THE NEW BENEFICIARY IS RE-RATED TO THE TERM REMAINING NOW, which is a NAMED, \
    \ DOCUMENTED CONSEQUENCE of reusing the stake/unstake machinery rather than writing a \
    \ bespoke weight-preserving mover: the stake run re-stamps `SCR|T|SleepStake`, so a \
    \ 25-year lock with ten years left re-rates to the fifteen-year rate on EVERY \
    \ reassignment, exactly as it would if the owner unstaked and restaked it themselves. \
    \ The owner never loses the position or its maturity date -- only the WEIGHT rebases \
    \ to the current remaining term, which can only ever move toward 1.0 as the lock runs \
    \ down, never past the original ceiling. A bespoke mover that preserved the exact \
    \ original weight would need new score arithmetic with no proven path through this \
    \ codebase's existing tests -- reuse was chosen because it is PROVEN, not merely \
    \ convenient, and the trade-off is stated here rather than discovered on chain. \
    \ \
    \ Talos shell → AQP-FVT::CC_ReassignOrtoStakeBeneficiary."
```

## 26. Why `FVT|C>UNSTALED` exists

Same incident as 16, told from the capability rather than from the emit site.

*Was `05_FVT.pact:1395-1421`.*

```
@doc "THE RESULT OF AN UN-STALING, for every path that performs one. ONE event per \
    \ transaction, carrying how much work actually happened: \
    \   `op`          the entrypoint that did it (CC_Inject, CCp_UnstaleAll, ...) \
    \   `subject`     the fvt-id, or the anchor-id for a booster sweep, or the caller for \
    \                 the self-service path -- whatever the un-staling was scoped to \
    \   `lane`        the reward token, or the boost class for a sweep, BAR when neither \
    \   `fixed-count` HOW MANY were actually refreshed -- not how many were asked for \
    \   `penalized`   whether the 2e forced-fix count was recorded against them \
    \ Event-only: it guards nothing, is never acquired with with-capability, and \
    \ `emit-event` is its sole use. \
    \ \
    \ WHY IT EXISTS, 2026-10-27. Every un-staling write runs through RPS|XE>WRITE, which \
    \ composes SECURE and carries NO @event, so the work itself was invisible. The \
    \ operation capabilities that DO fire -- FVT|C>INJECT-FIX, FVT|C>UNSTALE-ALL, \
    \ FVT|C>SWEEP-DRAIN -- announce the REQUEST (`chunk`, the page size asked for) and not \
    \ the RESULT, and FVT|C>UNSTALE-MY-SCORES carries only the caller. So a reader of the \
    \ chain could see that a sweep was ATTEMPTED and never what it DID. An owner compared \
    \ two OuroLpFarm injects -- 486,732 gas then 388,534 -- saw the identical five events \
    \ both times, and reasonably concluded the inject engine had regressed. It had not: \
    \ the first paid down the stale set and the second had nothing left to fix. The \
    \ forced-fix counts were persisted and readable via UR_FVT-FFC|Count the whole time -- \
    \ the DATA existed and the SIGNAL did not, and a ~98k gas swing with no event is \
    \ indistinguishable from a bug. \
    \ \
    \ EMITTED EVEN WHEN `fixed-count` IS 0, deliberately. 'This op ran and found nothing to \
    \ do' is the answer that settles the question; an event that fires only on the \
    \ expensive path leaves the cheap path looking like the broken one all over again."
```

## 27. `CCp_FvtFixSlice` -- the fed slice, and why the cursor pager cannot be fanned out

*Was `05_FVT.pact:3726-3754`.*

```
@doc "HYDRA FED SLICE — refresh exactly the LISTED stale members of an FVT, so a stale set \
    \ can be cleared in PARALLEL instead of one page at a time. \
    \ \
    \ WHY THIS EXISTS ALONGSIDE `CCp_InjectFixChunk`. That one takes a chunk SIZE and does \
    \ `take chunk` of the shared stale list, which makes it a sequential loop: two \
    \ transactions sent at once both read the same list and both take the same first N \
    \ users. They would do duplicate work AND record the 2e forced-fix penalty TWICE for \
    \ those users, which is not merely wasteful -- it overcharges the holder. So the \
    \ existing recipe is safe only if you never fan it out, and nothing says so. \
    \ \
    \ THIS ONE TAKES THE ACCOUNTS. The caller reads `URH_FvtStalePresentUsers`, splits it \
    \ into DISJOINT slices and sends them together; disjoint slices touch disjoint users \
    \ and cannot collide. \
    \ \
    \ AND IT FILTERS TO CURRENTLY-STALE INSIDE THE TRANSACTION, which is what makes an \
    \ OVERLAPPING or REPLAYED slice harmless rather than expensive: a user another slice \
    \ already refreshed reads fresh here and is skipped, so no second penalty is recorded. \
    \ That filter is the whole difference between 'parallel' and 'parallel and safe'. \
    \ \
    \ THE STALENESS ITSELF IS NOT A FREEZE, and deliberately: adding or revoking a score \
    \ entity makes members stale, but a stale member only mis-states reward SHARES, never \
    \ the base -- stake and unstake stay exactly correct. The protection is already at the \
    \ point that matters: `CC_InjectFinalize` enforces that NO stale present user remains \
    \ before any reward is injected. So holders are never trapped; the work simply has to \
    \ be done before the next inject. \
    \ \
    \ Same capability and same price as `CCp_InjectFixChunk` -- identical work, identical \
    \ authority, only the slice SHAPE differs. EXECUTORLESS BY DESIGN (canon 2.2): the \
    \ accounts named are subjects of a refresh, not signatories."
```

## 28. `XI_1|CollectPayCore` -- `move` is the only thing the two callers disagree about

This docstring also carried a MERGE ARTEFACT: the line *"shared verbatim by `<CC_Collect>`
and by the eviction path."* appeared twice, once in the new opening and once again inside the
`ORIGINAL DOC FOLLOWS` block it was pasted above — along with a dangling `<collector> is the
REWARD` fragment the second copy interrupted. The verbatim text below preserves both so the
artefact is on record; the module now carries one copy and the fragment is repaired.

*Was `05_FVT.pact:4604-4631`.*

```
@doc "PHASES 1-6 of a collect, plus the <URCi_Collect> billing leg -- the whole payment, \
    \ shared verbatim by <CC_Collect> and by the eviction path. \
    \ \
    \ <move> IS THE ONLY THING THE TWO CALLERS DISAGREE ABOUT, and it exists so there is ONE \
    \ copy of this phase list rather than two. False omits PHASE 1 -- the token movement -- \
    \ and nothing else: the bulked eviction path pays every leg in a single \
    \ <TFT::C_MultiBulkTransfer> at the end instead of one transfer each. \
    \ \
    \ OMITTING PHASE 1 LEAVES THE VAULT ACCOUNTING INTACT, which is why this is a flag and \
    \ not a fork: PHASE 5 re-reads <URC_CollectClaimableRewards> itself and decrements the \
    \ global and member available-rewards from that read, never from anything PHASE 1 did. \
    \ PHASE 1 moves tokens; it books nothing. \
    \ \
    \ WHAT A CALLER MUST STILL DO WHEN <move> IS FALSE: read the payout with \
    \ <RPS::URC_CollectClaimableRewards> BEFORE calling this, and pay it afterwards. The \
    \ read has to happen per leg and IN ORDER -- see <AQP-EVCT::XI_EvictLegs> for why \
    \ hoisting every read to the front silently strands a lane's dust. \
    \ \
    \ ORIGINAL DOC FOLLOWS. \
    \ \
    \ <collector> is the REWARD \
    \ shared verbatim by <CC_Collect> and by the eviction path. <collector> is the REWARD \
    \ SUBJECT: its claimable is computed, its lanes are read, and every payout leg credits it. \
    \ <patron> only pays IGNIS. \
    \ \
    \ PHASE 7 IS NOT HERE. Only a self-collect charges the inject-forced-fix penalty; eviction \
    \ zeroes it. Leaving it outside makes that a property of which function the caller calls, \
    \ not of a boolean it passes."
```

## 29. Hibernated ATS pairs make a multiplet family uncollectable -- and the symmetric guard is unreachable

*Was `05_FVT.pact:2443-2460`.*

```
@doc "C_IssueMultipletFamily: distinct issued DPTF ids, distinct ATS pairs; ATS ladder must match Coil/Curl chain. \
    \ BOTH ATS PAIRS MUST HAVE HIBERNATION OFF, and that is a correctness gate rather than a \
    \ preference. The collect ladder can only ever use Coil/Curl (XI_TransferRewardDptfFromVault), \
    \ whose own capabilities refuse on hibernation -- ATSU|C>COIL enforces (not h) and ATSU|C>CURL \
    \ enforces (and (not h1) (not h2)). Their hibernated counterparts, Brumate and Constrict, take \
    \ a `dayz` lockup argument that no collect can supply: a lockup cannot be chosen per collection, \
    \ and asking the user for one at claim time is not a flow this system supports. So a family \
    \ built over a hibernated pair is not merely suboptimal, it is UNCOLLECTABLE -- every collect on \
    \ every lane using it aborts in the capability. Checked here, at family issue, because that is \
    \ the one place the operator names the pairs. \
    \ \
    \ NOT SUFFICIENT, AND THE GAP IS STRUCTURAL. ATS|S>CONTROL -> XI_Control can switch hibernation \
    \ ON afterwards, which would break every collect on this family with nothing refusing the toggle. \
    \ The symmetric guard (refuse to hibernate a pair a live family references, as C_SetMosaic is \
    \ refused while ScoreEntityLink rows exist) is NOT reachable: that check belongs in ATS, which is \
    \ STAGE 1, and the MultipletFamily table lives in RPS, which is STAGE 2 -- deploy order forbids \
    \ a Stage-1 module from reading it. Closing it would mean mirroring a lock flag onto the ATS pair \
    \ row, i.e. an AutostakeV4 schema change. Recorded, not attempted."
```

## 30. `XI_OrtoStakePhases` -- the two parameters custody needed

*Was `05_FVT.pact:5245-5266`.*

```
@doc "The ORTO stake/unstake phase chain, extracted so the ordinary flow and the CUSTODIAL \
    \ recipes run the same code instead of three copies of it. \
    \ \
    \ TWO PARAMETERS ARE WHAT CUSTODY NEEDED, and they are deliberately separate: \
    \ \
    \ `tracker-owner` vs `transfer-sender` -- the ordinary flow passes the SAME account for \
    \ both, because the staker is the holder. A custodial stake does not: the batch moves \
    \ from the USER while the tracker records `AQP|SC_NAME` as its owner. That single split \
    \ IS the custody mechanism -- the tracker key is what `CAP_StakeOwner` checks on an \
    \ unstake, so naming the pool as owner makes an early user exit fail for free, with no \
    \ new guard to write and none to forget. \
    \ \
    \ `move-asset` -- a custodial RELEASE must not hand the batch back to the account in the \
    \ owner column, because that account is the pool. It goes to VST to be dissolved and \
    \ the native counterpart goes to the staker, so phase 1.1 is skipped and the caller \
    \ does the dissolving through `VST::XE_Unsleep`. \
    \ \
    \ EVERY OTHER PHASE IS UNCHANGED, which is the point: the RPS prelude, the SCORE \
    \ unwind, the deb mirrors, the lane re-snapshot, the presence flip, the unclaimed book \
    \ and the checkpoint all behave identically whoever holds the asset. A custodial \
    \ position is an ordinary position with a different name in one column. \
    \ require SECURE, via the capability each caller already holds."
```
