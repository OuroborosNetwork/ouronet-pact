# The SWP pool-issuance wizard — closing the blocker the prior handoff left open

Continues from the (unsaved — reconstructed here from the session that produced it) handoff on
wiring the SWP manager page's "Open New Liquidity Pool" row. That phase wired the three curve
buttons (S/W/P → `SWP|C_IssueStable`/`C_IssueWeighted`/`C_IssueStandard`) to real
`RegistryOpCFMModal` mounts and added a fourth T4 tab, "Farm Registration". It explicitly left
ONE thing undone and named the blocker:

> Owner asked for a WIZARD that: exposes the tokens you own, walks fee setup and everything
> else, then "issues the pool and makes additional transactions that are needed in a sequential
> order ... in a single transactional flow." ... THE BLOCKER IS REAL: there is no sequential
> multi-op runner in this app.

This phase builds that runner and the wizard on top of it, end to end, in
`OuronetUI` (repo path `daimons/OuronetUI`, not this Pact repo — this file lives here only
because that is where every other SWP handoff in this tree lives).

---

## 1. The blocker, closed

**`src/lib/signing/waitForTxResult.ts`** — the seam. Every existing fan-out flow
(`BatchedCollectFlow`, `StakeAllFlow`, `MasterCollectFlow`) is `ChainPager`'s PARALLEL mode: every
row's arguments are known up front, so nothing ever had to block on one row's confirmation before
building the next. A pool-issuance wizard genuinely needs SEQUENTIAL (`ChainPager`'s other,
previously-unused mode: *"submit one, WAIT for it to be confirmed on chain, then submit the
next"*), because the new pool's id is minted ON CHAIN by `UDC_Makeid` and literally does not
exist until the issue transaction has mined. `waitForTxResult(requestKey)` wraps
`getFailoverClient(...).listen(...)` (the same primitive `RegistryOpCFMModal`'s own
`driveDefpact` already uses for defpact continuations) and NEVER THROWS — a timeout or transport
error comes back as `{ok: false, reason}`, because the caller has already sent a real transaction
and a thrown exception at that point is indistinguishable from "nothing happened".

**`src/lib/swp/issueResult.ts`** — what the issue call actually returns. Traced through three
Pact files rather than guessed: `16_SWPI.pact`'s `C_Issue` ends on
`(ref-IGNIS::UDC_ConcatenateOutputCumulators [...] [swpair token-lp])`, and `02_IGNIS.pact`'s
`UDC_ConcatenateOutputCumulators` writes that second list straight into the cumulator's
`"output"` field. `04_TS01-C3.pact`'s three Talos wrappers are declared `:list` (not `:string` —
the tell) and end on `(at "output" ico)` with no reformatting. So a pool-issue transaction's
result DATA is the bare two-element list `[swpair, token-lp]` — the one deliberate exception to
this codebase's "Talos `C_*` ends on a formatted sentence" convention. `parseIssuePoolResult`
decodes it, strictly: a malformed payload returns `null` rather than a guess.

**`src/components/cfm/PoolIssuanceFlow.tsx`** — the wizard itself, and now the sole owner of
"issue a pool" end to end (`IssueKind` and the curve→spec map moved here from
`swp-pairs-proto.tsx`, which now only decides WHICH curve and hands off). Phases:

```
issue  →  confirming  →  post-issue (checklist)  →  running (one step at a time)  →  done
                      ↘  issue-unconfirmed                                       ↘  halted
```

- **issue**: the real `RegistryOpCFMModal` for the chosen curve, unchanged in substance from the
  prior phase — plus an `extraInfoLines` hint listing the caller's owned true-fungibles (via
  `useMyOwnedPoolableAssets`, the SAME hook AQP's own "Issue a pool" screen already uses for this
  exact purpose — reused, not reinvented) and the live Principal set.
- **confirming**: `waitForTxResult` runs; a small inline overlay, not a second heavyweight dialog.
- **post-issue**: a checklist of eight optional follow-ups (Frozen/Sleeping LP, Frozen/Sleeping
  Link on the new LP token, Special Fee, the three toggles), each a spec already in
  `poolOpSpecs.tsx` — nothing new added there. Nothing is pre-checked.
- **running**: one `RegistryOpCFMModal` per selected op, `poolId={swpair}` supplied automatically
  — the whole point. Advances on `onSuccess`; a failure OR the dialog being closed mid-run both
  land in **halted**, which names exactly which step did not run and leaves earlier, already-
  confirmed steps alone. No silent continue, anywhere.

### One deliberate scoping cut

`CREATE_FROZEN_LINK`/`CREATE_SLEEPING_LINK` take a `dptf` — "a pool token or the LP" per the
existing per-row Define buttons. This wizard never collects the pool's own tokens itself (they
are typed into the Issue form's private `pool-tokens` rows, not exposed outward), so the two Link
steps here are scoped to the new LP token only (`supplied: issued => ({dptf: issued.tokenLp})`).
Linking an underlying pool token instead is unchanged, from Pool Settings, as before.

### What is NOT a generic abstraction, on purpose

This is a bespoke component in the `BatchedCollectFlow`/`StakeAllFlow` tradition, not a
`useSequentialOps<T>()` hook — there is exactly one caller today, and the codebase's own pattern
is bespoke-but-documented flows rather than speculative generics. `waitForTxResult` IS pulled out
as a shared primitive, because the confirm-and-read-back step is genuinely reusable (any future
flow reading an `UDC_Makeid`-derived id back would want it) and is small enough to not need a
caller count of two to justify extracting.

---

## 2. Verified

