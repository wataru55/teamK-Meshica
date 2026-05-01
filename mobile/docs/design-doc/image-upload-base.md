# 画像アップロード基盤（mobile 観点）

> Status: Draft
> 関連 issue: `#427 [FEATURE] 画像アップロードベース実装`、`#428 [TASK] デザインドック作成`
> 進捗・実施ステップ: `../../../docs/exec-plans/active/2026-04-30-mobile-image-upload-base.md`

mobile が backend 経由ではなく S3 へ直接画像を upload するための共通基盤仕様。executor、状態分類、failure mode、backend 契約境界を扱う。機能範囲は §5 を参照。

## 前提と責務分離

- `proto/public/community/v1/user.proto` に avatar 用 `CreateMyAvatarUpload` / `FinalizeMyAvatarUpload` RPC が定義済みで mobile 生成コードにも反映されている。profile avatar UI への用途別結線は `profile-image-upload.md` を正とし、本書では扱わない
- `backend/docs/design-doc/avatar-direct-upload.md` が backend の presigned POST 発行、object key、finalize、S3 / DB 検証の正本。本書はその返却条件を mobile がどう扱い S3 へ直接 upload するかを担当する
- `chat.md` が担当するチャット添付画像・画像送信は本書の対象外
- 将来の用途別 upload も用途別 endpoint / RPC が presigned POST 条件を発行する。汎用 `purpose` を mobile から送る API は作らない
- `mobile/pubspec.yaml` には `dio` / `image_picker` / `image_cropper` / `flutter_image_compress` 未追加。後続実装 PR で追加する

## 1. このタスクの目的

- S3 直接画像 upload の共通シーケンス・状態分類・failure mode を mobile 観点で定義する
- backend / 用途別 UI / finalize の責務を分け、後続実装が profile avatar UI に先走らない境界を明文化する

## 2. 今回の担当領域

- `mobile`

## 3. 今回編集してよい範囲

- design doc 作成では `mobile/docs/design-doc/image-upload-base.md`、`mobile/docs/README.md`、対応する root exec plan を更新する
- 後続実装時の編集範囲は `mobile/` 配下のみ
- backend / ml / proto の変更が必要な場合は docs に依存として記録し、直接編集しない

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
- `profile-image-upload.md`
- `../rules/architecture.md`
- `../rules/layout.md`
- `../rules/errors.md`
- `../rules/testing.md`
- `../reference/packages.md`

## 5. 今回扱う機能範囲

扱うもの:

- backend から受け取った `presigned_post_url` / `form_fields` を使う S3 `multipart/form-data` POST
- upload 候補の `filename` / `content_type` / `size_bytes` と backend 返却条件の整合確認
- presigned POST の期限切れ、S3 upload 失敗、通信失敗、ユーザー起点 cancel の failure 分類
- 将来の avatar / chat attachment など用途別実装が再利用できる upload executor の配置方針
- 画像 picker（OS の picker / カメラロール / カメラ起動）
- crop（用途別に固定アスペクト比を指定してもよいが、必須ではない）
- EXIF 完全削除（orientation はピクセルへ焼き込み、その他 metadata は破棄）
- resize（backend 返却の `max_size_bytes` を満たすよう段階的に縮小）
- quality 圧縮（resize と同 package で実施。`max_size_bytes` を満たすよう段階的に quality を落とす）

扱わないもの:

- サムネイル生成（backend 側で生成する想定）
- `ProfileEditPage` への avatar upload UI 結線
- `CreateMyAvatarUpload` / `FinalizeMyAvatarUpload` を使う profile avatar 更新の実装
- chat 添付画像、画像送信、画像プレビュー UI
- backend / proto 変更、S3 bucket / IAM / CloudFront 設定
- upload 履歴や一時 object key の local storage 保存
- 汎用 backend upload API の要求

## 6. 共通 upload シーケンス

本書は専用画面を持たない基盤 doc として扱う。呼び出し元画面の UI 表示、説明文、picker 起動、retry 導線は用途別 design doc で定義する。

### 標準シーケンス

