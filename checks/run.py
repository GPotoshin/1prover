#!/usr/bin/env python3
"""Everything that checks 1prover itself, except for the audit of test/ (test/verdicts.py). Each check says what it is about in its first line.

    python3 checks/run.py [path-to-1prover] [names]
"""
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent


def main(arguments):
    binary = ROOT / "1prover"
    if arguments and Path(arguments[0]).is_file():
        binary = Path(arguments.pop(0)).resolve()
    checks = {path.stem.removeprefix("check_"): [sys.executable, "-B", path, binary] for path in sorted(HERE.glob("check_*.py"))}
    checks["types"] = ["sh", HERE / "check_types.sh", binary]
    checks["itself"] = ["sh", ROOT / "1prover_formalisation/check.sh", binary]
    unknown = [name for name in arguments if name not in checks]
    if unknown:
        sys.exit(f"There is no check {', '.join(unknown)}. They are {', '.join(checks)}")

    def run(name):
        start = time.monotonic()
        with tempfile.TemporaryDirectory() as home:
            try:
                result = subprocess.run(checks[name], cwd=ROOT, env=dict(os.environ, HOME=home), capture_output=True, text=True, timeout=600)
                failed, text = result.returncode != 0, result.stdout + result.stderr
            except subprocess.TimeoutExpired:
                failed, text = True, "it took more than ten minutes"
        print(f"{'FAILED' if failed else 'ok':7} {name:14} {time.monotonic() - start:5.0f} s" + (f"\n{text[-2000:]}" if failed else ""), flush=True)
        return failed

    with ThreadPoolExecutor(2) as pool:  # each of them starts several processes of its own
        failed = sum(pool.map(run, arguments or checks))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
