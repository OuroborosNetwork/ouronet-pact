# HANDOFF — the Chrysopeic Forge (Autonomic Forging)

**Status: DESIGN, nothing built.** Opened 2026-12-24 from the owner's own spec, written down
verbatim in intent and then checked line-by-line against what is actually on chain. The owner
asked explicitly for suggestions and a settled shape before any Pact is written — this document
is that negotiation, not a build plan yet. Nothing here is final until the open questions in §12
are answered.

---

## 0. The one-paragraph version

Reward eviction pays Raw and Condensed Vesta to people. Both must be **forged** (Raw → Native /
Sleeping / Frozen; Condensed → Blessed, its only door) and then **put to work** (staked, swapped,
or turned into LP and staked) before they do anything for the holder — and that is somewhere
between 4 and 9 separate user transactions depending on the door chosen, several of them
ordered. The Chrysopeic Forge lets an account that has already handed Ouronet Master the power to
transact on its behalf (an existing DALOS mechanism, not a new one — see §3) register a
**Forging Profile**: a fixed set of allocation percentages answering "when Raw/Condensed arrives,
what do you want done with it." A cronoton then walks every registered account and, for each one
whose consent still holds, executes that account's whole chain in one sequence. Accounts are
independent of each other and can run in parallel; one account's own chain is strictly ordered.

---

## 1. Grounding — what already exists, cited

The spec assumes four Vesta doors and a menu of downstream destinations. All of it is real,
already deployed, and the Forge does not reimplement any of it — it only decides, per account,
**which of the existing entrypoints to call, with which amounts.**

| Spec term | Live mechanism | Source |
|---|---|---|
| Raw / Condensed split | the dominance-point burn-and-split at Primal collect | `OuronetInformational/UNITY-VESTA-ECONOMY.md` §3 |
| Door A1 Native | `DSP.C_MintVesta(patron, executor, amount)` | `2_CITIZEN/Stage_Z/03_DSP+.pact:221` |
| Door A2 Sleeping | `DSP.C_MintSleepingVesta(patron, executor, amount, years)` | `03_DSP+.pact:222-224` |
| Door A3 Frozen | `DSP.C_MintFrozenVesta(patron, executor, amount)` — **throws below Elite tier 3** | `03_DSP+.pact:225`, `URCv_VestaFrozenOutput` |
| Door B Blessed | `DSP.C_MintBlessedVesta(patron, executor, amount)` — 1:1, permanent 25% transfer fee | `03_DSP+.pact:225` |
| Sleeping-years cap by tier | `AQP-DOM.UC_MaxSleepYears(maj,min)` — 0 at tier 1.7, 14 at 4.7, 25 at 7.7 | `UNITY-VESTA-ECONOMY.md` §5 |
| "Elite stake" toggle | `ATS.C_ToggleElite(patron, executor, atspair, toggle)` and the AQP-DOM DEB/M split | `08_ATS.pact:256,3335`; `03b_DOM.pact` |
| Swap to OURO / WSTOA / SSTOA | `SWPU.C_Swap` / `C_SmartSwap` | `19_SWPU.pact` |
| Wrap STOA / UrStoa / Unity | `LIQUID.C_WrapStoa` / `C_WrapUrStoa` / `C_WrapUnity` | `12_LIQUID.pact` |
| Stake to Vesta/Stoa vault, standard or Elite | `VST.C_Vest` / `C_Freeze` / `C_Sleep` family + the Elite toggle | `11_VST.pact` |
| Asymmetric liquidity into OURO-VST (1000+ IGNIS) | `SWPLC.STOA-PID|C_Add{Standard,Sleeping,Frozen,Iced,Glacial}Liquidity` | `18_SWPLC.pact:286-290` |
| LP staking (standard/Elite) | the LP pool's own stake entrypoint, same Elite toggle shape as ATS | `20_MTX-SWP.pact` (`C_Add*Liquidity`) |
| "Ouronet Master can transact for this account" | DALOS **smart account** (`A_DeploySmartAccount` / `C_ControlSmartAccount` / `C_RotateGuard`) | `01_DALOS.pact:1660-1770`, `CAP_EnforceAccountOwnership` dispatch at `:1647` |
| "walk every member, sequential-within / parallel-across" | the **fed-slice** `Cp_`/`CCp_` shape (explicit slice, order-independent) vs the **cursor-pager** shape (sequential) | `CLAUDE.md` § prefix table, "Recipe axes"; precedent: `VaultRewardsEvictor` (753 nightly per-entity legs) |
| Gasless cronoton shape for a per-account leg | Gas-station **Case 1** — a bare `(ouronet-ns.DSP.AA_...)` call, no header | `OuronetInformational/CronotonSkills/GAS-STATION-CASES.md` |

