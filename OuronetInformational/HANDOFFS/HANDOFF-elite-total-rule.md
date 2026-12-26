# HANDOFF — THE ELITE-TOTAL RULE, and closing every path that breaks it

**Status: DESIGN + IN PROGRESS. Opened 2026-12-25 on an owner ruling.**
Read this before touching any Elite-Auryn path, any `ELITE|` door on `TS02-C4`, or any
`UEV_IzNotEliteAuryn` / `UEV_NoEliteAuryn` / `UEV_NoEliteRbt` guard.

## 1. THE RULE, from the owner, verbatim

> *"The functions that end up modifying total elite auryn amount of an ouronet account it
> operated on or with, must trigger the Deb update, and therefore the score update. This is the
> master rule that must be kept, otherwise Deb doesn't update properly and scores go stale. So
> for example freezing elite auryn on the spot doesn't modify the amount of total elite auryn.
> But freezing with a destination does. This must be the rule that must be observed, and must be
> verified across all surfaces that modify total elite auryn amounts."*

And the authorisation for the work below (2026-12-25):

> *"Yes we need to close all possible ways this rule isn't applied properly. I gave you the rule,
> what needs to happen, we have to guard all the code to enforce this for true and
> ortofungibles."*

## 2. WHY THE FREEZE DISTINCTION NEEDS NO SPECIAL CASE

`ELITE::URC_EliteAurynzSupply` (`07_ELITE.pact`, ~:321) is the SUM of **six** per-account
supplies — `ea`, `fea`, `rea` (DPTF) and `vea`, `sea`, `hea` (DPOF), each skipped when its id is
BAR. So:

- a move **between two buckets of one account** cancels inside that sum — the total is unchanged
  **arithmetically**, not because anyone remembered to exempt it. This is the owner's *"freezing
  on the spot"*;
- a move that changes any bucket **without an offsetting change in another bucket of the same
  account** changes the total. This is *"freezing with a destination"*;
- mint and burn change it with no counterparty at all.

**So the rule reduces to one mechanical test**, and that is what every check below is built on:
*does this op change a per-account bucket supply without an offsetting change in another bucket
of the same account?*

## 3. THE MEASUREMENT THAT SHOWS THE SHAPE OF THE GAP

Reverse call graph over all 113 `.pact` files in `1_SOVEREIGN/` + `2_CITIZEN/` — 7,406
definitions, 20,843 edges — from the **only** write primitives up to every entrypoint:

| | |
|---|---|
| DPTF per-account supply writer | `05_DPTF.pact:3081 XI_UpdateBalance` — the ONLY one, reached only from `XB_DebitTrueFungible` (:3047) and `XB_CreditTrueFungible` (:3064) |
| DPOF per-account supply writer | `06_DPOF.pact:2973 XI_UpdateAccountSupply` — the ONLY one, reached from `XI_DebitNonces`/`XI_CreditNonces`/`XI_TransferWholeNonces` |
| tier writer | `DALOS::XE_UpdateElite` (`01_DALOS.pact:1861`) — the ONLY writer of the `elite` column, and therefore of `deb`. Three call sites: `09_TFT.pact:1585`, `07_ELITE.pact:459`, `:480`+`:484` |
| resettle | `06_TS02-C4.pact:422 XI_ResettleIfDebMoved` + `:459 ELITE|C_ResettleScores` — **nothing outside that file reaches either** |

Reverse-BFS counts, which are the finding in one line:

```
 956 functions can change a per-account supply        (max depth 10)
 431 functions can reach the tier writer              (max depth 11)
  17 functions can reach the resettle                 (max depth  1)
```

**Depth 1 means: only TS02-C4's own doors.** V80 built the orchestration for the DPTF *client*
doors and nothing else reaches it. That asymmetry IS the gap — not a forgotten op.

## 4. CHAIN STATE WHEN THE WORK STARTED — clean, which is why this is pre-emptive

Probed 2026-12-25 against `node2.stoachain.com`:

| | |
|---|---|
| `ea` `ELITEAURYN-8Nh-JO8JO4F5` | supply **474,464.82** · 221 of 226 standard accounts hold some |
| `fea` `F|ELITEAURYN-8ZLws7IkbT7x` | supply **600** · 1 holder |
| `vea` `V|ELITEAURYN-8Nh-JO8JO4F5` | token EXISTS, supply **0**, **nonces-used 0** |
| `rea` / `sea` / `hea` | **BAR** |
| `ELITE.UR_OrchestrationLive` | **true** — the 14 V80 guards are armed |

**Drift: ZERO, twice over.**

