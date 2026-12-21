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

## Project 3: CI pipeline

![CI](https://github.com/OwoichoDickson/taskboard/actions/workflows/ci.yml/badge.svg)

GitHub Actions runs on every pull request and every merge to `main`:

1. **test:** ruff lint, then pytest against a real Postgres service container
2. **build:** builds the Docker image, only if the tests pass
3. **publish:** on merges to `main` only, pushes the image to GitHub Container Registry, tagged with the commit SHA

- No stored passwords: the registry login uses GitHub's temporary `GITHUB_TOKEN`
- `main` is protected: a pull request with a failing check cannot be merged

### Tested

- Broke the health endpoint on purpose: the test failed and the merge was blocked
- First run failed because the Dockerfile was not committed. CI builds only from what is in Git, which caught a mistake my local build missed.
