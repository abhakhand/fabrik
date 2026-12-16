#!/usr/bin/env bash
# PostToolUse hook: runs `dart format` on a .dart file right after Claude
# edits or writes it. Never blocks Claude: if dart is missing or formatting
# fails, it exits quietly.
input=$(cat)

if command -v jq >/dev/null 2>&1; then
  file=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty' 2>/dev/null)
else
  file=$(printf '%s' "$input" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null)
fi

case "$file" in
  *.dart) ;;
  *) exit 0 ;;
esac

[ -f "$file" ] || exit 0
command -v dart >/dev/null 2>&1 || exit 0

dart format "$file" >/dev/null 2>&1 || true
exit 0
