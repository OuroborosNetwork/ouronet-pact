;; Repos: `_onchain/Ouronet` (Pact — mostly READ reference, new readers only if a genuine gap
;; surfaces) · `daimons/OuronetUI` (all the build work: `src/lib/ats/`, `src/routes/logged-in/
;; ats-pairs/`, `src/constants/atsOwnerSpecs.tsx` + `atsPairSpecs.tsx`, nav wiring).

# HANDOFF — ATS-Pairs (Autostake) UI integration, Client + Manager

**Opened 2026-11-24.** Owner directive: build the full ATS-Pairs feature on OuronetUI — a
Client view (global catalogue of every autostake pair, depositor actions) and a Manager view
(pool-owner console: royalties, reward tokens, recovery-channel config, Issue new pools) — plus
fold in VST (vesting/hibernation) wherever an ATS pair's reward-bearing token has a vested or
hibernating counterpart. Owner gave free rein on sequencing: "stop when you need to ask me stuff,"
otherwise build and surface progress when there's something on screen to look at.

**This file is the one place the whole plan lives.** Treat it as living — update the task-state
table as phases land, the way `HANDOFF-aqp-collectable-staking-ui.md` did (it ends with a DONE
banner and a superseded-sections note; do the same here when this closes).

---

## 0. The two things this is NOT

