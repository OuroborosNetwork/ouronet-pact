#!/usr/bin/env python3
"""A DELEGATION MEMBER HAS NO SWPAIR, AND REACHING FOR ONE ABORTS THE WHOLE CALL.

`UR_FVT-SEL|Swpair` answers the `|` sentinel for a delegation member. Feed that to
`URC_MemberLevel2Weight` and it reads `SWP|Pairs` under key `|`, which does not exist:

    No value found in table ouronet-ns.SWP_SWP|Pairs for key: |

That is not a skipped row -- it is a hard abort that takes the entire enclosing read or
transaction with it. `CustodiansVault-ps_bB-76OYCJ` is a class-0 farm whose five members are ALL
delegations, so for that vault the failure is total rather than partial.

WHY A STRUCTURAL CHECK AND NOT A FIXTURE. Standing a delegation member up in the REPL means a
full DSA agency: issue, admit, link, stake. No suite does it today, and the one that eventually
does would pin THIS site rather than the next one. The defect is positional -- an unguarded call
-- so the check is positional too, and it generalises to a site nobody has written yet.

THE HISTORY THIS EXISTS TO STOP REPEATING. `URC_MemberFarmWeight` was factored out on 2026-12-03
precisely so every caller would branch identically, and its own @doc says so. Two callers were
moved to it; `URC_ProjectedIndexAdvance` was missed and kept an inline copy. It went unnoticed
because a farm with no delegation member takes the same branch either way -- the two forms agree
until the moment one does not. Found on 2026-12-03 by the `VaultRewardsEvictor` cronoton, whose
13th step is that vault, after it had been live through several rounds.

AND IT WAS A PARTITION BUG BEFORE IT WAS A CRASH. `URC_FarmInjectDenominatorFresh` is a fold over
`URC_MemberFarmWeight`, so a numerator built from a different expression stops the member slices
summing to the injected amount -- invisible in both halves, wrong only in the ratio. Same shape
as DEFECT-LEDGER 8.60.

THE RULE: in `04_RPS.pact`, a `URC_MemberLevel2Weight` call may not take `UR_FVT-SEL|Swpair`
inline. Bind the swpair in an enclosing `let` whose body branches on `UR_FVT-SEL|Delegation`, or
-- better -- call `URC_MemberFarmWeight`, which IS that branch.
"""
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RPS = os.path.join(ROOT, "1_SOVEREIGN", "STAGE_02", "2_Core", "03_AQP", "04_RPS.pact")

# The one site allowed to pair them: `URC_MemberFarmWeight` IS the delegation branch, and every
# other caller is supposed to route through it rather than repeat it.
BRANCH_OWNER = "URC_MemberFarmWeight"

INLINE = re.compile(r"URC_MemberLevel2Weight[^\n]*\(UR_FVT-SEL\|Swpair\b")


def enclosing_defun(src, idx):
    """Name of the `defun` a character offset falls inside."""
    best = None
    for m in re.finditer(r"^\s{0,8}\(defun\s+([^\s:(]+)", src[:idx], re.M):
        best = m.group(1)
    return best or "<top level>"


def main():
    src = open(RPS, encoding="utf-8").read()
    bad = []
    for m in INLINE.finditer(src):
        # Comment lines are prose about the rule, not calls.
        line_start = src.rfind("\n", 0, m.start()) + 1
        if src[line_start:m.start()].lstrip().startswith((";;", "\\")):
            continue
        fn = enclosing_defun(src, m.start())
        if fn == BRANCH_OWNER:
            continue
        bad.append((src[:m.start()].count("\n") + 1, fn))

    if bad:
        print("delegation guard: UNGUARDED URC_MemberLevel2Weight call(s)\n")
        for line, fn in bad:
            print(f"   04_RPS.pact:{line}  in {fn}")
        print(
            "\n   Each passes `UR_FVT-SEL|Swpair` INLINE. A delegation member's swpair is the `|`\n"
            "   sentinel, so this aborts the whole call with\n"
            "       No value found in table ouronet-ns.SWP_SWP|Pairs for key: |\n"
            f"   Call {BRANCH_OWNER} instead -- it IS the delegation branch, and every caller\n"
            "   sharing one expression is what keeps member slices a partition of the denominator."
        )
        sys.exit(1)

    guarded = len(re.findall(r"UR_FVT-SEL\|Delegation", src))
    print(f"delegation guard: clean -- no inline swpair reaches URC_MemberLevel2Weight "
          f"({guarded} delegation branch(es) present)")


if __name__ == "__main__":
    main()
