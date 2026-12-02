# RPS — extracted rationale

<!-- purpose: verbatim `;;` rationale blocks moved out of 04_RPS.pact for deploy-size headroom. -->

**Moved, not dropped.** `04_RPS.pact` is the one module in this tree that sits against the
per-transaction byte cap — 376,000 emitted, and a module cannot be split across
transactions. Owner ruling 2026-12-01: *"we need to trim the comment, were deploying code,
and less comment, its eating into the amount of code we can deploy."*

So the fourteen largest pure-`;;` blocks live here instead, **verbatim**, each keyed by the
function it was attached to and the line it came from. Every site in RPS carries a
one-line pointer back. Nothing was summarised and nothing was deleted: these blocks are
this repo's defect ledger in situ, and losing them would cost more than the bytes are worth.

Extracted 2026-12-01. 14 block(s), 11,640 bytes freed in the module.

## `P|UR_IMP` — from `04_RPS.pact:274`

```
        ;;DEFAULT ADDED 2026-09-14 (owner ruling). This was a bare `read`, which RAISES
        ;;`No value found in table <M>_P|MT for key: InterModulePolicies` when the row does not
        ;;exist -- i.e. before ANY module has registered. P|UEV_IMC is built on this, so in that
        ;;window the inter-module gate answered with a raw table error naming a row key instead of
        ;;refusing cleanly. Surfaced by the X-01 repair, which removed the harness registration
        ;;that had been creating the row as a side effect.
        ;;
        ;;The default is the module's OWN SECURE capability guard, which is exactly what
        ;;P|A_AddIMP already seeds the row with. So reader and writer now agree on what an
        ;;unregistered policy list contains, and the gate's answer is the same before and after
        ;;the first registration: satisfiable only from inside this module.
```

## `P|A_Define` — from `04_RPS.pact:467`

```
    ;;PureV39 — THE THIRD STATE OF THE DSA LANE PIN, and it exists because two states could not
    ;;tell "pays flat on purpose" from "is not a delegation vault". `dsa-family-id` reads:
    ;;    BAR ("|")      -> not a delegation vault. Every ordinary aggregator, and every FVT row
    ;;                      written before PureV39. The lane guard is silent.
    ;;    CT_DSA_FLAT    -> a delegation vault its manager declared LADDERLESS. PLAIN lanes only.
    ;;    "F|t0|t1|t2"   -> a delegation vault with a pinned ladder. PLAIN, or that family.
    ;;Collapsing the middle onto BAR is what made it necessary: a flat vault would then accept a
    ;;MULTIPLET_BASE lane on ANY family, and -- since the pin would still be BAR afterwards -- a
    ;;SECOND one on a DIFFERENT family. That is precisely the mixing the pin exists to prevent,
    ;;reachable only through the vaults that opted out of laddering.
    ;;It cannot collide with a real family id: those are `F|` + THREE pipe-separated token ids
    ;;(`F|OURO-98c4|AURYN-98c4|ELITEAURYN-98c4`), and this has one segment.
```

## `FVT|XE>ADMIT-DELEGATION` — from `04_RPS.pact:597`

```
                ;;===> SHAPE-AGNOSTIC SINCE PureV39. These two bindings used to be five, three of
                ;;     them bronze/silver/golden reads, and they made this capability admit
                ;;     TRIPLETS ONLY -- a single-score agency aborted in the `let`, on a bare read
                ;;     of SCR|T|Triplet, before any enforce here could name the reason.
                ;;
                ;;     OWNER RULING, 2026-11-24: "triplet was a case of our current vault design
                ;;     ... But triplet is not the only allowed." The authority rung is now asked
                ;;     for rather than assumed: `URC_ScoreEntityAnchorId` answers SILVER for a
                ;;     triplet and the score itself for a single, so the ownership and aqpool
                ;;     clauses below are UNCHANGED in meaning and now true of both shapes.
```

## `URC_FvtPendingExists` — from `04_RPS.pact:1822`

```
    ;;====  THE TEMPLATE RULE -- derived in ONE place  ====
    ;;ONE FUNCTION DEFINES "THE SHAPE OF A SCORE", and both sides call it: the LATCH snapshots
    ;;what it returns, and the CHECK compares against what it returns. That is deliberate and it
    ;;is the whole structural point of this block.
    ;;
    ;;This subsystem has paid three times for the opposite -- one quantity with several readers,
    ;;each carrying its own copy of the rule. V37 fixed the capture reader that was DISPLAYED,
    ;;V41 the one that was the NUMERATOR, V42 the DENOMINATOR, the IDEAL and a hand copy in a
    ;;read module. A template whose "what gets latched" and "what gets accepted" were written out
    ;;twice would be the same defect with a new name, and it would present as a farm that
    ;;refuses a score identical to its own exemplar.
```

## `UEV_AddRewardLinkContext` — from `04_RPS.pact:2980`