```
226 standard accounts (URH_02|RichList), URC_DebWouldMove a 0.0   -> 0 drifted
221 accounts holding the 1,437 SCR|T|UserScore rows               -> 0 drifted, 0 failed batches
```

Non-vacuity proven before believing the zero: the same predicate at **+1,000,000** fires on
**226** accounts and at **−1,000,000** on **220** (six are already at the floor).

Coverage is complete for every account whose deb matters: the rich list accounts for 473,339.60
of the 474,464.82 native supply; the remaining **1,125.22** sits on smart accounts, which carry
no deb and no scores and which the tier updater deliberately skips
(`09_TFT.pact:1565 XI_DynamicUpdateEliteAccount`).

**LATENCY IS NOT SAFETY, and the labels matter.** `vea` nonces-used = 0 *proves* Elite-Auryn has
never been vested, and VST links are immutable, so BAR means never created. The doors below are
open; nothing has walked through them. That is why this is a fix-before-exposure job and why no
repair transaction is owed today — but one `VST|C_CreateVestingLink`-era flip or one vest makes
several of them live in a single transaction.

## 5. THE GAPS

### Confirmed by reading the source, line by line

**G1 — `ELITE|C_Mint` / `ELITE|C_Burn` update NOTHING.** `06_TS02-C4.pact:576` / `:602`. They
call `DPTF::C_Mint`/`C_Burn`, and `05_DPTF.pact` contains **one** occurrence of the string
"Elite" in the whole file (an unrelated dispo read). So no tier leg exists anywhere in their
tree, `deb-before == deb-after` always, and `XI_ResettleIfDebMoved` at `:594`/`:622` is a
tautology. The generic twins are refused, so **minting or burning Elite-Auryn updates neither
tier nor scores on any path in the system.** `ea` supply is 474k; this is the live mint path.

**G2 — `ELITE|C_Wipe` / `C_WipeSlim` have the two lines inverted.** `:647` resettle before `:649`
tier; `:673` before `:675`. The gate compares a stored `deb` against itself, so it can never
fire. `ELITE|C_UpdateEliteAccount` (`:729` then `:733`) has it the right way round, which is the
proof the inversion is accidental. **Checked mechanically against all 16 resettle sites: these
are the only two.**

**G3 — `TS02-C4` has ZERO DPOF doors.** `V|ELITEAURYN` is live and `URC_IzIdEA` recognises it
(verified on chain: `true`). All eleven `DPOF|*` doors on `02_TS01-C1.pact:1578-1804` accept it —
`C_AddQuantity` (:1578), `C_Burn` (:1595) and `C_Mint` (:1612) update neither tier nor scores;
the other eight update the tier inline and never resettle. **The entire ortofungible half of the
Elite class has no orchestrated twin anywhere in the tree.**

**G4 — VST writes a WRONG tier, not merely a stale one.** `11_VST.pact` contains **zero** Elite
references. The tier is only ever recomputed as a side effect of a `TFT::C_*` leg, so when a DPOF
leg lands *after* the TFT leg the stored tier is derived from an intermediate balance and is
never corrected. `C_Vest` (`:2446`), read verbatim:

```pact
;;1] VST|SC_NAME mints the DPOF Vested Token          <- smart account, tier updater skips it
;;2] (ref-TFT::C_Transfer patron executor VST|SC_NAME dptf amount true)   <- TIER WRITTEN HERE
;;3] (ref-DPOF::C_Transfer patron VST|SC_NAME target-account dpof-id …)   <- raw core, no leg
```

Leg 2 writes the tier at the instant the executor has given up `ea` and not yet received `vea`.
Leg 3 never corrects it. So a **self-vest** — net zero under the rule, no update owed — stores a
tier **understated by the full amount**. `C_Unvest` is the mirror and **overstates**, which is an
account earning above its entitlement: the direction the owner's ruling names first. The
`target-account` is never updated at all. Same shape in `C_Sleep` (:2551), `C_Hibernate` (:2650)
and `XIv_MergeNonces` (:2091).

**G5 — `ATS|C_VestedCoil` / `C_VestedCurl` are unguarded.** `03_TS01-C2.pact:978` / `:1014`. The
five `UEV_NoEliteRbt` guards sit at `:932`, `:959`, `:1120`, `:1170`, `:1230` and these two have
none. On `EliteAuryndex-O136CBn22ncY` the cold rbt **is** `ELITEAURYN`, so the pair of legs
(`ATSU::C_Coil` then `VST::C_Vest`) mints Elite-Auryn to the executor and vests it to an
arbitrary target. Inherits G4.

