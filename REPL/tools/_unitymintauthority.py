#!/usr/bin/env python3
"""_unitymintauthority.py -- the five definitions that, if removed, STOP BLOCK PRODUCTION FOREVER.

    python3 REPL/tools/_unitymintauthority.py --check     (offline, fatal in the gate)

WHY THIS EXISTS. Once `coin.coinbase` mints native Unity, the mint is on the one path in the
system with no error tolerance and, by owner ruling, NO KILL SWITCH:

    "Once it's on, it's on, same as stoa. There's no kill switch on stoa, there shouldn't be any
     on unity."                                                        -- owner, 2026-11-19

A single paused block would break the derived-height identity `unity_height = stoa_height -
1,000,000` permanently, and nothing could repair it. So the remedy for a mistake is to UPGRADE
`UNITY` -- one module, one namespace, atomic, not a block missed. That remedy only exists while
the WIRING holds. Break the wiring and there is no remedy at all, because the chain stops and a
transaction needs a block.

THE WIRING IS FIVE DEFINITIONS ACROSS THREE FILES, and nothing else in the repo would notice any
of them disappearing:

  1] `coin` defines `(defcap UNITY|MINT ...)`        -- the capability the coinbase holds
  2] `coin` defines `(defun GOV|UNITY|GUARD ...)`    -- the capability guard built from it,
                                                        registered on UNITY's critical chain
  3] `UNITY` defines `(defun XE_MintBlock ...)`      -- what the coinbase calls
  4] ...and `XE_MintBlock` opens with `(P|UEV_IMC-Critical)` -- the gate that makes 1+2 mean
                                                        something. Delete the gate and the mint
                                                        becomes PUBLIC; delete 1 or 2 and the
                                                        gate can never be satisfied again.
  5] `stoa-ns.UnityMakerV2` declares `XE_MintBlock`  -- without the declaration there is no
                                                        modref path, and `coin` would have to
                                                        dot-call UNITY, which the canon forbids
                                                        and which would pin UNITY's hash into
                                                        `coin` for ever.

RENAMING IS AS FATAL AS DELETING, which is why this matches on the NAMES. A capability guard is
identified by the capability it names; rename `UNITY|MINT` and `GOV|UNITY|GUARD` builds a
DIFFERENT guard, which is not the one registered in UNITY's critical chain -- and that chain is
LATCHED SHUT by `A_SealImp`, so the new one can never be registered. The failure is not
"authorisation denied", it is every chain stopping with no way back in.

WHY A CHECK AND NOT A COMMENT. The handoff asked for exactly this, in these words: *"Guard this
with a repo check that fails the gate if either disappears -- twenty lines... 'Never tinker with
it' must be mechanical, not remembered; the event ruling proves what happens to a hand-kept
invariant over six weeks."*

WHAT IT DELIBERATELY DOES NOT CHECK. The handoff also asked that `P|A_RemoveIMP` be a NO-OP. That
requirement is SUPERSEDED and enforcing it would be wrong: the mint moved to a SEPARATE, latched
critical chain, so nothing reachable from the ordinary chain's remove can stop a block, and
UNITY's own docstring explains why neutering it was a poor answer twice over. What IS checked is
the property that replaced it -- that the critical chain is APPEND-ONLY: `P|A_AddCriticalIMP` is
its only writer, and no remove/set sibling exists to reopen the door.
"""
import io, os, re, sys

ROOT  = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
COIN  = os.path.join(ROOT, "00_StoaSandbox", "coin.pact")
UNITY = os.path.join(ROOT, "0_Stoa", "unity", "01_UNITY.pact")
IFACE = os.path.join(ROOT, "0_Stoa", "unity", "0_Interfaces", "01_UnityMakerV2.pact")

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _authsurface import strip_code       # shared parser -- never re-implement stripping


def body_of(src, name):
    """The source of `(defun <name> ...)` up to the next top-level definition, or ''."""
    m = re.search(r'^\s*\(defun\s+' + re.escape(name) + r'[\s:(]', src, re.M)
    if not m:
        return ""
    nxt = re.search(r'^\s*\(def(?:un|cap|const|schema|pact)\s', src[m.end():], re.M)
    return src[m.start(): m.end() + (nxt.start() if nxt else len(src))]


