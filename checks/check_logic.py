"""Operators, range loops and the logic gallery with three mistakes put into it, without the help of examples or of what was learned."""
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
GALLERY = HERE.parent / "test/logicgallery"
# What has to be proved. Everything else in these folders is false.
RIGHT = {
    "operators": "max_wrapped max_widened guarded",
    "scan": "first",
    "ranges": "runes kind low next_number sum pair_sum pair loop_sum",
    "coverage": "",
    "damaged": "",
}
FALSE = {
    "operators": "max_literal_wrong max_typed_wrong min_literal_wrong floor_wrong remainder_wrong literal_wrong typed_wrong",
    "scan": "skip_wrong",
    "ranges": "bytes_wrong kind_wrong same_wrong distinct_wrong loop_wrong",
    "coverage": "exclusive_wrong",
    "damaged": "distribute_cnf flatten_clause horn_satisfiable",
}
DAMAGE = [
    ("cnf", "return cnf_clause(clause_or(left.clause, right.clause))", "return cnf_clause(left.clause)"),
    ("hornify", "if positive != nil do return nil, nil, false", "if positive != nil do return negative, positive, true"),
    ("horn", "\n\treturn ok\n", "\n\treturn !ok\n"),
]


def main(binary):
    with tempfile.TemporaryDirectory() as work:
        damaged = Path(work) / "damaged"
        shutil.copytree(GALLERY, damaged)
        for name, old, new in DAMAGE:
            path = damaged / f"{name}.odin"
            source = path.read_text()
            if source.count(old) != 1:
                raise SystemExit(f"{name}.odin has changed, so its mistake has to be written anew")
            path.write_text(source.replace(old, new))

        def check(job):
            name, flag = job
            folder = damaged if name == "damaged" else HERE / "guards" / name
            home = tempfile.mkdtemp(dir=work)
            right, false = RIGHT[name].split(), FALSE[name].split()
            run = subprocess.run([binary, folder, "-all", "-cache:off", "-jobs:2", "-json", flag, *(["-only:" + ",".join(false)] if name == "damaged" else [])],
                                 env=dict(os.environ, HOME=home), capture_output=True, text=True, timeout=100)
            rows = {row["name"]: row["result"] for row in json.loads(run.stdout)["theorems"]}
            wrong = [f"{name} is {rows.get(name)}" for name in right if rows.get(name) != "proved"] + [f"{name} is {rows.get(name)}" for name in false if rows.get(name) in (None, "proved")]
            return f"{name} {flag}: {', '.join(wrong)}" if wrong else ""

        def run_it(name):
            run = subprocess.run(["odin", "run", HERE / "guards" / name, "-thread-count:2", f"-out:{work}/{name}"], capture_output=True, text=True, timeout=60)
            return f"{name} stops in Odin: {run.stderr[-300:]}" if run.returncode else ""

        with ThreadPoolExecutor(3) as pool:
            problems = list(pool.map(check, [(name, flag) for flag in ("-disable:learned-order,invariant-retry", "-disable:examples,lemmas") for name in RIGHT]))
            problems += list(pool.map(run_it, ["operators", "scan", "ranges", "coverage", "cnf"]))
    problems = [text for text in problems if text]
    print("\n".join(problems) or "operators, ranges and the damaged gallery are as they should be")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(Path(sys.argv[1] if len(sys.argv) > 1 else HERE.parent / "1prover").resolve()))
