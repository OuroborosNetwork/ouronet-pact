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
| transactions | **4** |
| modules | **coin** (root ns) · **stoa-ns.UNITY** · **ouronet-ns.O-UI-TWO** |
| interfaces shipped | **1 NEW** — `stoa-ns.UnityMakerV2` (V1 is live and cannot be changed) |
| tables created | **0** — UNITY's eleven are commented for upgrade mode; coin's and O-UI-TWO's declare none |
| schema fields added | **1** — `UrStoaVaultSchema.zombie-rewards` |
| fix transactions | **0 separate** — the vault repair rides **inside `00`**, and must |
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

**The repair inside `00` is not optional.** Mainnet chain 0 carries ~**0.0998 STOA** booked as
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
| **00** | `00_deploy.pact` — coin + vault repair | **ALL TEN (0–9)** | a Stoa master, **unscoped** |
| **01** | `01_deploy.pact` — `UnityMakerV2` + UNITY | **ALL TEN (0–9)** | UNITY governance (`GOV\|STOA_MASTERS`) |
| **02** | `02_MANUAL_register-unity-mint.pact` | **ALL TEN (0–9)** | a Stoa master, **unscoped** |
| **03** | `03_deploy.pact` — `O-UI-TWO`, module-only | **chain 0** | `ouronet-ns` Demiurgoi |

`00` **must** precede `02` (the guard must exist to be registered) and `03` (which re-pins to the
new coin). `01` must precede `02` in practice and cannot follow `04`. **Do not send `A_SealImp`**
— sealing the critical chain is the last act of wiring, after a real block has been seen to mint.

Gas: `00` exec **126,195** + size ~344 ≈ **127 K / 2 M**. `01` size ~**28,569**. `02`/`03`
negligible. Nothing is near the limit.

`00`'s repair is a **no-op off chain 0** and that is load-bearing: every vault reader enforces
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

### ⚠️ BUT THAT SKETCH AS WRITTEN IS A DEPLOY-ORDER CYCLE — found 2026-12-09, needs a decision

The binding above names **both** an interface (the type) and a concrete module (the value), and
Pact needs both present at the caller's deploy. `_livesandbox.py` records the rule in its own
words: *"a modref names an interface as the TYPE and a concrete module as the VALUE, and Pact
needs BOTH loaded — the interface for the shape, the module because it is being bound. They
decouple the SHAPE, not the binding."*

So:

- `coin` binding `stoa-ns.UNITY` needs **UNITY deployed first**;
- UNITY references `coin.VALID_CHAIN_IDS` and so needs **coin deployed first**.

**That is a cycle.** On mainnet it is survivable by accident — both modules already exist, so an
*upgrade* of either resolves — but it means a **from-scratch deploy of neither is possible**, and
it breaks the REPL immediately: the Stoa sandbox loads `coin` at phase 4 and UNITY long after, so
a hard reference from `coin` makes every suite fail to load.

**The resolution is the pattern UNITY already uses for DALOS** — store the modref and register it
after both exist. `UNITY.UR_UVV|Dalos` reads `module{stoa-ns.StoaAccountReaderV1}` out of a table,
written by `A_UVV|RegisterDalos`. `coin` would get the same: a stored
`module{stoa-ns.UnityMakerV2}`, an admin `A_RegisterUnity`, and the coinbase calling through the
stored handle.

**It is not a drop-in, and that is why it is flagged rather than built:**

- the **type** still needs `UnityMakerV2` present at `coin`'s deploy, so the interface must load
  **before** `coin` — a Stoa-sandbox reorder touching every suite. (It is sound: the interface
  references nothing from `coin`. It also *fixes* from-scratch deployability.)
- a stored modref means a **new table in `coin`**, which an upgrade transaction cannot create —
  so a separate `*_MANUAL_create-*` step.
