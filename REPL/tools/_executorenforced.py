#!/usr/bin/env python3
"""EVERY `executor` IS PROVEN -- directly, or by a route its own `@doc` names.

WHY THIS EXISTS. The patron/executor/executee canon (StoicSyntax-Prefixes.md §2.2) says every
`A_`/`C_` names the Ouronet account performing the execution, and the REASON is attribution: the
ledger should be able to answer "who did what" from the operation's own arguments.

That only works if the executor is ENFORCED. A parameter nobody checks is one the caller chooses
freely, so an entrypoint taking `executor` and never proving it does not record who acted -- it
records whoever the caller felt like naming, and the event it emits can implicate an account that
was nowhere near the transaction. **That is worse than having no executor**, because a missing one
is visibly missing and a decorative one looks like attribution.

Admin ops are where this goes wrong. The `GOV|*_ADMIN` keyset already opened the door, so the
executor feels like a label -- and a label is what it becomes. Found on 2026-09-21 in exactly that
shape: three DPTF treasury admin ops took `executor` and never mentioned it again.

WHAT IT CHECKS. For each `A_`/`C_`/`AA_`/`CC_` with an `executor` parameter, one of:

  1. DIRECT      -- CAP_EnforceAccountOwnership / UEV_Executor* / CAP_Owner runs on it, in the
                    function or in a capability the function acquires (two levels of
                    compose-capability are followed);
  2. FORWARDED   -- it is handed to another module's entrypoint in the executor position, which
                    is the Talos-wrapper and cross-core shape;
  3. INDIRECT    -- registered below WITH the route, which must also appear in the function's own
                    `@doc` -- the canon's "the path MUST be named" clause, made checkable;
  4. SELF-PROVING -- account creation, where the executor is the account being created and proves
                    itself with the guard it supplies. Same @doc discipline as INDIRECT.

Anything else is a finding. `--module X` scopes to one file, which is how `_modulecomplete.py`
consumes it: a module's turn is not done while it holds an executor nobody proves.

    python3 REPL/tools/_executorenforced.py               whole tree
    python3 REPL/tools/_executorenforced.py --module 05_DPTF.pact
    python3 REPL/tools/_executorenforced.py --swept       only modules whose turn has been taken
"""
import os, re, sys, glob

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

# A PATRONLESS CALLEE'S EXECUTOR SLOT IS SLOT 1, NOT SLOT 2, and FORWARDED has to know which.
# IMPORTED, never re-typed: _executorplan owns this registry with the evidence attached to each
# entry, and a second copy here would be a second answer that drifts -- the failure mode CLAUDE.md
# records for the price sheet and that this programme has now hit in four separate tools.
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
try:
    from _executorplan import PATRONLESS as _PATRONLESS
except Exception as _e:                                  # fail LOUD, never silently strict
    sys.exit(f"_executorenforced: cannot import PATRONLESS from _executorplan ({_e}). "
             f"Refusing to run -- without it every patronless forward reports UNPROVEN.")

# Modules whose sweep turn is DONE -- the only ones this is fair to judge. Grown per turn.
def _swept():
    """The modules whose turn is done -- READ FROM THE WORKLIST, not remembered here.

    This was a hardcoded list and it had stopped at 10_ATSU while five more modules had been
    swept, so `--swept` silently judged a stale subset. That is the third tool in this programme
    to carry a hardcoded list that cannot report its own incompleteness (_toolpaths, _bandplan,
    _executorplan), and the fix is the same one: derive it from the artefact that is already the
    single source of truth. The handoff's 4 table IS the progress tracker -- a ticked row is the
    definition of "swept", so read the ticks.

    FAILS LOUD if the worklist cannot be read. An empty SWEPT would make `--swept` report a
    confident clean zero, which is the failure mode this whole file exists to prevent.
    """
    plan = os.path.join(ROOT, "OuronetInformational", "HANDOFFS",
                        "HANDOFF-executor-canon-sweep.md")
    if not os.path.exists(plan):
        sys.exit(f"_executorenforced: cannot find the worklist at {plan} -- refusing to guess "
                 f"which modules are swept.")
    # THE INDEX COLUMN IS NOT ALWAYS A NUMBER. This read `\d+`, and one ticked row carries `—`
    # instead of a turn number -- `20_MTX-SWP.pact`, ticked as "nothing to do" because its
    # signatures were carried in by OTHER modules' turns rather than by one of its own. So the
    # regex dropped it, `--swept` judged 45 modules while the worklist said 46, and the eight
    # executors MTX-SWP forwards into its own defpacts sat UNPROVEN for two days behind a
    # confident `0 UNPROVEN`. Found 2026-09-22 by comparing `--swept` against the whole-tree run.
    #
    # This is the same shape as the three hardcoded lists this file's own docstring names, one
    # step further in: the list IS derived, and the DERIVATION had the hole. A tick is the
    # definition of swept; what sits in the column beside it is decoration.
    done = re.findall(r"^\|\s*\[x\]\s*\S+\s*\|\s*`([^`]+\.pact)`", open(plan, encoding="utf8").read(), re.M)
    if not done:
        sys.exit("_executorenforced: the worklist has no ticked rows -- either nothing is swept "
                 "or the table format changed. Refusing to report on an empty set.")
    return done


SWEPT = _swept()