- `tsc -p tsconfig.app.json --noEmit` — clean.
- `eslint` on every touched/new file — clean (one pre-existing unrelated warning elsewhere).
- New tests: `issueResult.test.ts` (10 cases on the parser's strictness), `waitForTxResult.test.ts`
  (7 cases — success, a reported on-chain failure with and without a message, a rejected
  `listen` with and without an `Error` instance, the default/override timeout), and
  `PoolIssuanceFlow.render.test.tsx` (10 cases covering every phase transition, the pool-id and
  LP-token-id hand-off into post-issue steps, the halt-on-failure path, and the
  close-mid-run path) — all passing.
- `pool-issuance.test.ts` (from the prior phase) updated: its string-reference assertions on
  `swp-pairs-proto.tsx` moved to match the new `<PoolIssuanceFlow kind={issuingPool} .../>` mount,
  and its "S: ISSUE_STABLE_POOL" etc. mapping check now reads `PoolIssuanceFlow.tsx` (where that
  mapping now lives) instead of the route file.
- `node scripts/check-dead-code.mjs` — clean; the refactor net REMOVED an unused export
  (duplication collapsing into one owner), baseline re-written to 290/261/24/6.
- `vite build` — clean.
- Full `vitest run` — green (see the session's own verification for the exact count; no new
  failures introduced beyond the one file fixed above).

## 3. Farm Registration becomes a single chained, resumable flow (2026-12-06, same day)

Immediately after the wizard above, the owner pointed at `FarmRegistrationTab`'s three "Go"
buttons (each navigating away to a different AQP manager screen) and ruled them wrong: *"we need
a single button that creates a chained transaction to make all the necessary setups, ending in a
pending score for its corresponding Farm. And it has to be resumable."*

**New files:**

- `src/lib/aqp/farmRegistrationResult.ts` — `parsePoolIssueResult`/`parseScoreIssueResult`. These
  are a DIFFERENT shape from SWP's own `issueResult.ts`: `AQP-POOL|C_Issue` and
  `AQP-SCR|C_IssueLiquidityScore` are declared `:string` (not `:list`) and return the new id
  embedded in an ordinary `format` sentence — traced through `04_TS02-C3.pact` directly, not
  guessed. Both parsers are regexes anchored on the fixed words either side of the id, and both
  return `null` (never a guess) when the sentence does not match.
- `src/components/cfm/FlowPanel.tsx` — `FlowPanel`/`FlowSpinner` extracted out of
  `PoolIssuanceFlow.tsx` (its first caller) once `FarmRegistrationFlow` became the second —
  one shared "confirming / here's what's left / stopped here" shell for a chained flow's own
  non-transaction phases.
- `src/components/cfm/FarmRegistrationFlow.tsx` — the chained flow. On open it ASSESSES chain
  state (`usePoolCatalogue`, `useScoreCatalogue` — both already-existing hooks, no new reads
  needed) to answer three independent facts: does an AQP pool (class 0) already exist over this
  LP, owned by this account; does this account already own a score employed in it; is that score
  already admitted to (or offered to) a farm. It then queues ONLY the unsatisfied steps, in
  order: issue pool → issue score → employ score → offer to farm. Each dependent step waits for
  on-chain confirmation (`waitForTxResult`) before the next is built, exactly like
  `PoolIssuanceFlow`. A failure or a mid-run close lands in `halted`, naming which step did not
  run and leaving earlier confirmed steps alone — reopening the flow re-assesses and resumes
  from wherever chain state actually is.
- Two new `OpSpec`s, in `src/constants/poolOwnerSpecs.tsx`: `ISSUE_AQP_POOL`
  (`TS02-C3.AQP-POOL|C_Issue`) and `ADD_SCORE_TO_POOL` (`TS02-C3.AQP-POOL|C_AddScore`). Neither
  existed before — both entrypoints were declared in the registry and priced
  (`09_AQP-INFO.pact:536,553`) with ZERO call sites anywhere in the app; the "+ Add score" button
  on `PoolsMgmt.tsx` was a hardcoded `onClick={() => {}}`. `ISSUE_AQP_POOL` pins `aqp-class` to 0
  (const) and takes `asset-id` as `supplied` (never free text — it must be the LP token's OWN
  swap pair's LP id, which only the caller already holding it can supply correctly; see the
  spec's own doc for the `UEV_IssuePoolClassAndAsset` citation).

**One genuine domain ambiguity, surfaced rather than guessed:** a score carries no asset
reference until EMPLOYED (`lp-denominator` is one pool leg, not the LP token), so if the account
owns unlinked class-0 scores, nothing on chain says which one — if any — was meant for this LP.
The flow asks (`choose-score` phase: reuse one of N, or issue a new one) instead of guessing.

**The terminal step reuses `REGISTER_SCORE_ENTITY` wholesale, not reimplemented.** Farm
discovery and admissibility (member / pending / linked / no-pool / mode …) are already built
into that spec's `fvt-id` select-with-verify-probe field — the exact mechanism `ScoresMgmt.tsx`'s
own "Offer this score to a farm" button drives, candidate list included
(`options={{"fvt-id": farmRows.map(f => f.fvtId)}}`, same `useFvtCatalogue` filter
— class 0, `dsaFamilyId === null` — that screen already uses).

**Verified:** clean `tsc`, clean `eslint`, `pool-owner-specs.test.ts`'s generic per-spec loop
needed a type-aware `fill()` helper (blind `"x"` broke on `aqp-class:integer` — the first integer
param any pool-owner spec has carried; `preview-resolves.test.ts` already had the right helper to
copy), its hardcoded entrypoint count moved 4→6, and `aqp-surface-coverage.test.ts`'s
`AQP-POOL` tally moved `wired: 17→19` (total unchanged — both entrypoints were already counted,
just unwired). 21 new tests across `farmRegistrationResult.test.ts` and
`FarmRegistrationFlow.render.test.tsx` (the latter walks every phase: already-done detection,
the score-choice branch, a from-scratch 4-step chain with both minted ids verified flowing into
the next step's `supplied`, a 1-step resume, halt-on-unparseable-result, halt-on-chain-failure,
halt-on-mid-run-close). Clean `vite build`.

**Dead-code ratchet note:** `node scripts/check-dead-code.mjs` reports `types: 261 -> 263` after
this work, but isolating it (comparing knip's JSON output file-by-file) shows this phase
contributed exactly ONE flagged item (`FlowPanel.tsx`'s `FLOW_PANEL_STYLE`, fixed by not
exporting it — nothing outside the file needed it). The remaining `+2 types` is entirely inside
files this phase never touched (`src/lib/aqp/types.ts`, `scoreChain.ts`, `useScoreReads.ts`,
`dsaSpecs.tsx`, the emissions screens) — a concurrent session's uncommitted work, confirmed via
`git status` before this phase started. The baseline was therefore left UNCHANGED rather than
re-written: re-baselining would have silently laundered someone else's drift under this session,
which is exactly what the ratchet's own file header warns against ("an unexplained baseline bump
is the same inherited excuse").

## 3b. The two new AQP-POOL specs unblocked THREE other dead buttons, same day

`ISSUE_AQP_POOL`/`ADD_SCORE_TO_POOL` were built for the SWP-side Farm Registration flow, but
`AQP-POOL|C_Issue` and `AQP-POOL|C_AddScore` are the SAME entrypoints two other, pre-existing,
already-documented dead buttons in the AQP manager were waiting on — `aqp-mockup-coverage.test.ts`'s
own `DEAD_BUTTONS` registry already named them (*"'+ Add score' and its sibling... the pool spec
set exists, so this is a mount, not a missing spec"* and *"'Issue pool'... wiring them is each of
those files' round"*). Once the specs existed, finishing the mounts was in scope for the same
round:

- **`NewPoolForm`** (`src/routes/logged-in/aqp/manager/Forms.tsx`), mounted from `PoolsMgmt.tsx`'s
  "Issue a pool" view. Wired to `ISSUE_AQP_POOL`. The class dropdown it USED to offer (0-4,
  independent of which asset was chosen) was removed rather than wired as-is: `aqp-class` is
  tied rigidly to the asset's own shape (`UEV_IssuePoolClassAndAsset`), so it is now DERIVED —
  class 0 only when the asset id is itself LP-shaped (`/^[SWP]\|/`), 1 for every other
  true-fungible, 2/3/4 for orto/semi/non-fungible — from the `family` the page already knows at
  the call site, rather than left as four wrong answers and one right one. This required widening
  `ISSUE_AQP_POOL`'s own `aqp-class` field from `kind: "const", value: 0` (correct only for the
  SWP flow, which is always class 0) to `kind: "supplied"` (so both callers can pass their own
  class) — the SWP flow's own mount was updated to supply `0` explicitly rather than rely on a
  baked-in default.
- **A new `REVOKE_SCORE_FROM_POOL`** spec (`C_RevokeScore`, `C_AddScore`'s undo — read directly
  off `03_AQP.pact` while already in that module for the other two), wiring `PoolsMgmt.tsx`'s
  "Revoke" button, which shared "+ Add score"'s exact dead `onClick={() => {}}`.
- **"+ Add score" itself** needed a precursor the button never had: WHICH unlinked score. Added
  a small inline picker (same shape as `FarmRegistrationFlow`'s `choose-score` phase) listing the
  account's own scores matching the pool's class with no existing pool link
  (`useScoreCatalogue`, filtered the same way `UEV_AddScorePoolAndScore` itself gates — score
  class must equal pool class, `aqpool-link` must be `BAR`) — clicking a row supplies `score-id`
  and opens the real transaction in one step.

**Left alone, deliberately — not "everything," by design, not an oversight:**
`NewAnchorForm`/`NewScoreForm` (same file) are not merely unwired, they are UNMOUNTED anywhere in
the app (`ScoresMgmt.tsx`/`AnchorsMgmt.tsx` already have their OWN real `RegistryOpCFMModal`-driven
issuance UIs; these two are leftover mockups with no screen that renders them at all — confirmed
by grep, and by `aqp-mockup-coverage.test.ts`'s own assertion that `ScoresMgmt.tsx` must NOT
contain `NewScoreForm`). Wiring a button nothing mounts needs a new UI surface designed first,
which is a product decision, not a spec gap — left as the `DEAD_BUTTONS` registry already framed
it. Same for `InjectMgmt.tsx`'s one remaining dead button, which that registry already says has
NO entrypoint on chain at all (the honest fix there is deletion, not wiring).

**One real fix the full suite caught:** `addScoreId` (the "+ Add score" picker's ephemeral
selection state) tripped `deep-linking.test.ts`'s "a descent belongs in the URL" rule — any
`useState<string | null>` in the AQP manager tree is presumed a navigable position unless
registered in `src/__tests__/_descentExemptions.ts` with a reason. Registered it alongside
`selectedScoreId`/`armedAsset` (same role: a cursor on an ephemeral list, not a position — the
pool is already `:entity`, picking a score to add does not change level). Two OTHER full-suite
failures that showed up in the same run (`changelog.test.tsx`, `PoolConsole.render.test.tsx` in
ats-pairs — neither touched by this phase) were confirmed environmental: both are 5000ms test
timeouts, the machine's load average was ~17 from a concurrent session's own heavy tsc/eslint/
vitest runs at the time, and both pass cleanly (73/73) re-run in isolation once the load eased.

**Verified:** clean `tsc`, clean `eslint`, `pool-owner-specs.test.ts`'s count moved 6→7,
`aqp-surface-coverage.test.ts`'s `AQP-POOL` tally moved `wired: 19→20`, and
`aqp-mockup-coverage.test.ts`'s `DEAD_BUTTONS` registry updated (`Forms.tsx` 3→2, `PoolsMgmt.tsx`
entry removed entirely — zero left in that file). 509 tests across the full targeted bundle,
clean `vite build`. Dead-code ratchet: isolated per-file, this phase contributed nothing new
(the two flagged exports, `NewAnchorForm`/`NewScoreForm`, are the same pre-existing, already-
documented dead code named above — not touched by this phase).

## 3c. The two genuinely-dead debt entries resolved, same day

`aqp-mockup-coverage.test.ts`'s `DEAD_BUTTONS` registry named two more items after §3b landed.
Both are now resolved, neither by wiring:

- **`NewAnchorForm` / `NewScoreForm`** (`Forms.tsx`) — DELETED, not wired. Confirmed (grep,
  zero call sites) that neither was mounted anywhere in the app: `AnchorsMgmt.tsx` already has
  a real "Issue an booster" panel through `RegistryOpCFMModal`/`anchorSpecs`, and
  `ScoresMgmt.tsx` already has real score issuance the same way (the coverage test itself already
  asserted `ScoresMgmt.tsx` must NOT contain `NewScoreForm`, for exactly this reason). Wiring a
  button nothing mounts would have meant deciding WHERE it belongs — a product decision this
  round had no mandate for; deleting two confirmed-superseded mockups does not. `Tag`/`Field`/
  `input` stay imported (still used by `NewPoolForm`/`NewVaultForm`). Dead-code ratchet confirms
  the fix in isolation: exactly these two exports, nothing else, diffed file-by-file between two
  `knip --reporter json` snapshots either side of the edit.
- **`InjectMgmt.tsx`'s "+ Create profile"** — left AS IS, and the registry's own "why" corrected
  rather than the button touched. It reads `disabled` with `reason="not yet on chain"` and an
  `info` describing the settled design — already the same "disabled, with a reason, describing
  the plan" idiom `ScoresMgmt.tsx`'s own `SCORE_SPECS_BLOCKED_ON_MODEL_READERS` row uses, which
  nobody has asked to be deleted. The registry used to claim *"the honest fix is deleting the
  button"*; that was wrong on inspection — a disabled button naming why is not the lie this
  suite exists to catch. Genuinely nothing to build here regardless: there is no chain module
  for injection profiles yet at all.

**Still deliberately deferred, no mandate either way:** the owned-token picker for the SWP
Issue form's `pool-tokens` rows (free text today) would mean extending `RegistryOpCFMModal`'s
shared `structuredArray` field renderer, which every other spec using that field kind also
depends on — flagged, not attempted.

## 3d. The wizard ACTUALLY ASKED FOR — §1's flow replaced wholesale (2026-12-06, same day)

Owner, after §1-3c shipped: *"so i can create a OURO-VST pool and register its LP to the
OuroLPFarm, from the UI? Its not nearly done as id imagine."* — followed by a complete, numbered
specification of every rule the wizard had to apply before building any call. §1's
`PoolIssuanceFlow` covered the SIGNING shape of one issue transaction plus a few optional
single-shot extras; it said nothing about which first token is legal for which curve, what
"ownership" means, what the opening deposit has to be worth, or that a pool is born with every
capability off. `PoolIssuanceFlow.tsx` is DELETED — fully superseded, not left beside its
replacement (the "two individual code blocks" shape the owner has ruled against before).

**`src/lib/swp/issuePoolChain.ts`** — every `UEV_Issue`/`XE_Issue`/`SWPI|C>ISSUE` rule, read
directly off `16_SWPI.pact`/`15_SWP.pact` and quoted in the file's own header: amp exactly -1.0
(W/P) or >= 1.0 (S); weights sum to 1.0 (W) or to the token count (S/P's auto `(make-list n
1.0)`), each weight >= 0.1 at 4-decimal precision (`CT_FEE_PRECISION`, read live, not the 3 the
owner guessed); 2-7 tokens; ownership (`DPTF::CAP_Owner` = the token's registered
`UR_Konto`, NOT a balance holder) required on every token EXCEPT the first for a W/P pool
(`amp = -1.0` drops index 0 from the ownership map) — ALL tokens including the first for S; a
W/P pool's first token must itself be a live Principal, an S pool's first token does not have to
be UNLESS nothing in the whole pool is one, in which case it must be directly pooled
(`SWPT::URC_TokenNeighbours`, one hop, any existing pool) with one; `p=true` (primal) needs the
Demiurgoi keyset (`DALOS::UR_DemiurgoiID` membership, read live) and skips the spawn-limit check
entirely, `p=false` requires the opening deposit clear `SWP::UR_SpawnLimit` in WSTOA
(`URC_WorthWSTOA`, formula mirrored exactly: `firstWorth * tokenCount` for S/P, `firstWorth /
firstWeight` for W); a pool is born with `can-add`/`can-swap`/`fee-lock`/`frozen-lp`/
`sleeping-lp` all `false` and `fee-special` at `0.0` (confirmed by reading the `insert` literal,
not assumed); `URC_PoolTotalFee` DOUBLES the LP-fee component when Liquid Boost is globally on
(`UR_LiquidBoost`) — it does not split it, confirmed against the owner's own fee-breakdown
screenshot (2.5‰ stored, doubled to 5‰, shown as two 0.25% rows). 13 unit tests pin the math.

**`src/components/cfm/IssuePoolWizard.tsx`** — the wizard, 9 steps: curve (0) -> tokens (1,
ownership + existence checked live per candidate, S's neighbour rule computed reactively) ->
weights/amplifier/primal (2) -> opening supplies with a live spawn-limit preview (3) -> fees with
a live total-fee preview (4) -> starting-state toggles (5) -> special tokens: pool-level
Frozen/Sleeping LP plus a per-token Frozen/Sleeping Link offered only for tokens that are not
Principals and do not already have one (6) -> optional Farm Registration, offered only when the
pool contains a live Principal (7) -> review, building the exact transaction queue the owner's
choices imply and running it sequentially, each step confirmed on chain before the next is built
(8). The farm step literally mounts `FarmRegistrationFlow` on the new LP token id — no second
copy of that chain.

Every execution step supplies EVERY value itself (`pool-tokens` with `pactDecimal`-tagged
`token-supply` — the exact whole-number-vs-decimal bug class a NESTED schema field is prone to,
already found once in the AQP vacate work; weights go through the `vectors` prop instead of
`supplied`, reusing `ISSUE_WEIGHTED_POOL`'s own correct-by-construction decimal-vector handling
rather than risking the same bug a second way) — so the modal the user sees at each step is a
confirm screen, never a form asking for something already decided.

**One scoping decision, stated rather than silently narrowed:** "ownership" is compared against
the single connected account; where a chosen token's owner is a DIFFERENT account, the wizard
refuses and says so rather than accepting a pasted private key — this app has no precedent for
that feature and building one is a different, security-sensitive round.

**One real bug a render test caught before it shipped:** the first draft's reactive
`useEffect([tokenChecks.data, tokenChecks.loading])` ran the test suite out of memory (4GB+ heap,
`JavaScript heap out of memory`) — it always produced a brand-new `tokens` array even when
nothing in it had changed, which fed the debounce effect that re-triggers the very read that
feeds this effect. Fixed two ways: the test's own `usePersistentRead` mock now memoizes by Pact
code string (matching what the REAL hook actually gives a component — a stable reference until
new data genuinely arrives, not a fresh recomputation every render), and the effect itself grew
a content-equality guard so it no longer depends on that upstream stability holding forever.

**Verified:** clean `tsc` (one UNRELATED pre-existing error in `VestaPanel.tsx`, a concurrent
session's own uncommitted file, confirmed by `git status` and by `vite build` succeeding despite
it — esbuild doesn't type-check, `tsc` does), clean `eslint`, dead-code ratchet isolated via a
file-by-file `knip --reporter json` diff before/after (three exported types with no outside
caller un-exported; zero net new debt once the concurrent session's own unrelated drift is
excluded), `pool-issuance.test.ts` rewritten for the new architecture, 592 tests across the full
targeted bundle, clean `vite build`, full suite (see the session's own run for the exact count).

## 3e. Placement correction, and a real signed simulation of the whole queue (2026-12-06, same day)

Owner, after §3d shipped with "Issue Pool" as a fourth T3 area: *"No, Issue Pool had to a Tier 4
Button appearing in Manager Mode, before Pool Settings."* Corrected: it is now
`CAT2_BY_SIDE[2].manager[0]` — the FIRST view of Liquidity Pools' manager side, ahead of Pool
Settings/Fee Management/Branding (which shifted to indices 1/2/3) — not a sibling area of Smart
Swap/My Liquidity Positions/Liquidity Pools. `tabs.ts`, `swp-pairs-proto.tsx` (the `cat2 === 0`
branch is checked BEFORE the owned-pool/`mgmtSelectedPoolId` branching, since Issue Pool is the
one view that does not need a pool entered), `swp-tabs.test.ts` and the legacy slug remap
(`pool-settings`/`fee-management`/`branding` all shift +1) all updated and re-verified green.

**Then the second, much larger ask: "we should be having the possibility to show the user...
your selection will construct 13 transactions... and this simulator proves they work... with
the signatures that would be on the live chain."** Researched exhaustively before building
anything (two parallel research agents, then direct reading of `useCFMStrategy.ts`,
`preflight.ts`, `signedBatch.ts`, `RegistryOpCFMModal.tsx`'s own `build`/`txGuards` closures,
and the Pact source for exactly how `swpair`/`token-lp` are minted) — findings:

- A REAL signed dry-run primitive already exists and ships in production: `preflightSigned`
  (`src/lib/signing/preflight.ts`) signs a transaction with the user's REAL wallet via the
  `openBatch()`/`captureSigned()` capture seam already wired into `useCFMStrategy.ts`, then
  POSTs it to `/local?preflight=true&signatureVerification=true` — gas, signatures AND business
  logic all run for real, nothing is ever broadcast. `RegistryOpCFMModal.tsx`'s own "Verify
  without sending" button (facility #21) has used exactly this since 2026-11-06.
- `/local` is STATELESS BETWEEN CALLS (this app's own `src/lib/chain-batch.ts` says so), and the
  swpair id is NOT predictable client-side — `issueResult.ts`'s own doc already recorded it is
  minted from `prev-block-hash`, which keeps changing. So N separate per-step simulations was
  never viable: step 2 would always fail "pool does not exist" even for a plan that would
  actually succeed. The fix already has a precedent IN THIS REPO: `composeCalls` (used in
  production for the create-account-then-collect composite) joins multiple Pact top-level forms
  into ONE `exec`, because "a Pact transaction body is a sequence of forms" and forms share one
  transactional state. Taken one step further with an ordinary `let*` to THREAD the issue call's
  real return into every later step, rather than predicting anything:
  `(let* ((r1 (ISSUE ...)) (sp (at 0 r1)) (lp (at 1 r1))) (STEP-2 ... sp ...) ...)`.
- Two analogies the owner drew were investigated and found NOT directly reusable, but genuinely
  informative: the Pact-repo's deploy-round simulator (`REPL/tools/_livesandbox.py` et al.) is a
  developer CLI that forks live chain source into a local `pact` process — no browser-reachable
  endpoint, signs with hardcoded PUBLIC keys only to bypass authorization, proves composition
  not authorization. The AncientHoldings Hub's Cronoton `simulate` mode (`SimulateResult`,
  `simulateChain` in `@ancientpantheon/khronoton-core`) is REAL signed-and-uncommitted simulation
  — but signs with the Hub's own sealed codex, server-side only, and OuronetUI's own server
  deliberately never wires khronoton-core at all (`organVersions.ts`: `khronoton: wired: false`).
  Neither is the mechanism; `preflightSigned` + a combined payload is.

**Built:** `src/lib/swp/simulateIssueQueue.ts` (pure; `buildSimulateCode(state)` renders the
combined `let*` payload from the SAME `RunStepKind[]` queue `buildQueue()` already produces,
reusing `buildCall`/`pactDecimal` from `@ouronet/talos-registry` exactly as every real step
already does — not a second code-generation path). `src/lib/signing/simulateCombined.ts`
(`simulateCombinedQueue`: opens a batch, signs the combined payload through the REAL
`strategy.execute` with a deliberately minimal `build` — GAS_PAYER cap + the wizard's one
signer, no native caps/payment key/foreign keys, because no wizard step needs them, and forking
`RegistryOpCFMModal.tsx`'s own 43-consumer-shared `build` closure was correctly judged too risky
for this one new caller — then `preflightSigned`s the capture, `abandonBatch()` unconditionally
in a `finally`). A "Simulate All Transactions" button on the wizard's Review step, reporting the
chain's own verdict (pass, with gas; or the exact refusal sentence) without touching the real
run's own queue-building at all.

**Verified for real, not just asserted:** the pure generator's output was POSTED LIVE to the
Pythia gateway as an unsigned dirty-read (safe — nothing signed, nothing committed) with two
real principal tokens: it got past token-existence and token-count/principal checks and failed
exactly where a fake, non-existent signing account SHOULD fail —
`DALOS.UEV_SmartAccOwn`: "Ownership could not be verified!" — proof the generated multi-statement
`let*` payload is syntactically valid Pact that threads correctly into real business logic, not
merely a string that looks right. 9 unit tests pin the generator against the REAL
`@ouronet/talos-registry` registry (would fail on a stale entrypoint name, same as
`pool-op-specs.test.ts`). The render test drives the real `Pact.builder` chain and the real
`signedBatch.ts` capture lifecycle (mocking only `preflightSigned`, the one seam that would
otherwise hit the network), asserting BOTH a chain-accepted and a chain-refused outcome render
correctly and that the batch is never left open afterward.

**One scope line, stated plainly:** the simulate button covers the wizard's OWN queue (issue
through the optional toggles/frozen-sleeping/links) and NOT the optional Farm Registration tail
— that tail's own steps already each carry the single-transaction "Verify without sending"
control once `FarmRegistrationFlow` mounts, and combining it into the SAME payload would need
score/acquisition-pool ids that are equally unpredictable in advance, for the identical reason.

**Two repo-wide convention ratchets caught the new code for real, and both earned a genuine
fix, not a workaround.** `inventory-drift-guard.test.ts` flagged `IssuePoolWizard.tsx` (calls
`useCFMStrategy()`) and `simulateCombined.ts` (calls `.execution(`) as unannotated write-side
Pact surfaces. Fixed correctly rather than silenced: `simulateCombined.ts` joined `SKIP_PATHS`
as plumbing (the exact shape `useTransactionBuilder.ts` already has there — the consuming
surface carries the annotation, not the helper); `IssuePoolWizard.tsx` got its own file-scope
`FUNCTION_INVENTORY_EXCLUSION` (ten other CFM components already use this exact mechanism), with
the SAME reasoning as the Papyrus exemption below. `papyrus-designation.test.ts` flagged the
same file for the same call; exempted in `NOT_A_PAPYRUS` on the `InjectChooser.tsx` precedent —
"a decision step, not a sheet presented for signing" — because the real signed instrument for
every one of the wizard's actual steps is the `RegistryOpCFMModal` it mounts, which already
carries its own badge. A third and fourth failure (`read-transport.test.ts`'s dropped-field
count, `field-groups-are-editable.test.ts`'s `resAmountFields`) are a DIFFERENT, concurrent,
uncommitted session's own `RegistryOpCFMModal.tsx` edit (a `residentAmount` field kind for
Unwrap Stoa/UrStoa) that forgot to register its new group in two ratchets at once — confirmed via
`git status` (file modified, not by this session) and left untouched, per this session's
standing rule not to fix another session's in-flight work.

## 3f. Step 8, a live farm-status readout, and the weights table's real 7-column maximum (2026-12-08)

Owner, three asks in one message:

1. *"add another optional step in the chain, step 8, which represents the running of the
   function to accept the Score in the FVT. It should only be ticked if there exists the
   possibility to use the key proving the ownership of the FVT."*
2. Show a pool's LP token's farm-registration status in Pool Settings: Not Registered /
   Pending / Accepted, reflecting what actually happened on chain.
3. The Weights & Amplifier table should reserve all 7 possible columns, Empty for the rest —
   same convention Pool Token Special Links already uses.

**Step 8.** `C_RegisterScoreEntity`'s own branch — quoted in `fvtOwnerSpecs.tsx`'s own doc —
admits in the SAME transaction only when the REGISTRANT owns the farm; otherwise the offer
lands pending. The wizard's `executor` funds the new pool and is essentially never the SAME
account as a protocol farm's owner, but the SAME connected wallet can hold both accounts. So
`FarmRegistrationFlow.tsx` now takes a new `principalTokenId` prop (the wizard already knows
which chosen token is the pool's live Principal), resolves the ONE farm matching it by
`denominator` (the exact field `C_RegisterScoreEntity`'s admission gate itself compares) ahead
of the offer step — pre-supplying it instead of leaving an open select — and that resolved farm
is what makes the precondition checkable at all: `canAcceptImmediately = matchedFarm && account
!== matchedFarm.owner && (connected wallet holds matchedFarm.owner)`. `account === owner` is
deliberately excluded — that case already auto-admits inside the offer step, so a redundant
"accept" would just be refused as "already a member". Ticked, it queues `ADMIT_SCORE_ENTITY`
(an ALREADY-wired spec, second call site, not a new one) signed by the FARM OWNER's account —
genuinely different key material than the pool's own executor, which is the whole point. The
offer step itself had to stop being a bare terminal submit and start waiting for confirmation
(via the same `advanceDependent` every other dependent step already uses), since "admit" needs
the pending row to actually exist first.

**Farm status readout.** New `src/lib/aqp/farmRegistrationStatus.ts`: "accepted" needs no new
read at all — `ScoreCatalogueRow.fvtId` is written exactly ONCE, at admission, and the catalogue
already carries the farm's name alongside it. "Pending" has no equivalent single field (a
standing offer is a fact about a PAIR, farm and score, and nothing enumerates which farm a given
score is pending at), so one new batched `map` over every live non-delegation farm
(`URC_FvtPendingExists`, the SAME per-pair reader the admission probe itself uses) answers it in
one read, gated so it only ever fires once a score genuinely exists and is not already a member
of anything. Wired into `MgmtWorkingZone`'s Pool Settings (right column, below "LP Token Types"),
gated on `subTab === 0` so the other three tabs never pay for these protocol-wide scans.

**Weights table.** `gridTemplateColumns` used to size itself to the pool's own token count
(`repeat(weights.length, 1fr)`), so a 3-token pool just showed 3 columns — reading as "this pool
can only ever have 3" rather than "up to 7, this one has 3". Now always `repeat(7, 1fr)`, with
unused positions reading "Empty" / "—", exactly mirroring Pool Token Special Links' own
`Array.from({length:7}, ...)` convention one column over.

**Verified:** `FarmRegistrationFlow.render.test.tsx` grew from 9 to 13 tests (4 new, covering
every precondition branch — no principalTokenId, wrong wallet, self-owned-already-auto-admits,
and the genuine accept-with-a-different-key path, asserting the actual `executor` prop the
mocked modal receives) and the 6 pre-existing ones needed exactly one fix (the offer step's
mock now needs a `waitForTxResult` resolution, since it waits for confirmation now). New
`farmRegistrationStatus.test.ts` (4 tests) pins the batched-read code shape and decoder. Dead-code
ratchet isolated via diff: one genuinely new unused type (`FarmRegistrationStatus`, un-exported
immediately) against six entries in completely untouched files, confirmed the other session's.
Full suite, clean `tsc`/`eslint`/build — see the session's own final run for the tally.

## 3g. Resume/draft, step numbering, a real token picker, and foreign-owner signing (2026-12-08)

Owner, one long message, four items (lettered/numbered as given):

- **(a)** *"do we keep a resume option for the wizard... A finalised wizard mean it has triggered
  the execution tranaction. Otherwise the wizard should offer at step -1... either start a new
  wizard or... offer to resume it."*
- **(1)** Step numbering on every panel; a bigger popup.
- **(2)** The Principal row needs no ownership display — selecting it is enough.
- **(3)** Every OTHER token slot becomes a dropdown over every token on chain, two alphabetical
  groups (owned / not), search field first; a token owned by a different account still needs to
  resolve to a REAL signer — a codex key, or a manually-entered one — or the step must not
  continue, and the real issuance (and Simulate) transactions must actually carry that signature.

**(a) Resume/draft.** New `src/lib/swp/issuePoolWizardDraft.ts` — `saveDraft`/`loadDraft`/
`clearDraft`, plain `localStorage`, keyed per connected account (no wrapper needed;
`watchListUtils.ts` already uses `localStorage` directly with no precedent for one). Saves every
plain SELECTION field (curve, `{tokenId,amount,weight}` per token, amplifier, fees, toggles,
special targets, token links, `registerToFarm`, the current `step`) — deliberately NOT
`check`/`checking` (a live chain snapshot, re-derived fresh on resume, not a choice). Gated to
start saving once `curve !== null`. "Finalized" is the owner's own definition, applied literally:
`startRun()` — the Review step's `Start` button, which fires the actual `UEV_Issue` call — is the
ONE place the draft is cleared. On open, a loaded draft shows a dedicated "step -1" screen
(`resumeOffer` state, rendered instead of the normal step) offering Resume (restores every field,
jumps to the saved step) or Start a new wizard (discards the file); no precedent existed anywhere
in this app for a multi-step form draft (every "resume" elsewhere re-derives CHAIN state, never
replays a saved form) — this is new ground, scoped narrowly to this one wizard.

**(1) Numbering + size.** `STEP_ORDER`/`StepBadge` in `IssuePoolWizard.tsx` — "Step N of 8" on
every one of the 9 panels. `FlowPanel.tsx` (shared by this wizard AND `FarmRegistrationFlow`)
widened `max-w-md` -> `max-w-2xl`, added `max-h-[90vh] overflow-y-auto` since a wider panel makes
a tall one more likely on a short screen and nothing bounded height before.

**(2) Principal row.** The ownership status line (owned-by-you / not-you) is now gated on
`needsOwnership` (`curve === "S" || !isFirst`) — the SAME condition `UEV_Issue`'s own `ptte =
(drop 1 pt-ids)` exempts for amp = -1.0 — so it simply never renders for the one row the chain
itself never checks. `ownershipOk`'s actual gating logic was untouched; only the display line
changed, per the owner's own framing ("no need for providing ownership... automatically allowed").

**(3) Token picker + foreign-owner signing — the largest piece.** Three chain facts, all found
reading Pact source directly rather than assumed:
- `DPTF::UR_P-KEYS()` (`(keys DPTF|PropertiesTable)`) IS a real global true-fungible enumerator —
  this file's own header used to say there wasn't one, which was true of `ISSUE_LIQUIDITY_SCORE`'s
  constraint but not of this module; measured 296 tokens, no pagination anywhere in `05_DPTF.pact`.
- `DPTF::URH_OwnedTrueFungibles(account)` answers "which tokens can this account manage" —
  `(map (at "id") (select DPTF|PropertiesTable ["id"] (where "owner-konto" (= account))))` —
  already used in production (`poolChain.ts`) for the identical purpose; this is the "owned" group,
  NOT a JS comparison of each token's `owner` field against the connected account (the first draft
  of this work used the JS comparison; corrected the same day on the owner's own follow-up).
- `DALOS::UR_AccountGuard(account) -> guard` (`01_DALOS.pact`) — the missing piece for resolving
  an ARBITRARY account's real guard, needed once a selected token's owner is someone else.

`TokenPicker` (new component in `IssuePoolWizard.tsx`) replaces the free-text `<input>` for every
non-Principal row: search field first, then "you own" / "not owned by you", both alphabetical,
backed by one batched read each (`allTokensCode`/`manageableTokensCode` in
`src/lib/swp/issuePoolChain.ts`). Blessed/Reserved/Frozen-prefixed ids (`B|`/`R|`/`F|`) are
filtered out of BOTH groups — each is a FULLY INDEPENDENT DPTF properties row (confirmed: the
LINK is a field, `frozen-link`/`reservation-link`/`blessing-link`, on the MAIN token's row; the
variant itself is its own token with its own id literally prefixed, mirroring `DPTF::URCv_Parent`'s
own `(take 2 id)` dispatch) — not ordinary pool legs, so they have no business in this picker.

Selecting a token owned by someone else triggers the real validation: `ownerGuardsCode` resolves
that owner's actual guard, and `analyzeGuard`/`buildCodexPubSet` (`@stoachain/stoa-core/guard` —
the SAME engine `SigningZone` already used for every other guard in this app) checks it against
the connected codex. Satisfied -> the row clears with no further action. Not satisfied -> the
row renders `ManualKeyInput` (`@/components/ui/ManualKeyInput`) — the app's ALREADY-AUDITED,
one-field (private key only, pubkey derived and matched, never stored) convention, used here as a
deliberate substitution for the "two fields, public key and private key" the owner described;
building a second raw-key form alongside the one that already exists and is trusted was judged the
wrong call, stated here rather than silently done. Until one of the two resolves, `tokensStepOk`
blocks `Next`.

The resolved guard is not cosmetic: `RegistryOpCFMModal.tsx`'s `extraGuards`/`additionalGuards`
wiring — fully built and tested (`SigningZone`'s `additionalAnalyses`/`ManualKeyInput` render
path) but with ZERO callers anywhere in the app before this — is now fed from
`IssuePoolWizard.tsx`'s own `extraOwnerGuards` memo, so the real "issue" transaction actually
carries that owner's key as a required signer, not merely a UI checkmark. `extraGuards`'s own
type gained an optional `label`, and `signerGuards`/`additionalGuards`'s `readonly string[]` vs
mutable `string[]` mismatch needed a small spread-copy at the boundary.

**Simulate was updated too**, because leaving it alone would make it dishonest: `simulateCombined.ts`'s
`guard: IKeyset` (singular — "every step is signed by the SAME connected account", true until this
round) became `guards: readonly SimGuard[]` plus `resolvedForeignKeys`, both already accepted one
level down by `CodexSigningStrategy.execute` and merely never threaded through this module's own
param. `handleSimulate` now passes `[guard, ...extraOwnerGuards]` and the wizard's own
`manualKeys` map, so "Simulate All Transactions" asks the chain to satisfy the IDENTICAL signer
set the real transaction would, rather than reporting false success for a pool the chain would
actually refuse on a missing signature.

**Verified:** `IssuePoolWizard.render.test.tsx` grew to 16 tests (dropdown selection replacing
free-text id entry throughout; a new `step -1 — resume offer` describe block, 6 tests; a
foreign-owner-satisfied-by-codex test asserting the real `extraGuards` payload; a
foreign-owner-needs-manual-key test using a REAL derived keypair via `tryDerivePublicKey`; a
Simulate-with-foreign-owner test asserting `executeMock`'s own `guards` array; a dedicated
grouping/filtering test proving the "owned" group comes from `URH_OwnedTrueFungibles` rather than
a JS `owner` comparison, and that `B|`/`R|`/`F|` ids never appear in either group). New
`issuePoolWizardDraft.test.ts` (7 tests) pins save/load/clear and defensive shape validation on a
corrupted or future-shaped entry. `tsc`/`eslint`/dead-code ratchet/full `vitest`/`vite build` all
clean — the two tsc errors and one newly-unreachable file (`use-ouro-api.tsx`'s unused
`experimentalCurvesEnabled`, `PatronSpend.tsx`'s unused `noViablePatron`, `originCurve.ts`) seen
during this round were all confirmed, via `git status`/`git diff`, to be a CONCURRENT,
uncommitted session's edits (an "experimental curves retired" change), not this work's.

## 3h. Dropdown clipping fix, and LP-token exclusion / RBT tagging (2026-12-08, same day)

Two more owner messages, same day as §3g:

1. *"the drop down list is fucked"* (screenshot: the token picker opened, the search field was
   visible, nothing below it was). Root cause: `TokenPicker`'s panel was `position: absolute`
   inside TWO nested `overflow-y-auto` containers (the tokens step's own list, and the modal
   around it) — a browser clips an absolutely-positioned descendant to every ancestor's overflow
   box, not just the nearest one. No existing primitive in this app covers "floating panel with
   an inline search field" (Radix `Select`/`DropdownMenu` portal correctly but have no search
   slot; no `Popover` dependency installed; no `Command`/`cmdk`-style combobox anywhere), so the
   fix is a hand-rolled `createPortal(panel, document.body)` with `position: fixed` computed from
   the trigger's `getBoundingClientRect()` — recomputed on scroll/resize while open (both
   containers scroll independently), flipping upward when short on room below, closing on an
   outside click or Escape (neither existed before).

2. *"LP tokens shouldnt be on the list. Autostake RBTs i think should also be taken from the
   list, allthough they arent specifically disallowed at the protocol level... for now we should
   tag them as RBTs... add a medallion."* Two chain facts confirmed by reading source directly:
   an LP token's id always starts with its curve letter (`SWPI.pact`'s own id construction via
   `U_SWP.pact`'s `UC_Prefix`/`UC_LpID`, separately refused by name in `ATS.pact`'s
   `UEV_IssueData`) — reused `assetTags.ts`'s existing `LP_PREFIXES` (already gate-tested against
   the chain's own `CT_ANK_LP_PREFIXES`) rather than re-declaring a third copy. An RBT is
   `DPTF::URC_IzRBT(id)` — true when a token's own `reward-bearing-token` field lists at least
   one atspair using it — which is NOT a chain-side refusal, so it rides along in the SAME
   batched `allTokensCode` read as every other display field (one extra `try`-wrapped call per
   id) rather than filtered, and `TokenPicker` renders an amber "RBT" badge on both the option
   row and the trigger once picked (so the warning survives the panel closing).

**Verified:** `IssuePoolWizard.render.test.tsx` grew to 17 (the grouping test extended with
three LP-prefixed fixtures proving exclusion from both groups independent of the owner field; a
new RBT-tagging test proving the badge on both the option row and the post-selection trigger).
`issuePoolChain.test.ts` grew from 11 to 20 (dedicated coverage for `isSpecialVariant`/`isLpToken`
and every chain-read helper this round touches — `allTokensCode`/`fromAllTokens`,
`manageableTokensCode`/`fromManageableTokens`, `ownerGuardsCode`/`fromOwnerGuards` — none of
which had direct unit tests before, only indirect coverage through the wizard's own render
tests). `tsc`/`eslint`/dead-code ratchet/targeted `vitest`/`vite build` all clean; also fixed an
unrelated stray `useMemo` missing-dependency lint warning (`pureKeypairs`) found in passing.

## 3i. Consistent popup size, Weights step as numbered items, and the REAL Primal guard (2026-12-08)

Three more owner asks, same day as §3g/§3h:

1. *"we maintain the Popup similar sized at all the steps."* `FlowPanel` gained `min-h-[520px]`
   (floor, not a fixed height — `overflow-y-auto` still handles a step taller than that).
2. *"the Step 2 we present all the available options as bulleted points"* — the weights step's
   three paragraphs (weights / amplifier / primal) became three numbered cards (`Item` helper,
   local to the step), each showing either the real choice (Weighted's per-token inputs,
   Stable's amplifier box) or the fixed fact for that curve (equal weighting, -1.0), so the step
   reads as "here are your three decisions" rather than conditional prose.
3. The big one — Primal pool: *"we verify if there are in codex keys that verify the Demiurgoi
   Admin keyset, if they are, its presented as checked. if not, we present the user with an
   input field for Public key and Private key. Next step is achievable only if all checks pass
   here."*

**Two chain facts, confirmed by reading source directly, not assumed:**

- The OLD check (`DALOS::UR_DemiurgoiID`, a stored list of account-id STRINGS, checked by literal
  membership of the single connected account) was answering the WRONG question. The chain's real
  admin gate — `SWPI|C>ISSUE`'s `(if p (compose-capability (GOV|SWPI_ADMIN)))` ->
  `(enforce-guard GOV|MD_SWPI)` — is against ONE static NAMED KEYSET
  (`GOV|MD_SWPI` = `(keyset-ref-guard (GOV|Demiurgoi))` = `ouronet-ns.dh_master-keyset`), not N
  per-account guards. So the right question is the SAME one the foreign-token-owner feature (§3g)
  already asks — "does the codex (or a manual key) satisfy THIS guard" — just against a
  different, single, fixed guard. New `demiurgoiGuardCode()` in `issuePoolChain.ts`:
  `(let ((g (DALOS.GOV|MD_DALOS|GUARD))) (describe-keyset (at "ks" (at "keysetref" g))))` — the
  keyset NAME is derived from the chain's own reader rather than hardcoded, so a future rename
  cannot silently desync this file from it. `demiurgoiCode`/`fromDemiurgoi`/`isDemiurgoi` deleted
  outright (zero other callers, confirmed by grep) rather than left as dead code alongside the
  correct replacement.
- **Ticking "Primal pool" in this wizard had NEVER done anything on chain, this whole time.**
  Every `ISSUE_*_POOL` spec in `poolOpSpecs.tsx` declares `{ param: "p", kind: "const", value:
  false }` — a DELIBERATE choice from an earlier round, documented in that field's own comment
  ("the `true` branch composes `GOV|SWPI_ADMIN` and is refused for every non-Demiurgoi caller...
  a toggle whose only outcome is a refusal is a trap"), made when the generic flat form had no
  way to verify admin capability. `RegistryOpCFMModal`'s own rule — "a page-supplied value wins,
  WHATEVER the field's declared kind" — means `supplied["p"] = isPrimal` is all that was needed
  to make the wizard's own verified choice actually reach the chain; the fix is `supplied`, not a
  spec change (every OTHER caller of these specs keeps the safe `false` default, unaffected). The
  identical gap existed in `simulateIssueQueue.ts`'s `issueStepCode` (`p: false` hardcoded) —
  fixed the same way, `IssueQueueState` gained `isPrimal: boolean`.

The UI mirrors §3g's foreign-token mechanism exactly: tick Primal -> codex-satisfied shows a
green confirmation and the pool can proceed; not satisfied shows `ManualKeyInput` (same one
field, private key, pubkey derived — not a new two-field form) and blocks Next
(`primalGuardOk`) until resolved. The resolved guard becomes ONE more `extraGuards` entry
(`primalExtraGuard`, combined with `extraOwnerGuards` into `allExtraGuards` for the real issue
step) and is included in "Simulate All Transactions"'s own `guards` array the same way a
foreign-owned token's guard already was.

**Verified:** `IssuePoolWizard.render.test.tsx` grew to 20 (a `Primal pool` describe block —
codex-satisfied end-to-end through to the real `SUPPLIED:`/`EXTRA-GUARDS:` payload; codex-absent
blocked-then-resolved-via-manual-key; leaving Primal unticked never blocks Next even with no
guard resolved). `issuePoolChain.test.ts` updated (removed `fromDemiurgoi` coverage, added
`demiurgoiGuardCode`/`fromDemiurgoiGuard`). `simulateIssueQueue.test.ts` gained the `isPrimal`
field on its fixture plus a dedicated test proving `p` reaches the emitted call as the real
argument, not a hardcoded `false`. `tsc`/`eslint`/dead-code ratchet/targeted `vitest` (107
passing across the touched suites)/`vite build` all clean.

## 3j. A real welcome screen for both entry points, not a half-empty card (2026-12-08, same day)

Owner, pointing at the step -1 resume-offer screenshot: *"if we have a bigger page, we need to
properly fill this with bigger text and/or bigger buttons presented in the middle... Lets add a
title a small introduction, Welcome to the pool Issuance or something, How do you want to
start."* §3i's `min-h-[520px]` floor on `FlowPanel` fixed "every step a different size" but
created the inverse problem for the two SHORT entry screens — a title/paragraph/button-row now
floated at the TOP of an otherwise-empty ~500px card.

Both entry points got the same treatment: a `flex flex-col items-center justify-center` wrapper
with its OWN `min-h-[420-460px]` (self-established, not a CSS percentage against `FlowPanel`'s
`min-height` — that resolution is unreliable across browsers for a plain block ancestor, so this
sidesteps it rather than depends on it), opening with "Welcome to the Pool Issuance Wizard", a
one-paragraph explanation of what the wizard does, and a bigger "How do you want to start?"
prompt leading into bigger buttons:
- The CURVE step (the true first screen, no-saved-draft case) — the three curve-choice buttons
  grew (`px-3 py-2` -> `px-4 py-3`, `text-[10px]` hint -> `text-[11px]`) and gained the welcome
  framing above them.
- The step -1 RESUME OFFER screen — same welcome framing, with the actual resume-specific
  content ("An unfinished run was found", the draft's curve/token-count/step summary) in its own
  bordered box between the intro and the "How do you want to start?" / button row.

**Verified:** every existing `"Which curve?"` text assertion across the test file updated to the
new `"Welcome to the Pool Issuance Wizard"` title (4 call sites); the resume-offer's own test
updated for the restructured copy (title, "An unfinished run was found" sub-heading, the exact
summary sentence re-matched against its new wording, "How do you want to start?"). All 20
`IssuePoolWizard.render.test.tsx` tests pass unchanged in substance. `tsc`/`eslint`/dead-code
ratchet (identical confirmed-external numbers to §3i)/targeted `vitest` (85 passing)/`vite
build` all clean.

## 3k. "Stuck checking the Demiurgoi admin keyset" — a real bug, found and fixed (2026-12-08, same day)

Owner, live-testing §3i's Primal pool mechanism: *"i think its stuck at checking the demiurgoi
admin keyset, or at least if its not stuck and checking multiple keys we need to be showing a
progress bar if it indeed it checks something, and wasnt stuck."*

**It was genuinely stuck, and the root cause was in the NEW Pact code, not a slow read.**
`demiurgoiGuardCode()` (added in §3i) read `(at "ks" (at "keysetref" g))`, on the assumption
`keyset-ref-guard`'s own `keysetref` field nested a `{ks: "<name>"}` object. Checked against this
app's own two OTHER existing call sites that already read this exact guard field
(`secureMasterAccount.ts`'s `guard.keysetRef ?? guard.keysetref`, `useNativeTransfer.ts`'s
`g.keysetref`) — both treat it as a plain STRING directly, never indexing `.ks`. So the real
code was `(at "ks" <string>)`, a Pact type error — thrown INSIDE the `/local` read, which
resolves the underlying fetch PROMISE normally (a failure envelope, not a JS-level rejection), so
`usePersistentRead`'s own `.error` field never populates either. The one thing that DOES
correctly flip is `.loading` (false once the fetch settles, success or not) — and the render
logic was keying off `!demiurgoiGuard.data` alone, which cannot tell "still in flight" apart from
"resolved, found nothing usable". Both failure modes rendered the exact same static text forever.

**Fixed in two places, deliberately:** the Pact code itself (`(at "keysetref" g)`, no `.ks`
indexing), AND the render logic, independently — so a FUTURE genuine chain-side failure (a
renamed keyset, a gateway hiccup) shows a loud, retryable error ("could not resolve the
Demiurgoi admin keyset... [retry]") rather than silently looking frozen again. The
genuinely-still-loading case now shows a visible spinner (`FlowSpinner`, already used elsewhere
in this exact file for "Confirming:" states) next to the text, addressing the second half of the
owner's message directly — not a literal multi-step progress bar (there is only ONE guard read
happening, not "multiple keys" checked one at a time; `analyzeGuard`'s own codex-key comparison
is synchronous, in-memory, and not the slow part). The SAME spinner was added to the
foreign-token-owner "checking whether this owner's signing key is reachable…" row (§3g) for
visual consistency — that one's loading/resolved distinction was already correct, it just never
had a spinner.

**Verified:** two new tests in `IssuePoolWizard.render.test.tsx` (a forced-loading fixture path
proves the spinner shows and the error text does NOT; a resolved-to-null fixture proves the
error+retry shows and the static "checking" text does NOT, with Next correctly still blocked).
The pre-existing `issuePoolChain.test.ts` assertion that had pinned the WRONG shape
(`(at "ks" (at "keysetref" g))`) corrected to match the real fix, with its own doc explaining
why the old pin was wrong rather than silently rewritten. `tsc`/`eslint`/dead-code ratchet
(identical confirmed-external numbers)/targeted `vitest` (87 passing)/`vite build` all clean.

## 3l. The REAL remaining bug behind §3k's fix: a function that was never deployed (2026-12-08, same day)

Owner, live-testing §3k's fix: *"didnt work"* — screenshot showed the NEW error path working
correctly ("could not resolve the Demiurgoi admin keyset on chain... retry"), proving §3k's
UI-side loading/error fix was genuinely live, but the underlying chain read was STILL failing.

**The real bug: `DALOS::GOV|MD_DALOS|GUARD` was never deployed, and was never even committed.**
`git log --all -S'GOV|MD_DALOS|GUARD'` in the Pact repo finds it in NO revision, on any branch,
ever. It was an UNCOMMITTED `OuronetDalosV4` interface addition sitting in that repo's own
working tree at the exact moment §3i/§3k were written — `01_DALOS.pact` had already shown `M` in
`git status` the whole time, which was the tell nobody read. Querying a function that was never
deployed does not fail loudly: the chain's refusal decodes to the exact same `null` as every
other unusable-result case `issuePoolChain.ts`'s own `unwrap()` handles, so §3j's bug (a type
error inside the exec) and §3l's bug (calling a nonexistent function) were INDISTINGUISHABLE from
the UI side — both just "the read came back with nothing."

**Fixed by using a DIFFERENT, already-deployed function instead of patching the broken one
further.** `GOV|Demiurgoi` — `(defun GOV|Demiurgoi () (+ (CT_Namespace) ".dh_master-keyset"))` —
is declared and defined in the COMMITTED `OuronetDalosV3` interface/module (confirmed via
`git show HEAD:.../01_DALOS.pact`), takes no guard, returns the keyset NAME directly as a plain
string, and needs no indirection through a guard-returning wrapper at all:

```
demiurgoiGuardCode = () => `(describe-keyset (${DALOS}.GOV|Demiurgoi))`
```

— one function call fewer than the §3k version, and the one function it DOES call is live.

**Lesson, stated plainly:** the research agent that first found `GOV|MD_DALOS|GUARD` (§3i) read
the Pact repo's WORKING TREE, not `HEAD` — it never ran `git status`/`git diff` to check whether
what it found was actually committed, let alone deployed. The fix pattern this whole wizard has
followed all day — "read Pact source directly, don't assume" — needed one more clause: read
source directly AND confirm it is the DEPLOYED revision, not merely what happens to be sitting
in a working tree. `HOW-DEPLOY-ROUNDS-WORK.md`'s own warning ("`git diff` answers 'uncommitted',
not 'undeployed'" — true in the other direction too, here) applied exactly, and wasn't checked.

**Verified:** `issuePoolChain.test.ts`'s pin updated to assert the new, simpler code shape
exactly (`'(describe-keyset (ouronet-ns.DALOS.GOV|Demiurgoi))'`) rather than a substring, since
there is no longer a `let`/guard-field-indexing shape worth partially matching. Removed dead
fixture residue in `IssuePoolWizard.render.test.tsx` left over from the EARLIER `demiurgoiCode`/
`UR_DemiurgoiID` mechanism (deleted two rounds ago, but its mock fixture/dispatch branch were
never cleaned up). `tsc`/`eslint`/dead-code ratchet (identical confirmed-external numbers)/
targeted `vitest` (87 passing)/`vite build` all clean.

## 3m. Close button + confirm prompt, and the real Dispo-aware spending field (2026-12-08, same day)

Owner, two asks together: *"the Popup needs a close button on the Corner. with a prompt, are
you sure you want to give up the wizard, your progress will be saved"*, and — pointing at a
screenshot of the "Opening supplies" step — *"at the opening supplies we need to add the known
input spending field from the Papyrus pages... Ouro has dispo button, which allows spending into
the negatives... i want to use 500 vesta and 50000 Ouro... and i need to activate dispo for
that."*

**Close button.** `FlowPanel.tsx` gained an optional `onRequestClose` prop — undefined for every
OTHER caller (`FarmRegistrationFlow`, the wizard's own run/halted/done sub-panels, which already
have explicit exits) leaves them unchanged. Rendering it required splitting the panel's own
markup: the close button needs to stay pinned at the top-right corner regardless of how far the
step's OWN content has scrolled, which a button living inside the scrolling div cannot do — so
the outer panel is now `flex flex-col` with the button as an absolutely-positioned sibling of a
NEW inner `flex-1 min-h-0 overflow-y-auto` scroll wrapper (not `h-full`, which does not reliably
resolve against a block ancestor whose own height is `auto` + `min-height` — the exact case
here; a flex child's height resolves properly against its flex container, which `h-full` against
a plain block does not guarantee cross-browser). `IssuePoolWizard.tsx` owns the actual
confirm-dialog logic (`requestClose`, gated on `curve !== null` — nothing to lose before a curve
is chosen, so it closes immediately there) and wires `onRequestClose={requestClose}` into the 10
main step `<FlowPanel>`s (resume-offer, curve, tokens, weights, amounts, fees, toggles,
special-tokens, farm, review) — not the nested run/halted/done sub-panels, which already have
their own explicit exits and no draft left to protect by the time they show (`startRun()` already
cleared it).

**The Dispo-aware spending field.** Confirmed on chain BEFORE wiring anything in (this round's
own standing discipline) that Dispo genuinely matters here, not just cosmetically: `SWPI`'s own
opening-deposit debit (`XE_IssueWrite` -> `TFT::C_MultiTransfer` -> `DPTF::XB_DebitTrueFungible`)
is the SAME standard debit path every ordinary transfer uses — it is not a bespoke SWP debit, and
it re-derives real Dispo capacity (`TFT::UDC_GetDispoData`, computed live off the account's Elite
Auryn holdings, never a stored toggle) fresh on every leg, feeding `DPTF|C>DEBIT`'s overdraft
floor check. So an OURO leg bigger than plain balance genuinely succeeds on chain today, provided
real dispo capacity covers it — showing the toggle here is honest, not decorative. (Dispo itself
turned out NOT to be a toggleable transaction at all, contrary to the first reading of the owner's
own phrasing — it is an automatic, always-on overdraft capacity every standard OURO debit already
respects; the "Dispo" button in the UI only changes which balance figure — plain vs.
dispo-inclusive virtual — is shown as the ceiling/MAX value.)

The plain free-text `<input>` per token row is gone from "Opening supplies": an OURO-id leg now
renders `ResidentSpendOURO` (already-built, already-audited, used everywhere else in the app for
exactly this), every other token renders the generic `ResidentSpendToken` — both from
`src/components/cfm/ResidentSpend.tsx`, imported directly rather than reimplemented. Both run in
`variant="free"`, controlled by the SAME `t.amount`/`setTokenField` state the old plain input
used, so nothing about the wizard's own amount-handling logic (`amountsOk`, `worth`, `spawnOk`)
needed to change.

**Verified:** `IssuePoolWizard.render.test.tsx` grew to 27 — a `close button + confirm-to-give-up
prompt` describe block (4 tests: immediate close pre-curve, confirm-prompt post-curve, "Keep
going" returns to the exact step, "Close wizard" actually calls `onClose`) and a routing test
proving an OURO leg renders `ResidentSpendOURO` and every other token renders
`ResidentSpendToken`. `ResidentSpendOURO`/`ResidentSpendToken` are mocked down to plain controlled
inputs in this file (same `placeholder`/`freeValue`/`onFreeChange` wiring) — they already have
their own coverage elsewhere (`ouro-dispo.test.tsx`) and fetch real balances over the network,
out of scope for a test file that exists to pin the WIZARD's own logic. `FarmRegistrationFlow`'s
own 13 tests re-run unchanged (its `FlowPanel` markup restructuring is transparent to it — no
`onRequestClose` passed, same render). `tsc`/`eslint`/dead-code ratchet (identical
confirmed-external numbers)/targeted `vitest` (92 passing)/`vite build` all clean.

## 3n. MAX-button decimal bug, scrollable amounts, Ouronet-account wording, Elite-tier fee caps, and copy-fee-structure (2026-12-09)

Owner, one message covering five things, after testing the §3m round live:

1. *"clicked max on the vesta, it added 500 not 500.0 which is important to get right."*
2. *"if there were 7 Tokens choosen, wed have to create a scroll here on the popup."*
3. *"in the fee tab, Account is Ouronet Account, not chainweb account. so it must be changed."*
4. *"you gotta verify if adding 7 fee targets needs special permission... depends on the Elite
   Account Tier... if my elite account tier allows adding 4 position, when i add the 5th
   position, it would be added, but it would be closed, wont allow input, and a message would
   state, to add a 5th target, increase your elite account tier."*
5. *"i would like to add a special functionality, namely to copy the fee structure of existing
   pools."*

**(1) The MAX bug was app-wide, not wizard-specific.** `inputs.tsx`'s own `trimTrailingZeros`
feeds every `FreeAmountInput`/`CfmTokenBalanceRow` MAX button in the whole app — it stripped the
decimal point entirely whenever every fractional digit was zero (`"500.000000"` -> `"500"`),
exactly the bare-integer literal `FreeAmountInput`'s own typing path already auto-corrects out of
("Pact rejects integers" — its own comment). Fixed to always leave at least one digit after the
dot. Extracted to a NEW dependency-free module, `src/components/cfm/decimalInput.ts` — `inputs.tsx`
pulls in CodeMirror + the Lezer Pact grammar, which fails vitest's import-analysis transform
outright (confirmed empirically: importing one named export from `inputs.tsx` in a test crashes
before any assertion runs), so the fix needed its own home to get a real, isolated unit test. A
SEPARATE, differently-purposed `trimTrailingZeros` in `src/lib/utils.ts` (explicitly a
DISPLAY-only helper, confirmed via its own test's own doc string) was left untouched.

**(2)** The amounts-step token list gained `max-h-[360px] overflow-y-auto`, matching the
"tokens" step's own existing bounded-scroll convention — Back/Next now stay reachable without
needing to scroll the whole popup.

**(3)** The special-fee-target rows gained an explicit "Ouronet account" column label, and the
placeholder changed from bare "k:account" to "Ouronet account, e.g. k:account" — the format
example stays (Ouronet accounts commonly ARE `k:`-prefixed), but it no longer reads as implying a
raw Chainweb account.

**(4) Elite-tier fee-target cap — confirmed real, not assumed.** `15_SWP.pact`'s own
`SPW|S>UPDATE_SPECIAL-FEE-TARGETS` defcap checks the pool OWNER's `DALOS::UR_Elite-Tier-Major`,
not a flat 7: major 0/1 -> 1, 2 -> 2, 3 -> 3, 4 -> 4, 5/6/7 -> 7. New `eliteTierMajorCode`/
`maxSpecialFeeTargets` in `issuePoolChain.ts` mirror this exactly, checked against the connected
account (who the new pool's owner-konto will actually be at issuance). The UI renders precisely
what the owner described: a row past the cap still exists and is still removable, but its
account/value inputs lock, with "Your Elite Account Tier allows N special-fee targets —
increase your Elite Account Tier to add a Nth target, or remove this row" underneath, and Next
stays blocked (`targetsOk` now also requires the tier to be RESOLVED, not just within range —
loading and "known to be over" must never look the same, the same lesson §3k's Demiurgoi-guard
fix already established).

**(5) "Copy fee structure from an existing pool."** New `ownedPoolsCode`/`poolFeeStructureCode`
in `issuePoolChain.ts` — `SWP::URH_OwnedSwapPairs` (the SAME enumerator `swp-pairs-proto.tsx`'s
own "Pools I own" tab already uses, mirrored rather than imported — that file is a route
component, far too heavy to pull in by value) lists the account's own pools; `UR_FeeLP`/
`UR_FeeSP`/`UR_FeeSPT` (no single combined reader exists on chain for these three) are batched
into one read for whichever pool is picked. A "Copy" button applies `feeLp`/`specialFeeOn`/
`specialFee`/`specialTargets` in one click — and the SAME tier-gating UI from item (4) applies
automatically to whatever gets copied in, with no extra code, since it is reading the identical
`specialTargets` state manual entry would produce. Deliberately scoped to pools the connected
account OWNS, stated as such — no "every pool on chain" enumerator exists for a broader picker.

**Verified:** `decimalInput.test.ts` (NEW, 3 tests, isolated from `inputs.tsx`'s CodeMirror
import entirely). `IssuePoolWizard.render.test.tsx` grew to 32 — a `Fees` describe block (5
tests: blocked-while-tier-unresolved, locked-rows-with-message under a tier of 3, all 7 allowed
at tier 5+, copy-applies-the-whole-form, copy-section-hidden-with-no-owned-pools).
`tsc`/`eslint`/dead-code ratchet (one real new entry caught and fixed the same way as every prior
round — `PoolFeeStructure` un-exported, nothing imports it by name)/targeted `vitest` (100
passing)/`vite build` all clean. A full, untargeted `vitest run` was ALSO run this round
specifically because `inputs.tsx` is a shared, widely-used component — broader blast-radius
changes get the broader check.

## 3o. Simulate All Transactions actually works now, a visible progress panel, and farm step 8 for an out-of-wallet owner (2026-12-09)

Owner, after live-testing §3n's round: *"step 8 should be accepting the LP in the Farm by the
FVT owner, its missing from the wizard. Also i tried simulation, we need a progress bar on
simulating to see how its simulating transactions... because it failed"* — with a screenshot of
the chain's own refusal: *"Failed to buy gas: Payable Modules / form count not satisfied."*

**Simulate was genuinely broken, not slow.** `DALOS::GAS_PAYER` (`01_DALOS.pact:471-558`) races
the submitted exec code's TOP-LEVEL FORM COUNT against three allowed shapes: 1 form (allow-listed
prefix), 2 forms (both `coin.C_`), or 3+ forms shaped EXACTLY `(namespace "ouronet-ns")` / an
IGNIS donation (>= 25 IGNIS, via `TS01-C1.DPTF|C_Transmute`) / a form starting `(let`. Every
nested enforce in this check is deliberately MUTE (`01_DALOS.pact`'s own comment), so a caller
always sees the generic outer message, never the real reason. `buildSimulateCode` emitted a bare
single `(let* ...)` — one form matching none of the three allowed shapes — so gas-buying refused
before a single nested call in the combined payload ever ran. **Fixed by emitting the exact
3-form "sponsored-let" shape** — already live in production elsewhere in this app for an
unrelated feature (`tokenOpSpecs.tsx`/`unityOpSpecs.tsx`'s virgin-unwrap gas-station case 3),
mirrored here rather than invented: `patron`/`executor` on the donation are both the wizard's
own `executor`, per that precedent's own ruling. One real, honest consequence: Simulate now
needs the connected account to actually hold >= 25 IGNIS (a real debit the chain's gate charges
even during a `/local` preflight, since preflight evaluates against real chain state — nothing
else is ever broadcast or spent), stated in the UI upfront.

**Progress panel** — a visible spinner + "Simulating all N transactions as one combined, signed
dry run…" while in flight (it genuinely is one combined transaction, not N separate ones, so
there is no real per-step progress to show — what was missing was visible motion, not silent
static button text), and a failed result now states explicitly that the refusal covers the WHOLE
combined run, pointing at the step list's own entrypoint names as the likeliest match for the
chain's wording.

**Farm step 8, the actual missing feature.** `canAcceptImmediately` used to ask only "is the
farm owner's account already one of the connected wallet's own accounts" — correctly described
by the owner as "missing" for the (likely MORE common) case where it isn't. Replaced with the
exact mechanism `IssuePoolWizard.tsx`'s own foreign-token-owner feature already built:
`DALOS::UR_AccountGuard` resolves the farm owner's REAL guard, `analyzeGuard`/`buildCodexPubSet`
checks whether the codex already satisfies it, and a `ManualKeyInput` fallback lets the user
prove it with a private key otherwise. Confirmed SAFE before implementing (a genuinely new
combination — `executor` itself being a foreign, non-wallet account, which no existing caller in
this app had done): `RegistryOpCFMModal`'s own wallet-membership-based `accountAccountForSigning`
resolution cleanly contributes NOTHING to the required signer set when it can't find a match (it
is `ownerGuard`, filtered via `.filter(Boolean)`, that actually gates execution — a SEPARATE,
display-only `accountAccountForSigning` falls back to the user's own connected account for a
cosmetic "Account Guard" row only), and the real on-chain `executor` argument is unaffected
regardless. The resolved farm-owner guard is supplied via the SAME `extraGuards` mechanism
`IssuePoolWizard.tsx` already uses, with `executor={matchedFarm.owner}` unchanged.

**Verified:** `simulateIssueQueue.test.ts` grew to 12 (the stale `/^\(let\*/` pin corrected with
its own explanation; a new "gas-sponsor door" describe block pinning the exact 3-form shape and
the donation call's literal text). `IssuePoolWizard.render.test.tsx` grew to 33 (a progress-panel
test using a manually-controlled, deferred `preflightSigned` promise to observe the in-flight
state). `FarmRegistrationFlow.render.test.tsx`'s whole step-8 block rewritten for the new
mechanism — 4 preconditions (no match, already-own, still-resolving, resolved-to-nothing) plus
the codex-satisfied happy path, asserting the real `EXTRA-GUARDS:` payload the admit step now
carries. `tsc`/`eslint`/dead-code ratchet (identical confirmed-external numbers)/targeted
`vitest` (105 passing)/`vite build` all clean.

## 3p. Real 1/N simulate progress, the "7 vs Farm Registration is 4" scope explained, and a pre-simulation Pact-code/cost preview (2026-12-09, same day as §3o)

Owner, after live-testing §3o's round: *"it appeared like so, it didnt show 1/7 2/7 3/7
simulated, etc which is what i would have liked. Also how can there be only 7 transaction, when
the register LP to the Farm is 4 alone. Also there was no step 8 presented... Also we need to be
presenting a step before the simulation, where we show the pact code that would run, for each
transaction. compute its INFO function, and get a total quote on total Ignis and stoa costs for
the whole flow."*

**Real per-step progress, not an animation.** §3o's own progress panel was honest that Simulate
ran ONE combined, signed payload with no real per-step signal to show — and that is exactly what
changed: `handleSimulate` now runs one combined, signed `preflightSigned` call PER PREFIX of the
queue (`queue.slice(0, k)` for `k = 1..total`), reusing `buildSimulateCode` exactly as before —
nothing about that module needed to change, since slicing the queue down before building was
already a valid call shape. Each prefix is a genuinely separate signed dry run, so "k of N
confirmed" is mechanical fact, and the first prefix the chain refuses pins the exact failing step
by name (`RUN_LABEL(queue[k-1])`) instead of only being able to say "check the wording against
the list." Cost: `total` signed round-trips instead of one — each re-checks the SAME real,
uncommitted 25-IGNIS balance (nothing is cumulative across `/local` calls), so this is slower, not
riskier.

**"7 vs Farm Registration is 4 alone" was a communication gap, not a sizing bug.**
`simulateIssueQueue.ts`'s own header already documented, correctly, that Farm Registration is a
SEPARATE chain excluded from the count for a structural reason (its own ids don't exist until
this pool is actually issued) — nothing on the Review SCREEN said so. Fixed by stating it
directly: the count is "this pool's own setup" only, and ticking "register to a farm" now shows a
line naming Farm Registration's own up-to-5-step shape (issue an acquisition pool / issue a score
/ employ it / offer it / optionally accept it) and that it is NOT part of the number above or
covered by Simulate.

**Farm step 8 — re-verified, not re-built.** Re-read `FarmRegistrationFlow.tsx` directly against
the owner's renewed "step 8... missing" line. The mechanism §3o built is correct and still in
place: `needsForeignOwnerProof = !!matchedFarm && matchedFarm.owner !== account` deliberately
excludes the same-account case, because `C_RegisterScoreEntity` already admits in the SAME
transaction when the registrant owns the farm — offering a redundant "accept" checkbox there
would just be refused as "already a member" (comment already recorded this at the site). The
screenshot accompanying the owner's message was the MAIN wizard's Review screen (step 8 of 8 of
the WIZARD's own numbering, not Farm Registration's step 8) — before "Start" was even clicked, so
Farm Registration's own review screen (where its step 8 would show) was never reached in that
run. No code changed for this item; this entry records that the re-check happened.

**New: a Pact-code + cost preview, BEFORE Simulate.** New module `src/lib/swp/previewQueueCosts.ts`
— for each queued step, `buildCall` renders the literal call (a readable placeholder, e.g. "the
pool this flow issues", standing in for the real pool id this flow has not minted yet — NOT the
`sp`-bound symbol `simulateIssueQueue.ts` threads, since this module never combines steps into one
payload), and the matching `INFO_` cost preview is resolved the SAME way `RegistryOpCFMModal.tsx`
already resolves one for every other op in the app: `previewArgs` (`src/lib/previewArgs.ts`) maps
the execution args onto the preview's own parameter names (position-or-uniqueness-corroborated,
never guessed), `buildPreviewCall` builds the read, `pactQueryCache.query(call, "T2")` runs it —
a plain, free, UNSIGNED chain read, confirmed via direct research that ALL 9 of the wizard's
possible ops (`INFO_SWP|IssueStandard/IssueStable/IssueWeighted/UpdateFee/
UpdateSpecialFeeTargets/ToggleAddLiquidity/ToggleSwapCapability/EnableFrozenLP/EnableSleepingLP`,
`INFO_VST|CreateFrozenLink/CreateSleepingLink`) have a real, deployed preview reader — nothing
missing on the Pact side. Costs are summed into a running IGNIS/STOA total as each resolves; a
step whose preview cannot be resolved, or whose live read fails (plausible for steps after
"issue", since they all reference a pool id that does not exist yet), reports "cost preview
unavailable" rather than silently showing zero — the same "zero is a figure, not an absence"
discipline `ZbomCostPanel.tsx`'s own header states.

**The bug this surfaced, and the lesson in it.** The preview's own fetch effect first shipped
depending directly on `filledTokens`/`buildQueue` — both of which are UNSTABLE references
(`filledTokens = tokens.filter(...)` is a plain `const`, recomputed fresh every render, not
memoized) — which OOM'd the test worker outright (35 tests, 9 completed, 4GB+ heap) via an
unbounded re-fetch loop: fetch resolves -> `setPreviewCosts` -> re-render -> new unstable
references -> effect re-fires -> fetch again. Fixed with a real-signature ref guard (compare
`JSON.stringify(qState)` against the last one actually fetched, bail if unchanged) — robust
regardless of the deps array's own instability. A SECOND, subtler bug followed: a fetch queued
while still on Review (before "Start") can RESOLVE after "Start" is clicked, and its `.then()`
closure had captured `run.kind` as it was at fetch time (stale) — calling `setPreviewCosts` late
still re-renders the parent, and because `RunStep` is declared INSIDE this component (recreated
fresh every render, a pre-existing pattern not introduced here), that re-render remounts the
just-mounted live step's modal, detaching it from the document moments after it first appeared.
Gating the EFFECT itself on `run.kind === "building"` was NOT enough (it only stops a NEW round of
fetching, not one already in flight) — the real fix reads `run.kind` fresh, via a ref updated by
its own tiny effect, INSIDE the late-arriving `.then()` callback, so a stale promise correctly
no-ops once a run has actually started.

**Verified:** `previewQueueCosts.test.ts` (new, 6 tests: `queueStepCode`'s standalone/placeholder
shape, `queueStepCost`'s never-throws/failed-envelope/successful-parse paths — against the REAL
registry, only `pactQueryCache.query` mocked). `simulateIssueQueue.test.ts` unchanged (41 total
across the module, confirming the sliced-queue reuse needed no new coverage there).
`IssuePoolWizard.render.test.tsx` grew to 35 (two existing Simulate tests' copy updated for the
new progress/failure wording; one new test pinning real "1/3, 2/3, 3/3" progress across an
issue+add-liquidity+swap queue with a mocked failure at step 3; one new test for the preview
panel's code+total rendering, with `previewQueueCosts` mocked at the module boundary — the SAME
discipline as every other chain-touching dependency in this file, which is what the OOM actually
was: a real, unmocked network path firing on every Review-step mount across dozens of scenarios).
`FarmRegistrationFlow.render.test.tsx` unchanged (re-verification only, no code to cover).
`tsc`/`eslint`/`knip` (zero new entries)/targeted `vitest` (91 passing across 5 files, no OOM)/
full `vitest`/`vite build` all clean. Bumped to **2.123.0**.

## 3q. The REAL reason a genuine farm owner wasn't offered step 8: `buildCodexPubSet` missing its third argument (2026-12-09, same day as §3p)

Owner, live-testing §3p's round: *"yes but i own the fvt farm, yes i am not presented with the
option to choose to accept the LP at step 8. So something must be wrong."* — with a screenshot of
the farm's own Properties panel (AQP-Pairs -> Standard Score Aggregators -> Properties) proving
real ownership.

**First, ruled out by direct research:** a mismatch between the farm's `owner` field type and
the connected account. Traced both the Properties panel (`StandardAggregatorsTab.tsx`'s
`PropertiesPanel`) and `FarmRegistrationFlow.tsx`'s farm catalogue back to the SAME chain function
(`UR_FVT|OwnerKonto`) through the SAME TypeScript parser (`fvtChain.ts`'s shared `row()`/`str()`),
both typed plain `string`. No divergence found in that path at all.

**The REAL bug, found by running the FULL suite for the first time this round:** `FarmRegistrationFlow.tsx:182`
called `buildCodexPubSet(kadenaSeeds, kadenaAccounts)` — two arguments. This is the EXACT,
previously-diagnosed defect `codex-pub-set-includes-pure-keys.test.ts` exists to catch repo-wide:
*"`buildCodexPubSet(seeds, accounts, pureKeypairs?)` — omitting the third argument makes a key
held as a pure keypair invisible to the codex key set."* That test already covers the whole repo
by glob (not a hand-maintained list) and still caught this — meaning `FarmRegistrationFlow.tsx`'s
own call site was added (§3o, 2026-12-09) AFTER the original eight-site sweep, and the targeted
test runs this session had been scoped too narrowly to include the repo-wide sweep test until the
first FULL `vitest run` of the whole round. **Lesson: a targeted re-run of "the files I touched"
is not a substitute for the one repo-wide ratchet test that globs ALL call sites of a shared
primitive — it has to actually run, not just the files assumed relevant.**

A key held as a PURE KEYPAIR (imported or standalone, not HD-derived — exactly what a primary
"AncientHolder"/"Master" account is likely to be, per the owner's own screenshot) was therefore
invisible to this one codex set, so `analyzeGuard` reported the farm's OWN owner guard as
unsatisfied even though the connected wallet genuinely held the matching key — hiding the "accept
immediately" checkbox entirely and presenting the foreign-owner manual-key fallback instead, for
an account that was never actually foreign. Fixed by destructuring `pureKeypairs` from
`useWallet()` and passing it through, mirroring `IssuePoolWizard.tsx:449`'s already-correct call
exactly.

**Verified:** `codex-pub-set-includes-pure-keys.test.ts` (the repo-wide sweep) now passes with
ZERO two-argument call sites remaining. `shared-version-locator.test.ts` also surfaced as failing
in that first full run — unrelated to this bug, just this round's own version bump
(`VERSIONS.json`'s "e" slot) not yet synced; fixed with `node scripts/sync-shared-version.mjs
--write`. `tsc`/`eslint`/targeted `vitest` (101 passing across 8 files) all clean. Bumped to
**2.124.0**.

## 3r. The REAL reason step 8 looked missing again: "offer" auto-admits, the old "Done" screen never said so — plus an upfront ticker, and the Execute Code engine researched and found NOT reusable as asked (2026-12-09, same day)

Owner, after §3q's fix confirmed working for the checkbox itself: *"yes, now i see this. but
register pool to the farm is ticked, yet those transaction dont appear in the flow. Moreover,
last step accepting the pool to the farm is also missing. So the last step, accepting the pool to
the farm, has to be in similar manner to the 'issue as primal pool' with a ticker... Also [about
Simulate]... it has to be using the same engine we are using in the execute code page... BUT also
using the keys. So a complete and utter simulation."*

**First, ruled out by a new test:** that ticking "register to a farm" fails to mount
`FarmRegistrationFlow` at all. `IssuePoolWizard.render.test.tsx` gained a test that improves the
file's own `FarmRegistrationFlow` mock to render its REAL props (not a static placeholder — every
other test in the file had been asserting only that SOMETHING rendered, which is exactly what
would hide a genuine wiring regression) and proves `run.kind` correctly reaches `"farm"` with the
right `lpTokenId`/`principalTokenId` once the main queue finishes. The wiring was never broken.

**The REAL bug, found by reading `05_FVT.pact`'s `C_RegisterScoreEntity` directly:**

```pact
(if (= executor owner-konto)
    (with-capability (FVT|C>ADD-SCORE-ENTITY ...) (XI_AdmitMember ...))
    (with-capability (FVT|C>REGISTER-SCORE-ENTITY ...) (ref-RPS::XE_RegisterPending ...)))
```

Offering a score to a farm the EXECUTOR already owns ADMITS it in the SAME transaction — there is
no separate accept step, and none is needed, for the common case of registering your own pool's LP
to your own farm (owner ruling, quoted in the source itself: *"if someone registers a score and
the ownership of the fvt is verified, it should automatically be admitted in same function."*).
The Talos wrapper (`04_TS02-C3.pact`'s `AQP-FVT|C_RegisterScoreEntity`) returns ONE of two
sentences depending on which branch ran — *"admitted to farm X -- you own it, so no approval was
needed"* or *"registered with farm X; awaiting the farm owner's admission"* — and the OLD "Done"
screen said the generic, unconditional "offered to a farm" regardless of which one actually
happened. For the owner's own case (genuinely owns the farm, confirmed in §3q), the run had
ALREADY fully finished — and the screen described it as if nothing had been accepted yet.

**Fixed two ways:**
1. New `parseOfferResult` (`farmRegistrationResult.ts`), reading the chain's own sentence back —
   same "say so, do not guess" discipline as `parsePoolIssueResult`/`parseScoreIssueResult` — fed
   through `advanceDependent`'s new optional `observe` parameter (a SOFT side-channel: runs on the
   confirmed result but never halts the flow if the sentence doesn't match). The "Done" screen now
   says "admitted... nothing else to do" when that is what happened, or the original "offered...
   awaiting acceptance" wording when it is genuinely still pending — `null` (unrecognised sentence)
   falls back to the exact original text, so every pre-existing test needed no change beyond the
   one that genuinely reaches the admit-success path.
2. **The upfront "ticker"**, exactly as asked: a new checkbox on the WIZARD's own "farm" step
   ("Also accept the registration into the farm immediately..."), the same moment and pattern as
   the Primal-pool checkbox, threaded into `FarmRegistrationFlow` as `initialAcceptImmediately` —
   seeding that flow's own `acceptImmediately` state so the INTENT is expressed before Start, not
   asked a second time on a nested review screen reached only after the whole main queue finishes.
   The live key-availability check still runs where it has to (inside `FarmRegistrationFlow`,
   which alone holds the chain data for it).

**The Execute Code engine, researched and found NOT a fit for "using the keys."** Dispatched a
research agent into `useDeployQueue.ts`/`_livesandbox.py` to find what "the same engine... that
makes a sandbox version of the chain" actually does. Three mechanisms exist; the one matching the
owner's description (`fullRoundSimulate`) POSTs an ordered transaction list to
`/api/round-sim/sessions`, which spawns `python3 REPL/tools/_livesandbox.py` — it pulls EVERY
deployed module's source live from chain, builds a Pact REPL script loading the whole surface, and
replays each transaction inside its own `begin-tx`/`commit-tx`, so later transactions genuinely
see earlier ones' writes. **But it is deliberately signature-free** — it signs the whole replay
with ONE hardcoded sandbox placeholder key (`sandbox_signer()`) and grants blanket module-upgrade
admin, by design, because *"the real signature on the real send... is what judges authority"* and
this tool only proves composition. **And its sandbox tables come up EMPTY** (built from source,
not live state), so it can judge whether DEPLOYS compose but explicitly marks an ordinary
function-call transaction `round-unknown` rather than really executing it. Reusing this engine
AS-IS for the wizard's pool-issuance + Farm Registration chain would therefore NOT give "a
complete and utter simulation... using the keys" — it is the wrong tool for that specific ask,
not merely an unplugged one. **What DOES already do real signed verification against real live
state** is the mechanism `simulateIssueQueue.ts`/`simulateCombinedQueue` already use (§3o/§3p) —
extending it to also thread Farm Registration's own ids (pool-id, score-id) the same way the
pool's own `sp`/`lp` are already threaded is the right next step, scoped but not yet built; it
needs its own round given the size (two previously-separate ID-threading domains to merge).

**Verified:** `farmRegistrationResult.test.ts` grew 3 tests pinning `parseOfferResult`'s two real
sentences plus its null-on-mismatch discipline. `FarmRegistrationFlow.render.test.tsx` grew to 16
(one new same-owner-auto-admit test using the real sentence; the existing full-chain happy path's
generic "irrelevant for this step" payload still passes unchanged, since a non-matching sentence
falls back to the original wording). `IssuePoolWizard.render.test.tsx` grew to 36 (the new
farm-mounting-proof test). `tsc`/`eslint`/`knip` (zero new entries)/targeted `vitest` all clean.
Bumped to **2.125.0**.

## 3s. Fixed every pool-scoped cost preview (real pool id, not the placeholder), and Farm Registration's own steps now appear in the Preview panel too (2026-12-09, same day)

Owner, live-testing §3r's round, with a screenshot: *"it appeared, (step 8 accept the farm
registration) but the LP Farm registration trasnasctions arent in the simulation list, it still
stops at activating sleeping LP"* — and the screenshot showed "cost preview unavailable (live read
failed)" on EVERY step from "Set special fee targets" through "Activate Sleeping LP" (only the
first one or two steps had ever resolved).

**Bug 1 — every pool-scoped cost read was failing, confirmed by reading `15_SWP.pact` directly.**
All five pool-scoped `INFO_` readers (`UpdateSpecialFeeTargets`/`ToggleAddLiquidity`/
`ToggleSwapCapability`/`EnableFrozenLP`/`EnableSleepingLP`) bottom out in a BARE
`(read SWP|Pairs swpair ...)` — no `with-default-read` fallback anywhere in that chain — so the
DISPLAY placeholder (`"<the pool this flow issues>"`, correct and unchanged for the literal code
shown) throws "row not found" the instant it is also used for the LIVE READ. There is no tolerant
sentinel; the only way to get a real number is to point the read at an ACTUALLY EXISTING pool.
Fixed: `queueStepCost` now accepts an optional `realSwpairForCost` — the account's own first OWNED
pool (`ownedPoolsCode`, already read by the wizard's Fees step for an unrelated feature) — used
ONLY for the cost call's `swpair` argument. These `INFO_` prices are priced by the OPERATION (the
fee band, the argument shape), not by which specific pool is named, so a real but unrelated owned
pool is an honest stand-in; without one, the step now says so plainly ("no existing pool owned yet
to read this cost against") instead of attempting a doomed read. The fetch key also had to grow to
include this value — `ownedPools.data` loads asynchronously and can still be `null` the FIRST time
the preview's effect runs; without it in the key, a later-arriving pool id would never trigger a
re-fetch to actually use it.

**Bug 2 (a repeated, explicit ask) — Farm Registration's own steps were not in the preview.** This
one is architecturally real, not a defect: the actual SIGNED Simulate button still cannot combine
the two (Farm Registration's ids genuinely do not exist until the pool itself is issued — this was
already explained on the Review screen in §3p/§3r). But the READ-ONLY preview has no such
constraint. New `src/lib/swp/previewFarmQueueCode.ts` builds the literal Pact code for Farm
Registration's own prospective steps (issue-pool, issue-score, employ-score, offer, optionally
admit), reusing `FarmRegistrationFlow.tsx`'s own specs (`ISSUE_AQP_POOL`/`ISSUE_LIQUIDITY_SCORE`/
`ADD_SCORE_TO_POOL`/`REGISTER_SCORE_ENTITY`/`ADMIT_SCORE_ENTITY`) rather than re-deriving them. ONE
simplification makes this safe to show with CERTAINTY rather than a guess: because the LP token
this chain acts on does not exist until THIS wizard issues it, neither an acquisition pool over it
nor a score employed in it can possibly already exist either — so the full four-step shape (five
with the upfront "accept immediately" ticker, §3r) is ALWAYS the right preview, with none of
`FarmRegistrationFlow`'s own live-state ambiguity (does a pool/score already exist?) to resolve.
No cost figure is attempted for this tail — several of its own fields (pool name, score name,
precision, multipliers) are typed by the user on `FarmRegistrationFlow`'s own LATER screens, so
there is no real value yet to price against; shown plainly as "cost preview not available yet for
Farm Registration's own steps" rather than guessed.

**Verified:** `previewFarmQueueCode.test.ts` (new, 7 tests, against the REAL registry).
`previewQueueCosts.test.ts` grew 2 tests pinning the real-swpair-or-skip behaviour.
`IssuePoolWizard.render.test.tsx` grew to 37 (one new test: the Farm Registration section appears
with 4 steps, grows to 5 when the upfront ticker is also set, neither mixed into the main queue's
own total). `tsc`/`eslint`/`knip` (zero new entries)/targeted `vitest` (123 passing across 7
files) all clean. Bumped to **2.126.0**.

## 4. Still not done (the pool-issuance wizard's own scope, from §1-2)

- **The "complete and utter simulation" covering BOTH the pool-issuance queue AND Farm
  Registration's own chain, with real signed verification against real live state** — scoped in
  §3r, not yet built. Requires threading `pool-id`/`score-id` (from `parsePoolIssueResult`/
  `parseScoreIssueResult`) through a combined payload the same way `simulateIssueQueue.ts` already
  threads `sp`/`lp`, across TWO previously-separate modules (SWP's pool issuance, AQP's farm
  registration) that have never been combined into one simulated transaction before.

- The owned-tokens hint on the Issue step is a read-only LIST, not a picker wired into the
  `pool-tokens` structured-array fields — those remain free-text `token-id` entries inside
  `RegistryOpCFMModal`'s generic `structuredArray` renderer. Retrofitting a constrained
  token-picker sub-field into that renderer is a cross-cutting change to a component every other
  `structuredArray` consumer in the app shares, and was deliberately NOT attempted here.
  **PARTIALLY SUPERSEDED by §3g (2026-12-08):** the WIZARD's own token-SELECTION step now has a
  real dropdown (`TokenPicker`), and the final "issue" `RegistryOpCFMModal` never shows the
  generic free-text renderer for `pool-tokens` at all (it arrives fully `supplied`, built from
  the wizard's own selections). The claim above is still literally true of the GENERIC
  `structuredArray` renderer itself, which is unchanged — the fix is wizard-specific, not a
  retrofit of the shared component.
- The post-issue checklist's three toggles (provisioning/swapping/can-change-owner) are offered
  but captioned as "flips current state" — nothing shows the pool's actual current flag before
  the checkbox is ticked, because this is the first moment the pool exists and there is no prior
  screen to have shown it. Low risk (nothing is pre-checked) but worth knowing before extending
  the pattern elsewhere.
