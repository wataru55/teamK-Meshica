# プロフィール画像アップロード（mobile 観点）

> Status: Draft
> 関連 issue: `#461 [FEATURE] プロフィール画像アップロード`、`#462 [DESIGN] プロフィール画像アップロードデザインドック`、`#427 [FEATURE] 画像アップロードベース実装`
> 進捗・実施ステップ: `../../../docs/exec-plans/active/2026-05-01-mobile-profile-image-upload.md`

mobile がプロフィール編集画面から avatar 画像を選択し、S3 direct upload と backend finalize を経て `avatar_url` をプロフィール表示へ反映するための用途別仕様です。

## 前提と責務分離

- 見た目の新規構築はスコープ外。既存 `ProfileEditPage` / `ProfilePage` / `ProfileImageIcon` の見た目と `../reference/DESIGN.md` のトーンを維持し、avatar セクションに画像変更導線と状態表示を追加する
- `profile.md` はプロフィール閲覧、`name` / `bio` 編集、`avatar_url` 表示の正本。本書はプロフィール画像アップロード操作と `avatar_url` 更新反映の正本
- `image-upload-base.md` は picker、crop、EXIF 削除、resize、quality 圧縮、S3 presigned POST executor、failure 分類の共通基盤。本書は avatar 用の create API、S3 upload、finalize API、画面状態への結線を扱う
- `backend/docs/design-doc/avatar-direct-upload.md` は object key、S3 policy、`users.avatar_path` 保存、`AvatarURLBuilder`、Connect error mapping の backend 正本。S3 bucket、CloudFront、IAM、backend 側 env の運用も backend に閉じ、mobile 側 doc では env 名を持ち込まない
- GitHub Wiki「クライアントから S3 へ直接画像アップロードするフロー」は概念仕様として参照する。mobile 実装は `proto/public/community/v1/user.proto` の Connect RPC を正とする
- upload 用途を client の自由入力 `purpose` で送らない。avatar 用途は `CreateMyAvatarUpload` / `FinalizeMyAvatarUpload` という専用 RPC で固定する
- object key、prefix、拡張子、許可 content type、max file size、有効期限は backend が決める。mobile は object key を生成せず、backend 返却値を変更しない
- MVP では magic byte による file type 実体検証は行わない。mobile は MIME / size の事前確認で無駄な upload を抑え、最終採用は backend finalize に委ねる

## 1. このタスクの目的

- ログイン中ユーザーがプロフィール編集画面から自分の avatar 画像を更新できるようにする
- 既存の S3 直接画像アップロード基盤を avatar 用 `CreateMyAvatarUpload` / `FinalizeMyAvatarUpload` に結線する
- finalize 成功後の `User.avatar_url` を `ProfileEditPage` と `ProfilePage` に反映する
- upload 条件発行失敗、S3 upload 失敗、finalize 失敗を区別し、ユーザーが再試行できる画面状態を定義する

## 2. 今回の担当領域

- `mobile`

## 3. 今回編集してよい範囲

- design doc 作成では `mobile/docs/design-doc/profile-image-upload.md`、`mobile/docs/design-doc/profile.md`、`mobile/docs/README.md`、対応する root exec plan を更新する
- 後続実装時の編集範囲は `mobile/` 配下のみ
- backend / proto / ml の変更が必要な場合は docs に依存として記録し、直接編集しない

## 4. 参照する共通 docs

- `../../AGENTS.md`
- `../../ARCHITECTURE.md`
- `../../../docs/MVP_SCOPE.md`
- `../../../docs/FRONTEND.md`
- `../../../docs/RELIABILITY.md`
- `../../../proto/public/community/v1/user.proto`
- `../../../backend/docs/design-doc/avatar-direct-upload.md`
- GitHub Wiki「クライアントから S3 へ直接画像アップロードするフロー」
- `profile.md`
- `image-upload-base.md`
- `../rules/architecture.md`
- `../rules/layout.md`
- `../rules/errors.md`
- `../rules/testing.md`
- `../reference/DESIGN.md`
- `../reference/packages.md`

