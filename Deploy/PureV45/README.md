# PureV45 — two exits from the pending-registration queue

The farm **owner** can decline a standing registration. The **registrant** can withdraw their
own. Two client entrypoints, two cost readers, two previews, two Talos wrappers, two IGNIS price
keys at 7.0 each.

| entrypoint | who | capability |
|---|---|---|
| `AQP-FVT::C_RejectScoreEntity` | the farm **owner** declines | `FVT\|C>REJECT-SCORE-ENTITY` |
| `AQP-FVT::C_WithdrawScoreEntity` | the **registrant** withdraws | `FVT\|C>WITHDRAW-SCORE-ENTITY` |

## What V44 got wrong

V44 built the queue — `FVT|T|PendingMember`, `XE_DropPending`, `URC_FvtPendingExists` — and
wired the drop to exactly **one** caller: the inside of `C_AdmitScoreEntity`. So **the only exit
from the queue was acceptance.**

A registration the farm owner did not want sat in the table forever, with no form in the system
that could remove it. The registrant could not take it back either, and could not even replace
it, because `URC_FvtPendingExists` stays true and registration refuses a second row for the same
pair. V44 shipped a one-way door and called it a queue.

**And nothing failed, which is why it shipped.** The row is inert: it grants no membership, holds
no stake and earns nothing. No balance is wrong, no reader returns a bad number, no assertion
goes red. What is wrong is that a **stranger can write a permanent row into another account's
farm and neither party can clear it** — the shape of a griefing surface, not of a bug. The only
test that could have caught it is one that asks *"what removes this?"* rather than *"does this
work?"*, and the 29-assertion template suite asked the second question thoroughly.

## Two entrypoints, because they are two different authorisations

They must not share a capability, and the asymmetry is the design.

**`FVT|C>REJECT-SCORE-ENTITY`** authorises the **farm owner** — `UEV_ExecutorIzFvtOwner`, then
`CAP_EnforceAccountOwnership` on the FVT's owner konto, then the existence check. Authorisation
precedes validation, so a refusal from a stranger and a refusal over a non-existent row are
distinguishable.

**`FVT|C>WITHDRAW-SCORE-ENTITY`** authorises the **stored registrant**, read off the pending row
with `UR_FVT-PND|Registrant` — **not** the score's current owner. The two can differ: a score can
change hands between registering and withdrawing, and the row records who *offered* it. Keying
withdrawal on present ownership would let a new owner cancel an offer they never made, and would
strand the row in the one case where withdrawing matters most — the registrant no longer owns the
score.

## Neither re-runs the membership gate, deliberately

Admission **writes** a member, so it re-runs the template rule, the counter-coherence check and
the ownership test. A rejection only **clears a row that grants nothing**.

Re-running the gates here would be worse than useless. A registration that has since **stopped
qualifying** — the farm latched to a different shape, the score was re-rated — is precisely the
one an owner most wants gone, and gating the rejection on it would strand that row forever. That
is the V44 defect repeated through a guard, which is why the capability docstrings say so rather
than leaving the omission to be read as an oversight.

## A rejection is not a ban

The row is dropped and the registrant may apply again. There is no deny-list, by design: one
needs an unbounded table that nobody can clear, which is the V44 failure mode with a bigger
table. What bounds a resubmission loop is the **IGNIS**, charged to the registrant at 7.0 per
attempt — the same price as the reject, so neither side can make the other pay for the argument.

## No new tables, and therefore no `99_` transaction

V45 adds **no schema and no `deftable`**. Both clients write through V44's `XE_DropPending` into
`FVT|T|PendingMember`, and `_livetables.py --probe` confirms all three V44 tables
(`FVT|T|FarmTemplate`, `FVT|T|PendingMember`, `FVT|T|MemberCounts`) are **on chain** — V44's
`99_create_tables.pact` was sent. `--check` is clean on its own.

**This is worth saying out loud because V44 is the nearest template and it carries two hand
transactions.** Copying them forward would issue `create-table` against tables that exist —
*"Creation of user table … failed because the table already exists"* — aborting the transaction
that carried them for nothing.

**Precondition, not an action:** V45's two clients read and delete rows in `FVT|T|PendingMember`.
If that table did not exist they would abort with *"Table … not found"*, which is why it was
probed rather than assumed. It exists.

## `04_RPS.pact` does not ship, and that absence is load-bearing

Every piece of state these two clients touch belongs to RPS — the table, the `XE_DropPending`
writer, `UR_FVT-PND|Registrant`, `URC_FvtPendingExists` — and **all four were already on
`AcquisitionRewardPerShareV14` at V44**. So RPS is byte-identical to the chain, it names none of
the three bumped interfaces, and it is correctly absent.

`_purev45.py`'s `EXPECTED` set is what makes that absence *checkable* in both directions. At
356 KB, `04_RPS.pact` is one of the two files already within a round of forcing the module split
no cap change can substitute for; shipping it for no reason is not free, and nothing else in the
repo would notice.

