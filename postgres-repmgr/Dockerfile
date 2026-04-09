FROM postgres:16

# 必要なパッケージのインストール
RUN apt-get update && apt-get install -y \
    postgresql-16-repmgr \
    repmgr \
    iproute2 \
    procps \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# HA/レプリケーションに必要な基本設定を固定
# CMDを上書きされても消えないように設定ファイルに書き込む
RUN echo "shared_preload_libraries = 'repmgr'" >> /usr/share/postgresql/postgresql.conf.sample && \
    echo "wal_level = replica" >> /usr/share/postgresql/postgresql.conf.sample && \
    echo "max_wal_senders = 10" >> /usr/share/postgresql/postgresql.conf.sample && \
    echo "max_replication_slots = 10" >> /usr/share/postgresql/postgresql.conf.sample && \
    echo "wal_log_hints = on" >> /usr/share/postgresql/postgresql.conf.sample

# entrypoint.sh のコピー
COPY entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["entrypoint.sh"]

# CMD はシンプルに postgres。引数は設定ファイルから読み込まれる。
CMD ["postgres"]
