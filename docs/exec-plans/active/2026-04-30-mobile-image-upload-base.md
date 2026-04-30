# 実行計画: mobile 画像アップロード基盤デザインドック

## 目的

issue `#427 [FEATURE] 画像アップロードベース実装` に対し、まず mobile 観点の design doc を作成し、後続の S3 直接 upload 基盤実装が profile avatar UI に先走らず進められる状態にする。

design doc: `../../../mobile/docs/design-doc/image-upload-base.md`

## 対象範囲

- `mobile/docs/design-doc/image-upload-base.md` を新規追加する
- `mobile/docs/README.md` の design doc 一覧とステータス表を更新する
- `#428` の「デザインドック作成」だけを今回範囲とする
- backend 側 avatar direct upload design doc、GitHub Wiki の S3 直接 upload flow、現行 proto / mobile 生成コードを確認し、mobile 側の前提に反映する

## スコープ外

- commit、push、PR 作成
- `mobile/lib/` のコード変更
- `mobile/pubspec.yaml` の dependency 追加
- `CreateMyAvatarUpload` / `FinalizeMyAvatarUpload` の mobile 結線
- profile avatar upload UI、サムネイル生成
- chat attachment upload
- backend / proto / ml 配下の変更
- 子 issue 作成や task 分解

## 前提

- `#427` は Native label の mobile タスクとして扱う
- `#428` は `#427` の design doc 作成タスク
- `#427` 本文に「プロフィールの画像アップロードはまだ対応しない」とあるため、今回の正本は profile 専用画面ではなく mobile upload 基盤に寄せる
- `backend/docs/design-doc/avatar-direct-upload.md` は avatar 用 presigned POST / finalize の backend 仕様を既に定義している
- `proto/public/community/v1/user.proto` と mobile 生成コードには `CreateMyAvatarUpload` / `FinalizeMyAvatarUpload` が存在する
- 既存 `ProfileApiService` は avatar RPC を wrap しておらず、`ProfileEditPage` は avatar を表示専用として扱っている
- `mobile/pubspec.yaml` には S3 multipart POST 用の direct HTTP dependency と画像 picker dependency はまだない
- active exec plan に同系統の image upload plan は見当たらないため、本 plan を新設する

## issue 対応範囲

- 親 issue: `#427 [FEATURE] 画像アップロードベース実装`
- 今回 issue: `#428 [TASK] デザインドック作成`
- 今回対応:
  - `mobile/docs/design-doc/image-upload-base.md` の作成
  - 本 exec plan の作成
  - `mobile/docs/README.md` への追記
- 後続候補:
  - `ImagePickerService` / `ImageProcessingService` / `ImageUploadService` の Data 層実装
  - `ImageUploadException` を `app_exception.dart` に追加
  - `ImageUploadProgress` model を domain/model に追加
  - avatar 用 `CreateMyAvatarUpload` / `FinalizeMyAvatarUpload` 結線 design doc / implementation

## 実施ステップ

1. issue `#427` / `#428`、root / mobile docs、mobile rules、既存 design docs、product specs、proto、backend avatar upload doc、GitHub Wiki の S3 upload flow を確認する
2. `mobile/docs/design-doc/image-upload-base.md` に目的、責務分離、共通 upload シーケンス、結果状態、failure mode、backend 依存、実装方針、テスト観点、scope 外を記述する
3. `docs/exec-plans/active/2026-04-30-mobile-image-upload-base.md` を作成し、進捗と未確定事項を design doc から分離する
4. `mobile/docs/README.md` の design doc 一覧とステータス表を更新する
5. design doc と本 exec plan を相互参照させる

## 検証観点

- `mobile/docs/design-doc/image-upload-base.md` から、profile avatar UI / picker / crop / 圧縮が scope 外であることを読み取れること
- backend を経由せず S3 へ直接 `multipart/form-data POST` する流れが明記されていること
- create API → S3 upload → finalize API の順序と、S3 upload 失敗時に finalize しないことが明記されていること
- backend が object key、policy、max size、allowed content type を決め、mobile が独自に生成しないことが明記されていること
- `form_fields` と `file` part の扱いが明記されていること
- presigned POST 期限切れ、invalid candidate、S3 upload 失敗、finalize 失敗、cancel の failure 分類があること
- 後続実装で package 追加時に `mobile/docs/reference/packages.md` を更新する方針が明記されていること
- `mobile/docs/README.md` から `design-doc/image-upload-base.md` へ辿れること
- 実装コードを変更していないこと

## 進捗メモ

- 2026-04-30: 専用 worktree `428-design-doc-image-upload-base` を作成し、`#428` の design doc 作成に着手
- 2026-04-30: `#427` / `#428`、mobile docs、既存 profile / location / logout design docs、backend avatar direct upload design doc、`user.proto`、mobile 生成コード、GitHub Wiki の S3 direct upload flow を確認
- 2026-04-30: `#427` の「プロフィールの画像アップロードはまだ対応しない」前提に合わせ、design doc を profile UI ではなく mobile upload 基盤として整理
- 2026-04-30: S3 direct upload executor の HTTP client package 方針を `dio` 採用で確定し、design doc に反映
- 2026-04-30: binary body は file path（`String`）で受けることを確定。`Uint8List` / byte stream は採用しない
- 2026-04-30: S3 upload 失敗は `ImageUploadException`（`AppException` サブクラス）を追加して表現することを確定。通信断は `NetworkException`、cancel は `RequestCanceledException`
- 2026-04-30: upload progress は基盤範囲に含め、`ImageUploadProgress`（`sentBytes`, `totalBytes`, `ratio`）を domain model として定義することを確定。`totalBytes <= 0` は indeterminate 扱い
- 2026-04-30: avatar 以外の用途別 upload API は、proto / design doc で定義された時点で用途別 Repository / UseCase を追加する方針とした。現時点では前提にしない
- 2026-04-30: picker / crop / EXIF 完全削除 / resize / quality 圧縮を基盤範囲に含めることを確定。package は `image_picker` / `image_cropper` / `flutter_image_compress` を採用。サムネイル生成は scope 外