**G6 — VST repurpose helpers.** `XI_RepurposeOrtoFungible` (`11_VST.pact:2054`) wipes a nonce off
`repurpose-from` and re-mints to `repurpose-to` with raw DPOF calls — **no tier leg on either
side**. `XI_RepurposeTrueFungible` (`:2025`) wipes via `DPTF::C_Wipe` (no tier leg — the one at
`02_TS01-C1.pact:1181` is on the *Talos* door, not the core) and only credits the destination via
`TFT::C_Transfer` (`:2047`), so **`repurpose-from` keeps the tier of a balance it no longer
holds**. `fea` supply is 600, so `C_RepurposeFrozen` is funded.

**G7 — total-changing VST ops with no resettle.** `C_Freeze` with `freeze-output ≠ executor`
(`:2277`) — *the owner's own example, and the live case*; `C_Bless` (`:2396`), which moves
Elite-Auryn to a sibling that is **not one of the six buckets**, i.e. a one-way removal from the
total with no `C_Unbless`; `C_Awake` (`:2689`), where `hibernating-fee` is burned so the total
drops by the fee. Tier is correct in all three; nothing resettles.

**G8 — `DALOS|C_UpdateEliteAccountSquared` has no twin.** `02_TS01-C1.pact:536` rewrites **two**
accounts' `deb` rows permissionlessly with no resettle. `C_UpdateEliteAccount` (:503) has one.
Neither *changes* a total, but both move `deb` without the scores following — the exact harm the
rule exists to prevent, in the doors that exist to repair it.

**G9 — `ATS|C_Constrict` / `C_Brumate`** (`03_TS01-C2.pact:1053`/`:1072`) are unguarded and their
nested `C_Hibernate` credits `hea` with no tier leg on that account. LATENT only because
`EliteAuryndex.hibernate = false`; one admin `ATS|C_Control` flip makes it live.

**G10 — latent Stage-2 / SWP surfaces.** AQP ortofungible stake/unstake/vacate/reassign
(`03_AQP.pact:4342`, `06_VCT.pact:3278`/`:3410` move DPOF nonces with no tier leg); true-fungible
staking updates the tier (`03_AQP:4283-84`) but never resettles;
`SWP|C_AddSleepingLiquidity` (`18_SWPLC.pact:1502`); `DEMIPAD|C_Deposit`
(`00_Demipad.pact:1594`) calls `ref-TFT::C_Transfer` **directly, bypassing the guarded TS01-C1
door**. All latent today — no live score or swpair names an Elite id.

**G11 — second copy of a fixed predicate.** `09_TFT.pact:976 URC_AreTrueFungiblesEliteAurynz`
does `(contains id [ea-id fea rea])` **without** the `(!= id BAR)` guard that
`ELITE::URC_IzIdEA` (`07_ELITE.pact:407`) was given on 2026-12-23. Live, `rea` is BAR, so the
predicate answers TRUE for `id = BAR`. No live caller passes BAR — but it is the identical latent
fault, unfixed in the copy. Also `02_TS01-C1.pact:1027` and `:1043` are two identical
`(enforce false …)` blocks in `DPTF|C_ClearDispo`; one is dead.

### Verified clean, and worth recording so it is not re-derived

- **Coil / Curl / the three recoveries on TS02-C4 are correct** — their mint/burn legs land on
  `ATS|SC_NAME`, a smart account the tier updater skips; the user's leg is a `TFT::C_Transfer`
  which does update, and the resettle follows (`:870`, `:894`, `:921`, `:943`, `:965`).
- **Same-account bucket moves are genuinely exempt**: `C_Reserve` (:2324), `C_Unreserve` (:2352),
  `C_Unsleep` (:2585) have no destination parameter at all — always the executor — and
  `C_Unsleep`'s DPOF debit precedes its TFT credit, so its single tier recompute sees the final
  state.
- **`ATS|C_Cull` / `C_Syphon` / `C_Fuel`** move the pair's *reward token* (AURYN on
  `EliteAuryndex`), never the rbt.
- **The citizen tree is clean by construction** — zero `ref-DPTF::C_` / `ref-DPOF::C_` /
  `ref-TFT::C_` / `ref-VST::C_` / `ref-ATSU::C_` calls anywhere under `2_CITIZEN/`. `CADUCEUS`
  takes an arbitrary `dptf-id` but routes through the *guarded* `TS01-C1` doors, so an Elite id
  aborts. `DSP+` coils `auryndex` (cold rbt AURYN).
- **The Chrysopeic Forge is read-only w.r.t. Elite** — but note `URC_DominanceDebFactor`
  (`03b_DOM.pact:1021`) reads `DALOS::UR_Elite-DEB` **live**, so a stale `deb` corrupts the
  Dominance Point as well as the FVT split. One more reason the rule is load-bearing.