1. 呼び出し元が `ImagePickerService` を介して OS の picker（カメラロール / カメラ）から画像を選択する
2. `ImagePickerService` が返した file path を `ImageProcessingService` へ渡し、crop → EXIF 完全削除 → resize → quality 圧縮 の順で前処理する
3. 前処理後の file path / `content_type` / `size_bytes` を upload 候補として確定する
4. 呼び出し元の用途別 Repository / UseCase が、用途別 backend API に `filename` / `content_type` / `size_bytes` を送って presigned POST 条件を要求する
5. backend は `presigned_post_url`、`form_fields`、`object_key`、`expires_at`、`max_size_bytes`、`allowed_content_type` を返す
6. mobile は upload 候補の `content_type` / `size_bytes` と backend 返却条件を確認する
7. mobile は `form_fields` に画像 binary の `file` part を加え、`presigned_post_url` へ `multipart/form-data POST` する
8. S3 が成功を返した場合だけ、用途別 Repository / UseCase が finalize API に `object_key` を送る
9. finalize response を用途別 DomainModel に変換し、呼び出し元の画面 state へ反映する

### 前処理の順序と方針

| ステップ | 内容 |
| --- | --- |
| crop | 用途別に必要ならアスペクト比を指定してトリミングする。固定比率が不要な用途では自由比率で扱う。`ImageCropper` の UI を使う |
| EXIF 削除 | orientation をピクセルへ焼き込んだうえで全 metadata を破棄する。`flutter_image_compress` の再エンコードで吸収する |
| resize | long edge が `max_size_bytes` を満たす範囲に収まるよう段階的に縮小する。具体的な px 上限は実装時に確定する |
| quality 圧縮 | resize と同一 `flutter_image_compress` 呼び出しで quality を指定する。`max_size_bytes` を満たすよう段階的に quality を落とす。PNG 透過が必要な用途では PNG のまま圧縮するか JPEG / WebP へ変換するかを用途別 doc で確定する |

### 役割境界

- `ImagePickerService` は OS の picker 起動だけを担当し、前処理は行わない
- `ImageProcessingService` は crop 後の file path を受け取り、EXIF 削除 / resize / quality 圧縮を行い、処理後の file path を返す
- upload executor は S3 への direct POST だけを担当し、backend の create / finalize RPC は呼ばない
- 用途別 Repository / UseCase が create API → S3 upload executor → finalize API の順序を組み立てる
- object key は backend が生成した値だけを使い、mobile は prefix や key を自由生成しない
- `form_fields` は backend から返った key-value を保持し、mobile 側で policy 条件を組み替えない
- 画像 binary は S3 にだけ送信し、Connect RPC request に含めない

## 7. 結果状態と failure mode

呼び出し元画面は、基盤から返る結果を次の状態へ写像する。専用 UI 文言や retry ボタン位置は用途別 doc で定義する。

| 状態 | 内容 | retry |
| --- | --- | --- |
| `idle` | upload 未開始、または候補選択前 | 不要 |
| `picking` | OS の picker / camera が起動中 | 不要 |
| `cropping` | crop UI が表示中 | 不要 |
| `processing` | EXIF 削除 / resize / quality 圧縮の前処理中 | 不要 |
| `preparing` | 用途別 backend API に presigned POST 条件を要求中 | 状態次第 |
| `uploading(progress)` | S3 へ画像 binary を直接 upload 中。progress 詳細は §10 参照 | 原則不可。cancel 後に再試行 |
| `finalizing` | S3 upload 成功後、backend finalize API 実行中 | 可 |
| `success` | finalize response を受け取り、用途別 DomainModel へ反映済み | 不要 |
| `failure` | 前処理・presigned POST 発行・S3 upload・finalize のいずれかで失敗 | 理由に応じて可 |
| `canceled` | picker / crop のキャンセル、画面破棄、明示的な中断 | 可 |

failure 分類:

