# Status

Where the work in progress stands, so the next agent can pick it up.
The agent that just worked replaces the fields below in every commit
(see "Handoff between agents" in [`AGENTS.md`](../AGENTS.md)); Git keeps
the history.

- Updated: 2026-12-27 by claude
- Issue: none (asked for directly by the owner)
- Branch: `claude/bootstrap-worktree-guard`: `bootstrap.sh` now exits
  before changing anything (`--dry-run` included) when run from a
  worktree instead of the main checkout. Why: on 2026-12-27 a run from
  the #12 worktree pointed every config at it, and deleting the worktree
  left the links pointing at nothing until a run from `~/dotfiles` fixed
  them. The check was tested on its own (worktree refused; main checkout,
  main checkout through a symlink, a folder with no `.git`, and no `git`
  on PATH all pass). SETUP.md Phase 12f and Troubleshooting mention it.
  Waits on the owner's merge.
- Done: Phase 12, the worktree workflow (#9), a why-comment on every
  `Brewfile` entry (#10), the "Open in VS Code" Quick Action tracked in
  `automator/` and copied by `bootstrap.sh` (#11), its folder icon (#12).
  The live configs are linked into `~/dotfiles` again and the Quick
  Action is `ok`.
- Next: merge, `git -C ~/dotfiles pull --ff-only`, then
  `scripts/cleanup-merged.sh` (and `--apply`) from `~/dotfiles`. The
  backups `~/.dotfiles-backup/20261227-125508` and `20261227-125529`
  hold only symlinks and can be deleted.
- Open questions: whether to add Codex CLI, which waits on a ChatGPT
  plan. Whether to `ollama rm gemma4:e4b-it-q4_K_M` (6.6 GB, from
  earlier testing). Whether the guessed `Brewfile` reasons (`tree`,
  `wget`, `google-chrome`, `firefox@developer-edition`, `figma`) match
  how Alex uses them. Whether `**/.claude/.cc-writes/` belongs in
  `git/gitignore_global` (it was an uncommitted edit in the live
  checkout, since dropped).
