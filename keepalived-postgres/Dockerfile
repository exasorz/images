FROM docker.io/osixia/keepalived:latest

# postgresql-client と ネットワーク確認用の iputils をインストール
RUN apk add --no-cache postgresql-client iputils

COPY entrypoint.sh /usr/local/bin/entrypoint.sh

# 実行権限の付与などは entrypoint 側でも制御可能ですが念のため
RUN chmod +x /usr/local/bin/entrypoint.sh || true

# デフォルトの挙動を上書き
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
