"""Run from the root with python3 playground/mistral/s5_boundaries/check.py [binary].

Run the Odin examples, then check every verdict and diagnostic against its own procedure.
Verdicts are from the 09:28 binary of 28 December 2026; re-run before quoting them.
"""

import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
EXAMPLES = HERE

EXPECTED = {
    # recursive slice elements (the is_polymorphic wall)
    "sum_children": "not verified",      # the record loads as a length-only view; element reads are refused
    "count_all": "not verified",         # the same wall behind recursion over those elements
    "depth": "not proved",               # pointer-to-self reads work; termination blocks the proof
    "is_poly_no_poison": "not verified", # slice-to-self + pointer-to-self together fail the load
    "is_poly_like": "not verified",      # the same with a poison field; the poison is not the killer
    # iteration over a fixed global (the answers_of wall), LIMITS kept mutable
    "sum_mutable": "not verified",       # 'LIMITS' isn't a parameter or a local variable
    "sum_constant": "not verified",      # even an immutable constant global cannot be iterated
    "sum_rodata": "not verified",         # even an @(rodata) table cannot be iterated
    "len_mutable": "proved",             # len() of a mutable global works (the output_for shape)
    "first_mutable": "not verified",     # a single indexed read of a mutable global is refused
}

REASONS = {
    "sum_children": ("reading elements of 'children' when only its length is available",),
    "count_all": ("reading elements of 'children' when only its length is available",),
    "depth": ("maybe the return breaks",),
    "is_poly_no_poison": ("field 'arguments' of a type that can't be in a struct",),
    "is_poly_like": ("field 'arguments' of a type that can't be in a struct",),
    "sum_mutable": ("'LIMITS', which isn't a parameter or a local variable",),
    "sum_constant": ("'CONST_LIMITS', which isn't a parameter or a local variable",),
    "sum_rodata": ("'RO_LIMITS', which isn't a parameter or a local variable",),
    "first_mutable": ("'LIMITS', which isn't a parameter or a local variable",),
}


def report_of(binary, home, path):
    run = subprocess.run(
        [binary, path, "-all", "-json", "-jobs:4", "-no-cache"],
        env=dict(os.environ, HOME=str(home)), cwd=ROOT, capture_output=True, text=True, timeout=300,
    )
    if not run.stdout.strip():
        raise SystemExit(f"{path} printed nothing\n{run.stderr}")
    return run.returncode, json.loads(run.stdout)


def main(binary):
    with tempfile.TemporaryDirectory() as work:
        home = Path(work)
        subprocess.run(["odin", "run", EXAMPLES, f"-out:{home / 's5_boundaries'}"], check=True, cwd=ROOT,
                       env=dict(os.environ, HOME=str(home)))
        print(f"{EXAMPLES.name}: odin run passed")

        code, report = report_of(binary, home, EXAMPLES)
        verdicts = {row["name"]: row["result"] for row in report["theorems"]}
        if verdicts != EXPECTED:
            for name in sorted(set(verdicts) | set(EXPECTED)):
                if verdicts.get(name) != EXPECTED.get(name):
                    print(f"  {name}: wanted {EXPECTED.get(name)}, got {verdicts.get(name)}")
            raise SystemExit(f"{EXAMPLES} unexpected verdicts\n{json.dumps(report, indent=2)}")
        if any(row["from_cache"] for row in report["theorems"]):
            raise SystemExit(f"{EXAMPLES} answered from the cache, so nothing was proved")
        good = all(result in ("proved", "trusted") for result in EXPECTED.values())
        if code != int(not good) or report["proved"] != good:
            raise SystemExit(f"{EXAMPLES} wrong exit code {code} or summary {report['summary']}")
        print(f"{EXAMPLES.name}: {report['summary']}")

        for name, reasons in REASONS.items():
            items = [item for item in report["messages"] if item.get("theorem") == name]
            if not any(reason in json.dumps(items) for reason in reasons):
                raise SystemExit(f"{name} expected one of {reasons!r}, got {items}")
        print(f"checked diagnostics for {len(REASONS)} procedures")
    print("all s5 boundary examples hold")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "./odin-prover")
