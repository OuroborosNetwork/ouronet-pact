# 2026-12-10 — the volumetric tax charges from 1.0, and what that did to the subsidy

**Owner ruling.** *"yes bro, i wanted to close the blind spot, have start with 1.0 instead of 10.0
/ so we need to modify the DPTF formula, and the unity formula. and add this in the homunculus
deployment round, and fold the modifications into the mainnet deploy round inside v69."*

And the shape of it, from the message before: *"no bro, we multiply by 10 only when we are in the
interval between 1 and 10, because in this interval the formula cant apply … for values greater
than or equal to 10, the normal formula can apply, here we do no multiplication."*

## The hole, and why it was not a bug

The Volumetric Transaction Tax reads the amount's integer part digit by digit and weights each
digit by its position:

```
weight(unit) = 10^unit × log_(repunit of unit sevens)(10^unit) / 1000
```

Position 0's weight is `10^0 × log_7(10^0) / 1000` = `log_7(1) / 1000` = **exactly zero**, because
the log of 1 is zero in every base. So every amount under 10 was taxed nothing, and any sum could
be decomposed into sub-10 pieces to pay nothing at all.

**That is mathematically forced, not an oversight** — which is why it sat there for so long and
why `UCx_VolumetricPermile` was left alone. The fix is not to the weight; it is to rescale the
band the weight cannot see.

## The fix, in one branch, in two places

Inside `[1, 10)` — and nowhere else — multiply by ten, tax, divide back. That borrows the tens
digit the band does not have. Outside it the scale factor is `1.0` and the computation is the
original one, digit for digit.

```pact
(scale:decimal (if (and (>= amount 1.0) (< amount 10.0)) 10.0 1.0))
(amount-int:integer (floor (* amount scale)))
...
(volumetric-fee:decimal (floor (/ (fold (+) 0.0 multiply-lst) scale) precision))
```

**THE BRANCH IS THE WHOLE POINT.** An earlier version of this rescale — written for the subsidy
path only — applied it unconditionally and undercharged everything from 10 up, because the curve
is slowly **regressive**: taxing at ten times the amount always borrows a lower rate. 1,000 Unity
paid `1.028063010566` instead of `1.037911079557`, and the 10–50 band was discounted **10.4%**.
Measured, not reasoned. The owner caught it: *"we multiply by 10 only when we are in the interval
between 1 and 10."*

**Below 1.0 is still zero, deliberately.** That is a dust floor, not a blind spot — rescaling
further would tax amounts smaller than the fee.

## It had to go in BOTH implementations, and they cannot be merged

`ouronet-ns.U|DPTF.UC_VolumetricTax` is the original; `stoa-ns.UNITY.UC_UnityVolumetricTax` is a
**port**. UNITY cannot call the original, and the reason is not style:

> *"i remember now, it would work on chain 0, but the other chains would be stuck."*

Pact resolves module names at **compile time**. Naming an `ouronet-ns` module inside UNITY makes
UNITY undeployable on the nine chains where Ouronet does not exist. `U|DPTF` is chain 0 only;
UNITY is on all ten.

**So parity is held by an ORACLE, not by shared code.** `<<U-VTT>>` in `REPL/unity-harness.repl`
asks *both* implementations at 25 points and compares them **to each other**, never to a
hand-copied constant — because a hand-copied constant pins the port against what the author
*believed* the original computes, which is the thing under test. All 25 green is the proof the two
agree; a divergence is a red test rather than a silent difference in revenue.

## The live blast radius was measured BEFORE shipping, and it is small

`U|DPTF` is read by every true fungible, so this is a fee change on circulating assets. Asked of
mainnet chain 0:

- **25** true fungibles exist
- **6** charge a fee at all
- **3** are in volumetric mode (`fee-promile = -1.0`): `GAS-8Nh-JO8JO4F5`, `SSTOA-8Nh-JO8JO4F5`,
  `UNITY-d5CWPVr4dRk0`
