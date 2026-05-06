# ログアウト処理（mobile 観点）

mobile 観点でログアウト導線、端末内 session 削除、ログアウト後 routing、認証失敗時の扱いを定義するドキュメントです。
ログインと token refresh の正本は `login.md` に置き、本 doc はログイン済み状態から未ログイン状態へ戻す責務に絞ります。
画面の細かな見た目は Figma と `../reference/DESIGN.md` を正とします。

## Status

- Status: `Draft`
- 関連 issue: `#366 [FEATURE] ログアウト処理`、関連 `#147 [TASK] ログイン画面`
- 対応 exec plan: `../../../docs/exec-plans/active/2026-04-28-mobile-logout-design-doc.md`
- 関連 design doc: `login.md`、`profile.md`
- 進捗、未確定事項、実施手順は design doc に書きすぎず exec plan を正とする

## 既存実装に関する前提

- `LogoutUseCase` は `AuthRepository.logout()` を 1 回呼ぶだけの薄いラッパーとして既に存在する
- `AuthRepositoryImpl.logout()` は再インストール時と同じ resetter を使い、`SecureStorage.clear()` 後に install guard key だけを書き戻すことで、保存済み `LoginSession`、pending login transaction（`code_verifier` / `state`）、その他 secure state を削除する
- `LoginSession` は Cognito Hosted UI logout endpoint に必要な `clientId` を保持しており、明示ログアウトでは local secure state 削除前にこの値を使って Hosted UI logout を実行する
- `AuthSessionController.clear()` は in-memory の session state を `null` にするだけで、永続化層には触らない
- `AuthGateController.restartLogin()` は AuthGate 上の復旧導線として `LogoutUseCase.execute()` → `AuthSessionController.clear()` → 自身の state を `unauthenticated` に遷移する一連の手順を持っており、明示ログアウトと session invalid handler はこれと**同じ手順**を踏む
- ユーザーが明示的に押せるログアウト導線はプロフィール編集画面（`EditProfilePage`）下部に配置する
- `auth_repository_exception_mapper.dart` は Connect `unauthenticated` と `oauth2.AuthorizationException`（Refresh Token grant 失敗を含む）を `AuthException` に変換する。ログアウト対応はこれら `AuthException` 経路を対象にする
- SecureStorage I/O 失敗など mapper で具体型に分類できない例外は `UnknownDomainException` に丸まる。これは session invalid のシグナルとして扱わない
- Cognito Hosted UI logout に使う Cognito base URL は env / dart-define の `COGNITO_URL` で管理する。`AUTH_LOGOUT_REDIRECT_URI` と合わせて設定されている場合、明示ログアウトでは Hosted UI logout 成功後だけ local secure state を削除する

## 他 feature doc との責務分離

- `login.md` は未ログインから session 確立、Access Token refresh、`AuthGate` の初期判定を担当する
- 本 doc はログイン済みユーザーの明示ログアウト、session 削除後の routing、認証付き API が 401 / unauthenticated 相当を返したときの再ログイン導線を担当する
- `profile.md` はプロフィール表示 / 編集を担当する。ログアウトボタンは `EditProfilePage` に置くが、プロフィール API の仕様には含めない。`EditProfilePage` 上の表示条件は `profile.md` の UI 仕様 / テスト観点からも本 doc を cross-link する
- backend 側 logout API、Refresh Token revoke、Cognito User Pool / App Client 設定変更は本 doc の必須範囲に含めない。Cognito Hosted UI logout endpoint の呼び出しは mobile client の明示ログアウト範囲に含める

### session を破棄する 3 経路の関係

mobile から「ログイン済み → 未ログイン」へ戻す経路は次の 3 つに分かれる。いずれも **`LogoutUseCase.execute()` → `AuthSessionController.clear()` → typed route で `LoginRoute` / `AuthGateRoute` に `go`** という local session 削除の手順を共通化し、各経路で重複実装しない。明示ログアウトだけは、その前段として Hosted UI logout を実行し、成功した場合のみ local secure state 削除へ進む。

1. **明示ログアウト**（本 doc の主担当）: プロフィール編集画面のログアウトボタンから起動する
2. **AuthGate 復旧**: 既存 `AuthGateController.restartLogin()` を介して AuthGate 表示中に未ログインへ戻す。本 doc では現状維持とし、明示ログアウトと共通化のためだけに API を変えない
3. **session invalid handler**（本 doc で新設）: 認証後画面の任意の場所で `AuthException` を検知して未ログインへ戻す（詳細は §11「global auth failure handler」を参照）

## 1. このタスクの目的

