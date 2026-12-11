#!/usr/bin/env bash
# PreToolUse (Bash): deterministic checks before Claude commits, pushes or opens a PR.
#  - git push / gh pr create: run ship.secretScan over the commits not yet on any
#    remote ({range} = "HEAD --not --remotes"). Findings, or a scanner that can't
#    run, block the command (exit 2), because a pushed secret can't be taken back.
#  - with ship.confirm = "pr-only" (commit, push and PR without asking):
#    git commit / git push on the base branch are blocked.
# Matches the command text, like permission rules: unusual invocations may slip
# through. Without jq, a profile or a matching command it does nothing.
set -uo pipefail
source "$(dirname "$0")/lib.sh"
[ -f "$PROFILE" ] || exit 0
command -v jq >/dev/null || exit 0

input=$(cat)
cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
[ -n "$cmd" ] || exit 0
# Quoted text (commit messages, PR bodies) is not a command: drop it before matching.
cmd=$(tr '\n' ' ' <<<"$cmd" | sed -E 's/"[^"]*"//g'"; s/'[^']*'//g")
dir=$(jq -r '.cwd // empty' <<<"$input"); [ -d "$dir" ] || dir="$CLAUDE_PROJECT_DIR"

S='(^|[;&|(`[:space:]])'
G="${S}git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+" # git, options like -C <dir>
is_commit=0; is_gitpush=0; is_push=0
grep -qE "${G}commit([[:space:]]|$)" <<<"$cmd" && is_commit=1
grep -qE "${G}push([[:space:]]|$)" <<<"$cmd" && is_gitpush=1 && is_push=1
grep -qE "${S}gh[[:space:]]+pr[[:space:]]+create([[:space:]]|$)" <<<"$cmd" && is_push=1
[ $is_commit = 1 ] || [ $is_push = 1 ] || exit 0

if [ "$(profile '.ship.confirm')" = "pr-only" ] && { [ $is_commit = 1 ] || [ $is_gitpush = 1 ]; }; then
  base=$(profile '.baseBranch'); base=${base:-main}
  if [ "$(git -C "$dir" branch --show-current 2>/dev/null)" = "$base" ]; then
    echo "sliceflow: no commit or push on the base branch '$base'. Create the slice branch first (branchPattern in .claude/sliceflow.json)." >&2
    exit 2
  fi
fi

[ $is_push = 1 ] || exit 0
scan=$(profile '.ship.secretScan')
[ -n "$scan" ] || exit 0
scan=${scan//\{range\}/HEAD --not --remotes}
out=$(cd "$dir" && eval "$scan" 2>&1) && exit 0
rc=$?
if [ $rc = 127 ] || [ $rc = 126 ]; then
  echo "sliceflow: the secret scan could not run (ship.secretScan: $(profile '.ship.secretScan')). Nothing was pushed. Ask the owner to install the scanner or to push themselves." >&2
else
  echo "sliceflow: the secret scan found possible secrets in commits not yet pushed. Nothing was pushed. Remove them from the commits (not just from the working tree), tell the owner, and never print the secret:" >&2
  echo "$out" | tail -40 >&2
fi
exit 2
