# バディ機能（mobile 観点）

> Status: Draft
> 関連 issue: #289 / #278
> 関連 PR: #358 / #367 / #401（いずれも merge 済み。最新 develop の proto を正とする）
> 進捗・実施ステップ: `../../../docs/exec-plans/active/2026-04-23-mobile-buddy-api.md`

mobile のバディカード表示と、招待コード / QR / コード入力によるバディ作成、解除 action の仕様を定義する。ホーム画面全体の page-level state と `SubscribeMyMatchmakingStatus` 購読は `home.md` が所有し、本書は `HomePageState.activityStatus.myBuddy` を受け取った後の buddy view-local な責務を扱う。

## 1. 目的と範囲

- `SubscribeMyMatchmakingStatus` 由来の `MyBuddy` をバディカードへ反映する
- `CreateMyInviteCode` / `CreateBuddyByInviteCode` / `DeleteMyBuddy` の mobile 側 action state を固定する
- QR 読み取りと 6 文字 uppercase hex code 手入力を同じ `CreateBuddyByInviteCode(code, latitude, longitude)` に集約する
- page-level loading / error と buddy view-local failure を分離する

スコープ外:

- 候補検索、一覧からの相手選択、`user_id` 直接指定の作成導線
- backend / ml / proto の変更
- app link / deep link の本番実装

## 2. 参照

- `./home.md`: `SubscribeMyMatchmakingStatus` 購読、`HomePageState`、page-level loading / error
- `./location.md`: 位置情報 permission / location error の UX
- `./profile.md`: `Profile` モデル
- `../reference/riverpod_action_provider.md`: action provider 方針
- `../reference/exception_types.md`: exception 方針
- `../reference/packages.md`: 使用 package
- `../../../proto/public/matchmaking/v1/matchmaking.proto`
- `../../../proto/public/community/v1/user.proto`
- `../../../backend/docs/design-doc/buddy-invite.md`: backend 側 error code 契約

## 3. 画面と導線

### HomePage 内バディカード

- 表示ソースは `HomePageState.activityStatus.myBuddy`
- `none` / `failed`: 未連携カードを表示し、`バディを組む` CTA を有効にする
- `success`: linked card を表示し、相手名、avatar、`バディ済み` ラベル、`解除` button を出す
- buddy fields の contract error はカード近傍の failure として扱い、HomePage 全体の error にはしない
- `failed` 遷移エッジ通知の所有者は `home.md` の Home Controller（§9 参照）

### 招待コード表示 dialog

- 起動前に `CheckDeviceLocationPermissionUseCase` で permission を確認する
- permission NG の場合は dialog を開かず、`location.md` に従って SnackBar で誘導する
- permission OK の場合に dialog を開き、`FetchCurrentDeviceLocationUseCase` で現在地を取得してから `CreateMyInviteCode` を呼ぶ
- 成功時は `code` と `expiresAt` を表示し、`pretty_qr_code` で raw `code` を QR 描画する
- 期限切れ表示は UI hint として扱い、最終判定は `CreateBuddyByInviteCode` の backend 応答を正とする
- 期限切れ表示状態では自動再取得せず、ユーザーが再取得 CTA を押したときに `CreateMyInviteCode` を再実行する

### コード入力 / QR 読み取り dialog

- 起動前の位置情報 permission 確認は招待コード表示 dialog と同じ
- 手入力または `mobile_scanner` の読み取り結果を 6 文字 uppercase hex `code` に正規化する
- 送信時に現在地を再取得し、`CreateBuddyByInviteCode(code, latitude, longitude)` を呼ぶ
- `CreateBuddyByInviteCode` の RPC error は dialog 内 inline error とし、dialog 外の SnackBar / popup は出さない

### 解除

- `解除` button 押下時は `ConfirmAlertDialogSheet` を必ず表示する
- 確定時だけ `DeleteMyBuddy` を実行する
- 成功後も local state を未連携へ更新せず、stream の後続 event を待つ
- 失敗時は `AppSuccessSnackBar` の error variant で通知する

