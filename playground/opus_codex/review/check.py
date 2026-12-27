"""Run from the checkout with python3 playground/opus_codex/review/check.py PATH_TO_ODIN_PROVER."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
GALLERY = HERE.parents[2] / "test" / "logicgallery"

# Independent inventory. A missing procedure or file must fail the run.
GOOD = {
    "logicgallery": """
        and_is_commutative or_is_commutative and_has_neutral or_has_neutral negation_is_involutive
        and_bool or_bool implication_bool negate_bool
        cnf_bottom_literal cnf_variable_literal wi_literal wi_and wi_or wi_negation
        nnf_literal nnf_negated_literal nnf_and nnf_or clause_literal clause_negated_literal
        clause_or cnf_clause cnf_and implication_free to_nnf_negated to_nnf distribute_cnf
        to_cnf convert_to_cnf eval_formula_with_implication_value eval_formula_nnf_value
        eval_clause_cnf_value eval_formula_cnf_value ground_value proposition variable negation
        conjunction disjunction implication assign_formula evaluate_formula
        body_grows body_agrees model_agrees atomic_top atomic_bot atomic_variable atomic_list
        horn_entry convert_variable_atomic convert_right_side_atomic prepend_atoms prepend_entries
        marked_variable negative_list_is_known close_horn horn_satisfiable
        horn_right_proposition horn_right_variable horn_conj_literal horn_conj_and horn_left_top
        horn_left_positive horn_basic_clause horn_basic horn_and flatten_clause hornify_formula
        eval_right_side_value eval_conj_pliteral_value eval_left_side_value
        eval_basic_horn_clause_value eval_horn_clause_value eval_cnf_literal_value
        eval_positive_set_proc eval_negative_set_proc set_contains set_contains_complete
    """,
    "operators": "max_wrapped max_widened guarded",
    "scan": "first",
    "ranges": "runes kind low next_number sum pair_sum pair loop_sum",
}
BAD = {
    "operators": """max_literal_wrong max_typed_wrong min_literal_wrong floor_wrong
                    remainder_wrong literal_wrong typed_wrong""",
    "scan": "skip_wrong",
    "ranges": "bytes_wrong kind_wrong same_wrong distinct_wrong loop_wrong",
    "coverage": "exclusive_wrong",
    "changed": "distribute_cnf flatten_clause horn_satisfiable",
}


def change_copy(dest):
    shutil.copytree(GALLERY, dest)
    for filename, old, new in [
        ("cnf", "return cnf_clause(clause_or(left.clause, right.clause))", "return cnf_clause(left.clause)"),
        ("hornify", "if positive != nil do return nil, nil, false",
         "if positive != nil do return negative, positive, true"),
        ("horn", "\n\treturn ok\n", "\n\treturn !ok\n"),
    ]:
        path = dest / (filename + ".odin")
        source = path.read_text()
        if source.count(old) != 1:
            raise SystemExit(f"Update mutation in {filename} before running this test")
        path.write_text(source.replace(old, new))


def check(binary, folder, mode, home):
    name = folder.name
    good, bad = GOOD.get(name, "").split(), BAD.get(name, "").split()
    cmd = [binary, folder, "-all", "-no-cache", "-jobs:2", "-json", *mode]
    if name == "changed":
        cmd.append("-only:" + ",".join(bad))
    run = subprocess.run(cmd, env=dict(os.environ, HOME=str(home)), stdout=subprocess.PIPE,
                         text=True, timeout=60)
    if run.returncode != int(bool(bad)):
        raise SystemExit(f"{name} exited {run.returncode}\n{run.stdout}")
    report = json.loads(run.stdout)
    rows = report["theorems"]
    expected = dict.fromkeys(good, ("proved",))
    expected.update(dict.fromkeys(bad, ("not proved", "wrong")))
    if not expected or sorted(t["name"] for t in rows) != sorted(expected):
        raise SystemExit(f"Unexpected set of targets in {name}\n{run.stdout}")
    for t in rows:
        if (t["result"] not in expected[t["name"]] or t["from_cache"]
                or "if it terminates" in t["notes"]):
            raise SystemExit(f"Unexpected proof status in {name}\n{run.stdout}")
    diagnostics = {m["theorem"] for m in report["messages"] if m["kind"] in ("NOT PROVED", "WRONG")}
    if not set(bad) <= diagnostics:
        raise SystemExit(f"Missing failure diagnostic in {name}\n{run.stdout}")
    print(name, *mode, report["summary"], flush=True)


def check_guards(binary, tmp):
    # The false compile-time assertion is deliberately invalid Odin. It belongs
    # only in a temporary verifier input, outside the executable fixtures.
    folder = tmp / "guards"
    folder.mkdir()
    (folder / "guards.odin").write_text("""package guards

// @Verif ensures result == x
known :: proc(x: int) -> int {
    #assert(size_of(u64) == 8)
    return x
}

// @Verif ensures result == x
invalid :: proc(x: int) -> int {
    #assert(size_of(u64) == 4)
    return x
}

change :: proc(a: []int) { a[0] = 9 }

// @Verif ensures result == x
stale :: proc(x: int) -> int {
    a := [1]int{x}
    change(a[:])
    return a[0]
}
""")
    run = subprocess.run(
        [binary, folder, "-no-cache", "-all", "-jobs:2", "-without:examples,lemmas", "-json"],
        env=dict(os.environ, HOME=str(tmp)), capture_output=True, text=True, timeout=30,
    )
    report = json.loads(run.stdout)
    rows = sorted((t["name"], t["result"]) for t in report["theorems"])
    if (run.returncode != 1 or rows != [("invalid", "not verified"), ("known", "proved"),
                                       ("stale", "not verified")]
            or "compile-time assertion" not in run.stderr or "crashed" in run.stderr):
        raise SystemExit(f"Unexpected assertion or array guard verdict\n{run.stderr}\n{run.stdout}")
    print("guards", report["summary"], flush=True)


def main(binary):
    with tempfile.TemporaryDirectory() as work:
        tmp = Path(work)
        check_guards(binary, tmp)
        folders = [GALLERY, HERE / "operators", HERE / "scan", HERE / "coverage", HERE / "ranges"]
        for folder in folders + [HERE / "cnf"]:
            subprocess.run(["odin", "run", folder, "-thread-count:2", f"-out:{tmp}/run"],
                           check=True, timeout=60)
        changed = tmp / "changed"
        change_copy(changed)
        subprocess.run(["odin", "check", changed, "-thread-count:2"], check=True, timeout=60)
        for mode in [("-untrained", "-no-ideas"), ("-without:examples,lemmas",)]:
            for folder in folders + [changed]:
                with tempfile.TemporaryDirectory(dir=tmp) as home:
                    check(binary, folder, mode, home)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    main(Path(sys.argv[1]).resolve())
