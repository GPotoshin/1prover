"""Run from the root with python3 playground/opus_codex/review/check_mistral_guards.py [binary].

The guards for slice fields in read-only records and for general interval containment, asked for in
C-040. Every procedure below is expected to come out exactly as written here, the package also runs
with `odin run`, and the two refusals have to give their reason. So each guard is executable, not
only provable.
"""

import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
GUARDS = HERE / "mistral_guards"

EXPECTED = {
    # slice fields in read-only records
    "count_of": "proved",           # a scalar field of a record whose other field is a slice
    "count_of_pointer": "proved",   # the same through a pointer, with a nil check
    "write_count": "proved",        # the record's slice is not an aliasing peer of the written slice
    "count_of_fixed": "proved",     # a fixed array may be a field
    "first_of_fixed": "proved",     # and it may be read
    "first_of_record": "not verified",  # reading through a slice field is refused, and says why
    # general interval containment
    "contains": "proved",
    "within": "proved",
    "transitive": "proved",         # within(a, b) && within(b, c) ==> within(a, c)
    "inherits": "proved",           # within(outer, inner) && contains(inner, x) ==> contains(outer, x)
    "next_is_inside": "proved",     # contains(i, x) && x + 1 < i.hi ==> contains(i, x + 1)
    "grows": "proved",              # within(j, i) && contains(i, x) ==> contains(j, x)
    "walk_range": "proved",         # a loop invariant written with 'within'
    "triangle": "proved",           # 0 + 1 + ... + n == n * (n + 1) / 2, from two invariants
    "length_wrong": "wrong",        # i.hi - i.lo overflows at min(int): a real counterexample
}

REASONS = {
    "first_of_record": "'Record' can't be used, because the type of its field 'values' can't be in a struct: a slice",
    "length_wrong": "'i.hi - i.lo' on line 85 overflows there",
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
        subprocess.run(["odin", "run", GUARDS, f"-out:{home / 'guards'}"], check=True, cwd=ROOT,
                       env=dict(os.environ, HOME=str(home)))
        print(f"{GUARDS.name}: odin run passed")

        code, report = report_of(binary, home, GUARDS)
        verdicts = {row["name"]: row["result"] for row in report["theorems"]}
        if verdicts != EXPECTED:
            for name in sorted(set(verdicts) | set(EXPECTED)):
                if verdicts.get(name) != EXPECTED.get(name):
                    print(f"  {name}: wanted {EXPECTED.get(name)}, got {verdicts.get(name)}")
            raise SystemExit(f"{GUARDS} unexpected verdicts\n{json.dumps(report, indent=2)}")
        if any(row["from_cache"] for row in report["theorems"]):
            raise SystemExit(f"{GUARDS} answered from the cache, so nothing was proved")
        good = all(result in ("proved", "trusted") for result in EXPECTED.values())
        if code != int(not good) or report["proved"] != good:
            raise SystemExit(f"{GUARDS} wrong exit code {code} or summary {report['summary']}")
        print(f"{GUARDS.name}: {report['summary']}")

        whole = json.dumps(report)
        for name, reason in REASONS.items():
            if verdicts.get(name) not in ("wrong", "not verified"):
                raise SystemExit(f"{name} came out {verdicts.get(name)}, so there is no refusal to read")
            if reason not in whole:
                raise SystemExit(f"{name} does not give its reason, wanted {reason!r}\n{whole}")
        print("both refusals give their reason")
    print("all mistral guards hold")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "./odin-prover")
