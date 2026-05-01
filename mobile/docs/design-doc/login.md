# ログイン画面（mobile 観点）

mobile 観点でログイン導線の画面、状態、backend 依存、実装境界を定義するドキュメントです。
共通テンプレートは `../reference/feature_template.md` を参照してください。
画面の細かな見た目は Figma と `../reference/DESIGN.md` を正とします。
認証フロー本体の仕様は wiki の「モバイルアプリ認証仕様書 (AWS Cognito PKCE フロー)」を正本とし、本 doc は mobile 観点の画面・状態・実装境界に絞って記述します。
wiki は RFC 8252 に従い、PKCE の `code_verifier` / `code_challenge`、OAuth `state`、`redirect_uri` の管理主体を mobile client と定義します。

## Status

- Status: `Draft`
- 関連 issue: 親 `#147`、本 design doc の subissue `#202`、後続 subissue `#203` `#204` `#205`
- 対応 exec plan: `../../../docs/exec-plans/active/2026-04-22-mobile-login-design-doc.md`
- 仕様の正本: wiki「モバイルアプリ認証仕様書 (AWS Cognito PKCE フロー)」（AWS Cognito + PKCE + BE による IdP Discovery）
- 進捗、未確定事項、実施手順は design doc に書かず exec plan を正とする

## 既存実装に関する前提

- 既存の `mobile/lib/presentation/pages/login/ui/login_page.dart` は見た目優先のモック実装であり、入力項目・状態・遷移は本 design doc に合わせて**再設計対象**とする
- 旧 placeholder `mobile/lib/pages/login_page.dart` は本 design doc が示す構成に移行し、最終的に撤去する（撤去タイミングの詳細は exec plan）
- 本 design doc はモックのレイアウト差分を決めるものではない。レイアウト詳細は Figma と `../reference/DESIGN.md` に委ねる

## 他 feature doc との責務分離

- 本 doc は「未ログインからセッション確立、認証後導線への遷移」までを担う
- wiki が認証フロー全体（User / App / BE / Browser / Cognito）の正本であり、本 doc は mobile アプリ (`App`) の責務範囲に絞って記述する
- `GetUserProfile` / `UpdateMyProfile` を前提に組まれた `design-doc/profile.md` は、本 doc が確立した Access Token（backend API への bearer token）と `user_id` が揃っていることを前提とする
- ホーム、マッチメイキング、チャットなど認証後の画面状態は本 doc のスコープ外

## 1. このタスクの目的

- MVP のログイン導線について、mobile 観点での画面、状態、backend 契約、境界を定義する
- wiki「モバイルアプリ認証仕様書 (AWS Cognito PKCE フロー)」の Cognito + PKCE + IdP Discovery フローに従い、mobile 側で必要な UI、認証 flow、token 保持、失敗分類を明文化する
- 後続の `#203`（DomainModel）、`#204`（Repository / ApiService）、`#205`（UI 繋ぎ込み）の前提を揃え、実装ブレを減らす

## 2. 今回の担当領域

- `mobile`

## 3. 今回編集してよい範囲

- `mobile/` 配下のみ
- 他領域への依存や要求は `mobile/docs/` または `docs/exec-plans/active/` に記録し、`backend/` `ml/` は直接編集しない

## 4. 参照する共通 docs

- `../../AGENTS.md`
- `../../ARCHITECTURE.md`
- wiki `モバイルアプリ認証仕様書 (AWS Cognito PKCE フロー)`（認証フロー本体の正本）
- `../../../docs/MVP_SCOPE.md`
- `../../../docs/product-specs/mvp-core-flows.md`
- `../../../docs/FRONTEND.md`
- `../../../docs/RELIABILITY.md`
- `../../../docs/SECURITY.md`
- `../reference/DESIGN.md`
- `../reference/local_storage.md`
- `../reference/exception_types.md`
- `../reference/riverpod_action_provider.md`
- `../../../proto/public/auth/v1/identity.proto`
- `oauth2` package の `AuthorizationCodeGrant`

## 5. 今回扱う機能範囲

- ログイン前のメールアドレス入力画面
- `IdentityService.StartLogin` による BE での IdP Discovery と Cognito 認可 URL の取得（request は `email` のみ）
- PKCE `code_verifier` と OAuth `state` の生成・一時保存
- `code_challenge` / `code_challenge_method` / `redirect_uri` / `state` を `StartLoginResponse.authorization_url` に付与する処理
- システムブラウザ（iOS: `ASWebAuthenticationSession` / Android: Custom Tabs）を介した Cognito Hosted UI への遷移と authorization code / `state` の受領
- `oauth2.AuthorizationCodeGrant` を使った `state` 検証と Cognito `/oauth2/token` エンドポイントへのトークン交換（PKCE 検証）
- `IdentityService.SyncIdentity` を介した Access Token の backend 検証と app user 同期
- Access Token（backend API への bearer token）、Refresh Token、Access Token 期限、`authorization_url` 由来の `token_endpoint` / `client_id`、`user_id` の mobile 側保持
- Refresh Token を使った Access Token の自動更新
- アプリ再起動後に保持済みセッションを復元する永続ログイン
- 初期 route の `AuthGate` によるログイン済み / 未ログイン判定
- ログイン成功後のホームまたは `is_new_user` に応じた初回導線への遷移
- ログイン中および失敗時の UI 状態

