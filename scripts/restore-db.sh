#!/bin/bash
# =============================================================================
# CivicWorksPlatform - MySQL Database Restore Script
# Usage: ./restore-db.sh <backup-file.sql.gz>
# =============================================================================

set -euo pipefail

# Configuration
MYSQL_HOST="${MYSQL_HOST:-civic_mysql_db}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_USER="${MYSQL_USER:-root}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-}"
MYSQL_DATABASE="${MYSQL_DATABASE:-civicworks}"

if [ $# -lt 1 ]; then
  echo "Usage: $0 <backup-file.sql.gz>"
  echo "Example: $0 /backups/civicworks_daily_20260831_120000.sql.gz"
  exit 1
fi

BACKUP_FILE="$1"

if [ ! -f "${BACKUP_FILE}" ]; then
  echo "ERROR: Backup file not found: ${BACKUP_FILE}" >&2
  exit 1
fi

echo "[$(date)] Starting restore of database: ${MYSQL_DATABASE}"
echo "[$(date)] Backup file: ${BACKUP_FILE}"

# Confirm restore
read -p "This will OVERWRITE the current database. Continue? (yes/no): " CONFIRM
if [ "${CONFIRM}" != "yes" ]; then
  echo "Restore cancelled."
  exit 0
fi

# Drop and recreate database
echo "[$(date)] Dropping and recreating database..."
mysql --host="${MYSQL_HOST}" --port="${MYSQL_PORT}" --user="${MYSQL_USER}" --password="${MYSQL_PASSWORD}" -e "
  DROP DATABASE IF EXISTS ${MYSQL_DATABASE};
  CREATE DATABASE ${MYSQL_DATABASE} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
"

# Restore from backup
echo "[$(date)] Restoring from backup..."
if [[ "${BACKUP_FILE}" == *.gz ]]; then
  gunzip -c "${BACKUP_FILE}" | mysql --host="${MYSQL_HOST}" --port="${MYSQL_PORT}" --user="${MYSQL_USER}" --password="${MYSQL_PASSWORD}" "${MYSQL_DATABASE}"
else
  mysql --host="${MYSQL_HOST}" --port="${MYSQL_PORT}" --user="${MYSQL_USER}" --password="${MYSQL_PASSWORD}" "${MYSQL_DATABASE}" < "${BACKUP_FILE}"
fi

echo "[$(date)] Restore completed successfully."
echo "[$(date)] Verifying restore..."

# Verify tables exist
TABLE_COUNT=$(mysql --host="${MYSQL_HOST}" --port="${MYSQL_PORT}" --user="${MYSQL_USER}" --password="${MYSQL_PASSWORD}" -N -e "
  SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = '${MYSQL_DATABASE}';
")
echo "[$(date)] Tables in restored database: ${TABLE_COUNT}"
