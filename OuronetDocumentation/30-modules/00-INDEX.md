# The modules

One page per deployed module — **105 of them** — in **deploy order**, which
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
| 56 | [`AQP-ANK`](56-aqp-ank.md) |  |
| 57 | [`AQP-SCORE`](57-aqp-score.md) |  |
| 58 | [`AQP-POOL`](58-aqp-pool.md) |  |
| 59 | [`AQP-DOM`](59-aqp-dom.md) |  |
| 60 | [`RPS`](60-rps.md) |  |
| 61 | [`AQP-RPSC`](61-aqp-rpsc.md) |  |
| 62 | [`AQP-FVT`](62-aqp-fvt.md) |  |
| 63 | [`AQP-STAKE`](63-aqp-stake.md) |  |
| 64 | [`AQP-VCT`](64-aqp-vct.md) |  |
| 65 | [`MTX-AQP`](65-mtx-aqp.md) |  |
| 66 | [`AQP-DSA`](66-aqp-dsa.md) |  |
| 67 | [`AQP-EVCT`](67-aqp-evct.md) |  |
| 68 | [`AQP-INFO`](68-aqp-info.md) |  |

## Talos — Stage 2

| | module | role |
|---:|---|---|
| 69 | [`TS02-C1`](69-ts02-c1.md) |  |
| 70 | [`TS02-C2`](70-ts02-c2.md) |  |
| 71 | [`TS02-C3`](71-ts02-c3.md) |  |
| 72 | [`TS02-DPAD`](72-ts02-dpad.md) |  |
| 73 | [`TS02-C4`](73-ts02-c4.md) |  |

## Reads — Stage 2

| | module | role |
|---:|---|---|
| 74 | [`INFO-TWO`](74-info-two.md) |  |

## Citizen

| | module | role |
|---:|---|---|
| 75 | [`AOZ`](75-aoz.md) |  |
| 76 | [`BLOODSHED-L`](76-bloodshed-l.md) |  |
| 77 | [`BLOODSHED-E`](77-bloodshed-e.md) |  |
| 78 | [`BLOODSHED-R`](78-bloodshed-r.md) |  |
| 79 | [`BLOODSHED-C`](79-bloodshed-c.md) |  |
| 80 | [`BLOODSHED-SETS`](80-bloodshed-sets.md) |  |
| 81 | [`NOSFERATU`](81-nosferatu.md) |  |
| 82 | [`KBN`](82-kbn.md) |  |
| 83 | [`AQP-BOOT`](83-aqp-boot.md) |  |
| 84 | [`DEMIPAD-SPARK`](84-demipad-spark.md) |  |
| 85 | [`DEMIPAD-SNAKES`](85-demipad-snakes.md) |  |
| 86 | [`DEMIPAD-CUSTODIANS`](86-demipad-custodians.md) |  |
| 87 | [`DEMIPAD-STOICPAY`](87-demipad-stoicpay.md) |  |
| 88 | [`STOAICO`](88-stoaico.md) |  |
| 89 | [`TS02-CPAD`](89-ts02-cpad.md) |  |
| 90 | [`DPL-UR`](90-dpl-ur.md) |  |
| 91 | [`EXPLORER`](91-explorer.md) |  |
| 92 | [`DSP`](92-dsp.md) |  |
| 93 | [`O-UI-ONE`](93-o-ui-one.md) |  |
| 94 | [`O-UI-TWO`](94-o-ui-two.md) |  |
| 95 | [`O-UI-THREE`](95-o-ui-three.md) |  |
| 96 | [`O-UI-FOUR`](96-o-ui-four.md) |  |
| 97 | [`O-UI-SEVEN`](97-o-ui-seven.md) |  |
| 98 | [`O-UI-EIGHT`](98-o-ui-eight.md) |  |
| 99 | [`O-UI-NINE`](99-o-ui-nine.md) |  |
| 100 | [`O-UI-TEN`](100-o-ui-ten.md) |  |
| 101 | [`O-UI-TWELVE`](101-o-ui-twelve.md) |  |
| 102 | [`O-UI-THIRTEEN`](102-o-ui-thirteen.md) |  |
| 103 | [`O-UI-FOURTEEN`](103-o-ui-fourteen.md) |  |
| 104 | [`O-UI-FIFTEEN`](104-o-ui-fifteen.md) |  |
| 105 | [`P-UI-ONE`](105-p-ui-one.md) |  |

## Other

| | module |
|---:|---|
| 1 | [`UNITY`](01-unity.md) |