## 5. 今回扱う機能範囲

扱うもの:

- `ProfileEditPage` の avatar セクションから画像ライブラリまたはカメラ撮影を起動する導線
- avatar 用の任意 crop、EXIF 削除、resize、quality 圧縮。crop は固定比率を必須にしない
- `CreateMyAvatarUpload(filename, content_type, size_bytes)` の呼び出し
- backend が返した `presigned_post_url` / `form_fields` / `object_key` / `expires_at` / `max_size_bytes` / `allowed_content_type` に従う S3 direct upload
- S3 upload 成功後の `FinalizeMyAvatarUpload(object_key)` 呼び出し
- `FinalizeMyAvatarUploadResponse.user.avatar_url` の即時反映
- upload 中の progress 表示、二重実行防止、cancel / failure / retry の状態整理
- `avatar_url` が空、読み込み中、画像読み込み失敗の fallback 表示
- `ProfileImageIcon` の network image 表示を `cached_network_image` 標準へ寄せる

扱わないもの:

- avatar 以外の画像 upload
- backend / proto / S3 bucket / CloudFront / IAM の変更
- 古い avatar object の cleanup
- サムネイル生成、ウイルススキャン、magic byte 検証
- chat attachment upload

## 6. 画面一覧

- `ProfilePage`
  - 自分 / 他人プロフィールの `avatar_url` 表示を担当する
  - 自分画面の編集 CTA から `ProfileEditPage` へ遷移する
  - `ProfileEditPage` から戻った後、最新 avatar を表示する
- `ProfileEditPage`
  - ログイン中ユーザー自身の avatar 変更導線を持つ
  - `name` / `bio` 編集と avatar upload を同じ画面に置くが、avatar upload は finalize 成功時点で保存済みとして扱う
  - upload 中は avatar 変更導線と profile 保存導線の二重実行を防ぐ

### 外部 UI として扱うもの

- OS 画像 picker / crop UI は `image_picker` / `image_cropper` が起動する外部 UI として扱う。mobile app 独自の page は持たず、画面一覧には含めない

## 7. ユーザージャーニー

1. ログイン中ユーザーが自分のプロフィール画面を開く
2. `ProfilePage` で現在の avatar、名前、所属、自己紹介を確認する
3. 編集 CTA を押して `ProfileEditPage` へ遷移する
4. avatar セクションの画像変更 CTA を押し、画像ライブラリまたはカメラ撮影を選ぶ
5. 画像を選ばずに閉じた場合、または撮影をキャンセルした場合は何も変更せず `editing` に戻る
6. 選択後、必要に応じて crop と画像前処理を行う。crop する場合も固定比率にはしない
7. 前処理後の `filename` / `content_type` / `size_bytes` で `CreateMyAvatarUpload` を呼ぶ
8. backend 返却条件と候補画像を確認し、S3 へ `multipart/form-data POST` する
9. S3 upload 成功後だけ `FinalizeMyAvatarUpload(object_key)` を呼ぶ
10. finalize 成功時は response の `User.avatar_url` を `ProfileEditPage` の avatar 表示へ反映し、前画面へ戻った後の `ProfilePage` にも反映する
11. いずれかの段階で失敗した場合は、既存 avatar と編集中の `name` / `bio` 入力値を保持したまま再試行できる

## 8. 画面・状態

### `ProfilePage`

- `loading`
  - 既存プロフィール読み込み状態を表示する
- `success`
  - `avatar_url` が空でなければ `ProfileImageIcon` で表示する
  - `avatar_url` が空なら fallback avatar を表示し、画面全体は empty にしない
  - `ProfileEditPage` から `Navigator.pop<Profile>(latestProfile)` で返る最新 profile を反映する
  - avatar 更新後の表示同期は戻り値で統一し、戻ったタイミングのプロフィール再取得は必須にしない
