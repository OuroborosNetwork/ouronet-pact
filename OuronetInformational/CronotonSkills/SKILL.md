# SKILL — Building cronotons on the AncientHoldings Hub

<!-- purpose: HUB for the cronoton-creation skill — what a cronoton is, the load order for the rest of this folder, and the one non-negotiable (keys come from observed evidence, never guessed). -->

**Read this first, then the file matching what you're doing.** This folder teaches how to build
and maintain scheduled on-chain Ouronet transactions ("cronotons") on the AncientHoldings Hub,
powered by the `@ancientpantheon/khronoton-core` package. It is NOT about Ouronet Pact itself —
for that, `OuronetInformational/SKILL.md` is the hub. This folder is about the **delivery
mechanism**: how a cronoton is authored, what gas-station shape it must have, which built-in
planners exist, what a server resolver is, and — critically — **which key signs for which
account**, so a new cronoton's signer list can be built correctly on the first try instead of by
trial and error against a live chain.

Learned 2026-11-29 by reading the package README (`node_modules/@ancientpantheon/khronoton-
core/README.md`, v0.27.1), the Hub's own integration layer (`lib/codex-cronoton/*.ts` in the
AncientHoldings hub repo), and the two cronotons that are live on the hub right now
(`StoicismRewardFlowV2.json`, `OuroMinterStageTwoV2.json`, in `.cronotons/` alongside the
V1 files they replaced). Everything in this folder is evidence-based — a claim here is backed by
a file:line citation into either the package or the hub, or by a signer key observed in an
actually-fired cronoton. Where the evidence runs out (a key's exact role, a planner's edge case),
the file says so explicitly rather than guessing — **a wrong signer is a hard on-chain refusal
discovered at fire time, not a type error caught early.**

## Load order

1. **This file** — the map.
2. **`ENGINE.md`** — what `@ancientpantheon/khronoton-core` actually is: the pure schedule-math
   engine, the `tickOnce` tick engine and its three injected hooks, the `/server` automaton layer
   and its six seams (`KeyResolver`, `ChainRuntime`, `Database`, `onAudit`, `resolveFireMode`,
   `Config`), exactly-once firing, and the single-tx-first-then-chain decision.
3. **`GAS-STATION-CASES.md`** — the three exact shapes `DALOS.GAS_PAYER` will sponsor (Case 1
   bare call / Case 2 double coin.C_ / Case 3 namespace+donation-or-ownership+let), read straight
   from `01_DALOS.pact`. **Read this before writing a single line of `pactCode`** — it decides
   whether a step needs a header at all.
4. **`BUILTIN-PLANNERS.md`** — the 7 registered built-ins (`ouronet.aqp-inject` /
   `aqp-evict` / `aqp-unstall` / `stoa-wrap` / `stoa-unwrap` / `stoa-transmit` /
   `urstoa-transmit`), their params, and which are standalone-only vs composable-into-Case-3.
5. **`SERVER-RESOLVERS.md`** — the "integrator unique data point" mechanism: a named hook,
   registered in the Hub's own code, that fills a cronoton's payload from the Hub's **own
   database** at fire time (eligible accounts, computed amounts) and settles the Hub's ledger
   after a successful on-chain fire. This is how a cronoton reaches app-specific data the Pact
   code itself can never see.
6. **`CHAINED-STRUCTURE.md`** — the raw JSON shape: `singleTxFirst` vs `steps[]`, `mode:
   "single"` vs `"planner"`, `yieldAs`/`{"$yield":"name"}`, and the config/gasPayer/signers block
   every step carries.
7. **`KEY-REGISTRY.md`** — **the list this skill exists to keep current.** Every public key seen
   signing a real cronoton, what account/capability it is believed to authorize, the confidence
   level, and the evidence. Read it before building a signer list; UPDATE it the moment you learn
   a new key's role, in the SAME session you learn it — see its own header for the update rule.
8. **`WORKED-EXAMPLES.md`** — `StoicismRewardFlow`/`OuroMinterStageTwo`, V1 (the header-wrapped,
   hand-composed shape this session built first) against V2 (the Case-1 bare-call shape they were
   rewritten into once DSP grew purpose-built wrapper functions). Read this to see *why* a design
   changed, not just what it looks like now — the lesson generalises to the next cronoton.

## The one non-negotiable

**A key's role is never assumed from its name, its position, or what would be convenient — it is
read off evidence.** The Hub's actual key material lives in an encrypted "codex"
(`@ancientpantheon/codex`, sealed in the Hub's own SQLite DB under a master key) that this
environment cannot decrypt — there is no file on disk to read the mapping from. The ONLY way to
learn "this public key authorizes that account" is to (a) see the key appear as a signer on a
cronoton leg that calls a function whose capability names a specific account, and cross-reference
that account against Ouronet's own DALOS constants (`GOV|DALOS|SC_NAME`, `GOV|DHV1|SC_NAME`, …,
all plaintext in `1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact` and `2_CITIZEN/Stage_Z/03_DSP+.pact`),
or (b) be told directly by the owner, who holds the codex password. `KEY-REGISTRY.md` records
which of the two happened for every entry. When the owner says "this account is supposed to do
X," the registry is what lets this skill answer "then signer key `K` must be on that leg" without
re-deriving it from scratch — but only for a key already in the table. A key not in the table is
an open question to ask about, not a guess to make.
