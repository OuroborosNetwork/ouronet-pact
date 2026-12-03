# PureV59 — the delegation guard, this time with the fix in it

**7 transactions, 10 modules. No interface bump, no table, no backfill.**

## Why this round exists

**PureV58 deployed the dot-pin closure and left both seed modules out.** `_dotpin.py --closure
RPS,AQP-DOM` ends with a list headed *"8 file(s) are NOT in the seed and must be added"* — those
eight are the **callers**. They went into the round; `04_RPS.pact` and `03b_DOM.pact`, the two
modules the round existed to change, never did.

So V58 shipped eight modules that dot-call RPS, and not RPS. It changed nothing.

**Every offline check passed**, and that is the lesson:

| check | what it asked | why it passed |
|---|---|---|
| `_deploybundle.py --check` | does `Deploy/` match what the round declares? | declared 8, emitted 8 |
| `_cutround.py --check-pending` | does the folder match the generator? | same 8 |
| `_delegationguard.py` | is the source correct? | yes — the source was fixed |
| `_liveinterfaces.py --seal` | are the round's modules live? | all 8 were |

Each asked **"is this round self-consistent?"** None asked **"does this round carry the work?"**
The seal could not have caught it: V58 bumps no interface, so it had nothing independent to probe
and fell back to the round's own module list — the list that was wrong. **A seal derived from the
round can only confirm the round agrees with itself.**

## The fix (unchanged from V58's README)

`RPS::URC_ProjectedIndexAdvance` handed `UR_FVT-SEL|Swpair` to `URC_MemberLevel2Weight` inline. A
delegation member has no swpair — the reader answers the `|` sentinel — so the call aborted the
whole read:

```
No value found in table ouronet-ns.SWP_SWP|Pairs for key: |
```

It now routes through `URC_MemberFarmWeight`, which **is** that branch. `URC_LiveClaimable` calls
it on every farm leg, so this took out `AQP-EVCT::URHC_BuildEvictPlans` and every claimable figure
the UI reads, for `CustodiansVault-ps_bB-76OYCJ` — a class-0 farm whose five members are all
delegations. It was also a **partition bug**: `S` is a fold over `URC_MemberFarmWeight`, so a
numerator from a different expression stops member slices summing to the injected amount.

## The eight go again, and that is the cost

V58 redeployed them pinning the **pre-fix** RPS hash. Redeploying RPS now makes them stale a
second time — a dot call resolves at the **caller's** deploy time. Order within this round is load
order (RPS and AQP-DOM first, callers after); the deploy chain already is that order.

## ⚠ VERIFY ON CHAIN BEFORE SEALING

```bash
curl -s -X POST https://pythia.ancientholdings.eu/stoachain/read \
  -H "Sec-Fetch-Site: same-origin" \
  -d '{"chainId":0,"code":"(length (ouronet-ns.AQP-EVCT.URHC_BuildEvictPlans \"CustodiansVault-ps_bB-76OYCJ\"))"}'
```

- **before V59** → `"No value found in table ouronet-ns.SWP_SWP|Pairs for key: |"`
- **after V59** → a number (the leg count, possibly `0`)

A number means RPS carries the fix. **The abort means the round did not land — do not seal it.**

**There is no offline substitute, and it is worth knowing why.** Pact strips comments on deploy,
so the cached `chars` is far shorter than the tree's and cannot be compared (66 modules read as
"changed" when tried). Signatures are unchanged because only a function **body** moved. Nothing
local can tell this round landed. The chain can, in one call — which is how V58's failure was
found, minutes after it was sealed.

## After it lands

```bash
python3 REPL/tools/_liveinterfaces.py --seal PureV59   # ZERO interfaces is correct here
python3 REPL/tools/_registrylive.py --record
```

Then drop `2026-12-v59-delegation-guard-seeds` from `PENDING` in `REPL/tools/_cutround.py`.
No registry republish — no entrypoint signature changed.
