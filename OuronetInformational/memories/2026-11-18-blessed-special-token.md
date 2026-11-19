<!-- purpose: 2026-11-18 — the Blessed `B|` special true-fungible: the owner spec, the two halves of the fee rule, the three pool clauses, and the two interfaces the cascade tool was structurally unable to see. -->

# 2026-11-18 — the Blessed `B|` special true-fungible

## The owner spec, as given

> *"add the Blessed Special token functionality to the VST module … 1) cannot create LPs or
> autostake pools 2) flat 25% transfer fee collected same target as Ignis gas 3) only purpose is
> vaults, vault moves exempt. In rest created similarly to the frozen variant … new field
> `blessing-link` + repair transaction … allow implicitly in acquisition pool. its prefix is `B|`."*

> *"We create the blessing type directly as if it existed from the very begining, no matter how
> many modules and interfaces we have to bump."*

> *"The fee for the bless variant must be innate and unchangeable … set at link definition and is
> later unchangeable for the blessed type."*

> *"blessed variant must not be transfer restricted, it's freely transferable, but it has this 25
> percent tax."*

## The two halves of one rule

**The fee is innate.** `DPTF::XB_IssueFree` branches on the `B|` prefix and writes `fee-toggle` /
`fee-promile` / `fee-target` / `fee-lock` **in the insert itself**. There is no moment at which a
Blessed token exists without its fee, and therefore no window in which it could be configured
differently. `UEV_FeeIsMutable` is composed into **all four** fee capabilities (`SET_FEE`,
`SET_FEE-TARGET`, `TOGGLE_FEE`, `X_TG_FEE-LOCK`) — missing any one leaves a way round the other
three.

**`fee-lock` alone would not have been enough, and this is the durable lesson.** `fee-lock` is a
**price, not a guarantee**: `C_ToggleFeeLock false` reopens it for `UC_FeeUnlockPrice`. Anything
in this tree that reads "locked" should be checked for whether it is locked or merely *expensive*.

**And it can never be made transfer-restricted.** `UEV_TransferRoleIsMutable` refuses to grant a
transfer role on a `B|` token at all. That is not a second feature, it is the other half of the
same one: *a 25% tax on a token nobody may move collects from nobody.*

**The first cut got this exactly wrong.** Built as Frozen's twin, a Blessed token inherited the
transfer role VST grants itself at link creation, so no ordinary holder could move it and the fee
was decorative. The fix is a one-line divergence in `XI_CreateSpecialTrueFungibleLink`: fr-tag 3
returns `EOC` where tags 1 and 2 toggle the role.

## The owner correction that reversed a change of mine

I added `UEV_SpecialTransferRoleFloor` to stop a **Frozen** token's last transfer role being
lifted, reasoning that an un-restricted Frozen token defeats the point of freezing.

> *"No, if there is a function specially created to lift the role, then that must be permitted.
> My bad."*

Reverted. `VST|C_ToggleTransferRoleFrozenDPTF` exists in order to lift it; a guard that refuses
what a dedicated entrypoint exists to do is a guard against the design. `URC_ActiveTransferRoles`
(the BAR-aware counter the floor needed) was **kept** — it is useful and harmless — and
`modules/VST.repl <<VST-B6>>` was rewritten as a **pin on the deliberate behaviour**, so the next
person to have my idea finds a failing test that says why.

## The three pool clauses — two refusals and one admission

| | where | shape |
|---|---|---|
| **ATS refuses** | `08_ATS.pact` | one more entry in a list that already existed: `["F\|" "R\|" "B\|" "S\|" "W\|" "P\|"]` |
| **SWP refuses** | `16_SWPI.pact` `UEV_Issue` | **genuinely new logic** — a full read of the SWP family found no prefix or eligibility filtering anywhere |
| **AQP admits** | `03_AQP.pact` `URC_StakeTrueFungibleDptfMatchesPool` | by the **stored link**, never by prefix surgery |

**The SWP guard maps over EVERY leg.** A pool is issued from a list, and a rule that inspects one
member is a rule the second member walks around. Both leg positions are asserted.

**The AQP admission consults `UR_Blessing asset-id`, not `(drop 2 dptf-id)`.** A `B|` token is
separately minted via `XIv_Issue` → `UDC_Makeid`, which appends its OWN block-hash suffix. This is
the same correction the 2026-10-11 frozen-LP defect forced on the same function, and the test
(`modules/AQP-LP.repl <<AQPLP-G5>>`) mints the counterpart **in a different block** so a
prefix-strip implementation cannot pass it by accident.

## The vault exemption is INHERITED, and that is why it needed a test

Nothing was written to make vault moves exempt. `DPTF::UR_AccountRoleFeeExemption` folds in
`DALOS::UR_AutonomicRoles`, which lists the eight sovereign Smart Ouronet Accounts — **AQP and VST
among them** — so a stake into a vault and an unstake out of one are untaxed by virtue of **who
holds custody**.