# INDIRECT routes: fn -> the substring its @doc must contain. Registering a route here is not a
# waiver; the tool still requires the function to SAY it, so the justification lives next to the
# code and not only in this table.
INDIRECT = {
    # FILE-QUALIFIED 2026-09-22. These were bare names, and four of them matched MORE THAN ONE
    # swept module once the Talos files joined SWEPT -- `C_Issue` alone matched five. Measured
    # which entrypoints actually DEPEND on the registry by emptying it and re-running: nine do,
    # and every one is a CORE module. The colliding Talos entrypoints pass by DIRECT or
    # FORWARDED and never consult it.
    #
    # So the ambiguity was harmless TODAY and fragile FOREVER: if a Talos entrypoint ever stopped
    # being forwarded, it would silently inherit a core module's route-claim and report proven on
    # the strength of a sentence written about a different function.
    # THE THREE PER-LEG VACATE WRAPPERS, newly visible 2026-10-03. They were named
    # `AQP-POOL|XB_Vacate*` and an `XB_` name is not an entrypoint to this tool any more than it
    # is to the registry -- so three live client functions taking an `executor` had NEVER been
    # put to this question. Renaming them to `|C_Vacate*` is what surfaced them, which is the
    # clearest argument the prefix fix needed.
    #
    # THE ROUTE IS REAL, not a waiver. Each wrapper's only call is
    # `ref-VCT::XB_Vacate*(executor, pool-id)`, which opens `VCT|C>VACATE`, whose body runs
    # `(UEV_ExecutorIzVacatePoolOwner executor pool-id)` -- the executor is bound to the pool's
    # owner before any write. Their `@doc`s already say "Owner enforced in VCT|C>VACATE", which
    # is the sentence this table requires them to carry.
    #
    # `C_VacateOrtoFungible` is absent because it passes DIRECT and needs no route.
    # THE FOUR VESTA FORGE DOORS, 2026-12-01. Citizen `C_`s on DSP, surfaced the moment they
    # existed: the tool reported each "used Nx, never proven".
    #
    # THE ROUTE IS REAL AND IT IS TESTED, which is what separates this from a waiver. Every door's
    # FIRST act is `XI_VestaForgeBurnAndMint`, whose first leg is
    # `TS01-C1::DPTF|C_Transfer patron executor VESTA-FORGE|CONDUIT <input> amount true` --
    # a debit of <executor>. That reaches `TFT::C_Transfer`, whose own @doc states the proof
    # ("every branch composes DPTF|C>X-TRANSFER"), and `DPTF|C>X-TRANSFER` runs
    # `CAP_EnforceAccountOwnership sender`.
    #
    # MEASURED, not traced on paper: `modules/VESTA-FORGE.repl` <<VF-54>>/<<VF-55>> have EMMA
    # sign and name ANHD as executor, and both are refused with
    # `Keyset failure (keys-all): [PK_Ancie...]` -- ANHD's keyset, not EMMA's, and not a balance
    # failure (ANHD holds 8,545 Raw). The expected MESSAGE is pinned, which is the only reason
    # those assertions mean anything: the first draft of <<VF-55>> ran the other way and passed
    # vacuously on the sleeping-YEARS rule, never reaching the leg at all.
    #
    # DELIBERATELY NOT A DIRECT CHECK IN THE DOORS. DSP|C>FORGE-VESTA's own @doc records why:
    # repeating CAP_EnforceAccountOwnership there is the duplicated validation the conventions
    # warn against, and it would forbid a delegated forge for no gain.
    "03_DSP+.pact::C_MintVesta":         "DPTF|C>X-TRANSFER",
    "03_DSP+.pact::C_MintSleepingVesta": "DPTF|C>X-TRANSFER",
    "03_DSP+.pact::C_MintFrozenVesta":   "DPTF|C>X-TRANSFER",
    "03_DSP+.pact::C_MintBlessedVesta":  "DPTF|C>X-TRANSFER",

    "04_TS02-C3.pact::CC_VacateTrueFungible": "VCT|C>VACATE",
    "04_TS02-C3.pact::CC_VacateSemiFungible": "VCT|C>VACATE",
    "04_TS02-C3.pact::CC_VacateNonFungible":  "VCT|C>VACATE",
    "09_TFT.pact::C_Transmute":     "XB_DebitTrueFungible",
    "01_DALOS.pact::A_UpdatePublicKey": "GOV|DALOS_ADMIN",
    "C_DonateStoa":           "EXECUTOR",
    "05_DPTF.pact::C_Issue":  "executor",
    "06_DPOF.pact::C_Issue":  "executor",
    "16_SWPI.pact::C_Issue":  "executor",
    # ATSU's two KickStart variants. The executor FUNDS the kickstart and is proven by the
    # transfer that spends its tokens; the capability's CAP_Owner (owner path) / GOV|ATSU_ADMIN
    # (admin path) is a SEPARATE authority, over the POOL, held by a different account.
    # Conflating those two is exactly what the position-aware matcher was added to stop -- it
    # passed C_KickStart for a day on the strength of a CAP_Owner two arguments away.
    "10_ATSU.pact::C_KickStart": "XI_KickStart",
    "10_ATSU.pact::A_KickStart": "XI_KickStart",
    # ---- 19_SWPU (2026-09-22). These forward the executor into a SAME-MODULE `XI_`, which the
    # FORWARDED branch cannot see -- it looks for `ref-X::`, i.e. a CROSS-module hand-off. That
    # is the correct shape for FORWARDED to match (a foreign module is what does the proving);
    # an internal hop has to be traced by a human and written down, which is what INDIRECT is.
    # The proof is the debit inside XI_Swap.
    "19_SWPU.pact::C_Swap":       "TFT::C_MultiTransfer",
    "19_SWPU.pact::CC_SmartSwap": "TFT::C_MultiTransfer",
    "19_SWPU.pact::C_SmartSwap":  "XI_Swap",
    # 04_TS01-C3 (2026-09-22). A thin alias delegating to its SIBLING in the same file, which is
    # the same "internal hop" shape as 19_SWPU's swaps: FORWARDED matches cross-module `ref-X::`
    # by design, so an in-module delegation has to be traced by a human and stated.
    "04_TS01-C3.pact::C_IssueStandard": "SWP|C_IssueStable",
    # 06_DPDC-MNG's two BURN entrypoints (2026-09-22). Their executor is proven by the account's
    # OWN signature -- but three hops away and through a LOCAL XI_ first, so FORWARDED (which
    # matches cross-module `ref-X::`) cannot see it. The chain is
    #   C_BurnSFT -> XI_DecreaseClassZeroSemiFungibles -> DPDC-C::XE_DebitSFT-Nonce(s)
    #   -> DPSF|C>DEBIT-NONCES -> DPDC|C>MULTI-DEBIT -> DPDC|CX>MULTI-DEBIT
    #   -> (if wipe-mode (CAP_Owner id son) (CAP_EnforceAccountOwnership account))
    # and the burns pass wipe-mode FALSE, selecting the second arm. Their WIPE twins pass TRUE
    # and take the first, which is why those are 4g and these are not.
    "06_DPDC-MNG.pact::C_BurnSFT": "wipe-mode FALSE",
    # 11_EQUITY+'s five COMPANY-GOVERNANCE entrypoints (2026-11-07). Their executor is proven
    # IN PLACE, first thing in the capability, by
    #   CAP_EquityCreator executor id -> UEV_ExecutorIzCompanyCreator
    #     -> (enforce (= executor (DPDC::UR_CreatorKonto id true)))
    #     -> DPDC::CAP_Creator -> CAP_EnforceAccountOwnership (UR_CreatorKonto id true)
    # so BOTH halves hold: the declared executor IS the creator, and the caller owns that
    # account. It is INDIRECT rather than DIRECT only because the enforce lives one `defun` hop
    # away inside CAP_EquityCreator, which the direct matcher cannot see through.
    #
    # THE SECOND HALF IS NOT DECORATION -- it was missing in this round's first cut and the gate
    # could not have caught it, because CAP_EquityCreator alone READS LIKE a proof. A stranger
    # issued shares successfully in `modules/EQUITY-MANAGEMENT.repl` <<EQM-2>>: ownership of the
    # DERIVED creator account passed on the creator's signature while the executor argument was
    # EMMA's. Authority proven, actor unnamed -- the exact shape this tool exists to catch, found
    # by a test rather than by the tool, because the function was too new to be registered here.
    "11_EQUITY+.pact::C_IssueShares":            "CAP_EquityCreator",
    "11_EQUITY+.pact::C_RetireShares":           "CAP_EquityCreator",
    "11_EQUITY+.pact::C_TogglePauseShares":      "CAP_EquityCreator",
    "11_EQUITY+.pact::C_SetCompanyBranding":     "CAP_EquityCreator",
    "11_EQUITY+.pact::C_UpgradeCompanyBranding": "CAP_EquityCreator",
    "11_EQUITY+.pact::C_RotateCompanyCreator":   "CAP_EquityCreator",
    "06_DPDC-MNG.pact::C_BurnNFT": "wipe-mode FALSE",
    # 11_EQUITY+ (2026-09-22). The same INTERNAL-HOP shape as 19_SWPU's swaps: the executor is
    # handed to a SAME-MODULE XI_ helper (XI_Make/Break/ConvertPackageShares), and only that
    # helper calls out to DPDC-T::C_Transfer, whose capability opens on
    # (CAP_EnforceAccountOwnership sender). FORWARDED matches cross-module `ref-X::` by design --
    # a foreign module is what does the proving -- so one hop through a local helper has to be
    # traced by a human and written down, which is what INDIRECT is for.
    "11_EQUITY+.pact::C_MorphPackageShares": "DPDC-T::C_Transfer",
    # 00_Demipad's two COLLECTABLE transmits (2026-09-22). Same internal-hop shape again: both
    # hand the executor to XI_TransmitCollectables, a SAME-MODULE helper, and only that helper
    # calls DPDC-T::C_Transfer. Their true- and orto-fungible siblings call TS01-C1 directly and
    # so pass by FORWARDED without an entry here -- four functions, one job, two classifications,
    # decided purely by whether a local helper sits in the middle.
    "00_Demipad.pact::C_TransmitSemiFungibles": "DPDC-T::C_Transfer",
    "00_Demipad.pact::C_TransmitNonFungibles": "DPDC-T::C_Transfer",
    # 02_SCORE (2026-09-22). Two DIFFERENT reasons the matcher cannot see the proof, and the
    # difference is worth keeping visible:
    #  * C_IssueTriplet is proven IN PLACE and always was -- SCR|C>ISSUE-TRIPLET binds
    #    (= executor owner-konto) and separately runs CAP_EnforceAccountOwnership on that same
    #    DERIVED account. The matcher looks for the enforce applied to `executor`; here it is
    #    applied to the name `executor` was just proven equal to. Correct code, invisible shape.
    #  * C_IssueScoreFromModel reaches SCR|XI>ISSUE-SCORE through the same-module
    #    XI_IssueOneFromModel, which is the internal-hop shape FORWARDED declines by design.
    "02_SCORE.pact::C_IssueTriplet":        "CAP_EnforceAccountOwnership owner-konto",
    "02_SCORE.pact::C_IssueScoreFromModel": "XI_IssueOneFromModel",
    # 05_FVT (2026-09-22). C_RotateOwnership is the SCR|C>ISSUE-TRIPLET shape exactly --
    # FVT|C>ROTATE-OWNERSHIP-FVT binds (= executor owner-now) and enforces ownership of
    # <owner-now>. The three injects forward the executor into RPS's XE_FvtAddStream /
    # XE_FvtInjectCore, which bottom out in (TFT::C_Transfer patron executor AQP|SC_NAME ...)
    # -- a real cross-module forward that FORWARDED still cannot match, because the executor
    # lands in slot 2 of the callee (behind an op-key) rather than the executor slot it scans.
    "05_FVT.pact::C_RotateOwnership":  "CAP_EnforceAccountOwnership owner-now",
    # RE-ADDED 2026-11-26 after it was lost: the entry was uncommitted when a `git checkout --
    # REPL/` (reverting unrelated fixture work) took the whole directory back to HEAD. The gate
    # caught the absence immediately, which is the system working -- but it is worth recording
    # that `REPL/tools/` is inside `REPL/`, so a blanket checkout of fixtures also reverts the
    # tooling that judges them.
    #
    # The route itself: FVT|C>WITHDRAW-SCORE-ENTITY reads the STORED registrant off the pending
    # row, enforces `(= executor registrant)`, and then runs CAP_EnforceAccountOwnership on that
    # registrant -- so the executor is proven both equal to a value the caller cannot choose and
    # owned by whoever signed. Same shape as SCR|C>ISSUE-TRIPLET, which the matcher also cannot
    # see directly. Its sibling C_RejectScoreEntity needs no entry: it is owner-gated and passes
    # DIRECT.
    "05_FVT.pact::C_WithdrawScoreEntity": "CAP_EnforceAccountOwnership registrant",
    # 03_AQP (2026-10-09). The SCR|C>ISSUE-TRIPLET shape, across a module boundary this time.
    # AQP|C>UPDATE-SCORE-MULTIPLIERS binds (= executor (ref-SCR::UR_SCR|ScoreOwnerKonto score-id))
    # and the CALLEE's capability -- SCR|C>UPDATE-MULTIPLIERS -- runs CAP_EnforceAccountOwnership
    # on that same derived owner. Both halves exist; neither is where the matcher looks, because
    # the binding is an `enforce (= …)` rather than an ownership call, and the ownership call is
    # in another module. The split is not avoidable: the emptiness gate needs the POOL tracker
    # and the ownership needs the SCORE row, and AQP-SCORE deploys first so it cannot read the
    # tracker at all.
    "03_AQP.pact::CC_UpdateScoreMultipliers": "CAP_EnforceAccountOwnership",
    # The ORTO phase chain was extracted to XI_OrtoStakePhases so the ordinary flow and the two
    # CUSTODIAL recipes share one copy. `executor` crosses that boundary as `transfer-sender`,
    # reaches AQP::XE_OrtoFungibleTransfer and is proven by CAP_StakeOwner inside
    # AQP|XE>ORTO-FUNGIBLE-POOL-CUSTODY -- exactly as it was before the extraction. Only the
    # NAME changes at the call, which is all a static trace has to follow.
    "05_FVT.pact::CC_OrtoFungibleStakeFlow": "CAP_StakeOwner",
    # Same shape, same reason -- XI_CollectableStakePhases is the extraction of
    # CC_CollectableStakeFlow's body, 2026-10-11, done for the same cause: a generalized
    # beneficiary-reassignment recipe (CC_ReassignCollectableStakeBeneficiary) needed to share
    # the phase chain rather than duplicate it. `executor` crosses as `transfer-sender`, reaches
    # AQP::XE_CollectableTransfer and is proven by CAP_StakeOwner inside
    # AQP|XE>COLLECTABLE-POOL-CUSTODY.
    "05_FVT.pact::CC_CollectableStakeFlow": "CAP_StakeOwner",
    # Same shape again, 2026-10-12 -- XI_TrueFungibleStakePhases is the extraction of
    # CC_TrueFungibleStakeFlow's body, for the same cause as its OF/collectable siblings:
    # CC_ReassignTrueFungibleStakeBeneficiary needed to share the phase chain rather than
    # duplicate it. `executor` crosses as `owner-id`, reaches AQP::XE_TrueFungibleTransfer and
    # is proven by CAP_StakeOwner inside AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY.
    "05_FVT.pact::CC_TrueFungibleStakeFlow": "CAP_StakeOwner",
    # THE EIGHT SHORT STAKE/UNSTAKE TWINS ON AQP-STAKE, 2026-12-21. Surfaced the moment they
    # existed: the tool reported each "used 1x, never proven".
    #
    # THE ROUTE IS THE SAME ONE ITS LONG SIBLING ALREADY REGISTERS, because it is the same door.
    # `C_*` forwards `executor` to AQP-FVT's `XE_*StakeFlowWithBundle`, which passes it to
    # `XI_*StakePhases` as `transfer-sender`; that hands it to AQP-POOL's `XE_*Transfer`, whose
    # `AQP|XE>*-POOL-CUSTODY` reaches `CAP_StakeOwner` on it. The LONG and SHORT variants differ only
    # in where the settle bundle comes from -- the asset movement, and therefore the ownership
    # proof, is literally the same code.
    #
    # WHY THE TRACE CANNOT SEE IT: the executor crosses a module boundary into a parameter named
    # `transfer-sender`, which is the identical reason `CC_TrueFungibleStakeFlow` above needed an
    # entry. A rename at a helper boundary loses the name, not the enforcement.
    "05b_STAKE.pact::C_StakeTrueFungible": "CAP_StakeOwner",
    "05b_STAKE.pact::C_UnstakeTrueFungible": "CAP_StakeOwner",
    "05b_STAKE.pact::C_StakeOrtoFungible": "CAP_StakeOwner",
    "05b_STAKE.pact::C_UnstakeOrtoFungible": "CAP_StakeOwner",
    "05b_STAKE.pact::C_StakeSemiFungibleCollectable": "CAP_StakeOwner",
    "05b_STAKE.pact::C_UnstakeSemiFungibleCollectable": "CAP_StakeOwner",
    "05b_STAKE.pact::C_StakeNonFungibleCollectable": "CAP_StakeOwner",
    "05b_STAKE.pact::C_UnstakeNonFungibleCollectable": "CAP_StakeOwner",
    "05_FVT.pact::C_InjectStream":    "XE_FvtAddStream",
    # RENAMED 2026-12-23 (V80): CC_Inject became the short C_Inject when its freshness phase was
    # deleted, and CC_InjectFinalize went with the phase. The ROUTE is unchanged -- the debit is
    # still XE_FvtInjectCore bottoming out in (TFT::C_Transfer patron executor AQP|SC_NAME ...).
    "05_FVT.pact::C_Inject":           "XE_FvtInjectCore",
    # 07_MTX-AQP (2026-09-22). A THIRD reason the matcher cannot see a real forward, and the
    # newest one: the hop is a DEFPACT STEP. C_2|Inject acquires its capability and then runs the
    # MTX|2|C_Inject defpact, whose step 0 calls AQP-FVT::XB_FvtInject -- so the entrypoint's own
    # body contains no `ref-X::` call carrying the executor at all. FORWARDED scans the body.
    # KEY USES THE BARE NAME -- the lookup does name.split("|")[-1], so "C_2|Inject" would be
    # inert. The selftest below refuses that shape and caught this one on the first run.
    "07_MTX-AQP.pact::Inject": "XB_FvtInject",
    # 08_DSA (2026-09-22). SIX of the seven are the SCR|C>ISSUE-TRIPLET shape -- the capability
    # binds (= executor fvt-owner) and enforces ownership of that DERIVED name, so the proof is
    # complete and the matcher simply cannot see it. The seventh, C_AdmitAgency, is a genuine
    # downstream forward: DSA|C>OPEN-AGENCY's own @doc already said "Operator account-ownership
    # is enforced downstream in FVT|XE>ADMIT-DELEGATION", and that sentence now also sits in the
    # FUNCTION, which is what the canon asks for.
    "08_DSA.pact::C_DefineDelegationVault": "CAP_EnforceAccountOwnership fvt-owner",
    "08_DSA.pact::C_SetOracleAuth":         "CAP_EnforceAccountOwnership fvt-owner",
    "08_DSA.pact::C_WithdrawRoyalty":       "CAP_EnforceAccountOwnership fvt-owner",
    "08_DSA.pact::C_BurnRoyalty":           "CAP_EnforceAccountOwnership fvt-owner",
    "08_DSA.pact::C_FuelRoyalty":           "CAP_EnforceAccountOwnership fvt-owner",
    "08_DSA.pact::C_SetAgencyFee":          "CAP_EnforceAccountOwnership fvt-owner",
    "08_DSA.pact::C_AdmitAgency":           "FVT|XE>ADMIT-DELEGATION",
    # 08_DSA close/reopen (2026-11-24). The SCR|C>ISSUE-TRIPLET shape again, and OPERATOR-gated
    # rather than owner-gated -- which is the substantive difference, not a naming one. The
    # capability binds `(= executor operator)` against `UR_DSA-AGN|Operator` and separately runs
    # CAP_EnforceAccountOwnership on that same DERIVED account; the matcher looks for the enforce
    # applied to `executor`, and here it is applied to the name `executor` was just proven equal
    # to. Both halves exist, neither is where the matcher looks.
    #
    # WHY THE OPERATOR AND NOT THE VAULT OWNER: the fee is a term of the farm and belongs to its
    # owner (C_SetAgencyFee above), but the COLLATERAL is the operator's own property, locked by
    # their own choice at open. A vault owner who could close agencies could confiscate the use
    # of other people's assets at will.
    "08_DSA.pact::C_CloseAgency":           "CAP_EnforceAccountOwnership",
    "08_DSA.pact::C_ReopenAgency":          "CAP_EnforceAccountOwnership",
    # 01_TS02-C1 / 02_TS02-C2 (2026-09-22). INTRA-TALOS delegations: a thin alias that calls a
    # SIBLING wrapper in the same file, so the entrypoint's own body has no `ref-X::` call at all.
    # Keys use the BARE name (the lookup does name.split("|")[-1]), which is why DPSF| and DPNF|
    # variants of the same alias collapse to one key per file -- and why the file qualifier is
    # load-bearing rather than decorative here.
    "01_TS02-C1.pact::C_BulkTransfer":        "DPDC|C_BulkTransfer",
    "01_TS02-C1.pact::C_RemoveSetNonceScore": "DPSF|C_UpdateSetNonceScore",
    "01_TS02-C1.pact::C_RemoveNonceScore":    "DPSF|C_UpdateNonceScore",
    "02_TS02-C2.pact::C_RemoveSetNonceScore": "DPNF|C_UpdateSetNonceScore",
    "02_TS02-C2.pact::C_RemoveNonceScore":    "DPNF|C_UpdateNonceScore",
    # 20_MTX-SWP (2026-09-22). EIGHT entries, and the reason there are eight is the reason this
    # module was invisible: its worklist row is ticked with `\u2014` instead of a turn number, and
    # `_swept()` matched `\\d+`. `--swept` reported a confident `0 UNPROVEN` over 45 modules while
    # the worklist said 46, and only comparing it against the whole-tree run showed the gap.
    #
    # All eight are the DEFPACT-STEP shape (07_MTX-AQP above is the same): the entrypoint's own
    # body contains no `ref-X::` call at all, because it hands `executor` to a defpact declared
    # in this same file. Every route was traced by reading and bottoms out in a DEBIT of the
    # executor's own tokens -- which is the strongest form this proof takes, since a caller who
    # names an account it does not own cannot pay.
    "20_MTX-SWP.pact::C_IssueStablePool":      "TFT::C_MultiTransfer",
    "20_MTX-SWP.pact::C_IssueWeightedPool":    "TFT::C_MultiTransfer",
    "20_MTX-SWP.pact::C_IssueStandardPool":    "TFT::C_MultiTransfer",
    "20_MTX-SWP.pact::C_AddStandardLiquidity": "TFT::C_MultiTransfer",
    "20_MTX-SWP.pact::C_AddIcedLiquidity":     "TFT::C_MultiTransfer",
    "20_MTX-SWP.pact::C_AddGlacialLiquidity":  "TFT::C_MultiTransfer",
    "20_MTX-SWP.pact::C_AddFrozenLiquidity":   "TFT::C_Transfer",
    "20_MTX-SWP.pact::C_AddSleepingLiquidity": "DPOF::C_Transfer",
}

