# PureV44 — farm templates, and foreign-score admission

A class-0 **farm** can be LATCHED to the score shape of its one enabled member. From then on it
admits — and re-enables — only scores of that shape. And a **pool operator** can register their
own LP score with somebody else's farm, which the farm owner then admits.

## Why a farm needs this and a vault does not

A vault or treasury is single-user: admission enforces `score-owner = fvt-owner`, so the only
person who can put a score in is the one who owns the thing. A **farm** is meant to admit other
people's pools — an operator pairs their token with OURO, scores the LP, and brings it — so
their score *definition* becomes adversarial input. The template makes admission a **rule**
rather than the farm owner's judgement.

## It is a policy latch, not a fix for a skew

Measured, not assumed. `farm-mixed-scores` `<<FMS-9>>` put two LP scores mismatched on
precision, multipliers and boost class into one farm with equal stakes. They collected
**equally** (170,500.0 each), because a farm's between-member split is denominated in **STOA
value**, not in score. So the template buys **comparability**, not arithmetic safety — and the
docstrings say so. A guard with a false justification is the one nobody dares remove later.

## The owner's rules, and the assertion that pins each

| rule | test |
|---|---|
| one member added, latching must happen before a second | `<<FT-6>>` |
| wrong first score → disable → the next is "the first again" | `<<FT-7>>` `<<FT-9>>` |
| a disabled score cannot be re-enabled if it no longer fits | `<<FT-12>>` `<<FT-17>>` |
| exemplar changeable only when nothing is enabled | `<<FT-14>>` `<<FT-15>>` `<<FT-16>>` |
| a registrant cannot admit their own registration | `<<FT-25>>` |

29 assertions, `REPL/Kursan/farm-mixed-scores.repl`.

## The counters are the risk, and they are two on purpose

The gate needs the **enabled**-member count as a **point read**: a `select` is refused on the
admission path, which runs under module-admin governance (AQP-BOOT wraps its steps in
`GOV|AQP_BOOT_ADMIN`) where Pact puts the database in read-only mode — measured, *"Operation
disallowed in read-only or sys-only mode"*. And `member-link-count` cannot serve: it counts
**rows**, and disabling never removes one, so it never decrements — a farm whose first score was
wrong could never take a second.

So `FVT|T|MemberCounts` stores **enabled and disabled**, and their sum must equal
`member-link-count`, which `XI_AddScoreEntity` maintains independently. That cross-check is
itself a point read, so the gate detects its own drift and **fails closed** on it: if the
counters cannot be proven it refuses and names the repair, rather than reading a number it can
prove wrong. That is the difference from PureV37/V41/V42, where a stale mirror answered
confidently and money went to the wrong place in silence.

`CC_RecomputeMemberCounts` is **permissionless** and **derives**, so drift is detectable,
non-silent and recoverable by anyone — three things the earlier mirrors were not. The write
surface is also small by construction: the table is module-scoped (`<<FT-19>>` proves it cannot
be written from outside RPS), there is one writer, and it is reached from two sites.

## Deploy order

**Send 01 → 11 in order, then `99_create_tables.pact`, then `99b_backfill_counters.pact`.**

| tx | modules |
|---|---|
| 01 | IGNIS, AQP-ANK |
| 02 | AQP-SCORE |
| 03 | AQP-POOL |
| 04 | RPS |
| 05 | AQP-RPSC |
| 06 | AQP-FVT |
| 07 | AQP-VCT, MTX-AQP |
| 08 | AQP-DSA, AQP-EVCT |
| 09 | TS02-C3 |
| 10 | AQP-INFO, AQP-BOOT |
| 11 | DSP, O-UI-FOURTEEN, O-UI-FIFTEEN |
| **99a** | **`create-table` ×3** — admin-signed, **no payload** |
| **99b** | **one `CC_RecomputeMemberCounts` per FVT** — `data = { "patron": … }` |