- `failure`
  - プロフィール取得失敗は既存 error 状態に従う
  - 画像 URL の読み込み失敗だけで画面全体を failure にせず、avatar fallback に留める

### `ProfileEditPage`

avatar upload 状態は `name` / `bio` 編集 state と直交させる。avatar が `editing` 以外の中間状態にある間は「画像変更 CTA」「保存 CTA（name/bio 用）」を共に無効化し、avatar `editing` / `success` / `failure` / `canceled` のときだけ通常操作を許可する。

- `editing`
  - 現在の avatar を表示し、画像変更 CTA を表示する
  - `avatar_url` が空なら fallback avatar と画像追加 CTA を表示する
  - `name` / `bio` の入力値は avatar upload 操作中も失わない
  - 画像変更 CTA: 活性 / 保存 CTA: `name` / `bio` の dirty 判定に従う
- `picking`
  - OS 画像ライブラリまたはカメラが起動中の状態
  - 既存画面の入力値は保持し、avatar 変更 CTA の連打を防ぐ
  - 画像変更 CTA: 無効 / 保存 CTA: 無効
- `cropping`
  - crop UI が起動中の状態。avatar 用途では固定比率を必須にせず、ユーザーが自然に見える範囲を調整できる状態にする
  - 画像変更 CTA: 無効 / 保存 CTA: 無効
- `processing`
  - EXIF 削除、resize、quality 圧縮中
  - 画面には avatar セクション近傍の progress / busy 表示を出す
  - 画像変更 CTA: 無効 / 保存 CTA: 無効
- `preparing`
  - `CreateMyAvatarUpload` で presigned POST 条件を要求中
  - 画像変更 CTA: 無効 / 保存 CTA: 無効
- `uploading(progress)`
  - S3 へ画像 binary を直接 upload 中
  - progress が取得できる場合は avatar セクションに反映し、不明な場合は indeterminate 表示にする
  - 画像変更 CTA: 無効 / 保存 CTA: 無効。S3 upload の二重実行を防ぐ
- `finalizing`
  - S3 upload 成功後、`FinalizeMyAvatarUpload` 実行中
  - 画像変更 CTA: 無効 / 保存 CTA: 無効
- `success`
  - `FinalizeMyAvatarUploadResponse.user` を mobile の `Profile` に変換し、`avatarUrl` を即時反映する
  - `name` / `bio` の未保存入力は維持する
  - ユーザーには avatar 更新が完了したことを SnackBar で知らせる
  - 画像変更 CTA: 活性 / 保存 CTA: `name` / `bio` dirty なら活性
- `failure`
  - 既存 avatar と入力値を保持し、再試行 CTA を表示する
  - upload 条件発行失敗、S3 upload 失敗、finalize 失敗は内部状態として区別する
  - ユーザーには失敗を SnackBar で知らせる
  - S3 error body、policy、signature、`form_fields` はユーザー表示にも通常ログにも出さない
  - 画像変更 CTA: 活性（再試行兼用） / 保存 CTA: `name` / `bio` dirty なら活性
- `canceled`
  - picker / crop のキャンセルは failure として扱わず、静かに `editing` へ戻す
  - 画像変更 CTA: 活性 / 保存 CTA: `name` / `bio` dirty なら活性

## 9. UI 仕様

- 既存 `ProfileEditPage` の avatar セクションに画像変更 CTA を追加する
- CTA 文言は「プロフィール画像を変更」相当とし、`avatar_url` が空の場合も同じ導線で画像を追加する
- upload 中は avatar 上または直下に progress / busy 表示を出し、画面全体を blocking overlay にしない
- avatar 変更 CTA は、画像ライブラリとカメラ撮影を選べる source picker（bottom sheet 等）を `ProfileEditPage` 側で開く。`ImagePickerService` が起動するのは選択後の OS picker / camera のみで、source 選択 UI 自体は本書の責務とする
- カメラ権限の拒否や端末側で撮影できない状態は、upload failure ではなく画像選択前の失敗として SnackBar で知らせる
- `AlertDialogSheet.error` は全画面を塞ぐ必要がある失敗に限定し、avatar upload の成功 / 失敗表示は SnackBar に統一する
- 見た目の色、角丸、余白、テキスト階層は `../reference/DESIGN.md` に揃える
- `ProfileImageIcon` の network image 表示は、`../reference/packages.md` と review rule に合わせて `cached_network_image` 標準へ寄せる。ただし見た目は既存表現を維持する
- ユーザーに見える文言は l10n 管理に寄せ、S3 / policy / object key など内部用語をそのまま出さない