# SELF-PROVING AT CREATION -- the base case of the attribution rule, resolved by the owner on
# 2026-09-21 after being raised as an open question.
#
# In the four deploy entrypoints the `executor` is the account BEING CREATED, so its ownership
# cannot be read from a table: there is no row yet. It does not need to be. The GUARD the account
# is being created WITH is enforced in the same transaction --
#
#     (defcap DALOS|C>DEPLOY-STANDARD-OURONET-ACCOUNT (account:string guard:guard stoa:string)
#         (ref-U|G::UEV_Any [guard (create-capability-guard (GOV))])   ;; <- FIRST, before format
#
# and `UEV_Any` is enforce-one ("at least one guard in GUARDS is successfully enforced"). So
# whoever deploys an account must sign for the guard that account will be governed by -- which is
# exactly what UEV_StandardAccOwn's own `(enforce-guard account-guard)` does for an account that
# already exists. Same proof, same key; the guard simply travels with the call because there is
# nowhere else it could come from yet.
#
# The second element of that list is the governance door in-line: module `GOV` can create an
# account without its guard being signed, which is how genesis bootstraps the first one.
#
# The claim is load-bearing and is PINNED by REPL/modules/DALOS-ADMIN.repl <<DALOS-G4b>>: a deploy
# whose guard the caller does not hold is refused by UEV_Any, and refused BEFORE the format guards
# -- so if that first list element were ever dropped, account creation would become unauthenticated
# and this entry would silently become false.
SELF_PROVING = {
 "A_DeploySmartAccount":    "UEV_Any",
 "A_DeployStandardAccount": "UEV_Any",
 "C_DeploySmartAccount":    "UEV_Any",
 "C_DeployStandardAccount": "UEV_Any",
}

