# HANDOFF — the Chrysopeic Forge (Autonomic Forging)

**Status: DESIGN, nothing built.** Opened 2026-12-24. **Rewritten the same day** after the owner's
first round of corrections — the architecture below replaced an earlier draft that proposed a new
on-chain orchestration function per account. That is wrong and the reasoning for why is in §1. Six
open questions from the first draft are answered in §12 of THIS version; a seventh subsystem
(Elite-stake consolidation) surfaced during the correction and is written up in §10 as explicitly
**deferred**, not designed-to-build.

---

## 0. The one-paragraph version

Reward eviction pays Raw and Condensed Vesta to people. Both must be forged (Raw → Native /
Sleeping / Frozen; Condensed → Blessed) and then put to work (staked, swapped, or turned into LP
and staked) — 4 to 9 ordered transactions a user would otherwise click through by hand. An account
that has given Ouronet Master the power to transact for it (§2) can register a **Forging Profile**
in the **CHRYSO** module: a fixed set of allocation choices answering "when Raw/Condensed arrives,
what do you want done with it." **CHRYSO never executes anything itself.** It only stores the
profile and the per-account execution guardrails. The actual work is orchestration at the
**cronoton (Hub) level**: for each registered account, the Hub reads CHRYSO's on-chain state, reads
the account's live balances and Elite tier, computes amounts, and fires a **chained cronoton** —
an ordered sequence of ordinary, separate transactions, each one calling an **existing Talos
client function exactly as a human user would** (`DSP.C_MintVesta`, `VST.C_Vest`,
`SWPLC.STOA-PID|C_AddFrozenLiquidity`, …). One account's chain is strictly sequential; different
accounts' chains are independent and may run in parallel.

---

## 1. Why there is no new "do everything" Pact function

The owner's correction, stated directly: building one parametrised function that takes a whole
profile and internally composes every leg's worth of calls would mean **one transaction per user**
— convenient, and it removes the cronoton's own sequencing job — but it fails **atomically**: a
late step (say, the 7th of 8 legs) reverting undoes the first six as well, and a profile exercising
several expensive doors risks not fitting the live gas ceiling at all (see
`CLAUDE.md`'s own measured size/gas curve — a single transaction gets expensive fast, and nothing
makes a Vesta forging-and-staking chain exempt from that).

**Settled: the Forge is cronoton-level orchestration using the SAME client functions a human user
would call, one transaction per leg, sequenced by the Hub.** This is exactly the shape the project
already uses for `StoicismRewardFlow` / `OuroMinterStageTwoV2` — a `singleTxFirst` + ordered `step`
list, each step a bare, gas-station-sponsorable Case 1 call
(`OuronetInformational/CronotonSkills/GAS-STATION-CASES.md`). CHRYSO's own Pact surface is
therefore much smaller than the first draft assumed: it is a **data module** (profiles + per-account
settings), not an execution engine. The execution engine is the Hub-side resolver that reads that
data and builds the chained-cronoton JSON.

---

## 2. Step 0 — the access precondition

Confirmed: this already exists as "Ouronet Master remote management" — adding a key to an account's
`DALOS|AccountTable` guard so the Hub's chronoton can sign for it (`01_DALOS.pact:1660-1770`,
`CAP_EnforceAccountOwnership`'s smart-account dispatch at `:1647`). Two shapes for **which** key
gets added, both raised by the owner, open as §12.1:

- **Shared Ouronet Master key** — every registered account adds the SAME key (the Hub's one
  gasless-patron-style signer, already in `CronotonSkills/KEY-REGISTRY.md`). Simple; the one
  visible cost is that the key is recognisably "the Ouronet operator" wherever it appears as a
  signer, which is already true of every other cronoton in the registry today.
- **Chrysopeic Seed Chainweb** — one HD seed (stored in the Hub Codex and the owner's own Codex,
  same custody model `KEY-REGISTRY.md` already uses for every other signing secret) derives one
  distinct key PER registering account. Externally indistinguishable from independent keys; only
  the Hub (holding the seed) knows they share an origin. Safer against "one key, many accounts" being
  an obviously linkable operator footprint.

