# Glossary

> **This page is GENERATED.** Edit `REPL/tools/_docsref.py`, never this file — the
> gate regenerates it and diffs the result. It carries no prose for that reason.

Every function prefix the tree actually uses, with what the name **promises**.

The prefix is not decoration. It is the subject of the structural checks described in
`../60-methodology/02-semi-self-auditing.md` — *"does any function claiming to be pure
read a table?"* has a mechanical answer only because the claim is in the name.

Counts are of definitions in the tree, interface declarations included.

| prefix | uses | what it promises |
|---|---:|---|
| `UR_` | 1,608 | reads one row or field by key |
| `C_` | 1,567 | client entry — builds the bill; reachable only through Talos |
| `URC_` | 979 | reads and derives; no `enforce` |
| `UEV_` | 729 | reads and `enforce`s; failure aborts the transaction |
| `URCi_` | 704 | **cost reader** — the single source both billing and the preview call |
| `INFO_` | 681 | operation preview returning a client-facing cost and description |
| `A_` | 600 | admin-key mutation |
| `UC_` | 597 | pure compute on arguments only — no table reads, no `enforce` |
| `XI_` | 434 | internal write, this module only, under a capability |
| `XE_` | 408 | entry point for other modules only |
| `UDC_` | 359 | data construction — a named constructor for an object |
| `CT_` | 282 | a constant, exposed as a function |
| `URH_` | 215 | **scan** — walks a table. Off the execution path; cost grows with data |
| `GOV|` | 167 | governance — keysets and protocol constants |
| `P|` | 127 | policy — inter-module authorisation |
| `CC_` | 126 | client entry that reaches a **scan** |
| `WU_` | 88 | write — update |
| `UCk_` | 72 | **key builder** — composes a table's composite row key. Pure; returns a string, not a table |
| `XB_` | 64 | callable both internally and externally |
| `SC_` | 54 | smart-contract account name — a constant, exposed as a function |
| `URHC_` | 46 | scan and derive. Off the execution path |
| `UCv_` | 44 | `UC_` whose `enforce` is intrinsic to its own computation |
| `CAP_` | 44 | account-ownership enforcement |
| `URCv_` | 42 | `URC_` with an intrinsic guard |
| `Cp_` | 38 | client multi-transaction recipe, no scan |
| `WW_` | 30 | write — upsert |
| `URCx_` | 27 | `URC_` auxiliary |
| `CCp_` | 26 | client recipe that reaches a scan |
| `WI_` | 25 | write — insert |
| `AA_` | 23 | admin mutation that reaches a **scan** |
| `AU_` | 22 | admin utility |
| `UCx_` | 15 | pure-compute auxiliary — a helper factored out of a `UC_` |
| `XIv_` | 13 | internal write with an intrinsic guard |
| `XBv_` | 10 | `XB_` with an intrinsic guard |
| `UDCx_` | 9 | constructor auxiliary |
| `URv_` | 8 | `UR_` with an intrinsic guard |
| `Ap_` | 7 | admin multi-transaction recipe |
| `REPL_` | 6 | **test fixture only.** Bootstrap helpers that exist for the harness. Present in the repository and, where a module has been redeployed since, absent from the chain — which is why the module pages compare the two |
| `URU_` | 4 | version-upgrade read, admin only |
| `AAp_` | 2 | admin recipe that reaches a scan |
| `AUx_` | 1 | admin-utility auxiliary |
| `URCix_` | 1 | cost-reader auxiliary |

## Used but not defined here

These appear in the tree and carry no entry above. That is a gap in this
glossary, not in the code — it is printed rather than hidden, because a
glossary that silently omits what it cannot explain is worse than a short one.

`MD_`

## Sentinels and conventions

| | |
|---|---|
| `"\|"` | **unset**. Never an empty string or list. Code testing for emptiness gets the wrong answer; code passing it onward uses it as a table key, which fails uncatchably. |
| a doubled prefix (`CC_`, `AA_`) | the function can reach a **scan** somewhere in its call tree, at any depth. Cost grows with data. |
| `V\|` `Z\|` `H\|` `F\|` `R\|` `E\|` | derived-token prefixes: vested, sleeping, hibernating, frozen, reserved, equity. |
| `S\|` `W\|` `P\|` | swap-pool kinds: stable, weighted, plain constant product. |
| 162 characters | the length of an Ouronet account. **287 bytes** — most of the alphabet is outside ASCII. |
