# 2026-12-07 — the leg classifier, and what a scattered counter costs

Capture from the PureV68 session. The round itself is in `Deploy/PureV68/MANIFEST-round.md`;
what follows is the part that outlives it.

---

## The defect, and why it survived so long

`unclaimed-count` gates the last-claimant dust sweep (`== 1`). On mainnet it could not be
reached: `StoicismVault-VbI5pmK2CWEf|PVESTA` stored `unclaimed 28` / `earning-leg-count 28`
against **23 legs with a live weight and TEN with a positive claim**. Eleven lanes sat above
their real claimant count.

It was not an arithmetic bug. Every individual `+/-1` was correct beside the line that called
it. Three structural facts made it inevitable:

1. **Nine mutation sites, one owner of the invariant — nobody.** Several never fired.
2. **`unclaimed-count` was DERIVED from `earning-leg-count` at every inject.** So an error in
   the latter was not merely persistent, it was *re-injected on every accrual*. This is why
   PureV67's `04_MANUAL` hand-repair survived exactly until the next inject.
3. **Every bumper clamped its decrement at zero.** A counter that cannot go negative can never
   report that it was double-decremented.

The module had already written the symptom down and accepted it:
`XI_2|RestoreUnclaimedFromCounts` — *"the sweep stalls, dust is RETAINED, and the figure
corrects itself at the next stake."*

## The fix, in one sentence

**One reclassifier, inside the only writes that exist.** `XI_2|ReclassifyLeg` books the
difference between a leg's class before a mutation and after it, and lives inside
`WU_RpsUser|LastRps`, `WU_RpsUser|PendingRewards` and `WU_RpsUser|Weight` — so a caller cannot
write a leg without booking it. All nine scattered sites were **deleted**, not supplemented.
Clamps became `enforce`.

O(1) is possible because a leg's class is a pure function of four scalars on its own row plus
its lane row. Nothing consults any other user.

---

## THE TRAP THAT COST THE MOST, and will catch the next person too

**Key a counter by what it actually depends on, not by what is convenient.**

`earning-leg-count` is FVT-wide — **one entry per `(user, member)`** — but the booking ran once
per `(user, member, TOKEN)`. On an N-lane FVT one weight transition was counted N times.

- It was in the LIVE code: measured `VestaMakerVault earning 42` against **exactly 21 legs and
  2 reward lanes**. Nine of fourteen FVTs were over-counted this way.
- **I reproduced it in the fix** by keying the new weight mirror per token. Caught by
  `modules/AQP-DOMINANCE-E2E.repl` at `stored-earning 3` against 2 legs.

A DEB weight is a property of `(user, member)`: `URC_ScoreEntityUserWeight` does not take a
`dptf-id` and cannot vary by one. So the mirror is keyed on **three** parts, and the split is:

| | keyed by | booked in |
|---|---|---|
| `earning-leg-count` | `(user, member)` | `WU_RpsUser|Weight`, once |
| `unclaimed-count` / `dormant-claim-count` | `(user, member, token)` | per lane |

## Four more that each cost a cycle

- **A side-car table beat a field on the shared schema.** `FVT|RPS|User` lives in
  `AcquisitionSchemasV10`; touching it bumps **five** interfaces and the whole AQP cluster. A
  new FIELD on 729 live rows is also the migration Pact handles worst — `with-default-read`
  defaults an absent ROW, never an absent FIELD. A new TABLE has neither problem. (Cost was the
  third reason, not the first: a `read` deserialises the whole row, so a wider hot row taxes
  every claimable computation for a value wanted once.)
- **The sentinel must not be zero.** `CT_WEIGHT_UNMIRRORED = -1.0`, because "stopped earning"
  and "never mirrored" are different states. Classifying an unmirrored leg at weight 0 reads a
  still-earning leg as DORMANT and re-inflates the very counter being fixed.
- **Removing a clamp pays for itself immediately.** The new `enforce` fired during development
  and caught a genuine *missing increment* — banking a positive pending makes a leg claimable
  and nothing booked it. A clamp would have absorbed it exactly as it absorbed the original.
- **An absent entity is not an error to most RPS readers.** `URH_FvtPresentUsers` returns `[]`
  and `UR_FVT-RU|PendingRewards` returns `0.0` on an FVT that does not exist. Two negative
  assertions passed wrongly before this was noticed; anchor such tests on a *strict* read.

