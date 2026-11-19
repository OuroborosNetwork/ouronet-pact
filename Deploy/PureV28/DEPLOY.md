# Deploy/PureV28 — DEPLOY CARD

**Everything you send is in THIS folder, in filename order.** Twenty-two transactions, all **chain 0**.

| | |
|---|---|
| what it ships | **the Blessed `B\|` special true-fungible** — a fourth special variant beside Frozen, Reserved and Sleeping |
| transactions | **22** — `01`, then the repair, then `02`–`21` |
| modules | **60** |
| interfaces shipped | **39** — seeded by `DemiourgosPactTrueFungibleV3→V4`, closed to fixpoint |
| round gas | **6,102,824** across twenty-one module transactions; worst single **23%** of a block |
| byte total | 5,586,837 B; largest transaction 340,261 B |
| verified | gate **GREEN** — see "Verification" below |

## What a `B|` token is

A freely transferable wrapper of an ordinary DPTF carrying a **flat 25% transfer fee that is
innate**. `XB_IssueFree` branches on the `B|` prefix and writes `fee-toggle` / `fee-promile` /
`fee-target` / `fee-lock` **in the insert itself**, so there is no moment at which a Blessed token
exists without its fee; `UEV_FeeIsMutable` is composed into all four fee capabilities so there is
no door that changes it afterwards. `fee-lock` alone would not have been enough — it is a **price,
not a guarantee**: `C_ToggleFeeLock false` reopens it for `UC_FeeUnlockPrice`.

The fee lands at `DALOS|SC_NAME`, where IGNIS gas lands.

**And it can never be made transfer-restricted.** `UEV_TransferRoleIsMutable` refuses to grant a
transfer role on a `B|` token at all. That is the other half of the same rule, not a separate
feature: a 25% tax on a token nobody may move collects from nobody. The first cut of this work got
it wrong — built as Frozen's exact twin, a Blessed token inherited the transfer role VST grants
itself at creation, and no ordinary holder could move it, which made the fee decorative.

**Two pool refusals and one admission.** SWP refuses it at pool issuance; ATS refuses it as RT or
RBT; **AQP admits it**, which is the variant's whole purpose. The AQP admission goes through the
**stored link** (`UR_Blessing asset-id`) and never through prefix surgery — a `B|` token is
separately minted with its own block-hash suffix, exactly as the frozen-leg defect taught.

**The vault legs are exempt and nothing was written to make them so.**
`UR_AccountRoleFeeExemption` folds in `DALOS::UR_AutonomicRoles`, which lists the eight sovereign
Smart Ouronet Accounts — AQP and VST among them — so a stake into a vault and an unstake out of one
are untaxed by virtue of **who holds custody**.

## Send order

