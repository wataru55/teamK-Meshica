# マッチメイキング MVP（mobile 観点）

> Status: Draft
> 関連 issue: #479 / #441
> 関連 PR: #473
> 進捗・実施ステップ: `../../../docs/exec-plans/active/2026-05-01-mobile-matchmaking-start-location.md`

mobile 観点でマッチメイキング MVP を定義するドキュメントです。
画面の細かな見た目は Figma と `../reference/DESIGN.md` を正とし、本書では画面状態、導線、実装境界、backend 依存を定義します。
共通テンプレートは `../reference/feature_template.md` を参照してください。

## 1. このタスクの目的

- ホーム画面のマッチ開始 CTA から、位置情報つき `StartMatchmakingV2`、マッチ成立後のグループチャット導線までを 1 本のユーザージャーニーとして固定する
- `MatchmakingService.SubscribeMyMatchmakingStatus`、`StartMatchmakingV2` の stream、`CancelMatchmaking`、`InteractionService.ListPartyParticipants` を使った mobile 側の状態遷移を明文化する
- マッチング開始時に端末現在地を付与し、位置情報 permission / 取得失敗時はマッチング開始へ進めない仕様を固定する

## 2. 今回の担当領域

- `mobile`

## 3. 今回編集してよい範囲

- `mobile/` 配下のみ
- 他領域への依存は `mobile/docs/` または `docs/exec-plans/active/` に記録し、`backend/` `ml/` `proto/` は直接編集しない

## 4. 参照する共通 docs

- `../../AGENTS.md`
- `../../ARCHITECTURE.md`
- `../../../docs/MVP_SCOPE.md`
- `../../../docs/FRONTEND.md`
- `../../../docs/RELIABILITY.md`
- `../../../docs/product-specs/mvp-core-flows.md`
- `../reference/DESIGN.md`
- `../reference/routing.md`
- `./location.md`
- `../../../docs/exec-plans/active/2026-05-01-mobile-matchmaking-start-location.md`
- `../../../proto/public/matchmaking/v1/matchmaking.proto`
- `../../../proto/public/interaction/v1/interaction.proto`
- https://github.com/CARookiesTraining2026/fresh26-team-k/pull/473
- `./home.md`
- `./chat.md`
- `../../lib/presentation/pages/matchmaking/ui/matchmaking_page.dart`
- `../../lib/presentation/components/profile_image_icon.dart`
- `../../lib/core/routing/app_router_main_tab_routes.dart`
- `../../lib/core/routing/app_router_top_level_routes.dart`

## 5. 今回扱う機能範囲
- `HomePage` のマッチ開始 CTA 押下から `MatchmakingPage` 表示までの受け渡し
- `MatchmakingPage` Appear 時の位置情報 permission 確認、現在地取得、`StartMatchmakingV2` stream 開始
- Searching 中のキャンセル導線
- `party_id` 受信後の `ListPartyParticipants` 実行
- `ListPartyParticipantsResponse.users[*].avatar_url` の読み込み完了後に Matched 状態へ切り替えるフロー
- Matched 状態からグループチャット画面へ遷移する導線
- 初回参加、待機中の再入、subscribe 切断後の再同期、通信失敗、位置情報 failure 時の状態定義

## 6. 画面一覧

- `HomePage`（`lib/presentation/pages/home/ui/home_page.dart`）
  - 画面 Appear 時に `MatchmakingServiceClient.subscribeMyMatchmakingStatus(SubscribeMyMatchmakingStatusRequest())` の購読を開始する
  - `SubscribeMyMatchmakingStatusResponse.status == WAITING` の場合は、ホーム画面を描画しきる前に `MatchmakingRoute` へ自動遷移する
  - `SubscribeMyMatchmakingStatusResponse.status == NONE` の場合のみ、マッチ開始 CTA 押下で位置情報 permission を確認し、未許可なら OS の permission request を完了してから `MatchmakingRoute().push<void>(context)` を呼ぶ
  - `StartMatchmakingV2` と現在地取得の実行責務は `MatchmakingPage` 側に置き、Home 側では現在地を取得しない
