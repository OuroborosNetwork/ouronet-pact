# Deploy/PureV69 — DEPLOY CARD

> ## STATUS 2026-12-26 — **SENT. 01–06 ARE ALL ON MAINNET.** (supersedes the 2026-12-09 banner below)
>
> **VERIFIED AGAINST THE CHAIN, not against this card.** `coin` carries `XE_MintBlock` (file 05,
> the coinbase mint) and `zombie-rewards` (file 02, the vault repair); `stoa-ns.UNITY` implements
> `UnityMakerV2` and declares `UNITY|FreeMove` (file 03); `O-UI-TWO` is live bound to
> `TrueFungibleTransferV4` + `OuronetDalosV4`, which is file 06's content exactly.
>
> **THE BANNER BELOW SAT WRONG FOR AN UNKNOWN NUMBER OF DAYS, AND THAT HAS A COST.** On 2026-12-26
> an agent building PureV81 read it, believed five transactions were outstanding, and wrote
> PureV81's send order around a round that needed nothing — telling the owner he had to send V69
> after V81. He pushed back (*"why the fuck do i need to deploy now v69?"*), and the correction
> went further than the status: because these modules ARE live, the `O-UI-TWO` rebind that V81's
> interface bump requires belongs in **V81**, not here. It ships there as steps 18–19.
>
> **A STATUS LINE IN A CARD IS NOT EVIDENCE.** `_livemodules.py --diff` and `describe-module` are.
> This card is kept because its HAZARD sections are still the authority on the cross-chain Unity
> stranding — but for "was it sent", ask the chain.
>
> ---
>
> ## SUPERSEDED — STATUS 2026-12-09 — FILE 01 IS ON MAINNET. 02–06 ARE NOT SENT.
>
> File `01` — the two interfaces — was deployed to **all ten mainnet chains** on 2026-12-09, while
> the operator believed the target was the Homunculus mocknet. It was not: the Homunculus toggle
> existed only as uncommitted files on one workstation, so the build in use had no such mode and
> routed to the real node, as it was built to.
>
> **Nothing is broken by it.** Neither interface is implemented by anything on mainnet — `coin`
> still implements its original five, `stoa-ns.UNITY` still implements `UnityMakerV1` — and all ten
> chains kept producing blocks either side of the send. An interface nobody implements is inert.
>
> **But Pact cannot upgrade an interface, even to an identical body**, so file 01 can never be sent
> to mainnet again. The mainnet round now **starts at 02**, and `mainnet/01` is emitted as
> `01_ALLCHAINS_interfaces.LANDED-ON-MAINNET.md` — a record, not a transaction, so it cannot be
> opened in a deploy editor and sent by reflex. `homunculus/01_ALLCHAINS_interfaces.pact` **is**
> still a real transaction and still must be sent; Homunculus never received it.
>
> The two interface bodies are now **frozen**: `_coindeploy.py --check` hashes them against what is
> on chain and is fatal on any edit, because no round could reconcile a divergence.
>
> **Five transactions remain.** They must not be sent until the mocknet boundary test has been run
> — §6, and
> [`HOW-MOCKNET-TESTING-WORKS.md`](../../OuronetInformational/HOW-MOCKNET-TESTING-WORKS.md).

