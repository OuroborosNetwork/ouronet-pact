# PureV43 — the second cascade

**No source changed.** This round redeploys eight modules at their **current** sources, for no
reason other than to re-resolve their **dot-call pins**.

## What broke

`AQP-FVT|CC_Collect` failed on mainnet on 2026-11-25:

```
Execution aborted, hash not blessed for module: ouronet-ns.RPS
  with hash N6hmCaeLxJbZfdbpwUayKJ30rCXo8XHkRXjamN7Pdjo
  at ouronet-ns.RPS.UR_FVT|OwnerKonto.{N6hm…}:989
```

The live RPS hash is `RFj1xmWRmx5F33Wmbejh5JvsPAY00GkpA5xxe6SR0go`. `N6hm…` is the **previous**
one. Stale RPS code was executing, reaching RPS's own tables, and Pact requires an out-of-date
module hash to be **blessed** before its code may touch those tables. The tree contains **zero
`bless` forms**, so it aborts.

## Why

A cross-module call written in **dot notation** —

```pact
(RPS.UR_FVT|OwnerKonto fvt-id)          ;; 91 sites in 04b_RPSC.pact
```

— rather than the modref `CLAUDE.md` mandates —

```pact
(ref-RPS::UR_FVT|OwnerKonto fvt-id)     ;; resolves at CALL time, immune to this
```

— **resolves to the callee at the caller's deploy time.** Redeploy the callee and the caller goes
on executing the old copy.

This is a **second deploy cascade**, independent of the interface cascade
`HOW-DEPLOY-ROUNDS-WORK.md` describes. PureV42 shipped five
modules — RPS, AQP-FVT, AQP-EVCT and two AppReads — and left behind every module that dot-calls
them:

| module | dot-calls into V42 modules |
|---|---|
| AQP-RPSC | RPS ×91 |
| AQP-VCT | RPS ×72 |
| AQP-DSA | RPS ×31 |
| MTX-AQP | RPS ×13 |
| AQP-INFO | AQP-FVT ×11, RPS ×2 |
| AQP-BOOT | AQP-FVT ×5 |

Every `URCi_` cost preview and every `INFO_` reader on the AQP surface aborted. `CC_Collect`
reaches `AQP-RPSC::URCi_*` to build its IGNIS cumulator, so the collect could not mine at all.

**V39 and V41 hid the rule by accident.** Both redeployed the whole AQP cluster — 17 and 16
modules — refreshing every pin as a side effect of being broad. V42 was the first round narrow
enough to expose it, and the narrowness was deliberate.

The planner has no notion of this cascade: the source of AQP-RPSC did not change, its signature
did not change, and `_livemodules.py --diff` reads it as **identical to the chain**. It *is*
identical. It is also wired to a module that no longer exists at that hash.

**But the repo knew.** `REPL/tools/_dotpin.py` has documented this exact failure — mechanism, both
severities, the `hash not blessed` message, the fact that the tree blesses nothing — since
**2026-10-02**, after a pinned `AQP-BOOT` → `KBN` edge wrote the wrong Arweave artwork on mainnet.
It is in the gate, and `--upgrade RPS` prints the seven affected modules with the words *"These
must be redeployed IN THE SAME ROUND, not eventually."* **It was not run.**

The gate said `dot-pin: clean` on the commit that shipped V42, and was telling the truth:
`--check` asks whether every dot **edge** is **registered**. It never asked whether the round
covered the closure, because nothing connected the registry to round planning. That connection is
what this round adds — `_dotpin.py --cover <round>`, which on V42 reports *"ships 5 module(s);
dot-pin closure needs 11"* and names all six left behind.

## Two things actively concealed it

**1. A `/local` dirtyRead does not run the blessing check.** Measured against the same chain
state in the same minute:

```
(ouronet-ns.AQP-RPSC.URCi_Control "CustodiansVault-ps_bB-76OYCJ")
    preflight=false  ->  SUCCESS
    preflight=true   ->  hash not blessed for module: ouronet-ns.RPS
```

