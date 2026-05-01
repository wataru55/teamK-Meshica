# 開発者画面（mobile 観点）

mobile 観点で、非 production 環境だけに出す開発者向け画面の導線、表示情報、設定変更、実装境界を定義するドキュメントです。
共通テンプレートは `../reference/feature_template.md` を参照してください。
通常ユーザー向けの見た目やプロフィール体験は `profile.md` を正とし、本書はデバッグ効率化のための隠し導線と状態に絞って記述します。

## Status

- Status: `Draft`
- 関連 issue: `#359 [FEATURE] モバイル開発者画面`
- 対応 exec plan: `../../../docs/exec-plans/active/2026-04-27-mobile-developer-screen-design-doc.md`
- 進捗、未確定事項、実施手順は design doc に書きすぎず exec plan を正とする
- 一時追加: 画像アップロード導線の検証が終わるまで、非 production の `DeveloperScreen` に OS 画像ライブラリ / カメラ picker と編集 UI 起動用の `Image Picker Test` セクションを表示する。永続 feature ではなく、正式なプロフィール画像アップロード導線に置き換わり次第削除する

## 既存実装に関する前提

- `ProfilePage` とプロフィールタブは実装済みで、現状の常設「マイページ」導線は `MainTabScaffold` の `BottomNavigationBar` にあるプロフィールアイコンである
- `currentUserIdProvider` と `currentUserAvatarUrlProvider` は存在するが、auth / profile 実装が未接続の間は `null` を返す
- `AppConfig` は dart-define の `APP_MODE`、`API_BASE_URL`、`AUTH_REDIRECT_URI` を読み、現状は `isMock` のみ公開している。非 production 判定には後続実装で `appMode` または `isProduction` 相当の公開が必要になる
- `PreferencesStorage` / `SecureStorage` の抽象と SDK 実装は存在する。開発者設定のような non-sensitive な値は `PreferencesStorage`、token などの sensitive な値は `SecureStorage` の所有範囲とする
- 見た目の新規デザイン構築は本 issue の主目的ではない。既存 theme / component に揃えた開発補助 UI として実装する

## 他 feature doc との責務分離

- `profile.md` はプロフィール閲覧 / 編集のユーザー体験を担い、本 doc はその通常導線を変更しない
- `login.md` は session / token / identity の正本であり、本 doc は token 文字列や refresh token を表示・編集しない
- home / matchmaking / chat の動作変更は本 doc のスコープ外。必要な debug flag が出てきた場合は、開発者画面側では値の所有と表示方針だけを持ち、各 feature の挙動は該当 design doc に追記する

## 1. このタスクの目的

- 開発デバッグの効率化のため、非 production 環境でだけ開ける開発者画面を定義する
- dart-define 由来の値（`APP_MODE` など）、Provider 由来の値（current user ID など）、local storage 由来の値（`PreferencesStorage`、`SecureStorage` の状態と session user ID など）を分けて確認できるようにする
- 初期実装では実挙動を持つ開発モード toggle は置かず、`PreferencesStorage` の read / write 確認用 dummy toggle 1 件だけを画面から変更できるようにする
- production では導線も設定変更も無効にし、一般ユーザー体験や機密情報露出に影響させない

## 2. 今回の担当領域

- `mobile`

## 3. 今回編集してよい範囲

- design doc / exec plan 作成時は `mobile/docs/` と `docs/exec-plans/active/`
- 後続の実装では `mobile/` 配下のみ
- backend / ml に依存が発生する場合は docs に記録し、直接編集しない

## 4. 参照する共通 docs

- `../../AGENTS.md`
- `../../ARCHITECTURE.md`
- `../../../docs/MVP_SCOPE.md`
- `../../../docs/product-specs/mvp-core-flows.md`
- `../reference/DESIGN.md`
- `../reference/local_storage.md`
- `../reference/routing.md`
- `../rules/architecture.md`
- `../rules/layout.md`
- `../rules/errors.md`
- `../rules/testing.md`

## 5. 今回扱う機能範囲

- 非 production 環境だけで有効な隠し導線
- マイページ導線のプロフィールアイコン長押しによる `DeveloperScreen` 表示
- `DeveloperScreen` 上での Dart Defines 表示
  - `APP_MODE`
  - `API_BASE_URL`
  - `AUTH_REDIRECT_URI`
- `DeveloperScreen` 上での Provider Values 表示
  - 現在の user ID
  - login identity / avatar URL の解決状態