1. **Not an admin feature.** "Manager" = the account that owns a given ATS pair
   (`ATS|Pairs.owner-konto`), reached through the *ordinary* client Talos path
   (`TS01-C2`), gated by `UEV_ExecutorIsOwnerKonto` — exactly like AQP's `VaultsMgmt.tsx` /
   SWP's owner tabs in `swp-pairs-proto.tsx`. It is **not** `src/routes/admin/*`
   (that's the AncientHub ops console — deploy pipeline, security, Pythia keys — unrelated).
   The two genuinely admin-keyset-only ATS ops (`AA_RemoveSecondary`, `A_KickStart`, via
   `TS01-A`) are explicitly **OUT OF SCOPE** for this feature.
2. **Not AOZ-filtered.** The Client catalogue is every pair that exists
   (`ATS::UR_P-KEYS`, raw table scan, dirty-read only), not AOZ's curated "primal asset"
   registry — those are a different, narrower concept AOZ uses for its own purposes.

---

## 1. Domain model (condensed — see §7 for where the full detail lives)

An **ATS pair** = single-sided staking. Deposit a reward token (**RT**, a DPTF) → mint a
reward-bearing token (**RBT**) priced by a floating index `= resident-sum / rbt-supply`. Up to
7 RTs per pair (slot 0 = primal, immutable, never removable). Two RBT kinds: **cold-RBT**
(plain DPTF, set at issuance, immutable) and optional **hot-RBT** (DPOF/NFT, added later via
`C_AddHotRBT`, lets a staker exit through a tradeable nonce instead of a timer).

Tables: `ATS|Pairs` (one row per pair — owner, toggles, recovery-channel configs, reward-token
list) and `ATS|Ledger` (one row per `pair+account` — P0 list for "unlimited" mode, or P1–P7
fixed unbonding slots for finite-position mode).

Depositor verbs: **Coil** (deposit) / **Curl** (chained through 2 pairs) / **Constrict**
(Coil into a hibernating pair) / **Brumate** (Curl into a hibernating pair) / **Fuel**
(permissionless index-raising donation) → exit via **Cold Recovery → Cull** (timer, 7 slots +
unlimited queue), **Hot Recovery → Redeem/Reverse** (NFT, decaying fee / full-value undo), or
**Direct Recovery** (instant, flat fee).

Owner verbs: `C_Issue` (create, genuinely permissionless — just needs two DPTFs you own),
`C_KickStart` (set genesis index), `C_Control`/`C_UpdateRoyalty`/`C_UpdateSyphon`,
`C_Set*RecoveryFees/Duration`, `C_Switch*Recovery`, `C_AddHotRBT`, `C_AddSecondary` /
`CC_RemoveSecondary` (heavy — whole-pool scan), `C_WithdrawRoyalties`, branding.

**VST seam** (two different couplings, not symmetric with ATS's hot-RBT mechanism):
- `ATS|C_VestedCoil`/`VestedCurl` = Talos runs `ATSU::C_Coil`/`C_Curl` then `VST::C_Vest` as
  two independent calls. **Precondition neither function name implies**: the pair's cold-RBT
  must already have a `V|` vesting link (`DPTF::UR_Vesting(c-rbt) != "|"`) — nothing
  auto-creates it, and only the DPTF's own owner (`DPTF::CAP_Owner`) can create one, via the
  *already-existing, unrelated-to-ATS* `VST|C_CreateVestingLink`.
- `ATS|C_Constrict`/`C_Brumate` = `VST::C_Constrict`/`C_Brumate` reimplements coiling inline
  (writes straight into `ATS::XE_UpdateRUR`) then calls its own sibling `C_Hibernate`
  in-module. Same missing-link precondition, this time for `VST|C_CreateHibernatingLink`.
- **Neither module stores a pointer from the resulting V\|/H\| nonce back to the ATS pair it
  came from.** Once minted it's a plain VST position. Accepted by owner (§6, Q1).

**Confirmed, no new Pact reader needed for the vesting pre-flight check**: `DPTF::UR_Vesting`
/ `UR_Hibernation` / `UR_Sleeping` / `UR_Frozen` / `UR_Reservation` / `UR_Blessing` already
exist on the live interface (`DemiourgosPactTrueFungibleV4`, `05_DPTF.pact:133-137,335`), each
returning the linked special-token id or the `"|"` BAR sentinel when absent. "Does this pair's
cold-RBT already have a vesting counterpart" is just `(!= (DPTF.UR_Vesting c-rbt) "|")` — this
is exactly the check backing the "offer Vested Coil" decision the owner described in §6 Q2. No
chain change required for that specific question.

---

## 2. What already exists on OuronetUI — do not rebuild, do not collide with it

| Already built | Where | Note |
|---|---|---|
| Per-token action flows (Coil/Curl/Constrict/Brumate/DirectRecovery/ColdRecovery/HotRecovery/Cull/Redeem/Reverse) | `src/constants/tokenOpSpecs.tsx`, `ortoOpSpecs.tsx` | Dashboard-button `OpSpec`s, consumed by `RegistryOpCFMModal`. **Keep these** — they're the per-asset quick actions; this project adds the pool-centric screen, a different surface. |
| Tooltip pool-resolver | `src/hooks/useAtsTargets.ts` | Answers "which pool does Coil/Curl/Constrict/Brumate act through for token Y," used by `AssetItem.tsx`/`trueFungibles.tsx` to fill preview-tooltip params. Not a feature; don't confuse with the new catalogue/hook layer. |
| Nav stub | `src/components/core/nav-data.ts` — TWO places: `navMain` submenu (lines ~493-507) AND the parallel `navAssets` grid (lines ~637-644) | Both `disabled: true` today, pointing at `/app/autostake-pairs` → `ComingSoon`. **Must flip together** — a prior regression (`changelog.ts:6330`) shipped one flipped and one not. |
| `TIER2_META["/app/autostake-pairs"]` | `src/components/core/nav-model.ts:71` | Already present (`{short:"ATS", icon:IconRocket}`); no change needed unless label/icon should differ. |
| Generated specs already know ATS | `functionInventory.generated.ts` (7 `category:"ATS"` entries), `pactSignatures.generated.ts` (~20 `TS01-C2.ATS\|C_*` + 3 `ATS.HOT-RBT\|C_*` + 41 `INFO-ONE.INFO_ATS\|*`), `executionSpecs.generated.ts` (41 keys) | These regenerate from the backend registry/source scan automatically — no manual edit needed; just don't fight them. |

**INFO_ coverage confirmed complete** for both ATS (42/42) and VST (27/27 + the 4 Talos
composites) — every priced op already has a working cost-preview reader. This is a model case;
no gap to fill here.

---

## 3. Architecture — clone AQP's layering, not SWP's

Evidence for this choice (full detail in the research transcripts, condensed here): AQP
centralizes every chain string + decoder in `chain.ts`/`poolChain.ts` with a parallel
`usePoolReads.ts` hook file (`Read<T> = {data,loading,error}`, tiered `usePersistentRead`,
mock-mode switch). SWP never built that layer — its logic lives inline in a 7,000-line route
component, which its own `managerPool.ts` header names as a real bug source. The one SWP
pattern worth cloning wholesale is the **ZBOM-style IGNIS preview panel** (`SwapZBOM`).
Navigation in both is actually the same shared breadcrumb system (`CoreZoneHeader`/
`CoreZoneBox`, `useRegisterTierRow`, URL-is-the-state) — use that, not the orphaned
`components/pools/` card-list set (half of it is dead code, never mounted by any route).

```
src/lib/ats/
  chain.ts          — code.catalogue(), code.pairDetail(id,account), code.myPositions(account),
                       code.canCoil/Curl/Constrict/Brumate(token); reuse readUnwrap.ts's
                       envelope<T>/unwrap/still/pending/latch as-is (don't reinvent)
  vstLinks.ts       — thin helper: hasVestingLink(cRbt) / hasHibernatingLink(cRbt) via
                       DPTF.UR_Vesting / UR_Hibernation, for the Coil-vs-VestedCoil /
                       Constrict-vs-Brumate button decision (§1 — no new Pact reader)
  usePairReads.ts   — useAtsCatalogue, useMyAtsPositions, useAtsPairDetail, useOwnedAtsPairs,
                       useAtsEliteDuration (cross-reads DALOS elite tier for Cold Recovery
                       wait-time display), mock-mode switch mirroring aqpDevMode
  fixtures.ts       — MUST cover: index=-1.0 (never kickstarted), index=0.0 (singularity —
                       dead pool, must never divide), position-full (ColdRecovery refused),
                       cull-nothing-ripe, a pair with no hot-RBT, a pair with hibernate=true

src/routes/logged-in/ats-pairs/
  index.tsx         — tiered descent (useRegisterTierRow, URL IS the state — no useState for
                       nav position, learned from AQP's own documented remount-key bug)
  client/
    Catalogue.tsx    — every pair (ATS::UR_P-KEYS), search/paginate like PoolsPagination's
                       dumb-controlled-component shape
    PairDetail.tsx   — tabs: Overview / Reward Tokens / Recovery Channels / My Position
    Actions.tsx      — Coil/Curl/Constrict/Brumate/Recovery/Cull/Redeem/Reverse, gated by
                       pair.hibernate + vstLinks checks
    MyPositions.tsx  — across all pairs (URH_HeldAutostakePairs + per-pair UR_P0..P-Seven)
  manager/
    OwnedPools.tsx   — URH_OwnedAutostakePairs(account) + prominent "Create New Pool" CTA
    CreatePool.tsx   — ATS|C_Issue, batch-capable (parallel arrays — keep indices aligned)
    PairConsole.tsx  — tier-6 section rail mirroring VaultsMgmt.tsx: Royalties (balance +
                       Withdraw) / Reward Tokens (Add/Remove-heavy, IrreversibleGate-style
                       confirm) / Setup (Control, gated as a group behind can-upgrade) /
                       Recovery×3 (Cold/Hot/Direct — fees, durations, Elite toggle, AddHotRBT)
                       / Vesting&Hibernation Links (create V|/H| link on the cold-RBT, gated
                       on DPTF::CAP_Owner of that token — NOT necessarily the same account as
                       the pair owner, verify ownership separately) / Branding / Parameter Lock
  shared/
    nav.ts, infomatic.ts (TIER2_MANAGER map kept distinct from TIER2 — AQP's own collision
      lesson: client/manager views reused an id with different meanings once)

src/constants/
  atsOwnerSpecs.tsx  — OpSpecs for every owner-side C_* (mirrors poolOwnerSpecs.tsx)
  atsPairSpecs.tsx   — OpSpecs for Issue/KickStart/Fuel/Coil/Curl/Constrict/Brumate/
                       VestedCoil/VestedCurl/Recovery/Cull/Redeem/Reverse (pool-centric;
                       distinct from the existing per-token tokenOpSpecs.tsx — do not merge)

src/components/ats/   — build ONLY what a route actually imports (SWP's orphaned-components
                        lesson). CORRECTION 2026-11-25: no bespoke "AtsPairsZBOM" was needed —
                        `RegistryOpCFMModal` (the same engine AQP's and SWP's OWN manager
                        pages route every priced op through) already renders its own IGNIS/
                        STOA cost-preview zones internally, reading the spec's `INFO_...`
                        entrypoint on its own. `SwapZBOM`'s bespoke panel is SWP's own Direct
                        Pool Swap screen's choice, not the house default — Phase 4 confirmed
                        this by wiring 8 depositor actions through plain `<RegistryOpCFMModal
                        spec={...} subject={...} supplied={...} />` calls, zero new preview
                        component, exactly `AnchorsMgmt.tsx`'s own pattern.
```

All submission still goes through the existing `RegistryOpCFMModal` + `useCFMStrategy()` +
`Pact.builder` pipeline, unchanged. **No new transport code anywhere.**

---

## 4. Phased task list (owner: proceed in whatever order makes sense, just track it here)

| # | Phase | Needs Pact changes? | Status |
|---|---|---|---|
| 1 | `src/lib/ats/` chain+hook+fixtures layer | No — every read needed exists today (§1, §2) | **DONE 2026-11-24** |
| 2 | Nav enable + route scaffold + Catalogue (read-only, real data) | No | **DONE 2026-11-24 — live at `/app/autostake-pairs`** |
| 3 | Pair Detail (read-only: specs, index, reward tokens, recovery config, my unbonding slots) | No | **DONE 2026-11-24** |
| 4 | Client depositor actions: ALL TEN — Coil/Constrict/Fuel/Curl/Brumate/VestedCoil/VestedCurl/Cold-Hot-Direct Recovery/Cull/Redeem/Reverse | No | **DONE 2026-11-25 — all ten.** |
| 5 | Manager: Owned Pools + Create Pool (`C_Issue`) | No | **DONE 2026-11-25** — both real. |
| 6 | Manager: per-pool console — all 25 owner ops, including `C_SetColdRecoveryFees` | No | **DONE 2026-11-25 — all 25.** |
| 7 | VST polish: VestedCoil/VestedCurl gated on link existence | No (confirmed, §1) | **DONE 2026-11-25** — folded into Phase 4. |

Nothing above currently requires a Pact deploy. If a genuine reader gap surfaces during
implementation (not expected, but flag here if it does), it goes through the normal discipline
(StoicSyntax, interface cascade, `_gate.py`) before anything on the frontend depends on it.

**What Phase 1-3 actually shipped (2026-11-24, OuronetUI, uncommitted — see status note below):**
- `src/lib/ats/{types,chain,source,fixtures,usePairReads}.ts` — the full read layer, cloned from
  AQP's shape per §3. Reuses `@/lib/aqp/chain`'s `envelope`/`num`/`numStr`/`rawDecimal` and
  `@/lib/aqp/readUnwrap`'s `unwrap`/`still`/`pending`/`latch` directly rather than copying them.
- `atsMockupMode`/`atsMockEmpty` registered in `src/lib/mainnetOverrides.ts` (locked off on
  mainnet) and `src/redux/slices/walletsSlice.ts`'s `uiSettings`, mirroring `aqpMockupMode`.
- `src/routes/logged-in/ats-pairs/index.tsx` — T3 (single "Autostake Pairs" area + Client/Manager
  `SwitchZone`) + T4 (view row) registered via `useRegisterTierRow`, same Ariadne pattern as AQP.
- `src/routes/logged-in/ats-pairs/client/{Catalogue,PairDetail,MyPositions}.tsx` — real, live
  (or fixture, under mock mode): the global pair catalogue, a read-only pair-detail descent
  encoding every §5 gotcha (index singularity/never-kickstarted, position-full, hot-RBT absence,
  can-upgrade dependency), and a held-pairs list.
- `src/routes/logged-in/ats-pairs/manager/OwnedPools.tsx` — real owned-pairs list; entering one
  shows an explicit "not wired yet" message rather than a silent empty box. Create Pool is the
  same explicit stub, in `index.tsx`.
- Route wired in `src/routes/index.tsx` (`/app/autostake-pairs[/:side[/:view[/:pairId]]]`,
  replacing the `ComingSoon` stub), nav flipped live in BOTH `nav-data.ts` locations (§2 table),
  `ariadne-coverage.test.ts`'s `REGISTERED` list updated for the new tier-registration site.
- Verified: `tsc --noEmit` clean, `eslint` clean on all touched files, full `vitest run` —
  **283 test files / 4515 tests passing** (including `nav-disabled-consistency`, `nav-model`,
  `deep-linking`, `tooltip-canon`, and `ariadne-coverage`, each of which would have failed on a
  real wiring mistake here), and `vite build` succeeds.
- **Deliberately NOT yet split into `client/`+`manager/` sub-components beyond what's listed
  above** — `MyPositions.tsx`/`PairDetail.tsx` cover Client; Manager has only `OwnedPools.tsx` so
  far. The architecture in §3 is the target shape; this pass built the slice of it needed for a
  real, honest first screen rather than empty scaffolding for everything at once.

**What Phase 4 actually shipped (2026-11-25, OuronetUI, uncommitted):**
- `src/constants/atsPairSpecs.tsx` — exactly ONE new spec, `ATS_FUEL` (`TS01-C2.ATS|C_Fuel`
  never had a per-token dashboard button anywhere, so it's the only depositor op with no
  existing `OpSpec` to reuse). Its `ats` field is `kind: "supplied"`, not `"select"` — a first
  draft used `"select"` to mirror `TF_COIL`'s shape and `spec-fields-are-fillable.test.ts`
  correctly caught it: that test requires the UNION of a spec's importers to supply
  `options[param]` for any `select`/`selectPair` field, and since Fuel has exactly one importer
  (`PairDetail.tsx`) which always already knows the pair, there was never a page that could
  satisfy a `select`. Fixed, and now `src/__tests__/ats-pair-specs.test.ts` pins it against the
  live registry (patron/executor/ats/reward-token/amount, confirmed via `pactSignatures
  .generated.ts`).
- **The other 7 depositor actions (Coil, Constrict, Curl, Brumate, Cold/Hot/Direct Recovery,
  Cull) reuse `tokenOpSpecs.tsx`'s existing `TF_COIL`/`TF_CONSTRICT`/`TF_CURL`/`TF_BRUMATE`/
  `TF_COLD_RECOVERY`/`TF_HOT_RECOVERY`/`TF_RECOVER`/`TF_CULL` verbatim** — zero duplication.
  This works because `RegistryOpCFMModal`'s resolver rule is "a page-supplied value wins,
  whatever the field's declared kind": `PairDetail.tsx` passes `supplied={{ats: pairId, ...}}`
  (and for Curl/Brumate, `{ats1, ats2, rt}` — both halves of a `selectPair`, since "half a pair
  is not a supplied field") even though these specs declare those fields `kind: "select"` /
  `"selectPair"` for their OTHER caller (`AssetItem.tsx`'s per-token dashboard buttons). Same
  mechanism that caller already uses (`supplied: { ats: ATS_AURYNDEX }`), just with the pair id
  coming from the page's own route param instead of a hardcoded constant.
- Curl/Brumate's `ats2` candidate list is derived CLIENT-SIDE from the already-fetched
  catalogue (`useAtsCatalogue()` — cached, a second call costs nothing extra) filtered to pairs
  whose `rewardTokenIds` include this pair's `coldRbt` and whose `hibernate` flag matches
  (`false` for Curl targets, `true` for Brumate targets) — no new chain read needed.
- `PairDetail.tsx` grew: a "Deposit" section (Coil/Constrict gated on `detail.hibernate`, plus
  Fuel, gated on the pair's index being live — neither singularity nor never-kickstarted), a
  "Chain Into Another Pair" section (Curl/Brumate, hidden entirely when the pair is
  hibernating), and action buttons inside "Recovery Channels" (Cold/Hot/Direct, each disabled
  with a stated reason when its channel is off or, for Cold, when all positions are full) and
  "My Position" (Cull, with an explicit note that a no-ripe-slots result is a real non-error
  outcome, not a failure — gotcha #5).
- **Deliberately NOT wired this pass**: `Redeem`/`Reverse` (act on a HELD Hot-RBT NONCE — needs
  its own "my hot-RBT holdings" list, a different surface than a pair's own detail screen) and
  `VestedCoil`/`VestedCurl` (need the vesting-schedule fields — target-account/offset/duration/
  milestones — which is a materially bigger form; `detail.coldRbtHasVestingLink` is already
  read and displayed, so the gate is ready whenever that form gets built).
- Verified: `tsc --noEmit` clean, `eslint` clean, the new `ats-pair-specs.test.ts` (3 tests) plus
  `token-op-specs.test.ts` and `spec-fields-are-fillable.test.ts` all pass, full `vitest run` —
  **4518/4521 tests passing**; the 3 failures (`dsa-specs.test.ts` ×2, `module-members-exist
  .test.ts` ×1) are UNRELATED — `Deploy/OURONET-REGISTRY.json` in the Pact repo was regenerated
  by something else during this session (458-line diff, confirmed via `git diff`/mtime, settled
  and stable since, not caused by anything touched here) and now disagrees with AQP-DSA's and
  AQP-POOL's own specs — a different subsystem entirely. Flagged for the owner; not fixed here,
  out of this task's scope.

**What Phase 5-6 actually shipped (2026-11-25, OuronetUI, uncommitted):**
- `src/constants/atsOwnerSpecs.tsx` — TEN new specs, all genuinely new (owner config never had
  any prior UI): `ATS_WITHDRAW_ROYALTIES`, `ATS_UPDATE_ROYALTY`, `ATS_UPDATE_SYPHON`,
  `ATS_SET_DIRECT_RECOVERY_FEE`, `ATS_SWITCH_COLD/HOT/DIRECT_RECOVERY` (×3, `kind:"autoBool"` —
  the same "toggle is the inverse of `currentBool`, the user types nothing" shape SWP's own
  `TOGGLE_FEE_LOCK` uses), `ATS_ADD_SECONDARY`, `ATS_REMOVE_SECONDARY` (`CC_` heavy),
  `ATS_CONTROL` (all three booleans — `can-change-owner`/`syphoning`/`hibernate` — submitted as
  one triple, matching the contract's own single-call shape rather than three separate buttons
  pretending independence), and `ATS_ISSUE` (`C_Issue`, single-pool: every array param wrapped
  to length 1). `executor` is `kind:"self"` throughout, NOT the `kind:"executor"`/`"pool"`
  owner-lookup mechanism `poolOwnerSpecs.tsx` uses for SWP/AQP-POOL — deliberately, to avoid
  depending on a lookup that may be hardcoded to those two modules; the owner console only ever
  lists pairs the connected account already owns (`URH_OwnedAutostakePairs`), so `self` IS the
  owner by construction, and the chain's own `UEV_ExecutorIsOwnerKonto` is the real guard either
  way. `src/__tests__/ats-owner-specs.test.ts` (34 tests) pins every one against the live
  registry, same pattern as `ats-pair-specs.test.ts`.
- `src/routes/logged-in/ats-pairs/manager/PoolConsole.tsx` — the real per-pool owner console:
  Royalties (per-RT balance + Withdraw, disabled when all-zero, matching the on-chain refusal),
  Setup (three-checkbox Control form pre-filled from live state, Update Royalty, Update Syphon),
  Reward Tokens (Add via a small text+checkbox form; Remove via a type-the-token-id-to-confirm
  gate — a cheap inline version of AQP's `IrreversibleGate` pattern, not a full clone of that
  component, since this pass needed only the one property it has: forcing the owner to name the
  thing they're about to affect rather than just click "confirm"), Recovery Channels (three
  on/off toggles + the Direct fee setter, with Hot Recovery's toggle disabled and reasoned when
  no hot-RBT exists yet).
- `src/routes/logged-in/ats-pairs/manager/CreatePool.tsx` — a real single-pool Issue form with
  client-side hints mirroring the real `UEV_*` guards (reward-token ≠ reward-bearing-token,
  neither may carry a reserved prefix, decimals 2–24) — hints only; the chain's own `enforce` is
  the actual protection.
- `OwnedPools.tsx` now mounts `PoolConsole` on entry instead of the Phase 1-3 stub; `index.tsx`
  mounts `CreatePool` on the Manager "Create" view instead of its stub.
- Verified: `tsc --noEmit` clean, `eslint` clean, `ats-owner-specs.test.ts` (34 tests) +
  `spec-fields-are-fillable.test.ts` + `ariadne-coverage.test.ts` all pass, full `vitest run` —
  **4551/4554 passing**; the same 3 pre-existing, unrelated failures as Phase 4 (AQP-DSA/
  AQP-POOL registry drift — confirmed still isolated to those files, not ATS/VST), plus a
  `vite build` success. **Note:** another process/agent was actively editing this same
  OuronetUI repo concurrently during this session (`nav-data.ts` gained an unrelated Unity/
  Cross-Chain nav reorg, `routes/index.tsx` changed around it) — confirmed none of it touched
  the ATS-Pairs entries or routes this work added; re-verified after the fact.

**What the final round shipped (2026-11-25, OuronetUI, uncommitted):**
- **Client — the last two depositor ops**: `ATS_VESTED_COIL`/`ATS_VESTED_CURL` (new specs,
  `atsPairSpecs.tsx`) wired into `PairDetail.tsx`'s Deposit / Chain-Into-Another-Pair sections,
  gated correctly — `VestedCoil` on THIS pair's `coldRbtHasVestingLink`, `VestedCurl` on the
  TARGET pair's (`VestedCurlAction` sub-component, its own `useAtsPairDetail` call, since that
  is a different fact from `ats1`'s). `Redeem`/`Reverse` reuse `ortoOpSpecs.tsx`'s pre-existing
  `OF_REDEEM`/`OF_REVERSE` (never duplicated) behind a new "My Hot-RBT Nonces" section —
  `useAccountNonces`/`useHibernatedDisplay` (new hooks in `usePairReads.ts`, built on
  `code.accountNonces`/`code.hibernatedDisplay` + `fromChain.hibernatedDisplay`, already present
  in `chain.ts` since Phase 1) feed a `HotRbtNonceRow` per-nonce component showing the exact
  decaying fee preview before the user picks a channel.
- **Manager — 14 more owner ops**: `ATS_TOGGLE_PARAMETER_LOCK`/`ATS_TOGGLE_UPGRADE`/
  `ATS_TOGGLE_ELITE` (autoBool, same shape as the Phase 6 recovery-channel switches),
  `ATS_ROTATE_OWNERSHIP`, `ATS_ADD_HOT_RBT`, `ATS_UPDATE_PENDING_BRANDING`/`ATS_UPGRADE_BRANDING`,
  `ATS_SET_HIBERNATION_FEES`, `ATS_SET_HOT_RECOVERY_FEE`, `ATS_SET_COLD_RECOVERY_DURATION`,
  `ATS_CONTROL_COLD_RECOVERY_FEES`, `ATS_CONTROL_HOT_RECOVERY_FEE`, `ATS_SYPHON`, `ATS_KICKSTART`
  — 24 owner specs total now in `atsOwnerSpecs.tsx`, all verified against the live registry.
  **Correction from the earlier phase-table wording**: most of these were never actually
  "matrix/array-shaped" — only `C_SetColdRecoveryFees` genuinely is (`fee-positions` +
  `fee-thresholds:[decimal]` + a `fee-array:[[decimal]]` that must be shaped
  `positions × (thresholds+1)`). `C_Syphon`'s `syphon-amounts` and `C_KickStart`'s `rt-amounts`
  are flat arrays PARALLEL to `AtsPairDetail.rewardTokens`' own order — `PoolConsole.tsx` builds
  them from one input per reward token, in that order, so there is no separate id column that
  could drift out of alignment with the amounts. `Syphon`'s section only renders when
  `detail.syphoning` is true; `Kick-Start`'s only when the index is `never-kickstarted`.
- Verified: `tsc --noEmit` clean, `eslint` clean, `ats-pair-specs.test.ts` (10 tests, now loops
  over every export rather than naming each spec) + `ats-owner-specs.test.ts` (76 tests, same
  loop pattern) both pass, full `vitest run` — **4600/4603 passing** (the same 3 pre-existing,
  unrelated AQP-DSA/AQP-POOL registry-drift failures as every prior round), `vite build` clean.

**`C_SetColdRecoveryFees` is wired too** — the one genuine matrix in the whole surface
(`fee-positions` + `fee-thresholds:[decimal]` + `fee-array:[[decimal]]` shaped
`positions × (thresholds+1)`), collected via comma-separated text fields parsed to number
arrays rather than a dynamic grid widget (honest about the shape, not a half-built spreadsheet
control). With it, **every entrypoint in the ATS surface that makes sense as a UI action is now
wired, on both the Client and Manager sides** — nothing deliberately deferred remains.

**Self-review pass (2026-11-25), after declaring the feature complete**: re-checked `PoolConsole
.tsx`'s gates against §1/§5's own preconditions rather than trusting the first pass, and found
five real gaps — buttons that were clickable but would have refused on-chain with no client-side
explanation:
- `C_ControlColdRecoveryFees` / `C_SetColdRecoveryDuration` / `C_SetColdRecoveryFees` all require
  Cold Recovery OFF; `C_ControlHotRecoveryFee` / `C_SetHotRecoveryFee` both require Hot Recovery
  OFF. None of the five buttons were gated on this. Fixed, each with its own reason text.
- `C_AddSecondary` / `CC_RemoveSecondary` both require ALL FOUR of parameter-lock + the three
  recovery channels to be off, not just "obviously related" ones. Fixed, with a shared
  `anyFlagOn` check and one reason shown once rather than repeated per button.
- `C_ToggleParameterLock`'s disabled-formula was ONE-DIRECTIONAL: it correctly blocked Lock
  when no recovery channel was active, but used the same expression for Unlock, which is always
  `false` in that branch — so Unlock was NEVER disabled, even though turning it off requires ALL
  THREE channels off first. Fixed with two distinct conditions, one per direction.
- A stale reason string on the Elite Mode toggle still said "fee-matrix setter not wired yet"
  after the fee-matrix setter was, in fact, wired two sections later in the same file. Fixed to
  point at the real section name.

The lesson carried forward: **"I wired every entrypoint" and "every entrypoint's preconditions
are correctly gated" are different claims**, and only the second one is what stops a confusing
on-chain refusal from reaching a real user.

**A sixth, worse bug found in the same pass**: the Branding form had no pre-fill. `BRD::
XE_UpdatePendingBranding` (what `C_UpdatePendingBranding` forwards to, confirmed by reading
`08_ATS.pact:3083-3099` and `04_BRD.pact:495-...`) takes `logo`/`description`/`website`/`social`
as the field's NEW value on every call — not a diff against what is already there. The form
started every field blank and hardcoded `social: []`, so submitting a change to just the website
would have silently BLANKED logo, description, and every existing social link. Fixed properly,
not just patched:
- New chain read `code.pendingBranding(entityId)` → `BRD::UR_Branding(entityId, true)` (the
  PENDING row — confirmed `04_BRD.pact` exposes `UR_Branding`/`UR_Social`/etc. readers already,
  nothing new needed chain-side), a `usePendingBranding` hook, and an `AtsPendingBranding`/
  `AtsSocialLink` type pair in `types.ts`.
- `PoolConsole.tsx` now fetches the pending row and pre-fills `logo`/`description`/`website`
  from it exactly once (a `useRef` guard, not re-stomping the owner's typing on every refetch),
  and the submit `supplied.social` maps `pendingBrd.social` straight through unchanged instead
  of hardcoding `[]` — existing social links now survive an edit even with no editor built for
  them yet. The submit button is disabled with "No changes to submit yet" when nothing differs
  from the fetched row, rather than the old (also wrong) "disabled only when everything is
  blank" check.
- A social-link EDITOR (add/remove individual links) is still not built — reading and preserving
  them was the correctness fix; editing them is a real feature gap, now a safe one instead of a
  silently destructive one.

Re-verified clean after all six fixes: `tsc --noEmit`, `eslint`, full `vitest run` (4604/4606 —
same unrelated AQP-POOL/AQP-DSA registry-drift pattern, confirmed still external and unrelated),
`vite build`.

**Three more, found continuing the same review discipline into `PairDetail.tsx`'s depositor
gates** (the self-review habit paid for itself a second time — these were sitting in code
already declared "feature-complete"):
- **Fuel's floor is stricter than Coil's and the UI only checked the looser one.** `ATS|C_Fuel`
  requires index ≥ 0.1; the UI's `live` gate only requires index > 0 (matching Coil/Constrict's
  real bound exactly, which is correct for THEM). A pair live but between 0 and 0.1 would have
  shown an enabled Fuel button the chain would refuse. Fixed: a separate `belowFuelFloor` check,
  its own reason text, Coil/Constrict untouched.
- **"Chain Into Another Pair" had NO live-index gate at all**, unlike "Deposit" right next to
  it — Curl/Brumate's first step is a Coil into `ats1` exactly like a plain Coil, same index > 0
  requirement, and the section rendered its buttons regardless of `ats1`'s index state. Fixed by
  wrapping the section the same way Deposit already was.
- **The `ats2` candidate filters never checked `ats2`'s OWN index.** Curl's second step coils
  INTO `ats2` through the same index-based RBT math — a never-kickstarted or singularity `ats2`
  was listed as a valid target anyway, because the filter only checked hibernate-mode match and
  reward-token membership. Fixed: `p.index.kind === "live"` added to both `curlCandidates` and
  `brumateCandidates`.

**Incidental finding while fixing the above**: a stray NUL byte (`\x00`) had been sitting in two
`?? " "` fallback literals in `PairDetail.tsx` since an earlier edit — harmless functionally (a
NUL is just as impossible a token-id match as a space), but it made `file`/`grep` misclassify
the file as binary, which is why a same-text `Edit` match silently failed until the bytes were
found with `cat -A` and replaced directly. Swept every ATS-Pairs file for the same byte; none
else affected. Worth remembering: a text tool reporting "string not found" on text that is
RIGHT THERE on screen is itself a signal, not just an input mistake to retry past.

Also fixed two stale doc-comments caught in the same pass: `OwnedPools.tsx`'s header still
listed branding/Add-Hot-RBT/toggles/the fee matrix/Syphon as "not wired yet" after they were;
the Elite Mode toggle's inline reason string made the same claim about the fee-matrix setter.
Both corrected to point at what is actually true now.

Re-verified again after all nine fixes, plus three stale doc-comments corrected in the same
pass (`OwnedPools.tsx`, `index.tsx`, `Catalogue.tsx` all still said things were "not wired yet"
or "land in the next build pass" after they'd landed): `tsc --noEmit` clean, `eslint` clean on
every touched file, full `vitest run` — **4604/4606, same two unrelated AQP-POOL registry-drift
failures as every prior round** (confirmed stable across runs; a concurrent session was also
running its own full suite on a sibling worktree during this pass, which is the likely source of
that drift and of the slower run times, not anything in this feature) — `vite build` clean.

**Test-coverage gap closed (2026-11-25, same session)**: ATS-Pairs had ZERO component-render
tests, unlike AQP's `aqp/__tests__/*.render.test.tsx` convention (`ScoresMgmt.render.test.tsx`
et al. — a disabled button must say why, and only a render proves the reason text reached the
page; spec-validation tests alone cannot see this). Added, mirroring that exact pattern
(`react-lottie` + `RegistryOpCFMModal` mocked per the AQP file's own documented reason — a
canvas call and a Lezer grammar vitest can't parse — the data hooks mocked, not the chain):
- `src/routes/logged-in/ats-pairs/__tests__/PoolConsole.render.test.tsx` (21 tests) — pins all
  five of the preconditions found missing in this session's self-review: Cold/Hot Recovery
  config needing their own channel off, Add/Remove Reward Token needing all four flags off,
  Parameter Lock's now-symmetric Lock/Unlock gate, Elite Mode's 7-position requirement, and
  Branding's pre-fill/preserve-social behavior (asserted via a `RegistryOpCFMModal` spy, not
  just the DOM — the only way to see `supplied.social` actually reached the call).
- `src/routes/logged-in/ats-pairs/__tests__/PairDetail.render.test.tsx` (15 tests) — pins the
  three depositor-side gates from the same review: Fuel's stricter 0.1 floor vs. Coil's plain
  `> 0`, "Chain Into Another Pair" now sharing Deposit's live-index gate instead of having none,
  and the `ats2` candidate filters now excluding a never-kickstarted/singularity target pair.
- Both written AFTER their respective fixes, deliberately — as regression guards proving the
  bugs found this session, not as documentation of intent.

Confirmed clean after both: full `vitest run` **4640/4642** (same two unrelated AQP-POOL
failures), `vite build` clean.

**Coverage completed for the remaining five components**, closing the gap to zero rather than
leaving it at "the two files with gates": `Catalogue.render.test.tsx` (10 tests — the three
`IndexBadge` states including the singularity display that must never attempt `1/index`, row
badges, search-by-pair-id-or-reward-token, the empty-vs-no-match distinction, descent into the
detail stub), `MyPositions.render.test.tsx` (4 — signed-out/loading/error/empty/populated,
real `useNavigate` via `MemoryRouter` rather than a mock), `OwnedPools.render.test.tsx` (4 — same
shape, plus the descend-into-`PoolConsole`-and-back round trip), `CreatePool.render.test.tsx`
(5 — every validation hint, and a `RegistryOpCFMModal` spy proving each field is wrapped to a
length-1 array on submit, matching `C_Issue`'s parallel-array parameters). `PairDetail` and
`PoolConsole` are stubbed (not hook-mocked) wherever a parent test only needs to prove the
descent happens, since their own gating logic already has dedicated files.

Final numbers for this session's testing work: **6 new render-test files, 59 new tests**
(21 + 15 + 10 + 4 + 4 + 5), every ATS-Pairs component now covered, full `vitest run` and
`vite build` clean after each addition.

**One more convention gap closed, and one more real (if currently unreachable) type bug found
while closing it**: `src/lib/aqp/__tests__/pool-chain.test.ts` establishes a THIRD layer of test
— not component renders, not registry param coverage, but the pure `code`/`fromChain` layer
itself (string-shape assertions on the generated Pact, sentinel-decoding assertions on the
shape conversion). `src/lib/ats/chain.ts` had none. Added
`src/lib/__tests__/ats-chain.test.ts` (29 tests): `code.*` builders (quoting, one-round-trip
catalogue, the shared row expression used by both catalogue and detail, the cold-RBT-not-pair-id
link reads), and `fromChain.*` decoders (the index sentinel — `-1`/`0`/live, the exact state
that crashed before 2026-09-15 — the BAR-to-null mapping for `hot-rbt`, P0-xor-P1-7 position
decoding, the curl/brumate tuple-vs-flat-list distinction in `canActions`, milestone maturity by
real wall-clock comparison, and `pendingBranding`'s defaults).

**Found while writing it**: `coldRbtHasVestingLink`/`coldRbtHasSleepingLink`/
`coldRbtHasHibernatingLink` used `a && a !== "|"` — which returns `a` ITSELF (a string) on a
falsy input rather than `false`, unlike every other boolean field in the same function, which
uses `=== true`. Currently unreachable with real data (the chain's BAR sentinel is always the
literal string `"|"`, never `""`), so no observed bug — but a field TYPED `boolean` returning a
string on an input shape it merely hasn't hit yet is still wrong, found only because writing a
decoder test meant actually enumerating its edge cases rather than its happy path. Fixed with
`!!(...)`, pinned by a test that passes an empty string and asserts both the value AND
`typeof === "boolean"`.

Re-verified after this addition: full `vitest run` — **4692/4694, same two unrelated AQP-POOL
failures, same specific entrypoint every single round this session** (`CC_
StakeSemiFungibleCollectable`'s `nonce-amounts` drift) — and `vite build` clean (`1m 26s`).

**Final three-layer test count for the whole feature**: 29 (chain) + 59 (6 render files) + the
registry-param tests folded into `ats-pair-specs.test.ts`/`ats-owner-specs.test.ts` earlier in
this file's own history — all passing, all added within this one session, none pre-existing.

**Status note:** nothing above is committed. Per the working agreement, commits happen only when
asked — this handoff records what is ON DISK and verified, not what is in git history.

---

## 5. Known gotchas the UI must encode (carried over from the full research pass — see §7)

- **Never compute `1/index` client-side.** `URC_Index` of `-1.0` (never kickstarted) or `0.0`
  (zero-reserve singularity) are distinct, un-depositable states to show as such, not retry.
  This was a live unguarded crash before 2026-09-15.
- Cold Recovery button: check **both** the toggle AND `URC_WhichPosition != 0` (slots full).
- `C_Cull` "success" can mean "nothing ripe yet" — branch on cumulator output sum.
- `can-upgrade=false` silently disables the whole `C_Control` panel — show that dependency.
- `CC_RemoveSecondary` is a whole-pool scan — needs an `IrreversibleGate`-style confirm.
- Syphon has no ratchet/lock/timelock by design — surface as a depositor-facing risk signal,
  not a technical safety the UI should imply exists.
- Parameter-lock only covers royalty + hibernation-fee fields — not ownership rotation or the
  three recovery toggles. Don't let a "locked" badge imply more than that.
- Direct Recovery's fee is live-adjustable; Hot Recovery's is not — intentional asymmetry.
- `Merge` (Sleeping `Z|` only) vs `Slumber` (Hibernating `H|` only) are false-friend names —
  gate which button shows by the token's own prefix, never let the user pick by name.
- Unsleep is all-or-nothing; Unvest allows partial release — one generic "unlock" button for
  both will mislead users about availability.
- Hibernation's Awake fee (80%→0% decaying) is **burned**, not collected — irreversible value
  loss, must be prominent in the confirm step, sourced from `INFO_VST|HibernatedNonceDisplay`.
- Bless and Freeze have no reverse op (`C_Unbless`/`C_Unfreeze` don't exist) — only Repurpose
  (recovery to a new account), never framed as "undo."
- A nonexistent/bogus nonce fails with a raw table-read error, not an `enforce` message — do an
  existence check (`URH_AccountNonces`) before calling any nonce-taking op.

---

## 6. Open items the owner already resolved — recorded so no one re-asks

1. **Provenance of Vested/Hibernated ATS positions**: accepted that there's no on-chain link
   back to the originating pair; owner is fine building whatever Pact readers turn out to be
   needed if this becomes a real gap (it's a "build it if we need it" posture generally, not
   specific to this point).
2. **VestedCoil eligibility**: show the option when the pair's cold-RBT has a vesting
   counterpart (`DPTF::UR_Vesting(c-rbt) != "|"`), confirmed no new reader needed (§1). Who may
   *create* that link is whoever owns the cold-RBT DPTF (`DPTF::CAP_Owner`) — verify this is
   the same account as the pair's `owner-konto` is NOT guaranteed; check both independently in
   the Manager console's Vesting/Hibernation Links section.
3. **General posture on backend gaps**: owner has pre-authorized adding/updating Autostake (or
   any) Pact readers if the frontend genuinely needs one that doesn't exist. Default to using
   what exists (confirmed sufficient for the whole plan above); only escalate to a Pact change
   if implementation surfaces a real gap, and follow the normal gate/discipline when it happens.
4. **Sequencing**: owner's call entirely delegated — "you set the order and priorities... just
   stop when you need to ask me stuff." Plan above is the proposed order; deviate freely.

---

## 7. Where the full research sits

This file is the condensed, actionable version. The full entrypoint catalogues (every `C_`/
`CC_`/`A_`/`AA_` with params/preconditions/pricing/returns for ATS, ATSU, and VST), the complete
`UR_`/`URC_`/`URH_` reader inventory, every pinned `expect-failure` message, and the detailed
AQP/SWP frontend pattern comparison were produced as part of this task's research pass (seven
sub-agent reports, 2026-11-24) but were not persisted verbatim to disk — this handoff distills
everything that changes a build decision. If a question comes up that this file doesn't answer
precisely enough (an exact param list, an exact error string), re-derive it from source — every
claim above traces back to `08_ATS.pact`, `10_ATSU.pact`, `11_VST.pact`, `03_TS01-C2.pact`, and
their REPL suites, read in full once already.

## 8. Status

**FEATURE-COMPLETE AND TEST-COVERED, PENDING OWNER REVIEW.** Phases 1-7 all shipped
(2026-11-24/25, see §4) — Client (catalogue, pair detail, all ten depositor actions) AND
Manager (owned pools, Create Pool, a per-pool owner console covering all 25 owner ops,
including the fee matrix) are live at `/app/autostake-pairs`, nav enabled. Beyond the build
itself: a full self-review pass found and fixed 9 real precondition/correctness bugs plus a
type-hygiene nit (§4's "Self-review pass" entries), and the feature now carries all three
layers of test convention this codebase uses elsewhere — registry-param coverage
(`ats-pair-specs.test.ts`/`ats-owner-specs.test.ts`), pure chain-decoder unit tests
(`ats-chain.test.ts`, 29 tests), and component-render tests (6 files, 59 tests) — where it had
none of the last two before this session. Every round verified clean
(`tsc`/`eslint`/full `vitest run`/`vite build`), most recently 4692/4694 with the same two
pre-existing, unrelated AQP-POOL failures that have been stable since before this feature
existed. Not committed. What hasn't happened yet: the owner has not looked at it on screen.
Close this file with a DONE banner (see `HANDOFF-aqp-collectable-staking-ui.md` for the
convention) once that review lands — real usage against a live/populated chain will surface UX
gaps no amount of type-checking or unit testing can (form polish, the fee-matrix text-field UX,
branding's missing social-link editor, multi-step confirmation feel, etc.) — this handoff's job
was to get every entrypoint wired, correctly gated, and verified, not to be the last word on how
it should look.

---

## 9. Phase 8 — Client UI redesign (2026-11-25, first owner look at the screen)

Owner's first feedback, with screenshots: the Owner account string overflowed its box
unshortened, and the two Client screens (`Catalogue.tsx`, `PairDetail.tsx`) were "flat" where
AQP's own score-aggregator/pool screens use a tabbed, button-gated structure, and SWP's own
pool list uses a table with a fixed seven-slot token row. Explicit instruction: *"The important
tabs would be when entering the pool: Deposit tab, Recovery Tab, as first 2 most important
tabs, and third is Properties."* Recovery must show *"all data, all active recovery channels,
fees for each recovery type, etc, and open positions for each recovery channel."*

**Shipped:**

- **`AccountShort.tsx`** (new, `shared/`) — the owner's standing short-account spec (prefix,
  3 yellow glyphs, `...`, 3 yellow glyphs, copy button), re-implemented locally rather than
  importing AQP's `aqp/shared/ui.tsx` copy (2,395 lines, its own import graph — not worth
  dragging in for one 20-line component; same reasoning `readUnwrap.ts` already documents for
  why cross-feature reuse is a data/logic decision, not a UI-atom one). Wired into the
  Properties tab's Owner row.
- **`TokenLogo.tsx`** (new, `shared/`) — `TokenLogo`/`EmptyTokenSlot`, thin wrappers over the
  already-shared `@/lib/tokenLogos.ts` (`logoFor`/`tickerOf`), matching `swp-pairs-proto.tsx`'s
  own private `TokenLogo` rendering exactly (circle image, or coloured initials fallback — ATS
  reward tokens are even MORE likely to have no known art than SWP's principal tokens, since any
  DPTF an owner holds qualifies). Used by both `Catalogue.tsx`'s 7-slot row and `PairDetail`'s
  Properties-tab reward-token list.
- **`Catalogue.tsx`** rewritten — card-list → table, matching `PoolSelectorTable`'s column
  shape: `#` / Pair ID (+ hibernating/hot-RBT/locked badges beneath) / 7 fixed reward-token
  icon slots / Index / Royalty. No longer owns a `CoreZoneHeader` — that moved into
  `PairDetail.tsx` itself (see below), so this file now just mounts `PairDetail` directly once
  a pair is selected, the same division `AqpPage` → `PoolsTab` already uses. New required props:
  `tab`/`onTab`, threaded through to `PairDetail`.
- **`PairDetail.tsx`** restructured — now owns its OWN `CoreZoneHeader` (tier 5, "Entered
  pair") with a tier-6 `TierRail` tab row of exactly three options, in the owner's stated
  priority order: **Deposit, Recovery, Properties** — built the same `TAB_SPEC`-style way AQP's
  `PoolsTab.tsx` builds its own tab row (an `AriadneTierRow` with per-option `infoReason`
  tooltips, a `blurb`/`detail` pair for the whole row via `infoBlurb`/`infoDetail`). Old flat
  grid of six boxed sections reorganised into the three tabs:
  - **Deposit** = old Deposit section (RT picker, Coil/Constrict/Fuel, Vested Coil) + old
    Chain Into Another Pair section (Curl/Brumate pickers, Vested Curl).
  - **Recovery** = old Recovery Channels section (channel state + fees + Cold/Hot/Direct
    buttons) + old My Position section (unbonding slots, Cull) + old My Hot-RBT Nonces
    section (Redeem/Reverse) — everything recovery-related in one place, per the owner's
    explicit instruction.
  - **Properties** = old Overview section (owner via `AccountShort`, index, resident sum, rbt
    supply, mode, royalty, syphon floor, parameter lock, elite mode, can-upgrade warning) + old
    Reward Tokens section (now with a `TokenLogo` per row, up to 7, cold-RBT + vesting-link
    badge).
  New required props: `{pairId, tab, onTab, onBack}` (was `{pairId}` only) — `onBack` closes
  back to the catalogue list, `tab`/`onTab` are now URL-backed (see next bullet), matching
  Ariadne's "URL is the state" rule rather than local `useState`.
- **`index.tsx`** (route owner) — added a `:tab` URL segment
  (`/app/autostake-pairs/:side/:view/:pairId/:tab`, mirrored in `src/routes/index.tsx` next to
  SWP's own identical `:side/:poolId/:tab/:sub` pattern), extended `useAtsRoute()`/`to()` to
  parse and carry it (defaulting to `"deposit"` for a pair with no tab in the URL, and omitting
  the tab segment entirely when no pair is entered), and threaded `tab`/`onTab` into the
  `<Catalogue>` call site.

**Test updates** (no new test FILES, both existing render-test files updated to the new
signatures): `Catalogue.render.test.tsx`'s `PairDetail` stub now declares (and ignores) the
`tab`/`onTab`/`onBack` props, and all 11 `render(<Catalogue .../>)` call sites gained
`tab="deposit" onTab={() => {}}`. `PairDetail.render.test.tsx` gained a `Mounted` wrapper
(`AriadneTrailProvider` + `CoreZoneBox depth={0}`, same convention `AnchorsTab.render.test.tsx`
already uses for AQP's own entered-instance components) and every render call now picks the
tab its assertions actually need — `tab="deposit"` for the Fuel-floor/Coil-Constrict/Chain-Into-
Another-Pair tests (12 of 15), `tab="recovery"` for the three My-Hot-RBT-Nonces tests. No
assertion text changed; the fixes being pinned (Fuel's floor, the missing live-index gate, the
`ats2` candidate filters) are unchanged, just relocated under the right tab.

**One regression, caught by the existing harness, not by hand**: `ariadne-coverage.test.ts`'s
"every descent carries its own explanation" check — which scans every `CoreZoneHeader` call
in the tree for a `detail` prop — failed on the new `PairDetail.tsx` call, which had `tiers`
and `blurb`'s sibling `detail` was initially omitted. Fixed by adding a `detail`
(`infoDetail({...})`) describing what being inside a pair means, same convention `PoolsTab.tsx`
uses for AQP's own entered-pool header. A real example of why this repo's "generated/checked,
not remembered" discipline (CLAUDE.md's whole running theme) extends to the frontend test
suite too — nobody had to remember to add this, the suite refused to go green without it.

Verified clean: `tsc --noEmit` (0 errors), `eslint` (0 warnings on the touched files),
`vitest run` on `src/routes/logged-in/ats-pairs/` (6 files / 59 tests) and
`src/lib/ats/` + `src/components/ariadne/__tests__/` (7 files / 128 tests, incl. the fixed
`ariadne-coverage` check), all passing, and a full `vite build` (exits 0; the "chunks larger
than 500kB" warning is pre-existing and unrelated to this feature).

**Full-suite run: 4689/4694, 5 files failed — 4 pre-existing/external, 1 confirmed environmental
flake, 0 caused by this phase.** The 3 registry-drift failures from §8 are unchanged
(`dsa-specs.test.ts`/`aqp-consumer-specs.test.ts`/`module-members-exist.test.ts`, all tracing to
the installed `@ouronet/talos-registry` package being stale against the Pact sources — now
5 signatures out of sync, up from the single `CC_StakeSemiFungibleCollectable` one, because the
concurrent session noted in §8 kept regenerating that shared file during this session). The 5th,
new this run, is `changelog.test.tsx` timing out at the default 5000ms under full-suite
parallel load — reran it in isolation and it passed clean, 5/5, in 165s wall-clock (the machine
is loaded, not the test broken), and `git diff` confirms nothing in this phase touched that
file or anything it imports. Zero failures trace to ATS-Pairs or Ariadne. Not committed.

**Still open, not yet requested:** the owner's feedback was scoped to the Client screens shown
in the two screenshots. The Manager console (`PoolConsole.tsx`) uses a similar flat
Section/ActionBtn layout and may eventually want the same tabbed treatment, but that has not
been asked for — do not start it without confirming scope first.

---

## 10. Phase 8b — the "button gate" pass (2026-11-25, same day, second screenshot round)

Owner's follow-up, with two more screenshots (AQP's reward-lane COLLECT panel, and AQP's
Properties-tab row list): the Deposit/Recovery tabs still had buttons "scattered in all the
rectangles" rather than gathered into one button row (a "button gate") sitting above the data
it acts on, matching AQP's COLLECT panel (`TokenActionBar` + info rows tagged T1/T2/T3 directly
beneath it). Properties should be "every field... as it results from the pact code," mirroring
AQP's flat `PropertiesPanel` row list exactly. Also: "we need to display the index with more
precision."

**Found first, before writing anything**: this app already has TWO pieces of established,
shipped machinery that make almost all of this a wiring job rather than a new build —

- **`TokenActionBar`** (`src/components/tokens/TokenActionBar.tsx`) IS the button gate — the
  same component AQP's own COLLECT panel uses, a catalogued `ALL_TOKEN_ACTIONS` list rendered
  as a row of square icon buttons, `availableActions` vs `visibleActions` giving the "shown and
  refused, not hidden" behaviour for free. It already carried `coil`/`curl`/`constrict`/
  `brumate`/`recover` entries — only `fuel`/`vested-coil`/`vested-curl` were missing, added
  additively (new ids, new icons `Fuel`/`Hourglass`, zero existing call sites touched).
- **`AurynRecoveryPapyrus`** (`src/components/cfm/AurynRecoveryPapyrus.tsx`) IS the "three
  executions behind one frame" Cold/Hot/Direct/Cull modal the Recovery tab needed — already
  generic over any `atsId` (not Auryn-specific despite the name), already uses the SAME
  `TF_COLD_RECOVERY`/`TF_HOT_RECOVERY`/`TF_RECOVER`/`TF_CULL` specs this feature's own hand-
  rolled dispatch was duplicating, already shows Cull's own open positions via
  `AurynCullPositions`/`PositionCard`. Reusing it outright deleted an entire parallel
  cold/hot/direct/cull `op`-dispatch branch from `PairDetail.tsx` rather than maintaining two.

**Shipped:**

- **Deposit tab** — one `TokenActionBar` ("DEPOSIT", up to 7 squares: Coil, Constrict, Curl,
  Brumate, Vested Coil, Vested Curl — the owner's stated six — plus Fuel, additive since it's a
  real already-shipped action the owner's count simply didn't mention). Below the gate, one
  `GateEntry` row PER button, tagged to match (mirrors AQP's T1/T2/T3 tagging convention) —
  Curl/Brumate/Vested Curl each carry their OWN inline target-pair selector, auto-resolved with
  NO selector at all when exactly one valid target exists ("if only one exists, then one is
  used and no selection should be needed," per the owner's own words). Dynamic per-state
  disabled reasons flow through `TokenActionBar`'s `actionOverrides` (hover tooltip) AND the
  always-visible `GateEntry` text (no-hover-needed), both sourced from the same conditions.
- **Recovery tab** — one `TokenActionBar` ("RECOVER / CULL", single `recover` action) that opens
  `AurynRecoveryPapyrus` for execution. Below it, three READ-ONLY spec blocks (Cold/Hot/Direct),
  each showing its toggle state and fees — Cold Recovery gets a new `ColdFeeTable` (bracket ×
  position read-only matrix from `coldRecoveryFeeThresholds`/`coldRecoveryFeeTable`, labelling
  the all-zero case explicitly as "no fee configured" rather than looking broken) — then My
  Position (now rendered with `PositionCard`, the SAME component the real Cull flow uses, not a
  bespoke slot badge) and My Hot-RBT Nonces (unchanged — per-nonce Redeem/Reverse stay as their
  own row actions, the same way AQP's own per-row "Details"/"Unstake" buttons sit outside its
  gate).
- **Properties tab** — rewritten as a flat labeled-row list (`w-44` dim label / `font-mono`
  value) covering every `AtsPairDetail` field NOT already owned by the Recovery tab's own fee
  blocks — pair id, owner (`AccountShort`), cold-RBT owner, index name/decimals/value (now at
  the pair's own `indexDecimals` precision, not hardcoded), resident sum, rbt supply, hibernate,
  royalty, syphon, syphoning, parameter lock, elite mode, can-upgrade, can-change-owner, peak
  hibernate fee, hibernate decay, unlocks, cold-NFR, and all three VST link flags — plus the
  Reward Tokens block, kept as its own labeled sub-section.
- **Index precision fix** — `Catalogue.tsx`'s `IndexCell` hardcoded `.toFixed(6)`, ignoring the
  row's own `indexDecimals` field entirely. Now `.toFixed(row.indexDecimals || 6)`, matching
  what `PairDetail.tsx`'s own Properties row already did correctly.

**Test updates**: `PairDetail.render.test.tsx` — the "Coil"/"Fuel"/"Constrict" button queries
switched from `getByText(...).closest("button")` to `getByRole("button", {name:...})`, since
each label now legitimately appears twice (the gate button + its own `GateEntry` tag) and only
`getByRole` disambiguates the real `<button>`. Tests asserting a button was ABSENT on an
inapplicable pool state were rewritten to assert DISABLED instead (buttons are always visible
now, shown-and-refused). The single-candidate Curl/Brumate tests were rewritten for the new
"no selector when exactly one target exists" behaviour. `Catalogue.render.test.tsx`'s index-
precision test updated for the fixture's own `indexDecimals: 12` instead of the old hardcoded 6.

**A real `tsc` error, caught by the suite's OWN `typecheck-actually-runs.test.ts`, not by my own
manual `tsc --noEmit -p .` runs — which is the whole reason that test exists.** The root
`tsconfig.json` is `"files": []` plus `references` (a solution file); `tsc --noEmit -p .` on it
checks NOTHING and exits 0 instantly, which is exactly what it did for me, repeatedly, across
this entire session, and every "clean typecheck" claim up to this point in the HANDOFF was a
false negative for that reason. The REAL check is `tsc -p tsconfig.app.json --noEmit`. Running
that surfaced `AtsOp`'s `{kind:"coil"|"constrict"} | {kind:"curl"|"brumate"} | ... |
{kind:"redeem"|"reverse"}` discriminated union: a long ternary chain could not narrow the two
multi-literal-`kind` members away by the time it reached the final `redeem`/`reverse` branches,
so `op.nonce` was rejected on a type that still carried `coil`/`constrict`/`curl`/`brumate` as
live possibilities. Fixed by splitting every member to exactly one literal `kind` each (nine
members instead of six) — this sidesteps the ternary-narrowing limit entirely rather than
working around it with an if/else chain, and is better type hygiene regardless (one member per
real operation). Re-verified with the correct config: 0 errors.

Verified clean: `tsc -p tsconfig.app.json --noEmit` (0 errors, the REAL check), `eslint` on
every touched file (0 errors — pre-existing warning counts unchanged elsewhere), the full
ats-pairs + ariadne + tokens test slice (97 tests) plus `typecheck-actually-runs.test.ts` itself,
the two action-catalogue-scanning tests (`action-bar-ids.test.ts`,
`pool-vacate-button-gate.test.tsx`, 27 tests) and the Papyrus parity tests (82 tests) all
passing, and a clean `vite build`.

**Full-suite result: 4691/4694, 3 files failed — all 3 the same pre-existing, confirmed-external
registry-drift family from §8** (`dsa-specs.test.ts`/`aqp-consumer-specs.test.ts`/
`module-members-exist.test.ts`, tracing to the installed `@ouronet/talos-registry` package being
stale against the Pact sources — now 5 signatures out of sync). Zero failures trace to ATS-Pairs,
Ariadne, or the typecheck fix above. Not committed.

---

## 11. Phase 8c — gate-entry squares + locked (not hidden) hop selectors (2026-11-25, third pass)

Owner's third round, screenshot in hand: the deposit gate's per-entry TAG should be its own
square button (reusing the SAME icon the gate button above it uses, from the same
`ALL_TOKEN_ACTIONS` catalogue), double-width rather than a plain text pill, and coloured GREEN
or RED for THIS pool's own availability (not just dim/bright). Separately: Curl/Brumate/Vested
Curl's own target-pair selector was COLLAPSING into a plain sentence ("only one valid target...")
when exactly one candidate existed — correction: keep showing the real `<select>`, just disabled
and pre-locked onto that one candidate, for all three (Curl, Brumate, Vested Curl alike). Also
asked, as a question rather than an instruction: why does Vested Coil show a target-account
field pre-filled with the connected wallet's own address?

**Shipped:**

- **`GateSquare`** (new, local to `PairDetail.tsx`) — a 104×52 (double-width) replica of the
  gate's own button, icon looked up from `ALL_TOKEN_ACTIONS` by the same `id` so the two can
  never disagree about which icon an action uses, green (`#4ade80`) when available for this
  pool right now, red (`#f87171`) when not. `GateEntry` now takes `{id, label, available}`
  instead of a bare `tag: string` and renders this instead of the old text pill.
- **Locked-not-hidden selectors** — `effectiveCurlAts2`/`effectiveBrumateAts2`/
  `effectiveVestCurlAts2` (new) resolve to the single candidate when `candidates.length === 1`,
  otherwise to the user's own picked state. The `<select>` for all three now ALWAYS renders once
  at least one candidate exists, with `disabled={candidates.length === 1}` and its value locked
  to that candidate — replacing the prior "collapse into a sentence, no selector at all" behaviour.
- **Answered, not changed**: `target-account` on Vested Coil/Vested Curl is a REAL, separate
  on-chain parameter — confirmed against `VST::C_Vest`'s body
  (`ref-DPOF::C_Transfer patron VST|SC_NAME target-account dpof-id [nonce] true`): it is the
  RECIPIENT of the resulting vested lock, which can legitimately differ from the depositor (a
  "vest for someone else" gift case). Defaulting it to the connected wallet's own account is the
  common case, but it stays editable rather than hiding a real chain parameter — documented
  inline at the Vested Coil `GateEntry` now, left as-is pending the owner's confirmation.

**Test updates**: the one `PairDetail.render.test.tsx` case pinning the single-Brumate-candidate
shape was rewritten — it used to assert a sentence naming the candidate; now it asserts the sole
`<select>` on screen (via `getByRole("combobox")`, unambiguous since this scenario renders
exactly one) is both `disabled` and pre-valued to the candidate's id.

Verified clean: `tsc -p tsconfig.app.json --noEmit` (0 errors), `eslint` on
`src/routes/logged-in/ats-pairs/` (0 errors), the full ats-pairs suite (6 files / 59 tests) plus
`ariadne-coverage.test.ts` + `typecheck-actually-runs.test.ts` (72 tests) all passing, and a
clean `vite build`.

---

## 12. Phase 8d — fire only from the gate, real account field, "SYSTEM" capture (2026-11-25, fourth pass)

Owner's fourth round: remove the per-row fire buttons entirely (Curl/Brumate/Vested Coil/
Vested Curl's own "Curl"/"Vested Coil" etc. buttons below the gate) — the GATE button is now
the only way to fire, reading whatever the row below it currently holds. And: the Vested Coil/
Vested Curl target-account field should be the SAME reusable Ouronet-address control every
other account field in the app uses — §StoicTag toggle, address-book picker — labelled
"Target Account" (i.e. `varName="target-account"`, matching the real Pact param), with the
RESOLVED address (never raw §tag text) captured as a locked `SYSTEM` row once the modal opens.
Also asked, as a question: why does Vested Coil show an account field pre-filled with the
connected wallet's own address? — answered in §11, unchanged here.

**Shipped:**

- **Row buttons removed.** `onDepositAction` (the gate's `onAction`) now resolves and fires
  directly: Coil/Constrict/Fuel fire immediately as before; Curl/Brumate/Vested Coil/Vested Curl
  now read `effectiveCurlAts2`/`effectiveBrumateAts2`/`resolvedVestTarget` (the row's own
  current selection/input) and fire from THAT. Every GateEntry body below the gate is now pure
  input — a `<select>` or an account field, never a button.
- **`depositAvailable` now reflects READY-TO-FIRE, not just structurally possible.** Curl/
  Brumate only count as available once a target is actually selected (or auto-locked, for the
  single-candidate case) — previously they were "available" the moment ANY candidate existed,
  which would have left the gate button green while still doing nothing on click (no row button
  left to fall back on). Vested Curl additionally needs `vestCurlTargetDetail.coldRbtHasVestingLink`
  (the SECOND pair's own vesting-link fact, hoisted from the now-removed `VestedCurlAction`
  component up to the top-level component as a plain `useAtsPairDetail(effectiveVestCurlAts2)`
  call, since the gate button's own availability needs it, not just the row).
- **Real account field.** Both Vested Coil's and Vested Curl's target-account row now render
  `StringEntryInput` (`@/components/cfm/inputs`) with `varName="target-account"`,
  `addressBookType="ouronet"`, `allowStoicTag`, and the `stoic*` props from a hoisted
  `useOuronetReceiver(vestTarget ?? account ?? "")` call — the EXACT pattern
  `PoolsTab.tsx`'s own Stake flow already uses for its beneficiary field (same hook, same
  input, same "resolve here, fire with the resolved value" split). `resolvedVestTarget`
  (`vestRecv.resolvedAddress ?? account`) is what reaches `setOp(...).target`, which flows into
  `supplied["target-account"]` — already declared `kind: "supplied"` in `atsPairSpecs.tsx`, so
  it was ALREADY going to render as a locked `SYSTEM` row in the modal (confirmed by reading
  `RegistryOpCFMModal.tsx`'s own `editableParams`/`isSupplied` logic: any param not in
  `editableParams` — which `kind: "supplied"` fields never join — renders autonomous/SYSTEM).
  The gap being closed was never "will it show as SYSTEM" (it already would), it was "is the
  VALUE captured correct" (a resolved address, not a possibly-untouched §tag string).
- **A real test-environment crash, caught before it shipped**: `@/components/cfm/inputs.tsx`
  imports CodeMirror + the pact language grammar at module scope (for an unrelated JSON-field
  editor in the same file) — the exact "CodeMirror-heavy file" the standalone `AccountShort`
  component was split out to avoid dragging into vitest, earlier this project. Importing
  `StringEntryInput` pulled the whole module graph in; fixed with a `vi.mock("@/components/cfm/
  inputs", ...)` stub (a plain `<input>` wired to `value`/`onChange`) in
  `PairDetail.render.test.tsx`, the same mitigation already applied to `RegistryOpCFMModal` and
  `react-lottie` in that same file.

Verified clean: `tsc -p tsconfig.app.json --noEmit` (0 errors), `eslint` on
`src/routes/logged-in/ats-pairs/` (0 errors, 0 warnings), the full ats-pairs suite (6 files / 59
tests, all passing after the new mock), and a clean `vite build`. Full suite: 4691/4694, 3 files
failed — the same pre-existing confirmed-external registry-drift family from §8/§10, unchanged.

**Follow-up, same day: Constrict was missing from the entry list entirely.** The Coil/Constrict
GateEntry was still an either/or ternary (render Coil's row OR Constrict's row, never both) —
a leftover from BEFORE the "shown and refused, never hidden" rule was applied everywhere else
in this tab. The gate's own TOP bar already showed both squares correctly; only the explanatory
row beneath was still hiding whichever one didn't apply. Fixed: both `GateEntry`s now always
render, exactly like every other action in this tab — on a non-hibernating pool, Coil reads
green/"fires directly" and Constrict reads red/"this pair is hibernating — Constrict is the
shape here, not Coil" (and the reverse on a hibernating pool). Re-verified: `tsc`, `eslint`,
the full ats-pairs suite (59/59, no test changes needed — the existing Coil/Constrict
assertions already queried the gate's own buttons by role, not the row), and a clean build.

---

## 13. Phase 8e — the Recovery tab gets the same button-gate treatment (2026-11-25, fifth pass)

Owner's next instruction, screenshot in hand: Recovery needed the same redesign Deposit
already got. Two parts: (1) ONE button gate on top with all 4 recovery actions — Cold
Recovery, Cull ("part of cold recovery"), Direct Recovery, Hot Recovery, in that order — as
four SEPARATE buttons, not a shared picker; (2) rearrange the rectangles into two explicit
"double-paged" rows: Cold Recovery beside My Position/Cull, then Direct Recovery beside Hot
Recovery — replacing the previous 5-section `grid-cols-2` auto-flow, which (as the screenshot
showed) let Cold Recovery's tall fee table push Hot Recovery up beside it instead of Direct
Recovery, with My Position stranded in row 2 instead of beside Cold Recovery.

**The key design decision**: `AurynRecoveryPapyrus` (the app's existing "three executions
behind one frame" modal, reused rather than re-derived — see §10/Phase 8b) is BUILT to show
Cold/Hot/Direct/Cull as one picker inside one frame — that is a deliberate owner ruling from
2026-10-28 ("it's placed like this together... to make sense for the human"). Four separate
gate buttons each committing to ONE outcome is a different shape than a picker. Rather than
fork a second recovery modal, `AurynRecoveryPapyrus` gained one new, purely-additive prop:

- **`decided?: "cold" | "hot" | "direct" | "cull"`** — forwarded straight into
  `RegistryOpCFMModal`'s own `variants.decided`, a mechanism that ALREADY existed for exactly
  this (a locked single-operation display instead of the Recover/Cull chooser). Omitted (every
  existing caller), behavior is unchanged.
  **The gap that had to be closed first, not just noticed**: `RegistryOpCFMModal`'s `decided`
  branch does NOT re-check the variant's own `disabled` flag the way its picker branch does —
  confirmed by reading the render code directly (`activeVariantId = variants.decided ?? ...`
  feeds `spec` unconditionally). So a caller passing `decided="hot"` for a pool with Hot
  Recovery toggled off would open on a call the chain refuses, with no on-screen reason at all.
  Documented verbatim on the new prop, and closed the only way it safely can be: `PairDetail.tsx`'s
  own gate computes `recoveryAvailable` from the SAME facts (`detail.toggleColdRecovery`/
  `toggleDirectRecovery`/`toggleHotRecovery && hotRbt`) the Papyrus's own
  `useRecoveryTogglesForPool` would read anyway, one render ahead — so `TokenActionBar`'s own
  `disabled` guard on the `<button>` (confirmed: `onClick` is gated on `isAvailable` internally)
  means `decided` is never actually passed for a genuinely-unavailable mode. Cull carries no
  toggle at all (matching the Papyrus's own "Cull has no toggle" rule) so it is always offered
  once a wallet is connected.

**Shipped:**

- **4 new `TokenActionBar` catalogue entries** (`cold-recovery`/`cull`/`direct-recovery`/
  `hot-recovery`, additive, two new icon imports `Zap`/`Wheat`) — same pattern as the Deposit
  tab's `fuel`/`vested-coil`/`vested-curl` additions.
- **`recoveryOp` state** (`"cold"|"hot"|"direct"|"cull"|null`) replaces the old boolean
  `recoveryOpen`; `onRecoveryAction` maps the clicked gate id to it; the mounted Papyrus now
  passes `decided={recoveryOp}`.
- **Two rectangles, not five auto-flowed sections.** Rectangle 1: Cold Recovery's specs (toggle,
  positions, duration, fee redirection, the fee-bracket table) left, My Position (Cull) right —
  same `PositionCard` list as before, just relocated and retitled "My Position (Cull)" to name
  the relationship. Rectangle 2: Direct Recovery left, Hot Recovery right — My Hot-RBT Nonces
  folded INTO the Hot Recovery panel (redeem/reverse are what Hot Recovery's own output is for),
  rather than a fifth independent section.

**Test coverage added**: a new `AurynRecoveryPapyrus` mock (surfaces its own `decided` prop as
text, avoiding that component's real chain-read hooks) plus 6 new tests in
`PairDetail.render.test.tsx` — all 4 gate buttons render with Cull always-available and the
other 3 following their own toggles/hot-RBT fact; Hot Recovery's own "no hot-RBT" reason;
clicking Cold opens the Papyrus locked to `"cold"`; clicking Cull opens it locked to `"cull"`
(distinct from Cold); and the two rectangle-pairing assertions (Cold+My Position, Direct+Hot
with nonces folded in).

Verified clean: `tsc -p tsconfig.app.json --noEmit` (0 errors), `eslint` on every touched file
(0 errors, same 4 pre-existing `TokenActionBar.tsx` warnings unchanged), the full ats-pairs
suite (6 files / 65 tests, up from 59) plus `action-bar-ids.test.ts`/
`pool-vacate-button-gate.test.tsx`/`multi-variant-ops.test.ts`/`papyrus-2-32-parity.test.tsx`
(109 tests, confirming the new catalogue entries and the `AurynRecoveryPapyrus` prop addition
disturbed nothing already scanning those surfaces), and a clean `vite build`. Full suite:
4877/4879, 2 files failed — both the same pre-existing confirmed-external registry-drift
family (the concurrent session's `@ouronet/talos-registry` churn, unchanged in kind from
§8/§10/§12). Not committed.

---

## 14. Phase 8f — a real data bug, a real unit-mislabel, and Hot Recovery becomes a Descent II (2026-11-25, sixth pass)

Owner's sixth round, three screenshots in hand (the Agora table with an overflowing index
column, the real on-chain Cull page showing all 7 Auryndex positions free, and this screen
showing one "Occupied" position with a NaN timer instead). Five asks, one of them a genuine
correctness bug the owner caught by cross-checking against the real chain data:

1. Catalogue: Royalty before the reward-token logos; stop the long index value overflowing
   into Royalty.
2. **"Auryndex recovery positions are all free ... yet here it appears with all position are
   used. so something must be off."** — confirmed, two independent real bugs, both fixed.
3. Direct Recovery and Hot Recovery each need their own rectangle (were sharing one, split
   into columns).
4. **"the duration of cold recovery, i dont think those are seconds, can you look up the code
   what they really are."** — confirmed wrong; fixed.
5. Short descriptors per recovery mode (Cold = waiting, Direct = instant, Hot = fee dissolves
   the wait), and Hot Recovery becomes its own Descent II toward a redeemable hot-RBT list.

**The real bug (#2), two independent causes, both in `src/lib/ats/chain.ts`:**

- **Pact `time` values were never actually decoded** — `cullTime: String(r["cull-time"])`.
  A `time`-typed field answers a `/local` read as an OBJECT (`{"time": "<ISO>"}` or
  `{"int": secondsSincePactEpoch}`), never a bare string — confirmed against
  `PositionCard.tsx`'s own already-correct `parsePactTime`, independently re-derived as
  `pactTimeIso` here rather than imported across the `lib/`→`components/` boundary (same
  direction rule `AddressHighlight`'s split documents). `String({...})` produces the literal
  text `"[object Object]"`, which never matches the `NULLTIME`/`ANTITIME` sentinel's
  `.startsWith(...)` check and feeds `new Date(...)` an Invalid Date downstream — exactly the
  NaN timer and the "occupied" misread the owner spotted.
- **`position.p0 ?? position.pSeven ?? []` picked the WRONG array on a fixed-slot pair.**
  `code.myPosition` calls `UR_P0` AND `UR_P-Seven` unconditionally regardless of which mode
  the pair is actually in, and read directly from `08_ATS.pact`: `UR_P0` on a fixed-slot
  (1..7) pair never returns `[]` — it reads the ONE `P0` field the ledger row was seeded with
  at account creation (`{reward-tokens: [0,...], cull-time: NULLTIME}`) and nothing else in
  that mode ever writes it again, forever. A one-element array is not nullish, so `??` never
  fell through to the real 7-entry `pSeven` data. Fixed: `myEntries = coldRecoveryPositions
  === -1 ? (p0 ?? []) : (pSeven ?? [])`, the one authoritative switch this file already used
  for every OTHER P0-vs-P-Seven decision, now also governing which array actually renders —
  `positionFull`/`hasPosition` corrected to the same source.

**The unit mislabel (#4):** `coldRecoveryDuration` was typed `[number, number]` and displayed
as `"base {0}s + {1}s per extra position"` — invented on an earlier pass without reading the
consuming function. Read `08_ATS.pact`'s `URC_CullColdRecoveryTime` directly: `c-duration` is
the FULL Elite-tier-indexed wait schedule — `position = major==0 ? 0 : (major-1)×7 + minor`
(the caller's OWN `DALOS` Elite tier, NOT the cold-recovery slot 1..7 and NOT the fee bracket),
`(hours (at position crd))` — so the unit is **hours**, and the axis is **Elite tier**, a
structurally unrelated dimension from the fee table's bracket × position. Fixed: the type is
now `number[]` (the whole schedule), a new `ColdDurationTable` renders it (Elite-tier index →
hours, ≈days), explicitly labelled as a DIFFERENT axis from `ColdFeeTable` rather than
presented as a parallel view of the same data.

**Hot Recovery as a Descent II** (ask #5's second half): added a `sub` URL segment one level
deeper than `tab` (`/:pairId/:tab/:sub`, threaded through `index.tsx`'s route cascade,
`useAtsRoute()`, `Catalogue.tsx`, exactly the same wiring pattern `tab` itself got in Phase
8b/8c — same precedent, replicated one level deeper). Hot Recovery's flat-view panel now shows
only its specs + a "View redeemable hot-RBT →" button; clicking it sets `sub="hot-recovery"`,
which mounts a NESTED `CoreZoneHeader` (`coreZone={2}`, "Descent II") holding the full
redeemable-nonce list — the exact fractal nesting `CoreZoneHeader.tsx`'s own doc already
describes ("a nested `CoreZoneHeader` one level deeper, reporting to THIS box exactly the same
way this one reports to the Agora"), just not previously exercised by this feature.

Verified clean: `tsc -p tsconfig.app.json --noEmit` (0 errors), `eslint` on every touched file
(0 errors, 0 new warnings), the full ats-pairs + ats chain + ariadne slice (12 files / 130
tests, up from 65 — new coverage: 2 regression tests pinning the P0-vs-P-Seven fix with a
reproduction of the exact reported scenario, 3 chain-decoder tests pinning the Pact `time`
object decode and the full-array duration fix, plus Descent II navigation tests), and a clean
`vite build`. Full suite: 4885/4887, 2 files failed — the same pre-existing confirmed-external
registry-drift family, unchanged in kind from §8/§10/§12/§13. Not committed.

---

## 15. Phase 8g — Cold Recovery's two tables, re-shaped (2026-11-26, seventh pass)

Owner's seventh round, two screenshots: Elite Account's own "Tier distribution" grid (rows
ST1-ST7, columns Novice..Demiurg) as the model, and the Cold Recovery screen with red arrows
drawn from each old fee-table "pos N" column down to the matching `Position #N` card in "My
Position". Two asks:

**(a) Fold the fee table into the position list, brackets as a shared header above.** The
standalone bracket × position matrix (`ColdFeeTable`) is gone. Replaced by `BracketLegend`
(the threshold amounts, shown ONCE above all 7 position cards — "above the positions the
brackets") and `PositionFeeRow` (one per position card, reading that position's own COLUMN of
the old matrix — `coldRecoveryFeeTable.map(row => row[i])` — left-to-right in the same order
the legend lists the brackets, so a card's own fee row lines up with the legend rather than
repeating the bracket labels on every card). An all-zero column says so explicitly rather than
rendering an empty line.

**(b) Map the duration schedule onto the SAME 7×7 Elite tier grid `EliteRichList.tsx`'s own
"Tier distribution" table uses**, not a flat 50-row list. Confirmed the axis match is exact:
`coldRecoveryDuration[i]` is indexed by `(major-1)×7+minor` (Phase 8f's own citation of
`08_ATS.pact`'s `URC_CullColdRecoveryTime`), and `EliteRichList.tsx`'s own `CountGrid` already
addresses its cells by that exact `major.minor` — `major` = CLASS (`ELITE_CLASS_NAMES`,
imported rather than re-typed — Novice..Demiurg, columns) and `minor` = sub-tier (ST1-ST7,
rows, authored `[7,6,5,4,3,2,1]` for ST7-top-to-ST1-bottom — copied verbatim rather than
re-derived via `.reverse()`, matching the source exactly). `CountGrid` itself is a private,
non-exported function (not a reusable component), so `ColdDurationGrid` re-patterns its exact
CSS-grid structure and shading convention, swapping the `tierCounts` lookup for
`coldRecoveryDuration[(major-1)*7+minor]` and the shading direction (here: SHORTER wait shades
darker, since a shorter wait is the one worth reaching, the opposite sense from "more accounts
shade darker"). No Indigent/Infidel split, unlike the reference table's own pre-tier chips —
ATS's `major==0` is one case (`position=0`), captioned as a single "No Elite tier" baseline
line rather than two chips that would imply a distinction this schedule doesn't make.

**A second real bug, found while re-grounding the first one.** Re-running the full suite
(rather than just the targeted slice) surfaced `amount-fields-show-capacity.test.ts` failing
against 16 ATS fields across `atsOwnerSpecs.tsx`/`atsPairSpecs.tsx` that had never been
classified as "spend" or "registered exception" — a pre-existing gap from earlier phases that
a repo-wide coverage test (not touched by this feature) was already positioned to catch. While
classifying `ATS_SET_COLD_RECOVERY_DURATION.base`/`growth`, their field labels read "Base
(seconds)" / "Growth (seconds)" — and since Phase 8f already established that the STORED
`c-duration` list is fed straight into Pact's `(hours h)`, the question of whether the OWNER's
own input is also hours or gets converted somewhere needed answering, not assuming. Read
`XI_SetCRD`/`UCv_MakeSoftIntervals`/`UCv_MakeHardIntervals` directly (`08_ATS.pact`,
`09_U_ATS.pact`): pure integer addition, no `/3600` or `/86400` anywhere — `base`/`growth` flow
unmodified into the stored list. **The Manager-side form was mislabeled "seconds" when the
real unit is hours** — an owner typing `604800` meaning "a week" (as seconds) would have set a
schedule roughly **3600× longer than intended** (~69 years instead of 7 days). Fixed: labels
now read "(hours)", placeholders changed from `604800`/`86400` (second-scale examples) to
`504`/`24` (hour-scale), with the citation recorded inline. The other 15 fields were genuinely
not spends (rates, counts, vesting-schedule shape parameters) and are now registered in
`NO_FIGURE_YET` with specific reasons, following that file's own established convention.

Verified clean: `tsc -p tsconfig.app.json --noEmit` (0 errors), `eslint` (0 errors, 0
warnings), the full ats-pairs + ats chain slice (74 tests) plus
`amount-fields-show-capacity.test.ts` (8 tests, now passing) and `ats-owner-specs.test.ts`
(161 tests total across the full run), and a clean `vite build`. Full suite: confirmed only
the same pre-existing external failures remain (registry drift + one transient concurrent-
session typecheck blip that re-ran clean moments later) — nothing from this feature.

---

## 16. Phase 8h — My Position becomes an actual table, matched to the Elite grid (2026-11-26, eighth pass)

Owner's eighth round, with a hand sketch: "i was more hoping for similar sized tables ... for
the positions, maybe a table." The `PositionCard` list + separate `BracketLegend`/
`PositionFeeRow` from Phase 8g is replaced outright by `PositionTable` — one real `<table>`,
row per position, column per fee bracket (header = the threshold, cell = that position's own
fee at it, continuing Phase 8g's "read by position" shape, now as literal table cells rather
than a legend + per-card row), and a FINAL column of up to 7 reward-token icons, per the
sketch's own "Here up to 7 Reward Tokens" annotation:

- **A genuinely-empty reward-token SLOT** (pair registers fewer than 7) renders `EmptyTokenSlot`
  (dashed circle) — "nothing registered here."
- **A registered token with nothing recoverable at that position** (slot is free/closed, or the
  amount is 0) renders the real `TokenLogo`, dimmed to 30% opacity + greyscale — "disabled, as
  in, there is nothing to recover," per the owner's own words.
- **A registered token WITH something recoverable** renders at full opacity, and is wrapped in
  `HintTip` — the app's own Radix-backed styled tooltip (dark panel, border, arrow) — showing
  the EXACT amount on hover. "The amount ... is visible via hover ... made proper, not standard
  mundane tooltip" — `HintTip` already exists precisely for this ("the app's own tooltip, not
  the browser's," per its own doc), reused rather than reaching for a native `title=`.

**The sketch's bottom annotation — "Totality of RT tokens Cull will bring" — is a new
`CullTotals` block** beneath the table: per reward token, the sum across only the RIPE
positions (a still-waiting position contributes nothing, since Cull does not touch it yet),
with its own `TokenLogo` + the running total. Says "Nothing ripe yet" explicitly rather than
a silent zero when no position has matured.

**Sizing/alignment**: both tables now share the same `text-[10px]` scale, row heights, and
header-row convention as `ColdDurationGrid` (Phase 8g's Elite-tier grid) — "we make the 2
tables similar in size ... align them horizontally" — so the two 7-row tables read as a
matched pair side by side, even though their ROWS address different things (Elite tier vs.
cold-recovery position) and carry no row-for-row correspondence.

**Test note**: a hover-content assertion had to be rewritten once it reached a real render —
Radix `Tooltip.Content` is never mounted in jsdom without an actual pointer interaction (no
fake-hover shortcut existed for it here), so "lit vs. dimmed" is asserted structurally (the
icon wrapper's own `opacity` style, which IS always in the DOM) rather than by reading the
tooltip's hover text.

Verified clean: `tsc -p tsconfig.app.json --noEmit` (0 errors), `eslint` (0 errors, 0
warnings), the full ats-pairs + ats chain slice (78 tests, up from 74 — 4 new tests covering
the empty-slot-vs-dimmed-icon distinction, the ripe-only totals sum, and the "nothing ripe
yet" caption), and a clean `vite build`. Full suite: 4967/4970, 3 files failed — the same pre-existing
confirmed-external registry-drift family plus `ScriptsPane.test.tsx` (asserts on the literal
contents of a Pact-repo REPL tool file the concurrent session is actively editing) — nothing
from this feature. Not committed.

---

## 18. Phase 8i — Cull gets its own readiness gate, the two columns get closer in height (2026-11-26, ninth pass)

Owner's ninth round, two asks against the same screen: "lets align the tables to the same
height, and if the CULL is disabled, as in, there is nothing to Cull, so too has the button
have to be as well."

**Cull's own availability.** Unlike Cold/Direct/Hot Recovery, Cull has no on-chain toggle at
all — it was therefore always offered once a wallet was connected, regardless of whether
anything was actually ripe. New `hasRipePosition` (the SAME ripeness test `CullTotals` already
used for its own "nothing ripe yet" caption, now computed once at the component level and
shared) gates the gate button too: `recoveryAvailable` only includes `"cull"` when
`myEntries.some(e => !isOpenSlot(e) && !isClosedSlot(e) && isRipe(e, nowMs))`, and the disabled
reason reads "Nothing ripe yet — no position is ready to cull." — the exact words `CullTotals`
already used, now also reachable from the gate button's own hover.

**Column height.** The visible gap under "My Position (Cull)" came from the LEFT column
("Cold Recovery") simply carrying more static informational rows (toggle/positions/fee-
redirection + two caption paragraphs flanking its Elite-tier grid) than the right column had
— not a row-height mismatch (both tables already used ~28px rows). Rather than trim the left
column's genuinely useful captions, added a parallel short intro sentence above the Position
table on the right (mirroring Cold Recovery's own "Cold means WAITING ..." opener), narrowing
the gap with real content instead of padding, and wrapped that column in `flex flex-col` for
the same structural shape as its sibling.

**Test updates**: the Recovery-gate describe block's own fixtures used `coldRecoveryDuration`'s
sibling field `coldRecoveryPositions` at its DEFAULT fixture value (`-1`, unlimited/P0 mode)
while supplying `pSeven` test data — caught by the suite itself once the new ripeness-gated
tests ran: with `coldRecoveryPositions: -1`, `myEntries` correctly reads `p0` (which those
tests left empty), so the supplied `pSeven` fixture was silently never consulted. Fixed by
setting `coldRecoveryPositions: 1` (fixed-slot mode) in the 3 affected tests — the same
P0-vs-P-Seven mode rule from Phase 8f, this time caught in test fixtures rather than in the
component itself.

Verified clean: `tsc -p tsconfig.app.json --noEmit` (0 errors), `eslint` (0 errors, 0
warnings), the full ats-pairs + ats chain slice (80 tests, up from 78 — 2 new tests pinning
Cull's own disabled/enabled states), and a clean `vite build`. Full suite: 4974/4976, 2 files
failed — `ScriptsPane.test.tsx` (unchanged, same external cause as before) and, NEW this run,
`single-lockfile.test.ts` (package.json is externally modified mid-session — `git status`
confirms it, untouched by this feature — consistent with the concurrent session bumping an
`@ouronet/*` pin, which also explains why the long-standing `aqp-consumer-specs`/
`module-members-exist` registry-drift failures from §8/§10/§12/§13/§15 are GONE this run: the
same package bump that broke the lockfile pin likely fixed the registry signature it was
drifting on). Nothing from this feature.

---

## 19. Phase 8j — the fee table's axes were ACTUALLY SWAPPED, and the two columns' tables get properly aligned (2026-11-26, tenth pass)

Owner's tenth round, reading the live numbers rather than trusting the shape: three findings,
one of them the most serious correctness bug found in this feature so far.

**1. "the smaller promile is when the value is greater ... as the position increases the fee
increases. so something is off here."** Confirmed, and it was worse than a display quirk: Phase
8g's `feeTable.map(row => row[i])` had the matrix's axes BACKWARDS. Read `08_ATS.pact`'s
`URCv_ColdRecoveryFee` directly rather than trust the Phase 8f-era assumption:
`(at limit (at (- input-position 1) ats-fee-array))` — the OUTER array index is
`input-position` (the cold-recovery POSITION, 1-7, confirmed 1-indexed and "first-opened slot"
via `URC_WhichPosition`→`URCx_PSL`/`URCx_PosSt`), the INNER index is `limit` (the bracket).
`feeTable.map(row => row[i])` treated the OUTER axis as bracket and extracted position `i`'s
fees as a COLUMN across every bracket row — scrambling each position's real fee schedule
across every OTHER position's. The fix is not a transpose, it's the absence of one:
`feeTable[i]` is already position `i`'s own complete row. Separately confirmed (same function):
`cold-recovery-positions === -1` (unlimited/P0 queue mode) uses `input-position = -1`, a
sentinel that maps to row 0 UNCONDITIONALLY — every P0 entry reads the SAME row, never its own
list index — so `PositionTable` gained a `unlimited` prop carrying that distinction, rather than
assuming "P0 mode" and "fixed-slot mode" share one indexing rule.

**2. "the intervals aren't properly specified, 50 is a number, not an interval. ... the
columns are mangled, reward tokens designation sits above the last promile column."** Both
symptoms traced to the SAME cause: `coldRecoveryFeeThresholds` has N entries but
`coldRecoveryFeeTable` has N+1 BRACKETS per position (confirmed: `UEV_CRF|FeeArray` in
`09_U_ATS.pact` enforces inner length `= l-ft + 1`) — bracket 0 is "below the first threshold,"
the last bracket (index N) is "at or above the last threshold." The header row was rendering
only `thresholds.length` `<th>`s against `thresholds.length + 1` data `<td>`s per row, so the
LAST (unlabelled) fee column visually spilled into where "reward tokens" should have started.
New `bracketLabel(thresholds, c)` renders real intervals — `< 50`, `50–100`, …, `≥ 800` — and
the header loop now iterates `cols` (derived from the actual row length), not `thresholds`, so
header and data columns can never mismatch again.

**3. "arrange text ... such that the tables are sitting at the same horizontal level."** The
Cold Recovery column's Toggle/Positions/Fee-redirection rows (three separate lines) sat ABOVE
its Elite-tier grid, pushing the grid's own start well below where the Position table on the
right began (which had only a short intro before its own table). Moved those three facts BELOW
the grid as one compact inline row (`Toggle on · Positions 7 fixed slots · Fee redirection
on`), folded into the existing "different axis" footer note — so both tables now start right
after one short intro sentence each, the SAME structural shape Phase 8h's own styling already
gave them (matching row heights, matching header convention).

**Test updates**: the one test exercising the fee table's actual numbers needed real new
fixture values (an N=1-threshold fixture can't express the real N+1-bracket shape, so the
fixture itself grew to `[8.0, 9.0, 10.0]`/`[7.0, 8.0, 9.0]` against 2 thresholds), and its
assertions now check for genuine interval strings (`"< 50"`, `"50–100"`, `"≥ 100"`) and each
position's OWN un-transposed row rather than the old (backwards) column read.

Verified clean: `tsc -p tsconfig.app.json --noEmit` (0 errors), `eslint` (0 errors, 0
warnings), the full ats-pairs + ats chain slice (80 tests, same count — one test rewritten for
the corrected axis/interval semantics rather than added), and a clean `vite build`. Full suite:
5025/5027, 2 files failed — the same two external failures as the prior run (`ScriptsPane.test.ts`,
`single-lockfile.test.ts`), unrelated to this feature. Not committed.