---

## UVV and URV — audited, and neither needs this

**UVV is immune by design and has no claimant counters at all.** Its own source says why:
`coin`'s vault leaves remainders inside `unity-supply` where no ordinary collect can reach
them, so it needs an `unclaimed-count` to find the last claimant; UVV **recycles the remainder
at the moment it is created**, so `unity-supply` always equals the sum of outstanding claims.
No residue, no sweep, no counter, nothing to drift. Its one counter already uses the
before/after-in-one-expression pattern.

**URV has AQP's architecture but not AQP's bug.** One vault, one token — the per-token
multiplication cannot occur. It carries a *different* latent hazard: it restores
`unclaimed := nzs` with **no dormant term**, so a holder who unstakes to zero while still owed
is excluded and the count reads **LOW** — the dangerous direction, because `== 1` then fires
while somebody is still owed. Measured 2026-12-07: `nzs 5 / unclaimed 5`, **zero dormant
holders**. Latent, not live. `XI_URV|UpdateNZS` has no clamp, so an underflow would at least be
visible.

**CORRECTION TO A CLAIM IN THE AQP SOURCE.** `XI_1|BookUnclaimedForFvtRewardLine` asserted that
*"the canonical `coin` vault removed its own `nzs` reset for exactly this reason, and says so
twice in its live source."* **It did not** — the deployed contract still resets
`unclaimed-count` to `nzs-count` at inject, read on chain 2026-12-07. The comment justified a
design decision by citing a change that never shipped. It is gone from `1_SOVEREIGN/` with the
block that carried it, and survives only in frozen `Deploy/` records.

### The design worth stealing

**UVV's shape is better than the one AQP now has.** A last-claimant sweep is machinery for
chasing dust that should never have accumulated. Recycling the remainder where it arises makes
the entire class — drifting counters, unreachable sweeps, stranded dust — *not exist* rather
than be maintained correctly. AQP cannot adopt it cheaply (its remainders arise across lanes,
members and epochs, not one pool), but if there is ever an RPS v2, that is the design, and it is
already running in this tree.

---

## REPL / process notes that cost real time

- **`env-chain-data` is REPL-GLOBAL and survives `commit-tx`.** A suite that flips it and does
  not flip it back silently reconfigures every suite loaded after it. Leaving it at `"1"` broke
  `modules/UNITY-LINK.repl` eleven assertions deep with `Unity Vesta Vault operations are
  restricted to ChainId 0` — a failure that reads like a UNITY defect and is nothing of the
  kind. **Only the full gate catches this.**
- **An ABORTED `load` leaves the REPL inside the loaded file's namespace.** Every builtin after
  it then resolves as a namespace member and dies with `Cannot find module: ouronet-ns.env-sigs`.
  A clean load does not do this and `(namespace "")` does not undo it. Test a deploy artefact's
  guard by asserting on its body's *preconditions*, not by aborting a load.
- **`keys` over a module table is admin-gated** in transactional mode — `acquire-module-admin`
  first, even in a REPL observable.
- **The gate rejects `(expect "..." true true)` as VACUOUS**, correctly. "It loaded without
  aborting" is a real proof but not an `expect`; compare an observable instead (row counts
  before/after worked).
- **`modules/*.repl` are self-contained** — they boot their own sandbox and cannot be loaded
  after `Z.repl`. Run them directly.
- **`pact ... | tail` hides the exit code** — the pipe returns `tail`'s status. Cost one
  false "green".

---

## Addendum, same day — the same defect class, found in the UI's own reporting

After the V68 round landed and the 24 test injects were sent, the owner reported that the
multi-transaction toast *"still isnt green"* although every transaction had succeeded and the
explorer agreed. Six defects, in two repos. **Five of them were reporting defects, not
behavioural ones** — the chain was right every time and the screen was wrong.

### The one that actually caused it

`useDeployQueue.ts`'s `runBatch` has a sequential arm and a parallel arm. The sequential arm
calls `card.updateStep(n, …)` on all five of its outcomes. The **parallel arm called it only to
move a row INTO `active`** — "signing", then "confirming…" — and nothing ever moved a row out.
Not success, not a chain rejection, not a dropped connection, not a submit failure.

