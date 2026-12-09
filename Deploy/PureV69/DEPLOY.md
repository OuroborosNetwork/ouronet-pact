# Deploy/PureV69 — DEPLOY CARD

> ## STATUS 2026-12-09 — BUILT, GATE GREEN, **NOT SENT**
>
> Four transactions. Nothing has been sent. **It must not be sent until the node-replay test in
> §6 has been run**, which is the owner's acceptance criterion for any `coin` upgrade.

Two things, plus one auxiliary:

1. **The UrStoa vault moves to the Unity Vesta Vault architecture** — the last-claimant dust
   sweep is retired and replaced by recycle-at-creation.
2. **The Unity mint is prepared**, so that native Unity starts being generated at Stoa block
   1,000,001. This round ships *everything except the coinbase change* — see §4.
3. **Auxiliary:** the dot-call closure forced by the coin upgrade.

| | |
|---|---|
| transactions | **5** |
| modules | **coin** (root ns) · **stoa-ns.UNITY** · **ouronet-ns.O-UI-TWO** |
| interfaces shipped | **2 NEW** — `stoa-ns.StoaChainIdsV1` and `stoa-ns.UnityMakerV2` |
| tables created | **0** — UNITY's eleven are commented for upgrade mode; coin's and O-UI-TWO's declare none |
| schema fields added | **1** — `UrStoaVaultSchema.zombie-rewards` |
| fix transactions | **0 separate** — the vault repair rides **inside `01`**, and must |
| verified | gate **GREEN** 44,6xx assertions · `unity-harness` **661/0** · Stage00a **28/0** · canary **10/0** |
| **blocked on** | **§6 node replay.** Do not send without it. |

---

## 1. Why the vault change

`URC_URV|ClaimableRewards` used to pay the **whole vault** to whichever claimant happened to be
last, to flush rounding dust no ordinary collect could reach. That makes `unclaimed-count` a
**price input** rather than a statistic — and it is delta-maintained across
inject/stake/unstake/collect. A count reading 1 while two accounts were genuinely owed handed the
first of them everything. Measured exposure: **116,9xx STOA**.

The vault now follows `stoa-ns.UNITY`: each remainder is computed **where it arises** and parked
in `zombie-rewards` — at injection (`effective − gained×score`) and at payout
(`exact − floor(exact)`). `stoa-supply` is exactly the sum of outstanding claims, the vault
empties to zero, and **no payout reads a counter**. Parked dust is a deferral, not a write-off.

**The repair inside `01` is not optional.** Mainnet chain 0 carries ~**0.0998 STOA** booked as
owed and reachable *only* by the sweep. Removing the branch without re-labelling the books would
strand it for ever. No STOA moves — the repair only splits what the vault already holds into
*owed* and *not yet distributable*, and it is idempotent (see §7).

## 2. Why the Unity mint is staged, and why that is not negotiable

`UNITY.XE_MintBlock` opens with `(P|UEV_IMC-Critical)`, which is an **`enforce`**. The authority
that satisfies it is `(create-capability-guard (coin.UNITY|MINT))` — a **capability guard**,
because a coinbase has **no signer** and so has no signature to offer.

That forces the order, by construction rather than by preference:

- the guard **cannot be registered until `coin` defines `UNITY|MINT`** → the coin upgrade first;
- a coinbase calling the mint **before** registration aborts on **every block, on every chain**;
- and once block production stops, **the registration can never be sent**, because a transaction
  needs a block.

So the coin upgrade splits in two, and only the second half can halt anything:

| step | where | can it halt a chain? |
|---|---|---|
| 1 · UNITY + `UnityMakerV2` | **this round, `01`** | no — nothing calls `XE_MintBlock` |
| 2 · `coin` gains `UNITY\|MINT` + `GOV\|UNITY\|GUARD` | **this round, `00`** | no — dead code |
| 3 · register the guard on UNITY's critical chain | **this round, `02`** | no — not on a live path |
| 4 · `coinbase` calls `UNITY::XE_MintBlock` | **A LATER ROUND** | **yes. The only irreversible act.** |

**The height gate lives in UNITY, not in `coin`** — deliberately. `XE_MintBlock` returns a
sentence before Stoa height 1,000,001 and **never `enforce`s**, so once step 4 ships, `coin` calls
it on *every* block and the cross-module path, the IMC guard and the modref binding all go live at
a moment somebody **chose** — running ~185,000 times before a single Unity exists. Gate it in
`coin` instead and the path is first exercised at block 1,000,000, unattended.

