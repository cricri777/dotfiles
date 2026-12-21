#!/usr/bin/env bash
# Symlink the configs in this repo into $HOME (mostly ~/.config), keeping any existing files.
# Pass --no-skills to leave out the cricri skills.
set -euo pipefail

command -v jq >/dev/null || { echo "error: jq is required to merge settings.json" >&2; exit 1; }

install_skills=1
for arg in "$@"; do
  case "$arg" in
    --no-skills) install_skills=0 ;;
    *) echo "usage: $0 [--no-skills]" >&2; exit 1 ;;
  esac
done

repo="$(cd "$(dirname "$0")" && pwd)"
backup="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

link() {
  local src="$repo/$1" dest="$HOME/$2"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok      $dest"
    return
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    echo "skip    $dest (already exists)"
    return
  fi
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  echo "link    $dest -> $src"
}

link nvim .config/nvim
link lazygit .config/lazygit
link yazi .config/yazi
# Herdr keeps runtime files (sockets, logs, sessions) in its config dir, so link only the config file.
link herdr/config.toml .config/herdr/config.toml
link herdr/launch.sh .local/bin/launch
link shell/aliases.sh .config/shell/aliases.sh
link claude/keybindings.json .claude/keybindings.json
link claude/AGENTS.md .claude/AGENTS.md
link claude/CLAUDE.md .claude/CLAUDE.md
link skills/cricri/playbook/06-unslop.md .claude/unslop.md

# An existing CLAUDE.md is kept, so append the imports to it.
memory="$HOME/.claude/CLAUDE.md"
if [ "$(readlink "$memory")" != "$repo/claude/CLAUDE.md" ]; then
  for rules in claude/AGENTS.md skills/cricri/playbook/06-unslop.md; do
    if ! grep -qxF "@$repo/$rules" "$memory"; then
      printf '\n@%s\n' "$repo/$rules" >> "$memory"
      echo "add     @$repo/$rules -> $memory"
    fi
  done
fi
if [ "$install_skills" = 1 ]; then
  for skill in "$repo"/skills/*/; do
    name="$(basename "$skill")"
    link "skills/$name" ".claude/skills/$name"
    link "skills/$name" ".gemini/config/skills/$name"
  done
fi

# Source the shared aliases from ~/.bashrc once. Re-running does not add the line twice.
# shellcheck disable=SC2016 # the line is written literally into ~/.bashrc, so $HOME must not expand here
source_line='[ -f "$HOME/.config/shell/aliases.sh" ] && . "$HOME/.config/shell/aliases.sh"'
if ! grep -qF "$source_line" "$HOME/.bashrc" 2>/dev/null; then
  printf '\n# dotfiles aliases\n%s\n' "$source_line" >> "$HOME/.bashrc"
  echo "add     $source_line -> $HOME/.bashrc"
else
  echo "ok      $HOME/.bashrc already sources aliases"
fi

# Hyprland runs only on Omarchy here, so add the shared rules just where its config exists.
hypr="$HOME/.config/hypr/hyprland.lua"
if [ -f "$hypr" ]; then
  link hypr/dotfiles.lua .config/hypr/dotfiles.lua
  if ! grep -qxF 'require("hypr.dotfiles")' "$hypr"; then
    printf '\nrequire("hypr.dotfiles")\n' >> "$hypr"
    echo "add     require(\"hypr.dotfiles\") -> $hypr"
  else
    echo "ok      $hypr already loads the shared rules"
  fi
fi

# settings.json also holds machine-specific entries, so only add the shared keys it lacks.
settings="$HOME/.claude/settings.json"
mkdir -p "$(dirname "$settings")"
[ -f "$settings" ] || echo '{}' > "$settings"
if ! jq -s '.[1] * .[0]' "$settings" "$repo/claude/settings.shared.json" > "$settings.tmp"; then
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
