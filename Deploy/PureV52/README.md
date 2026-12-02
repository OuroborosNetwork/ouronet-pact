# PureV52 — the Primal VESTA dominance lane and the forge

**15 transactions. Send 01 → 15 in order.** Ten module deploys, one IMC registration, one `create-table`, two
that issue the tokens and arm the forge, and one schema backfill. Nothing here may be reordered: a module may only
reference modules already deployed, transactions 11–12 name a module and a table that transaction 10
deploys, and 13–14 call into them.

**Everything needed to make this live is in this folder.** There is no separate checklist: the IMC
wiring, the issuance, the six arming steps and the reward lanes are transactions 11–14.

> ### PREREQUISITE — THE VESTA VERTICAL IS NOT ON MAINNET
>
> Measured 2026-12-01 with a live control: **native VESTA does not exist on chain**, and neither
> does `VestaMakerVault`. Both are created by `AQP-BOOT` Steps 15–20, whose *code is deployed*
> and which have **never been run**.
>
> The forge mints native VESTA, so it cannot be armed against a token that does not exist.
> **Boot the vertical before sending transaction 13.** This is pre-existing work, not part of
> this round, and it is owner-gated.

---

## What this round is

A reward lane whose payout is split in two by a per-user **Dominance Point**: the portion of a
staker's base score *below* their threshold collects as **RAW VESTA**, the portion above as
**CONDENSED**. Neither is an end state — both are forge inputs, burned by four new DSP doors
into native, Sleeping, Frozen or Blessed VESTA.

```
DSP mints Primal ──inject──> lane ──collect──> Raw + Condensed ──forge──> VESTA
                                                                         S|VESTA  (asleep)
                                                                         F|VESTA  (frozen)
                                                                         B|VESTA  (blessed)
```

Design, derivation and the full build log: `OuronetInformational/HANDOFFS/HANDOFF-vesta-dominance-lane.md`.

## The transactions

| # | file | modules |
|---|---|---|
| 01 | `01_deploy.pact` | `AcquisitionSchemasV10` (interface) · `AQP-ANK` |
| 02 | `02_deploy.pact` | `AQP-SCORE` |
| 03 | `03_deploy.pact` | `AQP-POOL` · **`AQP-DOM`** (new module, 3 live `create-table`s) |
| 04 | `04_deploy.pact` | `RPS` |
| 05 | `05_deploy.pact` | `AQP-RPSC` — **module-only**, see below |
| 06 | `06_deploy.pact` | `AQP-FVT` |
| 07 | `07_deploy.pact` | `AQP-VCT` · `MTX-AQP` · `AQP-DSA` |
| 08 | `08_deploy.pact` | `AQP-EVCT` · `TS02-C3` |
| 09 | `09_deploy.pact` | `AQP-INFO` · `AQP-BOOT` |
| 10 | `10_deploy.pact` | `DSP` · **`STOAICO`** (for a DELETION only — see below) · `O-UI-FOURTEEN` · `O-UI-FIFTEEN` |
| **11** | `11_MANUAL_register-aqp-dom-imc.pact` | **`AQP-DOM.P\|A_AddIMP(RPS.SECURE)`** — one form. **Without it every dominance inject aborts at `P\|UEV_IMC`.** See below. |
| 12 | `12_MANUAL_create-vesta-forge-table.pact` | `create-table DSP.VestaForge\|Config` |
| 13 | `13_MANUAL_issue-and-arm-vesta-forge.pact` | EXOD issues Primal/Raw/Condensed + the six arming steps + `A_SetVestaTokens` |
| 14 | `14_MANUAL_add-primal-vesta-lanes.pact` | the Primal VESTA dominance lane on **four** FVTs |
| **15** | `15_MANUAL_backfill-dominance-fields.pact` | **backfill the five new fields onto every pre-existing row** — 25 lane rows and 383 user rows, measured. A top-level block, not a module call. Re-send with advancing offsets until both report 0 written. |
| **16** | `16_MANUAL_backfill-preexisting-drift.pact` | **repair four drifts that predate this round**, three of them live breakage: `DALOS|GasManagementTable`, `DEMIPAD|T|Properties`, `DEMIPAD|T|Ledger`, `STOAICO|T|User`. **No module redeploy.** Run any time. |
| **17** | `17_MANUAL_set-unified-mining-index-multipliers.pact` | `UnifiedMiningIndex-yyjX6W3vjtLJ` → `mx-frozen 1.0 · mx-sleeping 1.0 · mx-hibernated 1.0`, so every VESTA variant weighs the same in the index. **After 08. And before anyone stakes a frozen or sleeping position — after that it is refused.** |