## 4. 状態

### バディカード

| 状態 | 条件 | 表示 / 振る舞い |
| --- | --- | --- |
| `loading` | HomePage 初期 loading | CTA 無効。カード単独では stream 購読しない |
| `unlinked` | `MyBuddyStatus.none` | 未連携カード、CTA 有効 |
| `failed` | `MyBuddyStatus.failed` | 未連携カード、CTA 有効。`home.md` 側で遷移エッジ SnackBar を 1 回出す |
| `linked` | `MyBuddyStatus.success` | linked card。相手 profile を join して表示 |
| `submitting` | 招待コード発行 / 作成 / 解除中 | 各 action provider の `AsyncValue` に独立して紐づく。同一導線内の二重実行のみ抑止する（招待コード発行中は招待コード再取得 CTA を無効化、解除中は解除確定 CTA を無効化） |
| `contract error` | buddy status と `buddy` presence の不整合など | buddy view-local failure。page-level error にしない |

`MyBuddyStatus.failed` の意図: backend が「buddy 状態の取得 / 作成解決ができない」「現在地が遠い等の業務条件で成立不可」と判断した *valid response*。エラーではないため未連携カードと操作可能 CTA を維持し、ユーザーに再試行余地を残す。

### dialog 内 error

- `error (location)`: 現在地取得失敗。文言と retry / 設定誘導は `location.md` に従う
- `error (rpc)`: 招待コード発行失敗、コード形式不正、期限切れ、自己招待、既存バディあり等。dialog 内 inline error として表示する（文言は §5「error code 方針」参照）
- cancel / close 時は dialog scope の `autoDispose` で action provider を破棄し、cancel された RPC の `RequestCanceledException` は UI に出さない

## 5. API 契約

### 状態取得

- API: `MatchmakingService.SubscribeMyMatchmakingStatus`
- owner: `home.md` の `UserActivityStatusRepository`
- response: `status`, `buddy_status`, `optional buddy`
- mapping:
  - `BUDDY_STATUS_NONE` -> `MyBuddy(status: none, buddy: null)`
  - `BUDDY_STATUS_FAILED` -> `MyBuddy(status: failed, buddy: null)`
  - `BUDDY_STATUS_SUCCESS` + `hasBuddy()` -> `MyBuddy(status: success, buddy: BuddyInfo(...))`
  - `UNSPECIFIED`、未知値、presence 不整合 -> `ValidationException`
- buddy の `ValidationException` は `watchMyBuddy()` 側にだけ流し、`watchMyActivityStatus()` は最後の valid `MyBuddy` を維持する

### 招待コード発行

- API: `MatchmakingService.CreateMyInviteCode`
- request: `latitude`, `longitude`
- response: `code`, `expires_at`
- `code` は 6 文字 uppercase hex 表示と QR payload の唯一の source
- `code` 空、`expires_at` 欠落は `ValidationException`
- 招待コード発行で取得した位置情報はコード送信に使い回さない（distance 判定の鮮度を保つため）

### 招待コードによるバディ作成

- API: `MatchmakingService.CreateBuddyByInviteCode`
- request: `code`, `latitude`, `longitude`
- response: `buddy`
- `hasBuddy() == false` は `ValidationException`
- 成功しても local state を linked にせず、stream の後続 event を正とする
- Connect error は dialog 内 inline error に変換し、dialog 外の SnackBar / popup は出さない（同じ失敗は後続 stream の `BUDDY_STATUS_FAILED` 遷移エッジ SnackBar に集約される）

### error code 方針

`backend/docs/design-doc/buddy-invite.md` の error code 契約に対応する dialog 内 inline error 文言を下表に定義する。`AlreadyExists` など即時リカバリ困難なケースもまず inline で文言を出し、ユーザーが dialog を閉じれば後続 `BUDDY_STATUS_FAILED` SnackBar が補完する。