| tx | modules | bytes | total gas | % of 2.0M |
|---|---|---:|---:|---:|
| 01 | `11_U_VST` · `02_IGNIS` · `05_DPTF` | 263,276 | 249,601 | 12.5% |
| **repair** | `01_deploy_THEN_fixup_blessing-link.pact` | 8,350 | ~70,000 | 3.5% |
| 02 | `06_DPOF` · `07_ELITE` · `08_ATS` | 277,531 | 367,880 | 18.4% |
| 03 | `09_TFT` · `10_ATSU` | 228,192 | 275,785 | 13.8% |
| 04 | `11_VST` · `12_LIQUID` · `13_OUROBOROS` · `15_SWP` | 320,406 | 396,608 | 19.8% |
| 05 | `16_SWPI` · `17_SWPL` | 245,228 | 240,130 | 12.0% |
| 06 | `18_SWPLC` · `19_SWPU` · `20_MTX-SWP` | 281,279 | 336,005 | 16.8% |
| 07 | `21_CODEX` · `22_PYTHIA` · `01_TS01-A` · `02_TS01-C1` | 259,956 | 273,967 | 13.7% |
| 08 | `03_TS01-C2` · `04_TS01-C3` · `06_TS01-C4` · `05_TS01-P` · `01_INFO-ZERO` | 212,109 | 245,069 | 12.3% |
| 09 | `02_INFO-ONE+` · `01_AOZ+` | 267,171 | 465,857 | 23.3% |
| 10 | `02_DPDC` · `03_DPDC-C` · `04_DPDC-I` · `06_DPDC-MNG` · `09_DPDC-F` · `10_DPDC-N` | 299,045 | 419,207 | 21.0% |
| 11 | `11_EQUITY+` · `00_Demipad` · `01_ANK` | 302,883 | 322,738 | 16.1% |
| 12 | `02_SCORE` | 330,408 | 269,902 | 13.5% |
| 13 | `03_AQP` | 272,924 | 242,927 | 12.1% |
| 14 | `04_RPS` | 340,261 | 328,763 | 16.4% |
| 15 | `04b_RPSC` | 50,308 | 130,214 | 6.5% |
| 16 | `05_FVT` | 332,992 | 309,626 | 15.5% |
| 17 | `06_VCT` · `07_MTX-AQP` · `08_DSA` | 293,941 | 419,312 | 21.0% |
| 18 | `08b_EVCT` · `01_TS02-C1` · `02_TS02-C2` | 216,190 | 280,088 | 14.0% |
| 19 | `04_TS02-C3` · `09_AQP-INFO` | 328,691 | 214,916 | 10.7% |
| 20 | `05_TS02-DPAD` · the five launchpad sales · `99_TS02-CPAD` · `01_INFO-TWO` | 296,870 | 250,024 | 12.5% |
| 21 | `04_AQP-BOOT` · `03_DSP+` | 167,176 | 64,205 | 3.2% |

**The repair goes SECOND**, immediately after `01`. It writes a column that does not exist in the
deployed schema until `05_DPTF` lands, and nothing later in the round depends on it. See
"The repair transaction" below for why the window between the two is safe.

## Why 60 modules and not 81

`blessing-link` is a new **field** on `DPTF|PropertiesSchema`, and the owner's instruction was to
build the variant *"directly as if it existed from the very begining, no matter how many modules
and interfaces we have to bump"*. The cascade closed at **39 interfaces across 217 consumer files**.

That is 60 of the deploy chain's 81 modules — and the **21 left out are a deliberate exclusion,
not a rounding error**. The Stage-1 utilities bar `U|VST`, plus `01_DALOS`, `04_BRD`, `14_SWPT`,
four DPDC sub-modules, `00_AQP-SCHEMAS` and `02_KBunnies`, name no bumped interface **and** are
byte-identical to the last shipped checkpoint — verified both ways (`round_modules()` misses them,
`git diff` against the checkpoint is empty for all 21).

Shipping them would redeploy unchanged code, and **`00_AQP-SCHEMAS.pact` would be worse than
wasteful**: it declares the already-live `AcquisitionSchemasV5`, and re-sending a live interface
aborts the whole transaction.

`00_DPMF.pact` is excluded separately and for a different reason — **archive mode** (owner,
2026-09-21). Its surviving readers still name bumped interfaces, so the scoping *does* select it;
an explicit `excluded` entry is what keeps it out. Without that line it landed in transaction 01.

## Two interfaces the cascade tool could not see

Worth reading before the next round, because both would have shipped **silently wrong**.

`_ifacecascade.py` walked from a hardcoded `SEED_38` whose members it treats as already handled,
and **two of this cascade's targets were in it**:

| | how it was caught | what it would have done |
|---|---|---|
| `InfoOneV3` → `V4` | `_deploybundle.py`'s md5 comparison against the `LIVE_INTERFACES` pin | a pin means *"unchanged, so strip and skip"* — the round would have **stripped a changed interface** and shipped every module against a contract the chain lacks |
| `SwapperMtxV5` → `V6` | `_liveinterfaces.py --check` against the assembled round: `SIGNATURES DIFFER` | its own `UR_PoolState` declares `object{SwapperLiquidityV3.PoolState}`, rewritten to V4 by the cascade — same failure, same silence |

