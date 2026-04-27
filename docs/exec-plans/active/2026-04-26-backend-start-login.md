# 2026-04-26 Backend Start Login

- Design doc: `backend/docs/design-doc/start-login.md`
- Related issue: none

## 目的

`IdentityService.StartLogin` の backend 実装に着手する前に、Cognito + PKCE を前提とした責務境界、実装順序、未確定事項を固定する。

## 対象範囲

- `proto/public/auth/v1/identity.proto` の `StartLogin` 実装方針
- Cognito 認可 URL の組み立て
- メールアドレスドメインに基づく IdP Discovery の backend 判定方針
- backend の handler / usecase / infrastructure / route 追加
- 実装前に必要な doc 整備

## スコープ外

- `SyncIdentity` の本実装
- mobile における PKCE verifier 保持、ブラウザ起動、token 保存
- アプリ callback 受信処理
- Cognito `/oauth2/token` との client 側 token 交換処理
- Cognito 認証後の画面遷移
- mobile 実装

## 前提

- mobile は `StartLogin` 呼び出し前に PKCE verifier / challenge を生成する
- `StartLogin` はメールアドレス、PKCE challenge、challenge method を受け取り、Cognito の `authorization_url` を返す
- PKCE は proto 上 `S256` を前提にする
- backend API に送る bearer token は Cognito の Access Token を使う
- backend は `SyncIdentity` で Access Token を JWKS 検証し、`sub` を `users.auth_id` に紐づける
- backend 独自 session を発行する前提は置かない

## issue 対応範囲

- 親 issue なし
- 今回は設計 doc と `StartLogin` 実装準備を扱う
- `SyncIdentity`、callback、token 交換は後続 task に分ける

## 実施ステップ

1. `StartLogin` の design doc を作成して仕様正本を置く
2. Cognito 認可 URL に必要な config と query parameter を整理する
3. メールアドレスドメインによる IdP Discovery の判定ルールを整理する
4. handler / usecase / infrastructure の追加位置を既存構成に合わせて決める
5. request validation と error code 方針を実装する
6. `authorization_url` 組み立ての最小実装を入れる
7. route 登録とテストを追加する

## 検証観点

- `StartLogin` が `authorization_url` を返す
- `authorization_url` に `client_id`、`response_type=code`、`scope`、`redirect_uri`、`code_challenge`、`code_challenge_method=S256` が含まれる
- 判定結果に応じて `identity_provider` を必要に応じて付与できる
- 不正 request が適切な Connect error code になる
- route 登録漏れがない
- PKCE 関連の機微情報を過剰に露出しない
- メールアドレスから user 存在有無や認証可否を過剰に漏らさない

## 未確定事項

- Cognito domain、client_id、redirect_uri、scope の config 管理方法
- ドメインごとの IdP Discovery ルールと `identity_provider` の付与条件
- mobile 側の `state` と `code_verifier` の保持方法
- `SyncIdentity` で使う Access Token 検証実装を既存 `JWTVerifier` とどう共存させるか
- `users.auth_id` の schema 前提と初回 user 作成ルール
- `StartLogin` 時点でメールアドレスを Cognito 側へどう渡すか

## 進捗メモ

- 2026-04-26: `backend/docs/design-doc/start-login.md` を作成
- 2026-04-26: 実装前の共有 exec plan を追加
- 2026-04-26: Cognito + PKCE + IdP Discovery 前提の login フローに合わせて plan を更新
- 2026-04-26: backend は `state` を保持せず、mobile が `state` を付与・検証する前提に更新
