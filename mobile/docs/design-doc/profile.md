# プロフィール画面（mobile 観点）

mobile 観点でプロフィール閲覧 / 初回入力 / 編集機能を定義するドキュメントです。
画面の細かな見た目は Figma と `../reference/DESIGN.md` を正とし、本書では画面状態、導線、実装境界、backend 依存を定義します。
プロフィール画像アップロードの操作、S3 direct upload、avatar 更新反映は `profile-image-upload.md` を正とし、本書では通常プロフィール編集と `avatar_url` 表示を扱います。
共通テンプレートは `../reference/feature_template.md` を参照してください。

## 1. このタスクの目的

- プロフィール閲覧 / 初回入力 / 編集のユーザー体験を定義し、`#101` `#131` `#133` `#135` `#137` の前提を揃える
- `GetUserProfile` と `UpdateMyProfile` の現行 proto を前提に、mobile 実装で必要な UI 状態、データ項目、更新 request の組み立て、backend 依存を明文化する
- 専用のプロフィール作成 API は持たず、初回プロフィール作成は `EditProfilePage` で `UpdateMyProfile` を呼ぶ初回入力として扱う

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
- `../reference/DESIGN.md`
- `../../../proto/public/community/v1/user.proto`
- `logout.md`（プロフィール編集画面に配置するログアウト導線の正本）

## 5. 今回扱う機能範囲

- 自分プロフィールの閲覧
- 他ユーザープロフィールの閲覧
- 自分プロフィールの初回入力 / 編集
- `name` の更新
- `bio` の更新
- `avatar_url` の表示

## 6. 画面一覧

- `ProfilePage`
  - 自分 / 他人の両方を表示対象にする
  - `GetUserProfileResponse.is_login_user` によって自分画面かどうかを判定する
  - `bio` や `avatar_url` が未設定でも表示を成立させる
- `EditProfilePage`
  - 自分プロフィールからのみ遷移できる
  - `name` と `bio` を編集対象とする
  - `organization` は参照専用とする
  - avatar 画像の更新導線と状態は `profile-image-upload.md` を正とする
  - ログアウト導線を画面下部に表示する

## 7. ユーザージャーニー

1. ログイン中ユーザーが自分のプロフィール画面を開く
2. `ProfilePage` でアバター、名前、所属、自己紹介を確認する。`bio` が未設定ならプレースホルダーを表示する
3. 初回入力または更新が必要なら、編集 CTA を押して `EditProfilePage` へ遷移する
4. `EditProfilePage` で `name` と `bio` を編集する。`organization` は参照専用で表示し、avatar 画像更新は `profile-image-upload.md` の flow で扱う
5. 保存時は変更された項目だけを `UpdateMyProfileRequest` に詰めて `UpdateMyProfile` を実行する
6. 成功時は `UpdateMyProfileResponse.user` を反映して `ProfilePage` に戻る。失敗時は入力値を保持したまま再試行できる
7. 他ユーザーのプロフィール画面では同じ情報を閲覧できるが、編集 CTA は表示しない

## 8. 画面・状態

### `ProfilePage`

- `identity unavailable`
  - 自分プロフィール導線で login identity が未解決なら、profile API は呼ばず案内表示へフォールバックする
  - auth / session 未接続の期間でも画面全体を error 状態にはしない
- `loading`
  - 画面全体でプロフィール読込中の状態を表示する
  - 既存データの描画や編集 CTA は表示しない
- `success`
  - アバター、名前、所属、自己紹介を表示する
  - `name` は 1 行で表示し、表示幅を超える場合は省略表示にする
  - `avatar_url` が空のときは、デフォルトのプレースホルダー表示にフォールバックする
  - `is_login_user = true` のときだけ設定アイコンの編集 CTA を表示する
  - `bio` が空または未設定のときは、画面全体を empty にはせず、自己紹介欄の中だけプレースホルダー文言を表示する
  - `bio` が 3 行を超える場合は初期表示で 3 行に折り畳み、「もっと見る」/「閉じる」で展開状態を切り替える
  - `bio` の「もっと見る」/「閉じる」は Bio 領域の高さ変化を伴うアニメーションで展開状態を切り替える
  - `bio` 展開時は ProfilePage 全体ではなく bio 本文領域だけをスクロール対象にし、背景画像上へ本文が過度に広がらないよう最大 6 行ぶんの表示高さに収める