Two different tools caught the two instances and **neither was the cascade tool**. Its seed is now
**derived** — *"tree interfaces not yet on chain"* — so it cannot rot, and it prints which seed it
used, because a cascade walked from the wrong wave reports `0 drifted`, which is indistinguishable
from a cascade with nothing to do.

## Ten interfaces pinned, not bumped

`_liveinterfaces.py --check` reported **11 emitted-but-already-live** against the first assembly.
Ten were co-hosted in files the cascade dragged in for a neighbour's sake — `08_ATS.pact` hosts
`AutostakeV4` and `AutostakeComputerV3` beside the ATS module, `15_SWP.pact` hosts `SwapperV5`, and
so on. All ten are `identical: true` in `Deploy/LIVE-INTERFACES.json`, which is a **byte** comparison
against `(at "code" (describe-module …))`, not a signature comparison. That distinction is the whole
safety argument: an interface whose signatures match but whose bytes differ is a judgement call; one
whose bytes are identical is not.

The eleventh was `SwapperMtxV5`, above. **It was bumped, not pinned.**

## No new IGNIS price key

Checked rather than assumed (`HOW-DEPLOY-ROUNDS-WORK.md` checklist item 7). `UC_IgnisComponents`
fails fast on an unknown op-key, so a new priced op would abort its own cost preview until IGNIS
redeployed. `URCi_Bless` and `URCi_CreateSpecialTrueFungibleLink` are **aggregates** over legs that
already have op-keys. `02_IGNIS.pact` ships only because it declares `OuronetInfoV4`.

## The repair transaction

```
every DPTF row whose blessing-link is ABSENT   ->  BAR  ("|")
every row that already has one                 ->  untouched
```

**Strictly, correctness does not need it.** `UR_Blessing` uses the field-list `read` that returns
`{}` on a row predating the column and defaults to BAR in memory — the pattern `UR_Hibernation` has
carried since 2026-08-28. That is what makes the deploy safe; the repair makes the state
**explicit**, so "no Blessed sibling" is a value on the row rather than the absence of one.

**Measured against mainnet 2026-11-18, three dirty reads:** 20 rows in `DPTF|PropertiesTable`;
`blessing-link` absent on all 20; and `(= {} (read … ["blessing-link"]))` returns **`true`** rather
than aborting on a row that predates the field. The third is the one that matters — it is the
predicate both `UR_Blessing` and the repair's own guard stand on, and until this read it was
inherited from a 2026-08-28 note about a *different* column.

**It asks before it writes, and that is not decoration.** PureV27's repair was idempotent by
writing a constant; this one is idempotent by **checking first**. By the time anyone re-runs it a
token may have been blessed — `VST|C_CreateBlessedLink` writes a real id into exactly this column —
and a blanket `BAR` sweep would **erase the link while leaving the `B|` token minted, supplied and
orphaned from its parent**. That is V14's `AA_MigrateStreamEligible` failure in a worse form: a
latch can be re-set, a severed link cannot be told from one that never existed.

**The window between `01` and the repair is empty, not merely short.** In it, DPTF is live with the
new field and no row carries it. The only reader of the column is `UR_Blessing`, which answers BAR
for exactly that state. The only writer is `XI_UpdateBlessing`, reachable solely from
`VST|C_CreateBlessedLink` — and VST does not land until `04`, TS01-C2 until `08`. Nothing that
could observe the difference exists yet.

**Gas, measured in-tree rather than guessed.** `modules/VST.repl <<VST-B9>>` runs the shipped
file over the REPL's 24 rows on the SKIP path (`keys` + a per-row projecting `read` + the
enforces + `acquire-module-admin`) at **83,812 gas**, and `<<VST-B9b>>` measures the WRITE arm the
first mainnet run takes at **32 gas/row**. Over mainnet's 20 rows that is **≈70,000 gas, ~3.5% of
a block** — one transaction, no pager, no cursor.