- `DeveloperScreen` 上での local storage 表示
  - `PreferencesStorage` に保存されている non-sensitive な key / type / value
  - 値がない場合の empty 表示
  - `SecureStorage` の known key group ごとの presence/status
  - 例外として `auth.session.user_id` 相当の session user ID
  - dummy toggle: `developer.dummy_toggle.enabled`
  - dummy toggle は保存導線の検証用であり、他 feature の挙動を変えない
- `DeveloperScreen` 上での一時的な画像 picker 検証
  - OS の画像ライブラリ / カメラ picker を起動する
  - 選択後に画像編集 UI を起動し、自由比率の crop と upload 候補向けの圧縮を検証できる
  - 選択画像と編集済み画像の filename / content type / size / local path を表示・コピーできる
  - backend upload API や profile 更新 API には接続しない
- 設定値の保存、再読み込み、保存失敗時の表示
- production 環境での導線非表示と modal 表示 guard

## 6. 画面一覧

- `DeveloperScreen`
  - 非 production 環境でのみ開ける開発者向け画面
  - 通常の bottom navigation item としては表示しない
  - プロフィールタブのアイコン長押しを入口にし、画面下から開くモーダルボトムシートとして表示する
  - Dart Defines、Provider Values、Image Picker Test、Local Storage をセクション分けして表示する
- `ProfilePage` / プロフィールタブ
  - 通常 tap は従来通りプロフィールタブへ遷移する
  - 非 production 環境でプロフィールアイコンを長押しした場合だけ `DeveloperScreen` を開く
  - production 環境では長押ししても何も開かない

## 7. ユーザージャーニー

1. 開発者が dev / staging / mock など production 以外の build でアプリを起動する
2. 下部タブのプロフィールアイコンを長押しする
3. アプリは現在の app mode が production でないことを確認し、`DeveloperScreen` をモーダルボトムシートとして表示する
4. 開発者は Dart Defines セクションで `APP_MODE`、`API_BASE_URL`、`AUTH_REDIRECT_URI` を確認する
5. 開発者は Provider Values セクションで user ID、avatar URL 解決状態などを確認する
6. 開発者は Local Storage セクションで `PreferencesStorage` の値、`SecureStorage` の状態と session user ID、dummy toggle を確認する
7. secure storage 状態以外の表示値と session user ID はコピーや目視確認に使える。user ID が未解決の場合は未ログインまたは auth 未接続として表示する
8. 開発者は保存導線の検証用 dummy toggle を変更する
9. 保存成功時は画面上に反映し、必要ならスナックバーなどで保存済みを示す
10. 保存失敗時は変更前の値を維持し、再試行できる failure 表示を出す
11. production build では同じ操作をしても `DeveloperScreen` は開かず、通常のプロフィール導線だけが使える

## 8. 画面・状態

### `DeveloperScreen`

- `unavailable`
  - app mode が production の場合
  - hidden entry は無効化し、誤って `DeveloperScreen` 自体が描画された場合も設定内容を表示しない
  - production では開発者設定の読み書きを行わない
- `loading`
  - `PreferencesStorage` から local storage snapshot と dummy toggle の値、`SecureStorage` から known key group の状態と session user ID を読み込んでいる状態
  - Dart Defines の値は local storage 読み込み完了前でも表示できるが、Local Storage の値、secure storage 状態、session user ID、dummy toggle は skeleton / loading として扱う
- `success`
  - Dart Defines セクションに `APP_MODE`、`API_BASE_URL`、`AUTH_REDIRECT_URI` を表示する
  - Provider Values セクションに current user ID、avatar URL 解決状態を表示する
  - Image Picker Test セクションで OS の画像ライブラリ / カメラ picker と編集 UI を起動できる
  - Local Storage セクションに `PreferencesStorage` の key-value 一覧、`SecureStorage` の状態と session user ID、dummy toggle を表示する
  - secure storage 状態以外の表示値と session user ID はコピーできる。長い値は折り返し、コピー操作を併設する
  - token、refresh token、authorization code、code verifier、secure storage の raw dump は表示しない
- `secure storage status empty`
  - session credential、pending auth flow、install guard など既知 key group の presence が全て empty の場合
  - 画面全体を empty にはせず、Local Storage セクション内で「保存済みの secure state なし」と表示する
