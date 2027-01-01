#!/usr/bin/env python3
"""How much of the 1prover kernel is targeted by the self-verification sidecars.

    python3 1prover_formalisation/coverage.py            # summary and per-file table
    python3 1prover_formalisation/coverage.py --list     # every untargeted procedure
    python3 1prover_formalisation/coverage.py --list values.odin

A procedure counts as covered when some `*.1prover` sidecar carries
`@(verify = "../file.odin") name :: contract`. Covered means targeted, not proved: run
`sh 1prover_formalisation/check.sh ./1prover` for the verdicts.
"""
import glob
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SIDECARS = os.path.join(ROOT, "1prover_formalisation")

PROC = re.compile(r"^(\w+) :: proc", re.M)
TARGET = re.compile(r'@\(verify = "\.\./([\w.]+)"(?:, code = "\w+")?\)\s*(\w+) :: contract')


def kernel_procedures():
    found = {}
    for path in sorted(glob.glob(os.path.join(ROOT, "*.odin"))):
        name = os.path.basename(path)
        text = open(path).read()
        found[name] = [m.group(1) for m in PROC.finditer(text)]
    return found


def targets():
    covered = {}
    for path in sorted(glob.glob(os.path.join(SIDECARS, "*.1prover"))):
        for m in TARGET.finditer(open(path).read()):
            covered.setdefault(m.group(2), []).append(os.path.basename(path))
    return covered


def main():
    listing = "--list" in sys.argv
    only = next((a for a in sys.argv[1:] if a.endswith(".odin")), None)
    procs, covered = kernel_procedures(), targets()
    total = sum(len(v) for v in procs.values())
    missing = {f: [p for p in names if p not in covered] for f, names in procs.items()}

    if listing:
        for f, names in missing.items():
            if only and f != only:
                continue
            if not names:
                continue
            print(f"{f} ({len(names)} untargeted)")
            for name in names:
                print(f"  {name}")
        return

    print(f"{len(covered)} of {total} kernel procedures are targeted by a sidecar")
    print(f"{len(procs)} files, {sum(1 for n in missing.values() if not n)} fully targeted\n")
    rows = sorted(((len(procs[f]) - len(missing[f]), len(procs[f]), f) for f in procs), reverse=True)
    print(f"{'file':26}{'targeted':>10}{'procs':>8}")
    for done, all_, f in rows:
        if done == 0:
            continue
        print(f"{f:26}{done:>10}{all_:>8}")
    print()
    print("Largest files with no targets at all:")
    empty = sorted(((len(procs[f]), f) for f in procs if not (len(procs[f]) - len(missing[f]))), reverse=True)
    for count, f in empty[:10]:
        print(f"  {f:26}{count:>6} procedures")
    print("\n--list shows every untargeted procedure, by file")


main()
