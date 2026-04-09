#!/bin/bash
set -e

log_custom() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') @@ [HA_WATCHER] $1"
}

# 変数定義
export PORT="${DB_PORT:-5432}"
export DB_USER="${POSTGRES_USER:-postgres}"
export DB_NAME="${POSTGRES_DB:-postgres}"
export PGDATA="${PGDATA:-/var/lib/postgresql/data}"
export PEER_PORT="${PEER_PORT:-5432}"

# --- 1. システム環境準備 ---
if [ "$(id -u)" = '0' ]; then
    log_custom "STEP 1: Initializing environment (Port: ${PORT})..."
    mkdir -p "${PGDATA}"
    chown -R postgres:postgres "${PGDATA}"
    echo "*:*:*:${DB_USER}:${POSTGRES_PASSWORD}" > /var/lib/postgresql/.pgpass
    chown postgres:postgres /var/lib/postgresql/.pgpass
    chmod 0600 /var/lib/postgresql/.pgpass
    chmod 0700 "${PGDATA}"
fi

# --- 2. repmgr.conf 生成 ---
if [ "$1" = 'postgres' ]; then
    log_custom "STEP 2: Generating /etc/repmgr.conf..."
    log_custom "$(id)"
    cat <<EOT > /etc/repmgr.conf
node_id=${NODE_NUMBER}
node_name=${NODE_NAME}
conninfo='host=${DB_HOST} port=${PORT} user=${DB_USER} dbname=${DB_NAME} connect_timeout=10'
data_directory='${PGDATA}'
use_replication_slots=yes
promote_command='repmgr standby promote -f /etc/repmgr.conf --force'
EOT
    chown postgres:postgres /etc/repmgr.conf

    # --- 3. 判定ロジック (スプリットブレイン防止) ---
    IS_STANDBY=false
    log_custom "STEP 3: Probing Peer at ${PEER_HOST}:${PEER_PORT}..."
    log_custom "psql -h ${PEER_HOST} -p ${PEER_PORT} -U ${DB_USER} -d ${DB_NAME} -c 'SELECT 1;'"
    
    if su postgres -c "psql -h ${PEER_HOST} -p ${PEER_PORT} -U ${DB_USER} -d ${DB_NAME} -c 'SELECT 1;'" > /dev/null 2>&1; then
        log_custom "Peer is ACTIVE. Checking Cluster Authority..."
        
        # 自分以外の Primary が存在するかチェック
        OTHER_PRIMARY_EXISTS=$(NODE_NUMBER=${NODE_NUMBER} su postgres -c "psql -h ${PEER_HOST} -p ${PEER_PORT} -U ${DB_USER} -d ${DB_NAME} -tAc \"SELECT COUNT(*) FROM repmgr.nodes WHERE type='primary' AND node_id != ${NODE_NUMBER};\"")
        if [ "$OTHER_PRIMARY_EXISTS" != "0" ] || [ ! -s "${PGDATA}/PG_VERSION" ]; then
            log_custom "DETECTION: Peer has taken over as PRIMARY. Re-cloning data..."
            rm -rf "${PGDATA}"/*
            # clone時の警告抑制のため引数を最小化
            su postgres -c "repmgr -f /etc/repmgr.conf -h ${PEER_HOST} -p ${PEER_PORT} -U ${DB_USER} -d ${DB_NAME} standby clone --force --fast-checkpoint"
            IS_STANDBY=true
        else
            log_custom "No other Primary detected. Resuming role..."
            IS_STANDBY=false
        fi
    else
        log_custom "Peer is DOWN. Starting as PRIMARY."
        IS_STANDBY=false
    fi

    # --- 4. 起動後処理 ---
    (
        set +e
        until pg_isready -h localhost -p "${PORT}" -U "${DB_USER}"; do sleep 2; done
        
        if [ "$IS_STANDBY" = false ]; then
            log_custom "ACTION: Configuring as PRIMARY..."
            echo "host replication ${DB_USER} 0.0.0.0/0 scram-sha-256" >> "${PGDATA}/pg_hba.conf"
            echo "host all ${DB_USER} 0.0.0.0/0 scram-sha-256" >> "${PGDATA}/pg_hba.conf"
            su postgres -c "psql -p ${PORT} -c 'SELECT pg_reload_conf();'" > /dev/null
            
            # 不要な引数(-h等)を削って警告抑制
            su postgres -c "repmgr -f /etc/repmgr.conf primary register --force"
            
            PEER_ID=$(( 3 - MY_NODE_NUMBER ))
            su postgres -c "psql -p ${PORT} -c \"SELECT pg_create_physical_replication_slot('repmgr_slot_${PEER_ID}');\"" > /dev/null 2>&1
            log_custom "SUCCESS: Node is now PRIMARY."
        else
            log_custom "ACTION: Registering as STANDBY..."
            # メタデータ掃除
            su postgres -c "psql -h ${PEER_HOST} -p ${PEER_PORT} -U ${DB_USER} -d ${DB_NAME} -c \"DELETE FROM repmgr.nodes WHERE node_id = ${NODE_NUMBER};\"" > /dev/null
            
            # 警告抑制のため、起動中の自分への接続指定(-h)を外して登録
            su postgres -c "repmgr -f /etc/repmgr.conf standby register --force"
            log_custom "SUCCESS: Node is now STANDBY."
        fi

        # --- 現在のクラスタ状態を表示 ---
        log_custom "--- CURRENT CLUSTER STATUS ---"
        # 接続先を自分自身のローカルポートに固定して確認
        su postgres -c "repmgr -f /etc/repmgr.conf -h localhost -p ${PORT} cluster show"
        log_custom "------------------------------"

        # 監視ループ
        if [ "$IS_STANDBY" = true ]; then
            log_custom "WATCHER: Starting primary health check loop..."
            while true; do
                if ! su postgres -c "psql -h ${PEER_HOST} -p ${PEER_PORT} -U ${DB_USER} -d ${DB_NAME} -c 'SELECT 1;'" > /dev/null 2>&1; then
                    log_custom "WATCHER: Connection lost. Verification in 10s..."
                    sleep 10
                    if ! su postgres -c "psql -h ${PEER_HOST} -p ${PEER_PORT} -U ${DB_USER} -d ${DB_NAME} -c 'SELECT 1;'" > /dev/null 2>&1; then
                        log_custom "WATCHER: Primary is confirmed DOWN. Promoting self!"
                        if su postgres -c "repmgr -f /etc/repmgr.conf standby promote --force"; then
                            log_custom "SUCCESS: Failover complete. I am now PRIMARY."
                            # 昇格後は監視終了
                            su postgres -c "repmgr -f /etc/repmgr.conf -h localhost -p ${PORT} cluster show"
                            break
                        fi
                    fi
                fi
                sleep 5
            done
        fi
    ) &
fi

export PGPORT="${PORT}"
log_custom "STEP FINAL: Executing docker-entrypoint.sh on port ${PORT}..."
# 本体のentrypointを実行
exec docker-entrypoint.sh "$@" -p "${PORT}"
