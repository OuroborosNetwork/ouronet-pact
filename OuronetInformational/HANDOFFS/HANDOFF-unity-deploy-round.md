# HANDOFF — the UNITY deploy round
<!-- purpose: CHECKPOINT of the in-flight UNITY work and the round that must carry it: what is built, what is not, the measured interface cascade, and the ordering constraints. -->

Checkpoint, 2026-11-21, **superseded in its sizing by 2026-11-22**. Not a finished round plan —
a record of where the work stands and what the round will have to carry, measured rather than
remembered.

Read [`HOW-DEPLOY-ROUNDS-WORK.md`](../HOW-DEPLOY-ROUNDS-WORK.md) first. This document applies
that procedure to one body of work; it does not restate it.

> **THE ROUND IS BUILT: `Deploy/PureV31/`, 15 transactions, and its README is now the
> authoritative plan.** Read that first; this document is the reasoning behind it. Two things
> here are OUT OF DATE by design and are kept because the reasoning still matters:
>
> - **The cascade is 12 modules here. The round ships 24.** Two more interfaces bumped after
>   this was written. Never size a round from a remembered number — §3's *method* is the part
>   to reuse.
> - **UNITY no longer depends on DALOS or `U|G`.** On 2026-11-22 all seven `ouronet-ns`
>   references were removed so the module could be deployed on the nine non-home chains, which
>   it could not be before: Pact resolves a module name when it COMPILES, so `implements
>   ouronet-ns.OuronetPolicyV2` and `ouronet-ns.DALOS` were each fatal at LOAD off chain 0, and
>   **gating the call does not help** — a reference reached only inside
>   `(if (= chain-id "0") …)` still aborts the deploy. The fix: a `stoa-ns` mirror interface,
>   a localised `UEV_Any`, and DALOS as a STORED MODREF typed on `stoa-ns.StoaAccountReaderV1`
>   (which DALOS now implements). So UNITY loads FIRST in the chain, not after DALOS — the
>   opposite of what §4 says. See `Deploy/PureV31/README.md` § *RESOLVED 2026-11-22*.

---

## 1. What is BUILT and must ship

### New, never on chain

| | namespace | note |
|---|---|---|
| `UNITY` | `stoa-ns` | the module |
| `UnityMakerV1` | `stoa-ns` | `UnityEmissionSchema`, `URC_Emissions`, `XE_Mint` |
| `UnityVestaVaultV1` | `stoa-ns` | the UVV surface |
| `UnityWrapV1` | `stoa-ns` | the wrapped-Unity peg — `XE_UnwrapWithdraw`, `XE_SettleWrappedFee` |

**Its deploy position moved** and that is part of the round. UNITY now loads BETWEEN `DALOS` and
the rest of Core, not last. It depends on exactly two Ouronet modules — `DALOS`
(`UEV_EnforceAccountExists`, `UR_AccountGuard`, `UR_AccountStoa`) and `U|G` (`UEV_Any`) — so it
can come that early, and it has to, because `TFT` (`09_`) will need to name it for the fee
settlement below.

### Changed shape (`_livemodules.py --diff`)

| module | what changed |
|---|---|
| `AQP-SCORE` | `UEV_ScoreNotCritical` (the management lock), `P|A_DefineUnity`, and the UVV push at `02_SCORE.pact:5049` |
| `TS02-C3` | `AQP-SCR|A_MakeScoreCritical`, `P|A_DefineUnity` |
| `AQP-BOOT` | Steps 15–20, the Vesta emission vertical |

`--diff` also reports `AQP-FVT` (`REPL_Bootstrap*`) and five citizen minters
(`BLOODSHED-*`, `NOSFERATU`) as divergent. **Those are PRE-EXISTING drift, not this work**, and
whether they belong in this round is a separate decision — do not sweep them in silently.

---

## 2. What is NOT built yet

**NOTHING. Items 3 and 4 are both DONE as of 2026-11-21** — see §2b and §2c. What remains is the
round itself, plus `coin`, which the owner has deferred.

What is already there, and worth knowing before building either:

- The Unity DPTF is **already issued in the REPL** — `Stage_01/[6.2]_DPTF.repl` issues ticker
  `UNITY` at precision 24, writes `unity-id` into `DALOS|PropertiesTable`, and calls
  `C_SetFee … -1.0` (the VOLUMETRIC sentinel), `C_DonateFees`, `C_ToggleFee true`,
  `C_ToggleFeeLock true`. So the token, the id, the volumetric fee and the lock all exist as a
  FIXTURE. There is no runbook function doing the same thing for mainnet, which is the drift
  shape `_bootstepcoverage.py` exists to catch.
- The fee router is **one function**: `TFT::XI_CreditPrimaryFee` (`09_TFT.pact:1615`). It reads
  `DPTF::UR_FeeTarget` and already branches into `XI_CPF_StillFee` / `XI_CPF_CreditFee` /
  **`XI_CPF_BurnFee`**. A burn path exists; the new behaviour is one branch, not a rewrite of the
  transfer surface.
- `fee-target` is a STORED FIELD on `DPTF|PropertiesTable`, settable by `XI_SetFeeTarget`. The
  destination is data, not code — worth knowing before writing `if id == unity-id`.

### The shared `c:` account CANNOT be reused, and this is the one correction to the plan

The wrap account exists: `GOV|LIQUID|SC_STOA-NAME`, which is
`(create-principal (GOV|LIQUID|GUARD))` where `GOV|LIQUID|GUARD` is
`(create-capability-guard (LIQUID|NATIVE-AUTOMATIC))` — `12_LIQUID.pact:169-170`. It already backs
WSTOA and UrStoa.

**Its guard belongs to LIQUID.** Crediting it needs no capability, so wrap could use it. But
WITHDRAWING from it requires acquiring `LIQUID|NATIVE-AUTOMATIC`, which only LIQUID can do — and
the fee settlement happens in `TFT` at `09_`, three modules BEFORE LIQUID at `12_`. TFT cannot
acquire it, cannot call LIQUID, and cannot be reordered after it without dragging LIQUID's own
dependencies forward.

So the Unity backing needs a **UNITY-owned konto** — a `c:` principal over a UNITY capability —
with three entrypoints on the inter-module chain:

```
XE_WrapDeposit      LIQUID credits native Unity in            (12_ after UNITY — fine)
XE_UnwrapWithdraw   LIQUID takes it back out                  (12_ after UNITY — fine)
XE_SettleWrappedFee TFT moves the burned fee's backing to the UVV   (09_ after UNITY — fine)
```

and the peg `Unity DPTF supply == wrap konto balance` belongs in `URH_UnitySupplyAudit` beside
`unbacked` and `vault-shortfall`. That audit is what caught `unbacked: 505.72` when the test
written to find it had hidden the bug instead.

**The burn and the inject must be in ONE transaction.** Between them the peg is wrong, and an
audit run in that window reports a real-looking discrepancy against a system that is fine.

---

## 2c. The DPTF fee path — BUILT

One branch in `TFT::XI_CreditPrimaryFee`, which turns out to be the single choke point for
**every** route: `XI_ComplexCredit` (single transfer), the bulk credit block, and transmute all
reach it. Burn the wrapped fee with the burn path that was already there, then
`UNITY::XE_SettleWrappedFee` moves the matching native Unity from the backing to wherever a
NATIVE fee of the same size would go — vault on the home chain, escrow elsewhere. One rule.

Three modules now need a row on UNITY's ordinary IMC chain, each registered by its own
`P|A_DefineUnity` under a STOA-master signature: **TS02-C3** (link), **AQP-SCORE** (score push),
**TFT** (fee settle), **LIQUID** (wrap pair). The Stage 1 and Stage 2 executors each carry one
extra transaction for this.

### Three corrections this work forced, all mine

**`XE_WrapDeposit` had to exist after all.** The interface's first draft said there was no
deposit function, because crediting an account needs no capability — true in general, false for
this token. UNITY's `transfer` routes through `XI_UnitySpend` and applies the VOLUMETRIC FEE, so
the backing would have received `amount - fee` while the wrapper minted `amount`. **Every wrap
would have broken the peg by exactly the fee it charged.** Both halves are untaxed now: wrapping
is one holder swapping a representation of their own Unity, not value changing hands.