| 分類 | 発生元 |
| --- | --- |
| `processingFailed` | EXIF 削除 / resize / quality 圧縮の前処理失敗 |
| `createFailed` | 用途別 backend API の presigned POST 発行失敗 |
| `invalidCandidate` | `content_type` 空、`size_bytes` 0、backend 返却の `allowed_content_type` / `max_size_bytes` と不整合 |
| `expiredPresignedPost` | upload 開始前に `expires_at` を過ぎた |
| `s3UploadFailed` | S3 が非 2xx / 204 を返す、または通信失敗 |
| `finalizeFailed` | S3 upload は成功したが backend finalize が失敗 |
| `canceled` | picker / crop のキャンセル、画面破棄、明示的な中断 |

exception mapping は §10 エラー方針を参照。

S3 error response body はユーザー向けにそのまま表示しない。credential、policy、signature、`form_fields` はログに出さない。

## 8. データモデル / API 境界

### upload 候補

- `filename`: backend へ送る元ファイル名。backend は object key の basename としては使わない
- `contentType`: MIME type。MVP では `image/jpeg` / `image/png` / `image/webp` を想定するが、最終判定は backend 返却条件と S3 policy に委ねる
- `sizeBytes`: upload 候補の byte size。0 byte や上限超過は S3 に送る前に失敗扱いにする
- binary body: file path（`String`）で受ける。`Uint8List` は画像全体をメモリに載せるため採用しない。byte stream は初期基盤では複雑化するため採用しない

### presigned POST 情報

- `presignedPostUrl`: S3 upload 先 URL
- `formFields`: S3 `multipart/form-data POST` に含める backend 発行済み field
- `objectKey`: finalize API に渡す backend 発行 key
- `expiresAt`: presigned POST の期限
- `maxSizeBytes`: backend が許可した最大 size
- `allowedContentType`: backend が許可した content type

### Data 層に閉じ込める対象

以下はすべて Data 層に閉じ込め、Domain / Presentation へ漏らさない:

- Connect / Protobuf 生成型
- `Dio` / `FormData` / `MultipartFile` / `CancelToken`（`dio` 固有型）
- `XFile`（`image_picker` 固有型）。`ImagePickerService` 実装内で file path（`String`）へ変換する
- `image_cropper` の crop UI 型。`ImageProcessingService` 実装内に閉じ込める

## 9. backend への依存

- 用途別 presigned POST 発行 API と finalize API を要求する（§6 シーケンス step 4〜5 で参照するフィールドを返す）
- 現行 concrete contract:
  - avatar 用 `UserService.CreateMyAvatarUpload` / `UserService.FinalizeMyAvatarUpload` が存在する
  - `#427` では profile avatar upload UI を扱わないため、これらの結線は後続 issue に分ける
  - `#427` の Data/Domain 層整備でも用途別 create / finalize の結線は実装せず、汎用 S3 送信レイヤ（`ImageUploadRepository` / `UploadImageWithPresignedPostUseCase`）の追加までを範囲とする
- mobile 側の扱い:
  - backend response を契約として扱い、object key / policy / max size / MIME allow list を mobile が独自決定しない
  - client-side check は UX と無駄な upload 抑制目的。最終検証は backend / S3 に委ねる

## 10. 実装方針

### 配置想定

```text
lib/
├── core/
│   └── exception/
│       └── app_exception.dart（ImageUploadException を追加）
├── domain/
│   ├── model/
│   │   └── image_upload.dart（ImageUploadProgress、ImageUploadCandidate、ImageUploadPresignedPost を freezed で定義）
│   ├── repository_interface/
│   │   └── image_upload_repository.dart       // S3 直接 upload の汎用契約
│   └── usecase/
│       ├── upload_image_with_presigned_post_use_case.dart // presigned POST を受け取り画像を送信する汎用 UseCase
│       └── <purpose>_image_upload_use_case.dart（用途別 orchestration を追加）
├── data/
│   ├── service/
│   │   ├── image_picker_service.dart          // abstract
│   │   ├── image_picker_service_impl.dart
│   │   ├── image_processing_service.dart      // abstract
│   │   ├── image_processing_service_impl.dart
│   │   ├── image_upload_service.dart          // abstract（S3 直接送信 executor 契約）
│   │   ├── image_upload_service_dio.dart
│   │   └── providers.dart
│   └── repository_impl/
│       ├── fake/
│       │   └── mock_image_upload_repository.dart // mock 起動時の no-op 実装
│       ├── image_upload_repository_impl.dart  // ImageUploadService に委譲する汎用実装
│       └── <purpose>_upload_repository_impl.dart（create / finalize と組み合わせる用途別実装を追加）
```

