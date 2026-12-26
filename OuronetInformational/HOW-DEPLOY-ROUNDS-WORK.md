# How deploy rounds work — the parity model

<!-- purpose: MANDATORY before building a Deploy/PureVn round: parity model, transitive cascade, backfills, post-deploy sequence. -->

Owner statement, 2026-10-24, written down because it was not written down and an agent rederived
it badly instead. Read this before building any `Deploy/PureVn/` round.

## The invariant

**`1_SOVEREIGN/` IS the live chain code.** Not "a copy of", not "eventually consistent with" —
the folder is supposed to be AT PARITY with what is running on StoaChain right now. That is why
the gate runs against it and why the tests mean anything: they exercise the code that is live.

Everything follows from that one sentence:

- A modification to `1_SOVEREIGN/` is, by definition, a divergence from chain.
- A deploy round exists to END that divergence. Its job is to make chain match the folder again.
- **The modification dictates the round.** Not the other way round, and not a from-scratch plan.
- A module the modification did not touch does not belong in the round.

## Deriving the round — deterministic, in this order

**1. What changed shape?** `python3 REPL/tools/_livemodules.py --diff` compares the repo against
the DEPLOYED source, per module, and prints added/removed functions, capabilities and constants.
This is the authority on "what is actually different from the chain", and it is offline once the
cache is warm (`--probe` refreshes it; a Pact module hash changes on any redeploy, so an unchanged
hash means byte-identical source).

**2. What changed REFERENCE?** — and this is the step `--diff` CANNOT do for you.

`--diff` compares SHAPES. An interface bump changes `module{FooV2}` to `module{FooV3}` in every
consumer WITHOUT adding or removing a single function, so those modules show as identical and are
still mandatory redeploys:

> once RPS implements `AcquisitionRewardPerShareV3`, a module whose modref still says
> `module{AcquisitionRewardPerShareV2}` **cannot bind to it**.

So after `--diff`, grep for the bumped interface names. That set is the cascade, and it is always
a superset of the shape-diff set. Measured on the 2026-10-23 round: **3 modules changed shape,
15 had to redeploy.** Shipping only the 3 would have produced a chain where two thirds of the AQP
family could not call the other third.

**2a. THE CASCADE IS TRANSITIVE, AND ONE GREP DOES NOT FIND IT — added 2026-10-25 after V14 got
this wrong.** The paragraph above says *"grep for the bumped interface names. That set is the
cascade."* That is the FIRST order only. An interface that merely **names a schema object type**
belonging to a bumped interface has its own member signatures changed by the bump, so it must bump
too — and it does not mention the changed module at all, so no grep for the changed module's name
will surface it.

V14 bumped `AcquisitionSchemas` V2→V3. `AcquisitionVacateV3` declares:

```pact
(defun UC_VacateUniqueBeneficiariesFromLegs (legs:[object{AcquisitionSchemasV2.VCT|VacateTfLeg}]) ...)
```

so that member's signature changed, and AQP-VCT then **"does not correctly implement
`UC_VacateUniqueBeneficiariesFromLegs` from Interface `AcquisitionVacateV3`"** — the exact message
the round simulator produced at transaction 09. `AcquisitionVacate` was in neither the shape diff
nor the first-order grep.

**Close it to FIXPOINT, mechanically.** Do not reason about it; the condition to test is *"no
current interface names a superseded interface version"*, iterated until stable. Use the repo's
shared parser so changelog comments (`;; FooV3 -> V4 (date)`) do not produce false hits:

```python
import re, io, os, sys; sys.path.insert(0, "REPL/tools")
from _authsurface import strip_code          # never re-implement comment stripping
# 1. collect every `(interface FamVn` -> family, version      (skip Deploy/, 0_Sample/, sandboxes)
# 2. latest[family] = max version
# 3. for each LATEST interface, scan its own block for `module{FamVn}` / `object{FamVn.Schema}`
#    and FAIL on any n != latest[fam].  Repeat after every bump until the set is empty.
```

**2b. THERE IS A SECOND CASCADE, INDEPENDENT OF INTERFACES, AND IT HAS NOTHING TO DO WITH
SHAPES — added 2026-11-25 after PureV42 took `AQP-FVT|C_Collect` down on mainnet.**

Everything above selects modules by what they **declare**. A module can be broken by a round
while declaring nothing at all.

A cross-module call written in **dot notation** — `(RPS.UR_FVT|OwnerKonto fvt-id)`, rather than
the `(ref-RPS::UR_FVT|OwnerKonto fvt-id)` modref `CLAUDE.md` mandates — **resolves to the callee
at the CALLER's deploy time.** Redeploy the callee and the caller goes on executing the old copy.
That copy then touches its own module's tables, Pact requires a superseded module hash to be
`bless`ed before its code may do so, the tree contains **zero `bless` forms**, and the
transaction aborts:

```
Execution aborted, hash not blessed for module: ouronet-ns.RPS
  with hash N6hmCaeLxJbZfdbpwUayKJ30rCXo8XHkRXjamN7Pdjo
```

**So: redeploying M forces the redeployment of every module that dot-calls M.** Not every module
that *calls* M — a modref resolves at CALL time and is immune. Only the dot-call sites.

Two severities, and `_dotpin.py` distinguishes them: if M touches **its own tables** a pinned
caller **aborts**, and if M does not, the pinned caller keeps working on the **old logic**,
silently — which is worse to find and is how the 2026-10-02 incident presented.

PureV42 shipped five modules and left behind AQP-RPSC (91 dot-call sites into RPS), AQP-VCT (72),
AQP-DSA (31), MTX-AQP (13), AQP-INFO and AQP-BOOT. Every `URCi_` cost preview and every `INFO_`
reader on the AQP surface aborted; `C_Collect` reaches `AQP-RPSC::URCi_*` for its IGNIS
cumulator, so the collect could not mine at all.

**Why no step above finds it, and why `--diff` is actively reassuring.** The source of AQP-RPSC
did not change. Its signature did not change. It names no bumped interface. `_livemodules.py
--diff` reports it **identical to the chain** — and it *is* identical; it is also wired to a
module that no longer exists at that hash. Step 1 says yes, step 2 says yes, and the module is
broken.

**THE REPO ALREADY KNEW ALL OF THIS, AND THAT IS THE MORE USEFUL LESSON.**
`REPL/tools/_dotpin.py` has documented this failure — the mechanism, the two severities, the
exact `hash not blessed` message, the fact that the tree blesses nothing — since **2026-10-02**,
when a pinned `AQP-BOOT` → `KBN` edge wrote the wrong Arweave artwork on mainnet. It is in the
gate. `--upgrade RPS` prints the seven affected modules **in those words**: *"These must be
redeployed IN THE SAME ROUND, not eventually."*

And the gate said `dot-pin: clean` on the commit that shipped the broken round, truthfully:
`--check` asks whether every dot **edge** is **registered**, which it was. It never asked whether
the round being built covered the closure, because nothing connected the registry to round
planning — so the one tool that knew was wired to a question nobody asks while building a round.
It was not run. **A tool that answers only the question it is wired to is silent at the moment it
matters.**

**V39 and V41 hid this rule by accident.** Both redeployed the whole AQP cluster — 17 and 16
modules — so every pin was refreshed as a side effect of being broad. The trap is sprung by a
round being *correctly narrow*, which is what the rest of this document tells you to aim for.

**Close it to FIXPOINT too, and the fixpoint matters: two of PureV43's eight modules are second
order.** Shipping AQP-RPSC to fix its RPS pin makes AQP-FVT's pin to AQP-RPSC stale; shipping
AQP-FVT then makes AQP-EVCT's pin to AQP-FVT stale. A one-pass answer is 6 modules where the
answer is 8, and a round that is one hop from correct is indistinguishable from correct until a
call aborts weeks later.

```bash
python3 REPL/tools/_dotpin.py --upgrade RPS            # one hop: who breaks if RPS ships
python3 REPL/tools/_dotpin.py --closure RPS,AQP-FVT    # the FIXPOINT, in deploy-chain order
python3 REPL/tools/_dotpin.py --cover <round-name>     # does the round contain its own closure?
```

**`--cover` is the one to run, and it is the step that was missing.** It reads the round out of
`_deploybundle.py`, computes the closure of what that round ships, and fails naming every module
left behind.

**CORRECTED 2026-12-01 — `--closure` and `--cover` DID NOT EXIST, for an unknown number of
rounds.** `_dotpin.py` carried only `--upgrade MODULE` and `--check`. This section has been
telling readers to run two flags that returned
`error: unrecognized arguments: --closure`, while calling one of them *"the one to run"* for the
step PureV42 died on. An agent following the procedure literally gets an argparse error at
exactly the point where the alternative is to hand-reason the cascade — which is what PureV42
did. Both flags are now implemented, and the PureV52 round was derived with them.

**And the figure this section used to quote is NOT reproducible — do not treat it as a
regression test.** It read *"run against PureV42 it reports `ships 5 module(s); dot-pin closure
needs 11`"*. Measured: it reports **ships 2 file(s)** and **clean**. The reason is structural
rather than a bug — `round_modules` selects by GREPPING THE TREE for the round's bumped interface
names, and the tree has long since moved to `AcquisitionRewardPerShareV15`, so nothing names V13
any more. **`--cover` is only meaningful for the PENDING round.** Validate it instead with a
synthetic round over the current tree: one shipping `RPS` alone must report **8 files left
behind, two of them second order** (`AQP-EVCT` and `AQP-BOOT`, reached through `AQP-FVT`) —
which is the PureV43 fixpoint case, and the thing a one-pass implementation gets wrong.

**ORDER IS LOAD-BEARING HERE IN A WAY IT IS NOT ELSEWHERE.** A module that lands *before* a round
module it dot-calls pins the **pre-round** hash and is stale on arrival — and the deploy reports
success. Deploy-chain order happens to satisfy every edge, because the deploy chain is itself
dependency-ordered, but check it rather than relying on it; `--cover` asserts it.

**TWO THINGS WILL CONCEAL THIS FROM YOU, and both are worth knowing before the next round.**

- **A `/local` dirtyRead does not run the blessing check.** Measured against the same chain state
  in the same minute: `(ouronet-ns.AQP-RPSC.URCi_Control "CustodiansVault-ps_bB-76OYCJ")` returns
  **SUCCESS** at `preflight=false` and aborts at `preflight=true`. `preflight=false` is what
  `_chainsim.py` uses, and what every simulate button and gas estimator in OuronetUI uses. **A
  green simulation is not evidence against this failure.** Use `preflight=true` with a funded
  `sender` to check a round's effect on CALLS; `_chainsim.py` still answers the different and
  also-necessary question of whether the round COMPILES.
- **A failed Pact transaction is charged its FULL declared gas limit.** The explorer read
  `Gas Used / Limit = 214,317 / 214,317`, which reads like gas exhaustion and is simply what
  *every* failure looks like. It carries **no information** about the cause. Two days went into
  the gas model, which turned out to be exact to the gas, before anyone ran a preflight. When a
  transaction fails with `used == limit`, get the error before forming a theory.

**The permanent fix is not a deploy round.** It is converting the ~400 dot-call sites to `::`
modrefs — which is what `CLAUDE.md`'s module-reference rule has always been for — and `_dotpin.py
--check` already gates against new ones. Until then, every narrow round must run `--cover`.

Measured on V14 after the fix: **98 interface families, zero current interfaces naming a
superseded one**, and the only consumers still on an old version were two dead scratch files
(`REPL/_cov_draft.repl`, `REPL/Kursan/[6.2.8]_AQP-STAKE-GAS.pact`) that nothing loads. The
fixpoint closed at **six** interfaces, and only three interfaces in the whole tree name a schema
object type at all — which is why this is cheap to check and expensive to guess.

**2b. What version does each bumped interface become?** — ASK THE CHAIN. Do not count from the
repo, and do not ask the owner.

The rule is `highest live version + 1`, and the only authority on "highest live" is
`describe-module`. Poll `<Base>V1`, `V2`, `V3` … and take the highest that answers:

```python
reg = <import REPL/tools/_registry.py>
live = [v for v in range(1, 9)
        if (r := reg.rpc(f'(describe-module "ouronet-ns.{base}V{v}")')) and r.get("code")]
target = max(live) + 1
```

**POLL EVERY VERSION, NOT UNTIL THE FIRST MISS.** A probe that stops at the first absent version
reports "nothing is live" the moment `V1` has been superseded and removed from the path it
expects — measured 2026-10-24, a stop-at-first-miss probe returned `-` for all eight AQP
interfaces while `AcquisitionScores` V1, V2 AND V3 were all live.

**WHY THE REPO CANNOT ANSWER THIS.** Commits lag deploys here. The working tree routinely carries
an interface bump that already shipped, so "repo says V2" means nothing about whether the chain
says V1, V2, or V3. On 2026-10-24 this produced a 40-minute false alarm: the repo's V3 was read
against a stale cached "live = V1", concluded as a double-bump, and reported to the owner as a
serious error. Polling showed V1 AND V2 both live, `+1 = V3`, and the repo had been right the
whole time. **Three wrong diagnoses were built on not running this query.**

**3. Map modules to transactions.** `Deploy/MANIFEST.md`'s numbered table says which generated
batch carries which module. Take the batches containing changed modules.

**4. Add what the generator cannot emit.**
  - **Table/schema repairs.** A schema that gains a field leaves every pre-existing row without
    it, and `with-default-read` does NOT cover that (it defaults an absent ROW, not an absent
    FIELD on a present row). That needs a real migration transaction, hand-authored, positioned —
    see `Deploy/2_Init/00_MANUAL_backfill-min-inject.pact` for the shape and the ordering note.
  - **Modules in no deploy chain.** `_deploybundle.py` globs the `deploy-stage0*.repl` loaders;
    AppReads modules load from `modules/APPREADS-OuronetUI.repl` and so appear in NO generated
    batch. `MANIFEST.md` flags them under *"Modules that must redeploy but are in no deploy
    chain"* — carry them into the round by hand or they are silently skipped.

**5. Number the round strictly** into `Deploy/PureVn/`, `01..NN`, with a `README.md` stating
scope, order, and anything that must run at a specific position.

## What MANIFEST.md is, and is not

`Deploy/MANIFEST.md` / `Deploy/1_Pure/` is a **FROM-SCRATCH planner**: a dependency-ordered plan
for building a virgin chain out of all ~79 modules. It has no notion of what is already live and
no upgrade mode. Its 24 transactions are **not** the size of an upgrade round — the 2026-10-23
round was 12, covering 15 modules.

Sending the full 24 is always *correct*, just wasteful (~5M gas redeploying unchanged modules).

## Do not optimise for fewer transactions

The size charge grows as the **seventh power** of transaction size
(`gas_size(S) ≈ 95_225 × (S_KB / 256)^7`, `CLAUDE.md`). Consequences:

- Doubling a transaction's size multiplies its size charge by **128**.
- Small transactions are nearly free. Measured on the V13 round: four small files (104/63/33/29
  KB) cost **~180 gas** in size charges; merged into one 229 KB transaction they would cost
  **~43,300**.
- So **BALANCE matters more than COUNT** — minimise Σ size⁷, not file count. A round with more,
  smaller transactions is usually the cheaper one.

Per-transaction cap is 320,000 bytes, enforced by `_deploybundle.py` and justified by measurement
(`04_RPS.pact` ships at ~316 KB).

## git is not the authority here

`git diff` against HEAD answers "what is uncommitted", which is NOT "what is undeployed". On
2026-10-24 the tree carried **89** modified `.pact` files while only **3** differed from chain in
shape — the rest were comments and formatting on already-live code, with commits simply lagging.

**Never derive a deploy round from `git diff`.** Use `_livemodules.py --diff` plus the interface
grep. The chain is the authority; the repo is the comparison.

## PENDING ARCHITECTURAL FIX — the round simulator must bootstrap from LIVE, not from git

Owner ruling, 2026-10-24, not yet implemented. Recorded here because the current design is the
root cause of a day of false diagnoses and will keep producing them until it is fixed.

> *"The practice copy has to be built from live chain data, not from my git commit. He can
> construct it with `(describe-namespace "ouronet-ns")`, then describe every module and interface
> live, because what's live is what matters for the simulation, not what my git head has or
> hasn't, which might not be actual. So there is an architectural error in how full round
> simulate works."*

**The defect.** `_chaintxsim.py` creates a `git worktree` at `DEFAULT_BASE_COMMIT = "HEAD"` and
then patches in live-fetched content only for files "touched by this round's interfaces". The
premise is that HEAD ≈ what is deployed. **In this repo it is not**: commits lag deploys, so HEAD
was several interface versions behind live — it still declared `IgnisCollectorV3` while the chain
ran V4. The simulator then assembles a hybrid (live code expecting V4 inside a tree that has only
V3) and fails on the seam. Every such failure LOOKS like a defect in the round.

**The fix.** Build the bootstrap from the chain:
1. `(list-modules)` → every module and interface name in the namespace (one call).
2. `describe-module` each → the real deployed source. Cache by module hash — a Pact module hash
   changes on any redeploy, so unchanged modules are never refetched (`_livemodules.py` already
   implements exactly this).
3. Replay the round on top of THAT. No git commit in the path, so nothing can be "behind live".

**And take the namespace FROM THE ROUND, not from a constant.** A deploy file opens with
`(namespace "...")`; that is the namespace the round targets and therefore the one whose live
surface the simulation must be built from. Hardcoding it makes the tool silently wrong for any
round aimed elsewhere.

### Consequence: two simulation modes, not three

Once the full-round replay runs locally against live-built content it has **no request-size
limit** and **no batch seams**, which removes the only reason the middle button existed:

- **`Chain-simulate` becomes obsolete.** It exists solely because a multi-MB round cannot fit the
  node's `/local` cap (~1–2 MB), so it batches — and composition cannot cross a batch boundary.
  Those seams produce failures that are structurally guaranteed and harmless, and on 2026-10-24
  they actively misled the people reading them. It does evaluate ON the node, which is marginally
  higher fidelity; that is not worth a check that cries wolf by design.
- **The remaining two map onto the two DEPLOYMENT modes**, which is why they are both real:

  | Consecutive | what the round is | correct simulation |
  |---|---|---|
  | **off** | independent transactions, any order | each transaction alone against live — COMPLETE for this mode, and unlimited in size since each is its own call |
  | **on** | ordered, each depends on the last | full-round replay — the only thing that can answer it |

  The UI already has the Consecutive checkbox. The simulate control should follow it rather than
  asking the user to know which of three buttons answers their question.

## STEP ZERO — ask the chain what exists. One call.

```bash
python3 REPL/tools/_livesurface.py                 # the whole live surface
python3 REPL/tools/_livesurface.py --round Deploy/PureVn   # audit a round against it
```

`(list-modules)` returns **every module and interface name in `ouronet-ns` in a single call** —
370 names, 100 versioned families, on 2026-10-24. There is nothing to poll name-by-name, no map
to re-point, no cache to go stale. **The names ARE the answer.**

> owner, 2026-10-24: *"the poller getting the live state of the chain is indispensable, it should
> know what modules exist and what interface versions exist … then you Know EXACTLY how to create
> the deploy pipeline"*

Run `--round` before anything else. It mechanically catches the three failures that actually
shipped broken rounds: wrong interface version, a re-sent live interface, and a genesis bundle
(create-table) aimed at a live chain.

**This is not optional diligence, it is the cheapest check available.** The 2026-10-24 round was
declared ready five times by reasoning from the repo. The first time anyone ran the live surface
against it, it returned **12 problems in under a second** — including an interface
(`TalosStageTwo_DemiPadV3`) that a careful hand-audit of the same round had missed minutes
earlier, because hand-audits work from a list of modules you remembered to look at.

## THE CHECKLIST — run every item, in order, every round

Derived the hard way on 2026-10-24: a round was declared ready **five times** and was wrong each
time. Every failure was a different instance of one mistake — trusting a derived artefact instead
of asking the chain. Work down this list; do not skip an item because the last round passed it.

**1. Poll EVERY interface the round declares. Not a subset.**
```bash
# for each `(interface XxxVn` declared by any file in the round:
#   live = [v for v in 1..8 if describe-module "ouronet-ns.XxxVv" answers]
#   required = max(live) + 1
```
The 2026-10-24 round polled the eight AQP interfaces, passed, and shipped **six** wrong ones:
`AqpMtxV1`, `AcquisitionPoolBootV1`, `DispenserV2`, `OUiThirteenV1`, `OUiFourteenV1` and
`TalosStageTwo_ClientThreeV3` (live at V1–V3, so it needed **V4**). Symptom:
`Interface cannot be upgraded: ouronet-ns.<name>`. **A deployed interface can never be re-sent.**

**2. Is this an UPGRADE round or a GENESIS round? They are not the same artefact.**
`Deploy/1_Pure/` is the FROM-SCRATCH bundle and carries `(create-table ...)`. Against a live chain
those abort:
`Error during database operation: Creation of user table ouronet-ns.AQP-ANK_P|T failed because the
table already exists.`
An upgrade round must have create-table stripped for every module whose tables already exist. Do
NOT build an upgrade round by copying `Deploy/1_Pure/` — that was the 2026-10-24 mistake.
`_deploybundle.py`'s round config carries a `"new"` list of modules that are genuinely new on
chain; anything NOT in it is treated as an upgrade. **That list is hand-maintained and goes stale
the moment a round ships** — it still claimed the whole AQP family was unshipped five weeks after
it shipped. Verify against `_livemodules.py --check` before trusting it.

**3. A module whose interface is already live must ship MODULE-ONLY.**
`Deploy/PureV2/26_deploy.pact` states the rule verbatim: *"MODULE-ONLY, and that is forced rather
than chosen … a deployed interface cannot be re-sent or changed. The new reader is therefore
declared in the MODULE and not in the interface: a module may expose MORE than its interface
declares, and may not expose less."* Either strip the interface, or bump it — never re-send it.

**4. Do not copy generated batches wholesale.**
A generated batch packs modules by SIZE, not by what your round changed. `14_deploy.pact` bundles
`00_Demipad` with `00_AQP-SCHEMAS`; Demipad names no AQP interface and had no business in the
round. Trim to exactly the modules the cascade requires.

**5. Expect "no such member" in the per-file simulator. It is not a defect.**
`Simulate all` runs each transaction ALONE against the live chain, so transaction N referencing an
interface that transaction N−1 deploys MUST fail. That seam is structural. Only the whole-round
replay can answer "does this round work" — and only once items 1–4 are clean.

**5a. EVERY SCHEMA FIELD YOU ADD OWES A BACKFILL. NO EXCEPTION.** Owner ruling, 2026-12-01,
and it is canon:

> *"Whenever we add new schemas with new object shape, or a new table that stores a brand new
> object for a given key, we ALWAYS need to update such that the updated key has the object shape
> as if it were created under the latest schema version. ... Everything that exists has to exist
> under the new rules, as if they were created now under the new rules. No exception. It doesn't
> matter how many rows we need to fill, how many transactions we need to do. We need to repair
> shiet after a deploy."*

A Pact schema change does **not** rewrite stored rows. Rows are objects; the upgrade only changes
what the CODE expects. So every field ever added leaves every pre-existing row one key short,
for ever, until something writes it. A table holding two shapes is a permanent tax on every
future reader and one forgotten guard away from a crash.

**Run the scanner. It reads the LATEST schema from the repo and the ROWS from the chain:**

```bash
python3 REPL/tools/_schemadrift.py --probe     # per (table, field), how many rows lack it
python3 REPL/tools/_schemadrift.py --emit      # what each one needs
```

Measured the day it was written: **247 tables, 63 modules, 6 drifted** — and four of the six had
nothing to do with the round being built (`DALOS|GasManagementTable`, `DEMIPAD|T|Properties`,
`DEMIPAD|T|Ledger`, `STOAICO|T|User`). `STOAICO|T|User` is the shape of the problem: 34 rows, of
which **exactly one** carries `last-collected-round`. One row written after the schema moved,
thirty-three before.

**WRITE THE MIGRATION CONDITIONAL.** The three backfills in `Deploy/2_Init/` *were*
unconditional, on a premise that is false — `min-inject`'s header claimed absence *"is the thing
Pact will not let us do on a typed row"*. It is not: read the row as an **untyped** object and
`contains` answers, which is exactly what every guarded reader in RPS already does. A conditional
pass skips rows that already carry the field, so it cannot reset a live value, is
order-independent, and is safe to re-send for ever. All three were rewritten this way on
2026-12-01 — and, under §7.24, rewritten as top-level blocks rather than calls into module
functions that no longer exist.
`Deploy/PureV52/15_MANUAL_backfill-dominance-fields.pact` is the shape to copy; see
DEFECT-LEDGER 8.58 and 8.59.

**AND KEEP THE GUARDS.** They are not an alternative to the backfill, they are what makes the
window between the module deploy and the migration safe — without them the migration's own read
of an un-migrated row faults. `min-inject` had no guards, so its un-migrated lanes were
*unusable* until the pass ran. Guards make the deploy safe; the backfill ends the mixed state.

**5b. A HAND-AUTHORED STEP IS THE ONE FILE IN `Deploy/` NOTHING CHECKS — so three rules.**
`_deploybundle.py --check` diffs the GENERATED batches against their sources byte for byte. It
cannot say anything at all about a `*_MANUAL_*.pact`, because those are hand-written exec code,
which is the whole reason they exist. The node is the only other thing that would notice a
mistake, and it notices during the deploy. `REPL/tools/_manualcalls.py --check` is now fatal in
the gate and resolves every symbol such a step names; it caught two faults in one round.

- **NO `read-msg`. EVER.** Owner ruling, 2026-12-01:

  > *"we should try not to use such `(read-msg ...` constructors in deploy pipelines, it busts
  > everything, since id need to add a payload to a specific step, and this isnt supported by
  > the UI"*

  A deploy UI sends a **file**. Attaching a distinct data payload to ONE numbered step of a
  seventeen-step round is not something it offers, so a `read-msg` does not make a step
  configurable — it makes it **unsendable**. `PureV52/13` carried
  `(read-msg "native-vesta-id")` on the reasoning that the id depends on the block the boot ran
  in; true, and beside the point, because the boot ran months ago and the id is a fact to look
  up. Hard-code it, and say in the header where the value came from.

- **DECLARE THE NAMESPACE ONCE, THEN DROP THE PREFIX.** Owner, same day: *"if we already declare
  ouronet-ns at the top of transaction we dont need to use it every time later on."*
  `(namespace "ouronet-ns")` opens the step; `TS01-C1.DPTF|C_Issue`, `DSP.VESTA-FORGE|CONDUIT`
  and `(keys RPS.FVT|T|RPS|Global)` all resolve bare after it — verified in the REPL for defun
  calls, defconst values, `keys`, `update`, `acquire-module-admin` and `create-table`.
  *One exception to know about:* the gas station's Case-1 whitelist matches on the literal text
  `(ouronet-ns.TS` / `(ouronet-ns.DSP`, so a **single-form** step that wants the station must
  keep the prefix. No manual step in this round is station-payable anyway — they all have two or
  more top-level forms, which fails all three cases.

- **A `defconst` IS NOT A `defun`, AND THE NEIGHBOURS WILL LOOK IDENTICAL.** From `PureV52/13`:

  ```pact
  (dispenser:string (DSP.GOV|DSP1|SC_NAME))     ;; defun    -- parens REQUIRED
  (conduit:string    DSP.VESTA-FORGE|CONDUIT)   ;; defconst -- parens FATAL
  ```

  Two adjacent lines, same module, opposite rule, and nothing about the name says which. Applied,
  a `defconst` gives `Cannot apply value to a non-closure` — reproduced against mainnet both
  ways. The REPL rehearsal had it right because it was typed independently, which is the point:
  **a fixture that reconstructs a deploy step tests the reconstruction** (§7.24).

**5c. A TRANSACTION IS ATOMIC, so "drop the line that fails and re-send the rest" is not advice
anyone can take.** `PureV52/13`'s header said exactly that about three `VST|C_Create*Link` calls.
All three links already existed on the target token, so the first one would have aborted the
whole transaction — including the three token issuances above it. There is never a partial
result to resume from. **Make the step idempotent instead**: guard each call with the existence
test the module already exposes (`(if (= bar (DPTF.UR_Sleeping native)) …)`), which is what the
rehearsal did and the artefact did not.

**5d. PROBING A GUESSED ID IS NOT A MEASUREMENT, AND A CONTROL DOES NOT MAKE IT ONE.**
`PureV52/13` and the round README both asserted — as measurements, with a live control — that
native VESTA and the VestaMaker vault did not exist. Both were lookups against ids that do not
exist: the ticker is `VST`, not `VESTA`, and `VestaMakerVault-u-w**S**Z6…` carries a capital S
where the real id has the digit `5`. A control proves the probe can see *something*; it never
proves the id you asked about is the id that exists, and three readers agreeing about an absent
string agree about nothing. **Enumerate with `keys` when the question is "does this exist".**

**6. Table/schema repairs are transactions, and A TRANSACTION IS ALL THEY MAY BE.**
A schema that gains a field leaves pre-existing rows without it, and `with-default-read` does not
cover that (it defaults an absent ROW, not an absent FIELD on a present row). Write the migration
as its own file, place it in the sequence, and state the ordering constraint in its header.

**IT IS NEVER A MODULE FUNCTION.** `StoicSyntax-Prefixes.md` §7.24 — owner ruling 2026-11-10,
**re-ruled 2026-12-01**:

> *"migrating/backfilling must not be done by writing functions. because these function remain
> there forever filling the module space up, being useless afterwards. Instead migration always is
> done by aquiring module admin, and writing directly at the table level whatever there is that
> needs writing. this is cannon, this is how it needs to be done. because thats a one time fix,
> and we dont need to waste module space for this."*

Pact cannot remove a definition from a deployed module, so a one-shot written as a `defun` is
permanent dead surface and costs a full module redeploy to retire. Five were found and deleted on
2026-12-01, **14,811 bytes**, of which **7,292 came out of `04_RPS.pact` — the largest transaction
in the round being built.** Deleting dead migrations bought more headroom there than any
optimisation attempted on that file. Enforced by `REPL/tools/_fixupcanon.py --check`, fatal in the
gate; the form to copy is in §7.24 and in
`Deploy/PureV52/15_MANUAL_backfill-dominance-fields.pact`.

**CONFIRM A MIGRATION IS SPENT BEFORE DELETING IT.** Ask the chain, not the deploy history:
`_schemadrift.py --probe` reports, per (table, field), how many live rows lack it. Zero means the
pass has nothing left to do. Deleting one that had *not* run strands those rows for ever, because
the only way back is another module deploy.

**TWO CORRECTIONS TO WHAT THIS SECTION USED TO SAY, both of which made these passes worse:**

- It said a migration *"cannot be tested in the REPL — the harness builds tables fresh from the
  current schema, so a row that predates a field is not constructible there."* **It is
  constructible**, in three steps: deploy the module with the OLD schema, insert, redeploy with
  the NEW one. Pact does not rewrite stored rows on upgrade — which is this whole section's
  premise — so what comes out is genuinely short a key.
  `REPL/modules/MIGRATION-CANON.repl` does exactly that over 383 rows and measures all four
  reading idioms against one. The belief that it was untestable is most of why these passes
  shipped untested.
- It said *"Pact will not let a migration ask whether a typed field is absent, so it writes the
  default **unconditionally**"*, and drew the right conclusion from a false premise (that
  re-running V14's `AA_MigrateStreamEligible` would silently **UN**-latch). **Absence can be
  tested:** read the row as an UNTYPED object and `contains` answers. So write the pass
  **conditional**, and the destructiveness goes away instead of being documented. `MC-19` moves a
  value off its default *first* and then re-runs the pass, which is an assertion where this used
  to be a warning.

Measured, so the budget is not guessed: 383 rows of a faithful twin of `FVT|RPS|User` cost
**62,676** gas cold and **89,511** on a re-run — the re-run is *dearer*, because the migrated rows
are bigger and the reads dominate. "It reports zero" is a correctness property, not a saving.

**7. Does the round add a PRICED op? Then IGNIS ships too.** `UC_IgnisComponents` is
`(at op-key IG|COMPONENTS)` and its own doc says it **"fails fast on an unknown op"** — so a new
`C_`/`CC_` with a new price key aborts on the price lookup until `02_IGNIS.pact` is redeployed with
that key. Easy to miss because it is a Stage-1 module in an otherwise Stage-2 round. The inverse is
also true and is why V13 did NOT need IGNIS: an op that bills through an EXISTING key
(`C_SetMinInjectAmount` → `URCi_ToggleRewardLink`) adds no key and needs no IGNIS deploy.

**8. Is the round TIGHTENING an existing gate? Then it breaks existing fixtures, and `Z.repl`
cannot see it.** A new precondition on a working entrypoint means no existing test can call it any
more. V14 added a stream-eligibility gate to `C_InjectStream`; **`Z.repl` stayed green at 1,068
assertions** because it loads none of the three suites that stream. Only `_gate.py` runs them.

**The failure signature is what matters, because it does not look like a failure:** the two broken
suites reported **`BROKEN` with a failure count of ZERO**. A load-time abort is not an assertion
failure, so the gate's per-suite detail section was EMPTY for both. Reading the summary table's
`fail` column alone looks like noise. **`BROKEN` is the column that decides; the fail count is
not.** Expect to fix fixtures, not code — and expect the fix to be ordering-sensitive if the new
gate scans (lock the member before the container).

**9. A byte-cap conflict is a DESIGN smell before it is a budget problem.** `_deploybundle.py` caps
emitted transactions at 320,000 bytes, and **a single module cannot be split across
transactions** — so raising `HEADER_RESERVE` does nothing. When V14's `stream-eligible` field
pushed `04_RPS.pact` to 321,970 bytes, the two options were "raise the cap" or "move the field".
**The cap stayed.** The tool's own comment says the repo does not know what binds first at this
size and warns that *two points fit any curve*; CLAUDE.md records the linear extrapolation that
would have produced 100,000,000-gas transactions. Moving the field to `FVT|Schema` fit **and** was
the better design — eligibility is a property of the vault, not of one reward lane — and it deleted
a cross-module hop. Try relocation before you touch a safety parameter you cannot justify moving.

**9a. DOES THE ROUND ADD A MODULE WITH AN `XE_` BEHIND `P|UEV_IMC`? THEN IT OWES AN IMC
REGISTRATION, AND NOTHING IN THE GATE WILL TELL YOU.** Added 2026-12-01 after PureV52 was
declared ready without one; see DEFECT-LEDGER 8.57.

A module's imported-policy list DEFAULTS to its own `SECURE` guard alone, so a caller from another
module is refused until `TARGET.P|A_AddIMP(create-capability-guard (CALLER.SECURE))` has run. The
caller's `P|A_Define` usually contains that line — **but a `defun` is not a call.** On this chain
the thing that calls `P|A_Define` for the AQP family is `AQP-BOOT::C_Step0_WireImcAndGovernor`, a
ONE-SHOT bootstrap that already ran, years of rounds ago, when the new module did not exist.

**The REPL replays that bootstrap from scratch every run, so it is always green.** A from-scratch
chain wires it correctly and an UPGRADED chain does not — exactly the two-worlds blind spot
`_livetables.py` exists to close for `create-table`, and which nothing closed for IMC.

```bash
python3 REPL/tools/_impdiff.py                      # intended composition, by target
python3 REPL/tools/_impdiff.py --repl OUT.repl      # write a probe that DUMPS a live snapshot
python3 REPL/tools/_impdiff.py --live SNAP --emit   # the delta, as Pact forms to send
```

Send the **delta**, not a whole `P|A_Define` replay — `Deploy/2_Init/02_init.pact`'s header gives
the reason. And make it load-bearing in a suite by REMOVING the guard and asserting the `XE_` is
then refused; asserting only that the guard is present restates the fixture.

**10. Verify with `_gate.py`, then the round simulator. In that order.**
```bash
python3 REPL/tools/_gate.py                                   # the gate. not Z.repl
python3 REPL/tools/_livesandbox.py --round Deploy/PureVn       # whole-round replay vs LIVE source
python3 REPL/tools/_deploybundle.py --check                    # Deploy/ matches sources byte for byte
```
### Cutting the round folder — use the tool, the three steps are a footgun

`_deploybundle.py` has ONE output directory, `Deploy/1_Pure`, and **no `--out`**. So cutting
`Deploy/PureVn/` is three steps, and the middle one is the only one anybody remembers:

1. `--round NAME --round-folder DIR --write` → writes the ROUND's N files into
   `Deploy/1_Pure/01..NN`, **overwriting the from-scratch chain that lives there**, and writes
   `Deploy/MANIFEST.md` as the round plan.
2. copy `01..NN` into the round folder, and `MANIFEST.md` → `DIR/MANIFEST-round.md`.
3. plain `--write` → puts `Deploy/1_Pure` **back** to the 26-transaction from-scratch chain,
   which is what `--check`, and therefore the gate, compares against.

**Skip step 3 and the gate goes red with a misleading message** — *"Deploy/ does not match the
sovereign sources byte for byte"*, listing ten STALE files that are not stale at all: they are the
round's, sitting in the from-scratch chain's slots. Done by hand on 2026-12-01, twice, by the same
person inside one hour.

```bash
python3 REPL/tools/_cutround.py 2026-12-v52-vesta-forge Deploy/PureV52     # all three steps
python3 REPL/tools/_cutround.py --check-pending                            # verify, gate-fatal
```

`--check-pending` closes the gap this paragraph used to describe in prose: `_deploybundle.py
--check` does **not** look inside `Deploy/PureVn/`, so a regenerated `1_Pure` leaves hand-copied
round files stale and nothing says so. It regenerates the round into `1_Pure`, diffs the round
folder **byte for byte**, and restores `1_Pure` in a `finally`. Seven seconds, fatal in the gate.
Its `PENDING` list carries the in-flight rounds; **drop an entry when the round ships**, because a
sealed round's folder is a historical artefact and re-cutting it would rewrite what was actually
sent.

## AFTER THE ROUND LANDS — four artefacts, four different authorities

Added 2026-10-25, because this was the one part of the process nobody could state from memory, and
because **three of these four can agree with each other while all being wrong.**

```
   THE CHAIN                        <- the only authority. "DEPLOYED CODE WINS."
      |  _registry.py --probe        (network; reads describe-module)
      v
   Deploy/OURONET-REGISTRY.json     <- the artefact
      |
      +-- _registrylive.py --record  asks the chain "is this STILL true?" and writes
      |                              ...livecheck.json = A DATE.  Does NOT regenerate.
      |
      |  npm run build (= sync + tsc) in packages/talos-registry
      v
   @ouronet/talos-registry          <- bundles a COPY of the artefact
      |  npm publish  ->  bump the dep in the consumer's package.json
      v
   OuronetUI / ouronet-core / Pythia
```

**Why nothing catches this on its own.** `_pkgsync.py` here and `sync-registry.mjs` in the package
both diff the artefact against **the package's bundled copy of itself**. Neither asks the chain. So
after a deploy the artefact just sits there, **both guards report "in sync"**, and every consumer
validates against a surface that no longer exists — confidently, which is the dangerous part.
`_registrylive.py` is the only thing that asks the chain, and it **cannot join the gate because the
gate must run offline.** That is why this is a manual list and not a check.

**`--record` writes a DATE, not DATA.** It is a verifier. The regenerator is `--probe`. Conflating
the two is the specific misunderstanding this section exists to kill: *"run the scripts"* sounds
like one action and is two different jobs — *re-read the chain*, then *re-confirm the snapshot*.

**Publishing is required when the consumer pins a VERSION rather than a path.** OuronetUI carries
`"@ouronet/talos-registry": "2.3.0"` installed as a real directory in `node_modules`, not a
workspace symlink — so a local `npm run build` changes nothing for the UI until the package is
published and the dep raised.

```bash
python3 REPL/tools/_registry.py --probe          # 1. re-read the chain (the regeneration)
python3 REPL/tools/_registrylive.py --record     # 2. re-confirm it (the date the gate prints)
python3 REPL/tools/_liveinterfaces.py --probe    # 3. the round's interfaces are now LIVE
python3 REPL/tools/_livemodules.py --probe       # 4. refresh the deployed-source cache
python3 REPL/tools/_liveinterfaces.py --seal     # 5. record that the round SHIPPED
cd ../../_libs/ouronet-libs/packages/talos-registry
npm run build && npm test                        # 6. sync + tsc, then the builder-arity tests
#    -> bump version, publish, raise the dep in the consumer
python3 REPL/tools/_uiregistry.py --fix          # 7. does the BROWSER have it? patch local dev
python3 REPL/tools/_elitedrift.py --verify       # 8. did any account's Elite deb go stale?
python3 REPL/tools/_gate.py                      # 9. confirm
```

**STEP 8 EXISTS BECAUSE NO OFFLINE TOOL CAN ANSWER IT.** `_eliterule.py` is gate-fatal and proves
the SOURCE cannot violate the Elite-total rule — *"if an operation modifies the amount of total
elite auryn on an account, it must trigger elite account update and with it the update of
scores"* (owner, 2026-12-25). That is a different question from whether the CHAIN already does:
a door fixed today says nothing about a row a door broke last month, and the stored
`elite-total` added in PureV81 is a derived value, so it is reconcilable and therefore worth
reconciling.

It sweeps every account, compares the stored total against the seven-bucket walk and the stored
deb against the derived one, and — **this is the part that makes an empty result mean
something** — `--verify` re-runs the predicate at ±1,000,000 and reports how many accounts MOVE.
A clean sweep from a predicate that cannot fire is indistinguishable from a clean chain. Measured
2026-12-26: 226 standard accounts, 0 drifted, +1M moves 226 and −1M moves 220.

**When it reports drift, the repair is `Deploy/PureV81/17_MANUAL_backfill-elite-totals.pact`** —
re-sent as-is. It is self-computing and idempotent, writes only where the stored value disagrees,
and a second run performs zero writes. It is deliberately NOT a module function (StoicSyntax
7.24), so re-running it costs a transaction rather than a deploy round.

**It is not fatal and must not become so.** Like `_mocknet.py`, the obligation belongs to the ACT
that needs the evidence: it asks the network, so it cannot join the gate, and a non-zero exit here
means *go fix the chain*, not *the tree is wrong*.

**STEP 7 IS THE ONE THAT WAS MISSING, AND A USER FOUND IT RATHER THAN A TEST.** On 2026-12-05
someone pressed "set an agency cover name" and the UI crashed:

```
Unknown entrypoint "TS02-C3.AQP-DSA|C_SetAgencyAdminName".
It is not in surface 82e32361b330202c
```

The function was fine — live since **PureV60**. The browser was validating against the **PureV57**
surface, two days and four rounds old, because step 6's *"publish, raise the dep"* is prose and
prose does not run. Four rounds had shipped through that gap; `C_IssueScoreFromLatchedTemplate`
and `A_RepairLanePot` were sitting in it too, waiting for the next button.

**No check in this repo could see it**, and that is the structural point. `_pkgsync.py` compares
the package to `Deploy/OURONET-REGISTRY.json` — two artefacts that were perfectly consistent with
each other **at the old surface**. The chain of custody runs

```
chain -> Deploy/OURONET-REGISTRY.json -> _libs package -> npm -> app node_modules -> browser
         [gated]                         [gated]          ^^^^^^^^^^^^^^^^^^^^^^ nothing
```

and every guard lived on the left of the break. `_uiregistry.py` walks it to the right-hand end,
**discovers** consumers rather than listing them (it found `MonkeyOuronetUI`, which nobody had
thought to check), and reports the surface each one would actually validate against.

It patches `node_modules` for local dev and **says so** — that is wiped by the next
`npm install`. The durable fix is still publish + pin bump via `/wasp:cross-pollinate`; what
changed is that the gap is now visible in one command instead of surfacing as a crash.

### Step 5 is not bookkeeping — it is what stops the gate lying in BOTH directions

**Added 2026-11-18, after V28, and the same state had already misled a session once.** When a
round ships, every interface it emitted is on chain. `_liveinterfaces.py --check` takes the
HIGHEST-numbered `Deploy/PureV*/` as the round about to reach mainnet, so from the moment the
deploy lands it reports every one of them as `EMITTED BUT LIVE` and the gate is **red until the
next round is cut**. V27 was sitting in exactly that state at the start of the V28 session, and
it was read as a blocker on work that was in fact already live.

The obvious repair — treat "every emitted interface is live" as "shipped" — is the one that must
not be made. That state is **indistinguishable from the defect the tool exists to catch**: a
freshly cut round in which the version bumps were forgotten also has every emitted interface
already live, and also aborts at transaction 01. Inferring "shipped" would hide the V26 outage
inside the fix for its own after-image.

So the tool refuses to guess. It stays red, prints both readings, and prints the evidence that
separates them — whether the round's own **module bodies** are on chain, per module, read from
`Deploy/LIVE-MODULES.json`. A shipped round has them; a forgotten-bump round does not. Then
`--seal` writes `Deploy/PureVn/SHIPPED.json`, and **refuses unless the chain agrees** on both
halves: every emitted interface live, and every module carrying every name the round's own emitted
files declare. A seal is a record, not a claim — a hand-written one is the same unverified
assumption about the chain that caused V26.

`--check` then skips a sealed round and reports *no pending round*. It does **not** fall back to
the round below, which is live by construction and would be red forever.

Step 1 is also what clears a **preview-pairing** failure whose cause is live-chain state: a round
that adds an `INFO_` reader for an entrypoint shipped previewless by the PREVIOUS round cannot make
that gate line green until it deploys. Do not paper over it with a `PREVIEW_EXEMPT` entry — an
exemption written for a transient condition outlives it and becomes a standing excuse bound to a
`(file, function)` pair. If you need to see the rest of the gate, add the exemption and revert it
**in the same command**.

## The `"new"` list in `_deploybundle.py` — check it, every round

`ROUNDS[<round>]["new"]` names modules that are genuinely NEW on chain. Those keep their
`(create-table ...)` calls; everything else is treated as an upgrade and has them stripped.
Default mode is already `upgrade` — **this list is the only thing that overrides it.**

On 2026-10-24 the active round (`2026-09-full`, `DEFAULT_ROUND`) still read:

```python
"new": ["/03_AQP/", "04_AQP-BOOT.pact"],   # "Owner confirmed 2026-09-18: none of the AQP family is live"
```

The AQP family shipped weeks later. Nobody re-pointed the list, so the planner emitted
create-tables for a family whose tables exist, and transaction 1 died on
`Creation of user table ouronet-ns.AQP-ANK_P|T failed because the table already exists`.

**Two traps here, both cost time on the day:**

1. **`ROUNDS` holds several rounds.** The first fix edited `2026-09-aqp`'s list while
   `DEFAULT_ROUND = "2026-09-full"` — the output did not change and the edit looked ineffective.
   Check `DEFAULT_ROUND` before editing, or pass `--round` explicitly.
2. **"Is it live?" has an authoritative answer.** `_livesurface.py` answers it in one call. A name
   belongs in `"new"` only if the live surface does not already contain it.

Verify after regenerating — it is one command and it is unambiguous:
```bash
grep -c "^(create-table" Deploy/1_Pure/<batch>_deploy.pact      # upgrade round -> 0
```

## A hand `create-table` needs `acquire-module-admin`, not just the admin signature

**Learned the hard way on 2026-11-25, sending V44.** `Deploy/PureV44/99_create_tables.pact`
carried three `create-table` forms and the correct governance signature, and failed anyway. The
owner found it: the file must begin with

```pact
(acquire-module-admin ouronet-ns.RPS)
```

In Pact 5 module admin is **not granted implicitly by holding the governance keyset** — it is
acquired explicitly, once, and then holds for the rest of the transaction. **One acquire covers
every table of that module**; it is per MODULE, not per table.

Why this is worth a section rather than a line: **signing correctly and omitting the call fails
exactly like not signing at all.** There is no separate message pointing at the missing acquire,
so the natural reading of the failure is "wrong key" and the next hour goes into the keyset. It
does not arise in a from-scratch round, because `Deploy/1_Pure/` creates the tables inside the
same transaction that deploys the module, where admin is already held. It arises only in the
case this document exists for: **a new table added to a module that is already live**, which is
exactly when a hand transaction is required at all.

## MODULE-ONLY: when an interface is already live

A deployed interface can never be re-sent (`Interface cannot be upgraded`). If a round ships a
module whose interface is live AND unchanged, strip the interface and ship the module alone —
a module may expose MORE than its interface declares, and may not expose less. If the interface
itself changed, bump it instead. `Deploy/PureV13/11_deploy.pact` and `12_deploy.pact` (the two
AppReads pages) are the worked example; `Deploy/PureV2/26_deploy.pact` is the original statement
of the rule.

## Never cache "what is live" — the 2026-10-24 lesson, in one rule

`_chaintxsim.py` carried a hardcoded `NEW_TO_OLD` map answering "for this repo name, what is the
live name?". It was written during the PureV10 round, when the repo was one version ahead of the
chain. **PureV10 then shipped**, every "new" name became live, and nothing re-pointed the map —
so the tool fetched **one-version-old source for most of the tree** and spliced it into a round
built against the current one.

Measured that day: `IgnisCollectorV4`, `OuronetDalosV3`, `DemiourgosPactTrueFungibleV3` and all
eight AQP interfaces were live under their "new" names while the map still named the older one.

**Why it was so expensive.** It did not fail loudly. It returned real, valid Pact source — just
the wrong vintage — so the failures looked like genuine defects in the round and pointed at
plausible culprits. Three wrong diagnoses were built and reported before anyone ran
`describe-module`: a module that merely shared a transaction, then a "malformed splice", then an
imagined double-bump that was escalated to the owner as a serious error. **The round was correct
the entire time.**

**The rule:** a cached answer to "what is live" is wrong by construction. It is written when the
repo is ahead of the chain, and it goes stale at the exact moment it is next needed — the deploy.
Resolve by asking: if the repo's own name answers `describe-module`, that IS live; only walk down
versions if it does not. Fixed in `resolve_live_iface()`; the map remains only as a fallback.

**Generalise it:** anything in this tree that hardcodes a belief about chain state is a latent
version of this bug. The chain is cheap to ask — a handful of `describe-module` calls — and it
cannot rot.

## Known drift NOT owned by any round (2026-10-24)

`_livemodules.py --diff` reports `BLOODSHED-C/E/L/R/SETS` and `NOSFERATU` differing from chain:
the deployed copies carry pre-StoicSyntax names (`CommonLink`, `OrderMultiplier`, `N`,
`NosferatuSpawner`) while the repo carries the renamed ones (`UC_CommonLink`,
`UCv_OrderMultiplier`, `A_Fix01`…). This is CITIZEN code, predates the 2026-10-23 round, and is
in no deploy pipeline. Flagged so it is not mistaken for round damage — it needs its own round.
