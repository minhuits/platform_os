#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MIN_COVERAGE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --min) MIN_COVERAGE="$2"; shift 2 ;;
    -h|--help) echo "Usage: scripts/coverage.sh [--min <percent>]"; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

cd "$ROOT_DIR"
rm -rf "$ROOT_DIR/coverage"
flutter test --coverage

python3 - "$ROOT_DIR/coverage" "$MIN_COVERAGE" <<'PY'
import pathlib, sys

cov_dir = pathlib.Path(sys.argv[1])
min_cov = float(sys.argv[2]) if sys.argv[2] else None
lcov_path = cov_dir / "lcov.info"

lf = lh = 0
for line in lcov_path.read_text().splitlines():
    if line.startswith("LF:"):
        lf += int(line[3:])
    elif line.startswith("LH:"):
        lh += int(line[3:])

pct = (lh / lf * 100.0) if lf else 0.0
summary = "\n".join([
    "",
    "| Package | Covered Lines | Total Lines | Coverage |",
    "| :--- | ---: | ---: | ---: |",
    f"| `platform_os` | {lh} | {lf} | {pct:.1f}% |",
])
print(summary)
(cov_dir / "summary.md").write_text(summary + "\n")

if min_cov is not None and pct < min_cov:
    sys.exit(1)
PY