OWN = re.compile(r'(CAP_EnforceAccountOwnership|UEV_Executor\w*|UEV_StandardAccOwn'
                 r'|UEV_SmartAccOwn|CAP_Owner)')
ENTRY = re.compile(r'(?:^|\|)(A|AA|C|CC)_')
EXEC = r'(?<![A-Za-z0-9_\-])executor(?![A-Za-z0-9_\-])'


def forms(src, kind):
    for m in re.finditer(r'^    \(' + kind + r'\s+([A-Za-z0-9|_\->]+)', src, re.M):
        i = m.start(); d = 0; j = i; ins = False
        while j < len(src):
            c = src[j]
            if ins:
                if c == '\\': j += 2; continue
                if c == '"': ins = False
            elif c == '"': ins = True
            elif c == ';': j = src.index('\n', j); continue
            elif c == '(': d += 1
            elif c == ')':
                d -= 1
                if d == 0:
                    yield m.group(1), src[i:j + 1], i; break
            j += 1


def _cap_params(ct):
    m = re.match(r'\s*\(defcap\s+[A-Za-z0-9|_\->]+\s*\(([^)]*)\)', ct, re.S)
    if not m: return []
    return [p.split(":")[0] for p in m.group(1).split()]


def _proves(caps, cname, pos, seen):
    """Does capability `cname` enforce ownership of ITS OWN parameter at index `pos`?
    Follows compose-capability one hop at a time, RE-MAPPING the position at each hop."""
    if pos is None or cname in seen: return None
    seen = seen | {cname}
    ct = caps.get(cname, "")
    if not ct: return None
    params = _cap_params(ct)
    if pos >= len(params): return None
    nm = params[pos]
    if re.search(r'(CAP_EnforceAccountOwnership|UEV_StandardAccOwn|UEV_SmartAccOwn)\s+'
                 + re.escape(nm) + r'(?![A-Za-z0-9_\-])', ct):
        return f"via {cname} ({nm})"
    if re.search(r'UEV_Executor\w*\s+' + re.escape(nm) + r'(?![A-Za-z0-9_\-])', ct):
        return f"via {cname} (bound: {nm})"
    for sm in re.finditer(r'compose-capability\s*\(([A-Za-z0-9|_\->]+)([^\n]*)', ct):
        sub, sargs = sm.group(1), sm.group(2)
        spos = next((k for k, v in enumerate(sargs.replace(")", " ").split()) if v == nm), None)
        got = _proves(caps, sub, spos, seen)
        if got: return f"via {cname} -> " + got[4:]
    return None


