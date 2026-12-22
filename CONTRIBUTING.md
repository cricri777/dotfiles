# Contributing

## Workflow

1. Create a branch from `main`: `git checkout -b <short-description>`.
2. Make your change in this repo, not in `~/.config`. The symlinks make the edits show up there.
3. Run `scripts/verify.sh`. It checks shell syntax, JSON validity, shellcheck and the frontmatter of each skill. CI runs it on every push.
4. Commit with a short message that says what changed and why.
5. Push the branch and open a pull request into `main`.

## Guidelines

- Keep only portable config. Do not commit runtime or machine-specific files such as logs, sockets, sessions, plugin checkouts or build output.
- Never commit secrets (tokens, passwords, API keys). Use environment variables or a local file that is git-ignored instead.
- Commit `nvim/lazy-lock.json` after plugin updates so every laptop gets the same versions.
- Keep any platform-specific setting out of the shared config, or guard it in the config itself.
- To add a tool, create a folder for it at the root and add a line to `install.sh`.
- Rerun `install.sh` after you add, move or rename a linked path, because the old symlinks break.
- `install.sh --all` links `skills/`, which Claude Code and Antigravity both load, so a skill names the action, such as "ask the user", and never the tool of one agent.
- To try a skill in `agy`, link it in `~/.gemini/config/skills`, because `agy` skips a symlinked skill folder in a workspace `.agents/skills`.
- Follow `.editorconfig` (LF line endings, 2-space indentation, final newline).
- Update the matching page in `docs/` when you change behaviour or keybindings.

## License

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).
