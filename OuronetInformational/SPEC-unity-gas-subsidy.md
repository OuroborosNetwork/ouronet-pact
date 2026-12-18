# SPEC — the Unity gas subsidy

> **STATUS: DESIGN CLOSED, NOT IMPLEMENTED.** Target round **V71**, after PureV69 ships.
> Every decision is settled (§7). No open questions remain.

**The promise.** A Unity holder never needs STOA to move Unity. They pay the volumetric fee, in
Unity, and nothing else. *"That's the promise of unity, fully subsidized, the user only pays the
volumetric fee"* — owner, 2026-12-10.

**The constraint.** Gas is the chain's only spam protection. A subsidy that removes cost without
replacing it hands an attacker unlimited free block space.

---

## 1. Why funding is not the defence

Measured on the Homunculus mocknet at the live gas floor (12,318 ANU):

| | |
|---|---|
| 100,000 STOA buys | **13.6 billion** simple transfers · 6.5 billion cross-chain departures |
| the same 100,000 STOA, under an attacker filling every block | **~18 days** |
| attacker's own cost in that scenario | **zero** — the station pays |

Honest use is covered for centuries; abuse exhausts it in under three weeks. **So the balance is
sized for honest volume and is irrelevant to an adversary.** Every control below exists to make
the attacker's marginal cost non-zero.

---

## 2. The mechanism that makes it cheap: ask who is paying

`chain-data` carries `sender` — the gas payer, set in the transaction meta and validated by
`buy-gas`. It cannot be spoofed: naming the station as sender means the station's guard passed.

```pact
(if (= (at "sender" (chain-data)) UNITY|GAS-STATION)
    (UEV_UnitySubsidy sender amount)   ;; policy applies ONLY when we are paying
    true)                              ;; paying your own gas -- behaviour unchanged
```

**This is why no new entrypoints are needed.** An earlier draft proposed a parallel
`C_Subsidised*` surface because the guard cannot see typed arguments. It can't — but the
*module* can, and the module can also tell who is paying. A parallel surface would have meant six
wrappers tracking six originals for ever.

Consequences:
- The guard whitelists the **existing** names.
- Nobody paying their own STOA is affected, including the self-transfer fee exemption.
- *"If the fee is too much, pay the STOA yourself"* falls out for free — same function, different
  gas payer, no fee.

---

## 3. The volumetric fee, and the ×10 rescale

> **SUPERSEDED IN THE BEST WAY, 2026-12-10.** This section described a rescale applied *only on
> the subsidised path*, so that two floors existed at once — 10 for people paying their own gas,
> 1 for people using the station. The owner then closed the blind spot at its source: *"i wanted
> to close the blind spot, have start with 1.0 instead of 10.0 / so we need to modify the DPTF
> formula, and the unity formula."* The rescale now lives **inside the tax itself**, in both
> implementations, so there is **one floor for everybody** and `UC_UnitySubsidyFee` /
> `UC_UnityBulkSubsidyFees` are deleted. A second name for one formula is the thing that drifts.
>
> Everything below still describes the arithmetic correctly. What changed is *who it applies to* —
> everyone — and the consequence for §4, recorded there.

Measured:

| amount | fee BEFORE 2026-12-10 | fee NOW |
|---|---|---|
| 0.5 · 0.999999999999 | **0** | **0** — the dust floor, deliberate |
| 1.0 · 9.99 | **0** ← the blind spot | 0.001183294662 (stepped, 1-decimal granularity) |
| 10.0 | 0.011832946624 | 0.011832946624 — **unchanged** |
| 15.0 | 0.011832946624 | 0.011832946624 — **unchanged** |
| 20.0 | 0.023665893248 | 0.023665893248 — **unchanged** |
| 100.0 | 0.10601695377 | 0.10601695377 — **unchanged** |
| 1000.0 | 1.037911079557 | 1.037911079557 — **unchanged** |