```
            ;;THE DSA LANE PIN (PureV39). A delegation vault's lanes are scoped to ONE multiplet family,
            ;;fixed by the vault manager at C_DefineDelegationVault. BAR means UNPINNED -- every ordinary
            ;;aggregator and every row written before V39 -- so the guard is silent for them.
            ;;IT BINDS LADDER LANES ONLY, keyed on PLAIN rather than on `family = BAR`, so the default for
            ;;any future reward kind is PINNED. A flat VESTA lane on a pinned vault must still be addable.
            ;;IT RUNS AFTER THE KIND DISPATCH, NOT BEFORE: placed first it SHADOWS the BAR message above,
            ;;which `dsa-grand-tour` <<GT-12>> pins BY NAME. Moving it later costs nothing -- the
            ;;transaction aborts either way and both messages stay reachable.
            ;;Full note: rps-design-notes.md 1
```

## `XI_ToggleScoreEntityLink` — from `04_RPS.pact:3809`

```
            ;;===>S1 T8 / T9 (2026-11-09)=== move this member's legs between EARNING and DORMANT.
            ;;A disabled member earns nothing from new injections but can still COLLECT what it accrued --
            ;;owed-but-not-earning, which is exactly `dormant`. Leaving the legs in `earning-leg-count`
            ;;reads HIGH and the sweep never fires; leaving them out of BOTH reads LOW and the sweeper takes
            ;;a disabled member's rewards. Neither do-nothing option is available.
            ;;IT MOVES THE WHOLE EARNING-USER COUNT, not only the owed ones, to avoid a per-user scan on a
            ;;point-write admin op. That OVERCOUNTS `dormant` and can STALL the sweep -- dust RETAINED, not
            ;;dust misallocated, bounded to the abnormal state, and T9 reverses it exactly on re-enable.
            ;;PER LANE, because `dormant-claim-count` is per (fvt, reward-token) and the earning count is
            ;;not. The loop is over LANES (a handful), never over users.
            ;;Full note: rps-design-notes.md 6
```

## `XI_TransferRewardDptfFromVault` — from `04_RPS.pact:3965`

```
            ;;UNREACHABLE FROM THE LIVE PATH SINCE 2026-10-28, and kept deliberately.
            ;;<CC_Collect> -- the only caller -- now enforces a positive claimable AFTER the
            ;;stream drip, so a non-positive payout refuses there and never arrives here. This
            ;;branch is what ALLOWED the defect: it turned a correct zero into a SUCCESSFUL
            ;;transaction that emitted no transfer and still billed 57 IGNIS.
            ;;
            ;;It stays as a floor rather than becoming an <enforce>, because an <XI_> must not
            ;;enforce and because a future caller reaching this with a zero should still write
            ;;nothing rather than abort a batch mid-way. If a second caller ever appears, it owns
            ;;the same refusal its predecessor does -- that is the thing to check, not this line.
```

## `XI_TransferRewardDptfFromVault` — from `04_RPS.pact:4036`

```
                                            ;;THE LADDER COILS AS AQP|SC_NAME, 2026-10-29. It coiled as <collector>, which worked only
                                            ;;because a self-collect is signed BY the collector; reward EVICTION has no such signature, so
                                            ;;the ladder was reachable by the beneficiary alone. ONE core now serves collect and evict.
                                            ;;AMOUNTS ARE IDENTICAL -- only the endpoints move, at a cost of one extra transfer leg.
                                            ;;THE SKIP BRANCHES CARRY THE WHOLE PAYOUT: no hop 1 => the collector takes the whole payout as
                                            ;;token-0; no hop 2 => ALL of rbt1, not the keep-share. Getting this wrong short-pays a
                                            ;;beneficiary by exactly the amount a rounding skip was meant to preserve.
                                            ;;Full note: rps-design-notes.md 3
```

## `XI_1|BookCollectUnclaimed` — from `04_RPS.pact:4093`

```
        ;;SECURE: granted by XI_2|BumpRpsGlobalUnclaimed (underlying W_).
        ;;IDEMPOTENCY GUARD. A caller is in the claimant set iff it still has weight, OR it has
        ;;unsettled pending -- the same rule the STAKE path uses to LEAVE the set, so reader and writer
        ;;agree on who is counted:
        ;;   deb == 0 AND pending  > 0  -> unstaked with a live claim; retire them now   (decrement)
        ;;   deb == 0 AND pending == 0  -> already retired at unstake, or never counted   (no-op)
        ;;Without it, any zero-weight account could decrement the counter for somebody else.
        ;;ORDERING IS LOAD-BEARING: PHASE 3 runs BEFORE the PHASE 2 pending reset, after which
        ;;`pending` is 0 for everyone and the two cases above are indistinguishable. The two phases
        ;;touch disjoint state, so the swap is observationally inert for every other caller.
        ;;Full note: rps-design-notes.md 5
```