**AQP-INFO is anchored behind TS02-C3, not placed by its path.** It dot-calls TS02-C3, and by
file path `03_AQP/09_` sorts before `3_Talos/04_` — so a path-ordered round would have AQP-INFO
pin a TS02-C3 that the same round then replaces. `_dotpin.py --cover` verifies the emitted order
rather than the path order, which it had to be taught: its first version reported this as a
violation the round had already fixed.

**99 runs last, not first.** The three tables belong to RPS as transaction 04 redeploys it;
creating them earlier attaches them to the old module.

## The two hand transactions are SEPARATE, and the reasons are not cosmetic

They were one file until 2026-11-25. Three things say they should not be.

**99b takes a payload; 99a takes none.** `99b` reads `(read-string "patron")`, so it needs
`data = { "patron": "<a funded STANDARD account>" }`. Bundled into a chained manifest, every
transaction in the round would carry a data key that one form reads. 99a is now fully qualified
with no `(read-msg …)` and no namespace form — there is nothing for a manifest to supply.

**A wrong FVT id would otherwise block the tables.** A Pact transaction is atomic, so one stale
or mistyped aggregator id aborts the whole form — and bundled, the three tables would not be
created either. The feature would be blocked on a typo in a list that is only a convenience.

**And they need different signatures, in opposite directions.** `create-table` is module-admin
gated. `CC_RecomputeMemberCounts` is **permissionless by design**, precisely so a farm whose
counters drifted is not stuck waiting on one key. Bundling them would have put the permissionless
repair behind the admin signature — the opposite of the point.

### How to send 99b depends on who pays the Kadena gas

**Self-funded:** one transaction, six forms, fine.

**Gas-station funded:** send each line as its OWN transaction with a single top-level form and no
namespace line. `DALOS.GAS_PAYER` Case 1 accepts exactly ONE top-level form beginning
`(ouronet-ns.TS`; six forms fall through to Case 3, which demands `(namespace "ouronet-ns")` then
a `TS01-C1.DPTF|C_Transmute` IGNIS donation, and is refused with the unhelpful *"Payable Modules /
form count not satisfied"*. The six calls share no state and have no ordering, so splitting costs
nothing.

### The backfill is not optional, but it fails safe

`FVT|T|MemberCounts` starts empty, so every FVT default-reads 0/0 against a non-zero
`member-link-count`. The coherence check fails and `UEV_FarmMembershipOk` **refuses admission** —
naming the repair in its error — rather than reading the 0 as "no members yet" and letting a
second score in unlatched.

That fail-closed window is deliberate, and it is the half of the mirror guarantee the REPL
**cannot** test: a from-scratch fixture never has uninitialised counters. 99b is its other half.
**Skipping it does not break farms — it leaves them closed until it runs**, and any account can
run it later. It derives rather than adjusts, so re-running it is free and a missed FVT is a
one-call fix whenever anyone notices.

## One thing the farm owner should know before latching

`boosted` is part of the template, so latching on an exemplar that carries a boost-class link
makes the farm admit **only boosted scores** — and a pool operator cannot simply issue one:
`C_IssueLiquidityScore` has no boost parameter, and the link is made against a class somebody
else owns. A farm owner latching their own boosted score would close the farm to the very
strangers it was opened for.

Phase 0 measured that boost moves **within-member** staker distribution and never the
between-member split, so this is a comparability choice rather than a safety one. It is kept —
and `INFO_AQP-FVT|LatchFarmTemplate` now **warns at the moment of the decision**, which is the
difference between a policy and a trap.

## Seven interfaces, closed to fixpoint twice

The first pass bumped the five whose members changed. `_deploybundle --check` then refused:
`AcquisitionVacateV10` and `AcquisitionScoresV12` *name* `AcquisitionSchemasV9`, so their own
bytes changed — and a deployed interface whose bytes change must version-bump, because Pact
cannot upgrade one.

