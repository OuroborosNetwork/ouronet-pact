# The gas station's three sponsorable shapes — read before writing `pactCode`

<!-- purpose: the exact, current, source-verified rules DALOS.GAS_PAYER enforces -- Case 1/2/3 -- superseding the older "always wrap in namespace+ownership+let" belief this project started from. -->

Source: `(defcap GAS_PAYER:bool (user:string limit:integer price:decimal) ...)`,
`1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact` (Ouronet repo), read directly 2026-11-29. This is the
capability the Ouronet DALOS gas station composes before it will pay a transaction's STOA gas fee
— every gasless cronoton leg exists to satisfy this exact capability, and nothing else decides
whether a shape is sponsorable.

## The two prerequisites, before any shape check

1. **Either** the station's own admin guard (`GOV|MD_DALOS`) is satisfied, **or** the
   transaction's own `gas-price * gas-limit` notional stays within `DALOS|GAS-BUDGET` gas units
   priced at the CURRENT live protocol minimum plus a headroom (`UEV_enforce-notional-at-floor`
   — read live from `coin` on every check, so the allowance doesn't decay as the chain's minimum
   gas price rises). A cronoton signed only by ordinary account keys rides the second path.
2. The transaction must be **exec-code with exactly one message**, and the body must be 1, 2, or
   3+ top-level forms — nothing else is structurally possible, and the three cases below are
   exhaustive over that count.

**The failure message is always the same, regardless of which case or which specific check
inside a case failed**: `"Payable Modules / form count not satisfied"`. Every nested
`enforce`/`enforce-one` message inside the outer `enforce-one` is swallowed by Pact's own
semantics (a nested `enforce`'s message never surfaces past an enclosing `enforce-one` that
tries it as one of several branches). **Do not read the error text for a diagnosis — read this
document, or the source, and check your Pact code against Case 1/2/3 directly.**

## Case 1 — exactly ONE top-level form

The form must start with exactly one of these four literal prefixes (checked by `take N` against
the literal string, not by parsing):

| Prefix (exact) | Allows |
|---|---|
| `(coin.C_` | any STOA coin client function |
| `(ouronet-ns.TS` | **any** Talos module (`TS01-C1`, `TS01-C2`, `TS02-C3`, …) |
| `(ouronet-ns.DSP` | any DSP (Dispenser) module function |
| `(ouronet-ns.STOAICO.` | STOAICO module functions |

**No `(namespace ...)` line, no ownership proof, no `let` wrapper — the whole transaction IS the
bare call.** This is the shape every leg of both `StoicismRewardFlowV2` and
`OuroMinterStageTwoV2` uses now: e.g. `(ouronet-ns.DSP.AA_StoicismFullRewardFlow
"StoicismVault-VbI5pmK2CWEf")` or `(ouronet-ns.TS02-C3.AQP-FVT|CC_InjectFinalize <patron>
<executor> <fvt-id> <reward-dptf-id> (read-decimal "amount"))`.

**Read the prefix list as "the destination, not the shape, is what's whitelisted."** A bare call
into `coin`/any Talos module/`DSP`/`STOAICO` is Case 1 regardless of how many arguments it takes
or what it does internally — the gas station does not care what capability the call's own
`defcap` composes; that's ordinary Pact signer authorization, checked separately (see
`CHAINED-STRUCTURE.md`'s signers section). **If what you need is one call to a module whose name
matches one of these four prefixes, Case 1 is correct and Case 3's header is pure overhead you
should delete** — this is exactly the V1→V2 lesson in `WORKED-EXAMPLES.md`.

## Case 2 — exactly TWO top-level forms

Both must start with `(coin.C_` — e.g. `C_CreateAccount` followed by `C_Collect`. Narrow; not
used by any cronoton in this repo yet, but legal.

## Case 3 — THREE OR MORE top-level forms

The only shape that supports an arbitrary multi-call `let` block — use it when a single step
must sequence calls across modules that don't all share one Case-1-whitelisted prefix, or when
one atomic transaction must bind intermediate values (a mint's return feeding five different
destination calls, for example — `OuroMinterStageTwo`'s V1 `singleTxFirst`, before the DSP side
grew a single `AA_...FullFlow` wrapper that collapsed it back to Case 1).

- **Form 0 must be EXACTLY** `(namespace "ouronet-ns")` — the literal string, not a variable.
- **Form 1 must be EXACTLY ONE of:**
  - `(TS01-C1.DPTF|C_Transmute ...)` — the IGNIS donation door. Carries a 25-IGNIS floor (the
    transmute itself is IGNIS-free and the station pays the STOA, so an un-floored donation would
    be a free, repeatable sponsored transaction).
  - `(DALOS.CAP_EnforceAccountOwnership "<exact GOV|DALOS|SC_NAME value>")` — the ownership-proof
    door. **This is checked by exact string match against the gasless-patron account's own
    literal value** (`(format "(DALOS.CAP_EnforceAccountOwnership \"{}\")" [(GOV|DALOS|SC_NAME)])`)
    — it can NEVER be a different account. There is exactly one gasless-patron glyph in the whole
    system; see `KEY-REGISTRY.md` for its value and governing key.
- **Form 2 must START WITH** `(let` — everything after that opening is the sponsored payload, not
  inspected further by the gas station. This is deliberate: the donation/ownership proof in form
  1 is what's priced; form 2 onward is what the price buys.

```pact
(namespace "ouronet-ns")
(DALOS.CAP_EnforceAccountOwnership "Σ.W∇Ц...")
(let
  ( ... )
  (ouronet-ns.DSP.A_OuroMinterStageTwo_Mint)
  (ouronet-ns.TS01-C1.DPTF|C_BulkTransfer ...)
  ... )
```

## Decision rule for a new cronoton step

1. Does the step boil down to ONE call into `coin`/any `TS*` Talos module/`DSP`/`STOAICO`? →
   **Case 1.** Write the bare call. No header.
2. Does the step need to sequence multiple calls, bind a `let`, or call something outside those
   four prefixes, in one atomic transaction? → **Case 3.** Namespace, then the
   donation-or-ownership form verbatim, then the `let`.
3. Is the step exactly two `coin.C_` calls (e.g. create + collect)? → **Case 2.**

For a CHAINED cronoton specifically: prefer giving each leg its own purpose-built DSP/Talos
function (so each step is Case 1) over hand-composing a `let` per step — this is exactly what
`AA_StoicismFullRewardFlow`/`A_StoicismRewardFlowStepOne`/`AA_OuroMinterStageTwoLeg` are: Pact
functions added SPECIFICALLY so a cronoton step can be one bare call. If the on-chain function
doesn't exist yet, that's a sign the module needs one — see `WORKED-EXAMPLES.md`.
