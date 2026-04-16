# postgres-backup-worker

## 概要



## 利用方法

以下の環境変数を設定して利用する。

| 環境変数名        | 設定値の説明                         | 初期値   |
|-------------------|--------------------------------------|----------|
| DB_HOST           | PostgreSQLの接続ホスト               | db       |
| DB_PORT           | PostgreSQLの接続ポート               | 5432     |
| DB_DB             | PostgreSQLのDB名                     | postgres |
| DB_USER           | PostgreSQL接続用ユーザ               | postgres |
| PGPASSWORD        | PostgreSQL接続用パスワード           | password |
| BACKUP_DIR        |                                      | /backups |
| KEEP_DAYS         |                                      | 7        |

### sample-compose.yaml

```yaml
services:
  backup:
    image: postgres-backup-worker
    environment:
      - DB_HOST=target-db-host
      - DB_PORT=5432
      - DB_NAME=prod_db
      - DB_USER=admin
      - PGPASSWORD=securepassword
      - KEEP_DAYS=14             # 2週間分保持
    volumes:
      - ./backups:/backups:z
```

## ビルド方法(メンテナ向け)

1. 以下のコマンドでビルドする
```sh
docker image build -t ghcr.io/<githubユーザ名>/images/postgres-backup-worker:latest .
# or
podman image build -t ghcr.io/<githubユーザ名>/images/postgres-backup-worker:latest .
```

2. GitHubにログインする

```sh
# 1階層上のghcr.txtに Personal Access Token に記載しておく
cat ../ghcr.txt | docker login ghcr.io -u <githubユーザ名> --password-stdin
# or
cat ../ghcr.txt | podman login ghcr.io -u <githubユーザ名> --password-stdin
```

3. pushする

```sh
docker push ghcr.io/<githubユーザ名>/images/postgres-backup-worker:latest
# or
podman push ghcr.io/<githubユーザ名>/images/postgres-backup-worker:latest
```