**Nothing at or above 10 moved, digit for digit**, which is what made it safe to apply to assets
people already hold. The rescale is `fee(amount × 10) / 10` applied **inside `[1, 10)` and nowhere
else**. An earlier draft applied it unconditionally and undercharged everything from 10 up — 1,000
Unity paid `1.028063010566` instead of `1.037911079557` — because the curve is slowly
**regressive**, so taxing at ten times the amount always borrows a lower rate. Measured, not
reasoned: −10.4% across the 10–50 band.

### THE LIVE BLAST RADIUS, MEASURED ON MAINNET BEFORE SHIPPING

`U|DPTF.UC_VolumetricTax` is reached by every true fungible, so this is a fee change on assets in
circulation. Of **25** true fungibles, **6** charge a fee at all and exactly **3** are in
volumetric mode (`fee-promile = -1.0`): `GAS-8Nh-JO8JO4F5`, `SSTOA-8Nh-JO8JO4F5` and
`UNITY-d5CWPVr4dRk0`. **Zero** tokens have `fee-unlocks > 0`, the other path that reads the tax.
All three are Ouronet's own — and the third is **wrapped Unity**, the one asset that *must* agree
with native Unity digit for digit, which is the whole reason both formulas move together or
neither does.

### ONE FORMULA, TWO IMPLEMENTATIONS, HELD EQUAL BY AN ORACLE

UNITY carries a **port** of `U|DPTF.UC_VolumetricTax` rather than calling it, and that is forced,
not stylistic: Pact resolves module names at compile time, so naming an `ouronet-ns` module inside
UNITY makes UNITY undeployable on the nine chains where Ouronet does not exist — *"it would work
on chain 0, but the other chains would be stuck"*. So parity is held by `<<U-VTT>>` in
`REPL/unity-harness.repl`, which asks **both** implementations at 25 points and compares them **to
each other**, never to a hand-copied constant. A divergence is a red test, not a silent difference
in revenue.

**One earlier lesson survives the rewrite.** A draft of the bulk rule compared
`Σ UC_UnityBulkFees` (then floor 10) against `N × fee(1.0)` (then rescaled) — like against unlike.
A hundred legs of 1.0, totalling 100 Unity, collected **0.000000000** and would have been REFUSED,
precisely the case the owner intended to qualify. That class of mismatch is now impossible by
construction: there is one function, and both sides of the bar call it.

**Self-transfers are untaxed BY DESIGN** and that is not a bug to route around:
`UC_UnityTransferFee` returns `0.0` when `sender == receiver` — *"moving your own money is not a
transfer"*. It is the single hole an attacker can drive through, and §4 closes it with a cooldown
rather than by changing the exemption.

---

## 4. The rules, per movement

Facts in the "fee today" column are read from the contract, not assumed.

| movement | creates? | fee today | rule |
|---|---|---|---|
| `C_Transfer`, `C_Transmit` | no | yes, self-exempt | **fee > 0** → subsidise, user pays the fee.<br>**fee = 0** (self-move) → cooldown if available, else **levy the fee deliberately** |
| `C_TransferAcross`, `…Routed` | no | yes, self-exempt | same rule, **policed at step 0 only** — continuations carry no inspectable code |
| `C_BulkTransfer`, `C_BulkTransmit` | no | yes, **per leg, NO self-exemption** | subsidise **iff** `Σ UC_UnityBulkFees ≥ (length receivers) × fee(1.0)`.<br>**No cooldown branch exists** — `UEV_BulkReceiversNotSender` already forbids a self-leg, so every leg is taxed |
| `C_UVV\|Collect` | no | **none — a payout** | cooldown only: one free collect per chain per 23h; beyond that, pay own gas |
| `*Anew` family | **YES** | yes | subsidise only when the amount is **≥ 100 Unity**; below that the sender pays their own gas |
| `C_CreateAccount` | yes | n/a | **never** — not a movement |
| `C_UVV\|Inject` | no | none | **never** — nobody is incentivised to inject, so the depositor pays |
| wrap / unwrap | no | untaxed | **out of scope** — `LIQUID → XE_WrapDeposit` is Ouronet-side, paid by the Ouronet gas station and covered by IGNIS |
| raw `transfer`/`transmit`/`transfer-crosschain` | — | — | **not whitelisted.** Still callable; user pays own gas. Keeps the subsidised surface explicit |

