# AuthenticatedUserResolver Design

この文書は、Bearer token から backend 内部の `user_id` を解決する認証主体解決フローの target architecture を整理する。

## 目的

- token 検証と `user_id` 解決の責務を分離する
- `handler` が認証処理の詳細を持ちすぎないようにする
- `user` / `matchmaking` / `interaction` で共通利用できる認証主体解決境界を定義する

## 扱うフロー

認証主体解決は次の 3 段階で行う。

1. token の署名と claim を検証する
2. 検証済み token から外部 identifier を取り出す
3. 外部 identifier から backend 内部の `user_id` を解決する

この 3 段階を handler ごとに分解して持たせず、`AuthenticatedUserResolver` を入口にしてまとめて実行する。

## 依存関係

```text
AuthenticatedUserResolver
  ├─ TokenVerifier
  └─ VerifiedTokenUserResolver
       ├─ IDExtractor
       └─ UserIdResolver
```

責務は次の通り。

- `AuthenticatedUserResolver`
  - request header を受け取る
  - `TokenVerifier` で token を検証する
  - `VerifiedTokenUserResolver` で検証済み token から内部 `user_id` を解決する
  - handler が使える `user_id` を返す

- `TokenVerifier`
  - `Authorization` header から token を取り出す
  - token の署名を検証する
  - `iss` / `aud` のような claim を検証する
  - 検証済み token を返す
  - Cognito 前提では OIDC discovery と JWKS を使って Access Token を検証する

- `VerifiedTokenUserResolver`
  - 検証済み token を受け取る
  - `IDExtractor` で外部 identifier を取り出す
  - `UserIdResolver` で内部 `user_id` を解決する

- `IDExtractor`
  - 検証済み token から `sub` などの外部 identifier を取り出す
  - 外部 identifier の意味づけは token 発行元の契約に従う

- `UserIdResolver`
  - 外部 identifier を backend の `users.id` に対応づける
  - 典型的には `users.auth_id` の lookup を行う

## レイヤ配置

この repo のレイヤルールでは、interface は `handler` 側、具体実装は `infrastructure` 側に置く。

- handler-facing interface package
  - `backend/src/handler/auth/`
  - package 名は `authhandler` とする
  - 初期配置:
    - `backend/src/handler/auth/authenticated_user_resolver.go`
    - `backend/src/handler/auth/token_verifier.go`
    - `backend/src/handler/auth/verified_token_user_resolver.go`
    - `backend/src/handler/auth/id_extractor.go`
    - `backend/src/handler/auth/user_id_resolver.go`

- concrete implementation
  - `backend/src/infrastructure/auth/...`
  - `backend/src/infrastructure/community/...`

理由は、この責務が domain の業務ルールではなく、外部認証入力を handler が使える内部 `user_id` に変換する adapter 境界だからである。

`handler` 直下ではなく `handler/auth` にまとめる理由は、認証主体解決の interface 群を 1 つの文脈として扱い、他の handler file と分離して見通しを保つためである。

## handler の責務

`handler` は次だけを担当する。

- request header を `AuthenticatedUserResolver` に渡す
- 未認証や不正 token を transport error に変換する
- 解決済み `user_id` を usecase に渡す

`handler` は token の署名検証、identifier 抽出、`user_id` lookup の詳細を持たない。

## usecase / domain の責務

- `usecase` は解決済みの `user_id` を受け取ってアプリケーションロジックを実行する
- `domain` は token、header、JWT claim、外部 identifier の知識を持たない

## 想定インターフェース

概念上は次のような interface を想定する。

```go
type AuthenticatedUserResolver interface {
    Resolve(ctx context.Context, header http.Header) (communitymodel.UserID, error)
}

type TokenVerifier interface {
    Verify(ctx context.Context, header http.Header) (VerifiedToken, error)
}

type VerifiedTokenUserResolver interface {
    ResolveUserID(ctx context.Context, token VerifiedToken) (communitymodel.UserID, error)
}

type IDExtractor interface {
    ExtractID(token VerifiedToken) (string, error)
}

type UserIdResolver interface {
    ResolveUserID(ctx context.Context, externalID string) (communitymodel.UserID, error)
}
```

`VerifiedToken` の具体的な表現は implementation 側で決めるが、少なくとも「署名と claim 検証を通過した token」であることを保証する。

## 現在の実装状況

- `backend/src/handler/auth/` に interface の置き場は作成済み
- `backend/src/infrastructure/auth/` に Cognito ベースの `TokenVerifier` 実装を追加済み
- `backend/src/route/route.go` では `AUTH_API_AUTH_PROVIDER` で認証方式を明示選択する
  - `cognito`: Cognito verifier を使う
  - `stub`: 開発用 stub resolver を使う
- 既存 handler はまだ旧来の `LoginUserIDResolver` に依存している箇所がある
- 次の実装ステップでは `user` handler から順に `AuthenticatedUserResolver` へ移行する

## 期待する効果

- `handler` ごとの認証処理の重複を減らせる
- `IDExtractor` と `UserIdResolver` の対応関係を `VerifiedTokenUserResolver` に閉じ込められる
- token 発行元や claim 契約が変わっても、handler / usecase を最小変更で保てる
- `auth_id -> user_id` lookup にキャッシュを挟む場合も責務を局所化できる

## 注意点

- `AuthenticatedUserResolver` は認証済み主体の解決までを担当する
- 「その `user_id` が特定 resource を操作してよいか」という認可は usecase / domain で行う
- local/dev 用の stub 実装を入れる場合でも、production で意図せず fallback しない条件を明示する