## 6. 画面一覧

- `AuthGate`
  - アプリの初期 route として表示され、保持済みセッションの有無と Access Token 期限を判定する
  - 有効な Access Token がある、または Refresh Token による更新に成功した場合は認証後導線へ進む
  - セッションが無い、または refresh 不可の場合は `LoginPage` へ進む
  - 判定中は短い loading / splash 相当の表示に留め、ログイン form は持たない
- `LoginPage`
  - 未ログイン状態の初期画面
  - メールアドレス入力欄、ログイン CTA、失敗時のエラー表示を持つ
  - システムブラウザ遷移前・戻り後の中間状態はすべて `LoginPage` 上で表現する
- Cognito Hosted UI（システムブラウザ）
  - mobile アプリの画面ではないが、遷移境界として本 doc で責務を区切る
  - iOS は `ASWebAuthenticationSession`、Android は Custom Tabs を使う（wiki 実装チェックリストに準拠）
  - in-app webview（`WebView`）は使わない

`AuthGate` はアプリ起動時の認証判定境界であり、ログイン操作中の中間 loading のためだけに別 Page は作らない。認証後の遷移先となる画面は本 doc の対象外。

## 7. ユーザージャーニー

wiki のシーケンスを mobile 観点に落としたもの。認証フロー本体の正本は wiki を参照する。

1. アプリを起動した未ログインユーザーは `AuthGate` の session 判定後に `LoginPage` を開く
2. メールアドレスを入力し、ログイン CTA を押す
3. mobile 側で形式バリデーションを行い、不正なら入力内容を保持したままエラーを表示する
4. バリデーション成功時、mobile は dart-define から `redirect_uri` を解決し、PKCE の `code_verifier` と OAuth `state` を生成する。`code_verifier` と `state` は pending login transaction として `SecureStorage` に一時保存する
5. mobile は `IdentityService.StartLogin` にメールアドレスのみを送り、BE がドメインから適切な Cognito User Pool / App Client / `identity_provider` を判別して `authorization_url` を返す
6. mobile は `oauth2.AuthorizationCodeGrant.getAuthorizationUrl()` で `code_challenge` / `code_challenge_method=S256` / `redirect_uri` / `state` を作り、server が返した `StartLoginResponse.authorization_url` にそれらの query parameter を付与する。`scope` は付与しない。付与後の認可 URL をシステムブラウザで開く
7. ユーザーが Cognito Hosted UI 上でパスワードや MFA を含む認証を完了する（この体験は Cognito 側が提供する）
8. Cognito は環境別に登録済みの callback URL（production: `meshica://auth/callback`、staging: `meshica-dev://auth/callback`）に authorization code を付けてリダイレクトし、システムブラウザから mobile に戻る
9. mobile は `oauth2.AuthorizationCodeGrant.handleAuthorizationResponse()` に callback parameters を渡し、保存済み `state` と callback の `state` を照合する。不一致または欠落の場合は callback を破棄し、ログイン失敗として pending login transaction を削除する
10. `state` 一致時のみ、`oauth2.AuthorizationCodeGrant` が authorization code、`code_verifier`、`client_id` を Cognito `/oauth2/token` に送り、`id_token` / `access_token` / `refresh_token` / `expires_in` を受け取る
11. mobile は `IdentityService.SyncIdentity` を empty body で呼び、Authorization header に `Bearer <access_token>` を付ける
12. backend は Cognito JWKS で Access Token を検証し、token の `sub` と `users.auth_id` を紐づけ、`identity.user_id` と `is_new_user` を返す
13. mobile は Access Token、Refresh Token、`expires_in` から算出した `access_token_expires_at`、`authorization_url` から導出した `token_endpoint` / `client_id`、`user_id` を保持し、pending login transaction を削除して成功時の遷移へ進む。`is_new_user` によるオンボーディング分岐が必要な場合は login 完了後の遷移制御で扱う
14. システムブラウザ側で認証がキャンセル / 失敗したとき、`state` 検証が失敗したとき、トークン交換が失敗したとき、`SyncIdentity` が失敗したときは pending login transaction を削除し、`LoginPage` に戻り、失敗 state を表示して再試行できるようにする

### アプリ再起動後の永続ログイン