## 6. THE DESIGN — guard the generic, orchestrate in TS02-C4, touch no Stage-1 core

**Constraints, all verified before a line was written:**

| | |
|---|---|
| `EliteV3` already declares `XE_UpdateEliteSingle` (:55) and `XE_UpdateElite` (:56) | **no ELITE interface bump** |
| Both are `P|UEV_IMC`-gated; ELITE's IMP list has 3 entries | a NEW caller module would need a `P|A_Define` change **and an on-chain registration call** — the V80 trap |
| `11_VST.pact` has **zero** ELITE references | so VST is almost certainly not registered |
| `TalosStageTwo_ClientFourV1` is declared INSIDE `06_TS02-C4.pact:41` and named by **no other file** | bumping it to `V2` cascades to **one file** |
| `TS02-C4` is 54,172 bytes against a ~320,000 cap | ample headroom for ~20 new doors |
| `UEV_OrchestrationLive` exists on both Talos (`02_TS01-C1.pact:940`, `03_TS01-C2.pact:885`) | the switch is already there |

**THE RULING THAT FOLLOWS: do not add Elite logic to VST or DPOF.** Calling `ELITE::XE_*` from
VST needs a new IMP registration, and a registration that is deployed but never *called* is
precisely what broke every `ELITE|C_*` door after V80 (see §3e of
`HANDOFF-v80-ui-rewire.md`). It would also put Elite knowledge in a module that has none.

So every gap is closed the way V80 closed the first fourteen:

1. **Guard the generic Talos door** behind `UEV_OrchestrationLive`, refusing an Elite-class id
   with the message that names the replacement.
2. **Add an `ELITE|` twin on TS02-C4** that reads `deb-pre` for *every* affected account, calls
   the same core op, then `XE_UpdateElite*` for every affected account, then
   `XI_ResettleIfDebMoved` per account — **tier first, resettle second**, which is G2's lesson.

**This also fixes G4 for free, and that is the elegant part.** The wrapper recomputes the tier
from the FINAL state after the whole core op has completed, so the mid-sequence understatement
inside `VST::C_Vest` is corrected on the way out. The bug does not have to be fixed where it
lives, and fixing it where it lives would mean a layer-cake violation.

**ORDER IS A DEFECT CLASS, not a detail.** `XI_ResettleIfDebMoved` compares the STORED row before
and after, so a resettle placed before the tier update is a no-op that looks like a fix. G2 is
that mistake twice. Every new twin must be written tier-then-resettle, and `_eliterule.py`
(below) asserts it statically.

## 7. THE WORK, in order

**Tier 1 — small, no cascade, fixes live paths.**
- G1: `(ref-ELITE::XE_UpdateEliteSingle id executor)` before the resettle in `C_Mint` (:594) and
  `C_Burn` (:622); `ref-ELITE` is already bound in `C_Wipe` (:641) as the pattern.
- G2: swap the two lines in `C_Wipe` and `C_WipeSlim`.
- G8: `ELITE|C_UpdateEliteAccountSquared`, mirroring `:711-736` with two `deb-pre` reads, one
  `XE_UpdateElite`, two resettles.
- G11: the `(!= id BAR)` guard in `09_TFT.pact:976`; delete the dead duplicate block.

**Tier 2 — the partition extended to ortofungibles and vesting.**
- G3: eleven `ELITE|` DPOF twins + `UEV_IzNotEliteAuryn`/`UEV_NoEliteAuryn` on the eleven
  originals. Needs a DPOF modref on TS02-C4.
- G4/G7: twins + guards for the VST family that changes a total — `C_Vest`, `C_Unvest`,
  `C_Sleep`, `C_Hibernate`, `C_Freeze`(with destination), `C_Bless`, `C_Awake`, `C_Merge`,
  `C_Slumber`, the five `C_Repurpose*`.
- G5/G9: guards + twins for `C_VestedCoil`, `C_VestedCurl`, `C_Constrict`, `C_Brumate`.
- G6: tier legs in the two VST repurpose helpers — **inside the TS02-C4 twin**, not in VST.
- Interface: `TalosStageTwo_ClientFourV1` → `V2`.

**Tier 3 — make the rule mechanical rather than remembered.**
- **`REPL/tools/_eliterule.py --check`, GATE-FATAL and OFFLINE.** Rebuild the §3 reverse call
  graph and assert that every entrypoint which can reach an Elite-capable supply write also
  reaches the tier update **and** the resettle, **in that order**. This is the artefact that
  matters most: it would have caught all eleven gaps the day they were written, and it is the
  only thing that stops the twelfth.
