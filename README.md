# Taskboard

A small FastAPI and Postgres app, used to practise running a service on Linux.

## Project 1: server automation

- `scripts/health.sh` checks disk, memory, load and the app, every 5 minutes
- `scripts/backup.sh` backs up Postgres nightly and keeps the last 7 copies
- `scripts/restore.sh` restores a chosen backup
- `deploy/taskboard.service` runs the app with systemd and restarts it after a crash

## Tested

- Deleted all tasks, then restored them from a backup
- Killed the app process: systemd restarted it in 3 seconds

## Useful commands

```bash
systemctl status taskboard
journalctl -u taskboard -n 30
./scripts/restore.sh BACKUP_FILE
```