- `#366` のログアウト処理について、mobile 側の画面、状態、routing、backend 依存、実装境界を定義する
- ユーザーが自分の端末上の session を安全に削除し、ログイン画面へ戻れる状態を作る
- ログアウトボタン押下時は Cognito Hosted UI logout を実行し、成功後に端末内 secure state を再インストール時と同じ処理で削除して `LoginPage` へ戻す
- 認証付き API の 401 / unauthenticated 相当失敗時に、保存済み session を破棄して再ログインへ進める基準を明文化する

## 2. 今回の担当領域

- `mobile`

## 3. 今回編集してよい範囲

- 実装時の編集範囲は `mobile/` 配下のみ
- design doc 作成では `mobile/docs/design-doc/logout.md`、`mobile/docs/README.md`、対応する root exec plan を更新する
- backend / ml の変更が必要な場合は docs に依存として記録し、直接編集しない

## 4. 参照する共通 docs

- `../../AGENTS.md`
- `../../ARCHITECTURE.md`
- `../../../docs/MVP_SCOPE.md`
- `../../../docs/product-specs/mvp-core-flows.md`
- `login.md`
- `profile.md`
- `../reference/DESIGN.md`
- `../reference/routing.md`
- `../reference/riverpod_action_provider.md`
- `../reference/local_storage.md`
- `../reference/exception_types.md`
- `../rules/errors.md`

## 5. 今回扱う機能範囲

- プロフィール編集画面下部のログアウト導線、確認ダイアログ、各実行状態の UI
- 端末内 `LoginSession` と pending login transaction の削除、`AuthSessionController` の in-memory clear
- logout callback を login callback と混同しない前提の整理（Hosted UI logout 起動自体は将来拡張）
- ログアウト成功後に認証後画面を back stack に残さず `LoginPage` へ戻す routing
- 認証付き画面全体で 401 / unauthenticated 相当（`AuthException`）を session invalid として共通処理する global auth failure handler

## 6. 画面一覧

- `EditProfilePage`
  - ログアウトボタン配置先
  - 自分プロフィールの編集画面下部にログアウト導線を表示する
  - 他ユーザーのプロフィール表示や login identity 未解決時は編集画面へ遷移しないため、ログアウト導線を表示しない
- ログアウト確認ダイアログ
  - ユーザーの誤操作を防ぐため、ログアウト実行前に確認する
  - キャンセルとログアウト実行の 2 アクションを持つ
- `LoginPage`
  - ログアウト成功後の遷移先
  - `LoginPage` へ戻すときは認証後画面を back stack に残さない
- Cognito Hosted UI logout（システムブラウザ）
  - 明示ログアウト時に system browser / external user-agent で起動する
  - callback は login callback と別の `meshica://auth/logout` / `meshica-dev://auth/logout` を使い、login 完了処理へ流さない
- 認証付き画面の failure UI
  - 401 / unauthenticated 相当を受けた場合は再ログイン導線を出す
  - 個別画面ごとに session 削除や routing を重複実装せず、共通 handler に寄せる

## 7. ユーザージャーニー

### 明示ログアウト

1. ログイン済みユーザーがマイページを開く
2. 自分のプロフィール画面から編集画面を開く
3. プロフィール編集画面下部でログアウトボタンを押す
4. mobile は確認ダイアログを表示する
5. ユーザーがキャンセルした場合、session は維持されプロフィール編集画面へ戻る
6. ユーザーがログアウトを確定した場合、mobile はログアウト処理中 state に入り、二重押下を防ぐ
7. local session 削除前に、現在の `LoginSession.clientId`、env `COGNITO_URL`、`AUTH_LOGOUT_REDIRECT_URI` を解決して Hosted UI logout を開く
8. Hosted UI logout 成功時のみ `LogoutUseCase` を実行し、再インストール時と同じ secure storage resetter で `SecureStorage.clear()` 後に install guard key だけを書き戻す。続けて `AuthSessionController.clear()` で in-memory session を削除する
9. 成功時は `LoginPage` へ `go` 遷移し、認証後画面へ戻れないようにする
10. Hosted UI logout または local secure state 削除に失敗した場合はプロフィール編集画面に留まり、統一エラー表示から再試行できるようにする

### session invalid / 401 相当

1. 認証付き API 呼び出しで `AuthException` が返る、または backend が session invalid を示す失敗を返す
2. global auth failure handler が保存済み session を削除し、`AuthSessionController.clear()` を実行する
3. ユーザーへ再ログインが必要であることを示し、`LoginPage` へ遷移する

## 8. 画面・状態