- `error`
  - `not found` と `network error` は UI 上では区別せず、同一の error 状態として扱う
  - 汎用エラーメッセージと再試行 CTA を表示する

### `EditProfilePage`

- `editing`
  - 現在のプロフィール情報を初期値として表示する
  - `name` は単一行入力で編集可能とする
  - `bio` は複数行入力で編集可能とする
  - backend の `UserName` / `UserBio` value object に合わせ、`name` は 1〜50 文字、`bio` は 0〜500 文字とする
  - 文字数は backend と同じく Unicode code point（Go の `utf8.RuneCountInString` 相当）で数え、UI では現在文字数と上限を表示する
  - `organization` は表示のみで編集不可とする
  - avatar 画像更新は `profile-image-upload.md` の状態定義に従う
  - 画面下部にログアウト導線を表示する
  - 初期値から変更がない間は保存 CTA を無効化する
  - `name` が空文字または空白のみになった場合は保存 CTA を無効化し、入力エラーとして扱う
- `submitting`
  - 保存処理中は保存 CTA を二重送信できない状態にする
  - 入力中の内容は維持する
  - 変更されていない項目は request に含めない
  - `bio` を空文字へ更新する場合は、未送信ではなく空文字を明示的に送る
- `success`
  - `UpdateMyProfileResponse.user` を profile 表示の最新値として扱い、`Navigator.pop<Profile>(latestProfile)` の戻り値として最新 `Profile` を返しながら前画面へ戻る
  - 戻り値の `Profile` には `name` / `bio` の保存結果に加え、avatar upload で finalize 済みの最新 `avatarUrl` が含まれる（avatar 更新 flow の正本は `profile-image-upload.md`）
- `failure`
  - 編集中の入力値を保持したまま失敗表示を出し、再試行できるようにする
  - backend の `unimplemented` と通常の通信失敗は、いずれも同じ failure 状態として扱う

### 更新 request の扱い

- `UpdateMyProfileRequest.name` は初期値から変更があったときだけ送る
- `UpdateMyProfileRequest.bio` は初期値から変更があったときだけ送る
- `bio` を削除したいときは field ごと省略せず、空文字を明示的に送る
- 変更が 1 つもないときは保存処理を開始しない

## 9. UI 仕様

- 見た目のトーン、余白、タイポグラフィ、入力欄スタイルは `../reference/DESIGN.md` に揃える
- プロフィール画面では次の情報ブロックを最低限表示する
  - avatar
  - name
  - organization
  - bio
- `ProfilePage` の `name` は 1 行固定で表示し、長い場合は省略する
- `ProfilePage` の `bio` は 3 行を超える場合のみ折り畳み操作を表示する
- `ProfilePage` の `bio` 展開 / 再折り畳みはアニメーションさせ、展開後の長文は bio 本文領域内でスクロールする
- `ProfilePage` の編集 CTA は、自分画面でのみ設定アイコンとして表示する
- `EditProfilePage` では `name` を単一行入力、`bio` を複数行入力として扱う
- `EditProfilePage` では `name` と `bio` の現在文字数 / 上限をフィールド近傍に表示し、上限を超える入力を抑止する
- `organization` は読取専用の情報ブロックとして表示する
- avatar 画像更新の UI と状態は `profile-image-upload.md` を正とする
- 初回プロフィール入力でも専用の作成画面は追加せず、`EditProfilePage` を流用する
- `EditProfilePage` の画面下部には**ログアウト導線**を配置する。表示条件、確認ダイアログ、失敗時の挙動など仕様の正本は `logout.md` を参照する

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
  - `User.avatar_url`
  - `User.organization.org_name`
  - `UpdateMyProfileRequest.name`
  - `UpdateMyProfileRequest.bio`
  - `UpdateMyProfileResponse.user`
- mobile 側の扱い
  - 閲覧画面では backend の詳細な失敗理由を UI に出し分けず、error 状態へまとめる
  - `UpdateMyProfileRequest` の optional field は「未送信なら変更なし」として扱う
  - `avatar_url` は API 契約として扱う。プロフィール画像アップロードによる更新は `UpdateMyProfileRequest` ではなく `profile-image-upload.md` の avatar 専用 RPC で扱う
  - `UpdateMyProfileResponse.user` は保存成功後のローカル同期に利用する
  - backend domain の `UserName` は 1〜50 文字、`UserBio` は 0〜500 文字を許可する
  - backend の文字数判定は `utf8.RuneCountInString` による Unicode code point 数であり、mobile もこの上限表示と入力抑止に合わせる
  - 現時点の backend 実装では `UpdateMyProfile` handler が未実装のため、疎通時は failure 状態を通る可能性がある

