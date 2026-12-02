# Herdr

Herdr config lives in [`herdr/config.toml`](../herdr/config.toml). The plugins to install are listed in [`herdr/plugins.txt`](../herdr/plugins.txt).

## Plugin: last tab and last workspace

`herdr/plugins.txt` installs [m4salah/herdr-plugin-last](https://github.com/m4salah/herdr-plugin-last), a tmux-style `last-window` and `switch-client -l` for Herdr. It provides two actions:

| Action | What it does |
| --- | --- |
| `m4salah.last.last-tab` | Jumps to the most recently focused tab in the current workspace |
| `m4salah.last.last-workspace` | Jumps to the most recently focused workspace |

Both toggle: press the key twice to go back to where you started.

### Requirements

- Herdr 0.7.5 or newer.
- A Rust toolchain (`cargo`). `herdr plugin install` compiles the plugin from source. The build output is hidden, so the install can look stuck for a few seconds to a minute. Wait for it to finish.

### Install

The loop in [install.md](install.md#run-the-install-script) already installs it. To install only this plugin:

```bash
herdr plugin install m4salah/herdr-plugin-last
```

The plugin is pinned to a commit when installed. To pull a newer version, run `herdr plugin update m4salah.last`.

### Keybindings

`herdr/config.toml` binds last-tab to `prefix+tab`:

```toml
[[keys.command]]
key = "prefix+tab"
type = "plugin_action"
command = "m4salah.last.last-tab"
description = "toggle to last focused tab"
```

- `prefix+t` is bound to `last_pane` in this config (`last_pane = "prefix+t"`), not to last-tab. `prefix+;` is no longer used.
- `last-workspace` is not bound. To bind it, add a block like the one above with `command = "m4salah.last.last-workspace"`. Pick a key that is not already used in `herdr/config.toml`. Herdr does not report key collisions.

After editing the config, reload it:

```bash
herdr server reload-config
```

## Open and reach Herdr

| Task | Command or key |
| --- | --- |
| Start Herdr, or attach to the running session | `herdr` |
| Detach and leave everything running | `prefix+d` |
| Check the background server | `herdr status server` |
| Attach to a named session | `herdr --session <name>` |
| Attach to a remote machine | `herdr --remote <machine>` |
| Next or previous workspace | `alt+down`, `alt+up` |
| Next or previous tab | `alt+right`, `alt+left` |
| Move between panes | `ctrl+alt+<arrow>` |
| Zoom the focused pane | `prefix+z` |

The prefix is `ctrl+b`. Sessions keep running after you detach or close the terminal, and the sidebar shows which agent is working, blocked or done.

## Launch Claude prompts in a workspace

`install.sh` links [`herdr/launch.sh`](../herdr/launch.sh) to `~/.local/bin/launch`, so `~/.local/bin` must be on your `PATH`. Each `-p` opens one pane in a single new workspace and runs `claude` with that prompt, so a prompt that starts with a skill name runs the skill.

```bash
launch -n prospection \
  -p "/my-skill process company A" \
  -p "/other-skill process company B" \
  -p "a prompt without a skill"
```

To run the same skill on many items, put one prompt per line in a file and pass it with `-f`. Empty lines are skipped, and `-f` can be mixed with `-p`.

```bash
cat > prompts.txt <<'EOF'
/my-skill process company A
/my-skill process company B
/my-skill process company C
EOF

launch -n prospection -f prompts.txt
```

`launch` also reads prompts from stdin, one per line, when stdin is a pipe. This runs the same skill on each line of a file:

```bash
sed 's|^|/my-skill process |' companies.txt | launch -n prospection
```

| Option | Meaning |
| --- | --- |
| `-p <prompt>` | Prompt for one pane, repeatable |
| `-f <file>` | Read one prompt per line, `-f -` reads stdin |
| `-n <name>` | Workspace label, `launch-<time>` by default |
| `-d <dir>` | Working directory, the current one by default |

- **Running server.** The script creates the workspace in it. Run `herdr` in any terminal to see it.
- **No server.** The script starts `herdr server` in the background, logs to `~/.local/state/herdr/server.log`, then attaches with `herdr` when run from a terminal.
- **Many prompts.** Panes alternate between right and down splits, which stays readable up to about 6 panes. Run `launch` once per group for more.
- **Slow shell.** Set `LAUNCH_PANE_DELAY` (seconds, default 1) when a command is typed before the shell of a new pane is ready.
- **Prompt files.** Each prompt is saved under `~/.local/state/herdr-launch/<timestamp>/`.

## Troubleshooting

- **The key does nothing.** The plugin records focus changes, so it has no history until you have switched tabs or workspaces at least once since installing. Switch once, then try again.
- **Install failed.** Read the build log with `herdr plugin log list`.
- **Key triggers something else.** Check `herdr/config.toml` for a duplicate key. Herdr does not warn about duplicates.
