# 実行計画: mobile 開発者画面デザインドック

## 目的

Issue `#359 [FEATURE] モバイル開発者画面` に対し、mobile 観点の design doc を先に作成し、その前提に沿って mobile 実装まで進める。

design doc: `../../../mobile/docs/design-doc/developer-screen.md`

## 対象範囲

- `mobile/docs/design-doc/developer-screen.md` を新規追加する
- `mobile/docs/README.md` の design doc 一覧を更新する
- 非 production 限定、マイページ導線のプロフィールアイコン長押し、モーダルボトムシート表示、Dart Defines / Provider Values / Local Storage の情報表示、dummy toggle による設定変更の責務境界を文書化する
- 後続実装で必要になる `AppConfig`、dart-define、Provider values、modal entry、local storage、profile entry との依存を整理する
- `mobile/` 配下で `DeveloperScreen`、プロフィールタブ長押し導線、production gate、Dart Defines / Provider Values / Local Storage 表示、dummy toggle 保存を実装する

## スコープ外

- commit、push、PR 作成
- backend / ml 配下の変更
- 新規 backend API の追加
- token / refresh token / secure storage raw dump の表示仕様化
- production 環境での開発者画面有効化

## 前提

- 親 issue `#359` は Native label の mobile feature として扱う
- issue 本文の要件は「userID などの情報表示」「開発モードや各種設定を変えられるようにする」「マイページのアイコン長押しで開く」「prod 以外の環境で適用」
- ユーザー確認により、初期実装の表示内容には `PreferencesStorage` の local storage 値と `SecureStorage` の状態表示を含める。`SecureStorage` は raw 値を原則表示せず、known key group の presence/status だけを表示する。ただし例外として session user ID は値を表示する。実挙動を持つ toggle は現時点では置かず、保存導線検証用の dummy toggle 1 件だけを持つ
- ユーザー確認により、コピー操作は secure storage 状態以外の全表示値と session user ID を対象にする。entry は `/developer` のような通常 page route ではなく、プロフィールタブ長押しからモーダルボトムシートとして開く。reset action は初期実装に含めない。staging release build でも `APP_MODE` が production でなければ有効化する
- ユーザー確認により、画面上の表示セクションは Dart Defines、Provider Values、Local Storage に分ける。Dart Defines は `APP_MODE` / `API_BASE_URL` / `AUTH_REDIRECT_URI`、Provider Values は current identity など Provider 由来の値、Local Storage は `PreferencesStorage` / `SecureStorage` 状態 / dummy toggle を扱う
- 現状の `MainTabScaffold` は `BottomNavigationBar` のプロフィール item を持ち、通常 tap でプロフィールタブへ遷移する
- 現状の `ProfilePage` / `ProfileTabRoute` は実装済みで、プロフィール閲覧 / 編集の仕様正本は `mobile/docs/design-doc/profile.md` とする
- 現状の `currentUserIdProvider` / `currentUserAvatarUrlProvider` は auth / profile 未接続の間 `null` を返すため、developer screen は identity 未解決状態を first-class に扱う
- 現状の `AppConfig` は `APP_MODE` を private に保持し、`isMock` だけを公開している。非 production gate の実装には `appMode` または `isProduction` 相当の公開が必要
- non-sensitive な開発者設定は `PreferencesStorage`、sensitive な token / session は `SecureStorage` の所有範囲とする

## issue 対応範囲

- 親 issue: `#359 [FEATURE] モバイル開発者画面`
- 今回対応: design doc、exec plan、mobile docs README 追記、`DeveloperScreen`、entry gesture、production gate、Dart Defines 表示、Provider Values 表示、PreferencesStorage-backed local storage 表示、SecureStorage status / session user ID 表示、dummy toggle の実装
- 後続対応: 必要に応じた UI 微調整、追加テスト、PR 作成
- 既存 subissue: `gh issue view 359` の取得結果と issue 本文上では確認できない。今回の design doc 作成時点では新規 issue 作成はしない
- 不足 subissue: 実装 issue は 1 本にまとめ、`AppConfig / route / entry`、`settings storage`、`UI` には分けない

## 実施ステップ

