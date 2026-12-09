#!/usr/bin/env bash
# PostToolUse (Edit|Write): format the edited file, then lint it.
# Commands come from .checks in .claude/multipitch.json; {file} is the edited file.
# Lint errors go back to Claude (exit 2) so it fixes them immediately.
# Quality check, not a security boundary: without jq or a profile it does nothing.
set -uo pipefail
source "$(dirname "$0")/lib.sh"
[ -f "$PROFILE" ] || exit 0
command -v jq >/dev/null || exit 0

file=$(jq -r '.tool_input.file_path // empty')
[ -z "$file" ] || [ ! -f "$file" ] && exit 0
case "$file" in */node_modules/* | */dist/* | */build/* | */.git/*) exit 0 ;; esac

fmt=$(profile '.checks.formatFile')
if [ -n "$fmt" ] && has_ext "$file" '.checks.formatExtensions'; then
  run_with_file "$fmt" "$file" >/dev/null 2>&1 || true
fi

lint=$(profile '.checks.lintFile')
if [ -n "$lint" ] && has_ext "$file" '.checks.lintExtensions'; then
  if ! out=$(run_with_file "$lint" "$file" 2>/dev/null); then
    echo "Lint errors in ${file#"$CLAUDE_PROJECT_DIR"/} (fix the cause, do not suppress):" >&2
    echo "$out" | head -40 >&2
    exit 2
  fi
fi
exit 0
