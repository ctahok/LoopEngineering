#!/bin/bash
set -euo pipefail
LOOP_NAME="${1:?Usage: run-loop.sh <loop-name>}"
LOOP_DIR="$HOME/.hermes/loops"
STATE_FILE="$LOOP_DIR/state/${LOOP_NAME}.json"
MAX_ITERATIONS=10
[ ! -f "$STATE_FILE" ] && { echo "ERROR: No state for '$LOOP_NAME'"; exit 1; }
ITERATION=$(python3 -c "import json; d=json.load(open('$STATE_FILE')); print(d.get('iteration', 0))")
echo "[loop/$LOOP_NAME] Starting iteration $((ITERATION + 1))..."
if [ "$ITERATION" -ge "$MAX_ITERATIONS" ]; then
  echo "[loop/$LOOP_NAME] MAX ITERATIONS. Terminating."
  python3 -c "import json; d=json.load(open('$STATE_FILE')); d['status']='max_iterations_reached'; d['completed_at']='$(date -Iseconds)'; json.dump(d, open('$STATE_FILE','w'),indent=2)"
  exit 0
fi
python3 -c "import json; d=json.load(open('$STATE_FILE')); d['iteration']=d.get('iteration',0)+1; d['last_run']='$(date -Iseconds)'; json.dump(d, open('$STATE_FILE','w'),indent=2)"
echo "[loop/$LOOP_NAME] Iteration $ITERATION complete"