1. アプリ初期 route として `AuthGate` を開く
2. `AuthGate` は保持済み `LoginSession` を読み込む
3. `LoginSession` が無い場合は `LoginPage` へ進む
4. Access Token が期限内で、期限前 refresh の猶予にも入っていなければ、保持中の Access Token を backend API bearer token として使い認証後導線へ進む
5. Access Token が期限切れ、または期限前 refresh の猶予内なら、保存済み session metadata の `token_endpoint`、`client_id`、Refresh Token を使って Cognito `/oauth2/token` に `grant_type=refresh_token` を送る
6. refresh 成功時は新しい Access Token と `expires_in` から算出した `access_token_expires_at` を保存し、認証後導線へ進む。Refresh Token が response に含まれない場合は既存の Refresh Token を継続利用する
7. `invalid_grant` など Refresh Token が無効な失敗では保存済み session を削除し、`LoginPage` へ進む
8. 一時的な network error では、Access Token がまだ有効なら即 logout せず既存 token を使う。すでに期限切れで API 利用を継続できない場合は retry 可能な failure 表示にする

### アプリ起動中の期限前 refresh

1. login / restore / refresh 成功時に `access_token_expires_at` から次回 refresh 時刻を予約する
2. refresh 時刻は Access Token 期限の 5 分前を標準とする。期限まで 5 分未満の場合は即時 refresh 対象にする
3. アプリ復帰時は timer 遅延を考慮し、現在時刻と `access_token_expires_at` を再評価する
4. backend API request 直前にも有効 token を解決し、期限切れ token を header に付けない
5. 複数 request が同時に refresh を要求した場合は refresh 処理を 1 つにまとめ、同じ結果を待つ

## 8. 画面・状態

### `AuthGate`

- `checkingSession`
  - 起動直後に保存済み `LoginSession` を読み込む
  - ログイン CTA やメール入力欄は表示しない
- `refreshing`
  - Access Token が期限切れ、または期限前 refresh 対象のとき Refresh Token grant を実行する
  - ユーザー操作を受け付けず、短い loading 表示に留める
- `authenticated`
  - 期限内 Access Token がある、または refresh 成功済み
  - 認証後導線へ遷移し、`AuthGate` を back stack に残さない
- `unauthenticated`
  - 保存済み session が無い、または Refresh Token が無効
  - 保存済み session を削除して `LoginPage` へ遷移する
- `failure`
  - 期限切れ token を refresh できず、かつ一時的な network error など retry 余地がある状態
  - UI は詳細理由を出し分けず、再試行またはログインし直しの導線を出す

### `LoginPage`

- `idle`
  - メールアドレス入力欄を表示する
  - 入力欄が空の間はログイン CTA を無効化する
- `validating`
  - ログイン CTA 押下直後のフォーマット検査中に相当するごく短い状態
  - バリデーションエラーが出たら `idle` に戻り、エラー表示を出す
- `starting`
  - PKCE / `state` 生成と `IdentityService.StartLogin` 呼び出し中
  - ログイン CTA を二重押下できない状態にする
  - 入力欄の内容は維持する
- `redirecting`
  - システムブラウザで Cognito Hosted UI を開いている間の待機状態
  - mobile 側のローディング表示を出すが、入力値は維持する
  - ユーザーがシステムブラウザ上で操作している間、mobile 側は受動的に待機する
- `completing`
  - authorization code / `state` 受領後、`oauth2.AuthorizationCodeGrant` による `state` 検証、Cognito `/oauth2/token` とのトークン交換、および `IdentityService.SyncIdentity` 実行中
  - ユーザー操作を受け付けない状態
- `success`
  - `SyncIdentity` が成功し、Access Token（backend API への bearer token）、Refresh Token、Access Token 期限、`authorization_url` 由来の `token_endpoint` / `client_id`、`user_id` を保持済み
  - ホーム画面または `is_new_user` に応じた後続導線へ遷移する
  - 遷移後は `LoginPage` を back stack に残さない
- `failure`
  - 以下の失敗をすべて同じ `failure` 状態に集約する
    - メールアドレスのフォーマットエラー（空、形式不正）
    - `StartLogin` の通信 / server 失敗
    - システムブラウザ上での認証キャンセル / 失敗
    - Cognito `/oauth2/token` 交換の失敗（`invalid_grant` を含む）
    - `SyncIdentity` の通信 / server 失敗
    - `state` 欠落 / 不一致など CSRF 検知時
  - UI 上は原因の切り分けを詳細に出し分けない（`docs/SECURITY.md` の「ログイン失敗時にユーザー存在有無を過剰に漏らさない」を優先）
  - 入力値を保持したまま再試行できるようにする
  - 入力欄のエラーとダイアログのどちらで示すかは UI 詳細（`../reference/DESIGN.md` と `rules/errors.md` の `AlertDialogSheet.error` 運用に揃える）

### `identity unavailable` 扱い

- `LoginPage` 自体は未ログイン状態を前提にするため `identity unavailable` 状態は持たない
- 既ログイン判定と token refresh は `AuthGate` / session controller が担当する
- Refresh Token 無効などで再ログインが必要になった場合、`LoginPage` は `failure` ではなく `idle` として表示する
- 認証付き API 呼び出しで session unavailable が判明した場合は、session を削除して `LoginPage` へ戻す

### `empty` 扱い

- `LoginPage` に empty 状態は無い
- 初回表示は常に `idle` として扱う

## 9. UI 仕様