## Three interfaces, cascade closed in one pass

```
AcquisitionRewardCostsV3            -> V4     (two URCi_ cost readers)
AcquisitionFarmsVaultsTreasuriesV9  -> V10    (two capabilities, two clients)
TalosStageTwo_ClientThreeV14        -> V15    (two Talos wrappers)
```

**Verified, not assumed, because V44 needed two passes.** No interface anywhere names any of the
three — neither as `module{…}` nor as `object{….Schema}` — so there is no second order. V44's
first pass bumped five and `_deploybundle --check` refused: `AcquisitionVacateV10` and
`AcquisitionScoresV12` *named* `AcquisitionSchemasV9`, so their own bytes changed, and a deployed
interface whose bytes change must version-bump. Here the three are named only by **modules**.

`_liveinterfaces.py --check` (probe dated 2026-11-26) reports **PureV45 emits 3 interfaces, none
already on chain** — which is the statement the V26 outage existed for.

### One interface had to be pinned BACK, and that is the whole lifecycle of a pin

`AcquisitionVacateV11` is co-hosted in `06_VCT.pact`, which this round ships for a modref rename
only (`…FarmsVaultsTreasuriesV9` → `V10`, five sites, **all inside the module**, none in the
interface block). V44 *shipped* V11, so it is now live and re-emitting it would abort transaction
03 and take AQP-VCT and MTX-AQP with it.

The same name has belonged in `LIVE_INTERFACES` and not belonged in it **twice in two days**:
V10 was pinned for V43, unpinned when a transitive schema bump changed its bytes, bumped to V11
and shipped by V44, and V11 is pinned now. Nothing about the interface changed in between — only
what the chain had. **A pin is not a fact about an interface; it is a fact about a moment.**

Verified twice before pinning, because that is what makes a skip safe rather than convenient:
`Deploy/LIVE-INTERFACES.json` reports `identical: true` against `describe-module` (7,460 bytes
each way), and the block in the tree is byte-identical to the one `Deploy/PureV44/07_deploy.pact`
actually sent — and PureV44 is **sealed**, which `--seal` refuses to write unless the chain
agrees.

## The dot-pin closure is already inside the interface cascade

`_dotpin.py --cover 2026-11-v45-pending-exits`: *ships 12 module(s); dot-pin closure needs 12.*

It closes because the one module whose redeployment would widen it — **RPS** — is not in the
round. AQP-FVT's own dot-callers (AQP-EVCT, AQP-INFO, AQP-BOOT) are pulled in by the interface
bumps anyway.

**AQP-INFO is anchored behind TS02-C3, not placed by its path.** It dot-calls TS02-C3, and by
file path `03_AQP/09_` sorts *before* `3_Talos/04_` — so a path-ordered round would have AQP-INFO
pin a TS02-C3 that the same round then replaces, and the deploy would report **success**. It is
also in no deploy chain, so `also` could not place it at all. `--cover` checks the **emitted**
order, not the planned one; that is the check V44 had to teach itself.

## Deploy order

**Send 01 → 07, in order. There is no `99_` transaction and nothing to run afterwards on chain.**

| tx | modules | interface emitted | bytes | size charge |
|---|---|---|---|---|
| 01 | IGNIS, AQP-RPSC | `AcquisitionRewardCostsV4` | 155,741 | ~2,488 |
| 02 | AQP-FVT | `AcquisitionFarmsVaultsTreasuriesV10` | 337,418 | ~557,377 |
| 03 | AQP-VCT, MTX-AQP | — | 227,688 | ~35,510 |
| 04 | AQP-DSA, AQP-EVCT | — | 155,838 | ~2,499 |
| 05 | TS02-C3 | `TalosStageTwo_ClientThreeV15` | 234,912 | ~44,188 |
| 06 | AQP-INFO, AQP-BOOT | — | 289,704 | ~191,714 |
| 07 | DSP, O-UI-FIFTEEN | — | 81,126 | ~26 |

**12 modules, 7 transactions, 1,482,427 bytes, ~833,801 gas in size charges.**

`02_deploy.pact` at 337,418 B is the largest and sits **30,582 bytes under the 368,000 cap** —
AQP-FVT alone, as it always is. The cap is not approached by anything else: the seventh power
means the other six transactions together cost a third of what transaction 02 does.

**IGNIS rides in transaction 01** because `IG|COMPONENTS` gains the two new price keys and
`UC_IgnisComponents` is `(at op-key IG|COMPONENTS)` — its own doc says it **fails fast on an
unknown op**. Without it both clients would abort on the price lookup rather than on anything to
do with the feature. A Stage-01 core module in a Stage-02 feature round is expected here, not a
packing accident.

## After the send — five probes, then the package