### `EditProfilePage` のログアウト導線

- `idle`
  - 自分プロフィールの編集画面下部でログアウトボタンを表示する
  - 他ユーザー表示、login identity 未解決、プロフィール loading 中は編集画面へ遷移しないため表示しない
- `confirming`
  - ログアウト確認ダイアログを表示する
  - キャンセル時は `idle` へ戻る
- `submitting`
  - ログアウト処理中（Hosted UI logout と local secure state 削除）
  - ログアウトボタンと確認ダイアログの実行ボタンを二重押下できない
- `success`
  - 端末 session と in-memory session を削除済み
  - `LoginPage` へ遷移し、この状態自体を画面上に長く表示しない
- `failure`
  - Hosted UI logout、local secure state 削除、または in-memory state 更新に失敗した状態
  - 詳細原因を出し分けず、再試行できるエラー表示にまとめる

### Cognito Hosted UI logout

Hosted UI logout は明示ログアウトでのみ起動する。session invalid handler では Hosted UI logout を開かない（認証失敗に反応して突然システムブラウザを出さない）。

- 起動条件と URL
  - `COGNITO_URL` と `AUTH_LOGOUT_REDIRECT_URI` が設定されている場合に Hosted UI logout を起動する。未設定環境では local secure state 削除が成功していれば logout 完了扱いにする
  - URL は `COGNITO_URL` の origin に `/logout` を付け、query parameter として `client_id`（local session 削除前に退避した `LoginSession.clientId`）と `logout_uri`（dart-define の `AUTH_LOGOUT_REDIRECT_URI`）を渡す。production は `https://meshica.auth.ap-northeast-1.amazoncognito.com`、staging / dev は `https://meshica-dev.auth.ap-northeast-1.amazoncognito.com`
  - 開き方は `flutter_web_auth_2` / external user-agent 経由とし、embedded webview は使わない
  - login と同じ system browser session（iOS では `ASWebAuthenticationSession` の Safari 共有 cookie 領域）で `/logout` を踏む。private / ephemeral session で開くと Cognito の Hosted UI session cookie が残り、再ログイン時に自動で認可コードが返ってしまうため使わない
  - `/logout` リクエストの可観測性向上目的でアプリ内から事前に `HttpClient` で同 URL を叩く probe は行わない（Cognito 側で副作用を起こしうるため）
- callback 受領
  - native 側は login callback と logout callback の両方を受けられるようにするが、logout callback は `meshica://auth/logout` / `meshica-dev://auth/logout` として `completeAuthorizationCallback` へ流さず、auth completion / routing 上で login callback と混同しない
- browser failure / cancel
  - Hosted UI logout の失敗 / cancel では local secure state を削除しない
  - app 上はログイン済み状態を維持し、失敗表示から再試行できるようにする

### 認証付き API 失敗時

- `auth unavailable`
  - `AuthException`、または backend contract 上 401 / unauthenticated 相当と分かる失敗
  - session を削除し、再ログイン導線へ進める
- `network failure`
  - 通信失敗では自動ログアウトしない
  - retry 可能な failure として扱う

### `empty` 扱い

- ログアウト導線自体に empty 状態はない
- login identity 未解決時はログアウトボタン非表示とし、画面全体の empty と混同しない

## 9. UI 仕様

- ログアウトボタンはプロフィール編集画面下部に置く
- 表示条件は `ProfileEditPage` の `data` で `profile.isLoginUser == true` のときに限る。`identity unavailable` / `loading` / `error` / 他ユーザー表示では編集画面へ遷移しないため非表示にする（`profile.md` §8 の状態定義に揃える）
- 危険操作として見えるが、画面全体の主 CTA にはしない。`statusDangerSurface` / `statusDangerForeground` など既存 token を優先する
- 確認ダイアログは `AppAlertDialog` を土台にし、キャンセル用に `AlertDialogSecondaryButton`、実行用に primary 系ボタンを使う
- 成功時は専用の snackbar / toast を出さず、`LoginPage` への遷移自体を完了表示として扱う（`<動詞>ActionProvider` の `completeMessage` は設定しない）
- 失敗表示は `rules/errors.md` の `AlertDialogSheet.error` を使う。確認ダイアログから連続するモーダル動線のため `ErrorStateView` で画面を占有させない。`AuthException` の見せ方は errors.md の「クライアント既定文言」に従い、内部エラー詳細を出さない
- Cognito Hosted UI logout 中はシステムブラウザが前面に出る。callback 受領後に local secure state 削除が成功した時点で `LoginPage` への遷移を完了表示として扱う
- ユーザーに見える文言は l10n に追加し、画面内ハードコードを避ける