- `MatchmakingPage`（`lib/presentation/pages/matchmaking/ui/matchmaking_page.dart`）
  - Route は top-level の `/matchmaking` とし、`StatefulShellRoute` 配下へは置かない
  - 画面 Appear を契機に位置情報 permission を確認し、実行直前の現在地を取得してから `MatchmakingServiceClient.startMatchmakingV2(StartMatchmakingV2Request(latitude, longitude))` を開始する
  - permission が `deniedForever` / `unableToDetermine`、または現在地取得が失敗した場合は `StartMatchmakingV2` を呼ばない
  - responseでは`party_id`が返る
  - 表示中はメインタブ shell の外側で全画面表示し、ホームへ戻る導線が `CancelMatchmaking` を迂回しないようにする
  - Searching 状態ではキャンセルボタンを表示し、押下時に `cancelMatchmaking` を実行してホームへ戻る
  - `party_id` 受信後は `InteractionServiceClient.listPartyParticipants(ListPartyParticipantsRequest` を 1 回実行する
  - 参加者情報と `avatar_url` の読み込み完了後に Matched 状態へ切り替える
  - Matched 状態では `GroupChatRoute(groupId: partyId)` でチャット画面へ置換遷移できるようにする
  - `StartMatchmakingV2` の subscribe が切断されても、それ自体は backend 側の待機終了やマッチ失敗を意味しない
- `ChatPage`（`lib/pages/chat_page.dart`）
  - route から受け取る `partyId` を、チャット対象グループの ID として扱う
  - matchmaking 画面からの遷移時は、この `partyId` を backend の `party_id` と同一値として次画面へ受け渡す

## 7. ユーザージャーニー

1. ユーザーが `HomePage` を開く、または `HomePage` に戻る
2. `HomePage` の Appear を契機に `MatchmakingServiceClient.subscribeMyMatchmakingStatus(SubscribeMyMatchmakingStatusRequest())` の購読を開始する
3. `SubscribeMyMatchmakingStatusResponse.status == NONE` の場合、ユーザーが `HomePage` のマッチ開始 CTA を押す
4. `SubscribeMyMatchmakingStatusResponse.status == WAITING` の場合、ホーム画面を描画しきる前に `MatchmakingRoute` へ自動遷移する
5. CTA 押下時は遷移前に `CheckDeviceLocationPermissionUseCase` で permission を確認し、`denied` なら `RequestDeviceLocationPermissionUseCase` で OS の permission request を行う
6. permission が `whileInUse` / `always` になった場合のみ `MatchmakingRoute` へ遷移し、`deniedForever` / `unableToDetermine` / request 後も拒否の場合は遷移しない
7. `MatchmakingRoute` へ遷移し、`MatchmakingPage` の初期化を開始する
8. `MatchmakingPage` の Appear を契機に `CheckDeviceLocationPermissionUseCase` で現在地取得へ進める permission かを確認する
9. permission が `deniedForever` / `unableToDetermine`、または permission check が失敗した場合は `StartMatchmakingV2` を呼ばず、位置情報が必要な error state を表示する
10. permission が取得可能な状態なら `FetchCurrentDeviceLocationUseCase` で現在地を 1 回取得する。`denied` は OS の permission request へ進める余地があるため、`location.md` と buddy action と同じく取得処理へ進める
11. 現在地取得に失敗した場合は `StartMatchmakingV2` を呼ばず、reason に応じた位置情報 error state を表示する
12. 現在地取得に成功したら `MatchmakingServiceClient.startMatchmakingV2(StartMatchmakingV2Request(latitude, longitude))` を開始し、stream を購読する
13. `party_id` をまだ受け取っていない間は Searching 状態を表示する
14. Searching 状態ではキャンセルボタンを表示し、押下時に `MatchmakingServiceClient.cancelMatchmaking(CancelMatchmakingRequest())` を実行する
15. キャンセル時は `StartMatchmakingV2` の購読を終了し、`HomeTabRoute` へ戻る
16. `StartMatchmakingResponse.party_id` を含む response を受け取ったら、stream の待機を終える
17. 受け取った `party_id` をそのまま `ListPartyParticipantsRequest.party_id` に入れて `InteractionServiceClient.listPartyParticipants(...)` を 1 回実行する
18. `ListPartyParticipantsResponse.users` を受け取ったら、各 `User.avatar_url` を読み込み、画面表示に必要なアバターを準備する
19. 参加者情報取得と avatar 読み込みが完了した時点で通信を終了し、画面を Matched 状態へ切り替える
20. waiting 中に `StartMatchmakingV2` の subscribe が通信断や app lifecycle 変更で切断されても、mobile はそれを backend 側の待機終了とは扱わない
21. `MatchmakingPage` が再び Appear した場合、または再接続で `StartMatchmakingV2` を再実行する場合は、その実行直前に現在地を再取得し、古い緯度経度を使い回さない
22. `HomePage` に戻った場合は `subscribeMyMatchmakingStatus` の最新 status で再同期し、`WAITING` なら再び `MatchmakingRoute` へ自動遷移する
23. Matched 状態では、参加メンバー全員のアバターを表示し、キャンセルボタンを非表示にする
24. ユーザーが `グループチャットへ` ボタンを押す
25. `GroupChatRoute(groupId: partyId)` でマッチング画面を置き換えてチャット画面へ遷移する