> ## HAZARD — AN IN-FLIGHT CROSS-CHAIN UNITY TRANSFER WILL BE STRANDED BY THIS ROUND
>
> **MEASURED ON HOMUNCULUS, 2026-12-12. Not a theory; it happened.**
>
> A Chainweb yield carries a **provenance**, `(targetChain, moduleHash)`, fixed at the moment
> the yield is created. The continuation on the target chain recomputes it from the module
> that is live **there, then**. So if the module is upgraded between one step and the next,
> the pact can no longer be continued:
>
> ```
> Yield provenance does not match,
>   received: Provenance 8 Bzcze2Op6iguNhzBpl67…   <- hash when step 1 yielded
>   expected: Provenance 8 01X51dlFQcX71x2ltpCb…   <- hash live on chain 8 now
> ```
>
> Confirmed by querying the node: `describe-module "stoa-ns.UNITY"` on chain 8 returns
> `01X51dlFQcX71x2ltpCb-VsIBNNnEUjc1sOnEXo1qWo`, exactly the "expected" value. The "received"
> value is the module that was live when the yield was written, three hours and one re-deploy
> earlier.
>
> **THE FUNDS ARE NOT RECOVERABLE BY RETRYING.** `01_UNITY.pact` contains **zero**
> `step-with-rollback` forms, so there is nothing to roll back to. In the measured case
> 46.863455293395 Unity sits debited from chain 9, forwarded past chain 0, and never credited
> on chain 8 — it exists in the yield and nowhere spendable. Resubmitting produces the same
> refusal every time, because the mismatch is not transient.
>
> ### What this means for the mainnet send — OWNER RULING, 2026-12-12
>
> **This round ships NO `bless`, and that is deliberate.**
>
> *"on mainnet we dont use bless hashes, as were going to make all the necessary upgrades
> before block 1 mil. when 1 mil arrives, everything is in place as it should be, and we
> simply leave it moving. We call that Unity version … unity-v1. If we need a unity v2, we'd
> use the bless of v1, to not strand funds."*
>
> The reasoning holds because the exposure window is empty. Every UNITY upgrade happens
> BEFORE the emission starts at block 1,000,000, while no third party holds Unity and no
> public cross-chain traffic exists — so there is nothing in flight for a redeploy to strand.
> **UNITY-V1 is defined as the module live when block 1,000,000 arrives.**
>
> ### The standing policy from unity-v1 onward
>
> | upgrade | what it needs |
> |---|---|
> | logic, events, messages — no change to the defpact's shape | **bless the predecessor.** Zero downtime; in-flight pacts finish under the new code. |
> | the defpact's SHAPE changes — step count, or the yielded `crosschain-schema` | bless is **not** sufficient. A blessed old yield would meet new code expecting a different payload. This needs a cross-chain barrier and a drain. |
>
> **Blessing must be CUMULATIVE.** A defpact has no expiry — a yield sits until continued, for
> ever if nobody continues it — so v3 blesses v2 *and* v1, v4 blesses all three. Kadena's
> `coin-v5` does exactly this, naming each version in a comment.
>
> **The barrier is therefore NOT being built.** It is the right answer only for the second row,
> and the second row announces itself: changing the yielded schema means bumping an interface,
> which Pact cannot do in place. That bump is the signal to stop and drain.
>
> ### The one assumption to verify before sending
>
> That no third party holds Unity on mainnet today, and that no cross-chain Unity pact is open.
> The live mainnet module ALREADY implements `fungible-xchain-v1`, so it is capable of it — the
> claim is about usage, not capability. Read the holders and any open pacts once, rather than
> assuming; it is the single fact the ruling above rests on.
>
> ### If a pact is ever stranded anyway
>
> Restore the module whose hash the yield names, on the TARGET chain only, continue, then
> re-upgrade:
>
> 1. redeploy the **previous** module bytes to the target chain (for the measured case,
>    `homunculus/27_…fee-event.pact` on chain 8) — its hash is what the yield expects;
> 2. run the continuation from Unity-Money -> Crosschain -> Continue X-Chain;
> 3. redeploy the current module (file 28) to that chain again.
>
> Upgrade-mode deploys emit no `create-table`, so steps 1 and 3 are ordinary redeploys. This
> is worth doing on a mocknet only to prove the path; on mainnet it is the difference between
> stranded value and recovered value.

Three things, in one round:

1. **The UrStoa vault moves to the Unity Vesta Vault architecture** — the last-claimant dust
   sweep is retired and replaced by recycle-at-creation.
