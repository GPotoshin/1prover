"""Aliases, overlapping slices, snapshots, calls and loops over records on the heap, and three ports with one store damaged."""

from pathlib import Path
import subprocess
import sys
import tempfile

from check_kernel import HERE, ROOT, check


GUARDS = HERE / "guards/heap"
PACKAGES = {
    "list_removal": ["remove1", "remove2", "first", "of_two"],
    "verifythis_fm2012_treedel": ["search_tree_delete_min"],
    "schorr_waite": ["schorr_waite", "mark_one"],
    "schorr_waite_with_ghost_monitor": ["step", "monitor", "schorr_waite"],
    "schorr_waite_via_recursion": ["body", "aux", "schorr_waite"],
}
# Keep the entire specification in place and damage one store in the implementation.
MUTATIONS = {
    "list_removal": ("prev.next = curr.next", "prev.next = curr"),
    "verifythis_fm2012_treedel": ("pp.left = tt", "pp.left = p"),
    "schorr_waite": ("p.mark = true", "p.mark = false"),
}


def main(binary):
    with tempfile.TemporaryDirectory() as work:
        home = Path(work)
        for directory in [GUARDS, HERE / "guards/heap_graphs", *(ROOT / "test/toccata" / name for name in PACKAGES)]:
            subprocess.run(["odin", "run", directory, f"-out:{home / directory.name}"],
                           check=True, stdout=subprocess.DEVNULL, timeout=30)
        check(binary, home, GUARDS, {
            **dict.fromkeys(("self_cycle", "separate_nodes", "mark", "via_call",
                             "via_helper", "back_edge", "nested_store"), "proved"),
            **dict.fromkeys(("possible_alias", "stale_call", "overlap", "bounds",
                             "nil_access", "stale_loop", "double_count"), "not proved"),
            **dict.fromkeys(("external_alias", "detached", "whole_node"), "not verified"),
        }, "-budget:5000", message="may overlap a writable heap slice")
        for package, names in PACKAGES.items():
            path = ROOT / "test/toccata" / package
            expected = dict.fromkeys(names, "proved")
            report = check(binary, home, path, expected, "-budget:5000")
            if report["messages"] or any(t["notes"] for t in report["theorems"]):
                raise SystemExit(f"Unexpected diagnostics or assumptions in {package}")
            if package in MUTATIONS:
                old, new = MUTATIONS[package]
                source = (path / f"{package}.odin").read_text()
                if source.count(old) != 1:
                    raise SystemExit(f"Update the {package} mutation")
                changed = home / f"broken_{package}"
                changed.mkdir()
                (changed / f"{package}.odin").write_text(source.replace(old, new))
                expected[names[0]] = "not proved"
                if "of_two" in names:
                    expected["of_two"] = "not proved"  # it relies on the broken one
                check(binary, home, changed, expected, "-budget:5000")


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT / "1prover")
