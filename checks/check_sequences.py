"""Run native examples, verify the sequence proofs and test damaged copies."""

import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

from check_kernel import ROOT, check


PACKAGES = {
    "linked_list_rev": "app in_place_reverse",
    "queue_two_lists": "push peek pop clear copy is_empty length_of count reverse append_list transfer",
    "same_fringe": "spine eq_enum same_fringe leaf",
    "snapshotable_trees": "bst_mem bst_add spine create_iterator has_next next add contains snapshot",
    "verifythis_2024_challenge0": "str_len concat split delete concat2 insert test_delete test_insert",
    "verifythis_2015_dancing_links": "remove put_back",
    "there_and_back_again": "take_all split_last convolution_rec convolution palindrome",
    "subsequence": "drop_first aux is_subsequence",
}
# Mutate executable statements only. Keep the specifications and helpers intact.
MUTATIONS = {
    "linked_list_rev": [
        ("app", "next[p] = l2", "next[p] = -1"),
        ("in_place_reverse", "next[p] = r", "next[p] = -1"),
    ],
    "queue_two_lists": [("reverse", "List(T){node.first, result}", "List(T){node.first, nil}")],
    "verifythis_2015_dancing_links": [("put_back", "prev[next[i]] = i", "prev[next[i]] = prev[i]")],
    "subsequence": [("aux", "if j == len(u) do return false", "if j == len(u) do return true")],
}


# Concrete witnesses make each negative test independent of solver timeouts.
WITNESSES = {
    "app": """links := [2]int{-1, -1}
        h := app(links[:], 0, 1)
        return h == 0 && links[0] == 1""",
    "in_place_reverse": """links := [2]int{1, -1}
        h := in_place_reverse(links[:], 0)
        return h == 1 && links[1] == 0""",
    "reverse": """tail := List(int){2, nil}
        head := List(int){1, &tail}
        r := reverse(&head)
        return r != nil && r.rest != nil && r.rest.first == 1""",
    "put_back": """prev, next := [2]int{1, 1}, [2]int{1, 1}
        put_back(prev[:], next[:], 0, []int{1})
        return prev[1] == 0 && next[1] == 0""",
    "aux": 'return !aux("x", "", 0, 0)',
}


def main(binary):
    with tempfile.TemporaryDirectory() as work:
        home = Path(work)
        for name, inventory in PACKAGES.items():
            package = ROOT / "test/toccata" / name
            subprocess.run(["odin", "run", package, f"-out:{home / name}"],
                           check=True, stdout=subprocess.DEVNULL, timeout=30)
            report = check(binary, home, package, dict.fromkeys(inventory.split(), "proved"), "-budget:5000")
            if report["messages"] or any(t["notes"] for t in report["theorems"]):
                raise SystemExit(f"Unexpected diagnostics or assumptions in {name}")
            for proc, before, after in MUTATIONS.get(name, []):
                source = (package / f"{name}.odin").read_text()
                if source.count(before) != 1:
                    raise SystemExit(f"Update the {proc} mutation")
                changed = home / f"broken_{proc}"
                changed.mkdir()
                (changed / f"{name}.odin").write_text(source.replace(before, after))
                driver = f"""package {name}
import "core:os"
holds :: proc() -> bool {{
    {WITNESSES[proc]}
}}
main :: proc() {{
    if !holds() do os.exit(42)
}}
"""
                (changed / "witness.odin").write_text(driver)
                exe = home / f"witness_{proc}"
                subprocess.run(["odin", "build", changed, f"-out:{exe}"], check=True, timeout=30)
                if subprocess.run([exe], timeout=5).returncode != 42:
                    raise SystemExit(f"The witness no longer detects the {proc} mutation")
                run = subprocess.run([binary, changed, "-all", "-jobs:2", "-json", "-cache:refresh",
                                      "-disable:examples", "-budget:2000"],
                                     env=dict(os.environ, HOME=work), capture_output=True, timeout=30)
                data = json.loads(run.stdout)
                rows = [t for t in data["theorems"] if t["name"] == proc]
                if (run.returncode != 1 or data["interrupted"] or len(rows) != 1
                        or rows[0]["result"] not in ("not proved", "wrong")):
                    raise SystemExit(f"Unexpected result for broken {proc}: {rows}")
                print(changed.name, rows[0]["result"], rows[0].get("reason", ""))


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT / "1prover")
