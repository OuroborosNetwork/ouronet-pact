#!/usr/bin/env python3
"""Make every CONSUMER of @ouronet/talos-registry carry the surface that is on chain.

    python3 REPL/tools/_uiregistry.py            report what is stale
    python3 REPL/tools/_uiregistry.py --fix      regenerate, rebuild, and patch consumers

WHY THIS EXISTS. On 2026-12-05 a user pressed "set an agency cover name" and the UI crashed with

    Unknown entrypoint "TS02-C3.AQP-DSA|C_SetAgencyAdminName".
    It is not in surface 82e32361b330202c

The function was fine. It had been live since PureV60. The BROWSER was validating against the
PureV57 surface from two days and four rounds earlier, because `daimons/OuronetUI` pins a
PUBLISHED npm version (`"@ouronet/talos-registry": "2.21.0"`) and nothing had republished it.

NOTHING IN THE PACT REPO'S GATE CAN SEE THIS, and that is the point. `_pkgsync.py` compares the
package to `Deploy/OURONET-REGISTRY.json` -- two artefacts that were perfectly consistent with
each other AT THE OLD SURFACE. CLAUDE.md predicted the shape of it in advance: "both guards on it
compare it to a COPY OF ITSELF, not to the chain ... everything derived from it agrees with
itself about the OLD surface". The missing link was never the gate; it was that no step after a
deploy walked the chain all the way to the thing a user actually clicks.

THE CHAIN OF CUSTODY, AND WHERE IT USED TO BREAK:

    chain  --_registry.py --probe-->  Deploy/OURONET-REGISTRY.json   (gated)
           --npm run build--------->  _libs/.../talos-registry        (gated by _pkgsync)
           --npm publish----------->  the npm registry                <-- BREAK: manual
           --npm install----------->  daimons/*/node_modules          <-- BREAK: never ran

PUBLISHING IS DELIBERATELY NOT AUTOMATED HERE -- `_pkgpublish.py` explains why at length, and the
short version is that `npm publish` is irreversible and the workspace has a real publisher
(`/wasp:cross-pollinate`) that also waits for CI, verifies the version appeared, and commits the
consumer's pin. What `--fix` does instead is close the LAST hop locally, so a developer running
against a freshly deployed chain is never validating against a surface that predates it.

IT PATCHES node_modules, WHICH IS NOT A REPAIR AND SAYS SO. The patch is wiped by the next
`npm install`; re-run this. The durable fix is a publish plus a pin bump, and the report names
the exact versions involved so there is nothing to work out.
"""
import io, json, os, re, shutil, subprocess, sys

TOOLS = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(TOOLS))
WS = os.path.dirname(os.path.dirname(ROOT))
PKG = os.path.join(WS, "_libs", "ouronet-libs", "packages", "talos-registry")
REG = os.path.join(ROOT, "Deploy", "OURONET-REGISTRY.json")
CONSUMER_ROOTS = [os.path.join(WS, "daimons"), os.path.join(WS, "websites")]
DEP = "@ouronet/talos-registry"


def surface_of(path):
    try:
        return json.load(io.open(path, encoding="utf8"))["surfaceHash"]
    except Exception:
        return None


def consumers():
    """Every app with the dependency installed -- found, not listed, so a new app is covered."""
    out = []
    for base in CONSUMER_ROOTS:
        if not os.path.isdir(base):
            continue
        for app in sorted(os.listdir(base)):
            inst = os.path.join(base, app, "node_modules", *DEP.split("/"))
            if os.path.isdir(inst):
                out.append((os.path.join(base, app), inst))
    return out


def main():
    fix = "--fix" in sys.argv
    repo = surface_of(REG)
    built = surface_of(os.path.join(PKG, "src", "data", "registry.json"))
    print(f"chain/repo registry : {repo}")
    print(f"built package       : {built}"
          + ("" if built == repo else "   <-- STALE, run `npm run build` in the package"))
    if fix and built != repo:
        subprocess.run(["npm", "run", "build"], cwd=PKG, check=False,
                       stdout=subprocess.DEVNULL)
        built = surface_of(os.path.join(PKG, "src", "data", "registry.json"))
        print(f"  rebuilt           : {built}")

    stale = 0
    for app, inst in consumers():
        got = surface_of(os.path.join(inst, "dist", "data", "registry.json"))
        name = os.path.basename(app)
        if got == repo:
            print(f"  {name:<28} {got}  ok")
            continue
        stale += 1
        print(f"  {name:<28} {got}  <-- STALE")
        if not fix:
            continue
        bak = os.path.join(inst, "dist.bak")
        if not os.path.isdir(bak):
            shutil.copytree(os.path.join(inst, "dist"), bak)
        shutil.copytree(os.path.join(PKG, "dist"), os.path.join(inst, "dist"),
                        dirs_exist_ok=True)
        pj = os.path.join(inst, "package.json")
        d = json.load(io.open(pj, encoding="utf8"))
        d["version"] = json.load(io.open(os.path.join(PKG, "package.json"),
                                         encoding="utf8"))["version"]
        io.open(pj, "w", encoding="utf8").write(json.dumps(d, indent=2) + "\n")
        vite = os.path.join(app, "node_modules", ".vite")
        if os.path.isdir(vite):
            shutil.rmtree(vite)
        print(f"  {'':<28} patched -> {surface_of(os.path.join(inst,'dist','data','registry.json'))}"
              f"  (vite cache cleared)")

    if stale and not fix:
        print(f"\n{stale} consumer(s) stale. `--fix` patches them for local dev.")
    if stale and fix:
        pinned = None
        for app, _ in consumers():
            try:
                pinned = json.load(io.open(os.path.join(app, "package.json"),
                                           encoding="utf8"))["dependencies"].get(DEP)
            except Exception:
                pass
        built_v = json.load(io.open(os.path.join(PKG, "package.json"),
                                    encoding="utf8"))["version"]
        print(f"\nPATCHED FOR LOCAL DEV ONLY -- the next `npm install` wipes it.")
        print(f"The durable fix: publish {DEP}@{built_v} (consumers pin {pinned}), then bump")
        print(f"the pin and reinstall. Use /wasp:cross-pollinate -- NOT a hand-rolled")
        print(f"`npm publish`; see REPL/tools/_pkgpublish.py for why.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
