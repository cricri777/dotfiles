#!/usr/bin/env bash
# Open one herdr workspace with a pane running claude for each prompt.
set -euo pipefail

usage() {
  echo 'usage: launch [-n name] [-d dir] [-f file] [-p prompt ...] (prompts also read from a piped stdin)' >&2
  exit 2
}

# Add one prompt per non-empty line of stdin.
read_prompts() {
  while IFS= read -r line || [ -n "$line" ]; do
    [ -n "$line" ] && prompts+=("$line")
  done
  return 0
}

name="launch-$(date +%H%M%S)"
cwd="$PWD"
prompts=()

while [ $# -gt 0 ]; do
  case "$1" in
    -p) [ $# -ge 2 ] || usage; prompts+=("$2"); shift 2 ;;
    -n) [ $# -ge 2 ] || usage; name="$2"; shift 2 ;;
    -d) [ $# -ge 2 ] || usage; cwd="$2"; shift 2 ;;
    -f) [ $# -ge 2 ] || usage
        if [ "$2" = - ]; then read_prompts; else read_prompts < "$2"; fi
        shift 2 ;;
    *) usage ;;
  esac
done
[ -t 0 ] || read_prompts
[ ${#prompts[@]} -gt 0 ] || usage

for cmd in herdr jq; do
  command -v "$cmd" >/dev/null || { echo "error: $cmd is required" >&2; exit 1; }
done

state="${XDG_STATE_HOME:-$HOME/.local/state}"
mkdir -p "$state/herdr"

create() { herdr workspace create --cwd "$cwd" --label "$name"; }

# Use the running herdr server when there is one, otherwise start a headless one.
started=0
if ! created=$(create 2>/dev/null); then
  # macOS has no setsid.
  detach=(nohup)
  command -v setsid >/dev/null && detach=(setsid nohup)
  "${detach[@]}" herdr server >"$state/herdr/server.log" 2>&1 &
  started=1
  for _ in $(seq 20); do
    sleep 0.5
    created=$(create 2>/dev/null) && break
  done
fi
[ -n "${created:-}" ] || { echo "error: herdr server did not start, see $state/herdr/server.log" >&2; exit 1; }

pane=$(printf '%s\n' "$created" | jq -r '.result.root_pane.pane_id')
dir="$state/herdr-launch/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$dir"
directions=(right down)

for i in "${!prompts[@]}"; do
  if [ "$i" -gt 0 ]; then
    split=$(herdr pane split "$pane" --direction "${directions[$(((i - 1) % 2))]}" --no-focus)
    pane=$(printf '%s\n' "$split" | jq -r '.result.pane.pane_id')
    sleep "${LAUNCH_PANE_DELAY:-1}"
  fi
  # The prompt goes through a file so quotes in it cannot break the pane command.
  printf '%s\n' "${prompts[$i]}" >"$dir/prompt-$i.md"
  herdr pane run "$pane" "claude \"\$(cat '$dir/prompt-$i.md')\""
done

echo "workspace '$name': ${#prompts[@]} panes"
if [ "$started" -eq 1 ]; then
  # Stdin may have been a pipe, so attach through the terminal itself.
  if [ -t 1 ] && { : </dev/tty; } 2>/dev/null; then exec herdr </dev/tty; fi
  echo "started a herdr server, run herdr to attach"
fi
