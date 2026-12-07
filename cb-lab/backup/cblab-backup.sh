#!/usr/bin/env bash
# Snapshots OpenBao, then sends the snapshots, its config and the bare Git repos to restic in B2.
set -euo pipefail

notify() {
  [[ -f /etc/restic/telegram.env ]] || return 0
  # shellcheck source=/dev/null
  source /etc/restic/telegram.env
  curl -fsS -o /dev/null "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" \
    --form-string "chat_id=$TELEGRAM_CHAT_ID" ${TELEGRAM_THREAD:+--form-string "message_thread_id=$TELEGRAM_THREAD"} \
    --form-string "text=$1" || true
}
trap 'notify "❌ cb-lab backup failed: journalctl -u cblab-backup"' ERR

set -a
# shellcheck source=/dev/null
source /etc/restic/b2.env
set +a
export RESTIC_PASSWORD_FILE=/etc/restic/password

/usr/local/sbin/openbao-backup
restic cat config >/dev/null 2>&1 || restic init
restic backup /var/backups/openbao /etc/openbao /home/cricri777/git
restic forget --prune --keep-daily 7 --keep-weekly 4 --keep-monthly 12

# Weekly integrity check, which also proves the job is alive.
if [[ $(date +%u) == 7 ]]; then
  restic check --read-data-subset=10%
  notify "✅ cb-lab backup ok, weekly check passed"
fi