## 8. 画面・状態

### `MatchmakingPage`

- `locationChecking`
  - `StartMatchmakingV2` 開始前に permission 確認または現在地取得を行っている状態
  - 画面は Searching と同じ待機トーンを維持してよいが、`StartMatchmakingV2` 未開始のためキャンセルボタンは表示しない
  - permission check だけで権限リクエストは行わず、実際の権限リクエストは `FetchCurrentDeviceLocationUseCase` 側に委ねる
- `locationRequired`
  - `CheckDeviceLocationPermissionUseCase` が `deniedForever` / `unableToDetermine` を返した、または permission check 自体が失敗した状態
  - `StartMatchmakingV2` は呼ばない
  - `ErrorStateView` で位置情報が必要な旨を表示し、ホームへ戻れる状態にする
  - `HomePage` の `SubscribeMyMatchmakingStatus == WAITING` による自動遷移後なら、ホームへ戻る CTA 押下時に `CancelMatchmaking` を実行してから戻る
- `locationFailure`
  - `FetchCurrentDeviceLocationUseCase` が `DeviceLocationException` を返した状態
  - `permissionDenied` / `serviceDisabled` / `timeout` / `unavailable` の分類は `location.md` を正とする
  - `StartMatchmakingV2` は呼ばず、`CancelMatchmaking` も自動発火しない
  - `HomePage` の `SubscribeMyMatchmakingStatus == WAITING` による自動遷移後なら、ホームへ戻る CTA 押下時に `CancelMatchmaking` を実行してから戻る
- `searching`
  - `StartMatchmakingV2` まだ `party_id`, `ListPartyParticipants` と avatar 読み込みが完了していない状態
  - `HomePage` の `SubscribeMyMatchmakingStatus == WAITING` による自動遷移で入ってきた場合も同じ Searching 状態として扱う
  - 見出しは `Searching...` を表示する
  - 中央にはログイン中ユーザーのアバターを表示する
  - 周囲のメンバースロットは未確定プレースホルダーとして表示する
  - 画面下部にはキャンセルボタンを表示する
  - `StartMatchmakingV2` stream は`party_id`を取得した時点で待機終了扱いとする
  - 画面は Searching レイアウトを維持してよいが、`party_id`を取得した時点でキャンセルボタンは表示しない
  - `ListPartyParticipants` は 1 回だけ実行し、同じ `party_id` で重複発火させない
  - 各 `avatar_url` の読み込み完了を待ってから Matched へ進む
  - `StartMatchmakingV2` の subscribe が切断されても、自動で `CancelMatchmaking` を呼ばず backend 側の待機継続を前提に再接続・再同期する
  - 再接続で `StartMatchmakingV2` を再実行する場合は現在地を再取得し、前回 request の緯度経度を使い回さない
- `matched`
  - `ListPartyParticipantsResponse.users` の取得と avatar 読み込みが完了した状態
  - 見出しは `Matched!!` を表示する
  - `users` に含まれるメンバー全員のアバターを表示する
  - キャンセルボタンは表示しない
  - `グループチャットへ` ボタンを表示する
  - ボタン押下時に `partyId` をチャット画面へ渡す
- `error`
  - 次のいずれかが失敗した場合は error 扱いにする
    - `StartMatchmakingV2` の開始
    - stream 購読中の通信失敗
    - `party_id` 受信後の `ListPartyParticipants`
    - avatar 読み込みに必要な初期化
  - エラー UI は `ErrorStateView` を表示し、下部 CTA からホームへ戻れる状態にする
  - error 発生時は進行中の stream 購読を終了し、ユーザーがホームへ戻れる状態にする
  - stream 購読中の通信失敗でも `CancelMatchmaking` は自動発火しない。ユーザーが `HomePage` に戻った時点で `SubscribeMyMatchmakingStatus` により backend 側の待機状態を再同期する
