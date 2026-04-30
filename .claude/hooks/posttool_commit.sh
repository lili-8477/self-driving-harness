#!/usr/bin/env bash
# PostToolUse hook (Write/Edit on progress.md) — auto-commit progress.md after every state change.
set -euo pipefail

HARNESS="${HARNESS_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")"/../.. && pwd)}"
cd "$HARNESS"

parsed="$(python3 -c '
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    print("\t"); sys.exit(0)
agent = d.get("subagent_type") or d.get("agent") or "main"
fp = (d.get("tool_input") or {}).get("file_path") or ""
print(f"{agent}\t{fp}")
' 2>/dev/null || echo $'\t')"

agent="$(printf '%s' "$parsed" | cut -f1)"
file_path="$(printf '%s' "$parsed" | cut -f2)"

case "$file_path" in
  */progress.md|progress.md) ;;
  *) exit 0 ;;
esac

if git diff --quiet -- progress.md 2>/dev/null; then
  exit 0
fi

git add progress.md
git commit -q -m "tick: ${agent:-main} progress.md updated" || true
exit 0
