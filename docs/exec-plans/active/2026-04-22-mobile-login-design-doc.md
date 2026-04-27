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
- 今回の subissue: `#202 [DESIGN] ログイン画面デザインドック作成`
- 後続 subissue（本 exec の対象外、design doc を前提に進む）
  - `#203 [FEATURE] ログイン画面ドメインモデルの作成`
  - `#204 [FEATURE] ログイン画面リポジトリクラス実装`
  - `#205 [FEATURE] ログイン画面UI繋ぎ込み`

## 子 task 分解（2026-04-27 更新）

親 issue `#147` の目的は、MVP のログイン画面を mobile 側で実装し、未ログインユーザーが認証導線へ入り、認証成功後にアプリ内の認証後導線へ進める状態にすること。
画面仕様と mobile 側の責務境界は `mobile/docs/design-doc/login.md` を正とし、認証フロー本体は wiki「モバイルアプリ認証仕様書 (AWS Cognito PKCE フロー)」を正本とする。

### 子 task 一覧

| 子 task | 対応 issue | 主 scope | 背景と目的 | 対象範囲 | スコープ外 | 完了条件 | 想定 branch | 想定検証 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Design doc | `#202`（closed） | `mobile` docs | 後続実装が同じ画面状態、backend 依存、実装境界を参照できるようにする | `mobile/docs/design-doc/login.md`、`mobile/docs/README.md`、本 exec plan | code 実装、subissue 追加、PR 作成 | design doc に必須章、backend 依存、テスト観点、未確定事項が揃う | `202-mobile-login-design-doc` | docs review |
| Visual UI base | `#151`（closed） | `mobile` UI | Figma に近いログイン画面の見た目を先行実装する | `mobile/lib/presentation/pages/login/ui/login_page.dart` など既存 UI | 認証 repository / session / AuthGate 接続 | ログイン画面の表示と mock navigation が成立する | `151-mobile-login-ui` | `make test ENV=mock` |
| Domain / contract | `#203`（open） | `mobile` domain | Data / Presentation が共有する login domain model と repository / usecase contract を先に固定する | `mobile/lib/domain/model/`、`mobile/lib/domain/repository_interface/`、`mobile/lib/domain/usecase/`、必要な generated source | Connect 実装、secure storage 実装、native callback 設定、UI 接続 | `LoginSession`、login 完了 result、`AuthRepository` interface、必要な usecase provider が定義される | `203-mobile-login-domain-models` | `make build-runner`、`make format-check`、`make analyze`、domain/usecase test |
| Auth foundation | `#104`（open、要再スコープ） | `mobile` foundation | Cognito + PKCE の mobile 実装前提となる環境設定、web auth dependency、native callback 受け口を用意する | `mobile/pubspec.yaml`、`mobile/pubspec.lock`、`mobile/docs/reference/packages.md`、`mobile/lib/core/config/app_config.dart`、`mobile/dart_defines/*.json`、iOS / Android callback 設定 | AuthRepository 本体、token exchange、UI state 接続、backend 実装 | non-mock の `AUTH_REDIRECT_URI` validation、mock 除外、`flutter_web_auth_2` 追加、callback scheme 設定が揃う | `104-mobile-login-auth-foundation` | `make format-check`、`make analyze`、`make test ENV=mock` |
| Data / repository | `#204`（open） | `mobile` data | `IdentityService.StartLogin` / `SyncIdentity`、Cognito `/oauth2/token`、secure session を Domain contract の背後に閉じ込める | `mobile/lib/data/service/`、`mobile/lib/data/repository_impl/`、`mobile/lib/data/service/local_storage/`、`mobile/lib/data/service/connect/`、`mobile/lib/di/`、repository impl / fake / tests | UI state、router 初期 route 差し替え、backend / proto 編集 | `IdentityApiService`、`AuthRepository` impl、secure session store、pending login transaction、token refresh、bearer token 解決が揃う | `204-mobile-login-auth-repository` | `make build-runner`、`make format-check`、`make analyze`、`make test ENV=mock`、repository / service test |
| UI state wiring | `#205`（open） | `mobile` presentation | design doc の `AuthGate` / `LoginPage` 状態を repository / usecase と接続し、実ログイン導線へ差し替える | `mobile/lib/presentation/pages/login/`、`mobile/lib/presentation/pages/auth_gate/`、`mobile/lib/core/routing/`、`mobile/lib/presentation/shared/login_account_info/`、widget / controller tests | Data 層 contract 変更、native callback 基盤追加、backend 実装 | `AuthGate` が初期 route になり、session restore / refresh / login / failure が UI 状態として表現される。成功時に認証後導線へ遷移する | `205-mobile-login-ui-wiring` | `make build-runner`、`make format-check`、`make analyze`、`make test ENV=mock`、widget / controller test |

### 既存 subissue との対応関係と不足分