## 10. backend への依存

- 必須 API
  - backend logout RPC は持たない。MVP のログアウトは Cognito Hosted UI logout endpoint 呼び出しと mobile 端末内 secure state 削除を必須範囲とする
- 既存契約への依存
  - 認証付き RPC は Access Token を bearer token として使う
  - Connect `unauthenticated` は mobile では `AuthException` として扱う
- Cognito Hosted UI logout への依存
  - Cognito base URL は env / dart-define の `COGNITO_URL` で管理する
  - production: `https://meshica.auth.ap-northeast-1.amazoncognito.com`
  - staging / dev: `https://meshica-dev.auth.ap-northeast-1.amazoncognito.com`
  - dev: `https://meshica-dev.auth.ap-northeast-1.amazoncognito.com` または検証環境に合わせた値
  - URL 組み立てと callback の扱いは §8「Cognito Hosted UI logout」を参照
- mobile 側の扱い
  - `AuthException` は session invalid として扱い、保存済み session を削除して再ログインへ進める
  - 通信失敗や一時的な backend failure では自動ログアウトしない
- 将来拡張
  - Refresh Token revoke / token revocation endpoint 呼び出し
  - backend 側 session invalidate API

## 11. 実装方針

- Domain / UseCase
  - 既存 `LogoutUseCase` をユーザー操作から呼べるようにする
  - `LogoutUseCase` は端末の secure state 削除に責務を限定する
  - `LogoutUseCase` は冪等とする（既に session が無い状態で呼んでも成功扱いとし、失敗例外を投げない）
  - 明示ログアウトの action / controller は `LogoutUseCase` と `AuthSessionController.clear()` の完了を成功条件にする
- Data
  - `AuthRepository.logout()` は `SecureStorageInstallGuard.clearSecureStorageForCurrentInstall()` を呼び、`SecureStorage.clear()` 後に current install id を secure storage / preferences へ書き戻す。これにより再インストール時の secure storage 削除処理と明示ログアウトの local clear を共通化する
  - SecureStorage I/O 失敗は `auth_repository_exception_mapper` 経由で `UnknownDomainException` に変換され、UI 側は failure 表示にフォールバックする
  - `AppConfig` に optional な `COGNITO_URL` と `AUTH_LOGOUT_REDIRECT_URI` 読み取りを追加する。production / staging / dev では §10 の URL を env で渡す
  - Refresh Token revoke はこの issue の必須実装に含めない
- Presentation
  - ユーザー起点の logout は一過性アクションとして `logoutActionProvider`（`<動詞>ActionProvider` 命名規約）に寄せる
  - action は Hosted UI logout、local secure state 削除、`AuthSessionController.clear()` を一連のログアウト処理として扱う
  - action 成功時に UI 側は `ref.handleAsyncValue` の `complete:` から `LoginRoute().go(context)` で back stack を置き換える
  - Hosted UI logout または local secure state 削除の失敗は `handleAsyncValue` の error 経路で `AlertDialogSheet.error` を出し、プロフィール編集画面に留める。`AsyncValue` を直接 `listen` しない
  - Hosted UI logout が失敗した場合は `LogoutUseCase` を呼ばず、local secure state と in-memory session を維持する
  - `ProfileEditPage` の root は肥大化させず、ログアウトボタン / 確認 UI が中規模になる場合は `ui/components/` へ切り出す
- Routing
  - 画面から URL 文字列を直接扱わず、typed route を使う
  - 明示ログアウト成功時は `LoginRoute().go(context)` を基本とする
  - session invalid を検知した場合も、session clear 後に `LoginRoute` または `AuthGateRoute` へ `go` 遷移し、認証後画面を back stack に残さない

### global auth failure handler

認証付き画面全体で `AuthException` を共通処理する handler を #366 の実装範囲に含める。各画面は 401 時の session 削除や routing を個別実装せず、共通 handler を経由する。

- 責務
  - 保存済み session 削除（`LogoutUseCase.execute()`）
  - in-memory state の clear（`AuthSessionController.clear()`）
  - `LoginRoute` または `AuthGateRoute` への `go` 遷移（back stack を残さない）
- トリガ
  - `AuthException`（Connect `unauthenticated` と `oauth2.AuthorizationException` 経由のもの）のみを対象とする
  - `NetworkException`、`UnknownDomainException`、その他の `AppException` は対象外（自動ログアウトしない）
