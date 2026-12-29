# Status

Where the work in progress stands, so the next agent can pick it up.
The agent that just worked replaces the fields below in every commit
(see "Handoff between agents" in [`AGENTS.md`](../AGENTS.md)); Git keeps
the history.

- Updated: 2026-12-28 by claude
- Issue: none (asked for directly by the owner)
- Branch: `claude/agents-macos-user`, for the agents' separate Standard
  macOS user. `zsh/zprofile` sets `CLAUDE_CODE_PACKAGE_MANAGER_AUTO_UPDATE=1`
  only when Homebrew's prefix is writable (its owner), and `zsh/zshrc` runs
  `compinit -u` when Homebrew's prefix belongs to another user, so that user's
  shells stop asking about insecure directories. Both were tried as a
  non-owner in a throwaway `HOME` (old: the question, flag `1`; new: no
  question, flag unset); not yet as the owner. SETUP.md has the new Phase 13 (closing the owner's files, the user, `use_pty`, its dotfiles and tokens, its own clones, Verify), Phase 11's notes on the flag, the Decisions line and a Troubleshooting row; README's quick start points to it.
  The agents' user couldn't push here (on purpose): it left a patch for the
  owner to apply, push and open as a PR.
- Done: Phase 12, the worktree workflow (#9), a why-comment on every
  `Brewfile` entry (#10), the "Open in VS Code" Quick Action (#11, #12),
  `bootstrap.sh` refusing worktrees (#13), GitHub credential helpers (#14).
- Next: the owner applies the patch, checks as their own user that a new
  shell still prints `1` for the flag and no compinit question, pushes and
  opens the PR. After the merge, in the agents' user, delete the `=0` line
  from `~/.zprofile.local`.
- Open questions: whether to add Codex CLI, which waits on a ChatGPT
  plan. Whether to `ollama rm gemma4:e4b-it-q4_K_M` (6.6 GB, from
  earlier testing). Whether the guessed `Brewfile` reasons (`tree`,
  `wget`, `google-chrome`, `firefox@developer-edition`, `figma`) match
  how Alex uses them. Whether `**/.claude/.cc-writes/` belongs in
  `git/gitignore_global`.
