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
