# Shared helpers for sliceflow hooks. The project profile is .claude/sliceflow.json.
# Without a profile the hooks do nothing. Projects set up before 0.3 still have .claude/flow.json.
PROFILE="${CLAUDE_PROJECT_DIR:-.}/.claude/sliceflow.json"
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

# Per-session record of the files Claude edited, kept inside the repo's .git dir
# (never committed). The Stop hook typechecks only when Claude edited matching
# files since the last check, so the owner's own uncommitted work and turns
# without code edits never trigger a full typecheck.
state_dir() { # state_dir -> <git dir>/sliceflow, created; fails outside a git repo
  local g; g=$(git -C "$CLAUDE_PROJECT_DIR" rev-parse --absolute-git-dir 2>/dev/null) || return 1
  mkdir -p "$g/sliceflow" 2>/dev/null && echo "$g/sliceflow"
}

session_key() { # session_key '<hook input json>' -> file-safe session id
  local id; id=$(jq -r '.session_id // empty' <<<"$1" 2>/dev/null | tr -cd 'A-Za-z0-9_-')
  echo "${id:-nosession}"
}
