# Captured vs Total quintessence, and where an agency's lifecycle verbs live

2026-12-05. Owner ruling + two UI changes. **No deploy** — every reader involved was
already live and already decoded.

## 1. The two quintessence quantities, and the names they now carry

Owner: *"the Base Quintessence is what determines the captured units, and the total
Quintessence … would be what the score is split by."*

Confirmed in source and against mainnet. The pair is two functions in `08_DSA.pact`,
whose own `@doc` already states the rule:

| | function | sums | decides |
|---|---|---|---|
| **Captured** | `URC_AgencyQuintessence` | `total-base-score` | how many capture UNITS the agency HAS (also the open gate and the admission cap) |
| **Total** | `URC_ScoreEntityDebTotal` | `total-deb-score` | how the arriving reward is SPLIT |

`deb-score = (base + boost) x Elite-DEB` (`02_SCORE.pact`, M3 block) — the three live as
SEPARATE COLUMNS on `SCR|T|Score`, which is why a boost cannot leak into the unit count.

**A boost raises the second and not the first** — a bigger slice, never a bigger pie. That
is also why dilution falls when anyone in the agency carries one: more score to share
among, no extra unit to share out.

**Measured on mainnet, all five CustodiansVault agencies, every one carrying the +5% OG
anchor:**

| agency | captured | total | units from captured | units from total |
|---|---|---|---|---|
| AncientHoldings | 401,249 | 421,123.95 | **20** | **21** |
| AProfitableStake… | 154,270 | 161,983.50 | 7 | 8 |
| MikkiMouse | 152,549 | 160,176.45 | 7 | 8 |
| MultiMarketTranz | 40,008 | 42,008.40 | 2 | 2 |
| DhVision | 23,166 | 24,324.30 | 1 | 1 |

Three of five differ by a WHOLE UNIT. A UI showing one number called "score" is wrong on
the majority of live agencies — which is the concrete answer to "why two metrics".

**The vocabulary is now `captured` / `total` on all three screens that print the pair** —
the delegator's agency list, `AgencyFacts`, `MyAgencies` and the vault owner's
`DelegationMgmt`. The data and the chain keep `base` / `deb`, where they are precise; what
was wrong was shipping the internal names to a delegator, for whom "deb" is not a word.

## 2. Close and Vacate belong on the management page

Owner: *"the Client Agencies View has buttons like Close my agency and Vacate my agency.
This is something that should exist in the management page."*

`MyAgencies.tsx` carried a note saying all four lifecycle verbs were at the farm *"because
each needs that farm's open gate and your collateral ladder in front of you."* **That was
true of one of the three.** `REOPEN_AGENCY` carries `stake-nonces` + `stake-amounts`, so it
genuinely needs the picker, the per-nonce ceilings and the terminal gate — the whole of
`AgencyGate`, and rebuilding it is the "two individual code blocks" the owner ruled against
on 2026-11-23. `CLOSE_AGENCY`'s fields are `[PATRON, EXECUTOR, VAULT, AGENCY]` and nothing
else; vacate takes no fields and only navigates. One sentence was carrying the strictest
case's constraint onto the two that do not share it.

**Both specs already declared `LOC("My agency", …)`** — this screen — while rendering only
on the client tab. The registry's own location field disagreed with where the buttons were.

**They are now REMOVED from the client tab, not duplicated.** `AgencyGate`'s three-state
machine (issue / close / reopen) became two; when an operator's agency is open there is no
action bar at all, and the "Your agency here" line carries a forwarding address instead. A
button that moves without one is indistinguishable from a button that was deleted.

**What was actually missing was a FACT, not a button.** `URH_DSA|AgenciesOfOperator`
`select`s five columns and `closed` is not one of them, so an operator's row could not tell
a running agency from a wound-down one — and offering "close" on something already closed
builds a transaction the chain refuses. New batched read `delegationCode.agencyLifecycle`
supplies `closed` + the collateral `floor` for the whole cross-vault list in ONE call, off
`UR_DSA-AGN|Closed` and `UR_AQP|PoolDelegationFloor`, both already live.

**Watch out:** `UR_DSA-AGN|Closed` is `try {}` + `contains`, so a MISSING agency row also
answers `false`. It is safe here only because every row comes from the agency table itself.
Do not use it as an existence check.

## 2b. The agency name was never read from chain

Owner, same day: *"The agency must be wired on the UI with their admin name, i changed the
name … and still appears as such."*

**`URC_15|Agency` returns NO name.** Every delegated screen derived one from the triplet's
shared stem (`agencyName` in `delegationChain.ts`) — a FALLBACK being used as the answer.
The chain resolves three layers outermost-first and the first two were invisible:

    admin-name  (the VAULT OWNER's override)  ->  display-name  (the OPERATOR's own)  ->  stem

