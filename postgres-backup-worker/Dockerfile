FROM docker.io/alpine:latest

RUN apk add --no-cache postgresql-client

# 環境変数のデフォルト値 (実行時に上書き可能)
ENV DB_HOST="db" \
    DB_PORT="5432" \
    DB_NAME="postgres" \
    DB_USER="postgres" \
    PGPASSWORD="password" \
    BACKUP_DIR="/backups" \
    KEEP_DAYS=7

# スクリプトのコピーと権限付与
COPY backup-script.sh /etc/cron.daily/backup-script.sh
RUN chmod +x /etc/cron.daily/backup-script.sh

CMD ["crond", "-f"]
