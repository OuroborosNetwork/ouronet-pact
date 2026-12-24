# Cost preview — what to show a user before they sign

How to obtain the price of an operation, what the returned object actually contains, and the
four ways a client can display a confidently wrong number.

Measured against mainnet and the consumer registry on 2026-09-27. Figures were read from
`Deploy/OURONET-REGISTRY.json` or returned by a live `/local` call; none is remembered.

---

## 0. Why you cannot compute this yourself

An Ouronet price is not a constant you can look up and multiply. It is a multi-leg computation
over live state — tier discounts, fee toggles, per-pool settings, route length — assembled by
`URCi_` cost readers inside the contracts. `DPTF|C_ClearDispo` is priced by a five-leg
concatenation that exists nowhere outside its reader.

So the only honest way to show a cost is to **ask the chain**, through the `INFO_` reader paired
with the operation. The registry carries **483** of them, paired with **470 of the 488** client
entrypoints.

**EIGHTEEN ARE UNPAIRED, AND SEVENTEEN OF THEM ARE A DECISION RATHER THAN A GAP (PureV80).**
That distinction is the whole of this section's rule, so it has to be made before the number is
read. `TS02-C4`, the Elite-Auryn orchestrator, carries sixteen doors that are each the EXACT
twin of an op that already exists and is already previewed -- `ELITE|C_Transfer` against
`DPTF|C_Transfer`, `ELITE|C_Coil` against `ATS|C_Coil` -- plus `ELITE|C_ResettleScores`, which
has no twin and collects nothing at all. Generic and twin call the SAME unmodified core
function and are separated only by an id guard, so the twin's quote IS the quote, and the
resettle leg the orchestrated door adds collects **no IGNIS**.

Owner ruling, 2026-12-24: *"The info previews are the same for the elite-auryn functions, so
they dont need to be built."* Writing sixteen readers that each duplicate an existing one would
be sixteen more things to keep in agreement with a figure that is identical by construction --
and each a place for the two to drift apart.

**SO A CONSUMER MUST STILL CHECK `.preview` FIRST**, and when it is absent for one of these,
read the GENERIC twin's. That is a real obligation, not a footnote: the same code path that
would render a cost renders nothing, and a client that assumes the preview exists shows an
empty cost zone on the Elite door only.

**THE EIGHTEENTH IS THE GENUINE GAP**, and it is the survivor of every round below:
`AQP-FVT|C_IssueScoreFromLatchedTemplate`, unpaired since PureV63. **One** was unpaired before
V80, and the history of how that number moved is kept below because it is the evidence that
this figure is a measurement rather than a property.

**IT WAS ONCE TWO, AND THE SECOND WAS A NAMING MISTAKE.** For a stretch
after PureV71 this read TWO, and the second was never a missing reader at all --
`AQP-FVT|CC_InjectCurrent` shipped WITH a preview that answered correctly on chain, but the
registry pairs BY NAME and the reader was called `INFO_AQP-FVT|LightInject`. The entrypoint had
been renamed late in the round (`_heavy.py` refused the original `C_` prefix) and the `INFO_` did
not move with it, so a preview that existed, was correct and was reachable read as absent.
PureV72 renamed it; `_registry.py --probe` on 2026-12-19 read
`AQP-INFO.INFO_AQP-FVT|InjectCurrent` off the chain and the pair formed.

**AND THE DELAY IN NOTICING IS THE MORE USEFUL PART OF THE STORY.** The round shipped well
before this figure moved. `Deploy/OURONET-REGISTRY.json` is generated from the CHAIN, but both
guards on it compare it to a COPY OF ITSELF -- so after the deploy the artefact stayed as
generated, every guard reported "in sync", and everything derived from it, this chapter
included, went on agreeing with itself about the OLD surface. The figure did not go stale when
the chain moved; it went stale and said nothing until somebody ran the probe. Re-probing did not
cause this drift, it REVEALED it, which is exactly why `_registrylive.py --record` prints a DATE
rather than a verdict: the question a reader needs answered is not "does the artefact agree with
itself" but "when was it last confirmed against mainnet".