def classify(name, body, caps, base=""):
    """-> (verdict, detail). verdict in DIRECT / cap:… / FORWARDED / INDIRECT / UNPROVEN."""
    if re.search(OWN.pattern + r'\s+executor', body):
        return "DIRECT", ""
    for cm in re.finditer(r'with-capability\s*\(([A-Za-z0-9|_\->]+)([^\n]*)', body):
        cname, cargs = cm.group(1), cm.group(2)
        if not re.search(EXEC, cargs): continue
        # WHICH capability parameter did `executor` land in? Matching an ownership call
        # anywhere in the capability is not good enough -- `CAP_Owner ats` proves the POOL
        # OWNER while the executor sits unproven two arguments away, which is precisely the
        # "authority proven, actor unnamed" shape this tool exists to catch. It passed
        # ATSU::C_KickStart on that basis until 2026-09-21.
        pos = next((k for k, v in enumerate(cargs.replace(")", " ").split())
                    if v == "executor"), None)
        hit = _proves(caps, cname, pos, set())
        if hit:
            return "DIRECT", hit
    # THE MEMBER NAME MAY CONTAIN A HYPHEN. This read `[A-Za-z0-9|_]+` for the member, and Pact
    # identifiers contain `-`: every `ref-SWPL::XE_STOA-PID|AddLiquidity patron executor …` and
    # every `HOT-RBT|C_*` call was invisible to this branch, so three of 18_SWPLC's entrypoints
    # reported "used 5x, never proven" while forwarding the executor in the correct slot.
    #
    # THIRD TIME THIS EXACT MISTAKE HAS SURFACED IN ONE DAY -- _deadbind.py's `\b` (twice, in
    # scan() and in twins()) and here. `\b` and `[A-Za-z0-9|_]` both encode a PYTHON notion of a
    # word, and a Pact identifier is not one. Anything matching a Pact name needs `|`, `_` AND
    # `-`; pinned by --selftest below so the fourth time fails loudly instead of silently.
    # ARG 1 MAY BE AN EXPRESSION, NOT A BARE TOKEN. This required `[\w\-|]+` in the patron slot,
    # so every forward whose patron is resolved inline -- `(ref-DALOS::GOV|DALOS|SC_NAME)`, the
    # gasless patron read from its single source rather than re-declared as a local const -- was
    # invisible, and six admin wrappers in 06_TS01-C4 reported "used 1x, never proven" while
    # forwarding correctly.
    #
    # FOURTH TIME A PATTERN HERE HAS ASSUMED A SIMPLER ARGUMENT SHAPE THAN THE CODE HAS, after
    # the hyphenated member name and the two in _deadbind. Same symptom every time: a SILENT
    # under-report, the tool saying "never proven" about code that proves it.
    ARG = r'(?:\([^()]*\)|[\w\-|]+)'
    if re.search(r'ref-[A-Za-z0-9|_\-]+::[A-Za-z0-9|_\-]+\s+' + ARG + r'\s+executor', body):
        return "FORWARDED", ""
    # SLOT 1 COUNTS WHEN THE CALLEE IS PATRONLESS. ORBR|C_Compress forwards
    # `(ref-ORBR::C_Compress executor ignis-amount)` -- correct, because ORBR::C_Compress has no
    # patron and its executor IS the first argument. Requiring slot 2 unconditionally reported
    # three Talos wrappers as "used 1x, never proven" while they forward perfectly.
    for m in re.finditer(r'ref-[A-Za-z0-9|_\-]+::([A-Za-z0-9|_\-]+)\s+executor(?![A-Za-z0-9|_\-])',
                         body):
        callee = m.group(1)
        if callee in _PATRONLESS or any(k.endswith("::" + callee) for k in _PATRONLESS):
            return "FORWARDED", f"patronless callee {callee}, executor is slot 1"
    bare = name.split("|")[-1]
    if bare in SELF_PROVING:
        need = SELF_PROVING[bare]
        doc = re.search(r'@doc\s+"(.*?)(?<!\\)"', body, re.S)
        if doc and need.lower() in doc.group(1).lower():
            return "SELF-PROVING", f'@doc names "{need}"'
        return "UNPROVEN", (f'registered SELF-PROVING but its @doc does not name "{need}" '
                            f'-- the canon requires the proof to be written in the function')
    # FILE-QUALIFIED KEYS TAKE PRECEDENCE. A bare name is not unique across 46 modules --
    # `C_Issue` alone exists in DPTF, DPOF, ATS, SWPI and FVT, so an entry meant for one of them
    # silently applies to all five. It is a weaker hazard here than in _executorplan (a module
    # that does not NAME the route in its own @doc still fails), but it is the same hazard, and
    # the selftest below refuses any new ambiguous bare key.
    key = f"{base}::{bare}" if f"{base}::{bare}" in INDIRECT else bare
    if key in INDIRECT:
        need = INDIRECT[key]
        doc = re.search(r'@doc\s+"(.*?)(?<!\\)"', body, re.S)
        if doc and need.lower() in doc.group(1).lower():
            return "INDIRECT", f'@doc names "{need}"'
        return "UNPROVEN", (f'registered INDIRECT but its @doc does not name "{need}" '
                            f'-- the canon requires the route to be written in the function')
    uses = len(re.findall(EXEC, body)) - 1
    return "UNPROVEN", ("DECORATIVE -- `executor` never appears in the body"
                        if uses <= 0 else f"used {uses}x, never proven")


