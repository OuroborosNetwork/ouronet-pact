#!/usr/bin/env python3
"""_unitylive.py -- is Unity being generated correctly, and is the chain still moving?

    python3 REPL/tools/_unitylive.py                                  # mainnet, genesis 1,000,000
    python3 REPL/tools/_unitylive.py --node http://127.0.0.1:1848 --network stoa-mock \
                                     --genesis 820000 --watch 900

THE MOCK NODE IS ISOLATED BY BEING RENAMED. The boundary test restores a live-database backup
into a separate node given A DIFFERENT NETWORK NAME, which mines on CPU to produce its own
blocks. The rename is the isolation: the node cannot peer with mainnet even by accident, which a
firewall rule can always be got wrong about. `--network` is therefore not a convenience -- the
name is both a URL path segment and the `networkId` inside the signed command, and a query
carrying the wrong one fails in a way that looks like a broken contract.

THE TWO OBSERVATIONS THIS EXISTS TO MAKE. Owner ruling, 2026-12-09, on what earns a `coin`
upgrade its green light:

    "the final green light is earned once we deploy it on a mockup chain running locally on the
     server from an extracted backup with an artificially lower unity start blockheight. For
     example we deploy the contracts at a given block then wait 10 15 minutes for that
     blockheight to pass, and observe two things: 1) the deployment don't break and stalled the
     chain  2) once the blockheight passed unity is generated correctly. Then and only then we
     have had passed all the tests."

So the report has exactly two verdicts, and they are kept apart on purpose:

    [1] LIVENESS     every chain is still producing blocks. Sampled TWICE, `--watch` apart.
    [2] CORRECTNESS  past the boundary, the money adds up.

WHY LIVENESS CANNOT BE INFERRED FROM A SINGLE READ. A stalled chain answers `/local` perfectly
well -- `/local` runs against the latest block it has, and a chain that stopped ten minutes ago
still has one. Every figure below would look healthy on a dead chain. The only evidence of
liveness is the height MOVING, which needs two samples separated in time. This is the whole
reason the tool sleeps instead of printing a snapshot.

WHY THE REPL CANNOT SUBSTITUTE FOR EITHER. A REPL has no block production, so it cannot stall;
and `coinbase` is the one path where an abort is not a failed transaction but a halted chain that
can no longer accept its own repair. `unity-harness.repl`'s 661 assertions prove the arithmetic
of the split. They cannot prove that ten real chains kept moving across the boundary.

IT IS READ-ONLY and costs nothing: `/local`, unsigned, every chain.

NOT IN THE GATE -- the gate must run offline (CLAUDE.md), and this needs a node. It is the live
sibling of `unity-harness.repl`, the same way `_vaultsweep.py` is for the two simple vaults.
"""
import base64, hashlib, json, os, sys, time, urllib.request
from decimal import Decimal

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _countersweep import val                      # one definition of "a Pact number"

CHAINS   = [str(c) for c in range(10)]
PREMINE  = Decimal("500000000")
DEFAULT  = "https://node2.stoachain.com"


def arg(flag, default=None):
    return sys.argv[sys.argv.index(flag) + 1] if flag in sys.argv else default


def q(base, chain, code, gas=150_000_000, network="stoa"):
    """One `/local` read on one chain. Returns the data, or {"__ERR__": msg}.

    THE NETWORK NAME GOES IN TWO PLACES and both must match the node: it is a path segment and
    it is the `networkId` inside the command. The mock node is isolated BY BEING RENAMED, so
    getting only one of them right makes a healthy node look like a broken contract."""
    url = f"{base.rstrip('/')}/chainweb/0.0/{network}/chain/{chain}/pact/api/v1/local"
    cmd = json.dumps({"networkId": network, "payload": {"exec": {"data": {}, "code": code}},
                      "signers": [], "meta": {"gasLimit": gas, "chainId": chain,
                      "gasPrice": 1e-8, "sender": "", "ttl": 600,
                      "creationTime": int(time.time()) - 60},
                      "nonce": str(time.time())}, separators=(",", ":"))
    dg = hashlib.blake2b(cmd.encode(), digest_size=32).digest()
    pl = json.dumps({"cmd": cmd, "hash": base64.urlsafe_b64encode(dg).decode().rstrip("="),
                     "sigs": []}).encode()
    try:
        r = urllib.request.Request(url, data=pl, headers={"Content-Type": "application/json"})
        res = json.load(urllib.request.urlopen(r, timeout=120)).get("result", {})
    except Exception as e:                                    # a mock node may be half up
        return {"__ERR__": f"{type(e).__name__}: {e}"}
    if res.get("status") != "success":
        return {"__ERR__": str(res.get("error", {}).get("message", "?"))[:160]}
    return res["data"]


