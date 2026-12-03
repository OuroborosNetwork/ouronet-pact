# PureV57 — the AddRewardLink cost preview catches up with its entrypoint

**ONE transaction. One module. No interface, no table, no backfill, no price change.**

| | |
|---|---|
| transaction | `01_deploy.pact` — `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact` |
| size | 149,169 B (cap 376,000) |
| interfaces bumped | **none** |
| tables created | **none** |
| backfill steps | **none** |
| manual steps | **none** |

## What was wrong

`INFO_AQP-FVT|AddRewardLink` still took the pre-V52 shape:

```pact
(patron:string fvt-id:string reward-dptf-id:string segmentation:bool multiplet-family-id:string)
```

while the entrypoint it prices, `AQP-FVT|C_AddRewardLink`, has taken **seven** parameters since
V52:

```pact
(patron:string executor:string fvt-id:string reward-dptf-ids:[string] segmentation:bool
 multiplet-family-id:string dominance-split:bool)
```

**A DOMINANCE-SPLIT LANE COULD NOT BE PRICED AT ALL** — the one shape the V52 round existed to
add. The preview had no `dominance-split` to pass and no way to carry three tokens, and the only
lane it could describe, it described through a parameter name that had been gone for five rounds.

## Why five rounds went over the top of it

Nothing in the Pact tree compares an `INFO_` reader to the `C_` it prices. The preview is called
by **clients over the API**, never from inside the tree, so no Pact caller could disagree with it
either — the tree compiled, the gate passed, and V52 through V56 all deployed.

It was found from the UI side. `preview-resolves.test.ts` asks whether every execution spec can
price itself, and reported:

```
RegistryError: Preview AQP-INFO.INFO_AQP-FVT|AddRewardLink is missing: reward-dptf-id
```

— a parameter the entrypoint no longer has for the preview to be mapped onto.

## What did NOT change

**No price moves.** The cost is flat — `UC_IgnisPrice "AQP-FVT|C_AddRewardLink" "add-reward-link"`
reached through `URCi_AddRewardLink fvt-id []`, which never read the token and never scaled with
how many there were. `_pricesync.py` is unmoved. The signature and the summary line are the whole
change.

The summary line now **names the split**, mirroring the Talos receipt in `04_TS02-C3.pact` word
for word. The two shapes are not interchangeable, and a client that priced one believing it had
priced the other has no way to see the difference in a receipt that does not say which it was.

## Why the round is one module — measured, not hoped

- `INFO_AQP-FVT|AddRewardLink` is declared in **no interface**. `09_AQP-INFO.pact` implements
  nothing — `04b_RPSC.pact` cites it as the precedent for exactly that — so **there is no
  cascade**.
- **Nothing dot-calls AQP-INFO.** Every `AQP-INFO.` match in the tree is a comment naming
  `[6.5]_AQP-INFO.repl`.
- The dot-pin direction that does apply is the other one: AQP-INFO dot-calls `AQP-DSA`,
  `AQP-FVT`, `AQP-POOL`, `AQP-VCT`, `DPDC` and `RPS`. A redeploy **re-pins those to their current
  post-V56 hashes**, which is the state this round wants rather than one it has to repair.

## After it lands

```bash
python3 REPL/tools/_liveinterfaces.py --seal PureV57   # writes SHIPPED.json, refuses if the chain disagrees
python3 REPL/tools/_registrylive.py --record           # re-confirm the artefact against the chain
```

Then **drop the `2026-12-v57-addrewardlink-preview` entry from `PENDING` in
`REPL/tools/_cutround.py`** — a sealed round's folder is a historical artefact and must not be
re-cut.

The UI consumes this through `@ouronet/talos-registry`, so the registry must be **regenerated and
republished** after the seal before `preview-resolves.test.ts` can go green:

```bash
python3 REPL/tools/_registry.py --write       # regenerate Deploy/OURONET-REGISTRY.json
# then in _libs/ouronet-libs: bump talos-registry, tag vX.Y.Z, CI publishes via OIDC
```
