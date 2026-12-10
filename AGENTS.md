# AGENTS.md

Instructions for AI agents editing this repository: Claude Code (which
reads them through `CLAUDE.md`), Codex CLI, Antigravity CLI or any other.
`README.md` is the quick start; `SETUP.md` is the full walkthrough and
the record of why things are the way they are. Read the phase of
`SETUP.md` that covers an area before changing it, and update it in the
same PR.

## What this is

Alex's macOS development environment: the `Brewfile`, shell, Git, SSH,
terminal, mise and Claude Code configs, and the scripts that set up a
Mac mini (M4, 16 GB, Apple Silicon, macOS 26) from them. `bootstrap.sh`
links the configs into `$HOME`, so on the Mac this checkout is the live
configuration.

## Rules

- Never work in the live `~/dotfiles` checkout: its files are linked
  into `$HOME`, so an edit there changes the shell, Git and SSH at once
  (`SETUP.md`, Phase 11a). It stays on `main`: never edit its files,
  switch its branch or start an agent in it. On the Mac, each task gets
  a worktree (see Workflow); a cloud session works in its own checkout.
  For Claude Code, `.claude/hooks/no-live-edits.sh` refuses edits there;
  every other agent keeps this rule by itself.
- Never run `bootstrap.sh`, `macos.sh`, `brew bundle`, `brew install`,
  `mise install`, `colima` or anything else that installs or changes the
  Mac. Write the change and the steps; the owner runs them.
- The repository is public. No secrets, names, emails, hostnames, keys
  or personal apps: those go in the `.local` files and `Brewfile.local`,
  which are never committed (`SETUP.md`, "Not in the repo").
- Every `Brewfile` line has a comment saying why it's there ("If you
  can't explain why something is installed, it doesn't go in the
  Brewfile"). Homebrew installs system tools; mise installs language
  toolchains.
- Check install commands and settings against the tool's current docs,
  not memory, and say in the PR what was checked and when.
- Don't edit the Docker Desktop block at the top of `zsh/zprofile`
  (`SETUP.md`, Phase 9c).
- Shell changes keep `bash -n` (scripts) and `zsh -n` (zsh files)
  passing; `SETUP.md`'s Verify blocks say how the owner checks the rest
  on the Mac.

## Workflow

- `main` takes changes through PRs; the owner merges. Never push to
  `main`.
- On the Mac, each task starts in a new worktree:
  `scripts/new-worktree.sh <branch>` branches from the latest
  `origin/main` with no upstream, into `~/dotfiles-worktrees/<branch, /
  as ->`, outside the live checkout. Start the agent there. With no
  upstream, a bare `git push` can't hit `main`; push with
  `git push -u origin <branch>`.
- Once the PR has merged, the owner runs `scripts/cleanup-merged.sh`
  (a dry run), then `--apply`, from `~/dotfiles`, to remove its worktree
  and local branch.
- Commit subjects and PR titles start with the area: `SETUP:`,
  `Brewfile:`, `mise:`, `zsh:`, `AGENTS:` and so on.
- Stage files by name and check `git diff --staged` before committing,
  never `git commit -a`.

## Handoff between agents

More than one AI tool may work here, and one may pick up where another
stopped, for instance when a usage limit cuts a task short. They never
talk to each other; they hand off through this file, `docs/status.md`
and GitHub issues.

- Before starting, read `docs/status.md` and the issue you were given.
- Work on a branch named for the agent: `claude/…`, `codex/…` or `agy/…`
  (Antigravity CLI).
- Update `docs/status.md` in every commit, not only at the end: a limit
  can stop an agent mid-task, and the next one starts from that file.
  Replace its fields rather than adding a log; Git keeps the history.
- Open a PR and stop there; never merge it. The owner merges.
- Issues meant for an agent carry one label saying which: `agent:claude`
  (Claude Code), `agent:codex` (Codex CLI) or `agent:free` (a free tool,
  such as Antigravity CLI or Ollama).
