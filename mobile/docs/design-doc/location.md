# 現在地取得（mobile 観点）

> Status: Draft
> 関連 issue: #396
> 進捗・未確定事項・実施ステップ: `../../../docs/exec-plans/active/2026-04-28-mobile-location.md`

mobile 観点で、任意のタイミングで端末の現在地（緯度・経度）を取得する仕様を定義する。本書では端末位置情報の取得、権限、取得結果のアプリ内表現までを扱い、backend 送信、proto 変更、既存 API request への詰め替え、特定画面への結線は扱わない。

## 1. 目的

- #396 の mobile 対応として、任意のタイミングで端末の現在位置を緯度・経度として取得するベースを作る
- 取得結果を `DeviceLocation` として mobile 内で扱える境界を定義する
- 位置情報取得ライブラリとして `geolocator` を採用し、権限失敗時の扱いと実装境界を mobile docs に残す

## 2. 担当領域と編集範囲

- 担当: `mobile`
- 編集可: `mobile/` 配下、および `docs/exec-plans/active/2026-04-28-mobile-location.md`
- 編集不可: `backend/` / `ml/` / `proto/`

## 3. 参照する共通 docs

- `../../AGENTS.md` / `../../ARCHITECTURE.md`
- `../../../docs/MVP_SCOPE.md` / `../../../docs/product-specs/mvp-core-flows.md`
- `../rules/architecture.md` / `../rules/layout.md` / `../rules/errors.md` / `../rules/coding.md`
- `../reference/packages.md`

## 4. 機能範囲

扱うもの:

- 任意の呼び出し元から呼べる、現在位置 1 回取得の基盤
- 任意の呼び出し元から呼べる、現在の位置情報 permission 状態確認の基盤
- foreground での one-shot 取得
- `geolocator` による位置情報サービス有効確認、権限確認、権限リクエスト、現在位置取得
- 取得した `latitude` / `longitude` を `DeviceLocation` として mobile 内で返す

扱わないもの（詳細は §10「やらないこと」）:

- 特定画面・アプリ起動への自動結線
- backend 連携・proto 変更・API request への詰め替え
- background 取得、継続 tracking、local storage 保存、analytics への緯度経度記録、reverse geocoding

## 5. 取得シーケンス

専用画面は作らず、permission 状態確認と現在位置取得の共通シーケンスのみを定義する。呼び出し元画面での loading / error / retry / 設定誘導の表示は、呼び出し元または後続 design doc で定義する。

`CheckDeviceLocationPermissionUseCase` は事前説明 UI や設定誘導の分岐など、現在地取得を開始する前に permission 状態だけを知りたい呼び出し元向けに用意する。現在地取得のための権限リクエストは `FetchCurrentDeviceLocationUseCase` 側の責務とし、permission check だけでは permission dialog を出さない。

### Permission 状態確認シーケンス

1. 呼び出し元が `CheckDeviceLocationPermissionUseCase` を呼ぶ
2. Repository が `Geolocator.checkPermission()` で現在の permission 状態だけを確認する
3. `geolocator.LocationPermission` を `DeviceLocationPermissionStatus` へ変換して返す
4. 権限リクエスト、位置情報サービス有効確認、現在位置取得は行わない
5. SDK / platform 例外は、呼び出し元が区別できる `DeviceLocationException` として返す

permission check の戻り値:

| `DeviceLocationPermissionStatus` | 内容 | 現在地取得へ進めるか |
| --- | --- | --- |
| `denied` | 位置情報権限が拒否されている。取得 usecase 側で request 可能 | 状態次第 |
| `deniedForever` | 位置情報権限が恒久拒否されている | 不可 |
| `whileInUse` | アプリ使用中のみ許可されている | 可 |
| `always` | 常時許可されている。foreground one-shot 取得では許可済みとして扱う | 可 |
| `unableToDetermine` | permission 状態を判定できない | 不可 |

permission check で `serviceDisabled` / `timeout` は返さない。サービス有効確認と timeout は現在位置取得時の関心として扱う。

### 現在位置取得シーケンス

1. 呼び出し元が `FetchCurrentDeviceLocationUseCase` を呼ぶ
2. 端末の位置情報サービスが有効か確認する
3. 権限が未許可なら、foreground 利用に必要な権限をリクエストする
4. 権限が許可されていれば、現在位置を 1 回取得する
5. 取得した `latitude` / `longitude` を `DeviceLocation` として返す
6. サービス無効・権限拒否・取得 timeout・SDK / platform 例外は、呼び出し元が区別できる失敗として返す

呼び出し元が結果状態を UI へ写像する際の分類:

| 状態 | 内容 |
| --- | --- |
| `loading` | permission 状態確認、サービス確認、権限確認、現在位置取得のいずれかが進行中 |
| `success` | 緯度・経度を `DeviceLocation` として取得できた |
| `permission denied` | `DeviceLocationException(reason: permissionDenied)` |
| `service disabled` | `DeviceLocationException(reason: serviceDisabled)` |
| `timeout / failure` | `DeviceLocationException(reason: timeout / unavailable)` |

`empty` は発生しない扱い。位置情報の失敗を、特定画面の loading / error state や API stream の切断と混同しない。

## 6. データモデル

### `DeviceLocationPermissionStatus`（DomainModel）

- 配置: `lib/domain/model/device_location_permission_status.dart`
- 値: `denied`, `deniedForever`, `whileInUse`, `always`, `unableToDetermine`
- `geolocator.LocationPermission` を Repository 境界で変換し、Domain / Presentation へ vendor enum を漏らさない
- `CheckDeviceLocationPermissionUseCase` は権限リクエストや現在地取得を行わず、現在の permission 状態だけを返す

### `DeviceLocation`（DomainModel）

- 配置: `lib/domain/model/device_location.dart`
- フィールド: `double latitude`, `double longitude`
- 精度・速度・高度・方角・timestamp は持たせない
- UI 表示用ではなく、端末の現在地取得結果を mobile 内で扱うアプリ内正規モデル

### 取得・保持方針

- 取得タイミングは特定画面・アプリ起動に固定しない。呼び出し元が必要な時に usecase を呼び、1 回の呼び出しにつき 1 回取得する
- 重複抑制・cache・foreground 復帰時や手動 refresh 時の再取得は呼び出し元または後続 design doc で定義する
- local storage / secure storage には保存せず、usecase result など短期間のメモリ上 state としてのみ扱う
- analytics event に緯度・経度を含めない

## 7. エラー定義

位置情報取得の失敗は `lib/core/exception/app_exception.dart` に `DeviceLocationException` を追加して表現する。`geolocator` の `LocationPermission`、`PermissionDeniedException`、`LocationServiceDisabledException`、`PlatformException` など vendor 固有の型は Repository 境界より上へ漏らさない。

既存の `PermissionException` / `NetworkException` へ丸めると位置情報固有の失敗が分かりにくくなるため、専用の `AppException` サブクラスを 1 つ追加する。`geolocator` の例外型と名前衝突しないよう `DeviceLocation` prefix を付ける。

`DeviceLocationException` は `DeviceLocationFailureReason reason`、`message`、`cause`、`stackTrace` を持つ。`message` はログ・監視向けの安定した分類文字列で、UI には直接表示しない。`cause` には元の geolocator / platform 例外、または判定に使った `LocationPermission` enum 値などを保持する。`stackTrace` には Repository 境界で捕捉したスタックトレースを保持する。

| reason | geolocator 側の発生元 | retry | 設定誘導 | message |
| --- | --- | --- | --- | --- |
| `permissionDenied` | `checkPermission` / `requestPermission` が `denied` または `deniedForever`、`getCurrentPosition` の `PermissionDeniedException`。`deniedForever` を含むかどうかでの設定誘導判断は呼び出し元側 design doc | 状態次第 | 必要な場合あり | `device location permission denied` |
| `serviceDisabled` | `isLocationServiceEnabled()` が `false`、または取得中の `LocationServiceDisabledException`。check 後に OS 状態が変わった場合も同分類 | サービス有効化後は可 | 端末の位置情報設定 | `device location service disabled` |
| `timeout` | `getCurrentPosition()` の timeout。実装では `timeLimit` か `Future.timeout` のどちらかに統一する | 可 | 不要 | `device location request timed out` |
| `unavailable` | `checkPermission` / `requestPermission` が `unableToDetermine`、その他の geolocator / platform 例外 | 可 | 不要 | `device location unavailable` |

権限リクエストより前にサービス有効確認を行い、サービス無効時は `serviceDisabled` を先に返す。

## 8. パッケージ選定: `geolocator`

### 選定理由

- サービス有効確認、権限確認・リクエスト、現在位置取得を同一 package に閉じられ、platform channel を mobile 側で直接扱わずに済む
- Flutter 向けの利用実績があり、Android / iOS の権限差分を吸収しやすく、メンテナンスも継続している
- foreground one-shot 取得に絞れば `getPositionStream` 前提の実装を避けられる
- 住所・地名変換は不要なので `geocoding` 等を追加せず、緯度・経度取得に責務を絞れる

### 採用時の制約

