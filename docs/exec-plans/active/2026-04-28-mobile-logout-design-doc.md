# 実行計画: mobile ログアウト処理デザインドック

## 目的

issue `#366 [FEATURE] ログアウト処理` に対し、まず mobile 観点の design doc を作成し、後続のログアウト実装タスクが同じ前提で進められる状態にする。

design doc: `../../../mobile/docs/design-doc/logout.md`

## 対象範囲

- `mobile/docs/design-doc/logout.md` を新規追加する
- `mobile/docs/README.md` の design doc 一覧とステータス表を更新する
- `#366` のうち「デザインドックの作成」だけを今回範囲とする
- 既存 `login.md`、`profile.md`、認証 use case / repository 実装を確認し、ログアウト設計の前提に反映する

## スコープ外

- commit、push、PR 作成
- `LogoutUseCase` / `AuthRepository` / Controller / UI / routing のコード変更
- ログアウトボタンの実装
- 401 対応のコード実装
- 認証付き画面全体で 401 を共通処理する handler のコード実装
- backend / ml 配下の変更
- Cognito Hosted UI logout endpoint のコード実装
- Refresh Token revoke の実装
- Cognito User Pool / App Client 設定変更
- 子 issue 作成や task 分解

## 前提

- `#366` は Native label の mobile タスクとして扱う
- 関連 issue は `#147 [TASK] ログイン画面`
- 既存 `mobile/docs/design-doc/login.md` は Cognito + PKCE、Access Token / Refresh Token 保存、sign-out URL、`AuthGate`、logout callback の注意点を既に記録している
- 既存実装には `AuthRepository.logout()`、`LogoutUseCase`、`AuthSessionController.clear()`、`AuthGateController.restartLogin()` がある
- 明示的なログアウト UI、ログアウト action/controller、ログアウト後 routing、401/session invalid の共通方針は未整備
- この worktree 直下に `wiki/` は見当たらないが、GitHub wiki の認証仕様 §9「ログアウトフロー」を確認し、local session 削除と必要に応じた Cognito Hosted UI logout endpoint 呼び出しを前提にする
- Cognito base URL は env / dart-define の `COGNITO_URL` で管理する。production は `https://tech11-handson.ca26.ca-developers.io`、staging は `https://dev.tech11-handson.ca26.ca-developers.io`、dev は空欄とする

## issue 対応範囲

- 対象 issue: `#366 [FEATURE] ログアウト処理`
- 今回対応する checkbox:
  - デザインドックの作成
- 後続 scope:
  - ログアウト処理のユースケース
  - ログアウトのコントローラー
  - ログアウトボタンの設置（暫定でマイページ）
  - ログアウト時のルーティング処理
  - Cognito Hosted UI logout endpoint 呼び出し（`COGNITO_URL` が空でない環境）
  - 401対応
  - 認証付き画面全体で 401 / `AuthException` を共通処理する global auth failure handler
- 既存実装上、`LogoutUseCase` は既に存在するため、後続では新規作成ではなく仕様とのギャップ確認と UI 接続が主になる可能性がある

## 実施ステップ

1. issue `#366` と関連 `#147` を確認する
2. root / mobile の入口 docs、mobile rules、既存 design docs、product specs、proto を確認する
3. 既存 login design doc / exec plan と重複しない logout の責務境界を決める
4. 既存 auth / profile / routing 実装を確認し、現在ある logout 関連部品を把握する
5. `mobile/docs/design-doc/logout.md` を追加する
6. `mobile/docs/README.md` に `design-doc/logout.md` を追記する
7. design doc と本 exec plan を相互参照させる

## 検証観点

- `mobile/docs/design-doc/logout.md` に必須章（`6. 画面一覧` / `7. ユーザージャーニー` / `8. 画面・状態` / `10. backend への依存` / `12. テスト観点`）が揃っていること
- `login.md` との責務分離が明記されていること
- 既存 `AuthRepository.logout()` / `LogoutUseCase` / `AuthSessionController.clear()` の存在を前提として記録していること
- ログアウトボタンの暫定配置先がマイページであることが明記されていること
- ログアウト後 routing が typed route と `go` 遷移前提で記述されていること
- Cognito Hosted UI logout endpoint 呼び出し、`COGNITO_URL` の環境別値、dev 空欄時の skip 方針が明記されていること
- 401 / `AuthException` を session invalid として扱う方針が明記されていること
- 認証付き画面全体の 401 共通処理を #366 の後続実装範囲として明記していること
- `mobile/docs/README.md` から新 design doc に辿れること
- 実装コードを変更していないこと

## 未確定事項

- Figma 上のログアウトボタン最終配置
- backend が token invalid を `unauthenticated` として返す contract の詳細
- analytics event の正式名称
- Refresh Token revoke を #366 の後続実装に含めるか

## 進捗メモ

- 2026-04-28: 専用 worktree `366-design-mobile-logout-design-doc` を作成し、`#366` の design doc 作成に着手
- 2026-04-28: `#366`、関連 `#147`、mobile docs、既存 login/profile design doc、auth/logout 関連実装を確認
- 2026-04-30: GitHub wiki 認証仕様 §9 を確認し、Cognito Hosted UI logout endpoint 呼び出しと `COGNITO_URL` env 管理（prod/stg 値、dev 空欄）を logout design doc に反映
