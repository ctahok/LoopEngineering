#!/bin/bash
LOOP_DIR="$HOME/.hermes/loops/state"
echo "=== Loop Health Report ==="
for f in "$LOOP_DIR"/*.json 2>/dev/null; do
  [ ! -f "$f" ] && continue
  name=$(basename "$f" .json)
  status=$(python3 -c "import json; d=json.load(open('$f')); print(d.get('status','unknown'))")
  it=$(python3 -c "import json; d=json.load(open('$f')); print(d.get('iteration',0))")
  max=$(python3 -c "import json; d=json.load(open('$f')); print(d.get('max_iterations',0))")
  echo "$name: status=$status iteration=$it/$max"
done
