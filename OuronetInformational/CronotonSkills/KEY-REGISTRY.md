# Key registry — which public key signs for which account

<!-- purpose: THE list to check before building a cronoton's signers[]. Every key observed in a real cronoton, its believed role, confidence, and evidence. UPDATE THIS FILE THE SAME SESSION a key's role is learned or confirmed -- see the update rule below. -->

## Why this file exists, and its one hard limit

The Hub's real signing-key material lives inside an encrypted "codex"
(`@ancientpantheon/codex`), sealed in the Hub's SQLite DB under a master key
(`lib/hub-codex-store.ts`). **Nothing in this environment can decrypt it** — there is no
plaintext file to read a pubkey→account mapping from. Every row below is therefore built from
ONE of two sources, named per row:

- **`observed`** — the key appears as a signer on a real, fired (or at least owner-reviewed)
  cronoton leg whose called function's capability names a specific account, cross-referenced
  against that account's literal value in Ouronet's own DALOS/DSP constants (plaintext Pact
  source — `1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact`, `2_CITIZEN/Stage_Z/03_DSP+.pact`). This is
  an INFERENCE from usage pattern, not a decrypt — flagged `confidence: inferred` unless a human
  has confirmed it.
- **`told`** — the owner (who holds the codex password) stated the mapping directly in
  conversation. Flagged `confidence: confirmed`.

**The update rule**: the moment either happens — a new key's role is inferred from a cronoton you
just built/observed, or the owner tells you a key's role directly — add or update the row in the
SAME session, before moving to the next task. A stale registry is worse than an empty one: it
answers confidently and wrongly. If a role changes (an account gets re-keyed), correct the row in
place and note the date, the same way `OuronetInformational/CLAUDE.md`'s own corrections are
dated inline rather than silently overwritten.

## The registry

