#!/bin/sh

# ファイル名の定義
FILENAME="backup-$(date +%Y%m%d_%H%M%S).sql.gz"
TARGET_PATH="${BACKUP_DIR}/${FILENAME}"

echo "[$(date)] Starting backup: ${FILENAME}"

# pg_dumpの実行 (-p でポート番号を指定)
pg_dump -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" | gzip > "$TARGET_PATH"

if [ $? -eq 0 ]; then
  echo "[$(date)] Backup successful: ${TARGET_PATH}"
else
  echo "[$(date)] Backup failed!"
  exit 1
fi

# 世代管理
echo "[$(date)] Cleaning up backups older than ${KEEP_DAYS} days..."
find "${BACKUP_DIR}" -name "backup-*.sql.gz" -mtime +"${KEEP_DAYS}" -exec rm {} \;

echo "[$(date)] Maintenance completed."
