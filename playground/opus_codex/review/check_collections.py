"""Verify the collection inventory from this checkout and a relocated copy."""

from collections import Counter
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[3]
# The two byte searches use SIMD. core:time.diff now verifies through Duration.
TRUSTED = Counter("""mul_u64 div_u64 exp_f64 sqrt_f64 ln_f64 log2_f64 int_max int_range
                     swap sort_by_runtime sort_by_constant index_byte last_index_byte""".split())


def verify(binary, home, *paths, mixed=False):
    run = subprocess.run(
        [binary, *paths, "-all", "-no-cache", "-json", "-jobs:4"],
        env=dict(os.environ, HOME=str(home)), capture_output=True, text=True, timeout=60,
    )
    report = json.loads(run.stdout)
    if mixed:
        if run.returncode != 1 or "different collections directories" not in report.get("error", ""):
            raise SystemExit(f"Expected conflicting roots to fail\n{run.stdout}")
        return
    if run.returncode:
        raise SystemExit(run.stderr + run.stdout)
    rows = report["theorems"]
    if any(t["from_cache"] for t in rows):
        raise SystemExit("Unexpected cached proof")
    print(paths[0], report["summary"], flush=True)
    return sorted((t["name"], t["result"], tuple(t["notes"])) for t in rows)


def main(binary):
    with tempfile.TemporaryDirectory() as work:
        home = Path(work)
        source = ROOT / "collections"
        copy = home / "copy" / "collections"
        shutil.copytree(source, copy)
        shutil.copy(ROOT / "built_in.odin-prover", copy.parent)
        original = verify(binary, home, source)
        trusted = Counter(name for name, result, _ in original if result == "trusted")
        if trusted != TRUSTED or Counter(t[1] for t in original) != {"proved": 157, "trusted": 13}:
            raise SystemExit(f"Review the changed collection inventory and trust set\n{original}")
        for unit in ("seconds", "milliseconds", "microseconds", "minutes", "hours"):
            if not any(name == "duration_" + unit and verdict == "proved" for name, verdict, _ in original):
                raise SystemExit(f"Missing proof for duration_{unit}")
        for folder in (copy, copy / "core" / ".."):
            if verify(binary, home, folder) != original:
                raise SystemExit(f"Changed verdicts after moving to {folder}")
        bits = verify(binary, home, copy / "core/math/bits/bits.odin-prover")
        if len(bits) != 42 or Counter(bits) - Counter(original):
            raise SystemExit("The standalone bits inventory differs from the full run")
        verify(binary, home, source, copy, mixed=True)


if __name__ == "__main__":
    main(Path(sys.argv[1] if len(sys.argv) > 1 else "./odin-prover").resolve())
