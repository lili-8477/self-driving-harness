#!/usr/bin/env bash
# PostToolUse hook (Bash matching sbatch) — capture the SLURM jobid into .jobs.log
set -euo pipefail

HARNESS="${HARNESS_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")"/../.. && pwd)}"
LOG="$HARNESS/.jobs.log"
mkdir -p "$(dirname "$LOG")"

parsed="$(python3 -c '
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    print("\t"); sys.exit(0)
cmd = (d.get("tool_input") or {}).get("command","") or ""
out = (d.get("tool_response") or {}).get("stdout","") or ""
# Use sentinel separator unlikely to appear in fields
print(f"{cmd}\t__OUT__\t{out}")
' 2>/dev/null || echo $'\t__OUT__\t')"

cmd="$(printf '%s' "$parsed" | awk -F'\t__OUT__\t' '{print $1}')"
out="$(printf '%s' "$parsed" | awk -F'\t__OUT__\t' '{print $2}')"

case "$cmd" in
  *sbatch*) ;;
  *) exit 0 ;;
esac

step_id="$(printf '%s' "$cmd" | grep -oE 'scripts/[a-z_]+' | head -1 | sed 's|scripts/||')"
[[ -z "$step_id" ]] && step_id="unknown"

jobid="$(printf '%s' "$out" | grep -oE 'Submitted batch job [0-9]+' | grep -oE '[0-9]+' | head -1)"
[[ -z "$jobid" ]] && exit 0

ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
printf '%s | %s | %s\n' "$step_id" "$jobid" "$ts" >> "$LOG"
exit 0
