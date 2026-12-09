#!/usr/bin/env bash
# Stop (quality check, not a security boundary):
# if files with .checks.typecheckExtensions changed in the working tree, run
# .checks.typecheck. Claude has to continue (exit 2) only for errors in files it
# changed; pre-existing errors elsewhere and a missing tool never block.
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
git rev-parse --git-dir >/dev/null 2>&1 || exit 0

changed=$( { git diff --name-only HEAD; git ls-files --others --exclude-standard; } 2>/dev/null | grep -E "\.($exts)\$" | sort -u || true)
[ -z "$changed" ] && exit 0

out=$(eval "$cmd" 2>&1); rc=$?
[ $rc -eq 0 ] && exit 0

if [ $rc -eq 127 ] || grep -qiE 'command not found|not recognized as' <<<"$out"; then
  jq -nc --arg m "multipitch: typecheck could not run ($cmd): tool missing. Not verified." '{systemMessage: $m}'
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
jq -nc '{systemMessage: "multipitch: typecheck fails, but only in files not changed in this session (pre-existing errors)."}'
exit 0
