# RPS — design notes, moved out of the module to keep it deployable

`1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04_RPS.pact` is the largest file in the tree, and on
2026-11-25 it stopped fitting in one transaction: the wallet refused `Deploy/PureV44/04_deploy.pact`
at **385,004 bytes**, against a largest-ever-deployed transaction of **360,363**. The deploy size
charge grows as the **seventh power** of transaction size, so a comment costs real gas — and
~44% of that module was prose.

**Nothing here was deleted.** Every note below is the verbatim text that used to sit in the
module, moved so the bytes stop riding on every deploy. Each one is cited from its site as
`;;Full note: rps-design-notes.md §N`, and the module keeps the *operative rule* — what the code
does and what would break if you changed it. What moved out is the **evidence**: the incident, the
measurement, the alternatives that were tried.

The split is deliberate and it is the one to maintain. A rule with no reason beside it gets
"simplified" by the next reader; a reason with no rule beside it is an essay. Keep the rule in the
module, keep the reason here, and keep the pointer between them.

> If you are about to add a long comment to `04_RPS.pact`: **add it here instead.** The module has
> roughly 25,000 bytes of headroom before it is undeployable by any means, and no cap change or
> transaction split can recover it — the only remedy past that point is splitting the module, and a
> Pact module's name is its storage identity, so its tables cannot move.

---

## 1. The DSA lane pin, and why it runs after the kind dispatch

*Was `04_RPS.pact:3128-3174`.*

```
===> THE PIN RUNS AFTER THE KIND DISPATCH, NOT BEFORE IT. Placed first -- which is
    where it reads best, next to the row-existence check -- it SHADOWED the BAR
    message above: a MULTIPLET_BASE lane with family BAR on a pinned vault was
    answered "must use the family the vault was defined with" instead of
    "requires a MultipletFamily id, not BAR". `dsa-grand-tour` <<GT-12>> pins that
    sentence BY NAME, and it exists to pin a REPAIR -- the 2026-09-12 hoist, whose
    whole point was that this input gets a sentence rather than a table key. A new
    guard that re-buries it would have undone the fix while reporting a refusal.
    Moving mine later costs nothing: the transaction aborts either way, and both
    messages stay reachable.
===> THE DSA LANE PIN (PureV39). A delegation vault's lanes are scoped to ONE
    multiplet family, fixed by the vault manager when the vault is defined.

    OWNER RULING, 2026-11-24: "No, not derived from the first opened agency, but
    rather it is something the vault manager defines. he defines what asset what
    pool what score family ... that pool, aka the agencies, will have."

    WHY IT MATTERS, in his words: "If we mix different scores, then the DSA logic
    and vision is busted." A delegation vault's agencies are competing offers of
    ONE thing -- same asset, same score template, same ladder -- which is what
    makes a delegator's choice between operators a choice about the OPERATOR. Two
    lanes on two families would make two agencies on one vault incomparable, and
    the quality split that pays their rungs would mean different things for each.

    BAR MEANS UNPINNED, which is every ordinary aggregator and every row written
    before PureV39 -- so this enforce is invisible to all of them and costs one
    defaulting read. The pin is only ever set by C_DefineDelegationVault.

    AND IT BINDS LADDER LANES ONLY. OWNER REQUIREMENT, 2026-11-24: "we need to make
    sure a single reward lane can also be added, for example i want to inject vesta
    to the custodians, it would be split across the whole total of the score,
    regardless of its quality."

    THE FIRST SPELLING OF THIS GUARD REFUSED EXACTLY THAT, and it would have
    shipped. It read `(or (= pin BAR) (= multiplet-family-id pin))`. A PLAIN lane
    carries `multiplet-family-id` BAR BY ENFORCEMENT -- the else-branch below
    demands it -- so on a DEFINED delegation vault, pin `F|OURO|AURYN|ELITEAURYN`,
    both disjuncts are false and a VESTA lane aborted. The pin exists to stop two
    LADDERS disagreeing about which ladder the vault pays on; a lane with no ladder
    cannot disagree with one, and refusing it removed the ONLY way to pay a
    delegation vault flat across the whole score.

    KEYED ON PLAIN, NOT ON `family = BAR`, so the default for any future reward kind
    is PINNED. The two are equivalent today -- PLAIN <=> family BAR, both directions
    enforced below -- and they stop being equivalent the moment a third kind carries
    a family. Then `family = BAR` lets it escape the pin silently, which is the
    expensive answer; being refused until someone rules is the cheap one.
```

## 2. The sweep guard is the caller's own claimable

*Was `04_RPS.pact:2381-2421`.*

