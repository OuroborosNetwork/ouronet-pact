# Native STOA movers — managed `TRANSFER` vs unmanaged `TRANSMIT`

Why `IGNIS.XB_MoveDalosFuel` and `LIQUID.C_WrapUrStoa` call coin's **transmit** rather than its
**transfer**, changed 2026-11-26.

## The two capabilities differ in one word

```pact
(defcap TRANSMIT (sender receiver amount)  @event      (compose-capability (X_TRANSFER …)))
(defcap TRANSFER (sender receiver amount)  @managed …  (compose-capability (X_TRANSFER …)))
```

Both reach `X_TRANSFER` → `DEBIT` → `(enforce-guard (UR_Guard sender))`. **The sender is proven
either way.** The same pair exists for urSTOA as `UR|TRANSMIT` / `UR|TRANSFER`.

What `@managed` adds is an amount that must be **installed** before the capability can be
acquired — from a signature, or from `install-capability` in code.

## Why that was a problem

A managed capability has to be signed with a *number*. A caller whose amount is computed —
`(get-balance …)` rather than a literal — has no number at signing time. `LIQUID.C_UnwrapStoa`
carried the scar: a commented-out `(install-capability (ref-coin::TRANSFER lq-stoa stoa-patron
amount))` sitting above the line `;;Capability is added instead in the JavaCode`.

It was not only wrap/unwrap. `XB_MoveDalosFuel` is the bottom of the **STOA collection** path —
`XB_CollectStoaFull` → `XB_CollectDalosFuel` → four moves fanning a patron's payment out to the
demiurgoi — so every STOA-priced operation needed **four** signed `coin.TRANSFER` caps with exact
split amounts. The REPL fixtures show it: `triplet-collect-golden.repl` and
`Kursan/AQP-scale-inject.repl` each carry four-cap blocks sized off `URC_SplitSTOAPricesFull`.

## What was given up, stated plainly

**The amount bound.** With `TRANSFER` a signer caps what the contract may take; with `TRANSMIT`
they authorise the sender's guard and trust the contract's arithmetic. That is a real reduction
and it applies to every STOA charge, not only wrap/unwrap — taken deliberately, on the owner's
call, because the alternative was a capability nobody could construct for a dynamic amount.

**Scoping is still available.** `TRANSMIT` is a capability; a signer who KNOWS the amount can
still scope to `(coin.TRANSMIT sender receiver amount)` and get the same bound. Only a caller
with a computed amount needs an unscoped signature. The REPL fixtures were migrated exactly that
way — `coin.TRANSFER` → `coin.TRANSMIT`, same arguments — which is also the cheapest change for a
UI: rename the capability, do not drop it.

## What was NOT changed

- **Unity wrap/unwrap.** `C_WrapUnity` / `C_UnwrapUnity` never touch `coin`: they route through
  `stoa-ns.UNITY`'s own `XE_WrapDeposit` and release entrypoints, and the module's own docstring
  says *"an ordinary transfer is the WRONG instrument here"*. Owner instruction, same date.
- **The DPTF legs.** `TFT::C_Transfer` has no managed capability — it enforces
  `CAP_EnforceAccountOwnership sender` — and true fungibles have no transmit variant at all.
  Nothing to fix.
- **`XB_MoveDalosFuel`'s signature**, so `IgnisCollectorV4` does not bump. 52 modules name that
  interface; a bump here would have cascaded to all of them.

## The asymmetry this also closed

`C_UnwrapUrStoa` had used `C_UR|Transmit` since it was written while `C_WrapUrStoa` used
`C_UR|Transfer`, and nothing recorded why. The IN direction therefore needed a managed capability
the OUT direction did not. Both now use the transmit.
