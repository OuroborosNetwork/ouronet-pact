# PureV32 — the Unity wrap previews, and the DSA fee floor

**Generated** by `python3 REPL/tools/_purev32.py --write`. Do not hand-edit the
`NN_deploy.pact` files; regenerate. `--check` diffs them against the sources.

Three transactions, **all `ouronet-ns`, all chain 0**. Unlike V31 there is no namespace seam
and no file `00`.

| file | bytes | contents |
|---|---|---|
| `01` | 281,527 | `StoaLiquidStakingV5` + `LIQUID` `OUROBOROS` `TS01-A` `TS01-C2` `TS01-C3` |
| `02` | 255,350 | `InfoOneV6` + `INFO-ONE` |
| `03` | 137,857 | `AQP-DSA` `DEMIPAD` |

Send `01` → `02` → `03`. `01` carries `StoaLiquidStakingV5`, which `02`'s INFO-ONE implements
against, so that order is a dependency and not a preference.

Signed by the **Ouronet admin** — every module here is `ouronet-ns`. (V31's file `00` needed a
STOA MASTER; nothing in this round does.)

---

## What it fixes

### 1. The only priced-but-unquotable entrypoints the registry has ever carried

PureV31 shipped `LQD|C_WrapUnity` and `LQD|C_UnwrapUnity` with **no `INFO_` reader**. They are
callable and they are priced; what is missing is the quote. OuronetUI skips both when
generating execution specs, so a user signs without seeing a cost.

**Why it could not ride V31.** An `INFO_` reader for a wrap is `OI|UDC_DynamicIgnisCost` over
`LIQUID::URCi_<op>` — and `URCi_WrapUnity` / `URCi_UnwrapUnity` did not exist either. The fix
is two layers deep:

- `LIQUID` gains both `URCi_` readers → **`StoaLiquidStakingV4` → `V5`**, seven consumers
- `INFO-ONE` gains `INFO_LIQUID|WrapUnity` / `INFO_LIQUID|UnwrapUnity` → **`InfoOneV5` → `V6`**,
  which **nothing else names**, so it cascades no further

`modules/UNITY-WRAP.repl` `<<UW-4b/4c/14b/14c>>` assert each preview's quote equals the IGNIS
the op *actually charged*, and that it is **non-zero** — a quote of 0 matches a charge of 0, so
without that second half an unwired preview passes a cost test.

**Two things the previews deliberately do not price**, both stated in their `@doc` so the next
reader does not "fix" them: the native deposit/release (`XE_WrapDeposit` /
`XE_UnwrapWithdraw`) costs no IGNIS — exactly as `URCi_WrapStoa` omits the STOA fuel intake —
and the token's **volumetric fee is paid in Unity, not IGNIS**, so folding it into the quote
would mix two currencies in one figure.

### 2. The DSA operator fee floor: 10 per-mille (1%) → 1 (0.1%)

Owner ruling, 2026-11-22. The **ceiling** protects a delegator — nobody may be charged more
than half. The **floor protected nobody**: an operator willing to run nodes for a tenth of a
percent is competing on price, which is what a delegated-staking market wants, and 10 simply
forbade the most competitive offers.

**Zero stays refused.** The agency row's own default *is* `DSA_FEE_MIN`, so a floor of 0 would
make "never configured" and "deliberately free" the same value.

`REPL/Kursan/dsa-agency-tests.repl` probed the floor with **5**, which is now a *legal* fee. It
passes `0` — the only integer below the new floor — and `<<DSA-VAULT-02b>>` was added to prove
a fee of `1` **clears** the range check and fails on the next thing. Without that, lowering the
constant could not be distinguished from lowering it to something still unusable.

---

## `--diff` sees two of the eight, and both omissions are the documented trap

```
repo vs chain:   LIQUID, INFO-ONE          (+ pre-existing BLOODSHED-*/NOSFERATU drift)
this round:      8 modules
```

- **`AQP-DSA` changes no shape at all.** `DSA_FEE_MIN` is a `defconst`: no signature moves, no
  interface is named. Planned without an explicit `extra` entry the round reported *"modules
  needing redeploy: 7"* and silently omitted the module the round's second half is **about**.
  The fee floor would still read 10 on chain, Step 14 at 5 per-mille would still abort, and
  every check in the repo would have been green.
- **Five modules are cascade-only** — `TS01-A`, `TS01-C2`, `TS01-C3`, `OUROBOROS`, `DEMIPAD`
  rewrite `module{StoaLiquidStakingV4}` → `V5` without gaining or losing a function.

`_purev32.py` therefore declares the expected module set and diffs it against what was emitted,
**in both directions**: a missing module is the failure above, an unexpected one means the
cascade grew and nobody re-read it.

**The cascade also reaches `.repl` files.** Bumping only `.pact` broke the build on
`Stage_01/[4.0]_Sovereign-Executor.repl`, which binds `StoaLiquidStakingV4` in a modref. Three
REPL files carried it.

---

## Ordering constraint outside this round

**AQP-BOOT Step 14 must be sent AFTER V32.** An agency opened at the intended **5** per-mille
(0.5%) is refused by the live floor of 10 — in the capability, before the body. Step 13 and 13a
are already landed and are unaffected.

---

## After the round lands

1. **`python3 REPL/tools/_liveinterfaces.py --probe`**, then delete the two `PREVIEW_EXEMPT`
   entries in `_registry.py`. They are not removable before the send: that registry is
   generated **from the chain**, so until `INFO_LIQUID|WrapUnity` is live the check correctly
   reports both entrypoints as unpreviewable. `stale_ex` fails the gate the moment they pair,
   so the deletion cannot be forgotten.
2. **Pin `StoaLiquidStakingV5` and `InfoOneV6`** in `LIVE_INTERFACES`, the same way
   `TalosStageOne_ClientTwoV6` was pinned for this round — otherwise the next round that ships
   `12_LIQUID.pact` or `02_INFO-ONE+.pact` re-emits them and that transaction aborts.
3. Run the post-deploy scripts, then `_registrylive.py --record`.
4. **Republish `@ouronet/talos-registry`** — this round adds two previews, so the surface moves
   again and the two entrypoints stop being the exception its `build.test.ts` now asserts by
   name.