### WHAT §3's CHANGE DID TO THIS TABLE — the rules did not move, their REACH did

Every row above is unchanged. What changed is which rows traffic actually lands on, and the design
got **narrower and more exactly what was asked for**.

While the tax was blind below 10, `fee = 0` meant *either* a self-move *or* any ordinary transfer
under 10 Unity — so a 5.0 payment to a friend burnt the daily allowance. Now every move of 1.0 or
more pays, the subsidy floor refuses anything under 1.0 outright, and so **`fee = 0` under subsidy
means "self-move" and nothing else.** The allowance therefore serves exactly the case it was
specified for: *"we maintain countdown once per day you are subsidized for a self transfer between
chains."*

Three consequences worth stating, because each is a thing somebody will otherwise discover:

1. **The fee branch now carries essentially all subsidised traffic**, and that is what makes the
   station affordable — its gas is covered by fees the movement itself generates.
2. **Nobody is charged twice.** A paying move does not burn the allowance, so a user who sends a
   normal transfer in the morning can still relocate their own balance in the afternoon.
3. **The allowance is shared with `C_UVV|Collect`** — same table, same key, same 23h window. So a
   free self-move and a free collect compete for one slot per chain per day. That was already true
   before this change; it is only now that the self-move branch is the *only* other claimant, which
   makes the sharing visible. Left as is deliberately: both are "one free thing per chain per day",
   and splitting them would double an attacker's budget for no honest user's benefit.

### Why bulk needs no cooldown
`UC_UnityBulkFees` maps the tax over amounts with no sender/receiver comparison, and a self-leg is
refused upstream. Confirmed live: `UC_UnityBulkFees [50.0]` → `0.05916473312`, while a single
self-transfer of 50.0 → `0`. **Bulk is strictly simpler than single transfer here.**

### Why the bulk criterion is stated as a fee comparison
"Total amount ≥ number of receivers" was considered and **rejected**: 100 receivers where one gets
99.1 and ninety-nine get 0.009 passes that test while 99 legs generate no fee at all. Gas scales
with leg COUNT; fee does not. Comparing the collected fee against `N × fee(1.0)` ties the two
together and cannot be gamed by hiding dust legs behind one large one.

### The self-move cooldown burns the SOURCE chain only
A `UNITY|FreeMove` row is written on the chain the Unity LEAVES. **Not the destination.**

An earlier draft burned both. It halves an attacker's rate (10/day → 5/day) and **breaks
consolidation**: a miner accruing on ten chains and sweeping to one would burn the destination
nine times, so the chain everything piles up on is never free again. Source-only:

- miner consolidating — 9 moves, each burns its own source, destination untouched, **every day,
  for ever**
- attacker — capped at one free move per chain per day = **10/day**, which needs **1.79 million
  funded accounts** to drain 100k STOA in a year

The destination has no agency in a transfer; charging it was charging the recipient for someone
else's send.

---

## 5. The economics of the paid tier

Beyond the free allowance an attacker pays the volumetric fee on every move:

```
drain 100,000 STOA  ->  6,525,885,053 moves  ->  7,722,044 Unity paid into the Vesta Vault
```

- The attack **funds the vault**.
- It breaks even only if **1 Unity ≤ 0.0129 STOA**, i.e. it loses money while Unity trades above
  **~1.29%** of STOA.
- 7.7M Unity is **1.54% of the 500M premine** — acquiring it moves the price against the attacker.

**This is a price assumption, not a protocol invariant.** If Unity ever trades below ~1.3% of
STOA the paid tier stops deterring and the cooldown becomes the only cap. It deserves a monitor,
not a footnote.

**The subsidy also self-sorts with no threshold rule.** At 10 Unity and above the fee exceeds the
gas by orders of magnitude, so large movers rationally pay their own gas. The subsidy naturally
serves small holders with no STOA; whales fund themselves.

---

## 6. Implementation