def selftest():
    """Pins the two repairs of 2026-09-22 so neither can quietly return.

    1. FORWARDED must see a hyphenated modref member. Pact identifiers contain `-`, `|` and `_`;
       a pattern built from a Python notion of "word" misses them. This exact mistake appeared
       three times in one day across two tools, always as a SILENT under-report -- the tool says
       "never proven" about code that proves it, or says nothing at all.
    2. SWEPT must be derived from the worklist, and must be non-empty.
    """
    bad = []
    cases = [
        ("(ref-SWPL::XE_STOA-PID|AddLiquidity patron executor swpair true)", True,
         "hyphenated member -- the 18_SWPLC regression"),
        ("(ref-ATS::HOT-RBT|C_Repurpose patron executor id)", True,
         "hyphenated PREFIX -- the HOT-RBT family"),
        ("(ref-TFT::C_Transfer patron executor receiver id amt true)", True,
         "the ordinary shape, which always worked"),
        ("(ref-TFT::C_Transfer patron sender executor id amt true)", False,
         "executor in slot 3 is the EXECUTEE position -- must NOT count as forwarded"),
        ("(ref-CODEX::A_RegisterCodexIdentity (ref-DALOS::GOV|DALOS|SC_NAME) executor id)", True,
         "the patron is an EXPRESSION -- the 06_TS01-C4 regression"),
        ("(ref-X::C_Y (a b) (c d) executor)", False,
         "executor in slot 3 stays the executee position even with expression args"),
        ("(ref-IGNIS::UC_IgnisPrice \"STOA-PID|C_AddIcedLiquidity\" executor)", False,
         "a price-table KEY in a string is not a call"),
    ]
    pat = r'ref-[A-Za-z0-9|_\-]+::[A-Za-z0-9|_\-]+\s+(?:\([^()]*\)|[\w\-|]+)\s+executor'
    for src, want, why in cases:
        got = bool(re.search(pat, src))
        if got != want:
            bad.append(f"   FORWARDED match on {src!r} = {got}, expected {want}  ({why})")
    # AMBIGUOUS BARE KEYS. Promised in the comment beside the lookup, so it has to be real:
    # a bare INDIRECT key that matches entrypoints in more than one SWEPT module is applying a
    # route-claim written for one module to functions in another. Reported, not fatal, for the
    # pre-existing ones -- each still has to NAME its route in its own @doc, so the hazard is
    # bounded -- but a NEW one has to be file-qualified.
    import glob as _g
    where = {}
    reached = set()
    for f in _g.glob(os.path.join(ROOT, "1_SOVEREIGN", "**", "*.pact"), recursive=True):
        b = os.path.basename(f)
        if b not in SWEPT:
            continue
        reached.add(b)
        for m in re.finditer(r"\(defun\s+([A-Za-z0-9|_\-]+)", open(f, encoding="utf8").read()):
            where.setdefault(m.group(1).split("|")[-1], set()).add(b)
    # THE GLOB IS 1_SOVEREIGN ONLY, AND SWEPT IS A HARDCODED LIST OF 46 BASENAMES.
    # Both are correct today -- every swept module lives under 1_SOVEREIGN -- but a hardcoded list
    # cannot report its own incompleteness, and the day a citizen module joins SWEPT (the citizen
    # Talos, 99_TS02-CPAD.pact, is the obvious candidate) this loop would skip it in silence and
    # its ambiguity check would simply not run. So: assert the glob reached every name in the list.
    unreached = sorted(set(SWEPT) - reached)
    if unreached:
        print("  _executorenforced: SWEPT names not found under 1_SOVEREIGN -- this scan SKIPPED "
              "them: " + ", ".join(unreached))

    ambiguous = sorted(k for k in INDIRECT if "::" not in k and len(where.get(k, ())) > 1)
    if ambiguous:
        print("  _executorenforced: NOTE -- bare INDIRECT key(s) matching >1 swept module: "
              + ", ".join(f"{k} {sorted(where[k])}" for k in ambiguous))
    # A QUALIFIED KEY MUST USE THE **BARE** NAME. The lookup does `bare = name.split("|")[-1]`,
    # so a key written `file.pact::SWP|C_IssueStandard` can never match and the entry is present,
    # readable, and DEAD. I wrote exactly that on 2026-09-22 and the only symptom was the
    # entrypoint still reporting UNPROVEN -- which is the good case. The bad case is a registry
    # full of entries nobody notices are inert.
    for k in sorted(set(INDIRECT) | set(SELF_PROVING)):
        if "::" in k and "|" in k.split("::", 1)[1]:
            bad.append(f"   registry key {k!r} keeps a `MOD|` prefix after `::` -- the lookup "
                       f"strips it, so this entry can NEVER match. Use the bare name.")
    if not SWEPT:
        bad.append("   SWEPT is empty -- --swept would report a confident clean zero")
    if "01_DALOS.pact" not in SWEPT:
        bad.append("   SWEPT does not contain 01_DALOS.pact -- the worklist parse is broken")
    if bad:
        print("SELFTEST FAILED -- _executorenforced\n" + "\n".join(bad))
        return 1
    print(f"  _executorenforced selftest: {len(cases)} forwarding shapes OK, "
          f"SWEPT derived ({len(SWEPT)} modules)")
    return 0


