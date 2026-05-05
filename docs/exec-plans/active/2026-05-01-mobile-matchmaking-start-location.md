# 実行計画: mobile matchmaking start location

関連 design doc: `mobile/docs/design-doc/matchmaking-mvp.md`
関連 issue: #479
stack base: #441 (`441-mobile-buddy-invite-actions`)
関連 PR: #473

## 目的

#479 の mobile 対応として、マッチング開始を `StartMatchmakingV2` に切り替え、開始 request に端末の現在地 `latitude` / `longitude` を付与する。位置情報が利用できない場合は、バディ作成導線と同様にマッチング開始へ進めない仕様を design doc に固定する。

## 対象範囲

- `mobile/docs/design-doc/matchmaking-mvp.md` の更新
- `MatchmakingPage` の開始前 permission 確認、現在地取得、`StartMatchmakingV2` 呼び出し方針の定義
- `MatchmakingSessionRepository` / UseCase / Controller の責務境界の定義
- `StartMatchmakingV2Request(latitude, longitude)` への mobile mapping 方針の定義
- location failure / permission failure / reconnect 時の状態定義
- #473 反映後の Flutter 実装
- repository / usecase / controller / widget tests の更新

## スコープ外

- `mobile/lib/data/service/connect/generated/**` の生成コード更新
- backend / proto / ml の変更
- `StartMatchmaking` 旧経路の削除
- 位置情報の local storage 保存、background tracking、継続取得
- analytics event 実装
- commit / push / PR 作成

## 前提

- 仕様の正本は `mobile/docs/design-doc/matchmaking-mvp.md` と `mobile/docs/design-doc/location.md`。
- #473 で `proto/public/matchmaking/v1/matchmaking.proto` に `StartMatchmakingV2Request { double latitude; double longitude; }` が追加され、Flutter generated code に反映される。
- #473 未反映の generated code では `startMatchmakingV2` が `StartMatchmakingRequest` を受けるため、mobile 実装には進まない。
- `FetchCurrentDeviceLocationUseCase` は one-shot 現在地取得を行い、取得結果を local storage に保存しない。
- `CheckDeviceLocationPermissionUseCase` は permission 状態確認だけを行い、権限リクエストや現在地取得は行わない。
- 再接続で `StartMatchmakingV2` を再実行する場合は、前回の緯度経度を使い回さず実行直前に現在地を再取得する。

## issue 対応範囲

- 親/対象 issue: #479 `[FEATURE] マッチング開始にlocationを付与する`
- stack base: #441 `[mobile] バディ招待 QR / コード入力 / 解除 action を実装`
- 今回:
  - `mobile/docs/design-doc/matchmaking-mvp.md` を #479 仕様へ更新
  - 本 exec plan を作成
- 後続:
  - #473 merge / generated code 反映後に mobile 実装
  - `StartMatchmakingWithCurrentLocationUseCase` 相当の追加
  - `MatchmakingSessionRepository.startMatchmaking(location:)` への契約変更
  - repository / usecase / controller / widget tests の追加または更新

## 実施ステップ

1. #441 worktree を base に #479 用 worktree / branch を作成する。
2. #479 / #473 / 既存 `matchmaking-mvp.md` / `location.md` / `buddy.md` / mobile rules を確認する。
3. `matchmaking-mvp.md` に `StartMatchmakingV2`、現在地付与、permission / location failure、backend 依存、実装方針、テスト観点を追記する。
4. 本 exec plan に進捗、前提、未確定事項を design doc から分離して記録する。
5. 後続実装では #473 の generated code 反映後に `make build-runner`、`make analyze`、`make test ENV=mock` を通す。
6. `StartMatchmakingV2Request(latitude, longitude)` 反映後に、`MatchmakingSessionRepository.startMatchmaking(location)` へ契約変更する。
7. `MatchmakingPageController` で permission check、現在地取得、`StartMatchmakingV2` stream 開始を直列化する。
8. permission NG / 現在地取得失敗では `StartMatchmakingV2` と `CancelMatchmaking` を呼ばない state に倒す。

## 検証観点

- `matchmaking-mvp.md` が `StartMatchmaking` ではなく `StartMatchmakingV2` を #479 の開始 API としていること。
- `StartMatchmakingV2Request.latitude` / `longitude` へ `DeviceLocation` を詰める方針が明記されていること。
- permission NG / 現在地取得失敗時に `StartMatchmakingV2` と `CancelMatchmaking` を呼ばないことが状態定義に含まれていること。
- 再接続時に現在地を再取得し、前回値を使い回さないことが明記されていること。
- #473 未反映時は実装に進まない依存関係が残っていること。
- backend / proto / ml を mobile 側で直接変更しないことがスコープ外に明記されていること。

## 未確定事項

- #473 の merge タイミングと、mobile generated code への反映タイミング。
- location failure の最終 UI 文言。分類は `location.md` を正とし、文言は UI 実装時に既存 error component と合わせる。
- `StartMatchmakingUseCase` を置換するか、`StartMatchmakingWithCurrentLocationUseCase` を新設して既存 usecase を薄く残すかは実装時に最小差分で決める。

## 進捗メモ

- 2026-05-01: #441 を base に `/Users/s31316/dev/.worktree/479-mobile-matchmaking-location` を作成。
- 2026-05-01: #479 / #473 と既存 mobile design docs を確認し、`matchmaking-mvp.md` を #479 仕様へ更新。
- 2026-05-05: `origin/develop` を取り込み、`StartMatchmakingV2Request(latitude, longitude)` 反映済み generated code を確認。
- 2026-05-05: `MatchmakingSessionRepository` / `StartMatchmakingUseCase` / `MatchmakingPageController` を現在地付き `StartMatchmakingV2` フローへ更新。
- 2026-05-05: permission NG / location failure state とエラー文言を追加し、関連 unit / widget tests を更新。
- 2026-05-05: `make build-runner`、targeted matchmaking tests、`make analyze`、`make test ENV=mock` が成功。
- 2026-05-05: review 対応として、`WAITING` 自動遷移後の location error からホームへ戻る時に既存待機を cancel する制御とテストを追加。
