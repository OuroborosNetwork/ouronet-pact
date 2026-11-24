#!/usr/bin/env python3
"""Emit and verify the PureV39 hand-deploy round -- SINGLE-SCORE AGENCIES, FLAT LANES, AND THE
TEMPLATE RULE A DELEGATION VAULT ALWAYS HAD ON PAPER.

THREE OWNER RULINGS OF 2026-11-24, and the contract enforced none of them.

1] EVERY AGENCY ON A VAULT IS AN INSTANCE OF THE SAME TEMPLATE -- same asset, same score shape.
   *"If we mix different scores, then the DSA logic and vision is busted."* A delegation vault's
   agencies are competing offers of ONE thing, which is what makes choosing between operators a
   choice about the OPERATOR. `FVT|XE>ADMIT-DELEGATION` required only that the anchor rung carried
   SOME aqpool link -- any pool, any asset, any model; its own comment says *"All class/LP rules
   are bypassed here."* `CC_IssueAgency` was consistent only because it DERIVES everything from
   the template; `CC_OpenAgency` takes the pool, the entity and the collectable as ARGUMENTS and
   cross-checked none of them. `UEV_AgencyMatchesTemplate` now gates BOTH doors from
   `DSA|C>OPEN-AGENCY`, matching on DERIVED properties because identity is not recorded: no score
   or triplet row carries a back-pointer to the model it came from. It had to live in DSA, not
   RPS -- RPS is four modules ahead of `DSA|T|Template`.

2] ONE LADDER PER VAULT, PINNED BY THE MANAGER AT DEFINE. *"not derived from the first opened
   agency, but rather it is something the vault manager defines."* `FVT|RewardAggregate` gains
   `dsa-family-id`, stored on RPS's own row for the same layering reason.

   THE PIN HAS THREE STATES AND BINDS LADDER LANES ONLY. BAR already means NOT A DELEGATION VAULT
   on disk -- every ordinary aggregator, every row written before this round -- so a vault its
   manager declared LADDERLESS needs a sentinel of its own (`CT_DSA_FLAT`); collapsing it onto BAR
   would leave exactly those vaults unpinned, free to take a ladder lane on any family and then a
   second on a different one. And the first spelling of the guard REFUSED the thing the owner
   asked for -- *"i want to inject vesta to the custodians, it would be split across the whole
   total of the score, regardless of its quality"* -- because a PLAIN lane carries family BAR BY
   ENFORCEMENT, so on a pinned vault both disjuncts were false. A lane with no ladder cannot
   disagree with the pinned one. The payout side needed NO change: the ladder route is one
   condition (`URC_IzLadderLeg`: MULTIPLET_BASE *and* TRIPLET), so a PLAIN lane already paid one
   token, whole amount, weighted by the sum of every rung's deb.

3] SINGLE-SCORE AGENCIES. *"triplet was a case of our current vault design ... But triplet is not
   the only allowed"*. FIVE sites hardcoded triplet. The shape now lives in AQP-SCORE, which owns
   both tables -- five `URC_ScoreEntity*` readers plus `XE_CreateFvtLinksForEntity` -- and the
   consumers ASK. Two of the five were silent rather than loud:
     - `XI_AddScoreEntity fvt-id CT_SCORE_ENTITY_TRIPLET` would have INSERTED A SINGLE SCORE AS A
       TRIPLET, after which every collect dispatching on entity type reads three rungs that were
       never written;
     - three literal `XE_CreateFvtLink` calls would have written NO fvt-link at all for a single
       score -- a half-admitted member, not an abort.
   THE FIFTH IS WHY THE TEST IS END-TO-END AND NOT A GREP. `URC_AgencyQuintessence` is read by the
   TERMINAL open gate, so a single-score agency got all the way through -- pool issued, score
   minted, member admitted, delegation on, collateral STAKED -- and then died on a bare read of
   `SCR|T|Triplet`. Four of RPS's apparent twins turned out ALREADY correct (they branch on
   score-entity-type), which is why grepping the rung readers finds more noise than signal.

   DOUBLETS AND QUADRUPLETS ARE NOT HERE AND THAT IS A CONTRACT LIMIT, not an omission:
   `CT_SCORE_MODEL_SINGLE` (1) and `CT_SCORE_MODEL_TRIPLET` (3) are the only entity types,
   `SCR|Triplet` has three NAMED slots. The new readers return LISTS so the consumers do not
   change again if that day comes.

4] BORN, NOT CONVERTED. `C_DefineDelegationVault` is refused on a vault that already has members,
   and validates the model and family AT DEFINE rather than at the first operator's open -- which
   was far too late: the vault looked defined, listed as delegated, and failed for someone who did
   nothing wrong. The family is OPTIONAL, and that was decided by MEASUREMENT: demanding one
   refused a shape THREE OF THE FIVE DSA HARNESSES ALREADY USE.

    six interfaces bumped, to fixpoint (`_ifacecascade.py`):
      AcquisitionSchemasV6->V7   AcquisitionScoresV10->V11
      AcquisitionRewardPerShareV10->V11   AcquisitionVacateV8->V9   DsaV7->V8
      TalosStageTwo_ClientThreeV11->V12
    `AcquisitionPoolsV5` is NOT among them -- its PureV38 body is byte-identical to the chain
    (`identical: true`), so it ships pinned, co-hosted in a file this round carries for a modref
    rename.

    ONE TABLE REPAIR REQUIRED. `FVT|T|RewardAggregate` gains `dsa-family-id`, and
    `with-default-read` defaults an absent ROW, not an absent FIELD. `UR_FVT|DsaFamilyId` is
    defaulting, so every reader is correct BEFORE the backfill runs and an un-backfilled vault
    simply reads BAR = "not a delegation vault" -- which is the right answer for 13 of the 14.
    The 14th is Custodians, and for IT the backfill is not cosmetic: unrepaired, its ladder is
    unpinned and `UEV_AddRewardLinkContext` would admit a second family.
    `14_backfill_dsa_family.pact` ASKS before writing (`(= {} (read tbl k ["field"]))`, the
    predicate PureV28 established on chain) so a re-run is a no-op, and it pins the live
    Custodians vault to its OURO ladder in the same pass.

    python3 REPL/tools/_purev39.py --plan | --write | --check
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV39")
ROUND_NAME = "2026-11-v39-single-score-and-flat-lanes"

# EVERY MODULE THIS ROUND MUST SHIP, declared rather than derived, so a planner change that
# silently widens or narrows the round is caught here rather than on chain. Both are selected by
# the DsaV5 interface scoping; stating them is the cross-check, not the mechanism.
EXPECTED = {
    # the interface that started the cascade -- three new fields on AQP|Schema, two on DSA|Agency,
    # and the new DSA|OperatorAgency row shape
    "00_AQP-SCHEMAS.pact",
    # every module naming those schemas, i.e. the whole AQP family, plus the two that name the
    # bumped Pools/Scores/RPS/Vacate interfaces
    "01_ANK.pact", "02_SCORE.pact", "03_AQP.pact", "04_RPS.pact", "04b_RPSC.pact",
    "05_FVT.pact", "06_VCT.pact", "07_MTX-AQP.pact", "08_DSA.pact", "08b_EVCT.pact",
    "09_AQP-INFO.pact",
    # Talos: the shape-agnostic CC_IssueAgency and the bumped TalosStageTwo_ClientThreeV12.
    #
    # `01_TS02-C1.pact` IS DELIBERATELY ABSENT, and it was in PureV38's set. V38 bumped
    # AcquisitionPoolsV4->V5 and TS02-C1 names Pools; V39 does not bump Pools (its V5 body is
    # byte-identical to the chain), and TS02-C1 names NO other interface this round touches --
    # verified by grepping all seven names, which returns `AcquisitionPoolsV5` alone. So it is
    # correctly out of scope rather than forgotten, which is the distinction this EXPECTED set
    # exists to make.
    "04_TS02-C3.pact",
    # citizen consumers of the bumped Talos interface
    "03_DSP+.pact", "04_AQP-BOOT.pact",
    # AppReads -- modref renames only, no behaviour change
    "13_O-UI-THIRTEEN.pact", "14_O-UI-FOURTEEN.pact", "15_O-UI-FIFTEEN.pact",
}


def _load(name):
    spec = importlib.util.spec_from_file_location(
        name, os.path.join(os.path.dirname(os.path.abspath(__file__)), name + ".py"))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


# THE SHARED ROUND MACHINERY LIVES IN `_purev10`, not in `_deploybundle` -- the bundler plans,
# `_purev10` runs the scoped emit. Retargeted at THIS round rather than copied, which is also
# how `_purev31.py` does it.
_v10 = _load("_purev10")
_v10.ROUND_NAME = ROUND_NAME
_v10.ROUND_FOLDER = DEST


def _sources(body):
    return re.findall(r"^;; ===== (\S+\.pact) =+$", body, re.M)


def _check_expected(files):
    """Every module in EXPECTED must appear in exactly one emitted transaction, and nothing else.

    The round's composition is the thing most able to be wrong without anything saying so --
    see the docstring on `08_DSA.pact`. Both directions are checked: a MISSING module is the
    failure that shipped a wrong constant, and an UNEXPECTED one means the cascade grew and
    nobody re-read it."""
    got = set()
    for body in files.values():
        got |= {os.path.basename(s) for s in _sources(body)}
    missing, extra = EXPECTED - got, got - EXPECTED
    if missing or extra:
        for m in sorted(missing):
            print(f"  MISSING from the round: {m}")
        for e in sorted(extra):
            print(f"  UNEXPECTED in the round: {e}")
        sys.exit("PureV39: the emitted module set does not match EXPECTED. "
                 "Fix the round entry, or update EXPECTED and say why.")


def scoped():
    files, manifest = _v10._run_scoped_round()
    out, n = {}, 0
    for _, body in files.items():
        n += 1
        body = re.sub(r"^;; OURONET DEPLOY -- file \d+ of \d+$",
                      f";; OURONET DEPLOY -- file {n} of {len(files)}"
                      f"   ·   ouronet-ns   ·   CHAIN 0 ONLY",
                      body, count=1, flags=re.M)
        out[f"{n:02d}_deploy.pact"] = body
    _check_expected(out)
    return out, manifest


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "--plan"
    files, manifest = scoped()
    total = sum(len(b.encode("utf8")) for b in files.values())

    if mode == "--plan":
        for n in sorted(files):
            b = files[n]
            mods = re.findall(r'^\(module\s+(\S+)', b, re.M)
            ifaces = re.findall(r'^\(interface\s+(\S+)', b, re.M)
            print(f"  {n}  chain 0  {len(b.encode('utf8')):>8,} B   "
                  f"interfaces={ifaces or '-'}  modules={mods}")
        print(f"  TOTAL {total:,} B across {len(files)} transaction(s)")
        return 0

    if mode == "--write":
        os.makedirs(DEST, exist_ok=True)
        for n, b in files.items():
            io.open(os.path.join(DEST, n), "w", encoding="utf8").write(b)
        io.open(os.path.join(DEST, "MANIFEST-round.md"), "w", encoding="utf8").write(manifest)
        print(f"wrote {DEST} -- {len(files)} transaction(s), {total:,} bytes, + MANIFEST-round.md")
        return 0

    if mode == "--check":
        bad = []
        for n, b in files.items():
            p = os.path.join(DEST, n)
            if not os.path.isfile(p):
                bad.append(f"MISSING  {n}")
            elif io.open(p, encoding="utf8").read() != b:
                bad.append(f"STALE    {n}")
        bad += [f"ORPHAN   {f}" for f in os.listdir(DEST)
                if re.match(r"^\d+_deploy\.pact$", f) and f not in files]
        mp = os.path.join(DEST, "MANIFEST-round.md")
        if not os.path.isfile(mp):
            bad.append("MISSING  MANIFEST-round.md")
        elif io.open(mp, encoding="utf8").read() != manifest:
            bad.append("STALE    MANIFEST-round.md")
        if bad:
            for x in bad:
                print("  " + x)
            print("\nPureV39 is STALE. Regenerate: python3 REPL/tools/_purev38.py --write")
            return 1
        print(f"PureV39: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
