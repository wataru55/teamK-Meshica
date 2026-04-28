# 2026-04-16 Proto Public/Internal Structure

## 目的

`proto/` 配下の API 契約を `public` と `internal` に分け、Flutter 向け公開 API と backend-ml 間の内部 API を明確に分離する。

## 方針

- `proto/public/` は `mobile -> backend` の契約を置く
- `proto/internal/` は `backend -> ml` の契約を置く
- ドメインごとのまとまりは `public` / `internal` 配下で保つ
- `mobile` は `public` だけ生成する
- `backend` は `public` と `internal` の両方を生成できる構成にする

## 今回やること

- 既存 proto を `proto/public/` に再配置する
- internal proto を root `proto/internal/` に集約する
- proto package 名を `public.*` / `internal.*` に揃える
- Buf と Python gRPC の生成設定を target ごとに分離する
- ルート `Makefile` から `public` と `internal` の生成を呼べるようにする
- README を新構成に合わせて更新する

## 今回やらないこと

- proto 契約の業務仕様見直し
- 既存 API の命名や message 設計の全面改訂
