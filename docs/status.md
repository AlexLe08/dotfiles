# Status

Where the work in progress stands, so the next agent can pick it up.
The agent that just worked replaces the fields below in every commit
(see "Handoff between agents" in [`AGENTS.md`](../AGENTS.md)); Git keeps
the history.

- Updated: 2026-12-10 by claude
- Issue: none
- Branch: `claude/project-thread-6rcb3u`: OpenCode in the Brewfile
  (homebrew-core) and `SETUP.md` Phase 12e (64K context with Docker
  off, `~/.config/opencode/opencode.jsonc` that asks before edits and
  shell commands, Agent Deck session). PR open, waiting on Alex.
- Done: Phase 12a-12d, verified on the Mac earlier.
- Next: after merge, Alex runs `brew bundle`, writes the OpenCode config
  and runs 12e's first run and Verify on the Mac. Open issue #7 also
  edits the Brewfile (different lines).
- Open questions: whether to add Codex CLI, which waits on a ChatGPT
  plan. Whether to `ollama rm gemma4:e4b-it-q4_K_M` (6.6 GB, from
  earlier testing). Whether OpenCode's status shows correctly in Agent
  Deck (not checked from the docs).