### 汎用 S3 送信レイヤの責務分離

`#427` の Data/Domain 層整備では、まず用途に依存しない汎用 S3 送信レイヤだけを揃える。`CreateMyAvatar*` / `FinalizeMyAvatar*` を含む用途別 orchestration は本書では結線せず、後続 issue で追加する。

- `ImageUploadCandidate` / `ImageUploadPresignedPost` / `ImageUploadProgress` は Domain model として `domain/model/image_upload.dart` に置き、Presentation / Domain / Data から共通参照する。Domain model は `freezed` で定義し、Data 層専用の同名 model は残さない
- `ImageUploadService`（Data 層 executor）は `dio` を含む S3 送信実装の詳細を閉じ込め、Domain model を入出力として扱う
- `ImageUploadRepository`（Domain 層）は「presigned POST を受け取って S3 に送る」だけの汎用契約とし、create / finalize RPC を持たない
- `ImageUploadRepositoryImpl`（Data 層）は `ImageUploadService.upload` に委譲し、Repository 境界で外部例外を `AppException` へ変換する。ただし `ImageUploadService` が返す `ImageUploadException` / `NetworkException` / `RequestCanceledException` は追加変換せずそのまま上位へ伝播する
- `UploadImageWithPresignedPostUseCase` は Controller から呼べる汎用 UseCase とし、進捗 callback を素通しで Presentation へ伝える。進捗通知は既存 `ImageUploadProgressCallback` を維持し、`Stream<ImageUploadProgress>` 化は用途別 UI で必要になった段階で再検討する
- upload 候補と presigned POST 条件の検証（content type、size、expires）は `ImageUploadService` に集約し、Repository / UseCase では同じ検証を重複実装しない
- mock 起動では `MockImageUploadRepository` を `data/repository_impl/fake/` に置き、実 S3 送信が発火しない no-op 実装として DI する
- 用途別の create API → S3 upload → finalize API の orchestration は、用途別 Repository / UseCase が `ImageUploadRepository` / `UploadImageWithPresignedPostUseCase` を組み合わせて構成する

### package 方針

| 用途 | package |
| --- | --- |
| S3 `multipart/form-data POST` | `dio` |
| 画像 picker（カメラロール / カメラ） | `image_picker` |
| crop UI | `image_cropper` |
| EXIF 削除 / resize / quality 圧縮 | `flutter_image_compress` |

- package を追加する際は `mobile/pubspec.yaml` と `mobile/docs/reference/packages.md` を同じ PR で更新する
- `dio` の `FormData` に backend 返却の `form_fields` をそのまま追加し、画像 binary は `file` part として 1 つだけ追加する
- `dio.onSendProgress` は Data 層 executor で受け、`ImageUploadProgress`（`sentBytes` / `totalBytes` / `ratio`）として呼び出し元へ渡す。`totalBytes <= 0` は indeterminate（progress 不明）として扱う

### エラー方針

- backend API の失敗は既存 `mapRepositoryException` と `rules/errors.md` の文言優先順位に従う
- S3 direct upload の失敗は backend Connect error ではないため、`ImageUploadException`（`AppException` サブクラス）を追加して表現する

| failure 分類 | exception |
| --- | --- |
| `processingFailed` | `ImageUploadException` |
| `invalidCandidate` | `ImageUploadException` |
| `expiredPresignedPost` | `ImageUploadException` |
| `s3UploadFailed` | `ImageUploadException` |
| `createFailed` / `finalizeFailed` | `AppException`（`mapRepositoryException` 経由） |
| 通信断 / timeout（upload 中） | `NetworkException` |
| ユーザー cancel / 画面破棄 | `RequestCanceledException` |

- UI は S3 error body、署名情報、policy 詳細を表示しない

## 11. テスト観点

### unit

