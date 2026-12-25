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

## 2. Step 0 — the access precondition: the SUPER-EXECUTOR

**SUPERSEDED (2026-12-24, same day): the shared-master-key and HD-seed-per-account-key options
below were the first idea and both are replaced by the super-executor mechanism in §2.1.** Kept
for the record because the reasoning that rejected them matters: both required knowing, in
advance, which keys would ever need to exist, which meant pre-generating key material before
anyone had registered to use it — real key-management overhead for a problem that turns out not to
need any new keys at all.

> *Original options, superseded:* a **shared Ouronet Master key** every registered account adds to
> its own guard (simple, but "one key, many accounts" is an obviously linkable operator
> footprint); or a **Chrysopeic Seed Chainweb**, one HD seed deriving a distinct key per
> registering account (safer-looking externally, but requires a key ledger and pre-provisioning
> keys ahead of registration — the exact circularity the owner flagged: *"we'd need to have a
> list at hand with the keys that were to be assigned... meaning the keys must be created in
> advance."*)

### 2.1 The super-executor — one account, no new keys, scoped by which functions may use it

The fix is to stop asking "which key does Bob's guard trust" and ask instead "who else may PROVE
account ownership for Bob, for a narrow, enumerated set of operations." That is a change to
**where ownership gets proven**, not to Bob's guard at all — and it needs exactly one new
account-wide identity (`CHRYSO`, the Chrysopeic Smart Ouronet Account), never one per registrant.

**Why this also fixes the danger in the owner's own first sketch.** Baking a
`compose-capability (ChrysopeicController)` into a shared Talos function (e.g. the swap function)
would widen or gate that function **for every caller**, not just CHRYSO — the owner caught this
themselves ("anyone calling that swap function could make the swap for anyone... I'm not sure how
we can pull this off"). The fix is not a bigger capability-ledger, it's narrower: don't touch the
shared function's capability graph at all. Add a **second, separate** ownership-proof function,
and call it from an explicit, short, enumerated list of forge-eligible leg functions ONLY —
`C_RotateGuard`, `C_RotateGovernor`, plain transfers to a third party, and every admin function
never call it, so a super-executor can never rotate a guard or move funds to someone else's
account, structurally, regardless of configuration.

**REVISED 2026-12-24, round 4 of feedback: the registry is demoted from a GATE to a LABEL.**
Original framing required the named account to appear in an admin-curated whitelist before its
guard could ever satisfy the OR-check. Corrected per the owner: *"any user should be able to
allow whatever super executor he trusts to govern him... allow adding any Smart Account, but tag
it as trusted super-executor, if it appears in our list."* This generalizes the whole mechanism —
it is no longer CHRYSO-specific at all. **Super-executor becomes a general DALOS primitive**: "I
delegate my true/ortofungible spending authority, within the enumerated debit gates (§2.2), to any
Smart Account I personally choose to trust" — the same category of decision as approving a
spending allowance to a contract on any other chain. CHRYSO is simply the first, Ouronet-blessed
example; nothing in the mechanism is special to it.

```pact
;; DALOS — the SHORT config row survives, but its JOB changes: pure UI label, never consulted by
;; enforcement. "Few entries, read often (by a client wanting to show a trust badge), written
;; almost never by Admin" is still textbook SHORT (STORAGE-PATTERNS.md) — just no longer a gate.
(defschema DALOS|SuperExecutorTrustedSchema
  trusted : [string])
(deftable DALOS|SuperExecutorRegistry:{DALOS|SuperExecutorTrustedSchema})  ;; ONE row, admin-written

(defun UR_IsSuperExecutorTrusted:bool (account:string)
    @doc "Admin-vetted, informational only. A client/UI question, never an enforcement input."
    (contains account (at "trusted" (read DALOS|SuperExecutorRegistry DALOS|SE-KEY))))

;; Field on the ONE shared DALOS|AccountTable schema every account already has. The ONLY
;; restriction on CONTENT: every name in the list must itself be a Smart Account — enforced at
;; the WRITE path, not by the (now-advisory) registry:
super-executors : [string]   ;; Bob's own list, any Smart Account he chooses to trust. ALWAYS []
                                 for a Smart Account naming its own list — refused at write time.
                                 Revoked by EDITING THIS LIST — a plain self-authorised write
                                 proven by Bob's own ordinary guard. His real guard is never
                                 touched by this mechanism, which is why revocation here is SAFER
                                 than the guard-based framing from the very first draft.

(defun XI_WriteSuperExecutors (account:string new-list:[string])
    (require-capability (SECURE))
    (map (lambda (x:string) (enforce (ref-DALOS::UR_AccountType x)
                                      (format "{} is not a Smart Account" [x])))
         new-list)
    (update DALOS|AccountTable account {"super-executors": new-list}))

;; Built from a combinator that ALREADY EXISTS — U_G.pact:124,136, UEV_Any / UEV_GuardOfAny,
;; "succeeds if at least one guard in the list is satisfied." No whitelist filter anymore — try
;; every account Bob has named, full stop.
(defun UEV_SuperExecutorOwn (account:string)
    (let ((named:[string] (UR_SuperExecutors account)))
        (enforce (> (length named) 0) "No super-executor registered for this account")
        (ref-U|G::UEV_Any (map (UR_AccountGuard) named))))

;; A NEW, SEPARATE entrypoint — does not replace CAP_EnforceAccountOwnership, and nothing calls
;; this except the enumerated forge-eligible leg functions (§2.2).
(defun CAP_EnforceAccountOwnershipOrSuperExecutor (account:string)
    (enforce-one "ownership-or-delegated"
        [ (CAP_EnforceAccountOwnership account)
        , (UEV_SuperExecutorOwn account) ]))
```

**No new parameter on any of the 700+ existing client entrypoints.** The existing
`patron`/`executor`/`executee` trio already covers this: CHRYSO is `patron` (already a solved
pattern — exactly what `GASLESS-PATRON` already does for gas sponsorship today); Bob stays
`executor` AND `executee`, exactly as if he had clicked the button himself, so Explorer continues
to show the real owner whose position changed. The only new thing is *how* "`executor` = Bob" gets
proven when Bob did not sign this particular transaction.

**This is the "mind control" the owner described, and it is fine, precisely because it is scoped
two independent ways — REVISED from three, since the registry is no longer a gate (above)**:
(1) Bob's own opt-in list, revocable by him alone without touching his real guard, naming any
Smart Account HE chooses to trust (his own risk, by design, same as approving a spending allowance
to any contract); (2) the enumerated call-site list (§2.2), so even a fully-trusted super-executor
can only ever drive the specific true/ortofungible-spend operations, never a guard rotation or an
arbitrary-destination transfer. The admin registry is a THIRD thing, but informational, not a
security layer: it tells a client which super-executors are Ouronet-vetted so it can show a trust
badge, nothing more — removing it would change what the UI can *display*, not what the chain
*permits*.

### 2.2 The real chokepoint map — VERIFIED by reading the actual debit/transfer bodies, not inferred

The naive version of this ("find where `CAP_EnforceAccountOwnership` is called and add the
OR-path there") is wrong at the granularity it was first stated. There are **~150 direct call
sites across 31 files**, and most of them gate entity administration (FVT/SCORE's `owner`,
`owner-konto` checks — who may rebrand or reconfigure a position, not who may spend a balance),
which must **never** accept a super-executor. The real surface is only the sites that gate an
actual **true-fungible or ortofungible balance debit**, and that surface is **asymmetric between
the two token kinds** — verified by reading `05_DPTF.pact`, `09_TFT.pact` and `06_DPOF.pact`
directly, not by sampling grep hits.

**True-fungible (DPTF) — collapses to ONE real gate, and a genuine redundancy falls out along the
way.** `DPTF|C>X-TRANSFER` (`09_TFT.pact:512-524`) is composed **only** by the six
`CLASS-*-TRANSFER` capabilities, which are used **only** by `C_Transfer`. `C_Transfer`'s own write
(`:1522`) **always** calls `XB_DebitTrueFungible` → `DPTF|C>DEBIT` (`05_DPTF.pact:1044`), which
**independently re-derives and re-checks the identical sender** at `:1079`. `DPTF|C>CREDIT`
(`:1097`) has **no** ownership check at all, which is why `X-TRANSFER`'s *receiver*-side
conditional check (lines 521-524, for a `method`-flagged smart-account receiver) is the only
protection for that half and must stay. **Net: `X-TRANSFER`'s sender-side line 520 is dead weight
for its one and only caller — safe to remove, as a separate, deliberately-scoped cleanup (see
§2.2.1) — leaving `DPTF|C>DEBIT` as the single sender gate for every true-fungible debit path**
(plain transfer, multi-transfer, transmute, and wipe all already relied on it alone; multi-transfer
never duplicated the check the way single-transfer did, confirmed by `:467`'s own comment,
*"Ownership (included in the <XB_DebitTrueFungible>)"*).

**Ortofungible (DPOF) — does NOT collapse, because whole-nonce movement bypasses the debit/credit
pair entirely.** `XI_TransferWholeNonces` (`06_DPOF.pact:2412`) — the write shared by both
`C_Transfer` and `C_BulkTransfer` — does **raw** supply/nonce-holder writes
(`XI_UpdateAccountSupply`, `XI_UpdateNonceHolder`) and never composes `DPOF|C>DEBIT` at all. So:

| capability | line | is this redundant with something else? |
|---|---|---|
| `DPOF\|C>TRANSFER` (whole-nonce, used by `C_Transfer`) | `:1105` | **NO** — the only ownership proof `XI_TransferWholeNonces` ever gets |
| `DPOF\|C>BULK-TRANSFER` (used by `C_BulkTransfer`, confirmed calling the SAME raw write in a loop) | `:1128` | **NO** — same reason |
| `DPOF\|C>DEBIT` (used only by `DPOF\|C>TRANSMIT`, the amount-based split/combine path) | `:997` | already clean — `C>TRANSMIT` itself (`:1083`) has no direct check of its own, relies purely on this |

**None of these three can be collapsed into the others — they protect three structurally
different write shapes, not three copies of one check.** This matters concretely: Sleeping LP is a
batched Ortofungible (§4.4), so whichever of these three paths it actually moves through must be
on the list the Forge patches — it cannot be assumed covered by "the debit function" the way true-
fungible can.

**The confirmed, final shape:**

| token kind | real sender-ownership gates (after the DPTF cleanup) | where the OR-variant goes |
|---|---|---|
| True-fungible | **1** — `DPTF\|C>DEBIT` | 1 place |
| Ortofungible | **3** — `DPOF\|C>TRANSFER`, `DPOF\|C>BULK-TRANSFER`, `DPOF\|C>DEBIT` | 3 places |

#### 2.2.1 The DPTF cleanup is real, safe, and separate from the Forge — do not bundle it

Removing `X-TRANSFER` line 520 is a legitimate gas optimization (every plain transfer in the
system currently pays `CAP_EnforceAccountOwnership`'s full cost — a table read plus
`enforce-guard` — **twice**) that fell out of this investigation, but it is an edit to the single
most security-critical code path in the repository, and the project's own history
(`DPTF|C>CLEAR-DISPO`'s ownership-order bug, the coinbase schema-column mainnet halt, the PureV64
dot-call incident) is a record of exactly this class of "small, locally-reasonable" edit going
wrong when rushed. **Before it is ever touched**: confirm no other caller composes `X-TRANSFER`
outside the six `CLASS-*-TRANSFER` capabilities (verified for the ones found; not exhaustively
re-verified against future additions), pin current behaviour with a REPL assertion first, make the
edit, confirm the suite is still green, and run it through the normal deploy-round discipline
(`HOW-DEPLOY-ROUNDS-WORK.md`) like any other sovereign change. **This is its own work item, not a
Forge dependency** — the Forge needs the OR-variant added wherever the real gates are, whether or
not the DPTF duplicate is ever cleaned up. If it never gets cleaned up, the Forge still works; it
just means patching 2 true-fungible lines instead of 1.

### 2.2.2 The enumerated call-site list — needs the same discipline as `_patronslots.py`

The four (soon, after §2.2.1, four-or-five) real gates above are now known by name and line
number, but keeping that list CORRECT over time — as the codebase evolves, as new debit-style
capabilities get added — is itself a small, dangerous, must-stay-enumerated surface, exactly the
shape `_patronslots.py` already exists to police for a different exception list (`CLAUDE.md`'s own
words: *"a registry of every such site... fatal on an unregistered new one"*). **Recommendation: a
sibling check, not a new idea** — whatever enumerates `_patronslots.py`'s sites should gain (or be
joined by) an equivalent for this list, fatal in the gate the moment a new true/ortofungible debit
capability is added without a deliberate decision about whether it needs the OR-path too.

### 2.3 What this removes from scope

No Hub Codex HD-derivation work, no per-account key ledger, no pre-provisioning problem — the
entire concern from the superseded §2 options evaporates, because every registered account names
the SAME one super-executor account by string, and that account's own guard is CHRYSO's business
alone, decoupled from how many thousands of accounts ever point at it.

Revocation needs no on-chain watcher: the next chained-cronoton step that needs an account's
authority simply fails `CAP_EnforceAccountOwnershipOrSuperExecutor` the moment Bob has removed
`CHRYSO` from his list, and the Hub records that step (and the rest of that account's chain for
the sweep) as skipped — the same no-op behaviour as before, now resting on a safer revocation
primitive.

**New open question this raises, replacing §12.1**: this is a change to DALOS's own public
surface (a new table, a new account field, two new functions), which means an **interface version
bump and the cascade check** (`ouronet-interface-cascade`) before a line of it is written — small
in scope, but DALOS is named by a lot of interfaces, so the cascade should be measured, not
assumed, the same way `HOW-DEPLOY-ROUNDS-WORK.md` insists on for any sovereign change.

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
to the downstream destination legs (swap/wrap/stake/LP-add) — **the forge doors themselves get a
separate, lower-numbered floor, §9.1b below**, not this user-configurable one.

#### 9.1b The forge-floor — a SEPARATE, fixed floor for the forge doors, resolved 2026-12-25

**RESOLVED, superseding the earlier open question of whether `ignis-reserve-floor` should also
gate forging**: no — forging gets its own, distinct floor, for a different reason than §9.1's.
Owner, 2026-12-25: *"forge doors are exempted [from `ignis-reserve-floor`] or should have another
floor... forge, but always remain above 1000 ignis... if forging drops below 1000 ignis, it's made
a no-op."*

```pact
CHRYSO|FORGE-FLOOR = 1000.0   -- a GLOBAL protocol constant, same treatment as §9.2's K/K' —
                                  NOT a per-account Alembic field. Admin-tunable if ever needed,
                                  but not something each user sets individually.
```

**Why this is a genuinely different floor, not just a lower-numbered duplicate of §9.1**:
`ignis-reserve-floor` protects the account's general IGNIS buffer — a personal risk preference.
The forge-floor protects something else: forging without a *meaningful* amount of IGNIS left over
produces a **stranded result** — Vesta gets converted out of Raw/Condensed, but there's nothing
left to swap, stake, or add it to liquidity with, so the forge technically succeeded while
accomplishing nothing the rest of the profile could act on. A flat, higher, non-configurable floor
specifically on the forge doors exists to make that "succeeded but stranded" outcome rare, not to
protect the user's own chosen buffer — which is why it is a protocol constant rather than a
personal setting; this is Ouronet's own guardrail on what a "finished" forge sweep looks like, not
the user's.

Mechanically identical check to §9.1 (preview via the forge door's own `URCi_*`/equivalent, skip
if post-operation balance would fall below `CHRYSO|FORGE-FLOOR`), just a different, fixed
threshold and a different justification.

### 9.2 LP value gate — REVISED 2026-12-24, round 4 of feedback. Dynamic multiplier, not a flat
STOA floor; no `/local` dry run needed at all.

The original framing (*"we should burn 1000 IGNIS every day to add 0.001 Vesta asymmetric
liquidity, that would be dumb"*) is unchanged. Everything about HOW to check it is replaced —
the mechanism below is cheaper, more precise, and needs no on-chain or `/local` simulation.

**The preview function already exists, and gives both numbers in one call.**
`SWPLC.URCi_Add{Standard,Iced,Glacial,Frozen,Sleeping}LiquidityClad` (`18_SWPLC.pact:100-104`) is a
pure, read-only preview — not a `/local` dry run of the mutating call, a dedicated quote function
— returning `object{SwapperLiquidityV4.CompleteLiquidityAdditionData}`
(`17_SWPL.pact:67-87`), which already carries:

```pact
primary-lp:decimal              secondary-lp:decimal      ;; the EXACT LP output
total-ignis-tax-needed:decimal                            ;; the EXACT cost for THIS add,
                                                           ;; asymmetric deviation fees included
```

One call gives the real LP output AND the real cost for this specific add — no separate IGNIS
preview, no simulated mutating transaction. This also makes the earlier open question ("is
`RPS.URC_MemberStakedStoaValue` reusable for a not-yet-staked amount") moot — that function isn't
needed; this is the purpose-built one, sitting right next to the thing it previews for.

**The threshold is a DYNAMIC multiplier of THIS add's own real cost, not a flat STOA number** —
corrected per the owner, 2026-12-24: per-account IGNIS discounts mean no single "mean cost"
assumption holds across users, so the multiplier has to apply to the live, per-add
`total-ignis-tax-needed`, never a hardcoded dollar/STOA figure.

**The conversion uses the one canonical STOA/USD reader already used ~40 places across the
tree** — `U|CT::UR_STOA-PID|Price` (the DIA oracle stub, cited directly inside `UC_StoaPrice`,
`02_IGNIS.pact:1612-1636`). Its own doc comment: *"when a real price lands the AMOUNT moves but
the VALUE holds."* **This is forward-compatible with the planned Unity migration for free**: PID
is a hardcoded constant today (`0.1`) specifically because Ouronet is a closed ecosystem with no
external price oracle; once Unity's own SSTOA/UNITY pool goes live (block 1,000,000 genesis, per
`UNITY-VESTA-ECONOMY.md`), PID is superseded by a pool-derived PIU (Price In Unity) and **every
caller of `UR_STOA-PID|Price` updates automatically, including this check** — CHRYSO depends on
the one abstraction the rest of the system already depends on, rather than inventing its own.

```
stoa-price-usd  = U|CT::UR_STOA-PID|Price()
lp-stoa-value   = (primary-lp or secondary-lp) × (SWP.UR_StoaValue(swpair) / lp-total-supply)
                     -- lp-total-supply reader: NOT YET LOCATED, see §12
ignis-cost-usd  = total-ignis-tax-needed / 100.0          -- 1 IGNIS = 1 cent
threshold-stoa  = (K × ignis-cost-usd) / stoa-price-usd   -- same shape as UC_StoaPrice itself
allow this sweep's add when: lp-stoa-value ≥ threshold-stoa
```

**`K` is a fixed, GLOBAL protocol constant, not a per-account Alembic field** — confirmed by the
owner: *"we should use a 5x for K and 10x for K' as constant."*

**The cooldown — per LP-bound door, resets on every successful add:**

| state | K |
|---|---|
| no add from this door in the last **7 days** | **5** |
| an add from this door happened within the last 7 days | **10** |

Any successful add (whichever `K` cleared it) resets the 7-day window. This is deliberately a
TIME-gate stacked on a VALUE-gate, not either alone: a door that clears the baseline 5× bar daily
would otherwise spam-add; requiring 10× inside the cooldown forces real accumulation before a
second add is justified within the same week, while a door that accumulates something genuinely
large can still clear the higher bar and not wait out the full week needlessly.

If the check fails, the Vesta earmarked for that door is **not lost** — it accumulates (the
Alembic's `pending-*-lp` balance, unchanged from the first draft) and is re-offered to the same
check next sweep, now larger, with a freshly-recomputed real cost from the Clad preview (amounts
change, so `total-ignis-tax-needed` is recomputed each time, never cached).

### 9.3 The Alembic schema, revised again

```pact
(defschema Chryso|AlembicSchema
  registered-at          : integer
  primed-kind            : string   ;; "formula" | "personal" | "" (not yet primed)
  primed-id              : string
  enabled                : bool     ;; owner's own pause switch
  ignis-reserve-floor    : decimal  ;; §9.1 — applies to every leg
  pending-native-lp      : decimal
  pending-sleeping-lp    : decimal
  pending-frozen-lp      : decimal
  native-lp-last-add     : integer  ;; block-time of last successful add, per LP-bound door —
  sleeping-lp-last-add   : integer  ;; drives the 7-day cooldown lookup in §9.2. 0 / absent means
  frozen-lp-last-add     : integer  ;; "never added", which must read as "cooldown already elapsed"
)
(deftable Chryso|Alembic:{Chryso|AlembicSchema})   ;; key: account
```

`lp-minimum-value-stoa` is REMOVED from this schema — superseded by the dynamic `K`/`K'` global
constants in §9.2; there is nothing left for a per-account field to hold.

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

**CONFIRMED 2026-12-24, UPDATED 2026-12-25 — the actual trigger to revisit this, named explicitly
rather than left as "later":** (1) V80 ships and is wired into OuronetUI (the DEB/booster
allocation rework — `HANDOFF-deb-boost-allocation.md` / `HANDOFF-v80-ui-rewire.md`); (2) Pythia's
new infrastructure is finalised; (3) Elite Staking itself is wired into and finalised on the UI.
**Only then** does this section's design work start. Not "whenever it feels ready" — those three
are the actual gate. (The Pythia link is the owner's own addition, 2026-12-25 — not yet explained
in this document why Elite custody recall specifically depends on it; worth asking the owner to
fill in the reasoning whenever this section is actually picked back up, so the trigger is
understood and not just satisfied by coincidence.)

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

**CLOSED, 2026-12-24:**
- ~~Shared Master key vs seed-derived per-account key~~ — superseded entirely by the
  super-executor mechanism (§2.1). Neither option is built; there is no per-account key at all.
- ~~Confirm the two new file slots~~ / ~~CHRYSO as Core + TS02-C5 as Talos~~ — **CONFIRMED**:
  `CHRYSO` (Core) + `TS02-C5` (Talos) for every CHRYSO-facing client function. Exact file paths
  (`1_SOVEREIGN/STAGE_02/2_Core/04_CHRYSO/01_CHRYSO.pact`,
  `1_SOVEREIGN/STAGE_02/3_Talos/07_TS02-C5.pact`) stand as proposed in §3 unless the owner flags
  otherwise before the first file is created.
- ~~Is the "owner cannot edit while in use" lock also apply to a self-primed Recipe~~ —
  **CONFIRMED**: the lock applies ONLY to minted Formulas. Personal Recipes are editable by their
  owner at any time, unconditionally — whoever has one primed reads its current state live.
- ~~`super-executors` field scope~~ — **CONFIRMED**: it is a field on the one shared
  `DALOS|AccountTable` schema every account has, not a Standard-only field; it is simply always
  `[]` for a Smart Account, enforced at the write path (§2.1).
- ~~Keep the Admin-curated whitelist as a GATE?~~ — **RESOLVED, differently than proposed**: not
  as a gate. Demoted to an informational "trusted" label (§2.1) — any user may name any Smart
  Account as their super-executor at their own trust and risk; the registry only drives a UI
  badge for the ones Ouronet itself vets.
- ~~Is `RPS.URC_MemberStakedStoaValue` reusable for the LP-value check?~~ — **MOOT**. Replaced
  entirely by `SWPLC.URCi_Add*LiquidityClad`'s `CompleteLiquidityAdditionData` (§9.2), which gives
  the exact LP output AND the exact IGNIS cost in one read-only call — no RPS dependency, no
  `/local` simulation of the mutating call needed.
- ~~Is the LP-value threshold a flat STOA/IGNIS number?~~ — **RESOLVED**: no. It is a dynamic
  multiplier (`K=5` baseline / `K=10` inside a 7-day per-door cooldown) of THIS add's own live
  `total-ignis-tax-needed`, because per-account IGNIS discounts mean no flat "mean cost" holds
  across users (§9.2).
- ~~Does the IGNIS-to-STOA conversion need a new oracle?~~ — **RESOLVED**: no. Ouronet has no
  external price oracle (closed ecosystem since leaving Kadena), so PID is a protocol constant
  today (`U|CT::UR_STOA-PID|Price`, `$0.10`) and will become a Unity-pool-derived PIU after the
  Unity genesis — CHRYSO depends on that one existing, already-used-everywhere reader, not a new
  mechanism, and inherits the eventual migration for free (§9.2).

**CLOSED, 2026-12-25:**
- ~~The LP token's total-supply reader~~ — **FOUND**: `SWP.URC_LpCapacity(swpair)`
  (`15_SWP.pact:1183`) = `DPTF::UR_Supply(UR_TokenLP(swpair))`. §9.2's formula is now fully
  sourced, no gaps.
- ~~Is the billing-side IGNIS peg coupled to the generation-side OURO-tied mint algorithm?~~ —
  **CONFIRMED DECOUPLED, verified against source**: `OUROBOROS.pact:441-456`
  (`URCv_Compress`) has exactly the `max(1.00, ouro-price)` floor logic described, but it governs
  compressing IGNIS↔OURO between balances a user already holds — unrelated to
  `UC_IgnisPrice`/`UC_IgnisDeter`, the flat billing mechanism `total-ignis-tax-needed` is built
  from. No interaction with §9.2's math.
- ~~Does `ignis-reserve-floor` gate the forge doors too?~~ — **RESOLVED, differently than
  framed**: not that floor. The forge doors get their own, separate, FIXED, global floor
  (`CHRYSO|FORGE-FLOOR = 1000`, §9.1b) — a different number for a different reason (preventing a
  "forged but stranded with nothing left to act on it" outcome, not protecting the user's own
  chosen buffer).

**STILL OPEN:**
1. **Elite-custody recall (§10.1) — prime-and-wait vs a new batched AQP recall function vs. an
   on-demand out-of-cycle sweep (a third option raised 2026-12-25)?** Stays deferred along with
   the rest of §10 until V80, Pythia's new infrastructure, AND Elite Staking UI all land (§10's
   updated three-part trigger) — not decided even provisionally yet.
2. **The DPTF cleanup (§2.2.1)** — schedule it as its own, separately-reviewed work item whenever
   convenient; it is not a Forge dependency either way. (Owner asked for this to be explained
   again in plain terms, 2026-12-25 — see the conversation for the plainer restatement; the
   substance in §2.2.1 is unchanged.)

---

## 13. Suggested next step

Unchanged in spirit from the first draft: once §12's non-deferred questions (1–5) are answered,
start with the Profile schema and `UEV_ValidateProfileShape` in REPL — no Talos wiring, no Hub
resolver — and get the percentage-sum and live-fallback rules pinned by assertions first. The Hub
resolver (§7) and the §9 guardrail checks are genuinely new territory (nothing in the repo today
reads a Pact table to build a chained-cronoton JSON) and deserve their own design pass once the
on-chain half is solid — not before.
