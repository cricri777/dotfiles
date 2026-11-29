#!/usr/bin/env bash
# Adapts Antigravity's PreToolUse payload and decision to Claude's cricri-guard.sh.
set -uo pipefail

if payload="$(jq -c '{tool_input: {command: .toolCall.args.CommandLine}, cwd: (.toolCall.args.Cwd // .cwd)}')" &&
  reason="$(bash "$HOME/.claude/hooks/cricri-guard.sh" <<<"$payload" 2>&1)"; then
  # "allow" defers to the permission rules, it does not auto-approve.
  echo '{"decision":"allow"}'
else
  jq -n --arg reason "${reason:-cricri-guard: unreadable hook payload.}" '{decision: "deny", reason: $reason}'
fi