- presigned POST response の `form_fields` が multipart request に保持される
- `file` part が 1 つだけ追加される
- `content_type` が backend 返却の `allowed_content_type` と一致しない場合に S3 upload を開始しない
- `size_bytes` が 0 または `max_size_bytes` 超過の場合に S3 upload を開始しない
- `expires_at` 超過時に S3 upload を開始しない
- S3 が 204 / 2xx を返した場合だけ success になる
- S3 が非 2xx、timeout、通信失敗を返した場合に finalize を呼ばない
- cancel 時に success / failure と混同しない
- `onSendProgress` から `ImageUploadProgress` への写像が正しい（`ratio = sentBytes / totalBytes`）
- `totalBytes <= 0` の場合に indeterminate として扱い、`ratio` を 0 または null で返す
- `ImageProcessingService`: EXIF を含む画像の処理後に EXIF metadata が残らない
- `ImageProcessingService`: 処理後の `size_bytes` が指定 `max_size_bytes` 以下になる
- `ImageProcessingService`: 破損ファイルや 0 byte ファイルで `ImageUploadException` を返す
- picker キャンセルが `canceled` state として扱われ、failure にならない

### 汎用 S3 Repository / UseCase

- `ImageUploadRepositoryImpl` が `ImageUploadService.upload` に `ImageUploadCandidate` / `ImageUploadPresignedPost` / `onProgress` をそのまま渡す
- `ImageUploadRepositoryImpl` が `ImageUploadService` の `ImageUploadException` / `NetworkException` / `RequestCanceledException` を別分類へ潰さず伝播する
- `UploadImageWithPresignedPostUseCase` が `ImageUploadRepository.upload` に引数と `onProgress` をそのまま渡す
- `UploadImageWithPresignedPostUseCase` が `ImageUploadException` を捕捉して別例外へ包まず、Controller が failure state へ写像できる
- `MockImageUploadRepository` が mock 起動時に実 S3 送信を行わず success 相当で完了する

### 用途別 Repository / UseCase

- create API → S3 upload → finalize API の順序が守られる
- S3 upload 失敗時に finalize API を呼ばない
- finalize 成功時の response が用途別 DomainModel に変換される
- backend API 失敗が Repository 境界で `AppException` に変換され、生成型や SDK 例外が Presentation へ漏れない

### Widget / 呼び出し元結線

本書の scope では特定 Widget への結線テストは追加しない。後続の用途別 doc / implementation で以下を検証する:

- `picking` / `cropping` / `processing` / `preparing` / `uploading(progress)` / `finalizing` / `success` / `failure` / `canceled` が画面 state に写像される
- `uploading(progress)` の progress が UI の progress indicator へ反映される
- upload 中の二重送信が防止される
- failure 後に必要な再試行導線が出る
- 画面破棄時に不要な state update や `BuildContext` 非同期利用が発生しない

## 12. エージェントに渡す指示の骨子

```text
前提:
- 画像アップロード基盤の mobile 仕様は mobile/docs/design-doc/image-upload-base.md を正とする
- profile avatar UI は本書の scope 外。用途別の操作状態と結線は mobile/docs/design-doc/profile-image-upload.md を正とする
- backend の presigned POST / finalize 契約は用途別 API として扱い、mobile から汎用 purpose を送らない
- 編集可能なのは mobile/ 配下のみ。backend / proto / ml は別担当

やってほしいこと:
1. S3 presigned POST を実行する mobile upload executor を Data 層に追加する
2. §8 の「Data 層に閉じ込める対象」を遵守する
3. `ImageUploadCandidate` / `ImageUploadPresignedPost` / `ImageUploadProgress` を Domain model として配置し、Data 層の executor も Domain model を入出力にする
4. 汎用 S3 送信用に `ImageUploadRepository` / `ImageUploadRepositoryImpl` / `UploadImageWithPresignedPostUseCase` を追加する
5. create API → S3 upload → finalize API の orchestration は用途別 Repository / UseCase に置き、`#427` の本範囲では実装しない
6. S3 upload 失敗時は finalize を呼ばない
7. package 追加が必要なら mobile/docs/reference/packages.md も更新する
```