**The Unity DPTF must be 12 dp, matching native Unity.** `Stage_01/[6.2]_DPTF.repl` issues its
"UNITY" at 24 as the first of a 21-ticker element batch. A wrapper with MORE decimals than its
backing can hold a balance that cannot be redeemed.

**A minted Unity DPTF is unbacked, and the fee path correctly refuses it.** That same fixture
MINTS its UNITY and registered it as `unity-id`. Once the fee branch existed, every transfer and
transmute of it aborted — the settle debits a backing konto an unbacked token never funded.
**Thirteen suites went red and the code was right.** The registration is removed; `unity-id`
stays BAR there, which keeps the branch inert on a chain where Unity has not been issued. THE
RULE IT VIOLATED IS WORTH STATING: the Unity DPTF's supply must come only from
`LIQUID::C_WrapUnity`.

**TESTS: `REPL/modules/UNITY-WRAP.repl`, 20 assertions.** It issues the token to spec (12 dp,
volumetric, locked, registered) — that block IS the runbook — then asserts `supply == backing`
across a wrap, a TAXED transfer and an unwrap, with the vault and the fee tally moving by exactly
the fee. `<<UW-8b>>` records that the token's ISSUER is fee-exempt, which is why the taxed leg
has to come from somebody else.

---

## 2b. The wrap pair — BUILT

`C_WrapUnity` / `C_UnwrapUnity` in LIQUID, `StoaLiquidStakingV3` → **V4** (7 consumers), beside
`UNITY|WRAP-KONTO` and the two entrypoints above. The owner's read was right: it is the same
shape as `C_WrapStoa` / `C_UnwrapStoa`, with exactly **two forced substitutions**:

1. **The token** — `UR_WrappedStoaID` becomes `UR_UnityID`.
2. **The native mover** — `IGNIS::XB_MoveDalosFuel` is hardwired to `coin`: it binds
   `module{stoa-ns.fungible-v1} coin` and transfers THAT. Unity is a different fungible. LIQUID
   therefore moves it directly against `stoa-ns.UNITY`, which implements the same interface. **No
   IGNIS change, so no `IgnisCollectorV4` bump** rippling through every module that bills.

The wrap direction needs no entrypoint at all — it is an ordinary transfer out of the user's own
account, authorised by the user's own guard. Only the unwrap does, because the backing is guarded.

`URH_UnitySupplyAudit` gained `wrap-backing` — **one half of the peg, deliberately.** The DPTF
supply lives in Ouronet where UNITY cannot read it and should not try; a figure this module
invented for the other side would be a second opinion about a fact it has no access to. The
subtraction belongs to an Ouronet-side check or a test where both are visible.

**Two scratch suites broke and the cause is worth recording.** `_scratch_ts01a_n3_*` and
`_scratch_dptf_m6_*` hand-roll the Stage 1 load order instead of loading `deploy-stage01.repl`,
so they did not inherit UNITY's new position and Core died on
`Cannot find module: stoa-ns.UnityWrapV1`. Same hand-rolled-copy-drifted shape as
`[6.2.9]`'s Step 7 block. Both now load it at the canonical position.

**The bulk paths need the same treatment** — `XI_BulkSpend` computes per-leg fees through
`UC_UnityBulkFees`, so it is one summed burn and one summed settle, not N of each.

---

## 3. The interface cascade — MEASURED, not estimated

Three interfaces bumped. `--diff` cannot see this: a bump rewrites `module{FooV2}` to
`module{FooV3}` in consumers without adding or removing a function, so they read as identical and
must still ship.

| bumped | consumers rewritten by `_ifacebump.py` |
|---|---|
| `TalosStageTwo_ClientThreeV9` → **V10** | 58 files (2 `.pact`, 56 `.repl`) |
| `AcquisitionScoresV8` → **V9** | 47 files |
| `AcquisitionPoolBootV2` → **V3** | 0 |
| `StoaLiquidStakingV3` → **V4** | 7 |
| `TalosStageOne_ClientTwoV5` → **V6** | 31 |

