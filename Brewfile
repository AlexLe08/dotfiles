# Brewfile: everything this Mac should have installed.
# Install:   brew bundle --no-upgrade --file=~/dotfiles/Brewfile
# Check:     brew bundle check --no-upgrade --verbose --file=~/dotfiles/Brewfile
# Update:    brew bundle dump --force --file=~/dotfiles/Brewfile
# Do NOT run `brew bundle cleanup --force` unless you mean to uninstall
# everything that isn't listed here.

# ---- Core CLI ----
brew "git"                      # newer than Apple's bundled git
brew "gh"                       # GitHub CLI: auth, PRs, issues from the terminal
brew "mise"                     # runtime manager: Node, pnpm, Python, global CLIs
brew "starship"                 # prompt
brew "zsh-autosuggestions"      # gray history-based suggestions while typing (sourced in zsh/zshrc)
brew "zsh-syntax-highlighting"  # colors valid/invalid commands as you type (sourced last in zsh/zshrc)
brew "fzf"                      # fuzzy finder; Ctrl+R history search
brew "ripgrep"                  # fast grep (rg)
brew "fd"                       # fast find
brew "jq"                       # JSON on the command line
brew "bat"                      # cat with syntax highlighting
brew "tree"                     # directory listings as a tree
brew "wget"                     # download files from URLs on the command line
brew "tlrc"                     # simplified man pages (replaces deprecated tldr)
brew "age"                      # file encryption (project dependency)
brew "typos-cli"                # spell checker; pre-commit hooks and check scripts run it
brew "gitleaks"                 # secret scanner; pre-commit hooks and check scripts run it

# ---- Containers ----
# Docker Desktop provides the docker CLI, compose, and buildx.
# Colima and OrbStack both work with that CLI via `docker context`.
brew "colima"                   # main engine for real projects (FOSS, no license strings)
cask "docker-desktop"           # learning; free under Docker's personal/small-business terms
cask "orbstack"                 # learning; free for personal, non-commercial use only

# ---- Terminal & editor ----
cask "ghostty"                  # primary terminal (free, native, fast; config in ghostty/config)
cask "visual-studio-code"       # primary editor (Settings Sync + vscode/extensions.txt)
# cask "cursor"                 # uncomment when you're ready to switch

# ---- Productivity ----
cask "raycast"                  # launcher + window management + clipboard history
cask "rustdesk"                 # remote desktop (open source); updated by brew, not its own updater

# Local LLM runtime for development (free, no API spend). Run on demand: `ollama serve`.
brew "ollama"

# AI coding agent CLI (stable channel; ~1 week behind latest, skips bad releases)
cask "claude-code"
# Free coding agent (agy) for small jobs; Homebrew updates it, not `agy update`
cask "antigravity-cli"
# Terminal dashboard of running agent sessions; pulls in tmux
brew "agent-deck"
# Open-source coding agent that runs local Ollama models, at no cost (homebrew-core, not its author's tap)
brew "opencode"

# ---- Browsers ----
cask "google-chrome"            # primary browser and Chromium DevTools for web dev
cask "firefox@developer-edition"  # cross-browser testing and Firefox DevTools

# ---- API & database tools ----
cask "bruno"                    # source of truth: collections live in your repos
cask "postman"                  # learning/familiarity; keep real secrets out of synced envs
cask "beekeeper-studio"         # database GUI for SQLite and Postgres

# ---- Design & recording ----
cask "figma"                    # UI design and inspecting design files
cask "kap"                      # screen recording; demo GIFs for READMEs and PRs
cask "keycastr"                 # shows keystrokes on screen while recording
brew "ffmpeg"                   # trim, crop, re-encode recordings (e.g. MOV -> MP4 for LinkedIn)

# ---- Fonts ----
cask "font-jetbrains-mono-nerd-font"  # monospace font with icons for Ghostty and VS Code terminal