- `empty`
  - 発生しない扱い
  - `ListPartyParticipantsResponse.users` が 0 件のときは empty ではなく想定外レスポンスとして error に倒す

## 9. UI 仕様

- 見た目のトーン、余白、タイポグラフィは `../reference/DESIGN.md` と現行 `MatchmakingPage` 実装を正とする
- Searching 中は `Searching...` の見出し、補助コピー、中央の自分アバター、周囲の空スロットを表示する
- Matched 時は `Matched!!` の見出しへ切り替え、プレースホルダーを参加メンバーのアバターに置き換える
- `ListPartyParticipantsResponse.users` にログイン中ユーザー自身が含まれる場合は、自分のアバターを中央スロットへ優先配置し、その他メンバーを周囲スロットへ配置する
- 周囲スロットの並び順は `ListPartyParticipantsResponse.users` の返却順をそのまま採用してよい
- `avatar_url` は画像 URL として扱い、描画には `ProfileImageIcon` を使う想定とする
- `ProfileImageIcon` の画像読み込み失敗時はコンポーネント標準の fallback 表示に委ね、画面全体は Matched 状態のまま維持する
- `MatchmakingPage` は top-level route として表示し、メインタブ shell の下タブを背面のホーム側に残す
- Searching 状態でのみキャンセルボタンを表示する
- Matched 状態でのみ `グループチャットへ` ボタンを表示する
- チャット遷移用 ID は UI で再生成せず、`StartMatchmakingResponse.party_id` をそのまま route 引数に渡す

## 10. backend への依存

- 必要な API
  - `MatchmakingService.SubscribeMyMatchmakingStatus(SubscribeMyMatchmakingStatusRequest) returns (stream SubscribeMyMatchmakingStatusResponse)`
  - `MatchmakingService.StartMatchmakingV2(StartMatchmakingV2Request) returns (stream StartMatchmakingResponse)`
  - `MatchmakingService.CancelMatchmaking(CancelMatchmakingRequest)`
  - `InteractionService.ListPartyParticipants(ListPartyParticipantsRequest)`
- 生成 client 上の呼び出し
  - `MatchmakingServiceClient.subscribeMyMatchmakingStatus(SubscribeMyMatchmakingStatusRequest input)`
  - `MatchmakingServiceClient.startMatchmakingV2(StartMatchmakingV2Request input)`
  - `MatchmakingServiceClient.cancelMatchmaking(CancelMatchmakingRequest input)`
  - `InteractionServiceClient.listPartyParticipants(ListPartyParticipantsRequest input)`
- 必要な request / response
  - `SubscribeMyMatchmakingStatusRequest`
  - `SubscribeMyMatchmakingStatusResponse.status`
  - `StartMatchmakingV2Request.latitude`
  - `StartMatchmakingV2Request.longitude`
  - `StartMatchmakingResponse.party_id`
  - `CancelMatchmakingRequest`
  - `CancelMatchmakingResponse`
  - `ListPartyParticipantsRequest.party_id`
  - `ListPartyParticipantsResponse.users`
  - `User.id`
  - `User.name`
  - `User.avatar_url`
- mobile 側の扱い
  - ホーム画面の CTA 押下直後に route 遷移し、`MatchmakingPage` の初期化で permission 確認、現在地取得、`startMatchmakingV2` を開始する
  - `StartMatchmakingV2Request.latitude` / `longitude` は `DeviceLocation.latitude` / `longitude` をそのまま詰める
  - 位置情報を取得できない場合は `StartMatchmakingV2` を呼ばない
  - `StartMatchmakingV2` は waiting 中の再入でも既存の待機フローへ再接続できる前提で扱う
  - `StartMatchmakingV2` の subscribe 切断、画面破棄、app foreground 復帰は backend 側の待機終了を意味しない
  - stream から最初に `party_id` を受け取った時点で match 成立とみなす
  - `party_id` は mobile state 上では `partyId` として保持してよいが、RPC request ではそのまま `party_id` に詰める
  - `ListPartyParticipants` は `party_id` 受信後に 1 回だけ実行する
  - `ListPartyParticipantsResponse.users` はグループ参加者全員を返す前提で扱う
  - `ListPartyParticipantsResponse.users[*].avatar_url` は Matched 表示前に読み込みを開始する
  - `CancelMatchmaking` は Searching 状態のキャンセル操作、または `WAITING` 自動遷移後の location error からホームへ戻る操作で発火し、subscribe 切断や app lifecycle 変更を理由に自動発火しない
  - cancel 完了後は `HomeTabRoute` へ戻り、`StartMatchmakingV2` の購読も終了している必要がある
  - `StartMatchmaking` は旧経路として残っていても、#479 以降の `MatchmakingPage` では使用しない
