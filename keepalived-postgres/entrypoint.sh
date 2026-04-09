#!/bin/bash
set -e

log_custom() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') @@ [VIP_MANAGER] $1"
}

# 初期値設定
PORT="${DB_PORT:-5432}"
DB_USER="${POSTGRES_USER:-postgres}"
NODE_NAME=(hostname)
PRIORITY=${PRIORITY:-100}

if [ -z "$INTERFACE" ]; then
    INTERFACE=$(ip route get "$VIP" | awk '{for(i=1;i<=NF;i++) if($i=="dev") print $(i+1)}')
fi


# 1. ヘルスチェックスクリプト作成
cat <<EOT > /usr/local/bin/check_pg.sh
#!/bin/bash
# DBプロセス生存確認 (postgresユーザー指定)
pg_isready -h localhost -p ${PORT} -U ${DB_USER} > /dev/null || exit 1

# 読み書き可能なPrimary判定
RES=\$(psql -h localhost -p ${PORT} -U ${DB_USER} -tAc "SELECT pg_is_in_recovery()" 2>/dev/null)
if [ "\$RES" == "f" ]; then
    exit 0
else
    exit 1
fi
EOT
chmod +x /usr/local/bin/check_pg.sh

# 2. Keepalived 設定生成
log_custom "Configuring VRRP for VIP ${VIP} on ${INTERFACE} (Node: ${NODE_NAME})"

cat <<EOT > /etc/keepalived/keepalived.conf
vrrp_script check_pg {
    script "/usr/local/bin/check_pg.sh"
    interval 2
    weight 50    # Primary(成功)時に優先度を +50 する
    rise 1
    fall 2
}

vrrp_instance VI_1 {
    state BACKUP
    interface ${INTERFACE}
    virtual_router_id ${VIRTUAL_ROUTER_ID}
    priority ${PRIORITY}
    advert_int 1
    
    # 認証設定 (8文字以内のパスワード)
    authentication {
        auth_type PASS
        auth_pass ${AUTH_PASS}
    }

    virtual_ipaddress {
        ${VIP}/24 dev ${INTERFACE}
    }

    track_script {
        check_pg
    }

    # 状態変化を標準出力(ログ)に表示
    notify_master "/bin/echo '@@ [VIP_MANAGER] >>> Gained VIP (${VIP}) as PRIMARY.' >> /proc/1/fd/1"
    notify_backup "/bin/echo '@@ [VIP_MANAGER] >>> Released VIP (${VIP}) as STANDBY.' >> /proc/1/fd/1"
}
EOT

# 3. Keepalived 起動
log_custom "Starting Keepalived daemon (Built-in)..."
exec keepalived -n -l -D
