#!/usr/bin/env bash
# Stop: if files with .checks.typecheckExtensions changed in the working tree,
# Claude may only finish its turn when .checks.typecheck passes. Exit 2 = keep working.
set -uo pipefail
source "$(dirname "$0")/lib.sh"
[ -f "$PROFILE" ] || exit 0

input=$(cat)
[ "$(jq -r '.stop_hook_active // false' <<<"$input")" = "true" ] && exit 0  # no loops

cmd=$(profile '.checks.typecheck')
[ -z "$cmd" ] && exit 0
cd "$CLAUDE_PROJECT_DIR" || exit 0
git rev-parse --git-dir >/dev/null 2>&1 || exit 0

exts=$(profile '.checks.typecheckExtensions | join("|")')
[ -z "$exts" ] && exit 0
changed=$( { git diff --name-only HEAD; git ls-files --others --exclude-standard; } 2>/dev/null | grep -E "\.($exts)\$" || true)
[ -z "$changed" ] && exit 0

if ! out=$(eval "$cmd" 2>&1); then
  echo "Typecheck fails. Fix it before finishing, or tell the owner why it can't be fixed now:" >&2
  echo "$out" | grep -iE 'error' | head -30 >&2
  exit 2
fi
exit 0