- 見た目のトーン、余白、タイポグラフィ、入力欄スタイルは `../reference/DESIGN.md` に揃える
- `LoginPage` では最低限次を表示する
  - ブランド表示
  - メールアドレス入力欄（単一行、`TextInputType.emailAddress`、`AutofillHints.email`）
  - ログイン CTA
  - 失敗時のエラー表示
- システムブラウザ遷移中 / 戻り処理中の待機表示を持つ
- `LoginPage` にパスワード入力欄を置かない（パスワードや MFA は Cognito Hosted UI 側が提供する）
- 既存モック (`mobile/lib/presentation/pages/login/ui/login_page.dart`) に含まれるヒーローアート等のレイアウト要素は、Figma を正とする範囲で再利用・調整する

## 10. backend への依存

- 必要な API
  - `public.auth.v1.IdentityService.StartLogin(StartLoginRequest)`
  - `public.auth.v1.IdentityService.SyncIdentity(SyncIdentityRequest)`
- 外部依存
  - Cognito `/oauth2/token` エンドポイント（`StartLoginResponse.authorization_url` の Cognito origin と `/oauth2/authorize` path から `/oauth2/token` を導出し、`oauth2` package 経由で呼び出す）
- Cognito redirect 設定
  - production の Allowed callback URL（ログイン成功後に戻すURL）: `meshica://auth/callback`
  - production の Allowed sign-out URL（ログアウト成功後に戻すURL）: `meshica://auth/logout`
  - staging の Allowed callback URL（ログイン成功後に戻すURL）: `meshica-dev://auth/callback`
  - staging の Allowed sign-out URL（ログアウト成功後に戻すURL）: `meshica-dev://auth/logout`
  - dev の Allowed callback URL（ログイン成功後に戻すURL）: `meshica-dev://auth/callback`
  - 認可 URL の `redirect_uri` は環境ごとの callback URL を使い、dart-define で管理する。dev / staging は `meshica-dev://` scheme、production は `meshica://` scheme を使う
  - Cognito Hosted UI の logout endpoint を使う場合、`logout_uri` は環境ごとの sign-out URL を使う
  - production の URL scheme は `meshica`、dev / staging の URL scheme は `meshica-dev`、host はいずれも `auth` に統一する。package 名由来の `meshica_mobile_app` は `_` を含むため scheme には使わない
- 必要な request / response
  - `StartLoginRequest.email`
  - `StartLoginResponse.authorization_url`
  - `SyncIdentityRequest`（body は空）
  - `SyncIdentity` 呼び出し時の Authorization header: `Bearer <access_token>`
  - `SyncIdentityResponse.identity.user_id`
  - `SyncIdentityResponse.is_new_user`
- mobile 側の扱い
  - 失敗時は backend / Cognito の詳細理由を UI に出し分けず、統一された `failure` 状態にまとめる
  - `code_challenge` / `code_challenge_method` / `redirect_uri` / `state` は mobile client が生成または解決し、`StartLogin` request には含めない。`StartLoginResponse.authorization_url` を開く直前に query parameter として付与する
  - `scope` は mobile で付与しない。server 返却の `authorization_url` に含まれる場合は既存 query として保持する
  - `redirect_uri` は dart-define の `AUTH_REDIRECT_URI` で管理し、`AppConfig.authRedirectUri` は `String` として公開する。利用側で `Uri.parse(AppConfig.authRedirectUri)` に変換する
  - `AUTH_REDIRECT_URI` は dev / staging では `meshica-dev://auth/callback`、production では `meshica://auth/callback` を設定する。mock は認証を skip するため不要とし、validate 対象外にする
  - Hosted UI logout の callback は dart-define の `AUTH_LOGOUT_REDIRECT_URI` で管理し、dev / staging では `meshica-dev://auth/logout`、production では `meshica://auth/logout` を設定する
  - non-mock では `AUTH_REDIRECT_URI` / `AUTH_LOGOUT_REDIRECT_URI` 未設定を `AppConfig.validate()` で起動時エラーにする
  - `StartLoginResponse.authorization_url` は mobile-owned query parameter（`code_challenge` / `code_challenge_method` / `redirect_uri` / `state`）を含まない前提とする。既に含まれている場合は契約違反としてログイン失敗扱いにする
  - callback の `state` は mobile client が保存済み `state` と照合する。backend は `state` の正当性確認を担当しない
  - 生成した `state` は `code_verifier` と同じ pending login transaction として `SecureStorage` に保存する。永続 `LoginSession` には含めず、login 完了 / キャンセル / `state` 不一致 / token exchange 失敗 / `SyncIdentity` 失敗のいずれでも削除する
  - `access_token` は以降の認証付き RPC に付ける bearer token として利用する（付与点は `mobile/lib/data/service/connect/transport.dart` の `bearerToken` 解決経路）
  - Cognito token response の `expires_in` から `access_token_expires_at` を算出して保持する
  - `access_token` と `refresh_token` は mobile 側に保持する。両方とも OS の secure storage（iOS Keychain / Android Keystore）に置き、平文で保存しない（wiki 実装チェックリスト準拠）
  - iOS Keychain はアンインストール後も残るため、`shared_preferences` と `SecureStorage` の両方に install id を保存し、`shared_preferences` 側だけが消えて `SecureStorage` 側に install id が残っている場合は再インストールとして `SecureStorage` を削除する
  - legacy install id が両 storage に無い初回導入時は通常アップグレードと区別できないため削除せず、install id を作成して以後の再インストール検出に使う
  - `token_endpoint` と `client_id` は `authorization_url` から導出し、Refresh Token による再取得に必要な session metadata として保持する。`client_id` は secret ではないが、token と同じ `LoginSession` の所有下で扱う
  - `user_id` の保持先は `../reference/local_storage.md` の key ownership に従う
  - `id_token` は backend へ渡さず、必要な user 属性参照がある場合も Data 層の中間表現に留める
  - Access Token の失効前に Refresh Token grant で自動更新し、更新後の Access Token を以降の Authorization header に使う
  - アプリ再起動後は `AuthGate` が保持済み session を復元し、必要なら refresh してから認証後導線へ進む
