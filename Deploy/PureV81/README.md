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

| # | file | what |
|---|---|---|
| 01–16 | `NN_deploy.pact` | the 70 modules, in dependency order |
| 17 | `17_MANUAL_backfill-elite-totals.pact` | `elite-total` for 223 accounts |

**17 runs LAST, and that is deliberate.** The field design makes the window benign: a movement
before the backfill computes `0 + delta` and the backfill overwrites with an **absolute**, so
running it last also repairs anything that moved during the round.

### Before sending 17

```bash
python3 REPL/tools/_elitebackfill.py --write      # RE-GENERATE. The literals go stale.
```

The sweep and the send must not be separated by an Elite-Auryn movement. This is not theoretical:
two readings of the native supply a few hours apart on 2026-12-26 gave `474464.82` and
`474543.030070345605544020503451` — **78.21 Elite-Auryn moved while the tool was being written.**
The generator refuses to emit unless the per-account sum equals the live supplies exactly, so a
partial sweep cannot ship.

### After the round

```bash
python3 REPL/tools/_elitedrift.py --verify        # stored vs the seven-bucket walk, per account
python3 REPL/tools/_registrylive.py --record      # the surface hash moved
```

`--verify` is the evidence the backfill worked. Its **non-vacuity** run is the evidence the sweep
itself can still fail — a clean result from a predicate that cannot fire is indistinguishable
from a clean chain.

---

## ⚠ ONE CROSS-ROUND CONSTRAINT

`Deploy/PureV69/mainnet/06_CHAIN0_o-ui-two.pact` is **UNSENT** and carries `O-UI-TWO`, which binds
the DALOS interface. V81 bumps it, so that artefact was regenerated — and **V69's chain-0
transaction must be sent AFTER V81**, or it ships a module bound to an interface the chain does
not yet have. Caught by the gate, not by review.

---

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

## Interfaces

`OuronetDalosV4 → V5` (216 files) · `DemiourgosPactTrueFungibleV5 → V6` (120) ·
`TalosStageOne_AdminV2 → V3` (44) · `TalosStageTwo_ClientFourV1 → V2` (20 modref bindings).
**`EliteV3` is NOT bumped** — no ELITE signature changed.

## Gate

GREEN at **45,081** assertions. `REPL/modules/ELITE-CHOKEPOINT.repl` contributes 47, including the
end-to-end proof: a three-way transfer (sender, receiver, fee target) where the stored total equals
the real balance on every side and the receiver's deb is recomputed from it — with the sender's
114,907.2904 accumulated **by the hook alone** across the entire Stage-1 bootstrap, no backfill.