```
defconst  UNITY|GAS-STATION                     one account per chain, pays everything
deftable  UNITY|FreeMove {last-free-move:time}  NEW TABLE, keyed by account
readers   UR_UnityFreeMoveAt, URC_UnityFreeMoveAvailable
one UEV   UEV_UnitySubsidy (sender, amount)     cooldown -> burn it; else levy via
                                                UC_UnityVolumetricTax + XI_UnitySettleFee
edits     one conditional per subsidised path (§2)
guard     code-is-whitelisted + within-ceiling  string-level only
```

**A NEW TABLE, never a field on `coin-schema`.** A field added to an existing schema leaves every
pre-existing row without it, and `with-default-read` defaults an absent ROW, not an absent FIELD —
so it would force a backfill across every Unity account (the V69 `zombie-rewards` pattern). A new
table has no rows at all, so the absent-row default applies and every account starts at "never
used". It also keeps a gas-policy concern out of the ledger schema.

**No change to `UC_UnityTransferFee`.** The subsidised path calls `UC_UnityVolumetricTax`
directly, bypassing the self-exemption without touching it, and settles through
`XI_UnitySettleFee`, which already routes to vault (home chain) or escrow (elsewhere).

**The guard reads the cooldown; the entrypoint writes it.** One test must assert they cannot
drift — that is the only seam in this design that can rot quietly.

**Guard composition** uses what already exists (`util.gas-guards.guard-all` / `guard-any`), the
same shape as the live `stoa-xchain-gas` guard. Whitelisting must compare an **exact prefix**,
never `contains`: an attacker writes `;; stoa-ns.UNITY.` in a comment and does something else
entirely. That is the prose-as-code trap with money attached, and this repo has hit that trap
four times already.

---

## 7. DECISIONS TAKEN

**7.1 `*Anew` floor: 100 Unity.** A 1.0 floor does not deter, because the 1.0 is not *spent* — it
lands in the new account the attacker controls, so their only real cost is the fee, ~0.00118 Unity
per account: a million permanent rows for ~1,180 Unity. State bloat is the one damage that cannot
be refilled. At 100 Unity a million accounts needs **100M Unity locked, 20% of the premine**, and
the onboarding case survives: funding a newcomer with a real balance is still gasless.

**7.2 Bulk — one large leg MAY carry the fee for the rest.** Owner, 2026-12-10: *"if we have 99
legs generate no fee but one leg generates at least the amount of fee that would be generated if
each were to be 1 unity, that is okay, because that leg carries the fee of the legs."* The rule
`Σ fees ≥ N × fee(1.0)` implements exactly that, and it is the reason the criterion is stated as a
FEE comparison rather than an AMOUNT one. Measured:

| bulk | Σ fees | needed | outcome |
|---|---|---|---|
| 1 leg of 200 + 99 dust | 0.212033908 | 0.118329466 | **subsidised** — the big leg carries them |
| 1 leg of 99.1 + 99 dust | 0.106496520 | 0.118329466 | pays own gas — carries them *almost* |
| 100 even legs of 1.0 | 0.118329466 (rescaled) | 0.118329466 | **subsidised** — exactly at the line |

**7.3 `C_UVV|Inject` is not subsidised.** Nobody has an incentive to inject, so whoever does pays
their own transaction.

**7.4 Wrap / unwrap are out of scope.** They are Ouronet-side — `LIQUID → XE_WrapDeposit`, gas-paid
by the Ouronet gas station and covered by IGNIS. Not this station's concern.

## 8. KNOWN GAPS

**Continuations cannot be policed.** A `cont` payload carries no `exec-code`, so no guard can tell
a Unity defpact from any other. Nothing in contract-space fixes it; a tight gas ceiling is the
only lever. Owner's view, and correct: a protocol-level concern, out of scope here.

**Nothing refills the stations.** Fees accrue in **Unity**; gas drains in **STOA**; nothing
converts between them. "Forever" currently means "someone refills it forever". The only mechanism
needing no human is `coin.coinbase`, which already runs every block on every chain and already
splits — diverting a slice to each chain's station would make it self-funding. That is a coinbase
change, so **its own round and its own mocknet run**.
