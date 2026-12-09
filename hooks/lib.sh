# Shared helpers for multipitch hooks. The project profile is .claude/multipitch.json.
# Without a profile the hooks do nothing. Projects set up before 0.3 still have .claude/flow.json.
PROFILE="${CLAUDE_PROJECT_DIR:-.}/.claude/multipitch.json"
[ -f "$PROFILE" ] || PROFILE="${CLAUDE_PROJECT_DIR:-.}/.claude/flow.json"

profile() { # profile '<jq filter>' -> raw value or empty
  [ -f "$PROFILE" ] && jq -r "$1 // empty" "$PROFILE" 2>/dev/null
}

has_ext() { # has_ext <file> <jq filter for extension array>
  local ext="${1##*.}" e
  for e in $(profile "$2 | .[]?"); do [ "$e" = "$ext" ] && return 0; done
  return 1
}

run_with_file() { # run_with_file '<command with {file}>' <file>
  local cmd="${1//\{file\}/$(printf '%q' "$2")}"
  (cd "$CLAUDE_PROJECT_DIR" && eval "$cmd")
}
