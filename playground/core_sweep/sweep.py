#!/usr/bin/env python3
import json
import os
import re
import subprocess
import sys
import time
from collections import Counter
from pathlib import Path

ODIN_ROOT = Path("/usr/local/Paquets/odin-macos-arm64-nightly+2026-12-01")
CORE_DIR = ODIN_ROOT / "core"
REPO = Path("/Users/giorno/projects/odin-prover")
ODIN_PROVER = REPO / "odin-prover"
OUT_DIR = REPO / "playground" / "core_sweep"
FILES_DIR = OUT_DIR / "files"

PROC_RE = re.compile(r"^([a-zA-Z_][a-zA-Z0-9_]*)\s*::\s*proc(?:\s+\"[a-z]+\")?\s*\(")
PKG_RE = re.compile(r"^\s*package\s+([a-zA-Z_][a-zA-Z0-9_]*)", re.MULTILINE)
SKIP_PARTS = {"tests", "test", "example", "examples", "bench", "benchmarks"}
OS_SUFFIXES = ("_windows.odin", "_linux.odin", "_freebsd.odin", "_openbsd.odin", "_netbsd.odin",
               "_js.odin", "_wasi.odin", "_haiku.odin", "_android.odin", "_ios.odin", "_orca.odin",
               "_darwin_amd64.odin", "_linux_amd64.odin", "_essence.odin")

def find_packages():
    pkgs = []
    for root, dirs, files in os.walk(CORE_DIR):
        p = Path(root)
        rel = p.relative_to(CORE_DIR)
        if any(part in SKIP_PARTS for part in rel.parts):
            continue
        odin_files = sorted(f for f in files if f.endswith(".odin") and not f.endswith(OS_SUFFIXES))
        if not odin_files:
            continue
        # prefer main file matching dir name or shortest non-doc file
        chosen = None
        for f in odin_files:
            if f in ("doc.odin", "docs.odin"):
                continue
            fp = p / f
            try:
                text = fp.read_text(encoding="utf-8", errors="ignore")
            except Exception:
                continue
            pm = PKG_RE.search(text)
            if not pm:
                continue
            pkg_name = pm.group(1)
            # find a proc line
            for line in text.splitlines():
                m = PROC_RE.match(line)
                if m:
                    chosen = (str(rel), pkg_name, str(fp.relative_to(ODIN_ROOT)), m.group(1))
                    break
            if chosen:
                break
        if chosen:
            pkgs.append(chosen)
    return sorted(pkgs)

def classify_error(rc, stdout, stderr):
    combo = (stderr + "\n" + stdout)
    if rc == -11 or rc == 139:
        return "SIGSEGV"
    if rc == -6 or rc == 134:
        return "SIGABRT"
    if rc == -999:
        return "TIMEOUT"
    if "Bounds check failed" in combo:
        return "BOUNDS_CHECK"
    if "Index out of range" in combo or "slice bounds" in combo:
        return "BOUNDS_CHECK"
    if "panic" in combo.lower() and "NOT VERIFIED" not in combo and "WRONG" not in combo:
        return "PANIC"
    if "nil pointer" in combo.lower() and "NOT VERIFIED" not in combo and "WRONG" not in combo:
        return "NIL_DEREF"
    return None

def run_one(rel_pkg, pkg_name, rel_file, proc_name):
    slug = rel_pkg.replace("/", "__").replace("-", "_")
    odin-prover_file = FILES_DIR / f"{slug}.odin-prover"
    content = f"// Auto-sweep for core:{rel_pkg}\npackage {pkg_name}\n\n@(Verify=core:{rel_file[len('core/'):]}:{proc_name})\nensures true\n"
    odin-prover_file.write_text(content, encoding="utf-8")
    t0 = time.monotonic()
    try:
        cp = subprocess.run(
            [str(ODIN_PROVER), "-no-cache", "-json", str(odin-prover_file)],
            capture_output=True, text=True, timeout=10, cwd=str(REPO)
        )
        rc, out, err = cp.returncode, cp.stdout, cp.stderr
    except subprocess.TimeoutExpired as e:
        rc = -999
        out = e.stdout.decode("utf-8", "ignore") if isinstance(e.stdout, bytes) else (e.stdout or "")
        err = e.stderr.decode("utf-8", "ignore") if isinstance(e.stderr, bytes) else (e.stderr or "")
    elapsed_ms = (time.monotonic() - t0) * 1000.0
    after = odin-prover_file.read_text(encoding="utf-8", errors="ignore")
    hashed = "#" in after
    crash = classify_error(rc, out, err)
    parsed = None
    if out.strip().startswith("{"):
        try:
            parsed = json.loads(out)
        except Exception:
            parsed = None
    summary = ""
    reasons = []
    if parsed:
        summary = parsed.get("summary", "")
        for msg in parsed.get("messages", []):
            reasons.append(f"{msg.get('kind')}: {msg.get('text')}")
    else:
        for line in (err + "\n" + out).splitlines():
            s = line.strip()
            if s and not s.startswith("{") and len(s) < 220:
                reasons.append(s)
        reasons = reasons[:5]
    return {
        "pkg": rel_pkg,
        "odin_pkg": pkg_name,
        "file": rel_file,
        "proc": proc_name,
        "rc": rc,
        "elapsed_ms": round(elapsed_ms, 1),
        "hashed": hashed,
        "crash": crash,
        "summary": summary,
        "lines": parsed.get("lines", 0) if parsed else 0,
        "result": parsed["theorems"][0]["result"] if parsed and parsed.get("theorems") else ("crash" if crash else "unknown"),
        "reasons": reasons[:4],
    }

def main():
    FILES_DIR.mkdir(parents=True, exist_ok=True)
    pkgs = find_packages()
    print(f"Found {len(pkgs)} core packages with procs.", flush=True)
    results = []
    for idx, (rel_pkg, pkg_name, rel_file, proc_name) in enumerate(pkgs, 1):
        res = run_one(rel_pkg, pkg_name, rel_file, proc_name)
        results.append(res)
        status = res["crash"] or res["result"]
        if idx % 20 == 0 or res["crash"]:
            print(f"[{idx}/{len(pkgs)}] {rel_pkg}:{proc_name} -> {status} ({res['elapsed_ms']} ms) hashed={res['hashed']}", flush=True)
    (OUT_DIR / "results_v2.json").write_text(json.dumps(results, indent=2), encoding="utf-8")
    counts = Counter(r["crash"] or r["result"] for r in results)
    print("\n=== SUMMARY ===")
    for k, v in counts.most_common():
        print(f"  {k}: {v}")
    print(f"  hashed: {sum(1 for r in results if r['hashed'])}/{len(results)}")

if __name__ == "__main__":
    main()
