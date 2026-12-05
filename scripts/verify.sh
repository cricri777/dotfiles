#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

files() {
  git ls-files --cached --others --exclude-standard -- "$1"
}

while IFS= read -r script; do
  bash -n "$script"
done < <(files '*.sh')

while IFS= read -r json; do
  jq empty "$json"
done < <(files '*.json')

for skill in skills/*/; do
  name="$(basename "$skill")"
  if ! frontmatter="$(awk 'NR == 1 { if ($0 != "---") exit; next } $0 == "---" { closed = 1; exit } { print } END { exit !closed }' "${skill}SKILL.md")" ||
    ! grep -qxF "name: $name" <<<"$frontmatter" || ! grep -q '^description: [[:alnum:]]' <<<"$frontmatter"; then
    echo "error: ${skill}SKILL.md needs a frontmatter with 'name: $name' and a description" >&2
    exit 1
  fi
done

if command -v shellcheck >/dev/null; then
  files '*.sh' | xargs shellcheck
else
  echo "warning: shellcheck not installed, skipping" >&2
fi

if command -v stylua >/dev/null; then
  files '*.lua' | xargs stylua --check --config-path nvim/stylua.toml
else
  echo "warning: stylua not installed, skipping" >&2
fi

echo "verify ok"
