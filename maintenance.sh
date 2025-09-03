#!/usr/bin/env bash
# Clean /tmp files older than 7 days and create a compressed backup of /var/www.
# Logs to /var/log/maintenance.log (falls back to ~/logs/maintenance.log if not writable).

set -euo pipefail

LOG_FILE="/var/log/maintenance.log"
if ! { mkdir -p "$(dirname "$LOG_FILE")" && touch "$LOG_FILE"; } 2>/dev/null; then
  LOG_DIR="$HOME/logs"
  mkdir -p "$LOG_DIR"
  LOG_FILE="$LOG_DIR/maintenance.log"
fi

log() {
  printf "%s - %s\n" "$(date '+%Y-%m-%d %H:%M:%S')" "$*" | tee -a "$LOG_FILE" >/dev/null
}

require_root() {
  if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    log "Error: please run as root (sudo)"
    exit 2
  fi
}

clean_tmp() {
  log "Cleaning /tmp files older than 7 days..."
  # Print what will be deleted for auditing
  find /tmp -type f -mtime +7 -print -delete | sed 's/^/deleted: /' >>"$LOG_FILE" 2>&1 || true
  log "Cleanup complete."
}

backup_www() {
  local SRC="/var/www"
  local DEST_DIR="$HOME/backup"
  local TS
  TS="$(date '+%Y%m%d_%H%M%S')"

  if [[ ! -d "$SRC" ]]; then
    log "Warning: $SRC not found; skipping backup."
    return 0
  fi

  mkdir -p "$DEST_DIR"
  # Verify at least 100MB free
  local avail_kb
  avail_kb=$(df -Pk "$DEST_DIR" | awk 'NR==2{print $4}')
  if [[ "${avail_kb:-0}" -lt 102400 ]]; then
    log "Error: insufficient free space in $DEST_DIR"
    return 1
  fi

  local ARCHIVE="$DEST_DIR/backup_${TS}.tar.gz"
  log "Creating backup archive $ARCHIVE ..."
  if tar -czf "$ARCHIVE" "$SRC" >>"$LOG_FILE" 2>&1; then
    log "Backup created: $ARCHIVE"
  else
    log "Backup failed"
    return 1
  fi
}

main() {
  require_root
  clean_tmp
  backup_www
}

main "$@"