- **`REPL/tools/_elitedrift.py --check`**, a post-deploy chain sweep over every account against
  `URC_DebWouldMove a 0.0`. Cannot be gate-fatal — the gate runs offline — so it joins
  `_registrylive.py --record` as a post-deploy obligation.
- REPL coverage: the four TS02-C4 doors in `[6.5.1]` appear ONLY under `expect-failure` and have
  **never executed green**, so an absent leg and a working one are indistinguishable. Each new
  and fixed door needs a fixture that executes, asserting
  `AQP-SCORE::URC_U-SCR|UserScoreDebStale` is false across the account's allocated entities
  afterwards.

## 8. THE TWO TOOLS THAT ALREADY EXIST — do not rebuild them

- **In-place deb + score sync, at will:** `TS02-C4::ELITE|C_UpdateEliteAccount` (`:711`), tier at
  `:729` then resettle at `:733`. Permissionless, no patron, no IGNIS. **Not mounted in
  OuronetUI** — only generated files reference it. It needs a button.
- **The drift oracle:** `ELITE::URC_DebWouldMove account 0.0` (`07_ELITE.pact:375`). It derives
  the prospective deb the same way `XE_UpdateElite` derives the real one — `U|ATS::UDC_Elite`
  over the summed total — so with a zero delta it answers *"is the stored row stale"*. Built as a
  cost preview; it answers the audit question unchanged, and because it shares the derivation
  there is no second copy of the thresholds to drift.

---

# 9. THE CHOKE POINT — owner ruling, 2026-12-25, and it reshapes the whole approach

After the 34 guards and twins were written, the owner asked the question that should have been
asked first:

> *"Isn't there a single chocking point that could trigger this? And if there isn't, shouldn't we
> add one? ... Maybe store at the ouronet account level, in a similar manner that we store
> Ouroboros and Ignis, the Total Elite-Auryn amount as well? We'd poll it before, and after, and
> if it changes, boom, we trigger the update."*

**There is. There are exactly two, one per asset class, and they were already in the measurement
above without anyone reading them as choke points:**

```
DPTF::XI_UpdateBalance        -> 2 callers, both inside DPTF  (XB_Debit/XB_Credit)
DPOF::XI_UpdateAccountSupply  -> 4 callers, all inside DPOF
```

**No other code in the system writes a per-account balance.** So "every movement must update the
total" stops being a discipline someone has to keep and becomes structural: a movement that
skipped the hook would have to skip the balance write, which means it is not a movement. THE
GUARDS ENUMERATE; THE HOOK ENCLOSES. That is the difference, and it is why 34 guards were the
wrong shape for the tier half even though every one of them is correct.

## 9.1 Why the stored total is what makes it possible

Deploy order is `DALOS 01 -> DPTF 05 -> DPOF 06 -> ELITE 07`. So neither choke point can call
ELITE, DPTF cannot read DPOF's buckets, and **neither can COMPUTE the seven-bucket total.** A
choke point that must ask "what is the total now?" is architecturally impossible.

A choke point that **adjusts a stored running total** needs no cross-module read at all — only the
delta and "is this id Elite-class". The owner's storage proposal is not a convenience; it is the
thing that converts an impossible read into a possible write.

## 9.2 ELITE DOES **NOT** MOVE — SUPERSEDED 2026-12-26, and the correction is the design

**This section used to say ELITE relocates to position 04 so the DPTF choke point could reach
it. That was built, and then unbuilt. Read the reasoning, not the instruction.**