```
DEFECT FIXED 2026-09-14 (owner ruling, after the STOAICO GS-06 twin was found).
Both sweep branches used to test ONLY a counter -- `gc` (global unclaimed-count) and
`mc` (member unclaimed-count) -- and return a WHOLE-VAULT figure. Those counters are
properties of the VAULT and of the MEMBER; neither says anything about the CALLER.
`deb-user` was bound directly above and used only in the else-branch, so the one value
that identifies the caller was discarded on exactly the two branches that pay out most.

MEASURED, not reasoned about. Driving [6.4]_AQP-TRIPLET-COLLECT to the wind-down where
ANHD is the sole real claimant (deb 10.0) and EMMA has fully exited (deb 0.0):

   gc=1   emma-claimable = anhd-claimable   <- the reader could not tell them apart
   EMMA (exited, deb=0) collected the sweep and the vault went to 0
   ANHD  (the rightful sole claimant)       gained 0.0

WORSE THAN THE STOAICO TWIN. There, a `last-collected-round` stamp written in another
function made the wrong number unreachable as theft, so only the preview was wrong.
Here there is NO such stamp: `UEV_CollectContext` checks pool/FVT/link/ownership and
never that the caller is a staker, holds a claim, or has already collected. And
`gc == 1` is a NORMAL END-OF-LIFE STATE, not an attack precondition.

THE GUARD WAS `deb-user > 0` UNTIL 2026-11-09, AND ITS REASONING EXPIRED WITH S1.
It was justified above as the predicate the collect path itself uses -- "
XI_1|BookCollectUnclaimed removes a caller from the claimant set exactly when its deb
reaches 0, so still-in-the-set is deb > 0". That is no longer true: under S1 a collect
retires a leg whenever it ZEROED A CLAIM, staked or not. Carrying the old guard forward
would recreate the reader-vs-writer disagreement it was written to end -- this time in
the other direction, BLOCKING a legitimate last claimant.

IT WAS ALSO WRONG IN BOTH DIRECTIONS UNDER THE NEW MEANING:
 - too NARROW -- a DORMANT leg (unstaked, still owed, or a toggled-off member) has
   deb 0 and can legitimately be the last leg owed on the lane. The old guard refuses
   it, so the remainder stays stranded exactly in the wind-down the sweep exists for.
 - not what the EMMA incident actually needed. The theft there was an exited account
   with NOTHING OWED collecting the sweep. What makes that safe is not "has stake", it
   is "is owed something".

SO THE GUARD IS THE CALLER'S OWN CLAIMABLE. It is stricter than `deb-user > 0` where
that mattered -- EMMA's own claimable was 0, so she is still refused -- and admits the
dormant last claimant that the old guard wrongly excluded. It is also the figure this
function is already computing, so reader and writer agree by construction rather than
by a cross-reference that can go stale, which is how this guard came to need rewriting.
```

## 3. The ladder coils as AQP|SC_NAME

*Was `04_RPS.pact:4131-4157`.*

```
THE LADDER COILS AS AQP|SC_NAME, 2026-10-29. It coiled as <collector>,
which worked only because a self-collect is signed BY the collector: a
coil's first leg transfers OUT of the coiler, so C_Transfer enforces its
ownership. Reward EVICTION has no such signature -- the FVT owner
triggers it for somebody else -- so this ladder was reachable by the
beneficiary alone. ATSU::XB_Coil splits funder from recipient and the AQP
remote-governor guard satisfies AQP|SC_NAME, so ONE core now serves both
collect and evict. A second ladder would be a FOURTH copy of this
arithmetic -- see AQP-RPSC::URC_CollectLadderPreview on why that is the hazard.
MODULE-QUALIFIED 2026-10-29: that reader moved out of
this module in the RPSC split, so the bare name now
points at nothing a reader of THIS file can find.

AMOUNTS ARE IDENTICAL: rbt-amount is a pure function of
(ats, rt, amount) and XE_UpdateRUR takes no account, so nothing
per-account depends on who coiled. Only the endpoints move, at a cost of
ONE extra transfer leg -- hop 1 must land at AQP|SC_NAME because its
output is SPLIT (keep-share to the collector, ladder-share coiled on),
and the keep-share then needs its own transfer.

THE SKIP BRANCHES CARRY THE WHOLE PAYOUT. The pre-fund used to send
<payout> unconditionally, so a precision-skipped hop silently left the
collector holding that portion as token-0. Sending only <amt-b> breaks
that, so each skip is now explicit: no hop 1 => the collector takes the
whole payout as token-0; no hop 2 => ALL of rbt1, not the keep-share.
Getting this wrong short-pays a beneficiary by exactly the amount a
rounding skip was meant to preserve.
```

## 4. This module should have been called AQP-RPS

*Was `04_RPS.pact:197-230`.*

```
==============================================================================
THIS MODULE SHOULD HAVE BEEN CALLED `AQP-RPS`, AND NO LONGER CAN BE.

It is the ONE member of the ten-module AQP family without the family prefix:
  AQP-ANK  AQP-SCORE  AQP-POOL  AQP-FVT  AQP-VCT  AQP-DSA  AQP-INFO
  AQP-RPSC  MTX-AQP  ...  and `RPS`.
The name was a mistake at issue, and it is now permanent. Recorded here rather
than left for the next reader to notice and wonder whether it is fixable.

WHY IT CANNOT BE FIXED. A Pact module's name IS its identity, and `deftable`
binds storage to it: redeploying as `AQP-RPS` would create EMPTY tables beside
the live ones. Modules cannot be deleted in Pact, so `RPS` would persist either
way. There is no database-level rename — this is consensus state, with no
administrative channel to rewrite a module name.

WHY MIGRATING IS WORSE THAN IT SOUNDS. Copying the rows out needs a
cross-module `keys`/`select`, which Pact admin-gates on the OWNING module —
`_conformance.py`'s `cross-module-scan` rule records the consequence: it
"aborts with `Module admin necessary for operation but has not been acquired`
for every caller on every chain -- there is no signer who can satisfy it". So
the exporters would have to be added INSIDE this module (one more RPS deploy),
every consumer re-pointed, and `RPS` would remain on chain forever as a dead
shell. A great deal of risk against a live reward ledger, for a prefix.

THE PRECEDENT IS ALREADY IN THIS TREE. DPMF was retired by ARCHIVE MODE rather
than replacement, for exactly this reason — see StoicSyntax-Prefixes.md §7.21
and CLAUDE.md: "a deployed module cannot be removed in Pact, so the live copy
stays as it is". Keep the readers, drop the writers, bump the interface; the
name survives regardless.

OWNER RULING, 2026-10-29: leave it. The sibling split out of it on the same day
carries the CORRECT name, `AQP-RPSC` (04b_RPSC.pact), so the family convention
is right from here on and this file is the single documented exception.
==============================================================================
```

