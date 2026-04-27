# Bearer Token から User を解決するフロー

この文書は、mobile クライアントが backend に Bearer token を送信し、backend の handler が login user を解決するまでの流れをまとめる。

## 目的

- mobile から送られた `Authorization: Bearer ...` を backend がどう扱うかを明確にする
- 認証基盤の責務と、handler / usecase / domain の責務分離を明確にする
- JWT 検証実装と stub 実装の切り替えポイントを明確にする

## 前提

- mobile は backend への API リクエスト時に `Authorization` header を付与する
- backend は handler で login user を解決する
- usecase 以降のレイヤーは token や header を直接扱わない

## フロー概要

1. mobile クライアントが backend API を呼ぶ
2. HTTP header に `Authorization: Bearer <token>` を付与する
3. backend handler が request header を受け取る
4. `LoginUserIDResolver` が header から login user id を解決する
5. handler は resolved user id を使って `is_login_user` のようなレスポンス向け情報を組み立てる
6. usecase / domain には token ではなく、必要なら解決済みの user id だけを渡す

## 現在の実装位置

### handler 側

- `backend/src/handler/login_user_id_resolver.go`
  - `LoginUserIDResolver` interface を定義
- `backend/src/handler/user.go`
  - `GetUserProfile` で `LoginUserIDResolver` を呼び、login user id を得る

### infrastructure 側

- `backend/src/infrastructure/auth/authorization_header.go`
  - `Authorization` header 文字列から Bearer token を切り出す
- `backend/src/infrastructure/auth/bearer_token.go`
  - Bearer token 文字列を表現する
- `backend/src/infrastructure/auth/jwt_verifier.go`
  - JWT の署名・claim を検証し、`sub` を login user id として解決する
- `backend/src/infrastructure/auth/login_user_id_resolver.go`
  - local/dev 向けの stub resolver を提供する

### route 側

- `backend/src/route/route.go`
  - `LoginUserIDResolver` の具体実装を選んで handler に注入する

## レイヤ責務

### mobile

- Bearer token を保持する
- backend へのリクエスト時に `Authorization` header を付与する

### handler

- request header を受け取る
- `LoginUserIDResolver` を使って login user id を得る
- レスポンス組み立てを行う

このアプリでは、login user の解決責務は handler に置く。
token や header は外部入力の解釈にあたるため、usecase や domain ではなく handler が扱う。

### usecase

- login user を解決する責務は持たない
- 必要なら handler から渡された user id を使ってアプリケーションロジックを実行する

### domain

- token や header の知識を持たない
- 認証基盤の詳細を知らない

### infrastructure/auth

- header / token / JWT の技術的な解釈を担当する
- 署名検証や claim 検証を行う

## 具体的な処理の流れ

### 1. mobile からの送信

mobile は backend API 呼び出し時に次のような header を送る。

```http
Authorization: Bearer <bearer-token>
```

### 2. handler が header を受け取る

handler は request から header を取得し、`LoginUserIDResolver` に委譲する。

概念上は次のような流れになる。

```go
loginUserID, err := loginUserIDResolver.Resolve(req.Header())
```

### 3. resolver が login user id を解決する

JWT 実装では次の順で処理する。

1. `Authorization` header から Bearer token を切り出す
2. token が JWT 形式か確認する
3. 署名を検証する
4. `iss` / `aud` などの claim を検証する
5. `sub` を login user id として返す

### 4. handler がレスポンス向け情報を構築する

たとえば `GetUserProfile` では、

- request の `user_id`
- resolved された `loginUserID`

を比較して `is_login_user` を構築する。

## JWT 実装と stub 実装

`LoginUserIDResolver` には複数の実装がありうる。

### JWTVerifier

- 本番寄りの実装
- Bearer token を JWT として検証する
- `sub` から login user id を返す

### StubLoginUserIDResolver

- local/dev 向けの簡易実装
- 固定の user id を返す
- 認証基盤が未整備でも handler/usecase の開発を進められる

## route での切り替え

`route.go` では `LoginUserIDResolver` の具体実装を選んで注入する。

- JWT verifier の設定が揃っている場合
  - `JWTVerifier` を使う
- 揃っていない場合
  - `StubLoginUserIDResolver` を使う

これは DI の配線であり、handler 自体は具体実装を知らない。

## 注意点

- token 検証の責務を domain に入れない
- `usecase` 以降で header や token を直接扱わない
- stub fallback は local/dev では便利だが、本番で意図せず使われないよう運用条件は明確にする

## 将来の拡張候補

- Cognito / JWKS / RS256 を使った verifier への切り替え
- 認証基盤を別サービスへ切り出した場合の introspection / JWKS 利用
- resolver の環境別切り替えを `route.go` から config 層へ整理
- `GetUserProfile` 以外の handler でも同じ resolver を使う共通化

## 関連ドキュメント

- target architecture は `backend/docs/auth/authenticated-user-resolver-design.md` を参照する
