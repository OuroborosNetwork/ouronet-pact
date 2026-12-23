#!/usr/bin/env python3
"""Carry the tree's cross-cutting figures into the documentation's PROSE.

`_docsfigures.py --check` is fatal in the gate and reports two shapes:

    ABSENT     <name>  <tree-value>                       -- the figure appears NOWHERE in prose
    NEAR-MISS  <name>: tree says X, prose carries Y in F   -- it appears, with the old value

The NEAR-MISS form carries both halves and is trivially fixable. The ABSENT form does not say
what the prose currently holds, so this reads the OLD value out of the one page that is
guaranteed to carry all four -- `00-orientation/01-what-ouronet-is.md`, whose front-page
sentence and table are the canonical statement of them -- and substitutes globally.

WHY THIS IS A TOOL AND NOT A SED. The four figures are plain numbers with commas, and a blunt
regex over them is destructive: `10,\\d{3}` also matches a gas figure, `1,0\\d{2}` matches a
count of something else, and `1[45]\\d,\\d{3}` matches any six-figure number in that band. Doing
exactly that on 2026-12-23 rewrote 12 unrelated numbers across the documentation -- `10,000`
became the defun count, `150,000` became the line count -- and the damage was invisible because
the gate only checks the four. Substituting the EXACT old value for the EXACT new one cannot do
that: a number that was not the old figure is not touched.
"""
import os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = "/home/ancientbox/ClaudeWS/OuroborosNetwork/_onchain/Ouronet"
FRONT = os.path.join(ROOT, "OuronetDocumentation/00-orientation/01-what-ouronet-is.md")
DOCS = os.path.join(ROOT, "OuronetDocumentation")


def figures():
    out = subprocess.run(["python3", "REPL/tools/_docsfigures.py"], cwd=ROOT,
                         capture_output=True, text=True).stdout
    want, near = {}, []
    for m in re.finditer(r'ABSENT\s+(contract lines|source files|defun count|defcap count)\s+([\d,]+)', out):
        want[m.group(1)] = m.group(2)
    for m in re.finditer(r'NEAR-MISS\s+(contract lines|source files|defun count|defcap count): '
                         r'tree says ([\d,]+), prose carries ([\d,]+)', out):
        near.append((m.group(3), m.group(2)))
    clean = "docs figures: clean" in out
    return want, near, clean


def old_from_front(name):
    """The prose value as the FRONT PAGE states it -- the one place all four appear together."""
    s = open(FRONT, encoding="utf-8").read()
    if name == "contract lines":
        m = re.search(r'\*\*([\d,]+) lines of Pact across ([\d,]+) source files\*\*', s)
        return m.group(1) if m else None
    if name == "source files":
        m = re.search(r'\*\*([\d,]+) lines of Pact across ([\d,]+) source files\*\*', s)
        return m.group(2) if m else None
    if name == "defun count":
        m = re.search(r'\| `defun` forms \| ([\d,]+) \|', s)
        return m.group(1) if m else None
    if name == "defcap count":
        m = re.search(r'\| `defcap` forms \| ([\d,]+) \|', s)
        return m.group(1) if m else None
    return None


def apply(pairs):
    files = [os.path.join(dp, f) for dp, dn, fn in os.walk(DOCS)
             for f in fn if f.endswith(".md")]
    n = 0
    for p in files:
        s = open(p, encoding="utf-8").read()
        o = s
        for a, b in pairs:
            if a and b and a != b:
                s = s.replace(a, b)
                # THE COMMA-LESS FORM TOO. `90-reference/03-how-these-figures-were-obtained.md`
                # quotes the shell one-liner's raw OUTPUT -- `# defun 10376 - defcap 1091 ...` --
                # which carries no thousands separator. `_docsfigures.py` matches it, so leaving
                # it stale keeps the gate red forever while every other occurrence is correct.
                s = s.replace(a.replace(',', ''), b.replace(',', ''))
        if s != o:
            open(p, "w", encoding="utf-8").write(s)
            n += 1
    return n


def main():
    for attempt in range(4):
        want, near, clean = figures()
        if clean:
            print("docs figures: clean")
            return 0
        pairs = list(near)
        for name, new in want.items():
            old = old_from_front(name)
            if old and old != new:
                pairs.append((old, new))
        pairs = [(a, b) for a, b in dict(pairs).items()]
        if not pairs:
            print("figfix: no substitution derivable -- ABSENT figures the front page does not "
                  "state. Fix by hand:", want, near)
            return 1
        n = apply(pairs)
        print(f"  pass {attempt+1}: rewrote {n} file(s) {pairs}")
    want, near, clean = figures()
    print("docs figures: clean" if clean else f"figfix: did not converge {want} {near}")
    return 0 if clean else 1


sys.exit(main())