**AQP-DOM is in transaction 03, before RPS in 04, and that is a hard constraint** — RPS calls
into it, and a backward call is unbuildable.

19 modules, **2,532,112 gas** of exec measured in the REPL gas model. The seventh-power **size**
charge is on top of that and dominates the large transactions, so here is the whole picture
against StoaChain's 2,000,000 block limit:

| tx | bytes | size charge | exec | total | % of block |
|---|---|---|---|---|---|
| 01 | 211,508 | 21,196 | 172,896 | 194,092 | 10% |
| 02 | 355,810 | 808,162 | 288,984 | 1,097,146 | 55% |
| 03 | 306,305 | 283,172 | 279,959 | 563,131 | 28% |
| **04** | **362,465** | **920,098** | **377,501** | **1,297,599** | **65%** |
| 05 | 60,522 | 3 | 152,430 | 152,433 | 8% |
| 06 | 345,572 | 658,781 | 347,555 | 1,006,336 | 50% |
| 07 | 335,970 | 540,848 | 474,738 | 1,015,586 | 51% |
| 08 | 293,298 | 208,995 | 326,201 | 535,196 | 27% |
| 09 | 294,179 | 213,429 | 0 | 213,429 | 11% |
| 10 | 276,641 | 138,799 | 111,848 | 250,647 | 13% |

**Round total ≈ 6,325,596 gas. Worst single transaction: 65% of a block** (`04`, which is RPS
alone at 362,465 bytes — 13,535 under the planner's 376,000-byte cap and 30,073 under the
392,538-byte point where a transaction stops being deployable by any means).

**THAT 65% WAS 78% UNTIL THE DEAD MIGRATIONS CAME OUT.** `04_RPS.pact` was 375,875 bytes with 125
bytes of headroom; deleting three spent one-shot backfill `defun`s (§7.24, below) took 7,292 source
bytes out of it and **266,423 gas off this one transaction** — because the size charge is
seventh-power, so bytes removed from the biggest file are worth ~100× bytes removed from a small
one. No optimisation attempted on that file came close.

`gas_size(S) ≈ 95,225 × (S_KB/256)^7`. **Do not try to merge these.** Halving a transaction
divides its size charge by 128, so three of these merged would exceed the block limit many times
over; `02`, `04` and `06` are each a single module and cannot be split at all.

## Two new tables, two different repairs — do not swap them

- **`AQP-DOM`'s three** (`DOM|T|Epoch`, `P|T`, `P|MT`) ship **live inside transaction 03**,
  because the module has never been deployed. It is in `_deploybundle.py`'s `NEW_MODULES`.
  Before that entry existed, `Deploy/1_Pure/16_deploy.pact` emitted all three **commented out** —
  the module would have loaded, passed every signature check, and died on the first read of the
  epoch history it exists to own. Caught by `_livetables.py --check`.
- **`DSP.VestaForge|Config`** ships as **transaction 12**, by hand, because it is ONE new table
  on a module whose other seven are live. `NEW_MODULES` is per-*module* and would un-suppress
  all eight, aborting on the first that already exists.

`acquire-module-admin` is in transaction 12 and is **not optional**: in Pact 5 module admin is
not granted implicitly by holding the governance keyset, and omitting the call fails exactly like
signing with the wrong key.

## Transaction 05 is MODULE-ONLY

`AcquisitionRewardCostsV4` is already on chain and **unchanged**, so it is stripped and replaced
by a comment; `(implements AcquisitionRewardCostsV4)` stays. Verified both ways before pinning —
the live interface is 4,449 bytes and byte-identical to the tree block.

AQP-RPSC *did* gain six functions this round, and **none is declared in the interface**. That is
a deliberate module-only exposure, and it is forced rather than chosen: an interface on chain
cannot be changed, so the alternative was a V5 bump with its own cascade for a contract that did
not change. *A module may expose more than its interface declares, and may not expose less.*