Nothing above needs to change. The Forge is a **new orchestration layer** that reads a profile and
dispatches into this existing surface — it does not touch Vesta tokenomics, Elite tiers, or any
existing cap.

---

## 2. Naming

**"Chrysopeic Forge" is confirmed as correctly on-theme** — chrysopeia is literally the alchemical
art of transmuting base matter into gold, which is exactly what this does to Raw/Condensed Vesta,
and it sits next to Pythia, Codex, Talos, Khronoton, Demiourgos and DALOS without clashing. Keep
it.

Proposed names for the pieces, open to the owner's preference:

| Piece | Proposed name |
|---|---|
| The module | `CHRYSO` (short, matches the `RPS`/`DSP` one-word house style) |
| The per-account consent/registration record | **Alembic** — the vessel an alchemist primes before a transmutation runs; "the user's Alembic is registered/primed" reads naturally |
| The admin-minted, ID-bearing profile | **Chrysopeic Formula** (mirrors "token", has its own id, "mint a Formula") |
| The personal, slot-bound profile | **Personal Recipe** (not minted, not transferable, lives in one of 7 slots) |
| The cronoton | **The Chrysopeic Sweep** or **Autonomic Transmutation** |

(Table rows below use "Profile" generically for either Formula or Recipe, since they share one
schema — see §6.)

---

## 3. Step 0 — the access precondition, and why it needs no new state

The spec's step 0 — "user grants Ouronet Master the ability to transact for his account" — **is
not new.** It is exactly DALOS's existing smart-account mechanism:

- `A_DeploySmartAccount` / `C_DeploySmartAccount` writes a `DALOS|AccountTable` row with
  `"smart-contract": true` and a `guard` the account's owner chose (`01_DALOS.pact:1660`).
- `CAP_EnforceAccountOwnership` dispatches to `UEV_SmartAccOwn` instead of `UEV_StandardAccOwn`
  whenever `UR_AccountType` is true (`:1647-1653`) — so whatever that guard permits is what
  "owns" the account from every other module's point of view.
- `C_ControlSmartAccount` / `XI_UpdateSmartAccountParameters` toggle three flags —
  `payable-as-smart-contract`, `payable-by-smart-contract`, `payable-by-method` (`:1740-1747`) —
  that already exist for exactly this "who besides my own key may act for me" question.

**Recommendation: do not add a new boolean.** The Chrysopeic Forge's registration should read
`DALOS.UR_AccountType`/the existing guard state as its precondition, not duplicate it in a new
table. Concretely, registration (`C_RegisterChrysopeicAlembic`) should `enforce` that the account
is a smart account under whichever of the three flags the owner confirms means "Ouronet Master may
move this account's funds" (see open question §12.1 — I believe this is `payable-by-method`, by
elimination against what the other two flags gate, but the owner should confirm against the
codex's actual use of the flag rather than me guessing a third time on a flag I did not write).