## 10. backend への依存

- 必要な API
  - `UserService.CreateMyAvatarUpload(CreateMyAvatarUploadRequest)`
  - `UserService.FinalizeMyAvatarUpload(FinalizeMyAvatarUploadRequest)`
  - 表示更新のための既存 `UserService.GetUserProfile(GetUserProfileRequest)`
- 必要な request / response
  - `CreateMyAvatarUploadRequest.filename`
  - `CreateMyAvatarUploadRequest.content_type`
  - `CreateMyAvatarUploadRequest.size_bytes`
  - `CreateMyAvatarUploadResponse.presigned_post_url`
  - `CreateMyAvatarUploadResponse.form_fields`
  - `CreateMyAvatarUploadResponse.object_key`
  - `CreateMyAvatarUploadResponse.expires_at`
  - `CreateMyAvatarUploadResponse.max_size_bytes`
  - `CreateMyAvatarUploadResponse.allowed_content_type`
  - `FinalizeMyAvatarUploadRequest.object_key`
  - `FinalizeMyAvatarUploadResponse.user`
  - `User.avatar_url`
- mobile 側の扱い
  - 画像 binary は S3 にだけ送り、Connect RPC request には含めない
  - `form_fields` は backend 返却値をそのまま multipart request に含め、mobile 側で policy 条件を組み替えない
  - `object_key` は backend が生成した値だけを finalize に渡す
  - `allowed_content_type` / `max_size_bytes` / `expires_at` と候補画像が不整合なら S3 upload を開始しない
  - backend finalize 成功時の `User.avatar_url` を表示用 URL として扱う
  - backend 側の env / S3 / CloudFront / IAM 設定不備に起因する失敗は、mobile では通常の API failure（Connect error）として扱う。具体的な env 名は backend 正本（`backend/docs/design-doc/avatar-direct-upload.md`）に閉じる

## 11. 実装方針

### Data 層

- `ProfileApiService`（Connect 実装）に `createMyAvatarUpload` / `finalizeMyAvatarUpload` の wrapper を追加する。proto 生成型は Data 層に閉じ込め、Presentation には漏らさない
- `CreateMyAvatarUploadResponse` は Data 層で Domain model `ImageUploadPresignedPost` に変換する
- mock 起動の avatar upload no-op 成功は、`image-upload-base.md` の置き場ルールに揃え、`data/repository_impl/fake/` 配下の avatar 用 `ProfileRepository`（または avatar upload 用途別 repository）の fake 実装で表現する。`ConnectProfileApiService` を mock で差し替える形は取らず、Repository 境界で no-op 化する

### Domain 層 / orchestration

- avatar 用 orchestration は `UploadMyAvatarUseCase` 相当の用途別 UseCase に寄せ、`CreateMyAvatarUpload` → S3 upload → `FinalizeMyAvatarUpload` の順序を 1 か所で担保する
- avatar 用 UseCase は、汎用 S3 送信は `image-upload-base.md` で確定済みの `ImageUploadRepository` / `UploadImageWithPresignedPostUseCase` を組み合わせて実行する。S3 送信処理を avatar 用に複製しない
- 順序の責務分担:
  1. avatar 用 UseCase が `CreateMyAvatarUpload` を呼び、`ImageUploadPresignedPost` を取得する
  2. avatar 用 UseCase が `UploadImageWithPresignedPostUseCase`（汎用）を呼び、S3 へ direct POST する
  3. S3 upload 成功時のみ avatar 用 UseCase が `FinalizeMyAvatarUpload` を呼び、`User` から `Profile` を再構成する
