# 実行計画: mobile ログイン画面デザインドック

## 目的

親 issue `#147` のログイン画面タスクに対し、subissue `#202` のデザインドック作成を進める。
後続の `#203`（DomainModel）、`#204`（Repository / ApiService）、`#205`（UI 繋ぎ込み）が同じ前提で進められる状態を先に作る。

design doc: `../../../mobile/docs/design-doc/login.md`
仕様の正本: wiki「モバイルアプリ認証仕様書 (AWS Cognito PKCE フロー)」（AWS Cognito + PKCE + BE による IdP Discovery）

## 対象範囲

- `mobile/docs/design-doc/login.md` を新規追加する
- `mobile/docs/README.md` の design doc 一覧を更新する
- backend 契約は PR #304 反映後の `proto/public/auth/v1/identity.proto` を参照し、依存関係と wiki とのギャップだけを文書化する

## スコープ外

- commit、push、PR 作成
- 子 task の新規分解（`#203` `#204` `#205` は既に存在する）
- `AuthRepository` や `IdentityApiService` などの実装追加
- Cognito `/oauth2/token` 呼び出しや PKCE util などの Data 層実装
- 既存 `mobile/lib/presentation/pages/login/ui/login_page.dart` のコード変更
- 旧 `mobile/lib/pages/login_page.dart` の撤去
- router の差し替え
- proto / backend / ml 配下の変更
- Cognito 側の app client / redirect URI / User Pool 設定変更
- wiki ページ自体の更新

## 前提

- 認証フロー本体の正本は wiki「モバイルアプリ認証仕様書 (AWS Cognito PKCE フロー)」とする。Cognito 採用版のフロー（User / App / BE / Browser / Cognito）を主として採用する
- wiki の `identity_provider` による外部 IdP 指定や `StartLoginResponse` の `oneof next_action` 化は将来拡張であり、本 design doc のスコープ外とする
- Refresh Token を使った Access Token 自動更新とアプリ再起動後の自動ログインは、本 design doc の範囲に含める
- `docs/MVP_SCOPE.md` および `docs/product-specs/mvp-core-flows.md` は「メールアドレスとパスワードでログインできる」と記載しており、wiki 記載の Cognito Hosted UI フローと形式が異なる。仕様の正本は wiki とし、MVP_SCOPE / product-specs の表現更新は本 exec plan のスコープ外（後続の shared docs 更新タスクに回す）
- 既存 UI (`mobile/lib/presentation/pages/login/ui/login_page.dart`) は見た目優先のモックで、入力項目・状態・遷移は design doc に合わせて再設計対象とする（ユーザー承認済み）
- Access Token を bearer token として付与する経路は既に `mobile/lib/data/service/connect/transport.dart` の `bearerToken` 解決経路に存在する
- `IdentityService` の Connect / Protobuf 生成物は既に `mobile/lib/data/service/connect/generated/public/auth/v1/` 配下に存在する。新しい `StartLoginRequest` は `email` のみを持ち、`StartLoginResponse` は `authorization_url` のみを返す。`token_endpoint` / `client_id` は mobile が `authorization_url` から導出する

## wiki で確定した事項（design doc に反映済み）