**And the revocation case needs no read at all.** If the account later rotates its guard away from
Master control (`C_RotateGuard`), the Forge does not need to notice — the cronoton leg's own
downstream calls (`DSP|C_Mint...`, `VST|C_Vest`, …) will themselves fail `CAP_EnforceAccountOwnership`
the moment the guard no longer satisfies it. The leg wraps its whole per-account body in `try` (see
§9) and a failure there **is** the no-op the spec asks for — "detected that the user no longer
gave access" is just "the enforce that already exists threw." This is cheaper and can't drift out
of sync with the real guard, which a mirrored boolean could.

---

## 4. The Forging Profile — full parameter shape

This is the biggest open design surface in the spec, because "how much of what goes where" is
genuinely a lot of knobs. Proposed shape, bucket by bucket. **Every percentage bucket must sum to
exactly 100% or 0%** (0% = "this door/destination unused by this profile") — validated once at
profile write time, never re-checked at execution time.

### 4.1 Raw allocation (door choice)

```
raw-native-pct    : decimal   -- → Door A1, stays liquid
raw-sleeping-pct  : decimal   -- → Door A2
raw-sleeping-years: integer   -- ONE duration for the whole profile (see open question 12.2)
raw-frozen-pct    : decimal   -- → Door A3
```
Must sum to 100. `raw-frozen-pct > 0` on a profile primed by an account currently below Elite tier
3 does not error at prime time (tier changes) — it **falls back to Native** at execution time, and
the leg's output log says so (see §9's fallback rule). Same for `raw-sleeping-years` exceeding the
account's current `UC_MaxSleepYears` cap: clamp down to the cap, do not throw.

### 4.2 Condensed allocation

```
condensed-to-blessed-pct : decimal   -- always 100 in practice; kept as a field rather than a
                                         constant so a future second Condensed door (none exists
                                         today) doesn't need a schema bump
```

### 4.3 Native Vesta destination

```
native-swap-ouro-pct   : decimal
native-wrap-wstoa-pct  : decimal
native-wrap-sstoa-pct  : decimal
native-vault-stake-pct : decimal
native-vault-elite     : bool      -- standard vs Elite mode for the vault-stake slice
native-lp-add-pct      : decimal   -- asymmetric add into OURO-VST, then LP staked
native-lp-elite        : bool
```
All six `*-pct` fields sum to 100.

### 4.4 Sleeping Vesta destination

```
sleeping-lp-pct          : decimal
sleeping-lp-beneficiary  : string   -- REQUIRED when sleeping-lp-pct > 0: Sleeping LP is a
                                        batched Ortofungible and can only be staked for ONE
                                        beneficiary. Defaults to the profile owner but a profile
                                        MAY name someone else (the spec allows this implicitly by
                                        calling out "a singular beneficiary" without saying it must
                                        be the owner).
sleeping-vault-stake-pct : decimal
```
Two fields sum to 100.

### 4.5 Frozen Vesta destination

```
frozen-vault-stake-pct : decimal
frozen-vault-elite      : bool
frozen-lp-pct           : decimal   -- Frozen LP is a true fungible, no beneficiary field needed
frozen-lp-elite         : bool
```

### 4.6 Blessed Vesta destination

```
blessed-stake-pct       : decimal   -- normal Vesta Vault stake
blessed-elite-stake-pct : decimal   -- Elite-Auryn-dispersed stake
```
Only one real destination (the Vesta Vault) with two modes, exactly per spec — no "unstaked"
option, since Blessed has no other use.

### 4.7 The threshold problem — asymmetric liquidity is not free per tick

Asymmetric liquidity costs **1000+ IGNIS every time it is added** (`18_SWPLC.pact`). A profile
with `native-lp-add-pct > 0` or `sleeping-lp-pct > 0` or `frozen-lp-pct > 0` that fires on every
single cronoton sweep pays that cost on whatever trickle of Vesta accrued since the last sweep —
which could be a few cents of reward paying a thousand-IGNIS fee. **This needs a guard the spec
doesn't mention and I'm adding as a recommendation:**

