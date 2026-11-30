#!/bin/bash
# =============================================================================
# CivicWorksPlatform - MySQL Database Backup Script
# Usage: ./backup-db.sh [daily|weekly|manual]
# =============================================================================

set -euo pipefail

# Configuration
MYSQL_HOST="${MYSQL_HOST:-civic_mysql_db}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_USER="${MYSQL_USER:-root}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-}"
MYSQL_DATABASE="${MYSQL_DATABASE:-civicworks}"
BACKUP_DIR="/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_TYPE="${1:-manual}"
BACKUP_FILE="${BACKUP_DIR}/${MYSQL_DATABASE}_${BACKUP_TYPE}_${TIMESTAMP}.sql.gz"

# Create backup directory if it doesn't exist
mkdir -p "${BACKUP_DIR}"

echo "[$(date)] Starting ${BACKUP_TYPE} backup of database: ${MYSQL_DATABASE}"

# Perform backup with mysqldump
mysqldump \
  --host="${MYSQL_HOST}" \
  --port="${MYSQL_PORT}" \
  --user="${MYSQL_USER}" \
  --password="${MYSQL_PASSWORD}" \
  --single-transaction \
  --routines \
  --triggers \
  --events \
  --set-gtid-purged=OFF \
  --add-drop-table \
  --create-options \
  --extended-insert \
  --quick \
  "${MYSQL_DATABASE}" | gzip > "${BACKUP_FILE}"

# Verify backup
if [ -s "${BACKUP_FILE}" ]; then
  BACKUP_SIZE=$(du -h "${BACKUP_FILE}" | cut -f1)
  echo "[$(date)] Backup completed successfully: ${BACKUP_FILE} (${BACKUP_SIZE})"
else
  echo "[$(date)] ERROR: Backup file is empty!" >&2
  rm -f "${BACKUP_FILE}"
  exit 1
fi

# Cleanup old backups (keep 7 daily, 4 weekly)
if [ "${BACKUP_TYPE}" = "daily" ]; then
  echo "[$(date)] Cleaning up old daily backups (keeping last 7)..."
  find "${BACKUP_DIR}" -name "*_daily_*.sql.gz" -type f -mtime +7 -delete 2>/dev/null || true
fi

if [ "${BACKUP_TYPE}" = "weekly" ]; then
  echo "[$(date)] Cleaning up old weekly backups (keeping last 4)..."
  find "${BACKUP_DIR}" -name "*_weekly_*.sql.gz" -type f -mtime +28 -delete 2>/dev/null || true
fi

echo "[$(date)] Backup process complete."