## Five new columns on two LIVE schemas — guarded AND backfilled

`FVT|RPS|Global` gains `epoch` / `below-dptf-id` / `above-dptf-id`; `FVT|RPS|User` gains
`last-epoch` / `below-share`. Pre-existing rows carry none of them, because a Pact schema change
does not rewrite stored rows.

**Both layers ship, and they do different jobs.**

- **The guards** (`contains` before every read, enforced by `_newcolumnsafety.py --check`) are
  what make the deploy window safe. A bound or `at`-ed absent *column* aborts, and neither
  `with-default-read` nor `try` covers it — all three idioms measured. Five per-field readers
  were **not** guarded when this round was first assembled; the tool found all five.
- **The backfill** (transaction 15) is what ends the mixed state, per owner canon: *every row
  must carry the shape it would have if created now, no exception.* A table holding two shapes
  is a permanent tax on every future reader and one forgotten guard away from a crash.

Without the guards the backfill could not even run — its own read of an un-migrated row would
fault. Without the backfill the guards would have to be remembered for ever. `min-inject` is the
counter-example that shows why both: it had no guards, so un-migrated lanes were *unusable*
until its pass ran, with no safe window at all.

## §7.24 — five spent migrations deleted, and why STOAICO is in this round

`StoicSyntax-Prefixes.md` §7.24 (owner ruling 2026-11-10, **re-ruled 2026-12-01**):

> *"migrating/backfilling must not be done by writing functions. because these function remain
> there forever filling the module space up, being useless afterwards. Instead migration always is
> done by aquiring module admin, and writing directly at the table level whatever there is that
> needs writing. this is cannon ... because thats a one time fix, and we dont need to waste module
> space for this."*

Pact cannot remove a definition from a deployed module — only a redeploy *without* it can. So a
one-shot backfill written as a `defun` is permanent dead surface on every chain that module lives
on. **Five were found and deleted, 14,811 bytes**, every one of them confirmed spent against the
live chain by `_schemadrift.py --probe` first:

| module | definition | freed | confirmed spent |
|---|---|---:|---|
| `RPS` | `AA_MigrateMinInject`, `AA_MigrateDominanceLane`, `AA_MigrateDominanceUser` | **7,292 B** | 25/25 lane rows carry `min-inject-amount` |
| `AQP-FVT` | `AA_MigrateStreamEligible` | 1,176 B | 14/14 FVT rows carry `stream-eligible` |
| `AQP-SCORE` | `AA_MigrateDriftLocked` | 2,317 B | 31/31 score rows carry `drift-locked` |
| `STOAICO` | `A_MigrateGeneralFields` + `GOV\|MIGRATE-GENERAL-FIELDS` | 4,026 B | the General row carries `distribution-round` |

Two of those five — `AA_MigrateDominanceLane` and `AA_MigrateDominanceUser` — were added **by this
round**, twenty-one days after the ruling, in the module the ruling's own size table is about.
That is why §7.24's enforcement line no longer reads *"by review"*:
**`REPL/tools/_fixupcanon.py --check` is now fatal in the gate**, with a registry of three genuine
exceptions, each carrying its reason, and rot detection on the registry itself.

**`STOAICO` IS IN TRANSACTION 10 FOR THE DELETION AND NOTHING ELSE.** It names no bumped
interface, changes no behaviour and gains no function. A redeploy is the only way Pact offers to
retire 4,026 bytes of dead surface, so it is a deliberate, stated cost rather than a side effect.
If you want to drop it from the round, drop it — the round is correct without it and the dead code
simply stays. Nothing else depends on that transaction.

**`DALOS` and `DEMIPAD` are NOT in this round, and §7.24 is what makes that possible.** Three of
the four drifts transaction 16 repairs are in their tables. Written as module functions those
repairs would have dragged DALOS in — and DALOS declares `OuronetPolicyV2`, `OuronetDalosV3` and
`OuronetConstantsV2`, so the cascade would have reached most of the tree for a one-row fix. A
top-level block needs no new code on chain, so the blast radius is four tables and thirty-seven
rows.

## Transaction 16 — four drifts that have nothing to do with this round

