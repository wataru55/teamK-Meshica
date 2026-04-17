# プロフィール画面（mobile 観点）

mobile 観点でプロフィール閲覧 / 編集機能を定義するドキュメントです。
画面の細かな見た目は Figma と `DESIGN.md` を正とし、本書では画面状態、導線、実装境界、backend 依存を定義します。
共通テンプレートは `../feature_template.md` を参照してください。

## 1. このタスクの目的

- プロフィール閲覧 / 編集のユーザー体験を定義し、`#101` `#131` `#133` `#135` `#137` の前提を揃える
- `GetUserProfile` と `UpdateMyProfile` を前提に、mobile 実装で必要な UI 状態、データ項目、stub 化する挙動を明文化する

## 2. 今回の担当領域

- `mobile`

## 3. 今回編集してよい範囲

- `mobile/` 配下のみ
- 他領域への依存は `mobile/docs/` または `docs/exec-plans/active/` に記録し、`backend/` `ml/` は直接編集しない

## 4. 参照する共通 docs

- `../../AGENTS.md`
- `../../ARCHITECTURE.md`
- `../../../docs/MVP_SCOPE.md`
- `../../../docs/FRONTEND.md`
- `../../../docs/RELIABILITY.md`
- `../DESIGN.md`
- `../../../proto/public/community/v1/user.proto`

## 5. 今回扱う機能範囲

- 自分プロフィールの閲覧
- 他ユーザープロフィールの閲覧
- 自分プロフィールの編集
- `bio` の更新
- `avatar_path` を将来更新するための UI 導線と stub action

## 6. 画面一覧

- `ProfilePage`
  - 自分 / 他人の両方を表示対象にする
  - `GetUserProfileResponse.is_login_user` によって自分画面かどうかを判定する
- `EditProfilePage`
  - 自分プロフィールからのみ遷移できる
  - `bio` を編集対象とする
  - `avatar_path` は編集導線だけ用意し、初期実装は stub action に留める

## 7. ユーザージャーニー

1. ログイン中ユーザーが自分のプロフィール画面を開く
2. `ProfilePage` でアバター、名前、所属、自己紹介を確認する
3. 編集 CTA を押して `EditProfilePage` へ遷移する
4. 自己紹介を編集し、必要なら avatar 編集ボタンを押す
5. avatar 編集ボタンは stub 関数を呼ぶだけで、見た目変化なしの成功扱いとする
6. 保存時に `UpdateMyProfile` を実行し、成功後は `ProfilePage` に戻る
7. 他ユーザーのプロフィール画面では同じ情報を閲覧できるが、編集 CTA は表示しない

## 8. 画面・状態

### `ProfilePage`

- `loading`
  - 画面全体でプロフィール読込中の状態を表示する
  - 既存データの描画や編集 CTA は表示しない
- `success`
  - アバター、名前、所属、自己紹介を表示する
  - `is_login_user = true` のときだけ編集 CTA を表示する
  - `bio` が空のときは、画面全体を empty にはせず、自己紹介欄の中だけプレースホルダー文言を表示する
- `error`
  - `not found` と `network error` は UI 上では区別せず、同一の error 状態として扱う
  - 汎用エラーメッセージと再試行 CTA を表示する

### `EditProfilePage`

- `editing`
  - 現在のプロフィール情報を初期値として表示する
  - `name` と `organization` は表示のみで編集不可とする
  - `bio` は複数行入力で編集可能とする
  - avatar 表示枠と編集ボタンを表示する
- `submitting`
  - 保存処理中は保存 CTA を二重送信できない状態にする
  - 入力中の内容は維持する
- `success`
  - `UpdateMyProfile` 成功後は前画面へ戻り、プロフィール表示を再取得する前提とする
- `failure`
  - 編集中の入力値を保持したまま失敗表示を出し、再試行できるようにする

### avatar stub action

- avatar 編集ボタン押下時は stub 関数を呼ぶ
- stub 呼び出しは成功扱いとする
- stub 呼び出し後も avatar プレビュー、入力値、ボタン状態などの見た目変化は発生させない
- 初期実装では新しい `avatar_path` を生成しない

