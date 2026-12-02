# The chained-cronoton JSON shape

<!-- purpose: the exact raw-JSON document shape a chained cronoton is authored/imported as -- singleTxFirst, steps[], mode, yieldAs/$yield, and the five dials every tx-shaped thing carries. -->

Source: `lib/codex-cronoton/chain-step-model.ts`, `types.ts`, `chain-json.ts`,
`chain-json-projection.ts` (AncientHoldings hub repo), cross-checked against the two live
cronotons in `.cronotons/`. This is what you hand-author on disk before importing into the
packaged `ChainedBuilder` (per the original handoff for this project: build the raw JSON first,
then **Import Raw Cronoton** / paste it into the builder's Raw JSON pane, then **Simulate**).

## Top level

```json
{
  "name": "string",
  "description": "string — explain WHY, not just what; see WORKED-EXAMPLES.md's descriptions for the house style",
  "schedule": { "mode": "daily-at-utc", "config": { "mode": "daily-at-utc", "hours": [0], "minute": 0 } },
  "singleTxFirst": { ...one tx-shaped block... },
  "steps": [ ...step objects... ]
}
```

**The duplicated `mode` inside `schedule.config` is load-bearing** — the engine's
`computeNextFire` switches on `config.mode`; omitting the inner one fails import with a
mode/config mismatch.

`singleTxFirst` is optional but strongly preferred (`ENGINE.md`'s single-tx-first mechanism) —
build it even if you expect the chain to be the real firing path, because it is the ONLY form a
dry-run `simulate` can fully validate (see "Why chained steps show red in simulate" below).

## The five dials every tx-shaped block carries

`singleTxFirst` and every `steps[i]` with `"mode": "single"` carry the SAME five fields — a step
IS a single cronoton, structurally:

```json
{
  "pactCode": "<Pact source — see GAS-STATION-CASES.md for the shape this must be>",
  "config": {
    "chainId": "0",
    "gasPrice": 10000,
    "gasPriceBufferAnu": 0,
    "gasLimit": <int>,
    "autoGasLimit": true,
    "ttl": 600
  },
  "gasPayer": {
    "type": "gas-station",
    "gasStationSignerKey": "<64-hex pubkey — see KEY-REGISTRY.md>"
  },
  "signers": [
    { "publicKey": "<64-hex>", "capabilityMode": "pure", "capabilities": "" }
  ]
}
```

- `config.gasPrice` is **deprecated** (kept for reading old rows) — the executor prices fresh
  from the live network floor + `gasPriceBufferAnu` at build time. Set a plausible placeholder
  (every observed cronoton uses `10000`) and don't worry about it.
- `autoGasLimit: true` calibrates the gas limit from a dirty-read/preflight — set `gasLimit` to a
  generous ceiling (not the exact expected cost) as a cap, not a prediction. Every observed step
  sets a round number comfortably above its expected cost.
- `gasPayer.type` is either `"gas-station"` (the DALOS gas station pays, `gasStationSignerKey`
  names the codex key that authorizes the `GAS_PAYER` capability — see `KEY-REGISTRY.md`) or
  `"codex"` (a specific codex `k:` account pays its own `coin.GAS`, named by `address`). Every
  cronoton built for this project so far uses `"gas-station"`.
- `signers[].capabilityMode` is `"pure"` (unrestricted — the signature satisfies ANY enforce-guard
  check for that key, not scoped to a named capability list) for every signer observed so far.
  `"scoped"` exists (`capabilities` then holds newline-separated capability lines, e.g.
  `(coin.GAS)`) but nothing in this project uses it yet — the committed-signer-list machinery
  auto-adds a `scoped` `coin.GAS` signer only for `gasPayer.type: "codex"`.

## `steps[i]`

```json
{
  "mode": "single" | "planner",
  "yieldAs": "optional-name",

  // mode: "single" — the five dials above, plus:
  "pactCode": "...",
  "config": {...}, "gasPayer": {...}, "signers": [...],

  // mode: "planner" — instead of pactCode/config/gasPayer/signers:
  "plannerName": "ouronet.aqp-unstall",
  "plannerParams": { "fvtId": "...", "patronAccount": "...", "rewardDptfId": "..." },

  // optional on either mode:
  "idempotent": true,
  "payload": { "amount": { "$yield": "amount" } }
}
```

A `"planner"` step's `config`/`gasPayer`/`signers` are still required in practice — every
observed planner step in `OuroMinterStageTwoV2` carries the same three fields a `"single"` step
does (gasLimit/gasPayer/signers), even though the model above shows `plannerName`/`plannerParams`
as the content-carrying fields. The planner supplies the Pact; the gas/signer dials are still the
caller's to set.

## Yields — carrying a value from one step to a later one

Any step can declare `"yieldAs": "<name>"`. For a `"single"` step, the engine captures that
step's CONFIRMED on-chain return value under that name. For a `"planner"` step, the planner
itself may return `{legs, yield}` instead of a bare array (zero code change forced on any
existing planner that doesn't need this). A LATER step references a prior yield by writing
`{"$yield": "<name>"}` **directly into its own stored `payload`**, which the engine resolves
transparently before that step executes — the step's `pactCode` then reads it the ordinary way
(`(read-decimal "amount")`, `(read-string "...")`), with no special syntax inside the Pact code
itself.

```json
{ "mode": "single", "yieldAs": "amount", "pactCode": "(ouronet-ns.DSP.A_StoicismRewardFlowStepOne)", ... },
{ "mode": "single", "payload": { "amount": { "$yield": "amount" } },
  "pactCode": "(ouronet-ns.TS02-C3.AQP-FVT|CC_InjectFinalize ... (read-decimal \"amount\"))", ... }
```

**Known gotcha (observed in V1→V2, see `WORKED-EXAMPLES.md`): a yielded value's TYPE matters.**
V1 yielded a decimal as a FORMATTED STRING (`(format "{}" [amount])`) and the consuming step used
`read-decimal` on it, which worked but added a conversion step for no reason. V2's note is
explicit: *"step 0's yield is now the RAW decimal `A_StoicismRewardFlowStepOne` returns, not a
formatted string; step 1 reads it with `read-decimal`."* — i.e. once the on-chain function's
return type is a real `decimal`, yield it as-is; don't format-then-reparse.

## Why a chained step shows RED in `simulate` even when it's correct

The chain **simulate** signs and dirty-reads each leg against LIVE chain state but never
submits — so a leg's state changes do NOT persist to the next leg within the simulate run; only
YIELD VALUES thread. A step that consumes a PRIOR step's balance change (inject the amount step 1
just minted/drained) will show red — "Cannot Debit … into the negatives" — purely because the
mint/drain wasn't really submitted, so the balance genuinely isn't there in the simulate's own
read. **In a real chained run each step is mined before the next, so it works.** Validate the
LOGIC via the `singleTxFirst` variant (atomic — every balance change is visible within the one
tx, so it goes fully green in simulate) if one exists; expect downstream chained steps to be red
in the dry run regardless, and don't read that as a bug.

## Importing

Author the JSON on disk (byte-exact — glyph accounts and FVT ids are Unicode-sensitive; build
with a small script doing `JSON.parse`→edit→`JSON.stringify` rather than hand-typing, so bytes
round-trip exactly), then in the Hub's packaged `ChainedBuilder`: **Import Raw Cronoton** (top
bar) or the in-builder Raw-JSON "Paste / import" affordance (textarea + `.json` upload, since
0.19.0), then **Simulate**. "Step 0 / single-tx" in the rail is the `singleTxFirst` variant; keep
"try single-tx first" ticked. Green single-tx = ready to create. Editing an existing cronoton
opens the SAME builder pre-loaded (since 0.21.0), with "Save changes" in place of "Create."