## 11. 実装方針

- DomainModel は self / other を分けず、1 つのプロフィール表現に `isLoginUser` を持たせる前提で設計する
- Repository は `GetUserProfile` / `UpdateMyProfileResponse.user` の proto 契約を同じ DomainModel へ変換する責務を持つ
- `ProfilePage` と `EditProfilePage` は別 page として実装する
- `EditProfilePage` は初期値の snapshot を保持し、dirty な項目だけで `UpdateMyProfileRequest` を組み立てる
- 保存成功時は response を使って前画面の state を更新し、不要な再取得を必須要件にはしない
- `EditProfilePage` から `ProfilePage` への最新 profile 反映は、`Navigator.pop<Profile>(latestProfile)` の戻り値で統一する。`ProfilePage` 側は戻り値を受けて表示を更新し、戻ったタイミングでの再取得は必須にしない
- avatar 更新は `profile-image-upload.md` の用途別 flow に分離し、通常の `UpdateMyProfile` 保存 flow へ混ぜない
- `ProfileImageIcon` の network image 表示は `cached_network_image` を標準とする（実装詳細は `profile-image-upload.md` を正とする）

## 12. テスト観点

- `ProfilePage`
  - login identity 未解決時に案内表示へフォールバックする
  - `loading` でローディング表示が出る
  - `success` でプロフィール情報が表示される
  - 自分画面でのみ設定アイコンの編集 CTA が表示される
  - 長い `name` は 1 行固定で省略表示される
  - 3 行を超える `bio` は折り畳まれ、操作で展開 / 再折り畳みできる
  - `bio` 未設定時にプレースホルダー表示になる
  - `avatar_url` 未設定時にプレースホルダー表示へフォールバックする
  - `error` で共通エラー UI と再試行 CTA が表示される
- `EditProfilePage`
  - 初期値がプロフィール情報で埋まる
  - `name` と `bio` が編集可能である
  - `organization` は編集不可である
  - ログアウト導線の表示条件 / 動作テストは `logout.md` §12 を正とする
  - avatar 画像更新の状態と検証は `profile-image-upload.md` を正とする
  - 変更がない間は保存 CTA が無効である
  - `name` を空にすると保存できない
  - `name` は 50 文字、`bio` は 500 文字の上限を表示し、上限を超えて入力できない
  - 変更された項目だけが request に含まれる
  - `bio` を空文字にした場合も field presence を保って送信される
  - 保存中は二重送信できない
  - 保存失敗時も入力値が保持される

## 13. 今回やらないこと

- 専用のプロフィール作成 API / 作成画面
- S3 への画像アップロード詳細（`profile-image-upload.md` / `image-upload-base.md` を正とする）
- 画像ピッカー連携詳細（`profile-image-upload.md` / `image-upload-base.md` を正とする）
- 画像のトリミングや圧縮詳細（`image-upload-base.md` を正とする）
- avatar 更新の操作状態と厳密な成功 / 失敗ハンドリング（`profile-image-upload.md` を正とする）
- `organization` の編集
- server validation に応じた詳細なエラーメッセージ出し分け

## 14. 未確定事項

- `avatar_url` の CDN / cache / expiration など表示 URL としての運用詳細
- `name` / `bio` の改行制約と validation error の返却形式
- 他ユーザープロフィールへの主な遷移元導線
- `UpdateMyProfile` の backend 実装タイミングと、validation error の返却形式
- Figma 上の細かなレイアウト差分

## 15. エージェントに渡す指示の骨子

```text
前提:
- プロフィール画面の mobile 仕様は mobile/docs/design-doc/profile.md を正とする
- 見た目の詳細は Figma と mobile/docs/reference/DESIGN.md を参照する
- 編集可能なのは mobile/ 配下のみ
- backend / ml は別担当

やってほしいこと:
1. ProfilePage と EditProfilePage の実装方針を本ドキュメントに合わせる
2. GetUserProfile / UpdateMyProfile を前提に DomainModel、Repository、UI state を設計する
3. `UpdateMyProfileRequest` は dirty field のみ送る形で組み立てる
4. avatar 画像更新を扱う場合は mobile/docs/design-doc/profile-image-upload.md を参照し、通常の name / bio 更新 flow と混ぜない
5. backend 依存や未確定事項を prompt ではなく docs に残す
```