- 配置と実装手段（推奨と選択肢）
  - **推奨: Riverpod の `ProviderObserver` で全 Provider の `AsyncError` を観測し、`AuthException` を検知したら handler を呼ぶ**。controller 横断で漏れなく拾え、画面側の listener 重複が不要になる
  - 代替案: GoRouter の `redirect` で `AuthSessionController` の state 変化を監視する。handler 内で controller を `unauthenticated` に遷移させる構造になり、画面側の遷移トリガが routing 層に閉じる
  - 代替案: Connect transport interceptor で `unauthenticated` を検知して handler を呼ぶ。Cognito `/oauth2/token` の `oauth2.AuthorizationException` を別ルートで拾う必要があり、経路が二重化する
  - いずれでも 1 リクエスト中で複数 Provider が同時に `AuthException` を返したときに **handler が最大 1 回しか走らない**ように冪等化する（実行中フラグまたは session state による guard）
- handler 起動中の画面挙動
  - 進行中 Controller の `AsyncValue.error(AuthException)` は `handleAsyncValue` のエラーダイアログ対象から除外し、handler の routing と二重発火させない
  - 既に `AuthSessionController` が `unauthenticated` の状態で `AuthException` を再受信した場合は no-op とする
- AuthGate 上で `AuthException` を捕まえた場合は既存 `AuthGateController.restartLogin()` 系の経路に乗り、global handler を二重に走らせない

## 12. テスト観点

- `LogoutUseCase`
  - `AuthRepository.logout()` を 1 回呼び、repository 失敗時に例外を握り潰さない
  - 既に session が無い状態で呼んでも例外なく完了する（冪等性）
- `AuthRepositoryImpl.logout()`
  - `SecureStorage.clear()` で secure storage 全体を削除し、install guard key だけを current install として書き戻す
  - 保存済み `LoginSession` と pending login transaction が残らない
  - 削除失敗時に `AppException` 系へ変換される（SecureStorage I/O 失敗は `UnknownDomainException` に丸まる）
- logout action / controller
  - 実行中は二重実行できない
  - 成功時に `AuthSessionController.clear()` が呼ばれ、失敗時は session controller を先に clear しない
  - `COGNITO_URL` と `AUTH_LOGOUT_REDIRECT_URI` が空でない場合に Hosted UI logout endpoint を external user-agent で開き、成功後だけ local secure state を削除する
  - Hosted UI logout 失敗時は `LogoutUseCase.execute()` を呼ばず、local secure state と in-memory session を維持する
  - logout callback を受けても `completeAuthorizationCallback` が呼ばれない
- `EditProfilePage`
  - 自分プロフィールの編集画面（`profile.isLoginUser == true`）だけログアウト導線を表示し、他ユーザー表示 / `loading` / `error` / `identity unavailable` では非表示
  - 確認ダイアログで cancel した場合、`LogoutUseCase.execute()` は呼ばれず session は維持される
  - ログアウト成功時に `LoginPage` へ `go` 遷移し、戻る操作で認証後画面へ戻れない
  - ログアウト失敗時にエラー表示が出て再試行できる
- 401 / 認証失敗 / global auth failure handler
  - `AuthException`（Connect `unauthenticated` 経由、`oauth2.AuthorizationException` 由来 = Refresh Token grant 失敗 を含む）で session を削除して再ログイン導線へ進む
  - 複数 Provider が同時に `AuthException` を返しても handler 本体は最大 1 回しか実行されない（冪等性）
  - 認証付き画面全体で同じ handler を通り、画面ごとの挙動差が出ない
  - `NetworkException` / `UnknownDomainException` では自動ログアウトしない

## 13. 今回やらないこと

- backend / ml の変更
- 新規 logout API の追加
- Refresh Token revoke / token revocation
- Cognito User Pool / App Client / sign-out URL 設定変更
- ログアウト後のオンボーディングやプロフィール初期入力への分岐
- analytics event の正式定義

## 14. 未確定事項

- Figma 上のログアウトボタン最終配置（現状はプロフィール編集画面下部。最終的に専用設定画面へ移すかは未定）

### MVP 範囲外とした項目に残るリスク

Refresh Token revoke / backend 側 session invalidate を MVP では実装しないことで、次のリスクを認識して受容する。判断の正本は `../../../docs/MVP_SCOPE.md` と `../../../docs/SECURITY.md` を参照する。

- Hosted UI logout が失敗 / cancel された場合、local secure state を維持するため端末上はログイン済みのまま残る
- Refresh Token は端末から削除されるが Cognito 側では引き続き有効なため、漏洩時の即時失効はできない
- backend 側に session 状態を持たないため、他端末で session を invalidate する手段が無い