- `local storage empty`
  - `PreferencesStorage` に表示対象の値がない場合
  - 画面全体を empty にはせず、Local Storage セクション内で「保存済みの値なし」と表示する
- `identity empty`
  - current user ID が `null` または空の場合
  - 画面全体を empty にはせず、Provider Values セクション内で未解決として表示する
  - backend API を追加で呼んで user ID を推測しない
- `saving`
  - 開発者設定の保存中
  - dummy toggle / CTA を二重操作できない状態にする
  - 既存値は画面上に残し、保存完了後に最新値へ更新する
- `failure`
  - 設定読み込みまたは保存に失敗した状態
  - sensitive な例外詳細は表示せず、再試行可能なエラー UI にまとめる
  - 保存失敗時は最後に保存済みの値へ戻す

### `ProfilePage` / プロフィールタブ入口

- `normal`
  - 通常 tap は従来通りプロフィールタブを開く
  - 長押し可能であることを一般ユーザー向け UI として強調しない
- `longPressDetected`
  - 非 production 環境なら `DeveloperScreen` をモーダルボトムシートとして表示する
  - 表示後は bottom navigation がシート背面に隠れるため、長押しの連続操作で同じ画面を stack しない
  - production 環境なら no-op とする
- `entryUnavailable`
  - app mode が判定できない、または production と判定された場合
  - error dialog は出さず、通常のプロフィール導線を壊さない

## 9. UI 仕様

- `DeveloperScreen` は既存の light theme、余白、Typography に揃える
- 画面は SafeArea + scroll 可能な単一カラムを基本にし、モーダルボトムシート内に表示する
- 左上の操作は戻るボタンではなく、シートを閉じるための `×` ボタンにする
  - セクション例
    - Dart Defines: `APP_MODE`、`API_BASE_URL`、`AUTH_REDIRECT_URI`
    - Provider Values: current user ID、avatar URL 解決状態
    - Image Picker Test: 一時的な画像ライブラリ / カメラ picker / 編集 UI 起動と選択画像・編集済み画像 metadata 表示
    - Local Storage: `PreferencesStorage` の key / type / value、`SecureStorage` の known key group ごとの exists / empty / unknown、session user ID、`developer.dummy_toggle.enabled`
    - Danger / Maintenance: 初期実装では持たない。将来 local debug setting の reset など破壊的操作が必要になった場合は確認 dialog を挟む
- production では画面を見せないため、production 向けの説明 UI は原則不要
- secure storage 状態以外の表示値と session user ID はコピー操作を持つ。コピー対象は user ID、URL、`PreferencesStorage` の key / value、dummy toggle の値、`SecureStorage` の session user ID など non-sensitive な値に限定する
- 開発者向け画面であっても、token や secure storage の raw dump を表示する UI は持たない
- local storage 表示は `PreferencesStorage` の snapshot を対象にする
- secure storage 状態表示は `SecureStorage.containsKey` による known key group の presence/status を基本にする。例外として session user ID key だけ `SecureStorage.readString` で値を取得できる。`SecureStorage.readAll` は使わない
- local storage の値は Dart type が分かるように表示し、長い文字列や `StringList` は折り返しまたは省略表示できる

## 10. backend への依存

- 新規 backend API は不要
- user ID は login / session 実装が提供する current identity から取得する
- user ID が未接続または未ログインの場合、developer screen は `identity empty` として扱い、backend へ追加問い合わせしない
- `APP_MODE`、API base URL、auth redirect URI は dart-define 由来の `AppConfig` から表示する
- backend 依存が必要な debug action を将来追加する場合は、該当 API 契約を別途 design doc / exec plan に記録する

## 11. 実装方針

