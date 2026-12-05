# dotfiles

Personal configs for nvim, lazygit, herdr and Claude Code (rules), plus the `/cricri` and `/cricri-ui-prototype` skills for Claude Code and Antigravity, shared across laptops.

## Supported platforms

| Platform | Status |
| --- | --- |
| Linux (Omarchy / Arch) | Supported |
| Windows (WSL) | Supported, clone under `~/` |
| macOS (bash or zsh) | Should work, not tested yet |
| Native Windows (PowerShell) | Not supported |

Omarchy-only parts (theme sync, Omarchy shell helpers) are skipped on the other platforms.

## Quick start

```bash
git clone https://github.com/cricri777/dotfiles.git ~/git/perso/dotfiles
~/git/perso/dotfiles/install.sh
```

The script symlinks each config into `~/.config`. See the full guide in [docs/install.md](docs/install.md).

## Documentation

- [Install, verify and restore](docs/install.md)
- [Herdr: plugins and keybindings](docs/herdr.md)
- [UI prototypes for clients](docs/ui-prototype.md)
- [Contributing](CONTRIBUTING.md)

## License

[MIT](LICENSE)