Measured, on the live chain: `URC_Emissions` returns **all zeros** below 1,000,001 and does not
abort. At 1,000,000 (Unity height 0) it is **500,000,000 to the foundation, 0 to miners, 0 to the
vault**; from height 1, chain and stake shares only.

## 3. Send order

| # | file | chains | keyset |
|---|---|---|---|
| **00** | `00_deploy.pact` — `StoaChainIdsV1` + `UnityMakerV2` | **ALL TEN** | `stoa-ns` namespace admin |
| **01** | `01_deploy.pact` — coin + vault repair | **ALL TEN** | a Stoa master, **unscoped** |
| **02** | `02_deploy.pact` — UNITY, module-only | **ALL TEN** | UNITY governance |
| **03** | `03_MANUAL_register-unity-mint.pact` | **ALL TEN** | a Stoa master, **unscoped** |
| **04** | `04_deploy.pact` — `O-UI-TWO`, module-only | **chain 0** | `ouronet-ns` Demiurgoi |

**Every step of that order is forced by something, not chosen:**

- **00 before 01** — `coin` now carries `(implements stoa-ns.StoaChainIdsV1)`, and an
  `implements` of a missing interface is **fatal at load**. 01 will not deploy without it.
- **The interfaces are their own transaction** because a deployed interface can **never** be
  re-sent — Pact refuses even a byte-identical body. Bundling them into a module's transaction
  would make that transaction un-re-sendable, and 01 carries a repair block written to be
  idempotent *precisely so it can be re-sent* after a timeout.
- **01 before 02** — UNITY binds `coin` in a modref, and a modref needs its **module** present
  at load. Measured, not assumed: binding an undeployed module gives `Cannot find module`.
- **01 before 03** — the guard registered in 03 is built from `coin.UNITY|MINT` and cannot be
  constructed before that capability exists.
- **01 before 04** — the closure must re-pin to the **new** coin.

**Do not send `A_SealImp`** — sealing the critical chain is the last act of wiring, after a real
block has been seen to mint.

Gas: `01` exec ~126 K + size 393 ≈ **127 K / 2 M**. `02` size ~**23,819**. `00`/`03`/`04`
negligible. Nothing is near the limit.

`01`'s repair is a **no-op off chain 0** and that is load-bearing: every vault reader enforces
`UEV_ChainZero`, chains 1–9 have the table and **no row**, so an `update … USV` there would fail
with *row not found* — and because the repair rides inside the upgrade, that failure would take
the **module upgrade down with it on nine chains**. The chain-id test therefore comes first. The
module hash is computed over the `(module …)` form, not the transaction, so appending the repair
changes no hash and all ten chains report an identical `describe-module` hash.

## 4. What is NOT in this round

**Step 4 — the coinbase change.** It is one call inside `coin.coinbase`, and it is deliberately
absent from `00_StoaSandbox/coin.pact` so the repo stays at parity with the chain after this round
lands. Its shape, for the later round:

```pact
;; inside coinbase, alongside the existing STOA minting
(with-capability (UNITY|MINT)
    (let ((ref-UNITY:module{stoa-ns.UnityMakerV2} stoa-ns.UNITY))
        (ref-UNITY::XE_MintBlock account account-guard
                                 (at "block-height" (chain-data)))))
```

A **modref, not a dot call** — mandatory. A dot call would inline UNITY's dependency closure and
pin its hash into `coin`, destroying the only remedy the design has: upgrading UNITY alone,
atomically, without `coin` being touched and without a block being missed.

`block-height` is confirmed available (`815,275` read live) and three deployed modules already use
it.

### The ordering, RESOLVED — it was never a cycle

An earlier draft of this card called the coinbase binding a deploy-order cycle. **It is not**, and
the owner said so: mainnet deployed `coin`, then UNITY, then upgraded `coin` — and that works.
Proven in a REPL rather than argued:

```
1] coin-A loaded -> stage 1
2] unity loaded, sees 2 chains
3] coin-B loaded -> stage 2 ; unity via modref says 2
4] unity still answers after coin was upgraded under it: 2
5] and coin-B reaches unity: 2
```

