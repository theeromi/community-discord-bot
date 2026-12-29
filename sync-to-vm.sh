#!/usr/bin/env bash

set -euo pipefail

# Your VM. Set these here, as environment variables, or with --host and --user.
VM_HOST="${VM_HOST:-}"
VM_USER="${VM_USER:-}"
REMOTE_DIR="${REMOTE_DIR:-}"
LOCAL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

RESTART_DOCKER=false
DELETE_REMOTE=false
SEND_ENV=false

# Live data that belongs to the VM. rsync skips these in both directions: they
# are never uploaded, never overwritten and never deleted, even with --delete.
PROTECT=(
  --include='.env.example'
  --exclude='.env.*'
  --exclude='*.db'
  --exclude='*.db-*'
  --exclude='*.db.*'
  --exclude='/data/'
  --exclude='/backups/'
  --exclude='/code-backups/'
  --exclude='/dimandem_backup_*'
  --exclude='/backup_dump.sql'
  --exclude='/final_metrics.json'
  --exclude='*.bak'
  --exclude='*.bak-*'
  --exclude='*.log'
)

usage() {
  cat <<'EOF'
Usage: ./sync-to-vm.sh [options]

Sync the current code to the VM using rsync.

The database, .env and backups on the VM are never touched.
Files that exist only on the VM are kept unless you pass --delete.

Options:
  --host <ip-or-hostname>   VM address (required)
  --user <username>         Login name on the VM (required)
  --remote-dir <path>       Folder on the VM (default: /home/<username>/dimandem-bot)
  --restart-docker          Run docker compose up -d --build on VM after sync
  --delete                  Also delete code files on the VM that are not here
                            (the database, .env and backups are still kept)
  --no-delete               Keep files that exist only on the VM (the default)
  --with-env                Also send your local .env, replacing the one on the
                            VM. Meant for the first install.
  -h, --help                Show this help

Environment overrides:
  VM_HOST, VM_USER, REMOTE_DIR

Examples:
  ./sync-to-vm.sh --host 203.0.113.10 --user myuser
  ./sync-to-vm.sh --host 203.0.113.10 --user myuser --restart-docker
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --host)
      VM_HOST="$2"
      shift 2
      ;;
    --user)
      VM_USER="$2"
      shift 2
      ;;
    --remote-dir)
      REMOTE_DIR="$2"
      shift 2
      ;;
    --restart-docker)
      RESTART_DOCKER=true
      shift
      ;;
    --delete)
      DELETE_REMOTE=true
      shift
      ;;
    --no-delete)
      DELETE_REMOTE=false
      shift
      ;;
    --with-env)
      SEND_ENV=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

if [[ -z "$VM_HOST" || -z "$VM_USER" ]]; then
  echo "Error: set the VM address and login name, for example:"
  echo "  ./sync-to-vm.sh --host 203.0.113.10 --user myuser"
  exit 1
fi
REMOTE_DIR="${REMOTE_DIR:-/home/${VM_USER}/dimandem-bot}"

if [[ "$SEND_ENV" == true && ! -f "${LOCAL_DIR}/.env" ]]; then
  echo "Error: --with-env was given, but there is no .env in ${LOCAL_DIR}."
  exit 1
fi

for cmd in rsync ssh; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Error: required command '$cmd' is not installed."
    exit 1
  fi
done

echo "[1/4] Creating remote directory on ${VM_USER}@${VM_HOST}:${REMOTE_DIR}"
ssh -o StrictHostKeyChecking=accept-new "${VM_USER}@${VM_HOST}" "mkdir -p '${REMOTE_DIR}'"

RSYNC_ARGS=(-avz "${PROTECT[@]}")
if [[ "$SEND_ENV" != true ]]; then
  RSYNC_ARGS+=(--exclude='.env')
fi
if [[ "$DELETE_REMOTE" == true ]]; then
  RSYNC_ARGS+=(--delete)
fi

echo "[2/4] Syncing code (the database, .env and backups on the VM are kept)"
rsync "${RSYNC_ARGS[@]}" \
  --exclude='.git/' \
  --exclude='node_modules/' \
  --exclude='npm-debug.log*' \
  --exclude='.DS_Store' \
  "${LOCAL_DIR}/" "${VM_USER}@${VM_HOST}:${REMOTE_DIR}/"

echo "[3/4] Securing remote .env permissions (if .env exists)"
ssh "${VM_USER}@${VM_HOST}" "if [ -f '${REMOTE_DIR}/.env' ]; then chmod 600 '${REMOTE_DIR}/.env'; fi"

if [[ "$RESTART_DOCKER" == true ]]; then
  echo "[4/4] Restarting bot with Docker Compose on VM"
  ssh "${VM_USER}@${VM_HOST}" "cd '${REMOTE_DIR}' && docker compose up -d --build"
else
  echo "[4/4] Sync complete (restart step skipped)"
  echo "Run this to restart with Docker when ready:"
  echo "ssh ${VM_USER}@${VM_HOST} \"cd '${REMOTE_DIR}' && docker compose up -d --build\""
fi

echo "Done. VM is now synced with the latest files from ${LOCAL_DIR}."