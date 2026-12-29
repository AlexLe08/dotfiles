# Status

Where the work in progress stands, so the next agent can pick it up.
The agent that just worked replaces the fields below in every commit
(see "Handoff between agents" in [`AGENTS.md`](../AGENTS.md)); Git keeps
the history.

- Updated: 2026-12-28 by claude
- Issue: none (asked for directly by the owner)
- Branch: `claude/setup-token-expiry`: Phase 13 and Upkeep say the agents'
  `claude setup-token` token lasts one year and how to replace it, and that
  it can't do Remote Control or claude.ai connectors (checked against Claude
  Code's authentication docs on 2026-12-28). The agents' user can't push
  here: it left a patch for the owner to apply, push and open as a PR.
- Done: Phase 12, the worktree workflow (#9), a why-comment on every
  `Brewfile` entry (#10), the "Open in VS Code" Quick Action (#11, #12),
  `bootstrap.sh` refusing worktrees (#13), GitHub credential helpers (#14),
  Phase 13, the agents' separate macOS user (#15). After #15, both users
  pulled it, the agents' user's `=0` line is gone, and Phase 13's Verify
  passes as that user.
- Next: merge, `git -C ~/dotfiles pull --ff-only` in both users, then
  `scripts/cleanup-merged.sh` (and `--apply`) from `~/dotfiles`. The agents'
  token needs replacing around 2027-12-28.
- Open questions: whether to add Codex CLI, which waits on a ChatGPT
  plan. Whether to `ollama rm gemma4:e4b-it-q4_K_M` (6.6 GB, from
  earlier testing). Whether the guessed `Brewfile` reasons (`tree`,
  `wget`, `google-chrome`, `firefox@developer-edition`, `figma`) match
  how Alex uses them. Whether `**/.claude/.cc-writes/` belongs in
  `git/gitignore_global`.
