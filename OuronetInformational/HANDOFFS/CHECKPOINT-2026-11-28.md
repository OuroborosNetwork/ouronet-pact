# CHECKPOINT — 2026-11-28, end of session

Written because the week's usage ran out mid-flight, not because the work reached a natural
stop. Resume Sunday. Read this before anything else; it is the only place the open ends are
collected.

## State in one line

**V48 is DEPLOYED. V49 is BUILT, GATE GREEN, and NOT SENT.** Everything in the Ouronet repo is
committed at `8383ca9f`.

---

## 1. Do these first, in this order

### 1.1 Sync the executed assertion figure — COMMITTED KNOWINGLY STALE

`OuronetInformational/ARCHITECTURE/REPL_SUITE_STATS.md` records **executed = 37,802**. The live
green run executed **38,000** (31,114 positive / 6,886 negative, 377s).

It was not synced because `_suite_stats.py --gate` *refuses to generate statistics from a failed
gate run*, so it could not be refreshed until the gate went green — and refreshing it then makes
`Audit/records/REPL-ROUND-REPORT.md` stale in turn, which costs another full gate pass. The tree
is self-consistent and green as committed. The fix is mechanical:

```bash
cd REPL && python3 tools/_suite_stats.py --gate     # ~10 min, runs the gate inside itself
# then sync Audit/records/REPL-ROUND-REPORT.md's 'assertions executed' row to match
python3 REPL/tools/_gate.py                         # confirm
```

**Do not skip this.** A stats file that disagrees with the run is exactly the
"artefact compared to a copy of itself" failure CLAUDE.md warns about.

### 1.2 Send V49, if the owner has not already

```
Deploy/PureV49/01_deploy.pact     101,597 B     DispenserV5 + DSP     ONE transaction
```

No manual table file: V49 changes the ORDER of a list inside a row, not the schema. V48's two
tables are already confirmed on chain.

After sending:
```bash
python3 REPL/tools/_registrylive.py --record
python3 REPL/tools/_liveinterfaces.py --probe      # DispenserV5 becomes live
```

### 1.3 Re-upload both cronoton JSONs

`/home/ancientbox/ClaudeWS/StoaChain/_hub/AncientHoldings/.cronotons/`

| file | what changed |
|---|---|
| `OuroMinterStageTwoV2.json` | step 0 → `(ouronet-ns.DSP.A_OuroMinterStageTwoStepZero)`; `name` → `OuroMinterStageTwo` |
| `StoicismRewardFlowV2.json` | `name` → `StoicismRewardFlow`; description |

The seven leg steps needed **no edit** — they name `ouronet-ns.DSP.EMISSION-LEG|*`, so the 1..7
renumbering reached them through the constants.

**Chain-simulate before registering.** Step 0 must return the new sentence, not `[]`:
> `OuroMinterStageTwo no-op -- the daily emission has not started: block 78xxxx of 800000, …`

If it still returns `[]`, the hub is holding the old JSON.

---

## 2. The one unresolved hazard

**Two files now share each cronoton name.** The owner asked for unversioned names; the V1 files
already had them.

```
OuroMinterStageTwo.json      name 'OuroMinterStageTwo'     8 steps   V1, SUPERSEDED
OuroMinterStageTwoV2.json    name 'OuroMinterStageTwo'    13 steps   CURRENT
StoicismRewardFlow.json      name 'StoicismRewardFlow'     3 steps   V1, SUPERSEDED
StoicismRewardFlowV2.json    name 'StoicismRewardFlow'     3 steps   CURRENT
```

**`OuroMinterStageTwo.json` is the PRE-LEDGER design.** If it ever fired after V49 it would mint
and distribute while recording nothing — the exact failure this whole round exists to close.
Whether the hub keys a cronoton by name is UNVERIFIED. Proposal, awaiting the owner: move both
V1 files into `_superseded/`. Nothing has been moved or deleted.

---

## 3. Genesis is the real deadline

```
block height  784,702  (2026-11-28 ~20:00 UTC)
genesis       800,000
gap           ~15,300 blocks ≈ 5.3 days
```

So the first REAL mint lands around **2026-12-04**. Until then every firing is a no-op and the
chain is a free live rehearsal: signers resolve, the gas station pays, every step returns a
clean sentence. **Nothing before genesis exercises the mint arithmetic, the coil, the seven-leg
write or the healing path** — those are covered by the gate and by `TX-BOOT-S2EMIT` /
`S2HEAL` / `S2NOOP` / `S2LEDGER`, and by nothing you can observe this week.

---

## 4. Carried over, not blocking

- **`DALOS-upgrade-SEND-THIS.pact`**, loose at repo root since 2026-11-26, deliberately NOT
  committed. It is a SPENT hand transaction — the Case-3 ownership door it adds is already live
  and in `01_DALOS.pact`. It should be deleted; left in place rather than removing a file
  nobody asked to remove.
- **OuronetUI 2.100.2** pushed and CI-green on `dev` and `master` (`98fc69ef`). The dev box
  still needs its **Re-deploy**. Contains the virgin-unwrap repair and the client inject
  chooser.
- **Explorer handoff** committed in StoaExplorer (`ee656a6`) but **not delivered** to the
  `stoaexplorer-d8` session.
- **Khronoton** shipped 0.26.0 and 0.27.0 fixing both reported defects (Talos routing, and
  `dirtyReadPlan`'s missing gas limit). The only outstanding ask is the `{"$read": …}`
  planner-param feature in `Khronoton/docs/work/inject-fanout/HANDOFF.md` — an optimisation
  worth ~80k gas per leg, not a blocker.
- **A cronoton JSON validator in the gate.** Three of V48's four defects lived in JSON, which
  the Pact gate cannot see. ~60 lines. Never built.

---

## 5. Where I was wrong this session

Recorded because it bears on how much to trust the rest of this file.

Six retractions on substance: the yield mechanism (citing live V1 as proof when V1 shared the
bug); staleness inferred from a stored total; a SCORE "parity gap" that was a module-name typo;
an inject "defect" from truncating a quote past the word *independent*; "nearly the same work"
for `CC_Inject` vs `CC_InjectFinalize` (measured: 35%); and IGNIS mattering at all under the
gasless patron (collection is skipped entirely — `02_IGNIS.pact:2091`).

**And three separate times I reported a green from a command that could not have reported red:**
`tsc --noEmit | head` (read *head's* exit code), `(npm run validate; echo $?)` (the compound
always exits 0 — it masked 2 real test failures), and `npx tsc --noEmit` at the OuronetUI root,
which compiles an empty program because the root tsconfig is `"files": []` — a mistake the
repo's own `.husky/pre-push` already documents, and I made it the fifth time.

**The rule that follows: when a figure in this file matters, re-derive it from the tool, and
check that the tool could have said no.**
