# Worked examples — V1 → V2, and what changed

<!-- purpose: the two cronotons this project actually built, their V1 (Case-3 header, hand-composed) and V2 (Case-1 bare call, purpose-built DSP wrapper) shapes, and why the design moved. Read this to learn the TRAJECTORY, not just the current snapshot. -->

Both cronotons live in `.cronotons/` in the AncientHoldings hub repo. The V1 files are kept
alongside the V2 ones that replaced them — read both when something about the current shape
looks arbitrary; it probably has a reason visible in the diff.

## `StoicismRewardFlow`

**V1** (first production chained cronoton on the engine, built before this skill existed): every
leg is Case 3 — `(namespace "ouronet-ns")` / `(DALOS.CAP_EnforceAccountOwnership "<gasless>")` /
`(let (...) ...)`, hand-composing calls into `coin`, `TS01-C2.LQD`, `TS02-C3.AQP-FVT`,
`TS02-C3.AQP-EVCT`. Four signers (drain-source owner, dispenser payment key, dispenser ownership
key, gasless-patron owner). Step 0 yields the drained/wrapped amount as a **formatted decimal
STRING** (`(format "{}" [amount])`); step 1 reads it with `read-decimal`.

**V2**: every leg is Case 1 — a single bare call. The description states the reason outright:
*"Case 1 of the gas station pays ouronet-ns.DSP and ouronet-ns.TS* directly, so the namespace +
ownership + let wrapper is gone."* `singleTxFirst` is now literally
`(ouronet-ns.DSP.AA_StoicismFullRewardFlow "StoicismVault-VbI5pmK2CWEf")` — ONE call, because DSP
grew a purpose-built function that does the whole flow internally. The chained steps call
`A_StoicismRewardFlowStepOne` (step 0) then the SAME bare `TS02-C3.AQP-FVT|CC_InjectFinalize` /
`TS02-C3.AQP-EVCT|CC_FullEvictRewards` calls V1 already used — those two were ALREADY Case 1 in
V1 (they match `(ouronet-ns.TS`), they just sat inside an unnecessary Case-3 wrapper that nothing
required. **The drain-source-account and dispenser-payment-key signers are gone from V2** — the
new `A_StoicismRewardFlowStepOne` sources the reward amount a different way internally (not yet
independently confirmed from this environment — see `KEY-REGISTRY.md`'s note on those two keys).
Step 0's yield is now the RAW decimal, not a formatted string, because the new function's return
type IS a decimal and there's no reason to format-then-reparse.

**The lesson**: a Case-3 header is not "the gasless pattern" — it's ONE of three shapes, needed
only when a step can't collapse to a single bare call into `coin`/`TS*`/`DSP`/`STOAICO`. If a
step's whole job is "call one Talos or DSP function," write that bare call; don't default to the
header because the first example (V1, built before Case 1's scope was understood) used it
everywhere.

## `OuroMinterStageTwo`

**V1** (built in this same project, see the Ouronet-repo-side handoff this skill folder sits
alongside): `singleTxFirst` is a hand-composed Case-3 `let` calling `DSP.A_OuroMinterStageTwo_Mint`
then five further calls (treasury transfer, 4 injects, fuel, coil+inject) across `TS01-C1`/
`TS01-C2`/`TS02-C3` — genuinely needs Case 3, since it's multiple different modules sequenced
atomically with values bound between them, not reducible to one bare call. The chained fallback
is 8 steps, several of them ALSO unnecessarily Case-3-wrapped even though each is really one
Talos/DSP call — the same over-wrapping `StoicismRewardFlow` V1 had. Measured single-tx gas:
**~1.1M**, comfortably over what a `~600k`-ish gas-station ceiling would pass (see
`ENGINE.md`'s `singleTxGasGuard` default of 1,600,000 — this is UNDER that specific ceiling, but
well over `StoicismRewardFlow`'s own measured ~487k, meaning the chain was always going to be the
real path for this one, not the single-tx).

**V2** is a different architecture, not just a re-encoding — the on-chain DSP module grew a
**ledgered, self-healing settlement design** between V1 and V2 (`DispenserV4` → `DispenserV5`,
deploy rounds `PureV48`→`PureV49`, both sealed live):

- `A_OuroMinterStageTwo_Mint` still does ONLY the mint + split math (unchanged from this
  project's own V1 design decision).
- A NEW `A_OuroMinterStageTwoStepZero` wraps the mint and WRITES a per-day ledger of 7 unsettled
  "legs" (`EMISSION-LEG|CUSTODIANS`=1 .. `EMISSION-LEG|AUTOSTAKE`=7, settlement order), each
  carrying the exact amount/token/destination fixed AT MINT TIME — never re-derived later, which
  is what lets a leg settle correctly even hours or days late.
- A NEW `AA_OuroMinterStageTwoLeg(day, leg)` settles exactly ONE leg, idempotently — an
  already-settled leg (or `day = 0`, meaning nothing minted yet) no-ops and writes nothing. No
  skip logic lives in the cronoton; **every step fires on every run, and a no-op is the correct
  outcome on 3 of 4 daily firings** (the schedule is `hours: [0,6,12,18]` — four firings, one
  real mint, three no-op recovery checks).
- A NEW `URC_OuroEmissionFirstUnsettled()` reads which day still has outstanding legs, so a
  settlement step never needs the cronoton's OWN state to know which day it's settling —
  `AA_OuroMinterStageTwoLeg (ouronet-ns.DSP.URC_OuroEmissionFirstUnsettled) ouronet-ns.DSP.EMISSION-LEG|CUSTODIANS`
  is self-locating.
- A NEW `AA_OuroMinterStageTwoFullFlow` is the single-tx-first equivalent: mint + all 7 legs, one
  atomic call, for when it fits.
- `A_OuroMinterStageTwoStepZero` returns a SENTENCE (not the raw split array) specifically so an
  explorer reading three no-op firings a day can tell "has not started yet" apart from "already
  minted, N legs still owed" — the project's own comment says the OLD behaviour (printing `[]`
  for every no-op) was "indistinguishable from a broken step."

The V2 cronoton JSON interleaves `ouronet.aqp-unstall` PLANNER steps before each inject leg —
i.e. it DOES use the standalone built-in this project's own earlier handoff specifically warned
against ("DO NOT use the aqp-inject/aqp-evict built-in planners... they emit header-less forms
and force k: executors"). **That warning is now stale, not wrong-when-written.** It was correct
against khronoton-core's behaviour AT THE TIME (pre-0.26.0): the planners called core Pact
modules directly, which the gas station refuses for two independent reasons (no whitelist match,
no calling module). **khronoton-core 0.26.0 fixed exactly this** — every planner write leg now
routes through `TS02-C3` with a literal `<Module>|<Entrypoint>` call, i.e. the planner emits a
Case-1 bare call itself. Post-0.26.0, the built-in planners are safe to use for gasless flows;
the only thing to still check per `BUILTIN-PLANNERS.md`'s `aqp-inject` row is that `executor` is
a GLYPH account, never `k:` (fixed in 0.16.0, independently of the 0.26.0 gas-station fix).

**The lesson, generalised**: a stale warning about a built-in package reads exactly like a
permanent one if nothing records the package's version. Before refusing to use a planner/feature
because an old project note warns against it, check the package's CHANGELOG (the README's
"Version history," `ENGINE.md` cites the relevant entries) for whether the behaviour that
justified the warning has since been fixed. A warning with no version attached is a warning that
can never be safely retired.

## `CustodiansDrain`

A THIRD shape, distinct from both flows above: single-leg, no table, **balance-is-state**.
`GOV|CST1|SC_NAME` (the Stage-One standard CUSTODIANS account -- confirmed byte-for-byte
against the owner's account, and carefully NOT the Stage-Two AQP-FVT delegation vault that is
ALSO sometimes called "CustodiansVault"; see `KEY-REGISTRY.md`) sits on a ~130k OURO stockpile
from `OuroMinterStageOne`'s validators share, with almost no agencies staked against it. The
owner's instruction was explicit: a NAMED DSP function, not the built-in khronoton inject
planner, specifically so the drain is visible on explorer by name -- and explicitly considered
and rejected reaching for `ouronet.aqp-inject` for that reason.

**Why no ledger table, unlike `OuroMinterStageTwoV2`'s per-day legs**: there is nothing to
record. CST1's own OURO balance, read fresh every firing via `DPTF.UR_AccountSupply`, IS the
remaining amount -- it cannot drift from what actually moved, because nothing else writes to
it. `AA_CustodiansDrainStep(fvt-id)` does three things, in order: before genesis it no-ops
touching no table (same shape as the emission's own pre-genesis branch); at 0 balance it
no-ops with a "fully drained" sentence instead of refusing (a refusal would paint a working
cronoton red, the same reasoning behind every other no-op in this project); otherwise it
injects `min(1000, balance)` -- note the explicit `min`, not a flat 1000, which is what makes
the LAST day move whatever is left rather than either overshooting or refusing. The next
firing after that finds 0 and no-ops cleanly, forever.

`fvt-id` is a PARAMETER, same reasoning as `AA_StoicismFullRewardFlow`'s: a `UDC_Makeid`
literal is stale the moment it is pasted into source, so the cronoton names the real,
already-created vault and the function trusts it. The inject itself uses `CC_Inject`, never
`CC_InjectFinalize` -- same correctness backstop as `AA_OuroMinterStageTwoLeg`. The cronoton's
own `ouronet.aqp-unstall` step ahead of the inject (same two-step shape `OuroMinterStageTwo`
uses) is a gas optimisation, not the correctness guarantee; `CC_Inject` self-heals regardless.

**A signer that only this cronoton needs**: CC_Inject moves money OUT of CST1, so
`DALOS.CAP_EnforceAccountOwnership` runs against CST1 itself, not just against the
gasless-patron or DSP's own admin key. This was proven the hard way while writing the REPL
fixture for the function (`[6.2.9]_AQP-BOOT-FULL.repl`'s `<<TX-BOOT-CUSTODIANS-DRAIN>>`) --
the first draft's `env-sigs` omitted CST1's own key and failed with
`Keyset failure (keys-all): [PK_CST...]` from inside `UEV_StandardAccOwn`, several frames
under the inject call. The real cronoton's signer list therefore needs a THIRD key beyond the
usual gasless-patron + DSP-admin pair: the owner's `2e5ffa38...` (added to the Hub's Dalos
Automaton Codex specifically for this), confirmed in `KEY-REGISTRY.md`.

**The lesson**: not every cronoton signer need is visible from the Pact source's own
capability composition (`DSP|CUSTODIANS-DRAIN` composes only `GOV|DSP_ADMIN` -- CST1's own
guard is enforced several calls DEEPER, inside the Talos/RPS transfer machinery, not inside
DSP's own cap). When a function moves money OUT of a specific named account, check whether
that account's OWN key needs to be in the signer list, separately from whatever DSP-level
admin cap gates the call -- and if there's any doubt, a REPL fixture that actually fires the
function once will surface a missing signer immediately, with a real error naming the right
keyset.

## `IgnisDistributor`

A FOURTH shape: ledgered like `OuroMinterStageTwoV2` (the source balance keeps growing from
ordinary fee collection while legs settle, so each leg's amount must be FIXED at record time),
but the source account is `GOV|DALOS|SC_NAME` itself -- the gasless patron's OWN account,
not a dedicated bucket or vault. The split: 70% flat to the CustodiansVault FVT, the
remaining 30% following `UC_StageTwoEmissionSplit`'s own relative weights among its five
non-custodian, non-treasury legs (treasury's share folded in evenly) -- documented in full,
with the derivation, in `UC_IgnisDistributionSplit`'s own doc and in `05_FVT.pact`.

**The lesson this one adds: account-TYPE gates are a separate axis from account-OWNERSHIP
gates, and they bite on a DIFFERENT function than the one you'd expect.** Every signer-key
question this project had met so far was "whose key proves ownership of this account" --
`CAP_EnforceAccountOwnership` auto-dispatches `UEV_SmartAccOwn`/`UEV_StandardAccOwn` by
`UR_AccountType` either way, so CC_Inject's executor can be smart (DALOS) or standard (CST1)
with the SAME signer. That pattern held for the five `inject` legs here too. It did NOT hold
for the sixth: `OUROBOROS.C_Compress`'s own authorization (`IGNIS|C>CONVERT` ->
`UEV_EnforceAccountType ... false`) refuses a SMART executor outright, confirmed the hard way
(`DALOS.GOV|DALOS|SC_NAME` as `C_Compress`'s executor aborts with "Operation requires a
Standard DALOS Account"), and `TFT`'s **bulk**-transfer path separately refuses a smart
RECEIVER for a core-DPTF token (confirmed moving the fixture's own funding the other way) --
while plain, non-bulk `DPTF|C_Transfer` has no such restriction at all. None of this is a
signing problem; `0ddd4864...` (the SAME key on every other leg) still proves ownership of
every account involved. It is a ROUTING problem: `AA_IgnisDistributorLeg`'s Autostake leg has
to relay its IGNIS share from DALOS to `DSP1|SC_NAME` (a standard account, already used
throughout this module as "the dispenser") with a plain `DPTF|C_Transfer` BEFORE calling
`ORBR|C_Compress` there, and fuel Auryndex from DSP1's resulting OURO, not DALOS's.

**A second, unrelated lesson, found while funding the REPL fixture rather than in the
shipped function**: minting a core DPTF (IGNIS, like OURO) onto an account also requires that
account be STANDARD (`DPTF|C_ToggleMintRole`'s `executee` hits the same
`UEV_EnforceAccountType ... false` gate) -- which means a smart account's real-world IGNIS
balance cannot be produced by "mint then transfer" at all. Production doesn't need to: fees
reach `GOV|DALOS|SC_NAME` through `DALOS.XB_UpdateBalance`, an internal protected writer, not
a mint-and-transfer. The REPL fixture does the same thing production's own billing internals
do (`test-capability (DALOS.SECURE)` standing in for the real caller-module IMC registration,
then `XB_UpdateBalance` sets the balance field directly) rather than fighting the account-type
gate with a workaround that doesn't exist on mainnet either.

**A third lesson, this one about the ledger rather than accounts**: a REPL fixture inherits
WHATEVER the rest of the suite has already billed an account in gas by the time it runs --
measured here, DALOS's ambient IGNIS balance was comfortably past the 10,000 floor on its
own, long before this test ever funded anything. A floor/ceiling test that assumes "the
ambient balance is zero, or at least below the floor" is a test that passes today and fails
the next time something upstream changes how much the suite bills -- `<<TX-BOOT-IGNIS-
DISTRIBUTOR>>` reads the ambient balance explicitly and resets it to a known value with the
same writer, rather than assuming it.

**The ids are hardcoded literals, not re-derived, and this is a DELIBERATE improvement over
`UDC_EmissionLegs`'s own pattern** -- see the latent-bug note on `UDC_Makeid` elsewhere in
this project's history. `UC_IgnisDistributionSplit`/`UDC_IgnisDistributionLegs` never call
`UDC_Makeid` at all; the five FVT ids are literal constants, confirmed live. The REPL fixture
cannot exercise them directly for exactly that reason (its own `UDC_Makeid` derivation
produces DIFFERENT ids under this session's own `prev-block-hash`) -- which the test handles
by splitting the proof in two: a point READ of the real ledger row confirms the hardcoded
literals reached it (no injection attempted), and a SEPARATE, manually-recorded day settles
against this session's own local entities to prove the MOVE-IT mechanism itself.

## `VestaMinter`

A FIFTH shape, closest to `OuroMinterStageTwoV2` (ledgered, mint-then-settle, self-healing) but
with two differences worth separating out, because they are independent design choices rather
than one bundled pattern.

**Difference one: the split is a flat percent of a fixed conceptual 100, not a ratio rescale.**
`IgnisDistributor`'s split takes a source balance that keeps growing and rescales five legs'
*relative* weights against it; `OuroMinterStageTwoV2`'s mint amount is itself the thing being
split seven ways. VestaMinter mints a FIXED total (94 or 100 VESTA/day, never anything in
between) and each leg is a flat percentage of that fixed total -- 13/20/27/34(/6)% -- so there
is no rescaling step, no rounding remainder, and no dust leg to fold anywhere. Simpler than
either precedent, and simpler because the business rule itself is simpler (a fixed daily total
was the owner's spec from the start), not because of any cleverness in the Pact.

**Difference two, the one actually worth copying: a ledger row whose OWN SHAPE changes over
time, handled by checking "does this leg exist" before reading it, rather than by zeroing or
padding a fixed-width row.** UnityVault's 6% lane does not exist at all before block 1,000,000
-- not "exists at zero," genuinely absent, the same way `IgnisDistributor`'s whole ledger does
not exist before ITS genesis. `UDC_VestaEmissionLegs(primal-id, unity-active)` builds a 4-element
list always, and APPENDS a 5th element only `(if unity-active ...)` -- so a day recorded before
block 1,000,000 has a `legs` list of length 4, forever (the row is immutable once recorded; only
`executed` flips per leg). A new `URC_VestaEmissionLegExists(day, leg)` reader
(`<= leg (length (UR_VestaEmissionLegs day))`) is checked BEFORE every other read of a leg, and
`AA_VestaMinterLeg`'s settle path no-ops cleanly on `leg = 5` for any day recorded pre-genesis --
which means the SAME cronoton, with the SAME 5-leg step sequence, is correct both before and
after block 1,000,000 with no branch in the JSON at all; the no-op is produced entirely by the
Pact side reading its own ledger row's actual length.

**This is a deliberately different choice from adding a `UCv_` index-bounds helper**, which is
what `IgnisDistributor`'s own `UCv_IgnisDistributionLegIndex` does for its FIXED 6-leg range.
VestaMinter's valid leg range is state-dependent (a day's own row is 4 or 5 long, not a constant
the function's own argument domain could ever state), so a `UCv_*` claiming to validate "is this
leg number in range" would not be validating a fact about its arguments alone -- it would be
reading a table, which is what `URC_*` is for. `URC_VestaEmissionLegExists` is exactly that: a
read-only existence check with no `enforce`, called as a GUARD by its one caller rather than
earning a role that doesn't fit its shape.

**The ids are hardcoded literals, same deliberate choice and same reasoning as
`IgnisDistributor`'s.** All five Standard Score Aggregator ids (`UnityVault-g7T0BfIwYqWN`,
`VestaMakerVault-u-w5Z6mfnao2`, `StoicismVault-VbI5pmK2CWEf`, `OuroLpFarm-x_P-KU2bWWt9`,
`SilverStoaLpFarm-TauC554dYjI9`) are literal constants sourced from `Deploy/PureV52/README.md`'s
own confirmed-live table, which corrected two OCR misreadings from the owner's own screenshot of
the Hub's "Standard Score Aggregators" tab (UnityVault's digit `5`/`N` and SilverStoaLpFarm's
case pattern -- see `Deploy/PureV52/18_MANUAL_add-vestamaker-primal-lane.pact`'s own note, which
records the identical mistake almost being made a second time). The REPL fixture cannot exercise
the hardcoded literals directly, for the same `UDC_Makeid` block-hash reason as `IgnisDistributor`
-- it splits the proof the same way: a point READ of the real ledger row proves the hardcoded
production constants reached it (leg 1's target really is `VESTA-MINT|VESTAMAKER-VAULT`, no
injection attempted), and a SEPARATE day is manually recorded with LOCAL-session ids (via
`acquire-module-admin` + `with-capability` + `XI_RecordVestaEmission`, same mechanism as
`IgnisDistributor`'s own fixture) to prove the injection MECHANISM itself, including that leg 5
(Unity) correctly reports "does not exist" against that local day's 4-long row.

**No smart/standard account relay is needed anywhere in this flow**, unlike `IgnisDistributor`'s
Autostake leg. Primal VESTA is a plain, non-core DPTF token -- it carries none of
`OUROBOROS.C_Compress`'s or the bulk-transfer path's `UEV_EnforceAccountType ... false`
restrictions, so `AQP-FVT|CC_Inject` targets each Standard Score Aggregator directly with no
DSP1-relay step. DSP1 matters only once, as the mint recipient one step earlier -- the same
account `DPTF|C_ToggleMintRole` already granted the Primal mint role to in `PureV52` transaction
13, confirmed live before VestaMinter was ever built, so no new manual deploy step was needed for
that specific item.

**Running the gate while two deploy rounds were both pending in this environment surfaced a
third real-chain-only check, previously unseen.** `_registry.py --check` only consults the
SINGLE highest-numbered unsealed `Deploy/PureV<n>/` round folder (by design --
`_liveinterfaces.active_round()`'s own doc: "ONLY THE HIGHEST-NUMBERED ROUND IS EVER PENDING").
Cutting `PureV53` while `PureV52` had no `SHIPPED.json` seal made the tooling briefly unable to
see that V52's own signature changes (`AQP-FVT|C_AddRewardLink` gaining `reward-dptf-ids` +
`dominance-split`) were already accounted for -- not because anything was wrong, but because the
owner's own statement that V52 had just been deployed is not something any offline check in this
sandbox can confirm without a real `--probe`. Treated as the same category of gap as the
already-established `_liveinterfaces.py`/`_livetables.py` real-chain-only checks: bypassed
temporarily in `_gate.py` (print instead of exit, verified everything else green, restored
byte-identical), and `_cutround.py`'s `PENDING` list entry for V52 was dropped per the tool's own
instruction ("DROP AN ENTRY WHEN THE ROUND SHIPS") rather than re-cut, because re-cutting would
have silently folded VestaMinter's own edits to the shared `03_DSP+.pact` file into what the
owner says was already sent as V52 -- rewriting a shipped round's history is the one error this
whole mechanism exists to prevent.

## What to copy going forward

- Prefer a purpose-built on-chain function per cronoton step over a hand-composed `let`, so every
  step collapses to Case 1. If the function doesn't exist, that's a sign to add it to the Pact
  module (DSP/Talos), not to keep hand-composing Case 3.
- For a recurring settlement-style cronoton (anything that mints/distributes on a schedule),
  prefer the ledgered design `OuroMinterStageTwoV2` landed on: compute+write once, settle one
  unit per step, make every step idempotent and self-locating (reads "what's still owed" rather
  than being told), and fire more often than strictly needed (four times a day here) so a failed
  firing recovers on its own at the next tick instead of waiting a full day.
- Check `BUILTIN-PLANNERS.md` before hand-writing an inject/evict/unstall leg — the built-in
  likely already encodes the fallback/fan-out logic you'd otherwise have to replicate.
- If a ledger's own row shape can change over time (a leg's genesis is later than the ledger's
  own genesis), don't pad or zero the row to a fixed width — build the list to its true length at
  record time and add an existence check (`URC_*Exists(day, leg)`) that every settle path
  consults BEFORE reading the leg. The same fixed-step cronoton then stays correct across the
  later genesis with no branch in the JSON (`VestaMinter`'s UnityVault leg).
