# The modules

One page per deployed module — **98 of them** — in **deploy order**, which
is also dependency order: a module may only call what is already deployed, so reading
downward is reading foundations first.

Each page carries a generated enumeration (schemas, tables, capabilities, functions
grouped by prefix, client entrypoints) and hand-written prose (what it is for, where it
sits, what has bitten people). The enumeration is re-rendered from the chain; the prose
is not touched by that.

## Utilities

| | module | role |
|---:|---|---|
| 2 | [`U|CT`](02-u-ct.md) |  |
| 3 | [`U|G`](03-u-g.md) |  |
| 4 | [`U|ST`](04-u-st.md) |  |
| 5 | [`U|RS`](05-u-rs.md) |  |
| 6 | [`U|LST`](06-u-lst.md) |  |
| 7 | [`U|INT`](07-u-int.md) |  |
| 8 | [`U|DEC`](08-u-dec.md) |  |
| 9 | [`U|DALOS`](09-u-dalos.md) |  |
| 10 | [`U|ATS`](10-u-ats.md) |  |
| 11 | [`U|DPTF`](11-u-dptf.md) |  |
| 12 | [`U|VST`](12-u-vst.md) |  |
| 13 | [`U|SWP`](13-u-swp.md) |  |
| 14 | [`U|BFS`](14-u-bfs.md) |  |

## Core — Stage 1

| | module | role |
|---:|---|---|
| 15 | [`DALOS`](15-dalos.md) |  |
| 16 | [`IGNIS`](16-ignis.md) |  |
| 17 | [`BRD`](17-brd.md) |  |
| 18 | [`DPTF`](18-dptf.md) |  |
| 19 | [`DPOF`](19-dpof.md) |  |
| 20 | [`ELITE`](20-elite.md) |  |
| 21 | [`ATS`](21-ats.md) |  |
| 22 | [`TFT`](22-tft.md) |  |
| 23 | [`ATSU`](23-atsu.md) |  |
| 24 | [`VST`](24-vst.md) |  |
| 25 | [`LIQUID`](25-liquid.md) |  |
| 26 | [`OUROBOROS`](26-ouroboros.md) |  |
| 27 | [`SWPT`](27-swpt.md) |  |
| 28 | [`SWP`](28-swp.md) |  |
| 29 | [`SWPI`](29-swpi.md) |  |
| 30 | [`SWPL`](30-swpl.md) |  |
| 31 | [`SWPLC`](31-swplc.md) |  |
| 32 | [`SWPU`](32-swpu.md) |  |
| 33 | [`MTX-SWP`](33-mtx-swp.md) |  |
| 34 | [`CODEX`](34-codex.md) |  |
| 35 | [`PYTHIA`](35-pythia.md) |  |

## Talos — Stage 1

| | module | role |
|---:|---|---|
| 36 | [`TS01-A`](36-ts01-a.md) |  |
| 37 | [`TS01-C1`](37-ts01-c1.md) |  |
| 38 | [`TS01-C2`](38-ts01-c2.md) |  |
| 39 | [`TS01-C3`](39-ts01-c3.md) |  |
| 40 | [`TS01-CP`](40-ts01-cp.md) |  |
| 41 | [`TS01-C4`](41-ts01-c4.md) |  |

## Reads — Stage 1

| | module | role |
|---:|---|---|
| 42 | [`INFO-ZERO`](42-info-zero.md) |  |
| 43 | [`INFO-ONE`](43-info-one.md) |  |

## Core — Stage 2

