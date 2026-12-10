# Status

Where the work in progress stands, so the next agent can pick it up.
The agent that just worked replaces the fields below in every commit
(see "Handoff between agents" in [`AGENTS.md`](../AGENTS.md)); Git keeps
the history.

- Updated: 2026-12-09 by agy
- Issue: #7
- Branch: `agy/brewfile-why-comments`, PR open: trailing why-comments on the
  12 previously uncommented entries in `Brewfile`. Waits on the owner's
  review and merge.
- Done: Phase 12 + worktree workflow (`#9`), verified on the Mac; every
  `Brewfile` entry now has a why-comment.
- Next: review any "Reasons I guessed" in the PR body, merge `#7`'s PR,
  and run `scripts/cleanup-merged.sh` from `~/dotfiles`.
- Open questions: whether to add Codex CLI, which waits on a ChatGPT
  plan. Whether to `ollama rm gemma4:e4b-it-q4_K_M` (6.6 GB, from
  earlier testing). Whether the guessed `Brewfile` reasons (`tree`,
  `wget`, `google-chrome`, `firefox@developer-edition`, `figma`) match
  how Alex uses them.