```
lp-batch-minimum : decimal   -- per profile, per LP-bound door (native/sleeping/frozen each keep
                                 their own running "pending for LP" balance in the Alembic row);
                                 the LP leg only fires once the pending balance clears this floor,
                                 otherwise it accumulates and the rest of the profile's legs
                                 (stake, swap, wrap) still run normally that sweep.
```
Everything that is NOT a liquidity-add (swap, wrap, plain vault stake) has no minimum-economic-size
problem the same way, since those don't carry a flat per-call fee of that size — but see open
question §12.3 on whether a floor should exist there too, for IGNIS-cost reasons generally.

---

## 5. Minted (Formula) vs Personal (Recipe) — the settled model

The owner's own reasoning in the spec reached a conclusion I agree with, for the reason stated:
users are already overwhelmed by DeFi surface area, and a permissionless profile market has no
real incentive design that isn't "absolutely too much" (the owner's words). **Settled:**

1. **Only Ouronet Admin mints Formulas** — unlimited count, each gets its own id (same shape as a
   token id), and Admin seeds a starter set of defaults: `MAX-VAULT`, `MAX-LIQUIDITY`,
   `BALANCED-VAULT`, `BALANCED-LIQUIDITY`, `CONSERVATIVE-NATIVE-ONLY`, etc. — named presets a user
   can prime without ever filling in a single field.
2. **A normal user may define, never mint**, up to **7 Personal Recipes**, in slots on their own
   account row, using the identical schema as §4. They edit freely while unprimed by anyone.
3. **A filled Recipe slot cannot be cleared**, only its parameters updated — per the spec,
   verbatim: "once a custom profile fills a slot, it stays there, the slot cannot be cleared, only
   its parameters can be updated."

### 5.1 The escrow-mint flow — written down, SUPERSEDED, kept for the record

The owner described a full permissionless path before superseding it, and asked for everything to
be written down, so here it is — **do not build this**, it is kept only so the reasoning that
rejected it isn't lost:

> A user fills one of their 7 slots, then "orders a mint": picks a name, pays IGNIS + native STOA
> into an escrow account. Admin either **approves** (escrow consumed, Formula minted) or **rejects**
> (escrow released in full back to the user, request closed). The requester may also **cancel**
> a pending request themselves, but only gets back 90% — the other 10% is kept as an anti-spam fee
> for having filed the request at all.

Rejected reason, in the owner's own words: *"there is no incentive for someone to create a minting
profile... we could technically design one, you use my profile i earn 1% royalty on it — because
you are using it, but that would be absolutely too fucking much."* No royalty mechanism is being
built, and without one the escrow-approval machinery is pure overhead with no offsetting benefit —
it is as much Pact to build and test as the entire rest of the Forge for a feature nobody asked to
use. Settled model (§5, points 1–3) replaces it entirely.

---

## 6. Storage — one schema, two tables, one registration table

```pact
(defschema ForgingProfile|Schema
  @doc "Shared by both a minted Formula and a personal Recipe — §4's full parameter set."
  owner             : string      ;; the account that defined it (admin account for a Formula)
  ;; §4.1
  raw-native-pct     : decimal
  raw-sleeping-pct   : decimal
  raw-sleeping-years : integer
  raw-frozen-pct     : decimal
  ;; §4.2
  condensed-to-blessed-pct : decimal
  ;; §4.3
  native-swap-ouro-pct   : decimal
  native-wrap-wstoa-pct  : decimal
  native-wrap-sstoa-pct  : decimal
  native-vault-stake-pct : decimal
  native-vault-elite     : bool
  native-lp-add-pct      : decimal
  native-lp-elite        : bool
  ;; §4.4
  sleeping-lp-pct          : decimal
  sleeping-lp-beneficiary  : string
  sleeping-vault-stake-pct : decimal
  ;; §4.5
  frozen-vault-stake-pct : decimal
  frozen-vault-elite      : bool
  frozen-lp-pct           : decimal
  frozen-lp-elite         : bool
  ;; §4.6
  blessed-stake-pct       : decimal
  blessed-elite-stake-pct : decimal
  ;; §4.7
  lp-batch-minimum  : decimal
  ;; bookkeeping
  usage-count       : integer   ;; how many Alembics have this primed — only relevant for Formulas
  locked            : bool      ;; true once usage-count > 0 AND owner is not Admin (§7)
)

(deftable Chryso|Formula:{ForgingProfile|Schema})      ;; key: formula-id (minted, Admin-only insert)
(deftable Chryso|PersonalSlot:{ForgingProfile|Schema}) ;; key: (account, slot-index 1..7)

(defschema Chryso|AlembicSchema
  @doc "One row per registered account. Primed target is a tagged union over the two tables."
  registered-at    : integer
  primed-kind      : string      ;; "formula" | "personal" | "" (BAR — not yet primed)
  primed-id        : string      ;; formula-id, OR the slot index as a string, per primed-kind
  pending-native-lp   : decimal  ;; §4.7 accumulators, one per LP-bound door
  pending-sleeping-lp : decimal
  pending-frozen-lp   : decimal
  enabled          : bool        ;; owner's own pause switch, independent of the DALOS guard check
)
(deftable Chryso|Alembic:{Chryso|AlembicSchema})       ;; key: account
```