2. **Native Unity starts being generated at Stoa block 1,000,001** — the mint, its authority,
   its wiring, and the coinbase call that drives it.
3. **The dot-call closure** the coin upgrade forces, plus the chain-set read that stops being an
   inlined copy.

**Folded in 2026-12-10, after the mocknet round, two further changes:**

4. **The volumetric tax charges from 1.0 instead of 10.0** — in `U|DPTF` (file 07) *and* in
   UNITY's port of it (inside file 03). The tax weights each digit of the amount's integer part by
   its position and position 0 weighs **exactly zero**, because its weight is `log_7(1)` and the
   log of 1 is zero in any base. So everything under 10 was taxed nothing and any sum could be
   split into sub-10 pieces to pay nothing at all. Inside `[1, 10)` — and nowhere else — the
   amount is now multiplied by ten, taxed, and divided back. **At and above 10 nothing changed**,
   digit for digit, which is what makes the change safe to apply to live assets.
5. **The gas station will fund more than 850 gas** (files 08 + 09). It had to: a cross-chain Unity
   depart is 1,244 gas, so the station paid for the one Unity movement that barely needs a subsidy
   and refused every one that does.

| | |
|---|---|
| transactions | **8 left for mainnet** — 02–09; `01` landed 2026-12-09 and is now a record. **10 for Homunculus** — 01–09 (mirrored by `--mock`) plus the UNITY re-deploy 21, none sent |
| modules | **coin** (×2 — see §3) · **stoa-ns.UNITY** · **ouronet-ns.O-UI-TWO** · **ouronet-ns.U\|DPTF** · **stoa-ns.stoic-xchain** |
| interfaces shipped | **2 NEW** — `stoa-ns.StoaChainIdsV1`, `stoa-ns.UnityMakerV2`. **Both already on mainnet** (file 01, 2026-12-09); still owed to Homunculus |
| tables created | **0** — UNITY's eleven are commented for upgrade mode; coin and O-UI-TWO declare none |
| schema fields added | **1** — `UrStoaVaultSchema.zombie-rewards` |
| fix transactions | **0 separate** — the vault repair rides **inside `02`**, and must |
| verified | gate **GREEN** 44,6xx assertions · `unity-harness` **691/0** · Stage00a **28/0** · canary **10/0** |
| **blocked on** | **§6 mocknet run.** `_mocknet.py --presend` refuses until it is recorded. |

---

## 1. Why the vault change

`URC_URV|ClaimableRewards` used to pay the **whole vault** to whichever claimant happened to be
last, to flush rounding dust no ordinary collect could reach. That makes `unclaimed-count` a
**price input** rather than a statistic — and it is delta-maintained across
inject/stake/unstake/collect. A count reading 1 while two accounts were genuinely owed handed the
first of them everything. Measured exposure: **~116,900 STOA**.

The vault now follows `stoa-ns.UNITY`: each remainder is computed **where it arises** and parked
in `zombie-rewards` — at injection (`effective − gained×score`) and at payout
(`exact − floor(exact)`). `stoa-supply` is exactly the sum of outstanding claims, the vault
empties to zero, and **no payout reads a counter**. Parked dust is a deferral, not a write-off.

**The repair inside `02` is not optional.** Mainnet chain 0 carries ~**0.0998 STOA** booked as
owed and reachable *only* by the sweep. Removing the branch without re-labelling the books would
strand it for ever. No STOA moves — the repair only splits what the vault already holds into
*owed* and *not yet distributable*, and it is idempotent (§7c).

## 2. Why the Unity rollout is staged inside the round

`UNITY.XE_MintBlock` opens with `(P|UEV_IMC-Critical)`, which is an **`enforce`**. What satisfies
it is a **capability guard** built from `coin.UNITY|MINT`, because a coinbase has **no signer**.
That forces the order by construction:

- the guard **cannot be registered until `coin` defines the capability** → coin before 04;
- a coinbase calling the mint **before** registration aborts on **every block, every chain**;
- and once block production stops, **the registration can never be sent**, because a transaction
  needs a block.

So `coin` is deployed **twice in this round** — `02` without the coinbase call, `05` with it —
and `04` sits between them. That is not a style choice and no design removes it: it is a property
of the gate.

**The height gate lives in UNITY, not `coin`.** `XE_MintBlock` returns a sentence before Stoa
height 1,000,001 and **never `enforce`s**, so from `05` onward `coin` calls it on *every* block
and the cross-module path, the IMC guard and the modref binding all go live at a moment somebody
**chose** — running ~185,000 times before a single Unity exists. Gate it in `coin` instead and
the path is first exercised at block 1,000,000, unattended.

Measured live: `URC_Emissions` returns **all zeros** below 1,000,001 and does not abort. At
1,000,000 (Unity height 0) it is **500,000,000 to the foundation only**; from height 1, the chain
and stake shares.

## 3. Send order — and the chain scope is in the filename

| # | file | chains | keyset |
|---|---|---|---|
| **01** | `01_ALLCHAINS_interfaces.pact` — `StoaChainIdsV1` + `UnityMakerV2` | **ALL TEN** | `stoa-ns` namespace admin |
| **02** | `02_ALLCHAINS_coin.pact` — coin + vault repair + mint authority | **ALL TEN** | a Stoa master, **unscoped** |
| **03** | `03_ALLCHAINS_unity.pact` — UNITY, module-only | **ALL TEN** | UNITY governance |
| **04** | `04_ALLCHAINS_MANUAL_register-unity-mint.pact` | **ALL TEN** | a Stoa master, **unscoped** |
| **05** | `05_ALLCHAINS_coin-coinbase-mint.pact` — **THE IRREVERSIBLE ONE** | **ALL TEN** | a Stoa master, **unscoped** |
| **06** | `06_CHAIN0_o-ui-two.pact` — the dot-pin closure | **chain 0** | `ouronet-ns` Demiurgoi |
| **07** | `07_CHAIN0_u-dptf-volumetric-from-1.pact` — `U|DPTF`, module-only | **chain 0** | `ouronet-ns` Demiurgoi |
| **08** | `08_ALLCHAINS_stoic-xchain-V4.pact` — the gas-station ceiling | **ALL TEN** | `ns-admin-keyset` |
| **09** | `09_ALLCHAINS_rotate-gas-stations.pact` — **this is what applies it** | **ALL TEN** | `ns-admin-keyset` |

**The scope is in the name because getting it wrong is silent.** Sending a chain-0 file to chain 7
fails loudly; **missing** a chain does not — that chain keeps running the old module and nothing
reports it. A filename is read every time the file is sent; a line in a card is read once.

**Every step is forced by something:**

- **01 → 02** — `coin` now `implements stoa-ns.StoaChainIdsV1`, and an `implements` of a missing
  interface is **fatal at load**. 02 will not deploy without it.
- **the interfaces are their own transaction** — a deployed interface can *never* be re-sent, even
  byte-identically. Bundling them into a module's transaction would make that transaction
  un-re-sendable, and `02` carries a repair block written to be idempotent *precisely so it can*
  be re-sent after a timeout.
- **02 → 03** — UNITY binds `coin` in a modref, and a modref needs its **module** present at load.
  Measured: `Cannot find module`.
- **02 → 04** — the guard is `(create-capability-guard (coin.UNITY|MINT))` and cannot be built
  before that capability exists.
- **04 → 05, CONFIRMED ON ALL TEN CHAINS FIRST.** ⛔ This is the one that bites. Send `05` with the
  guard unregistered anywhere and that chain's coinbase aborts every block and cannot be repaired.
  **One chain missed is one chain dead.**
