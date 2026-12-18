#!/usr/bin/env python3
"""_mocknet.py -- a round that ships `coin` must carry a real mocknet sign-off.

    python3 REPL/tools/_mocknet.py --check                     offline, in the gate
    python3 REPL/tools/_mocknet.py --presend Deploy/PureV69    REFUSES until the run is recorded
    python3 REPL/tools/_mocknet.py --template Deploy/PureV69   write a blank sign-off

WHERE FATALITY BELONGS, AND WHY NOT IN THE GATE FOR AN UNSENT ROUND. The first version failed the
gate the moment a round shipping `coin` had no sign-off. That is the wrong place for it. The node
work is frequently owned by somebody other than whoever is writing contracts -- it was on the day
this was written -- so the gate would have gone red for days on an obligation the person reading
it could not clear. This repo has already recorded what that does to a check: a failure that is
routine stops being read, and then the real one is missed too.

So the fatality follows the ACT that needs the evidence:

    unsent round, no sign-off     PENDING. Printed on every gate run, blocks nothing.
    SEALED round, no sign-off     FATAL. It reached mainnet without the test; the rule was
                                  skipped, not inapplicable.
    sign-off present but unfilled
    or not GREEN                  FATAL, always. A record that says nothing is worse than none.
    `--presend`                   REFUSES unless there is a complete, GREEN record.

`--presend` is the gate that actually matters, and it is the one to run with your hand on the
send button.

WHAT IT ENFORCES. Owner ruling, 2026-12-09, canon in
`OuronetInformational/HOW-MOCKNET-TESTING-WORKS.md`: any change to `coin` is verified by cloning
the live chain onto a single segregated node under a DIFFERENT NETWORK NAME, deploying the whole
pipeline against it, and watching whether the chain keeps mining and whether the new behaviour is
correct past the target block.

    "This is a higher-end tier testing, only done when modifications involve the coin module,
     which can potentially break the network. And we want for the bugs to break the 'mockup'
     network, not observe all of a sudden that the live network is fucked."

WHY `coin` AND NOTHING ELSE. It is the only module whose code runs UNATTENDED ON EVERY BLOCK --
`coin.coinbase` is called by the miner, not by a user. Every other module can at worst break a
transaction. `coin` can break BLOCK PRODUCTION, and that is uniquely unrecoverable: a halted
chain cannot accept its own repair, because a transaction needs a block. StoaChain paid ~16h and
a fleet-wide rollback for that on 2026-11-09, over one schema column read on the coinbase path.

WHY IT IS A CHECK AND NOT A PARAGRAPH. "Only done when modifications involve the coin module" is
a rule about when a HUMAN must do something, and this repo has a long record of what happens to
those: the event ruling, the patron-slot registry, the figure claims in CLAUDE.md. Six weeks and
it is prose nobody acts on. So the trigger is detected from the round's own files.

WHAT IT CANNOT CHECK, AND WHY THAT IS THE POINT. It cannot verify a mocknet run HAPPENED. No
offline tool can; the evidence is a node that no longer exists. So this is deliberately the same
shape as `_auditdelta.py`'s JUDGEMENT block: facts are generated, judgement is WRITTEN, and a
missing one fails the build on purpose. What it CAN do is refuse an UNFILLED form -- a template
committed with its placeholders intact would otherwise turn the whole mechanism into a tick-box
that passes while saying nothing.
"""
import io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEPLOY = os.path.join(ROOT, "Deploy")
CANON = "OuronetInformational/HOW-MOCKNET-TESTING-WORKS.md"
SIGNOFF = "MOCKNET-SIGNOFF.md"

# Rounds that ship `coin` and are EXEMPT, each with the reason. A round is also exempt once it
# carries `SHIPPED.json` -- sealing is the record that it reached mainnet, and re-litigating a
# landed round's testing is archaeology, not a gate.
PREDATES = {
    "PureV26": "SENT 2026-11-09, three weeks before the mocknet ruling existed. It is also the "
               "round that CAUSED the ruling: it added `dormant-claim-count` to the UrStoa vault "
               "schema, the coinbase read the column on a row that predated it, chain 0 stopped "
               "producing blocks, and the repair could not be submitted because a transaction "
               "needs a block. ~16h and a fleet-wide rollback. Demanding a sign-off for it now "
               "would be a gate failure about the past.",
}