`REPL/tools/_schemadrift.py --probe` reads the LATEST schema from the repo and the ROWS from the
chain, and answers the one question nothing here had ever asked: *do the live rows have the shape
the code now expects?* Run for the first time on 2026-12-01 — **247 tables, 63 modules, 6
drifted.** Two are this round's own (transaction 15). The other four are these, and **three are
live breakage rather than latent risk**, because a *typed* full-row read of a short row does not
degrade, it aborts:

| table | rows short | field(s) | status |
|---|---|---|---|
| `DALOS\|GasManagementTable` | 1 of 1 | `account-creation-stoa` | guarded; latent |
| `DEMIPAD\|T\|Properties` | 1 of 1 | `resident-wstoa`, `resident-sstoa` | **`UR_LaunchpadState` aborts** |
| `DEMIPAD\|T\|Ledger` | 2 of 2 | 5 money fields | **`UR_AssetState` + 5 readers abort** |
| `STOAICO\|T\|User` | 33 of 34 | `last-collected-round` | **`UR_User0` + the straggler scan abort** |

The one STOAICO row that *has* the field was written after the upgrade; the other thirty-three
predate it. That is the shape of the whole problem in one table, and it is also the second half of
a repair whose first half shipped: the General row got `distribution-round` on 2026-10-12 and the
user rows were missed.

Every value written is the birth default a fresh row would carry, justified line by line in the
file's own header. Conditional, so re-sending cannot clobber a real value. Covered by
`REPL/modules/STOAICO.repl` `<<SICO-D1>>`..`<<SICO-D12>>`, which loads the shipped artefact
itself rather than a copy of it, and by `REPL/modules/MIGRATION-CANON.repl` `<<MC-01>>`..
`<<MC-25>>` for the mechanism.

## Transaction 11 — the IMC registration, and why it is easy to miss

`AQP-DOM::XE_WriteEpoch` — the sole writer of the dominance epoch history — opens with
`P|UEV_IMC`, whose imported-policy list **defaults to AQP-DOM's own `SECURE` guard alone**. RPS
holds *RPS's* `SECURE`. So on a fresh AQP-DOM the call is refused.

RPS's `P|A_Define` contains the registration — visible at `04_deploy.pact:479` — but **a `defun`
is not a call.** What calls it is `AQP-BOOT::C_Step0_WireImcAndGovernor`, a one-shot bootstrap
that ran on mainnet long before AQP-DOM existed, when RPS's `P|A_Define` had no DOM line in it.
Nothing re-runs Step 0.

**The REPL hides this**, which is why it had to be found rather than read: the REPL replays Step 0
from scratch every run, so the guard is always there. A from-scratch chain wires it correctly and
an **upgraded** chain does not — and the gate builds from scratch, so it structurally cannot see
the difference. The round would have deployed clean, added the lanes clean, and died on the
**first Primal VESTA inject**.

Pinned by `VESTA-FORGE-ARMING.repl` `<<ARM-16>>`..`<<ARM-20>>`, which removes the guard, shows
`XE_WriteEpoch` is then refused, restores it, and proves re-adding does not duplicate — so
transaction 11 is replay-safe.

## Transactions 13 and 14 — what they do and why they are shaped that way

**The forge is inert until 13 has run**, and `UEV_VestaForgeConfigured` refuses every door with
its own message until it does. The six arming steps are all *inside* transaction 13:

1. **Issue Primal / Raw / Condensed VESTA** (DPTF) **under EXOD (AncientHodler)**, which also
   grants every role below — including the Primal mint role to the standard dispenser account,
   making it the Primal minter and the vault injector. Issued at **native VESTA's own precision
   read from chain** — not a literal 12. `A_SetVestaTokens` enforces that all four agree, because
   `UC_VestaForgeOutput` floors to the output token's decimals: give Raw more than VESTA and
   every forge call truncates silently, conservatively, forever.
