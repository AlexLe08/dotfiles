# Status

Where the work in progress stands, so the next agent can pick it up.
The agent that just worked replaces the fields below in every commit
(see "Handoff between agents" in [`AGENTS.md`](../AGENTS.md)); Git keeps
the history.

- Updated: 2026-12-30 by claude
- Issue: none (asked for directly by the owner)
- Branch: `AlexLe08/claude-push-notif-settings` (the owner's):
  `claude/settings.json` turns on phone pushes when a session waits on
  you (`inputNeededNotifEnabled`, "Push when actions required"), and
  `.github/pull_request_template.md`, so PRs here start from Why, What,
  Checked, After merging and Not verified; `SETUP.md`'s table lists
  both. Stacked on it, `claude/agents-full-claude-login`: Phase 13 has
  the agents' user sign in to Claude Code with a full claude.ai login
  instead of a `setup-token` one. The agents' user can't push here: it
  left both as patches for the owner to apply.
- Done: Phase 12, the worktree workflow (#9), a why-comment on every
  `Brewfile` entry (#10), the "Open in VS Code" Quick Action (#11, #12),
  `bootstrap.sh` refusing worktrees (#13), GitHub credential helpers (#14),
  Phase 13, the agents' separate macOS user (#15), and its token's
  one-year life (#16).
- Next: merge, `git -C ~/dotfiles pull --ff-only` in both users, then
  `scripts/cleanup-merged.sh` (and `--apply`) from `~/dotfiles`. After
  the login PR: Phase 13's Verify as the agents' user, then delete the
  commented-out `CLAUDE_CODE_OAUTH_TOKEN` line from its
  `~/.zprofile.local` and revoke that token. Not yet seen working: a push
  when a session waits on a permission prompt.
- Open questions: whether to add Codex CLI, which waits on a ChatGPT
  plan. Whether to `ollama rm gemma4:e4b-it-q4_K_M` (6.6 GB, from
  earlier testing). Whether the guessed `Brewfile` reasons (`tree`,
  `wget`, `google-chrome`, `firefox@developer-edition`, `figma`) match
  how Alex uses them. Whether `**/.claude/.cc-writes/` belongs in
  `git/gitignore_global`.