| 分解結果 | 既存 subissue | 判断 |
| --- | --- | --- |
| Design doc | `#202` | 対応済み。closed のため新規作成しない |
| Visual UI base | `#151` | 対応済み。closed だが実認証接続は `#205` で扱う |
| Domain / contract | `#203` | 対応あり。新規作成しない |
| Auth foundation | `#104` | 対応あり。ただし本文は Perman 認証前提のため、Cognito + PKCE mobile foundation として再スコープして扱う |
| Data / repository | `#204` | 対応あり。新規作成しない |
| UI state wiring | `#205` | 対応あり。新規作成しない |

不足 subissue は現時点では作らない。
ただし `#104` を再スコープせずに使えない場合だけ、`[mobile] ログイン認証 callback / AppConfig / native setup` の新規 subissue が必要。

### 依存 DAG

```text
#202 design doc [done]
├─ #203 domain / repository contract
└─ #104 auth foundation / native callback setup

#203 + #104 + proto 契約差分の解消または明示
└─ #204 data / repository / session implementation
   └─ #205 UI state wiring / AuthGate / router

#151 visual UI [done] は #205 の再利用元
```

### 並列実装できる組み合わせ

- `#203` と `#104` は並列実装できる。`#203` は domain contract、`#104` は config / dependency / native callback が主対象で、同じ source file を継続編集しない。
- `#204` は `#203` と `#104` の後に行う。repository interface、redirect config、`flutter_web_auth_2`、native callback scheme に依存する。
- `#205` は `#204` の後に行う。UI state と router は `AuthRepository` / usecase / session state の contract に依存する。

### merge 順

1. `#202` Design doc（完了済み）
2. `#203` Domain / contract と `#104` Auth foundation（任意順、または並列）
3. proto / design doc / backend plan の契約差分を解消、または mobile 実装上の前提として明示
4. `#204` Data / repository
5. `#205` UI state wiring
6. `#147` の close 判定

### 子 task ごとの検証観点

- `#203`: API 契約モデルを Domain / Presentation に漏らしていないこと。`LoginSession` が `accessToken`、`refreshToken`、`accessTokenExpiresAt`、`tokenEndpoint`、`clientId`、`userId` を表現できること。`isNewUser` を永続 session ではなく login 完了 result として扱うこと。
- `#104`: non-mock で `AUTH_REDIRECT_URI` 未設定時に `AppConfig.validate()` が失敗すること。mock では `AUTH_REDIRECT_URI` が不要であること。production は `meshica://auth/callback`、dev / staging は `meshica-dev://auth/callback` を使うこと。iOS / Android の callback scheme が一致すること。
- `#204`: `StartLogin` request に `email` のみを渡し、PKCE / redirect / state を request body に含めないこと。`state` と `code_verifier` を pending login transaction として `SecureStorage` に保存し、完了 / キャンセル / 失敗時に削除すること。Cognito token response と `SyncIdentityResponse` から `LoginSession` と login 完了 result を組み立てること。期限切れ access token を bearer header に付けないこと。
- `#205`: `AuthGate` が session restore / refresh / unauthenticated / failure を表現できること。`LoginPage` が `idle` / `validating` / `starting` / `redirecting` / `completing` / `success` / `failure` を表現できること。失敗理由を UI に詳細出し分けしないこと。成功後に `LoginPage` / `AuthGate` を back stack に残さないこと。

### 未確定事項と他領域依存

- ローカル `wiki/` が見つからない場合、認証フロー正本を repository 内で直接検証できない。wiki が利用できない環境ではユーザー確認が必要。
- `mobile/docs/design-doc/login.md` は `StartLoginResponse.authorization_url` のみを前提にしているが、現時点の `proto/public/auth/v1/identity.proto` と mobile generated code は `token_endpoint` / `client_id` も持つ。この差分は `#204` 着手前に proto / backend plan / design doc のいずれを正とするか明示する。
- `docs/MVP_SCOPE.md` と `docs/product-specs/mvp-core-flows.md` の「メールアドレスとパスワードでログイン」は、Cognito Hosted UI 方針と表現がずれている。shared docs 更新は本分解では新規 subissue 化せず、必要なら別 repo task として扱う。
- `backend/docs/design-doc/start-login.md` と backend exec plan には、PKCE challenge を `StartLogin` request に含める古い前提が残っている箇所がある。mobile 単一領域 task では backend を編集せず、`#204` 前に契約差分として確認する。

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
- 2026-04-27: 親 issue `#147` の既存 subissue を前提に、`#202` / `#151` / `#203` / `#104` / `#204` / `#205` の対応関係、依存 DAG、並列実装可否、merge 順、branch 案、検証観点を本 exec plan に追記した。新規 subissue は現時点では作らず、`#104` を Cognito + PKCE mobile foundation として再スコープする前提にした