# The fields a sign-off must carry. A record that omits any of them is not evidence of anything.
REQUIRED = [
    ("backup-taken",   "when the live database was dumped -- a clone of stale data is a "
                       "different test from a clone of the rows the upgrade will actually meet"),
    ("network-name",   "the mock network's name, which must NOT be mainnet's: the rename IS the "
                       "isolation"),
    ("node",           "where the segregated node was reachable"),
    ("target-block",   "the height the new behaviour was gated on during the run"),
    ("transactions",   "which transactions were sent, in order -- a partial pipeline tests a "
                       "sequence that will never happen"),
    ("observation-1",  "did the chain keep mining? Two samples separated in time; a stalled "
                       "chain serves /local happily from its last block"),
    ("observation-2",  "past the target block, was the new behaviour correct?"),
    ("operator",       "who watched it"),
    ("verdict",        "GREEN, or it does not ship"),
]
PLACEHOLDER = re.compile(r'<[^>\n]{2,}>|\bTODO\b|\bFIXME\b|\bXXX\b|\.\.\.$')


def rounds_shipping_coin():
    """Which rounds declare `(module coin ...)` in any transaction they ship.

    WALKS THE ROUND RECURSIVELY, AND THAT IS NOT A TIDY-UP. This used `os.listdir(round)` and so
    only ever saw `.pact` files sitting flat in the round directory. PureV69 splits its
    transactions into `mainnet/` and `homunculus/` subfolders -- so the listing returned two
    directory names and a `.md`, matched no `.pact` at all, and `--presend` answered:

        mocknet --presend: PureV69 does not ship `coin` -- no mocknet run is required.

    about a round whose files 02 and 05 are BOTH `coin`. The one check standing between a coin
    upgrade and mainnet waved it through, with exit 0, on the grounds that it had found nothing.

    That is the third time this shape has appeared: `_liveinterfaces.py` globbed `*_deploy.pact`
    at the round root and reported "emits 0 interface(s)"; its tree scan omitted `0_Stoa/` and so
    held no `stoa-ns` interface to compare against. An empty scan is not a clean verdict, and a
    tool that cannot tell them apart is worse than no tool -- it answers the question it was
    asked, confidently, having never looked.
    """
    out = []
    for d in sorted(os.listdir(DEPLOY)):
        p = os.path.join(DEPLOY, d)
        if not os.path.isdir(p):
            continue
        pacts = []
        for root, _dirs, files in os.walk(p):
            for f in files:
                if f.endswith(".pact"):
                    pacts.append(os.path.relpath(os.path.join(root, f), p))
        for f in sorted(pacts):
            try:
                src = io.open(os.path.join(p, f), encoding="utf8", errors="replace").read()
            except OSError:
                continue
            if re.search(r'^\(module\s+coin\s', src, re.M):
                out.append((d, f))
                break
    return out


def template(round_dir):
    name = os.path.basename(round_dir.rstrip("/"))
    txt = f"""# {name} — MOCKNET SIGN-OFF

> Required because this round ships `coin`. See
> [`{CANON}`](../../{CANON}) for why, and for the procedure.
>
> **This is a WRITTEN JUDGEMENT, not a generated artefact.** No offline tool can verify that a
> mocknet run happened — the evidence is a node that no longer exists. `_mocknet.py --check`
> can only refuse a MISSING or UNFILLED one. Replace every `<…>` below; placeholders left in
> place fail the gate, because a tick-box that passes while saying nothing is worse than no
> check at all.

backup-taken: <when the live database was dumped, e.g. 2026-12-09 14:20 UTC>
network-name: <the mock network's name — must NOT be mainnet's>
node: <url the segregated node answered on>
target-block: <the height the new behaviour was gated on for this run>
transactions: <which files were sent, in order, and to which chains>
operator: <who watched it>

## observation-1 — did the chain keep mining?

observation-1: <PASS or FAIL, in one line — e.g. "PASS, all ten chains advanced over 6 min">

<Then the detail: heights before and after, per chain, with the interval. TWO SAMPLES SEPARATED
IN TIME — a stalled chain serves /local perfectly well from its last block, so every other
figure reads healthy on a dead chain. Note anything seen in the logs: `hash not blessed`,
`Key not found in object`, an aborting coinbase.>

## observation-2 — was the new behaviour correct past the target block?

observation-2: <PASS or FAIL, in one line>

<Then the FIGURES, not a yes. For Unity: the per-chain share reaching producers on every chain,
whole-block shares on the home chain ONLY, the vault's money and books moving together,
`unbacked = 0`, and the braid identity exact.>

## verdict

verdict: <GREEN, or it does not ship>

<If anything stalled, say so and stop. The round is cheap to rebuild; a halted mainnet is not.>
"""
    path = os.path.join(ROOT, round_dir, SIGNOFF)
    if os.path.exists(path):
        print(f"mocknet: {os.path.relpath(path, ROOT)} already exists -- not overwriting.")
        return 1
    io.open(path, "w", encoding="utf8").write(txt)
    print(f"mocknet: wrote {os.path.relpath(path, ROOT)} -- fill it in from a real run.")
    return 0


