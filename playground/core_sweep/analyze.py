#!/usr/bin/env python3
import json
from collections import Counter, defaultdict
from pathlib import Path

data = json.loads(Path("/Users/giorno/projects/odin-prover/playground/core_sweep/results.json").read_text())

print(f"Total packages tested: {len(data)}")
by_status = Counter(r["crash"] or r["result"] for r in data)
print("\n== Status Breakdown ==")
for k, v in by_status.most_common():
    print(f"  {k:15s}: {v}")

print(f"\nHashed: {sum(1 for r in data if r['hashed'])}/{len(data)}")
print(f"RC==0 : {sum(1 for r in data if r['rc'] == 0)}/{len(data)}")
print(f"Median elapsed (non-timeout): {sorted(r['elapsed_ms'] for r in data if r['crash'] != 'TIMEOUT')[len(data)//2]:.1f} ms")

print("\n== Crash Packages ==")
crashes = defaultdict(list)
for r in data:
    if r["crash"]:
        sig = (r["crash"], r["reasons"][0][:120] if r["reasons"] else "")
        crashes[sig].append(f"{r['pkg']}:{r['proc']}")
for (kind, msg), pkgs in sorted(crashes.items(), key=lambda kv: -len(kv[1])):
    print(f"\n[{kind}] ({len(pkgs)} packages) {msg}")
    print("  " + ", ".join(pkgs[:15]) + (f" ... (+{len(pkgs)-15} more)" if len(pkgs) > 15 else ""))

print("\n== Top NOT VERIFIED / Error Reasons ==")
reasons = Counter()
examples = {}
for r in data:
    if r["crash"]:
        continue
    for line in r["reasons"]:
        # normalize proc/type names slightly
        norm = line
        for marker in ["has no clauses in collections/", "isn't supported", "some of its clauses are broken", "a 'where' with something else", "a type other than int"]:
            if marker in line:
                if marker == "has no clauses in collections/":
                    norm = "calling external proc without clauses in collections/"
                elif marker == "a 'where' with something else":
                    norm = "unsupported 'where' clause (not NAME == ...)"
                elif marker == "a type other than int":
                    norm = "unsupported type (outside int/bool/string/u8..u64/f32/f64/simple structs/enums/etc.)"
                elif marker == "some of its clauses are broken":
                    norm = "some of its clauses are broken"
                break
        if "': " in norm:
            pass
        reasons[norm[:140]] += 1
        examples.setdefault(norm[:140], r["pkg"])
for msg, cnt in reasons.most_common(25):
    print(f"  {cnt:3d}x  {msg}  (e.g. {examples[msg]})")

print("\n== Proved Out-of-the-Box (ensures true) ==")
proved = [r for r in data if r["result"] == "proved" and not r["crash"]]
for r in proved:
    print(f"  {r['pkg']}:{r['proc']} ({r['elapsed_ms']} ms, {r['lines']} lines, hashed={r['hashed']})")

print("\n== Slowest non-timeout packages ==")
for r in sorted([r for r in data if r["crash"] != "TIMEOUT"], key=lambda x: -x["elapsed_ms"])[:15]:
    print(f"  {r['elapsed_ms']:7.1f} ms  {r['pkg']}:{r['proc']}  ({r['crash'] or r['result']}, {r['lines']} lines)")

print("\n== Packages with invalid JSON or unknown status ==")
for r in data:
    if not r["crash"] and r["result"] == "unknown":
        print(f"  {r['pkg']}:{r['proc']} rc={r['rc']} hashed={r['hashed']} reasons={r['reasons'][:2]}")
