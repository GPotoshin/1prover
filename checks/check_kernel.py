"""Trust, slices that may overlap, narrowing, and a search that is stopped by its budget."""

import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
PROBES = HERE / "guards/probes"
GUARDS = HERE / "guards/kernel"


def check(binary, home, path, expected, *flags, cache=False, message=""):
    good = all(result in ("proved", "trusted") for result in expected.values())
    # A trusted-only input is accepted but establishes no proof.
    proved = good and "proved" in expected.values()
    run = subprocess.run(
        [binary, path, "-all", "-json", "-jobs:4", *flags, *([] if cache else ["-cache:refresh"])],
        env=dict(os.environ, HOME=str(home)), cwd=ROOT, capture_output=True, text=True, timeout=30,
    )
    report = json.loads(run.stdout)
    rows = report["theorems"]
    if (run.returncode != int(not good) or report["proved"] != proved or report["exit_code"] != run.returncode
            or sorted((t["name"], t["result"]) for t in rows) != sorted(expected.items())
            or any(t["from_cache"] for t in rows)
            or message and not any(message in item["text"] for item in report["messages"])):
        raise SystemExit(f"{path} unexpected verdicts\n{run.stdout}\n{run.stderr}")
    print(path.name, report["summary"])
    return report


def main(binary):
    with tempfile.TemporaryDirectory() as work:
        home = Path(work)
        subprocess.run(["odin", "run", GUARDS, f"-out:{home / 'guards'}"], check=True)
        for probe, expected in {
            "p22a": {"overwrite": "trusted"},
            "p22b": {"overwrite": "not verified"},
            "p30": {"caller": "proved", "size_of": "proved"},
            "p33": {"caller": "wrong"},
            "p37": {"w": "proved"},
            "p38": {"w": "not verified"},
            "p39": {"w": "trusted"},
        }.items():
            check(binary, home, PROBES / probe, expected, "-budget:0",
                  message="writing 'c2', which may overlap 'c1'" if probe == "p38" else "")
        guards = check(binary, home, GUARDS, {
            "non_transitive": "not verified", "observe_after": "not verified",
            "length_only": "proved", "aliased": "proved", "promoted": "proved",
            "narrow": "proved", "narrow_wrong": "wrong", "mask_wrong": "wrong",
            "in_range": "proved", "negative_wrong": "wrong", "missing_check": "wrong",
            "mutable_global": "wrong",
        }, message="writing 'c', which may overlap 'a'")
        assert any(m["theorem"] == "mutable_global" and "with mutable =" in str(m.get("details"))
                   for m in guards["messages"])
        # A stopped attempt must fail and must be tried again even with caching on.
        for _ in range(2):
            report = check(binary, home, ROOT / "test/toccata/mergesort_list",
                           {"merge_aux": "not proved"}, "-only:merge_aux", "-budget:1",
                           cache=True, message="1 ms work budget")
            if not any(item["kind"] == "STOPPED" for item in report["messages"]):
                raise SystemExit("Missing STOPPED diagnostic")


if __name__ == "__main__":
    main(Path(sys.argv[1] if len(sys.argv) > 1 else "./1prover").resolve())