- and the coinbase must stay **total** when nothing is registered yet: a plain `read` of a missing
  row aborts (deliberately, in UNITY's case), which on the coinbase is a halt. It needs a
  `with-default-read` **boolean** gate — *is Unity wired?* — and the mint skipped when false. A
  modref field cannot itself be defaulted; there is no null modref.

That makes the coinbase round **five** steps, not one, and adds a table to `coin`. Worth doing
properly rather than quickly.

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

## 6. ⛔ THE GREEN LIGHT — a mock chain, a lowered genesis height, two observations

**This is the acceptance criterion.** Owner ruling, 2026-12-09:

> *"The thing: when we make the deploy pipeline, we do the normal verification in REPL as much as
> we can to make sure it works, but the final green light is earned once we deploy it on a mockup
> chain running locally on the server from an extracted backup with an artificially lower unity
> start blockheight. For example we deploy the contracts at a given block then wait 10-15 minutes
> for that blockheight to pass, and observe two things: 1) the deployment don't break and stalled
> the chain 2) once the blockheight passed unity is generated correctly. Then and only then we
> have had passed all the tests."*

**Why the REPL cannot substitute, stated plainly: a REPL cannot stall.** It has no block
production at all. `coinbase` runs unattended on every block, an abort there stops production, and
because a transaction needs a block the repair can then **never be submitted**. The 661 harness
assertions prove the *arithmetic* of the split. They cannot prove ten real chains kept moving
across the boundary — and that is the one event nobody gets to retry.

### 6.1 Build the mock round

```bash
python3 REPL/tools/_coindeploy.py --write              # the real round first
python3 REPL/tools/_coindeploy.py --mock <height>      # e.g. --mock 820000
```

This writes `Deploy/PureV69/MOCK-<height>/` plus a `MOCK.md`. Pick `<height>` a few hundred blocks
**ahead of the mock node's current height** — far enough to land all the transactions first, close
enough to cross inside 10–15 minutes. A height already passed makes the mint fire during the
deploy and tests the wrong thing; a height too far away is a wait, not a test.

**The one difference is PROVEN, not promised.** `01_deploy.pact` differs from the real round on
exactly one line — UNITY's `(defconst UNITY|GENESIS-STOA-HEIGHT:integer …)` — and the generator
**refuses to write** otherwise: a different line count, more than one differing line, or a
differing line that is not that `defconst` are all hard failures. `00` and `03` are byte-identical;
`02` is copied verbatim. The proof is printed and written into `MOCK.md`.

The reference for that diff is the **artefact on disk**, not a fresh build — the first version
compared the mock against a build it had just made in the same call, so any drift moved both
sides identically and "exactly one line differs" was true *by construction*. Negative-tested: it
let an unrelated change straight through. Four guards now, all fatal.

**The height cannot simply be made configurable instead.** `UC_UnityIndex`'s docstring gives the
reason: the identity `unity_height = stoa_height − 1,000,000` *"must be DERIVABLE, never recorded,
so a Unity-mode explorer can compute it rather than trust a ledger."* A stored height is a ledger,
and `read-msg` in a deploy pipeline is separately forbidden (owner, 2026-12-01). So the constant
stays and the mock edits the literal, under proof.

### 6.2 Stand the node up — backup flag, **renamed network**, CPU mining

Owner, 2026-12-09, on the actual mechanics:

> *"There is a backup flag with which you can output the whole live blockchain database and we
> deploy against it, we run a node separately with a different network name and we test against
> this isolated node which would mine via CPU mining to propagate blocks."*

1. **Dump the live database** with the node's backup flag — the whole thing, all ten chains.
2. **Restore it into a separate node run under a DIFFERENT NETWORK NAME.** That rename *is* the
   isolation, and it is a stronger guarantee than a firewall rule: a node on another network
   **cannot peer with mainnet even by accident**, so there is no configuration you can get wrong
   that leaks a mock transaction onto the real chain.
3. **It mines on CPU** to produce its own blocks. Nothing else propagates them, which is exactly
   what makes observation 1 meaningful: if the coinbase aborts, the miner stops being able to
   build and the height simply stops.

**Checked, and it is what makes the rename safe: the contracts carry no network dependence at
all.** The only occurrence of the string in `coin.pact` or `01_UNITY.pact` is a `format` message
about allocations. So renaming the network cannot change what the code does — the mock runs *the
same contract*, which is the whole premise of testing on it.

**The name goes in TWO places and both must match, or a healthy node looks like a broken
contract.** It is a URL path segment — `/chainweb/0.0/<network>/chain/<c>/pact/api/v1/local` —
**and** the `networkId` inside the signed command. Every read tool now takes it:

```bash
python3 REPL/tools/_unitylive.py  --node http://<mock> --network <mock-net> --genesis <height>
python3 REPL/tools/_vaultsweep.py --node http://<mock> --network <mock-net>
```