- 画像選択と前処理は既存の `PickLocalImageUseCase` / `EditLocalImageUseCase` / 画像処理 service を使い、source は `LocalImagePickSource.gallery` と `LocalImagePickSource.camera` の両方を扱う。avatar 用 options は固定 `cropAspectRatio` と mobile 固定の size 上限を指定せず、backend 返却の `max_size_bytes` と既存の `image/jpeg` / `image/png` / `image/webp` に揃える

### Presentation 層 / State

- `profile.md` で確定している `EditProfilePageState` の `editing` / `submitting` / `success` / `failure` は `name` / `bio` 保存トランザクションのまま維持する
- avatar upload 状態は上記 state と直交する sub-state として `ProfileEditPageState` に別 field で追加する。具体的には次を持たせる
  - `avatarUploadStatus`: §8 の `editing` / `picking` / `cropping` / `processing` / `preparing` / `uploading(progress)` / `finalizing` / `success` / `failure` / `canceled` を表現する union
  - `avatarUploadProgress`: `uploading` 中の progress（indeterminate も表現可能）
  - `lastAvatarUploadError`: 直近 failure の分類（再試行 / SnackBar 文言出し分け用、内部値）
  - `latestProfile`: avatar finalize 成功で得た最新 `Profile`。`name` / `bio` 編集中入力とは独立に保持し、画面 close 時に `Navigator.pop<Profile>(latestProfile)` で返す
- `name` / `bio` 保存と avatar upload は別トランザクションとして扱う。avatar finalize 成功は即保存済み、`name` / `bio` は既存 save CTA で保存する
- S3 upload に成功して finalize に失敗した場合は、DB の avatar は未更新として扱い、旧 avatar 表示を維持する

## 12. テスト観点

### Unit / UseCase

- `CreateMyAvatarUpload` → S3 upload → `FinalizeMyAvatarUpload` の順序が守られる
- `CreateMyAvatarUpload` 失敗時に S3 upload を開始しない
- S3 upload 失敗時に `FinalizeMyAvatarUpload` を呼ばない
- `FinalizeMyAvatarUpload` 成功時に response の `User.avatar_url` が `Profile.avatarUrl` へ反映される
- `allowed_content_type`、`max_size_bytes`、`expires_at` が候補画像と不整合の場合に S3 upload を開始しない
- picker / crop キャンセルが failure ではなく canceled として扱われる
- S3 error body、policy、signature、`form_fields` を UI 表示用 message に使わない

### Controller / Widget

- avatar 未設定時に fallback avatar と画像変更 CTA が表示される
- avatar 設定済み時に現在画像と画像変更 CTA が表示される
- 画像変更 CTA を押すと画像ライブラリとカメラ撮影を選べる source picker（bottom sheet 等）が表示される
- `picking` / `cropping` / `processing` / `preparing` / `uploading` / `finalizing` で画像変更 CTA と保存 CTA がともに無効化され、二重実行が防止される
- `uploading(progress)` の progress が avatar セクションに反映される
- finalize 成功後に `ProfileEditPage` の avatar が新しい `avatarUrl` に更新される
- finalize 成功後に `ProfileEditPage` を閉じると、戻り値の `Profile` で `ProfilePage` が新しい avatar を表示する
- avatar upload 中や失敗後も `name` / `bio` の編集中入力が保持される
- picker / crop キャンセル時にエラーダイアログを出さず `editing` に戻る
- カメラ / フォトライブラリ権限拒否時に SnackBar で通知され、`failure` ではなく画像選択前の失敗として扱う
- 端末側でカメラが利用不可な場合に SnackBar で通知され、upload は開始しない
- success / failure が SnackBar で通知される
- failure 後に再試行でき、旧 avatar が維持される
- `ProfileImageIcon` が `cached_network_image` 経由で network avatar を表示し、読み込み失敗時は fallback avatar を表示する

