#!/usr/bin/env bash
# PreToolUse hook — append every tool call to .audit.log (append-only).
set -euo pipefail

HARNESS="${HARNESS_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")"/../.. && pwd)}"
LOG="$HARNESS/.audit.log"
mkdir -p "$(dirname "$LOG")"

ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

# Single python invocation; payload comes from stdin; script is -c arg.
parsed="$(python3 -c '
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    print("?\t?\t"); sys.exit(0)
agent = d.get("subagent_type") or d.get("agent") or "main"
tool  = d.get("tool_name") or "?"
inp   = d.get("tool_input") or {}
summary = ""
for k in ("command","file_path","path","query","prompt"):
    v = inp.get(k)
    if v is not None:
        summary = str(v).replace("\n"," ").replace("\t"," ").strip()[:160]
        break
print(f"{agent}\t{tool}\t{summary}")
' 2>/dev/null || echo "?\t?\t")"

agent="$(printf '%s' "$parsed" | cut -f1)"
tool="$(printf '%s' "$parsed" | cut -f2)"
summary="$(printf '%s' "$parsed" | cut -f3-)"

printf '%s | %s | %s | %s\n' "$ts" "$agent" "$tool" "$summary" >> "$LOG"
exit 0
