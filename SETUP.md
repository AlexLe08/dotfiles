# Mac Development Setup

Revision 4 (October 2026). Rewritten after a full phase-by-phase setup of a Mac mini (macOS 26, Apple Silicon), so every step here has actually been run, and every gotcha below was actually hit.

This document has two jobs:

1. **Rebuild a Mac from scratch** with this repo, in order, with a check after each phase.
2. **Record why things are the way they are**, so future-you doesn't undo a decision without knowing what it was protecting against.

## Principles

- **Reproducible.** Apps, tools, and config live in this repo. Setting up a new Mac is a clone and a handful of commands, not an afternoon of clicking.
- **Symlinked configs.** Files in `$HOME` are links into this repo. When a tool (or a third-party app) edits its config, the change shows up in `git status`. That visibility caught three apps editing these files during the original setup.
- **`.local` files for anything machine-specific or private.** Never committed (`.gitignore` has `*.local`). Keeps the repo safe to make public.
- **Verify every phase before starting the next.** A problem found right away is a minute's fix; found three phases later, it's an investigation.
- **Stage by name, review, then commit.** `git add <file>`, `git diff --staged`, `git commit`. Not `git commit -am`, which sweeps in every modified tracked file, including edits an app made behind your back.
- **If you can't explain why something is installed, it doesn't go in the Brewfile.**

## What's in the repo