2. **`DALOS|C_RotateGovernor DSP2|SC_NAME (create-capability-guard (DSP.DSP|VESTA-FORGE-GOV))`**
   — arms the conduit. Operator-signed, once.
   **Without it every forge door needs the operator's key and no user can forge anything.**

   **The Dispenser mints and burns for the forge, and no new account exists for it.** `DSP2` is
   the Dispenser's own *smart* twin — declared in DSP long before the forge and already
   deployed. The only question is which of its two accounts can do it:

   | | role | authorised by | driven by |
   |---|---|---|---|
   | `DSP1` (standard) | minter of Primal + the **vault injector** | the dispenser **keyset** | the operator |
   | `DSP2` (smart) | the **forge conduit** | a **capability guard** over `DSP\|VESTA-FORGE-GOV` | a user |

   **It is not a permissions problem.** Roles are grantable to DSP1 and step 4 below grants it
   the Primal mint role. Measured by repointing the conduit at DSP1 *with every role granted*:
   the forge still dies at `DALOS.pact:1481 Keyset failure (keys-all): [PK_DSP…]` inside
   `UEV_StandardAccOwn`. Permission to mint and proof of ownership are separate gates —
   `DPTF|C>MINT` runs `CAP_EnforceAccountOwnership` on the credited account *unconditionally,
   before* it consults `UEV_AccountMintState`.

   And DSP1 cannot be fixed by rotating its governor: `UEV_StandardAccOwn` enforces
   `(= account-guard governor)`, so for a standard account the governor **is** the account
   guard — module-authorising DSP1 would mean replacing the keyset on the account that mints the
   daily OURO/KOSON emission and holds its balances.
3. **`DPTF|A_DeployAccount`** for the conduit on Raw, Condensed and native VESTA — a role cannot
   be set on an account with no row.
4. **`DPTF|C_ToggleBurnRole`** conduit on Raw and on Condensed;
   **`DPTF|C_ToggleMintRole`** conduit on native VESTA. Exactly those three: the forge never
   mints its own input and never burns its own output. **This is the step with no in-code
   trace** — the conduit is not autonomic (unlike `AQP|SC_NAME`, which mints and burns innately),
   so a missing grant surfaces inside a *user's* transaction naming a role nobody ever set.
5. **`VST|C_CreateSleepingLink` / `C_CreateFrozenLink` / `C_CreateBlessedLink`** on native VESTA.
   `VST|C>SLEEP` enforces `DPTF::UEV_Sleeping`, so a missing link is not a degraded door — it is
   a door that cannot open.
6. **`DSP.A_SetVestaTokens primal raw condensed native`** — last, because every door dereferences
   that row in its first `let` binding. It enforces that all four ids exist, are distinct, and
   carry the **same decimals**.

### Why 13 is ONE transaction and 14 is a separate one

A DPTF id embeds 12 characters of `prev-block-hash`, which is **block-level**. So
`(UDC_Makeid "PVESTA")` returns the id issued in *this* block and a different string in the next.
Transaction 13 therefore issues and consumes the three ids in one transaction; splitting it would
mean hardcoding ids nobody can know before sending, or re-deriving them in a later block and
getting ids that do not exist.

Transaction 14 is separate **because it reads the ids back out of the forge config** rather than
re-deriving them. `<<ARM-7>>`/`<<ARM-7b>>`/`<<ARM-8>>` in the rehearsal move `prev-block-hash`
and prove both halves: re-derivation yields a different, *non-existent* token, while the stored
id still resolves.

The one value no code can derive is **native VESTA's id**, because it was issued in whatever
block the boot ran in. Transaction 13 takes it from the transaction data:

```json
{ "native-vesta-id": "VESTA-xxxxxxxxxxxx" }
```

A wrong value cannot slip through — `UEV_id` rejects an id that does not exist, and
`A_SetVestaTokens` rejects one whose decimals differ from the rest.

### Transaction 14 covers FOUR FVTs

| FVT | status |
|---|---|
| `UnityVault-g7T0BfIwYqWN` | class 1, **live** |
| `StoicismVault-VbI5pmK2CWEf` | class 1, **live** |
| `OuroLpFarm-x_P-KU2bWWt9` | class 0, **live** |
| `SilverStoaLpFarm-TauC554dYjI9` | class 0, **live** |

**CORRECTED 2026-12-01, and the old text was wrong in the way that is hardest to notice.** This
section used to carry a fifth row — *"`VestaMakerVault-u-wSZ6mfnao2` — **absent**, created by the
unbooted AQP-BOOT Step 16"* — and asserted *"three independent readers agree it is absent … this
is a measurement, not a failed lookup."*

