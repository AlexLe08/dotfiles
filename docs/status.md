# Status

Where the work in progress stands, so the next agent can pick it up.
The agent that just worked replaces the fields below in every commit
(see "Handoff between agents" in [`AGENTS.md`](../AGENTS.md)); Git keeps
the history.

- Updated: 2026-12-09 by claude
- Issue: none
- Branch: `claude/agent-deck-hooks`: commits the Claude Code hooks and
  status-line wrapper that Agent Deck wrote into `claude/settings.json`,
  and rewrites `SETUP.md` Phase 12d (run Agent Deck once before writing
  its config, set `dangerous_mode` and `auto_trust_folders` to false,
  what the hooks do and how to remove them).
- Done: Phase 12 run on the Mac: Ollama with `gemma4:12b` and
  `qwen3.5:4b`, Antigravity CLI signed in, Agent Deck with its hooks.
- Next: the owner merges, then on the Mac runs
  `git -C ~/dotfiles checkout claude/settings.json && git -C ~/dotfiles pull`
  (the live checkout already has the same change uncommitted).
- Open questions: whether to add Codex CLI, which waits on a ChatGPT
  plan. Whether to `ollama rm gemma4:e4b-it-q4_K_M` (6.6 GB, from
  earlier testing).