1. Issue `#359`、root / mobile docs、既存 design doc、既存 profile / routing / config / local storage 実装を確認する
2. 既存 active plan との重複を確認する
3. design doc の責務（画面、状態、backend 依存、実装境界、テスト観点）と exec plan の責務（進捗、未確定、手順、issue 対応状況）を分ける
4. `mobile/docs/design-doc/developer-screen.md` を追加する
5. 本 exec plan を追加し、design doc と相互参照する
6. `mobile/docs/README.md` の design doc 一覧と WIP 欄へ `developer-screen.md` を追加する
7. 後続実装に必要な未確定事項を本 exec plan に残す

## 検証観点

- `mobile/docs/design-doc/developer-screen.md` に必須章（`6. 画面一覧` / `7. ユーザージャーニー` / `8. 画面・状態` / `10. backend への依存` / `12. テスト観点`）が揃っていること
- `#359` の要件である user ID 表示、local storage 表示、secure storage 状態 / session user ID 表示、dummy toggle による設定変更、プロフィールアイコン長押し、モーダルボトムシート表示、非 production 限定が design doc に含まれていること
- Dart Defines、Provider Values、Local Storage をセクション分けし、Dart Defines に `APP_MODE` を表示する方針が design doc に含まれていること
- secure storage 状態以外の表示値と session user ID をコピー可能にする方針が design doc に含まれていること
- entry をプロフィールタブ長押しのモーダルボトムシートとし、reset action は初期実装に含めない方針が design doc に含まれていること
- production gate が build mode ではなく `APP_MODE` に基づく方針になっていること
- token / refresh token / secure storage raw dump を表示せず、例外として session user ID だけ値を表示する方針が明記されていること
- backend への新規依存が不要であることが明記されていること
- `mobile/docs/README.md` から新 design doc に辿れること
- design doc と本 exec plan が相互参照していること
- 既存実装コードをこの docs task では変更していないこと

## 未確定事項

- 現時点なし

## 進捗メモ

- 2026-04-27: Issue `#359`、mobile docs、既存 profile / routing / config / local storage 実装を確認し、作業 worktree `359-design-mobile-developer-screen-design-doc` を作成した
- 2026-04-27: 既存 active plan では同系統の developer screen plan は見つからなかった。`2026-04-17-mobile-development-automation.md` はローカル開発コマンド / CI 整備の計画であり、本 issue とは別物として扱う
- 2026-04-27: `mobile/docs/design-doc/developer-screen.md` と本 exec plan を追加し、`mobile/docs/README.md` の design doc 一覧を更新した
- 2026-04-27: ユーザー確認により、表示内容に `PreferencesStorage` の local storage 値を含め、初期 toggle は実挙動なしの dummy toggle 1 件に限定する方針へ更新した
- 2026-04-27: ユーザー確認により、`SecureStorage` は raw 値を原則表示せず known key group の presence/status だけを表示し、例外として session user ID だけ値を表示する方針へ更新した
- 2026-04-27: ユーザー確認により、コピー操作は secure storage 状態以外の全表示値と session user ID を対象、entry はプロフィールタブ長押しのモーダルボトムシート、reset action は初期実装対象外、staging release build は非 production なら有効、実装 issue は 1 本にまとめる方針へ更新した
- 2026-04-27: ユーザー確認により、画面表示を Dart Defines、Provider Values、Local Storage セクションに分け、Dart Defines に `APP_MODE` を表示する方針へ更新した
- 2026-04-27: ユーザー指示により後続実装へ進め、`AppConfig` の APP_MODE / production 判定公開、プロフィールタブ長押しのモーダルボトムシート entry、`DeveloperScreen`、storage snapshot repository / use case / controller、dummy toggle 保存を追加した
- 2026-04-27: `make build-runner` で go_router / Riverpod / freezed / i18n 生成コードを更新し、`make analyze`、`make format-check`、`make test ENV=dev` が成功した
- 2026-04-27: 長押し連続操作で `/profile/developer` が多重 stack できる問題を受け、開発者画面を通常 page route から root navigator のモーダルボトムシート表示へ変更し、戻るボタンを `×` の閉じるボタンに置き換えた
