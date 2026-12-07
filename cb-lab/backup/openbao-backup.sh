#!/usr/bin/env bash
# Takes a Raft snapshot and keeps 14 days of them.
set -euo pipefail
export BAO_ADDR="${BAO_ADDR:-http://127.0.0.1:8200}"
BAO_TOKEN="$(cat /etc/openbao-backup/token)"
export BAO_TOKEN
dir=/var/backups/openbao

umask 077
mkdir -p "$dir"
bao token renew >/dev/null
bao operator raft snapshot save "$dir/openbao-$(date +%Y%m%d-%H%M%S).snap"
find "$dir" -name '*.snap' -mtime +14 -delete