```bash
python3 REPL/tools/_registry.py --probe          # 1. re-read the chain: +2 entrypoints, +2 previews
python3 REPL/tools/_registrylive.py --record     # 2. re-confirm the snapshot (writes a DATE)
python3 REPL/tools/_liveinterfaces.py --probe    # 3. the three interfaces are now LIVE
python3 REPL/tools/_livemodules.py --probe       # 4. refresh the deployed-source cache
python3 REPL/tools/_livetables.py --probe        # 5. no new tables, but the probe is the record
python3 REPL/tools/_liveinterfaces.py --seal     # 6. record that PureV45 SHIPPED
cd ../../_libs/ouronet-libs/packages/talos-registry
npm run build && npm test                        # 7. sync + tsc, then the builder-arity tests
#    -> bump the version, publish, raise the dep in OuronetUI
python3 REPL/tools/_gate.py                      # 8. confirm
```

**Step 6 is not bookkeeping.** From the moment the deploy lands, `_liveinterfaces.py --check`
reads every interface this round emitted as `EMITTED BUT LIVE` and the gate is **red until the
next round is cut**. That state is indistinguishable from a round whose bumps were forgotten, so
the tool refuses to guess — `--seal` is the record, and it is refused unless the chain agrees on
both halves.

**And the next round that ships `04b_RPSC.pact`, `05_FVT.pact` or `04_TS02-C3.pact` for an
unrelated reason must pin all three of this round's interfaces** in `_deploybundle.py`'s
`LIVE_INTERFACES`, exactly as `AcquisitionVacateV11` had to be pinned here. That is the fifth
time the pattern has arrived; it is not going to stop arriving.

## UI-FOLLOWUP — two controls, and they are blocked on this send

There is no separate `UI-FOLLOWUP.md` for V45: the work is **two additions to the plan already
written in `Deploy/PureV44/UI-FOLLOWUP.md`**, whose items 4 and 5 built the surfaces these belong
on.

- **Item 4, the pending queue** (`manager/VaultsMgmt.tsx`, mirroring `EvictSection.tsx`) gains a
  **Reject** action per row beside `Admit`. The row already diffs the two template field objects
  to say *which field* disagrees — that diff is exactly the copy a Reject needs, because the
  owner's reason for declining is usually the mismatch the row is already showing.
- **Item 5, the register button** (`client/StandardAggregatorsTab.tsx`, `VaultDetail` scores tab)
  gains **Withdraw** on the registrant's own standing offer. Note the CTA must key off
  `UR_FVT-PND|Registrant` and not score ownership, for the same reason the capability does — a
  user who has since sold the score still needs the button.

**Both are blocked by the same three chain-anchored guards V44 recorded**, and the block is real
rather than cautious: `fvt-owner-specs.test.ts` requires every `OpSpec` to be a key in the
chain-generated registry, `check-chain-symbols.py` resolves every emitted
`ouronet-ns.<M>.<fn>` against a node, and `aqp-surface-coverage.test.ts` cannot classify an
entrypoint it cannot see. `TS02-C3.AQP-FVT|C_RejectScoreEntity` and
`…|C_WithdrawScoreEntity` do not exist on chain yet, so UI written now is red in three suites.

Order: **send → `_registry.py --probe` → publish the package → wire.** Two spec entries, two
preview keys (`INFO_AQP-FVT|RejectScoreEntity`, `INFO_AQP-FVT|WithdrawScoreEntity`), and the hard
counts in `fvt-owner-specs.test.ts` raised in the same edit, with the reason written beside them.

## Known gap, stated rather than left to be discovered

**Neither entrypoint has a REPL assertion.** `grep -rn "RejectScoreEntity\|WithdrawScoreEntity"
--include=*.repl` returns nothing: `REPL/Kursan/farm-mixed-scores.repl` is green at its 29
`<<FT-*>>` assertions, but green means *the template suite still passes*, not that the two new
exits are exercised.

That is uncomfortable for this round specifically, because the defect V45 fixes **is** a missing
test: V44's 29 assertions all asked *"does admission work?"* and none asked *"what removes a
registration?"*. Shipping the removal with no assertion that a rejected row is gone, that a
stranger cannot reject, that the stored registrant and not the current owner may withdraw, and
that a cleared pair can register again, leaves the same class of gap one layer along.

The four assertions worth writing before or just after the send, in
`REPL/Kursan/farm-mixed-scores.repl` beside `<<FT-25>>` (the existing self-admission refusal):

| what to pin | why it is not obvious from the code |
|---|---|
| a rejected row is **gone** and the pair can register again | the whole point; `URC_FvtPendingExists` must flip back to false |
| a **stranger** cannot reject | the owner gate must be the thing that refuses, not the existence check — authorisation runs first precisely so these are distinguishable |
| the **stored registrant** may withdraw after selling the score | the one case present-ownership keying would strand, and the only one that proves the row is read rather than the score |
| the score's **new owner** may NOT withdraw | the converse, and the half a single positive test cannot see |