**Either way, CHRYSO needs no new on-chain consent flag.** Registration enforces the account is
already a smart account (`DALOS.UR_AccountType`); whether the signing key is the shared master key
or a seed-derived one is entirely a Hub/Codex custody decision, invisible to Pact. Revocation
(`C_RotateGuard` away from Master control) needs no on-chain watcher either — the next chained
cronoton step that needs that account's authority simply fails its own
`CAP_EnforceAccountOwnership`, and the Hub records that step (and every step after it in that
account's chain) as skipped. No `try`-wrapped mega-function is needed for this, because there is no
mega-function — each leg is already its own transaction and already fails independently.

---

## 3. Module placement — CHRYSO (Core, data-only) + TS02-C5 (Talos)

Per the owner: *"CHRYSO stores the tables and profile schemas... the cronoton fires/uses TALOS
transactions... we will be exposing CHRYSO specific transactions in a TS02-C5 module."*

| | |
|---|---|
| **`CHRYSO`** | New Core module, proposed `1_SOVEREIGN/STAGE_02/2_Core/04_CHRYSO/01_CHRYSO.pact` — a new family directory sibling to `01_DPDC/`, `02_DEMIPAD/`, `03_AQP/`. Holds the Profile schema/tables, the Alembic table, and (later) the Elite-custody ledger from §10. No client-facing `C_` lives here directly — see the IMC note below. |
| **`TS02-C5`** | New Talos module, proposed `1_SOVEREIGN/STAGE_02/3_Talos/07_TS02-C5.pact` — next free slot after `06_TS02-C4.pact` (already earmarked by the V80 DEB/booster work, see `HANDOFF-deb-boost-allocation.md`). Exposes: mint a Formula (admin), define/update a Personal Recipe, register an Alembic, prime a profile, set the Alembic's execution guardrails (§9). |

This mirrors the project's own rule that Talos is the only client path and the only place IGNIS is
collected — CHRYSO's registration/profile-CRUD operations are themselves billed client ops (they
are `C_`s with real work, just no Vesta movement), so they belong behind a Talos wrapper like
everything else, wired with proper IMC (`P|UEV_IMC`) connectivity between TS02-C5 and CHRYSO, same
as every other Core↔Talos pair in the tree. **Both paths need the owner's confirmation before a
file is created** — see §12.5.

**What TS02-C5 does NOT do**: wrap `DSP|C_MintVesta`, `VST|C_Vest`, `SWPLC|...AddLiquidity`, or any
other execution leg. Those are called directly by the Hub, through their OWN existing Talos modules
(`TS01-C1`/`C2`/`C3`, `TS02-C1`/`C2`/`C3`), exactly as today. CHRYSO/TS02-C5's surface is
registration and configuration only.

---

## 4. The Forging Profile — allocation shape (revised)

Same bucket structure as before, with two corrections from the owner's feedback.

### 4.1 Raw allocation — sleeping needs up to three tranches, not one

The owner's correction: a user should be able to choose **min sleep**, **max sleep**, **custom
sleep**, or split Raw across up to three of these at once (or two — min+max — or just one, usually
max). "Min" and "max" are resolved **live, at execution time**, against the account's *current*
`AQP-DOM.UC_MaxSleepYears` cap — not stored as a fixed year count on the profile.

```pact
raw-native-pct          : decimal
raw-sleeping-min-pct    : decimal   -- years resolved live = the door's floor (1 year)
raw-sleeping-max-pct    : decimal   -- years resolved live = account's CURRENT max-sleep cap
raw-sleeping-custom-pct : decimal
raw-sleeping-custom-years : integer -- only meaningful when raw-sleeping-custom-pct > 0
raw-frozen-pct          : decimal
```
All five `-pct` fields sum to 100.0 or 0.0.

**Fallback rule, stated by the owner and applied uniformly — DEFER, do not clamp:**
- If the live sleep-years cap is 0 (sleeping door doesn't exist at the account's current Elite
  tier), **all three** sleeping buckets' share is redirected to Native that sweep.
- If `raw-sleeping-custom-years` exceeds the live cap, the **custom bucket only** is redirected to
  Native that sweep (min/max buckets, if also selected, are unaffected since "max" tracks the live
  cap by definition and "min" is always ≤ any nonzero cap).
