# PureV81 — the Elite-Auryn total CHOKE POINT

**17 transactions. 70 modules, 7,077,574 gas across 16 generated batches, plus one hand-written
backfill. Nothing touches `coin`, so no mocknet tier is owed.**

---

## What it is for, in one sentence

Owner, 2026-12-25:

> *"If an operation modifies the amount of total elite auryn on an account or on multiple
> accounts, it must trigger elite account update and with it the update of scores."*

V80 answered that with a **partition** — guard each generic door, twin it on TS02-C4. V81 answers
it with a **choke point**, after the owner asked the prior question: *"Isn't there a single
choking point that could trigger this? And if there isn't, shouldn't we add one?"*

There is, and there are exactly two. `DPTF::XI_UpdateBalance` (2 callers) and
`DPOF::XI_UpdateAccountSupply` (4 callers), both internal to their own modules, are the **only**
per-account balance writers in the system. So an operation that changes an account's Elite-Auryn
total without passing through one of them would have to do it without writing a balance — which
means it did not change it. **The guards enumerate; the hook encloses.**

---

## SEND ORDER

> **The complete, self-contained list is [`SEND-ORDER.md`](SEND-ORDER.md)** — every transaction
> in order, the post-deploy commands, and the one thing that lives outside this folder with the
> reason it must. This section is the summary; that file is the thing to follow.

| # | file | what |
|---|---|---|
| 01–16 | `NN_deploy.pact` | the 70 modules, in dependency order |
| 17 | `17_MANUAL_backfill-elite-totals.pact` | `elite-total` for 223 accounts |

**17 runs LAST, and that is deliberate.** The field design makes the window benign: a movement
before the backfill computes `0 + delta` and the backfill overwrites with an **absolute**, so
running it last also repairs anything that moved during the round.

### Before sending 17 — nothing. It cannot go stale.

Step 17 is **self-computing**: it contains no literals. It reads the Elite-Auryn class from DPTF's
counterpart registry, enumerates accounts from DALOS's own table, and sums the buckets on chain.

The first cut was 223 hard-coded totals plus the instruction *"regenerate immediately before
sending"* — and that instruction was the weakest part of the round. It is not theoretical: two
readings of the native supply hours apart on 2026-12-26 gave `474464.82` and
`474543.030070345605544020503451`. **78.21 Elite-Auryn moved while the generator was being
written.** A snapshot of a live chain is correct only at the instant it is taken.

**Measured against mainnet, 2026-12-26:** the read half — a `keys` scan over 239 accounts plus
three supply reads each — costs **295,591 gas** and returns
`475143.030070345605544020503451`, which equals the sum of the three live supplies exactly. With
the writes it lands near **0.5M of the 2.00M** block limit. One transaction.

**It is idempotent and a second run performs zero writes**, because it writes only where the
stored value disagrees with the computed one. That is what makes it a REPAIR as well as a seed: if
`_elitedrift.py` ever reports drift, this same file is the fix.

### After the round

```bash
python3 REPL/tools/_elitedrift.py --verify        # stored vs the seven-bucket walk, per account
python3 REPL/tools/_registrylive.py --record      # the surface hash moved
```

`--verify` is the evidence the backfill worked. Its **non-vacuity** run is the evidence the sweep
itself can still fail — a clean result from a predicate that cannot fire is indistinguishable
from a clean chain.

---

## PureV69 — nothing to do, despite what an earlier draft of this file implied

V81 renames `OuronetDalosV4 → V5`, and one file inside the **parked** PureV69 folder
(`mainnet/06_CHAIN0_o-ui-two.pact`) ships a module binding that interface. The rename made that
artefact stale and the gate went red; **it has already been regenerated.** Nothing is owed, and
V81 does not depend on V69 in any way.

The only thing to carry forward is a constraint on a *future* decision: if V69 is ever sent, it
goes after V81, because `OuronetDalosV5` lands in V81's transaction 01 and a module cannot deploy
naming an interface the chain does not have. See [`SEND-ORDER.md`](SEND-ORDER.md).

## ⚠ THE TWELVE LIVE APPREADS — measured, and the measurement is reassuring, but it is YOUR call

Twelve `O-UI-*` AppReads are live and bind one or more of the interfaces this round bumps. They
are in **no deploy chain** (they load from `modules/APPREADS-OuronetUI.repl`) and are registered
as `HELD BACK (owner, 2026-09-24) — read-layer migration in progress personally`, so this round
does **not** carry them.

V78's defect — a modref naming a superseded interface aborting with *"The argument is modref but
the expected type is modref"* — is the reason to look. **Probed on mainnet 2026-12-26:**

| AppRead | binds |
|---|---|
| `O-UI-ONE`, `O-UI-TWELVE` | `OuronetDalosV2` |
| `O-UI-THREE`, `FOUR`, `SEVEN`, `EIGHT`, `NINE`, `TEN` | `OuronetDalosV3` |
| `O-UI-TWO`, `THIRTEEN`, `FOURTEEN`, `FIFTEEN` | `OuronetDalosV4` |

**Live DALOS implements `OuronetDalosV4` and nothing else.** So eight of the twelve ALREADY bind a
version older than what DALOS implements — and they work: `O-UI-THREE.URC_01|EliteAccount`
returned 69 keys and `URH_02|RichList` returned 225 rows on 2026-12-25, during the Elite-page
investigation.

**That is the whole argument.** V81 moves the four V4-binders into exactly the state the six
V3-binders are already in, and that state is observably fine. The likely reconciliation with V78
is that the abort is a **typed-parameter** check (passing a modref to a function expecting
`module{IfaceVm}`), not a **dispatch** check (`(ref-X::fn …)` resolving by name and signature) —
but that distinction has NOT been proven here and should not be relied on as though it had.