`preflight=false` is what every simulate button and every gas estimator in OuronetUI uses. So the
ZBOM preview was green on a transaction that could never mine.

**2. A failed Pact transaction is charged its FULL declared gas limit.** The explorer read
`Gas Used / Limit = 214,317 / 214,317`, which looks like exhaustion and is simply what *every*
failure looks like — it carries no information about the cause. Two days went into the gas model
before anyone ran a preflight. For the record the gas model was exact to the gas:
`declaredGasFor(213,043)` = `213,043 + 150 + 1,066` = **214,259**, plus a 58-gas size charge =
**214,317**.

## The round

The set is a **fixpoint, not a list**, and two of the eight are second order: shipping AQP-RPSC to
fix its RPS pin makes AQP-FVT's pin to AQP-RPSC stale, and shipping AQP-FVT then makes AQP-EVCT's
pin to AQP-FVT stale. The first draft of the closure tool stopped after one pass and reported
**six** modules.

```bash
python3 REPL/tools/_dotpin.py --closure RPS,AQP-FVT          # the fixpoint, ordered
python3 REPL/tools/_dotpin.py --cover 2026-11-v43-dotcall-cascade
#   ships 8 module(s); dot-pin closure needs 8
#   ok -- the round contains its closure, and every module ships after every round
#      module it dot-calls.
```

| tx | bytes | modules |
|---|---|---|
| 01 | 46,661 | AQP-RPSC |
| 02 | 318,111 | AQP-FVT |
| 03 | 227,679 | AQP-VCT, MTX-AQP |
| 04 | 301,239 | AQP-DSA, AQP-EVCT, AQP-BOOT |
| 05 | 130,180 | AQP-INFO |

**Order is load-bearing in a way no other round's is.** A module that lands *before* a round
module it dot-calls pins the pre-round hash and is **stale on arrival** — and the deploy still
reports success, so nothing downstream will tell you. Deploy-chain order satisfies every edge
here, because the deploy chain is itself dependency-ordered, but that is checked rather than
assumed: `_dotpin.py --cover` proves the order legal against the dot graph and
`_purev43.py`'s `EXPECTED_ORDER` asserts the planner emitted it.

**Send all five, in order. Do not merge or reorder them.**

## Verified before shipping

- **All five compile against the live chain tip** — `_chainsim.py --round Deploy/PureV43`,
  2/2 real-chain batches OK.
- **The redeploy is not a no-op.** Redeploying AQP-RPSC from byte-identical source yields hash
  `EyCrb3jipaylkW4HUzWjEqYVrmS3IdNyM5QQ3v-WvT4` against the live
  `FneGdX33i3Xzf7SLRuYrNoDrbJz_k_07fOKUUhuLAJU` — the module hash covers the resolved dependency
  closure, which is both *why* the pin exists and *why* reshipping clears it.
- **It fixes the abort under the mode that exhibits it.** `preflight=true` on tx 01 followed by
  `URCi_Control` returns `{"cumulator-chain": [{"interactor": "|", "ignis": 13}], "output": []}`
  where the live chain aborts.
- **No interface is emitted.** `AcquisitionVacateV10` is co-hosted in `06_VCT.pact`, was bumped by
  V41, and is live and unchanged — confirmed with `describe-module` on chain, then pinned in
  `LIVE_INTERFACES` so it is stripped. Pact cannot upgrade an interface; emitting it would abort
  the transaction and deploy nothing.

## No post-deploy script

No schema changed, no table needs repair, no backfill. The surface does not move either — same
functions, same signatures — so `@ouronet/talos-registry` needs no republish for *this* round.
(It is still owed one from V40/V42.)

## What this round does NOT fix

The **471 dot-call sites across 46 registered (caller, callee) pairs** are still there, and every
one is a landmine for the next narrow round. `python3 REPL/tools/_dotpin.py` lists them. The real
remediation is converting them to `::` modrefs — `_dotpin.py --check` already refuses *new* ones —
and this round only clears the ones V42 tripped.