**If `DPTF|PropertiesTable` ever outgrows one transaction, this file must become a `Cp_`-shaped
fed slice, not a bigger `map`.** At 20 rows it is nowhere near, and the header says so.

**Signing:** the DPTF governance keyset (`GOV|Demiurgoi`).

## ⚠ IGNORE the "MANUAL steps" list in `MANIFEST-round.md`

That section is **generated by globbing `Deploy/2_Init/00_MANUAL_*`** — it is not scoped to this
round, and working down it would RE-RUN three backfills that belong to earlier rounds and are
already applied. Verified against mainnet 2026-11-18, by dirty read:

| backfill | state on chain | belongs to |
|---|---|---|
| `drift-locked` on scores | **15 of 15 rows carry it** | V14-era |
| `stream-eligible` on FVT vaults | **9 of 9 rows carry it** | V14-era |
| `min-inject-amount` on reward lanes | **11 of 11 rows carry it** | V14-era |
| `rotate-s2-governor` | one-shot, done | V13-era |

**Re-running `backfill-stream-eligible` is not merely wasteful, it is destructive.** Pact cannot
ask whether a typed field is absent, so that migration writes its default UNCONDITIONALLY — and
`stream-eligible` is a LATCH. A second run silently **un-latches** every owner who has latched
since. That is the V14 lesson written down in `HOW-DEPLOY-ROUNDS-WORK.md` §6, and it is exactly
why PureV28's own repair asks before it writes instead.

**V28 has exactly ONE out-of-sequence transaction and it is in this folder:**
`01_deploy_THEN_fixup_blessing-link.pact`. Nothing from `Deploy/2_Init/` is part of this round.

## Verification

- `python3 REPL/tools/_gate.py` — **green**.
- `modules/VST.repl` — **293 assertions, 0 failures**, including blocks `VST-B1`…`VST-B9`.
  `VST-B9` **loads and executes `01_deploy_THEN_fixup_blessing-link.pact` itself, twice**, rather
  than a transcribed copy, and asserts a real blessing-link survives both runs. A transcribed
  migration is one that drifts invisibly; executing the shipped artefact cannot.
- `modules/AQP-LP.repl` — **871 assertions, 0 failures**, including `AQPLP-G5`, the Blessed AQP
  admission (the one requirement `modules/VST.repl` structurally cannot test: it stops at Stage 01,
  so `AcquisitionPoolsV4` is not on its chain).
- `python3 REPL/tools/_liveinterfaces.py --check` — *"PureV28 emits 39 interface(s), none already
  on chain"*.
- `python3 REPL/tools/_purev28.py --check` — regenerates the round from the sources and diffs it.

## After the round lands

```bash
python3 REPL/tools/_registry.py --probe          # 1. re-read the chain
python3 REPL/tools/_registrylive.py --record     # 2. re-confirm the snapshot (writes a DATE)
python3 REPL/tools/_liveinterfaces.py --probe    # 3. the 39 become live; the pins stop mattering
python3 REPL/tools/_livemodules.py --probe       # 4. refresh the deployed-source cache
python3 REPL/tools/_liveinterfaces.py --seal     # 5. record that THIS round shipped
python3 REPL/tools/_gate.py                      # 6. confirm
```

**Step 5 exists because steps 3 and 4 turn this round's success into a gate failure.** Once the
39 interfaces are live, `_liveinterfaces.py --check` — which treats the highest-numbered
`PureV*/` as the round about to ship — reports all 39 as `EMITTED BUT LIVE` and stays red until
V29 is cut. It must NOT infer "shipped" from that, because a round whose bumps were FORGOTTEN
looks exactly the same and aborts at transaction 01. `--seal` is the deliberate record, and it
refuses unless the chain confirms both every interface live and every module carrying every name
this round's files declare. Run it after 3 and 4, which are what give it something to read.

Then `@ouronet/talos-registry`: `npm run build && npm test`, bump, publish, raise the dep in
OuronetUI. Until that is published the UI validates against a surface that no longer exists —
**confidently**, which is the dangerous part.
