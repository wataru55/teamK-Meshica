# Start Login Backend Design Doc

- Status: Draft
- Related issue: none
- Exec plan: `docs/exec-plans/active/2026-04-26-backend-start-login.md`
- Target proto: `proto/public/auth/v1/identity.proto`

## 1. 目的

- `IdentityService.StartLogin` を backend で実装する前提を固定する
- mobile がログイン開始に必要な request / response と失敗時の扱いを明確にする
- 認証開始、state 管理、認可コード交換の後続実装と責務境界を分ける

## 2. 対象範囲

- `StartLogin` RPC の request validation
- 認可画面へ遷移する `authorization_url` の組み立て
- backend の handler / usecase / infrastructure の配置方針

## 3. スコープ外

- `SyncIdentity` の実装
- 認可コード callback endpoint の実装
- 実際の社内 IdP との疎通確認
- session / bearer token の最終発行
- mobile 側の画面実装や WebView 遷移実装

## 4. 現在の前提と制約

- MVP の共有仕様ではログイン成功後に session を発行するが、その完了処理は `StartLogin` ではなく後続フローで扱う
- [proto/public/auth/v1/identity.proto](/Users/s33533/dev/meshica/proto/public/auth/v1/identity.proto:1) では `StartLoginRequest` に `email` と PKCE challenge が含まれる
- backend 既存コードには `IdentityService` の handler / route 登録はまだ無い
- `StartLoginResponse` は `authorization_url` だけを返すため、mobile はその URL を開いて認証継続する前提とする

## 5. RPC 契約

### Request

- `email`
  社員メールアドレス。空文字、前後空白のみ、明らかに不正な形式は reject する
- `pkce_code_challenge`
  PKCE の code challenge。空文字は reject する
- `pkce_code_challenge_method`
  MVP では `PKCE_CODE_CHALLENGE_METHOD_S256` のみ受け付ける

### Response

- `authorization_url`
  外部認証画面へ遷移する URL。backend が PKCE challenge と認証方式判定結果を反映して生成する

## 6. リクエスト検証

- `email` は `strings.TrimSpace` 後に扱う
- `email` は社内利用前提のため、必要なら許可ドメイン制約を追加できる形にする
- `pkce_code_challenge` は空文字禁止に加え、極端に長い値を reject できるよう validator を分離する
- `pkce_code_challenge_method` が `S256` 以外なら `InvalidArgument` を返す
- validation 失敗時は入力値をそのままログ出力しない

## 7. 認証フロー

1. mobile が `StartLogin` を呼ぶ
2. handler が request を decode し、usecase に `email` と PKCE challenge を渡す
3. usecase がメールアドレスから login method を判定する
4. infrastructure が外部 IdP 向け authorization URL を構築する
5. mobile が受け取った URL に `state` を付与して browser を開く
6. handler が `authorization_url` を返す

`StartLogin` は「認証開始」だけを担い、本人確定や session 発行は後続フローへ委譲する。

## 8. セッション発行方針

- `StartLogin` 自体では session を発行しない
- session 発行は、認可コード交換と identity 同期が完了した後段で行う
- `state` と `code_verifier` の保持および callback 照合は mobile 側で扱う

## 9. failure mode / セキュリティ方針

- 不正 request は `InvalidArgument`
- URL 組み立て失敗は `Internal`
- `email` の存在有無や有効ユーザー判定は `StartLogin` レスポンスで漏らさない
- `state` は mobile 側で推測困難な乱数を生成する
- ログには平文 token、challenge、完全な authorization URL を残さない

## 10. 実装配置方針

- `backend/src/handler/identity.go`
  `IdentityService` の Connect handler
- `backend/src/usecase/start_login.go`
  `StartLogin` の入力検証後フロー
- `backend/src/infrastructure/auth/`
  authorization URL builder、IdP Discovery など認証基盤の技術詳細
- `backend/src/route/route.go`
  `IdentityService` の route 登録と依存注入

既存の `handler -> usecase -> infrastructure` の流れに合わせ、外部 IdP 向け URL 組み立ては domain ではなく infrastructure に置く。

## 11. 今回必要な構造体と配置先

### `backend/src/handler/identity.go`

- `IdentityHandler`
  `IdentityService.StartLogin` を受ける Connect handler 本体
- `mapStartLoginError`
  usecase / infrastructure の error を Connect error に写像する helper

handler 層では proto request を usecase input に変換し、usecase output を proto response に戻す。

### `backend/src/usecase/start_login.go`

- `StartLoginUseCase`
  handler が依存する interface
- `StartLoginInput`
  `email`、`pkce_code_challenge`、`pkce_code_challenge_method` を束ねる input DTO
- `StartLoginOutput`
  `authorization_url` を束ねる output DTO
- `startLoginUseCase`
  validation 後に login method 判定と URL 組み立てを調停する実装 struct

usecase 層では transport や Cognito 固有の query parameter を直接扱わず、必要な依存を interface 越しに受ける。

### `backend/src/infrastructure/auth/`

- `CognitoAuthorizationURLBuilder`
  Cognito の `/oauth2/authorize` URL を組み立てる struct
- `CognitoAuthorizationConfig`
  `cognito_domain`、`client_id`、`redirect_uri`、`scope` を束ねる config struct
- `LoginMethodResolver`
  メールアドレスドメインから IdP Discovery 結果を返す resolver
- `LoginMethod`
  resolver の判定結果を表す型

今回の login 実装では、Cognito 固有の URL 構築と `identity_provider` 判定は infrastructure に閉じ込める。

### `backend/src/route/route.go`

- 新しい永続的な struct は原則追加しない
- `IdentityHandler`、`startLoginUseCase`、`CognitoAuthorizationURLBuilder`、`LoginMethodResolver` を組み立てて注入する

### 今回は不要な構造体

- domain entity
  `StartLogin` は認証開始の orchestration が中心で、現時点では独立した domain model を増やさない
- backend 独自 session struct
  API 認証は Cognito の Access Token を使うため、今回の `StartLogin` では不要
- `SyncIdentity` 用の user 同期 struct
  これは後続 task で別途定義する

## 12. mobile 依存

- mobile は PKCE verifier をクライアント側で保持し、`StartLogin` には challenge のみ送る
- mobile は `authorization_url` を受け取ったらブラウザまたは in-app browser で開く
- 認証完了後に backend と再同期する導線は後続の `SyncIdentity` 仕様に依存する

## 13. テスト観点

- 正常系で `authorization_url` を返す
- `email` 空文字、形式不正、challenge 空文字、method 不正で `InvalidArgument`
- response やログに機微情報を過剰に含めない
- route 登録後に `IdentityService.StartLogin` が到達可能

## 14. 未解決事項

- 実際の外部 IdP の authorization endpoint、client_id、redirect_uri の config 配置
- `email` を認証開始時点で IdP にどう渡すか
- callback / `SyncIdentity` / session 発行をどの API 境界で受けるか
