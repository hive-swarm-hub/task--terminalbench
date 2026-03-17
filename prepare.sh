#!/usr/bin/env bash
set -euo pipefail

echo "Checking prerequisites..."
which harbor >/dev/null 2>&1 || { echo "ERROR: harbor not installed. Run: uv tool install harbor"; exit 1; }
docker ps >/dev/null 2>&1 || { echo "ERROR: Docker not running."; exit 1; }

mkdir -p data

python3 << 'PY'
import json, pathlib, subprocess

# Get all task names from Terminal-Bench 2.0
result = subprocess.run(
    ["gh", "api", "repos/laude-institute/terminal-bench-2/contents/", "--jq", ".[].name"],
    capture_output=True, text=True)
names = [n for n in result.stdout.strip().split("\n")
         if n and n not in ("LICENSE", "README.md", ".gitignore")]

out = pathlib.Path("data/test.jsonl")
with out.open("w") as f:
    for name in sorted(names):
        f.write(json.dumps({"task_name": name}) + "\n")
print(f"Wrote {len(names)} tasks to {out}")
PY

echo "Done. $(wc -l < data/test.jsonl | xargs) tasks in data/test.jsonl"