## 5. The claimant-set guard, and why PHASE 3 runs before PHASE 2

*Was `04_RPS.pact:4201-4226`.*

```
SECURE: granted by XI_2|BumpRpsGlobalUnclaimed (underlying W_).
IDEMPOTENCY FIX 2026-09-14. This decremented on `deb == 0` ALONE, with no check that the
caller was ever IN the claimant set -- so any account whose weight is 0 could decrement
the counter for somebody else, once per call, for the price of gas.

WHY IT WAS REACHABLE HERE AND NOT IN THE MODEL. These phases are a port of the Stoa `coin`
UrStoa vault -- the comments still name the steps ("coin step 3"). In `coin`, step 1 is
`C_Transmit`, which routes through `X_TRANSFER` -> `UEV_Amount "Transfer requires a
positive amount"`, so a caller with nothing to collect ABORTS before step 3 is reached.
The port made its step 1 SKIP on a zero payout instead of aborting
(`(if (<= payout 0.0) (UC_EmptyOc) ...)`), and with the abort gone the decrement became
reachable by anyone. One divergence from the model, three steps away from its consequence.

THE GUARD: a caller is in the claimant set iff it still has weight, OR it has unsettled
pending. That is exactly the rule the STAKE path already uses to LEAVE the set --
XI_1|BookUnclaimedForFvtRewardLine decrements on `was-claimant AND (not is-claimant) AND
(not any-pending)`, deliberately keeping a fully-unstaked user counted while pending
remains so that this collect can retire them. So:
  deb == 0 AND pending  > 0  -> unstaked with a live claim; retire them now   (decrement)
  deb == 0 AND pending == 0  -> already retired at unstake, or never counted   (no-op)
Reader and writer now agree on who is counted, the same correction GS-07 made to P|UR_IMP.

ORDERING: CC_Collect calls this in PHASE 3, which used to run AFTER the PHASE 2 pending
reset -- by which point `pending` is 0 for everyone and the two cases above are
indistinguishable. PHASE 3 is now sequenced BEFORE PHASE 2; the two touch disjoint state
(counters vs pending-rewards) so the swap is observationally inert for every other caller.
```

## 6. A toggle moves legs between EARNING and DORMANT

*Was `04_RPS.pact:3893-3915`.*

```
===>S1 T8 / T9 (2026-11-09)=== move this member's legs between EARNING and DORMANT.

WHY A TOGGLE HAS TO TOUCH THESE COUNTERS AT ALL. A disabled member earns nothing from
new injections (`settle-scores` filters on `enabled`) but -- since F3 -- can still
COLLECT what it already accrued. So its legs are OWED-BUT-NOT-EARNING, which is
exactly `dormant`. Leave them in `earning-leg-count` and the accrual restore counts
legs that receive nothing: the count reads HIGH, never reaches 1, and the sweep stops
firing. Leave them out of BOTH and it reads LOW: `= 1` fires while the disabled
member is still owed, and the sweeper takes its rewards. That second one costs
somebody money, which is why neither "do nothing" option is available.

IT MOVES THE WHOLE EARNING-USER COUNT, NOT ONLY THE OWED ONES, AND THAT IS DELIBERATE.
Counting only the owed legs would need, per user, whether their claimable on this
member is positive -- a scan over the FVT's present users, on what is otherwise a
point-write admin op. The wholesale move OVERCOUNTS `dormant` by the users who happen
to be owed nothing, so the restored count can read high and the sweep can STALL while
a member is disabled. That degrades to dust RETAINED, never dust misallocated -- the
safe direction -- it is bounded to the abnormal state, and T9 reverses it exactly on
re-enable.

PER LANE, because `dormant-claim-count` is per (fvt, reward-token) while the earning
count is not: a member's users earn on every enabled lane, so disabling it makes them
dormant on every one. The loop is over LANES (a handful), never over users.
```

## 7. PHASE 4.1 -- restore unclaimed-count

*Was `04_RPS.pact:5224-5246`.*

```
===>PHASE 4.1=== RESTORE unclaimed-count · S1, 2026-11-09

THIS SLOT WAS A COMMENT FOR AS LONG AS IT EXISTED -- "Do not reset
unclaimed-count · UrStoa comment-only slot" -- inherited from the canonical
`coin` vault, where the reset WAS removed, and removed CORRECTLY: it reset to
`nzs`, and `nzs` cannot see an account that unstaked while still owed, so the
count read LOW, `= 1` fired while someone else was owed, and the sweeper took
their rewards. coin's live source states that reasoning twice.

