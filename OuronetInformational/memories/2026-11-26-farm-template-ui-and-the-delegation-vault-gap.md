# Farm templates in the UI, and a latch the contract fails to refuse

**Date:** 2026-11-26 · **Context:** wiring PureV44's farm-template surface and PureV45's two
queue exits into OuronetUI's aggregator manager (`VaultsMgmt.tsx`).

Everything below was **measured against mainnet**, not reasoned from source. The probe used is in
the transcript; the figures are the chain's as of this date.

---

## 1. A DELEGATION VAULT CAN BE LATCHED, AND THE TEMPLATE WILL NEVER BE CONSULTED

`FVT|C>LATCH-FARM-TEMPLATE` and `FVT|C>CLEAR-FARM-TEMPLATE` each enforce exactly one class
condition:

```pact
(enforce (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
    "Only a farm takes a template -- vaults and treasuries are single-user")
```

But the gate the template FEEDS checks **two** things, and says why in its own comment:

```pact
;; NOT AN ORDINARY FARM either -> a DELEGATION VAULT is also class 0 and has its OWN template
;; (DSA|Template + UEV_AgencyMatchesTemplate); this gate over the same membership would be a
;; second one, and fatal, since such a vault accumulates many agencies.
(if (or (!= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
        (!= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR))
    true
    …)
```

So `UEV_FarmMembershipOk` short-circuits for a delegation vault while the latch does not exclude
one. **This is not hypothetical.** Of the three live class-0 aggregators:

| id | class | `dsa-family-id` | ordinary farm? |
|---|---|---|---|
| `CustodiansVault-ps_bB-76OYCJ` | 0 | `F\|OURO-8Nh…\|AURYN-8Nh…\|ELITEAURYN-8Nh…` | **no — delegation vault** |
| `OuroLpFarm-x_P-KU2bWWt9` | 0 | `\|` | yes |
| `SilverStoaLpFarm-TauC554dYjI9` | 0 | `\|` | yes |

`INFO_AQP-FVT|LatchFarmTemplate` on `CustodiansVault` returns **123 IGNIS** and
*"Template would be taken from the single enabled member"* — with no mention that the result is
inert. After it, `URC_FvtIzLatched` answers `true` and every consumer reads "admission is now a
comparison" for a vault where admission never touches that template.

**Proposed fix (V46):** add `(enforce (= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR) …)` to both
defcaps, and the same clause to the two previews. Cheap, and it makes the latch's scope agree
with its consumer's.

**UI mitigation, shipped today:** the manager offers the control on
`aggregatorKind(fvtClass, dsaFamilyId) === "farm"`, never on `fvtClass === 0`. Pinned by
`VaultAdmin.render.test.tsx` → *"offers no template control at all on a delegation vault"*, and
negative-tested (weaken the guard to `fvtClass === 0` and that test fails).

---

## 2. EIGHT OF FOURTEEN LIVE AGGREGATORS READ `needs-backfill`

`URC_FvtMemberCountsCoherent` is false wherever `enabled + disabled != member-link-count`, and an
aggregator whose members predate `FVT|T|MemberCounts` default-reads `0/0`:

```
BloodshedTreasury         cls 2  coherent false  counters 0/0  links 1  scan 1
CodingDivisionTreasury    cls 2  coherent false  counters 0/0  links 1  scan 1
CompanySharesTreasury     cls 2  coherent false  counters 0/0  links 1  scan 1
NosferatuTreasury         cls 2  coherent false  counters 0/0  links 1  scan 1
SnakesTreasury            cls 2  coherent false  counters 0/0  links 1  scan 1
SubsidiaryTreasury        cls 2  coherent false  counters 0/0  links 5  scan 5
WonderCoachTreasury       cls 2  coherent false  counters 0/0  links 1  scan 1
VestaMinerVault           cls 1  coherent false  counters 0/0  links 1  scan 1
```

The other six are coherent. `CC_RecomputeMemberCounts` is permissionless, so **anyone** can clear
these; the backfill is one transaction each and has not been run.

All three class-0 farms are `coherent / unlatched / exactly 1 enabled` — i.e. **`must-latch`, and
latchable right now**.

---

## 3. THE LATCH TAKES **EXACTLY ONE** ENABLED MEMBER, NOT "ONE OR MORE"

```pact
(enforce (= (ref-RPS::URC_FvtEnabledMemberCount fvt-id) 1)
    "Latching takes the template from the farm's ONE enabled member: add exactly one first")
```

`farmGateState`'s `must-latch` is `enabledCount >= 1`, which is the right NAME for the state (one
enabled member is what forces a latch before a second is admitted) and the wrong test for the
BUTTON. No live farm is in the gap today and `UEV_FarmMembershipOk` keeps it that way, but a
pre-V44 membership can hold more. `latchBlockedReason` / `clearBlockedReason` in
`src/lib/aqp/farmTemplate.ts` mirror the contract's four enforces **in the contract's order**,
because a defcap stops at its first failure and the reason shown must be the reason the chain
would have given.

---

## 4. NO SOVEREIGN READER ENUMERATES A **DISABLED** MEMBER

`URH_FvtEnabledScoreEntityIdsForFvt` is the only scan over `FVT|T|ScoreEntityLink` and it carries
`(where "enabled" (= true))`. So `disabled-count` was a number the UI displayed and a row the UI
could not — and re-enabling (`C_ToggleScoreEntityLink`) was unreachable for anything already
disabled.

Recovered client-side instead: the row key is `<fvt-id>|<score-entity-id>`, so
`(keys FVT|T|ScoreEntityLink)` filtered by prefix gives the complete membership (18 rows
chain-wide today). **Split on the prefix LENGTH, never on `|`** — a triplet id contains two of
them. `fvtCode.allMemberLinks` / `useFvtAllMembers`.

If that table ever grows large the right fix is a sovereign `URH_` with the `enabled` predicate
dropped, not pagination in the client.

---

## 5. `C_RegisterScoreEntity` IS ONE DOOR WITH TWO OUTCOMES

Chain state decides, not the caller: registrant **is** the farm owner → admitted in the same
transaction; anyone else → a pending row. Confirmed by preview:
*"-> ADMITTED IMMEDIATELY (you own this farm)"*. The `if` sits **outside** the
`with-capability`, so neither branch weakens the other.

Consequence for any UI: a Register form must not promise a pending row.

---

## 6. THE LATCH PREVIEW CARRIES A WARNING WORTH SURFACING EARLIER

> *"WARNING: this exemplar carries a BOOST CLASS, so the farm will admit only BOOSTED scores. A
> pool operator cannot issue one — `C_IssueLiquidityScore` has no boost parameter, and the link
> is made against a boost class somebody else owns."*

Latching on a boosted exemplar makes a farm **un-joinable by third parties** until it is cleared
(which needs every member disabled). Both live farms' sole members should be checked for
`ScoreBoostClassLink` before anyone latches. The manager now shows this beside the candidate
exemplar, because by the time the preview renders the owner has already decided to latch.

---

## 7. PRICES, MEASURED

| preview | IGNIS (full) |
|---|---|
| `RejectScoreEntity` / `WithdrawScoreEntity` | **8** |
| `ClearFarmTemplate` | 109 |
| `LatchFarmTemplate` | 123 |
| `RecomputeMemberCounts` | 167 |
| `RegisterScoreEntity` / `AdmitScoreEntity` | 539 |

The 8-vs-539 gap is the evidence for V45's pricing argument: an exit is one blanking write, an
admission writes a member, bumps three weights and a counter.
