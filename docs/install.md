# Install

## Packages

Install the tools first:

```bash
# Arch / Omarchy
sudo pacman -S neovim lazygit git jq

# Debian / Ubuntu / WSL (lazygit may be outdated in apt; see https://github.com/jesseduffield/lazygit#installation)
sudo apt install neovim git jq

# macOS
brew install neovim lazygit git jq
```

- Herdr: see https://herdr.dev.
- Nerd Font: install one (for example JetBrainsMono Nerd Font) and select it in your terminal.

## Run the install script

```bash
git clone https://github.com/cricri777/dotfiles.git ~/git/perso/dotfiles
~/git/perso/dotfiles/install.sh
```

The script symlinks each config into `~/.config` (Claude Code keybindings go to `~/.claude`, and the shared permission mode, voice and hooks settings are merged into `~/.claude/settings.json`). Existing files are moved to `~/.config-backup-<timestamp>` first, so re-running it is safe.

It also:

- adds one line to `~/.bashrc`, and to `~/.zshrc` when zsh is used, that sources the shared aliases (`n` = nvim, or `nvim .` with no argument; `lg` = lazygit; `d` = [dotenvx](https://dotenvx.com), installed separately);
- adds `include.path = ~/.config/git/shared.gitconfig` to the global git config, which keeps the machine's identity and signing key;
- on Omarchy, links `nvim/lua/plugins/theme.lua` (git-ignored) to the current Omarchy theme so Neovim follows it;
- installs the herdr plugins listed in [`herdr/plugins.txt`](../herdr/plugins.txt) when herdr is installed (plugins may need `cargo` to build).

Running the script again changes nothing that is already in place. For the Herdr plugin and its keybindings, see [herdr.md](herdr.md).

## Verify

```bash
ls -l ~/.config/nvim ~/.config/lazygit ~/.config/herdr/config.toml   # should point into this repo
nvim --headless "+Lazy! sync" +qa                                    # installs plugins from lazy-lock.json
lazygit --print-config-dir                                           # ~/.config/lazygit (macOS: ~/Library/Application Support/lazygit)
git config --show-origin init.defaultBranch                          # should come from shared.gitconfig
herdr plugin list
```

## Restore

Backups from `install.sh` are kept in `~/.config-backup-<timestamp>`. To restore one, remove the symlink and move the backup back:

```bash
rm ~/.config/nvim && mv ~/.config-backup-<timestamp>/.config/nvim ~/.config/nvim
```

## Commit signing

`main` requires signed commits, so every machine that pushes needs its own signing key registered on GitHub. Run this once per machine:

```bash
ssh-keygen -t ed25519 -C "git-signing $(hostname)" -f ~/.ssh/git_signing_ed25519
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/git_signing_ed25519.pub
git config --global commit.gpgsign true
git config --global tag.gpgsign true
```

Then add the public key at https://github.com/settings/ssh/new with the key type "Signing Key", or run `gh auth refresh -s admin:ssh_signing_key` followed by `gh ssh-key add ~/.ssh/git_signing_ed25519.pub --type signing --title "$(hostname)"`.

Check with `git commit --allow-empty -m test && git log --show-signature -1`, then drop the test commit. Revoke a lost machine by deleting its key in the same settings page.

## Server access to a repo

A server such as cb-lab that sends commits to GitHub needs its own deploy key per repo, because a deploy key works for one repo only. The signing key above is shared by every repo on that machine. Replace `<repo>` below.

```bash
ssh-keygen -t ed25519 -N "" -C "$(hostname) deploy <repo>" -f ~/.ssh/github_<repo>_ed25519
printf '\nHost github-<repo>\n  HostName github.com\n  User git\n  IdentityFile ~/.ssh/github_<repo>_ed25519\n  IdentitiesOnly yes\n' >> ~/.ssh/config
gh api meta --jq '.ssh_keys[]' | sed 's/^/github.com /' >> ~/.ssh/known_hosts
git remote set-url origin git@github-<repo>:cricri777/<repo>.git
```

Then add `~/.ssh/github_<repo>_ed25519.pub` at https://github.com/cricri777/<repo>/settings/keys/new with "Allow write access" ticked. Test with `ssh -T github-<repo>`. Run `gh api meta` on a machine with `gh`, since cb-lab has none.

## Branch rule on every repo

Each public repo of mine has the ruleset `protect-main` on its default branch: no deletion, no force update, signed commits only. Merged branches are deleted automatically. To set up both on a new repo, run `scripts/protect-repo.sh <repo>`, which is safe to rerun. Private repos need GitHub Pro for rulesets, and forks are left alone.

## Layout

| Path | Linked to |
| --- | --- |
| `nvim/` | `~/.config/nvim` |
| `lazygit/` | `~/.config/lazygit` (also `~/Library/Application Support/lazygit` on macOS); `<c-g>` in the branches panel deletes local branches whose remote is gone |
| `git/config` | `~/.config/git/shared.gitconfig`, included from the global git config |
| `herdr/config.toml` | `~/.config/herdr/config.toml` |
| `herdr/plugins.txt` | Herdr plugins to install (not linked) |
| `herdr/launch.sh` | `~/.local/bin/launch`, opens a Herdr workspace with a Claude pane per prompt, see [herdr.md](herdr.md#launch-claude-prompts-in-a-workspace) |
| `shell/aliases.sh` | `~/.config/shell/aliases.sh`, sourced once from `~/.bashrc` and `~/.zshrc` |
| `claude/keybindings.json` | `~/.claude/keybindings.json` |
| `claude/AGENTS.md`, `claude/CLAUDE.md` | `~/.claude/AGENTS.md`, `~/.claude/CLAUDE.md` |
| `claude/hooks/cricri-guard.sh` | `~/.claude/hooks/cricri-guard.sh`, blocks force pushes, remote ref deletions, pushes combined with other commands, and pushes that fail the pushed repo's `scripts/verify.sh` |
| `skills/<name>/` | `~/.claude/skills/<name>` and `~/.gemini/config/skills/<name>`, for example `/cricri [--auto] <task>` and `/cricri-ui-prototype`, see [ui-prototype.md](ui-prototype.md) |
| `claude/settings.shared.json` | Merged into `~/.claude/settings.json` with `jq` |
| `antigravity/hooks.json` | `~/.gemini/config/hooks.json` |
| `antigravity/hooks/cricri-guard.sh` | `~/.gemini/config/hooks/cricri-guard.sh`, runs the same guard for Antigravity (`agy`) |
