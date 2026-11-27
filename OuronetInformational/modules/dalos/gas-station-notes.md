# The Ouronet gas station — `DALOS.GAS_PAYER`

Long-form notes relocated out of `01_DALOS.pact` on 2026-11-26. **Read this before changing
`GAS_PAYER`, and add new notes HERE rather than in the module** — the capability was 68% prose
and every byte of it is paid for on each DALOS redeploy.

The module keeps the operative rule at each site and cites a section below.

---

## 1. Case 3 has two doors at form 1

*Cited from `GAS_PAYER`, case 3.*

```
form 0   (namespace "ouronet-ns")
form 1   the IGNIS donation  --OR--  the DALOS SC account's own ownership enforcement
form 2+  an arbitrary (let ...) block, and anything after it -- NOT inspected
```

Forms beyond index 2 are deliberately uninspected: they are what the payment buys. Rationed
execution, with the ration priced at the door.

**The donation door.** It used to be a direct `IGNIS.XE_CollectIgnis(... UDC_CustomCodeCumulator)`.
That call no longer exists as a client entrypoint — the collectors became IMC-gated `X_`
functions, so exec-code, which has no calling module, cannot reach them. The door is now a
TRANSMUTE of the IGNIS DPTF through Talos. It carries a 25-IGNIS floor
(`TFT.CT_IGNIS_TRANSMUTE_MINIMUM`) because the transmute is itself IGNIS-free
(`URC_IsVirtualGasZeroAbsolutely` zeroes the leg when `id` = gas-id) and the station pays the
STOA — free + sponsored + no minimum would be a free sponsored transaction for a 0.001
transmute, repeatable until the station drained.

**The whitelist door**, added 2026-11-26. `GOV|DALOS|SC_NAME` is DALOS's **own** smart-contract
account, so `format` builds the expected form from the module's own source of truth and the
160-character literal appears nowhere. Two mechanics verified rather than assumed: Pact's
`format` renders a string argument raw (the `\"` in the template supply the quotes, no
doubling), and a `defcap` at line ~425 may call a `defun` defined ~240 lines below it.

---

## 2. `enforce-one`, never `fold (or)` — the trap that kills case 3 silently

*Cited from `GAS_PAYER`, case 3. Pinned by `REPL/modules/DALOS-ADMIN.repl` `<<DALOS-G2g>>`/`<<DALOS-G2h>>`.*

The alternation was drafted twice as:

```pact
(fold (or) false [ (enforce <is-donation> "..") (enforce <is-ownership> "..") ])
```

That construct **cannot** express "either". `enforce` RAISES on failure and never returns
`false`, and a list literal evaluates every element before `fold` sees any of it. So the fold is
an AND that aborts on the first mismatch:

- form 1 **is** the donation → element 1 passes, element 2's enforce then throws
- form 1 **is** the whitelist form → element 1 throws immediately

Either way **both valid doors are refused and case 3 dies entirely** — silently, behind the
outer `enforce-one`'s own message. Measured both times by running it.

It works for the `(= n 1)` / `(= n 2)` / `(>= n 3)` fold higher up in the same capability only
because those are **bare booleans**, not enforces. That is the whole distinction.

Asserting the donation door alone would have passed under the broken version too. `<<DALOS-G2g>>`
and `<<DALOS-G2h>>` together are what separate them.

---

## 3. Why the signature check sits INSIDE `GAS_PAYER`

*Cited from `GAS_PAYER`, case 3. Pinned by `<<DALOS-G2k>>`.*

**`GAS_PAYER` inspects the TEXT of exec-code and never its OUTCOME, while gas IS charged on a
FAILED transaction.** So a text-only door is free to abuse: a stranger pastes the matching line,
the station pays, the form then fails on the guard, and the gas is gone.

A check placed inside `GAS_PAYER` is different in kind. It runs during **buy-gas**, before any
gas has been bought, so a failure costs the station nothing — the transaction is rejected rather
than mined. That is why the whitelist door calls `UEV_SmartAccOwn` instead of trusting the text
that names the account.

`fold (and)` rather than a nested enforce, so BOTH conjuncts are evaluated: a list literal is
built eagerly, so the signature check cannot be shadowed by the text check failing first. That is
the testability rule this repo already rules on for defcaps — a gate that is never the deciding
factor is indistinguishable from a gate that is absent. `<<DALOS-G2k>>` is the assertion that
would catch its deletion: right text, wrong signer, must refuse. Verified by deleting the guard
and watching only that test go red.

**The donation door cannot be closed the same way**, and the asymmetry is inherent: you cannot
verify a payment that has not happened yet. `(TS01-C1.DPTF|C_Transmute "a" "b" "c" 25.0)` is junk
that matches the prefix and burns station gas on its way to failing — and the SAME is true of
case 1's `(ouronet-ns.TS…)` prefix, which is the station's main product. This exposure is the
station's standing cost of doing business, bounded per transaction by
`UEV_enforce-notional-at-floor` (`DALOS|GAS-BUDGET` = 2,000,000 units), not something case 3
introduced. The lever, if it is ever wanted harder, is that budget — not the text patterns.

---

## 4. Full equality, not `take N`

*Cited from `GAS_PAYER`, case 3.*

A draft used `(take 326 ...)`, which is the form's UTF-8 **byte** length. Pact `take`/`length`
count **characters**, and the form is 200 of them (the account alone is 162 chars / 288 bytes).
It happened to work only because `take` with `n > length` returns the whole string, i.e. it
degenerated into a full equality.

Keeping the number would also have undone the point of deriving the account from
`GOV|DALOS|SC_NAME`: a magic length is a second hardcoding of the same fact, and the one that
breaks **silently** if the account is ever shorter and loudly if it is ever longer.

---

## 5. Pre-existing traps, already pinned

- **Nested messages are MUTE.** Every `enforce` / `enforce-one` nested inside `GAS_PAYER`'s
  outer `enforce-one` is swallowed; a caller always sees `"Payable Modules / form count not
  satisfied"`. The strings document intent, they are not diagnostics. `<<DALOS-G2c>>`.
- **`enforce-one` is not a try/catch.** It recovers from a failed `enforce` and nothing else; a
  native fault (an out-of-bounds index) propagates straight through. `<<DALOS-G2f>>`.
- **The `(at 1 …)` / `(at 2 …)` indexes are not guarded by the `(= n 1)` conjuncts beside them**,
  because `fold` builds its whole list first. What keeps the station safe is `enforce-one`'s
  branch ORDER, which is a load-bearing accident rather than a check. `<<DALOS-G2f>>`.
- **Two unreachable enforces** near the top (`iz-single`, and the `n=1 or n=2 or n>=3`
  tautology). `<<DALOS-G1e>>`.