- proto / wiki / PR #304 ギャップ（本 doc では記述に留め、正本確定と対応は exec plan に集約）
  - PR #304 反映後の `identity.proto` は `CompleteLogin` を持たず、`SyncIdentity` と Access Token bearer 前提になる
  - 新しい `StartLoginRequest` は `email` のみを持つ。`pkce_code_challenge` / `pkce_code_challenge_method` は request field から外れ、mobile が `authorization_url` query に後付けする
  - 現在の `StartLoginResponse` は `authorization_url` のみを返す。`token_endpoint` / `client_id` の専用 field は無く、mobile は Cognito 認可 URL から導出した metadata を session に保持する
  - `state` は wiki の認可 URL パラメータとして必須だが、専用 field は無い。mobile は `state` を新規生成して `StartLogin` へ渡さず、`StartLoginResponse.authorization_url` に後付けして保持・照合する
  - PR #304 が未反映の checkout では `proto/public/auth/v1/identity.proto` が旧 `CompleteLogin` 定義のまま残る可能性があるため、実装着手時は proto の反映状態を確認する

## 11. 実装方針

- DomainModel
  - `LoginSession` を定義し、`userId`、`accessToken`（backend API への bearer token）、`refreshToken`、`accessTokenExpiresAt`、`authorization_url` から導出した `tokenEndpoint` / `clientId` を持たせる
  - `isNewUser` は永続セッションではなく login 完了結果として扱い、初回導線の分岐に使う
  - Cognito の `idToken` は DomainModel として外に出さず、Data 層の中間表現に留める
- Domain / Repository interface
  - `AuthRepository` を定義し、次の責務を持たせる
    - `startLogin(email)` が PKCE の `code_verifier` 生成、OAuth `state` の生成、dart-define からの `redirect_uri` 解決、`StartLogin(email)` 呼び出し、`authorization_url` への `code_challenge` / `code_challenge_method` / `redirect_uri` / `state` 付与をまとめ、システムブラウザで開く認可 URL を返す
    - `completeAuthorizationCallback(callbackUrl)` が callback の `code` / `state` を parse し、`oauth2.AuthorizationCodeGrant.handleAuthorizationResponse()` で保存済み `state` と照合したうえで Cognito `/oauth2/token` へ authorization code、`code_verifier`、`client_id` を送って Cognito tokens を取得する
    - `syncIdentity(accessToken)` が Authorization header に Access Token を付けて `SyncIdentity` を実行し、`identity` と `is_new_user` を返す
    - `restoreSession()` が保存済み `LoginSession` を読み込む
    - `ensureValidAccessToken()` が期限内なら Access Token を返し、期限外または期限前 refresh 対象なら refresh 後の Access Token を返す
    - `refreshAccessToken(session)` が `tokenEndpoint`、`clientId`、Refresh Token で Access Token を再取得し、保存済み session を更新する
    - セッションの保存、取得、削除
  - PKCE の `code_verifier` 生成、OAuth `state` の生成・保持・照合、`authorization_url` への `code_challenge` / `code_challenge_method` / `redirect_uri` / `state` 付与、カスタム URL スキームの callback パースは Repository 実装層の util に閉じ込め、UI 層は扱わない
  - pending login transaction の `state` と `code_verifier` は `SecureStorage` で保持し、callback 検証後、キャンセル後、失敗後に削除する。永続 `LoginSession` には含めない
  - `code_challenge` は `oauth2.AuthorizationCodeGrant.getAuthorizationUrl()` が生成した query parameter を使う。`BASE64URL(SHA-256(code_verifier))` の `=` padding を除いた値になっていることを test で確認する