### 6.1 Who may edit a Profile row

Per spec, verbatim: *"the owner if the profile is not in use... if in use, owner cannot modify
unless it's the Ouronet Admin."* That is exactly `usage-count = 0` for the owner path, and Admin
bypasses the check unconditionally — both already expressible as one `enforce-one` in the client
defcap, no new mechanism needed. A Personal Recipe slot has no equivalent lock on **existence**
(the slot itself, once filled, is permanent per the spec) but the same `usage-count` lock applies
to **editing its parameters** once someone (even the owner priming their own Recipe) has it primed
— re-reading the spec, the lock sentence was written about minted Formulas specifically; whether it
should also apply to a Recipe the owner primed for THEMSELVES is open — see §12.4.

---

## 7. Registration and priming — the two-step join

```
C_RegisterChrysopeicAlembic(account)
    enforce: account is a Smart Account under the confirmed DALOS flag (§3)
    enforce: account has no existing Alembic row
    insert Chryso|Alembic  { primed-kind: "", primed-id: "", enabled: true, pending-*: 0.0, ... }

C_DefinePersonalRecipe(account, slot 1..7, params...)
    enforce: account has an Alembic row (registered)
    enforce: slot is either empty, OR owner == account AND usage-count == 0
    validate every §4 bucket sums to 100 or 0 (UEV_ValidateProfileShape, one function, reused by
      both this and A_MintFormula)
    write Chryso|PersonalSlot (account, slot)

C_PrimeForgingProfile(account, kind, id)
    enforce: account has an Alembic row
    if kind == "formula": enforce formula-id exists; increment its usage-count
    if kind == "personal": enforce slot (account, id) exists and belongs to account
    if the Alembic was already primed to something else: decrement THAT target's usage-count first
      (only meaningful for formula → formula/personal switches; a Personal Recipe's own
      usage-count tracking only matters if §12.4 decides recipes get the same lock)
    update Chryso|Alembic { primed-kind: kind, primed-id: id }
```

`A_MintChrysopeicFormula(patron, executor, params...)` is the Admin-only mirror of
`C_DefinePersonalRecipe`, writing into `Chryso|Formula` with a fresh generated id (same id-minting
pattern as a token id elsewhere in the tree — reuse whatever `UDC_Makeid`-style constructor is
already standard, not a new one).

---

## 8. Module placement

**Recommendation: a new citizen module alongside DSP, in `2_CITIZEN/Stage_Z/`** — e.g.
`04_CHRYSO.pact`, deployed after `03_DSP+.pact` (it calls into DSP's forge doors and needs them
live first).

