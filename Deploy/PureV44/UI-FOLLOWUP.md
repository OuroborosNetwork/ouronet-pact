# PureV44 — the OuronetUI pass, and why it is AFTER the send

The farm-template surface is built, tested and ready on chain. The **UI is not written**, and
this file is why, plus exactly what to write the moment the round lands.

## It is blocked by design, in three independent places

`daimons/OuronetUI` anchors every one of its guards to the **chain**, not to this repo's sources.
That is deliberate — their header comments record the bugs that forced it, and in each one a
name that did not exist on chain rendered as *missing data* rather than as an error. So a UI pass
written before the send does not merely go untested; it **fails the app's own checks**:

| guard | what it asserts | verdict today |
|---|---|---|
| `src/__tests__/fvt-owner-specs.test.ts` | every `OpSpec` is a key in `Deploy/OURONET-REGISTRY.json`, with a matching parameter set, a preview, and `sponsorship.sponsored` | the five new entrypoints are **absent** — the registry is generated FROM THE CHAIN |
| `scripts/check-chain-symbols.py`, `check-module-members.py` (`npm run check:chain`) | every `ouronet-ns.<M>.<fn>` string the app emits resolves on chain, at the right arity | the eleven new `RPS` readers would all report *"no such member"* |
| `src/__tests__/aqp-surface-coverage.test.ts` | wired-vs-unwired coverage per AQP module, read from the same registry | cannot classify an entrypoint it cannot see |

Writing it first would mean committing code that is red in three suites, in a repo with other
agents working concurrently. The ordering is therefore: **send → re-probe → wire.**

## Step 0, after the send — regenerate the registry and republish

```bash
python3 REPL/tools/_registry.py --probe        # ask the chain; adds the 5 entrypoints + 5 previews
python3 REPL/tools/_registrylive.py --record   # date-stamp the snapshot
python3 REPL/tools/_pkgsync.py --check         # will report STALE
cd ../../_libs/ouronet-libs/packages/talos-registry && npm run build && npm test
```

Then bump that package (2.17.0 -> 2.18.0) and update the two README figures the suite asserts
(`surface <hash>`, `N slots` / `N distinct names`) — `tests/readme.test.ts` names them.

## The five entrypoints

| key | params | preview |
|---|---|---|
| `TS02-C3.AQP-FVT\|CC_RecomputeMemberCounts` | `patron, fvt-id` | `INFO_AQP-FVT\|RecomputeMemberCounts` |
| `TS02-C3.AQP-FVT\|CC_LatchFarmTemplate` | `patron, executor, fvt-id` | `INFO_AQP-FVT\|LatchFarmTemplate` |
| `TS02-C3.AQP-FVT\|C_ClearFarmTemplate` | `patron, executor, fvt-id` | `INFO_AQP-FVT\|ClearFarmTemplate` |
| `TS02-C3.AQP-FVT\|C_RegisterScoreEntity` | `patron, executor, fvt-id, score-entity-type, score-entity-id` | `INFO_AQP-FVT\|RegisterScoreEntity` |
| `TS02-C3.AQP-FVT\|C_AdmitScoreEntity` | `patron, executor, fvt-id, score-entity-id` | `INFO_AQP-FVT\|AdmitScoreEntity` |

**`CC_LatchFarmTemplate` takes no score id.** It latches to the farm's one enabled member and
derives the exemplar itself — there is nothing for the user to pick, and offering a picker would
imply a choice that does not exist.

**`CC_RecomputeMemberCounts` takes no `executor`.** It is permissionless and derives both
counters from the membership, so it belongs on the *client* surface (`aqpConsumerSpecs.tsx`),
not in `fvtOwnerSpecs.tsx` with the other four.

## The eleven readers, all on `ouronet-ns.RPS`

```
URC_FvtIzLatched            (fvt-id)                        -> bool
UR_FVT-TPL|Template         (fvt-id)                        -> object{FVT|FarmTemplate}
UR_FVT-TPL|ExemplarId       (fvt-id)                        -> string
URC_FarmTemplateFields      (fvt-id)                        -> object        ;; the comparison key
URC_ScoreEntityTemplateFields (score-entity-type, id)       -> object        ;; the same key, derived
URH_FvtPendingIdsForFvt     (fvt-id)                        -> [string]
UR_FVT-PND|Pending          (fvt-id, score-entity-id)       -> object{FVT|PendingMember}
UR_FVT-PND|Registrant       (fvt-id, score-entity-id)       -> string
URC_FvtPendingExists        (fvt-id, score-entity-id)       -> bool
UR_FVT-MC|Counts            (fvt-id)                        -> object{FVT|MemberCounts}
URC_FvtEnabledMemberCount   (fvt-id)                        -> integer
URC_FvtMemberCountsCoherent (fvt-id)                        -> bool
```