**ONE IS UNPAIRED AGAIN, as of PureV63, and the claim below is kept because being wrong is the
point of it.** `AQP-FVT|C_IssueScoreFromLatchedTemplate` shipped with no `INFO_` reader. It is
not unpriced — it collects once over the concatenated cumulators of legs that each already carry
an op-key — but a client cannot quote that figure before signing, which is the exact symptom
described below. The "Register LP to the Farm" button will hit it. This paragraph read *"NONE ARE
UNPAIRED"* for eleven rounds and went stale the moment a new entrypoint shipped ahead of its
preview, which is what the warning two paragraphs down said would happen.

**The previous time, as of PureV52 — and a client must STILL handle the absence.** The three that
were missing are `AQP-DSA|CC_IssueAgency`, `C_CloseAgency` and `CC_ReopenAgency`, unpaired since
PureV38. They were never unpriced: each composed legs that collected IGNIS exactly as they always
had, so the absence was of a PREVIEW, not of a price — the one thing a client could not do was
show a figure before signing. That is what a user hit, reported as a lock button that would not
engage because the client could not quote a cost against the IGNIS they held.

PureV52 gave all three a preview (`URCi_IssueAgency` on the core, three `INFO_AQP-DSA|*` readers
on AQP-INFO), and `unpaired` reached **0** for the first time since this figure was checked. It
held until PureV63. **EIGHTEEN ARE UNPAIRED** today -- seventeen of them the previewed-by-twin
decision recorded at the top of this section, one the real gap -- and that figure is a
measurement, never a property.

**DO NOT READ IT AS A GUARANTEE — THIS PARAGRAPH HAS WATCHED IT BREAK TWICE AND BE REPAIRED
ONCE.** The sentence that stood here said a client assuming a preview exists "is relying on a
coincidence this chapter has already watched break once." It broke again on **2026-12-22**, at
the largest scale yet: PureV76 shipped `AQP-STAKE`'s **eleven** SHORT client twins — three
beneficiary reassigns and the eight stake/unstake pairs — ahead of their `INFO_` readers, taking
`unpaired` from 1 to 12. PureV77 shipped the eleven readers the following day and took it back
to 1; `previews` went 479 → 490 and `paired` 466 → 477. The survivor is
`AQP-FVT|C_IssueScoreFromLatchedTemplate`, unpaired since PureV63 and unrelated to either round.

**PureV80 THEN MOVED EVERY ONE OF THESE FIGURES, AND NOT ALL IN THE SAME DIRECTION.** It
DELETED nine previewed entrypoints with the staleness subsystem they belonged to, and added
seventeen that are previewed by twin: `previews` 490 → **483**, `paired` 477 → **470**,
`unpaired` 1 → **18**. A reader comparing only the headline would conclude the surface got
worse at pricing itself. It did not -- the unpriceable set grew by a category that is priced
somewhere else on purpose, and shrank by nine operations that no longer exist.

**THE COST WAS NOT THEORETICAL, WHICH IS WHY IT TOOK A ROUND OF ITS OWN.**
`generate-execution-specs.py` emits an entrypoint with no preview as the string
`"no INFO preview"` rather than a spec, so the Papyrus had nothing to render and the cheap stake
path could not be driven from the UI AT ALL — the expensive `AQP-POOL|CC_*` twin stayed the only
callable one, and a measured 40–60% gas saving sat on chain unreachable for a day. `AQP-INFO`
implements no interface, so the repair was module-only and one transaction; what it was not is
free. **A PREVIEW BELONGS IN THE SAME ROUND AS THE ENTRYPOINT IT PRICES**, and V77 exists
because that rule was not followed.

**Handle `preview: null`.** It is no longer a precaution against a hypothetical.

**IT WAS FIVE UNTIL 2026-11-24, and the other two were a WIRING gap wearing a waiver.**
`LQD|C_WrapUnity` and `LQD|C_UnwrapUnity` had their `INFO_` readers deployed by V32 and still
resolved `preview: null`, because the `LQD` -> `LIQUID` category rename needs a `PREVIEW_ALIAS`
entry and the four Stoa wraps had one while these two never got theirs. The exemption that
excused them said *"remove this entry once V32 is SENT"* — so the obsolete waiver and the real
gap covered for each other precisely, and the staleness check could not fire because the pair
genuinely still had no preview. What found it was comparing the previews the CHAIN now carries
against the ones the entrypoints actually resolve.

