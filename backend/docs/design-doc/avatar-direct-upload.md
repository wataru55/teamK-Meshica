# アバター画像 S3 直接アップロード仕様

この文書は、プロフィール avatar 画像を client から S3 へ直接 upload するための backend 観点仕様をまとめる。
MVP では backend が presigned POST を発行し、client は backend を中継せず S3 へ画像本体を upload する。

## 目的

- backend API server が画像 binary を受け取らず、S3 へ直接 upload できるようにする。
- 保存先 object key、許可 `content_type`、最大 file size、有効期限を backend が決める。
- upload 成功後に backend が object の存在と所有者を確認し、`users.avatar_path` として採用する。
- 既存の `User.avatar_url` 表示契約と `AvatarURLBuilder` の流れを保つ。

## 方針

画像 upload は 2 段階に分ける。

1. `CreateMyAvatarUpload` で presigned POST 情報を発行する。
2. client が S3 へ直接 upload した後、`FinalizeMyAvatarUpload` で avatar として採用する。

upload 用途は client の自由入力ではなく、avatar 専用 RPC で固定する。
MVP では avatar のみを対象にし、汎用 upload API は作らない。

## 対象範囲

- 自分の avatar upload 開始 API
- S3 presigned POST の発行
- S3 object key の採番規則
- upload 完了後の finalize API
- `users.avatar_path` への object key 保存
- failure mode と Connect error mapping

## 非対象

- mobile の画像 picker、crop、圧縮 UI
- 画像変換、サムネイル生成、ウイルススキャン
- CloudFront 署名 URL
- 古い avatar object の即時削除
- 管理者向け upload
- avatar 以外の画像 upload

## 前提

- client は認証済みで backend API を呼べる。
- backend は AWS credential を使って S3 presigned POST を発行できる。
- backend は `AVATAR_UPLOAD_BUCKET` で avatar upload 先 S3 bucket 名を受け取る。
- 画像実体は S3 に保存し、backend DB には object key を保存する。
- `users.avatar_path` は S3 object key またはそれに準じる path を保存する。
- 表示時は既存の `AvatarURLBuilder` が `avatar_path` を `avatar_url` に変換する。

## Proto 契約案

既存の `UserService` に avatar upload 用 RPC を追加する。

```proto
service UserService {
  rpc UpdateMyProfile(UpdateMyProfileRequest) returns (UpdateMyProfileResponse);
  rpc GetUserProfile(GetUserProfileRequest) returns (GetUserProfileResponse);
  rpc CreateMyAvatarUpload(CreateMyAvatarUploadRequest) returns (CreateMyAvatarUploadResponse);
  rpc FinalizeMyAvatarUpload(FinalizeMyAvatarUploadRequest) returns (FinalizeMyAvatarUploadResponse);
}

message CreateMyAvatarUploadRequest {
  string filename = 1;
  string content_type = 2;
  uint64 size_bytes = 3;
}

message CreateMyAvatarUploadResponse {
  string presigned_post_url = 1;
  map<string, string> form_fields = 2;
  string object_key = 3;
  google.protobuf.Timestamp expires_at = 4;
  uint64 max_size_bytes = 5;
  string allowed_content_type = 6;
}

message FinalizeMyAvatarUploadRequest {
  string object_key = 1;
}

message FinalizeMyAvatarUploadResponse {
  User user = 1;
}
```

`CreateMyAvatarUploadResponse.form_fields` は、client が S3 への `multipart/form-data POST` にそのまま含める key-value を返す。
client は `form_fields` に画像 binary の `file` part を加えて `presigned_post_url` へ送信する。

## 処理フロー

### upload 開始

1. ユーザーがプロフィール編集画面で avatar 画像を選ぶ。
2. Flutter が `CreateMyAvatarUpload(filename, content_type, size_bytes)` を呼ぶ。
3. backend handler が Bearer token から login user id を解決する。
4. backend usecase が `content_type` と `size_bytes` を検証する。
5. backend が object key を払い出す。
6. backend が S3 presigned POST を発行する。
7. backend が `presigned_post_url`, `form_fields`, `object_key`, `expires_at` を返す。

object key 例:

```text
users/{user_id}/avatars/{uuid}.{ext}
```

### S3 upload

1. Flutter が `presigned_post_url` へ `multipart/form-data POST` する。
2. request には `form_fields` と画像 binary の `file` part を含める。
3. S3 が key prefix、content type、file size、期限などの policy 条件を検証する。
4. S3 が成功なら `204 No Content`、失敗なら S3 error を返す。

### finalize

1. S3 upload 成功後、Flutter が `FinalizeMyAvatarUpload(object_key)` を呼ぶ。
2. backend handler が Bearer token から login user id を解決する。
3. backend が object key の owner prefix を検証する。
4. backend が S3 `HeadObject` で object の存在と metadata を確認する。
5. backend が `users.avatar_path = object_key` として保存する。
6. backend が更新後の `User` を返す。

## S3 policy 条件

MVP の avatar upload では backend が次を presigned POST policy に含める。