- **05 → 06, and NOT 02 → 06.** `O-UI-TWO` dot-calls `coin`, so its dependency closure pins coin's
  **hash**. Reshipped after `02` it would be re-pinned to the **intermediate** coin, and `05`
  would then supersede that hash and leave it aborting with `hash not blessed` all over again. A
  dot-pinned caller must be reshipped after the **last** deploy of what it pins. *(This was a real
  bug: as two separate rounds the ordering was invisible — consolidating into one numbered list is
  what exposed it.)*

- **07 is independent of 02–06**, and of the Unity files in particular. `U|DPTF` is reached only
  through a `module{UtilityDptfV2}` modref resolved at runtime — `_dotpin.py --check` reports
  **zero** dot callers — so nothing else has to ship with it and it can go whenever chain 0 is
  convenient. Its interface is **unchanged**, so the transaction carries the module ONLY; shipping
  the identical interface would abort and take the upgrade with it.
- **07 ↔ 03 ARE A PAIR, in meaning if not in ordering.** Both carry the same change to the same
  formula — the volumetric tax charging from 1.0 — because `UNITY` holds a **port** of
  `U|DPTF.UC_VolumetricTax` rather than calling it. It cannot call it: Pact resolves module names
  at compile time, so naming an `ouronet-ns` module inside UNITY would load on chain 0 and leave
  the other nine stuck. Send one without the other and **native Unity and wrapped Unity charge
  different fees on 1–10 units.** Parity is held by `<<U-VTT>>` in `unity-harness.repl`, which asks
  both implementations at 25 points and compares them to each other.
- **08 → 09, and 08 ALONE DOES NOTHING.** `create-user-guard` freezes its arguments, so each
  station's ceiling lives in a **stored closure** reading `{"args": [{"int": 850}]}`. No module
  upgrade can reach it. 08 changes what the guard *builder* produces; **09 is what installs it.**
  Read the guard back afterwards — a silent no-op looks exactly like success.
