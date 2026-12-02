# PureV54 — the four VESTA forge doors, rewritten to the client shape

**ONE TRANSACTION. One module. No new mechanic, no new token, no new table, and nothing moves
between accounts that did not move before.**

| # | file | bytes | what it deploys |
|---|---|---:|---|
| 01 | `01_deploy.pact` | 209,051 | `DispenserV10` (interface) · `DSP` |

111,848 gas of exec, ~6% of a block. The cascade is DSP alone: no other module names the
Dispenser interface, so V9 → V10 reaches nothing else.

## Why this round exists

Owner ruling, 2026-12-02:

> *"each of the 4 forge functions must have its own evented capability, it should expose how much
> input and how much output is coming out of this execution. all validation functions must sit in
> the capability. it is not stoic syntax to run UEV functions in the C_ functions … all the Talos
> function transfer mint transfer must be in the C_ function … This whole flow of talos functions
> must be visible in the C_ function one after another step by step."*

Three defects, and they are one defect seen three times.

**1. One capability served four doors.** `DSP|C>FORGE-VESTA` told them apart with an
`output-form` **string** — `"native"`, `"sleeping"`, `"frozen"`, `"blessed"`. An indexer had to
parse a string to tell a sleep from a freeze.

**2. Which is why validation had drifted into the bodies.** A capability shared by four callers
can only hold what all four have in common, so the tier-3 floor and the year cap ended up outside
it. All four bodies opened on `(UEV_VestaForgeConfigured)`. `CLAUDE.md` already said that was
wrong — *"Client `defcap`: **all** authorization and validation"* — and nothing checked it.

**3. Three of the five legs hid in a helper.** `XI_VestaForgeBurnAndMint` carried the transfer,
the burn and the mint, so a reader of `C_MintSleepingVesta` saw two calls and had to open another
function to learn what happened between them. Nine saved lines, at the cost of the flow to every
reader.

## What ships

- **Four evented capabilities**, one per door, each carrying **both amounts** —
  `DSP|C>MINT-VESTA`, `DSP|C>MINT-SLEEPING-VESTA` (plus the term), `DSP|C>MINT-FROZEN-VESTA`,
  `DSP|C>MINT-BLESSED-VESTA`.
- **Every validation inside them.** The bodies call no `UEV_` and enforce nothing.
- **`XI_VestaForgeBurnAndMint` deleted.** Each door writes its four Talos legs out, numbered:

```pact
(with-capability (DSP|C>MINT-SLEEPING-VESTA executor raw amount native out years)
    ;;1]The forger hands the Raw VESTA to the Dispenser.
    (ref-TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT raw amount true)
    ;;2]The Dispenser burns it.
    (ref-TS01-C1::DPTF|C_Burn patron VESTA-FORGE|CONDUIT raw amount)
    ;;3]The Dispenser mints the uplifted native VESTA.
    (ref-TS01-C1::DPTF|C_Mint patron VESTA-FORGE|CONDUIT native out false)
    ;;4]And puts ALL of it to sleep for <years>, with the forger as beneficiary.
    (ref-TS01-C2::VST|C_Sleep patron VESTA-FORGE|CONDUIT executor native out
        (* years VESTA-FORGE|SECONDS-PER-YEAR)))
```

## The one new idea, and it is forced rather than chosen

A capability that **announces** an output must receive it as an argument — so the derivation runs
*before* anything has been validated. If that derivation can throw, it is a validation in the body
by another name, and it throws with the **wrong message**: `UCv_SleepingMultiplier`'s generic
*"1..25"* would beat the capability's tier-aware *"takes 1..10 whole years at this account's Elite
tier"*.

So every reader a door calls before `with-capability` is **total**:

| reader | returns instead of refusing |
|---|---|
| `URC_VestaForgeIds` | four empty strings when the forge is unarmed |
| `URC_VestaNativePrecision` | `0` when unarmed |
| `URC_VestaSleepingOutputSafe` | `0.0` outside 1..25 years |
| `URC_VestaFrozenOutputSafe` | `0.0` below Elite tier 3 |

and `UEV_VestaFrozenTier` lifts the tier-3 floor out of the multiplier, so the capability owns
every refusal and gets to phrase it. `UCv_FrozenMultiplier` **keeps** its own enforce — it is
intrinsic to that computation and other callers rely on it; a door simply must not reach it to
find out whether it may open.

## Proof that nothing else changed

`REPL/modules/VESTA-FORGE.repl` runs **87 assertions, 0 failures — the same 87, with the same
figures, before and after the rewrite.** Same balances, same supplies, same
`conduit-ends-flat` invariant, same refusal messages for the year cap and the tier floor,
same 85.33 IGNIS. `REPL/modules/VESTA-FORGE-ARMING.repl`: 678 assertions, 0 failures.

That is the whole safety argument for this round: a shape change that moved no value is one whose
behavioural suite is unchanged, and this one's is unchanged down to the assertion count.

## Enforced from here on

`REPL/tools/_doorshape.py --check`, fatal in the gate. It flags a `UEV_*`/`CAP_*` call in a
`C_`/`CC_` body outside any `with-capability` (exempting `P|UEV_IMC`, which belongs first by
convention).

**It is a RATCHET, not a cliff.** Measured: 818 client entrypoints, **180 validating in the body
across 19 files**, every one predating the ruling. Making the tree fatal would mean either
blocking all work or registering 180 waivers — which is how a repair list becomes a suppression
list, a lesson this repo has already learned twice. So only files in `COMPLIANT` are fatal, the
rest is a stated backlog, and a file can join but never leave. `03_DSP+.pact` is the first entry.

## After it lands

```bash
python3 REPL/tools/_registry.py --probe
python3 REPL/tools/_registrylive.py --record
python3 REPL/tools/_liveinterfaces.py --probe
python3 REPL/tools/_livemodules.py --probe
python3 REPL/tools/_liveinterfaces.py --seal
python3 REPL/tools/_gate.py
```

Then drop `("2026-12-v54-forge-doors", "Deploy/PureV54")` from `_cutround.py`'s `PENDING`.

**No manual step, no backfill, no table.** The forge config row, the roles, the governor rotation
and the five lanes are all already in place from PureV52 and PureV53 — this round only replaces
code.