- 認証フロー方式: AWS Cognito + PKCE + BE の IdP Discovery
- パスワード入力 UI: mobile 側に持たず、Cognito Hosted UI に委ねる
- 認可 URL パラメータ: server は IdP Discovery 結果を含む `authorization_url` を返す。mobile は browser 起動直前に `code_challenge`、`code_challenge_method=S256`、`redirect_uri`、`state` を付与する。`scope` は mobile では付与しない
- `IdentityService` は `StartLogin` と `SyncIdentity` の 2 RPC 構成に整理する。`CompleteLogin` は使わない
- `StartLoginRequest` は `email` のみを送る。PKCE / redirect / state は request body に含めない
- `StartLoginResponse` は `authorization_url` を返す
- dev の `redirect_uri`: `meshica-dev://auth/callback`
- production の `redirect_uri`: `meshica://auth/callback`
- production の Cognito Hosted UI logout 後戻り先: `meshica://auth/logout`
- staging の `redirect_uri`: `meshica-dev://auth/callback`
- staging の Cognito Hosted UI logout 後戻り先: `meshica-dev://auth/logout`
- `redirect_uri` は dart-define の `AUTH_REDIRECT_URI` で管理し、`AppConfig.authRedirectUri` は `String` として公開する。dev / staging は `meshica-dev://auth/callback`、production は `meshica://auth/callback` を使う。mock は認証を skip するため不要とし、non-mock では未設定を `AppConfig.validate()` で起動時エラーにする
- `flutter_web_auth_2.callbackUrlScheme` は別 dart-define を作らず、`Uri.parse(AppConfig.authRedirectUri).scheme` から導出する
- 認可画面の開き方: iOS は `ASWebAuthenticationSession`、Android は Custom Tabs（in-app webview は使わない）
- トークン交換先: mobile が `StartLoginResponse.authorization_url` の Cognito origin と `/oauth2/authorize` path から導出した `/oauth2/token`。authorization code、`code_verifier`、`client_id` を直接送り、Access Token / ID Token / Refresh Token / `expires_in` を受け取る
- Cognito 側 client 設定: パブリッククライアント、client secret は生成しない
- backend API に送る bearer token は Cognito の Access Token とする。backend 独自 session token は発行しない
- `SyncIdentity` は empty body で呼び、Authorization header に `Bearer <Access Token>` を付ける
- backend は Cognito JWKS で Access Token を検証し、token の `sub` を `users.auth_id` に紐づける。初回なら user を作成し、`is_new_user = true` を返す
- Access Token と Refresh Token の保存先: Keychain / Keystore（平文で保存しない）
- Access Token 期限は Cognito token response の `expires_in` から mobile 側で算出する
- `token_endpoint` と `client_id` は `authorization_url` から導出し、Refresh Token grant に必要な session metadata として保持する
- 初期 route に `AuthGate` を置き、保存済み session の復元、期限内 token の利用、必要時の refresh、未ログイン時の `LoginPage` 遷移を担当させる
- `code_challenge` / `code_challenge_method` / `redirect_uri` / `state` は mobile client が生成または解決し、`StartLoginResponse.authorization_url` を開く直前に query parameter として付与する。callback の `state` 検証も mobile client が担当し、照合後は `code_verifier` と一緒に破棄する
- 生成した `state` と `code_verifier` は pending login transaction として `SecureStorage` に保存する。永続 `LoginSession` には含めず、login 完了 / キャンセル / `state` 不一致 / token exchange 失敗 / `SyncIdentity` 失敗のいずれでも削除する
- `oauth2.AuthorizationCodeGrant` は PKCE query parameter 生成、`state` 検証、token exchange に使う。browser で開く URL は IdP Discovery 結果を含む server 返却 URLを維持し、`oauth2` が生成した mobile-owned query parameter を merge する

## issue 対応範囲

- 親 issue: `#147 [TASK] ログイン画面`（MVP milestone, label `Native`）
- 完了済み subissue:
  - `#202 [DESIGN] ログイン画面デザインドック作成`（PR #258 merged）
  - `#151 [FEATURE] ログイン画面UI実装`（PR #173 merged。現状は見た目優先の既存 UI として扱い、今回の実装 DAG には含めない）
- 後続 subissue（design doc を前提に実装する）:
  - `#203 [FEATURE] ログイン画面ドメインモデルの作成`
  - `#204 [FEATURE] ログイン画面リポジトリクラス実装`
  - `#205 [FEATURE] ログイン画面UI繋ぎ込み`
- 既存 broad subissue:
  - `#104 [TASK] 認証周りの実装` は独立した実装 branch を切らず、`#204` と `#205` で満たす上位 tracker として扱う。本文の `Perman認証` は現在の Cognito + PKCE 方針とずれており、`BE 連携 / token 周り` は `#204`、ログイン完了導線は `#205` に含める

## 実装 task 再分解（2026-04-27）

### `#203 [FEATURE] ログイン画面ドメインモデルの作成`

- 主 scope: `mobile/domain/model`
- 目的: `LoginSession`、`PendingLoginTransaction`、`LoginResult`、`AuthIdentity` など、UI と Data 層が共有する認証 DomainModel を作る
- 対象範囲:
  - access token / refresh token / access token expiry / token endpoint / client id / user id を表現する session model
  - pending login transaction として `state` / `code_verifier` を表現する model
  - `SyncIdentity` 後の `identity` と `is_new_user` を表す login 完了結果
- スコープ外:
  - `IdentityService` 呼び出し、Cognito `/oauth2/token` 呼び出し、SecureStorage、PKCE / `state` 生成、UI state
- 依存先: `#202`
- 対応する既存 subissue: `#203`
- 想定 branch: `203-feature-mobile-login-domain-model`
- 想定検証コマンド: `make build-runner`、`make verify ENV=mock`
- 完了条件:
  - `mobile/docs/design-doc/login.md` の DomainModel 方針と整合する immutable model が揃う
  - 生成物が必要な model は source と同じ PR に含める
  - Data / Presentation が API 契約型を直接扱わずに済む最低限の domain 境界ができている