**Modules that must redeploy because they NAME a bumped interface** (`.pact` only):

```
1_SOVEREIGN/STAGE_02/2_Core/03_AQP/  02_SCORE  03_AQP  04_RPS  04b_RPSC
                                     05_FVT    06_VCT  07_MTX-AQP  08_DSA
1_SOVEREIGN/STAGE_02/3_Talos/        04_TS02-C3
2_CITIZEN/5_VaultsMinter/            04_AQP-BOOT
2_CITIZEN/Stage_Z/                   03_DSP+
2_CITIZEN/Stage_Z/AppReads/OuronetUI/ 14_O-UI-FOURTEEN
```

**Twelve modules for three shape changes.** That ratio is the whole point of step 2 in the
procedure: shipping only the three that changed shape would leave most of the AQP family unable to
bind to the rest.

### Step 2a — the transitive cascade is EMPTY here, and that was checked

The V14 round broke because an interface that merely NAMES a schema object type of a bumped
interface has its own member signatures changed, and no grep for the changed module finds it.
Checked for this round:

```
grep -rn 'object{AcquisitionScoresV[0-9]*\.\|object{TalosStageTwo_ClientThreeV[0-9]*\.\|object{AcquisitionPoolBootV[0-9]*\.' --include=*.pact
  -> no matches
```

No interface names a schema belonging to any of the three. The cascade stops at first order. **Re-run
that grep if any further interface is bumped** — the absence is a property of these three, not a
property of the tree.

### One module in the cascade is in NO deploy chain

`14_O-UI-FOURTEEN.pact` is an AppRead. AppReads load from `REPL/modules/APPREADS-OuronetUI.repl`,
which the planner does not glob, so no generated batch carries it. It is live on chain as
`OUiFourteenV1` and was redeployed by hand before. It must be sent by hand again, or the bump
leaves it bound to `AcquisitionScoresV8` and it stops answering.

---

## 4. Ordering constraints the round must respect

1. **UNITY before Core.** `TFT` (`09_`) will name it. Already applied in `deploy-stage01.repl`.
2. **UNITY's interfaces before UNITY.** It `implements` both.
3. **`P|A_DefineUnity` ×2 after both sides exist**, and signed by a **STOA master** — UNITY gates
   `P|A_AddIMP` on `GOV|STOA_MASTERS`, which Ouronet does not hold. This is why it is a separate
   transaction from `P|A_Define` rather than folded into it. The Stage-2 executor does this at
   `[4.0]_Sovereign-Executor.repl` TX-01u.
4. **AQP-SCORE needs its OWN IMC row**, not just the Talos one. `P|UEV_IMC` is depth-invariant, so
   the Talos guard covers an ordinary stake — but a `defpact` step arrives with an EMPTY capability
   scope and inherits nothing, and MTX-AQP's inject defpact reaches `XE_RefreshUserScoreDeb` and so
   the same choke point.
5. **Boost-class links BEFORE `A_MakeScoreCritical`.** `C_CreateScoreBoostClassLink` refuses a
   critical score (`UEV_ScoreNotCritical`) and refuses one with stakers. Order: link, make
   critical, then stake. The only way back is `A_UVV|EjectScore` under the STOA key.
6. **`A_SealImp` is for the CRITICAL chain only** and is irreversible. It can be sent whenever the
   mint's wiring is confirmed; it does NOT freeze the score pusher or the link orchestrator, which
   ride the ordinary chain. That separation exists so this step has no ordering trap.

---

## 5. Explicitly NOT in this round

- **`coin`** — no change yet (owner, 2026-11-21). `coin.coinbase` still mints STOA and does not
  call `XE_Mint`, so no Unity is emitted on chain. The round stands up the machinery; it does not
  start the emission.
- The pre-existing `BLOODSHED-*` / `NOSFERATU` / `AQP-FVT` drift listed in §1.
