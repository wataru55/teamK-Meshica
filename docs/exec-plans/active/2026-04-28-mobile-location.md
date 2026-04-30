# 実行計画: mobile 現在地取得

## 目的

#396 の mobile 対応範囲として、緯度・経度を `DeviceLocation` として mobile 内で扱えるようにする。backend への送信、proto 変更、既存 API request への詰め替えは別機能として完全に分離する。

## 対象範囲

- `mobile/docs/design-doc/location.md` を新規追加する
- `mobile/docs/README.md` の design doc 一覧へ追記する
- 位置情報取得 package として `geolocator` を採用する理由を記録する
- 位置情報取得失敗を表す `AppException` サブクラスと geolocator からの mapping を記録する
- `geolocator` を依存に追加し、iOS / Android の foreground 位置情報 permission を設定する
- `DeviceLocation` / `DeviceLocationPermissionStatus` / `DeviceLocationRepository` / `CheckDeviceLocationPermissionUseCase` / `FetchCurrentDeviceLocationUseCase` / geolocator service / fake repository を追加する
- backend / proto / API request へ接続しないことを scope として明記する

## スコープ外

- backend / proto の直接変更
- backend への位置情報送信
- 既存 API request への位置情報詰め替え
- background 位置情報取得
- 継続的な位置情報 tracking

## 前提

- 仕様は `mobile/docs/design-doc/location.md` を正とする
- 本機能は特定画面やアプリ起動に結線せず、任意の呼び出し元から現在地を 1 回取得できる基盤までを扱う
- 本機能で取得する位置情報は `latitude` / `longitude` のみ
- background permission は使わない
- 取得した位置情報は local storage に保存しない

## issue 対応範囲

- 親 issue: #396
- 今回:
  - `mobile/docs/design-doc/location.md` の作成
  - 本 exec plan の作成
  - `mobile/docs/README.md` への追記
  - `mobile/pubspec.yaml` への `geolocator` 追加と platform permission 設定
  - `DeviceLocation` / `DeviceLocationPermissionStatus` DomainModel / Repository / UseCase / geolocator service の追加
  - Repository / UseCase / mock override の unit test 追加
- 後続候補:
  - backend / proto 側の位置情報送信契約の design doc 作成
  - 取得した `DeviceLocation` を既存 API request へ接続する mobile design doc 作成
  - 各呼び出し元から現在地取得を呼ぶ結線
  - 位置情報権限拒否・恒久拒否・サービス無効・timeout の UI / test 追加

## 実施ステップ

1. mobile docs と package 方針を確認する
2. `mobile/docs/design-doc/location.md` に目的、取得シーケンスと結果状態、エラー定義、backend 非依存、package 選定、実装方針、テスト観点を記述する
3. `docs/exec-plans/active/2026-04-28-mobile-location.md` を作成し、進捗と未確定事項を design doc から分離する
4. `mobile/docs/README.md` の design doc 一覧とステータス表を更新する
5. `geolocator` dependency、platform permission、permission check / 現在地取得の domain / data / usecase / DI を追加する
6. Repository / UseCase / mock override の unit test を追加し、`flutter analyze` と対象 test を通す
7. 後続の送信機能は別 design doc / exec plan で API 契約と mapper を定義する

## 検証観点

- `location.md` から、現在地取得のタイミングが特定画面やアプリ起動に固定されないことを読み取れること
- 取得対象が緯度・経度のみであることが明示されていること
- `geolocator` の選定理由が、サービス有効確認、権限確認、現在位置取得、background 不使用の前提を含んでいること
- 位置情報取得失敗の `AppException` サブクラス名、再試行可否、設定誘導要否、geolocator からの mapping が明記されていること
- backend 送信、proto 変更、既存 API request への詰め替えが scope 外として明記されていること
- 位置情報権限拒否、恒久拒否、位置情報サービス無効、timeout の扱いが状態として分かれていること
- 位置情報を local storage に保存しないこと、background tracking をしないことが明示されていること
- `mobile/docs/README.md` から `design-doc/location.md` へ辿れること

## 未確定事項

- どの画面・機能がどのタイミングで `FetchCurrentDeviceLocationUseCase` を呼ぶか
- 呼び出し元ごとの重複抑制、cache、foreground 復帰時や手動 refresh 時の再取得方針
- 呼び出し元 UI の権限説明文と設定誘導文言
- 取得成功後にどの後続機能へ `DeviceLocation` を渡すか

## 進捗メモ

- 2026-04-28: `mobile/docs/design-doc/location.md` と本 exec plan を追加し、現在地取得の mobile 仕様を Draft として作成
- 2026-04-28: `geolocator` 14.0.2、foreground permission、`DeviceLocation`、Repository / UseCase / service / fake、unit test を追加。one-shot 取得は `LocationAccuracy.medium`、`timeLimit: 10s` に固定
- 2026-04-28: 現在地取得とは独立した `CheckDeviceLocationPermissionUseCase` と `DeviceLocationPermissionStatus` を追加。permission check は権限リクエスト・サービス有効確認・現在位置取得を行わない