The fixpoint check that passed in between asked *"does any current interface name a superseded
version"*. That is a **different question** from *"did any deployed interface's bytes change"*,
and both have to be asked. `OuronetInfoV4` was pinned for the opposite reason: co-hosted in
`02_IGNIS.pact`, untouched, already live — emitting it would have aborted transaction 01 and
taken IGNIS and AQP-ANK with it.

## The cap was raised, the wallet refused it, and the cap is back to 368,000

**The raise was wrong and the way it was wrong is the lesson.** `DEFAULT_MAXBYTES` went
368,000 → 386,000 to fit RPS, justified by arithmetic: `386,000 B → size 1,421,000 + exec
339,389 = 1,760,389`, 88% of a 2.00M block. Every figure in that line is fine and the conclusion
was still false. The wallet's manifest builder **refused** `04_deploy.pact` at 385,004 B — *"too
large to be ONE transaction"* — while **accepting** `06` at 367,941 B. So **2.00M is the block
limit, not the per-transaction ceiling**, and the real ceiling lives inside that bracket where no
formula in this repo could see it.

Two further things the raise did not check:

- It **silently changed the exec model**. The previous raise used `exec ≈ the byte count`, which
  scales; this one substituted a flat `339,389` and presented it as the same method — the more
  generous assumption, chosen without saying so, in the sentence arguing for more room.
- **Nothing that size had ever been deployed.** The largest transaction in the project's history
  is **360,363 B** (PureV42/01). Both files the raise permitted were bigger than anything that
  has ever landed, and no check could say so, because the cap *is* the check.

### The repair: ~26,500 bytes of prose, relocated

`04_RPS.pact` went **382,887 → 356,346 B**, emitting at **358,463** — under the 360,363 that has
actually shipped. **Nothing was deleted.** Every note moved verbatim into
`OuronetInformational/ouronet/modules/rps-design-notes.md` and is cited from its site as
`Full note: rps-design-notes.md §N`. The module keeps the operative rule; the evidence — the
incident, the measurement, the alternatives tried — lives one hop away. Four readers were
carrying the *same* 1,100-byte new-column paragraph verbatim; it is now one note and four
pointers.

### The seventh power cuts both ways, and this round is the proof

| | bytes | size charge |
|---|---|---|
| `04_deploy.pact` before | 385,004 | ~1,363,312 — **refused** |
| `04_deploy.pact` after | 358,463 | ~828,000 |

**7% fewer bytes, 39% less gas.** And because the cap came back down, the packer rebalanced the
tail from 10 transactions into 11 — which is *cheaper*, not more expensive: the round's total
size charge falls **4,926,011 → 3,298,911 gas, a third less**, for 788 more bytes of headers.
Fewer transactions has always been the wrong target here; Σ size⁷ is the one.

### Do not raise this cap from a formula again

Raise it only when a transaction of the new size has been **accepted by the sender**, and quote
that acceptance in `_deploybundle.py` beside the number. `04_RPS.pact` and `02_SCORE.pact` are
both one busy round from forcing the module split no cap change can substitute for — a Pact
module's name is its storage identity, so its tables cannot move. A read-only sibling carrying
no tables is the shape; `AQP-RPSC` is the precedent.

## The UI is a follow-up, and it is blocked on this send

`UI-FOLLOWUP.md` beside this file carries it: the five entrypoints, the eleven readers, the four
states a farm can be in, and where each goes in `daimons/OuronetUI`.

It is written rather than wired because **every guard in that app is anchored to the chain, not
to this repo** — `fvt-owner-specs.test.ts` requires each `OpSpec` to be a key in the
chain-generated registry, and `check-chain-symbols.py` resolves every emitted
`ouronet-ns.<M>.<fn>` against a node. Both are deliberate; their headers record the bugs that
forced them, and in each one a name that did not exist on chain rendered as *missing data*
rather than as an error. So UI written before the send is not merely untested — it is red in
three suites. Order: send, re-probe the registry, then wire.
