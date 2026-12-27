# Status

Where the work in progress stands, so the next agent can pick it up.
The agent that just worked replaces the fields below in every commit
(see "Handoff between agents" in [`AGENTS.md`](../AGENTS.md)); Git keeps
the history.

- Updated: 2026-12-27 by claude
- Issue: none (asked for directly by the owner)
- Branch: `claude/open-in-vscode`: tracks the "Open in VS Code" Finder
  Quick Action in `automator/` and has `bootstrap.sh` copy it (not link
  it) into `~/Library/Services/` with a new `copy()`. `copy()` was tested
  on macOS with `/bin/bash` 3.2 against temporary folders (dry run, first
  install, re-run, backup of a changed copy, a symlink in the way, a
  missing source). SETUP.md Phase 7 and the README's conventions explain
  it. No `vscode/settings.json`: Settings Sync already carries
  `"workbench.startupEditor": "terminal"`. Waits on the owner's merge.
- Done: Phase 12, the worktree workflow (#9), a why-comment on every
  `Brewfile` entry (#10).
- Next: merge, `git -C ~/dotfiles pull --ff-only`, then
  `./bootstrap.sh --dry-run` from `~/dotfiles` should print `ok` for
  `~/Library/Services/Open in VS Code.workflow`; then
  `scripts/cleanup-merged.sh`. The live checkout has an uncommitted
  change to `git/gitignore_global` (`**/.claude/.cc-writes/`) that isn't
  part of this branch.
- Open questions: whether to add Codex CLI, which waits on a ChatGPT
  plan. Whether to `ollama rm gemma4:e4b-it-q4_K_M` (6.6 GB, from
  earlier testing). Whether the guessed `Brewfile` reasons (`tree`,
  `wget`, `google-chrome`, `firefox@developer-edition`, `figma`) match
  how Alex uses them.