### `#204 [FEATURE] ログイン画面リポジトリクラス実装`

- 主 scope: `mobile/domain/repository_interface`、`mobile/domain/usecase`、`mobile/data`、`mobile/di`、必要な `transport.dart`
- 目的: 認証のベース周りを `#204` に集約し、UI が依存できる repository / usecase / data 実装を作る
- 対象範囲:
  - `AuthRepository` interface と実装
  - login / callback completion / session restore / token refresh / logout 相当の UseCase
  - `IdentityApiService` による `StartLogin` / `SyncIdentity` 呼び出し
  - `StartLoginRequest.email` のみを送り、PKCE / redirect / `state` を request body に含めない実装
  - Cognito `/oauth2/token` への authorization code grant と refresh token grant
  - `authorization_url` からの token endpoint / client id 導出
  - PKCE `code_verifier`、OAuth `state` の生成・保持・照合、callback URL parse
  - `StartLoginResponse.authorization_url` への `code_challenge` / `code_challenge_method` / `redirect_uri` / `state` merge
  - Access Token / Refresh Token / session metadata / pending login transaction の SecureStorage store
  - `ensureValidAccessToken()` を通じた bearer token 解決と `mobile/lib/data/service/connect/transport.dart` への接続
  - fake repository と `di/mock_overrides.dart` / production override の更新
  - 必要なら `flutter_web_auth_2` の direct dependency 追加と `mobile/docs/reference/packages.md` 同期
- スコープ外:
  - `LoginPage` の画面状態、`AuthGate` UI、routing、認証後画面の分岐確定
- 依存先: `#203`
- 対応する既存 subissue: `#204`。`#104` の `BE 連携 / token 周り` も本 task で満たす
- 想定 branch: `204-feature-mobile-login-auth-repository`
- 想定検証コマンド: `make build-runner`、`make verify ENV=mock`
- 完了条件:
  - `StartLogin` / `SyncIdentity` / Cognito token exchange / refresh / session restore が repository 境界で扱える
  - pending login transaction が login 完了 / キャンセル / `state` 不一致 / token exchange 失敗 / `SyncIdentity` 失敗で削除される
  - UI 層が PKCE / `state` / token storage / generated API 型を直接扱わない
  - fake repository により mock build でログイン導線の確認ができる

### `#205 [FEATURE] ログイン画面UI繋ぎ込み`

- 主 scope: `mobile/presentation`、`mobile/core/routing`
- 目的: `#204` の認証基盤を `LoginPage` / `AuthGate` / routing に接続する
- 対象範囲:
  - `LoginPage` state / controller / action provider
  - `idle` / `validating` / `starting` / `redirecting` / `completing` / `success` / `failure` の UI 表現
  - email validation、CTA 二重押下防止、入力値保持、統一 failure 表示
  - `AuthGate` による session restore / refresh / unauthenticated 分岐
  - typed route への接続と認証後導線への遷移
  - 既存 `mobile/lib/presentation/pages/login/ui/login_page.dart` の再設計
  - 旧 `mobile/lib/pages/login_page.dart` の撤去または撤去判断の明示
- スコープ外:
  - Repository / Data 層の実装、Cognito token exchange の詳細、backend / ml の変更
- 依存先: `#203`、`#204`
- 対応する既存 subissue: `#205`。`#104` の「ログインができる」完了条件の UI 側を本 task で満たす
- 想定 branch: `205-feature-mobile-login-ui-connect`
- 想定検証コマンド: `make build-runner`、`make verify ENV=mock`
- 完了条件:
  - design doc の `LoginPage` / `AuthGate` 状態が UI と controller で表現されている
  - View が repository / generated API 型を直接扱わず、UseCase / Controller 経由で操作する
  - 失敗理由を詳細に出し分けず、再試行可能な統一 failure として表示する
  - 認証成功後に `LoginPage` を back stack に残さない導線になっている

### `#104 [TASK] 認証周りの実装` の扱い

- `#104` は既存の broad subissue として残すが、独立した実装 branch / PR は作らない
- `#104` 本文の `Perman認証` は現在の design doc の Cognito + PKCE 方針とずれているため、実装正本にはしない
- `#204` と `#205` が merge され、ログイン導線が成立した時点で `#104` を close するか、本文を tracker として更新するかを判断する

## 依存 DAG / 並列化 / merge 順