The relocation was solving a problem created by an earlier choice: putting the Elite-class id
CACHE in DPTF (05). DPTF owns the counterpart registry, so the derivation belongs there — but a
cache in DPTF forces ELITE below DPTF in order to read it, and that costs
`XE_UpdateEliteSingle`/`XE_UpdateElite` their `id` parameter (ELITE can no longer answer "is this
Elite-class"), which rewrites **~76 call sites** — 60 of them in the 34 twins written hours
earlier — and bumps `EliteV3`.

**The measurement that ended it**, taken before committing either way:

```
OuronetDalosV4: interfaces naming it in their BODY -> 1
    DemiourgosPactTrueFungibleV6   <- which this round was ALREADY bumping
```

So putting BOTH the cache and the total in **DALOS (01)** costs one mechanical 216-file rename
and **zero transitive interface bumps**. Nothing moves, no signature changes, no call site is
touched, and `EliteV3` is not bumped at all.

It is also where the state belongs. The owner's first instinct was *"store at the ouronet account
level, in a similar manner that we store Ouroboros and Ignis"* — and `ouroboros` and `ignis` are
FIELDS on `DALOS|AccountTable`. DALOS already owns `XE_UpdateElite`, so the tier recompute inside
the hook is a **module-internal call rather than a modref**. And it already owns
`UR_EliteAurynID`, so "which token is Elite" and "is this id Elite-class" end up neighbours.

**The split that survives is the one the owner framed:** the counterpart REGISTRY stays with DPTF,
which owns it — `DPTF::URC_RecomputeEliteIdSet` derives the set, `DPTF::XI_SyncEliteIdSet` writes
it from all six link writers. The CACHE sits at the bottom because the question is asked from
everywhere. Writes as deep as the data; reads as low as the readers.

**ELITE still shed every token dependency**, which was the useful half of the relocation work:
`URC_EliteAurynzSupply` is a point read of the stored total and `URC_IzIdEA` delegates to
`DALOS::URC_IzEliteAurynClass`, so `grep -E "ref-DPTF|ref-DPOF" 07_ELITE.pact` returns nothing.
The relocation is therefore *possible* and *unnecessary* — if a future round ever needs it, the
blocker is already gone.

## 9.3 NO PER-VARIANT STORAGE — ruled out on the owner's own question

He asked whether to store the seven variants as well, "just to be safe". It was declined, and the
reason matters more than the decision: the variants and the total would be written by the SAME
hook, so any path that misses the hook misses all eight numbers together. Redundancy does not
protect against a missed path. And the per-variant amounts are ALREADY stored authoritatively —
they ARE `DPTF::UR_AccountSupply(fea, account)`. A copy in ELITE is the second copy that
`XI_ResettleIfDebMoved`'s own doc rejected: *"a second copy is a thing that drifts."*

**What does protect against a missed path is reconciliation against the authoritative source.**
So the seven-bucket walk is not deleted — it is DEMOTED, from a hot path to an auditor, and
relocated to a `Z_Reads` module that sits above DPTF, DPOF and ELITE and can see all three.
**Writes go as deep as possible; reads go as high as possible.**

## 9.4 THE PREDICATE IS CACHED, and the reason is a system-wide gas tax

The hook asks "is this id Elite-class" on EVERY per-account balance write — every transfer, mint,
swap leg and LP move, for every token. Computed, that is **seven table reads** (one for the native
id, one per counterpart, each a separate `(read DPTF|PropertiesTable ...)`). That is a tax on the
whole chain to protect one token.

Cached in `DPTF|EliteIdSetTable` it is **one local read and a `contains`**. Safe to cache because
the set changes only when a VST link is CREATED, links are create-only and creation is
admin-gated — a single-digit number of writes over the system's lifetime against a read on every
balance write. And it is reconcilable: `DPTF|PropertiesTable` stays authoritative,
`A_RefreshEliteIdSet` recomputes from it, and the Z_Reads reconciliation compares them. A cache
that cannot be checked against its source is just a duplicate.

## 9.5 WHAT THE 34 GUARDS AND TWINS ARE STILL FOR

**Kept, all of them.** The hook makes the TIER automatic on every path; it cannot touch the
SCORES, because the resettle lives on TS02-C4 in Stage 2 and Stage 1 calling Stage 2 is the
forbidden direction. Without the guards and twins a generic `DPOF|C_Transfer` of `V|ELITEAURYN`
would get a correct tier and stale scores. **The hook owns the tier; the twins own the scores.**

One consequence to revisit later, NOT now: once the hook is live and backfilled, the explicit
`XE_UpdateEliteSingle` calls inside each twin are provably redundant. They are retained because
they are idempotent and because they keep each twin correct INDEPENDENTLY of the switch state,
which matters during the deploy window when the hook ships before the backfill runs.

## 9.6 THE ORDERING CONSTRAINT — DISSOLVED 2026-12-26 BY MAKING THEM FIELDS

**This section used to specify a create-table-then-backfill-then-arm sequence, and warned that
getting it wrong was the round's biggest risk. The risk is gone, because the tables are gone.**

The three pieces of state — the id cache, the per-account total, the kill switch — were three new
tables on DALOS. Planning the transaction order is what exposed the hazard:

> `with-default-read` defaults an absent **ROW**; on an absent **TABLE** it **ABORTS**.

`URC_IzEliteAurynClass` is read inside every per-account balance write of every token in the
system. A new table therefore means that between DALOS's upgrade and its `create-table`
transaction, **every transfer on chain fails** — a chain-wide outage lasting however long the gap
is. Every prior entry in `_tableevidence.py`'s queue was for a table read only by new code paths;
this one would have been read by the hottest path, immediately.

**They are now FIELDS on tables that already exist:**

| state | where |
|---|---|
| `elite-total` | `DALOS\|AccountSchemaV2`, beside `ouroboros` and `ignis` |
| `elite-id-set` | `DALOS\|PropertiesSchema` |
| `elite-choke-point` | `DALOS\|PropertiesSchema` |

An absent **column** reads as `{}` and the reader defaults it, so there is no window at all.
**Verified in a REPL before it was written that way**, not reasoned: `(read T k ["f"])` on a row
written before the column existed returns `{}`, an `update` creates the column, and the read-back
is correct. `DPTF::UR_Blessing` and `UR_Hibernation` are the same pattern in this tree, added for
the same reason.

**What it costs instead**, because a field is not free:

- `elite-total` still needs a **backfill** — 0.0 is right for an account that never held
  Elite-Auryn and wrong for one that does. It ships as a **top-level fixup block**
  (StoicSyntax 7.24), never a module function: the gate refused `A_BackfillEliteTotal` on DALOS
  and TS01-A for exactly that reason, because Pact cannot remove a definition and DALOS is the
  worst place in the system to spend permanent headroom.
- Both `insert DALOS|AccountTable` sites had to carry the new column, and the REPL's genesis
  `DALOS|PropertiesTable` insert had to carry the other two — a genesis insert has no defaulting
  luxury, since Pact requires every declared field.
- `_newcolumnsafety.py` had to gain DALOS. **It did not have it**, which would have been the
  FOURTH time that hand-kept registry missed the schema about to change — and on the most-read
  schema in the system. Probed and ledgered; sabotage-checked by stripping the guard off
  `UR_EliteTotal` and confirming it fires.

**The hazard traded away was an abort; the hazard kept is a stale number that `_elitedrift.py`
reports.** That is the right direction.

## 9.7 WHAT IS IN THE TREE, as of 2026-12-26

```
DALOS   (01)  elite-id-set · elite-choke-point   (DALOS|PropertiesSchema)
              elite-total                        (DALOS|AccountSchemaV2)
              URC_IzEliteAurynClass   <- the ONE predicate, formerly four copies
              XE_SetEliteIdSet        <- storage only; DPTF does the deriving
              XE_AdjustEliteTotal     <- THE CHOKE POINT: adjust total, recompute tier locally
              A_SetEliteChokePointLive
DPTF    (05)  URC_RecomputeEliteIdSet <- the derivation, beside the registry it reads
              XI_SyncEliteIdSet       <- fires from all SIX counterpart-link writers
              A_RefreshEliteIdSet     <- seed + fallback (via TS01-A::DPTF|A_RefreshEliteIdSet)
              XI_UpdateBalance        -> hook
DPOF    (06)  XI_UpdateAccountSupply  -> hook
ELITE   (07)  URC_EliteAurynzSupply   -> point read   ·   URC_IzIdEA -> delegate
TFT     (09)  URC_AreTrueFungiblesEliteAurynz -> delegate
```

Interfaces bumped: `OuronetDalosV4 -> V5` (216 files), `DemiourgosPactTrueFungibleV5 -> V6`
(120), `TalosStageOne_AdminV2 -> V3` (44), `TalosStageTwo_ClientFourV1 -> V2` (20 modref
bindings). `EliteV3` is NOT bumped — no ELITE signature changed.

### Proof it works, from the fixture rather than from reasoning

`REPL/modules/ELITE-CHOKEPOINT.repl`, 19 assertions. The one that matters:

```
sender 114907.2904 -> 64907.2904 (bal 64907.2904) | receiver 0.0 -> 45000.0 (bal 45000.0) | deb 1.0 -> 3.11
"...moving only 45000.0 to the Receiver due to DPTF Fee Settings"
```

A **three-way** movement — sender, receiver and fee target — with the stored total equal to the
real balance on every side and the receiver's deb recomputed from it. The 114,907.2904 was
accumulated **by the hook alone** across the entire Stage-1 bootstrap, with no backfill.

The central assertion is deliberately a **comparison, not a figure**: stored total versus the
seven-bucket walk. A hardcoded expected balance would pass on a hook that had drifted and been
re-seeded; this cannot.

### Three traps paid for, so they are not paid for twice

1. **A wrong-arity Pact call yields a CLOSURE, not an error.** `DPTF|C_Transfer` takes six
   arguments; written with five, Pact partially applied it and bound the result to a closure —
   no abort, no transfer — and **two of four assertions passed**, because both sides compared
   values that were equally unchanged. `<<CHOKE-MOVE-0>>` now asserts the BALANCE moved, which
   no closure can fake. Same family as `_conformance.py`'s `format-no-arglist`.
2. **`P|UEV_IMC` is a validator defun, not a capability grant.** `A_RefreshEliteIdSet` aborted
   with `None of the guards passed` when called directly from the fixture — the V80 trap exactly.
   It needs a Talos wrapper, which CLAUDE.md requires of any new `A_` anyway.
3. **A blind interface rename rewrote a record of EXTERNAL REALITY.** The `V4 -> V5` sweep
   touched `_deploybundle.py`'s `LIVE_INTERFACES`, which pins `OuronetDalosV4` *because that is
   what mainnet has* — so the bundler refused to emit, reporting the brand-new interface as
   "already on chain and Pact cannot upgrade an interface". Reverted. **A sweep must never cross
   from the tree into a record of the chain.**

### One cross-round ordering constraint

`Deploy/PureV69/mainnet/06_CHAIN0_o-ui-two.pact` is an **unsent** round carrying `O-UI-TWO`,
which binds the DALOS interface. V81 bumps it, so that artefact was regenerated — and **V69's
chain-0 transaction must now be sent AFTER V81**, or it ships a module bound to an interface the
chain does not yet have. Caught by the gate, not by review.

## 9.8 THE DEAD CODE THE CHOKE POINT CREATES — removed 2026-12-26, in the same round

Owner: *"we remove unneeded functions and we fold that in this deploy pipeline. so if there is
something we dont need, lets just remove it."*

Once the hook owns the tier, **66 call sites and 4 functions were doing it a second time** — a
read and a write to arrive where the state already was.

| where | removed | kept |
|---|---|---|
| `TS02-C4` | 54 legs / 38 twins + 44 dead bindings | the 2 repair doors |
| `TS01-C1` | 10 legs on the DPOF/DPTF doors | `DALOS\|C_UpdateEliteAccount` + `…Squared` |
| `TFT` | 3 tier helpers + `UC_ContainsEliteAurynz` + the `elite` parameter | `URC_AreTrueFungiblesEliteAurynz` |

Net **−163 lines, −5 `defun`**. The TFT three fired on **every true-fungible transfer**.

### What makes "redundant" a measurement rather than a claim

With all 66 removed, `modules/ELITE-CHOKEPOINT.repl` produced **byte-identical** output:
`sender 114907.2904 -> 64907.2904 | receiver deb 1.0 -> 3.11`. Unused code can be deleted on
inspection; *redundant* code needs the before-and-after to agree.

### THE TWO THINGS NOT REMOVED, and why each refusal matters

**The four repair-door legs.** `C_UpdateEliteAccount` / `…Squared`, on both Talos layers, move no
balance — so the choke point never fires for them and their `XE_UpdateElite*` call IS the
operation. They are the at-will resync the owner asked for; deleting them deletes the feature.

**`URC_AreTrueFungiblesEliteAurynz`.** It feeds `URC_TransferClasses`, and reading that function's
own doc stopped the cut: classes 5/6 are *"Free Elite (T + U)"* — a **fee-free** path, not only a
tier update. The `elite` flag removed from `XI_BulkCredit` drove the tier update alone. Unpicking
the classes would have changed money behaviour. **The flag and the class look like the same
concern and are not.**

### Three structural residues, and Pact does not reject all of them

Removing a call from inside a `map` or an `if` leaves the scaffolding behind:

- `(map (lambda (idx:integer) ) …)` — an empty lambda
- `(if contains-eazs (do ) true)` — an empty `do`
- `(if contains-eazs true)` — a **two-argument `if`**, which resolves to a CLOSURE rather than
  erroring. Same family as the wrong-arity `C_Transfer` in §9.7: Pact's partial application turns
  an arity mistake into a silent value.

A fourth residue is invisible to Pact entirely: **44 `let` bindings** left referenced nowhere.
Found by diffing orphan sets before and after, which is the only way to separate the ones a change
created from the ones that were already there — seven pre-existed in TFT alone.

### AND THE CHECK HAD TO BE INVERTED, which is the durable part

`_eliterule.py`'s rule 3 was TIER BEFORE RESETTLE — the V80 defect where a resettle placed first
compares the stored row against itself and can never fire. With the legs gone there is nothing left
to order, so **the check went vacuous**, and a check that cannot fail is worse than absent because
it reads as protection. It now asserts the opposite: a balance-moving twin carries NO tier leg, and
the two repair doors MUST carry one and must still order it first. Sabotage-checked by putting one
leg back.

### One process mistake worth recording

A `git checkout` used to undo a sabotage test reverted the **entire** TS02-C4 cleanup — the file
had no intermediate commit. Redone, and the redo is anchored on FUNCTION NAMES rather than line
numbers, so it is repeatable. Never `git checkout` a file to undo a local experiment.