`URC_FarmTemplateFields` and `URC_ScoreEntityTemplateFields` are **the single source of the
rule** — the contract's gate is literally `(= (URC_FarmTemplateFields fvt) (URC_ScoreEntityTemplateFields t id))`.
A client that wants to say *"this score will be refused, and here is the field that differs"*
should diff those two objects and must **not** re-implement the comparison from the template's
individual fields; that is how a mirror drifts.

`URH_FvtPendingIdsForFvt` is a `keys` scan, so it is `/local`-only and belongs behind the same
treatment as `useFvtEvictPlans` (heavy read, counts at a glance, paginated list).

## Where it goes in the app

1. **Read layer** — new `src/lib/aqp/farmTemplate.ts` beside `fvtChain.ts`: the Pact code
   strings, the decoders, and `FarmTemplate` / `PendingMember` / `MemberCounts` types. Then
   `useFarmTemplate` / `useFarmPending` hooks in `useFvtReads.ts`, each
   `usePersistentRead(code, "T6", { parse: envelope })` + `unwrap(...)`.
2. **One derived state, not five booleans.** The panel has to explain itself, and the contract
   has exactly four states. Put the derivation in `farmTemplate.ts` so it is unit-testable
   without a chain:

   | state | condition | what the UI says |
   |---|---|---|
   | `needs-backfill` | `!coherent` | "counters disagree — run Recompute" (and offer it; permissionless) |
   | `open` | `coherent && !latched && enabled === 0` | "the next score admitted becomes the exemplar" |
   | `must-latch` | `coherent && !latched && enabled >= 1` | "latch before admitting a second score" — **the latch button is the only live action** |
   | `latched` | `latched` | show the template; Clear is available only while `enabled === 0` |

   `needs-backfill` is the state that exists on chain **today, for every FVT**, until transaction
   99 runs. It is not an error; it is fail-closed. The copy must not read as a fault.
3. **Members section** (`manager/VaultsMgmt.tsx`, `VaultAdmin`, `SECTIONS` member tab) — the
   latch / clear controls and the state banner. The latch is **one-way until cleared**, and
   Clear is gated on `enabled === 0`, so it wants the `IrreversibleGate` treatment the stream
   latch already has, not a plain button.
4. **Pending queue** — a new sub-section driven by `URH_FvtPendingIdsForFvt`, mirroring
   `EvictSection.tsx`: one `armed` cursor, one `op` cursor, `Admit` per row. Each row should diff
   the two field objects so a non-conforming registration says **which field** disagrees before
   the owner pays for a preview.
5. **Register button** — on the *client* side, not the manager's: this is the pool operator
   offering their own score to somebody else's farm. `client/StandardAggregatorsTab.tsx`'s
   `VaultDetail` scores tab is the place. Note the contract **auto-admits** when the registrant
   is the FVT owner, so the CTA must read differently in that case or the user is told they are
   waiting for themselves.
6. **Retire the tombstone.** `VAULT_OPS`'s *"Admit a member — not wired yet, needs a picker"*
   entry states a blocker PureV44 answers: the picker it asks for is
   `URH_FvtPendingIdsForFvt`, and the five simultaneous conditions it could not express are now
   one object comparison. Rewrite or remove it rather than leaving it beside a working control.
7. **The boost warning belongs at the moment of the decision.** `INFO_AQP-FVT|LatchFarmTemplate`
   carries it: latching on a boosted exemplar closes the farm to every unboosted score, and a
   pool operator cannot issue a boosted one. Surface the preview's warning text in the latch
   confirmation, not in a tooltip somewhere else.

## Housekeeping the app's own rules require

- `src/constants/changelog.ts` — append a bullet to the **existing top** entry; do not create an
  entry, do not bump `APP_VERSION` (`.claude/skills/update-update-log/SKILL.md`).
- `src/constants/functionAnnotation.ts` then `npm run generate:inventory` — mandatory for a new
  write-side button; `inventory-drift-guard.test.ts` and a husky hook enforce it.
- `shared/infomatic.ts` — a new view needs `TIER*` keys or `aqp-infomatic-keys.test.ts` fails.
- `fvtOwnerSpecs.tsx` — append to **both** `ALL_FVT_OWNER_SPECS` and `FVT_OWNER_INVENTORY`, and
  raise the hard counts in `fvt-owner-specs.test.ts` (today 14 specs / 13 entrypoints) **in the
  same edit**, with the reason written beside them the way the existing comments do.
- Finish with `npm run validate && npm run check:chain`.