| | module | role |
|---:|---|---|
| 44 | [`DPDC-UDC`](44-dpdc-udc.md) |  |
| 45 | [`DPDC`](45-dpdc.md) |  |
| 46 | [`DPDC-C`](46-dpdc-c.md) |  |
| 47 | [`DPDC-I`](47-dpdc-i.md) |  |
| 48 | [`DPDC-R`](48-dpdc-r.md) |  |
| 49 | [`DPDC-MNG`](49-dpdc-mng.md) |  |
| 50 | [`DPDC-T`](50-dpdc-t.md) |  |
| 51 | [`DPDC-S`](51-dpdc-s.md) |  |
| 52 | [`DPDC-F`](52-dpdc-f.md) |  |
| 53 | [`DPDC-N`](53-dpdc-n.md) |  |
| 54 | [`EQUITY`](54-equity.md) |  |
| 55 | [`DEMIPAD`](55-demipad.md) |  |
| 56 | [`AQP-SCORE`](56-aqp-score.md) | scoring |
| 57 | [`AQP-POOL`](57-aqp-pool.md) | the pools |
| 58 | [`RPS`](58-rps.md) | the reward engine |
| 59 | [`AQP-RPSC`](59-aqp-rpsc.md) |  |
| 60 | [`AQP-FVT`](60-aqp-fvt.md) |  |
| 61 | [`AQP-VCT`](61-aqp-vct.md) |  |
| 62 | [`MTX-AQP`](62-mtx-aqp.md) |  |
| 63 | [`AQP-DSA`](63-aqp-dsa.md) |  |
| 64 | [`AQP-EVCT`](64-aqp-evct.md) |  |
| 65 | [`AQP-INFO`](65-aqp-info.md) |  |

## Talos — Stage 2

| | module | role |
|---:|---|---|
| 66 | [`TS02-C1`](66-ts02-c1.md) |  |
| 67 | [`TS02-C2`](67-ts02-c2.md) |  |
| 68 | [`TS02-C3`](68-ts02-c3.md) |  |
| 69 | [`TS02-DPAD`](69-ts02-dpad.md) |  |

## Reads — Stage 2

| | module | role |
|---:|---|---|
| 70 | [`INFO-TWO`](70-info-two.md) |  |

## Citizen

| | module | role |
|---:|---|---|
| 71 | [`BLOODSHED-L`](71-bloodshed-l.md) |  |
| 72 | [`BLOODSHED-E`](72-bloodshed-e.md) |  |
| 73 | [`BLOODSHED-R`](73-bloodshed-r.md) |  |
| 74 | [`BLOODSHED-C`](74-bloodshed-c.md) |  |
| 75 | [`BLOODSHED-SETS`](75-bloodshed-sets.md) |  |
| 76 | [`NOSFERATU`](76-nosferatu.md) |  |
| 77 | [`KBN`](77-kbn.md) |  |
| 78 | [`DEMIPAD-SPARK`](78-demipad-spark.md) | the Spark sale |
| 79 | [`DEMIPAD-SNAKES`](79-demipad-snakes.md) | the Snakes sale |
| 80 | [`DEMIPAD-CUSTODIANS`](80-demipad-custodians.md) | the Custodians sale |
| 81 | [`DEMIPAD-STOICPAY`](81-demipad-stoicpay.md) | the StoicPay sale |
| 82 | [`STOAICO`](82-stoaico.md) | the distribution vault |
| 83 | [`TS02-CPAD`](83-ts02-cpad.md) | the citizen launchpad orchestration |
| 84 | [`DPL-UR`](84-dpl-ur.md) | an emptied read module |
| 85 | [`EXPLORER`](85-explorer.md) | block-explorer reads |
| 86 | [`DSP`](86-dsp.md) | the dispenser automaton |
| 87 | [`O-UI-ONE`](87-o-ui-one.md) | the dashboard header |
| 88 | [`O-UI-TWO`](88-o-ui-two.md) | dashboard reads |
| 89 | [`O-UI-THREE`](89-o-ui-three.md) | account standing and recovery |
| 90 | [`O-UI-FOUR`](90-o-ui-four.md) | distribution-vault reads |
| 91 | [`O-UI-SEVEN`](91-o-ui-seven.md) | account reads |
| 92 | [`O-UI-EIGHT`](92-o-ui-eight.md) | true-fungible reads |
| 93 | [`O-UI-NINE`](93-o-ui-nine.md) | orto-fungible reads |
| 94 | [`O-UI-TEN`](94-o-ui-ten.md) | collectable reads |
| 95 | [`O-UI-TWELVE`](95-o-ui-twelve.md) | pool reads |
| 96 | [`O-UI-THIRTEEN`](96-o-ui-thirteen.md) |  |
| 97 | [`O-UI-FOURTEEN`](97-o-ui-fourteen.md) |  |
| 98 | [`P-UI-ONE`](98-p-ui-one.md) |  |

## Other

| | module |
|---:|---|
| 1 | [`UNITY`](01-unity.md) |