- Data
  - `IdentityService` 向け `ApiService` は connectrpc で `StartLogin` / `SyncIdentity` を呼び、Connect / Protobuf 型を扱う
  - Cognito `/oauth2/token` 交換は Connect 経由ではない HTTP 呼び出しとして Data 層にまとめ、`oauth2.AuthorizationCodeGrant` で `state` 検証と authorization code grant を扱う
  - `oauth2.AuthorizationCodeGrant` は `authorization_url` から導出した authorization endpoint / token endpoint / `client_id` と mobile 生成の `code_verifier` で作る。`getAuthorizationUrl(redirectUri, state: state)` は `oauth2` 内部へ `state` と `code_verifier` を保持させ、生成された URL から `code_challenge` / `code_challenge_method` / `redirect_uri` / `state` の query parameter を得るために呼ぶ。実際に browser で開く URL は server が返した `StartLoginResponse.authorization_url` にこれら mobile-owned query parameter を付与したものを使う
  - token endpoint は `StartLoginResponse.authorization_url` の Cognito origin と `/oauth2/authorize` path から `/oauth2/token` として導出する。導出できない URL は契約違反として失敗扱いにする
  - Cognito token service は `oauth2` を使う authorization code grant と、Refresh Token 用の `refresh_token` grant の両方を扱う
  - token response の `expires_in` から `accessTokenExpiresAt` を算出する。refresh response に `refresh_token` が含まれない場合は既存の Refresh Token を維持する
  - システムブラウザ経由の認可 URL 起動と callback 受領は `flutter_web_auth_2` で実装する。iOS は `ASWebAuthenticationSession`、Android は Chrome Auth Tab / Custom Tabs 系を利用し、in-app webview は使わない
  - `flutter_web_auth_2` には `StartLoginResponse.authorization_url` に mobile-owned query parameter を付与した URL を渡す。`callbackUrlScheme` は別 dart-define を作らず、`Uri.parse(AppConfig.authRedirectUri).scheme` から導出する
  - `flutter_web_auth_2` が返す callback URL は Repository 実装層で parse し、`code` / `state` / `error` を抽出する。`state` 欠落 / 不一致や `error` 返却は認証失敗として扱う
  - 追加パッケージは `pubspec.yaml` と `../reference/packages.md` を同期して管理する。`oauth2` は追加済みで、`flutter_web_auth_2` は実装着手時に direct dependency として追記する

  | パッケージ | 用途 | 備考 |
  | --- | --- | --- |
  | `flutter_web_auth_2` | `authorization_url` をシステムブラウザで開き、callback URL を受け取る | iOS は `ASWebAuthenticationSession`、Android は Chrome Auth Tab / Custom Tabs 系を利用する |
  | `oauth2` | PKCE query parameter 生成、`state` 検証、Cognito `/oauth2/token` への authorization code grant を実行する | `AuthorizationCodeGrant` に `code_verifier` を渡し、`getAuthorizationUrl(redirectUri, state: state)` で mobile-owned query parameter を得る |

  既存の `flutter_secure_storage` は Access Token / Refresh Token 保存に使う。
  `/oauth2/token` 以外の REST endpoint が増えるまでは `retrofit` は導入しない。

  - native 側には環境別 scheme を登録する。iOS は `Info.plist` の `CFBundleURLTypes`、Android は `AndroidManifest.xml` の `intent-filter` で production は `meshica://auth/callback` / `meshica://auth/logout`、staging は `meshica-dev://auth/callback` / `meshica-dev://auth/logout` を受けられるようにする
  - Repository 実装が Connect 契約・Cognito レスポンス・`LoginSession` の相互変換を担う
  - `LoginSession` の key ownership は AuthRepository 配下の session store が持つ。`access_token` と `refresh_token` は Keychain / Keystore 経由の `SecureStorage` に保存し、その他 session metadata は同じ store から一貫して読み書きする。pending login transaction の `state` と `code_verifier` も同じ auth concern の `SecureStorage` store が所有し、ログイン完了後は削除する
  - `mobile/lib/data/service/connect/transport.dart` の bearer token 取得経路に、`ensureValidAccessToken()` を通じて期限内の `access_token` が解決される仕組みをつなぐ
  - bearer token は transport 作成時に固定せず、request 直前に解決する。refresh 成功後は次の request から新しい Access Token を header に付ける
- Presentation
  - Controller は Riverpod の `Notifier` / `AsyncNotifier` として、UseCase を経由して `AuthRepository` を呼ぶ
  - 初期 route に `AuthGate` を置き、起動時の session restore / refresh / login への振り分けを担当させる
  - アプリ起動中は session controller が `accessTokenExpiresAt` をもとに期限前 refresh を予約し、アプリ復帰時にも期限を再評価する
  - 一過性の遷移動作（システムブラウザ起動、認証後導線への遷移）は `../reference/riverpod_action_provider.md` の `<動詞>ActionProvider` 命名と `handleAsyncValue` ハンドリングに従う
  - 失敗時の UI 通知は `rules/errors.md` の `AlertDialogSheet.error` 標準を使う