WHAT WAS LOST IN INHERITING THE CONCLUSION WITHOUT THE REASON: with NO restore
at all, `unclaimed-count` only ever falls at an unstake, so on a live
aggregator it never reaches 1 and the dust sweep is unreachable. Measured on
mainnet 2026-11-08: the count exceeded the positive-claimable leg count on ALL
ELEVEN live lanes, and three lanes held a balance with ZERO collectable legs.

THE RESTORE IS SAFE BECAUSE IT DOES NOT USE A STAKE-SIDE COUNT. It is
`earning-leg-count + dormant-claim-count`, and the dormant half is exactly the
set `nzs` was blind to. Two point reads and one write -- O(1), so inject stays
agnostic to the number of legs.

AFTER PHASE 2+3, NOT BEFORE: the distribute is what makes the claimables
positive, so the count being restored has to describe the state that phase
left behind.
```

## 8. A collect retires the leg whenever it zeroed a claim

*Was `04_RPS.pact:4246-4265`.*

```
S1 (2026-11-09): A COLLECT NOW RETIRES THE LEG WHENEVER IT ZEROED A CLAIM.

THE OLD CONDITION WAS `deb == 0 AND pending > 0` -- i.e. retire only an account that
had already UNSTAKED. A still-staked account that collected to zero was never retired,
which is the whole of S1: the count only ever fell at an unstake, so on a live
aggregator it never reached 1 and the last-claimant dust sweep was unreachable.

THE NEW CONDITION IS `pending > 0` ALONE -- this leg had something to collect, and the
collect has now taken it, so it is no longer a leg with a positive claimable. It is
restored at the next accrual by `XI_2|RestoreUnclaimedFromCounts`, which counts it
through `earning-leg-count` if it is still staked.

AND A DORMANT LEG IS RETIRED FROM BOTH COUNTERS (T4). `deb == 0` means this leg earns
nothing at the next accrual, so it was counted in `dormant-claim-count`; leaving it
there would hold the restored figure permanently high and make `= 1` unreachable all
over again -- the defect, one counter over.

ORDERING IS UNCHANGED AND STILL LOAD-BEARING: this runs in PHASE 3, BEFORE the PHASE 2
pending reset, because afterwards `pending` is 0 for everyone and no condition here
could distinguish a leg that had a claim from one that never did.
```

## 9. The earning count moves here; unclaimed-count does not

*Was `04_RPS.pact:5613-5630`.*

```
S1 (2026-11-09): THE EARNING COUNT MOVES HERE, and `unclaimed-count` NO LONGER DOES.

WHY THE OLD RULE COULD NOT WORK. `unclaimed-count` was incremented when an account
became a claimant and decremented when it stopped being one -- so a STILL-STAKED
account that collected to zero was never retired. On a live aggregator the count
therefore never reached 1 and the last-claimant dust sweep was unreachable. Measured
on mainnet: the count exceeded the positive-claimable leg count on ALL ELEVEN lanes.

WHAT MOVES NOW. This site maintains `earning-leg-count` -- the `(user, member)` legs
that will RECEIVE a share of the next accrual -- and, when a leg leaves with a live
claim, moves it into `dormant-claim-count`. `unclaimed-count` itself is RESTORED at
accrual from `earning + dormant` and DECREMENTED at collect; see
`XI_1|BookCollectUnclaimed` and `XI_2|RestoreUnclaimedFromCounts`.

T7 (stake) DELIBERATELY DOES NOT TOUCH `unclaimed-count`. Staking grants future
accrual, not a present claim -- the new staker's claimable is 0 until the next inject
or stream release. Counting it now would hold the count above the number of legs that
can actually be collected and make `= 1` unreachable again, which is the defect.
```

## 10. The payout is threaded from the caller

*Was `04_RPS.pact:4230-4244`.*

```
THE PAYOUT IS PASSED IN, AND BOTH ALTERNATIVES WERE TRIED AND MEASURED WRONG.

`pending-rewards` (the first attempt) is only the BANKED part of a claim; a
staker's accrual lives in the RPS delta until collect settles it, so the field
reads 0 for the common case -- a still-staked holder collecting accrued rewards.
Measured: the first collector was paid 3.5 and the count stayed at 2.

RE-READING `URC_CollectClaimableRewards` here (the second attempt) is wrong for a
subtler reason: PHASE 5 runs BEFORE this phase and has ALREADY decremented
available-rewards, so for the LAST claimant -- the one that just swept the lane --
the re-read returns 0 and the retirement silently does not fire. Measured: the
sweep paid out correctly and the count stopped at 1 instead of 0.

So the condition must be the figure PHASE 5 ITSELF used, threaded from the caller.
That is also the only version that cannot drift from what was actually paid.
```

## 11. T2 -- the streamed-lane restore

*Was `04_RPS.pact:5152-5164`.*

```
1b. RESTORE unclaimed-count · S1 T2, 2026-11-09

T2 IS THE TRANSITION THAT IS EASIEST TO MISS, and missing it is the dangerous
direction. A streamed lane's claimables go positive as the CLOCK moves -- there
is no injection at all. Restoring only at inject (T1) would leave such a lane
reading LOW, so `= 1` fires while other legs are owed and the sweeper takes
their rewards. Any implementation of S1 that handles only T1 is wrong.

