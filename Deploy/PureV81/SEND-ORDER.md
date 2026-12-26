# PureV81 — THE COMPLETE SEND ORDER

**Everything this round needs is in this folder. Send 01 → 17, in order. Nothing else.**

You do not need to open another round folder. The one thing that lives elsewhere is named at the
bottom under *"NOT part of this round"*, with the reason it must stay there.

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

**Order matters only in that 17 comes after 01–16.** The sixteen generated batches are already in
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

## NOT part of this round, and deliberately so

### `Deploy/PureV69/mainnet/` — the `coin` round, files 02–09, UNSENT

**Do not merge it into this folder and do not send it alongside.** It is a different kind of round
and it carries two obligations V81 does not:

- **It upgrades `coin`**, the only module whose code runs unattended on every block. Its own
  mocknet boundary test is required before any of it is sent — `Deploy/PureV69/MOCKNET-SIGNOFF.md`,
  and `HOW-MOCKNET-TESTING-WORKS.md`. V81 does not touch `coin`, so it owes none of that.
- **It can strand an in-flight cross-chain Unity transfer.** A Chainweb yield carries a
  `(targetChain, moduleHash)` provenance fixed when the yield is created; upgrading UNITY between
  steps makes the continuation unresolvable, and `01_UNITY.pact` has no `step-with-rollback`.
  Measured on Homunculus 2026-12-12: 46.86 Unity debited from chain 9 and never credited on
  chain 8. V69's card documents the drain procedure.

**V81 must be sent FIRST, and the reason is mechanical rather than cautious.** V69's
`06_CHAIN0_o-ui-two.pact` reships `O-UI-TWO`, which binds the DALOS interface. V81 renames that
interface `OuronetDalosV4 → V5`, and **a module cannot deploy naming an interface the chain does
not have.** `OuronetDalosV5` lands in V81's transaction 01. The artefact has already been
regenerated against V5, so after V81 it is correct as it stands.

### The twelve live `O-UI-*` AppReads — held back, and PROVEN safe to leave

They are excluded by owner ruling (2026-09-24, *"read-layer migration in progress personally"*) and
bind interfaces this round bumps. The question is whether V81 breaks them. **It does not, and this
is measured rather than assumed** — in a REPL, 2026-12-26:

```
module deployed BEFORE the bump, typed module{A1}  ->  still works after the target moves to A2
module deployed AFTER  the bump, typed module{A1}  ->  Runtime typecheck failure,
                                                        argument is modref, but expected module{A1}
```

A caller records its target's interface set at **its own** deploy. That is why eight of the twelve
already bind `OuronetDalosV2`/`V3` against a DALOS implementing `V4` and answer normally today —
confirmed on chain during the Elite-page work (`O-UI-THREE.URC_01|EliteAccount` → 69 keys,
`URH_02|RichList` → 225 rows).

**The consequence to remember:** a live AppRead survives, but **any reship must rebind first.**
That is precisely what V69's `06` needed and has already had done to it.

### `DPMF` — a knowingly wrong predicate, left alone on purpose

`00_DPMF.pact` carries its own `URC_IzIdEA` listing five of seven counterparts with no BAR guard.
It is in ARCHIVE MODE with every write removed, nothing can reach those readers from a transaction,
and CLAUDE.md records that it is **never redeployed** — so correcting the source would put
`1_SOVEREIGN/` permanently out of parity with the chain, which is the repo's own central invariant.
Registered as a decision in `_eliterule.py`.