**What to do:** nothing is required before sending. After sending, load any page that reads an
AppRead and confirm. If one does abort, the repair is one hand-sent transaction per module, the
same shape as `Deploy/PureV80/12_APPREADS_repair.pact`.

---

## What ships, beyond the hook

- **34 guards + 34 twins** (11 DPOF, 17 VST, 6 ATS). Eleven DPOF doors had **no** orchestrated
  twin before this round — the entire ortofungible half of the Elite class was unguarded, and
  `V|ELITEAURYN` exists on chain.
- **BLESSING joins the total.** `URC_IzIdEA` and `URC_EliteAurynzSupply` each enumerated six of
  DPTF's seven counterparts. Blessing 100 of 1000 read as a total of **900** and the deb fell with
  it — a **wrong** deb, on a permissionless op, with nothing having left the account. It read
  correct only because no blessed Elite counterpart has ever been created.
- **Four copies of one predicate become one**, cached on `DALOS|PropertiesSchema`. ELITE and TFT
  are thin delegates and `_eliterule.py` asserts they do not enumerate.
- **Four live defects behind existing doors:** `ELITE|C_Mint`/`C_Burn` reached no tier update at
  all; `C_Wipe`/`C_WipeSlim` had the resettle before the tier rewrite; `C_UpdateEliteAccountSquared`
  did not exist; `TFT::URC_AreTrueFungiblesEliteAurynz` answered **true for BAR**.
- **`ATS|C>ADD-REWARD-TOKEN` now refuses an Elite-class reward token** — the existing prefix ban
  does not cover the bare Elite id, so one owner-signed `ATS|C_AddSecondary` would have made six
  exempt ATS doors Elite-moving at once.

## Three new fields, no new tables

`elite-total` on `DALOS|AccountSchemaV2` (beside `ouroboros` and `ignis`, which is where the owner
said to put it); `elite-id-set` and `elite-choke-point` on `DALOS|PropertiesSchema`.

**Fields rather than tables, and this averted the round's worst hazard.** `with-default-read`
defaults an absent *row*; on an absent *table* it **aborts** — and the id cache is read inside
every per-account balance write of every token. A new table meant that between DALOS's upgrade and
its `create-table` transaction, **every transfer on chain would fail.** An absent *column* reads as
`{}` and the reader defaults it. Verified in a REPL before it was written that way.

## The dead code this makes, and it is removed in the same round

Owner, 2026-12-26: *"we remove unneeded functions and we fold that in this deploy pipeline."*

Once the choke point owns the tier, **66 call sites and 4 functions were doing it a second time.**

| where | removed |
|---|---|
| `TS02-C4` | 54 tier legs across 38 twins, plus 44 dead `ref-ELITE` / `ea-id` / `ref-DALOS` bindings |
| `TS01-C1` | 10 tier legs on the DPOF/DPTF doors |
| `TFT` | `XI_DynamicUpdateEliteAccount`, `XI_DirectUpdateEliteAccount`, `XI_BulkUpdateElite`, `UC_ContainsEliteAurynz` — plus the dead `elite` parameter on `XI_BulkCredit` and six callers' arguments |

Net **−163 contract lines, −5 `defun`**. The TFT three fired on **every true-fungible transfer in
the system**, so this is a gas saving on the hottest path, not only a tidy-up.

**The evidence they were redundant rather than merely unused:** with all 66 removed,
`modules/ELITE-CHOKEPOINT.repl` produced **byte-identical** figures —
`sender 114907.2904 → 64907.2904 | receiver deb 1.0 → 3.11`.

**Four legs were deliberately kept.** `DALOS|C_UpdateEliteAccount`, `…Squared`,
`ELITE|C_UpdateEliteAccount` and `…Squared` are **repair** doors: they move no balance, so the
choke point never fires for them and their `XE_UpdateElite*` call *is* the operation. Deleting
them would have removed the only way to resync a tier on demand.

**And `URC_AreTrueFungiblesEliteAurynz` was deliberately kept.** It feeds `URC_TransferClasses`,
whose classes 5 and 6 are *"Free Elite (T + U)"* — they select a **fee-free** path, not only the
tier update. The `elite` flag that was removed drove the tier update alone. Unpicking the classes
would have changed money behaviour.

`_eliterule.py` now **enforces** the cut: a balance-moving twin must carry no tier leg, while the
two repair doors must carry one and must still order it before the resettle. Its previous
tier-before-resettle rule went vacuous once the legs were gone — and a check that can no longer
fail is worse than absent, because it reads as protection.

## Interfaces

`OuronetDalosV4 → V5` (216 files) · `DemiourgosPactTrueFungibleV5 → V6` (120) ·
`TalosStageOne_AdminV2 → V3` (44) · `TalosStageOne_ClientTwoV7 → V8` (40) ·
`TrueFungibleTransferV4 → V5` (38) · `TalosStageTwo_ClientFourV1 → V2` (20 modref bindings).
**`EliteV3` is NOT bumped** — no ELITE signature changed.

Two of those six were found by the tools rather than by me, and both for the same reason: I
measured the cascade by grepping for interfaces I had deliberately *renamed*.
`TalosStageOne_ClientTwoV7` changed by **gaining** a member (`UEV_IzNotEliteAuryn`) and
`TrueFungibleTransferV4` by **losing** one (`UC_ContainsEliteAurynz`). *A cascade you look for is
not a cascade you check for.*

## Gate

GREEN at **45,081** assertions. `REPL/modules/ELITE-CHOKEPOINT.repl` contributes 47, including the
end-to-end proof: a three-way transfer (sender, receiver, fee target) where the stored total equals
the real balance on every side and the receiver's deb is recomputed from it — with the sender's
114,907.2904 accumulated **by the hook alone** across the entire Stage-1 bootstrap, no backfill.
