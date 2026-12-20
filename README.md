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

## Project 2: containerised app

Nginx, the API and Postgres run in separate containers, started with one command.

- Multi-stage Dockerfile; the app runs as a non-root user
- The image is 58.9 MB compressed
- Only Nginx is published (port 8080); the database is on an internal network
- Health checks make the API wait for Postgres, and Nginx wait for the API
- Database files are kept in a named volume

### Run it

```bash
cp .env.example .env    # then set a real password
docker compose up -d --build
curl localhost:8080/health
```

### Tested

- Removed all containers with `docker compose down`; the data survived in the volume
- Changed the database host name: the API could not resolve it, so Nginx never started
