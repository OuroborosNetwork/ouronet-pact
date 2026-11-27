# OuroMinterStageTwo chained cronoton, and DSP's retirement of its own orchestration

**Date:** 2026-11-27 · **Context:** building the first chained-cronoton-driven daily emission
(OURO Stage Two), following the pattern of the hub's `StoicismRewardFlow` (AncientHoldings
`.cronotons/StoicismRewardFlow.json`). Deadline: fire-ready by 1 December 2026.

## What changed in DSP (`2_CITIZEN/Stage_Z/03_DSP+.pact`)

**Retired** (DispenserV3 → DispenserV4, no cascade — nothing else in the live tree names
`module{DispenserV3}` or `object{DispenserV3...}`):
- `AA_OuroMinterStageTwo` — the one-shot that minted AND distributed all six buckets itself.
- `AA_OuroMinterStageTwo_InjectLeg` / `AA_OuroMinterStageTwo_InjectLegFinalize` — the admin-gated
  wrappers around `AQP-FVT|CC_Inject`/`CC_InjectFinalize`.
- Their capabilities: `DSP|STAGE-TWO-MINTER`, `DSP|STAGE-TWO-INJECT`, `DSP|STAGE-TWO-INJECT-FINALIZE`.

**Why:** these predate chained cronotons, which now drive distribution directly. Keeping DSP
wrapping the injects would mean every inject leg needs `GOV|DSP_ADMIN` authorization threaded
through the cronoton as an extra signer, for no reason — the cronoton can call
`TS02-C3.AQP-FVT|CC_Inject` directly, under the SAME gasless-ownership header it already uses for
everything else (see `StoicismRewardFlow`'s own inject step, which already bypassed the
`aqp-inject` planner for the identical reason: planners emit header-less forms and force a `k:`
executor).

**Kept, and REVISED AGAIN same day — this is now the ENTIRE Stage Two surface in DSP:**
`A_OuroMinterStageTwo_Mint` (renamed from `A_OuroMinterStageTwo_Flat` in the SAME revision that
dropped B/E/F — DispenserV4 was not yet deployed, so this was an in-place edit, not a second
bump). First pass kept the treasury transfer / Auryndex fuel / subsidiary coil INSIDE DSP
("Flat"); **owner ruling moved all three out**: DSP now ONLY reads Max/Current OURO supply,
computes the daily amount `(Max-Current)/10000`, mints it onto the dedicated `S2-BUCKET|SC_NAME`
account, computes the soft split, and **returns**
`[daily custodians treasury snakes companyshares farm autostake subsidiary]` — ALL SEVEN shares,
not five. It does not transfer, fuel, coil or inject anything. The cronoton distributes every
single bucket itself, directly against `TS01-C1.DPTF` / `TS01-C2.ATS` / `TS02-C3.AQP-FVT`. The
math and the mint stay in a public, auditable module; literally everything else is the
cronoton's job now.

Also updated for the 7-way split: `UC_StageTwoEmissionSplit` (`1_SOVEREIGN/STAGE_01/
1_Utilities/08_U_DALOS.pact`) — unchanged interface signature (`[decimal]` either way), body now
returns `[custodians-20 treasury-10 snakes-5 companyshares-5 farm-20 autostake-20 subsidiary-20]`
instead of a single 10% "shareholders" share. snakes = `floor(0.5*unit, ip)`, companyshares =
`unit - snakes` — the two sum to EXACTLY one 10% unit regardless of how the half-unit floors, so
the overall soft-split invariant (A..F sums to `input` with zero dust) is untouched by the new
sub-split. `URHC_StageTwoPlan` (still 5 fvt-ids — it's a staleness preflight, unaffected by who
does the distributing) and `URC_StageTwoResidual` were updated to match the new contract:
the recovery reader no longer derives PARTIAL ratios (the old 40/10/10/40-of-50%-plus-AURYN
shape) because DSP no longer does any partial distribution — it now just re-feeds the
dispenser's CURRENT OURO balance (which, read immediately after the mint and before any
distribution leg, equals `daily` exactly) through the SAME `UC_StageTwoEmissionSplit` formula
the mint used, reproducing the identical 8-number return. Valid only in that pre-distribution
window — see the function's own `@doc`.

## On SnakesTreasury's reward link — CORRECTED 2026-11-27, same day