| Public key (64-hex) | Role | Confidence | Evidence |
|---|---|---|---|
| `ca3cff28ea3c3d80a0ac2801ecab0320b7dbf6545ea0ab5b6e8dcacc72787af8` | The Hub's **gas-station signer key** — the codex key that authorizes the `DALOS.GAS_PAYER` capability. Appears ONLY in `gasPayer.gasStationSignerKey`, never in a leg's own `signers[]` list. Constant across every cronoton seen. | inferred | `StoicismRewardFlow(V2)`, `OuroMinterStageTwo(V2)` — every `gasPayer` block, both singleTxFirst and every step, both before and after the V1→V2 rewrite. |
| `0ddd486482f1c93b5440b1d8a977094da3b8509a2ac1a2d10ad14a07e4269669` | **Gasless-patron account owner** — the key behind `DALOS::GOV|DALOS|SC_NAME` (the glyph `Σ.W∇ЦwÏξБØnζΦψÕłěîбηжÛśTã∇țâĆã4ЬĚIŽȘØíÕlÛřбΩцμCšιÄиMkλ€УщшàфGřÞыÎäY8È₳BDÏÚmßOozBτòÊŸŹjПкцğ¥щóиś4h4ÑþююqςA9ÆúÛȚβжéÑψéУoЭπÄЩψďşõшżíZtZuψ4ѺËxЖψУÌбЧλüșěđΔjÈt0ΛŽZSÿΞЩŠ`). Also the owner of the **StoicismVault FVT owner-konto** glyph (`Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî` — StoicismVault's eviction-authorizing account) — one key guards both, which is normal: a DALOS account's governor can be any guard, including a keyset shared across several accounts. Present on EVERY leg of every cronoton observed so far. | inferred (role 1, the gasless patron, is near-certain: the literal glyph string in `DALOS.CAP_EnforceAccountOwnership` row-2/Case-3 calls IS `GOV|DALOS|SC_NAME`'s own value, confirmed byte-for-byte against `01_DALOS.pact`. Role 2, the vault-owner, is inferred only from this key always appearing alongside the evict leg.) | `StoicismRewardFlow` V1 singleTxFirst/step0/step2; `StoicismRewardFlowV2` singleTxFirst/step0/step1/step2; `OuroMinterStageTwoV2` singleTxFirst + every step. |
| `c2ccc05fa2eab6c6c32b01a0a110aff600bebb16392926a4cfffcb5dfb126ee9` | **DSP's own admin keyset (`GOV|SC_DSP`), resolved.** Originally flagged ambiguous between "DSP1's dispenser-ownership guard" and "`GOV|DSP_ADMIN`'s own admin keyset" (both plausible from `OuroMinterStageTwoV2`'s evidence alone, since every leg there touches a DSP1/S2-BUCKET-adjacent dispenser AND composes `GOV|DSP_ADMIN`). `IgnisDistributor` resolves it: its dispenser is `GOV|DALOS|SC_NAME`, not DSP1 or S2-BUCKET at all, yet this key is STILL required on every leg (`DSP|IGNIS-DISTRIBUTOR-RECORD`/`-SETTLE` compose `GOV|DSP_ADMIN` and nothing else) — so the requirement tracks the ADMIN role, not any particular dispenser account's ownership. | inferred, now resolved | `OuroMinterStageTwoV2` every leg; `IgnisDistributor` every leg (the dispenser-ownership reading is ruled out here, since there is no DSP1/S2-BUCKET dispenser in this flow at all). |
| `e4243cba743d86521fbd292ede863d7e866bd90e00d35e6188c38a26127d1254` | Dispenser's **payment key** — native STOA spend for the wrap leg (`LQD|C_WrapStoa`). | inferred | `StoicismRewardFlow` V1 singleTxFirst + step 0 (drain+wrap). **Dropped in V2** — V2's step 0/1 split no longer needs it in its signer list; check whether that's because the new `A_StoicismRewardFlowStepOne` wrapper internally uses a different patron/account shape, or whether it's a latent gap, before reusing this key's absence as a pattern. |
| `1b440c72007c81f3b2659067d61f95035c53a60dc2ae7a5ea8979d6b6d9fa009` | Owner of the **drain-source account `k:1b440c72007c81f3b2659067d61f95035c53a60dc2ae7a5ea8979d6b6d9fa009`** (a native `k:` account, its own pubkey). | inferred (near-certain — a `k:<pubkey>` account's own key is definitionally its owner under `keys-all`) | `StoicismRewardFlow` V1 singleTxFirst + step 0; **V2 drops the drain/wrap legs entirely** (DSP's new `A_StoicismRewardFlowStepOne` apparently sources the reward amount differently — see `WORKED-EXAMPLES.md` for what's confirmed vs. still open about this), so this key no longer appears in V2 at all. |
| `60bb284698c72e0be439b2a125dc7566408ac80a342f0f36342ba06f3897e719` | **New key, first (and only) seen in `OuroMinterStageTwoV2`.** Present on every leg alongside `0ddd4864` and `c2ccc05f`. Best guess: the `S2-BUCKET|SC_NAME` (Stage-Two dispensing bucket) account's own guard key — this is exactly the open item this project's own handoff flagged ("REPLACE-WITH-S2-BUCKET-OWNER-KEY") when the V1 cronoton was built, so whoever built V2 most likely filled in the real key here. **Not yet confirmed** — ask the owner to confirm this is S2-BUCKET's key before relying on it for a DIFFERENT cronoton that also touches S2-BUCKET. | inferred, unconfirmed | `OuroMinterStageTwoV2` singleTxFirst + every step, consistently. |
| `0ddd486482f1c93b5440b1d8a977094da3b8509a2ac1a2d10ad14a07e4269669` *(no new row — see note)* | **Confirmed sufficient for `IgnisDistributor` too, with no new key needed.** `GOV|DALOS|SC_NAME` IS the gasless-patron account this key already owns, and `CAP_EnforceAccountOwnership` auto-dispatches `UEV_SmartAccOwn` for it (via `UR_AccountType`) exactly the same way it dispatches `UEV_StandardAccOwn` for a glyph like CST1 — same key, same registry row, no new entry required. The thing that DID need discovering: `UEV_SmartAccOwn`/`UEV_StandardAccOwn` are not the only account-type gate in the tree -- `OUROBOROS.C_Compress` and `TFT`'s CLASS-0-BULK transfer path (unlike plain `C_Transfer`) BOTH refuse a smart executor/receiver outright (`UEV_EnforceAccountType ... false`), which is irrelevant to signer keys but changes which ACCOUNT a leg must route through — see `WORKED-EXAMPLES.md`'s IgnisDistributor section. | confirmed (reused) | `IgnisDistributor` singleTxFirst + every step (same universal row as every other cronoton). |
| `0ddd486482f1c93b5440b1d8a977094da3b8509a2ac1a2d10ad14a07e4269669` + `c2ccc05fa2eab6c6c32b01a0a110aff600bebb16392926a4cfffcb5dfb126ee9` *(no new row — see note)* | **Confirmed sufficient for `VestaMinter` too, with no new key needed.** VestaMinter's mint call (`A_VestaMinterRecord`) runs `DPTF\|C_Mint GASLESS-PATRON dsp1 primal-id amount false` — the executor is `GASLESS-PATRON` (= `GOV\|DALOS\|SC_NAME`, `0ddd4864`'s account) and the executee is DSP1 itself, so no account-ownership gate needs a NEW signer there. Every leg's settle call (`AA_VestaMinterLeg`) composes `DSP\|VESTA-MINTER-SETTLE`, which composes only `GOV\|DSP_ADMIN` — same admin-only shape `c2ccc05f` already covers for `IgnisDistributor`/`OuroMinterStageTwoV2`. And unlike IgnisDistributor's Autostake leg, Primal VESTA is a plain (non-core) DPTF token, so none of `OUROBOROS.C_Compress`'s or the bulk-transfer path's smart/standard-account restrictions apply — `AQP-FVT\|CC_Inject` targets a Standard Score Aggregator directly, no DSP1 relay needed for the inject itself (DSP1 only matters as the mint recipient, one step earlier). | confirmed (reused) | `VestaMinter` singleTxFirst + every step (same universal row as every other cronoton); mechanism verified against real `pact` execution in `REPL/modules/AQP-BOOT-VESTA.repl` `<<TX-BOOT-VESTAMINTER>>`. |
| `2e5ffa38bf42d216f5e5773303250c40ae4a9453cea02bbdb2ae390b0205e2b0` | Owner of **`GOV\|CST1\|SC_NAME`** — the Stage-One standard CUSTODIANS account (the ~130k OURO stockpile `CustodiansDrain` drains 1000/day out of). **Confirmed directly by the owner**, who stated the key and that it was added to the Hub's Dalos Automaton Codex, specifically *for accessing/transferring OUT of* this account. Required on `CustodiansDrain`'s inject step: `AA_CustodiansDrainStep`'s `CC_Inject` transfers money OUT of CST1, so `DALOS.CAP_EnforceAccountOwnership` runs against CST1 itself — proven the hard way in the REPL fixture (`[6.2.9]_AQP-BOOT-FULL.repl` `<<TX-BOOT-CUSTODIANS-DRAIN>>`), which failed with `Keyset failure (keys-all): [PK_CST...]` until the sandbox's own `PK_CST` alias was added to `env-sigs`. **Do NOT confuse CST1 (`GOV\|CST1\|SC_NAME`) with the Stage-Two AQP-FVT delegation vault that is also sometimes called "CustodiansVault"** — see `WORKED-EXAMPLES.md`'s CustodiansDrain section and the "Known accounts" row below. | confirmed | Owner, 2026-11-29 (CustodiansDrain spec). |

## Known accounts (for cross-referencing a NEW key against)

Keep this in sync with Ouronet source whenever a new account enters a cronoton — these are
plaintext constants, always re-derivable, never a secret:

| Account (glyph or `k:`) | Pact constant | Role |
|---|---|---|
| `Σ.W∇ЦwÏξБØnζΦψÕłěîбηжÛśTã∇țâĆã4ЬĚIŽȘØíÕlÛřбΩцμCšιÄиMkλ€УщшàфGřÞыÎäY8È₳BDÏÚmßOozBτòÊŸŹjПкцğ¥щóиś4h4ÑþююqςA9ÆúÛȚβжéÑψéУoЭπÄЩψďşõшżíZtZuψ4ѺËxЖψУÌбЧλüșěđΔjÈt0ΛŽZSÿΞЩŠ` | `DALOS::GOV|DALOS|SC_NAME` | THE gasless-patron account — the only account Case-3's ownership door ever names; also `DSP.GASLESS-PATRON`'s own value (`URC_Gassless`). |
| `Ѻ.hÜ5ĞÊÜεŞΓõè1Ă₳äàÄìãÓЦφLÕзЯŮμĞ₿мK6àŘуVćχδдзηφыβэÎχUHRêγBğΛ∇VŒižďЬШ£îOÜøE4ÖFSõЩЩAłκè1ččΨΦŻЖэч6Iчη₱ØćнúŒψУćÀyпãЗцÚäδÏÍtςřïçγț6γÎęôigFzÝûηы₿ÏЬüБэΞčмŃт₳ŘчjζsŠȚHъĘïЦ0` | `DSP::GOV|DSP1|SC_NAME` | Stage-1 standard dispenser (`DSP1`). Also the literal "dispenser" bound in `StoicismRewardFlow`. |
| `Σ.i₿čУÕнЩťÛБoÛțmbюØДбgΣÞvhÉDτĞШU€ΛρÉycÇŒιЫWвфÓìÙõЙȚcąÅγXμSЛdăœρΣЫœąЛз4ěìvŹ₱OßeЛåγЬÿ5цůăÑœдżÛöÃŁτTĆĚŤйO9лцìŒUμvŤxBãĘΠÒÁõЪЖÌțȚeв¢jþψHtΣŹõÒqúΠğďßżpш2t3Şëχμι3DciüÏγλM` | `DSP::GOV|DSP-S2|SC_NAME` / `S2-BUCKET\|SC_NAME` | Stage-2 dedicated OURO emission bucket. Holds the whole daily OURO mint between `A_OuroMinterStageTwo_Mint` and distribution. |
| `Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî` | — | StoicismVault's owner-konto (only the FVT owner may evict). |
| `Ѻ.ъΦĞρλξäFφVПÉЫÍЬÙGěЭыц¥ĄïsKзŤ8£ΞδĚãlÍŃÝþáΩĘΞȘĎĄЛδůÖîĎĄΠДÈrЪqyςkѺδKłĄρțØänÀŚxчtÍςÃΩ₳9ť7ÇяŠΛδÓdťЗΞŻÛπΩ∇цжuлiØłÛáYπOкæáYoùχmŒуŞËЛΞьPĘáÛÝaBÑБžя₳țςhrĚë₱dÑLÞЛεñeîÓУłëΦ` | `DALOS::GOV|DHV1|SC_NAME` | Demiourgos Treasury (direct-transfer target, OURO Stage Two bucket B). |
| `Ѻ.Щę7ãŽÓλ4ěПîЭđЮЫAďбQOχnиИДχѺNŽł6ПžιéИąĞuπЙůÞ1ęrПΔżæÍžăζàïαŮŘDzΘ€ЦBGÝŁЭЭςșúÜđŻõËŻκΩÎzŁÇÉΠмłÔÝÖθσ7₱в£μŻzéΘÚĂИüyćťξюWc2И7кςαTnÿЩE3MVTÀεPβafÖôoъBσÂбýжõÞ7ßzŁŞε0âłXâÃЛ` | `DSP::GOV|CST1|SC_NAME` (`CST1\|SC_NAME`) | Stage-One standard CUSTODIANS account — `OuroMinterStageOne`'s validators share stockpiles here (~130k OURO, confirmed byte-for-byte against the owner's glyph). Owned by `2e5ffa38...` above. **NOT the same entity as the string `"CustodiansVault"`** used as the Stage-Two AQP-FVT delegation-vault lookup key (`UDC_Makeid "CustodiansVault"` inside `UDC_EmissionLegs`/the OURO emission's own CUSTODIANS leg) — two different things share a human-readable name; this row is the Stage-One ACCOUNT, the other is a Stage-Two VAULT ENTITY. |

## How to resolve an ambiguous or missing row

1. **Ask the owner directly** — fastest, and converts an `inferred` row to `confirmed`.
2. **Cross-reference a NEW cronoton leg** — if a future cronoton calls a function whose capability
   is documented (in the Pact `@doc` or the function body) as requiring ownership of a SPECIFIC
   named account, and that leg's signer list is small, the new signer is likely that account's
   key by elimination — but write it up as `inferred` and say which leg/function the inference
   came from, exactly like every row above.
3. **Never guess silently.** If a cronoton needs a signer for an account with no row here and
   neither method above resolves it, say so to the owner and leave the signer slot as an open
   item (as this project's own `OuroMinterStageTwo.json` draft did with
   `"REPLACE-WITH-S2-BUCKET-OWNER-KEY"` placeholders) rather than reusing an unrelated key that
   happens to be in the registry.
