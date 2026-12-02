#!/usr/bin/env bash
# Open one herdr workspace with a pane running claude for each prompt.
set -euo pipefail

usage() {
  echo 'usage: launch [-n name] [-d dir] [-f file] -p prompt [-p prompt ...]' >&2
  exit 2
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
        while IFS= read -r line; do [ -n "$line" ] && prompts+=("$line"); done < "$2"
        shift 2 ;;
    *) usage ;;
  esac
done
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
  setsid nohup herdr server >"$state/herdr/server.log" 2>&1 &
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
  if [ -t 1 ]; then exec herdr; fi
  echo "started a herdr server, run herdr to attach"
fi
