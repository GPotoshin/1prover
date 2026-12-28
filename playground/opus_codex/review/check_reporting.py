"""Check that the CLI, JSON report and suite audit agree on proof outcomes."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import os

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "test"))
import verdicts


def main(binary):
    def check(code, *args):
        p = subprocess.run([binary, *args, "-json", "-no-cache", "-jobs:2"], cwd=ROOT, timeout=35,
                           capture_output=True, text=True, env=env)
        report = json.loads(p.stdout)
        if p.returncode != code or report["exit_code"] != code or report["interrupted"] != (code == 124):
            sys.exit(f"Exit status mismatch for {args}\n{p.stderr}")
        if code and report["proved"]:
            sys.exit(f"Unexpected success for {args}")
        return report

    with tempfile.TemporaryDirectory() as work:
        env = dict(os.environ, HOME=work)
        assert check(0, "test/max.odin")["proved"]
        assert check(1, "test/max.odin", "-budget")["error"]
        assert check(1, "test/max.odin", "-only:missing")["messages"]
        assert check(1, work + "/missing.odin")["error"]
        assert check(1, "test/test.odin")["theorems"][0]["result"] == "wrong"
        row = check(1, "test/wrong", "-only:own_delete_wrong")["theorems"][0]
        assert "delete" in row["reason"] and "loop" in row["reason"]
        report = check(2, "test/prover", "-only:resolve")
        assert any("if it terminates" in r["notes"] for r in report["theorems"])
        report = check(124, "test/advent", "-timeout:1")
        assert len(report["theorems"]) >= 54 and any("-timeout" in r.get("reason", "") for r in report["theorems"])
        assert list(verdicts.audit(verdicts.parse("test/advent", 1, 124, json.dumps(report), "")))
        assert list(verdicts.audit(verdicts.parse("test/advent", 1, 1, "", "")))
        assert list(verdicts.audit(dict(unit="test/wrong", rows=[], error="")))
        rows = [dict(file="test/" + f, name="max", result="proved", notes=[]) for f in ("max.odin", "test.odin")]
        assert len(verdicts.parse("test", 0, 0, json.dumps(dict(theorems=rows)), "")["rows"]) == 2
    print("Reporting checks passed")


if __name__ == "__main__":
    main(Path(sys.argv[1] if len(sys.argv) > 1 else "./odin-prover").resolve())