- Same rule for Frozen: below Elite tier 3, `raw-frozen-pct`'s share redirects to Native. Native is
  always available to everyone, so it is the one safe universal fallback — never the reverse.

### 4.2 – 4.6 (Native / Sleeping / Frozen / Blessed destinations) — unchanged from the first draft

Still as previously specified: swap/wrap/vault-stake/LP-add percentages per Vesta variant, each
bucket summing to 100 or 0, each stake/LP leg carrying its own `elite` flag. **One change**: per
§9 below, the destination buckets no longer carry their own IGNIS-cost reasoning inline — that
logic moved to a single, uniform guardrail that applies to every leg, not just LP (§9.1).

---

## 9. Execution guardrails — now on the Alembic, not the Profile

Two different threshold ideas, both the owner's, kept distinct because they answer different
questions and must both live on the **account**, not the shared Profile (a minted Formula can be
primed by thousands of accounts with completely different IGNIS balances — a threshold baked into
the Formula would be meaningless for most of them).

### 9.1 IGNIS reserve floor — gates EVERY leg, not just liquidity

*"The threshold should be set [as] how much IGNIS I want to be left with after the operation...
and I think this should be for all operations. If a given operation drops me below the threshold
I've set, it should no-op."*

```pact
ignis-reserve-floor : decimal   -- on the Alembic row, one number, applies to every leg kind
```

Mechanically, this needs **no on-chain simulation** — the project already has a standing INFO_/
`URCi_*` cost-preview reader for every priced client entrypoint (`ouronet-info-preview` skill;
`IGNIS-PRICING/IGNIS-PRICE-SHEET.md` is the generated price list). Before the Hub emits ANY leg's
transaction — forge door, swap, wrap, plain stake, or LP-add — it reads that leg's own `URCi_*`
preview for the exact amount involved, and only emits the transaction if
`current-ignis-balance − previewed-cost ≥ ignis-reserve-floor`. Otherwise that leg is skipped for
this sweep (the amount earmarked for it stays where it is and is retried next sweep). This applies
uniformly — the owner was explicit that this is a general property, not an LP-specific one.

### 9.2 LP minimum value — gates liquidity-adds specifically, on OUTPUT value

*"We should burn 1000 IGNIS every day to add 0.001 Vesta asymmetric liquidity, that would be
dumb... the threshold should be the STOA equivalents of the resulting LP... knowable by simulating
the transaction."*

```pact
lp-minimum-value-stoa : decimal   -- on the Alembic row
```

This is a SEPARATE check from §9.1, because it isn't about affordability, it's about whether the
resulting position is worth having created at all. Mechanically:

1. The Hub runs the exact `C_Add*Liquidity` call as a **`/local` dry run** (non-committing) with
   the amount currently earmarked for that door.
2. Reads the returned LP amount from the call's own result string (the live example the owner
   gave: `"Generated 856008.425... Frozen LP Tokens for Swpair P|OURO-...|VST-..."`).
3. Converts that LP amount to a STOA-equivalent. `04_RPS.pact:1310` already has exactly this
   conversion for a STAKED position — `URC_MemberStakedStoaValue`, which computes
   `lp-amount × (SWP.UR_StoaValue(swpair) / lp-supply)` (`:1332`). The same ratio applies to a
   **freshly-minted, not-yet-staked** LP amount; whether to call that function directly or add a
   thin sibling reader that skips the "staked" framing is an implementation detail, not a design
   question — see §12.2.
4. If the result is below `lp-minimum-value-stoa`, skip the real add this sweep. The Vesta
   earmarked for it is **not lost** — it accumulates (the Alembic keeps a running
   `pending-native-lp` / `pending-sleeping-lp` / `pending-frozen-lp` balance per door, as the first
   draft proposed) and is re-offered to the same dry-run check next sweep, now larger.

```pact
pending-native-lp   : decimal
pending-sleeping-lp : decimal
pending-frozen-lp   : decimal
```

### 9.3 The Alembic schema, revised