What *is* true is narrower: a modref **value** binding needs its module at **load** time —
`Cannot find module` otherwise — so **coin-B cannot be loaded before UNITY exists.** On chain that
is satisfied by history. The only thing it breaks is the **REPL sandbox**, which loads `coin` at
phase 04 and UNITY at the end of Stage 1 and never performs the third step.

**So the sandbox has to do what mainnet did: load coin, then UNITY, then upgrade coin.** That is
not a new trick here — five places already load a coin artefact mid-run as an upgrade
(`CANARY-coin-upgrade.repl` ×2, `Stage00a_StoaTests.repl` ×3), and the canary's whole design is
"load the old coin, then upgrade it".

The one real requirement is that both renderings of `coin` come from **one source**, or they
drift. `_coindeploy.py` already emits staged artefacts and `--check` diffs them byte-for-byte
against their sources, so that is an extension of existing machinery rather than new machinery.
**Not built yet** — it belongs with the coinbase round, not this one.

## 5. The dot-call answer

**Seven in-module `coin.` sites, three live modules** — the full list asked for:

| module | function | call | verdict |
|---|---|---|---|
| `ouronet-ns.O-UI-TWO` | `URC_UrStoa` | `URC_URV\|ClaimableRewards`, `UR_URV\|UserSupply` | **reads coin's tables → would abort. Ships as `03`.** |
| `ouronet-ns.DALOS` | `UEV_enforce-notional-at-floor` | `UC_MinimumGasPriceANU` | pure — cannot abort; stale logic only |
| `stoa-ns.stoic-xchain` (live body = `…V3.pact`) | `enforce-at-or-below-current-min-gas-price` | `UC_MinimumGasPriceANU` | **the hot path** — pure, cannot abort |
| | `UDC_XChainGasGuard` | `gas-only` | guard *creation* only; the persisted guard stores a NAME |
| | `create-xchain-gas-account` | `C_CreateAccount` | writes coin's tables — admin-only, one-shot, already run |
| | `update-xchain-gas-account` | `C_RotateAccount` | same |
| `stoa-ns.UNITY` | `URC_Emissions` | `coin.VALID_CHAIN_IDS` | a **constant**, not a call — see §7 |

**`O-UI-TWO` is the only one that must reship**, and it is converted in this round by redeploying
it, not by rewriting it — its two calls are already declared on `stoa-ns.ur-stoic-fungible-v1`,
which `coin` implements, so converting them to `::` is a two-line follow-up that costs nothing and
retires the closure permanently. **Recommended but not done here**, because this round's job was
the vault and the mint.

Derived, never remembered: `python3 REPL/tools/_coindeploy.py --closure`. Unregistered caller
fatal; orphan entry fatal; both negative-tested.

## 6. ⛔ THE GREEN LIGHT — the mocknet run

**This round ships `coin`, so it is in the higher tier of testing and cannot be sent on REPL
evidence alone.** The procedure, the rationale and the four steps are canon and live in ONE
place:

### → [`OuronetInformational/HOW-MOCKNET-TESTING-WORKS.md`](../../OuronetInformational/HOW-MOCKNET-TESTING-WORKS.md)

Read it. It is not restated here, because a second copy of a procedure is a copy that drifts.
In one line: **clone the live chain onto a single segregated node under a different network name,
deploy the whole pipeline, and watch whether it keeps mining and whether the money is right past
the target block.**

`python3 REPL/tools/_mocknet.py --check` reports this round as **PENDING** on every gate run —
visible, and blocking nothing, because the node side is a separate workstream. What refuses is
**`python3 REPL/tools/_mocknet.py --presend Deploy/PureV69`**, and that is the one to run with
your hand on the send button. It is cleared by running the test and recording it, never by
filling the form in: an unfilled or non-GREEN sign-off is fatal everywhere.

### What is specific to THIS round

**The lowered boundary, under proof.** Unity genesis is Stoa block 1,000,001 and the chain is
~815,000, so waiting for the real boundary is not a test:

```bash
python3 REPL/tools/_coindeploy.py --write                 # the real round first
python3 REPL/tools/_unitylive.py --node http://<mock> --network <mock-net> \
                                 --genesis 1000000 --watch 180 --advise 12
# take the height it advises -- measured from THAT node's rate, not mainnet's
python3 REPL/tools/_coindeploy.py --mock <height>
```