def main():
    if "--presend" in sys.argv:
        i = sys.argv.index("--presend")
        if i + 1 >= len(sys.argv):
            sys.exit("usage: _mocknet.py --presend Deploy/PureVnn")
        return presend(sys.argv[i + 1])
    if "--template" in sys.argv:
        i = sys.argv.index("--template")
        if i + 1 >= len(sys.argv):
            sys.exit("usage: _mocknet.py --template Deploy/PureVnn")
        return template(sys.argv[i + 1])

    coin_rounds = rounds_shipping_coin()
    print(f"mocknet: {len(coin_rounds)} deploy round(s) ship `coin`")
    bad, pending = [], []
    for d, f in coin_rounds:
        p = os.path.join(DEPLOY, d)
        sealed = os.path.exists(os.path.join(p, "SHIPPED.json"))
        if d in PREDATES:
            print(f"   {d:10s} ({f})  EXEMPT -- predates the ruling")
            continue
        if sealed and not os.path.exists(os.path.join(p, SIGNOFF)):
            # SEALED MEANS SENT. A round that reached mainnet carrying `coin` with no sign-off is
            # not a pending obligation, it is a process failure that already happened -- and it is
            # the one state this tool must never let pass quietly.
            print(f"   {d:10s} ({f})  *** SEALED WITH NO {SIGNOFF} ***")
            bad.append(f"{d} is SEALED -- it reached mainnet -- and ships `coin` with no "
                       f"{SIGNOFF}. The mocknet run is not optional for `coin`; a round that "
                       f"shipped without one means the rule was skipped, not that it did not "
                       f"apply. Add the record, or add {d} to PREDATES with the reason.")
            continue
        sp = os.path.join(p, SIGNOFF)
        if not os.path.exists(sp):
            # PENDING, NOT FATAL -- and the distinction is deliberate. See the note on WHERE
            # FATALITY BELONGS in this file's header: a round that has not been sent and has not
            # been mocknet-tested yet is an ordinary mid-flight state, often with the node work
            # owned by somebody else entirely. Failing the gate for it would make the gate red
            # for days on an obligation the person reading it cannot clear -- and this repo has
            # already recorded what that does: "a check whose failure is routine stops being
            # read". It is `--presend` that refuses, because SENDING is the act that needs the
            # evidence.
            pending.append(d)
            print(f"   {d:10s} ({f})  PENDING -- no {SIGNOFF} yet, and the round is unsent")
            continue
        txt = io.open(sp, encoding="utf8").read()
        missing = [k for k, _ in REQUIRED
                   if not re.search(r'^\s*' + re.escape(k) + r'\s*:\s*\S', txt, re.M)]
        # AN UNFILLED FORM IS WORSE THAN A MISSING ONE: it reads as done. Only lines that
        # actually carry a field are inspected, so prose quoting `<…>` in the guidance above
        # does not trip it.
        unfilled = [k for k, _ in REQUIRED
                    for m in [re.search(r'^\s*' + re.escape(k) + r'\s*:\s*(.+)$', txt, re.M)]
                    if m and PLACEHOLDER.search(m.group(1).strip())]
        verdict = re.search(r'^\s*verdict\s*:\s*(.+)$', txt, re.M)
        if missing:
            print(f"   {d:10s} ({f})  *** {SIGNOFF} INCOMPLETE ***")
            bad.append(f"{d}/{SIGNOFF} is missing field(s): " + ", ".join(missing)
                       + ". Each one is there because a record without it is not evidence: "
                       + "; ".join(f"`{k}` -- {why}" for k, why in REQUIRED if k in missing))
        elif unfilled:
            print(f"   {d:10s} ({f})  *** {SIGNOFF} STILL A TEMPLATE ***")
            bad.append(f"{d}/{SIGNOFF} still has placeholders in: " + ", ".join(unfilled)
                       + ". A committed template passes a shallow check while recording "
                         "nothing, which is the one outcome worse than having no check.")
        elif not verdict or "GREEN" not in verdict.group(1).upper():
            print(f"   {d:10s} ({f})  *** verdict is not GREEN ***")
            bad.append(f"{d}/{SIGNOFF} records verdict '{verdict.group(1).strip() if verdict else '?'}'. "
                       f"If the mocknet run was not green, the round does not ship.")
        else:
            print(f"   {d:10s} ({f})  signed off -- {verdict.group(1).strip()[:48]}")

    # THE REGISTRY MUST NOT OUTLIVE ITS SITES. `_patronslots.py` carried five entries whose
    # sites had gone, and a written excuse bound to a name is inherited by whatever reuses it.
    live = {d for d, _ in coin_rounds}
    for d in sorted(set(PREDATES) - live):
        bad.append(f"PREDATES registry names {d}, which no longer ships `coin`. Drop the entry.")
        print(f"   *** ORPHAN *** PREDATES has {d}, which ships no coin artefact")

    if bad:
        print()
        for b in bad:
            print("   *** " + b)
        print()
        print(f"   Canon: {CANON}")
        return 1
    if pending:
        print()
        print(f"   PENDING, not blocking: {', '.join(pending)} must be mocknet-tested BEFORE "
              f"being sent.")
        print(f"   `--presend Deploy/<round>` refuses until it is. Canon: {CANON}")
        return 0
    print("mocknet: clean -- every round shipping `coin` carries a GREEN sign-off.")
    return 0