```pact
(defschema Chryso|AlembicSchema
  registered-at          : integer
  primed-kind            : string   ;; "formula" | "personal" | "" (not yet primed)
  primed-id              : string
  enabled                : bool     ;; owner's own pause switch
  ignis-reserve-floor    : decimal  ;; §9.1 — applies to every leg
  lp-minimum-value-stoa  : decimal  ;; §9.2 — applies to liquidity-adds only
  pending-native-lp      : decimal
  pending-sleeping-lp    : decimal
  pending-frozen-lp      : decimal
)
(deftable Chryso|Alembic:{Chryso|AlembicSchema})   ;; key: account
```

---

## 5. Minted (Formula) vs Personal (Recipe) — editing rights, corrected

The first draft invented a `usage-count`-based edit lock. **Wrong — drop it entirely.** The owner's
actual rule is simpler and needs no counter:

- **A Personal Recipe**: the owner may edit it at any time, unconditionally, regardless of how many
  — including zero or many — Alembics currently have it primed. Whoever has it primed reads its
  CURRENT state live each sweep; there is nothing to protect.
- **A minted Formula**: only Admin may ever write to it (only Admin can mint one in the first
  place), and Admin may edit it in flight, unconditionally, at any time — expected to be rare in
  practice (a Formula is designed once; edits are occasional refinements), but nothing on-chain
  needs to block it.

`usage-count` survives only as **read-only telemetry** (how many Alembics currently point at this
Formula) — useful for an admin dashboard, enforced nowhere.

The permissionless escrow-mint flow from the first draft (§5.1 there) is unchanged — still written
down, still superseded, still kept for the record. Nothing in this round of feedback revisits it.

---

## 6. Registration and priming — unchanged in shape

Same two-step join as the first draft (`C_RegisterChrysopeicAlembic`, `C_DefinePersonalRecipe`,
`C_PrimeForgingProfile`), now understood to be `TS02-C5` client entrypoints wired into `CHRYSO`
writes via IMC, rather than bare `CHRYSO` entrypoints. The validation function
(`UEV_ValidateProfileShape`) is unchanged: every §4 bucket sums to 100 or 0, checked once at write
time, never re-checked at execution — the live-tier fallback rules (§4.1, and frozen/elite-minimum
fallback) are an EXECUTION-time concern for the Hub resolver, not a write-time rejection.

---

## 7. The cronoton — a Hub resolver, not a Pact function

Rewriting the first draft's §9 (which proposed an on-chain `AA_ChrysopeicForgeLeg`) to match §1's
correction:

1. **Per registered, enabled account**, the Hub resolver:
   - Reads the primed profile (Formula or Recipe) and the Alembic's guardrails.
   - Reads the account's current Raw/Condensed balance, Elite tier, and IGNIS balance.
   - Resolves every live-dependent choice (sleep years, frozen availability, elite-minimum) per
     §4.1's fallback rules.
   - Runs the §9.1 IGNIS-floor check per leg and the §9.2 LP dry-run check per LP-bound door.
   - Builds an ordered list of **bare calls into the existing Talos surface** — forge door(s)
     first, then each destination leg in the order §4 lists them.
2. **Emits one chained cronoton per account** — a `singleTxFirst` + ordered `step` list, each step
   Case 1 (`CronotonSkills/GAS-STATION-CASES.md`): e.g.
   `(ouronet-ns.DSP.C_MintFrozenVesta <patron> <executor> <amount>)`, then
   `(ouronet-ns.TS01-C3.SWP|C_AddFrozenLiquidity <patron> <executor> <swpair> <lp-token> <amount>)`,
   using the Hub's signing key for that account (§2) as the step's signer.
3. **Within one account's chain, strictly sequential** — a later step can depend on an earlier
   step's minted amount (read back by the Hub between steps, the same way `OuroMinterStageTwo`'s
   own multi-step flows already work).
4. **Across accounts, independent — fire in parallel.** Bob's and Alice's chained cronotons share
   nothing and can run as separate, concurrently-processed Hub jobs. This is a Hub-scheduling
   property, not a Pact recipe shape — there is no `Cp_`/`CCp_` sweep function to design here,
   because there is no single transaction walking a list of accounts. (The first draft's "fed-slice
   vs cursor-pager" framing doesn't apply once execution moved off-chain into the Hub — it was the
   right instinct for a DIFFERENT shape than this turned out to be.)
