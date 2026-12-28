"""Run from the root with python3 playground/opus_codex/review/check_mistral_guards.py [binary].

Run the Odin examples, then check every verdict and diagnostic against its own procedure.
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
    "first_of_record": "wrong",    # count gives no bound on len(values)
    "first_checked": "proved",
    "last_checked": "proved",
    "has_negative": "proved",
    "two_lengths": "proved",
    "second_empty": "wrong",
    "aliased_field": "not verified",
    "field_write": "not verified",
    "field_escape": "not verified",
    "last_byte": "proved",
    "tail_bytes": "proved",
    "dynamic_write": "not verified",
    "header_length": "proved",
    "opaque_element": "not verified",
    # layout, enum lookup and checked arithmetic
    "packed_size": "proved",
    "padded_size": "not verified",
    "middle": "proved",
    "mutable_table": "not verified",
    "checked_product": "proved",
    "wrapped_product": "not proved",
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
    "first_of_record": ("the return breaks", "Bounds check failed"),
    "second_empty": ("Bounds check failed",),
    "length_wrong": ("overflows there",),
    "aliased_field": ("may write its backing array",),
    "field_write": ("read-only slice 'bag.values'",),
    "field_escape": ("read-only slice 'bag.values'",),
    "dynamic_write": ("read-only slice 'p.data'",),
    "opaque_element": ("only its length is available",),
    "mutable_table": ("'mutable_names'",),
    "padded_size": ("without a known layout",),
    "wrapped_product": ("maybe the return breaks",),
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

        for name, reasons in REASONS.items():
            items = [item for item in report["messages"] if item.get("theorem") == name]
            if not any(reason in json.dumps(items) for reason in reasons):
                raise SystemExit(f"{name} expected one of {reasons!r}, got {items}")
        print(f"checked diagnostics for {len(REASONS)} procedures")
    print("all mistral guards hold")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "./odin-prover")
