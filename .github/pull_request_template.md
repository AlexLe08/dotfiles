<!--
The title starts with the area, as AGENTS.md says: `SETUP:`, `Brewfile:`,
`mise:`, `zsh:`, `AGENTS:` and so on.
-->

## Why

<!-- The problem or friction, and when it was hit. Link the issue if there is one. -->

## What

<!-- One bullet per file: what changed in it and why. -->

-

## Checked

<!--
When, and on what (for example "2026-12-30, macOS 26, zsh 5.9"). What was
run, and which settings or install commands were checked against the
tool's current docs.
-->

-

## After merging

<!-- What to run in each user, or "Nothing". -->

```bash
git -C ~/dotfiles pull --ff-only
cd ~/dotfiles && scripts/cleanup-merged.sh && scripts/cleanup-merged.sh --apply
```

As the agents' user (`sudo -iu <agents-user>`): `git -C ~/dotfiles pull --ff-only`

## Checklist

- [ ] Nothing personal or secret (names, emails, hostnames, keys, personal apps): those go in the `.local` files
- [ ] New `Brewfile` lines each have a comment saying why
- [ ] `bash -n` on changed scripts and `zsh -n` on changed zsh files pass
- [ ] `SETUP.md` (and its Verify blocks) and `README.md` updated if setup or behaviour changed
- [ ] `docs/status.md` current

## Not verified

<!-- Anything you couldn't check (for example not yet tried as the agents' user), or "Nothing". -->