**It was a failed lookup**, against a mistyped id: capital `S` where the real id carries the digit
`5`. Three readers agreeing about a string that does not exist is three readers agreeing about
nothing, and the sentence claiming otherwise is what made it durable. A plain `keys` scan of
`AQP-FVT.FVT|T` returns **14 FVTs**, including **two** live Vesta vaults, both class 1, both owned
by EXOD, each already carrying one reward lane:

| FVT | score entity | existing lane |
|---|---|---|
| `VestaMakerVault-u-w5Z6mfnao2` | `VestaPower-yyjX6W3vjtLJ` | `VST-8Nh-JO8JO4F5` |
| `VestaMinerVault-u-w5Z6mfnao2` | `UnifiedMiningIndex-yyjX6W3vjtLJ` | `WSTOA-8Nh-JO8JO4F5` |

**Whether either should also carry the Primal VESTA dominance lane is an OWNER DECISION**, not an
omission to be quietly repaired — so file 14 is unchanged and still covers four. Its header
carries the exact call to add a fifth. The lesson is the cheaper one: an id is not a measurement,
and `keys` is the only reader that cannot be fooled by a typo.

**The emission must agree with the lanes that exist.** VestaMaker's 13% has nowhere to go until
its lane does — the same shape as Unity's 6% before block 1,000,000, which the design already
handles as a no-op leg that is neither minted nor redistributed. The minter is not part of this
round; when it is built, its legs must be keyed off lanes that exist rather than off the
five-way table.

**Still open, and a human check:** nothing cross-checks DSP's forge config against the lane's
splitees. Configure the lane with Raw = X and the forge with `raw-id` = Y and users accrue,
collect X, and hold a token no door accepts — with every assertion in both suites passing, because
each half is internally consistent. See §30 of the handoff; it closes when the injector lands and
DSP has the FVT ids.

## After it lands — run these, in order

```bash
python3 REPL/tools/_registry.py --probe          # 1. re-read the chain (regeneration)
python3 REPL/tools/_registrylive.py --record     # 2. re-confirm it (the date the gate prints)
python3 REPL/tools/_liveinterfaces.py --probe    # 3. the round's 8 interfaces are now LIVE
python3 REPL/tools/_livemodules.py --probe       # 4. refresh the deployed-source cache
python3 REPL/tools/_livetables.py --probe        # 5. records VestaForge|Config as EXISTING
python3 REPL/tools/_schemadrift.py --probe        # 6. MUST come back 0 drifted -- see below
python3 REPL/tools/_liveinterfaces.py --seal     # 7. record that the round SHIPPED
python3 REPL/tools/_gate.py                      # 8. confirm
```

**Step 6 is the one that proves transactions 15 and 16 landed**, and it is the only check here
that can. `_registry`/`_livemodules` compare CODE; nothing but `_schemadrift` looks at ROWS. The
expected result after this round is **0 drifted of ~247 tables probed**. If `FVT|T|RPS|User` still
reports 383 short, transaction 15 did not run; if it reports e.g. 183, re-send it with the offset
advanced. Note `_schemadrift` carries its own control (`min-inject-amount`, which must read
0-missing) — a run where the control drifts means the tool is wrong, not the chain.

### OuronetUI breaks on TWO reads the moment this lands — flip them WITH the deploy

Six read-only helpers MOVED from `RPS` to `AQP-RPSC` in this round (that is the point of
transaction 05). OuronetUI dot-calls two of them by their OLD module and will start failing with
`Cannot resolve ouronet-ns.RPS.URC_…` as soon as transaction 04 lands:

| file | line | read |
|---|---|---|
| `src/lib/aqp/fvtChain.ts` | 196 | `ouronet-ns.RPS.URC_StreamStatus` |
| `src/constants/fvtOwnerSpecs.tsx` | 910 | `ouronet-ns.RPS.URC_FvtHasAnyMemberLink` |

**Both must become `ouronet-ns.AQP-RPSC.…`, and NOT before the deploy** — today those names only
exist on RPS, so flipping early breaks the live UI instead of the deployed one. This is the one
change in this round that cannot be made safe on either side of the boundary; it has to be timed.