5. **No-op on revocation**: if an account's guard no longer satisfies Master control, the first
   step needing that authority fails on-chain and the Hub marks the rest of that account's chain
   for this sweep as skipped — exactly the "detected... no-op" behaviour from the spec, now a Hub
   bookkeeping outcome rather than a `try` inside Pact.

---

## 8. Validation rules, collected (updated)

1. Every §4 percentage bucket sums to exactly 100.0 or 0.0 — write-time.
2. Sleeping/frozen/elite-minimum fallbacks are **execution-time, full-bucket redirects to Native**,
   never a partial clamp — per the owner's explicit correction.
3. §9.1's IGNIS floor and §9.2's LP value check gate every leg / every liquidity-add respectively,
   at Hub resolution time, per account, every sweep.
4. A Formula may be edited by Admin only, unconditionally. A Personal Recipe may be edited by its
   owner only, unconditionally. Neither is ever locked by usage.
5. A filled Personal Recipe slot is never deleted, only updated (unchanged from the spec).

---

## 10. Elite-stake consolidation — DEFERRED, written down for later

The owner's own framing: Elite staking means staking FOR OTHERS, split by their Elite-Auryn
holdings (excluding the Demiourgos Vault account; only entities with total EA ≥ 1.0 count) — today
that is a 200+-way split per operation. **Naively letting N Chrysopeic accounts each run their own
Elite-mode leg scales the transaction count with N × token-types × ~220 beneficiaries**, which the
owner correctly calls impractical daily at any real adoption (4 users × 4 token types already
implies 880+ transactions a day).

**Deferred for two independent reasons, both stated by the owner:**
- The UI/engine side of Elite distribution isn't implemented yet ("I don't think it's ready
  implemented on Ouronet UI"), so there is nothing to wire into even if CHRYSO were ready.
- The consolidation mechanism below needs its own design pass and its own testing before any
  Vesta moves through it.

**The precedent for shipping the schema without the behaviour already exists in this codebase**:
`07_ELITE.pact`'s `UR_OrchestrationLive` / `A_SetOrchestrationLive` switch (`:304`, `:463`) is
checked by `TS01-C1`/`TS01-C2` (`UEV_OrchestrationLive`, e.g. `02_TS01-C1.pact:941`) specifically
because, per `CLAUDE.md`'s own V80 note, *"the guard necessarily lands before its replacement
exists."* **Recommendation: add a `CHRYSO|ELITE-CONSOLIDATION-LIVE` switch of the same shape, default
OFF.** Profile validation can accept `*-elite: true` fields today (so the schema doesn't need a
later bump), but the Hub resolver always treats an elite-mode leg as standard self-stake while the
switch is off — matching the owner's stated default ("restrict to staking for oneself UNLESS the
user opts for Elite distribution," with Elite itself gated behind readiness).

### 10.1 The mechanism, as described, for when it IS built

Instead of each opted-in account running its own 220-way split, **every account that opts into
Elite mode for a given token (Native VST / Blessed VST / Native-LP / Frozen-LP) sends its committed
amount to the CHRYSO Smart Ouronet Account**, which performs exactly ONE elite-staking operation
per token type, for the pooled total. Transaction count then scales with **token types × ~220
beneficiaries** (a fixed ~880), not with the number of participating accounts — the entire point.

This requires CHRYSO to be the recorded staker-of-record at the AQP/score level (one account, one
position, 220 beneficiaries), while internally knowing whose contribution is whose:

```pact
(defschema Chryso|EliteCustodySchema
  contributor : string   ;; the account that sent funds to CHRYSO for elite staking
  token-type  : string   ;; "native" | "blessed" | "native-lp" | "frozen-lp"
  beneficiary : string   ;; one of the ~220 elite-split recipients
  amount      : decimal
)
(deftable Chryso|EliteCustody:{Chryso|EliteCustodySchema})  ;; key: (contributor, token-type, beneficiary)
```
Matching the owner's own worked example: `Bob|Alice: 23`, `Bob|Dylan: 72`, `Bob|Marcus: 33`,
`Alice|Bob: 11`, `Alice|Marcus: 12` — CHRYSO's aggregate position shows only "CHRYSO staked 23 for
Alice, 72 for Dylan, 11+ for Bob, 45 for Marcus" at the AQP layer; this ledger is the only place
that can answer "how much of that is Bob's."

