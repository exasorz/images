# postgres-repmgr

## 概要



## 利用方法

以下の環境変数を設定して利用する。

| 環境変数名        | 設定値の説明                         | 初期値   |
|-------------------|--------------------------------------|----------|
| DB_PORT           | PostgreSQLの接続ポート               | 5432     |
| POSTGRES_USER     | PostgreSQL接続用ユーザ               | postgres |
| POSTGRES_DB       | PostgreSQLのDB名                     | postgres |
| POSTGRES_PASSWORD | PostgreSQL接続用パスワード           | (必須)   |
| PGDATA            | PostgreSQLのデータディレクトリ       | /var/lib/postgresql/data |
| NODE_NUMBER       | ノード番号                           | (必須)   |
| NODE_NAME         | ノード名                             | (必須)   |
| PEER_HOST         | 相手ノードのホスト名                 | (必須)   |
| PEER_PORT         | 相手ノードのポート番号               | (必須)   |

## ビルド方法(メンテナ向け)

1. 以下のコマンドでビルドする
```sh
docker image build -t ghcr.io/<githubユーザ名>/images/postgres-repmgr:latest .
# or
podman image build -t ghcr.io/<githubユーザ名>/images/postgres-repmgr:latest .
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
docker push ghcr.io/<githubユーザ名>/images/postgres-repmgr:latest
# or
podman push ghcr.io/<githubユーザ名>/images/postgres-repmgr:latest
```
