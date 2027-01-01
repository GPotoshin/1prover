"""Run native Odin assertions, and verify that what is proved about floats is what they do. Both models are tried without any option."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
GUARDS = HERE / "guards/floats"
GOOD = """unordered ordered self_ratio reciprocal_zero flip_zero magnitude widen_back
          ties_even double_tie from_unsigned from_signed overflow negative_literal""".split()
BAD = """self_ratio_wrong zero_sign_wrong overflow_wrong
         underflow_wrong rounding_wrong""".split()
NOTE = "if no float is NaN or infinite"
NAN_LEMMAS = """nan_is_equal_wrong nan_is_ordered_wrong nan_times_zero_wrong nan_minus_itself_wrong
        nan_absolute_wrong nan_doubles_wrong plus_one_is_bigger_wrong minus_then_plus_wrong
        divide_by_itself_wrong one_of_two_is_smaller_wrong""".split()


def main(binary):
    def check(path, expected, *args, cached=False, may_have_note=()):
        p = subprocess.run([binary, path, "-all", "-json", "-jobs:4", "-budget:5000", *args],
                           env=env, cwd=ROOT, timeout=90, capture_output=True, text=True)
        report = json.loads(p.stdout)
        rows = report["theorems"]
        # What is only wrong for a NaN may be proved with the note, but never without it.
        for r in rows:
            if expected.get(r["name"]) == "wrong or noted":
                expected[r["name"]] = "proved" if NOTE in r["notes"] else "wrong"
        good = all(v == "proved" for v in expected.values())
        if (p.returncode != int(not good) or report["proved"] != good or
                len(rows) != len(expected) or {r["name"]: r["result"] for r in rows} != expected or
                any(r["from_cache"] != cached for r in rows)):
            sys.exit(f"Unexpected result for {path}\n{p.stderr}")
        noted = {r["name"] for r in rows if NOTE in r["notes"]} - set(may_have_note)
        if noted:
            sys.exit(f"These proofs depend on a note about NaN: {noted}")
        print(path.name, report["summary"])
        return report

    with tempfile.TemporaryDirectory() as work:
        env = dict(os.environ, HOME=work)
        subprocess.run(["odin", "run", GUARDS, f"-out:{work}/native"], check=True, env=env, cwd=ROOT)
        good = dict.fromkeys(GOOD, "proved")
        fresh = "-cache:refresh"
        report = check(GUARDS, {**good, **dict.fromkeys(BAD, "wrong"), "reflexive_wrong": "proved"}, fresh, may_have_note=["reflexive_wrong"])
        for name, witness in [("zero_sign_wrong", "x = -0, it returns -Inf"),
                              ("underflow_wrong", "5e-324")]:
            if not any(m["theorem"] == name and witness in str(m["details"]) for m in report["messages"]):
                sys.exit(f"Missing witness for {name}")
        check(GUARDS, good, fresh, "-disable:examples", "-only:" + ",".join(GOOD))
        check(GUARDS, {"rounding_wrong": "wrong"}, "-cache:refresh", "-only:rounding_wrong")
        check(HERE / "guards/lemmas", dict.fromkeys(NAN_LEMMAS, "wrong or noted"), fresh, "-only:" + ",".join(NAN_LEMMAS), may_have_note=NAN_LEMMAS)

        case = Path(work) / "cache.odin"
        case.write_text("package cache_case\n// @Verif ensures x == x\nreflexive :: proc(x: f64) {}\n")
        for cached in (False, True):
            report = check(case, {"reflexive": "proved"}, cached=cached, may_have_note=["reflexive"])
            if NOTE not in report["theorems"][0]["notes"]:
                sys.exit("Missing finite-float assumption")
        case.write_text("package cache_case\n// @Verif requires fp_is_finite(x) ensures x == x\nreflexive :: proc(x: f64) {}\n")
        for cached in (False, True):
            check(case, {"reflexive": "proved"}, cached=cached)
        # The same words in a #Real are another clause.
        case.write_text("package cache_case\n// @Verif requires fp_is_finite(x) && x == 0.1 ensures #Real x == 0.1\ntenth :: proc(x: f64) {}\n")
        check(case, {"tenth": "wrong"})


if __name__ == "__main__":
    main(Path(sys.argv[1] if len(sys.argv) > 1 else "./1prover").resolve())