**Recall flow, as described**: Bob asks to recall 20 of his lifetime 120 committed. CHRYSO computes,
from Bob's own `contributor = "Bob"` rows, which specific beneficiary-legs to pull from to total
20, then needs those amounts moved from "staked for many beneficiaries" back to CHRYSO's own
balance before it can pay Bob. Two execution shapes were both raised, undecided (§12.6):

1. **Prime-and-wait**: the recall is recorded as a pending instruction; the next scheduled
   cronoton sweep executes the individual unstake legs.
2. **A new AQP function**, something like `RecallFromMultipleBeneficiaries(list of
   {beneficiary, amount})`, composed against CHRYSO's own aggregate position, extracting in one
   (or several, if the beneficiary list is too large for one transaction — the same "split into
   multiple fed transactions" problem the `Cp_`/`CCp_` recipe axis already solves elsewhere)
   batched call, after which CHRYSO forwards the total to Bob.

Both are legitimate; which one depends on how AQP's existing unstake surface is shaped, which is
its own research task **when this subsystem is actually scheduled** — not now.

---

## 11. Things intentionally NOT designed yet

- The exact Pact representation of splitting a dynamic amount across percentage buckets with no
  dust loss (floor + remainder-to-last-bucket, as the first draft noted).
- Whether the resolver needs a NEW on-chain reader purpose-built for "LP value of an amount not
  yet added" (§9.2 step 3), or whether `RPS.URC_MemberStakedStoaValue` can be called as-is against
  a hypothetical (dry-run) position.
- The IGNIS price key(s) CHRYSO/TS02-C5's own registration and profile-CRUD operations bill under
  — these ARE real `C_`s with real IGNIS cost per the house rule, separate from whatever each
  individual forging/staking leg bills under its own existing Talos module.

---

## 12. Open questions for the owner

1. **Shared Master key vs seed-derived per-account key (§2)** — which one do we build. The owner
   raised both without picking; my lean is the seed, for the stated privacy reason, but this
   determines Hub Codex work this document doesn't scope.
2. **Is `RPS.URC_MemberStakedStoaValue` reusable as-is for a not-yet-staked dry-run LP amount, or
   does §9.2 need its own sibling reader?** Needs someone who knows RPS's "staked" framing to
   confirm it isn't coupled to an actual stored position.
3. **Confirm the two new file slots** before anything is written —
   `1_SOVEREIGN/STAGE_02/2_Core/04_CHRYSO/01_CHRYSO.pact` and
   `1_SOVEREIGN/STAGE_02/3_Talos/07_TS02-C5.pact`. Module names are permanent; get this right once.
4. Does `ignis-reserve-floor` (§9.1) also gate the **forge doors themselves** (Native/Sleeping/
   Frozen/Blessed minting), or only the downstream destination legs? My reading of the owner's
   "this should be for all operations" is yes, uniformly, but worth confirming since forging is
   cheap relative to LP and might not need the same protection.
5. **CHRYSO as Core + TS02-C5 as Talos (§3) — confirmed shape, or does the owner want to review the
   IMC wiring plan in more detail before file creation?**
6. **Elite-custody recall (§10.1) — prime-and-wait vs a new batched AQP recall function?** Flagged
   explicitly undecided by the owner; deferred along with the rest of §10, but worth deciding in
   principle now rather than re-litigating later.

---

## 13. Suggested next step

Unchanged in spirit from the first draft: once §12's non-deferred questions (1–5) are answered,
start with the Profile schema and `UEV_ValidateProfileShape` in REPL — no Talos wiring, no Hub
resolver — and get the percentage-sum and live-fallback rules pinned by assertions first. The Hub
resolver (§7) and the §9 guardrail checks are genuinely new territory (nothing in the repo today
reads a Pact table to build a chained-cronoton JSON) and deserve their own design pass once the
on-chain half is solid — not before.
