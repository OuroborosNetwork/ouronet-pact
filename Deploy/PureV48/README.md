# PureV48 — DSP mints and splits; the OuroMinterStageTwo cronoton distributes

One transaction, two modules: `DSP` (`2_CITIZEN/Stage_Z/03_DSP+.pact`, interface
`DispenserV3 → DispenserV4`) and `U|DALOS` (`1_SOVEREIGN/STAGE_01/1_Utilities/08_U_DALOS.pact`,
body-only — interface `UtilityDalosV2` unchanged).

## Why

The OURO Stage Two daily emission is moving onto a chained cronoton (`OuroMinterStageTwo`, built
the same shape as the hub's `StoicismRewardFlow`). The one-shot / inject-wrapper orchestration
DSP carried for it predates that engine:

- **Retired:** `AA_OuroMinterStageTwo` (admin-gated one-shot, minted AND distributed all six
  buckets itself), `AA_OuroMinterStageTwo_InjectLeg` / `_InjectLegFinalize` (the admin-gated
  inject wrappers), and the three capabilities behind them (`DSP|STAGE-TWO-MINTER`,
  `DSP|STAGE-TWO-INJECT`, `DSP|STAGE-TWO-INJECT-FINALIZE`). Confirmed nothing else calls them —
  only `Deploy/` history and REPL tests did.
- **Kept and cut down:** `A_OuroMinterStageTwo_Flat` → renamed `A_OuroMinterStageTwo_Mint`.
  Owner ruling: DSP does ONLY the mint and the split math now. It reads Max/Current OURO
  supply, computes the daily amount, mints it onto the dedicated Stage Two bucket, computes the
  soft split (seven shares — the old 10% "shareholders" bucket is now two 5% shares, Snakes +
  CompanySharesTreasury), and **returns** all seven. It no longer transfers, fuels, coils or
  injects anything — every one of those is the cronoton's job, called directly against
  `TS01-C1.DPTF` / `TS01-C2.ATS` / `TS02-C3.AQP-FVT` under the gas station's gasless-ownership
  header. Wrapping them in DSP would force the cronoton to carry `GOV|DSP_ADMIN` as a signer on
  every leg instead of only the mint.
- **`U|DALOS::UC_StageTwoEmissionSplit`** — same interface signature (`[decimal]` either way),
  new body: 7 shares instead of 6. `snakes = floor(0.5 * unit, ip)`, `companyshares = unit -
  snakes`, so the pair sums to exactly one 10% unit regardless of how the half-unit floors — the
  overall zero-dust invariant (A..F sums to the minted amount exactly) is untouched.

Full narrative: `OuronetInformational/memories/2026-11-27-ouro-minter-stage-two-cronoton.md`.
The cronoton JSON itself lives in the hub (`StoaChain/_hub/AncientHoldings/.cronotons/
OuroMinterStageTwo.json`), not this repo.

## Cascade — narrow, checked both ways

- `DispenserV3 → V4`: DSP is the sole implementer of `DispenserV3` in the live tree (nothing
  else names `module{DispenserV3}` or `object{DispenserV3...}`), so there is no further
  first-order or transitive interface cascade.
- `_dotpin.py --upgrade DSP` and `--upgrade "U|DALOS"` both report no dot-caller — no
  second-order dot-pin redeploy forced either.

## MODULE-ONLY, by force — read this before touching `01_deploy.pact`

`U|DALOS` ships **without** its two interfaces (`UtilityDalosGlyphsV3`, `UtilityDalosV2`).
They are already live and this round does not change either signature — only
`UC_StageTwoEmissionSplit`'s body changed, and a body change does not require touching the
interface that merely declares `UC_StageTwoEmissionSplit:[decimal] (...)`. Re-sending either
interface would hit `Interface cannot be upgraded: ouronet-ns.<name>` and abort this transaction
outright (DSP is bundled in the same tx — one failure kills both). The generator's `extra`
injection path does **not** auto-strip already-live interfaces the way the normal
interface-cascade path does, so this was stripped BY HAND after generation — see
`HOW-DEPLOY-ROUNDS-WORK.md` checklist item 3. `DispenserV4` ships WITH its interface: it is the
one actually bumped this round.

Both modules' tables already exist (DSP: `P|T`, `P|MT`; `U|DALOS` owns no tables) — upgrade
mode, `create-table` stripped/commented per the existing convention.

## What was NOT verified, and why — read this before sending anything

This round was built and checked from a sandbox with **no network path to StoaChain**
(`_liveinventory.py`'s own docstring: *"there is no network from the build environment"*). Per
`HOW-DEPLOY-ROUNDS-WORK.md`'s mandatory checklist, these could not be run here:

1. **Poll `DispenserV1`..`V8` live via `describe-module`.** What was actually checked: the
   cached `Deploy/LIVE-MODULES.json` (confirmed against mainnet **2026-11-27**, the same day
   PureV47 sealed) records live `DSP` as implementing `ouronet-ns.DispenserV3` — consistent with
   this round targeting `V4`, but a cached read is not a poll. **Poll before sending.**
2. **Whole-round replay against LIVE source** (`_livesandbox.py --round Deploy/PureV48`) —
   not run. The per-file shape diff (`_livemodules.py --diff`) WAS run and is clean beyond the
   expected DSP shape change (see memory doc for the full diff, which also surfaces pre-existing,
   unrelated drift in BLOODSHED-*/NOSFERATU/AQP-FVT/TS02-C3 that this round does not touch and
   does not fix).
3. **`_registrylive.py --record` / `--seal` / the post-deploy four-artefact sequence** —
   obviously not run; nothing has shipped yet.

## What WAS verified

- `python3 REPL/tools/_livemodules.py --diff` — DSP shape-differs exactly as expected (old
  one-shot/wrapper functions and capabilities vs. the new `A_OuroMinterStageTwo_Mint` /
  `DSP|STAGE-TWO-MINT`); `U|DALOS` shows no shape diff, as expected for a body-only change.
- `python3 REPL/tools/_dotpin.py --upgrade DSP` / `--upgrade "U|DALOS"` — clean, no dot-callers.
- `REPL/Stage_02/[6.2.9]_AQP-BOOT-FULL.repl` rewritten for the new shape and green under
  `pact AQP-comprehensive.repl`; `pact Z.repl` green.
- `python3 REPL/tools/_deploybundle.py --round 2026-11-v43-dsp-mint-only-stage-two --check` —
  clean against the round definition (before the hand-stripped interface edit, which is a pure
  removal and does not change the modules/tables/interfaces actually deployed by this
  transaction — see MANIFEST-round.md for the generated plan this was built from).
- Balanced-paren / top-level-form sanity check on the final hand-edited `01_deploy.pact` (3 forms:
  `DispenserV4`, `DSP`, `U|DALOS`).
- Ran a full `python3 REPL/tools/_gate.py` in this checkout: it reported red, but on inspection
  that is **pre-existing drift unrelated to this round** — a `Deploy/` staleness condition that
  predated this session (many modified `.pact` files already uncommitted before this work
  started, none touched here) and a handful of suites already labelled `BROKEN` in the gate's
  own tracking (`RT-E`, `RT-K2`, `Kursan/dsa-*`), none of which reference DSP, `U|DALOS`,
  `DispenserV4` or `UtilityDalosV2`. Re-run the gate on a clean tree before trusting its verdict
  either way.

## Round-definition source

`REPL/tools/_deploybundle.py`, `ROUNDS["2026-11-v43-dsp-mint-only-stage-two"]`. Regenerate with:

```bash
python3 REPL/tools/_deploybundle.py --round 2026-11-v43-dsp-mint-only-stage-two --write
```

then re-apply the `U|DALOS` interface-strip above by hand (the generator does not know those two
interfaces are already live and unchanged) before copying the result into this folder.