- 依存 DAG: `#202` -> `#203` -> `#204` -> `#205`
- `#104` は `#204/#205` の tracker 扱いであり、実装 DAG の node にはしない
- 並列実装: 不可。`#203` の model が `#204` の repository contract の前提になり、`#204` が `#205` の UI state / routing の前提になる
- merge 順:
  1. `#203`
  2. `#204`
  3. `#205`
  4. `#104` は `#204/#205` 完了後に tracker として close / 更新判断
  5. `#147` は全体完了後に close 判断
- stacked PR にする場合:
  - `#203` は `develop` base
  - `#204` は `#203` branch base（`#203` merge 後に着手するなら `develop` base）
  - `#205` は `#204` branch base（`#204` merge 後に着手するなら `develop` base）
- 不足 subissue: なし。新規 issue 作成は不要

## 実施ステップ

1. 親 issue、mobile docs、proto、既存 login 実装、MVP_SCOPE、product-specs、wiki「モバイルアプリ認証仕様書 (AWS Cognito PKCE フロー)」を確認し、現状の齟齬を洗い出す
2. wiki の記述と PR #304 反映後の proto / 既存 UI / MVP_SCOPE の差分を整理する
3. design doc の責務（画面、状態、ドメイン、backend 依存、実装境界、テスト観点）と exec plan の責務（進捗、未確定、手順、ギャップ）を切り分ける
4. `mobile/docs/design-doc/login.md` を追加する（必須章 + 実装方針・未確定事項などの任意章）
5. 本 exec plan に wiki で確定した事項、残っている未確定事項、proto / wiki ギャップを集約する
6. `mobile/docs/README.md` の「機能ごとの design doc」一覧と「置くべき内容（ステータス）」表を更新し、docs 入口から辿れるようにする
7. design doc と exec plan に相互参照リンクを張る

## 検証観点

- `mobile/docs/design-doc/login.md` に必須章（`6. 画面一覧` / `7. ユーザージャーニー` / `8. 画面・状態` / `10. backend への依存` / `12. テスト観点`）が揃っていること
- design doc の認証フロー記述が wiki「モバイルアプリ認証仕様書 (AWS Cognito PKCE フロー)」のシーケンスと整合していること
- `LoginPage` の状態が `idle` / `validating` / `starting` / `redirecting` / `completing` / `success` / `failure` で網羅されていること
- 失敗時の UI 挙動が `docs/SECURITY.md` の「過剰な情報を返さない」方針と整合していること
- backend 依存として `IdentityService.StartLogin` / `SyncIdentity` の具体 field と Cognito `/oauth2/token` への依存が列挙されていること
- `access_token` と `refresh_token` の保持先が Keychain / Keystore ベースの `SecureStorage` と明記されていること
- システムブラウザの方式（`ASWebAuthenticationSession` / Custom Tabs）が明記され、in-app webview を使わない方針が書かれていること
- wiki と proto / PR #304 のギャップ（PKCE / redirect / state は proto field ではなく mobile-managed query parameter として扱うこと、ローカル proto の反映状態）が本 exec plan に記録されていること
- `mobile/docs/README.md` から新 design doc に辿れること
- design doc と本 exec plan が相互参照していること
- 既存実装 (`mobile/lib/presentation/pages/login/ui/login_page.dart`, `mobile/lib/pages/login_page.dart`) に本 skill の範囲では手を入れていないこと

## 未確定事項

### proto と wiki / PR #304 のギャップ

- `CompleteLogin` を廃止し `SyncIdentity` へ置き換える方針は PR #304 で整理済み。ローカル checkout の `proto/public/auth/v1/identity.proto` が旧定義のままなら、実装前に proto 反映と generated code 再生成を行う
- 新しい `StartLoginRequest` は `email` のみを持つ。ローカル checkout の `proto/public/auth/v1/identity.proto` が `pkce_code_challenge` / `pkce_code_challenge_method` を持つ旧定義のままなら、実装前に proto 反映と generated code 再生成を行う
- `StartLoginRequest` / `StartLoginResponse` に PKCE / redirect / state の専用 field は無い。wiki 更新により、これらは mobile client が生成または解決し、`StartLoginResponse.authorization_url` を開く直前に query parameter として付与し、callback で `state` を照合する方針に確定した。`scope` は mobile では付与しない
- `StartLoginResponse` は `authorization_url` のみを返す方針に確定した。mobile は token endpoint / client id を `authorization_url` から導出し、session metadata として保持する
- authorization code の callback 受領仕様（どの field 名で mobile に戻るか、エラーケースのパラメータ）と mobile 側の parse 仕様

### mobile 側の設計未確定