### Repository / Data

- `ProfileApiService` が `CreateMyAvatarUpload` / `FinalizeMyAvatarUpload` を wrap する
- proto 生成型が Data 層の外へ漏れない
- `CreateMyAvatarUploadResponse.form_fields` が S3 multipart POST へそのまま渡される
- `FinalizeMyAvatarUploadRequest.object_key` に backend 返却の object key だけを使う
- API / network / S3 の例外が `rules/errors.md` と `image-upload-base.md` の方針に従って `AppException` 系へ写像される
- mock 起動では `data/repository_impl/fake/` 配下の avatar 用 fake repository が no-op 成功を返し、実 S3 upload / avatar RPC が一切呼ばれない

## 13. 今回やらないこと

- backend / proto の追加変更
- S3 bucket、CloudFront、IAM、backend 側 env の設定（具体的な env 名は backend 正本に閉じる）
- 古い avatar object の削除
- avatar 以外の upload 用途
- magic byte 検証、ウイルススキャン、サムネイル生成
- 画像アップロード履歴や一時 object key の local storage 保存

## 14. 確定事項

- `ProfileEditPage` から戻る際の最新 profile 反映は、戻り値の `Profile` で統一する。これは `profile.md` §14「未確定事項」のうち最新 profile 反映の部分を本書で確定する位置付けで、`profile.md` 側の更新が必要かどうかは exec plan で扱う
- avatar upload の成功 / 失敗表示は SnackBar で統一する
- `ProfileImageIcon` の network image 実装は、この issue で `cached_network_image` に寄せる。`profile.md` での扱い更新の要否も exec plan で扱う
- dev / mock 起動では avatar upload を no-op 成功にする

## 15. エージェントに渡す指示の骨子

```text
前提:
- プロフィール画像アップロードの mobile 仕様は mobile/docs/design-doc/profile-image-upload.md を正とする
- S3 直接 upload 基盤は mobile/docs/design-doc/image-upload-base.md を正とし、S3 送信処理を avatar 用に複製しない
- プロフィール画面全体の表示 / name / bio 編集は mobile/docs/design-doc/profile.md を正とする
- backend の avatar direct upload 契約は proto/public/community/v1/user.proto と backend/docs/design-doc/avatar-direct-upload.md を正とする
- 編集可能なのは mobile/ 配下のみ。backend / proto / ml は別担当

やってほしいこと:
1. ProfileApiService に CreateMyAvatarUpload / FinalizeMyAvatarUpload の wrapper を追加する
2. avatar 用 UseCase で create API → S3 upload → finalize API の順序を組み立てる。S3 送信は image-upload-base.md の ImageUploadRepository / UploadImageWithPresignedPostUseCase を再利用し、avatar 用に複製しない
3. ProfileEditPage の avatar セクションに画像変更導線（gallery / camera を選ぶ source picker は ProfileEditPage 側で実装）、progress、failure / retry、cancel handling を追加する
4. avatar upload 状態は ProfileEditPageState に sub-state として追加し、name / bio 保存 state と直交させる
5. finalize 成功時の User.avatar_url を ProfileEditPage と ProfilePage に反映する
6. ProfileEditPage から戻る際は latest Profile を戻り値で返し、ProfilePage はその戻り値で avatar を更新する
7. avatar upload の成功 / 失敗は SnackBar で通知する
8. ProfileImageIcon の network image 表示は cached_network_image に寄せる
9. mock 起動では data/repository_impl/fake/ 配下の avatar 用 fake repository で no-op 成功にする
10. S3 error body、policy、signature、form_fields をユーザー表示や通常ログに出さない
11. backend / proto / ml は編集せず、必要な依存や追加判断は docs に残す（profile.md 側との整合は exec plan で扱う）
```
