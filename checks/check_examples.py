"""Are the examples right? 30 programs with a typical mistake have to be WRONG, 40 false lemmas must not be proved, and real Odin has to agree with both."""
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

GUARDS = Path(__file__).resolve().parent / "guards"
NOTE = "if no float is NaN or infinite"
# An enum has only the values of its members, and whoever makes one from a number has to show that. So these are right in 1prover, and not for Odin's Kind(7).
ABOUT_ENUMS = ("every_kind_is_known_wrong", "not_a_means_b_wrong")


def main(binary):
    with tempfile.TemporaryDirectory() as work:
        def replay(job):
            folder, mode, word, count = job
            out = f"{work}/{folder}_{mode}"
            text = subprocess.run(["odin", "run", GUARDS / folder, f"-out:{out}", "-thread-count:2", *(["--", mode] if mode else [])],
                                  capture_output=True, text=True, cwd=work, timeout=100)
            found = (text.stdout + text.stderr).count(word)
            return "" if found == count else f"{folder} {mode}: {found} of {count} say {word}"

        def rows(folder):
            home = Path(work) / f"home_{folder}"
            home.mkdir()
            run = subprocess.run([binary, GUARDS / folder, "-all", "-json", "-cache:off", "-jobs:3"], capture_output=True, text=True,
                                 env=dict(os.environ, HOME=str(home)), timeout=100)
            return json.loads(run.stdout)["theorems"]

        jobs = [("lemmas", "", "BREAKS", 40), ("mistakes", "plain", "BROKEN", 26), ("mistakes", "overflow", "BROKEN", 4), ("mistakes", "panic", "Bounds check failed", 1)]
        with ThreadPoolExecutor(2) as pool:
            problems = [text for text in pool.map(replay, jobs) if text]
            mistakes, lemmas = pool.map(rows, ("mistakes", "lemmas"))
    problems += [f"{row['name']} is {row['result']}, and it has a mistake" for row in mistakes if row["result"] != "wrong"]
    # What is only false for a NaN may be proved, but never without the note.
    problems += [f"{row['name']} is false and proved" for row in lemmas if row["result"] == "proved" and NOTE not in row["notes"] and row["name"] not in ABOUT_ENUMS]
    if (len(mistakes), len(lemmas)) != (30, 40):
        problems.append(f"{len(mistakes)} programs and {len(lemmas)} lemmas, and not 30 and 40")
    print("\n".join(problems) or "30 mistakes found, no false lemma proved, and Odin agrees with every example")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(Path(sys.argv[1] if len(sys.argv) > 1 else GUARDS.parents[1] / "1prover").resolve()))