- **⛔ 05 → 08, AND THIS ONE IS A DOT-PIN, SO IT IS THE DANGEROUS KIND.** `stoic-xchain`
  dot-calls `coin`, so its dependency closure **pins coin's hash** — and this round upgrades
  `coin` twice, in `02` and in `05`. Deploy `08` before `05` and it is pinned to the
  *intermediate* coin; `05` then supersedes that hash and `09` aborts with
  **`hash not blessed`**, which reads like a permissions problem and is not one. `08` must come
  after **`05`, the last coin deploy**, exactly as `06` does.

  **What is safe, and it matters that it is:** the station's *hot* path —
  `enforce-at-or-below-current-min-gas-price`, reached through the guard **persisted on the
  account** — dot-calls only `coin.UC_MinimumGasPriceANU`, which is `chain-data` plus four
  defconsts with **no table read**, so there is nothing to abort. And a persisted
  `create-user-guard` serialises as a **function name**, not a hash, so it resolves against
  whatever `coin` is current. **The stations keep paying gas throughout the round.** It is only
  the two *admin* functions — `create-xchain-gas-account` / `update-xchain-gas-account`, which
  dot-call `C_CreateAccount` / `C_RotateAccount` and **do** write coin's tables — that need the
  fresh pin. `09` is one of them.

  *(`_coindeploy.py`'s closure scan is what caught this, by reporting `stoic-xchainV4.pact` as an
  UNREGISTERED `coin` dot-caller. The entry for V3 had already written down the condition —
  "both accounts already exist and nothing is pending; if one is ever needed, redeploy
  `stoic-xchain` first" — and `09` is that something becoming pending.)*

**Do not send `A_SealImp`** — sealing the critical chain is the last act of wiring, after a real
block has been seen to mint.

Before sending `05`, on **every** chain, `/local` and free:

```
(contains (coin.GOV|UNITY|GUARD) (stoa-ns.UNITY.P|UR_CriticalIMP))   ;; must be TRUE
```

or `python3 REPL/tools/_unitylive.py --node <n> --network <net>`, whose `[2] WIRING` answers it
per chain and distinguishes *"round not landed"* from *"present but not registered"*.

Gas: `02` exec ~126 K + size ~393; `03` size ~23,800; `05` size ~250; `07`/`08` are small
module-only transactions and `09` is two calls. Nothing near the 2 M limit.

`02`'s repair is a **no-op off chain 0** and that is load-bearing: every vault reader enforces
`UEV_ChainZero`, chains 1–9 have the table and **no row**, so an `update … USV` there would fail
with *row not found* — and because the repair rides inside the upgrade, that failure would take
the **module upgrade down with it on nine chains**. The chain-id test therefore comes first. The
module hash is computed over the `(module …)` form, not the transaction, so appending the repair
changes no hash and all ten chains report an identical `describe-module` hash.

## 4. There is no PureV70, and the coinbase call is generated

An earlier draft split `05` into its own round. **Folded in** (owner, 2026-12-09) — splitting it
did not make it safer, because the safety comes from the **order** and from `04` being confirmed
on all ten chains, both of which are properties of this list rather than of how many folders it
spans.

**The mint block is not in `coin.pact`, and that is forced.** A modref *value* binding needs its
module present at **load** — measured: `Cannot find module`. The Stoa sandbox deploys `coin` at
phase 04 and UNITY at the end of Stage 1, so putting the call in `coin.pact` would make **every
REPL suite in the repo fail to load**. The sandbox cannot be reordered either, because UNITY binds
`coin` for the chain set. So `coin.pact` stays the single hand-maintained source and the live
mirror, and `05` is **composed** from it plus one anchored block — two hand-kept coin sources
would drift, and the symptom would be shipping a module that is not the one the gate ran against.

Four guards, and they refuse rather than guess: the anchor **exactly once**, `coin` must still
define `UNITY|MINT`, `coin.pact` must **not** already name `stoa-ns.UNITY`, and the result must
contain **exactly one** `ref-UNITY::XE_MintBlock`. All four read **stripped code**, not raw text —
the first version read raw and refused to emit, because `coin.pact` *mentions* `stoa-ns.UNITY`
three times in comments.

**And the owner's sequence works — proven, not argued:**

```
1] coin-A loaded -> stage 1
2] unity loaded, sees 2 chains
3] coin-B loaded -> stage 2 ; unity via modref says 2
4] unity still answers after coin was upgraded under it: 2
5] and coin-B reaches unity: 2
```

## 5. The dot-call answer

**Seven in-module `coin.` sites, three live modules** — the full list asked for:

| module | function | call | verdict |
|---|---|---|---|
| `ouronet-ns.O-UI-TWO` | `URC_UrStoa` | `URC_URV\|ClaimableRewards`, `UR_URV\|UserSupply` | **reads coin's tables → would abort. Ships as `06`.** |
| `ouronet-ns.DALOS` | `UEV_enforce-notional-at-floor` | `UC_MinimumGasPriceANU` | pure — cannot abort; stale logic only |
| `stoa-ns.stoic-xchain` (live body = `…V3.pact`) | `enforce-at-or-below-current-min-gas-price` | `UC_MinimumGasPriceANU` | **the hot path** — pure, cannot abort |
| | `UDC_XChainGasGuard` | `gas-only` | guard *creation* only; the persisted guard stores a NAME |
| | `create-xchain-gas-account` | `C_CreateAccount` | writes coin's tables — admin-only, one-shot, already run |
| | `update-xchain-gas-account` | `C_RotateAccount` | same |
| `stoa-ns.UNITY` | `URC_Emissions` | `coin.VALID_CHAIN_IDS` | a **constant**, not a call — see §7 |

**`O-UI-TWO` is the only one that must reship**, and it is reshipped in this round by redeploying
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

**Send `01` → `02` → `03` → `04` → `05` → `06`** (§3). Then:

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
