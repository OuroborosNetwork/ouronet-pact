# PureV81 — THE COMPLETE SEND ORDER

**Everything this round needs is in this folder. Send 01 → 17, in order. Then you are done.**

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

## Things you might go looking for — and why none of them is yours to send

### `Deploy/PureV69/mainnet/` — **YOU DO NOT NEED TO SEND THIS. NOT NOW, NOT FOR V81.**

**V81 does not depend on it in any way.** Send 01 → 17 and you are finished. V69 is a separate,
parked round for the `coin`/Unity work, unsent since 2026-12-09 and blocked on its own mocknet
boundary test. It is nobody's to-do item today.

**It is mentioned here for exactly one reason, and it is repo bookkeeping rather than a deploy
obligation.** V81 renames `OuronetDalosV4 → V5`, and one file inside V69's folder --
`06_CHAIN0_o-ui-two.pact` -- ships a module that binds that interface. The rename made that
artefact stale and the gate went red. **It has already been regenerated against V5.** Nothing is
owed.

**The only thing to carry forward:** IF V69 is ever sent, it goes AFTER V81, because a module
cannot deploy naming an interface the chain does not have and `OuronetDalosV5` lands in V81's
transaction 01. That is a constraint on a future decision, not a step in this one.

When that decision is eventually taken, V69's own card is the authority and it carries two
obligations V81 does not: a mocknet boundary test, because `coin` is the only module whose code
runs unattended on every block; and a measured cross-chain Unity stranding hazard (Homunculus,
2026-12-12 -- 46.86 Unity debited from chain 9, never credited on chain 8, unrecoverable because
`01_UNITY.pact` has no `step-with-rollback`). **Do not merge it into this folder** -- doing so
would silently attach both obligations to a round that owes neither.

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
