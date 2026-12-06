#!/usr/bin/env bash
# Installs the nightly B2 backup on cb-lab: sudo ./install.sh s3:https://<endpoint>/<bucket>
set -euo pipefail
repository=${1:?usage: sudo ./install.sh s3:https://<endpoint>/<bucket>}
cd "$(dirname "$0")"

apt-get install -y restic jq curl
install -m755 openbao-backup.sh /usr/local/sbin/openbao-backup
install -m755 cblab-backup.sh /usr/local/sbin/cblab-backup
install -m644 cblab-backup.service cblab-backup.timer /etc/systemd/system/

install -d -m700 /etc/restic
umask 077
[[ -f /etc/restic/password ]] || openssl rand -base64 32 >/etc/restic/password
[[ -f /etc/restic/b2.env ]] || printf 'RESTIC_REPOSITORY=%s\nAWS_ACCESS_KEY_ID=\nAWS_SECRET_ACCESS_KEY=\n' "$repository" >/etc/restic/b2.env

systemctl daemon-reload
# cblab-backup takes the OpenBao snapshot itself.
systemctl disable --now openbao-backup.timer
systemctl enable --now cblab-backup.timer