- **0** have `fee-unlocks > 0`, the other path that reads the tax

All three are Ouronet's own, and the third is **wrapped Unity** — the one asset that must agree
with native Unity digit for digit. So the change reprices nothing a third party holds, and the
asset it does reprice is the one the change exists to keep consistent.

## WHAT IT DID TO THE GAS SUBSIDY — the design converged

`UC_UnitySubsidyFee` and `UC_UnityBulkSubsidyFees` are **deleted**. They existed only to rescale
the 1–10 band for the subsidised path, so that two floors existed at once. The base tax does it
for everyone now, so they became pass-throughs — a second name for one formula, which is the thing
that drifts.

And the policy's reach narrowed to exactly what was specified. `XI_UnitySubsidy` branches on *"did
the ordinary fee come out zero?"*. While the tax was blind below 10, that meant **either** a
self-move **or** any transfer under 10 Unity — so a 5.0 payment to a friend burnt the daily free
allowance. Now every move of 1.0 or more pays, and the subsidy floor refuses anything under 1.0
outright, so **`fee = 0` under subsidy means "self-move" and nothing else** — which is the case the
23-hour allowance was asked for: *"we maintain countdown once per day you are subsidized for a self
transfer between chains."*

Three consequences:

1. **The fee branch now carries essentially all subsidised traffic**, which is what makes the
   station affordable — its gas is paid for by fees the movement itself generates.
2. **Nobody is charged twice.** A paying move does not burn the allowance.
3. **The allowance is still shared with `C_UVV|Collect`** — one table, one key, one 23h window.
   Already true; only now visible, because the self-move is the only other claimant. Left as is:
   both are "one free thing per chain per day", and splitting them doubles an attacker's budget.

## The gas-station ceiling, and a number that is not what it looks like

`stoa-xchain-gas`'s guard refused anything over **850 gas**. A cross-chain Unity depart is
**1,244**. So the station funded the one Unity movement that barely needs subsidising and refused
every one that does. Raised to **2,000,000** in `stoic-xchainV4`.

**That is not a 2,350× bigger hole, and the reason is worth keeping.** The station pays `gas-only`
at the price floor, so the most it can be made to spend per block per chain is
`block gas limit × floor price` — and StoaChain's **block** gas limit is *also* 2,000,000
(`docker/entrypoint.sh:131`). A block of 850-gas transactions fits 2,352 of them; a block of
2,000,000-gas transactions fits one. **Same gas, same cost** — ~710 STOA/day under total
fleet-wide block saturation, either way. The ceiling decides *which* transactions are eligible,
not how fast the money leaves.

**And a module upgrade alone cannot change it.** `create-user-guard` FREEZES its arguments: the
ceiling lives in each station's stored closure as
`{"fun": "util.gas-guards.enforce-below-or-at-gas-limit", "args": [{"int": 850}]}`. Only a
**rotation** onto a freshly-built guard applies it. That is the V1 lesson of this very module,
reappearing in the other direction — read the guard back afterwards, because a silent no-op looks
exactly like success.

## STILL OPEN — the free-riding question, deliberately not answered in V4

`coin.gas-only` is `(require-capability (GAS))`. It asserts that the gas payer granted only `GAS`
and inspects **nothing** about what the transaction does. So the station funds **any** transaction
at the floor price under the ceiling, Unity-related or not, with no signature from anybody. At 850
that bought only trivial transactions; at 2,000,000 it buys arbitrary ones — including expensive
Ouronet operations somebody would otherwise pay for.

The drain bound above still holds, so this is free-riding, not drain. The fix is **payload
gating**, and the precedent is already in the tree: `ouronet-ns.DALOS`'s `GAS_PAYER` reads
`(at "exec-code" (read-msg))` and admits only whitelisted code prefixes. Here that would be
`"(stoa-ns.UNITY."` and `"(coin.C_"` — **with a carve-out for continuations**, which carry no
`exec-code` at all and therefore cannot be inspected, and which this station must keep paying,
because funding the far leg of a cross-chain transfer is its original job.