def dec(x):
    v = val(x)
    return Decimal(str(v)) if v is not None else None


def heights(base, network="stoa"):
    return {c: val(q(base, c, '(at "block-height" (chain-data))', network=network))
            for c in CHAINS}


def main():
    base    = arg("--node", DEFAULT)
    network = arg("--network", "stoa")
    genesis = int(arg("--genesis", "1000000"))
    watch   = int(arg("--watch", "180"))
    # BOUND ONCE so no call site can forget the network. The mock node is isolated by being
    # RENAMED, and a query carrying the wrong name fails in a way that reads like a broken
    # contract rather than a misaddressed request.
    Q = lambda c, code: q(base, c, code, network=network)
    bad, warn = [], []

    print("=" * 94)
    print(f"UNITY LIVE CHECK   node={base}   network={network}   "
          f"configured genesis height={genesis:,}")
    print("=" * 94)
    if base != DEFAULT or network != "stoa":
        print("  NOTE: this is NOT the mainnet node. A `--genesis` below 1,000,000 means you are")
        print("        looking at a MOCK chain built for the boundary test -- correct here, and")
        print("        meaningless as a statement about mainnet.")
        print()

    # ── [1] LIVENESS ────────────────────────────────────────────────────────────────────────
    # THE OBSERVATION THAT MATTERS MOST, and the only one that needs two samples. A stalled
    # chain serves /local happily from its last block; every number below would read fine.
    # IT POLLS TO A DEADLINE AND STOPS EARLY, rather than taking two samples `watch` apart.
    #
    # THE FIRST VERSION DID THE SIMPLE THING AND WAS WRONG, caught by running it against mainnet:
    # with a 20s window SIX of ten chains reported "*** STALLED ***" on a chain that was
    # demonstrably healthy. StoaChain's per-chain block time is simply longer than that, so a
    # short window measures the sampling interval, not liveness.
    #
    # A FALSE STALL IS THE EXPENSIVE DIRECTION HERE. This tool's whole job is to say whether it
    # is safe to ship; crying stall on a healthy chain trains an operator to disbelieve it, and
    # then the one real stall is disbelieved too. So a chain is declared moving the MOMENT its
    # height increases, and only a chain that has not moved by the deadline is a failure.
    print(f"[1] LIVENESS -- polling every chain's height until all advance, deadline {watch}s")
    h0 = heights(base, network)
    moved, h1, t0 = {}, dict(h0), time.time()
    while time.time() - t0 < watch:
        time.sleep(min(15, max(1, watch / 12)))
        cur = heights(base, network)
        for c in CHAINS:
            if isinstance(cur.get(c), int):
                h1[c] = cur[c]
                if isinstance(h0.get(c), int) and cur[c] > h0[c] and c not in moved:
                    moved[c] = round(time.time() - t0)
        if len(moved) == len(CHAINS):
            break
    waited = round(time.time() - t0)
    print(f"    {'chain':<7}{'before':>12}{'after':>12}{'advanced':>11}   verdict")
    for c in CHAINS:
        a, b = h0.get(c), h1.get(c)
        if not isinstance(a, int) or not isinstance(b, int):
            print(f"    {c:<7}{'?':>12}{'?':>12}{'?':>11}   UNREADABLE")
            bad.append(f"chain {c}: height unreadable -- {a if not isinstance(a,int) else b}")
            continue
        if c in moved:
            print(f"    {c:<7}{a:>12,}{b:>12,}{b-a:>11}   moving (after {moved[c]}s)")
        else:
            print(f"    {c:<7}{a:>12,}{b:>12,}{b-a:>11}   *** DID NOT ADVANCE ***")
            bad.append(f"chain {c}: no new block in {waited}s ({a:,} -> {b:,}). If this is not a "
                       f"deadline too short for the block time, THE CHAIN IS STALLED -- the "
                       f"failure this whole test exists to catch.")
    print(f"    all ten moving after {waited}s" if len(moved) == len(CHAINS)
          else f"    {len(moved)}/10 advanced within {waited}s")

    # ── THE HEIGHT ADVISOR ──────────────────────────────────────────────────────────────────
    #
    # The ruling says "wait 10 15 minutes for that blockheight to pass", which only works if the
    # mock height was chosen from THIS node's block rate. It will not be mainnet's: the mock
    # mines on CPU, so it may run far faster or far slower, and a height picked by analogy is
    # either a mint that fires during the deploy (testing nothing) or an afternoon of waiting.
    #
    # Measured here rather than assumed, from the two samples just taken on chain 0. It is a
    # rough rate over a short window -- stated as such -- but it is the right order of magnitude,
    # which is all the choice needs.
    want = int(arg("--advise", "12"))
    a0, a1 = h0.get("0"), h1.get("0")
    if isinstance(a0, int) and isinstance(a1, int) and a1 > a0 and waited > 0:
        per_min = (a1 - a0) * 60.0 / waited
        target  = a1 + int(round(per_min * want))
        print()
        print(f"    HEIGHT ADVICE -- chain 0 gained {a1 - a0} block(s) in {waited}s "
              f"(~{per_min:.1f}/min, rough)")
        print(f"      a boundary ~{want} min out is height {target:,}:")
        print(f"        python3 REPL/tools/_coindeploy.py --mock {target}")
        print(f"      Leave room for the four transactions to land FIRST -- if sending them")
        print(f"      takes longer than that, raise --advise and regenerate.")
    elif isinstance(a1, int):
        print()
        print("    HEIGHT ADVICE -- chain 0 did not advance in the window, so no rate could be")
        print(f"      measured. Current height {a1:,}. Sample again with a longer --watch.")
    print()

    # ── [2] WIRING ──────────────────────────────────────────────────────────────────────────
    # THREE STATES, NOT TWO, and conflating them made the first version report ten failures
    # against a perfectly healthy mainnet. `coin.GOV|UNITY|GUARD` does not EXIST until round
    # file 00 lands, so "cannot read it" is the expected answer before the round and a fatal
    # one after it:
    #
    #   capability absent      -> round file 02 has not landed here. A NOTE, not a problem.
    #   present, unregistered  -> FATAL once the coinbase calls the mint: it aborts every block.
    #   present, registered    -> wired.
    print("[2] WIRING -- is the mint reachable, and by coin alone?")
    for c in CHAINS:
        n      = Q(c, "(length (stoa-ns.UNITY.P|UR_CriticalIMP))")
        sealed = Q(c, "(stoa-ns.UNITY.UR_CriticalImpSealed)")
        g      = Q(c, "(coin.GOV|UNITY|GUARD)")
        if isinstance(n, dict) and "__ERR__" in n:
            print(f"    chain {c}: UNITY UNREADABLE -- {n['__ERR__'][:80]}")
            bad.append(f"chain {c}: cannot read UNITY's critical chain")
            continue
        if isinstance(g, dict) and "__ERR__" in g:
            noyet = "no such member" in g["__ERR__"]
            print(f"    chain {c}: critical guards={val(n)}  sealed={sealed}   "
                  + ("coin has no UNITY|MINT yet -- round file 02 NOT landed here" if noyet
                     else f"guard unreadable: {g['__ERR__'][:60]}"))
            (warn if noyet else bad).append(
                f"chain {c}: " + ("`coin.GOV|UNITY|GUARD` does not exist, so round file 00 has "
                                  "not landed on this chain. Expected BEFORE the round; a "
                                  "problem after it."
                                  if noyet else f"coin's guard unreadable: {g['__ERR__'][:80]}"))
            continue
        hv = Q(c, "(contains (coin.GOV|UNITY|GUARD) (stoa-ns.UNITY.P|UR_CriticalIMP))")
        print(f"    chain {c}: critical guards={val(n)}  coin-registered={hv}  "
              f"sealed={sealed}   {'ok' if hv is True else '*** NOT REGISTERED ***'}")
        if hv is not True:
            bad.append(f"chain {c}: coin defines the mint capability but its guard is NOT on "
                       f"UNITY's critical chain. Once the coinbase calls the mint this ABORTS "
                       f"every block -- send round file 02 here.")
    print()

    # ── [3] THE BOUNDARY ────────────────────────────────────────────────────────────────────
    print("[3] BOUNDARY -- which side of Unity genesis is each chain on?")
    past = {}
    for c in CHAINS:
        h = h1.get(c)
        if not isinstance(h, int):
            continue
        uh = h - genesis
        past[c] = uh >= 1
        print(f"    chain {c}: stoa {h:>10,}   unity height {uh:>+11,}   "
              f"{'PAST genesis -- minting' if uh >= 1 else 'before genesis -- no mint expected'}")
    print()

    # ── [4] CORRECTNESS ─────────────────────────────────────────────────────────────────────
    any_past = any(past.values())
    print("[4] CORRECTNESS -- does the money add up?")
    if not any_past:
        print("    SKIPPED: no chain has crossed the boundary yet, so there is nothing to check.")
        print("    Before the boundary the correct behaviour is that NOTHING is minted, which")
        print("    [1] already covers: the chain must keep moving while the mint is a no-op.")
    else:
        for c in CHAINS:
            if not past.get(c):
                continue
            sup = Q(c, "(stoa-ns.UNITY.URH_UnitySupplyAudit)")
            if isinstance(sup, dict) and "__ERR__" in sup:
                print(f"    chain {c}: supply audit UNREADABLE -- {sup['__ERR__'][:80]}")
                bad.append(f"chain {c}: URH_UnitySupplyAudit unreadable")
                continue
            unbacked = dec(sup.get("unbacked"))
            local    = dec(sup.get("local-circulating", sup.get("ledger")))
            print(f"    chain {c}: local-supply {local}   unbacked {unbacked}")
            # UNBACKED IS THE ONE THAT CANNOT BE EXPLAINED AWAY: it is the ledger's own supply
            # figure minus the sum of real balances. Non-zero means Unity was conjured or
            # destroyed without the supply figure following.
            if unbacked is None or unbacked != 0:
                bad.append(f"chain {c}: unbacked = {unbacked}, must be 0. Unity exists that no "
                           f"account holds, or the reverse.")
            if local is not None and local <= 0:
                bad.append(f"chain {c}: past genesis but local supply is {local} -- the chain "
                           f"share is NOT being paid to block producers here.")

        # CHAIN 0 ONLY: the vault and the premine. Both are whole-block figures and both are
        # confined to the home chain by `XE_MintBlock`; seeing them anywhere else is the
        # chain-count multiplication bug.
        if past.get("0"):
            fnd = Q("0", '(stoa-ns.UNITY.UR_Balance "stoa-foundation")')
            vau = Q("0", "(stoa-ns.UNITY.URH_UVV|ScoreAudit)")
            vb  = Q("0", "(stoa-ns.UNITY.UR_Balance stoa-ns.UNITY.UVV|KONTO)")
            f = dec(fnd) if not (isinstance(fnd, dict) and "__ERR__" in fnd) else None
            print(f"    chain 0: foundation holds {f}   (premine is {PREMINE})")
            if f is None:
                warn.append("chain 0: the foundation has no Unity account yet. Expected ONLY if "
                            "the genesis block itself has not been produced since the upgrade.")
            elif f < PREMINE:
                bad.append(f"chain 0: the foundation holds {f}, less than the {PREMINE} premine. "
                           f"The Unity-height-0 branch did not pay.")
            # Read the emission decomposition BEFORE the vault block, which now needs the
            # stake leg to bound what the vault may hold.
            e0 = Q("0", f'(stoa-ns.UNITY.URC_Emissions {h1.get("0")})')
            st = dec(e0.get("stake-emission")) if isinstance(e0, dict) and "__ERR__" not in e0 else None

            if isinstance(vau, dict) and "__ERR__" not in vau:
                drift, books = dec(vau.get("drift")), dec(vau.get("books-drift"))
                bal = dec(vb) if not (isinstance(vb, dict) and "__ERR__" in vb) else None
                supply = dec(vau.get("unity-supply"))
                print(f"    chain 0: vault balance {bal}   books {supply}   "
                      f"drift {drift}   books-drift {books}")
                for nm, v in (("drift", drift), ("books-drift", books)):
                    if v is None or v != 0:
                        bad.append(f"chain 0: vault {nm} = {v}, must be 0.")
                # MONEY MUST BACK THE CLAIMS. The vault's account has to hold at least what its
                # books say it owes; the excess is parked zombie, which is legitimate.
                if bal is not None and supply is not None and bal < supply:
                    bad.append(f"chain 0: the vault's ACCOUNT holds {bal} but its BOOKS promise "
                               f"{supply}. Claims are unbacked.")

                # THE 90% LEG MUST ACTUALLY PAY, AND EVERY CHECK ABOVE PASSES IF IT PAYS NOTHING.
                #
                # That is not a hypothetical. With a vault that never received a credit, `books`
                # and `balance` are both 0, so `drift` is 0, `books-drift` is 0 and
                # `balance >= books` holds; the per-chain test only looks at LOCAL supply, which
                # the miners' 10% satisfies on its own. So the one headline requirement of this
                # round -- *"10 percent split between however many chains there are, and the rest
                # 90 percent inject it in the unity vesta vault"* -- had no assertion anywhere,
                # while four assertions stood around it reporting that the money added up.
                #
                # Read from the deployed module at unity height 1: block 100.00455232346 =
                # 10 x 1.000045523234 (chains) + 90.00409709112 (stake). The stake leg is the
                # vault's, and it is 90% of every block.
                blocks_past = (h1.get("0") or 0) - genesis
                if blocks_past > 0 and bal is not None and st is not None:
                    if bal <= 0:
                        bad.append(
                            f"chain 0: {blocks_past} block(s) past genesis and the VAULT HOLDS "
                            f"{bal}. The 90% stake leg is not being paid -- miners are getting "
                            f"their 10% and the vault's share is going nowhere.")
                    # UPPER BOUND CATCHES THE DANGEROUS DIRECTION. `stake-emission` rises slowly
                    # with height, so the CURRENT value is an over-estimate of every earlier
                    # block's -- which makes `blocks_past x st` a ceiling the honest case cannot
                    # exceed. Breaching it means Unity was minted more than once per block, which
                    # is precisely what a stale chain count does.
                    elif bal > st * Decimal(blocks_past):
                        bad.append(
                            f"chain 0: the vault holds {bal}, more than the {st} x {blocks_past} "
                            f"= {st * Decimal(blocks_past)} ceiling for blocks since genesis. "
                            f"Unity is being minted more than once per block.")
            else:
                bad.append("chain 0: URH_UVV|ScoreAudit unreadable")

            # THE BRAID IDENTITY at the current height -- the arithmetic the home-chain
            # confinement exists to preserve.
            e = Q("0", f'(stoa-ns.UNITY.URC_Emissions {h1.get("0")})')
            if isinstance(e, dict) and "__ERR__" not in e:
                ch, st = dec(e.get("chain-emission")), dec(e.get("stake-emission"))
                fo, tot = dec(e.get("foundation-emission")), dec(e.get("block-emission"))
                n = val(e.get("chains"))
                lhs = ch * Decimal(n) + st + fo
                print(f"    chain 0: {n} x {ch} + {st} + {fo} = {lhs}   (block emission {tot})")
                if lhs != tot:
                    bad.append(f"the braid identity FAILS at height {h1.get('0')}: {lhs} != "
                               f"{tot}. The chain count UNITY was deployed against is stale.")
    print()
    print("=" * 94)
    for w in warn:
        print("  NOTE  " + w)
    if bad:
        print(f"UNITY LIVE CHECK: {len(bad)} PROBLEM(S)")
        for b in bad:
            print("   *** " + b)
        print()
        print("  If any chain STALLED, nothing ships. That is the failure this test exists for,")
        print("  and it is unrecoverable on mainnet: a halted chain cannot accept its own fix.")
        return 1
    # THE SUMMARY STATES ONLY WHAT WAS ACTUALLY CHECKED. The first version printed "every chain
    # advanced, the mint is wired, and past the boundary the money adds up" unconditionally --
    # including on a chain where the round had not landed and nothing had crossed the boundary,
    # so two thirds of that sentence were false while the tool said GREEN. A verdict that
    # overstates its own coverage is how a passing check stops meaning anything.
    wired = not any("not landed" in w for w in warn)
    print("UNITY LIVE CHECK GREEN")
    print("   [1] liveness    every chain produced a new block")
    if wired:
        print("   [2] wiring      coin's guard is registered on every chain")
    else:
        print("   [2] wiring      NOT YET WIRED -- round file 02/04 has not landed (see NOTEs above).")
        print("                   That is the expected state BEFORE the round, and it is NOT")
        print("                   a pass of the ruling's second observation.")
    print("   [4] correctness " + ("the money adds up past the boundary" if any_past else
                                   "NOT CHECKED -- no chain has crossed Unity genesis yet"))
    if not (wired and any_past):
        print()
        print("   SO THIS IS NOT THE GREEN LIGHT. The ruling's second observation -- Unity is")
        print("   generated correctly once the blockheight has passed -- cannot be satisfied")
        print("   until the round is on a chain that then crosses the boundary. That is what")
        print("   the MOCK round is for: `_coindeploy.py --mock <height>`.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
