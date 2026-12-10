#!/usr/bin/env bash
# PreToolUse hook (.claude/settings.json): Claude Code may not edit a file in
# the live checkout, the one bootstrap.sh linked into $HOME. On the Mac that
# is ~/dotfiles: an edit there changes the shell, Git and SSH at once, so
# work goes in a worktree from scripts/new-worktree.sh (AGENTS.md).
#
# The live checkout is found from ~/.zshrc's link, not from a fixed path:
# where ~/.zshrc is no link (a cloud session, a fresh Mac), every edit is
# allowed. Bash commands aren't checked; AGENTS.md's rule covers them.
# Written for macOS's bash 3.2; reads the event with jq (Brewfile).
set -euo pipefail

deny() {
  jq -n --arg reason "$1" '{hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "deny",
    permissionDecisionReason: $reason}}'
  exit 0
}

# The real path of a file that may not exist yet: its nearest existing
# parent, resolved, then the rest of the path.
real_path() {
  local dir="$1" rest=""
  while [[ ! -d "$dir" ]]; do
    rest="/$(basename "$dir")$rest"
    dir="$(dirname "$dir")"
  done
  echo "$(cd "$dir" && pwd -P)$rest"
}

event="$(cat)"
link="$(readlink "$HOME/.zshrc" 2>/dev/null)" || exit 0
[[ "$link" == /* ]] || exit 0
# ~/.zshrc -> <checkout>/zsh/zshrc
live="$(cd "$(dirname "$link")/.." 2>/dev/null && pwd -P)" || exit 0

path="$(jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' <<<"$event")"
[[ -n "$path" ]] || exit 0
if [[ "$path" != /* ]]; then
  path="$(jq -r '.cwd // empty' <<<"$event")/$path"
fi
target="$(real_path "$(dirname "$path")")/$(basename "$path")"

case "$target/" in
  "$live"/*)
    deny "$target is in $live, the live checkout linked into \$HOME. Work in a worktree from scripts/new-worktree.sh instead (AGENTS.md)." ;;
esac
exit 0