Reasoning: the Forge's own leg function is, in shape, identical to `AA_StoicismFullRewardFlow` and
`AA_OuroMinterStageTwoLeg` — a single admin-callable orchestration entrypoint that sequences calls
across Stage 1 Talos (`VST`, `SWPU`, `LIQUID` stake/swap/wrap) and Stage 2 Talos (LP farm staking),
gasless-sponsored as a bare Case 1 `(ouronet-ns.DSP...)`-prefixed call or, if placed in its own
module, needs its own prefix added to the gas station's Case 1 whitelist (see open question
§12.5 — this is a **gate-level decision**, not a Pact-source one, since Case 1's four prefixes are
hardcoded literals in `DALOS.GAS_PAYER`). Putting it in `DSP+` directly sidesteps that by reusing
the prefix that is already whitelisted, at the cost of growing an already-large citizen module
further — check `04_RPS.pact`-style headroom math (see `HANDOFF-aqp-short-long-split.md` §1) against
`03_DSP+.pact`'s current byte count before committing to either option.

---

## 9. The Cronoton — per-account leg, fed-slice, no-op on revocation

```pact
;; Heavy (AA_) because it reads Elite tier + balances + the primed profile's own table, at depth.
(defun AA_ChrysopeicForgeLeg (account:string)
    (let ((outcome (try "chryso-noop" (XI_ChrysopeicForgeRun account))))
      (format "{}: {}" [account outcome]))
)
```

- **Preflight inside `XI_ChrysopeicForgeRun`**: Alembic exists, `enabled = true`, `primed-kind` is
  not BAR, and the account has a non-zero pending Raw/Condensed balance. Any of these failing is a
  clean early return, not a `try`-caught abort — only the DOWNSTREAM calls (the actual
  forge-door + destination calls, which are the ones that can fail on a revoked guard) go inside
  the `try`.
- **Within one account, strictly ordered**: forge doors first (burns Raw/Condensed, mints the four
  Vesta variants), then each variant's destination calls, in the order §4 lists them. A later step
  reading an earlier step's minted amount is exactly the "defpact step" shape (billing shape E) or
  a plain sequential `let` inside one transaction — either is fine; needs an actual gas measurement
  before choosing, since a long chain of `C_` calls in one tx is exactly the "deploy is cheap,
  execution gas isn't" curve the rest of this repo is careful about.
- **Across accounts, independent and parallel**: this is a **fed-slice**, not a cursor-pager — the
  Hub-side scheduler (or an admin `Cp_ChrysopeicSweepSlice([account1, account2, ...])` wrapper) owns
  chunking and may fire N accounts' legs as N separate cronoton transactions in the same block
  window, exactly like the 753-per-night `evict-*` campaign already does for `VaultRewardsEvictor`.
  **Do not build a sequential cursor-pager for this** — a cursor pager is for when later pages
  depend on earlier ones' progress marker; nothing about Alice's leg depends on Bob's.
- **No-op semantics**: `try` catches the enforce failure a revoked guard produces inside the
  downstream calls, and the leg's own output string says so (`"account: SKIPPED - <error>"`) rather
  than aborting the whole batch transaction that account happened to share with others — which is
  one more reason each account should be its own transaction rather than N accounts folded into one
  `let`: a hard abort inside a shared transaction would roll back every account in it, which is the
  opposite of "no-op is a per-account outcome."

---

## 10. Validation rules, collected

1. Every §4 percentage bucket sums to exactly 100.0 or 0.0 — checked once, at
   `C_DefinePersonalRecipe` / `A_MintChrysopeicFormula` write time.