This is the divergence `_chapterfigures.py` predicted in its own comment the day the gap last
closed: *"paired == entrypoints TODAY, which is exactly the coincidence that made the two look
interchangeable … it will diverge again the next time an entrypoint ships ahead of its
preview."* It diverged, and the prediction was not enough — the claim was pinned to the PAIRED
count, so 451 stayed true while "all" quietly stopped being. `unpaired` is now a checked figure
in its own right, which is the difference between a comment that foresees a drift and a gate
that catches it.

An earlier gap is worth recording because of how it arose. Four
per-leg vacate entrypoints were named `AQP-POOL|XB_Vacate*`, and an `XB_` name matches neither
the registry's entrypoint filter nor the price sheet's — so four live, BILLED client operations
sat in neither, for as long as they had existed. Renaming them to `CC_Vacate*` did not create
the gap; it made it reportable, and the gate reported it the same hour. Their `INFO_` readers
shipped in `PureV2/30`.

The lesson is about the filter, not the four: a naming convention that decides what a tool can
SEE will hide anything misnamed, and it will hide it silently.

---

## 1. The hazard that dominates everything else

**453 of the 470 entrypoints have a preview whose parameter list differs from their own.**
Only 17 match. Different names, different order, different arity.

Both figures fell with PureV80 and NEITHER fell because a pair started agreeing. Measured
against the previous artefact rather than inferred: the matching pairs lost were
`DPTF|C_ClearDispoForeign`, `AQP-FVT|CCp_InjectFixChunk` and `AQP-FVT|CCp_UnstaleAll`, all
three deleted outright. Nothing crossed from the differing side to the matching one, which is
what would actually weaken the claim this section is built on.

A live example — the two are not close:

```
execution   DPTF|C_Transfer        (patron, executor, executee, id, transfer-amount, method)
preview     INFO_DPTF|Transfer     (patron, id, sender, receiver, transfer-amount)
```

`id` is the **fourth** argument of the execution and the **second** of the preview. A client
that collects values for the operation and passes them positionally to its preview puts the
executor's ACCOUNT where the TOKEN ID belongs.

That failure is silent. Both are strings, so nothing type-errors; the reader simply prices a
different question and returns a confident number. **This is the single most dangerous thing in
the cost-preview surface**, and it is dangerous precisely because it produces an answer.

### The rule

**Bind preview arguments by NAME, never by position.** The registry declares both parameter
lists, so a client can map one to the other explicitly — and should refuse rather than guess
when a preview declares a parameter the execution does not have.

Where a preview genuinely wants a different *type* for the same concept, map it deliberately.
`SWP|C_UpdateSpecialFeeTargets` takes `targets:[object{FeeSplit}]` while its preview takes
`targets:[string]` — the reader only formats them into a sentence, so it wants the accounts and
not the splits. A formatter that refuses an object where a string is declared is doing you a
favour; do not defeat it by flattening early.

---

## 2. What comes back

A `ClientInfo` object. Measured on `INFO_DPTF|Transfer`:

```json
{
  "ignis": {
    "ignis-full":     1,
    "ignis-discount": 0.52,
    "ignis-need":     0.52,
    "ignis-text":     "Operation costs 1 IGNIS discounted by 48.0% to 0.52 IGNIS valued at 0.520¢"
  },
  "stoa": {
    "stoa-full": 0, "stoa-need": 0, "stoa-discount": 1, "stoa-split": [0],
    "stoa-targets": ["|"],
    "stoa-text": "Operation is free of native Stoa (STOA)"
  },
  "pre-text":  [ "Operation: …" ],
  "post-text": [ "Succesfully …" ],
  "output":    []
}
```

`pre-text` describes what is about to happen, `post-text` what success will look like. Both are
lists — render them as lines, not as a single string.

### 2a. `ignis-discount` is a MULTIPLIER, not a discount

This field is misnamed and will catch you:

```
ignis-full 1  ×  ignis-discount 0.52  =  ignis-need 0.52
text: "discounted by 48.0%"
```

`0.52` is **the fraction you pay**. The 48% in the text is its complement. A client that renders
`ignis-discount` as "52% off" reports the opposite of the truth, and plausibly — the number is
in range and the arithmetic looks fine.