`--mock` emits `MOCK-<height>/` and **refuses to write unless exactly one line differs** from the
real round — UNITY's `(defconst UNITY|GENESIS-STOA-HEIGHT:integer …)` — anchored to the artefact
**on disk**, which is the only thing that can actually be sent. Four guards, all negative-tested.
`MOCK.md` carries the proof. The height cannot simply be made configurable: `UC_UnityIndex`
requires the identity be *"DERIVABLE, never recorded"*, and `read-msg` in a pipeline is forbidden.

**Send `00` → `01` → `02` → `03` → `04`** (§3). Then:

```bash
python3 REPL/tools/_unitylive.py  --node http://<mock> --network <mock-net> \
                                  --genesis <height> --watch 300
python3 REPL/tools/_vaultsweep.py --node http://<mock> --network <mock-net>
```

**What "generated correctly" means for this round** — `_unitylive.py` checks each of these and
reports the two observations separately, refusing to let a half-pass read as a pass:

| check | what a failure would mean |
|---|---|
| every chain **still advancing** | the mint aborts on some block — the unrecoverable case |
| `unbacked = 0`, every chain | Unity exists that no account holds, or the reverse |
| the foundation holds **500,000,000** | the Unity-height-0 branch did not pay the premine |
| vault `drift = 0`, `books-drift = 0` | the vault's books disagree with its own rows |
| vault **balance ≥ books** | claims are unbacked — the money is not there |
| local supply **> 0** on every chain | the per-chain share is not reaching block producers |
| the **braid identity** holds | the chain count UNITY was deployed against is stale (§7a) |
| vault/premine on **chain 0 only** | whole-block shares paid per chain — a 10× over-mint |
| the URV vault still coherent | the dust retirement broke the vault it was meant to fix |

**And observation 2 cannot be satisfied by this round alone.** Step 4 of §2 — the coinbase
actually calling the mint — is what makes Unity appear, and that round does not exist yet (§4's
cycle). So: **observation 1 is testable now; observation 2 waits for step 4**, and the mocknet
must then be re-run carrying both rounds and crossing the boundary with the coinbase live.

Record the run with `python3 REPL/tools/_mocknet.py --template Deploy/PureV69`.

## 7. Three things found while building this, each now pinned

**a] A cross-module `defconst` is INLINED at the caller's deploy — and this round FIXES it.**
Measured with a two-module experiment: a callee's constant grown from 2 entries to 4 left the
untouched caller still returning **2**. UNITY's `URC_Emissions` therefore held a **frozen copy**
of `coin.VALID_CHAIN_IDS`, under a comment claiming the exact opposite — *"read from `coin`, NOT
COPIED… a chain-count change needs no UNITY redeploy at all."*

Stale, it is a money bug: `chain-emission` divided by the old count comes out too large, every
chain pays that share to its producer, and `stake-emission` is differenced against the same wrong
count — so the braid mints **more** than `block-emission`. Miners overpaid, the Vesta Vault
underpaid, every block, with no kill switch.

**Fixed properly rather than documented.** `stoa-ns.StoaChainIdsV1` (file `00`) declares
`UR_ValidChainIds`; `coin` implements it; UNITY holds `coin` in a **modref** of that type and
calls it with `::`, which dispatches at **call time**. UNITY now contains **zero** references to
`coin` — so a future chain-count change needs no UNITY redeploy, which is what the old comment
wanted to be true.

Guarded two ways: `_unitymintauthority.py` fails if `coin.VALID_CHAIN_IDS` reappears in UNITY's
code **or** if the modref binding disappears (both negative-tested), and `<<U-CHAINS>>` asserts
the list UNITY reads *is* the list `coin` declares. The structural half is in the **tool**, not
the REPL, because `describe-module`'s `code` carries comments — a `contains` over it read UNITY's
own explanation of the old line as the line itself. That was tried and it failed exactly that way.

**b] `XI_Credit`'s guard check is a reachable abort on the coinbase path.** It ends on
`(enforce (= retg guard) "Account guards do not match !")` — correct, and it stops a caller
overwriting a guard. But `coin.coinbase` offers the miner's **coin** guard, and the miner's
**Unity** account may have been created by a transfer or rotated independently. One such miner
winning one block would abort every attempt to build on that block, for ever.
`UR_GuardOrSupplied` reads the account's **own stored guard** and hands it back, making the
comparison trivially true **without weakening it** — nothing is overwritten, because the value
written is the value already there. Pinned by `<<U-MB2-10/11/12>>`, which prove in order that the
hazard is real, that the coinbase path survives it, and that the stored guard is unchanged.