| Path | Becomes | Purpose |
|---|---|---|
| `Brewfile` | n/a | Dev tools and apps, safe to publish |
| `bootstrap.sh` | n/a | Symlinks configs into `$HOME` (copies the one Quick Action); backs up anything it replaces; has `--dry-run` |
| `macos.sh` | n/a | macOS preferences via `defaults write` |
| `zsh/zprofile` | `~/.zprofile` | Login shells: Homebrew env, Claude Code's auto-update flag (for Homebrew's owner only), then `.zprofile.local`, then Docker Desktop's CLI first on PATH |
| `zsh/zshrc` | `~/.zshrc` | Unique PATH, completions (no "insecure directories" question for a user who doesn't own Homebrew), history, editor, mise, Starship, fzf, plugins |
| `git/gitconfig` | `~/.gitconfig` | Shared Git behavior (no identity) |
| `git/gitconfig.local.example` | `~/.gitconfig.local` | Template for identity and signing (copied once, never committed) |
| `git/gitignore_global` | `~/.gitignore_global` | macOS junk ignored in every repo |
| `ssh/config` | `~/.ssh/config` | Includes `~/.ssh/config.local`, then GitHub key + Keychain |
| `ghostty/config` | `~/.config/ghostty/config` | Font, Option-as-Alt, theme |
| `mise/config.toml` | `~/.config/mise/config.toml` | Global Node, pnpm, Python |
| `claude/settings.json` | `~/.claude/settings.json` | Claude Code user settings: update channel, Manual start mode, Remote Control at startup, and phone pushes when Claude decides or a session waits on you |
| `AGENTS.md`, `CLAUDE.md` | n/a | Rules for AI agents editing this repo (Claude Code reads `AGENTS.md` through `CLAUDE.md`) |
| `scripts/new-worktree.sh`, `scripts/cleanup-merged.sh` | n/a | A worktree per agent task, outside the live checkout, and removing it after the merge (Phase 12f) |
| `.claude/settings.json`, `.claude/hooks/` | n/a | Claude Code's settings for working on this repo: no pushes to `main`, no edits in the live checkout (Phase 12f) |
| `docs/status.md` | n/a | Where an agent's work on this repo stands, for the next agent |
| `.github/pull_request_template.md` | n/a | What a PR here says: why, what, what was checked, what to run after merging, what wasn't verified |
| `vscode/extensions.txt` | n/a | Short core list of editor extensions |
| `automator/Open in VS Code.workflow` | `~/Library/Services/Open in VS Code.workflow` (a **copy**, not a link) | Finder Quick Action: opens the selected folders in VS Code (Phase 7) |

**Not in the repo, on purpose:**

| File | Holds |
|---|---|
| `~/dotfiles/Brewfile.local` | Personal apps (media, chat, games). Backed up by Time Machine, not GitHub |
| `~/.gitconfig.local` | Name, email, signing key, signing switches, `allowed_signers` path |
| `~/.zprofile.local` | Machine-specific login settings (e.g. OrbStack's shell integration); in the agents' user, its GitHub token (Phase 13) |
| `/Library/Application Support/ClaudeCode/managed-settings.json` | Claude Code settings no user can override: the claude.ai connectors off for every user (Phase 13c) |
| `~/.zshrc.local` | Machine-specific interactive settings (currently unused) |
| `~/.ssh/config.local` | Machine-specific SSH includes (e.g. OrbStack's `orb` host) |
| `~/.claude/` (all but `settings.json`) | Claude Code's prompt history (`history.jsonl`), session transcripts (`projects/`), caches. Never linked, never committed |
| `~/.ollama/` | Ollama's downloaded models (gigabytes each) and logs |
| `~/.gemini/` | Antigravity CLI's settings and rules; its sign-in is in the macOS keychain |
| `~/.config/agent-deck/`, `~/.local/share/agent-deck/` | Agent Deck's config and session list |
| `~/.config/opencode/` | OpenCode's settings (Phase 12e) |

## Decisions at a glance

| Area | Choice | Why |
|---|---|---|
| Package manager | Homebrew + `Brewfile` / `Brewfile.local` | Declarative; two explicit files so personal apps never reach the public repo |
| System tools vs language tools | Homebrew for system tools, **mise for language toolchains** | Always obvious where something came from; no "which Python is this?" |
| Terminal | Ghostty | Free, native, fast |
| Shell | Plain zsh + Starship + 2 plugins (no Oh My Zsh) | You know what every line does |
| Node | Global `node = "24"` (major pin), per-project `.nvmrc` | The `lts` alias moves on someone else's schedule (Node 26 became LTS in October 2026). 24 is supported until April 2028. Projects from quick-start-repo pin `lts/*` in `.nvmrc` instead, so they run the current LTS (26) |
| JS package manager | pnpm globally; per project, whatever the lockfile says | Installing with the wrong one ignores the lockfile |
| Editor | VS Code; Settings Sync is the source of truth; Cursor later | Sync covers settings, keybindings, snippets; `extensions.txt` is just the core |
| Git auth + signing | One SSH key (passphrase + Keychain) for both | Simple, free, "Verified" on GitHub |
| API client | Bruno for real work, Postman for familiarity | Bruno collections are readable YAML files in the repo |
| Containers | **Colima** main; Docker Desktop and OrbStack for learning | Colima has no license strings for a project seeking users |
| `docker` CLI | Docker Desktop's (`~/.docker/bin`), first on PATH | Doesn't depend on a learning tool staying installed |
| Self-updating apps | **The app updates itself** | Two updaters means drift; macOS also blocks Homebrew from modifying some apps |
| AI coding agent | Claude Code, **Homebrew cask (stable channel)** | In the Brewfile; updates itself through Homebrew via one env var; no Node dependency |
| Agent permissions | **Start in Manual**; commits and pushes don't ask | See every action while learning; Claude commits and pushes for you, and each project's deny rules and GitHub rulesets keep it off `main`; agents run as a **separate Standard macOS user** (Phase 13), so they can't reach your keychain logins whatever the deny rules say |
| Local model | Ollama **formula**, served on demand; `gemma4:12b`, or `qwen3.5:4b` while Docker runs | No menu-bar app or login item holding memory; the model is picked to fit 16 GB beside Docker (Phase 12) |
| Free coding agent | Antigravity CLI (`agy`), **Homebrew cask** | Free Google plan takes small jobs; Homebrew updates it like everything else |
| Agent dashboard | Agent Deck from **homebrew-core**, not its author's tap | Same tool, no third-party tap to trust |
| Local coding agent | OpenCode from **homebrew-core**, not its author's tap; local Ollama models only | No account, no API spend, code stays on the Mac; the core formula trails the tap by a little, which is fine for a tool that takes small jobs |

---

## Phase 0: Baseline

### 0a. System Settings, by hand

- **Software Update:** install everything pending first; enable automatic security responses.
- **FileVault:** on. Store the recovery key off this Mac.
- **Firewall:** on (Network → Firewall). Allow Node the first time a dev server listens.
- **Caps Lock → Control:** System Settings → Keyboard → Modifier Keys, **unless Karabiner-Elements is running**. Karabiner routes the keyboard through a virtual device, so do the remap in Karabiner → Simple Modifications instead.
- **Time Machine:** to an external drive.

### 0b. Inventory (when setting up a Mac that already has stuff on it)

```bash
mkdir -p ~/setup-backup
cp ~/.zshrc ~/.zprofile ~/.gitconfig ~/setup-backup/ 2>/dev/null
uname -m                          # arm64
brew --version                    # already installed?
brew list --cask; ls /Applications
brew leaves --installed-on-request   # formulae you asked for (not dependencies)
volta list all 2>/dev/null        # old global Node tools, if any
ls -la ~ | grep -E '\.(zshenv|zlogin|profile|bashrc|bash_profile)$'
```

`brew leaves --installed-on-request` is the inventory that matters. `brew list --formula` is mostly dependencies you never chose.

### Verify

```bash
fdesetup status                                                    # FileVault is On.
/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate   # enabled
```

---

## Phase 1: Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
```

On an existing install: `brew update`, then decide on upgrades. A one-time `brew upgrade` here is the right call: it's the cheapest moment to absorb breakage, and the only "upgrade everything" step in this plan.

**Read `brew doctor` warnings rather than guessing.** For deprecated formulae, `brew info <name>` names the reason and usually the replacement (`tldr` → `tlrc`). Untrusted third-party taps: trust the narrowest thing you need (`brew trust --formula ...`), or untap. To remove an unknown formula, look first: `brew info <name>` and `brew deps --installed --direct <name>`, then `brew uninstall` + `brew autoremove`. Config files left in `/opt/homebrew/etc` after an uninstall are kept on purpose; delete them by hand if you're sure.

### Verify

```bash
which -a brew                 # only /opt/homebrew/bin/brew
ls /usr/local/bin/brew 2>/dev/null && echo "INTEL BREW FOUND" || echo "clean"
brew doctor                   # Your system is ready to brew.
xcode-select -p               # CommandLineTools or Xcode.app, both fine
```

---

## Phase 2: This repo, then the Brewfiles

### 2a. Get the repo

The repo is private and SSH keys don't exist yet (Phase 5), so the first clone uses `gh` over HTTPS:

```bash
brew install git gh
gh auth login                                  # GitHub.com > HTTPS > browser login
gh repo clone AlexLe08/dotfiles ~/dotfiles
```

Keep dotfiles on the **internal drive**, at `~/dotfiles`. Every config in `$HOME` will link into it; on an external drive, an unmounted or slow-mounting disk silently breaks your shell, Git and SSH, and the mount path can change.

### 2b. Recreate `Brewfile.local`

It's not on GitHub. Restore it from Time Machine, or rewrite it:

```ruby
# Brewfile.local: personal apps for THIS machine. Not committed (see .gitignore).
# Install: brew bundle --no-upgrade --file=~/dotfiles/Brewfile.local
cask "keka"
cask "sublime-text"
cask "vesktop"
cask "vlc"
```

### 2c. Adopt apps already installed by hand

`brew bundle` fails on apps dragged into `/Applications`. Adopt them so Homebrew tracks them without touching settings (settings live in `~/Library`). Quit each app first; run one at a time.

```bash
brew bundle check --verbose --file=~/dotfiles/Brewfile   # lists what's missing
brew install --cask --adopt visual-studio-code           # repeat per app
```

On a version mismatch: update the app with its own updater and retry; `--force` only if that fails.

### 2d. Install

```bash
cd ~/dotfiles
brew bundle install --no-upgrade --file=Brewfile
brew bundle install --no-upgrade --file=Brewfile.local
```

**Ignore install caveats** telling you to edit `.zshrc` (zsh plugins) or `brew services start colima`. The repo's `zshrc` handles the plugins, and Colima is configured in Phase 9. **Don't launch OrbStack yet** (Phase 9).

`mise` prints a hint suggesting its own binary instead of Homebrew's. Measured on this machine: `mise hook-env` costs about 30ms per prompt, and Starship (about 43ms) is the larger cost. Keep Homebrew's.

### Verify

```bash
brew bundle check --no-upgrade --file=Brewfile          # satisfied
brew bundle check --no-upgrade --file=Brewfile.local    # satisfied
mise --version && starship --version && colima version
brew doctor
git status                                              # clean
```

---

## Phase 3: macOS defaults

```bash
mkdir -p ~/setup-backup/defaults
for d in NSGlobalDomain com.apple.finder com.apple.dock com.apple.screencapture com.apple.desktopservices; do
  defaults export "$d" ~/setup-backup/defaults/"$d".plist
done
less macos.sh && ./macos.sh
```

Then log out and back in (key repeat needs it).

**Manual step, every time:** Cmd+Shift+5 → Options → Other Location → `~/Screenshots`. Setting the location with `defaults write` broke screenshots on macOS 26 ("Unable to capture desktop image"); choosing it in the UI works, most likely because the UI grants folder access.

"Keep folders on top" only applies to windows **sorted by name**; Downloads sorts by Date Added, so it mixes. That's expected.

### Verify

```bash
defaults read NSGlobalDomain AppleShowAllExtensions                 # 1
defaults read NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled    # 0
defaults read com.apple.desktopservices DSDontWriteUSBStores        # 1
```

By hand: Cmd+Shift+3 saves to `~/Screenshots`; holding a key repeats; `"quotes"` stay straight in TextEdit; Dock hides.

---

## Phase 4: Shell

Keep one terminal window open and untouched as a lifeline; test everything in **new** windows.

### 4a. Migrating from Oh My Zsh and/or Volta (skip on a clean Mac)

```bash
time zsh -i -c exit                   # before-number (run 3x, use the warm ones)
find ~/.oh-my-zsh/custom -type f ! -name "example*"   # custom files OMZ auto-loads
grep -c "git " ~/.zsh_history          # sanity check for the alias count below
for a in $(alias | grep -E "^g[a-z0-9]*='git" | cut -d= -f1); do
  c=$(grep -cE "(^|;)${a}( |$)" ~/.zsh_history 2>/dev/null); [ "$c" -gt 0 ] && echo "$c $a"
done | sort -rn | head -15             # OMZ git aliases you actually use
```

Then remove them:

```bash
rm -rf ~/.volta                        # Volta has no uninstaller
cat ~/.zshenv ~/.profile               # Volta's installer writes PATH lines here
rm ~/.zshenv ~/.profile                # only if that's ALL they contain
rm -rf ~/.oh-my-zsh
rm -f ~/.zcompdump*                    # stale completion cache from OMZ
```

If Claude Code was installed before, move its old config aside **before** bootstrap
(bootstrap puts a link inside `~/.claude`, so moving the folder afterward moves the link too):

```bash
mkdir -p ~/setup-backup/claude-old
mv ~/.claude ~/.claude.json ~/setup-backup/claude-old/ 2>/dev/null
```

Check projects for `"volta"` pins first (mise doesn't read that field):
`grep -rl '"volta"' <projects-dir> --include=package.json --exclude-dir=node_modules`.

Removing Volta also removes its global tools (e.g. CLIs installed with `npm i -g`). Their config folders in `~` stay.

### 4b. Bootstrap

```bash
cd ~/dotfiles
./bootstrap.sh --dry-run
./bootstrap.sh
```

**Immediately** restore your Git identity, before any commit. Bootstrap replaced `~/.gitconfig`:

```bash
git config --file ~/.gitconfig.local user.name  "$(git config --file ~/setup-backup/.gitconfig user.name)"
git config --file ~/.gitconfig.local user.email "$(git config --file ~/setup-backup/.gitconfig user.email)"
```

On a fresh Mac, set them directly with `git config --file ~/.gitconfig.local user.name "..."`. Use your GitHub noreply address. Always write identity with `--file ~/.gitconfig.local`; `--global` writes into the repo through the symlink.

If `git init` runs before bootstrap, the branch is `master`: `git branch -m master main`.

### 4c. Ghostty

Open Ghostty; the config is already linked. **Ghostty only allows comments on their own line.** A trailing `# comment` becomes part of the value and makes the setting invalid. Always run `ghostty +validate-config` after editing.

`macos-option-as-alt = left` lets left Option act as Alt (Option+. inserts the previous command's last argument) while right Option still types `é ©`. Option+←/→ word-jumping works either way, so it's not a test of this setting.

When SSHing into servers, `TERM=xterm-ghostty` may be unknown there ("unknown terminal type"). Ghostty's shell-integration options can handle this; set it up when you first hit it.

### Verify (new window)

```bash
ls -la ~/.zshrc ~/.zprofile ~/.gitconfig ~/.ssh/config ~/.claude/settings.json   # all -> ~/dotfiles/...
echo $PATH | tr ':' '\n' | sort | uniq -d                  # prints nothing
git config user.email && git config init.defaultBranch     # your noreply / main
ghostty +validate-config && echo "config valid"
for i in 1 2 3; do time zsh -i -c exit; done
echo hi   # comment                                         # prints just: hi
```

By hand: Starship prompt; `git ch<Tab>` completes; Ctrl+R opens fzf; gray autosuggestions; `ls` green, `lss` red.

**Startup time:** about 200ms warm on this machine, and accepted. Profiling showed `compinit` dominates; the completion cache is reused normally (it's rebuilt once whenever the set of completion files changes, which is the 500ms first run you'll sometimes see). Ruled out: working directory, Docker completions, a running Colima VM. If it gets noticeably worse, profile it (see Troubleshooting).

---

## Phase 5: SSH key, GitHub, signing

### 5a. Key

```bash
ssh-keygen -t ed25519 -C "<your-noreply-email>"     # default path; SET a passphrase
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
```

A passphrase protects every copy of the key, including Time Machine's. The Keychain means you won't retype it.

Never reuse a CI deploy key (e.g. `github-actions-deploy`) as a personal key.

### 5b. GitHub

```bash
gh auth refresh -h github.com -s admin:public_key,admin:ssh_signing_key
gh config set git_protocol ssh
gh ssh-key add ~/.ssh/id_ed25519.pub --type authentication --title "Mac mini"
gh ssh-key add ~/.ssh/id_ed25519.pub --type signing --title "Mac mini (signing)"
git -C ~/dotfiles remote set-url origin git@github.com:AlexLe08/dotfiles.git
```

The first SSH connection asks you to confirm GitHub's host key. Compare it to GitHub's published fingerprints (ED25519: `SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU`) before typing yes.

### 5c. Signing

```bash
git config --file ~/.gitconfig.local commit.gpgsign true
git config --file ~/.gitconfig.local tag.gpgSign true
echo "$(git config user.email) $(cat ~/.ssh/id_ed25519.pub)" > ~/.ssh/allowed_signers
git config --file ~/.gitconfig.local gpg.ssh.allowedSignersFile ~/.ssh/allowed_signers
```

Turn signing on only **after** the key exists; before that, every commit fails. If signing later fails or asks for the passphrase (e.g. after a restart): `ssh-add --apple-use-keychain ~/.ssh/id_ed25519`.

### 5d. Retire old keys

Order matters: add the new key, **verify** (push something and see "Verified"), then `gh ssh-key delete <id>` and delete the old files. Revoking on GitHub is what makes old copies (e.g. in backups) useless.

### Verify

```bash
ssh -T git@github.com                                  # Hi <username>!
ssh -vT git@github.com 2>&1 | grep -iE "offering|authenticated"   # offers id_ed25519
git --no-pager log --show-signature -1                 # Good "git" signature
gh ssh-key list                                        # only current keys
```

On GitHub, the latest commit shows **Verified**. Older unsigned commits show no badge; don't rewrite history to sign them.

---

## Phase 6: Runtimes with mise

```bash
mise doctor          # "problems" before install are just "not installed yet"
mise install
```

`mise doctor` reporting "tool X is not installed" before `mise install` is the expected state, not an error.

**Per project:** add a version pin if missing. `.nvmrc` rather than `mise.toml`, because every Node tool and CI service reads `.nvmrc`:

```bash
echo "24" > .nvmrc
```

Projects made from quick-start-repo already have one: `.nvmrc` says `lts/*`, so `mise install` there installs the current LTS (26 now) beside the global 24, and the global stays put.

mise reads `.nvmrc` / `.node-version` / `.python-version` / `.java-version` / `global.json` because of `idiomatic_version_file_enable_tools` in `mise/config.toml`; recent mise versions don't by default. Use the package manager matching the lockfile (`package-lock.json` → npm, `pnpm-lock.yaml` → pnpm). Projects on Node 20 are past end-of-life (April 2026): bump them to 24 and run their tests.

Global CLIs that should survive Node upgrades: `mise use --global npm:<package>`. Python tooling (`uv`): `mise use --global uv` when a Python project needs it, not before.

Never `sudo npm install -g`.

### Verify

```bash
mise doctor                  # No problems found
mise ls                      # node 24.x, pnpm, python 3.13
which -a python3             # mise's first, /usr/bin/python3 last
```

Then in a real project: `mise ls --current`, `node -v` matches its pin, install, run the dev server.

---

## Phase 7: Editor

**Settings Sync is the source of truth** (Accounts icon → Backup and Sync Settings, GitHub). `vscode/extensions.txt` is a short core list for bootstrapping, not a mirror:

```bash
xargs -L1 code --install-extension < ~/dotfiles/vscode/extensions.txt
```

Removed during setup, and why: `vs-code-prettier-eslint` (double-formats alongside the separate Prettier and ESLint extensions), Live Server (unmaintained; Vite does it), Code Runner (runs outside the project's environment), Auto Rename Tag, Trailing Spaces and color extensions (built into VS Code now). Tailwind's extension belongs in a project's `.vscode/extensions.json` recommendations, not the core list.

Key user settings (Settings Sync carries these):

```json
"[javascript][typescript][javascriptreact][typescriptreact][json][jsonc][css][scss][html][markdown]": {
  "editor.defaultFormatter": "esbenp.prettier-vscode"
},
"editor.formatOnSave": true,
"prettier.requireConfig": true,
"files.autoSave": "onFocusChange",
"editor.linkedEditing": true,
"files.trimTrailingWhitespace": true,
"files.insertFinalNewline": true,
"editor.renderWhitespace": "trailing",
"[markdown]": { "files.trimTrailingWhitespace": false },
"terminal.integrated.fontFamily": "JetBrainsMono Nerd Font",
"workbench.startupEditor": "terminal"
```

Why: Prettier is set **per language**, not globally, so Python files don't hit a formatter that can't handle them. `requireConfig` stops Prettier reformatting projects that don't use it. `onFocusChange` instead of `afterDelay`, because format-on-save does **not** run on `afterDelay` auto-saves. The Markdown exception exists because two trailing spaces are a line break there. `startupEditor: "terminal"` opens a terminal instead of the Welcome page when a window has nothing else to show. There is no `vscode/settings.json` in the repo: Settings Sync already carries the user settings (checked on the Mac in December 2026: Sync is on, the Settings resource is synced, and the last synced copy has `startupEditor`), and a second copy would drift.

**Cursor later:** uncomment its Brewfile line; it imports VS Code's setup in one click; it uses Open VSX, so some Microsoft extensions aren't available. Change `core.editor` and `EDITOR` to `cursor --wait` in the same commit.

### Finder Quick Action: Open in VS Code

`automator/Open in VS Code.workflow` is an Automator Quick Action: right-click one or more folders in Finder → Quick Actions → **Open in VS Code**. It receives folders in Finder, passes input as arguments, and runs one Run Shell Script action (`/bin/zsh`):

```bash
open -a "Visual Studio Code" "$@"
```

Why a Quick Action: VS Code doesn't appear under Finder's Open With for folders on this Mac, and OpenInTerminal adds an app, permissions and possible flakiness for a one-line script.

**It's copied, not symlinked** (the one exception to "configs are symlinked"). A `.workflow` is a bundle (a folder), Automator may replace a symlink with a real folder when it saves, and it isn't confirmed that Finder picks up a symlinked Quick Action. `bootstrap.sh`'s `copy()` puts it in `~/Library/Services/`: `ok` when the installed copy matches the repo, otherwise it backs the installed one up to `~/.dotfiles-backup/<timestamp>/` and copies the repo's. Never link `~/Library` or `~/Library/Services` themselves.

So an edit made in Automator stays in `~/Library/Services` until you sync it back. Do that in a worktree (never the live checkout), then commit through a PR:

```bash
rsync -a --delete ~/Library/Services/"Open in VS Code.workflow" automator/
git diff --stat automator/
```

**`bootstrap.sh` replaces edits that weren't synced back**: it backs them up first, so they're recoverable from `~/.dotfiles-backup/`, but the installed copy becomes the repo's again. `./bootstrap.sh --dry-run` shows `backup` instead of `ok` for the workflow when that would happen.

On a new Mac, if it doesn't show up in Finder's right-click menu, tick it under Quick Actions → **Customize…**.

### Verify

```bash
git commit --allow-empty      # in a scratch repo: VS Code opens; closing the tab finishes the commit
```

Prettier test with a `.ts` file: blank lines are cleaned in a project with a Prettier config, untouched in one without.

```bash
diff -rq ~/dotfiles/automator/"Open in VS Code.workflow" ~/Library/Services/"Open in VS Code.workflow" && echo same
```

In Finder, right-click a folder → Quick Actions → Open in VS Code: VS Code opens that folder.

---

## Phase 8: Browsers and tools

- **Safari:** Settings → Advanced → "Show features for web developers". Every iOS browser is WebKit.
- **Bruno:** collections are folders of YAML (`opencollection.yml` plus one `.yml` per request), stored inside each project repo. Name requests in kebab-case so files have no spaces. `timeout: 0` means no timeout; set one for real collections.
- **Postman:** free account. It syncs to the cloud; never store real secrets in environment values (use Vault, or `.env` + Bruno).
- **Beekeeper Studio:** SQLite or Postgres (Phase 9).
- **Raycast:** free Cmd+Space from Spotlight first (Keyboard Shortcuts → Spotlight), then set Raycast's hotkey. Bind window-management hotkeys. Clipboard History records everything you copy, including API keys: exclude password managers and keep history short.
- **RustDesk:** on first launch, grant Screen Recording, Accessibility, and Input Monitoring (System Settings → Privacy & Security), or remote sessions show a black screen or ignore input. Ignore its in-app update prompts (turn the check off in Settings if your version has the option); Homebrew updates it (the cask isn't marked self-updating, so plain `brew upgrade` covers it). ID and permanent password live in `~/Library/Preferences/com.carriez.RustDesk`, so reinstalling keeps them; only `brew uninstall --zap` resets them.

---

## Phase 9: Containers

The `docker` command is only a client. Docker Desktop, OrbStack and Colima are separate engines, each in its own VM, with **separate images, containers and volumes**. The CLI picks one via **contexts**. Run one engine at a time (port clashes, RAM).

### 9a. Colima (main engine)

```bash
colima start \
  --vm-type vz \
  --mount-type virtiofs \
  --cpu 4 \
  --memory 4 \
  --ssh-config=false \
  --mount "$HOME:w" \
  --mount "/Volumes/<YourSSD>:w"
```

- Specifying any `--mount` replaces Colima's default home-folder mount, so list `$HOME` too. Without the SSD mount, containers see empty folders for projects on the external drive.
- `--ssh-config=false` stops Colima adding an `Include` to `~/.ssh/config` (which is in this repo) on every start. If your Colima version rejects the flag, set `sshConfig: false` in `~/.colima/default/colima.yaml`.
- Settings are saved; later, plain `colima start` / `colima stop`. Don't start it at login.

Test the SSD mount reads **and** writes:

```bash
T="/Volumes/<YourSSD>/colima-mount-test"; mkdir -p "$T" && echo "from mac" > "$T/in.txt"
docker run --rm -v "$T:/data" alpine sh -c 'cat /data/in.txt && echo "from container" > /data/out.txt'
cat "$T/out.txt"; rm -rf "$T"
```

### 9b. A real database

```yaml
services:
  db:
    image: postgres:18
    environment:
      POSTGRES_USER: dev
      POSTGRES_PASSWORD: dev
      POSTGRES_DB: playground
    ports:
      - "127.0.0.1:5432:5432"
    volumes:
      - pgdata:/var/lib/postgresql
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U dev -d playground"]
      interval: 2s
      timeout: 3s
      retries: 10
volumes:
  pgdata:
```

Pin the major version (new majors can't read old data). Bind ports to `127.0.0.1` so the database isn't on your network. Postgres 18's image mounts at `/var/lib/postgresql` (older guides show `.../data`). Real credentials go in a gitignored `.env`. `docker compose down` keeps data; **`down -v` deletes it**. `psql` uses a pager: add `-P pager=off`.

### 9c. Docker Desktop and OrbStack (learning)

- Turn off **start at login** in both. Docker Desktop: Resources → Memory 4 GB.
- OrbStack: decline its offer to migrate Docker Desktop data.
- **Docker Desktop switches the context to itself on launch and doesn't switch back on quit.** After any Desktop or OrbStack session: quit the app, then `colima start` (or `docker context use colima` if Colima is already running: `colima stop` removes the `colima` context and `colima start` re-creates it).
- Both apps edit shell and SSH files on launch. Because those files are symlinks into this repo, you'll see it in `git status`. How each is handled:

| Edit | By | Where it lives now |
|---|---|---|
| PATH line for `~/.docker/bin` | Docker Desktop | `zsh/zprofile`: Desktop's own marked block kept verbatim at the top (it appends), plus our guarded prepend at the end, outside the markers. On launch Desktop deletes any marked block that isn't exactly its own and re-adds it at the top, so never edit its block or put our line inside it (tested with Desktop 4.94) |
| Completions block (runs `compinit` again) | Docker Desktop | Replaced by one guarded `FPATH` line in `zsh/zshrc` before the single `compinit` |
| `source ~/.orbstack/shell/init.zsh` | OrbStack | `~/.zprofile.local` |
| `Include ~/.orbstack/ssh/config` | OrbStack | `~/.ssh/config.local` |
| `Include ~/.colima/ssh_config` | Colima | Removed; `--ssh-config=false` |

OrbStack also points `/usr/local/bin/docker` at itself. Docker Desktop's CLI being first on PATH means `docker` keeps working if OrbStack is ever uninstalled.

If a tool reports "Cannot connect to the Docker daemon" while `docker ps` works in the terminal, it's ignoring contexts and using `/var/run/docker.sock`. Point that tool at Colima's socket (`docker context ls` shows it).

### Verify

```bash
which -a docker                 # ~/.docker/bin/docker first
docker context show             # colima
docker context ls               # colima, default, desktop-linux, orbstack
git -C ~/dotfiles status --short   # empty, even after launching Desktop/OrbStack and restarting Colima
```

---

## Phase 11: Claude Code

Already installed (Brewfile, Phase 2) and configured (`claude/settings.json`, linked in Phase 4). This phase is first login and checks.

**Why the Homebrew cask:** the native `curl | bash` installer lives outside the Brewfile and edits shell config; the npm package only downloads the same native binary, so Node adds nothing. The `claude-code` cask tracks the **stable** channel (about a week behind latest, skips releases with major regressions). `claude-code@latest` exists; don't use it for real work.

**Updates:** casks don't self-update. `CLAUDE_CODE_PACKAGE_MANAGER_AUTO_UPDATE=1` in `zsh/zprofile` lets Claude Code run `brew upgrade claude-code` itself when a new version ships: one updater (Homebrew), triggered by the app. It's set only for the user who owns Homebrew; another user, such as the agents' (Phase 13), can't run `brew upgrade`. `autoUpdatesChannel: "stable"` in settings keeps the update check matching the cask.

### 11a. First launch and login

```bash
env | grep -i anthropic          # must print nothing: an ANTHROPIC_API_KEY means per-token API billing
mkdir -p ~/scratch/claude-test && cd ~/scratch/claude-test && git init -q
claude
```

- Log in with the **Claude subscription** account, not Console/API.
- The trust prompt is per folder. Never trust `~` (that's your SSH keys) or `~/dotfiles` (shell, Git and SSH config). A worktree of this repo under `~/dotfiles-worktrees/` (12f) is fine: it's a copy, linked into nothing.
- The status bar should show `⏸ manual mode on`. If it offers to make auto mode your default, decline.

### 11b. Permission model

Since v2.1.283, the built-in starting mode is **auto**: a classifier model approves actions, and file edits inside the folder need no approval at all. Auto mode also allows pushing to any branch of the repo, including `main`. This repo's `settings.json` changes one thing:

- **Start in Manual** (`"defaultMode": "default"`; "Manual" is the UI name). Switch per session with Shift+Tab when a task is routine.

Commits and pushes don't ask: Claude makes them for you. Each project's `.claude/settings.json` denies pushes to `main` and force pushes. Rules match commands **as written**: `git -C somewhere push` slips past `Bash(git push * main)`. They're a guardrail; GitHub branch protection is the real backstop.

`settings.json` is symlinked. Claude Code writes **through** the link (tested), so its own edits (e.g. `/config`) show up in `git status` for review. Writes by the agent to a symlinked settings file always prompt. Never link `~/.claude` itself, and never put a secret in `settings.json`: this repo is meant to be publishable.

### Per project

- Commit `.claude/settings.json` with `deny` rules for private data
  (e.g. `Read(./fixtures/private/**)`, `Read(./.env)`). Add them **before**
  the first session: `/init` explores the repo.
- Add `.claude/settings.local.json` to the project's `.gitignore` explicitly.
  It holds personal allow rules, and an untracked one marks every
  `git status --porcelain` check (e.g. eval results' `dirty` flag) as dirty.
- Deny rules cover Claude Code's file tools, not everything a shell command
  or script prints. Run scripts that read private data in your own terminal.
- Keep the allow list empty while learning; "Yes, once" over "don't ask again".

### Verify

```bash
which -a claude                                   # only /opt/homebrew/bin/claude
claude doctor                                     # Package manager: homebrew; Auto-updates: Managed by
                                                  # package manager; channel: stable; No installation issues found
echo $CLAUDE_CODE_PACKAGE_MANAGER_AUTO_UPDATE     # 1 (as Homebrew's owner; unset for the agents' user, Phase 13)
ls -la ~/.claude/settings.json                    # -> ~/dotfiles/claude/settings.json
git -C ~/dotfiles status --short                  # empty
```

In a session (scratch folder): `/status` shows a subscription login method; "Create hello.txt containing hi" **asks**; Shift+Enter inserts a newline in Ghostty; Shift+Tab to auto mode, then "Commit hello.txt" goes ahead without asking. Then `cd ~ && rm -rf ~/scratch/claude-test`.

Proof of auto-update comes later: `brew list --cask --versions claude-code` shows a newer version without you running brew.

**Later, on purpose:** OpenClaw waits until Claude Code is routine in a real project. Two agents at once make it impossible to tell which one did what.

---

## Phase 12: More AI agents (Ollama, Antigravity CLI, Agent Deck, OpenCode)

The multi-AI workflow: Claude Code does the hard coding, free agents take small jobs, and they hand off through each repo's `AGENTS.md` and `docs/status.md` instead of talking to each other. All four tools below are in the Brewfile (Phase 2); this phase is first runs and checks. Codex CLI (the backup agent) waits until a ChatGPT plan is chosen.

### 12a. Memory budget (Mac mini M4, 16 GB)

Apple Silicon shares one pool of memory between the CPU and the GPU. macOS 26 lets the GPU use about 12.7 GB of it, and macOS and open apps want 4 to 5 GB. Colima's VM takes up to the 4 GB it was started with (Phase 9a), and Docker Desktop up to its 4 GB setting. So:

| Docker | Model | Download | Why |
|---|---|---|---|
| Off | `gemma4:12b` | 7.7 GB | Best of seven models tested on a 16 GB M4 mini (Dec 2026); stays fully on the GPU up to 64K context; handles tool calls |
| On | `qwen3.5:4b` | 3.3 GB | Leaves room for Colima's 4 GB, with 32K context |

OpenCode (12e) wants at least 64K context, which only the 12B model with Docker off has room for.

Rules of thumb: one model loaded at a time; stop Docker (`colima stop`) before a long session with the 12B model; most 14B models at agent-sized context, and `gpt-oss:20b`, spill onto the CPU here and crawl. Don't raise the GPU limit with `sysctl iogpu.wired_limit_mb`: raising it enough to matter leaves macOS about 3 GB.

### 12b. Ollama

The formula is the plain server and CLI, with no menu-bar app or login item, so nothing holds memory until you start it. `OLLAMA_CONTEXT_LENGTH=32768` in `zsh/zprofile` replaces Ollama's 4096-token default, which is too short for coding agents. It's read when the server starts.

```bash
ollama serve                 # in its own Ghostty tab; Ctrl+C stops it. Listens on 127.0.0.1:11434 only
ollama pull gemma4:12b       # in another tab; once
ollama pull qwen3.5:4b       # once, for days Docker is running
ollama run gemma4:12b "Write a TypeScript function that reverses a string."
```

A model unloads itself after 5 idle minutes; `ollama stop <model>` frees it at once. Models live in `~/.ollama/models` (about 11 GB for both); `ollama rm <model>` deletes one.

### 12c. Antigravity CLI

```bash
agy                          # first run opens the browser: sign in with your Google account (free plan)
```

- Start it inside a project folder; it reads that repo's `AGENTS.md`. Never start it in `~` or `~/dotfiles` for the same reason as Claude Code's trust prompt (Phase 11a); for this repo, start it in a worktree (12f).
- Keep its default of asking before edits while you learn what it does with a task.
- Global rules for every project can go in `~/.gemini/AGENTS.md` later; nothing is there yet.
- The cask turns off its self-updater: `brew upgrade --cask antigravity-cli`, never `agy update`.

### 12d. Agent Deck

A terminal dashboard of agent sessions (Claude Code, Codex, Antigravity CLI and others), each in its own tmux session, so one screen shows which agent is busy, waiting or done.

Run it once **before** writing its config: if `~/.config/agent-deck/config.toml` already exists on the first run, Agent Deck takes the Mac for an upgrade from before v1.16.34 (it writes `existing` to `~/.local/share/agent-deck/install-kind`) and fills in that era's defaults, which skip Claude Code's permission prompts and trust every folder.

```bash
agent-deck                   # first run: creates its config; q quits
```

Then set `~/.config/agent-deck/config.toml` to this. The two safety switches are spelled out so the file is right whatever Agent Deck decided on its first run:

```toml
[tools.agy]                  # Antigravity CLI; Agent Deck knows Claude Code, Codex and OpenCode by name
command = "agy"

[claude]
dangerous_mode = false       # true starts Claude Code with --dangerously-skip-permissions

[security]
auto_trust_folders = false   # true pre-trusts every folder a session starts in (Phase 11a)
```

```bash
cd ~/<projects>/the-portfolio-site
agent-deck add . -c claude   # a Claude Code session for this repo
agent-deck                   # the dashboard; n makes a session, Enter attaches
```

**It edits Claude Code's settings.** The first time the dashboard runs, it offers to install hooks so it can tell whether a Claude session is busy, waiting or done. Accepting writes them into `~/.claude/settings.json`, which is this repo's `claude/settings.json` (Phase 11b), so they're committed here:

- `agent-deck hook-handler` on eight events (SessionStart, UserPromptSubmit, PreToolUse, Stop, PermissionRequest, Notification, SessionEnd, PreCompact). They run in every Claude Code session, including ones Agent Deck didn't start; PreToolUse and Stop make Claude wait for them. Agent Deck documents them as status detection only.
- The `statusLine` command is wrapped in `agent-deck -p default usage statusline-wrap -- …`, which records each session's model, context and plan usage and then runs the original command unchanged. It keeps a copy of the unwrapped one in `agent-deck-statusline-backup.json`.

`agent-deck hooks status` shows what's installed. To stop using Agent Deck, run `agent-deck hooks uninstall` (it restores the status line), set `hooks_enabled = false` under `[claude]` so it doesn't offer them again, and commit the resulting `claude/settings.json`. If Agent Deck rewrites the file after an upgrade, review the diff in `git status` like any other settings change.

Leave its conductor sessions, notifier daemon and chat integrations off: they run agents unattended, and Agent Deck's own README warns that Claude's plan limits assume ordinary individual use. Its web view (`agent-deck web`) listens on 127.0.0.1 only.

### 12e. OpenCode

An open-source terminal coding agent that runs the Ollama models from 12b, so a small job costs nothing and the code never leaves the Mac. It finds Ollama on `127.0.0.1:11434` by itself: no account, no API key, no provider setup. Don't connect a cloud provider or sign in to one; the point is local models.

**Context.** OpenCode needs at least 64K tokens of context, twice the 32K that `zsh/zprofile` sets. Raise it for the session only, by starting the server with the variable in front, rather than changing `zprofile`: 12a only found room for `qwen3.5:4b` at 32K while Docker runs.

| Docker | OpenCode |
|---|---|
| Off (`colima stop`) | `gemma4:12b` at 64K, fully on the GPU (12a) |
| On | Not for repo work: `qwen3.5:4b` only has room for 32K, below OpenCode's minimum. Use `agy` or Claude Code instead |

```bash
colima stop                                   # if it's running
OLLAMA_CONTEXT_LENGTH=65536 ollama serve      # in its own Ghostty tab, instead of plain `ollama serve`
```

**Settings.** Write `~/.config/opencode/opencode.jsonc` (OpenCode's global config, applied to every project) by hand, like Agent Deck's:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "model": "ollama/gemma4:12b",
  // Homebrew updates OpenCode, not OpenCode itself (default "notify")
  "update": "disable",
  // Its default "build" agent edits and runs commands without asking; ask first while you learn it, like agy (12c)
  "permissions": [
    { "action": "edit", "resource": "*", "effect": "ask" },
    { "action": "shell", "resource": "*", "effect": "ask" }
  ]
}
```

This is the version 2 config (the formula is 2.x): `permissions` is a list of rules and `shell` replaced `bash`. Older guides, including Ollama's own OpenCode page, show the 1.x keys (`permission`, `provider` with `@ai-sdk/openai-compatible`); don't copy those.

**First run** (with the server above running):

```bash
mkdir -p /tmp/oc-test && cd /tmp/oc-test     # a scratch folder, never ~ or ~/dotfiles (Phase 11a)
opencode run --model ollama/gemma4:12b "Reply with the word ready."
ollama ps                                     # CONTEXT 65536, PROCESSOR 100% GPU
```

In a real repo, start `opencode` in the project folder; it reads that repo's `AGENTS.md`. `Tab` switches between its `build` agent and the read-only `plan` agent; `/models` picks another model for that session only. `ollama launch opencode` also starts it with a model picker, but Agent Deck starts `opencode` directly, so the settings file above is what counts.

**In Agent Deck:**

```bash
cd ~/<projects>/the-portfolio-site
agent-deck add . -c opencode   # an OpenCode session for this repo
agent-deck                     # Enter attaches
```

OpenCode runs on the free-agent side of the workflow: issues labelled `agent:free`, branches and PRs only, and Claude Code reviews before you merge.

### 12f. Agents on this repo: a worktree per task

`~/dotfiles` is the live configuration, so no agent works in it: an edit there changes the shell, Git and SSH at once, and a branch switch swaps every linked file. It stays on `main`. Each task gets a worktree instead, the same way the other repos do it, but beside the checkout rather than inside it, so nothing an agent does lands under `~/dotfiles`:

```bash
cd ~/dotfiles
scripts/new-worktree.sh agy/brewfile-why-comments   # fetches; adds ~/dotfiles-worktrees/agy-brewfile-why-comments
cd ~/dotfiles-worktrees/agy-brewfile-why-comments
agy -i                                              # or claude, or opencode; reads AGENTS.md
```

The script only fetches and adds the worktree; it changes no file in `~/dotfiles`. Never run `bootstrap.sh` from a worktree: it links every config to the checkout it runs from, and `cleanup-merged.sh` later deletes the worktree, leaving the links pointing at nothing. `bootstrap.sh` refuses to (it exits before changing anything, `--dry-run` included); run it from `~/dotfiles`. The branch has no upstream, so a bare `git push` can't reach `main`; agents push with `git push -u origin <branch>`.

After you merge the PR, apply it and clean up:

```bash
git -C ~/dotfiles pull --ff-only      # the merge reaches the live config here, and only here
cd ~/dotfiles && scripts/cleanup-merged.sh          # dry run: what it would remove
scripts/cleanup-merged.sh --apply     # removes merged worktrees and their local branches
```

It removes a worktree only when its remote branch is gone and its change is on `main` (squash merges included), and refuses one with uncommitted files.

**What enforces it.** `AGENTS.md` gives every agent the rule. Claude Code also gets a hook, in this repo's `.claude/settings.json`: `.claude/hooks/no-live-edits.sh` refuses any file edit inside the checkout that `~/.zshrc` links to, so a session started in `~/dotfiles` by mistake can't change it, while one in a worktree can. It doesn't check shell commands, and Antigravity CLI and OpenCode have no such hook; for them the rule in `AGENTS.md` is the guard, and `git -C ~/dotfiles status -sb` (`## main...origin/main`, nothing else) is the check.

### Verify

```bash
which -a ollama agy agent-deck tmux opencode   # each only under /opt/homebrew/bin
echo $OLLAMA_CONTEXT_LENGTH            # 32768 (new login shell)
ollama ps                              # while a model answers: PROCESSOR 100% GPU
ollama list                            # gemma4:12b, qwen3.5:4b
agy --version
agent-deck --version
opencode --version                     # 2.x
agent-deck hooks status                # Status: INSTALLED, Config: ~/.claude/settings.json
grep -E 'dangerous_mode|auto_trust_folders' ~/.config/agent-deck/config.toml   # both = false
grep -c '"ask"' ~/.config/opencode/opencode.jsonc   # 2
git -C ~/dotfiles status --short       # empty
git -C ~/dotfiles branch --show-current  # main
```

If `ollama ps` shows a CPU/GPU split, the model doesn't fit: stop Docker or switch to `qwen3.5:4b`.

---

## Phase 13: A separate macOS user for agents

Coding agents run as their own **Standard** macOS user, not as you. Run as you, an agent can reach everything your account can: your keychain logins (`gh`'s token, Git's credentials), whatever its deny rules say, since those cover its own tools and not every program a shell command starts (Phase 11b). A second user has its own keychain and can't read your home. **Never make it an Administrator**: an admin can `sudo` its way back to everything.

What the agents' GitHub account is, which token it holds and with which scopes, belongs to each project: projects document their own. This phase is the Mac's side, the same for every project. Below, `<owner>` is your short name, `<agents-user>` the new user's, and `/Volumes/<drive>` an external drive you keep projects or files on.

### 13a. Close your files first

Every standard user is in the group `staff`, and macOS creates homes as `drwxr-x---` with group `staff`, so a new user can list your home. Close it:

```bash
chmod 700 ~                  # as <owner>
```

**External drives.** With "Ignore ownership on this volume" on, any user can read and write everything on the drive. Turn it off: Finder, select the drive, Get Info (Cmd+I), Sharing & Permissions, untick **Ignore ownership on this volume**.

Files written while it was on carry uid 99 (`_unknown`), which macOS shows as owned by **whoever looks**. From your account they look like yours, so no check from there finds them. Look from the agents' user once it exists (13b), where they look like its own:

```bash
sudo -iu <agents-user>
ls -lna /Volumes/<drive>                              # its uid where yours should be
find /Volumes/<drive> -maxdepth 2 -user "$(id -u)"    # every one of them
exit
```

Fix them from your account: give the folders back to you, then close the private ones.

```bash
sudo chown -R <owner>:staff "/Volumes/<drive>/<folder>"    # each folder that find listed
chmod 700 "/Volumes/<drive>/<private-folder>"
```

The drive's own system items at its root need their macOS owners back, not yours:

| Item | Owner |
|---|---|
| `.fseventsd`, `.DocumentRevisions-V100` | `root:wheel` |
| `.Spotlight-V100` | `root:_mds_stores` |
| `.Trashes`, `.TemporaryItems` | `<owner>:staff` |

Even `sudo chown` on those is refused ("Operation not permitted") unless the terminal has **Full Disk Access**. Grant it for these commands only:

1. Close every shell of the agents' user first: a `sudo -iu` shell inherits the terminal app's access.
2. System Settings, Privacy & Security, Full Disk Access: turn on the terminal app (Ghostty), and relaunch it when asked.
3. Run the `chown`s from the table (`sudo chown root:wheel /Volumes/<drive>/.fseventsd` and so on).
4. Turn Full Disk Access off again, then quit and relaunch the terminal app so the access is really gone.

### 13b. The user, and a terminal into it

System Settings, Users & Groups, Add User: **Standard**, a short name such as `agents`, its own password. Log in to it at the login window **once**, then log out: that creates its login keychain, where Claude Code keeps its sign-in (13c). After that, work in it from your own terminal.

```bash
sudo -iu <agents-user>       # a login shell as that user, in its home; exit returns to yours
```

`sudo` must run that shell in its own pseudo-terminal (`use_pty`). Without one, a program in the agents' shell could push keystrokes into your terminal, where they'd run as you. It's on by default since sudo 1.9.14 (macOS 26 ships 1.9.17); set it explicitly anyway, so a change of default can't turn it off:

```bash
echo 'Defaults use_pty' | sudo tee /etc/sudoers.d/use_pty >/dev/null
sudo chmod 440 /etc/sudoers.d/use_pty
sudo visudo -c               # every file must say "parsed OK"; fix or delete the file if not
```

Then `tty` in your shell and `tty` inside `sudo -iu <agents-user>` must print two different devices.

### 13c. Its shell, tools and identity

Inside `sudo -iu <agents-user>`, this repo goes in the same way as on a new Mac, with less of it:

```bash
git clone https://github.com/<you>/dotfiles.git ~/dotfiles && cd ~/dotfiles
./bootstrap.sh --dry-run && ./bootstrap.sh
mise install
```

- **Skip the Brewfile and `macos.sh`.** Homebrew isn't writable by this user, and the tools it installed already work for every user. `zsh/zprofile` doesn't set Claude Code's auto-update flag here and `zsh/zshrc` loads Homebrew's completions without the "insecure directories" question, both because this user doesn't own Homebrew. (If an earlier setup put `CLAUDE_CODE_PACKAGE_MANAGER_AUTO_UPDATE=0` in its `~/.zprofile.local`, delete that line: it's no longer needed.)
- **Identity** in its own `~/.gitconfig.local` (bootstrap copied the example): the name and noreply email of the account the agents commit as. Delete the `signingkey` line and leave signing commented out: this user has no SSH key, and Git reaches GitHub over HTTPS through `gh` (the credential helpers in `git/gitconfig`).
- **Its GitHub token** in its `~/.zprofile.local`, readable by it alone, typed with `read -s` so it never reaches the screen or the shell history:

```bash
touch ~/.zprofile.local && chmod 600 ~/.zprofile.local
read -rs 'tok?GH_TOKEN: ' && print -r -- "export GH_TOKEN='$tok'" >> ~/.zprofile.local; unset tok; echo
exit                         # then sudo -iu <agents-user> again, so the login shell reads it
```

`GH_TOKEN` is the agents' GitHub account's token (each project says which scopes).

- **Claude Code** signs in with your claude.ai account, so that Remote Control works: `claude/settings.json` starts it in every session, and its sessions show in the Claude app next to yours, with pushes to your phone when one waits on you.

```bash
claude auth login            # log in in the browser; macOS may ask for this user's password to unlock its keychain
claude                       # then /status: the login method is your claude.ai plan's account
```

Never put `CLAUDE_CODE_OAUTH_TOKEN` in this user's environment. It outranks that login, and a `claude setup-token` token can't start Remote Control. (If an earlier setup put it in `~/.zprofile.local`, delete the line, then restart the Mac: Claude Code's background-session daemon keeps the environment it started with, so until then its sessions still use the token and Remote Control is refused there.)

After every restart the keychain is locked again: the first `claude` in this user asks for its password and starts signed out. Quit it and start it again.

**Connectors off, for every user.** With this login, your claude.ai connectors (Gmail, Drive, GitHub and others) load into every agent session, and they act as you. Turn them off in Claude Code's managed settings, which no user's settings can override and which this user can't edit:

```bash
sudo mkdir -p "/Library/Application Support/ClaudeCode"          # as <owner>
echo '{ "disableClaudeAiConnectors": true }' | sudo tee "/Library/Application Support/ClaudeCode/managed-settings.json"
```

That turns them off in your own sessions too. Plugins synced from the claude.ai account (`~/.claude/plugins/synced`) still arrive: check what `/mcp` lists.

**Trusted devices.** On claude.ai, in your account settings, turn on **Require trusted devices** and enroll your phone, so a stolen claude.ai sign-in alone can't drive these sessions.

(Checked against Claude Code's Remote Control, authentication and settings docs, December 2026, and set up on a Mac on 2026-12-29 and 30.)

### 13d. Projects: its own clones

Clone each project into this user's home (`~/code/<project>`) and work there. Never share your checkouts with it: in a checkout it can write to, an agent could plant a Git hook or change a script that you later run as yourself.

A file it needs from your checkout, such as a project's `.env`, goes over with `sudo` from your account. The copy belongs to root until you give it away:

```bash
sudo cp ~/code/<project>/.env ~<agents-user>/code/<project>/.env
sudo chown <agents-user>:staff ~<agents-user>/code/<project>/.env
sudo chmod 600 ~<agents-user>/code/<project>/.env     # a secret: readable by that user only
```

**Agent Deck.** The hooks in `claude/settings.json` (12d) run as this user too, without errors; they write to its own `~/.local/share/agent-deck/`. Its sessions show in its own Agent Deck, not in yours.

### Verify

As `<agents-user>` (`sudo -iu <agents-user>`, a fresh login shell):

```bash
gh api user -q .login                              # the agents' GitHub account
env -u GH_TOKEN gh api user                        # fails: no other login to fall back on
security find-generic-password -s gh:github.com    # "could not be found"
ls ~<owner>                                        # Permission denied
ls "/Volumes/<drive>/<private-folder>"             # Permission denied, for each private folder
find /Volumes/<drive> -maxdepth 2 -user "$(id -u)" # prints nothing
[[ -w /opt/homebrew ]] && echo writable || echo "not writable"    # not writable
echo ${CLAUDE_CODE_PACKAGE_MANAGER_AUTO_UPDATE-unset}             # unset
echo ${CLAUDE_CODE_OAUTH_TOKEN-unset}                             # unset
tty                                                # differs from tty in your own shell
```

In `claude` there, `/status` names your claude.ai account as the login method, `/mcp` lists no `claude.ai` servers, and the session shows in the Claude app on your phone. A new shell opens without asking about insecure directories. In your own account, `echo $CLAUDE_CODE_PACKAGE_MANAGER_AUTO_UPDATE` still prints `1` (Phase 11).

---

## Phase 10: Final check and upkeep

```bash
brew doctor
brew bundle check --no-upgrade --file=~/dotfiles/Brewfile
brew bundle check --no-upgrade --file=~/dotfiles/Brewfile.local
mise doctor | tail -1
claude doctor | grep -i "issues"     # No installation issues found
ollama --version && agy --version && agent-deck --version && opencode --version
ssh -T git@github.com
docker context show
git -C ~/dotfiles status -sb        # ## main...origin/main
```

### Upkeep

- **New brew package:** add it to the right Brewfile by hand (or `brew bundle dump --force` and sort the result), review, commit.
- **Self-updating apps** (VS Code, Postman, Chrome...) update themselves. `brew outdated --greedy` will list them anyway; plain `brew outdated` is the check that matches this policy.
- **Homebrew can't modify some apps** when run from a terminal without macOS's **App Management** permission (`chown: ... Operation not permitted`). Prefer the app's own updater. Granting App Management to the terminal lets *any* command there modify apps; only do it if you truly need it.
- **After launching Docker Desktop or OrbStack:** `git -C ~/dotfiles status` and `docker context use colima`.
- **Committing:** `git add <file>`, `git diff --staged`, `git commit`, `git push`. Starship's `⇡` means unpushed commits.
- **After merging an agent's PR here:** `git -C ~/dotfiles pull --ff-only`, then `scripts/cleanup-merged.sh --apply` (12f).
- **Claude Code** updates itself through Homebrew. Homebrew keeps old versions on disk; `brew cleanup` now and then.
- **After a restart:** no agent session or Remote Control works until the agents' keychain is unlocked: `sudo -iu <agents-user>`, start `claude`, type that user's password when asked, then quit it and start it again (Phase 13c).
- **Ollama, Antigravity CLI, Agent Deck, OpenCode** update with `brew upgrade` (`brew upgrade --cask antigravity-cli` for the cask). Old Ollama models stay on disk until `ollama rm`.
- **After Claude Code changes its settings** (`/config`, a permission prompt answer): `git -C ~/dotfiles status`, then review and commit or `git restore`.

---

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `bootstrap.sh` backs up every config and relinks it, though the last dry run said `ok` | An earlier run from a worktree pointed the links there (older `bootstrap.sh` without the worktree check) | Run it from `~/dotfiles`; it puts the links back. The backups are only symlinks: `ls -l ~/.dotfiles-backup/<timestamp>` shows where they pointed |
| `extra command-line argument "#"`, or words after `#` passed to a command | zsh doesn't allow comments in typed commands by default | `setopt INTERACTIVE_COMMENTS` (in `zshrc`) |
| Ghostty: `invalid value "true  # ..."` | Ghostty doesn't support end-of-line comments | Comments on their own line; `ghostty +validate-config` |
| Command output takes over the screen; `q` to quit | A pager (`less`) | `git --no-pager ...`, `psql -P pager=off` |
| `zsh: no matches found: ~/.zcompdump*` | zsh errors on wildcards that match nothing | Means there's nothing there |
| Screenshot: "Unable to capture desktop image" | Location set with `defaults write` | Set it via Cmd+Shift+5 → Options |
| Duplicate PATH entries | `/etc/paths.d/homebrew` plus `brew shellenv` | `typeset -U path PATH`; leave the system file alone |
| Shell edits appear in `git status` you didn't make | An app edited a symlinked config | Diff it, `git restore`, move the line to a `.local` file |
| Docker commands fail after using Docker Desktop | Context left on `desktop-linux` | `docker context use colima` |
| `docker context use colima`: `context not found ... meta.json` | Colima is stopped; `colima stop` removes its context | `colima start` |
| Containers see empty project folders | Path not mounted into Colima's VM | `--mount "/Volumes/<YourSSD>:w"` (plus `$HOME:w`) |
| `brew upgrade` on an app: `Operation not permitted` | macOS App Management protection | Use the app's own updater |
| Global Node version changed by itself | `node = "lts"` follows new LTS releases | Pin a major: `node = "24"` |
| An app's change landed in an unrelated commit | `git commit -am` stages everything | Stage by name; review `--staged` |
| New shell asks: `zsh compinit: insecure directories and files ... continue [y] or abort compinit [n]?` | The user doesn't own Homebrew, whose completion folders belong to another user | `zsh/zshrc` passes `-u` to `compinit` for that user (Phase 13); if it still asks, `compaudit` lists the folders |
| Shell startup got slower | Usually `compinit` | Profile (below) |
| `brew uninstall`: "already an App at '/opt/homebrew/Caskroom/...'" | A leftover copy in Homebrew's storage folder | Look at both copies first, then `brew uninstall --cask --zap --force <name>` |
| `git diff` shows nothing for a file you know changed | The file is untracked (never committed); `diff` only compares tracked files | `git status --short` shows it as `??`; commit it first |
| Claude Code edits files without asking | Auto mode (built-in default since v2.1.283) | Check the status bar; check `ls -la ~/.claude/settings.json` is still a link |
| Claude Code offers to use an API key | `ANTHROPIC_API_KEY` is set | Unset it; log in with the subscription |

**Profiling shell startup** (temporary edit, undone by Git):

```bash
cd ~/dotfiles
{ echo 'zmodload zsh/zprof'; cat zsh/zshrc; echo 'zprof | head -20'; } > /tmp/zshrc.prof
cat /tmp/zshrc.prof > zsh/zshrc
zsh -i -c exit
git restore zsh/zshrc
```

`zprof` measures shell functions only; the `eval "$(...)"` lines run separate programs, so time those individually with `time (mise activate zsh >/dev/null)` and similar. Per-prompt costs (`mise hook-env`, `starship prompt`) matter more than startup, since you pay them after every command.

## Rollback

- **Shell config:** `rm ~/.zshrc && cp ~/.dotfiles-backup/<timestamp>/.zshrc ~/.zshrc`. Always `rm` the symlink first: copying onto a symlink writes *through* it into the repo.
- **macOS defaults:** `defaults delete <domain> <key>` for one setting; `defaults import <domain> ~/setup-backup/defaults/<domain>.plist` for a whole domain.
- **Any repo file:** `git restore <file>` (uncommitted) or `git revert <commit>` (committed).
