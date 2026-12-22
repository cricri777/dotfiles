# dotfiles

Personal configs for nvim, lazygit, yazi, herdr, Hyprland and Claude Code (rules, including unslop for all prose in US English and Quebec French), plus an optional `/cricri` skill for Claude Code and Antigravity, shared across laptops.

## Supported platforms

| Platform | Status |
| --- | --- |
| Linux (Omarchy / Arch) | Supported |
| Windows (WSL) | Supported, clone under `~/` |
| Native Windows (PowerShell) | Not supported |

## Quick start

```bash
git clone https://github.com/cricri777/dotfiles.git ~/git/perso/dotfiles
~/git/perso/dotfiles/install.sh
```

The script symlinks each config into `~/.config`. See the full guide in [docs/install.md](docs/install.md).

The cricri skills are left out by default, so run `install.sh --all` to install everything.

Existing configs are kept: move one away and rerun the script to replace it with the repo version.

## Documentation

- [Install, verify and restore](docs/install.md)
- [Herdr: plugins and keybindings](docs/herdr.md)
- [cb-lab backup to Backblaze B2](docs/cb-lab-backup.md)
- [Contributing](CONTRIBUTING.md)

## License

[MIT](LICENSE)