**c] The vault repair was not idempotent.** It set `zombie-rewards` to `booked − exact`, correct
exactly once: after the first run `stoa-supply` *is* `exact`, so a re-send computed **0.0 and
wiped every parked remainder** — while `books-drift` still read zero, so no audit could see it.
Precisely the retry case idempotence exists for. Now a conservation law, `(booked + parked) −
exact`, pinned by a test written to fail first (`0.000000000038 → 0.0`).

## 8. What the REPL proves

- **`unity-harness.repl` — 661 assertions, 0 failures.** Including: pre-genesis is a no-op that
  **returns**; Unity height 0 pays the premine and creates **no** miner row; height 1 pays miner
  and vault with **money and books moving together**; a non-home chain pays its miner only; the
  braid identity `chains × chain + stake + foundation = block-emission` holds exactly; the guard
  hazard trio; and `<<U-WIRE1–5>>` — **holding nothing is refused, holding `coin.UNITY|MINT`
  mints**, with coin's real guard on the sealed critical chain.
- **`Stage00a_StoaTests.repl` — 28 assertions, 0 failures.** Books-drift zero, conservation across
  injections, dust bounded under one distributable unit, a **corrupted `unclaimed-count` no longer
  pays out the vault**, and the repair preserving parked dust on a re-send.
- **`CANARY-coin-upgrade.repl` — 10 assertions, 0 failures.** The only test that can see the
  absent-column class: it loads the **pre-upgrade** module, seeds an old-schema row, applies
  **this artefact**, and runs `coin.coinbase`.
- **`REPL/tools/_unitymintauthority.py`** — fatal in the gate. Five definitions whose removal *or
  rename* would stop block production permanently, and nothing else in the repo would notice.
  Six negative tests.

## 9. Pre-flight and post-deploy

```bash
python3 REPL/tools/_gate.py                       # must be GREEN
python3 REPL/tools/_coindeploy.py --check         # all four files verbatim + closure registered
python3 REPL/tools/_coindeploy.py --closure       # every in-module `coin.` reference accounted for
python3 REPL/tools/_unitymintauthority.py --check # the mint wiring
cd REPL && pact CANARY-coin-upgrade.repl
cd REPL && pact unity-harness.repl
python3 REPL/tools/_vaultsweep.py                 # RECORD THE BEFORE FIGURES
```

Record `stoa-supply`, `claims-exact` and `URV|KONTO`'s STOA balance **before** sending; the
repair's return value states the before/after split and that holdings are unchanged.

After:

```bash
python3 REPL/tools/_vaultsweep.py                 # must flip to the books-drift view, drift = 0
python3 REPL/tools/_registrylive.py --record      # re-confirm the registry snapshot
```

and on **every** chain, `/local`, free:

```
(length (stoa-ns.UNITY.P|UR_CriticalIMP))     ;; expect 2 live -> 3 after `02`
(stoa-ns.UNITY.UR_CriticalImpSealed)          ;; expect false -- do NOT seal yet
(stoa-ns.UNITY.XE_MintBlock ...)              ;; exists; nothing calls it yet
(ouronet-ns.O-UI-TWO.URC_UrStoa <account>)    ;; still answers -- ABORTS if `03` was skipped
```

## 10. Tooling notes

- **The artefacts are GENERATED.** `_coindeploy.py --write` writes `00`, `01` and `03`; `--check`
  is fatal in the gate. Edit the sources, never these. `02` is hand-authored and therefore the one
  file nothing diffs — it is short on purpose, and `_manualcalls.py` does **not** cover it
  (that tool resolves `ouronet-ns.` symbols only; this step names `stoa-ns` and `coin`). Its
  effect is instead REPL-tested by `<<U-IMC6g/6h>>` and `<<U-WIRE3/4>>`.
- **This is not a `_deploybundle.py` round**, so it has no `MANIFEST-round.md` and must **not** be
  added to `_cutround.py`'s `PENDING` list — `--check-pending` re-cuts from `_deploybundle.py`,
  which knows nothing about `coin` or UNITY.
- **`Deploy/PureV26/00_deploy.pact` is the 2026-11-09 coin round and is now FROZEN.** It used to
  be the live generated slot, which worked only while `coin.pact` had not changed since it
  shipped.