def presend(round_dir):
    """THE REFUSAL THAT MATTERS. Run this immediately before sending a round that ships `coin`."""
    d = os.path.basename(round_dir.rstrip("/"))
    p = os.path.join(DEPLOY, d)
    if not os.path.isdir(p):
        sys.exit(f"mocknet --presend: no such round Deploy/{d}")
    ships = any(d == r for r, _ in rounds_shipping_coin())
    if not ships:
        print(f"mocknet --presend: {d} does not ship `coin` -- no mocknet run is required.")
        return 0
    sp = os.path.join(p, SIGNOFF)
    if not os.path.exists(sp):
        print(f"mocknet --presend: *** REFUSED *** {d} ships `coin` and has no {SIGNOFF}.")
        print()
        print("  `coin.coinbase` runs unattended on every block. It is the only module that can")
        print("  stop block production, and a halted chain cannot accept its own repair, because")
        print("  a transaction needs a block. StoaChain paid ~16h and a fleet-wide rollback for")
        print("  that on 2026-11-09 over one schema column.")
        print()
        print(f"  Clone the chain and run it: {CANON}")
        print(f"  Then record it:  python3 REPL/tools/_mocknet.py --template Deploy/{d}")
        return 1
    # Reuse the same strictness the gate applies to a sign-off that EXISTS.
    rc = main_check_one(d, p, sp)
    if rc:
        print(f"mocknet --presend: *** REFUSED *** {d}'s {SIGNOFF} is not a GREEN record.")
        return 1
    print(f"mocknet --presend: {d} carries a GREEN mocknet sign-off. Clear to send.")
    return 0


def main_check_one(d, p, sp):
    """-> 0 if the sign-off at <sp> is complete, filled and GREEN; 1 otherwise, with reasons."""
    txt = io.open(sp, encoding="utf8").read()
    missing = [k for k, _ in REQUIRED
               if not re.search(r'^\s*' + re.escape(k) + r'\s*:\s*\S', txt, re.M)]
    unfilled = [k for k, _ in REQUIRED
                for m in [re.search(r'^\s*' + re.escape(k) + r'\s*:\s*(.+)$', txt, re.M)]
                if m and PLACEHOLDER.search(m.group(1).strip())]
    verdict = re.search(r'^\s*verdict\s*:\s*(.+)$', txt, re.M)
    if missing:
        print(f"   missing field(s): {', '.join(missing)}")
        return 1
    if unfilled:
        print(f"   still a template in: {', '.join(unfilled)}")
        return 1
    if not verdict or "GREEN" not in verdict.group(1).upper():
        print(f"   verdict is not GREEN: {verdict.group(1).strip() if verdict else '(absent)'}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