**Show `ignis-need`.** It is the amount that will be taken. Derive any percentage as
`1 - ignis-discount` if you must show one at all.

### 2b. Numbers arrive boxed

Pact decimals and integers come back as `{"decimal": "3.781627788266632705926895"}` and
`{"int": 24}`, not as JSON numbers — and not always. The same field may be boxed in one response
and bare in another depending on the reader.

Unbox defensively, and **do not round-trip a decimal through a JavaScript number if you intend
to submit it.** That example has 24 significant digits; `Number()` keeps 17. Display the parsed
value, submit the original object.

### 2c. Sentinels appear in previews too

`"stoa-targets": ["|"]` above is the same `[BAR]` sentinel documented in `04-errors.md` §2d — a
one-element list containing the pipe glyph, meaning "none", not a list containing a target
called `|`. Check before you iterate.

---

## 3. When the price depends on what the user has not chosen yet

Some costs are **route-dependent** and cannot be known at the moment the user clicks.

SmartSwap is the case that matters. `INFO_SWP|SmartSwap*Bundle` prices **the bundle it is
handed**, so a six-hop route costs more than a one-hop route. Before route discovery has run
there is no honest number to show — anything displayed is a guess about a route nobody has
chosen.

This forces a UI shape rather than suggesting one:

1. user supplies inputs and commits to the operation
2. discovery runs off-chain, free (measured: ~8 reads, ~0.5 s for one hop)
3. **only now** the preview is called, with the assembled bundle
4. the user sees route, output, floor and fee, and signs

If a client wants to skip step 4, that is a legitimate preference — but it means the user
approves a price they never saw, and it should be an explicit setting rather than the default.

**Corollary:** pair the operation with the preview that takes the same inputs. The bundle
entrypoints and the self-searching entrypoints share an action name, so a naive
`CATEGORY|Action` pairing gives the bundle operation the SELF-SEARCHING preview — which prices
whatever route it finds rather than the route being submitted. They agree only when the two
coincide, which at one hop they do, which is exactly why the mismatch survives casual testing.

---

## 4. Finding the right reader

Previews live in different modules from the operations they price (`INFO-ONE`, `INFO-TWO`,
`AQP-INFO`, and the citizen sale modules). Assuming one module is how a consumer ended up calling
`INFO-ZERO` for readers that had moved.

The general shape is `CATEGORY|C_Action` → `INFO_CATEGORY|Action`, but it does not always hold:

- **Citizen sales** put the reader on the sale module and drop the category segment.
- **Category aliases** — Talos says `LQD|`, the preview says `LIQUID|`.
- **Spelling** — `C_Redem…` against `INFO_Redeem…`.

**Twenty-two** entrypoints have a reader that exists but does not fit the pattern (was
twenty-three; PureV80 deleted `DPTF|C_ClearDispoForeign`, whose `INFO_DPTF|ClearDispoForeign`
was one of them). Rather than
loosen the match — which risks pairing an operation with the WRONG preview, and a wrong price
shown to a user is worse than none — each is recorded as an explicit exception, and the registry
reports which entrypoints were paired that way.

**Twenty previews are referenced by nothing.** Some are genuinely spare; at least two are the
bundle-aware SmartSwap readers described above. An orphaned preview is worth checking before
assuming an operation has none.

---

## 5. What is NOT a cost

A `/local` read reports a `gas` figure. **That is not IGNIS.** IGNIS is Ouronet's virtual gas,
collected by Talos after a `C_`; a read is not a transaction, collects none, and costs the user
nothing. The `gas` field is the node's meter for a simulated execution, billed to nobody.

It is still worth surfacing in one situation: when a client does substantial off-chain work to
keep a transaction cheap, that figure is the size of the work it moved. Label it as simulated
and free, or it will be read as a second fee.

---

## Cross-references

- `04-errors.md` — what happens when a preview fails, and the sentinel convention
- `01-client-orchestration.md` — the read-build-execute shapes previews sit inside
- `OuronetInformational/IGNIS-PRICING/IGNIS-PRICING.md` — the cost model itself
- `OuronetInformational/HANDOFFS/HANDOFF-talos-registry.md` — where both parameter lists are declared
