# keepalived-postgres

## 概要

keepalived を利用して仮想IPを定義し、多重化された PostgreSQLの接続先を切り替える。<br>
このコンテナは network_mode は host 前提であり、<br>
仮想IPへのアクセスがあった場合は、同一ルータID内のMASTERマシン内にある PostgreSQL へ転送する。<br>
なお、このコンテナにはPostgreSQLは含まれないため、別途導入が必要。<br>


## 利用方法

以下の環境変数を設定して利用する。

| 環境変数名        | 設定値の説明                         | 初期値   |
|-------------------|--------------------------------------|----------|
| DB_PORT           | PostgreSQLの接続ポート               | 5432     |
| POSTGRES_USER     | PostgreSQL接続用ユーザ               | postgres |
| VIP               | 仮想IP                               | (必須)   |
| INTERFACE         | 仮想IPを割り当てるインターフェース名 | 仮想IPが属するNWのインターフェースを自動設定 |
| VIRTUAL_ROUTER_ID | 仮想ルーターID                       | (必須)   |
| AUTH_PASS         | 同一の仮想ルーター同士の認証に利用   | (必須)   |
| PRIORITY          | 仮想ルーターのプライオリティ。高いものがMASTERになる。| 100 |


## ビルド方法(メンテナ向け)

1. 以下のコマンドでビルドする
```sh
docker image build -t ghcr.io/<githubユーザ名>/images/keepalived-postgres:latest .
# or
podman image build -t ghcr.io/<githubユーザ名>/images/keepalived-postgres:latest .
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
docker push ghcr.io/<githubユーザ名>/images/keepalived-postgres:latest
# or
podman push ghcr.io/<githubユーザ名>/images/keepalived-postgres:latest
```
