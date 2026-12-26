# PureV81 — THE COMPLETE SEND ORDER

**Everything this round needs is in this folder. Send 01 → 19, in order. Then you are done.**

You do not need to open another round folder, and there is no pending transaction anywhere else
that this round obliges you to send. The section at the bottom exists so you can confirm that
rather than go looking.

---

## The transactions

| # | file | what it does |
|---|---|---|
| 01 | `01_deploy.pact` | interfaces + the first module batch |
| 02 | `02_deploy.pact` | |
| 03 | `03_deploy.pact` | |
| 04 | `04_deploy.pact` | |
| 05 | `05_deploy.pact` | |
| 06 | `06_deploy.pact` | |
| 07 | `07_deploy.pact` | |
| 08 | `08_deploy.pact` | |
| 09 | `09_deploy.pact` | |
| 10 | `10_deploy.pact` | |
| 11 | `11_deploy.pact` | |
| 12 | `12_deploy.pact` | |
| 13 | `13_deploy.pact` | |
| 14 | `14_deploy.pact` | |
| 15 | `15_deploy.pact` | |
| 16 | `16_deploy.pact` | the last module batch — **70 modules total, 7,077,574 gas** |
| 17 | `17_MANUAL_backfill-elite-totals.pact` | seeds `elite-total` for every account that holds Elite-Auryn |
| 18 | `18_APPREADS_rebind_1of2.pact` | re-binds 4 live AppReads to the new interfaces (137 KB) |
| 19 | `19_APPREADS_rebind_2of2.pact` | re-binds the other 8 (164 KB) |

**Order matters only in that 17–19 come after 01–16.** The sixteen generated batches are already in
dependency order; the planner emits them that way and `_cutround.py --check-pending` verifies the
folder still matches the generator byte for byte.

**17 needs no preparation.** It is self-computing — no literals — so it cannot go stale however
long it sits. It reads the Elite-Auryn class from DPTF's registry, enumerates accounts from
DALOS's own table, and sums the buckets on chain. Measured against mainnet: the read half costs
**295,591 gas** over 239 accounts; with writes it lands near **0.5M of the 2.00M** block limit.
It is idempotent and a second run performs **zero** writes, so re-sending it is always safe.

---

## After the round — four commands

```bash
python3 REPL/tools/_registry.py --probe          # re-read the chain
python3 REPL/tools/_registrylive.py --record     # re-confirm the snapshot
python3 REPL/tools/_liveinterfaces.py --probe    # this round's 6 interfaces are now LIVE
python3 REPL/tools/_liveinterfaces.py --seal     # record that the round SHIPPED
python3 REPL/tools/_livemodules.py --probe       # refresh the deployed-source cache
python3 REPL/tools/_elitedrift.py --verify       # did any account's Elite deb go stale?
python3 REPL/tools/_gate.py                      # confirm
```

Then publish `@ouronet/talos-registry` and raise the dep in OuronetUI — the Talos surface hash
moves this round, and the browser validates against the published surface. The full sequence, and
why step 7 (`_uiregistry.py --fix`) exists, is in
[`HOW-DEPLOY-ROUNDS-WORK.md`](../../OuronetInformational/HOW-DEPLOY-ROUNDS-WORK.md) § *AFTER THE
ROUND LANDS*.

**If `_elitedrift.py --verify` reports drift, the repair is re-sending `17` as-is.** That costs one
transaction, not a round.

---

## Things you might go looking for — and why none of them is yours to send

### `Deploy/PureV69/mainnet/` — **ALREADY SENT. Nothing to do.**

An earlier draft of this file called it "parked, unsent since 2026-12-09" on the strength of its
own `DEPLOY.md`, which still carries a **STATUS 2026-12-09 — 02–06 ARE NOT SENT** banner.
**The chain disagrees, and the chain is the authority.** Verified 2026-12-26:

| | |
|---|---|
| `coin` carries `XE_MintBlock` | **yes** — that is file 05, the coinbase mint |
| `coin` carries `zombie-rewards` | **yes** — file 02, the vault repair |
| `stoa-ns.UNITY` implements `UnityMakerV2` | **yes** — file 03 |
| `UNITY\|FreeMove` declared | **yes** |
| `O-UI-TWO` live at `TrueFungibleTransferV4` + `OuronetDalosV4` | **yes** — file 06 |

So V69 is on mainnet and its card is stale. **That is also why its `O-UI-TWO` update now belongs
in THIS round rather than in that folder** — a live module whose source V81 changes is V81's to
ship, which is `HOW-DEPLOY-ROUNDS-WORK.md`'s own invariant: *the modification dictates the round.*
It is steps 18–19 above.

### The twelve live `O-UI-*` AppReads — **now steps 18 and 19, because you were right**

An earlier draft of this file left them out, on an exclusion reason inherited unchanged since
2026-09-24: *"HELD BACK — read-layer migration in progress personally … **not live**, not in this
round."* **Both halves of that were false**, measured on mainnet 2026-12-26:

- **All twelve are live.** `describe-module` answers for every one.
- **There is no pending migration in them.** Live-vs-tree function sets are **identical** — 0
  added, 0 removed, for all twelve. The only difference is modref annotations, moved by the
  interface bumps of the intervening rounds. The drift is **name-only**, so shipping them is
  mechanical rather than a judgement about unfinished work.

They were several generations behind before V81 even existed — `O-UI-ONE` binds `OuronetDalosV2`
against a chain running `V4`. V81 widens that gap; it did not create it.

**Why they are two transactions and not one.** 311 KB in a single transaction costs ~374,000 gas
in size charges — the charge grows as the **seventh power** of size — against ~6,000 for two
balanced halves. Split 137 KB / 164 KB.

**They are generated, not hand-copied.** `_appreads.py --emit` takes the module body from source
and strips the interface, which is live and cannot be upgraded. A hand copy is what shipped two
modules two interface versions behind in PureV76 and took mainnet down on 2026-12-22.

**Strictly speaking V81 does not require them** — a module deployed before a bump keeps working
(proven in a REPL; see below). They are here because the repo's central invariant is that
`1_SOVEREIGN`/`2_CITIZEN` *is* the live code, and a round exists to end the divergence it creates.

```
deployed BEFORE the bump, typed module{A1}  →  still works after the target moves to A2
deployed AFTER  the bump, typed module{A1}  →  Runtime typecheck failure, expected module{A1}
```

A caller records its target's interface set at **its own** deploy — which is why the eight binding
`V2`/`V3` answer normally today, and why a **reship must rebind**, which is exactly what 18 and 19
do.

### `DPMF` — a knowingly wrong predicate, left alone on purpose

`00_DPMF.pact` carries its own `URC_IzIdEA` listing five of seven counterparts with no BAR guard.
It is in ARCHIVE MODE with every write removed, nothing can reach those readers from a transaction,
and CLAUDE.md records that it is **never redeployed** — so correcting the source would put
`1_SOVEREIGN/` permanently out of parity with the chain, which is the repo's own central invariant.
Registered as a decision in `_eliterule.py`.