| 条件 | Connect code | dialog 内 inline error 文言 |
| --- | --- | --- |
| `code` が空 | `InvalidArgument` | コード入力を促す |
| `code` 形式不正 / 不存在 | `InvalidArgument` | コード確認を促す（探索を難しくするため空との文言は寄せる） |
| `code` 期限切れ | `FailedPrecondition` | 利用不可として再取得 / 再入力を促す |
| 自分自身の code | `InvalidArgument` | 自分のコードは使えない旨を表示 |
| 双方の現在地が許容距離外 | `FailedPrecondition` | 近くにいる相手と再度試すよう促す |
| どちらかが waiting 中 | `FailedPrecondition` | マッチング待機中は変更できない旨を表示 |
| どちらかが既にバディあり | `AlreadyExists` | 既に登録済みである旨を表示 |
| DB 障害等 | `Internal` | generic failure に畳む |

### バディ解除

- API: `MatchmakingService.DeleteMyBuddy`
- response body は表示 state に使わない
- 成功しても local state を unlinked にせず、stream の後続 event を正とする
- 失敗は `BUDDY_STATUS_FAILED` には現れないため、action 結果として直接 SnackBar を出す

### 相手プロフィール

- API: `UserService.GetUserProfile(GetUserProfileRequest.user_id = Buddy.buddy_user_id)`
- linked 状態になったら `buddyUserId` で取得し、`BuddyInfo.profile` に join する
- 同じ `buddyUserId` では再取得しない。id が変わった場合だけ profile を破棄して再取得する
- 取得失敗時も linked 状態は維持し、fallback avatar、`バディ情報を読み込めません`、`再読み込み` CTA を表示する
- `is_login_user == true` は validation error

## 6. QR payload

- MVP の payload は raw 6 文字 uppercase hex `code` のみ
- JSON payload、Universal Links、Android App Links、Web fallback は扱わない
- 標準カメラ / 外部 QR reader ではアプリへ自動復帰しない。ユーザーは app 内 scanner または手入力を使う
- カメラ permission request は OS 標準 UI に委ね、独自の事前 permission UI を作らない
- dev / staging の custom scheme 利用可否は `routing.md` に委譲する

## 7. ドメインモデル

- `BuddyInfo` (`lib/domain/model/buddy_info.dart`): `buddyId`, `buddyUserId`, `Profile? profile`
- `MyBuddyStatus` (`lib/domain/model/my_buddy.dart`): `none`, `failed`, `success`
- `MyBuddy` (`lib/domain/model/my_buddy.dart`): `MyBuddyStatus status`, `BuddyInfo? buddy`, `hasBuddy => status == success`
- `BuddyInviteCode` (`lib/domain/model/buddy_invite_code.dart`): `code`, `expiresAt`
- `BuddyViewState` (`lib/presentation/pages/home/state/buddy_view_state.dart`): profile join 状態と buddy contract error のみ保持する。action の submitting / failure は各 action provider の `AsyncValue` を参照する

Invariant:

- `MyBuddyStatus.success` のときだけ `buddy != null`
- `none` / `failed` では `buddy == null`
- `BuddyInfo.profile != null` なら `profile.userId == buddyUserId`

## 8. 実装方針

- ApiService は `MatchmakingApiService` 1 本に集約し、`BuddyApiService` は作らない
- `BuddyRepository` は招待コード発行、コードによる作成、解除を提供する
- UseCase は Repository 単体操作として `CreateMyInviteCodeUseCase` / `CreateBuddyByInviteCodeUseCase` / `DeleteMyBuddyUseCase` を置き、UI action からは `CreateMyInviteCodeWithCurrentLocationUseCase` / `CreateBuddyByInviteCodeWithCurrentLocationUseCase` を使って実行直前の現在地取得を Domain で合成する
- buddy view Controller は `WatchMyBuddyUseCase` を購読し、profile join と buddy contract error を `BuddyViewState` に流す
- action provider は 3 本に分ける:
  - `createMyInviteCodeActionProvider`: `CreateMyInviteCodeWithCurrentLocationUseCase`
  - `createBuddyByInviteCodeActionProvider`: `CreateBuddyByInviteCodeWithCurrentLocationUseCase`
  - `deleteMyBuddyActionProvider`: 確認 dialog 確定後に `DeleteMyBuddy`
