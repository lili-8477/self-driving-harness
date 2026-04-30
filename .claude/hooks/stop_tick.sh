#!/usr/bin/env bash
# Stop hook — re-prompt "/tick" after every stop unless paused or complete.
# Emits a JSON decision on stdout. Pause: `touch ~/.claude/.tick_paused`.
set -euo pipefail

# Default to the directory containing this hooks/ folder; override with HARNESS_DIR.
HARNESS="${HARNESS_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")"/../.. && pwd)}"
PROGRESS="$HARNESS/progress.md"
PAUSE="$HOME/.claude/.tick_paused"

# Pause file → no re-prompt
if [[ -f "$PAUSE" ]]; then
  exit 0
fi

# Terminal status → no re-prompt
if [[ -f "$PROGRESS" ]] && grep -q '^## Status: complete' "$PROGRESS"; then
  exit 0
fi

# Otherwise re-prompt with the /tick slash command.
cat <<'JSON'
{"decision":"block","reason":"Run /tick to advance the harness. To pause, touch ~/.claude/.tick_paused."}
JSON