- production の `meshica://auth/callback` / `meshica://auth/logout` と staging の `meshica-dev://auth/callback` / `meshica-dev://auth/logout` を受けるための iOS `CFBundleURLTypes` と Android `intent-filter` の実装詳細
- `is_new_user` を login 完了結果としてどの後続導線（ホーム / 初回プロフィール / オンボーディング）に接続するか
- `user_id` の保持先（`PreferencesStorage` とするか、`SecureStorage` に寄せるか）の最終確定
- email 形式バリデーションの正本（現 UI の `@cyberagent.` 部分一致は暫定、wiki では mobile 側フォーマットチェックの明示指定は無い）

### スコープ判断が残るもの

- MVP_SCOPE / product-specs の「メールアドレスとパスワードでログイン」記述を、wiki に合わせて表現更新するか（別 subissue / 別タスク判断）

### 実装運用

- 既存 `mobile/lib/presentation/pages/login/ui/login_page.dart` の再設計で埋めるレイアウト差分（Figma 照合待ち）
- 旧 `mobile/lib/pages/login_page.dart` の撤去タイミング（`#205` 完了と同時に行うか、別 subissue を切るか）
- login 関連 analytics event の定義（`mobile/docs/reference/analytics.md` のステータスに依存）
- `oauth2` は `pubspec.yaml` と `mobile/docs/reference/packages.md` に追記済み。`flutter_web_auth_2` は実装着手時に direct dependency として追加する

## 進捗メモ

- 2026-04-22: 本 exec plan と `mobile/docs/design-doc/login.md` を初版追加し、`#202` の docs 側成果物を揃えた
- 2026-04-22: 当時の wiki 認証仕様を確認し、design doc と本 exec plan に反映。Cognito + PKCE + IdP Discovery フロー、システムブラウザ方針、Keychain / Keystore 保存方針、scope / `code_challenge_method=S256` / パブリッククライアント設定などを確定事項として design doc 側に取り込み、proto と wiki のギャップを本 exec plan に集約した
- 2026-04-24: Flutter project 用の Cognito callback / sign-out URL を production は `meshica://auth/callback` / `meshica://auth/logout`、staging は `meshica-dev://auth/callback` / `meshica-dev://auth/logout` に確定し、design doc に反映した
- 2026-04-24: wiki「モバイルアプリ認証仕様書 (AWS Cognito PKCE フロー)」と PR #304 を確認し、`CompleteLogin` 廃止、`SyncIdentity` 追加、Access Token を backend API bearer token とする方針、`is_new_user` 返却を design doc と本 exec plan に反映した
- 2026-04-24: 当時の `StartLoginResponse` が `authorization_url` / `token_endpoint` / `client_id` を返す方針、初期 route に `AuthGate` を置く方針、Refresh Token による永続ログインと期限前 refresh を design doc と本 exec plan に反映した（2026-04-27 に `authorization_url` のみへ更新）
- 2026-04-27: wiki の RFC 8252 / mobile client managed `state` 方針を反映し、`state` は mobile が生成して `authorization_url` に後付けし、callback で照合後に `code_verifier` と一緒に破棄する設計へ更新した。token exchange と `state` 検証には `oauth2` package を使う方針にした
- 2026-04-27: `oauth2: 2.0.5` を mobile の direct dependency として追加し、`pubspec.lock` と `mobile/docs/reference/packages.md` を同期した
- 2026-04-27: 新しい proto / wiki 方針に合わせ、`StartLoginRequest` は `email` のみ、`code_challenge` / `code_challenge_method` / `redirect_uri` / `state` は mobile が `authorization_url` に後付けする設計へ更新した。`scope` は mobile では付与しない。`redirect_uri` は dart-define の `AUTH_REDIRECT_URI` で管理し、dev / staging は `meshica-dev://auth/callback`、production は `meshica://auth/callback` を使う
- 2026-04-27: 生成した `state` は `code_verifier` と同じ pending login transaction として `SecureStorage` に保存し、login 完了や失敗時に削除する方針を design doc に明記した
- 2026-04-27: `AUTH_REDIRECT_URI` は `AppConfig.authRedirectUri` から `String` で公開し、利用側で `Uri` に変換する方針に確定した。`flutter_web_auth_2.callbackUrlScheme` は `AUTH_REDIRECT_URI` の scheme から導出し、mock は認証 skip のため `AUTH_REDIRECT_URI` 不要、non-mock は未設定を validate error にする
- 2026-04-27: 実装 task を再分解し、認証ベース周りは `#204` に集約、UI 接続は `#205`、`#104` は独立実装 branch を持たない tracker 扱いとする方針を記録した