GUARDED ON `total > 0.0` FOR THE SAME REASON THE DISTRIBUTE IS: a drip that
released nothing made no claimable positive, so there is nothing to restore and
rewriting the count would only overwrite a figure the collects have been
correctly decrementing. `XI_ReleaseStream` is called at the TOP of inject and
of collect, so this runs often and must be inert when it has no work.
```

## 12. Nine FVT|C>* defcaps removed from RPS

*Was `04_RPS.pact:563-576`.*

```
NINE FVT|C>* defcaps were REMOVED here on 2026-09-10 (281 lines): ADD-REWARD-LINK,
COLLECTABLE-STAKE-FLOW, ISSUE-FVT, ORTO-FUNGIBLE-STAKE-FLOW, SET-QUALITY-SPLIT,
SET-SPLIT-MODE, TOGGLE-REWARD-LINK, TOGGLE-SCORE-ENTITY-LINK, TRUE-FUNGIBLE-STAKE-FLOW.

They were duplicates left behind when those caps moved to AQP-FVT. A Pact capability is
MODULE-SCOPED -- (with-capability (X ...)) binds the X of the CALLING module -- so RPS's
copies could never be acquired: FVT defines and acquires its own, and nothing in RPS ever
touched these. They also held 19 enforce sites that no input could reach, which inflated
the P3.3 guard-pinning worklist with impossible work.

