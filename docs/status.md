# Status

Where the work in progress stands, so the next agent can pick it up.
The agent that just worked replaces the fields below in every commit
(see "Handoff between agents" in [`AGENTS.md`](../AGENTS.md)); Git keeps
the history.

- Updated: 2026-12-10 by claude
- Issue: none
- Branch: `claude/project-thread-l8wax3`, PR open: a worktree per agent
  task (`scripts/new-worktree.sh`, `scripts/cleanup-merged.sh`), the
  `AGENTS.md` rule, and a Claude Code hook refusing edits in the live
  checkout (`SETUP.md` 12f). Waits on the owner's review and merge.
- Done: Phase 12, verified on the Mac (Ollama, Antigravity CLI, Agent
  Deck with its hooks committed, OpenCode in 12e).
- Next: after the merge, `git -C ~/dotfiles pull --ff-only` on the Mac;
  agents then take `agent:free` issues (#7) in a worktree.
- Open questions: whether to add Codex CLI, which waits on a ChatGPT
  plan. Whether to `ollama rm gemma4:e4b-it-q4_K_M` (6.6 GB, from
  earlier testing).