A toast card is *settled* only when every row is `done | error | unknown`, and *successful* only
when every row is `done`. So a parallel batch left all its rows stuck on "confirming…": the card
could never go green whatever the chain did, and `settledAt` was never set, so it never cleared
either. **Two symptoms, one cause.**

The tell was already in the code: the arm builds `sent.push({ it, res, name, n })` — it carries
the step index — and then destructured only `{ it, res, name }`. **An index pushed, kept, and
dropped unused is the shape of a wiring that was started and not finished.**

Why nothing caught it: every assertion about this runner was about `into(…)`, the queue's own
per-tab status, which the parallel arm updates correctly. The card is a *second* reporting
surface and nothing asserted the relationship between the two. The sequential arm — which every
deploy round uses — was always right. Parallel is the minority path.

### `ROUND OK -- 0 transaction(s) composed clean`

`_livesandbox.py` is a DEPLOY-round replayer. It correctly separates out transactions declaring
no `(module` / `(interface`, then **replayed the remaining zero of them and printed a green
verdict.** Twenty-four function calls were pressed through it and the screen said:

```
✗ full-round simulate: 22 live module(s) would not load into the sandbox
✓ full-round simulate: all 0 transactions replay clean
```

**This is the counter bug again, in a different file.** A check that cannot fail is not a check.
Now short-circuited *before* the fetch (it had also spent minutes earning that non-answer), with
a distinct `ROUND NOT SIMULATABLE` verdict and `nothing_to_replay` in the JSON.

And the red half was independently wrong: the tool seeds its closure from what the round
**references**, not only from what it declares, so 24 AQP calls pulled a large live closure and
found 22 modules that will not load into a blank database. With no deploys in the round,
`excluded_fixed_by_round` is empty **by construction**, so every one read as an unfixed caveat —
permanent red about modules the round never claimed to touch. `describeExclusions` now takes
whether the round deploys anything at all.

### A verdict must not outlive the run that produced it

Per-row round verdicts were cleared only by the explicit reset button, while the hook patches
only the files the backend names. On a run that names none, **nothing is patched and the previous
run's badges survive.** That is how a corrected round kept displaying a stale
`ParseError: Expected: [IDENT]` from the run before the correction.

Reproduced the parse error exactly, which settles what it was:

```
(ouronet-ns.TS02-C1."AQP-FVT|CC_Inject" 1)   ->  Expected: [IDENT]      <- quoted
(ouronet-ns.TS02-C1.AQP-FVT|CC_Inject 1)     ->  resolves, member lookup  <- correct
```

**Pact does not quote member names, and `|` is a legal identifier character.** The parser was
never the problem; the quoting was, and it had already been fixed on disk. Worth keeping because
the instinct on seeing a pipe in an identifier is to blame the parser.

### `round-unknown` had no rendering at all, in two different directions

The honest "not proven" verdict — added 2026-10-24 so an unattributable failure could not paint
green — was never given a colour or a label. In `DeployQueue.tsx` it fell through to **red** and
the words "full-round: failed", while the `ok` test (`!== "round-failed"`) stayed true and
therefore **suppressed the message**: a red failure with the explanation withheld. In
`MultipactLoader.tsx` it fell through to a **green** border reading "failed". *The same state
displayed as opposite verdicts on two surfaces, and neither said what it meant.*

**Adding a third state to an enum is not done when the producer sets it.** Every consumer that
switches on that enum has a fallback, and a fallback is a silent wrong answer.

### Two incidental finds

- `_livesandbox_test.py` had a **failing test sitting in the working tree**. A blanket
  `OuronetDalosV3` → `V4` version rename had rewritten one fixture's *input* and left its
  `UNI`/`IFACES` universe on V3 — so `deps_of` correctly dropped an unknown name and the failure
  was reported as a modref-extraction bug. The same rename falsified a **verbatim quote of a
  2026-10-24 error message** in `_livesandbox.py`'s comments. Fixture names are now interpolated
  from one binding, so the next such rename hits every use or none.
- My first draft of a source-text assertion matched **its own explanatory comment**, which quoted
  the old green verdict, and so failed against correct code. A source-text test must pin a form
  only the code can produce.

### The transferable rule

Every one of these is the V68 lesson pointed at a screen instead of a table: **an invariant needs
an owner, and a status needs a single place that decides it.** Two reporting surfaces fed from two
sets of call sites drift exactly the way two counters bumped from nine call sites drifted — and
the drift is invisible, because nothing fails.