- 既存ファイル整理方針
  - 既存 `mobile/lib/presentation/pages/login/ui/login_page.dart` は本 doc に合わせて再設計する（新規 widget を別途起こす必要はない）
  - 旧 `mobile/lib/pages/login_page.dart` は新構成に移行し、最終的に撤去する
  - 撤去タイミングと router 差し替え手順は exec plan に記録する

## 12. テスト観点

- `LoginPage`
  - `idle` で入力欄が空のときログイン CTA が無効である
  - 入力欄にフォーマット不正な値を入れて CTA を押すと `failure` になり、入力値が保持される
  - `starting` の間は CTA が二重押下できない
  - `redirecting` の間も入力値が維持される
  - `completing` の間はユーザー操作を受け付けない
  - `success` 到達時にホームまたは `is_new_user` に応じた後続導線へ遷移する
  - `failure` 到達時に統一エラー表示が出る
  - 再試行で `idle` に戻り、再度 CTA を有効化できる
- `AuthRepository` / `ApiService`
  - `StartLogin` に `email` のみを渡し、PKCE / redirect / state を request body に含めない
  - `code_challenge` が `code_verifier` の SHA-256 ハッシュを Base64URL エンコードした値である
  - dart-define の `AUTH_REDIRECT_URI` を `AppConfig.authRedirectUri` から `String` として取得し、利用側で `Uri` に変換できる
  - dart-define の `AUTH_LOGOUT_REDIRECT_URI` を `AppConfig.authLogoutRedirectUri` から `String` として取得し、Hosted UI logout の `logout_uri` に使える
  - non-mock で `AUTH_REDIRECT_URI` / `AUTH_LOGOUT_REDIRECT_URI` が未設定なら `AppConfig.validate()` が失敗する
  - mock では認証を skip し、`AUTH_REDIRECT_URI` / `AUTH_LOGOUT_REDIRECT_URI` が不要である
  - dev / staging では `meshica-dev://auth/callback`、production では `meshica://auth/callback` を `redirect_uri` として使う
  - `flutter_web_auth_2.callbackUrlScheme` を `AUTH_REDIRECT_URI` の scheme から導出できる
  - `state` を安全な乱数で生成し、pending login transaction として `code_verifier` と一緒に `SecureStorage` へ保存できる
  - `StartLoginResponse.authorization_url` に `code_challenge` / `code_challenge_method` / `redirect_uri` / `state` を付与しても、既存 query（`client_id`、`response_type`、`scope`、`identity_provider` など）を壊さない
  - `StartLoginResponse.authorization_url` に mobile-owned query parameter が既に含まれている場合は契約違反として失敗にできる
  - `oauth2.AuthorizationCodeGrant.getAuthorizationUrl()` で `state` を内部保持させつつ、実際に開く URL は IdP Discovery 結果を含む `StartLoginResponse.authorization_url` に mobile-owned query parameter を merge した URL であることを検証できる
  - `meshica://auth/callback?code=...&state=...` の callback を parse し、authorization code と state を取り出せる
  - `meshica-dev://auth/callback?code=...&state=...` の staging callback を parse し、authorization code と state を取り出せる
  - callback の `state` が保存済み `state` と一致するときだけ token exchange に進む
  - callback の `state` が欠落または不一致の場合は token exchange せず `failure` に変換できる
  - logout callback として `meshica://auth/logout` を受けてもログイン完了処理に入らない
  - staging の logout callback として `meshica-dev://auth/logout` を受けてもログイン完了処理に入らない
  - `flutter_web_auth_2` のキャンセル / callback error / 不正 scheme を `failure` に変換できる
  - `oauth2.AuthorizationCodeGrant` で Cognito `/oauth2/token` 交換を行い、authorization code、`code_verifier`、`client_id` を正しく送る
  - `authorization_url` から導出した `tokenEndpoint` と `clientId` を `LoginSession` metadata として保持できる
  - `oauth2` の HTTP 呼び出しを差し替え、Cognito `/oauth2/token` 成功 / `invalid_grant` / network error を test double で検証できる
  - `SyncIdentity` を empty body で呼び、Authorization header に `Bearer <access_token>` を正しく付ける
  - `SyncIdentityResponse` から `LoginSession` と `isNewUser` を含む login 完了結果を組み立てる
  - login 完了 / キャンセル / 失敗後に pending login transaction の `state` と `code_verifier` を削除できる
  - 失敗時に `failure` にまとめられる例外型（詳細は `../reference/exception_types.md` を参照）へ変換する
- `AuthGate` / session controller
  - 保存済み session が無い場合に `LoginPage` へ遷移する
  - 保存済み Access Token が期限内の場合に refresh せず認証後導線へ遷移する
  - 保存済み Access Token が期限切れ、または期限前 refresh 対象の場合に Refresh Token grant を実行する
  - refresh 成功時に新しい Access Token と `accessTokenExpiresAt` を保存し、認証後導線へ遷移する
  - refresh response に `refresh_token` が無い場合に既存 Refresh Token を維持する
  - `invalid_grant` など refresh 不可の失敗で session を削除し、`LoginPage` へ遷移する
  - 複数 request / controller が同時に token 解決を要求しても refresh が 1 回に coalesce される
  - アプリ復帰時に期限を再評価し、必要なら refresh する