- 招待コード dialog とコード入力 dialog の action provider は dialog scope の `autoDispose`
- linked / unlinked の正規表示値は常に `HomePageState.activityStatus.myBuddy`。optimistic update はしない
- avatar は `ProfileImageIcon(size: 48, imageUrl: profile.avatarUrl)` を優先する
- linked card は Figma node `557:226`、招待コード / 入力 dialog は Figma node `552:22` を正とする
- QR 生成は `pretty_qr_code`、QR 読み取りは `mobile_scanner` を使う。カメラ permission request は OS 標準 UI に委ねる。実装時に `pubspec.yaml` と `docs/reference/packages.md` を更新する

## 9. 追加ファイル

```text
lib/
├── domain/
│   ├── model/
│   │   ├── my_buddy.dart
│   │   ├── buddy_info.dart
│   │   └── buddy_invite_code.dart
│   ├── repository_interface/buddy_repository.dart
│   └── usecase/
│       ├── create_my_invite_code_use_case.dart
│       ├── create_my_invite_code_with_current_location_use_case.dart
│       ├── create_buddy_by_invite_code_use_case.dart
│       ├── create_buddy_by_invite_code_with_current_location_use_case.dart
│       └── delete_my_buddy_use_case.dart
├── data/repository_impl/
│   ├── buddy_repository_mapper.dart
│   ├── buddy_repository_impl.dart
│   └── fake/mock_buddy_repository.dart
└── presentation/pages/home/
    ├── state/
    │   ├── buddy_view_state.dart
    │   ├── buddy_view_controller.dart
    │   └── buddy_card_action_providers.dart
    └── ui/components/
        ├── buddy_card_linked.dart
        ├── buddy_invite_code_dialog.dart
        └── buddy_invite_code_input_dialog.dart
```

`MatchmakingApiService`、`UserActivityStatusRepository.watchMyBuddy()`、DI override は既存構成へ追記する。

## 10. テスト観点

- `SubscribeMyMatchmakingStatus` の `buddy_status` / `buddy` presence を `MyBuddy` invariant どおりに変換できる
- buddy contract error が page-level error にならず、buddy view-local error になる
- `failed` 遷移エッジで SnackBar が 1 回だけ表示される（同一 `failed` event の再 emit では出さない）
- 招待コード発行 / コード送信は実行直前に現在地を取得し、取得済み位置を使い回さない
- permission NG では dialog を開かず `location.md` に従って誘導する
- `CreateBuddyByInviteCode` 成功 / `DeleteMyBuddy` 成功後に local state を optimistic update しない
- `CreateBuddyByInviteCode` RPC error は dialog 内 inline error にし、dialog 外 SnackBar / popup は出さない
- §5「error code 方針」の各 Connect code がそれぞれの inline error 文言に変換される
- `DeleteMyBuddy` 失敗は action 結果として SnackBar を出す
- `buddyUserId` 単位で profile 取得をメモ化し、id 変化時だけ再取得する
- profile 取得失敗時も linked 表示を維持し、fallback と再読み込み CTA を出す
- 期限切れ表示状態で自動再取得せず、再取得 CTA で `CreateMyInviteCode` が再実行される
- 端末時計が `expiresAt` を超えていても `CreateBuddyByInviteCode` は実行され、backend 応答が成功なら成立する
- raw code QR の生成 / 読み取り / 正規化ができる。カメラ permission request は OS 標準 UI に委ねられる
- 3 本の action provider はそれぞれ独立した `AsyncValue` を持ち、同一導線内の二重実行のみ抑止できる
- `BuddyService` / `GetMyBuddy` / `CreateBuddy(buddy_user_id)` / `public.buddy.v1` 生成型に依存しない
