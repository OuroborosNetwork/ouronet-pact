# PureV70 — the latched score names, and the ids that never came back

**3 transactions, 11 modules, 2 interface bumps, no new table, no backfill, no migration.**

> **Nothing in this round must run at a particular moment, and nothing outside it must run at
> all.** There is no `MANUAL` step, no repair and no table creation. Send 01, 02, 03 in order
> and the round is complete — the order matters only because a module may reference only modules
> already deployed.

| # | file | bytes | exec gas | what it ships |
|---|---|---:|---:|---|
| 01 | `01_deploy.pact` | 324,220 | 615,709 | **`AcquisitionFarmsVaultsTreasuriesV14`** + `AQP-FVT` — the fix — then `AQP-VCT`, `MTX-AQP` (cascade) |
| 02 | `02_deploy.pact` | 236,691 | 448,511 | `AQP-DSA`, `AQP-EVCT` (cascade), **`TalosStageTwo_ClientThreeV19`** + `TS02-C3` — the returned ids |
| 03 | `03_deploy.pact` | 324,258 | 156,577 | `AQP-INFO`, `AQP-BOOT`, `DSP`, `O-UI-FOURTEEN`, `O-UI-FIFTEEN` (all cascade) |

Every transaction is inside the 2,000,000 limit on exec **and** size. The size charge is
seventh-power in transaction size, so the three are worth reading as
`≈421K / ≈47K / ≈421K` of size charge on top of the exec column above.

---

## 1 — What was wrong

`AQP-FVT::C_IssueScoreFromLatchedTemplate` exists so that a pool owner does **not** have to work
out what kind of score a farm will admit. It reads the farm's latched template and builds the
score. Everything about the result came from the latch **except the names**, which were built by
concatenation from a caller-supplied `base-name`:

```pact
(names:[string]
    (if triplet
        [ (+ base-name "Bronze") (+ base-name "Silver") (+ base-name "Golden") ]
        [ base-name ]))
```

Owner, 2026-12-14: *"thats the idea behind the function, not a fucking string concatenator."*

**And it was oriented the wrong way round for the only triplet farm in production.** The old
`@doc` justified the suffix convention by citing a measured exemplar,
`T|AncientHoldingsBronze-zYrSXr1F0TUa|…`, and generalised from that one sample. Mainnet's
`OuroLpFarm-x_P-KU2bWWt9` latches

```
T|BronzeSnakePower--Q8MUmoWxOGW|SilverSnakePower-…|GoldenSnakePower-…
```

— a **prefix**. No `base-name` could ever have produced it, so the farm the function was written
to serve was the one farm it could never build an admissible score for. A naming convention
inferred from a single example, carried in a docstring that made it look measured.

## 2 — What it does now

The names are read off the exemplar the template names:

```pact
(exemplar:string (ref-RPS::UR_FVT-TPL|ExemplarId fvt-id))
(names:[string]
    (if triplet
        [ (UC_NameFromScoreId (ref-SCR::UR_SCR|TripletBronzeScoreId exemplar))
          (UC_NameFromScoreId (ref-SCR::UR_SCR|TripletSilverScoreId exemplar))
          (UC_NameFromScoreId (ref-SCR::UR_SCR|TripletGoldenScoreId exemplar)) ]
        [ (UC_NameFromScoreId exemplar) ]))
```

For a triplet the exemplar-id **is** the triplet-id, so the three rung ids come from AQP-SCORE's
own readers rather than from splitting the composite string — that format is AQP-SCORE's to own,
and a split here would be a second opinion about it. `UC_NameFromScoreId` strips the `-` plus the
12-character block hash `UDC_Makeid` appends; the idiom already existed at `09_U_ATS.pact:594`
and was copied rather than reinvented.

**Splitting on `-` would mangle both live shapes.** `BronzeSnakePower--Q8MUmoWxOGW` has a hash
that *starts* with a dash; `OURO-8Nh-JO8JO4F5` has one that *contains* a dash.

`base-name` is gone — from the signature, the capability, the Talos wrapper, and the
`(enforce (!= base-name ""))` that validated it. **That is what costs the two bumps.** Keeping the
parameter and ignoring it would have cost nothing to ship and left a lie in the signature, which
is the worse of the two.

Both targets were confirmed as `highest live + 1` by polling **every** version on chain, not by
counting from the repo: `AcquisitionFarmsVaultsTreasuries` V1–V13 all answer, and
`TalosStageTwo_ClientThree` V1–V18 all answer.

## 3 — The ids now come back

Until this round the core built the ids, wrote them, put the entity id in the cumulator's
`output` — and the Talos wrapper returned

```
"Built a score entity for farm {} from its latched template."
```

discarding it. A caller then had to go and *find* what it had just created. Owner: the ids
*"must be outputed, such that they can then be added to a pool and to a fvt"*.

`output` now carries, **entity first**:

| shape | `output` |
|---|---|
| triplet | `[triplet-id, bronze-id, silver-id, golden-id]` |
| single | `[score-id]` |