(`--node`/`--network` are also read from `OURONET_NODE` / `OURONET_NETWORK`, so you can export
them once for a session instead of repeating them.)

4. **Prove it is producing blocks BEFORE you touch it**, and let it tell you which height to use:

```bash
python3 REPL/tools/_unitylive.py --node http://<mock> --network <mock-net> \
                                --genesis 1000000 --watch 180 --advise 12
```

`[1] LIVENESS` must be green on all ten chains first — a chain that was already stuck tells you
nothing about your round. The same run prints **HEIGHT ADVICE**: it measures chain 0's actual
block rate and names the height that is ~12 minutes out.

**Do not pick that height by analogy with mainnet.** CPU mining will not match mainnet's rate —
measured on mainnet while writing this, chain 0 gains ~2.1 blocks/min, and a CPU-mined mock may
be far faster or far slower. A height guessed too low makes the mint fire *during* the deploy and
tests nothing; too high is an afternoon of waiting, not a test. Take the number the node gives
you, then **leave room for the four transactions to land first** — if sending them takes longer
than the window, raise `--advise` and regenerate the mock.

### 6.3 Deploy, then wait

3. Send **`00` → `01` → `02` → `03`** from `MOCK-<height>/`, in that order, on all ten chains
   (`03` is chain 0 only). The order is forced — §2 and §3.
4. **Observation 1 — it did not break or stall the chain.** Immediately, and again after a few
   minutes:
   ```bash
   python3 REPL/tools/_unitylive.py --node http://<mock> --network <mock-net> \
                                   --genesis <height> --watch 300
   ```
   Every chain must still advance. Watch also for `hash not blessed` (the dot-pin closure, §5)
   and `Key not found in object` (the new `zombie-rewards` column on the coinbase path).
5. **Then wait for the boundary** — 10–15 minutes, by construction of `<height>`.
6. **Observation 2 — Unity is generated correctly.** Same command. `[4] CORRECTNESS` is what
   must now be green, and "correctly" means all of:

   | check | what it would mean if it failed |
   |---|---|
   | every chain **still advancing** | the mint aborts on some block — the unrecoverable case |
   | `unbacked = 0`, every chain | Unity exists that no account holds, or the reverse |
   | the foundation holds **500,000,000** | the Unity-height-0 branch did not pay the premine |
   | vault `drift = 0`, `books-drift = 0` | the vault's books disagree with its own rows |
   | vault **balance ≥ books** | claims are unbacked — the money is not there |
   | local supply **> 0** on every chain | the per-chain share is not reaching block producers |
   | the **braid identity** holds | the chain count UNITY was deployed against is stale (§7a) |
   | vault/premine figures on **chain 0 only** | whole-block shares are being paid per chain — a 10× over-mint |

   The tool reports the two observations **separately and refuses to conflate them**: on a chain
   where the round has not landed, or which has not crossed the boundary, it says so and tells you
   it is *not* the green light.

### 6.4 And the coinbase round must be replayed the same way

Steps 1–3 of §2 are in this round; **step 4 — the coinbase actually calling the mint — is what
makes Unity appear at all.** So observation 2 cannot be satisfied by this round alone: the mock
must carry the coinbase round too, and cross the boundary with it live. Until §4's cycle is
resolved that round does not exist yet, which means **this round can be mock-tested for
observation 1 now, and observation 2 only once step 4 is built.**

**If any chain stalls, nothing ships.** The round is cheap to rebuild; a halted mainnet is not.

## 7. Three things found while building this, each now pinned

**a] A cross-module `defconst` is INLINED at the caller's deploy.** Measured with a two-module
experiment: a callee's constant grown from 2 entries to 4 left the untouched caller still
returning **2**. UNITY's `URC_Emissions` therefore holds a **frozen copy** of
`coin.VALID_CHAIN_IDS`, and its comment claimed the exact opposite — *"read from `coin`, NOT
COPIED… a chain-count change needs no UNITY redeploy at all."* All of it false.

It cannot abort (no coin code runs, no coin table is touched), but **a chain-count change requires
a UNITY redeploy**: otherwise `chain-emission` is divided by the old count, every chain pays that
too-large share, and `stake-emission` is differenced against the old count too — the braid mints
*more* than `block-emission`, miners overpaid, vault underpaid, no error anywhere. Corrected in
source; pinned by `unity-harness.repl` `<<U-CHAINS>>`.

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
