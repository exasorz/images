### 利用方法



### ビルド方法(メンテナ向け)

1. 以下のコマンドでビルドする
```sh
docker image build -t keepalived-postgres:latest .
# or
podman image build -t keepalived-postgres:latest .
```

2. Githubにログインする

```sh
# 1階層上のghcr.txtに Personal Access Token に記載しておく
cat ../ghcr.txt | docker login ghcr.io -u <githubユーザ名> --password-stdin
# or
cat ../ghcr.txt | podman login ghcr.io -u <githubユーザ名> --password-stdin
```

3. tagを付ける

```sh
docker tag <ビルド後に出力されたイメージID> ghcr.io/<githubユーザ名>/images/keepalived-postgres:latest
# or 
podman tag <ビルド後に出力されたイメージID> ghcr.io/<githubユーザ名>/images/keepalived-postgres:latest
```

3. pushする

```sh
docker push ghcr.io/<githubユーザ名>/images/keepalived-postgres:latest
# or
podman push ghcr.io/<githubユーザ名>/images/keepalived-postgres:latest
```
