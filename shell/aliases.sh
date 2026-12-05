# Shell aliases shared across machines, for bash and zsh. Sourced from the shell rc file by install.sh.
# shellcheck shell=bash
unalias n 2>/dev/null || true
# Same as Omarchy's n, so it also works on WSL and macOS: no argument opens the current directory.
n() { if [ "$#" -eq 0 ]; then command nvim .; else command nvim "$@"; fi; }
alias lg='lazygit'
alias d='dotenvx' # Replaces Omarchy's d=docker.
cricri-auto() {
  claude --dangerously-skip-permissions "/cricri --auto $*"
}