It is already a RED TEST in that repo rather than a note here:
`src/__tests__/module-members-exist.test.ts` fails with *"2 read(s) name a member their module
does not have … lives in AQP-RPSC"*, because it resolves against the repo sources. That failure
is EXPECTED until the deploy and must be green immediately after. Do not silence it.

Then **empty `NEW_MODULES`** of `03b_DOM.pact` in `_deploybundle.py` and **delete the
`DSP.VestaForge|Config` entry** from `_livetables.py`'s `SHIPPING`. Both are correct now and
become wrong in the dangerous direction the moment the round lands: active `create-table`s would
abort every transaction carrying them. `--check` reports the `SHIPPING` entry as STALE by itself;
`NEW_MODULES` has no such self-check, which is why it is named here.

`_registry.py --check` stays red until step 1: `TS02-C3.AQP-FVT|C_AddRewardLink` gained a
parameter, and `Deploy/OURONET-REGISTRY.json` describes the **chain**. Regenerating it before the
deploy is the one genuinely dangerous move — OuronetUI builds its calls from that artefact.

## What was verified before cutting this round

- **Live surface polled.** All seven interface bumps are exactly `highest live + 1`, read from the
  chain via `_livesurface.py`, not counted from the repo.
- **Interface fixpoint closed** — 108 families, no current interface names a superseded version.
- **Dot-pin closure verified mechanically** against `_dotpin.py`'s edge registry: no file outside
  this round dot-calls any module it ships. Checked rather than assumed — a broad round refreshes
  every pin as a side effect, which is what hid the rule before PureV42.
- **The orphan check refused an earlier cut** of this round, naming `AQP-INFO`: it names a bumped
  interface and is in no deploy chain. It is now an anchored `extra`.
- **Both backfills run in the gate against the SHIPPED FILES, not against copies of them.**
  `REPL/modules/AQP-DOMINANCE-E2E.repl` `load`s `15_MANUAL_...` twice over a live
  `DOMINANCE_SPLIT` lane and asserts the epoch and both splitees survive; `REPL/modules/STOAICO.repl`
  does the same with `16_MANUAL_...` across three module admins. The negative halves
  (`<<DE2E-35>>`..`<<DE2E-37>>`, `<<SICO-D8>>`..`<<SICO-D12>>`) strip the signature and assert
  `acquire-module-admin`, `keys` and `update` are each refused — without those, the suite would
  pass identically with the authorisation line deleted from the file.
- **The migration MECHANISM is proven on a row that genuinely predates a field.**
  `REPL/modules/MIGRATION-CANON.repl` deploys a module with the OLD schema, inserts 383 rows,
  redeploys with the NEW one, and drives the canonical form over the result — 24 assertions
  including all four reading idioms, idempotence over a *customised* value, the window arithmetic
  and the module-admin refusals. This repository believed until 2026-12-01 that such a row was
  not constructible in the REPL, which is most of why these passes shipped untested.
- **Containment**: all 40,228 code lines of the ten round files appear in the regenerated
  `Deploy/1_Pure` bundle (plus the two AppReads sources, which `1_Pure` does not carry).
- **Suites**: `Z.repl` 1,177/0 · `modules/AQP.repl` 1,125/0 · vault E2E 429/0 · farm E2E 644/0 ·
  `modules/VESTA-FORGE.repl` 87/0.
- **Transactions 12 and 13 are REHEARSED**, which nothing else in the tree does for a deploy
  file: `REPL/modules/VESTA-FORGE-ARMING.repl` executes both in order, on a booted Vesta
  vertical, across a deliberate block boundary, and then opens a forge door end to end
  (`<<ARM-1>>`..`<<ARM-20>>`, 21 assertions, 0 failures). **It found a real defect**: file 13 was
  drafted with the gasless patron and died on `coin.pact:144` — a STOA-priced call cannot be paid
  from a `c:` capability-guarded account. It would have failed on mainnet at the first token,
  having deployed nothing.

**NOT verified: the full sequence on a chain.** Only a testnet run can do that. Note that a
`/local` dirtyRead does **not** run the blessing check — `preflight=false` returns SUCCESS where
`preflight=true` aborts — so a green simulation is not evidence against a stale dot-pin. And a
failed Pact transaction is charged its full declared gas limit, so `used == limit` carries no
information about the cause: get the error before forming a theory.