- production 判定は build mode (`kDebugMode`) ではなく `APP_MODE` に基づける。staging の release build でも非 production なら開発者画面を使えるようにする
- `AppConfig` は `appMode` または `isProduction` 相当を公開し、Dart Defines セクションは UI 側で private な dart-define 値へ直接依存しない
- 入口は `MainTabScaffold` のプロフィール item 近傍に置く。通常 tap の `navigationShell.goBranch` は維持し、長押し時だけ root navigator のモーダルボトムシートで `DeveloperScreen` を開く
- `DeveloperScreen` は URL を持つ通常 page route としては定義しない。top-level の `/developer` やプロフィール配下 route にはせず、bottom navigation 背面に重なる bottom sheet entry として扱う
- 開発者設定は `PreferencesStorage` に保存する。`SharedPreferences` を Presentation / Domain から直接 import しない
- 初期実装の設定は `developer.dummy_toggle.enabled` の bool 1 件だけとし、他 feature の挙動には接続しない
- `DeveloperSettings` のような設定モデルを定義する場合は immutable model とし、表示用 state は `DeveloperScreen` の state / controller に閉じる
- local storage 一覧は `PreferencesDataSource` / `PreferencesStorage` の抽象を介して取得し、`SharedPreferences` を UI から直接参照しない
- secure storage 状態は `SecureStorage` の抽象を介して known key の存在有無を取得し、例外として session user ID key だけ値を取得する。それ以外の値の read / raw dump は行わない
- 設定保存は Controller から UseCase / Repository 経由で行い、Presentation から storage を直接呼ばない
- 一時的な画像 picker / 編集 UI 検証も Controller から UseCase / Repository 経由で行い、Presentation から `image_picker` / `image_cropper` や Data service を直接呼ばない
- production では entry guard と `DeveloperScreen` 側の表示 guard の両方で表示・保存を防ぐ

## 12. テスト観点

- 非 production 環境でプロフィールアイコン長押しにより `DeveloperScreen` が開く
- production 環境ではプロフィールアイコン長押しが no-op になる
- production 環境では modal bottom sheet 表示が no-op になり、`DeveloperScreen` 自体が描画されても情報表示・設定保存が行われない
- 非 production 環境で `DeveloperScreen` 表示中に長押し導線が背面化され、同じ画面を連続 stack できない
- Dart Defines セクションに `APP_MODE`、`API_BASE_URL`、`AUTH_REDIRECT_URI` が表示される
- current user ID がある場合は Provider Values セクションに表示される
- current user ID が無い場合は Provider Values セクション内で未解決として表示され、画面全体の error にはならない
- secure storage 状態以外の表示値と session user ID をコピーできる
- `PreferencesStorage` に保存済みの key / type / value が Local Storage セクションに表示される
- `PreferencesStorage` に値がない場合は Local Storage セクション内の empty として表示される
- `SecureStorage` の known key group が exists / empty / unknown の状態で表示され、例外として session user ID だけ値が表示される
- token / refresh token / secure storage raw dump が UI に出ない。ただし session user ID の値表示は例外とする
- dummy toggle の保存成功時に state と local storage 表示が更新される
- 設定保存失敗時に最後に保存済みの値へ戻り、再試行できる
- 一時的な Image Picker Test で画像ライブラリ / カメラ picker を起動し、選択後に filename / content type / size / local path が表示される
- 選択画像の編集 UI を起動し、編集済み画像の filename / content type / size / local path が表示される
- `PreferencesStorage` は provider override で差し替えてテストできる

## 13. 今回やらないこと

- production 環境での開発者画面表示
- token / refresh token / authorization code / secure storage raw dump の表示
- runtime での `APP_MODE` 自体の切り替え
- runtime での `API_BASE_URL` / `AUTH_REDIRECT_URI` 上書き
- 初期実装で実 feature の挙動を変える開発モード toggle を提供すること
- local debug setting の reset action
- backend / ml の変更
- feature ごとの debug action の実装
- analytics / observability SDK の導入

## 14. 未確定事項

- 現時点なし

## 15. エージェントに渡す指示の骨子

```text
前提:
- 開発者画面の mobile 仕様は mobile/docs/design-doc/developer-screen.md を正とする
- 開発者画面は production では表示・保存しない
- 編集可能なのは mobile/ 配下のみ
- backend / ml は別担当

やってほしいこと:
1. AppConfig に production 判定を公開し、APP_MODE に基づいて DeveloperScreen を gate する
2. プロフィールタブのアイコン長押しから、モーダルボトムシートとして DeveloperScreen を表示する
3. Dart Defines セクションで APP_MODE / API_BASE_URL / AUTH_REDIRECT_URI を表示する
4. Provider Values セクションで current user ID / avatar URL 解決状態を表示する
5. Local Storage セクションで PreferencesStorage の key / type / value、SecureStorage の exists / empty / unknown と session user ID、dummy toggle 1 件を表示する
6. secure storage 状態以外の表示値と session user ID をコピー可能にする
7. SecureStorage は token / refresh token などの raw 値を表示しない
8. production では entry と DeveloperScreen の両方で no-op / unavailable にする
```