def main():
    if "--selftest" in sys.argv:
        return selftest()
    only = None
    if "--module" in sys.argv:
        only = sys.argv[sys.argv.index("--module") + 1]
    swept_only = "--swept" in sys.argv

    files = sorted(glob.glob(os.path.join(ROOT, "1_SOVEREIGN", "**", "*.pact"), recursive=True)
                   + glob.glob(os.path.join(ROOT, "2_CITIZEN", "**", "*.pact"), recursive=True))
    bad, ok = [], 0
    for f in files:
        base = os.path.basename(f)
        if only and base != only: continue
        if swept_only and base not in SWEPT: continue
        src = open(f).read()
        ms = re.search(r'^\(module\s', src, re.M)
        ms = ms.start() if ms else 0
        caps = {n: t for n, t, i in forms(src, "defcap") if i >= ms}
        defs = {}
        for n, t, i in forms(src, "defun"):
            if i >= ms: defs[n] = t          # module copy wins over the interface declaration
        for n, body in defs.items():
            if not ENTRY.search(n) or n.startswith("P|"): continue
            if "executor:string" not in body[:500]: continue
            v, d = classify(n, body, caps, base)
            if v == "UNPROVEN":
                bad.append((base, n, d))
            else:
                ok += 1

    scope = f"--module {only}" if only else ("swept modules" if swept_only else "whole tree")
    print(f"executor enforcement -- {scope}:  {ok} proven, {len(bad)} UNPROVEN")
    for base, n, d in bad:
        print(f"   {base:<22} {n:<38} {d}")
    if bad:
        print("\n   The canon (StoicSyntax §2.2) requires an executor to be proven directly, or")
        print("   indirectly BY A ROUTE THE FUNCTION'S OWN @doc NAMES. An unenforced executor is")
        print("   not an audit trail -- the caller picks the name, so the event can implicate an")
        print("   account that was never involved.")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