2. `raw-sleeping-years` is clamped to the account's **live** `UC_MaxSleepYears` at execution time,
   never at profile-write time (the cap is a function of the account's Elite tier, which moves).
3. `raw-frozen-pct > 0` executed below Elite tier 3 redirects that slice to Native, logged, never
   thrown.
4. `*-elite` flags requesting Elite mode on a stake smaller than the Elite minimum (spec: "Elite
   requires an amount greater than 1") fall back to standard mode for that slice, same
   redirect-and-log rule as #3 — consistent handling beats two different fallback shapes for what
   is the same kind of gate.
5. A Formula or Recipe with `usage-count > 0` rejects an edit from anyone but Admin (§6.1).
6. A filled Personal Recipe slot rejects deletion unconditionally — only parameter updates are ever
   accepted (per spec, verbatim).

---

## 11. Things intentionally NOT designed yet

- The exact Pact representation of "percentage of a dynamically-sized Raw/Condensed amount" — likely
  `floor(amount * pct / 100.0, precision)` with a remainder-to-last-bucket rule so six buckets of
  16.666...% don't lose dust each sweep. Needs the same rounding discipline as
  `UC_VestaForgeOutput`'s own floor-not-round comment in `03_DSP+.pact:3084`.
- Whether a single cronoton leg does ALL of forge+destinations in one transaction, or splits into
  a `defpact` (multi-step, billing shape E) the way `MTX-SWP`'s 8 pool ops already do. This is a
  gas measurement question, not a design one — measure before deciding.
- The IGNIS price key(s) this whole flow bills under, and whether the Forge leg is billed to the
  account's own IGNIS balance or run under `GASLESS-PATRON` the way `AQP-EVCT|AA_FullEvictRewards`
  already does for a comparable "admin sweeps everyone, nobody pays per-call" shape.

---

## 12. Open questions for the owner — answer these before any Pact is written

1. **Which DALOS smart-account flag means "Ouronet Master may transact for me"?** §3 guesses
   `payable-by-method` by elimination; this needs the owner's confirmation, not another guess,
   since getting it wrong gates the whole feature on the wrong boolean.
2. **One `raw-sleeping-years` per profile, or multiple sleeping tranches at different durations?**
   §4.1 assumes one for simplicity. If a user wants to split Raw across two different sleep
   durations, the schema needs a list instead of a scalar, and the execution loop changes shape.
3. **Does `lp-batch-minimum` deserve a sibling minimum on the non-LP legs too** (plain swaps/wraps/
   vault-stakes), for the same per-call IGNIS reason, or is LP genuinely the only cost-disproportionate
   door? My read of the IGNIS pricing doc suggests LP is uniquely flagged ("1000+ IGNIS every
   time") while the others are not called out the same way, but this should be checked against
   `IGNIS-PRICING.md`'s actual price list before relying on that reading.
4. **Does the "owner cannot edit while in use" lock also apply to a Personal Recipe the owner
   primed for themselves**, or only to a minted Formula being used by OTHER people? The spec's
   wording was about Formulas; extending it to self-primed Recipes is my inference, not stated.
5. **Module placement** — inside `DSP+` (reuses the already-whitelisted gas-station Case 1 prefix,
   costs `DSP+` byte headroom) vs a new module with its own prefix added to `DALOS.GAS_PAYER`'s
   Case 1 list (clean separation, requires a gate-level change to the gas station itself, which is
   a bigger ask than adding a Pact module). §8 leans toward reusing `DSP+` but this is the owner's
   call.
6. **Sleeping LP's named beneficiary** — should a profile be allowed to name someone OTHER than its
   own owner as the beneficiary (as §4.4 allows per a literal reading of the spec), or should that
   field always equal the owner and the "singular beneficiary" language just be explaining the
   Ortofungible's own constraint rather than inviting a third-party gift? If it can be a third
   party, this needs its own consent story (is the beneficiary notified? can they refuse?) that
   nothing in the spec addresses.

---

## 13. Suggested next step

Once §12 is answered: write the schemas and the single validation function
(`UEV_ValidateProfileShape`) first, in REPL, with no Talos wiring yet — get the percentage-sum and
Elite-gate-fallback rules pinned by assertions before a single token moves. That is the project's
own greenfield order (CLAUDE.md § "Greenfield feature workflow"): schemas → client surface → readers
→ one `C_` end-to-end at a time. The Forge has an unusually large parameter surface for its first
`C_`, so get Profile validation airtight before touching any of the eight-plus downstream door
calls it will eventually sequence.