## 9. UI 仕様

- 見た目のトーン、余白、タイポグラフィ、入力欄スタイルは `DESIGN.md` に揃える
- プロフィール画面では次の情報ブロックを最低限表示する
  - avatar
  - name
  - organization
  - bio
- `ProfilePage` の編集 CTA は、自分画面でのみ表示する
- `EditProfilePage` の保存 CTA は `bio` 更新の主導線とする
- avatar 編集は UI と action 入口だけを用意し、初期実装では画像選択やアップロードの完了体験までは含めない
- avatar 編集ボタン押下時は成功メッセージ、失敗メッセージ、ローディング表示を出さない

## 10. backend への依存

- 必要な API
  - `UserService.GetUserProfile(GetUserProfileRequest)`
  - `UserService.UpdateMyProfile(UpdateMyProfileRequest)`
- 必要な request / response
  - `GetUserProfileRequest.user_id`
  - `GetUserProfileResponse.user`
  - `GetUserProfileResponse.is_login_user`
  - `User.user_id`
  - `User.name`
  - `User.bio`
  - `User.avatar_path`
  - `User.organization.org_name`
  - `UpdateMyProfileRequest.bio`
  - `UpdateMyProfileRequest.avatar_path`
- mobile 側の扱い
  - 閲覧画面では backend の詳細な失敗理由を UI に出し分けず、error 状態へまとめる
  - `name` と `organization` は読取専用とする
  - `avatar_path` は API 契約として扱うが、初期実装では更新導線のみを持つ

## 11. 実装方針

- DomainModel は self / other を分けず、1 つのプロフィール表現に `isLoginUser` を持たせる前提で設計する
- Repository は `GetUserProfile` / `UpdateMyProfile` の proto 契約を DomainModel へ変換する責務を持つ
- `ProfilePage` と `EditProfilePage` は別 page として実装する
- `EditProfilePage` では保存 action と avatar stub action を分ける
- avatar stub action は後続で画像選択 / S3 アップロードに差し替えられる形を意識し、UI から直接 SDK を呼ばない

## 12. テスト観点

- `ProfilePage`
  - `loading` でローディング表示が出る
  - `success` でプロフィール情報が表示される
  - 自分画面でのみ編集 CTA が表示される
  - `bio` 未設定時にプレースホルダー表示になる
  - `error` で共通エラー UI と再試行 CTA が表示される
- `EditProfilePage`
  - 初期値がプロフィール情報で埋まる
  - `name` と `organization` は編集不可である
  - avatar 編集ボタン押下で stub 関数が呼ばれ、見た目変化が起きない
  - 保存中は二重送信できない
  - 保存失敗時も入力値が保持される

## 13. 今回やらないこと

- S3 への画像アップロード
- 画像ピッカー連携
- 画像のトリミングや圧縮
- avatar 更新後のプレビュー反映
- avatar 更新結果の厳密な成功 / 失敗ハンドリング
- `name` `organization` の編集

## 14. 未確定事項

- `avatar_path` がそのまま表示用 URL なのか、別の解決ロジックが必要か
- `bio` の文字数制限、改行制約、サーバ側バリデーション詳細
- 他ユーザープロフィールへの主な遷移元導線
- Figma 上の細かなレイアウト差分

## 15. エージェントに渡す指示の骨子

```text
前提:
- プロフィール画面の mobile 仕様は mobile/docs/design-doc/profile.md を正とする
- 見た目の詳細は Figma と mobile/docs/DESIGN.md を参照する
- 編集可能なのは mobile/ 配下のみ
- backend / ml は別担当

やってほしいこと:
1. ProfilePage と EditProfilePage の実装方針を本ドキュメントに合わせる
2. GetUserProfile / UpdateMyProfile を前提に DomainModel、Repository、UI state を設計する
3. avatar 編集は stub action として配線し、見た目変化なしの成功扱いにする
4. backend 依存や未確定事項を prompt ではなく docs に残す
```
