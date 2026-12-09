# Status

Where the work in progress stands, so the next agent can pick it up.
The agent that just worked replaces the fields below in every commit
(see "Handoff between agents" in [`AGENTS.md`](../AGENTS.md)); Git keeps
the history.

- Updated: 2026-12-09 by claude
- Issue: none
- Branch: none in progress (`claude/status-phase12-done` only updates
  this file).
- Done: Phase 12, verified on the Mac: Ollama with `gemma4:12b` (100%
  GPU in `ollama ps`) and `qwen3.5:4b`, Antigravity CLI signed in,
  Agent Deck with its Claude Code hooks committed (#5) and both safety
  switches off. `~/dotfiles` is clean and in sync with `main`.
- Next: nothing queued.
- Open questions: whether to add Codex CLI, which waits on a ChatGPT
  plan. Whether to `ollama rm gemma4:e4b-it-q4_K_M` (6.6 GB, from
  earlier testing).
