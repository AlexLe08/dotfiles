#!/usr/bin/env bash
# Starts the next task: a new branch from the latest origin/main, in its
# own worktree beside the main checkout, in <checkout>-worktrees/ (so
# ~/dotfiles-worktrees/<branch>, `/` becoming `-`).
#
# Not inside the checkout, unlike the other repos' .claude/worktrees/: on
# the Mac, ~/dotfiles is the live configuration (bootstrap.sh links its
# files into $HOME), so an agent never starts in it or below it. This
# script only adds the worktree; it changes no file of the main checkout.
#
# The branch gets no upstream (--no-track). Branched from origin/main, git
# would otherwise track main, and a bare `git push` would push to it. The
# first push sets the right one: git push -u origin <branch>.
#
# Usage: scripts/new-worktree.sh <branch>   e.g. agy/brewfile-why-comments
set -euo pipefail

branch="${1:?usage: scripts/new-worktree.sh <branch>}"
root="$(cd "$(dirname "$0")/.." && pwd -P)"
# The first entry of `git worktree list` is always the main checkout.
main_checkout="$(git -C "$root" worktree list --porcelain | head -n 1 | sed 's/^worktree //')"
dir="$main_checkout-worktrees/${branch//\//-}"

git -C "$root" fetch -q origin main
mkdir -p "$main_checkout-worktrees"
git -C "$root" worktree add --no-track -b "$branch" "$dir" origin/main
echo "worktree ready: $dir"
