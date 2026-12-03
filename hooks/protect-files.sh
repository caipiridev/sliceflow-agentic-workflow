#!/usr/bin/env bash
# PreToolUse (Edit|Write): block edits to protected files. Exit 2 = block.
# Patterns: .protect in .claude/flow.json (globs relative to the project root,
# "!" prefix = exception). Defaults apply when the profile has none.
set -uo pipefail
source "$(dirname "$0")/lib.sh"

file=$(jq -r '.tool_input.file_path // empty')
[ -z "$file" ] && exit 0
rel=${file#"${CLAUDE_PROJECT_DIR:-}"/}
base=$(basename "$file")

patterns=$(profile '.protect | .[]?')
[ -z "$patterns" ] && patterns=$'.env\n.env.*\n!.env.example\n*.pem\n*.key'

blocked=""
while IFS= read -r p; do
  [ -z "$p" ] && continue
  neg=""; [ "${p:0:1}" = "!" ] && { neg=1; p=${p:1}; }
  if [[ "$rel" == $p || "$base" == $p ]]; then
    if [ -n "$neg" ]; then blocked=""; else blocked="$p"; fi
  fi
done <<<"$patterns"

if [ -n "$blocked" ]; then
  echo "Blocked by flow: $rel matches protected pattern '$blocked'. Ask the owner to change it, or use the proper tool (e.g. the package manager, the migration generator)." >&2
  exit 2
fi
exit 0
