#!/usr/bin/env bash
# Stop (quality check, not a security boundary):
# if Claude edited files with .checks.typecheckExtensions (Edit/Write, recorded by
# format-and-lint.sh) since the last check in this session, run .checks.typecheck.
# Turns without such edits and the owner's own uncommitted changes never trigger it.
# Claude has to continue (exit 2) only for errors in files it edited in this
# session; pre-existing errors elsewhere and a missing tool never block.
# At most one forced continuation per stop (stop_hook_active), and Claude Code
# caps repeated Stop blocks on its own.
set -uo pipefail
source "$(dirname "$0")/lib.sh"
[ -f "$PROFILE" ] || exit 0
command -v jq >/dev/null || exit 0

input=$(cat)
[ "$(jq -r '.stop_hook_active // false' <<<"$input")" = "true" ] && exit 0

cmd=$(profile '.checks.typecheck')
exts=$(profile '.checks.typecheckExtensions | join("|")')
[ -z "$cmd" ] || [ -z "$exts" ] && exit 0
cd "$CLAUDE_PROJECT_DIR" || exit 0
dir=$(state_dir) || exit 0
find "$dir" -type f -mtime +2 -delete 2>/dev/null   # forget old sessions
key=$(session_key "$input")
[ -f "$dir/$key.dirty" ] || exit 0                 # no code edits since the last check
rm -f "$dir/$key.dirty"

changed=$(sort -u "$dir/$key.edited" 2>/dev/null | grep -E "\.($exts)\$" || true)
[ -z "$changed" ] && exit 0

out=$(eval "$cmd" 2>&1); rc=$?
[ $rc -eq 0 ] && exit 0

if [ $rc -eq 127 ] || grep -qiE 'command not found|not recognized as' <<<"$out"; then
  jq -nc --arg m "sliceflow: typecheck could not run ($cmd): tool missing. Not verified." '{systemMessage: $m}'
  exit 0
fi

# Keep only error lines that point at a changed file (paths may be relative to a package dir).
own=""
while IFS= read -r line; do
  path=$(grep -oE "[A-Za-z0-9_./@-]+\.($exts)" <<<"$line" | head -1)
  [ -z "$path" ] && continue
  while IFS= read -r f; do
    case "$f" in *"$path") own+="$line"$'\n'; break ;; esac
  done <<<"$changed"
done < <(grep -iE 'error' <<<"$out")

if [ -n "$own" ]; then
  echo "Typecheck errors in files you changed. Fix them before finishing; if you can't, say so and mark the slice blocked:" >&2
  printf '%s' "$own" | head -30 >&2
  exit 2
fi
jq -nc '{systemMessage: "sliceflow: typecheck fails, but only in files not changed in this session (pre-existing errors)."}'
exit 0