`URC_AgencyDisplayName` IS that precedence, on chain. Measured on mainnet: CustodiansVault's
`AProfitableStakeTheLowestFeeEver` carries `admin-name: "MythicUnicorn"` — set by the owner,
displayed nowhere. **A rename that nothing displays is a feature that silently does nothing.**

It answers BAR when neither layer is set, because the stem is a CLIENT derivation the
contract cannot perform. So the join has two halves owned by different sides and either
alone is wrong — `displayAgencyName(resolved, tripletId)` is the one place it exists.

Carried on the SAME `agencyOverlay` read as `closed`/`floor` (renamed from
`agencyLifecycle`), so there is one definition of what an agency is called rather than a
per-screen derivation. The client tab reads the UNION of the entered vault's agencies and
every agency the caller has delegated to — scoping it to the vault would have left "My
delegations" on the stem while the list beside it showed the real name: the same agency,
two names, which is worse than one wrong name.

`myAgency` returns BOTH layers on purpose. Show `resolved`; mention `display-name` when the
two disagree, because on the one screen that belongs to the operator, "your label has been
overridden" is a thing they are entitled to see.

Also fixed there: the old fallback was `stripId(tripletId)`, which cuts at the first `-` and
rendered the literal `T|AncientHoldingsBronze` — a triplet id with its tail lopped off.

## 2c. OWNER RULING — the stem is derived ON CHAIN

*"the pact code had to be made to return the original name if no admin name is set."*

This REVERSES a documented decision. `URC_AgencyDisplayName`'s own docstring said:

> LAYER 3 IS RETURNED AS BAR AND DERIVED BY THE CALLER, which is not a gap. [...]
> Re-deriving it here would put a string parser on chain, charge gas for it on every read,
> and create a SECOND definition of the stem that could disagree with the one already
> rendering.

**Both halves failed in practice.** The reader answered BAR 4 times in 5, so no client could
distinguish "no name is set" from "this reader does not answer that" — every one derived
unconditionally and never consulted the two layers the chain owns. The result was the exact
failure the three layers exist to prevent. And the two-definitions risk was BACKWARDS:
leaving layer 3 to the caller is what guarantees one definition PER CLIENT. A reader that
always answers is a reader a client needs no fallback for.

**The derivation**: split the entity id on `|`, drop the `T` marker, take each rung's segment
before its FIRST `-` (so a suffix containing dashes — `..-PV-YYaQGt-UF` — is harmless), and
return the LONGEST COMMON PREFIX. Single scores need no branch: the one-element fold is the
identity. No shared stem returns the ENTITY ID, not a guess.

**It is INLINE in `URC_AgencyDisplayName`, with no new `defun`, and that is deliberate.** A
named `UC_` would belong on the interface by the repo's default rule; `DsaV10` is LIVE, so
declaring it means `DsaV11` and redeploying its four consumers (`09_AQP-INFO`, `04_TS02-C3`,
`04_AQP-BOOT`, `15_O-UI-FIFTEEN`) to publish a helper with exactly one caller, forever.
Inlining keeps the signature identical, so **DSA ships alone** — one module, one transaction,
no interface change, no cascade. Confirmed by diffing the deployed module against the repo:
identical `defun`/`defcap` name sets, only the body differs.

**Pact notes.** `str-to-list` + `zip` gives the per-character match list; Pact has no
`take-while`, so the leading-match count is a `fold` carrying `{"n", "stop"}`. Verified
against mainnet BEFORE being written, all five shapes, then pinned in the REPL as
`<<V60-03>>` A-NAME-2/2a/2b/2c.

**The REPL assertion that had to change is the evidence.** `<<V60-03>>` read
`expect "nothing set -> BAR, the caller derives the stem"` — it PINNED the broken contract,
and described the breakage as the design.

## 3. A test guard that could not see its own blind spot

`src/__tests__/ariadne-coverage.test.ts`'s `openingTag` scans a `<CoreZoneHeader …>` tag
character by character and treats `'` as a quote opener. **One apostrophe in English prose
inside a `{/* … */}` comment** ("the operator's next question") opens a string that never
closes; the scan runs to EOF and throws `unterminated <CoreZoneHeader`. The error names the
component, so it reads as malformed JSX — while the file compiles, typechecks and renders
perfectly.

Fixed by skipping comment spans whole, which is correct rather than convenient: a comment
cannot contain a prop, so nothing the test looks for is lost. Negative-tested — removing a
real `detail=` still fails the guard.

## Unrelated, and worth knowing

The full UI suite is **338 files / 5,416 tests**, matching the on-disk file list exactly.
Earlier runs reported **339 / 5,418**; the extra file was a vitest cache entry for a deleted
`__tmp_ledger_screenshot.test.tsx` that was never git-tracked. Two phantom tests.
