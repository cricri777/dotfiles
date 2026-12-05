#!/usr/bin/env bash
# Symlink the configs in this repo into $HOME (mostly ~/.config), backing up any existing files.
set -euo pipefail

command -v jq >/dev/null || { echo "error: jq is required to merge settings.json" >&2; exit 1; }

repo="$(cd "$(dirname "$0")" && pwd)"
backup="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

link() {
  local src="$repo/$1" dest="$HOME/$2"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok      $dest"
    return
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mkdir -p "$backup/$(dirname "$2")"
    mv "$dest" "$backup/$2"
    echo "backup  $dest -> $backup/$2"
  fi
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  echo "link    $dest -> $src"
}

link nvim .config/nvim
link lazygit .config/lazygit
# lazygit reads ~/Library/Application Support on macOS.
[ "$(uname -s)" = Darwin ] && link lazygit "Library/Application Support/lazygit"
# Herdr keeps runtime files (sockets, logs, sessions) in its config dir, so link only the config file.
link herdr/config.toml .config/herdr/config.toml
link herdr/launch.sh .local/bin/launch
link shell/aliases.sh .config/shell/aliases.sh
link git/config .config/git/shared.gitconfig
link claude/keybindings.json .claude/keybindings.json
link claude/AGENTS.md .claude/AGENTS.md
link claude/CLAUDE.md .claude/CLAUDE.md
link claude/hooks/cricri-guard.sh .claude/hooks/cricri-guard.sh
link antigravity/hooks.json .gemini/config/hooks.json
link antigravity/hooks/cricri-guard.sh .gemini/config/hooks/cricri-guard.sh
for skill in "$repo"/skills/*/; do
  name="$(basename "$skill")"
  link "skills/$name" ".claude/skills/$name"
  link "skills/$name" ".gemini/config/skills/$name"
done

# On Omarchy, Neovim follows the system theme through this untracked link, like Omarchy's own config.
omarchy_theme="$HOME/.local/state/omarchy/current/theme/neovim.lua"
theme_link="$repo/nvim/lua/plugins/theme.lua"
if [ "$(readlink "$theme_link")" = "$omarchy_theme" ]; then
  echo "ok      $theme_link"
elif [ -f "$omarchy_theme" ]; then
  ln -sfn "$omarchy_theme" "$theme_link"
  echo "link    $theme_link -> $omarchy_theme"
fi

# Source the shared aliases once from ~/.bashrc, and from ~/.zshrc when zsh is used (macOS default).
# shellcheck disable=SC2016 # the line is written literally into the rc file, so $HOME must not expand here
source_line='[ -f "$HOME/.config/shell/aliases.sh" ] && . "$HOME/.config/shell/aliases.sh"'
for rc in .bashrc .zshrc; do
  if [ "$rc" = .zshrc ] && [ ! -f "$HOME/$rc" ] && [ "${SHELL##*/}" != zsh ]; then
    continue
  fi
  if ! grep -qF "$source_line" "$HOME/$rc" 2>/dev/null; then
    printf '\n# dotfiles aliases\n%s\n' "$source_line" >> "$HOME/$rc"
    echo "add     $source_line -> $HOME/$rc"
  else
    echo "ok      $HOME/$rc already sources aliases"
  fi
done

# Include the shared git settings from the global config, which keeps the identity and signing key of this machine.
# shellcheck disable=SC2088 # git expands the tilde itself
git_include='~/.config/git/shared.gitconfig'
if git config --global --get-all include.path | grep -qxF "$git_include"; then
  echo "ok      global git config includes $git_include"
else
  git config --global --add include.path "$git_include"
  echo "add     include.path=$git_include -> global git config"
fi

if command -v herdr >/dev/null; then
  installed="$(herdr plugin list 2>/dev/null || true)"
  while read -r plugin || [ -n "$plugin" ]; do
    case "$plugin" in '' | '#'*) continue ;; esac
    if grep -qF "github:$plugin@" <<<"$installed"; then
      echo "ok      herdr plugin $plugin"
    elif herdr plugin install -y "$plugin" </dev/null; then
      echo "install herdr plugin $plugin"
    else
      echo "warning: could not install herdr plugin $plugin" >&2
    fi
  done <"$repo/herdr/plugins.txt"
fi

# settings.json also holds machine-specific entries, so merge only the shared keys into it.
settings="$HOME/.claude/settings.json"
mkdir -p "$(dirname "$settings")"
[ -f "$settings" ] || echo '{}' > "$settings"
if ! jq -s '.[0] * .[1]' "$settings" "$repo/claude/settings.shared.json" > "$settings.tmp"; then
  rm -f "$settings.tmp"
  echo "error: could not merge $settings (invalid JSON?)" >&2
  exit 1
fi
if cmp -s "$settings.tmp" "$settings"; then
  rm "$settings.tmp"
  echo "ok      $settings"
else
  mkdir -p "$backup/.claude"
  cp -L "$settings" "$backup/.claude/settings.json"
  # Write through the path so a symlinked settings.json stays a symlink.
  cat "$settings.tmp" > "$settings" && rm "$settings.tmp"
  echo "merged  $settings <- claude/settings.shared.json (backup in $backup/.claude)"
fi