Checked before removal: never acquired in RPS by with/require/compose-capability,
create-capability-guard, install-capability or emit-event; RPS's interface declares no
defcaps, so nothing obliged them to exist; and the only .repl mentions are COMMENTS that
cite 05_FVT.pact as their source.
```

## 13. The existence check is hoisted above the let

*Was `04_RPS.pact:591-601`.*

```
SHADOWED-GUARD FIX: the existence check used to sit BELOW the let. Three of those
bindings (TripletBronze/Silver/GoldenScoreId) are HARD reads of SCR|T|Triplet keyed by
<triplet-id>, and Pact evaluates let bindings before the body -- so a triplet that does
not exist aborted on "row not found" and this enforce was unreachable for EVERY input.
URC_TripletExists is deliberately a with-default-read so it can answer for a missing
row; it just never got the chance. Hoisted above the let so it can do its job.
THE MESSAGE STILL SAYS "Triplet", and deliberately: `dsa-grand-tour` <<GT-03>> pins
this sentence, and PureV39 widened WHAT is accepted without changing what is refused --
an id naming neither a triplet nor a score is the same mistake it always was. Rewording
it would have turned a widening into a test change, which is the shape of an
accidentally-weakened guard.
```

## 14. The new-column read guard (`contains` before `at`)

*Was repeated verbatim at 4 sites in `04_RPS.pact`; now cited from each as `rps-design-notes.md 14`.*

KEY-TESTED BECAUSE THE FIELD IS NEWER THAN THE ROWS. It was added 2026-11-09 to a
schema whose 52 rows already exist on chain, and a pre-existing row carries no such
FIELD. NOTHING DEFAULTS ONE: `with-default-read` defaults an absent ROW, and `try`
does NOT catch the failure either -- both MEASURED, not assumed, after this exact
mistake in `coin.UR_URV|VaultDormantCount` aborted every coinbase on chain 0 and
froze the braid for sixteen hours on 2026-11-09. The only form that survives is
reading the row as an OBJECT and testing `contains` before `at`. 0 is also the
correct pre-migration VALUE. The guard is NOT a substitute for
the one-shot repair that RAN ON 2026-11-10 and was then REMOVED from this module
(a migration cannot be un-deployed, only left as dead surface, so it was deleted in
the round that followed). The guard stays because the COLUMN stays absent on any row
written before that date and never touched since."

## 15. The two XE_XI_ duplicates, merged

*Was repeated verbatim at 2 sites in `04_RPS.pact`; now cited from each as `rps-design-notes.md 15`.*

MERGED 2026-11-09 FROM TWO LIVE DUPLICATES. A second copy of this function existed as
`XE_XI_BookStakeUnclaimedCounts` -- both declared in the interface, both reached: this one from VCT by
DOT-CALL, that one from FVT by MODREF, 6 and 5 call sites. They were FUNCTIONALLY
IDENTICAL: same inner `XI_`, same authority, because `RPS|XE>WRITE` and `SECURE`
grant the same thing -- that defcap only `compose-capability`s SECURE. What differed
was cosmetic: an untyped `settle-bundle` here against the schema-typed one there.

THE SURVIVOR TAKES THE STRONGER SHAPE -- the typed parameter, which matches the inner
function's own signature, so a malformed bundle is refused at the module boundary
rather than one call deeper. Nothing is relaxed: every caller already had to satisfy
that schema or the call would have failed inside.
WHY IT SURVIVED SO LONG -- a NON-CANONICAL PREFIX HID IT. `XE_XI_` has no form in the
canon, so the compound name read as a different KIND of thing rather than as a second
copy of this one. It surfaced only when the prefix sweep tried to rename it and
COLLIDED with this name. See FINDINGS-2026-11-08.md F8.

## 16. XI_2|RestoreUnclaimedFromCounts -- the accrual restore

*Was the `@doc` on `XI_2|RestoreUnclaimedFromCounts`.*

ACCRUAL (T1 inject · T2 stream release): reset this lane's `unclaimed-count` to the
number of legs that now have a positive claimable -- `earning-leg-count +
dormant-claim-count`.
THIS IS THE PHASE THE PORT LEFT AS A COMMENT. The inject core carries a named slot,
`PHASE 4.1 -- Do not reset unclaimed-count`, inherited from the canonical `coin` vault
where the reset was REMOVED because it reset to `nzs` -- and `nzs` cannot see an
account that unstaked while still owed, so the count read LOW and the sweeper took
another account's rewards. That reasoning is correct and is why this does NOT reset to
a stake-side count: the dormant legs are counted separately and ADDED back.
O(1), WHICH IS THE WHOLE REASON THE SECOND COUNTER EXISTS. Inject must not scale with
the number of legs -- two point reads and one write, no walk.
T2 IS NOT OPTIONAL. A streamed lane's claimables go positive as the clock moves, with
no injection at all; restoring only at inject would leave such a lane reading LOW and
fire `= 1` while other legs are owed.
THE APPROXIMATION, STATED: a staker whose share FLOORS to zero is counted here and
will never collect, so the count can stall above 1 and the sweep not fire. That
degrades to dust RETAINED, never dust misallocated -- the same state as before this
change, and strictly safer than the alternative of reading low.
AND IT REFUSES TO RESTORE A ZERO OVER A POSITIVE STORED COUNT, which is what makes
this phase safe on a row the 2026-11-10 repair never reached. Both counters read 0 on
a row that predates them -- correctly, because the guarded readers default rather
than abort -- so an unguarded restore would write 0 over a lane whose legs are still
owed, and the next collect would see a count below 1 and sweep the WHOLE lane to one
account. That is the one irreversible direction. Skipping the write instead leaves
the stored (over-)count in place: the sweep stalls, dust is retained, and the figure
corrects itself the moment the migration runs or any leg stakes.
THE CASE IT GIVES UP IS EMPTY: `restored = 0` means no leg earns and no leg is owed,
so there is no claimant the count could mis-pay. Such a lane's residue is reached by
the whole-aggregator evict, which zeroes each lane exactly. The deploy ORDER is
therefore no longer load-bearing for correctness -- only for how long the dust sits.

## 17. URC_MemberEffectiveCapture -- derive, do not mirror

*Was the `@doc` on `URC_MemberEffectiveCapture:decimal`.*

DSA agency inject NUMERATOR.
  external-oracle OFF  LIVE: floor(Q / unit-score), at full uptime. Nothing stored
                       is read, so a stake earns from the moment it lands.
  external-oracle ON   the member's stored, uptime-adjusted capture-weight, ZEROED
                       when this member's last oracle write has expired (now −
                       oracle-ts > the global oracle-validity, default 25h). A
                       default oracle-ts is always stale, so no entry ⇒ 0.
THE OFF BRANCH USED TO READ THE STORED WEIGHT, AND THAT WAS THE BUG. Its own doc
said \"stored weight trusted\" -- trusted, but written by nothing on the stake
path. `XE_SetMemberCapture` has exactly one caller (`XI_ApplyCapture`), which has
exactly two (`C_OracleWrite`, `C_RecomputeCapture`). Neither is a stake.
Meanwhile `URC_CaptureUnits`'s @doc claimed capture was \"refreshed on a stake, an
unstake or an oracle write\" -- a documented behaviour with no implementation.
FOUND ON MAINNET 2026-11-25, the only configuration that exposes it: a vault with
the oracle OFF and no reporter at all. `AncientHoldings` held 384,562 quintessence
= 19 live units, stored capture-weight 0, and a 10 OURO injection divided by zero
weight and went ENTIRELY to the lane's escrow. Nothing failed; nobody earned.
WHY LIVE RATHER THAN MORE WRITERS. Wiring the stake path would make the doc true
and leave the shape intact -- a mirror of a moving quantity, correct until the
next path nobody wires. Deriving removes the class. Owner ruling 2026-11-25:
\"if the oracle is off the number of units is given by the score\", and
\"everything should work without\" a recompute.
THE ON BRANCH STILL READS THE STORED WEIGHT, and must: it is capped by the
attested `nodes` and scaled by the attested `uptime`, both of which live in
DSA|Agency four modules forward and reach this row only through an oracle write.
That path refreshes itself by definition -- a reporter writing daily -- and the
expiry above already zeroes a member whose reporter has gone quiet.

## 18. URC_MemberEffectiveCaptureUnits -- the ideal half

*Was the `@doc` on `URC_MemberEffectiveCaptureUnits:decimal`.*

A delegation member's IDEAL capacity in whole units -- the inject DENOMINATOR's
contribution, and the `ideal-i` the uptime shortfall is measured against.
  external-oracle OFF  LIVE: floor(Q / unit-score). Identical to the numerator, so
                       the shortfall is 0 and nothing routes to royalty -- correct,
                       because with no reporter there is no uptime claim to fall
                       short of.
  external-oracle ON   the STORED capture-units: the attested capacity, against
                       which the uptime-adjusted weight may fall short.
WHY THIS EXISTS, AND IT IS PureV41's OWN MISS. V41 made the NUMERATOR
(`URC_MemberEffectiveCapture`) derive with the oracle off, and left two further
readers of the same stale mirror untouched: `URC_FarmInjectDenominatorFresh` --
which has FRESH in its name and was not -- and `ideal-i` in the split.
MEASURED ON MAINNET AFTER V41 SHIPPED: numerator 19, DENOMINATOR 0.
`XI_DistributeInjectAmount` takes its ESCROW branch on `denominator > 0`, so every
injection still escrowed -- 22 OURO held against an agency the chain now agreed
was worth 19 units. The second site was worse and silent: with `ideal-i` 0 against
`w-i` 19, `royalty-i = amount * (ideal-i - w-i) / S` is NEGATIVE.
ONE QUANTITY HAD FOUR READERS, each carrying its own copy of the rule, and fixing
one is what V41 did. The repair is one function per question -- this for the
ideal, `URC_MemberEffectiveCapture` for the weight -- and every caller asking.

## 19. UR_FVT|DsaFamilyId -- why the idiom is try+contains

*Was the `@doc` on `UR_FVT|DsaFamilyId:string`.*

THE DSA LANE PIN (PureV39): the multiplet family every reward lane on this
delegation vault must use, or BAR when this is not a delegation vault.
`(try {} (read ...))` + `contains`, WHICH IS THE ONLY IDIOM THAT WORKS HERE, and
the first spelling of this reader used `with-default-read` with a comment claiming
the default was \"the whole point\". IT WAS WRONG IN THE WORST AVAILABLE WAY:
`with-default-read` defaults an absent ROW, and the fourteen live
FVT|T|RewardAggregate rows EXIST -- it is the BINDING of a column they lack that
raises. So the reader would not have answered BAR for them; it would have ABORTED.
WHAT THAT WOULD HAVE COST. The only caller is `UEV_AddRewardLinkContext`, which
runs on EVERY `C_AddRewardLink` -- so between deploying this round and running the
backfill, adding a reward lane to ANY aggregator would have failed, including the
thirteen that have nothing to do with delegation. The window is as long as the
operator takes to send one more transaction, and nothing in the round would have
said so.
`_newcolumnsafety.py`'s own docstring is the authority and names all three traps:
`with-default-read` does not help, `(try 0 (at \"f\" row))` does not catch it,
and neither does `(try 0 (with-default-read ...))`. Only reading the row as an
OBJECT and testing `contains` before `at` survives -- and `try {}` covers the
absent ROW at the same time. The identical form sits three functions above this
one, on this same table, for `earning-leg-count`.

## 20. XI_1|HeterogeneousLaneRoute -- Coil/Coil, and two parameters

*Was the `@doc` on `XI_1|HeterogeneousLaneRoute`.*

Heterogeneous MULTIPLET_BASE collect: split EACH lane amount across the 3 ladder tokens per the
FVT|QualitySplit matrix (per-mille rows), aggregate the 3 tokens, then pay the WHOLE payout out
to the collector in ONE token-0 transfer and ladder it with Coil(total-t1+total-t2) on ats-01
followed by Coil(remainder) on ats-12. A Curl is a double Coil, so Coil/Coil reaches the same
place as the old Coil/Curl while buying one fewer token-0 hop, one fewer mint and one fewer
CoilData derivation. The token-1 KEPT by the collector is still derived from total-t1 alone, so
it is the pre-merge figure bit for bit; total-t2 is the dust-free remainder and carries the
merge rounding.
TAKES BOTH patron AND collector, since 2026-10-26. It used to take one parameter NAMED
`patron` and was CALLED with `collector`, then used that single value as the IGNIS payer
AND the payout recipient -- so a SPONSORED collect in heterogeneous mode billed the
collector for their own gas, while the cost mirror (which receives the real patron)
disagreed about who paid. The HOMOGENEOUS sibling always kept the two distinct; this is
now consistent with it. Unreachable on mainnet at the time of the fix -- FVT|T|QualitySplit
holds zero rows, so every live lane is HOMOGENEOUS -- and reachable the first time any FVT
owner calls C_SetQualitySplit. require SECURE.

## 21 — `UC_CapToPot`, and why the solvency cap goes in `URC_CollectClaimableRewards`

A payout is `weight × (index − checkpoint)`. The index is a **history**; the weights are a
**present**; and nothing in that expression consults the pot. RPS arithmetic is inexact by
construction, so it must round **down** every time and let dust accumulate for the last-claimant
sweep to drain. Round the other way even once — or let a weight move against a checkpoint it was
not priced for — and the lane computes more than was ever injected.

**Measured on mainnet 2026-12-05.** `OuroLpFarm|OURO` stood at `available-rewards =
-156.499164994671775788496640`, having paid out `191.686907837766101012401524` OURO more than was
injected over its life. Every AQP reward pool shares ONE custody account (`AQP|SC_NAME`), so the
excess came out of CustodiansVault's and CompanySharesTreasury's OURO. The first thing to refuse
was the DPTF debit on that shared account — four days later, in an unrelated FVT, as
`dispo capabilities exceeded`. 23 of 25 legs had already been overpaid.

**The cap belongs in `URC_CollectClaimableRewards` and nowhere else.** A collect computes the
payout **twice** — PHASE 1 moves the tokens, PHASE 5 decrements the books — and both call that one
function. Capping at PHASE 5 is too late: the tokens have moved. Capping in both is two copies of
one rule, free to drift.

**It under-pays rather than aborting, deliberately.** An abort on an underfunded lane would strand
every holder behind whoever is owed most. The remainder is preserved — see note 22.

The originating over-credit was **never identified**. Every scenario reproducible against current
code conserves exactly (`REPL/modules/RPS-SOLVENCY.repl` `<<SOLV-1>>`..`<<SOLV-14>>`: a staker
arriving after a lane has accrued, a weight growing mid-accrual, drain by collect, drain by evict,
the MULTIPLET_BASE coil ladder). That lane's history spans seven RPS/FVT rounds in two weeks, one
of which (V58) shipped **neither** of the two modules it existed to change. The cap is therefore
defence in depth, not a patch to a known line — and it is what turns four days of silent sibling
draining into a refusal at the first bad payout, naming the lane.

## 22 — `URC_CollectShortfall`: why a cap must not become a theft

The collect resets `pending` to 0 and advances `last-rps` to the index. Together those say *you
have been paid in full*. If the payout was **capped** and that reset still ran, the difference
would vanish from the holder's position silently — the cap would protect the pot by robbing the
user. PHASE 2 writes this figure back to `pending` instead of 0, so an underfunded lane **defers**
a claim rather than cancelling it.

It is derived from the same two expressions the payout is — `URC_UserOwnClaimable` and
`URC_CollectClaimableRewards` — never a second copy. A sweep branch can pay **more** than `own`
(it takes the lane's dust too), so the difference is clamped at zero rather than allowed to go
negative and invent pending out of a sweep.

**It must be bound BEFORE any write and threaded**, which is the same trap `payout` is threaded
into `XE_BookCollectUnclaimed` to avoid. PHASE 5 runs first in the cumulator list and decrements
`available-rewards`, so a shortfall derived afterwards measures the claim against a pot that has
already paid it. Worked through: own 100, pot 60 → PHASE 5 pays the capped 60 and leaves the pot
at 0 → a re-derived shortfall reads `100 − 0 = 100` and credits pending 100 on top of the 60 just
paid. The cap would have **invented** 60.

## 23 — `A_RepairLanePot`: the recapitalisation primitive the system lacked

`available-rewards` is the lane's **book**; the tokens live in the shared `AQP|SC_NAME` custody
account. Before this, nothing could bring the two back into agreement. Sending tokens in is a
plain DPTF transfer the owner makes unaided (the account's **sovereign** guard satisfies
`UEV_SmartAccOwn`'s `enforce-one`, so `method = true` works with the sender's and the sovereign's
signatures). What no door could do was credit the **book** without also advancing the index — an
inject does both, pot `+X` and claims `+X`, so it can fund a lane and **cannot repair one**.

It lives on the module rather than in the round because the write is behind `require-capability
(SECURE)`, which a top-level `acquire-module-admin` block cannot obtain — registered reason 2 in
`_fixupcanon.py`'s `EXCEPTIONS`.

**It is not retired after use.** `UC_CapToPot` refuses to fund anything from a negative pot, so a
future divergence stops at the lane instead of draining siblings — and this door is the only way
back out of that state. The check is `REPL/tools/_lanesolvency.py`, before and after.

## 24 — `URC_InjectDenominator`: the divisor and the claim basis must come from the same set

An injection is split `index advance = amount / DENOMINATOR`, and each holder is then paid
`weight × index advance`. For the money to come out even, `DENOMINATOR` must be **the sum of the
weights that will claim against it**. Nothing enforced that, and on 2026-12-05 it was measured
false on 4 of 7 live vault/treasuries:

```
FVT                     mirror (divisor)   true enabled weight   claimable share
BloodshedTreasury             92,764,411            15,702,764            0.1693
CompanySharesTreasury            356,000               127,500            0.3581
SnakesTreasury                 1,014,105               470,920            0.4644
SubsidiaryTreasury               142,633                77,792            0.5454
```

`UR_FVT|TotalDebScore` is a **delta-maintained** mirror — a running total updated `+x`/`−x` as
weight moves, never recomputed. Any path that changes weight without applying its delta leaves it
permanently wrong. The consequence is that **83% of every injection into BloodshedTreasury is
stranded the moment it lands**: physically in the pot, on the books, and unreachable by any claim
formula. Predicted from the ratios and confirmed against a live 10 OURO inject —
`10 × 0.3581 = 3.581` vs measured `3.581461`, `10 × 0.4644 = 4.644` vs measured `4.643701`.

**The farm branch had the same disease and had already been half-cured.** `UR_FVT|TotalGhostTvlWeight`
is equally drifted (OuroLpFarm: cache 2,356,872 vs fresh 5,104,688) but was already being bypassed
at inject by `URC_FarmInjectDenominatorFresh` — *"No cache, no sync — the value is base-dependent
so it must be read at inject."* The lesson had been learned on one branch and not carried to the
other, and this function still returned the stale cache to anyone who called it on a farm.

**Both branches now read fresh.** The `@doc` claimed the point-read was required because the
function is *"defcap-safe (UEV_InjectContext)"* — that justification was **stale**: it has exactly
three callers (`URC_ProjectedIndexAdvance`, `XI_DistributeInjectAmount`, and AQP-FVT's facade) and
none of them is a defcap. `UEV_InjectContext` does not call it at all. A scan is therefore
permitted, and inject is an infrequent bounded operator path — the same argument
`URC_FarmInjectDenominatorFresh` already makes for itself.

**DIRECTION IS WHAT MAKES THIS DIFFERENT FROM NOTE 21.** A divisor that reads too HIGH
under-credits: rewards strand, nothing bounces, and `_lanesolvency.py` reports the lane as
*healthy* because `available` is too large. A divisor that reads too LOW over-credits, which is
insolvency. They are the same defect with opposite sign, and the audit tool could only see one of
them — it asked `owed <= available` and stranding inflates `available`. It now checks the divisor
against the claim basis directly, which catches both.