Position 0 is always what `AQP-FVT|C_RegisterScoreEntity` takes, for either shape. The rungs
follow it because `AQP-POOL|C_AddScore` takes **one** score, so a triplet is added to a pool rung
by rung — three calls, three ids.

The wrapper returns `[string]`. That follows the `TS02-C1` precedent — `(at 0 (at "output" ico))`
returned bare — rather than the `AQP-ANK` one, which formats ids into a sentence; a programmatic
caller should not have to parse prose.

**It is price-neutral.** `XE_CollectIgnis` bills off `cumulator-chain` and never reads `output`.

## 4 — The triplet path had no test at all, and it is the only one in production

Every pre-existing assertion builds from a **single-score** farm, whose `output` is one id before
and after this change — so none of them could see the triplet branch. `farm-mixed-scores.repl`
gains `TX-FT-TRIPLET`: three prefixed rungs, satellite boost links so **silver** is the hub as on
mainnet, admitted, latched, then built by a stranger. `<<FT-34>>`…`<<FT-40>>`.

**The fixture's first cut latched a shape production does not have, and that is worth recording
because the contract permits it.** `hub-slot` is *derived* as "the first slot whose boost-link is
`BAR`", so a triplet with **no** links answers `0` and names bronze the hub of nothing. The
builder then points slots 1 and 2 at slot 0, **manufacturing a hub relationship the exemplar
lacks** — and `<<FT-39>>`, the farm's own template comparison, **passes anyway**, because
`URC_ScoreEntityTemplateFields` does not compare the link shape.

Linking bronze and golden at silver leaves exactly one `BAR` and makes the derivation
unambiguous. **Not fixed in this round:** the ambiguity is latent, it needs an owner ruling on
whether an unlinked triplet is a legal exemplar at all, and both live farms are unambiguous.

## 5 — How the round was derived

- **Shape diff.** `_livemodules.py --diff`, against a **fresh probe** — the cached one predated
  the PureV69 mainnet send and reported 15 divergent pairs where there are 9. Only
  `AQP-FVT.UC_NameFromScoreId` is this round's.
- **Interface cascade, closed to fixpoint.** 104 interface families; no current interface names a
  superseded version. The only interface-level references to the two bumped names are their own
  self-declarations, so there is **no second-order bump** — the case V14 got wrong five times.
- **Dot-pin closure: empty.** `_dotpin.py --check` reports **zero** cross-module dot calls in
  module source, so the `::` sweep is complete and the interface cascade is the whole round.
  `--cover` confirms: *"the round contains its own closure; no module outside it dot-calls any
  module it ships."* This is the first round in the series with nothing to cover.
- **Three modules are in no deploy chain** — `AQP-INFO`, `O-UI-FOURTEEN`, `O-UI-FIFTEEN` — and
  ship as `extra`, the same three as V63 and for the same reasons.

### Two traps this round actually hit

**`DispenserV12` was emitted while already on chain.** `DSP+` is in the round because it names
both bumped interfaces, and it **co-hosts** `DispenserV12`, which PureV55 put on chain. Unpinned,
transaction 03 would have **aborted and deployed nothing** — losing `AQP-INFO`, `AQP-BOOT`,
`DSP+` and both AppReads with it. This is precisely how V62 died, on
`TalosStageTwo_ClientThreeV17`. Caught by `_liveinterfaces.py` before sending, and pinned.

**`excluded` was inherited from V63, not from V68, and the difference is load-bearing.** V68's
`excluded` carries `15_O-UI-FIFTEEN.pact` with the note *"CONFIRMED UNCHANGED for this round"* —
true of V68 and **false here**, where it names `AcquisitionFarmsVaultsTreasuriesV14` and must
ship. Inheriting the most *recent* dict would have silently dropped a cascade module.

## 6 — After it lands

```bash
python3 REPL/tools/_liveinterfaces.py --seal PureV70   # writes SHIPPED.json
python3 REPL/tools/_livemodules.py --probe             # the cache is the authority and it lags
python3 REPL/tools/_registrylive.py --record           # confirm the registry against the chain
python3 REPL/tools/_registry.py --probe                # re-probe: the 3-arg signature is now live
```

Then drop the `2026-12-v70-latched-score-names` entry from `PENDING` in `_cutround.py`.

**Until this round is sent, mainnet still has the 4-argument form**, and
`Deploy/OURONET-REGISTRY.json` says so on purpose: `_registry.py --check` reports the drift as
*"a deploy is owed, not a defect"*. Any consumer — OuronetUI's execution specs, the Pool Issuance
wizard — must check the registry rather than assume the 3-argument signature is live.

> **Round number 70 has been used once before and never shipped.** `Deploy/PureV70/` briefly held
> the coinbase round (commit `26ecde87`) and was folded into PureV69 by `a7601899`, so
> `git log -- Deploy/PureV70` shows two unrelated bodies of work. Nothing was ever sent as V70.