def main():
    bad = []
    coin  = strip_code(io.open(COIN,  encoding="utf8").read())
    unity = strip_code(io.open(UNITY, encoding="utf8").read())
    iface = strip_code(io.open(IFACE, encoding="utf8").read()) if os.path.exists(IFACE) else ""

    if not re.search(r'^\s*\(defcap\s+UNITY\|MINT\s*\(', coin, re.M):
        bad.append("coin.pact no longer defines `(defcap UNITY|MINT ())`. The coinbase's mint "
                   "authority is gone; UNITY's latched critical chain can never be satisfied "
                   "again and block production stops permanently.")
    if not re.search(r'^\s*\(defun\s+GOV\|UNITY\|GUARD\s*\(', coin, re.M):
        bad.append("coin.pact no longer defines `(defun GOV|UNITY|GUARD ())`. That is the guard "
                   "registered on UNITY's SEALED critical chain; it cannot be re-registered.")
    # ...and the guard must still be built from THAT capability, not some other one.
    g = body_of(coin, "GOV|UNITY|GUARD")
    if g and "create-capability-guard (UNITY|MINT)" not in re.sub(r'\s+', ' ', g):
        bad.append("coin.GOV|UNITY|GUARD no longer builds its guard from `UNITY|MINT`. A "
                   "capability guard is identified by the capability it names, so this is a "
                   "DIFFERENT guard from the one registered -- same failure as deleting it.")

    mb = body_of(unity, "XE_MintBlock")
    if not mb:
        bad.append("01_UNITY.pact no longer defines `XE_MintBlock` -- the single function "
                   "`coin.coinbase` calls every block.")
    elif "(P|UEV_IMC-Critical)" not in re.sub(r'\s+', ' ', mb):
        bad.append("UNITY.XE_MintBlock no longer opens with `(P|UEV_IMC-Critical)`. The mint "
                   "would be callable by ANYONE: native Unity could be minted at will.")

    if not iface:
        bad.append("0_Interfaces/01_UnityMakerV2.pact is MISSING. Without it `coin` has no "
                   "modref path to the mint and would have to dot-call UNITY -- forbidden by "
                   "the canon, and it would pin UNITY's hash into `coin` for ever.")
    elif not re.search(r'^\s*\(defun\s+XE_MintBlock\s*[:(]', iface, re.M):
        bad.append("UnityMakerV2 no longer declares `XE_MintBlock`, so the modref call `coin` "
                   "makes cannot bind.")

    # NO INLINED COPY OF `coin`'s CHAIN SET. Added 2026-12-09 with `stoa-ns.StoaChainIdsV1`.
    #
    # `URC_Emissions` divides the block emission by the chain count. It used to get that from
    # `(length coin.VALID_CHAIN_IDS)` -- a cross-module CONSTANT reference, which Pact resolves at
    # the CALLER's deploy and INLINES. Measured: a callee's `defconst` grown from 2 entries to 4
    # left the untouched caller still returning 2. So UNITY held a frozen copy and nothing
    # reported it stale; stale, the braid mints MORE than `block-emission` -- miners overpaid, the
    # Vesta Vault underpaid, every block, with no kill switch.
    #
    # THE CHECK IS STRUCTURAL BECAUSE AGREEMENT IS NOT ENOUGH. An inlined copy agrees with `coin`
    # right up to the day the fleet changes. What rules it out is the code not NAMING the
    # constant -- there is then nothing to inline.
    #
    # AND IT IS HERE RATHER THAN IN THE REPL because it needs a parser. `describe-module`'s `code`
    # carries comments and docstrings, and UNITY's prose explains what the line used to be, so a
    # `contains` over it reads the explanation as the thing being explained -- tried, and it
    # failed exactly that way. `strip_code` blanks comments and strings first.
    if re.search(r'coin\.VALID_CHAIN_IDS', unity):
        bad.append("01_UNITY.pact references `coin.VALID_CHAIN_IDS` in CODE. A cross-module "
                   "constant is INLINED at the caller's deploy, so that is a frozen copy of the "
                   "chain count, not a read. Go through `stoa-ns.StoaChainIdsV1`'s "
                   "`UR_ValidChainIds` with a modref, which dispatches at call time.")
    if not re.search(r'module\{stoa-ns\.StoaChainIdsV1\}', unity):
        bad.append("01_UNITY.pact no longer binds `module{stoa-ns.StoaChainIdsV1}`. The chain "
                   "count has stopped being a live read from `coin`; check what replaced it.")

    # THE CRITICAL CHAIN MUST STAY APPEND-ONLY. A remove or set sibling is a halt-the-chain
    # button in an admin surface, which is what the ordinary chain used to be before the split.
    mutators = re.findall(r'^\s*\(defun\s+(P\|A_\w*Critical\w*)', unity, re.M)
    extra = [m for m in mutators if m != "P|A_AddCriticalIMP"]
    if extra:
        bad.append("UNITY gained a critical-chain mutator besides `P|A_AddCriticalIMP`: "
                   + ", ".join(extra) + ". The critical chain is append-only and latched by "
                   "`A_SealImp` precisely so no admin call can stop a block.")

    if bad:
        print("unity mint authority: BROKEN")
        for b in bad:
            print("   *** " + b)
        print()
        print("   Unity has NO KILL SWITCH (owner, 2026-11-19). The remedy for a bad emission is")
        print("   to upgrade UNITY -- and that remedy only exists while this wiring holds.")
        return 1

    print("unity mint authority: clean -- coin's UNITY|MINT + GOV|UNITY|GUARD, UNITY's "
          "XE_MintBlock behind P|UEV_IMC-Critical, declared on UnityMakerV2, chain set read "
          "live through StoaChainIdsV1, critical chain append-only.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