- 永続化
  - `access_token` と `refresh_token` が Keychain / Keystore ベースの `SecureStorage` に保存される
  - `accessTokenExpiresAt`、`tokenEndpoint`、`clientId`、`userId` が session store 経由で保存 / 復元される
  - pending login transaction の `state` と `code_verifier` は `SecureStorage` に保存し、永続 login session とは分けて扱い、検証後に残らない
  - 次回 API 呼び出し時に `transport.dart` の bearer header 経由で期限内の Access Token が付与される
  - 期限切れ Access Token が Authorization header に付かない
  - 保存失敗時も UI 上は `failure` 状態にフォールバックする
- 失敗情報の扱い
  - 失敗理由が UI に詳細表示されていないこと（`docs/SECURITY.md` の過剰情報非提供方針に準拠）

## 13. 今回やらないこと

- SNS ログイン
- パスワード再設定（Cognito Hosted UI 側に委ね、mobile 側では導線を持たない）
- アプリ内 sign-up / registration
- 認証失敗理由に応じた UI 上の詳細出し分け
- Cognito 側の app client / ドメイン設定変更（登録すべき redirect URI は本 doc に記載するが、Cognito 設定変更作業自体は対象外）
- Refresh Token の revoke endpoint 呼び出しや Cognito Hosted UI logout の完全実装
- Refresh Token rotation / reuse detection など Cognito 側高度設定の設計
- `identity_provider` による外部 IdP 指定の将来拡張
- 認証後画面（ホーム、プロフィール、マッチメイキング、チャット）の挙動
- analytics event の定義（`../reference/analytics.md` のステータスに従う）

## 14. 未確定事項

design doc レベルで小さなもののみ記載する。実装着手を止める程度の未確定事項は exec plan の「未確定事項」を正とする。

- Figma 上の細かなレイアウト差分
- email 形式バリデーションの server 側仕様（現状の `@cyberagent.` 部分一致は暫定）
- `AuthGate` の初期 loading / refresh retry failure の具体 UI 文言

上位の未確定事項（`is_new_user` の後続導線、MVP_SCOPE の記述更新、旧 `login_page.dart` 撤去タイミング）は `../../../docs/exec-plans/active/2026-04-22-mobile-login-design-doc.md` を参照する。

## 15. エージェントに渡す指示の骨子

```text
前提:
- 認証フロー本体の正本は wiki「モバイルアプリ認証仕様書 (AWS Cognito PKCE フロー)」（AWS Cognito + PKCE + BE の IdP Discovery）
- ログイン画面の mobile 仕様は mobile/docs/design-doc/login.md を正とする
- 契約は `StartLoginResponse.authorization_url` と `SyncIdentity` を持つ proto/public/auth/v1/identity.proto を正とし、ローカル proto が旧 `CompleteLogin` 定義のままなら反映状況を確認する
- 見た目の詳細は Figma と mobile/docs/reference/DESIGN.md を参照する
- 編集可能なのは mobile/ 配下のみ
- backend / ml は別担当

やってほしいこと:
1. LoginPage の状態と遷移を本ドキュメントに合わせる
2. AuthRepository / ApiService を IdentityService.StartLogin / SyncIdentity と Cognito /oauth2/token 呼び出し前提で設計する
3. 認可 URL 起動と callback 受領は flutter_web_auth_2、PKCE query parameter 生成、Cognito /oauth2/token 交換、state 検証は oauth2 を使う
4. PKCE の code_verifier 生成、OAuth state の生成、dart-define からの redirect_uri 解決、authorization_url への code_challenge / code_challenge_method / redirect_uri / state 付与、callback 照合は Data 層の util に閉じ込める
5. Cognito の callback / sign-out URL は production では meshica://auth/callback / meshica://auth/logout、staging では meshica-dev://auth/callback / meshica-dev://auth/logout を使う
6. システムブラウザ遷移は iOS で ASWebAuthenticationSession、Android で Custom Tabs 系を使い、in-app webview を使わない
7. `StartLoginResponse.authorization_url` は mobile 生成の code_challenge / code_challenge_method / redirect_uri / state を付与してシステムブラウザ起動に使い、`authorization_url` から導出した `tokenEndpoint` / `clientId` は authorization code 交換と refresh token grant に使う
8. access_token、refresh_token、accessTokenExpiresAt、tokenEndpoint、clientId、userId を LoginSession として保持し、access_token を transport.dart の bearer header に解決させる。pending state と code_verifier は LoginSession に含めず、検証後に削除する
9. 初期 route に AuthGate を置き、再起動後の session restore / refresh / login への振り分けを担当させる
10. アプリ起動中も期限前に refresh し、request 直前にも期限内 token を解決する
11. 失敗は詳細を出し分けず統一 failure にまとめ、入力値を保持したまま再試行可能にする
12. backend 依存や未確定事項は prompt ではなく docs に残す
```
