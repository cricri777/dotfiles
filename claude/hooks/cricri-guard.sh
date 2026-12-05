#!/usr/bin/env bash
set -uo pipefail

export PATH="$HOME/.cargo/bin:$PATH"

deny() {
  echo "cricri-guard: $1" >&2
  exit 2
}

input="$(cat)"
command="$(jq -r '.tool_input.command // empty' <<<"$input")"
cwd="$(jq -r '.cwd // empty' <<<"$input")"

line_continuation=$'\\\n'
command="${command//"$line_continuation"/ }"

option_value="(\"[^\"]*\"|'[^']*'|[^[:space:]]+)"
git_option="((-[Cc]|--git-dir|--work-tree|--namespace|--config-env)[[:space:]]+$option_value|-[^[:space:]]+)"
mentions_push="(^|[^[:alnum:]_.-])git([[:space:]]+$git_option)*[[:space:]]+push([^[:alnum:]_-]|\$)"
standalone_push='^[[:blank:]]*git([[:blank:]]+-C[[:blank:]]+(/[[:alnum:]_./@+-]+))?[[:blank:]]+push(([[:blank:]]+[[:alnum:]_./:@=^~+-]+)*)[[:blank:]]*$'

if ! [[ "$command" =~ $mentions_push ]]; then
  exit 0
fi

if ! [[ "$command" =~ $standalone_push ]]; then
  deny "run 'git push ...' or 'git -C <absolute path> push ...' as its own command, with no cd, pipe, redirect, quote or variable. If the command only mentions a push as text, put that text in a file."
fi

repo_dir="${BASH_REMATCH[2]:-$cwd}"
read -ra push_args <<<"${BASH_REMATCH[3]}"

# The guard is run by macOS's bash 3.2, where an empty array is unbound under set -u.
for arg in ${push_args[@]+"${push_args[@]}"}; do
  case "$arg" in
    --for* | -f | -[!-]*f* | +*) deny "force push is blocked." ;;
    --de* | -d | -[!-]*d* | :*) deny "deleting a remote ref is blocked." ;;
    --m* | --pru*) deny "--mirror and --prune are blocked." ;;
  esac
done

if [ -z "$repo_dir" ] || ! root="$(git -C "$repo_dir" rev-parse --show-toplevel 2>/dev/null)"; then
  deny "cannot find the repo to verify, use 'git -C <absolute path> push ...'."
fi

if [ -f "$root/scripts/verify.sh" ]; then
  if ! output="$(cd "$root" && bash scripts/verify.sh 2>&1)"; then
    tail -n 40 <<<"$output" >&2
    deny "scripts/verify.sh failed, push blocked."
  fi
fi

exit 0