Left for V5 and an owner decision: a prefix test that is slightly wrong refuses honest traffic,
and the symptom is a station that looks broken.

## And the stations are not funded

~**1,000 STOA each** on 2026-12-10, ~10,000 across the fleet, against the intended 100,000 per
chain. At the bound above that is ~1.4 days of saturation rather than ~141. Raising the ceiling
does not fund them.

## What shipped

| | |
|---|---|
| `U|DPTF` | mainnet file **07** (chain 0) — Homunculus gets the same number, mirrored by `--mock` |
| `UNITY` | folded into mainnet file **03**; Homunculus **21** (re-cut, supersedes 14, 16 and the earlier 21) |
| `stoic-xchain` V4 | **08** + rotation **09**, both networks. **08 must follow 05** — it dot-calls `coin` |
| generator | `REPL/tools/_vttround.py --write` / `--check` |
| tests | `unity-harness.repl` **691 assertions, 0 failures**; `TX-UVTT · 02` rewritten from pinning the hole to pinning the floor; `TX-SUB` re-cut around the self-move |
| V71 round | re-cut: 02 is the fee branch, 03/04 the self-move pair, 08 the destination check |

## TWO THINGS THE TOOLING CAUGHT AFTERWARDS, both worth keeping

**1. `stoic-xchain` dot-calls `coin`, and this round upgrades `coin` twice.**
`_coindeploy.py`'s closure scan reported V4 as an UNREGISTERED `coin` dot-caller — the same check
that went unrun before PureV64 took staking down on 2026-12-05. Traced rather than assumed:

- **Safe:** the station's hot path, `enforce-at-or-below-current-min-gas-price`, reached through
  the guard *persisted on the account*, dot-calls only `coin.UC_MinimumGasPriceANU` — `chain-data`
  plus four defconsts, **no table read**. And a persisted `create-user-guard` serialises as a
  **function name, not a hash**, so it resolves against whatever `coin` is current. **The stations
  keep paying gas throughout the round.**
- **Not safe out of order:** `update-xchain-gas-account` → `coin.C_RotateAccount` **writes**
  `coin-table`. Pinned to a pre-upgrade coin, the rotation aborts with `hash not blessed`, which
  reads like a permissions failure. **So 08 must follow 05, the last coin deploy.**

The V3 registry entry had already written the trigger down — *"both accounts already exist and
nothing is pending; if one is ever needed, redeploy `stoic-xchain` first"* — and file 09 is that
something becoming pending. Recorded now in DEPLOY.md §3 **and** in file 08's own banner, because
the banner is what an operator opens.

**2. `_vttround.py --check` was not in the gate, and the round folder grew duplicates.**
Four generated artefacts with nothing diffing them against their sources — exactly the gap
`_coindeploy.py --check` exists to close for `coin`. Now wired and negative-tested.

And separately: `--mock` already mirrors the WHOLE mainnet round into `homunculus/` with a proof
that one line differs, so emitting homunculus 22/23/24 by hand put **two files in the folder for
each transaction**, identical but for the banner. Found by reading the directory listing, not by a
check — so there is a check now, in both directions.

## A THIRD IMPLEMENTATION LIVED IN THE UI

`OuronetUI/src/lib/unity/unityCurve.ts` ports the curve to TypeScript for the pre-signing preview,
and its comment asserted *"every amount under 10 is taxed exactly nothing."* Left alone it would
have quoted **0** on a 5.0 transfer the chain charges `0.005916473312` for — a fee the user is
never shown, in the one place they read before signing. Rescaled to match, and verified against
twelve of the chain's own figures to within 2e-9.

**So the formula now lives in three places and all three are pinned:** the two Pact
implementations to each other by the `<<U-VTT>>` oracle, and the TypeScript to the chain's
measured values.