| 条件 | MVP 値 |
| --- | --- |
| key prefix | `users/{login_user_id}/avatars/` |
| max file size | 5 MiB |
| content type | `image/jpeg`, `image/png`, `image/webp` のいずれか |
| expires | 5 分 |

`content_type` は request の値をそのまま信頼せず、許可 list に含まれる場合だけ採用する。
`filename` は拡張子推定の補助として扱い、object key の basename には使わない。

## 永続化

既存の `users.avatar_path` を使う。
追加 table は MVP では作らない。

保存値は表示 URL ではなく object key とする。

```text
users/{user_id}/avatars/{uuid}.jpg
```

表示 API では既存どおり `avatar_path` を `AvatarURLBuilder` に渡して `User.avatar_url` を返す。

## backend 実装配置案

### handler

- `backend/src/handler/user.go`
  - `CreateMyAvatarUpload`
  - `FinalizeMyAvatarUpload`
  - request validation error を Connect error に変換する

### usecase

- `backend/src/usecase/avatar_upload.go`
  - `CreateMyAvatarUploadUseCase`
  - `FinalizeMyAvatarUploadUseCase`
  - content type / size / object key owner 検証

### domain

既存の `communitymodel.AvatarPath` を使う。
必要なら upload request 用の value object を追加する。

### infrastructure

- `backend/src/infrastructure/storage/`
  - `S3AvatarUploadRepository` または `S3ObjectStorage`
  - presigned POST 発行
  - `HeadObject` 確認

domain / usecase は AWS SDK の型に依存せず、次のような interface 越しに扱う。

```go
type AvatarObjectStorage interface {
    CreatePresignedPost(ctx context.Context, input CreatePresignedPostInput) (*PresignedPost, error)
    HeadObject(ctx context.Context, objectKey string) (*ObjectMetadata, error)
}
```

## 認可

- `CreateMyAvatarUpload` は login user 自身の upload key だけを発行する。
- `FinalizeMyAvatarUpload` は `object_key` が `users/{login_user_id}/avatars/` prefix に一致しなければ拒否する。
- 他ユーザー prefix の `object_key` は `PermissionDenied` とする。
- inactive user は profile 更新と同じく `FailedPrecondition` とする。

## エラー方針

| 条件 | Connect code |
| --- | --- |
| `content_type` が空 | `InvalidArgument` |
| 許可外 `content_type` | `InvalidArgument` |
| `size_bytes` が 0 | `InvalidArgument` |
| `size_bytes` が上限超過 | `InvalidArgument` |
| `object_key` が空 | `InvalidArgument` |
| 他ユーザー prefix の `object_key` | `PermissionDenied` |
| S3 object が存在しない | `FailedPrecondition` |
| S3 object の content type / size が条件と違う | `FailedPrecondition` |
| inactive user | `FailedPrecondition` |
| S3 / DB 障害 | `Internal` |

S3 upload 自体の失敗は S3 から client に直接返る。
backend は finalize 時点で object の存在確認に失敗した場合だけ API error を返す。

## セキュリティ / 運用

- presigned POST の期限は短くする。MVP は 5 分。
- object key は backend が生成し、client 指定 key は受け付けない。
- `filename` はそのまま object key に使わない。
- 画像 binary は backend API server に送らせない。
- backend log に presigned policy、credential、signature、完全な form fields を出さない。
- finalize では owner prefix と S3 `HeadObject` を必ず確認する。
- 古い avatar object の削除は MVP 後の lifecycle rule または async cleanup で扱う。

## mobile への依存

mobile は次を実装する必要がある。

- 画像選択後に `content_type` と `size_bytes` を取得する。
- `CreateMyAvatarUpload` を呼ぶ。
- 返却された `presigned_post_url` と `form_fields` を使って S3 へ `multipart/form-data POST` する。
- S3 upload 成功後に `FinalizeMyAvatarUpload(object_key)` を呼ぶ。
- finalize response の `User.avatar_url` を画面に反映する。

mobile は次を行わない。

- S3 object key を自由生成する。
- content type / size の最終判定を行う。
- backend を経由して画像 binary を upload する。

## テスト観点

- 許可 content type で presigned POST を返す。
- 許可外 content type を `InvalidArgument` にする。
- 0 byte / 上限超過を `InvalidArgument` にする。
- object key が `users/{login_user_id}/avatars/` prefix で生成される。
- `FinalizeMyAvatarUpload` が他ユーザー prefix を拒否する。
- `FinalizeMyAvatarUpload` が存在しない object を `FailedPrecondition` にする。
- `HeadObject` の content type / size が条件と違う場合に採用しない。
- finalize 成功時に `users.avatar_path` が更新され、response の `avatar_url` に反映される。

## 未解決事項

- dev / prod の ECS task definition に `AVATAR_UPLOAD_BUCKET` を注入する作業。
- CloudFront 経由の画像表示 URL に使う `AVATAR_URL_BASE` の最終値。
- AWS SDK v2 の導入タイミング。
- `avatar_path` に leading slash を含めるかどうか。新規 upload では object key 形式を優先し、leading slash は付けない想定。
- 古い avatar object の cleanup 方針。
- 画像の EXIF 除去、リサイズ、サムネイル生成を MVP 後にどこで担うか。