- proto / backend 前提
  - #473 で `StartMatchmakingV2Request(latitude, longitude)` が追加され、Flutter 生成コードに反映されている必要がある
  - #473 未反映の generated code では `startMatchmakingV2` が `StartMatchmakingRequest` を受けるため、この doc の実装には着手しない
  - バディが既にいる場合に backend がバディ作成時点の位置情報を優先するかどうかは backend 契約として扱い、mobile は常に現在地を request に付与する

## 11. 実装方針

- `HomePage` は `SubscribeMyMatchmakingStatus` による再同期と `MatchmakingRoute` への遷移を担当し、位置情報取得と `StartMatchmakingV2` の I/O は `MatchmakingPage` 側へ閉じ込める
- `MatchmakingPage` 直下で stream を直接扱い続けるのではなく、Repository / UseCase / Controller に permission 確認、現在地取得、購読開始、cancel、participants 取得、avatar preload の責務を分ける
- 画面 state は少なくとも次の情報を 1 つの state に集約する
  - `phase`（`locationChecking` / `locationRequired` / `locationFailure` / `searching` / `resolvingMatch` / `matched` / `error`）
  - `partyId`
  - `participants`
  - `isCancelling`
- `MatchmakingSessionRepository.startMatchmaking` は `DeviceLocation` を引数に取り、Data 層で `StartMatchmakingV2Request(latitude, longitude)` へ変換する
- `StartMatchmakingWithCurrentLocationUseCase` 相当の usecase を追加し、`DeviceLocationRepository.fetchCurrentDeviceLocation()` と `MatchmakingSessionRepository.startMatchmaking(location:)` を合成する
- `MatchmakingPageController` は `CheckDeviceLocationPermissionUseCase` で開始前 permission を確認し、開始不可なら stream を作らず location 系 state へ倒す
- `denied` は OS permission request へ進める余地があるため、buddy action と同じく `FetchCurrentDeviceLocationUseCase` へ進める。`deniedForever` / `unableToDetermine` は開始不可として扱う
- `StartMatchmakingV2` の stream は `party_id` を 1 回受け取ったら listening を終了し、以降の通信は `ListPartyParticipants` だけに絞る
- 再接続で `StartMatchmakingV2` を再実行するたびに現在地を再取得し、前回取得値を controller state や local storage に保持しない
- `ListPartyParticipants` の成功後、avatar の preload 完了を待ってから `matched` へ遷移する
- avatar preload は `precacheImage` などの View 近傍 API に閉じ込めるか、少なくとも Controller から分離して UI 都合の処理として扱う
- `CancelMatchmaking` 実行時は、先に stream 購読を止めて二重更新を防ぎ、その後 unary RPC を発火する。`StartMatchmakingV2` 未開始の location failure では cancel を自動発火しない。ただし `HomePage` が既に `WAITING` と再同期している場合は、ホームへ戻る CTA で既存待機をキャンセルする
- `グループチャットへ` ボタン押下時の遷移先は `GroupChatRoute(groupId: partyId)` に統一し、マッチング画面を置換する。URL 文字列は手組みしない
- `MatchmakingPage` の見た目は現行実装をベースにし、今回の主眼は state 結線と RPC 配線に置く

## 12. テスト観点

