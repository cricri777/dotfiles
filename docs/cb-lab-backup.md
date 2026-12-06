# cb-lab backup

Every night at 03:00 (Montreal time), `cblab-backup` on cb-lab takes an OpenBao Raft snapshot, then sends `/var/backups/openbao`, `/etc/openbao` and `~/git` to a restic repository in Backblaze B2 (bucket with a 30-day Object Lock). Failures, and the result of the Sunday integrity check, go to Telegram.

## Install

```bash
scp -r cb-lab/backup cb-lab:/tmp/ && ssh -t cb-lab sudo /tmp/backup/install.sh s3:https://<endpoint>/<bucket>
ssh -t cb-lab sudoedit /etc/restic/b2.env   # fill in the B2 application key
```

## Secrets

| Secret | Where |
| --- | --- |
| B2 application key | `/etc/restic/b2.env` on cb-lab, KeePass |
| restic password | `/etc/restic/password` on cb-lab, `secret/agents/cblab-backup`, KeePass |
| OpenBao unseal keys | KeePass only, never in the backup |

Without the restic password, the backups can't be read.

## Restore

```bash
sudo -i
set -a; . /etc/restic/b2.env; set +a; export RESTIC_PASSWORD_FILE=/etc/restic/password
restic snapshots
restic restore latest --target /tmp/restore
```

- Git: `git clone /tmp/restore/home/cricri777/git/<path>.git`.
- OpenBao on a new machine: install it with `/tmp/restore/etc/openbao`, run `bao operator init`, log in with the new root token, run `bao operator raft snapshot restore -force <latest .snap>`, then unseal with the old keys from KeePass.

Try a restore every quarter.
