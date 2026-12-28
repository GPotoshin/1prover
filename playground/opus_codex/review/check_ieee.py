"""Run native Odin assertions and verify the two float models in isolation."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
GUARDS = HERE / "ieee_guards"
GOOD = """unordered ordered self_ratio reciprocal_zero flip_zero magnitude widen_back
          ties_even double_tie from_unsigned from_signed overflow negative_literal""".split()
BAD = """reflexive_wrong self_ratio_wrong zero_sign_wrong overflow_wrong
         underflow_wrong rounding_wrong""".split()
S1 = """nan_is_equal_wrong nan_is_ordered_wrong nan_times_zero_wrong nan_minus_itself_wrong
        nan_absolute_wrong nan_doubles_wrong plus_one_is_bigger_wrong minus_then_plus_wrong
        divide_by_itself_wrong one_of_two_is_smaller_wrong""".split()


def main(binary):
    def check(path, expected, *args, cached=False):
        p = subprocess.run([binary, path, "-all", "-json", "-jobs:4", "-budget:5000", *args],
                           env=env, cwd=ROOT, timeout=90, capture_output=True, text=True)
        report = json.loads(p.stdout)
        rows = report["theorems"]
        good = all(v == "proved" for v in expected.values())
        if (p.returncode != int(not good) or report["proved"] != good or
                len(rows) != len(expected) or {r["name"]: r["result"] for r in rows} != expected or
                any(r["from_cache"] != cached for r in rows)):
            sys.exit(f"Unexpected result for {path}\n{p.stderr}")
        if "-ieee" in args and any("if no float is NaN or infinite" in r["notes"] for r in rows):
            sys.exit("IEEE proof depends on the finite-only assumption")
        print(path.name, report["summary"])
        return report

    with tempfile.TemporaryDirectory() as work:
        env = dict(os.environ, HOME=work)
        subprocess.run(["odin", "run", GUARDS, f"-out:{work}/native"], check=True, env=env, cwd=ROOT)
        good = dict.fromkeys(GOOD, "proved")
        fp = ("-no-cache", "-ieee")
        report = check(GUARDS, {**good, **dict.fromkeys(BAD, "wrong")}, *fp)
        for name, witness in [("zero_sign_wrong", "x = -0, it returns -Inf"),
                              ("reflexive_wrong", "x = NaN"), ("underflow_wrong", "5e-324")]:
            if not any(m["theorem"] == name and witness in str(m["details"]) for m in report["messages"]):
                sys.exit(f"Missing witness for {name}")
        check(GUARDS, good, *fp, "-without:examples", "-only:" + ",".join(GOOD))
        check(GUARDS, {"rounding_wrong": "wrong"}, "-no-cache", "-only:rounding_wrong")
        check(ROOT / "playground/mistral/s1_lemmas", dict.fromkeys(S1, "wrong"), *fp, "-only:" + ",".join(S1))

        case = Path(work) / "cache.odin"
        case.write_text("package cache_case\n// @Verif ensures x == x\nreflexive :: proc(x: f64) {}\n")
        report = check(case, {"reflexive": "proved"})
        if "if no float is NaN or infinite" not in report["theorems"][0]["notes"]:
            sys.exit("Missing finite-float assumption")
        check(case, {"reflexive": "proved"}, cached=True)
        check(case, {"reflexive": "wrong"}, "-ieee")


if __name__ == "__main__":
    main(Path(sys.argv[1] if len(sys.argv) > 1 else "./odin-prover").resolve())