- `HomePage` のマッチ開始 CTA 押下で遷移前に位置情報 permission 確認が行われ、`denied` の場合は permission request 完了後に `MatchmakingRoute` への遷移が発火する
- `HomePage` の permission check / request が `deniedForever` / `unableToDetermine` / request 後拒否を返した場合は、`MatchmakingRoute` へ遷移せず現在地取得も行わない
- `MatchmakingPage` 表示時に位置情報 permission 確認が 1 回行われる
- permission が `deniedForever` / `unableToDetermine` の場合、`startMatchmakingV2` と `cancelMatchmaking` が呼ばれず location required state になる
- permission が `denied` / `whileInUse` / `always` の場合、現在地取得へ進む
- 現在地取得成功後に `startMatchmakingV2` が 1 回だけ呼ばれ、`StartMatchmakingV2Request.latitude` / `longitude` に `DeviceLocation` の値が入る
- 現在地取得失敗時は `startMatchmakingV2` と `cancelMatchmaking` が呼ばれず location failure state になる
- Searching 状態では `Searching...` とキャンセルボタンが表示される
- `MatchmakingPage` 表示中は top-level route がメインタブ shell を覆い、下タブが前面に表示されない
- Searching 状態では `グループチャットへ` ボタンが表示されない
- キャンセルボタン押下で `cancelMatchmaking` が発火し、`startMatchmakingV2` の購読が終了し、ホームへ戻る
- `StartMatchmakingV2` の subscribe が切断されても `cancelMatchmaking` は自動発火しない
- `StartMatchmakingV2` の通常 network failure / stream 完了から再接続する場合、再実行直前に現在地を再取得する
- `WAITING` 自動遷移後に location required / location failure からホームへ戻る場合、`cancelMatchmaking` が発火して Home 側の waiting state が解除される
- `StartMatchmakingResponse.party_id` 受信後に `ListPartyParticipantsRequest.party_id = party_id` で 1 回だけ `listPartyParticipants` が呼ばれる
- `ListPartyParticipantsResponse.users` の avatar 読み込み完了前には Matched 状態へ遷移しない
- avatar 読み込み完了後に `Matched!!` と参加メンバーのアバターが表示される
- Matched 状態ではキャンセルボタンが表示されない
- Matched 状態で `グループチャットへ` ボタン押下時に `GroupChatRoute(groupId: partyId)` への置換遷移が発火する
- `ListPartyParticipantsResponse.users` が 0 件なら error に倒れる
- `StartMatchmakingV2`、`ListPartyParticipants`、cancel のいずれかが失敗した場合に error UI が表示される
- `ProfileImageIcon` の画像読み込み失敗時も Matched 状態自体は維持され、fallback avatar が表示される

## 13. 今回やらないこと

- `SubscribeWaitingUserCount` の継続購読
- Searching 中の推定待ち時間表示
- マッチング理由や推薦説明の表示
- Matched 後の自動チャット遷移
- チャット画面側の初期化詳細
- analytics event の送信実装
- backend / ml / proto の変更
- 位置情報の local storage 保存、background tracking、継続位置情報取得
- `StartMatchmaking` 旧経路の削除

## 14. 未確定事項

- `StartMatchmakingResponse.party_id` と `InteractionService` 側 request の `party_id` は同一 ID として扱う前提だが、命名は領域ごとに揺れているため docs 上で明示し続ける必要がある
- `ChatPage` 側の route 引数名は現状実装では `groupId`、一部 design doc では `partyId` 表記が残っている
- #473 が merge されるまで、mobile generated code の `StartMatchmakingV2Request` は未反映の可能性がある
- 位置情報 permission / service disabled / timeout それぞれのユーザー向け文言は `location.md` の分類に従うが、最終文言は UI 実装時に既存 error component と合わせて決める

## 15. エージェントに渡す指示の骨子

```text
前提:
- マッチメイキング画面の mobile 仕様は mobile/docs/design-doc/matchmaking-mvp.md を正とする
- ホーム画面からの入口は mobile/docs/design-doc/home.md、チャット遷移先は mobile/docs/design-doc/chat.md を参照する
- 位置情報取得の基盤仕様は mobile/docs/design-doc/location.md を正とする
- StartMatchmakingV2Request(latitude, longitude) は #473 の proto / generated code を前提にする
- 見た目は mobile/docs/reference/DESIGN.md と現行 MatchmakingPage 実装を正とする
- 編集可能なのは mobile/ 配下のみ
- backend / ml / proto は別担当

やってほしいこと:
1. MatchmakingPage 表示時に permission 確認、現在地取得、StartMatchmakingV2 stream 開始をつなぐ
2. location required / location failure / Searching / resolvingMatch / matched / error を実装する
3. Searching 状態での cancel と、party_id 受信後の ListPartyParticipants + avatar preload を配線する
4. Matched 状態で groupId をチャット画面へ渡す導線を実装する
5. 他領域への依存や命名の揺れは prompt ではなく docs に残す
```