## `XI_1|BookCollectUnclaimed` — from `04_RPS.pact:4115`

```
            ;;S1 (2026-11-09): A COLLECT RETIRES THE LEG WHENEVER IT ZEROED A CLAIM, staked or not.
            ;;THE CONDITION IS `pending > 0` ALONE. It was `deb == 0 AND pending > 0` -- retire only an
            ;;account that had already UNSTAKED -- so a still-staked account that collected to zero was
            ;;never retired and the dust sweep was unreachable. It is restored at the next accrual by
            ;;`XI_2|RestoreUnclaimedFromCounts` if it is still staked.
            ;;A DORMANT LEG IS RETIRED FROM BOTH COUNTERS (T4): `deb == 0` means it earns nothing next
            ;;accrual, so leaving it in `dormant-claim-count` holds the restored figure permanently high.
            ;;ORDERING IS LOAD-BEARING: PHASE 3, BEFORE the PHASE 2 pending reset, after which no condition
            ;;here could distinguish a leg that had a claim from one that never did.
            ;;Full note: rps-design-notes.md 8
```

## `XI_FixUserMemberDebIn` — from `04_RPS.pact:4852`

```
                    ;; 4. TRUE triplet: re-snapshot the lanes so contrib-weight / total-lane-weight track the new
                    ;;    deb. Bookkeeping only — the paying weight is read live (URC_ScoreEntityUserWeight) since
                    ;;    2026-10-08 — but a maintained column that silently diverges is how the lane defect hid.
                    ;; Both branches must yield an OutputCumulator: this `if` is the LET'S VALUE,
                    ;; and the let is the true arm of the needs-fix `if`, so it is this function's
                    ;; return. A bare `true` here typechecks at parse and dies at runtime --
                    ;; "argument is bool, but expected object{IgnisCollectorV4.OutputCumulator}",
                    ;; five suites deep inside CC_Collect. XI_SyncTripletLaneWeights already ends
                    ;; on UC_EmptyOc, so the two arms agree.
```

## `XI_ReleaseStream` — from `04_RPS.pact:5133`

```
                    ;;1b. RESTORE unclaimed-count · S1 T2.
                    ;;T2 IS THE TRANSITION EASIEST TO MISS, and missing it is the dangerous direction: a streamed
                    ;;lane's claimables go positive as the CLOCK moves, with no injection at all. Restore only at
                    ;;inject (T1) and such a lane reads LOW, so `= 1` fires while other legs are owed and the
                    ;;sweeper takes their rewards. Any implementation of S1 that handles only T1 is wrong.
                    ;;GUARDED ON `total > 0.0`, like the distribute: a drip that released nothing made no claimable
                    ;;positive. `XI_ReleaseStream` is called at the top of inject AND of collect, so this runs often
                    ;;and must be inert when it has no work.
                    ;;Full note: rps-design-notes.md 11
```

## `XI_FvtInjectCore` — from `04_RPS.pact:5201`

```
                    ;;===>PHASE 4.1=== RESTORE unclaimed-count from `earning-leg-count + dormant-claim-count`.
                    ;;This slot was a comment for as long as it existed, inherited from the `coin` vault where the
                    ;;reset was removed CORRECTLY -- it reset to `nzs`, which cannot see an account that unstaked
                    ;;while still owed. Inheriting the conclusion without the reason cost the sweep entirely: with
                    ;;NO restore the count only falls at an unstake, so on a live aggregator it never reaches 1.
                    ;;Measured on mainnet 2026-11-08, it exceeded the positive-claimable leg count on ALL ELEVEN
                    ;;live lanes. The dormant half is exactly the set `nzs` was blind to. Two point reads and one
                    ;;write -- O(1), so inject stays agnostic to the number of legs.
                    ;;AFTER PHASE 2+3, NOT BEFORE: the distribute is what makes the claimables positive.
                    ;;Full note: rps-design-notes.md 7
```

## `XI_1|BookUnclaimedForFvtRewardLine` — from `04_RPS.pact:5552`

```
            ;;S1 (2026-11-09): THIS SITE MAINTAINS `earning-leg-count` -- the (user, member) legs that will
            ;;RECEIVE a share of the next accrual -- and moves a leg into `dormant-claim-count` when it
            ;;leaves with a live claim. `unclaimed-count` is RESTORED at accrual from `earning + dormant`
            ;;and DECREMENTED at collect; see XI_1|BookCollectUnclaimed, XI_2|RestoreUnclaimedFromCounts.
            ;;T7 (stake) DELIBERATELY DOES NOT TOUCH `unclaimed-count`. Staking grants future accrual, not a
            ;;present claim -- the new staker's claimable is 0 until the next inject or stream release.
            ;;Counting it now holds the count above the collectable leg count and makes `= 1` unreachable,
            ;;which is the defect this whole scheme exists to repair.
            ;;Full note: rps-design-notes.md 9
```