An inherited property disappears without anyone editing the feature that depends on it: drop
`GOV|AQP|SC_NAME` from that list and no Blessed assertion elsewhere changes while every vault stake
silently starts paying 25%. `<<VST-B8>>` pins it at the classifier
(`TFT::URC_IzSimpleTransfer`), both directions, with an ordinary user-to-user move as the contrast.

## Where a test can and cannot live

`modules/VST.repl` loads Stage 00 → Stage 01 and **stops**. `AcquisitionPoolsV4` is not on its
chain, so the AQP admission — one of the four spec clauses — is **not testable there at all**. The
block title claimed it anyway (*"…and the AQP matcher admits it"*) while asserting nothing of the
sort.

**An overclaim in a test name is worse than a missing test**, because a reader counting coverage by
titles scores the gap as covered. The assertion now lives in `modules/AQP-LP.repl` — the only
harness carrying both an AQP pool and the VST link machinery — and VST-B5's title says which two of
the three it proves and names where the third is.

## Two interfaces the cascade tool was structurally unable to see

`_ifacecascade.py` walked from a hardcoded `SEED_38` (the 2026-10-12 sweep's wave) whose members it
treats as **already handled** — never candidates. Two of this cascade's targets were in it:

| | caught by | what it would have shipped |
|---|---|---|
| `InfoOneV3` → `V4` | `_deploybundle.py`'s md5 vs the `LIVE_INTERFACES` pin | a pin means *"unchanged, so strip and skip"* — a **changed** interface stripped, every module deployed against a contract the chain lacks |
| `SwapperMtxV5` → `V6` | `_liveinterfaces.py --check` vs the assembled round | same, via `UR_PoolState:object{SwapperLiquidityV3.PoolState}` rewritten to V4 |

**Two different tools caught the two instances and neither was the cascade tool.** The seed is now
**derived** — *"tree interfaces not yet on chain"* — and the tool **prints which seed it used**,
because a cascade walked from the wrong wave reports `0 drifted`, which is indistinguishable from a
cascade with nothing left to do.

**The general rule this is an instance of:** a hardcoded belief about chain state is a latent bug
that fires the moment the state moves, and fires silently. The chain is cheap to ask.

## The repair, and the second safe idiom for a new column

`blessing-link` is a new field on `DPTF|PropertiesSchema`, which has 20 live rows carrying no such
column. That is the shape that froze chain 0 for ~16h on 2026-11-09.

`UR_Blessing` uses the **empty-projection** idiom — `(read T k ["blessing-link"])` returns `{}` on
a row that predates the field, tested with `(= temp {})`, defaulting to BAR in memory. Measured
directly on mainnet 2026-11-18 rather than inherited from the 2026-08-28 note about a different
column:

```
(= {} (read ouronet-ns.DPTF.DPTF|PropertiesTable "OURO-8Nh-JO8JO4F5" ["blessing-link"]))  -> true
(contains "blessing-link" (read ouronet-ns.DPTF.DPTF|PropertiesTable "OURO-8Nh-JO8JO4F5")) -> false
```

**`_newcolumnsafety.py` was not watching DPTF.** Its `SCHEMA_SOURCES` held the AQP schemas and
`coin` — so the most-read schema in the system could gain a column unobserved by the tool written
to prevent exactly that. DPTF is now in the map (baseline = `describe-module "ouronet-ns.DPTF"`,
since its schemas live in the module body), and the checker now recognises the empty-projection
test alongside `contains`. Negative-tested: sabotage `UR_Blessing` into a bare `at` and the check
fires; restore it and the check is clean.

**The repair ASKS BEFORE IT WRITES, and that is not decoration.** PureV27's repair was idempotent
by writing a constant. This one is idempotent by checking, because by the time anyone re-runs it a
token may have been blessed — `VST|C_CreateBlessedLink` writes a real id into exactly this column —
and a blanket `BAR` sweep would **erase the link while leaving the `B|` token minted, supplied and
orphaned from its parent**. That is V14's `AA_MigrateStreamEligible` failure in a worse form: a
latch can be re-set; a severed link cannot be told from one that never existed.

`modules/VST.repl <<VST-B9>>` **loads and executes the shipped deploy artefact itself, twice**,
rather than a transcribed copy, and asserts a real blessing-link survives. A transcribed migration
is one that drifts invisibly.

## The round

`Deploy/PureV28/` — 60 modules, 39 interfaces, 21 module transactions plus the repair, 6,102,824
gas. 21 of the deploy chain's 81 modules are deliberately left out: they name no bumped interface
**and** are byte-identical to the last shipped checkpoint. `00_AQP-SCHEMAS.pact` in particular must
stay out — it declares the already-live `AcquisitionSchemasV5`, and re-sending a live interface
aborts the whole transaction. `00_DPMF.pact` is excluded separately (archive mode); its surviving
readers still name bumped interfaces, so the scoping *does* select it and only an explicit
`excluded` entry keeps it out.