- `pubspec.yaml` に `geolocator` を追加する PR では `mobile/docs/reference/packages.md` も更新する
- iOS は `NSLocationWhenInUseUsageDescription` を設定する
- iOS は background location を使わないため、`ios/Podfile` で
  `geolocator_apple` に `BYPASS_PERMISSION_LOCATION_ALWAYS=1` を設定し、
  `NSLocationAlwaysAndWhenInUseUsageDescription` を要求されないビルドにする
- Android は foreground の位置情報取得に必要な permission を manifest に設定する。background location permission は追加しない
- one-shot 取得の実装では Android エミュレータでの安定性と UX を優先し、`LocationAccuracy.high`、`timeLimit: 10s` を使う

## 9. 実装方針

- `geolocator` の SDK 呼び出しは `data/service/` に閉じ込め、Presentation から直接 `Geolocator` を呼ばない
- Domain には `DeviceLocationRepository`、`CheckDeviceLocationPermissionUseCase`、`FetchCurrentDeviceLocationUseCase` を置く。Presentation / Controller からも usecase 経由に限定する
- Repository 境界で `geolocator` 由来の例外と権限拒否を `DeviceLocationException` へ変換する（§7 の表に従う）
- one-shot 取得に限定し、`getPositionStream`、background permission、foreground service、常時取得は使わない
- 呼び出し元固有の画面 state への直接結線、API request 組み立て、proto 生成型への変換は本書の scope に含めない

### 配置想定

```text
lib/
├── core/
│   └── exception/
│       └── app_exception.dart（DeviceLocationException を追加）
├── domain/
│   ├── model/
│   │   ├── device_location.dart
│   │   └── device_location_permission_status.dart
│   ├── repository_interface/
│   │   ├── device_location_repository.dart
│   │   └── providers.dart
│   └── usecase/
│       ├── check_device_location_permission_use_case.dart
│       ├── fetch_current_device_location_use_case.dart
│       └── providers.dart
├── data/
│   ├── service/
│   │   ├── device_location_service.dart
│   │   ├── device_location_service_geolocator.dart
│   │   └── providers.dart
│   └── repository_impl/
│       ├── device_location_repository_impl.dart
│       └── fake/
│           └── mock_device_location_repository.dart
```

既存の matchmaking / waiting count API service interface は拡張しない。

## 10. やらないこと

- backend / proto の変更、backend への位置情報送信、既存 API request への詰め替え
- HomePage など特定画面への自動結線、アプリ起動時・画面初回表示時の自動取得
- 呼び出し元 UI の loading / error / retry / 設定誘導の表示文言
- background 位置情報取得、継続 tracking、foreground service
- reverse geocoding（住所・建物名・地名変換）
- local storage への保存、analytics event への緯度・経度記録
- マッチングロジック側での距離計算、位置情報を使った UI 表示

## 11. テスト観点

### ユニット（`DeviceLocationRepositoryImpl` / `CheckDeviceLocationPermissionUseCase` / `FetchCurrentDeviceLocationUseCase`）

- `checkDeviceLocationPermission` が `LocationPermission` を `DeviceLocationPermissionStatus` へ変換し、権限リクエスト・サービス有効確認・現在位置取得を行わない
- `Position.latitude` / `Position.longitude` を `DeviceLocation` へ変換し、accuracy / altitude / speed / heading / timestamp は持ち込まない
- 権限 `denied` 時に権限リクエストを行い、許可されれば取得へ進む
- §7 の表に従い `permissionDenied` / `serviceDisabled` / `timeout` / `unavailable` へ変換される
- `cause` / `stackTrace` が保持され、geolocator / platform 固有例外が Domain / Presentation に漏れない
- usecase が `DeviceLocation` を返す

### 呼び出し元結線

本書の scope では特定 Controller / Widget への結線テストは追加しない。後続で結線する際は以下を検証する:

- 取得成功後に `DeviceLocation` を取得結果として扱える
- 取得前の `DeviceLocationPermissionStatus` を呼び出し元 UI の説明表示・設定誘導・取得開始可否に写像できる
- `permissionDenied` / `serviceDisabled` / `timeout` / `unavailable` が UI state で必要十分に扱われる
- 呼び出し元の再描画や lifecycle による重複取得が発生しない

## 12. 未確定事項

- どの画面・機能がどのタイミングで `FetchCurrentDeviceLocationUseCase` を呼ぶか
- 呼び出し元ごとの重複抑制・cache・foreground 復帰時や手動 refresh 時の再取得方針
- 呼び出し元 UI の権限説明文と設定誘導文言
- 取得成功後にどの後続機能へ `DeviceLocation` を渡すか