This section originally read the historical deploy script (`Deploy/3_Assets/12_step12.pact`,
which hardcodes `sub/snakes -> Auryn, shares -> Ouroboros`) as proof that SnakesTreasury had no
OURO reward lane on mainnet, and framed adding one as an outstanding real-chain prerequisite
before the cronoton could fire. **Owner correction: all five vaults are already online and need
nothing further set — the cronoton only injects.** A historical deploy script is evidence of
what ran AT THAT TIME, not of current live state; whatever gap it showed has since been closed
on-chain by other means. Trust the owner's live-state statement over a static deploy-script read
on this point, the same way `_liveinventory.py`'s own docstring warns that `Deploy/` describes
local sources, not necessarily what is live now.

**`TX-BOOT-12c` stays in the REPL fixture regardless** — `REPL/Stage_02/[6.2.9]_AQP-BOOT-FULL.repl`
builds its OWN fresh fixture from scratch via the AQP-BOOT steps, which DO mirror the historical
Step 12 mapping (Snakes→Auryn only), so the fixture needs the extra link added for the test's
OURO inject into SnakesTreasury to succeed in THAT isolated REPL world. That is scaffolding for a
from-scratch test environment, not a statement about mainnet — mainnet needs no such step.

## Measured: the single-tx variant almost certainly busts the gas-station ceiling

`A_OuroMinterStageTwo_Mint` + all 7 direct distribution legs (treasury transfer, 4 OURO injects,
Auryndex fuel, subsidiary coil+inject) measured **~1,104,825 gas** in the boot-fixture (handful
of stakers; real staker counts only push this UP, per the existing `S2-GAS-PER-STALE`
discipline) — statistically the SAME figure as before DSP's internal legs moved out, because it
is the same total work, just invoked from a different caller. `StoicismRewardFlow`'s single-tx
(4 legs, no DSP admin call) fit at ~487k under what the handoff describes as a ~600k gas-station
sponsorship ceiling — nearly half our figure already, with one fewer bucket and no admin-gated
mint call. **The chained path is the expected real path for OuroMinterStageTwo**, not the
single-tx. The single-tx variant is still built (handoff asked for it, and it IS useful as the
only fully-simulate-validatable form — see next section), but plan the actual go-live around the
8-step chain (1 mint + 7 distribution legs).

## Two things no REPL run can prove, carried as open items in the cronoton JSON

`StoaChain/_hub/AncientHoldings/.cronotons/OuroMinterStageTwo.json` (both variants) has two
`REPLACE-WITH-...` signer placeholders:
1. **The `S2-BUCKET` dispenser account's own guard key.** Every leg that moves money through it
   (the mint, the treasury transfer, every inject's executor-ownership proof, the fuel, the
   coil) needs this account's real key as a signer, the same way `StoicismRewardFlow`'s dispenser
   key (`c2ccc05f...`) had to be a signer on every leg touching ITS dispenser. Now needed on ALL
   8 legs, not just the injects, since every bucket moves through this account.
2. **The `GOV|DSP_ADMIN` key** (satisfies `GOV|MD_DSP` or `GOV|SC_DSP`) — ONLY needed on the mint
   leg (single-tx, or chained Step 1), because `DSP|STAGE-TWO-MINT` composes `GOV|DSP_ADMIN`. Not
   needed on any of the 7 distribution legs — they bypass DSP entirely. This key requirement is
   new relative to `StoicismRewardFlow`, which needed no admin governance key at all.

The gasless-patron key (`0ddd486482f1c93b5440b1d8a977094da3b8509a2ac1a2d10ad14a07e4269669`) is
REUSED verbatim from `StoicismRewardFlow`: DSP's `GASLESS-PATRON` constant resolves to
`DALOS::GOV|DALOS|SC_NAME`, the exact same glyph string Stoicism's `gasless` binds to — confirmed
byte-for-byte against `01_DALOS.pact`.

Also unverifiable from source: whether `DSP`, `AQP-FVT` (`TS02-C3`) and `ATSU`/`TS01-C2` are all
on the gas station's "payable modules" allowlist (that list lives hub-side, not in this repo).

## FVT ids used (cross-validated, not hand-typed)

`CustodiansVault-ps_bB-76OYCJ` and `OuroLpFarm-x_P-KU2bWWt9` are independently confirmed against
mainnet in `OuronetInformational/memories/2026-11-26-farm-template-ui-and-the-delegation-vault-gap.md`.
`SnakesTreasury-x_P-KU2bWWt9`, `CompanySharesTreasury-x_P-KU2bWWt9` and
`SubsidiaryTreasury-x_P-KU2bWWt9` share that SAME block-hash suffix — consistent with all four
having been created in the same AQP-BOOT Step 8 transaction (one prev-block-hash for the whole
tx). Still worth a final live-chain byte-check before the first real fire; `UDC_Makeid` ids are
never guessable, only measured.
